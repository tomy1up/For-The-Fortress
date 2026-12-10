extends RefCounted
## Signaux de fin de vague de la forteresse (v0.307), repris des maquettes de Codex acceptées pour le prototype par le porteur le 5 décembre 2026 :
## Pacte de sang (1884ab7b), Réparations (20105d43), Dégâts et réparations sur la même fin de vague (2861dbc1), Intérêts (9da4013a),
## Forge ardente (21ce9a4a), Promotion et Ascension (d4392fb3), et la vérification conjointe des effets simultanés (b990427b).
## Rendu seulement : les signaux lisent la partie sans la modifier.

## Pacte de sang : la pastille du maximum de PV (`ChoiceMarks.MaxHealthBadge`), en 14 px comme dans sa maquette.
const PACT_FONT := 14

## Réparations : pastille de 56 × 22 sous la jauge de la forteresse, centrée à (0, +52) de son centre ; elle remonte de 4 px en 0,75 s
## et dure 0,95 s, dont 0,28 s de fondu.
const REPAIR_OFFSET := Vector2(0,52)
const REPAIR_SIZE := Vector2(56,22)
const REPAIR_RISE := 4.0
const REPAIR_RISE_TIME := 0.75
const REPAIR_DURATION := 0.95
const REPAIR_FADE := 0.28
const REPAIR_ICON: Texture2D = preload("res://assets/ui/icons/soin_24.png")

## Intérêts : pastille de 40 × 20 sur la ligne de l'or, à 7 px du nombre ; elle apparaît en 0,1 s depuis 15 % et dure 0,95 s, dont 0,28 s de fondu.
const INTEREST_SIZE := Vector2(40,20)
const INTEREST_GAP := 7.0
const INTEREST_DURATION := 0.95
const INTEREST_FADE := 0.28
const INTEREST_RISE := 0.1
const INTEREST_FLOOR := 0.15

## Anneau de niveau (Forge ardente, Promotion, Ascension) : anneau cuivré de 10,5 px sur le badge de niveau, second anneau de 11 à 16 px
## et trois étincelles ; 0,8 s, dont 0,28 s de fondu.
const RING_DURATION := 0.8
const RING_FADE := 0.28
const RING_PULSE := 0.55
const RING_RADIUS := 10.5
const RING_WAVE_FROM := 11.0
const RING_WAVE_GROWTH := 5.0

## Signaux portés par les événements ajoutés au journal depuis `from` (« <temps> intérêts +N », « <temps> pacte <maximum> »,
## « <temps> forge <emplacement> niveau <niveau> ») : intérêts versés, Pacte de sang (−1 par événement) et emplacements forgés.
static func read_events(events: Array, from: int) -> Dictionary:
	var cues: Dictionary = {"interest":0,"pact":0,"rings":[]}
	for index in range(from,events.size()):
		var parts: PackedStringArray = str(events[index]).split(" ")
		match parts[1]:
			"intérêts": cues.interest += parts[2].to_int()
			"pacte": cues.pact -= 1
			"forge": cues.rings.append(parts[2].to_int())
	return cues

## Géométrie et teintes de l'anneau de niveau autour du badge `badge`, à l'âge `age` (moins de 0,8 s : la vue l'éteint ensuite).
static func ring_marks(badge: Vector2, age: float) -> Dictionary:
	var alpha: float = minf(1.0,(RING_DURATION-age)/RING_FADE)
	var pulse: float = clampf(age/RING_PULSE,0.0,1.0)
	var sparks: Array[Vector2] = []
	for index in range(3):
		var side: float = float(index-1)
		sparks.append(badge+Vector2(side*(7+9*pulse),-13-13*pulse+absf(side)*5))
	return {"radius":RING_RADIUS,"width":1.2,"ring":Color("ffd19a",alpha),"wave_radius":RING_WAVE_FROM+RING_WAVE_GROWTH*pulse,"wave":Color("e99152",alpha*(1-pulse)*0.85),"sparks":sparks,"spark_size":1.4,"spark":Color("ffb870",alpha*(1-pulse))}

## Anneau de niveau dessiné par `item` : anneau cuivré, second anneau qui s'élargit, puis trois étincelles.
static func draw_level_ring(item: CanvasItem, badge: Vector2, age: float) -> void:
	var marks: Dictionary = ring_marks(badge,age)
	item.draw_arc(badge,marks.radius,0,TAU,32,marks.ring,marks.width,true)
	item.draw_arc(badge,marks.wave_radius,0,TAU,32,marks.wave,marks.width,true)
	for spark in marks.sparks: item.draw_circle(spark,marks.spark_size,marks.spark,true,-1,true)

## PV rendus par les réparations, sous la jauge de la forteresse (enfant de la vue du plateau, sous les panneaux de l'interface).
class RepairBadge extends Node2D:
	var age: float = 0.0
	var gain: int = 0
	func _init() -> void:
		visible = false
	func _ready() -> void:
		set_process(false) # Godot l'active à l'entrée dans l'arbre : la pastille ne vit que le temps de son signal
	static func alpha(at: float) -> float:
		return clampf((REPAIR_DURATION-at)/REPAIR_FADE,0.0,1.0)
	## Cadre de la pastille autour de son point d'ancrage, à l'âge courant : il remonte de 4 px en 0,75 s.
	func area() -> Rect2:
		return Rect2(-REPAIR_SIZE.x*0.5,-REPAIR_SIZE.y*0.5-REPAIR_RISE*clampf(age/REPAIR_RISE_TIME,0.0,1.0),REPAIR_SIZE.x,REPAIR_SIZE.y)
	func start(change: int, at: Vector2) -> void:
		gain = change
		position = at
		age = 0.0
		visible = true
		set_process(true)
	func step(delta: float) -> void:
		age += maxf(0.0,delta)
		if age >= REPAIR_DURATION: finish()
		else: queue_redraw()
	func finish() -> void:
		visible = false
		set_process(false)
	func _process(delta: float) -> void:
		step(delta)
	## Dessin à l'âge courant : cadre, teintes, icône de soin à 16 px et montant en 15 px.
	func look() -> Dictionary:
		var fade: float = alpha(age)
		var box: Rect2 = area()
		return {"box":box,"bg":Color("142d25",fade),"border":Color("87b48b",fade),"radius":7,"icon":Rect2(box.position+Vector2(5,3),Vector2(16,16)),"icon_tint":Color(1,1,1,fade),
			"text":"+%d" % gain,"text_at":box.position+Vector2(25,16),"size":15,"color":Color("d4efbc",fade)}
	func _draw() -> void:
		var mark: Dictionary = look()
		var card := StyleBoxFlat.new()
		card.bg_color = mark.bg
		card.border_color = mark.border
		card.set_border_width_all(1)
		card.set_corner_radius_all(mark.radius)
		draw_style_box(card,mark.box)
		draw_texture_rect(REPAIR_ICON,mark.icon,false,mark.icon_tint)
		draw_string(ThemeDB.fallback_font,mark.text_at,mark.text,HORIZONTAL_ALIGNMENT_LEFT,-1,mark.size,mark.color)

## Intérêts versés, sur la ligne de l'or : à 7 px du nombre, ou à la place du libellé s'il la toucherait (le libellé revient à la fin).
class InterestBadge extends Node2D:
	var age: float = 0.0
	var gain: int = 0
	var swapped: bool = false
	var caption: Control
	var caption_alpha: float = 1.0
	func _init() -> void:
		visible = false
	func _ready() -> void:
		set_process(false) # Godot l'active à l'entrée dans l'arbre : la pastille ne vit que le temps de son signal
	static func alpha(at: float) -> float:
		return clampf((INTEREST_DURATION-at)/INTEREST_FADE,0.0,1.0)*clampf(at/INTEREST_RISE,INTEREST_FLOOR,1.0)
	static func text_width(label: Label, text: String) -> float:
		return label.get_theme_font("font").get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,label.get_theme_font_size("font_size")).x
	## Pose la pastille sur la ligne de `value` (nombre aligné à droite) ; `label` est le libellé de la même ligne.
	func start(change: int, value: Label, label: Label) -> void:
		caption = label
		caption_alpha = label.modulate.a
		gain = change
		position = Vector2(value.position.x+value.size.x-text_width(value,value.text)-INTEREST_GAP-INTEREST_SIZE.x,value.position.y+value.size.y*0.5)
		swapped = position.x < label.position.x+text_width(label,label.text)+INTEREST_GAP
		if swapped:
			position.x = label.position.x
			label.modulate.a = 0.0
		age = 0.0
		visible = true
		set_process(true)
	func step(delta: float) -> void:
		age += maxf(0.0,delta)
		if age >= INTEREST_DURATION: finish()
		else: queue_redraw()
	func finish() -> void:
		visible = false
		set_process(false)
		if swapped: caption.modulate.a = caption_alpha
	func _process(delta: float) -> void:
		step(delta)
	## Dessin à l'âge courant : cadre ambré et montant signé en 14 px, centré.
	func look() -> Dictionary:
		var fade: float = alpha(age)
		return {"box":Rect2(0,-INTEREST_SIZE.y*0.5,INTEREST_SIZE.x,INTEREST_SIZE.y),"bg":Color("352d1d",fade),"border":Color("a8894e",fade),"radius":5,
			"text":"+%d" % gain,"text_at":Vector2(0,5),"size":14,"color":Color("f9dc97",fade)}
	func _draw() -> void:
		var mark: Dictionary = look()
		var card := StyleBoxFlat.new()
		card.bg_color = mark.bg
		card.border_color = mark.border
		card.set_border_width_all(1)
		card.set_corner_radius_all(mark.radius)
		draw_style_box(card,mark.box)
		draw_string(ThemeDB.fallback_font,mark.text_at,mark.text,HORIZONTAL_ALIGNMENT_CENTER,mark.box.size.x,mark.size,mark.color)
