"""Compare les essais de réglage (`essai_<nom>.txt`) aux autres arbres. Force = PV ennemis les plus élevés battus, meilleure des trois armées de l'arbre à chaque tirage ; moyennes géométriques ; intervalles à 95 % par rééchantillonnage des tirages.
Usage : python analyse_essai.py <nom> [référence]. La référence (Fureur, Démolition, valeurs du jeu) est `campagne.txt` ou `controle.txt`."""
import collections, math, pathlib, random, statistics as st, sys
H = pathlib.Path(__file__).resolve().parent; name = sys.argv[1]; base = sys.argv[2] if len(sys.argv) > 2 else "campagne"; r = random.Random(5)
E = lambda x: 100 * (math.exp(x) - 1); F = lambda x: math.exp(x)
def ci(v):
    q = sorted(st.mean(r.choices(v, k=len(v))) for _ in range(3000)); return "%+4.0f %% [%+4.0f ; %+4.0f]" % (E(st.mean(v)), E(q[75]), E(q[2924]))
def add(d, key, t, k): d[key][t] = max(d[key].get(t, -9), math.log(float(k)))
ref = collections.defaultdict(dict); new = collections.defaultdict(lambda: collections.defaultdict(dict)); count = collections.Counter()
for l in (H / f"{base}.txt").read_text().splitlines():
    _, m, f, s, c, k = l.split(); add(ref, (int(m), int(s)), int(c[0]), k)
for l in (H / f"essai_{name}.txt").read_text().splitlines():
    x, m, s, c, k = l.split(); add(new[x], (int(m), int(s)), int(c[0]), k); count[x] += 1
def line(lab, src, ms, ss):
    g = lambda t, m, s: src.get((m, s), {}).get(t, ref[m, s][t]) if src is not ref else ref[m, s][t]
    dif = lambda t: ci([st.mean(g(1, m, s) - g(t, m, s) for m in ms) for s in ss]); best = lambda h, m, s: max(h(t, m, s) for t in range(3))
    up = ci([st.mean(best(g, m, s) - max(ref[m, s].values()) for m in ms) for s in ss]); win = 100 * st.mean(g(1, m, s) > math.log(100) for m in ms for s in ss)
    f = [F(st.mean(g(t, m, s) for m in ms for s in ss)) for t in range(3)]
    print(f"{lab:22s} F{f[0]:4.0f} M{f[1]:4.0f} D{f[2]:4.0f}  M gagne {win:3.0f} %  M/Fureur {dif(0)}  M/Démolition {dif(2)}  meilleur arbre {up}")
for x, d in new.items():
    ms = sorted({m for m, _ in d}); ss = sorted(s for s in {s for _, s in d} if all((m, s) in d for m in ms))
    print(f"== {x} : {len(ms)} missions, {len(ss)} tirages, {count[x]} seuils"); line("valeurs du jeu", ref, ms, ss); line("essai", d, ms, ss)
    if len(sys.argv) > 3 or len(new) <= 2:
        for m in ms: line(f"  mission {m}", d, [m], ss)
    if len(ms) == 20:
        for lab, lo, hi in (("ch. 1-3", 1, 30), ("ch. 4-7", 31, 70), ("ch. 8-10", 71, 100), ("ch. 11-15", 101, 150), ("ch. 16-20", 151, 200)): q = [m for m in ms if lo <= m <= hi]; line(lab + " jeu", ref, q, ss); line(lab + " essai", d, q, ss)
