"""Choisit pour chaque arbre les trois meilleures armées distinctes de `selection.txt`, avec le plan de dépense 1 (moyenne géométrique des seuils, 5 missions x 2 tirages ; les plans changent le résultat de moins de 3 %) et écrit `armees.json`."""
import collections, json, math, pathlib, statistics as st
H = pathlib.Path(__file__).resolve().parent; v = collections.defaultdict(list); per = {}
for l in (H / "selection.txt").read_text().splitlines():
    _, m, f, s, c, k = l.split(); v[c].append(math.log(float(k))); per[c, m, s] = float(k)
assert {len(x) for x in v.values()} == {10}; g = {c: math.exp(st.mean(x)) for c, x in v.items()}; out = {}
for t in "012":
    r = sorted((c for c in g if c[0] == t), key=g.get, reverse=True); out[t] = [c for c in r if c.split(":")[2] == "1"][:3]
    print("arbre", t, "retenues", out[t], [(c, round(g[c], 1)) for c in r[:8]]); print("   par plan :", {p: round(max(g[c] for c in r if c.split(":")[2] == p), 1) for p in "0123"})
    print("   meilleur par mission :", {m: round(st.mean(max(per[c, m, s] for c in r) for s in ("101", "102")), 1) for m in ("25", "65", "105", "145", "185")}, "3 retenues :", {m: round(st.mean(max(per[c, m, s] for c in out[t]) for s in ("101", "102")), 1) for m in ("25", "65", "105", "145", "185")})
(H / "armees.json").write_text(json.dumps(out, indent=1))
