"""Lecture de `mesure_pyromancien.json` selon les règles écrites dans `mesure_pyromancien.py` (fixées avant les résultats). Intervalles à 95 % : rééchantillonnage des 30 graines.
Usage : python analyse_pyromancien.py"""
import json, pathlib, random, statistics as st, sys
sys.stdout.reconfigure(encoding="utf-8")
H = pathlib.Path(__file__).parent; R = random.Random(278); S = range(1, 31); M = range(65, 200, 10)
P = json.loads((H / "mesure_pyromancien.json").read_text(encoding="utf-8")); D = json.loads((H / "mesure_boutique.json").read_text(encoding="utf-8")); G = json.loads((H.parent / "v271/mesure_graines.json").read_text(encoding="utf-8"))
base = lambda m, s: G["ancien,0,normal,premiere,%d,%d" % (m, s)][0]
def ci(v): b = sorted(st.mean(R.choices(v, k=len(v))) for _ in range(10000)); return st.mean(v), b[250], b[9750]


rows = {(17, 22): {(m, s): D["0,%d,%d,15" % (m, s)] for m in M for s in S}}
for i, b in ((17, 0), (17, 4), (17, 8), (9, 8), (9, 12)): rows[(i, b)] = {(m, s): P["%d,%d,%d,%d" % (i, b, m, s)] for m in M for s in S}
print("Pyromancien humain, missions 65 à 195, Normal, première carte, 30 graines ; sans boutique : %.1f [%.1f ; %.1f]" % ci([100 * st.mean(base(m, s) for m in M) for s in S]))
for (i, b), d in rows.items():
    mean, lo, hi = ci([100 * st.mean(d[m, s][0] - base(m, s) for m in M) for s in S])
    print("  impact %2d, brûlure %2d (×2 échéances, total %2d par tir) : marge %5.1f %% ; écart %+6.1f [%+6.1f ; %+6.1f] ; parfait %3.0f %% ; sans gagnant %2.0f %% ; %s" % (
        i, b, i + 2 * b, 100 * st.mean(v[0] for v in d.values()), mean, lo, hi, 100 * st.mean(v[0] >= 0.9999 for v in d.values()), 100 * st.mean(v[1] == 0 for v in d.values()), "trop forte" if lo > 15 else "trop faible" if hi < -15 else "au niveau"))
    print("      par mission :", " ".join("%+4.0f" % (100 * st.mean(d[m, s][0] - base(m, s) for s in S)) for m in M))
