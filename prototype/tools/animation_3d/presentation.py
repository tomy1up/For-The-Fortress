"""Vidéo de présentation au porteur : la marche installée, en grand, quatre directions côte à côte. python presentation.py UNITE
6 s à vitesse ×1, puis 8 s au ralenti ×0,5 et 8 s à ×0,25, à 60 images/s, sur la couleur du sol. Lue dans les planches installées : c'est ce que le jeu affiche.
Demande du porteur, 24 décembre 2026 : la vidéo de combat seule montre l'unité trop petite et trop peu de temps pour juger le mouvement."""
import json
import sys
from functools import lru_cache

import cv2
import numpy as np
from PIL import Image

import commun as c

VUES = (("se", "sud-est"), ("sw", "sud-ouest"), ("ne", "nord-est"), ("nw", "nord-ouest"))
FOND = np.array([86, 98, 74], np.float32)
HAUT = 560  # px de la case agrandie, à peu près la hauteur du personnage
TITRE = 60


def principal(unite):
    d = c.DEPOT / "prototype" / "assets" / "animations" / unite
    anim = json.loads((d / "animation.json").read_text(encoding="utf-8"))
    w0, h0 = anim["animations"]["walk_se"]["frame_size"]
    n = anim["animations"]["walk_se"]["frames"]
    pl = {v: np.array(Image.open(d / anim["animations"]["walk_" + v]["file"]).convert("RGBA")).astype(np.float32) for v, _ in VUES}
    # cadre commun : tout ce qui est peint sur le cycle, dans les quatre vues, avec une marge
    al = np.max([pl[v][..., 3].reshape(h0, n, w0).max(1) for v, _ in VUES], 0) > 8
    ys, xs = np.nonzero(al)
    x0, x1, y0, y1 = max(xs.min() - 6, 0), min(xs.max() + 7, w0), max(ys.min() - 6, 0), min(ys.max() + 7, h0)
    z = HAUT / (y1 - y0)
    w, h = int((x1 - x0) * z), int((y1 - y0) * z)
    cases = {v: [cv2.resize(pl[v][y0:y1, k * w0 + x0:k * w0 + x1], (w, h), interpolation=cv2.INTER_LINEAR) for k in range(n)] for v, _ in VUES}
    sortie = c.dossier(unite, "marche") / "marche_en_grand.mp4"
    brut = sortie.with_name("brut.mp4")
    vid = cv2.VideoWriter(str(brut), cv2.VideoWriter_fourcc(*"mp4v"), 60, (4 * w, h + TITRE))

    @lru_cache(None)  # 48 poses par vitesse, pas une image par trame
    def image(k, texte):
        im = np.empty((h + TITRE, 4 * w, 3), np.float32)
        im[:] = FOND
        for i, (v, _) in enumerate(VUES):
            q = cases[v][k]
            a = q[..., 3:] / 255
            im[TITRE:, i * w:(i + 1) * w] = q[..., :3] * a + im[TITRE:, i * w:(i + 1) * w] * (1 - a)
        im = im.clip(0, 255).astype(np.uint8)
        for i, (_, nom) in enumerate(VUES):
            cv2.putText(im, nom, (i * w + 20, 42), cv2.FONT_HERSHEY_SIMPLEX, 1.1, (255, 255, 255), 2, cv2.LINE_AA)
        cv2.putText(im, texte, (2 * w - 110, h + TITRE - 20), cv2.FONT_HERSHEY_SIMPLEX, 1.1, (255, 230, 150), 2, cv2.LINE_AA)
        return cv2.cvtColor(im, cv2.COLOR_RGB2BGR)

    # rythme de présentation : un cycle par seconde à ×1. En jeu, la planche suit la distance parcourue, et le rythme dépend de la vitesse de l'unité
    for secondes, vitesse, texte in ((6, 1, "vitesse x1"), (8, .5, "ralenti x0,5"), (8, .25, "ralenti x0,25")):
        for i in range(60 * secondes):
            vid.write(image(int(i / 60 * vitesse * n) % n, texte))
    vid.release()
    c.film_lisible(brut, sortie)
    print("PRESENTATION", sortie)


if __name__ == "__main__":
    principal(sys.argv[1])
