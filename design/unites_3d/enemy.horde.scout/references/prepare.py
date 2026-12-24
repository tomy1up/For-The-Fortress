"""Peintures de l'Éclaireur gobelin, découpées dans la planche de Codex design/essais/eclaireurs_v0326/scout_gobelin.png. Lancer avant retouches.py.
Aucun changement d'échelle : les quatre vues sont recentrées sur la ceinture, à la même hauteur. Écrit references/peinture_VUE_codex.png."""
from pathlib import Path

import cv2
import numpy as np

D = Path(__file__).resolve().parent
L, H, CX, CY = 580, 640, 290, 330
CEINTURE = {"ne": (905, 315), "nw": (370, 315), "se": (950, 980), "sw": (285, 993)}  # milieu de la ceinture dans la planche

p = cv2.imdecode(np.fromfile(D.parents[2] / "essais/eclaireurs_v0326/scout_gobelin.png", "uint8"), cv2.IMREAD_UNCHANGED)
n, lab, st, _ = cv2.connectedComponentsWithStats((p[..., 3] > 127).astype(np.uint8))
for v, (x, y) in CEINTURE.items():
    m = (lab == lab[y, x]).astype(np.uint8)
    m = cv2.dilate(m, np.ones((3, 3), np.uint8))  # le bord adouci du trait, sans les poussières de couleur autour
    a = p.astype(np.float32)
    a[..., 3] *= m
    bord = cv2.erode((lab == lab[y, x]).astype(np.uint8), np.ones((5, 5), np.uint8)) == 0
    a[bord, :3] = np.minimum(a[bord, :3], a[bord, :3].mean(-1, keepdims=True).clip(0, 40))  # frange colorée du détourage : noir du trait
    a[~bord & (a[..., 3] > 200), 3] = 255
    s = np.zeros((H, L, 4), np.uint8)
    y0, x0 = y - CY, x - CX
    ys, xs = max(0, -y0), max(0, -x0)
    c = a[max(0, y0):y0 + H, max(0, x0):x0 + L]
    s[ys:ys + c.shape[0], xs:xs + c.shape[1]] = c.round()
    cv2.imencode(".png", s)[1].tofile(D / f"peinture_{v}_codex.png")
    q = np.nonzero(s[..., 3] > 127)
    print(v, "x", q[1].min(), q[1].max(), "y", q[0].min(), q[0].max())
