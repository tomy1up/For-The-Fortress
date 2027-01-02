extends SceneTree
## Renforts de vague par mission et par faction (v0.252) : validation, calendrier, prévision, rapport rejouable, catalogue et lancement en campagne.
const Main = preload("res://scripts/main.gd")
const Model = preload("res://scripts/valley_model.gd")
const Catalogue = preload("res://scripts/campaign_catalogue.gd")
const Report = preload("res://scripts/run_report.gd")
const Replay = preload("res://tests/report_replay.gd")
const Profile = preload("res://scripts/meta_profile.gd")
const Scout = preload("res://scripts/mission_scout.gd")
const SAMPLE: Array = [[3,2,5,0.6],[5,4,2,1.5],[3,0,4,0.4]]
## Horde après le renfort des talents du sommet, v0.353 (décision du porteur, 27 décembre 2026 : « Fureur et chaman ») :
## mission -> [coefficient de PV Normal, coefficient héroïque, sangliers par vague (3, 5 et 7), éclaireurs elfes par vague (4, 6 et 8)]. Missions 12, 14, 17 et 20 retirées : champs de bataille propres (`test_unique_missions.gd`). Réglages de prototype, fiche `design/Arbres_Horde_fin_campagne_v0347.md`.
const HORDE_V353: Dictionary = {
	4:[119,196,0,0],9:[119,192,0,2],21:[111,168,0,0],23:[100,170,0,0],24:[118,166,0,0],25:[104,173,0,0],26:[110,164,0,0],27:[118,160,0,0],
	29:[103,170,0,0],31:[117,153,0,2],34:[122,155,2,0],35:[115,147,0,0],37:[118,153,0,2],39:[115,145,0,0],40:[104,155,0,0],42:[120,135,0,0],43:[101,154,0,1],45:[112,152,0,0],48:[112,147,0,0],49:[121,143,0,0],
	51:[100,143,0,0],52:[111,134,0,0],53:[100,152,0,0],54:[106,138,0,0],57:[109,151,0,0],59:[103,157,0,0],61:[111,142,0,0],69:[102,139,0,1],70:[111,125,5,0],73:[114,120,0,0],74:[117,112,0,0],75:[110,115,0,0],
	77:[111,131,0,0],78:[114,119,0,0],79:[117,119,8,2],80:[120,116,4,0],81:[108,116,10,0],82:[118,108,7,0],83:[111,127,0,0],84:[100,119,10,0],85:[124,117,0,2],86:[103,108,8,0],87:[111,125,0,1],88:[112,122,0,0],
	89:[113,115,11,0],90:[102,114,5,0],91:[100,122,14,3],92:[106,108,25,0],93:[111,109,0,0],95:[105,112,17,0],96:[106,130,6,0],97:[107,130,6,0],98:[115,105,0,0],99:[129,106,11,0],101:[124,105,17,0],102:[135,111,5,0],
	105:[167,110,7,0],106:[113,105,0,0],107:[121,129,0,1],108:[121,105,5,0],109:[117,105,12,0],111:[156,112,0,0],112:[125,116,12,0],113:[110,111,0,0],114:[113,120,0,0],115:[143,124,9,0],118:[104,120,10,0],119:[112,132,11,0],
	121:[163,113,3,0],122:[135,114,0,0],123:[126,117,0,0],128:[122,121,11,0],129:[128,105,0,0],131:[146,105,6,0],132:[146,105,0,0],133:[139,105,0,0],134:[133,105,6,0],136:[116,105,8,0],138:[144,109,0,0],139:[130,108,0,0],
	141:[141,105,7,0],142:[107,113,17,0],143:[113,118,0,0],144:[113,108,0,0],145:[142,110,0,0],146:[113,118,0,1],148:[108,105,0,0],149:[106,117,16,0],150:[126,105,0,0],151:[132,105,11,0],152:[166,113,7,0],154:[136,112,0,0],
	155:[133,113,11,0],156:[133,112,0,0],157:[130,109,0,0],159:[127,120,10,0],160:[132,121,0,0],161:[149,105,7,0],162:[148,109,0,0],163:[147,105,0,0],165:[148,118,0,2],166:[128,111,6,0],167:[135,119,0,0],168:[142,114,0,0],
	169:[144,107,0,0],170:[122,110,0,0],171:[129,107,11,0],172:[142,105,10,0],173:[143,109,2,0],175:[150,109,5,0],177:[146,105,0,0],178:[147,107,0,0],179:[143,105,3,0],180:[106,114,11,0],181:[154,107,0,0],182:[137,110,7,0],
	185:[144,115,0,0],187:[135,115,0,0],189:[148,105,0,0],191:[123,109,12,0],192:[134,107,5,0],193:[135,105,0,0],194:[124,114,5,0],195:[152,139,0,0],197:[135,109,0,0],198:[127,125,0,0],199:[134,109,6,0]}
var checks: int = 0
var failures: int = 0
func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)
func _initialize() -> void: call_deferred("run_checks")

func run_checks() -> void:
	verify_validation()
	verify_schedule()
	verify_model_and_forecast()
	verify_report_replay()
	verify_catalogue()
	verify_campaign_launch()
	print("WAVE_REINFORCEMENTS_TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)

func verify_validation() -> void:
	var C = Model.Campaign
	check(C.valid_reinforcements([]) and C.valid_reinforcements(SAMPLE),"Renforts vides ou bien formés acceptés")
	check(C.valid_reinforcements([[3.0,2.0,5.0,0.6]]),"Nombres entiers relus d'un rapport JSON acceptés")
	for bad in [null,"3:2:5:0.6",[[0,2,5,0.6]],[[11,2,5,0.6]],[[3,7,1,0.6]],[[3,8,1,0.6]],[[3,-1,1,0.6]],[[3,2,0,0.6]],[[3,2,31,0.6]],[[3,2,5,0.1]],[[3,2,5,6.0]],[[3,2,5]],[[3.5,2,5,0.6]],[[3,2,5,INF]],[[3,2,5,"0.6"]],["3,2,5,0.6"]]:
		check(not C.valid_reinforcements(bad),"Renfort refusé : %s" % str(bad))
	var many: Array = []
	for index in range(21): many.append([1,0,1,1.0])
	check(not C.valid_reinforcements(many),"Au plus vingt groupes de renfort")

func verify_schedule() -> void:
	var C = Model.Campaign
	var before: String = JSON.stringify(C.waves_for("ford"))
	for wave in range(1,11):
		var base: Array[Dictionary] = C.schedule(wave,"ford")
		var reinforced: Array[Dictionary] = C.schedule(wave,"ford",SAMPLE)
		var added: int = 0
		var first_type: int = -1
		for extra in SAMPLE:
			if extra[0] == wave:
				added += extra[2]
				if first_type < 0: first_type = extra[1]
		check(reinforced.size() == base.size()+added,"Vague %d : renforts ajoutés au calendrier" % wave)
		for index in range(base.size()): check(reinforced[index].type == base[index].type and is_equal_approx(reinforced[index].time,base[index].time),"Vague %d : apparitions d'origine inchangées" % wave)
		if added > 0:
			check(is_equal_approx(reinforced[base.size()].time,base[-1].time+4.0) and reinforced[base.size()].type == first_type,"Vague %d : premier renfort quatre secondes après le dernier groupe" % wave)
	var third: Array[Dictionary] = C.schedule(3,"ford",SAMPLE)
	var start: int = C.schedule(3,"ford").size()
	check(is_equal_approx(third[start+4].time-third[start].time,4*0.6) and third[start+5].type == 0 and is_equal_approx(third[start+5].time,third[start+4].time+4.0),"Deux renforts de la même vague se suivent dans l'ordre donné")
	check(C.groups_for(3,"ford",SAMPLE).size() == C.waves_for("ford")[2].size()+2 and JSON.stringify(C.waves_for("ford")) == before,"Les jeux de vagues de référence ne sont pas modifiés")

func verify_model_and_forecast() -> void:
	var m = Model.new(true,Model.Maps.for_id("valley_ford"))
	check(m.configure_wave_reinforcements(SAMPLE) and m.wave_reinforcements == Model.Campaign.normalized_reinforcements(SAMPLE),"Renforts configurés avant la mission")
	check(not m.configure_wave_reinforcements([[3,7,1,0.6]]) and m.wave_reinforcements.size() == 3,"Renfort invalide refusé sans effet")
	check(typeof(m.wave_reinforcements[0][3]) == TYPE_FLOAT and typeof(m.wave_reinforcements[0][2]) == TYPE_INT,"Renforts normalisés")
	var forecast: Dictionary = Model.wave_forecast(3,0,120,"ford",SAMPLE)
	var plain: Dictionary = Model.wave_forecast(3,0,120,"ford")
	check(forecast.groups.size() == plain.groups.size()+2 and forecast.total == plain.total+9,"La prévision montre les renforts de la vague")
	var sprinters: Dictionary = forecast.groups[plain.groups.size()]
	check(sprinters.type == 2 and sprinters.count == 5 and sprinters.hp == Model.scaled_enemy_hp(2,120) and forecast.income == plain.income+5*Model.ENEMY_TYPES[2].reward+4*Model.ENEMY_TYPES[0].reward,"Renforts affichés avec leurs PV et leur butin")
	check(Model.wave_forecast(3,0,120,"ford",[[3,7,1,0.6]]).is_empty(),"Prévision refusée pour des renforts invalides")
	check(m.select_faction(0) and m.forecast_for_routes(3).groups.size() == plain.groups.size()+2,"La prévision du modèle suit ses renforts")
	m.buy(0,0)
	check(not m.configure_wave_reinforcements([]) and m.wave_reinforcements.size() == 3,"Renforts figés après la première action")
	m.reset()
	check(m.wave_reinforcements.size() == 3 and m.spawn_schedule.size() == Model.Campaign.schedule(1,"ford",SAMPLE).size(),"Réessayer conserve les renforts de la mission")

func play_report(reinforcements: Array) -> Dictionary:
	var m = Model.new(true,Model.Maps.for_id("valley_ford"))
	m.configure_enemy_hp(120);m.configure_wave_reinforcements(reinforcements);m.select_faction(0)
	m.rng.seed = 7
	m.buy(3,0);m.buy(4,1)
	for wave in range(1,11):
		if wave == 2: m.buy(2,1)
		if not m.start(): break
		m.advance(10000)
		if m.phase == "defeat": break
		if m.phase == "bonus": m.choose_bonus(Model.reference_bonus(m.bonus_offer))
		if wave < 10: m.prepare_next_wave()
	return JSON.parse_string(JSON.stringify(Report.build(m)))

func verify_report_replay() -> void:
	var report: Dictionary = play_report(SAMPLE)
	check(report.get("wave_reinforcements",[]).size() == 3 and report.game_version == ProjectSettings.get_setting("application/config/version"),"Le rapport garde les renforts de la mission")
	var replay: Dictionary = Replay.verify(report)
	check(replay.ok,"Une partie avec renforts se rejoue : "+str(replay.get("error","")))
	var plain: Dictionary = play_report([])
	check(not plain.has("wave_reinforcements") and Replay.verify(plain).ok,"Sans renfort, le rapport garde son format")
	var removed: Dictionary = report.duplicate(true);removed.erase("wave_reinforcements")
	check(not Replay.verify(removed).ok,"Retirer les renforts d'un rapport le rend incohérent")
	var changed: Dictionary = report.duplicate(true);changed.wave_reinforcements[0][2] = 6
	check(not Replay.verify(changed).ok,"Modifier un renfort rend le rapport incohérent")
	var invalid: Dictionary = report.duplicate(true);invalid.wave_reinforcements = [[3,7,1,0.6]]
	check(not Replay.verify(invalid).ok and Replay.verify(invalid).get("error","") == "Renforts de mission invalides.","Renforts invalides refusés au rejeu")
	var old: Dictionary = report.duplicate(true);old.game_version = "0.251"
	check(not Replay.verify(old).ok and Replay.verify(old).get("error","") == "Renforts de mission invalides.","Un rapport d'avant la v0.252 ne peut pas porter de renforts")

func verify_catalogue() -> void:
	var total: int = 0
	for faction in [0,1]:
		for number in Catalogue.WAVE_REINFORCEMENTS[faction]:
			total += 1
			var extra: Array = Catalogue.wave_reinforcements(number,faction)
			check(number is int and number >= 1 and number <= Catalogue.TOTAL_MISSIONS and not extra.is_empty() and Model.Campaign.valid_reinforcements(extra),"Faction %d, mission %s : renforts valides" % [faction,str(number)])
			extra.clear()
			check(not Catalogue.wave_reinforcements(number,faction).is_empty(),"Le catalogue renvoie une copie de ses renforts")
			var scout: Array[Dictionary] = Scout.encounter_data(number,faction)
			var expected: int = 0
			for wave in range(1,11): expected += Model.Campaign.schedule(wave,Catalogue.definition(number).get("wave_set_id","ford"),Catalogue.wave_reinforcements(number,faction)).size()
			var counted: int = 0
			for entry in scout: counted += int(entry.total)
			check(counted == expected,"Faction %d, mission %d : la reconnaissance compte les renforts" % [faction,number])
	check(Catalogue.wave_reinforcements(1,0).is_empty() and Catalogue.wave_reinforcements(1,2).is_empty(),"Pas de renfort hors du tableau ni pour une faction inconnue")
	# Réglages de la v0.252 (fiche `design/Missions_renforts_v0252.md`), plus cinq en v0.256 (Alliance 13, 40, 132 ; Horde 34, 43 ; fiche `design/Missions_renforts_v0256.md`), cinq en v0.344 (Horde 56, 95, 101, 128, 142 ; fiche `design/Arbres_Horde_campagne_v0343.md`), puis seize missions de la Horde encore trop faciles (fiche `design/Missions_faciles_Horde.md`) ; missions 2 et 3 laissées sans renfort.
	check(Catalogue.WAVE_REINFORCEMENTS[0].keys() == [23,33,39,40,72,79,105,132,173,178,180] and Catalogue.WAVE_REINFORCEMENTS[1].keys() == [5,6,8,9,10,22,30,31,34,36,37,38,41,43,44,56,62,64,69,70,72,79,80,81,82,84,85,86,87,89,90,91,92,95,96,97,99,101,102,105,107,108,109,112,115,117,118,119,121,128,131,134,136,141,142,146,149,151,152,155,158,159,161,165,166,171,172,173,175,176,179,180,182,191,192,194,199],"Les 94 réglages renforcés")
	# Quantités de la v0.344 : l'armée de référence gagne encore la mission 95 avec 30 sprinters par vague, donc les suites de chapitre ne verraient pas une erreur de saisie.
	var v344: Dictionary = {56:11}
	for number in v344: check(Catalogue.wave_reinforcements(number,1) == [[3,2,v344[number],0.6],[5,2,v344[number],0.6],[7,2,v344[number],0.6]],"Horde, mission %d : %d sprinters aux vagues 3, 5 et 7" % [number,v344[number]])
	verify_easy_horde_missions()
	verify_v353()
	for faction in [0,1]:
		for number in [2,3]: check(Catalogue.wave_reinforcements(number,faction).is_empty(),"Faction %d, mission %d : la prise en main reste sans renfort" % [faction,number])
		for number in Catalogue.WAVE_REINFORCEMENTS[faction]:
			var seen: Array = []
			for extra in Catalogue.wave_reinforcements(number,faction):
				check(int(extra[0]) < 10 and int(extra[1]) in [2,4,6],"Faction %d, mission %d : sprinters, maraudeurs ou élites, jamais pendant la vague du boss" % [faction,number])
				check(not int(extra[0]) in seen,"Faction %d, mission %d : un seul renfort par vague" % [faction,number])
				seen.append(int(extra[0]))
	print("WAVE_REINFORCEMENTS_TABLE=",total)

## Vingt-huit missions de la Horde ramenées dans la cible (fiche `design/Missions_faciles_Horde.md`) : renforts [vagues, type, nombre], puis coefficients de PV Normal et Héroïque.
## La victoire de l'armée de référence ne suffit pas à protéger ces valeurs : elle gagne aussi avec beaucoup d'autres.
func verify_easy_horde_missions() -> void:
	var early: Array = [3,5,7];var late: Array = [4,6,8]
	var expected: Dictionary = {8:[[[late,4,2]],124,186],10:[[[late,4,2]],122,186],30:[[[late,4,2]],100,157],36:[[[late,4,1]],119,150],62:[[[early,2,8]],118,121],72:[[[early,2,8]],118,123]}
	expected.merge({5:[[[late,4,2]],107,190],6:[[[late,4,2]],121,210],64:[[[late,4,2]],104,127],117:[[[early,2,10]],120,122],158:[[[late,4,1]],136,113],176:[[[early,2,5]],146,126]})
	check(expected.size() == 12,"12 missions contrôlées : les 16 et 19 ont désormais leur propre champ de bataille et leurs propres vagues")
	for number in expected:
		var groups: Array = []
		for part in expected[number][0]:
			for wave in part[0]: groups.append([wave,part[1],part[2],{2:0.6,4:1.5}[part[1]]])
		check(Catalogue.wave_reinforcements(number,1) == groups,"Horde, mission %d : renforts attendus" % number)
		check(Catalogue.wave_reinforcements(number,0) != groups,"Mission %d : ces renforts ne concernent que la Horde" % number)
		check(int(Catalogue.rebalance_percent(number,1)) == expected[number][1] and Catalogue.heroic_hp_coefficient(number,1) == expected[number][2],"Horde, mission %d : coefficients de PV Normal et Héroïque" % number)

func verify_v353() -> void:
	for number in HORDE_V353:
		var row: Array = HORDE_V353[number];var groups: Array = []
		if row[2] > 0:
			for wave in [3,5,7]: groups.append([wave,2,row[2],0.6])
		if row[3] > 0:
			for wave in [4,6,8]: groups.append([wave,4,row[3],1.5])
		check(Catalogue.wave_reinforcements(number,1) == groups,"Horde, mission %d : renforts de la v0.353" % number)
		check(int(Catalogue.rebalance_percent(number,1)) == row[0] and Catalogue.heroic_hp_coefficient(number,1) == row[1],"Horde, mission %d : coefficients de PV de la v0.353" % number)

func verify_campaign_launch() -> void:
	for faction in [0,1]:
		if Catalogue.WAVE_REINFORCEMENTS[faction].is_empty(): continue
		var number: int = Catalogue.WAVE_REINFORCEMENTS[faction].keys()[0]
		var game = Main.new();root.add_child(game);game.set_process(false)
		var profile := Profile.new("")
		for previous in range(1,number):
			var id: int = profile.begin_mission(faction,Catalogue.id_for(previous),60,10,100)
			profile.credit_mission(id,faction,10,true)
		game.meta_profile = profile
		game._open_campaign(faction,(number-1)/10+1)
		game.campaign_menu._select((number-1)%10)
		game.campaign_menu._launch()
		check(not game.choosing_faction and game.model.wave_reinforcements == Model.Campaign.normalized_reinforcements(Catalogue.wave_reinforcements(number,faction)),"Faction %d, mission %d : la campagne lance la mission avec ses renforts" % [faction,number])
		game.free()
