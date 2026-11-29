"""v0.271 (copie de `v270/mesure_joueur_ordinaire.py`, Horde seule, après les versions Horde des bonus et le recalage) : Héroïque mesuré pour un joueur ordinaire, qui prend toujours la première offre de bonus (POLICY vide de `faction_study.gd`),
comparé au joueur avisé du calibrage (POLICY=refwise), sur les mêmes tirages et aux coefficients du catalogue (v0.266).
Pour chaque mission, faction, tirage et joueur : les 30 compositions (3 arbres x 10 armées) et l'armée de référence (REFONLY=1).
Usage : python mesure_joueur_ordinaire.py <sortie.json> [workers] [tirages, ex. 1,2,3]"""
import json, os, pathlib, subprocess, sys, concurrent.futures as cf
ROOT = pathlib.Path("C:/Projet/For the Fortress!")
GODOT = "C:/Projet/.tools/Godot-4.7.2/Godot_v4.7.2-stable_win64_console.exe"
FLAGS = getattr(subprocess, "CREATE_NO_WINDOW", 0) | getattr(subprocess, "BELOW_NORMAL_PRIORITY_CLASS", 0)
OUT = pathlib.Path(sys.argv[1])
WORKERS = int(sys.argv[2]) if len(sys.argv) > 2 else 16
SEEDS = [int(s) for s in sys.argv[3].split(",")] if len(sys.argv) > 3 else [1, 2, 3]
POLICIES = {"premiere": "", "avise": "refwise"}


def run(item):
    m, f, seed, policy, ref = item
    env = {**os.environ, "MISSIONS": str(m), "FACTIONS": str(f), "SEED": str(seed), "POLICY": POLICIES[policy], "REFONLY": "1" if ref else "",
           "REINFORCE": "", "V252": "", "HEROIC": "1"}
    for k in ("HPMUL", "HEROIC_HP", "HEROIC_WAVES", "HEROIC_COEF", "SAME_HP", "OLDREF", "AUX"): env.pop(k, None)
    for attempt in range(4):
        r = subprocess.run([GODOT, "--headless", "--path", str(ROOT / "prototype"), "--script", "res://tools/faction_study.gd"], env=env, capture_output=True,
                           text=True, encoding="utf-8", errors="replace", timeout=3600, creationflags=FLAGS)
        margins = []
        for line in r.stdout.splitlines():
            p = line.split()
            if ref and len(p) >= 6 and p[0] == "REF": margins.append(float(p[4]) / float(p[5]) if p[3] == "victory" and float(p[5]) > 0 else 0.0)
            if not ref and len(p) >= 8 and p[0] == "STUDY": margins.append(float(p[6]) / float(p[7]) if p[5] == "victory" and float(p[7]) > 0 else 0.0)
        if len(margins) == (1 if ref else 30): break
        print("relance", item, len(margins), flush=True)
    return item, margins


data = json.loads(OUT.read_text(encoding="utf-8")) if OUT.exists() else {}
todo = [(m, f, s, p, ref) for ref in (True, False) for p in POLICIES for s in SEEDS for m in range(1, 201) for f in (1,)
        if "%d,%d,%d,%s,%s" % (m, f, s, p, "ref" if ref else "all") not in data]
print("études à faire : %d" % len(todo), flush=True)
done = 0
with cf.ThreadPoolExecutor(WORKERS) as pool:
    for (m, f, s, p, ref), margins in pool.map(run, todo):
        expected = 1 if ref else 30
        if len(margins) != expected: print("ERREUR %d %d %d %s %s : %d résultats" % (m, f, s, p, ref, len(margins)), flush=True); continue
        data["%d,%d,%d,%s,%s" % (m, f, s, p, "ref" if ref else "all")] = margins
        done += 1
        if done % 100 == 0:
            OUT.write_text(json.dumps(data), encoding="utf-8"); print("%d/%d" % (done, len(todo)), flush=True)
OUT.write_text(json.dumps(data), encoding="utf-8")
print("fini %d" % done, flush=True)
