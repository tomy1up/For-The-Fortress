extends SceneTree
## Parité des trois arbres d'une faction à 51 points, base commune de `test_talent_parity_alliance.gd` et `test_talent_parity_horde.gd` (une suite par faction, jouées en parallèle).
## Puissance d'un arbre : PV ennemis les plus élevés battus sur trois cartes, moyenne de deux armées, comme dans `design/Equilibrage_arbres_talents_v0168.md` : une seule unité
## améliorée par l'arbre, puis deux. Jusqu'à la v0.343, le test ne jouait que la première et ne voyait pas la faiblesse du chaman, dont le second exemplaire coûte 100 PO
## (`design/Arbres_Horde_campagne_v0343.md`).
## Depuis la v0.352, la Horde joue aussi cinq missions tardives (une sur trente à partir de la 80 : carte, vagues, affixe et renforts de la mission) : trois cartes du début
## ne voyaient pas la domination de Démolition en fin de campagne (`design/Arbres_Horde_fin_campagne_v0347.md`). L'Alliance n'y est pas mesurée.
const Model = preload("res://scripts/valley_model.gd")
const Catalogue = preload("res://scripts/campaign_catalogue.gd")
const Linked = preload("res://scripts/meta_talents_linked.gd")
## Armées [faction][arbre] : une unité de l'arbre, achetée à l'ouverture, puis deux.
const ARMIES: Array = [
	[[[0,1,2],[0,1,1]],[[0,1,2],[0,1,1]],[[2,0,1],[2,0,2]]],
	[[[3,4,5],[3,3,5]],[[5,3,4],[5,3,5]],[[4,3,5],[4,4,3]]]]
const MAPS: Array[String] = ["valley_ford","slate_crossing","marsh_basins"]
const LATE_MISSIONS: Array = [[],[80,110,140,170,200]]
const MAX_GAP := 1.15
var checks := 0
var failures := 0
func check(value: bool, message: String) -> void:
	checks += 1
	if not value:
		failures += 1
		push_error(message)

func verify(faction: int) -> void:
	var results: Array[float] = []
	var early: Array[float] = []
	var fields: Array = MAPS+LATE_MISSIONS[faction] # carte seule ou numéro de mission
	for tree in range(3):
		var ranks: Array = allocate(faction,tree,51)
		var powers: Array[float] = []
		var first: Array[float] = []
		for types in ARMIES[faction][tree]:
			var found: Array = fields.map(func(field): return threshold(field,faction,types,ranks))
			var sum: Callable = func(total,value): return total+value
			powers.append(float(found.reduce(sum))/fields.size())
			first.append(float(found.slice(0,MAPS.size()).reduce(sum))/MAPS.size())
		results.append((powers[0]+powers[1])/2.0);early.append((first[0]+first[1])/2.0)
		print("TALENT_PARITY faction=%d arbre=%d une unité=%.0f deux unités=%.0f moyenne=%.0f dont cartes du début=%.0f" % [faction,tree,powers[0],powers[1],results[tree],early[tree]])
	var gap: float = results.max()/results.min()
	print("TALENT_PARITY faction=%d écart=%.3f" % [faction,gap])
	check(early.min() >= 140.0,"Chaque arbre apporte un gain réel à 51 points (faction %d)" % faction)
	check(gap <= MAX_GAP,"Les trois arbres de la faction %d se valent à 51 points (écart de puissance %.3f, limite %.2f, moyenne d'une et de deux unités de l'arbre)" % [faction,gap,MAX_GAP])

static func allocate(_faction: int, tree: int, points: int) -> Array:
	var ranks: Array = Linked.empty_ranks()
	var priority: Array = [5,7,9,16,18]
	priority.append_array(range(21))
	for step in range(points):
		for local in priority:
			var index: int = Linked.index_for(tree,local)
			if Linked.allocation_error(ranks,index,points,_faction).is_empty():
				ranks[index] += 1
				break
	return ranks

func field_model(field: Variant, faction: int) -> Model:
	if field is String: return Model.new(true,Model.Maps.for_id(field))
	var mission: Dictionary = Catalogue.definition(field)
	var m := Model.new(true,Model.Maps.for_id(str(mission.map_id)))
	m.configure_wave_set(mission.get("wave_set_id","ford"));m.configure_combat_affix(mission.get("combat_affix",{}))
	m.configure_wave_reinforcements(Catalogue.wave_reinforcements(field,faction))
	return m

func wins(field: Variant, faction: int, types: Array, ranks: Array, hp: int) -> bool:
	var m := field_model(field,faction)
	m.enemy_hp_percent = hp
	m.meta_ranks = ranks.duplicate()
	m.select_faction(faction)
	m.rng.seed = 7
	var order := [3,4,2]
	m.buy(order[0],types[0]);m.buy(order[1],types[1])
	for wave in range(1,11):
		if wave == 2: m.upgrade(order[0])
		if wave >= 2 and m.defenders[order[2]].is_empty(): m.buy(order[2],types[2])
		if wave >= 5:
			for slot in order:
				if not m.defenders[slot].is_empty(): m.upgrade(slot,0 if m.defenders[slot].level == 3 else -1)
		m.start();m.advance(10000)
		if m.phase == "defeat": return false
		if m.phase == "bonus": m.choose_bonus(m.bonus_offer[0])
		if wave < 10: m.prepare_next_wave()
	return m.phase == "victory"

## PV ennemis maximaux (en %) que cet arbre, au maximum de points, permet de battre avec cette armée.
func threshold(field: Variant, faction: int, types: Array, ranks: Array) -> int:
	var low := 80
	var high := 700
	if not wins(field,faction,types,ranks,low): return low
	if wins(field,faction,types,ranks,high): return high
	while high-low > 2:
		var middle: int = (low+high)/2
		if wins(field,faction,types,ranks,middle): low = middle
		else: high = middle
	return low
