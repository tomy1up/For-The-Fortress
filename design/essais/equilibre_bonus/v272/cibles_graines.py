"""v0.272 : état des cibles de difficulté sur 30 graines, deux factions, 20 missions de plus (8, 18, …, 198) que `v271/mesure_graines.json` (5, 15, …, 195). Conditions de calibrage : Normal en
première carte (MAJ-79) et Héroïque en joueur avisé (notes de la v0.270, livrées). Mesure seulement : aucun réglage n'est cherché.
Usage : python cibles_graines.py <sortie.json> [workers]"""
import pathlib, sys
s = (pathlib.Path(__file__).parents[1] / "v271/mesure_graines.py").read_text(encoding="utf-8")
sys.argv = [sys.argv[0], sys.argv[1], ".", sys.argv[2] if len(sys.argv) > 2 else "12", "30"]
i = s.index("CONDITIONS = ["); j = s.index("def run(item)")
s = s[:i] + 'CONDITIONS = [("nouveau", f, mode, p) for f in (0, 1) for mode, p in (("normal", "premiere"), ("heroique", "avise"))]\n\n\n' + s[j:]
s = s.replace("MISSIONS = range(5, 200, 10)", "MISSIONS = range(8, 200, 10)")
exec(compile(s, __file__, "exec"))
