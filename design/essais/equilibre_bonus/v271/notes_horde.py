"""Notes des bonus pour la Horde (v0.271) : même méthode que la v0.255 (`tools/bonus_study.gd`, armée de référence, bonus imposé au premier choix,
40 missions 2, 7, …, 197, tirages 7, 8 et 9), avec les règles actuelles (versions Horde de la v0.271) et, avec V270=1, les règles d'avant.
Usage : python notes_horde.py <sortie.json> [workers] [codes séparés par des virgules] [faction] [new : règles actuelles seulement]
Note d'un bonus : moyenne des PV de forteresse restants en % (0 en cas de défaite)."""
import json, os, subprocess, sys, concurrent.futures, pathlib

GODOT = "C:/Projet/.tools/Godot-4.7.2/Godot_v4.7.2-stable_win64_console.exe"
PROTO = str(pathlib.Path(__file__).resolve().parents[4] / "prototype")
MISSIONS = list(range(2, 200, 5))
SEEDS = [7, 8, 9]
FLAGS = 0x08000000 | 0x00004000  # CREATE_NO_WINDOW | BELOW_NORMAL_PRIORITY_CLASS


def run(job):
    missions, seed, codes, old, faction = job
    env = dict(os.environ, MISSIONS=",".join(map(str, missions)), FACTIONS=str(faction), SEED=str(seed), CODES=",".join(map(str, codes)))
    if old: env["V270"] = "1"
    else: env.pop("V270", None)
    out = subprocess.run([GODOT, "--headless", "--path", PROTO, "--script", "res://tools/bonus_study.gd"], env=env, capture_output=True, text=True,
                         encoding="utf-8", errors="replace", creationflags=FLAGS, timeout=3600).stdout
    rows = []
    for line in out.splitlines():
        p = line.split()
        if p and p[0] == "BONUS":
            rows.append({"m": int(p[1]), "f": int(p[2]), "seed": int(p[3]), "code": int(p[4]), "result": p[5], "hp": int(p[6]), "max": int(p[7]), "old": old})
    return rows


def main():
    output = sys.argv[1]
    workers = int(sys.argv[2]) if len(sys.argv) > 2 else 6
    codes = [int(c) for c in sys.argv[3].split(",")] if len(sys.argv) > 3 and sys.argv[3] else [-1, 0, 3, 7, 8, 9, 14, 15, 16, 23, 24, 29, 30, 37, 52, 56]
    faction = int(sys.argv[4]) if len(sys.argv) > 4 else 1
    olds = (False,) if len(sys.argv) > 5 and sys.argv[5] == "new" else (True, False)
    jobs = []
    for old in olds:
        for seed in SEEDS:
            for start in range(0, len(MISSIONS), 5):
                jobs.append((MISSIONS[start:start + 5], seed, codes, old, faction))
    rows = []
    with concurrent.futures.ThreadPoolExecutor(workers) as pool:
        for done, part in enumerate(pool.map(run, jobs), 1):
            rows.extend(part)
            if done % 8 == 0: print(f"{done}/{len(jobs)}", flush=True)
    json.dump(rows, open(output, "w", encoding="utf-8"))
    notes = {}
    for old in olds:
        for code in codes:
            values = [100 * r["hp"] / r["max"] if r["result"] == "victory" else 0 for r in rows if r["old"] == old and r["code"] == code]
            losses = sum(1 for r in rows if r["old"] == old and r["code"] == code and r["result"] != "victory")
            notes[(old, code)] = (sum(values) / len(values) if values else float("nan"), losses, len(values))
    print("code  avant  après  (défaites avant/après sur %d)" % notes[(False, codes[0])][2])
    for code in codes:
        a, b = notes.get((True, code), (float("nan"), -1, 0)), notes[(False, code)]
        print(f"{code:4d} {a[0]:6.1f} {b[0]:6.1f}   {a[1]:3d} / {b[1]:3d}")


if __name__ == "__main__":
    main()
