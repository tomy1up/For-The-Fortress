"""Réglages joués sur 30 tirages complets : `python controle.py [fichiers…]`. Meilleure armée (chaman/Fureur/Démolition) ; « <<< » au-dessus de 70,5 %."""
import sys
from tableau import read, cell
f = lambda r: f"{r[0]:.0f} ({'/'.join('%.0f' % v for v in r[1])})"
if __name__ == "__main__":
    for (m, k), v in sorted(read(*(sys.argv[1:] or ["final", "final_r", "final_nu", "final_nu2", "final_c"])).items()):
        r = cell({s: x for s, x in v.items() if len(x) == 9})if any(len(x) == 9 for x in v.values()) else None
        if r and r[2] >= 30: print(f"{m} {k} {f(r)}" + ("  <<<" if r[0] > 70.5 else ""))
