"""État des trois arbres de la Horde en v0.347, Normal, 200 missions, 30 tirages, trois meilleures armées par arbre (données de `faciles_horde` et `v344`, aucune partie rejouée). `python etat.py`"""
import collections, pathlib, statistics as st, sys
H = pathlib.Path(__file__).resolve().parent; F = H.parent / "faciles_horde"; sys.path.insert(0, str(F))
from bilan import KEEP, read
from douze import DOUZE, setting
V344 = {4:"c119",13:"c120",24:"c118",25:"c104",26:"c110",32:"c105",57:"c109",86:"c103",97:"c107",109:"c117",112:"c125",115:"c143",118:"c104",119:"c112",149:"c111",161:"c149",165:"c146",198:"c122",56:"100r2x11",95:"100r2x17",101:"100r2x11",128:"100r2x5",142:"100r2x14"}
def data():
    """mission -> tirage -> configuration -> marge, avec les réglages publiés en v0.347"""
    a, b = read(F / "campagne.txt"), read(H.parent / "v344/normal.txt", H.parent / "v344/renforts.txt"); fin, dz = read(F / "final.txt"), read(F / "douze.txt"); D = {}
    for m in range(1, 201):
        D[m] = fin[m, KEEP[m]] if m in KEEP else dz[m, "100" + setting(m)] if m in DOUZE else a[m, "100"] if (m, "100") in a else b[m, V344.get(m, "100")]
        D[m] = {s: x for s, x in D[m].items() if len(x) == 9 and s <= 30}; assert len(D[m]) == 30, (m, len(D[m]))
    return D
def trees(e): return [st.mean(max(v for c, v in x.items() if c[0] == t) for x in e.values()) for t in "102"]
def wins(e): return [100 * st.mean(any(v > 0 for c, v in x.items() if c[0] == t) for x in e.values()) for t in "102"]
if __name__ == "__main__":
    D = data(); T = {m: trees(D[m]) for m in D}; W = {m: wins(D[m]) for m in D}; f = lambda L, q: "/".join(f"{st.mean(x[i] for x in L):3.0f}" for i in range(3))
    print("chapitre : PV restants chaman/Fureur/Démolition | parties gagnées par la meilleure armée de l'arbre | missions où l'arbre finit à 40 % ou plus | où il est le meilleur | seul au-dessus de 40 %")
    def row(lab, M):
        best = [sum(max(range(3), key=lambda i: T[m][i]) == j for m in M) for j in range(3)]; ok = [sum(T[m][j] >= 40 for m in M) for j in range(3)]; alone = [sum(T[m][j] >= 40 and sum(v >= 40 for v in T[m]) == 1 for m in M) for j in range(3)]
        print(f"{lab:>9} : {f([T[m] for m in M],0)} | {f([W[m] for m in M],0)} | {'/'.join(f'{v:3d}' for v in ok)} | {'/'.join(f'{v:3d}' for v in best)} | {'/'.join(f'{v:3d}' for v in alone)}")
    for c in range(20): row(str(c + 1), range(10 * c + 1, 10 * c + 11))
    for lab, a, b in (("1 à 30", 1, 30), ("31 à 70", 31, 70), ("71 à 100", 71, 100), ("101 à 150", 101, 150), ("151 à 200", 151, 200), ("total", 1, 200)): row(lab, range(a, b + 1))
