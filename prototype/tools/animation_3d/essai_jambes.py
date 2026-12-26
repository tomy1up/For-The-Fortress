"""Compare des réglages de jambes sans toucher à unite.json, une ligne par réglage, en gros plan.

python essai_jambes.py UNITE SORTIE VUE POSES CADRE IMAGE.png '{}' '{"leve": 0.1}' ...
  SORTIE : rendu dont on reprend le haut du corps (souvent marche) ; VUE : se, sw, ne ou nw ; POSES : 28,30,32, comptées comme sur la planche
  CADRE  : x0,y0,x1,y1 dans l'image de 1024 ; '{}' : réglages actuels ; '{"trait": {…}}' : ceux du trait
Exemple : python essai_jambes.py enemy.horde.scout marche ne 28,30,32,34,36,38 400,480,700,860 essai.png '{}' '{"leve": 0.1}'
"""
import json
import os
import shutil
import sys
from multiprocessing import Pool

import cv2 as cv
import numpy as np

import assemble
import commun as c
import jambes

charge = c.charge
LARGEUR = 300  # px d'une vignette


def une(a):
    unite, sortie, vue, pose, n, essai, (x0, y0, x1, y1), dernier, ici = a
    base, miroir = c.base(vue), vue in c.BASE  # sw et nw : jambes de se et ne, une demi-foulée plus tard, retournées
    f = (pose - 1 + c.POSES // 2) % c.POSES + 1 if miroir else pose

    def reglee(u, v=None):
        cfg = charge(u, v)
        cfg["jambes"][base].update({k: x for k, x in essai.items() if k != "trait"})
        cfg["trait"].update(essai.get("trait", {}))
        return cfg

    c.charge = reglee
    assemble.marche.cache_clear()
    cfg, ou, source = reglee(unite), c.dossier(unite, f"essai_{ici}_{n}", vue), c.dossier(unite, sortie, vue)
    m = jambes.Marche(cfg, unite, base)
    im, ide = jambes.rendu(m, [m.jambe("L", f), m.jambe("R", f)], cfg["matieres"], np.load(c.dossier(unite, base) / "palette.npz"))
    np.savez(c.dossier(unite, f"essai_{ici}_{n}", base) / f"jambes_{f:02d}.npz", im=im, id=ide)
    for p in ("peint", "id"):
        shutil.copy(source / f"{p}_{f:02d}.png", ou)
    recu = []
    c.ecrire = lambda _, im: recu.append(np.clip(im, 0, 255).astype(np.float32))
    assemble.une((unite, ou, ou / f"peint_{f:02d}.png", False))
    q = (recu[0][:, ::-1] if miroir else recu[0])[y0:y1, x0:x1]
    al, k = q[..., 3:] / 255, LARGEUR / (x1 - x0)
    q = cv.resize(q[..., :3] * al + np.array(c.FOND, np.float32) * (1 - al), None, fx=k, fy=k, interpolation=cv.INTER_AREA if k < 1 else cv.INTER_CUBIC)
    q = np.ascontiguousarray(q.clip(0, 255).astype(np.uint8))
    cv.putText(q, f"{vue} {pose} " + ("" if dernier else json.dumps(essai)[:22]), (6, 20), cv.FONT_HERSHEY_SIMPLEX, .6, (255, 255, 0), 2)
    return cv.copyMakeBorder(q, 1, 1, 1, 1, cv.BORDER_CONSTANT, value=(255, 255, 255))


if __name__ == "__main__":
    unite, sortie, vue, poses, cadre, image = sys.argv[1:7]
    poses, cadre, essais = [int(x) for x in poses.split(",")], [int(x) for x in cadre.split(",")], [json.loads(x) for x in sys.argv[7:]]
    try:
        with Pool(c.ouvriers(12, .8)) as p:
            r = p.map(une, [(unite, sortie, vue, f, n, e, cadre, i > 0, os.getpid()) for n, e in enumerate(essais) for i, f in enumerate(poses)], chunksize=1)
    finally:
        for n in range(len(essais)):
            shutil.rmtree(c.TRAVAIL / unite / f"essai_{os.getpid()}_{n}", ignore_errors=True)
    r = np.vstack([np.hstack(r[i:i + len(poses)]) for i in range(0, len(r), len(poses))])
    cv.imwrite(image, r[..., ::-1])
    print(image, r.shape)
