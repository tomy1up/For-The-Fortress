"""Reprise d'un démarrage raté par Windows : seulement si le jeu n'a rien exécuté, et jamais sans fin."""
import tempfile
import unittest
from pathlib import Path
from subprocess import CompletedProcess

from game_launch import MAX_RESTARTS, NEVER_STARTED, run_game


class GameLaunchTests(unittest.TestCase):
    def launch(self, *outcomes, log_written=False):
        calls = []
        with tempfile.TemporaryDirectory() as folder:
            log = Path(folder) / "cas.log"

            def fake(command, **options):
                if log_written:
                    log.write_text("Godot Engine", encoding="utf-8")
                code, text = outcomes[min(len(calls), len(outcomes) - 1)]
                calls.append(command)
                return CompletedProcess(command, code, text, "")

            completed, restarts = run_game(["jeu"], log, run=fake)
        self.assertEqual(restarts, len(calls) - 1)
        return completed.returncode, restarts

    def test_normal_launch_runs_once(self):
        self.assertEqual(self.launch((0, "CAPTURE_RESULT=0")), (0, 0))

    def test_failed_start_is_retried(self):
        self.assertEqual(self.launch((NEVER_STARTED, ""), (0, "CAPTURE_RESULT=0")), (0, 1))

    def test_repeated_failed_start_stays_a_failure(self):
        self.assertEqual(self.launch((NEVER_STARTED, "")), (NEVER_STARTED, MAX_RESTARTS))

    def test_crash_after_start_is_not_retried(self):
        self.assertEqual(self.launch((NEVER_STARTED, "Godot Engine v4.7.2")), (NEVER_STARTED, 0))
        self.assertEqual(self.launch((NEVER_STARTED, ""), log_written=True), (NEVER_STARTED, 0))

    def test_other_errors_are_not_retried(self):
        for code in (1, 3221225477, -1):
            self.assertEqual(self.launch((code, "")), (code, 0))


if __name__ == "__main__":
    unittest.main()
