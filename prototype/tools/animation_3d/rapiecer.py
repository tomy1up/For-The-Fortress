"""Reporte sur les planches du jeu la seule zone qu'une correction change. python rapiecer.py UNITE AVANT APRES [PLANCHES]
AVANT et APRES : deux rendus de la même marche (dossiers de travail), sans puis avec la correction.
PLANCHES : dossier des planches de départ, celles du jeu par défaut ; les donner d'origine quand le jeu porte déjà un essai précédent, sinon ses pixels restent.
Écrit APRES/jeu/walk_*.png. Une planche adoptée dont le rendu d'origine n'existe plus garde ainsi tout le reste au pixel près."""
import sys
from multiprocessing import Pool
from pathlib import Path

import numpy as np
from PIL import Image

import commun as c
import planches


SUITE = 20  # px d'une case : jusqu'où la zone suit un contour décalé


def vus(a):
    return a * (a[..., 3:] > 0)


def bande(a):
    unite, sortie, vue = a
    gains = c.charge(unite)["teintes_dos"]
    return np.hstack([np.array(planches.case(unite, sortie, vue, i + 1, gains)) for i in range(c.POSES)]).astype(np.uint8)


if __name__ == "__main__":
    unite, avant, apres = sys.argv[1:4]
    depart = Path(sys.argv[4]) if len(sys.argv) > 4 else c.DEPOT / "prototype/assets/animations" / unite
    with Pool(8) as p:
        B = p.map(bande, [(unite, s, v) for v in c.VUES for s in (avant, apres)], chunksize=1)
    for k, v in enumerate(c.VUES):
        O, N = B[2 * k].astype(int), B[2 * k + 1].astype(int)
        jeu = np.array(Image.open(depart / f"walk_{v}.png").convert("RGBA")).astype(int)
        change = c.morpho(np.abs(vus(N) - vus(O)).max(-1) > 0, "close", 21)  # zone pleine : pixel par pixel, les contours des deux rendus se mêlent en points noirs
        autre = np.abs(vus(jeu) - vus(O)).max(-1) > 8  # la planche du jeu vient d'un autre rendu : regarder le raccord en gros plan
        for i in range(c.POSES):  # la zone suit les contours décalés qu'elle touche (bas de jupe), sinon elle les coupe en double trait
            case = np.s_[:, 256 * i:256 * (i + 1)]
            _, lot = c.cv().connectedComponents((change[case] | c.dilate(autre[case], 3)).astype(np.uint8))
            suite = np.isin(lot, np.unique(lot[change[case]])) & c.dilate(change[case], 2 * SUITE + 1)
            change[case] = c.morpho(suite | change[case], "close", 21)
        zone = c.dilate(change, 3)
        jeu[change] = N[change]
        Image.fromarray(jeu.astype(np.uint8)).save(c.dossier(unite, apres, "jeu") / f"walk_{v}.png", optimize=True)
        n = [int(x.sum()) for x in np.split(change, c.POSES, 1)]
        print(f"{v} : {sum(n)} px changés sur {sum(x > 0 for x in n)} poses, {max(n)} au plus (pose {n.index(max(n)) + 1}) ; jeu différent de AVANT : {int((autre & zone).sum())} px dans la zone, {int((autre & ~zone).sum())} ailleurs")
