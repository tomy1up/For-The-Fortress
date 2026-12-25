extends "res://tools/faction_study.gd"
## Marge (PV de forteresse restants, en %, 0 si défaite) des armées de la Horde avec l'arbre du chaman d'avant et d'après la v0.344.
## HARD=0 : Normal, première carte (cible MAJ-79) ; HARD=1 : Héroïque complet, joueur avisé (cible MAJ-117). Mêmes parties que `faction_study.gd`, mais l'ordre d'achat est imposé :
## deux premières unités à l'ouverture (emplacements 3 et 4), troisième dès que possible à partir de la vague 2.
## CONFIGS="arbre:ordre:règles;…" (ordre = types 0 hache, 1 sapeur, 2 chaman ; règles : 2 avant, 3 en vigueur). K : PV ennemis en % de ceux du jeu.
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
					print("G %s %d %s %s %.1f" % [mission_text,seed_value,config,k,margin(int(mission_text),int(p[0]),types,int(p[2]),seed_value,float(k),hard)])
	quit()

func margin(mission: int, tree: int, types: Array, rules: int, seed_value: int, k: float, hard: bool) -> float:
	var faction := 1;var chapter: int = (mission-1)/Catalogue.CHAPTER_SIZE+1
	var catalogue: Dictionary = Catalogue.definition(mission)
	var m = Model.new(true,Model.Maps.for_id(str(catalogue.map_id)))
	m.configure_wave_set(catalogue.get("wave_set_id","ford"))
	m.configure_enemy_hp(Catalogue.faction_hp_percent(mission,faction))
	m.configure_combat_affix(catalogue.get("combat_affix",{}))
	if hard:
		m.enemy_hp_percent = Catalogue.faction_hp_percent(mission,faction,1)
		m.configure_difficulty(1);m.configure_champions(chapter)
	if k != 100.0: m.enemy_hp_percent = int(round(m.enemy_hp_percent*k/100.0))
	m.configure_wave_reinforcements(Catalogue.wave_reinforcements(mission,faction))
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
