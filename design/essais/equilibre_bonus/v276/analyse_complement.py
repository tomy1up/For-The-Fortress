"""Lectures descriptives ajoutées après les résultats (elles ne changent aucun verdict de `analyse_boutique.py`) : contrôle à six unité par unité, unités de même rôle entre factions, prix de boutique.
Usage : python analyse_complement.py"""
import json, pathlib, random, statistics as st, sys
sys.stdout.reconfigure(encoding="utf-8")
H = pathlib.Path(__file__).parent; R = random.Random(277); S = range(1, 31)
D = json.loads((H / "mesure_boutique.json").read_text(encoding="utf-8")); X = json.loads((H / "mesure_boutique_six.json").read_text(encoding="utf-8")); Q = json.loads((H / "boutique_resume.json").read_text(encoding="utf-8"))
G = json.loads((H.parent / "v271/mesure_graines.json").read_text(encoding="utf-8")); base = lambda f, m, s: G["%s,%d,normal,premiere,%d,%d" % ("ancien" if f == 0 else "nouveau", f, m, s)][0]
def ci(v): b = sorted(st.mean(R.choices(v, k=len(v))) for _ in range(5000)); return "%+6.1f [%+6.1f ; %+6.1f]" % (st.mean(v), b[125], b[4875])


for f, camp in ((0, "Alliance"), (1, "Horde")):
    print("==", camp, ": à six défenseurs, écart par graine (missions 55, 115, 175, 195 ouvertes à l'unité)")
    for key, q in sorted(Q.items(), key=lambda kv: -kv[1]["ecart"]):
        if not key.startswith("%d," % f): continue
        t = int(key.split(",")[1]); M = [m for m in (55, 115, 175, 195) if m - 1 >= q["deblocage"]]
        six = [100 * st.mean(X["%d,%d,%d,%d" % (f, m, s, t)][0] - X["%d,%d,%d,-1" % (f, m, s)][0] for m in M) for s in S]
        three = [100 * st.mean(D["%d,%d,%d,%d" % (f, m, s, t)][0] - base(f, m, s) for m in M) for s in S]
        print("  %-26s n=%d  à trois %s  à six %s  | verdict à trois : %s (%+.1f)" % (q["nom"], len(M), ci(three), ci(six), q["verdict"], q["ecart"]))
print("== Même rôle, deux factions (écart de la mesure principale)")
for a, h in ((10, 16), (11, 17), (12, 18), (13, 19), (14, 20), (15, 21), (22, 26), (23, 27), (24, 28), (25, 29), (30, 33), (31, 34), (32, 35), (36, 41), (37, 42), (38, 43), (39, 44), (40, 45)):
    x, y = Q["0,%d" % a], Q["1,%d" % h]; print("  %-26s %+6.1f | %-26s %+6.1f | écart %.1f" % (x["nom"], x["ecart"], y["nom"], y["ecart"], y["ecart"] - x["ecart"]))
# Conversion indicative : recalage de l'Héroïque de la Horde (v0.273, 35 missions, graines 31 à 60).
import re
rows = re.findall(r"mission (\d+) : (\d+) -> (\d+) ; ([\d.]+) -> ([\d.]+)", (H.parent / "v273/controle_horde.txt").read_text(encoding="utf-8"))
hp = [100 * (1 - int(b) / int(a)) for _, a, b, _, _ in rows]; gain = [float(y) - float(x) for _, _, _, x, y in rows]
print("== Conversion : %d missions, PV ennemis baissés de %.1f %% en moyenne, marge +%.1f points : %.1f points de marge pour 1 %% de PV" % (len(rows), st.mean(hp), st.mean(gain), st.mean(gain) / st.mean(hp)))
text = (H.parents[2] / "Boutique_20_unites_proposition.md").read_text(encoding="utf-8")
ratio = {n.strip(): float(v.replace(",", ".")) for n, v in re.findall(r"^\| ([^|]+) \| (\d,\d\d) \| \d,\d\d \| \d,\d\d \|", text, re.M)}
names = {q["nom"].replace("'", "’"): (k, q["ecart"]) for k, q in Q.items()}
for f, camp in ((0, "Alliance"), (1, "Horde")):
    pairs = [(ratio[n], e, n) for n, (k, e) in names.items() if k.startswith("%d," % f) and n in ratio]
    print("  %s : %d unités retrouvées dans la parité de la v0.197, corrélation avec l'écart mesuré %.2f ; sans le Pyromancien %.2f" % (camp, len(pairs), st.correlation([p[0] for p in pairs], [p[1] for p in pairs]), st.correlation(*zip(*[(p[0], p[1]) for p in pairs if "Pyromancien" not in p[2]]))))
