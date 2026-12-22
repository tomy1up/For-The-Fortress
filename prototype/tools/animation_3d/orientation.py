"""Oriente les os d'un bras sur la peinture. python -X utf8 orientation.py UNITE VUE OS=x1,y1,x2,y2[,avant|arriere] [OS=…]
« avant » (vers l'œil) ou « arriere » : os vu en raccourci, sa longueur peinte est respectée exactement ; la profondeur s'en déduit.
Les points se lisent sur pose_VUE.png (articulations peintes : épaule, coude, poignet, bout du poing). Affiche les lignes « statique » à
copier dans unite.json : même angle à l'écran que le dessin, au plus près de l'attitude actuelle. Lancer « unite.py pose » avant et après."""
import sys

import numpy as np

import commun as c


def ajuste(f, x):
    """Moindres carrés amortis : x qui réduit le plus f(x)."""
    x, mu = np.array(x, float), 1e-2
    for _ in range(400):
        r = f(x)
        J = np.stack([(f(x + h) - r) / 1e-5 for h in np.eye(len(x)) * 1e-5], 1)
        dx = np.linalg.solve(J.T @ J + mu * np.eye(len(x)), -J.T @ r)
        if (f(x + dx) ** 2).sum() < (r ** 2).sum():
            x, mu = x + dx, max(mu / 3, 1e-9)
        else:
            mu *= 4
    return x


unite, vue = sys.argv[1:3]
v = c.charge(unite, vue)["vues"][vue]
Z = np.load(c.dossier(unite) / f"pose_{vue}.npz")
ech = np.load(c.dossier(unite, vue) / "pieces.npz")["ech"]
norme = lambda a: a / np.linalg.norm(a)
OS = [f"{t}.{s}" for t in ("bras", "avantbras", "main") for s in "LR"]
D = np.array([norme(np.array(v["statique"][o], float)) for o in OS])
V = np.array([Z["os2d"][list(Z["os"]).index(o)] for o in OS])
V = (V[:, 1] - V[:, 0]) / ech
long = lambda p: np.repeat([1, p[6], p[7]], 2)  # bras, avant-bras et main n'ont pas la même longueur
p = ajuste(lambda p: (long(p)[:, None] * (D @ p[:6].reshape(2, 3).T) - V).ravel(), [80, 0, 0, 0, 0, -80, .8, .7])
M, L = p[:6].reshape(2, 3), long(p)
for a in sys.argv[3:]:
    o, pts = a.split("=")
    pts, sens = pts.split(","), None
    if len(pts) == 5:
        sens = {"avant": 1, "arriere": -1}[pts.pop()]
    x1, y1, x2, y2 = [float(x) / 2 for x in pts]  # pose_VUE.png est à l'échelle 2
    but, i = np.array([x2 - x1, y2 - y1]), OS.index(o)
    taille = np.linalg.norm(but)

    def f(d):
        q = L[i] * M @ norme(d)
        return np.r_[(norme(q) - but / taille) * 20, min(np.linalg.norm(q) - taille, 0) / 25, (norme(d) - D[i]) * .8, np.linalg.norm(d) - 1]

    if sens is None:
        d = norme(ajuste(f, D[i]))
    else:  # part dans l'image, puis le reste de la longueur vers l'œil ou à l'opposé
        plat = np.linalg.pinv(M) @ (but / L[i])
        plat -= (plat @ Z["axes"][2]) * Z["axes"][2]
        d = norme(plat + sens * np.sqrt(max(1 - plat @ plat, 0)) * Z["axes"][2])
    q = L[i] * M @ d
    print(f'"{o}": [{d[0]:.2f}, {d[1]:.2f}, {d[2]:.2f}]   longueur à l\'écran {np.linalg.norm(q):.0f} px, peinte {taille:.0f} px')
