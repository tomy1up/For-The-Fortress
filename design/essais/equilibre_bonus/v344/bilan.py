"""Bilan du recalibrage : avant le réglage du chaman, chaman renforcé aux PV de la v0.343, PV recalibrés et sprinters ajoutés. 30 tirages. `python bilan.py`"""
import collections, pathlib, statistics as st
H = pathlib.Path(__file__).resolve().parent
KEEP = {"normal": {4:"c119",13:"c120",24:"c118",25:"c104",26:"c110",32:"c105",57:"c109",62:"c118",86:"c103",97:"c107",109:"c117",112:"c125",115:"c143",118:"c104",119:"c112",149:"c111",161:"c149",165:"c146",198:"c122",56:"100r2x11",95:"100r2x17",101:"100r2x11",128:"100r2x5",142:"100r2x14"},
        "heroique": {27:"c118h154",34:"c122h144",37:"c119h147",92:"c103h126",56:"c100h138r2x11",95:"c100h118r2x17",101:"c124h105r2x11",109:"c117h105",128:"c122h121r2x5",142:"c107h113r2x14",161:"c149h105",191:"c123h109"}}
for name in ("normal", "heroique"):
    d = collections.defaultdict(lambda: collections.defaultdict(dict))
    for l in (H / f"{name}.txt").read_text().splitlines() + ((H / "renforts.txt").read_text().splitlines() if name == "normal" else []):
        m, s, c, k, v = l.split(); d[int(m), k][int(s)][c] = float(v)
    M = sorted(m for m, k in d if k == "100" and len(d[m, k]) >= 30)
    assert all(len(d[m, k]) == 30 for m, k in KEEP[name].items() if m in M)
    val = lambda m, k, old, t=None: st.mean(max(v for c, v in e.items() if (c[0] != "1" or c[-1] == ("2" if old else "3")) and t in (None, c[0])) for e in d[m, k].values())
    rows = {m: [(val(m, "100", True, t), val(m, "100", False, t), val(m, KEEP[name].get(m, "100"), False, t)) for t in (None, "1", "0", "2")] for m in M}
    print(f"\n{name} : {len(M)} missions à 30 tirages ; avant -> chaman renforcé -> recalibré")
    for i, t in enumerate(("meilleure armée", "chaman", "Fureur", "Démolition")): print(f"  {t} : " + " -> ".join(f"{st.mean(r[i][j] for r in rows.values()):.1f}" for j in range(3)))
    for lab, f in (("plus de 70,5 %", lambda x: x > 70.5), ("moins de 40 %", lambda x: x < 40)): print(f"  {lab} : " + " -> ".join(str(sum(f(r[0][j]) for r in rows.values())) for j in range(3)))
    print("  au-dessus à la fin :", ", ".join(f"{m} ({r[0][0]:.0f} -> {r[0][2]:.0f})" for m, r in rows.items() if r[0][2] > 70.5))
    print("  mission : meilleure (avant, renforcé, recalibré) | chaman | Fureur | Démolition")
    for m, r in rows.items():
        if m in KEEP[name] or r[0][1] > 70: print(f"  {m:4d} {KEEP[name].get(m,'-'):>9} " + " | ".join("/".join(f"{x:.0f}" for x in y) for y in r))
