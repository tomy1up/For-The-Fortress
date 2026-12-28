"""Sépare les missions à recalibrer : `PV` quand une hausse des PV suffit et garde deux arbres à 45 % et le troisième à 25 % (ou à sa valeur d'avant la hausse, si elle était plus basse), `renforts` sinon. `python tri.py`"""
from tableau import H, read, now, estimate, witness
from premier import COEF
from choix import points
d, dd, w = read("apres"), read("essai"), witness("temoin")
def plan():
    P, R = {}, {}
    for m in range(64, 201):
        q = points(m, d, dd); c = sorted(q)
        if q[c[0]][0] <= 70.5: continue
        a, b = c[0], c[-1]; best = None
        for x in range(a + 1, b + 1): # interpolation linéaire entre les deux coefficients joués
            t = (x - a) / (b - a); v = [q[a][0] + t * (q[b][0] - q[a][0])] + [u + t * (y - u) for u, y in zip(q[a][1], q[b][1])]
            if v[0] <= 69.5: best = (x, v); break
        s = sorted(q[a][1]); wins = {int(k[1:]) if k[0] == "c" else round(COEF[m-1] * int(k) / 100): v for k, v in w[m].items() if "r" not in k}
        safe = max((x for x in wins if all(wins[y] > 0 for y in wins if y <= x)), default=0)
        if best and best[0] <= safe and sorted(best[1][1:])[1] >= min(45, s[1]) and sorted(best[1][1:])[0] >= min(25, s[0] * 0.75): P[m] = best
        else: R[m] = (q[a], best)
    return P, R
if __name__ == "__main__":
    P, R = plan(); f = lambda v: f"{v[0]:.0f} ({'/'.join('%.0f' % x for x in v[1:])})"
    print("PV", len(P)); print(" ; ".join(f"{m} c{x} {f(v)}" for m, (x, v) in P.items()))
    print("renforts", len(R)); print(" ; ".join(f"{m} {q[0]:.0f} ({'/'.join('%.0f' % x for x in q[1])})" for m, (q, b) in R.items()))
