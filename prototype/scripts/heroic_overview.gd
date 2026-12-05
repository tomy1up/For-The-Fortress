extends ColorRect
## Fiche « Héroïque » d'un chapitre (v0.266, choix du porteur du 28 novembre 2026 : encart et fiche) : traits possibles des champions et bonus héroïques
## débloqués, nouveautés du chapitre mises en avant. Habillage de Codex (lot 86143952, validé par le porteur le 29 novembre 2026). Lecture seule ; les règles viennent de `champions.gd`, `campaign_data.gd` et `heroic_recalls.gd`.
const Champions = preload("res://scripts/champions.gd")
const Campaign = preload("res://scripts/campaign_data.gd")
const Recalls = preload("res://scripts/heroic_recalls.gd")
const BonusIcons = preload("res://scripts/bonus_icons.gd")
const Portraits = preload("res://scripts/portraits.gd")
## Bonus de la fiche (v0.299, maquette de Codex d2fee275 acceptée par le porteur le 4 décembre 2026) : pictogrammes du lot 5C à gauche, nom et
## description alignés à x = 657, repère « Nouveau » à droite de la ligne du bonus débloqué dans le chapitre (le titre se raccourcit pour lui).
const BONUS_ICONS_X := 586.0
const BONUS_TEXT_X := 657.0
const BONUS_TEXT_WIDTH := 499.0
const BONUS_FRESH_WIDTH := 412.0
const NEW_BADGE := Rect2(1072,1,84,17)
const NEW_BADGE_COLOR := Color("f4d293")
## Pictogrammes des traits (lot Codex d7a5ed24) : cellules de 11 × 11 px au pas de 12 px, dans l'ordre de `Champions.TRAITS`.
const TRAIT_ICONS := preload("res://assets/effects/champions/traits.png")
const HEROIC_COLOR := Color("f2a65a") # couleur des bonus héroïques (main.gd, BONUS_RARITY_COLORS)
const NEW_COLOR := Color("e5c779")
signal closed
var panel: Panel
var heading: Label
var subtitle: Label
var champions_heading: Label
var bonuses_heading: Label
var note: Label
var close_button: Button
var rows: Control
var chapter: int = 0

## Pictogramme d'un trait, à taille native (11 px) ; vide pour un trait inconnu.
static func trait_icon(id: String) -> AtlasTexture:
	var cell: int = Champions.TRAITS.find(id)
	if cell < 0: return null
	var icon := AtlasTexture.new();icon.atlas = TRAIT_ICONS;icon.region = Rect2(cell*12,0,11,11)
	return icon

## Traits apparus à ce chapitre.
static func new_traits(number: int) -> Array[String]:
	var before: Array[String] = Champions.traits_for(number-1)
	var result: Array[String] = []
	for id in Champions.traits_for(number):
		if id not in before: result.append(id)
	return result

## Bonus héroïques débloqués à ce chapitre.
static func new_bonuses(number: int) -> Array[int]:
	var before: Array[int] = Campaign.heroic_bonuses_for(number-1)
	var result: Array[int] = []
	for code in Campaign.heroic_bonuses_for(number):
		if code not in before: result.append(code)
	return result

## Autres nouveautés de règle propres au chapitre (rappels, troisième choix héroïque, champions à deux traits).
static func chapter_news(number: int) -> Array[String]:
	var lines: Array[String] = []
	if number == Recalls.FIRST_CHAPTER: lines.append("Rappels : chaque mission ramène un ancien attaquant ou un ancien affixe.")
	if number == Recalls.DOUBLE_FROM_CHAPTER: lines.append("Deux rappels par mission.")
	if number == Campaign.HEROIC_LATE_CHAPTER: lines.append("Choix héroïque en plus après la vague 2 (sept bonus).")
	if number == Champions.DOUBLE_FROM_CHAPTER: lines.append("Champions à deux traits aux vagues %d à 10." % Champions.DOUBLE_FROM_WAVE)
	return lines

## Libellés courts des nouveautés de règle, dans l'ordre de `chapter_news` (encart de la campagne, v0.299, maquette de Codex 1e83bd84) ;
## la phrase complète reste au survol.
static func chapter_news_short(number: int) -> Array[String]:
	var lines: Array[String] = []
	if number == Recalls.FIRST_CHAPTER: lines.append("Un rappel par mission")
	if number == Recalls.DOUBLE_FROM_CHAPTER: lines.append("Deux rappels par mission")
	if number == Campaign.HEROIC_LATE_CHAPTER: lines.append("Choix en plus après la vague 2")
	if number == Champions.DOUBLE_FROM_CHAPTER: lines.append("Deux traits · Vagues %d à 10" % Champions.DOUBLE_FROM_WAVE)
	return lines

## « 2, 4 et 8 ».
static func listing(values: Array) -> String:
	var parts: Array[String] = []
	for value in values: parts.append(str(value))
	if parts.size() < 2: return "".join(parts)
	return ", ".join(parts.slice(0,parts.size()-1))+" et "+parts[-1]

func label_at(parent: Control, text: String, area: Rect2, size: int = 16, color: Color = Color("dedbc4")) -> Label:
	var label := Label.new();label.text = text;label.position = area.position;label.size = area.size
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART;label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size",size);label.add_theme_color_override("font_color",color);parent.add_child(label);return label

static func stripe(parent: Control, area: Rect2, tone: Color) -> void:
	var band := ColorRect.new();band.color = tone;band.position = area.position;band.size = area.size
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE;parent.add_child(band)

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);color = Color(0.02,0.04,0.035,0.96)
	panel = Panel.new();panel.position = Vector2(50,40);panel.size = Vector2(1180,720)
	var style := StyleBoxFlat.new();style.bg_color = Color("132820");style.border_color = Color("78613d");style.set_border_width_all(1);style.border_width_top = 2;style.set_corner_radius_all(8)
	panel.add_theme_stylebox_override("panel",style);add_child(panel)
	for item in [[Rect2(24,101,1132,1),"574d34"],[Rect2(16,113,540,541),"0e221b"],[Rect2(572,113,592,541),"17261d"],[Rect2(16,113,540,2),"526b53"],[Rect2(572,113,592,2),"a87742"],[Rect2(24,658,1132,1),"574d34"]]: stripe(panel,item[0],Color(str(item[1])))
	heading = label_at(panel,"",Rect2(24,18,1132,36),26,Color("f8cb88"))
	subtitle = label_at(panel,"",Rect2(24,58,1132,44),14,Color("aabeb0"))
	champions_heading = label_at(panel,"",Rect2(30,120,520,26),18,NEW_COLOR)
	bonuses_heading = label_at(panel,"",Rect2(586,120,568,26),18,HEROIC_COLOR)
	rows = Control.new();rows.position = Vector2.ZERO;rows.size = panel.size;rows.mouse_filter = Control.MOUSE_FILTER_IGNORE;panel.add_child(rows)
	note = label_at(panel,"",Rect2(24,664,740,40),14,Color("aabeb0"))
	close_button = Button.new();close_button.text = "Retour au parcours · Échap";close_button.position = Vector2(800,662);close_button.size = Vector2(356,38)
	for state in ["normal","hover","pressed","focus"]:
		var button_style := StyleBoxFlat.new();button_style.bg_color = Color("1d3b30");button_style.border_color = Color("d0bb7d") if state in ["hover","focus"] else Color("426252")
		button_style.set_border_width_all(2 if state == "focus" else 1);button_style.set_corner_radius_all(6);close_button.add_theme_stylebox_override(state,button_style)
	close_button.add_theme_font_size_override("font_size",16);close_button.pressed.connect(close);panel.add_child(close_button)
	hide()

## Ouvre la fiche du chapitre `number` pour la faction `camp` (textes de bonus propres à la faction).
func open(number: int, camp: int) -> bool:
	if number < 1 or number > 20 or camp not in [0,1]: return false
	chapter = number
	for child in rows.get_children(): child.free()
	heading.text = "Héroïque · chapitre %d" % number
	var news: Array[String] = chapter_news(number)
	subtitle.text = "Un champion par vague à partir de la vague %d : +50 %% de PV, or doublé. Bonus héroïques : choix entre deux cartes après les vagues %s." % [Champions.FIRST_WAVE,listing(Campaign.heroic_offer_waves(number))]
	if not news.is_empty(): subtitle.text += "\nNouveau dans ce chapitre : " + " ".join(news)
	var traits: Array[String] = Champions.traits_for(number)
	var fresh_traits: Array[String] = new_traits(number)
	champions_heading.text = "Champions · %d trait%s possible%s" % [traits.size(),"s" if traits.size() > 1 else "","s" if traits.size() > 1 else ""]
	var step: float = minf(42.0,520.0/maxf(1.0,float(traits.size())))
	for index in range(traits.size()):
		var id: String = traits[index]
		var y: float = 150.0+step*index
		stripe(rows,Rect2(22,y,528,step-1),Color("2b3022") if id in fresh_traits else Color("162d24") if index%2 == 0 else Color("10281f"))
		var icon := TextureRect.new();icon.texture = trait_icon(id);icon.position = Vector2(30,y+8);icon.size = Vector2(22,22)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE;icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST;icon.mouse_filter = Control.MOUSE_FILTER_IGNORE;rows.add_child(icon)
		var name_label: Label = label_at(rows,Champions.NAMES[id]+("  · NOUVEAU" if id in fresh_traits else ""),Rect2(64,y+2,486,20),15,Champions.COLORS.get(id,Color.WHITE) if id not in fresh_traits else NEW_COLOR)
		name_label.name = "Trait_%s" % id
		var rule: String = Champions.RULES[id]
		label_at(rows,rule.substr(0,1).to_upper()+rule.substr(1)+".",Rect2(64,y+19,486,20),13,Color("bbcbbf"))
	var bonuses: Array[int] = Campaign.heroic_bonuses_for(number)
	var fresh_bonuses: Array[int] = new_bonuses(number)
	bonuses_heading.text = "Bonus héroïques · %d/%d débloqué%s" % [bonuses.size(),Campaign.HEROIC_COUNT,"s" if bonuses.size() > 1 else ""]
	var bonus_step: float = minf(42.0,502.0/maxf(1.0,float(bonuses.size())))
	for index in range(bonuses.size()):
		var code: int = bonuses[index]
		var y: float = 150.0+bonus_step*index
		stripe(rows,Rect2(578,y,580,bonus_step-1),Color("302a1b") if code in fresh_bonuses else Color("1b2c20") if index%2 == 0 else Color("19291d"))
		var fresh: bool = code in fresh_bonuses
		var data: Dictionary = Campaign.BONUSES[code]
		for piece in BonusIcons.heroic_layout(str(data.code),camp):
			var icon := TextureRect.new();icon.name = "Icon_%d_%s" % [code,piece.name];icon.texture = Portraits.icon(piece.name)
			icon.position = Vector2(BONUS_ICONS_X,y+3)+piece.rect.position;icon.size = piece.rect.size;icon.mouse_filter = Control.MOUSE_FILTER_IGNORE;rows.add_child(icon)
		var title: Label = label_at(rows,str(data.name),Rect2(BONUS_TEXT_X,y+1,BONUS_FRESH_WIDTH if fresh else BONUS_TEXT_WIDTH,17),14,NEW_COLOR if fresh else HEROIC_COLOR)
		title.name = "Bonus_%d" % code
		title.tooltip_text = Campaign.bonus_description(code,camp);title.mouse_filter = Control.MOUSE_FILTER_PASS
		var effect: Label = label_at(rows,"%s · %s" % [str(data.get("effect","")).replace("\n",", "),str(data.get("scope",""))],Rect2(BONUS_TEXT_X,y+16,BONUS_TEXT_WIDTH,16),12,Color("bbcbbf"))
		effect.clip_text = true;effect.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS;effect.autowrap_mode = TextServer.AUTOWRAP_OFF
		effect.size = Vector2(BONUS_TEXT_WIDTH,16) # après la coupe : un texte long élargissait l'étiquette au-delà de la colonne
		effect.tooltip_text = Campaign.bonus_description(code,camp);effect.mouse_filter = Control.MOUSE_FILTER_PASS
		if fresh:
			var badge: Label = label_at(rows,"Nouveau",Rect2(NEW_BADGE.position+Vector2(0,y),NEW_BADGE.size),12,NEW_BADGE_COLOR)
			badge.name = "New_%d" % code;badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT;badge.size = NEW_BADGE.size # hauteur de la maquette, après la police de 12 px
	var remaining: int = Campaign.HEROIC_COUNT-bonuses.size()
	note.text = ("%d autre%s bonus héroïque%s à découvrir dans les chapitres suivants." % [remaining,"s" if remaining > 1 else "","s" if remaining > 1 else ""] if remaining > 0 else "Tous les bonus héroïques sont débloqués.")
	show();close_button.grab_focus()
	return true

func close() -> void:
	var was_visible: bool = visible;hide();chapter = 0
	if was_visible: closed.emit()

func _unhandled_key_input(event: InputEvent) -> void:
	if visible and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		close();get_viewport().set_input_as_handled()
