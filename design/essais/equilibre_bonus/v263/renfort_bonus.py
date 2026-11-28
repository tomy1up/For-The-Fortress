"""Après la v0.263 : renfort des bonus demandé par le porteur (28 novembre 2026) pour ramener le joueur avisé dans la cible (40 à 70 %) aux chapitres 11 à 20,
où le plancher des PV (Normal + 5 %) fait tomber la marge vers un tiers. Variantes : vagues des choix héroïques (HEROIC_WAVES), par défaut 4 et 8.
Héroïque complet aux PV du catalogue (plancher compris), joueur avisé (POLICY=refwise), meilleure des 30 compositions, tirages 4, 5 et 6.
Une variante « 2-4-8@110 » essaie en plus un plancher de 110 % des PV du Normal (coefficient calibré de la v0.262 relevé à ce plancher, HEROIC_COEF).
Usage : python renfort_bonus.py <sortie.json> <variantes, ex. 4-6-8,2-4-6-8> [première mission] [dernière mission] [workers] [tirages, ex. 1,2,3]"""
import json, os, pathlib, subprocess, sys, statistics as st, concurrent.futures as cf
ROOT = pathlib.Path("C:/Projet/For the Fortress!")
GODOT = "C:/Projet/.tools/Godot-4.7.2/Godot_v4.7.2-stable_win64_console.exe"
FLAGS = getattr(subprocess, "CREATE_NO_WINDOW", 0) | getattr(subprocess, "BELOW_NORMAL_PRIORITY_CLASS", 0)
OUT = pathlib.Path(sys.argv[1])
VARIANTS = sys.argv[2].split(",")
FIRST = int(sys.argv[3]) if len(sys.argv) > 3 else 101
LAST = int(sys.argv[4]) if len(sys.argv) > 4 else 200
WORKERS = int(sys.argv[5]) if len(sys.argv) > 5 else 14
SEEDS = tuple(int(x) for x in sys.argv[6].split(",")) if len(sys.argv) > 6 else (4, 5, 6)
STATE = json.loads((ROOT / "design/essais/equilibre_bonus/v262/etat_calibrage.json").read_text(encoding="utf-8"))


def study(item):
    variant, m, f, seed = item
    waves, _, floor = variant.partition("@")
    env = {**os.environ, "MISSIONS": str(m), "FACTIONS": str(f), "SEED": str(seed), "POLICY": "refwise", "REFONLY": "", "REINFORCE": "", "V252": "", "HEROIC": "1",
           "HEROIC_WAVES": waves.replace("-", ",")}
    for k in ("HPMUL", "HEROIC_HP", "HEROIC_COEF"): env.pop(k, None)
    if floor: env["HEROIC_COEF"] = str(max(int(STATE["%d,%d" % (m, f)]["done"]), int(floor)))
    r = subprocess.run([GODOT, "--headless", "--path", str(ROOT / "prototype"), "--script", "res://tools/faction_study.gd"], env=env, capture_output=True, text=True,
                       encoding="utf-8", errors="replace", timeout=3600, creationflags=FLAGS)
    best = 0.0
    for line in r.stdout.splitlines():
        p = line.split()
        if len(p) >= 8 and p[0] == "STUDY" and p[5] == "victory" and float(p[7]) > 0: best = max(best, float(p[6]) / float(p[7]))
    return variant, m, f, seed, best


data = json.loads(OUT.read_text(encoding="utf-8")) if OUT.exists() else {}
jobs = [(v, m, f, s) for v in VARIANTS for m in range(FIRST, LAST + 1) for f in (0, 1) for s in SEEDS if str(s) not in data.get("%s|%d,%d" % (v, m, f), {})]
with cf.ThreadPoolExecutor(WORKERS) as pool:
    for v, m, f, seed, best in pool.map(study, jobs):
        data.setdefault("%s|%d,%d" % (v, m, f), {})[str(seed)] = best
OUT.write_text(json.dumps(data), encoding="utf-8")
for v in VARIANTS:
    for f in (0, 1):
        vals = [data["%s|%d,%d" % (v, m, f)] for m in range(FIRST, LAST + 1)]
        means = [st.mean(x.values()) for x in vals]
        print("variante %s faction %d : marge %.1f %%, cible %d, sous 40 %d, au-dessus de 70 %d, perdues sur 3 tirages %d, sur au moins un %d" % (
            v, f, 100 * st.mean(means), sum(0.40 <= x <= 0.70 for x in means), sum(x < 0.40 for x in means), sum(x > 0.70 for x in means),
            sum(all(y == 0 for y in x.values()) for x in vals), sum(any(y == 0 for y in x.values()) for x in vals)), flush=True)
