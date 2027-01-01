"""Quelles armées tirent le mieux parti de chaque unité ? Tous les ordres d'achat possibles avec l'unité (deux premières payables avec 150 or), dans les trois arbres, sur huit missions et deux tirages, dégâts à 85 %.
`python armees.py <lettres>` joue puis affiche les meilleures ; `armees_retenues.json` garde celles qui suffisent à retrouver la meilleure marge de chaque partie à un point près."""
import itertools, json, statistics as st, sys
from jouer import H, NAMES, PRICE, UNLOCK, play
def orders(x): return ["".join(o) for o in itertools.product("012" + x, repeat=3) if x in o and PRICE[o[0]] + PRICE[o[1]] <= 150]
def missions(x): a = UNLOCK[x] + 4; return [round(a + (200 - a) * i / 7) for i in range(8)]
if __name__ == "__main__":
    X = sys.argv[1]; C = {x: [f"{t}:{o}" for t in "012" for o in orders(x)] for x in X}
    d = play("armees", [(m, s, c, 850) for x in X for m in missions(x) for s in (11, 24) for c in C[x]]); p = H / "armees_retenues.json"; kept = json.loads(p.read_text()) if p.exists() else {}
    for x in X:
        K = [(m, s) for m in missions(x) for s in (11, 24)]; V = {c: [d[m, s, c, 850] for m, s in K] for c in C[x]}; best = [max(v[i] for v in V.values()) for i in range(len(K))]
        keep = [max(V, key=lambda c: st.mean(V[c]))]; top = lambda cs: [max(V[c][i] for c in cs) for i in range(len(K))]
        while st.mean(best) - st.mean(top(keep)) > 1 and len(keep) < 9: keep.append(max((c for c in V if c not in keep), key=lambda c: st.mean(top(keep + [c]))))
        kept[x] = keep; print(f"{NAMES[x]} : {len(V)} armées, meilleure de toutes {st.mean(best):.0f} %, retenues {st.mean(top(keep)):.0f} %")
        for c in keep: print("   ", c, f"{st.mean(V[c]):.0f}")
        print("    suivantes :", ", ".join(f"{c} {st.mean(V[c]):.0f}" for c in sorted(V, key=lambda c: -st.mean(V[c]))[:8]), "| meilleure par arbre (Fureur, chaman, Démolition) :", "/".join("%.0f" % max(st.mean(v) for c, v in V.items() if c[0] == t) for t in "012"))
    p.write_text(json.dumps(kept, indent=1) + "\n", encoding="utf-8")
