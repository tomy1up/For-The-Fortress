"""Bilan du Normal, missions 64 à 200, 30 tirages : v0.349, talents renforcés seuls (tirages disponibles), puis PV et renforts recalibrés. `python bilan_normal.py`"""
import statistics as st
from tableau import H, read, now, cell, estimate, old
from premier import COEF
from reglages import NORMAL
E, d = read("final", "final_r", "final_nu", "final_nu2", "final_c"), read("apres")
KEY = {79: "100r2x8r4x2", 91: "100r2x14r4x3", 92: "c106r2x25", 101: "100r2x17", 128: "100r2x11", 131: "100r2x6", 142: "100r2x17", 151: "100r2x11", 155: "100r2x11"} # renforts comptés en entier
def key(m):
    c, r = NORMAL[m]; return KEY.get(m) or (f"c{c}" if c else "100") + "".join(f"r{t}x{n}" for t, n in sorted(r.items()))
def final(m): return cell({s: x for s, x in E[m, key(m)].items() if len(x) == 9}) if m in NORMAL else cell(now(d, m))
if __name__ == "__main__":
    R = {m: (cell(old[m]), estimate(m, now(d, m)), final(m)) for m in range(64, 201)}; assert all(r[2][2] == 30 for r in R.values()), [m for m, r in R.items() if r[2][2] != 30]
    f = lambda t: "/".join(f"{v:.0f}" for v in t)
    for lo, hi in ((64, 100), (101, 150), (151, 200), (64, 200)):
        Q = [r for m, r in R.items() if lo <= m <= hi]; print(f"{lo} à {hi} ({len(Q)} missions)")
        for i, n in enumerate(("v0.349", "talents renforcés", "recalibré")):
            print(f"  {n:<18} meilleure {st.mean(r[i][0] for r in Q):.0f} | chaman/Fureur/Démolition {f(st.mean(r[i][1][j] for r in Q) for j in range(3))} | moins de deux arbres à 40 % : {sum(sum(v >= 40 for v in r[i][1]) < 2 for r in Q)} | Démolition seule : {sum(r[i][1][2] >= 40 and max(r[i][1][:2]) < 40 for r in Q)} | au-dessus de 70 % : {sum(r[i][0] > 70.5 for r in Q)} (maximum {max(r[i][0] for r in Q):.0f}) | sous 40 % : {sum(r[i][0] < 40 for r in Q)}")
    print("\nmission réglage : v0.349 -> talents renforcés -> recalibré"); 
    for m, r in R.items(): print(f"{m:4d} {key(m) if m in NORMAL else '-':<14} " + " -> ".join(f"{x[0]:.0f} ({f(x[1])})" for x in r))
