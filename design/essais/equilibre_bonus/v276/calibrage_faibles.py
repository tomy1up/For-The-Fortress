"""Rééquilibrage de la boutique, option 2 (décision du porteur, 30 novembre 2026 : « Option 2 », O-031). Fiche de départ : `design/Mesure_boutique_v0275.md`.

Décidé : Pyromancien humain à 9 d'impact et 8 de brûlure (non calibré ici) ; les onze unités jugées trop faibles sont relevées par leurs dégâts propres seulement (impact, éclats, brûlure, et leurs spécialisations
dans les mêmes proportions) ; l'Alchimiste et le Vétéran royal sont d'abord mesurés sur plus de missions. Ni règle, ni aura, ni marque, ni butin, ni portée, ni cadence, ni prix ne changent.

Règles fixées AVANT les mesures :
1. `verif` : Alchimiste sur les missions 171, 174, …, 198, Vétéran royal sur 181, 183, …, 199 (dix missions chacun), graines 1 à 30, même protocole que `mesure_boutique.py` (Normal, première carte, trois défenseurs,
   10 compositions, trois arbres, écart avec la marge sans boutique des mêmes missions et graines). Ils ne sont relevés que si tout l'intervalle à 95 % est au-dessous de -15.
2. `calib` : pour chaque unité, un multiplicateur k de ses dégâts propres, mesuré sur six missions régulièrement espacées parmi ses missions mesurées, graines 1 à 30.
   Cible : écart moyen entre -10 et 0, en visant -5. Premier essai : k = 1 + (écart manquant pour atteindre -5) / 80. Essais suivants : interpolation (ou extrapolation) de l'écart en fonction de log k entre les deux essais
   les plus proches de -5, k = 1 compris. On s'arrête au premier essai dans la cible, au plus après cinq essais ; sinon on garde l'essai le plus proche de -5. k est borné à 4.
3. Valeurs livrées : dégâts arrondis au dixième au-dessous de 10, au demi-point à partir de 10 ; spécialisations recalculées par les recettes de `tune_shop.py`.
4. `temoin` : marges sans boutique sur les graines neuves 31 à 60 (trois défenseurs, missions 5, 15, …, 195 ; six défenseurs, missions 55, 115, 175, 195).
5. `controle` : sur le vrai code de la v0.276, graines 31 à 60, toutes les missions mesurées de chaque unité changée, trois défenseurs puis six (missions 55, 115, 175, 195 ouvertes). Aucun nouveau réglage après le contrôle,
   sauf si une unité sort de « au niveau » (tout l'intervalle au-delà de ±15) : elle est alors signalée au porteur, pas corrigée en silence.

Usage : python calibrage_faibles.py <dossier prototype figé> <workers> <étape>. Pour `calib`, le dossier figé doit lire AUXMULT (copie de travail, voir `copie_calibrage`). Reprise possible : `calibrage_faibles.json`,
clé « lot,faction,type,k,défenseurs,mission,graine » : [meilleure marge, compositions gagnantes, meilleure marge avec un seul exemplaire] ; type -1 : sans boutique."""
import concurrent.futures as cf, json, math, os, pathlib, random, shutil, statistics as st, subprocess, sys
sys.stdout.reconfigure(encoding="utf-8")
HERE = pathlib.Path(__file__).parent; PROJECT = pathlib.Path(sys.argv[1]); WORKERS = int(sys.argv[2]); STAGE = sys.argv[3]
GODOT = "C:/Projet/.tools/Godot-4.7.2/Godot_v4.7.2-stable_win64_console.exe"; FLAGS = 0x08000000 | 0x00004000
OUT = HERE / "calibrage_faibles.json"; DATA = json.loads(OUT.read_text(encoding="utf-8")) if OUT.exists() else {}
MAIN = json.loads((HERE / "mesure_boutique.json").read_text(encoding="utf-8")); BASE = json.loads((HERE.parent / "v271/mesure_graines.json").read_text(encoding="utf-8"))
SEEDS = range(1, 31); FRESH = range(31, 61); SIX = (55, 115, 175, 195)
UNLOCK = {10: 10, 13: 40, 22: 70, 30: 110, 31: 120, 32: 130, 36: 140, 16: 10, 21: 60, 35: 130, 41: 140, 39: 170, 40: 180, 15: 60}
FACTION = {t: 1 if t in (16, 21, 35, 41) else 0 for t in UNLOCK}
WEAK = (10, 13, 22, 30, 31, 32, 36, 16, 21, 35, 41)
VERIF = {39: tuple(range(171, 200, 3)), 40: tuple(range(181, 200, 2))}
CLEAN = ("HEROIC", "HEROIC_COEF", "HPMUL", "REFONLY", "REINFORCE", "V252", "V270", "V274", "V275", "AUX", "AUXTYPES", "AUXMULT", "SAME_HP", "OLDREF", "SIX")


def key(lot, f, t, k, six, m, s): return "%s,%d,%d,%.4f,%d,%d,%d" % (lot, f, t, k, 6 if six else 3, m, s)
def save(): tmp = OUT.with_suffix(".tmp"); tmp.write_text(json.dumps(DATA), encoding="utf-8"); os.replace(tmp, OUT)


def play(task):
    lot, f, t, k, six, missions, s = task
    todo = [m for m in missions if key(lot, f, t, k, six, m, s) not in DATA]
    if not todo: return task, {}
    env = {a: b for a, b in os.environ.items() if a not in CLEAN}
    env.update({"MISSIONS": ",".join(map(str, todo)), "FACTIONS": str(f), "SEED": str(s), "POLICY": "first"})
    if t >= 0: env.update({"AUX": "1", "AUXTYPES": str(t)})
    if k != 1.0: env["AUXMULT"] = "%d:%.4f" % (t, k)
    if six: env["SIX"] = "1"
    for attempt in range(4):
        r = subprocess.run([GODOT, "--headless", "--path", str(PROJECT), "--script", "res://tools/faction_study.gd"], env=env, capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=7200, creationflags=FLAGS)
        found = {m: [0, 0.0, 0, 0.0] for m in todo}
        for line in r.stdout.splitlines():
            q = line.split()
            if not q or q[0] != ("STUDY" if t < 0 else "STUDYAUX"): continue
            comp, res, hp, mx = ("", q[5], q[6], q[7]) if t < 0 else (q[5], q[6], q[7], q[8])
            assert t < 0 or int(q[4]) == t
            row = found[int(q[1])]; row[0] += 1
            if res == "victory" and float(mx) > 0:
                margin = float(hp) / float(mx); row[2] += 1; row[1] = max(row[1], margin)
                if comp.count("3") == 1: row[3] = max(row[3], margin)
        if all(v[0] == 30 for v in found.values()): return task, {m: [round(v[1], 4), v[2], round(v[3], 4)] for m, v in found.items()}
        print("relance", task, {m: v[0] for m, v in found.items()}, flush=True)
    raise RuntimeError(task)


def batch(tasks):
    tasks = [t for t in tasks if any(key(*t[:5], m, t[6]) not in DATA for m in t[5])]
    with cf.ThreadPoolExecutor(WORKERS) as pool:
        for n, f in enumerate(cf.as_completed([pool.submit(play, t) for t in tasks]), 1):
            t, found = f.result()
            for m, v in found.items(): DATA[key(*t[:5], m, t[6])] = v
            save()
            if n % 10 == 0 or n == len(tasks): print("  %d/%d" % (n, len(tasks)), flush=True)


def ci(v, r=random.Random(279)): b = sorted(st.mean(r.choices(v, k=len(v))) for _ in range(5000)); return st.mean(v), b[125], b[4875]
def base(f, m, s):
    if m % 10 == 5: return BASE["%s,%d,normal,premiere,%d,%d" % ("ancien" if f == 0 else "nouveau", f, m, s)][0]
    return DATA[key("verif", f, -1, 1.0, False, m, s)][0]


def measured(t): return list(VERIF[t]) if t in VERIF else [m for m in range(5, 200, 10) if m - 1 >= UNLOCK[t]]
def chosen(t): M = measured(t); n = min(6, len(M)); return tuple(M[round(i * (len(M) - 1) / (n - 1))] for i in range(n))
def gap(t, k, missions):
    f = FACTION[t]
    cell = lambda m, s: DATA[key("verif", f, t, 1.0, False, m, s)][0] if k == 1.0 and t in VERIF else MAIN["%d,%d,%d,%d" % (f, m, s, t)][0] if k == 1.0 else DATA[key("calib", f, t, k, False, m, s)][0]
    return [100 * st.mean(cell(m, s) - base(f, m, s) for m in missions) for s in SEEDS]


def verif():
    batch([("verif", 0, t, 1.0, False, M, s) for s in SEEDS for t, M in VERIF.items()] + [("verif", 0, -1, 1.0, False, tuple(sorted(m for m in set(VERIF[39]) | set(VERIF[40]) if m % 10 != 5)), s) for s in SEEDS])
    for t, M in VERIF.items(): mean, lo, hi = ci(gap(t, 1.0, M)); print("verif type %d : écart %+.1f [%+.1f ; %+.1f] -> %s" % (t, mean, lo, hi, "trop faible, à relever" if hi < -15 else "non confirmé"), flush=True)


def calib():
    units = list(WEAK) + [t for t, M in VERIF.items() if ci(gap(t, 1.0, M))[2] < -15]
    tried = {t: {1.0: st.mean(gap(t, 1.0, chosen(t)))} for t in units}; state = {}
    for t in units: state[t] = round(min(4.0, max(1.02, 1 + (-5 - tried[t][1.0]) / 80)), 4); print("type %d : missions %s, écart de départ %+.1f" % (t, chosen(t), tried[t][1.0]), flush=True)
    for turn in range(5):
        if not state: break
        print("tour %d : %s" % (turn + 1, state), flush=True)
        batch([("calib", FACTION[t], t, k, False, chosen(t), s) for s in SEEDS for t, k in state.items()])
        for t, k in list(state.items()):
            mean, lo, hi = ci(gap(t, k, chosen(t))); tried[t][k] = mean; print("  type %d k %.4f : écart %+.1f [%+.1f ; %+.1f]" % (t, k, mean, lo, hi), flush=True)
            if -10 <= mean <= 0 or (k >= 4.0 and mean < -10): del state[t]; continue
            a, b = sorted(sorted(tried[t].items(), key=lambda kv: abs(kv[1] + 5))[:2])
            below = [kv for kv in tried[t].items() if kv[1] < -5]; above = [kv for kv in tried[t].items() if kv[1] >= -5]
            if below and above: a, b = max(below), min(above)  # encadrement de la cible quand il existe
            slope = (b[1] - a[1]) / (math.log(b[0]) - math.log(a[0])) if b[0] != a[0] else 0
            guess = math.exp(math.log(a[0]) + (-5 - a[1]) / slope) if slope > 1 else k * (1.3 if mean < -10 else 0.8)
            guess = round(min(4.0, max(1.0, min(guess, k * 1.8))), 4)
            if guess in tried[t]: del state[t]; continue
            state[t] = guess
    best = {}
    for t in units:
        done = {k: v for k, v in tried[t].items() if k != 1.0}; inside = [k for k, v in done.items() if -10 <= v <= 0]
        k = min(inside or done, key=lambda q: abs(done[q] + 5)); best[t] = k; print("RETENU type %d : k %.4f, écart %+.1f ; essais %s" % (t, k, done[k], {q: round(v, 1) for q, v in sorted(tried[t].items())}), flush=True)
    (HERE / "coefficients_faibles.json").write_text(json.dumps(best), encoding="utf-8")


def temoin():
    batch([("temoin", f, -1, 1.0, False, tuple(range(5, 200, 10)), s) for s in FRESH for f in (0, 1)])
    batch([("temoin", f, -1, 1.0, True, SIX, s) for s in FRESH for f in (0, 1)])
    batch([("temoin", 0, -1, 1.0, False, tuple(sorted(m for m in set(VERIF[39]) | set(VERIF[40]) if m % 10 != 5)), s) for s in FRESH])


def controle():
    units = [15] + [int(t) for t in json.loads((HERE / "coefficients_faibles.json").read_text(encoding="utf-8"))]
    batch([("controle", FACTION[t], t, 1.0, False, tuple(measured(t)), s) for s in FRESH for t in units])
    batch([("controle", FACTION[t], t, 1.0, True, tuple(m for m in SIX if m - 1 >= UNLOCK[t]), s) for s in FRESH for t in units])


def copie_calibrage():  # la copie de travail lit AUXMULT (« type:k ») à la fin de `stats_for` ; sans AUXMULT elle joue comme l'original
    dest = PROJECT.parent / "calib"
    if dest.exists(): shutil.rmtree(dest)
    shutil.copytree(PROJECT, dest); p = dest / "scripts/valley_model.gd"; s = p.read_bytes().decode("utf-8"); nl = "\r\n" if "\r\n" in s else "\n"
    i = s.index("static func stats_for("); j = s.index("\treturn stats", i)
    patch = "\tfor part in OS.get_environment(\"AUXMULT\").split(\",\",false):\n\t\tif int(part.get_slice(\":\",0)) == type:\n\t\t\tfor field in [\"damage\",\"secondary_damage\",\"curse_damage\"]: stats[field] = float(stats.get(field,0.0))*float(part.get_slice(\":\",1))\n".replace("\n", nl)
    p.write_bytes((s[:j] + patch + s[j:]).encode("utf-8")); print("copie", dest)


if __name__ == "__main__":
    {"verif": verif, "calib": calib, "temoin": temoin, "controle": controle, "copie": copie_calibrage}[STAGE](); print("fini", STAGE, flush=True)
