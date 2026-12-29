"""Bilan de l'Héroïque, missions 1 à 200 : talents renforcés avec les PV d'avant, puis réglages retenus, sur les mêmes 30 tirages. Une mission sur quatre est aussi mesurée dans la v0.349 (`hero_avant.txt`), comparée sur ses 10 tirages : ils sont plus cléments que les 30, ne pas mélanger les deux. `python bilan_hero.py`"""
import statistics as st
from tableau import read, cell
from heroique import full
from depart_hero import start
from reglages import HERO
S = start(); H, E = read("hero"), read("hero_e"); B, D = read("hero_avant"), read("hero_depart")
def first(m): return "100" if m < 64 else f"c{S[m][0]}h{S[m][1]}"
def before(m): k = f"c{S[m][0]}h{S[m][1]}"; return {**full(H[m, first(m)]), **full(E.get((m, k), {})), **full(D.get((m, k), {}))}
def retained(m):
    h = HERO.get(m, S[m][2]); d = E.get((m, f"c{S[m][0]}h{h}")) or (H[m, first(m)] if h == S[m][1] else None)
    if h == S[m][1]: d = {**full(H[m, first(m)]), **full(d or {})}
    return full(d)
def final(m): return cell(retained(m))
if __name__ == "__main__":
    R = {m: (cell(before(m)), final(m)) for m in range(1, 201)}; f = lambda t: "/".join(f"{v:.0f}" for v in t)
    print("sans 30 tirages :", [m for m, r in R.items() if r[0][2] < 30 or r[1][2] < 30])
    for lo, hi in ((1, 30), (31, 63), (64, 100), (101, 150), (151, 200), (1, 200)):
        Q = {m: r for m, r in R.items() if lo <= m <= hi}; print(f"{lo} à {hi}"); old = {m: cell(full(B[m, "100"])) for m in Q if full(B.get((m, "100"), {}))}; same = [cell({s: x for s, x in retained(m).items() if s in full(B[m, "100"])}) for m in old]
        rows = [("v0.349, 1 sur 4 ", list(old.values())), ("recalibré, idem ", same)] + [("talents renforcés", [r[0] for r in Q.values()]), ("recalibré", [r[1] for r in Q.values()])]
        for n, L in rows: print(f"  {n:<18} meilleure {st.mean(r[0] for r in L):.0f} | chaman/Fureur/Démolition {f(st.mean(r[1][j] for r in L) for j in range(3))} | moins de deux arbres à 40 % : {sum(sum(v >= 40 for v in r[1]) < 2 for r in L)} | au-dessus de 70 % : {sum(r[0] > 70.5 for r in L)} (maximum {max(r[0] for r in L):.0f}) | sous 40 % : {sum(r[0] < 40 for r in L)} | meilleur arbre {f(sum(max(range(3), key=lambda i: r[1][i]) == j for r in L) for j in range(3))}")
    print("au-dessus de 70 % : " + " ; ".join(f"{m} h{HERO.get(m, S[m][2])} {r[1][0]:.0f} ({f(r[1][1])})" for m, r in R.items() if r[1][0] > 70.5)); print("sous 40 % :", [(m, round(r[1][0])) for m, r in R.items() if r[1][0] < 40])
    print("\nmission, coefficient héroïque v0.349 -> retenu : talents renforcés -> recalibré")
    for m, r in R.items(): print(f"{m:4d} {S[m][2]:3d} -> {HERO.get(m, S[m][2]):3d}  " + " -> ".join(f"{x[0]:.0f} ({f(x[1])})" for x in r))
