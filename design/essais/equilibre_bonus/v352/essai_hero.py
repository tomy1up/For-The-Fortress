"""Réglages héroïques à essayer pour les missions au-dessus de 70 % : deux coefficients autour de la hausse attendue (1 % de PV ≈ 1,2 point de marge). `python essai_hero.py <première> <dernière>` écrit la liste pour `marges.py`."""
import sys
from depart_hero import start
from heroique import table
if __name__ == "__main__":
    lo, hi = map(int, sys.argv[1:3]); S = start(); out = []
    for (m, k), r in sorted(table("hero").items()):
        if not lo <= m <= hi or r[0] <= 70.5: continue
        n, h, _ = S[m]; d = (r[0] - 67.5) / 1.2
        out.append(f"{m}@" + "+".join(f"c{n}h{v}" for v in sorted({round(h * (1 + x * d / 100)) for x in (0.7, 1.3)} - {h})))
    print(",".join(out), end="")
