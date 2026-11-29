"""v0.273 : contrôle du recalage sur 30 graines neuves (31 à 60), coefficient livré en v0.272 et coefficient recalé, missions recalées seulement. Aucun réglage n'en est tiré.
Intervalles : rééchantillonnage des 30 graines (une graine = une observation). Usage : python controle_horde.py <dossier prototype figé> [workers]."""
import json, pathlib, random, statistics as st, sys
sys.stdout.reconfigure(encoding="utf-8")
src = (pathlib.Path(__file__).parent / "calibrage_horde.py").read_text(encoding="utf-8").replace('if __name__ == "__main__": main()', ""); exec(compile(src, __file__, "exec"))
OUT = HERE / "controle_horde.json"; DATA.clear(); DATA.update(json.loads(OUT.read_text(encoding="utf-8")) if OUT.exists() else {})
C = json.loads((HERE / "coefficients_horde.json").read_text(encoding="utf-8")); before = {int(m): c for m, c in C["avant"].items()}; after = {int(m): c for m, c in C["apres"].items()}
NEW = range(31, 61); M = [m for m in before if after[m] != before[m]]
measure([(m, c, s) for s in NEW for m in M for c in (before[m], after[m])], "contrôle de %d missions :" % len(M))
val = lambda m, c: [100 * v[0] for v in row(m, c, NEW)]; nul = lambda m, c: sum(v[1] == 0 for v in row(m, c, NEW)); r = random.Random(273)
ci = lambda v: (lambda b: (b[250], b[9750]))(sorted(st.mean(r.choices(v, k=len(v))) for _ in range(10000)))
B = [st.mean(val(m, before[m])[i] for m in M) for i in range(30)]; A = [st.mean(val(m, after[m])[i] for m in M) for i in range(30)]; D = [a - b for a, b in zip(A, B)]
for lab, v in (("avant", B), ("après", A), ("écart", D)): print("%s : %.1f [%.1f ; %.1f]" % (lab, st.mean(v), *ci(v)))
print("tirages sans gagnant : %d -> %d sur %d" % (sum(nul(m, before[m]) for m in M), sum(nul(m, after[m]) for m in M), 30 * len(M)))
am = {m: st.mean(val(m, after[m])) for m in M}; print("après : dans 40-70 : %d, au-dessus %s, sous 40 %s" % (sum(40 <= x <= 70 for x in am.values()), {m: round(x) for m, x in am.items() if x > 70}, {m: round(x) for m, x in am.items() if x < 40}))
for m in M: print("mission %d : %d -> %d ; %.1f -> %.1f ; sans gagnant %d -> %d" % (m, before[m], after[m], st.mean(val(m, before[m])), am[m], nul(m, before[m]), nul(m, after[m])))
