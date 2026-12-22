"""Pose le squelette dans le modèle, le met dans l'attitude de la peinture, puis le fait marcher.
blender -b --factory-startup --python b_squelette.py -- UNITE VUE
Produit dans le dossier de travail : pose_VUE.npz (relevé de la pose fixe), modele_VUE.png (le modèle dans cette pose),
marche_VUE.blend et bassin_VUE.json (hauteur du bassin à chaque pose).
Le modèle 3D ne donne que le mouvement, les proportions et le relief du tronc : le dessin final vient des peintures."""
import json
import math
import os
import sys

import bpy
import numpy as np
from bpy_extras.object_utils import world_to_camera_view
from mathutils import Matrix, Quaternion, Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import commun as c

unite, vue = sys.argv[sys.argv.index("--") + 1:][:2]
cfg = c.charge(unite, vue)
mod, vu, ma = cfg["modele"], cfg["vues"][vue], cfg["marche"]
trav = c.dossier(unite)

# --- modèle, agrandi dix fois : Blender calcule mal les petits maillages
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=str(c.source(unite, "modele.glb")))
sc = bpy.context.scene
corps = next(o for o in sc.objects if o.type == "MESH")
corps.parent = None
corps.scale = [s * 10 for s in corps.scale]
if vue in c.BASE:
    corps.scale[0] *= -1  # repère retourné : le modèle aussi
for o in sc.objects:
    o.select_set(o is corps)
bpy.context.view_layer.objects.active = corps
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
for o in list(sc.objects):
    if o is not corps:
        bpy.data.objects.remove(o)
bpy.ops.object.mode_set(mode="EDIT")
bpy.ops.mesh.select_all(action="SELECT")
bpy.ops.mesh.remove_doubles(threshold=0.005)
bpy.ops.object.mode_set(mode="OBJECT")
X = np.array([tuple(v.co) for v in corps.data.vertices])
mn, mx = X.min(0), X.max(0)
ctr = (mn + mx) / 2
H = mx[2] - mn[2]
S = 1.08 * H

# --- articulations relevées sur la vue de face (modele/face.png, 768 px) ; le côté gauche est le miroir du droit s'il n'est pas donné
F = {k: tuple(v) for k, v in mod["articulations"].items()}
for k in [k for k in F if k.endswith(".R")]:
    F.setdefault(k[:-2] + ".L", (768 - F[k][0], F[k][1]))


def px(x, y):
    return Vector((ctr[0] + (x - 384) * S / 768, 0, ctr[2] - (y - 384) * S / 768))


def epaisseur(p, r):  # milieu de la matière à cet endroit, d'avant en arrière
    q = (X[:, 0] - p.x) ** 2 + (X[:, 2] - p.z) ** 2 < r * r
    return (X[q, 1].min() + X[q, 1].max()) / 2 if q.any() else ctr[1]


P = {}
for k, xy in F.items():
    P[k] = px(*xy)
    P[k].y = epaisseur(P[k], .3 if k.split(".")[0] in ("poignet", "doigts", "coude") else .5)
for s in "LR":
    ch = P["cheville." + s]
    q = (X[:, 2] < ch.z) & (np.abs(X[:, 0] - ch.x) < .6)
    P["orteil." + s] = Vector((ch.x, X[q, 1].min() + .2, ch.z - .2))
P["cou"].y = P["poitrine"].y = epaisseur(P["poitrine"], .6)

ad = bpy.data.armatures.new("os")
arm = bpy.data.objects.new("squelette", ad)
sc.collection.objects.link(arm)
bpy.context.view_layer.objects.active = arm
bpy.ops.object.mode_set(mode="EDIT")


def ajoute(nom, a, b, parent=None):
    e = ad.edit_bones.new(nom)
    e.head, e.tail, e.roll = a, b, 0
    if parent:
        e.parent = ad.edit_bones[parent]


ajoute("racine", Vector((ctr[0], ctr[1], mn[2])), Vector((ctr[0], ctr[1] - 1, mn[2])))
ajoute("hanches", P["bassin"], P["colonne"], "racine")
ajoute("colonne", P["colonne"], P["poitrine"], "hanches")
ajoute("poitrine", P["poitrine"], P["cou"], "colonne")
ajoute("tete", P["cou"], P["tete_haut"], "poitrine")
for s in "LR":
    ajoute("bras." + s, P["epaule." + s], P["coude." + s], "poitrine")
    ajoute("avantbras." + s, P["coude." + s], P["poignet." + s], "bras." + s)
    ajoute("main." + s, P["poignet." + s], P["doigts." + s], "avantbras." + s)
    ajoute("cuisse." + s, P["hanche." + s], P["genou." + s], "hanches")
    ajoute("tibia." + s, P["genou." + s], P["cheville." + s], "cuisse." + s)
    ajoute("pied." + s, P["cheville." + s], P["orteil." + s], "tibia." + s)
bpy.ops.object.mode_set(mode="OBJECT")

# --- poids : distance aux os, gauche et droite séparées, fondu près des articulations (la pondération automatique de Blender échoue sur les maillages générés)
os_ = [b.name for b in ad.bones if b.name != "racine"]
ep = abs(P["epaule.L"].x - P["epaule.R"].x) / 2  # demi-largeur d'épaules : en dedans, c'est le torse
aisselle = P["epaule.R"].z + .58 * (P["coude.R"].z - P["epaule.R"].z)
D = np.zeros((len(X), len(os_)))
for j, n in enumerate(os_):
    b = ad.bones[n]
    a, u = np.array(b.head_local), np.array(b.tail_local) - np.array(b.head_local)
    t = np.clip(((X - a) @ u) / (u @ u), 0, 1)
    d = np.linalg.norm(X - (a + t[:, None] * u), axis=1)
    g, cote = n.partition(".")[0], n.partition(".")[2]
    dx = np.abs(X[:, 0] - ctr[0])
    if cote:
        d = np.where((X[:, 0] > ctr[0]) == (cote == "L"), d, 1e9)
    if g in ("avantbras", "main"):
        d = np.where(dx > ep, d, 1e9)
    if g == "bras":
        d = np.where(dx > np.where(X[:, 2] < aisselle, ep, .68 * ep), d, 1e9)
    if g in ("cuisse", "tibia", "pied"):
        d = np.where(X[:, 2] < P["hanche.L"].z + .1, d, 1e9)
    D[:, j] = d
W = np.exp(-((D - D.min(1, keepdims=True)) / .25) ** 2)
W[W < .02] = 0
W /= W.sum(1, keepdims=True)
haut = np.clip((X[:, 2] - (P["cou"].z + .23 * (P["tete_haut"].z - P["cou"].z))) / .25, 0, 1)[:, None]  # oreilles, casque, nœud : avec la tête
W *= 1 - haut
W[:, os_.index("tete")] += haut[:, 0]
for j, n in enumerate(os_):
    g = corps.vertex_groups.new(name=n)
    for i in np.nonzero(W[:, j])[0]:
        g.add([int(i)], float(W[i, j]), "REPLACE")

# --- carrure : par os, [longueur, épaisseur en largeur, épaisseur en profondeur]
J, A = {}, {}


def emporte(p, n):
    return J[n] + A[n] @ (np.array(p) - np.array(ad.bones[n].head_local))


for n in os_:
    b = ad.bones[n]
    h, t = np.array(b.head_local), np.array(b.tail_local)
    u = (t - h) / np.linalg.norm(t - h)
    lo, ex, ey = mod["carrure"][n.split(".")[0]]
    if n == "tete" or n.startswith("pied"):
        A[n] = np.diag([ex, ey, lo])
    else:
        Pu = np.outer(u, u)
        A[n] = lo * Pu + (np.eye(3) - Pu) @ np.diag([ex, ey, (ex + ey) / 2]) @ (np.eye(3) - Pu)
    J[n] = emporte(h, b.parent.name) if b.parent and b.parent.name in A else h.copy()
    if n == "tete":
        J[n] = J[n] + np.array(mod["tete_decal"])
fin = {n: emporte(ad.bones[n].tail_local, n) for n in os_}
Y = sum(W[:, j][:, None] * (J[n] + (X - np.array(ad.bones[n].head_local)) @ A[n].T) for j, n in enumerate(os_))
dz = X[:, 2].min() - Y[:, 2].min()
Y[:, 2] += dz
corps.data.vertices.foreach_set("co", Y.astype(np.float32).ravel())
corps.data.update()
bpy.ops.object.mode_set(mode="EDIT")
for n in os_:
    ad.edit_bones[n].head = Vector(J[n]) + Vector((0, 0, dz))
    ad.edit_bones[n].tail = Vector(fin[n]) + Vector((0, 0, dz))
bpy.ops.object.mode_set(mode="OBJECT")
m = corps.modifiers.new("squelette", "ARMATURE")
m.object = arm
corps.parent = arm

# --- outils de pose
bones, pb = ad.bones, arm.pose.bones
for b in pb:
    b.rotation_mode = "QUATERNION"
base = {b.name: b.matrix_local.to_3x3() for b in bones}


def rot(a, axe):
    return Matrix.Rotation(math.radians(a), 3, axe)


def orient(n, a):
    return rot(a[2], "Z") @ rot(a[1], "Y") @ rot(a[0], "X") @ base[n]


def pose(nom, r3, tete=None):
    b = bones[nom]
    if tete is None:
        par = pb[b.parent.name]
        tete = (par.matrix @ b.parent.matrix_local.inverted() @ b.head_local.to_4d()).to_3d()
    m = r3.to_4x4()
    m.translation = tete
    pb[nom].matrix = m
    bpy.context.view_layer.update()


def dirige(nom, d):
    pose(nom, base[nom].col[1].normalized().rotation_difference(Vector(d).normalized()).to_matrix() @ base[nom])


def hanche(s):
    return (pb["hanches"].matrix @ bones["hanches"].matrix_local.inverted() @ bones["cuisse." + s].head_local.to_4d()).to_3d()


def deux_os(s, h, cible, pole):
    l1, l2 = bones["cuisse." + s].length, bones["tibia." + s].length
    u = cible - h
    d = min(u.length, l1 + l2 - 1e-4)
    u.normalize()
    p = (pole - u * pole.dot(u)).normalized()
    a = (l1 * l1 - l2 * l2 + d * d) / (2 * d)
    return h + u * a + p * math.sqrt(max(l1 * l1 - a * a, 0)), h + u * d


def cle(f):
    for b in pb:
        b.keyframe_insert("rotation_quaternion", frame=f)
        b.keyframe_insert("location", frame=f)


arme = None
main_arme = cfg["attaches"].get("arme", "main.R")


def prise():  # point où la main tient l'arme
    p = pb[main_arme]
    return arm.matrix_world @ (p.head * .55 + p.tail * .45)


def tient_arme():  # seul l'axe du manche compte : vertical à l'instant où l'arme est mise en main
    global arme
    if arme:
        bpy.data.objects.remove(arme)
    arme = bpy.data.objects.new("arme", None)
    sc.collection.objects.link(arme)
    bpy.context.view_layer.update()
    place = Matrix.Translation(prise())
    arme.parent, arme.parent_type, arme.parent_bone = arm, "BONE", main_arme
    bpy.context.view_layer.update()
    arme.matrix_world = place
    bpy.context.view_layer.update()


# --- pose fixe : l'attitude de la peinture
st = vu["statique"]
pose("hanches", orient("hanches", st["hanches"]), bones["hanches"].head_local + Vector(st["bassin"]) * H)
for n in ("colonne", "poitrine", "tete"):
    pose(n, orient(n, st[n]))
for s in "LR":
    for n in ("bras.", "avantbras.", "main."):
        dirige(n + s, st[n + s])
    but = Vector((ctr[0], ctr[1], bones["tibia." + s].tail_local.z)) + Vector(st["cheville." + s]) * H
    h = hanche(s)
    k, a = deux_os(s, h, but, Vector(st["genou." + s]))
    dirige("cuisse." + s, k - h)
    dirige("tibia." + s, a - k)
    pose("pied." + s, orient("pied." + s, st["pied." + s]))
tient_arme()

# --- caméra commune à toutes les étapes, ancrée sur le point au sol du squelette
arm.rotation_euler[2] = math.radians(vu["rot"])
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
sc.collection.objects.link(cam)
sc.camera = cam
cam.data.type = "ORTHO"
cam.data.ortho_scale = c.ORTHO
cam.rotation_euler = (math.radians(82), 0, math.radians(45))
cam.location = -(cam.rotation_euler.to_matrix() @ Vector((0, 0, -1))) * 40
sc.render.resolution_x = sc.render.resolution_y = c.RES
bpy.context.view_layer.update()
v = world_to_camera_view(sc, cam, arm.matrix_world @ pb["racine"].head)
cam.data.shift_x, cam.data.shift_y = v.x - .5, v.y - (1 - c.APPUI_Y)
bpy.context.view_layer.update()


def ecran(p):
    q = world_to_camera_view(sc, cam, p)
    return q.x * c.RES, (1 - q.y) * c.RES, q.z


oe = corps.evaluated_get(bpy.context.evaluated_depsgraph_get())
me = oe.to_mesh()
axe = arme.matrix_world.to_3x3().normalized().col[2]
mat = np.array(cam.matrix_world)
mw = arm.matrix_world
np.savez(
    trav / f"pose_{vue}.npz",
    os=os_, poids=W,
    ecran=np.array([ecran(oe.matrix_world @ v.co) for v in me.vertices]),
    os2d=np.array([ecran(mw @ pb[n].head)[:2] + ecran(mw @ pb[n].tail)[:2] for n in os_]).reshape(-1, 2, 2),
    longueur=np.array([bones[n].length for n in os_]),
    mats=np.array([np.array(mw @ pb[n].matrix) for n in os_]),
    prise=np.array([ecran(prise())[:2], ecran(prise() + axe)[:2]]),
    axes=np.array(mw.to_3x3().inverted() @ cam.matrix_world.to_3x3()).T,  # droite, haut et arrière de l'écran, vus par le squelette
)
for m in bpy.data.materials:
    bs = next((n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED"), None) if m.use_nodes else None
    if bs and bs.inputs["Base Color"].links:
        em = m.node_tree.nodes.new("ShaderNodeEmission")
        m.node_tree.links.new(bs.inputs["Base Color"].links[0].from_socket, em.inputs[0])
        m.node_tree.links.new(em.outputs[0], next(n for n in m.node_tree.nodes if n.type == "OUTPUT_MATERIAL").inputs[0])
sc.render.engine = "BLENDER_EEVEE_NEXT"
sc.view_settings.view_transform = "Standard"
sc.render.film_transparent = True
sc.render.filepath = str(trav / f"modele_{vue}.png")
bpy.ops.render.render(write_still=True)

# --- marche : l'attitude de la peinture, plus les écarts de la marche source autour de sa moyenne
src = json.loads((c.ICI / "marche48.json").read_text())
N = src["N"]
I = src["images"]
rep = src["repos"][0]
arm.rotation_euler[2] = 0
bpy.data.objects.remove(cam)
L = lambda d, a, b: (Vector(d[a]) - Vector(d[b])).length
k = sum((bones["cuisse." + s].length + bones["tibia." + s].length) / (L(rep, "cuisse." + s, "genou." + s) + L(rep, "genou." + s, "cheville." + s)) for s in "LR") / 2
de = {("L" if rep["cuisse." + s][0] > rep["hanches"][0] else "R"): s for s in "LR"}  # notre côté -> côté de la source
RC = rot(vu["cap"], "Z")  # le corps marche dans l'axe du chemin, le buste garde l'angle de la peinture


def moyenne(b):
    q0 = Quaternion(I[0][1][b])
    s = Vector((0, 0, 0, 0))
    for _, q in I:
        q = Quaternion(q[b])
        s += Vector(q) * (1 if q.dot(q0) >= 0 else -1)
    return Quaternion(s.normalized())


QM = {b: moyenne(b) for b in ("Hips", "Abdomen", "Torso", "Head")}


def ecart(q, b, a):
    return RC @ Quaternion().slerp(Quaternion(q[b]) @ QM[b].inverted(), a).to_matrix() @ RC.inverted()


dirs = {s: [[(Vector(d[b + "." + de[s]]) - Vector(d[a + "." + de[s]])).normalized() for d, _ in I] for a, b in (("epaule", "coude"), ("coude", "poignet"))] for s in "LR"}
moy = {s: [sum(v, Vector()).normalized() for v in dirs[s]] for s in "LR"}


def balance(s, j, i, a):
    return RC @ Quaternion().slerp(moy[s][j].rotation_difference(dirs[s][j][i]), a).to_matrix() @ RC.inverted()


hz = [Vector(d["hanches"]) for d, _ in I]
hm = sum(hz, Vector()) / N
am = ma["ampl"]
arm.animation_data_create()
arm.animation_data.action = bpy.data.actions.new("Marche")
for i in range(N):
    q = I[i][1]
    for b in pb:
        b.location, b.rotation_quaternion = (0, 0, 0), (1, 0, 0, 0)
    bpy.context.view_layer.update()
    dh = (hz[i] - hm) * k
    T = bones["hanches"].head_local + Vector(ma["bassin"]) * H + Vector((0, 0, dh.z * am["pompe"])) + RC @ Vector((1, 0, 0)) * dh.x * am["roulis"]
    pose("hanches", ecart(q, "Hips", am["hanches"]) @ orient("hanches", st["hanches"]), T)
    pose("colonne", ecart(q, "Abdomen", am["buste"]) @ orient("colonne", st["colonne"]))
    pose("poitrine", ecart(q, "Torso", am["buste"]) @ orient("poitrine", st["poitrine"]))
    pose("tete", ecart(q, "Head", am["tete"]) @ orient("tete", st["tete"]))
    for s in "LR":
        a = am["bras." + s]
        dirige("bras." + s, balance(s, 0, i, a) @ Vector(st["bras." + s]))
        dirige("avantbras." + s, balance(s, 1, i, a) @ Vector(st["avantbras." + s]))
        dirige("main." + s, balance(s, 1, i, a) @ Vector(st["main." + s]))
    cle(i + 1)
sc.frame_start, sc.frame_end = 1, N
sc.frame_set(1)
tient_arme()

# --- hauteur du bassin à l'écran, reprise par les jambes en volume
arm.rotation_euler[2] = math.radians(vu["rot"])
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
sc.collection.objects.link(cam)
sc.camera = cam
cam.data.type, cam.data.ortho_scale = "ORTHO", c.ORTHO
cam.matrix_world = Matrix(mat.tolist())
bpy.context.view_layer.update()
v = world_to_camera_view(sc, cam, arm.matrix_world @ pb["racine"].head)
cam.data.shift_x, cam.data.shift_y = v.x - .5, v.y - (1 - c.APPUI_Y)
bassin = []
for f in range(1, N + 1):
    sc.frame_set(f)
    bpy.context.view_layer.update()
    bassin.append(ecran(arm.matrix_world @ pb["hanches"].head)[1])
json.dump(bassin, open(trav / f"bassin_{vue}.json", "w"))
bpy.data.objects.remove(corps)  # le modèle n'est jamais rendu dans l'animation
bpy.ops.wm.save_as_mainfile(filepath=str(trav / f"marche_{vue}.blend"), compress=True)
print("SQUELETTE", vue, "ok")
