"""Carte des pièces à partir de quelques points posés sur la peinture, quand Codex ne l'a pas livrée. python cellules.py UNITE VUE
Réglages : unite.json, vues.VUE.points = {"tete": [[x, y], ...], "manche": [...], ...}, en pixels de la peinture. Au moins un point par zone
de couleur entourée de noir. Sans points : écrit seulement la peinture quadrillée, à lire pour les placer.
Produit grille_VUE.png et, avec les points, pieces_VUE.png dans le dossier de l'unité et carte_VUE.png (superposition à regarder)."""
import sys

import numpy as np

import commun as c

unite, vue = sys.argv[1:3]
cv = c.cv()
trav = c.dossier(unite)
src = c.lire(c.source(unite, f"peinture_{vue}.png"))
al = src[..., 3] > 127
fond = np.where(al[..., None], src[..., :3], c.FOND).astype(np.uint8)


def quadrille(im, points):
    g = cv.resize(im, None, fx=2, fy=2, interpolation=cv.INTER_CUBIC)
    for k in range(0, max(im.shape[:2]), 50):
        for a, b in (((2 * k, 0), (2 * k, g.shape[0])), ((0, 2 * k), (g.shape[1], 2 * k))):
            cv.line(g, a, b, (255, 255, 255) if k % 100 == 0 else (170, 190, 180), 1)
        cv.putText(g, str(k), (2 * k + 3, 14), cv.FONT_HERSHEY_SIMPLEX, .45, (255, 255, 0), 1, cv.LINE_AA)
        cv.putText(g, str(k), (3, 2 * k + 14), cv.FONT_HERSHEY_SIMPLEX, .45, (255, 255, 0), 1, cv.LINE_AA)
    for x, y in points:
        cv.circle(g, (2 * x, 2 * y), 6, (255, 0, 255), -1, cv.LINE_AA)
    return g


points = c.charge(unite)["vues"][vue].get("points", {})
c.ecrire(trav / f"grille_{vue}.png", quadrille(fond, [q for v in points.values() for q in v]))
if not points:
    print(f"{vue} : placer les points d'après {trav / f'grille_{vue}.png'}")
    sys.exit()
noms = list(points)
germes = np.zeros(al.shape, np.int32)
germes[cv.dilate((~al).astype(np.uint8), np.ones((3, 3))) > 0] = len(noms) + 1
for i, p in enumerate(noms):
    for x, y in points[p]:
        cv.circle(germes, (x, y), 5, i + 1, -1)
# partage des eaux : les traits noirs font les frontières
clair = c.flou(fond.max(-1), 1.)
relief = cv.cvtColor((255 - clair).clip(0, 255).astype(np.uint8), cv.COLOR_GRAY2BGR)
lab = cv.cvtColor(fond, cv.COLOR_RGB2LAB)
eau = cv.watershed(cv.addWeighted(lab, .75, relief, .25, 0), germes.copy())
sur = (eau > 0) & (eau <= len(noms)) & (fond.max(-1) > 62)
num = np.where(al, c.prolonge(np.where(sur, eau, 0), sur), 0)  # les traits vont à la pièce la plus proche
bon = np.zeros_like(al)  # un éclat sans point posé dedans n'est pas à cette pièce : il va à sa voisine
for i, p in enumerate(noms):
    morceaux = cv.connectedComponents((num == i + 1).astype(np.uint8))[1]
    bon |= np.isin(morceaux, [m for m in np.unique(morceaux[germes == i + 1]) if m])
num = np.where(al, c.prolonge(np.where(bon, num, 0), bon), 0)
carte = np.zeros(al.shape + (4,), np.uint8)
for i, p in enumerate(noms):
    carte[num == i + 1] = c.PIECES[p] + (255,)
c.ecrire(c.source(unite, f"pieces_{vue}.png"), carte)
vuecarte = cv.addWeighted(fond, .45, carte[..., :3], .55, 0)
vuecarte[~al] = c.FOND
c.ecrire(trav / f"carte_{vue}.png", quadrille(vuecarte, [q for v in points.values() for q in v]))
print(f"{vue} : carte de {len(noms)} pièces, à regarder dans {trav / f'carte_{vue}.png'}")
