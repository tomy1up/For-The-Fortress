"""Cas de la garde des commandes : python .claude/hooks/test_garde_commandes.py"""
import unittest

from garde_commandes import judge

GODOT = '"C:/Projet/.tools/Godot-4.7.2/Godot_v4.7.2-stable_win64_console.exe"'
DENIED = [
    GODOT + ' --path prototype --screen 1',
    'G=/c/Projet/.tools/Godot-4.7.2/Godot_v4.7.2-stable_win64_console.exe; "$G" --path prototype',
    'cd "/c/Projet/For the Fortress!" && timeout 60 ' + GODOT + ' --path prototype',
    'dist/v/For_the_Fortress.exe --screen 1 -- "--capture=a.png"',
    './For_the_Fortress.exe &',
    'for n in 1 2; do ./For_the_Fortress.exe --capture=$n; done',
    'cmd //c prototype/Lancer_le_prototype.cmd',
    'powershell.exe -NoProfile -Command "& \'C:\\jeu\\For_the_Fortress.exe\' --screen 1"',
    'bash -c "./For_the_Fortress.exe"',
    'python prototype/tests/visual_regression.py --visible',
    'python prototype/tests/verify_windows_export.py a.zip --destination d --screen 1',
    'git reset --hard', 'git -C "/c/Projet/For the Fortress!" reset --hard HEAD~1', 'git clean -fd', 'git checkout -- a.gd', 'git checkout .',
    'git checkout HEAD -- prototype', 'git restore a.gd', 'git restore --staged --worktree a.gd', 'git stash drop', 'git stash clear', 'git switch -f main',
    'git tag -d v0.331', 'git tag -fa v0.331 -m x', 'git branch -D art/codex', 'git push origin --delete v0.331', 'git push origin :art/codex', 'git push --force-with-lease',
    'gh release delete v0.331', 'gh api -X DELETE repos/a/b/git/refs/tags/v1', 'sh -c "git checkout ."', 'echo a && git reset --hard',
]
ALLOWED = [
    GODOT + ' --headless --path prototype --script res://tests/a.gd', GODOT + ' --version',
    'python prototype/tests/hidden_desktop.py dist/v/For_the_Fortress.exe --screen 1 -- "--capture=a.png"',
    'python prototype/tests/visual_regression.py --exe dist/v/For_the_Fortress.exe',
    'python prototype/tests/verify_windows_export.py a.zip --destination d --screen 1 --background',
    'python prototype/tests/run_regression.py 2>&1 | tail -5', 'taskkill //F //IM For_the_Fortress.exe', 'grep -rn "For_the_Fortress.exe" prototype',
    'git commit -m "Fix git reset --hard; For_the_Fortress.exe launch"', 'ls C:/Projet/.tools/Godot-4.7.2', "cat > a.md <<'EOF'\nFor_the_Fortress.exe --screen 1\ngit reset --hard\nEOF",
    'git status', 'git checkout main', 'git checkout -b essai', 'git restore --staged a.gd', 'git reset -q', 'git stash push -m a', 'git stash pop', 'git clean -nd',
    'git tag -a v0.332 -m "Prototype"', 'git push origin main v0.332', 'git branch --list', 'git diff -- a.gd', 'git merge origin/art/codex',
    'gh release create v0.332 a.zip --prerelease', 'gh release view v0.332', 'powershell.exe -NoProfile -ExecutionPolicy Bypass -File prototype/Exporter_Windows.ps1 -Version 0.332',
]


class GuardTests(unittest.TestCase):
    def test_denied(self):
        for command in DENIED:
            with self.subTest(command=command):
                self.assertEqual(judge(command)[0], 'deny')

    def test_allowed(self):
        for command in ALLOWED:
            with self.subTest(command=command):
                self.assertEqual(judge(command), (None, None))

    def test_visible_on_request(self):
        self.assertEqual(judge('FORTRESS_VISIBLE=1 ' + GODOT + ' --path prototype --screen 1')[0], 'ask')
        self.assertEqual(judge('FORTRESS_VISIBLE=1 git reset --hard')[0], 'deny')


if __name__ == '__main__':
    unittest.main()
