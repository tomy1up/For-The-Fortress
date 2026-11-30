"""Cause et réglage du Pyromancien humain (type 15 ; O-031). Mesure seule, sur des copies du jeu v0.275 où seules les valeurs du Pyromancien changent.

Constat de départ : la v0.198 a réglé l'unité (17 de dégâts, brûlure 22) alors que le modèle n'appliquait pas sa brûlure ; la v0.221 l'applique (deux échéances de 22 par tir, par palier).
Même protocole que `mesure_boutique.py` : Normal, première carte, missions 65, 75, …, 195 (unité débloquée à 60), 30 graines, 30 compositions, écart avec la marge sans boutique.

Variantes (impact, brûlure par échéance ; les spécialisations suivent les mêmes proportions) : 17/0 (diagnostic : état d'avant la v0.221), 17/4, 17/8, 9/8, 9/12.
Règles de lecture, fixées AVANT les résultats :
- la cause est confirmée si 17/0 ramène l'écart dans la zone « au niveau » (intervalle à 95 % pas entièrement au-dessus de +15) ; 
- le réglage proposé au porteur est, parmi les variantes qui gardent une brûlure, celle dont l'écart moyen est le plus proche de 0 ; si aucune n'est « au niveau », aucune n'est proposée ;
- une variante proposée n'est pas une valeur validée : elle serait contrôlée sur les graines 31 à 60 avant publication.

Usage : python mesure_pyromancien.py <dossier prototype figé> [workers]. Reprise possible : `mesure_pyromancien.json`, clé « impact,brûlure,mission,graine » : [meilleure marge, compositions gagnantes, meilleure marge avec un seul exemplaire]."""
import concurrent.futures as cf, json, os, pathlib, re, shutil, subprocess, sys
HERE = pathlib.Path(__file__).parent; SRC = pathlib.Path(sys.argv[1]); WORKERS = int(sys.argv[2]) if len(sys.argv) > 2 else 12
GODOT = "C:/Projet/.tools/Godot-4.7.2/Godot_v4.7.2-stable_win64_console.exe"; FLAGS = 0x08000000 | 0x00004000
OUT = HERE / "mesure_pyromancien.json"; DATA = json.loads(OUT.read_text(encoding="utf-8")) if OUT.exists() else {}
MISSIONS = tuple(range(65, 200, 10)); VARIANTS = ((17, 0), (17, 4), (17, 8), (9, 8), (9, 12))


def make(impact, burn):
    dest = SRC.parent / ("pyro_%d_%d" % (impact, burn))
    if dest.exists(): shutil.rmtree(dest)
    shutil.copytree(SRC, dest); p = dest / "scripts/valley_model.gd"; s = p.read_bytes().decode("utf-8")
    old = '"name":"Pyromancien humain","price":85,"damage":17.0,"interval":2.0,"range":4.0,"curse_damage":22.0'; assert s.count(old) == 1
    p.write_bytes(s.replace(old, old.replace("17.0", "%.1f" % impact).replace("22.0", "%.1f" % burn)).encode("utf-8"))
    p = dest / "scripts/shop_catalogue.gd"; lines = p.read_bytes().decode("utf-8").split("\n"); n = 0
    for i, line in enumerate(lines):
        if not line.startswith("\t15:["): continue
        n += 1; line = re.sub(r'"damage":([0-9.]+)', lambda m: '"damage":%.3f' % (float(m[1]) * impact / 17), line)
        line, k = re.subn(r'"curse_damage":([0-9.]+)', lambda m: '"curse_damage":%.3f' % (float(m[1]) * burn / 22), line); assert k == 2
        lines[i] = line
    assert n == 1; p.write_bytes("\n".join(lines).encode("utf-8")); return dest


def run(task):  # un processus par variante et par graine : toutes ses missions à la suite (le démarrage du moteur coûte plus que les parties)
    impact, burn, seed = task; missions = [m for m in MISSIONS if "%d,%d,%d,%d" % (impact, burn, m, seed) not in DATA]
    env = {k: v for k, v in os.environ.items() if k not in ("HEROIC", "HEROIC_COEF", "HPMUL", "REFONLY", "REINFORCE", "V252", "V270", "V274", "AUX", "AUXTYPES", "SAME_HP", "OLDREF", "SIX")}
    env.update({"MISSIONS": ",".join(map(str, missions)), "FACTIONS": "0", "SEED": str(seed), "POLICY": "first", "AUX": "1", "AUXTYPES": "15"})
    for attempt in range(4):
        r = subprocess.run([GODOT, "--headless", "--path", str(SRC.parent / ("pyro_%d_%d" % (impact, burn))), "--script", "res://tools/faction_study.gd"], env=env, capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=7200, creationflags=FLAGS)
        found = {m: [0, 0.0, 0, 0.0] for m in missions}
        for line in r.stdout.splitlines():
            q = line.split()
            if not q or q[0] != "STUDYAUX": continue
            assert q[4] == "15"; row = found[int(q[1])]; row[0] += 1
            if q[6] == "victory" and float(q[8]) > 0:
                margin = float(q[7]) / float(q[8]); row[2] += 1; row[1] = max(row[1], margin)
                if q[5].count("3") == 1: row[3] = max(row[3], margin)
        if all(v[0] == 30 for v in found.values()): return task, {m: [round(v[1], 4), v[2], round(v[3], 4)] for m, v in found.items()}
        print("relance", task, {m: v[0] for m, v in found.items()}, flush=True)
    raise RuntimeError(task)


def save(): tmp = OUT.with_suffix(".tmp"); tmp.write_text(json.dumps(DATA), encoding="utf-8"); os.replace(tmp, OUT)


def main():
    for v in VARIANTS: make(*v)
    todo = [(i, b, s) for s in range(1, 31) for i, b in VARIANTS if any("%d,%d,%d,%d" % (i, b, m, s) not in DATA for m in MISSIONS)]
    print(len(todo), "lots", flush=True)
    with cf.ThreadPoolExecutor(WORKERS) as pool:
        for n, f in enumerate(cf.as_completed([pool.submit(run, t) for t in todo]), 1):
            (i, b, s), found = f.result()
            for m, v in found.items(): DATA["%d,%d,%d,%d" % (i, b, m, s)] = v
            save(); print(f"{n}/{len(todo)}", flush=True)
    print("fini", flush=True)


if __name__ == "__main__": main()
