"""Partie témoin des suites de campagne (armée de référence, tirage fixe) pour plusieurs PV ennemis : `python temoin.py <sortie> <processus> <réglages k,k,…> <missions ou mission@k+k,…>`.
Lignes « mission tirage ref k PV restants » (0 : défaite). Reprise possible ; réglages écrits comme dans `faciles_horde/marges.gd`."""
import concurrent.futures as cf, os, pathlib, sys, threading, time
H = pathlib.Path(__file__).resolve().parent; sys.path.insert(0, str(H.parent))
from lancer import godot
name, w, K, ms = sys.argv[1:5]; OUT = H / f"{name}.txt"; lock = threading.Lock()
done = {(l.split()[0], l.split()[3]) for l in OUT.read_text().splitlines()} if OUT.exists() else set(); Q = []
for p in ms.split(","):
    if "@" in p: m, k = p.split("@", 1); Q.append((m, k.split("+")))
    else: Q += [(str(m), K.split(",")) for m in (range(int(p.split("-")[0]), int(p.split("-")[1]) + 1) if "-" in p else [p])]
def run(m, ks):
    ks = [k for k in ks if (m, k) not in done]
    if not ks: return
    code, out, err = godot(os.environ.get("PROJET", H.parents[3] / "prototype"), H.parent / "faciles_horde/marges.gd", {"HARD": "0", "MISSIONS": m, "SEED_FROM": "1", "SEED_TO": "1", "K": ",".join(ks), "CONFIGS": "ref"}, 900)
    L = [l[2:] for l in out.splitlines() if l.startswith("G ")]; assert len(L) == len(ks), (m, out[-200:], err[-300:])
    with lock, OUT.open("a", encoding="utf-8", newline="\n") as f: f.write("\n".join(L) + "\n")
t = time.time()
with cf.ThreadPoolExecutor(int(w)) as pool:
    for f in [pool.submit(run, *q) for q in Q]: f.result()
print(name, len(Q), "missions", f"{time.time()-t:.0f} s")
