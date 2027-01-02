extends SceneTree
## Signaux de fin de vague de la forteresse (v0.307), demande du porteur « Oui, v0.307 » du 6 décembre 2026 : maquettes de Codex acceptées
## pour le prototype par le porteur le 5 décembre 2026, branchées ensemble.
## - Pacte de sang (1884ab7b) : « −1 max » en 14 px à la place du libellé de la forteresse, trait sous le nouveau maximum.
## - Réparations (20105d43) : gain effectif sous la jauge de la forteresse, à (0, +52) de son centre.
## - Dégâts et réparations (2861dbc1) : le cartouche rouge montre la perte des passages, la pastille verte le soin.
## - Intérêts (9da4013a) : versement sur la ligne de l'or, à 7 px du nombre ou à la place du libellé.
## - Forge ardente (21ce9a4a), Promotion et Ascension (d4392fb3) : anneau sur le badge de niveau, dans la passe du défenseur.
## - Effets simultanés (b990427b) : le soin se lit avant la baisse du maximum.
## Rendu seulement : aucune règle ni valeur ne change. Les fins de vague passent par le vrai `_process` du jeu.
const Main = preload("res://scripts/main.gd")
const Model = preload("res://scripts/valley_model.gd")
const View = preload("res://scripts/valley_view.gd")
const Cues = preload("res://scripts/wave_cues.gd")
const Marks = preload("res://scripts/choice_marks.gd")
const Catalogue = preload("res://scripts/campaign_catalogue.gd")
var checks: int = 0
var failures: int = 0
var seen: Dictionary = {}

## Vue qui note l'ordre des dessins : défenseur, badge de niveau, anneau.
class RecordingView extends "res://scripts/valley_view.gd":
	var calls: Array = []
	func _draw_defender_actor(slot: int, point: Vector2) -> void:
		calls.append(["actor",slot,point])
		super._draw_defender_actor(slot,point)
	func _draw_level_badge(center: Vector2, level: int, branch: int) -> void:
		calls.append(["badge",center,level])
		super._draw_level_badge(center,level,branch)
	func _draw_level_ring(badge: Vector2, age: float) -> void:
		calls.append(["ring",badge,age])
		super._draw_level_ring(badge,age)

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
	verify_repair_place()
	for side in range(2):
		verify_counters(side)
		verify_pact(side)
		verify_repairs(side)
		verify_damage(side)
		verify_interest(side)
		await verify_forge(side)
		await verify_promotion(side)
		verify_paired_promotion(side)
		verify_bonus_wave(side)
		await verify_combined(side)
		verify_speed_and_repeat(side)
		verify_reset(side)
	print("Cas rencontrés : ",seen)
	print("WAVE_END_CUES_V307_TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)

# ---------------------------------------------------------------- outils
func make_scene(side: int, chapter: int = 0, view: Node2D = null) -> Node:
	var s = Main.new()
	if view != null:
		s.map_view.free()
		s.map_view = view
	root.add_child(s);s.set_process(false)
	var m = Model.new()
	check(m.configure_difficulty(1),"Difficulté de l'atelier acceptée")
	if chapter > 0: check(m.configure_heroic_bonuses(chapter),"Chapitre héroïque %d accepté" % chapter)
	s._choose_faction(side,m)
	s.map_view.set_process(false);s.map_view.frozen_ambient = true
	return s

## Vague de `count` ennemis déjà en route, chacun infligeant `damage` PV à l'arrivée.
func launch(s: Node, damage: int, count: int = 1) -> void:
	var m = s.model
	m.spawn_schedule.clear()
	for index in range(count): m.spawn_schedule.append({"type":1,"time":0.0})
	check(m.start(),"Vague lancée")
	m.advance(0.01)
	check(m.enemies.size() == count,"%d ennemis en route" % count)
	for enemy in m.enemies: enemy.fortress_damage = damage

## Toutes les arrivées dans la même mise à jour, par le `_process` du jeu (vitesse courante).
func arrive(s: Node, delta: float = 0.5) -> void:
	var m = s.model
	for enemy in m.enemies:
		enemy.delay = m.elapsed-float(enemy.spawn_time)-(m.enemy_route_length(enemy)-0.25)/float(enemy.speed)
	s._process(delta)
	check(m.enemies.is_empty() and not m.active,"Ennemis arrivés, vague close")

func buy_levels(s: Node, side: int, levels: Array) -> void:
	var m = s.model
	m.gold = 2000
	var types: Array = [0,1,2] if side == 0 else [3,4,5]
	for index in range(levels.size()):
		check(m.buy(index+2,types[index]),"Achat à l'emplacement %d" % (index+2))
		while m.defenders[index+2].level < levels[index]: check(m.upgrade(index+2),"Amélioration à l'emplacement %d" % (index+2))

func width(label: Label, text: String) -> float:
	return label.get_theme_font("font").get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,label.get_theme_font_size("font_size")).x

func quiet(s: Node, key: String) -> void:
	check(not s.repair_badge.is_processing() and not s.interest_badge.is_processing(),key+" : pastilles au repos")
	check(not s.max_health_badge.visible and s.counter_captions[0].modulate.a == 1.0,key+" : pas de pastille du maximum")
	check(not s.repair_badge.visible,key+" : pas de pastille de réparation")
	check(not s.interest_badge.visible and s.counter_captions[1].modulate.a == 1.0,key+" : pas de pastille d'intérêts")
	check(s.map_view.level_rings.is_empty(),key+" : pas d'anneau de niveau")

# ---------------------------------------------------------------- valeurs des maquettes
func verify_constants() -> void:
	check(Cues.PACT_FONT == 14 and Marks.BADGE_FONT == 13,"Pacte en 14 px, choix en 13 px")
	check(Cues.REPAIR_OFFSET == Vector2(0,52) and Cues.REPAIR_SIZE == Vector2(56,22) and Cues.REPAIR_RISE == 4.0 and Cues.REPAIR_RISE_TIME == 0.75,"Réparations : 56 × 22 à (0, +52), 4 px en 0,75 s")
	check(Cues.REPAIR_DURATION == 0.95 and Cues.REPAIR_FADE == 0.28 and Cues.REPAIR_ICON.resource_path == "res://assets/ui/icons/soin_24.png","Réparations : 0,95 s dont 0,28 s de fondu, icône soin_24")
	check(Cues.INTEREST_SIZE == Vector2(40,20) and Cues.INTEREST_GAP == 7.0 and Cues.INTEREST_DURATION == 0.95 and Cues.INTEREST_FADE == 0.28 and Cues.INTEREST_RISE == 0.1 and Cues.INTEREST_FLOOR == 0.15,"Intérêts : 40 × 20 à 7 px, 0,1 s, 0,95 s dont 0,28 s")
	check(Cues.RING_DURATION == 0.8 and Cues.RING_FADE == 0.28 and Cues.RING_PULSE == 0.55 and Cues.RING_RADIUS == 10.5 and Cues.RING_WAVE_FROM == 11.0 and Cues.RING_WAVE_GROWTH == 5.0,"Anneau : 10,5 px, second anneau de 11 à 16 px, 0,8 s dont 0,28 s")
	for index in range(1,24):
		var age: float = float(index-1)*0.05
		check(is_equal_approx(Cues.RepairBadge.alpha(age),clampf((0.95-age)/0.28,0.0,1.0)),"Réparations : opacité à %.2f s" % age)
		check(is_equal_approx(Cues.InterestBadge.alpha(age),clampf((0.95-age)/0.28,0.0,1.0)*clampf(age/0.1,0.15,1.0)),"Intérêts : opacité à %.2f s" % age)
		check(is_equal_approx(Marks.MaxHealthBadge.alpha(age),clampf((1.05-age)/0.28,0.0,1.0)*clampf(age/0.1,0.15,1.0)),"Pacte : opacité à %.2f s" % age)
		var badge := Cues.RepairBadge.new()
		badge.age = age
		badge.gain = 8
		var box := Rect2(-28,-11-4*clampf(age/0.75,0.0,1.0),56,22)
		var fade: float = clampf((0.95-age)/0.28,0.0,1.0)
		check(badge.area() == box,"Réparations : cadre à %.2f s" % age)
		check(badge.look() == {"box":box,"bg":Color("142d25",fade),"border":Color("87b48b",fade),"radius":7,"icon":Rect2(box.position+Vector2(5,3),Vector2(16,16)),"icon_tint":Color(1,1,1,fade),"text":"+8","text_at":box.position+Vector2(25,16),"size":15,"color":Color("d4efbc",fade)},"Réparations : dessin de la maquette à %.2f s" % age)
		badge.free()
		var gold := Cues.InterestBadge.new()
		gold.age = age
		gold.gain = 25
		fade = clampf((0.95-age)/0.28,0.0,1.0)*clampf(age/0.1,0.15,1.0)
		check(gold.look() == {"box":Rect2(0,-10,40,20),"bg":Color("352d1d",fade),"border":Color("a8894e",fade),"radius":5,"text":"+25","text_at":Vector2(0,5),"size":14,"color":Color("f9dc97",fade)},"Intérêts : dessin de la maquette à %.2f s" % age)
		gold.free()
		if age >= 0.8: continue
		var center := Vector2(400,300)
		var marks: Dictionary = Cues.ring_marks(center,age)
		var alpha: float = minf(1.0,(0.8-age)/0.28)
		var pulse: float = clampf(age/0.55,0.0,1.0)
		check(marks.radius == 10.5 and marks.width == 1.2 and marks.spark_size == 1.4,"Anneau : 10,5 px, traits de 1,2 px, étincelles de 1,4 px")
		check(marks.ring == Color("ffd19a",alpha) and is_equal_approx(marks.wave_radius,11.0+5*pulse) and marks.wave == Color("e99152",alpha*(1-pulse)*0.85) and marks.spark == Color("ffb870",alpha*(1-pulse)),"Anneau : teintes et rayon à %.2f s" % age)
		var sparks: Array = []
		for spark in range(3): sparks.append(center+Vector2(float(spark-1)*(7+9*pulse),-13-13*pulse+absf(float(spark-1))*5))
		check(marks.sparks == sparks,"Anneau : trois étincelles à %.2f s" % age)
	var events: Array = ["1.000000000 arrivee 4","1.000000000 réparations","1.000000000 intérêts +7","1.000000000 forge 3 niveau 2","1.000000000 pacte 19","1.000000000 vol 5 -10","1.000000000 forge 4 niveau 3"]
	check(Cues.read_events(events,0) == {"interest":7,"pact":-1,"rings":[3,4]},"Journal : intérêts, Pacte et emplacements forgés")
	check(Cues.read_events(events,3) == {"interest":0,"pact":-1,"rings":[3,4]},"Journal : seulement les événements nouveaux")
	check(Cues.read_events(events,9) == {"interest":0,"pact":0,"rings":[]},"Journal : rien au-delà de la fin")

## La pastille de réparation tient sous la jauge, dans la zone de carte, sur les 200 missions.
func verify_repair_place() -> void:
	var places: Dictionary = {}
	for number in range(1,201):
		var m := Model.new(true,Model.Maps.for_id(str(Catalogue.definition(number).map_id)))
		var anchor: Vector2 = View.project(m.path_points[-1])
		var shift: Vector2 = View.fortress_shift(m.map_definition)
		var center: Vector2 = View.fortress_center(anchor,shift)+Vector2(0,52)
		var reach := Rect2(center+Vector2(-28,-15),Vector2(56,26)) # du départ à la fin de la montée
		var gauge: Rect2 = View.fortress_gauge_area(anchor,shift).grow(1.0)
		check(gauge.end.y < reach.position.y and is_equal_approx(reach.get_center().x,gauge.get_center().x),"Mission %d : pastille sous la jauge, centrée" % number)
		check(Rect2(302,60,978,540).encloses(reach),"Mission %d : pastille dans la zone de carte" % number)
		if not Catalogue.Unique.CAMPAIGN.has(number): places[center] = true
	check(places.size() == 2,"Deux places de forteresse hors des champs de bataille propres (%d)" % places.size())

# ---------------------------------------------------------------- compteurs du modèle
func verify_counters(side: int) -> void:
	for case in [[12,20,[Model.B_REPAIRS],2,0],[19,20,[Model.B_REPAIRS],1,0],[20,20,[Model.B_REPAIRS],0,0],[20,20,[Model.H_PACT],0,1],[12,20,[Model.H_PACT],0,0],[19,20,[Model.B_REPAIRS,Model.H_PACT],1,1]]:
		var s = make_scene(side)
		var m = s.model
		m.bonuses.assign(case[2])
		launch(s,0)
		m.max_hp = case[1];m.fortress_hp = case[0]
		arrive(s)
		var key: String = "%d : %d/%d %s" % [side,case[0],case[1],case[2]]
		check(m.repaired_total == case[3] and m.pact_cut_total == case[4],key+" : %d PV rendus, %d retirés par le Pacte (%d, %d)" % [case[3],case[4],m.repaired_total,m.pact_cut_total])
		m.reset()
		check(m.repaired_total == 0 and m.pact_cut_total == 0,key+" : compteurs remis à zéro")
		s.free()

# ---------------------------------------------------------------- Pacte de sang
func check_max_badge(s: Node, amount: int, font: int, key: String) -> void:
	var badge = s.max_health_badge
	var value: Label = s.hp_label
	var caption: Label = s.counter_captions[0]
	check(badge.visible and badge.amount == amount and badge.font_size == font,"%s : pastille %+d en %d px (%d, %d px)" % [key,amount,font,badge.amount,badge.font_size])
	check(badge.label() == ("%s%d max" % ["−" if amount < 0 else "+",absi(amount)]),"%s : libellé « %s »" % [key,badge.label()])
	check(badge.position == Vector2(caption.position.x,value.position.y+value.size.y*0.5) and caption.modulate.a == 0.0,"%s : à la place du libellé, masqué" % key)
	var end: float = value.position.x+value.size.x-width(value," PV")
	check(badge.max_digits == Vector2(end-width(value,str(s.model.max_hp)),end)-Vector2.ONE*badge.position.x,"%s : trait sous le nouveau maximum" % key)
	check(value.text == "%d / %d PV" % [s.model.fortress_hp,s.model.max_hp],"%s : compteur à jour (%s)" % [key,value.text])

func verify_pact(side: int) -> void:
	for case in [[12,20,[Model.H_PACT],12,19],[20,20,[Model.H_PACT],19,19],[12,20,[Model.B_REPAIRS,Model.H_PACT],14,19],[1,1,[Model.H_PACT],1,1],[12,20,[],12,20]]:
		var s = make_scene(side)
		var m = s.model
		m.bonuses.assign(case[2])
		launch(s,0)
		m.max_hp = case[1];m.fortress_hp = case[0]
		s._update_interface()
		arrive(s)
		var key: String = "%d : Pacte %d/%d %s" % [side,case[0],case[1],case[2]]
		check(m.phase == "finished" and m.fortress_hp == case[3] and m.max_hp == case[4],key+" : %d/%d" % [case[3],case[4]])
		check(s.map_view.breach_feedback.is_empty(),key+" : passage sans perte, pas de cartouche rouge")
		if case[4] == case[1]:
			check(not s.max_health_badge.visible and s.counter_captions[0].modulate.a == 1.0,key+" : pas de signal")
			s.free();continue
		check_max_badge(s,-1,14,key)
		var badge = s.max_health_badge
		badge.step(1.04)
		check(badge.visible,key+" : toujours là à 1,04 s")
		badge.step(0.02)
		check(not badge.visible and s.counter_captions[0].modulate.a == 1.0,key+" : fini à 1,05 s, libellé rendu")
		note("pacte")
		s.free()

# ---------------------------------------------------------------- Réparations
func check_repair(s: Node, gain: int, key: String) -> void:
	var badge = s.repair_badge
	var view: Node2D = s.map_view
	var center: Vector2 = View.fortress_center(View.project(view._map_path()[-1]))
	check(badge.visible and badge.gain == gain and badge.age == 0.0 and badge.is_processing(),"%s : pastille +%d, animée (%d)" % [key,gain,badge.gain])
	check(badge.get_parent() == view and view.to_global(badge.position) == view.to_global(center)+Vector2(0,52),"%s : à (0, +52) du centre de la forteresse" % key)
	var panel: Node = s.hp_label
	while panel.get_parent() != s: panel = panel.get_parent()
	check(view.get_index() < panel.get_index(),"%s : sous les panneaux de l'interface" % key)
	check(badge.area() == Rect2(-28,-11,56,22),"%s : cadre de départ" % key)
	if view.fortress_gauge_visible(): check(View.fortress_gauge_area(View.project(view._map_path()[-1])).end.y+1.0 < badge.position.y-15.0,"%s : sous la jauge visible" % key)

func run_repair(s: Node, gain: int, key: String) -> void:
	check_repair(s,gain,key)
	var badge = s.repair_badge
	badge._process(0.75)
	check(badge.visible and badge.area() == Rect2(-28,-15,56,22),key+" : remontée de 4 px à 0,75 s")
	badge._process(0.19)
	check(badge.visible,key+" : toujours là à 0,94 s")
	badge._process(0.02)
	check(not badge.visible and not badge.is_processing(),key+" : fini à 0,95 s")

func verify_repairs(side: int) -> void:
	var cases: Array = [[9,[Model.B_REPAIRS],2],[1,[Model.B_REPAIRS],1],[0,[Model.B_REPAIRS],0],[7,[],0]]
	if side == 1: cases.append([11,[8,Model.B_FORTRESS,Model.B_BASTION,Model.B_REPAIRS],8])
	for case in cases:
		var s = make_scene(side)
		var m = s.model
		m.bonuses.assign(case[1])
		launch(s,0)
		m.fortress_hp = m.max_hp-case[0]
		var hp: int = m.fortress_hp
		s._update_interface()
		arrive(s)
		var key: String = "%d : réparations, %d PV manquants %s" % [side,case[0],case[1]]
		check(m.fortress_hp-hp == case[2],key+" : +%d PV" % case[2])
		check(s.map_view.breach_feedback.is_empty(),key+" : pas de cartouche rouge")
		if case[2] == 0:
			check(not s.repair_badge.visible,key+" : pas de pastille")
		else:
			run_repair(s,case[2],key)
			note("réparations +%d" % case[2])
		s.free()

# ---------------------------------------------------------------- Dégâts et réparations
func verify_damage(side: int) -> void:
	for case in [[1,false,[Model.B_REPAIRS],1,13],[2,false,[Model.B_REPAIRS],2,12],[1,true,[Model.B_REPAIRS],0,14],[2,false,[],2,10]]:
		var s = make_scene(side)
		var m = s.model
		m.fortress_hp = 12
		m.bonuses.assign(case[2])
		if case[1]: m.bonuses.append(Model.B_GATE)
		launch(s,1,case[0])
		arrive(s)
		var key: String = "%d : %d passage(s)%s %s" % [side,case[0]," bloqué" if case[1] else "",case[2]]
		check(m.fortress_hp == case[4] and m.wave_history[-1].damage_taken == case[3],key+" : %d PV perdus, %d PV" % [case[3],case[4]])
		if case[3] > 0:
			check(s.map_view.breach_feedback == {"count":case[0],"damage":case[3]},key+" : cartouche de la perte réelle (%s)" % s.map_view.breach_feedback)
			check(s.map_view.royal_hurt_age == 0.0,key+" : souverain touché")
		else:
			check(s.map_view.breach_feedback.is_empty(),key+" : pas de cartouche rouge")
		if case[2].is_empty(): check(not s.repair_badge.visible,key+" : pas de soin")
		else: check_repair(s,2,key)
		note("dégâts %d, soin %d" % [case[3],0 if case[2].is_empty() else 2])
		s.free()
	# Dernier souffle : inchangé dans ce lot (signal propre prévu ensuite), pas de cartouche quand la forteresse est sauvée.
	var s = make_scene(side)
	var m = s.model
	m.fortress_hp = 1
	m.bonuses.assign([Model.B_LASTSTAND])
	launch(s,1)
	arrive(s)
	check(m.last_stand_used and m.fortress_hp > 1 and s.map_view.breach_feedback.is_empty() and not s.repair_badge.visible,"%d : Dernier souffle sans cartouche ni pastille, comme avant" % side)
	s.free()

# ---------------------------------------------------------------- Intérêts
func check_interest(s: Node, gain: int, swapped: bool, key: String) -> void:
	var badge = s.interest_badge
	var value: Label = s.gold_label
	var caption: Label = s.counter_captions[1]
	var number: float = value.position.x+value.size.x-width(value,value.text)
	check(badge.visible and badge.gain == gain and badge.swapped == swapped and badge.is_processing(),"%s : pastille +%d%s, animée (%d)" % [key,gain," à la place du libellé" if swapped else "",badge.gain])
	check(badge.get_parent() == value.get_parent() and badge.position.y == value.position.y+value.size.y*0.5,"%s : sur la ligne de l'or" % key)
	if swapped:
		check(badge.position.x == caption.position.x and caption.modulate.a == 0.0 and badge.position.x+40+7 < number,"%s : à la place du libellé, avant le nombre" % key)
	else:
		check(is_equal_approx(badge.position.x+40+7,number) and badge.position.x >= caption.position.x+width(caption,caption.text)+7 and caption.modulate.a == 1.0,"%s : à 7 px du nombre, libellé visible" % key)

func verify_interest(side: int) -> void:
	for case in [[78,true,7,false],[380,true,25,false],[99999999,true,25,true],[7,true,0,false],[100,false,0,false]]:
		var s = make_scene(side)
		var m = s.model
		m.bonuses.assign([Model.B_INTEREST] if case[1] else [])
		m.gold = case[0]
		launch(s,0)
		arrive(s)
		var key: String = "%d : intérêts sur %d or" % [side,case[0]]
		check(m.gold == case[0]+case[2],key+" : +%d" % case[2])
		if case[2] == 0:
			check(not s.interest_badge.visible and s.counter_captions[1].modulate.a == 1.0,key+" : pas de pastille")
			s.free();continue
		check_interest(s,case[2],case[3],key)
		var badge = s.interest_badge
		badge._process(0.94)
		check(badge.visible,key+" : toujours là à 0,94 s")
		badge._process(0.02)
		check(not badge.visible and not badge.is_processing() and s.counter_captions[1].modulate.a == 1.0,key+" : fini à 0,95 s, libellé visible")
		note("intérêts +%d" % case[2])
		s.free()
	# Un vol d'or au même instant : la pastille garde le versement de l'événement, pas l'écart du solde.
	var s = make_scene(side)
	var m = s.model
	m.bonuses.assign([Model.B_INTEREST])
	m.gold = 120
	launch(s,1)
	m.enemies[0].type = Model.Attackers.CRAB
	arrive(s)
	var paid: Array = m.event_log.filter(func(event: String) -> bool: return event.contains(" intérêts +"))
	check(paid.size() == 1 and m.event_log.any(func(event: String) -> bool: return event.contains(" vol ")),"%d : vol et intérêts dans la même fin de vague" % side)
	var interest: int = paid[0].get_slice("+",1).to_int() if paid.size() == 1 else -1
	check(interest > 0 and m.gold-120 != interest and s.interest_badge.gain == interest,"%d : pastille +%d malgré le vol (solde %+d)" % [side,interest,m.gold-120])
	s.free()

# ---------------------------------------------------------------- Forge ardente
func ring_order(view: Node2D, slots: Array, key: String) -> void:
	var anchor: Vector2 = View.project(view._map_path()[-1])
	var rings: int = 0
	for index in range(view.calls.size()):
		var call: Array = view.calls[index]
		if call[0] != "ring": continue
		rings += 1
		var actor: int = index-1
		while actor >= 0 and view.calls[actor][0] != "actor": actor -= 1
		var slot: int = view.calls[actor][1] if actor >= 0 else -1
		var point: Vector2 = view.calls[actor][2] if actor >= 0 else Vector2.INF
		check(slot in slots,"%s : anneau sur l'emplacement %d" % [key,slot])
		check(view.calls[index-1][0] == "badge" and view.calls[index-1][1] == point,"%s : anneau juste après le badge de son défenseur" % key)
		check(call[1] == point+View.level_badge_spot(point,anchor),"%s : anneau sur la place du badge" % key)
		check(index+1 == view.calls.size() or view.calls[index+1][0] == "actor","%s : rien d'autre du défenseur après l'anneau" % key)
	check(rings == slots.size(),"%s : %d anneau(x) dessiné(s) (%d)" % [key,slots.size(),rings])

func draw_frame(view: Node2D) -> void:
	view.calls.clear()
	view.queue_redraw()
	await process_frame
	await process_frame

func verify_forge(side: int) -> void:
	for case in [[[1,1,2],true,[2]],[[3,2,3],true,[3]],[[3,3,3],true,[]],[[1,1,1],false,[]]]:
		var s = make_scene(side,0,RecordingView.new())
		var m = s.model
		buy_levels(s,side,case[0])
		m.bonuses.assign([Model.H_FORGE] if case[1] else [])
		launch(s,0)
		var gold: int = m.gold
		arrive(s)
		var key: String = "%d : Forge %s%s" % [side,case[0],"" if case[1] else " sans bonus"]
		check(m.gold == gold,key+" : or inchangé")
		check(s.map_view.level_rings.keys() == case[2] and s.map_view.level_rings.values().all(func(age: float) -> bool: return age == 0.0),key+" : anneau sur %s (%s)" % [case[2],s.map_view.level_rings])
		for slot in case[2]: check(m.defenders[slot].level == case[0][slot-2]+1,key+" : emplacement %d monté d'un niveau" % slot)
		await draw_frame(s.map_view)
		ring_order(s.map_view,case[2],key)
		if not case[2].is_empty():
			s.map_view._process(0.79)
			check(s.map_view.level_rings.size() == 1,key+" : toujours là à 0,79 s")
			s.map_view._process(0.02)
			check(s.map_view.level_rings.is_empty(),key+" : éteint à 0,8 s")
			await draw_frame(s.map_view)
			ring_order(s.map_view,[],key+" après extinction")
			note("forge")
		s.free()

# ---------------------------------------------------------------- Promotion et Ascension
func offers(s: Node, wave: int, codes: Array) -> void:
	var m = s.model
	m.rng.seed = 413
	m.wave = wave
	m.phase = "bonus"
	m.bonus_offer.assign(codes)
	s._update_interface()

func verify_promotion(side: int) -> void:
	for case in [[Model.B_PROMOTION,[1,1,3],[2,2,3],[2,3]],[Model.B_ASCENSION,[1,2,3],[3,3,3],[2,3]],[Model.B_ASCENSION,[3,3,3],[3,3,3],[]]]:
		var s = make_scene(side,0,RecordingView.new())
		var m = s.model
		buy_levels(s,side,case[1])
		offers(s,2,[case[0],Model.B_GATE])
		var gold: int = m.gold
		var refunds: Array = [m.refund(2),m.refund(3),m.refund(4)]
		check(s.map_view.level_rings.is_empty(),"%d : pas d'anneau avant le choix" % side)
		s._choose_bonus(0)
		var key: String = "%d : bonus %d sur %s" % [side,case[0],case[1]]
		check(m.phase != "bonus" and not s.bonus_panel.visible and m.gold == gold,key+" : retour sur le plateau, or inchangé")
		for index in range(3): check(m.defenders[index+2].level == case[2][index] and m.refund(index+2) == refunds[index],key+" : niveau %d et revente gardée à l'emplacement %d" % [case[2][index],index+2])
		check(s.map_view.level_rings.keys() == case[3],key+" : anneaux sur %s (%s)" % [case[3],s.map_view.level_rings])
		await draw_frame(s.map_view)
		ring_order(s.map_view,case[3],key)
		if not case[3].is_empty(): note("promotion")
		s.free()

## Deux choix dans la même vague : les anneaux attendent la fermeture du dernier panneau.
func verify_paired_promotion(side: int) -> void:
	var s = make_scene(side,3)
	var m = s.model
	buy_levels(s,side,[1,2,3])
	offers(s,4,[Model.B_PROMOTION,Model.B_GATE])
	s._choose_bonus(0)
	check(m.heroic_choice and m.phase == "bonus" and m.defenders[2].level == 2,"%d : Promotion puis choix héroïque" % side)
	check(s.map_view.level_rings.is_empty() and s.pending_wave_cues.rings == [2],"%d : anneau gardé pendant le second choix" % side)
	s._choose_bonus(0)
	check(m.phase == "finished" and s.map_view.level_rings.keys() == [2] and s.pending_wave_cues.is_empty(),"%d : anneau au retour sur le plateau" % side)
	note("promotion en deux choix")
	s.free()

# ---------------------------------------------------------------- fin de vague suivie d'un choix
func verify_bonus_wave(side: int) -> void:
	for case in [[8,3,13],[Model.B_GATE,-1,14]]:
		var s = make_scene(side)
		var m = s.model
		buy_levels(s,side,[1,1])
		m.gold = 78
		m.bonuses.assign([Model.B_REPAIRS,Model.B_INTEREST,Model.H_FORGE,Model.H_PACT])
		m.wave = 2
		launch(s,0)
		m.fortress_hp = 12
		arrive(s)
		var key: String = "%d : fin de vague 2 puis bonus %d" % [side,case[0]]
		check(m.phase == "bonus" and s.bonus_panel.visible and m.max_hp == 19 and m.fortress_hp == 14,key+" : panneau de choix ouvert, 14/19 PV")
		quiet(s,key+", panneau ouvert")
		check(s.pending_wave_cues == {"repair":2,"interest":7,"pact":-1,"rings":[2]},key+" : signaux gardés (%s)" % s.pending_wave_cues)
		m.bonus_offer.assign([case[0],Model.B_TREASURE])
		s._update_interface()
		s._choose_bonus(0)
		check(m.phase == "finished" and not s.bonus_panel.visible,key+" : retour sur le plateau")
		check_max_badge(s,case[1],case[2],key)
		check_repair(s,2,key)
		check_interest(s,7,false,key)
		check(s.map_view.level_rings.keys() == [2] and s.pending_wave_cues.is_empty() and s.pending_max_change == 0,key+" : anneau posé, plus rien en attente")
		note("fin de vague puis choix")
		s.free()
	# Deux choix : les signaux attendent les deux panneaux.
	var s = make_scene(side,3)
	var m = s.model
	m.bonuses.assign([Model.B_REPAIRS,Model.H_PACT])
	m.wave = 4
	launch(s,0)
	m.fortress_hp = 12
	arrive(s)
	check(m.phase == "bonus" and m.paired_bonus_choice(),"%d : fin de vague 4 du chapitre 3, deux choix" % side)
	m.bonus_offer.assign([8,Model.B_GATE])
	s._update_interface()
	s._choose_bonus(0)
	check(m.heroic_choice and m.phase == "bonus",side_text(side)+"second choix")
	quiet(s,"%d : entre les deux choix" % side)
	s._choose_bonus(0 if m.bonus_offer[0] not in [8,Model.B_FORTRESS,Model.B_BASTION,Model.B_GAMBLE] else 1) # carte héroïque sans effet sur le maximum
	check(m.phase == "finished",side_text(side)+"retour sur le plateau")
	check_max_badge(s,3,13,"%d : Pacte puis Maçonnerie en deux choix" % side)
	check_repair(s,2,"%d : réparations après deux choix" % side)
	note("fin de vague puis deux choix")
	s.free()

func side_text(side: int) -> String:
	return "%d : " % side

# ---------------------------------------------------------------- effets simultanés
func verify_combined(side: int) -> void:
	var hp: int = 11 if side == 0 else 19
	var gold: int = 78 if side == 0 else 380
	var s = make_scene(side,0,RecordingView.new())
	var m = s.model
	m.gold = 2000
	check(m.buy(2,0 if side == 0 else 3) and m.buy(3,1 if side == 0 else 4),"%d : deux défenseurs" % side)
	m.gold = gold
	m.bonuses.assign([Model.B_REPAIRS,Model.B_INTEREST,Model.H_FORGE,Model.H_PACT])
	launch(s,0)
	m.fortress_hp = hp
	s.combat_numbers_visible = side == 1
	s._update_interface()
	arrive(s)
	var repairs: int = mini(2,20-hp)
	var interest: int = mini(25,int(floor(gold*0.10)))
	var key: String = "%d : effets simultanés depuis %d/20" % [side,hp]
	check(m.phase == "finished" and m.fortress_hp == mini(19,hp+repairs) and m.max_hp == 19 and m.gold == gold+interest,key+" : %d/19 PV, +%d or" % [mini(19,hp+repairs),interest])
	check(m.defenders[2].level == 2 and m.defenders[3].level == 1,key+" : seul l'emplacement 2 est forgé")
	check_max_badge(s,-1,14,key)
	check_repair(s,repairs,key)
	check_interest(s,interest,false,key)
	check(s.map_view.breach_feedback.is_empty(),key+" : pas de cartouche rouge")
	check(s.map_view.level_rings.keys() == [2],key+" : anneau sur l'emplacement 2")
	await draw_frame(s.map_view)
	ring_order(s.map_view,[2],key)
	note("effets simultanés +%d" % repairs)
	s.free()

# ---------------------------------------------------------------- vitesse, répétition, remise à zéro
func verify_speed_and_repeat(side: int) -> void:
	var s = make_scene(side)
	var m = s.model
	buy_levels(s,side,[1])
	m.gold = 78
	m.bonuses.assign([Model.B_REPAIRS,Model.B_INTEREST,Model.H_FORGE,Model.H_PACT])
	launch(s,0)
	m.fortress_hp = 12
	s.speed = 10.0
	arrive(s,0.05)
	var key: String = "%d : vitesse ×10" % side
	check_max_badge(s,-1,14,key)
	check_repair(s,2,key)
	check_interest(s,7,false,key)
	check(s.map_view.level_rings.keys() == [2],key+" : anneau")
	for badge in [s.max_health_badge,s.repair_badge,s.interest_badge]: badge.age = 0.4
	s.map_view.level_rings[2] = 0.4
	s._process(0.01)
	s._show_bonuses()
	s._close_bonuses()
	s._process(0.01)
	s._update_interface()
	check([s.max_health_badge,s.repair_badge,s.interest_badge].all(func(badge: Node2D) -> bool: return badge.visible and badge.age == 0.4) and s.map_view.level_rings == {2:0.4},"%d : rien n'est rejoué sans nouvelle fin de vague, même après un panneau" % side)
	note("sans répétition")
	s.free()

func verify_reset(side: int) -> void:
	var s = make_scene(side)
	var m = s.model
	buy_levels(s,side,[1])
	m.gold = 78
	m.bonuses.assign([Model.B_REPAIRS,Model.B_INTEREST,Model.H_FORGE,Model.H_PACT])
	m.wave = 2
	launch(s,0)
	m.fortress_hp = 12
	arrive(s)
	check(not s.pending_wave_cues.is_empty(),"%d : signaux en attente" % side)
	s.pending_max_change = 4 # comme après le premier de deux choix
	s.repair_badge.start(2,Vector2(400,300))
	s.interest_badge.start(7,s.gold_label,s.counter_captions[1])
	s.max_health_badge.start(-1,s.hp_label,s.counter_captions[0],14)
	s.map_view.ring_levels([2])
	m.phase = "defeat"
	s.summary_open = false
	s._reset()
	check(s.choosing_faction,"%d : partie remise à zéro" % side)
	check(s.pending_wave_cues.is_empty() and s.pending_max_change == 0,"%d : plus rien en attente" % side)
	quiet(s,"%d : après la remise à zéro" % side)
	check(not s.repair_badge.is_processing() and not s.interest_badge.is_processing(),"%d : pastilles arrêtées" % side)
	# Nouvelle partie : les anneaux de la précédente disparaissent avec elle.
	s.map_view.ring_levels([2])
	s.map_view.model = Model.new()
	check(s.map_view.level_rings.is_empty(),"%d : anneaux effacés avec le changement de partie" % side)
	s.free()
