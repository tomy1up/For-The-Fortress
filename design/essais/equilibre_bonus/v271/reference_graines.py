"""v0.271 : l'armée de référence de la Horde (choix de bonus avisé) rejouée en Normal sur 30 graines et les 200 missions, aux PV de la v0.270.
Trois conditions : « ancien » (instantané v0.270 : règles et notes d'avant), « nouveau » (versions Horde et nouvelles notes), « regles_seules » (instantané des versions Horde avec les notes de la v0.270).
Usage : python reference_graines.py <sortie.json> <instantané v0.270> <copie « règles seules »> [workers]"""
import concurrent.futures as cf, json, os, pathlib, subprocess, sys
ROOT = pathlib.Path(__file__).resolve().parents[4]
GODOT = "C:/Projet/.tools/Godot-4.7.2/Godot_v4.7.2-stable_win64_console.exe"
FLAGS = 0x08000000 | 0x00004000
P = {"ancien": pathlib.Path(sys.argv[2]) / "prototype", "nouveau": ROOT / "prototype", "regles_seules": pathlib.Path(sys.argv[3]) / "prototype"}


def run(item):
    cond, seed, first = item
    env = {**os.environ, "FIRST": str(first), "LAST": str(first + 49), "FACTIONS": "1", "REFONLY": "1", "POLICY": "refwise", "SEED": str(seed)}
    for k in ("MISSIONS", "HPMUL", "HEROIC", "HEROIC_COEF", "HEROIC_HP", "HEROIC_WAVES", "V270", "V252", "REINFORCE", "OLDREF", "AUX", "SAME_HP"): env.pop(k, None)
    for _ in range(4):
        out = subprocess.run([GODOT, "--headless", "--path", str(P[cond]), "--script", "res://tools/faction_study.gd"], env=env, capture_output=True, text=True,
                             encoding="utf-8", errors="replace", creationflags=FLAGS, timeout=3600).stdout
        rows = [l.split() for l in out.splitlines() if l.startswith("REF")]
        if len(rows) == 50: return item, {int(r[1]): (round(int(r[4]) / int(r[5]), 4) if r[3] == "victory" else 0.0) for r in rows}
        print("relance", item, len(rows), flush=True)
    raise RuntimeError(item)


data = {}
items = [(c, s, f) for c in P for s in range(1, 31) for f in (1, 51, 101, 151)]
with cf.ThreadPoolExecutor(int(sys.argv[4]) if len(sys.argv) > 4 else 12) as ex:
    for (c, s, f), rows in ex.map(run, items):
        for m, v in rows.items(): data[f"{c},{s},{m}"] = v
pathlib.Path(sys.argv[1]).write_text(json.dumps(data), encoding="utf-8")
print("fini", len(data), flush=True)
