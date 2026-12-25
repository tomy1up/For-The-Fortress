extends "res://tools/faction_study.gd"
## Marge (PV de forteresse restants, en %, 0 si défaite) des armées de la Horde avec l'arbre du chaman d'avant et d'après la v0.344.
## HARD=0 : Normal, première carte (cible MAJ-79) ; HARD=1 : Héroïque complet, joueur avisé (cible MAJ-117). Mêmes parties que `faction_study.gd`, mais l'ordre d'achat est imposé :
## deux premières unités à l'ouverture (emplacements 3 et 4), troisième dès que possible à partir de la vague 2.
## CONFIGS="arbre:ordre:règles;…" (ordre = types 0 hache, 1 sapeur, 2 chaman ; règles : 2 avant, 3 en vigueur). K : PV ennemis en % de ceux du jeu,
## ou « c118 » : coefficient de rééquilibrage de la mission (`REBALANCE_PERCENT`), « c118h190 » : avec son coefficient héroïque.
## Suffixe « r2x5 » : renfort de cinq ennemis du type 2 à trois vagues (types 2, 4 et 6, vagues et intervalles de la v0.252), ex. « 100r2x5 ».
## Sortie : « G mission tirage configuration k marge ».
func _initialize() -> void:
	for key in ["POLICY","SIX"]: OS.set_environment(key,"")
	var hard: bool = OS.get_environment("HARD") == "1"
	if hard: OS.set_environment("POLICY","refwise")
	for mission_text in OS.get_environment("MISSIONS").split(","):
		for seed_value in range(int(OS.get_environment("SEED_FROM")),int(OS.get_environment("SEED_TO"))+1):
			for k in OS.get_environment("K").split(","):
				for config in OS.get_environment("CONFIGS").split(";",false):
					var p: PackedStringArray = config.split(":")
					var types: Array = [];for c in p[1]: types.append(3+int(c))
					print("G %s %d %s %s %.1f" % [mission_text,seed_value,config,k,margin(int(mission_text),int(p[0]),types,int(p[2]),seed_value,k,hard)])
	quit()

func margin(mission: int, tree: int, types: Array, rules: int, seed_value: int, setting: String, hard: bool) -> float:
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
	var extra: Array = Catalogue.wave_reinforcements(mission,faction)
	if parts.size() > 1:
		var type := int(parts[1].split("x")[0])
		for wave in {2:[3,5,7],4:[4,6,8],6:[5,7,9]}[type]: extra.append([wave,type,int(parts[1].split("x")[1]),{2:0.6,4:1.5,6:3.0}[type]])
	m.configure_wave_reinforcements(extra)
	if hard:
		m.configure_heroic_bonuses(chapter)
		m.configure_recalled_affix(Catalogue.recalled_affix(mission,1));m.configure_recalled_attackers(Catalogue.recalled_attackers(mission,1))
	m.talent_rules = rules
	m.meta_ranks = ranks_for(tree,faction,Catalogue.INFINITE_REQUIREMENT+1 if hard else mission)
	m.select_faction(faction);m.rng.seed = seed_value
	var slots := [3,4,2]
	if not (m.buy(3,types[0]) and m.buy(4,types[1])): return -1.0
	_play_waves(m,1,slots,types,false)
	return 100.0*m.fortress_hp/m.max_hp if m.phase == "victory" else 0.0

## Même calcul que `Catalogue.faction_hp_percent` pour la Horde, avec d'autres coefficients.
func hp_with(mission: int, c: PackedStringArray, hard: bool) -> int:
	var base := float(Catalogue.definition(mission).get("hp_percent",Catalogue.hp_percent_for(mission)))
	if mission == Catalogue.HORDE_FINALE_MISSION: base = float(int(round(base*Catalogue.HORDE_FINALE_FACTOR)))
	elif mission >= Catalogue.HORDE_HP_FROM: base = float(int(round(base*Catalogue.HORDE_HP_FACTOR)))
	var normal := int(round(base*float(c[0])/100.0))
	return clampi(int(round(normal*float(c[1])/100.0)),100,800) if hard else normal
