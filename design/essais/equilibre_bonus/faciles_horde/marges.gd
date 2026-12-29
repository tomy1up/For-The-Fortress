extends "res://tools/faction_study.gd"
## Marge (PV de forteresse restants, en %, 0 si défaite) des armées de la Horde avec l'arbre du chaman d'avant et d'après la v0.344.
## HARD=0 : Normal, première carte (cible MAJ-79) ; HARD=1 : Héroïque complet, joueur avisé (cible MAJ-117). Mêmes parties que `faction_study.gd`, mais l'ordre d'achat est imposé :
## deux premières unités à l'ouverture (emplacements 3 et 4), troisième dès que possible à partir de la vague 2.
## CONFIGS="arbre:ordre:règles;…" (ordre = types 0 hache, 1 sapeur, 2 chaman ; règles : 2 avant, 3 en vigueur). K : PV ennemis en % de ceux du jeu,
## ou « c118 » : coefficient de rééquilibrage de la mission (`REBALANCE_PERCENT`), « c118h190 » : avec son coefficient héroïque.
## Suffixe « r2x5 » : renfort de cinq ennemis du type 2 à trois vagues (vagues de WAVES, intervalles de GAPS), ex. « 100r2x5 » ; « r2x5@3.7.9 » choisit les vagues. Plusieurs renforts : « 100r2x5r6x1 ».
## Configuration « ref » : partie témoin de la mission dans les suites de campagne (armée de référence, tirage fixe, choix de bonus de la suite) ; la « marge » est alors le nombre de PV restants (0 si défaite).
## Sortie : « G mission tirage configuration k marge ».
const WAVES: Dictionary = {0:[3,5,7],1:[3,5,7],2:[3,5,7],3:[4,6,8],4:[4,6,8],5:[5,7,9],6:[5,7,9]}
const GAPS: Dictionary = {0:0.4,1:0.8,2:0.6,3:2.0,4:1.5,5:3.0,6:3.0}
## Unités de boutique dans l'ordre d'achat, une seule par mission : « 1:b2b:4 » = deux Brûleurs de cendres et un chaman.
const SHOP: Dictionary = {"t":8,"j":17,"l":18,"p":20,"b":21,"c":26,"d":27,"m":33}
func _initialize() -> void:
	OS.set_environment("POLICY","") # SIX=1 : jusqu'à six défenseurs (`faction_study.gd`)
	var hard: bool = OS.get_environment("HARD") == "1"
	if hard: OS.set_environment("POLICY","refwise")
	for mission_text in OS.get_environment("MISSIONS").split(","):
		for seed_value in range(int(OS.get_environment("SEED_FROM")),int(OS.get_environment("SEED_TO"))+1):
			for k in OS.get_environment("K").split(","):
				for config in OS.get_environment("CONFIGS").split(";",false):
					if config == "ref":
						print("G %s %d ref %s %.1f" % [mission_text,seed_value,k,witness(int(mission_text),k)]);continue
					var p: PackedStringArray = config.split(":")
					var types: Array = [];for c in p[1]: types.append(SHOP[c] if SHOP.has(c) else 3+int(c))
					print("G %s %d %s %s %.1f" % [mission_text,seed_value,config,k,margin(int(mission_text),int(p[0]),types,int(p[2]),seed_value,k,hard)])
	quit()

func margin(mission: int, tree: int, types: Array, rules: int, seed_value: int, setting: String, hard: bool) -> float:
	var m = prepared(mission,setting,hard)
	m.talent_rules = rules
	m.meta_ranks = ranks_for(tree,1,Catalogue.INFINITE_REQUIREMENT+1 if hard else mission)
	for type in types:
		if type > 5 and not m.configure_auxiliary(type): push_error("Unité de boutique refusée : %d" % type)
	m.select_faction(1);m.rng.seed = seed_value
	var slots := [3,4,2]
	if not (m.buy(3,types[0]) and m.buy(4,types[1])): return -1.0
	_play_waves(m,1,slots,types,false)
	return 100.0*m.fortress_hp/m.max_hp if m.phase == "victory" else 0.0

func prepared(mission: int, setting: String, hard: bool):
	var parts: PackedStringArray = setting.split("r");var k: String = parts[0]
	var faction := 1;var chapter: int = (mission-1)/Catalogue.CHAPTER_SIZE+1
	var catalogue: Dictionary = Catalogue.definition(mission)
	var m = Model.new(true,Model.Maps.for_id(str(catalogue.map_id)))
	m.configure_wave_set(catalogue.get("wave_set_id","ford"))
	m.configure_enemy_hp(Catalogue.faction_hp_percent(mission,faction))
	m.configure_combat_affix(catalogue.get("combat_affix",{}))
	if hard:
		m.enemy_hp_percent = Catalogue.faction_hp_percent(mission,faction,1)
		m.configure_difficulty(1);m.configure_champions(chapter)
	if k.begins_with("c"): m.enemy_hp_percent = hp_with(mission,k.substr(1).split("h"),hard)
	elif k != "100": m.enemy_hp_percent = int(round(m.enemy_hp_percent*float(k)/100.0))
	var extra: Array = [] if OS.get_environment("BARE") == "1" else Catalogue.wave_reinforcements(mission,faction) # BARE=1 : sans les renforts du catalogue
	for part in parts.slice(1):
		var type := int(part.split("x")[0]);var tail: PackedStringArray = part.split("x")[1].split("@")
		var waves: Array = WAVES[type] if tail.size() == 1 else Array(tail[1].split(".")).map(func(w): return int(w))
		for wave in waves: extra.append([wave,type,int(tail[0]),GAPS[type]])
	if not m.configure_wave_reinforcements(extra): push_error("Renfort refusé : "+setting)
	if hard:
		m.configure_heroic_bonuses(chapter)
		m.configure_recalled_affix(Catalogue.recalled_affix(mission,1));m.configure_recalled_attackers(Catalogue.recalled_attackers(mission,1))
	return m

## Même partie que la suite de campagne de la mission : `test_chapter_one` (4 à 10), `test_slate_campaign` (21 à 30), `test_headwinds` (36 et 37), suites de chapitre ensuite.
## Missions 11 à 20 : aucune suite ne les joue, l'armée de référence sert de témoin quand même.
func witness(mission: int, setting: String) -> float:
	var m = prepared(mission,setting,false)
	var types: Array = Reference.types(1,mission);var slots: Array = [3,4,2]
	if mission <= 10:
		m.enemy_hp_percent = int(Catalogue.definition(mission).hp_percent)
		var ranks: Array = Talents.empty_ranks();ranks[0] = (mission-1)*51/100;m.meta_ranks = ranks
		m.select_faction(1);m.rng.seed = 42
		types = [0,1,2] if m.enemy_hp_percent in [104,107,108] else [0,2,1];slots = [0,1,2]
		m.buy(0,3+types[0]);m.buy(1,3+types[1])
		for wave in range(1,11):
			if wave == 2: m.upgrade(0)
			if wave >= 4 and m.defenders[2].is_empty(): m.buy(2,3+types[2])
			if wave >= 5:
				for slot in slots:
					if not m.defenders[slot].is_empty(): m.upgrade(slot,0 if m.defenders[slot].level == 3 else -1)
			m.start();m.advance(300)
			if m.phase == "defeat": break
			if m.phase == "bonus": m.choose_bonus(m.bonus_offer[0])
			if wave < 10: m.prepare_next_wave()
		return float(m.fortress_hp) if m.phase == "victory" else 0.0
	var plain: bool = mission in [36,37]
	if plain: types = [4,4,3]
	if mission == 37: slots = [4,3,2]
	if mission in range(71,81): slots = [4,2,3] # ordre de `test_eruption_chapter`
	var tree: int = 2 if plain else int(Talents.coordinates(Reference.first_talent(1,mission)).x)
	var ranks: Array = ranks_for(tree,1,mission)
	if mission in range(21,31) or plain:
		var points: int = Talents.spent(ranks);ranks = Talents.empty_ranks()
		if plain:
			var first: int = Talents.index_for(tree,0)
			for index in [first,first,first,first,first,Talents.index_for(tree,1)]: ranks[index] += 1
			while Talents.spent(ranks) < points:
				var done := false
				for local in range(21):
					if Talents.allocation_error(ranks,Talents.index_for(tree,local),points,1).is_empty():
						ranks[Talents.index_for(tree,local)] += 1;done = true;break
				if not done: break
		else:
			for index in [0,0,0,0,0,1,1,1,2,2,2,3,5,5].slice(0,points): ranks[index] += 1
	m.meta_ranks = ranks;m.select_faction(1);m.rng.seed = 7
	m.buy(slots[0],types[0]);m.buy(slots[1],types[1])
	for wave in range(1,11):
		if wave == 2: m.upgrade(slots[0])
		if wave >= 2 and m.defenders[slots[2]].is_empty(): m.buy(slots[2],types[2])
		if wave >= 5:
			for slot in slots:
				if not m.defenders[slot].is_empty(): m.upgrade(slot,0 if m.defenders[slot].level == 3 else -1)
		if not m.start(): break
		m.advance(10000)
		if m.phase == "defeat": break
		if m.phase == "bonus" and plain: m.choose_bonus(Model.reference_bonus(m.bonus_offer))
		elif m.phase == "bonus": Reference.choose_bonus(m)
		if wave < 10: m.prepare_next_wave()
	return float(m.fortress_hp) if m.phase == "victory" else 0.0

## Même calcul que `Catalogue.faction_hp_percent` pour la Horde, avec d'autres coefficients.
func hp_with(mission: int, c: PackedStringArray, hard: bool) -> int:
	var base := float(Catalogue.definition(mission).get("hp_percent",Catalogue.hp_percent_for(mission)))
	if mission == Catalogue.HORDE_FINALE_MISSION: base = float(int(round(base*Catalogue.HORDE_FINALE_FACTOR)))
	elif mission >= Catalogue.HORDE_HP_FROM: base = float(int(round(base*Catalogue.HORDE_HP_FACTOR)))
	var normal := int(round(base*float(c[0])/100.0))
	return clampi(int(round(normal*float(c[1])/100.0)),100,800) if hard else normal
