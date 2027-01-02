extends SceneTree
## Cartes et aperçus de la boutique (v0.330) : dix maquettes de Codex du 14 décembre 2026, accord du porteur le 19 décembre 2026.
## Rôle et famille en images, grille des dégâts secondaires et pastilles améliorées (a82cae22), conditions de l'amélioration (b88defd7),
## renfort envisagé ou retrait, un seul aperçu actif, retour à la carte survolée.
const ShopScreen = preload("res://scripts/shop_screen.gd")
const Profile = preload("res://scripts/meta_profile.gd")
const Catalogue = preload("res://scripts/campaign_catalogue.gd")
const Model = preload("res://scripts/valley_model.gd")
const MapView = preload("res://scripts/valley_view.gd")
const Portraits = preload("res://scripts/portraits.gd")
const ROLES := "cadence degats rebond explosion portee degats cadence explosion prix_recrue brulure portee degats cadence explosion prix_recrue brulure cibles execution perce_armure si_rapides rebond execution perce_armure si_rapides ralentissement marque soutien ralentissement marque soutien butin si_pres_entree forteresse explosion_mort xp butin si_pres_entree forteresse explosion_mort xp"
const TITLES: Dictionary = {9:"Explosion à l’impact",39:"Explosion si la cible meurt sous 4 s",44:"Explosion si la cible meurt sous 4 s",40:"Dégâts croissants par vague",45:"Dégâts croissants par vague"}
var checks: int = 0
var failures: int = 0
var seen: Dictionary = {}

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok: failures += 1;push_error("ÉCHEC : "+message)

func _initialize() -> void: run.call_deferred()
func run() -> void:
	root.size = Vector2i(1280,800)
	await process_frame
	for side in range(2):
		verify_cards(side)
		verify_conditions(side)
		verify_slot(side)
		await verify_priority(side)
	check(seen.keys().size() == 4,"Les quatre formes de ligne ont été rencontrées : %s" % seen)
	print("SHOP_CARDS_V330_TESTS checks=%d failures=%d" % [checks,failures])
	quit(1 if failures > 0 else 0)

func profile_with(side: int, wins: int, resource: int) -> Profile:
	var p := Profile.new("");p.data.serial = wins
	for n in range(1,wins+1): p.data.banks[side].mission_rewards[Catalogue.id_for(n)] = {"reward":0,"xp":0,"run_id":n}
	p.data.banks[side].resource = resource
	return p

func open_shop(p: Profile, side: int) -> ShopScreen:
	var shop := ShopScreen.new();root.add_child(shop);shop.open(p,side);return shop

func number(value: float) -> String: return str(snappedf(value,0.0001)).trim_suffix(".0").replace(".",",")

func is_line(label: Label, text: String, at: Vector2, width: float, size: int, ink: String) -> bool:
	return label != null and label.text == text and label.position == at and label.size.x >= width and label.get_theme_font_size("font_size") == size and label.get_theme_color("font_color") == Color(ink) and label.get_theme_font("font").get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x < width and label.mouse_filter == Control.MOUSE_FILTER_IGNORE

func texts(node: Node) -> Array: return node.find_children("*","Label",true,false).map(func(label): return label.text)

# Cartes, recrues de base puis améliorées
func verify_cards(side: int) -> void:
	var p := profile_with(side,200,1000000);var shop := open_shop(p,side)
	for card in shop.all_cards: check(p.buy_shop_unit(side,card.id),"%s débloquée" % card.name)
	for boosted in [false,true]:
		for n in range(0 if not boosted else 1,20,2 if boosted else 20): # une recrue améliorée par page
			if boosted: check(p.buy_heroic_upgrade(side,shop.all_cards[n].id),"%s améliorée" % shop.all_cards[n].name)
		var before := JSON.stringify(p.data)
		for page in range(10):
			shop.page = page;shop.refresh()
			for index in range(2):
				var card: Dictionary = shop.cards[index];var panel: Panel = shop.card_panels[index];var up: bool = boosted and index == 1
				var tag: String = "%s, %s" % [card.name,"améliorée" if up else "de base"]
				var role: String = ROLES.split(" ")[card.type-6];var width: int = 16 if role.begins_with("si_") else 24
				var icon: TextureRect = panel.get_node("RoleIcon")
				check(icon.texture == load("res://assets/ui/icons/%s_%d.png" % [role,width]) and icon.texture != null and icon.position+icon.size*0.5 == Vector2(36,83) and icon.size == Vector2(width,width),tag+" : pictogramme du rôle")
				check(is_line(panel.get_node("Role"),TITLES.get(card.type,card.role),Vector2(56,70),365,19,"f3dca7"),tag+" : rôle « %s »" % panel.get_node("Role").text)
				var family: Dictionary = Model.ROSTER[card.family]
				# Défenseurs du même arbre (décision du porteur, 2 janvier 2027) : deux exemplaires de l'unité de base, deux de la recrue en doré.
				var right: float = 24+208
				for copy in range(4):
					var frame: Panel = panel.get_node("Copy%d" % copy);var added: bool = copy >= 2;var style: StyleBoxFlat = frame.get_theme_stylebox("panel")
					check(frame.get_child(0).texture == Portraits.unit(card.type if added else card.family) and frame.get_child(0).texture != null and not frame.get_child(0).framed and frame.size == Vector2(38,38) and frame.position == Vector2([236,277,340,381][copy],333),tag+" : exemplaire %d" % copy)
					check(style.border_color == Color("f0c75e" if added else "4f8270") and style.bg_color == Color("4a3f22" if added else "1b3a31") and style.border_width_left == (2 if added else 1),tag+" : cadre de l'exemplaire %d" % copy)
					check(frame.position.x > right,tag+" : exemplaire %d détaché de ce qui le précède" % copy);right = frame.position.x+frame.size.x
				check(panel.get_node_or_null("Copy4") == null,tag+" : quatre exemplaires, pas plus")
				check(is_line(panel.get_node("TreeCaption"),"Défenseurs du même arbre",Vector2(24,340),208,15,"b8d2c4") and is_line(panel.get_node("TreePlus"),"+",Vector2(315,338),24,20,"f0c75e") and is_line(panel.get_node("TreeLimit"),"2 max. de chaque",Vector2(434,340),150,15,"f3dca7"),tag+" : libellés de la ligne")
				check(not texts(panel).has("Talents partagés avec"),tag+" : ancienne ligne retirée")
				var phrase: Label = panel.get_node("Talents")
				check(phrase.text.contains(family.name) and phrase.get_theme_color("font_color") == Color.TRANSPARENT,tag+" : phrase complète gardée, transparente")
				# Dégâts secondaires : mêmes colonnes avant et après.
				var row: Control = shop.effect_rows[index];var hits: Array = [float(card.stats.damage)];var wanted: Array = []
				if card.stats.has("secondary_damage"):
					seen["rebond" if card.family == 3 else "voisin"] = true;hits.append(float(card.stats.secondary_damage))
					wanted = ["Dégâts par rebond" if card.family == 3 else "Dégâts par voisin",number(hits[1]),str(card.stats.secondary_cap)+(" autre cible max." if card.stats.secondary_cap == 1 else " autres cibles max.")]
				elif float(card.stats.get("curse_damage",0.0)) > 0.0:
					hits.append(float(card.stats.curse_damage))
					wanted = ["Brûlure" if card.type in MapView.FIRE_CURSE_TYPES else "Malédiction",number(hits[1]),"Après 1 s, puis après 2 s"];seen[wanted[0]] = true
				check(shop.stat_layers[index].get_child_count() == 5,tag+" : trois cadres, un pictogramme et une seule ligne d'effets")
				check(row.get_parent() == shop.stat_layers[index] and row.get_child_count() == wanted.size()+(hits.size() if up else 0),tag+" : rien d'autre sur la ligne")
				if not wanted.is_empty(): check(is_line(row.get_node("Title"),wanted[0],Vector2(47,253),146,14,"eee9dc") and is_line(row.get_node("Base"),wanted[1],Vector2(217,253),71,15,"eee9dc") and is_line(row.get_node("Note"),wanted[2],Vector2(386,253),182,14,"eee9dc"),tag+" : colonnes %s" % [texts(row)])
				check(shop.stat_layers[index].get_node("Tile1/Value").text == number(hits[0]),tag+" : dégâts du Normal gardés")
				for line in range(2):
					var pill: Panel = row.get_node_or_null("Pill%d" % line)
					check((pill != null) == (up and line < hits.size()),tag+" : pastille %d" % line)
					if pill == null: continue
					var style: StyleBoxFlat = pill.get_theme_stylebox("panel")
					check(Rect2(pill.position,pill.size) == Rect2(300,[219,252][line],76,25) and style.bg_color == Color("392d4c") and style.border_color == Color("9873b9") and texts(pill) == [number(hits[line]*1.3)] and pill.get_child(0).tag == "heroique_16",tag+" : pastille de %s" % [texts(pill)])
					check(is_line(pill.get_child(1),number(hits[line]*1.3),Vector2(25,1),50,15,"ebd0ff") and pill.tooltip_text == "Héroïque et Mythique · %s dégâts" % number(hits[line]*1.3),tag+" : texte de la pastille")
				check(shop.status_labels[index].get_theme_color("font_color") == Color("e6c6ff" if up else "dedbc4"),tag+" : teinte du statut")
		check(JSON.stringify(p.data) == before,"Faction %d : consulter ne change pas le profil" % side)
	p.data.banks[side].resource = 0;shop.page = 0;shop.refresh()
	check(shop.gate_layers[1].get_child_count() == 0 and shop.status_labels[1].visible and shop.gate_layers[0].has_node("Mark1"),"Faction %d : sans PO, une jauge pour la recrue à améliorer, aucune pour la recrue améliorée" % side)
	p.blocked = true;shop.refresh()
	check(shop.effect_rows[1].get_node_or_null("Pill0") == null and shop.status_labels[1].get_theme_color("font_color") == Color("dedbc4"),"Faction %d : profil bloqué, sans violet" % side)
	shop.free()

# Conditions de l'amélioration d'une recrue acquise
func verify_conditions(side: int) -> void:
	for wins in [0,80,99,100,200]:
		var p := profile_with(side,200,1000000);var shop := open_shop(p,side)
		for card in shop.all_cards: check(p.buy_shop_unit(side,card.id),"%s débloquée" % card.name)
		for n in range(wins+1,201): p.data.banks[side].mission_rewards.erase(Catalogue.id_for(n))
		for resource in [0,100,2000]:
			p.data.banks[side].resource = resource
			for page in range(10):
				shop.page = page;shop.refresh()
				for index in range(2):
					var card: Dictionary = shop.cards[index];var layer: Control = shop.gate_layers[index]
					var tag: String = "%s, %d missions, %d PO" % [card.name,wins,resource]
					var closed: bool = wins < 100;var poor: bool = resource < card.po
					check(shop.buy_buttons[index].disabled == (closed or poor),tag+" : le bouton et les jauges disent la même chose")
					check(shop.status_labels[index].visible == not (closed and poor) and shop.status_marks[index].visible == not (closed and poor) and shop.status_labels[index].text == "Débloquée définitivement",tag+" : mention de possession")
					var at: int = 0 if poor else 1
					for item in [[closed,at,"Normal · %d / 100 missions" % wins,"heroique_16","d9b6ff",wins/100.0],[poor,1,"Il manque %d PO" % (int(card.po)-resource),"po_16","f6ce83",resource/float(card.po)]]:
						if not item[0]: continue
						var slot: int = item[1];var x: float = [24.0,308.0][slot];var width: int = mini(259,roundi(260*item[5]))
						check(is_line(layer.get_node_or_null("Text%d" % slot),item[2],Vector2(x+24,386),236,15,item[4]) and layer.get_node("Mark%d" % slot).tag == item[3],tag+" : « %s » à la place %d" % [item[2],slot])
						var fill: ColorRect = layer.get_node_or_null("Fill%d" % slot)
						check((fill == null and width == 0) or (fill != null and Rect2(fill.position,fill.size) == Rect2(x,413,width,4) and fill.color == Color(item[4])),tag+" : jauge de %d px" % width)
					check(layer.find_children("Text*","Label",false,false).size() == int(closed)+int(poor),tag+" : rien de trop")
					if closed or poor:
						var status: Label = shop.status_labels[index]
						check(status.position.x+status.get_theme_font("font").get_string_size(status.text,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x < 308,tag+" : la mention ne touche pas la jauge")
		shop.free()

## Bandeau attendu : `title` vide sans aperçu. Le solde projeté et l'aperçu du renfort ne se montrent jamais ensemble.
func expect(shop: ShopScreen, title: String, hint: String, balance_for: String, tag: String) -> void:
	var slot: Node = shop.choice_band.get_node_or_null("SlotPreview")
	check((slot != null) == (not title.is_empty()) and shop.choice_name.visible == title.is_empty() and shop.choice_hint.visible == title.is_empty(),tag+" : bandeau « %s »" % title)
	check(shop.balance_preview.visible == (not balance_for.is_empty()) and shop.balance.visible == balance_for.is_empty() and (balance_for.is_empty() or shop.balance_preview.get_node("UnitName").text == balance_for),tag+" : solde projeté « %s »" % balance_for)
	if slot == null: return
	var lines: Array = slot.find_children("*","Label",true,false);var wanted: Array = ["→"]+(["+"] if title == "Sans renfort" else [])+[title,hint]
	check(lines.map(func(label): return label.text) == wanted,tag+" : %s" % [texts(slot)])
	check(is_line(lines[0],"→",Vector2(223,126),37,24,"8cdaea") and is_line(lines[-2],title,Vector2(312,115),560,17,"8cdaea") and is_line(lines[-1],hint,Vector2(312,140),410,14,"b9d1c5"),tag+" : places et teintes")
	var tile: Control = slot.get_node("SlotTile")
	check(Rect2(tile.position,tile.size) == Rect2(255,117,42,44) and tile.framed,tag+" : case envisagée")

# Renfort envisagé, remplacement et retrait
func verify_slot(side: int) -> void:
	var p := profile_with(side,200,1000000);var shop := open_shop(p,side);var cards: Array = shop.all_cards
	shop.select_buttons[0].mouse_entered.emit();expect(shop,"","","","Faction %d, recrue à débloquer : bouton inactif" % side)
	for card in cards: check(p.buy_shop_unit(side,card.id),"%s débloquée" % card.name)
	shop.refresh();shop.none_button.mouse_entered.emit();expect(shop,"","","","Faction %d, case déjà libre" % side)
	for chosen in [-1,3]:
		if chosen >= 0: check(p.select_shop_unit(side,cards[chosen].id),"Renfort choisi")
		var before := JSON.stringify(p.data)
		for n in range(20):
			shop.page = n/2;shop.refresh()
			var button: Button = shop.select_buttons[n%2];var tag: String = "%s envisagée, choix %d" % [cards[n].name,chosen]
			for way in ["souris","focus"]:
				if way == "souris": button.mouse_entered.emit()
				else: button.grab_focus()
				if n == chosen: expect(shop,"","","",tag+" : déjà choisie")
				else:
					expect(shop,cards[n].name,"Aperçu du renfort" if chosen < 0 else "Aperçu du remplacement","",tag)
					check(shop.choice_band.get_node("SlotPreview/SlotTile").texture == Portraits.unit(cards[n].type),tag+" : portrait")
				check(shop.choice_tiles[3].texture == (Portraits.unit(cards[chosen].type) if chosen >= 0 else null) and shop.choice_mark.state == ("empty" if chosen < 0 else "chosen"),tag+" : le choix enregistré garde sa case")
				if way == "souris": button.mouse_exited.emit()
				else: shop.back_button.grab_focus()
				expect(shop,"","","",tag+", sortie")
		check(JSON.stringify(p.data) == before,"Faction %d : l'aperçu ne change pas le profil" % side)
	shop.none_button.grab_focus();expect(shop,"Sans renfort","Aperçu du retrait","","Faction %d, retrait" % side)
	check(shop.choice_band.get_node("SlotPreview/SlotTile").texture == null and shop.choice_mark.state == "chosen","Faction %d, retrait : case libre, coche gardée" % side)
	shop._none();expect(shop,"","","","Faction %d, retrait fait" % side)
	check(p.data.banks[side].shop_selected.is_empty() and shop.choice_name.text == "Aucune recrue supplémentaire","Faction %d : retirée au clic" % side)
	shop.page = 0;shop.refresh()
	shop.select_buttons[0].mouse_entered.emit();shop._select(0);expect(shop,"","","","Faction %d, choix fait" % side)
	check(p.data.banks[side].shop_selected == cards[0].id,"Faction %d : choisie au clic" % side)
	# Toute transition annule l'aperçu.
	shop.select_buttons[1].mouse_entered.emit();shop._turn_page(1);expect(shop,"","","","Faction %d, page suivante" % side)
	shop.select_buttons[1].mouse_entered.emit();shop._compare(0);expect(shop,"","","","Faction %d, comparatif" % side)
	shop.select_buttons[1].mouse_entered.emit();expect(shop,"","","","Faction %d, sous le comparatif" % side)
	shop._close_comparison();shop.select_buttons[1].mouse_entered.emit();p.blocked = true;shop.refresh()
	check(shop.choice_band.get_node_or_null("SlotPreview") == null and not shop.choice_hint.visible and shop.choice_name.text == "Progression indisponible","Faction %d, profil bloqué : le bandeau le dit" % side)
	shop.free()

func point(target: Control) -> void:
	var event := InputEventMouseMotion.new()
	event.position = target.get_global_rect().get_center() if target != null else Vector2(620,710)
	event.global_position = event.position;event.relative = Vector2.ONE
	root.push_input(event,true)

# Dernière action, puis retour à ce qui reste actif, avec de vrais mouvements de souris
func verify_priority(side: int) -> void:
	var p := profile_with(side,200,1000000);var shop := open_shop(p,side);var cards: Array = shop.all_cards
	for card in cards: check(p.buy_shop_unit(side,card.id),"%s débloquée" % card.name)
	p.select_shop_unit(side,cards[19].id)
	for page in range(9):
		shop.page = page;shop.refresh();await process_frame
		var choice: Button = shop.select_buttons[1-page%2];var buy: Button = shop.buy_buttons[page%2]
		var envisaged: String = shop.cards[1-page%2].name;var bought: String = shop.cards[page%2].name;var tag: String = "Faction %d, page %d" % [side,page+1]
		for other in [[choice,envisaged,"Aperçu du remplacement"],[shop.none_button,"Sans renfort","Aperçu du retrait"]]:
			point(other[0]);check(other[0].is_hovered(),tag+" : vraiment survolé");expect(shop,other[1],other[2],"",tag+", survol")
			buy.grab_focus();expect(shop,"","",bought,tag+", focus sur l'achat")
			check(shop.card_panels[page%2].has_node("HeroicGain"),tag+" : gains sur la carte")
			buy.release_focus();expect(shop,other[1],other[2],"",tag+", retour au survol")
			check(not shop.card_panels[page%2].has_node("HeroicGain"),tag+" : gains retirés")
			point(buy);expect(shop,"","",bought,tag+", survol de l'achat")
			other[0].grab_focus();expect(shop,other[1],other[2],"",tag+", focus sur le choix")
			other[0].release_focus();expect(shop,"","",bought,tag+", retour à l'achat survolé")
			other[0].grab_focus();point(null);expect(shop,other[1],other[2],"",tag+", le focus garde son aperçu")
			point(buy);point(null);expect(shop,other[1],other[2],"",tag+", la souris partie, retour au focus")
			other[0].release_focus();expect(shop,"","","",tag+", plus rien")
	# Après un changement de page, quitter un bouton ne ranime pas l'aperçu de celui qui a encore le focus.
	shop.page = 0;shop.refresh();shop.select_buttons[0].grab_focus();shop.buy_buttons[0].mouse_entered.emit();shop._turn_page(1)
	shop.buy_buttons[0].mouse_exited.emit();expect(shop,"","","","Faction %d, sortie après un changement de page" % side)
	shop.select_buttons[0].release_focus()
	# Un bouton inactif ne prend pas la main.
	shop.page = 9;shop.refresh();await process_frame
	shop.buy_buttons[0].grab_focus();point(shop.select_buttons[1])
	check(shop.select_buttons[1].disabled,"Faction %d : la recrue choisie a son bouton inactif" % side)
	expect(shop,"","",shop.cards[0].name,"Faction %d, survol d'un bouton inactif" % side)
	point(null);shop.free()
