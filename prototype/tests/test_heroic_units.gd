extends SceneTree
## Récompenses de l'Héroïque (v0.269, décisions du porteur du 28 novembre 2026) : laurier des chapitres héroïques terminés, et unité héroïque unique de fin
## d'Héroïque (Paladin du Rempart, Seigneur de guerre) : catalogue, déblocage, achat unique, niveau 3 au plus, auras, Héroïque seulement, rapport, rejeu, interface.
const Main = preload("res://scripts/main.gd")
const Model = preload("res://scripts/valley_model.gd")
const Shop = preload("res://scripts/shop_catalogue.gd")
const Catalogue = preload("res://scripts/campaign_catalogue.gd")
const Profile = preload("res://scripts/meta_profile.gd")
const Report = preload("res://scripts/run_report.gd")
const Replay = preload("res://tests/report_replay.gd")
var checks: int = 0
var failures: int = 0
func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)
func _initialize() -> void: call_deferred("run_checks")

func run_checks() -> void:
	verify_catalogue()
	verify_model()
	verify_profile_and_screen()
	verify_replay()
	verify_purchase_panel()
	print("HEROIC_UNITS_TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)

func verify_catalogue() -> void:
	var paladin: Dictionary = Shop.heroic_unit_for(0)
	var warlord: Dictionary = Shop.heroic_unit_for(1)
	check(paladin.name == "Paladin du Rempart" and paladin.type == 48 and warlord.name == "Seigneur de guerre" and warlord.type == 49,"Une unité héroïque par faction")
	check(Shop.is_heroic_unit(48) and Shop.is_heroic_unit(49) and not Shop.is_heroic_unit(6) and Shop.for_type(48).name == "Paladin du Rempart","Unités héroïques reconnues par leur type")
	check(Shop.for_faction(0).size() == 20 and Shop.for_faction(1).size() == 20 and Shop.for_faction(0).all(func(card): return not card.get("heroic_unit",false)),"Hors de la boutique : vingt unités par faction, aucune héroïque")
	check(Model.ROSTER[48].name == paladin.name and Model.ROSTER[49].name == warlord.name and Model.ROSTER.size() == 50,"Unités héroïques dans le tableau des défenseurs")
	var p: Dictionary = Model.ROSTER[48];var w: Dictionary = Model.ROSTER[49]
	check(p.price == 150 and p.damage == 40.0 and p.interval == 2.0 and p.range == 2.5 and p.slow_seconds == 1.5 and p.aura_radius == 4.2 and p.aura_bonus == 0.2,"Paladin : valeurs validées")
	check(w.price == 150 and w.damage == 40.0 and w.interval == 2.0 and w.range == 3.0 and w.aura_radius == 4.2 and w.aura_bonus == 0.2 and w.aura_rate == 0.2,"Seigneur de guerre : valeurs validées")
	check(Model.family(48) == -1 and Model.family(49) == -1,"Aucune famille : pas de talents ni de synergies de famille")

func model_for(faction: int, difficulty: int, enabled: bool) -> Model:
	var m := Model.new(true,Model.Maps.for_id("valley_ford"))
	m.configure_difficulty(difficulty)
	if enabled: m.configure_heroic_unit(true)
	m.select_faction(faction);m.gold = 5000
	return m

func verify_model() -> void:
	var normal := Model.new(true,Model.Maps.for_id("valley_ford"))
	check(not normal.configure_heroic_unit(true) and normal.configure_heroic_unit(false),"Pas d'unité héroïque en Normal")
	check(not model_for(0,1,false).available_types().has(48),"Sans déblocage, pas d'unité héroïque dans la mission")
	for faction in [0,1]:
		var hero: int = 48+faction
		var m: Model = model_for(faction,1,true)
		check(m.available_types().size() == 4 and m.available_types()[-1] == hero,"Faction %d : unité héroïque proposée en plus des trois types" % faction)
		check(m.buy(0,hero) and not m.buy(1,hero) and m.purchase_error(1,hero) == "Une seule unité héroïque par mission.","Faction %d : une seule unité héroïque" % faction)
		check(m.upgrade(0) and m.upgrade(0) and m.defenders[0].level == 3 and m.upgrade_error(0,0) == "Unité héroïque : niveau 3 au plus." and not m.upgrade(0,0),"Faction %d : niveau 3 au plus, sans spécialisation" % faction)
		check(not m.configure_auxiliary(hero) and not Model.new(true,Model.Maps.for_id("valley_ford")).configure_auxiliary(hero),"Faction %d : l'unité héroïque n'est pas une option de boutique" % faction)
		var heroic := Model.new(true,Model.Maps.for_id("valley_ford"));heroic.configure_difficulty(1)
		check(not heroic.configure_heroic_upgrades([hero]),"Faction %d : pas d'amélioration héroïque sur l'unité héroïque" % faction)
		# Auras : un défenseur voisin gagne +20 % de dégâts (les deux) et +20 % de cadence (Seigneur de guerre).
		var probe: Model = model_for(faction,1,true)
		var post: int = -1
		var near: int = -1
		for first in range(probe.slots.size()):
			for second in range(probe.slots.size()):
				if first != second and near < 0 and probe.slots[first].distance_to(probe.slots[second]) <= 4.2: post = first;near = second
		check(near >= 0,"Deux emplacements voisins sur la carte d'essai")
		var base: Model = model_for(faction,1,true);base.buy(near,faction*3)
		var aura: Model = model_for(faction,1,true);aura.buy(post,hero);aura.buy(near,faction*3)
		check(is_equal_approx(float(aura.get_stats(near).direct_bonus)-float(base.get_stats(near).direct_bonus),0.20),"Faction %d : aura +20 %% de dégâts au voisin" % faction)
		var expected_interval: float = float(base.get_stats(near).interval)/(1.2 if faction == 1 else 1.0)
		check(is_equal_approx(float(aura.get_stats(near).interval),expected_interval),"Faction %d : cadence %s au voisin" % [faction,"+20 %" if faction == 1 else "inchangée"])
		check(is_equal_approx(float(aura.get_stats(post).direct_bonus),0.0) and is_equal_approx(float(aura.get_stats(post).interval),2.0),"Faction %d : l'unité héroïque ne profite pas de sa propre aura" % faction)

func veteran(faction: int, heroic: int) -> Profile:
	var profile := Profile.new("")
	for number in range(1,101):
		var id: int = profile.begin_mission(faction,Catalogue.id_for(number),1,10,0);profile.credit_mission(id,faction,10,true)
	for number in range(1,heroic+1):
		var id: int = profile.begin_mission(faction,Catalogue.id_for(number,Catalogue.HEROIC),1,10,0);profile.credit_mission(id,faction,10,true)
	return profile

func verify_profile_and_screen() -> void:
	for faction in [0,1]:
		check(not veteran(faction,199).heroic_unit_unlocked(faction) and veteran(faction,200).heroic_unit_unlocked(faction) and not veteran(faction,200).heroic_unit_unlocked(1-faction),"Faction %d : unité héroïque débloquée aux 200 missions héroïques, pour la faction seulement" % faction)
		var game = Main.new();root.add_child(game);game.set_process(false)
		game.meta_profile = veteran(faction,25)
		game._open_campaign(faction)
		var menu = game.campaign_menu
		check(menu.chapter_laurels.all(func(laurel): return not laurel.visible),"Faction %d : aucun laurier dans l'onglet Normal" % faction)
		menu._difficulty(1);menu._chapter(2)
		check(menu.chapter_laurels[0].visible and menu.chapter_laurels[1].visible and not menu.chapter_laurels[2].visible,"Faction %d : laurier sur les chapitres héroïques terminés seulement" % faction)
		check(menu.heroic_chapters_done() == 2 and menu.progress_label.text.ends_with("Chapitres héroïques : 2/20"),"Faction %d : compte des chapitres héroïques terminés" % faction)
		# v0.299 : le laurier suffit, la ligne « Chapitre terminé » des nouveautés disparaît ; la récompense finale devient une carte.
		check(menu.heroic_laurel.visible and not menu.heroic_news_entries().any(func(entry): return str(entry.text).contains("laurier")),"Faction %d : laurier dans l'encart du chapitre terminé" % faction)
		menu._chapter(3)
		check(not menu.heroic_laurel.visible and not menu.heroic_reward.visible,"Faction %d : pas de laurier pour un chapitre en cours" % faction)
		menu._chapter(20)
		var hero: Dictionary = Shop.heroic_unit_for(faction)
		check(menu.heroic_reward.visible and menu.heroic_reward.get_node("Name").text == hero.name and menu.heroic_reward.get_node("Progress").text == "2 / 20 chapitres" and menu.heroic_reward.tooltip_text.contains("Réussissez les 20 chapitres en Héroïque"),"Faction %d : la récompense finale est annoncée au chapitre 20" % faction)
		game.free()

func verify_replay() -> void:
	var m := Model.new(true,Model.Maps.for_id("valley_ford"))
	m.configure_difficulty(1);m.configure_heroic_unit(true);m.select_faction(1)
	m.buy(3,49);m.buy(4,3)
	for wave in range(1,11):
		m.start();m.advance(1000.0)
		for _choice in range(3):
			if m.phase == "bonus": m.choose_bonus(m.bonus_offer[0])
		if m.phase in ["victory","defeat"]: break
		m.prepare_next_wave()
	var report: Dictionary = JSON.parse_string(JSON.stringify(Report.build(m)))
	check(report.get("heroic_unit",false) == true,"Le rapport garde l'unité héroïque")
	var replay: Dictionary = Replay.verify(report)
	check(replay.ok,"Rapport rejouable : %s" % str(replay.get("error","")))
	var older: Dictionary = report.duplicate(true);older.game_version = "0.268"
	check(Replay.verify(older).get("error","") == "Unité héroïque invalide.","Un rapport d'avant la v0.269 ne peut pas porter d'unité héroïque")

func verify_purchase_panel() -> void:
	var game = Main.new();root.add_child(game);game.set_process(false)
	game._choose_faction(0)
	game.model.difficulty = 1;game.model.auxiliary_type = 6;game.model.heroic_unit_enabled = true # mission héroïque simulée (la faction est déjà choisie)
	game.selected = 0;game.map_view.selected = 0
	game._update_interface()
	var shown: Array = game.buy_buttons.filter(func(button): return button.visible)
	check(shown.size() == 5 and game.buy_buttons[4].text.begins_with("Paladin du Rempart") and game.buy_offers[4].limit == 1 and game.buy_offers[4].owned == 0,"Cinq achats possibles : trois types, l'option de boutique et le Paladin (0/1)")
	check(game.buy_buttons[4].position.x+game.buy_buttons[4].size.x <= 930 and game.buy_buttons[3].position.x+game.buy_buttons[3].size.x < game.buy_buttons[4].position.x,"Cinq boutons côte à côte dans le panneau")
	game.free()
