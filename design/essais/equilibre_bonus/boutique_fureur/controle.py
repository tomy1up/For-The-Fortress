"""Contrôle des valeurs exactes (`valeurs.json`, copie `boutique_regle`) contre les dégâts actuels, sur les tirages neufs 31 à 60. `COPIE=boutique_regle python controle.py normal|heroique|six|armees` ; `COPIE=boutique_sim python controle.py avant` pour les dégâts actuels ; sans argument : tableau.
Facteur 1000 = valeurs de la copie. Normal : toutes les missions, deux tirages. Héroïque : une mission sur six. Dégâts actuels en Normal : non rejoués ici, l'écart du calibrage (tirages 1 à 30) sert de comparaison. Six défenseurs : une mission sur cinq. `armees` : tous les ordres d'achat, pour vérifier qu'aucune autre armée ne dépasse les armées retenues."""
import sys
from calibrer import *
from calibrer_autres import ARMIES7
ARMIES = {**ARMIES, **ARMIES7}
import armees
def fresh(x, step=1, lo=None): return [(m, s) for m in range(lo or UNLOCK[x], 201) if m % step == 0 for s in seeds(m // step, 2, 31)]
SETS = {"normal": (1, 0, 0), "heroique": (6, 1, 0), "six": (5, 0, 1)}
def tasks(step, hard): return [(m, s, c, 1000) for x in ARMIES for m, s in fresh(x, step, 1 if hard else None) for c in ARMIES[x]]
def report(n, before, after, ref, step, hard):
    for x in ARMIES:
        K = fresh(x, step, 1 if hard else None); b, o, a = best(ref, K, BASE, 1000), best(before, K, ARMIES[x], 1000), best(after, K, ARMIES[x], 1000)
        if min(len(b), len(a)) < len(K) or (o and len(o) < len(K)): print(n, NAMES[x], "incomplet", len(b), len(o), len(a), len(K)); continue
        if not o: cal = {**read("calibrage"), **read("autres")}; Q = pairs(x); o = best(cal, Q, ARMIES[x], 1000); was = f"{st.mean(o.values()):3.0f} % ({gap(o, best(cal, Q, BASE, 1000))[0]:+.1f}, tirages 1 à 30)"
        else: was = f"{st.mean(o.values()):3.0f} % ({gap(o, b)[0]:+.1f})"
        e, i = gap(a, b); print(f"{n:<9} {NAMES[x]:<20} {len(K) // 2:3d} missions | sans boutique {st.mean(b.values()):3.0f} % | actuel {was} | proposé {st.mean(a.values()):3.0f} % ({e:+.1f} ± {i:.1f})")
if __name__ == "__main__":
    w = sys.argv[1] if len(sys.argv) > 1 else ""
    if w in SETS: step, hard, six = SETS[w]; play(f"regle_{w}", tasks(step, hard), hard, six)
    elif w == "avant":
        for n, (step, hard, six) in SETS.items():
            if len(sys.argv) > 2 and n not in sys.argv[2]: continue
            play(f"actuel_{n}", (tasks(step, hard) if n != "normal" else []) + [(m, s, c, 1000) for m, s in fresh("t", step) for c in BASE], hard, six)
    elif w == "armees":
        d = play("regle_armees", [(m, s, f"{t}:{o}", 1000) for x in ARMIES for m in armees.missions(x) for s in (41,) for t in "012" for o in armees.orders(x)])
        for x in ARMIES:
            K = [(m, s) for m in armees.missions(x) for s in (41,)]; C = [f"{t}:{o}" for t in "012" for o in armees.orders(x)]; f = lambda cs: st.mean(max(d[m, s, c, 1000] for c in cs) for m, s in K)
            r = sorted(C, key=lambda c: -st.mean(d[m, s, c, 1000] for m, s in K))[:6]; print(f"{NAMES[x]} : toutes {f(C):.0f} %, retenues {f(ARMIES[x]):.0f} % | " + ", ".join(f"{c} {st.mean(d[m, s, c, 1000] for m, s in K):.0f}" for c in r))
    else:
        for n, (step, hard, six) in SETS.items(): report(n, read(f"actuel_{n}"), read(f"regle_{n}"), read(f"actuel_{n}"), step, hard)
