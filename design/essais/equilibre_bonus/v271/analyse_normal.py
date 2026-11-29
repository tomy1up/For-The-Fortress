"""v0.271 : synthèse de `normal_horde.json` (Normal de la Horde, meilleure des 30 compositions, première offre, tirages 7, 8 et 9), règles d'avant et versions Horde.
Usage : python analyse_normal.py <normal_horde.json> [<marges_avant.json>]"""
import json, sys, statistics as st

data = json.load(open(sys.argv[1], encoding="utf-8"))
LOW, HIGH = 0.40, 0.70


def margins(old):
    result = {}
    for m in range(1, 201):
        values = [data.get(f"{m},{s},{int(old)}") for s in (7, 8, 9)]
        if None not in values: result[m] = st.mean(values)
    return result


before, after = margins(True), margins(False)
for label, table in (("avant (règles v0.270)", before), ("après (versions Horde)", after)):
    if not table: continue
    values = list(table.values())
    inside = sum(1 for v in values if LOW <= v <= HIGH)
    above = [m for m, v in table.items() if v > HIGH]
    below = [m for m, v in table.items() if v < LOW]
    print(f"{label} : {len(values)} missions, marge moyenne {100*st.mean(values):.1f} %, {inside} dans la cible, {len(above)} au-dessus, {len(below)} en dessous")
    print("  par chapitre :", " ".join(f"{c}:{100*st.mean([table[m] for m in range(10*c-9, 10*c+1) if m in table]):.0f}" for c in range(1, 21) if any(m in table for m in range(10*c-9, 10*c+1))))
    print("  au-dessus :", above)
    print("  en dessous :", below)
if before and after:
    gaps = sorted(((after[m] - before[m], m) for m in after if m in before), reverse=True)
    print(f"écart moyen {100*st.mean(g for g, _ in gaps):+.1f} points ; plus fortes hausses :", [(m, round(100*g)) for g, m in gaps[:12]])
    print("baisses :", [(m, round(100*g)) for g, m in gaps if g < -0.05])
