"""v0.266 : affinage du calibrage de l'Héroïque aux chapitres 1 à 10 sur la moyenne de six tirages (4 à 9), comme pour les chapitres 11 à 20 en v0.264
(`v264/affinage_6tirages.py`). Demande du porteur du 28 novembre 2026 (« Fiabiliser chapitres 1-10 »). Les règles de ces chapitres n'ont pas changé depuis
la v0.262 : point de départ = coefficient de la v0.262 relevé au plancher (105), tirages 7, 8 et 9 du calibrage (`v262/etat_calibrage.json`) et 4, 5 et 6
du contrôle (`v262/controle_tirages_456.json`, ou `planchers_456.json` pour le réglage relevé au plancher). Même cible (40 à 70 %, visée 55 %).
Usage : python affinage_ch1_10.py <état.json> [workers]"""
import json, os, pathlib, subprocess, sys, statistics as st, concurrent.futures as cf
ROOT = pathlib.Path("C:/Projet/For the Fortress!")
V = ROOT / "design/essais/equilibre_bonus"
GODOT = "C:/Projet/.tools/Godot-4.7.2/Godot_v4.7.2-stable_win64_console.exe"
FLAGS = getattr(subprocess, "CREATE_NO_WINDOW", 0) | getattr(subprocess, "BELOW_NORMAL_PRIORITY_CLASS", 0)
STATE = pathlib.Path(sys.argv[1])
WORKERS = int(sys.argv[2]) if len(sys.argv) > 2 else 14
LOW, HIGH, AIM = 0.40, 0.70, 0.55
MIN_COEF, MAX_COEF = 105, 320
SEEDS = (4, 5, 6, 7, 8, 9)
MISSIONS = range(1, 101)


def study(item):
    m, f, seed, coef = item
    env = {**os.environ, "MISSIONS": str(m), "FACTIONS": str(f), "SEED": str(seed), "POLICY": "refwise", "REFONLY": "", "REINFORCE": "", "V252": "", "HEROIC": "1", "HEROIC_COEF": str(coef)}
    for k in ("HPMUL", "HEROIC_HP", "HEROIC_WAVES"): env.pop(k, None)
    r = subprocess.run([GODOT, "--headless", "--path", str(ROOT / "prototype"), "--script", "res://tools/faction_study.gd"], env=env, capture_output=True, text=True,
                       encoding="utf-8", errors="replace", timeout=3600, creationflags=FLAGS)
    best = 0.0
    for line in r.stdout.splitlines():
        p = line.split()
        if len(p) >= 8 and p[0] == "STUDY" and p[5] == "victory" and float(p[7]) > 0: best = max(best, float(p[6]) / float(p[7]))
    return m, f, seed, coef, best


def candidate(data):
    easy = [c for c, v in data.items() if v > HIGH]
    hard = [c for c, v in data.items() if v < LOW]
    lo = max(easy) if easy else None
    hi = min(hard) if hard else None
    if lo is not None and hi is not None: return None if hi - lo <= 1 else (lo + hi) // 2
    if lo is not None: return "edge" if lo >= MAX_COEF else min(MAX_COEF, lo + max(3, round((data[lo] - AIM) * 60)))
    if hi <= MIN_COEF: return "edge"
    return max(MIN_COEF, hi - max(3, round((AIM - data[hi]) * 60)))


if STATE.exists():
    state = json.loads(STATE.read_text(encoding="utf-8"))
else:
    calib = json.loads((V / "v262/etat_calibrage.json").read_text(encoding="utf-8"))
    control = json.loads((V / "v262/controle_tirages_456.json").read_text(encoding="utf-8"))
    floors = json.loads((V / "v262/planchers_456.json").read_text(encoding="utf-8"))["measured"]
    state = {}
    for m in MISSIONS:
        for f in (0, 1):
            k = "%d,%d" % (m, f); done = int(calib[k]["done"]); c = max(done, MIN_COEF)
            if c == done:
                seeds = dict(zip(("7", "8", "9"), calib[k]["three"][str(done)])); seeds.update(control[k])
            else:
                seeds = dict(floors["%d,%d,%d" % (m, f, c)])  # tirages 4 à 6 au plancher ; 7 à 9 à mesurer
            state[k] = {"six": {str(c): seeds}, "done": None, "start": c}
save = lambda: STATE.write_text(json.dumps(state), encoding="utf-8")
keys = sorted(state, key=lambda k: tuple(map(int, k.split(","))))
for round_index in range(12):
    todo = []
    for k in keys:
        s = state[k]
        if s["done"] is not None: continue
        m, f = map(int, k.split(","))
        missing = [(c, seed) for c, v in s["six"].items() for seed in SEEDS if str(seed) not in v]
        if missing:
            todo += [(m, f, seed, int(c)) for c, seed in missing]; continue
        data = {int(c): st.mean(v.values()) for c, v in s["six"].items()}
        inside = [c for c, v in data.items() if LOW <= v <= HIGH]
        if inside: s["done"] = min(inside, key=lambda c: abs(data[c] - AIM)); continue
        c = candidate(data)
        if c is None or c == "edge": s["done"] = min(data, key=lambda c: (abs(data[c] - AIM), c)); s["edge"] = True; continue
        todo += [(m, f, seed, c) for seed in SEEDS]
    if not todo: break
    with cf.ThreadPoolExecutor(WORKERS) as pool:
        for m, f, seed, coef, best in pool.map(study, todo):
            state["%d,%d" % (m, f)]["six"].setdefault(str(coef), {})[str(seed)] = best
    save()
    print("tour %d : %d études, reste %d" % (round_index + 1, len(todo), sum(1 for k in keys if state[k]["done"] is None)), flush=True)
save()
print("fini", sum(1 for k in keys if state[k]["done"] is not None), "bornes", sum(1 for k in keys if state[k].get("edge")),
      "changés", sum(1 for k in keys if int(state[k]["done"]) != state[k]["start"]), flush=True)
