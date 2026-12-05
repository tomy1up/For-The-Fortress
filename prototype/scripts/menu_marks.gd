extends RefCounted
## Repères des menus de campagne (v0.300, seconde moitié du lot 4 « Menus et campagne ») : maquettes de Codex acceptées par le porteur pour le
## prototype, choix de faction (56d60989) et progression (5f668ea7) le 4 décembre 2026, récompenses (76eca11d) le 4 décembre, chapitres et biomes
## (ddeaebbc) le 3 décembre, option de boutique (4d993c42) le 2 décembre ; icônes du lot 5B (027a146d, validé le 2 décembre). Réglages recopiés
## des scripts de maquette de Codex. Habillage de prototype : le porteur juge sur la version publiée.

const Recalls = preload("res://scripts/heroic_recalls.gd")
const Marks = preload("res://scripts/menu_marks.gd") # pour les classes ci-dessous

const PO_ICON := preload("res://assets/ui/icons/po_24.png")
const XP_ICON := preload("res://assets/ui/icons/xp_24.png")
const TALENT_ICON := preload("res://assets/ui/icons/talent_24.png")
const FORTRESS_ICON := preload("res://assets/ui/icons/forteresse_24.png")
const DONE_ICON := preload("res://assets/ui/icons/choisie_24.png")
const MEDAL_ICON := preload("res://assets/ui/icons/heroique_16.png")
const LOCK_ICON := preload("res://assets/ui/campaign/cadenas_12.png")
const HOURGLASS_ICON := preload("res://assets/ui/campaign/sablier_12.png")
const LAUREL_16 := preload("res://assets/ui/campaign/laurier_heroique_16.png")
const EMBLEMS: Array[Texture2D] = [preload("res://assets/ui/icons/alliance_48.png"),preload("res://assets/ui/icons/horde_48.png")]
## Un pictogramme par paire de chapitres, dans l'ordre de la campagne.
const BIOME_ICONS: Array[Texture2D] = [preload("res://assets/ui/icons/biome_gue_24.png"),preload("res://assets/ui/icons/biome_ardoises_24.png"),
	preload("res://assets/ui/icons/biome_marais_24.png"),preload("res://assets/ui/icons/biome_volcan_24.png"),preload("res://assets/ui/icons/biome_citadelle_24.png"),
	preload("res://assets/ui/icons/biome_desert_24.png"),preload("res://assets/ui/icons/biome_mines_24.png"),preload("res://assets/ui/icons/biome_iles_24.png"),
	preload("res://assets/ui/icons/biome_cotes_24.png"),preload("res://assets/ui/icons/biome_necropole_24.png")]

static func flat(fill: Color, edge: Color, radius: int, width: int = 1) -> StyleBoxFlat:
	var style := StyleBoxFlat.new();style.bg_color = fill;style.border_color = edge;style.set_border_width_all(width);style.set_corner_radius_all(radius)
	return style

## Libellé dont la taille est posée après la police (sinon il garde la hauteur prise avec la police par défaut).
static func text(parent: Control, value: String, area: Rect2, font_size: int, ink: Color) -> Label:
	var label := Label.new();label.text = value;label.position = area.position;label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size",font_size);label.add_theme_color_override("font_color",ink);label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	parent.add_child(label);label.size = area.size
	return label

## Dessin d'un repère décrit en liste, lue ici et par les tests : ["style", boîte, rectangle], ["texture", image, position, teinte],
## ["text", police, ligne de base, texte, taille, encre], ["line", de, à, encre, épaisseur, lissé], ["rect", rectangle, encre, plein, épaisseur],
## ["circle", centre, rayon, encre, plein, épaisseur] (lissé) et ["polyline", points, encre, épaisseur] (lissée).
static func paint(canvas: CanvasItem, plan: Array) -> void:
	for step in plan:
		match step[0]:
			"style": canvas.draw_style_box(step[1],step[2])
			"texture": canvas.draw_texture(step[1],step[2],step[3])
			"text": canvas.draw_string(step[1],step[2],step[3],HORIZONTAL_ALIGNMENT_LEFT,-1,step[4],step[5])
			"line": canvas.draw_line(step[1],step[2],step[3],step[4],step[5])
			"rect": canvas.draw_rect(step[1],step[2],step[3],step[4])
			"circle": canvas.draw_circle(step[1],step[2],step[3],step[4],step[5],true)
			"polyline": canvas.draw_polyline(step[1],step[2],step[3],true)

static func icon(parent: Control, picture: Texture2D, area: Rect2) -> TextureRect:
	var image := TextureRect.new();image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE;image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.texture = picture;image.position = area.position;image.size = area.size;image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(image)
	return image

# --- Choix de faction (56d60989) -------------------------------------------------------------------------------------------------------------
## Par faction : fond et contour de colonne, bouton au repos, survolé et pressé, contour du bouton, contour de focus, texte.
const FACTION_COLORS: Array = [
	["142c34","355564","20445b","2a536d","18374a","6087a0","a5d9fa","e4f3fc"],
	["302722","65483a","4b3027","5f3b2b","3b271f","93674e","ffcfa2","fff0df"]]
const CARD_OFFSET := Vector2(10,9) # fond décalé à gauche et au-dessus du bouton de faction
const CARD_SIZE := Vector2(370,359)
const CARD_RADIUS := 9
const BUTTON_RADIUS := 6
const BUTTON_MARGIN := 14.0
const EMBLEM_WIDTH := 38
const EMBLEM_GAP := 10
const FACTION_FONT := 19
const FOCUS_WIDTH := 2

## Habille une colonne du choix de faction ; les boutons, leurs actions et leurs places ne changent pas. Renvoie le fond, placé sous tout le reste.
static func dress_faction(panel: Control, button: Button, talents: Button, camp: int) -> Panel:
	var tint: Array = FACTION_COLORS[camp]
	var card := Panel.new();card.name = "FactionCard%d" % camp;card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.position = button.position-CARD_OFFSET;card.size = CARD_SIZE
	card.add_theme_stylebox_override("panel",flat(Color(tint[0]),Color(tint[1]),CARD_RADIUS))
	panel.add_child(card);panel.move_child(card,0)
	button.icon = EMBLEMS[camp];button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.add_theme_constant_override("icon_max_width",EMBLEM_WIDTH);button.add_theme_constant_override("h_separation",EMBLEM_GAP)
	button.add_theme_font_size_override("font_size",FACTION_FONT)
	for index in range(3):
		var style := flat(Color(tint[2+index]),Color(tint[5]),BUTTON_RADIUS);style.content_margin_left = BUTTON_MARGIN;style.content_margin_right = BUTTON_MARGIN
		button.add_theme_stylebox_override(["normal","hover","pressed"][index],style)
	for key in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]: button.add_theme_color_override(key,Color(tint[7]))
	var focus := flat(Color("00000000"),Color(tint[6]),BUTTON_RADIUS,FOCUS_WIDTH)
	button.add_theme_stylebox_override("focus",focus)
	talents.add_theme_stylebox_override("normal",flat(Color(tint[0]),Color(tint[5]),BUTTON_RADIUS))
	talents.add_theme_stylebox_override("hover",flat(Color(tint[2]),Color(tint[6]),BUTTON_RADIUS))
	talents.add_theme_stylebox_override("pressed",flat(Color(tint[4]),Color(tint[5]),BUTTON_RADIUS))
	talents.add_theme_stylebox_override("focus",focus)
	return card

# --- Progression au choix de faction (5f668ea7) ----------------------------------------------------------------------------------------------
const PROGRESS_SIZE := Vector2(350,131)
const ROW_HEIGHT := 24.0
const ROW_TEXT := 31.0 # du bord gauche de l'image au début du libellé
const ROW_FONT := 15
const PO_ROW := Rect2(0,0,172,24)
const HP_ROW := Rect2(180,0,170,24)
const TALENT_ROW := Rect2(0,36,350,24)
const XP_ROW := Rect2(0,76,190,24)
const XP_CAP_WIDTH := 350.0
const NEXT_LABEL := Rect2(198,76,152,24)
const NEXT_FONT := 14
const XP_BAR := Rect2(0,106,350,6)
const PO_INK := Color("e9ce91")
const ROW_INK := Color("dde3ce")
const NEXT_INK := Color("c0cabd")
const XP_INKS: Array[Color] = [Color("9ad4f5"),Color("edac83")]
const BAR_BACK := Color("0d1d1e")
const BAR_RADIUS := 3

## Synthèse d'une faction sous ses portraits : PO, PV de départ, talents, XP et barre vers le prochain point.
class HomeProgress extends Control:
	var rows: Dictionary = {} # nom → [ligne, image, libellé]
	var next_label: Label
	var bar: ProgressBar

	func _init(at: Vector2, camp: int) -> void:
		name = "HomeProgress%d" % camp;position = at;size = PROGRESS_SIZE;mouse_filter = Control.MOUSE_FILTER_IGNORE
		for item in [["Po",PO_ROW,PO_ICON,PO_INK],["Hp",HP_ROW,FORTRESS_ICON,ROW_INK],["Talents",TALENT_ROW,TALENT_ICON,ROW_INK],["Xp",XP_ROW,XP_ICON,XP_INKS[camp]]]:
			var row := Control.new();row.name = item[0];row.position = item[1].position;row.size = item[1].size;row.mouse_filter = Control.MOUSE_FILTER_IGNORE;add_child(row)
			var image: TextureRect = Marks.icon(row,item[2],Rect2(0,0,ROW_HEIGHT,ROW_HEIGHT));image.name = "Icon"
			var label: Label = Marks.text(row,"",Rect2(ROW_TEXT,0,item[1].size.x-ROW_TEXT,ROW_HEIGHT),ROW_FONT,item[3]);label.name = "Label"
			rows[item[0]] = [row,image,label]
		rows.Po[0].mouse_filter = Control.MOUSE_FILTER_STOP # l'infobulle des PO reste au survol
		next_label = Marks.text(self,"Prochain point",NEXT_LABEL,NEXT_FONT,NEXT_INK);next_label.name = "Next";next_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		bar = ProgressBar.new();bar.name = "Bar";bar.position = XP_BAR.position;bar.show_percentage = false;bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bar.add_theme_stylebox_override("background",Marks.flat(BAR_BACK,BAR_BACK,BAR_RADIUS))
		bar.add_theme_stylebox_override("fill",Marks.flat(XP_INKS[camp],XP_INKS[camp],BAR_RADIUS))
		add_child(bar);bar.size = XP_BAR.size

	## Hors de l'arbre, la barre prend la hauteur minimale du thème par défaut : sa taille est reposée à l'entrée dans l'arbre.
	func _ready() -> void:
		bar.size = XP_BAR.size

	func label(row: String) -> Label:
		return rows[row][2]

	## `next_xp` négatif au plafond de talents : la barre disparaît.
	func show_bank(resource: int, hp: int, talents: String, xp: int, next_xp: int, po_hint: String) -> void:
		label("Po").text = "%d PO" % resource;rows.Po[0].tooltip_text = po_hint
		label("Hp").text = "%d PV au départ" % hp
		label("Talents").text = talents
		var capped: bool = next_xp < 0
		var width: float = XP_CAP_WIDTH if capped else XP_ROW.size.x
		rows.Xp[0].size.x = width;label("Xp").size.x = width-ROW_TEXT
		label("Xp").text = "Plafond de talents atteint" if capped else "%d / %d XP" % [xp,next_xp]
		next_label.visible = not capped;bar.visible = not capped
		if not capped: bar.max_value = next_xp;bar.value = xp

# --- Solde et récompenses de l'écran de campagne (76eca11d) ----------------------------------------------------------------------------------
const TAG_HEIGHT := 28.0
const TAG_ICON := Vector2(6,2)
const TAG_TEXT := 36.0
const TAG_TEXT_END := 3.0 # le libellé s'arrête 3 px avant le bord droit
const TAG_FONT := 16
const BALANCE_STEP := 174.0
const BALANCE_WIDTHS: Array[float] = [166.0,174.0]
const BALANCE_INKS: Array[Color] = [Color("e8ce93"),Color("a5d4eb")]
const REWARD_CAPTION := Rect2(0,-2,358,20)
const REWARD_CAPTION_FONT := 13
const REWARD_CAPTION_INKS: Array[Color] = [Color("d7d0ac"),Color("abb9ad")] # ouverte, verrouillée
const REWARD_ROW := 21.0
const REWARD_WIDTH := 174.0
const REWARD_STEP := 184.0 # 174 px et 10 px d'écart
const REWARD_DONE := Vector2(0,8)
const REWARD_DONE_WIDTH := 358.0
const REWARD_DONE_INK := Color("b8d5b5")
const REWARD_INKS: Array = [[Color("efcf8b"),Color("a4d6ef")],[Color("c8c0a3"),Color("afbec3")]] # PO et XP, ouverte puis verrouillée
const PLATE_FILLS: Array[Color] = [Color("20372b"),Color("172b23")]
const PLATE_EDGES: Array[Color] = [Color("4d6650"),Color("415044")]
const PLATE_RADIUS := 4
const MUTED_ICON := Color(0.73,0.73,0.73)

## Pictogramme et montant, sur une case arrondie (récompenses) ou sans case (solde).
class Tag extends Control:
	var plate: Panel
	var image: TextureRect
	var label: Label

	func _init(at: Vector2, width: float, picture: Texture2D, with_plate: bool) -> void:
		position = at;size = Vector2(width,TAG_HEIGHT);mouse_filter = Control.MOUSE_FILTER_IGNORE
		if with_plate:
			plate = Panel.new();plate.name = "Plate";plate.size = size;plate.mouse_filter = Control.MOUSE_FILTER_IGNORE;add_child(plate)
		image = TextureRect.new();image.name = "Icon";image.texture = picture;image.position = TAG_ICON;image.size = Vector2(24,24);image.mouse_filter = Control.MOUSE_FILTER_IGNORE;add_child(image)
		label = Marks.text(self,"",Rect2(TAG_TEXT,0,width-TAG_TEXT-TAG_TEXT_END,TAG_HEIGHT),TAG_FONT,Color.WHITE);label.name = "Label"

	func show_tag(value: String, ink: Color, muted: bool = false) -> void:
		label.text = value;label.add_theme_color_override("font_color",ink)
		image.modulate = MUTED_ICON if muted else Color.WHITE
		if plate != null: plate.add_theme_stylebox_override("panel",Marks.flat(PLATE_FILLS[int(muted)],PLATE_EDGES[int(muted)],PLATE_RADIUS))

# --- Chapitres et biomes (ddeaebbc) ----------------------------------------------------------------------------------------------------------
const CHAPTER_BIOME := Vector2(10,5)
const CHAPTER_TITLE := Vector2(42,16) # ligne de base
const CHAPTER_FONT := 13
const CHAPTER_INK := Color("e1e6d5")
const CHAPTER_FADED := 0.62 # pictogramme d'une difficulté verrouillée, à venir ou indisponible
const CELLS := Vector2(43,23)
const CELL := Vector2(7,5)
const CELL_STEP := 9.0
const CELL_WON := Color("90ba9d")
const CELL_OPEN := Color("668575")
const CHAPTER_STATE_ICON := Vector2(42,19)
const UNKNOWN_DASH: Array[Vector2] = [Vector2(43,25),Vector2(54,25)]
const UNKNOWN_INK := Color("c2b18c")
const CHAPTER_MESSAGES: Dictionary = {"unknown":"Progression indisponible","locked":"Difficulté verrouillée","future":"À venir"}

static func biome_icon(chapter: int) -> Texture2D:
	return BIOME_ICONS[clampi((chapter-1)/2,0,BIOME_ICONS.size()-1)]

static func biome_name(chapter: int) -> String:
	return Recalls.BIOME_NAMES[clampi((chapter-1)/2+1,1,Recalls.BIOME_NAMES.size()-1)]

## Infobulle d'une ligne de chapitre : son libellé complet et son biome, ou l'état qui remplace sa progression.
static func chapter_tooltip(chapter: int, caption: String, state: String) -> String:
	if state == "ready": return "%s · %s" % [caption,biome_name(chapter)]
	return "Chapitre %d · %s\n%s" % [chapter,biome_name(chapter),CHAPTER_MESSAGES.get(state,"")]

## Dessus d'un bouton de chapitre : biome, numéro et une case par mission, ou cadenas, sablier ou tiret. Le texte du bouton reste pour la
## navigation assistée, en transparent.
class ChapterMark extends Control:
	var number: int = 0
	var state: String = ""
	var wins: Array = []

	func _init() -> void:
		name = "ChapterMark";mouse_filter = Control.MOUSE_FILTER_IGNORE;focus_mode = Control.FOCUS_NONE

	## Appelé à chaque rafraîchissement : rien à redessiner sans changement.
	func show_chapter(chapter: int, condition: String, results: Array) -> void:
		if number == chapter and state == condition and wins == results: return
		number = chapter;state = condition;wins = results.duplicate();queue_redraw()

	## Dessin du repère (voir `paint`).
	func plan() -> Array:
		var steps: Array = [["texture",Marks.biome_icon(number),CHAPTER_BIOME,Color(1,1,1,1.0 if state == "ready" else CHAPTER_FADED)],
			["text",get_theme_default_font(),CHAPTER_TITLE,"Chapitre %d" % number,CHAPTER_FONT,CHAPTER_INK]]
		if state == "ready":
			for index in range(10):
				var won: bool = index < wins.size() and bool(wins[index])
				steps.append(["rect",Rect2(CELLS+Vector2(CELL_STEP*index,0),CELL),CELL_WON if won else CELL_OPEN,won,-1.0 if won else 1.0])
		elif state == "unknown":
			steps.append(["line",UNKNOWN_DASH[0],UNKNOWN_DASH[1],UNKNOWN_INK,1.0,false])
		else:
			steps.append(["texture",LOCK_ICON if state == "locked" else HOURGLASS_ICON,CHAPTER_STATE_ICON,Color.WHITE])
		return steps

	func _draw() -> void:
		Marks.paint(self,plan())

# --- Option de boutique au pied de la campagne (4d993c42) ------------------------------------------------------------------------------------
const CHOICE_RADIUS := 5
const CHOICE_FILLS: Dictionary = {"empty":Color("152f26"),"blocked":Color("161e1a")}
const CHOICE_EDGES: Dictionary = {"empty":Color("87b4a1"),"blocked":Color("46554b"),"hero":Color("cda76b"),"chosen":Color("7fb7a0"),"boosted":Color("7fb7a0")}
const PLUS_INK := Color("c4e0c3")
const PLUS_LINES: Array = [[Vector2(15,22),Vector2(27,22)],[Vector2(21,16),Vector2(21,28)]]
const PLUS_WIDTH := 2.4
const CHOICE_LOCK := Vector2(15,16)
const CHOICE_LOCK_TINT := Color("a7b3a5")
const BADGE_CENTER := Vector2(34,35)
const BADGE_IMAGE := Vector2(26,27) # médaille et laurier, à leur taille native de 16 px
const CHECK_DISC := [7.5,Color("132d26")]
const CHECK_RING := [6.5,Color("b1d5aa"),1.0]
const CHECK_STROKE: Array[Vector2] = [Vector2(30.5,35),Vector2(33.1,37.4),Vector2(37.4,32.7)]
const CHECK_INK := Color("dcf3bb")
const CHECK_WIDTH := 1.55
const MEDAL_DISC := [8.5,Color("283329")]
const LAUREL_DISC := [8.0,Color("263328")]
const SHOP_HINTS: Dictionary = {"empty":"Choisir l’unité de boutique","blocked":"Option de boutique indisponible : vérifiez la progression."}
const FIXED_HINT := " · Choix fixé pendant la mission"
const BOOSTED_HINT := "\nAmélioration héroïque : +30 % de dégâts en Héroïque."
const SHOP_BUTTON := "Boutique"
const SHOP_BUTTON_HINT := "Choisissez votre unité supplémentaire avant la mission."

## Dessus d'une case du pied de campagne : « empty » (+), « chosen » (coche), « boosted » (médaille), « blocked » (cadenas) ou « hero » (laurier).
class ChoiceMark extends Control:
	var state: String = ""

	func _init() -> void:
		name = "ChoiceMark";mouse_filter = Control.MOUSE_FILTER_IGNORE;focus_mode = Control.FOCUS_NONE

	func show_state(condition: String) -> void:
		if state == condition: return
		state = condition;queue_redraw()

	## Dessin du repère (voir `paint`) ; vide sans état.
	func plan() -> Array:
		if state.is_empty(): return []
		var steps: Array = [["style",Marks.flat(CHOICE_FILLS.get(state,Color.TRANSPARENT),CHOICE_EDGES[state],CHOICE_RADIUS),Rect2(Vector2.ZERO,size)]]
		match state:
			"empty":
				for line in PLUS_LINES: steps.append(["line",line[0],line[1],PLUS_INK,PLUS_WIDTH,true])
			"blocked":
				steps.append(["texture",LOCK_ICON,CHOICE_LOCK,CHOICE_LOCK_TINT])
			"hero":
				steps.append_array([["circle",BADGE_CENTER,LAUREL_DISC[0],LAUREL_DISC[1],true,-1.0],["texture",LAUREL_16,BADGE_IMAGE,Color.WHITE]])
			"boosted":
				steps.append_array([["circle",BADGE_CENTER,MEDAL_DISC[0],MEDAL_DISC[1],true,-1.0],["texture",MEDAL_ICON,BADGE_IMAGE,Color.WHITE]])
			_:
				steps.append_array([["circle",BADGE_CENTER,CHECK_DISC[0],CHECK_DISC[1],true,-1.0],["circle",BADGE_CENTER,CHECK_RING[0],CHECK_RING[1],false,CHECK_RING[2]],
					["polyline",PackedVector2Array(CHECK_STROKE),CHECK_INK,CHECK_WIDTH]])
		return steps

	func _draw() -> void:
		Marks.paint(self,plan())
