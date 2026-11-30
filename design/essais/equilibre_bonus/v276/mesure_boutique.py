"""Force de chaque unité de boutique, chapitre par chapitre (O-031 ; demande du porteur, 30 novembre 2026 : « Oui, mesure »). Mesure seule : aucune valeur n'en est tirée automatiquement.

Conditions : Normal, première carte de bonus proposée (référence de MAJ-79), talents réels de la mission, missions 5, 15, …, 195 (une par chapitre), 30 graines, les deux factions, règles v0.275.
Pour chaque unité déjà débloquée à la mission : les 10 compositions de trois unités qui en contiennent au moins une, dans les trois arbres de talents. Marge = PV de forteresse restants /
maximum de la meilleure composition (0 si aucune ne gagne). Référence : la même marge sans boutique (30 compositions), mesurée en v0.271 et v0.272 sur les mêmes graines.

Règles de lecture, fixées AVANT les résultats :
- écart d'une unité = moyenne, sur ses missions débloquées, de (marge avec l'unité - marge sans boutique), par graine ; intervalle à 95 % par rééchantillonnage des 30 graines ;
- « trop forte » : tout l'intervalle de l'écart au-dessus de +15 points ; « trop faible » : tout l'intervalle au-dessous de -15 points ; « au niveau » : entre les deux ;
- une unité n'est jugée que si au moins cinq de ses missions sont mesurées ; les autres (débloquées tard) sont données à titre indicatif ;
- le contrôle à six défenseurs (`SIX=1`, missions 55, 115, 175, 195) ne sert qu'à dire si le classement tient ; il ne change pas les seuils.

Usage : python mesure_boutique.py <dossier prototype figé> [workers] [six]. Reprise possible : `mesure_boutique.json` ou `mesure_boutique_six.json`,
clé « faction,mission,graine,type » : [meilleure marge, compositions gagnantes, meilleure marge avec un seul exemplaire] ; type -1 : sans boutique (mode six seulement)."""
import concurrent.futures as cf, json, os, pathlib, subprocess, sys
HERE = pathlib.Path(__file__).parent; PROJECT = sys.argv[1]; WORKERS = int(sys.argv[2]) if len(sys.argv) > 2 else 12; SIX = len(sys.argv) > 3 and sys.argv[3] == "six"
GODOT = "C:/Projet/.tools/Godot-4.7.2/Godot_v4.7.2-stable_win64_console.exe"; FLAGS = 0x08000000 | 0x00004000
OUT = HERE / ("mesure_boutique_six.json" if SIX else "mesure_boutique.json"); DATA = json.loads(OUT.read_text(encoding="utf-8")) if OUT.exists() else {}
MISSIONS = (55, 115, 175, 195) if SIX else tuple(range(5, 200, 10))


def run(task):
    faction, mission, seed, base = task
    env = {k: v for k, v in os.environ.items() if k not in ("HEROIC", "HEROIC_COEF", "HPMUL", "REFONLY", "REINFORCE", "V252", "V270", "V274", "AUX", "AUXTYPES", "SAME_HP", "OLDREF", "SIX")}
    env.update({"MISSIONS": str(mission), "FACTIONS": str(faction), "SEED": str(seed), "POLICY": "first"})
    if not base: env["AUX"] = "1"
    if SIX: env["SIX"] = "1"
    for attempt in range(4):
        r = subprocess.run([GODOT, "--headless", "--path", PROJECT, "--script", "res://tools/faction_study.gd"], env=env, capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=7200, creationflags=FLAGS)
        found = {}
        for line in r.stdout.splitlines():
            p = line.split()
            if not p or p[0] != ("STUDY" if base else "STUDYAUX"): continue
            type_, comp, res, hp, mx = (-1, "", p[5], p[6], p[7]) if base else (int(p[4]), p[5], p[6], p[7], p[8])
            row = found.setdefault(type_, [0, 0.0, 0, 0.0]); row[0] += 1
            if res == "victory" and float(mx) > 0:
                margin = float(hp) / float(mx); row[2] += 1; row[1] = max(row[1], margin)
                if comp.count("3") == 1: row[3] = max(row[3], margin)
        if found and all(v[0] == 30 for v in found.values()): return task, {t: [round(v[1], 4), v[2], round(v[3], 4)] for t, v in found.items()}
        print("relance", task, {t: v[0] for t, v in found.items()}, flush=True)
    raise RuntimeError(task)


def save():  # écriture à côté puis remplacement : une coupure du PC ne peut pas abîmer les résultats
    tmp = OUT.with_suffix(".tmp"); tmp.write_text(json.dumps(DATA), encoding="utf-8"); os.replace(tmp, OUT)


def main():
    tasks = [(f, m, s, b) for s in range(1, 31) for m in MISSIONS for f in (0, 1) for b in ((True, False) if SIX else (False,))]
    done = {tuple(map(int, k.split(",")[:3])) + (k.split(",")[3] == "-1",) for k in DATA}
    todo = [t for t in tasks if t not in done]
    print(len(todo), "études", flush=True)
    with cf.ThreadPoolExecutor(WORKERS) as pool:
        for n, f in enumerate(cf.as_completed([pool.submit(run, t) for t in todo]), 1):
            (fa, m, s, b), found = f.result()
            for t, v in found.items(): DATA["%d,%d,%d,%d" % (fa, m, s, t)] = v
            if n % 5 == 0: save(); print(f"{n}/{len(todo)}", flush=True)
    save(); print("fini", flush=True)


if __name__ == "__main__": main()
