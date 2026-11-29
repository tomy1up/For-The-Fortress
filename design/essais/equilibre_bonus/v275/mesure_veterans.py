"""v0.275 : force des Vétérans (types 40 et 45) avant et après la correction de leur bonus, en Normal, première carte proposée (référence de MAJ-79), talents réels, 30 graines.

- `sans` : meilleure des compositions de base (aucune unité de boutique) ; `avant` : meilleure composition avec au moins un Vétéran, bonus effacé à chaque vague (règles v0.274) ; `apres` : règles v0.275.
- `boutique` : même mesure pour chaque autre unité de boutique débloquée, pour situer les Vétérans (missions 188 et 198).
- Marge = PV de forteresse restants / maximum de la meilleure composition (0 si aucune ne gagne). L'unité d'observation est la graine.
Aucun réglage n'est tiré de cette mesure. Usage : python mesure_veterans.py <dossier prototype figé> [workers]. Reprise possible (`mesure_veterans.json`)."""
import concurrent.futures as cf, json, os, pathlib, subprocess, sys
HERE = pathlib.Path(__file__).parent; PROJECT = sys.argv[1]; WORKERS = int(sys.argv[2]) if len(sys.argv) > 2 else 12
GODOT = "C:/Projet/.tools/Godot-4.7.2/Godot_v4.7.2-stable_win64_console.exe"; FLAGS = 0x08000000 | 0x00004000
OUT = HERE / "mesure_veterans.json"; DATA = json.loads(OUT.read_text(encoding="utf-8")) if OUT.exists() else {}
SHOP = {0: [6, 7, 10, 11, 12, 13, 14, 15, 22, 23, 24, 25, 30, 31, 32, 36, 37, 38, 39], 1: [8, 9, 16, 17, 18, 19, 20, 21, 26, 27, 28, 29, 33, 34, 35, 41, 42, 43, 44]}
VET = {0: 40, 1: 45}


def run(task):
    kind, faction, mission, seed, type_ = task
    env = {k: v for k, v in os.environ.items() if k not in ("HEROIC", "HEROIC_COEF", "HPMUL", "REFONLY", "REINFORCE", "V252", "V270", "V274", "AUX", "AUXTYPES", "SAME_HP", "OLDREF")}
    env.update({"MISSIONS": str(mission), "FACTIONS": str(faction), "SEED": str(seed), "POLICY": "first"})
    if kind != "sans": env.update({"AUX": "1", "AUXTYPES": str(type_)})
    if kind == "avant": env["V274"] = "1"
    for attempt in range(4):
        r = subprocess.run([GODOT, "--headless", "--path", PROJECT, "--script", "res://tools/faction_study.gd"], env=env, capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=3600, creationflags=FLAGS)
        count, best, wins = 0, 0.0, 0
        for line in r.stdout.splitlines():
            p = line.split()
            if p and p[0] == ("STUDY" if kind == "sans" else "STUDYAUX"):
                res, hp, mx = (p[5], p[6], p[7]) if kind == "sans" else (p[6], p[7], p[8])
                count += 1
                if res == "victory" and float(mx) > 0: wins += 1; best = max(best, float(hp) / float(mx))
        if count == 30: return task, [round(best, 4), wins]
        print("relance", task, count, flush=True)
    raise RuntimeError(task)


def main():
    tasks = []
    for seed in range(1, 31):
        for faction in (0, 1):
            for mission in (183, 188, 193, 198):
                tasks += [("sans", faction, mission, seed, -1), ("avant", faction, mission, seed, VET[faction]), ("apres", faction, mission, seed, VET[faction])]
    for seed in range(1, 31):
        for faction in (0, 1):
            for mission in (188, 198): tasks += [("boutique", faction, mission, seed, t) for t in SHOP[faction]]
    key = lambda t: "%s,%d,%d,%d,%d" % t
    todo = [t for t in tasks if key(t) not in DATA]
    print(len(todo), "études", flush=True)
    with cf.ThreadPoolExecutor(WORKERS) as pool:
        for n, (t, v) in enumerate(pool.map(run, todo), 1):
            DATA[key(t)] = v
            if n % 100 == 0: OUT.write_text(json.dumps(DATA), encoding="utf-8"); print(f"{n}/{len(todo)}", flush=True)
    OUT.write_text(json.dumps(DATA), encoding="utf-8"); print("fini", flush=True)


if __name__ == "__main__": main()
