"""Contrôle de la v0.276 (graines neuves 31 à 60, vrai code) : écart de chaque unité changée avec l'armée sans boutique, à trois puis à six défenseurs.
Règle écrite avant les résultats (calibrage_faibles.py, règle 5) : « au niveau » sauf si tout l'intervalle à 95 % est au-delà de ±15 ; une unité hors niveau est signalée, pas corrigée."""
import json, pathlib, random, statistics as st, sys
sys.stdout.reconfigure(encoding="utf-8"); sys.argv = ["", ".", "1", "rien"]
import calibrage_faibles as C
V = pathlib.Path(C.__file__).parent; names = {t: n for n, t, _, _ in json.loads((V / "valeurs_v276.json").read_text(encoding="utf-8"))}
best = {int(t): k for t, k in json.loads((V / "coefficients_faibles.json").read_text(encoding="utf-8")).items()}
out = {}
print("Écart avec l'armée sans boutique (points de marge), 30 tirages neufs. [intervalle à 95 %]")
for t in sorted(names, key=lambda t: (C.FACTION[t], t)):
    f = C.FACTION[t]; res = {}
    for six, missions in ((False, C.measured(t)), (True, [m for m in C.SIX if m - 1 >= C.UNLOCK[t]])):
        if not missions: continue
        cell = lambda lot, u, m, s: C.DATA[C.key(lot, f, u, 1.0, six, m, s)][0]
        mean, lo, hi = C.ci([100 * st.mean(cell("controle", t, m, s) - cell("temoin", -1, m, s) for m in missions) for s in C.FRESH])
        res["six" if six else "trois"] = {"missions": len(missions), "marge": round(100 * st.mean(cell("controle", t, m, s) for m in missions for s in C.FRESH), 1), "sans": round(100 * st.mean(cell("temoin", -1, m, s) for m in missions for s in C.FRESH), 1),
            "ecart": round(mean, 1), "bas": round(lo, 1), "haut": round(hi, 1), "parfaites": round(100 * st.mean(cell("controle", t, m, s) >= 0.9999 for m in missions for s in C.FRESH), 1),
            "lecture": "trop forte" if lo > 15 else "trop faible" if hi < -15 else "au niveau"}
    out[names[t]] = {"type": t, "faction": f, "k": best.get(t), **res}
    for label, q in res.items(): print("  %-26s %-5s n=%2d marge %5.1f sans %5.1f écart %+6.1f [%+6.1f ; %+6.1f] parfaites %4.1f %%  %s" % (names[t], label, q["missions"], q["marge"], q["sans"], q["ecart"], q["bas"], q["haut"], q["parfaites"], q["lecture"]))
(V / "controle_v276.json").write_text(json.dumps(out, ensure_ascii=False, indent=1), encoding="utf-8")
