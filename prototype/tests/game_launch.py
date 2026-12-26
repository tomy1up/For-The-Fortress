"""Lancement du jeu par le vérificateur du paquet, avec reprise des démarrages que Windows a fait échouer.

Le 26 décembre 2026, quatre lancements sur plusieurs milliers se sont arrêtés dès le démarrage avec le code 0xC06D007F (fonction introuvable dans une bibliothèque) :
un par vérification complète du paquet v0.344 (trois, à charge forte puis modérée), un avec le moteur Godot seul sur une autre branche. Jamais relevé avant ce jour ;
cause exacte non trouvée : 3 000 démarrages coupés à 0,1 s n'en montrent aucun, en v0.343 comme en v0.344. Le jeu n'a alors rien exécuté : ni message, ni journal. Seul ce cas est repris, et chaque reprise est inscrite dans `verification.json`.
Tout autre arrêt, ou un jeu qui a commencé à écrire, reste un échec.
"""
import subprocess
from pathlib import Path

NEVER_STARTED = 0xC06D007F
MAX_RESTARTS = 2


def never_started(completed, log: Path) -> bool:
    return completed.returncode == NEVER_STARTED and not (completed.stdout or completed.stderr) and not log.exists()


def run_game(command, log: Path, run=subprocess.run, **options):
    """Renvoie (résultat du dernier lancement, nombre de reprises)."""
    for restarts in range(MAX_RESTARTS + 1):
        completed = run(command, **options)
        if not never_started(completed, log):
            break
    return completed, restarts
