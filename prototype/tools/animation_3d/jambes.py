"""Jambes en vrai volume, peintes aux couleurs du dessin. python jambes.py UNITE SORTIE POSES
Squelette hanche, genou, cheville, orteils ; pas humain : le talon se pose, le pied porte à plat, puis déroule sur la pointe.
Repère de l'unité : F vers l'avant, S vers sa droite, U vers le haut, en unités de 60 px du rendu.
Produit jambes_XX.npz (couleur, partie) par pose. Blender en importe aussi Marche et rebond (numpy seul)."""
import json
import math
import sys
from functools import lru_cache

import numpy as np

import commun as c

PX = 60.
CHEVILLE, TALON, BALLE, BOUT = .78, -.62, 1.02, 1.72  # pied, dans son plan : hauteur de cheville, talon, pli des orteils, pointe
PARTIES = ["cuisse", "revers", "tige", "pied"]
# botte d'armure, facultatif (jambes.commun) : « bande » autour de la cheville [hauteur au-dessus d'elle, demi-largeur, rayon, montée vers l'avant, suivi du pied],
# (suivi, 0 par défaut : à 1, l'anneau bascule avec le pied quand le talon se lève ; tenu au seul tibia, il se fait avaler par le talon)
# « clous » [[angle en degrés depuis l'avant, vers l'extérieur, distance sous le genou, grosseur], ...]. Numéros des parties, à droite puis à gauche :
NUMERO = {"R": np.array([1, 2, 3, 4, 9, 10, 13, 14, 15, 16, 21]), "L": np.array([5, 6, 7, 8, 11, 12, 17, 18, 19, 20, 22])}
# botte de plusieurs matières, facultatif : « coque » [départ de la coque d'orteils, son inclinaison, hauteur du liseré, départ du talon] découpe le pied
# en semelle, liseré, talon et coque ; « matieres » (unite.json) donne la teinte de chaque partie, « metal » celles qui brillent.
# « ecusson » [demi-largeur en degrés, marge] : plaque à cinq pans, pointe en haut, d'une autre teinte, au milieu du revers (genouillère à rebord clair)
SUITE = ["bande", "clous", "semelle", "lisere", "talon", "coque", "ecusson"]
rad = math.radians


def reglages(cfg, vue):
    return c.fusion(cfg["jambes"]["commun"], cfg["jambes"][vue])


def periodique(cles, x):
    """Courbe douce et bouclée passant par les clés [moment du cycle, valeur], sans dépassement."""
    xs, ys = np.array(cles, float).T
    xs, ys = np.r_[xs[-1] - 1, xs, xs[0] + 1, xs[1] + 1], np.r_[ys[-1], ys, ys[0], ys[1]]
    h = np.diff(xs)
    d = np.diff(ys) / h
    m = np.zeros(len(xs))
    for i in range(1, len(xs) - 1):
        if d[i - 1] * d[i] > 0:
            m[i] = 3 * (h[i - 1] + h[i]) / ((2 * h[i] + h[i - 1]) / d[i - 1] + (h[i] + 2 * h[i - 1]) / d[i])
    x = np.asarray(x) % 1.
    i = np.clip(np.searchsorted(xs, x, "right") - 1, 0, len(xs) - 2)
    t = (x - xs[i]) / h[i]
    return (2 * t**3 - 3 * t**2 + 1) * ys[i] + (t**3 - 2 * t**2 + t) * h[i] * m[i] + (3 * t**2 - 2 * t**3) * ys[i + 1] + (t**3 - t**2) * h[i] * m[i + 1]


def adoucit(a, s):
    """Flou gaussien le long du cycle, raccord compris."""
    k = np.fft.fftfreq(len(a)) * len(a)
    return np.real(np.fft.ifft(np.fft.fft(a) * np.exp(-2 * (math.pi * k * s) ** 2)))


def r2(a):
    return np.array([[math.cos(a), -math.sin(a)], [math.sin(a), math.cos(a)]])


def semelle(th, pli):
    talon, balle = r2(th) @ np.array([TALON, -CHEVILLE]), r2(th) @ np.array([BALLE, -CHEVILLE])
    return talon, balle, balle + r2(th + pli) @ np.array([BOUT - BALLE, .06])


def rebond(unite, vue):
    """Hauteur du bassin (px, vers le bas) : celle du squelette, et la même rendue égale sur les deux pas, sans accélération brusque."""
    y = np.array(json.loads((c.dossier(unite) / f"bassin_{vue}.json").read_text()))
    n = len(y)
    y = y - y.mean()
    course = c.charge(unite)["marche"].get("course")  # « course » [hauteur en px, moment du sommet] : le corps monte quand les deux pieds quittent le sol
    if course:
        return y, -course[0] * np.cos(4 * math.pi * (np.arange(n) / n - course[1]))
    F = np.fft.rfft((y + np.roll(y, n // 2)) / 2)
    F[[k for k in range(len(F)) if k not in (2, 4)]] = 0
    F[4] *= .5
    return y, np.fft.irfft(F, n)


class Marche:
    """Trajectoire des deux jambes sur le cycle, et projection à l'écran."""

    def __init__(s, cfg, unite, vue, pas=480):
        q = s.q = reglages(cfg, vue)
        s.n, s.unite, s.vue = pas, unite, vue
        arriere = q["recul_px"] / (PX * math.cos(rad(q["cap"]))) - q["avant"]
        ph = np.arange(pas) / pas
        du = q["appui"]
        th = adoucit(np.radians(periodique(q["tangage"], ph)), .006)
        pli = adoucit(np.radians(periodique(q["orteils"], ph)), .006)
        s.vit = vit = (q["avant"] + arriere) / du  # recul du sol par cycle
        ap = ph <= du

        def appui(p, a):  # cheville pendant l'appui : pivot sur le talon, puis sur la balle du pied
            piv = np.array([TALON if a > 0 else BALLE, -CHEVILLE])
            return q["avant"] - vit * p + piv[0] - (r2(a) @ piv)[0]

        ff = np.array([appui(p, a) for p, a in zip(ph, th)])
        F = np.where(ap, ff, 0.)
        i0 = int(np.nonzero(ap)[0][-1])
        e = 1 / pas
        v0, v1 = (ff[i0] - ff[i0 - 3]) / (3 * e), (ff[3] - ff[0]) / (3 * e)
        k = 1 - ph[i0]
        t = (ph[~ap] - ph[i0]) / k
        F[~ap] = (2 * t**3 - 3 * t**2 + 1) * ff[i0] + (t**3 - 2 * t**2 + t) * k * v0 + (3 * t**2 - 2 * t**3) * ff[0] + (t**3 - t**2) * k * v1
        U = np.array([-min(p[1] for p in semelle(a, b)) for a, b in zip(th, pli)])  # la semelle touche le sol sans le traverser
        U += q["leve"] * np.sin(math.pi * np.clip((ph - du) / (1 - du), 0, 1)) ** 2
        s.F, s.U, s.th, s.pli = adoucit(F, .006), adoucit(U, .006), th, pli
        s.bob = -rebond(unite, vue)[1] / PX * q.get("rebond", 1)  # part du rebond du corps suivie par la hanche, cachée sous la jupe
        s.N = len(s.bob)
        s.phi, el = rad(q["cap"]), rad(q["elev"])
        co, si, ce, se = math.cos(s.phi), math.sin(s.phi), math.cos(el), math.sin(el)
        s.r, s.w = np.array([co, -si, 0.]), np.array([si * ce, co * ce, se])
        s.u = np.cross(s.w, s.r)
        s.u = s.u if s.u[2] > 0 else -s.u
        # sol du plateau (pente 2:1 à l'écran) : ce que l'inclinaison de la vue ne donne pas est ajouté en hauteur
        pe = q["pente"]
        s.kF = (-pe * co - s.u[0]) / s.u[2]
        s.kS = (-pe * abs(si) - s.u[1]) / s.u[2] * q["pente_cote"]
        if q.get("envol"):
            s.envol(ph)
        # pli du genou lissé sur le cycle : ni coup sec, ni genou replié à l'excès ; l'écart est repris par la hanche, sous la jupe
        s.portee = {}
        for cote in "RL":
            k = np.array([s.jambe(cote, 1 + s.N * ((x / pas + (0 if cote == "R" else .5)) % 1), libre=True) for x in range(pas)])
            k = np.where(k > q["pli_doux"], q["pli_doux"] + (k - q["pli_doux"]) * .45, k)
            k = np.radians(adoucit(k, q["lissage"]))
            s.portee[cote] = np.sqrt(q["cuisse"]**2 + q["tibia"]**2 + 2 * q["cuisse"] * q["tibia"] * np.cos(k))

    def envol(s, ph):
        """Jambe levée d'un coureur : « envol » donne [moment du cycle, angle de la cuisse, pli du genou] ; le pied en découle, au lieu de l'inverse.
        Les angles partent de ceux de l'appui et y reviennent, avec la même vitesse : la jambe ne marque pas d'arrêt."""
        q, L1, L2, n = s.q, s.q["cuisse"], s.q["tibia"], s.n
        hx, hz = q["bassin_f"], q["hanche_u"] + np.interp(ph * s.N, np.arange(s.N + 1), np.r_[s.bob, s.bob[0]])
        x, z = s.F - hx, s.U + s.kF * s.F - hz
        d = np.minimum(np.hypot(x, z), .985 * (L1 + L2))
        g = np.arccos(np.clip((d * d - L1 * L1 - L2 * L2) / (2 * L1 * L2), -1, 1))
        a = np.arctan2(x, -z) + np.arctan2(L2 * np.sin(g), L1 + L2 * np.cos(g))
        i0 = int(np.nonzero(ph <= q["appui"])[0][-1])
        vol = np.arange(i0, n + 1)
        r = []
        for t, k in ((a, 1), (g, 2)):
            xs = np.r_[ph[i0], [e[0] for e in q["envol"]], 1.]
            ys = np.r_[t[i0], np.radians([e[k] for e in q["envol"]]), t[0]]
            pe = np.gradient(ys, xs)
            pe[0], pe[-1] = (t[i0] - t[i0 - 6]) * n / 6, (t[6] - t[0]) * n / 6
            j = np.clip(np.searchsorted(xs, vol / n, "right") - 1, 0, len(xs) - 2)
            h = xs[j + 1] - xs[j]
            u = (vol / n - xs[j]) / h
            r.append((2 * u**3 - 3 * u**2 + 1) * ys[j] + (u**3 - 2 * u**2 + u) * h * pe[j] + (3 * u**2 - 2 * u**3) * ys[j + 1] + (u**3 - u**2) * h * pe[j + 1])
        a, g = r
        v = vol[1:-1]
        F, Z = s.F.copy(), s.U + s.kF * s.F
        F[v] = hx + (L1 * np.sin(a) + L2 * np.sin(a - g))[1:-1]
        Z[v] = hz[v] - (L1 * np.cos(a) + L2 * np.cos(a - g))[1:-1]
        s.F, s.U = adoucit(F, .006), adoucit(Z - s.kF * F, .006)

    def ecran(s, P):
        P = np.asarray(P, float)
        return np.stack([s.q["x0"] + PX * (P @ s.r), s.q["y0"] - PX * (P @ s.u)], -1)

    def recul(s):  # recul du sol à l'écran, en px du rendu par pose
        return s.vit * PX * math.cos(s.phi) / s.N

    def jambe(s, cote, f, libre=False):
        """Articulations de la jambe à la pose f (1..N)."""
        q, sg = s.q, 1 if cote == "R" else -1
        p = ((f - 1) / s.N + (0 if cote == "R" else .5)) % 1
        i = int(round(p * s.n)) % s.n
        a = 2 * math.pi * p
        bob = np.interp((f - 1) % s.N, np.arange(s.N + 1), np.r_[s.bob, s.bob[0]])
        H = np.array([q["bassin_f"] + q["lacet"] * math.cos(a), sg * q["hanches"] / 2, q["hanche_u"] + bob - q["bascule"] * math.cos(a - .9) + sg * q.get("roulis", 0)])  # roulis : la hanche du fond redescend sous la tunique quand les jambes sont vues de plus haut que le corps peint
        vol = min(max((p - q["appui"]) / (1 - q["appui"]), 0), 1)
        fq, sq = s.F[i], sg * (q["voie"] / 2 + q["ecart_vol"] * math.sin(math.pi * vol) ** 2)
        A = np.array([fq, sq, s.U[i] + s.kF * fq + s.kS * sq])
        y = sg * rad(q["ouverture"])
        L1, L2 = q["cuisse"], q["tibia"]
        d = np.linalg.norm(A - H)
        e = (A - H) / d
        ds, mx = .93 * (L1 + L2), .992 * (L1 + L2)
        if d > ds:  # jambe presque tendue : le bassin suit doucement, sous la jupe
            d = ds + (mx - ds) * (1 - math.exp(-(d - ds) / (mx - ds)))
        if libre:
            return math.degrees(math.acos(np.clip((d * d - L1 * L1 - L2 * L2) / (2 * L1 * L2), -1, 1)))
        d = np.interp(p * s.n, np.arange(s.n + 1), np.r_[s.portee[cote], s.portee[cote][0]])
        H = A - e * d
        g = np.array([1., sg * q["genou_ext"], 0.])
        g = g - e * (g @ e)
        g /= np.linalg.norm(g)
        a1 = (L1**2 - L2**2 + d**2) / (2 * d)
        return dict(H=H, K=H + e * a1 + g * math.sqrt(max(L1**2 - a1**2, 0)), A=A, av=np.array([math.cos(y), math.sin(y), 0.]), th=s.th[i], pli=s.pli[i], g=g, cote=cote)


# --- volumes : distances signées, assemblées en fondu
unitaire = lambda v: v / np.linalg.norm(v)
longueur = lambda P: np.sqrt((P * P).sum(-1))


def pas_doux(x, a, b):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def joint(a, b, k):
    h = np.clip(.5 + .5 * (b - a) / k, 0, 1)
    return b * (1 - h) + a * h - k * h * (1 - h)


def cone(P, a, b, ra, rb):
    ab = b - a
    h = np.clip((P - a) @ ab / (ab @ ab), 0, 1)
    return longueur(P - a - h[:, None] * ab) - (ra + (rb - ra) * h), h


def ellipsoide(P, r):
    r = np.asarray(r)
    k0, k1 = longueur(P / r), longueur(P / (r * r))
    return k0 * (k0 - 1) / np.maximum(k1, 1e-6)


class Forme:
    """Une jambe : cuisse et rotule, revers de botte (facultatif), tige, pied qui plie aux orteils."""

    def __init__(s, j, q):
        s.j, s.q = j, q
        H, K, A, g = j["H"], j["K"], j["A"], j["g"]
        s.ax = unitaire(A - K)
        s.fr = unitaire(g - s.ax * (g @ s.ax))
        s.co = np.cross(s.ax, s.fr)
        s.cu = unitaire(K - H)
        s.gc = unitaire(s.fr * .8 + np.cross(np.cross(s.cu, s.fr), s.cu) * .4)
        av, up, th = j["av"], np.array([0, 0, 1.]), j["th"]
        s.pf, s.ph = unitaire(av * math.cos(th) + up * math.sin(th)), unitaire(up * math.cos(th) - av * math.sin(th))
        s.ps = np.cross(s.pf, s.ph)
        if q["bande"]:
            flexion = math.degrees(math.asin(np.clip(s.pf @ s.ax, -1, 1)))  # pointe vers le bas : positif
            s.monte = q["bande"][3] - sum(q["bande"][4:]) * math.tan(rad(3 * math.log1p(math.exp((flexion + 6) / 3))))

    def parties(s, P):
        q, j, e = s.q, s.j, s.q["epais"]
        H, K, A = j["H"], j["K"], j["A"]
        cu, h = cone(P, H, K, q["r_cuisse"] * e, .62 * e)
        cu = cu - q["galbe"] * e * np.exp(-((h - .36) / .24) ** 2) + .03 * e * np.exp(-((h - .74) / .13) ** 2)
        ro = q.get("rotule", 1.)  # taille de la rotule : 1 pour l'orc, moins pour une jambe fine
        rotule = longueur(P - K + s.ax * .16 - s.gc * .24 * e * ro) - .50 * e * ro
        mollet = cone(P, K, K + s.ax * .5, .58 * e, .58 * e)[0]
        cu = joint(joint(cu, rotule, .26), mollet, .22)
        X = P - K
        z = X @ s.ax
        R = X - z[:, None] * s.ax
        xf, r = R @ s.fr, longueur(R)
        z0, z1 = q["revers"] or (.16, .5)
        if q["revers"]:
            zi = z + .10 * xf / e  # un peu plus haut devant
            a = r - (q["r_revers"] - .10 * (zi - z0)) * e + .1
            b = np.abs(zi - (z0 + z1) / 2) - (z1 - z0) / 2 + .1
            rev = np.minimum(np.maximum(a, b), 0) + np.sqrt(np.maximum(a, 0)**2 + np.maximum(b, 0)**2) - .1
        else:
            rev = np.full(len(P), 1e3)
        tige, h = cone(P, K + s.ax * z1 * .8, A + s.ph * .06, *q["r_tige"] if q["r_tige"] else (.665 * e, .60 * e))
        tige = tige - .04 * q["plis"] * np.cos(2 * math.pi * (h * 1.9 + .12 * xf)) * (1 - pas_doux(h, .45, .75))
        Q = P - A
        x, y, zz = s.deplie(Q @ s.pf, Q @ s.ps, Q @ s.ph)
        Q, lg, k = np.stack([x, y, zz], -1), q["pied"], .10
        large, epais = q["r_pied"]
        avant = ellipsoide(Q - np.array([.86 * lg, 0, -CHEVILLE + .22]), [1.02 * lg, large * e, epais * e])
        talon = ellipsoide(Q - np.array([-.08, 0, -CHEVILLE + .34]), [.62, large / .70 * .60 * e, epais / .72 * .62 * e])
        pied, dessous = joint(avant, talon, .30), -(zz + CHEVILLE)
        if q["coque"]:  # la coque et le liseré dépassent un peu du cuir
            de, pente, haut, _ = q["coque"]
            pied = pied - .06 * np.maximum(pas_doux(x - de - pente * (zz + CHEVILLE), -.04, .04), 1 - pas_doux(zz + CHEVILLE, haut - .04, haut + .04))
        h = np.clip(.5 - .5 * (dessous - pied) / k, 0, 1)
        pied = dessous * (1 - h) + pied * h + k * h * (1 - h)
        if not (q["bande"] or q["clous"]):
            return cu, rev, tige, pied
        bande = clous = np.full(len(P), 1e3)
        if q["bande"]:
            haut, demi, rayon = q["bande"][:3]
            zi = z - (np.linalg.norm(A - K) - haut) + s.monte * xf
            a, b = r - rayon + .07, np.abs(zi) - demi + .07
            bande = np.minimum(np.maximum(a, b), 0) + np.sqrt(np.maximum(a, 0)**2 + np.maximum(b, 0)**2) - .07
        for az, bas, gros in q["clous"] or []:
            az = rad(az) * (1 if j["cote"] == "R" else -1)
            u = s.fr * math.cos(az) + s.co * math.sin(az)
            pied_clou = K + s.ax * bas + u * (q["r_tige"][0] if q["r_tige"] else .63 * e) * .97
            clous = np.minimum(clous, cone(P, pied_clou, pied_clou + u * gros * 1.1, gros, gros * .22)[0])
        return cu, rev, tige, pied, bande, clous

    def deplie(s, x, y, zz):
        """Point du pied, dans le repère du pied à plat : le pli aux orteils est défait."""
        b = s.j["pli"]
        if abs(b) > 1e-3:
            w = pas_doux(x, BALLE - .35, BALLE + .35) * b
            cx, cz = x - BALLE, zz + CHEVILLE
            x, zz = BALLE + cx * np.cos(w) + cz * np.sin(w), -CHEVILLE - cx * np.sin(w) + cz * np.cos(w)
        return x, y, zz

    def d(s, P):
        return np.minimum.reduce(s.parties(P))

    def matiere_du_pied(s, P, N, partie):
        """Pied partagé en semelle (6), liseré (7), talon (8) et coque d'orteils (9) ; le reste continue la tige."""
        if s.q["ecusson"]:
            large, marge = s.q["ecusson"]
            X, (z0, z1) = P - s.j["K"], s.q["revers"]
            x, y = X @ s.fr, X @ s.co
            t = (X @ s.ax + .10 * x / s.q["epais"] - z0) / (z1 - z0)  # 0 en haut du revers, 1 en bas
            w = rad(large) * np.clip((t - marge) / .38, 0, 1)
            partie = np.where((partie == 1) & (t < 1 - marge) & (np.abs(np.arctan2(y, x)) < w), 10, partie)
        if not s.q["coque"]:
            return partie
        de, pente, haut, arriere = s.q["coque"]
        Q = P - s.j["A"]
        x, _, zz = s.deplie(Q @ s.pf, Q @ s.ps, Q @ s.ph)
        h, w = zz + CHEVILLE, pas_doux(x, BALLE - .35, BALLE + .35) * s.j["pli"]
        bas = N @ s.ph * np.cos(w) + N @ s.pf * -np.sin(w)  # normale dans le repère du pied à plat
        k = np.where(bas < -.6, 6, np.where(h < haut, np.where(x > arriere, 7, 8), np.where(x > de + pente * h, 9, 2)))
        return np.where(partie == 3, k, partie)


class Maillage:
    """Jambe entière d'un modèle de Tripo (b_jambes_maillage.py), pliée au genou, à la cheville et aux orteils. L'autre jambe est son miroir."""
    MAT = ("cuisse", "revers", "tige", "semelle")

    def __init__(s, unite, q):
        d = np.load(c.source(unite, "jambes_maillage.npz"))
        vers = lambda p: np.stack([-p[:, 1], -p[:, 0] * (1 if str(d["cote"]) == "R" else -1), p[:, 2] - float(d["sol"])], -1)  # modèle -> avant, côté, haut ; jambe droite
        V, F, m = vers(d["sommets"].astype(float)), d["faces"], d["matiere"].astype(int)
        s.J = H, K, A, T = vers(d["points"])
        s.k = (q["cuisse"] + q["tibia"]) / (np.linalg.norm(K - H) + np.linalg.norm(A - K))
        ma, ac, at, L = q["maillage"], unitaire(K - H), unitaire(A - K), np.linalg.norm(A - K)
        # botte du modèle, tassée vers la cheville : sur la peinture, le pantalon descend encore sous le genou avant d'entrer dans le revers
        garde = np.unique(F[m > 0])
        rang = np.zeros(len(V), int)
        rang[garde] = np.arange(len(garde))
        V, F, m = V[garde], rang[F[m > 0]], m[m > 0]
        ti = (V - K) @ at / L
        s.wp = 1 - pas_doux(V[:, 2], A[2] - .012, A[2] + .045)
        V = V + at * (ma.get("botte", .25) * np.maximum(1 - ti, 0) * L)[:, None]
        s.botte, s.arrondi = V, ma.get("arrondi", .22)
        # pantalon d'un seul tenant : cuisse, genou arrondi, haut du mollet ; anneaux (morceau, position, rayon devant, derrière, de côté)
        a, b, d_, e = ma.get("rayons", [38., 31., 29., 27.])  # hanche, mi-cuisse, genou, entrée du revers, en pixels du rendu
        n, ro, tours = 40, ma.get("rotule", .10), []
        for u in np.linspace(.05, math.pi / 2, 7):  # haut fermé sous la tunique
            tours.append((0, -a / PX / q["cuisse"] * math.cos(u), *[a * math.sin(u)] * 3))
        for h in np.linspace(.06, 1, 20):
            r = np.interp(h, [0, .5, 1], [a, b, d_])
            tours.append((0, h, r * (1 + ro * .5 * pas_doux(h, .7, 1.)), r, r))
        for h in np.linspace(0, 1, 18)[1:]:
            tours.append((1, h, d_ * (1 + ro * (.5 + .5 * math.sin(math.pi * h))), d_, d_))
        for h in np.linspace(0, .5, 12)[1:]:
            r = np.interp(h, [0, .28], [d_, e])
            tours.append((2, h, r * (1 + ro * .5 * (1 - pas_doux(h, 0, .2))), r, r))
        s.tours = np.repeat(np.array(tours), n, 0)
        s.tours[:, 2:] /= PX
        w = np.tile(np.linspace(0, 2 * math.pi, n, endpoint=False), len(tours))
        s.tour = np.cos(w), np.sin(w)
        i, u = np.meshgrid(np.arange(len(tours) - 1), np.arange(n), indexing="ij")
        i, u, w = i.ravel(), u.ravel(), (u.ravel() + 1) % n
        q0 = np.stack([i * n + u, i * n + w, (i + 1) * n + w, (i + 1) * n + u], -1) + len(V)
        mo, h = s.tours[:, 0], s.tours[:, 1]
        s.modele = np.arange(len(V) + len(h)) < len(V)
        s.m = m = np.r_[m, np.zeros(2 * len(q0), int)]
        s.F = F = np.r_[F, q0[:, [0, 1, 2]], q0[:, [0, 2, 3]]]
        droit = np.where(mo == 0, h - 1, np.where(mo == 1, .12 * h, .12 + h))  # repos, jambe tendue : ne sert qu'au grain et aux ombres
        s.V = V = np.r_[V, K + at * (droit * L)[:, None] + s.tours[:, 4:] / s.k * np.stack([s.tour[0], s.tour[1], 0 * droit], -1)]
        s.long = np.r_[ti, np.where(mo == 2, h, 0)], np.r_[np.full(len(ti), 1.), np.where(mo == 0, h, 1.)], np.r_[ti, droit], np.r_[0 * ti, s.tour[0]]
        # creux et bosses du modèle : les plis peints
        lisse, ar = V.copy(), np.r_[F[:, :2], F[:, 1:], F[:, ::2]]
        nb = np.maximum(np.bincount(ar.ravel(), minlength=len(V)), 1)[:, None]

        def voisins(t):
            z = np.zeros_like(t)
            np.add.at(z, ar[:, 0], t[ar[:, 1]])
            np.add.at(z, ar[:, 1], t[ar[:, 0]])
            return z / nb

        for _ in range(q["maillage"].get("plis", 14)):
            lisse = voisins(lisse)
        s.creux = (((V - lisse) * s.normales(V)).sum(-1) * s.modele)[:, None]
        for _ in range(3):  # traits sans pointillés
            s.creux = voisins(s.creux)
        s.creux = s.creux[:, 0]

    def normales(s, P):
        a, b, d = (P[s.F[:, i]] for i in range(3))
        f = np.cross(b - a, d - a)
        n = np.stack([np.bincount(s.F.ravel(), np.repeat(f[:, i], 3), len(P)) for i in range(3)], -1)
        return n / np.maximum(longueur(n), 1e-12)[:, None]

    def pose(s, j):
        """Sommets de la jambe j, dans le repère de l'unité."""
        H, K, A, T = s.J
        V, cote = s.V, 1. if j["cote"] == "R" else -1.
        mi = np.array([1, cote, 1])  # jambe gauche : miroir
        F = Forme(j, dict(revers=None, bande=None))
        base = lambda ax, g: (lambda f: np.stack([ax, f, np.cross(ax, f)], -1))(unitaire(g - ax * (g @ ax)))
        g0 = K - H - unitaire(A - H) * ((K - H) @ unitaire(A - H))
        mollet = j["A"] + s.k * ((s.botte - A) * mi) @ (base(F.ax, j["g"]) @ base(unitaire(A - K) * mi, g0 * mi).T).T
        pf = unitaire((T - A) * np.array([1, 1, 0]))
        Q = (s.botte - A) * s.k
        x, y, z = Q @ pf, Q @ np.cross(pf, [0, 0, 1.]) * cote, Q[:, 2]
        w = pas_doux(x, BALLE - .4, BALLE + .4) * j["pli"]
        cx, cz = x - BALLE, z + CHEVILLE
        x, z = BALLE + cx * np.cos(w) - cz * np.sin(w), -CHEVILLE + cx * np.sin(w) + cz * np.cos(w)
        pi = j["A"] + x[:, None] * F.pf + y[:, None] * F.ps + z[:, None] * F.ph
        # pantalon : la ligne du genou est une courbe, et les anneaux tournent avec elle
        mo, h, av, ar, co = s.tours.T
        axe, de = unitaire(np.cross(j["g"], F.cu)), s.arrondi
        u = np.where(mo == 0, 0, np.where(mo == 1, h, 1))[:, None]
        d = F.cu * (1 - u) + F.ax * u
        d /= longueur(d)[:, None]
        P = j["K"] - de * F.cu * (1 - u) ** 2 + de * F.ax * u ** 2
        P = P + np.where(mo == 0, (h - 1) * (np.linalg.norm(j["K"] - j["H"]) - de), 0)[:, None] * F.cu + np.where(mo == 2, h * np.linalg.norm(j["A"] - j["K"]), 0)[:, None] * F.ax
        f, c_, s_ = np.cross(d, axe), s.tour[0], s.tour[1]
        P = P + f * (c_ * np.where(c_ > 0, av, ar))[:, None] + axe * (s_ * co)[:, None]
        return np.r_[mollet * (1 - s.wp)[:, None] + pi * s.wp[:, None], P]


def rendu_maillage(M, jambes, matieres, palette):
    """Même sortie que rendu, à partir du maillage : faces dessinées de la plus lointaine à la plus proche, au double, puis réduites."""
    q, cv, z2 = M.q, c.cv(), 2
    G = maillage(M.unite, M.vue)
    n = c.RES * z2
    P = [G.pose(j) for j in jambes]
    N = np.concatenate([G.normales(p) for p in P])
    P, nv = np.concatenate(P), len(G.V)
    F = np.concatenate([G.F + i * nv for i in range(len(jambes))])
    prof = (P @ M.w)[F].mean(1)
    xy = np.round((M.ecran(P) * z2 - .5) * 16).astype(np.int32)[F]
    qui = np.zeros((n, n), np.int32)
    for i in np.argsort(prof):
        cv.fillConvexPoly(qui, xy[i], int(i) + 1, cv.LINE_8, 4)
    Y, X = np.nonzero(qui)
    f = qui[Y, X] - 1
    # position de chaque pixel dans sa face
    a, b, d = (xy[f, i] / 16. for i in range(3))
    ab, ad, ap = b - a, d - a, np.stack([X, Y], -1) - a
    det = ab[:, 0] * ad[:, 1] - ab[:, 1] * ad[:, 0]
    det = np.where(np.abs(det) < 1e-6, 1e-6, det)
    u, v = np.clip((ap[:, 0] * ad[:, 1] - ap[:, 1] * ad[:, 0]) / det, 0, 1), np.clip((ab[:, 0] * ap[:, 1] - ab[:, 1] * ap[:, 0]) / det, 0, 1)
    w = np.stack([np.clip(1 - u - v, 0, 1), u, v], -1)
    w /= w.sum(-1, keepdims=True)
    lis = lambda t: (t[F[f]] * (w[..., None] if t.ndim == 2 else w)).sum(1)
    deux = lambda t: np.concatenate([t] * len(jambes))
    no = lis(N)
    no /= np.maximum(longueur(no), 1e-9)[:, None]
    no = no * np.where(no @ M.w < 0, -1, 1)[:, None]
    m, cote = np.concatenate([G.m] * len(jambes))[f], np.array([j["cote"] == "L" for j in jambes])[f // len(G.F)]
    e = np.stack([no @ M.r, no @ M.u, no @ M.w], -1)
    lum = (.5 + .5 * (e @ unitaire(np.array(q["lumiere"])))) * .8 + .2 * e[:, 2]
    re, ma = lis(deux(G.V)), q["maillage"]
    lum = lum + .16 * (.6 * bruit(re * G.k + 20, 2.6) + .4 * bruit(re * G.k + 40, 6.) - .5)
    lum = lum + np.clip(lis(deux(G.creux)) * G.k * ma.get("relief", 9.), -.55, .25)
    ti, cu, de = lis(deux(G.long[0])), lis(deux(G.long[1])), lis(np.stack([P @ M.w], -1))[:, 0]
    lum = lum - ma.get("fond", .16) * np.clip(-de / 2.2 + .2, -.3, 1)  # la jambe la plus éloignée est plus sombre
    # genou plié : rotule éclairée, creux sombre, et trait là où la cuisse recouvre le mollet
    plie = np.array([math.acos(np.clip(unitaire(j["K"] - j["H"]) @ unitaire(j["A"] - j["K"]), -1, 1)) for j in jambes])[f // len(G.F)]
    long, face, pant = lis(deux(G.long[2])), lis(deux(G.long[3])), m == 0
    pres = np.exp(-((long - .06) / .24) ** 2) * pas_doux(plie, .3, 1.4) * pant
    lum = lum + pres * (ma.get("rotule_claire", .14) * np.clip(face, 0, 1) - ma.get("creux_sombre", .34) * np.clip(.15 - face, 0, 1))
    carte = np.full((n, n), np.nan, np.float32)
    carte[Y, X] = np.where(pant, long + 10 * (f // len(G.F)), np.nan)
    saut = np.zeros((n, n), np.float32)
    for dy, dx in ((0, 3), (3, 0), (2, 2), (2, -2)):
        e_ = np.abs(np.roll(carte, (-dy, -dx), (0, 1)) - np.roll(carte, (dy, dx), (0, 1)))
        saut = np.maximum(saut, np.where(e_ < 5, e_, 0))
    pli = pas_doux(saut[Y, X], .16, .42) * pant
    encre = pas_doux(-lis(deux(G.creux)) * G.k, *ma.get("encre", [.05, .085])) * (m != 1)  # plis du cuir au trait, comme sur la peinture
    lum = np.where(m == 2, lum - .30 * (1 - pas_doux(ti, ma.get("bas_revers", .42), ma.get("bas_revers", .42) + .16)), lum)  # ombre du revers sur la tige
    lum = np.where(m == 0, lum - .22 * pas_doux(ti, .16, .32), lum)  # et du pantalon qui entre dans le revers
    noms = [matieres.get(k, "botte") for k in G.MAT]
    bornes = np.array([q["lumiere_matiere"].get(k, q["lumiere_matiere"]["botte"]) for k in noms])[m]
    v = np.clip((lum - bornes[:, 0]) / (bornes[:, 1] - bornes[:, 0]), 0, 1) * 6.
    k = np.floor(v)
    v = (k + pas_doux(v - k, .5 - q["fondu"], .5 + q["fondu"])) / 6.
    o = np.zeros((len(f), 3), np.float32)
    for i, teinte in enumerate(noms):
        s_, pal = m == i, palette[teinte]
        x = np.clip(v[s_], 0, 1) * (len(pal) - 1)
        i = np.minimum(x.astype(int), len(pal) - 2)
        o[s_] = pal[i] + (pal[i + 1] - pal[i]) * (x - i)[:, None]
    o += (np.array([16., 10., 7.]) - o) * np.maximum(.85 * encre, .9 * pli)[:, None]
    im, ide = np.zeros((n, n, 3), np.float32), np.zeros((n, n), np.uint8)
    haut = np.zeros((n, n), np.float32)
    haut[Y, X] = (m == 0) & (cu < ma.get("sous_tunique", .4))
    im[Y, X], ide[Y, X] = o, np.where(cote, NUMERO["L"][[0, 1, 2, 6]][m], NUMERO["R"][[0, 1, 2, 6]][m])
    r = lambda t: t.reshape(c.RES, z2, c.RES, z2, -1).sum((1, 3))
    plein = r((ide > 0).astype(np.float32))
    return (r(im) / np.maximum(plein, 1)).astype(np.uint8), np.where(plein[..., 0] >= 2, ide.reshape(c.RES, z2, c.RES, z2).max((1, 3)), 0).astype(np.uint8), r(haut)[..., 0] >= 2


def bruit(P, g):
    """Bruit doux attaché à la surface : il suit la jambe au lieu de grouiller."""
    P = P * g
    i = np.floor(P).astype(np.int64)
    f = P - i
    f = f * f * (3 - 2 * f)
    o = 0
    for a in range(8):
        d = np.array([a & 1, a >> 1 & 1, a >> 2 & 1])
        q = i + d
        h = (q[:, 0] * 374761393 + q[:, 1] * 668265263 + q[:, 2] * 1274126177) & 0xFFFFFFFF
        h = ((h ^ (h >> 13)) * 1274126177) & 0xFFFFFFFF
        o = o + ((h ^ (h >> 16)) & 0xFFFF) / 65535. * np.prod(np.where(d == 1, f, 1 - f), -1)
    return o


def peindre(M, F, P, N, partie, matieres, palette):
    q, e = M.q, M.q["epais"]
    pied = (partie == 3) | ((partie >= 6) & (partie < 10))
    nom = [matieres.get(p, "botte") for p in (*PARTIES, *SUITE)]
    peau, cuisse = np.array([m == "cuisse" for m in nom])[partie], partie == 0
    brille = np.array([m in q["metal"] if q["metal"] else m != "cuisse" for m in nom])[partie]
    n = np.stack([N @ M.r, N @ M.u, N @ M.w], -1)
    lum = (.5 + .5 * (n @ unitaire(np.array(q["lumiere"])))) * .8 + .2 * n[:, 2]
    X, Q = P - F.j["K"], P - F.j["A"]
    X, Q = np.stack([X @ F.fr, X @ F.co, X @ F.ax], -1), np.stack([Q @ F.pf, Q @ F.ps, Q @ F.ph], -1)
    Z = np.where(pied[:, None], Q + 7, X)
    lum = lum + np.where(cuisse, .20, .26) * (.6 * bruit(Z + 20, 2.6) + .4 * bruit(Z + 40, 6.) - .5)
    # ombres : cuisse sous la jupe et au bord du revers, tige sous le revers, pied vers la semelle
    z0, z1 = q["revers"] or (.16, .5)
    h = (P - F.j["H"]) @ F.cu / np.linalg.norm(F.j["K"] - F.j["H"])
    lum = np.where(cuisse, lum - .14 * (1 - pas_doux(h, .15, .62)) - .14 * pas_doux(X[:, 2], .05, z0 + .08), lum)
    lum = np.where(partie == 2, lum - .16 * (1 - pas_doux(X[:, 2], z1, z1 + .35)), lum)
    lum = np.where(pied, lum - .22 * (1 - pas_doux(Q[:, 2], -CHEVILLE, -CHEVILLE + .55)), lum)
    if q["veines"]:  # métal peint : reflets clairs en veines, attachés à la surface
        lum = lum + brille * q["veines"] * (1 - np.abs(2 * bruit(Z + 60, 1.7) - 1)) ** 10 * pas_doux(bruit(Z + 80, 1.1), .35, .7)
    lum = lum + np.array([q["eclat"].get(k, 0) for k in (*PARTIES, *SUITE)])[partie]
    lum = np.where((partie == 3) & (N @ F.ph < -.55), lum - q["semelle"], lum)
    lum = np.where((partie == 3) & (Q[:, 2] < -CHEVILLE + .13) & (F.j["pli"] == 0), lum - .5 * q["semelle"], lum)
    lum = lum + np.where(brille, q["reflet"] * np.maximum(n @ unitaire(np.array([-.25, .62, .75])), 0) ** 14, 0)
    # aplats de pinceau aux bords adoucis
    bornes = np.array([q["lumiere_matiere"].get(m, q["lumiere_matiere"]["botte"]) for m in nom])[partie]
    v = np.clip((lum - bornes[:, 0]) / (bornes[:, 1] - bornes[:, 0]), 0, 1) * 6.
    k = np.floor(v)
    v = (k + pas_doux(v - k, .5 - q["fondu"], .5 + q["fondu"])) / 6.
    if F.j["cote"] == "L":
        v = v * q["loin"]
    o = np.zeros((len(P), 3), np.float32)
    for teinte in sorted(set(nom)):
        m, pal = np.array([k == teinte for k in nom])[partie], palette[teinte]
        x = np.clip(v[m], 0, 1) * (len(pal) - 1)
        i = np.minimum(x.astype(int), len(pal) - 2)
        o[m] = pal[i] + (pal[i + 1] - pal[i]) * (x - i)[:, None]

    # coups de pinceau sombres, effilés aux bouts : rotule, plis de la tige
    def coup(ou, dist, t, larg):
        w = larg * np.sqrt(np.clip(1 - t * t, 0, 1))
        return np.clip(1.4 - np.abs(dist) / np.maximum(w, 1e-4), 0, 1) * ou * (np.abs(t) < 1)

    sg = 1 if F.j["cote"] == "R" else -1
    az = np.arctan2(X[:, 1] * sg, X[:, 0])
    ry, rz = X[:, 1] / (.44 * e), (X[:, 2] + .20) / (.40 * e)
    f = q["plis"] * coup(cuisse & (X[:, 0] > 0), (np.sqrt(ry**2 + rz**2) - 1) * .37, (np.arctan2(rz, ry * sg) - .15) / .95, .030)
    if q["revers"] and q["plis"]:
        zt = X[:, 2] - z1
        tige = (partie == 2) & (np.hypot(X[:, 0], X[:, 1]) < e)
        if q["coque"]:  # le dessus du pied porte aussi ce numéro : le pli s'efface en y arrivant, sinon il fait une tache qui clignote
            tige = tige * pas_doux(F.parties(P)[3], .02, .10)
        f = f + .9 * coup(tige, zt - .20 - .10 * np.sin(az + .6), (az - .5) / 1.25, .052) + .7 * coup(tige, zt - .30 + .08 * np.cos(az), (az + 2.2) / .8, .045)
    return o * (1 - .80 * np.clip(f, 0, 1)[:, None])


def rendu(M, jambes, matieres, palette):
    """Lancer de rayons des deux jambes : couleur et partie (NUMERO) de chaque pixel."""
    q = M.q
    pts = np.array([M.ecran(j[k]) for j in jambes for k in "HKA"])
    x0, y0 = np.maximum(np.floor(pts.min(0) - 90).astype(int), 0)
    x1, y1 = np.minimum(np.ceil(pts.max(0) + 135).astype(int), c.RES)
    X, Y = np.meshgrid(np.arange(x0, x1) + .5, np.arange(y0, y1) + .5)
    O = ((X - q["x0"]) / PX).ravel()[:, None] * M.r + ((q["y0"] - Y) / PX).ravel()[:, None] * M.u
    n = len(O)
    prof, ide, col = np.full(n, -1e9), np.zeros(n, np.int32), np.zeros((n, 3), np.float32)
    for kj, j in enumerate(jambes):
        F = Forme(j, q)
        a = pts[kj * 3:kj * 3 + 3]
        pres = np.min([np.hypot(X.ravel() - u, Y.ravel() - v) for u, v in np.r_[a, [(a[0] + a[1]) / 2]]], 0) < 150
        t, act, touche = np.full(n, 4.5), np.nonzero(pres)[0], []
        for _ in range(60):
            d = F.d(O[act] + t[act, None] * M.w)
            t[act] -= d * .9
            ok = d < .004
            touche.append(act[ok])
            act = act[~ok & (t[act] > -5)]
            if not len(act):
                break
        h = np.concatenate(touche)
        h = h[t[h] > prof[h]]
        P = O[h] + t[h, None] * M.w
        N = np.stack([F.d(P + 2e-3 * v) - F.d(P - 2e-3 * v) for v in np.eye(3)], -1)
        N /= np.maximum(longueur(N), 1e-9)[:, None]
        pa = F.matiere_du_pied(P, N, np.stack(F.parties(P), -1).argmin(-1))
        prof[h], ide[h], col[h] = t[h], NUMERO[j["cote"]][pa], peindre(M, F, P, N, pa, matieres, palette)
    im, idm = np.zeros((c.RES, c.RES, 3), np.uint8), np.zeros((c.RES, c.RES), np.uint8)
    im[y0:y1, x0:x1], idm[y0:y1, x0:x1] = col.reshape(y1 - y0, x1 - x0, 3).astype(np.uint8), ide.reshape(y1 - y0, x1 - x0)
    return im, idm


@lru_cache(8)
def marche(unite, vue):  # la même pour toutes les poses d'une vue
    return Marche(c.charge(unite), unite, vue)


@lru_cache(2)
def maillage(unite, vue):
    return Maillage(unite, marche(unite, vue).q)


def une(a):
    unite, vue, sortie, f = a
    cfg, M = c.charge(unite), marche(unite, vue)
    im, ide, *haut = (rendu_maillage if M.q.get("maillage") else rendu)(M, [M.jambe("L", f), M.jambe("R", f)], cfg["matieres"], np.load(c.dossier(unite, vue) / "palette.npz"))
    np.savez_compressed(c.dossier(unite, sortie, vue) / f"jambes_{f:02d}.npz", im=im, id=ide, **({"haut": haut[0]} if haut else {}))


if __name__ == "__main__":
    from multiprocessing import Pool
    unite, sortie, poses = sys.argv[1:4]
    with Pool(c.ouvriers(12, .8)) as p:
        p.map(une, [(unite, v, sortie, int(f)) for v in c.VUES if v not in c.BASE for f in poses.split(",")], chunksize=1)
    print("JAMBES ok")
