"""v0.275 : lecture de `mesure_veterans.json`. Intervalles à 95 % : rééchantillonnage des 30 graines (moyenne des missions par graine). Usage : python analyse_veterans.py"""
import json, pathlib, random, statistics as st, sys
sys.stdout.reconfigure(encoding="utf-8")
H = pathlib.Path(__file__).parent; D = json.loads((H / "mesure_veterans.json").read_text(encoding="utf-8")); S = range(1, 31); r = random.Random(275)
VET = {0: 40, 1: 45}
NAMES = {6: "Rôdeur elfe", 7: "Mousquetaire nain", 8: "Traqueur troll", 9: "Grenadier gobelin", 10: "Sentinelle elfe", 11: "Tireur d’élite elfe", 12: "Arquebusière naine", 13: "Bombardier nain", 14: "Piquier humain", 15: "Pyromancien humain",
         16: "Veilleur des cendres", 17: "Lanceur de javeline troll", 18: "Lance-éclats gobelin", 19: "Catapulte gobeline", 20: "Lance-épieu orc", 21: "Brûleur de cendres", 22: "Mage de la foudre humain", 23: "Archer double", 24: "Arbalète lourde", 25: "Fronde elfe",
         26: "Hache en chaîne", 27: "Lanceur double troll", 28: "Lanceur de masse orc", 29: "Sarbacane gobeline", 30: "Mage de givre", 31: "Éclaireur-observateur", 32: "Prêtre guerrier", 33: "Chaman des marais", 34: "Totem de guerre", 35: "Ancien des tribus",
         36: "Marchand mercenaire", 37: "Piégeur nain", 38: "Balliste royale", 39: "Alchimiste", 40: "Vétéran royal", 41: "Pillard gobelin", 42: "Poseur de mines", 43: "Baliste de guerre", 44: "Gobelin des braises", 45: "Chef de guerre vétéran"}


def ci(v): b = sorted(st.mean(r.choices(v, k=len(v))) for _ in range(10000)); return "%.1f [%.1f ; %.1f]" % (st.mean(v), b[250], b[9750])
def per_seed(kind, f, missions, t): return [100 * st.mean(D["%s,%d,%d,%d,%d" % (kind, f, m, s, t)][0] for m in missions) for s in S]
def empty(kind, f, missions, t): return sum(D["%s,%d,%d,%d,%d" % (kind, f, m, s, t)][1] == 0 for m in missions for s in S)
def wins(kind, f, missions, t): return st.mean(D["%s,%d,%d,%d,%d" % (kind, f, m, s, t)][1] for m in missions for s in S)


ALL = (183, 188, 193, 198); CMP = (188, 198)
for f, camp in ((0, "Alliance"), (1, "Horde")):
    t = VET[f]; a, b, c = per_seed("avant", f, ALL, t), per_seed("apres", f, ALL, t), per_seed("sans", f, ALL, -1)
    print("==", camp, NAMES[t], ": missions", ALL)
    print("  sans boutique : %s ; tirages sans gagnant %d sur 120" % (ci(c), empty("sans", f, ALL, -1)))
    print("  Vétéran avant : %s ; compositions gagnantes %.1f sur 30 ; tirages sans gagnant %d" % (ci(a), wins("avant", f, ALL, t), empty("avant", f, ALL, t)))
    print("  Vétéran après : %s ; compositions gagnantes %.1f sur 30 ; tirages sans gagnant %d" % (ci(b), wins("apres", f, ALL, t), empty("apres", f, ALL, t)))
    print("  écart après - avant : %s ; après - sans boutique : %s" % (ci([y - x for x, y in zip(a, b)]), ci([y - x for x, y in zip(c, b)])))
    for m in ALL: print("    mission %d : sans %.0f, avant %.0f, après %.0f" % (m, *(100 * st.mean(D["%s,%d,%d,%d,%d" % (k, f, m, s, u)][0] for s in S) for k, u in (("sans", -1), ("avant", t), ("apres", t)))))
    others = sorted({int(k.split(",")[4]) for k in D if k.startswith("boutique,%d," % f)})
    rows = [(st.mean(per_seed("boutique", f, CMP, o)), NAMES[o], per_seed("boutique", f, CMP, o)) for o in others]
    rows += [(st.mean(per_seed("apres", f, CMP, t)), NAMES[t] + " (après)", per_seed("apres", f, CMP, t)), (st.mean(per_seed("avant", f, CMP, t)), NAMES[t] + " (avant)", per_seed("avant", f, CMP, t)), (st.mean(per_seed("sans", f, CMP, -1)), "sans boutique", per_seed("sans", f, CMP, -1))]
    print("  classement, missions", CMP)
    for k, (m, n, v) in enumerate(sorted(rows, reverse=True), 1): print("   %2d. %-34s %s" % (k, n, ci(v)))
    best = [(st.mean(x - y for x, y in zip(per_seed("apres", f, CMP, t), per_seed("boutique", f, CMP, o))), o) for o in others]
    print("  au-dessus du Vétéran (après) : %d unités sur %d ; écart au mieux classé %s" % (sum(d < 0 for d, _ in best), len(others), ci([x - y for x, y in zip(per_seed("apres", f, CMP, t), per_seed("boutique", f, CMP, max(others, key=lambda o: st.mean(per_seed("boutique", f, CMP, o)))))])))
