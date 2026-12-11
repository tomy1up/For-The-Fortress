extends RefCounted
## Détail d'une offre de bonus (v0.313), reprise de cinq maquettes de Codex acceptées pour le prototype par le porteur le 5 décembre 2026 :
## pictogrammes à côté du titre (e7e3fd30), une ligne par défenseur (d6132c0b), prix des prochains achats (6abb1d1b), PV de la forteresse (c4c22ce5)
## et or de combat versé au choix (1d671b4d). Rendu seulement : la fiche lit l'aperçu du modèle (`bonus_preview`) sans rien changer.
## v0.314 : encarts de forteresse et d'économie (Intérêts, Réparations, Pacte de sang, Herse, Muraille vivante, Dernier souffle) dans `offer_cartouches.gd`.
## v0.315 : aperçus sur la miniature (Forge ardente, Promotion, Ascension, zones d'effet) dans `offer_maps.gd`.
## v0.316 : exemples calculés par le jeu dans `offer_examples.gd` ; v0.317 : Frénésie sanguinaire, Moral montant et Rage du désespoir dans `offer_growth.gd`.
## v0.318 : placement (Formation serrée, Francs-tireurs) et composition de la défense (Armée variée, Doctrine unique, Supériorité numérique) dans `offer_deployment.gd`.
## v0.319 : ennemis visés (Chasse aux colosses, Chasseurs de rapides, Briseurs de hordes, Tueur de géants) et ralentis (Chausse-trappes, Temps suspendu) dans `offer_enemies.gd`.
## v0.320 : Hiver éternel (distance parcourue en 5 s) dans `offer_enemies.gd`.
## Valeurs reprises des ateliers de Codex ; libellés construits dans l'ordre de `_label` de `main.gd` (taille posée avant la police).
const Model = preload("res://scripts/valley_model.gd")
const Portraits = preload("res://scripts/portraits.gd")
const Parts = preload("res://scripts/mission_marks.gd")
const Cartouches = preload("res://scripts/offer_cartouches.gd")
const OfferMaps = preload("res://scripts/offer_maps.gd")
const OfferExamples = preload("res://scripts/offer_examples.gd")
const OfferGrowth = preload("res://scripts/offer_growth.gd")
const OfferDeployment = preload("res://scripts/offer_deployment.gd")
const OfferEnemies = preload("res://scripts/offer_enemies.gd")
const OfferSeal = preload("res://scripts/offer_seal.gd")

## Pictogrammes de l'offre (bande de cases de 32 px des cartes) : 20 px après la largeur mesurée du titre, 2 px plus bas.
const STRIP_GAP := 20.0
const STRIP_DROP := 2.0

## Zone d'aperçu : titres propres aux prix et à l'or ; rappel des achats déjà payés à droite du titre, en 14 px.
const TITLE_PRICES := "Prix des prochains achats"
const TITLE_GOLD := "Or de combat"
const PAID_NOTE := "Achats déjà payés inchangés."
const PAID_NOTE_RECT := Rect2(636,202,416,24)
const PAID_NOTE_FONT := 14
const PAID_NOTE_INK := Color("a8bdb0")
const SHEET_WIDTH := 994.0
const BETTER_INK := Color("c1dba3") # avantage
const WORSE_INK := Color("f5b09f") # contrepartie
const SAME_INK := Color("b1c5b9")
const ARROW_INK := Color("c7d0c4")
const LABEL_INK := Color("e0dbbf")
const CAPTION_INK := Color("d4c195")
const TILE_COLOR := Color("172e27")

## Une ligne par défenseur : 58 px au pas de 64 px (48 px de plus par rangée de valeurs au-delà de cinq), fonds alternés ;
## portrait 40 × 44, nom en 15 px ; valeurs au pas de 154 px : libellé en 13 px, « avant → » en 16 px, nouvelle valeur verte ou corail.
## Noms des défenseurs (v0.322, maquette 1671ac6e de Codex acceptée pour le prototype par le porteur le 10 décembre 2026) : 194 px pour le nom
## à x = 56, valeurs à partir de x = 258 au pas de 144 px, 140 px utiles par colonne ; le nom le plus long (191 px) tient sur une ligne.
const ROW_WIDTH := 988.0
const ROW_HEIGHT := 58.0
const ROW_GAP := 6.0
const ROW_COLORS: Array[String] = ["172e27","142920"]
const ROW_PORTRAIT := Rect2(7,7,40,44)
const ROW_NAME := Rect2(56,8,194,42)
const ROW_NAME_FONT := 15
const METRIC_X := 258.0
const METRIC_STEP := 144.0
const METRIC_COLUMNS := 5
const METRIC_LINE := 48.0
const METRIC_TOP := 8.0
const METRIC_WIDTH := 140.0
const METRIC_NAME_HEIGHT := 19.0
const METRIC_NAME_FONT := 13
const METRIC_VALUE_WIDTH := 140.0
const METRIC_VALUE_HEIGHT := 23.0
const METRIC_VALUE_FONT := 16
const METRIC_ARROW := "  →  "
## Paragraphes avant les lignes (conditions, cibles) : 15 px, 14 px entre eux.
const PARAGRAPH_FONT := 15
const PARAGRAPH_INK := Color("bbcbbf")
const PARAGRAPH_SIZE := Vector2(994,100)
const PARAGRAPH_GAP := 14.0

## Prix : deux colonnes de cadres de 476 × 34 px au pas de 501 px, rangées au pas de 37 px (35 px sous l'or versé) ;
## en-tête de colonne (pictogramme 24 px, titre en 17 px), portrait 28 × 30 par recrue, prix avant, flèche, prix après.
const PRICE_COLUMN := 501.0
const PRICE_TILE := Vector2(476,34)
const PRICE_ROWS_TOP := 29.0
const PRICE_PITCH := 37.0
const PRICE_PITCH_UNDER_GOLD := 35.0
const PRICE_ICON := 24.0
const PRICE_HEADER_X := 34.0
const PRICE_HEADER_SIZE := Vector2(445,24)
const PRICE_HEADER_FONT := 17
const PRICE_PORTRAIT := Rect2(5,2,28,30)
const PRICE_NAME := Rect2(38,6,235,24)
const PRICE_NAME_FONT := 15
const PRICE_BEFORE := Rect2(275,5,50,25)
const PRICE_ARROW := Rect2(337,5,25,25)
const PRICE_AFTER := Rect2(371,5,96,25)
const PRICE_FONT := 16
const PRICE_SECTIONS: Array = [["Recrutement","prix_recrue_24"],["Améliorations","prix_amelioration_24"]]
const UPGRADE_NAMES: Array[String] = ["Niveau 2","Niveau 3","Spécialisation"]

## Or de combat : cartouche de 36 px (solde, versement en doré, nouveau solde), pièces 24 px en (10, 6), textes en 16 px mesurés ;
## 7 px avant les prix de Fortune royale.
const GOLD_HEIGHT := 36.0
const GOLD_SPACE := 43.0
const GOLD_ONLY_HEIGHT := 42.0
const GOLD_ICON := Rect2(10,6,24,24)
const GOLD_TEXT_X := 44.0
const GOLD_TEXT_Y := 7.0
const GOLD_TEXT_HEIGHT := 23.0
const GOLD_FONT := 16
const GOLD_TEXT_GAP := 14.0
const GOLD_SIGN := Vector2(17,22)
const GOLD_SIGN_STEP := 29.0
const GOLD_STYLE: Array[String] = ["252e24","70613e"]
const GOLD_PAID_INK := Color("f5d490")
const GOLD_TEXTS: Array[String] = ["%d or en réserve","%d or","%d or après le choix"]

## PV de la forteresse : deux cadres de 307 × 65 px (avant à x = 0, après à x = 365) sur une échelle commune de 282 px, flèche en 21 px ;
## 82 px réservés avant les autres effets.
const GAUGE_TILE := Vector2(307,65)
const GAUGE_STEP := 365.0
const GAUGE_SPACE := 82.0
const GAUGE_ICON := Rect2(11,10,24,24)
const GAUGE_CAPTION := Rect2(45,12,128,22)
const GAUGE_CAPTION_FONT := 15
const GAUGE_CAPTIONS: Array[String] = ["Actuel","Après le choix"]
const GAUGE_COUNT := Rect2(178,10,116,28)
const GAUGE_COUNT_FONT := 18
const GAUGE_TRACK := Rect2(12,46,282,7)
const GAUGE_TRACK_COLOR := Color("4a5c50")
const GAUGE_BEFORE_INK := Color("a7bf81")
const GAUGE_ARROW := Rect2(329,18,32,26)
const GAUGE_ARROW_FONT := 21
const HP_PARAGRAPH := "PV actuels : "
const GOLD_PARAGRAPH := "Or : "

## Place de la bande des pictogrammes, dans le parent du titre.
static func strip_position(title: Label) -> Vector2:
	var width: float = title.get_theme_font("font").get_string_size(title.text,HORIZONTAL_ALIGNMENT_LEFT,-1,title.get_theme_font_size("font_size")).x
	return title.position+Vector2(ceilf(width)+STRIP_GAP,STRIP_DROP)

static func gold_paid(preview: Dictionary) -> int:
	return int(preview.get("gold_after",0))-int(preview.get("gold_before",0))

static func prices_change(entries: Array) -> bool:
	return entries.any(func(value: Dictionary) -> bool: return int(value.before) != int(value.after))

static func fortress_changes(preview: Dictionary) -> bool:
	return preview.has("hp_before") and (int(preview.hp_before) != int(preview.hp_after) or int(preview.max_before) != int(preview.max_after))

## Fiche de l'aperçu d'une offre, ou rien si la présentation en texte suffit ({"sheet": null}).
## `units` : un défenseur par entrée, {"type", "level", "branch", "name", "changes": [{"label", "before", "after", "better"}]} ;
## `text` : texte de l'aperçu (paragraphes séparés par une ligne vide, ceux des défenseurs en dernier) ;
## `facts` : valeurs d'un encart de forteresse ou d'économie (`OfferCartouches.facts`, v0.314), {} sans encart.
## Rend {"sheet": Control, "title": titre de la zone ("" : titre ordinaire), "note": rappel des achats déjà payés}.
static func build(preview: Dictionary, units: Array, text: String, facts: Dictionary = {}) -> Dictionary:
	var result: Dictionary = {"sheet":null,"title":"","note":false}
	if preview.is_empty(): return result
	var kind: String = str(facts.get("kind",""))
	if kind in Cartouches.ALONE or kind in OfferMaps.ALONE or kind in OfferExamples.ALONE or kind in OfferGrowth.ALONE or kind in OfferEnemies.ALONE:
		# Intérêts, Réparations, Herse, Muraille vivante, Dernier souffle (v0.314), Forge ardente et zones d'effet (v0.315),
		# exemples calculés par le jeu (v0.316), Moral montant (v0.317), ennemis visés et ralentissements (v0.319), Hiver éternel (v0.320) : l'encart remplace la description, déjà écrite au-dessus.
		var alone := Control.new()
		alone.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var mapped: bool = kind in OfferMaps.ALONE
		var example: bool = kind in OfferExamples.ALONE
		var growth: bool = kind in OfferGrowth.ALONE
		var enemy: bool = kind in OfferEnemies.ALONE
		alone.custom_minimum_size = Vector2(SHEET_WIDTH,OfferMaps.draw(alone,facts) if mapped else OfferExamples.draw(alone,facts) if example else OfferGrowth.draw(alone,facts) if growth else OfferEnemies.draw(alone,facts) if enemy else Cartouches.draw(alone,facts))
		result.sheet = alone
		result.title = OfferMaps.TITLES[kind] if mapped else OfferExamples.TITLES[kind] if example else OfferGrowth.TITLES[kind] if growth else OfferEnemies.TITLES[kind] if enemy else Cartouches.TITLES[kind]
		return result
	var levels: bool = kind == OfferMaps.LEVELS
	var pact: bool = kind == Cartouches.PACT
	var above: bool = kind in OfferGrowth.ABOVE
	var placed: bool = kind == OfferDeployment.PLACEMENT
	var composed: bool = kind in OfferDeployment.ABOVE
	var aimed: bool = kind == OfferEnemies.DAMAGE_TARGETS
	var sealed: bool = kind == OfferSeal.SEAL
	var paid: bool = gold_paid(preview) > 0
	var recruits: bool = prices_change(preview.get("purchases",[]))
	var upgrades: bool = prices_change(preview.get("upgrades",[]))
	var gauges: bool = fortress_changes(preview)
	if not (paid or recruits or upgrades or gauges or pact or above or placed or composed or aimed or sealed or levels or not units.is_empty()): return result
	var sheet := Control.new()
	sheet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sheet.custom_minimum_size = Vector2(SHEET_WIDTH,0)
	result.sheet = sheet
	var top: float = 0.0
	if paid:
		gold_receipt(sheet,int(preview.gold_before),int(preview.gold_after))
		result.title = TITLE_GOLD
		sheet.custom_minimum_size.y = GOLD_ONLY_HEIGHT
		top = GOLD_SPACE
	if recruits or upgrades:
		# Prix : seuls les cadres des prix ; le texte de l'aperçu ne fait que les répéter.
		sheet.custom_minimum_size.y = price_columns(sheet,preview,top,recruits,upgrades,PRICE_PITCH_UNDER_GOLD if paid else PRICE_PITCH)
		if not paid: result.title = TITLE_PRICES
		result.note = true
		return result
	if gauges:
		hp_gauges(sheet,preview,top)
		top += GAUGE_SPACE
	if pact:
		# Pacte de sang (v0.314, maquette 2db2a195) : PV de fin de vague au-dessus des défenseurs, 82 px réservés.
		Cartouches.pact(sheet,facts,top)
		sheet.custom_minimum_size.y = top+Cartouches.PACT_TILE.y
		top += Cartouches.PACT_SPACE
	if above:
		# Frénésie sanguinaire et Rage du désespoir (v0.317, maquettes c95fe853 et 8a40f08c) : encart au-dessus des défenseurs, 124 et 155 px réservés.
		OfferGrowth.draw_above(sheet,facts,top)
		sheet.custom_minimum_size.y = top+OfferGrowth.HEIGHTS[kind]
		top += OfferGrowth.SPACES[kind]
	if composed:
		# Armée variée, Doctrine unique et Supériorité numérique (v0.318, maquette 743c0097) : ce que le bonus compte, au-dessus des défenseurs, 157 px réservés.
		result.title = OfferDeployment.TITLES[kind]
		OfferDeployment.composition(sheet,facts,top)
		sheet.custom_minimum_size.y = top+OfferDeployment.COMPOSITION_HEIGHT
		top += OfferDeployment.COMPOSITION_SPACE
	if aimed:
		# Chasse aux colosses (v0.319, maquette 479d1833) : ennemis visés dans les vagues restantes en tête, puis « Dégâts par défenseur » et les lignes des défenseurs
		# (ou le reste du texte, toujours présent) 40 px sous la liste, qui donnent la hauteur de la fiche.
		result.title = OfferEnemies.TITLES[kind]
		top = OfferEnemies.damage_targets(sheet,facts)
	if sealed:
		# Sceau des anciens (v0.322, maquette 450658d4) : cadres des rappels et du gain, affixe du biome, puis les lignes des défenseurs dont les dégâts changent,
		# 196 px au moins ; sans ligne, les cadres seuls (la description est déjà écrite au-dessus).
		result.title = OfferSeal.TITLE
		top = OfferSeal.draw(sheet,facts)
		sheet.custom_minimum_size.y = OfferSeal.HEIGHT
		if units.is_empty() or int(facts.gain) <= 0: return result
	if placed:
		# Formation serrée et Francs-tireurs (v0.318, maquette 0e146cdd) : miniature, bénéficiaires et gain, puis les lignes des défenseurs concernés
		# sous la légende des statistiques ; sans bénéficiaire, la miniature seule.
		result.title = OfferDeployment.TITLES[kind]
		top = OfferDeployment.placement(sheet,facts)
		sheet.custom_minimum_size.y = OfferDeployment.PLACEMENT_HEIGHT
		if facts.targets.is_empty(): return result
	if levels:
		# Promotion et Ascension (v0.315, maquette 750bfbf9) : défenseurs améliorés et leurs emplacements, puis leurs lignes sous la légende des statistiques ;
		# sans bénéficiaire, la phrase d'explication remplace le texte.
		result.title = OfferMaps.levels_title(facts)
		top = OfferMaps.levels(sheet,facts)
		sheet.custom_minimum_size.y = OfferMaps.LEVELS_HEIGHT
		if facts.targets.is_empty(): return result
	var paragraphs: Array[String] = []
	for paragraph in text.split("\n\n"): paragraphs.append(paragraph)
	var head: Array[String] = []
	for number in range(paragraphs.size()-units.size()):
		var paragraph: String = paragraphs[number]
		if (gauges and paragraph.begins_with(HP_PARAGRAPH)) or (paid and paragraph.begins_with(GOLD_PARAGRAPH)): continue
		head.append(paragraph)
	if units.is_empty():
		# Sans défenseur concerné : le reste du texte de l'aperçu, sous les jauges ou l'encart du Pacte, de Frénésie, de Rage, de la composition ou des ennemis visés.
		if not head.is_empty():
			var rest: Label = wrapped_label(sheet,"\n\n".join(head),Rect2(0,top,SHEET_WIDTH,0),PARAGRAPH_FONT,PARAGRAPH_INK)
			# Hauteur du libellé : calculée hors de l'arbre, elle couvre toujours ses lignes une fois affiché (au pixel près, jamais moins).
			sheet.custom_minimum_size.y = top+rest.size.y
		return result
	sheet.custom_minimum_size.y = maxf(unit_rows(sheet,head,units,top),OfferSeal.HEIGHT if sealed else 0.0)
	return result

## Paragraphes puis une ligne par défenseur, à partir de `top` ; rend la hauteur occupée.
static func unit_rows(sheet: Control, head: Array[String], units: Array, top: float) -> float:
	for paragraph in head:
		var preview: Label = Parts.label(sheet,paragraph,Vector2(0,top),PARAGRAPH_SIZE,PARAGRAPH_FONT,PARAGRAPH_INK)
		top += ceilf(preview.get_theme_font("font").get_height(PARAGRAPH_FONT))*paragraph.split("\n").size()+PARAGRAPH_GAP
	for rank in range(units.size()):
		var unit: Dictionary = units[rank]
		var changes: Array = unit.changes
		var cell := Panel.new()
		cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell.position = Vector2(0,top)
		cell.size = Vector2(ROW_WIDTH,ROW_HEIGHT+METRIC_LINE*floorf(float(changes.size()-1)/float(METRIC_COLUMNS)))
		var style := StyleBoxFlat.new()
		style.bg_color = Color(ROW_COLORS[rank%2])
		style.set_corner_radius_all(4)
		cell.add_theme_stylebox_override("panel",style)
		cell.set_meta("slot",int(unit.get("slot",-1)))
		sheet.add_child(cell)
		var portrait := Portraits.Portrait.new(ROW_PORTRAIT)
		cell.add_child(portrait)
		Portraits.show_unit(portrait,int(unit.type),int(unit.level),int(unit.get("branch",-1)))
		wrapped_label(cell,str(unit.name),ROW_NAME,ROW_NAME_FONT,LABEL_INK)
		for index in range(changes.size()):
			metric(cell,Vector2(METRIC_X+METRIC_STEP*(index%METRIC_COLUMNS),METRIC_TOP+METRIC_LINE*floorf(float(index)/float(METRIC_COLUMNS))),changes[index])
		top += cell.size.y+ROW_GAP
	return top

## Libellé à la ligne dans `area` : le retour à la ligne est posé avant la taille, sinon la largeur resterait celle du texte sur une ligne
## (fiche construite hors de l'arbre). Depuis la v0.322, les 194 px du nom suffisent à tous les défenseurs ; un nom plus long passerait encore à la ligne.
static func wrapped_label(parent: Control, text: String, area: Rect2, font_size: int, color: Color) -> Label:
	var result := Label.new()
	result.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	result.add_theme_font_size_override("font_size",font_size)
	result.add_theme_color_override("font_color",color)
	result.mouse_filter = Control.MOUSE_FILTER_IGNORE
	result.text = text
	result.position = area.position
	result.size = area.size
	parent.add_child(result)
	return result

## Une valeur changée : libellé, « avant → » puis la nouvelle valeur, verte si elle avantage le défenseur, corail sinon.
static func metric(cell: Control, at: Vector2, change: Dictionary) -> void:
	Parts.label(cell,str(change.label),at,Vector2(METRIC_WIDTH,METRIC_NAME_HEIGHT),METRIC_NAME_FONT,CAPTION_INK)
	var lead: String = str(change.before)+METRIC_ARROW
	var start: Label = Parts.label(cell,lead,at+Vector2(0,METRIC_NAME_HEIGHT),Vector2(METRIC_VALUE_WIDTH,METRIC_VALUE_HEIGHT),METRIC_VALUE_FONT,SAME_INK)
	var measured: float = start.get_theme_font("font").get_string_size(lead,HORIZONTAL_ALIGNMENT_LEFT,-1,METRIC_VALUE_FONT).x
	Parts.label(cell,str(change.after),at+Vector2(measured,METRIC_NAME_HEIGHT),Vector2(METRIC_WIDTH-measured,METRIC_VALUE_HEIGHT),METRIC_VALUE_FONT,BETTER_INK if change.better else WORSE_INK)

## Colonnes des prix des recrues et des améliorations, celles dont un prix change ; une seule colonne part de x = 0. Rend la hauteur occupée.
static func price_columns(sheet: Control, preview: Dictionary, top: float, recruits: bool, upgrades: bool, pitch: float) -> float:
	if recruits:
		price_header(sheet,Vector2(0,top),0)
		for index in range(preview.purchases.size()):
			var value: Dictionary = preview.purchases[index]
			price_row(sheet,Vector2(0,top+PRICE_ROWS_TOP+pitch*index),str(Model.ROSTER[value.type].name),value)
	if upgrades:
		var x: float = PRICE_COLUMN if recruits else 0.0
		price_header(sheet,Vector2(x,top),1)
		for index in range(preview.upgrades.size()):
			price_row(sheet,Vector2(x,top+PRICE_ROWS_TOP+pitch*index),UPGRADE_NAMES[index],preview.upgrades[index])
	var rows: int = maxi(preview.purchases.size() if recruits else 0,preview.upgrades.size() if upgrades else 0)
	return top+PRICE_ROWS_TOP+pitch*rows

static func price_header(sheet: Control, at: Vector2, section: int) -> void:
	Parts.picture(sheet,Rect2(at,Vector2(PRICE_ICON,PRICE_ICON)),Portraits.icon(PRICE_SECTIONS[section][1]))
	Parts.label(sheet,PRICE_SECTIONS[section][0],at+Vector2(PRICE_HEADER_X,0),PRICE_HEADER_SIZE,PRICE_HEADER_FONT,LABEL_INK)

## Un prix : nom (et portrait pour une recrue), prix actuel, flèche, nouveau prix vert s'il baisse, corail s'il monte.
static func price_row(sheet: Control, at: Vector2, title: String, value: Dictionary) -> void:
	var face := Panel.new()
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	face.position = at
	face.size = PRICE_TILE
	var style := StyleBoxFlat.new()
	style.bg_color = TILE_COLOR
	style.set_corner_radius_all(4)
	face.add_theme_stylebox_override("panel",style)
	sheet.add_child(face)
	Parts.label(face,title,PRICE_NAME.position,PRICE_NAME.size,PRICE_NAME_FONT,LABEL_INK)
	var before: Label = Parts.label(face,str(value.before),PRICE_BEFORE.position,PRICE_BEFORE.size,PRICE_FONT,SAME_INK)
	before.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	Parts.label(face,"→",PRICE_ARROW.position,PRICE_ARROW.size,PRICE_FONT,ARROW_INK)
	var after: int = int(value.after)
	Parts.label(face,"%d or" % after,PRICE_AFTER.position,PRICE_AFTER.size,PRICE_FONT,BETTER_INK if after < int(value.before) else WORSE_INK if after > int(value.before) else SAME_INK)
	if value.has("type"):
		var portrait := Portraits.Portrait.new(PRICE_PORTRAIT)
		face.add_child(portrait)
		Portraits.show_unit(portrait,int(value.type),1)

## Cartouche de l'or versé : solde, « + », versement en doré, « → », solde après le choix ; largeur mesurée.
static func gold_receipt(sheet: Control, before: int, after: int) -> Panel:
	var receipt := Panel.new()
	receipt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	receipt.size = Vector2(0,GOLD_HEIGHT)
	var skin := StyleBoxFlat.new()
	skin.bg_color = Color(GOLD_STYLE[0])
	skin.border_color = Color(GOLD_STYLE[1])
	skin.set_border_width_all(1)
	skin.set_corner_radius_all(4)
	receipt.add_theme_stylebox_override("panel",skin)
	sheet.add_child(receipt)
	Parts.picture(receipt,GOLD_ICON,Portraits.icon("or_24"))
	var values: Array[int] = [before,after-before,after]
	var x: float = GOLD_TEXT_X
	for index in range(3):
		var item: Label = Parts.label(receipt,GOLD_TEXTS[index] % values[index],Vector2(x,GOLD_TEXT_Y),Vector2(1,GOLD_TEXT_HEIGHT),GOLD_FONT,GOLD_PAID_INK if index == 1 else LABEL_INK)
		var width: float = ceilf(item.get_theme_font("font").get_string_size(item.text,HORIZONTAL_ALIGNMENT_LEFT,-1,GOLD_FONT).x)
		item.size.x = width+2
		x += width+GOLD_TEXT_GAP
		if index < 2:
			Parts.label(receipt,"+" if index == 0 else "→",Vector2(x,GOLD_TEXT_Y),GOLD_SIGN,GOLD_FONT,CAPTION_INK)
			x += GOLD_SIGN_STEP
	receipt.size.x = x
	return receipt

## Jauges des PV avant et après le choix, sur l'échelle du plus grand des deux maximums.
static func hp_gauges(sheet: Control, preview: Dictionary, top: float = 0.0) -> void:
	var scale: int = maxi(int(preview.max_before),int(preview.max_after))
	gauge(sheet,Vector2(0,top),int(preview.hp_before),int(preview.max_before),scale,0,GAUGE_BEFORE_INK)
	Parts.label(sheet,"→",GAUGE_ARROW.position+Vector2(0,top),GAUGE_ARROW.size,GAUGE_ARROW_FONT,ARROW_INK)
	gauge(sheet,Vector2(GAUGE_STEP,top),int(preview.hp_after),int(preview.max_after),scale,1,WORSE_INK if int(preview.hp_after) < int(preview.hp_before) else BETTER_INK)

static func gauge(sheet: Control, at: Vector2, hp: int, cap: int, scale: int, caption: int, accent: Color) -> void:
	var box := Panel.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.position = at
	box.size = GAUGE_TILE
	var style := StyleBoxFlat.new()
	style.bg_color = TILE_COLOR
	style.set_corner_radius_all(4)
	box.add_theme_stylebox_override("panel",style)
	sheet.add_child(box)
	Parts.picture(box,GAUGE_ICON,Portraits.icon("pv_24"))
	Parts.label(box,GAUGE_CAPTIONS[caption],GAUGE_CAPTION.position,GAUGE_CAPTION.size,GAUGE_CAPTION_FONT,CAPTION_INK)
	var count: Label = Parts.label(box,"%d / %d PV" % [hp,cap],GAUGE_COUNT.position,GAUGE_COUNT.size,GAUGE_COUNT_FONT,accent)
	count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var limit: float = roundf(GAUGE_TRACK.size.x*cap/scale)
	var track := ColorRect.new()
	track.position = GAUGE_TRACK.position
	track.size = Vector2(limit,GAUGE_TRACK.size.y)
	track.color = GAUGE_TRACK_COLOR
	track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(track)
	var fill := ColorRect.new()
	fill.position = GAUGE_TRACK.position
	fill.size = Vector2(roundf(GAUGE_TRACK.size.x*hp/scale),GAUGE_TRACK.size.y)
	fill.color = accent
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(fill)
