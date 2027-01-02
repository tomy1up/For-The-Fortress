extends SceneTree
## Signaux près de la porte de la forteresse (v0.308), demande du porteur « Oui, v0.308 » du 6 décembre 2026 : maquettes de Codex acceptées
## pour le prototype par le porteur le 5 décembre 2026, branchées ensemble.
## - Passage bloqué (e06c3792) : pictogramme de la protection qui a servi, près de la porte, pendant 0,55 s.
## - Dernier souffle (24707134) : losange doré au déclenchement effectif du bonus, à la même place, pendant 0,9 s.
## - Protections restantes (e6bbb2a5) : un cadre par protection acquise dans le panneau gauche, losanges pleins ou vides.
## - Signaux simultanés (cdc81dbd) : le signal de la porte passe sous la pastille de vol qui occuperait sa place.
## Rendu seulement : aucune règle ni valeur ne change. Les arrivées passent par le vrai `_process` du jeu.
const Main = preload("res://scripts/main.gd")
const Model = preload("res://scripts/valley_model.gd")
const View = preload("res://scripts/valley_view.gd")
const Gate = preload("res://scripts/gate_cues.gd")
const Portraits = preload("res://scripts/portraits.gd")
const Catalogue = preload("res://scripts/campaign_catalogue.gd")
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
	verify_read_events()
	verify_place_rule()
	verify_places()
	for side in range(2):
		verify_gate(side)
		verify_wall(side)
		verify_simultaneous(side)
		verify_last_stand(side)
		verify_last_stand_priority(side)
		verify_theft(side)
		verify_bonus_wave(side)
		verify_speed_and_repeat(side)
		verify_reset(side)
		verify_rows(side)
		verify_rows_hidden(side)
	print("Cas rencontrés : ",seen)
	print("GATE_CUES_V308_TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)

# ---------------------------------------------------------------- outils
func make_scene(side: int, difficulty: bool = true) -> Node:
	var s = Main.new()
	root.add_child(s);s.set_process(false)
	var m = Model.new()
	if difficulty: check(m.configure_difficulty(1),"Difficulté de l'atelier acceptée")
	s._choose_faction(side,m)
	s.map_view.set_process(false);s.map_view.frozen_ambient = true
	check(not s.gate_mark.visible and not s.gate_mark.is_processing(),"%d : signal de la porte caché et au repos à l'ouverture" % side)
	return s

## Vague de `count` ennemis espacés de 2 s, lancée par le modèle.
func launch(s: Node, count: int, bonuses: Array) -> void:
	var m = s.model
	m.bonuses.assign(bonuses)
	m.spawn_schedule.clear()
	for index in range(count): m.spawn_schedule.append({"type":1,"time":float(index*2)})
	check(m.start(),"Vague lancée")
	s._update_interface()

## Arrivée suivante (atelier de Codex) : apparition par le modèle, arrivée par le vrai `_process` du jeu.
func arrival(s: Node, delta: float = 0.5) -> void:
	var m = s.model
	if m.enemies.is_empty(): m.advance(float(m.spawn_schedule[m.spawned].time)-m.elapsed+0.001)
	check(m.enemies.size() == 1,"Un ennemi en route")
	var enemy: Dictionary = m.enemies[0]
	enemy.delay = m.elapsed-float(enemy.spawn_time)-(m.enemy_route_length(enemy)-0.25)/float(enemy.speed)
	s._process(delta)
	check(m.enemies.is_empty(),"Ennemi arrivé")

## `types` ennemis lancés ensemble et arrivés dans la même mise à jour du jeu.
## `first` : rang de l'ennemi placé plus près de la porte, qui arrive avant les autres dans la même mise à jour.
func together(s: Node, types: Array, bonuses: Array, hp: int = 0, first: int = -1) -> void:
	var m = s.model
	m.bonuses.assign(bonuses)
	m.spawn_schedule.clear()
	for type in types: m.spawn_schedule.append({"type":type,"time":0.0})
	m.spawn_schedule.append({"type":1,"time":10.0}) # la vague continue
	check(m.start(),"Vague lancée")
	if hp > 0: m.fortress_hp = hp
	m.advance(0.01)
	check(m.enemies.size() == types.size(),"%d ennemis en route" % types.size())
	for index in range(m.enemies.size()):
		var enemy: Dictionary = m.enemies[index]
		enemy.delay = m.elapsed-float(enemy.spawn_time)-(m.enemy_route_length(enemy)-(0.05 if index == first else 0.25))/float(enemy.speed)
	s._process(0.5)
	check(m.enemies.is_empty(),"Ennemis arrivés ensemble")

func center_of(s: Node) -> Vector2:
	return View.fortress_center(View.project(s.map_view._map_path()[-1]))

## Signal de la porte `kind` posé à `place`, tout juste lancé, enfant de la vue du plateau sous les panneaux de l'interface.
func check_mark(s: Node, kind: String, place: Vector2, key: String) -> void:
	var mark = s.gate_mark
	check(mark.visible and mark.kind == kind and mark.age == 0.0 and mark.is_processing(),"%s : signal %s, animé (%s, %s)" % [key,kind,mark.kind,mark.visible])
	check(mark.get_parent() == s.map_view and mark.position == place,"%s : à %s (%s)" % [key,place,mark.position])
	var panel: Node = s.hp_label
	while panel.get_parent() != s: panel = panel.get_parent()
	check(s.map_view.get_index() < panel.get_index(),"%s : sous les panneaux de l'interface" % key)

## Fin du signal à sa durée, par son propre `_process` (temps réel).
func check_fade(s: Node, key: String) -> void:
	var mark = s.gate_mark
	var duration: float = 0.9 if mark.kind == "souffle" else 0.55
	mark._process(duration-0.02)
	check(mark.visible and mark.is_processing(),key+" : toujours là juste avant %.2f s" % duration)
	mark._process(0.03)
	check(not mark.visible and not mark.is_processing(),key+" : fini à %.2f s" % duration)

func state(s: Node) -> Array:
	return s.protection_rows.cards.map(func(card: Panel) -> int: return card.get_children().filter(func(item: Node) -> bool: return item is Polygon2D and item.color == Color("c1dba3")).size())

func snapshot(m) -> String:
	return var_to_str([m.fortress_hp,m.max_hp,m.gold,m.wave,m.phase,m.gate_wave,m.wall_wave,m.wall_blocked,m.last_stand_used,m.bonuses,m.event_log.size()])

# ---------------------------------------------------------------- valeurs des maquettes
func verify_constants() -> void:
	check(Gate.MARK_OFFSET == Vector2(63,-18) and Gate.MARK_REACH == 18.0 and Gate.MARK_DROP == 26.0,"Place (+63, −18), encombrement de 18 px, repli à 26 px")
	check(Gate.BLOCK_DURATION == 0.55 and Gate.BLOCK_FADE == 0.22 and Gate.BLOCK_PULSE == 0.24,"Passage bloqué : 0,55 s, fondu de 0,22 s, anneau en 0,24 s")
	check(Gate.BLOCK_ICONS == {"herse":"herse_24","muraille":"forteresse_16"},"Pictogrammes de la Herse et de la Muraille vivante")
	check(Gate.LAST_STAND_DURATION == 0.9 and Gate.LAST_STAND_FADE == 0.28 and Gate.LAST_STAND_PULSE == 0.55,"Dernier souffle : 0,9 s, fondu de 0,28 s, étincelles en 0,55 s")
	check(Gate.LAST_STAND_ICON == load("res://assets/ui/icons/dernier_souffle_24.png"),"Icône du Dernier souffle")
	check(Gate.ROWS_AT == Vector2(22,153) and Gate.ROWS_AT_WITH_NUMBERS == Vector2(22,274) and Gate.ROW_SIZE == Vector2(234,22) and Gate.ROW_STEP == 25.0,"Cadres de 234 × 22 espacés de 3 px, en (22, 153) ou (22, 274)")
	check(Gate.DIAMOND_STEP == 13.0 and Gate.DIAMOND_LAST == 220.0,"Losanges au pas de 13 px, le dernier à x = 220")
	var mark = Gate.GateMark.new()
	check(not mark.visible,"Signal caché avant son premier départ")
	for kind in ["herse","muraille"]:
		mark.kind = kind
		mark.age = 0.0
		var look: Dictionary = mark.look()
		check(look.wave_radius == 14.0 and look.wave == Color("d4e4ae",0.9) and look.radius == 13 and look.disc == Color("142826") and look.rim == Color("a7c993"),"%s : anneau extérieur de 14 px, médaillon de 13 px" % kind)
		check(look.texture == Portraits.icon(Gate.BLOCK_ICONS[kind]) and look.texture != null and look.icon == Rect2(-8,-8,16,16) and look.tint == Color(1,1,1,1),"%s : pictogramme de 16 px" % kind)
		mark.age = 0.12
		look = mark.look()
		check(is_equal_approx(look.wave_radius,16.0) and is_equal_approx(look.wave.a,0.45) and look.disc.a == 1.0,"%s : anneau à 16 px et à moitié éteint à 0,12 s" % kind)
		mark.age = 0.24
		look = mark.look()
		check(look.wave_radius == 18.0 and look.wave.a == 0.0,"%s : anneau à 18 px et éteint à 0,24 s" % kind)
		mark.age = 0.33
		check(mark.look().disc.a == 1.0,"%s : opaque avant le fondu" % kind)
		mark.age = 0.44
		look = mark.look()
		check(is_equal_approx(look.disc.a,0.5) and is_equal_approx(look.rim.a,0.5) and is_equal_approx(look.tint.a,0.5),"%s : à moitié effacé à 0,44 s" % kind)
		mark.age = 0.55
		check(mark.look().disc.a == 0.0 and mark.duration() == 0.55,"%s : effacé à 0,55 s" % kind)
	mark.kind = "souffle"
	mark.age = 0.0
	var look: Dictionary = mark.look()
	check(look.rim == PackedVector2Array([Vector2(0,-18),Vector2(18,0),Vector2(0,18),Vector2(-18,0),Vector2(0,-18)]) and look.fill == Color("2d2722") and look.edge == Color("ffe2a3") and look.width == 1.5,"Losange doré de 36 × 36, trait de 1,5 px")
	check(look.texture == Gate.LAST_STAND_ICON and look.icon == Rect2(-12,-12,24,24) and look.tint == Color(1,1,1,1) and mark.duration() == 0.9,"Icône de 24 px au centre")
	check(look.sparks.size() == 3 and look.sparks[0] == PackedVector2Array([Vector2(-12,-14),Vector2(-10,-17),Vector2(-8,-14),Vector2(-10,-11)]) and look.sparks[1][1] == Vector2(0,-22) and look.sparks[2][0] == Vector2(8,-14),"Trois étincelles sur le bord supérieur")
	check(look.spark == Color("ffdaa0"),"Étincelles dorées")
	mark.age = 0.55
	look = mark.look()
	check(look.sparks[0][0] == Vector2(-21,-27) and look.sparks[1][0] == Vector2(-2,-32) and look.spark.a == 0.0 and look.fill.a == 1.0,"Étincelles montées et éteintes à 0,55 s")
	mark.age = 0.76
	check(is_equal_approx(mark.look().fill.a,0.5) and is_equal_approx(mark.look().edge.a,0.5),"À moitié effacé à 0,76 s")
	mark.age = 0.9
	check(mark.look().fill.a == 0.0,"Effacé à 0,9 s")
	mark.free()
	check(Gate.ProtectionRows.tooltip(["Herse","herse_24",1,1]) == "Herse · Peut encore bloquer 1 passage.","Infobulle d'une protection prête")
	check(Gate.ProtectionRows.tooltip(["Muraille vivante","forteresse_16",3,2]) == "Muraille vivante · Peut encore bloquer 2 passages.","Infobulle au pluriel")
	check(Gate.ProtectionRows.tooltip(["Herse","herse_24",1,0]) == "Herse · Utilisée pour cette vague, prête pour la suivante.","Infobulle d'une protection utilisée")

func verify_read_events() -> void:
	var log: Array = ["1.000000000 arrivee 3","2.000000000 herse 4","2.000000000 arrivee 4"]
	check(Gate.read_events(log,0) == {"blocked":"herse","last_stand":false},"Herse lue dans le journal")
	check(Gate.read_events(log,2) == {"blocked":"","last_stand":false},"Journal lu depuis l'index donné")
	log.append_array(["3.000000000 muraille 5","3.000000000 arrivee 5","3.000000000 herse 6"])
	check(Gate.read_events(log,3).blocked == "muraille" and Gate.read_events(log,0).blocked == "herse","Première protection de la mise à jour")
	log.append("3.500000000 dernier souffle")
	check(Gate.read_events(log,6) == {"blocked":"","last_stand":true} and Gate.read_events(log,4).last_stand,"Dernier souffle lu dans le journal")
	check(Gate.read_events(["4.000000000 intérêts +7","4.000000000 pacte 19","4.000000000 forge 2 niveau 2"],0) == {"blocked":"","last_stand":false},"Rien pour les autres événements")

## Repli sous les pastilles de vol, sur des cadres posés à la main autour d'une forteresse en (1000, 500).
func verify_place_rule() -> void:
	var center := Vector2(1000,500)
	var usual: Vector2 = center+Vector2(63,-18)
	check(Gate.mark_place(center,[]) == usual,"Sans vol : place habituelle")
	check(Gate.mark_place(center,[Rect2(center+Vector2(-160,-51),Vector2(86,25))]) == usual,"Vol de l'autre côté : place habituelle")
	check(Gate.mark_place(center,[Rect2(center+Vector2(66,-110),Vector2(86,25))]) == usual,"Vol plus haut, sans contact : place habituelle")
	check(Gate.mark_place(center,[Rect2(center+Vector2(66,10),Vector2(86,25))]) == usual,"Vol plus bas, sans contact : place habituelle")
	var row0 := Rect2(center+Vector2(66,-51),Vector2(86,25))
	check(Gate.mark_place(center,[row0]) == center+Vector2(63,0),"Vol à droite : sous la pastille, à 26 px")
	check(not Rect2(center+Vector2(45,-18),Vector2(36,36)).intersects(row0.grow(6)),"Au moins 6 px d'écart")
	check(Gate.mark_place(center,[row0,Rect2(center+Vector2(66,-79),Vector2(86,25))]) == center+Vector2(63,0),"Deux rangées : sous la plus basse")
	check(Gate.mark_place(center,[Rect2(center+Vector2(66,-79),Vector2(86,25)),row0,Rect2(center+Vector2(-160,90),Vector2(86,25))]) == center+Vector2(63,0),"Une pastille d'un autre côté ne compte pas")
	check(Gate.mark_place(center,[Rect2(center+Vector2(30,-10),Vector2(86,25))]) == center+Vector2(63,41),"Pastille plus basse que la place : sous elle")
	check(Gate.mark_place(center,[Rect2(center+Vector2(80,-36),Vector2(1,1))]) == center+Vector2(63,-9),"Contact au bord de l'encombrement")
	check(Gate.mark_place(center,[Rect2(center+Vector2(82,-36),Vector2(10,10))]) == usual,"Pas de contact à 1 px du bord")

## Sur les 200 missions : la place habituelle et celle de repli tiennent dans la zone de carte, loin des panneaux, de la jauge et des réparations.
func verify_places() -> void:
	var s = make_scene(0)
	var panels: Array[Rect2] = [s.forecast_panel.get_global_rect(),s.enemy_inspector.get_global_rect(),s.boss_panel.get_global_rect()]
	s.free()
	var places: Dictionary = {}
	for number in range(1,201):
		var m := Model.new(true,Model.Maps.for_id(str(Catalogue.definition(number).map_id)))
		var anchor: Vector2 = View.project(m.path_points[-1])
		var shift: Vector2 = View.fortress_shift(m.map_definition)
		var center: Vector2 = View.fortress_center(anchor,shift)
		var theft: Rect2 = View.theft_area(m.path_points[-1],86.0,0,shift)
		var fallback: Vector2 = Gate.mark_place(center,[theft])
		for place in [Gate.mark_place(center,[]),fallback]:
			var extent := Rect2(place+Vector2(-21,-35),Vector2(42,53)) # losange, étincelles et anneau extérieur
			check(Rect2(302,60,978,540).encloses(extent),"Mission %d : signal en %s dans la zone de carte" % [number,place])
			check(not panels.any(func(panel: Rect2) -> bool: return panel.intersects(extent)),"Mission %d : signal hors des panneaux" % number)
			check(not View.fortress_gauge_area(anchor,shift).grow(4.0).intersects(extent),"Mission %d : signal à l'écart de la jauge" % number)
			check(not Rect2(center+Vector2(-28,37),Vector2(56,26)).intersects(extent),"Mission %d : signal à l'écart des réparations" % number)
		check((fallback == center+Vector2(63,0) or Catalogue.Unique.CAMPAIGN.has(number)) and not Rect2(fallback-Vector2(18,18),Vector2(36,36)).intersects(theft.grow(6.0)),"Mission %d : repli sous la pastille de vol" % number)
		if not Catalogue.Unique.CAMPAIGN.has(number): places[center] = true
	check(places.size() == 2,"Deux places de forteresse hors des champs de bataille propres (%d)" % places.size())

# ---------------------------------------------------------------- passage bloqué
func verify_gate(side: int) -> void:
	var s = make_scene(side)
	var m = s.model
	launch(s,3,[Model.B_GATE])
	var hp: int = m.fortress_hp
	var key: String = "%d : Herse" % side
	check(not s.gate_mark.visible and state(s) == [1],key+" : rien avant l'arrivée, Herse prête")
	arrival(s)
	check(m.fortress_hp == hp and m.gate_wave == m.wave,key+" : passage bloqué sans perte")
	check_mark(s,"herse",center_of(s)+Vector2(63,-18),key)
	check(s.map_view.breach_feedback.is_empty() and s.map_view.royal_hurt_age == 2.0,key+" : ni cartouche ni souverain touché")
	check(state(s) == [0],key+" : Herse utilisée dans le panneau")
	check_fade(s,key)
	arrival(s)
	check(m.fortress_hp == hp-1 and not s.gate_mark.visible,key+" : passage suivant avec perte, pas de signal")
	check(s.map_view.breach_feedback == {"count":1,"damage":1},key+" : le cartouche reste le seul signal")
	arrival(s)
	check(m.phase == "finished" and state(s) == [1] and not s.gate_mark.visible,key+" : vague finie, Herse prête pour la suivante")
	note("herse")
	s.free()

func verify_wall(side: int) -> void:
	var s = make_scene(side)
	var m = s.model
	var capacity: int = m.hv("wall")
	launch(s,capacity+3,[Model.B_GATE,Model.H_WALL])
	var hp: int = m.fortress_hp
	var key: String = "%d : Muraille vivante" % side
	check(state(s) == [1,capacity],key+" : Herse et %d passages prêts" % capacity)
	arrival(s)
	check_mark(s,"herse",center_of(s)+Vector2(63,-18),key+", premier passage")
	check(state(s) == [0,capacity],key+" : Herse utilisée d'abord")
	for blocked in range(1,capacity+1):
		s.gate_mark.age = 0.3
		arrival(s)
		check(m.fortress_hp == hp and m.wall_blocked == blocked,key+" : passage %d bloqué sans perte" % blocked)
		check_mark(s,"muraille",center_of(s)+Vector2(63,-18),key+", passage %d" % blocked)
		check(state(s) == [0,capacity-blocked],key+" : %d losanges pleins" % (capacity-blocked))
	s.gate_mark.age = 0.3
	arrival(s)
	check(m.fortress_hp == hp-1 and s.gate_mark.kind == "muraille" and s.gate_mark.age == 0.3,key+" : protections épuisées, le signal n'est pas relancé")
	check(s.map_view.breach_feedback == {"count":1,"damage":1},key+" : cartouche de la perte")
	check(state(s) == [0,0],key+" : tous les losanges vides")
	note("muraille")
	s.free()

func verify_simultaneous(side: int) -> void:
	# Herse et Muraille dans la même mise à jour : un seul signal, celui de la première protection.
	var s = make_scene(side)
	var capacity: int = s.model.hv("wall")
	together(s,[1,1],[Model.B_GATE,Model.H_WALL])
	var key: String = "%d : Herse et Muraille ensemble" % side
	check(s.model.gate_wave == s.model.wave and s.model.wall_blocked == 1,key+" : deux passages bloqués")
	check_mark(s,"herse",center_of(s)+Vector2(63,-18),key)
	check(state(s) == [0,capacity-1],key+" : les deux protections comptées")
	s.free()
	# Deux passages bloqués par la Muraille : un signal.
	s = make_scene(side)
	together(s,[1,1],[Model.H_WALL])
	check_mark(s,"muraille",center_of(s)+Vector2(63,-18),"%d : deux passages bloqués par la Muraille" % side)
	check(state(s) == [capacity-2],"%d : deux losanges vides" % side)
	s.free()
	# Un passage bloqué et un passage avec perte : le signal de la porte et le cartouche.
	s = make_scene(side)
	var hp: int = s.model.fortress_hp
	together(s,[1,1],[Model.B_GATE])
	key = "%d : passage bloqué et passage avec perte" % side
	check(s.model.fortress_hp == hp-1,key+" : un PV perdu")
	check_mark(s,"herse",center_of(s)+Vector2(63,-18),key)
	check(s.map_view.breach_feedback.damage == 1,key+" : cartouche de la perte")
	note("simultanés")
	s.free()

# ---------------------------------------------------------------- Dernier souffle
func verify_last_stand(side: int) -> void:
	var s = make_scene(side)
	var m = s.model
	launch(s,5,[Model.B_LASTSTAND])
	var initial_max: int = m.max_hp
	m.fortress_hp = 2
	arrival(s)
	var key: String = "%d : Dernier souffle" % side
	check(m.fortress_hp == 1 and not m.last_stand_used and not s.gate_mark.visible,key+" : passage ordinaire, pas de signal")
	var before: String = snapshot(m)
	s.map_view.breach_feedback = {} # cartouche du passage précédent effacé : seul compte celui du sauvetage
	s.map_view.royal_hurt_age = 2.0
	arrival(s)
	check(m.last_stand_used and m.phase == "combat" and m.fortress_hp == (11 if side == 0 else initial_max+6),key+" : forteresse sauvée à %d PV" % m.fortress_hp)
	check_mark(s,"souffle",center_of(s)+Vector2(63,-18),key)
	check(s.map_view.breach_feedback.is_empty(),key+" : pas de cartouche rouge, comme avant")
	check(state(s) == [],key+" : pas de cadre sans protection acquise")
	check_fade(s,key)
	m.fortress_hp = 1
	arrival(s)
	check(m.phase == "defeat" and not s.gate_mark.visible,key+" : défaite après consommation, pas de signal")
	check(before != snapshot(m),"%d : partie bien avancée" % side)
	note("dernier souffle")
	s.free()

func verify_last_stand_priority(side: int) -> void:
	# Herse et Dernier souffle dans la même mise à jour : le Dernier souffle.
	var s = make_scene(side)
	var m = s.model
	together(s,[1,1],[Model.B_GATE,Model.B_LASTSTAND],1)
	var key: String = "%d : Herse puis Dernier souffle ensemble" % side
	check(m.gate_wave == m.wave and m.last_stand_used,key+" : passage bloqué puis forteresse sauvée")
	check_mark(s,"souffle",center_of(s)+Vector2(63,-18),key)
	s.free()
	# Un passage bloqué pendant le Dernier souffle ne l'interrompt pas.
	s = make_scene(side)
	m = s.model
	launch(s,4,[Model.B_LASTSTAND])
	m.fortress_hp = 1
	arrival(s)
	check(s.gate_mark.kind == "souffle","%d : Dernier souffle" % side)
	s.gate_mark.age = 0.3
	m.bonuses.append(Model.B_GATE) # comme une Herse acquise : elle bloque le passage suivant
	arrival(s)
	check(m.gate_wave == m.wave and s.gate_mark.visible and s.gate_mark.kind == "souffle" and s.gate_mark.age == 0.3,"%d : passage bloqué pendant le Dernier souffle, signal gardé" % side)
	s.free()
	# Le Dernier souffle remplace un signal de passage bloqué.
	s = make_scene(side)
	m = s.model
	launch(s,4,[Model.B_GATE,Model.B_LASTSTAND])
	m.fortress_hp = 1
	arrival(s)
	check(s.gate_mark.kind == "herse","%d : passage bloqué d'abord" % side)
	s.gate_mark.age = 0.2
	arrival(s)
	check_mark(s,"souffle",center_of(s)+Vector2(63,-18),"%d : Dernier souffle après un passage bloqué" % side)
	note("priorité du Dernier souffle")
	s.free()

# ---------------------------------------------------------------- vol d'or
## Scénario de la maquette cdc81dbd : la Herse bloque le premier ennemi, le Crabe pilleur passe, fait perdre un PV et vole de l'or.
func crab(side: int, coins: int, order: Array, first: int = -1) -> Node:
	var s = make_scene(side,false)
	s.model.gold = coins
	together(s,order,[Model.B_GATE],0,first)
	return s

func verify_theft(side: int) -> void:
	var s = crab(side,100,[1,Model.Attackers.CRAB])
	var m = s.model
	var view = s.map_view
	var key: String = "%d : Herse et vol d'or" % side
	var thefts: Array[Rect2] = view.theft_areas()
	check(m.gold < 100 and thefts.size() == 1 and m.fortress_hp < Model.INITIAL_HP,key+" : PV perdus et une pastille de vol")
	var center: Vector2 = center_of(s)
	check(Rect2(center+Vector2(45,-36),Vector2(36,36)).intersects(thefts[0]),key+" : la place habituelle touche la pastille")
	check_mark(s,"herse",Vector2(center.x+63,thefts[0].end.y+26),key)
	check(not Rect2(s.gate_mark.position-Vector2(18,18),Vector2(36,36)).intersects(thefts[0].grow(6.0)),key+" : 6 px au moins sous la pastille")
	check(view.breach_feedback.damage == Model.INITIAL_HP-m.fortress_hp,key+" : cartouche de la perte")
	var place: Vector2 = s.gate_mark.position
	m.affix_events.clear() # la pastille de vol s'efface avant le signal
	s._process(0.01)
	s.gate_mark._process(0.3)
	check(s.gate_mark.visible and s.gate_mark.position == place,key+" : place gardée jusqu'au fondu")
	note("vol et Herse")
	s.free()
	s = crab(side,0,[1,Model.Attackers.CRAB])
	check(s.map_view.theft_areas().is_empty(),"%d : sans or, pas de vol" % side)
	check_mark(s,"herse",center_of(s)+Vector2(63,-18),"%d : sans or, place habituelle" % side)
	s.free()
	s = crab(side,100,[Model.Attackers.CRAB,1],0)
	check(s.model.event_log.any(func(event: String) -> bool: return event.ends_with(" herse 0")),"%d : ordre inverse, le Crabe (premier apparu, identifiant 0) arrive le premier" % side)
	check(s.model.gold == 100 and s.map_view.theft_areas().is_empty() and s.map_view.breach_feedback.damage == 1,"%d : ordre inverse, le Crabe est bloqué, l'autre passage fait perdre un PV" % side)
	check_mark(s,"herse",center_of(s)+Vector2(63,-18),"%d : ordre inverse, place habituelle" % side)
	s.free()
	s = make_scene(side,false)
	s.model.gold = 100
	together(s,[Model.Attackers.CRAB],[])
	check(s.map_view.theft_areas().size() == 1 and not s.gate_mark.visible,"%d : sans Herse, seuls le cartouche et le vol" % side)
	s.free()
	# Deux vols séparés de 0,3 s : deux pastilles, la seconde une rangée plus haut, chacune large de son montant plus 40 px.
	s = make_scene(side,false)
	var gate: Vector2 = s.model.path_points[-1]
	var font: Font = s.map_view.font
	s.model.elapsed = 5.0
	s.model.affix_events.assign([{"kind":"theft","time":4.5,"amount":20,"at":gate},{"kind":"theft","time":4.8,"amount":7,"at":gate}])
	var areas: Array[Rect2] = s.map_view.theft_areas()
	check(areas.size() == 2 and areas[0] == View.theft_area(gate,font.get_string_size("−20 or",HORIZONTAL_ALIGNMENT_LEFT,-1,15).x+40.0,0) and areas[1] == View.theft_area(gate,font.get_string_size("−7 or",HORIZONTAL_ALIGNMENT_LEFT,-1,15).x+40.0,1),"%d : deux pastilles de vol, rangée par rangée (%s)" % [side,areas])
	check(areas.size() == 2 and areas[1].position.y == areas[0].position.y-28.0,"%d : seconde pastille 28 px plus haut" % side)
	s.model.elapsed = 5.75
	check(s.map_view.theft_areas().size() == 1,"%d : la première pastille s'efface après 1,2 s" % side)
	s.free()

# ---------------------------------------------------------------- fin de vague suivie d'un choix
func verify_bonus_wave(side: int) -> void:
	for case in [[[Model.B_GATE],"herse",3],[[Model.B_LASTSTAND],"souffle",1]]:
		var s = make_scene(side)
		var m = s.model
		m.wave = 2
		launch(s,1,case[0])
		m.fortress_hp = case[2]
		arrival(s)
		var key: String = "%d : fin de vague 2 sur %s" % [side,case[1]]
		check(m.phase == "bonus" and s.bonus_panel.visible,key+" : panneau de choix ouvert")
		check(not s.gate_mark.visible and not s.protection_rows.visible,key+" : rien sous le panneau")
		check(s.pending_wave_cues.get("blocked","") == ("herse" if case[1] == "herse" else "") and s.pending_wave_cues.get("last_stand",false) == (case[1] == "souffle"),key+" : signal gardé (%s)" % s.pending_wave_cues)
		m.bonus_offer.assign([Model.B_TREASURE,Model.B_REPAIRS])
		s._update_interface()
		s._choose_bonus(0)
		check(m.phase == "finished" and not s.bonus_panel.visible,key+" : retour sur le plateau")
		check_mark(s,case[1],center_of(s)+Vector2(63,-18),key+", au retour")
		check(s.pending_wave_cues.is_empty(),key+" : plus rien en attente")
		check(state(s) == ([1] if case[1] == "herse" else []),key+" : protections de la vague suivante")
		note("fin de vague puis choix")
		s.free()

# ---------------------------------------------------------------- vitesse, répétition, remise à zéro
func verify_speed_and_repeat(side: int) -> void:
	var s = make_scene(side)
	s.speed = 10.0
	launch(s,3,[Model.B_GATE])
	arrival(s,0.05)
	var key: String = "%d : vitesse ×10" % side
	check_mark(s,"herse",center_of(s)+Vector2(63,-18),key)
	s.gate_mark._process(0.5)
	check(s.gate_mark.visible and is_equal_approx(s.gate_mark.age,0.5),key+" : durée en temps réel")
	s.gate_mark.age = 0.3
	s._process(0.01)
	s._show_bonuses()
	s._close_bonuses()
	s._process(0.01)
	s._update_interface()
	check(s.gate_mark.visible and s.gate_mark.age == 0.3,"%d : rien n'est rejoué sans nouveau passage bloqué, même après un panneau" % side)
	note("sans répétition")
	s.free()

func verify_reset(side: int) -> void:
	var s = make_scene(side)
	var m = s.model
	m.wave = 2
	launch(s,1,[Model.B_GATE])
	arrival(s)
	check(s.pending_wave_cues.get("blocked","") == "herse","%d : signal en attente" % side)
	s.gate_mark.start("souffle",Vector2(400,300))
	m.phase = "defeat"
	s.summary_open = false
	s._reset()
	check(s.choosing_faction and s.pending_wave_cues.is_empty(),"%d : partie remise à zéro, plus rien en attente" % side)
	check(not s.gate_mark.visible and not s.gate_mark.is_processing(),"%d : signal de la porte effacé" % side)
	check(not s.protection_rows.visible,"%d : pas de cadre au choix de la faction" % side)
	s.free()

# ---------------------------------------------------------------- protections restantes
func check_rows(s: Node, expected: Array, key: String) -> void:
	var rows = s.protection_rows
	var side: Control = s.hp_label.get_parent()
	var numbers: bool = s.combat_numbers_visible
	check(rows.get_parent() == side and rows.position == (Vector2(22,274) if numbers else Vector2(22,153)),"%s : cadres en %s" % [key,rows.position])
	check(rows.visible == not expected.is_empty() and rows.cards.size() == expected.size(),"%s : %d cadres" % [key,expected.size()])
	check(rows.get_index() < s.max_health_badge.get_index() and rows.get_index() < s.interest_badge.get_index(),key+" : sous les pastilles du panneau")
	var full: Array = s.model.bonuses.filter(func(code: int) -> bool: return code in [Model.B_GATE,Model.H_WALL])
	for index in range(expected.size()):
		var card: Panel = rows.cards[index]
		var gate: bool = index == 0 and Model.B_GATE in s.model.bonuses
		var capacity: int = 1 if gate else int(s.model.hv("wall"))
		var left: int = expected[index]
		var ready: bool = left > 0
		var name: String = "Herse" if gate else "Muraille vivante"
		var label: String = "%s, cadre %d" % [key,index]
		check(card.get_parent() == rows and card.position == Vector2(0,index*25) and card.size == Vector2(234,22),label+" : 234 × 22, au pas de 25 px")
		check(card.mouse_filter == Control.MOUSE_FILTER_STOP and card.tooltip_text == Gate.ProtectionRows.tooltip([name,"",capacity,left]),label+" : infobulle (%s)" % card.tooltip_text)
		var style: StyleBoxFlat = card.get_theme_stylebox("panel")
		check(style.bg_color == (Color("1a352b") if ready else Color("172e27")) and style.border_color == (Color("4a6955") if ready else Color("355147")),label+" : teintes du cadre")
		check(style.border_width_left == 1 and style.border_width_top == 1 and style.border_width_right == 1 and style.border_width_bottom == 1 and style.corner_radius_top_left == 4 and style.corner_radius_bottom_right == 4,label+" : bord de 1 px, coins de 4 px")
		var icon: TextureRect = card.get_child(0)
		check(icon.texture == Portraits.icon("herse_24" if gate else "forteresse_16") and icon.position == Vector2(5,3) and icon.size == Vector2(16,16) and is_equal_approx(icon.modulate.a,1.0 if ready else 0.6),label+" : pictogramme de 16 px")
		check(icon.expand_mode == TextureRect.EXPAND_IGNORE_SIZE and icon.stretch_mode == TextureRect.STRETCH_KEEP_ASPECT_CENTERED and icon.texture_filter == CanvasItem.TEXTURE_FILTER_LINEAR and icon.mouse_filter == Control.MOUSE_FILTER_IGNORE,label+" : pictogramme ajusté")
		var text: Label = card.get_child(1)
		check(text.text == name and text.position == Vector2(28,0) and text.size.x >= 117.0 and 28.0+text.size.x < 215.0-(capacity-1)*13 and text.get_theme_font_size("font_size") == 12 and text.vertical_alignment == VERTICAL_ALIGNMENT_CENTER,label+" : libellé en 12 px, centré, avant les losanges")
		check(text.get_theme_color("font_color") == (Color("d9e6d5") if ready else Color("a6bab0")) and text.mouse_filter == Control.MOUSE_FILTER_IGNORE,label+" : teinte du libellé")
		check(card.get_child_count() == 2+2*capacity,label+" : %d losanges" % capacity)
		for block in range(capacity):
			var anchor := Vector2(220-(capacity-1-block)*13,11)
			var shape := PackedVector2Array([anchor+Vector2(-5,0),anchor+Vector2(0,-5),anchor+Vector2(5,0),anchor+Vector2(0,5),anchor+Vector2(-5,0)])
			var polygon: Polygon2D = card.get_child(2+2*block)
			var edge: Line2D = card.get_child(3+2*block)
			var on: bool = block < left
			check(polygon.polygon == shape and polygon.color == (Color("c1dba3") if on else Color("20332b")),label+" : losange %d %s" % [block,"plein" if on else "vide"])
			check(edge.points == shape and edge.width == 1.0 and edge.antialiased and edge.default_color == (Color("91ae78") if on else Color("577066")),label+" : bord du losange %d" % block)
		var area := Rect2(rows.position+card.position,card.size)
		check(Rect2(Vector2.ZERO,side.size).encloses(area) and area.end.y < s.guidance_label.position.y,label+" : dans le panneau, au-dessus de la consigne")
		check(not area.intersects(s.combat_numbers_button.get_rect()) and not (numbers and (area.intersects(s.time_label.get_rect()) or area.intersects(s.numbers_label.get_rect()))),label+" : à l'écart des chiffres du combat")
	check(full.size() == expected.size(),key+" : un cadre par protection acquise")

func verify_rows(side: int) -> void:
	var s = make_scene(side)
	var m = s.model
	var capacity: int = m.hv("wall")
	var key: String = "%d : protections" % side
	s._update_interface()
	check_rows(s,[],key+", sans bonus")
	m.bonuses.assign([Model.B_GATE])
	s._update_interface()
	check_rows(s,[1],key+", Herse seule en préparation")
	var card: Panel = s.protection_rows.cards[0]
	s._update_interface()
	check(s.protection_rows.cards[0] == card,key+" : cadres gardés tant que rien ne change")
	m.bonuses.assign([Model.H_WALL])
	s._update_interface()
	check_rows(s,[capacity],key+", Muraille seule")
	launch(s,capacity+3,[Model.B_GATE,Model.H_WALL])
	s._update_interface()
	check_rows(s,[1,capacity],key+", pleines")
	var before: String = snapshot(m)
	s._update_interface()
	check(snapshot(m) == before,key+" : les cadres ne changent pas la partie")
	arrival(s)
	check_rows(s,[0,capacity],key+", Herse utilisée")
	arrival(s);arrival(s)
	s.combat_numbers_visible = true
	s._update_interface()
	check_rows(s,[0,capacity-2],key+", chiffres du combat ouverts")
	s.combat_numbers_visible = false
	s._update_interface()
	check_rows(s,[0,capacity-2],key+", chiffres refermés")
	for index in range(capacity-2): arrival(s)
	arrival(s)
	check_rows(s,[0,0],key+", épuisées")
	m.phase = "finished"
	s._update_interface()
	check_rows(s,[1,capacity],key+", entre deux vagues")
	check(m.prepare_next_wave(),key+" : préparation suivante")
	s._update_interface()
	check_rows(s,[1,capacity],key+", vague suivante")
	note("protections")
	s.free()

func verify_rows_hidden(side: int) -> void:
	var s = make_scene(side)
	var m = s.model
	m.bonuses.assign([Model.B_GATE,Model.H_WALL])
	s._update_interface()
	check(s.protection_rows.visible,"%d : cadres visibles en préparation" % side)
	for flag in ["overview_open","summary_open"]:
		s.set(flag,true)
		s._update_interface()
		check(not s.protection_rows.visible,"%d : rien avec %s" % [side,flag])
		s.set(flag,false)
	m.gold = 2000
	check(m.buy(2,0 if side == 0 else 3),"%d : un défenseur" % side)
	s.pending_slot = 2
	s._update_interface()
	check(not s.protection_rows.visible,"%d : rien pendant le choix d'une spécialisation" % side)
	s.pending_slot = -1
	for phase in ["bonus","victory","defeat"]:
		m.phase = phase
		s._update_interface()
		check(not s.protection_rows.visible,"%d : rien en phase %s" % [side,phase])
	m.phase = "combat"
	s._update_interface()
	check(s.protection_rows.visible,"%d : cadres visibles en combat" % side)
	s.free()
