"""Place de chaque pièce rigide dans les 48 poses, sans rendu. blender -b --factory-startup --python b_places.py -- UNITE VUE"""
import os
import sys

ICI = os.path.dirname(os.path.abspath(__file__))
sys.argv = sys.argv[:sys.argv.index("--") + 1] + sys.argv[sys.argv.index("--") + 1:][:2] + ["fixe", "fixe"]
corps = os.path.join(ICI, "b_corps.py")
with open(corps, encoding="utf-8") as f:
    s = f.read()
__file__ = corps
exec(compile(s[:s.index("\nimages = {1:")], corps, "exec"))  # le même squelette et la même mise en place que le rendu, sans rendre
R = {}
for f in range(1, N + 1):
    for p, x in place(f).items():
        if len(x) == 4:
            R.setdefault(p, []).append(x)
np.savez(trav / f"places_{vue}.npz", **{p: np.array(v) for p, v in R.items()}, **{p + "|0": PI[p]["xy"] for p in R})
print("PLACES", unite, vue, "ok")
