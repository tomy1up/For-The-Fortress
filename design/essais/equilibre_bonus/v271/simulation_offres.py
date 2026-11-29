"""Simulation des offres ordinaires (règles v0.253+) avec le filtre d'utilité, pour l'armée de référence de chaque faction.
Compare la note attendue de la carte prise par le joueur « première offre » et par le joueur avisé (meilleure note, relance sous la médiane)."""
import random, re, sys, collections, pathlib

ROOT = pathlib.Path("C:/Projet/For the Fortress!/prototype")
src = (ROOT / "tests/reference_army.gd").read_text(encoding="utf-8")
vals = re.search(r"const BONUS_VALUES: Array = \[\s*\[([^\]]*)\],\s*\[([^\]]*)\]", src)
VALUES = [[int(x) for x in vals.group(i).split(",")] for i in (1, 2)]
REROLL = [50, 30]
RARITY = ["common"] * 36 + ["rare"] * 16 + ["epic"] * 8
WEIGHTS = [[80, 18, 2], [72, 24, 4], [64, 29, 7], [56, 34, 10]]
RARS = ["common", "rare", "epic"]

# Utilité par code pour une composition (types de base) : reproduit bonus_useful pour les unités de base de niveau 1-3.
ROSTER = {0: dict(interval=1.0, range=4.0, sec=0, fam=0), 1: dict(interval=2.5, range=5.0, sec=0, fam=1), 2: dict(interval=2.5, range=3.5, sec=2, fam=2),
          3: dict(interval=2.0, range=3.5, sec=1, fam=3), 4: dict(interval=2.5, range=3.0, sec=3, fam=4), 5: dict(interval=2.0, range=4.5, sec=0, fam=5, curse=True)}
B_RAPID, B_SLOW, B_BARRAGE, B_CURSE, B_FAR, B_CLOSE, B_SUPPORT = 12, 13, 14, 15, 16, 17, 18
B_ECHO, B_TENACIOUS, B_COVER, B_FIRESTORM = 37, 38, 47, 57
B_PROMOTION, B_ASCENSION = 43, 54


def useful(code, comp):
    filtered = [1, 3, 4, B_RAPID, B_SLOW, B_BARRAGE, B_ECHO, B_FIRESTORM, B_CURSE, B_TENACIOUS, B_FAR, B_COVER, B_CLOSE, B_SUPPORT, B_PROMOTION, B_ASCENSION]
    if code not in filtered: return True
    for t in comp:
        r = ROSTER[t]
        if code == 1: ok = r["fam"] != 5
        elif code in (3, 4, B_BARRAGE, B_ECHO, B_FIRESTORM): ok = r["sec"] > 0 and (code not in (3, 4) or r["fam"] in (2, 3, 4))
        elif code == B_RAPID: ok = r["interval"] <= 1.3
        elif code == B_SLOW: ok = r["interval"] >= 2.4
        elif code in (B_CURSE, B_TENACIOUS): ok = r.get("curse", False)
        elif code in (B_FAR, B_COVER): ok = r["range"] >= 4.5
        elif code == B_CLOSE: ok = r["range"] <= 3.6
        elif code == B_SUPPORT: ok = False
        else: ok = True  # promotions : supposées utiles
        if ok: return True
    return False


def candidates(rarity, taken, offer, excluded):
    return [c for c in range(60) if c not in taken and c not in offer and c not in excluded and (not rarity or RARITY[c] == rarity)]


def substitute(cands, drawn, offer, excluded, comp, taken):
    for step in range(len(cands)):
        c = cands[(drawn + step) % len(cands)]
        if c not in offer and useful(c, comp): return c
    for c in candidates("", taken, offer, excluded):
        if useful(c, comp): return c
    return cands[drawn]


def draw(rank, taken, excluded, comp, rng):
    w = WEIGHTS[min(rank, 3)]
    offer, drawn_codes = [], []
    for _ in range(3):
        roll = rng.randint(0, 99)
        tier = 0 if roll < w[0] else 1 if roll < w[0] + w[1] else 2
        cands = []
        for a in (tier, tier - 1, tier - 2, tier + 1, tier + 2):
            if 0 <= a <= 2:
                cands = candidates(RARS[a], taken, drawn_codes, excluded)
                if cands: break
        d = rng.randint(0, len(cands) - 1)
        drawn_codes.append(cands[d])
        offer.append(substitute(cands, d, offer, excluded, comp, taken))
    return offer


def run(faction, comp, games=20000, seed=1):
    rng = random.Random(seed)
    first_total = wise_total = 0.0
    first_counts = collections.Counter()
    for g in range(games):
        for policy in ("first", "wise"):
            taken, rerolls = [], 1
            for rank in range(4):
                offer = draw(rank, taken, [], comp, rng)
                if policy == "wise":
                    best = max(offer, key=lambda c: VALUES[faction][c])
                    if rerolls and VALUES[faction][best] < REROLL[faction]:
                        offer = draw(rank, taken, offer, comp, rng); rerolls -= 1
                    pick = max(offer, key=lambda c: VALUES[faction][c])
                    wise_total += VALUES[faction][pick]
                else:
                    pick = offer[0]; first_total += VALUES[faction][pick]; first_counts[pick] += 1
                taken.append(pick)
    n = games * 4
    return first_total / n, wise_total / n, first_counts, n


NAMES = {}
cat = (ROOT / "scripts/campaign_data.gd").read_text(encoding="utf-8")
for m in re.finditer(r'\{"code":"R-(\d+)","name":"([^"]+)"', cat): NAMES[int(m.group(1)) - 1] = m.group(2)

for label, faction, comp, null in (("Alliance (archer, 2 arbalétriers)", 0, [0, 1, 1], 31), ("Horde début (2 haches, chaman)", 1, [3, 3, 5], 10), ("Horde fin (2 sapeurs, chaman)", 1, [4, 4, 5], 10)):
    f, w, counts, n = run(faction, comp)
    print(f"{label}: première offre {f:.1f} (gain {f-null:+.1f} sur le neutre {null}), avisé {w:.1f} (gain {w-null:+.1f}), écart {w-f:.1f}")
    weak = sorted(((c, k) for c, k in counts.items()), key=lambda x: -x[1])
    rows = [f"  R-{c+1:02d} {NAMES.get(c,'?')[:24]:24s} {100*k/n:4.1f} % note {VALUES[faction][c]:3d} gain {VALUES[faction][c]-null:+3d}" for c, k in weak[:60]]
    if "-v" in sys.argv: print("\n".join(rows))
    low = sum(k for c, k in counts.items() if VALUES[faction][c] - null <= 7) / n
    print(f"  part des premières cartes à gain ≤ 7 : {100*low:.1f} %")
