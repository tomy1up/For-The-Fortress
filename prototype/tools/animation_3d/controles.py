"""Contrôles chiffrés et images à regarder. python controles.py UNITE SORTIE
Les seuils viennent du Guerrier orc adopté le 22 décembre 2026. Un contrôle réussi ne remplace pas le regard : comparer dessin.png d'abord.
Produit dans SORTIE : controles.json, dessin.png (peinture et marche à la même hauteur), poses_VUE.png, jambes.png."""
import json
import math
import sys
from concurrent.futures import ThreadPoolExecutor

import numpy as np
from PIL import Image, ImageDraw

import anatomie
import commun as c
from jambes import Marche
from planches import CASE, case, teintes

unite, sortie = sys.argv[1:3]
cv = c.cv()
cfg = c.charge(unite)
out = c.dossier(unite, sortie)
anim = json.loads((out / "planches" / "animation.json").read_text(encoding="utf-8"))
N, affiche, foulee = c.POSES, anim["display_height"], anim["animations"]["walk"]["stride"]
EN_JEU = affiche / c.RES  # px du rendu -> px de jeu
gains = cfg["teintes_dos"]
res = []


def note(nom, valeur, seuil, ok, quoi):
    res.append({"controle": nom, "valeur": round(float(valeur), 3), "seuil": seuil, "ok": bool(ok), "si_faux": quoi})


def image(v, f):
    return c.lire(c.dossier(unite, sortie, v) / f"image_{f:02d}.png")


for v in c.VUES:
    # 1. pose fixe : la découpe redonne la peinture
    K = np.load(c.dossier(unite) / v / "pieces.npz")
    src = c.peinture(unite, v)
    carte, _ = c.pieces(unite, v)
    al = src[..., 3] > 127
    carte = np.where(al, c.prolonge(carte, carte > 0), 0)
    haut = al & ~np.isin(carte, [c.NOMS.index(p) + 1 for p in c.NOMS if p.split(".")[0] in c.JAMBES])
    M = np.float32([[float(K["ech"]), 0, K["tr"][0]], [0, float(K["ech"]), K["tr"][1]]])
    a = cv.warpAffine(haut.astype(np.uint8) * 255, M, (c.RES, c.RES), flags=cv.INTER_LINEAR) > 127
    b = c.lire(c.dossier(unite, "fixe", v) / "image_01.png")[..., 3] > 127
    if any(p in c.derriere(cfg["vues"][v]) for p in cfg["vues"][v]["couches"]):  # la cape continue derrière les jambes, absentes ici : cet endroit ne se compare pas
        jambes = cv.warpAffine((al & ~haut).astype(np.uint8) * 255, M, (c.RES, c.RES), flags=cv.INTER_LINEAR) > 127
        a, b = a & ~jambes, b & ~jambes
    iou = (a & b).sum() / (a | b).sum()
    note(f"{v} pose fixe / peinture", iou, ">= 0.95", iou >= .95, "carte des pièces ou ordre des couches")

    # 1 bis. les pieds tombent sous la jupe, en moyenne sur le cycle (défaut relevé par le porteur sur le Brise-remparts : 57 px)
    ecarts = []
    for f in range(1, N + 1, 3):
        im = image(v, f)[..., 3] > 127
        y, x = np.nonzero(im)
        h = y.max() - y.min()
        x_pied = x[y > y.max() - .10 * h]
        milieu = []
        if cfg["jambes"]["commun"].get("maillage"):  # longue fente : le pied le plus bas à l'écran est toujours le même, celui de devant de face, de derrière de dos ; on lit les deux
            ide, z = c.lire(c.dossier(unite, sortie, v) / f"id_{f:02d}.png"), np.load(c.dossier(unite, sortie, c.base(v)) / f"jambes_{f:02d}.npz")["id"]
            x_pied = np.nonzero(np.isin(z, (3, 13, 7, 17)))[1]
            x_jupe = np.nonzero((ide[..., 3] > 127) & (np.round(ide[..., 0] / 15.) == c.NOMS.index("jupe") + 1))[1]
            ecarts.append((x_pied.min() + x_pied.max()) / 2 - np.percentile(x_jupe, [2, 98]).mean() - (cfg["vues"][v].get("decale") or 0))
            continue
        if "bouclier" in K["couches"]:  # il prolonge la jupe d'un côté : la jupe seule, lue sur l'image d'identité
            ide = c.lire(c.dossier(unite, sortie, v) / f"id_{f:02d}.png")
            x_pied = c.x_pieds(unite, sortie, v, f, ide, im)
            x_jupe = np.nonzero((ide[..., 3] > 127) & (np.round(ide[..., 0] / 15.) == c.NOMS.index("jupe") + 1))[1]
            ecarts.append((x_pied.min() + x_pied.max()) / 2 - np.percentile(x_jupe, [2, 98]).mean() - (cfg["vues"][v].get("decale") or 0))  # l'image d'identité précède le recentrage
            continue
        for r in range(int(y.max() - .36 * h), int(y.max() - .26 * h), 4):  # plus longue suite pleine : sans le manche ni le bras écarté
            q = np.flatnonzero(im[r])
            q = max(np.split(q, np.flatnonzero(np.diff(q) > 1) + 1), key=len)
            milieu.append((q[0] + q[-1]) / 2)
        ecarts.append((x_pied.min() + x_pied.max()) / 2 - np.mean(milieu))
    axe = abs(np.mean(ecarts))
    note(f"{v} pieds sous le buste, écart moyen (px du rendu)", axe, "<= 32", axe <= 32, "vues.VUE.decale")

    # 2. à-coups des articulations, en degrés par pose (les deux vues d'une paire ont les mêmes jambes)
    G = Marche(c.charge(unite, v), unite, v)
    J = [G.jambe("R", f) for f in range(1, N + 1)]
    uni = lambda x: x / np.linalg.norm(x)
    genou = np.array([math.degrees(math.acos(np.clip(uni(j["K"] - j["H"]) @ uni(j["A"] - j["K"]), -1, 1))) for j in J])
    pas = lambda x: np.abs(np.roll(x, -1) - x).max()
    note(f"{v} genou, à-coup max (°/pose)", pas(genou), "<= 11", pas(genou) <= 11, "pli_doux, lissage, hanche_u")
    note(f"{v} genou, pli max (°)", genou.max(), "<= 100", genou.max() <= 100, "genou replié : baisser leve, relever hanche_u")
    pied = np.degrees([j["th"] for j in J])
    note(f"{v} pied, à-coup max (°/pose)", pas(pied), "<= 7", pas(pied) <= 7, "clés de tangage trop rapprochées")

    if G.q.get("envol"):  # course : jambe d'appui presque tendue, jambe levée bien repliée, cheville qui ne se plie pas au-delà du possible
        appui = np.arange(N) / N <= G.q["appui"]
        tibia = np.degrees([math.atan2(*((j["A"] - j["K"]) * [1, 0, -1])[[0, 2]]) for j in J])
        note(f"{v} genou d'appui, pli max (°)", genou[appui].max(), "<= 60", genou[appui].max() <= 60, "personnage accroupi : relever hanche_u, raccourcir recul_px, avancer « avant »")
        note(f"{v} genou, écart entre jambe levée et jambe d'appui (°)", genou.max() - genou[appui].max(), ">= 30", genou.max() - genou[appui].max() >= 30, "les deux jambes se confondent : envol")
        note(f"{v} cheville d'appui, pli max (°)", (pied - tibia)[appui].max(), "<= 40", (pied - tibia)[appui].max() <= 40, "pied trop loin derrière le corps, ou talon levé trop tard : avant, tangage")
        bassin = []  # milieu des deux hanches, comparé au milieu de la jupe : sinon la cuisse sort à côté du corps
        for f in range(1, N + 1, 6):
            ide = c.lire(c.dossier(unite, sortie, v) / f"id_{f:02d}.png")
            x_jupe = np.nonzero((ide[..., 3] > 127) & (np.round(ide[..., 0] / 15.) == c.NOMS.index("jupe") + 1))[1]
            bassin.append(G.ecran([(G.jambe("R", f)["H"] + G.jambe("L", f)["H"]) / 2])[0, 0] - np.percentile(x_jupe, [1, 99]).mean() - (cfg["vues"][v].get("decale") or 0))
        note(f"{v} bassin sous la tunique, écart moyen (px du rendu)", abs(np.mean(bassin)), "<= 16", abs(np.mean(bassin)) <= 16, "x0 des jambes, ou vues.VUE.decale")
        for nom, a in (("hanche", "H"), ("genou", "K"), ("cheville", "A")):  # chemin à l'écran sans coin : un pied demandé hors de portée tombe d'un coup au contact et entraîne la hanche
            P = G.ecran([j[a] for j in J])
            s = np.hypot(*(np.roll(P, -1, 0) - 2 * P + np.roll(P, 1, 0)).T)
            note(f"{v} {nom}, secousse max (px du rendu par pose²)", s.max(), "<= 6", s.max() <= 6, f"pose {s.argmax() + 1} : jambe hors de portée, baisser hanche_u ou avant")

    # 3. glissement du pied à plat : sur le modèle, puis sur les images quand la botte reste visible
    dx = foulee / EN_JEU / N / 1.25 ** .5
    sens = 1 if c.base(v) == "se" else -1
    t0, t1 = [x for x, a in G.q["tangage"] if a == 0][:2]  # pied à plat : entre ces deux moments du cycle (poses 6 à 14 pour une marche, moins pour une course)
    PLAT = range(math.ceil(t0 * N) + 1, math.floor(t1 * N) + 2)
    sol = lambda n: np.arange(n)[:, None] * [dx, sens * dx / 2]
    for cote, lettre, k, poses in (("droit", "R", (4, 13, 14, 15, 16), PLAT), ("gauche", "L", (8, 17, 18, 19, 20), [f + N // 2 for f in PLAT])):
        P = (G.ecran([G.jambe(lettre, f)["A"] for f in poses]) + sol(len(poses))) * EN_JEU
        d = np.hypot(*np.ptp(P, 0))
        note(f"{v} pied {cote}, glissement du modèle (px de jeu)", d, "<= 0.6", d <= .6, "foulée, pente ou pente_cote")
        pos, prec, aires = [np.zeros(2)], None, []
        for f in poses:
            z = np.load(c.dossier(unite, sortie, c.base(v)) / f"jambes_{f:02d}.npz")
            m = np.isin(z["id"], k).astype(np.uint8)
            aires.append(m.sum())
            g = cv.cvtColor(z["im"], cv.COLOR_RGB2GRAY).astype(np.float32) * m + m * 40
            if prec is not None:
                y, x = np.nonzero(prec > 0)
                y0, y1, x0, x1, r = y.min(), y.max() + 1, x.min(), x.max() + 1, 20
                e = cv.matchTemplate(g[y0 - r:y1 + r, x0 - r:x1 + r], prec[y0:y1, x0:x1], cv.TM_SQDIFF)
                mx, my = cv.minMaxLoc(e)[2]
                fin = lambda a, b, d: (a - d) / (2 * (a - 2 * b + d)) if a - 2 * b + d else 0.
                sx = fin(e[my, mx - 1], e[my, mx], e[my, mx + 1]) if 0 < mx < 2 * r else 0.
                sy = fin(e[my - 1, mx], e[my, mx], e[my + 1, mx]) if 0 < my < 2 * r else 0.
                pos.append(pos[-1] + [mx - r + sx, my - r + sy])
            prec = g
        if min(aires) < .85 * max(aires):
            print(f"         {v} pied {cote} : botte en partie cachée par l'autre jambe, non mesurable sur les images")
            continue
        P = (np.array(pos) + sol(len(pos))) * EN_JEU
        d = float(np.hypot(*(P[-1] - P[0])))
        note(f"{v} pied {cote}, glissement sur les images (px de jeu)", d, "<= 0.6", d <= .6, "comparer à la mesure du modèle")

    # 4. continuité et raccord de fin de cycle, bords de case
    pl = np.array(Image.open(out / "planches" / f"walk_{v}.png")).astype(np.float32)
    cases = [pl[:, i * CASE:(i + 1) * CASE] for i in range(N)]
    p = [q[..., :3] * q[..., 3:] / 255 for q in cases]
    d = np.array([np.abs(p[i] - p[(i + 1) % N]).mean() for i in range(N)])
    note(f"{v} pire saut entre deux poses", d.max() / np.median(d), "<= 2", d.max() / np.median(d) <= 2, f"regarder la pose {d.argmax() + 1}")
    note(f"{v} raccord {N} -> 1", d[-1] / np.median(d), "<= 1.5", d[-1] / np.median(d) <= 1.5, "cycle mal fermé")
    # 4 bis. mains et objets tenus : pas d'accroc d'une pose à la suivante, raccord compris (défaut relevé par le porteur sur le Maréchal :
    # dernière pose du bras droit de la marche source fausse, épée qui saute au raccord). Le raccord des images entières ne le voit pas : les jambes y dominent
    ids = [np.array(Image.open(c.dossier(unite, sortie, v) / f"id_{f:02d}.png")) for f in range(1, N + 1)]
    for p in ("main.L", "main.R", "arme", "bouclier"):
        pts = []
        for ide in ids:
            ys, xs = np.nonzero((ide[..., 3] > 127) & (np.round(ide[..., 0] / 15.) == c.NOMS.index(p) + 1))
            pts.append((xs.mean(), ys.mean()) if len(xs) > 30 else (np.nan, np.nan))
        a = np.array(pts)
        if np.isnan(a).any():  # pièce absente ou cachée sur une pose : non mesurable
            continue
        s = np.hypot(*np.diff(np.vstack([a, a[:1]]), axis=0).T)
        r = (s - 1) / np.maximum(np.mean([np.roll(s, k) for k in (-2, -1, 1, 2)], 0), 1e-3)  # pas comparé à ceux des deux poses de chaque côté, 1 px de tolérance
        i = int(r.argmax())
        note(f"{v} {p}, pire accroc d'une pose à la suivante", r[i], "<= 1.6", r[i] <= 1.6, f"pose {i + 1} -> {i % N + 2 if i < N - 1 else 1} : {s[i]:.1f} px")
    y, x = np.nonzero(np.max([q[..., 3] for q in cases], 0) > 8)
    marge = min(x.min(), y.min(), CASE - 1 - x.max(), CASE - 1 - y.max())
    note(f"{v} marge au bord de la case (px)", marge, ">= 3", marge >= 3, "arme ou foulée coupée")
    # 5. taille en jeu
    h = np.median([np.ptp(np.nonzero((q[..., 3] > 127).any(1))[0]) for q in cases]) * affiche / CASE
    note(f"{v} hauteur en jeu (px)", h, f"{cfg['taille_jeu']} +- 4", abs(h - cfg["taille_jeu"]) <= 4, "display_height ou échelle de la peinture")

TEINTES = cfg["vues"]["se"].get("teintes")  # botte de plusieurs matières : ce sont ses palettes, relevées de face et de dos, qui se comparent
# 6. teintes : même matière, même couleur dans les quatre vues ; le métal est compté à part de ce qui est coloré (manche d'acier sur un bras nu)
def matieres(im, carte):
    r = {}
    for t in ("jupe", "bras") + (() if TEINTES else ("cuisse", "botte")):
        q = im[np.isin(carte, [c.NOMS.index(p) + 1 for p in c.NOMS if p.split(".")[0] == t]) & (c.clarte(im[..., :3], cfg) > 78)][:, :3].astype(np.float32)
        gris = 1 - q.min(-1) / np.maximum(q.max(-1), 1) < .2
        rouge = ~gris & (q[:, 0] > 2 * q[:, 1])
        bleu = ~gris & (q[:, 2] > 1.5 * q[:, 0])
        metal = ((t + ", métal", gris),)
        if cfg["trait"].get("clarte"):  # armure de deux gris, plaque sombre et rebord clair : leur part change d'une vue à l'autre, pas leur teinte
            coupe = cv.threshold(q[gris].max(-1).astype(np.uint8), 0, 255, cv.THRESH_OTSU)[0] if gris.any() else 0  # propre à chaque vue : une valeur fixe cacherait une vue plus claire
            metal = ((t + ", métal sombre", gris & (q.max(-1) <= coupe)), (t + ", métal clair", gris & (q.max(-1) > coupe)))
        for nom, k in ((t, ~gris & ~rouge & ~bleu), (t + ", tissu rouge", rouge), (t + ", tissu bleu", bleu), *metal):
            if len(q) and k.mean() > .1:
                r[nom] = np.percentile(q[k], 75, 0)  # partie éclairée : la médiane dépend surtout de la part d'ombre visible dans chaque vue
    return r


C = {}
for v in c.VUES:
    im = np.array(teintes(Image.fromarray(c.peinture(unite, v)), gains if c.base(v) == "ne" else None))
    C[v] = matieres(im, c.pieces(unite, v)[0])
for t in C["se"]:
    T = {v: C[v][t] for v in C if t in C[v]}
    e = max(np.abs(T[v] - T["se"]).max() for v in T)
    note(f"teinte « {t} », plus grand écart avec la vue sud-est", e, "<= 16", e <= 16, f"{ {v: q.astype(int).tolist() for v, q in T.items()} } : régler teintes_dos ou redemander la peinture")
if TEINTES:
    P = {v: np.load(c.dossier(unite, v) / "palette.npz") for v in c.VUES if v not in c.BASE}
    for t in TEINTES:
        e = np.abs(P["se"][t][10] - P["ne"][t][10]).max()
        note(f"teinte « {t} » des jambes, écart entre la face et le dos", e, "<= 16", e <= 16, f"{ {v: P[v][t][10].astype(int).tolist() for v in P} } : autres zones dans « teintes »")
# 7. l'arme ne change jamais de main : dans les quatre cartes, elle touche la même
def fer(num):
    """Arme à deux mains : milieu et direction de l'arme, du talon vers le fer (le côté large)."""
    m = num == c.NOMS.index("arme") + 1
    y, x = np.nonzero(m)
    p = np.stack([x, y], -1).astype(float)
    u = np.linalg.svd(p - p.mean(0), full_matrices=False)[2][0]
    t = (p - p.mean(0)) @ u
    return (p.mean(0), u) if (t > 0).sum() * np.abs(t[t < 0]).max() > (t < 0).sum() * t.max() else (p.mean(0), -u)


if cfg.get("deux_mains"):
    for v in c.VUES:
        num, _ = c.carte_vers_pieces(c.lire(c.source(unite, f"pieces_{v}.png")))
        m0, u = fer(num)
        rang = {}
        for s in "RL":
            for t in ("main", "avant", "bras"):  # de dos, le corps cache souvent la main : à défaut, le bras de ce côté
                y, x = np.nonzero(num == c.NOMS.index(f"{t}.{s}") + 1)
                if len(x) > 100:
                    rang[s] = float((np.array([x.mean(), y.mean()]) - m0) @ u)
                    break
        vues_ = [s for s in "RL" if (num == c.NOMS.index(f"main.{s}") + 1).sum() > 100]
        if len(rang) == 2 and (len(vues_) == 2 or not cfg["vues"][v].get("cape_devant")):
            note(f"{v} arme à deux mains, main gauche plus près du fer que la main droite (px)", rang["L"] - rang["R"], "> 40", rang["L"] - rang["R"] > 40, f"mains échangées : {rang}")
        else:  # de dos, la cape cache une main et le bras de ce côté, trop en raccourci pour la remplacer : la main visible doit rester celle du fer
            note(f"{v} arme à deux mains, seule main visible : la gauche, celle du fer (0 ou 1)", float(vues_ == ["L"]), "= 1", vues_ == ["L"], f"mains visibles : {vues_}")
        # le manche reste rigide : sur les images, l'écart entre les mains et leur angle avec l'arme ne changent pas pendant le cycle
        P = []
        for f in range(1, N + 1):
            ide = c.lire(c.dossier(unite, sortie, v) / f"id_{f:02d}.png")
            d = np.where(ide[..., 3] > 127, np.round(ide[..., 0] / 15.).astype(int), 0)
            q = {}
            for n in ("main.L", "main.R", "arme"):
                y, x = np.nonzero(d == c.NOMS.index(n) + 1)
                if len(x) > 300:
                    q[n] = np.stack([x, y], -1).astype(float)
            P.append(q)
        # l'arme et les bras avancent avec le buste : pas de secousse propre (défaut relevé par le porteur sur le Chef de guerre : 3,6 à 4,4 px)
        if all("arme" in q for q in P):
            y = np.array([q["arme"][:, 1].mean() for q in P])
            y = np.abs(np.roll(y, 1) - 2 * y + np.roll(y, -1)).max()
            note(f"{v} arme à deux mains, plus forte secousse verticale (px du rendu par pose²)", y, "<= 2", y <= 2, "le bras tremble deux fois par pas : régler deux_mains.rebond")
        if all("main.L" in q and "main.R" in q for q in P):
            e = np.array([q["main.L"].mean(0) - q["main.R"].mean(0) for q in P])
            l, a = np.hypot(*e.T), np.degrees(np.arctan2(e[:, 1], e[:, 0]))
            axe_ = np.degrees([math.atan(w[1] / w[0]) for w in (np.linalg.svd(q["arme"] - q["arme"].mean(0), full_matrices=False)[2][0] for q in P)])
            a = np.degrees(np.arctan(np.tan(np.radians(a)))) - axe_
            note(f"{v} écart entre les deux mains, variation sur le cycle (px du rendu)", np.ptp(l), "<= 2", np.ptp(l) <= 2, "les mains glissent sur le manche")
            note(f"{v} mains et manche, variation d'angle sur le cycle (°)", np.ptp(a), "<= 1", np.ptp(a) <= 1, "le manche plie entre les mains")
for p, main in () if cfg.get("deux_mains") else cfg["attaches"].items():
    k = {}
    for v in c.VUES:
        num, _ = c.carte_vers_pieces(c.lire(c.source(unite, f"pieces_{v}.png")))
        if (num == c.NOMS.index(p) + 1).any():
            pres = c.dilate(num == c.NOMS.index(p) + 1, 15)
            if (num == c.NOMS.index(main) + 1).any():
                k[v] = max(("main.R", "main.L"), key=lambda m: (pres & (num == c.NOMS.index(m) + 1)).sum())
            else:  # main cachée, derrière un bouclier par exemple : la plus proche d'après le squelette (noms échangés dans les vues retournées)
                Z, K = np.load(c.dossier(unite) / f"pose_{v}.npz"), np.load(c.dossier(unite, v) / "pieces.npz")
                y, x = np.nonzero((num[:, ::-1] if v in c.BASE else num) == c.NOMS.index(p) + 1)
                loin = {m: np.hypot(*((Z["os2d"][list(Z["os"]).index(m)].mean(0) - K["tr"]) / K["ech"] - (x.mean(), y.mean()))) for m in ("main.R", "main.L")}
                m = min(loin, key=loin.get)
                k[v] = c.autre(m) if v in c.BASE else m
    if k:
        faux = [v for v in k if k[v] != main]
        note(f"« {p} » tenue par {main} dans les quatre vues, vues fautives", len(faux), "0", not faux and len(k) == len(c.VUES), f"mains trouvées : {k}")
# 8. anatomie : bras suivis de l'épaule à la main, main devant ou derrière le poignet selon la direction de l'avant-bras
for nom, val, seuil, ok, quoi in anatomie.controle(unite):
    note(nom, val, seuil, ok, quoi)
poids = sum(f.stat().st_size for f in (out / "planches").glob("*.png")) / 1e6
note("poids des planches (Mo)", poids, "<= 8", poids <= 8, "")

(out / "controles.json").write_text(json.dumps(res, ensure_ascii=False, indent=1), encoding="utf-8")
for r in res:
    print(("ok      " if r["ok"] else "A REVOIR"), f"{r['controle']} : {r['valeur']} ({r['seuil']})", "" if r["ok"] else "-> " + r["si_faux"])


# --- images à regarder
def cadre(im, l, h, boite):
    return im.crop(boite).resize((l, h), Image.LANCZOS)


def colle(W, im, x, y):
    W.paste(im, (x, y), im)


W = Image.new("RGB", (5 * 460, len(c.VUES) * 520), c.FOND)
for r, v in enumerate(c.VUES):
    s = teintes(Image.fromarray(c.peinture(unite, v)), gains if c.base(v) == "ne" else None)
    K = np.load(c.dossier(unite) / v / "pieces.npz")
    grand = Image.new("RGBA", (c.RES, c.RES))
    s = s.resize((round(s.width * float(K["ech"])), round(s.height * float(K["ech"]))), Image.LANCZOS)
    grand.paste(s, (round(float(K["tr"][0])), round(float(K["tr"][1]))), s)  # même échelle : têtes et bustes se comparent directement
    boite = (190, 190, 850, 936)
    if v in c.BASE:
        grand, boite = grand.transpose(Image.FLIP_LEFT_RIGHT), (c.RES - 850, 190, c.RES - 190, 936)
    for k, f in enumerate((None, 1, 13, 25, 37)):
        colle(W, cadre(grand if f is None else case(unite, sortie, v, f, gains, c.RES), 460, 520, boite), k * 460, r * 520)
ImageDraw.Draw(W).line((460, 0, 460, W.height), fill=(255, 255, 255), width=3)
W.save(out / "dessin.png")

with ThreadPoolExecutor(8) as ex:
    T = dict(ex.map(lambda a: (a, case(unite, sortie, a[0], a[1], gains, c.RES)), [(v, f) for v in c.VUES for f in range(1, N + 1, 2)]))
J_ = Image.new("RGB", (8 * 300, 6 * 216), c.FOND)
for v in c.VUES:
    W = Image.new("RGB", (8 * 280, 3 * 280), c.FOND)
    x0 = c.RES - 880 if v in c.BASE else 180
    for f in range(1, N + 1, 2):
        k = (f - 1) // 2
        colle(W, cadre(T[v, f], 280, 280, (x0, 210, x0 + 700, 910)), k % 8 * 280, k // 8 * 280)
        if v not in c.BASE:
            colle(J_, cadre(T[v, f], 300, 216, (345, 580, 775, 890)), k % 8 * 300, (3 * (v == "ne") + k // 8) * 216)
    W.save(out / f"poses_{v}.png")
J_.save(out / "jambes.png")

faux = sum(not r["ok"] for r in res)
print(f"CONTROLES ok={faux == 0} total={len(res)} a_revoir={faux} ; à regarder : {out / 'dessin.png'}, poses_se.png, poses_sw.png, poses_ne.png, poses_nw.png, jambes.png, gros_plan.webm")
