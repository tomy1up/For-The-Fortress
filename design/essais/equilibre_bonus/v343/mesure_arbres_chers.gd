extends "res://tools/faction_study.gd"
## Arbres du mage (Alliance, arbre 2) et du chaman (Horde, arbre 1) avec leur unité achetée dès l'ouverture : tous les ordres d'achat où l'unité à 100 or est sur l'emplacement 3 ou 4.
## `faction_study.gd` trie les achats du moins cher au plus cher : l'unité chère y arrive à la vague 2. Normal, première carte. Témoin : l'ordre 0-2-2 doit redonner la composition 022 de `premiere.json`.
## SPEC_B=1 : seconde spécialisation pour l'unité à 100 or.
## Sortie : « O mission faction tirage arbre ordre résultat PV PV_max ».
func _initialize() -> void:
	for key in ["POLICY","SIX","HEROIC"]: OS.set_environment(key,"")
	var mission: int = int(OS.get_environment("MISSION"));var faction: int = int(OS.get_environment("FACTION"))
	var base: int = 3*faction;var tree: int = 2 if faction == 0 else 1
	var expensive: int = 2
	for seed_value in range(int(OS.get_environment("SEED_FROM")),int(OS.get_environment("SEED_TO"))+1):
		for x in range(3):
			for y in range(3):
				if x != expensive and y != expensive: continue
				for z in range(3):
					var o: Dictionary = play_order(mission,faction,tree,[base+x,base+y,base+z],seed_value)
					print("O %d %d %d %d %d%d%d %s %d %d" % [mission,faction,seed_value,tree,x,y,z,o.result,o.hp,o.max])
	quit()

func play_order(mission: int, faction: int, tree: int, types: Array, seed_value: int) -> Dictionary:
	var catalogue: Dictionary = Catalogue.definition(mission)
	var m = Model.new(true,Model.Maps.for_id(str(catalogue.map_id)))
	m.configure_wave_set(catalogue.get("wave_set_id","ford"))
	m.configure_enemy_hp(Catalogue.faction_hp_percent(mission,faction))
	m.configure_combat_affix(catalogue.get("combat_affix",{}))
	m.configure_wave_reinforcements(Catalogue.wave_reinforcements(mission,faction))
	m.meta_ranks = ranks_for(tree,faction,mission)
	m.select_faction(faction)
	m.rng.seed = seed_value
	var slots := [3,4,2]
	if not (m.buy(slots[0],types[0]) and m.buy(slots[1],types[1])): return {"result":"refus","hp":-1,"max":m.max_hp}
	if OS.get_environment("SPEC_B") == "1": _play_waves_b(m,slots,types,base_of(faction)+2)
	else: _play_waves(m,1,slots,types,false)
	return {"result":m.phase,"hp":m.fortress_hp,"max":m.max_hp}

static func base_of(faction: int) -> int: return 3*faction

## SPEC_B=1 : mêmes achats que `_play_waves`, mais l'unité à 100 or prend sa seconde spécialisation.
func _play_waves_b(m, slots: Array, types: Array, expensive: int) -> void:
	for wave in range(1,11):
		if wave == 2: m.upgrade(slots[0])
		if wave >= 2 and m.defenders[slots[2]].is_empty(): m.buy(slots[2],types[2])
		if wave >= 5:
			for slot in slots:
				if m.defenders[slot].is_empty(): continue
				m.upgrade(slot,(1 if int(m.defenders[slot].type) == expensive else 0) if m.defenders[slot].level == 3 else -1)
		if not m.start(): break
		m.advance(10000)
		if m.phase == "defeat": break
		if m.phase == "bonus": m.choose_bonus(int(m.bonus_offer[0]))
		if wave < 10: m.prepare_next_wave()
