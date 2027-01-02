extends SceneTree
## Écran de mission (v0.312) : maquettes de Codex acceptées pour le prototype par le porteur.
## - Affixe et rappel dans l'en-tête (f55e3c03, 4 décembre 2026) : dès qu'un rappel est prévu, un cadre brun doré pour l'affixe du biome
##   et un cadre violet « Rappel · … » ; sous le Sceau des anciens, sceau et « Scellé », icône du rappel atténuée ; une infobulle par cadre.
## - Totaux de fin de mission (af76d045, 4 décembre 2026) : après une victoire ou une défaite, bilan fermé, « Total mission » et trois cadres
##   (éliminés, passés, or gagné) à la place du texte de la ligne d'aide, qui garde son infobulle des synergies.
## - Repli du maillon en mission 192 (ebd7c40f, 5 décembre 2026) : un maillon resté au centre faute de place essaie (−52, 0).
## Valeurs écrites telles quelles d'après les maquettes. Rendu seulement : la partie ne change pas.
const Main = preload("res://scripts/main.gd")
const Model = preload("res://scripts/valley_model.gd")
const View = preload("res://scripts/valley_view.gd")
const Marks = preload("res://scripts/mission_marks.gd")
const Portraits = preload("res://scripts/portraits.gd")
const Catalogue = preload("res://scripts/campaign_catalogue.gd")
const Report = preload("res://scripts/run_report.gd")
## Encres et fonds des maquettes.
const GOLD := ["25251c","5e5439","e5c777"]
const VIOLET := ["232637","555575","cdc9ee"]
var checks: int = 0
var failures: int = 0
var breaths: int = 0
var tally: Dictionary = {}

func check(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("ÉCHEC : "+text)

func note(key: String) -> void:
	tally[key] = tally.get(key,0)+1

func _initialize() -> void: call_deferred("run")

## Une image de temps en temps : le lanceur n'en accorde que 120 à une suite.
func breathe() -> void:
	breaths += 1
	if breaths%10 == 0: await process_frame

func run() -> void:
	root.size = Vector2i(1280,800)
	verify_constants()
	for side in range(2):
		verify_affix_cards(side)
		verify_totals(side)
	verify_faction_screen()
	await verify_affix_sweep()
	verify_total_widths()
	verify_link_cases()
	await verify_link_audit()
	for key in ["two_cards","recall_only","sealed","compact","bare","kept","rebuilt","victory","defeat","summary","reset","wide_total","fallback","fallback_blocked"]:
		check(tally.get(key,0) > 0,"Cas rencontré : "+key)
	print("Cas rencontrés : ",tally)
	print("MISSION_MARKS_V312_TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)

# ---------------------------------------------------------------- outils
## Mission telle que la campagne la lance (affixe, rappels), en préparation.
func mission(side: int, number: int, difficulty: int) -> Node:
	var runtime: Dictionary = Catalogue.runtime(Catalogue.id_for(number,difficulty))
	var m := Model.new(true,Model.Maps.for_id(runtime.map_id))
	check(m.configure_wave_set(runtime.get("wave_set_id","ford")) and m.configure_difficulty(difficulty),"Mission %d : vagues et difficulté" % number)
	check(m.configure_combat_affix(runtime.get("combat_affix",{})) and m.configure_recalled_affix(Catalogue.recalled_affix(number,difficulty)),"Mission %d : affixes" % number)
	var s = Main.new()
	root.add_child(s);s.set_process(false)
	s._choose_faction(side,m)
	s.map_view.set_process(false);s.map_view.frozen_ambient = true
	return s

func width(item: Label, text: String, size: int) -> float:
	return item.get_theme_font("font").get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x

func style_ok(item: Control, colors: Array) -> bool:
	var style: StyleBoxFlat = item.get_theme_stylebox("panel") as StyleBoxFlat
	return style != null and style.bg_color == Color(colors[0]) and style.border_color == Color(colors[1]) and style.border_width_left == 1 and style.border_width_top == 1 \
		and style.border_width_right == 1 and style.border_width_bottom == 1 and style.corner_radius_top_left == 4 and style.corner_radius_bottom_right == 4

func label_ok(item: Node, text: String, point: Vector2, font: int, ink: Color) -> bool:
	return item is Label and item.text == text and item.position == point and item.get_theme_font_size("font_size") == font and item.get_theme_color("font_color") == ink \
		and item.vertical_alignment == VERTICAL_ALIGNMENT_CENTER and item.mouse_filter == Control.MOUSE_FILTER_IGNORE

func all_ignore(node: Node) -> bool:
	for child in node.get_children():
		if child is Control and child.mouse_filter != Control.MOUSE_FILTER_IGNORE: return false
		if not all_ignore(child): return false
	return true

# ---------------------------------------------------------------- constantes
func verify_constants() -> void:
	check(Marks.AFFIX_ORIGIN == Vector2(34,96) and Marks.AFFIX_HEIGHT == 22.0 and Marks.AFFIX_GAP == 7.0 and Marks.AFFIX_ICON == Rect2(5,2,18,18),"Cadres : départ (34, 96), 22 px, 7 px entre eux, pictogramme 18 px en (5, 2)")
	check(Marks.AFFIX_TEXT_X == 27.0 and Marks.AFFIX_FONT == 13 and Marks.AFFIX_MARGIN == 8.0 and Marks.RECALL_PREFIX == "Rappel · ","Cadres : nom en 13 px à x = 27, 8 px après lui, « Rappel · »")
	check(Marks.AFFIX_CLEARANCE == 8.0,"Cadres : 8 px avant le panneau du boss, comme l'ancienne ligne")
	check(Marks.SEAL_ICON == Rect2(5,3,16,16) and Marks.SEAL_TEXT_X == 25.0 and Marks.SEAL_FONT == 12 and Marks.SEAL_TEXT == "Scellé" and Marks.SEAL_INK == Color("d4c7e7") and Marks.SEALED_ALPHA == 0.62,"Sceau : 16 px à 5 px du nom, « Scellé » en 12 px à 25 px, icône à 62 %")
	check(Marks.AFFIX_COLORS == [GOLD,VIOLET],"Cadres : brun doré pour le biome, violet pour le rappel")
	check(Marks.TOTALS_TITLE == "Total mission" and Marks.TOTALS_TITLE_RECT == Rect2(0,-2,94,28) and Marks.TOTALS_TITLE_FONT == 13,"Totaux : titre de 94 px en 13 px")
	check(Marks.TOTALS_X == 98.0 and Marks.TOTALS_STEP == 145.0 and Marks.TOTALS_TILE == Vector2(137,28) and Marks.TOTALS_TOP == -2.0,"Totaux : cadres de 137 × 28 px à x = 98, 8 px entre eux, y = −2")
	check(Marks.TOTALS_ICON == Vector2(7,6) and Marks.TOTALS_VALUE_X == 29.0 and Marks.TOTALS_VALUE_WIDTH == 31 and Marks.TOTALS_VALUE_FONT == 16 and Marks.TOTALS_CAPTION_GAP == 5.0 and Marks.TOTALS_CAPTION_FONT == 12 and Marks.TOTALS_CAPTION_MARGIN == 5.0,"Totaux : pictogramme en (7, 6), valeur en 16 px à x = 29, libellé en 12 px")
	check(Marks.TOTALS_ICONS == ["degats_16","forteresse_16","or_16"] and Marks.TOTALS_CAPTIONS == ["Éliminés","Passés","Or gagné"],"Totaux : épée, tour et pièces")
	check(Marks.TOTALS_INK == Color("dce8d8") and Marks.TOTALS_ACCENTS == ["dce8d8","f1b296","f0cf86"] and Marks.TOTALS_CAPTION_INK == Color("b8cbc0") and Marks.TOTALS_STYLE == ["172822","345044"],"Totaux : encres et cadre")
	for name in Marks.TOTALS_ICONS+["sceau_24"]: check(Portraits.icon(name) != null,"Pictogramme %s présent" % name)
	check(View.LINK_FALLBACK == Vector2(-52,0) and View.LINK_FALLBACK_NEAR == 6.0,"Maillon : repli à (−52, 0), 6 px du trait dégagés")

# ---------------------------------------------------------------- cadres d'affixe
## Vérifie un cadre tel que la maquette le pose ; rend sa largeur.
## Un rappel scellé qui dépasserait `limit` (8 px avant le panneau du boss) perd « Rappel · » et garde le sceau et « Scellé » (v0.322, maquette 5516b622) ;
## s'il dépassait encore, le sceau resterait seul, sans « Scellé ».
func expect_card(card: Node, affix: Dictionary, recall: bool, sealed: bool, x: float, tag: String, limit: float) -> float:
	if not card is Panel:
		check(false,tag+" : cadre absent")
		return 0.0
	var colors: Array = VIOLET if recall else GOLD
	check(card.position == Vector2(x,96) and card.size.y == 22.0 and style_ok(card,colors),tag+" : cadre en (%d, 96), 22 px, couleurs de la maquette" % int(x))
	check(card.mouse_filter == Control.MOUSE_FILTER_STOP and all_ignore(card),tag+" : le cadre seul capte la souris (infobulle)")
	var parts: Array = card.get_children()
	var short: String = str(Catalogue.AFFIX_NAMES[str(affix.id)])
	var full: String = ("Rappel · " if recall else "")+short
	var compact: bool = false # nom sans « Rappel · »
	var bare: bool = false # sceau sans « Scellé »
	if recall and sealed and parts.size() >= 2:
		compact = x+27.0+ceilf(width(parts[1],full,13))+25.0+ceilf(width(parts[1],"Scellé",12))+8.0 > limit
		bare = compact and x+27.0+ceilf(width(parts[1],short,13))+25.0+ceilf(width(parts[1],"Scellé",12))+8.0 > limit
	var name: String = short if compact else full
	check(parts.size() == (2 if not (recall and sealed) else (3 if bare else 4)),tag+" : %d éléments" % parts.size())
	if parts.size() < 2: return card.size.x
	var icon: TextureRect = parts[0] as TextureRect
	check(icon != null and icon.position == Vector2(5,2) and icon.size == Vector2(18,18) and icon.texture == Portraits.affix(str(affix.id)) and icon.texture != null,tag+" : pictogramme de l'affixe 18 px en (5, 2)")
	check(icon != null and is_equal_approx(icon.modulate.a,0.62 if recall and sealed else 1.0),tag+" : icône atténuée seulement pour un rappel scellé")
	check(label_ok(parts[1],name,Vector2(27,0),13,Color(colors[2])),tag+" : nom « %s » en 13 px à x = 27" % name)
	var end: float = 27.0+ceilf(width(parts[1],name,13))
	if recall and sealed and parts.size() >= 3:
		var seal: TextureRect = parts[2] as TextureRect
		check(seal != null and seal.position == Vector2(end+5,3) and seal.size == Vector2(16,16) and seal.texture == Portraits.icon("sceau_24"),tag+" : sceau 16 px à 5 px du nom")
		if compact: note("compact")
		if bare:
			end += 21.0
			note("bare")
		elif parts.size() == 4:
			check(label_ok(parts[3],"Scellé",Vector2(end+25,0),12,Color("d4c7e7")),tag+" : « Scellé » en 12 px à 25 px du nom")
			end += 25.0+ceilf(width(parts[3],"Scellé",12))
	check(card.size.x == end+8.0,tag+" : 8 px après le texte (largeur %d, attendu %d)" % [int(card.size.x),int(end+8.0)])
	return card.size.x

## Les cadres de la scène, comparés au modèle ; rend leur nombre.
func expect_cards(s: Node, tag: String) -> int:
	var m: RefCounted = s.model
	if m.recalled_affix.is_empty():
		check(s.affix_cards == null and s.affix_cards_key.is_empty(),tag+" : pas de cadre sans rappel")
		check(s.affix_label.visible != m.combat_affix.is_empty(),tag+" : la ligne de l'affixe reste comme avant")
		return 0
	check(s.affix_cards != null and s.affix_cards.get_parent() == s.affix_label.get_parent() and s.affix_cards.get_index() == s.affix_label.get_index()+1,tag+" : cadres au plan de la ligne qu'ils remplacent")
	if s.affix_cards == null: return 0
	check(s.affix_cards.mouse_filter == Control.MOUSE_FILTER_IGNORE and s.affix_cards.position == Vector2.ZERO,tag+" : le groupe laisse passer la souris")
	check(not s.affix_label.visible and s.affix_icons.all(func(icon: TextureRect) -> bool: return not icon.visible),tag+" : ligne et pictogrammes cachés")
	var sealed: bool = Model.H_SEAL in m.bonuses
	var cards: Array = s.affix_cards.get_children()
	var expected: Array = ([m.combat_affix] if not m.combat_affix.is_empty() else [])+[m.recalled_affix]
	check(cards.size() == expected.size(),tag+" : un cadre par affixe (%d)" % cards.size())
	var x: float = 34.0
	for index in range(mini(cards.size(),expected.size())):
		var recall: bool = index == expected.size()-1
		x += expect_card(cards[index],expected[index],recall,sealed,x,tag+(", rappel" if recall else ", biome"),s.boss_panel.position.x-8.0)+7.0
	if not cards.is_empty(): check(cards[-1].get_global_rect().end.x <= s.boss_panel.position.x-8.0,tag+" : cadres arrêtés 8 px avant le panneau du boss")
	# Infobulles : règle de l'affixe ; pour le rappel, délai ou « permanent », règle et, sous le Sceau, l'annulation.
	var recall_id: String = str(m.recalled_affix.id)
	var timing: String = "permanent" if Catalogue.Recalls.permanent_affix(recall_id) else "décalé de %d s" % int(Catalogue.Recalls.AFFIX_OFFSET)
	var recall_tip: String = "Rappel d'un biome déjà traversé, %s : " % timing+m.affix_rule(m.recalled_affix)+("\nSceau des anciens : cet affixe rappelé n'a plus d'effet." if sealed else "")
	if not cards.is_empty(): check(cards[-1].tooltip_text == recall_tip,tag+" : infobulle du rappel (%s)" % cards[-1].tooltip_text)
	if cards.size() == 2: check(cards[0].tooltip_text == m.affix_rule(m.combat_affix) and not cards[0].tooltip_text.contains("Rappel"),tag+" : infobulle de l'affixe du biome, sans le rappel")
	return cards.size()

func verify_affix_cards(side: int) -> void:
	var tag: String = "Faction %d" % side
	var normal = mission(side,101,0)
	check(expect_cards(normal,tag+", mission 101 Normal") == 0 and normal.affix_label.text.begins_with("Tempête de sable") and normal.affix_icons[0].visible,tag+" : Normal inchangé")
	normal.free()
	var s = mission(side,101,1)
	var m: RefCounted = s.model
	check(m.combat_affix.id == "sandstorm" and m.recalled_affix.id == "eruptions","Mission 101 Héroïque : Tempête de sable et Éruptions")
	var report: String = JSON.stringify(Report.build(m))
	s._update_interface()
	check(expect_cards(s,tag+", mission 101 Héroïque") == 2,tag+" : deux cadres");note("two_cards")
	var first: Control = s.affix_cards
	s._update_interface();s._update_interface()
	check(s.affix_cards == first,tag+" : cadres gardés tant que rien ne change");note("kept")
	m.bonuses.append(Model.H_SEAL);s._update_interface()
	check(s.affix_cards != first and first.get_parent() == null,tag+" : cadres refaits sous le Sceau, anciens retirés");note("rebuilt")
	check(expect_cards(s,tag+", scellé") == 2 and m.active_recalled_affix().is_empty() and not m.combat_affix.is_empty(),tag+" : rappel scellé, tempête active");note("sealed")
	var sealed_group: Control = s.affix_cards
	# Limite du panneau du boss : rappel scellé entier quand il finit 8 px avant le panneau ; 1 px plus près, nom sans « Rappel · », sceau et « Scellé » gardés (v0.322) ;
	# encore plus près de la largeur de « Rappel · », sceau seul (cadres refaits exprès).
	var full_end: float = sealed_group.get_child(1).get_global_rect().end.x
	var title: Label = sealed_group.get_child(1).get_child(1)
	var cut: float = ceilf(width(title,title.text,13))-ceilf(width(title,title.text.trim_prefix("Rappel · "),13))
	var boss_x: float = s.boss_panel.position.x
	for room in [8.0,7.0,8.0-cut,7.0-cut]:
		s.boss_panel.position.x = full_end+room;s.affix_cards_key = "";s._update_interface()
		var card: Panel = s.affix_cards.get_child(1)
		check(expect_cards(s,tag+", panneau du boss à %d px" % int(room)) == 2 and card.get_child_count() == (3 if room == 7.0-cut else 4),tag+" : « Scellé » gardé jusqu'à 8 px moins « Rappel · », retiré au-delà")
		check(card.get_child(1).text.begins_with("Rappel · ") == (room == 8.0),tag+" : « Rappel · » gardé seulement s'il tient (%d px)" % int(room))
	s.boss_panel.position.x = boss_x;s.affix_cards_key = "";s._update_interface()
	sealed_group = s.affix_cards
	check(m.start(),tag+" : combat lancé")
	m.advance(13.5);s._update_interface()
	check(s.affix_cards == sealed_group and expect_cards(s,tag+", combat") == 2,tag+" : mêmes cadres en combat")
	m.bonuses.erase(Model.H_SEAL);s._update_interface()
	check(s.affix_cards != sealed_group and sealed_group.get_parent() == null and expect_cards(s,tag+", Sceau retiré") == 2,tag+" : cadres refaits sans le Sceau")
	var recalled: Dictionary = m.recalled_affix
	m.recalled_affix = {};s._update_interface()
	check(s.affix_cards == null and s.affix_label.visible and s.affix_icons[0].visible and s.affix_label.text.begins_with("Tempête de sable"),tag+" : sans rappel, la ligne revient")
	m.recalled_affix = recalled;m.combat_affix = {};s._update_interface()
	check(expect_cards(s,tag+", rappel seul") == 1,tag+" : rappel seul, un cadre à x = 34");note("recall_only")
	s.free()
	var plain = mission(side,1,0)
	check(expect_cards(plain,tag+", mission 1") == 0 and not plain.affix_label.visible,tag+" : mission 1 sans affixe, rien")
	plain.free()
	# La partie n'est pas modifiée par l'affichage.
	var again = mission(side,101,1)
	var before: String = JSON.stringify(Report.build(again.model))
	for step in range(3): again._update_interface()
	again.model.bonuses.append(Model.H_SEAL);var sealed_before: String = JSON.stringify(Report.build(again.model))
	again._update_interface()
	check(JSON.stringify(Report.build(again.model)) == sealed_before and before != "",tag+" : rapport inchangé par les cadres")
	again.free()

## Écran du choix de faction : aucun cadre, même avec un rappel configuré.
func verify_faction_screen() -> void:
	var s = mission(0,101,1)
	s._update_interface()
	check(s.affix_cards != null,"Avant le choix de faction : cadres posés")
	var old: Control = s.affix_cards
	s.choosing_faction = true;s._update_interface()
	check(s.affix_cards == null and old.get_parent() == null and not s.affix_label.visible,"Choix de faction : cadres retirés")
	s.choosing_faction = false;s._update_interface()
	check(s.affix_cards != null and expect_cards(s,"Retour en mission") == 2,"Retour en mission : cadres reposés")
	s.free()

## Toutes les missions : Héroïque avec et sans Sceau, puis sans rappel ; place dans l'en-tête.
func verify_affix_sweep() -> void:
	var pairs: Dictionary = {}
	for number in range(1,Catalogue.TOTAL_MISSIONS+1):
		await breathe()
		var side: int = number%2
		var s = mission(side,number,1)
		var m: RefCounted = s.model
		var tag: String = "Mission %d Héroïque" % number
		var report: String = JSON.stringify(Report.build(m))
		for sealed in [false,true]:
			if sealed and not m.recalled_affix.is_empty(): m.bonuses.append(Model.H_SEAL)
			s._update_interface()
			var count: int = expect_cards(s,tag+(", scellé" if sealed else ""))
			if count == 0: continue
			pairs["%s/%s/%s" % [m.combat_affix.get("id",""),m.recalled_affix.id,sealed]] = true
			for card in s.affix_cards.get_children():
				var area: Rect2 = card.get_global_rect()
				check(area.end.x < 530.0 and area.end.x <= s.boss_panel.position.x-8,tag+" : cadre dans l'en-tête, loin du panneau du boss (%d)" % int(area.end.x))
				for label in s.map_view.entry_label_layouts(): check(not area.intersects(label.area),tag+" : le cadre ne touche pas le cartouche %s" % str(label.number))
		m.bonuses.erase(Model.H_SEAL)
		check(JSON.stringify(Report.build(m)) == report,tag+" : rapport inchangé")
		m.recalled_affix = {};s._update_interface()
		check(expect_cards(s,tag+", sans rappel") == 0,tag+" : sans rappel, aucun cadre")
		s.free()
	check(pairs.size() >= 20,"Couples d'affixes parcourus : %d" % pairs.size())
	print("Couples d'affixes : ",pairs.size())

# ---------------------------------------------------------------- totaux
## Vérifie la ligne des totaux ; `values` : éliminés, passés, or gagné.
func expect_totals(s: Node, values: Array, tag: String) -> void:
	var strip: Control = s.mission_totals
	check(strip != null and strip.get_parent() == s.hint_label and strip.position == Vector2.ZERO and strip.mouse_filter == Control.MOUSE_FILTER_IGNORE and all_ignore(strip),tag+" : ligne posée sur la ligne d'aide, sans capter la souris")
	check(s.hint_label.text.is_empty() and s.hint_label.mouse_filter == Control.MOUSE_FILTER_STOP,tag+" : texte de la ligne d'aide remplacé, survol gardé")
	if strip == null: return
	var parts: Array = strip.get_children()
	check(parts.size() == 4,tag+" : titre et trois cadres")
	if parts.size() != 4: return
	check(label_ok(parts[0],"Total mission",Vector2(0,-2),13,Color("dce8d8")) and parts[0].size.x >= 94.0 and parts[0].size.y == 28.0 and width(parts[0],"Total mission",13) <= 94.0,tag+" : titre « Total mission » de 94 × 28 px")
	var icons: Array[String] = ["degats_16","forteresse_16","or_16"]
	var captions: Array[String] = ["Éliminés","Passés","Or gagné"]
	var accents: Array[String] = ["dce8d8","f1b296","f0cf86"]
	for index in range(3):
		var tile: Control = parts[index+1]
		check(tile is Panel and tile.position == Vector2(98+145*index,-2) and tile.size == Vector2(137,28) and style_ok(tile,["172822","345044"]),tag+" : cadre %d de 137 × 28 px à x = %d" % [index+1,98+145*index])
		var inside: Array = tile.get_children()
		check(inside.size() == 3,tag+" : pictogramme, valeur et libellé")
		if inside.size() != 3: continue
		check(inside[0] is TextureRect and inside[0].position == Vector2(7,6) and inside[0].texture == Portraits.icon(icons[index]) and inside[0].size == Vector2(inside[0].texture.get_size()),tag+" : %s en (7, 6)" % icons[index])
		var ink: Color = Color(accents[index]) if int(values[index]) > 0 else Color("dce8d8")
		check(label_ok(inside[1],str(values[index]),Vector2(29,0),16,ink) and inside[1].size.y == 28.0 and inside[1].size.x >= 31.0,tag+" : valeur %s en 16 px à x = 29" % str(values[index]))
		var end: float = 34.0+maxf(31.0,ceilf(width(inside[1],str(values[index]),16)))
		check(label_ok(inside[2],captions[index],Vector2(end,0),12,Color("b8cbc0")) and inside[2].size.x >= 137-end-5 and inside[2].size.y == 28.0,tag+" : libellé « %s » à 5 px de la valeur" % captions[index])
		check(width(inside[2],captions[index],12) <= 137-end-5,tag+" : libellé « %s » entier, 5 px avant le bord" % captions[index])
		check(tile.get_global_rect().end.x <= s.hint_label.get_global_rect().end.x,tag+" : cadre dans la ligne d'aide")

## Partie de référence jusqu'à la victoire (atelier de Codex), puis bilan, défaite et nouvel essai.
func verify_totals(side: int) -> void:
	var tag: String = "Faction %d" % side
	var s = Main.new()
	root.add_child(s);s.set_process(false)
	s._choose_faction(side)
	s.map_view.set_process(false);s.map_view.frozen_ambient = true
	var m: RefCounted = s.model
	m.rng.seed = 42;m.rules_v232 = false;m.rules_v271 = false
	check(m.buy(0,side*3) and m.buy(1,side*3+1) and s._select_slot(0),tag+" : deux recrues")
	check(s.mission_totals == null and (not s.hint_label.text.is_empty() or s.synergy_row != null),tag+" : préparation, ligne d'aide comme avant (portraits des partenaires depuis la v0.321)")
	for wave in range(1,11):
		if wave >= 4 and m.defenders[2].is_empty(): m.buy(2,side*3+2)
		if wave >= 5:
			for slot in [0,1,2]: m.upgrade(slot,0 if m.defenders[slot].level == 3 else -1)
		check(m.start(),tag+" : vague %d lancée" % wave)
		m.advance(1000)
		if wave < 10:
			if m.phase == "bonus": m.choose_bonus(Model.reference_bonus(m.bonus_offer))
			m.prepare_next_wave()
			s._update_interface()
			check(s.mission_totals == null,tag+" : pas de totaux entre les vagues")
	check(m.phase == "victory",tag+" : victoire")
	var report: String = JSON.stringify(Report.build(m))
	check(s._select_slot(0),tag+" : défenseur sélectionné")
	var values: Array = [m.total_killed,m.total_escaped,m.total_income]
	check(values[0] > 0 and values[2] > 0,tag+" : totaux positifs")
	expect_totals(s,values,tag+", victoire");note("victory")
	check(s.hint_label.tooltip_text == s._synergy_tooltip(0)+"\nChemin doré : portions à portée du défenseur sélectionné.",tag+" : infobulle des synergies gardée sur la ligne d'aide")
	var strip: Control = s.mission_totals
	s._update_interface()
	check(s.mission_totals == strip,tag+" : ligne gardée tant que les totaux ne changent pas")
	s._show_run_summary()
	check(s.summary_open and s.mission_totals == null and strip.get_parent() == null,tag+" : le bilan ouvert remplace la ligne")
	check(s.hint_label.text == "%d éliminés · %d passés · %d or gagnés · Survolez pour les synergies" % values,tag+" : texte d'avant sous le bilan");note("summary")
	s._close_run_summary()
	expect_totals(s,values,tag+", bilan refermé")
	s.selected = -1;s._update_interface()
	check(s.mission_totals != null and s.hint_label.tooltip_text.is_empty(),tag+" : sans défenseur sélectionné, pas d'infobulle")
	m.total_escaped += 1;s._update_interface()
	expect_totals(s,[m.total_killed,m.total_escaped,m.total_income],tag+", total changé")
	m.total_escaped -= 1;s._update_interface()
	check(JSON.stringify(Report.build(m)) == report,tag+" : rapport inchangé par les totaux")
	s.free()
	# Défaite sans défenseur : 0 éliminé, 20 passés, 0 or ; seule la tour est en corail.
	s = Main.new()
	root.add_child(s);s.set_process(false)
	s._choose_faction(side)
	s.map_view.set_process(false);s.map_view.frozen_ambient = true
	m = s.model
	check(m.start(),tag+" : vague 1");m.advance(1000);m.prepare_next_wave()
	check(m.start(),tag+" : vague 2");m.advance(1000)
	check(m.phase == "defeat" and m.total_killed == 0 and m.total_escaped == 20 and m.total_income == 0,tag+" : défaite à 20 passages")
	s._select_slot(0)
	expect_totals(s,[0,20,0],tag+", défaite");note("defeat")
	strip = s.mission_totals
	s._reset()
	check(s.mission_totals == null and strip.get_parent() == null and m.phase == "preparation",tag+" : nouvel essai, totaux retirés (%s, %s)" % [m.phase,s.hint_label.text]);note("reset")
	s.free()

## Totaux longs : les libellés restent entiers jusqu'à 9 999.
func verify_total_widths() -> void:
	var s = Main.new()
	root.add_child(s);s.set_process(false)
	s._choose_faction(0)
	var m: RefCounted = s.model
	m.phase = "victory"
	for value in [0,1,9,10,99,100,175,749,999,1000,4321,9999]:
		m.total_killed = value;m.total_escaped = value;m.total_income = value
		s._update_interface()
		expect_totals(s,[value,value,value],"Totaux à %d" % value)
		if value >= 1000: note("wide_total")
	s.free()

# ---------------------------------------------------------------- maillon
## Vue sans place de repli (comportement de la v0.311), pour le relevé.
class Plain extends View:
	func _link_fallback(_spots: Dictionary, _open_slots: Array, _obstacles: Dictionary, _board: PackedVector2Array) -> void:
		pass

## Place de repli recalculée indépendamment : réserve sur le plateau, hors des autres cases, défenseurs, maillons et forteresse,
## trait orienté vers le maillon et visible sur ses 6 px près du maillon.
func fallback_free(view: Node2D, obstacles: Dictionary, board: PackedVector2Array, spots: Dictionary, slot: int, center: Vector2) -> bool:
	var spot: Vector2 = center+Vector2(-52,0)
	var box := Rect2(spot-Vector2(9,6),Vector2(18,12))
	for corner in [box.position,Vector2(box.end.x,box.position.y),box.end,Vector2(box.position.x,box.end.y)]:
		if not Geometry2D.is_point_in_polygon(corner,board): return false
	for other in range(obstacles.diamonds.size()): if other != slot and View.box_touches_shape(box,obstacles.diamonds[other]): return false
	for body in obstacles.bodies: if body.intersects(box): return false
	for shape in View.FORTRESS_OUTLINE: if View.box_touches_shape(Rect2(box.position-obstacles.castle,box.size),PackedVector2Array(shape)): return false
	for other in spots: if other != slot and Rect2(spots[other]-Vector2(9,6),Vector2(18,12)).intersects(box): return false
	var line: Array = View.link_line(center,spot)
	if (line[1]-line[0]).dot(spot-center) <= 0.0: return false
	for step in range(7): if View.link_hidden(line[1].move_toward(line[0],float(step)),obstacles): return false
	return true

## Mission 192, Archer elfe ou Mage humain en case 3 : maillon de la case 6 sur la place de repli ; puis la place bloquée de cinq façons.
func verify_link_cases() -> void:
	for unit in [0,2]:
		var m := Model.new(true,Model.Maps.for_id(str(Catalogue.definition(192).map_id)))
		var view := View.new();view.model = m
		m.reset();m.select_faction(0);m.gold = 90000
		check(m.buy(2,unit),"Mission 192 : défenseur %d en case 3" % unit)
		view.selected = 2
		var open: Array = view.open_synergy_slots()
		var spots: Dictionary = view.open_link_spots(open)
		var center: Vector2 = View.project(m.slots[5])
		check(open.has(5) and spots[5] == center+Vector2(-52,0),"Mission 192, défenseur %d : maillon de la case 6 à (−52, 0)" % unit);note("fallback")
		var obstacles: Dictionary = view.marker_obstacles()
		var board: PackedVector2Array = view._board_outline()
		check(fallback_free(view,obstacles,board,spots,5,center),"Mission 192, défenseur %d : place de repli libre" % unit)
		# Place déjà prise par un autre maillon, défenseur sur la réserve, trait caché à 4 px du maillon, plateau trop petit : le maillon reste au centre.
		var spot: Vector2 = center+Vector2(-52,0)
		var line: Array = View.link_line(center,spot)
		var trials: Dictionary = {
			"maillon voisin": [obstacles,{99:spot+Vector2(10,0)},board],
			"défenseur": [merged(obstacles,[Rect2(spot+Vector2(-8,-2),Vector2(4,4))]),{},board], # dans la réserve, loin du trait
			"trait caché à 4 px": [merged(obstacles,[Rect2(line[1].move_toward(line[0],4.0)-Vector2(0.5,0.5),Vector2(1,1))]),{},board],
			"plateau": [obstacles,{},PackedVector2Array([center-Vector2(40,40),center+Vector2(40,-40),center+Vector2(40,40),center-Vector2(40,-40)])],
			"autre losange": [with_diamond(obstacles,PackedVector2Array([spot+Vector2(-8,0),spot+Vector2(-5,-3),spot+Vector2(-2,0),spot+Vector2(-5,3)])),{},board],
			"forteresse": [with_castle(obstacles,Vector2(spot.x-9-52,spot.y)),{},board], # bord droit du contour (x = 54) sur 2 px de la réserve, loin du trait
		}
		for name in trials:
			var trial: Array = trials[name]
			var start: Dictionary = {5:center}
			for other in trial[1]: start[other] = trial[1][other]
			view._link_fallback(start,[5],trial[0],trial[2])
			check(start[5] == center,"Mission 192, défenseur %d : repli refusé (%s)" % [unit,name]);note("fallback_blocked")
		var moved: Dictionary = {5:center+Vector2(-24,-15)}
		view._link_fallback(moved,[5],obstacles,board)
		check(moved[5] == center+Vector2(-24,-15),"Mission 192, défenseur %d : un maillon déjà placé ne bouge pas" % unit)
		# Centre visible, côtés du losange cachés (un rectangle par côté, sans le centre ni le trait) : pas de repli.
		var sides: Dictionary = merged(obstacles,side_covers(center),true)
		var diamond: PackedVector2Array = View.slot_diamond(center)
		var runs: Array = range(4).map(func(side: int) -> int: return View.longest_visible_run(diamond[side],diamond[(side+1)%4],sides))
		check(not View.link_hidden(center,sides) and runs.all(func(run: int) -> bool: return run < View.LINK_VISIBLE_RUN),"Mission 192 : essai préparé, centre visible et côtés cachés (%s)" % str(runs))
		var visible: Dictionary = {5:center}
		view._link_fallback(visible,[5],sides,board)
		check(visible[5] == center,"Mission 192, défenseur %d : centre visible, pas de repli" % unit)
		var free: Dictionary = {5:center}
		view._link_fallback(free,[5],obstacles,board)
		check(free[5] == spot,"Mission 192, défenseur %d : sans obstacle ajouté, le repli est pris" % unit)
		var far: Dictionary = {5:center}
		view._link_fallback(far,[5],with_castle(obstacles,Vector2(-100000,-100000)),board)
		check(far[5] == spot,"Mission 192, défenseur %d : forteresse éloignée, le repli est pris (le refus vient bien du contour)" % unit)
		view.free()

## Copie des obstacles avec des rectangles ajoutés ; `clear` retire les défenseurs (centre visible).
func merged(obstacles: Dictionary, extra: Array, clear: bool = false) -> Dictionary:
	var copy: Dictionary = obstacles.duplicate()
	var bodies: Array[Rect2] = []
	if not clear: bodies.assign(obstacles.bodies)
	for item in extra: bodies.append(item)
	copy.bodies = bodies
	if clear: copy.castle = Vector2(-100000,-100000)
	return copy

## Un rectangle par côté du losange de `center`, élargi de 1 px vers l'extérieur et arrêté à 1,5 px des axes du centre (centre et trait visibles).
func side_covers(center: Vector2) -> Array:
	var diamond: PackedVector2Array = View.slot_diamond(center)
	var result: Array = []
	for side in range(4):
		var a: Vector2 = diamond[side];var b: Vector2 = diamond[(side+1)%4]
		var low := Vector2(minf(a.x,b.x)-1.0,minf(a.y,b.y)-1.0);var high := Vector2(maxf(a.x,b.x)+1.0,maxf(a.y,b.y)+1.0)
		if absf(high.x-1.0-center.x) < 0.5: high.x = center.x-1.5
		else: low.x = center.x+1.5
		if absf(high.y-1.0-center.y) < 0.5: high.y = center.y-1.5
		else: low.y = center.y+1.5
		result.append(Rect2(low,high-low))
	return result

func with_diamond(obstacles: Dictionary, shape: PackedVector2Array) -> Dictionary:
	var copy: Dictionary = obstacles.duplicate()
	var diamonds: Array[PackedVector2Array] = []
	diamonds.assign(obstacles.diamonds)
	diamonds.append(shape)
	copy.diamonds = diamonds
	return copy

func with_castle(obstacles: Dictionary, castle: Vector2) -> Dictionary:
	var copy: Dictionary = obstacles.duplicate()
	copy.castle = castle
	return copy

## Relevé de l'atelier de Codex, refait avec les champs de bataille propres des missions 11 à 20 : 13 440 maillons ; seuls deux changent, en mission 192, sur la place de repli libre.
func verify_link_audit() -> void:
	var total: int = 0;var changes: Array = []
	for number in range(1,Catalogue.TOTAL_MISSIONS+1):
		if number%20 == 0: await process_frame
		var m := Model.new(true,Model.Maps.for_id(str(Catalogue.definition(number).map_id)))
		var view := View.new();view.model = m
		var plain := Plain.new();plain.model = m
		var board: PackedVector2Array = view._board_outline()
		for faction in range(2):
			for slot in range(m.slots.size()):
				for unit in range(3):
					m.reset();m.select_faction(faction);m.gold = 90000
					m.buy(slot,faction*3+unit)
					view.selected = slot;plain.selected = slot
					var open: Array = view.open_synergy_slots()
					var before: Dictionary = plain.open_link_spots(open)
					var after: Dictionary = view.open_link_spots(open)
					total += before.size()
					var obstacles: Dictionary = view.marker_obstacles()
					for index in open:
						if before[index] == after[index]: continue
						changes.append([number,faction,slot,index,unit])
						var center: Vector2 = View.project(m.slots[index])
						check(before[index] == center and after[index] == center+Vector2(-52,0),"Mission %d : repli depuis le centre" % number)
						check(fallback_free(view,obstacles,board,after,index,center),"Mission %d : repli sur une place libre" % number)
		view.free();plain.free()
	check(total == 13440,"Maillons relevés : %d" % total)
	check(changes == [[192,0,2,5,0],[192,0,2,5,2]],"Maillons déplacés par le repli : %s" % str(changes))
