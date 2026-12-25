"""Cuisse qui sort à côté de la jupe au lieu d'en descendre : coin, bosse ou moignon sur le côté. python coupes.py UNITE SORTIE
La hanche est au bassin, sous le tissu : la cuisse doit sortir par le bas de la jupe. Quand le fémur est trop court ou trop écarté, elle dépasse sur le côté.
Mesure, à chaque pose de chaque vue, de combien la cuisse visible dépasse du coin de la jupe, à la hauteur de ce coin (px de l'image de 1024, 4 px par pixel de planche).
Compte aussi les filets : morceaux de cuisse isolés, plus minces que le trait, qui dépassent du tissu.
Au-delà de SEUIL, ou au premier filet, corriger les proportions de la jambe (« cuisse », « hanche_u », « hanches », « r_cuisse »), pas la découpe.
Poses comptées comme dans SORTIE ; sur les planches du jeu, sw et nw ont 24 poses d'écart."""
import sys
from multiprocessing import Pool

import numpy as np

import assemble
import commun as c

SEUIL = 4


def mesure(unite, cfg, vue, pose, ji, ide):
    d = np.where(ide[..., 3] > 127, np.round(ide[..., 0] / 15.).astype(int), 0)
    d = assemble.decale(d, 0, cfg["vues"][vue].get("decale", 0))
    d[np.isin(d, [c.NOMS.index(p) + 1 for p in c.derriere(cfg["vues"][vue])])] = 0
    tissu = d == c.NOMS.index("jupe") + 1
    if not tissu.any():
        tissu = d == c.NOMS.index("buste") + 1
    if cfg["vues"][vue].get("cape_devant"):
        tissu |= d == c.NOMS.index("cape") + 1
    cache, _ = assemble.cachees(unite, cfg, vue, pose, ji, d, tissu)
    vus = np.isin(ji, (1, 5)) & ~cache & (c.dilate(d > 0, 5) == 0)
    jy, jx = np.nonzero(tissu)
    pire = (0, 0, 0)
    for bx, sens in ((jx.max(), 1), (jx.min(), -1)):
        by = int(np.median(jy[np.abs(jx - bx) <= 3]))
        for y in range(by - 40, by + 9):
            x = np.nonzero(vus[y])[0]
            if len(x):
                pire = max(pire, (int(((x - bx) * sens).max()), int(x[((x - bx) * sens).argmax()]), y))
    libre = np.isin(ji, (1, 5)) & ~cache & (d == 0)
    n, lot, st, _ = c.cv().connectedComponentsWithStats(libre.astype(np.uint8), connectivity=8)
    epais = np.unique(lot[c.morpho(libre, "open", 5)])
    hors = np.unique(lot[libre & (c.dilate((d == 0) & ~((ji > 0) & ~cache), 5) > 0)])  # touche le vide
    filet = sum(int(st[k, 4]) for k in range(1, n) if st[k, 4] > 25 and k not in epais and k in hors)
    return (*pire, filet)


def une(a):
    unite, sortie, vue, pose = a
    ji = np.load(c.dossier(unite, sortie, c.base(vue)) / f"jambes_{pose:02d}.npz")["id"].astype(int)
    return vue, pose, *mesure(unite, c.charge(unite, vue), vue, pose, ji, c.lire(c.dossier(unite, sortie, vue) / f"id_{pose:02d}.png"))


if __name__ == "__main__":
    unite, sortie = sys.argv[1:3]
    with Pool(c.ouvriers(16, .6)) as p:
        r = p.map(une, [(unite, sortie, v, f) for v in c.VUES for f in range(1, c.POSES + 1)], chunksize=4)
    total = 0
    for v in c.VUES:
        q = [x for x in r if x[0] == v]
        n = [x[1] for x in q if x[2] > SEUIL]
        minces = [x[1] for x in q if x[5]]
        total += len(n) + len(minces)
        p = max(q, key=lambda x: x[2])
        print(f"{'A REGARDER' if n or minces else '          '} {v} : {len(n)} poses au-delà de {SEUIL} px, au pire {p[2]} px (pose {p[1]}, vers {p[3]},{p[4]})", ",".join(map(str, n)), f"; filets : {','.join(map(str, minces))}" if minces else "")
    print(f"COUPES {unite} a_regarder={total}")
