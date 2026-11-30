extends SceneTree
## Dégâts sur la durée affichés dans la boutique (v0.278) : sur la carte et dans « Comparer les chiffres », avec les valeurs du combat et le nom employé dans le panneau de mission.
const Main = preload("res://scripts/main.gd")
const Profile = preload("res://scripts/meta_profile.gd")
const Model = preload("res://scripts/valley_model.gd")
const Shop = preload("res://scripts/shop_catalogue.gd")
## type : [ligne de la carte, cellule de l'unité de base, cellule de l'unité]
const EXPECTED: Dictionary = {
	15:["Brûlure : 8 dégâts après 1 s, puis 8 après 2 s, même hors portée","Aucun","8 + 8 (brûlure)"],
	21:["Brûlure : 11 dégâts après 1 s, puis 11 après 2 s, même hors portée","4,8 + 4,8 (malédiction)","11 + 11 (brûlure)"],
	33:["Malédiction : 4 dégâts après 1 s, puis 4 après 2 s, même hors portée","4,8 + 4,8 (malédiction)","4 + 4 (malédiction)"]
}
const ROW_LABEL: String = "Dégâts après 1 s, puis après 2 s"
var checks: int = 0
var failures: int = 0

func check(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("ÉCHEC : "+text)

func _initialize() -> void: call_deferred("run_checks")

func run_checks() -> void:
	var found: Array[int] = []
	for faction in range(2):
		var scene = Main.new();root.add_child(scene);scene.set_process(false)
		scene.meta_profile = Profile.new("");scene._open_campaign(faction);scene._open_shop(faction)
		var shop = scene.shop_menu
		await process_frame
		for page in range(10):
			shop.page = page;shop.refresh()
			await process_frame
			check(shop.page == page,"Page %d affichée" % (page+1))
			check(shop.page_label.get_line_count() == 1 and shop.page_label.get_minimum_size().y <= shop.page_label.size.y,"Le numéro de page tient sur une ligne : %s" % shop.page_label.text)
			for index in range(shop.cards.size()):
				var card: Dictionary = shop.cards[index];var stats: Label = shop.card_panels[index].get_node("Stats")
				var value: float = float(Model.ROSTER[card.type].get("curse_damage",0.0))
				check(is_equal_approx(value,float(card.stats.get("curse_damage",0.0))),"%s : carte et combat concordent" % card.name)
				check((value > 0.0) == EXPECTED.has(card.type),"%s : unité à dégâts sur la durée attendue" % card.name)
				var line: String = EXPECTED[card.type][0] if value > 0.0 else ""
				check(stats.text.contains("après 1 s") == (value > 0.0) and (value == 0.0 or stats.text.ends_with("\n"+line)),"%s : ligne de la carte (%s)" % [card.name,stats.text])
				check(stats.get_line_count() == stats.text.count("\n")+1 and stats.get_minimum_size().y <= stats.size.y,"%s : chiffres de la carte sans retour à la ligne ni débordement" % card.name)
				check(stats.position.y+stats.get_minimum_size().y <= shop.compare_buttons[index].position.y-shop.card_panels[index].position.y,"%s : chiffres au-dessus du bouton de comparaison" % card.name)
				shop._compare(index)
				await process_frame
				var rows: Array = shop.comparison_rows.filter(func(row): return row[0].visible)
				var burn: Array = rows.filter(func(row): return row[0].text == ROW_LABEL)
				check(burn.size() == (1 if value > 0.0 else 0),"%s : ligne de comparaison présente seulement si l'unité inflige des dégâts sur la durée" % card.name)
				check(not shop.comparison_rows.any(func(row): return not row[0].visible and not row[0].text.is_empty()),"%s : aucune ligne cachée ne garde un texte" % card.name)
				if value > 0.0:
					check(burn[0][1].text == EXPECTED[card.type][1] and burn[0][2].text == EXPECTED[card.type][2],"%s : comparaison %s / %s" % [card.name,burn[0][1].text,burn[0][2].text])
					check(line.begins_with(scene._curse_label(card.type)+" :"),"%s : même nom que dans le panneau de mission" % card.name)
					check(scene._compact_damage(Model.stats_for(card.type),card.type).contains("%s : %s après 1 s et 2 s" % [scene._curse_label(card.type),shop._number(value)]),"%s : même valeur que dans le panneau de mission" % card.name)
					found.append(int(card.type))
				for row in rows:
					for label in row: check(label.get_line_count() == 1 and label.get_minimum_size().y <= label.size.y,"%s : « %s » tient sur sa ligne" % [card.name,label.text])
				check(Rect2(0,0,1280,800).encloses(shop.comparison_panel.get_global_rect()) and shop.comparison_note.position.y >= rows[-1][0].position.y+36,"%s : le comparatif reste dans la fenêtre, sa note sous la dernière ligne" % card.name)
				shop._close_comparison()
		scene.free()
	found.sort()
	check(found == [15,21,33],"Trois unités à dégâts sur la durée : %s" % str(found))
	print("TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)
