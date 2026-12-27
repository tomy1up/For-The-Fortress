"""Bilan des douze missions corrigées ensuite : avant et après, Normal, Héroïque et six défenseurs. `python douze.py`. Meilleure armée, chaman / Fureur / Démolition, (tirages)."""
import statistics as st
from applique import NEW
from bilan import H, read
DOUZE = (5, 6, 20, 31, 64, 79, 117, 136, 158, 172, 176, 194)
def line(e, R=range(1, 31)):
    E = [x for s, x in e.items() if len(x) == 9 and s in R]
    return st.mean(max(x.values()) for x in E), [st.mean(max(v for c, v in x.items() if c[0] == q) for x in E) for q in "102"], len(E)
def setting(m): return "".join(f"r{t}x{n}" for _, t, n in NEW[m][2])
if __name__ == "__main__":
    after, before, six = read(H / "douze.txt"), read(H / "campagne.txt"), read(H / "douze_six.txt")
    hard, old = read(H / "douze_h.txt"), read(H.parent / "v344/heroique.txt"); tot = []; W = range(21, 29)
    print("mission : Normal avant -> après | Héroïque avant -> après | six défenseurs, tirages 21 à 28, avant -> après")
    for m in DOUZE:
        n, h, _ = NEW[m]; r = setting(m)
        x = [line(before[m, "100"]), line(after[m, "100" + r]), line(old[m, "100"]), line(hard[m, f"c{n}h{h}{r}"]), line(six[m, "100r2x5" if m == 79 else "100"], W), line(six[m, "100" + r], W)]
        tot.append(x); t = lambda y: f"{y[0]:3.0f} ({'/'.join('%.0f' % v for v in y[1])}, {y[2]})"
        print(f"{m:4d} : {t(x[0])} -> {t(x[1])} | {t(x[2])} -> {t(x[3])} | {t(x[4])} -> {t(x[5])}")
    a = lambda i: "%.0f (%s)" % (st.mean(x[i][0] for x in tot), "/".join("%.0f" % st.mean(x[i][1][j] for x in tot) for j in range(3)))
    print("moyenne : %s -> %s | %s -> %s | %s -> %s" % tuple(a(i) for i in range(6)))
