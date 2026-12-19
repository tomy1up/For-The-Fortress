extends SceneTree
## Amélioration héroïque des unités de boutique (v0.268, décisions du porteur du 28 novembre 2026) : une unité déjà achetée s'améliore au prix de son achat,
## une fois l'Héroïque ouvert pour la faction ; +30 % à tous ses dégâts en Héroïque et en Mythique, rien en Normal ; profil, combat, rapport, rejeu, boutique.
const Profile = preload("res://scripts/meta_profile.gd")
const Shop = preload("res://scripts/shop_catalogue.gd")
const Catalogue = preload("res://scripts/campaign_catalogue.gd")
const Model = preload("res://scripts/valley_model.gd")
const Report = preload("res://scripts/run_report.gd")
const Replay = preload("res://tests/report_replay.gd")
const ShopScreen = preload("res://scripts/shop_screen.gd")
var checks: int = 0
var failures: int = 0
func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)
func _initialize() -> void: call_deferred("run_checks")

func run_checks() -> void:
	verify_profile()
	verify_model()
	verify_replay()
	verify_shop_screen()
	print("HEROIC_UPGRADES_TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)

func cleanup(path: String) -> void:
	for suffix in ["",".bak",".tmp"]:
		if FileAccess.file_exists(path+suffix): DirAccess.remove_absolute(path+suffix)

## Profil qui a réussi `normal` missions du Normal (PO réelles des premières victoires).
func veteran(faction: int, normal: int, path: String = "") -> Profile:
	var profile := Profile.new(path)
	for number in range(1,normal+1):
		var id: int = profile.begin_mission(faction,Catalogue.id_for(number),Catalogue.reward_po_for(number,0),10,0)
		profile.credit_mission(id,faction,10,true)
	return profile

func verify_profile() -> void:
	for faction in [0,1]:
		var card: Dictionary = Shop.for_faction(faction)[0]
		var young: Profile = veteran(faction,20)
		check(young.buy_shop_unit(faction,card.id),"Faction %d : unité de boutique achetée" % faction)
		var before: int = int(young.data.banks[faction].resource)
		check(young.heroic_upgrade_error(faction,card.id).contains("Héroïque est ouvert") and not young.buy_heroic_upgrade(faction,card.id) and int(young.data.banks[faction].resource) == before,"Faction %d : pas d'amélioration avant l'ouverture de l'Héroïque" % faction)
		var path: String = "user://test_heroic_upgrades_%d_%d.json" % [faction,Time.get_ticks_usec()]
		cleanup(path)
		var p: Profile = veteran(faction,100,path)
		var other: Dictionary = Shop.for_faction(faction)[1]
		check(p.heroic_upgrade_error(faction,card.id).begins_with("Débloquez"),"Faction %d : une unité non achetée ne s'améliore pas" % faction)
		check(p.buy_shop_unit(faction,card.id),"Faction %d : achat avant l'amélioration" % faction)
		var resource: int = int(p.data.banks[faction].resource)
		check(p.buy_heroic_upgrade(faction,card.id) and int(p.data.banks[faction].resource) == resource-int(card.po) and p.heroic_upgraded(faction,card.id),"Faction %d : amélioration au prix de la boutique (%d PO)" % [faction,int(card.po)])
		check(p.heroic_upgraded_types(faction) == [int(card.type)] and p.heroic_upgraded_types(1-faction).is_empty(),"Faction %d : type amélioré propre à la faction" % faction)
		check(not p.buy_heroic_upgrade(faction,card.id) and p.heroic_upgrade_error(faction,card.id).contains("déjà"),"Faction %d : une seule amélioration par unité" % faction)
		check(not p.buy_heroic_upgrade(faction,Shop.for_faction(1-faction)[0].id),"Faction %d : pas d'amélioration d'une unité de l'autre camp" % faction)
		p.data.banks[faction].resource = 0
		check(p.buy_shop_unit(faction,other.id) == false and p.heroic_upgrade_error(faction,other.id).begins_with("Débloquez"),"Faction %d : sans PO, ni achat ni amélioration" % faction)
		var reloaded := Profile.new(path)
		check(reloaded.error.is_empty() and reloaded.heroic_upgraded(faction,card.id),"Faction %d : amélioration conservée dans la sauvegarde" % faction)
		cleanup(path)
		# Validation : clé facultative, identifiants possédés et du bon camp seulement.
		var data: Dictionary = p.data.duplicate(true)
		check(Profile.valid(data),"Profil amélioré valide")
		var bare: Dictionary = data.duplicate(true);bare.banks[faction].erase("shop_heroic")
		check(Profile.valid(bare),"Profil sans amélioration (ancien format) toujours valide")
		var unowned: Dictionary = data.duplicate(true);unowned.banks[faction].shop_heroic[other.id] = 10
		var wrong: Dictionary = data.duplicate(true);wrong.banks[faction].shop_heroic = {card.id:-5}
		var odd: Dictionary = data.duplicate(true);odd.banks[faction].shop_heroic = [card.id]
		check(not Profile.valid(unowned) and not Profile.valid(wrong) and not Profile.valid(odd),"Amélioration d'une unité non possédée, prix négatif ou mauvais format refusés")

func armed(difficulty: int, upgrades: Array, faction: int = 0) -> Model:
	var type: int = int(Shop.for_faction(faction)[0].type)
	var m := Model.new(true,Model.Maps.for_id("valley_ford"))
	m.configure_difficulty(difficulty)
	if not upgrades.is_empty(): m.configure_heroic_upgrades(upgrades)
	m.configure_auxiliary(type);m.select_faction(faction)
	m.gold = 5000;m.buy(3,type)
	return m

func verify_model() -> void:
	for faction in [0,1]:
		var type: int = int(Shop.for_faction(faction)[0].type)
		var normal := Model.new(true,Model.Maps.for_id("valley_ford"))
		check(not normal.configure_heroic_upgrades([type]),"Faction %d : aucune amélioration héroïque en Normal" % faction)
		var heroic := Model.new(true,Model.Maps.for_id("valley_ford"));heroic.configure_difficulty(1)
		check(not heroic.configure_heroic_upgrades([0]) and not heroic.configure_heroic_upgrades([type,type]) and not heroic.configure_heroic_upgrades("x"),"Faction %d : seuls des types de boutique distincts" % faction)
		var plain: Model = armed(1,[],faction)
		var boosted: Model = armed(1,[type],faction)
		var base: Dictionary = plain.get_stats(3);var stats: Dictionary = boosted.get_stats(3)
		check(is_equal_approx(float(stats.direct_bonus)-float(base.direct_bonus),0.30) and is_equal_approx(float(stats.secondary_bonus)-float(base.secondary_bonus),0.30) and is_equal_approx(float(stats.curse_bonus)-float(base.curse_bonus),0.30),"Faction %d : +30 %% à tous les dégâts de l'unité améliorée" % faction)
		check(float(stats.damage) > float(base.damage) and is_equal_approx(float(stats.interval),float(base.interval)) and is_equal_approx(float(stats.range),float(base.range)),"Faction %d : seuls les dégâts changent" % faction)
		check(boosted.heroic_upgrade_bonus(faction*3) == 0.0 and boosted.heroic_upgrade_bonus(faction*3+1) == 0.0,"Faction %d : les unités de base ne sont pas concernées" % faction)
		check(boosted.heroic_upgrade_bonus(type) == 0.30 and plain.heroic_upgrade_bonus(type) == 0.0,"Faction %d : bonus seulement pour un type amélioré" % faction)

func verify_replay() -> void:
	var type: int = int(Shop.for_faction(0)[0].type)
	var m := Model.new(true,Model.Maps.for_id("valley_ford"))
	m.configure_difficulty(1);m.configure_heroic_upgrades([type]);m.configure_auxiliary(type);m.select_faction(0)
	m.buy(3,type);m.buy(4,0)
	for wave in range(1,11):
		m.start();m.advance(1000.0)
		for _choice in range(3):
			if m.phase == "bonus": m.choose_bonus(m.bonus_offer[0])
		if m.phase in ["victory","defeat"]: break
		m.prepare_next_wave()
	check(m.phase in ["victory","defeat"],"Partie d'essai terminée (%s)" % m.phase)
	var report: Dictionary = JSON.parse_string(JSON.stringify(Report.build(m)))
	check(Array(report.get("heroic_upgrades",[])).map(func(value): return int(value)) == [type],"Le rapport garde les améliorations héroïques")
	var replay: Dictionary = Replay.verify(report)
	check(replay.ok,"Rapport rejouable : %s" % str(replay.get("error","")))
	var older: Dictionary = report.duplicate(true);older.game_version = "0.267"
	check(Replay.verify(older).get("error","") == "Améliorations héroïques invalides.","Un rapport d'avant la v0.268 ne peut pas porter d'amélioration")
	var without: Dictionary = report.duplicate(true);without.erase("heroic_upgrades")
	check(not Replay.verify(without).ok,"Retirer l'amélioration change la partie rejouée")

func verify_shop_screen() -> void:
	var faction: int = 1
	var card: Dictionary = Shop.for_faction(faction)[0]
	var screen = ShopScreen.new();root.add_child(screen)
	var young: Profile = veteran(faction,20);young.buy_shop_unit(faction,card.id)
	screen.open(young,faction)
	# v0.302 (maquette de Codex d44c12ec) : « Améliorer », cadenas fermé dans le bouton tant que l'Héroïque n'est pas ouvert ; infobulle inchangée.
	check(screen.buy_buttons[0].text == "Améliorer · %d PO" % int(card.po) and screen.buy_marks[0].tag == "lock" and screen.buy_buttons[0].disabled and screen.buy_buttons[0].tooltip_text.contains("Héroïque est ouvert"),"Boutique : amélioration annoncée mais fermée avant l'Héroïque")
	var p: Profile = veteran(faction,100);p.buy_shop_unit(faction,card.id)
	screen.open(p,faction)
	check(not screen.buy_buttons[0].disabled and screen.buy_buttons[0].accessibility_description.begins_with("+30 %"),"Boutique : amélioration proposée une fois l'Héroïque ouvert")
	var resource: int = int(p.data.banks[faction].resource)
	screen._buy(0)
	check(p.heroic_upgraded(faction,card.id) and int(p.data.banks[faction].resource) == resource-int(card.po),"Boutique : le bouton achète l'amélioration")
	check(screen.buy_buttons[0].text == "Amélioration acquise" and screen.buy_buttons[0].disabled and screen.status_labels[0].text == "+30 % de dégâts · Héroïque et Mythique" and screen.status_marks[0].tag == "heroique_16","Boutique : unité marquée comme améliorée")
	check(screen.buy_buttons[1].text.begins_with("Débloquer"),"Boutique : une unité non achetée garde son bouton d'achat")
	screen.free()
