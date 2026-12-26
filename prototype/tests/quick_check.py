"""Contrôle rapide du dépôt : listes d'export, version, contrats du GDD, analyse des scripts modifiés.

Ne remplace ni la régression ni la vérification du paquet : il attrape en quelques secondes les oublis
qu'elles ne signalent qu'après plusieurs minutes. Lancé en fin de tour par `.claude/hooks/fin_de_tour.py`.

Usage : python prototype/tests/quick_check.py [--publication] [--sans-moteur]
Code de sortie : 0 si tout passe, 1 sinon (une ligne par défaut).
"""
import argparse
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import re
import subprocess
import sys
import zipfile

sys.path.insert(0, str(Path(__file__).resolve().parent))
from export_sources import SOURCE_PATHS
from gdd_contracts import check_contracts

REPO = Path(__file__).resolve().parents[2]
# Dossiers embarqués en bloc par le filtre d'inclusion, sans déclaration fichier par fichier.
RAW_FOLDERS = ('assets/animations/', 'assets/decor/', 'assets/audio/', 'assets/tombs/')
MAX_PARSED = 12


def read(path):
    return path.read_text(encoding='utf-8-sig')


def export_lists(project):
    """Les trois listes doivent dire la même chose, et couvrir tout script chargé par un script déclaré."""
    faults = []
    declared = set(SOURCE_PATHS)
    preset = read(project / 'export_presets.cfg')
    selected = set(re.findall(r'"res://([^"\n]+)"', preset.split('include_filter=')[0]))
    included = set(re.search(r'include_filter="([^"]*)"', preset).group(1).split(','))
    powershell = set()
    script = read(project / 'Exporter_Windows.ps1')
    # Boucles « foreach ($x in @('a','b')) { $sourcePaths += … "…$x…" } » : une ligne par valeur.
    for variable, values, body in re.findall(r"foreach \(\$(\w+) in @\(((?:'[^']*',?\s*)+)\)\) \{([^{}]*(?:\$\{\w+\}[^{}]*)*)\}", script):
        for value in re.findall(r"'([^']*)'", values):
            expanded = body.replace('${' + variable + '}', value).replace('$' + variable, value)
            assets = {name.replace('\\', '/') for name in re.findall(r'"([^"$]+\.\w+)"', expanded)}
            powershell |= assets | ({name + '.import' for name in assets} if '"$asset.import"' in expanded else set())
    for line in script.splitlines():
        if re.match(r'\s*\$sourcePaths\s*\+?=\s*@\(', line):
            powershell |= {name.replace('\\', '/') for name in re.findall(r"'([^']+)'", line)}

    def listed(names):
        return {name for name in names if not name.startswith(RAW_FOLDERS)}

    for name in sorted(listed(declared) - powershell):
        faults.append(f'{name} : absent de $sourcePaths (Exporter_Windows.ps1)')
    for name in sorted(listed(powershell) - declared):
        faults.append(f'{name} : absent de SOURCE_PATHS (export_sources.py)')
    for name in sorted(listed(declared | powershell)):
        if Path(name).suffix in {'.gd', '.tscn', '.png'} and name not in selected:
            faults.append(f'{name} : absent de export_files (export_presets.cfg)')
    for name in sorted(declared | powershell | selected):
        if not (project / name).is_file():
            faults.append(f'{name} : déclaré pour l’export mais absent du projet')
    for name in sorted(item for item in declared if item.endswith('.gd') and (project / item).is_file()):
        for target in re.findall(r'(?:preload|load)\(\s*"res://([^"%]+\.(?:gd|tscn))"', read(project / name)):
            if target not in declared and target not in included:
                faults.append(f'{target} : chargé par {name} mais absent des listes d’export')
    return sorted(set(faults))


def project_version(project):
    return re.search(r'config/version="([^"]+)"', read(project / 'project.godot')).group(1)


def versions(repo):
    project = repo / 'prototype'
    version = project_version(project)
    places = {
        'prototype/Exporter_Windows.ps1': r"\$Version = '([^']+)'",
        'prototype/export_presets.cfg': r'export_path="[^"]*_v([\d.]+)_Windows',
        'prototype/distribution/LIRE_MOI.txt': r'^Version : ([\d.]+)',
    }
    faults = []
    for name, pattern in places.items():
        found = re.search(pattern, read(repo / name), re.MULTILINE)
        if found is None or found.group(1) != version:
            faults.append(f'{name} : version {found.group(1) if found else "introuvable"} au lieu de {version}')
    return faults


def publication(repo):
    """Documents qui ne sont dus qu'au moment de publier."""
    version = project_version(repo / 'prototype')
    compact = version.replace('.', '')
    faults = []
    first = re.search(r'\*\*Prototype v([\d.]+)\*\*', read(repo / 'README.md'))
    if first is None or first.group(1) != version:
        faults.append(f'README.md : la première annonce n’est pas la v{version}')
    notes = repo / f'design/essais/v{compact}_release_notes.md'
    if not notes.is_file():
        faults.append(f'{notes.relative_to(repo).as_posix()} : notes de version absentes')
    gdd = read(repo / 'For_the_Fortress_GDD.md')
    if f'| {version} |' not in gdd:
        faults.append(f'For_the_Fortress_GDD.md : journal des versions (section 66) sans ligne {version}')
    entry = re.search(r'^Version (\d+\.\d+) — [^\n]*jeu ' + re.escape(version), gdd, re.MULTILINE)
    if entry is None:
        faults.append(f'For_the_Fortress_GDD.md : aucune entrée « Version 1.xx — … jeu {version} »')
        return faults
    with zipfile.ZipFile(repo / 'For_the_Fortress_GDD.docx') as archive:
        text = re.sub(r'<[^>]+>', '', archive.read('word/document.xml').decode('utf-8')).replace('\u00a0', ' ')
    count = text.count(f'Version {entry.group(1)} — ')
    if count != 1:
        faults.append(f'For_the_Fortress_GDD.docx : « Version {entry.group(1)} — » présent {count} fois au lieu d’une')
    return faults


def contracts(repo):
    try:
        check_contracts(repo)
    except (ValueError, IndexError, KeyError, StopIteration) as error:
        return [f'Contrats du GDD : {error or type(error).__name__}']
    return []


def changed_scripts(repo):
    output = subprocess.run(['git', '-c', 'core.quotepath=off', 'status', '--porcelain', '--untracked-files=all', '--', 'prototype/scripts', 'prototype/tests'],
                            cwd=repo, capture_output=True, text=True, encoding='utf-8', check=True).stdout
    names = [line[3:].split(' -> ')[-1].strip('"') for line in output.splitlines()]
    return [name for name in names if name.endswith('.gd') and (repo / name).is_file()]


def parse_scripts(repo, names):
    """Analyse sans exécution : aucun profil de joueur n'est lu, aucune fenêtre n'est ouverte."""
    engine = repo.parent / '.tools/Godot-4.7.2/Godot_v4.7.2-stable_win64_console.exe'
    if not engine.is_file():
        return ['Moteur Godot introuvable : ' + str(engine)]

    def parse(name):
        resource = 'res://' + name.removeprefix('prototype/')
        result = subprocess.run([str(engine), '--headless', '--path', str(repo / 'prototype'), '--check-only', '--script', resource],
                                capture_output=True, text=True, encoding='utf-8', errors='replace', timeout=60,
                                creationflags=getattr(subprocess, 'CREATE_NO_WINDOW', 0))
        log = result.stdout + result.stderr
        if result.returncode != 0 or re.search(r'SCRIPT ERROR|Parse Error', log):
            lines = [line.strip() for line in log.splitlines() if 'rror' in line or line.strip().startswith('at:')]
            return f'{name} : ' + ' | '.join(lines[:4])
        return None

    with ThreadPoolExecutor(max_workers=4) as pool:
        return [fault for fault in pool.map(parse, names[:MAX_PARSED]) if fault]


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument('--publication', action='store_true', help='Contrôler aussi README, notes de version, GDD et docx.')
    parser.add_argument('--sans-moteur', action='store_true', help='Ne pas analyser les scripts modifiés avec Godot.')
    args = parser.parse_args()
    for stream in (sys.stdout, sys.stderr):
        stream.reconfigure(encoding='utf-8')
    faults = export_lists(REPO / 'prototype') + versions(REPO) + contracts(REPO)
    if args.publication:
        faults += publication(REPO)
    scripts = [] if args.sans_moteur else changed_scripts(REPO)
    if scripts:
        faults += parse_scripts(REPO, scripts)
    for fault in faults:
        print('DÉFAUT ' + fault)
    skipped = max(0, len(scripts) - MAX_PARSED)
    print(f'CONTROLE ok={not faults} defauts={len(faults)} scripts_analyses={len(scripts) - skipped} scripts_non_analyses={skipped}')
    return 1 if faults else 0


if __name__ == '__main__':
    sys.exit(main())
