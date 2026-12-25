"""Retouches de Claude Code sur les peintures de Codex. Lit references/peinture_VUE_codex.png (écrites par prepare.py), écrit peinture_VUE.png
et entiere_VUE_PIECE.png. Faites le 24 décembre 2026 sans Codex (quota épuisé), à relire par lui.
- Teintes des trois petites vues ramenées à celles du sud-est, matière par matière.
- Bord de l'épaulière sous la tête et le col (sud-est), plastron et manche sous l'épaulière proche (vues de dos) : petite partie cachée peinte ici.
- Bouclier des vues de dos : peint en entier, la partie cachée par le corps est dessinée ici (entiere_VUE_bouclier.png)."""
import sys
from pathlib import Path

import cv2
import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[4] / "prototype" / "tools" / "animation_3d"))
import commun as c  # noqa: E402
import retouche as r  # noqa: E402

D = Path(__file__).resolve().parents[1]
S = 45  # seuil entre couleur et trait : l'armure sombre est à 80, ses ombres à 55


def matieres(a):
    """Rouge, peau, cuir, puis métal : un masque par matière."""
    R, V, B = np.moveaxis(a[..., :3], -1, 0)
    clair = (a[..., :3].max(-1) > S) & (a[..., 3] > 200)
    rouge = clair & (R > 1.9 * V)
    peau = clair & (V > 1.4 * B) & (V > .85 * R) & (R < 215)
    cuir = clair & ~rouge & ~peau & (R > 1.25 * B) & (V < .85 * R) & (R < 160)
    metal = clair & (np.abs(R - B) < 24) & ~cuir
    fort = a[..., :3].max(-1) > 112  # plaques sombres et rebords clairs : deux gris, accordés à part
    return {"rouge": rouge, "peau": peau, "cuir": cuir, "sombre": metal & ~fort, "clair": metal & fort}


METAL = {"sombre": .92, "clair": .90}  # sans cela, épaulières et brassards ressortent plus clairs qu'au sud-est


def accorde(a, modele):
    """Chaque matière à la teinte médiane du sud-est ; gain en fondu, pour ne pas créer de bord."""
    num, den = np.zeros(a.shape[:2] + (3,), np.float32), np.zeros(a.shape[:2], np.float32)
    ici, la = matieres(a), matieres(modele)
    for n in ici:
        g = METAL.get(n, 1) * np.median(modele[la[n]][:, :3], 0) / np.median(a[ici[n]][:, :3], 0)
        p = cv2.GaussianBlur(ici[n].astype(np.float32), (0, 0), 2.)
        num += p[..., None] * g
        den += p
    gain = np.where(den[..., None] > .02, num / np.maximum(den, .02)[..., None], 1)
    b = a.copy()
    b[..., :3] = np.clip(a[..., :3] * gain, 0, 255)
    return b


BOIS = (46, 38, 37)


def bouclier(a, v, haut, bas, droite):
    """Bouclier vu de l'intérieur, entier. haut, bas : coins gauches du bois ; droite : (x, y du haut, y du bas) de son bord caché."""
    clair = (a[..., :3].max(-1) > S) & (a[..., 3] > 200)
    _, lab = cv2.connectedComponents(clair.astype(np.uint8), connectivity=4)
    cadre = np.isin(lab, [lab[y, x] for x, y in POINTS[v]])
    autres = cv2.morphologyEx((clair & ~cadre).astype(np.uint8), cv2.MORPH_OPEN, np.ones((4, 4), np.uint8)) > 0
    autres &= (a[..., :3].max(-1) > 62)  # le bois, presque noir, n'est pas une autre pièce
    vu = (a[..., 3] > 200) & (r.loin(autres) > 8.5) & (r.loin(cadre) < 60)
    (x0, y0), (x1, y1), (x2, y2, y3) = haut, bas, droite
    vu &= np.mgrid[:a.shape[0], :a.shape[1]][1] < x2
    vu &= (r.loin(cadre) < 9) | (cv2.GaussianBlur(a[..., :3].max(-1), (0, 0), 1.5) > 36)  # sans l'ombre du bras posée sur le bois
    vu = cv2.morphologyEx(vu.astype(np.uint8), cv2.MORPH_OPEN, np.ones((5, 5), np.uint8))
    _, lab = cv2.connectedComponents(vu, connectivity=4)
    vu = lab == lab[POINTS[v][0][1], POINTS[v][0][0]]
    m = r.Morceau(a.shape)
    tour = [(x0 - 8, y0 - 6), (x2 + 12, y2 - 14), (x2 + 12, y3 + 12), (x1 - 8, y1 + 11)]
    m.trait(tour + tour[:1], 14)
    m.plein(tour, (118, 109, 110), (134, 126, 127))
    bois = [(x0, y0), (x2, y2), (x2, y3), (x1, y1)]
    m.plein(bois, BOIS)
    for t in (.3, .62):  # joints des planches
        x = x0 + t * (x2 - x0)
        m.trait([(x, y0 + t * (y2 - y0)), (x, y1 + t * (y3 - y1))], 2, (26, 21, 21))
    m.trait(bois + bois[:1], 5)
    e = m.image()
    f = np.clip(cv2.distanceTransform(vu.astype(np.uint8), cv2.DIST_L2, 5) / 3, 0, 1)
    f = np.where(e[..., 3] > 250, f, vu)  # raccord en fondu avec la partie peinte
    return r.pose(e, np.dstack([a[..., :3], f * 255]))


def dessous(a, v, piece, voisines, portee, ombre, marge=11):
    """Partie de « piece » cachée par ses voisines, qui se découvre quand elles bougent. ombre 0 : le trait peint, puis du noir ;
    sinon, la matière de la pièce continue, assombrie. Rien près du bord du personnage : il en ressortirait un ergot."""
    num, _ = c.carte_vers_pieces(c.lire(D / f"pieces_{v}.png"))
    a_moi = num == c.NOMS.index(piece) + 1
    la = np.isin(num, [c.NOMS.index(q) + 1 for q in voisines])
    clair = a[..., :3].max(-1) > S
    dedans = cv2.distanceTransform(a_moi.astype(np.uint8), cv2.DIST_L2, 5)
    ici = ((la & (r.loin(a_moi) <= portee)) | (a_moi & (dedans <= 14) & (r.loin(la) <= 14))) & (r.loin(a[..., 3] < 128) > marge)
    if ombre:
        net = a_moi & clair & (r.loin(a_moi & ~clair) > 3)
        fond = cv2.GaussianBlur(c.prolonge(a[..., :3].astype(np.float32), net), (0, 0), 4) * ombre
    else:
        fond = np.full(a.shape[:2] + (3,), 6, np.float32)
    r.ecrit(np.dstack([np.where(a_moi[..., None], a[..., :3], fond), ici * 255.]), D / f"entiere_{v}_{piece}.png", True)


POINTS = {"ne": [(172, 276), (179, 241), (179, 501)], "nw": [(168, 280), (167, 238), (168, 507)]}


if __name__ == "__main__":
    se = r.lit(D / "references" / "peinture_se_codex.png")
    for v in sys.argv[1:] or ("se", "sw", "ne", "nw"):
        a = se if v == "se" else accorde(r.lit(D / "references" / f"peinture_{v}_codex.png"), se)
        r.ecrit(a, D / f"peinture_{v}.png")
        if v == "se":
            dessous(a, v, "bras.R", ("buste", "tete"), 24, 0, 3)  # « coupe » de unite.json arrête l'épaulière au ras de son trait, en haut
        if v == "ne":
            dessous(a, v, "buste", ("bras.R",), 34, .12)
            r.ecrit(bouclier(a, v, (207, 217), (207, 527), (300, 184, 497)), D / "entiere_ne_bouclier.png", True)
        if v == "nw":
            dessous(a, v, "buste", ("bras.L",), 34, .12)
            r.ecrit(bouclier(a, v, (197, 212), (197, 538), (290, 178, 508)), D / "entiere_nw_bouclier.png", True)
        print(v, {n: [int(x) for x in np.median(a[m][:, :3], 0)] for n, m in matieres(a).items()})
