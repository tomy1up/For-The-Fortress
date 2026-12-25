"""Chaîne d'animation des unités : de la peinture de Codex aux planches du jeu. Guide : design/Guide_animation_unites.md

python unite.py nouvelle ID "Nom"      crée le dossier de l'unité (design/unites_3d/ID)
python unite.py modele ID SOURCE.glb   allège le modèle de Tripo et rend ses vues quadrillées
python unite.py jambes ID SOURCE.glb   prend la jambe entière de l'unité dans son modèle de Tripo (unite.json, jambes_maillage)
python unite.py pieces ID              carte des pièces à partir de points, si Codex ne l'a pas livrée
python unite.py pose ID                squelette, découpe, pose fixe comparée à la peinture
python unite.py essai ID               huit poses, pour régler
python unite.py tout ID                quarante-huit poses, planches, contrôles, images et vidéo à regarder
python unite.py foulee ID              jambes seules refaites sur un corps déjà rendu, puis planches et contrôles
python unite.py installer ID           copie les planches dans le jeu, importe et valide
python unite.py combat ID              images de combat à 60 images/s, sur le bureau caché
"""
import argparse
import json
import re
import shutil
import subprocess
import sys
import time
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import commun as c

SANS_FENETRE = getattr(subprocess, "CREATE_NO_WINDOW", 0) | getattr(subprocess, "BELOW_NORMAL_PRIORITY_CLASS", 0)  # le porteur se sert du PC pendant le rendu
debut = time.time()


def dit(*mots):
    print(f"[{time.time() - debut:5.1f} s]", *mots, flush=True)


def lance(nom, commande, garde=None):
    p = subprocess.run([str(x) for x in commande], cwd=c.ICI, capture_output=True, text=True, encoding="utf-8", errors="replace", creationflags=SANS_FENETRE)
    texte = p.stdout + p.stderr
    if p.returncode or "Traceback (most recent call last)" in texte:  # Blender rend 0 même quand un script échoue
        raise SystemExit(f"ECHEC {nom}\n" + texte[-3000:])
    for l in texte.splitlines():
        if garde and re.search(garde, l):
            dit(l)
    return texte


def python(script, *args, garde=r"^(?!OpenCV).*\S"):  # OpenCV annonce à tort que VP90 n'est pas pris en charge dans un .webm
    return lance(script, [sys.executable, "-X", "utf8", script, *args], garde)


def blender(script, *args, garde=None):
    return lance(script, [c.BLENDER, "-b", "--factory-startup", "--python-exit-code", "1", "--python", script, "--", *args], garde)


def ensemble(*taches):
    with ThreadPoolExecutor(len(taches)) as ex:
        for f in [ex.submit(*t) for t in taches]:
            f.result()


def nouvelle(a):
    d = c.UNITES / a.id
    if d.exists():
        raise SystemExit(f"{d} existe déjà")
    (d / "references").mkdir(parents=True)
    modele = json.loads((c.UNITES / "enemy.horde.warrior" / "unite.json").read_text(encoding="utf-8"))["modele"]
    (d / "unite.json").write_text(json.dumps({"id": a.id, "nom": a.nom, "taille_jeu": a.taille, "modele": {"articulations": modele["articulations"]}, "vues": {"se": {}, "ne": {}}, "jambes": {}}, ensure_ascii=False, indent=2) + "\n", encoding="utf-8", newline="\n")
    dit(f"créé : {d}\nÀ déposer : references/ (face, profil, dos, arme), les quatre peintures peinture_{{se,sw,ne,nw}}.png, et si possible les cartes pieces_{{se,sw,ne,nw}}.png")


def modele(a):
    blender("b_modele.py", a.id, Path(a.source).resolve(), garde="MODELE")
    from PIL import Image, ImageDraw
    d = c.dossier(a.id, "modele")
    im = Image.open(d / "face.png").convert("RGBA")
    g = Image.new("RGB", (1536, 1536), c.FOND)
    im = im.resize((1536, 1536), Image.LANCZOS)
    g.paste(im, (0, 0), im)
    t = ImageDraw.Draw(g)
    for k in range(0, 768, 50):
        for l in (((2 * k, 0), (2 * k, 1536)), ((0, 2 * k), (1536, 2 * k))):
            t.line(l, fill=(255, 255, 255) if k % 100 == 0 else (170, 190, 180))
        t.text((2 * k + 3, 2), str(k), fill=(255, 255, 0))
        t.text((3, 2 * k + 2), str(k), fill=(255, 255, 0))
    for nom, (x, y) in c.charge(a.id)["modele"]["articulations"].items():
        t.ellipse((2 * x - 7, 2 * y - 7, 2 * x + 7, 2 * y + 7), fill=(255, 0, 255))
        t.text((2 * x + 10, 2 * y - 6), nom, fill=(255, 0, 255))
    g.save(d / "articulations.png")
    dit(f"à regarder : {d / 'articulations.png'} (points à replacer dans unite.json, modele.articulations), profil.png, dos.png")


def jambes(a):
    blender("b_jambes_maillage.py", a.id, Path(a.source).resolve(), garde="JAMBES_MAILLAGE|Error")
    dit("à activer dans unite.json : jambes.commun.maillage")


def pieces(a):
    ensemble(*[(python, "cellules.py", a.id, v) for v in c.VUES])


def pose(a):
    def vue(v):
        blender("b_squelette.py", a.id, v)
        python("decoupe.py", a.id, v)
        blender("b_corps.py", a.id, v, "fixe", "fixe")
    ensemble(*[(vue, v) for v in c.VUES])
    python("assemble.py", a.id, "fixe", "fixe", garde="xxx")
    python("anatomie.py", a.id, garde="ANATOMIE|A REVOIR")
    dit(f"à regarder : {c.dossier(a.id)}\\pose_VUE.png (squelette rose, silhouette du modèle en jaune) et fixe\\VUE ; sud-ouest et nord-ouest y sont retournées")


def rend(a, poses, lots):
    propre = c.dossier(a.id, a.sortie)
    for v in c.VUES:  # rien ne reste d'un rendu précédent
        for f in c.dossier(a.id, a.sortie, v).glob("*"):
            f.unlink()
    listes = [",".join(map(str, poses[i::lots])) for i in range(lots)]
    ensemble((python, "jambes.py", a.id, a.sortie, ",".join(map(str, poses))), *[(blender, "b_corps.py", a.id, v, a.sortie, l) for v in c.VUES for l in listes])
    python("assemble.py", a.id, a.sortie)
    return propre


def essai(a):
    pose(a)
    poses = [1, 7, 13, 19, 25, 31, 37, 43]
    d = rend(a, poses, 1)
    from PIL import Image
    from planches import case
    W = Image.new("RGB", (8 * 300, 4 * 300), c.FOND)
    for r, v in enumerate(c.VUES):
        for k, f in enumerate(poses):
            x0 = c.RES - 880 if v in c.BASE else 180
            im = case(a.id, a.sortie, v, f, c.charge(a.id)["teintes_dos"], c.RES).crop((x0, 210, x0 + 700, 910)).resize((300, 300), Image.LANCZOS)
            W.paste(im, (k * 300, r * 300), im)
    W.save(d / "essai.png")
    dit(f"à regarder : {d / 'essai.png'}, à côté de la peinture")


def foulee(a):
    """Jambes seules, sur un corps déjà rendu par « tout » : à condition que ni la peinture, ni « marche » n'aient changé."""
    ensemble(*[(python, "jambes.py", a.id, a.sortie, ",".join(map(str, range(i, c.POSES + 1, 2)))) for i in (1, 2)])
    python("assemble.py", a.id, a.sortie)
    finit(a)


def tout(a):
    pose(a)
    rend(a, list(range(1, c.POSES + 1)), 2)
    finit(a)


def finit(a):
    python("planches.py", a.id, a.sortie)
    ensemble((python, "controles.py", a.id, a.sortie), (python, "video.py", a.id, a.sortie))


def godot(*args):
    return lance("Godot", [c.GODOT, "--headless", "--path", c.DEPOT / "prototype", *args])


def autres_animations(vieux, neuf, but):
    """Animations dessinées à garder (chute, par exemple), ramenées à la case et à l'appui des nouvelles planches : même taille en jeu.
    Une planche déjà à la bonne case est gardée telle quelle : réinstaller ne l'abîme pas."""
    from PIL import Image
    L, H = neuf["animations"]["walk"]["frame_size"]
    r = {}
    for nom, d in vieux["animations"].items():
        if nom.startswith("walk"):
            continue
        im, (l, h) = Image.open(but / d["file"]).convert("RGBa"), d["frame_size"]
        im.load()
        k = vieux["display_height"] / h / (neuf["display_height"] / H)
        if [l, h] != [L, H] or abs(k - 1) > .002 or any(abs(x - y) > .5 for x, y in zip(vieux["foot"], neuf["foot"])):
            par_ligne, sortie = im.width // l, Image.new("RGBa", (d["frames"] * L, H))
            for i in range(d["frames"]):
                x, y = i % par_ligne * l, i // par_ligne * h
                case = im.crop((x, y, x + l, y + h)).resize((round(l * k), round(h * k)), Image.LANCZOS)
                bx, by = [round(n - v * k) for n, v in zip(neuf["foot"], vieux["foot"])]
                x0, y0, x1, y1 = case.getbbox() or (-bx, -by, -bx, -by)  # image vide : fin d'une disparition
                if min(bx + x0, by + y0) < 0 or bx + x1 > L or by + y1 > H:
                    raise SystemExit(f"{nom} : la pose {i + 1} déborde de la case de {L}x{H}")
                plein = Image.new("RGBa", (L, H))
                plein.paste(case, (bx, by))
                sortie.paste(plein, (i * L, 0))
            im, d = sortie, {k_: v for k_, v in d.items() if k_ != "columns"}
        r[nom] = {**d, "frame_size": [L, H]}, im.convert("RGBA")
    return r


def installer(a):
    origine, but = c.dossier(a.id, a.sortie, "planches"), c.JEU / a.id
    ancien = but / "animation.json"
    neuf, gardees = json.loads((origine / "animation.json").read_text(encoding="utf-8")), {}
    if ancien.exists():
        gardees = autres_animations(json.loads(ancien.read_text(encoding="utf-8")), neuf, but)
    but.mkdir(exist_ok=True)
    for f in list(origine.glob("walk_*.png")) + [origine / "animation.json"]:
        shutil.copy2(f, but / f.name)
    if gardees:
        neuf["animations"].update({n: r for n, (r, _) in gardees.items()})
        for r, im in gardees.values():
            im.save(but / r["file"])
        ancien.write_text(json.dumps(neuf, ensure_ascii=False, indent=2) + "\n", encoding="utf-8", newline="\n")
        dit(f"animations gardées, remises à l'échelle : {list(gardees)}")
    restes = [f.name for f in but.glob("*.png") if not (origine / f.name).exists() and f.name not in {r["file"] for r, _ in gardees.values()}]
    godot("--import")
    for f in but.glob("walk_*.png.import"):  # Godot écrit « false » pour un nouveau fichier ; le jeu réduit les images, il lui faut les niveaux
        t = f.read_text(encoding="utf-8")
        if "mipmaps/generate=false" in t:
            f.write_text(t.replace("mipmaps/generate=false", "mipmaps/generate=true"), encoding="utf-8", newline="\n")
    godot("--import")
    t = godot("--script", "res://tools/validate_animations.gd")
    dit(next((l for l in t.splitlines() if "problemes" in l), t[-500:]))
    if restes:
        dit(f"anciennes planches encore dans {but} : {restes} ; à retirer avec l'accord du porteur (liste et taille)")


def combat(a):
    """Une seconde vue par le joueur et par lot, soixante images chacune, lots en parallèle. À la vitesse V, un lot couvre V secondes de combat : espacer --secondes d'autant."""
    d = c.dossier(a.id, a.sortie, "combat_" + a.campagne)
    for f in d.glob("*.png"):
        f.unlink()

    def lot(k, t0):
        temps = ",".join((f"{a.vague}:" if a.vague else "") + f"{t0 + i * a.vitesse / 60:.4f}" for i in range(60))
        o = c.dossier(a.id, a.sortie, "combat_" + a.campagne, f"lot{k}")
        for f in o.glob("*.png"):
            f.unlink()
        lance("combat", [sys.executable, c.DEPOT / "prototype/tests/hidden_desktop.py", c.GODOT, "--path", c.DEPOT / "prototype", "--screen", "1", "--resolution", "2560x1600", "--",
                         f"--capture={o / 'w.png'}", "--capture-state=campaign_menu", f"--capture-faction={a.faction}", f"--capture-campaign={a.campagne}", "--capture-mountain-defence", f"--capture-timeline={temps}"])

    ensemble(*[(lot, k, t) for k, t in enumerate(a.secondes)])
    import cv2
    x0, y0, x1, y1 = a.cadre
    f, brut = d / "combat.mp4", d / "brut.mp4"
    film = cv2.VideoWriter(str(brut), cv2.VideoWriter_fourcc(*"mp4v"), 60, (2 * (x1 - x0), 2 * (y1 - y0)))
    n = 0
    for k in range(len(a.secondes)):
        for p in sorted((d / f"lot{k}").glob("w_*t*.png")):
            im = cv2.imdecode(__import__("numpy").fromfile(p, "uint8"), cv2.IMREAD_COLOR)[y0:y1, x0:x1]
            film.write(cv2.resize(im, None, fx=2, fy=2, interpolation=cv2.INTER_LANCZOS4))
            n += 1
    film.release()
    c.film_lisible(brut, f)
    dit(f"{n} images : {f}")


if __name__ == "__main__":
    for flux in (sys.stdout, sys.stderr):
        flux.reconfigure(encoding="utf-8")
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    s = p.add_subparsers(dest="etape", required=True)
    for nom, f in (("nouvelle", nouvelle), ("modele", modele), ("jambes", jambes), ("pieces", pieces), ("pose", pose), ("essai", essai), ("tout", tout), ("foulee", foulee), ("installer", installer), ("combat", combat)):
        q = s.add_parser(nom)
        q.set_defaults(f=f)
        q.add_argument("id")
        q.add_argument("--sortie", default="marche", help="nom du rendu ; un nouveau nom garde le précédent")
        if nom == "nouvelle":
            q.add_argument("nom")
            q.add_argument("--taille", type=float, default=34., help="hauteur du personnage en jeu, en px")
        if nom in ("modele", "jambes"):
            q.add_argument("source")
        if nom == "combat":
            q.add_argument("--campagne", default="marsh41play", help="marsh41play : sud-est, sud-ouest, nord-est ; volcano62play : nord-ouest")
            q.add_argument("--faction", default="alliance", help="camp du joueur ; ses ennemis sont ceux de l'autre camp")
            q.add_argument("--vague", type=int, default=0, help="vague jouée directement, pour une unité absente des premières (1 à 10)")
            q.add_argument("--secondes", type=lambda x: [float(y) for y in x.split(",")], default=[17., 18., 19.])
            q.add_argument("--vitesse", type=float, default=1., help="vitesse de combat filmée : 1.5 (minimum du jeu) ou 2")
            q.add_argument("--cadre", type=lambda x: [int(y) for y in x.split(",")], default=[940, 250, 1840, 810], help="x0,y0,x1,y1 dans l'écran de 2560x1600")
    a = p.parse_args()
    a.f(a)
    dit("fini", a.etape, a.id)
