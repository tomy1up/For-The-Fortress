"""Compose les vues sud-ouest et nord-ouest du Guerrier orc à partir de ses pièces peintes (travail dans le repère retourné, regard à droite)."""
import sys, numpy as np
sys.path.insert(0, "C:/Projet/For the Fortress!/prototype/tools/animation_3d")
import commun as c, assemble
from planches import teintes
from PIL import Image
cv = c.cv(); U = "enemy.horde.warrior"; cfg = c.charge(U)
D = c.dossier(U)
ENC = np.array([8, 6, 5], np.float32)
piece = lambda v, p: c.lire(D / v / "pieces" / f"{p}.png").astype(np.float32)

def bouge(a, dx, dy, miroir=False, rot=0., pivot=(0, 0), ech=1., axe=None):
    """Miroir (autour de l'axe donné), puis rotation et échelle autour du pivot, puis déplacement. Angle positif : sens horaire à l'écran."""
    H, L = a.shape[:2]
    M = np.eye(3)
    if miroir: M = np.array([[-1, 0, L - 1 if axe is None else axe], [0, 1, 0], [0, 0, 1.]]) @ M
    t = np.radians(rot); R = np.array([[np.cos(t), -np.sin(t)], [np.sin(t), np.cos(t)]]) * ech; q = np.array(pivot, float)
    M = np.vstack([np.c_[R, q - R @ q], [0, 0, 1]]) @ M
    M[0, 2] += dx; M[1, 2] += dy
    p = a.copy(); p[..., :3] *= p[..., 3:] / 255
    p = cv.warpAffine(p, M[:2].astype(np.float32), (L, H), flags=cv.INTER_CUBIC)
    p = np.clip(p, 0, 255); p[..., :3] = np.clip(p[..., :3] / np.maximum(p[..., 3:] / 255, 1e-3), 0, 255)
    return p

def large(a, plus):
    return np.pad(a, [(0, 0), (0, plus)] + [(0, 0)] * (a.ndim - 2))

def bande(P, demi, tex, H, L, n=400):
    """Sangle : ruban texturé le long d'une courbe ; rend couleur, couverture et trait noir de chaque côté."""
    P = np.array(P, float); k = np.r_[0, np.cumsum(np.hypot(*np.diff(P, axis=0).T))]
    s = np.linspace(0, k[-1], n)
    C = np.stack([np.polynomial.Polynomial.fit(k, P[:, j], min(3, len(P) - 1))(s) for j in (0, 1)], -1)
    T = np.gradient(C, axis=0); T /= np.linalg.norm(T, axis=1, keepdims=True)
    Y, X = np.mgrid[:H, :L]; Q = np.stack([X, Y], -1).reshape(-1, 2).astype(float)
    i = np.concatenate([np.argmin(((q[:, None] - C[None]) ** 2).sum(-1), 1) for q in np.array_split(Q, 60)])
    e = Q - C[i]; lat = (e[:, 0] * -T[i, 1] + e[:, 1] * T[i, 0]); bout = (e * T[i]).sum(1)
    h, l = tex.shape[:2]
    u = np.abs((s[i] % (2 * h)) - h).clip(0, h - 1); w = ((lat / demi + 1) / 2 * (l - 1)).clip(0, l - 1)
    col = cv.remap(tex.astype(np.float32), w.astype(np.float32).reshape(H, L), u.astype(np.float32).reshape(H, L), cv.INTER_LINEAR)
    a = np.abs(lat).reshape(H, L); hors = np.abs(bout).reshape(H, L) > 1.5
    return col, np.where(hors, 0, np.clip(demi + .5 - a, 0, 1)), np.where(hors, 0, np.clip(demi + 5 + .5 - a, 0, 1))

def texture_sangle(gains):
    im = np.array(teintes(Image.open(c.source(U, "peinture_ne.png")).convert("RGBA"), gains))[..., :3].astype(np.float32)
    a, b = np.array([209., 188.]), np.array([255., 254.]); d = b - a; n = int(np.hypot(*d)); d /= np.hypot(*d); q = np.array([-d[1], d[0]])
    s, w = np.meshgrid(np.arange(n), np.linspace(-10.5, 10.5, 24), indexing="ij")
    M = a + s[..., None] * d + w[..., None] * q
    return cv.remap(im, M[..., 0].astype(np.float32), M[..., 1].astype(np.float32), cv.INTER_CUBIC)

def tissu(B, garde):
    """Tissu du buste sans ses sangles : le rouge peint, prolongé là où il y avait du cuir."""
    rgb = np.clip(B[..., :3], 0, 255); r, g, b = np.moveaxis(rgb, -1, 0)
    rouge = garde & (r > 108) & (r > 2.3 * g) & (r > 2.3 * b); rouge = c.morpho(rouge, "open", 7)
    fond = .45 * c.flou(c.prolonge(rgb, rouge), 9.) + .55 * np.median(rgb[rouge], 0)
    k = np.clip(c.flou(cv.erode(rouge.astype(np.uint8), c.disque(5)), 2.5) * 1.6, 0, 1)[..., None]
    return rgb * k + fond * (1 - k)

def ombre(a, masque, force, large):  # ombre douce sous une pièce qui passe devant
    k = force * c.flou(masque, large)[..., None]; a[..., :3] *= 1 - k; return a

def ecrit(nom, couches, trait, taille):
    """couches : [(pièce dans le repère retourné, image)] du fond vers l'avant. Assemblées à l'échelle double, pour garder les pointes."""
    H, L = taille
    im, ide = np.zeros((2 * H, 2 * L, 4), np.float32), np.zeros((2 * H, 2 * L), int)
    for p, a in couches:
        a = np.clip(cv.resize(a, (2 * L, 2 * H), interpolation=cv.INTER_CUBIC), 0, 255); m = a[..., 3] > 127
        im[m] = np.dstack([a[..., :3], np.full(m.shape, 255.)])[m]; ide[m] = c.NOMS.index(p) + 1
    d = c.dossier(U, "compose", nom)
    c.ecrire(d / "peint_01.png", im); c.ecrire(d / "id_01.png", np.dstack([ide * 15, ide * 0, ide * 0, (ide > 0) * 255]))
    vieux = c.charge; c.charge = lambda u: {**cfg, "trait": {k: 2 * v for k, v in trait.items()}}
    assemble.une((U, d, d / "peint_01.png", True)); c.charge = vieux
    out = np.array(Image.open(d / "image_01.png").convert("RGBa").resize((L, H), Image.LANCZOS).convert("RGBA"))
    return out, ide[::2, ::2]

def arrondi(a, pointe, creux):
    """Silhouette d'un membre sans pointe ni encoche ; la matière voisine remplit les creux, les traits perdus sur le bord s'effacent."""
    g = lambda m, op, r: c.morpho(np.pad(m, 60), op, 2 * r + 1)[60:-60, 60:-60]
    m = a[..., 3] > 127
    m = g(g(m, "close", creux), "open", pointe)
    m = c.flou(m, 3.) > .5
    vieux = a[..., 3] > 127; bord = ~(cv.erode(np.pad(vieux, 9).astype(np.uint8), c.disque(15))[9:-9, 9:-9] > 0)
    rgb = np.clip(a[..., :3], 0, 255); sur = vieux & ~(bord & (c.flou(rgb.max(-1), 1.) < 120)) & (a[..., 3] > 200)
    plein = c.flou(c.prolonge(rgb, cv.erode(sur.astype(np.uint8), c.disque(3)) > 0), 4.); k = np.clip(c.flou(~sur & m, 1.5) * 1.6, 0, 1)[..., None]
    return np.dstack([rgb * (1 - k) + plein * k, np.clip(c.flou(m, .8), 0, 1) * 255])

def chair(a):
    """Bras seul : sans les restes de tissu et de contour pris au bord de la pièce ; les plis dessinés à l'intérieur restent."""
    r, g = a[..., 0], a[..., 1]; m = (a[..., 3] > 127) & (g > .9 * r) & (g > 70)
    m = c.morpho(c.morpho(m, "open", 7), "close", 23); m = c.flou(m, 1.5) > .5
    vert = m & (g > 70) & (a[..., 3] > 200); bord = c.profondeur(m) < 5
    rgb = np.where((bord & ~vert)[..., None], c.flou(c.prolonge(np.clip(a[..., :3], 0, 255), vert), 1.5), np.clip(a[..., :3], 0, 255))
    return np.dstack([rgb, np.clip(c.flou(m, .8), 0, 1) * 255])

def trait_courbe(B, X, Y, xs, ys, e=2.4, sauf=None):
    k = np.clip(e + .5 - np.abs(Y - np.interp(X, xs, ys)), 0, 1)
    if sauf is not None: k = np.where(sauf, 0, k)
    B[..., :3] = B[..., :3] * (1 - k[..., None]) + ENC * k[..., None]; return B

def range_(nom, out, ide, src_vue, L):
    """Remet à l'endroit et enregistre : droite et gauche du personnage retrouvent leur nom."""
    echange = {p: (p[:-1] + {"L": "R", "R": "L"}[p[-1]] if p[-2:] in (".L", ".R") else p) for p in c.NOMS}
    # jambes de la vue d'origine, pour la palette et la carte ; dessous, donc jamais devant le reste
    src = c.lire(c.source(U, f"peinture_{src_vue}.png")); plus = out.shape[1] - src.shape[1]
    src = large(src, plus); cs = large(c.lire(c.source(U, f"pieces_{src_vue}.png")), plus)
    num, _ = c.carte_vers_pieces(cs); al = src[..., 3] > 0
    entier = np.where(al, c.prolonge(num, num > 0), 0)
    jambe = np.isin(entier, [c.NOMS.index(p) + 1 for p in c.NOMS if p.split(".")[0] in c.JAMBES])
    f = src.astype(np.float32); f[..., 3] *= c.dilate(jambe, 3); o = out.astype(np.float32)
    A, a = o[..., 3:] / 255, f[..., 3:] / 255; T = A + a * (1 - A)
    im = np.dstack([(o[..., :3] * A + f[..., :3] * a * (1 - A)) / np.maximum(T, 1e-3), T * 255])
    k = np.where(ide > 0, ide, np.where(jambe & (num > 0) & (out[..., 3] < 128), num, 0))
    for p in ("jupe", "tete"):  # pièces inchangées : leur contour dans la carte de Codex, pas celui de la pièce déjà rognée
        n = c.NOMS.index(p) + 1
        k = np.where((num == n) & ((ide == 0) | (ide == n)), n, np.where((ide == n) & (num == 0) & al, 0, k))  # le contour peint n'appartient à aucune pièce
    # jupe et jambes : pixels et carte de Codex, sans second contour, partout où aucune pièce déplacée ne passe
    n = c.NOMS.index("jupe") + 1; bas = jambe | (entier == n)
    zone = c.dilate(bas, 21) & (bas | ~al) & ~c.dilate((ide > 0) & (ide != n), 9)
    f = np.clip(c.flou(zone, .8), 0, 1)[..., None]; A, B = im.copy(), src.astype(np.float32)
    A[..., :3] *= A[..., 3:] / 255; B[..., :3] *= B[..., 3:] / 255
    im = A * (1 - f) + B * f; im[..., :3] /= np.maximum(im[..., 3:] / 255, 1e-3)
    k = np.where(zone, num, k)
    carte = np.zeros(im.shape, np.uint8)
    for i, p in enumerate(c.NOMS):
        carte[k == i + 1] = (*c.PIECES[echange[p]], 255)
    n_, l_, st, _ = cv.connectedComponentsWithStats((im[..., 3] > 60).astype(np.uint8))  # ni voile ni éclat isolé
    im[..., 3] *= c.dilate(np.isin(l_, [i for i in range(1, n_) if st[i, 4] > 400]), 5)
    return im, carte

def intacte(out, ide, nom, p, H, L):
    """Remet telle quelle, contour compris, une pièce que la composition n'a pas changée."""
    src = c.lire(c.source(U, f"peinture_{nom}.png")); plus = out.shape[1] - src.shape[1]; src = large(src, plus); al = src[..., 3] > 0
    carte, _ = c.carte_vers_pieces(large(c.lire(c.source(U, f"pieces_{nom}.png")), plus)); k = c.NOMS.index(p) + 1
    entier = np.where(al, c.prolonge(carte, carte > 0), 0)
    m = c.dilate(entier == k, 3) & al
    autres = c.dilate((ide > 0) & (ide != k), 9 if p != "tete" else 1)
    m &= ~autres
    m &= ~(c.dilate((ide > 0) & (ide != k), 31) & ((out[..., 3] < 8) | (src[..., 3] < 250)))  # pas de reste de contour à côté d'une pièce déplacée
    f = np.clip(c.flou(m, .8), 0, 1)[..., None]; a, b = out.astype(np.float32), src.astype(np.float32)
    a[..., :3] *= a[..., 3:] / 255; b[..., :3] *= b[..., 3:] / 255
    r = a * (1 - f) + b * f; r[..., :3] /= np.maximum(r[..., 3:] / 255, 1e-3)
    return np.clip(r, 0, 255).astype(np.uint8)

def voir(nom, source, out, boite):
    H, L = out.shape[:2]
    W = Image.new("RGB", (2 * L, H), c.FOND); src = Image.open(c.source(U, source)).convert("RGBA")
    W.paste(src, (0, 0), src); o = Image.fromarray(out[:, ::-1].copy()); W.paste(o, (L, 0), o)
    w = W.crop(boite); w.resize((1840, round(1840 * w.height / w.width)), Image.LANCZOS).save(c.dossier(U, "compose") / f"voir_{nom}.png")

def efface(a, masque):  # reprend la matière voisine
    m = masque & (a[..., 3] > 0)
    im = cv.inpaint(np.clip(a[..., :3], 0, 255).astype(np.uint8), m.astype(np.uint8), 7, cv.INPAINT_TELEA).astype(np.float32)
    k = c.flou(m, 2.)[..., None]; a[..., :3] = a[..., :3] * (1 - k) + np.where(m[..., None], im, a[..., :3]) * k
    a[..., :3] = np.where(m[..., None], im, a[..., :3]); return a
