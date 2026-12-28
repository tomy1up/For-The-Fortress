extends SceneTree
const Model = preload("res://scripts/valley_model.gd")
const Linked = preload("res://scripts/meta_talents_linked.gd")
const Expanded = preload("res://scripts/meta_talents_expanded.gd")
const Replay = preload("res://tests/report_replay.gd")
## Parité des arbres en combat : `test_talent_parity_alliance.gd` et `test_talent_parity_horde.gd`.
const Parity = preload("res://tests/talent_parity.gd")
const Report = preload("res://scripts/run_report.gd")
var checks := 0
var failures := 0
func check(value: bool, message: String) -> void:
	checks += 1
	if not value:
		failures += 1
		push_error(message)
func _initialize() -> void: call_deferred("run_checks")
func run_checks() -> void:
	verify_scale()
	verify_legacy_rules()
	verify_old_report()
	print("TALENT_BALANCE_TESTS checks=%d failures=%d" % [checks,failures])
	quit(1 if failures else 0)

func verify_scale() -> void:
	for table in [Expanded.TREE_SCALE,Expanded.TREE_SCALE_V344,Expanded.TREE_SCALE_V169,Expanded.TREE_SCALE_V168]:
		var factors: int = 3 if table == Expanded.TREE_SCALE else 2
		check(table.size() == 2 and table.all(func(faction):return faction.size() == 3 and faction.all(func(tree):return tree.size() == factors and tree.all(func(value):return value > 0.0 and value <= 6.0))),"Une échelle de début, de fin et, depuis la v0.352, de sommet par arbre, strictement positive et bornée")
	check(Expanded.TREE_SCALE_V169[1] == Expanded.TREE_SCALE_V168[1],"Les arbres de la Horde ne changent pas entre la v0.168 et la v0.169")
	check(Expanded.TREE_SCALE_V344[0] == Expanded.TREE_SCALE_V169[0] and Expanded.TREE_SCALE_V344[1][0] == Expanded.TREE_SCALE_V169[1][0] and Expanded.TREE_SCALE_V344[1][2] == Expanded.TREE_SCALE_V169[1][2],"La v0.344 ne change que l'arbre du chaman")
	check(Expanded.TREE_SCALE_V169[1][1] == [1.15,1.0] and Expanded.TREE_SCALE_V344[1][1] == [2.0,1.2],"Arbre du chaman : 1,15 et 1,0 jusqu'à la v0.343, 2,0 et 1,2 depuis la v0.344 (décision du porteur, 25 décembre 2026)")
	verify_summit()
	for faction in range(2):
		for tree in range(3):
			for local in range(Expanded.NODES_PER_TREE):
				var index: int = Expanded.index_for(tree,local)
				var original: Dictionary = Expanded.effect_for(faction,index,Expanded.RULES_HISTORICAL)
				var scaled: Dictionary = Expanded.effect_for(faction,index)
				var factor: float = Expanded.tree_scale(faction,tree,local)
				check(factor == float(Expanded.TREE_SCALE[faction][tree][0 if local in Expanded.EARLY_LOCALS else 2 if Linked.ROWS[local] >= 5 else 1]),"Facteur lu selon la ligne du talent")
				check(original.keys() == scaled.keys() and original.get("types",[]) == scaled.get("types",[]) and original.get("hp",0) == scaled.get("hp",0),"L'échelle ne change ni les unités visées, ni les composantes, ni les PV de forteresse")
				for component in Expanded.SCALED_COMPONENTS:
					if original.has(component): check(absf(float(scaled[component])-float(original[component])*factor) <= 0.0006,"Composante %s de l'arbre %d, talent %d : valeur historique × facteur" % [component,tree,local])
	for faction in range(2):
		var ranks: Array = Parity.allocate(faction,1,51)
		for type in ([0,1,2] if faction == 0 else [3,4,5]):
			var current: Dictionary = Linked.effects(faction,ranks,type,Expanded.RULES_V169)
			var latest: Dictionary = Linked.effects(faction,ranks,type,Expanded.RULES_V344)
			var balanced: Dictionary = Linked.effects(faction,ranks,type,Expanded.RULES_V168)
			for component in Expanded.SCALED_COMPONENTS:
				if faction == 1: check(is_equal_approx(current[component],balanced[component]),"Les talents de la Horde sont identiques en v0.168 et en v0.169")
				else: check(current[component] <= balanced[component]+0.000001,"Les talents de l'Alliance ne dépassent jamais leurs valeurs de la v0.168")
				var stronger: bool = type == 5 and component in ["direct","curse","range"]
				check(latest[component] > current[component]+0.1 if stronger else is_equal_approx(latest[component],current[component]),"v0.344 : seul le chaman gagne en dégâts directs, en malédictions et en portée (unité %d, %s)" % [type,component])
		check(Linked.extra_hp(faction,ranks) == Linked.extra_hp(faction,ranks),"PV de forteresse stables")

## v0.353 : seuls les quatre talents des lignes 5 et 6 changent, × 1,5 pour Fureur de guerre et × 2 pour Voie des maléfices (décision du porteur, 27 décembre 2026).
func verify_summit() -> void:
	check(range(Expanded.NODES_PER_TREE).filter(func(local):return Linked.ROWS[local] >= 5) == Expanded.SUMMIT_LOCALS,"Le sommet est formé des talents des lignes 5 et 6")
	var gains: Dictionary = {[1,0]:1.5,[1,1]:2.0}
	for faction in range(2):
		for tree in range(3):
			for local in range(Expanded.NODES_PER_TREE):
				var ratio: float = Expanded.tree_scale(faction,tree,local)/Expanded.tree_scale(faction,tree,local,Expanded.RULES_V344)
				check(is_equal_approx(ratio,gains.get([faction,tree],1.0) if local in Expanded.SUMMIT_LOCALS else 1.0),"Faction %d, arbre %d, talent %d : multiplié par %.2f depuis la v0.352" % [faction,tree,local,ratio])

func verify_legacy_rules() -> void:
	for version in ["0.167","0.166","0.100","0.99.1","0.99","0.1"]: check(Replay.talent_rules_for(version) == Expanded.RULES_HISTORICAL,"La version %s garde les valeurs historiques des arbres" % version)
	check(Replay.talent_rules_for("0.168") == Expanded.RULES_V168,"La version 0.168 garde ses valeurs équilibrées")
	for version in ["0.169","0.200","0.343"]: check(Replay.talent_rules_for(version) == Expanded.RULES_V169,"La version %s garde ses valeurs, arbre du chaman compris" % version)
	for version in ["0.344","0.347","0.351","0.352"]: check(Replay.talent_rules_for(version) == Expanded.RULES_V344,"La version %s garde ses valeurs, sommets compris" % version)
	for version in ["0.353","0.400","1.0","1.0.0","","abc","0","0.x"]: check(Replay.talent_rules_for(version) == Expanded.RULES_CURRENT,"La version « %s » utilise les valeurs en vigueur" % version)
	var ranks: Array = Parity.allocate(0,2,51)
	var stats: Dictionary = {}
	for rules in [Expanded.RULES_HISTORICAL,Expanded.RULES_V168,Expanded.RULES_V169,Expanded.RULES_V344,Expanded.RULES_CURRENT]:
		var model := Model.new(true);model.talent_rules = rules;model.meta_ranks = ranks.duplicate();model.select_faction(0);model.buy(3,2)
		stats[rules] = model.get_stats(3)
		stats[rules].max_hp = model.max_hp
		var expected: Dictionary = Linked.effects(0,ranks,2,rules)
		check(is_equal_approx(stats[rules].damage,Model.new(true).stats_for(2,1).damage*(1.0+expected.direct)),"Les règles %d donnent exactement les bonus de leur jeu de valeurs" % rules)
	check(stats[Expanded.RULES_V168].damage > stats[Expanded.RULES_HISTORICAL].damage and stats[Expanded.RULES_V168].range > stats[Expanded.RULES_HISTORICAL].range,"La v0.168 renforce le mage de l'arbre Arts arcaniques")
	check(stats[Expanded.RULES_CURRENT].damage < stats[Expanded.RULES_V168].damage and stats[Expanded.RULES_CURRENT].range < stats[Expanded.RULES_V168].range,"La v0.169 aligne les talents de l'Alliance sur ceux de la Horde (valeurs plus basses qu'en v0.168)")
	check(stats[Expanded.RULES_CURRENT].max_hp == stats[Expanded.RULES_HISTORICAL].max_hp,"Les jeux de règles donnent la même forteresse de départ")

## Un rapport joué avec les anciennes valeurs se rejoue à l'identique avec le numéro de sa version ; avec les valeurs en vigueur, il serait refusé. Deux cas : chaman d'avant la v0.344, sommets d'avant la v0.353.
func verify_old_report() -> void:
	for case in [[Expanded.RULES_V169,1,5,"0.343"],[Expanded.RULES_V344,1,5,"0.352"],[Expanded.RULES_V344,0,3,"0.352"]]:
		var m := Model.new(true)
		m.talent_rules = case[0];m.meta_ranks = Parity.allocate(1,case[1],51);m.select_faction(1);m.rng.seed = 7;m.enemy_hp_percent = 150
		m.buy(3,case[2]);m.buy(4,3 if case[2] == 5 else 5)
		for wave in range(1,11):
			if wave >= 2: m.upgrade(3)
			m.start();m.advance(10000)
			if m.phase == "defeat": break
			if m.phase == "bonus": m.choose_bonus(m.bonus_offer[0])
			if wave < 10: m.prepare_next_wave()
		check(m.phase in ["victory","defeat"],"Partie terminée : %s" % m.phase)
		var data: Dictionary = JSON.parse_string(JSON.stringify(Report.build(m)))
		data.game_version = case[3]
		var old: Dictionary = Replay.verify(data)
		check(old.ok,"Un rapport de la v%s joué avec l'arbre %d se rejoue à l'identique : %s" % [case[3],case[1],str(old)])
		data.game_version = "0.353"
		var changed: Dictionary = Replay.verify(data)
		check(not changed.ok and not str(changed.get("error","")).contains("partie terminée"),"Témoin : les valeurs en vigueur ne donnent pas la même partie (v%s, arbre %d) : %s" % [case[3],case[1],str(changed)])