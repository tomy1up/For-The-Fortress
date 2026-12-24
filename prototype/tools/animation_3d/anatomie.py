"""Cohérence du corps, avant tout rendu : chaque bras se suit de l'épaule à la main, et ce qui est plus près de l'œil passe devant.
python anatomie.py UNITE   (après « pose ») ; image à regarder : anatomie.png, squelette posé sur les quatre peintures."""
import itertools
import math
import sys

import numpy as np
from PIL import Image, ImageDraw

import commun as c

FRANC = .25   # au-delà, l'avant-bras vient nettement vers l'œil ou s'en éloigne nettement
COUDE, POIGNET = 150, 70  # flexions possibles, en degrés
JOINT = 16    # écart toléré entre deux pièces voisines du bras (deux contours), en px de la peinture
ATTITUDE = 50  # écart d'attitude d'un même os entre deux vues, en degrés ; les deux peintures d'origine de l'orc sont déjà à 36
LECTURE = 25  # avant-bras plus court que cela à l'image : vu dans l'axe, les distances ne se lisent plus


def angle(a, b):
    a, b = np.array(a, float), np.array(b, float)
    return math.degrees(math.acos(np.clip(a @ b / np.linalg.norm(a) / np.linalg.norm(b), -1, 1)))


def controle(unite):
    """[(contrôle, valeur, seuil, réussi, quoi faire)]"""
    res, sens = [], {}
    for v in c.VUES:
        cfg = c.charge(unite, v)
        vu, tient = cfg["vues"][v], {m: p for p, m in cfg["attaches"].items()}
        if cfg.get("deux_mains"):
            tient = {"main.R": "arme", "main.L": "arme"}
        rang = {p: i for i, p in enumerate(vu["couches"])}
        carte, _ = c.pieces(unite, v)
        la = {p: carte == c.NOMS.index(p) + 1 for p in c.NOMS if (carte == c.NOMS.index(p) + 1).any()}
        Z, K = np.load(c.dossier(unite) / f"pose_{v}.npz"), np.load(c.dossier(unite) / v / "pieces.npz")
        os_ = list(Z["os"])
        en_peinture = lambda q: (q - K["tr"]) / float(K["ech"])
        t = math.radians(-45 - vu["rot"])
        oeil = np.array([math.cos(t), math.sin(t), 0])  # direction de l'œil, dans le repère du personnage
        for s in "LR":
            vrai = "bras " + {"R": "droit", "L": "gauche"}[c.autre("x." + s)[-1] if v in c.BASE else s]
            bras, avant, main = (np.array(vu["statique"][f"{o}.{s}"], float) for o in ("bras", "avantbras", "main"))
            pb, pa, pm = f"bras.{s}", f"avant.{s}", f"main.{s}"
            dehors = np.array([1 if s == "L" else -1, 1, 1])
            sens.setdefault((vrai, "bras"), []).append(bras * dehors)
            sens.setdefault((vrai, "avant-bras"), []).append(avant * dehors)
            pres = float(avant @ oeil / np.linalg.norm(avant))
            if pa in la and pm in la and abs(pres) > FRANC:
                bon = (rang[pm] > rang[pa]) == (pres > 0)
                res.append((f"{v} {vrai}, avant-bras {'vers' if pres > 0 else 'loin de'} l'œil : main {'devant' if pres > 0 else 'derrière'} le poignet", pres, f"> {FRANC} ou < -{FRANC}", bon, "ordre des couches, ou peinture de la main"))
            if pm in tient and tient[pm] in la and pm in la:
                res.append((f"{v} {vrai}, doigts devant « {tient[pm]} »", rang[pm] - rang[tient[pm]], "> 0", rang[pm] > rang[tient[pm]], "ordre des couches"))
            e, w = angle(bras, avant), angle(avant, main)
            res.append((f"{v} {vrai}, flexion du coude (°)", e, f"<= {COUDE}", e <= COUDE, "statique"))
            res.append((f"{v} {vrai}, flexion du poignet (°)", w, f"<= {POIGNET}", w <= POIGNET, "statique"))
            a, b = en_peinture(Z["os2d"][os_.index(f"avantbras.{s}")])
            if not all(p in la for p in (pb, pa, pm)) or np.hypot(*(b - a)) < LECTURE:
                continue
            for p, q in ((pb, pa), (pa, pm)):
                trou = float(c.distance(la[p])[la[q]].min())
                res.append((f"{v} {vrai}, écart entre {p.split('.')[0]} et {q.split('.')[0]} (px)", trou, f"<= {JOINT}", trou <= JOINT, "le bras est coupé : peinture ou carte des pièces"))
            axe = (b - a) / np.hypot(*(b - a))
            if cfg.get("lame_dans_la_main"):  # dague peinte avec le poing : sans son acier, dont le milieu est bien au-dessus de la main
                rgb = c.peinture(unite, v)[..., :3].astype(int)
                la = {**la, pm: la[pm] & (rgb.max(-1) - rgb.min(-1) > .35 * rgb.max(-1)) & (rgb.max(-1) > 60)}
            m = {p: float((np.array([np.nonzero(la[p])[1].mean(), np.nonzero(la[p])[0].mean()]) - a) @ axe) for p in (pa, pm)}
            res.append((f"{v} {vrai}, main au bout de l'avant-bras (px au-delà du bracelet)", m[pm] - m[pa], "> 10", m[pm] - m[pa] > 10, "la main n'est pas dans le prolongement de l'avant-bras"))
    for (vrai, o), d in sens.items():
        e = max(angle(a, b) for a, b in itertools.combinations(d, 2))
        res.append((f"{vrai}, même attitude de l'os « {o} » dans les quatre vues, plus grand écart (°)", e, f"<= {ATTITUDE}", e <= ATTITUDE, "statique, ou peinture d'une vue"))
    return res


def planche(unite):
    W = Image.new("RGB", (4 * 520, 560), c.FOND)
    for k, v in enumerate(c.VUES):
        Z, K, mir = np.load(c.dossier(unite) / f"pose_{v}.npz"), np.load(c.dossier(unite) / v / "pieces.npz"), v in c.BASE
        os_, e, tr = list(Z["os"]), float(K["ech"]), K["tr"]
        p = Image.fromarray(c.peinture(unite, v))
        p = p.resize((round(p.width * e), round(p.height * e)), Image.LANCZOS)
        g = Image.new("RGB", (c.RES, c.RES), c.FOND)
        g.paste(p, (round(float(tr[0])), round(float(tr[1]))), p)
        d = ImageDraw.Draw(g)
        for i, o in enumerate(os_):
            if o.split(".")[0] in ("bras", "avantbras", "main"):
                (x, y), (z, w) = Z["os2d"][i]
                d.line([x, y, z, w], fill=(255, 0, 255) if (o[-1] == "L") == mir else (0, 255, 255), width=5)  # rose : bras droit
                d.ellipse([x - 7, y - 7, x + 7, y + 7], fill=(255, 255, 255))
        g = g.transpose(Image.FLIP_LEFT_RIGHT) if mir else g
        x0 = c.RES - 920 if mir else 140
        W.paste(g.crop((x0, 200, x0 + 780, 1040)).resize((520, 560), Image.LANCZOS), (k * 520, 0))
    f = c.dossier(unite) / "anatomie.png"
    W.save(f)
    return f


if __name__ == "__main__":
    r = controle(sys.argv[1])
    for nom, val, seuil, ok, quoi in r:
        if not ok or "-v" in sys.argv:
            print("ok      " if ok else "A REVOIR", f"{nom} : {val:.2f} ({seuil})", "" if ok else "-> " + quoi)
    print(f"ANATOMIE ok={all(q[3] for q in r)} total={len(r)} a_revoir={sum(not q[3] for q in r)} ; à regarder : {planche(sys.argv[1])}")
