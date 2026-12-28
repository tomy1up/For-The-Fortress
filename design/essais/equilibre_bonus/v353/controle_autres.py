"""Contrôles en Normal, v0.349 contre jeu recalibré (mêmes missions, mêmes tirages) : unités de boutique (`boutique_*.txt`) et six défenseurs (`six_*.txt`). `python controle_autres.py`"""
import collections, pathlib, statistics as st
H = pathlib.Path(__file__).resolve().parent
def read(n):
    d = collections.defaultdict(dict)
    for l in (H / f"{n}.txt").read_text().splitlines(): m, s, c, k, v = l.split(); d[int(m), int(s)][c[:-2]] = float(v)
    return d
NAMES = {"00c": "2 haches + Hache en chaîne", "0p0": "hache, Lance-épieu, hache", "t0t": "2 Traqueurs + hache", "d0d": "2 Lanceurs doubles + hache", "20b": "chaman, hache, Brûleur", "20m": "chaman, hache, Chaman des marais", "m0m": "2 Chamans des marais + hache", "002": "base : 2 haches + chaman", "202": "base : 2 chamans + hache"}
if __name__ == "__main__":
    a, b = read("boutique_avant"), read("boutique_apres"); S = sorted(k for k in a if len(a[k]) == 9 and len(b.get(k, {})) == 9); print("boutique :", len({m for m, _ in S}), "missions,", len(S), "parties par armée")
    for c in a[S[0]]:
        x, y = [a[k][c] for k in S], [b[k][c] for k in S]; e = [q - p for p, q in zip(x, y)]; print(f"  {'Fureur' if c[0] == '0' else 'chaman'} · {NAMES[c[2:]]:<34} {st.mean(x):3.0f} -> {st.mean(y):3.0f} ({st.mean(e):+.0f} ± {1.96 * st.stdev(e) / len(e) ** .5:.0f})")
    a, b = read("six_avant"), read("six_apres"); S = sorted(k for k in a if len(a[k]) == 9 and len(b.get(k, {})) == 9); print("six défenseurs :", len({m for m, _ in S}), "missions,", len(S), "tirages")
    for n, d in (("avant", a), ("après", b)): print(f"  {n} : meilleure {st.mean(max(d[k].values()) for k in S):.0f} | chaman/Fureur/Démolition " + "/".join("%.0f" % st.mean(max(v for c, v in d[k].items() if c[0] == t) for k in S) for t in "102"))
