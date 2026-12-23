"""Retouches de Claude Code sur les peintures de Codex (Brise-remparts), 23 décembre 2026.
1. Vue sud-ouest : le bassin peint presque de face est tourné vers la gauche, à la même ouverture qu'en sud-est.
   Seuls le bas du buste, la ceinture et la jupe bougent ; tête, bras, épaulières et marteau restent ceux de Codex.
2. Flanc lointain caché par la barbe et le bras (entiere_VUE_buste.png) : plastron et ceinture continués.
python references/retouches.py, depuis le dossier de l'unité"""
from pathlib import Path
import cv2
import numpy as np

D = Path(__file__).resolve().parents[1]
lit = lambda f: cv2.imdecode(np.fromfile(D / f, "uint8"), cv2.IMREAD_UNCHANGED)
def ecrit(f, im): cv2.imencode(".png", im)[1].tofile(D / f)

# --- 1. bassin sud-ouest : x peint par Codex -> x après rotation
P, K = lit("references/peinture_sw_codex.png"), lit("references/pieces_sw_codex.png")
AVANT = np.array([0, 196, 205, 305, 343, 393, 455, 517, 540, 700], float)
APRES = np.array([0, 196, 238, 296, 332, 383, 455, 528, 545, 700], float)
H, L = P.shape[:2]
yy, xx = np.mgrid[:H, :L].astype(np.float32)
lisse = lambda apres: cv2.GaussianBlur(np.interp(np.arange(L), apres, AVANT).astype(np.float32)[None], (0, 0), 5)
APRES2 = APRES.copy(); APRES2[2] = 205  # sous la jupe, la cuisse gauche ne bouge pas
k = np.clip((yy - 508) / 26, 0, 1)
src = lisse(APRES) * (1 - k) + lisse(APRES2) * k
fondu = np.clip((yy - 398) / 34, 0, 1)
mx = (xx + (src - np.arange(L)[None]) * fondu * fondu * (3 - 2 * fondu)).astype(np.float32)
peint = K[..., :3].max(-1) > 0  # le contour, hors de la carte, suit la pièce qu'il borde
_, lb = cv2.distanceTransformWithLabels((~peint).astype(np.uint8), cv2.DIST_L2, 5, labelType=cv2.DIST_LABEL_PIXEL)
t = np.zeros(lb.max() + 1, int); t[lb[peint]] = np.flatnonzero(peint)
K0, K = K, np.where((P[..., 3] > 0)[..., None], K.reshape(-1, K.shape[2])[t[lb]], K)
couleur = lambda r, v, b: (np.abs(K[..., :3].astype(int) - [b, v, r]).sum(-1) < 40)
bouge = couleur(145, 30, 180) | couleur(60, 180, 75)  # jupe et buste
fixe = (K[..., :3].max(-1) > 0) & ~bouge
jambe = fixe & (yy > 480) & (xx < 545) & ~couleur(0, 130, 200) & ~couleur(70, 240, 240) & ~couleur(0, 0, 128) & ~couleur(230, 25, 75) & ~couleur(128, 128, 0)
fixe &= ~jambe  # les jambes peintes ne servent pas : elles suivent la jupe
bas = yy > 398
fond = P.astype(np.float32).copy()
cache = (fixe & bas).astype(np.uint8)  # sous la barbe et les bras, la matière voisine
_, lb = cv2.distanceTransformWithLabels(cache, cv2.DIST_L2, 5, labelType=cv2.DIST_LABEL_PIXEL)
libre = cache == 0
t = np.zeros(lb.max() + 1, int); t[lb[libre]] = np.flatnonzero(libre)
plein = P.reshape(-1, 4)[t[lb]].astype(np.float32); pk = K.reshape(-1, K.shape[2])[t[lb]]
a = plein[..., 3:] / 255
Q = cv2.remap(np.dstack([plein[..., :3] * a, plein[..., 3]]).astype(np.float32), mx, yy, cv2.INTER_CUBIC)
qa = np.clip(Q[..., 3:], 0, 255)
Q = np.dstack([np.clip(Q[..., :3] / np.maximum(qa / 255, 1e-3), 0, 255), qa])
KQ = cv2.remap(pk, mx, yy, cv2.INTER_NEAREST)
garde = cv2.GaussianBlur((fixe | ~bas).astype(np.float32), (0, 0), .6)[..., None]
R = Q * (1 - garde) + P * garde
R[..., 3] = np.where((fixe | ~bas), P[..., 3], Q[..., 3])
ecrit("peinture_sw.png", np.clip(R, 0, 255).astype(np.uint8))
ecrit("pieces_sw.png", np.where((fixe | ~bas)[..., None], K0, KQ))

# --- 2. parties cachées, dessinées quatre fois plus grand puis réduites
vrai = cv2.remap(libre.astype(np.float32), mx, yy, cv2.INTER_LINEAR) > .98  # pixels de Codex, pas la matière voisine
Z = 4

def toile(): return np.zeros((H * Z, L * Z, 4), np.float32)

def forme(im, points, clair, ombre, x0, x1):
    """Aplat d'acier, dégradé de x0 (clair) à x1 (à l'ombre)."""
    m = np.zeros((H * Z, L * Z), np.uint8); cv2.fillPoly(m, [(np.array(points, float) * Z).astype(np.int32)], 1)
    f = np.clip((np.arange(L * Z) / Z - x0) / (x1 - x0), 0, 1)[:, None]
    im[..., :3] = np.where(m[..., None] > 0, ((1 - f) * np.array(clair) + f * np.array(ombre))[None], im[..., :3])
    im[..., 3] = np.maximum(im[..., 3], m * 255)
    return m

def ligne(im, points, ep, bgr): cv2.polylines(im, [(np.array(points, float) * Z).astype(np.int32)], False, (*bgr, 255), int(ep * Z), cv2.LINE_AA)

def reduit(im):
    al = cv2.resize(im[..., 3], (L, H), interpolation=cv2.INTER_AREA)
    pr = cv2.resize(im[..., :3] * im[..., 3:] / 255, (L, H), interpolation=cv2.INTER_AREA) / np.maximum(al[..., None] / 255, 1e-3)
    return np.clip(np.dstack([pr, al]), 0, 255).astype(np.uint8)

NOIR, BRUN, BRUN2 = (8, 7, 6), (30, 44, 74), (38, 56, 96)

def flanc(vue, bord, ceinture):
    """Plastron et ceinture jusqu'au contour du flanc lointain. bord : du haut vers la ceinture ; ceinture : de la boucle vers le flanc."""
    im, c0 = toile(), ceinture[0]
    m = forme(im, bord + [c0, (c0[0], bord[0][1])], (102, 97, 98), (58, 54, 55), c0[0], bord[-1][0])
    ligne(im, ceinture, 40, NOIR); ligne(im, ceinture, 28, BRUN); ligne(im, [(x, y - 6) for x, y in ceinture], 8, BRUN2)
    im[m == 0] = 0
    ligne(im, bord, 7, NOIR)
    return reduit(im)

def jupe(bord, dedans):
    """Haut du pan lointain de la jupe, prolongé sous la ceinture."""
    im = toile(); forme(im, bord + dedans, (112, 109, 110), (84, 81, 82), dedans[0][0], bord[0][0]); ligne(im, bord, 7, NOIR)
    return reduit(im)

def codex(im, teinte):  # là où la peinture d'origine montre la pièce, ses propres pixels
    k = vrai & (np.abs(KQ[..., :3].astype(int) - teinte[::-1]).sum(-1) < 40) & (Q[..., 3] > 200) & bas
    k = cv2.morphologyEx(k.astype(np.uint8), cv2.MORPH_OPEN, np.ones((3, 3))) > 0
    im[k] = np.clip(np.dstack([Q[..., :3], np.full((H, L), 255.)]), 0, 255).astype(np.uint8)[k]
    return im

ecrit("entiere_se_buste.png", flanc("se", [(526, 345), (520, 368), (513, 395), (508, 418), (505, 447)], [(425, 452), (450, 444), (473, 432), (507, 412)]))
ecrit("entiere_se_jupe.png", jupe([(500, 478), (490, 458), (485, 440), (482, 418)], [(440, 420), (440, 470)]))
ecrit("entiere_sw_buste.png", codex(flanc("sw", [(250, 345), (256, 368), (262, 395), (267, 418), (270, 443)], [(318, 456), (296, 446), (278, 434), (264, 420)]), [60, 180, 75]))
ecrit("entiere_sw_jupe.png", codex(jupe([(256, 462), (266, 442), (272, 428), (275, 410)], [(322, 410), (322, 470)]), [145, 30, 180]))
