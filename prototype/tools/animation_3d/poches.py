"""Petites poches de fond enfermées dans le personnage, par pose et par vue : elles clignotent quand deux membres se frôlent.
python poches.py UNITE SORTIE  -> pose, puis (surface, x, y, rayon) de chaque poche, en px de l'image de 1024"""
import sys
from multiprocessing import Pool

import numpy as np

import commun as c


def une(a):
    unite, sortie, vue, pose = a
    vide = c.lire(c.dossier(unite, sortie, vue) / f"image_{pose:02d}.png")[..., 3] < 128
    n, l, st, centre = c.cv().connectedComponentsWithStats(vide.astype(np.uint8), connectivity=4)
    return vue, pose, [(int(st[k, 4]), *centre[k].astype(int).tolist(), round(float(c.profondeur(l == k).max()), 1)) for k in range(1, n) if st[k, 4] < 1500]


if __name__ == "__main__":
    unite, sortie = sys.argv[1:3]
    with Pool(c.ouvriers(10, .3)) as p:
        r = p.map(une, [(unite, sortie, v, i) for v in c.VUES for i in range(1, c.POSES + 1)])
    for v in c.VUES:
        print(v)
        for w, pose, poches in r:
            if w == v and poches:
                print("  ", pose, poches)
