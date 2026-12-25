"""Effet du réglage du chaman sur la difficulté : marge de la meilleure armée de la Horde, avant (règles 2) et après (règles 3), moyenne des tirages.
Usage : python analyse_marges.py <sortie> [k] [30 = seulement les missions à 30 tirages]. Affiche les missions déplacées d'au moins 3 points ou sorties de la cible (40 à 70 %) à cause du réglage."""
import collections, pathlib, random, statistics as st, sys
H = pathlib.Path(__file__).resolve().parent; name = sys.argv[1]; K = sys.argv[2] if len(sys.argv) > 2 else "100"; r = random.Random(3)
d = collections.defaultdict(dict)
for l in (H / f"{name}.txt").read_text().splitlines():
    m, s, c, k, v = l.split()
    if k == K: d[int(m), int(s)][c] = float(v)
M = sorted({m for m, _ in d}); S = {m: sorted(s for q, s in d if q == m) for m in M}
best = lambda e, rules: max(v for c, v in e.items() if c[0] != "1" or c[-1] == rules)
def ci(v): q = sorted(st.mean(r.choices(v, k=len(v))) for _ in range(2000)); return f"[{q[50]:.0f} ; {q[1949]:.0f}]"
if "30" in sys.argv[3:]: M = [m for m in M if len(S[m]) >= 30]
old = {m: [best(d[m, s], "2") for s in S[m]] for m in M}; new = {m: [best(d[m, s], "3") for s in S[m]] for m in M}
tree = lambda m, t: st.mean(max(v for c, v in d[m, s].items() if c[0] == t) for s in S[m])
cham = lambda m, R: st.mean(max(v for c, v in d[m, s].items() if c[0] == "1" and c[-1] == R) for s in S[m])
print(name, len(M), "missions, tirages", sorted({len(x) for x in S.values()}), " meilleure armée %.1f -> %.1f %%" % (st.mean(st.mean(old[m]) for m in M), st.mean(st.mean(new[m]) for m in M)), " arbre du chaman %.1f -> %.1f %%" % (st.mean(cham(m, "2") for m in M), st.mean(cham(m, "3") for m in M)))
zone = lambda x: "<40" if x < 40 else ">70" if x > 70 else "ok"
print("cible avant", collections.Counter(zone(st.mean(old[m])) for m in M), "après", collections.Counter(zone(st.mean(new[m])) for m in M))
print("mission  avant  après  écart   chaman avant -> après")
for m in M:
    a, b = st.mean(old[m]), st.mean(new[m])
    if b - a >= 3 or (b > 70 >= a): print(f"{m:5d}  {a:5.1f}  {b:5.1f} {ci(new[m])}  {b-a:+5.1f}   {cham(m,'2'):.0f} -> {cham(m,'3'):.0f}   Fureur {tree(m,'0'):.0f} Démolition {tree(m,'2'):.0f}{'   SORT DE LA CIBLE' if b > 70 >= a else '   déjà au-dessus' if a > 70 else ''}")
