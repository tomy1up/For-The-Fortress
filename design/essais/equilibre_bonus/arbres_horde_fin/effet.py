"""Effet des deux réglages essayés sur les PV de forteresse restants, 30 tirages : v0.347 puis réglage. `python effet.py [normal2 …]`. La Démolition ne change pas : ses parties viennent de la v0.347."""
import statistics as st, sys
from etat import data, read, trees, wins, H, F
from bilan import KEEP
from douze import DOUZE, NEW, setting
def merge(old, new): return {s: {**x, **new[s]} for s, x in old.items()}
def best(e): return st.mean(max(x.values()) for x in e.values())
def table(name, before, after):
    print(f"\n{name} : {len(after)} missions\nmission : meilleure armée | chaman/Fureur/Démolition"); f = lambda t: "/".join(f"{v:.0f}" for v in t); R = []
    for m in sorted(after):
        a, b = before[m], merge(before[m], after[m]); R.append((m, best(a), best(b), trees(a), trees(b), wins(a), wins(b))); print(f"{m:4d} : {best(a):3.0f} -> {best(b):3.0f} | {f(trees(a))} -> {f(trees(b))}")
    for lab, L in [(name, R)] + [(f"{a} à {b}", [r for r in R if a <= r[0] <= b]) for a, b in ((1, 70), (71, 100), (101, 150), (151, 200))]:
        if not L: continue
        t = lambda i: f([st.mean(r[i][j] for r in L) for j in range(3)]); n = lambda i: "/".join(str(sum(r[i][j] >= 40 for r in L)) for j in range(3)); alone = lambda i: sum(sum(v >= 40 for v in r[i]) < 2 for r in L)
        print(f"{lab:>10} ({len(L)}) : meilleure {st.mean(r[1] for r in L):.0f} -> {st.mean(r[2] for r in L):.0f} | restants {t(3)} -> {t(4)} | gagnées {t(5)} -> {t(6)} % | à 40 % ou plus {n(3)} -> {n(4)} | moins de deux arbres à 40 % : {alone(3)} -> {alone(4)} | au-dessus de 70 % : {sum(r[1] > 70.5 for r in L)} -> {sum(r[2] > 70.5 for r in L)}")
def after(p): return {m: {s: x for s, x in e.items() if len(x) == 6} for (m, k), e in read(p).items() if sum(len(x) == 6 for x in e.values()) == 30}
def heroic(A):
    c, d = read(F / "catalogue_h.txt"), read(F / "douze_h.txt"); B = {m: c[m, "100"] for m in KEEP} | {m: d[m, f"c{NEW[m][0]}h{NEW[m][1]}{setting(m)}"] for m in DOUZE}
    return {m: {s: x for s, x in B[m].items() if len(x) == 9 and s <= 30} for m in A}
if __name__ == "__main__":
    # premier essai : talents du sommet doublés pour les deux arbres (`normal.txt`, `heroique.txt`) ; réglage proposé : Fureur ×1,5 au sommet, Maléfices 1,6 puis 2,4 (`normal2.txt`, `heroique2.txt`)
    for n in sys.argv[1:] or ("normal", "normal2", "heroique", "heroique2"):
        A = after(H / f"{n}.txt"); table(n, heroic(A) if n[0] == "h" else data(), A)
