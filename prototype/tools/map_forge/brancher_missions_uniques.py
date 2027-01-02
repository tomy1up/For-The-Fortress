"""Passe le relevé de `missions_uniques.py` dans le jeu : `scripts/unique_missions.gd` (cartes et vagues) et la silhouette de chaque plateau dans `cases_gue.json`.
Usage : python -X utf8 prototype/tools/map_forge/brancher_missions_uniques.py dist/missions_uniques/releve_11_20.json"""
import json, math, random, subprocess, sys
from pathlib import Path
import missions_uniques as M
ROOT = Path(__file__).parents[2]
GODOT = "C:/Projet/.tools/Godot-4.7.2/Godot_v4.7.2-stable_win64_console.exe"
IDS = {11: "ford_turtles", 12: "ford_spiral", 13: "ford_stairs", 14: "ford_crawl", 15: "ford_two_banks", 16: "ford_knot", 17: "ford_two_ways", 18: "ford_islet", 19: "ford_detour", 20: "ford_reversed"}
U, V = range(-2, 21), range(-2, 12)  # colonnes et lignes de `cases_gue.json`
NICHE = [(u, 10) for u in range(5)]  # paroi de la chouette

def span(points, half):
    """Cases touchées par des carrés de demi-côté `half` centrés sur les points."""
    return {(i, j) for u, v in points for i in range(math.floor(u-half), math.ceil(u+half)) for j in range(math.floor(v-half), math.ceil(v+half)) if i in U and j in V}

def road(routes):
    for r in routes:
        for (a, b), (x, y) in zip(r, r[1:]):
            n = 4*max(abs(x-a), abs(y-b))
            for i in range(n+1): yield a+(x-a)*i/n, b+(y-b)*i/n

def yard(routes):
    """Case de l'appui de la forteresse, depuis son cadre à l'écran."""
    left, top, right, bottom = M.castle(routes); x, y = (left+right)/2, bottom-25
    d, s = (x-658)/27, (y-174)/13.5
    return (s+d)/2, (s-d)/2

def noise(rng):
    grid = {(i, j): rng.random() for i in range(-3, 10) for j in range(-3, 10)}
    def at(u, v):
        x, y = u/3.2, v/3.2; i, j = math.floor(x), math.floor(y); a, b = x-i, y-j; a, b = a*a*(3-2*a), b*b*(3-2*b)
        return (grid[i, j]*(1-a)+grid[i+1, j]*a)*(1-b)+(grid[i, j+1]*(1-a)+grid[i+1, j+1]*a)*b
    return at

def scenery():
    """Décors possibles de chaque carte, calculés par le jeu une fois le module écrit."""
    out = subprocess.run([GODOT, "--headless", "--path", str(ROOT), "--script", "res://tools/map_forge/decors_possibles.gd"], capture_output=True, text=True, encoding="utf8", timeout=60, creationflags=subprocess.CREATE_NO_WINDOW).stdout
    found = {line.split(" ", 2)[1]: [tuple(p) for p in json.loads(line.split(" ", 2)[2])] for line in out.splitlines() if line.startswith("DECOR ")}
    assert len(found) == len(IDS), out
    return found

def silhouette(mission, routes, slots, props):
    rng = random.Random(1000+mission); wave = noise(rng)
    fits = lambda c: -10 <= c[0]-c[1] <= 18  # entre le panneau de gauche et le bord droit, et dans le cadre de toutes les miniatures
    need = span(road(routes), .8) | span(slots, 1.05) | {c for c in span([yard(routes)], 1.35) if fits(c)}
    assert all(map(fits, need)), (mission, [c for c in need if not fits(c)])
    for p in props[:12]:  # décor : du sol sous les pièces proches du champ de bataille
        under = {c for c in span([p], .45) if fits(c)}
        if max(min(max(abs(a-u), abs(b-v)) for a, b in need) for u, v in under) <= 2: need |= under
    land = set(need)
    for u in U:
        for v in V:
            far = min(max(abs(u-a), abs(v-b)) for a, b in need)
            if far <= 2.3*wave(u, v)-.45: land.add((u, v))
    near = lambda c: [(c[0]+a, c[1]+b) for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1))]
    for _ in range(3):  # ni case isolée en pointe, ni trou d'une case
        land |= {(u, v) for u in U for v in V if (u, v) not in land and sum(n in land for n in near((u, v))) >= 3}
        land -= {c for c in land-need if sum(n in land for n in near(c)) <= 1}
    owl = not any(u in range(-1, 6) and v == 11 for u, v in need)
    if owl: land = {c for c in land if not (c[1] == 11 and -1 <= c[0] <= 5)} | set(NICHE) | {(u, 9) for u in range(5)}
    elif all(c in land for c in NICHE): land -= {next(c for c in reversed(NICHE) if c not in need)} if any(c not in need for c in NICHE) else set()
    land = {c for c in land if fits(c)}; cells = {c: 0 for c in land}
    steps = [c for c in ((u, v) for u in U for v in V) if c not in land and fits(c) and ((c[0]-1, c[1]) in land or (c[0], c[1]-1) in land) and (c[0]+1, c[1]) not in land and (c[0], c[1]+1) not in land and not (c[1] >= 10 and -1 <= c[0] <= 5)]
    rng.shuffle(steps)
    depth = lambda c: int(min(96, 415-13.5*(c[0]+c[1]+2)))  # le bas des miniatures
    for c in [c for c in steps if depth(c) >= 42][:rng.randint(3, 5)]: cells[c] = rng.randint(42, depth(c))  # blocs détachés, plus bas que le plateau
    return [[cells.get((u, v), -1) for u in U] for v in V], owl

def number(x): return str(int(x)) if float(x).is_integer() else str(x)
def point(p): return "[%s,%s]" % (number(p[0]), number(p[1]))

HEADER = '''extends RefCounted
## Missions au champ de bataille propre (décisions du porteur, 31 décembre 2026 et 2 janvier 2027 : « il faut qu'aucune mission se ressemblent » ; essai sur les missions 11 à 20).
## Chaque mission a son tracé, ses quatre à huit emplacements et ses dix vagues. Fiche `design/Missions_uniques.md`. Réglages de prototype à confirmer.
## Premier jet écrit par `tools/map_forge/brancher_missions_uniques.py` ; les cartes d'avant gardent leur identifiant, pour relire les anciens rapports.

## Carte -> titre, côté de la forteresse à l'arrivée (`FORTRESS_SHIFTS` de valley_view.gd), trajets et emplacements.
const BOARDS: Dictionary = {
'''
MIDDLE = '''}

## Jeu de vagues d'une mission -> dix vagues de groupes [type, nombre, intervalle]. `BASE_SETS` donne le jeu dont il garde l'attaquant spécial, sa fiche et ses règles.
const WAVES: Dictionary = {
'''
FOOTER = '''}
const BASE_SETS: Dictionary = {%s}
## Mission -> carte ; son jeu de vagues porte le numéro de la mission.
const CAMPAIGN: Dictionary = {%s}

## Jeu de rencontres d'origine : « ford_banks » pour « ford_banks_11 », sinon l'identifiant reçu.
static func base_set(id: String) -> String:
	return str(BASE_SETS.get(id,id))

static func board(id: String) -> Dictionary:
	if not BOARDS.has(id): return {}
	var source: Dictionary = BOARDS[id]
	var routes: Array[Dictionary] = []
	for index in range(source.routes.size()):
		var points: Array[Vector2] = _points(source.routes[index])
		var length: float = 0.0
		for step in range(1,points.size()): length += points[step-1].distance_to(points[step])
		routes.append({"id":"way_%%d" %% (index+1),"path_points":points,"path_length":length})
	var result: Dictionary = {"id":id,"title":source.title,"size":Vector2i(18,10),"path_points":routes[0].path_points,"path_length":routes[0].path_length,"slots":_points(source.slots),"trees":[] as Array[Vector2],"decoration":"none"}
	if source.side != "east": result.fortress_side = source.side
	if routes.size() > 1: result.routes = routes
	return result

static func _points(source: Array) -> Array[Vector2]:
	var result: Array[Vector2] = []
	for pair in source: result.append(Vector2(pair[0],pair[1]))
	return result
'''

def module(report):
    out = HEADER
    for r in report:
        ways = ",".join("["+",".join(map(point, way))+"]" for way in r["routes"])
        out += '\t"%s":{"title":"%s","side":"%s","routes":[%s],\n\t\t"slots":[%s]},\n' % (IDS[r["mission"]], r["nom"], r["cote"], ways, ",".join(map(point, r["emplacements"])))
    out += MIDDLE
    for r in report:
        out += '\t"ford_banks_%d":[\n' % r["mission"]
        out += ",\n".join("\t\t["+",".join("[%d,%d,%s]" % (k, c, float(t)) for k, c, t in wave)+"]" for wave in r["vagues"])+"\n\t],\n"
    return out+FOOTER % (",".join('"ford_banks_%d":"ford_banks"' % r["mission"] for r in report), ",".join('%d:"%s"' % (r["mission"], IDS[r["mission"]]) for r in report))

def main(path):
    report = json.load(open(path, encoding="utf8"))
    (ROOT/"scripts/unique_missions.gd").write_text(module(report), encoding="utf8", newline="\n")
    props = scenery()
    file = ROOT/"assets/decor/gue/cases_gue.json"; data = json.loads(file.read_text(encoding="utf8"))
    for r in report:
        routes = [[tuple(p) for p in way] for way in r["routes"]]
        data["maps"][IDS[r["mission"]]], owl = silhouette(r["mission"], routes, r["emplacements"], props[IDS[r["mission"]]])
        rows = data["maps"][IDS[r["mission"]]]
        print(r["mission"], IDS[r["mission"]], "chouette" if owl else "sans chouette", sum(x >= 0 for row in rows for x in row), "cases")
        for row in rows: print("   ", " ".join("." if x < 0 else "#" if x == 0 else "o" for x in row))
    maps = ",\n".join('    %s: [\n%s\n    ]' % (json.dumps(k), ",\n".join("      "+json.dumps(row, separators=(",", ":")) for row in rows)) for k, rows in data["maps"].items())
    file.write_text('{\n  "origin": %s,\n  "maps": {\n%s\n  }\n}\n' % (json.dumps(data["origin"], separators=(",", ":")), maps), encoding="utf8", newline="\r\n")

if __name__ == "__main__": main(sys.argv[1])
