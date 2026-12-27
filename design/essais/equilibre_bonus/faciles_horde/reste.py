"""Missions de la Horde encore au-dessus de la cible en Normal, 30 tirages : 108 missions de `campagne.txt` et 64 de v344 (les vingt-huit corrigées sont dans `bilan.py` et `douze.py`). `python reste.py`"""
import collections, pathlib, statistics as st
from bilan import KEEP, H, read, line
from douze import DOUZE
V344 = {4:"c119",13:"c120",24:"c118",25:"c104",26:"c110",32:"c105",57:"c109",86:"c103",97:"c107",109:"c117",112:"c125",115:"c143",118:"c104",119:"c112",149:"c111",161:"c149",165:"c146",198:"c122",56:"100r2x11",95:"100r2x17",101:"100r2x11",128:"100r2x5",142:"100r2x14"}
a = read(H / "campagne.txt"); b = read(H.parent / "v344/normal.txt", H.parent / "v344/renforts.txt"); R = {}
for m in range(1, 201):
    if m in KEEP or m in DOUZE: continue
    e = a[m, "100"] if (m, "100") in a else b[m, V344.get(m, "100")]
    R[m] = line(e); assert R[m][3] == 30, (m, R[m][3])
print(len(R), "missions, moyenne %.1f, sous 40 %% : %d" % (st.mean(r[0] for r in R.values()), sum(r[0] < 40 for r in R.values())))
over = {m: r for m, r in R.items() if r[0] > 70.5}
for lab, f in (("nettement au-dessus (tout l'intervalle à 95 % dépasse 70 %)", lambda r: r[0] - r[1] > 70), ("au-dessus de peu", lambda r: r[0] - r[1] <= 70)):
    L = [m for m in over if f(over[m])]; print(f"{lab} : {len(L)} :", ", ".join(f"{m} ({over[m][0]:.0f})" for m in L))
