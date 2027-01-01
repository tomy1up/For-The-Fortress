"""Compare trois réglages sur les mêmes missions et 30 tirages, en combinant les parties déjà jouées (une armée ne dépend que de son arbre). `python options.py`"""
import statistics as st
from etat import data, read, H, trees
from effet import after, heroic, best
def mix(old, *parts):  # parts : (parties, arbres repris)
    return {s: {c: next((p[s][c] for p, t in parts if c[0] in t), v) for c, v in x.items()} for s, x in old.items()}
def show(lab, old, both, two):  # both : sommet doublé (normal, heroique) ; two : réglage complet (normal2, heroique2)
    M = sorted(set(both) & set(two)); print(f"\n{lab}, {len(M)} missions : {', '.join(map(str, M))}")
    O = {"v0.347": lambda m: old[m], "Fureur seule": lambda m: mix(old[m], (two[m], "0")), "Fureur + chaman doux (1,2 ; 2,4)": lambda m: mix(old[m], (two[m], "0"), (both[m], "1")), "Fureur + chaman complet (1,6 ; 2,4)": lambda m: mix(old[m], (two[m], "01"))}
    for a, b in ((1, 200), (1, 70), (71, 200)):
        Q = [m for m in M if a <= m <= b]
        if not Q or (a == 1 and b == 200 and all(m > 70 for m in Q)): continue
        for k, f in O.items():
            E = [f(m) for m in Q]; T = [trees(e) for e in E]; B = [best(e) for e in E]
            print(f"  {a}-{b} {k:<36} chaman/Fureur/Démolition {'/'.join('%.0f' % st.mean(t[i] for t in T) for i in range(3))} | meilleure {st.mean(B):.0f} | moins de deux arbres à 40 % : {sum(sum(v >= 40 for v in t) < 2 for t in T)} | au-dessus de 70 % : {sum(x > 70.5 for x in B)} sur {len(Q)}")
if __name__ == "__main__":
    show("Normal", data(), after(H / "normal.txt"), after(H / "normal2.txt")); A = after(H / "heroique.txt"); show("Héroïque", heroic(A), A, after(H / "heroique2.txt"))
