"""Seconde passe du rééquilibrage de la boutique (décision du porteur, 30 novembre 2026 : « Oui, seconde passe », O-031). Fiche de départ : `design/Reequilibrage_boutique_v0276.md`.

Décidé : quatre unités de l'Alliance seulement (Sentinelle, Mage de la foudre, Éclaireur, Marchand), dégâts propres seulement, réglées sur TOUTES leurs missions mesurées, puis contrôlées sur de nouveaux tirages.
Le Brûleur, le Vétéran royal et le Mage de givre ne sont pas touchés, ni aucune autre unité, règle, portée, cadence ou prix.

Règles fixées AVANT les mesures :
1. `calib` : Normal, première carte, trois défenseurs, 10 compositions, trois arbres, toutes les missions mesurées de l'unité, graines 31 à 60 (celles du contrôle de la v0.276, qui deviennent des graines de réglage ; le point
   v0.276 est déjà mesuré). Écart = marge avec l'unité moins marge sans boutique, mêmes missions et mêmes graines. Cible -10 à 0, en visant -5. Les essais portent directement sur des valeurs livrables (dixième au-dessous de 10,
   demi-point à partir de 10 ; éclats de la foudre dans la proportion 7/13, au dixième). Premier essai : pente en log des dégâts entre la v0.275 (graines 1 à 30) et la v0.276 ; essais suivants : interpolation entre les deux
   points les plus proches qui encadrent -5, sinon extrapolation. Arrêt au premier essai entre -8 et -2, ou quand la valeur suivante est déjà essayée, au plus quatre essais. Retenu : l'essai le plus proche de -5.
2. `verif` : la valeur retenue est rejouée sur les graines 1 à 30. Si la moyenne des 60 graines sort de [-9 ; -1], un dernier ajustement par la même interpolation (sur les graines 31 à 60, en décalant la cible de l'écart entre
   la moyenne des 60 graines et celle des graines 31 à 60), rejoué sur les 60 graines ; on garde la valeur dont la moyenne des 60 graines est la plus proche de -5.
3. `temoin` et `controle` : sur le vrai code de la v0.277, graines neuves 61 à 90, toutes les missions de chaque unité à trois défenseurs, puis les missions 55, 115, 175, 195 ouvertes à six. Aucun nouveau réglage ensuite.
   Lecture : « dans la cible » si l'écart moyen à trois est entre -10 et 0 ; « hors niveau » si tout l'intervalle à 95 % est au-delà de ±15 (signalé, à trois comme à six).

Usage : python seconde_passe.py <dossier prototype figé> <workers> <copie|calib|verif|temoin|controle>. Résultats gardés dans `seconde_passe.json`, clé « lot,type,dégâts,défenseurs,mission,graine » ; type -1 : sans boutique."""
import concurrent.futures as cf, json, math, os, pathlib, random, shutil, statistics as st, subprocess, sys
sys.stdout.reconfigure(encoding="utf-8")
HERE = pathlib.Path(__file__).parent; PROJECT = pathlib.Path(sys.argv[1]); WORKERS = int(sys.argv[2]); STAGE = sys.argv[3]
GODOT = "C:/Projet/.tools/Godot-4.7.2/Godot_v4.7.2-stable_win64_console.exe"; FLAGS = 0x08000000 | 0x00004000
OUT = HERE / "seconde_passe.json"; DATA = json.loads(OUT.read_text(encoding="utf-8")) if OUT.exists() else {}
OLD = json.loads((HERE.parent / "v276/calibrage_faibles.json").read_text(encoding="utf-8")); MAIN = json.loads((HERE.parent / "v276/mesure_boutique.json").read_text(encoding="utf-8")); BASE = json.loads((HERE.parent / "v271/mesure_graines.json").read_text(encoding="utf-8"))
FIRST, SECOND, FRESH, SIX = range(1, 31), range(31, 61), range(61, 91), (55, 115, 175, 195)
NAMES = {10: "Sentinelle elfe", 22: "Mage de la foudre humain", 31: "Éclaireur-observateur", 36: "Marchand mercenaire"}
UNLOCK = {10: 10, 22: 70, 31: 120, 36: 140}; V275 = {10: 6.5, 22: 13.0, 31: 3.0, 36: 8.0}; V276 = {10: 11.0, 22: 16.0, 31: 7.8, 36: 11.5}
CLEAN = ("HEROIC", "HEROIC_COEF", "HPMUL", "REFONLY", "REINFORCE", "V252", "V270", "V274", "V275", "V276", "AUX", "AUXTYPES", "AUXMULT", "AUXVAL", "SAME_HP", "OLDREF", "SIX")
key = lambda lot, t, v, six, m, s: "%s,%d,%.1f,%d,%d,%d" % (lot, t, v, 6 if six else 3, m, s)
grid = lambda v: round(v * 2) / 2 if v >= 10 else round(v, 1)
splash = lambda v: round(v * 7 / 13, 1)
measured = lambda t: [m for m in range(5, 200, 10) if t < 0 or m - 1 >= UNLOCK[t]]
opened = lambda t: [m for m in SIX if t < 0 or m - 1 >= UNLOCK[t]]


def ci(v, r=random.Random(280)): b = sorted(st.mean(r.choices(v, k=len(v))) for _ in range(5000)); return st.mean(v), b[125], b[4875]
def save(): tmp = OUT.with_suffix(".tmp"); tmp.write_text(json.dumps(DATA), encoding="utf-8"); os.replace(tmp, OUT)


def play(task):
    lot, t, v, six, missions, s = task
    todo = [m for m in missions if key(lot, t, v, six, m, s) not in DATA]
    env = {a: b for a, b in os.environ.items() if a not in CLEAN}
    env.update({"MISSIONS": ",".join(map(str, todo)), "FACTIONS": "0", "SEED": str(s), "POLICY": "first"})
    if t >= 0: env.update({"AUX": "1", "AUXTYPES": str(t)})
    if t >= 0 and lot == "calib": env["AUXVAL"] = "%d:%.6f:%.6f" % (t, v / V276[t], splash(v) / 8.7 if t == 22 else 1.0)  # la copie multiplie les dégâts de la v0.276
    if six: env["SIX"] = "1"
    for attempt in range(4):
        r = subprocess.run([GODOT, "--headless", "--path", str(PROJECT), "--script", "res://tools/faction_study.gd"], env=env, capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=7200, creationflags=FLAGS)
        found = {m: [0, 0.0, 0] for m in todo}
        for line in r.stdout.splitlines():
            q = line.split()
            if not q or q[0] != ("STUDY" if t < 0 else "STUDYAUX"): continue
            res, hp, mx = q[5:8] if t < 0 else q[6:9]
            assert t < 0 or int(q[4]) == t
            row = found[int(q[1])]; row[0] += 1
            if res == "victory" and float(mx) > 0: row[2] += 1; row[1] = max(row[1], float(hp) / float(mx))
        if all(x[0] == 30 for x in found.values()): return task, {m: [round(x[1], 4), x[2]] for m, x in found.items()}
        print("relance", task, {m: x[0] for m, x in found.items()}, flush=True)
    raise RuntimeError(task)


def batch(tasks):
    tasks = [t for t in tasks if any(key(*t[:4], m, t[5]) not in DATA for m in t[4])]
    with cf.ThreadPoolExecutor(WORKERS) as pool:
        for n, f in enumerate(cf.as_completed([pool.submit(play, t) for t in tasks]), 1):
            t, found = f.result()
            for m, x in found.items(): DATA[key(*t[:4], m, t[5])] = x
            save()
            if n % 20 == 0 or n == len(tasks): print("  %d/%d" % (n, len(tasks)), flush=True)


def gap(t, v, seeds):
    def base(m, s): return BASE["ancien,0,normal,premiere,%d,%d" % (m, s)][0] if s <= 30 else OLD["temoin,0,-1,1.0000,3,%d,%d" % (m, s)][0]
    def cell(m, s): return OLD["controle,0,%d,1.0000,3,%d,%d" % (t, m, s)][0] if v == V276[t] and s > 30 else DATA[key("calib", t, v, False, m, s)][0]
    return [100 * st.mean(cell(m, s) - base(m, s) for m in measured(t)) for s in seeds]


def next_value(points, aim):
    """Valeur livrable suivante : interpolation en log des dégâts entre les points qui encadrent `aim` (les plus proches), sinon prolongement des deux points les plus proches."""
    low = [p for p in points.items() if p[1] < aim]; high = [p for p in points.items() if p[1] >= aim]
    a, b = (max(low, key=lambda p: p[1]), min(high, key=lambda p: p[1])) if low and high else sorted(points.items(), key=lambda p: abs(p[1] - aim))[:2]
    slope = (b[1] - a[1]) / (math.log(b[0]) - math.log(a[0]))
    v = math.exp(math.log(b[0]) + (aim - b[1]) / slope) if slope > 1 else b[0] * (0.9 if b[1] > aim else 1.1)
    return grid(min(b[0] * 1.6, max(b[0] / 1.6, v)))


def calib():
    tried = {t: {V275[t]: st.mean(100 * st.mean(MAIN["0,%d,%d,%d" % (m, s, t)][0] - BASE["ancien,0,normal,premiere,%d,%d" % (m, s)][0] for m in measured(t)) for s in FIRST), V276[t]: st.mean(gap(t, V276[t], SECOND))} for t in NAMES}
    active = set(NAMES)
    for turn in range(4):
        state = {t: next_value(tried[t], -5) for t in active}; state = {t: v for t, v in state.items() if v not in tried[t]}; active = set(state)
        if not state: break
        print("tour %d : %s" % (turn + 1, {NAMES[t]: v for t, v in state.items()}), flush=True)
        batch([("calib", t, v, False, tuple(measured(t)), s) for s in SECOND for t, v in state.items()])
        for t, v in state.items():
            mean, lo, hi = ci(gap(t, v, SECOND)); tried[t][v] = mean; print("  %-26s %5.1f : écart %+.1f [%+.1f ; %+.1f]" % (NAMES[t], v, mean, lo, hi), flush=True)
            if -8 <= mean <= -2: active.discard(t)
    best = {t: min((v for v in tried[t] if v != V275[t]), key=lambda v: abs(tried[t][v] + 5)) for t in NAMES}
    for t in NAMES: print("RETENU %-26s %5.1f (%+.1f) ; essais %s" % (NAMES[t], best[t], tried[t][best[t]], {v: round(e, 1) for v, e in sorted(tried[t].items())}), flush=True)
    (HERE / "essais_calib.json").write_text(json.dumps({"essais": {t: tried[t] for t in NAMES}, "retenu": best}), encoding="utf-8")


def verif():
    E = json.loads((HERE / "essais_calib.json").read_text(encoding="utf-8")); best = {int(t): v for t, v in E["retenu"].items()}; tried = {int(t): {float(v): e for v, e in d.items()} for t, d in E["essais"].items()}
    batch([("calib", t, v, False, tuple(measured(t)), s) for s in FIRST for t, v in best.items()])
    pooled = {t: {v: st.mean(gap(t, v, FIRST) + gap(t, v, SECOND))} for t, v in best.items()}; again = {}
    for t, v in best.items():
        print("verif %-26s %5.1f : graines 1-30 %+.1f, 31-60 %+.1f, les 60 %+.1f" % (NAMES[t], v, st.mean(gap(t, v, FIRST)), tried[t][v], pooled[t][v]), flush=True)
        if not -9 <= pooled[t][v] <= -1:
            w = next_value(tried[t], -5 - (pooled[t][v] - tried[t][v]))
            if w != v: again[t] = w
    print("derniers ajustements :", again, flush=True)
    batch([("calib", t, v, False, tuple(measured(t)), s) for s in list(FIRST) + list(SECOND) for t, v in again.items()])
    for t, v in again.items(): pooled[t][v] = st.mean(gap(t, v, FIRST) + gap(t, v, SECOND)); print("  %-26s %5.1f : les 60 graines %+.1f" % (NAMES[t], v, pooled[t][v]), flush=True)
    final = {t: min(pooled[t], key=lambda v: abs(pooled[t][v] + 5)) for t in pooled}
    for t, v in final.items(): print("LIVRÉ %-26s %s%s (%+.1f sur 60 graines)" % (NAMES[t], v, " / éclats %s" % splash(v) if t == 22 else "", pooled[t][v]), flush=True)
    (HERE / "valeurs_seconde_passe.json").write_text(json.dumps({t: {"degats": v, "eclats": splash(v) if t == 22 else None, "ecart60": round(pooled[t][v], 1), "ic": [round(x, 1) for x in ci(gap(t, v, FIRST) + gap(t, v, SECOND))[1:]]} for t, v in final.items()}), encoding="utf-8")


def temoin():
    batch([("temoin", -1, 0.0, False, tuple(measured(10)), s) for s in FRESH]); batch([("temoin", -1, 0.0, True, SIX, s) for s in FRESH])


def controle():
    V = {int(t): d["degats"] for t, d in json.loads((HERE / "valeurs_seconde_passe.json").read_text(encoding="utf-8")).items()}
    batch([("controle", t, v, False, tuple(measured(t)), s) for s in FRESH for t, v in V.items()]); batch([("controle", t, v, True, tuple(opened(t)), s) for s in FRESH for t, v in V.items()])


def copie():  # la copie de travail lit AUXVAL (« type:rapport_dégâts:rapport_éclats ») à la fin de `stats_for` ; sans AUXVAL elle joue comme l'original
    dest = PROJECT.parent / "calib"; assert not dest.exists()
    shutil.copytree(PROJECT, dest); p = dest / "scripts/valley_model.gd"; s = p.read_bytes().decode("utf-8"); nl = "\r\n" if "\r\n" in s else "\n"
    i = s.index("static func stats_for("); j = s.index("\treturn stats", i)
    patch = "\tvar aux_value: String = OS.get_environment(\"AUXVAL\")\n\tif aux_value != \"\" and int(aux_value.get_slice(\":\",0)) == type:\n\t\tstats.damage = float(stats.damage)*float(aux_value.get_slice(\":\",1))\n\t\tstats.secondary_damage = float(stats.get(\"secondary_damage\",0.0))*float(aux_value.get_slice(\":\",2))\n".replace("\n", nl)
    p.write_bytes((s[:j] + patch + s[j:]).encode("utf-8")); print("copie", dest)


if __name__ == "__main__":
    {"calib": calib, "verif": verif, "temoin": temoin, "controle": controle, "copie": copie}[STAGE](); print("fini", STAGE, flush=True)
