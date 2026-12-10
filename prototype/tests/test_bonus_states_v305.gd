extends SceneTree
## Bonus acquis (v0.305), demande du porteur « Oui, v0.305 » du 6 décembre 2026 : cinq maquettes de Codex acceptées pour le prototype
## par le porteur le 5 décembre 2026, branchées ensemble.
## - Dernier souffle (e999b439) : « Disponible » puis « Utilisé », lu dans `last_stand_used`.
## - Protections (408e6724) : losanges de la Herse et de la Muraille vivante, pleins tant que la protection reste disponible.
## - Versements d'or (6ad58132) : « 100 or versés » (Trésor de guerre), « 150 or versés » (Fortune royale, remise sur sa ligne).
## - États avec les pictogrammes intégrés (a9f28ece) : repère de la liste sans pictogramme répété, cadre de 22 px à 5 px du bouton.
## - États dans les fiches (001bbdc7) : repère à 16 px après le titre, avec le pictogramme ; 42, 94 et 102 px de large.
## Rendu seulement : aucune règle ni valeur ne change. Rejoue les scénarios des ateliers de Codex dans les deux factions.
const Main = preload("res://scripts/main.gd")
const Model = preload("res://scripts/valley_model.gd")
const BonusIcons = preload("res://scripts/bonus_icons.gd")
const Portraits = preload("res://scripts/portraits.gd")
## Valeurs écrites dans les maquettes de Codex (et non relues dans le jeu, pour qu'une constante modifiée par erreur soit vue).
const STATE_CODES: Array[String] = ["R-47","H-11","R-53"]
const ICONS: Dictionary = {"R-47":"herse_24","H-11":"forteresse_16","R-53":"dernier_souffle_24"}
const DETAIL_WIDTHS: Dictionary = {"R-47":42.0,"H-11":94.0,"R-53":102.0} # Muraille à cinq protections
const LIST_WIDTHS: Dictionary = {"R-47":23.0,"H-11":75.0,"R-53":90.0}
const FILL := Color("c1dba3")
const FILL_EDGE := Color("91ae78")
const HOLLOW := Color("20332b")
const HOLLOW_EDGE := Color("577066")
const FRAMES: Dictionary = {"ready":["20382b","748f65"],"spent":["172e27","49665a"],"used":["292b30","76777d"]}
const AVAILABLE_TINT := Color("dcebc9")
const USED_TINT := Color("d4d1dc")
var checks: int = 0
var failures: int = 0
var seen: Dictionary = {}

func check(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("ÉCHEC : "+text)

func note(key: String) -> void:
	seen[key] = seen.get(key,0)+1

func _initialize() -> void: call_deferred("run")

func run() -> void:
	root.size = Vector2i(1280,800)
	verify_state_rules()
	for side in range(2):
		await verify_list(side,false)
		await verify_list(side,true)
		await verify_details(side)
		await verify_layouts(side)
		await verify_offers(side)
		await verify_gold(side)
		await verify_new_mission(side)
		await verify_short_wall(side)
	print("Cas rencontrés : ",seen)
	print("BONUS_STATES_V305_TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)

# ---------------------------------------------------------------- outils
func make_scene(side: int) -> Node:
	var s = Main.new()
	root.add_child(s);s.set_process(false)
	var m = Model.new()
	check(m.configure_difficulty(1),"Difficulté de l'atelier acceptée")
	s._choose_faction(side,m)
	s.map_view.set_process(false);s.map_view.frozen_ambient = true
	return s

func snapshot(s: Node) -> String:
	var m = s.model
	return JSON.stringify([m.gold,m.fortress_hp,m.max_hp,m.gate_wave,m.wall_wave,m.wall_blocked,m.last_stand_used,m.bonuses,m.bonus_offer,m.wave,m.phase,str(m.rng.state),m.action_history.size(),m.defenders])

## Un ennemi atteint la forteresse (atelier de Codex) : il arrive au bout de sa route en une demi-seconde.
func arrival(s: Node) -> void:
	var m = s.model
	if m.enemies.is_empty(): m.advance(float(m.spawn_schedule[m.spawned].time)-m.elapsed+0.001)
	check(m.enemies.size() == 1,"Un seul ennemi en route")
	var enemy: Dictionary = m.enemies[0]
	enemy.delay = m.elapsed-float(enemy.spawn_time)-(m.enemy_route_length(enemy)-0.25)/float(enemy.speed)
	m.advance(0.5)
	check(m.enemies.is_empty(),"L'ennemi a atteint la forteresse")

## Mission de l'atelier : bonus acquis et calendrier d'arrivées successives.
func prepared(side: int, codes: Array) -> Node:
	var s = make_scene(side)
	s.model.bonuses.assign(codes)
	s.model.spawn_schedule.clear()
	for i in range(int(s.model.hv("wall"))+3): s.model.spawn_schedule.append({"type":1,"time":float(i*2)})
	check(s.model.start(),"Vague lancée")
	return s

func text_rect(label: Label) -> Rect2:
	return Rect2(label.position,Vector2(label.size.x,label.get_line_height()*label.get_line_count()))

func frame(chip: Control) -> Array:
	var style: StyleBoxFlat = chip.get_theme_stylebox("panel")
	return [style.bg_color.to_html(false),style.border_color.to_html(false),style.border_width_left,style.corner_radius_top_left]

func icon_of(chip: Control) -> TextureRect:
	for child in chip.get_children():
		if child is TextureRect: return child
	return null

func caption_of(chip: Control) -> Label:
	for child in chip.get_children():
		if child is Label: return child
	return null

## Losanges dessinés : centres, couleurs de remplissage et de contour, taille de 10 px.
func diamonds(chip: Control, first_x: float) -> Array:
	var result: Array = [0,0,true]
	var polygons: Array = chip.get_children().filter(func(c): return c is Polygon2D)
	var edges: Array = chip.get_children().filter(func(c): return c is Line2D)
	if polygons.size() != edges.size(): result[2] = false
	for cell in range(polygons.size()):
		var polygon: Polygon2D = polygons[cell];var edge: Line2D = edges[cell]
		var anchor := Vector2(first_x+13.0*cell,11)
		var shape := PackedVector2Array([anchor+Vector2(-5,0),anchor+Vector2(0,-5),anchor+Vector2(5,0),anchor+Vector2(0,5),anchor+Vector2(-5,0)])
		var full: bool = polygon.color == FILL
		if full: result[0] += 1
		else: result[1] += 1
		if polygon.polygon != shape or edge.points != shape or edge.width != 1.0 or not edge.antialiased: result[2] = false
		if edge.default_color != (FILL_EDGE if full else HOLLOW_EDGE) or (not full and polygon.color != HOLLOW): result[2] = false
	return result

func click(target: Control) -> void:
	var at: Vector2 = target.get_global_rect().get_center()
	var motion := InputEventMouseMotion.new();motion.position = at;motion.global_position = at
	root.push_input(motion)
	for pressed in [true,false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT;event.pressed = pressed;event.position = at;event.global_position = at
		root.push_input(event)
	await process_frame

# ---------------------------------------------------------------- règles de l'état
func verify_state_rules() -> void:
	var m = Model.new()
	check(BonusIcons.STATE_CODES == STATE_CODES,"Repères pour la Herse, la Muraille vivante et le Dernier souffle seulement")
	check(BonusIcons.STATE_HEIGHT == 22.0 and BonusIcons.STATE_ABOVE_BUTTON == 27.0 and BonusIcons.DIAMOND_STEP == 13.0,"Cadre de 22 px à 5 px du bouton, losanges au pas de 13 px")
	check(BonusIcons.STATE_TITLE_GAP == 16.0 and BonusIcons.STATE_TITLE_DROP == 9.0,"Fiche : 16 px après le titre")
	check(BonusIcons.PAID_GOLD % 100 == "100 or versés","Ligne d'or versé")
	m.phase = "preparation";m.wave = 1
	check(BonusIcons.acquired_state("R-47",m) == {"total":1,"remaining":1},"Préparation de la première vague : Herse disponible")
	check(BonusIcons.acquired_state("H-11",m) == {"total":5,"remaining":5},"Préparation : Muraille à cinq protections")
	check(BonusIcons.acquired_state("R-53",m) == {"used":false},"Dernier souffle disponible au départ")
	m.phase = "combat";m.wave = 3;m.gate_wave = 3;m.wall_wave = 3;m.wall_blocked = 2
	check(BonusIcons.acquired_state("R-47",m).remaining == 0 and BonusIcons.acquired_state("H-11",m).remaining == 3,"Combat : Herse consommée, deux protections de Muraille sur cinq consommées")
	m.wall_blocked = 5
	check(BonusIcons.acquired_state("H-11",m).remaining == 0,"Combat : Muraille épuisée")
	m.phase = "finished"
	check(BonusIcons.acquired_state("R-47",m).remaining == 1 and BonusIcons.acquired_state("H-11",m).remaining == 5,"Entre deux vagues : réserve de la vague suivante")
	m.phase = "combat";m.wall_wave = 2
	check(BonusIcons.acquired_state("H-11",m).remaining == 5,"Passages d'une vague précédente : Muraille rechargée")
	m.phase = "defeat";m.wall_wave = 3;m.wall_blocked = 1
	check(BonusIcons.acquired_state("R-47",m).remaining == 0 and BonusIcons.acquired_state("H-11",m).remaining == 4,"Après la partie : état à la fin de la dernière vague")
	m.rules_v261 = false
	check(BonusIcons.acquired_state("H-11",m) == {"total":3,"remaining":2},"Capacité lue dans le modèle (trois avant la v0.261)")
	m.last_stand_used = true
	check(BonusIcons.acquired_state("R-53",m) == {"used":true},"Dernier souffle utilisé")
	for code in ["R-42","R-59","R-01","H-10",""]: check(BonusIcons.acquired_state(code,m).is_empty(),"%s : pas de repère d'état" % code)
	check(BonusIcons.state_tooltip({"total":5,"remaining":3}) == "Protections restantes : 3 / 5 · Réserve par vague.","Survol des protections")
	check(BonusIcons.state_tooltip({"used":false}) == "Dernier souffle disponible dans cette mission." and BonusIcons.state_tooltip({"used":true}) == "Dernier souffle utilisé dans cette mission.","Survol du Dernier souffle")
	check(BonusIcons.state_width({"total":1,"remaining":1},false) == 23.0 and BonusIcons.state_width({"total":5,"remaining":0},false) == 75.0 and BonusIcons.state_width({"used":true},false) == 90.0,"Largeurs dans la liste : 10 + 13 par losange, 90 px pour le Dernier souffle")
	check(BonusIcons.state_width({"total":1,"remaining":1},true) == 42.0 and BonusIcons.state_width({"total":5,"remaining":0},true) == 94.0 and BonusIcons.state_width({"used":true},true) == 102.0,"Largeurs dans la fiche : 42, 94 et 102 px")
	var chip = BonusIcons.StateChip.new(false)
	check(chip.mouse_filter == Control.MOUSE_FILTER_PASS and chip.focus_mode == Control.FOCUS_NONE,"Repère sans focus, qui laisse passer le clic")
	chip.show_state("H-11",{"total":5,"remaining":3})
	var count: int = chip.get_child_count()
	var first: Node = chip.get_child(0)
	chip.show_state("H-11",{"total":5,"remaining":3})
	check(chip.get_child_count() == count and chip.get_child(0) == first and chip.diamonds() == Vector2i(3,2),"Même état : rien n'est refait")
	chip.show_state("H-11",{"total":5,"remaining":2})
	check(chip.get_child_count() == count and chip.diamonds() == Vector2i(2,3),"Nouvel état : losanges redessinés sans doublon")
	chip.free()

# ---------------------------------------------------------------- liste des bonus acquis (a9f28ece, e999b439, 408e6724)
func check_list_chip(s: Node, index: int, code: String, key: String) -> void:
	var m = s.model
	var chip: Control = s.bonus_states[index]
	var button: Button = s.bonus_detail_buttons[index]
	var scope: Label = s.bonus_scopes[index]
	var card: Panel = s.bonus_cards[index]
	var strip: Control = s.bonus_icon_strips[index]
	var state: Dictionary = BonusIcons.acquired_state(code,m)
	note(code+(" utilisé" if state.get("used",false) or state.get("remaining",1) == 0 else " disponible"))
	check(chip.visible and chip.get_parent() == s.bonus_body,"%s, %s : repère dans la carte" % [key,code])
	check(chip.position == Vector2(button.position.x,button.position.y-27.0),"%s, %s : cadre à 5 px au-dessus du bouton, aligné sur lui (%s)" % [key,code,chip.position])
	var width: float = 10.0+13.0*int(m.hv("wall")) if code == "H-11" else LIST_WIDTHS[code]
	check(chip.size == Vector2(width,22),"%s, %s : cadre de %s × 22 px (%s)" % [key,code,width,chip.size])
	check(icon_of(chip) == null,"%s, %s : pas de pictogramme répété dans la liste" % [key,code])
	check(chip.mouse_filter == Control.MOUSE_FILTER_PASS and chip.tooltip_text == BonusIcons.state_tooltip(state) and chip.accessibility_name == chip.tooltip_text,"%s, %s : état en toutes lettres au survol" % [key,code])
	check(not chip.get_rect().intersects(text_rect(scope).grow(2)),"%s, %s : sous le texte de la portée" % [key,code])
	check(not chip.get_rect().intersects(button.get_rect()),"%s, %s : hors du bouton" % [key,code])
	check(card.get_rect().encloses(chip.get_rect()),"%s, %s : dans la carte" % [key,code])
	check(strip.is_visible_in_tree() and not chip.get_rect().intersects(Rect2(strip.position+card.position,Vector2(32,64))),"%s, %s : colonne de pictogrammes en place" % [key,code])
	check(scope.size.y == chip.position.y-scope.position.y-3.0,"%s, %s : portée arrêtée 3 px au-dessus du cadre" % [key,code])
	if code == "R-53":
		var used: bool = m.last_stand_used
		var caption: Label = caption_of(chip)
		check(frame(chip) == FRAMES["used" if used else "ready"]+[1,4],"%s : cadre %s" % [key,"gris" if used else "vert"])
		check(caption != null and caption.text == ("Utilisé" if used else "Disponible") and caption.get_theme_color("font_color") == (USED_TINT if used else AVAILABLE_TINT),"%s : « %s »" % [key,"Utilisé" if used else "Disponible"])
		check(caption.position == Vector2(7,0) and caption.get_theme_font_size("font_size") == 13 and caption.vertical_alignment == VERTICAL_ALIGNMENT_CENTER and caption.mouse_filter == Control.MOUSE_FILTER_IGNORE,"%s : libellé à 7 px, 13 px, centré" % key)
		check(caption.position.x+caption.get_minimum_size().x <= chip.size.x and caption.size.y >= 22.0,"%s : libellé en entier dans le cadre" % key)
	else:
		var drawn: Array = diamonds(chip,11.0)
		check(drawn[0] == int(state.remaining) and drawn[0]+drawn[1] == int(state.total) and drawn[2],"%s, %s : %d losanges pleins sur %d, de 10 px au pas de 13 px" % [key,code,state.remaining,state.total])
		check(frame(chip) == FRAMES["spent" if int(state.remaining) == 0 else "ready"]+[1,4],"%s, %s : cadre selon les protections restantes" % [key,code])

func verify_list(side: int, dense: bool) -> void:
	var codes: Array = [Model.B_GATE,Model.H_WALL,Model.B_LASTSTAND,0,Model.B_TREASURE,Model.B_ROYAL,1,7] if dense else [Model.B_GATE,Model.H_WALL,Model.B_LASTSTAND]
	var key: String = "%d_%s" % [side,"dense" if dense else "normal"]
	for stage in ["plein","utilisé"]:
		var s = prepared(side,codes)
		var cap: int = int(s.model.hv("wall"))
		if stage == "utilisé":
			s.model.fortress_hp = 1
			for i in range(cap+2): arrival(s)
			check(s.model.last_stand_used and s.model.fortress_hp > 0,"%s : le Dernier souffle a sauvé la forteresse" % key)
		var before: String = snapshot(s)
		s._show_bonuses()
		check(s.overview_open,"%s : bonus acquis affichés" % key)
		for index in range(codes.size()):
			var code: String = str(Model.Campaign.BONUSES[codes[index]].code)
			if code in STATE_CODES: check_list_chip(s,index,code,"%s_%s" % [key,stage])
			else: check(not s.bonus_states[index].visible,"%s, %s : aucun repère d'état" % [key,code])
		for index in range(codes.size(),s.bonus_states.size()): check(not s.bonus_states[index].visible,"%s : emplacement vide sans repère" % key)
		check(not s.bonus_detail_state.visible,"%s : pas de repère de fiche dans la liste" % key)
		var expected: Array = [1,cap] if stage == "plein" else [0,0]
		check([s.bonus_states[0].diamonds().x,s.bonus_states[1].diamonds().x] == expected,"%s, %s : Herse et Muraille %s" % [key,stage,expected])
		if dense:
			check(s.bonus_effects[4].text == "100 or versés","%s : Trésor de guerre, « 100 or versés »" % key)
			check(s.bonus_effects[5].text == s._tie_percent("150 or versés\nPrix −20 %"),"%s : Fortune royale, « 150 or versés », remise sur sa ligne" % key)
			for index in [4,5]:
				var effect: Label = s.bonus_effects[index]
				check(effect.get_line_count() == effect.text.split("\n").size() and effect.get_line_height()*effect.get_line_count() <= effect.size.y,"%s : ligne d'or versé en entier" % key)
		# Le panneau se recalcule à chaque image : un second passage ne change rien.
		var places: Array = s.bonus_states.map(func(c): return [c.visible,c.position,c.size,c.get_child_count()])
		s._update_interface()
		check(places == s.bonus_states.map(func(c): return [c.visible,c.position,c.size,c.get_child_count()]),"%s : repères stables d'une image à l'autre" % key)
		# Les boutons gardent leur zone de clic : un clic ouvre la fiche.
		await click(s.bonus_detail_buttons[2])
		check(s.bonus_detail_index == 2,"%s : le bouton de détail s'ouvre d'un clic" % key)
		s._close_bonus_details();s._close_bonuses()
		check(snapshot(s) == before,"%s, %s : mission inchangée par la consultation" % [key,stage])
		s.free()

# ---------------------------------------------------------------- fiches détaillées (001bbdc7)
func check_detail(s: Node, index: int, code: String, key: String) -> void:
	var m = s.model
	s._open_bonus_details(index)
	var chip: Control = s.bonus_detail_state
	var title: Label = s.bonus_title
	var description: Label = s.bonus_descriptions[index]
	var state: Dictionary = BonusIcons.acquired_state(code,m)
	var used: bool = state.get("used",false) or int(state.get("remaining",1)) == 0
	note("fiche "+code+(" utilisé" if used else ""))
	check(s.bonus_detail_index == index and chip.visible and chip.get_parent() == s.bonus_body,"%s, %s : repère dans la fiche" % [key,code])
	var width: float = title.get_theme_font("font").get_string_size(title.text,HORIZONTAL_ALIGNMENT_LEFT,-1,title.get_theme_font_size("font_size")).x
	check(chip.position == title.position+Vector2(ceilf(width)+16.0,9.0),"%s, %s : 16 px après le titre (%s)" % [key,code,chip.position])
	var expected_width: float = 29.0+13.0*int(m.hv("wall")) if code == "H-11" else DETAIL_WIDTHS[code]
	check(chip.size == Vector2(expected_width,22),"%s, %s : %s × 22 px" % [key,code,expected_width])
	var picture: TextureRect = icon_of(chip)
	check(picture != null and picture.texture == Portraits.icon(ICONS[code]) and picture.position == Vector2(5,3) and picture.size == Vector2(16,16),"%s, %s : pictogramme %s à 16 px" % [key,code,ICONS[code]])
	check(is_equal_approx(picture.modulate.a,0.6 if used else 1.0),"%s, %s : pictogramme atténué une fois l'effet épuisé" % [key,code])
	check(chip.tooltip_text == BonusIcons.state_tooltip(state),"%s, %s : état en toutes lettres au survol" % [key,code])
	check(not chip.get_rect().intersects(description.get_rect()) and chip.get_rect().end.y < description.position.y,"%s, %s : au-dessus de la description" % [key,code])
	check(chip.get_rect().end.x < s.bonus_reroll.position.x,"%s, %s : zone du bouton de droite réservée" % [key,code])
	check(not s.bonus_states[index].is_visible_in_tree(),"%s, %s : repère de la liste caché avec la carte" % [key,code])
	if code == "R-53":
		var caption: Label = caption_of(chip)
		check(caption.text == ("Utilisé" if used else "Disponible") and caption.position == Vector2(27,0) and caption.position.x+caption.get_minimum_size().x <= chip.size.x and caption.get_theme_color("font_color") == (USED_TINT if used else AVAILABLE_TINT),"%s : « %s » après le pictogramme" % [key,caption.text])
		check(frame(chip) == FRAMES["used" if used else "ready"]+[1,4],"%s : cadre du Dernier souffle" % key)
	else:
		var drawn: Array = diamonds(chip,28.0)
		check(drawn[0] == int(state.remaining) and drawn[0]+drawn[1] == int(state.total) and drawn[2],"%s, %s : losanges de la fiche comme dans la liste" % [key,code])
		check(frame(chip) == FRAMES["spent" if int(state.remaining) == 0 else "ready"]+[1,4],"%s, %s : cadre de la fiche" % [key,code])
	s._close_bonus_details()
	check(root.gui_get_focus_owner() == s.bonus_detail_buttons[index] and not chip.visible,"%s, %s : retour au bouton qui a ouvert la fiche" % [key,code])

func verify_details(side: int) -> void:
	var codes: Array = [Model.B_GATE,Model.H_WALL,Model.B_LASTSTAND,0,Model.B_TREASURE,Model.B_ROYAL,1,7]
	var s = prepared(side,codes)
	var cap: int = int(s.model.hv("wall"))
	s.model.fortress_hp = 1
	var steps: Array = [["plein",0,[1,cap],false],["partiel",3,[0,cap-2],false],["utilisé",cap-1,[0,0],true]]
	for step in steps:
		for i in range(int(step[1])): arrival(s)
		var key: String = "%d_%s" % [side,step[0]]
		check([BonusIcons.acquired_state("R-47",s.model).remaining,BonusIcons.acquired_state("H-11",s.model).remaining] == step[2] and s.model.last_stand_used == step[3],"%s : état attendu de l'atelier" % key)
		var before: String = snapshot(s)
		s._show_bonuses()
		for index in range(3): await check_detail(s,index,STATE_CODES[index],key)
		# Fiche d'un autre bonus : pas de repère ; fiche de Trésor de guerre inchangée.
		s._open_bonus_details(4)
		check(not s.bonus_detail_state.visible and s.bonus_descriptions[4].text == s._tie_percent(Model.Campaign.bonus_description(Model.B_TREASURE,side)),"%s : fiche de Trésor de guerre sans repère, description inchangée" % key)
		s._close_bonus_details();s._close_bonuses()
		check(snapshot(s) == before,"%s : mission inchangée par les fiches" % key)
	s.free()

# ---------------------------------------------------------------- dispositions de trois à huit cartes
func verify_layouts(side: int) -> void:
	var fillers: Array = [0,1,7,Model.B_TREASURE,Model.B_ROYAL]
	for count in [3,4,5,6,7,8]:
		for offset in range(count-2):
			var codes: Array = fillers.slice(0,count-3)
			codes.insert(mini(offset,codes.size()),Model.B_LASTSTAND);codes.insert(mini(offset,codes.size()),Model.H_WALL);codes.insert(mini(offset,codes.size()),Model.B_GATE)
			var s = prepared(side,codes)
			s._show_bonuses()
			for index in range(codes.size()):
				var code: String = str(Model.Campaign.BONUSES[codes[index]].code)
				if code in STATE_CODES: check_list_chip(s,index,code,"%d_%d cartes_%d" % [side,count,offset])
			note("%d cartes" % count)
			s.free()

# ---------------------------------------------------------------- offres : ni repère ni or versé
func verify_offers(side: int) -> void:
	var s = make_scene(side)
	var m = s.model
	m.phase = "bonus";m.bonus_offer.assign([Model.B_GATE,Model.B_LASTSTAND,Model.B_ROYAL])
	s._update_interface()
	check(s.bonus_panel.visible and s.bonus_cards[0].visible,"Faction %d : offres affichées" % side)
	for index in range(s.bonus_states.size()): check(not s.bonus_states[index].visible,"Faction %d : aucun repère d'état dans les offres (%d)" % [side,index])
	check(s.bonus_effects[2].text == s._tie_percent("+150 or\nPrix −20 %"),"Faction %d : l'offre de Fortune royale annonce l'or à venir" % side)
	for index in range(3):
		s._open_bonus_details(index)
		check(not s.bonus_detail_state.visible,"Faction %d : pas de repère dans la fiche d'une offre" % side)
		s._close_bonus_details()
	s.free()

# ---------------------------------------------------------------- versements d'or (6ad58132)
func verify_gold(side: int) -> void:
	var s = make_scene(side)
	var m = s.model
	var gold: int = m.gold
	m.phase = "bonus";m.bonus_offer.assign([Model.B_TREASURE,0,1])
	s._update_interface();s._choose_bonus(0)
	check(m.gold == gold+100,"Faction %d : Trésor de guerre verse 100 or" % side)
	m.phase = "bonus";m.bonus_offer.assign([Model.B_ROYAL,0,1])
	s._update_interface();s._choose_bonus(0)
	check(m.gold == gold+250 and m.bonuses == [Model.B_TREASURE,Model.B_ROYAL],"Faction %d : Fortune royale verse 150 or" % side)
	for round in range(2):
		s._show_bonuses()
		check(s.bonus_effects[0].text == "100 or versés" and s.bonus_effects[1].text == s._tie_percent("150 or versés\nPrix −20 %"),"Faction %d : or versé lisible dans les bonus acquis" % side)
		s._close_bonuses()
	check(m.gold == gold+250,"Faction %d : consulter les bonus ne crédite aucun or" % side)
	check(m.buy(0,side*3),"Faction %d : achat d'un défenseur" % side)
	check(m.gold < gold+250,"Faction %d : or dépensé" % side)
	s._show_bonuses()
	check(s.bonus_effects[0].text == "100 or versés" and s.bonus_effects[1].text.begins_with("150 or versés"),"Faction %d : montant versé inchangé après l'achat" % side)
	s._open_bonus_details(1)
	check(s.bonus_descriptions[1].text == s._tie_percent(Model.Campaign.bonus_description(Model.B_ROYAL,side)),"Faction %d : fiche de Fortune royale inchangée" % side)
	s._close_bonus_details();s._close_bonuses()
	s.free()

# ---------------------------------------------------------------- nouvelle mission : Dernier souffle de nouveau disponible
func verify_new_mission(side: int) -> void:
	var s = prepared(side,[Model.B_LASTSTAND])
	s.model.fortress_hp = 1
	arrival(s)
	check(s.model.last_stand_used,"Faction %d : Dernier souffle utilisé" % side)
	s._show_bonuses()
	check(caption_of(s.bonus_states[0]).text == "Utilisé","Faction %d : « Utilisé » après le déclenchement" % side)
	s._close_bonuses()
	# Une vague suivante ne le rend pas disponible.
	s.model.advance(1000)
	check(s.model.phase == "finished","Faction %d : vague terminée après le Dernier souffle (%s)" % [side,s.model.phase])
	if s.model.phase == "finished":
		s._show_bonuses()
		check(caption_of(s.bonus_states[0]).text == "Utilisé","Faction %d : toujours « Utilisé » entre deux vagues" % side)
		s._close_bonuses()
		note("entre deux vagues")
	s.model.reset();s.model.bonuses.assign([Model.B_LASTSTAND])
	s._show_bonuses()
	check(caption_of(s.bonus_states[0]).text == "Disponible" and frame(s.bonus_states[0]) == FRAMES.ready+[1,4],"Faction %d : de nouveau « Disponible » dans une nouvelle mission" % side)
	s._close_bonuses()
	s.free()

## Capacité de la Muraille venue des règles de la partie (trois protections avant la v0.261) : losanges et largeurs suivent.
func verify_short_wall(side: int) -> void:
	var s = make_scene(side)
	s.model.rules_v261 = false
	s.model.bonuses.assign([Model.B_GATE,Model.H_WALL,Model.B_LASTSTAND])
	s._show_bonuses()
	check(s.bonus_states[1].size == Vector2(49,22) and s.bonus_states[1].diamonds() == Vector2i(3,0),"Faction %d : Muraille à trois losanges (49 px)" % side)
	check_list_chip(s,1,"H-11","%d_trois" % side)
	s._open_bonus_details(1)
	check(s.bonus_detail_state.size == Vector2(68,22),"Faction %d : fiche de la Muraille à trois losanges (68 px)" % side)
	s._close_bonus_details();s._close_bonuses()
	s.free()
