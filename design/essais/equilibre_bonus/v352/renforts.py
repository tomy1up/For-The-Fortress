"""Missions réglées par des renforts : marges estimées (meilleure, chaman/Fureur/Démolition) sans rien, avec plus de PV, puis avec chaque renfort essayé ; partie témoin. `python renforts.py [fichiers d'essai…]`"""
import sys
from tableau import read, now, estimate, witness
from premier import COEF
from tri import plan
if __name__ == "__main__":
    d, e, w = read("apres"), read(*(sys.argv[1:] or ["essai", "essai_r"])), witness("temoin"); f = lambda r: f"{r[0]:.0f} ({'/'.join('%.0f' % v for v in r[1])})"
    for m in plan()[1]:
        K = sorted(k for n, k in e if n == m); print(f"{m} c{COEF[m-1]} {f(estimate(m, now(d, m)))} | " + " | ".join(f"{k.replace('100r', 'r')} {f(estimate(m, now(e, m, k, demo=False)))} t{w[m].get(k, -1):.0f}" for k in K))
