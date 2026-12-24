"""Partie cachée de l'Éclaireur gobelin, à partir des peintures de prepare.py. Aucune partie visible n'est modifiée.
Sud-est : sous le menton, l'écharpe continue en rouge sombre ; sans cela, deux bouts du trait du visage y restaient en taches noires."""
import sys
from pathlib import Path

D = Path(__file__).resolve().parent
sys.path.insert(0, str(D.parents[3] / "prototype/tools/animation_3d"))
import retouche as r

p = r.lit(D / "peinture_se_codex.png")
m = r.Morceau(p.shape)
m.plein([(296, 186), (322, 200), (345, 226), (374, 250), (362, 266), (340, 268), (318, 244), (300, 218)], (120, 34, 34))
r.ecrit(m.image(), D.parent / "entiere_se_buste.png", net=True)
