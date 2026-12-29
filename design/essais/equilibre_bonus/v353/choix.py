"""Choix du coefficient de PV en Normal : `python choix.py [cible]`. Pour chaque mission au-dessus de 70 %, interpole la marge de la meilleure armée entre les coefficients déjà joués (`apres`, `essai*`, ajustés sur les tirages communs)
et propose le plus petit coefficient qui ramène à la cible (68 % par défaut). Affiche la partie témoin la plus proche."""
import sys, collections
from tableau import H, read, now, cell, estimate, witness, old
from premier import COEF
ESSAIS = sorted(p.stem for p in H.glob("essai*.txt"))
def points(m, d, dd): # coefficient -> (meilleure, arbres, tirages)
    P = {COEF[m-1]: estimate(m, now(d, m))}
    for (n, k), e in dd.items():
        if n == m and k[0] == "c" and "r" not in k:
            y = now(dd, m, k, demo=False)
            if y: P[int(k[1:])] = estimate(m, y)
    return dict(sorted(P.items()))
if __name__ == "__main__":
    target = float(sys.argv[1]) if len(sys.argv) > 1 else 68
    d, dd, w = read("apres"), read(*ESSAIS), witness("temoin"); out = []
    for m in range(64, 201):
        P = points(m, d, dd); c = sorted(P)
        if P[c[0]][0] <= 70.5: continue
        W = {(round(COEF[m-1] * int(k) / 100) if k[0] != "c" else int(k[1:])): v for k, v in w[m].items() if "r" not in k}
        good = next((x for x in c if P[x][0] <= target + 2), None); pick = None
        lo = [x for x in c if P[x][0] > target]; hi = [x for x in c if P[x][0] <= target]
        if hi and lo and min(hi) > max(x for x in lo if x < min(hi)) if hi and any(x < min(hi) for x in lo) else False:
            a, b = max(x for x in lo if x < min(hi)), min(hi); pick = round(a + (b - a) * (P[a][0] - target) / (P[a][0] - P[b][0]) + 0.3); pick = max(a + 1, min(b, pick))
        f = lambda r: f"{r[0]:.0f} ({'/'.join('%.0f' % v for v in r[1])})"; safe = max((x for x in W if all(W[y] > 0 for y in W if y <= x)), default=None)
        out.append((m, pick, safe)); print(f"{m:4d} " + " | ".join(f"c{x} {f(P[x])}" for x in c) + f"  -> {pick}  témoin gagne jusqu'à c{safe}" + ("" if pick and safe and pick <= safe else "  *"))
    print(len(out), "missions ; sans solution par les PV :", ",".join(str(m) for m, p, s in out if not p or p > s))
