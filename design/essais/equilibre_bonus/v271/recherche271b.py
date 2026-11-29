"""v0.271 (second passage) : choix du coefficient dans la fenêtre 40 à 70 % parmi tous les crans, le premier passage (`recherche.json`) ayant trouvé des falaises.
Recalage du Normal de la Horde après la révision des bonus faibles (versions Horde, `design/Bonus_Horde_v0271.md`). Pour chaque mission dont la marge moyenne de la meilleure des
30 compositions (première offre, tirages 7, 8 et 9) dépasse 70 %, plus petit coefficient de PV (`REBALANCE_PERCENT`, colonne de la Horde) qui la ramène à 70 % ou moins, par dichotomie.
Missions 1, 2 et 3 (prise en main) exclues. N'écrit rien dans le catalogue : HPMUL essaie un coefficient sans y toucher.
Usage : python recherche271b.py <normal_horde.json> <recherche.json> <sortie.json> [workers]"""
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
WORKERS = int(sys.argv[4]) if len(sys.argv) > 4 else 12

data = json.loads(pathlib.Path(sys.argv[1]).read_text(encoding="utf-8"))
first = json.loads(pathlib.Path(sys.argv[2]).read_text(encoding="utf-8"))
out = pathlib.Path(sys.argv[3])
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


LOW = 0.40
known = {tuple(map(int, k.split(","))): v for k, v in first["known"].items()}


def evaluate(pairs):
    missing = [p for p in pairs if p not in known]
    if missing: known.update(margins(missing))


SPAN = int(sys.argv[5]) if len(sys.argv) > 5 else 12
ONLY = [int(x) for x in sys.argv[6].split(",")] if len(sys.argv) > 6 else None
new = {m: (data[f"{m},7,0"] + data[f"{m},8,0"] + data[f"{m},9,0"]) / 3 for m in range(1, 201)}
start = {m: TABLE[1][m - 1] for m in range(1, 201)}
todo = [int(m) for m in first["final"] if ONLY is None or int(m) in ONLY]
log(f"missions : {len(todo)}", flush=True)
for offset in range(1, SPAN + 1):
    evaluate([(m, start[m] + offset) for m in todo])
    log(f"cran +{offset}", flush=True)


def distance(v):
    return 0.0 if LOW <= v <= HIGH else (v - HIGH if v > HIGH else LOW - v)


final = {}
for m in todo:
    candidates = [(c, known[(m, c)]) for c in range(start[m] + 1, start[m] + SPAN + 1)] + [(start[m], new[m])]
    # fenêtre d'abord, plus petite variation ; à défaut, le cran le plus proche de la fenêtre, plus petite variation ensuite
    best = min(candidates, key=lambda item: (distance(item[1]), abs(item[0] - start[m])))
    inside = [item for item in candidates if distance(item[1]) == 0.0]
    if inside: best = min(inside, key=lambda item: abs(item[0] - start[m]))
    final[m] = {"start": start[m], "coef": best[0], "margin": round(best[1], 4), "before": round(new[m], 4), "inside": bool(inside)}
out.write_text(json.dumps({"final": final, "known": {f"{m},{c}": round(v, 4) for (m, c), v in known.items()}}, indent=1), encoding="utf-8")
log("terminé", len(final), "dans la fenêtre", sum(1 for v in final.values() if v["inside"]), "hors fenêtre", {m: (v["start"], v["coef"], v["margin"]) for m, v in final.items() if not v["inside"]}, flush=True)
