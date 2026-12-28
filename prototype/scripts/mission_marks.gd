extends RefCounted
## Écran de mission (v0.312), reprise de deux maquettes de Codex acceptées pour le prototype par le porteur le 4 décembre 2026 :
## affixe du biome et rappel héroïque en deux cadres (f55e3c03) et totaux de la mission sous le plateau (af76d045).
## v0.321, quatre autres maquettes acceptées le même jour : bandeau du boss (d56b1ee3), compte à rebours de l'annonce de vague (8e5290e7),
## décompte suspendu entre deux vagues (18f6bda1) et portraits des partenaires de synergie (23b43e68).
## Rendu seulement : ces repères lisent la partie sans la modifier. Ils sont reconstruits quand ce qu'ils montrent change,
## dans l'ordre de construction des maquettes (libellés taillés avant leur police, comme `_label` de `main.gd`).
const Portraits = preload("res://scripts/portraits.gd")
const Catalogue = preload("res://scripts/campaign_catalogue.gd")
const Campaign = preload("res://scripts/campaign_data.gd")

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
## Place (v0.312) : les cadres s'arrêtent 8 px avant le panneau du boss, comme l'ancienne ligne. Rappel scellé trop long (v0.322, maquette 5516b622
## de Codex acceptée pour le prototype par le porteur le 10 décembre 2026) : le nom perd « Rappel · » et garde le sceau et « Scellé » (missions 142,
## 145, 148, 149, 152, 155, 156 et 158 en Héroïque) ; s'il manquait encore de la place, le sceau resterait seul (aucun cas aujourd'hui).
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

## Texte posé à même le décor : contour de la couleur du fond d'écran, invisible sur les biomes sans terrain peint, qui le détache des autres.
const BACKDROP_OUTLINE := 5

static func outlined(text: Label) -> Label:
	text.add_theme_constant_override("outline_size",BACKDROP_OUTLINE)
	text.add_theme_color_override("font_outline_color",RenderingServer.get_default_clear_color())
	return text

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

static func panel(parent: Control, point: Vector2, colors: Array, radius: int = 4) -> Panel:
	var result := Panel.new()
	parent.add_child(result)
	result.position = point
	var style := StyleBoxFlat.new()
	style.bg_color = Color(colors[0])
	style.border_color = Color(colors[1])
	style.set_border_width_all(1)
	style.set_corner_radius_all(radius)
	result.add_theme_stylebox_override("panel",style)
	return result

## Pictogramme à sa taille d'origine (16 × 16 px), sans étirement, comme dans les maquettes du bandeau du boss.
static func icon(parent: Control, point: Vector2, name: String) -> TextureRect:
	var result := TextureRect.new()
	result.position = point
	result.size = BOSS_ICON
	result.texture = Portraits.icon(name)
	result.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(result)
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
			var seal_width: int = ceili(name.get_theme_font("font").get_string_size(SEAL_TEXT,HORIZONTAL_ALIGNMENT_LEFT,-1,SEAL_FONT).x)
			if x+end+SEAL_TEXT_X+seal_width+AFFIX_MARGIN > limit:
				name.text = str(Catalogue.AFFIX_NAMES.get(str(affix.id),""))
				end = AFFIX_TEXT_X+text_width(name,AFFIX_FONT)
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
	var title: Label = outlined(label(group,TOTALS_TITLE,TOTALS_TITLE_RECT.position,TOTALS_TITLE_RECT.size,TOTALS_TITLE_FONT,TOTALS_INK))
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

## Bandeau du boss (v0.321, maquette d56b1ee3) : cœur devant les PV, alignés à droite en x = 448 (14 px, réduits jusqu'à 11 px pour tenir en 126 px) ;
## tour devant la perte de la forteresse si le boss passe ; badge « Défaite » de 77 × 20 px seulement si cette perte est fatale. Jauge et portrait inchangés.
const BOSS_ICON := Vector2(16,16)
const BOSS_VALUE_RIGHT := 448.0
const BOSS_VALUE_MAX := 126.0
const BOSS_VALUE_SIZES: Array[int] = [14,13,12,11]
const BOSS_VALUE_SUFFIX := " PV"
const BOSS_VALUE_INK := Color("e3ebdf")
const BOSS_HEART_GAP := 21.0 # du bord gauche du cœur au début des PV
const BOSS_HEART_Y := 11.0
const BOSS_TOWER := Vector2(51,49)
const BOSS_THREAT_RECT := Rect2(73,47,274,20)
const BOSS_THREAT_TEXT := "Forteresse −%d PV si le boss passe"
const BOSS_THREAT_INKS: Array[Color] = [Color("e3dfc5"),Color("f3a899")] # survie, défaite
const BOSS_DEFEAT_RECT := Rect2(371,46,77,20)
const BOSS_DEFEAT_STYLE: Array[String] = ["503029","be7967"]
const BOSS_DEFEAT_TEXT := "Défaite"
const BOSS_DEFEAT_FONT := 12
const BOSS_DEFEAT_INK := Color("ffd2c5")

## Cœur, tour et badge « Défaite » (caché) ajoutés au bandeau ; les PV et la perte restent les libellés du bandeau, replacés ici.
static func boss_marks(host: Panel, value: Label, threat: Label) -> Dictionary:
	value.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	value.add_theme_color_override("font_color",BOSS_VALUE_INK)
	threat.vertical_alignment = VERTICAL_ALIGNMENT_CENTER # construit à sa place par `main.gd`
	var heart: TextureRect = icon(host,Vector2(BOSS_VALUE_RIGHT,BOSS_HEART_Y),"pv_16")
	var tower: TextureRect = icon(host,BOSS_TOWER,"forteresse_16")
	var defeat: Panel = panel(host,BOSS_DEFEAT_RECT.position,BOSS_DEFEAT_STYLE)
	defeat.size = BOSS_DEFEAT_RECT.size
	defeat.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var caption: Label = label(defeat,BOSS_DEFEAT_TEXT,Vector2.ZERO,BOSS_DEFEAT_RECT.size,BOSS_DEFEAT_FONT,BOSS_DEFEAT_INK)
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	defeat.hide()
	return {"heart":heart,"tower":tower,"defeat":defeat}

## Taille des PV du boss : 14 px, réduite d'un pixel à la fois jusqu'à 11 px tant que la valeur dépasse 126 px.
static func boss_value_size(font: Font, text: String) -> int:
	for size in BOSS_VALUE_SIZES:
		if font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x <= BOSS_VALUE_MAX: return size
	return BOSS_VALUE_SIZES[-1]

## PV (« 123 / 600 PV »), place du cœur, perte de la forteresse et badge « Défaite ». Rien n'est réécrit quand rien ne change (appelé à chaque image).
static func show_boss(marks: Dictionary, value: Label, threat: Label, health: String, damage: int, fatal: bool) -> void:
	var text: String = health+BOSS_VALUE_SUFFIX
	if value.text != text:
		value.text = text
		var font: Font = value.get_theme_font("font")
		var size: int = boss_value_size(font,text)
		if value.get_theme_font_size("font_size") != size: value.add_theme_font_size_override("font_size",size)
		marks.heart.position.x = BOSS_VALUE_RIGHT-ceilf(font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x)-BOSS_HEART_GAP
	threat.text = BOSS_THREAT_TEXT % damage
	if threat.get_theme_color("font_color") != BOSS_THREAT_INKS[int(fatal)]: threat.add_theme_color_override("font_color",BOSS_THREAT_INKS[int(fatal)])
	marks.defeat.visible = fatal

## Compte à rebours de l'annonce de vague (v0.321, maquette 8e5290e7) : « VAGUE N / 10 » ou « VAGUE FINALE » et le boss, centrés sur la hauteur du
## bandeau ; secondes restantes isolées à droite, dans un cartouche de 70 × 34 px en (438, 4), retiré au départ de la vague.
const NOTICE_TITLE_RECT := Rect2(60,9,446,24) # annonce au départ d'une vague (inchangée)
const NOTICE_DETAIL_TOP := 13.0
const NOTICE_DETAIL_HEIGHT := 18.0
const NOTICE_DETAIL_MARGIN := 14.0 # du bord droit du bandeau
const NOTICE_DETAIL_GAP := 16.0 # entre le titre et le boss
const COUNTDOWN_TITLE_RECT := Rect2(60,8,152,26)
const COUNTDOWN_DETAIL_TOP := 9.0
const COUNTDOWN_DETAIL_HEIGHT := 24.0
const COUNTDOWN_DETAIL_END := 430.0
const COUNTDOWN_BADGE := Rect2(438,4,70,34)
const COUNTDOWN_STYLE: Array[String] = ["3c3020","b4975c"]
const COUNTDOWN_RADIUS := 5
const COUNTDOWN_FONT := 20
const COUNTDOWN_INK := Color("ffe2a3")
const COUNTDOWN_TEXT := "%d s"

static func countdown_badge(notice: Panel) -> Panel:
	var badge: Panel = panel(notice,COUNTDOWN_BADGE.position,COUNTDOWN_STYLE,COUNTDOWN_RADIUS)
	badge.size = COUNTDOWN_BADGE.size
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var seconds: Label = label(badge,"",Vector2.ZERO,COUNTDOWN_BADGE.size,COUNTDOWN_FONT,COUNTDOWN_INK)
	seconds.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	seconds.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	badge.hide()
	return badge

## Titre et boss de l'annonce : à la place d'origine au départ d'une vague ; pendant le compte à rebours, centrés et arrêtés avant le cartouche.
static func place_notice_text(notice: Panel, title: Label, detail: Label, countdown: bool) -> void:
	var area: Rect2 = COUNTDOWN_TITLE_RECT if countdown else NOTICE_TITLE_RECT
	var alignment: VerticalAlignment = VERTICAL_ALIGNMENT_CENTER if countdown else VERTICAL_ALIGNMENT_TOP
	title.position = area.position
	title.size = area.size
	title.vertical_alignment = alignment
	var width: float = title.get_theme_font("font").get_string_size(title.text,HORIZONTAL_ALIGNMENT_LEFT,-1,title.get_theme_font_size("font_size")).x
	detail.position = Vector2(area.position.x+width+NOTICE_DETAIL_GAP,COUNTDOWN_DETAIL_TOP if countdown else NOTICE_DETAIL_TOP)
	detail.size = Vector2((COUNTDOWN_DETAIL_END if countdown else notice.size.x-NOTICE_DETAIL_MARGIN)-detail.position.x,COUNTDOWN_DETAIL_HEIGHT if countdown else NOTICE_DETAIL_HEIGHT)
	detail.vertical_alignment = alignment

static func show_countdown(badge: Panel, seconds: int) -> void:
	var text: String = COUNTDOWN_TEXT % seconds
	var caption: Label = badge.get_child(0)
	if caption.text != text: caption.text = text
	badge.show()

## Décompte suspendu entre deux vagues (v0.321, maquette 18f6bda1) : dans la spécialisation, 174 × 58 px en (207, 12) ; dans les bonus (liste ou détail),
## 200 × 58 px en (852, 20), ou 12 px à gauche de « Fermer » quand ce bouton occupe l'en-tête. Deux traits de pause, la vague suspendue, les secondes
## gardées et la condition de reprise. Ne capte pas la souris.
const PAUSE_SPECIALISATION := Rect2(207,12,174,58)
const PAUSE_BONUSES := Rect2(852,20,200,58)
const PAUSE_CLOSE_GAP := 12.0
const PAUSE_HEADER_LIMIT := 60.0 # « Fermer » au-dessus de cette hauteur : il occupe l'en-tête
const PAUSE_STYLE: Array[String] = ["22382f","628378"]
const PAUSE_RADIUS := 5
const PAUSE_BARS: Array[Rect2] = [Rect2(10,11,3,12),Rect2(16,11,3,12)]
const PAUSE_BAR_INK := Color("bed9ca")
const PAUSE_TITLE := "Vague %d en pause"
const PAUSE_SECONDS: Array[String] = ["%d s restante","%d s restantes"] # singulier pour 1 s (la maquette n'a que des cas au pluriel)
const PAUSE_HINTS: Array[String] = ["Reprise à la fermeture","Reprise en fermant les bonus"] # spécialisation, bonus
## Lignes : x, y, marge retirée de la largeur, hauteur, taille et encre.
const PAUSE_LINES: Array = [[27,4,35,23,14,"dfebd7"],[9,24,18,15,11,"e2debe"],[9,39,18,16,11,"bad0c4"]]

static func pause_badge(host: Control, bonuses: bool) -> Panel:
	var area: Rect2 = PAUSE_BONUSES if bonuses else PAUSE_SPECIALISATION
	var badge: Panel = panel(host,area.position,PAUSE_STYLE,PAUSE_RADIUS)
	badge.size = area.size
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for bar in PAUSE_BARS:
		var stripe := ColorRect.new()
		stripe.color = PAUSE_BAR_INK
		stripe.position = bar.position
		stripe.size = bar.size
		stripe.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge.add_child(stripe)
	for line in PAUSE_LINES:
		var caption: Label = label(badge,"",Vector2(line[0],line[1]),Vector2(area.size.x-line[2],line[3]),line[4],Color(line[5]))
		caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	(badge.get_child(4) as Label).text = PAUSE_HINTS[int(bonuses)]
	badge.hide()
	return badge

## Place du repère dans les bonus : à gauche de « Fermer » s'il est dans l'en-tête, sinon en (852, 20).
static func pause_position(close: Control) -> Vector2:
	if close.visible and close.position.y < PAUSE_HEADER_LIMIT: return Vector2(close.position.x-PAUSE_BONUSES.size.x-PAUSE_CLOSE_GAP,PAUSE_BONUSES.position.y)
	return PAUSE_BONUSES.position

static func show_pause(badge: Panel, wave: int, seconds: int) -> void:
	var texts: Array[String] = [PAUSE_TITLE % wave,PAUSE_SECONDS[int(seconds > 1)] % seconds]
	for index in range(2):
		var caption: Label = badge.get_child(2+index)
		if caption.text != texts[index]: caption.text = texts[index]
	var host: Node = badge.get_parent()
	if badge.get_index() != host.get_child_count()-1: host.move_child(badge,-1) # au-dessus de ce que la fenêtre a ajouté depuis
	badge.show()

## Partenaires de synergie (v0.321, maquette 23b43e68) : sous le plateau, « Synergies » puis un portrait par défenseur réellement lié au défenseur
## sélectionné (deux exemplaires, deux cadres), 74 px avant le premier cadre, cadres de 30 × 28 px tous les 36 px, image de 26 × 26 px ; filet doré
## pour la proximité, bleu pour la spécialisation ; les deux liens : cadre doré et filet bleu en bas. Le partenaire encore à recruter reste écrit à la suite.
const SYNERGY_TITLE := "Synergies"
const SYNERGY_TITLE_SIZE := Vector2(70,24)
const SYNERGY_FONT := 13
const SYNERGY_TITLE_INK := Color("d9e8d9")
const SYNERGY_FIRST := 74.0
const SYNERGY_STEP := 36.0
const SYNERGY_FRAME := Rect2(0,-2,30,28)
const SYNERGY_PICTURE := Rect2(2,1,26,26)
const SYNERGY_FILL := "192c28"
const PROXIMITY := 1
const SPECIALISATION := 2
const SYNERGY_EDGES := {1:"e1bb70",2:"8cbde0",3:"e1bb70"} # proximité, spécialisation, les deux
const SYNERGY_BOTH := Rect2(3,25,24,2)
const SYNERGY_BOTH_INK := Color("8cbde0")
const SYNERGY_DETAIL_GAP := 6.0
const SYNERGY_DETAIL_INK := Color("a3b8ad")

## Emplacements liés au défenseur de `slot`, dans l'ordre des règles (proximité puis spécialisations), avec la nature du lien (1, 2 ou 3).
static func synergy_partners(model: RefCounted, slot: int) -> Dictionary:
	var partners := {}
	for rule in Campaign.PROXIMITY+Campaign.SPECIALISATIONS:
		for partner in model.synergy_partners(slot,rule):
			partners[partner] = int(partners.get(partner,0)) | (SPECIALISATION if rule.has("branches") else PROXIMITY)
	return partners

static func synergy_row(parent: Label, model: RefCounted, partners: Dictionary, detail: String) -> Control:
	var row := Control.new()
	parent.add_child(row)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	outlined(label(row,SYNERGY_TITLE,Vector2.ZERO,SYNERGY_TITLE_SIZE,SYNERGY_FONT,SYNERGY_TITLE_INK))
	var x: float = SYNERGY_FIRST
	for partner in partners:
		var bond: int = int(partners[partner])
		var frame: Panel = panel(row,Vector2(x,SYNERGY_FRAME.position.y),[SYNERGY_FILL,SYNERGY_EDGES[bond]])
		frame.size = SYNERGY_FRAME.size
		frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		picture(frame,SYNERGY_PICTURE,Portraits.unit(int(model.defenders[partner].type)))
		if bond == PROXIMITY | SPECIALISATION:
			var stripe := ColorRect.new()
			frame.add_child(stripe)
			stripe.mouse_filter = Control.MOUSE_FILTER_IGNORE
			stripe.position = SYNERGY_BOTH.position
			stripe.size = SYNERGY_BOTH.size
			stripe.color = SYNERGY_BOTH_INK
		x += SYNERGY_STEP
	if not detail.is_empty():
		outlined(label(row,detail,Vector2(x+SYNERGY_DETAIL_GAP,0),Vector2(parent.size.x-x-SYNERGY_DETAIL_GAP,SYNERGY_TITLE_SIZE.y),SYNERGY_FONT,SYNERGY_DETAIL_INK))
	return row
