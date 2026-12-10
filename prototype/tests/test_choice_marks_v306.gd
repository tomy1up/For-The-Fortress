extends SceneTree
## Choix des bonus (v0.306), demande du porteur « Oui, v0.306 » du 6 décembre 2026 : cinq maquettes de Codex acceptées pour le prototype
## par le porteur le 5 décembre 2026, branchées ensemble.
## - Focus au passage au choix héroïque (76ee96d3) : depuis un bouton de choix, le focus va au détail de la première nouvelle carte.
## - Carte active au clavier (699b8b91) : deux coins en haut de la carte dont un bouton a le focus.
## - Relance disponible (c482e5ce) : « Relancer · Gratuit » ou « Relance utilisée », flèche et réserve 1/1 ou 0/1.
## - Deux choix avant la reprise (f2877db1) : deux disques à côté du titre, consigne des 30 s sur le premier panneau.
## - PV de la forteresse après le choix (a6f23fc6) : pastille de variation du maximum, trait sous les chiffres du maximum.
## Rendu seulement : aucune règle ni valeur ne change. Rejoue les scénarios des ateliers de Codex dans les deux factions.
const Main = preload("res://scripts/main.gd")
const Model = preload("res://scripts/valley_model.gd")
const Marks = preload("res://scripts/choice_marks.gd")
## Valeurs écrites dans les maquettes de Codex (et non relues dans le jeu, pour qu'une constante modifiée par erreur soit vue).
const FOCUS_LIGHT := Color("ddf2d8")
const FOCUS_SHADE := Color("26322a")
const READY_TEXT := "Relancer · Gratuit"
const USED_TEXT := "Relance utilisée"
const READY_TIP := "Remplace les offres affichées. Une relance gratuite par partie."
const USED_TIP := "La relance gratuite de cette partie a déjà servi."
const SINGLE_SUBTITLE := "Vague %d terminée · Prenez votre temps. Après le choix : 30 s de préparation."
const PAIRED_SUBTITLE := "Vague %d terminée · 30 s de préparation après les deux choix."
const LONGEST_TITLE := "Choisissez un bonus héroïque"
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
	verify_constants()
	for side in range(2):
		verify_card_focus(side)
		verify_acquired_focus(side)
		verify_transition(side)
		verify_reroll(side)
		verify_steps(side)
		verify_capacity(side)
		verify_paired_capacity(side)
	print("Cas rencontrés : ",seen)
	print("CHOICE_MARKS_V306_TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)

# ---------------------------------------------------------------- outils
func make_case(side: int, chapter: int) -> Node:
	var s = Main.new()
	root.add_child(s);s.set_process(false)
	var m = Model.new()
	check(m.configure_difficulty(1),"Difficulté de l'atelier acceptée")
	if chapter > 0: check(m.configure_heroic_bonuses(chapter),"Chapitre héroïque %d accepté" % chapter)
	s._choose_faction(side,m)
	s.map_view.set_process(false);s.map_view.frozen_ambient = true
	return s

func offers(s: Node, wave: int, codes: Array) -> void:
	var m = s.model
	m.rng.seed = 413
	m.wave = wave
	m.phase = "bonus"
	m.bonus_offer.assign(codes)
	s._update_interface()

func snapshot(s: Node) -> String:
	var m = s.model
	return JSON.stringify([m.gold,m.fortress_hp,m.max_hp,m.bonuses,m.bonus_offer,m.wave,m.phase,m.heroic_choice,m.rerolls_left,str(m.rng.state),m.action_history.size(),m.defenders])

func focused() -> Control:
	return root.gui_get_focus_owner()

func press(action: StringName) -> void:
	for pressed in [true,false]:
		var event := InputEventAction.new()
		event.action = action
		event.pressed = pressed
		root.push_input(event)

func click(target: Control) -> void:
	var at: Vector2 = target.get_global_rect().get_center()
	var motion := InputEventMouseMotion.new();motion.position = at;motion.global_position = at
	root.push_input(motion)
	for pressed in [true,false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT;event.pressed = pressed;event.position = at;event.global_position = at
		root.push_input(event)

## Le repère de carte active suit exactement le focus : coins sur la carte du bouton actif, rien ailleurs.
func expected_slot(s: Node) -> int:
	var owner: Control = focused()
	if owner == null or not s.bonus_panel.visible or s.bonus_detail_index >= 0: return -1
	var slot: int = s.bonus_buttons.find(owner)
	if slot < 0: slot = s.bonus_detail_buttons.find(owner)
	return slot if slot >= 0 and s.bonus_cards[slot].is_visible_in_tree() else -1

func check_focus_mark(s: Node, slot: int, label: String) -> void:
	var mark: Node2D = s.bonus_card_focus
	check(expected_slot(s) == slot,"%s : focus attendu sur la carte %d (%d)" % [label,slot,expected_slot(s)])
	if slot < 0:
		check(not mark.is_visible_in_tree(),"%s : aucun coin hors des boutons des cartes" % label)
		return
	var card: Control = s.bonus_cards[slot]
	check(mark.is_visible_in_tree(),"%s : coins visibles" % label)
	check(mark.position == card.position and mark.extent == card.size,"%s : coins posés sur la carte %d (%s, %s)" % [label,slot,mark.position,mark.extent])
	var w: float = card.size.x
	var shapes: Array = mark.corners()
	check(shapes.size() == 2 and shapes[0] == PackedVector2Array([Vector2(10,22),Vector2(10,10),Vector2(22,10)]) and shapes[1] == PackedVector2Array([Vector2(w-22,10),Vector2(w-10,10),Vector2(w-10,22)]),"%s : coins à 10 px des bords, segments de 12 px" % label)
	check(mark.get_parent() == card.get_parent() and mark.get_index() > card.get_index() and mark.get_index() > s.bonus_buttons[slot].get_index(),"%s : coins dessinés au-dessus de la carte et de ses boutons" % label)
	note("coins carte %d" % slot)

# ---------------------------------------------------------------- constantes
func verify_constants() -> void:
	check(Marks.FOCUS_MARGIN == 10.0 and Marks.FOCUS_LENGTH == 12.0 and Marks.FOCUS_SHADOW_WIDTH == 4.0 and Marks.FOCUS_WIDTH == 1.5,"Coins : marge 10, segments 12, ombre 4, trait 1,5")
	check(Marks.FOCUS_COLOR == FOCUS_LIGHT and Marks.FOCUS_SHADOW == FOCUS_SHADE,"Coins : clair ddf2d8 sur ombre 26322a")
	check(Marks.REROLL_READY == READY_TEXT and Marks.REROLL_USED == USED_TEXT and Marks.REROLL_TOOLTIP == READY_TIP and Marks.REROLL_USED_TOOLTIP == USED_TIP,"Relance : libellés et infobulles de la maquette")
	check(Marks.REROLL_ARROW == Vector2(22,20) and Marks.REROLL_BOX == Rect2(209,9,47,22),"Relance : flèche à (22, 20), réserve dans un cadre de 47 × 22 à (209, 9)")
	check(Marks.STEPS_TITLE == LONGEST_TITLE and Marks.STEPS_GAP == 24.0 and Marks.STEPS_TOP == 32.0 and Marks.STEPS_CENTERS == [Vector2(12,12),Vector2(54,12)],"Deux choix : disques de 24 px reliés par 18 px, 24 px après le titre le plus large")
	check(Marks.PAIRED_SUBTITLE == PAIRED_SUBTITLE,"Deux choix : consigne des 30 s")
	check(Marks.BADGE_SIZE == Vector2(57,20) and Marks.BADGE_DURATION == 1.05 and Marks.BADGE_FADE == 0.28 and Marks.BADGE_UNDERLINE == 12.0,"Pastille : 57 × 20, 1,05 s dont 0,28 s de fondu, trait 12 px sous le centre")
	for pair in [[0.0,0.15],[0.05,0.5],[0.1,1.0],[0.5,1.0],[0.77,1.0],[0.91,0.5],[1.05,0.0],[1.2,0.0]]:
		var value: float = Marks.MaxHealthBadge.alpha(pair[0])
		check(is_equal_approx(value,pair[1]),"Pastille : opacité %.2f à %.2f s (%.3f)" % [pair[1],pair[0],value])
	var mark = Marks.RerollMark.new()
	mark.left = 1
	var look: Dictionary = mark.look()
	check(look.text == Color("dcebc9") and look.bg == Color("234436") and look.border == Color("648a70"),"Relance disponible : flèche dcebc9, cadre 234436 bordé de 648a70")
	mark.left = 0
	look = mark.look()
	check(look.text == Color("8ba095") and look.bg == Color("1a2c25") and look.border == Color("435a4e"),"Relance utilisée : flèche 8ba095, cadre 1a2c25 bordé de 435a4e")
	mark.free()
	var steps = Marks.ChoiceSteps.new()
	steps.second = false
	var first: Dictionary = steps.disc(0);var second: Dictionary = steps.disc(1)
	check(first.rim == Color("c2dba1") and first.bed == Color("2c4935") and not first.done and second.rim == Color("66766a") and second.bed == Color("1b2b24") and not second.done,"Premier choix : disque 1 actif vert, disque 2 éteint")
	steps.second = true
	first = steps.disc(0);second = steps.disc(1)
	check(first.rim == Color("c2dba1") and first.bed == Color("2c4935") and first.done and second.rim == Color("f0c77d") and second.bed == Color("655333") and not second.done,"Choix héroïque : disque 1 coché, disque 2 ambre")
	steps.free()
	var badge = Marks.MaxHealthBadge.new()
	badge.amount = 4
	var tints: Dictionary = badge.tints()
	check(tints.bg == Color("273528") and tints.border == Color("7a9768") and tints.text == Color("dcebc9") and tints.line == Color("badd9f") and badge.label() == "+4 max","Gain : pastille verte « +4 max »")
	badge.amount = -4
	tints = badge.tints()
	check(tints.bg == Color("3b2425") and tints.border == Color("b9766c") and tints.text == Color("ffd4c7") and tints.line == Color("f29e8f") and badge.label() == "−4 max","Perte : pastille cuivrée « −4 max »")
	badge.free()

# ---------------------------------------------------------------- carte active
func verify_card_focus(side: int) -> void:
	for heroic in [false,true]:
		var s = make_case(side,12 if heroic else 0)
		var m = s.model
		offers(s,4,[Model.B_TREASURE,Model.B_GATE,Model.B_REPAIRS])
		if heroic:
			s._choose_bonus(0)
			check(m.heroic_choice and m.bonus_offer.size() == 2,"Choix héroïque ouvert")
		var key: String = "%d_%d" % [side,int(heroic)]
		var before: String = snapshot(s)
		for slot in range(m.bonus_offer.size()):
			s.bonus_buttons[slot].grab_focus()
			check_focus_mark(s,slot,key+" : « Choisir ce bonus » %d" % slot)
			s.bonus_detail_buttons[slot].grab_focus()
			check_focus_mark(s,slot,key+" : « Voir les détails » %d" % slot)
		s.bonus_reroll.grab_focus()
		check_focus_mark(s,-1,key+" : relance")
		s.bonus_detail_buttons[1].grab_focus()
		s.bonus_detail_buttons[1].pressed.emit()
		check(s.bonus_detail_index == 1,key+" : fiche 1 ouverte")
		s.bonus_details_back.grab_focus()
		check_focus_mark(s,-1,key+" : retour de la fiche")
		s.bonus_details_back.pressed.emit()
		check(focused() == s.bonus_detail_buttons[1],key+" : focus rendu au bouton d'origine")
		check_focus_mark(s,1,key+" : retour sur la carte d'origine")
		# Parcours au clavier : le repère suit chaque déplacement du focus.
		s.bonus_buttons[0].grab_focus()
		var path: Array[int] = []
		var owners: Array[Control] = []
		for step in range(8):
			press(&"ui_focus_next" if step < 4 else &"ui_left" if step == 4 else &"ui_up" if step == 5 else &"ui_right")
			check_focus_mark(s,expected_slot(s),key+" : parcours au clavier, étape %d" % step)
			path.append(expected_slot(s))
			if focused() not in owners: owners.append(focused())
		var cards: Array[int] = []
		for slot in path: if slot >= 0 and slot not in cards: cards.append(slot)
		check(owners.size() >= 4 and cards.size() >= 2,key+" : le clavier déplace le focus d'une carte à l'autre (%s)" % [path])
		note("parcours " + str(path))
		check(snapshot(s) == before,key+" : le repère ne change rien à la partie")
		s.bonus_buttons[0].grab_focus()
		s._close_bonuses()
		check(s.bonus_panel.visible,key+" : le choix reste ouvert")
		s.free()

func verify_acquired_focus(side: int) -> void:
	var s = make_case(side,12)
	s.model.bonuses.assign([0,5,12,Model.B_GATE,1,7,10,9])
	s._show_bonuses()
	for slot in [0,3,5,7]:
		s.bonus_detail_buttons[slot].grab_focus()
		check_focus_mark(s,slot,"%d : bonus acquis, détail %d" % [side,slot])
	s.bonus_close.grab_focus()
	check_focus_mark(s,-1,"%d : bonus acquis, fermer" % side)
	s.bonus_detail_buttons[5].grab_focus()
	s.bonus_detail_buttons[5].pressed.emit()
	check_focus_mark(s,-1,"%d : fiche d'un bonus acquis" % side)
	s.bonus_details_back.pressed.emit()
	check_focus_mark(s,5,"%d : retour à la carte 5" % side)
	s._close_bonuses()
	check(not s.bonus_card_focus.is_visible_in_tree(),"%d : coins masqués avec le panneau" % side)
	s.model.bonuses.assign([0])
	s._show_bonuses()
	check_focus_mark(s,expected_slot(s),"%d : réouverture sans focus hérité" % side)
	s.free()

# ---------------------------------------------------------------- passage au choix héroïque
func verify_transition(side: int) -> void:
	for case in [[0,4,3],[1,2,12],[2,4,3]]:
		var s = make_case(side,case[2])
		var m = s.model
		offers(s,case[1],[Model.B_TREASURE,Model.B_GATE,Model.B_REPAIRS])
		var key: String = "%d : bouton %d, vague %d, chapitre %d" % [side,case[0],case[1],case[2]]
		s.bonus_buttons[case[0]].grab_focus()
		press(&"ui_accept")
		check(m.bonuses.size() == 1 and m.heroic_choice and m.phase == "bonus",key+" : Entrée choisit le bonus et ouvre le choix héroïque")
		check(focused() == s.bonus_detail_buttons[0],key+" : focus sur « Voir les détails » de la première carte héroïque")
		check_focus_mark(s,0,key+" : coins sur la première carte héroïque")
		press(&"ui_accept")
		check(s.bonus_detail_index == 0 and m.bonuses.size() == 1,key+" : Entrée ouvre la fiche, sans choisir")
		s.bonus_details_back.pressed.emit()
		check(focused() == s.bonus_detail_buttons[0],key+" : retour au détail de la première carte")
		note("passage")
		s.free()
	# Vrai clic de souris sur « Choisir ce bonus » : le bouton prend le focus, qui passe au détail de la première carte héroïque.
	var clicked = make_case(side,3)
	offers(clicked,4,[Model.B_TREASURE,Model.B_GATE,Model.B_REPAIRS])
	root.gui_release_focus()
	click(clicked.bonus_buttons[1])
	check(clicked.model.heroic_choice and clicked.model.bonuses == [Model.B_GATE],"%d : clic sur le deuxième bouton de choix" % side)
	check(focused() == clicked.bonus_detail_buttons[0],"%d : après un clic, focus sur « Voir les détails » de la première carte héroïque" % side)
	check_focus_mark(clicked,0,"%d : après un clic" % side)
	clicked.free()
	# Sans bouton de choix actif : le focus ne bouge pas.
	var s = make_case(side,3)
	var m = s.model
	offers(s,4,[Model.B_TREASURE,Model.B_GATE,Model.B_REPAIRS])
	s.bonus_detail_buttons[1].grab_focus()
	s._choose_bonus(1)
	check(m.heroic_choice and focused() != s.bonus_detail_buttons[0],"%d : choix sans bouton de choix actif : focus laissé en place" % side)
	# Relance au second écran, puis choix final : le panneau se ferme.
	s.bonus_buttons[0].grab_focus()
	s.bonus_reroll.grab_focus()
	var gold: int = m.gold
	s.bonus_reroll.pressed.emit()
	check(m.heroic_choice and m.bonus_offer.size() == 2 and m.gold == gold and m.rerolls_available() == 0,"%d : relance au second écran" % side)
	check_focus_mark(s,expected_slot(s),"%d : relance au second écran, repère" % side)
	s.bonus_buttons[0].grab_focus()
	press(&"ui_accept")
	check(m.phase == "finished" and not s.bonus_panel.visible and not s.bonus_card_focus.is_visible_in_tree(),"%d : choix final, panneau et repère fermés" % side)
	s.free()
	# Choix unique : rien ne bouge.
	s = make_case(side,0)
	m = s.model
	offers(s,4,[Model.B_TREASURE,Model.B_GATE,Model.B_REPAIRS])
	s.bonus_buttons[2].grab_focus()
	press(&"ui_accept")
	check(m.phase == "finished" and not m.heroic_choice and not s.bonus_panel.visible,"%d : choix unique, panneau fermé" % side)
	check(focused() == null or not focused().is_visible_in_tree() or focused() not in s.bonus_detail_buttons,"%d : choix unique, aucun détail ne prend le focus" % side)
	s.free()

# ---------------------------------------------------------------- relance
func check_reroll(s: Node, left: int, key: String) -> void:
	var button: Button = s.bonus_reroll
	var mark: Node2D = s.bonus_reroll_mark
	check(button.visible and button.disabled == (left == 0),"%s : bouton visible, %s" % [key,"inactif" if left == 0 else "actif"])
	check(button.text == (READY_TEXT if left else USED_TEXT),"%s : libellé « %s »" % [key,button.text])
	check(button.tooltip_text == (READY_TIP if left else USED_TIP),"%s : infobulle" % key)
	check(mark.get_parent() == button and mark.left == left and mark.is_visible_in_tree(),"%s : réserve %d/1 sur le bouton" % [key,left])
	var font: Font = button.get_theme_font("font")
	var width: float = font.get_string_size(button.text,HORIZONTAL_ALIGNMENT_LEFT,-1,button.get_theme_font_size("font_size")).x
	var start: float = (button.size.x-width)*0.5
	check(start > Marks.REROLL_ARROW.x+8.0 and start+width < Marks.REROLL_BOX.position.x,"%s : libellé entre la flèche et la réserve (%.0f à %.0f)" % [key,start,start+width])
	check(Marks.REROLL_BOX.end.x <= button.size.x and Marks.REROLL_BOX.end.y <= button.size.y,"%s : réserve dans le bouton" % key)
	note("relance %d/1" % left)

func verify_reroll(side: int) -> void:
	for case in [[false,true],[true,true],[true,false]]:
		var ruler: bool = case[0];var first: bool = case[1]
		var s = make_case(side,12 if ruler else 0)
		var m = s.model
		offers(s,4,[Model.B_TREASURE,Model.B_GATE,Model.B_REPAIRS])
		var key: String = "%d_%d_%d" % [side,int(ruler),int(first)]
		check_reroll(s,1,key+" ordinaire")
		var gold: int = m.gold
		if first:
			var before: Array = m.bonus_offer.duplicate()
			s.bonus_reroll.pressed.emit()
			check(m.bonus_offer.size() == 3 and m.bonus_offer != before and m.gold == gold,key+" : relance gratuite")
			check_reroll(s,0,key+" ordinaire utilisée")
		if ruler:
			s._choose_bonus(0)
			check(m.heroic_choice and m.bonus_offer.size() == 2,key+" : choix héroïque")
			check_reroll(s,0 if first else 1,key+" héroïque")
			if not first:
				var before: Array = m.bonus_offer.duplicate()
				s.bonus_reroll.pressed.emit()
				check(m.bonus_offer.size() == 2 and m.bonus_offer != before,key+" : relance des offres héroïques")
				check_reroll(s,0,key+" héroïque utilisée")
		var painted: Array = m.bonus_offer.duplicate()
		s.bonus_reroll.pressed.emit()
		check(m.rerolls_available() == 0 and m.bonus_offer == painted,key+" : pas de deuxième relance")
		s.bonus_detail_buttons[0].pressed.emit()
		check(not s.bonus_reroll.is_visible_in_tree() and not s.bonus_reroll_mark.is_visible_in_tree(),key+" : ni relance ni réserve dans la fiche")
		s.free()
	# Anciennes règles : pas de relance, pas de réserve.
	var s = make_case(side,0)
	s.model.rules_v233 = false
	offers(s,4,[Model.B_TREASURE,Model.B_GATE,Model.B_REPAIRS])
	check(not s.bonus_reroll.visible and not s.bonus_reroll_mark.is_visible_in_tree(),"%d : sans relance avant la v0.233" % side)
	s.free()

# ---------------------------------------------------------------- deux choix
func check_steps(s: Node, shown: bool, second: bool, key: String) -> void:
	var steps: Node2D = s.bonus_steps
	var title: Label = s.bonus_title
	check(steps.visible == shown,"%s : disques %s" % [key,"affichés" if shown else "absents"])
	var wave: int = s.model.wave
	check(s.bonus_subtitle.text == ((PAIRED_SUBTITLE if shown and not second else SINGLE_SUBTITLE) % wave),"%s : sous-titre « %s »" % [key,s.bonus_subtitle.text])
	if not shown: return
	var font: Font = title.get_theme_font("font")
	var size: int = title.get_theme_font_size("font_size")
	var longest: float = font.get_string_size(LONGEST_TITLE,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	check(steps.position == Vector2(title.position.x+ceilf(longest)+24.0,32.0),"%s : disques 24 px après le titre le plus large (%s)" % [key,steps.position])
	check(title.position.x+font.get_string_size(title.text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x < steps.position.x,"%s : titre avant les disques" % key)
	check(steps.position.x+68.0 < s.bonus_reroll.position.x,"%s : disques avant la relance" % key)
	check(steps.get_parent() == title.get_parent() and steps.second == second,"%s : étape %d" % [key,2 if second else 1])
	note("disques étape %d" % (2 if second else 1))

func verify_steps(side: int) -> void:
	for case in [[0,4,false],[3,2,false],[3,4,true],[12,2,true]]:
		var s = make_case(side,case[0])
		var m = s.model
		s.autoplay_started = true
		offers(s,case[1],[Model.B_TREASURE,Model.B_GATE])
		var key: String = "%d : chapitre %d, vague %d" % [side,case[0],case[1]]
		s._sync_countdown()
		check(s.countdown_remaining < 0,key+" : décompte désarmé pendant le choix")
		check_steps(s,case[2],false,key+", premier choix")
		s.bonus_detail_buttons[0].pressed.emit()
		check(not s.bonus_steps.visible and s.bonus_subtitle.text == "",key+" : rien dans la fiche")
		s.bonus_details_back.pressed.emit()
		check_steps(s,case[2],false,key+", retour de la fiche")
		if m.rerolls_available() > 0:
			s.bonus_reroll.pressed.emit()
			check_steps(s,case[2],false,key+", après relance")
		s._choose_bonus(0)
		check(m.heroic_choice == case[2],key+" : second choix %s" % ("ouvert" if case[2] else "absent"))
		if case[2]:
			s._sync_countdown()
			check(s.countdown_remaining < 0,key+" : décompte toujours désarmé")
			check_steps(s,true,true,key+", choix héroïque")
			s._choose_bonus(0)
		check(m.phase == "finished" and not s.bonus_panel.visible and not s.bonus_steps.is_visible_in_tree(),key+" : retour sur le plateau")
		s._sync_countdown()
		check(s.countdown_remaining == 30,key+" : 30 s de préparation après le dernier choix")
		s.free()
	# Plus aucune carte héroïque à tirer : un seul choix, annoncé comme tel.
	var s = make_case(side,12)
	var m = s.model
	for code in Model.Campaign.heroic_bonuses_for(12): if code not in m.bonuses: m.bonuses.append(code)
	offers(s,2,[Model.B_TREASURE,Model.B_GATE])
	check_steps(s,false,false,"%d : cartes héroïques épuisées" % side)
	s._choose_bonus(0)
	check(not m.heroic_choice and m.phase == "finished","%d : cartes héroïques épuisées, un seul choix" % side)
	s.free()
	# Règles d'avant la v0.261 : pas de second choix, pas de disques.
	s = make_case(side,12)
	s.model.rules_v261 = false
	offers(s,2,[Model.B_TREASURE,Model.B_GATE])
	check_steps(s,false,false,"%d : avant la v0.261" % side)
	s.free()
	# Bonus acquis : jamais de disques.
	s = make_case(side,12)
	s.model.bonuses.assign([0,5])
	s._show_bonuses()
	check(not s.bonus_steps.visible,"%d : pas de disques dans les bonus acquis" % side)
	s.free()

# ---------------------------------------------------------------- maximum de PV
func check_badge(s: Node, amount: int, key: String) -> void:
	var badge: Node2D = s.max_health_badge
	var value: Label = s.hp_label
	var caption: Label = s.counter_captions[0]
	check(badge.visible and badge.amount == amount,"%s : pastille %+d" % [key,amount])
	check(badge.label() == ("%s%d max" % ["−" if amount < 0 else "+",absi(amount)]),"%s : libellé « %s »" % [key,badge.label()])
	check(badge.get_parent() == value.get_parent() and badge.get_index() == value.get_parent().get_child_count()-1,"%s : pastille au-dessus de la ligne de la forteresse" % key)
	check(badge.position == Vector2(caption.position.x,value.position.y+value.size.y*0.5),"%s : pastille à la place du libellé (%s)" % [key,badge.position])
	check(caption.modulate.a == 0.0,"%s : libellé masqué pendant le signal" % key)
	var font: Font = value.get_theme_font("font")
	var size: int = value.get_theme_font_size("font_size")
	var right: float = value.position.x+value.size.x
	var end: float = right-font.get_string_size(" PV",HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	var start: float = end-font.get_string_size(str(s.model.max_hp),HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	check(value.text == "%d / %d PV" % [s.model.fortress_hp,s.model.max_hp],"%s : compteur à jour (%s)" % [key,value.text])
	check(badge.max_digits == Vector2(start,end)-Vector2.ONE*badge.position.x,"%s : trait sous les chiffres du maximum" % key)
	var text_left: float = right-font.get_string_size(value.text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	check(badge.position.x+57.0+8.0 < text_left,"%s : pastille avant les chiffres (%.0f < %.0f)" % [key,badge.position.x+65.0,text_left])
	note("pastille %+d" % amount)

func verify_capacity(side: int) -> void:
	for case in [[8,12,16,24],[Model.B_FORTRESS,12,20,28],[Model.B_BASTION,12,32,32],[Model.B_GAMBLE,2,1,16]]:
		var s = make_case(side,0)
		var m = s.model
		m.fortress_hp = case[1]
		s._update_interface()
		var caption: Label = s.counter_captions[0]
		var alpha: float = caption.modulate.a
		check(not s.max_health_badge.visible,"%d : pas de pastille avant le choix" % side)
		offers(s,2,[case[0],Model.B_GATE])
		s._choose_bonus(0)
		var key: String = "%d : bonus %d" % [side,case[0]]
		check(m.fortress_hp == case[2] and m.max_hp == case[3],key+" : %d / %d PV" % [case[2],case[3]])
		check_badge(s,case[3]-20,key)
		var badge = s.max_health_badge
		badge.step(0.5)
		check(badge.visible and caption.modulate.a == 0.0 and is_equal_approx(badge.age,0.5),key+" : toujours là à 0,5 s")
		badge.step(0.54)
		check(badge.visible,key+" : toujours là à 1,04 s")
		badge.step(0.02)
		check(not badge.visible and caption.modulate.a == alpha and not badge.is_processing(),key+" : fin du signal à 1,05 s, libellé rendu")
		s.free()
	# Bonus sans effet sur le maximum : rien.
	var s = make_case(side,0)
	offers(s,2,[Model.B_GATE,Model.B_TREASURE])
	s._choose_bonus(0)
	check(not s.max_health_badge.visible and s.counter_captions[0].modulate.a == 1.0,"%d : Herse, pas de pastille" % side)
	s.free()
	# Le signal avance seul avec le temps.
	s = make_case(side,0)
	offers(s,2,[8,Model.B_GATE])
	s._choose_bonus(0)
	check(s.max_health_badge.is_processing(),"%d : la pastille avance avec le temps" % side)
	s.max_health_badge._process(2.0)
	check(not s.max_health_badge.visible and s.counter_captions[0].modulate.a == 1.0,"%d : pastille finie après son temps" % side)
	s.free()

func verify_paired_capacity(side: int) -> void:
	var s = make_case(side,3)
	var m = s.model
	m.fortress_hp = 12
	offers(s,4,[8,Model.B_GATE])
	s._choose_bonus(0)
	check(m.heroic_choice and m.max_hp == 24,"%d : Maçonnerie renforcée puis choix héroïque" % side)
	check(not s.max_health_badge.visible and s.counter_captions[0].modulate.a == 1.0,"%d : pastille gardée en attente pendant le second choix" % side)
	m.bonus_offer.assign([Model.B_BASTION,m.bonus_offer[0] if m.bonus_offer[0] != Model.B_BASTION else m.bonus_offer[1]])
	s._update_interface()
	s._choose_bonus(0)
	check(m.phase == "finished" and m.max_hp == 36 and m.fortress_hp == 36,"%d : Forteresse imprenable au second choix" % side)
	check_badge(s,16,"%d : deux choix" % side)
	s.max_health_badge.finish()
	# Choix suivant sans effet : pas de reste du signal précédent.
	m.wave = 6
	m.phase = "bonus"
	m.bonus_offer.assign([Model.B_TREASURE,Model.B_REPAIRS])
	s._update_interface()
	s._choose_bonus(0)
	check(not s.max_health_badge.visible,"%d : choix suivant sans pastille" % side)
	s.free()
