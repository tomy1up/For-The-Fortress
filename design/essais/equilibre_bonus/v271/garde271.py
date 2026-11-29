"""v0.271 : garde de l'armée de référence (Horde). Pour les missions perdues dans les suites de chapitre après le recalage, plus haut coefficient (au plus l'actuel) qui la fait regagner.
Baisse de 3 en 3 (plancher FLOOR) jusqu'à la victoire, puis remonte par dichotomie. Écrit le catalogue (REBALANCE_PERCENT, colonne de la Horde, et liste BELOW_CURVE_MISSIONS) ;
l'original est sauvegardé dans `campaign_catalogue_avant_garde.gd.txt`. À la fin, relance toutes les suites de garde.
Usage : python garde271.py <m,m,...> [sortie.json]"""
import json, os, pathlib, re, subprocess, sys

ROOT = pathlib.Path(__file__).resolve().parents[4]
CATALOGUE = ROOT / "prototype/scripts/campaign_catalogue.gd"
HERE = pathlib.Path(__file__).parent
sys.path.insert(0, str(HERE.parent / "v255"))
SRC = (HERE.parent / "v255/garde_suites.py").read_text(encoding="utf-8")
ns = {}
exec("import re\n" + SRC[SRC.index("def lost_in"):SRC.index("if __name__")], ns)
lost_in = ns["lost_in"]
SUITES = ["test_campaign_guidance.gd", "test_campaign_sample.gd", "test_slate_campaign.gd", "test_headwinds.gd", "test_marsh_campaign.gd", "test_drowned_chapter.gd",
          "test_volcanic_chapter.gd", "test_eruption_chapter.gd", "test_citadel_chapter.gd", "test_garrison_chapter.gd", "test_desert_chapter.gd", "test_sandstorm_chapter.gd",
          "test_mine_chapter.gd", "test_rockfall_chapter.gd", "test_sky_chapter.gd", "test_eagle_chapter.gd", "test_coast_chapter.gd", "test_seamist_chapter.gd",
          "test_necro_chapter.gd", "test_revenant_chapter.gd", "test_biome_attackers.gd", "test_horde_curve.gd", "test_drowned.gd", "test_enemy_art.gd",
          "test_wave_reinforcements.gd", "test_campaign.gd", "test_bank_guardian.gd", "test_mission_scout.gd"]
# suites de recherche : celles où des missions sont perdues (toutes à la fin)
SEARCH = ["test_slate_campaign.gd", "test_headwinds.gd", "test_marsh_campaign.gd", "test_volcanic_chapter.gd", "test_eruption_chapter.gd", "test_citadel_chapter.gd",
          "test_desert_chapter.gd", "test_rockfall_chapter.gd", "test_sky_chapter.gd", "test_eagle_chapter.gd", "test_seamist_chapter.gd", "test_campaign_sample.gd"]
FLOOR = 92


def read():
    raw = CATALOGUE.read_bytes().decode("utf-8"); nl = "\r\n" if "\r\n" in raw else "\n"
    a = raw.index("const REBALANCE_PERCENT := ["); end = raw.index("]" + nl + "]", a) + 1
    return [list(map(int, r.split(","))) for r in re.findall(r"\[([0-9,]+)\]", raw[a:end])][:2]


def write(table):
    raw = CATALOGUE.read_bytes().decode("utf-8"); nl = "\r\n" if "\r\n" in raw else "\n"
    a = raw.index("const REBALANCE_PERCENT := ["); end = raw.index("]" + nl + "]", a) + len("]" + nl + "]")
    fmt = lambda v: "[" + ",".join(map(str, v)) + "]"
    raw = raw[:a] + "const REBALANCE_PERCENT := [" + nl + "\t" + fmt(table[0]) + "," + nl + "\t" + fmt(table[1]) + nl + "]" + raw[end:]
    b = raw.index("const BELOW_CURVE_MISSIONS := {"); e = raw.index("}", b)
    below = {f: [m for m in range(1, 201) if table[f][m - 1] < 100] for f in (0, 1)}
    raw = raw[:b] + "const BELOW_CURVE_MISSIONS := {0:[" + ",".join(map(str, below[0])) + "],1:[" + ",".join(map(str, below[1])) + "]" + raw[e:]
    CATALOGUE.write_bytes(raw.encode("utf-8"))


def guard(suites, tag, jobs=10):
    folder = HERE / ("garde_" + tag); folder.mkdir(exist_ok=True)
    args = [sys.executable, str(ROOT / "prototype/tests/run_regression.py"), "--timeout", "900", "--jobs", str(jobs), "--report", str(folder / "report.json")]
    for suite in suites: args += ["--test", suite]
    subprocess.run(args, capture_output=True, text=True, encoding="utf-8", errors="replace", env={**os.environ, "PYTHONIOENCODING": "utf-8"}, creationflags=0x08000000)
    lost = set()
    for log in (folder / "report_logs").glob("*.log"): lost |= lost_in(log.read_text(encoding="utf-8", errors="replace"))
    return lost


def main():
    (HERE / "campaign_catalogue_avant_garde.gd.txt").write_bytes(CATALOGUE.read_bytes())
    missions = [int(m) for m in sys.argv[1].split(",")]
    out = pathlib.Path(sys.argv[2]) if len(sys.argv) > 2 else HERE / "garde.json"
    table = read()
    start = {m: table[1][m - 1] for m in missions}
    state = {m: {"fail": start[m], "pass": None} for m in missions}
    print("depart", start, flush=True)
    for it in range(8):
        todo = {}
        for m, s in state.items():
            if s["pass"] is None:
                c = max(FLOOR, s["fail"] - 3)
                if c >= s["fail"]: continue
            elif s["fail"] - s["pass"] > 1: c = (s["fail"] + s["pass"] + 1) // 2
            else: continue
            todo[m] = c
        if not todo: break
        for m, c in todo.items(): table[1][m - 1] = c
        for m, s in state.items():
            if m not in todo and s["pass"] is not None: table[1][m - 1] = s["pass"]
        write(table)
        lost = {m for (m, f) in guard(SEARCH, str(it)) if f == 1}
        for m, c in todo.items():
            if m in lost: state[m]["fail"] = c
            else: state[m]["pass"] = c
        print("tour", it, {m: (c, "perd" if m in lost else "gagne") for m, c in todo.items()}, "autres pertes", sorted(lost - set(todo) - {m for m, s in state.items() if s["pass"] is None}), flush=True)
        out.write_text(json.dumps({str(k): v for k, v in state.items()}, indent=1), encoding="utf-8")
    for m, s in state.items(): table[1][m - 1] = s["pass"] if s["pass"] is not None else s["fail"]
    write(table)
    final = guard(SUITES, "final")
    print("fin", {m: (start[m], s["pass"]) for m, s in state.items()}, "pertes finales", sorted(final), flush=True)


if __name__ == "__main__":
    main()
