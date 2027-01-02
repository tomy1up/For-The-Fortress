extends RefCounted
## Signaux près de la porte de la forteresse (v0.308), repris des maquettes de Codex acceptées pour le prototype par le porteur le 5 décembre 2026 :
## passage bloqué (e06c3792), Dernier souffle (24707134), protections restantes de la vague (e6bbb2a5) et placement près du vol d'or (cdc81dbd).
## Rendu seulement : les signaux lisent la partie sans la modifier.
const Model = preload("res://scripts/valley_model.gd")
const Portraits = preload("res://scripts/portraits.gd")

## Place habituelle du signal de la porte : à (+63, −18) du centre de la forteresse.
const MARK_OFFSET := Vector2(63,-18)
## Encombrement testé contre les pastilles de vol : rayon maximal de 18 px du signal de protection.
const MARK_REACH := 18.0
## Repli sous la plus basse pastille de vol du même côté : 18 px de rayon et 8 px d'écart (au moins 6 px demandés).
const MARK_DROP := 26.0

## Passage bloqué : médaillon de 26 px, pictogramme de 16 px, anneau extérieur de 14 à 18 px en 0,24 s ; 0,55 s, dont 0,22 s de fondu.
const BLOCK_DURATION := 0.55
const BLOCK_FADE := 0.22
const BLOCK_PULSE := 0.24
const BLOCK_ICONS := {"herse":"herse_24","muraille":"forteresse_16"}

## Dernier souffle : losange doré de 36 × 36 et icône de 24 px ; trois étincelles montent en 0,55 s ; 0,9 s, dont 0,28 s de fondu.
const LAST_STAND_DURATION := 0.9
const LAST_STAND_FADE := 0.28
const LAST_STAND_PULSE := 0.55
const LAST_STAND_ICON: Texture2D = preload("res://assets/ui/icons/dernier_souffle_24.png")

## Protections restantes : cadres de 234 × 22 espacés de 3 px, sous « Chiffres du combat » ou sous le temps de combat ;
## losanges de 10 px au pas de 13 px, le dernier centré à x = 220.
const ROWS_AT := Vector2(22,153)
const ROWS_AT_WITH_NUMBERS := Vector2(22,274)
const ROW_SIZE := Vector2(234,22)
const ROW_STEP := 25.0
const DIAMOND_STEP := 13.0
const DIAMOND_LAST := 220.0

## Signaux portés par les événements ajoutés au journal depuis `from` : première protection qui a servi (« <temps> herse <id> »
## ou « <temps> muraille <id> ») et Dernier souffle (« <temps> dernier souffle »).
static func read_events(events: Array, from: int) -> Dictionary:
	var cues: Dictionary = {"blocked":"","last_stand":false}
	for index in range(from,events.size()):
		var parts: PackedStringArray = str(events[index]).split(" ")
		match parts[1]:
			"herse","muraille": if cues.blocked.is_empty(): cues.blocked = parts[1]
			"dernier": cues.last_stand = true
	return cues

## Panneau de droite : une forteresse du fond (mission 20) porte son signal de l'autre côté.
const PANEL_SIDE := Rect2(940,90,320,260)
static func mark_offset(center: Vector2) -> Vector2:
	var reach := Rect2(center+MARK_OFFSET-Vector2(21,35),Vector2(42,53))
	return Vector2(-MARK_OFFSET.x,MARK_OFFSET.y) if reach.intersects(PANEL_SIDE) else MARK_OFFSET

## Place du signal autour de `center` (centre de la forteresse) : (+63, −18), sauf si son encombrement de 36 × 36 touche une pastille
## de vol (`thefts`) ; il passe alors sous la plus basse pastille de ce côté, à 26 px de son bord.
static func mark_place(center: Vector2, thefts: Array[Rect2]) -> Vector2:
	var place: Vector2 = center+mark_offset(center)
	var reach := Rect2(place-Vector2(MARK_REACH,MARK_REACH),Vector2(MARK_REACH,MARK_REACH)*2.0)
	if not thefts.any(func(area: Rect2) -> bool: return reach.intersects(area)): return place
	for area in thefts:
		if area.position.x < reach.end.x and area.end.x > reach.position.x: place.y = maxf(place.y,area.end.y+MARK_DROP)
	return place

## Protections de la vague en cours, ou de la suivante entre deux vagues : [nom, icône, capacité, restantes] pour la Herse puis la Muraille vivante acquises.
static func protection_state(model: Model) -> Array:
	var wave: int = model.wave+int(model.phase == "finished")
	var state: Array = []
	if Model.B_GATE in model.bonuses: state.append(["Herse","herse_24",1,int(model.gate_wave != wave)])
	if Model.H_WALL in model.bonuses:
		var capacity: int = int(model.hv("wall"))
		state.append(["Muraille vivante","forteresse_16",capacity,capacity-(model.wall_blocked if model.wall_wave == wave else 0)])
	return state

## Signal de la porte (enfant de la vue du plateau, sous les panneaux de l'interface) : protection qui a servi (« herse », « muraille ») ou Dernier souffle (« souffle »).
class GateMark extends Node2D:
	var kind: String = ""
	var age: float = 0.0
	func _init() -> void:
		visible = false
	func _ready() -> void:
		set_process(false) # Godot l'active à l'entrée dans l'arbre : le signal ne vit que le temps de son apparition
	func duration() -> float:
		return LAST_STAND_DURATION if kind == "souffle" else BLOCK_DURATION
	func start(cue: String, at: Vector2) -> void:
		kind = cue
		position = at
		age = 0.0
		visible = true
		set_process(true)
	func step(delta: float) -> void:
		age += maxf(0.0,delta)
		if age >= duration(): finish()
		else: queue_redraw()
	func finish() -> void:
		visible = false
		set_process(false)
	func _process(delta: float) -> void:
		step(delta)
	## Dessin à l'âge courant : médaillon de la protection, ou losange doré du Dernier souffle et ses étincelles.
	func look() -> Dictionary:
		return last_stand_look() if kind == "souffle" else block_look()
	func last_stand_look() -> Dictionary:
		var fade: float = clampf((LAST_STAND_DURATION-age)/LAST_STAND_FADE,0.0,1.0)
		var pulse: float = clampf(age/LAST_STAND_PULSE,0.0,1.0)
		var sparks: Array[PackedVector2Array] = []
		for index in range(3):
			var side: float = float(index-1)
			var point := Vector2(side*(10+9*pulse),-19-13*pulse+absf(side)*5)
			sparks.append(PackedVector2Array([point+Vector2(-2,0),point+Vector2(0,-3),point+Vector2(2,0),point+Vector2(0,3)]))
		return {"rim":PackedVector2Array([Vector2(0,-18),Vector2(18,0),Vector2(0,18),Vector2(-18,0),Vector2(0,-18)]),"fill":Color("2d2722",fade),"edge":Color("ffe2a3",fade),
			"width":1.5,"texture":LAST_STAND_ICON,"icon":Rect2(-12,-12,24,24),"tint":Color(1,1,1,fade),"sparks":sparks,"spark":Color("ffdaa0",fade*(1-pulse))}
	func block_look() -> Dictionary:
		var fade: float = clampf((BLOCK_DURATION-age)/BLOCK_FADE,0.0,1.0)
		var pulse: float = clampf(age/BLOCK_PULSE,0.0,1.0)
		return {"wave_radius":14+4*pulse,"wave":Color("d4e4ae",0.9*(1-pulse)*fade),"radius":13,"disc":Color("142826",fade),"rim":Color("a7c993",fade),
			"texture":Portraits.icon(BLOCK_ICONS[kind]),"icon":Rect2(-8,-8,16,16),"tint":Color(1,1,1,fade)}
	func _draw() -> void:
		var mark: Dictionary = look()
		if kind == "souffle":
			draw_colored_polygon(mark.rim.slice(0,4),mark.fill)
			draw_polyline(mark.rim,mark.edge,mark.width,true)
			draw_texture_rect(mark.texture,mark.icon,false,mark.tint)
			for spark in mark.sparks: draw_colored_polygon(spark,mark.spark)
			return
		draw_arc(Vector2.ZERO,mark.wave_radius,0,TAU,48,mark.wave,1,true)
		draw_circle(Vector2.ZERO,mark.radius,mark.disc,true,-1,true)
		draw_arc(Vector2.ZERO,mark.radius,0,TAU,48,mark.rim,1,true)
		draw_texture_rect(mark.texture,mark.icon,false,mark.tint)

## Protections restantes dans le panneau gauche : un cadre par protection acquise, losange plein par passage encore bloquable,
## losange vide par passage déjà bloqué ; le survol donne le nombre restant. Les cadres ne sont refaits que si l'état change.
class ProtectionRows extends Control:
	var shown: String = ""
	var cards: Array[Panel] = []
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		visible = false
	## Survol d'un cadre : passages que la protection peut encore bloquer.
	static func tooltip(entry: Array) -> String:
		if int(entry[3]) <= 0: return "%s · Utilisée pour cette vague, prête pour la suivante." % entry[0]
		return "%s · Peut encore bloquer %d passage%s." % [entry[0],entry[3],"s" if int(entry[3]) > 1 else ""]
	## `state` : protections à montrer (vide pour rien), `numbers` : chiffres du combat ouverts.
	func refresh(state: Array, numbers: bool) -> void:
		var key: String = var_to_str([state,numbers])
		if key == shown: return
		shown = key
		for card in cards: card.free()
		cards.clear()
		position = ROWS_AT_WITH_NUMBERS if numbers else ROWS_AT
		visible = not state.is_empty()
		for index in range(state.size()): cards.append(_card(state[index],index))
	func _card(entry: Array, index: int) -> Panel:
		var ready: bool = int(entry[3]) > 0
		var card := Panel.new()
		add_child(card)
		card.position = Vector2(0,index*ROW_STEP)
		card.size = ROW_SIZE
		card.mouse_filter = Control.MOUSE_FILTER_STOP
		card.tooltip_text = tooltip(entry)
		var style := StyleBoxFlat.new()
		style.bg_color = Color("1a352b") if ready else Color("172e27")
		style.border_color = Color("4a6955") if ready else Color("355147")
		style.set_border_width_all(1)
		style.set_corner_radius_all(4)
		card.add_theme_stylebox_override("panel",style)
		var icon := TextureRect.new()
		icon.position = Vector2(5,3)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon.focus_mode = Control.FOCUS_NONE
		card.add_child(icon)
		icon.size = Vector2(16,16)
		icon.texture = Portraits.icon(str(entry[1]))
		icon.modulate.a = 1.0 if ready else 0.6
		var label := Label.new()
		label.text = str(entry[0])
		label.position = Vector2(28,0)
		label.size = Vector2(117,22)
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.add_theme_font_size_override("font_size",12)
		label.add_theme_color_override("font_color",Color("d9e6d5") if ready else Color("a6bab0"))
		card.add_child(label)
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		var capacity: int = int(entry[2])
		for block in range(capacity): _diamond(card,Vector2(DIAMOND_LAST-(capacity-1-block)*DIAMOND_STEP,11),block < int(entry[3]))
		return card
	func _diamond(card: Panel, anchor: Vector2, ready: bool) -> void:
		var shape := PackedVector2Array([anchor+Vector2(-5,0),anchor+Vector2(0,-5),anchor+Vector2(5,0),anchor+Vector2(0,5),anchor+Vector2(-5,0)])
		var polygon := Polygon2D.new()
		polygon.polygon = shape
		polygon.color = Color("c1dba3") if ready else Color("20332b")
		card.add_child(polygon)
		var edge := Line2D.new()
		edge.points = shape
		edge.width = 1.0
		edge.antialiased = true
		edge.default_color = Color("91ae78") if ready else Color("577066")
		card.add_child(edge)
