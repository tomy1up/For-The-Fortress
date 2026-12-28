"""Réécrit dans `test_wave_reinforcements.gd` le tableau des missions de la Horde changées en v0.352 (différence entre le catalogue de la v0.349 et le catalogue courant). Relancer ne change rien."""
import re, pathlib
R = pathlib.Path("."); T = R / "prototype/tests/test_wave_reinforcements.gd"
def load(p):
    s = p.read_text(encoding="utf-8"); out = {}
    for n in ("REBALANCE_PERCENT", "HEROIC_HP_COEFFICIENTS"):
        a = s.index(f"const {n} := ["); out[n] = [int(x) for x in re.findall(r"\[([0-9,]+)\]", s[a:a + 4000])[1].split(",")]
    a = s.index("const WAVE_REINFORCEMENTS := ["); L = s[a:].splitlines()[2]; out["R"] = {int(k): eval(t) for k, t in re.findall(r"(\d+):(\[\[.*?\]\])", L)}; return out
a, b = load(R / "dist/cat_v349.gd"), load(R / "prototype/scripts/campaign_catalogue.gd")
def row(d, m):
    q = {}
    for w, t, n, g in d["R"].get(m, []): q.setdefault(t, []).append((w, n))
    return [d["REBALANCE_PERCENT"][m-1], d["HEROIC_HP_COEFFICIENTS"][m-1], q.get(2, [(0, 0)])[0][1], q.get(4, [(0, 0)])[0][1]]
new = {m: row(b, m) for m in range(1, 201) if row(a, m) != row(b, m) or a["R"].get(m) != b["R"].get(m)}
assert all(set(x[1] for x in b["R"].get(m, [])) <= {2, 4, 6} for m in new); six = [m for m in new if any(x[1] == 6 for x in b["R"].get(m, []))]
items = [f"{m}:[{','.join(map(str, v))}]" for m, v in new.items() if m not in six]; lines = ["\t" + ",".join(items[i:i + 12]) for i in range(0, len(items), 12)]
block = "const HORDE_V352: Dictionary = {\n" + ",\n".join(lines) + "}\n"
s = T.read_bytes().decode("utf-8"); crlf = "\r\n" in s; s = s.replace("\r\n", "\n")
if "const HORDE_V352" in s: s = re.sub(r"const HORDE_V352: Dictionary = \{\n.*?\}\n", lambda _: block, s, count=1, flags=re.S)
else: s = s.replace("var checks: int = 0\n", "## Horde après le renfort des talents du sommet, v0.352 (décision du porteur, 27 décembre 2026 : « Fureur et chaman ») :\n## mission -> [coefficient de PV Normal, coefficient héroïque, sangliers par vague (3, 5 et 7), éclaireurs elfes par vague (4, 6 et 8)]. Réglages de prototype, fiche `design/Arbres_Horde_fin_campagne_v0347.md`.\n" + block + "var checks: int = 0\n", 1)
keys = "Catalogue.WAVE_REINFORCEMENTS[1].keys() == [" + ",".join(map(str, sorted(b["R"]))) + "]"; s = re.sub(r"Catalogue\.WAVE_REINFORCEMENTS\[1\]\.keys\(\) == \[[0-9,]+\]", keys, s)
T.write_bytes((s.replace("\n", "\r\n") if crlf else s).encode("utf-8"))
print(len(new), "missions changées ; avec un renfort de type 6 :", six, "; renforts Horde", len(b["R"]), "; lignes", len(lines))
