extends RefCounted
## Repères de l'écran des talents (v0.301, première moitié du lot 5 « Boutique et talents ») : maquettes de Codex acceptées par le porteur pour
## le prototype, pictogrammes des talents (89b89949) le 3 décembre 2026, en-tête (ddb37627), prochain palier (cb24e403), prérequis (8f820d37)
## et confirmation de réinitialisation (1ed8b98f) le 4 décembre. Réglages recopiés des scripts de maquette de Codex ; icônes des lots 5A et 5B.
## Habillage de prototype : le porteur juge sur la version publiée. L'affichage ne modifie jamais le profil.

const TalentMarks = preload("res://scripts/talent_marks.gd") # pour les classes ci-dessous
const Marks = preload("res://scripts/menu_marks.gd")
const Talents = preload("res://scripts/meta_talents.gd")

## Dessin décrit en liste, lue ici et par les tests (arguments dans l'ordre des fonctions de dessin du moteur) : ["transform", position,
## rotation, échelle], ["text", police, ligne de base, texte, taille, encre], ["texture", image, position, teinte], ["polygon", points, encre],
## ["circle", centre, rayon, encre, plein, épaisseur, lissé], ["arc", centre, rayon, début, fin, segments, encre, épaisseur, lissé],
## ["rect", rectangle, encre, plein, épaisseur], ["line", de, à, encre, épaisseur, lissé], ["polyline", points, encre, épaisseur, lissée].
static func paint(canvas: CanvasItem, plan: Array) -> void:
	for step in plan:
		match step[0]:
			"transform": canvas.draw_set_transform(step[1],step[2],step[3])
			"text": canvas.draw_string(step[1],step[2],step[3],HORIZONTAL_ALIGNMENT_LEFT,-1,step[4],step[5])
			"texture": canvas.draw_texture(step[1],step[2],step[3])
			"polygon": canvas.draw_colored_polygon(step[1],step[2])
			"circle": canvas.draw_circle(step[1],step[2],step[3],step[4],step[5],step[6])
			"arc": canvas.draw_arc(step[1],step[2],step[3],step[4],step[5],step[6],step[7],step[8])
			"rect": canvas.draw_rect(step[1],step[2],step[3],step[4])
			"line": canvas.draw_line(step[1],step[2],step[3],step[4],step[5])
			"polyline": canvas.draw_polyline(step[1],step[2],step[3],step[4])

## Libellé posé comme `label_at` de l'écran des talents (taille avant la police, retour à la ligne), puis aligné, teinté et transparent à la souris.
static func caption(parent: Control, value: String, area: Rect2, font_size: int, ink: String, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var label := Label.new();label.text = value;label.position = area.position;label.size = area.size
	label.add_theme_font_size_override("font_size",font_size);label.add_theme_color_override("font_color",Color("e0dbbf"))
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART;parent.add_child(label)
	label.horizontal_alignment = align;label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_color_override("font_color",Color(ink));label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label

## Pavé arrondi transparent à la souris, bordé d'un pixel si un contour est donné.
static func tile(parent: Control, area: Rect2, fill: String, edge: String = "", radius: int = 5) -> Panel:
	var panel := Panel.new();panel.position = area.position;panel.size = area.size;panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel",Marks.flat(Color(fill),Color(edge) if not edge.is_empty() else Color.BLACK,radius,1 if not edge.is_empty() else 0))
	parent.add_child(panel)
	return panel

## Nombre lisible, milliers séparés par une espace (« 1 000 000 000 »).
static func readable_number(value: int) -> String:
	var digits := str(value)
	var split := digits.length()-3
	while split > 0:
		digits = digits.insert(split," ")
		split -= 3
	return digits

# --- Pictogrammes des talents (89b89949) -----------------------------------------------------------------------------------------------------
## Catégorie de `MetaScreen._glyph_for` → motif du lot 5A, dessiné à sa taille native de 24 px dans les nœuds de 42 px.
const EFFECT_ICONS: Dictionary = {0:preload("res://assets/ui/icons/forteresse_24.png"),1:preload("res://assets/ui/icons/degats_24.png"),
	3:preload("res://assets/ui/icons/rebond_24.png"),4:preload("res://assets/ui/icons/malediction_24.png"),
	5:preload("res://assets/ui/icons/explosion_24.png"),6:preload("res://assets/ui/icons/portee_24.png")}
const ICON_AT := Vector2(9,4)
const BUTTON_SCALE := Vector2(42.0/52.0,42.0/52.0) # le nœud est dessiné sur une grille de 52 px ramenée à 42
const ICON_LIT := 1.0 # talent investi ou disponible
const ICON_DIM := 0.64
const ICON_BLOCKED := 0.44 # sauvegarde à vérifier

static func icon_strength(lit: bool, state: String) -> float:
	return ICON_LIT if lit else ICON_DIM if state != "blocked" else ICON_BLOCKED

# --- En-tête (ddb37627) ----------------------------------------------------------------------------------------------------------------------
const EMBLEM_AREA := Rect2(32,18,38,38)
const HEADING_X := 78.0
const STATUS := Rect2(32,62,384,39)
const STATUS_FILL := "152d24"
const STATUS_EDGE := "3c5847"
const STATUS_ICON := Rect2(8,7,24,24)
const FREE_AREA := Rect2(40,0,145,39)
const FREE_FONT := 18
const FREE_INKS: Array[String] = ["c3cbc0","f0d48a"] # aucun point, points à placer
const SEPARATOR := Rect2(190,8,1,23)
const SEPARATOR_INK := "40564b"
const UNLOCKED_AREA := Rect2(204,0,171,39)
const UNLOCKED_FONT := 15
const UNLOCKED_INK := "d0d5bd"
const PROGRESS := Rect2(924,52,324,52)
const PROGRESS_FILL := "132820"
const PROGRESS_EDGE := "374d41"
const PROGRESS_ICON := Rect2(8,4,24,24)
const NEXT_AREA := Rect2(38,1,139,27)
const NEXT_FONT := 15
const NEXT_INK := "e3dfc5"
const REMAINING_AREA := Rect2(177,1,137,27)
const REMAINING_FONT := 13
const XP_TONES: Array[String] = ["9ad4f5","edac83"]
const RAIL := Rect2(9,43,306,4)
const RAIL_INK := "0b1713"
const TOTAL_AREA := Rect2(38,25,275,17)
const TOTAL_FONT := 12
const TOTAL_INK := "b6c8bc"

## Emblème, compteur de points et panneau du prochain point. Les libellés d'origine (`balance`, `xp_label`, `xp_bar`) gardent leur texte,
## transparents, et reviennent seuls si la progression est indisponible.
class Header extends Control:
	var emblem: TextureRect
	var status: Panel
	var free_label: Label
	var unlocked_label: Label
	var progress: Panel
	var next_label: Label
	var remaining_label: Label
	var rail: Panel
	var fill: Panel
	var total_label: Label

	func _init() -> void:
		size = Vector2(1280,108);mouse_filter = Control.MOUSE_FILTER_IGNORE
		emblem = Marks.icon(self,Marks.EMBLEMS[0],TalentMarks.EMBLEM_AREA)
		status = TalentMarks.tile(self,TalentMarks.STATUS,TalentMarks.STATUS_FILL,TalentMarks.STATUS_EDGE);status.mouse_filter = Control.MOUSE_FILTER_STOP
		Marks.icon(status,Marks.TALENT_ICON,TalentMarks.STATUS_ICON)
		free_label = TalentMarks.caption(status,"",TalentMarks.FREE_AREA,TalentMarks.FREE_FONT,TalentMarks.FREE_INKS[0])
		TalentMarks.tile(status,TalentMarks.SEPARATOR,TalentMarks.SEPARATOR_INK)
		unlocked_label = TalentMarks.caption(status,"",TalentMarks.UNLOCKED_AREA,TalentMarks.UNLOCKED_FONT,TalentMarks.UNLOCKED_INK)
		progress = TalentMarks.tile(self,TalentMarks.PROGRESS,TalentMarks.PROGRESS_FILL,TalentMarks.PROGRESS_EDGE);progress.mouse_filter = Control.MOUSE_FILTER_STOP
		Marks.icon(progress,Marks.XP_ICON,TalentMarks.PROGRESS_ICON)
		next_label = TalentMarks.caption(progress,"",TalentMarks.NEXT_AREA,TalentMarks.NEXT_FONT,TalentMarks.NEXT_INK)
		remaining_label = TalentMarks.caption(progress,"",TalentMarks.REMAINING_AREA,TalentMarks.REMAINING_FONT,TalentMarks.XP_TONES[0],HORIZONTAL_ALIGNMENT_RIGHT)
		rail = TalentMarks.tile(progress,TalentMarks.RAIL,TalentMarks.RAIL_INK)
		fill = TalentMarks.tile(progress,TalentMarks.RAIL,TalentMarks.XP_TONES[0])
		total_label = TalentMarks.caption(progress,"",TalentMarks.TOTAL_AREA,TalentMarks.TOTAL_FONT,TalentMarks.TOTAL_INK)

	## `remaining` négatif au plafond de talents : le reste et la jauge disparaissent. `portion` : part de l'intervalle entre deux points.
	func show_bank(camp: int, blocked: bool, free: int, points: int, xp: int, remaining: int, portion: float, points_tip: String, xp_tip: String) -> void:
		emblem.texture = Marks.EMBLEMS[camp]
		status.visible = not blocked;progress.visible = not blocked
		if blocked: return
		status.tooltip_text = points_tip;progress.tooltip_text = xp_tip
		free_label.text = "%d à placer" % free
		free_label.add_theme_color_override("font_color",Color(TalentMarks.FREE_INKS[1 if free > 0 else 0]))
		unlocked_label.text = "%d / %d débloqués" % [points,TalentMarks.Talents.MAX_POINTS]
		var capped: bool = remaining < 0
		var tone := Color(TalentMarks.XP_TONES[camp])
		next_label.text = "Plafond atteint" if capped else "Prochain point"
		remaining_label.visible = not capped;rail.visible = not capped
		fill.visible = not capped and portion > 0.0
		if not capped:
			remaining_label.text = "Encore %d XP" % remaining;remaining_label.add_theme_color_override("font_color",tone)
			fill.size = Vector2(TalentMarks.RAIL.size.x*portion,TalentMarks.RAIL.size.y)
			var fill_style: StyleBoxFlat = fill.get_theme_stylebox("panel");fill_style.bg_color = tone
		total_label.text = "XP cumulée · "+TalentMarks.readable_number(xp)

# --- Prochain palier (cb24e403) --------------------------------------------------------------------------------------------------------------
const CHIP_SIZE := Vector2(28,22)
const CHIP_X := 1.0
const CHIP_RISE := 2.0 # au-dessus du chiffre du seuil, qui devient transparent
const CHIP_FILL := "152720"
const CHIP_EDGE := "42564d"
const CHIP_RADIUS := 3
const CHIP_CAPTION := Vector2(28,16)
const CHIP_FONT := 10
const CHIP_BASELINE := 12.0
const CHIP_INK := "c3cec4"
const CHIP_RAIL := Rect2(3,17,22,2)
const CHIP_RAIL_INK := "101915"
const CHIP_FILL_INK := "9bbaaa"

## Ratio « investis/seuil » centré, à la police de repli du moteur comme la maquette.
class TierCaption extends Control:
	var value: String = ""
	func plan() -> Array:
		var font: Font = ThemeDB.fallback_font
		var width: float = font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,TalentMarks.CHIP_FONT).x
		return [["text",font,Vector2((size.x-width)*0.5,TalentMarks.CHIP_BASELINE),value,TalentMarks.CHIP_FONT,Color(TalentMarks.CHIP_INK)]]
	func _draw() -> void:
		TalentMarks.paint(self,plan())

## Jauge du premier palier fermé d'un arbre, posée sur son chiffre.
class TierChip extends Panel:
	var caption: TierCaption
	var rail: ColorRect
	var fill: ColorRect
	func _init() -> void:
		size = TalentMarks.CHIP_SIZE;mouse_filter = Control.MOUSE_FILTER_IGNORE
		var style := StyleBoxFlat.new();style.bg_color = Color(TalentMarks.CHIP_FILL);style.border_color = Color(TalentMarks.CHIP_EDGE)
		style.set_border_width_all(1);style.set_corner_radius_all(TalentMarks.CHIP_RADIUS);add_theme_stylebox_override("panel",style)
		caption = TierCaption.new();caption.size = TalentMarks.CHIP_CAPTION;caption.mouse_filter = Control.MOUSE_FILTER_IGNORE;add_child(caption)
		rail = _bar("Rail",TalentMarks.CHIP_RAIL_INK);fill = _bar("Fill",TalentMarks.CHIP_FILL_INK)
	func _bar(title: String, ink: String) -> ColorRect:
		var bar := ColorRect.new();bar.name = title;bar.color = Color(ink);bar.position = TalentMarks.CHIP_RAIL.position;bar.size = TalentMarks.CHIP_RAIL.size
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE;add_child(bar);return bar
	func show_tier(label_y: float, spent: int, threshold: int) -> void:
		position = Vector2(TalentMarks.CHIP_X,label_y-TalentMarks.CHIP_RISE)
		caption.value = "%d/%d" % [spent,threshold];caption.queue_redraw()
		fill.visible = spent > 0
		fill.size = Vector2(TalentMarks.CHIP_RAIL.size.x*spent/threshold,TalentMarks.CHIP_RAIL.size.y)
		show()

# --- Prérequis (8f820d37) --------------------------------------------------------------------------------------------------------------------
const PREREQ_SHADOW := "162b26"
const PREREQ_SHADOW_WIDTH := 5.0
const PREREQ_TINT := "acd7c9"
const PREREQ_WIDTH := 2.0
const PREREQ_GROW := 4.0 # crochets à 4 px à l'extérieur du talent requis
const BRACKET_ARM := 6.0
const BRACKET_INSET := 5.0
const BRACKET_WIDTH := 1.5

## Flèche éclaircie vers le talent consulté et crochets autour du talent requis, seulement quand le parent reste à terminer.
class Prerequisite extends Control:
	var route := PackedVector2Array()
	var parent_area := Rect2()
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	func point_to(path: PackedVector2Array, area: Rect2) -> void:
		route = path;parent_area = area;queue_redraw()
	func clear() -> void:
		if route.is_empty(): return
		route = PackedVector2Array();queue_redraw()
	func plan() -> Array:
		if route.size() < 2: return []
		var tint := Color(TalentMarks.PREREQ_TINT)
		var last: Vector2 = route[-1]
		var m: Rect2 = parent_area.grow(TalentMarks.PREREQ_GROW)
		var arm: float = TalentMarks.BRACKET_ARM;var inset: float = TalentMarks.BRACKET_INSET
		return [["polyline",route,Color(TalentMarks.PREREQ_SHADOW),TalentMarks.PREREQ_SHADOW_WIDTH,true],
			["polyline",route,tint,TalentMarks.PREREQ_WIDTH,true],
			["polygon",PackedVector2Array([last+Vector2(0,1),last+Vector2(-4,-4),last+Vector2(4,-4)]),tint],
			["polyline",PackedVector2Array([m.position+Vector2(arm,inset),m.position+Vector2(0,inset),Vector2(m.position.x,m.end.y-inset),Vector2(m.position.x+arm,m.end.y-inset)]),tint,TalentMarks.BRACKET_WIDTH,true],
			["polyline",PackedVector2Array([Vector2(m.end.x-arm,m.position.y+inset),Vector2(m.end.x,m.position.y+inset),m.end-Vector2(0,inset),m.end-Vector2(arm,inset)]),tint,TalentMarks.BRACKET_WIDTH,true]]
	func _draw() -> void:
		TalentMarks.paint(self,plan())

# --- Confirmation de réinitialisation (1ed8b98f) ---------------------------------------------------------------------------------------------
const SHIELD := "030906a6" # voile sur l'écran tant que la fenêtre est ouverte
const RESET_OK := "Réinitialiser les talents"
const RESET_EMBLEM := Rect2(0,0,38,38)
const RESET_NAMES: Array[String] = ["Alliance des Royaumes","Horde des Cendres"]
const RESET_NAME := Rect2(46,2,420,32)
const RESET_NAME_FONT := 19
const RESET_NAME_INKS: Array[String] = ["b8dbf4","ffc69d"]
const FREE_TAG := "Gratuit"
const FREE_TAG_AREA := Rect2(472,2,138,32)
const FREE_TAG_FONT := 15
const FREE_TAG_INK := "e1cf9d"
const POINTS_ICON := Rect2(0,45,24,24)
const POINTS_CAPTION := "Points à placer"
const POINTS_AREA := Rect2(28,44,582,25)
const POINTS_FONT := 16
const POINTS_INK := "dedac2"
const AMOUNT_SIZE := Vector2(214,74)
const AMOUNT_RADIUS := 7
const BEFORE_AT := Vector2(0,75)
const BEFORE_EDGE := "40564b"
const BEFORE_FILL := "172b25"
const AFTER_AT := Vector2(396,75)
const AFTER_EDGES: Array[String] = ["7ba9c0","bf8d6a"]
const AFTER_FILLS: Array[String] = ["233e4b","49352b"]
const AMOUNT_CAPTION := Rect2(0,7,214,21)
const AMOUNT_CAPTION_FONT := 14
const AMOUNT_CAPTION_INK := "c4ceba"
const AMOUNT_VALUE := Rect2(0,28,214,39)
const AMOUNT_VALUE_FONT := 30
const AMOUNT_VALUE_INK := "f2ead0"
const ARROW_AREA := Rect2(223,80,164,34)
const ARROW_FONT := 28
const ARROW_INK := "d7c69a"
const RETURNED_AREA := Rect2(223,114,164,24)
const RETURNED_FONT := 15
const LOSS_TEXT := "Les talents appris sont retirés. Vous gardez vos PO et votre XP."
const LOSS_AREA := Rect2(0,160,610,25)
const LOSS_FONT := 15
const LOSS_INK := "d7dfd1"
const OTHER_TEXT := "L’autre faction garde ses talents."
const OTHER_AREA := Rect2(0,185,610,22)
const OTHER_FONT := 14
const OTHER_INK := "b4c6b7"

## Libellé de la fenêtre posé comme dans la maquette : taille avant la police, sans retour à la ligne.
static func dialog_text(parent: Control, value: String, area: Rect2, font_size: int, ink: String, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var label := Label.new();label.text = value;label.position = area.position;label.size = area.size
	label.add_theme_font_size_override("font_size",font_size);label.add_theme_color_override("font_color",Color(ink))
	label.horizontal_alignment = align;label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER;label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)
	return label

## Contenu de la fenêtre : faction, points à placer avant et après, points rendus. La fenêtre le place dans sa zone intérieure de 610 px.
class ResetSheet extends Control:
	var emblem: TextureRect
	var faction_name: Label
	var after_box: Panel
	var before_value: Label
	var after_value: Label
	var returned: Label
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		emblem = Marks.icon(self,Marks.EMBLEMS[0],TalentMarks.RESET_EMBLEM)
		faction_name = TalentMarks.dialog_text(self,TalentMarks.RESET_NAMES[0],TalentMarks.RESET_NAME,TalentMarks.RESET_NAME_FONT,TalentMarks.RESET_NAME_INKS[0])
		TalentMarks.dialog_text(self,TalentMarks.FREE_TAG,TalentMarks.FREE_TAG_AREA,TalentMarks.FREE_TAG_FONT,TalentMarks.FREE_TAG_INK,HORIZONTAL_ALIGNMENT_RIGHT)
		Marks.icon(self,Marks.TALENT_ICON,TalentMarks.POINTS_ICON)
		TalentMarks.dialog_text(self,TalentMarks.POINTS_CAPTION,TalentMarks.POINTS_AREA,TalentMarks.POINTS_FONT,TalentMarks.POINTS_INK)
		before_value = _amount("Avant",TalentMarks.BEFORE_AT,TalentMarks.BEFORE_EDGE,TalentMarks.BEFORE_FILL)
		after_value = _amount("Après",TalentMarks.AFTER_AT,TalentMarks.AFTER_EDGES[0],TalentMarks.AFTER_FILLS[0])
		after_box = after_value.get_parent()
		TalentMarks.dialog_text(self,"→",TalentMarks.ARROW_AREA,TalentMarks.ARROW_FONT,TalentMarks.ARROW_INK,HORIZONTAL_ALIGNMENT_CENTER)
		returned = TalentMarks.dialog_text(self,"",TalentMarks.RETURNED_AREA,TalentMarks.RETURNED_FONT,TalentMarks.ARROW_INK,HORIZONTAL_ALIGNMENT_CENTER)
		TalentMarks.dialog_text(self,TalentMarks.LOSS_TEXT,TalentMarks.LOSS_AREA,TalentMarks.LOSS_FONT,TalentMarks.LOSS_INK)
		TalentMarks.dialog_text(self,TalentMarks.OTHER_TEXT,TalentMarks.OTHER_AREA,TalentMarks.OTHER_FONT,TalentMarks.OTHER_INK)
	func _amount(title: String, at: Vector2, edge: String, fill: String) -> Label:
		var panel := Panel.new();panel.position = at;panel.size = TalentMarks.AMOUNT_SIZE;panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		panel.add_theme_stylebox_override("panel",Marks.flat(Color(fill),Color(edge),TalentMarks.AMOUNT_RADIUS));add_child(panel)
		TalentMarks.dialog_text(panel,title,TalentMarks.AMOUNT_CAPTION,TalentMarks.AMOUNT_CAPTION_FONT,TalentMarks.AMOUNT_CAPTION_INK,HORIZONTAL_ALIGNMENT_CENTER)
		return TalentMarks.dialog_text(panel,"",TalentMarks.AMOUNT_VALUE,TalentMarks.AMOUNT_VALUE_FONT,TalentMarks.AMOUNT_VALUE_INK,HORIZONTAL_ALIGNMENT_CENTER)
	## Devis de `MetaScreen._respec_preview` : faction, points à placer avant et après, rangs rendus.
	func show_quote(quote: Dictionary) -> void:
		var camp: int = int(quote.faction)
		emblem.texture = Marks.EMBLEMS[camp]
		faction_name.text = TalentMarks.RESET_NAMES[camp];faction_name.add_theme_color_override("font_color",Color(TalentMarks.RESET_NAME_INKS[camp]))
		after_box.add_theme_stylebox_override("panel",Marks.flat(Color(TalentMarks.AFTER_FILLS[camp]),Color(TalentMarks.AFTER_EDGES[camp]),TalentMarks.AMOUNT_RADIUS))
		before_value.text = str(quote.free_before);after_value.text = str(quote.free_after)
		returned.text = "+%d %s" % [quote.active,"point rendu" if int(quote.active) == 1 else "points rendus"]
