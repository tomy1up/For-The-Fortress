"""Parties cachées du Maréchal, que la marche découvre : écrit les « entiere_VUE_PIECE.png » prises telles quelles (vues.VUE.entieres).
python caches.py [PLANCHE.png], après « unite.py pieces », « retouches.py » et « decoupe.py » lancé SANS les « entieres » de unite.json (BRUT : dossier de ces pièces).
Fait par Claude Code le 26 décembre 2026, Codex étant sans quota ; à relire par lui. Rien de ce que montre la peinture n'est repeint :
- sud-ouest : ce que l'épée, le poing et le bras cachent (plumet, bretelle, flanc, ceinture, tassette) vient de la peinture sud-est de Codex, presque le même dessin ;
- dos : bord de la cape refermé sous le bras ; avant-bras et poing éloignés refermés là où la cape les coupait ;
- partout : une partie cachée jamais peinte est une ombre, pas une teinte étirée.
Repère de travail : regard à droite, vues de gauche retournées."""
import sys
from pathlib import Path

import cv2
import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[4] / "prototype" / "tools" / "animation_3d"))
import commun as c  # noqa: E402
import retouche as r  # noqa: E402

I = "enemy.alliance.marshal"
D = Path(__file__).resolve().parents[1]
BRUT = c.TRAVAIL / I / "pieces_brutes"
OMBRE = np.array([30, 24, 24], np.float32)
ENCRE = np.array([8, 6, 5], np.float32)


def brut(v, p):
    return c.lire(BRUT / v / f"{p}.png").astype(np.float32)


def vue(v):
    """Peinture et masque de chaque pièce visible."""
    num, _ = c.pieces(I, v)
    return c.peinture(I, v).astype(np.float32), {p: num == c.NOMS.index(p) + 1 for p in c.NOMS}


def propre(z, autres, e=7):
    """Partie visible sans le bord que le trait d'une voisine placée devant a sali."""
    return z & (r.loin(autres) > e)


def ombre(v, p):
    """Pièce découpée ; là où rien n'est peint, une ombre."""
    a, z = brut(v, p), vue(v)[1][p]
    k = np.clip(r.loin(z) / 3, 0, 1)[..., None]
    faux = ((a[..., 0] - a[..., 2] > 30) & (a[..., 0] > 60))[..., None]  # or étiré
    a[..., :3] = np.where(faux, a[..., :3] * (1 - k) + OMBRE * k, a[..., :3])
    return a


def trait(m, e=7):
    """Contour noir d'épaisseur e, à l'intérieur du masque."""
    return np.clip(e + .5 - c.profondeur(m), 0, 1)[..., None]


def cerne(a, e=6):
    """Pièce entourée de son trait."""
    k = trait(a[..., 3] > 127, e)
    return np.dstack([a[..., :3] * (1 - k) + ENCRE * k, a[..., 3]])


def affine(de, vers):
    return cv2.getAffineTransform(np.float32(de), np.float32(vers))


def porte(a, M):
    """Image RGBA déplacée par M, sans frange."""
    H, L = a.shape[:2]
    m = a[..., 3] > 127
    f = lambda i: cv2.warpAffine(i.astype(np.float32), M, (L, H), flags=cv2.INTER_CUBIC, borderMode=cv2.BORDER_REPLICATE)
    return np.dstack([f(c.prolonge(a[..., :3], m)).clip(0, 255), f(m * 255.).clip(0, 255)])


def recale(a, b, ma, mb):
    """Similitude qui amène le dessin a sur le dessin b."""
    s = cv2.SIFT_create(4000, contrastThreshold=.01)
    g = lambda i: cv2.cvtColor((i[..., :3] * (i[..., 3:] / 255)).astype(np.uint8), cv2.COLOR_RGB2GRAY)
    ka, da = s.detectAndCompute(g(a), ma.astype(np.uint8))
    kb, db = s.detectAndCompute(g(b), mb.astype(np.uint8))
    q = [x for x, y in cv2.BFMatcher().knnMatch(da, db, k=2) if x.distance < .8 * y.distance]
    M, ok = cv2.estimateAffine2D(np.float32([ka[x.queryIdx].pt for x in q]), np.float32([kb[x.trainIdx].pt for x in q]), ransacReprojThreshold=4)
    print("recalage de la tête :", int(ok.sum()), "points sur", len(q), np.round(M, 3).tolist())
    return M


def colle(dessous, dessus, m):
    """« dessus » là où m, fondu sur deux pixels, sinon « dessous »."""
    k = np.clip(c.flou(m, 1.), 0, 1)[..., None]
    al = np.maximum(dessous[..., 3], m * 255.)
    return np.dstack([dessus[..., :3] * k + dessous[..., :3] * (1 - k), al])


NOIR_ = (8, 6, 5)


def ruban(taille, ligne, large):
    """Galon doré entre deux traits noirs, aux teintes de la peinture."""
    m = r.Morceau(taille)
    m.trait(ligne, large + 12, NOIR_)
    m.trait(ligne, large, (226, 146, 34))
    m.trait([(x, y - large * .2) for x, y in ligne], large * .45, (250, 192, 72))
    return m.image()


def sud_ouest():
    A, Z = vue("se")
    B, Y = vue("sw")
    objets = Y["arme"] | Y["main.R"] | Y["avant.R"]
    o = {}
    # tête : plumet et arrière du casque
    M = recale(A, B, Z["tete"], Y["tete"])
    a = np.dstack([A[..., :3], Z["tete"] * 255.])
    tete = porte(a, M)
    # le casque se recale à part du plumet : sinon son galon fait une marche au raccord
    g = lambda i: c.flou(cv2.cvtColor((i[..., :3] * (i[..., 3:] / 255)).clip(0, 255).astype(np.uint8), cv2.COLOR_RGB2GRAY), 1.)
    XX = np.arange(B.shape[1])[None, :, None]
    casque = Y["tete"] & (r.loin(objets) > 9) & (XX[..., 0] < 332) & (np.arange(B.shape[0])[:, None] > 150)
    acc, N = cv2.findTransformECC(g(a), g(B), M.astype(np.float32), cv2.MOTION_AFFINE, (cv2.TERM_CRITERIA_COUNT | cv2.TERM_CRITERIA_EPS, 200, 1e-6), casque.astype(np.uint8), 5)
    print("recalage du casque :", round(acc, 3), np.round(N, 3).tolist())
    part = np.clip((XX - 262) / 20, 0, 1)
    tete = tete * (1 - part) + porte(a, N) * part
    vu = propre(Y["tete"], objets | Y["buste"] | Y["bras.R"])
    tete[..., 3] *= r.gonfle(objets, 17) | (Y["buste"] & (np.arange(B.shape[0])[:, None] > 225))
    o["tete"] = colle(tete, B, vu | (Y["tete"] & (r.loin(objets) > 9)))
    # tassette, puis flanc et ceinture posés dessus
    YY, XX = np.mgrid[:A.shape[0], :A.shape[1]]
    J = affine([(262, 425), (312, 418), (328, 378)], [(238, 432), (301, 438), (322, 402)])
    tassette = Z["jupe"] & (YY < 432) & (XX < 331 - (YY - 378) * .25)
    tassette = porte(np.dstack([A[..., :3], tassette * 255.]), J)
    tassette[..., 3] *= XX > 238 + np.maximum(420 - YY, 0) * .62  # plus large au sud-est : elle dépassait sur la cape
    jupe = r.pose(ombre("sw", "jupe"), tassette)
    o["jupe"] = colle(cerne(jupe), B, propre(Y["jupe"], objets | Y["buste"]))
    gauche = np.array([280, 362, 1]) @ J.T
    T = affine([(366, 368), (280, 362), (315, 269)], [(357, 383), gauche, (322, 281)])
    flanc = porte(np.dstack([A[..., :3], (Z["buste"] & (YY > 292)) * 255.]), T)
    rayon = (flanc[..., 0] - flanc[..., 2] > 45) & (XX > 312) & (YY > 294) & (YY < 338)  # le rayon doré tombait à côté de celui de la peinture
    flanc[..., :3] = np.where(r.gonfle(rayon, 5)[..., None], c.flou(c.prolonge(flanc[..., :3], (flanc[..., 3] > 200) & ~r.gonfle(rayon, 5) & (flanc[..., :3].max(-1) > 90)), 1.5), flanc[..., :3])
    flanc[..., 3] *= (XX < 350) & (XX > 274)
    flanc[..., :3] = np.where((XX < 281)[..., None], ENCRE, flanc[..., :3])
    # épaule : le bleu découpé, puis la bretelle dorée qui passe derrière l'épée
    dessous = brut("sw", "buste")
    bleu = (dessous[..., 2] - dessous[..., 0] > 40)[..., None]
    etoffe = np.array([12, 52, 150]) - np.clip((YY - 236) / 60, 0, 1)[..., None] * np.array([6, 24, 66])  # l'étoffe du col, à l'ombre
    dessous[..., :3] = np.where(bleu, dessous[..., :3], np.where((YY < 304)[..., None], etoffe, OMBRE))
    haut = r.courbe([(222, 233), (270, 224), (318, 268)])
    dessous[..., 3] *= YY > np.interp(XX[0], [p[0] for p in haut], [p[1] for p in haut], left=0, right=0)[None] - 4
    buste = r.pose(dessous, flanc, ruban(B.shape, haut, 12))
    o["buste"] = colle(cerne(buste), B, propre(Y["buste"], objets | Y["bras.R"] | Y["tete"]))
    # bord doré de l'épaulière jusqu'au médaillon, et médaillon entier
    m = r.Morceau(B.shape)
    rond = lambda x, y: [(322 + x * np.cos(t), 281 + y * np.sin(t)) for t in np.linspace(0, 2 * np.pi, 40)]
    m.plein(rond(22, 24), NOIR_)
    m.plein(rond(16.5, 18.5), (222, 140, 28), (250, 190, 70))
    bras = r.pose(ombre("sw", "bras.R"), ruban(B.shape, r.courbe([(246, 285), (276, 293), (308, 284)]), 13), m.image())
    o["bras.R"] = colle(bras, B, propre(Y["bras.R"], objets))
    return {("sw", p): i for p, i in o.items()}


def polygone(taille, pts):
    m = r.Morceau(taille)
    m.plein(pts, (255, 255, 255))
    return m.image()[..., 3] > 127


def referme(a, garde, coupe, e=7):
    """Pièce limitée par « coupe », son contour refait là où la peinture ne le montre pas (hors de « garde »)."""
    m = (a[..., 3] > 127) & coupe
    m = c.flou(c.morpho(m, "open", 5), 1.) > .5
    k = trait(m, e) * (1 - np.clip(c.flou(garde, 1.), 0, 1))[..., None]
    return np.dstack([a[..., :3] * (1 - k) + ENCRE * k, m * 255.])


def cape(v, bord):
    """Cape de dos : à droite, le bleu s'arrête à la ligne « bord », suivie de son trait ; le reste est la pièce découpée."""
    a = brut(v, "cape")
    H, L = a.shape[:2]
    YY, XX = np.mgrid[:H, :L].astype(np.float32)
    ligne = np.array(bord, np.float32)
    x = c.flou(np.interp(np.arange(H), ligne[:, 1], ligne[:, 0]).astype(np.float32)[:, None].repeat(3, 1), 5)[:, :1]
    y0, y1 = bord[0][1], bord[-1][1]
    bleu = (a[..., 2] - a[..., 0] > 60) & (a[..., 3] > 127) & (XX < x - 5)
    ici = (YY >= y0) & (YY <= y1) & (XX > x - 14)
    plein = np.where(bleu[..., None], a[..., :3], c.prolonge(a[..., :3], bleu))
    d = (XX - x) * np.cos(np.arctan(np.gradient(x[:, 0])))[:, None]  # distance à la ligne, mesurée en travers
    k = np.clip(d + .5, 0, 1)[..., None]
    bout = np.dstack([plein * (1 - k) + ENCRE * k, np.where(d <= 7, 255., 0)])
    return np.where(ici[..., None], bout, a)


def flanc_dos(v, dx, dy):
    """Côté de la cuirasse et ceinture, entre la cape et le bras, posés au-dessus de la tassette."""
    a, (P, Z) = brut(v, "jupe"), vue(v)
    m = r.Morceau(a.shape)
    q = lambda *p: [(x + dx, y + dy) for x, y in p]
    m.plein(q((330, 290), (394, 292), (394, 330), (386, 352), (330, 352)), (70, 65, 66), (112, 106, 106))
    m.plein(q((330, 352), (386, 352), (388, 375), (330, 375)), (62, 36, 25), (96, 57, 38))
    for l in (q((330, 351), (386, 351)), q((330, 375), (390, 375))):
        m.trait(l, 4, NOIR_)
    m.trait(q((394, 292), (394, 330), (386, 352), (388, 377)), 7, NOIR_)
    devant = np.any([Z[p] for p in ("cape", "bras.R", "avant.R", "main.R")], 0)
    a[..., 3] *= np.arange(a.shape[0])[:, None] > 376 + dy
    return colle(r.pose(a, m.image()), P, propre(Z["jupe"], devant, 5))


def sans_filets(v):
    """Tête de dos : l'ombre du col sous le casque, sans les fins traits laissés au raccord."""
    a, z = brut(v, "tete"), vue(v)[1]
    m = a[..., 3] > 127
    b = c.prolonge(a[..., :3], m)
    k = np.ones((7, 7), np.uint8)
    lisse = np.dstack([cv2.morphologyEx(b[..., i], cv2.MORPH_CLOSE, k) for i in range(3)])
    ici = np.clip(1.5 - r.loin(z["buste"] | z["bras.R"]) / 8, 0, 1)[..., None] * (np.arange(a.shape[1])[None, :, None] > 330)
    a[..., :3] = b * (1 - ici) + lisse * ici
    t = trait(m, 5) * (ici > 0)
    return np.dstack([a[..., :3] * (1 - t) + ENCRE * t, a[..., 3]])


def dos():
    P, Z = vue("nw")
    devant = Z["cape"]
    o = {("ne", "cape"): cape("ne", [(364, 292), (365, 400), (364, 440), (360, 470), (354, 498), (347, 520), (341, 542), (337, 552)]),
         ("nw", "cape"): cape("nw", [(338, 292), (339, 330), (342, 352), (347, 372), (358, 402), (380, 443), (391, 470), (400, 505)])}
    o["ne", "jupe"], o["nw", "jupe"] = flanc_dos("ne", 22, 12), flanc_dos("nw", 0, 0)
    a = brut("nw", "avant.R")  # un bout de ceinture partait avec le coude
    a[..., 3] *= ~polygone(a.shape, [(330, 340), (351, 340), (353, 352), (359, 364), (369, 376), (369, 400), (330, 400)])
    o["nw", "avant.R"] = a
    a = brut("nw", "avant.L")
    o["nw", "avant.L"] = referme(a, propre(Z["avant.L"], devant | Z["bras.L"], 8), polygone(a.shape, [(120, 300), (192, 300), (201, 330), (209, 345), (211, 358), (208, 371), (201, 381), (190, 385), (183, 394), (170, 405), (120, 410)]))
    a = brut("nw", "main.L")
    o["nw", "main.L"] = referme(a, propre(Z["main.L"], devant | Z["avant.L"], 8), polygone(a.shape, [(120, 384), (150, 378), (176, 378), (189, 390), (195, 402), (196, 414), (191, 425), (180, 433), (120, 445)]))
    return o


def main(planche=None):
    o = {**sud_ouest(), **dos()}
    for v, p in (("se", "bras.L"), ("se", "buste"), ("se", "bras.R")):
        o[v, p] = ombre(v, p)
    P, Z = vue("se")  # coude éloigné, presque caché : la peinture telle quelle plutôt que des teintes prolongées
    a = brut("se", "bras.L")
    a[..., :3] = OMBRE
    o["se", "bras.L"] = colle(a, P, Z["bras.L"])
    o["se", "bras.L"][:, 441:, 3] = 0  # un bout du trait de l'épée en faisait une pointe
    _, Z = vue("sw")  # bras éloigné : refermé sous le torse au lieu d'une queue noire
    a = brut("sw", "bras.L")
    o["sw", "bras.L"] = referme(a, propre(Z["bras.L"], Z["buste"] | Z["avant.L"] | Z["jupe"], 7), polygone(a.shape, [(374, 280), (374, 338), (369, 352), (368, 372), (376, 392), (400, 400), (440, 400), (440, 280)]))
    o["sw", "avant.L"] = brut("sw", "avant.L")
    for v in ("ne", "nw"):
        o[v, "tete"] = sans_filets(v)
    R = []
    for (v, p), a in o.items():
        n, l, st, _ = cv2.connectedComponentsWithStats((a[..., 3] > 127).astype(np.uint8))
        a = np.dstack([a[..., :3], np.where(np.isin(l, [i for i in range(1, n) if st[i, 4] > 200]), a[..., 3], 0)])  # miettes
        m = c.morpho(a[..., 3] > 127, "close", 5)  # fentes d'un pixel aux raccords
        a = np.dstack([c.prolonge(a[..., :3], a[..., 3] > 127), m * 255.])
        nom = c.autre(p) if v in c.BASE else p
        r.ecrit(a[:, ::-1] if v in c.BASE else a, D / f"entiere_{v}_{nom}.png", True)
        f = lambda i: (i[..., :3] * (i[..., 3:] / 255) + np.array((120, 150, 130)) * (1 - i[..., 3:] / 255)).clip(0, 255).astype(np.uint8)
        y, x = np.nonzero(a[..., 3] > 0)
        w = np.s_[max(y.min() - 4, 0):y.max() + 5, max(x.min() - 4, 0):x.max() + 5]
        q = np.hstack([f(brut(v, p))[w], f(a)[w]])
        q = cv2.resize(q, None, fx=480 / q.shape[0], fy=480 / q.shape[0], interpolation=cv2.INTER_AREA if q.shape[0] > 480 else cv2.INTER_CUBIC).copy()
        cv2.putText(q, f"{v} {p}", (6, 18), 0, .6, (255, 0, 255), 2)
        R.append(q)
    if planche:
        lignes, l = [], []
        for q in R:
            if sum(i.shape[1] for i in l) + q.shape[1] > 2400:
                lignes.append(np.hstack(l)); l = []
            l.append(q)
        lignes.append(np.hstack(l)); L = max(i.shape[1] for i in lignes)
        cv2.imwrite(planche, np.vstack([np.pad(i, ((0, 6), (0, L - i.shape[1]), (0, 0))) for i in lignes])[..., ::-1])


if __name__ == "__main__":
    main(*sys.argv[1:2])
