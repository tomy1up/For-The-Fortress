extends "res://tools/faction_study.gd"
## Marge des missions au champ de bataille propre : PV de forteresse restants (en %, 0 si défaite), pour les deux camps. Mêmes parties que `faction_study.gd` (trois unités,
## achats et améliorations fixes, première carte en Normal, joueur avisé en Héroïque), sur les emplacements donnés : ils changent d'une carte à l'autre.
## JOBS="mission:camp:arbre:unités:emplacements:réglage;…" (unités et emplacements : chiffres, dans l'ordre d'achat), SEED_FROM, SEED_TO, HARD=1 pour l'Héroïque.
## Réglage : « = » pour celui du catalogue, sinon PV ennemis en %, puis « r2x5@3.7.9 » pour cinq ennemis du type 2 aux vagues 3, 7 et 9 (à la place des renforts du catalogue).
## FILL=1 : ensuite un défenseur de plus aux vagues 3, 5 et 7, jusqu'à remplir la carte. Sortie : « U mission camp arbre unités emplacements réglage tirage marge vague ».
const GAPS: Dictionary = {0:0.4,1:0.8,2:0.6,3:2.0,4:1.5,5:3.0,6:3.0}

func _initialize() -> void:
	var hard: bool = OS.get_environment("HARD") == "1"
	OS.set_environment("POLICY","refwise" if hard else "")
	OS.set_environment("SIX",OS.get_environment("FILL"))
	for job in OS.get_environment("JOBS").split(";",false):
		var p: PackedStringArray = job.split(":")
		for seed_value in range(int(OS.get_environment("SEED_FROM")),int(OS.get_environment("SEED_TO"))+1):
			var m = prepared(int(p[0]),int(p[1]),int(p[2]),p[5],hard)
			m.rng.seed = seed_value
			var types: Array = Array(p[3].split("")).map(func(c: String) -> int: return int(p[1])*3+int(c))
			var slots: Array = Array(p[4].split("")).map(func(c: String) -> int: return int(c))
			if not (m.buy(slots[0],types[0]) and m.buy(slots[1],types[1])): push_error("Achat refusé : "+job);continue
			_play_waves(m,1,slots,types,false)
			print("U %s %d %.1f %d" % [" ".join(p),seed_value,100.0*m.fortress_hp/m.max_hp if m.phase == "victory" else 0.0,m.wave])
	quit()

func prepared(mission: int, faction: int, tree: int, setting: String, hard: bool):
	var chapter: int = (mission-1)/Catalogue.CHAPTER_SIZE+1
	var catalogue: Dictionary = Catalogue.definition(mission)
	var m = Model.new(true,Model.Maps.for_id(str(catalogue.map_id)))
	m.configure_wave_set(catalogue.get("wave_set_id","ford"))
	m.configure_enemy_hp(Catalogue.faction_hp_percent(mission,faction))
	m.configure_combat_affix(catalogue.get("combat_affix",{}))
	if hard:
		m.enemy_hp_percent = Catalogue.faction_hp_percent(mission,faction,1)
		m.configure_difficulty(1);m.configure_champions(chapter)
	var extra: Array = Catalogue.wave_reinforcements(mission,faction)
	if setting != "=":
		extra = []
		var parts: PackedStringArray = setting.split("r")
		m.enemy_hp_percent = int(parts[0])
		for part in parts.slice(1):
			var group: PackedStringArray = part.split("@")[0].split("x")
			for wave in part.split("@")[1].split("."): extra.append([int(wave),int(group[0]),int(group[1]),GAPS[int(group[0])]])
	if not m.configure_wave_reinforcements(extra): push_error("Renfort refusé : "+setting)
	if hard:
		m.configure_heroic_bonuses(chapter)
		m.configure_recalled_affix(Catalogue.recalled_affix(mission,1));m.configure_recalled_attackers(Catalogue.recalled_attackers(mission,1))
	m.meta_ranks = ranks_for(tree,faction,Catalogue.INFINITE_REQUIREMENT+1 if hard else mission)
	m.select_faction(faction)
	return m
