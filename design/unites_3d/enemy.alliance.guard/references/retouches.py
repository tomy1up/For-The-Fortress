"""Retouches de Claude Code sur les peintures de Codex. Lit references/peinture_VUE_codex.png, écrit peinture_VUE.png et entiere_VUE_PIECE.png.
- Morceaux cachés (sous l'épée, sous le bouclier) qui se découvrent pendant la marche.
- 23 décembre 2026, faites sans Codex (quota épuisé), à relire par lui : épée et main droite du sud-ouest, bouclier et bracelet des vues de dos.
  L'épée et les boucliers sont les siens, déplacés ; seuls la main du sud-ouest, les bracelets et les parties cachées sont dessinés ici."""
from pathlib import Path

import cv2
import numpy as np
from PIL import Image

D = Path(__file__).resolve().parents[1]
NOIR, BLEU, SOMBRE, OR, OMBRE = (6, 6, 8), (11, 60, 165), (7, 40, 112), (246, 172, 36), (200, 128, 14)
K = 8  # dessin à l'échelle 8, puis réduit


def lit(v):
    return np.asarray(Image.open(D / "references" / f"peinture_{v}_codex.png").convert("RGBA")).astype(np.float32)


class Morceau:
    """Morceau caché, dessiné au-dessus du vide, aux couleurs de la peinture."""

    def __init__(s, taille):
        s.t = taille
        s.z = np.zeros((taille[0] * K, taille[1] * K, 4), np.uint8)

    def pt(s, p):
        return np.round((np.array(p, float) + .5) * K).astype(np.int32)

    def plein(s, p, col, haut=None):
        """Polygone d'une teinte, ou dégradé vertical de « haut » à « col »."""
        m = cv2.fillPoly(np.zeros(s.z.shape[:2], np.uint8), [s.pt(p)], 1) > 0
        y = np.nonzero(m)[0]
        t = np.ones(len(y)) if haut is None else (y - y.min()) / max(np.ptp(y), 1)
        s.z[m] = np.c_[np.array(col) * t[:, None] + np.array(haut or col) * (1 - t[:, None]), np.full(len(y), 255)]

    def trait(s, p, e):
        cv2.polylines(s.z, [s.pt(p)], False, NOIR + (255,), int(e * K), cv2.LINE_AA)

    def image(s):
        z = s.z.astype(np.float32)
        z[..., :3] *= z[..., 3:] / 255
        z = cv2.resize(z, s.t[::-1], interpolation=cv2.INTER_AREA)
        z[..., :3] /= np.maximum(z[..., 3:] / 255, 1e-3)
        return z

    def ecrit(s, nom):
        e = np.clip(s.image(), 0, 255).astype(np.uint8)
        e[..., 3] = np.where(e[..., 3] > 127, 255, 0)
        Image.fromarray(e).save(D / f"entiere_{nom}.png")


def pointe(a, bout, boite, epais=6.5):
    """Trait de la pointe de l'épée ramené à l'épaisseur des autres : au-delà, il resterait posé sur le tissu."""
    x0, y0, x1, y1 = boite
    p = a[y0:y1, x0:x1]
    y, x = np.mgrid[y0:y1, x0:x1]
    m = (p[..., :3].max(-1) < 90) & (np.hypot(x - bout[0], y - bout[1]) > epais) & (p[..., 3] > 200)
    m = cv2.dilate(m.astype(np.uint8), np.ones((3, 3), np.uint8)) > 0
    m &= np.hypot(x - bout[0], y - bout[1]) > epais
    p[m, :3] = np.median(p[(p[..., 2] > 120) & (p[..., 0] < 60)][:, :3], 0)


def region(a, points, seuil=66):
    """Aplats de couleur, entourés de noir, qui contiennent ces points ; seuil plus bas pour le bois et le cuir, presque noirs."""
    clair = ((a[..., :3].max(-1) > seuil) & (a[..., 3] > 200)).astype(np.uint8)
    _, lab = cv2.connectedComponents(clair, connectivity=4)
    return np.isin(lab, [lab[y, x] for x, y in points if lab[y, x]])


def deplace(a, masque, M, epais=7):
    """Objet peint déplacé par la matrice M, son trait refait à l'épaisseur des autres : image RGBA de la taille de la peinture."""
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
    d = cv2.distanceTransform((~m).astype(np.uint8), cv2.DIST_L2, 5)
    c[~m] = NOIR
    o = np.dstack([np.clip(c, 0, 255), np.where(d <= epais * k, 255, 0)]).astype(np.float32)
    return cv2.resize(o, (L, H), interpolation=cv2.INTER_AREA)


def pose(fond, dessus):
    """Pose une image RGBA sur une autre."""
    f = dessus[..., 3:] / 255
    al = f + fond[..., 3:] / 255 * (1 - f)
    c = (dessus[..., :3] * f + fond[..., :3] * fond[..., 3:] / 255 * (1 - f)) / np.maximum(al, 1e-4)
    return np.dstack([c, al * 255])


def axe(de, vers, long=1., angle=0., miroir=False):
    """Matrice qui amène le point « de » sur « vers » : retournement, allongement le long de l'arme, rotation (degrés, sens de l'image)."""
    a0, r = np.radians(angle[0]), np.radians(angle[1])
    u = np.array([np.cos(a0), np.sin(a0)])
    E = np.eye(2) + (long - 1) * np.outer(u, u)
    F = np.diag([-1., 1.]) if miroir else np.eye(2)
    R = np.array([[np.cos(r), -np.sin(r)], [np.sin(r), np.cos(r)]])
    A = R @ F @ E
    return np.c_[A, np.array(vers, float) - A @ np.array(de, float)]


def matiere(a, nom):
    r, g, b = np.moveaxis(a[..., :3], -1, 0)
    clair = (a[..., :3].max(-1) > 66) & (a[..., 3] > 200)
    return clair & {"bleu": b > r + 50, "or": (r > 150) & (b < .55 * r), "acier": np.abs(r - b) < 26}[nom]


def etend(a, source, sigma=9.):
    """Teintes d'une matière, prolongées en fondu au-delà de ce qui est peint."""
    p = cv2.erode(source.astype(np.uint8), np.ones((3, 3), np.uint8)).astype(np.float32)
    w = cv2.GaussianBlur(p, (0, 0), sigma)
    c = cv2.GaussianBlur(a[..., :3] * p[..., None], (0, 0), sigma)
    w2 = cv2.GaussianBlur(p, (0, 0), 4 * sigma)
    c2 = cv2.GaussianBlur(a[..., :3] * p[..., None], (0, 0), 4 * sigma)
    k = np.clip(w / .02, 0, 1)[..., None]
    return c / np.maximum(w, 1e-6)[..., None] * k + c2 / np.maximum(w2, 1e-6)[..., None] * (1 - k)


def cache_sw(a, trou):
    """Sud-ouest : cuisse, pan lointain, bordure et bleu du panneau central que l'ancienne lame couvrait."""
    H, L = a.shape[:2]
    yy, xx = np.mgrid[:H, :L]
    ici = (xx > 200) & (xx < 345) & (yy > 380) & (yy < 530) & ~trou
    e = np.zeros((H, L, 4), np.float32)

    def traits(*l):
        m = Morceau((H, L))
        for p, ep in l:
            m.trait(p, ep)
        return pose(e, m.image())

    for nom, p in (("acier", [(236, 440), (276, 455), (268, 508), (240, 505), (224, 480)]),
                   ("bleu", [(262, 408), (300, 405), (282, 440), (270, 464), (234, 445)]),
                   ("or", [(283, 425), (292, 425), (282, 474), (268, 467)]),
                   ("bleu", [(300, 400), (335, 400), (335, 520), (284, 520), (291, 460)]),
                   ("or", [(291, 398), (302, 401), (291, 460), (284, 516), (268, 522), (270, 500), (279, 450)])):
        m = Morceau((H, L))
        m.plein(p, (255, 255, 255))
        c = etend(a, matiere(a, nom) & ici & (yy > 470 if nom == "acier" else yy > 0))
        e = pose(e, np.dstack([c, m.image()[..., 3]]))
        if nom == "or" and p[0][0] == 283:  # ourlet du pan lointain, posé avant le panneau central qui passe devant
            e = traits(([(236, 447), (226, 482), (229, 492)], 7), ([(282, 432), (270, 465)], 2.4), ([(258, 409), (246, 424), (232, 443), (234, 448), (270, 469), (280, 475)], 6.5))
    return traits(([(302, 401), (291, 460), (284, 514)], 2.6), ([(289, 402), (277, 450), (266, 522)], 6))


def poing_sw(taille, centre, angle):
    """Main droite vue du côté du pouce : le gant de cuir se referme sur la poignée (modèle : la même main, en nord-ouest)."""
    m = Morceau(taille)
    a = np.radians(angle)
    u, n = np.array([-np.cos(a), np.sin(a)]), np.array([np.sin(a), np.cos(a)])  # vers la garde ; vers le bas de la main
    q = lambda s, t: tuple(np.array(centre) + s * u + t * n)

    def ovale(s0, s1, t0, t1, col, haut, trait):
        c, r = ((s0 + s1) / 2, (t0 + t1) / 2), ((s1 - s0) / 2, (t1 - t0) / 2)
        w = np.linspace(0, 2 * np.pi, 60)
        f = lambda x: np.sign(x) * np.abs(x) ** .7  # coins ronds
        p = [q(c[0] + r[0] * f(np.cos(k)), c[1] + r[1] * f(np.sin(k))) for k in w]
        m.trait(p + p[:1], trait)
        m.plein(p, col, haut)

    x, y = centre
    m.plein([(x - 12, y - 40), (x + 36, y - 32), (x + 29, y - 6), (x - 17, y - 10)], (118, 116, 124), (164, 162, 170))  # bord du gantelet, au poignet
    m.trait([(x - 12, y - 40), (x - 17, y - 10)], 7)
    m.trait([(x + 36, y - 32), (x + 29, y - 6)], 7)
    poignet, m = m.image(), Morceau(taille)
    ovale(-20, 21, -18, 10, (56, 42, 37), (84, 65, 56), 13)
    doigt = lambda k, d: (-15.6 + 10.6 * k - 5 + d, -15.6 + 10.6 * k + 5 - d, 0, 19 - 1.2 * abs(k - 1.5) - d)
    for k in range(4):  # auriculaire vers le pommeau, index vers la garde
        ovale(*doigt(k, 0), (52, 38, 32), (100, 76, 63), 12)
    for k in range(4):
        ovale(*doigt(k, .3), (52, 38, 32), (100, 76, 63), 2.4)
    ovale(-9, 20, -11, 2, (74, 55, 47), (116, 91, 76), 3)  # pouce
    return poignet, m.image()


def epee_sw(a, se, ne):
    """Sud-ouest : la lame part devant lui, vers la gauche, comme dans les autres vues. Épée du sud-est, retournée et raccourcie."""
    H, L = a.shape[:2]
    lame = region(a, [(215, 415), (195, 450), (240, 440), (230, 460), (225, 400)])
    main = region(a, [(190, 395), (170, 422), (180, 425), (190, 428)])
    autres = (a[..., :3].max(-1) > 66) & (a[..., 3] > 200) & ~lame & ~main
    loin = lambda m: cv2.distanceTransform((~m).astype(np.uint8), cv2.DIST_L2, 5)
    y, x = np.mgrid[:H, :L]
    noir = ~autres & ~lame & ~main
    trou = lame | main | ((loin(lame) < 9.5) & (x > 226)) | (noir & (loin(lame) < 13) & (x > 226)) | (noir & (loin(lame | main) < 13) & (x <= 240) & (loin(autres & (y < 395)) > 5.5))
    trou = cv2.dilate(trou.astype(np.uint8), np.ones((3, 3), np.uint8)) > 0
    bras, pan = region(a, [(215, 345), (200, 372)]), region(a, [(270, 410)])
    trou &= ~((loin(bras) < 6.5) & ~main & ~lame) & ~((loin(pan) < 6.5) & (y < 422) & (x > 240) & ~lame)  # leur contour reste
    eclat = (x > 266) & (x < 284) & (y > 426) & (y < 448) & (a[..., 0] > a[..., 2] - 12) & (a[..., 0] > 40)  # reste de l'ancien ourlet
    trou |= cv2.dilate(eclat.astype(np.uint8), np.ones((3, 3), np.uint8)) > 0
    corps = a.copy()
    corps[trou] = 0
    bas = cache_sw(a, trou | (loin(lame) < 10))
    bas[..., 3] *= cv2.GaussianBlur((cv2.dilate(trou.astype(np.uint8), np.ones((3, 3), np.uint8)) * (x > 226)).astype(np.float32), (0, 0), .6)
    centre, angle = (189, 417), 29.
    M = axe((190, 452), centre, .76, (23.1, 23.1 - angle), True)
    u = np.array([-np.cos(np.radians(angle)), np.sin(np.radians(angle))])
    pommeau = deplace(ne, region(ne, [(418, 465)]), axe((418, 472.5), np.array(centre) - 35 * u, 1., (0, 0)) * [[1.068, 1, 1], [1, 1.068, 1]] - [[0, 0, .068 * 418], [0, 0, .068 * 472.5]])
    fer = deplace(se, region(se, [(222, 440), (205, 490), (238, 425), (260, 463), (250, 480)]), M)
    poignet, poing = poing_sw((H, L), centre, angle)
    bord = Morceau((H, L))  # bas du bracelet, refait à l'endroit de la coupe
    bord.trait([(180, 384), (190, 383), (201, 385.5), (212, 391), (221, 397)], 4.5)
    r = np.zeros_like(a)
    for couche in (pommeau, bas, poignet, corps, bord.image(), poing, fer):
        r = pose(r, couche)
    return r


def sans(a, vieux, trait=9.):
    """La peinture sans un objet : le noir ne reste que là où il borde une autre pièce."""
    autres = (a[..., :3].max(-1) > 66) & (a[..., 3] > 200) & ~vieux
    autres = cv2.morphologyEx(autres.astype(np.uint8), cv2.MORPH_OPEN, np.ones((2, 2), np.uint8)) > 0
    loin = cv2.distanceTransform((~autres).astype(np.uint8), cv2.DIST_L2, 5)
    pres = cv2.distanceTransform((~vieux).astype(np.uint8), cv2.DIST_L2, 5) < 14
    o = a.copy()
    o[(cv2.dilate(vieux.astype(np.uint8), np.ones((5, 5), np.uint8)) > 0) & ~autres] = NOIR + (255,)  # bord teinté de l'objet retiré
    o[vieux | (pres & (loin > trait))] = 0
    return o


def bouclier(a, points, M, or_, bois, planches, sangles):
    """Bouclier vu de l'intérieur, agrandi par M ; ce que le corps cache est dessiné dessous. Points dans le repère de la peinture d'origine."""
    vu = region(a, points, 40)
    plein = cv2.morphologyEx(vu.astype(np.uint8), cv2.MORPH_CLOSE, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (9, 9))) > 0
    autres = (a[..., :3].max(-1) > 66) & (a[..., 3] > 200) & ~vu
    plein &= cv2.distanceTransform((~autres).astype(np.uint8), cv2.DIST_L2, 5) > 7.5  # sans le trait du corps posé devant
    t = lambda p: (np.array(p, float) @ M[:, :2].T + M[:, 2]).tolist()
    m = Morceau(a.shape[:2])
    m.plein(t(or_), (172, 106, 8), (204, 136, 20))
    c = np.median(a[vu & (a[..., 0] < 95) & (np.abs(a[..., 0] - a[..., 2]) < 26)][:, :3], 0)  # teinte du bois peint
    m.plein(t(bois), tuple(c * .94), tuple(c * 1.06))
    for p in planches:
        m.trait(t(p), 1.8)
    for p in sangles:
        m.plein(t(p), (110, 62, 8), (150, 88, 14))
        m.trait(t(p + p[:1]), 2.6)
    m.trait(t(bois + bois[:1]), 2.6)
    e, w = m.image(), deplace(a, plein, M, 0)
    fondu = np.clip(cv2.distanceTransform((w[..., 3] > 127).astype(np.uint8), cv2.DIST_L2, 5) / 7, 0, 1)
    dore = lambda i: i[..., 0] - i[..., 2] > 90
    w[..., 3] *= np.where((e[..., 3] > 250) & ((w[..., 0] - w[..., 2] < 34) | (dore(e) & dore(w))), fondu, 1)  # raccord fondu, bois sur bois et or sur or
    bois_e = (e[..., 3] > 127) & (e[..., :3].max(-1) < 90)
    w[..., 3] *= ~(np.maximum.accumulate(bois_e, 1) & ((e[..., 3] < 1) | dore(e) | (cv2.dilate(dore(e).astype(np.uint8), np.ones((5, 5), np.uint8)) > 0)))  # bordure de droite : redessinée d'un seul tenant
    droite = np.where((e[..., 3] > 127).any(1), e.shape[1] - 1 - (e[:, ::-1, 3] > 127).argmax(1), e.shape[1])
    w[..., 3] *= np.arange(e.shape[1])[None] <= droite[:, None]  # rien au-delà du bord redessiné
    e = pose(e, w)
    k = 4
    g = cv2.resize(e[..., 3], None, fx=k, fy=k, interpolation=cv2.INTER_CUBIC) > 127
    d = cv2.distanceTransform((~g).astype(np.uint8), cv2.DIST_L2, 5)
    bord = np.dstack([np.full(g.shape + (3,), 6.), np.where(d <= 7 * k, 255., 0)]).astype(np.float32)
    return vu, pose(cv2.resize(bord, a.shape[1::-1], interpolation=cv2.INTER_AREA), e)


def bracelet(a, haut, bas):
    """Bracelet doré du poignet droit, présent de face et oublié de dos."""
    def arc(p):  # courbe qui passe par trois points
        p, t = np.array(p, float), np.linspace(0, 1, 13)[:, None]
        return [tuple(q) for q in p[0] * (1 - t) * (1 - 2 * t) + p[1] * 4 * t * (1 - t) + p[2] * t * (2 * t - 1)]

    haut, bas = arc(haut), arc(bas)
    m = Morceau(a.shape[:2])
    for h, b in ((haut[0], bas[0]), (haut[-1], bas[-1])):  # bouts ronds : le trait part plus bas que le bord, sans ergot
        h, b = np.array(h), np.array(b)
        m.trait([h + .38 * (b - h), h + .8 * (b - h)], 9)
    m.plein(haut + bas[::-1], (208, 138, 14), (250, 190, 52))
    n = len(haut) // 2
    m.plein(haut[n - 2:n + 1] + bas[n - 2:n + 1][::-1], (246, 178, 40), (255, 236, 130))  # reflet
    m.trait(haut, 2.6)
    m.trait(bas, 2.6)
    return pose(a, m.image())


def dos_ne(a):
    M = np.array([[1.22, 0, 225 - 1.22 * 225], [0, 1.22, 384 - 1.22 * 373]])
    vu, b = bouclier(a, [(175, 300), (215, 262), (170, 400), (190, 480), (185, 360), (190, 440), (200, 310), (197, 408), (230, 408), (204, 416), (252, 400), (200, 452), (212, 445)], M,
                     [(240, 246), (287, 298), (286, 340), (270, 392), (240, 444), (206, 484), (193, 501), (196, 470), (205, 380), (222, 290)],
                     [(238, 266), (274, 303), (273, 340), (258, 388), (230, 434), (197, 484), (180, 440), (174, 390), (180, 322), (205, 292)],
                     [[(207, 384), (207, 470)], [(232, 285), (232, 425)], [(256, 296), (253, 390)]], [])
    corps = bracelet(sans(a, vu), [(408, 434), (434, 439), (455, 420)], [(412, 447), (438, 451), (460, 431)])
    return pose(b, corps), b


def dos_nw(a, ne):
    M = np.array([[1.11, 0, 232 - 1.11 * 232], [0, 1.11, 0 + 391 - 1.11 * 391]])
    vu, b = bouclier(a, [(185, 310), (175, 400), (195, 490), (250, 268), (190, 400), (215, 300), (240, 300), (258, 300), (212, 480), (225, 480), (215, 365), (235, 362), (212, 435), (240, 435), (225, 455), (262, 430), (250, 455), (232, 490)], M,
                     [(235, 252), (290, 305), (289, 350), (276, 410), (262, 447), (236, 492), (212, 530), (214, 480), (220, 380), (228, 290)],
                     [(236, 270), (277, 312), (276, 350), (265, 405), (250, 440), (212, 503), (190, 440), (184, 390), (190, 332), (212, 295)],
                     [[(219, 292), (219, 480)], [(252, 288), (250, 440)]], [[(232, 357), (264, 357), (264, 372), (232, 372)]])
    poing = region(a, [(470, 442), (490, 444), (474, 456), (487, 457), (502, 454), (514, 420), (507, 440)], 40)
    epee = region(a, [(450, 440), (465, 465), (522, 438), (441, 442)])
    corps = sans(a, vu | poing | epee)
    corps[398:432, 512:535] = 0  # reste du trait de l'ancien poing
    c, u = np.array([489., 446.]), np.array([-np.cos(np.radians(19)), -np.sin(np.radians(19))])
    tourne = axe((488, 446), c, 1., (0, 26))  # garde, poing et pommeau tournent ensemble autour du poignet
    lame = deplace(ne, region(ne, [(500, 430), (500, 445)]), axe((447, 459), c - 3 * u, 1., (-24.1, -5), True))
    fer = pose(lame, deplace(a, region(a, [(450, 440), (455, 450)]), tourne))
    pouce = region(a, [(514, 420)], 40)  # bout de gant isolé derrière le poignet : effacé, il flotterait après la rotation
    paume = cv2.morphologyEx((poing & ~pouce).astype(np.uint8), cv2.MORPH_CLOSE, np.ones((5, 5), np.uint8)) > 0
    gant = a.copy()  # cuir un peu plus clair, comme au sud-ouest : presque noir, il se confondait avec le trait
    gant[paume & (a[..., :3].max(-1) > 44), :3] *= (1.36, 1.28, 1.24)
    main = deplace(np.minimum(gant, 255), paume, tourne)
    pommeau = deplace(a, region(a, [(522, 438)]), axe((522, 439), c - 32 * u, 1., (0, 0)))
    manche = Morceau(a.shape[:2])  # poignée, cachée par la main : l'épée est fournie entière, d'un seul bloc
    manche.trait([tuple(c - 30 * u), tuple(c + 34 * u)], 25)
    n = np.array([-u[1], u[0]]) * 5.5
    manche.plein([tuple(c - 30 * u + n), tuple(c + 34 * u + n), tuple(c + 34 * u - n), tuple(c - 30 * u - n)], (74, 54, 44), (104, 78, 64))
    epee = pose(pose(manche.image(), fer), pommeau)
    epee[..., 3] = np.where(epee[..., 3] > 127, 255, 0)
    Image.fromarray(np.clip(epee, 0, 255).astype(np.uint8)).save(D / "entiere_nw_arme.png")
    r = b
    ombre = Morceau(a.shape[:2])  # sous le poignet, entre le bracelet et le pommeau
    ombre.plein([(494, 428), (514, 420), (516, 446), (496, 450)], NOIR)
    ourlet = Morceau(a.shape[:2])  # coin du pan droit, que l'ancienne garde mordait
    ourlet.trait([(456, 469), (464.5, 481), (457, 496)], 6)
    for couche in (fer, ombre.image(), main, ourlet.image(), corps):
        r = pose(r, couche)
    creux = r[408:434, 278:300]  # entre l'avant-bras, la ceinture et le bouclier : ombre, pas le décor
    creux[:] = pose(np.dstack([np.full(creux.shape[:2] + (3,), 7.), np.full(creux.shape[:2], 255.)]), creux)
    r = bracelet(r, [(464, 416), (487, 428), (508, 411)], [(469, 428), (490, 440), (511, 422)])
    return pose(r, pommeau), b


if __name__ == "__main__":
    for v in ("se", "sw", "ne", "nw"):
        a = lit(v)
        if v == "se":
            pointe(a, (353.5, 521), (356, 510, 370, 532))
            m = Morceau(a.shape[:2])  # sous l'épée : bas du pan de gauche avec son ourlet doré, bordure du panneau central
            m.plein([(250, 440), (322, 440), (306, 472), (301, 491), (235, 468)], BLEU, (13, 66, 180))
            m.plein([(306, 472), (322, 476), (318, 505), (232, 477), (235, 467), (300, 490)], OR)
            m.trait([(323, 440), (307, 472), (301, 491), (235, 468)], 2.4)
            m.trait([(250, 440), (229, 474), (233, 480), (319, 509)], 7)
            m.plein([(326, 470), (341, 470), (340, 535), (321, 535)], OR)
            m.plein([(343, 470), (372, 470), (372, 535), (342, 535)], (11, 58, 158))
            m.trait([(341.5, 470), (341, 535)], 2.6)
            m.trait([(323, 470), (318, 535)], 6)
            m.ecrit("se_jupe")
        if v == "sw":
            a = epee_sw(a, lit("se"), lit("ne"))
        if v in ("ne", "nw"):
            a, b = dos_ne(a) if v == "ne" else dos_nw(a, lit("ne"))
            b[..., 3] = np.where(b[..., 3] > 127, 255, 0)
            Image.fromarray(np.clip(b, 0, 255).astype(np.uint8)).save(D / f"entiere_{v}_bouclier.png")
        Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).save(D / f"peinture_{v}.png")
