"""Jambe entière prise dans le modèle de Tripo : cuisse, revers, tige et pied, avec leur vraie longueur et leurs plis.
blender -b --factory-startup --python b_jambes_maillage.py -- UNITE SOURCE.glb
Les articulations, en coordonnées du modèle importé (Z vers le haut), sont dans unite.json, « jambes_maillage.points » ; « cote » dit quelle jambe est prise,
celle de devant de préférence : l'autre est son miroir. Les faces sans teinte de jambe (tunique, tabard, cape) sont écartées ; « revers » est la clarté
au-dessus de laquelle le cuir est celui du revers. jambes.py plie ensuite ce maillage sur la course de l'unité et le peint aux couleurs du dessin."""
import os
import sys

import bpy
import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import commun as c

unite, origine = sys.argv[sys.argv.index("--") + 1:][:2]
cfg = c.charge(unite)["jambes_maillage"]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=origine)
sc = bpy.context.scene
corps = next(o for o in sc.objects if o.type == "MESH")
corps.parent = None
bpy.context.view_layer.objects.active = corps
corps.select_set(True)
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
me = corps.data
me.calc_loop_triangles()
V = np.array([tuple(v.co) for v in me.vertices])
sol = V[:, 2].min()
mat = next(m for m in me.materials if m and m.use_nodes)
bs = next(q for q in mat.node_tree.nodes if q.type == "BSDF_PRINCIPLED")
img = next(q for q in mat.node_tree.nodes if q.type == "TEX_IMAGE" and any(l.to_node == bs and l.to_socket.name == "Base Color" for l in q.outputs[0].links)).image
if img.size[0] > 2048:
    img.scale(2048, 2048)
L_, H_ = img.size
px = np.array(img.pixels[:], np.float32).reshape(H_, L_, 4)[..., :3]
uv = np.empty(len(me.loops) * 2, np.float32)
me.uv_layers.active.data.foreach_get("uv", uv)
uv = uv.reshape(-1, 2)
TRI = np.array([t.vertices[:] for t in me.loop_triangles])
c2 = uv[np.array([t.loops[:] for t in me.loop_triangles])].mean(1) % 1
C = px[np.clip((c2[:, 1] * H_).astype(int), 0, H_ - 1), np.clip((c2[:, 0] * L_).astype(int), 0, L_ - 1)]
r, v, b = C.T
brun = (r > v * 1.15) & (v > b * 1.05) & (r - b > .06) & (r < .75)
clair = brun & (r > cfg.get("revers", .36))
_, soude = np.unique(np.round(V / 1e-5).astype(np.int64), axis=0, return_inverse=True)  # sommets doublés aux coutures de la texture
soude = soude.ravel()
F = soude[TRI]
centre = V[TRI].mean(1)
s = cfg["cote"]
H, K, A, T = (np.array(cfg["points"][k], float) for k in ("hanche", "genou", "cheville", "orteil"))
Lc, Lt = np.linalg.norm(K - H), np.linalg.norm(A - K)


def plus_grand(garde):
    """Le plus grand morceau d'un seul tenant."""
    f = np.nonzero(garde)[0]
    pere = {}

    def racine(i):
        while pere.setdefault(i, i) != i:
            pere[i] = pere[pere[i]]
            i = pere[i]
        return i

    for a, b, d in F[f].tolist():
        pere[racine(b)] = pere[racine(d)] = racine(a)
    g = np.array([racine(i) for i in F[f][:, 0].tolist()])
    q, n = np.unique(g, return_counts=True)
    out = np.zeros(len(garde), bool)
    out[f[g == q[n.argmax()]]] = True
    return out


revers = plus_grand(clair & (np.linalg.norm(centre - K, axis=1) < .8 * Lc))
cote = 1 if s == "L" else -1
jambe = plus_grand((brun & ~clair | revers) & (cote * centre[:, 0] > cfg.get("milieu", .03)) & (centre[:, 2] < H[2] - cfg.get("coupe", .03)))
# matière : 0 cuisse, 1 revers, 2 botte, 3 semelle
zr = centre[revers][:, 2]
matiere = np.where(revers, 1, np.where((centre[:, 2] > np.median(zr)) | (np.linalg.norm(centre - H, axis=1) < Lc * .8), 0, 2))
# semelle : bande d'épaisseur constante au-dessus du dessous de la botte, relevé de la pointe compris
pied = np.nonzero((matiere == 2) & jambe & (centre[:, 2] < A[2]))[0]
le = (centre[pied] - A) @ ((T - A) * [1, 1, 0] / np.linalg.norm((T - A)[:2]))
cases = np.linspace(le.min(), le.max(), 25)
bas = np.array([centre[pied][np.abs(le - x) < .012, 2].min() for x in cases])
bas = np.minimum(bas, sol + .035)
matiere[pied[centre[pied][:, 2] < np.interp(le, cases, bas) + cfg.get("semelle", .017)]] = 3
f = np.nonzero(jambe | revers)[0]
ids, inv = np.unique(F[f], return_inverse=True)
prem = np.full(soude.max() + 1, -1)
prem[soude[::-1]] = np.arange(len(V))[::-1]
np.savez_compressed(c.source(unite, "jambes_maillage.npz"), sommets=V[prem[ids]].astype(np.float32), faces=inv.reshape(-1, 3).astype(np.int32), matiere=matiere[f].astype(np.uint8),
                    points=np.array([H, K, A, T]), sol=sol, cote=np.array(s))
print("JAMBES_MAILLAGE", len(ids), "sommets", len(f), "faces ; par matière", np.bincount(matiere[f], minlength=4).tolist(), "; cuisse", round(Lc, 3), "tibia", round(Lt, 3), "hauteur de cheville", round(A[2] - sol, 3))
