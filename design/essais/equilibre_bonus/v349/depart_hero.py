"""Coefficients de départ en Héroïque : mêmes PV absolus qu'avant quand le coefficient Normal change (plancher 105). `python depart_hero.py` écrit la liste « mission@cNNNhNNN » pour `marges.py`."""
import re, pathlib, sys
from premier import table
from reglages import NORMAL
H0 = pathlib.Path(__file__).resolve().parents[4] / "dist/cat_v349.gd" # catalogue de la v0.349
def old(name): s = H0.read_text(encoding="utf-8"); a = s.index(f"const {name} := ["); return [int(x) for x in re.findall(r"\[([0-9,]+)\]", s[a:a + 4000])[1].split(",")]
def start(): # mission -> (coefficient Normal en vigueur, coefficient héroïque de départ, ancien coefficient héroïque)
    N0, HE, N = old("REBALANCE_PERCENT"), old("HEROIC_HP_COEFFICIENTS"), table("REBALANCE_PERCENT")
    return {m: (N[m-1], max(105, round(HE[m-1] * N0[m-1] / N[m-1])), HE[m-1]) for m in range(1, 201)}
if __name__ == "__main__": print(",".join(f"{m}@c{n}h{h}" for m, (n, h, o) in start().items() if m >= 64), end="")
