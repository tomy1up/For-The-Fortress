"""Mesure des missions au champ de bataille propre avec `tools/unique_margins.gd`, en parallèle et en priorité basse ; les parties déjà jouées sont reprises du fichier.
`run(jobs, graines, fichier)` : jobs « mission:camp:arbre:unités:emplacements:réglage ». `cell(...)` : même mesure que design/essais/equilibre_bonus/v353/tableau.py (moyenne, sur les tirages, de la meilleure armée)."""
import collections, concurrent.futures as cf, pathlib, statistics as st, sys, time
ROOT = pathlib.Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT/"design/essais/equilibre_bonus"))
from lancer import godot
OUT = ROOT/"dist/missions_uniques/mesures"
def read(name):
    d = {}; p = OUT/(name+".txt")
    for line in p.read_text(encoding="utf8").splitlines() if p.exists() else []:
        m, f, t, u, s, k, seed, v, w = line.split(); d["%s:%s:%s:%s:%s:%s" % (m, f, t, u, s, k), int(seed)] = float(v)
    return d
def run(jobs, seeds, name, hard=False, fill=False, workers=10, size=12):
    lock = OUT/"en_cours"; OUT.mkdir(parents=True, exist_ok=True)
    while True:  # une seule mesure à la fois : deux à la fois chargent trop le PC
        try: lock.touch(exist_ok=False); break
        except FileExistsError:
            if time.time()-lock.stat().st_mtime > 900: lock.unlink(missing_ok=True)
            time.sleep(1)
    try: return _run(jobs, seeds, name, hard, fill, workers, size)
    finally: lock.unlink(missing_ok=True)
def _run(jobs, seeds, name, hard, fill, workers, size):
    known = read(name); todo = [(s, j) for j in dict.fromkeys(jobs) for s in seeds if (j, s) not in known]; t = time.time()
    groups = collections.defaultdict(list)
    for s, j in todo: groups[s].append(j)
    chunks = [(s, js[i:i+size]) for s, js in groups.items() for i in range(0, len(js), size)]
    def one(c):
        s, js = c
        for _ in range(3):  # sur un PC chargé, Godot échoue parfois au démarrage
            code, out, err = godot(ROOT/"prototype", "res://tools/unique_margins.gd", {"JOBS": ";".join(js), "SEED_FROM": str(s), "SEED_TO": str(s), "HARD": str(int(hard)), "FILL": str(int(fill))})
            lines = [l[2:] for l in out.splitlines() if l.startswith("U ")]
            if len(lines) == len(js): return lines
        raise RuntimeError("parties incomplètes : %s %s" % (js, err[-600:]))
    with cf.ThreadPoolExecutor(workers) as pool, open(OUT/(name+".txt"), "a", encoding="utf8") as f:
        for lines in pool.map(one, chunks): f.writelines(l+"\n" for l in lines); f.flush()
    print(f"{len(todo)} parties en {time.time()-t:.0f} s", file=sys.stderr)
    return read(name)
def cell(d, mission, faction, setting, slots=None):
    """(meilleure armée, [arbre 0, 1, 2], tirages, {armée: moyenne})"""
    by = collections.defaultdict(dict)
    for (job, seed), v in d.items():
        m, f, t, u, s, k = job.split(":")
        if (int(m), int(f), k) == (mission, faction, setting) and slots in (None, s): by[seed][t+u] = max(v, by[seed].get(t+u, 0))
    full = max((len(x) for x in by.values()), default=0); by = {s: x for s, x in by.items() if len(x) == full}
    if not by: return None
    armies = {a: st.mean(x[a] for x in by.values()) for a in next(iter(by.values()))}
    return st.mean(max(x.values()) for x in by.values()), [st.mean(max((v for a, v in x.items() if a[0] == t), default=0) for x in by.values()) for t in "012"], len(by), armies
