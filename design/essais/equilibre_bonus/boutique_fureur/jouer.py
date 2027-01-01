"""Joue des parties simulées avec `boutique.gd` sur la copie d'essai de `copie.py`, en processus sans fenêtre et en priorité minimale ; reprise possible. Les autres scripts importent `play`, `read` et `seeds`.
Lignes des fichiers `.txt` : « mission tirage configuration facteur marge » (facteur des dégâts de l'unité en millièmes ; -1 : ordre d'achat refusé faute d'or)."""
import collections, concurrent.futures as cf, os, pathlib, sys, threading, time
H = pathlib.Path(__file__).resolve().parent; sys.path.insert(0, str(H.parent)); COPY = H.parents[3] / "dist" / os.environ.get("COPIE", "boutique_sim")
WORKERS = int(os.environ.get("WORKERS", "14")); PRICE = {"0": 50, "1": 75, "2": 100, "t": 65, "p": 55, "c": 90, "d": 80, "w": 70, "j": 105, "l": 85, "M": 100, "s": 75, "T": 60, "A": 80, "P": 70, "B": 105, "V": 60, "g": 75, "k": 100, "b": 105, "m": 90}
UNLOCK = {"t": 1, "p": 51, "c": 71, "d": 81, "w": 11, "j": 21, "l": 31, "M": 91, "s": 101, "T": 121, "A": 131, "P": 141, "B": 161, "V": 181} # première mission jouable avec l'unité
NAMES = {"t": "Traqueur troll", "p": "Lance-épieu orc", "c": "Hache en chaîne", "d": "Lanceur double troll", "w": "Veilleur des cendres", "j": "Lanceur de javeline", "l": "Lance-éclats gobelin", "M": "Lanceur de masse orc", "s": "Sarbacane gobeline", "T": "Totem de guerre", "A": "Ancien des tribus", "P": "Pillard gobelin", "B": "Baliste de guerre", "V": "Chef de guerre vétéran"}
BASE = ["0:002", "0:001", "0:000", "2:011", "2:112", "2:111", "1:202", "1:200", "1:022"] # les neuf armées sans boutique de la v0.353
def seeds(m, n, first=1): # n tirages par mission, décalés d'une mission à l'autre : les trente servent autant
    return [first + (m * n + i) % 30 for i in range(n)]
def read(name):
    d = {}; p = H / f"{name}.txt"
    for l in p.read_text().splitlines() if p.exists() else []: m, s, c, k, v = l.split(); d[int(m), int(s), c, int(k)] = float(v)
    return d
def play(name, tasks, hard=0, six=0, size=36):
    from lancer import godot
    done = read(name); G = collections.defaultdict(list); J = collections.defaultdict(list); lock = threading.Lock(); OUT = H / f"{name}.txt"
    for m, s, c, k in dict.fromkeys(tasks):
        if (m, s, c, k) not in done: G[m, s, k].append(c)
    for q, cs in G.items(): J[tuple(cs)].append(q)
    B = []
    for cs, q in J.items():
        n = max(1, size // len(cs)); B += [(cs, q[i:i + n]) for i in range(0, len(q), n)]
    def run(b):
        cs, q = b; env = {"HARD": str(hard), "SIX": str(six), "CONFIGS": ";".join(cs), "JOBS": ",".join("%d:%d:%d" % x for x in q)}
        for _ in range(3):
            code, out, err = godot(COPY, H / "boutique.gd", env); L = [l[2:] for l in out.splitlines() if l.startswith("G ")]
            if len(L) == len(cs) * len(q): break
            print("relance", q[0], len(L), code, out[-200:], err[-300:], flush=True)
        else: raise RuntimeError(b)
        with lock, OUT.open("a", encoding="utf-8", newline="\n") as f: f.write("\n".join(L) + "\n")
    t0 = time.time(); print(name, sum(map(len, G.values())), "parties,", len(B), "lots", flush=True)
    with cf.ThreadPoolExecutor(WORKERS) as pool:
        for n, f in enumerate(cf.as_completed([pool.submit(run, b) for b in B]), 1):
            f.result()
            if n % 50 == 0 or n == len(B): print(f"{n}/{len(B)} {time.time() - t0:.0f} s", flush=True)
    return read(name)
