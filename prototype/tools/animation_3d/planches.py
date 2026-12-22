"""Planches du jeu, une par direction. python planches.py UNITE SORTIE
Produit SORTIE/planches/walk_*.png et animation.json, au format de design/Format_animations.md."""
import json
import sys

import numpy as np
from PIL import Image

import commun as c
from jambes import Marche

CASE = 256


def teintes(im, gains):
    """Vue de dos ramenée aux teintes de la face, par famille de couleur : [rouge, vert, bleu] multipliés."""
    if not gains:
        return im
    a = np.array(im).astype(np.float32)
    rgb = a[..., :3]
    mx, mn = rgb.max(-1), rgb.min(-1)
    d = np.maximum(mx - mn, 1e-3)
    R, G, B = np.moveaxis(rgb, -1, 0)
    h = np.where(mx == R, ((G - B) / d) % 6, np.where(mx == G, (B - R) / d + 2, (R - G) / d + 4)) * 60
    h = np.where(h > 300, h - 360, h)

    def pas(x, p, q):
        t = np.clip((x - p) / (q - p), 0, 1)
        return t * t * (3 - 2 * t)

    vif, rouge, vert = pas(d / np.maximum(mx, 1), .1, .22), 1 - pas(h, 9, 14), pas(h, 38, 46)
    poids = {"rouge": vif * rouge, "vert": vif * vert, "brun": vif * (1 - rouge) * (1 - vert), "metal": (1 - vif) * (1 - pas(mx, 195, 225))}
    a[..., :3] = rgb * (1 + sum(poids[k][..., None] * (np.array(g) - 1) for k, g in gains.items()))
    return Image.fromarray(np.clip(a, 0, 255).round().astype(np.uint8))


def case(unite, sortie, vue, f, gains, taille=CASE):
    """Pose f telle qu'elle apparaît en jeu. Une vue travaillée retournée est remise à l'endroit et décalée d'un demi-cycle :
    le même pied se pose donc à la même pose dans les quatre directions, et le pas continue dans les virages."""
    if vue in c.BASE:
        f = (f - 1 + c.POSES // 2) % c.POSES + 1
    im = Image.open(c.dossier(unite, sortie, vue) / f"image_{f:02d}.png").convert("RGBa").resize((taille, taille), Image.LANCZOS).convert("RGBA")
    if vue in c.BASE:
        im = im.transpose(Image.FLIP_LEFT_RIGHT)
    return teintes(im, gains) if c.base(vue) == "ne" else im


if __name__ == "__main__":
    unite, sortie = sys.argv[1:3]
    cfg = c.charge(unite)
    dst = c.dossier(unite, sortie, "planches")
    N, hauteurs, bas, reculs = c.POSES, [], [], []
    visible = np.zeros((CASE, CASE), bool)
    for v in c.VUES:
        A = Image.new("RGBA", (CASE * N, CASE))
        for i in range(N):
            y = np.nonzero((c.lire(c.dossier(unite, sortie, v) / f"image_{i + 1:02d}.png")[..., 3] > 127).any(1))[0]
            hauteurs.append((y[-1] - y[0]) * CASE / c.RES)
            bas.append(y[-1] * CASE / c.RES)
            A.paste(case(unite, sortie, v, i + 1, cfg["teintes_dos"]), (CASE * i, 0))
        visible |= (np.asarray(A)[..., 3] > 16).reshape(CASE, N, CASE).any(1)
        A.save(dst / f"walk_{v}.png", optimize=True)
        reculs.append(Marche(c.charge(unite, v), unite, v).recul())
    hauteur = float(np.median(hauteurs[:N]))
    affiche = cfg.get("display_height") or round(cfg["taille_jeu"] * CASE / hauteur, 2)
    # le pied posé suit le sol : la foulée est le recul du sol sur le cycle, le long du chemin (pente 1:2 à l'écran)
    foulee = round(float(np.mean(reculs)) * CASE / c.RES * N * 1.25 ** .5 * affiche / CASE, 3)
    pied = [CASE / 2, round(float(np.mean(bas)) - 3, 1)]
    ys, xs = np.nonzero(visible)  # corps dans toutes les poses et toutes les vues : zone de survol en jeu, sans les marges de la case
    corps = [int(xs.min()), int(ys.min()), int(xs.max() - xs.min() + 1), int(ys.max() - ys.min() + 1)]
    marche = lambda v: {"file": f"walk_{v}.png", "frames": N, "frame_size": [CASE, CASE], "mode": "distance", "stride": foulee}
    (dst / "animation.json").write_text(json.dumps({
        "version": 1, "id": unite, "display_height": affiche, "foot": pied, "facing": "right", "directions": "four", "body": corps,
        "animations": {"walk": marche("se"), **{f"walk_{v}": marche(v) for v in c.VUES}}}, indent=2), encoding="utf-8", newline="\n")
    print(f"PLANCHES display_height {affiche}, foulée {foulee}, appui {pied}, personnage {hauteur * affiche / CASE:.1f} px en jeu")
