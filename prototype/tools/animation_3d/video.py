"""Gros plan de la marche dans les quatre directions, avec un sol qui défile. python video.py UNITE SORTIE  -> SORTIE/gros_plan.webm"""
import sys
from concurrent.futures import ThreadPoolExecutor

import numpy as np
from PIL import Image, ImageDraw

import commun as c
from jambes import Marche
from planches import case

unite, sortie = sys.argv[1:3]
cv = c.cv()
cfg = c.charge(unite)
out = c.dossier(unite, sortie)
gains = cfg["teintes_dos"]
N = c.POSES


# gros plan à 60 images/s, sol qui défile : 1,333 pose par image, l'allure du Guerrier en jeu à vitesse ×1
G = {v: Marche(c.charge(unite, v), unite, v).recul() * .75 for v in c.VUES}
with ThreadPoolExecutor(8) as ex:
    I = dict(ex.map(lambda a: (a, case(unite, sortie, a[0], a[1] + 1, gains, 640).crop((60, 110, 580, 590))), [(v, i) for v in c.VUES for i in range(N)]))
film = cv.VideoWriter(str(out / "gros_plan.webm"), cv.VideoWriter_fourcc(*"VP90"), 60, (1100, 1060))
images = []
for n in range(N * 3 // 4):  # 1,333 pose par image : l'allure du Guerrier en jeu à vitesse x1
    k = n * 4 / 3
    W = Image.new("RGB", (1100, 1060), c.FOND)
    for q, v in enumerate(("sw", "se", "nw", "ne")):  # disposées comme sur le plateau
        L = Image.new("RGB", (550, 530), c.FOND)
        d = ImageDraw.Draw(L)
        r, s = G[v] * 640 / 768, .45 if c.base(v) == "se" else -.45
        ecart = N * r / 2
        for m in range(-16, 18):
            x = 275 + m * ecart - (k * r) % ecart
            y = 490 + (x - 275) * s
            d.line((x - 55, y - (25 if s > 0 else -25), x + 55, y + (25 if s > 0 else -25)), fill=(96, 120, 106), width=3)
        if v in c.BASE:
            L = L.transpose(Image.FLIP_LEFT_RIGHT)
        im = I[(v, int(k) % N)]
        L.paste(im, (15, 40), im)
        W.paste(L, (q % 2 * 550, q // 2 * 530))
    images.append(cv.cvtColor(np.array(W), cv.COLOR_RGB2BGR))
for _ in range(4):
    for im in images:
        film.write(im)
film.release()
print("VIDEO", out / "gros_plan.webm")
