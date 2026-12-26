"""Dague éloignée de l'Éclaireur elfe, vues de dos : la cape cache la garde et le haut du gant, que la course découvre.
Écrit « entiere_ne_main.L.png » et « entiere_nw_main.R.png », prises telles quelles (vues.VUE.entieres). python caches.py
Fait par Claude Code le 26 décembre 2026, Codex étant sans quota ; à relire par lui. Rien de ce que montre la peinture n'est repeint.
Repère de travail : regard à droite, vue de gauche retournée."""
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[4] / "prototype" / "tools" / "animation_3d"))
import commun as c  # noqa: E402
import retouche as r  # noqa: E402

I = "enemy.alliance.scout"
NOIR = (8, 6, 5)
BRUN, CLAIR = (52, 34, 22), (84, 52, 32)


def visible(num):
    """Main et dague, à plus de 7 px de la cape, dont le trait les salit."""
    return (num == c.NOMS.index("main.L") + 1) & (r.loin(num == c.NOMS.index("cape") + 1) > 7)


def colle(dessous, dessus, m):
    k = np.clip(c.flou(m, 1.), 0, 1)[..., None]
    return np.dstack([dessus[..., :3] * k + dessous[..., :3] * (1 - k), np.maximum(dessous[..., 3], m * 255.)])


def main():
    for v, (dx, dy), (hx, hy) in (("ne", (0, 0), (0, 0)), ("nw", (2, 3), (18, 8))):  # décalage de la lame, puis du poing
        num, _ = c.pieces(I, v)
        P = c.peinture(I, v).astype(np.float32)
        q = lambda *p: [(x + dx, y + dy) for x, y in p]
        teinte = lambda x, y: tuple(np.median(P[y + dy - 2:y + dy + 3, x + dx - 2:x + dx + 3, :3].reshape(-1, 3), 0))
        m = r.Morceau(P.shape)
        gant = q((138, 336), (164, 320)) + [(x + hx, y + hy) for x, y in ((186, 334), (212, 346), (212, 366), (188, 376), (150, 368))]
        m.plein(gant, BRUN, CLAIR)
        m.trait(gant + gant[:1], 7, NOIR)
        gauche, arete, droite = q((111, 302), (129, 335)), q((126, 296), (143, 324)), q((140, 288), (159, 314))
        m.plein([gauche[0], arete[0], arete[1], gauche[1]], teinte(124, 306))
        m.plein([arete[0], droite[0], droite[1], arete[1]], teinte(140, 296))
        for l, e in ((gauche, 7), (droite, 7), (arete, 2)):
            m.trait(l, e, NOIR if e > 2 else (110, 104, 108))
        garde = r.courbe(q((127, 340), (148, 330), (165, 315)))
        m.trait(garde, 25, NOIR)
        m.trait(garde, 11, (222, 146, 30))
        m.trait([(x - 1, y - 2) for x, y in garde], 4, (250, 200, 84))
        o = m.image()
        if v == "nw":  # la cape n'y laisse voir que le pommeau : le poing est celui de l'autre vue de dos, presque le même dessin
            N, _ = c.pieces(I, "ne")
            Q = c.peinture(I, "ne").astype(np.float32)
            poing = visible(N) & (np.arange(Q.shape[0])[:, None] > 342)
            o = colle(o, np.roll(Q, (hy, hx), (0, 1)), np.roll(poing, (hy, hx), (0, 1)))
        z = visible(num) & (np.arange(P.shape[1])[None] < (175 if v == "nw" else 999))
        o = colle(o, P, z)
        nom = "main.L" if v == "ne" else "main.R"
        r.ecrit(o[:, ::-1] if v == "nw" else o, Path(__file__).resolve().parents[1] / f"entiere_{v}_{nom}.png", True)


if __name__ == "__main__":
    main()
