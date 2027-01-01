extends SceneTree
## Unités de boutique de la Fureur baissées (v0.356) : onze unités, leurs dégâts seulement, sauf le Totem de guerre (force de sa marque) ; les rapports plus anciens gardent leurs valeurs.
const Model = preload("res://scripts/valley_model.gd")
const Shop = preload("res://scripts/shop_catalogue.gd")
const Report = preload("res://scripts/run_report.gd")
const Replay = preload("res://tests/report_replay.gd")
const FIELDS: Array[String] = ["damage","secondary_damage","mark_bonus"]
const RECIPE: Dictionary = {"damage":[4.875,2.4375],"secondary_damage":[3.0,3.25]}
const TRACKER_RECIPE: Dictionary = {"damage":[4.25,3.0],"secondary_damage":[1.625,2.3]} # spécialisations propres au Traqueur
## type : [valeurs jusqu'à la v0.355, valeurs de la v0.356]
const EXPECTED: Dictionary = {
	8:[{"damage":10.0,"secondary_damage":4.0},{"damage":7.0,"secondary_damage":2.8}],
	18:[{"damage":3.5},{"damage":2.7}],
	20:[{"damage":15.0},{"damage":8.2}],
	26:[{"damage":12.0,"secondary_damage":7.5},{"damage":9.3,"secondary_damage":5.8}],
	27:[{"damage":6.2},{"damage":4.0}],
	29:[{"damage":8.5},{"damage":5.0}],
	34:[{"mark_bonus":0.55},{"mark_bonus":0.2}],
	35:[{"damage":16.0},{"damage":9.4}],
	41:[{"damage":10.5},{"damage":6.3}],
	43:[{"damage":36.0},{"damage":25.0}],
	45:[{"damage":11.0},{"damage":8.1}]
}
## Prix, intervalle et portée : inchangés (règle du porteur du 30 novembre 2026 : régler par les dégâts).
const KEPT: Dictionary = {8:[65,1.25,4.0],18:[85,0.35,3.2],20:[55,1.3,2.2],26:[90,1.8,3.5],27:[80,1.1,4.0],29:[75,0.9,4.5],34:[60,1.5,5.0],35:[80,2.0,3.5],41:[70,1.8,3.5],43:[105,3.5,5.5],45:[60,2.0,4.0]}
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
	elif step == 3: verify_older_rules()
	elif step == 4: verify_texts()
	elif step-5 < EXPECTED.size(): verify_replay(EXPECTED.keys()[step-5])
	else:
		print("TESTS checks=%d failures=%d" % [checks,failures])
		quit(0 if failures == 0 else 1)
		return true
	step += 1
	return false

## Fiche, carte, spécialisations et valeurs conservées concordent.
func verify_tables() -> void:
	check(Shop.VALUES_V355.size() == EXPECTED.size(),"%d unités baissées" % EXPECTED.size())
	for type in EXPECTED:
		var card: Dictionary = Shop.for_type(type);var old: Dictionary = EXPECTED[type][0];var new: Dictionary = EXPECTED[type][1]
		check(int(card.faction) == 1 and Shop.family(type) == 3 and Shop.VALUES_V355.has(type),"Type %d : unité de la Fureur, anciennes valeurs conservées" % type)
		for index in range(3): check(is_equal_approx(Model.ROSTER[type][["price","interval","range"][index]],KEPT[type][index]),"%s : %s inchangé" % [card.name,["prix","intervalle","portée"][index]])
		var legacy: Dictionary = Shop.VALUES_V355[type];var recipe: Dictionary = TRACKER_RECIPE if type == 8 else RECIPE
		check(legacy.stats == old and legacy.branches.size() == 2,"%s : seules les valeurs changées sont conservées" % card.name)
		for field in new:
			check(is_equal_approx(Model.ROSTER[type][field],new[field]) and is_equal_approx(card.stats[field],new[field]),"%s : %s = %s dans la fiche et la carte" % [card.name,field,new[field]])
			check(float(new[field]) < float(old[field]),"%s : %s a baissé" % [card.name,field])
			if not recipe.has(field): continue
			for branch in range(2):
				check(absf(float(Shop.BRANCHES[type][branch][field])-new[field]*recipe[field][branch]) < 0.001,"%s : spécialisation %d (%s) aux proportions habituelles" % [card.name,branch,field])
				check(absf(float(legacy.branches[branch][field])-old[field]*recipe[field][branch]) < 0.001,"%s : ancienne spécialisation %d (%s)" % [card.name,branch,field])

	for card in Shop.CARDS:
		for field in card.stats: check(Model.ROSTER[card.type].has(field) and is_equal_approx(Model.ROSTER[card.type][field],card.stats[field]),"%s : la carte et la fiche donnent le même %s" % [card.name,field])

## À chaque niveau, en table et en jeu : les valeurs changées suivent leur version, tout le reste est identique.
func verify_levels() -> void:
	for type in EXPECTED:
		var old: Dictionary = EXPECTED[type][0];var new: Dictionary = EXPECTED[type][1]
		for level in range(1,5):
			for branch in ([0,1] if level == 4 else [-1]):
				var now: Dictionary = Model.stats_for(type,level,branch);var before: Dictionary = Model.stats_for(type,level,branch,356)
				check(now.size() == before.size(),"Type %d : mêmes champs au niveau %d" % [type,level])
				for field in now:
					if new.has(field): check(absf(now[field]/before[field]-new[field]/old[field]) < 0.001,"Type %d, niveau %d : rapport de %s" % [type,level,field])
					else: check(now[field] == before[field],"Type %d, niveau %d : %s inchangé" % [type,level,field])
		for current in [true,false]:
			var m := Model.new(true);m.configure_auxiliary(type);m.select_faction(1);m.rules_v356 = current
			check(m.buy(3,type),"Type %d acheté" % type)
			var stats: Dictionary = m.get_stats(3);var expected: Dictionary = EXPECTED[type][1 if current else 0]
			for field in expected: check(is_equal_approx(stats[{"damage":"reference_damage","secondary_damage":"reference_secondary","mark_bonus":"mark_bonus"}[field]],expected[field]),"Type %d en jeu : %s" % [type,field])

## Aucune autre unité ne change, et le seuil est la v0.356.
func verify_others() -> void:
	for type in range(Model.ROSTER.size()):
		if EXPECTED.has(type): continue
		check(Shop.values_before(type,356).is_empty(),"%s : pas d'ancienne valeur" % Model.ROSTER[type].name)
		for level in range(1,5):
			for branch in ([0,1] if level == 4 else [-1]): check(Model.stats_for(type,level,branch) == Model.stats_for(type,level,branch,356),"%s inchangé au niveau %d" % [Model.ROSTER[type].name,level])
	check(not Replay.rules_v356_for("0.355") and Replay.rules_v356_for("0.356") and Replay.rules_v356_for("0.400") and not Replay.rules_v356_for("0.99.1"),"Unités baissées à partir de la v0.356 seulement")
	check(Model.new(true).rules_v356,"Une partie neuve suit la v0.356")

## Les jeux de valeurs s'empilent : une unité reprise deux fois retrouve la valeur de chaque époque, les autres celle de la v0.355.
func verify_older_rules() -> void:
	for type in EXPECTED:
		for row in [["0.275",{35:9.0,41:7.0}],["0.276",{}],["0.277",{}],["0.355",{}]]:
			var m := Model.new(true);m.configure_auxiliary(type);m.select_faction(1)
			m.rules_v276 = Replay.rules_v276_for(row[0]);m.rules_v277 = Replay.rules_v277_for(row[0]);m.rules_v356 = Replay.rules_v356_for(row[0])
			m.buy(3,type);var stats: Dictionary = m.get_stats(3)
			if EXPECTED[type][0].has("damage"): check(is_equal_approx(stats.reference_damage,row[1].get(type,EXPECTED[type][0].damage)),"Type %d : dégâts de la v%s" % [type,row[0]])
			else: check(is_equal_approx(stats.mark_bonus,EXPECTED[type][0].mark_bonus),"Type %d : marque de la v%s" % [type,row[0]])

## Le texte d'une carte annonce la marque que le combat applique.
func verify_texts() -> void:
	for card in Shop.CARDS:
		if card.stats.has("mark_bonus"): check(("+%d %% à la cible marquée %d s" % [roundi(card.stats.mark_bonus*100.0),roundi(card.stats.mark_seconds)]) in card.tradeoff,"%s : marque annoncée" % card.name)
	check("coups sont faibles" in Shop.for_type(20).tradeoff and not "efficace" in Shop.for_type(20).tradeoff,"Lance-épieu : la carte n'annonce plus une unité efficace de près")

## Une partie complète par jeu de valeurs : chaque rapport se rejoue avec sa version, pas avec l'autre.
func verify_replay(type: int) -> void:
	for current in [true,false]:
		var m := Model.new(true)
		m.configure_auxiliary(type);m.select_faction(1);m.rng.seed = 11;m.rules_v356 = current
		m.buy(3,type);m.buy(4,3)
		for wave in range(1,11):
			if wave >= 2 and m.defenders[2].is_empty(): m.buy(2,4)
			if wave >= 3: m.upgrade(3,0 if int(m.defenders[3].level) == 3 else -1)
			if not m.start(): break
			m.advance(100000.0)
			if m.phase == "bonus": m.choose_bonus(m.bonus_offer[0])
			if m.phase in ["victory","defeat"]: break
			m.prepare_next_wave()
		check(m.phase in ["victory","defeat"],"Type %d : partie terminée (%s)" % [type,m.phase])
		var data: Dictionary = JSON.parse_string(JSON.stringify(Report.build(m)))
		for version in ["0.355","0.356"]:
			data.game_version = version
			check(Replay.verify(data).ok == (current == (version == "0.356")),"Type %d : rapport de la v%s relu avec la v%s" % [type,"0.356" if current else "0.355",version])
