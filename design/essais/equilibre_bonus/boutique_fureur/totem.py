"""Totem de guerre : le facteur porte sur sa marque (+55 % de dégâts des autres défenseurs), pas sur ses dégâts ; à partir de 10000, bonus et durée séparés (1000500 : +55 % pendant 2 s). Copie `boutique_totem`. `COPIE=boutique_totem python totem.py <facteurs>`"""
import sys
from calibrer_autres import *
if __name__ == "__main__":
    F = [int(k) for k in sys.argv[1].split(",")]; d = play("totem", [(m, s, c, k) for m, s in pairs("T") for c in ARMIES7["T"] for k in F]); b = best(read("calibrage"), pairs("T"), BASE, 1000)
    for k in sorted({q[3] for q in d}):
        a = best(d, pairs("T"), ARMIES7["T"], k); print(f"marque +{55 * (k if k < 10000 else k // 1000) / 1000:.0f} % pendant {4 if k < 10000 else 4 * (k % 1000) / 1000:.1f} s : {st.mean(a.values()):3.0f} %, écart {st.mean(a[q] - b[q] for q in a):+5.1f} | " + " ".join(f"{c} {st.mean(d[q[0], q[1], c, k] for q in a):.0f}" for c in ARMIES7["T"]))
