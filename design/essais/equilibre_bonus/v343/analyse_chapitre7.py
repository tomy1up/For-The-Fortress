"""Synthèse des mesures du chapitre 7 (v0.343). Unité d'observation : le tirage (30). Intervalles à 95 % par rééchantillonnage des tirages.
marge = PV restants de la meilleure composition de chaque tirage, en moyenne (définition des cibles MAJ-79 et MAJ-117) ; armée fixe = meilleure composition choisie une fois pour toutes ;
gagnantes = part des compositions jouées qui gagnent ; sans = tirages qu'aucune composition ne gagne ; ref = armée de référence des tests (PV moyens, défaites).
Usage : python analyse_chapitre7.py <condition>"""
import json, pathlib, random, statistics as st, sys
H = pathlib.Path(__file__).resolve().parent; cond = sys.argv[1]
d = json.loads((H / f"{cond}.json").read_text(encoding="utf-8")); S = range(1, 31); r = random.Random(7)
M = sorted({int(k.split(",")[0]) for k in d}); TREES = {0: ("Bastion", "Tir", "Arcanes"), 1: ("Fureur", "Maléfices", "Démolition")}
def ci(v):
    q = sorted(st.mean(r.choices(v, k=len(v))) for _ in range(4000)); return st.mean(v), q[100], q[3899]
f3 = lambda t: "%5.1f [%5.1f ; %5.1f]" % t
for f in (0, 1):
    print(f"\n== {cond} — {'Alliance' if f == 0 else 'Horde'}")
    best = {m: [max(d[f"{m},{f},{s}"]["p"].values()) for s in S] for m in M}; win = {m: [100 * st.mean(v > 0 for v in d[f"{m},{f},{s}"]["p"].values()) for s in S] for m in M}
    print("mission  marge [95 %]             écart au reste du chapitre  gagnantes  sans  armée fixe          ref (déf.)  par arbre")
    for m in M:
        o = [x for x in M if x != m]; diff = [best[m][i] - st.mean(best[x][i] for x in o) for i in range(30)]
        comps = d[f"{m},{f},1"]["p"].keys(); fix = max(((st.mean(d[f"{m},{f},{s}"]["p"][c] for s in S), c) for c in comps))
        ref = [d[f"{m},{f},{s}"]["ref"] for s in S]
        tree = " ".join("%s %.0f/%.0f%%" % (TREES[f][t], st.mean(max(v for c, v in d[f"{m},{f},{s}"]["p"].items() if c[0] == str(t)) for s in S), 100 * st.mean(v > 0 for s in S for c, v in d[f"{m},{f},{s}"]["p"].items() if c[0] == str(t))) for t in range(3))
        print(f"{m:5d}  {f3(ci(best[m]))}  {f3(ci(diff))}  {st.mean(win[m]):7.1f}  {sum(b == 0 for b in best[m]):4d}  {fix[0]:5.1f} ({fix[1]}, {len(comps)})  {st.mean(ref):5.1f} ({sum(x == 0 for x in ref)})  {tree}")
    tot = [st.mean(best[m][i] for m in M) for i in range(30)]; w = [st.mean(win[m][i] for m in M) for i in range(30)]
    print("chapitre", f3(ci(tot)), " gagnantes", f3(ci(w)), " tirages sans gagnante", sum(b == 0 for m in M for b in best[m]), "sur", 30 * len(M))
# contrôle croisé avec les mesures de novembre 2026 (v0.271 et v0.272), mêmes tirages ; le dernier fichier remplace, pour la Horde héroïque, un relevé fait avec des notes de bonus non livrées
key = {"premiere": "normal,premiere", "heroique": "heroique,avise"}.get(cond)
if key:
    old = {}
    for p in ("v271/mesure_graines.json", "v272/cibles_graines.json", "v271/mesure_avise_notes_v270.json"): old.update(json.loads((H.parent / p).read_text(encoding="utf-8")))
    for f in (0, 1):
        for m in (x for x in M if x % 10 in (5, 8)):
            for lab in ("nouveau", "ancien"):
                k = [f"{lab},{f},{key},{m},{s}" for s in S]
                if all(x in old for x in k):
                    same = sum(abs(100 * old[x][0] - max(d[f"{m},{f},{s}"]["p"].values())) < .11 for x, s in zip(k, S))
                    print(f"contrôle {'AH'[f]} {m} : novembre {100*st.mean(old[x][0] for x in k):.1f}, aujourd'hui {st.mean(max(d[f'{m},{f},{s}']['p'].values()) for s in S):.1f}, tirages identiques {same}/30"); break
