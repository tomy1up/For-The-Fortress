extends SceneTree
## Parité des trois arbres d'une faction à 51 points, base commune de `test_talent_parity_alliance.gd` et `test_talent_parity_horde.gd` (une suite par faction, jouées en parallèle).
## Puissance d'un arbre : PV ennemis les plus élevés battus sur trois cartes, moyenne de deux armées, comme dans `design/Equilibrage_arbres_talents_v0168.md` : une seule unité
## améliorée par l'arbre, puis deux. Jusqu'à la v0.343, le test ne jouait que la première et ne voyait pas la faiblesse du chaman, dont le second exemplaire coûte 100 PO
## (`design/Arbres_Horde_campagne_v0343.md`).
const Model = preload("res://scripts/valley_model.gd")
const Linked = preload("res://scripts/meta_talents_linked.gd")
## Armées [faction][arbre] : une unité de l'arbre, achetée à l'ouverture, puis deux.
const ARMIES: Array = [
	[[[0,1,2],[0,1,1]],[[0,1,2],[0,1,1]],[[2,0,1],[2,0,2]]],
	[[[3,4,5],[3,3,5]],[[5,3,4],[5,3,5]],[[4,3,5],[4,4,3]]]]
const MAPS: Array[String] = ["valley_ford","slate_crossing","marsh_basins"]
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
	for tree in range(3):
		var ranks: Array = allocate(faction,tree,51)
		var powers: Array[float] = []
		for types in ARMIES[faction][tree]:
			var total := 0
			for map_id in MAPS: total += threshold(map_id,faction,types,ranks)
			powers.append(float(total)/MAPS.size())
		results.append((powers[0]+powers[1])/2.0)
		print("TALENT_PARITY faction=%d arbre=%d une unité=%.0f deux unités=%.0f moyenne=%.0f" % [faction,tree,powers[0],powers[1],results[tree]])
	var gap: float = results.max()/results.min()
	print("TALENT_PARITY faction=%d écart=%.3f" % [faction,gap])
	check(results.min() >= 140.0,"Chaque arbre apporte un gain réel à 51 points (faction %d)" % faction)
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

func wins(map_id: String, faction: int, types: Array, ranks: Array, hp: int) -> bool:
	var m := Model.new(true,Model.Maps.for_id(map_id))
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
func threshold(map_id: String, faction: int, types: Array, ranks: Array) -> int:
	var low := 80
	var high := 700
	if not wins(map_id,faction,types,ranks,low): return low
	if wins(map_id,faction,types,ranks,high): return high
	while high-low > 2:
		var middle: int = (low+high)/2
		if wins(map_id,faction,types,ranks,middle): low = middle
		else: high = middle
	return low
