"""Essaie des réglages d'arbre sans toucher au jeu : copie `scripts/` et `tools/` dans `dist/essai_arbres_<nom>/`, où TREE_SCALE se lit dans la variable d'environnement SCALE.
Usage : python essai.py <nom> <missions> <premier tirage> <dernier tirage> <processus> <réglage…>. Réglage = "début,fin" de Voie des maléfices, ou "début,fin/arbre:début,fin" pour plusieurs arbres ;
"jeu" = valeurs du jeu. MODE=4 retire l'affixe, 8 les renforts, 16 joue avec 51 points, 32 joue les PV de base (100 %) ; TREES=012 choisit les arbres ; ARMIES=<configurations séparées par « ; »> remplace les armées de `armees.json` ; OUT=<dossier> des sorties. "début,fin,sommet" sépare les talents des lignes 5 et 6. Sorties : `essai_<nom>.txt`, lignes « réglage mission tirage configuration seuil »."""
import concurrent.futures as cf, json, os, pathlib, shutil, subprocess, sys, threading, time
H = pathlib.Path(__file__).resolve().parent; ROOT = H.parents[3]; COPY = ROOT / "dist" / f"essai_arbres_{sys.argv[1]}"  # une copie par essai
G = "C:/Projet/.tools/Godot-4.7.2/Godot_v4.7.2-stable_win64_console.exe"; FLAGS = 0x08000000 | 0x00000040  # sans fenêtre, priorité minimale
name, ms, a, b, w, *scales = sys.argv[1:]; MODE = os.environ.get("MODE", "0"); TREES = os.environ.get("TREES", "1")
if COPY.exists(): shutil.rmtree(COPY)
for d in ("scripts", "tools"): shutil.copytree(ROOT / "prototype" / d, COPY / d, ignore=shutil.ignore_patterns("*.uid", "*.import"))
(COPY / "tests").mkdir(); shutil.copy(ROOT / "prototype/tests/reference_army.gd", COPY / "tests"); shutil.copy(ROOT / "prototype/project.godot", COPY)
p = COPY / "scripts/meta_talents_expanded.gd"; t = p.read_text(encoding="utf-8"); old = "const TREE_SCALE: Array = "; assert t.count(old) == 1
i = t.index(old); j = t.index("\n", i); table = t[i + len(old):j]
t = t[:i] + "static var TREE_SCALE: Array = _essai()\nstatic func _essai() -> Array:\n\tvar v: Array = " + table + ".duplicate(true)\n\tfor part in OS.get_environment(\"SCALE\").split(\"/\",false):\n\t\tvar q: PackedStringArray = part.split(\":\")\n\t\tvar f: PackedStringArray = q[1].split(\",\")\n\t\tv[1][int(q[0])] = Array(f).map(func(x): return float(x))\n\treturn v" + t[j:]
old = "\treturn float(table[faction][tree][0 if local in EARLY_LOCALS else 1])"; assert t.count(old) == 1  # troisième facteur facultatif : talents du sommet, lignes 5 et 6
t = t.replace(old, "\tvar row: Array = table[faction][tree]\n\treturn float(row[2 if row.size() > 2 and local in [15,16,17,18] else 0 if local in EARLY_LOCALS else 1])")
p.write_text(t, encoding="utf-8", newline="\n")
s = (H / "seuils.gd").read_text(encoding="utf-8"); (COPY / "seuils.gd").write_text(s, encoding="utf-8", newline="\n")
def env_scale(x): return "" if x == "jeu" else "/".join(q if ":" in q else "1:" + q for q in x.split("/"))
arm = json.loads((H / "armees.json").read_text()); CONFIGS = [c[:-1] + MODE for c in (os.environ["ARMIES"].split(";") if "ARMIES" in os.environ else [c for k in TREES for c in arm[k]])]
OUT = pathlib.Path(os.environ.get("OUT", H)) / f"essai_{name}.txt"; done = {tuple(l.split()[:4]) for l in OUT.read_text().splitlines()} if OUT.exists() else set(); lock = threading.Lock()
def run(q):
    x, m, sd, cs = q; env = {**os.environ, "SCALE": env_scale(x), "FACTION": "1", "MISSIONS": str(m), "SEED_FROM": str(sd), "SEED_TO": str(sd), "CONFIGS": ";".join(cs)}; env.pop("CHECK", None)
    r = subprocess.run([G, "--headless", "--path", str(COPY), "--script", str(COPY / "seuils.gd")], env=env, capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=1800, creationflags=FLAGS)
    L = [l.split() for l in r.stdout.splitlines() if l.startswith("S ")]
    if len(L) != len(cs): raise RuntimeError((q, len(L), r.stdout[-300:], r.stderr[-500:]))
    with lock, OUT.open("a", encoding="utf-8", newline="\n") as f: f.write("".join(f"{x} {l[1]} {l[3]} {l[4]} {l[5]}\n" for l in L))
Q = [(x, m, sd, todo) for sd in range(int(a), int(b) + 1) for m in map(int, ms.split(",")) for x in scales if (todo := [c for c in CONFIGS if (x, str(m), str(sd), c) not in done])]
t0 = time.time(); print(len(Q), "lots", flush=True)
with cf.ThreadPoolExecutor(int(w)) as pool:
    for n, f in enumerate(cf.as_completed([pool.submit(run, q) for q in Q]), 1):
        f.result()
        if n % 50 == 0 or n == len(Q): print(f"{n}/{len(Q)} {time.time()-t0:.0f} s", flush=True)
