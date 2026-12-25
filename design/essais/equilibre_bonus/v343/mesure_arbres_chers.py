"""Lance `mesure_arbres_chers.gd` (10 missions x 2 factions x 30 tirages) et compare à `premiere.json`. SPEC_B=1 : seconde spécialisation de l'unité chère.
Usage : python mesure_arbres_chers.py [processus]"""
import concurrent.futures as cf, json, os, pathlib, statistics as st, subprocess, sys
H = pathlib.Path(__file__).resolve().parent; W = int(sys.argv[1]) if len(sys.argv) > 1 else 6
G = "C:/Projet/.tools/Godot-4.7.2/Godot_v4.7.2-stable_win64_console.exe"; B = os.environ.get("SPEC_B") == "1"; OUT = H / ("arbres_chers_specB.json" if B else "arbres_chers.json")
def run(t):
    m, f, lo = t; env = {**os.environ, "MISSION": str(m), "FACTION": str(f), "SEED_FROM": str(lo), "SEED_TO": str(lo + 9)}
    for k in ("REINFORCE", "HPMUL", "SAME_HP"): env.pop(k, None)
    r = subprocess.run([G, "--headless", "--path", str(H.parents[3] / "prototype"), "--script", str(H / "mesure_arbres_chers.gd")], env=env, capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=900, creationflags=0x08004000)
    L = [l.split() for l in r.stdout.splitlines() if l.startswith("O ")]
    if len(L) != 150: raise RuntimeError((t, len(L), r.stderr[-300:]))
    return {f"{p[1]},{p[2]},{p[3]},{p[5]}": (round(100 * int(p[7]) / int(p[8]), 1) if p[6] == "victory" else 0) for p in L if p[6] != "refus"}
if OUT.exists(): d = json.loads(OUT.read_text())
else:
    d = {}
    with cf.ThreadPoolExecutor(W) as pool:
        for x in pool.map(run, [(m, f, lo) for m in range(61, 71) for f in (0, 1) for lo in (1, 11, 21)]): d.update(x)
    OUT.write_text(json.dumps(d, separators=(",", ":")))
p = json.loads((H / "premiere.json").read_text()); S = range(1, 31); M = range(61, 71)
for f, name in ((0, "mage"), (1, "chaman")):
    T = 2 if f == 0 else 1; orders = sorted({k.split(",")[3] for k in d if k.split(",")[1] == str(f)})
    print("==", name, "parties 022 identiques à l'étude principale (témoin en spécialisation A) :", sum(d[f"{m},{f},{s},022"] == p[f"{m},{f},{s}"]["p"][f"{T}-022"] for m in M for s in S), "/ 300")
    for o in orders: print("  ordre", o, "marge %.1f, victoires %.0f %%" % (st.mean(d[f"{m},{f},{s},{o}"] for m in M for s in S), 100 * st.mean(d[f"{m},{f},{s},{o}"] > 0 for m in M for s in S)))
    print("  meilleure armée par tirage, par mission :", {m: round(st.mean(max(d[f"{m},{f},{s},{o}"] for o in orders) for s in S), 1) for m in M}, "moyenne %.1f" % st.mean(max(d[f"{m},{f},{s},{o}"] for o in orders) for m in M for s in S))
    for t in range(3): print("  arbre", t, "(étude principale) moyenne %.1f" % st.mean(max(v for c, v in p[f"{m},{f},{s}"]["p"].items() if c[0] == str(t)) for m in M for s in S))
