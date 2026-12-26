"""Nuage de poussière d'une tombe (`effect.tomb_dust`) : boules cernées d'encre qui s'écartent puis se vident. python prototype/tools/tomb_dust.py
Écrit la planche et sa description. Format et usage : design/Tombes_ennemis.md."""
import json
from pathlib import Path

import numpy as np
from PIL import Image

DOSSIER = Path(__file__).resolve().parents[1] / "assets/animations/effect.tomb_dust"
IMAGES, DUREE = 18, .3
LARGE, HAUT, PIED = 168, 112, (84, 82)  # case, et point d'appui, en pixels de la planche (même échelle que les marches)
K = 4  # calculé en plus grand, puis réduit
ENCRE, OMBRE, CLAIR = np.array([14, 12, 12.]), np.array([188, 172, 148.]), np.array([222, 210, 188.])
# place d'arrivée, rayon, retard (s)
BOULES = [(0, -11, 20, .0), (-31, -3, 15, .0), (-18, 4, 18, .012), (2, 7, 19, .04), (22, 4, 17, .029), (33, -4, 14, .005), (-20, -23, 15, .022), (1, -31, 18, .02), (21, -22, 15, .035)]


def image(t):
    y, x = np.mgrid[:HAUT * K, :LARGE * K].astype(np.float32) / K
    bord, clair = np.full(x.shape, 1e3, np.float32), np.full(x.shape, 1e3, np.float32)
    for bx, by, r, retard in BOULES:
        u = (t - retard) / (DUREE - .05)
        if not 0 < u < 1:
            continue
        e = 1 - (1 - u) ** 3
        q = r * (.45 + .75 * e) * (1 - max(0, (u - .45) / .55) ** 1.5)
        if q < 3:  # plus petite, elle ne serait plus qu'un point noir
            continue
        cx, cy = PIED[0] + bx * (.35 + .95 * e), PIED[1] + (by - 5) * (.5 + .6 * e) - 5 * e
        bord = np.minimum(bord, np.hypot(x - cx, y - cy) - q)
        clair = np.minimum(clair, np.hypot(x - cx + q * .25, y - cy + q * .3) - q * .62)
    net = lambda d: np.clip(.5 - d * K, 0, 1)[..., None]
    rgb = OMBRE + (CLAIR - OMBRE) * net(clair)
    rgb = ENCRE + (rgb - ENCRE) * net(bord)
    a = net(bord - 1.8)
    im = Image.fromarray(np.round(np.dstack([rgb * a, a * 255])).astype(np.uint8), "RGBa")
    return im.resize((LARGE, HAUT), Image.LANCZOS).convert("RGBA")


if __name__ == "__main__":
    DOSSIER.mkdir(parents=True, exist_ok=True)
    planche = Image.new("RGBA", (LARGE * IMAGES, HAUT))
    for k in range(IMAGES):
        im = image((k + .5) * DUREE / IMAGES)
        a = np.asarray(im)[..., 3] > 16
        assert not (a[0].any() or a[-1].any() or a[:, 0].any() or a[:, -1].any()), f"image {k} : la poussière touche le bord"
        planche.paste(im, (k * LARGE, 0))
    planche.save(DOSSIER / "death.png", optimize=True)
    fiche = {"version": 1, "id": "effect.tomb_dust", "foot": list(PIED), "display_height": round(63.3 / 256 * HAUT, 3),
             "animations": {"death": {"file": "death.png", "frames": IMAGES, "frame_size": [LARGE, HAUT], "mode": "event", "duration": DUREE}}}
    (DOSSIER / "animation.json").write_text(json.dumps(fiche, ensure_ascii=False, indent=2) + "\n", encoding="utf-8", newline="\n")
    print("POUSSIERE", IMAGES, "images", (DOSSIER / "death.png").stat().st_size // 1024, "Ko")
