extends ColorRect
const Catalogue = preload("res://scripts/campaign_catalogue.gd")
const Scout = preload("res://scripts/mission_scout.gd")
const Overview = preload("res://scripts/heroic_overview.gd")
const Maps = preload("res://scripts/map_definition.gd")
const Drowned = preload("res://scripts/drowned_encounters.gd")
const Campaign = preload("res://scripts/campaign_data.gd")
const Attackers = preload("res://scripts/biome_attackers.gd")
const Champions = preload("res://scripts/champions.gd")
const ShopCatalogue = preload("res://scripts/shop_catalogue.gd")
const Portraits = preload("res://scripts/portraits.gd")
const MenuMarks = preload("res://scripts/menu_marks.gd")
signal mission_requested(id: String)
signal talents_requested(faction: int)
signal shop_requested(faction: int)
signal closed

## Miniature de la carte (v0.281) : un script à part.
const TerrainPreview = preload("res://scripts/campaign_miniature.gd")

## Laurier d'un chapitre héroïque terminé (v0.269, choix du porteur du 28 novembre 2026) : dessin de Codex (lot a5b137fc, validé par le porteur le 29 novembre 2026), à sa taille native.
const LAUREL_16 := preload("res://assets/ui/campaign/laurier_heroique_16.png")
const LAUREL_20 := preload("res://assets/ui/campaign/laurier_heroique_20.png")
## Onglets de difficulté (lot Codex f408da3d, validé par le porteur le 29 novembre 2026) : emblème, trait de l'onglet actif, cadenas (à débloquer) ou sablier (ouvert, en préparation).
const DIFFICULTY_ICONS: Array[Texture2D] = [preload("res://assets/ui/campaign/normal_16.png"),LAUREL_16,preload("res://assets/ui/campaign/mythique_16.png")]
const LOCK_ICON := preload("res://assets/ui/campaign/cadenas_12.png")
const HOURGLASS_ICON := preload("res://assets/ui/campaign/sablier_12.png")
const DIFFICULTY_ACCENTS: Array[Color] = [Color("b8cca3"),Color("f4bf7e"),Color("c8addd")]
const DIFFICULTY_FILLS: Array[Color] = [Color("263e31"),Color("383021"),Color("30283a")]

static func picture(parent: Control, texture: Texture2D, place: Vector2) -> TextureRect:
	var icon := TextureRect.new();icon.texture = texture;icon.position = place;icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR;parent.add_child(icon);return icon

static func stripe(parent: Control, area: Rect2, tone: Color) -> ColorRect:
	var band := ColorRect.new();band.color = tone;band.position = area.position;band.size = area.size
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE;parent.add_child(band);return band

class PathDrawing extends Control:
	var points: Array[Vector2] = []
	var completed: Array[bool] = []
	func _draw() -> void:
		for index in range(points.size()-1):
			var color: Color = Color("a9c986") if completed[index] and completed[index+1] else Color("3b5147")
			draw_line(points[index],points[index+1],color,3,true)

class MissionNode extends Button:
	var completed: bool = false
	var locked: bool = false
	var state: String = "future"
	func _draw() -> void:
		if state == "future":
			for segment in range(12):
				draw_arc(Vector2(21,21),20,TAU*segment/12,TAU*(segment+0.55)/12,5,Color("8fa397"),1.5,true)
		draw_badge(self,state if state in ["future","unavailable"] else "completed" if completed else "locked" if locked else "")
	## Marque d'état en haut à droite du nœud (centre (38, 4), rayon 8), reprise par la légende du chapitre (v0.323).
	static func draw_badge(canvas: CanvasItem, mark: String) -> void:
		match mark:
			"future":
				canvas.draw_circle(Vector2(38,4),8,Color("24352b"))
				for x in [35,38,41]: canvas.draw_circle(Vector2(x,4),1,Color("bcc9bf"))
			"unavailable":
				canvas.draw_circle(Vector2(38,4),8,Color("3c3421"))
				canvas.draw_string(ThemeDB.fallback_font,Vector2(35,8),"!",HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("e5cd91"))
			"completed":
				canvas.draw_circle(Vector2(38,4),8,Color("203c29"))
				canvas.draw_polyline(PackedVector2Array([Vector2(34,4),Vector2(37,7),Vector2(42,0)]),Color("b1d39b"),2,true)
			"locked":
				canvas.draw_circle(Vector2(38,4),8,Color("182a22"))
				canvas.draw_arc(Vector2(38,2),3,PI,TAU,12,Color("9ba89f"),1.5,true)
				canvas.draw_rect(Rect2(34,2,8,6),Color("9ba89f"),false,1.5)

## Signe de la légende du chapitre : la marque d'un nœud seule, sans son contour (v0.323).
class LegendMark extends Control:
	var mark: String = ""
	func _draw() -> void:
		MissionNode.draw_badge(self,mark)

var scout: ColorRect
## Encart « Héroïque · chapitre N » (v0.267, choix du porteur du 28 novembre 2026) : à droite du chemin des missions, dans l'onglet Héroïque seulement.
## Habillage de Codex (lot 66db8930, validé par le porteur le 29 novembre 2026) : la hauteur suit le contenu du chapitre.
var heroic_box: Panel
var heroic_title: Label
var heroic_laurel: Control # laurier de l'encart quand le chapitre héroïque est terminé (v0.269)
var chapter_laurels: Array[Control] = [] # lauriers de la liste des chapitres, onglet Héroïque seulement (v0.269)
var heroic_traits_label: Label
var heroic_icons: Array[TextureRect] = []
var heroic_bonus_label: Label
var heroic_separator: ColorRect
## Nouveautés et récompense de l'encart (v0.299, maquette de Codex 1e83bd84 acceptée par le porteur le 4 décembre 2026) : une ligne par trait,
## bonus ou règle, avec son pictogramme, la règle complète au survol ; au chapitre 20, la carte de l'unité héroïque et la progression des chapitres.
var heroic_news_back: Panel
var heroic_news_heading: Label
var heroic_news_rows: Array[Panel] = []
var heroic_reward: Panel
const NEWS_ROW_WIDTH := 166.0
const NEWS_ROW_MIN := 25.0
const NEWS_ROW_GAP := 3.0
const NEWS_FIRST_ROW := 28.0
const NEWS_ICON := Rect2(4,3,19,19)
const REWARD_SIZE := Vector2(176,69)
const REWARD_TRACK := Rect2(51,61,115,3)
var heroic_button: Button
var overview: ColorRect
var scout_button: Button
var shop_button: Button
var shop_note: Label
## Images de la fiche et de l'armée (v0.292) : affixe et nouvel attaquant de la mission, rappels de l'Héroïque, types recrutables.
var mission_affix: TextureRect
var mission_attacker: Control
## Rappels de l'Héroïque (v0.299, maquette de Codex 836e4f72 acceptée par le porteur le 4 décembre 2026) : une ligne par rappel, l'attaquant puis
## l'affixe, avec son image, son nom et son moment d'apparition ; biome d'origine et effectif au survol. Remplace les deux images de la v0.292.
var recall_rows: Array[Panel] = []
const RECALL_ORIGIN := Vector2(870,632)
const RECALL_ROW := Vector2(358,24)
const RECALL_STEP := 26.0
const RECALL_FILLS: Array[Color] = [Color("152f2c"),Color("252c22")] # attaquant, affixe
const RECALL_EDGES: Array[Color] = [Color("35554c"),Color("615039")]
const RECALL_TIMINGS: Array[Color] = [Color("b4d2cb"),Color("eacb8a")]
var army_portraits: Array[Control] = []
## Option de boutique au pied (v0.300, maquette de Codex 4d993c42) : repère de la quatrième case (+, coche, médaille ou cadenas) et du héros,
## et clic sur la quatrième case vers la boutique ; le bouton « Boutique » reste l'entrée au clavier.
var choice_marks: Array[Control] = []
var shop_pick: Button
## Solde et récompenses en pictogrammes (v0.300, maquette de Codex 76eca11d) ; les libellés `balance` et `rewards` gardent le texte complet, cachés
## quand les pictogrammes les remplacent.
var balance_tags: Array[Control] = []
var reward_card: Control
var reward_caption: Label
var reward_tags: Array[Control] = [] # PO, XP
var reward_done: Control
## Biome et missions réussies de chaque chapitre (v0.300, maquette de Codex ddeaebbc) ; le texte du bouton reste, transparent, pour la navigation assistée.
var chapter_marks: Array[Control] = []
var profile: RefCounted
var faction: int = 0
var chapter: int = 1
var selected: int = 0
var status: Dictionary = {}
## Difficulté affichée (v0.257) et états des trois difficultés de la faction.
var difficulty: int = 0
var statuses: Array = []
var difficulty_buttons: Array[Button] = []
var difficulty_icons: Array[TextureRect] = []
var difficulty_states: Array[TextureRect] = [] # cadenas ou sablier
var difficulty_marks: Array[ColorRect] = [] # trait de l'onglet affiché
var overlay_blocked: bool = false
var heading: Label
var progress_label: Label
var balance: Label
var points_label: Label
var chapter_label: Label
var chapter_buttons: Array[Button] = []
var chapter_scroll: ScrollContainer
var chapter_reveal_pending: bool = false
var nodes: Array[MissionNode] = []
var path_drawing: PathDrawing
var mission_heading: Label
var mission_title: Label
var terrain_preview: TerrainPreview
var mission_detail: Label
var rewards: Label
var infinite_label: Label
var infinite_title: Label # « Mode infini », ou « Rappels de l'Héroïque » en Héroïque (v0.259).
var start_button: Button
var talents_button: Button
## Bouton Talents (v0.323, maquette de Codex da8826b0, acceptée par le porteur le 11 décembre 2026) : pictogramme, libellé et pastille ambrée des points
## à placer, centrés ensemble ; le texte du bouton reste entier (nom accessible), rendu transparent sous ce calque.
const TALENT_ICON_16 := preload("res://assets/ui/icons/talent_16.png")
const TALENT_ICON_SIZE := 16.0
const TALENT_ICON_GAP := 8.0 # du pictogramme au libellé
const TALENT_BADGE_GAP := 10.0 # du libellé à la pastille
const TALENT_BADGE_HEIGHT := 22.0
const TALENT_BADGE_MIN := 24.0
const TALENT_BADGE_PAD := 12.0 # largeur ajoutée au nombre
const TALENT_BADGE_FONT := 13
const TALENT_BADGE_FILL := Color("453922")
const TALENT_BADGE_EDGE := Color("aa8c54")
const TALENT_BADGE_INK := Color("f7dea0")
const TALENT_INK := Color("e4e6d9")
const TALENT_INK_DISABLED := Color("a6afa4")
const TALENT_CAPTION := "Talents" # quand des points restent à placer ; sinon le texte du bouton
var talents_face: Control
## Repères de campagne (v0.323, maquette de Codex 3e5f4d7a, acceptée par le porteur le 12 décembre 2026) : blason de la faction à sa taille native avant le titre,
## et, sous le titre du chapitre, une légende des seules marques visibles sur ses dix missions (Réussie, Verrouillée, Progression indisponible, À venir).
const FACTION_BADGES: Array[Texture2D] = [preload("res://assets/ui/icons/alliance_24.png"),preload("res://assets/ui/icons/horde_24.png")]
const FACTION_BADGE_AT := Vector2(32,28)
const HEADING_X := 66.0
const HEADING_WIDTH := 380.0
const LEGEND_ORDER: Array[String] = ["completed","locked","unavailable","future"]
const LEGEND_NAMES: Dictionary = {"completed":"Réussie","locked":"Verrouillée","unavailable":"Progression indisponible","future":"À venir"}
const LEGEND_X := 292 # bord gauche du premier signe (centre à x = 300)
const LEGEND_MARK_Y := 175 # nœud fictif : marque centrée à y = 179
const LEGEND_TEXT := Rect2(21,170,215,22) # libellé, x compté depuis le bord du signe
const LEGEND_GAP := 40 # du début du libellé au signe suivant, moins 21 px : 19 px entre groupes
const LEGEND_FONT := 13
const LEGEND_INK := Color("bdd0c2")
var faction_badge: TextureRect
var legend: Control
var talents_free: int = 0 # points à placer affichés sur le bouton
var back_button: Button
var footer: Label

## Mention de l'affixe dans la fiche de mission : « Nouveau » au premier chapitre de son biome, « Affixe » au second (un affixe par biome, décision du porteur, 23 novembre 2026).
static func affix_tag(number: int) -> String:
	return "Nouveau" if ((number-1)/10)%2 == 0 else "Affixe"

func label_at(parent: Control, text: String, rect: Rect2, size: int = 16, color: Color = Color("e0dbbf")) -> Label:
	var label := Label.new();label.text = text;label.position = rect.position;label.size = rect.size
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART;label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size",size);label.add_theme_color_override("font_color",color)
	parent.add_child(label);return label

func style(button: Button, background: Color, border: Color, radius: int = 6) -> void:
	var box := StyleBoxFlat.new();box.bg_color = background;box.border_color = border
	box.set_border_width_all(2);box.set_corner_radius_all(radius)
	button.add_theme_stylebox_override("normal",box)
	var hover: StyleBoxFlat = box.duplicate();hover.border_color = Color("d8c481")
	button.add_theme_stylebox_override("hover",hover);button.add_theme_stylebox_override("focus",hover)
	var disabled: StyleBoxFlat = box.duplicate();disabled.bg_color = Color("16241e");disabled.border_color = Color("394d40")
	button.add_theme_stylebox_override("disabled",disabled)

## Case arrondie de l'encart (rayon 4 px), avec ou sans contour ; ne capte pas la souris par défaut.
func tile(parent: Control, rect: Rect2, fill: Color, edge: Color = Color.TRANSPARENT) -> Panel:
	var box := Panel.new();box.position = rect.position;box.size = rect.size;box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var look := StyleBoxFlat.new();look.bg_color = fill;look.set_corner_radius_all(4)
	if edge.a > 0.0: look.border_color = edge;look.set_border_width_all(1)
	box.add_theme_stylebox_override("panel",look);parent.add_child(box);return box

func button_at(text: String, rect: Rect2, action: Callable) -> Button:
	var button := Button.new();button.text = text;button.position = rect.position;button.size = rect.size
	button.add_theme_font_size_override("font_size",15);style(button,Color("1b3b30"),Color("536d59"))
	button.pressed.connect(action);add_child(button);return button

func panel(rect: Rect2) -> void:
	var box := Panel.new();box.position = rect.position;box.size = rect.size;box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var theme_box := StyleBoxFlat.new();theme_box.bg_color = Color("10271f");theme_box.border_color = Color("2f4c3e")
	theme_box.set_border_width_all(1);theme_box.set_corner_radius_all(9);box.add_theme_stylebox_override("panel",theme_box);add_child(box)

func _ready() -> void:
	color = Color("080f0c");set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	heading = label_at(self,"Campagne",Rect2(HEADING_X,20,HEADING_WIDTH,40),28)
	faction_badge = picture(self,FACTION_BADGES[0],FACTION_BADGE_AT);faction_badge.name = "FactionBadge"
	for index in range(Catalogue.DIFFICULTY_NAMES.size()):
		var tab: Button = button_at(Catalogue.DIFFICULTY_NAMES[index],Rect2(454+index*123,24,116,34),_difficulty.bind(index))
		tab.add_theme_font_size_override("font_size",14);difficulty_buttons.append(tab)
		difficulty_icons.append(picture(tab,DIFFICULTY_ICONS[index],Vector2(6,9))) # 4 px à gauche (v0.282, lot Codex 60f79dff) : le laurier frôlait le libellé
		difficulty_states.append(picture(tab,LOCK_ICON,Vector2(96,10)))
		difficulty_marks.append(stripe(tab,Rect2(10,30,96,2),DIFFICULTY_ACCENTS[index]))
	progress_label = label_at(self,"",Rect2(32,68,830,28),16,Color("aabeb0"))
	balance = label_at(self,"",Rect2(900,28,348,28),16,Color("e5c779"))
	for index in range(2):
		var tag := MenuMarks.Tag.new(balance.position+Vector2(MenuMarks.BALANCE_STEP*index,0),MenuMarks.BALANCE_WIDTHS[index],[MenuMarks.PO_ICON,MenuMarks.XP_ICON][index],false)
		tag.name = ["BalancePo","BalanceXp"][index];add_child(tag);tag.hide();balance_tags.append(tag)
	points_label = label_at(self,"",Rect2(900,68,348,28),14,Color("aabeb0"))
	panel(Rect2(32,116,220,572));panel(Rect2(272,116,558,572));panel(Rect2(850,116,398,572))
	label_at(self,"Chapitres",Rect2(48,132,188,30),21)
	chapter_scroll = ScrollContainer.new();chapter_scroll.position = Vector2(48,174);chapter_scroll.size = Vector2(188,498)
	chapter_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED;chapter_scroll.follow_focus = true;add_child(chapter_scroll)
	var list := VBoxContainer.new();list.custom_minimum_size.x = 172;list.add_theme_constant_override("separation",6);chapter_scroll.add_child(list)
	for number in range(1,Catalogue.CHAPTER_COUNT+1):
		var button := Button.new();button.custom_minimum_size = Vector2(172,34);button.add_theme_font_size_override("font_size",14)
		style(button,Color("142f24"),Color("394e40"));button.pressed.connect(_chapter.bind(number))
		list.add_child(button);chapter_buttons.append(button)
		for key in ["font_color","font_hover_color","font_pressed_color","font_focus_color","font_disabled_color","font_hover_pressed_color"]: button.add_theme_color_override(key,Color.TRANSPARENT)
		var mark := MenuMarks.ChapterMark.new();mark.size = button.custom_minimum_size;button.add_child(mark);chapter_marks.append(mark)
		var laurel: TextureRect = picture(button,LAUREL_16,Vector2(153,9));laurel.visible = false;chapter_laurels.append(laurel)
	chapter_label = label_at(self,"",Rect2(292,132,508,32),22)
	legend = Control.new();legend.name = "Legend";legend.mouse_filter = Control.MOUSE_FILTER_IGNORE;add_child(legend)
	path_drawing = PathDrawing.new();path_drawing.position = Vector2(292,200);path_drawing.size = Vector2(508,478)
	path_drawing.mouse_filter = Control.MOUSE_FILTER_IGNORE;add_child(path_drawing)
	var columns: Array[int] = [200,270,200,130,200,270,200,130,200,270]
	for index in range(10):
		var node := MissionNode.new();node.position = Vector2(columns[index],48*index);node.size = Vector2(42,42)
		node.add_theme_font_size_override("font_size",16)
		node.pressed.connect(_select.bind(index));node.focus_entered.connect(_select.bind(index))
		path_drawing.add_child(node);nodes.append(node)
		path_drawing.points.append(node.position+Vector2(21,21))
	mission_heading = label_at(self,"",Rect2(870,136,206,28),17,Color("e5c779"))
	mission_title = label_at(self,"",Rect2(870,172,358,48),24)
	terrain_preview = TerrainPreview.new();terrain_preview.position = Vector2(870,232);terrain_preview.size = Vector2(358,144);add_child(terrain_preview)
	mission_attacker = Portraits.Portrait.new(Rect2(878,326,46,44));add_child(mission_attacker)
	mission_affix = picture(self,null,Vector2(930,340));mission_affix.size = Vector2(28,28);mission_affix.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	for control in [mission_attacker,mission_affix]: control.mouse_filter = Control.MOUSE_FILTER_STOP
	mission_detail = label_at(self,"",Rect2(870,384,358,44),14,Color("bbcbbf"))
	rewards = label_at(self,"",Rect2(870,436,358,50),16,Color("e5c779"))
	reward_card = Control.new();reward_card.name = "RewardCard";reward_card.position = rewards.position;reward_card.size = rewards.size;reward_card.mouse_filter = Control.MOUSE_FILTER_IGNORE;add_child(reward_card)
	reward_caption = MenuMarks.text(reward_card,"Première victoire",MenuMarks.REWARD_CAPTION,MenuMarks.REWARD_CAPTION_FONT,MenuMarks.REWARD_CAPTION_INKS[0]);reward_caption.name = "Caption"
	reward_caption.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	for index in range(2):
		var tag := MenuMarks.Tag.new(Vector2(MenuMarks.REWARD_STEP*index,MenuMarks.REWARD_ROW),MenuMarks.REWARD_WIDTH,[MenuMarks.PO_ICON,MenuMarks.XP_ICON][index],true)
		tag.name = ["RewardPo","RewardXp"][index];reward_card.add_child(tag);reward_tags.append(tag)
	reward_done = MenuMarks.Tag.new(MenuMarks.REWARD_DONE,MenuMarks.REWARD_DONE_WIDTH,MenuMarks.DONE_ICON,false);reward_done.name = "RewardDone";reward_card.add_child(reward_done)
	reward_card.hide()
	start_button = button_at("Jouer",Rect2(870,500,358,44),_launch)
	talents_button = button_at("Préparer les talents",Rect2(870,556,358,42),_talents)
	talents_face = Control.new();talents_face.name = "TalentsFace";talents_face.mouse_filter = Control.MOUSE_FILTER_IGNORE;talents_face.size = talents_button.size;talents_button.add_child(talents_face)
	for key in ["font_color","font_hover_color","font_pressed_color","font_focus_color","font_disabled_color","font_hover_pressed_color"]: talents_button.add_theme_color_override(key,Color.TRANSPARENT)
	infinite_title = label_at(self,"Mode infini",Rect2(870,608,358,24),16)
	infinite_label = label_at(self,"",Rect2(870,636,358,40),13,Color("aabeb0"))
	for index in range(2):
		var row := Panel.new();row.position = RECALL_ORIGIN+Vector2(0,RECALL_STEP*index);row.size = RECALL_ROW;row.mouse_filter = Control.MOUSE_FILTER_STOP;add_child(row)
		var image := TextureRect.new();image.name = "Picture";image.position = Vector2(5,1);image.size = Vector2(24,22);image.mouse_filter = Control.MOUSE_FILTER_IGNORE
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE;image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED;row.add_child(image)
		var title: Label = label_at(row,"",Rect2(37,0,180,24),13,Color("e4dbc2"));title.name = "Title";title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER;title.size = Vector2(180,24)
		var timing: Label = label_at(row,"",Rect2(221,0,129,24),13,RECALL_TIMINGS[0]);timing.name = "Timing";timing.vertical_alignment = VERTICAL_ALIGNMENT_CENTER;timing.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT;timing.size = Vector2(129,24)
		row.hide();recall_rows.append(row)
	for index in range(5):
		var portrait := Portraits.Portrait.new(Rect2(32+46*index,694,42,44));add_child(portrait);army_portraits.append(portrait)
		portrait.mouse_filter = Control.MOUSE_FILTER_STOP
		if index >= 3:
			var choice := MenuMarks.ChoiceMark.new();choice.size = portrait.size;portrait.add_child(choice);choice_marks.append(choice)
	shop_pick = Button.new();shop_pick.name = "ShopPick";shop_pick.flat = true;shop_pick.focus_mode = Control.FOCUS_NONE;shop_pick.size = army_portraits[3].size
	shop_pick.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND;shop_pick.pressed.connect(_shop);army_portraits[3].add_child(shop_pick)
	shop_note = label_at(self,"",Rect2(272,706,976,28),14,Color("9eb3a4"))
	shop_button = button_at(MenuMarks.SHOP_BUTTON,Rect2(292,744,330,38),_shop);shop_button.tooltip_text = MenuMarks.SHOP_BUTTON_HINT
	back_button = button_at("Changer de faction · Échap",Rect2(32,744,240,38),close)
	footer = label_at(self,"",Rect2(646,744,602,42),13,Color("91a799"))
	scout_button = button_at("Voir les ennemis",Rect2(1080,134,148,30),_scout)
	scout = Scout.new();add_child(scout);scout.closed.connect(_scout_closed)
	heroic_box = Panel.new();heroic_box.position = Vector2(616,204);heroic_box.size = Vector2(200,300);heroic_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var heroic_style := StyleBoxFlat.new();heroic_style.bg_color = Color("132820");heroic_style.border_color = Color("78613d");heroic_style.set_border_width_all(1);heroic_style.border_width_top = 2;heroic_style.set_corner_radius_all(8)
	heroic_box.add_theme_stylebox_override("panel",heroic_style);add_child(heroic_box)
	heroic_title = label_at(self,"",Rect2(628,219,180,22),15,Color("f8cb88"))
	heroic_laurel = picture(self,LAUREL_20,Vector2(792,219))
	heroic_traits_label = label_at(self,"Champions possibles",Rect2(628,248,180,18),12,Color("e1e6d4"))
	for index in range(Champions.TRAITS.size()):
		var icon := TextureRect.new();icon.position = Vector2(628+(index%6)*28,272+(index/6)*27);icon.size = Vector2(22,22)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE;icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST;add_child(icon);heroic_icons.append(icon)
	heroic_separator = stripe(self,Rect2(628,300,176,1),Color("574d34"))
	heroic_bonus_label = label_at(self,"",Rect2(628,316,180,18),12,Color("aabeb0"))
	heroic_news_back = tile(self,Rect2(628,338,176,NEWS_ROW_MIN),Color("242c22"))
	heroic_news_heading = label_at(heroic_news_back,"Nouveautés du chapitre",Rect2(8,4,162,20),13,Color("fad28f"));heroic_news_heading.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	heroic_news_heading.size = Vector2(162,20) # après la police de 13 px : la hauteur prise avec la police par défaut décalait le titre
	heroic_reward = tile(self,Rect2(Vector2(628,338),REWARD_SIZE),Color("202f26"),Color("485340"));heroic_reward.mouse_filter = Control.MOUSE_FILTER_STOP
	var hero_picture := TextureRect.new();hero_picture.name = "Portrait";hero_picture.position = Vector2(5,7);hero_picture.size = Vector2(42,55);hero_picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hero_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE;hero_picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED;heroic_reward.add_child(hero_picture)
	for item in [["Caption","Unité héroïque",Rect2(51,5,120,18),12,"c5d0bd"],["Name","",Rect2(51,24,120,20),12,"f4dbab"],["Progress","",Rect2(51,44,120,16),11,"c3cdbf"]]:
		var text: Label = label_at(heroic_reward,item[1],item[2],item[3],Color(item[4]));text.name = item[0];text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER;text.size = item[2].size
	stripe(heroic_reward,REWARD_TRACK,Color("101c16")).name = "Track"
	stripe(heroic_reward,REWARD_TRACK,Color("d4b775")).name = "Fill"
	heroic_button = button_at("Voir le détail",Rect2(628,462,176,30),_heroic_detail);heroic_button.add_theme_font_size_override("font_size",14)
	move_child(scout,-1) # au-dessus de l'encart Héroïque, créé après lui (l'encart cachait la liste des ennemis)
	overview = Overview.new();add_child(overview);overview.closed.connect(_overview_closed)
	hide()

func open(for_profile: RefCounted, for_faction: int, for_chapter: int = 0) -> void:
	if for_faction not in [0,1]: return
	if scout.visible: scout.close()
	if overview.visible: overview.close()
	profile = for_profile;faction = for_faction;chapter = clampi(for_chapter,1,Catalogue.CHAPTER_COUNT);selected = 0
	if for_chapter == 0:
		var number: int = Catalogue.suggested_mission(profile.campaign_status(faction,difficulty) if profile != null else {})
		chapter = (number-1)/Catalogue.CHAPTER_SIZE+1;selected = (number-1)%Catalogue.CHAPTER_SIZE
	set_overlay_blocked(false);show();refresh();initial_focus().grab_focus()

## Face du bouton Talents : pictogramme de 16 px, libellé (« Talents » s'il reste des points, sinon le texte du bouton) et pastille du nombre de points.
func _dress_talents() -> void:
	for child in talents_face.get_children(): talents_face.remove_child(child);child.queue_free()
	var caption: String = TALENT_CAPTION if talents_free > 0 else talents_button.text
	var font: Font = talents_button.get_theme_font("font")
	var font_size: int = talents_button.get_theme_font_size("font_size")
	var width: float = ceilf(font.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x)
	var badge_width: float = maxf(TALENT_BADGE_MIN,TALENT_BADGE_PAD+ceilf(font.get_string_size(str(talents_free),HORIZONTAL_ALIGNMENT_LEFT,-1,TALENT_BADGE_FONT).x)) if talents_free > 0 else 0.0
	var combined: float = TALENT_ICON_SIZE+TALENT_ICON_GAP+width+(TALENT_BADGE_GAP+badge_width if talents_free > 0 else 0.0)
	var left: float = floorf((talents_button.size.x-combined)*0.5)
	var height: float = talents_button.size.y
	var ink: Color = TALENT_INK_DISABLED if talents_button.disabled else TALENT_INK
	var icon: TextureRect = MenuMarks.icon(talents_face,TALENT_ICON_16,Rect2(left,floorf((height-TALENT_ICON_SIZE)*0.5),TALENT_ICON_SIZE,TALENT_ICON_SIZE))
	icon.name = "Icon";icon.modulate = ink if talents_button.disabled else Color.WHITE
	var text: Label = MenuMarks.text(talents_face,caption,Rect2(left+TALENT_ICON_SIZE+TALENT_ICON_GAP,0,width,height),font_size,ink);text.name = "Caption"
	if talents_free <= 0: return
	var pill := Panel.new();pill.name = "Badge";pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pill.position = Vector2(text.get_rect().end.x+TALENT_BADGE_GAP,floorf((height-TALENT_BADGE_HEIGHT)*0.5));pill.size = Vector2(badge_width,TALENT_BADGE_HEIGHT)
	pill.add_theme_stylebox_override("panel",MenuMarks.flat(TALENT_BADGE_FILL,TALENT_BADGE_EDGE,5));talents_face.add_child(pill)
	var number: Label = MenuMarks.text(pill,str(talents_free),Rect2(Vector2.ZERO,pill.size),TALENT_BADGE_FONT,TALENT_BADGE_INK)
	number.name = "Number";number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

func close() -> void:
	if scout.visible: scout.close()
	if overview.visible: overview.close()
	var was_visible: bool = visible;hide()
	if was_visible: closed.emit()

func initial_focus() -> Button:
	if scout.visible: return scout.wave_filter if scout.wave_filter.has_focus() else scout.close_button
	if overview.visible: return overview.close_button
	return start_button if not start_button.disabled else nodes[selected]

func set_overlay_blocked(value: bool) -> void:
	value = value or scout.visible or overview.visible
	if overlay_blocked == value: return
	overlay_blocked = value
	for button in chapter_buttons+nodes+difficulty_buttons+[start_button,talents_button,shop_button,scout_button,back_button,heroic_button]:
		button.focus_mode = Control.FOCUS_NONE if value else Control.FOCUS_ALL

func _unhandled_key_input(event: InputEvent) -> void:
	if scout.visible:
		scout._unhandled_key_input(event);return
	if overview.visible:
		overview._unhandled_key_input(event);return
	if visible and not overlay_blocked and event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		close();get_viewport().set_input_as_handled()

## Onglet de difficulté : la vue suit la mission conseillée de cette difficulté.
func _difficulty(index: int) -> void:
	if overlay_blocked or index < 0 or index >= Catalogue.DIFFICULTY_NAMES.size(): return
	difficulty = index
	var number: int = Catalogue.suggested_mission(profile.campaign_status(faction,difficulty) if profile != null else {})
	chapter = (number-1)/Catalogue.CHAPTER_SIZE+1;selected = (number-1)%Catalogue.CHAPTER_SIZE
	refresh();difficulty_buttons[index].grab_focus()

## Difficulté ouverte pour la faction et déjà jouable (le Mythique est en préparation).
func difficulty_ready() -> bool:
	return not statuses.is_empty() and Catalogue.difficulty_open(difficulty,statuses) and Catalogue.difficulty_playable(difficulty)

func _unlocked(number: int) -> bool:
	return difficulty_ready() and Catalogue.unlocked(number,status)

func _chapter(number: int) -> void:
	if overlay_blocked or number < 1 or number > Catalogue.CHAPTER_COUNT: return
	chapter = number;selected = 0;refresh();nodes[0].grab_focus()

func _select(index: int) -> void:
	if overlay_blocked or index < 0 or index >= 10: return
	selected = index;_refresh_nodes();_refresh_detail()

func chapter_in_view() -> bool:
	return chapter_scroll.get_global_rect().encloses(chapter_buttons[chapter-1].get_global_rect())

func _reveal_chapter() -> void:
	chapter_reveal_pending = false
	if visible and not overlay_blocked: chapter_scroll.ensure_control_visible(chapter_buttons[chapter-1])

func _chapter_has_content(number: int) -> bool:
	for mission in range((number-1)*Catalogue.CHAPTER_SIZE+1,number*Catalogue.CHAPTER_SIZE+1):
		if Catalogue.definition(mission).available: return true
	return false

## État d'une ligne de chapitre (v0.300) : « ready » (cases des missions), « locked » (difficulté verrouillée), « future » (contenu à venir ou
## difficulté en préparation) ou « unknown » (progression indisponible).
func chapter_state(number: int) -> String:
	if status.is_empty(): return "unknown"
	if not _chapter_has_content(number) or (Catalogue.difficulty_open(difficulty,statuses) and not Catalogue.difficulty_playable(difficulty)): return "future"
	return "ready" if difficulty_ready() else "locked"

func _mission_state(number: int) -> String:
	if not Catalogue.definition(number).available: return "future"
	if status.is_empty(): return "unavailable"
	if status.missions[number-1]: return "completed"
	return "available" if _unlocked(number) else "locked"

func refresh() -> void:
	if profile != null:
		var extra: Dictionary = profile.Shop.card(profile.data.banks[faction].shop_selected)
		shop_note.text = ("Option de boutique indisponible" if profile.blocked else "Aucune option de boutique" if extra.is_empty() else str(extra.name))+" · Choix fixé pendant la mission."
		_show_army({} if profile.blocked else extra)
		if not extra.is_empty() and not profile.blocked and profile.heroic_upgraded(faction,extra.id): shop_note.text += " Amélioration héroïque : +30 % de dégâts en Héroïque."
	shop_note.visible = false # le pied s'allège (v0.300) : l'état passe sur la quatrième case, le détail à son survol
	statuses = profile.campaign_statuses(faction) if profile != null else []
	status = statuses[difficulty] if not statuses.is_empty() else {}
	var camp: String = "Alliance" if faction == 0 else "Horde"
	heading.text = "Campagne · "+camp
	faction_badge.texture = FACTION_BADGES[faction]
	for index in range(difficulty_buttons.size()):
		var open: bool = not statuses.is_empty() and Catalogue.difficulty_open(index,statuses)
		var active: bool = index == difficulty
		var ready: bool = open and Catalogue.difficulty_playable(index)
		style(difficulty_buttons[index],DIFFICULTY_FILLS[index] if active else Color("172b23") if ready else Color("141e19"),DIFFICULTY_ACCENTS[index] if active else Color("41564a"))
		difficulty_buttons[index].add_theme_color_override("font_color",Color("ede7d3") if ready or active else Color("a8b4a8"))
		difficulty_icons[index].modulate = Color.WHITE if ready or active else Color(0.74,0.76,0.71)
		difficulty_marks[index].visible = active
		difficulty_states[index].visible = not ready and not status.is_empty()
		difficulty_states[index].texture = HOURGLASS_ICON if open else LOCK_ICON
		difficulty_buttons[index].tooltip_text = "Progression indisponible" if status.is_empty() else "Ouvert" if ready else "En préparation" if open else "Réussir les 100 premières missions en %s" % Catalogue.DIFFICULTY_NAMES[index-1]
	if status.is_empty():
		progress_label.text = "Progression à vérifier";balance.text = "PO et XP : indisponibles";points_label.text = ""
		balance.show();for tag in balance_tags: tag.hide()
		talents_button.text = "Consulter les talents"
		talents_free = 0
	else:
		var bank: Dictionary = profile.data.banks[faction]
		progress_label.text = "%s · %d / %d missions réussies" % [Catalogue.DIFFICULTY_NAMES[difficulty],status.completed,Catalogue.TOTAL_MISSIONS] if difficulty > 0 else "%d / %d missions réussies" % [status.completed,Catalogue.TOTAL_MISSIONS]
		if not Catalogue.difficulty_open(difficulty,statuses):
			progress_label.text = "%s verrouillé · %d / 100 premières missions réussies en %s" % [Catalogue.DIFFICULTY_NAMES[difficulty],int(statuses[difficulty-1].first_hundred),Catalogue.DIFFICULTY_NAMES[difficulty-1]]
		elif not Catalogue.difficulty_playable(difficulty):
			progress_label.text = "%s · en préparation (course par chapitre)" % Catalogue.DIFFICULTY_NAMES[difficulty]
		balance.text = "PO %s : %d · XP : %d" % [camp,bank.resource,bank.xp]
		balance.hide()
		for index in range(2):
			balance_tags[index].show();balance_tags[index].show_tag(["%d PO" % int(bank.resource),"%d XP" % int(bank.xp)][index],MenuMarks.BALANCE_INKS[index])
		var free: int = maxi(0,mini(int(bank.points),51)-profile.Talents.spent(bank.ranks))
		points_label.text = "%d/51 points débloqués" % bank.points if free > 0 else "%d/51 points débloqués · %d à placer" % [bank.points,free] # la pastille du bouton porte les points à placer (v0.323)
		talents_button.text = "Talents · %d point%s à placer" % [free,"s" if free > 1 else ""] if free > 0 else "Préparer les talents"
		talents_free = free
	for index in range(Catalogue.CHAPTER_COUNT):
		var detail: String = ("—" if status.is_empty() else str(status.chapters[index]))+"/10" if _chapter_has_content(index+1) else "À venir"
		chapter_buttons[index].text = "Chapitre %d · %s" % [index+1,detail]
		var row_state: String = chapter_state(index+1)
		chapter_marks[index].show_chapter(index+1,row_state,status.missions.slice(index*10,index*10+10) if row_state == "ready" else [])
		chapter_buttons[index].tooltip_text = MenuMarks.chapter_tooltip(index+1,chapter_buttons[index].text,row_state)
		style(chapter_buttons[index],Color("254434") if chapter == index+1 else Color("142f24"),Color("d8c481") if chapter == index+1 else Color("394e40"))
	chapter_label.text = "Chapitre %d · Missions %d–%d" % [chapter,(chapter-1)*10+1,chapter*10]
	for index in range(chapter_laurels.size()): chapter_laurels[index].visible = heroic_chapter_done(index+1)
	if difficulty == Catalogue.HEROIC and not status.is_empty() and Catalogue.difficulty_open(difficulty,statuses):
		progress_label.text += " · Chapitres héroïques : %d/%d" % [heroic_chapters_done(),Catalogue.CHAPTER_COUNT]
	talents_button.disabled = profile == null
	if profile == null: talents_free = 0
	_dress_talents()
	footer.text = ""
	if profile != null:
		if not profile.error.is_empty(): footer.text = profile.error
		elif not profile.migration_notice.is_empty(): footer.text = profile.migration_notice
	_refresh_nodes();_refresh_detail();_refresh_heroic_box()
	if not chapter_reveal_pending:
		chapter_reveal_pending = true;_reveal_chapter.call_deferred()

func _refresh_legend() -> void:
	for child in legend.get_children(): legend.remove_child(child);child.queue_free()
	var present: Array[String] = []
	for node in nodes: present.append(node.state)
	var x: int = LEGEND_X
	for mark in LEGEND_ORDER:
		if mark not in present: continue
		var sign := LegendMark.new();sign.name = "Mark_"+mark;sign.mark = mark;sign.position = Vector2(x-30,LEGEND_MARK_Y);sign.mouse_filter = Control.MOUSE_FILTER_IGNORE;legend.add_child(sign)
		var title: Label = label_at(legend,LEGEND_NAMES[mark],Rect2(x+LEGEND_TEXT.position.x,LEGEND_TEXT.position.y,LEGEND_TEXT.size.x,LEGEND_TEXT.size.y),LEGEND_FONT,LEGEND_INK)
		title.name = "Text_"+mark
		x += int(title.get_theme_font("font").get_string_size(title.text,HORIZONTAL_ALIGNMENT_LEFT,-1,LEGEND_FONT).x)+LEGEND_GAP

func _refresh_nodes() -> void:
	path_drawing.completed.clear()
	for index in range(10):
		var number: int = (chapter-1)*10+index+1
		var definition: Dictionary = Catalogue.definition(number)
		var done: bool = not status.is_empty() and status.missions[number-1]
		var state: String = _mission_state(number)
		var border: Color = Color("a7ca8b") if done else Color("d8c481") if _unlocked(number) else Color("42574a")
		if state == "future": border = Color.TRANSPARENT
		if index == selected: border = Color("e5cd91")
		style(nodes[index],Color("14241c") if state == "future" else Color("254934") if done else Color("1b3027"),border,21)
		nodes[index].add_theme_color_override("font_color",Color("aabeb0") if state == "future" else Color("e0dbbf"))
		nodes[index].text = str(number);nodes[index].completed = done;nodes[index].locked = state == "locked";nodes[index].state = state;nodes[index].queue_redraw()
		var description: String = {"future":"À venir","unavailable":"Progression indisponible","completed":"Déjà réussie","available":"Disponible","locked":"Terminez la mission précédente" if difficulty_ready() else "Difficulté verrouillée"}[state]
		nodes[index].tooltip_text = "%s · %s" % [definition.title,description]
		path_drawing.completed.append(done)
	path_drawing.queue_redraw()
	_refresh_legend()

func _refresh_detail() -> void:
	var number: int = (chapter-1)*10+selected+1
	var definition: Dictionary = Catalogue.definition(number)
	var done: bool = not status.is_empty() and status.missions[number-1]
	mission_heading.text = "Mission %d" % number
	var title_width: float = mission_title.get_theme_font("font").get_string_size(definition.title,HORIZONTAL_ALIGNMENT_LEFT,-1,24).x
	var title_size := clampi(floori(24.0*358.0/maxf(title_width,1.0)),18,24)
	mission_title.add_theme_font_size_override("font_size",title_size)
	mission_title.size = Vector2(358,48)
	mission_title.text = definition.title
	terrain_preview.faction = faction
	terrain_preview.show_map(definition.get("map_id","") if definition.available else "")
	if not definition.available:
		mission_detail.text = "Contenu à venir."
		rewards.text = "Vagues et récompenses à définir."
		start_button.text = "Mission à venir"
	elif not difficulty_ready():
		mission_detail.text = ("Réussissez les 100 premières missions en %s avec cette faction." % Catalogue.DIFFICULTY_NAMES[difficulty-1]) if not Catalogue.difficulty_open(difficulty,statuses) else "Course par chapitre en préparation."
		rewards.text = "%s\nPremière victoire uniquement." % Catalogue.reward_text(Catalogue.reward_po_for(number,difficulty),Catalogue.reward_xp_for(number,difficulty))
		start_button.text = ("%s verrouillé" if not Catalogue.difficulty_open(difficulty,statuses) else "%s à venir") % Catalogue.DIFFICULTY_NAMES[difficulty]
	elif not _unlocked(number):
		mission_detail.text = "Terminez la mission %d avec cette faction." % (number-1)
		rewards.text = "%s\nPremière victoire uniquement." % Catalogue.reward_text(Catalogue.reward_po_for(number,difficulty),Catalogue.reward_xp_for(number,difficulty))
		start_button.text = "Mission verrouillée"
	elif done:
		mission_detail.text = "%d vagues" % definition.waves # la coche des récompenses dit déjà que la mission est réussie (v0.300)
		rewards.text = "Récompenses déjà perçues.\nRejouer ne donne ni PO ni XP."
		start_button.text = "Rejouer sans nouveau gain"
	else:
		mission_detail.text = "%d vagues" % definition.waves # « Première victoire » titre les récompenses (v0.300)
		rewards.text = "%s\nUne seule fois pour cette faction%s." % [Catalogue.reward_text(Catalogue.reward_po_for(number,difficulty),Catalogue.reward_xp_for(number,difficulty)),(" en "+Catalogue.DIFFICULTY_NAMES[difficulty]) if difficulty > 0 else ""]
		start_button.text = "Jouer la mission %d" % number
	scout_button.disabled = not definition.available
	start_button.disabled = not _unlocked(number)
	if definition.available and not status.is_empty(): mission_detail.text += "\nPV ennemis : %d %%" % Catalogue.faction_hp_percent(number,faction,difficulty)
	mission_detail.tooltip_text = ""
	if definition.get("combat_affix",{}).get("id","") == "seamist":
		mission_detail.text = "%d vagues · PV ennemis : %d %%\n%s : Brume marine · or réduit" % [definition.waves,Catalogue.faction_hp_percent(number,faction,difficulty),affix_tag(number)]
		mission_detail.tooltip_text = "Toutes les %d s de combat, une brume marine réduit de %d %% l'or gagné par élimination pendant %d s. Elle est annoncée %d s avant." % [int(definition.combat_affix.interval),int(definition.combat_affix.gold_percent),int(definition.combat_affix.duration),int(definition.combat_affix.warning)]
	elif definition.get("combat_affix",{}).get("id","") == "rockfall":
		mission_detail.text = "%d vagues · PV ennemis : %d %%\n%s : Éboulement · entrée bloquée" % [definition.waves,Catalogue.faction_hp_percent(number,faction,difficulty),affix_tag(number)]
		mission_detail.tooltip_text = ("Toutes les %d s de combat, un éboulement bloque l'entrée pendant %d s : les ennemis attendent, puis sortent groupés. Il est signalé %d s avant." if Maps.for_id(str(definition.map_id)).get("routes",[]).size() < 2 else "Toutes les %d s de combat, un éboulement bloque une entrée pendant %d s : les ennemis qui devaient y apparaître passent par l'entrée suivante. L'entrée touchée est signalée %d s avant.") % [int(definition.combat_affix.interval),int(definition.combat_affix.duration),int(definition.combat_affix.warning)]
	elif definition.get("combat_affix",{}).get("id","") == "sandstorm":
		mission_detail.text = "%d vagues · PV ennemis : %d %%\n%s : Tempête de sable · portée réduite" % [definition.waves,Catalogue.faction_hp_percent(number,faction,difficulty),affix_tag(number)]
		mission_detail.tooltip_text = "Toutes les %d s de combat, une rafale réduit de %d %% la portée de tous les défenseurs pendant %d s. Elle est annoncée %d s avant." % [int(definition.combat_affix.interval),int(definition.combat_affix.range_percent),int(definition.combat_affix.duration),int(definition.combat_affix.warning)]
	elif definition.get("combat_affix",{}).get("id","") == "eruptions":
		mission_detail.text = "%d vagues · PV ennemis : %d %%\n%s : Éruptions · défenseur désactivé" % [definition.waves,Catalogue.faction_hp_percent(number,faction,difficulty),affix_tag(number)]
		mission_detail.tooltip_text = "Toutes les %d s de combat, un défenseur choisi au hasard est désactivé pendant %d s : il ne tire plus. Son emplacement est signalé %d s avant." % [int(definition.combat_affix.interval),int(definition.combat_affix.duration),int(definition.combat_affix.warning)]
	elif Campaign.BIOME_AFFIX_IDS.has(str(definition.get("combat_affix",{}).get("id",""))):
		var affix_id: String = str(definition.combat_affix.id)
		mission_detail.text = "%d vagues · PV ennemis : %d %%\n%s : %s · %s" % [definition.waves,Catalogue.faction_hp_percent(number,faction,difficulty),affix_tag(number),Campaign.BIOME_AFFIX_NAMES[affix_id],Campaign.BIOME_AFFIX_HINTS[affix_id]]
		mission_detail.tooltip_text = Campaign.biome_affix_rule(definition.combat_affix)
	elif definition.has("combat_affix"):
		mission_detail.text = "%d vagues · PV ennemis : %d %%\nVents contraires · Cadence −10 %%" % [definition.waves,Catalogue.faction_hp_percent(number,faction,difficulty)]
		mission_detail.tooltip_text = "Tous les défenseurs attaquent 10 % moins souvent. Les dégâts périodiques déjà appliqués gardent leur rythme."
	_show_mission_images(definition)
	var affix_rule: String = mission_detail.tooltip_text # Règle de l'affixe, reprise sous celle du nouvel attaquant au chapitre pair.
	if Attackers.valid_set(definition.get("wave_set_id","")):
		mission_detail.text = "%d vagues · PV ennemis : %d %%\n%s" % [definition.waves,Catalogue.faction_hp_percent(number,faction,difficulty),Attackers.SHEET_LINES[definition.wave_set_id]]
		mission_detail.tooltip_text = Attackers.rule_for_set(str(definition.wave_set_id))
	if Campaign.Unique.base_set(str(definition.get("wave_set_id",""))) == "ford_banks":
		mission_detail.text = "%d vagues · PV ennemis : %d %%\nNouveau : tortue gardienne" % [definition.waves,Catalogue.faction_hp_percent(number,faction,difficulty)]
		mission_detail.tooltip_text = "La tortue encaisse 25 % des dégâts des voisins proches, dans la limite de ses PV. Ne protège ni les autres tortues ni les boss. Mêmes tracés que le chapitre 1 ; nouvelles rencontres."
	if definition.get("wave_set_id","") == "necro_revenants":
		mission_detail.text = "%d vagues · PV ennemis : %d %%\nNouveau : revenant · se relève une fois" % [definition.waves,Catalogue.faction_hp_percent(number,faction,difficulty)]
		mission_detail.tooltip_text = "Le revenant est un attaquant neutre (30 PV, vitesse 0,9) qui se relève une seule fois avec la moitié de ses PV maximum ; il apparaît à partir de la vague 4."
	if definition.get("wave_set_id","") == "sky_eagles":
		mission_detail.text = "%d vagues · PV ennemis : %d %%\nNouveau : aigle des cimes · groupes rapides" % [definition.waves,Catalogue.faction_hp_percent(number,faction,difficulty)]
		mission_detail.tooltip_text = "L'aigle des cimes est un attaquant neutre rapide et fragile (14 PV, vitesse 1,5) qui arrive en groupes serrés à partir de la vague 3."
	if definition.get("wave_set_id","") == "citadel_garrison":
		mission_detail.text = "%d vagues · PV ennemis : %d %%\nNouveau : Garnison · capitaine d'élite" % [definition.waves,Catalogue.faction_hp_percent(number,faction,difficulty)]
		mission_detail.tooltip_text = "La Garnison est l'unité d'élite de la citadelle (520 PV, vitesse 0,6, −4 PV de forteresse) ; elle accompagne les vagues 5, 7, 9 et 10."
	if definition.get("wave_set_id","") == "marsh_drowned":
		mission_detail.text = "%d vagues · PV ennemis : %d %%\nNouveau : Gueule-de-Vase · eau régénérante" % [definition.waves,Catalogue.faction_hp_percent(number,faction,difficulty)]
		mission_detail.tooltip_text = "Gueule-de-Vase régénère %d %% de ses PV maximum par seconde dans les tronçons inondés de la carte, repérés en bleu sur le chemin." % roundi(Drowned.REGEN_PER_SECOND*100.0)
	# Chapitre pair : le nouvel attaquant occupe la seconde ligne, l'affixe du biome rejoint la première.
	if definition.has("wave_set_id") and Campaign.AFFIX_NAMES.has(str(definition.get("combat_affix",{}).get("id",""))):
		var unit_line: String = mission_detail.text.split("\n")[-1]
		mission_detail.text = "PV ennemis : %d %% · Affixe : %s\n%s" % [Catalogue.faction_hp_percent(number,faction,difficulty),Campaign.AFFIX_NAMES[str(definition.combat_affix.id)],unit_line]
		mission_detail.tooltip_text += "\n"+affix_rule
	# Champions mutants de l'Héroïque (v0.258) : traits possibles dans ce chapitre, au survol.
	if difficulty == Catalogue.HEROIC and definition.available:
		var champion_names: Array[String] = []
		for id_trait in Champions.traits_for(chapter): champion_names.append(Champions.NAMES[id_trait])
		mission_detail.tooltip_text = (mission_detail.tooltip_text+"\n" if not mission_detail.tooltip_text.is_empty() else "")+"Héroïque : un champion par vague à partir de la vague 3 (+50 %% PV, or doublé). Traits possibles : %s." % ", ".join(champion_names)
	# Cumul de l'Héroïque (v0.259) : les rappels de la mission prennent la place du bloc du mode infini, propre au Normal.
	var recalls: bool = difficulty == Catalogue.HEROIC and definition.available # ailleurs, rien à annoncer : le bloc du mode infini est retiré (v0.291)
	infinite_title.text = "Rappels de l'Héroïque"
	infinite_title.visible = recalls;infinite_label.visible = recalls
	infinite_label.text = "";infinite_label.tooltip_text = "";infinite_title.tooltip_text = ""
	for row in recall_rows: row.hide()
	if recalls:
		infinite_label.text = recall_lines(number)
		infinite_title.tooltip_text = "À partir du chapitre 3, chaque mission rappelle un ancien attaquant ou un ancien affixe d'un biome déjà traversé ; deux rappels à partir du chapitre 11. L'affixe rappelé est décalé de %d s, sauf les Vents contraires, permanents." % int(Catalogue.Recalls.AFFIX_OFFSET)
		infinite_label.tooltip_text = infinite_title.tooltip_text
		infinite_label.visible = _show_recalls(number) == 0 # les lignes remplacent le texte ; « Aucun rappel avant le chapitre 3. » reste écrit
	infinite_title.mouse_filter = Control.MOUSE_FILTER_STOP if recalls else Control.MOUSE_FILTER_IGNORE
	# Difficulté verrouillée ou en préparation (v0.257) : la condition d'ouverture passe avant le détail de la mission.
	if not status.is_empty() and not Catalogue.difficulty_playable(difficulty):
		mission_detail.text = "Course par chapitre : règles en préparation.";mission_detail.tooltip_text = ""
		rewards.text = "Récompenses à définir."
	elif not status.is_empty() and not Catalogue.difficulty_open(difficulty,statuses):
		mission_detail.text = "Ouvert après 100 missions réussies en %s.\nPV ennemis : %d %%" % [Catalogue.DIFFICULTY_NAMES[difficulty-1],Catalogue.faction_hp_percent(number,faction,difficulty)]
		mission_detail.tooltip_text = ""
	_show_rewards(number)
	if status.is_empty():
		mission_detail.text = "La progression n’est pas disponible."
		rewards.text = profile.error if profile != null and not profile.error.is_empty() else "Revenez au choix de faction pour vérifier votre progression."
		start_button.text = "Progression indisponible"

## Récompenses de la mission en cases (v0.300, maquette de Codex 76eca11d) : gains de première victoire avec leur signe, atténués si la mission
## est verrouillée, ou coche « Récompenses déjà perçues ». Sans progression, mission à venir ou difficulté en préparation : le texte reste.
func _show_rewards(number: int) -> void:
	var shown: bool = not status.is_empty() and Catalogue.definition(number).available and Catalogue.difficulty_playable(difficulty)
	reward_card.visible = shown;rewards.visible = not shown
	if not shown: return
	var state: String = _mission_state(number)
	var done: bool = state == "completed"
	var muted: bool = state == "locked"
	reward_done.visible = done;reward_caption.visible = not done
	if done: reward_done.show_tag("Récompenses déjà perçues",MenuMarks.REWARD_DONE_INK)
	reward_caption.add_theme_color_override("font_color",MenuMarks.REWARD_CAPTION_INKS[int(muted)])
	var amounts: Array[int] = [Catalogue.reward_po_for(number,difficulty),Catalogue.reward_xp_for(number,difficulty)]
	for index in range(2):
		reward_tags[index].visible = not done and amounts[index] > 0
		reward_tags[index].show_tag("+%d %s" % [amounts[index],["PO","XP"][index]],MenuMarks.REWARD_INKS[int(muted)][index],muted)

## Nouvel attaquant d'un jeu de rencontres, −1 s'il n'en a pas.
static func attacker_of(wave_set: String) -> int:
	if Attackers.PROFILES.has(wave_set): return int(Attackers.PROFILES[wave_set][0])
	return int({"ford_banks":8,"marsh_drowned":9,"citadel_garrison":10,"sky_eagles":11,"necro_revenants":12}.get(Campaign.Unique.base_set(wave_set),-1))

## Portrait du nouvel attaquant et pictogramme de l'affixe, au bas de la miniature (v0.292) ; leurs règles au survol.
func _show_mission_images(definition: Dictionary) -> void:
	var type: int = attacker_of(str(definition.get("wave_set_id",""))) if definition.available else -1
	mission_attacker.visible = type >= 0
	if type >= 0:
		var identity: Dictionary = Portraits.EnemyCatalogue.for_profile(type,faction)
		mission_attacker.set_picture(Portraits.enemy(type,faction));mission_attacker.tooltip_text = str(identity.name)
	var affix: String = str(definition.get("combat_affix",{}).get("id","")) if definition.available else ""
	mission_affix.texture = Portraits.affix(affix);mission_affix.visible = mission_affix.texture != null
	mission_affix.position.x = 930 if type >= 0 else 880
	mission_affix.tooltip_text = str(Campaign.AFFIX_NAMES.get(affix,"")) if mission_affix.visible else ""

## Lignes des rappels de la mission ; renvoie leur nombre (0 aux chapitres 1 et 2).
func _show_recalls(number: int) -> int:
	var recall: Dictionary = Catalogue.Recalls.plan(number)
	var lines: Array[Dictionary] = []
	if int(recall.attacker) > 0:
		var spec: Dictionary = Catalogue.Recalls.ATTACKERS[int(recall.attacker)]
		var waves: String = ", ".join(spec.waves.map(func(wave): return str(wave)))
		lines.append({"picture":Portraits.enemy(int(spec.type),faction),"title":str(spec.name),"timing":"Vagues "+waves,"kind":0,
			"hint":"%s · %s\n%d par vague · Vagues %s" % [spec.name,Catalogue.Recalls.BIOME_NAMES[int(recall.attacker)],int(spec.count),waves]})
	if int(recall.affix) > 0:
		var info: Dictionary = Catalogue.biome_affix(int(recall.affix))
		var id: String = str(info.get("id",""))
		var title: String = str(Catalogue.AFFIX_NAMES.get(id,""))
		var rule: String = "−%d %% de cadence dès la préparation." % (100-int(info.get("cadence_percent",100))) if Catalogue.Recalls.permanent_affix(id) else "Affixe rappelé, décalé de %d s par rapport au rythme du biome." % int(Catalogue.Recalls.AFFIX_OFFSET)
		lines.append({"picture":Portraits.affix(id),"title":title,"timing":Catalogue.Recalls.affix_timing(id),"kind":1,
			"hint":"%s · %s\n%s" % [title,Catalogue.Recalls.BIOME_NAMES[int(recall.affix)],rule]})
	for index in range(recall_rows.size()):
		var row: Panel = recall_rows[index]
		row.visible = index < lines.size()
		if not row.visible: continue
		var line: Dictionary = lines[index]
		var kind: int = int(line.kind)
		var fill := StyleBoxFlat.new();fill.bg_color = RECALL_FILLS[kind];fill.border_color = RECALL_EDGES[kind];fill.set_border_width_all(1);fill.set_corner_radius_all(4)
		row.add_theme_stylebox_override("panel",fill)
		row.get_node("Picture").texture = line.picture
		row.get_node("Title").text = line.title
		row.get_node("Timing").text = line.timing
		row.get_node("Timing").add_theme_color_override("font_color",RECALL_TIMINGS[kind])
		row.tooltip_text = line.hint
	return lines.size()

## Types recrutables dans la prochaine mission (v0.292) : les trois de la faction, l'option de boutique (case vide sans choix), et l'unité héroïque en Héroïque.
func _show_army(extra: Dictionary) -> void:
	var types: Array[int] = [faction*3,faction*3+1,faction*3+2,int(extra.get("type",-1))]
	if difficulty >= Catalogue.HEROIC and profile.heroic_unit_unlocked(faction): types.append(int(ShopCatalogue.heroic_unit_for(faction).get("type",-1)))
	for index in range(army_portraits.size()):
		var portrait = army_portraits[index]
		portrait.visible = index < types.size()
		if not portrait.visible: continue
		Portraits.show_unit(portrait,types[index])
		portrait.tooltip_text = "Option de boutique : aucune" if types[index] < 0 else str(Portraits.View.Model.ROSTER[types[index]].name)
	shop_note.position.x = 32+46*types.size()+12;shop_note.size.x = 1248-shop_note.position.x
	var tile: Control = army_portraits[3]
	var choice: String = shop_choice(extra)
	tile.framed = choice not in ["empty","blocked"];tile.queue_redraw()
	choice_marks[0].show_state(choice);choice_marks[1].show_state("hero")
	shop_pick.visible = choice != "blocked"
	if choice in ["empty","blocked"]: tile.tooltip_text = MenuMarks.SHOP_HINTS[choice]
	shop_pick.tooltip_text = MenuMarks.SHOP_HINTS["empty"] if choice == "empty" else tile.tooltip_text+MenuMarks.FIXED_HINT+(MenuMarks.BOOSTED_HINT if choice == "boosted" else "")

## État de l'option de boutique : « blocked » sans progression, « empty » sans choix, « chosen » ou « boosted » (amélioration héroïque acquise).
func shop_choice(extra: Dictionary) -> String:
	if profile == null or profile.blocked: return "blocked"
	if extra.is_empty(): return "empty"
	return "boosted" if profile.heroic_upgraded(faction,extra.id) else "chosen"

## Lignes du bloc des rappels : attaquant puis affixe, ou l'absence de rappel aux chapitres 1 et 2.
static func recall_lines(number: int) -> String:
	var recall: Dictionary = Catalogue.Recalls.plan(number)
	var lines: Array[String] = []
	if int(recall.attacker) > 0:
		var spec: Dictionary = Catalogue.Recalls.ATTACKERS[int(recall.attacker)]
		lines.append("%s (%s) · vagues %s" % [spec.name,Catalogue.Recalls.BIOME_NAMES[int(recall.attacker)],", ".join(spec.waves.map(func(wave): return str(wave)))])
	if int(recall.affix) > 0:
		var affix: String = str(Catalogue.biome_affix(int(recall.affix)).get("id",""))
		lines.append("%s (%s) · %s" % [Catalogue.AFFIX_NAMES.get(affix,""),Catalogue.Recalls.BIOME_NAMES[int(recall.affix)],Catalogue.Recalls.affix_timing(affix).to_lower()]) # Vents contraires : permanents (v0.299)
	return "\n".join(lines) if not lines.is_empty() else "Aucun rappel avant le chapitre 3."

func _launch() -> void:
	if overlay_blocked or not visible or start_button.disabled or profile == null or profile.blocked: return
	var id: String = Catalogue.id_for((chapter-1)*10+selected+1,difficulty)
	if Catalogue.runtime(id).is_empty() or not _unlocked(Catalogue.number_for(id)): return
	mission_requested.emit(id)

func _talents() -> void:
	if not overlay_blocked and visible and profile != null: talents_requested.emit(faction)

func _shop() -> void:
	if not overlay_blocked and visible and profile != null: shop_requested.emit(faction)

## Chapitre héroïque terminé (10 missions sur 10) dans l'onglet Héroïque : laurier (v0.269).
func heroic_chapter_done(number: int) -> bool:
	return difficulty == Catalogue.HEROIC and not status.is_empty() and number >= 1 and number <= status.chapters.size() and int(status.chapters[number-1]) >= Catalogue.CHAPTER_SIZE

func heroic_chapters_done() -> int:
	var count: int = 0
	for number in range(1,Catalogue.CHAPTER_COUNT+1):
		if heroic_chapter_done(number): count += 1
	return count

## Encart de l'onglet Héroïque : pictogrammes des traits possibles, nombre de bonus héroïques débloqués, nouveautés du chapitre.
func _refresh_heroic_box() -> void:
	var heroic: bool = difficulty == Catalogue.HEROIC
	for control in [heroic_box,heroic_title,heroic_traits_label,heroic_bonus_label,heroic_button,heroic_separator]: control.visible = heroic
	heroic_news_back.visible = false;heroic_reward.visible = false
	heroic_laurel.visible = heroic and heroic_chapter_done(chapter)
	var traits: Array[String] = Champions.traits_for(chapter)
	for index in range(heroic_icons.size()):
		heroic_icons[index].visible = heroic and index < traits.size()
		if not heroic_icons[index].visible: continue
		heroic_icons[index].texture = Overview.trait_icon(traits[index])
		heroic_icons[index].tooltip_text = "%s : %s" % [Champions.NAMES[traits[index]],Champions.RULES[traits[index]]]
	if not heroic: return
	heroic_title.text = "Héroïque · chapitre %d" % chapter
	var unlocked: int = Campaign.heroic_bonuses_for(chapter).size()
	heroic_bonus_label.text = "%d/%d bonus héroïques" % [unlocked,Campaign.HEROIC_COUNT]
	_fill_heroic_news()
	_fill_heroic_reward()
	_layout_heroic_box(traits.size())

## Nouveautés du chapitre : traits, bonus (premier pictogramme d'effet du lot 5C), puis règles en libellé court. Le laurier dit déjà qu'un chapitre est terminé.
func heroic_news_entries() -> Array[Dictionary]:
	var entries: Array[Dictionary] = []
	for id in Overview.new_traits(chapter):
		entries.append({"text":Champions.NAMES[id],"hint":"Nouveau trait · %s\n%s" % [Champions.NAMES[id],Champions.RULES[id]],"picture":Overview.trait_icon(id),"nearest":true})
	for code in Overview.new_bonuses(chapter):
		var bonus: Dictionary = Campaign.BONUSES[code]
		entries.append({"text":str(bonus.name),"hint":"Nouveau bonus · %s\n%s" % [bonus.name,Campaign.bonus_description(code,faction)],"picture":Portraits.icon(Overview.BonusIcons.first_effect(str(bonus.code),faction)),"nearest":false})
	var rules: Array[String] = Overview.chapter_news(chapter)
	var short: Array[String] = Overview.chapter_news_short(chapter)
	for index in range(rules.size()): entries.append({"text":short[index],"hint":rules[index],"picture":null,"nearest":false})
	return entries

func _fill_heroic_news() -> void:
	for row in heroic_news_rows: row.free()
	heroic_news_rows.clear()
	var entries: Array[Dictionary] = heroic_news_entries()
	heroic_news_back.visible = not entries.is_empty()
	var y: float = NEWS_FIRST_ROW
	for entry in entries:
		var row: Panel = tile(heroic_news_back,Rect2(5,y,NEWS_ROW_WIDTH,NEWS_ROW_MIN),Color("1d3127"))
		row.mouse_filter = Control.MOUSE_FILTER_STOP;row.tooltip_text = entry.hint
		var left: float = 29.0 if entry.picture != null else 8.0
		if entry.picture != null:
			var image := TextureRect.new();image.name = "Picture";image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE # avant la taille : sinon l'image garde ses 24 px
			image.texture = entry.picture;image.position = NEWS_ICON.position;image.size = NEWS_ICON.size
			image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED;image.mouse_filter = Control.MOUSE_FILTER_IGNORE
			image.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST if entry.nearest else CanvasItem.TEXTURE_FILTER_LINEAR;row.add_child(image)
		var text: Label = label_at(row,entry.text,Rect2(left,1,162.0-left,23),12,Color("e5dec7"));text.name = "Text";text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		text.size = Vector2(162.0-left,23.0) # après le retour à la ligne : la phrase entière avait élargi l'étiquette
		row.size.y = maxf(NEWS_ROW_MIN,text.get_minimum_size().y+4.0) # deux lignes si le libellé ne tient pas
		text.size.y = row.size.y-2.0
		heroic_news_rows.append(row)
		y += row.size.y+NEWS_ROW_GAP
	heroic_news_back.size.y = y+NEWS_ROW_GAP

## Carte de l'unité héroïque, au chapitre 20 seulement : portrait, nom, chapitres héroïques réussis ou « Débloquée ».
func _fill_heroic_reward() -> void:
	heroic_reward.visible = chapter == Catalogue.CHAPTER_COUNT
	if not heroic_reward.visible: return
	var hero: Dictionary = ShopCatalogue.heroic_unit_for(faction)
	var unlocked: bool = profile != null and profile.heroic_unit_unlocked(faction)
	var complete: int = heroic_chapters_done()
	var look: StyleBoxFlat = heroic_reward.get_theme_stylebox("panel");look.border_color = Color("74613d") if unlocked else Color("485340")
	heroic_reward.get_node("Portrait").texture = Portraits.unit(int(hero.get("type",-1)))
	heroic_reward.get_node("Name").text = str(hero.get("name",""))
	var progress: Label = heroic_reward.get_node("Progress")
	progress.text = "Débloquée" if unlocked else "%d / %d chapitres" % [complete,Catalogue.CHAPTER_COUNT]
	progress.add_theme_color_override("font_color",Color("d1e4b7") if unlocked else Color("c3cdbf"))
	heroic_reward.get_node("Track").visible = not unlocked
	heroic_reward.get_node("Fill").visible = not unlocked and complete > 0
	heroic_reward.get_node("Fill").size.x = REWARD_TRACK.size.x*complete/float(Catalogue.CHAPTER_COUNT)
	heroic_reward.tooltip_text = "%s\n%s\n%s" % [hero.get("name",""),"Unité héroïque débloquée." if unlocked else "Réussissez les 20 chapitres en Héroïque avec cette faction.",hero.get("tradeoff","")]

## Hauteurs de l'encart : séparateur et compteur sous la dernière rangée de traits, nouveautés puis récompense, bouton 8 px dessous (rapproché du
## compteur sans nouveauté), pied à 12 px.
func _layout_heroic_box(trait_count: int) -> void:
	var line: float = 272.0+27.0*ceili(trait_count/6.0)+1.0
	heroic_separator.position.y = line
	heroic_bonus_label.position.y = line+7.0
	var top: float = line+36.0
	heroic_news_back.position.y = top
	var cursor: float = heroic_news_back.size.y if heroic_news_back.visible else 0.0
	heroic_reward.position.y = top+cursor
	if heroic_reward.visible: cursor += heroic_reward.size.y
	heroic_button.position.y = top+cursor+8.0
	heroic_box.size.y = heroic_button.position.y+heroic_button.size.y+12.0-heroic_box.position.y

func _heroic_detail() -> void:
	if overlay_blocked or not visible or difficulty != Catalogue.HEROIC: return
	if overview.open(chapter,faction): set_overlay_blocked(true)

func _overview_closed() -> void:
	set_overlay_blocked(false)
	if visible: heroic_button.grab_focus()

func _scout() -> void:
	if overlay_blocked or not visible or scout_button.disabled: return
	if scout.open((chapter-1)*10+selected+1,faction,difficulty): set_overlay_blocked(true)
func _scout_closed() -> void:
	set_overlay_blocked(false)
	if visible: scout_button.grab_focus()
