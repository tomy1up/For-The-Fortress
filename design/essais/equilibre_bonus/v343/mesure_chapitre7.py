"""Chapitre 7 remesuré sur la v0.343 : 10 missions x 2 factions x 30 tirages (1 à 30), 30 compositions et l'armée de référence.
Conditions : voir `mesure_chapitre7.gd`. Reprise possible : seuls les lots absents sont joués.
Usage : python mesure_chapitre7.py <condition> [processus] [missions, ex. 61-70]
Sortie : `<condition>.json`, clé "mission,faction,tirage" -> {"ref": pv %, "p": {"arbre-composition": pv % (0 si défaite)}} ; compositions refusées faute d'or absentes."""
import concurrent.futures as cf, json, os, pathlib, subprocess, sys, time
HERE = pathlib.Path(__file__).resolve().parent; ROOT = HERE.parents[3]
GODOT = "C:/Projet/.tools/Godot-4.7.2/Godot_v4.7.2-stable_win64_console.exe"; FLAGS = 0x08000000 | 0x00004000  # sans fenêtre, priorité basse
COND = sys.argv[1]; WORKERS = int(sys.argv[2]) if len(sys.argv) > 2 else 12
A, B = map(int, (sys.argv[3] if len(sys.argv) > 3 else "61-70").split("-"))
OUT = HERE / f"{COND}.json"; DATA = json.loads(OUT.read_text(encoding="utf-8")) if OUT.exists() else {}


def run(task):
    m, f, lo, hi = task
    env = {k: v for k, v in os.environ.items() if k not in ("HPMUL", "HEROIC", "HEROIC_HP", "HEROIC_WAVES", "HEROIC_COEF", "SAME_HP", "OLDREF", "AUX", "REINFORCE", "REFONLY", "SIX", "POLICY", "LEGACY", "V232", "V252", "V270", "V274", "V275", "V276")}
    env.update(CONDITION=COND, MISSION=str(m), FACTION=str(f), SEED_FROM=str(lo), SEED_TO=str(hi))
    for _ in range(3):
        r = subprocess.run([GODOT, "--headless", "--path", str(ROOT / "prototype"), "--script", str(HERE / "mesure_chapitre7.gd")], env=env, capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=1800, creationflags=FLAGS)
        res, lines = {}, 0
        for line in r.stdout.splitlines():
            p = line.split()
            if len(p) != 10 or p[0] not in "MR": continue
            lines += 1; e = res.setdefault(f"{p[2]},{p[3]},{p[4]}", {"ref": None, "p": {}})
            if p[7] == "refus": continue
            v = round(100 * int(p[8]) / int(p[9]), 1) if p[7] == "victory" else 0
            if p[0] == "R": e["ref"] = v
            else: e["p"][p[5] + "-" + p[6]] = v
        if lines == 31 * (hi - lo + 1): return res
        print("relance", task, lines, r.stderr[-300:], flush=True)
    raise RuntimeError(task)


tasks = [(m, f, lo, lo + 4) for lo in range(1, 31, 5) for m in range(A, B + 1) for f in (0, 1) if any(f"{m},{f},{s}" not in DATA for s in range(lo, lo + 5))]
t0 = time.time(); print(COND, len(tasks), "lots", flush=True)
with cf.ThreadPoolExecutor(WORKERS) as pool:
    for n, res in enumerate(pool.map(run, tasks), 1):
        DATA.update(res)
        if n % 10 == 0 or n == len(tasks):
            OUT.write_text(json.dumps(DATA, separators=(",", ":")), encoding="utf-8"); print(f"{n}/{len(tasks)} {time.time()-t0:.0f} s", flush=True)
print("fini", flush=True)
