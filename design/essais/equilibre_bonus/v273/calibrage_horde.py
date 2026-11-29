"""v0.273 : recalage de l'Héroïque de la Horde, missions nettement trop dures seulement (décision du porteur, 29 novembre 2026 : « Horde Héroïque seule »). Joueur avisé, notes livrées, talents réels.

Règles fixées AVANT de voir les mesures des 160 missions restantes :
- Mesure des 200 missions au coefficient livré, graines 1 à 30 (les 40 missions déjà mesurées en v0.271 et v0.272 sont reprises telles quelles).
- « Nettement trop dure » : moyenne corrigée du bruit (rétrécissement vers la moyenne de la faction) < 40 %, ou au moins 5 tirages sur 30 qu'aucune composition ne gagne.
- Baisse seulement, par pas de 4 % du coefficient, jamais sous 105 (MAJ-118) ; on garde le premier coefficient qui donne une moyenne d'au moins 48 % et au plus 3 tirages sans gagnant ;
  on s'arrête aussi dès que la moyenne dépasse 60 %, ou au plancher.
- Aucune hausse, aucun autre réglage. Le contrôle se fait ensuite sur les graines 31 à 60 (`controle_horde.py`), sans nouveau réglage.

Usage : python calibrage_horde.py <dossier prototype figé> [workers]. Reprise possible : `calibrage_horde.json` garde chaque étude faite (« mission,coefficient,graine » : [marge, compositions gagnantes])."""
import concurrent.futures as cf, json, math, os, pathlib, re, statistics as st, subprocess, sys
HERE = pathlib.Path(__file__).parent; PROJECT = sys.argv[1]; WORKERS = int(sys.argv[2]) if len(sys.argv) > 2 else 12
GODOT = "C:/Projet/.tools/Godot-4.7.2/Godot_v4.7.2-stable_win64_console.exe"; FLAGS = 0x08000000 | 0x00004000
OUT = HERE / "calibrage_horde.json"; DATA = json.loads(OUT.read_text(encoding="utf-8")) if OUT.exists() else {}
SEEDS = range(1, 31); FLOOR = 105
TEXT = (pathlib.Path(PROJECT) / "scripts/campaign_catalogue.gd").read_text(encoding="utf-8"); i = TEXT.index("const HEROIC_HP_COEFFICIENTS := [")
CURRENT = [list(map(int, re.findall(r"\d+", row))) for row in re.findall(r"\[([\d,\s]+)\]", TEXT[i:TEXT.index("\n]", i) + 2])][1]
assert len(CURRENT) == 200


def run(task):
    m, c, s = task
    env = {**os.environ, "MISSIONS": str(m), "FACTIONS": "1", "SEED": str(s), "POLICY": "refwise", "HEROIC": "1", "HEROIC_COEF": str(c), "REFONLY": "", "REINFORCE": "", "V252": ""}
    for k in ("HPMUL", "HEROIC_HP", "HEROIC_WAVES", "SAME_HP", "OLDREF", "AUX", "V270"): env.pop(k, None)
    for attempt in range(4):
        r = subprocess.run([GODOT, "--headless", "--path", PROJECT, "--script", "res://tools/faction_study.gd"], env=env, capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=3600, creationflags=FLAGS)
        best, wins, count = 0.0, 0, 0
        for line in r.stdout.splitlines():
            p = line.split()
            if len(p) >= 8 and p[0] == "STUDY":
                count += 1
                if p[5] == "victory" and float(p[7]) > 0: wins += 1; best = max(best, float(p[6]) / float(p[7]))
        if count == 30: return task, [round(best, 4), wins]
        print("relance", task, count, flush=True)
    raise RuntimeError(task)


def measure(tasks, label):
    todo = [t for t in tasks if "%d,%d,%d" % t not in DATA]
    print(label, len(todo), "études", flush=True)
    with cf.ThreadPoolExecutor(WORKERS) as pool:
        for n, (t, v) in enumerate(pool.map(run, todo), 1):
            DATA["%d,%d,%d" % t] = v
            if n % 100 == 0: OUT.write_text(json.dumps(DATA), encoding="utf-8"); print(f"{n}/{len(todo)}", flush=True)
    OUT.write_text(json.dumps(DATA), encoding="utf-8")


def row(m, c, seeds=SEEDS): return [DATA["%d,%d,%d" % (m, c, s)] for s in seeds]
def mean(m, c): return 100 * st.mean(v[0] for v in row(m, c))
def zero(m, c): return sum(v[1] == 0 for v in row(m, c))


def main():
    old5 = json.loads((HERE / "../v271/mesure_avise_notes_v270.json").read_text()); old8 = json.loads((HERE / "../v272/cibles_graines.json").read_text())
    for m in range(5, 200):
        if m % 10 in (5, 8):
            for s in SEEDS: DATA["%d,%d,%d" % (m, CURRENT[m-1], s)] = (old5 if m % 10 == 5 else old8)["nouveau,1,heroique,avise,%d,%d" % (m, s)]
    measure([(m, CURRENT[m-1], s) for s in SEEDS for m in range(1, 201)], "mesure des 200 missions :")
    X = {m: mean(m, CURRENT[m-1]) for m in range(1, 201)}; g = st.mean(X.values())
    seed = [100 * st.mean(DATA["%d,%d,%d" % (m, CURRENT[m-1], s)][0] for m in X) for s in SEEDS]
    own = st.mean(st.stdev([100 * v[0] - seed[k] for k, v in enumerate(row(m, CURRENT[m-1]))]) / math.sqrt(30) for m in X)
    true2 = max(0.0, st.pvariance(X.values()) - own**2); k = true2 / (true2 + own**2)
    hard = [m for m in X if g + k * (X[m] - g) < 40 or zero(m, CURRENT[m-1]) >= 5]
    print("moyenne %.1f, bruit propre %.1f, rétrécissement %.2f, dans 40-70 : %d, au-dessus %d, sous 40 : %d ; nettement trop dures : %d %s" % (g, own, k, sum(40 <= x <= 70 for x in X.values()), sum(x > 70 for x in X.values()), sum(x < 40 for x in X.values()), len(hard), hard), flush=True)
    final = {}; active = {m: CURRENT[m-1] for m in hard}; step = {m: max(1, round(CURRENT[m-1] * 0.04)) for m in hard}
    for m in [m for m in active if active[m] <= FLOOR]: final[m] = FLOOR; del active[m]; print("déjà au plancher", m, flush=True)
    while active:
        for m in active: active[m] = max(FLOOR, active[m] - step[m])
        measure([(m, c, s) for s in SEEDS for m, c in active.items()], "essai de %d missions :" % len(active))
        for m, c in list(active.items()):
            if (mean(m, c) >= 48 and zero(m, c) <= 3) or mean(m, c) > 60 or c <= FLOOR: final[m] = c; del active[m]
    for m in hard: print("mission %d : %d -> %d ; moyenne %.1f -> %.1f ; sans gagnant %d -> %d" % (m, CURRENT[m-1], final[m], X[m], mean(m, final[m]), zero(m, CURRENT[m-1]), zero(m, final[m])), flush=True)
    (HERE / "coefficients_horde.json").write_text(json.dumps({"avant": {m: CURRENT[m-1] for m in hard}, "apres": final}), encoding="utf-8")
    print("fini", flush=True)


if __name__ == "__main__": main()
