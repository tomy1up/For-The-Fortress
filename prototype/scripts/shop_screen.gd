extends ColorRect
const Shop = preload("res://scripts/shop_catalogue.gd")
const Art = preload("res://scripts/shop_art.gd")
const Model = preload("res://scripts/valley_model.gd")
const MapView = preload("res://scripts/valley_view.gd")
const Portraits = preload("res://scripts/portraits.gd")
const ShopMarks = preload("res://scripts/shop_marks.gd") # repères de la v0.302 (maquettes de Codex d44c12ec et 1980a4b5)
const MenuMarks = preload("res://scripts/menu_marks.gd")
const ShopComparison = preload("res://scripts/shop_comparison.gd")
signal closed
var profile: RefCounted
var faction: int = 0
var cards: Array[Dictionary] = [] # Les deux cartes de la page affichée.
var all_cards: Array[Dictionary] = []
var page: int = 0
var page_label: Label
var previous_button: Button
var next_button: Button
const PAGE_SIZE := 2
var heading: Label
var balance: Label
var choice_note: Label
var notice: Label
var status_labels: Array[Label] = []
var card_panels: Array[Panel] = []
var portraits: Array[TextureRect] = []
var buy_buttons: Array[Button] = []
var select_buttons: Array[Button] = []
var status_marks: Array[Control] = [] # motif devant le statut de chaque carte (v0.302)
var buy_marks: Array[Control] = [] # bourse ou cadenas dans le bouton d'achat
var select_marks: Array[Control] = [] # coche de l'option choisie
var none_button: Button
var back_button: Button
var compare_buttons: Array[Button] = []
var comparison_overlay: ColorRect
var comparison_panel: Panel
var comparison_title: Label
var comparison_headers: Array[Label] = []
var comparison_rows: Array[Array] = []
var comparison_trends: Array[Control] = [] # sens de chaque écart (v0.292) ; la flèche cède la place aux pastilles de la v0.302
var comparison_icons: Array[Control] = [] # pictogramme de chaque ligne (v0.302)
var comparison_badges: Array[Control] = [] # + ou − de l'unité de boutique (v0.302)
var comparison_note_mark: Control
var comparison_portraits: Array[Control] = []
var comparison_note: Label
var comparison_close: Button
var comparison_index: int = -1
var comparison: RefCounted # habillage du comparatif (v0.325) : lignes d'effets, jauges, pied d'état, navigation, renfort choisi
var comparison_curse_row: int = -1 # ligne des dégâts sur la durée de la fiche affichée
var comparison_table: Array = [] # contenu du tableau avant habillage : [libellé, unité de base, recrue, pictogramme] par ligne
# Page de la boutique (v0.324, maquettes de Codex acceptées par le porteur les 12 et 13 décembre 2026) : statistiques en trois cadres (7f03353b),
# conditions de déblocage en jauges (2d6379e6), solde après achat (5a660c50), accès direct aux pages (9983bb49), bandeau de la quatrième
# recrue (4594c35c) et coche de la recrue choisie (867bd4aa). Les textes d'avant restent les noms accessibles ; aucune règle ne change.
const STAT_TILE := Vector2(176,46)
const STAT_ORIGIN := Vector2(24,201)
const STAT_STEP := 184.0
const STAT_FILL := Color("192f28")
const STAT_EDGE := Color("39574b")
const STAT_ICONS: Array[Texture2D] = [preload("res://assets/ui/icons/or_16.png"),preload("res://assets/ui/icons/degats_16.png"),preload("res://assets/ui/icons/cadence_16.png")]
const STAT_CAPTIONS: Array[String] = ["Recrutement","Dégâts par tir","Entre deux tirs"]
const STAT_CAPTION_INK := Color("b1c8b9")
const STAT_PRICE_INK := Color("f4d18a")
const STAT_VALUE_INK := Color("f1ecd9")
const DETAIL_ICON_AT := Vector2(24,257)
# Contenu des cartes (v0.330, dix maquettes de Codex du 14 décembre 2026, accord du porteur le 19) : rôle en pictogramme, famille de talents en
# portrait, dégâts secondaires sur une grille qui ne bouge pas avec l'amélioration (a82cae22), conditions de l'amélioration (b88defd7).
const EFFECT_Y := 253.0
const EFFECT_COLUMNS: Array[Vector2] = [Vector2(47,146),Vector2(217,71),Vector2(386,182)] # abscisse et largeur : libellé, valeur de base, précision
const EFFECT_INK := Color("eee9dc")
const PILL := Vector2(76,25)
const PILL_AT: Array[Vector2] = [Vector2(300,219),Vector2(300,252)] # dégâts par tir, dégâts secondaires
const BOOST_INK := Color("e6c6ff")
const STATUS_INK := Color("dedbc4")
const ROLE_CENTRE := Vector2(36,83)
const ROLE_AREA := Rect2(56,70,365,42)
const CARD_INK := Color("f3dca7") # rôle et nom de la famille
const CARD_ROLE_TITLES: Dictionary = {39:"Explosion si la cible meurt sous 4 s",44:"Explosion si la cible meurt sous 4 s"} # plus long que dans le comparatif
const GATE_X: Array[float] = [24.0,308.0]
const GATE_ICON_Y := 390.0
const GATE_TEXT_Y := 386.0
const GATE_BAR_Y := 413.0
const GATE_BAR := Vector2(260,4)
const GATE_TRACK := Color("345247")
const GATE_MISSION_INK := Color("b4d7d1")
const GATE_PO_INK := Color("f6ce83")
const GATE_HEROIC_INK := Color("d9b6ff")
const PREVIEW_AREA := Rect2(760,18,488,82)
const PREVIEW_FILL := Color("122a21")
const PREVIEW_EDGE := Color("496756")
const PAGE_BUTTON := Vector2(77,48)
const PAGE_X := 236.0
const PAGE_STEP := 81.0
const PAGE_Y := 739.0
const PAGE_RAISED_Y := 734.0
const PAGE_ACTIVE_FILL := Color("3b3925")
const PAGE_ACTIVE_EDGE := Color("ffda7e")
const PAGE_FILL := Color("122a21")
const PAGE_EDGE := Color("41604b")
const PAGE_FOCUS_EDGE := Color("aed4be")
const PAGE_IDLE_ALPHA := 0.96
const CHOICE_ORIGIN := Vector2(32,117)
const CHOICE_TILE := Vector2(42,44)
const CHOICE_STEP := 46.0
const CHOICE_NAME_INK := Color("f1d59d")
const CHOICE_HINT_INK := Color("afc8b9")
const SLOT_INK := Color("8cdaea") # renfort envisagé, pas encore choisi
var stat_layers: Array[Control] = []
var detail_icons: Array[TextureRect] = []
var effect_rows: Array[Control] = [] # dégâts secondaires et pastilles violettes de chaque carte
var role_icons: Array[TextureRect] = []
var tree_tiles: Array = [] # par carte : portraits de la ligne « Défenseurs du même arbre »
var gate_layers: Array[Control] = []
var balance_preview: Panel
var preview_button: Button # seul bouton dont la page montre l'effet : achat, choix d'un renfort ou retrait
var slot_layer: Control # renfort envisagé, à droite de la quatrième case
var heroic_layer: Control # gains de l'amélioration montrés sur la carte survolée (v0.328, 77960339)
var heroic_index: int = -1
var page_buttons: Array[Button] = []
var choice_band: Control
var choice_tiles: Array = []
var choice_mark: MenuMarks.ChoiceMark
var choice_name: Label
var choice_hint: Label
var chosen_check: Control
## Coche de la recrue choisie sous son portrait, dans la paire de sa page (867bd4aa).
class ChosenCheck extends Control:
	func _init() -> void:
		name = "ChosenCheck";mouse_filter = Control.MOUSE_FILTER_IGNORE;focus_mode = Control.FOCUS_NONE
	func _draw() -> void:
		draw_circle(Vector2.ZERO,9,Color("071511"),true,-1,true)
		draw_circle(Vector2.ZERO,7.5,Color("205238"),true,-1,true)
		draw_circle(Vector2.ZERO,7.5,Color("96e8a7"),false,1.3,true)
		draw_polyline(PackedVector2Array([Vector2(-4,0),Vector2(-1,3),Vector2(4,-3)]),Color("e0ffcf"),2,true)
func label_at(parent: Node,text: String,area: Rect2,size: int = 16) -> Label:
	var label := Label.new();label.text = text;label.position = area.position;label.size = area.size
	label.add_theme_font_size_override("font_size",size);label.add_theme_color_override("font_color",Color("dedbc4"))
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART;label.mouse_filter = Control.MOUSE_FILTER_IGNORE;parent.add_child(label);return label
func button_at(text: String,area: Rect2,action: Callable,parent: Node = self) -> Button:
	var button := Button.new();button.text = text;button.position = area.position;button.size = area.size;button.pressed.connect(action)
	for state in ["normal","hover","pressed","disabled","focus"]:
		var style := StyleBoxFlat.new();style.bg_color = Color("1d3b30") if state != "disabled" else Color("172d25")
		style.border_color = Color("d0bb7d") if state in ["hover","focus"] else Color("426252");style.set_border_width_all(2 if state == "focus" else 1);style.set_corner_radius_all(6)
		button.add_theme_stylebox_override(state,style)
	button.add_theme_font_size_override("font_size",16);parent.add_child(button);return button
func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);color = Color("08130f")
	heading = label_at(self,"Boutique",Rect2(32,22,840,42),30)
	balance = label_at(self,"",Rect2(930,30,318,36),21)
	label_at(self,"Débloquez des possibilités de jeu avec les PO de cette faction.",Rect2(32,78,1216,30),18)
	choice_note = label_at(self,"",Rect2(32,120,1216,40),16)
	for index in range(2):
		var x: float = 32+index*624
		var panel := Panel.new();panel.position = Vector2(x,180);panel.size = Vector2(592,430)
		var style := StyleBoxFlat.new();style.bg_color = Color("122a21");style.border_color = Color("41604b");style.set_border_width_all(1);style.set_corner_radius_all(9);panel.add_theme_stylebox_override("panel",style);add_child(panel)
		card_panels.append(panel)
		label_at(panel,"",Rect2(24,20,400,38),25).name = "UnitName"
		label_at(panel,"",Rect2(24,70,400,42),19).name = "Role"
		var portrait := TextureRect.new();portrait.position = Vector2(440,12);portrait.size = Vector2(128,108)
		portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE;portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE;panel.add_child(portrait);portraits.append(portrait)
		label_at(panel,"",Rect2(24,126,544,66),16).name = "Tradeoff"
		var stats_text: Label = label_at(panel,"",Rect2(24,204,544,84),15);stats_text.name = "Stats"
		compare_buttons.append(button_at("Comparer les chiffres",Rect2(x+24,474,300,34),_compare.bind(index)))
		label_at(panel,"",Rect2(24,340,544,44),14).name = "Talents"
		status_labels.append(label_at(panel,"",ShopMarks.STATUS_AREA,16))
		status_marks.append(ShopMarks.Mark.new());panel.add_child(status_marks[-1])
		buy_buttons.append(button_at("",Rect2(x,628,280,42),_buy.bind(index)))
		buy_marks.append(ShopMarks.Mark.new());buy_buttons[-1].add_child(buy_marks[-1])
		select_buttons.append(button_at("",Rect2(x+296,628,296,42),_select.bind(index)))
		select_marks.append(ShopMarks.Mark.new());select_buttons[-1].add_child(select_marks[-1])
	notice = label_at(self,"",Rect2(32,686,1216,44),16)
	none_button = button_at("Sans unité supplémentaire",Rect2(32,744,350,38),_none)
	for button in preview_buttons():
		button.mouse_entered.connect(_preview.bind(button));button.focus_entered.connect(_preview.bind(button))
		button.mouse_exited.connect(_preview_fallback.bind(button,true));button.focus_exited.connect(_preview_fallback.bind(button,false))
	previous_button = button_at("◀ Précédentes",Rect2(400,744,150,38),_turn_page.bind(-1))
	page_label = label_at(self,"",Rect2(552,752,166,30),14);page_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	next_button = button_at("Suivantes ▶",Rect2(720,744,150,38),_turn_page.bind(1))
	back_button = button_at("Retour au parcours · Échap",Rect2(898,744,350,38),close)
	_build_comparison()
	hide()
func _build_comparison() -> void:
	comparison_overlay=ColorRect.new();comparison_overlay.color=Color(0.02,0.04,0.035,0.96)
	comparison_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(comparison_overlay)
	comparison_panel=Panel.new();comparison_panel.position=Vector2(170,100);comparison_panel.size=Vector2(940,590)
	var style:=StyleBoxFlat.new();style.bg_color=Color("122a21");style.border_color=Color("41604b");style.set_border_width_all(1);style.set_corner_radius_all(9)
	comparison_panel.add_theme_stylebox_override("panel",style);comparison_overlay.add_child(comparison_panel)
	comparison_title=label_at(comparison_panel,"",Rect2(24,18,892,40),25)
	label_at(comparison_panel,"Sans talents, bonus ou synergies",Rect2(24,72,290,28),15)
	for column in range(3): comparison_headers.append(label_at(comparison_panel,"",Rect2(24+column*300,110,285,30),17))
	for row in range(8):
		var labels: Array=[]
		for column in range(3):
			var indent: float = ShopMarks.LABEL_INDENT if column == 0 else 0.0 # le libellé suit son pictogramme (v0.302)
			labels.append(label_at(comparison_panel,"",Rect2(24+column*300+indent,154+row*42,285-indent,36),16))
		comparison_rows.append(labels)
		var trend := Portraits.Trend.new(Vector2(24+2*300-20,160+row*42));trend.visible=false;comparison_panel.add_child(trend);comparison_trends.append(trend)
	for index in range(2):
		var portrait := Portraits.Portrait.new(Rect2(24+(index+1)*300,56,46,50),false);comparison_panel.add_child(portrait);comparison_portraits.append(portrait)
	comparison_note=label_at(comparison_panel,"",Rect2(24+ShopMarks.LABEL_INDENT,466,892-ShopMarks.LABEL_INDENT,54),15)
	comparison_close=button_at("Retour à la boutique · Échap",Rect2(560,536,356,38),_close_comparison,comparison_panel)
	# Avantages et compromis (v0.302, maquette de Codex 1980a4b5) : pictogramme devant chaque libellé, pastille + ou − après la valeur de
	# l'unité de boutique, bourse devant le coût de déblocage.
	for row in range(8):
		comparison_icons.append(ShopMarks.Mark.new());comparison_panel.add_child(comparison_icons[-1])
		comparison_badges.append(ShopMarks.Benefit.new());comparison_panel.add_child(comparison_badges[-1])
	comparison_note_mark=ShopMarks.Mark.new();comparison_panel.add_child(comparison_note_mark)
	comparison=ShopComparison.new(self)
	comparison_overlay.hide()
static func _number(value: float) -> String: return str(value).trim_suffix(".0").replace(".",",")
## Dégâts sur la durée (v0.278), nommés comme dans le panneau de mission : brûlure des unités de feu, malédiction des autres.
static func _curse_label(type: int) -> String: return "Brûlure" if type in MapView.FIRE_CURSE_TYPES else "Malédiction"
static func _curse_cell(stats: Dictionary,type: int) -> String:
	var value: float = float(stats.get("curse_damage",0.0))
	return "%s + %s (%s)" % [_number(value),_number(value),_curse_label(type).to_lower()] if value > 0.0 else "Aucun"
## Explosion ou rebond (v0.279) : dégâts, autres ennemis touchés, rayon. L'explosion de la réaction en chaîne (Alchimiste, Gobelin des braises) n'a lieu qu'à la mort de la cible, sans limite de nombre.
static func _area_cells(stats: Dictionary) -> Array[String]:
	if float(stats.get("secondary_damage",0.0)) > 0.0: return [_number(stats.secondary_damage),"%d maximum"%stats.secondary_cap,_number(stats.radius)]
	if float(stats.get("volatile_damage",0.0)) > 0.0: return ["%s (à la mort de la cible)"%_number(stats.volatile_damage),"Tous dans le rayon",_number(stats.volatile_radius)]
	return ["Aucun","Aucun","—"]
func _compare(index: int) -> void:
	if not visible or comparison_overlay.visible or index<0 or index>=cards.size(): return
	comparison.requested=false # le comparatif s'ouvre sur la fiche détaillée
	_show_comparison(page*PAGE_SIZE+index)
## Fiche voisine dans le catalogue de la faction (navigation 3212e59b), y compris d'une page à l'autre.
func _step_comparison(step: int) -> void:
	if not visible or not comparison_overlay.visible: return
	var target: int=comparison.current+step
	if target>=0 and target<all_cards.size(): _show_comparison(target)
## Bascule entre la fiche détaillée et la comparaison au renfort choisi (efb656e1).
func _toggle_comparison() -> void:
	if not visible or not comparison_overlay.visible: return
	comparison.requested=not comparison.paired
	_show_comparison(comparison.current)
	if comparison.switcher!=null: comparison.switcher.grab_focus()
func _show_comparison(number: int) -> void:
	page=number/PAGE_SIZE;refresh()
	var index: int=number%PAGE_SIZE
	if index>=cards.size(): return
	comparison_index=index
	for row in range(comparison_rows.size()):
		for column in range(3): comparison_rows[row][column].position.y=154+row*42 # les lignes d'effets de la fiche précédente les avaient décalées
	var card: Dictionary=cards[index];var base: Dictionary=Model.ROSTER[card.family]
	var alternative: Dictionary=Model.ROSTER[card.type]
	comparison_title.text="Comparer · "+card.name
	comparison_headers[0].text="Au niveau 1";comparison_headers[1].text=base.name;comparison_headers[2].text=card.name
	var rows: Array=[
		["Recrutement","%d"%base.price,"%d"%alternative.price,"or_16"],
		["Dégâts directs",_number(base.damage),_number(alternative.damage),"degats_16"],
		["Intervalle de tir",_number(base.interval)+" s",_number(alternative.interval)+" s","cadence_16"],
		["Portée",_number(base.range),_number(alternative.range),"portee_16"]]
	if base.has("secondary_damage") or alternative.has("secondary_damage"):
		var titles: Array[String]=["Dégâts du rebond" if card.family==3 else "Dégâts sur chaque voisin","Autres ennemis touchés","Distance du rebond" if card.family==3 else "Rayon de l’explosion"]
		var base_cells: Array[String]=_area_cells(base);var alternative_cells: Array[String]=_area_cells(alternative)
		var icons: Array[String]=ShopMarks.area_icons(card.family)
		for row in range(3): rows.append([titles[row],base_cells[row],alternative_cells[row],icons[row]])
	comparison_curse_row=-1
	if float(alternative.get("curse_damage",0.0)) > 0.0:
		rows.append(["Dégâts après 1 s, puis après 2 s",_curse_cell(base,card.family),_curse_cell(alternative,card.type),ShopMarks.curse_icon(card.type)]);comparison_curse_row=rows.size()-1
	# Sens de chaque écart : vert si l'unité de boutique y gagne (prix et délai plus bas, le reste plus haut).
	var pairs: Array = [[base.price,alternative.price,false],[base.damage,alternative.damage,true],[base.interval,alternative.interval,false],[base.range,alternative.range,true]]
	if base.has("secondary_damage") and alternative.has("secondary_damage"):
		for field in ["secondary_damage","secondary_cap","radius"]: pairs.append([base[field],alternative[field],true])
	for row in range(comparison_trends.size()):
		if row < pairs.size() and float(pairs[row][0]) != 0.0 and float(pairs[row][1]) != 0.0: comparison_trends[row].show_change(float(pairs[row][0]),float(pairs[row][1]),pairs[row][2])
		else: comparison_trends[row].clear()
	Portraits.show_unit(comparison_portraits[0],card.family);Portraits.show_unit(comparison_portraits[1],card.type)
	comparison_table=rows.duplicate(true)
	for row in range(comparison_rows.size()):
		for column in range(3):
			comparison_rows[row][column].visible=row<rows.size()
			comparison_rows[row][column].text=rows[row][column] if row<rows.size() else ""
		var top: float=comparison_rows[row][0].position.y
		comparison_icons[row].show_tag(rows[row][3] if row<rows.size() else "",Vector2(24,top+ShopMarks.ROW_ICON_DROP))
		comparison_badges[row].show_change(comparison_trends[row].direction if row<rows.size() else 0,comparison_trends[row].good,top)
	comparison_note.text="Déblocage définitif : %d PO\nLes talents de cette famille s’appliquent aux deux unités."%card.po
	# Le tableau reste compact : trois lignes de plus si l'une des deux unités a une explosion ou un rebond, une de plus pour les dégâts sur la durée.
	var footer: float=154+rows.size()*42+12
	comparison_note.position.y=footer;comparison_close.position.y=footer+70
	comparison_note_mark.show_tag("po_16",Vector2(24,footer+ShopMarks.NOTE_ICON_DROP))
	comparison_panel.size.y=footer+124;comparison_panel.position.y=(800-comparison_panel.size.y)/2
	for button in buy_buttons+select_buttons+compare_buttons+page_buttons+[none_button,back_button,previous_button,next_button]: button.focus_mode=Control.FOCUS_NONE
	preview_button=null;_update_preview()
	comparison_overlay.show();comparison_close.grab_focus()
	comparison.decorate(number,card)
func _close_comparison() -> void:
	if comparison_overlay==null or not comparison_overlay.visible: return
	comparison_overlay.hide();comparison.clear()
	for button in buy_buttons+select_buttons+compare_buttons+page_buttons+[none_button,back_button,previous_button,next_button]: button.focus_mode=Control.FOCUS_ALL
	if visible and comparison_index>=0: compare_buttons[comparison_index].grab_focus()
func open(for_profile: RefCounted,for_faction: int) -> void:
	if for_profile == null or for_faction not in [0,1] or for_profile.shop_locked: return
	_close_comparison()
	_build_page_marks()
	profile = for_profile;faction = for_faction;all_cards = Shop.for_faction(faction);page = 0;preview_button = null;show();refresh();back_button.grab_focus()
func refresh() -> void:
	if profile == null: return
	_clear_heroic_gain()
	page = clampi(page,0,maxi(0,(all_cards.size()-1)/PAGE_SIZE))
	cards = all_cards.slice(page*PAGE_SIZE,page*PAGE_SIZE+PAGE_SIZE)
	heading.text = "Boutique · "+("Alliance" if faction == 0 else "Horde")
	page_label.text = "Page %d / %d · %d unités" % [page+1,maxi(1,ceili(float(all_cards.size())/PAGE_SIZE)),all_cards.size()]
	previous_button.disabled = page <= 0
	next_button.disabled = (page+1)*PAGE_SIZE >= all_cards.size()
	for index in range(PAGE_SIZE):
		card_panels[index].visible = index < cards.size()
		buy_buttons[index].visible = index < cards.size();select_buttons[index].visible = index < cards.size();compare_buttons[index].visible = index < cards.size()
	var bank: Dictionary = profile.data.banks[faction]
	balance.text = "PO indisponibles" if profile.blocked else "%d PO" % bank.resource
	var chosen: Dictionary = Shop.card(bank.shop_selected)
	choice_note.text = "Trois types habituels + option choisie : "+("indisponible" if profile.blocked else "aucune" if chosen.is_empty() else chosen.name)+". Choix fixé pendant la mission."
	for index in range(cards.size()):
		var card: Dictionary = cards[index];var panel: Panel = card_panels[index]
		portraits[index].texture = Art.portrait(card.type)
		panel.get_node("UnitName").text = card.name
		panel.get_node("Tradeoff").text = card.tradeoff
		panel.get_node("Stats").text = "Recrutement : %d or de combat\n%s dégâts par tir · Un tir toutes les %s s" % [card.stats.price,_number(card.stats.damage),_number(card.stats.interval)]
		if card.stats.has("secondary_damage"):
			panel.get_node("Stats").text += "\n%s : %s dégâts · %d autre%s maximum" % ["Rebond" if card.family == 3 else "Explosion",str(card.stats.secondary_damage).replace(".",","),card.stats.secondary_cap," ennemi" if card.stats.secondary_cap == 1 else "s ennemis"]
		if float(card.stats.get("curse_damage",0.0)) > 0.0:
			panel.get_node("Stats").text += "\n%s : %s dégâts après 1 s, puis %s après 2 s, même hors portée" % [_curse_label(card.type),_number(card.stats.curse_damage),_number(card.stats.curse_damage)]
		panel.get_node("Talents").text = "Talents communs : "+Shop.family_label(card.type)+"."
		var owned: bool = bank.shop_owned.has(card.id)
		var selected: bool = bank.shop_selected == card.id
		var upgraded: bool = profile.heroic_upgraded(faction,card.id)
		# États des recrues (v0.302, maquette de Codex d44c12ec) : un motif devant le statut dit pourquoi l'achat attend ; prix et choix
		# restent sur les boutons (v0.291). Le statut cède 32 px à son motif.
		var state: Dictionary = ShopMarks.card_state(profile,faction,card)
		var indent: float = ShopMarks.STATUS_INDENT if not state.status_tag.is_empty() else 0.0
		status_labels[index].text = state.status
		status_labels[index].position.x = ShopMarks.STATUS_AREA.position.x+indent;status_labels[index].size.x = ShopMarks.STATUS_AREA.size.x-indent
		status_marks[index].show_tag(state.status_tag,ShopMarks.status_mark_at(state.status_tag))
		status_labels[index].add_theme_color_override("font_color",BOOST_INK if upgraded and not profile.blocked else STATUS_INK)
		# Amélioration héroïque (v0.268) : une unité acquise s'améliore au prix de son achat, une fois l'Héroïque ouvert ; effet en Héroïque et en Mythique.
		var heroic_problem: String = profile.heroic_upgrade_error(faction,card.id) if owned else ""
		_show_identity(index,card)
		_show_stat_tiles(index,card)
		_show_effect_row(index,card,upgraded and not profile.blocked)
		_show_gates(index,card)
		buy_buttons[index].text = state.buy
		buy_buttons[index].disabled = not (heroic_problem if owned else profile.shop_error(faction,card.id)).is_empty()
		# Amélioration disponible : la carte montre elle-même les gains (77960339) ; la phrase reste lue par les aides d'accessibilité.
		var explained: String = ("+30 % à tous les dégâts de cette unité en Héroïque et en Mythique. " if owned and not upgraded else "")+(heroic_problem if owned else profile.shop_error(faction,card.id))
		buy_buttons[index].accessibility_description = explained
		buy_buttons[index].tooltip_text = "" if owned and heroic_problem.is_empty() else explained
		buy_marks[index].show_tag(state.buy_tag,ShopMarks.BUY_MARK_AT)
		select_buttons[index].text = "Option choisie" if selected else "Choisir pour la mission"
		select_buttons[index].disabled = profile.blocked or profile.shop_locked or not owned or selected
		select_marks[index].show_tag("choisie_24" if state.chosen else "",ShopMarks.CHOSEN_AT)
		if state.chosen: select_buttons[index].add_theme_color_override("font_disabled_color",ShopMarks.CHOSEN_INK)
		else: select_buttons[index].remove_theme_color_override("font_disabled_color")
	none_button.disabled = profile.blocked or profile.shop_locked or bank.shop_selected.is_empty()
	notice.text = profile.error if not profile.error.is_empty() else profile.shop_notice
	_refresh_page_bar()
	_refresh_choice_band()
	_update_preview()
func _turn_page(direction: int) -> void:
	if not visible or comparison_overlay.visible or profile == null: return
	page = clampi(page+direction,0,maxi(0,(all_cards.size()-1)/PAGE_SIZE));preview_button = null;refresh()
## Accès direct à une page (9983bb49) : ouvrir une page ne choisit et n'achète rien.
func _open_page(target: int) -> void:
	if not visible or comparison_overlay.visible or profile == null: return
	_turn_page(target-page)
func _buy(index: int) -> void:
	if not visible or comparison_overlay.visible or profile == null or index < 0 or index >= cards.size(): return
	if profile.data.banks[faction].shop_owned.has(cards[index].id): profile.buy_heroic_upgrade(faction,cards[index].id)
	else: profile.buy_shop_unit(faction,cards[index].id)
	preview_button = null # le solde simple revient après l'achat
	refresh()
func _select(index: int) -> void:
	if not visible or comparison_overlay.visible or profile == null or index < 0 or index >= cards.size(): return
	preview_button = null;profile.select_shop_unit(faction,cards[index].id);refresh()
func _none() -> void:
	if visible and not comparison_overlay.visible and profile != null: preview_button = null;profile.select_shop_unit(faction,"");refresh()
## Repères de la page (v0.324), construits à la première ouverture : une partie qui n'ouvre pas la boutique n'en paie pas le coût.
func _build_page_marks() -> void:
	if not page_buttons.is_empty(): return
	for panel in card_panels:
		panel.get_node("Stats").add_theme_color_override("font_color",Color.TRANSPARENT) # texte gardé pour l'accessibilité, remplacé à l'écran par les cadres
		_build_stat_tiles(panel)
		_build_identity(panel)
		var gates := Control.new();gates.name = "Gates";gates.mouse_filter = Control.MOUSE_FILTER_IGNORE;panel.add_child(gates);gate_layers.append(gates)
	_build_page_bar()
	_build_choice_band()
	_build_balance_preview()
	for node in page_buttons+[choice_band,balance_preview]: move_child(node,comparison_overlay.get_index()) # sous le comparatif
# ---------------------------------------------------------------- statistiques en trois cadres (7f03353b)
func _build_stat_tiles(panel: Panel) -> void:
	var layer := Control.new();layer.name = "StatTiles";layer.mouse_filter = Control.MOUSE_FILTER_IGNORE;panel.add_child(layer);stat_layers.append(layer)
	for column in range(3):
		var tile := Panel.new();tile.name = "Tile%d" % column;tile.position = STAT_ORIGIN+Vector2(column*STAT_STEP,0);tile.size = STAT_TILE;tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var style := StyleBoxFlat.new();style.bg_color = STAT_FILL;style.border_color = STAT_EDGE;style.set_border_width_all(1);style.set_corner_radius_all(4)
		tile.add_theme_stylebox_override("panel",style);layer.add_child(tile)
		var icon := TextureRect.new();icon.name = "Icon";icon.texture = STAT_ICONS[column];icon.position = Vector2(9,15);icon.mouse_filter = Control.MOUSE_FILTER_IGNORE;tile.add_child(icon)
		var caption: Label = label_at(tile,STAT_CAPTIONS[column],Rect2(33,2,140,19),13);caption.name = "Caption";caption.add_theme_color_override("font_color",STAT_CAPTION_INK)
		var value: Label = label_at(tile,"",Rect2(33,20,140,25),16);value.name = "Value";value.add_theme_color_override("font_color",STAT_PRICE_INK if column == 0 else STAT_VALUE_INK)
	var symbol := TextureRect.new();symbol.name = "DetailIcon";symbol.position = DETAIL_ICON_AT;symbol.mouse_filter = Control.MOUSE_FILTER_IGNORE;layer.add_child(symbol);detail_icons.append(symbol)
	effect_rows.append(null)
static func detail_tag(card: Dictionary) -> String:
	if card.stats.has("secondary_damage"): return ShopMarks.area_icons(card.family)[0]
	if float(card.stats.get("curse_damage",0.0)) > 0.0: return ShopMarks.curse_icon(card.type)
	return ""
func _show_stat_tiles(index: int, card: Dictionary) -> void:
	var values: Array[String] = ["%d or de combat" % card.stats.price,_number(card.stats.damage),_number(card.stats.interval)+" s"]
	for column in range(3): stat_layers[index].get_node("Tile%d/Value" % column).text = values[column]
	var tag: String = detail_tag(card)
	detail_icons[index].texture = load("res://assets/ui/icons/%s.png" % tag) if not tag.is_empty() else null
# ---------------------------------------------------------------- dégâts secondaires et améliorés (a82cae22)
## Une ligne sous les cadres pour les recrues à dégâts secondaires : mêmes colonnes avant et après l'amélioration. Une recrue améliorée garde ses
## dégâts du Normal et montre ceux de l'Héroïque et du Mythique dans une pastille.
func _show_effect_row(index: int, card: Dictionary, boosted: bool) -> void:
	if effect_rows[index] != null: stat_layers[index].remove_child(effect_rows[index]);effect_rows[index].queue_free()
	var row := Control.new();row.name = "Effects";row.mouse_filter = Control.MOUSE_FILTER_IGNORE;stat_layers[index].add_child(row);effect_rows[index] = row
	var cells: Array[String] = effect_cells(card)
	for column in range(cells.size()):
		_ink_line(row,cells[column],Vector2(EFFECT_COLUMNS[column].x,EFFECT_Y),EFFECT_COLUMNS[column].y,15 if column == 1 else 14,EFFECT_INK).name = ["Title","Base","Note"][column]
	if not boosted: return
	var gains: Array = ShopComparison.heroic_rows(card)
	for line in range(gains.size()): _boost_pill(row,line,gains[line][2])
## Libellé, dégâts de base et précision (cibles ou échéances) ; vide sans dégâts secondaires.
static func effect_cells(card: Dictionary) -> Array[String]:
	if card.stats.has("secondary_damage"):
		return ["Dégâts par rebond" if card.family == 3 else "Dégâts par voisin",_number(card.stats.secondary_damage),"%d %s" % [card.stats.secondary_cap,"autre cible max." if card.stats.secondary_cap == 1 else "autres cibles max."]]
	if float(card.stats.get("curse_damage",0.0)) > 0.0: return [_curse_label(card.type),_number(card.stats.curse_damage),"Après 1 s, puis après 2 s"]
	return []
func _boost_pill(parent: Control, line: int, value: String) -> void:
	var pill: Panel = ShopComparison.heroic_frame(PILL_AT[line],PILL);pill.name = "Pill%d" % line;parent.add_child(pill)
	var mark := ShopMarks.Mark.new();pill.add_child(mark);mark.show_tag("heroique_16",Vector2(5,4))
	_ink_line(pill,value,Vector2(25,1),50,15,Color("ebd0ff"))
	pill.tooltip_text = "Héroïque et Mythique · %s dégâts" % value
func _ink_line(parent: Control, text: String, at: Vector2, width: float, size: int, ink: Color) -> Label:
	var label: Label = label_at(parent,text,Rect2(at,Vector2(width,23)),size);label.add_theme_color_override("font_color",ink);return label
# ---------------------------------------------------------------- rôle et famille de talents
func _build_identity(panel: Panel) -> void:
	var role: Label = panel.get_node("Role");role.position = ROLE_AREA.position;role.size = ROLE_AREA.size;role.add_theme_color_override("font_color",CARD_INK)
	var icon := TextureRect.new();icon.name = "RoleIcon";icon.mouse_filter = Control.MOUSE_FILTER_IGNORE;panel.add_child(icon);role_icons.append(icon)
	panel.get_node("Talents").add_theme_color_override("font_color",Color.TRANSPARENT) # la phrase complète reste lue par les aides d'accessibilité
	# Ce que la recrue apporte à l'armée : ses exemplaires, en doré, s'ajoutent à ceux de l'unité de base (décision du porteur, 2 janvier 2027).
	_ink_line(panel,ShopComparison.SAME_TREE,Vector2(24,340),208,15,Color("b8d2c4")).name = "TreeCaption"
	var tiles: Array = []
	for copy in range(2*Model.MAX_COPIES):
		var added: bool = copy >= Model.MAX_COPIES
		var frame: Panel = ShopComparison.copy_frame(Vector2(236+41*copy+(22 if added else 0),333),Vector2(38,38),added)
		frame.name = "Copy%d" % copy;panel.add_child(frame);tiles.append(frame.get_child(0))
	tree_tiles.append(tiles)
	var plus: Label = _ink_line(panel,"+",Vector2(315,338),24,20,Color(ShopComparison.COPY_INKS[true][1]));plus.name = "TreePlus";plus.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_ink_line(panel,"%d max. de chaque" % Model.MAX_COPIES,Vector2(434,340),150,15,CARD_INK).name = "TreeLimit"
func _show_identity(index: int, card: Dictionary) -> void:
	var tag: String = ShopComparison.ROLE_TAGS[card.type-6]
	var width: int = 16 if tag.begins_with("si_") else 24
	role_icons[index].texture = load("res://assets/ui/icons/%s_%d.png" % [tag,width]);role_icons[index].size = Vector2.ONE*width;role_icons[index].position = ROLE_CENTRE-Vector2.ONE*width*0.5
	card_panels[index].get_node("Role").text = CARD_ROLE_TITLES.get(card.type,ShopComparison.ROLE_TITLES.get(card.type,card.role))
	for copy in range(tree_tiles[index].size()): Portraits.show_unit(tree_tiles[index][copy],card.family if copy < Model.MAX_COPIES else card.type)
# ---------------------------------------------------------------- conditions de déblocage (2d6379e6)
## Conditions encore à remplir : missions réussies de la faction puis PO manquantes pour une recrue à acheter, Héroïque à ouvrir puis PO manquantes
## pour une recrue acquise encore améliorable (b88defd7). Vide pour un profil bloqué ou une amélioration acquise : le statut garde alors sa place.
func gate_conditions(card: Dictionary) -> Array:
	var bank: Dictionary = profile.data.banks[faction]
	if profile.blocked or profile.heroic_upgraded(faction,card.id): return []
	var result: Array = []
	if bank.shop_owned.has(card.id):
		var normal: int = int(profile.campaign_status(faction).first_hundred)
		if not ShopMarks.Catalogue.difficulty_open(ShopMarks.Catalogue.HEROIC,profile.campaign_statuses(faction)):
			result.append(["heroique_16","Normal · %d / %d missions" % [normal,ShopMarks.Catalogue.INFINITE_REQUIREMENT],normal,ShopMarks.Catalogue.INFINITE_REQUIREMENT,GATE_HEROIC_INK])
	var wins: int = int(profile.campaign_status(faction).completed)
	var needed: int = int(card.get("unlock_missions",0))
	if not bank.shop_owned.has(card.id) and wins < needed: result.append([ShopMarks.LOCK,"%d / %d missions réussies" % [wins,needed],wins,needed,GATE_MISSION_INK])
	var missing: int = int(card.po)-int(bank.resource)
	if missing > 0: result.append(["po_16","Il manque %d PO" % missing,int(bank.resource),int(card.po),GATE_PO_INK])
	return result
func _show_gates(index: int, card: Dictionary) -> void:
	var layer: Control = gate_layers[index]
	for child in layer.get_children(): layer.remove_child(child);child.queue_free()
	var conditions: Array = gate_conditions(card)
	# Une recrue acquise à qui il manque une seule condition garde « Débloquée définitivement » à gauche, la jauge à droite.
	var kept: int = int(conditions.size() == 1 and profile.data.banks[faction].shop_owned.has(card.id))
	var status_shown: bool = conditions.is_empty() or kept == 1
	status_labels[index].visible = status_shown;status_marks[index].visible = status_shown and not status_marks[index].tag.is_empty()
	for slot in range(kept,kept+conditions.size()):
		var condition: Array = conditions[slot-kept];var x: float = GATE_X[slot]
		var mark := ShopMarks.Mark.new();mark.name = "Mark%d" % slot;layer.add_child(mark);mark.show_tag(condition[0],Vector2(x,GATE_ICON_Y))
		var text: Label = label_at(layer,condition[1],Rect2(x+24,GATE_TEXT_Y,236,24),15);text.name = "Text%d" % slot;text.add_theme_color_override("font_color",condition[4])
		for width in [int(GATE_BAR.x),mini(int(GATE_BAR.x)-1,roundi(GATE_BAR.x*float(condition[2])/float(condition[3])))]:
			if width <= 0: continue
			var bar := ColorRect.new();bar.name = ("Track%d" if width == int(GATE_BAR.x) else "Fill%d") % slot;bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
			bar.position = Vector2(x,GATE_BAR_Y);bar.size = Vector2(width,GATE_BAR.y);bar.color = GATE_TRACK if width == int(GATE_BAR.x) else condition[4];layer.add_child(bar)
# ---------------------------------------------------------------- solde après achat (5a660c50)
func _build_balance_preview() -> void:
	balance_preview = Panel.new();balance_preview.name = "BalancePreview";balance_preview.position = PREVIEW_AREA.position;balance_preview.size = PREVIEW_AREA.size
	balance_preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new();style.bg_color = PREVIEW_FILL;style.border_color = PREVIEW_EDGE;style.set_border_width_all(1);style.set_corner_radius_all(7)
	balance_preview.add_theme_stylebox_override("panel",style);add_child(balance_preview)
	var portrait := Portraits.Portrait.new(Rect2(12,19,42,44));portrait.name = "Portrait";balance_preview.add_child(portrait)
	for item in [["UnitName",66,8,408,16,"eee7d2"],["BalanceCaption",66,32,175,13,"b0c9b9"],["AfterCaption",275,32,190,13,"b0c9b9"],["Balance",66,49,175,18,"efcf87"],["Arrow",241,47,30,19,"acc8b6"],["After",275,49,198,18,"f5db9f"]]:
		var label: Label = label_at(balance_preview,"",Rect2(item[1],item[2],item[3],28),item[4]);label.name = item[0];label.add_theme_color_override("font_color",Color(item[5]))
	balance_preview.get_node("BalanceCaption").text = "Solde";balance_preview.get_node("Arrow").text = "→"
	balance_preview.hide()
## Un seul aperçu à la fois, celui de la dernière action : solde après achat, renfort envisagé ou retrait. Un bouton inactif ne change rien.
func preview_buttons() -> Array: return buy_buttons+select_buttons+[none_button]
func _preview(button: Button) -> void:
	if button.disabled: return
	preview_button = button;_update_preview()
## En quittant un bouton, l'autre dispositif reprend la main : le focus quand la souris part, le survol quand le focus part.
func _preview_fallback(button: Button, from_mouse: bool) -> void:
	if preview_button != button: return
	preview_button = null
	for other in preview_buttons():
		if not other.disabled and (other.has_focus() if from_mouse else other.is_hovered()): preview_button = other
	_update_preview()
## Bouton dont l'effet se montre maintenant, ou null : rien sous le comparatif, ni pour un profil bloqué ou un bouton devenu inactif.
func previewed_button() -> Button:
	if preview_button == null or profile == null or not visible or comparison_overlay.visible or profile.blocked: return null
	return preview_button if preview_button.visible and not preview_button.disabled else null
func _update_preview() -> void:
	if balance_preview == null: return
	_clear_heroic_gain();_clear_slot()
	var button: Button = previewed_button()
	var index: int = buy_buttons.find(button) if button != null else -1
	balance_preview.visible = index >= 0;balance.visible = index < 0
	if button == null: return
	if index < 0: _show_slot(select_buttons.find(button));return
	var card: Dictionary = cards[index]
	var bank: Dictionary = profile.data.banks[faction]
	if bank.shop_owned.has(card.id): _show_heroic_gain(index,card)
	Portraits.show_unit(balance_preview.get_node("Portrait"),card.type)
	balance_preview.get_node("UnitName").text = card.name
	balance_preview.get_node("AfterCaption").text = "Après amélioration" if bank.shop_owned.has(card.id) else "Après achat"
	balance_preview.get_node("Balance").text = "%d PO" % int(bank.resource)
	balance_preview.get_node("After").text = "%d PO" % (int(bank.resource)-int(card.po))
# ---------------------------------------------------------------- gains avant l'achat héroïque (77960339)
## Remplace sur la carte les dégâts par « avant → après » et le statut par les difficultés concernées ; les dégâts secondaires reçoivent leur pastille.
func _show_heroic_gain(index: int, card: Dictionary) -> void:
	var rows: Array = ShopComparison.heroic_rows(card)
	heroic_index = index
	heroic_layer = Control.new();heroic_layer.name = "HeroicGain";heroic_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE;card_panels[index].add_child(heroic_layer)
	status_marks[index].hide();status_labels[index].hide();stat_layers[index].get_node("Tile1").hide()
	var tile: Panel = ShopComparison.heroic_frame(STAT_ORIGIN+Vector2(STAT_STEP,0),STAT_TILE);tile.name = "Tile";tile.mouse_filter = Control.MOUSE_FILTER_IGNORE;heroic_layer.add_child(tile)
	var icon := ShopMarks.Mark.new();tile.add_child(icon);icon.show_tag("degats_16",Vector2(9,15))
	_heroic_text(tile,STAT_CAPTIONS[1],Vector2(33,0),140,13,"dbc1ef")
	_heroic_text(tile,"%s  →  %s" % [rows[0][1],rows[0][2]],Vector2(33,19),140,16,"f6e5ff")
	if rows.size() > 1: _boost_pill(heroic_layer,1,rows[1][2]) # les valeurs de base gardent leurs colonnes
	var mark := ShopMarks.Mark.new();heroic_layer.add_child(mark);mark.show_tag("heroique_16",Vector2(29,398))
	_heroic_text(heroic_layer,"Héroïque et Mythique   ·   +%d %% de dégâts" % roundi(100*Model.HEROIC_UPGRADE_BONUS),Vector2(56,394),500,16,"e6c6ff")
func _heroic_text(parent: Control, text: String, at: Vector2, width: float, size: int, ink: String) -> void:
	var label: Label = label_at(parent,text,Rect2(at,Vector2(width,23)),size);label.add_theme_color_override("font_color",Color(ink));label.mouse_filter = Control.MOUSE_FILTER_IGNORE
## Rend la carte à ses valeurs. Appelé avant tout remplissage des cartes : une autre recrue peut occuper la place.
func _clear_heroic_gain() -> void:
	if heroic_index < 0: return
	var panel: Node = heroic_layer.get_parent()
	if panel != null: panel.remove_child(heroic_layer)
	heroic_layer.queue_free();heroic_layer = null
	status_marks[heroic_index].visible = not status_marks[heroic_index].tag.is_empty();status_labels[heroic_index].show()
	stat_layers[heroic_index].get_node("Tile1").show()
	heroic_index = -1
# ---------------------------------------------------------------- accès direct aux pages (9983bb49) et coche du choix (867bd4aa)
func _build_page_bar() -> void:
	page_label.hide() # le numéro de page reste lu par les infobulles des paires
	for item in [[none_button,32,148,"Sans renfort"],[previous_button,188,40,"◀"],[next_button,1050,40,"▶"],[back_button,1098,150,"Retour · Échap"]]:
		var button: Button = item[0]
		button.accessibility_name = button.text;button.tooltip_text = button.text
		button.text = item[3];button.position.x = item[1];button.size.x = item[2]
	none_button.tooltip_text = "Sans unité supplémentaire : retire la quatrième recrue de la mission"
	previous_button.tooltip_text = "Pages précédentes";next_button.tooltip_text = "Pages suivantes"
	for slot in range(10):
		var button: Button = button_at("",Rect2(Vector2(PAGE_X+slot*PAGE_STEP,PAGE_Y),PAGE_BUTTON),_open_page.bind(slot));button.name = "Page%d" % (slot+1)
		for side in range(2):
			var tile := Portraits.Portrait.new(Rect2(2+37*side,3,36,42),false);tile.name = "Portrait%d" % side;button.add_child(tile)
		page_buttons.append(button)
	chosen_check = ChosenCheck.new();chosen_check.hide()
## La coche détachée de tout bouton n'appartient à aucun arbre : la libérer avec la boutique (signalé par Codex le 14 décembre 2026).
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE and chosen_check != null and is_instance_valid(chosen_check) and chosen_check.get_parent() == null: chosen_check.free()
func _refresh_page_bar() -> void:
	var chosen: int = profile.selected_shop_type(faction)
	var chosen_slot: int = -1
	if chosen_check.get_parent() != null: chosen_check.get_parent().remove_child(chosen_check)
	chosen_check.hide()
	for slot in range(page_buttons.size()):
		var button: Button = page_buttons[slot]
		var pair: Array[Dictionary] = all_cards.slice(slot*PAGE_SIZE,slot*PAGE_SIZE+PAGE_SIZE)
		button.visible = not pair.is_empty()
		if pair.is_empty(): continue
		var active: bool = slot == page
		for state in ["normal","hover","focus","pressed"]:
			var style := StyleBoxFlat.new();style.set_corner_radius_all(5)
			style.set_border_width_all(2 if active or state == "focus" else 1)
			style.bg_color = PAGE_ACTIVE_FILL if active else PAGE_FILL
			style.border_color = PAGE_ACTIVE_EDGE if active else PAGE_FOCUS_EDGE if state != "normal" else PAGE_EDGE
			button.add_theme_stylebox_override(state,style)
		button.position.y = PAGE_RAISED_Y if active else PAGE_Y
		var names: Array[String] = []
		for side in range(2):
			var tile: Control = button.get_node("Portrait%d" % side)
			tile.visible = side < pair.size()
			if side >= pair.size(): continue
			Portraits.show_unit(tile,pair[side].type);tile.modulate.a = 1.0 if active else PAGE_IDLE_ALPHA
			names.append(pair[side].name)
			if pair[side].type == chosen:
				chosen_slot = slot;chosen_check.position = Vector2(20+37*side,45);button.add_child(chosen_check);chosen_check.show()
		var pages: int = ceili(float(all_cards.size())/PAGE_SIZE)
		button.tooltip_text = "Page %d / %d · %s" % [slot+1,pages," et ".join(names)]+(" · Option choisie" if slot == chosen_slot else "")
		button.accessibility_name = button.tooltip_text
# ---------------------------------------------------------------- bandeau de la quatrième recrue (4594c35c)
func _build_choice_band() -> void:
	choice_note.add_theme_color_override("font_color",Color.TRANSPARENT) # texte d'avant gardé pour l'accessibilité
	choice_band = Control.new();choice_band.name = "ChoiceBand";choice_band.mouse_filter = Control.MOUSE_FILTER_IGNORE;add_child(choice_band)
	for slot in range(4):
		var tile := Portraits.Portrait.new(Rect2(CHOICE_ORIGIN+Vector2(slot*CHOICE_STEP,0),CHOICE_TILE));tile.name = "Choice%d" % slot;choice_band.add_child(tile);choice_tiles.append(tile)
	choice_mark = MenuMarks.ChoiceMark.new();choice_mark.size = CHOICE_TILE;choice_tiles[3].add_child(choice_mark)
	choice_name = label_at(choice_band,"",Rect2(230,115,800,26),17);choice_name.name = "ChoiceName";choice_name.add_theme_color_override("font_color",CHOICE_NAME_INK)
	choice_hint = label_at(choice_band,"Choix fixe pendant la mission",Rect2(230,141,800,22),14);choice_hint.name = "ChoiceHint";choice_hint.add_theme_color_override("font_color",CHOICE_HINT_INK)
## État de la quatrième case : profil bloqué, case libre, amélioration acquise, sinon coche.
func choice_state() -> String:
	if profile.blocked: return "blocked"
	if profile.selected_shop_type(faction) < 0: return "empty"
	return "boosted" if profile.heroic_upgraded(faction,profile.data.banks[faction].shop_selected) else "chosen"
func _refresh_choice_band() -> void:
	var chosen: int = profile.selected_shop_type(faction)
	for slot in range(4):
		Portraits.show_unit(choice_tiles[slot],faction*3+slot if slot < 3 else chosen)
	var state: String = choice_state()
	choice_tiles[3].framed = chosen >= 0;choice_tiles[3].queue_redraw()
	choice_mark.show_state(state)
	choice_name.text = "Progression indisponible" if state == "blocked" else "Aucune recrue supplémentaire" if state == "empty" else Shop.card(profile.data.banks[faction].shop_selected).name
	choice_hint.visible = state != "blocked"
# ---------------------------------------------------------------- renfort envisagé ou retrait, avant le clic
## À droite de la quatrième case, qui garde le choix enregistré et sa coche : flèche et recrue envisagée, ou case libre. `index` vaut −1 pour le retrait.
func _show_slot(index: int) -> void:
	slot_layer = Control.new();slot_layer.name = "SlotPreview";slot_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE;choice_band.add_child(slot_layer)
	choice_name.hide();choice_hint.hide()
	_ink_line(slot_layer,"→",Vector2(223,126),37,24,SLOT_INK)
	var tile := Portraits.Portrait.new(Rect2(255,117,42,44));tile.name = "SlotTile";slot_layer.add_child(tile)
	if index >= 0: Portraits.show_unit(tile,cards[index].type)
	else: _ink_line(slot_layer,"+",Vector2(268,126),27,22,Color("bccebf"))
	_ink_line(slot_layer,cards[index].name if index >= 0 else "Sans renfort",Vector2(312,115),560,17,SLOT_INK)
	_ink_line(slot_layer,"Aperçu du retrait" if index < 0 else "Aperçu du renfort" if choice_state() == "empty" else "Aperçu du remplacement",Vector2(312,140),410,14,Color("b9d1c5"))
func _clear_slot() -> void:
	if slot_layer == null: return
	choice_band.remove_child(slot_layer);slot_layer.queue_free();slot_layer = null
	choice_name.show();choice_hint.visible = choice_state() != "blocked"
func close() -> void:
	var was_visible: bool = visible;_close_comparison();hide()
	if was_visible: closed.emit()
## Flèches gauche et droite : fiche voisine du comparatif, avant que le focus ne les utilise.
func _input(event: InputEvent) -> void:
	if visible and comparison_overlay != null and comparison_overlay.visible and event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_LEFT,KEY_RIGHT]:
		_step_comparison(1 if event.keycode == KEY_RIGHT else -1)
		get_viewport().set_input_as_handled()
func _unhandled_key_input(event: InputEvent) -> void:
	if visible and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		if comparison_overlay.visible: _close_comparison()
		else: close()
		get_viewport().set_input_as_handled()
