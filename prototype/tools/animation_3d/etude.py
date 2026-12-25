"""Examiner une marche de près, à côté de la peinture. python etude.py UNITE OUTIL ... (images dans etude/ du dossier de travail)
  grand SORTIE VUE 1,13,25,37          peinture puis poses, même échelle, en grand -> grand_VUE.png
  zoom SORTIE vue,pose,x,y,cote ...    gros plans, repère du rendu à l'endroit ; pose 0 : la peinture -> zoom.png
  trous SORTIE                         fond visible enfermé dans la silhouette et absent de la peinture
  mouvement SORTIE                     amplitude et plus grand pas du bouclier et de l'arme
  centre SORTIE                        milieu des pieds contre milieu de la jupe, en moyenne sur le cycle"""
import sys
from multiprocessing import Pool

import numpy as np
from PIL import Image

import commun as c

FOND = (205, 205, 190, 255)


def peinte(u, v):
    """Peinture à l'échelle et à la place du rendu, à l'endroit."""
    pl = c.charge(u, v)["vues"][v]["place"]
    p = Image.fromarray(c.peinture(u, v))
    q = Image.new("RGBA", (c.RES, c.RES))
    q.paste(p.resize([round(k * pl["ech"]) for k in p.size], Image.LANCZOS), [round(t) for t in pl["tr"]])
    return q.transpose(Image.FLIP_LEFT_RIGHT) if v in c.BASE else q


def pose(u, sortie, v, f):
    """Pose f du cycle du jeu, à l'endroit : les vues retournées sont décalées d'un demi-cycle au rendu."""
    if not f:
        return peinte(u, v)
    f = (f - 1 + c.POSES // 2) % c.POSES + 1 if v in c.BASE else f
    i = Image.open(c.dossier(u, sortie, v) / f"image_{f:02d}.png").convert("RGBA")
    return i.transpose(Image.FLIP_LEFT_RIGHT) if v in c.BASE else i


def sur_fond(i):
    g = Image.new("RGBA", i.size, FOND)
    g.alpha_composite(i)
    return g.convert("RGB")


def grand(u, sortie, v, poses="1,13,25,37"):
    L = [0] + [int(p) for p in poses.split(",")]
    W = Image.new("RGB", (620 * len(L), 700))
    for k, f in enumerate(L):
        W.paste(sur_fond(pose(u, sortie, v, f)).crop((202, 160, 822, 860)), (620 * k, 0))
    W.save(c.dossier(u, "etude") / f"grand_{v}.png")


def zoom(u, sortie, *demandes):
    n = min(5, len(demandes))
    W = Image.new("RGB", (505 * n, 505 * ((len(demandes) + n - 1) // n)), "white")
    for k, d in enumerate(demandes):
        v, f, x, y, l = d.split(",")
        x, y, l = int(x), int(y), int(l)
        W.paste(sur_fond(pose(u, sortie, v, int(f))).crop((x, y, x + l, y + l)).resize((500, 500), Image.LANCZOS), (505 * (k % n), 505 * (k // n)))
    W.save(c.dossier(u, "etude") / "zoom.png")


def numeros(u, sortie, v, f):
    i = c.lire(c.dossier(u, sortie, v) / f"id_{f:02d}.png")
    return np.where(i[..., 3] > 127, np.round(i[..., 0] / 15.).astype(int), 0)


def jours(al, bas=690):
    cv = c.cv()
    f = cv.morphologyEx(al.astype(np.uint8), cv.MORPH_CLOSE, c.disque(41)) > 0
    j = f & ~al
    j[bas:] = False
    j = cv.morphologyEx(j.astype(np.uint8), cv.MORPH_OPEN, np.ones((5, 5)))
    n, _, st, ce = cv.connectedComponentsWithStats(j)
    return [(int(st[i, 4]), int(ce[i][0]), int(ce[i][1])) for i in range(1, n) if st[i, 4] > 250]


def trous_vue(a):
    u, sortie, v = a
    L = [f"{v} peinture (surface, x, y) : {sorted(jours(np.array(peinte(u, v))[..., 3] > 127), reverse=True)[:6]}"]
    T = {}
    for f in range(1, c.POSES + 1):
        for s, x, y in jours(np.array(pose(u, sortie, v, f))[..., 3] > 127):
            T.setdefault((x // 50, y // 50), []).append((s, f, x, y))
    for q in sorted(T.values(), key=lambda q: -max(q)[0]):
        L.append(f"   {len(q)} poses, le plus grand {max(q)[0]} px, pose {max(q)[1]}, en {max(q)[2:]}")
    return "\n".join(L)


def mouvement_vue(a):
    u, sortie, v = a
    L, P = [], {"bouclier": [], "arme": []}
    for f in range(1, c.POSES + 1):
        d = numeros(u, sortie, v, f)
        for p in P:
            y, x = np.nonzero(d == c.NOMS.index(p) + 1)
            if len(x) > 300:
                w = np.linalg.svd(np.c_[x - x.mean(), y - y.mean()][::7], full_matrices=False)[2][0]
                w = w * np.sign(w[1] if p == "bouclier" else w[0])
                P[p].append((x.mean(), y.mean(), np.degrees(np.arctan2(w[1], w[0]))))
    for p, q in P.items():
        if len(q) > 1:
            q = np.array(q)
            d = np.diff(np.r_[q, q[:1]], axis=0)
            L.append(f"{v} {p} : {len(q)} poses, amplitude {np.ptp(q[:, :2], 0).round(1)} px, inclinaison ±{np.ptp(q[:, 2]) / 2:.1f}°, plus grand pas {np.hypot(d[:, 0], d[:, 1]).max():.2f} px et {np.abs(d[:, 2]).max():.2f}°")
    return "\n".join(L)


def centre_vue(a):
    u, sortie, v = a
    E, dx = [], c.charge(u, v)["vues"][v].get("decale") or 0  # l'image d'identité précède le recentrage
    for f in range(1, c.POSES + 1, 3):
        i = c.lire(c.dossier(u, sortie, v) / f"image_{f:02d}.png")[..., 3] > 127
        y, x = np.nonzero(i)
        xp, xj = c.x_pieds(u, sortie, v, f, c.lire(c.dossier(u, sortie, v) / f"id_{f:02d}.png"), i), np.nonzero(numeros(u, sortie, v, f) == c.NOMS.index("jupe") + 1)[1]
        if c.charge(u, v)["vues"][v].get("cape_devant"):  # de dos, la cape cache la jupe : milieu des hanches, lu sur la silhouette sous les bras
            r = (y > y.max() - .36 * np.ptp(y)) & (y < y.max() - .26 * np.ptp(y))
            xj, dx = x[r], 0
        E.append((xp.min() + xp.max()) / 2 - (np.percentile(xj, 2) + np.percentile(xj, 98)) / 2 - dx)
    return f"{v} : pieds {np.mean(E):+.1f} px du milieu de la jupe (repère de travail), decale actuel {c.charge(u, v)['vues'][v].get('decale')}"


if __name__ == "__main__":
    unite, outil, *reste = sys.argv[1:]
    if outil in ("grand", "zoom"):
        globals()[outil](unite, *reste)
    else:
        with Pool(4) as p:
            print("\n".join(p.map(globals()[outil + "_vue"], [(unite, reste[0], v) for v in c.VUES])))
