"""v0.271 : contrôle et recalage de l'Héroïque de la Horde (joueur avisé, POLICY=refwise ; meilleure des 30 compositions, tirages 4 à 9), après les versions Horde des bonus.
Mode mesure : marge de chaque mission au coefficient du catalogue. Mode recherche : pour les missions hors de la fenêtre 40 à 70 %, coefficient héroïque (HEROIC_COEF) qui y ramène
(plus petite variation ; à défaut le plus proche de la fenêtre), plancher 105.
Usage : python heroique_horde.py mesure <sortie.json> [workers]
        python heroique_horde.py recherche <mesure.json> <sortie.json> [workers]"""
import json, os, pathlib, re, subprocess, sys, statistics as st, concurrent.futures as cf

ROOT = pathlib.Path(__file__).resolve().parents[4]
GODOT = "C:/Projet/.tools/Godot-4.7.2/Godot_v4.7.2-stable_win64_console.exe"
FLAGS = 0x08000000 | 0x00004000  # CREATE_NO_WINDOW | BELOW_NORMAL_PRIORITY_CLASS
SEEDS = (4, 5, 6, 7, 8, 9)
LOW, HIGH = 0.40, 0.70
MIN_COEF = 105


def coefficients():
    s = (ROOT / "prototype/scripts/campaign_catalogue.gd").read_text(encoding="utf-8")
    i = s.index("const HEROIC_HP_COEFFICIENTS := [")
    rows = re.findall(r"\[([0-9,]+)\]", s[i:s.index("\n]", i) + 3])
    return [int(x) for x in rows[1].split(",")]


def study(item):
    m, seed, coef = item
    env = {**os.environ, "MISSIONS": str(m), "FACTIONS": "1", "SEED": str(seed), "POLICY": "refwise", "REFONLY": "", "REINFORCE": "", "V252": "", "HEROIC": "1"}
    for k in ("HPMUL", "HEROIC_HP", "HEROIC_WAVES", "HEROIC_COEF", "V270", "SAME_HP", "AUX"): env.pop(k, None)
    if coef is not None: env["HEROIC_COEF"] = str(coef)
    for attempt in range(4):
        r = subprocess.run([GODOT, "--headless", "--path", str(ROOT / "prototype"), "--script", "res://tools/faction_study.gd"], env=env, capture_output=True, text=True,
                           encoding="utf-8", errors="replace", timeout=3600, creationflags=FLAGS)
        best, count = 0.0, 0
        for line in r.stdout.splitlines():
            p = line.split()
            if len(p) >= 8 and p[0] == "STUDY":
                count += 1
                if p[5] == "victory" and float(p[7]) > 0: best = max(best, float(p[6]) / float(p[7]))
        if count == 30: break
        print(f"relance {item} : {count} lignes (essai {attempt + 1}) sortie {r.returncode} {r.stdout[-150:]!r} {r.stderr[-150:]!r}", flush=True)
    if count != 30: raise RuntimeError(f"{item} : {count} lignes")
    return item, best


def margins(pairs, workers):
    """(mission, coefficient ou None) -> marge moyenne sur les six tirages."""
    items = [(m, s, c) for m, c in pairs for s in SEEDS]
    result, details = {}, {}
    with cf.ThreadPoolExecutor(workers) as pool:
        for n, ((m, s, c), best) in enumerate(pool.map(study, items), 1):
            result.setdefault((m, c), []).append(best)
            if n % 50 == 0: print(f"{n}/{len(items)}", flush=True)
    return {k: st.mean(v) for k, v in result.items()}, {f"{m},{c}": [round(x, 4) for x in v] for (m, c), v in result.items()}


def distance(v):
    return 0.0 if LOW <= v <= HIGH else (v - HIGH if v > HIGH else LOW - v)


def main():
    mode = sys.argv[1]
    if mode == "mesure":
        out = pathlib.Path(sys.argv[2]); workers = int(sys.argv[3]) if len(sys.argv) > 3 else 14
        mean, details = margins([(m, None) for m in range(1, 201)], workers)
        out.write_text(json.dumps({"marges": {str(m): round(v, 4) for (m, _), v in mean.items()}, "details": details}), encoding="utf-8")
        values = list(mean.values())
        print("marge moyenne %.1f %%, dans la cible %d, au-dessus %d, en dessous %d" % (100 * st.mean(values), sum(LOW <= v <= HIGH for v in values), sum(v > HIGH for v in values), sum(v < LOW for v in values)), flush=True)
    elif mode == "recherche":
        src = json.loads(pathlib.Path(sys.argv[2]).read_text(encoding="utf-8"))["marges"]; out = pathlib.Path(sys.argv[3]); workers = int(sys.argv[4]) if len(sys.argv) > 4 else 14
        table = coefficients()
        todo = [int(m) for m, v in src.items() if not LOW <= v <= HIGH]
        print("missions hors fenêtre :", len(todo), todo, flush=True)
        known = {(m, None): src[str(m)] for m in todo}
        start = {m: table[m - 1] for m in todo}
        # HEROIC_COEF remplace le coefficient du catalogue : la grille part du coefficient actuel ; marge > cible : PV plus hauts (coefficients croissants), sous la cible : PV plus bas.
        results = {(m, start[m]): src[str(m)] for m in todo}
        deltas = [1, 2, 3, 4, 5, 6, 8, 10, 12, 15, 18, 22]
        active = {m: (1 if src[str(m)] > HIGH else -1) for m in todo}
        chosen = {}
        for delta in deltas:
            batch = [(m, max(MIN_COEF, start[m] + sign * delta)) for m, sign in active.items() if m not in chosen]
            batch = [p for p in dict.fromkeys(batch) if p not in results]
            if batch:
                mean, _ = margins(batch, workers)
                results.update(mean)
            for m, sign in list(active.items()):
                if m in chosen: continue
                c = max(MIN_COEF, start[m] + sign * delta)
                v = results[(m, c)]
                if LOW <= v <= HIGH: chosen[m] = (c, v)
            print(f"cran {delta} : {len(chosen)}/{len(todo)} dans la fenêtre", flush=True)
            if len(chosen) == len(todo): break
        final = {}
        for m in todo:
            candidates = [(c, v) for (mm, c), v in results.items() if mm == m and c is not None]
            inside = [item for item in candidates if distance(item[1]) == 0.0]
            pick = min(inside, key=lambda item: abs(item[0] - start[m])) if inside else min(candidates, key=lambda item: (distance(item[1]), abs(item[0] - start[m])))
            final[m] = {"start": start[m], "coef": pick[0], "margin": round(pick[1], 4), "avant": round(src[str(m)], 4), "inside": bool(inside)}
        out.write_text(json.dumps({"final": final, "known": {f"{m},{c}": round(v, 4) for (m, c), v in results.items() if c is not None}}, indent=1), encoding="utf-8")
        print("terminé :", len(final), "missions ;", sum(1 for v in final.values() if v["inside"]), "dans la fenêtre", flush=True)


if __name__ == "__main__":
    main()
