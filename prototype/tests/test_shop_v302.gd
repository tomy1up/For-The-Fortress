extends SceneTree
## Boutique, seconde moitié du lot 5 « Boutique et talents » (v0.302, branchement demandé par le porteur : « Oui, v0.302 »).
## Maquettes de Codex acceptées pour le prototype le 3 décembre 2026 : états des recrues (d44c12ec) et avantages et compromis du comparatif
## (1980a4b5). Rendu seulement : aucune règle ni valeur de jeu ne change, le profil n'est jamais modifié par l'affichage. Scénarios repris
## des scripts d'atelier de Codex, puis étendus à toutes les pages de la boutique et à d'autres profils.
const ShopScreen = preload("res://scripts/shop_screen.gd")
const ShopMarks = preload("res://scripts/shop_marks.gd")
const Shop = preload("res://scripts/shop_catalogue.gd")
const Profile = preload("res://scripts/meta_profile.gd")
const Catalogue = preload("res://scripts/campaign_catalogue.gd")
const Model = preload("res://scripts/valley_model.gd")
const MapView = preload("res://scripts/valley_view.gd")

## Réglages écrits dans les maquettes de Codex (et non relus dans le jeu, pour qu'une constante modifiée par erreur soit vue).
const ICON_ROOT := "res://assets/ui/icons/"
const STATUS := Rect2(24,392,544,28)
const STATUS_SHIFT := 32.0
const BUY_MARK := Vector2(16,13)
const CHOSEN_MARK := Vector2(14,9)
const HEROIC_TEXT := "+30 % de dégâts · Héroïque et Mythique"
const STATES: Array[String] = ["blocked","early","low","choice","hero_ready","hero_done"]
const MORE_STATES: Array[String] = ["hero_poor","blocked_owned"] # au-delà des maquettes : amélioration sans PO, profil bloqué après achats
## Relevé de Codex sur la v0.294 (design/essais/etats_boutique_v0294/Mesures.json) : identifiant, motif du statut, motif du bouton d'achat,
## option choisie, achat inactif, choix inactif, statut.
const CODEX_CASES: Dictionary = {
	"0_blocked":[["alliance.scout","lock","",false,true,true,"Progression indisponible"],["alliance.musketeer","lock","",false,true,true,"Progression indisponible"]],
	"0_early":[["alliance.sentinel","lock","po_16",false,true,true,"Dès 10 missions réussies"],["alliance.marksman","lock","po_16",false,true,true,"Dès 20 missions réussies"]],
	"0_low":[["alliance.scout","po_16","po_16",false,true,true,"PO insuffisantes"],["alliance.musketeer","po_16","po_16",false,true,true,"PO insuffisantes"]],
	"0_choice":[["alliance.scout","possedee_24","lock",true,true,true,"Débloquée définitivement"],["alliance.musketeer","","po_16",false,false,true,""]],
	"0_hero_ready":[["alliance.scout","possedee_24","po_16",false,false,false,"Débloquée définitivement"],["alliance.musketeer","","po_16",false,false,true,""]],
	"0_hero_done":[["alliance.scout","heroique_16","",true,true,true,"+30 % de dégâts · Héroïque et Mythique"],["alliance.musketeer","","po_16",false,false,true,""]],
	"1_blocked":[["horde.tracker","lock","",false,true,true,"Progression indisponible"],["horde.grenadier","lock","",false,true,true,"Progression indisponible"]],
	"1_early":[["horde.watcher","lock","po_16",false,true,true,"Dès 10 missions réussies"],["horde.javelin","lock","po_16",false,true,true,"Dès 20 missions réussies"]],
	"1_low":[["horde.tracker","po_16","po_16",false,true,true,"PO insuffisantes"],["horde.grenadier","po_16","po_16",false,true,true,"PO insuffisantes"]],
	"1_choice":[["horde.tracker","possedee_24","lock",true,true,true,"Débloquée définitivement"],["horde.grenadier","","po_16",false,false,true,""]],
	"1_hero_ready":[["horde.tracker","possedee_24","po_16",false,false,false,"Débloquée définitivement"],["horde.grenadier","","po_16",false,false,true,""]],
	"1_hero_done":[["horde.tracker","heroique_16","",true,true,true,"+30 % de dégâts · Héroïque et Mythique"],["horde.grenadier","","po_16",false,false,true,""]]}
const ROW_NAMES: Array[String] = ["Recrutement","Dégâts directs","Intervalle de tir","Portée"]
const ROW_ICONS: Array[String] = ["or","degats","cadence","portee"]
const BADGE_X := 754.0
const BADGE_SIZE := Vector2(18,16)
const GAIN: Array[String] = ["244338","83bda5","daf4cb"]
const TRADEOFF: Array[String] = ["4a312e","d69988","ffcab8"]
const COMPARED_CARDS := 40 # relevé de Codex : 40 fiches et 235 lignes
const COMPARED_ROWS := 235

var checks := 0
var failures := 0
var reached: Array[String] = [] # parties menées à leur terme (une erreur d'exécution arrête une fonction sans compter d'échec)
var seen: Dictionary = {} # états rencontrés, pour vérifier que chaque cas de la maquette a été exercé

func _initialize() -> void: call_deferred("run")

func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		if failures <= 40: push_error(message)

func run() -> void:
	verify_lock()
	await verify_codex_cases()
	await verify_all_pages()
	await verify_comparison()
	await verify_redraw()
	verify_export()
	check(reached == ["cadenas","maquette","pages","comparatif","redessin","export"],"Toutes les parties vont à leur terme : %s" % str(reached))
	print("SHOP_V302_TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)

# --- Dessins attendus ------------------------------------------------------------------------------------------------------------------------
func lock_plan() -> Array:
	var ink := Color("e2be86")
	return [["arc",Vector2(8,7),3.2,PI,TAU,12,ink,1.5,true],["line",Vector2(4.8,7),Vector2(4.8,8.5),ink,1.5,true],
		["line",Vector2(11.2,7),Vector2(11.2,8.5),ink,1.5,true],["rect",Rect2(3.2,8,9.6,6),ink,false,1.4],["circle",Vector2(8,11),0.8,ink,true,-1.0,false]]

func badge_plan(good: bool) -> Array:
	var inks: Array[String] = GAIN if good else TRADEOFF
	var plan: Array = [["box",Rect2(0,0,18,16),Color(inks[0]),Color(inks[1]),4,1],["line",Vector2(5,8),Vector2(13,8),Color(inks[2]),1.8,true]]
	if good: plan.append(["line",Vector2(9,4),Vector2(9,12),Color(inks[2]),1.8,true])
	return plan

## Motif posé comme `place` dans le script de Codex : enfant de `parent`, transparent à la souris, à sa taille native.
func mark_is(mark: Control, parent: Node, tag: String, at: Vector2) -> bool:
	if mark == null or mark.get_parent() != parent or mark.mouse_filter != Control.MOUSE_FILTER_IGNORE or mark.focus_mode != Control.FOCUS_NONE: return false
	if tag.is_empty(): return not mark.visible and mark.plan().is_empty()
	var width: int = 24 if tag.ends_with("_24") else 16
	var plan: Array = lock_plan() if tag == "lock" else [["texture",load(ICON_ROOT+tag+".png"),Vector2.ZERO,Color.WHITE]]
	return mark.visible and mark.position == at and mark.size == Vector2(width,width) and mark.plan() == plan

func text_width(control: Control, text: String) -> float:
	return control.get_theme_font("font").get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,control.get_theme_font_size("font_size")).x

func verify_lock() -> void:
	check(ShopMarks.lock_plan() == lock_plan(),"Cadenas fermé : trait de 16 px en #E2BE86, comme la maquette")
	var mark := ShopMarks.Mark.new()
	check(not mark.visible and mark.plan().is_empty() and mark.mouse_filter == Control.MOUSE_FILTER_IGNORE,"Un motif sans étiquette ne dessine rien")
	mark.show_tag("lock",Vector2(3,4))
	check(mark.visible and mark.position == Vector2(3,4) and mark.size == Vector2(16,16) and mark.plan() == lock_plan(),"Le cadenas se pose à 16 px")
	mark.show_tag("possedee_24",Vector2(5,6))
	check(mark.size == Vector2(24,24) and mark.plan() == [["texture",load(ICON_ROOT+"possedee_24.png"),Vector2.ZERO,Color.WHITE]],"Un motif de 24 px garde sa taille")
	mark.show_tag("",Vector2.ZERO)
	check(not mark.visible and mark.plan().is_empty(),"Le motif disparaît sans étiquette")
	mark.free()
	var badge := ShopMarks.Benefit.new()
	check(not badge.visible and badge.plan().is_empty() and badge.mouse_filter == Control.MOUSE_FILTER_PASS and badge.size == BADGE_SIZE,"Pastille cachée tant qu'aucun écart n'est montré")
	for good in [true,false]:
		badge.show_change(-1 if good else 1,good,154.0)
		check(badge.visible and badge.plan() == badge_plan(good) and badge.position == Vector2(BADGE_X,161) and badge.tooltip_text == ("Avantage de l’unité de boutique" if good else "Contrepartie de l’unité de boutique"),"Pastille %s" % ("+" if good else "−"))
	badge.show_change(0,true,154.0)
	check(not badge.visible and badge.plan().is_empty() and badge.tooltip_text.is_empty(),"Pas de pastille sans écart")
	badge.free()
	reached.append("cadenas")

# --- États des recrues (d44c12ec) --------------------------------------------------------------------------------------------------------------
func make_profile(side: int, wins: int) -> Profile:
	var profile := Profile.new("")
	for mission in range(1,wins+1):
		var id: int = profile.begin_mission(side,Catalogue.id_for(mission),Catalogue.reward_po_for(mission,0),10,0)
		profile.credit_mission(id,side,10,true)
	return profile

## Profils des scénarios de Codex (et deux de plus) ; aucun n'a de fichier.
func scenario(side: int, state: String) -> Profile:
	var profile := make_profile(side,100 if state.begins_with("hero") or state == "blocked_owned" else 20 if state == "choice" else 0)
	var bank: Dictionary = profile.data.banks[side]
	bank.resource = 0 if state == "low" else 5000
	var entries := Shop.for_faction(side)
	if state in ["choice","hero_ready","hero_done","hero_poor","blocked_owned"]: check(profile.buy_shop_unit(side,entries[0].id),"%d %s : achat de la première recrue" % [side,state])
	if state in ["choice","hero_done","blocked_owned"]: check(profile.select_shop_unit(side,entries[0].id),"%d %s : choix de la première recrue" % [side,state])
	if state in ["hero_done","blocked_owned"]: check(profile.buy_heroic_upgrade(side,entries[0].id),"%d %s : amélioration de la première recrue" % [side,state])
	if state == "blocked_owned": check(profile.buy_shop_unit(side,entries[1].id),"%d %s : achat de la deuxième recrue" % [side,state])
	if state == "hero_poor": profile.data.banks[side].resource = 0
	profile.blocked = state in ["blocked","blocked_owned"]
	return profile

## Ce que la maquette montre, déduit comme dans le script de Codex : du profil et de l'état des boutons, que la maquette ne change pas.
func expected_state(profile: Profile, side: int, card: Dictionary, buy: Button) -> Dictionary:
	var bank: Dictionary = profile.data.banks[side]
	var owned: bool = bank.shop_owned.has(card.id)
	var upgraded: bool = profile.heroic_upgraded(side,card.id)
	var state := {"status":"","status_tag":"","buy":"Débloquer · %d PO" % card.po,"buy_tag":"","chosen":bank.shop_selected == card.id and not profile.blocked}
	if owned: state.buy = "Amélioration acquise" if upgraded else "Améliorer · %d PO" % card.po
	if profile.blocked:
		state.status = "Progression indisponible";state.status_tag = "lock"
	elif upgraded:
		state.status = HEROIC_TEXT;state.status_tag = "heroique_16"
	elif owned:
		state.status = "Débloquée définitivement";state.status_tag = "possedee_24"
		state.buy_tag = "lock" if buy.tooltip_text.contains("100 missions") else "po_16"
	else:
		if int(card.get("unlock_missions",0)) > int(profile.campaign_status(side).completed):
			state.status = "Dès %d missions réussies" % int(card.unlock_missions);state.status_tag = "lock"
		elif buy.disabled:
			state.status = "PO insuffisantes";state.status_tag = "po_16"
		state.buy_tag = "po_16"
	return state

## Une carte de la page : statut, motifs, boutons. Les boutons gardent leurs règles, leur place et leurs raccourcis.
func verify_card(shop: ShopScreen, profile: Profile, side: int, index: int, tag: String) -> Array:
	var card: Dictionary = shop.cards[index]
	var bank: Dictionary = profile.data.banks[side]
	var owned: bool = bank.shop_owned.has(card.id)
	var upgraded: bool = profile.heroic_upgraded(side,card.id)
	var buy: Button = shop.buy_buttons[index]
	var select: Button = shop.select_buttons[index]
	var status: Label = shop.status_labels[index]
	var problem: String = profile.heroic_upgrade_error(side,card.id) if owned else profile.shop_error(side,card.id)
	var x: float = 32+index*624
	check(buy.disabled == not problem.is_empty() and buy.accessibility_description == ("+30 % à tous les dégâts de cette unité en Héroïque et en Mythique. " if owned and not upgraded else "")+problem and buy.tooltip_text == ("" if owned and problem.is_empty() else buy.accessibility_description),"%s : achat et infobulle inchangés" % tag)
	check(select.disabled == (profile.blocked or not owned or bank.shop_selected == card.id) and select.text == ("Option choisie" if bank.shop_selected == card.id else "Choisir pour la mission"),"%s : choix inchangé" % tag)
	for pair in [[buy,Rect2(x,628,280,42)],[select,Rect2(x+296,628,296,42)]]:
		var button: Button = pair[0]
		check(button.position == pair[1].position and button.size == pair[1].size and button.focus_mode == Control.FOCUS_ALL and button.shortcut == null and button.visible,"%s : bouton à sa place, focus et raccourci inchangés" % tag)
	var expected: Dictionary = expected_state(profile,side,card,buy)
	var shift: float = STATUS_SHIFT if not expected.status_tag.is_empty() else 0.0
	check(status.text == expected.status,"%s : statut « %s » (attendu « %s »)" % [tag,status.text,expected.status])
	check(status.position == STATUS.position+Vector2(shift,0) and status.size == STATUS.size-Vector2(shift,0),"%s : le statut cède %d px à son motif" % [tag,int(shift)])
	var width: int = 24 if expected.status_tag.ends_with("_24") else 16
	# Depuis la v0.324, les conditions de déblocage encore à remplir passent en jauges (maquette de Codex 2d6379e6) : statut et motif se cachent.
	var conditions: int = shop.gate_conditions(card).size() # une recrue acquise garde son statut devant une seule jauge (v0.330)
	if conditions == 0 or (owned and conditions == 1): check(status.visible and mark_is(shop.status_marks[index],shop.card_panels[index],expected.status_tag,STATUS.position+(Vector2(0,2) if width == 24 else Vector2(4,6))),"%s : motif du statut « %s »" % [tag,expected.status_tag])
	else: check(not status.visible and not shop.status_marks[index].visible and shop.status_marks[index].tag == expected.status_tag,"%s : jauges à la place du statut « %s »" % [tag,expected.status_tag])
	check(buy.text == expected.buy and mark_is(shop.buy_marks[index],buy,expected.buy_tag,BUY_MARK),"%s : bouton d'achat « %s », motif « %s »" % [tag,buy.text,expected.buy_tag])
	check(mark_is(shop.select_marks[index],select,"choisie_24" if expected.chosen else "",CHOSEN_MARK),"%s : coche de l'option choisie" % tag)
	check(select.has_theme_color_override("font_disabled_color") == expected.chosen and (not expected.chosen or select.get_theme_color("font_disabled_color") == Color("c4e0c3")),"%s : libellé vert clair de l'option choisie" % tag)
	# Place mesurée comme dans le script de Codex : le texte laisse au moins 84 px de marge à côté d'un motif, 18 px sinon.
	check(text_width(buy,buy.text) < buy.size.x-(84 if not expected.buy_tag.is_empty() else 18) and text_width(select,select.text) < select.size.x-(84 if expected.chosen else 18),"%s : les libellés des boutons tiennent à côté des motifs" % tag)
	check(text_width(status,status.text) < status.size.x,"%s : le statut tient sur sa ligne" % tag)
	for key in [expected.status_tag,"bouton "+expected.buy_tag,"coche" if expected.chosen else ""]: seen[key] = true
	if expected.status == HEROIC_TEXT or expected.status.begins_with("Dès"): seen[expected.status.left(3)] = true
	return [card.id,expected.status_tag,expected.buy_tag,expected.chosen,buy.disabled,select.disabled,status.text]

func verify_codex_cases() -> void:
	for side in range(2):
		for state in STATES:
			var profile := scenario(side,state)
			var shop := ShopScreen.new();root.add_child(shop)
			var before := JSON.stringify(profile.data)
			shop.open(profile,side)
			if state == "early":
				shop.page = int(Shop.for_faction(side).find(Shop.card("alliance.sentinel" if side == 0 else "horde.watcher"))/2)
				check(shop.page > 0,"%d early : la page du premier seuil de missions" % side)
				shop.refresh()
			await process_frame
			var values: Array = []
			for index in range(shop.cards.size()): values.append(verify_card(shop,profile,side,index,"%d %s, carte %d" % [side,state,index]))
			var stem := "%d_%s" % [side,state]
			check(values == CODEX_CASES[stem],"%s : relevé de la maquette de Codex\n%s\n%s" % [stem,str(values),str(CODEX_CASES[stem])])
			check(JSON.stringify(profile.data) == before and profile.path.is_empty(),"%s : profil inchangé, sans fichier" % stem)
			shop.free()
	reached.append("maquette")

## Toutes les pages, dans les scénarios de la maquette et deux autres ; chaque cas de la maquette doit apparaître.
func verify_all_pages() -> void:
	var cards := 0
	for side in range(2):
		for state in STATES+MORE_STATES:
			var profile := scenario(side,state)
			var shop := ShopScreen.new();root.add_child(shop)
			var before := JSON.stringify(profile.data)
			shop.open(profile,side)
			for page in range(ceili(shop.all_cards.size()/2.0)):
				shop.page = page;shop.refresh()
				for index in range(shop.cards.size()):
					var tag := "%d %s, page %d, carte %d" % [side,state,page,index]
					var values: Array = verify_card(shop,profile,side,index,tag)
					cards += 1
					if state == "blocked_owned": check(values[1] == "lock" and values[2] == "" and not values[3],"%s : le profil bloqué prime sur la possession" % tag)
					if state == "hero_poor" and page == 0 and index == 0: check(values[1] == "possedee_24" and values[2] == "po_16" and values[4],"%s : amélioration ouverte mais PO insuffisantes : bourse dans le bouton" % tag)
				check(not shop.card_panels[1].visible or shop.cards.size() == 2,"%d %s, page %d : carte vide cachée" % [side,state,page])
			check(JSON.stringify(profile.data) == before and profile.path.is_empty(),"%d %s : profil inchangé sur toutes les pages" % [side,state])
			shop.free()
	check(cards == (STATES.size()+MORE_STATES.size())*COMPARED_CARDS,"Toutes les cartes des deux factions : %d" % cards)
	for key in ["lock","po_16","possedee_24","heroique_16","bouton lock","bouton po_16","bouton ","coche","Dès","+30"]:
		check(seen.has(key),"Cas de la maquette exercé : %s" % key)
	reached.append("pages")

# --- Avantages et compromis du comparatif (1980a4b5) --------------------------------------------------------------------------------------------
## Pictogramme de la ligne, choisi comme dans le script de Codex : d'après le libellé, pour les lignes de zone et de dégâts sur la durée.
func row_icon(row: int, text: String, card: Dictionary) -> String:
	if row < 4: return ROW_ICONS[row]
	if text.begins_with("Dégâts après"): return "brulure" if card.type in MapView.FIRE_CURSE_TYPES else "malediction"
	if text.begins_with("Autres"): return "cibles"
	if text.begins_with("Distance") or text.begins_with("Rayon"): return "rayon"
	return "rebond" if card.family == 3 else "explosion"

## Sens attendu de l'écart : prix et intervalle plus bas, le reste plus haut, comme les flèches de la v0.292.
func expected_change(row: int, base: Dictionary, other: Dictionary) -> Array:
	var fields: Array = [["price",false],["damage",true],["interval",false],["range",true]]
	if base.has("secondary_damage") and other.has("secondary_damage"): fields += [["secondary_damage",true],["secondary_cap",true],["radius",true]]
	if row >= fields.size(): return [0,false]
	var before: float = float(base[fields[row][0]]);var after: float = float(other[fields[row][0]])
	if before == 0.0 or after == 0.0 or is_equal_approx(before,after): return [0,false]
	var direction: int = 1 if after > before else -1
	return [direction,(direction > 0) == fields[row][1]]

func verify_comparison() -> void:
	var cards := 0
	var rows_seen := 0
	var badges := {true:0,false:0}
	var icons_seen := {}
	for side in range(2):
		var profile := Profile.new("")
		profile.data.banks[side].resource = 4200
		var shop := ShopScreen.new();root.add_child(shop)
		shop.open(profile,side)
		var before := JSON.stringify(profile.data)
		var panel: Control = shop.comparison_panel
		for index in range(shop.all_cards.size()):
			var card: Dictionary = shop.all_cards[index]
			shop.page = index/2;shop.refresh()
			shop._compare(index%2)
			check(shop.comparison_overlay.visible,"%s : comparatif ouvert" % card.name)
			cards += 1
			var base: Dictionary = Model.ROSTER[card.family];var other: Dictionary = Model.ROSTER[card.type]
			# Depuis la v0.325, l'habillage du comparatif (maquettes de Codex) renomme, décale ou remplace certaines lignes et pose une
			# pastille chiffrée à la place de la pastille + ou − : on lit le contenu du tableau, et la mise en page dans test_shop_comparison_v325.gd.
			var table: Array = shop.comparison_table
			for row in range(8):
				var labels: Array = shop.comparison_rows[row]
				var lead: Label = labels[0]
				var icon: Control = shop.comparison_icons[row]
				var badge: Control = shop.comparison_badges[row]
				var tag := "%s, ligne %d" % [card.name,row]
				check(not shop.comparison_trends[row].visible,"%s : la flèche cède la place à la pastille" % tag)
				check(lead.position.x == 48.0 and lead.position.y >= 154+row*42 and lead.size == Vector2(261,36),"%s : libellé en retrait de 24 px" % tag)
				check(not badge.visible,"%s : la pastille chiffrée remplace la pastille + ou −" % tag)
				if row >= table.size():
					check(not lead.visible and not icon.visible and icon.get_parent() == panel and badge.get_parent() == panel,"%s : ligne vide sans pictogramme ni pastille" % tag)
					continue
				rows_seen += 1
				var id: String = row_icon(row,table[row][0],card)
				icons_seen[id] = true
				check(row >= 4 or table[row][0] == ROW_NAMES[row],"%s : libellé court « %s »" % [tag,table[row][0]])
				check(table[row][3] == id+"_16","%s : pictogramme %s" % [tag,id])
				if not lead.visible:
					check(not icon.visible,"%s : ligne remplacée par l'habillage, sans pictogramme" % tag);continue
				check(mark_is(icon,panel,id+"_16",Vector2(24,lead.position.y+7)),"%s : pictogramme %s" % [tag,id])
				var change: Array = expected_change(row,base,other)
				var boxes: Array = shop.comparison.layer.get_children().filter(func(node): return node is Panel and node.position == Vector2(806,lead.position.y+1))
				check(boxes.size() == (1 if change[0] != 0 else 0),"%s : pastille seulement si les valeurs diffèrent" % tag)
				if change[0] != 0 and boxes.size() == 1:
					badges[change[1]] += 1
					check(badge.good == change[1] and boxes[0].get_theme_stylebox("panel").bg_color == Color((GAIN if change[1] else TRADEOFF)[0]),"%s : pastille %s" % [tag,"+" if change[1] else "−"])
					check(boxes[0].tooltip_text == ("Avantage de l’unité de boutique" if change[1] else "Contrepartie de l’unité de boutique"),"%s : sens de la pastille au survol" % tag)
					check(text_width(labels[2],labels[2].text) <= 806.0-labels[2].position.x-8.0,"%s : la valeur ne touche pas la pastille" % tag)
				for line in lead.text.split("\n"): check(text_width(lead,line) <= lead.size.x,"%s : libellé entier" % tag)
			check(shop.comparison_rows[0][1].text == "%d" % base.price and shop.comparison_rows[0][2].text == "%d" % other.price,"%s : prix de recrutement sans « or », la pile de pièces le dit" % card.name)
			var note: Label = shop.comparison_note
			check(note.text == "Déblocage définitif : %d PO\nLes talents de cette famille s’appliquent aux deux unités." % card.po,"%s : coût de déblocage et talents partagés" % card.name)
			check(note.position.x == 48.0 and note.size.x == 868.0 and not note.visible and not shop.comparison_note_mark.visible,"%s : la note cède la place au pied d'état (v0.325)" % card.name)
			for line in note.text.split("\n"): check(text_width(note,line) <= note.size.x,"%s : note entière" % card.name)
			check(Rect2(0,0,1280,800).encloses(panel.get_global_rect()),"%s : comparatif dans la fenêtre" % card.name)
			shop._close_comparison()
			check(not shop.comparison_overlay.visible and root.gui_get_focus_owner() == shop.compare_buttons[index%2],"%s : le focus revient au bouton qui a ouvert le comparatif" % card.name)
		check(JSON.stringify(profile.data) == before and profile.path.is_empty(),"Faction %d : profil inchangé, sans fichier" % side)
		shop.free()
	check(cards == COMPARED_CARDS and rows_seen == COMPARED_ROWS,"Relevé de Codex : %d fiches et %d lignes (obtenu %d et %d)" % [COMPARED_CARDS,COMPARED_ROWS,cards,rows_seen])
	check(badges[true] > 0 and badges[false] > 0,"Des avantages et des contreparties : %s" % str(badges))
	check(icons_seen.size() == 10,"Les dix pictogrammes de lignes servent : %s" % str(icons_seen.keys()))
	reached.append("comparatif")

# --- Redessin ----------------------------------------------------------------------------------------------------------------------------------
func verify_redraw() -> void:
	var profile := scenario(0,"choice")
	var shop := ShopScreen.new();root.add_child(shop)
	shop.open(profile,0)
	await process_frame
	var counts: Array[int] = [0,0]
	shop.status_marks[1].draw.connect(func() -> void: counts[0] += 1)
	profile.data.banks[0].resource = 0
	shop.refresh()
	await process_frame
	# Depuis la v0.324, les PO manquantes passent dans la jauge dorée, dessinée de neuf (maquette de Codex 2d6379e6).
	check(shop.status_marks[1].tag == "po_16" and not shop.status_marks[1].visible and shop.gate_layers[1].get_node("Mark0").tag == "po_16","Les PO manquantes passent dans la jauge : %s" % str(counts))
	shop._compare(0)
	var first: Control = shop.comparison.layer
	check(first != null and first.get_parent() == shop.comparison_panel,"Le comparatif reçoit son habillage")
	shop._close_comparison()
	check(shop.comparison.layer == null and first.get_parent() == null and first.is_queued_for_deletion(),"L'habillage disparaît à la fermeture")
	shop._compare(1)
	check(shop.comparison.layer != null and shop.comparison.layer.get_parent() == shop.comparison_panel,"Les pastilles sont reconstruites à chaque comparatif")
	shop.free()
	reached.append("redessin")

# --- Export ----------------------------------------------------------------------------------------------------------------------------------
func verify_export() -> void:
	var preset := FileAccess.get_file_as_string("res://export_presets.cfg")
	var exporter := FileAccess.get_file_as_string("res://Exporter_Windows.ps1")
	var sources := FileAccess.get_file_as_string("res://tests/export_sources.py")
	check(preset.contains("\"res://scripts/shop_marks.gd\"") and exporter.contains("'scripts\\shop_marks.gd'") and sources.contains("'scripts/shop_marks.gd'"),"Script des repères dans les trois listes d'export")
	var names: Array = ["possedee_24","choisie_24","heroique_16","po_16"]+ROW_ICONS.map(func(id): return id+"_16")+["rebond_16","explosion_16","cibles_16","rayon_16","brulure_16","malediction_16"]
	for name in names:
		var path: String = "assets/ui/icons/%s.png" % name
		check(preset.contains("\"res://"+path+"\"") and exporter.contains("'"+path.replace("/","\\")+"'") and sources.contains("'"+path+"'") and sources.contains("'"+path+".import'"),"Image %s dans les trois listes d'export" % path)
		check(ShopMarks.ICONS.has(name) and ShopMarks.ICONS[name].resource_path == "res://"+path,"Image %s reprise par les repères" % name)
	reached.append("export")
