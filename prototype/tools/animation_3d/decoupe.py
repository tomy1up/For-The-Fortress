"""Découpe la peinture en pièces, d'après la carte des pièces. python decoupe.py UNITE VUE
Chaque pièce perd le contour noir (retracé ensuite à épaisseur constante) et se prolonge sous ses voisines, pour ne pas laisser de trou
quand elle bouge. Avec trait.peint, elle garde au contraire le trait de la peinture : les pointes restent pointues. Le buste et la jupe reçoivent aussi le relief et les poids du modèle, pour suivre la torsion du tronc.
Produit VUE/pieces/*.png et VUE/pieces.npz dans le dossier de travail."""
import sys

import numpy as np

import commun as c

unite, vue = sys.argv[1:3]
cv = c.cv()
cfg = c.charge(unite, vue)
vu = cfg["vues"][vue]
trav = c.dossier(unite)
sortie = c.dossier(unite, vue, "pieces")
Z = np.load(trav / f"pose_{vue}.npz")
os_ = list(Z["os"])
src = c.peinture(unite, vue)
rgb = src[..., :3]
al = src[..., 3] > 127
H, L = al.shape
clair = c.clarte(rgb, cfg)
carte, manche = c.pieces(unite, vue)
carte = np.where(al, c.prolonge(carte, carte > 0), 0)  # chaque pixel peint appartient à la pièce la plus proche
presentes = [p for p in c.NOMS if (carte == c.NOMS.index(p) + 1).sum() > 100]


def cale():
    """Échelle et place de la peinture dans le rendu : celles qui superposent le mieux sa silhouette à celle du modèle.
    Sans les armes, absentes du modèle, et au-dessus des hanches : les jambes sont refaites en volume."""
    armes = [c.NOMS.index(p) + 1 for p in ("arme", "bouclier")]
    dessin = (al & ~np.isin(carte, armes)).astype(np.float32)
    modele = (c.lire(trav / f"modele_{vue}.png")[..., 3] > 127).astype(np.float32)
    bas = int(np.mean([Z["os2d"][os_.index("cuisse." + s)][0][1] for s in "LR"]))
    y, x = np.nonzero(modele)
    yd, xd = np.nonzero(dessin)
    r = 4  # recherche sur des images réduites
    petit = cv.resize(modele, None, fx=1 / r, fy=1 / r, interpolation=cv.INTER_AREA)

    def score(p):
        e, tx, ty = p
        d = cv.warpAffine(dessin, np.float32([[e / r, 0, tx / r], [0, e / r, ty / r]]), petit.shape[::-1], flags=cv.INTER_AREA)
        return np.minimum(d, petit)[:bas // r].sum() / np.maximum(d, petit)[:bas // r].sum()

    e = np.ptp(y) / np.ptp(yd)
    p = np.array([e, x.mean() - e * xd.mean(), y.max() - e * yd.max()])
    pas = np.array([.06, 24, 24])
    m = score(p)
    while pas[1] > .4:
        mieux = False
        for i in range(3):
            for s in (-1, 1):
                q = p.copy()
                q[i] += s * pas[i]
                if i == 0:  # l'échelle change autour du centre du corps
                    q[1] -= s * pas[0] * xd.mean()
                    q[2] -= s * pas[0] * yd.mean()
                n = score(q)
                if n > m:
                    p, m, mieux = q, n, True
        if not mieux:
            pas /= 2
    return p[0], p[1:], m


auto = cale()
if "place" in vu:
    ech, tr = vu["place"]["ech"], np.array(vu["place"]["tr"])
else:
    ech, tr = auto[0], auto[1]
print(f"{vue} calage : échelle {ech:.4f}, place {np.round(tr, 1).tolist()} ; automatique {auto[0]:.4f} {np.round(auto[1], 1).tolist()}, surface commune avec le modèle {auto[2]:.2f}")

encre = al & (clair < 62)
bord = c.profondeur(al)
TRAIT = vu["contour_peinture"]
dedans = c.flou(bord > TRAIT, 1.2) > .5  # intérieur du contour extérieur
votes = np.stack([c.flou(carte == k + 1, 3.) for k in range(len(c.NOMS))], -1)
carte = np.where(al, votes.argmax(-1) + 1, 0)  # frontières lissées
zone = {}
for p in presentes:
    m = cv.morphologyEx((carte == c.NOMS.index(p) + 1).astype(np.uint8), cv.MORPH_OPEN, c.disque(3))
    n, l, st, _ = cv.connectedComponentsWithStats(m)
    zone[p] = np.isin(l, [i for i in range(1, n) if st[i, 4] > 120]) & dedans
couches = [p for p in vu["couches"] if p in presentes]
DERRIERE = c.derriere(vu)
fond_, devant_ = [p for p in couches if p in DERRIERE], [p for p in couches if p not in DERRIERE]  # de part et d'autre des jambes
PEINT = cfg["trait"].get("peint")
JONCTION = cfg["trait"].get("jonction")
SUITE = cfg["trait"].get("suite")
if PEINT:  # chaque trait va à la pièce qui passe devant ; le contour extérieur, à toutes celles qu'il borde
    noir = al & (clair < 70)
    boucl = c.entiere(unite, vue, "bouclier") if JONCTION and "bouclier" in presentes else None
    if boucl is not None:  # bois presque noir : ce qui se voit du bouclier peint en entier est à lui, pas au trait du bras posé devant
        a_lui = al & (boucl[..., 3] > 127) & (clair > 40) & (np.abs(rgb.astype(int) - boucl[..., :3]).max(-1) < 7)
        a_lui = c.morpho(a_lui, "open", 3)
        n, l, st, _ = cv.connectedComponentsWithStats(a_lui.astype(np.uint8))
        sien = c.pieces(unite, vue)[0] == c.NOMS.index("bouclier") + 1  # sans les éclats de même teinte sur le bras
        a_lui = np.isin(l, [i for i in range(1, n) if st[i, 4] > 60 and (sien & (l == i)).sum() > .3 * st[i, 4]])
        noir &= ~a_lui
        carte = np.where(a_lui, c.NOMS.index("bouclier") + 1, carte)
    loin = {p: c.distance((carte == c.NOMS.index(p) + 1) & ~noir) for p in presentes}
    jambe = [p for p in presentes if p.split(".")[0] in c.JAMBES]
    brut, qui = c.pieces(unite, vue)[0], np.full((H, L), -1)
    brut = np.where(al, c.prolonge(brut, brut > 0), 0)
    if boucl is not None:
        brut = np.where(a_lui, c.NOMS.index("bouclier") + 1, brut)
    for i, p in enumerate(presentes):
        qui[brut == c.NOMS.index(p) + 1] = i
    for p in fond_ + jambe + devant_:  # du fond vers l'avant
        qui[noir & (loin[p] <= (cfg["trait"]["interieur"] + .5 if SUITE else PEINT + 1))] = presentes.index(p)
    ourlet = np.minimum.reduce([loin[p] for p in devant_])
    haut = np.stack([loin[p] for p in devant_]).argmin(0)
    pointe = noir & np.isin(qui, [presentes.index(p) for p in jambe]) & (ourlet <= 1.35 * PEINT) & (bord > PEINT + 2)  # pointe de tissu posée sur une jambe
    qui = np.where(pointe, np.array([presentes.index(p) for p in devant_])[haut], qui)
    tissu = np.isin(qui, [presentes.index(p) for p in devant_])  # bouts de traits des jambes accrochés à l'ourlet : retirés
    qui[tissu & noir & (ourlet > 2) & (bord > 1) & ~c.morpho(tissu | ~al, "open", 9)] = presentes.index(jambe[0]) if jambe else -1
    for i, p in enumerate(presentes):
        m = al & ((qui == i) | (noir & (bord <= PEINT + 1) & (loin[p] <= PEINT + 1)))
        if JONCTION and p != "jupe":  # noir d'un angle rentrant, loin de la matière de la pièce : il partirait en ergot avec elle
            m &= ~(noir & (loin[p] > PEINT + 2) & (bord <= 2 * PEINT))
        if p in DERRIERE:  # bout du contour d'une voisine : la cape bouge derrière elle et l'emporterait
            m &= ~(noir & (ourlet < loin[p]))
        n, l, st, _ = cv.connectedComponentsWithStats(m.astype(np.uint8))
        zone[p] = np.isin(l, [k for k in range(1, n) if st[k, 4] > 40])
manquent = [p for p in presentes if p not in couches and p.split(".")[0] not in c.JAMBES]
if manquent:
    sys.exit(f"pièces sans rang dans « couches » : {manquent}")

# membres : prolongés en gélule le long de l'os, depuis leur centre ; [os, position le long de l'os, rayon relatif]
GELULES = {"bras": [["bras", 0, .95], ["bras", 1, .78]], "avant": [["avantbras", 0, .9], ["avantbras", 1, .85]], "main": [["main", 0, .72]]}
PORTEE = {"buste": 40, "jupe": 40, "cape": 40, "membre": 26}  # au-delà, la partie cachée ressortirait de l'autre côté de la voisine
RIGIDE = {"buste": ("hanches", "colonne", "poitrine"), "jupe": ("hanches", "colonne", "cuisse.L", "cuisse.R"), "cape": ("hanches", "colonne")}
OS2 = {o: (Z["os2d"][i] - tr) / ech for i, o in enumerate(os_)}


def coupe(p):
    """Partie d'une pièce à retirer (vues.VUE.coupe, en px de la peinture) : tissu peint derrière une jambe, qui passerait devant elle."""
    im = np.zeros((H, L), np.uint8)
    for q in c.charge(unite)["vues"][vue].get("coupe", {}).get(p, []):  # propre à la vue : ni héritée, ni partagée
        cv.fillPoly(im, [np.array(q, np.int32)], 1)
    return (im[:, ::-1] if vue in c.BASE else im) > 0


def gelule(p, m):
    t, cote = p.split(".")
    d = c.profondeur(m)
    r = np.percentile(d[m], 99.5)
    y, x = np.nonzero(d > .75 * d.max())
    im = np.zeros(m.shape, np.uint8)
    for o, k, taille in GELULES[t]:
        a, b = OS2[f"{o}.{cote}"]
        fin = tuple(np.round(a * (1 - k) + b * k).astype(int).tolist())
        e = max(int(r * taille), 4)
        cv.line(im, (round(float(x.mean())), round(float(y.mean()))), fin, 1, 2 * e)
        cv.circle(im, fin, e, 1, -1)
    return im > 0


def enveloppe(m):
    return cv.fillConvexPoly(np.zeros(m.shape, np.uint8), cv.convexHull(np.argwhere(m)[:, ::-1].astype(np.int32)), 1) > 0


ENTIERES = c.charge(unite)["vues"][vue].get("entieres", [])  # membres à prendre tels quels dans « entiere_VUE_PIECE.png » : ni contour ni moignon d'une voisine
out = {}
membres = np.any([zone[p] for p in zone if p.split(".")[0] in ("bras", "avant", "main")] or [np.zeros_like(al)], 0)
for p in couches:
    t = p.split(".")[0]
    z = zone[p]
    if PEINT:
        d = c.distance(z)
        devant = np.any([zone[q] for q in couches[couches.index(p) + 1:] + (jambe if p in fond_ else [])] or [np.zeros_like(al)], 0) & ~z
        if t in ("arme", "bouclier"):
            plus = enveloppe(manche & al) & devant if p == "arme" and manche.any() else np.zeros_like(al)
        elif t in GELULES:
            plus = gelule(p, z) & devant & (d <= PORTEE["membre"])
        elif t == "tete":
            plus = devant & (d <= 14)
        else:
            plus = enveloppe(z) & devant & (d <= PORTEE[t])
            if t == "buste":
                plus |= devant & (d <= (14 if JONCTION else 26)) & zone.get("tete", np.zeros_like(al))
                plus &= ~((d > (40 if JONCTION else 12)) & membres)
        if t not in ("arme", "bouclier"):
            if t in GELULES:  # bord caché lisse : il ressort quand le membre s'écarte de sa voisine
                plus |= devant & (d <= 14) & enveloppe(z)
                if t == "avant":  # le brassard passe derrière le poing et le manche
                    plus |= enveloppe(z) & np.any([zone[q] for q in zone if q.split(".")[0] in ("main", "arme")], 0) & devant
                plus = c.morpho(z | plus, "close", 25) & devant
            plus = c.morpho(z | plus, "open", 15) & devant
        cache = plus | (devant & (d <= 8))  # toujours un peu sous la voisine : aucun jour entre deux pièces
        if t == "arme":
            cache |= devant & (d <= 14) & (bord > 1.8 * PEINT)
        if JONCTION:  # rien sous le contour extérieur d'une voisine : la partie cachée en ressortirait en ergot ; un membre, seulement sous la tête
            cache &= (bord > PEINT + 1) | (t in GELULES and ~zone.get("tete", np.zeros_like(al)))
        m = z | cache
        autres = np.any([zone[q] & ~noir for q in zone if q != p] or [np.zeros_like(al)], 0)
        m &= ~(noir & c.dilate(autres, 41) & ~c.morpho(m, "open", 15))  # coins du contour d'une voisine
        n, l, st, _ = cv.connectedComponentsWithStats((~m).astype(np.uint8))
        m |= np.isin(l, [i for i in range(1, n) if st[i, 4] < 150])
        if JONCTION:  # filet de trait plus fin que le contour, seul au bord de la pièce
            m &= ~noir | c.morpho(m, "open", 7)
        # le trait d'une voisine placée devant part avec elle : dessous, la teinte de la pièce continue
        a_elle = devant & noir
        reste = z & c.dilate(a_elle, 9) & (~noir | (bord > PEINT + 1))  # bord du trait resté de ce côté
        if JONCTION:  # noir assez large pour être le trait de cette pièce, à côté de celui de la voisine : gardé
            garde = c.dilate(c.morpho(z & noir, "open", JONCTION), 5)
            reste &= ~garde
        sain = z & ~noir & ~reste
        sain = sain if sain.sum() > 60 else z & ~noir
        plein = c.prolonge(rgb, sain & manche if p == "arme" and (sain & manche).any() else sain)
        if JONCTION and p == "arme":  # le bois du manche ne se prolonge que depuis le manche, pas depuis la tête de l'arme
            plein = np.where(c.prolonge(manche, sain)[..., None], plein, c.prolonge(rgb, sain))
        C = np.where((z & ~reste)[..., None], rgb, c.flou(plein, 1.5))
        if t == "tete":  # bas du casque ou du menton, à l'ombre du col
            propre = z & ~c.dilate(noir, 5)
            C = np.where((m & (~z | reste))[..., None], (.3 if JONCTION else .62) * c.flou(c.prolonge(rgb, propre), 9), C)
        if t not in ("tete", "arme", "bouclier"):  # partie cachée : teinte de la pièce, sans trait
            propre = z & ~c.dilate(noir, 5)
            propre = propre if propre.sum() > 80 else sain
            C = np.where((m & ~z)[..., None], c.flou(c.prolonge(rgb, propre), 2), C)  # épaulière, manche et peau continuent chacune sous la voisine
        if JONCTION:  # ce trait gardé continue sous la voisine : pas de filet de couleur entre les deux ; au-delà d'un membre, il n'y a que de l'ombre
            ombre = c.prolonge(garde & z, z) if t in GELULES else c.dilate(garde & (bord > PEINT + 3), 9)
            C = np.where((m & ~z & ombre)[..., None], np.minimum(C, 14), C)
        if SUITE:  # les traits de la pièce continuent jusque sous la voisine, au lieu de s'arrêter avant son contour
            lisere = 11 if t == "tete" and cfg["trait"].get("tete_nue") else 7  # peau claire : l'ombre mise au bas d'un casque y laissait un filet sombre
            bande = z & c.dilate(a_elle, lisere) & (bord > PEINT + 1)
            C = np.where(((bande | (m & ~z)) & (d <= SUITE))[..., None], c.flou(c.prolonge(rgb, z & ~bande), .8), C)
            C = np.where((~m)[..., None], c.prolonge(C.astype(np.float32), m), C)  # hors de la pièce, la teinte de son bord : pas de filet de couleur le long du trait
    elif t in ("tete", "arme", "bouclier"):  # pièces rigides, jamais recouvertes par ce qui les déplace
        m = z.copy()
        if p == "arme" and manche.any():  # le manche continue sous la main, sans mordre sur ce que la peinture montre à côté
            m |= enveloppe(manche & al) & np.any([zone[q] for q in zone if q.split(".")[0] in ("main", "avant")] or [m], 0)
        m = c.flou(m, 1.3) > .5
        a_moi = (carte == c.NOMS.index(p) + 1) if p != "arme" else manche | (carte == c.NOMS.index(p) + 1)
    else:
        d = c.distance(z)
        devant = np.any([zone[q] for q in couches[couches.index(p) + 1:]] or [np.zeros_like(al)], 0) & ~z
        if t in GELULES:
            plus = gelule(p, z) & devant & (d <= PORTEE["membre"])
        else:
            plus = enveloppe(z) & devant & (d <= PORTEE[t])
            if t == "buste":
                plus |= devant & (d <= 26) & zone.get("tete", np.zeros_like(al))
                plus &= ~((d > 12) & membres)
        m = z | c.morpho(z | plus, "open", 15)
        m = c.flou(c.morpho(m, "close", 7) & dedans, 1.3) > .5
        a_moi = carte == c.NOMS.index(p) + 1
    # couleurs : traits de frontière et liseré extérieur retirés, reste du dessin intact
    if not PEINT:
        trait = z & (clair < 78) & ((c.profondeur(a_moi) <= 4.5) | (bord < TRAIT + 1.6))
        sur = z & ~c.dilate(trait, 3)
        if p == "arme" and manche.any():  # sous la main, la matière du manche
            plein = c.prolonge(rgb, sur)
            plein = np.where((m & ~z)[..., None], c.prolonge(rgb, sur & manche), plein)
        else:
            plein = c.prolonge(rgb, sur)
        C = np.where(sur[..., None], rgb, c.flou(plein, 1.5))
        if t not in ("tete", "arme", "bouclier"):  # partie cachée : teinte de la pièce, sans trait
            propre = z & ~c.dilate(encre, 5) & (bord > TRAIT + 3)
            propre = propre if propre.sum() > 80 else sur
            dos = c.flou(c.prolonge(rgb, propre), 4)
            if t in GELULES:
                dos = .55 * dos + .45 * np.median(rgb[propre], 0)
            C = np.where((m & ~z & (d > 3))[..., None], dos, C)
    peinte = c.entiere(unite, vue, p)
    if peinte is not None and (p in ENTIERES or JONCTION and t in ("arme", "bouclier")):  # objet rigide ou membre peint en entier : pris tel quel, y compris derrière une jambe
        m = peinte[..., 3] > 127
        C = c.prolonge(peinte[..., :3].astype(np.float32), m)
    elif peinte is not None and JONCTION:  # morceau caché peint à part : il s'ajoute sous les voisines, le reste ne change pas
        large = (peinte[..., 3] > 127) & devant & ~z
        if t == "cape":  # tout au fond : elle continue sous tout, sauf sous le contour extérieur d'un bras ou d'un objet, d'où elle ressortirait en ergot
            objets = np.any([zone[q] for q in zone if q.split(".")[0] in ("bouclier", "arme", "avant", "main")] or [np.zeros_like(al)], 0)
            large = (peinte[..., 3] > 127) & al & ~z & ((bord > PEINT + 1) | (c.distance(objets) > 2 * PEINT))
            if cfg["trait"].get("cape_seule"):  # sans le prolongement automatique, qui dépasse en lambeaux sous l'ourlet peint
                m = z
        m = m | large
        large |= (peinte[..., 3] > 127) & z & reste  # bord recoloré : la vraie matière plutôt que celle d'à côté
        if t == "cape":  # le long des voisines, la cape peinte à part : les restes de leur trait se découvriraient quand elle balance
            large |= (peinte[..., 3] > 127) & z & c.dilate(a_elle, 21) & (bord > PEINT + 3)
        C = np.where(large[..., None], peinte[..., :3].astype(np.float32), C)
        C = np.where((~m & c.dilate(large, 9))[..., None], 10., C)  # hors de la pièce, du noir : la teinte voisine bavait sur le trait
    elif peinte is not None:  # ce qui se voit vient de la peinture, ce qui est caché vient de la pièce entière
        large = peinte[..., 3] > 127
        m = c.flou(z | (large & (devant | z)), 1.3) > .5
        vu = z & ~reste if PEINT else z  # ni la partie cachée, ni le bord recoloré : la pièce peinte plutôt que la teinte d'à côté
        k = (vu * np.clip(c.flou(z & (c.profondeur(z) > 3), 1.5), 0, 1))[..., None]
        C = C * k + c.prolonge(peinte[..., :3].astype(np.float32), large) * (1 - k)
    m = m & ~coupe(p)
    c.ecrire(sortie / f"{p}.png", np.dstack([C, c.flou(m, .7 if PEINT else 1.6) * 255]))

    # maillage : une grille de 4 px pour les pièces qui se déforment, un simple rectangle pour les autres
    if t not in RIGIDE:
        x, y = np.array([0, L, L, 0]), np.array([0, 0, H, H])
        out[p + "|q"] = np.array([[3, 2, 1, 0]])
    else:
        pas = 4
        gx, gy = np.arange(0, L + pas, pas), np.arange(0, H + pas, pas)
        g = c.dilate(m, 5)
        jy, jx = np.nonzero([[g[b:b + pas + 1, a:a + pas + 1].any() for a in gx[:-1]] for b in gy[:-1]])
        num = -np.ones((len(gy), len(gx)), int)
        for a, b in ((0, 0), (0, 1), (1, 0), (1, 1)):
            num[jy + a, jx + b] = 0
        vy, vx = np.nonzero(num == 0)
        num[vy, vx] = np.arange(len(vy))
        x, y = gx[vx], gy[vy]
        out[p + "|q"] = np.stack([num[jy + 1, jx], num[jy + 1, jx + 1], num[jy, jx + 1], num[jy, jx]], -1)
        # relief et poids : ceux des points du modèle qui tombent sous la pièce
        ro = [os_.index(o) for o in RIGIDE[t]]
        w0 = Z["poids"][:, ro]
        E = (Z["ecran"][:, :2] - tr) / ech
        B = 6
        hb, lb = H // B + 2, L // B + 2
        bx, by = (E[:, 0] / B).astype(int), (E[:, 1] / B).astype(int)
        ici = (w0.sum(1) > .5) & (bx >= 0) & (by >= 0) & (bx < lb) & (by < hb)
        ici[ici] = c.dilate(m if t == "cape" else z, 9)[(by[ici] * B).clip(0, H - 1), (bx[ici] * B).clip(0, L - 1)]
        if ici.sum() < 50:
            sys.exit(f"{vue} : aucun relief sous « {p} » ; le modèle n'est pas dans l'attitude de la peinture (voir pose_{vue}.png)")
        w0 = w0.copy()
        if t == "jupe":  # le tissu suit d'abord le bassin
            for j, o in enumerate(RIGIDE[t]):
                if o.startswith("cuisse"):
                    w0[:, RIGIDE[t].index("hanches")] += .75 * w0[:, j]
                    w0[:, j] *= .25
        av, ar = np.full((hb, lb), 1e9, np.float32), np.full((hb, lb), -1e9, np.float32)
        np.minimum.at(av, (by[ici], bx[ici]), Z["ecran"][ici, 2])
        np.maximum.at(ar, (by[ici], bx[ici]), Z["ecran"][ici, 2])
        w = np.zeros((hb, lb, len(ro)), np.float32)
        np.add.at(w, (by[ici], bx[ici]), w0[ici])
        w /= np.maximum(w.sum(-1, keepdims=True), 1e-6)
        ok = av < 1e8
        av, ar = c.flou(c.prolonge(av, ok), 1.6), c.flou(c.prolonge(ar, ok), 1.6)
        w = np.stack([c.flou(a, 1.6) for a in np.moveaxis(c.prolonge(w, ok), -1, 0)], -1)
        grand = lambda a: cv.warpAffine(a, np.float32([[B, 0, B / 2], [0, B, B / 2]]), (L, H), flags=cv.INTER_LINEAR, borderMode=cv.BORDER_REPLICATE)
        r = np.clip(c.profondeur(m) / 16., 0, 1)
        f = grand((av + ar) / 2) - np.maximum(grand((ar - av) / 2), .15) * np.sqrt(1 - (1 - r) ** 2)
        if cfg["armure"]:  # plaques rigides : relief et poids très doux, sans arrondi au bord ; sinon les liserés ondulent quand le buste tourne
            f, w = grand(c.flou(av, 8)), np.stack([c.flou(a, 8) for a in np.moveaxis(w, -1, 0)], -1)
        ex = lambda a: a[y.clip(0, H - 1), x.clip(0, L - 1)]
        wv = np.stack([ex(grand(w[..., j])) for j in range(len(ro))], -1)
        out.update({p + "|f": ex(f), p + "|w": wv / wv.sum(-1, keepdims=True), p + "|k": np.array(RIGIDE[t])})
    out.update({p + "|xy": np.stack([x, y], -1) * ech + tr, p + "|u": np.stack([x / L, 1 - y / H], -1)})
np.savez(trav / vue / "pieces.npz", couches=couches, os=os_, os2d=Z["os2d"], mats=Z["mats"], prise=Z["prise"], ech=ech, tr=tr, **out)

# palette des jambes : couleurs exactes des cuisses et des bottes, du sombre au clair
pal = {}
for t in c.JAMBES:
    m = np.isin(carte, [c.NOMS.index(f"{t}.{s}") + 1 for s in "LR"])
    m &= cv.erode(((clair > 45) & al & m).astype(np.uint8), np.ones((5, 5))) > 0
    if not m.any():
        sys.exit(f"{vue} : aucune couleur pour « {t} » dans la carte des pièces")
    q = rgb[m].astype(np.float32)
    teinte = q / q.sum(1, keepdims=True)
    q = q[np.abs(teinte - np.median(teinte, 0)).sum(1) < .10]  # débordements de la carte sur la matière voisine
    q = q[np.argsort(q @ [.3, .59, .11])]
    n = len(q)
    pal[t] = np.array([np.median(q[max(0, int(n * k) - n // 40):int(n * k) + n // 40 + 1], 0) for k in np.linspace(.03, .985, 14)], np.float32)
teintes = vu.get("teintes")  # botte de plusieurs matières : teintes relevées dans les zones numérotées de cellules.py
if teintes:
    zones = np.load(trav / f"zones_{vue}.npy")
    zones = zones[:, ::-1] if vue in c.BASE else zones
    for t, numeros in teintes.items():
        if isinstance(numeros[0], list):  # teintes données, du sombre au clair : matière trop sombre pour avoir sa zone (semelle)
            pal[t] = np.stack([np.interp(np.linspace(0, 1, 14), np.linspace(0, 1, len(numeros)), k) for k in np.transpose(numeros)], -1).astype(np.float32)
            continue
        q = rgb[cv.erode(np.isin(zones, numeros).astype(np.uint8), np.ones((3, 3))) > 0].astype(np.float32)
        q = q[np.argsort(q @ [.3, .59, .11])]
        n = len(q)
        pal[t] = np.array([np.median(q[max(0, int(n * k) - n // 40):int(n * k) + n // 40 + 1], 0) for k in np.linspace(.03, .985, 14)], np.float32)
np.savez(trav / vue / "palette.npz", **pal)

# contrôle : squelette de la pose fixe posé sur la peinture
im = rgb.copy()
im[~al] = c.FOND
im = cv.resize(im, None, fx=2, fy=2, interpolation=cv.INTER_CUBIC)
for o, s in OS2.items():
    a, b = [tuple(np.round(q * 2).astype(int).tolist()) for q in s]
    cv.line(im, a, b, (255, 0, 255), 4, cv.LINE_AA)
    cv.circle(im, a, 8, (255, 255, 255), -1, cv.LINE_AA)
mo = c.lire(trav / f"modele_{vue}.png")[..., 3] > 127
mo = cv.warpAffine(mo.astype(np.uint8), np.float32([[2 / ech, 0, -2 * tr[0] / ech], [0, 2 / ech, -2 * tr[1] / ech]]), (2 * L, 2 * H))
cv.drawContours(im, cv.findContours(mo, cv.RETR_EXTERNAL, cv.CHAIN_APPROX_NONE)[0], -1, (255, 255, 0), 2)
c.ecrire(trav / f"pose_{vue}.png", im)
