"""Calibrage sur toutes les missions de chaque unité : deux tirages par mission, décalés pour que les trente servent autant ; mêmes parties sans boutique. `python calibrer.py <facteurs> <lettres>` joue (« base » : sans boutique), `python calibrer.py` affiche."""
import collections, statistics as st, sys
from jouer import BASE, NAMES, UNLOCK, play, read, seeds
ARMIES = {"t": ["0:t00", "0:00t", "0:0t0", "0:tt0", "2:11t"], "p": ["0:00p", "0:p00", "0:0p0", "2:11p"], "c": ["0:00c", "0:c00", "0:0c0", "2:11c"], "d": ["0:00d", "0:0d0", "0:d00", "2:11d"]}
def pairs(x, n=2): return [(m, s) for m in range(UNLOCK[x], 201) for s in seeds(m, n)]
def gap(a, b): # écart moyen et demi-intervalle à 95 %, le tirage étant l'unité d'observation
    g = collections.defaultdict(list)
    for q in a: g[q[1]].append(a[q] - b[q])
    v = [st.mean(x) for x in g.values()]; return st.mean(a[q] - b[q] for q in a), 2.045 * st.stdev(v) / len(v) ** .5
def best(d, K, C, k): return {q: max(d[q[0], q[1], c, k] for c in C) for q in K if all((q[0], q[1], c, k) in d for c in C)}
if __name__ == "__main__":
    if len(sys.argv) > 1:
        F = [int(f) for f in sys.argv[1].split(",")]; T = []
        for x in sys.argv[2].split(","): T += [(m, s, c, 1000) for m, s in pairs("t") for c in BASE] if x == "base" else [(m, s, c, k) for m, s in pairs(x) for c in ARMIES[x] for k in F]
        play("calibrage", T)
    d = read("calibrage")
    for x in ARMIES:
        b = best(d, pairs(x), BASE, 1000)
        for k in sorted({q[3] for q in d if q[2] in ARMIES[x]}):
            a = best(d, pairs(x), ARMIES[x], k)
            if len(a) < len(pairs(x)) or len(b) < len(a): print(NAMES[x], k, "incomplet", len(a)); continue
            e, i = gap(a, b); print(f"{NAMES[x]:<22} dégâts {k / 10:5.1f} % : meilleure armée {st.mean(a.values()):3.0f} %, sans boutique {st.mean(b.values()):3.0f} %, écart {e:+5.1f} ± {i:.1f} | " + " ".join(f"{c[0]}:{c[2:]} {st.mean(d[q[0], q[1], c, k] for q in a):.0f}" for c in ARMIES[x]))
