"""v0.270 : synthèse de la mesure du joueur ordinaire (première offre) face au joueur avisé, par faction et par chapitre.
Usage : python analyse.py <mesure.json> [tirages, ex. 1,2,3]"""
import json, pathlib, statistics as st, sys
data = json.loads(pathlib.Path(sys.argv[1]).read_text(encoding="utf-8"))
SEEDS = [int(s) for s in sys.argv[2].split(",")] if len(sys.argv) > 2 else [1, 2, 3]
LOW, HIGH = 0.40, 0.70
FACTIONS = {0: "Alliance", 1: "Horde"}


def get(m, f, s, p, kind):
    return data["%d,%d,%d,%s,%s" % (m, f, s, p, kind)]


def mission(m, f, p):
    best = [max(get(m, f, s, p, "all")) for s in SEEDS]
    wins = [sum(1 for v in get(m, f, s, p, "all") if v > 0) for s in SEEDS]
    ref = [get(m, f, s, p, "ref")[0] for s in SEEDS]
    return {"best": st.mean(best), "lost_seeds": sum(1 for b in best if b == 0), "wins": st.mean(wins), "ref": st.mean(ref),
            "ref_wins": sum(1 for r in ref if r > 0)}


summary = {}
for f in FACTIONS:
    for p in ("avise", "premiere"):
        rows = {m: mission(m, f, p) for m in range(1, 201)}
        summary[(f, p)] = rows

print("# Vue d'ensemble (200 missions, tirages %s)" % ",".join(map(str, SEEDS)))
for f, name in FACTIONS.items():
    for p, label in (("avise", "joueur avisé"), ("premiere", "première offre")):
        rows = summary[(f, p)]
        best = [r["best"] for r in rows.values()]
        print("%s, %s : meilleure composition %.0f %% en moyenne ; dans la cible %d ; sous 40 %% %d ; au-dessus de 70 %% %d ; missions perdues par les 30 compositions sur au moins un tirage %d ; tirages perdus %d/%d ; compositions gagnantes %.1f/30 ; armée de référence : %d/%d tirages gagnés, marge %.0f %%" % (
            name, label, 100 * st.mean(best), sum(1 for b in best if LOW <= b <= HIGH), sum(1 for b in best if b < LOW), sum(1 for b in best if b > HIGH),
            sum(1 for r in rows.values() if r["lost_seeds"]), sum(r["lost_seeds"] for r in rows.values()), 200 * len(SEEDS), st.mean(r["wins"] for r in rows.values()),
            sum(r["ref_wins"] for r in rows.values()), 200 * len(SEEDS), 100 * st.mean(r["ref"] for r in rows.values())))

print()
print("# Par chapitre : marge de la meilleure composition (avisé -> première offre), compositions gagnantes /30 (avisé -> première), armée de référence gagnée (avisé -> première, sur 30)")
for f, name in FACTIONS.items():
    print("## " + name)
    for c in range(1, 21):
        ms = range((c - 1) * 10 + 1, c * 10 + 1)
        a = [summary[(f, "avise")][m] for m in ms]; q = [summary[(f, "premiere")][m] for m in ms]
        print("ch %2d : %3.0f %% -> %3.0f %% (dans la cible %2d -> %2d, sous 40 %% %2d -> %2d) ; %4.1f -> %4.1f ; référence %2d -> %2d ; tirages perdus %d -> %d" % (
            c, 100 * st.mean(r["best"] for r in a), 100 * st.mean(r["best"] for r in q),
            sum(1 for r in a if LOW <= r["best"] <= HIGH), sum(1 for r in q if LOW <= r["best"] <= HIGH),
            sum(1 for r in a if r["best"] < LOW), sum(1 for r in q if r["best"] < LOW),
            st.mean(r["wins"] for r in a), st.mean(r["wins"] for r in q),
            sum(r["ref_wins"] for r in a), sum(r["ref_wins"] for r in q),
            sum(r["lost_seeds"] for r in a), sum(r["lost_seeds"] for r in q)))

print()
print("# Missions où la première offre perd avec les 30 compositions sur au moins un tirage")
for f, name in FACTIONS.items():
    lost = [(m, r["lost_seeds"], summary[(f, "avise")][m]["best"]) for m, r in summary[(f, "premiere")].items() if r["lost_seeds"]]
    print(name + " : " + (", ".join("%d (%d tirage%s, avisé %.0f %%)" % (m, n, "s" if n > 1 else "", 100 * b) for m, n, b in lost) or "aucune"))
print()
print("# Écart de marge (avisé - première offre) le plus grand")
for f, name in FACTIONS.items():
    gaps = sorted(((summary[(f, "avise")][m]["best"] - summary[(f, "premiere")][m]["best"], m) for m in range(1, 201)), reverse=True)[:8]
    print(name + " : " + ", ".join("%d (%.0f -> %.0f %%)" % (m, 100 * summary[(f, "avise")][m]["best"], 100 * summary[(f, "premiere")][m]["best"]) for _, m in gaps))
