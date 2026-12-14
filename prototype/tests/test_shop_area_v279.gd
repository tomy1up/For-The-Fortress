extends SceneTree
## Explosion ou rebond de l'unité de base dans « Comparer les chiffres » (v0.279), même quand l'unité de boutique n'en a pas ; valeurs du combat, aucune ligne qui déborde.
const Main = preload("res://scripts/main.gd")
const Profile = preload("res://scripts/meta_profile.gd")
const Model = preload("res://scripts/valley_model.gd")
const Shop = preload("res://scripts/shop_catalogue.gd")
## Unités sans explosion ni rebond face à une unité de base qui en a.
const WITHOUT: Array[int] = [15,30,32,39,16,17,18,20,27,28,29,34,35,41,42,43,44,45]
const BASE_CELLS: Dictionary = {2:["10,8","2 maximum","1"],3:["8","1 maximum","1"],4:["9,6","3 maximum","1"]}
const VOLATILE: Array[int] = [39,44]
var checks: int = 0
var failures: int = 0

func check(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("ÉCHEC : "+text)

func _initialize() -> void: call_deferred("run_checks")

func run_checks() -> void:
	var without: Array[int] = []
	for faction in range(2):
		var scene = Main.new();root.add_child(scene);scene.set_process(false)
		scene.meta_profile = Profile.new("");scene._open_campaign(faction);scene._open_shop(faction)
		var shop = scene.shop_menu
		await process_frame
		for page in range(10):
			shop.page = page;shop.refresh()
			for index in range(shop.cards.size()):
				var card: Dictionary = shop.cards[index];var base: Dictionary = Model.ROSTER[card.family];var unit: Dictionary = Model.ROSTER[card.type]
				var expected: int = 4+(3 if base.has("secondary_damage") or unit.has("secondary_damage") else 0)+(1 if float(unit.get("curse_damage",0.0)) > 0.0 else 0)
				shop._compare(index)
				await process_frame
				var rows: Array = shop.comparison_table
				check(rows.size() == expected,"%s : %d lignes attendues, %d affichées" % [card.name,expected,rows.size()])
				check(rows[1][1] == shop._number(base.damage) and rows[1][2] == shop._number(unit.damage),"%s : le tir principal reste en deuxième ligne" % card.name)
				if base.has("secondary_damage"):
					var titles: Array[String] = ["Dégâts du rebond" if card.family == 3 else "Dégâts sur chaque voisin","Autres ennemis touchés","Distance du rebond" if card.family == 3 else "Rayon de l’explosion"]
					var cells: Array = ["Aucun","Aucun","—"]
					if unit.has("secondary_damage"): cells = [shop._number(unit.secondary_damage),"%d maximum" % unit.secondary_cap,shop._number(unit.radius)]
					elif int(card.type) in VOLATILE: cells = ["80 (à la mort de la cible)","Tous dans le rayon","1,4"]
					for row in range(3):
						check(rows[4+row][0] == titles[row] and rows[4+row][1] == BASE_CELLS[int(card.family)][row] and rows[4+row][2] == cells[row],"%s : %s, %s face à %s" % [card.name,titles[row],rows[4+row][1],rows[4+row][2]])
					if not unit.has("secondary_damage"): without.append(int(card.type))
				check((int(card.type) in VOLATILE) == (float(unit.get("volatile_damage",0.0)) > 0.0),"%s : réaction en chaîne connue" % card.name)
				# Depuis la v0.325 : contenu lu dans le tableau logique ; l'habillage (maquettes de Codex) renomme ou remplace certaines lignes.
				for row in shop.comparison_rows:
					for label in row:
						if label.visible: check(label.get_line_count() == 1 and label.get_minimum_size().y <= label.size.y and label.get_minimum_size().x <= label.size.x,"%s : « %s » tient sur sa ligne" % [card.name,label.text])
				var bottom: float = 0.0
				for node in shop.comparison.layer.find_children("*","Control",true,false):
					if node.is_visible_in_tree() and node.get_parent() == shop.comparison.layer and node != shop.comparison.switcher: bottom = maxf(bottom,node.position.y+node.size.y)
				check(shop.comparison_close.position.y >= bottom-38.0,"%s : habillage au-dessus du bouton de retour" % card.name)
				check(Rect2(0,0,1280,800).encloses(shop.comparison_panel.get_global_rect()) and shop.comparison_panel.get_global_rect().encloses(shop.comparison_close.get_global_rect()),"%s : le comparatif reste dans la fenêtre" % card.name)
				check(range(rows.size(),8).all(func(row): return not shop.comparison_rows[row][0].visible and shop.comparison_rows[row][0].text.is_empty()),"%s : aucune ligne vide ne garde un texte" % card.name)
				shop._close_comparison()
		scene.free()
	without.sort();var sorted: Array[int] = WITHOUT.duplicate();sorted.sort()
	check(without == sorted,"Dix-huit unités sans explosion ni rebond face à une unité de base qui en a : %s" % str(without))
	# La règle affichée pour la réaction en chaîne est celle du combat : 80 dégâts à chaque voisin du rayon, sans limite de nombre.
	for type in VOLATILE: check(is_equal_approx(Model.ROSTER[type].volatile_damage,80.0) and is_equal_approx(Model.ROSTER[type].volatile_radius,1.4),"Type %d : explosion à la mort" % type)
	print("TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)
