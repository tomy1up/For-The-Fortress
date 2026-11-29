"""v0.271 : synthèse de `mesure_graines.json` (30 graines, 20 missions). L'observation est la graine : moyenne par graine sur les missions, puis moyenne et intervalle de confiance à 95 % par
rééchantillonnage des graines (10 000 fois). Les différences sont appariées par graine (mêmes graines dans toutes les conditions).
Usage : python analyse_graines.py <mesure_graines.json>"""
import json, random, statistics as st, sys

data = json.load(open(sys.argv[1], encoding="utf-8"))
seeds = sorted({int(k.split(",")[5]) for k in data})
missions = sorted({int(k.split(",")[4]) for k in data})
rng = random.Random(7)


def per_seed(cond, f, mode, pol, idx=0):
    """Moyenne par graine : idx 0 marge de la meilleure composition (en points), 1 part de missions dont les 30 compositions perdent."""
    out = []
    for s in seeds:
        v = [data.get(f"{cond},{f},{mode},{pol},{m},{s}") for m in missions]
        if None in v: return None
        out.append(100 * st.mean(x[0] for x in v) if idx == 0 else 100 * st.mean(1 if x[1] == 0 else 0 for x in v))
    return out


def ci(values, n=10000):
    boots = sorted(st.mean(rng.choices(values, k=len(values))) for _ in range(n))
    return st.mean(values), boots[int(0.025 * n)], boots[int(0.975 * n)]


def show(label, values):
    m, lo, hi = ci(values)
    print(f"{label:62s} {m:6.1f}  IC 95 % [{lo:5.1f} ; {hi:5.1f}]  écart-type entre graines {st.pstdev(values):4.1f}")


conds = [("ancien", 1, "heroique", "avise"), ("ancien", 1, "heroique", "premiere"), ("nouveau", 1, "heroique", "avise"), ("nouveau", 1, "heroique", "premiere"),
         ("ancien", 1, "normal", "premiere"), ("nouveau", 1, "normal", "premiere"), ("ancien", 0, "heroique", "avise"), ("ancien", 0, "heroique", "premiere"), ("ancien", 0, "normal", "premiere")]
print(f"{len(seeds)} graines, {len(missions)} missions")
print("== Marge de la meilleure composition (points de PV de forteresse), moyenne par graine")
S = {}
for c in conds:
    v = per_seed(*c)
    if v is None: print("incomplet", c); continue
    S[c] = v
    show(" ".join(map(str, c)).replace("0 ", "Alliance ").replace("1 ", "Horde "), v)
print("== Part des parties où les 30 compositions perdent (%)")
for c in conds:
    v = per_seed(*c, idx=1)
    if v is not None: show(" ".join(map(str, c)).replace("0 ", "Alliance ").replace("1 ", "Horde "), v)
print("== Différences appariées par graine")


def diff(label, a, b):
    if a in S and b in S: show(label, [x - y for x, y in zip(S[a], S[b])])


H = ("heroique",)
diff("Horde héroïque ancien : avisé − première", ("ancien", 1, "heroique", "avise"), ("ancien", 1, "heroique", "premiere"))
diff("Horde héroïque nouveau : avisé − première", ("nouveau", 1, "heroique", "avise"), ("nouveau", 1, "heroique", "premiere"))
diff("Horde héroïque première : nouveau − ancien", ("nouveau", 1, "heroique", "premiere"), ("ancien", 1, "heroique", "premiere"))
diff("Horde héroïque avisé : nouveau − ancien", ("nouveau", 1, "heroique", "avise"), ("ancien", 1, "heroique", "avise"))
diff("Horde normal première : nouveau − ancien", ("nouveau", 1, "normal", "premiere"), ("ancien", 1, "normal", "premiere"))
diff("Alliance héroïque ancien : avisé − première", ("ancien", 0, "heroique", "avise"), ("ancien", 0, "heroique", "premiere"))
diff("Horde − Alliance, première, héroïque ancien", ("ancien", 1, "heroique", "premiere"), ("ancien", 0, "heroique", "premiere"))
diff("Horde − Alliance, avisé, héroïque ancien", ("ancien", 1, "heroique", "avise"), ("ancien", 0, "heroique", "avise"))
diff("Horde − Alliance, première, normal ancien", ("ancien", 1, "normal", "premiere"), ("ancien", 0, "normal", "premiere"))
diff("Horde − Alliance, première, héroïque nouveau (Alliance inchangée)", ("nouveau", 1, "heroique", "premiere"), ("ancien", 0, "heroique", "premiere"))
diff("Horde − Alliance, avisé, héroïque nouveau (Alliance inchangée)", ("nouveau", 1, "heroique", "avise"), ("ancien", 0, "heroique", "avise"))
