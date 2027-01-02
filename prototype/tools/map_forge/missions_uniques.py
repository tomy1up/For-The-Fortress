"""Essai « missions uniques » (demande du porteur, 2 janvier 2027) : dix champs de bataille pour les missions 11 à 20.
Étude seulement : rien n'est branché dans le jeu. Mesure la ressemblance de chaque tracé avec les 200 cartes existantes, place 4 à 8 emplacements,
compose dix vagues par mission à budget d'or constant et dessine la planche. Usage : python missions_uniques.py <cartes.json> <planche.png> <relevé.json>
`cartes.json` : liste de {n, routes, slots} des missions actuelles."""
import itertools, json, math, random, sys
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
sys.path.insert(0, str(Path(__file__).parent))
import forge as F

W, H = 18, 10
ASSETS = Path(__file__).parents[2] / "assets"
# nom, tracés, emplacements, rythme, familles d'ennemis [principale, appui, renfort] : valeurs d'essai
MISSIONS = {
    11: ("Le Gué des Tortues", [[(0, 8), (5, 8), (5, 4), (10, 4), (10, 8), (14, 8), (14, 2), (16, 2)]], 6, "montée régulière", (1, 8, 0)),
    12: ("La Spirale Noyée", [[(0, 1), (12, 1), (12, 9), (2, 9), (2, 6), (7, 6)]], 7, "marée", (0, 3, 8)),
    13: ("L'Escalier des Sangliers", [[(0, 1), (4, 1), (4, 3), (8, 3), (8, 5), (12, 5), (12, 7), (16, 7)]], 5, "départ rapide", (2, 4, 0)),
    14: ("La Lente Avancée", [[(1, 0), (1, 9), (5, 9), (5, 2), (9, 2), (9, 8), (13, 8), (13, 4), (16, 4)]], 4, "peu et lourds", (5, 3, 8)),
    15: ("Les Deux Rives", [[(0, 8), (5, 8), (5, 5), (9, 5), (9, 8), (13, 8), (16, 8)], [(4, 0), (4, 2), (13, 2), (13, 8), (16, 8)]], 8, "deux fronts", (1, 3, 8)),
    16: ("Le Nœud du Gué", [[(0, 5), (12, 5), (12, 1), (6, 1), (6, 9), (16, 9), (16, 5)]], 5, "coups de force", (6, 8, 1)),
    17: ("Voie Courte, Voie Longue", [[(2, 0), (2, 5), (9, 5), (9, 9), (13, 9), (15, 9)], [(7, 0), (7, 3), (17, 3), (17, 6), (13, 6), (13, 9), (15, 9)]], 6, "deux vitesses", (4, 1, 8)),
    18: ("L'Îlot Fendu", [[(2, 0), (2, 3), (14, 3), (14, 5), (17, 5)], [(0, 7), (14, 7), (14, 5), (17, 5)]], 7, "flux et reflux", (0, 2, 8)),
    19: ("Le Grand Détour", [[(0, 1), (6, 1), (6, 3), (15, 3), (15, 8), (2, 8)]], 8, "trois assauts", (4, 3, 8)),
    20: ("Les Remparts Renversés", [[(0, 9), (13, 9), (13, 6), (7, 6), (7, 1)], [(0, 3), (10, 3), (10, 6), (7, 6), (7, 1)]], 6, "crescendo", (1, 6, 4)),
}
GOLD = {0: 1, 1: 3, 2: 3, 3: 7, 4: 6, 5: 14, 6: 20, 7: 40, 8: 8}
HP = {0: 12, 1: 40, 2: 24, 3: 120, 4: 80, 5: 240, 6: 360, 7: 600, 8: 180}
CURVE = [30, 38, 40, 42, 86, 84, 98, 112, 134, 106]  # or par vague : celui de la liste actuelle (770 au total), un peu moins aux vagues 3 et 4
RHYTHM = {"montée régulière": [1]*10, "marée": [1.0, 1.3, .8, 1.3, .9, 1.1, .8, 1.25, .9, 1.0], "départ rapide": [1.2, 1.2, 1.1, 1.1, 1.0, 1.0, .97, .95, .95, .95],
          "peu et lourds": [1.0]*10, "deux fronts": [1, 1.1, 1, 1.1, .95, 1, 1, 1, 1, 1], "coups de force": [.9, .8, .8, .9, 1.2, .8, 1.2, .8, 1.2, 1],
          "deux vitesses": [1.1, 1, 1.1, 1, 1.05, 1, .95, 1, .95, 1], "flux et reflux": [1, 1.2, .75, 1.25, .8, 1.25, .8, 1.3, .85, 1.05], "trois assauts": [1, .9, 1.15, .95, .9, 1.15, .9, .9, 1.25, 1.05],
          "crescendo": [.9, .9, .85, .9, .85, .95, 1, 1.05, 1.1, 1.15]}
EARLY = {18: 12}  # loups au plus dans les trois premières vagues, quand la route laisse peu de temps aux deux premières unités
SHARES = {12: (.4, .3, .3)}  # part de l'or donnée aux trois familles : plus d'ours et de tortues dans la spirale, dont le long chemin favorise la défense
OVERFLOW = {18: 4}  # type qui reçoit l'or en trop (ours sinon) : des maraudeurs, moins solides, sur l'îlot
EASE = {2: .3, 3: .6, 4: .6, 5: .4, 6: .4}  # part de l'or confiée aux sangliers, peu solides pour leur or : sans elle, presque toutes les défaites tombaient à ces vagues
GUARDS, GUARDED = .5, (7, 8, 9, 10)  # part confiée aux élites : sans elles, la fin de mission ne menaçait plus personne
WAVE_LIMIT = 44  # attaquants au plus par vague : le maximum actuel du jeu, pour rester lisible
FIRST = {0: 1, 1: 1, 2: 1, 3: 4, 4: 4, 5: 5, 6: 6, 8: 2}  # première vague où un type peut paraître : on garde l'apprentissage actuel

def cells(routes):
    out = set()
    for pts in routes:
        for (a, b), (x, y) in zip(pts, pts[1:]):
            n = max(1, round(max(abs(x-a), abs(y-b))*2))
            out |= {(round((a+(x-a)*i/n)*2), round((b+(y-b)*i/n)*2)) for i in range(n+1)}
    return out

def likeness(a, b):
    """Part commune de deux tracés (0 à 1), la plus forte entre le tracé et ses trois symétries."""
    flips = [a, {(36-x, y) for x, y in a}, {(x, 20-y) for x, y in a}, {(36-x, 20-y) for x, y in a}]
    return max(len(f & b)/len(f | b) for f in flips)

def check(routes):
    for r in routes:
        u, v = r[0]
        assert u == 0 or v == 0 and u <= 7, ("les ennemis arrivent par un bord du fond : sa porte se peint de face, et aucun panneau ne la couvre", r)
        assert r[-1] == routes[0][-1]
        for i, j in itertools.combinations(range(len(r)-1), 2):
            if j-i >= 2: assert not F.seg_cross_or_touch(r[i], r[i+1], r[j], r[j+1]), ("trop proche", r, i, j)

# Forteresse : côté d'arrivée et décalage de son centre à l'écran, comme `FORTRESS_SHIFTS` dans valley_view.gd.
SIDES = {(1, 0): ("east", 68, 26), (0, 1): ("south", -68, 26), (0, -1): ("north", 54, -21), (-1, 0): ("west", -54, -21)}
def project(p): return 658+27*(p[0]-p[1]), 174+13.5*(p[0]+p[1])
def side(routes):
    (a, b), (x, y) = routes[0][-2:]
    return SIDES[((x > a)-(x < a), (y > b)-(y < b))]
def castle(routes):
    """Cadre de la forteresse à l'écran : gauche, haut, droite, bas (`fortress_bounds`)."""
    _, dx, dy = side(routes); x, y = project(routes[0][-1])
    return x+dx-50, y+dy-101, x+dx+56, y+dy+23

def place(mission, routes, count, rng):
    left, top, right, bottom = castle(routes)
    def behind_fort(p):  # un défenseur ne se tient ni derrière la forteresse, ni devant elle au point de la cacher
        x, y = project(p)
        if x+26 <= left or x-26 >= right: return False
        return y > top-4 if y < bottom-23 else y-62 < bottom-30
    rows = max(len(w) for w in waves(mission)); panel = 96+76+rows*(60 if len(routes) > 1 else 44)  # bas du panneau de prévision, à droite de l'écran
    def under_panel(p): x, y = project(p); return x+26 > 946 and y-50 < panel
    def beside_road(p):  # le losange ne mord pas sur la chaussée, même dans un virage
        return all(max(max(min(a[0], b[0])-p[0], p[0]-max(a[0], b[0]), 0), max(min(a[1], b[1])-p[1], p[1]-max(a[1], b[1]), 0)) >= 1.2 for r in routes for a, b in zip(r, r[1:]))
    grid = [(x/2, y/2) for x in range(2, 35) for y in range(2, 19)]
    cands = [p for p in grid if beside_road(p) and min(F.point_poly_dist(p, r) for r in routes) <= 2.6 and not behind_fort(p) and not under_panel(p) and min(math.dist(p, r[0]) for r in routes) >= 1.6]
    def score(slots):
        m = F.metrics(routes, slots)
        useful = sum(min(1.0, sum(b-a for r in routes for a, b in F.coverage_windows(s, F.RANGE, r))/9.0) for s in slots)
        seen = sorted((sum(b-a for r in routes for a, b in F.coverage_windows(s, 3.8, r))/len(routes) for s in slots), reverse=True)  # les trois meilleures places d'une petite armée
        return sum(seen[:3])*.12+m["cover"]*2+m["min_cover"]+m["first_half"]+useful/count*1.5+min(math.dist(a, b) for a, b in itertools.combinations(slots, 2))*.12
    best, top = None, -1e9
    for _ in range(6):
        rng.shuffle(cands); cur = []
        for p in cands:
            if all(math.dist(p, q) >= 2.0 for q in cur): cur.append(p)
            if len(cur) == count: break
        if len(cur) < count: continue
        value = score(cur)
        for _ in range(500):
            i = rng.randrange(count); new = cur[:i]+[rng.choice(cands)]+cur[i+1:]
            if any(math.dist(a, b) < 2.0 for a, b in itertools.combinations(new, 2)): continue
            s = score(new)
            if s > value: cur, value = new, s
        if value > top: best, top = cur, value
    assert best, "emplacements introuvables"
    return sorted(best)

def target(mission):
    """Progression proposée : part des PV de forteresse que garde la meilleure armée, de 70 % au début de la campagne à 40 % à la fin, avec une montée dans chaque chapitre."""
    chapter, rank = (mission-1)//10, (mission-1) % 10
    return 65-20*chapter/19+5-10*rank/9

_EARLY = {3: .7, 4: .7, 5: .7}; _LONG = {3: .7, 4: .65, 5: .55, 6: .6, 7: .85}
SOFTENED = {11: _EARLY, 14: _EARLY, 15: _LONG, 17: {1: .8, 2: .7, 3: .6, 4: .6, 5: .55, 6: .6, 7: .85}, 20: {7: .85, 8: .8, 9: .85}}  # vagues allégées : sinon un seul arbre de talents y survit ; la menace passe aux autres vagues
FEWER_GUARDS = {14: .25, 15: .2, 17: .2, 20: .2}  # part des élites en fin de partie : au-delà, un seul arbre de la Horde tient

def waves(mission):
    _, _, _, rhythm, (main, second, extra) = MISSIONS[mission]
    weights = [c*k*SOFTENED.get(mission, {}).get(wave, 1) for wave, (c, k) in enumerate(zip(CURVE, RHYTHM[rhythm]), 1)]
    factor = (770-40)/(sum(weights)-40); out = []
    for index, weight in enumerate(weights):
        wave = index+1; budget = weight*factor if wave < 10 else max(20, weight*factor-40)
        a, b, c = SHARES.get(mission, (.6, .3, .1)); shares = [(main, a), (second, b), (extra, c)] if wave % 3 else [(second, .45), (extra, .3), (main, .25)] if wave % 2 else [(main, .85), (extra, .15)]
        counts = {}
        for kind, share in shares:
            while FIRST[kind] > wave: kind = {8: 1, 6: 4, 5: 3, 4: 2, 3: 1}[kind]
            counts[kind] = counts.get(kind, 0)+share*budget
        if 8 not in (main, second, extra) and wave in (4, 6, 9):  # la tortue, nouveauté du chapitre, paraît dans chacune de ses missions
            counts = {k: g*(1-16/budget) for k, g in counts.items()}; counts[8] = 16
        part, kind = (EASE[wave], 2) if wave in EASE else (FEWER_GUARDS.get(mission, GUARDS), 6) if wave in GUARDED else (0, 0)
        if part: counts = {k: g*(1-part) for k, g in counts.items()}; counts[kind] = counts.get(kind, 0)+part*budget
        if wave <= 4 and counts.get(8, 0) > 8: counts[2] = counts.get(2, 0)+counts[8]-8; counts[8] = 8  # une seule tortue tant que la défense débute
        # Trop de monde : l'or en trop passe aux ours (ou aux guerriers en début de partie), plus rares et plus solides.
        small, big = counts.get(0, 0), OVERFLOW.get(mission, 3) if wave >= 4 else 1
        room = WAVE_LIMIT-4-sum(g/GOLD[k] for k, g in counts.items() if k != 0)
        if wave <= 3: room = min(room, EARLY.get(mission, room))
        if small > room: counts[0] = max(6, room*.8); counts[big] = counts.get(big, 0)+small-counts[0]
        groups = [[k, max(1, round(g/GOLD[k]))] for k, g in counts.items() if g >= GOLD[k]*.5] or [[1, max(1, round(budget/3))]]
        out.append(([[7, 1]] if wave == 10 else [])+groups)
    return out

PACE = {0: (.5, .3), 1: (1.6, .6), 2: (1.1, .45), 3: (2.6, 1.2), 4: (1.5, .7), 5: (4.0, 2.5), 6: (4.5, 3.0), 7: (0.0, 0.0), 8: (2.4, 1.4)}  # secondes entre deux ennemis : usuel, minimum
def timed(groups, wave):
    """Ajoute l'intervalle de chaque groupe : un groupe nombreux se resserre pour sortir en 14 s environ. Les tortues passent devant ceux qu'elles protègent, le boss ouvre."""
    slow, span = (1.35, 19.0) if wave <= 6 else (1.0, 14.0)  # entrées espacées tant que la défense se construit : les armées à tir lent ont le temps de tirer
    order = sorted(groups, key=lambda g: {7: 0, 8: 1}.get(g[0], 2))
    return [[k, c, 0.0 if c == 1 else round(max(PACE[k][1], min(PACE[k][0]*slow, span/c)), 2)] for k, c in order]

# ---------- planche ----------
FONT = lambda size, bold=False: ImageFont.truetype("C:/Windows/Fonts/%s.ttf" % ("segoeuib" if bold else "segoeui"), size)
UNITS = {0: "neutral.wolf", 1: "horde.warrior", 2: "neutral.boar", 3: "neutral.bear", 4: "horde.scout", 5: "horde.colossus", 6: "horde.guard", 7: "horde.warchief", 8: "neutral.turtle"}
def sprite(kind, height):
    im = Image.open(ASSETS/"animations"/("enemy."+UNITS[kind])/"walk_se.png").convert("RGBA").crop((0, 0, 256, 256)); im = im.crop(im.getbbox())
    return im.resize((max(1, round(im.width*height/im.height)), height), Image.LANCZOS)

def board(draw, sheet, origin, scale, routes, slots, big=True):
    ox, oy = origin; P = lambda u, v: (ox+scale*2*(u-v), oy+scale*(u+v))
    def tile(u, v, color, line=None, s=.5): draw.polygon([P(u-s, v-s), P(u+s, v-s), P(u+s, v+s), P(u-s, v+s)], fill=color, outline=line)
    depth = scale*(3.2 if big else 1.6)
    L, B, R = P(-.5, 10.5), P(18.5, 10.5), P(18.5, -.5)
    draw.polygon([L, B, (B[0], B[1]+depth), (L[0], L[1]+depth)], fill=(28, 50, 48)); draw.polygon([B, R, (R[0], R[1]+depth), (B[0], B[1]+depth)], fill=(20, 38, 38))
    road = {(round(a+(x-a)*i/max(1, abs(x-a)+abs(y-b))), round(b+(y-b)*i/max(1, abs(x-a)+abs(y-b)))) for r in routes for (a, b), (x, y) in zip(r, r[1:]) for i in range(abs(x-a)+abs(y-b)+1)}
    for d in range(29):
        for u in range(19):
            v = d-u
            if 0 <= v <= 10: tile(u, v, (196, 170, 124) if (u, v) in road else ((58, 92, 62) if (u+v) % 2 else (53, 86, 58)), (168, 142, 100) if (u, v) in road else None)
    for s in slots: tile(*s, (18, 34, 38), (150, 214, 220), .62)
    for r in routes:
        (u, v), (x, y) = r[0], r[1]; dx, dy = (x > u)-(x < u), (y > v)-(y < v)
        a, b = P(u-dx*2.1, v-dy*2.1), P(u-dx*.4, v-dy*.4); w = max(3, scale//3)
        draw.line([a, b], fill=(255, 196, 76), width=w); n = math.hypot(b[0]-a[0], b[1]-a[1]); ex, ey = (b[0]-a[0])/n, (b[1]-a[1])/n; t = w*2.6
        draw.polygon([(b[0]+ex*t, b[1]+ey*t), (b[0]-ey*t*.8, b[1]+ex*t*.8), (b[0]+ey*t*.8, b[1]-ex*t*.8)], fill=(255, 196, 76))
    fort = Image.open(ASSETS/"fortresses/forteresse_alliance_v001.png").convert("RGBA"); fort = fort.crop(fort.getbbox()); h = round(scale*6.6); fort = fort.resize((round(fort.width*h/fort.height), h), Image.LANCZOS)
    _, dx, dy = side(routes); x, y = P(*routes[0][-1]); k = scale*2/27; sheet.paste(fort, (round(x+(dx+3)*k-fort.width/2), round(y+(dy+23)*k-h)), fort)

def main(existing_path, sheet_path, report_path):
    existing = json.load(open(existing_path, encoding="utf8")); old = {m["n"]: cells(m["routes"]) for m in existing}; report = []; drawn = {}
    for n, (name, routes, count, rhythm, kinds) in MISSIONS.items():
        check(routes); mine = cells(routes); near = max((likeness(mine, c), k) for k, c in old.items()); sib = max((likeness(mine, cells(MISSIONS[k][1])), k) for k in MISSIONS if k != n)
        slots = place(n, routes, count, random.Random(n)); lists = waves(n); drawn[n] = (slots, lists)
        report.append({"mission": n, "nom": name, "routes": routes, "cote": side(routes)[0], "emplacements": slots, "vagues": [timed(w, i+1) for i, w in enumerate(lists)], "attaquants": sum(c for w in lists for _, c in w), "or": sum(GOLD[k]*c for w in lists for k, c in w),
                       "pv": sum(HP[k]*c for w in lists for k, c in w), "longueurs": [F.poly_len(r) for r in routes], "cible_pv_forteresse": round(target(n), 1), "ressemblance_jeu": [round(near[0], 2), near[1]], "ressemblance_essai": [round(sib[0], 2), sib[1]]})
    json.dump(report, open(report_path, "w", encoding="utf8"), ensure_ascii=False, indent=1)
    CW, CH, TOP = 900, 560, 620; sheet = Image.new("RGB", (CW*2, TOP+CH*5), (14, 26, 30)); draw = ImageDraw.Draw(sheet)
    draw.text((36, 20), "Aujourd'hui, missions 11 à 20 : les cartes des missions 1 à 10", font=FONT(30, True), fill=(236, 220, 180)); by = {m["n"]: m for m in existing}
    for i in range(10):
        x, y = 360*(i % 5), 78+236*(i//5); m = by[11+i]; draw.text((x+26, y), str(11+i), font=FONT(22, True), fill=(255, 196, 76)); board(draw, sheet, (x+150, y+40), 6, [[tuple(map(int, p)) for p in r] for r in m["routes"]], m["slots"], False)
    draw.text((36, TOP-52), "Essai : dix champs de bataille différents", font=FONT(30, True), fill=(236, 220, 180))
    for i, r in enumerate(report):
        x, y = CW*(i % 2), TOP+CH*(i//2); n = r["mission"]; slots, lists = drawn[n]
        draw.rounded_rectangle((x+12, y+6, x+CW-12, y+CH-10), 14, fill=(18, 36, 38), outline=(50, 84, 80), width=2)
        draw.text((x+32, y+18), "%d" % n, font=FONT(34, True), fill=(255, 196, 76)); draw.text((x+84, y+22), r["nom"], font=FONT(28, True), fill=(240, 228, 196))
        board(draw, sheet, (x+335, y+132), 12, r["routes"], slots)
        px = x+CW-226
        for value, label, yy in ((len(slots), "emplacements", 74), (r["attaquants"], "attaquants", 138)): draw.text((px, y+yy-12), str(value), font=FONT(36, True), fill=(150, 214, 220)); draw.text((px+74, y+yy+4), label, font=FONT(17), fill=(190, 204, 196))
        level = (70-target(n))/30; draw.text((px, y+190), "difficulté visée", font=FONT(17), fill=(190, 204, 196)); draw.rounded_rectangle((px, y+216, px+190, y+228), 6, fill=(36, 58, 60)); draw.rounded_rectangle((px, y+216, px+max(12, 190*level), y+228), 6, fill=(232, 176, 84))
        total = {}
        for w in lists:
            for k, c in w: total[k] = total.get(k, 0)+GOLD[k]*c
        sx = x+34
        for k in sorted((k for k in total if k != 7), key=lambda k: -total[k])[:3]:
            s = sprite(k, 52); sheet.paste(s, (sx, y+CH-78), s); sx += s.width+10
        counts = [sum(c for _, c in w) for w in lists]; peak = max(max(sum(c for _, c in w) for w in d[1]) for d in drawn.values())
        for j, c in enumerate(counts): h = max(3, round(88*c/peak)); draw.rectangle((x+CW-190+j*15, y+CH-34-h, x+CW-180+j*15, y+CH-34), fill=(222, 128, 88))
        draw.text((x+CW-190, y+CH-32), "par vague", font=FONT(14), fill=(160, 176, 170))
    sheet.save(sheet_path)
    for r in report: print(r["mission"], r["nom"], "| empl", len(r["emplacements"]), "att", r["attaquants"], "or", r["or"], "pv", r["pv"], "long", r["longueurs"], "| jeu", r["ressemblance_jeu"], "essai", r["ressemblance_essai"])

if __name__ == "__main__": main(*sys.argv[1:4])
