"""v0.271 : marge de la meilleure des 30 compositions de la Horde en Normal (première offre, tirages 7, 8 et 9 : méthode de MAJ-79 et du recalage de la v0.254),
avec les versions Horde des bonus (règles actuelles) et, si demandé, avec les règles d'avant (V270=1). Coefficients de PV : ceux du catalogue, ou HPMUL par réglage.
Usage : python normal_horde.py <sortie.json> [workers] [old+new|new] [missions, ex. 1-200 ou 4,9,12] [fichier de coefficients {"m": coef}]
Clé du résultat : "mission,tirage,old" -> meilleure marge (0 si les 30 compositions perdent)."""
import json, os, pathlib, subprocess, sys, concurrent.futures as cf

ROOT = pathlib.Path(__file__).resolve().parents[4]
GODOT = "C:/Projet/.tools/Godot-4.7.2/Godot_v4.7.2-stable_win64_console.exe"
FLAGS = 0x08000000 | 0x00004000  # CREATE_NO_WINDOW | BELOW_NORMAL_PRIORITY_CLASS
SEEDS = (7, 8, 9)


def study(item):
    m, seed, old, coef = item
    env = {**os.environ, "MISSIONS": str(m), "FACTIONS": "1", "SEED": str(seed), "POLICY": "", "REFONLY": "", "REINFORCE": "", "V252": ""}
    for k in ("HPMUL", "HEROIC", "HEROIC_HP", "HEROIC_COEF", "HEROIC_WAVES", "V270"): env.pop(k, None)
    if old: env["V270"] = "1"
    if coef is not None: env["HPMUL"] = str(coef)
    r = subprocess.run([GODOT, "--headless", "--path", str(ROOT / "prototype"), "--script", "res://tools/faction_study.gd"], env=env, capture_output=True, text=True,
                       encoding="utf-8", errors="replace", timeout=3600, creationflags=FLAGS)
    best, count = 0.0, 0
    for line in r.stdout.splitlines():
        p = line.split()
        if len(p) >= 8 and p[0] == "STUDY":
            count += 1
            if p[5] == "victory" and float(p[7]) > 0: best = max(best, float(p[6]) / float(p[7]))
    return m, seed, old, coef, best, count


def parse_missions(text):
    result = []
    for part in text.split(","):
        if "-" in part:
            a, b = part.split("-"); result.extend(range(int(a), int(b) + 1))
        elif part: result.append(int(part))
    return result


def main():
    out = pathlib.Path(sys.argv[1])
    workers = int(sys.argv[2]) if len(sys.argv) > 2 else 6
    olds = (True, False) if len(sys.argv) <= 3 or sys.argv[3] == "old+new" else (False,)
    missions = parse_missions(sys.argv[4]) if len(sys.argv) > 4 else list(range(1, 201))
    coefs = {int(k): v for k, v in json.loads(pathlib.Path(sys.argv[5]).read_text(encoding="utf-8")).items()} if len(sys.argv) > 5 else {}
    data = json.loads(out.read_text(encoding="utf-8")) if out.exists() else {}
    items = [(m, s, o, coefs.get(m)) for o in olds for m in missions for s in SEEDS]
    items = [it for it in items if f"{it[0]},{it[1]},{int(it[2])}" + (f",{it[3]}" if it[3] is not None else "") not in data]
    print(f"études à faire : {len(items)}", flush=True)
    with cf.ThreadPoolExecutor(workers) as pool:
        for done, (m, s, o, c, best, count) in enumerate(pool.map(study, items), 1):
            if count != 30: print(f"anomalie {m} {s} {o} : {count} lignes", flush=True)
            data[f"{m},{s},{int(o)}" + (f",{c}" if c is not None else "")] = best
            if done % 50 == 0:
                out.write_text(json.dumps(data), encoding="utf-8"); print(f"{done}/{len(items)}", flush=True)
    out.write_text(json.dumps(data), encoding="utf-8")
    print("fini", len(items), flush=True)


if __name__ == "__main__":
    main()
