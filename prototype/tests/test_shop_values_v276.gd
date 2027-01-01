extends SceneTree
## Dégâts de boutique rééquilibrés (v0.276, O-031) : seules les unités décidées changent, seuls leurs dégâts changent, et les anciens rapports gardent les anciennes valeurs.
const Model = preload("res://scripts/valley_model.gd")
const Shop = preload("res://scripts/shop_catalogue.gd")
const Report = preload("res://scripts/run_report.gd")
const Replay = preload("res://tests/report_replay.gd")
const FIELDS: Array[String] = ["damage","secondary_damage","curse_damage"]
const RECIPE: Dictionary = {"damage":[4.875,2.4375],"secondary_damage":[3.0,3.25],"curse_damage":[4.875,2.4375]}
## type : [anciennes valeurs, nouvelles valeurs]
const EXPECTED: Dictionary = {
	10:[{"damage":6.5},{"damage":11.0}],
	13:[{"damage":26.0,"secondary_damage":18.0},{"damage":37.0,"secondary_damage":25.5}],
	15:[{"damage":17.0,"curse_damage":22.0},{"damage":9.0,"curse_damage":8.0}],
	16:[{"damage":6.0},{"damage":7.9}],
	21:[{"damage":5.0,"curse_damage":7.2},{"damage":7.6,"curse_damage":11.0}],
	22:[{"damage":13.0,"secondary_damage":7.0},{"damage":16.0,"secondary_damage":8.7}],
	30:[{"damage":12.0},{"damage":19.5}],
	31:[{"damage":3.0},{"damage":7.8}],
	32:[{"damage":9.0},{"damage":26.0}],
	35:[{"damage":9.0},{"damage":16.0}],
	36:[{"damage":8.0},{"damage":11.5}],
	39:[{"damage":6.0},{"damage":17.5}],
	40:[{"damage":12.0},{"damage":13.5}],
	41:[{"damage":7.0},{"damage":10.5}]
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
	elif step == 3: verify_versions()
	elif step-4 < EXPECTED.size(): verify_replay(EXPECTED.keys()[step-4])
	else:
		print("TESTS checks=%d failures=%d" % [checks,failures])
		quit(0 if failures == 0 else 1)
		return true
	step += 1
	return false

## Fiche, carte, spécialisations et anciennes valeurs concordent.
func verify_tables() -> void:
	check(Shop.VALUES_V275.size() == EXPECTED.size(),"%d unités changées" % EXPECTED.size())
	for type in EXPECTED:
		var old: Dictionary = EXPECTED[type][0];var new: Dictionary = EXPECTED[type][1]
		var card: Dictionary = Shop.for_type(type)
		check(not card.is_empty() and Shop.VALUES_V275.has(type),"Type %d : unité de boutique avec ses anciennes valeurs" % type)
		var legacy: Dictionary = Shop.VALUES_V275[type];var later: Dictionary = Shop.values_before(type,277) # unités reprises en v0.277 ou en v0.356
		var roster: Dictionary = Model.ROSTER[type] if later.is_empty() else later.stats;var stats: Dictionary = card.stats if later.is_empty() else later.stats
		check(legacy.stats.size() == old.size() and legacy.branches.size() == 2,"%s : anciennes valeurs complètes" % card.name)
		for field in FIELDS:
			check(Model.ROSTER[type].has(field) == new.has(field) and card.stats.has(field) == new.has(field) and legacy.stats.has(field) == old.has(field),"%s : mêmes champs (%s)" % [card.name,field])
			if not new.has(field): continue
			check(is_equal_approx(roster[field],new[field]) and is_equal_approx(stats[field],new[field]),"%s : %s = %s dans la fiche et la carte" % [card.name,field,new[field]])
			check(is_equal_approx(legacy.stats[field],old[field]) and not is_equal_approx(old[field],new[field]),"%s : ancienne valeur %s" % [card.name,old[field]])
			for branch in range(2):
				check(absf(float((Shop.BRANCHES[type] if later.is_empty() else later.branches)[branch][field])-new[field]*RECIPE[field][branch]) < 0.001,"%s : spécialisation %d (%s) aux proportions habituelles" % [card.name,branch,field])
				check(absf(float(legacy.branches[branch][field])-old[field]*RECIPE[field][branch]) < 0.001,"%s : ancienne spécialisation %d (%s)" % [card.name,branch,field])
		for branch in range(2):
			for key in legacy.branches[branch]: check(key in FIELDS and Shop.BRANCHES[type][branch].has(key),"%s : seules les valeurs de dégâts sont conservées à part" % card.name)

## À chaque niveau : les nouvelles règles donnent les nouvelles valeurs, les anciennes règles les anciennes ; tout le reste est identique.
func verify_levels() -> void:
	for type in EXPECTED:
		for level in range(1,5):
			for branch in ([0,1] if level == 4 else [-1]):
				var now: Dictionary = Model.stats_for(type,level,branch,277);var before: Dictionary = Model.stats_for(type,level,branch,276)
				check(now.size() == before.size(),"Type %d : mêmes champs au niveau %d" % [type,level])
				for field in now:
					if field in FIELDS and EXPECTED[type][0].has(field): check(is_equal_approx(now[field]/before[field],EXPECTED[type][1][field]/EXPECTED[type][0][field]) or absf(now[field]/before[field]-EXPECTED[type][1][field]/EXPECTED[type][0][field]) < 0.001,"Type %d, niveau %d : rapport de %s" % [type,level,field])
					else: check(now[field] == before[field],"Type %d, niveau %d : %s inchangé" % [type,level,field])
		var faction: int = int(Shop.for_type(type).faction)
		for current in [true,false]:
			var m := Model.new(true);m.configure_auxiliary(type);m.select_faction(faction);m.rules_v276 = current;m.rules_v277 = false
			check(m.buy(3,type),"Type %d acheté" % type)
			var expected: Dictionary = EXPECTED[type][1 if current else 0];var stats: Dictionary = m.get_stats(3)
			for field in expected: check(is_equal_approx(stats["reference_"+{"damage":"damage","secondary_damage":"secondary","curse_damage":"curse"}[field]],expected[field]),"Type %d en jeu : %s" % [type,field])
	check(is_equal_approx(EXPECTED[15][1].damage,9.0) and is_equal_approx(EXPECTED[15][1].curse_damage,8.0),"Pyromancien : 9 d'impact, brûlure 8 (décision du porteur)")

## Aucune autre unité ne change.
func verify_others() -> void:
	for type in range(Model.ROSTER.size()):
		if EXPECTED.has(type): continue
		for level in range(1,5):
			for branch in ([0,1] if level == 4 else [-1]): check(Model.stats_for(type,level,branch,277) == Model.stats_for(type,level,branch,276),"%s inchangé au niveau %d" % [Model.ROSTER[type].name,level])

func verify_versions() -> void:
	check(not Replay.rules_v276_for("0.275") and Replay.rules_v276_for("0.276") and Replay.rules_v276_for("0.300") and not Replay.rules_v276_for("0.99.1") and not Replay.rules_v276_for("0.197"),"Nouveaux dégâts à partir de la v0.276 seulement")
	check(Model.new(true).rules_v276,"Une partie neuve suit les nouveaux dégâts")

## Une partie complète avec chaque unité changée : le rapport de sa version se rejoue à l'identique, celui de l'autre version non.
func verify_replay(type: int) -> void:
	var faction: int = int(Shop.for_type(type).faction)
	for current in [true,false]:
		var m := Model.new(true)
		m.configure_auxiliary(type);m.select_faction(faction);m.rng.seed = 11;m.rules_v276 = current;m.rules_v277 = false
		m.buy(3,type);m.buy(4,faction*3)
		for wave in range(1,11):
			if wave >= 2 and m.defenders[2].is_empty(): m.buy(2,faction*3+1)
			if wave >= 3: m.upgrade(3,0 if int(m.defenders[3].level) == 3 else -1)
			if not m.start(): break
			m.advance(100000.0)
			if m.phase == "bonus": m.choose_bonus(m.bonus_offer[0])
			if m.phase in ["victory","defeat"]: break
			m.prepare_next_wave()
		check(m.phase in ["victory","defeat"],"Type %d : partie terminée (%s)" % [type,m.phase])
		var data: Dictionary = JSON.parse_string(JSON.stringify(Report.build(m)))
		data.game_version = "0.276" if current else "0.275"
		check(Replay.verify(data).ok,"Type %d : rapport de la v%s rejoué à l'identique" % [type,data.game_version])
		data.game_version = "0.275" if current else "0.276"
		check(not Replay.verify(data).ok,"Type %d : les deux jeux de valeurs donnent des parties différentes" % type)
