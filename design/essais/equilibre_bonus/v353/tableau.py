"""Missions 64 à 200 de la Horde, Normal, trois défenseurs : marge (PV de forteresse restants, %) de la meilleure armée et des trois arbres, avant (v0.347) et après le renfort des talents (règles 4),
et réserve de PV de l'armée de référence (`temoin.txt`). `python tableau.py` affiche le tableau ; les autres scripts importent `cell`, `before`, `now`.
Démolition : même arbre avant et après, parties de la v0.347 reprises. Avec moins de 30 tirages, l'effet est mesuré sur les tirages communs puis ajouté à la marge connue sur 30."""
import collections, pathlib, statistics as st, sys
H = pathlib.Path(__file__).resolve().parent; sys.path.insert(0, str(H.parent / "arbres_horde_fin"))
from etat import data as v347
D = v347(); T = "102" # ordre d'affichage : chaman, Fureur, Démolition
def read(*names):
    d = collections.defaultdict(lambda: collections.defaultdict(dict))
    for n in names:
        p = H / f"{n}.txt"
        for l in p.read_text().splitlines() if p.exists() else []:
            m, s, c, k, v = l.split()
            if c != "ref": d[int(m), k][int(s)][c[:-2]] = float(v)
    return d
old = {m: {s: {c[:-2]: v for c, v in x.items()} for s, x in e.items() if s <= 30 and len(x) == 9} for m, e in D.items()}
def cell(e): # e : tirage -> {armée: marge}
    B = [max(x.values()) for x in e.values()]; return st.mean(B), [st.mean(max(v for c, v in x.items() if c[0] == t) for x in e.values()) for t in T], len(B)
def now(d, m, k="100", demo=True): # parties complètes : Fureur et chaman joués, Démolition jouée ou reprise de la v0.347
    out = {}
    for s, x in d.get((m, k), {}).items():
        y = {**({c: v for c, v in old[m].get(s, {}).items() if c[0] == "2"} if demo else {}), **x}
        if len(y) == 9: out[s] = y
    return out
def estimate(m, e):
    S = [s for s in e if s in old[m]]; a, b = cell({s: e[s] for s in S}), cell({s: old[m][s] for s in S}); full = cell(old[m]); clip = lambda v: max(0.0, min(100.0, v))
    if len(S) >= 30: return a
    return clip(full[0] + a[0] - b[0]), [clip(f + x - y) for f, x, y in zip(full[1], a[1], b[1])], len(S)
def witness(*names):
    w = collections.defaultdict(dict)
    for n in names:
        p = H / f"{n}.txt"
        for l in p.read_text().splitlines() if p.exists() else []:
            m, s, c, k, v = l.split(); w[int(m)][k] = float(v)
    return w
if __name__ == "__main__":
    d, w = read("apres"), witness("temoin"); R = []
    for m in range(64, 201):
        e = now(d, m)
        if len(e) < 8: print(m, "incomplet", len(e)); continue
        a, b = cell(old[m]), estimate(m, e); R.append((m, a, b)); f = lambda t: "/".join(f"{v:.0f}" for v in t)
        print(f"{m:4d} : {a[0]:3.0f} -> {b[0]:3.0f} ({b[2]:2d})  {f(a[1]):>9} -> {f(b[1]):<9} témoin " + " ".join(f"{k}:{v:.0f}" for k, v in w[m].items()))
    for lo, hi in ((64, 100), (101, 150), (151, 200), (64, 200)):
        Q = [r for r in R if lo <= r[0] <= hi]
        if Q: print(f"{lo}-{hi} ({len(Q)}) meilleure {st.mean(r[1][0] for r in Q):.0f} -> {st.mean(r[2][0] for r in Q):.0f} | arbres {'/'.join('%.0f' % st.mean(r[1][1][i] for r in Q) for i in range(3))} -> {'/'.join('%.0f' % st.mean(r[2][1][i] for r in Q) for i in range(3))} | au-dessus de 70 % : {sum(r[1][0] > 70.5 for r in Q)} -> {sum(r[2][0] > 70.5 for r in Q)} | moins de deux arbres à 40 % : {sum(sum(v >= 40 for v in r[1][1]) < 2 for r in Q)} -> {sum(sum(v >= 40 for v in r[2][1]) < 2 for r in Q)}")
