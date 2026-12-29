"""Héroïque de la Horde, talents renforcés : marge de la meilleure armée par mission et réglage. `python heroique.py [fichier ...]` ; `--trop` : seulement les réglages au-dessus de 70 %, `--dur` : sous 40 %."""
import statistics as st, sys
from tableau import read, cell
def full(e): return {s: x for s, x in e.items() if len(x) == 9}
def table(*names): return {(m, k): cell(full(e)) for (m, k), e in read(*names).items() if full(e)}
if __name__ == "__main__":
    R = table(*([a for a in sys.argv[1:] if a[0] != "-"] or ["hero"])); f = lambda t: "/".join(f"{v:.0f}" for v in t)
    for lo, hi in ((1, 30), (31, 63), (64, 100), (101, 150), (151, 200), (1, 200)):
        Q = [r for (m, k), r in R.items() if lo <= m <= hi]
        if Q: print(f"{lo}-{hi} ({len(Q)}) meilleure {st.mean(r[0] for r in Q):.0f} | chaman/Fureur/Démolition {f(st.mean(r[1][i] for r in Q) for i in range(3))} | > 70 % : {sum(r[0] > 70.5 for r in Q)} | < 40 % : {sum(r[0] < 40 for r in Q)} | moins de deux arbres à 40 % : {sum(sum(v >= 40 for v in r[1]) < 2 for r in Q)}")
    keep = lambda r: ("--trop" not in sys.argv or r[0] > 70.5) and ("--dur" not in sys.argv or r[0] < 40)
    print(" ; ".join(f"{m} {k} {r[0]:.0f} ({f(r[1])}) x{r[2]}" for (m, k), r in sorted(R.items()) if keep(r)))
