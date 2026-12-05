extends SceneTree
## Bonus des Vétérans en partie réelle (v0.275, O-030) : +16 % de dégâts par vague survivée depuis l'achat, 90 % au plus (MAJ-42). Les vagues sont jouées l'une après l'autre ;
## jusqu'à la v0.274, la mémoire des vagues d'achat était effacée à chaque vague et le bonus valait toujours 0, ce que les tests ne voyaient pas (ils changeaient la vague à la main).
const Main = preload("res://scripts/main.gd")
const Model = preload("res://scripts/valley_model.gd")
const Shop = preload("res://scripts/shop_catalogue.gd")
const Report = preload("res://scripts/run_report.gd")
const Replay = preload("res://tests/report_replay.gd")
const TYPES := {0:40,1:45}
const SLOT := 3
var checks: int = 0
var failures: int = 0
func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)
func _initialize() -> void: call_deferred("run_checks")

func run_checks() -> void:
	for faction in [0,1]:
		verify_waves(faction)
		verify_damage(faction)
		verify_sale(faction)
		verify_replay(faction)
		verify_panel(faction)
	verify_others()
	print("VETERANS_V275_TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)

func fresh(faction: int, current: bool = true) -> Model:
	var m := Model.new(true)
	m.configure_auxiliary(TYPES[faction]);m.select_faction(faction);m.rules_v275 = current
	m.gold = 100000;m.max_hp = 1000000;m.fortress_hp = 1000000;m.rng.seed = 11
	return m

func play_wave(m: Model) -> bool:
	if not m.start(): return false
	m.advance(100000.0)
	for _choice in range(4):
		if m.phase == "bonus": m.choose_bonus(m.bonus_offer[0])
	return m.phase in ["finished","victory"]

## Les dix vagues s'enchaînent vraiment : le bonus monte de 16 points par vague survivée, jusqu'à 90 %.
func verify_waves(faction: int) -> void:
	for current in [true,false]:
		for bought in [1,4]:
			var m := fresh(faction,current)
			for wave in range(1,11):
				if wave == bought: check(m.buy(SLOT,TYPES[faction]),"Vétéran acheté à la vague %d" % bought)
				if wave >= bought:
					var expected: float = minf(0.9,0.16*(wave-bought)) if current else 0.0
					check(m.wave == wave and is_equal_approx(m.pivot_bonus(m.defenders[SLOT]),expected),"Faction %d, acheté vague %d, préparation de la vague %d : +%d %% (règles v0.275 : %s)" % [faction,bought,wave,roundi(expected*100.0),str(current)])
				check(m.start(),"Vague %d lancée" % wave)
				m.advance(6.0)
				if wave >= bought and m.active: check(is_equal_approx(m.pivot_bonus(m.defenders[SLOT]),minf(0.9,0.16*(wave-bought)) if current else 0.0),"Même bonus pendant le combat de la vague %d" % wave)
				m.advance(100000.0)
				for _choice in range(4):
					if m.phase == "bonus": m.choose_bonus(m.bonus_offer[0])
				if wave < 10: check(m.prepare_next_wave(),"Vague %d préparée" % (wave+1))
			check(m.phase == "victory","Dix vagues jouées")
	var m := fresh(faction);m.buy(SLOT,TYPES[faction]);play_wave(m);m.prepare_next_wave()
	check(m.pivot_bonus(m.defenders[SLOT]) > 0.0,"Bonus acquis")
	m.reset()
	check(m.bought_waves.is_empty() and m.wave == 1,"Nouvelle partie : mémoire effacée")

## Les dégâts annoncés et les dégâts infligés suivent le bonus ; l'aperçu d'amélioration le garde.
func verify_damage(faction: int) -> void:
	var m := fresh(faction);m.buy(SLOT,TYPES[faction])
	var base: float = m.get_stats(SLOT).reference_damage
	var hits: int = 0
	for wave in range(1,9):
		var stats: Dictionary = m.get_stats(SLOT)
		var gain: float = minf(0.9,0.16*(wave-1))
		check(m.wave == wave and is_equal_approx(stats.damage,base*(1.0+gain)),"Faction %d, vague %d : dégâts ×%.2f" % [faction,wave,1.0+gain])
		var next: Dictionary = m.upgrade_preview_stats(SLOT)
		check(is_equal_approx(next.direct_bonus,stats.direct_bonus) and next.damage > stats.damage,"L'aperçu d'amélioration garde le bonus")
		check(m.start(),"Vague %d lancée" % wave)
		for _step in range(300):
			m.advance(0.25)
			if not m.active: break
			var found: bool = false
			for event in m.damage_events:
				if int(event.get("source_type",-1)) != TYPES[faction] or str(event.component) != "direct" or float(event.hp_after) <= 0.0: continue
				check(absf(float(event.hp_before)-float(event.hp_after)-stats.damage) < 0.01,"Faction %d, vague %d : coup réel égal aux dégâts annoncés" % [faction,wave])
				hits += 1;found = true
				break
			if found: break
		m.advance(100000.0)
		for _choice in range(4):
			if m.phase == "bonus": m.choose_bonus(m.bonus_offer[0])
		m.bonuses.clear()
		check(m.prepare_next_wave(),"Vague %d préparée" % (wave+1))
	check(hits >= 4,"Coups réels observés : %d" % hits)
	var leveled := fresh(faction);leveled.buy(SLOT,TYPES[faction]);play_wave(leveled);leveled.prepare_next_wave()
	check(leveled.upgrade(SLOT) and is_equal_approx(leveled.pivot_bonus(leveled.defenders[SLOT]),0.16),"Monter de niveau garde le compteur")

## Revendu puis racheté : le compteur repart à zéro (règle validée).
func verify_sale(faction: int) -> void:
	var m := fresh(faction);m.buy(SLOT,TYPES[faction])
	for _wave in range(3): play_wave(m);m.prepare_next_wave()
	check(is_equal_approx(m.pivot_bonus(m.defenders[SLOT]),0.48),"Trois vagues survivées : +48 %")
	check(m.sell(SLOT) and m.buy(SLOT,TYPES[faction]) and m.pivot_bonus(m.defenders[SLOT]) == 0.0,"Racheté : le compteur repart à zéro")
	play_wave(m);m.prepare_next_wave()
	check(is_equal_approx(m.pivot_bonus(m.defenders[SLOT]),0.16),"Puis il remonte")
	# Deux exemplaires : chacun son compteur.
	var pair := fresh(faction);pair.buy(SLOT,TYPES[faction]);play_wave(pair);pair.prepare_next_wave();pair.buy(SLOT+1,TYPES[faction]);play_wave(pair);pair.prepare_next_wave()
	if not pair.defenders[SLOT+1].is_empty(): check(is_equal_approx(pair.pivot_bonus(pair.defenders[SLOT]),0.32) and is_equal_approx(pair.pivot_bonus(pair.defenders[SLOT+1]),0.16),"Deux Vétérans : deux compteurs")

## Rapports : ceux d'avant la v0.275 se rejouent sans le bonus, les nouveaux avec.
func verify_replay(faction: int) -> void:
	check(not Replay.rules_v275_for("0.274") and Replay.rules_v275_for("0.275") and Replay.rules_v275_for("0.300") and not Replay.rules_v275_for("0.196"),"Bonus conservé à partir de la v0.275 seulement")
	for current in [true,false]:
		var m := Model.new(true)
		m.configure_auxiliary(TYPES[faction]);m.select_faction(faction);m.rng.seed = 11;m.rules_v275 = current;m.rules_v276 = false # rapports 0.274 et 0.275 : dégâts de boutique d'avant la v0.276
		m.buy(SLOT,TYPES[faction]);m.buy(4,faction*3)
		for wave in range(1,11):
			if wave >= 2 and m.defenders[2].is_empty(): m.buy(2,faction*3+1)
			if wave >= 3: m.upgrade(SLOT,0 if int(m.defenders[SLOT].level) == 3 else -1)
			if not m.start(): break
			m.advance(100000.0)
			if m.phase == "bonus": m.choose_bonus(m.bonus_offer[0])
			if m.phase in ["victory","defeat"]: break
			m.prepare_next_wave()
		check(m.phase in ["victory","defeat"],"Partie terminée (%s)" % m.phase)
		var data: Dictionary = JSON.parse_string(JSON.stringify(Report.build(m)))
		data.game_version = "0.275" if current else "0.274"
		check(Replay.verify(data).ok,"Faction %d : rapport de la v%s rejoué à l'identique" % [faction,data.game_version])
		data.game_version = "0.274" if current else "0.275"
		check(not Replay.verify(data).ok,"Faction %d : les deux jeux de règles donnent des parties différentes" % faction)

## La fiche du défenseur sélectionné montre les dégâts renforcés.
func verify_panel(faction: int) -> void:
	var game := Main.new();root.add_child(game);game.set_process(false);game._choose_faction(faction)
	var m = game.model
	m.auxiliary_type = TYPES[faction];m.rng.seed = 11;m.gold = 100000;m.max_hp = 1000000;m.fortress_hp = 1000000
	check(m.buy(SLOT,TYPES[faction]),"Vétéran acheté dans la partie")
	game.selected = SLOT;game.map_view.selected = SLOT;game._update_interface()
	var first: float = m.get_stats(SLOT).damage
	for _wave in range(2): play_wave(m);m.bonuses.clear();m.prepare_next_wave()
	game._update_interface()
	check(is_equal_approx(m.get_stats(SLOT).damage,first*1.32),"Deux vagues survivées : +32 %")
	check(game.details_label.text.contains("Dégâts : %s" % game._number(m.get_stats(SLOT).damage)) or game.details_label.text.contains(game._number(m.get_stats(SLOT).damage)) or game.detail_chips.chips.any(func(chip: Dictionary) -> bool: return chip.icon == "degats_16" and chip.text == game._number(m.get_stats(SLOT).damage)),"Dégâts renforcés dans la fiche : « %s »" % game.details_label.text)
	game.free()

## Aucune autre unité ne dépend de cette mémoire.
func verify_others() -> void:
	for type in range(Model.ROSTER.size()):
		if type in TYPES.values(): continue
		check(not Model.ROSTER[type].has("pivot_bonus"),"Seuls les deux Vétérans ont un bonus par vague (%s)" % Model.ROSTER[type].name)
	for faction in [0,1]:
		var results: Array = []
		for current in [true,false]:
			var m := Model.new(true);m.select_faction(faction);m.rng.seed = 5;m.rules_v275 = current
			m.buy(3,faction*3);m.buy(4,faction*3+1)
			for wave in range(1,11):
				m.start();m.advance(100000.0)
				if m.phase == "bonus": m.choose_bonus(m.bonus_offer[0])
				if m.phase in ["victory","defeat"]: break
				m.prepare_next_wave()
			results.append([m.phase,m.wave,m.fortress_hp,m.gold,"\n".join(m.event_log).md5_text()])
		check(results[0] == results[1],"Sans Vétéran, la partie est la même (faction %d)" % faction)
