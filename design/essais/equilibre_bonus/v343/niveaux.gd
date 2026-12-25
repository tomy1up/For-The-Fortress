extends "res://tools/faction_study.gd"
## Niveaux atteints et or disponible au départ de chaque vague, pour l'armée la plus solide de chaque arbre (première carte, tirages 1 à 6). Sert à savoir si l'unité à 100 or atteint sa spécialisation (niveau 4).
## Sortie : « L mission faction arbre ordre tirage vague niveaux(emplacements 3,4,2) or PV » puis « F … résultat vague PV or_restant ».
func _initialize() -> void:
	for key in ["POLICY","SIX","HEROIC"]: OS.set_environment(key,"")
	var mission: int = int(OS.get_environment("MISSION"))
	for spec in [[0,0,[0,1,1]],[0,1,[0,1,1]],[0,2,[2,0,0]],[1,0,[3,3,4]],[1,1,[5,3,3]],[1,2,[4,4,5]]]:
		for seed_value in range(1,7): trace(mission,spec[0],spec[1],spec[2],seed_value)
	quit()

func trace(mission: int, faction: int, tree: int, types: Array, seed_value: int) -> void:
	var catalogue: Dictionary = Catalogue.definition(mission)
	var m = Model.new(true,Model.Maps.for_id(str(catalogue.map_id)))
	m.configure_wave_set(catalogue.get("wave_set_id","ford"));m.configure_enemy_hp(Catalogue.faction_hp_percent(mission,faction));m.configure_combat_affix(catalogue.get("combat_affix",{}))
	m.configure_wave_reinforcements(Catalogue.wave_reinforcements(mission,faction));m.meta_ranks = ranks_for(tree,faction,mission);m.select_faction(faction);m.rng.seed = seed_value
	var slots := [3,4,2];var order: String = "%d%d%d" % types
	if not (m.buy(3,types[0]) and m.buy(4,types[1])): print("REFUS ",order);return
	for wave in range(1,11):
		if wave == 2: m.upgrade(slots[0])
		if wave >= 2 and m.defenders[slots[2]].is_empty(): m.buy(slots[2],types[2])
		if wave >= 5:
			for slot in slots:
				if not m.defenders[slot].is_empty(): m.upgrade(slot,0 if m.defenders[slot].level == 3 else -1)
		var levels: Array = slots.map(func(s): return 0 if m.defenders[s].is_empty() else int(m.defenders[s].level))
		print("L %d %d %d %s %d %d %d,%d,%d %d %d" % [mission,faction,tree,order,seed_value,wave,levels[0],levels[1],levels[2],m.gold,m.fortress_hp])
		if not m.start(): break
		m.advance(10000)
		if m.phase == "defeat": break
		if m.phase == "bonus": m.choose_bonus(int(m.bonus_offer[0]))
		if wave < 10: m.prepare_next_wave()
	print("F %d %d %d %s %d %s %d %d %d" % [mission,faction,tree,order,seed_value,m.phase,m.wave,m.fortress_hp,m.gold])
