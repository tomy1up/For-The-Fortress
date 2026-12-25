"""Planches de la chute, au format du jeu (death_se, death_sw, death_ne, death_nw). python geste_planches.py UNITE SORTIE
Deux versions : SORTIE/complete (0,8 s) et SORTIE/courte (0,25 s, début du geste accéléré). La disparition est peinte dans la planche.
Autres départs : SORTIE_24, SORTIE_48… donnent death_VUE_b, death_VUE_c dans la version complète, avec les phases du pas où chacun ressemble le plus à la marche."""
import json
import re
import sys

import numpy as np
from PIL import Image

import commun as c
from geste import CADENCE, RACCORD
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


def petit(im):
    return np.asarray(im.convert("RGBa").resize((64, 64), Image.LANCZOS)).astype(int)  # taille de jeu


def phases(marche, debuts):
    """Pour chaque pose de marche, le départ le plus proche à l'œil ; rend les intervalles de phase de chacun."""
    n = marche.width // CASE
    D = np.array([[(np.abs(petit(marche.crop((k * CASE, 0, (k + 1) * CASE, CASE))) - petit(d)).max(2) > 40).sum() for d in debuts] for k in range(n)])
    q, r = D.argmin(1), [[] for _ in debuts]
    for k in range(n):
        if k and q[k] == q[k - 1]:
            r[q[k]][-1][1] = round((k + 1) / n, 4)
        else:
            r[q[k]].append([round(k / n, 4), round((k + 1) / n, 4)])
    return r, D[:, 0].mean(), D.min(1).mean()


def ecrit(d, nom, ims):
    A = np.zeros((CASE, CASE * len(ims), 4), np.uint8)
    for k, im in enumerate(ims):
        A[:, k * CASE:(k + 1) * CASE] = im
    Image.fromarray(A).save(d / f"{nom}.png", optimize=True)


if __name__ == "__main__":
    unite, sortie = sys.argv[1:3]
    gains = c.charge(unite)["teintes_dos"]
    P = {v: poses(unite, sortie, v, gains) for v in c.VUES}
    autres = sorted(x.name for x in c.dossier(unite, sortie).parent.glob(sortie + "_??") if re.fullmatch(r"\d\d", x.name[-2:]))[:2]
    B = {s: {v: poses(unite, s, v, gains) for v in c.VUES} for s in autres}
    for v, ims in [(v, x) for R in [P, *B.values()] for v, x in R.items()]:  # rien ne doit toucher le bord de la case
        for i, im in ims.items():
            a = np.asarray(im)[..., 3] > 16
            if a[0].any() or a[-1].any() or a[:, 0].any() or a[:, -1].any():
                print("A REVOIR", v, "image", i, "touche le bord de la case")
    for nom, (duree, allure, de, a) in VERSIONS.items():
        d, n, animations = c.dossier(unite, sortie, nom), round(duree * CADENCE), {}
        for v in c.VUES:
            I = []
            for k in range(n):
                im = np.asarray(P[v][min(1 + round(k * allure), max(P[v]))]).copy()
                t = np.clip((k / CADENCE - de) / (a - de), 0, 1)
                im[..., 3] = (im[..., 3] * (1 - t * t * (3 - 2 * t))).astype(np.uint8)
                I.append(im)
            ecrit(d, f"death_{v}", I)
            animations[f"death_{v}"] = {"file": f"death_{v}.png", "frames": n, "frame_size": [CASE, CASE], "mode": "event", "duration": duree}
            if nom == "complete" and B:
                ph, avant, apres = phases(Image.open(c.JEU / unite / f"walk_{v}.png").convert("RGBA"), [P[v][1]] + [B[s][v][1] for s in autres])
                print(f"DEPARTS {v} : écart avec la pose de marche {avant:.0f} -> {apres:.0f} px,", ph)
                for s, lettre, x in zip(autres, "bc", ph[1:]):
                    ecrit(d, f"death_{v}_{lettre}", [np.asarray(B[s][v][i]) for i in range(1, RACCORD)])
                    animations[f"death_{v}_{lettre}"] = {"file": f"death_{v}_{lettre}.png", "frames": RACCORD - 1, "frame_size": [CASE, CASE], "mode": "event", "duration": (RACCORD - 1) / CADENCE, "phases": x}
        (d / "animations.json").write_text(json.dumps(animations, indent=2), encoding="utf-8", newline="\n")
        print("PLANCHES", nom, n, "poses,", round(sum(f.stat().st_size for f in d.glob("*.png")) / 1e6, 1), "Mo")
