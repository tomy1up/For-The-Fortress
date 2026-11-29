"""v0.271 : recalage du Normal de la Horde après la révision des bonus faibles (versions Horde, `design/Bonus_Horde_v0271.md`). Pour chaque mission dont la marge moyenne de la meilleure des
30 compositions (première offre, tirages 7, 8 et 9) dépasse 70 %, plus petit coefficient de PV (`REBALANCE_PERCENT`, colonne de la Horde) qui la ramène à 70 % ou moins, par dichotomie.
Missions 1, 2 et 3 (prise en main) exclues. N'écrit rien dans le catalogue : HPMUL essaie un coefficient sans y toucher.
Usage : python recherche271.py <normal_horde.json> <sortie.json> [workers]"""
import json, os, pathlib, re, subprocess, sys, concurrent.futures as cf, statistics as st

ROOT = pathlib.Path(__file__).resolve().parents[4]
GODOT = "C:/Projet/.tools/Godot-4.7.2/Godot_v4.7.2-stable_win64_console.exe"
FLAGS = 0x08000000 | 0x00004000  # CREATE_NO_WINDOW | BELOW_NORMAL_PRIORITY_CLASS
CATALOGUE = (ROOT / "prototype/scripts/campaign_catalogue.gd").read_text(encoding="utf-8")
i = CATALOGUE.index("const REBALANCE_PERCENT := [")
TABLE = [[int(x) for x in row.split(",")] for row in re.findall(r"\[([0-9,]+)\]", CATALOGUE[i:i + 8000])][:2]
SEEDS = (7, 8, 9)
HIGH = 0.70 + 1e-9
SKIP = {1, 2, 3}
MAX_RATIO = 1.6
WORKERS = int(sys.argv[3]) if len(sys.argv) > 3 else 12

data = json.loads(pathlib.Path(sys.argv[1]).read_text(encoding="utf-8"))
out = pathlib.Path(sys.argv[2])
log = print


def study(item):
    m, seed, coef = item
    env = {**os.environ, "MISSIONS": str(m), "FACTIONS": "1", "SEED": str(seed), "POLICY": "", "REFONLY": "", "REINFORCE": "", "V252": "", "HPMUL": str(coef)}
    for k in ("HEROIC", "HEROIC_HP", "HEROIC_COEF", "HEROIC_WAVES", "V270"): env.pop(k, None)
    r = subprocess.run([GODOT, "--headless", "--path", str(ROOT / "prototype"), "--script", "res://tools/faction_study.gd"], env=env, capture_output=True, text=True,
                       encoding="utf-8", errors="replace", timeout=3600, creationflags=FLAGS)
    best, count = 0.0, 0
    for line in r.stdout.splitlines():
        p = line.split()
        if len(p) >= 8 and p[0] == "STUDY":
            count += 1
            if p[5] == "victory" and float(p[7]) > 0: best = max(best, float(p[6]) / float(p[7]))
    assert count == 30, (item, count)
    return item, best


def margins(pairs):
    """Marge moyenne de chaque (mission, coefficient) sur les trois tirages."""
    items = [(m, s, c) for m, c in pairs for s in SEEDS]
    result = {}
    with cf.ThreadPoolExecutor(WORKERS) as pool:
        for (m, s, c), best in pool.map(study, items): result.setdefault((m, c), []).append(best)
    return {k: st.mean(v) for k, v in result.items()}


known = {}


def evaluate(pairs):
    missing = [p for p in pairs if p not in known]
    if missing: known.update(margins(missing))
    return {p: known[p] for p in pairs}


new = {m: (data[f"{m},7,0"] + data[f"{m},8,0"] + data[f"{m},9,0"]) / 3 for m in range(1, 201)}
start = {m: TABLE[1][m - 1] for m in range(1, 201)}
todo = [m for m in range(1, 201) if m not in SKIP and new[m] > HIGH]
log(f"missions à recaler : {len(todo)}", flush=True)
bounds = {}
# 1. Borne haute : +10 %, sinon doublée d'amplitude.
for m in todo: bounds[m] = [start[m], None, int(round(start[m] * 1.10))]
active = list(todo)
while active:
    results = evaluate([(m, bounds[m][2]) for m in active])
    remaining = []
    for m in active:
        c = bounds[m][2]
        margin = results[(m, c)]
        if margin <= HIGH: bounds[m][1] = c
        else:
            bounds[m][0] = c
            nxt = int(round(c * 1.15))
            if nxt > start[m] * MAX_RATIO: bounds[m][1] = None
            else:
                bounds[m][2] = nxt
                remaining.append(m)
    active = remaining
    log(f"bornes : {len([m for m in todo if bounds[m][1] is not None])}/{len(todo)} trouvées", flush=True)
# 2. Dichotomie entre la dernière borne trop haute (échec) et la borne qui passe.
fixed = {m for m in todo if bounds[m][1] is None}
for m in todo:
    if m not in fixed: bounds[m][2] = None
while True:
    pending = [m for m in todo if m not in fixed and bounds[m][1] - bounds[m][0] > 1]
    if not pending: break
    tests = {m: (bounds[m][0] + bounds[m][1]) // 2 for m in pending}
    results = evaluate([(m, tests[m]) for m in pending])
    for m in pending:
        c = tests[m]
        if results[(m, c)] <= HIGH: bounds[m][1] = c
        else: bounds[m][0] = c
    log(f"dichotomie : {len(pending)} en cours", flush=True)
final = {}
for m in todo:
    if m in fixed: final[m] = {"coef": None, "start": start[m], "margin": None, "note": "aucun relèvement raisonnable ne ramène sous 70 %"}
    else:
        c = bounds[m][1]
        final[m] = {"coef": c, "start": start[m], "margin": round(known[(m, c)], 4), "before": round(new[m], 4)}
out.write_text(json.dumps({"final": final, "known": {f"{m},{c}": round(v, 4) for (m, c), v in known.items()}}, indent=1), encoding="utf-8")
deltas = [v["coef"] - v["start"] for v in final.values() if v["coef"]]
log("terminé :", len(final), "missions, relèvement moyen", round(st.mean(deltas), 1), "max", max(deltas), "non résolues", [m for m, v in final.items() if v["coef"] is None], flush=True)
