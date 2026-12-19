"""Contrôle de fin de tour (hook Stop).

Lance prototype/tests/quick_check.py si le code, l'export ou le GDD ont changé depuis le dernier contrôle réussi.
En cas de défaut, sort avec le code 2 : l'agent reçoit la liste et corrige. Après trois renvois dans le même tour,
il laisse l'agent s'arrêter et prévient le porteur, pour éviter une boucle sans fin.
"""
import hashlib
import json
from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[2]
WATCHED = ['prototype/scripts', 'prototype/tests', 'prototype/scenes', 'prototype/project.godot', 'prototype/export_presets.cfg',
           'prototype/Exporter_Windows.ps1', 'prototype/distribution', 'For_the_Fortress_GDD.md']
MAX_RETURNS = 3


def git(*arguments):
    return subprocess.run(['git', '-c', 'core.quotepath=off', *arguments], cwd=ROOT, capture_output=True, check=True).stdout


def fingerprint():
    """Empreinte du contenu réel : un simple commit ne la change pas."""
    digest = hashlib.sha256()
    names = git('ls-files', '-z', '--cached', '--others', '--exclude-standard', '--', *WATCHED).decode('utf-8').split('\0')
    for name in sorted(set(filter(None, names))):
        path = ROOT / name
        digest.update(name.encode('utf-8') + b'\0')
        digest.update(hashlib.sha256(path.read_bytes()).digest() if path.is_file() else b'absent')
    return digest.hexdigest()


def main():
    for stream in (sys.stdin, sys.stdout, sys.stderr):
        stream.reconfigure(encoding='utf-8')
    event = json.load(sys.stdin)
    store = ROOT / git('rev-parse', '--git-dir').decode('utf-8').strip() / 'claude-controle-rapide.json'
    try:
        state = json.loads(store.read_text(encoding='utf-8'))
    except (OSError, ValueError):
        state = {}
    current = fingerprint()
    if state.get('passed') == current:
        return 0
    session = str(event.get('session_id', ''))
    returns = state.get('returns', 0) if event.get('stop_hook_active') and state.get('session') == session else 0
    check = subprocess.run([sys.executable, str(ROOT / 'prototype/tests/quick_check.py')], cwd=ROOT, capture_output=True, text=True, encoding='utf-8', errors='replace')
    if check.returncode == 0:
        store.write_text(json.dumps({'passed': current}), encoding='utf-8')
        return 0
    log = (check.stdout + check.stderr)[-4000:]
    state.update(session=session, returns=returns + 1)
    store.write_text(json.dumps(state), encoding='utf-8')
    if returns >= MAX_RETURNS:
        print(json.dumps({'systemMessage': 'Le contrôle rapide échoue toujours après trois corrections. Ne pas publier en l’état.\n' + log}, ensure_ascii=False))
        return 0
    print('Contrôle rapide en échec. Corriger ces défauts, ou les signaler au porteur s’ils ne viennent pas de ce travail :\n' + log, file=sys.stderr)
    return 2


if __name__ == '__main__':
    sys.exit(main())
