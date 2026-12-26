"""Haut du corps : les pièces peintes, portées par le squelette 3D.
blender -b --factory-startup --python b_corps.py -- UNITE VUE SORTIE POSES|fixe
Le squelette donne la position et l'inclinaison de chaque articulation ; la peinture n'est jamais étirée de biais.
« fixe » replace les pièces telles que dans la peinture : le résultat doit la redonner."""
import json
import math
import os
import sys

import bpy
import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import commun as c
from jambes import Marche, adoucit, rebond

unite, vue, sortie, poses = sys.argv[sys.argv.index("--") + 1:][:4]
cfg = c.charge(unite, vue)
trav = c.dossier(unite)
sortie = c.dossier(unite, sortie, vue)
bpy.ops.wm.open_mainfile(filepath=str(trav / f"marche_{vue}.blend"))
sc = bpy.context.scene
arm, arme = bpy.data.objects["squelette"], bpy.data.objects["arme"]
cam = next(o for o in sc.objects if o.type == "CAMERA")
pb = arm.pose.bones
N = sc.frame_end
K = np.load(trav / vue / "pieces.npz")
COUCHES = list(K["couches"])
S2 = dict(zip(K["os"], K["os2d"]))
M0 = dict(zip(K["os"], K["mats"]))
PRISE = K["prise"]
ATT = cfg["attaches"]
DEUX = cfg.get("deux_mains")  # arme tenue à deux mains : {"retard": poses, "ampl": part de la rotation du buste, "rebond": retard, en poses, sur le rebond du buste}
MA = Marche(cfg, unite, vue)
BRUT, EGAL = rebond(unite, vue)

cw = np.array(cam.matrix_world)
ci = np.linalg.inv(cw)
sx, sy = cam.data.shift_x, cam.data.shift_y


def monde(p, z):
    return np.stack([(p[:, 0] / c.RES - .5 + sx) * c.ORTHO, (.5 - p[:, 1] / c.RES + sy) * c.ORTHO, np.full(len(p), -z)], -1) @ cw[:3, :3].T + cw[:3, 3]


def ecran(P):
    q = np.asarray(P) @ ci.T
    return np.stack([(q[:, 0] / c.ORTHO - sx + .5) * c.RES, (.5 - (q[:, 1] / c.ORTHO - sy)) * c.RES], -1)


def relief(p):
    z, xy = K[p + "|f"], K[p + "|xy"]
    return np.stack([(xy[:, 0] / c.RES - .5 + sx) * c.ORTHO, (.5 - xy[:, 1] / c.RES + sy) * c.ORTHO, -z, np.ones_like(z)], -1) @ cw.T


def matiere(nom, image, valeur=None):
    m = bpy.data.materials.new(nom)
    m.use_nodes = True
    nt = m.node_tree
    nt.nodes.remove(nt.nodes["Principled BSDF"])
    lie = nt.links.new
    t = nt.nodes.new("ShaderNodeTexImage")
    t.image, t.extension, t.interpolation = bpy.data.images.load(image, check_existing=True), "EXTEND", "Cubic"
    uv = nt.nodes.new("ShaderNodeUVMap")
    uv.uv_map = "c"
    lie(uv.outputs[0], t.inputs[0])
    e = nt.nodes.new("ShaderNodeEmission")
    if valeur is None:
        lie(t.outputs[0], e.inputs[0])
    else:
        e.inputs[0].default_value = (valeur, 0, 0, 1)
    g = nt.nodes.new("ShaderNodeMath")
    g.operation = "GREATER_THAN"
    g.inputs[1].default_value = .5
    x = nt.nodes.new("ShaderNodeMixShader")
    lie(t.outputs[1], g.inputs[0])
    lie(g.outputs[0], x.inputs[0])
    lie(nt.nodes.new("ShaderNodeBsdfTransparent").outputs[0], x.inputs[1])
    lie(e.outputs[0], x.inputs[2])
    lie(x.outputs[0], nt.nodes["Material Output"].inputs[0])
    m.surface_render_method = "DITHERED"
    return m


PI = {}
for p in COUCHES:
    xy, uv, q = K[p + "|xy"], K[p + "|u"], K[p + "|q"]
    m = bpy.data.meshes.new(p)
    m.from_pydata([(0, 0, 0)] * len(xy), [], q.tolist())
    u = m.uv_layers.new(name="c")
    l = np.empty(len(m.loops), np.int64)
    m.loops.foreach_get("vertex_index", l)
    u.data.foreach_set("uv", uv[l].astype(np.float32).ravel())
    sc.collection.objects.link(bpy.data.objects.new(p, m))
    m.materials.append(None)
    f = str(trav / vue / "pieces" / f"{p}.png")
    PI[p] = {"m": m, "xy": xy, "peint": matiere("p" + p, f), "id": matiere("i" + p, f, (c.NOMS.index(p) + 1) * 15 / 255)}

ang = lambda a, b: math.atan2(b[1] - a[1], b[0] - a[0])
norme = lambda x: (x + math.pi) % (2 * math.pi) - math.pi
borne = lambda x, m: m * math.tanh(x / m)  # limite douce
rot = lambda a: np.array([[math.cos(a), -math.sin(a)], [math.sin(a), math.cos(a)]])
porte = lambda P, A, de, vers: (P - de) @ A.T + vers


def etire(a, axe, s):  # allonge le long de l'axe peint, puis tourne
    u = np.array([math.cos(axe), math.sin(axe)])
    return rot(a) @ (np.eye(2) + (s - 1) * np.outer(u, u))


def angle_cuisse(s, f):
    j = MA.jambe(s, f)
    return ang(*MA.ecran([j["H"], j["K"]]))


def tenue(f):
    """Arme tenue à deux mains : arme et mains sont un seul objet rigide, porté par la poitrine avec un léger retard. Rend sa rotation à l'écran,
    son centre dans la peinture et ce centre à la pose f ; les bras suivent, de l'épaule au poignet."""
    sc.frame_set((f - 1 - DEUX.get("retard", 0)) % N + 1)
    bpy.context.view_layer.update()
    porteur = np.array(arm.matrix_world @ pb["poitrine"].matrix) @ np.linalg.inv(M0["poitrine"])
    mains = [M0["main." + s] @ [0, .45 * pb["main." + s].length, 0, 1] for s in "RL"]
    a, b = ecran(mains), ecran([porteur @ p for p in mains])
    if "rebond" in DEUX:  # le même rebond que le buste ; sans ce réglage, l'arme reçoit le rebond brut en retard et tremble deux fois par pas
        g = f - 1 - DEUX["retard"]
        b = b + [0, EGAL[(f - 1 - DEUX["rebond"]) % N] - BRUT[g % N] - (EGAL[f - 1] - BRUT[f - 1])]
    return rot(norme(ang(*b) - ang(*a)) * DEUX.get("ampl", 1.)), a.mean(0), b.mean(0)


MOY = {s: np.mean([angle_cuisse(s, f) for f in range(1, N + 1, 2)]) for s in "LR"}


def axe_arme(f):  # angle à l'écran du manche, pose f, rapporté à celui de la peinture
    sc.frame_set(f)
    bpy.context.view_layer.update()
    h, mw = pb[ATT.get("arme", "main.R")], arm.matrix_world
    g = mw @ (h.head * .55 + h.tail * .45)
    return norme(ang(*ecran([[*g, 1], [*(g + arme.matrix_world.to_3x3().normalized().col[2]), 1]])) - ang(*PRISE))


# lissé le long du cycle, raccord compris : la projection du manche tourne vite quand il pointe vers la caméra, et la dernière pose
# de la marche source se raccordait mal à la première (épée du Maréchal qui sautait en bout de balancement, relevé par le porteur)
AXE = adoucit(np.unwrap([axe_arme(f) for f in range(1, N + 1)]), cfg.get("arme_lissage", .03))


def place(f):
    W = tenue(f) if DEUX else None
    sc.frame_set(f)
    bpy.context.view_layer.update()
    mw = arm.matrix_world
    E = {b.name: ecran([[*(mw @ b.head), 1], [*(mw @ b.tail), 1]]) for b in pb}
    ecart = lambda o, lim=.6: borne(norme(ang(*E[o]) - ang(*S2[o])), lim)
    XY, TC = {}, {}
    for t in ("buste", "jupe", "cape"):  # tronc : relief et poids du modèle
        if t in PI:
            P0, w = relief(t), K[t + "|w"]
            XY[t] = ecran(sum(w[:, i:i + 1] * (P0 @ (np.array(mw @ pb[o].matrix) @ np.linalg.inv(M0[o])).T) for i, o in enumerate(K[t + "|k"])))
    if "tete" in PI:  # tête : rigide, sa taille ne change jamais
        XY["tete"] = porte(PI["tete"]["xy"], rot(norme(ang(*E["tete"]) - ang(*S2["tete"]))), S2["tete"][0], E["tete"][0])
    for s in "LR":
        b, a, m = "bras." + s, "avantbras." + s, "main." + s
        # épaule : elle suit son articulation (1) ou le bord du buste où elle est attachée (0)
        libre, epaule = cfg["vues"][vue].get("epaule", {}).get(b, 1.), E[b][0]
        if libre < 1 and "buste" in PI:
            X = PI["buste"]["xy"]
            d = np.linalg.norm(X - S2[b][0], axis=1)
            pres = d < d.min() + 25
            epaule = libre * epaule + (1 - libre) * (S2[b][0] + (XY["buste"] - X)[pres].mean(0))
        if DEUX:
            poignet = porte(S2[a][1:2], *W)[0]
            v0, v = S2[a][1] - S2[b][0], poignet - epaule
            A = rot(norme(math.atan2(v[1], v[0]) - math.atan2(v0[1], v0[0])))
            coude = epaule + np.linalg.norm(v) / np.linalg.norm(v0) * A @ (S2[a][0] - S2[b][0])
            for p, t in ((b, (A, S2[b][0], epaule)), ("avant." + s, (A, S2[a][0], coude)), (m, W), ("arme", W)):
                if p in PI:
                    XY[p] = porte(PI[p]["xy"], *t)
        tient = "arme" in PI and ATT["arme"] == m
        sangle = cfg["bras_bouclier"] if "bouclier" in PI and ATT["bouclier"] == m else None  # avant-bras, main et bouclier d'un seul bloc
        long = lambda o: 1. if tient or sangle else float(np.clip(np.linalg.norm(E[o][1] - E[o][0]) / max(np.linalg.norm(S2[o][1] - S2[o][0]), 1), .9, 1.08))
        A1 = etire(ecart(b) * (sangle["bras"] if sangle else 1.), ang(*S2[b]), long(b))
        coude = porte(S2[b][1:2], A1, S2[b][0], epaule)[0]
        A2 = rot(sangle["incline"] * ecart(b)) if sangle else etire(ecart(a, .3 if tient else .6), ang(*S2[a]), long(a))
        poignet = porte(S2[a][1:2], A2, S2[a][0], coude)[0]
        A3 = rot(borne(norme(AXE[f - 1]), .25)) if tient else A2 if sangle else rot(.5 * ecart(a) + .5 * ecart(m))
        for p, A, de, vers in () if DEUX else ((b, A1, S2[b][0], epaule), ("avant." + s, A2, S2[a][0], coude), (m, A3, S2[a][1], poignet)):
            if p in PI:
                XY[p] = porte(PI[p]["xy"], A, de, vers)
        for p, tenu in ATT.items():
            if p in PI and tenu == m and not DEUX:
                XY[p] = porte(PI[p]["xy"], A3, S2[a][1], poignet)
        o = "cuisse." + s
        TC[s] = (rot(borne(angle_cuisse(s, f) - MOY[s], .5)), S2[o][0], E[o][0])
    if "jupe" in PI:  # le tissu suit la cuisse qu'il recouvre : rien à la ceinture, presque tout à l'ourlet, côté par côté
        X = PI["jupe"]["xy"]
        ss = lambda x, a, b: (lambda h: h * h * (3 - 2 * h))(np.clip((x - a) / (b - a), 0, 1))
        (x0, y0), (x1, y1) = X.min(0), X.max(0)
        bas, trav_ = ss((X[:, 1] - y0) / (y1 - y0), .12, .55), (X[:, 0] - (x0 + x1) / 2) / ((x1 - x0) / 2)
        droite = "R" if S2["cuisse.R"][0][0] > S2["cuisse.L"][0][0] else "L"
        for s in "LR":
            sens = 1 if s == droite else -1
            d = porte(X, *TC[s]) - XY["jupe"]
            pousse = 1 / (1 + np.exp(-d[:, 0] * sens / 10))
            XY["jupe"] = XY["jupe"] + (bas * ss(sens * trav_, .12, .8) * (.12 + (cfg["jupe_suit"] - .12) * pousse))[:, None] * d
    if "cape" in PI:  # elle pend aux épaules : l'ourlet balance avec un temps de retard sur le haut
        X, (large, bat) = PI["cape"]["xy"], cfg["cape_balance"]
        t = np.clip((X[:, 1] - X[:, 1].min()) / np.ptp(X[:, 1]), 0, 1)
        ph = 2 * math.pi * (f - 1) / N
        XY["cape"] = XY["cape"] + np.stack([t ** 2 * (large * np.sin(ph - 1.6 * t) + bat * np.sin(2 * ph - 2.4 * t + X[:, 0] / 60)), t ** 2 * .5 * bat * np.cos(2 * ph - 2.4 * t)], -1)
    return {p: XY[p] + np.array([0., EGAL[f - 1] - BRUT[f - 1]]) for p in XY}  # même rebond sur les deux pas


images = {1: {p: PI[p]["xy"] for p in PI}} if poses == "fixe" else {f: place(f) for f in (int(x) for x in poses.split(","))}
sc.render.engine = "BLENDER_EEVEE_NEXT"
sc.render.film_transparent = True
sc.render.resolution_x = sc.render.resolution_y = c.RES
for passe, taa, filtre, transfo in (("peint", 8, .8, "Standard"), ("id", 1, .01, "Raw")):
    sc.view_settings.view_transform, sc.eevee.taa_render_samples, sc.render.filter_size = transfo, taa, filtre
    for f, XY in images.items():
        for i, p in enumerate(COUCHES):
            m = PI[p]["m"]
            m.materials[0] = PI[p][passe]
            m.vertices.foreach_set("co", monde(XY[p], 60 - i).astype(np.float32).ravel())
            m.update()
        sc.render.filepath = str(sortie / f"{passe}_{f:02d}.png")
        bpy.ops.render.render(write_still=True)
print("CORPS", vue, poses, "ok")
