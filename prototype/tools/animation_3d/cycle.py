"""Les 48 images d'une marche, côte à côte, agrandies : à regarder une par une, dans les quatre directions, avant de montrer une unité.
python cycle.py IMAGE.png UNITE[:SORTIE] VUE x0,y0,x1,y1 ECHELLE COLONNES [DEBUT FIN]
Sans SORTIE : planche du jeu, cadre dans la case de 256. Avec SORTIE : rendu de travail, cadre dans l'image de 1024. Poses numérotées comme sur la planche, dans l'ordre où le jeu les montre.
Jambes entières : python cycle.py se.png enemy.horde.colossus:marche se 270,520,780,900 0.58 8
Un détail :       python cycle.py se.png enemy.horde.colossus se 90,140,170,220 4 6 13 24"""
import sys
from concurrent.futures import ThreadPoolExecutor

import numpy as np
from PIL import Image

import commun as c


def cases(unite, sortie, vue, debut, fin):
    if not sortie:
        planche = np.array(Image.open(c.DEPOT / "prototype/assets/animations" / unite / f"walk_{vue}.png").convert("RGBA"))
        return [planche[:, 256 * (i - 1):256 * i] for i in range(debut, fin + 1)]
    miroir = vue in c.BASE  # vues travaillées retournées, une demi-foulée plus tard
    poses = [(i - 1 + c.POSES // 2) % c.POSES + 1 if miroir else i for i in range(debut, fin + 1)]
    with ThreadPoolExecutor(8) as p:
        return [im[:, ::-1] if miroir else im for im in p.map(lambda f: c.lire(c.dossier(unite, sortie, vue) / f"image_{f:02d}.png"), poses)]


if __name__ == "__main__":
    cv = c.cv()
    image, unite, vue, cadre, echelle, colonnes = sys.argv[1:7]
    unite, _, sortie = unite.partition(":")
    x0, y0, x1, y1 = map(int, cadre.split(","))
    debut, fin = map(int, sys.argv[7:9]) if len(sys.argv) > 8 else (1, c.POSES)
    k, n, R = float(echelle), int(colonnes), []
    for i, im in enumerate(cases(unite, sortie, vue, debut, fin), debut):
        q = im[y0:y1, x0:x1].astype(np.float32)
        a = q[..., 3:] / 255
        q = np.ascontiguousarray((q[..., 2::-1] * a + np.array(c.FOND[::-1], np.float32) * (1 - a)).clip(0, 255).astype(np.uint8))
        q = cv.resize(q, None, fx=k, fy=k, interpolation=cv.INTER_AREA if k < 1 else cv.INTER_CUBIC)
        cv.putText(q, f"{vue} {i}", (4, 15), cv.FONT_HERSHEY_SIMPLEX, .45, (0, 255, 255), 1)
        q[:, -1] = q[-1] = 20
        R.append(q)
    R += [np.zeros_like(R[0])] * (-len(R) % n)
    cv.imencode(".png", np.vstack([np.hstack(R[i:i + n]) for i in range(0, len(R), n)]))[1].tofile(image)
