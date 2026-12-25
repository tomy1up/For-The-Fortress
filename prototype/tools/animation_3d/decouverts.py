"""Parties cachées qui se découvrent pendant la marche : bras coupé net, moignon, ergot noir. python decouverts.py UNITE SORTIE [NOMBRE]
Une pièce ne montre au repos qu'une partie d'elle-même ; le reste est inventé par decoupe.py et s'arrête à quelques pixels.
Quand elle balance, ce bout sort de sous sa voisine. Mesure, pour chaque pièce rigide, dans la pose la pire :
- bord : longueur du bord inventé qui donne sur le vide (px de l'image de 1024) ; au-delà de 12, à regarder ;
- surface : partie inventée qui se voit, sur le vide ou devant une voisine ; grande, elle est à regarder aussi.
Écrit SORTIE/decouverts.png : peinture, pose la pire, la même avec la partie inventée en rose."""
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor
from multiprocessing import Pool

import numpy as np

import commun as c

SEUIL = 12


def places(a):
    r = subprocess.run([str(c.BLENDER), "-b", "--factory-startup", "--python-exit-code", "1", "--python", "b_places.py", "--", *a], cwd=str(c.ICI),
                       capture_output=True, text=True, encoding="utf-8", errors="replace", creationflags=0x08000000)
    if "PLACES" not in r.stdout:
        sys.exit(f"{a} : {(r.stdout + r.stderr)[-600:]}")


def numeros(f):
    ide = c.lire(f)
    return np.where(ide[..., 3] > 127, np.round(ide[..., 0] / 15.).astype(int), 0)


def masques(unite, vue):
    """Par pièce : trois points de calage, partie inventée, son bord, place dans les 48 poses."""
    cv = c.cv()
    Z = np.load(c.dossier(unite) / f"places_{vue}.npz")
    fixe = numeros(c.dossier(unite, "fixe", vue) / "id_01.png")
    M = {}
    for p in [k for k in Z.files if "|" not in k]:
        q = c.lire(c.dossier(unite, vue) / "pieces" / f"{p}.png")
        H, L = q.shape[:2]
        x0 = Z[p + "|0"][:3].astype(np.float32)
        m = cv.warpAffine((q[..., 3] > 127).astype(np.uint8) * 255, cv.getAffineTransform(np.float32([[0, 0], [L, 0], [L, H]]), x0), (c.RES, c.RES)) > 127
        vu = fixe == c.NOMS.index(p) + 1
        cache = m & ((c.distance(vu) if vu.any() else 99.) > 5)
        M[p] = x0, cache, cache & (c.profondeur(m) <= 3), Z[p]
    return M


def pose(unite, sortie, vue, i, decale):
    d = c.dossier(unite, sortie, vue)
    return numeros(d / f"id_{i:02d}.png"), np.roll(c.lire(d / f"image_{i:02d}.png"), -decale, 1)


def une(a):
    unite, sortie, vue = a
    cv = c.cv()
    M = masques(unite, vue)
    decale = c.charge(unite, vue)["vues"][vue].get("decale", 0)
    R = {p: [] for p in M}
    for i in range(1, 49):
        n, im = pose(unite, sortie, vue, i, decale)
        vide = c.dilate(im[..., 3] < 128, 9)
        for p, (x0, cache, bord, X) in M.items():
            A = cv.getAffineTransform(x0, X[i - 1][:3].astype(np.float32))
            suit = lambda m: (cv.warpAffine(m.astype(np.uint8) * 255, A, (c.RES, c.RES)) > 127) & (n == c.NOMS.index(p) + 1)
            R[p].append((int((suit(bord) & vide).sum() / 3), int(suit(cache).sum())))
    return [(max(r), vue, p, 1 + r.index(max(r)), sum(x[0] > SEUIL for x in r), max(x[1] for x in r)) for p, r in R.items()]


def vignette(unite, sortie, t):
    cv = c.cv()
    (bord, surface), vue, p, i = t[:4]
    x0, cache, _, X = masques(unite, vue)[p]
    n, im = pose(unite, sortie, vue, i, c.charge(unite, vue)["vues"][vue].get("decale", 0))
    A = cv.getAffineTransform(x0, X[i - 1][:3].astype(np.float32))
    e = (cv.warpAffine(cache.astype(np.uint8) * 255, A, (c.RES, c.RES)) > 127) & (n == c.NOMS.index(p) + 1)
    ys, xs = np.nonzero(e if e.any() else im[..., 3] > 127)
    x, y = xs.mean(), ys.mean()
    fx, fy = cv.invertAffineTransform(A) @ [x, y, 1]

    def cadre(a, x, y):
        x, y = int(np.clip(x - 65, 0, c.RES - 130)), int(np.clip(y - 65, 0, c.RES - 130))
        z = cv.resize(a[y:y + 130, x:x + 130], (300, 300), interpolation=cv.INTER_CUBIC)
        return z[:, ::-1].copy() if vue in c.BASE else z

    def vis(a):
        k = a[..., 3:].astype(np.float32) / 255
        return (a[..., 2::-1] * k + np.array([74, 98, 86]) * (1 - k)).clip(0, 255).astype(np.uint8)

    a = vis(im)
    rose = a.copy()
    rose[e] = (.4 * rose[e] + .6 * np.array([255, 0, 255])).astype(np.uint8)
    g = np.hstack([cadre(vis(c.lire(c.dossier(unite, "fixe", vue) / "image_01.png")), fx, fy), cadre(a, x, y), cadre(rose, x, y)])
    cv.putText(g, f"{vue} {p} pose {i} : bord {bord}, surface {surface}", (4, 16), 0, .5, (0, 255, 255), 1)
    return cv.copyMakeBorder(g, 2, 2, 2, 2, cv.BORDER_CONSTANT)


if __name__ == "__main__":
    unite, sortie = sys.argv[1:3]
    nombre = int(sys.argv[3]) if len(sys.argv) > 3 else 12
    with ThreadPoolExecutor(4) as e:
        list(e.map(places, [(unite, v) for v in c.VUES]))
    with Pool(c.ouvriers(4, 1)) as P:
        T = sorted((t for L in P.map(une, [(unite, sortie, v) for v in c.VUES]) for t in L), reverse=True)
    for (bord, _), vue, p, i, poses, surface in T[:nombre]:
        print(f"{'A REGARDER' if bord > SEUIL else '          '} {vue} {p:9s} bord {bord:3d} px, pose {i:2d}, {poses:2d} poses au-delà de {SEUIL} | surface {surface} px")
    G = [vignette(unite, sortie, t) for t in T[:nombre]]
    G += [np.zeros_like(G[0])] * (len(G) % 2)
    c.cv().imwrite(str(c.dossier(unite, sortie) / "decouverts.png"), np.vstack([np.hstack(G[k:k + 2]) for k in range(0, len(G), 2)]))
    print(f"DECOUVERTS a_regarder={sum(t[0][0] > SEUIL for t in T)} ; à regarder : {c.dossier(unite, sortie) / 'decouverts.png'}")
