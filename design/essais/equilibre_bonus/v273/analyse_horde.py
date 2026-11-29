"""v0.273 : bilan des 200 missions de la Horde en Héroïque, avant et après recalage, graines 1 à 30 (celles du réglage). Intervalles : rééchantillonnage des 30 graines. Usage : python analyse_horde.py."""
import json, pathlib, random, re, statistics as st, subprocess, sys
sys.stdout.reconfigure(encoding="utf-8"); H = pathlib.Path(__file__).parent; D = json.loads((H / "calibrage_horde.json").read_text()); C = json.loads((H / "coefficients_horde.json").read_text())
def table(text):
    i = text.index("const HEROIC_HP_COEFFICIENTS := ["); return [list(map(int, re.findall(r"\d+", r))) for r in re.findall(r"\[([\d,\s]+)\]", text[i:text.index("\n]", i) + 2])]
new = table((H / "../../../../prototype/scripts/campaign_catalogue.gd").read_text(encoding="utf-8")); old = table(subprocess.run(["git", "show", "7e3bc5f9:prototype/scripts/campaign_catalogue.gd"], cwd=H, capture_output=True, text=True, encoding="utf-8").stdout)
assert new[0] == old[0] and all(b <= a for a, b in zip(old[1], new[1])) and sum(a != b for a, b in zip(old[1], new[1])) == 35
assert all(new[1][int(m)-1] == c for m, c in C["apres"].items()) and min(new[1]) >= 105
print("Alliance inchangée, 35 baisses et aucune hausse pour la Horde, minimum", min(new[1])); r = random.Random(273)
ci = lambda v: (lambda b: (b[250], b[9750]))(sorted(st.mean(r.choices(v, k=30)) for _ in range(10000)))
for lab, T in (("avant", old[1]), ("après", new[1])):
    R = {m: [D["%d,%d,%d" % (m, T[m-1], s)] for s in range(1, 31)] for m in range(1, 201)}; X = {m: 100 * st.mean(v[0] for v in R[m]) for m in R}; S = [100 * st.mean(R[m][s][0] for m in R) for s in range(30)]
    print("%s : %.1f [%.1f ; %.1f] ; dans 40-70 : %d ; au-dessus %s ; sous 40 %s ; sans gagnant %d sur 6000" % (lab, st.mean(S), *ci(S), sum(40 <= x <= 70 for x in X.values()), {m: round(x, 1) for m, x in X.items() if x > 70}, {m: round(x, 1) for m, x in X.items() if x < 40}, sum(v[1] == 0 for m in R for v in R[m])))
    print("  chapitres :", " ".join("%d:%.0f" % (c + 1, st.mean(X[c*10+k] for k in range(1, 11))) for c in range(20)))
    print("  sans gagnant par mission, 4 et plus :", {m: z for m in R if (z := sum(v[1] == 0 for v in R[m])) >= 4})
    k = [int(m) for m in C["avant"] if C["avant"][m] != C["apres"][m]]; print("  35 missions : %.1f ; autres 165 : %.1f ; sans gagnant %d / %d" % (st.mean(X[m] for m in k), st.mean(X[m] for m in X if m not in k), sum(v[1] == 0 for m in k for v in R[m]), sum(v[1] == 0 for m in R if m not in k for v in R[m])))
print("baisse moyenne des 35 coefficients : %.1f points" % st.mean(old[1][m-1] - new[1][m-1] for m in range(1, 201) if old[1][m-1] != new[1][m-1]))
