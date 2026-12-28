"""Premier essai de PV : coefficient de la mission relevé selon l'excès au-dessus de 70 % (+3 %, +5 % ou +8 %). `python premier.py` écrit la liste « mission@cNNN » pour `marges.py`."""
import pathlib, re
from tableau import H, read, now, estimate
s = (H.parents[3] / "prototype/scripts/campaign_catalogue.gd").read_text(encoding="utf-8")
def table(name): a = s.index(f"const {name} := ["); return [int(x) for x in re.findall(r"\[([0-9,]+)\]", s[a:a + 4000])[1].split(",")]
COEF, HERO = table("REBALANCE_PERCENT"), table("HEROIC_HP_COEFFICIENTS") # Horde, mission 1 en tête
if __name__ == "__main__":
    d = read("apres"); out = []
    for m in range(64, 201):
        b = estimate(m, now(d, m))[0]
        if b > 70.5: out.append(f"{m}@c{round(COEF[m-1] * (1.08 if b > 82 else 1.05 if b > 75 else 1.03))}")
    print(",".join(out))
