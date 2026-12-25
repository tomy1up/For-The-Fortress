"""Vidéo de comparaison, en grand : fondu de 0,15 s, chute courte, chute complète, dans les quatre directions. python geste_video.py UNITE SORTIE FICHIER.webm VITESSES   ex. : 1,1.5
Trois pas de marche puis l'élimination, aux vitesses données. Le fondu est simulé (sans les particules du jeu)."""
import json
import sys

import cv2
import numpy as np
from PIL import Image, ImageDraw, ImageFont

import commun as c
from geste import DEPART

unite, sortie, fichier, vitesses = sys.argv[1:5]
J = json.loads((c.JEU / unite / "animation.json").read_text(encoding="utf-8"))
G, N, T = 256, 48, 240
marche = {v: Image.open(c.JEU / unite / f"walk_{v}.png").convert("RGBA") for v in c.VUES}
case = lambda A, k: A.crop((k * G, 0, (k + 1) * G, G))
chute = {n: {v: Image.open(c.dossier(unite, sortie, n) / f"death_{v}.png") for v in c.VUES} for n in ("courte", "complete")}
CADRES, AVANT = {"courte": 15, "complete": 48}, 36
police = ImageFont.truetype("C:/Windows/Fonts/segoeui.ttf", 22)
pas = json.loads(json.dumps(J["animations"]["walk"]["stride"])) / N * G / J["display_height"]  # px de la case par pose
SENS = {"se": (1, .5), "sw": (-1, .5), "ne": (1, -.5), "nw": (-1, -.5)}


def image(version, v, t):
    """t : seconde de combat, élimination à 0."""
    if t < 0:
        k = t * N * 1.1
        d = k * pas / 1.118
        return case(marche[v], int(DEPART - 1 + k) % N), (d * SENS[v][0], d * SENS[v][1])
    if version == "fondu":
        a = np.asarray(case(marche[v], DEPART - 1)).copy()
        a[..., 3] = (a[..., 3] * max(0, 1 - t / .15)).astype(np.uint8)
        return Image.fromarray(a), (0, 0)
    k = int(t * 60 + 1e-6)
    return (case(chute[version][v], k), (0, 0)) if k < CADRES[version] else (Image.new("RGBA", (G, G)), (0, 0))


if __name__ == "__main__":
    film = cv2.VideoWriter(fichier, cv2.VideoWriter_fourcc(*"VP90"), 60, (4 * T + 160, 3 * T + 50))
    for vit in map(float, vitesses.split(",")):
        for tour in range(3 if vit >= 1 else 1):
            t = -.6
            while t < 1.05:
                W = Image.new("RGB", (4 * T + 160, 3 * T + 50), c.FOND)
                d = ImageDraw.Draw(W)
                d.text((10, 10), f"Vitesse ×{vit:g}", font=police, fill="white")
                for r, (ver, txt) in enumerate((("fondu", "Actuel\n0,15 s"), ("courte", "Courte\n0,25 s"), ("complete", "Complète\n0,8 s"))):
                    d.text((10, 50 + r * T + 120), txt, font=police, fill="white")
                    for k, v in enumerate(("se", "sw", "ne", "nw")):
                        im, (x, y) = image(ver, v, t)
                        im = im.resize((T, T), Image.BILINEAR)
                        W.paste(im, (int(160 + k * T + x * T / G), int(50 + r * T + y * T / G)), im)
                film.write(cv2.cvtColor(np.array(W), cv2.COLOR_RGB2BGR))
                t += vit / 60
    film.release()
    print("VIDEO", fichier)
