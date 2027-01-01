"""Calibrage des sept autres unités de la Fureur trop fortes (`autres.py`), même méthode que `calibrer.py`. `python calibrer_autres.py s:600,750 l:700,850 …` joue ces facteurs ; sans argument : tableau."""
import sys
from calibrer import *
from autres import ARMY
from jouer import PRICE
SEVEN = "slTAPBV"; ARMIES7 = {x: [c for c in ARMY(x) if PRICE[c[2]] + PRICE[c[3]] <= 150] for x in SEVEN}
if __name__ == "__main__":
    F = {a[0]: [int(k) for k in a[2:].split(",")] for a in sys.argv[1:]}
    if F: play("calibrage7", [(m, s, c, k) for x in F for m, s in pairs(x) for c in ARMIES7[x] for k in F[x]])
    d = {**read("autres"), **read("calibrage7")}; ref = read("calibrage")
    for x in SEVEN:
        b = best(ref, pairs(x), BASE, 1000)
        for k in sorted({q[3] for q in d if q[2] in ARMIES7[x]}):
            a = best(d, pairs(x), ARMIES7[x], k)
            if len(a) == len(pairs(x)): print(f"{NAMES[x]:<24} dégâts {k / 10:5.1f} % : {st.mean(a.values()):3.0f} %, sans boutique {st.mean(b.values()):3.0f} %, écart {st.mean(a[q] - b[q] for q in a):+5.1f} | " + " ".join(f"{c} {st.mean(d[q[0], q[1], c, k] for q in a):.0f}" for c in ARMIES7[x]))
