"""Prépare une copie d'essai du jeu (règles seules, sans images) dans `dist/boutique_sim/`, où `Model.essai` multiplie les dégâts propres d'une unité. Le jeu n'est pas touché. `python copie.py [dossier de dist]`
Facteur à partir de 10000 : impact et rebond séparés, 850250 = impact à 85 %, rebond à 25 %."""
import pathlib, shutil, sys
ROOT = pathlib.Path(__file__).resolve().parents[4]; COPY = ROOT / "dist" / (sys.argv[1] if len(sys.argv) > 1 else "boutique_sim")
if __name__ == "__main__":
    if COPY.exists(): shutil.rmtree(COPY)
    for d in ("scripts", "tools"): shutil.copytree(ROOT / "prototype" / d, COPY / d, ignore=shutil.ignore_patterns("*.uid", "*.import"))
    (COPY / "tests").mkdir(); shutil.copy(ROOT / "prototype/tests/reference_army.gd", COPY / "tests"); shutil.copy(ROOT / "prototype/project.godot", COPY)
    p = COPY / "scripts/valley_model.gd"; t = p.read_text(encoding="utf-8"); head = "static func stats_for("; end = "\t\tif not old.is_empty(): stats.merge(old.branches[branch],true)\n\treturn stats\n"
    assert t.count(head) == 1 and t.count(end) == 1
    t = t.replace(head, "static var essai: Dictionary = {}\n" + head).replace(end, end.replace("\treturn stats\n", "\tvar part: float = essai.get(type,1.0)\n\tstats.damage *= part if part < 10.0 else floorf(part)/1000.0\n\tfor key in [\"secondary_damage\",\"curse_damage\"]: stats[key] *= part if part < 10.0 else fmod(part,1.0)\n\treturn stats\n"))
    p.write_text(t, encoding="utf-8", newline="\n"); print(COPY)
