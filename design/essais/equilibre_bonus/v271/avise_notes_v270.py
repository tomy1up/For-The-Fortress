"""v0.271 : condition « nouveau, Horde, héroïque, avisé » de `mesure_graines.py`, remesurée avec les notes de référence de la v0.270 (celles qui sont livrées).
Usage : python avise_notes_v270.py <sortie.json> <instantané v0.270> [workers] [graines]"""
import pathlib
s = pathlib.Path(__file__).with_name("mesure_graines.py").read_text(encoding="utf-8")
i = s.index("CONDITIONS = ["); j = s.index("def run(item)")
exec(compile(s[:i] + 'CONDITIONS = [("nouveau", 1, "heroique", "avise")]\n\n\n' + s[j:], __file__, "exec"))
