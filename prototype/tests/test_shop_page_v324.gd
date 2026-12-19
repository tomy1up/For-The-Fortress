extends SceneTree
## Page de la boutique (v0.324, maquettes de Codex acceptées par le porteur les 12 et 13 décembre 2026) : statistiques en trois cadres
## (7f03353b), conditions de déblocage en jauges (2d6379e6), solde après achat (5a660c50), accès direct aux pages (9983bb49), bandeau de la
## quatrième recrue (4594c35c) et coche de la recrue choisie (867bd4aa). Le rendu ne change ni le profil, ni les règles d'achat, ni le focus.
const ShopScreen = preload("res://scripts/shop_screen.gd")
const Shop = preload("res://scripts/shop_catalogue.gd")
const Profile = preload("res://scripts/meta_profile.gd")
const Catalogue = preload("res://scripts/campaign_catalogue.gd")
const Portraits = preload("res://scripts/portraits.gd")
const ShopMarks = preload("res://scripts/shop_marks.gd")
const ICONS: Array[Texture2D] = [preload("res://assets/ui/icons/or_16.png"),preload("res://assets/ui/icons/degats_16.png"),preload("res://assets/ui/icons/cadence_16.png")]
var checks: int = 0
var failures: int = 0
var tally: Dictionary = {}

func check(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("ÉCHEC : "+text)

func note(key: String) -> void:
	tally[key] = int(tally.get(key,0))+1

func _initialize() -> void: call_deferred("run")

func run() -> void:
	root.size = Vector2i(1280,800)
	for side in range(2):
		await verify_stats(side)
		for sample in [["both",7,240],["gold",10,299],["missions",9,500],["exact",10,300],["blocked",7,240],["owned",200,5000],["owned_poor",200,5000],["near",200,599],["early",0,0],["late",179,100]]:
			await verify_gates(side,sample[0],sample[1],sample[2])
		await verify_gate_update(side)
		await verify_preview(side)
		await verify_preview_devices(side)
		await verify_pages(side)
		await verify_choice(side)
		await verify_check(side)
	for key in ["stats","detail","gate_missions","gate_po","gate_both","gate_none","gate_blocked","gate_owned","gate_update","preview_buy","preview_upgrade","preview_hidden",
			"preview_after_buy","preview_mouse","preview_fallback","page_open","page_refused","page_style","choice_empty","choice_chosen","choice_boosted","choice_blocked",
			"choice_away","check","check_none"]:
		check(tally.get(key,0) > 0,"Cas rencontré : "+key)
	print("Cas rencontrés : ",tally)
	print("SHOP_PAGE_V324_TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)

func profile_with(side: int, wins: int, resource: int) -> Profile:
	var p := Profile.new("")
	p.data.serial = wins
	for number in range(1,wins+1): p.data.banks[side].mission_rewards[Catalogue.id_for(number)] = {"reward":0,"xp":0,"run_id":number}
	p.data.banks[side].resource = resource
	return p

func open_shop(p: Profile, side: int) -> ShopScreen:
	var shop := ShopScreen.new()
	root.add_child(shop)
	shop.open(p,side)
	return shop

func text_width(label: Label) -> float:
	return label.get_theme_font("font").get_string_size(label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,label.get_theme_font_size("font_size")).x

# ---------------------------------------------------------------- statistiques
func verify_stats(side: int) -> void:
	var p := profile_with(side,0,0)
	var shop := open_shop(p,side)
	var before: String = JSON.stringify(p.data)
	for page in range(10):
		shop._turn_page(page-shop.page)
		for index in range(2):
			var card: Dictionary = shop.cards[index]
			var panel: Panel = shop.card_panels[index]
			var tag: String = "Faction %d, %s" % [side,card.id]
			var stats: Label = panel.get_node("Stats")
			check(stats.text.begins_with("Recrutement : %d or de combat" % card.stats.price) and stats.get_theme_color("font_color") == Color.TRANSPARENT and stats.visible,tag+" : texte d'avant gardé, transparent")
			var layer: Control = panel.get_node("StatTiles")
			var values: Array[String] = ["%d or de combat" % card.stats.price,ShopScreen._number(card.stats.damage),ShopScreen._number(card.stats.interval)+" s"]
			for column in range(3):
				var tile: Panel = layer.get_node("Tile%d" % column)
				var style: StyleBoxFlat = tile.get_theme_stylebox("panel")
				var caption: Label = tile.get_node("Caption");var value: Label = tile.get_node("Value");var icon: TextureRect = tile.get_node("Icon")
				check(tile.position == Vector2(24+column*184,201) and tile.size == Vector2(176,46) and style.bg_color == Color("192f28") and style.border_color == Color("39574b") and style.corner_radius_top_left == 4
					and tile.mouse_filter == Control.MOUSE_FILTER_IGNORE and tile.focus_mode == Control.FOCUS_NONE,tag+" : cadre %d à sa place" % column)
				check(icon.texture == ICONS[column] and icon.position == Vector2(9,15),tag+" : pictogramme du cadre %d" % column)
				check(caption.text == ["Recrutement","Dégâts par tir","Entre deux tirs"][column] and caption.position == Vector2(33,2) and caption.get_theme_font_size("font_size") == 13 and caption.get_theme_color("font_color") == Color("b1c8b9"),tag+" : libellé du cadre %d" % column)
				check(value.text == values[column] and value.position == Vector2(33,20) and value.get_theme_font_size("font_size") == 16 and value.get_theme_color("font_color") == (Color("f4d18a") if column == 0 else Color("f1ecd9"))
					and text_width(value) < 140 and text_width(caption) < 140,tag+" : valeur « %s »" % values[column])
			# Même détail que l'ancien texte, nombres sans « ,0 » inutile.
			var lines: PackedStringArray = stats.text.split("\n")
			var detail: String = "\n".join(lines.slice(2))
			var symbol: TextureRect = layer.get_node("DetailIcon")
			check(layer.get_node("Effects").get_child_count() == (0 if detail.is_empty() else 3),tag+" : colonnes des effets seulement avec des dégâts secondaires (v0.330)")
			var expected_tag: String = ShopMarks.area_icons(card.family)[0] if card.stats.has("secondary_damage") else ShopMarks.curse_icon(card.type) if float(card.stats.get("curse_damage",0.0)) > 0.0 else ""
			check(symbol.position == Vector2(24,257) and symbol.texture == (load("res://assets/ui/icons/%s.png" % expected_tag) if not expected_tag.is_empty() else null),tag+" : pictogramme des effets")
			note("stats")
			if not detail.is_empty(): note("detail")
	check(JSON.stringify(p.data) == before,"Faction %d : profil inchangé par les cadres" % side)
	shop.free()

# ---------------------------------------------------------------- conditions de déblocage
func expected_gates(p: Profile, side: int, card: Dictionary) -> Array:
	var bank: Dictionary = p.data.banks[side]
	if p.blocked or p.heroic_upgraded(side,card.id): return []
	var owned: bool = bank.shop_owned.has(card.id) # depuis la v0.330, une recrue acquise montre ce qui manque à son amélioration (b88defd7)
	var result: Array = []
	var wins: int = int(p.campaign_status(side).completed);var needed: int = int(card.get("unlock_missions",0))
	var normal: int = int(p.campaign_status(side).first_hundred)
	if owned and normal < 100: result.append(["heroique_16","Normal · %d / 100 missions" % normal,normal,100,Color("d9b6ff")])
	if not owned and wins < needed: result.append([ShopMarks.LOCK,"%d / %d missions réussies" % [wins,needed],wins,needed,Color("b4d7d1")])
	var missing: int = int(card.po)-int(bank.resource)
	if missing > 0: result.append(["po_16","Il manque %d PO" % missing,int(bank.resource),int(card.po),Color("f6ce83")])
	return result

func expect_gates(shop: ShopScreen, p: Profile, side: int, index: int, tag: String) -> int:
	var card: Dictionary = shop.cards[index]
	var expected: Array = expected_gates(p,side,card)
	var layer: Control = shop.gate_layers[index]
	var live: Array = layer.get_children().filter(func(child: Node) -> bool: return not child.is_queued_for_deletion())
	var kept: int = int(expected.size() == 1 and p.data.banks[side].shop_owned.has(card.id))
	check(shop.status_labels[index].visible == (expected.is_empty() or kept == 1) and (expected.is_empty() or shop.status_marks[index].visible == (kept == 1)),tag+" : statut caché seulement devant des jauges")
	check(shop.buy_buttons[index].disabled == (not (p.heroic_upgrade_error(side,card.id) if p.data.banks[side].shop_owned.has(card.id) else p.shop_error(side,card.id)).is_empty()),tag+" : décision d'achat inchangée")
	if not p.blocked and not p.heroic_upgraded(side,card.id): check(shop.buy_buttons[index].disabled == not expected.is_empty(),tag+" : jauges et bouton disent la même chose")
	var count: int = 0
	for slot in range(kept,kept+expected.size()):
		var item: Array = expected[slot-kept];var x: float = 24.0 if slot == 0 else 308.0
		var mark: Control = layer.get_node_or_null("Mark%d" % slot);var text: Label = layer.get_node_or_null("Text%d" % slot)
		var track: ColorRect = layer.get_node_or_null("Track%d" % slot);var fill: ColorRect = layer.get_node_or_null("Fill%d" % slot)
		var width: int = mini(259,roundi(260.0*float(item[2])/float(item[3])))
		check(mark != null and mark.tag == item[0] and mark.position == Vector2(x,390) and mark.visible,tag+" : pictogramme de la condition %d" % slot)
		check(text != null and text.text == item[1] and text.position == Vector2(x+24,386) and text.get_theme_font_size("font_size") == 15 and text.get_theme_color("font_color") == item[4] and text_width(text) <= 236,tag+" : « %s »" % item[1])
		check(track != null and track.position == Vector2(x,413) and track.size == Vector2(260,4) and track.color == Color("345247"),tag+" : rail de la jauge %d" % slot)
		check((fill != null) == (width > 0) and (fill == null or (fill.position == Vector2(x,413) and fill.size == Vector2(width,4) and fill.color == item[4])),tag+" : remplissage de %d px" % width)
		count += 3+(1 if width > 0 else 0)
	check(live.size() == count,tag+" : rien d'autre dans les jauges")
	for child in live: check(not (child is Control) or child.mouse_filter == Control.MOUSE_FILTER_IGNORE,tag+" : les jauges ignorent la souris")
	return expected.size()

func verify_gates(side: int, mode: String, wins: int, resource: int) -> void:
	var p := profile_with(side,wins,resource)
	p.blocked = mode == "blocked"
	var shop := open_shop(p,side)
	if mode in ["owned","owned_poor"]:
		check(p.buy_shop_unit(side,shop.all_cards[2].id) and p.buy_shop_unit(side,shop.all_cards[3].id) and p.buy_heroic_upgrade(side,shop.all_cards[3].id),"Achats préalables")
	if mode == "owned_poor": # recrues acquises, puis plus de missions ni de PO : l'améliorée garde son statut, l'autre montre ses deux jauges
		p.data.banks[side].mission_rewards.clear();p.data.banks[side].resource = 0;p.data.serial = 0
		shop.refresh()
	var before: String = JSON.stringify(p.data)
	var focus: Control = root.gui_get_focus_owner()
	for page in range(10):
		shop._turn_page(page-shop.page)
		for index in range(2):
			var card: Dictionary = shop.cards[index]
			var shown: int = expect_gates(shop,p,side,index,"Faction %d, %s, %s" % [side,mode,card.id])
			var reasons: Array = expected_gates(p,side,card)
			if p.blocked: note("gate_blocked")
			elif p.data.banks[side].shop_owned.has(card.id): note("gate_owned")
			elif shown == 0: note("gate_none")
			elif shown == 2: note("gate_both")
			elif reasons[0][0] == "po_16": note("gate_po")
			else: note("gate_missions")
	check(JSON.stringify(p.data) == before and root.gui_get_focus_owner() == focus,"Faction %d, %s : profil et focus inchangés" % [side,mode])
	shop.free()

## Sur le même écran : une condition remplie fait disparaître sa jauge, la dernière rend le statut.
func verify_gate_update(side: int) -> void:
	var p := profile_with(side,7,240)
	var shop := open_shop(p,side)
	shop._turn_page(1) # première carte de la page 2 : 10 missions et 300 PO
	check(int(shop.cards[0].get("unlock_missions",0)) == 10 and int(shop.cards[0].po) == 300,"Carte témoin de la mise à jour")
	var tag: String = "Faction %d, mise à jour" % side
	check(expect_gates(shop,p,side,0,tag+", deux conditions") == 2,tag+" : deux jauges")
	for number in range(8,11): p.data.banks[side].mission_rewards[Catalogue.id_for(number)] = {"reward":0,"xp":0,"run_id":number}
	p.data.serial = 10
	shop.refresh()
	check(expect_gates(shop,p,side,0,tag+", PO seules") == 1 and shop.gate_layers[0].get_node("Mark0").tag == "po_16",tag+" : la jauge des PO prend la première place")
	p.data.banks[side].resource = 300
	shop.refresh()
	check(expect_gates(shop,p,side,0,tag+", seuil exact") == 0 and shop.status_labels[0].visible and not shop.buy_buttons[0].disabled,tag+" : au prix exact, plus de jauge et l'achat s'ouvre")
	p.blocked = true
	shop.refresh()
	check(expect_gates(shop,p,side,0,tag+", bloqué") == 0 and shop.status_labels[0].text == "Progression indisponible" and shop.status_marks[0].visible,tag+" : le profil bloqué garde la priorité")
	note("gate_update")
	shop.free()

# ---------------------------------------------------------------- solde après achat
func expect_preview(shop: ShopScreen, p: Profile, side: int, index: int, tag: String) -> void:
	var box: Panel = shop.balance_preview
	var card: Dictionary = shop.cards[index]
	var bank: Dictionary = p.data.banks[side]
	var after: String = "Après amélioration" if bank.shop_owned.has(card.id) else "Après achat"
	var style: StyleBoxFlat = box.get_theme_stylebox("panel")
	check(box.visible and not shop.balance.visible and box.position == Vector2(760,18) and box.size == Vector2(488,82) and style.bg_color == Color("122a21") and style.border_color == Color("496756")
		and style.corner_radius_top_left == 7 and box.mouse_filter == Control.MOUSE_FILTER_IGNORE,tag+" : cadre du solde à la place du solde simple")
	check(box.get_node("Portrait").texture == Portraits.unit(card.type) and box.get_node("Portrait").position == Vector2(12,19) and box.get_node("Portrait").size == Vector2(42,44),tag+" : portrait de la recrue")
	for item in [["UnitName",card.name,Vector2(66,8),16,"eee7d2"],["BalanceCaption","Solde",Vector2(66,32),13,"b0c9b9"],["AfterCaption",after,Vector2(275,32),13,"b0c9b9"],
			["Balance","%d PO" % int(bank.resource),Vector2(66,49),18,"efcf87"],["Arrow","→",Vector2(241,47),19,"acc8b6"],["After","%d PO" % (int(bank.resource)-int(card.po)),Vector2(275,49),18,"f5db9f"]]:
		var label: Label = box.get_node(item[0])
		check(label.text == item[1] and label.position == item[2] and label.get_theme_font_size("font_size") == item[3] and label.get_theme_color("font_color") == Color(item[4]) and text_width(label) <= label.size.x,tag+" : « %s »" % item[1])

func expect_plain(shop: ShopScreen, tag: String) -> void:
	check(not shop.balance_preview.visible and shop.balance.visible,tag+" : solde simple")

func verify_preview(side: int) -> void:
	var base := profile_with(side,200,0)
	for mode in ["buy","upgrade","exact","poor","blocked","done","locked"]:
		for position in range(20):
			var p := Profile.new("")
			p.data = base.data.duplicate(true)
			var card: Dictionary = Shop.for_faction(side)[position]
			p.data.banks[side].resource = 5000
			if mode in ["upgrade","done"]: check(p.buy_shop_unit(side,card.id),"Achat préalable")
			if mode == "done": check(p.buy_heroic_upgrade(side,card.id),"Amélioration préalable")
			if mode == "locked": p.data.banks[side].mission_rewards.clear()
			p.data.banks[side].resource = card.po if mode == "exact" else card.po-1 if mode == "poor" else 2000
			p.blocked = mode == "blocked"
			var shop := open_shop(p,side)
			shop._turn_page(position/2)
			var index: int = position%2
			var tag: String = "Faction %d, %s, %s" % [side,mode,card.id]
			var button: Button = shop.buy_buttons[index]
			var before: String = JSON.stringify(p.data)
			button.grab_focus()
			if button.disabled:
				expect_plain(shop,tag);note("preview_hidden")
			else:
				expect_preview(shop,p,side,index,tag)
				note("preview_upgrade" if p.data.banks[side].shop_owned.has(card.id) else "preview_buy")
				check(JSON.stringify(p.data) == before and root.gui_get_focus_owner() == button,tag+" : profil et focus inchangés par l'aperçu")
				var expected: int = int(p.data.banks[side].resource)-int(card.po)
				shop._buy(index)
				check(int(p.data.banks[side].resource) == expected and shop.balance.text == "%d PO" % expected,tag+" : l'achat laisse le solde annoncé")
				expect_plain(shop,tag+", après achat");note("preview_after_buy")
			shop.free()

## Souris et clavier : le dernier dispositif utilisé décide ; la comparaison et le changement de page rendent le solde simple.
func verify_preview_devices(side: int) -> void:
	var p := profile_with(side,200,5000)
	var shop := open_shop(p,side)
	var tag: String = "Faction %d, dispositifs" % side
	shop.buy_buttons[0].grab_focus()
	expect_preview(shop,p,side,0,tag+", focus")
	shop.buy_buttons[1].mouse_entered.emit()
	expect_preview(shop,p,side,1,tag+", survol de l'autre achat");note("preview_mouse")
	shop.buy_buttons[1].mouse_exited.emit()
	expect_preview(shop,p,side,0,tag+", retour au focus");note("preview_fallback")
	shop.back_button.grab_focus()
	expect_plain(shop,tag+", focus ailleurs")
	shop.buy_buttons[0].mouse_entered.emit()
	expect_preview(shop,p,side,0,tag+", survol")
	shop._turn_page(1)
	expect_plain(shop,tag+", page suivante")
	shop.buy_buttons[0].grab_focus()
	shop._compare(0)
	expect_plain(shop,tag+", comparaison")
	shop.buy_buttons[0].mouse_entered.emit()
	expect_plain(shop,tag+", survol sous le comparatif")
	shop._close_comparison()
	shop.buy_buttons[1].grab_focus()
	expect_preview(shop,p,side,1,tag+", focus après comparaison")
	p.blocked = true
	shop.refresh()
	expect_plain(shop,tag+", profil bloqué")
	shop.free()

# ---------------------------------------------------------------- pages et coche
func expect_page_bar(shop: ShopScreen, side: int, tag: String) -> void:
	check(not shop.page_label.visible and shop.page_label.text.begins_with("Page %d / 10" % (shop.page+1)),tag+" : numéro de page gardé hors écran")
	for item in [[shop.none_button,32,148,"Sans renfort","Sans unité supplémentaire"],[shop.previous_button,188,40,"◀","◀ Précédentes"],[shop.next_button,1050,40,"▶","Suivantes ▶"],[shop.back_button,1098,150,"Retour · Échap","Retour au parcours · Échap"]]:
		var button: Button = item[0]
		check(button.text == item[3] and button.position == Vector2(item[1],744) and button.size == Vector2(item[2],38) and button.accessibility_name == item[4],tag+" : bouton « %s »" % item[3])
	check(shop.none_button.tooltip_text.contains("quatrième recrue"),tag+" : l'infobulle de « Sans renfort » dit le retrait")
	check(shop.previous_button.disabled == (shop.page == 0) and shop.next_button.disabled == (shop.page == 9),tag+" : flèches aux extrémités")
	var chosen: int = shop.profile.selected_shop_type(side)
	for slot in range(10):
		var button: Button = shop.page_buttons[slot]
		var active: bool = slot == shop.page
		var names: Array[String] = []
		var holds: bool = false
		for half in range(2):
			var card: Dictionary = shop.all_cards[slot*2+half]
			var tile: Control = button.get_node("Portrait%d" % half)
			names.append(card.name);holds = holds or card.type == chosen
			check(tile.position == Vector2(2+37*half,3) and tile.size == Vector2(36,42) and not tile.framed and tile.texture == Portraits.unit(card.type) and is_equal_approx(tile.modulate.a,1.0 if active else 0.96),tag+" : portrait %d de la page %d" % [half,slot+1])
		var tip: String = "Page %d / 10 · %s" % [slot+1," et ".join(names)]+(" · Option choisie" if holds else "")
		check(button.tooltip_text == tip and button.accessibility_name == tip,tag+" : infobulle « %s »" % tip)
		check(button.size == Vector2(77,48) and button.position == Vector2(236+81*slot,734 if active else 739) and button.get_rect().end.y <= 790,tag+" : place de la page %d" % (slot+1))
		for state in ["normal","hover","focus","pressed"]:
			var style: StyleBoxFlat = button.get_theme_stylebox(state)
			check(style.bg_color == (Color("3b3925") if active else Color("122a21")) and style.border_color == (Color("ffda7e") if active else Color("aed4be") if state != "normal" else Color("41604b"))
				and style.border_width_top == (2 if active or state == "focus" else 1) and style.corner_radius_top_left == 5,tag+" : style « %s » de la page %d" % [state,slot+1])
		check(button.shortcut == null and button.focus_mode == Control.FOCUS_ALL,tag+" : page %d sans raccourci, au clavier" % (slot+1))
	note("page_style")

func verify_pages(side: int) -> void:
	var p := profile_with(side,0,1000)
	var shop := open_shop(p,side)
	var before: String = JSON.stringify(p.data)
	for target in [0,9,2,7,5,3,8,1,6,4]:
		shop.page_buttons[target].grab_focus()
		shop.page_buttons[target].pressed.emit()
		var tag: String = "Faction %d, page %d" % [side,target+1]
		check(shop.page == target and shop.cards == shop.all_cards.slice(target*2,target*2+2),tag+" : la paire ouvre sa page")
		expect_page_bar(shop,side,tag)
		note("page_open")
	check(JSON.stringify(p.data) == before and p.data.banks[side].shop_selected.is_empty(),"Faction %d : ouvrir une page ne choisit et n'achète rien" % side)
	for node in shop.page_buttons+[shop.choice_band,shop.balance_preview]: check(node.get_index() < shop.comparison_overlay.get_index(),"Faction %d : %s dessiné sous le comparatif" % [side,node.name])
	shop._compare(0)
	for button in shop.page_buttons: check(button.focus_mode == Control.FOCUS_NONE,"Faction %d : pages hors focus sous le comparatif" % side)
	shop.page_buttons[1].pressed.emit()
	check(shop.page == 4,"Faction %d : pas de changement de page sous le comparatif" % side);note("page_refused")
	shop._close_comparison()
	for button in shop.page_buttons: check(button.focus_mode == Control.FOCUS_ALL,"Faction %d : pages rendues au clavier" % side)
	shop.next_button.pressed.emit()
	check(shop.page == 5,"Faction %d : flèche suivante" % side)
	shop.previous_button.pressed.emit()
	check(shop.page == 4,"Faction %d : flèche précédente" % side)
	shop.free()

func expect_choice(shop: ShopScreen, p: Profile, side: int, state: String, tag: String) -> void:
	var unit: int = p.selected_shop_type(side)
	check(shop.choice_note.get_theme_color("font_color") == Color.TRANSPARENT and shop.choice_note.text.begins_with("Trois types habituels"),tag+" : phrase d'avant gardée, transparente")
	for slot in range(4):
		var tile: Control = shop.choice_tiles[slot]
		check(tile.position == Vector2(32+46*slot,117) and tile.size == Vector2(42,44) and tile.texture == Portraits.unit(side*3+slot if slot < 3 else unit),tag+" : case %d du bandeau" % slot)
	check(shop.choice_tiles[3].framed == (unit >= 0) and shop.choice_mark.state == state and shop.choice_mark.get_parent() == shop.choice_tiles[3] and shop.choice_mark.size == Vector2(42,44),tag+" : quatrième case « %s »" % state)
	var title: String = "Progression indisponible" if state == "blocked" else "Aucune recrue supplémentaire" if state == "empty" else Shop.card(p.data.banks[side].shop_selected).name
	check(shop.choice_name.text == title and shop.choice_name.position == Vector2(230,115) and shop.choice_name.get_theme_font_size("font_size") == 17 and shop.choice_name.get_theme_color("font_color") == Color("f1d59d"),tag+" : « %s »" % title)
	check(shop.choice_hint.visible == (state != "blocked") and shop.choice_hint.text == "Choix fixe pendant la mission" and shop.choice_hint.position == Vector2(230,141) and shop.choice_hint.get_theme_color("font_color") == Color("afc8b9"),tag+" : rappel du choix fixe")
	check(shop.choice_band.mouse_filter == Control.MOUSE_FILTER_IGNORE and shop.choice_mark.focus_mode == Control.FOCUS_NONE,tag+" : bandeau sans souris ni focus")
	note("choice_"+state)

func verify_choice(side: int) -> void:
	var p := profile_with(side,100,5000)
	var entries: Array[Dictionary] = Shop.for_faction(side)
	for slot in [0,1]: check(p.buy_shop_unit(side,entries[slot].id),"Achat préalable")
	var shop := open_shop(p,side)
	for step in ["empty","chosen","away","boosted","switch","removed","blocked"]:
		match step:
			"chosen": shop._select(0)
			"away": shop._turn_page(9)
			"boosted": check(p.buy_heroic_upgrade(side,entries[0].id),"Amélioration préalable");shop.refresh()
			"switch": shop._turn_page(-9);shop._select(1)
			"removed": shop._none()
			"blocked": shop._select(0);p.blocked = true;shop.refresh()
		var state: String = "blocked" if step == "blocked" else "empty" if step in ["empty","removed"] else "boosted" if step == "boosted" else "chosen"
		expect_choice(shop,p,side,state,"Faction %d, %s" % [side,step])
		if step == "away": note("choice_away")
	shop.free()

func verify_check(side: int) -> void:
	var p := profile_with(side,200,100000)
	var shop := open_shop(p,side)
	for position in range(20):
		var card: Dictionary = shop.all_cards[position]
		check(p.buy_shop_unit(side,card.id) and p.select_shop_unit(side,card.id),"Achat et choix")
		for target in [position/2,(position/2+1)%10]:
			shop._turn_page(target-shop.page)
			var tag: String = "Faction %d, %s vu page %d" % [side,card.id,target+1]
			var dot: Control = shop.chosen_check
			check(dot.visible and dot.get_parent() == shop.page_buttons[position/2] and dot.position == Vector2(20+37*(position%2),45) and dot.mouse_filter == Control.MOUSE_FILTER_IGNORE and dot.global_position.y+10 < 800,tag+" : une coche sous le portrait choisi")
			var count: int = 0
			for button in shop.page_buttons: count += button.get_children().filter(func(child: Node) -> bool: return child is ShopScreen.ChosenCheck).size()
			check(count == 1,tag+" : une seule coche")
			expect_page_bar(shop,side,tag)
			note("check")
	# Une amélioration seule ne choisit rien ; le retrait et le profil bloqué effacent la coche.
	shop._none()
	check(not shop.chosen_check.visible and shop.chosen_check.get_parent() == null,"Faction %d : pas de coche sans choix" % side)
	check(p.buy_heroic_upgrade(side,shop.all_cards[3].id),"Amélioration sans choix")
	shop.refresh()
	check(not shop.chosen_check.visible,"Faction %d : une amélioration ne pose pas de coche" % side)
	check(p.select_shop_unit(side,shop.all_cards[3].id),"Choix")
	p.blocked = true
	shop.refresh()
	check(not shop.chosen_check.visible,"Faction %d : pas de coche sur un profil bloqué" % side);note("check_none")
	shop.free()
