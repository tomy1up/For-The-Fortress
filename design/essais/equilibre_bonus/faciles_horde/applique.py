"""Écrit les réglages retenus pour les vingt-huit missions trop faciles de la Horde dans `campaign_catalogue.gd` (coefficients Normal et Héroïque, renforts). Déjà appliqué ; relancer ne change rien."""
import pathlib, re
P = pathlib.Path(__file__).resolve().parents[4] / "prototype/scripts/campaign_catalogue.gd"
GAPS = {2: "0.6", 4: "1.5"}
S, M = (3, 5, 7), (4, 6, 8)
# mission : (coefficient Normal, coefficient Héroïque, [(vagues, type, nombre)])
NEW = {8: (124, 186, [(M, 4, 2)]), 9: (119, 187, [(M, 4, 2)]), 10: (122, 186, [(M, 4, 2)]), 16: (106, 178, [(S, 2, 14), (M, 4, 3)]), 19: (104, 182, [(S, 2, 10), (M, 4, 4)]),
       30: (100, 157, [(M, 4, 2)]), 36: (119, 150, [(M, 4, 1)]), 37: (118, 148, [(M, 4, 2)]), 62: (118, 121, [(S, 2, 8)]), 72: (118, 123, [(S, 2, 8)]), 85: (121, 120, [(M, 4, 2)]),
       91: (100, 122, [(S, 2, 10), (M, 4, 2)]), 92: (103, 111, [(S, 2, 16)]), 151: (132, 105, [(S, 2, 7)]), 155: (133, 113, [(S, 2, 8)]), 192: (132, 109, [(S, 2, 5)])}
# les douze missions suivantes, repérées par la mesure complète (`campagne.txt`)
NEW |= {5: (107, 190, [(M, 4, 2)]), 6: (121, 210, [(M, 4, 2)]), 20: (111, 185, [(M, 4, 3)]), 31: (117, 149, [(M, 4, 2)]), 64: (104, 127, [(M, 4, 2)]), 79: (117, 119, [(S, 2, 5), (M, 4, 2)]),
        117: (120, 122, [(S, 2, 10)]), 136: (114, 105, [(S, 2, 8)]), 158: (136, 113, [(M, 4, 1)]), 172: (139, 105, [(S, 2, 10)]), 176: (146, 126, [(S, 2, 5)]), 194: (121, 117, [(S, 2, 5)])}
if __name__ == "__main__":
    s = P.read_bytes().decode("utf-8")
    for name, col in (("REBALANCE_PERCENT", 0), ("HEROIC_HP_COEFFICIENTS", 1)):
        a = s.index(f"const {name} := ["); r = list(re.finditer(r"\[([0-9,]+)\]", s[a:a + 4000]))[1]
        v = r[1].split(","); assert len(v) == 200
        for m, x in NEW.items(): v[m - 1] = str(x[col])
        s = s[:a + r.start(1)] + ",".join(v) + s[a + r.end(1):]
    a = s.index("const WAVE_REINFORCEMENTS := ["); i = s.index("\n", s.index("\n", a) + 1) + 1; j = s.index("\n", i)
    line = s[i:j].rstrip("\r"); entries = {int(k): t for k, t in re.findall(r"(\d+):(\[\[.*?\]\])", line)}
    for m, x in NEW.items(): entries[m] = "[" + ",".join(f"[{w},{t},{n},{GAPS[t]}]" for ws, t, n in x[2] for w in ws) + "]"
    s = s[:i] + "\t{" + ",".join(f"{m}:{entries[m]}" for m in sorted(entries)) + "}" + s[i + len(line):]
    P.write_bytes(s.encode("utf-8"))
