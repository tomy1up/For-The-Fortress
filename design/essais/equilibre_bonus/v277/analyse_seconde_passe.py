"""Contrôle de la v0.277 (graines neuves 61 à 90, vrai code) : écart avec l'armée sans boutique des quatre unités reprises, à trois puis à six défenseurs, moyenne et détail par mission.
Lecture écrite avant les résultats (seconde_passe.py, règle 3) : « dans la cible » si l'écart moyen à trois est entre -10 et 0 ; « hors niveau » si tout l'intervalle à 95 % est au-delà de ±15."""
import json, pathlib, statistics as st, sys
sys.stdout.reconfigure(encoding="utf-8"); sys.dont_write_bytecode = True; sys.argv = ["", ".", "1", "rien"]
import seconde_passe as P
VAL = {int(t): d for t, d in json.loads((P.HERE / "valeurs_seconde_passe.json").read_text(encoding="utf-8")).items()}
g = lambda t, m, s, six: 100 * (P.DATA[P.key("controle", t, VAL[t]["degats"], six, m, s)][0] - P.DATA[P.key("temoin", -1, 0.0, six, m, s)][0])
out = {}
print("Écart avec l'armée sans boutique (points de marge), 30 tirages neufs (61 à 90). [intervalle à 95 %]")
for t in P.NAMES:
    out[t] = {"nom": P.NAMES[t], "degats": VAL[t]["degats"], "eclats": VAL[t]["eclats"], "calibrage60": VAL[t]["ecart60"], "calibrage60_ic": VAL[t]["ic"]}
    for label, six, missions in (("trois", False, P.measured(t)), ("six", True, P.opened(t))):
        mean, lo, hi = P.ci([st.mean(g(t, m, s, six) for m in missions) for s in P.FRESH]); by = {m: round(st.mean(g(t, m, s, six) for s in P.FRESH)) for m in missions}
        perfect = 100 * st.mean(P.DATA[P.key("controle", t, VAL[t]["degats"], six, m, s)][0] >= 0.9999 for m in missions for s in P.FRESH)
        out[t][label] = {"missions": len(missions), "ecart": round(mean, 1), "bas": round(lo, 1), "haut": round(hi, 1), "parfaites": round(perfect, 1), "par_mission": by, "cible": -10 <= round(mean, 1) <= 0, "niveau": "trop forte" if lo > 15 else "trop faible" if hi < -15 else "au niveau"}
        print("  %-26s %-5s n=%2d écart %+6.1f [%+6.1f ; %+6.1f] parfaites %4.1f %%  %s, %s (calibrage %+.1f)" % (P.NAMES[t], label, len(missions), mean, lo, hi, perfect, "dans la cible" if out[t][label]["cible"] else "hors cible", out[t][label]["niveau"], VAL[t]["ecart60"]))
        print("      par mission :", " ".join("%d:%+d" % x for x in by.items()))
(P.HERE / "controle_v277.json").write_text(json.dumps(out, ensure_ascii=False, indent=1), encoding="utf-8")
