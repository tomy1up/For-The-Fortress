"""Lecture de `mesure_boutique.json` selon les règles écrites dans `mesure_boutique.py` (fixées avant les résultats). Intervalles à 95 % : rééchantillonnage des 30 graines.
Usage : python analyse_boutique.py (écrit aussi `boutique_resume.json`)."""
import json, math, pathlib, random, statistics as st, sys
sys.stdout.reconfigure(encoding="utf-8")
H = pathlib.Path(__file__).parent; B = H.parent; R = random.Random(276); S = range(1, 31)
D = json.loads((H / "mesure_boutique.json").read_text(encoding="utf-8"))
G = json.loads((B / "v271/mesure_graines.json").read_text(encoding="utf-8"))
base = lambda f, m, s: G["%s,%d,normal,premiere,%d,%d" % ("ancien" if f == 0 else "nouveau", f, m, s)][0]
CARDS = {0: [(6, 0, 180, "Rôdeur elfe"), (7, 0, 240, "Mousquetaire nain"), (10, 10, 300, "Sentinelle elfe"), (11, 20, 360, "Tireur d'élite elfe"), (12, 30, 420, "Arquebusière naine"), (13, 40, 480, "Bombardier nain"), (14, 50, 540, "Piquier humain"),
             (15, 60, 600, "Pyromancien humain"), (22, 70, 660, "Mage de la foudre humain"), (23, 80, 720, "Archer double"), (24, 90, 780, "Arbalète lourde"), (25, 100, 840, "Fronde elfe"), (30, 110, 900, "Mage de givre"), (31, 120, 960, "Éclaireur-observateur"),
             (32, 130, 1020, "Prêtre guerrier"), (36, 140, 1080, "Marchand mercenaire"), (37, 150, 1140, "Piégeur nain"), (38, 160, 1200, "Balliste royale"), (39, 170, 1250, "Alchimiste"), (40, 180, 1300, "Vétéran royal")],
         1: [(8, 0, 180, "Traqueur troll"), (9, 0, 240, "Grenadier gobelin"), (16, 10, 300, "Veilleur des cendres"), (17, 20, 360, "Lanceur de javeline troll"), (18, 30, 420, "Lance-éclats gobelin"), (19, 40, 480, "Catapulte gobeline"), (20, 50, 540, "Lance-épieu orc"),
             (21, 60, 600, "Brûleur de cendres"), (26, 70, 660, "Hache en chaîne"), (27, 80, 720, "Lanceur double troll"), (28, 90, 780, "Lanceur de masse orc"), (29, 100, 840, "Sarbacane gobeline"), (33, 110, 900, "Chaman des marais"), (34, 120, 960, "Totem de guerre"),
             (35, 130, 1020, "Ancien des tribus"), (41, 140, 1080, "Pillard gobelin"), (42, 150, 1140, "Poseur de mines"), (43, 160, 1200, "Baliste de guerre"), (44, 170, 1250, "Gobelin des braises"), (45, 180, 1300, "Chef de guerre vétéran")]}


def ci(v): b = sorted(st.mean(R.choices(v, k=len(v))) for _ in range(5000)); return st.mean(v), b[125], b[4875]
def missions(u): return [m for m in range(5, 200, 10) if m - 1 >= u]
def val(f, m, s, t, i=0): return D["%d,%d,%d,%d" % (f, m, s, t)][i]


out = {}
for f, camp in ((0, "Alliance"), (1, "Horde")):
    print("==", camp, "(missions 5 à 195, Normal, première carte, 30 graines)")
    print("  sans boutique, moyenne : %.1f [%.1f ; %.1f]" % ci([100 * st.mean(base(f, m, s) for m in range(5, 200, 10)) for s in S]))
    rows = []
    for t, u, po, name in CARDS[f]:
        M = missions(u)
        diff = [100 * st.mean(val(f, m, s, t) - base(f, m, s) for m in M) for s in S]; mean, lo, hi = ci(diff)
        shop = 100 * st.mean(val(f, m, s, t) for m in M for s in S); ref = 100 * st.mean(base(f, m, s) for m in M for s in S)
        single = 100 * st.mean(val(f, m, s, t, 2) - base(f, m, s) for m in M for s in S)
        full = 100 * st.mean(val(f, m, s, t) >= 0.9999 for m in M for s in S); empty = 100 * st.mean(val(f, m, s, t, 1) == 0 for m in M for s in S)
        verdict = "trop forte" if lo > 15 else "trop faible" if hi < -15 else "au niveau"
        if len(M) < 5: verdict = "(indicatif) " + verdict
        rows.append((mean, lo, hi, name, t, u, po, len(M), shop, ref, single, full, empty, verdict))
        out["%d,%d" % (f, t)] = {"nom": name, "po": po, "deblocage": u, "ecart": round(mean, 1), "bas": round(lo, 1), "haut": round(hi, 1), "marge": round(shop, 1), "reference": round(ref, 1), "verdict": verdict}
    print("  %-26s %5s %4s %3s %8s %8s %22s %9s %8s %9s  %s" % ("unité", "PO", "débl", "n", "marge", "sans", "écart [IC 95 %]", "1 exempl.", "parfait", "sans gagn", "lecture"))
    for mean, lo, hi, name, t, u, po, n, shop, ref, single, full, empty, verdict in sorted(rows, reverse=True):
        print("  %-26s %5d %4d %3d %7.1f%% %7.1f%% %+7.1f [%+6.1f ; %+6.1f] %+8.1f %7.0f%% %8.0f%%  %s" % (name, po, u, n, shop, ref, mean, lo, hi, single, full, empty, verdict))
    judged = [r for r in rows if r[7] >= 5]
    x = [r[6] for r in judged]; y = [r[0] for r in judged]; mx, my = st.mean(x), st.mean(y)
    cov = sum((a - mx) * (b - my) for a, b in zip(x, y)); corr = cov / math.sqrt(sum((a - mx) ** 2 for a in x) * sum((b - my) ** 2 for b in y))
    print("  jugées : %d ; trop fortes %d, au niveau %d, trop faibles %d ; corrélation prix-écart %.2f ; écart moyen %+.1f ; écart-type %.1f" % (len(judged), sum("forte" in r[13] for r in judged), sum("niveau" in r[13] for r in judged), sum("faible" in r[13] for r in judged), corr, my, st.pstdev(y)))
    print("  écart par chapitre (unités débloquées au chapitre, moyenne des graines) :")
    for t, u, po, name in CARDS[f]: print("    %-26s" % name, " ".join("%+4.0f" % (100 * st.mean(val(f, m, s, t) - base(f, m, s) for s in S)) if m - 1 >= u else "   ." for m in range(5, 200, 10)))
(H / "boutique_resume.json").write_text(json.dumps(out, ensure_ascii=False, indent=1), encoding="utf-8")
six = H / "mesure_boutique_six.json"
if six.exists():
    X = json.loads(six.read_text(encoding="utf-8"))
    print("== Contrôle à six défenseurs, missions 55, 115, 175, 195 : écart avec l'unité - sans boutique ; corrélation de rang avec la mesure à trois sur les mêmes missions")
    for f, camp in ((0, "Alliance"), (1, "Horde")):
        a, b = [], []
        print("  %s, sans boutique à six : %.1f %%" % (camp, 100 * st.mean(X["%d,%d,%d,-1" % (f, m, s)][0] for m in (55, 115, 175, 195) for s in S)))
        for t, u, po, name in CARDS[f]:
            M = [m for m in (55, 115, 175, 195) if m - 1 >= u]
            if not M: continue
            d6 = 100 * st.mean(X["%d,%d,%d,%d" % (f, m, s, t)][0] - X["%d,%d,%d,-1" % (f, m, s)][0] for m in M for s in S); d3 = 100 * st.mean(val(f, m, s, t) - base(f, m, s) for m in M for s in S)
            a.append(d3); b.append(d6); print("    %-26s à trois %+6.1f ; à six %+6.1f ; marge à six %5.1f %%" % (name, d3, d6, 100 * st.mean(X["%d,%d,%d,%d" % (f, m, s, t)][0] for m in M for s in S)))
        rank = lambda v: [sorted(v).index(q) for q in v]; ra, rb = rank(a), rank(b); n = len(a)
        print("  corrélation de rang : %.2f" % (1 - 6 * sum((p - q) ** 2 for p, q in zip(ra, rb)) / (n * (n * n - 1))))
