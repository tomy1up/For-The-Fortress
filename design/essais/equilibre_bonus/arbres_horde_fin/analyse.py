"""Force des arbres (PV ennemis maximaux battus, en % des PV du jeu ; meilleure des armées de chaque arbre), par réglage. `python analyse.py essai_tri.txt [essai_demo.txt …]`. Moyennes géométriques ; intervalle à 95 % sur les tirages, qui sont l'observation indépendante."""
import collections, math, pathlib, statistics as st, sys
H = pathlib.Path(__file__).resolve().parent; T = {"0": "Fureur", "1": "Maléfices", "2": "Démolition"}; BLOCS = ((1, 30), (31, 70), (71, 100), (101, 150), (151, 200))
def read(*names):
    d = collections.defaultdict(dict)  # (réglage, arbre) -> (mission, tirage) -> force
    for n in names:
        for l in (H / n).read_text().splitlines():
            x, m, s, c, v = l.split(); q = d[x, c[0]]; q[int(m), int(s)] = max(q.get((int(m), int(s)), 0), float(v))
    return d
def mean(e, keys): return math.exp(st.mean(math.log(e[k]) for k in keys))
if __name__ == "__main__":
    d = read(*sys.argv[1:]); ref = d.get(("jeu", "2"))
    for (x, t), e in sorted(d.items(), key=lambda q: (q[0][1], q[0][0] != "jeu", q[0][0])):
        out = [f"{T[t]:<10} {x:<28}"]
        for a, b in BLOCS + ((1, 200),):
            K = [k for k in e if a <= k[0] <= b]
            if K: out.append(f"{a}-{b}: {mean(e, K):5.1f} ({100*st.mean(e[k] >= 100 for k in K):3.0f} %)")
        if ref and t != "2":
            S = sorted({k[1] for k in e}); G = [100 * (mean(e, [k for k in e if k[1] == s]) / mean(ref, [k for k in e if k[1] == s]) - 1) for s in S if all(k in ref for k in e if k[1] == s)]
            if len(G) > 1: h = 1.96 * st.stdev(G) / len(G) ** .5; out.append(f"face à Démolition {st.mean(G):+.0f} % [{st.mean(G)-h:+.0f} ; {st.mean(G)+h:+.0f}]")
        print(" | ".join(out))
