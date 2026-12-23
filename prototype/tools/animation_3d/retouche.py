"""Petites fonctions pour retoucher une peinture : déplacer un objet peint, effacer un objet, dessiner un morceau caché. Importé par les
« references/retouches.py » des unités (voir la section « Retoucher une peinture » de design/Guide_animation_unites.md).
Images RGBA en flottants, 0 à 255. « seuil » sépare la couleur du trait : 66 pour une unité claire, 42 pour une unité sombre."""
import cv2
import numpy as np
from PIL import Image

NOIR = (6, 6, 8)
K = 4  # dessin à l'échelle 4, puis réduit


def lit(chemin):
    return np.asarray(Image.open(chemin).convert("RGBA")).astype(np.float32)


def ecrit(a, chemin, net=False):
    """Enregistre ; « net » : bord franc, pour une pièce entière."""
    a = np.clip(a, 0, 255).astype(np.uint8)
    if net:
        a[..., 3] = np.where(a[..., 3] > 127, 255, 0)
    Image.fromarray(a).save(chemin)


def loin(m):
    """Distance de chaque pixel au masque."""
    return cv2.distanceTransform((~m).astype(np.uint8), cv2.DIST_L2, 5)


def gonfle(m, k):
    return cv2.dilate(m.astype(np.uint8), cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (k, k))) > 0


def ferme(m, k):
    return cv2.morphologyEx(m.astype(np.uint8), cv2.MORPH_CLOSE, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (k, k))) > 0


class Morceau:
    """Morceau dessiné au-dessus du vide, aux couleurs de la peinture."""

    def __init__(s, taille):
        s.t = taille[:2]
        s.z = np.zeros((s.t[0] * K, s.t[1] * K, 4), np.uint8)

    def pt(s, p):
        return np.round((np.array(p, float) + .5) * K).astype(np.int32)

    def plein(s, p, col, haut=None):
        """Polygone d'une teinte, ou dégradé vertical de « haut » à « col »."""
        m = cv2.fillPoly(np.zeros(s.z.shape[:2], np.uint8), [s.pt(p)], 1) > 0
        y = np.nonzero(m)[0]
        t = np.ones(len(y)) if haut is None else (y - y.min()) / max(np.ptp(y), 1)
        s.z[m] = np.c_[np.array(col) * t[:, None] + np.array(haut or col) * (1 - t[:, None]), np.full(len(y), 255)]

    def trait(s, p, e, col=NOIR):
        cv2.polylines(s.z, [s.pt(p)], False, tuple(col) + (255,), int(e * K), cv2.LINE_AA)

    def image(s):
        z = s.z.astype(np.float32)
        z[..., :3] *= z[..., 3:] / 255
        z = cv2.resize(z, s.t[::-1], interpolation=cv2.INTER_AREA)
        z[..., :3] /= np.maximum(z[..., 3:] / 255, 1e-3)
        return z


def courbe(p, n=13):
    """Points d'un arc qui passe par trois points."""
    p, t = np.array(p, float), np.linspace(0, 1, n)[:, None]
    return [tuple(q) for q in p[0] * (1 - t) * (1 - 2 * t) + p[1] * 4 * t * (1 - t) + p[2] * t * (2 * t - 1)]


def region(a, points, seuil=66):
    """Aplats de couleur, entourés de noir, qui contiennent ces points."""
    clair = ((a[..., :3].max(-1) > seuil) & (a[..., 3] > 200)).astype(np.uint8)
    _, lab = cv2.connectedComponents(clair, connectivity=4)
    vides = [p for p in points if not lab[p[1], p[0]]]
    if vides:
        print("region : points sur le trait", vides)
    return np.isin(lab, [lab[y, x] for x, y in points if lab[y, x]])


def axe(de, vers, long=1., angle=(0., 0.), miroir=False, taille=1.):
    """Matrice qui amène le point « de » sur « vers ». angle : [direction de l'objet dans la peinture, rotation], en degrés, sens de l'image ;
    long : allongement selon cette direction ; miroir : pour un objet symétrique seulement, jamais une main."""
    a0, r = np.radians(angle[0]), np.radians(angle[1])
    u = np.array([np.cos(a0), np.sin(a0)])
    E = np.eye(2) + (long - 1) * np.outer(u, u)
    F = np.diag([-1., 1.]) if miroir else np.eye(2)
    A = taille * np.array([[np.cos(r), -np.sin(r)], [np.sin(r), np.cos(r)]]) @ F @ E
    return np.c_[A, np.array(vers, float) - A @ np.array(de, float)]


def deplace(a, masque, M, epais=7):
    """Objet peint déplacé par la matrice M, son trait refait à l'épaisseur des autres : image de la taille de la peinture."""
    H, L = masque.shape
    k = 4
    plein = cv2.morphologyEx(masque.astype(np.uint8), cv2.MORPH_CLOSE, np.ones((5, 5), np.uint8)) > 0
    _, lb = cv2.distanceTransformWithLabels((~masque).astype(np.uint8), cv2.DIST_L2, 5, labelType=cv2.DIST_LABEL_PIXEL)
    y, x = np.nonzero(masque)
    t = np.zeros((lb.max() + 1, 3), np.float32)
    t[lb[y, x]] = a[y, x, :3]
    coul = np.where(plein[..., None], a[..., :3], t[lb])  # teinte prolongée au-delà du bord : pas de liseré sombre
    A = np.float32(np.diag([k, k, 1]) @ np.vstack([M, [0, 0, 1]]))[:2]
    c = cv2.warpAffine(coul.astype(np.float32), A, (L * k, H * k), flags=cv2.INTER_CUBIC, borderMode=cv2.BORDER_REPLICATE)
    m = cv2.warpAffine(cv2.GaussianBlur(masque.astype(np.float32), (0, 0), .6), A, (L * k, H * k), flags=cv2.INTER_LINEAR) > .5
    d = loin(m)
    c[~m] = NOIR
    o = np.dstack([np.clip(c, 0, 255), np.where(d <= epais * k, 255, 0)]).astype(np.float32)
    return cv2.resize(o, (L, H), interpolation=cv2.INTER_AREA)


def pose(fond, *dessus):
    """Pose des images l'une sur l'autre, du fond vers l'avant."""
    for d in dessus:
        f = d[..., 3:] / 255
        al = f + fond[..., 3:] / 255 * (1 - f)
        c = (d[..., :3] * f + fond[..., :3] * fond[..., 3:] / 255 * (1 - f)) / np.maximum(al, 1e-4)
        fond = np.dstack([c, al * 255])
    return fond


def etend(a, source, sigma=9.):
    """Teintes d'une matière, prolongées en fondu au-delà de ce qui est peint."""
    p = cv2.erode(source.astype(np.uint8), np.ones((3, 3), np.uint8)).astype(np.float32)
    f = lambda i, s: cv2.GaussianBlur(i, (0, 0), s)
    w, c, w2, c2 = f(p, sigma), f(a[..., :3] * p[..., None], sigma), f(p, 4 * sigma), f(a[..., :3] * p[..., None], 4 * sigma)
    k = np.clip(w / .02, 0, 1)[..., None]
    return c / np.maximum(w, 1e-6)[..., None] * k + c2 / np.maximum(w2, 1e-6)[..., None] * (1 - k)


def sans(a, vieux, trait=9., seuil=66):
    """La peinture sans un objet : le noir ne reste que là où il borde une autre pièce."""
    autres = (a[..., :3].max(-1) > seuil) & (a[..., 3] > 200) & ~vieux
    autres = cv2.morphologyEx(autres.astype(np.uint8), cv2.MORPH_OPEN, np.ones((2, 2), np.uint8)) > 0
    o = a.copy()
    o[(cv2.dilate(vieux.astype(np.uint8), np.ones((5, 5), np.uint8)) > 0) & ~autres] = NOIR + (255,)  # bord teinté de l'objet retiré
    o[vieux | ((loin(vieux) < 14) & (loin(autres) > trait))] = 0
    return o
