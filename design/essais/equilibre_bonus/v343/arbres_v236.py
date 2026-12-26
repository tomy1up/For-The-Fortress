"""Marge moyenne de la meilleure composition de chaque arbre, par chapitre, dans l'étude complète de la v0.236 (200 missions, tirages 7, 8 et 9, première carte, unité chère achetée à la vague 2).
Indicatif : trois tirages, règles antérieures aux v0.254 et v0.271. Usage : python arbres_v236.py"""
import collections, pathlib, statistics as st
H = pathlib.Path(__file__).resolve().parents[1]; best = collections.defaultdict(float); N = (("Bastion", "Tir", "Arcanes"), ("Fureur", "Maléfices", "Démolition"))
for i in (7, 8, 9):
    for l in (H / f"parties_v236_{i}.txt").read_text(encoding="utf-8", errors="replace").splitlines():
        q = l.split()
        if len(q) >= 8 and q[0] == "STUDY":
            k = (i, int(q[2]), int(q[3]), int(q[1])); best[k] = max(best[k], 100 * float(q[6]) / float(q[7]) if q[5] == "victory" else 0)
for f in (0, 1):
    for t in range(3): print("%-10s" % N[f][t], " ".join("%2d:%2.0f" % (c + 1, st.mean(x for k, x in best.items() if k[1] == f and k[2] == t and (k[3] - 1) // 10 == c)) for c in range(20)))
