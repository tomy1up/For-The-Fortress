"""Lance `marges.gd` en plusieurs processus sans fenêtre, en priorité minimale ; reprise possible.
Usage : python marges.py <sortie> <difficulté 0|1> <missions, ex. 1-200 ou 95,155> <premier tirage> <dernier tirage> <processus> [k,k,…] [configurations].
Une mission peut porter ses propres réglages : « 4@c118+c119,14@c113 » (voir `marges.gd`). PROJET=<copie du jeu> et SCALE=<facteurs> mesurent un réglage de `v343_arbres/essai.py` ; OUT=<dossier> des sorties. Sortie : `<sortie>.txt`, lignes « mission tirage configuration k marge »."""
import concurrent.futures as cf, os, pathlib, subprocess, sys, threading, time
H = pathlib.Path(__file__).resolve().parent; G = "C:/Projet/.tools/Godot-4.7.2/Godot_v4.7.2-stable_win64_console.exe"; FLAGS = 0x08000000 | 0x00000040
name, hard, ms, a, b, w = sys.argv[1:7]; K = (sys.argv[7] if len(sys.argv) > 7 else "100").split(",")
CONFIGS = sys.argv[8].split(";") if len(sys.argv) > 8 else ["0:002:3", "0:001:3", "0:000:3", "2:011:3", "2:112:3", "2:111:3", "1:202:3", "1:200:3", "1:022:3"]
M = [(m, None) for p in ms.split(",") if "@" not in p for m in (range(int(p.split("-")[0]), int(p.split("-")[1]) + 1) if "-" in p else [int(p)])]
M += [(int(p.split("@")[0]), p.split("@", 1)[1].split("+")) for p in ms.split(",") if "@" in p]
OUT = pathlib.Path(os.environ.get("OUT", H)) / f"{name}.txt"; done = {tuple(l.split()[:4]) for l in OUT.read_text().splitlines()} if OUT.exists() else set(); lock = threading.Lock()
def run(q):
    m, s, e, k, cs = q; env = {**os.environ, "HARD": hard, "MISSIONS": str(m), "SEED_FROM": str(s), "SEED_TO": str(e), "K": k, "CONFIGS": ";".join(cs)}
    for attempt in range(3):
        r = subprocess.run([G, "--headless", "--path", os.environ.get("PROJET", str(H.parents[3] / "prototype")), "--script", str(H / "marges.gd")], env=env, capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=1800, creationflags=FLAGS)
        L = [l[2:] for l in r.stdout.splitlines() if l.startswith("G ")]
        if len(L) == len(cs) * (e - s + 1): break
        print("relance", q[:4], len(L), "code", r.returncode, r.stdout[-200:], r.stderr[-300:], flush=True)
    else: raise RuntimeError(q)
    with lock, OUT.open("a", encoding="utf-8", newline="\n") as f: f.write("\n".join(L) + "\n")
Q = [] # un lot = une mission, un réglage de PV et jusqu'à six tirages qui se suivent avec les mêmes configurations à jouer
for m, own in M:
    for k in own or K:
        for s in range(int(a), int(b) + 1):
            todo = [c for c in CONFIGS if (str(m), str(s), c, k) not in done]
            if not todo: continue
            if Q and Q[-1][0] == m and Q[-1][3] == k and Q[-1][4] == todo and Q[-1][2] == s - 1 and s - Q[-1][1] < 6: Q[-1][2] = s
            else: Q.append([m, s, s, k, todo])
t0 = time.time(); print(name, len(Q), "lots", flush=True)
with cf.ThreadPoolExecutor(int(w)) as pool:
    for n, f in enumerate(cf.as_completed([pool.submit(run, q) for q in Q]), 1):
        f.result()
        if n % 20 == 0 or n == len(Q): print(f"{n}/{len(Q)} {time.time()-t0:.0f} s", flush=True)
