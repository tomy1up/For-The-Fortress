"""Traqueur : impact et rebond réglés séparément, une mission sur quatre et deux tirages, comparé aux armées sans boutique des mêmes parties. `COPIE=boutique_sim2 python traqueur.py <facteurs>` (voir `copie.py`)."""
import sys
from calibrer import *
SEG = [(1, 25), (26, 50), (51, 75), (76, 125), (126, 200)]
if __name__ == "__main__":
    K = [(m, s) for m, s in pairs("t") if m % 4 == 1]; F = [int(k) for k in sys.argv[1].split(",")]; C = ARMIES["t"]
    d = play("traqueur", [(m, s, c, k) for m, s in K for c in C for k in F]); ref = read("calibrage"); b = best(ref, K, BASE, 1000)
    for n, e, ks in (("calibrage", ref, (700, 750, 850, 1000)), ("traqueur", d, sorted({q[3] for q in d}))):
        for k in ks:
            a = best(e, K, C, k)
            if len(a) == len(K): print(f"{k:7d} meilleure {st.mean(a.values()):3.0f} écart {gap(a, b)[0]:+5.1f} | " + " ".join("%3.0f (%+3.0f)" % (st.mean(a[p] for p in a if lo <= p[0] <= hi), st.mean(a[p] - b[p] for p in a if lo <= p[0] <= hi)) for lo, hi in SEG))
