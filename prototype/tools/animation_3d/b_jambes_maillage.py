"""Jambes prises dans le modèle de Tripo : chaque segment (cuisse, tibia, pied) devient une grille de distances signées dans son propre repère.
blender -b --factory-startup --python b_jambes_maillage.py -- UNITE SOURCE.glb
Les articulations des jambes, en coordonnées du modèle importé (Z vers le haut, regard vers -Y), sont dans unite.json, « jambes_maillage ».
« miroir » : "L" prend la jambe gauche pour les deux côtés (la droite en miroir), utile quand l'autre est raccourcie par la pose.
Les faces qui n'ont pas une teinte de jambe (tunique, tabard) sont écartées ; « revers » donne la clarté au-dessus de laquelle c'est le revers.
jambes.py porte ensuite ces grilles sur la marche habituelle, à la place des volumes dessinés : même peinture, mêmes contrôles."""
import math
import os
import sys

import bpy
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import commun as c

unite, origine = sys.argv[sys.argv.index("--") + 1:][:2]
cfg = c.charge(unite)["jambes_maillage"]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=origine)
sc = bpy.context.scene
mailles = [o for o in sc.objects if o.type == "MESH"]
for o in sc.objects:
    o.select_set(o in mailles)
bpy.context.view_layer.objects.active = mailles[0]
if len(mailles) > 1:
    bpy.ops.object.join()
corps = bpy.context.view_layer.objects.active
corps.parent = None
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
me = corps.data
me.calc_loop_triangles()
V = np.array([tuple(v.co) for v in me.vertices])
sol = V[:, 2].min()
# teinte de chaque triangle, lue dans la texture au milieu de la face
mat = next(m for m in me.materials if m and m.use_nodes)
bs = next(q for q in mat.node_tree.nodes if q.type == "BSDF_PRINCIPLED")
img = next(q for q in mat.node_tree.nodes if q.type == "TEX_IMAGE" and any(l.to_node == bs and l.to_socket.name == "Base Color" for l in q.outputs[0].links)).image
if img.size[0] > 2048:
    img.scale(2048, 2048)
W_, H_ = img.size
px = np.array(img.pixels[:], np.float32).reshape(H_, W_, 4)[..., :3]
uv = np.empty(len(me.loops) * 2, np.float32)
me.uv_layers.active.data.foreach_get("uv", uv)
uv = uv.reshape(-1, 2)
TRI = np.array([lt.vertices[:] for lt in me.loop_triangles])
L_ = np.array([lt.loops[:] for lt in me.loop_triangles])
c2 = uv[L_].mean(1) % 1
C = px[np.clip((c2[:, 1] * H_).astype(int), 0, H_ - 1), np.clip((c2[:, 0] * W_).astype(int), 0, W_ - 1)]
r_, v_, b_ = C.T
brun = (r_ > v_ * 1.15) & (v_ > b_ * 1.05) & (r_ - b_ > .06) & (r_ < .75)  # pantalon, botte, revers ; ni bleu, ni gris, ni peau, ni or
clair = brun & (r_ > cfg.get("revers", .36))
print("FACES", len(TRI), "jambe", int(brun.sum()), "revers", int(clair.sum()))
centre = V[TRI].mean(1)
sommets = [tuple(x) for x in V]
n = cfg.get("resolution", 56)
J = {k: np.array(v, float) for k, v in cfg["points"].items()}
avant = np.array(cfg.get("avant", [0, -1, 0]), float)
unit = lambda v: v / np.linalg.norm(v)


def plus_grand(garde):
    """Le plus grand morceau d'un seul tenant : sans les éclats de même teinte posés ailleurs (reflets du pantalon)."""
    f = np.nonzero(garde)[0]
    _, soude = np.unique(np.round(V[TRI[f].ravel()] / 1e-5).astype(np.int64), axis=0, return_inverse=True)  # sommets doublés aux coutures de la texture
    soude = soude.reshape(-1, 3)
    pere = list(range(soude.max() + 1))

    def racine(i):
        while pere[i] != i:
            pere[i] = pere[pere[i]]
            i = pere[i]
        return i

    for a, b, d in soude.tolist():
        pere[racine(b)] = pere[racine(d)] = racine(a)
    g = np.array([racine(i) for i in soude[:, 0].tolist()])
    out = np.zeros(len(garde), bool)
    out[f[g == np.bincount(g).argmax()]] = True
    return out


def distances(P, garde):
    """Distance signée au maillage : négative dedans, d'après la normale de la face la plus proche."""
    arbre, cl = BVHTree.FromPolygons(sommets, TRI[garde].tolist()), revers[garde]
    d, e = np.empty(len(P), np.float32), np.empty(len(P), np.uint8)
    for i, p in enumerate(P):
        loc, nor, k, dist = arbre.find_nearest(Vector(p))
        d[i] = dist if (Vector(p) - loc).dot(nor) >= 0 else -dist
        e[i] = cl[k]
    return d, e


def repere(axe, devant):
    a = unit(axe)
    f = unit(devant - a * (devant @ a))
    return a, f, np.cross(a, f)


out = {"sol": sol}
for s, sg in (("R", -1), ("L", 1)):  # côté droit du personnage vers -X
    if cfg.get("miroir") and cfg["miroir"] != s:
        continue
    H, K, A, T = J["hanche." + s], J["genou." + s], J["cheville." + s], J["orteil." + s]
    milieu = cfg.get("milieu", 0.)
    Lc, Lt = np.linalg.norm(K - H), np.linalg.norm(A - K)
    rayon = cfg.get("rayon", .55) * Lc  # au-delà, ce n'est plus la jambe (tunique, cape, autre jambe)
    # tibia : tige et revers, sans le pantalon ; la cuisse, ouverte sous la tunique dans le modèle, est un volume de jambes.py
    a, b, haut, bas = K, A, cfg.get("haut_tibia", -.6), cfg.get("bas_tibia", 1.)
    ax, fr, co = repere(b - a, avant)
    revers = plus_grand(clair & (np.linalg.norm(centre - K, axis=1) < rayon * 1.3))
    pantalon = ~revers & ((centre - K) @ ax < cfg.get("sous_revers", .45) * Lt)
    pres = np.linalg.norm(centre - (K + A) / 2, axis=1) < Lt * 1.6
    L = np.linalg.norm(b - a)
    u = np.linspace(-.7, 1.2, n)
    w = np.linspace(-rayon, rayon, n)
    U, X, Y = np.meshgrid(u, w, w, indexing="ij")
    P = a + U.reshape(-1, 1) * L * ax + X.reshape(-1, 1) * fr + Y.reshape(-1, 1) * co
    d, e = distances(P, brun & pres & ~pantalon)
    out[f"tibia.{s}|e"] = e.reshape(n, n, n)
    # bornes du segment : tranches en haut et en bas, cylindre autour de l'os, côté du personnage
    z = U.ravel() * L
    # bord supérieur du revers : plan ajusté sur ses faces les plus hautes, tout autour de l'os ; au-dessus, le modèle est ouvert
    q = centre[revers] - K
    qz, qx, qy = q @ ax, q @ fr, q @ co
    tour = (np.degrees(np.arctan2(qy, qx)) // 20).astype(int)
    bord = np.array([[*(g := np.nonzero(tour == k)[0])[[qz[g].argmin()]], ] for k in np.unique(tour)]).ravel()
    plan = np.linalg.lstsq(np.stack([qx[bord], qy[bord], np.ones(len(bord))], -1), qz[bord], rcond=None)[0]
    print("REVERS bord", np.round(plan, 3).tolist(), "ecart", round(float(np.abs(np.stack([qx[bord], qy[bord], np.ones(len(bord))], -1) @ plan - qz[bord]).max()), 3))
    dessus = X.ravel() * plan[0] + Y.ravel() * plan[1] + plan[2] + cfg.get("rabat", .004) - z
    borne = np.maximum.reduce([dessus, haut * L - z, z - bas * L, np.hypot(X.ravel(), Y.ravel()) - rayon * .92, -sg * (P[:, 0] - milieu)])
    out["tibia." + s] = np.maximum(d, borne).reshape(n, n, n)
    out[f"tibia.{s}|b"] = np.array([u[0], u[-1], w[0], w[-1], L])
    # pied : origine sous la cheville, au niveau de la semelle ; avant vers les orteils, à plat
    pf = unit(np.r_[(T - A)[:2], 0])
    ph = np.array([0, 0, 1.])
    ps = np.cross(pf, ph)
    O = np.array([A[0], A[1], sol])
    lp = (T - A) @ pf
    x = np.linspace(-.7 * lp, 1.35 * lp, n)
    y = np.linspace(-.55 * lp, .55 * lp, n)
    zz = np.linspace(-.05 * lp, A[2] - sol + .35 * Lt, n)
    X, Y, Z = np.meshgrid(x, y, zz, indexing="ij")
    P = O + X.reshape(-1, 1) * pf + Y.reshape(-1, 1) * ps + Z.reshape(-1, 1) * ph
    d, _ = distances(P, brun & pres & ~pantalon)
    borne = np.maximum.reduce([Z.ravel() - (A[2] - sol) * cfg.get("haut_pied", 1.15), -sg * (P[:, 0] - milieu)])
    out["pied." + s] = np.maximum(d, borne).reshape(n, n, n)
    out[f"pied.{s}|b"] = np.array([x[0], x[-1], y[0], y[-1], zz[0], zz[-1], A[2] - sol, lp])
    out["long." + s] = np.array([Lc, Lt])
np.savez_compressed(c.source(unite, "jambes_maillage.npz"), **out)
print("JAMBES_MAILLAGE ok", {k: np.round(v, 3).tolist() for k, v in out.items() if k.startswith("long")})
