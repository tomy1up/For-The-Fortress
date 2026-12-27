"""Seize missions à six défenseurs (SIX=1), Normal, tirages 1 à 12, mêmes tirages avant et après. `python six.py`. Meilleure armée ; chaman / Fureur / Démolition."""
import collections, statistics as st
from bilan import H
def rd(f):
    d = collections.defaultdict(lambda: collections.defaultdict(dict))
    for l in (H / f).read_text().splitlines(): m, s, c, k, v = l.split(); d[int(m)][int(s)][c] = float(v)
    return {m: {s: x for s, x in e.items() if len(x) == 9} for m, e in d.items()}
a, b = rd("six_avant.txt"), rd("six_apres.txt"); A = []; B = []
for m in sorted(set(a) & set(b)):
    S = sorted(set(a[m]) & set(b[m]))
    if len(S) < 6: continue
    f = lambda d: st.mean(max(d[m][s].values()) for s in S); t = lambda d: "/".join("%.0f" % st.mean(max(v for c, v in d[m][s].items() if c[0] == q) for s in S) for q in "102")
    A.append(f(a)); B.append(f(b)); print(f"{m:4d} ({len(S)} tirages) : {f(a):3.0f} -> {f(b):3.0f}   {t(a)} -> {t(b)}")
print("moyenne : %.0f -> %.0f sur %d missions" % (st.mean(A), st.mean(B), len(A)))
