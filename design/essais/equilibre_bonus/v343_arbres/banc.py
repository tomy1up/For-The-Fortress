"""Lance `seuils.gd` en plusieurs processus sans fenêtre, en priorité minimale. Reprise possible : seuls les seuils absents sont calculés.
Usage : python banc.py selection|campagne|cause|controle [processus]. Sorties : `<étape>.txt`, lignes « S mission faction tirage arbre:ordre:plan:mode seuil »."""
import concurrent.futures as cf, itertools, json, os, pathlib, subprocess, sys, threading, time
H = pathlib.Path(__file__).resolve().parent; STEP = sys.argv[1]; W = int(sys.argv[2]) if len(sys.argv) > 2 else 8
G = "C:/Projet/.tools/Godot-4.7.2/Godot_v4.7.2-stable_win64_console.exe"; FLAGS = 0x08000000 | 0x00000040  # sans fenêtre, priorité minimale
NATURAL = {0: "0", 1: "2", 2: "1"}  # arbre -> unité améliorée : hache, chaman, sapeur
PAIRS = ("00", "01", "10", "11", "02", "20")  # deux unités payables avec 150 or
ALL = [f"{t}:{p}{z}:{plan}:0" for t in range(3) for p in PAIRS for z in "012" if NATURAL[t] in p + z for plan in range(4)]
def chosen(): return json.loads((H / "armees.json").read_text())
if STEP == "selection": MISSIONS, SEEDS, CONFIGS = (25, 65, 105, 145, 185), (101, 102), ALL
elif STEP == "campagne": MISSIONS, SEEDS, CONFIGS = tuple(range(5, 200, 10)), range(1, 31), sum(chosen().values(), [])
elif STEP == "controle": MISSIONS, SEEDS, CONFIGS = tuple(range(8, 200, 10)), range(1, 31), sum(chosen().values(), [])
elif STEP == "cause": MISSIONS, SEEDS, CONFIGS = (25, 65, 105, 145, 185), range(1, 31), [c[:-1] + str(m) for v in chosen().values() for c in v[:1] for m in (1, 2, 3)]
OUT = H / f"{STEP}.txt"; done = {tuple(l.split()[1:5]) for l in OUT.read_text().splitlines()} if OUT.exists() else set(); lock = threading.Lock()
CHUNK = 12
def run(t):
    m, s, cs = t; env = {**os.environ, "FACTION": "1", "MISSIONS": str(m), "SEED_FROM": str(s), "SEED_TO": str(s), "CONFIGS": ";".join(cs)}; env.pop("CHECK", None)
    r = subprocess.run([G, "--headless", "--path", str(H.parents[3] / "prototype"), "--script", str(H / "seuils.gd")], env=env, capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=1800, creationflags=FLAGS)
    L = [l for l in r.stdout.splitlines() if l.startswith("S ")]
    if len(L) != len(cs): raise RuntimeError((t[:2], len(L), r.stderr[-300:]))
    with lock, OUT.open("a", encoding="utf-8", newline="\n") as f: f.write("\n".join(L) + "\n")
tasks = []
for s in SEEDS:
    for m in MISSIONS:
        todo = [c for c in CONFIGS if (str(m), "1", str(s), c) not in done]
        tasks += [(m, s, todo[i:i + CHUNK]) for i in range(0, len(todo), CHUNK)]
t0 = time.time(); print(STEP, len(CONFIGS), "configurations,", len(tasks), "lots", flush=True)
with cf.ThreadPoolExecutor(W) as pool:
    fs = [pool.submit(run, t) for t in tasks]
    for n, f in enumerate(cf.as_completed(fs), 1):
        f.result()
        if n % 20 == 0 or n == len(tasks): print(f"{n}/{len(tasks)} {time.time()-t0:.0f} s", flush=True)
print("fini", flush=True)
