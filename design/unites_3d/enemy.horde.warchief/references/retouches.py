"""Retouches de Claude Code sur les peintures de Codex. Lit references/peinture_VUE_codex.png, écrit peinture_VUE.png et entiere_VUE_PIECE.png.
Faites le 24 décembre 2026 sans Codex (quota épuisé), à relire par lui. De dos, le talon de la hache n'était pas dans l'axe du fer : il est effacé, et la
hache est fournie d'un seul bloc droit, son manche caché derrière le corps. L'épaulière gauche garde deux pointes dans les quatre vues, et la bague du
manche, peinte en sud-est seulement, laisse place au bois. La cape est complétée derrière les jambes."""
import sys
from pathlib import Path

import cv2
import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[4] / "prototype" / "tools" / "animation_3d"))
import retouche as r  # noqa: E402

D = Path(__file__).resolve().parents[1]
BOIS, BOIS_CLAIR = (84, 58, 48), (124, 86, 68)


def lit(v):
    return r.lit(D / "references" / f"peinture_{v}_codex.png")


def rouge(a):
    c = a[..., :3]
    return (c[..., 0] > 1.8 * c[..., 1]) & (c[..., 0] > 58) & (a[..., 3] > 200)


def manche(taille, p, q, large):
    """Bois droit de p à q, avec son contour."""
    p, q = np.array(p, float), np.array(q, float)
    u = (q - p) / np.linalg.norm(q - p)
    n = np.array([u[1], -u[0]]) * large / 2
    m = r.Morceau(taille)
    m.trait([tuple(p), tuple(q)], large + 14)
    for i, t in enumerate(np.linspace(-1, .75, 8)):  # du bord éclairé, en haut, au bord sombre
        k = i / 7
        c = tuple(int(x) for x in np.array(BOIS_CLAIR) * (1 - k) + np.array(BOIS) * k)
        m.plein([tuple(p + n * -t), tuple(q + n * -t), tuple(q - n), tuple(p - n)], c)
    return m.image()


def borde(a, vieux, large=16, trait=6.5):
    """La peinture sans un objet ; le contour de ce qui l'entourait est retracé, lisse et à la même épaisseur."""
    autres = (a[..., :3].max(-1) > 66) & (a[..., 3] > 200) & ~r.gonfle(vieux, 7)
    autres = cv2.morphologyEx(autres.astype(np.uint8), cv2.MORPH_OPEN, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (4, 4)))
    lisse = cv2.GaussianBlur(r.ferme(autres > 0, 13).astype(np.float32), (0, 0), 1.6) > .5
    d = r.loin(lisse)
    ici = (r.loin(vieux) < large) & ((a[..., :3].max(-1) <= 66) | (a[..., 3] <= 200) | r.gonfle(vieux, 5))
    o = a.copy()
    o[ici] = np.dstack([np.full(d.shape + (3,), 6.), cv2.GaussianBlur(np.clip(trait + .5 - d, 0, 1), (0, 0), .9) * 255])[ici]
    return o


def dos(a, v):
    """Talon effacé ; hache entière : le fer peint, dans son axe, et le manche prolongé derrière la main."""
    fer = r.region(a, {"ne": [(102, 230), (145, 189), (158, 214)], "nw": [(90, 236), (131, 192), (146, 216)]}[v])
    bois = r.region(a, [{"ne": (158, 214), "nw": (146, 216)}[v]])
    (cx, cy), (w, h), _ = cv2.minAreaRect(np.argwhere(bois)[:, ::-1].astype(np.float32))
    y, x = np.nonzero(bois | r.region(a, [{"ne": (145, 189), "nw": (131, 192)}[v]]))
    P = np.c_[x, y].astype(float)
    u = np.linalg.eigh(np.cov((P - P.mean(0)).T))[1][:, 1]
    u *= np.sign(u[0])
    large = np.ptp((np.argwhere(bois)[:, ::-1] - P.mean(0)) @ [-u[1], u[0]])
    print(v, "axe du fer", round(float(np.degrees(np.arctan2(u[1], u[0]))), 1), "largeur du bois", round(float(large), 1))
    c = P.mean(0)
    r.ecrit(r.pose(manche(a.shape, c + 12 * u, c + 190 * u, large), r.deplace(a, fer, np.eye(3)[:2])), D / f"entiere_{v}_arme.png", True)
    talon = r.region(a, {"ne": [(535, 415), (545, 422), (560, 432)], "nw": [(540, 405), (555, 420), (570, 425), (521, 375)]}[v])
    return borde(a, talon)


def cape(a, points, contour, plis, sombre):
    """Cape derrière les jambes, en entier : ce que la peinture montre, et le reste prolongé à ses teintes, avec quelques plis et son contour.
    plis : (creux de l'ourlet, haut du pli)."""
    _, lab = cv2.connectedComponents(rouge(a).astype(np.uint8), connectivity=4)
    vu = np.isin(lab, [lab[y, x] for x, y in points if lab[y, x]])
    m = r.Morceau(a.shape)
    m.plein(contour, (255, 255, 255))
    franc = cv2.erode(cv2.morphologyEx(vu.astype(np.uint8), cv2.MORPH_OPEN, np.ones((7, 7), np.uint8)), np.ones((5, 5), np.uint8)) > 0
    c = r.etend(a, franc, 14.)
    c = c * np.clip(sombre / np.maximum(c.max(-1, keepdims=True), 1), .55, 1.)  # à l'ombre du corps
    e = np.dstack([c, m.image()[..., 3:]])
    m = r.Morceau(a.shape)
    for (x, y), (p, q) in plis:
        m.plein([(x - 8, y + 4), (p, q), (x + 8, y + 4)], (255, 255, 255))
    e[..., :3] *= 1 - .26 * cv2.GaussianBlur(m.image()[..., 3:], (0, 0), 2.)[..., None] / 255
    f = np.clip(cv2.distanceTransform(franc.astype(np.uint8), cv2.DIST_L2, 5)[..., None] / 6, 0, 1)
    e[..., :3] = e[..., :3] * (1 - f) + a[..., :3] * f
    m = r.Morceau(a.shape)
    m.trait(contour + contour[:1], 14)
    return r.pose(m.image(), e)


def cape_se(a):
    return cape(a, [(113, 453), (150, 380), (494, 447), (470, 420)],
                [(124, 300), (440, 300), (482, 386), (512, 418), (500, 424), (520, 470), (540, 508), (518, 496), (489, 514), (474, 488), (456, 534), (441, 512), (432, 519), (414, 482), (398, 526),
                 (384, 516), (366, 548), (351, 505), (341, 517), (322, 494), (300, 541), (281, 520), (268, 531), (252, 498), (236, 540), (222, 524), (208, 541), (196, 512), (180, 527), (164, 508),
                 (148, 528), (142, 512), (124, 517), (112, 506), (95, 543), (84, 514), (68, 516), (72, 492), (44, 497), (54, 460), (80, 402), (98, 390), (78, 402), (104, 350)],
                [((164, 508), (180, 380)), ((196, 512), (206, 400)), ((252, 498), (256, 380)), ((322, 494), (318, 390)), ((351, 505), (344, 420)), ((414, 482), (396, 380)), ((474, 488), (440, 380))], 104)


def cape_sw(a):
    return cape(a, [(488, 440), (460, 400), (304, 528), (330, 520), (292, 490)],
                [(262, 330), (440, 300), (470, 330), (492, 380), (524, 404), (508, 408), (524, 450), (548, 508), (526, 496), (506, 543), (488, 512), (476, 535), (462, 498), (446, 530), (430, 514),
                 (412, 546), (394, 508), (382, 524), (376, 538), (358, 567), (320, 537), (304, 556), (292, 530), (282, 508), (270, 531), (258, 496), (246, 508), (236, 470), (246, 410)],
                [((292, 530), (296, 420)), ((320, 537), (326, 420)), ((394, 508), (376, 400)), ((462, 498), (432, 380)), ((488, 512), (450, 390))], 92)


def pointe_sw(a):
    """Pointe du milieu de l'épaulière gauche retirée : derrière elle, la crinière, le col et le haut de l'épaulière."""
    p = r.region(a, [(370, 205)])
    garde = r.loin(r.region(a, [(335, 220), (418, 200)])) < 7.5  # pointe d'à côté et manche, avec leur trait
    y, x = np.mgrid[:a.shape[0], :a.shape[1]]
    crin = r.region(a, [(345, 165)])
    m, t = r.Morceau(a.shape), r.Morceau(a.shape)
    m.plein([(346, 188), (392, 188), (396, 202), (380, 222), (346, 224)], (70, 23, 24), (88, 29, 30))  # col, dans l'ombre
    m.plein([(343, 222), (358, 217), (374, 216), (398, 224), (380, 242), (343, 242)], (154, 58, 55), (160, 61, 58))  # haut de l'épaulière
    m.plein([(350, 150), (376, 158), (383, 172), (388, 191), (372, 191), (350, 189)], (255, 255, 255))
    t.trait([(338, 187), (352, 188), (370, 191), (389, 190)], 4.5)
    t.trait([(360, 172), (368, 180), (373, 189)], 2.)
    t.trait([(342, 224), (358, 217), (374, 216), (398, 224)], 7)
    e = m.image()
    e[..., :3] = np.where((y < 189 + .08 * (x - 350))[..., None], r.etend(a, crin & (y > 140), 7.) * np.clip(1.08 - .012 * np.maximum(y - 165, 0), .5, 1)[..., None], e[..., :3])
    e = r.pose(e, t.image())
    ici = (r.loin(p) < 9.5) & ~garde
    o = a.copy()
    o[ici] = e[ici]
    o[garde & (r.loin(p) < 4)] = [*r.NOIR, 255]
    t = r.Morceau(a.shape)
    t.trait([(379, 170), (382, 180), (386, 190), (390, 198)], 7)
    return np.where(garde[..., None], o, r.pose(o, t.image()))


def tache_sw(a):
    """Tache grise au milieu de l'épaulière : reprise au rouge voisin."""
    y, x = np.mgrid[:a.shape[0], :a.shape[1]]
    ici = np.hypot(x - 412, y - 254) < 11
    propre = rouge(a) & (np.hypot(x - 412, y - 254) < 45) & ~ici & (a[..., 0] > 120)
    f = np.clip((11 - np.hypot(x - 412, y - 254)) / 3, 0, 1)[..., None]
    a[..., :3] = a[..., :3] * (1 - f) + r.etend(a, propre, 5.) * f
    return a


def bague_se(a):
    """Bague retirée, bois continué : un morceau du manche peint plus bas, glissé dans l'axe."""
    bague = r.region(a, [(483, 233)])
    haut, bas = r.region(a, [(504, 203)]), r.region(a, [(466, 253)])
    y, x = np.nonzero(r.region(a, [(387, 353)]) | haut)
    P = np.c_[x, y].astype(float)
    u = np.linalg.eigh(np.cov((P - P.mean(0)).T))[1][:, 1]
    u *= np.sign(u[0])
    n, c = np.array([-u[1], u[0]]), P.mean(0)
    t = (np.argwhere(haut)[:, ::-1] - c) @ n
    k0, k1 = np.percentile(t, [2, 98])
    yy, xx = np.mgrid[:a.shape[0], :a.shape[1]]
    s, k = (np.dstack([xx, yy]) - c) @ u, (np.dstack([xx, yy]) - c) @ n
    s0, s1 = [((np.array(p, float) - c) @ u) for p in ((466, 253), (504, 203))]
    print("se manche : axe", round(float(np.degrees(np.arctan2(u[1], u[0]))), 1), "bords", round(float(k0), 1), round(float(k1), 1))
    o = borde(a, bague, 12)
    M = np.float32([[1, 0, -u[0] * 159], [0, 1, -u[1] * 159]])  # bois peint entre les deux mains
    bois = cv2.warpAffine(a[..., :3], M, a.shape[1::-1], flags=cv2.INTER_LINEAR | cv2.WARP_INVERSE_MAP)
    bout = np.clip(np.minimum(s - s0, s1 - s) / 5, 0, 1)
    cote = np.clip(np.maximum(k0 - k, k - k1) + 1, 0, 1)  # au-delà des deux bouts, le trait des côtés seulement
    f = (np.clip(np.minimum(k - k0 + 7, k1 + 7 - k), 0, 1) * np.maximum(bout, cote * np.clip(np.minimum(s - s0 + 12, s1 - s + 6), 0, 1)))[..., None]  # contour, puis bois
    o = r.pose(o, np.dstack([np.full(f.shape[:2] + (3,), 6.), f * 255]))
    f = np.clip(np.minimum(k - k0, k1 - k), 0, 1) * bout
    return r.pose(o, np.dstack([bois, f * 255]))


def une(v):
    a = lit(v)
    if v == "se":
        r.ecrit(cape_se(a), D / "entiere_se_cape.png", True)
        a = bague_se(a)
        y, x = np.mgrid[:a.shape[0], :a.shape[1]]  # contour du menton, sous la main : sa teinte s'y prolongeait
        menton = r.region(a, [(377, 259)])
        r.ecrit(np.dstack([np.full(a.shape[:2] + (3,), 6.), (~menton & (r.loin(menton) < 9) & (x > 396) & (x < 432) & (y > 240) & (y < 296)) * 255.]), D / "entiere_se_tete.png", True)
    elif v == "sw":
        r.ecrit(cape_sw(a), D / "entiere_sw_cape.png", True)
        a = tache_sw(pointe_sw(a))
    else:
        a = dos(a, v)
    r.ecrit(a, D / f"peinture_{v}.png")


if __name__ == "__main__":  # python retouches.py [vues]
    from multiprocessing import Pool
    with Pool(4) as p:
        p.map(une, sys.argv[1:] or ["se", "sw", "ne", "nw"])
