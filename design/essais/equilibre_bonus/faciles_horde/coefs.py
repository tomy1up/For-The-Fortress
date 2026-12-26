"""Marges par réglage : `python coefs.py <sortie> <premier tirage> <dernier tirage> [mission,…]`. Meilleure armée, chaman, Fureur, Démolition, et PV restants de la partie témoin (`temoin.txt`, 0 = perdue)."""
import collections, pathlib, statistics as st, sys
H = pathlib.Path(__file__).resolve().parent
d = collections.defaultdict(lambda: collections.defaultdict(dict)); g = {}
for l in (H / "temoin.txt").read_text().splitlines() + (H / "controle.txt").read_text().splitlines():
    m, s, c, k, v = l.split(); g[int(m), k] = float(v)
for n in sys.argv[1].split(","):
    for l in (H / f"{n}.txt").read_text().splitlines():
        m, s, c, k, v = l.split()
        if c == "ref": g[int(m), k] = float(v)
        else: d[int(m), k][int(s)][c] = float(v)
R = range(int(sys.argv[2]), int(sys.argv[3]) + 1)
want = {int(x) for x in sys.argv[4].split(",")} if len(sys.argv) > 4 else {m for m, k in d}
out = []
for (m, k), e in d.items():
    S = [s for s in R if len(e.get(s, {})) == 9]
    if m not in want or len(S) < min(4, len(R)): continue
    B = [max(e[s].values()) for s in S]; h = 1.96 * st.stdev(B) / len(B) ** .5
    T = [st.mean(max(v for c, v in e[s].items() if c[0] == t) for s in S) for t in "102"]
    out.append((m, k != "100", -st.mean(B), f"{m:4d} {k:>18} {len(S):3d} : {st.mean(B):3.0f} [{st.mean(B)-h:3.0f} ; {st.mean(B)+h:3.0f}]  cham {T[0]:3.0f} fur {T[1]:3.0f} dém {T[2]:3.0f}  témoin {g.get((m,k),-1):.0f}"))
last = 0
for o in sorted(out):
    if o[0] != last: print()
    last = o[0]; print(o[3])
