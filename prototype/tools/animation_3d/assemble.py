"""Assemble haut du corps et jambes, puis retrace les traits entre pièces et le contour à épaisseur constante.
python assemble.py UNITE SORTIE [fixe]  -> image_XX.png (1024 px)"""
import re
import sys
from functools import lru_cache
from multiprocessing import Pool

import numpy as np

import commun as c
import jambes

ENCRE = np.array([8, 6, 5], np.float32)


def decale(a, y, x):
    return np.roll(np.roll(a, y, 0), x, 1)


def absorbe(d, k, l, j):  # petit morceau isolé : rendu à la pièce qui l'entoure
    z = l == j
    v = d[c.dilate(z, 5) & ~z]
    v = v[v > 0]
    if len(v):
        d[z] = np.bincount(v).argmax()


def morceaux(d, mini, garde=()):
    cv = c.cv()
    for k in np.unique(d[d > 0]):
        if k in garde:
            continue
        n, l, st, _ = cv.connectedComponentsWithStats((d == k).astype(np.uint8), connectivity=4)
        for j in range(1, n):
            if st[j, 4] < mini:
                absorbe(d, k, l, j)


def trait_peint(im, d, couches, trait, jambes):
    """Pièces qui portent déjà leur trait : le noir n'est ajouté qu'aux bords qui n'en ont pas, vers l'intérieur. Jambes contournées, derrière."""
    net = np.any([c.morpho(d == q, "open", 3) for q in np.unique(d[d > 0])], 0)  # numéros mélangés sur les bords : ni l'une ni l'autre pièce
    d = np.where(d > 0, c.prolonge(np.where(net, d, 0), net), 0)
    n, l, st, _ = c.cv().connectedComponentsWithStats((d == 0).astype(np.uint8))  # trou d'aiguille du rendu : sans cela, il serait contourné comme un bord
    trou = np.isin(l, [i for i in range(1, n) if st[i, 4] < 150])
    if trou.any():
        plein = (d > 0) & (im[..., 3] > 250)
        d = np.where(trou, c.prolonge(np.where(plein, d, 0), plein), d)
        im = np.where(c.dilate(trou, 3)[..., None] & ~plein[..., None], c.prolonge(im, plein), im)
    rang = np.zeros(d.shape, int)
    for i, p in enumerate(couches):
        rang[d == c.NOMS.index(p) + 1] = i + 1
    n, l, st, _ = c.cv().connectedComponentsWithStats((rang > 0).astype(np.uint8))  # éclats détachés du corps
    rang[np.isin(l, [i for i in range(1, n) if st[i, 4] < 150])] = 0
    haut = rang > 0
    im = np.dstack([im[..., :3], im[..., 3] * c.dilate(haut, 5)])
    n, l, st, _ = c.cv().connectedComponentsWithStats((im[..., 3] < 128).astype(np.uint8))  # trous d'aiguille entre deux pièces
    trou = np.isin(l, [i for i in range(1, n) if st[i, 4] < 150])
    im[trou] = [*ENCRE, 255]
    k = np.where(haut, np.clip(trait["peint"] - 2 + .5 - c.profondeur(haut), 0, 1), 0)
    for i in range(2, len(couches) + 1):
        ici = rang == i
        if ici.any():
            k = np.where(ici, np.maximum(k, np.clip(trait["interieur"] / 2 + .5 - c.distance(haut & (rang < i)), 0, 1)), k)
    a = im[..., 3:] / 255
    couleur = im[..., :3] if trait.get("suite") else im[..., :3] / np.maximum(a, 1e-3)  # le rendu n'est pas prémultiplié : la division éclaircit le bord des pièces ; gardée pour les unités déjà adoptées
    rgb = couleur * (1 - k[..., None]) + ENCRE * k[..., None]
    if jambes is None:
        return np.dstack([np.where(a > 0, rgb, ENCRE), a * 255])
    b = jambes[..., 3:] / 255
    o = a + b * (1 - a)
    return np.dstack([np.where(o > 0, (rgb * a + jambes[..., :3] * b * (1 - a)) / np.maximum(o, 1e-3), ENCRE), o * 255])


@lru_cache(None)
def marche(unite, vue):
    return jambes.Marche(c.charge(unite), unite, vue)


def genou(unite, vue, pose, ji, part, coin):
    """Jambe à garder même au-dessus de la jupe : la botte, et la cuisse au-delà de « part » de sa longueur, arrondie comme un genou. « coin » : début (x, y) de la fenêtre calculée dans l'image entière."""
    M, garde = marche(unite, vue), (ji > 0) & ~np.isin(ji, (1, 5))
    YY, XX = np.mgrid[:ji.shape[0], :ji.shape[1]]
    for cote, k in (("R", 1), ("L", 5)):
        j = M.jambe(cote, pose)
        H, K = M.ecran(j["H"]) - coin, M.ecran(j["K"]) - coin
        O, l = H + part * (K - H), max(np.hypot(*(K - H)), 1.)
        loin = ((XX - O[0]) * (K - H)[0] + (YY - O[1]) * (K - H)[1]) / l
        rayon = (.80 - .18 * part) * M.q["epais"] * jambes.PX
        garde |= (ji == k) & ((loin >= 0) | (np.hypot(XX - O[0], YY - O[1]) <= rayon))
    return garde


def cachees(unite, cfg, vue, pose, ji, d, tissu, haut=None, coin=(0, 0)):
    """Partie des jambes à cacher parce que la jupe ne la couvre pas d'elle-même ; et genou levé gardé au-dessus d'elle.
    « haut » : haut de la cuisse d'un modèle entier ; une course lève le genou et la botte jusqu'à la jupe, lui seul est coupé."""
    cv, leve = c.cv(), None
    # la cuisse ne ressort jamais au-dessus du tissu, ni à côté de ses coins
    jy, jx = np.nonzero(tissu)
    YY, XX = np.mgrid[:d.shape[0], :d.shape[1]]
    cache = (np.cumsum(tissu[::-1], 0)[::-1] > 0) & ~(np.cumsum(tissu, 0) > 0)
    dessus = cache.copy()
    for bx, sens in ((jx.max(), 1), (jx.min(), -1)):
        by = np.median(jy[np.abs(jx - bx) <= 3])
        angle = ((XX - bx) * sens > -3) & (YY < by + 1 + .8 * np.abs(XX - bx))
        cache |= angle if haut is None else angle & haut
    if haut is not None:  # pas d'encoche entre le coin du tissu et le genou levé
        cache &= ~(c.morpho(((ji > 0) & ~cache) | tissu, "close", 31) & haut & (YY > jy.min()))
        jupe = d == c.NOMS.index("jupe") + 1  # ni entre la cape et la tunique
        cache |= haut & (np.cumsum(jupe[::-1], 0)[::-1] > 0) & ~(np.cumsum(jupe, 0) > 0)
    reglage = marche(unite, c.base(vue)).q
    part = reglage.get("genou")
    if part is not None:  # sinon la ligne droite tranche le genou levé, de dos surtout
        garde = genou(unite, c.base(vue), pose, ji, part, coin)
        if reglage.get("sous_jupe"):  # la peau ne passe pas par-dessus la jupe, contre la ceinture : elle y surgirait d'une pose à l'autre
            garde &= ~(dessus & np.isin(ji, (1, 5)))
        fin = cfg["vues"][vue].get("genou_fin", reglage.get("genou_fin"))
        if fin:  # corne ou éclat plus mince que « genou_fin » entre la jupe et le vide : laissé caché
            vus = (ji > 0) & (d == 0) & (garde | ~cache)
            garde &= c.morpho(vus, "open", fin) | (d > 0) | ((part < 2) & ~np.isin(ji, (1, 5)))
        if fin and part < 2:  # éclat de cuisse isolé, entre la ceinture et le coude par exemple : caché
            vus = (ji > 0) & (d == 0) & (garde | ~cache)
            n, lot = cv.connectedComponents(vus.astype(np.uint8), connectivity=4)
            garde &= np.isin(lot, np.unique(lot[vus & (~np.isin(ji, (1, 5)) | ~cache)])) | (d > 0)
        leve, cache = cache & garde & (d == 0), cache & ~garde
    ilot = cfg["vues"][vue].get("ilot", reglage.get("ilot"))
    if ilot:  # morceau de jambe plus mince que « ilot », coupé du reste par la jupe et posé contre le vide : bosse sans suite, cachée
        vus = (ji > 0) & (d == 0) & (~cache | (leve if leve is not None else False))
        n, lot = cv.connectedComponents(vus.astype(np.uint8), connectivity=8)
        bord = c.dilate((d == 0) & ~vus, 5) > 0
        seul = vus & bord & ~np.isin(lot, np.unique(lot[c.morpho(vus, "open", ilot)]))
        seul = vus & np.isin(lot, np.unique(lot[seul]))
        cache = cache | seul
        leve = leve & ~seul if leve is not None else None
    filet = cfg["vues"][vue].get("filet", reglage.get("filet"))
    if filet:  # bande de la cuisse la plus éloignée, plus mince que « filet », qui remonte le long de la jupe, contre le vide : on ne voit qu'un trait de couleur, caché
        vus = (ji > 0) & (d == 0) & (~cache | (leve if leve is not None else False))
        peau = vus & (ji == 5)
        n, lot, st, _ = cv.connectedComponentsWithStats((peau & ~c.morpho(peau, "open", filet)).astype(np.uint8), connectivity=8)
        jupe, vide = c.dilate(tissu, 5) > 0, c.dilate((d == 0) & ~vus, 5) > 0
        bande = np.isin(lot, [i for i in np.unique(lot[jupe & (lot > 0)]) if st[i, cv.CC_STAT_HEIGHT] > 1.5 * filet and vide[lot == i].any()])
        cache = cache | bande
        leve = leve & ~bande if leve is not None else None
    return cache, leve


def comble(out, leve):
    """Creux étroit entre le genou levé et le haut du corps : l'encre le remplit peu à peu quand il se resserre, sinon il clignote."""
    plein, k = out[..., 3] > 127, np.zeros(leve.shape, np.float32)
    for r in range(3, 7):  # tout à fait plein sous 6 px de large, vide au-delà de 12
        k = np.maximum(k, c.morpho(plein, "close", 2 * r + 1) * (1 - (r - 3) / 4))
    k = (k * np.clip((30 - c.distance(leve)) / 12, 0, 1))[..., None]
    a = out[..., 3:] / 255
    o = a + k * (1 - a)
    return np.dstack([(out[..., :3] * a + ENCRE * k * (1 - a)) / np.maximum(o, 1e-3), o * 255])


def une(a):
    unite, dossier, f, fixe = a
    cv = c.cv()
    cfg = c.charge(unite, dossier.name)
    trait = cfg["trait"]
    num = f.stem[-2:]
    im = c.lire(f).astype(np.float32)
    ide = c.lire(dossier / f"id_{num}.png")
    J = None if fixe else dict(np.load(c.dossier(unite, dossier.parent.name, c.base(dossier.name)) / f"jambes_{num}.npz"))  # mêmes jambes dans les deux vues d'une paire
    # seule la fenêtre du personnage est calculée, avec une marge pour le trait, l'ombre et le recentrage
    y, x = np.nonzero((im[..., 3] > 0) | (ide[..., 3] > 0) | (False if fixe else J["id"] > 0))
    marge = 72 + abs(cfg["vues"][dossier.name].get("decale", 0))
    fen = np.s_[max(y.min() - marge, 0):y.max() + marge, max(x.min() - marge, 0):x.max() + marge]
    im, ide, J = im[fen], ide[fen], J and {k: v[fen] for k, v in J.items()}

    def ecrit(image):
        tout = np.zeros((c.RES, c.RES, 4), image.dtype)
        tout[..., :3] = ENCRE
        tout[fen] = image
        c.ecrire(dossier / f"image_{num}.png", tout)

    m = ide[..., 3] > 127
    d = np.where(m, np.round(ide[..., 0] / 15.).astype(int), 0)
    dx = cfg["vues"][dossier.name].get("decale", 0)
    if dx and not fixe:  # buste recentré au-dessus des jambes, dans le repère de travail
        im, d, m = decale(im, 0, dx), decale(d, 0, dx), decale(m, 0, dx)
    leve, fond, cape = None, None, np.isin(d, [c.NOMS.index(p) + 1 for p in c.derriere(cfg["vues"][dossier.name])])
    if cape.any() and not fixe:  # la cape passe derrière les jambes : retirée ici, remise à la fin sous l'ensemble
        fond = trait_peint(im.copy(), d.copy(), cfg["vues"][dossier.name]["couches"], trait, None)
        im[cape, 3], d[cape], m = 0, 0, m & ~cape
    if not fixe:  # jambes derrière tout le reste ; ombre portée de la jupe, ou du bas du buste s'il n'y a pas de jupe
        ji, jc = J["id"].astype(int), J["im"].astype(np.float32)
        tissu = d == c.NOMS.index("jupe") + 1
        if not tissu.any():
            tissu = d == c.NOMS.index("buste") + 1
        if cfg["vues"][dossier.name].get("cape_devant"):
            tissu |= d == c.NOMS.index("cape") + 1
        ombre = np.zeros(d.shape, np.float32)
        for dy in range(4, 30, 3):
            ombre = np.maximum(ombre, decale(tissu.astype(np.float32), dy, -int(dy * .25)))
        jc = jc * (1 - (np.where(np.isin(ji, (1, 5)), .20, .10) * c.flou(ombre, 4.))[..., None])
        cache, leve = cachees(unite, cfg, dossier.name, int(num), ji, d, tissu, J.get("haut"), (fen[1].start, fen[0].start))
        reglage = marche(unite, c.base(dossier.name)).q
        part = reglage.get("genou")
        ji[cache] = 0
        if trait.get("peint"):
            haut_im, haut_d, im, d, m = im.copy(), d.copy(), np.dstack([jc, 255. * (ji > 0)]), np.where(ji > 0, 20 + ji, 0), ji > 0
        z = (d == 0) & (ji > 0)
        im[z, :3], im[z, 3], d[z] = jc[z], 255, 20 + ji[z]
        m = m | z
    if trait.get("peint") and fixe:
        ecrit(trait_peint(im, d, cfg["vues"][dossier.name]["couches"], trait, None))
        return
    for p in ("bras.L", "bras.R", "avant.L", "avant.R", "main.L", "main.R", "buste"):  # éclats plus fins que le trait
        q = d == c.NOMS.index(p) + 1
        z = q & ~(cv.morphologyEx(q.astype(np.uint8), cv.MORPH_OPEN, c.disque(11)) > 0)
        d[z] = 0
        m &= ~z
    bords = [k for k in (21, 22, 25, 26) if trait.get("cuisse")]  # « cuisse » : un reste de cuisse ou de revers au bord de la jupe garde son trait ; rendu à la jupe, il gardait sa couleur sans trait
    morceaux(d, 90, bords)
    ks = np.unique(d[d > 0])  # frontières lissées
    lisse = c.flou(m, 2.2) > .5
    d = np.where(lisse, ks[np.stack([c.flou(d == k, 2.2) for k in ks], -1).argmax(-1)], 0)
    morceaux(d, 120, bords)
    plein = m & (im[..., 3] > 200)
    trou = lisse & (~m | (im[..., 3] < 200))
    if trou.any():
        im = np.where(trou[..., None], c.prolonge(im, plein), im)
    m, ligne = lisse, np.zeros_like(lisse)
    for y, x in ((0, 1), (1, 0)):
        ligne |= m & decale(m, -y, -x) & (decale(d, -y, -x) != d)
    clou = np.isin(d, (30, 32))  # autour des clous, un trait plus fin
    k = np.clip(trait.get("jambes", trait["interieur"]) / 2 + .5 - c.distance(ligne & ~c.dilate(clou, 3)), 0, 1)
    if clou.any():
        k = np.maximum(k, np.clip(trait.get("clous", 4) / 2 + .5 - c.distance(ligne & c.dilate(clou, 3)), 0, 1))
    if trait.get("semelle"):  # ligne de semelle plus fine que les autres traits des jambes
        sem = np.isin(d, (33, 37))
        autres = c.distance(ligne & ~c.dilate(sem, 3)) if (ligne & ~c.dilate(sem, 3)).any() else 99.
        k = np.maximum(np.clip(trait.get("jambes", trait["interieur"]) / 2 + .5 - autres, 0, 1), np.clip(trait["semelle"] / 2 + .5 - c.distance(ligne), 0, 1))
    k = np.maximum(k, np.clip(1.5 - cv.distanceTransform(m.astype(np.uint8), cv.DIST_L2, 5), 0, 1))[..., None]
    rgb = im[..., :3] / np.maximum(im[..., 3:] / 255, 1e-3)
    out = np.where(m[..., None], rgb * (1 - k) + ENCRE * k, ENCRE)
    out = np.dstack([np.clip(out, 0, 255), np.clip(trait["contour"] + .5 - c.distance(m), 0, 1) * 255])
    if trait.get("peint"):  # le contour d'une cuisse cachée par la jupe ne double pas celui du tissu
        libre = m & ~((haut_d > 0) & (haut_im[..., 3] > 127))
        vue = c.morpho(libre, "open", 7)
        if trait.get("raccord"):  # sinon le trait s'arrête avant de toucher le tissu : botte et genouillère passent entières derrière, la cuisse partout où elle se voit
            vue |= m & ~np.isin(d, (21, 25)) | c.morpho(libre, "open", 3)
        out[..., 3] *= c.distance(vue) <= trait["contour"] + 1
        if leve is not None and leve.any():  # filet de cuisse plus mince que le trait, au ras de la ceinture : encre
            out[leve & ~c.morpho(libre, "open", 7), :3] = ENCRE
        out = trait_peint(haut_im, haut_d, cfg["vues"][dossier.name]["couches"], trait, out)
        if leve is not None and leve.any() and part < 2 and reglage.get("comble", True) and c.base(dossier.name) == "ne":  # genou visible, de dos : ailleurs, il noircissait l'espace entre la botte levée et la main
            out = comble(out, leve)
    if fond is not None:
        bout = cfg["vues"][dossier.name].get("bout")
        if bout:  # coin de bouclier ou de cape de moins de « bout » pixels, coupé du reste par une jambe et posé contre le vide : morceau perdu, caché
            n, lot, st, _ = cv.connectedComponentsWithStats(((fond[..., 3] > 0) & (out[..., 3] < 255)).astype(np.uint8), connectivity=4)
            vide = c.dilate((fond[..., 3] == 0) & (out[..., 3] == 0), 15) > 0
            fond[np.isin(lot, [i for i in np.unique(lot[vide & cape]) if i and st[i, 4] < bout]), 3] = 0
        a, b = out[..., 3:] / 255, fond[..., 3:] / 255
        o = a + b * (1 - a)
        out = np.dstack([np.where(o > 0, (out[..., :3] * a + fond[..., :3] * b * (1 - a)) / np.maximum(o, 1e-3), ENCRE), o * 255])
    ecrit(out)


if __name__ == "__main__":
    unite, sortie = sys.argv[1:3]
    fixe = "fixe" in sys.argv[3:]
    poses = {int(p) for a in sys.argv[3:] if a[0].isdigit() for p in a.split(",")}  # « 1,7,13 » : ces poses seulement, pour un essai
    taches = [(unite, c.dossier(unite, sortie, v), f, fixe) for v in c.VUES for f in sorted(c.dossier(unite, sortie, v).glob("peint_*.png")) if re.search(r"_\d\d$", f.stem)]
    taches = [t for t in taches if not poses or int(t[2].stem[-2:]) in poses]
    with Pool(c.ouvriers(16, .8)) as p:
        p.map(une, taches, chunksize=2)
    print("ASSEMBLE", len(taches), "images")
