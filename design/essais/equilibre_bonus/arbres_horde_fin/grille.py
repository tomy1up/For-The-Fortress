"""Combine les doses mesurées par arbre (missions 80 à 200 de dix en dix, tirages 21 à 26, Normal) : PV restants par arbre, meilleure armée, missions où moins de deux arbres finissent à 40 %. `python grille.py`"""
import itertools, statistics as st
from etat import data, read, H
M = range(80, 201, 10); S = range(21, 27); base = data(); new = read(H / "normal.txt")
G = {x: read(H / f"grille_{x}.txt") for x in "ABC"}
def part(src, t): return {(m, s): max(v for c, v in src(m)[s].items() if c[0] == t) for m in M for s in S}
b = lambda m: base[m]; n = lambda m: new[m, "100"]; g = lambda x: (lambda m: G[x][m, "100"])
F = {"1 (jeu)": part(b, "0"), "1.3": part(g("A"), "0"), "1.5": part(g("B"), "0"), "1.7": part(g("C"), "0"), "2": part(n, "0")}
C = {"1.2,1.2 (jeu)": part(b, "1"), "1.2,2.4": part(n, "1"), "1.2,3": part(g("A"), "1"), "1.6,2.4": part(g("B"), "1"), "1.6,3": part(g("C"), "1")}
D = {"1.4 (jeu)": part(b, "2"), "1.3": part(g("C"), "2"), "1.2": part(g("A"), "2"), "1": part(g("B"), "2")}
avg = lambda e: st.mean(e.values()); per = lambda e: [st.mean(e[m, s] for s in S) for m in M]
if __name__ == "__main__":
    for lab, X in (("Fureur, sommet", F), ("Maléfices, fin et sommet", C), ("Démolition, sommet", D)):
        for k, e in X.items(): print(f"{lab:<25} {k:<14} restants {avg(e):3.0f}  gagnées {100*st.mean(v > 0 for v in e.values()):3.0f} %  par mission {' '.join('%3.0f' % v for v in per(e))}")
    R = []
    for (a, x), (c, y), (d, z) in itertools.product(F.items(), C.items(), D.items()):
        T = [avg(x), avg(y), avg(z)]; two = sum(sum(v >= 40 for v in q) < 2 for q in zip(per(x), per(y), per(z))); best = st.mean(max(x[k], y[k], z[k]) for k in x)
        R.append((max(T) - min(T), best, two, a, c, d, T))
    print("\nécart entre arbres | meilleure armée | missions (sur 13) avec moins de deux arbres à 40 % | Fureur ; Maléfices ; Démolition | restants")
    for lab, K in (("les plus proches, toutes doses", R), ("Démolition inchangée", [r for r in R if "jeu" in r[5]]), ("meilleure armée à 70 % au plus", [r for r in R if r[1] <= 70])):
        print(lab)
        for r in sorted(K)[:5]: print(f"  {r[0]:3.0f} | {r[1]:3.0f} | {r[2]:2d} | {r[3]} ; {r[4]} ; {r[5]} | {'/'.join('%.0f' % v for v in r[6])}")
