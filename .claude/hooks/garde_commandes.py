"""Garde des commandes (hook PreToolUse).

Refuse deux familles de commandes avant leur exécution :
- un lancement du jeu ou de Godot qui ouvrirait une fenêtre chez le porteur (490 fenêtres le 11 décembre 2026) ;
- une commande Git ou GitHub qui détruit du travail non commité, un tag, une branche ou une release.

Le contrôle lit le texte de la commande : un lancement caché dans un script lui échappe.
Si le porteur demande à voir le jeu, préfixer la commande par FORTRESS_VISIBLE=1 : sa confirmation est alors demandée.
"""
import json
import re
import shlex
import sys

HIDDEN = 'Passer par : python prototype/tests/hidden_desktop.py <commande>.'
WRAPPERS = {'nohup', 'time', 'exec', 'command', 'env', 'start', 'start-process', '&', '(', '{', '!', 'do', 'then', 'else', 'if', 'while', 'sudo', 'winpty'}


def split_commands(text):
    """Découpe en commandes simples, hors guillemets ; les corps de heredoc sont ignorés."""
    text = re.sub(r'\\\r?\n|`\r?\n', ' ', text)
    text = re.sub(r"<<-?\s*(['\"]?)(\w+)\1([^\n]*)\n.*?^\s*\2\s*$", r'\3', text, flags=re.DOTALL | re.MULTILINE)
    commands, current, quote, index = [], '', None, 0
    while index < len(text):
        char = text[index]
        if quote:
            current += char
            if char == quote:
                quote = None
        elif char in '"\'':
            quote = char
            current += char
        elif char in ';\n|' or (char == '&' and text[index - 1:index] != '>' and text[index + 1:index + 2] != '>' and (current.strip() or text[index + 1:index + 2] == '&')):
            commands.append(current)
            current = ''
        else:
            current += char
        index += 1
    commands.append(current)
    # Substitutions $(...) : leur contenu est aussi une commande.
    commands += [inner for item in list(commands) for inner in re.findall(r'\$\(([^()]*)\)', item)]
    return [item.strip() for item in commands if item.strip()]


def tokens(command):
    command = command.replace('\\', '/')
    try:
        return shlex.split(command, posix=True)
    except ValueError:
        return command.replace('"', ' ').replace("'", ' ').split()


def strip_prefixes(words, variables):
    """Retire affectations et enveloppes ; mémorise les variables pour résoudre "$GODOT"."""
    visible = False
    while words:
        assignment = re.fullmatch(r'\$?(?:env:)?(\w+)=(.*)', words[0], re.DOTALL)
        if assignment:
            variables[assignment[1]] = assignment[2]
            visible = visible or words[0] == 'FORTRESS_VISIBLE=1'
            words = words[1:]
        elif words[0].lower() in WRAPPERS or (words[0] == '//c' or words[0] == '/c'):
            words = words[1:]
        elif words[0].lower() in {'cmd', 'cmd.exe'}:
            words = words[1:]
        elif words[0] == 'timeout' and len(words) > 2:
            words = words[2:]
        elif words[0].lower() == '-filepath':
            words = words[1:]
        else:
            break
    if words:
        reference = re.fullmatch(r'\$\{?(\w+)\}?', words[0])
        if reference and reference[1] in variables:
            words = [variables[reference[1]].replace('\\', '/')] + words[1:]
    return words, visible


def window_fault(words):
    head = words[0].lstrip('({').rsplit('/', 1)[-1].lower()
    options = {word.lower() for word in words[1:]}
    if re.fullmatch(r'godot.*\.exe|godot', head):
        if not options & {'--headless', '--version', '--help'}:
            return 'Godot ouvrirait une fenêtre chez le porteur. Ajouter --headless pour un test. ' + HIDDEN
    elif head in {'for_the_fortress.exe', 'for_the_fortress'} or re.fullmatch(r'lancer_\w+\.cmd', head):
        return 'Le jeu ouvrirait une fenêtre chez le porteur. ' + HIDDEN
    elif re.fullmatch(r'(python|py)[\d.]*(\.exe)?', head):
        script = next((word.rsplit('/', 1)[-1].lower() for word in words[1:] if word.lower().endswith('.py')), '')
        if script == 'visual_regression.py' and '--visible' in options:
            return 'La régression visuelle ouvrirait environ 250 fenêtres. Retirer --visible : le bureau caché est le mode par défaut.'
        if script == 'verify_windows_export.py' and not options & {'--background', '--help', '-h'}:
            return 'La vérification du paquet ouvrirait de vraies fenêtres de jeu. Ajouter --background.'
    return None


def destructive_fault(words):
    head = words[0].lstrip('({').rsplit('/', 1)[-1].lower().removesuffix('.exe')
    if head == 'gh':
        if words[1:3] in (['release', 'delete'], ['release', 'delete-asset'], ['repo', 'delete']):
            return 'Suppression sur GitHub : réservée au porteur.'
        if words[1:2] == ['api'] and any(words[i].upper() in {'-XDELETE', '--METHOD=DELETE'} or (words[i].upper() in {'-X', '--METHOD'} and words[i + 1:i + 2] and words[i + 1].upper() == 'DELETE') for i in range(2, len(words))):
            return 'Suppression sur GitHub : réservée au porteur.'
        return None
    if head != 'git':
        return None
    rest = words[1:]
    while rest and rest[0].startswith('-'):
        rest = rest[2:] if rest[0] in {'-C', '-c', '--git-dir', '--work-tree'} else rest[1:]
    if not rest:
        return None
    action, options = rest[0], rest[1:]
    short = ''.join(option[1:] for option in options if re.fullmatch(r'-[A-Za-z]+', option))
    lost = 'Cette commande efface du travail non commité. Commiter, ou mettre de côté avec git stash push.'
    if action == 'reset' and '--hard' in options:
        return lost
    if action == 'clean' and not ('n' in short or '--dry-run' in options):
        return lost
    if action == 'checkout' and ('--' in options or '.' in options or 'f' in short or '--force' in options):
        return lost
    if action == 'switch' and ('f' in short or {'--force', '--discard-changes'} & set(options)):
        return lost
    if action == 'restore' and not ('--staged' in options or 'S' in short) or action == 'restore' and ('--worktree' in options or 'W' in short):
        return lost
    if action == 'stash' and options[:1] and options[0] in {'drop', 'clear'}:
        return lost
    if action == 'branch' and ('D' in short or 'd' in short or '--delete' in options):
        return 'Suppression de branche : réservée au porteur.'
    if action == 'tag' and ('d' in short or 'f' in short or {'--delete', '--force'} & set(options)):
        return 'Suppression ou réécriture de tag : réservée au porteur.'
    if action == 'push' and ('d' in short or 'f' in short or {'--delete', '--mirror', '--prune', '--force', '--force-with-lease', '--force-if-includes'} & set(options)
                             or any(re.match(r'\+|:.', option) or option.startswith('--force-with-lease=') for option in options)):
        return 'Suppression distante ou push forcé : réservé au porteur.'
    if action == 'worktree' and options[:1] == ['remove']:
        return 'Suppression d’une copie de travail : réservée au porteur.'
    return None


def judge(text, depth=0):
    """Renvoie (décision, raison) ; décision vaut None, 'deny' ou 'ask'."""
    variables, asked = {}, None
    for command in split_commands(text):
        words, visible = strip_prefixes(tokens(command), variables)
        if not words:
            continue
        head = words[0].rsplit('/', 1)[-1].lower().removesuffix('.exe')
        if head in {'bash', 'sh', 'powershell', 'pwsh', 'eval'} and depth < 3:
            for position, word in enumerate(words):
                if head == 'eval' or word.lower() in {'-c', '-lc', '-command'}:
                    decision, reason = judge(' '.join(words[position + 1:]), depth + 1)
                    if decision == 'deny':
                        return decision, reason
                    asked = asked or reason
                    break
        reason = destructive_fault(words)
        if reason:
            return 'deny', reason
        reason = window_fault(words)
        if reason and not visible:
            return 'deny', reason
        if reason:
            asked = 'Ouvrir le jeu à l’écran maintenant ? La fenêtre prendra le clavier et la souris.'
    return ('ask', asked) if asked else (None, None)


def main():
    sys.stdin.reconfigure(encoding='utf-8')
    sys.stdout.reconfigure(encoding='utf-8')
    text = json.load(sys.stdin).get('tool_input', {}).get('command', '')
    decision, reason = judge(text) if isinstance(text, str) else (None, None)
    if decision:
        print(json.dumps({'hookSpecificOutput': {'hookEventName': 'PreToolUse', 'permissionDecision': decision,
                                                 'permissionDecisionReason': reason}}, ensure_ascii=False))


if __name__ == '__main__':
    main()
