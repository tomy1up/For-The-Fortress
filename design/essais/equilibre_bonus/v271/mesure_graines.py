"""v0.271 : mesure avec beaucoup de graines et peu de missions. Constat (29 novembre 2026) : une même graine donne les mêmes offres de bonus dans toutes les missions, donc des marges
presque identiques d'une mission à l'autre ; l'observation indépendante est la graine, pas la mission. Trois à six graines ne suffisent pas pour estimer une moyenne.
Missions 5, 15, …, 195 (une par chapitre) ; graines 1 à N, les mêmes pour toutes les conditions. Conditions : « ancien » = instantané de la v0.270 (règles et notes d'avant),
« nouveau » = arbre de travail (versions Horde de la v0.271, nouvelles notes, coefficients de PV de la v0.270).
Usage : python mesure_graines.py <sortie.json> <instantané v0.270> [workers] [graines, ex. 30]
Clé : "cond,faction,mode,politique,mission,graine" -> [meilleure marge, parties gagnées sur 30]."""
import json, os, pathlib, subprocess, sys, concurrent.futures as cf

ROOT = pathlib.Path(__file__).resolve().parents[4]
GODOT = "C:/Projet/.tools/Godot-4.7.2/Godot_v4.7.2-stable_win64_console.exe"
FLAGS = 0x08000000 | 0x00004000  # CREATE_NO_WINDOW | BELOW_NORMAL_PRIORITY_CLASS
OUT = pathlib.Path(sys.argv[1])
SNAP = pathlib.Path(sys.argv[2])
WORKERS = int(sys.argv[3]) if len(sys.argv) > 3 else 14
SEEDS = range(1, (int(sys.argv[4]) if len(sys.argv) > 4 else 30) + 1)
MISSIONS = range(5, 200, 10)
PROJECTS = {"ancien": SNAP / "prototype", "nouveau": ROOT / "prototype"}
# (condition, faction, mode, politique) : faction 1 = Horde, 0 = Alliance ; mode heroique = HEROIC=1, normal ; politique avise = refwise, premiere = première offre
CONDITIONS = [(c, 1, "heroique", p) for c in ("ancien", "nouveau") for p in ("avise", "premiere")]
CONDITIONS += [(c, 1, "normal", "premiere") for c in ("ancien", "nouveau")]
CONDITIONS += [("ancien", 0, "heroique", p) for p in ("avise", "premiere")]
CONDITIONS += [("ancien", 0, "normal", "premiere")]


def run(item):
    cond, f, mode, policy, m, s = item
    env = {**os.environ, "MISSIONS": str(m), "FACTIONS": str(f), "SEED": str(s), "POLICY": "refwise" if policy == "avise" else "", "REFONLY": "", "REINFORCE": "", "V252": ""}
    for k in ("HPMUL", "HEROIC", "HEROIC_HP", "HEROIC_WAVES", "HEROIC_COEF", "SAME_HP", "OLDREF", "AUX", "V270"): env.pop(k, None)
    if mode == "heroique": env["HEROIC"] = "1"
    for attempt in range(4):
        r = subprocess.run([GODOT, "--headless", "--path", str(PROJECTS[cond]), "--script", "res://tools/faction_study.gd"], env=env, capture_output=True, text=True,
                           encoding="utf-8", errors="replace", timeout=3600, creationflags=FLAGS)
        best, wins, count = 0.0, 0, 0
        for line in r.stdout.splitlines():
            p = line.split()
            if len(p) >= 8 and p[0] == "STUDY":
                count += 1
                if p[5] == "victory" and float(p[7]) > 0:
                    wins += 1; best = max(best, float(p[6]) / float(p[7]))
        if count == 30: break
        print("relance", item, count, flush=True)
    if count != 30: raise RuntimeError(item)
    return item, [round(best, 4), wins]


def main():
    data = json.loads(OUT.read_text(encoding="utf-8")) if OUT.exists() else {}
    todo = [(c, f, mode, p, m, s) for s in SEEDS for (c, f, mode, p) in CONDITIONS for m in MISSIONS]
    todo = [t for t in todo if ",".join(map(str, t)) not in data]
    print("études à faire :", len(todo), flush=True)
    with cf.ThreadPoolExecutor(WORKERS) as pool:
        for done, (item, value) in enumerate(pool.map(run, todo), 1):
            data[",".join(map(str, item))] = value
            if done % 100 == 0:
                OUT.write_text(json.dumps(data), encoding="utf-8"); print(f"{done}/{len(todo)}", flush=True)
    OUT.write_text(json.dumps(data), encoding="utf-8")
    print("fini", len(todo), flush=True)


if __name__ == "__main__":
    main()
