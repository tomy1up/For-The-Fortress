"""Chemins, réglages et petites fonctions partagés par la chaîne d'animation. Importé par Python et par Blender (qui n'a que numpy)."""
import json
import os
from pathlib import Path

import numpy as np

ICI = Path(__file__).resolve().parent
DEPOT = ICI.parents[2]
OUTILS = DEPOT.parent / ".tools"
UNITES = DEPOT / "design" / "unites_3d"
TRAVAIL = Path(os.environ.get("ANIMATION_TRAVAIL", OUTILS / "animation_3d"))  # un autre dossier isole un essai du rendu d'une autre session
JEU = DEPOT / "prototype" / "assets" / "animations"
BLENDER = OUTILS / "blender-4.5.18-windows-x64" / "blender.exe"
GODOT = OUTILS / "Godot-4.7.2" / "Godot_v4.7.2-stable_win64_console.exe"

VUES = ("se", "sw", "ne", "nw")
# Les vues tournées vers la gauche sont travaillées retournées, regard à droite, avec les réglages de leur vue de base, puis remises à
# l'endroit. Dans ce repère, « .R » désigne le bras proche : c'est le bras gauche du personnage. L'arme reste donc dans la même main.
BASE = {"sw": "se", "nw": "ne"}
POSES = 48
RES, ORTHO = 1024, 17.0  # image de rendu et largeur du champ, communs à toutes les unités
APPUI_Y = 1 - 51 / 256  # hauteur du point au sol dans l'image de rendu
FOND = (82, 104, 92)

# Pièces de la peinture et couleur de chacune dans la carte des pièces (pieces_se.png, pieces_ne.png)
PIECES = {
    "tete": (230, 25, 75), "buste": (60, 180, 75), "jupe": (145, 30, 180),
    "bras.R": (245, 130, 48), "avant.R": (255, 225, 25), "main.R": (128, 128, 0),
    "bras.L": (0, 130, 200), "avant.L": (70, 240, 240), "main.L": (0, 0, 128),
    "cuisse.R": (240, 50, 230), "cuisse.L": (250, 190, 212), "botte.R": (128, 0, 0), "botte.L": (170, 110, 40),
    "arme": (128, 128, 128), "manche": (255, 255, 255), "bouclier": (170, 255, 195), "cape": (0, 90, 40),
}
JAMBES = ("cuisse", "botte")  # remplacées par les jambes en volume
NOMS = [p for p in PIECES if p != "manche"]  # le manche fait partie de l'arme
DERRIERE = ("cape",)  # pièces du haut du corps qui pendent derrière les jambes : premières dans « couches »


def x_pieds(unite, sortie, vue, f, ide, vus):
    """Abscisses des pieds. Un bouclier posé devant, aussi bas qu'eux, passait pour un pied : on lit alors les jambes seules."""
    y, x = np.nonzero(vus)
    bas = y.max() - .10 * np.ptp(y)
    b = np.nonzero((ide[..., 3] > 127) & (np.round(ide[..., 0] / 15.) == NOMS.index("bouclier") + 1))[0]
    if len(b) and b.max() > bas:
        y, x = np.nonzero(np.load(dossier(unite, sortie, base(vue)) / f"jambes_{f:02d}.npz")["id"])
        bas = y.max() - .10 * (np.nonzero(vus)[0].max() - np.nonzero(vus)[0].min())
    return x[y > bas]


def fusion(base, dessus):
    """Réglages de l'unité posés sur les réglages par défaut, clé par clé."""
    if not (isinstance(base, dict) and isinstance(dessus, dict)):
        return dessus
    return {**base, **{k: fusion(base[k], v) if k in base else v for k, v in dessus.items()}}


def derriere(vu):
    """Pièces qui passent derrière les jambes dans cette vue. « cape_devant » : de dos, la cape couvre le dos et l'arrière des jambes.
    « derriere » en ajoute, par exemple ["bouclier"] de dos."""
    return (() if vu.get("cape_devant") else DERRIERE) + tuple(vu.get("derriere", ()))


def base(vue):
    return BASE.get(vue, vue)


def autre(nom):
    """bras.R <-> bras.L"""
    return nom[:-1] + {"L": "R", "R": "L"}[nom[-1]] if nom[-2:] in (".L", ".R") else nom


def retourne(cfg, vue):
    """Réglages d'une vue tournée vers la gauche : ceux de sa vue de base, droite et gauche du personnage échangées."""
    b = BASE[vue]
    v = cfg["vues"][b]
    st = {k: ([-a[0], *a[1:]] if k.split(".")[0] in ("bras", "avantbras", "main") else a) for k, a in v["statique"].items()}
    st = {k: st[autre(k)] if k.split(".")[0] in ("bras", "avantbras", "main") else st[k] for k in st}
    v = fusion({**v, "statique": st}, cfg["vues"].get(vue, {}))
    art = cfg["modele"]["articulations"]
    if any(k.endswith(".L") for k in art):  # données des deux côtés : le modèle est retourné, elles aussi
        art = {autre(k): (768 - x, y) for k, (x, y) in art.items()}
    return {**cfg, "vues": {**cfg["vues"], vue: v},
            "jambes": {**cfg["jambes"], vue: fusion(cfg["jambes"][b], cfg["jambes"].get(vue, {}))},
            "attaches": {k: autre(m) for k, m in cfg["attaches"].items()},
            "marche": {**cfg["marche"], "ampl": {autre(k): a for k, a in cfg["marche"]["ampl"].items()}},
            "modele": {**cfg["modele"], "articulations": art}}


def charge(unite, vue=None):
    defauts = json.loads((ICI / "defauts.json").read_text(encoding="utf-8"))
    propre = json.loads((UNITES / unite / "unite.json").read_text(encoding="utf-8"))
    cfg = fusion(defauts, propre)
    return retourne(cfg, vue) if vue in BASE else cfg


def source(unite, nom):
    return UNITES / unite / nom


def dossier(unite, *sous):
    d = TRAVAIL.joinpath(unite, *sous)
    d.mkdir(parents=True, exist_ok=True)
    return d


def film_lisible(brut, sortie):
    """Passe en H.264 une vidéo écrite par OpenCV (« mp4v », que seul VLC lit), puis efface le brut."""
    import subprocess
    p = subprocess.run([str(BLENDER), "-b", "--factory-startup", "--python-exit-code", "1", "--python", str(ICI / "b_video.py"), "--", str(brut), str(sortie)],
                       capture_output=True, text=True, encoding="utf-8", errors="replace", creationflags=getattr(subprocess, "CREATE_NO_WINDOW", 0))
    if "FILM " not in p.stdout:
        raise SystemExit("ECHEC b_video.py\n" + (p.stdout + p.stderr)[-2000:])
    Path(brut).unlink()


# --- images (cv2 et PIL ne sont chargés que hors de Blender)
def cv():
    import cv2
    return cv2


def lire(chemin):
    from PIL import Image
    return np.array(Image.open(chemin).convert("RGBA"))


def peinture(unite, vue):
    """Peinture d'une vue, dans le repère de travail (regard à droite)."""
    im = lire(source(unite, f"peinture_{vue}.png"))
    return im[:, ::-1].copy() if vue in BASE else im


def entiere(unite, vue, piece):
    """Pièce peinte en entier, y compris ce que ses voisines cachent (« entiere_sw_bras.R.png », facultatif), ou rien."""
    f = source(unite, f"entiere_{vue}_{autre(piece) if vue in BASE else piece}.png")
    if not f.exists():
        return None
    im = lire(f)
    return im[:, ::-1].copy() if vue in BASE else im


def pieces(unite, vue):
    """Carte des pièces d'une vue, dans le repère de travail : numéro de pièce et masque du manche."""
    num, manche = carte_vers_pieces(lire(source(unite, f"pieces_{vue}.png")))
    if vue not in BASE:
        return num, manche
    table = np.array([0] + [NOMS.index(autre(p)) + 1 for p in NOMS])
    return table[num][:, ::-1].copy(), manche[:, ::-1].copy()


def ecrire(chemin, tableau):
    from PIL import Image
    Image.fromarray(np.clip(tableau, 0, 255).astype(np.uint8)).save(chemin)


def ouvriers(voulus, go):
    """Nombre de processus à lancer ensemble, d'après la mémoire encore libre (go : ce qu'en demande chacun)."""
    import ctypes
    m = (ctypes.c_ulonglong * 8)()
    ctypes.c_ulong.from_buffer(m).value = 64
    if os.name != "nt" or not ctypes.windll.kernel32.GlobalMemoryStatusEx(ctypes.byref(m)):
        return voulus
    libre = min(m[2], m[4]) / 2 ** 30  # mémoire vive et mémoire engageable
    return max(2, min(voulus, int((libre - 3) / go)))


def clarte(rgb, cfg):
    """Valeur qui sépare la couleur du trait noir. trait.clarte (1 par défaut) la relève pour une unité sombre, dont l'armure passerait pour du trait."""
    return rgb.max(-1) * cfg["trait"].get("clarte", 1)


def disque(k):
    return cv().getStructuringElement(cv().MORPH_ELLIPSE, (k, k))


def flou(a, s):
    return cv().GaussianBlur(np.asarray(a, np.float32), (0, 0), s)


def morpho(m, operation, k):
    """Ouverture (« open ») ou fermeture (« close ») d'un masque, sans effet de bord."""
    op = {"open": cv().MORPH_OPEN, "close": cv().MORPH_CLOSE}[operation]
    return cv().morphologyEx(np.pad(m, 20).astype(np.uint8), op, disque(k))[20:-20, 20:-20] > 0


def dilate(m, k):
    return cv().dilate(m.astype(np.uint8), disque(k)) > 0


def profondeur(m):
    """Distance de chaque pixel du masque à son bord."""
    return cv().distanceTransform(np.pad(m, 1).astype(np.uint8), cv().DIST_L2, 5)[1:-1, 1:-1]


def distance(m):
    """Distance de chaque pixel au masque."""
    return cv().distanceTransform((~m).astype(np.uint8), cv().DIST_L2, 5)


def prolonge(image, connu):
    """Étend les valeurs connues à toute l'image : chaque pixel prend celle du pixel connu le plus proche."""
    c = cv()
    _, lb = c.distanceTransformWithLabels((~connu).astype(np.uint8), c.DIST_L2, 5, labelType=c.DIST_LABEL_PIXEL)
    y, x = np.nonzero(connu)
    table = np.zeros((lb.max() + 1,) + image.shape[2:], image.dtype)
    table[lb[y, x]] = image[y, x]
    return table[lb]


def carte_vers_pieces(image):
    """Carte des pièces en couleurs -> numéro de pièce (1 = première de NOMS, 0 = vide) et masque du manche."""
    noms = list(PIECES)
    coul = np.array([PIECES[n] for n in noms], np.int32)
    ecart = np.abs(image[..., None, :3].astype(np.int32) - coul).sum(-1)
    k = ecart.argmin(-1)
    vide = (image[..., 3] < 128) | (ecart.min(-1) > 60)
    num = np.array([NOMS.index("arme" if n == "manche" else n) + 1 for n in noms])[k]
    return np.where(vide, 0, num), ~vide & (k == noms.index("manche"))
