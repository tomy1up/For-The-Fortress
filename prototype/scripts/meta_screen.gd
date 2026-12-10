extends ColorRect
const Talents = preload("res://scripts/meta_talents.gd")
const Expanded = Talents.Linked
const Portraits = preload("res://scripts/portraits.gd")
const TalentMarks = preload("res://scripts/talent_marks.gd")
const TREE_ROLES: Array = [["Forteresse et portée","Tirs à distance","Magie et explosions"],["Haches et rebonds","Malédictions","Explosifs"]]
signal closed

class TalentButton extends Button:
	var glyph: int = 0
	var accent: Color = Color.WHITE
	var lit: bool = false
	var rank_text: String = ""
	var state: String = "locked"
	var major: bool = false
	var highlighted: bool = false
	## Nœud dessiné en liste (rendue par `TalentMarks.paint`, lue par les tests) : rang, pictogramme du lot 5A à sa taille native (v0.301,
	## maquette de Codex 89b89949, au lieu des glyphes tracés), étoile du talent majeur, pastille d'état et coins de la sélection.
	func plan() -> Array:
		var font: Font = get_theme_font("font")
		var steps: Array = [["transform",Vector2.ZERO,0.0,TalentMarks.BUTTON_SCALE]]
		var width: float = font.get_string_size(rank_text,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x
		steps.append(["text",font,Vector2((52-width)/2,48),rank_text,15,Color("efdfae")])
		if TalentMarks.EFFECT_ICONS.has(glyph):
			steps.append(["transform",Vector2.ZERO,0.0,Vector2.ONE])
			steps.append(["texture",TalentMarks.EFFECT_ICONS[glyph],TalentMarks.ICON_AT,Color(1,1,1,TalentMarks.icon_strength(lit,state))])
			steps.append(["transform",Vector2.ZERO,0.0,TalentMarks.BUTTON_SCALE])
		if major:
			var star := Vector2(9,9)
			steps.append(["polygon",PackedVector2Array([star+Vector2(0,-6),star+Vector2(2,-2),star+Vector2(6,0),star+Vector2(2,2),star+Vector2(0,6),star+Vector2(-2,2),star+Vector2(-6,0),star+Vector2(-2,-2)]),Color("f0d38b") if lit else Color("84734e")])
		var badge := Vector2(44,8)
		var color: Color = Color("a9d48a") if state == "available" else Color("e5c779") if state in ["maximum","unfunded","capped"] else Color("9ba89f")
		steps.append(["circle",badge,8.0,Color("101b16"),true,-1.0,false]);steps.append(["arc",badge,8.0,0.0,TAU,24,color,1.0,true])
		if state in ["locked","blocked","prerequisite"]:
			steps.append(["arc",badge+Vector2(0,-1),3.0,PI,TAU,10,color,1.5,true])
			steps.append(["rect",Rect2(badge+Vector2(-4,-1),Vector2(8,6)),color,false,1.5])
		else:
			var symbol: String = {"available":"+","maximum":"✓","exclusive":"×","unfunded":"!","capped":"!"}.get(state,"?")
			var symbol_width: float = font.get_string_size(symbol,HORIZONTAL_ALIGNMENT_LEFT,-1,13).x
			steps.append(["text",font,badge+Vector2(-symbol_width/2,4),symbol,13,color])
		if highlighted:
			for pair in [[Vector2(-3,-3),Vector2(1,1)],[Vector2(55,-3),Vector2(-1,1)],[Vector2(55,55),Vector2(-1,-1)],[Vector2(-3,55),Vector2(1,-1)]]:
				steps.append(["line",pair[0],pair[0]+Vector2(pair[1].x*7,0),Color("f0e6bf"),2.0,true])
				steps.append(["line",pair[0],pair[0]+Vector2(0,pair[1].y*7),Color("f0e6bf"),2.0,true])
		return steps
	func _draw() -> void:
		TalentMarks.paint(self,plan())

class TreeBoard extends Control:
	var tree: int = 0
	var ranks: Array = []
	var accent: Color
	var opened: Array[bool] = [true,false,false,false,false,false,false]
	var progress: Array[int] = [0,0,0,0,0,0,0]
	func _draw() -> void:
		var box := StyleBoxFlat.new();box.bg_color = accent.darkened(0.83);box.border_color = accent.darkened(0.5)
		box.set_border_width_all(1);box.set_corner_radius_all(8);draw_style_box(box,Rect2(Vector2.ZERO,size))

class TreeTracks extends Control:
	var board: TreeBoard
	static func button_position(index: int) -> Vector2:
		var cell: Vector2i = Expanded.layout(index)
		return Vector2(47+78*cell.x,6+48*cell.y)
	static func link_route(child: int) -> PackedVector2Array:
		var parent: int = Expanded.parent_index(child)
		if parent < 0: return PackedVector2Array()
		var start: Vector2 = button_position(parent)+Vector2(21,42)
		var end: Vector2 = button_position(child)+Vector2(21,-2)
		return PackedVector2Array([start,end])

	func _draw() -> void:
		if board.ranks.size() != Expanded.NODE_COUNT: return
		# Le palier 20 partage deux rangées, reliées par une accolade de lecture.
		var bracket := PackedVector2Array([Vector2(36,198),Vector2(30,198),Vector2(30,282),Vector2(36,282)])
		draw_polyline(bracket,Color("536159"),1,true)
		for local in Expanded.PARENTS:
			var child: int = Expanded.index_for(board.tree,local)
			var route: PackedVector2Array = link_route(child)
			var end: Vector2 = route[-1]
			var ink: Color = Color("dab868") if Expanded.parent_complete(board.ranks,child) else Color("536159")
			draw_polyline(route,ink,2,true)
			draw_colored_polygon(PackedVector2Array([end+Vector2(0,1),end+Vector2(-4,-4),end+Vector2(4,-4)]),ink)

var profile: RefCounted
var faction: int = 0
var heading: Label
var balance: Label
var notice: Label
var buy: Button
var xp_label: Label
var xp_bar: ProgressBar
var reset_button: Button
var names: Array[Label] = []
var nodes: Array[Button] = []
var descriptions: Array[Label] = [] # Noms courts ; les effets sont dans l'encart de lecture.
var boards: Array[Control] = []
var scrollers: Array[ScrollContainer] = []
var tracks: Array[Control] = []
var point_labels: Array[Label] = []
var tier_labels: Array[Label] = []
var detail_title: Label
var detail_text: Label
var detail_portraits: Array[Control] = [] # familles concernées, ou forteresse (v0.292)
var next_rank: Control = null # bandeau du prochain rang (v0.320), à la place du texte de la fiche
var inspected: int = 0
var confirm: ConfirmationDialog
var reset_quote: Dictionary = {}
## Repères de la v0.301 (maquettes de Codex) : en-tête (ddb37627), jauge du prochain palier par arbre (cb24e403), prérequis du talent consulté
## (8f820d37), contenu et voile de la confirmation de réinitialisation (1ed8b98f).
var header: Control
var tier_chips: Array[Control] = []
var prerequisites: Array[Control] = []
var reset_sheet: Control
var shield: ColorRect

func label_at(parent: Control, text: String, rect: Rect2, font_size: int = 16) -> Label:
	var label := Label.new();label.text = text;label.position = rect.position;label.size = rect.size
	label.add_theme_font_size_override("font_size",font_size);label.add_theme_color_override("font_color",Color("e0dbbf"))
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART;parent.add_child(label);return label

func style_for(button: Button, background: Color, border: Color) -> void:
	var style := StyleBoxFlat.new();style.bg_color = background;style.border_color = border
	style.set_border_width_all(2);style.set_corner_radius_all(5)
	button.add_theme_stylebox_override("normal",style)
	button.add_theme_stylebox_override("hover",style)
	var focus: StyleBoxFlat = style.duplicate();focus.border_color = Color("f2dc9a")
	button.add_theme_stylebox_override("focus",focus)

func button_at(parent: Control, text: String, rect: Rect2, action: Callable) -> Button:
	var button := Button.new();button.text = text;button.position = rect.position;button.size = rect.size
	button.add_theme_font_size_override("font_size",15);button.pressed.connect(action)
	style_for(button,Color("1c3a30"),Color("74866b"));parent.add_child(button);return button

func _ready() -> void:
	color = Color("080f0c");set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	heading = label_at(self,"Talents",Rect2(32,18,900,40),28)
	balance = label_at(self,"",Rect2(32,66,890,32),16)
	buy = button_at(self,"",Rect2(940,58,308,42),_buy)
	buy.hide();buy.disabled = true
	xp_label = label_at(self,"",Rect2(940,58,308,25),14)
	xp_bar = ProgressBar.new();xp_bar.position = Vector2(940,88);xp_bar.size = Vector2(308,10)
	xp_bar.show_percentage = false;add_child(xp_bar)
	for part in ["background","fill"]:
		var xp_style := StyleBoxFlat.new();xp_style.bg_color = Color("8aa4ba") if part == "fill" else Color("1c302a")
		xp_style.set_corner_radius_all(4);xp_style.set_content_margin_all(0)
		xp_bar.add_theme_stylebox_override(part,xp_style)
	heading.position.x = TalentMarks.HEADING_X # l'emblème de la faction précède le titre
	header = TalentMarks.Header.new();add_child(header)
	var help := label_at(self,"Survol ou clavier : lire un talent · + Rang disponible · ✓ Rang maximum · ★ Talent majeur",Rect2(32,112,1216,30),14)
	help.tooltip_text = "Cadenas : palier ou parent à terminer. Croix : autre spécialité choisie.\nFlèche grise : parent à terminer ; dorée : prérequis rempli.\nLa description du talent indique la condition exacte."
	help.mouse_filter = Control.MOUSE_FILTER_STOP
	nodes.resize(Expanded.NODE_COUNT);descriptions.resize(Expanded.NODE_COUNT)
	for tree in range(3):
		var board := TreeBoard.new();board.position = Vector2(32+416*tree,144);board.size = Vector2(384,468)
		board.tree = tree;board.mouse_filter = Control.MOUSE_FILTER_IGNORE;board.accent = Color("638c86");add_child(board);boards.append(board)
		names.append(label_at(board,"",Rect2(40,12,328,32),22))
		point_labels.append(label_at(board,"",Rect2(40,48,328,24),14))
		var scroll := ScrollContainer.new();scroll.position = Vector2(0,80);scroll.size = Vector2(384,388)
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED;scroll.follow_focus = true
		board.add_child(scroll);scrollers.append(scroll)
		var content := TreeTracks.new();content.board = board;content.custom_minimum_size = Vector2(368,388)
		content.mouse_filter = Control.MOUSE_FILTER_IGNORE;scroll.add_child(content);tracks.append(content)
		for row in range(7): tier_labels.append(label_at(content,"",Rect2(2,15+48*Expanded.TIER_VISUAL_ROWS[row]+(24 if row == 4 else 0),34,20),11))
		for local in range(21):
			var index: int = Expanded.index_for(tree,local)
			var pos: Vector2 = TreeTracks.button_position(index)
			var button := TalentButton.new();button.position = pos;button.size = Vector2(42,42)
			button.add_theme_font_size_override("font_size",14)
			button.pressed.connect(_allocate.bind(index));button.mouse_entered.connect(_inspect.bind(index));button.focus_entered.connect(_inspect.bind(index))
			content.add_child(button);nodes[index] = button
			var label: Label = label_at(content,"",Rect2(pos+Vector2(-22,58),Vector2(96,44)),12)
			label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER;label.mouse_filter = Control.MOUSE_FILTER_STOP
			label.mouse_entered.connect(_inspect.bind(index));label.hide();descriptions[index] = label
		var chip := TalentMarks.TierChip.new();chip.hide();content.add_child(chip);tier_chips.append(chip)
		var mark := TalentMarks.Prerequisite.new();content.add_child(mark);prerequisites.append(mark)
	var info := Panel.new();info.position = Vector2(32,616);info.size = Vector2(1216,110);add_child(info)
	var box := StyleBoxFlat.new();box.bg_color = Color("132820");box.set_corner_radius_all(6);info.add_theme_stylebox_override("panel",box)
	detail_title = label_at(info,"",Rect2(16,4,1184,26),18)
	detail_text = label_at(info,"",Rect2(16,32,1184,72),14)
	detail_text.add_theme_constant_override("line_spacing",1)
	for index in range(4): # forteresse et trois familles au plus
		var portrait := Portraits.Portrait.new(Rect2(0,30,60,70),false);info.add_child(portrait);detail_portraits.append(portrait)
		portrait.mouse_filter = Control.MOUSE_FILTER_STOP
	reset_button = button_at(self,"",Rect2(32,730,320,42),_request_reset)
	button_at(self,"Retour · Échap",Rect2(940,730,308,42),close)
	notice = label_at(self,"",Rect2(370,730,550,58),12)
	confirm = ConfirmationDialog.new();confirm.title = "Réinitialiser les talents"
	confirm.ok_button_text = TalentMarks.RESET_OK;confirm.cancel_button_text = "Annuler"
	confirm.confirmed.connect(_reset);confirm.canceled.connect(_cancel_reset);add_child(confirm);_style_confirm()
	# Le texte d'origine reste, transparent ; la fiche illustrée prend sa place dans la zone intérieure de la fenêtre.
	confirm.get_label().self_modulate.a = 0.0
	reset_sheet = TalentMarks.ResetSheet.new();confirm.add_child(reset_sheet)
	shield = ColorRect.new();shield.color = Color(TalentMarks.SHIELD);shield.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shield.mouse_filter = Control.MOUSE_FILTER_IGNORE;shield.hide();add_child(shield)
	confirm.visibility_changed.connect(func() -> void: shield.visible = confirm.visible)
	hide()

## Fenêtre de réinitialisation aux couleurs du jeu (v0.292), au lieu de la fenêtre grise du moteur.
func _style_confirm() -> void:
	var body := StyleBoxFlat.new();body.bg_color = Color("122a21");body.set_content_margin_all(20)
	confirm.add_theme_stylebox_override("panel",body)
	for state in ["embedded_border","embedded_unfocused_border"]:
		var border := StyleBoxFlat.new();border.bg_color = Color("1b3b30");border.border_color = Color("a58b55");border.set_border_width_all(1);border.set_corner_radius_all(8)
		border.expand_margin_left = 8;border.expand_margin_right = 8;border.expand_margin_bottom = 8;border.expand_margin_top = 36
		confirm.add_theme_stylebox_override(state,border)
	confirm.add_theme_color_override("title_color",Color("e0dbbf"));confirm.add_theme_font_size_override("title_font_size",18)
	for icon in ["close","close_pressed"]: confirm.add_theme_icon_override(icon,ImageTexture.new())
	confirm.get_label().add_theme_font_size_override("font_size",16);confirm.get_label().add_theme_color_override("font_color",Color("d9e4d7"))
	for button in [confirm.get_ok_button(),confirm.get_cancel_button()]:
		button.add_theme_font_size_override("font_size",15);button.custom_minimum_size = Vector2(230,40)
		for state in ["normal","hover","pressed","focus"]:
			var box := StyleBoxFlat.new();box.bg_color = Color("28493d") if state in ["hover","pressed"] else Color("1c3a30")
			box.border_color = Color("f2dc9a") if state in ["hover","focus"] else Color("74866b");box.set_border_width_all(2 if state == "focus" else 1);box.set_corner_radius_all(5)
			box.content_margin_left = 20;box.content_margin_right = 20;box.content_margin_top = 9;box.content_margin_bottom = 9
			if state == "focus": box.bg_color = Color.TRANSPARENT
			button.add_theme_stylebox_override(state,box)

func open(for_profile: RefCounted, for_faction: int) -> void:
	if for_profile == null or for_faction not in [0,1]: return
	_cancel_reset()
	profile = for_profile;faction = for_faction;inspected = 0
	for scroll in scrollers: scroll.scroll_vertical = 0
	refresh();show();nodes[0].grab_focus()

func close() -> void:
	var was_visible: bool = visible
	_cancel_reset();hide()
	if was_visible: closed.emit()

func _unhandled_key_input(event: InputEvent) -> void:
	if visible and event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		close();get_viewport().set_input_as_handled()

func _current_ranks() -> Array:
	return Expanded.normalize(profile.data.banks[faction].ranks) if profile != null else []

func refresh() -> void:
	var bank: Dictionary = profile.data.banks[faction]
	var ranks: Array = _current_ranks()
	if ranks.is_empty():
		notice.text = "Configuration de talents à vérifier.";buy.disabled = true;reset_button.disabled = true
		return
	var camp: String = "Alliance" if faction == 0 else "Horde"
	heading.text = "Talents · "+camp
	var free: int = maxi(0,mini(int(bank.points),Expanded.MAX_POINTS)-Expanded.spent(ranks))
	var available_text: String = "Progression à vérifier" if profile.blocked else "Aucun point à placer" if free == 0 else "%d point%s à placer" % [free,"s" if free > 1 else ""]
	balance.text = "%s · %d/51 débloqués · %d XP" % [available_text,bank.points,bank.get("xp",0)]
	if profile.blocked: balance.text = "Progression à vérifier · Points et XP indisponibles"
	balance.add_theme_color_override("font_color",Color("e5c779") if free > 0 and not profile.blocked else Color("e0dbbf"))
	balance.tooltip_text = "51 points maximum à répartir entre les trois arbres de cette faction. Un point augmente un rang de talent.\nPO %s : %d, utilisables dans la boutique de cette faction ; elles ne servent pas à acheter des talents." % [camp,bank.resource]
	if profile.blocked: balance.tooltip_text = "Progression indisponible. Vérifiez la sauvegarde avant de modifier les talents."
	var experience: Dictionary = profile.Experience.progress(int(bank.get("xp",0)))
	var at_cap: bool = bank.points >= Expanded.MAX_POINTS
	var lower_xp: int = profile.Experience.xp_for_points(mini(int(bank.points),Expanded.MAX_POINTS))
	var next_xp: int = 0 if at_cap else profile.Experience.xp_for_points(int(bank.points)+1)
	xp_label.text = "51 points de talent débloqués" if at_cap else "Prochain point : encore %d XP" % maxi(0,next_xp-experience.xp)
	xp_label.tooltip_text = "L’XP est conservée dans cette faction. Seule la première victoire d’une mission rapporte de l’XP.\nObjectif de campagne : 51 points sur les 100 premières missions."
	xp_bar.max_value = 1 if at_cap else next_xp-lower_xp
	xp_bar.value = 1 if at_cap else maxi(0,experience.xp-lower_xp)
	if profile.blocked:
		xp_label.text = "XP indisponible";xp_bar.max_value = 1;xp_bar.value = 0
	_dress_header(bank,free,-1 if at_cap else maxi(0,next_xp-experience.xp))
	buy.disabled = true;buy.hide()
	for tree in range(3):
		names[tree].text = Talents.TREES[faction][tree][0]
		var accent: Color = ([Color("8aa4ba"),Color("8fb675"),Color("b69bda")] if faction == 0 else [Color("d28c70"),Color("b398d4"),Color("d4b078")])[tree]
		boards[tree].accent = accent;boards[tree].ranks = ranks.duplicate()
		var invested: int = Expanded.tree_spent(ranks,tree)
		point_labels[tree].text = "%d point%s · %s" % [invested,"s" if invested > 1 else "",TREE_ROLES[faction][tree]]
		point_labels[tree].tooltip_text = "%d point%s investi%s dans cet arbre. Les 51 points sont partagés entre les trois arbres de %s." % [invested,"s" if invested > 1 else "","s" if invested > 1 else "",camp]
		if profile.blocked:
			point_labels[tree].text = "Points indisponibles · "+TREE_ROLES[faction][tree]
			point_labels[tree].tooltip_text = "Progression indisponible. Le nombre de points investis ne peut pas être confirmé."
		point_labels[tree].mouse_filter = Control.MOUSE_FILTER_STOP
		for row in range(7):
			var invested_below: int = mini(Expanded.THRESHOLDS[row],Expanded.lower_spent(ranks,tree,row))
			var missing: int = Expanded.THRESHOLDS[row]-invested_below
			boards[tree].opened[row] = missing == 0;boards[tree].progress[row] = invested_below
			tier_labels[tree*7+row].text = str(Expanded.THRESHOLDS[row])
			tier_labels[tree*7+row].tooltip_text = ("Palier : %d/%d points dans les lignes précédentes de cet arbre." % [invested_below,Expanded.THRESHOLDS[row]])+(" Les deux rangées accolées appartiennent au même palier de 20 points." if row == 4 else "")
			tier_labels[tree*7+row].mouse_filter = Control.MOUSE_FILTER_STOP
			tier_labels[tree*7+row].add_theme_color_override("font_color",Color("dab868") if missing == 0 else Color("7c8c82"))
		_place_tier_chip(tree)
		boards[tree].queue_redraw();tracks[tree].queue_redraw()
		for local in range(21):
			var index: int = Expanded.index_for(tree,local)
			var definition: Dictionary = Expanded.node(faction,index)
			var available: bool = not profile.blocked and Expanded.allocation_error(ranks,index,int(bank.points),faction).is_empty()
			nodes[index].state = _node_state(index,ranks)
			var learned: bool = ranks[index] > 0
			nodes[index].rank_text = ("—/%d" % definition.maximum) if profile.blocked else "%d/%d" % [ranks[index],definition.maximum]
			nodes[index].major = definition.major
			nodes[index].highlighted = index == inspected
			nodes[index].glyph = _glyph_for(definition.effect);nodes[index].accent = accent;nodes[index].lit = available or learned
			style_for(nodes[index],accent.darkened(0.77) if available or learned else Color("141c19"),Color("dab868") if learned or (definition.major and available) else accent if available else Color("3c4b43"))
			nodes[index].queue_redraw();descriptions[index].text = definition.name
			var tooltip: String = definition.name+(" · Talent majeur" if definition.major else "")+"\n"+definition.description+"\n"+Expanded.allocation_error(ranks,index,int(bank.points),faction)
			nodes[index].tooltip_text = tooltip;descriptions[index].tooltip_text = tooltip
	reset_button.text = "Réinitialiser · Gratuit"
	reset_button.disabled = profile.blocked or Expanded.spent(ranks) == 0
	reset_button.tooltip_text = "Gratuit entre les missions.\nTous les points de cette faction sont rendus.\nLes PO, l’XP et les points débloqués restent conservés."
	var guidance: String = "Choisissez un talent marqué +. Un point augmente un rang. Réinitialisation gratuite entre les missions." if free > 0 else "51 points répartis entre les trois arbres. Réinitialisez gratuitement pour essayer une autre répartition." if at_cap else "De nouveaux points se débloquent à la première victoire des missions. Rejouer ne rapporte pas d’XP."
	if profile.blocked: guidance = "Progression indisponible : vérifiez la sauvegarde avant de modifier les talents."
	notice.text = profile.error if not profile.error.is_empty() else profile.migration_notice if not profile.migration_notice.is_empty() else guidance
	_inspect(inspected)

## En-tête illustré (v0.301, maquette de Codex ddb37627) : les libellés d'origine gardent leur texte, transparents ; ils reviennent seuls,
## avec leur alerte, si la progression est indisponible. `remaining` négatif au plafond de talents.
func _dress_header(bank: Dictionary, free: int, remaining: int) -> void:
	var blocked: bool = profile.blocked
	header.show_bank(faction,blocked,free,int(bank.points),int(bank.get("xp",0)),remaining,float(xp_bar.value)/float(xp_bar.max_value),balance.tooltip_text,xp_label.tooltip_text)
	for item in [balance,xp_label,xp_bar]: item.self_modulate.a = 1.0 if blocked else 0.0
	for item in [balance,xp_label]: item.mouse_filter = Control.MOUSE_FILTER_STOP if blocked else Control.MOUSE_FILTER_IGNORE

## Jauge du premier palier fermé de l'arbre (v0.301, maquette de Codex cb24e403), à la place de son chiffre ; aucune si tous les paliers sont
## ouverts ou si la progression est indisponible. Le chiffre garde son infobulle.
func _place_tier_chip(tree: int) -> void:
	var row: int = -1
	if not profile.blocked:
		for tier in range(1,7):
			if not boards[tree].opened[tier]:
				row = tier;break
	for tier in range(7): tier_labels[tree*7+tier].self_modulate.a = 0.0 if tier == row else 1.0
	if row < 0:
		tier_chips[tree].hide();return
	tier_chips[tree].show_tier(tier_labels[tree*7+row].position.y,boards[tree].progress[row],Expanded.THRESHOLDS[row])

static func _glyph_for(effect: Dictionary) -> int:
	if effect.has("hp"): return 0
	if effect.has("range"): return 6
	if effect.has("curse"): return 4
	if effect.has("secondary"): return 3 if effect.get("types",[]) == [3] else 5
	return 1

func _node_state(index: int, supplied: Array = []) -> String:
	if profile.blocked: return "blocked"
	var ranks: Array = _current_ranks() if supplied.is_empty() else supplied
	if ranks.is_empty(): return "blocked"
	var bank: Dictionary = profile.data.banks[faction]
	var position: Vector2i = Expanded.coordinates(index);var tree: int = position.x;var local: int = position.y
	if ranks[index] >= Expanded.MAX_RANKS[local]: return "maximum"
	if not Expanded.parent_complete(ranks,index): return "prerequisite"
	if Expanded.lower_spent(ranks,tree,Expanded.ROWS[local]) < Expanded.THRESHOLDS[Expanded.ROWS[local]]: return "locked"
	for group in Expanded.EXCLUSIONS:
		if local not in group: continue
		for other in group:
			if other != local and ranks[Expanded.index_for(tree,other)] > 0: return "exclusive"
	if Expanded.spent(ranks) >= Expanded.MAX_POINTS: return "capped"
	return "available" if Expanded.allocation_error(ranks,index,int(bank.points),faction).is_empty() else "unfunded"

func _inspect(index: int) -> void:
	if profile == null or index < 0 or index >= nodes.size(): return
	var ranks: Array = _current_ranks()
	if ranks.is_empty(): return
	var previous: int = inspected
	inspected = index
	for selected in [previous,index]:
		nodes[selected].highlighted = selected == index;nodes[selected].queue_redraw()
	var bank: Dictionary = profile.data.banks[faction]
	var definition: Dictionary = Expanded.node(faction,index)
	var state: String = _node_state(index,ranks)
	var state_text: String = {"available":"1 point pour ce rang","maximum":"Rang maximum","locked":"Palier fermé","prerequisite":"Parent à terminer","exclusive":"Autre spécialité choisie","unfunded":"XP à gagner","capped":"Plafond atteint","blocked":"Sauvegarde à vérifier"}[state]
	# Prérequis à terminer (v0.301, maquette de Codex 8f820d37) : flèche éclaircie et crochets autour du talent requis.
	for tree in range(3):
		if tree == Expanded.coordinates(index).x and state == "prerequisite":
			prerequisites[tree].point_to(TreeTracks.link_route(index),nodes[Expanded.parent_index(index)].get_rect())
		else: prerequisites[tree].clear()
	detail_title.text = "%s · Rang %d/%d · %s" % [("★ " if definition.major else "")+definition.name,ranks[index],definition.maximum,state_text]
	if profile.blocked: detail_title.text = "%s · Rang inconnu · %s" % [definition.name,state_text]
	var reason: String = Expanded.allocation_error(ranks,index,int(bank.points),faction)
	detail_text.text = definition.description.replace("\n"," ")+(" Choix exclusif entre les spécialités de cette ligne." if definition.local in [3,4] else "")
	if definition.parent >= 0:
		var parent: Dictionary = Expanded.node(faction,definition.parent)
		detail_text.text += " Prérequis : %s au rang %d/%d." % [parent.name,parent.maximum,parent.maximum]
	_show_detail_portraits(Expanded.node_effect(faction,index))
	var gain: String = "" if profile.blocked else _rank_gain(index)
	if not gain.is_empty(): detail_text.text += "\nProchain rang · "+gain
	detail_text.text += "\n"+("Profil protégé : enregistrement à vérifier." if profile.blocked else reason if not reason.is_empty() else "Coût : 1 point · Cliquez pour investir un rang.")
	# Le texte tient à côté des images : il se resserre s'il le faut.
	for font_size in [14,13,12,11]:
		detail_text.add_theme_font_size_override("font_size",font_size)
		if detail_text.get_line_count()*(detail_text.get_line_height()+detail_text.get_theme_constant("line_spacing")) <= 75.0: break
	_show_next_rank(gain,state == "available")
	scrollers[definition.tree].ensure_control_visible(nodes[index])
	if descriptions[index].visible: scrollers[definition.tree].ensure_control_visible(descriptions[index])

## Familles que le talent renforce, ou la forteresse : portraits à droite du texte, qui se resserre pour eux.
func _show_detail_portraits(effect: Dictionary) -> void:
	var pictures: Array = []
	if effect.has("hp"): pictures.append([Portraits.fortress(faction),"Forteresse"])
	for type in effect.get("types",[]): pictures.append([Portraits.unit(int(type)),Expanded.Shop.family_label(int(type))])
	for index in range(detail_portraits.size()):
		var portrait = detail_portraits[index]
		portrait.visible = index < pictures.size()
		if not portrait.visible: continue
		portrait.position.x = 1206-64*(pictures.size()-index)
		portrait.set_picture(pictures[index][0]);portrait.tooltip_text = pictures[index][1]
	detail_text.size = Vector2(1184-64*pictures.size(),72)

## Aperçu du prochain rang (v0.320, maquette 261cc9d7 de Codex, acceptée pour le prototype par le porteur le 9 décembre 2026) : la description, puis un bandeau
## « Prochain rang » avec les gains (« et ses alternatives » abrégé, la description les nomme), puis le coût ou ce qui bloque l'investissement, dans la place du texte (75 px).
## Fond plus clair pour un rang disponible. Taille 14 px, réduite à 13, 12 ou 11 px seulement si les trois parties ne tiennent pas ; coût en 13 px au plus.
## Sans gain (rang maximum, sauvegarde à vérifier) : la fiche d'origine. Le texte d'origine reste dans `detail_text`, transparent sous le bandeau.
const NEXT_RANK_HEIGHT := 75.0
const NEXT_RANK_TITLE := "Prochain rang"
const NEXT_RANK_TITLE_WIDTH := 108.0
const NEXT_RANK_GAIN_X := 118.0
const NEXT_RANK_INNER := Vector2(8,3) # titre dans le bandeau ; le gain est à la même hauteur
const NEXT_RANK_GAP := 3.0 # entre la description, le bandeau et le coût
const NEXT_RANK_PADDING := 6.0 # hauteur du bandeau au-delà de ses lignes
const NEXT_RANK_SIZES: Array[int] = [14,13,12,11]
const NEXT_RANK_NOTE_MAX := 13
const NEXT_RANK_FILLS: Array[String] = ["1b322b","1e382b"] # rang inaccessible, disponible
const NEXT_RANK_EDGE := "4a6b55"
const NEXT_RANK_INKS: Dictionary = {"description":"e0dbbf","title":"e7d19c","gain":["c3d6c6","d5ebc7"],"note":["e8d0a6","bccfc1"]}
const NEXT_RANK_SHORTEN := " et ses alternatives"

func _show_next_rank(gain: String, available: bool) -> void:
	if next_rank != null:
		next_rank.free()
		next_rank = null
	detail_text.self_modulate.a = 1.0
	if gain.is_empty(): return
	var lines: PackedStringArray = detail_text.text.split("\n")
	if lines.size() != 3: return
	var width: float = detail_text.size.x
	var body := Control.new()
	body.position = detail_text.position
	body.size = Vector2(width,NEXT_RANK_HEIGHT)
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	detail_text.get_parent().add_child(body)
	var description: Label = _next_rank_label(body,lines[0],width,NEXT_RANK_INKS.description)
	var band := Panel.new()
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(NEXT_RANK_FILLS[int(available)])
	style.border_color = Color(NEXT_RANK_EDGE)
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	band.add_theme_stylebox_override("panel",style)
	body.add_child(band)
	var title: Label = _next_rank_label(band,NEXT_RANK_TITLE,NEXT_RANK_TITLE_WIDTH,NEXT_RANK_INKS.title)
	var figures: Label = _next_rank_label(band,gain.replace(NEXT_RANK_SHORTEN,""),width-NEXT_RANK_GAIN_X-10.0,NEXT_RANK_INKS.gain[int(available)])
	var note: Label = _next_rank_label(body,lines[2],width,NEXT_RANK_INKS.note[int(available)])
	for size in NEXT_RANK_SIZES:
		var description_height: float = _wrapped_height(description,size)
		var title_height: float = _wrapped_height(title,size)
		var figures_height: float = _wrapped_height(figures,size)
		var note_height: float = _wrapped_height(note,mini(size,NEXT_RANK_NOTE_MAX))
		var band_height: float = maxf(figures_height,title_height)+NEXT_RANK_PADDING
		if description_height+band_height+note_height+2.0*NEXT_RANK_GAP > NEXT_RANK_HEIGHT: continue
		description.size.y = description_height
		band.position = Vector2(0,description_height+NEXT_RANK_GAP)
		band.size = Vector2(width,band_height)
		title.position = NEXT_RANK_INNER
		title.size.y = title_height
		figures.position = Vector2(NEXT_RANK_GAIN_X,NEXT_RANK_INNER.y)
		figures.size.y = figures_height
		note.position = Vector2(0,band.get_rect().end.y+NEXT_RANK_GAP)
		note.size.y = note_height
		next_rank = body
		detail_text.self_modulate.a = 0.0
		return
	body.free() # rien ne tient même en 11 px : la fiche d'origine

## Libellé du bandeau, créé comme `label_at` (14 px, retour à la ligne) puis élargi à `width`.
func _next_rank_label(parent: Control, text: String, width: float, ink: String) -> Label:
	var item: Label = label_at(parent,text,Rect2(0,0,width,1),14)
	item.size.x = width
	item.mouse_filter = Control.MOUSE_FILTER_IGNORE
	item.add_theme_color_override("font_color",Color(ink))
	return item

## Hauteur des lignes d'un libellé à la taille `size`, sans la marge sous la dernière.
static func _wrapped_height(item: Label, size: int) -> float:
	item.add_theme_font_size_override("font_size",size)
	item.size.y = 1
	return float(item.get_line_count()*item.get_line_height()+maxi(0,item.get_line_count()-1)*item.get_theme_constant("line_spacing"))

func _number(value: float) -> String:
	return ("%.2f" % value).trim_suffix("0").trim_suffix("0").trim_suffix(".").replace(".",",")

func _rank_gain(index: int) -> String:
	var preview: Dictionary = Expanded.rank_preview(faction,_current_ranks(),index)
	if preview.is_empty(): return ""
	var parts: Array[String] = []
	if preview.hp_before != preview.hp_after:
		parts.append("PV supplémentaires : +%d → +%d" % [preview.hp_before,preview.hp_after])
	var groups: Dictionary = {}
	for unit in preview.units:
		var changes: Array[String] = []
		for component in ["direct","secondary","curse","range"]:
			if is_equal_approx(unit.before[component],unit.after[component]): continue
			var name: String = {"direct":"tirs","secondary":"rebonds" if unit.type == 3 else "explosions","curse":"malédictions","range":"portée"}[component]
			var scale: float = 1.0 if component == "range" else 100.0
			changes.append("%s +%s → +%s%s" % [name,_number(unit.before[component]*scale),_number(unit.after[component]*scale),"" if component == "range" else " %"])
		var key: String = ", ".join(changes)
		if not groups.has(key): groups[key] = []
		groups[key].append(Expanded.Shop.family_label(unit.type))
	for key in groups: parts.append("%s : %s" % [" / ".join(groups[key]),key])
	return " · ".join(parts)

func _buy() -> void:
	profile.buy_point(faction);refresh()

func _allocate(index: int) -> void:
	inspected = index
	if not profile.blocked and Expanded.allocation_error(_current_ranks(),index,int(profile.data.banks[faction].points),faction).is_empty():
		profile.allocate(faction,index)
	refresh()

func _respec_preview() -> Dictionary:
	if profile == null or profile.blocked: return {}
	var bank: Dictionary = profile.data.banks[faction]
	var active: int = Talents.spent(bank.ranks)
	var price: int = profile.reset_price(faction)
	if active == 0: return {}
	return {"faction":faction,"before":bank.duplicate(true),"price":price,"balance_after":int(bank.resource)-price,"active":active,"free_before":int(bank.points)-active,"free_after":int(bank.points),"next_price":Talents.RESET_PRICES[mini(int(bank.resets)+1,Talents.RESET_PRICES.size()-1)]}

func _request_reset() -> void:
	if not visible: return
	_cancel_reset()
	reset_quote = _respec_preview()
	if reset_quote.is_empty(): return
	var camp: String = "Alliance" if faction == 0 else "Horde"
	confirm.dialog_text = "%s · Réinitialisation gratuite\n\nPoints à placer : %d → %d (+%d rendus)\nTous les talents seront retirés ; les points débloqués sont conservés.\nAucune PO n’est débitée. Répartissez ensuite vos points autrement.\n\nL’autre faction conserve sa progression." % [camp,reset_quote.free_before,reset_quote.free_after,reset_quote.active]
	reset_sheet.show_quote(reset_quote) # fiche illustrée (v0.301, maquette de Codex 1ed8b98f) ; le texte ci-dessus reste, transparent
	confirm.popup_centered(Vector2i(650,300))
	confirm.get_cancel_button().grab_focus() # Annuler par défaut

func _cancel_reset() -> void:
	reset_quote = {}
	confirm.hide()

func _reset() -> void:
	if profile == null: return
	var current: Dictionary = _respec_preview()
	var matches: bool = not reset_quote.is_empty() and current == reset_quote and visible
	_cancel_reset()
	if matches: profile.respec(faction)
	refresh()
	if not matches: notice.text = "La préparation a changé. Vérifiez le nouvel aperçu avant de réinitialiser."
