extends SceneTree
## Seconde passe de la boutique (v0.277, O-031) : quatre unités de l'Alliance seulement, leurs dégâts seulement ; les rapports de la v0.276 et d'avant gardent leurs valeurs.
const Model = preload("res://scripts/valley_model.gd")
const Shop = preload("res://scripts/shop_catalogue.gd")
const Report = preload("res://scripts/run_report.gd")
const Replay = preload("res://tests/report_replay.gd")
const FIELDS: Array[String] = ["damage","secondary_damage","curse_damage"]
const RECIPE: Dictionary = {"damage":[4.875,2.4375],"secondary_damage":[3.0,3.25]}
## type : [v0.275, v0.276, v0.277]
const EXPECTED: Dictionary = {
	10:[{"damage":6.5},{"damage":11.0},{"damage":10.0}],
	22:[{"damage":13.0,"secondary_damage":7.0},{"damage":16.0,"secondary_damage":8.7},{"damage":17.0,"secondary_damage":9.2}],
	31:[{"damage":3.0},{"damage":7.8},{"damage":6.2}],
	36:[{"damage":8.0},{"damage":11.5},{"damage":11.0}]
}
var checks: int = 0
var failures: int = 0
var step: int = 0

func check(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("ÉCHEC : "+text)

func _process(_delta: float) -> bool:
	if step == 0: verify_tables()
	elif step == 1: verify_levels()
	elif step == 2: verify_others()
	elif step-3 < EXPECTED.size(): verify_replay(EXPECTED.keys()[step-3])
	else:
		print("TESTS checks=%d failures=%d" % [checks,failures])
		quit(0 if failures == 0 else 1)
		return true
	step += 1
	return false

## Fiche, carte, spécialisations et valeurs conservées concordent.
func verify_tables() -> void:
	check(Shop.VALUES_V276.size() == EXPECTED.size(),"%d unités reprises" % EXPECTED.size())
	for type in EXPECTED:
		var card: Dictionary = Shop.for_type(type);var values: Array = EXPECTED[type]
		check(int(card.faction) == 0 and Shop.VALUES_V276.has(type) and Shop.VALUES_V275.has(type),"Type %d : unité de boutique de l'Alliance, anciennes valeurs conservées" % type)
		for field in FIELDS:
			check(Model.ROSTER[type].has(field) == values[2].has(field) and card.stats.has(field) == values[2].has(field) and Shop.VALUES_V276[type].stats.has(field) == values[2].has(field),"%s : mêmes champs (%s)" % [card.name,field])
			if not values[2].has(field): continue
			check(is_equal_approx(Model.ROSTER[type][field],values[2][field]) and is_equal_approx(card.stats[field],values[2][field]),"%s : %s = %s" % [card.name,field,values[2][field]])
			check(is_equal_approx(Shop.VALUES_V276[type].stats[field],values[1][field]) and is_equal_approx(Shop.VALUES_V275[type].stats[field],values[0][field]),"%s : %s des v0.275 et v0.276" % [card.name,field])
			check(not is_equal_approx(values[2][field],values[1][field]),"%s : %s a changé" % [card.name,field])
			for branch in range(2):
				check(absf(float(Shop.BRANCHES[type][branch][field])-values[2][field]*RECIPE[field][branch]) < 0.001,"%s : spécialisation %d (%s) aux proportions habituelles" % [card.name,branch,field])
				check(absf(float(Shop.VALUES_V276[type].branches[branch][field])-values[1][field]*RECIPE[field][branch]) < 0.001,"%s : spécialisation %d de la v0.276 (%s)" % [card.name,branch,field])

## Trois jeux de valeurs à chaque niveau, en table et en jeu ; tout le reste de la fiche est identique.
func verify_levels() -> void:
	for type in EXPECTED:
		for level in range(1,5):
			for branch in ([0,1] if level == 4 else [-1]):
				var rows: Array = [Model.stats_for(type,level,branch,276),Model.stats_for(type,level,branch,277),Model.stats_for(type,level,branch)]
				for version in range(2):
					check(rows[version].size() == rows[2].size(),"Type %d : mêmes champs au niveau %d" % [type,level])
					for field in rows[2]:
						if field in FIELDS and EXPECTED[type][2].has(field): check(absf(rows[2][field]/rows[version][field]-EXPECTED[type][2][field]/EXPECTED[type][version][field]) < 0.001,"Type %d, niveau %d : rapport de %s" % [type,level,field])
						else: check(rows[2][field] == rows[version][field],"Type %d, niveau %d : %s inchangé" % [type,level,field])
		for rules in [[false,false,0],[false,true,0],[true,false,1],[true,true,2]]: # règles v0.276, règles v0.277, valeurs attendues
			var m := Model.new(true);m.configure_auxiliary(type);m.select_faction(0);m.rules_v276 = rules[0];m.rules_v277 = rules[1]
			check(m.buy(3,type),"Type %d acheté" % type)
			var stats: Dictionary = m.get_stats(3);var expected: Dictionary = EXPECTED[type][rules[2]]
			for field in expected: check(is_equal_approx(stats["reference_"+{"damage":"damage","secondary_damage":"secondary"}[field]],expected[field]),"Type %d en jeu : %s" % [type,field])

## Aucune autre unité ne change avec la v0.277.
func verify_others() -> void:
	for type in range(Model.ROSTER.size()):
		if EXPECTED.has(type): continue
		for level in range(1,5):
			for branch in ([0,1] if level == 4 else [-1]): check(Model.stats_for(type,level,branch,356) == Model.stats_for(type,level,branch,277),"%s inchangé au niveau %d" % [Model.ROSTER[type].name,level])
	check(not Replay.rules_v277_for("0.276") and Replay.rules_v277_for("0.277") and Replay.rules_v277_for("0.300") and not Replay.rules_v277_for("0.99.1"),"Seconde passe à partir de la v0.277 seulement")
	check(Model.new(true).rules_v277,"Une partie neuve suit la v0.277")

## Une partie complète par jeu de valeurs : chaque rapport se rejoue avec sa version, pas avec les autres.
func verify_replay(type: int) -> void:
	var versions: Array[String] = ["0.275","0.276","0.277"]
	for index in range(3):
		var m := Model.new(true)
		m.configure_auxiliary(type);m.select_faction(0);m.rng.seed = 11;m.rules_v276 = index >= 1;m.rules_v277 = index >= 2
		m.buy(3,type);m.buy(4,0)
		for wave in range(1,11):
			if wave >= 2 and m.defenders[2].is_empty(): m.buy(2,1)
			if wave >= 3: m.upgrade(3,0 if int(m.defenders[3].level) == 3 else -1)
			if not m.start(): break
			m.advance(100000.0)
			if m.phase == "bonus": m.choose_bonus(m.bonus_offer[0])
			if m.phase in ["victory","defeat"]: break
			m.prepare_next_wave()
		check(m.phase in ["victory","defeat"],"Type %d : partie terminée (%s)" % [type,m.phase])
		var data: Dictionary = JSON.parse_string(JSON.stringify(Report.build(m)))
		for other in range(3):
			data.game_version = versions[other]
			check(Replay.verify(data).ok == (other == index),"Type %d : rapport de la v%s relu avec la v%s" % [type,versions[index],versions[other]])
