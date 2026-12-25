"""Pose les planches de la chute dans le jeu de cette copie, ou les retire. python geste_installer.py UNITE SORTIE complete|courte|retirer"""
import json
import shutil
import sys

import commun as c
import unite as u

ide, sortie, version = sys.argv[1:4]
but = c.JEU / ide
f = but / "animation.json"
J = json.loads(f.read_text(encoding="utf-8"))
J["animations"] = {k: v for k, v in J["animations"].items() if not k.startswith("death_")}
if version == "retirer":
    for x in but.glob("death_??.png*"):
        x.unlink()
else:
    d = c.dossier(ide, sortie, version)
    J["animations"].update(json.loads((d / "animations.json").read_text(encoding="utf-8")))
    for x in d.glob("death_??.png"):
        shutil.copy(x, but / x.name)  # date neuve : à date égale, Godot garde l'ancien import
f.write_text(json.dumps(J, ensure_ascii=False, indent=2) + "\n", encoding="utf-8", newline="\n")
u.godot("--import")
neufs = [x for x in but.glob("death_??.png.import") if "mipmaps/generate=false" in x.read_text(encoding="utf-8")]
for x in neufs:
    x.write_text(x.read_text(encoding="utf-8").replace("mipmaps/generate=false", "mipmaps/generate=true"), encoding="utf-8", newline="\n")
if neufs:
    u.godot("--import")
t = u.godot("--script", "res://tools/validate_animations.gd")
print(version, next((l for l in t.splitlines() if "problemes" in l), t[-500:]))
