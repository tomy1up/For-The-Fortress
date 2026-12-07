extends RefCounted
## Écran de mission (v0.312), reprise de deux maquettes de Codex acceptées pour le prototype par le porteur le 4 décembre 2026 :
## affixe du biome et rappel héroïque en deux cadres (f55e3c03) et totaux de la mission sous le plateau (af76d045).
## Rendu seulement : ces repères lisent la partie sans la modifier. Ils sont reconstruits quand ce qu'ils montrent change,
## dans l'ordre de construction des maquettes (libellés taillés avant leur police, comme `_label` de `main.gd`).
const Portraits = preload("res://scripts/portraits.gd")
const Catalogue = preload("res://scripts/campaign_catalogue.gd")

## Cadres d'affixe, dès qu'un rappel est prévu : à partir de (34, 96), 22 px de haut, 7 px entre les deux ; pictogramme 18 × 18 en (5, 2),
## nom en 13 px à x = 27, 8 px de marge après le texte. Rappel scellé : sceau 16 × 16 à 5 px après le nom, « Scellé » en 12 px à 25 px, icône du rappel atténuée.
const AFFIX_ORIGIN := Vector2(34,96)
const AFFIX_HEIGHT := 22.0
const AFFIX_GAP := 7.0
const AFFIX_ICON := Rect2(5,2,18,18)
const AFFIX_TEXT_X := 27.0
const AFFIX_FONT := 13
const AFFIX_MARGIN := 8.0
const RECALL_PREFIX := "Rappel · "
const SEAL_ICON := Rect2(5,3,16,16) # x compté depuis la fin du nom
const SEAL_TEXT_X := 25.0
const SEAL_FONT := 12
const SEAL_TEXT := "Scellé"
const SEAL_INK := Color("d4c7e7")
const SEALED_ALPHA := 0.62
## Place (v0.312, habillage de prototype à confirmer, hors maquette) : les cadres s'arrêtent 8 px avant le panneau du boss, comme l'ancienne ligne ;
## un rappel scellé trop long garde son sceau sans « Scellé » (missions 141 à 160 en Héroïque, sous le Sceau des anciens).
const AFFIX_CLEARANCE := 8.0
## Fond, bord et encre : affixe du biome (brun doré) puis rappel (violet).
const AFFIX_COLORS: Array = [["25251c","5e5439","e5c777"],["232637","555575","cdc9ee"]]

## Totaux de la mission, à la place de la ligne d'aide après une victoire ou une défaite : titre de 94 px en 13 px,
## trois cadres de 137 × 28 px à x = 98, espacés de 8 px, à y = −2 ; pictogramme en (7, 6), valeur en 16 px à x = 29 (31 px au moins),
## libellé en 12 px à 5 px après la valeur. Passages en corail et or en doré seulement quand le total est positif.
const TOTALS_TITLE := "Total mission"
const TOTALS_TITLE_RECT := Rect2(0,-2,94,28)
const TOTALS_TITLE_FONT := 13
const TOTALS_X := 98.0
const TOTALS_STEP := 145.0
const TOTALS_TILE := Vector2(137,28)
const TOTALS_TOP := -2.0
const TOTALS_ICON := Vector2(7,6)
const TOTALS_VALUE_X := 29.0
const TOTALS_VALUE_WIDTH := 31
const TOTALS_VALUE_FONT := 16
const TOTALS_CAPTION_GAP := 5.0
const TOTALS_CAPTION_FONT := 12
const TOTALS_CAPTION_MARGIN := 5.0
const TOTALS_ICONS: Array[String] = ["degats_16","forteresse_16","or_16"]
const TOTALS_CAPTIONS: Array[String] = ["Éliminés","Passés","Or gagné"]
const TOTALS_INK := Color("dce8d8")
const TOTALS_ACCENTS: Array[String] = ["dce8d8","f1b296","f0cf86"]
const TOTALS_CAPTION_INK := Color("b8cbc0")
const TOTALS_STYLE: Array[String] = ["172822","345044"]

## Libellé construit dans l'ordre de `_label` (main.gd) : taille posée avant la police, comme dans les maquettes.
static func label(parent: Control, text: String, point: Vector2, extent: Vector2, font_size: int, color: Color) -> Label:
	var result := Label.new()
	result.text = text
	result.position = point
	result.size = extent
	result.mouse_filter = Control.MOUSE_FILTER_IGNORE
	result.add_theme_font_size_override("font_size",font_size)
	result.add_theme_color_override("font_color",color)
	parent.add_child(result)
	return result

static func picture(parent: Control, area: Rect2, texture: Texture2D) -> TextureRect:
	var result := TextureRect.new()
	result.position = area.position
	result.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	result.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	result.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	result.mouse_filter = Control.MOUSE_FILTER_IGNORE
	result.focus_mode = Control.FOCUS_NONE
	parent.add_child(result)
	result.size = area.size
	result.texture = texture
	return result

static func panel(parent: Control, point: Vector2, colors: Array) -> Panel:
	var result := Panel.new()
	parent.add_child(result)
	result.position = point
	var style := StyleBoxFlat.new()
	style.bg_color = Color(colors[0])
	style.border_color = Color(colors[1])
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	result.add_theme_stylebox_override("panel",style)
	return result

static func text_width(item: Label, font_size: int) -> int:
	return ceili(item.get_theme_font("font").get_string_size(item.text,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x)

## Ce que montrent les cadres : "" sans rappel ; sinon les deux affixes et l'état du Sceau des anciens.
static func affix_key(model: RefCounted) -> String:
	if model.recalled_affix.is_empty(): return ""
	return JSON.stringify([model.combat_affix,model.recalled_affix,model.active_recalled_affix().is_empty()])

## Infobulles des cadres : règle de l'affixe du biome ; pour le rappel, son délai (ou « permanent »), sa règle et, s'il est scellé, l'annulation.
static func affix_tooltips(model: RefCounted) -> Array[String]:
	var recall: Dictionary = model.recalled_affix
	var text: String = "Rappel d'un biome déjà traversé, %s : " % ("permanent" if Catalogue.Recalls.permanent_affix(str(recall.id)) else "décalé de %d s" % int(Catalogue.Recalls.AFFIX_OFFSET))+model.affix_rule(recall)
	if model.active_recalled_affix().is_empty(): text += "\nSceau des anciens : cet affixe rappelé n'a plus d'effet."
	return [model.affix_tooltip(),text]

## Cadres de l'affixe du biome (s'il y en a un) et du rappel, dans un groupe qui laisse passer la souris ; chaque cadre porte son infobulle.
## `limit` : bord droit à ne pas dépasser (8 px avant le panneau du boss).
static func affix_cards(parent: Control, model: RefCounted, limit: float = INF) -> Control:
	var group := Control.new()
	group.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(group)
	var sealed: bool = model.active_recalled_affix().is_empty()
	var tooltips: Array[String] = affix_tooltips(model)
	var x: float = AFFIX_ORIGIN.x
	for recall in [false,true]:
		var affix: Dictionary = model.recalled_affix if recall else model.combat_affix
		if affix.is_empty(): continue
		var colors: Array = AFFIX_COLORS[int(recall)]
		var card: Panel = panel(group,Vector2(x,AFFIX_ORIGIN.y),colors)
		card.mouse_filter = Control.MOUSE_FILTER_STOP
		card.tooltip_text = tooltips[int(recall)]
		card.set_meta("recall",recall)
		var icon: TextureRect = picture(card,AFFIX_ICON,Portraits.affix(str(affix.id)))
		icon.modulate.a = SEALED_ALPHA if recall and sealed else 1.0
		var name: Label = label(card,(RECALL_PREFIX if recall else "")+str(Catalogue.AFFIX_NAMES.get(str(affix.id),"")),Vector2(AFFIX_TEXT_X,0),Vector2(0,AFFIX_HEIGHT),AFFIX_FONT,Color(colors[2]))
		name.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		var end: float = AFFIX_TEXT_X+text_width(name,AFFIX_FONT)
		if recall and sealed:
			picture(card,Rect2(end+SEAL_ICON.position.x,SEAL_ICON.position.y,SEAL_ICON.size.x,SEAL_ICON.size.y),Portraits.icon("sceau_24"))
			var status: Label = label(card,SEAL_TEXT,Vector2(end+SEAL_TEXT_X,0),Vector2(0,AFFIX_HEIGHT),SEAL_FONT,SEAL_INK)
			status.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			if x+end+SEAL_TEXT_X+text_width(status,SEAL_FONT)+AFFIX_MARGIN <= limit: end += SEAL_TEXT_X+text_width(status,SEAL_FONT)
			else:
				card.remove_child(status)
				status.free()
				end += SEAL_ICON.position.x+SEAL_ICON.size.x
		card.size = Vector2(end+AFFIX_MARGIN,AFFIX_HEIGHT)
		x += card.size.x+AFFIX_GAP
	return group

static func totals(model: RefCounted) -> Array[int]:
	return [int(model.total_killed),int(model.total_escaped),int(model.total_income)]

## Ligne « Total mission » : titre puis trois cadres (éliminés, passés, or gagné), sans capter la souris (l'infobulle reste sur la ligne d'aide).
static func mission_totals(parent: Control, values: Array[int]) -> Control:
	var group := Control.new()
	group.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(group)
	var title: Label = label(group,TOTALS_TITLE,TOTALS_TITLE_RECT.position,TOTALS_TITLE_RECT.size,TOTALS_TITLE_FONT,TOTALS_INK)
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	for index in range(3):
		var tile: Panel = panel(group,Vector2(TOTALS_X+index*TOTALS_STEP,TOTALS_TOP),TOTALS_STYLE)
		tile.size = TOTALS_TILE
		tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var icon := TextureRect.new()
		tile.add_child(icon)
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon.texture = Portraits.icon(TOTALS_ICONS[index])
		icon.position = TOTALS_ICON
		var accent: Color = Color(TOTALS_ACCENTS[index]) if values[index] > 0 else TOTALS_INK
		var value: Label = label(tile,str(values[index]),Vector2(TOTALS_VALUE_X,0),Vector2(TOTALS_VALUE_WIDTH,TOTALS_TILE.y),TOTALS_VALUE_FONT,accent)
		value.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		var end: float = TOTALS_VALUE_X+TOTALS_CAPTION_GAP+maxi(TOTALS_VALUE_WIDTH,text_width(value,TOTALS_VALUE_FONT))
		var caption: Label = label(tile,TOTALS_CAPTIONS[index],Vector2(end,0),Vector2(TOTALS_TILE.x-end-TOTALS_CAPTION_MARGIN,TOTALS_TILE.y),TOTALS_CAPTION_FONT,TOTALS_CAPTION_INK)
		caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return group
