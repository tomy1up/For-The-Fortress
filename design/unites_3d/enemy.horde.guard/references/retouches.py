"""Retouches de Claude Code sur les peintures de Codex. Lit references/peinture_VUE_codex.png, écrit peinture_VUE.png et entiere_VUE_PIECE.png.
Faites le 23 décembre 2026 sans Codex (quota épuisé), à relire par lui. L'épée, les mains et les boucliers sont les siens, déplacés ou agrandis ;
seuls les morceaux que la peinture cache sont dessinés ici : cape derrière les jambes, bord du panneau central, dos du bouclier, lame du nord-ouest."""
import sys
from pathlib import Path

import cv2
import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[4] / "prototype" / "tools" / "animation_3d"))
import retouche as r  # noqa: E402

D = Path(__file__).resolve().parents[1]
S = 42  # seuil entre couleur et trait : l'armure est presque noire


def lit(v):
    return r.lit(D / "references" / f"peinture_{v}_codex.png")


def tissu(a):
    c = a[..., :3]
    return (c[..., 0] - c[..., 1] > 7) & (c[..., 2] - c[..., 1] > 3) & (c.max(-1) > 24) & (a[..., 3] > 200)


def cape(a, points, contour, plis):
    """Cape derrière les jambes, en entier : ce que la peinture montre, et le reste prolongé à ses teintes, avec quelques plis et son contour.
    plis : (creux de l'ourlet, haut du pli)."""
    _, lab = cv2.connectedComponents(tissu(a).astype(np.uint8), connectivity=4)
    vu = np.isin(lab, [lab[y, x] for x, y in points])
    m = r.Morceau(a.shape)
    m.plein(contour, (255, 255, 255))
    franc = cv2.erode(cv2.morphologyEx((vu & (a[..., :3].max(-1) > 40)).astype(np.uint8), cv2.MORPH_OPEN, np.ones((7, 7), np.uint8)), np.ones((5, 5), np.uint8)) > 0  # sans les bords mêlés de trait : ils se prolongeaient en griffures
    c = r.etend(a, franc, 12.)
    c = c * np.clip(56 / np.maximum(c.max(-1, keepdims=True), 1), .8, 1.6)  # assez clair pour ne pas passer pour du trait
    e = np.dstack([c, m.image()[..., 3:]])
    m = r.Morceau(a.shape)
    for (x, y), (u, v) in plis:
        m.plein([(x - 7, y - 16), (u, v), (x + 8, y - 16), (x, y)], (255, 255, 255))
    e[..., :3] *= 1 - .3 * m.image()[..., 3:] / 255
    f = np.clip(cv2.distanceTransform(franc.astype(np.uint8), cv2.DIST_L2, 5)[..., None] / 5, 0, 1)  # raccord en fondu avec la partie peinte
    e[..., :3] = e[..., :3] * (1 - f) + a[..., :3] * f
    m = r.Morceau(a.shape)
    m.trait(contour + contour[:1], 13)
    return r.pose(m.image(), e)


def cape_se(a):
    return cape(a, [(246, 378), (181, 505), (307, 524), (493, 524), (431, 363)],
                [(215, 300), (440, 300), (468, 400), (482, 452), (496, 488), (501, 514), (503, 545), (484, 527), (470, 512), (462, 552), (449, 530), (437, 572), (420, 541), (402, 557),
                 (386, 540), (364, 566), (349, 547), (333, 574), (319, 591), (312, 537), (290, 562), (282, 552), (270, 566), (262, 548), (244, 580), (233, 543), (217, 566), (200, 522),
                 (181, 547), (176, 524), (156, 549), (158, 502), (163, 494), (174, 466), (215, 390)],
                [((200, 522), (212, 440)), ((233, 543), (240, 420)), ((262, 548), (264, 440)), ((420, 541), (416, 430)), ((449, 530), (440, 420)), ((470, 512), (454, 440))])


def cape_sw(a):
    return cape(a, [(256, 376), (211, 483), (368, 548)],
                [(262, 300), (440, 300), (462, 400), (474, 470), (466, 508), (455, 552), (441, 528), (429, 573), (412, 541), (394, 561), (387, 551), (371, 591), (356, 552),
                 (345, 568), (333, 540), (312, 556), (298, 530), (283, 570), (269, 533), (254, 562), (243, 524), (228, 545), (218, 499), (195, 517), (201, 485), (213, 458), (232, 415), (248, 370)],
                [((218, 499), (232, 430)), ((243, 524), (252, 420)), ((269, 533), (272, 440)), ((298, 530), (292, 430)), ((412, 541), (408, 430)), ((441, 528), (432, 420)), ((463, 511), (452, 430))])


def retouche_se(a):
    """Trait trop épais à la pointe de l'épée ; bord du panneau central, sous la lame."""
    y, x = np.mgrid[:a.shape[0], :a.shape[1]]
    d = np.hypot(x - 350, y - 501.5)
    m = (x > 353) & (x < 372) & (y > 488) & (y < 520) & (a[..., :3].max(-1) < 66) & (d > 6.5)
    m = r.gonfle(m, 3) & (d > 6.5) & (x > 353)
    a[m, :3] = r.etend(a, tissu(a) & (x > 358), 5.)[m]
    p = r.Morceau(a.shape)
    p.plein([(345, 440), (380, 440), (380, 530), (331, 530), (337, 492)], (88, 48, 82), (100, 56, 94))
    p.trait([(345, 440), (337, 492), (331, 530)], 6)
    r.ecrit(p.image(), D / "entiere_se_jupe.png", True)
    return a


def retouche_sw(a, ne, nw):
    """L'épée part devant lui, vers la gauche, comme dans les autres vues : celle de la même vue, retournée. Main du nord-ouest, vue du même côté."""
    lame, garde = r.region(a, [(229, 437)], S), r.region(a, [(224, 395)], S)
    poing = r.region(a, [(187, 388), (158, 407), (168, 418), (181, 421)], S)
    ourlet = r.region(a, [(275, 425), (278, 396)], S)
    y, x = np.mgrid[:a.shape[0], :a.shape[1]]
    corps = r.sans(a, lame | garde | poing, 6.5, S)
    trou = (r.loin(lame | garde) < 11) & (x > 236) & ~(r.loin(ourlet) < 6.5)  # contour de l'ancienne lame, posé sur le panneau et le genou
    trou |= (r.loin(lame | garde) < 13) & (r.loin(r.region(a, [(208, 490)], S)) < 9) & (y < 475)  # et sur le pan de cape
    corps[trou] = 0
    ici = (r.gonfle(corps[..., 3] < 128, 3) & (r.loin(lame | garde | poing) < 14))[..., None]
    fond = cape_sw(a)
    r.ecrit(fond, D / "entiere_sw_cape.png", True)
    m = r.Morceau(a.shape)  # cuisse, genou et bord du panneau central, sous l'ancienne lame
    m.plein([(246, 432), (300, 425), (292, 480), (286, 505), (226, 500), (232, 470)], (66, 63, 64), (52, 49, 50))
    m.trait([(246, 432), (232, 466), (226, 480)], 7)
    m.trait([(220, 496), (250, 465), (287, 494)], 13)
    m.plein([(222, 496), (250, 468), (284, 494), (280, 504), (226, 504)], (128, 126, 129), (150, 148, 151))
    m.plein([(231, 497), (250, 480), (275, 496), (270, 506), (236, 506)], (92, 89, 90), (76, 73, 74))
    m.trait([(231, 497), (250, 480), (275, 496)], 2.4)
    pan, bord = r.Morceau(a.shape), r.Morceau(a.shape)  # panneau : à ses propres teintes
    pan.plein([(302, 398), (330, 398), (330, 512), (293, 512), (297, 460)], (255, 255, 255))
    bord.trait([(302, 398), (298, 450), (292, 512)], 6)
    bas = r.pose(m.image(), np.dstack([r.etend(a, tissu(a) & (x > 296) & (x < 370) & (y > 400), 5.), pan.image()[..., 3]]), bord.image())
    c, angle = np.array([190., 397.]), 22.
    u = np.array([-np.cos(np.radians(angle)), np.sin(np.radians(angle))])
    gant = nw.copy()
    gant[..., :3] *= (1.25, 1.22, 1.22)  # la main du nord-ouest est dans l'ombre du corps ; ici elle est au jour
    main = r.deplace(np.minimum(gant, 255), r.ferme(r.region(nw, [(475, 436), (509, 433), (496, 447)], 30), 5), r.axe((493, 440), c, 1., (0, 13 - angle), taille=1.25), 6)
    paume = r.Morceau(a.shape)  # dos du gant, entre le bracelet et les doigts
    paume.trait([(181, 366), (166, 392)], 13)
    paume.trait([(222, 382), (221, 402)], 13)
    paume.plein([(181, 362), (226, 380), (221, 402), (166, 394)], (84, 81, 82), (62, 59, 60))
    fer = r.deplace(a, lame | garde, r.axe((185, 400), c, 1., (0, 37.5 - angle), True))
    pommeau = r.deplace(ne, r.region(ne, [(428, 460)], S), r.axe((428, 463), c - 37 * u))
    return r.pose(fond * np.where(ici, 1, [1, 1, 1, 0]), bas * np.where(ici, 1, [1, 1, 1, 0]), pommeau, paume.image(), main, corps, fer)


def bouclier(a, vu, M, contour, creux, rayures, sangles, bois):
    """Bouclier vu de l'intérieur, agrandi par M ; ce que le corps cache est dessiné dessous. Points dans le repère de la peinture d'origine."""
    plein = r.ferme(vu, 9)
    autres = (a[..., :3].max(-1) > S) & (a[..., 3] > 200) & ~vu
    plein &= r.loin(autres) > 7.5  # sans le trait du corps posé devant
    t = lambda p: (np.array(p, float) @ M[:, :2].T + M[:, 2]).tolist()
    m = r.Morceau(a.shape)
    m.plein(t(contour), (112, 110, 112), (138, 136, 138))
    m.plein(t(creux), tuple(bois * .96), tuple(bois * 1.06))
    for p in rayures:
        m.trait(t(p), 1.6, tuple(int(q) for q in bois * .6))
    for p in sangles:
        m.trait(t(p + p[:1]), 9)
        m.plein(t(p), (72, 70, 71), (96, 94, 95))
    m.trait(t(creux + creux[:1]), 5)
    e, w = m.image(), r.deplace(a, plein, M, 0)
    fondu = np.clip(cv2.distanceTransform((w[..., 3] > 127).astype(np.uint8), cv2.DIST_L2, 5) / 6, 0, 1)
    w[..., 3] *= np.where(e[..., 3] > 250, fondu, 1)
    m = r.Morceau(a.shape)
    m.trait(t(contour + contour[:1]), 15)
    e = r.pose(m.image(), e, w)
    g = r.loin(e[..., 3] > 200)  # contour : 7 px autour de l'ensemble
    k = np.dstack([np.full(g.shape + (3,), 6.), np.clip(7.5 - r.loin(w[..., 3] > 127), 0, 1) * 255])
    del g
    return r.pose(k, e)


def dos_ne(a):
    vu = r.region(a, [(216, 242), (177, 385), (209, 406), (240, 399)], 34)
    y, x = np.mgrid[:a.shape[0], :a.shape[1]]
    vu |= (x > 180) & (x < 199) & (y > 280) & (y < 299) & (a[..., :3].max(-1) > 30) & (x + y < 492)  # éclats du bois, contre l'épaulière
    M = r.axe((225, 384), (225, 392), taille=1.2)
    b = bouclier(a, vu, M, [(218, 228), (262, 262), (276, 312), (268, 372), (246, 438), (201, 516), (184, 490), (169, 460), (155, 410), (148, 360), (148, 300)],
                 [(218, 254), (246, 278), (257, 316), (250, 368), (230, 430), (200, 490), (182, 450), (170, 400), (164, 360), (164, 308)],
                 [[(222, 262), (206, 470)]], [[(186, 402), (242, 389), (242, 407), (188, 421)]], np.array([40., 36., 40.]))
    return r.pose(b, r.sans(a, vu, 7, 34)), b


def dos_nw(a, ne):
    vu = r.region(a, [(224, 253), (207, 320), (201, 349), (202, 424), (204, 352), (205, 427), (200, 470), (200, 510)], 34)
    y, x = np.mgrid[:a.shape[0], :a.shape[1]]
    dessin = vu & ~((x > 243) & (y > 380))  # le bout de la sangle, dans l'ombre du bras, bavait sur le bord
    M = r.axe((215, 390), (215, 390), taille=1.) @ np.diag([1.1, 1.18, 1]); M[:, 2] = np.array([215, 390]) - M[:, :2] @ [215, 390]
    b = bouclier(a, dessin, M, [(225, 239), (262, 285), (268, 345), (267, 398), (263, 430), (233, 470), (201, 524), (180, 475), (164, 405), (158, 350), (160, 311)],
                 [(225, 262), (247, 296), (252, 345), (251, 396), (247, 428), (223, 462), (203, 498), (190, 460), (178, 400), (175, 350), (177, 318)],
                 [[(221, 270), (203, 490)]], [[(193, 342), (247, 340), (247, 360), (193, 362)], [(195, 416), (243, 413), (243, 433), (195, 437)]], np.array([40., 36., 40.]))
    poing = r.region(a, [(475, 436), (509, 433), (496, 447)], 30)
    garde, boule = r.region(a, [(457, 427)], S), r.region(a, [(532, 427)], S)
    corps = r.sans(a, vu | poing | garde | boule | r.region(a, [(444, 435), (250, 425)], S), 7, 34)
    c, angle = np.array([492., 443.]), 19.
    u = np.array([-np.cos(np.radians(angle)), -np.sin(np.radians(angle))])
    tourne = r.axe((492, 440), c, 1., (0, 13 + angle))  # garde, main et pommeau tournent ensemble autour du poignet : la lame monte vers l'avant
    lame = r.deplace(ne, r.region(ne, [(521, 416)], S), r.axe((462, 449), c - 2 * u, 1., (0, angle - 32), True))
    fer = r.pose(lame, r.deplace(a, garde, tourne))
    main = r.deplace(a, r.ferme(poing, 5), tourne, 6)
    pommeau = r.deplace(a, boule, tourne)
    manche = r.Morceau(a.shape)  # poignée, cachée par la main : l'épée est fournie entière, d'un seul bloc
    manche.trait([tuple(c - 30 * u), tuple(c + 30 * u)], 23)
    n = np.array([-u[1], u[0]]) * 5
    manche.plein([tuple(c - 30 * u + n), tuple(c + 30 * u + n), tuple(c + 30 * u - n), tuple(c - 30 * u - n)], (74, 54, 44), (104, 78, 64))
    r.ecrit(r.pose(manche.image(), fer, pommeau), D / "entiere_nw_arme.png", True)
    poignet = r.Morceau(a.shape)  # entre le bracelet et la main tournée
    poignet.plein([(470, 420), (514, 412), (521, 426), (518, 444), (474, 446)], r.NOIR)
    return r.pose(b, fer, poignet.image(), pommeau, main, corps), b


def sous_la_capuche(a, point, boites, v):
    """Bord des épaulières sous la capuche : le trait peint, puis du noir. Sans lui, le métal se prolongeait dessous et mangeait le trait quand la tête bouge."""
    _, lab = cv2.connectedComponents((tissu(a) & (a[..., :3].max(-1) > 34)).astype(np.uint8), connectivity=4)
    capuche = r.ferme(lab == lab[point[1], point[0]], 5)
    dehors = cv2.distanceTransform(capuche.astype(np.uint8), cv2.DIST_L2, 5)
    ici = np.where(capuche, dehors <= 16, r.loin(capuche) <= 11) & (r.loin(a[..., 3] < 128) > 11)  # rien près du bord du personnage : il en ressortirait
    y, x = np.mgrid[:a.shape[0], :a.shape[1]]
    ici &= np.any([(x >= x0) & (x < x1) & (y >= y0) & (y < y1) for x0, y0, x1, y1 in boites], 0)
    noir = capuche | (r.loin(capuche) < 2.5)
    r.ecrit(np.dstack([np.where(noir[..., None], 6., a[..., :3]), ici * 255.]), D / f"entiere_{v}_buste.png", True)


def une(v):
    a = {k: lit(k) for k in ("se", "sw", "ne", "nw")}
    if v == "se":
        r.ecrit(cape_se(a["se"]), D / "entiere_se_cape.png", True)
        peinte = retouche_se(a["se"].copy())
        sous_la_capuche(peinte, (290, 150), [(225, 160, 345, 270)], v)
    elif v == "sw":
        peinte = retouche_sw(a["sw"], a["ne"], a["nw"])
    else:
        peinte, dos = dos_ne(a["ne"]) if v == "ne" else dos_nw(a["nw"], a["ne"])
        r.ecrit(dos, D / f"entiere_{v}_bouclier.png", True)
        sous_la_capuche(peinte, (330, 150), [(150, 200, 460, 260)], v)
    r.ecrit(peinte, D / f"peinture_{v}.png")


if __name__ == "__main__":  # python retouches.py [vues]
    from multiprocessing import Pool
    with Pool(4) as p:
        p.map(une, sys.argv[1:] or ["se", "sw", "ne", "nw"])
