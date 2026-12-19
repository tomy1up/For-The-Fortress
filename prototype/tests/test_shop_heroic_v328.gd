extends SceneTree
## Amélioration héroïque dans la boutique (v0.328), maquettes de Codex acceptées provisoirement par le porteur le 14 décembre 2026 :
## gains sur la carte avant l'achat (77960339), pastille du comparatif (95b85672) et son infobulle de dégâts (fb90b233).
const ShopScreen = preload("res://scripts/shop_screen.gd")
const Profile = preload("res://scripts/meta_profile.gd")
const Catalogue = preload("res://scripts/campaign_catalogue.gd")
const Model = preload("res://scripts/valley_model.gd")
var checks: int = 0
var failures: int = 0
var seen: Dictionary = {}

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok: failures += 1;push_error("ÉCHEC : "+message)

func _initialize() -> void: run.call_deferred()
func run() -> void:
	await process_frame
	for side in range(2):
		verify_card_gain(side)
		verify_comparison(side)
		verify_closed(side)
		await process_frame
	check(seen == {"seul":true,"voisin":true,"rebond":true,"durée":true},"Les quatre formes de gain ont été rencontrées : %s" % seen)
	print("SHOP_HEROIC_V328_TESTS checks=%d failures=%d" % [checks,failures])
	quit(1 if failures > 0 else 0)

func number(value: float) -> String: return str(snappedf(value,0.0001)).trim_suffix(".0").replace(".",",")

func profile_with(side: int, wins: int, resource: int) -> Profile:
	var p := Profile.new("")
	p.data.serial = wins
	for n in range(1,wins+1): p.data.banks[side].mission_rewards[Catalogue.id_for(n)] = {"reward":0,"xp":0,"run_id":n}
	p.data.banks[side].resource = resource
	return p

func open_shop(p: Profile, side: int) -> ShopScreen:
	var shop := ShopScreen.new();root.add_child(shop);shop.open(p,side);return shop

## Lignes attendues, recalculées depuis le catalogue : niveau 1 et +30 %.
func expected(card: Dictionary) -> Array:
	var rows: Array = [["Impact direct",float(card.stats.damage)]]
	if float(card.stats.get("secondary_damage",0.0)) > 0.0: rows.append(["Par rebond" if card.family == 3 else "Par voisin",float(card.stats.secondary_damage)])
	if float(card.stats.get("curse_damage",0.0)) > 0.0: rows.append([("Brûlure" if card.type in ShopScreen.MapView.FIRE_CURSE_TYPES else "Malédiction")+" × 2",float(card.stats.curse_damage)])
	return rows.map(func(row): return [row[0],number(row[1]),number(row[1]*1.3)])

func texts(node: Node) -> Array:
	var result: Array = []
	for child in node.find_children("*","Label",true,false): result.append(child.text)
	return result

## État visible d'une carte, pour vérifier qu'elle est rendue à l'identique.
func card_look(shop: ShopScreen, index: int) -> Array:
	return [shop.status_labels[index].visible,shop.status_labels[index].text,shop.status_marks[index].visible,shop.status_marks[index].tag,shop.detail_labels[index].visible,
		shop.stat_layers[index].get_node("Tile1").visible,shop.card_panels[index].get_node_or_null("HeroicGain") == null,shop.balance.visible,shop.balance_preview.visible]

func verify_card_gain(side: int) -> void:
	var p := profile_with(side,200,100000)
	var shop := open_shop(p,side)
	for card in shop.all_cards: check(p.buy_shop_unit(side,card.id),"%s débloquée" % card.name)
	p.data.banks[side].resource = 1540
	shop.refresh()
	var before := JSON.stringify(p.data)
	for page in range(10):
		shop._open_page(page)
		for index in range(2):
			var card: Dictionary = shop.cards[index];var button: Button = shop.buy_buttons[index]
			var rest: Array = card_look(shop,index);var other: Array = card_look(shop,1-index)
			check(button.tooltip_text.is_empty() and button.accessibility_description.begins_with("+30 % à tous les dégâts"),"%s : phrase gardée pour l'accessibilité, sans infobulle en double" % card.name)
			for way in ["mouse","focus"]:
				if way == "mouse": button.mouse_entered.emit()
				else: button.grab_focus()
				var tag: String = "%s (%s)" % [card.name,way]
				var gain: Control = shop.card_panels[index].get_node_or_null("HeroicGain")
				check(gain != null and gain.mouse_filter == Control.MOUSE_FILTER_IGNORE,"%s : gains affichés" % tag)
				if gain == null: continue
				var rows: Array = expected(card)
				var tile: Panel = gain.get_node("Tile")
				check(tile.position == Vector2(208,201) and tile.size == Vector2(176,46) and tile.get_theme_stylebox("panel").bg_color == Color("392d4c") and tile.get_theme_stylebox("panel").border_color == Color("9873b9"),"%s : cadre violet à la place des dégâts" % tag)
				check(texts(tile) == ["Dégâts par tir","%s  →  %s" % [rows[0][1],rows[0][2]]],"%s : %s" % [tag,texts(tile)])
				var lines: Array = texts(gain);lines = lines.slice(2)
				var wanted: Array = []
				if rows.size() == 2:
					if card.stats.has("secondary_cap"):
						seen["rebond" if card.family == 3 else "voisin"] = true
						wanted.append("%s   %s  →  %s   ·   %d %s" % [rows[1][0],rows[1][1],rows[1][2],card.stats.secondary_cap,"autre cible max." if card.stats.secondary_cap == 1 else "autres cibles max."])
					else:
						seen["durée"] = true
						wanted.append("%s   %s  →  %s   ·   après 1 s, puis après 2 s" % [rows[1][0].trim_suffix(" × 2"),rows[1][1],rows[1][2]])
				else: seen["seul"] = true
				wanted.append("Héroïque et Mythique   ·   +30 % de dégâts")
				check(lines == wanted,"%s : lignes %s" % [tag,lines])
				for label in gain.find_children("*","Label",true,false): check(label.get_theme_font("font").get_string_size(label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,label.get_theme_font_size("font_size")).x <= label.size.x,"%s : « %s » tient dans sa place" % [tag,label.text])
				check(not shop.status_labels[index].visible and not shop.status_marks[index].visible and not shop.stat_layers[index].get_node("Tile1").visible and shop.detail_labels[index].visible == (rows.size() == 1),"%s : valeurs remplacées, pas superposées" % tag)
				check(shop.balance_preview.visible and shop.balance_preview.get_node("After").text == "%d PO" % (1540-int(card.po)),"%s : solde prévu" % tag)
				check(card_look(shop,1-index).slice(0,7) == other.slice(0,7),"%s : l'autre carte ne change pas" % tag)
				if way == "mouse": button.mouse_exited.emit()
				else: shop.back_button.grab_focus()
				check(card_look(shop,index) == rest,"%s : carte rendue à ses valeurs" % tag)
	# Changer de page, ouvrir le comparatif ou acheter pendant l'aperçu ne laisse rien derrière.
	shop._open_page(0)
	var plain: Array = card_look(shop,0)
	shop.buy_buttons[0].mouse_entered.emit();shop._turn_page(1)
	check(card_look(shop,0).slice(2,7) == plain.slice(2,7),"Page suivante pendant l'aperçu : carte normale")
	shop._open_page(0);shop.buy_buttons[0].mouse_entered.emit();shop._compare(0)
	check(shop.card_panels[0].get_node_or_null("HeroicGain") == null,"Comparatif ouvert pendant l'aperçu : carte normale")
	shop._close_comparison()
	check(JSON.stringify(p.data) == before,"Faction %d : l'aperçu ne change pas le profil" % side)
	var bought: Dictionary = shop.cards[0]
	shop.buy_buttons[0].mouse_entered.emit();shop._buy(0)
	check(p.heroic_upgraded(side,bought.id) and shop.card_panels[0].get_node_or_null("HeroicGain") == null and shop.status_labels[0].visible and shop.status_labels[0].text == "+30 % de dégâts · Héroïque et Mythique","%s : améliorée, l'aperçu laisse la place au statut" % bought.name)
	shop.buy_buttons[0].mouse_exited.emit();shop.buy_buttons[0].mouse_entered.emit()
	check(shop.card_panels[0].get_node_or_null("HeroicGain") == null,"%s : plus d'aperçu une fois améliorée" % bought.name)
	shop.free()

## Recrue à acheter, ou amélioration encore fermée : pas de gains affichés, et l'infobulle dit pourquoi.
func verify_closed(side: int) -> void:
	var p := profile_with(side,50,100000)
	var shop := open_shop(p,side)
	shop.buy_buttons[0].mouse_entered.emit()
	check(shop.balance_preview.visible and shop.card_panels[0].get_node_or_null("HeroicGain") == null,"Faction %d : recrue à débloquer, sans gains héroïques" % side)
	shop.buy_buttons[0].mouse_exited.emit()
	check(p.buy_shop_unit(side,shop.cards[0].id),"Faction %d : recrue débloquée" % side)
	shop.refresh();shop.buy_buttons[0].mouse_entered.emit()
	check(shop.buy_buttons[0].disabled and shop.card_panels[0].get_node_or_null("HeroicGain") == null and shop.buy_buttons[0].tooltip_text.contains("100 missions"),"Faction %d : Héroïque fermé, condition en infobulle" % side)
	shop.free()

func chips_are(shop: ShopScreen, units: Array, tag: String) -> void:
	for side in range(2):
		var chip: Node = shop.comparison.layer.get_node_or_null("Chip%d" % side);var box: Node = shop.comparison.layer.get_node_or_null("Gain%d" % side)
		check((chip != null) == (units[side] != null) and (box != null) == (units[side] != null),"%s : pastille de la colonne %d" % [tag,side])
		if chip == null or box == null: continue
		var unit: Dictionary = units[side];var rows: Array = expected(unit)
		check(shop.comparison_headers[side+1].text == unit.name and chip.position == Vector2(528+300*side,69) and chip.size == Vector2(76,28) and texts(chip) == ["+30 %"] and chip.tooltip_text.is_empty() and chip.accessibility_name.begins_with(unit.name),"%s : pastille de %s" % [tag,unit.name])
		var wanted: Array = ["Héroïque et Mythique"]
		for row in rows: wanted.append_array([row[0],row[1],"→",row[2]])
		check(texts(box) == wanted,"%s : dégâts de %s %s" % [tag,unit.name,texts(box)])
		check(not box.visible and box.size == Vector2(302,42+25*rows.size()) and box.position.x == 302+324*side and box.mouse_filter == Control.MOUSE_FILTER_IGNORE,"%s : infobulle cachée au départ" % tag)
		check(box.position.y+box.size.y <= 69 and shop.comparison_panel.position.y+box.position.y >= 6 and shop.comparison_panel.position.x+box.position.x+box.size.x <= 1280,"%s : infobulle dans l'écran, au-dessus de la pastille" % tag)

func verify_comparison(side: int) -> void:
	var p := profile_with(side,200,1000000)
	var shop := open_shop(p,side)
	var cards: Array = shop.all_cards
	for n in range(cards.size()):
		check(p.buy_shop_unit(side,cards[n].id),"%s débloquée" % cards[n].name)
		if n % 2 == 1: check(p.buy_heroic_upgrade(side,cards[n].id),"%s améliorée" % cards[n].name)
	var before := JSON.stringify(p.data)
	for r in [2,3]:
		check(p.select_shop_unit(side,cards[r].id),"%s choisie" % cards[r].name)
		for pair in [false,true]:
			for n in range(cards.size()):
				shop.comparison.requested = pair;shop.page = n/2;shop.refresh();shop._compare(n%2)
				if pair: shop.comparison.requested = true;shop._show_comparison(n)
				var paired: bool = pair and n != r
				check(shop.comparison.paired == paired,"%s face à %s" % [cards[n].name,cards[r].name])
				chips_are(shop,[cards[r] if paired and r % 2 == 1 else null,cards[n] if n % 2 == 1 else null],"%s face à %s (%s)" % [cards[n].name,cards[r].name,pair])
				check(not texts(shop.comparison.layer).has("Amélioration acquise"),"%s : la mention du pied est retirée" % cards[n].name)
				shop._close_comparison()
	# Deux pastilles : une seule infobulle à la fois, et le focus reprend la sienne quand la souris part.
	shop.page = 2;shop.refresh();shop._compare(1);shop.comparison.requested = true;shop._show_comparison(5)
	var layer: Control = shop.comparison.layer
	var boxes: Array = [layer.get_node("Gain0"),layer.get_node("Gain1")];var chips: Array = [layer.get_node("Chip0"),layer.get_node("Chip1")]
	var shown := func() -> Array: return boxes.map(func(box): return box.visible)
	for side_chip in range(2):
		chips[side_chip].mouse_entered.emit();check(shown.call() == [side_chip == 0,side_chip == 1],"Survol de la pastille %d" % side_chip)
		chips[side_chip].mouse_exited.emit();check(shown.call() == [false,false],"Fin du survol %d" % side_chip)
	chips[0].grab_focus();check(shown.call() == [true,false],"Focus de la pastille de gauche")
	chips[1].mouse_entered.emit();check(shown.call() == [false,true],"La souris prend le relais du focus")
	chips[1].mouse_exited.emit();check(shown.call() == [true,false],"Le focus retrouve son infobulle")
	shop._step_comparison(1)
	check(shop.comparison.layer != layer and shop.comparison_close.has_focus() and shop.comparison.layer.find_children("Gain*","Panel",false,false).all(func(box): return not box.visible),"Changer de fiche referme l'infobulle")
	p.data.banks[side].shop_selected = JSON.parse_string(before).banks[side].shop_selected
	check(JSON.stringify(p.data) == before,"Faction %d : le comparatif ne change pas le profil" % side)
	shop.free()
