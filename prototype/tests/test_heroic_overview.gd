extends SceneTree
## Encart et fiche de l'Héroïque dans l'écran de campagne (v0.267, choix du porteur du 28 novembre 2026 : « Encart + fiche ») : traits possibles des champions,
## bonus héroïques débloqués, nouveautés du chapitre ; encart absent hors de l'onglet Héroïque ; fiche ouverte et fermée sans bloquer l'écran.
const Main = preload("res://scripts/main.gd")
const Overview = preload("res://scripts/heroic_overview.gd")
const Champions = preload("res://scripts/champions.gd")
const Campaign = preload("res://scripts/campaign_data.gd")
const Catalogue = preload("res://scripts/campaign_catalogue.gd")
const Profile = preload("res://scripts/meta_profile.gd")
var checks: int = 0
var failures: int = 0
func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)
func _initialize() -> void: call_deferred("run_checks")

func run_checks() -> void:
	verify_news()
	verify_screen()
	print("HEROIC_OVERVIEW_TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)

func verify_news() -> void:
	check(Overview.new_traits(1) == ["haste","shield"] and Overview.new_traits(3) == ["colossus"] and Overview.new_traits(12).is_empty(),"Traits apparus : deux au chapitre 1, puis un par chapitre")
	var all_traits: Array[String] = []
	for chapter in range(1,21): all_traits.append_array(Overview.new_traits(chapter))
	check(all_traits.size() == Champions.TRAITS.size() and Champions.TRAITS.all(func(id): return id in all_traits),"Chaque trait est annoncé une seule fois")
	check(Overview.new_bonuses(1) == [60,61] and Overview.new_bonuses(15).is_empty(),"Bonus héroïques débloqués : deux au chapitre 1")
	var all_bonuses: Array[int] = []
	for chapter in range(1,21): all_bonuses.append_array(Overview.new_bonuses(chapter))
	check(all_bonuses.size() == Campaign.HEROIC_COUNT,"Chaque bonus héroïque est annoncé une seule fois")
	check(Overview.chapter_news(3).size() == 1 and Overview.chapter_news(11).size() == 2 and Overview.chapter_news(16).size() == 1 and Overview.chapter_news(5).is_empty(),"Nouveautés de règle : rappels (3), deux rappels et troisième choix (11), deux traits (16)")
	check(Overview.listing([2,4,8]) == "2, 4 et 8" and Overview.listing([4,8]) == "4 et 8" and Overview.listing([4]) == "4","Énumération des vagues")
	check(Overview.trait_icon("haste").region == Rect2(0,0,11,11) and Overview.trait_icon("revenant").region == Rect2(132,0,11,11) and Overview.trait_icon("inconnu") == null,"Pictogramme de chaque trait dans la planche de Codex")

func winner(faction: int) -> Profile:
	var profile := Profile.new("")
	for number in range(1,101):
		var id: int = profile.begin_mission(faction,Catalogue.id_for(number),1,10,0)
		profile.credit_mission(id,faction,10,true)
	return profile

func verify_screen() -> void:
	for faction in [0,1]:
		var game = Main.new();root.add_child(game);game.set_process(false)
		game.meta_profile = winner(faction)
		game._open_campaign(faction)
		var menu = game.campaign_menu
		check(not menu.heroic_box.visible and not menu.heroic_button.visible,"Faction %d : pas d'encart héroïque dans l'onglet Normal" % faction)
		menu._difficulty(1);menu._chapter(11)
		var shown: int = menu.heroic_icons.filter(func(icon): return icon.visible).size()
		check(menu.heroic_box.visible and menu.heroic_title.text == "Héroïque · chapitre 11" and shown == Champions.traits_for(11).size(),"Faction %d : encart du chapitre 11 avec les pictogrammes des traits possibles" % faction)
		var news: Array = menu.heroic_news_entries() # lignes illustrées depuis v0.299
		check(news.map(func(entry): return entry.text) == ["Revenant","Pacte de sang","Deux rappels par mission","Choix en plus après la vague 2"] and news[0].hint.begins_with("Nouveau trait · Revenant") and menu.heroic_news_rows.size() == 4 and menu.heroic_bonus_label.text == "12/15 bonus héroïques","Faction %d : nouveautés et bonus du chapitre 11" % faction)
		check(menu.heroic_icons[0].tooltip_text.begins_with("Hâte : "),"Faction %d : effet du trait au survol de son pictogramme" % faction)
		menu._chapter(12)
		var hints: Array = menu.heroic_news_entries().map(func(entry): return entry.hint)
		check(hints.any(func(hint): return hint.begins_with("Nouveau bonus")) and not hints.any(func(hint): return hint.begins_with("Nouveau trait")),"Faction %d : chapitre 12, un nouveau bonus et aucun nouveau trait" % faction)
		menu._chapter(11)
		menu._heroic_detail()
		check(menu.overview.visible and menu.overlay_blocked and menu.overview.chapter == 11,"Faction %d : la fiche du chapitre s'ouvre et bloque l'écran derrière elle" % faction)
		var trait_rows: Array = menu.overview.rows.get_children().filter(func(node): return node.name.begins_with("Trait_"))
		var bonus_rows: Array = menu.overview.rows.get_children().filter(func(node): return node.name.begins_with("Bonus_"))
		check(trait_rows.size() == Champions.traits_for(11).size() and bonus_rows.size() == Campaign.heroic_bonuses_for(11).size(),"Faction %d : une ligne par trait possible et par bonus débloqué" % faction)
		check(menu.overview.rows.get_node("Trait_revenant").text.ends_with("NOUVEAU") and not menu.overview.rows.get_node("Trait_haste").text.ends_with("NOUVEAU"),"Faction %d : nouveauté du chapitre mise en avant" % faction)
		check(menu.overview.heading.text.contains("chapitre 11") and menu.overview.subtitle.text.contains("2, 4 et 8") and menu.overview.note.text.begins_with("3 autres bonus"),"Faction %d : titre, vagues des choix héroïques et bonus à venir" % faction)
		menu.overview.close()
		check(not menu.overview.visible and not menu.overlay_blocked,"Faction %d : la fiche se ferme et rend la main" % faction)
		menu._difficulty(0)
		check(not menu.heroic_box.visible and menu.heroic_icons.all(func(icon): return not icon.visible),"Faction %d : retour à l'onglet Normal sans encart" % faction)
		game.free()
