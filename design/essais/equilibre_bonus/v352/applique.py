"""Écrit dans `campaign_catalogue.gd` les réglages retenus pour la Horde après le renfort des talents (v0.352) : coefficients de PV et renforts de vague en Normal, coefficients en Héroïque. Relancer ne change rien."""
import pathlib, re, sys
from reglages import NORMAL, HERO
P = pathlib.Path(__file__).resolve().parents[4] / "prototype/scripts/campaign_catalogue.gd"
GAPS = {2: "0.6", 4: "1.5"}; WAVES = {2: (3, 5, 7), 4: (4, 6, 8)}
def write(path=P):
    s = path.read_bytes().decode("utf-8")
    for name, new in (("REBALANCE_PERCENT", {m: x[0] for m, x in NORMAL.items() if x[0]}), ("HEROIC_HP_COEFFICIENTS", HERO)):
        a = s.index(f"const {name} := ["); r = list(re.finditer(r"\[([0-9,]+)\]", s[a:a + 4000]))[1]
        v = r[1].split(","); assert len(v) == 200
        for m, x in new.items(): v[m - 1] = str(x)
        s = s[:a + r.start(1)] + ",".join(v) + s[a + r.end(1):]
    a = s.index("const WAVE_REINFORCEMENTS := ["); i = s.index("\n", s.index("\n", a) + 1) + 1; j = s.index("\n", i)
    line = s[i:j].rstrip("\r"); entries = {int(k): t for k, t in re.findall(r"(\d+):(\[\[.*?\]\])", line)}
    for m, x in NORMAL.items(): # renforts : {type: nombre} ajouté ou remplacé, par type
        if not x[1]: continue
        kept = {g[1]: g[2] for g in eval(entries[m])} if m in entries else {}; kept.update(x[1])
        entries[m] = "[" + ",".join(f"[{w},{t},{n},{GAPS[t]}]" for t, n in sorted(kept.items()) for w in WAVES[t]) + "]"
    s = s[:i] + "\t{" + ",".join(f"{m}:{entries[m]}" for m in sorted(entries)) + "}" + s[i + len(line):]
    path.write_bytes(s.encode("utf-8"))
if __name__ == "__main__": write(pathlib.Path(sys.argv[1]) if len(sys.argv) > 1 else P)
