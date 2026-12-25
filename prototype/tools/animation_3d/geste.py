"""Chute d'une unité, jouée une seule fois à partir d'une pose de marche. Guide : design/Guide_animation_unites.md, « Chute ».
python geste.py UNITE SORTIE [IMAGES|tout] [VUES]   ex. : python geste.py enemy.horde.warrior chute 1,8,16,24,32,48 se,sw

Vu de face, le personnage tombe en arrière ; vu de dos, il tombe en avant : la peinture montre alors toujours le côté du corps que l'œil verrait.
Le squelette des jambes est posé en 3D ; le tronc, la tête, les bras et l'arme suivent par rotation autour de leurs articulations.
Autre départ : SORTIE_24 part de la pose de marche 24 et rejoint la chute de SORTIE à l'image RACCORD. Rendre les images 1 à RACCORD - 1.
Blender importe aussi ce fichier (numpy seul)."""
import math
import re
import subprocess
import sys
import tempfile

import numpy as np

import commun as c
import jambes

IMAGES, CADENCE = 48, 60
DEPART = 13  # pose de marche de départ, dans le jeu ; les vues retournées partent de la même
RACCORD = 25  # image à partir de laquelle un autre départ est identique à la chute principale


def courbe(cles, t):
    """Courbe douce passant par les clés (temps, valeur), sans dépassement."""
    x, y = np.array(cles, float).T
    if t <= x[0] or t >= x[-1]:
        return y[0] if t <= x[0] else y[-1]
    h, d = np.diff(x), np.diff(y) / np.diff(x)
    m = np.zeros(len(x))
    for i in range(1, len(x) - 1):
        if d[i - 1] * d[i] > 0:
            m[i] = 3 * (h[i - 1] + h[i]) / ((2 * h[i] + h[i - 1]) / d[i - 1] + (h[i] + 2 * h[i - 1]) / d[i])
    i = int(np.searchsorted(x, t, "right") - 1)
    u = (t - x[i]) / h[i]
    return (2*u**3 - 3*u**2 + 1) * y[i] + (u**3 - 2*u**2 + u) * h[i] * m[i] + (3*u**2 - 2*u**3) * y[i+1] + (u**3 - u**2) * h[i] * m[i+1]


# Clés (seconde, valeur). « tronc » : inclinaison en degrés, vers l'avant si positive. « haut », « avance » : bassin, en unités de 60 px.
# « pied » : place finale [avance, écart, hauteur, inclinaison du pied] de la jambe proche (R) et lointaine (L), et part du trajet accomplie.
# Bras : degrés ajoutés à l'écran, sens des aiguilles d'une montre, dans le repère de travail (regard à droite).
CHUTES = {
    "se": {
        "tronc": [(0, 0), (.06, -7), (.18, -24), (.34, -72), (.42, -93), (.49, -86), (.56, -90)],
        "haut": [(0, 0), (.08, -.12), (.2, -.8), (.36, -2.5), (.42, -2.62), (.48, -2.5), (.55, -2.6)],
        "avance": [(0, 0), (.08, -.15), (.2, -.6), (.36, -1.2), (.5, -1.35)],
        "tete": [(0, 0), (.08, 9), (.3, 14), (.42, 6), (.47, -9), (.56, -3)],
        "bras.R": [(0, 0), (.1, -12), (.32, -42), (.44, -30), (.56, -24)], "avant.R": [(0, 0), (.12, -10), (.34, -30), (.5, 0), (.6, 4)],
        "main.R": [(0, 0), (.3, 22), (.5, 14)],
        "bras.L": [(0, 0), (.1, -14), (.32, -46), (.44, -14), (.56, -6)], "avant.L": [(0, 0), (.12, 2), (.34, 12), (.5, 6), (.6, 4)],
        "main.L": [(0, 0), (.3, -8), (.5, 8)],
        "pied": {"R": (1.0, .75, .42, 48), "L": (.3, -.85, .5, 20)}, "trajet": [(0, 0), (.14, .05), (.36, .85), (.46, 1)],
        "leve": [(0, 0), (.16, 0), (.33, .55), (.44, 0), (.48, .10), (.54, 0)],
    },
    "ne": {
        "tronc": [(0, 0), (.06, 6), (.2, 14), (.27, 24), (.38, 66), (.45, 92), (.52, 87), (.58, 90)],
        "haut": [(0, 0), (.08, -.2), (.2, -1.8), (.27, -2.0), (.42, -2.75), (.46, -2.9), (.52, -2.82), (.58, -2.9)],
        "avance": [(0, 0), (.1, .05), (.22, .1), (.44, .6), (.55, .7)],
        "tete": [(0, 0), (.1, 8), (.34, -12), (.45, 8), (.56, 2)],
        "bras.R": [(0, 0), (.12, -8), (.36, -44), (.48, -58), (.58, -54)], "avant.R": [(0, 0), (.2, -8), (.4, 5), (.55, 24)],
        "main.R": [(0, 0), (.25, 0), (.5, 60), (.58, 55)],
        "bras.L": [(0, 0), (.12, -8), (.36, -40), (.48, -56), (.58, -52)], "avant.L": [(0, 0), (.2, -8), (.4, -14), (.55, -4)],
        "main.L": [(0, 0), (.3, -6), (.5, 6)],
        "pied": {"R": (-1.65, .7, .42, -125), "L": (-1.4, -.75, .42, -130)}, "trajet": [(0, 0), (.06, .05), (.24, .72), (.46, 1)],
        "leve": [(0, 0), (.44, 0), (.49, .14), (.56, 0)],
    },
    # vues retournées : l'arme est au bras lointain ; elle finit couchée elle aussi
    "sw": {
        "bras.L": [(0, 0), (.1, -8), (.3, -20), (.44, 14), (.56, 24)], "avant.L": [(0, 0), (.12, -4), (.34, -4), (.5, 46), (.6, 50)],
        "main.L": [(0, 0), (.3, 10), (.5, 64), (.58, 58)],
    },
    "nw": {
        "bras.R": [(0, 0), (.12, -10), (.36, -66), (.48, -112), (.58, -106)],
        "avant.L": [(0, 0), (.2, -6), (.4, -18), (.55, -22)], "main.L": [(0, 0), (.3, -10), (.5, -50), (.58, -46)],
    },
}


def pose(sortie):
    m = re.search(r"_(\d\d)$", sortie)
    return int(m[1]) if m else DEPART


def depart(vue, p=DEPART):
    return (p - 1 + c.POSES // 2) % c.POSES + 1 if vue in c.BASE else p


class Chute:
    def __init__(s, unite, vue, sortie=""):
        cfg = c.charge(unite)
        s.b = c.base(vue)
        s.M = jambes.Marche(cfg, unite, s.b)
        s.C = c.fusion(c.fusion(c.fusion(CHUTES[s.b], CHUTES[vue]), cfg.get("chute", {}).get(s.b, {})), cfg.get("chute", {}).get(vue, {}))
        s.p0 = depart(vue, pose(sortie))
        s.J0 = [{k: s.M.jambe(k, p) for k in "RL"} for p in (s.p0, depart(vue))]
        s.sol = lambda f, y: s.M.kF * f + s.M.kS * y  # pente du plateau

    def t(s, i):
        return (i - 1) / CADENCE

    def v(s, nom, i):
        return float(courbe(s.C[nom], s.t(i)))

    def part(s, i):
        """0 à la première image d'un autre départ, 1 quand il a rejoint la chute principale."""
        t = min((i - 1) / (RACCORD - 1), 1)
        return t * t * (3 - 2 * t)

    def j0(s, k, i):
        a, b = s.J0[0][k], s.J0[1][k]
        return {n: a[n] + (b[n] - a[n]) * s.part(i) for n in ("H", "K", "A", "av", "th", "pli")} if s.J0[0] is not s.J0[1] else a

    def H0(s, i):
        return (s.j0("R", i)["H"] + s.j0("L", i)["H"]) / 2

    def bassin(s, i):
        H0 = s.H0(i)
        P = H0 + [s.v("avance", i), 0, s.v("haut", i)]
        P[2] += s.sol(P[0] - H0[0], 0)
        return P

    def tronc(s, i):
        """Bassin à l'écran au départ et à l'image i, rotation et raccourci du tronc."""
        a = math.radians(s.v("tronc", i))
        d = np.array([math.sin(a), 0, math.cos(a) + s.M.kF * math.sin(a)])
        p, q = [np.array([x @ s.M.r, -(x @ s.M.u)]) for x in (np.array([0, 0, 1.]), d)]
        an = math.atan2(q[1], q[0]) - math.atan2(p[1], p[0])
        return s.M.ecran(s.H0(i)), s.M.ecran(s.bassin(i)), (an + math.pi) % (2 * math.pi) - math.pi, np.linalg.norm(q) / np.linalg.norm(p)

    def jambe(s, k, i):
        if i <= 1:
            return s.J0[0][k]
        j, q = s.j0(k, i), s.M.q
        f, y, u, th = s.C["pied"][k]
        w = s.v("trajet", i)
        A0 = j["A"] - [0, 0, s.sol(*j["A"][:2])]
        A = A0 + (np.array([f, y, u]) - A0) * w + [0, 0, s.v("leve", i)]
        A[2] += s.sol(*A[:2])
        H = j["H"] + s.bassin(i) - s.H0(i)
        L1, L2 = q["cuisse"], q["tibia"]
        e = A - H
        d = np.linalg.norm(e)
        e /= d
        if d > .985 * (L1 + L2):
            d = .985 * (L1 + L2)
            A = H + e * d
        a = math.radians(s.v("tronc", i))
        g = np.array([math.cos(a), 0, abs(math.sin(a))]) if s.b == "se" else np.array([1., 0, -.6 * math.sin(a)])
        g = g + [0, (1 if k == "R" else -1) * q["genou_ext"], 0]
        g = g - e * (g @ e)
        g /= np.linalg.norm(g)
        a1 = (L1**2 - L2**2 + d**2) / (2 * d)
        return dict(H=H, K=H + e * a1 + g * math.sqrt(max(L1**2 - a1**2, 0)), A=A, av=j["av"], th=j["th"] + (math.radians(th) - j["th"]) * w, pli=j["pli"] * (1 - w), g=g, cote=k)

    def pieces(s, i, XY, xy, S2, attaches):
        """Pièces du haut du corps à l'image i. XY : leur place dans la pose de marche ; xy : dans la peinture ; S2 : os dans la peinture."""
        rot = lambda a: np.array([[math.cos(a), -math.sin(a)], [math.sin(a), math.cos(a)]])

        def lieu(p, q):  # point de la peinture, retrouvé dans la pose de marche
            G = np.c_[xy[p], np.ones(len(xy[p]))]
            return np.r_[q, 1.] @ np.linalg.lstsq(G, XY[p], rcond=None)[0]

        P0, P1, an, k = s.tronc(i)
        axe = S2["poitrine"][1] - S2["hanches"][0]
        axe = axe / np.linalg.norm(axe)
        T = rot(an) @ (np.eye(2) + (max(k, .9) - 1) * np.outer(axe, axe))
        corps = lambda X: (X - P0) @ T.T + P1
        r = {}
        for p in ("buste", "cape"):
            if p in XY:
                r[p] = corps(XY[p])
        if "jupe" in XY:  # la ceinture suit le tronc, l'ourlet se couche sur les cuisses
            X = XY["jupe"]
            t = np.clip((X[:, 1] - X[:, 1].min()) / np.ptp(X[:, 1]), 0, 1)
            dirs = []
            for J in ([s.j0(z, i) for z in "RL"], [s.jambe(z, i) for z in "RL"]):
                v = sum(s.M.ecran(j["K"]) - s.M.ecran(j["H"]) for j in J)
                dirs.append(math.atan2(v[1], v[0]))
            de = (dirs[1] - dirs[0] - an + math.pi) % (2 * math.pi) - math.pi
            de = np.clip(de, -1.1, 1.1) * .45 * t * t * (3 - 2 * t)
            O = np.array([X[:, 0].mean(), X[:, 1].min() + .15 * np.ptp(X[:, 1])])
            Y = X - O
            r["jupe"] = corps(O + np.stack([Y[:, 0] * np.cos(de) - Y[:, 1] * np.sin(de), Y[:, 0] * np.sin(de) + Y[:, 1] * np.cos(de)], -1))
        if "tete" in XY:
            O = lieu("tete", S2["tete"][0])
            r["tete"] = (XY["tete"] - O) @ rot(an + math.radians(s.v("tete", i))).T + corps(O)
        for z in "LR":
            b, a, m = "bras." + z, "avant." + z, "main." + z
            tenus = [p for p, main in attaches.items() if main == m and p in XY]
            cour, pt = an, None
            for p, os_, nom in ((b, b, b), (a, "avantbras." + z, a), (m, "main." + z, m)):
                src = p if p in XY else next((x for x in (a, m, b) if x in XY), None)
                if src is None:
                    continue
                O = lieu(src, S2[os_][0])
                pt = corps(O) if pt is None else pt + (O - O_av) @ rot(cour).T
                cour, O_av = cour + math.radians(s.v(nom, i)), O
                for x in [p] + (tenus if p == m else []):
                    if x in XY:
                        r[x] = (XY[x] - O) @ rot(cour).T + pt
        return r


def une(a):
    unite, vue, sortie, i = a
    cfg = c.charge(unite)
    C = Chute(unite, vue, sortie)
    im, ide = jambes.rendu(C.M, [C.jambe("L", i), C.jambe("R", i)], cfg["matieres"], np.load(c.dossier(unite, c.base(vue)) / "palette.npz"))
    np.savez_compressed(c.dossier(unite, sortie, vue) / f"jambes_{i:02d}.npz", im=im, id=ide)


if __name__ == "__main__":
    from multiprocessing import Pool
    unite, sortie = sys.argv[1:3]
    images = sys.argv[3] if len(sys.argv) > 3 and sys.argv[3] != "tout" else ",".join(map(str, range(1, IMAGES + 1 if pose(sortie) == DEPART else RACCORD)))
    vues = sys.argv[4].split(",") if len(sys.argv) > 4 else c.VUES
    if sortie in ("marche", "genou", "fixe"):
        raise SystemExit("choisir un autre nom de sortie : ce dossier est celui de la marche")
    for v in vues:
        for f in c.dossier(unite, sortie, v).glob("*"):
            f.unlink()
    n = [int(x) for x in images.split(",")]
    journaux = [tempfile.TemporaryFile() for _ in vues]  # pas de tube : plein, il bloquerait Blender jusqu'à la fin des jambes
    faits = [subprocess.Popen([str(c.BLENDER), "-b", "--factory-startup", "--python-exit-code", "1", "--python", "b_corps.py", "--", unite, v, sortie, "chute:" + images],
                              cwd=c.ICI, stdout=j, stderr=subprocess.STDOUT, creationflags=getattr(subprocess, "CREATE_NO_WINDOW", 0)) for v, j in zip(vues, journaux)]
    with Pool(c.ouvriers(8, .8)) as p:
        p.map(une, [(unite, v, sortie, i) for v in vues for i in n], chunksize=1)
    for p, j in zip(faits, journaux):
        p.wait()
        j.seek(0)
        t = j.read().decode("utf-8", "replace")
        if p.returncode or "Traceback" in t:
            raise SystemExit("ECHEC Blender\n" + t[-2500:])
    r = subprocess.run([sys.executable, "-X", "utf8", "assemble.py", unite, sortie, "chute", *vues], cwd=c.ICI, capture_output=True, text=True, encoding="utf-8")
    if r.returncode:
        raise SystemExit(r.stderr[-2500:])
    print("CHUTE", len(n), "images par vue")
