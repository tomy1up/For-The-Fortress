"""Planches de la chute, au format du jeu (death_se, death_sw, death_ne, death_nw). python geste_planches.py UNITE SORTIE
Deux versions : SORTIE/complete (0,8 s) et SORTIE/courte (0,25 s, début du geste accéléré). La disparition est peinte dans la planche."""
import json
import sys

import numpy as np
from PIL import Image

import commun as c
from geste import CADENCE
from planches import CASE, teintes

# durée, allure du geste, début et fin de la disparition (secondes)
VERSIONS = {"complete": (.8, 1., .64, .8), "courte": (.25, 1.35, .11, .25)}


def poses(unite, sortie, vue, gains):
    r = {}
    for f in sorted(c.dossier(unite, sortie, vue).glob("image_??.png")):
        im = Image.open(f).convert("RGBa").resize((CASE, CASE), Image.LANCZOS).convert("RGBA")
        if vue in c.BASE:
            im = im.transpose(Image.FLIP_LEFT_RIGHT)
        r[int(f.stem[-2:])] = teintes(im, gains) if c.base(vue) == "ne" else im
    return r


if __name__ == "__main__":
    unite, sortie = sys.argv[1:3]
    gains = c.charge(unite)["teintes_dos"]
    P = {v: poses(unite, sortie, v, gains) for v in c.VUES}
    for v, ims in P.items():  # rien ne doit toucher le bord de la case
        for i, im in ims.items():
            a = np.asarray(im)[..., 3] > 16
            if a[0].any() or a[-1].any() or a[:, 0].any() or a[:, -1].any():
                print("A REVOIR", v, "image", i, "touche le bord de la case")
    for nom, (duree, allure, de, a) in VERSIONS.items():
        d, n, animations = c.dossier(unite, sortie, nom), round(duree * CADENCE), {}
        for v in c.VUES:
            A = np.zeros((CASE, CASE * n, 4), np.uint8)
            for k in range(n):
                im = np.asarray(P[v][min(1 + round(k * allure), max(P[v]))]).copy()
                t = np.clip((k / CADENCE - de) / (a - de), 0, 1)
                im[..., 3] = (im[..., 3] * (1 - t * t * (3 - 2 * t))).astype(np.uint8)
                A[:, k * CASE:(k + 1) * CASE] = im
            Image.fromarray(A).save(d / f"death_{v}.png", optimize=True)
            animations[f"death_{v}"] = {"file": f"death_{v}.png", "frames": n, "frame_size": [CASE, CASE], "mode": "event", "duration": duree}
        (d / "animations.json").write_text(json.dumps(animations, indent=2), encoding="utf-8", newline="\n")
        print("PLANCHES", nom, n, "poses,", round(sum(f.stat().st_size for f in d.glob("*.png")) / 1e6, 1), "Mo")
