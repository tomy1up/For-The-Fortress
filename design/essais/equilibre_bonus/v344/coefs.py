"""Marges par coefficient essayé : `python coefs.py <sortie> <premier tirage> <dernier tirage> [mission,…]`. Meilleure armée, chaman, Fureur, Démolition (règles en vigueur), tirages complets seulement."""
import collections, pathlib, statistics as st, sys
H = pathlib.Path(__file__).resolve().parent
d = collections.defaultdict(lambda: collections.defaultdict(dict))
for l in (H / f"{sys.argv[1]}.txt").read_text().splitlines():
    m, s, c, k, v = l.split()
    if c[-1] == "3": d[int(m), k][int(s)][c] = float(v)
R = range(int(sys.argv[2]), int(sys.argv[3]) + 1)
want = {int(x) for x in sys.argv[4].split(",")} if len(sys.argv) > 4 else {m for m, k in d if k != "100"}
print("mission réglage tirages : meilleure [intervalle 95 %] chaman Fureur Démolition")
for (m, k), e in sorted(d.items(), key=lambda x: (x[0][0], x[0][1] != "100", float(x[0][1].strip("c").split("h")[0].split("r")[0]), x[0][1])):
    S = [s for s in R if len(e.get(s, {})) == 9]
    if m not in want or len(S) < 12: continue
    B = [max(e[s].values()) for s in S]; h = 1.96 * st.stdev(B) / len(B) ** .5
    t = lambda t: st.mean(max(v for c, v in e[s].items() if c[0] == t) for s in S)
    print(f"{m:4d} {k:>9} {len(S):3d} : {st.mean(B):5.1f} [{st.mean(B)-h:3.0f} ; {st.mean(B)+h:3.0f}]  {t('1'):3.0f} {t('0'):3.0f} {t('2'):3.0f}")
