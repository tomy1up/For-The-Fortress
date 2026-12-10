extends RefCounted
## Repères du choix des bonus (v0.306), repris des maquettes de Codex acceptées pour le prototype par le porteur le 5 décembre 2026 :
## carte active au clavier (699b8b91), relance disponible (c482e5ce), deux choix avant la reprise (f2877db1) et variation du maximum
## de PV de la forteresse après le choix (a6f23fc6). Le déplacement du focus au passage au choix héroïque (76ee96d3) est dans `main.gd`.
## Rendu seulement : les états viennent de la partie, que rien ici ne modifie.

# Carte active : deux coins clairs en haut de la carte, à 10 px de ses bords, segments de 12 px, ombre de 4 px et trait de 1,5 px.
const FOCUS_MARGIN := 10.0
const FOCUS_LENGTH := 12.0
const FOCUS_COLOR := Color("ddf2d8")
const FOCUS_SHADOW := Color("26322a")
const FOCUS_SHADOW_WIDTH := 4.0
const FOCUS_WIDTH := 1.5

# Relance : flèche circulaire à gauche du bouton, réserve « 1/1 » ou « 0/1 » dans un cadre de 47 × 22 à droite.
const REROLL_READY := "Relancer · Gratuit"
const REROLL_USED := "Relance utilisée"
const REROLL_TOOLTIP := "Remplace les offres affichées. Une relance gratuite par partie."
const REROLL_USED_TOOLTIP := "La relance gratuite de cette partie a déjà servi."
const REROLL_ARROW := Vector2(22,20)
const REROLL_BOX := Rect2(209,9,47,22)

# Deux choix : disques de 24 px reliés par un trait de 18 px, 24 px après le titre le plus large, en haut du panneau.
const STEPS_TITLE := "Choisissez un bonus héroïque"
const STEPS_GAP := 24.0
const STEPS_TOP := 32.0
const STEPS_WIDTH := 66.0
const STEPS_CENTERS: Array[Vector2] = [Vector2(12,12),Vector2(54,12)]
const PAIRED_SUBTITLE := "Vague %d terminée · 30 s de préparation après les deux choix."

# Maximum de PV : pastille de 57 × 20 à la place du libellé « Forteresse », trait sous les chiffres du maximum ; 1,05 s dont 0,28 s de fondu.
const BADGE_SIZE := Vector2(57,20)
const BADGE_DURATION := 1.05
const BADGE_FADE := 0.28
const BADGE_RISE := 0.1
const BADGE_FLOOR := 0.15
const BADGE_UNDERLINE := 12.0
const BADGE_FONT := 13 # après un choix ; le Pacte de sang (v0.307) passe sa propre taille

## Position des disques : 24 px après la largeur arrondie du titre le plus large, dans le repère du panneau.
static func steps_position(title: Label) -> Vector2:
	var longest: float = title.get_theme_font("font").get_string_size(STEPS_TITLE,HORIZONTAL_ALIGNMENT_LEFT,-1,title.get_theme_font_size("font_size")).x
	return Vector2(title.position.x+ceilf(longest)+STEPS_GAP,STEPS_TOP)

class CardFocus extends Node2D:
	var extent: Vector2
	func _init() -> void:
		visible = false
	func frame(card: Control) -> void:
		if position == card.position and extent == card.size and visible: return
		position = card.position
		extent = card.size
		visible = true
		queue_redraw()
	func corners() -> Array[PackedVector2Array]:
		var margin: float = FOCUS_MARGIN
		var length: float = FOCUS_LENGTH
		return [
			PackedVector2Array([Vector2(margin,margin+length),Vector2(margin,margin),Vector2(margin+length,margin)]),
			PackedVector2Array([Vector2(extent.x-margin-length,margin),Vector2(extent.x-margin,margin),Vector2(extent.x-margin,margin+length)]),
		]
	func _draw() -> void:
		for shape in corners():
			draw_polyline(shape,FOCUS_SHADOW,FOCUS_SHADOW_WIDTH,true)
			draw_polyline(shape,FOCUS_COLOR,FOCUS_WIDTH,true)

class RerollMark extends Node2D:
	var left: int = -1
	func show_left(value: int) -> void:
		if value == left: return
		left = value
		queue_redraw()
	## Couleurs de la flèche et du compteur, fond et bord du cadre : claires tant que la relance reste disponible.
	func look() -> Dictionary:
		return {"text":Color("dcebc9") if left else Color("8ba095"),"bg":Color("234436") if left else Color("1a2c25"),"border":Color("648a70") if left else Color("435a4e")}
	func _draw() -> void:
		var colors: Dictionary = look()
		var color: Color = colors.text
		var at: Vector2 = REROLL_ARROW
		draw_arc(at,6,0.2,5.4,28,color,1.3,true)
		draw_colored_polygon(PackedVector2Array([at+Vector2(4,-8),at+Vector2(7,-3),at+Vector2(1,-3)]),color)
		var style := StyleBoxFlat.new()
		style.bg_color = colors.bg
		style.border_color = colors.border
		style.set_border_width_all(1)
		style.set_corner_radius_all(4)
		draw_style_box(style,REROLL_BOX)
		draw_string(ThemeDB.fallback_font,Vector2(REROLL_BOX.position.x,25),"%d/1" % left,HORIZONTAL_ALIGNMENT_CENTER,REROLL_BOX.size.x,13,color)

class ChoiceSteps extends Node2D:
	var second: bool = false
	func _init() -> void:
		visible = false
	func show_step(value: bool) -> void:
		if value == second: return
		second = value
		queue_redraw()
	## Bord, fond et marque de chaque disque : choix courant marqué (ambre pour le choix héroïque), premier choix terminé coché.
	func disc(index: int) -> Dictionary:
		var active: bool = int(second) == index
		var done: bool = second and index == 0
		return {
			"rim":Color("f0c77d") if active and index == 1 else Color("c2dba1") if active or done else Color("66766a"),
			"bed":Color("655333") if active and index == 1 else Color("2c4935") if active or done else Color("1b2b24"),
			"done":done,
		}
	func _draw() -> void:
		draw_line(Vector2(24,12),Vector2(42,12),Color("82947c"),1.0,true)
		for index in range(2):
			var look: Dictionary = disc(index)
			var at: Vector2 = STEPS_CENTERS[index]
			draw_circle(at,12,look.bed,true,-1,true)
			draw_arc(at,11.5,0,TAU,32,look.rim,1,true)
			if look.done:
				draw_polyline(PackedVector2Array([at+Vector2(-4,0),at+Vector2(-1,3),at+Vector2(5,-4)]),look.rim,1.8,true)
			else:
				draw_string(ThemeDB.fallback_font,at+Vector2(-12,5),str(index+1),HORIZONTAL_ALIGNMENT_CENTER,24,14,look.rim)

## Variation du maximum de PV après un choix : pastille verte pour un gain, cuivrée pour une perte, à la place du libellé de la ligne
## de la forteresse, et trait sous les chiffres du maximum. Le libellé reprend sa place à la fin du signal. Sert aussi au Pacte de sang
## en fin de vague (v0.307, `wave_cues.gd`), en 14 px comme dans sa maquette.
class MaxHealthBadge extends Node2D:
	var age: float = 0.0
	var amount: int = 0
	var max_digits := Vector2.ZERO
	var caption: Label
	var caption_alpha: float = 1.0
	var font_size: int = BADGE_FONT
	func _init() -> void:
		visible = false
		set_process(false)
	## Opacité de la pastille à l'âge donné : montée sur 0,1 s depuis 15 %, fondu sur les 0,28 dernières secondes.
	static func alpha(at: float) -> float:
		return clampf((BADGE_DURATION-at)/BADGE_FADE,0.0,1.0)*clampf(at/BADGE_RISE,BADGE_FLOOR,1.0)
	## Pose la pastille sur la ligne de `value` (« PV / max PV », alignée à droite) et masque `label` pendant le signal.
	func start(change: int, value: Label, label: Control, text_size: int = BADGE_FONT) -> void:
		var font: Font = value.get_theme_font("font")
		var size: int = value.get_theme_font_size("font_size")
		var parts: PackedStringArray = value.text.split(" / ")
		var max_text: String = parts[1].trim_suffix(" PV") if parts.size() == 2 else ""
		var right: float = value.position.x+value.size.x
		var digit_end: float = right-font.get_string_size(" PV",HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
		var digit_start: float = digit_end-font.get_string_size(max_text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
		if not visible:
			caption = label
			caption_alpha = label.modulate.a
		position = Vector2(label.position.x,value.position.y+value.size.y*0.5)
		max_digits = Vector2(digit_start,digit_end)-Vector2.ONE*position.x
		amount = change
		font_size = text_size
		age = 0.0
		visible = true
		caption.modulate.a = 0.0
		set_process(true)
		queue_redraw()
	func step(delta: float) -> void:
		if not visible: return
		age += maxf(0.0,delta)
		if age >= BADGE_DURATION: finish()
		else: queue_redraw()
	func finish() -> void:
		if not visible: return
		visible = false
		set_process(false)
		if is_instance_valid(caption): caption.modulate.a = caption_alpha
	func _process(delta: float) -> void:
		step(delta)
	func label() -> String:
		return "%s%d max" % ["−" if amount < 0 else "+",absi(amount)]
	## Couleurs pleines de la pastille et du trait : vertes pour un gain, cuivrées pour une perte.
	func tints() -> Dictionary:
		var loss: bool = amount < 0
		return {"bg":Color("3b2425" if loss else "273528"),"border":Color("b9766c" if loss else "7a9768"),"text":Color("ffd4c7" if loss else "dcebc9"),"line":Color("f29e8f" if loss else "badd9f")}
	func _draw() -> void:
		var fade: float = alpha(age)
		var colors: Dictionary = tints()
		var card := StyleBoxFlat.new()
		card.bg_color = Color(colors.bg,fade)
		card.border_color = Color(colors.border,fade)
		card.set_border_width_all(1)
		card.set_corner_radius_all(5)
		draw_style_box(card,Rect2(0,-BADGE_SIZE.y*0.5,BADGE_SIZE.x,BADGE_SIZE.y))
		draw_string(ThemeDB.fallback_font,Vector2(0,5),label(),HORIZONTAL_ALIGNMENT_CENTER,BADGE_SIZE.x,font_size,Color(colors.text,fade))
		draw_line(Vector2(max_digits.x,BADGE_UNDERLINE),Vector2(max_digits.y,BADGE_UNDERLINE),Color(colors.line,fade),2,true)
