"""Finitions de Claude Code sur les peintures livrées par Codex (ac232cc7), sans changer le dessin : coutures du plastron sous le manche,
contours manquants au bord de la cape et de l'épaulière, bague du fer. Lit references/peinture_VUE_codex.png, écrit peinture_VUE.png."""
from pathlib import Path

import cv2
import numpy as np
from PIL import Image

D = Path(__file__).resolve().parents[1]
NOIR = (8, 7, 8)


def lit(f):
    return np.asarray(Image.open(f).convert("RGBA")).astype(np.float32)


def acier(a):
    h = cv2.cvtColor(a[..., :3].astype(np.uint8), cv2.COLOR_RGB2HSV)
    return (a[..., 3] > 200) & (h[..., 1] < 60) & (h[..., 2] > 70)


def plastron(a, vue, boite, coin=()):
    """Sous le manche, le plastron vient d'un seul tenant du buste peint à part ; ses bords s'y raccordent sans filet."""
    e = lit(D / "references" / f"buste_{vue}_codex.png")
    x0, y0, x1, y1 = boite
    zone = np.zeros(a.shape[:2], bool)
    zone[y0:y1, x0:x1] = True
    m = zone & acier(a)
    m = cv2.morphologyEx(m.astype(np.uint8), cv2.MORPH_CLOSE, np.ones((9, 9), np.uint8)) > 0  # les filets sombres pris dans l'acier
    n, lab, st, _ = cv2.connectedComponentsWithStats((m & zone).astype(np.uint8))
    m = lab == 1 + st[1:, 4].argmax()
    if len(coin):  # reste de l'ancien bras, entre le plastron et le gant
        m |= cv2.fillConvexPoly(np.zeros(m.shape, np.uint8), np.array(coin), 1) > 0
    src = cv2.erode(acier(e).astype(np.uint8), np.ones((5, 5), np.uint8)) > 0  # sans le trait qui borde la peinture
    _, lb = cv2.distanceTransformWithLabels((~src).astype(np.uint8), cv2.DIST_L2, 5, labelType=cv2.DIST_LABEL_PIXEL)
    y, x = np.nonzero(src)
    t = np.zeros((lb.max() + 1, 3), np.float32)
    t[lb[y, x]] = e[y, x, :3]
    plein = t[lb]
    doux = cv2.GaussianBlur(plein, (0, 0), 3.5)  # au-delà du plastron peint, teintes voisines fondues au lieu d'être étirées
    loin = np.clip(cv2.distanceTransform((~src).astype(np.uint8), cv2.DIST_L2, 5) / 2, 0, 1)[..., None]
    a[m, :3] = (plein * (1 - loin) + doux * loin)[m]


def sangle(a, x0, x1, y0, y1):
    """Sangle coupée net au ras du manche : elle descend jusqu'au trait de la ceinture."""
    for y in range(y0, y1):
        libre = (a[y, x0:x1, :3].max(-1) > 60) & (a[y0 - 1, x0:x1, 0] > 150)
        a[y, x0:x1, :3][libre] = a[y0 - 1, x0:x1, :3][libre]


def manche(a, talon, pointe, x0, x1, modele, demi):
    """Manche rogné par l'ancien plastron : entre x0 et x1, il reprend le profil qu'il a en « modele »."""
    p, u = np.array(talon, float), np.array(pointe, float) - talon
    u /= np.hypot(*u)
    y, x = np.mgrid[:a.shape[0], :a.shape[1]]
    t = (y - p[1]) * u[0] - (x - p[0]) * u[1]
    ici = (np.abs(t) <= demi) & (x >= x0) & (x <= x1)
    k = (modele - p[0]) / u[0]
    mx, my = p[0] + k * u[0] - t * u[1], p[1] + k * u[1] + t * u[0]
    c = cv2.remap(a[..., :3], mx.astype(np.float32), my.astype(np.float32), cv2.INTER_LINEAR)
    a[ici, :3] = c[ici]


def contour(a, boite, epais):
    """Trait noir le long du vide, là où la peinture s'arrête sans contour."""
    x0, y0, x1, y1 = boite
    d = cv2.distanceTransform((a[..., 3] > 127).astype(np.uint8), cv2.DIST_L2, 5)[y0:y1, x0:x1]
    f = np.clip(epais + .5 - d, 0, 1)[..., None] * (d > 0)[..., None]
    a[y0:y1, x0:x1, :3] = a[y0:y1, x0:x1, :3] * (1 - f) + np.array(NOIR) * f


def bague(a, centre, angle, long, haut, sous):
    """Bague dorée redessinée dans l'axe de l'arme ; ce qui la recouvre (masque sous) reste devant."""
    k = 8
    c, s = np.cos(np.radians(angle)), np.sin(np.radians(angle))
    u, n = np.array([c, s]), np.array([-s, c])
    H, W = a.shape[:2]

    def forme(l, h, dec=0.0):
        p = np.array([[-l, -h], [l, -h], [l, h], [-l, h]]) / 2
        q = np.array(centre) + p[:, :1] * u + (p[:, 1:] + dec) * n
        z = np.zeros((H * k // 1, W * k // 1), np.uint8)
        cv2.fillConvexPoly(z, np.round((q + .5) * k).astype(int), 255)
        return cv2.resize(z, (W, H), interpolation=cv2.INTER_AREA).astype(np.float32)[..., None] / 255 * (~sous)[..., None]
    bord = np.clip(4.5 - cv2.distanceTransform((~sous).astype(np.uint8), cv2.DIST_L2, 5), 0, 1)[..., None]
    for m, col in ((forme(long + 9, haut + 9), NOIR), (forme(long, haut), (232, 160, 20)), (forme(long, haut * .42, -haut * .16), (255, 205, 60)), (forme(long, haut * .2, haut * .38), (176, 108, 10)), (forme(long + 9, haut) * bord, NOIR)):
        a[..., :3] = a[..., :3] * (1 - m) + np.array(col) * m
        a[..., 3:] = np.maximum(a[..., 3:], 255 * m)


def epauliere(a):
    """Épaulière lointaine en sud-est : le galon en V continue derrière la main. Efface les restes bleus autour du pouce et
    écrit le morceau caché dans entiere_se_buste.png : il se découvre quand la main descend."""
    k = 8
    H, W = a.shape[:2]
    z = np.zeros((H * k, W * k, 4), np.uint8)

    def pt(p):
        return np.round((np.array(p, float) + .5) * k).astype(np.int32)

    cv2.fillPoly(z, [pt([(384, 190), (396, 194), (422, 199), (430, 219), (428, 240), (377, 240), (377, 212)])], (0, 52, 152, 255))  # manche bleue
    cv2.fillPoly(z, [pt([(384, 190), (396, 194), (421, 199), (421, 204), (401, 210)])], (136, 134, 140, 255))  # plaque d'acier
    cv2.fillPoly(z, [pt([(383, 189), (401, 207), (404, 226), (383, 212)])], (247, 186, 34, 255))  # galon, côté médaillon
    cv2.fillPoly(z, [pt([(401, 207), (420, 203), (430, 219), (404, 226)])], (236, 166, 20, 255))  # galon, côté bras
    for l in ([(382, 188), (401, 207), (420, 202.5)], [(383, 213), (404, 227), (431, 219.5)]):
        cv2.polylines(z, [pt(l)], False, NOIR + (255,), int(3.6 * k), cv2.LINE_AA)
    cv2.fillPoly(z, [pt([(359, 218), (377, 218), (382, 240), (364, 240)])], (238, 170, 24, 255))  # sangle, sous le médaillon
    cv2.polylines(z, [pt([(377, 218), (382, 240)])], False, NOIR + (255,), int(3.6 * k), cv2.LINE_AA)
    c = tuple(int(q) for q in pt((368, 205.5)))
    cv2.circle(z, c, int(18.4 * k), NOIR + (255,), -1, cv2.LINE_AA)  # médaillon : bas du cercle, caché par le gant
    cv2.circle(z, c, int(15 * k), (240, 172, 26, 255), -1, cv2.LINE_AA)
    e = cv2.resize(z, (W, H), interpolation=cv2.INTER_AREA).astype(np.float32)
    y, x = np.mgrid[:H, :W]
    e[y < 205 - .8 * (x - 368)] *= np.where(np.hypot(x - 368, y - 205) < 19, 0, 1)[y < 205 - .8 * (x - 368)][..., None]
    r, g, b = np.moveaxis(a[..., :3], -1, 0)
    ici = np.zeros((H, W), bool)
    ici[200:219, 387:424] = True
    gant = (r > 60) & (b > .25 * r) & (b < .62 * r)
    reste = ici & (b > r + 14) & (e[..., 3] > 200)
    trait = np.clip(4.2 - cv2.distanceTransform((~gant).astype(np.uint8), cv2.DIST_L2, 5), 0, 1)[..., None]  # contour du gant, gardé entier
    a[reste, :3] = (e[..., :3] * (1 - trait) + np.array(NOIR) * trait)[reste]
    e[..., 3] = np.where(e[..., 3] > 127, 255, 0)
    Image.fromarray(e.astype(np.uint8)).save(D / "entiere_se_buste.png")


def accorde(a):
    """Or et bleu du sud-ouest ramenés à ceux du sud-est (or 249, 184, 31 ; bleu 2, 60, 163), sans toucher aux autres matières."""
    r, g, b = [q.copy() for q in np.moveaxis(a[..., :3], -1, 0)]
    dore = np.clip(4 * (g - b) / (r + 1) - 1.2, 0, 1) * (r > g)
    bleu = np.clip(4 * (b - g) / (b + 1) - 1.2, 0, 1) * (b > r)
    a[..., 2] = b + dore * .08 * r - bleu * .1 * b


def nettoie(a):
    """Intérieur opaque et pixels presque vides retirés : pas de frange autour du personnage."""
    al = a[..., 3]
    al = np.where(al >= 245, 255, np.where(al < 24, 0, al))
    n, lab, st, _ = cv2.connectedComponentsWithStats((al > 0).astype(np.uint8), connectivity=8)
    a[..., 3] = np.where(lab == 1 + st[1:, 4].argmax(), al, 0)


if __name__ == "__main__":
    for v in ("se", "sw", "ne", "nw"):
        a = lit(D / "references" / f"peinture_{v}_codex.png")
        nettoie(a)
        if v == "se":
            plastron(a, v, (222, 262, 362, 316), [(343, 262), (349, 259), (357, 289), (351, 299), (343, 303)])
            manche(a, (83, 293), (597, 201), 292, 357, 284, 12)
            epauliere(a)
        if v == "sw":
            plastron(a, v, (160, 262, 330, 300))
            sangle(a, 272, 300, 279, 290)
            gant = a[..., :3].copy()  # trait entre le gant droit et le plastron
            cv2.line(gant, (177, 268), (169, 285), NOIR, 3, cv2.LINE_AA)
            a[..., :3] = gant
            contour(a, (410, 176, 432, 262), 6.5)
            accorde(a)
        if v == "nw":
            contour(a, (446, 300, 474, 332), 7)
        if v == "ne":
            h = cv2.cvtColor(a[..., :3].astype(np.uint8), cv2.COLOR_RGB2HSV)
            yy, xx = np.mgrid[:627, :627]
            sous = xx + .28 * (yy - 200) > 164  # l'épaulière et la manche passent devant la bague
            bague(a, (156, 203), 19.3, 14, 25, sous)
        Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).save(D / f"peinture_{v}.png")
