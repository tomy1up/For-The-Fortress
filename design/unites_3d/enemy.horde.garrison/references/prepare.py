"""Peintures du Capitaine orc, à partir des dessins de Codex déjà dans le dépôt (design/essais/garnison). Lancer avant retouches.py.
Sud-est : capitaine_orc_v001.png (999 px de haut), réduit. Les trois autres vues n'existent qu'en 218 px de haut : agrandies 2,95 fois,
bords resserrés sans halo. De dos, garde serrée (orientations/v3), jugée « bien mieux » par le porteur le 15 novembre 2026.
Écrit references/peinture_VUE_codex.png : même toile, même hauteur de personnage, semelles sur la même ligne."""
from pathlib import Path

import cv2
import numpy as np

D = Path(__file__).resolve().parent
G = D.parents[2] / "essais" / "garnison"
L, H, HAUT, SOL = 780, 700, 643, 672
SOURCES = {"se": G / "capitaine_orc_v001.png", "sw": G / "orientations/so.png", "ne": G / "orientations/v3/ne.png", "nw": G / "orientations/v3/no.png"}


def boite(al):
    y, x = np.where(al > 127)
    return x.min(), y.min(), x.max() + 1, y.max() + 1


for v, f in SOURCES.items():
    a = cv2.imdecode(np.fromfile(f, "uint8"), cv2.IMREAD_UNCHANGED).astype(np.float32)
    x0, y0, x1, y1 = boite(a[..., 3])
    e = HAUT / (y1 - y0)
    a[..., :3] *= a[..., 3:] / 255  # couleurs prémultipliées : pas de liseré du fond
    if e < 1:
        a = cv2.GaussianBlur(a, (0, 0), .35 / e)
    m = np.float32([[e, 0, L / 2 - e * (x0 + x1) / 2], [0, e, SOL - e * y1]])
    b = cv2.warpAffine(a, m, (L, H), flags=cv2.INTER_CUBIC).clip(0, 255)
    if e > 1:  # le bord flou d'un agrandissement redevient franc ; jamais au-delà des valeurs voisines, donc sans halo
        k = np.ones((7, 7), np.uint8)
        bas, haut = cv2.erode(b, k), cv2.dilate(b, k)
        b = np.clip(b + 1.6 * (b - cv2.GaussianBlur(b, (0, 0), 2.2)), bas, haut)
    al = b[..., 3:]
    b[..., :3] = np.where(al > 1, b[..., :3] * 255 / np.maximum(al, 1), 0).clip(0, 255)
    cv2.imencode(".png", b.round().astype(np.uint8))[1].tofile(D / f"peinture_{v}_codex.png")
    print(v, "échelle", round(e, 3), "boîte", [int(i) for i in boite(b[..., 3])])
