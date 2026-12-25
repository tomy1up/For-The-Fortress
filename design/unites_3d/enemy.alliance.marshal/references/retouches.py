"""Retouches de Claude Code sur les peintures de Codex du Maréchal. Lit references/peinture_VUE_codex.png, écrit peinture_VUE.png et entiere_VUE_cape.png.
Faites le 24 décembre 2026 sans Codex (quota épuisé), à relire par lui. Les peintures restent celles de Codex ; seule la cape des deux vues de face est
complétée derrière les jambes et le corps, à ses propres teintes, sans dépasser la silhouette peinte.
Corrige aussi la carte des pièces du nord-est : à relancer après « unite.py pieces », qui la refait."""
import sys
from pathlib import Path

import cv2
import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[4] / "prototype" / "tools" / "animation_3d"))
import commun as c  # noqa: E402
import retouche as r  # noqa: E402

D = Path(__file__).resolve().parents[1]
CAPE = c.NOMS.index("cape") + 1
EPAULES = {"se": [(270, 245), (425, 262)], "sw": [(405, 258)]}


def lit(v):
    return r.lit(D / "references" / f"peinture_{v}_codex.png")


def cape(a, v, sombre, epaules):
    """Cape entière : enveloppe convexe de ce que la peinture en montre, limitée à la silhouette peinte, prolongée à ses teintes, avec son contour."""
    num, _ = c.carte_vers_pieces(c.lire(D / f"pieces_{v}.png"))
    vu = num == CAPE
    sil = r.gonfle(a[..., 3] > 127, 3)
    haut = r.region(a, epaules)  # le haut de la cape, posé sur les épaules : donné au buste, il fixe où elle commence
    pts = cv2.convexHull(np.argwhere(r.gonfle(vu | haut, 9))[:, ::-1].astype(np.int32))
    m = r.Morceau(a.shape)
    m.plein(pts[:, 0].tolist(), (255, 255, 255))
    forme = (m.image()[..., 3] > 127) & sil
    franc = cv2.erode(cv2.morphologyEx(vu.astype(np.uint8), cv2.MORPH_OPEN, np.ones((7, 7), np.uint8)), np.ones((5, 5), np.uint8)) > 0
    col = r.etend(a, franc, 14.)
    col = col * np.clip(sombre / np.maximum(col.max(-1, keepdims=True), 1), .55, 1.)  # à l'ombre du corps
    f = np.clip(cv2.distanceTransform(franc.astype(np.uint8), cv2.DIST_L2, 5)[..., None] / 6, 0, 1)
    col = col * (1 - f) + a[..., :3] * f
    e = np.dstack([col, forme * 255.])
    dehors = r.loin(~(a[..., 3] > 127)) < 9  # trait extérieur de la silhouette, là où la cape le porte : celui de la peinture
    garde = dehors & r.gonfle(vu, 5) & (a[..., 3] > 127)
    e[garde] = a[garde]
    bord = r.Morceau(a.shape)  # contour de la partie inventée ; là où la cape se voit déjà, c'est le trait peint qui reste
    bord.trait(pts[:, 0].tolist() + pts[:1, 0].tolist(), 7)
    t = bord.image()
    t[..., 3] *= forme & ~r.gonfle(vu, 11)
    return r.pose(e, t)


def tassette(a, v="ne"):
    """Coin du pantalon rangé dans la jupe, sous le bord doré de la tassette : rendu à la cuisse, sinon il reste collé au bassin pendant la marche."""
    q = c.lire(D / f"pieces_{v}.png")
    jupe = (q[..., :3] == c.PIECES["jupe"]).all(-1)
    r_, g, b = (a[..., i].astype(int) for i in range(3))
    dore = jupe & (r_ > 150) & (r_ - b > 70)
    for x in np.nonzero(jupe.any(0))[0]:
        x0 = min(max(x, np.nonzero(dore.any(0))[0].min()), np.nonzero(dore.any(0))[0].max())
        bas = np.nonzero(dore[:, x0])[0].max() + 5  # l'or, puis la moitié de son trait
        z = jupe[:, x].copy()
        z[:bas] = False
        q[z, x, :3] = c.PIECES["cuisse.R"]
    r.ecrit(q, D / f"pieces_{v}.png")


def une(v):
    a = lit(v)
    if v in ("se", "sw"):
        r.ecrit(cape(a, v, 150, EPAULES[v]), D / f"entiere_{v}_cape.png", True)
    if v == "ne":
        tassette(a)
    r.ecrit(a, D / f"peinture_{v}.png")


if __name__ == "__main__":  # python retouches.py [vues]
    for v in sys.argv[1:] or ["se", "sw", "ne", "nw"]:
        une(v)
