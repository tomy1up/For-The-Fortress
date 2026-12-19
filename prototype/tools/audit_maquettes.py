"""Audit de la boîte de Codex : quelles livraisons acceptées n'ont pas encore de trace d'intégration ?

Lit la section « Ouvert » de ECHANGES_CODEX_VERS_CLAUDE.md sur la branche de Codex et relève les entrées portant un accord.
Une entrée est considérée branchée si l'une de ses références de commit figure dans le GDD ou dans une fiche de Claude Code.
Une entrée acceptée sans référence est listée à part : elle demande une lecture.

Usage : python prototype/tools/audit_maquettes.py [--boite origin/art/codex] [--depot <commit>] [--depuis AAAA-MM-JJ] [--tout]
Code de sortie : 0 si rien ne manque, 1 s'il reste des entrées sans trace.
"""
import argparse
from pathlib import Path
import re
import subprocess
import sys

REPO = Path(__file__).resolve().parents[2]
BOX = 'ECHANGES_CODEX_VERS_CLAUDE.md'
AGREEMENT = re.compile(r'accept[ée]|accord (?:provisoire|de principe|du porteur)|valid[ée]e?s?\b(?! par (?:le )?validateur)|le porteur valide', re.IGNORECASE)
REFUSAL = re.compile(r'(?:non|pas|jamais|sans être) (?:encore )?(?:accept|valid)|en attente (?:de l’avis|de l\'avis|de l’accord|du porteur)', re.IGNORECASE)
REFERENCE = re.compile(r'(?<![0-9a-z])(?=[0-9a-f]*\d)[0-9a-f]{7,10}(?![0-9a-z])')


def git(*arguments):
    return subprocess.run(['git', '-c', 'core.quotepath=off', *arguments], cwd=REPO, capture_output=True, check=True).stdout.decode('utf-8', 'replace')


def entries(text):
    opened = text.split('\n## Ouvert', 1)[1].split('\n## Traité', 1)[0]
    return [block for block in re.split(r'\n(?=### )', opened) if block.startswith('### ')]


def corpus(commit):
    """GDD et fiches de Claude Code ; les fiches Visuel* et les essais sont écrits par Codex et ne prouvent rien."""
    names = [name for name in git('ls-tree', '-r', '--name-only', commit, '--', 'design').splitlines()
             if re.fullmatch(r'design/(?!Visuel)[^/]+\.md', name)] + ['For_the_Fortress_GDD.md']
    return '\n'.join(git('show', f'{commit}:{name}') for name in names)


def main():
    for stream in (sys.stdout, sys.stderr):
        stream.reconfigure(encoding='utf-8')
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument('--boite', default='origin/art/codex', help='Commit ou branche où lire la boîte de Codex.')
    parser.add_argument('--depot', default='HEAD', help='Commit dont les fiches et le GDD servent de preuve.')
    parser.add_argument('--depuis', default='2026-12-01', help='Ignorer les entrées plus anciennes (défaut : 2026-12-01, les précédentes ont été relues à la main les 11 et 17 décembre 2026).')
    parser.add_argument('--tout', action='store_true', help='Lister aussi les entrées ouvertes sans accord relevé.')
    args = parser.parse_args()
    found = set(REFERENCE.findall(corpus(args.depot)))
    missing, unreferenced, silent, done = [], [], [], 0
    for block in entries(git('show', f'{args.boite}:{BOX}')):
        title = block.splitlines()[0].removeprefix('### ')
        if re.search(r'\((?:traité|clos)\)\s*$', title) or title[:10] < args.depuis:
            continue
        if not AGREEMENT.search(block) or REFUSAL.search(block):
            silent.append(title)
            continue
        references = REFERENCE.findall(block)
        if not references:
            unreferenced.append(title)
        elif any(a.startswith(b[:7]) or b.startswith(a[:7]) for a in references for b in found):
            done += 1
        else:
            missing.append(f'{title} [{", ".join(dict.fromkeys(references))}]')
    for label, group in (('ACCEPTÉES SANS TRACE D’INTÉGRATION', missing), ('ACCEPTÉES SANS RÉFÉRENCE, À LIRE', unreferenced),
                         ('OUVERTES SANS ACCORD RELEVÉ', silent if args.tout else [])):
        if group:
            print(f'{label} ({len(group)})')
            print('\n'.join('  ' + line for line in group))
    print(f'AUDIT branchees={done} sans_trace={len(missing)} a_lire={len(unreferenced)} sans_accord={len(silent)}')
    return 1 if missing or unreferenced else 0


if __name__ == '__main__':
    sys.exit(main())
