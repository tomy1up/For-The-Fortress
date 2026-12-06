extends SceneTree
## PV entiers (v0.303). Décision du porteur du 5 décembre 2026 (maquette corrigée de Codex, `Visuels_PV_Entiers.md`), branchement demandé
## le 6 décembre : « on garde cette valeur mais on affiche 57, les calculs ne changent pas, seule la restitution ».
## Tout nombre de PV montré au joueur est arrondi à l'entier le plus proche ; un ennemi vivant montre au moins 1 PV ; une contribution
## arrondie à zéro montre 0. Jauges, données de partie, rapport de rejeu (JSON) et calculs gardent leur précision.
const Main = preload("res://scripts/main.gd")
const Model = preload("res://scripts/valley_model.gd")
const Report = preload("res://scripts/run_report.gd")
const Catalogue = preload("res://scripts/campaign_catalogue.gd")
const MapView = preload("res://scripts/valley_view.gd")
var checks: int = 0
var failures: int = 0
var breaths: int = 0
var reached: Dictionary = {}

## Valeur brute → texte attendu, écrits tels quels pour qu'un arrondi modifié par erreur soit vu.
const WHOLE_CASES: Array = [[56.9,"57"],[56.5,"57"],[56.49,"56"],[56.1,"56"],[40.4,"40"],[40.8,"41"],[16.4,"16"],[0.2,"1"],[0.5,"1"],[0.0001,"1"],
	[1.0,"1"],[0.0,"0"],[-0.3,"0"],[-2.6,"0"],[600.0,"600"],[606.06,"606"],[1234.5,"1235"]]
const AMOUNT_CASES: Array = [[56.9,"57"],[56.5,"57"],[56.49,"56"],[12.5,"13"],[0.2,"0"],[0.49,"0"],[0.5,"1"],[0.0,"0"],[-0.4,"0"],[-3.0,"0"],[600.0,"600"],[1234.5,"1235"]]
## Missions de campagne prises en exemple pour la prévision (PV ennemis réels de chaque faction et difficulté).
const MISSIONS: Array[int] = [1,2,3,9,26,71,113,150,177,200]

func check(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("ÉCHEC : "+text)

func _initialize() -> void: call_deferred("run")

func breathe(every: int = 10) -> void:
	breaths += 1
	if breaths%every == 0: await process_frame

## Règle attendue, réécrite ici sans passer par le jeu.
func whole(value: float) -> String:
	return str(maxi(1,roundi(value))) if value > 0.0 else "0"

func amount(value: float) -> String:
	return str(maxi(0,roundi(value)))

func see(name: String) -> void:
	reached[name] = reached.get(name,0)+1

func kind(value: float) -> String:
	if value > 0.0 and value < 0.5: return "au moins 1"
	if is_equal_approx(value,roundf(value)): return "entier exact"
	return "arrondi supérieur" if roundf(value) > value else "arrondi inférieur"

func run() -> void:
	root.size = Vector2i(1280,800)
	verify_rule()
	await verify_forecast()
	await verify_inspection()
	verify_summary()
	verify_boss_texts()
	verify_report()
	for name in ["règle","prévision","inspection","boss en combat","bilan","médaillon du boss","issue du boss","rapport lisible","données intactes",
			"au moins 1","arrondi supérieur","arrondi inférieur","entier exact","total brut","contribution nulle"]:
		check(reached.has(name),"Cas couvert : %s" % name)
	print("Cas rencontrés : ",reached)
	print("HP_V303_TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)

func game(number: int, faction: int, difficulty: int = 0) -> Node:
	var d: Dictionary = Catalogue.definition(number);var s = Main.new()
	s.model = Model.new(true,Model.Maps.for_id(str(d.map_id)));s.mission_definition = {}
	s.model.configure_wave_set(d.get("wave_set_id",""));s.model.configure_combat_affix(d.get("combat_affix",{}))
	s.model.configure_wave_reinforcements(Catalogue.wave_reinforcements(number,faction))
	s.model.configure_enemy_hp(Catalogue.faction_hp_percent(number,faction,difficulty))
	if difficulty == 1:
		s.model.configure_difficulty(1);s.model.configure_heroic_unit(true)
		s.model.configure_recalled_affix(Catalogue.recalled_affix(number,1));s.model.configure_recalled_attackers(Catalogue.recalled_attackers(number,1))
	root.add_child(s);s.set_process(false);s._choose_faction(faction)
	return s

# ---------------------------------------------------------------- règle d'arrondi
func verify_rule() -> void:
	for case in WHOLE_CASES:
		check(Report.whole_hp(case[0]) == case[1],"PV de %s affichés « %s » (obtenu « %s »)" % [case[0],case[1],Report.whole_hp(case[0])])
		check(whole(case[0]) == case[1],"Règle du test : %s → %s" % [case[0],case[1]])
	for case in AMOUNT_CASES:
		check(Report.whole_amount(case[0]) == case[1],"Contribution de %s affichée « %s » (obtenu « %s »)" % [case[0],case[1],Report.whole_amount(case[0])])
		check(amount(case[0]) == case[1],"Règle du test : contribution %s → %s" % [case[0],case[1]])
	# Les secondes du rapport gardent leurs deux décimales : seuls les PV changent de format.
	check(Report._hp(12.25) == "12,25" and Report._hp(3.5) == "3,50","Secondes du rapport toujours à deux décimales")
	see("règle")

# ---------------------------------------------------------------- prévision de vague
func verify_forecast() -> void:
	for number in MISSIONS:
		for faction in range(2):
			for difficulty in [0,1]:
				await breathe(4)
				var s = game(number,faction,difficulty)
				var m = s.model
				var percent: int = m.enemy_hp_percent
				check(percent == Catalogue.faction_hp_percent(number,faction,difficulty),"Mission %d, faction %d : PV ennemis réglés (%d %%)" % [number,faction,percent])
				for wave in [1,4,7,10]:
					m.wave = wave;m.phase = "preparation";m.spawn_schedule = Model.Campaign.schedule(wave,m.wave_set_id,m.extra_groups())
					var data: String = JSON.stringify(Report.build(m))
					s._update_wave_forecast(Vector2.ZERO)
					var tag: String = "Mission %d, faction %d, %s, vague %d" % [number,faction,"Héroïque" if difficulty == 1 else "Normal",wave]
					check(JSON.stringify(Report.build(m)) == data,"%s : la prévision ne modifie pas la partie" % tag)
					var groups: Array = s.forecast_data.groups
					check(not groups.is_empty(),"%s : groupes prévus" % tag)
					for index in range(groups.size()):
						var group: Dictionary = groups[index]
						var hp: Label = s.forecast_details[index]
						check(is_equal_approx(float(group.hp),Model.scaled_enemy_hp(int(group.type),percent)),"%s, groupe %d : PV prévus gardés bruts (%s)" % [tag,index+1,group.hp])
						check(hp.text == whole(group.hp)+" PV" and not hp.text.contains(","),"%s, groupe %d : « %s » pour %s PV" % [tag,index+1,hp.text,group.hp])
						check(s.forecast_rows[index].tooltip_text.contains("\n%s PV par ennemi\n" % whole(group.hp)),"%s, groupe %d : infobulle en PV entiers" % [tag,index+1])
						var width: float = hp.get_theme_font("font").get_string_size(hp.text,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x
						var tower: float = 50.0+maxf(Main.FORECAST_THREAT_X,20.0+width+6.0)
						check(s.forecast_icons[index][1].position.x == tower and s.forecast_threats[index].position.x == tower+20.0,"%s, groupe %d : menace placée d'après le texte arrondi" % [tag,index+1])
						see(kind(group.hp))
				see("prévision")
				s.free()

# ---------------------------------------------------------------- inspection et panneau du boss
func verify_inspection() -> void:
	for faction in range(2):
		for percent in [100,101,137]:
			var s = game(26,faction);s.model.enemy_hp_percent = percent
			s.model.phase = "combat";s.model.active = true
			for profile in range(19):
				for share in [1.0,0.4137,0.0123,-1.0,-2.0]:
					await breathe(12)
					var enemy: Dictionary = Model.make_enemy(500+profile,profile,0.0)
					if enemy.is_empty(): continue
					enemy.max_hp = Model.scaled_enemy_hp(profile,percent)
					enemy.hp = 0.2 if share == -1.0 else minf(16.4,enemy.max_hp) if share == -2.0 else enemy.max_hp*share
					enemy.distance = 12.0
					if not s.model.routes.is_empty(): enemy.route_id = s.model.routes[profile%s.model.routes.size()].id
					s.model.enemies.assign([enemy])
					var raw: Array = [enemy.hp,enemy.max_hp]
					var data: String = JSON.stringify(Report.build(s.model))
					var event := InputEventMouseMotion.new();event.position = s.map_view.get_global_transform()*MapView.enemy_bounds(enemy,faction,s.model.enemy_route_points(enemy),s.model.enemy_route_length(enemy)).get_center()
					s._input(event);s._update_interface()
					var tag: String = "Faction %d, PV à %d %%, profil %d, %s / %s PV" % [faction,percent,profile,enemy.hp,enemy.max_hp]
					if not s.enemy_inspector.visible:
						check(false,"%s : inspection ouverte" % tag);continue
					var expected: String = "%s / %s" % [whole(enemy.hp),whole(enemy.max_hp)]
					check(s.enemy_health.text == expected+" PV" and not s.enemy_health.text.contains(","),"%s : « %s » (obtenu « %s »)" % [tag,expected,s.enemy_health.text])
					check(s._enemy_health_text(enemy) == "PV : "+expected,"%s : même format pour le panneau du boss" % tag)
					check(s.enemy_health_bar.value == enemy.hp and s.enemy_health_bar.max_value == enemy.max_hp,"%s : jauge aux valeurs brutes" % tag)
					check([enemy.hp,enemy.max_hp] == raw and JSON.stringify(Report.build(s.model)) == data,"%s : PV de l'ennemi inchangés par l'affichage" % tag)
					if share == -2.0 and percent == 100 and enemy.max_hp > 16.4:
						check(s.enemy_health.text.begins_with("16 / "),"%s : 16,4 PV s'affichent 16 (arrondi au plus proche, plus au-dessus)" % tag)
					if profile == 7:
						check(s.boss_panel.visible and s.boss_health.text == "PV : "+expected and s.boss_bar.value == enemy.hp and s.boss_bar.max_value == enemy.max_hp,"%s : panneau du boss en PV entiers, jauge brute" % tag)
						see("boss en combat")
					see(kind(enemy.hp));see("inspection");see("données intactes")
			s.free()

# ---------------------------------------------------------------- bilan
func first_type(families: Array) -> int:
	for type in range(Model.ROSTER.size()):
		if Model.family(type) in families: return type
	return -1

func verify_summary() -> void:
	var plain: int = first_type([0,1]);var blast: int = first_type([2,3,4]);var curse: int = first_type([5])
	check(plain >= 0 and blast >= 0 and curse >= 0,"Unités de chaque famille trouvées (%d, %d, %d)" % [plain,blast,curse])
	# [type, direct, secondaire, malédiction, boss] : un total s'arrondit depuis sa valeur brute, pas depuis ses parts arrondies.
	var cases: Array = [[plain,56.9,0.0,0.0,30.49],[blast,0.4,0.4,0.0,0.2],[curse,12.5,0.0,0.2,0.0],[plain,0.0,0.0,0.0,0.0],[blast,100.25,49.5,0.0,99.5]]
	var s = game(1,0)
	var units: Array = []
	for index in range(cases.size()):
		var case: Array = cases[index]
		units.append({"instance_id":index+1,"type":case[0],"level":1,"branch":0,"paid":50,"attacks":3+index,"secondary_hits":2 if case[2] > 0.0 else 0,"curse_ticks":1 if case[3] > 0.0 else 0,
			"direct_hp":case[1],"secondary_hp":case[2],"curse_hp":case[3],"boss_hp":case[4]})
	s.model.wave_history.assign([{"wave":1,"performance":units}])
	s._populate_performance()
	var rows: Array = s.performance_list.get_children()
	check(rows.size() == cases.size(),"Bilan : une ligne par défenseur")
	for index in range(mini(rows.size(),cases.size())):
		var case: Array = cases[index];var data: Dictionary = s.performance_rows[index]
		var cells: Array = rows[index].get_children().filter(func(c): return c is Label)
		var total: float = case[1]+case[2]+case[3]
		var tag: String = "Bilan, ligne %d (%s + %s + %s PV, boss %s)" % [index+1,case[1],case[2],case[3],case[4]]
		check(cells[3].text == amount(total) and cells[4].text == amount(case[4]),"%s : « %s » retirés dont « %s » au boss (obtenu « %s », « %s »)" % [tag,amount(total),amount(case[4]),cells[3].text,cells[4].text])
		check(data.direct_hp == case[1] and data.secondary_hp == case[2] and data.curse_hp == case[3] and data.boss_hp == case[4],"%s : contributions gardées brutes" % tag)
		var tip: String = rows[index].tooltip_text
		check(tip.contains("Attaques principales : %d · %s PV retirés" % [3+index,amount(case[1])]),"%s : coups directs en PV entiers" % tag)
		if Model.family(case[0]) in [2,3,4]: check(tip.contains(" impacts · %s PV retirés" % amount(case[2])),"%s : rebonds ou explosions en PV entiers" % tag)
		if Model.family(case[0]) == 5: check(tip.contains("Malédiction : 1 déclenchements · %s PV retirés" % amount(case[3])),"%s : malédiction en PV entiers" % tag)
		check(not tip.split("\nNiveau")[0].contains(","),"%s : aucune décimale dans le détail" % tag)
		if amount(total) != str(int(amount(case[1]))+int(amount(case[2]))+int(amount(case[3]))): see("total brut")
		if case[4] > 0.0 and amount(case[4]) == "0": see("contribution nulle")
	see("bilan")
	# Médaillon du boss au bilan : PV restants et maximum au même format que l'inspection.
	for case in [[{"status":"escaped","remaining_hp":56.9,"max_hp":606.06},"57 / 606 PV"],[{"status":"present","remaining_hp":0.2,"max_hp":600.0},"1 / 600 PV"],
			[{"status":"present","remaining_hp":16.4,"max_hp":40.4},"16 / 40 PV"],[{"status":"escaped","remaining_hp":0.0,"max_hp":600.0},"0 / 600 PV"]]:
		var result: Dictionary = case[0].duplicate();result.name = "Essai"
		s._fill_summary_boss(result)
		check(s.summary_boss_hp.visible and s.summary_boss_hp.text == case[1],"Médaillon du boss : %s → « %s » (obtenu « %s »)" % [case[0],case[1],s.summary_boss_hp.text])
		see("médaillon du boss")
	s.free()

# ---------------------------------------------------------------- texte de l'issue du boss
func verify_boss_texts() -> void:
	var cases: Array = [
		[{"status":"killed","resolved_seconds":12.25,"duration_seconds":3.5,"removed_hp":605.5,"max_hp":605.5},"Boss final éliminé à 12,25 s de la vague.\n3,50 s après son apparition.\nPV retirés : 606 / 606."],
		[{"status":"escaped","resolved_seconds":40.75,"remaining_hp":56.9,"max_hp":606.06},"Le boss a atteint la forteresse à 40,75 s de la vague.\nIl lui restait 57 / 606 PV."],
		[{"status":"present","phase":"combat","remaining_hp":0.2,"max_hp":600.0,"observed_seconds":7.25},"Boss actuellement en chemin.\nPV restants : 1 / 600.\nObservation à 7,25 s de la vague."],
		[{"status":"present","phase":"defeat","remaining_hp":300.5,"max_hp":600.0,"observed_seconds":80.5},"Boss encore en chemin à la fin de la partie.\nPV restants : 301 / 600.\nObservation à 80,50 s de la vague."]]
	for case in cases:
		var raw: String = JSON.stringify(case[0])
		check(Report.boss_description(case[0]) == case[1],"Issue du boss « %s » (obtenu « %s »)" % [case[1].replace("\n"," / "),Report.boss_description(case[0]).replace("\n"," / ")])
		check(JSON.stringify(case[0]) == raw,"Relevé du boss inchangé par le texte")
		see("issue du boss")

# ---------------------------------------------------------------- rapport lisible et rapport de rejeu
func verify_report() -> void:
	for faction in range(2):
		var m = Model.new();m.configure_enemy_hp(137);m.select_faction(faction);m.rng.seed = 9223372036854775000
		m.buy(0,faction*3);m.buy(1,faction*3+1)
		for wave in range(1,11):
			if wave >= 3 and m.defenders[2].is_empty(): m.buy(2,faction*3+2)
			if wave >= 5:
				for slot in [0,1,2]: m.upgrade(slot,0 if m.defenders[slot].level == 3 else -1)
			m.start();m.advance(1000)
			if m.phase in ["victory","defeat"]: break
			if m.phase == "bonus": m.choose_bonus(m.bonus_offer[0])
			m.prepare_next_wave()
		var report: Dictionary = Report.build(m)
		var raw: String = JSON.stringify(report)
		var text: String = Report.markdown(report)
		check(JSON.stringify(report) == raw,"Faction %d : le rapport lisible ne modifie pas le rapport de rejeu" % faction)
		var fractional: bool = false
		for row in report.performance:
			var line: String = "| %s (#%d) | E%d | %s | %d | %s | %s | %s | %s | %s |" % [row.name,row.instance_id,row.slot+1,str(row.waves),row.attacks,amount(row.direct_hp),amount(row.secondary_hp),amount(row.curse_hp),amount(row.boss_hp),"Présente" if row.present_at_end else "Vendue"]
			check(text.contains(line),"Faction %d, %s : ligne du rapport lisible en PV entiers (%s)" % [faction,row.name,line])
			for field in ["direct_hp","secondary_hp","curse_hp","boss_hp"]:
				if not is_equal_approx(float(row[field]),roundf(float(row[field]))): fractional = true
		check(fractional,"Faction %d : la partie produit des contributions à décimales, gardées dans le rapport de rejeu" % faction)
		var table: String = text.split("## Activité des défenseurs")[1].split("## Défense finale")[0]
		var columns: int = 0
		for line in table.split("| --- | --- | --- | --- | --- | --- | --- | --- | --- |")[1].strip_edges().split("
"):
			if not line.begins_with("| "): continue
			var cells: PackedStringArray = line.split(" | ")
			for column in range(4,8): # coups directs, rebonds ou explosions, malédiction, part du boss ; « Vagues jouées » est une liste
				check(cells[column].is_valid_int(),"Faction %d : colonne %d en PV entiers (« %s »)" % [faction,column,cells[column]]);columns += 1
		check(columns == 4*report.performance.size(),"Faction %d : quatre colonnes de PV par défenseur" % faction)
		check(text.contains(Report.boss_description(report.boss_encounter).replace("\n","  \n")),"Faction %d : issue du boss reprise dans le rapport lisible" % faction)
		see("rapport lisible");see("données intactes")
