"""Avant | après de deux jeux de planches d'une unité, quatre directions en colonnes. python avant_apres.py UNITE DOSSIER_AVANT DOSSIER_APRES SORTIE.webm
À l'allure du jeu à ×1,5 (vitesse minimale), puis au ralenti ×0,5. Lit « jeu » de unite.json et la foulée des planches."""
import json
import sys
from pathlib import Path

import cv2
import numpy as np
from PIL import Image

import commun as c

u, A, B, sortie = sys.argv[1], Path(sys.argv[2]), Path(sys.argv[3]), sys.argv[4]
VUES = (("se", "sud-est"), ("sw", "sud-ouest"), ("ne", "nord-est"), ("nw", "nord-ouest"))
jeu = c.charge(u)["jeu"]
an = json.load(open(B / "animation.json", encoding="utf-8"))["animations"]["walk"]; N, (w0, h0) = an["frames"], an["frame_size"]
CPS = jeu["vitesse"] * 30.187 / (an["stride"] * jeu["taille"])  # cycles par seconde à ×1
FOND = np.array([86, 98, 74], np.float32); Z = 2.1; T = 44
P = {(k, v): np.array(Image.open(d / f"walk_{v}.png").convert("RGBA")).astype(np.float32) for k, d in ((0, A), (1, B)) for v, _ in VUES}
al = np.max([p[..., 3].reshape(h0, N, w0).max(1) for p in P.values()], 0) > 8; ys, xs = np.nonzero(al)
x0, x1, y0, y1 = xs.min() - 3, xs.max() + 4, ys.min() - 3, ys.max() + 4; w, h = int((x1 - x0) * Z), int((y1 - y0) * Z)
def poses(p):
    r = []
    for k in range(N):
        q = p[y0:y1, k * w0 + x0:k * w0 + x1]; a = q[..., 3:] / 255
        r.append(cv2.resize(q[..., :3] * a + FOND * (1 - a), (w, h), interpolation=cv2.INTER_CUBIC).clip(0, 255).astype(np.uint8))
    return r
C = {k: poses(p) for k, p in P.items()}
H = 2 * (h + T) + 40  # bande du bas : allure affichée
vid = cv2.VideoWriter(sortie, cv2.VideoWriter_fourcc(*"VP90"), 60, (4 * w, H))
t = 0.
for sec, vit, nom in ((8, 1.5, "vitesse du jeu x1,5"), (10, .5, "ralenti x0,5")):
    for i in range(60 * sec):
        t += CPS * vit / 60; k = int(t * N) % N
        im = np.zeros((H, 4 * w, 3), np.uint8); im[:] = FOND.astype(np.uint8)
        for l in (0, 1):
            for q, (v, n) in enumerate(VUES):
                im[l * (h + T) + T:(l + 1) * (h + T), q * w:(q + 1) * w] = C[l, v][k]
                cv2.putText(im, ("AVANT " if l == 0 else "APRES ") + n, (q * w + 12, l * (h + T) + 31), cv2.FONT_HERSHEY_SIMPLEX, .8, (255, 255, 255), 2, cv2.LINE_AA)
        cv2.putText(im, nom, (12, H - 13), cv2.FONT_HERSHEY_SIMPLEX, .8, (255, 230, 150), 2, cv2.LINE_AA)
        vid.write(cv2.cvtColor(im, cv2.COLOR_RGB2BGR))
vid.release(); print(f"cycle {1 / CPS:.2f} s à ×1, {1 / CPS / 1.5:.2f} s à ×1,5 ; {4 * w}x{H}", sortie)
