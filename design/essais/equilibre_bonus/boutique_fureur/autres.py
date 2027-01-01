"""Les dix autres unités de boutique qui profitent de la Fureur, aux dégâts du jeu : même mesure que `calibrer.py` (toutes les missions, deux tirages). `python autres.py` joue puis affiche l'écart avec les armées sans boutique."""
import statistics as st
from jouer import BASE, NAMES, play, read
from calibrer import best, gap, pairs
ARMY = lambda x: [f"0:00{x}", f"0:{x}00", f"0:0{x}0", f"2:11{x}"]
from jouer import PRICE
if __name__ == "__main__":
    X = "wjlMsTAPBV"; C = {x: [c for c in ARMY(x) if PRICE[c[2]] + PRICE[c[3]] <= 150] for x in X}
    d = play("autres", [(m, s, c, 1000) for x in X for m, s in pairs(x) for c in C[x]]); ref = read("calibrage"); R = []
    for x in X:
        a, b = best(d, pairs(x), C[x], 1000), best(ref, pairs(x), BASE, 1000); e, i = gap(a, b) if x != "V" else (st.mean(a[q] - b[q] for q in a), 1.96 * st.stdev(a[q] - b[q] for q in a) / len(a) ** .5); R.append((e, i, x, st.mean(a.values()), st.mean(b.values())))
    for e, i, x, a, b in sorted(R, reverse=True): print(f"{NAMES[x]:<26} meilleure armée {a:3.0f} %, sans boutique {b:3.0f} %, écart {e:+5.1f} ± {i:.1f}")
