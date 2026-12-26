extends "res://tools/faction_study.gd"
## Force des arbres de talents en campagne (v0.343) : PV ennemis les plus élevés battus, en % des PV actuels de la mission, avec l'affixe, les renforts, les talents réels et la première carte de bonus.
## CONFIGS="arbre:ordre:plan:mode;…" ; ordre = types 0 à 2 (deux à l'ouverture, emplacements 3 et 4, puis le troisième, emplacement 2) ; mode : somme de 1 sans talents, 2 sans bonus, 4 sans affixe, 8 sans renforts, 16 avec 51 points, 32 avec 100 % de PV de base.
## Plans de dépense : 0 consigne fixe des études précédentes ; 1 troisième unité puis améliorations dès que l'or le permet ; 2 première unité au niveau 2 d'abord ; 3 comme 1, puis jusqu'à six défenseurs (unités du troisième type) dès que les trois premiers sont au niveau 2.
## Sortie : « S mission faction tirage configuration seuil » ; témoin avec CHECK=1 : « C mission faction tirage configuration résultat PV PV_max » à 100 %.
const EXTRA_SLOTS := [0,1,5]

func _initialize() -> void:
	for key in ["POLICY","SIX","HEROIC"]: OS.set_environment(key,"")
	var faction: int = int(OS.get_environment("FACTION"))
	for mission_text in OS.get_environment("MISSIONS").split(","):
		var mission: int = int(mission_text)
		for seed_value in range(int(OS.get_environment("SEED_FROM")),int(OS.get_environment("SEED_TO"))+1):
			for config in OS.get_environment("CONFIGS").split(";",false):
				var p: PackedStringArray = config.split(":")
				var types: Array = [];for c in p[1]: types.append(3*faction+int(c))
				if OS.get_environment("CHECK") == "1":
					var o: Dictionary = game(mission,faction,int(p[0]),types,int(p[2]),int(p[3]),seed_value,100.0)
					print("C %d %d %d %s %s %d %d" % [mission,faction,seed_value,config,o.result,o.hp,o.max])
				else: print("S %d %d %d %s %.1f" % [mission,faction,seed_value,config,threshold(mission,faction,int(p[0]),types,int(p[2]),int(p[3]),seed_value)])
	quit()

## Encadre le seuil par pas de 20 %, puis coupe en deux jusqu'à 4 % d'écart.
func threshold(mission: int, faction: int, tree: int, types: Array, plan: int, mode: int, seed_value: int) -> float:
	var win := func(k: float) -> bool: return game(mission,faction,tree,types,plan,mode,seed_value,k).result == "victory"
	var low := 100.0;var high := 100.0
	if win.call(100.0):
		while true:
			high = low*1.2
			if high > 500.0: return low
			if not win.call(high): break
			low = high
	else:
		while true:
			low = high/1.2
			if low < 15.0: return low
			if win.call(low): break
			high = low
	while high/low > 1.04:
		var middle: float = sqrt(low*high)
		if win.call(middle): low = middle
		else: high = middle
	return sqrt(low*high)

func game(mission: int, faction: int, tree: int, types: Array, plan: int, mode: int, seed_value: int, percent: float) -> Dictionary:
	var catalogue: Dictionary = Catalogue.definition(mission)
	var m = Model.new(true,Model.Maps.for_id(str(catalogue.map_id)))
	m.configure_wave_set(catalogue.get("wave_set_id","ford"))
	m.configure_enemy_hp(100 if mode & 32 else Catalogue.faction_hp_percent(mission,faction))
	if percent != 100.0: m.enemy_hp_percent = int(round(m.enemy_hp_percent*percent/100.0))
	if not (mode & 4): m.configure_combat_affix(catalogue.get("combat_affix",{}))
	if not (mode & 8): m.configure_wave_reinforcements(Catalogue.wave_reinforcements(mission,faction))
	if not (mode & 1): m.meta_ranks = ranks_for(tree,faction,200 if mode & 16 else mission)
	m.select_faction(faction)
	m.rng.seed = seed_value
	var slots := [3,4,2]
	if not (m.buy(3,types[0]) and m.buy(4,types[1])): return {"result":"refus","hp":-1,"max":m.max_hp}
	for wave in range(1,11):
		if wave >= 2: _spend(m,wave,slots,types,plan)
		if not m.start(): break
		m.advance(10000)
		if m.phase == "defeat": break
		if m.phase == "bonus":
			if mode & 2: m.bonus_offer.clear();m.phase = "finished" # aucun bonus pris
			else: m.choose_bonus(int(m.bonus_offer[0]))
		if wave < 10: m.prepare_next_wave()
	return {"result":m.phase,"hp":m.fortress_hp,"max":m.max_hp}

func _up(m, slot: int) -> bool:
	return not m.defenders[slot].is_empty() and m.upgrade(slot,0 if m.defenders[slot].level == 3 else -1)

func _spend(m, wave: int, slots: Array, types: Array, plan: int) -> void:
	if plan == 0:
		if wave == 2: m.upgrade(slots[0])
		if m.defenders[2].is_empty(): m.buy(2,types[2])
		if wave >= 5:
			for slot in slots: _up(m,slot)
		return
	if plan == 2 and int(m.defenders[3].level) < 2 and not _up(m,3): return # garde l'or pour la première amélioration
	if m.defenders[2].is_empty(): m.buy(2,types[2])
	if plan == 3 and [3,4,2].all(func(slot): return not m.defenders[slot].is_empty() and int(m.defenders[slot].level) >= 2):
		for slot in EXTRA_SLOTS:
			if m.defenders[slot].is_empty() and not m.buy(slot,types[2]): return # garde l'or pour l'unité suivante
			if slot not in slots: slots.append(slot)
	var bought := true
	while bought:
		bought = false
		for slot in slots:
			if _up(m,slot): bought = true
