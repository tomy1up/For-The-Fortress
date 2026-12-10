extends RefCounted
## Aperçus sur la miniature du détail des offres (v0.315), repris de trois maquettes de Codex acceptées pour le prototype par le porteur le 5 décembre 2026 :
## Forge ardente (22597391), Promotion et Ascension (750bfbf9), zones d'effet de Dernier rempart, Embuscade et Dernier carré (0aaf160f).
## Lecture seule : le bénéficiaire de la Forge (`forge_target`), les niveaux gratuits (`promoted_level`) et les zones (`zone_rule`) viennent des règles
## que la partie applique. Positions, tailles, polices et teintes reprises des ateliers de Codex ; libellés, images et boutons construits comme dans `main.gd`.
const Model = preload("res://scripts/valley_model.gd")
const Portraits = preload("res://scripts/portraits.gd")
const Parts = preload("res://scripts/mission_marks.gd")
const Miniature = preload("res://scripts/campaign_miniature.gd")

const FORGE := "forge"
const LEVELS := "levels"
const ZONE := "zone"
const CODES: Array[int] = [Model.H_FORGE,Model.B_PROMOTION,Model.B_ASCENSION,Model.B_LAST,Model.B_AMBUSH,Model.H_LAST_SQUARE]
## Aperçus qui forment à eux seuls la fiche, avec le titre propre de la zone ; Promotion et Ascension gardent en dessous les lignes des défenseurs.
const ALONE: Array[String] = [FORGE,ZONE]
const TITLES: Dictionary = {FORGE:"À la prochaine vague gagnée, avec cette défense",ZONE:"Zone d’effet sur le trajet des ennemis"}
const LEVELS_TITLE := "%d défenseur%s amélioré%s dès le choix · Gratuit"
const NO_LEVELS_TITLE := "Aucun défenseur éligible"

const LABEL_INK := Color("e0dbbf")
const CAPTION_INK := Color("d4c195")
const SAME_INK := Color("b1c5b9")
const LEVEL_INK := Color("c4e3a8")
## Cadre de la Forge (fond, bordure de 1 px) et fond des lignes de Promotion et Ascension, coins de 4 px.
const FRAME: Array[String] = ["1d3028","586f55"]

## Repères des emplacements occupés sur la miniature : losange (demi-largeur, demi-hauteur, trait) et point de 4 px,
## doré pour un bénéficiaire, atténué pour les autres défenseurs.
const TARGET_MARK: Array[float] = [9.0,5.2,3.0]
const OTHER_MARK: Array[float] = [6.0,3.2,2.0]
const TARGET_INK := Color("f5cb70")
const OTHER_INK := Color("83ac9d")
const PIN := Vector2(4,4)

## Forge ardente : fiche de 994 × 196 px ; cadre de 445 × 94 px (portrait de 57 × 65 px, nom en 18 px, niveau 24 px et transition en 17 px,
## « Gratuit » en 15 px), miniature de 365 × 186 px à x = 464 ; sans bénéficiaire, pictogramme, raison en 17 px et rappel en 14 px.
const FORGE_SIZE := Vector2(994,196)
const FORGE_TILE := Vector2(445,94)
const FORGE_PORTRAIT := Rect2(15,13,57,65)
const FORGE_NAME := Rect2(90,14,330,25)
const FORGE_ICON := Rect2(90,48,24,24)
const FORGE_LEVEL := Rect2(124,48,150,25)
const FORGE_FREE := Rect2(343,50,80,22)
const FORGE_MAP := Rect2(464,0,365,186)
const FORGE_EMPTY_ICON := Rect2(14,15,24,24)
const FORGE_REASON := Rect2(50,14,375,25)
const FORGE_LATER := Rect2(50,47,375,23)
const FORGE_NOBODY := "Aucun défenseur déployé"
const FORGE_MAXED := "Tous les défenseurs sont au moins niveau 3"
const FORGE_LATER_TEXT := "Une future recrue pourra en bénéficier."
const FREE_TEXT := "Gratuit"
const LEVEL_TEXT := "Niveau %d  →  %d"

## Promotion et Ascension : une ligne de 498 × 35 px par défenseur amélioré au pas de 39 px (portrait de 29 × 33 px, nom et transition en 16 px),
## miniature de 440 × 230 px à x = 525, légende des statistiques en 14 px à y = 248, lignes des défenseurs à partir de y = 278.
const LEVELS_HEIGHT := 234.0
const LEVEL_ROW := Vector2(498,35)
const LEVEL_STEP := 39.0
const LEVEL_PORTRAIT := Rect2(7,1,29,33)
const LEVEL_NAME := Rect2(48,7,245,24)
const LEVEL_CHANGE := Rect2(332,7,153,24)
const LEVELS_MAP := Rect2(525,0,440,230)
const STATS_CAPTION := Rect2(0,248,990,24)
const STATS_CAPTION_TEXT := "Statistiques après amélioration"
const STATS_TOP := 278.0
const NO_LEVELS := Rect2(0,0,970,25)
const NO_LEVELS_TEXT := "Ce bonus s’applique aux défenseurs déjà déployés et admissibles au moment du choix."

## Zones d'effet : fiche de 994 × 244 px ; miniature de 575 × 240 px avec le tracé de la zone (voir `RouteMap`), gain en 23 px, limite en 17 px,
## un bouton de 105 × 36 px par entrée au pas de 116 px sur les cartes à plusieurs entrées, la première choisie à l'ouverture.
const ZONE_SIZE := Vector2(994,244)
const ZONE_MAP := Rect2(0,0,575,240)
const ZONE_GAIN := Rect2(605,12,365,35)
const ZONE_LIMIT := Rect2(605,56,360,30)
const ZONE_INK := Color("a7e4f0")
const ZONE_BUTTON := Rect2(605,111,105,36)
const ZONE_BUTTON_STEP := 116.0
const ENTRY_TEXT := "Entrée %d"
## Boutons d'entrée : styles des boutons de `main.gd` (fond, fond au survol, bordure, bordure au survol, fond désactivé), puis entrée choisie.
const BUTTON_COLORS: Array[String] = ["1c3b31","28493d","3c5a46","738c67","193028"]
const ACTIVE_FRAME: Array[String] = ["264952","a7e4f0"]

## Miniature d'une carte avec la zone d'effet d'un bonus sur la route choisie : tracé de 9 px foncé puis 5 px clair sur la chaussée, sous le décor,
## et point de la limite (5 px foncé, 3 px clair). La zone se mesure sur les distances du plateau, comme la position des ennemis.
class RouteMap extends Miniature:
	const BAND_EDGE := Color("193237")
	const BAND_INK := Color("a7e4f0")
	const PIN_INK := Color("c9f3f8")
	const BAND_WIDTHS: Array[float] = [9.0,5.0]
	const PIN_RADII: Array[float] = [5.0,3.0]
	var selected: int = 0
	var start: float = 0.0
	var end: float = 1.0

	func select(index: int) -> void:
		selected = index
		queue_redraw()

	## Partie de `points` (miniature) entre les parts `from` et `to` de la longueur de `path` (plateau) ; le report est exact, la projection étant affine.
	static func band(points: PackedVector2Array, path: Array, from: float, to: float) -> PackedVector2Array:
		var length := 0.0
		for i in range(1,path.size()): length += Vector2(path[i-1]).distance_to(path[i])
		var clipped := PackedVector2Array()
		var offset := 0.0
		for i in range(1,path.size()):
			var distance := Vector2(path[i-1]).distance_to(path[i])
			var low := maxf(offset,length*from)
			var high := minf(offset+distance,length*to)
			if high > low:
				if clipped.is_empty(): clipped.append(points[i-1].lerp(points[i],(low-offset)/distance))
				clipped.append(points[i-1].lerp(points[i],(high-offset)/distance))
			offset += distance
		return clipped

	## Extrémité de la zone qui marque la limite : sa fin pour une zone au début de la route, son début sinon.
	func limit(highlighted: PackedVector2Array) -> Vector2:
		return highlighted[-1] if start == 0.0 else highlighted[0]

	func highlighted(layout: Dictionary) -> PackedVector2Array:
		var routes: Array = definition.get("routes",[definition])
		if selected >= routes.size() or selected >= layout.paths.size(): return PackedVector2Array()
		return band(layout.paths[selected],routes[selected].path_points,start,end)

	func _draw_route_marks(layout: Dictionary) -> void:
		var shown: PackedVector2Array = highlighted(layout)
		if shown.size() < 2: return
		draw_polyline(shown,BAND_EDGE,BAND_WIDTHS[0],true)
		draw_polyline(shown,BAND_INK,BAND_WIDTHS[1],true)
		var pin: Vector2 = limit(shown)
		draw_circle(pin,PIN_RADII[0],BAND_EDGE,true,-1,true)
		draw_circle(pin,PIN_RADII[1],PIN_INK,true,-1,true)

## Valeurs d'un aperçu pour l'offre `code`, lues sur le modèle ; {} pour les autres offres.
static func facts(code: int, model: RefCounted) -> Dictionary:
	var occupied: Array[int] = []
	for slot in range(model.defenders.size()):
		if not model.defenders[slot].is_empty(): occupied.append(slot)
	var base: Dictionary = {"map":str(model.map_definition.get("id","")),"faction":int(model.faction),"occupied":occupied}
	if code == Model.H_FORGE:
		var target: int = model.forge_target()
		base.merge({"kind":FORGE,"target":target,"unit":unit_of(model.defenders[target],target,int(model.defenders[target].level)+1) if target >= 0 else {}})
		return base
	if code == Model.B_PROMOTION or code == Model.B_ASCENSION:
		var targets: Array[Dictionary] = []
		for slot in occupied:
			var after: int = Model.promoted_level(code,model.defenders[slot])
			if after > 0: targets.append(unit_of(model.defenders[slot],slot,after))
		base.merge({"kind":LEVELS,"targets":targets})
		return base
	var rule: Dictionary = model.zone_rule(code)
	if rule.is_empty(): return {}
	base.merge({"kind":ZONE,"near_entry":bool(rule.near_entry),"threshold":float(rule.threshold),"gain":roundi(float(rule.bonus)*100.0)})
	return base

static func unit_of(defender: Dictionary, slot: int, after: int) -> Dictionary:
	return {"slot":slot,"type":int(defender.type),"level":int(defender.level),"branch":int(defender.get("branch",-1)),"after":after}

## Aperçu seul (Forge, zones) ; rend la hauteur de la fiche.
static func draw(sheet: Control, values: Dictionary) -> float:
	match str(values.kind):
		FORGE: return forge(sheet,values)
		ZONE: return zone(sheet,values)
	return 0.0

static func panel(parent: Control, area: Rect2, fill: String, border: String = "") -> Panel:
	var result := Panel.new()
	result.mouse_filter = Control.MOUSE_FILTER_IGNORE
	result.position = area.position
	result.size = area.size
	var skin := StyleBoxFlat.new()
	skin.bg_color = Color(fill)
	if not border.is_empty():
		skin.border_color = Color(border)
		skin.set_border_width_all(1)
	skin.set_corner_radius_all(4)
	result.add_theme_stylebox_override("panel",skin)
	parent.add_child(result)
	return result

## Miniature de la carte avec un repère par défenseur posé, doré pour ceux de `targets`.
static func marked_map(sheet: Control, area: Rect2, values: Dictionary, targets: Array) -> Control:
	var map := Miniature.new()
	map.position = area.position
	map.size = area.size
	map.faction = int(values.faction)
	sheet.add_child(map)
	map.show_map(str(values.map))
	var layout: Dictionary = map.geometry()
	if layout.is_empty(): return map
	var points: PackedVector2Array = layout.slots
	for slot in values.occupied:
		if slot < points.size(): mark(map,points[slot],slot in targets)
	return map

static func mark(map: Control, point: Vector2, chosen: bool) -> void:
	var shape: Array[float] = TARGET_MARK if chosen else OTHER_MARK
	var ink: Color = TARGET_INK if chosen else OTHER_INK
	var marker := Line2D.new()
	marker.points = PackedVector2Array([point+Vector2(0,-shape[1]),point+Vector2(shape[0],0),point+Vector2(0,shape[1]),point+Vector2(-shape[0],0),point+Vector2(0,-shape[1])])
	marker.default_color = ink
	marker.width = shape[2]
	marker.antialiased = true
	map.add_child(marker)
	var pin := ColorRect.new()
	pin.color = ink
	pin.size = PIN
	pin.position = point-PIN/2
	pin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	map.add_child(pin)

static func portrait(parent: Control, area: Rect2, unit: Dictionary) -> void:
	var picture := Portraits.Portrait.new(area)
	parent.add_child(picture)
	Portraits.show_unit(picture,int(unit.type),int(unit.level),int(unit.branch))

## Forge ardente (H-03) : défenseur qui gagnerait un niveau à la prochaine vague gagnée, déploiement inchangé, et son emplacement ; sinon pourquoi personne.
static func forge(sheet: Control, values: Dictionary) -> float:
	var box: Panel = panel(sheet,Rect2(Vector2.ZERO,FORGE_TILE),FRAME[0],FRAME[1])
	if int(values.target) < 0:
		Parts.picture(box,FORGE_EMPTY_ICON,Portraits.icon("niveau_24"))
		Parts.label(box,FORGE_NOBODY if values.occupied.is_empty() else FORGE_MAXED,FORGE_REASON.position,FORGE_REASON.size,17,CAPTION_INK)
		Parts.label(box,FORGE_LATER_TEXT,FORGE_LATER.position,FORGE_LATER.size,14,SAME_INK)
		return FORGE_SIZE.y
	var unit: Dictionary = values.unit
	portrait(box,FORGE_PORTRAIT,unit)
	Parts.label(box,str(Model.ROSTER[int(unit.type)].name),FORGE_NAME.position,FORGE_NAME.size,18,LABEL_INK)
	Parts.picture(box,FORGE_ICON,Portraits.icon("niveau_24"))
	Parts.label(box,LEVEL_TEXT % [int(unit.level),int(unit.after)],FORGE_LEVEL.position,FORGE_LEVEL.size,17,LEVEL_INK)
	Parts.label(box,FREE_TEXT,FORGE_FREE.position,FORGE_FREE.size,15,LEVEL_INK)
	marked_map(sheet,FORGE_MAP,values,[int(values.target)])
	return FORGE_SIZE.y

## Titre de la zone pour Promotion et Ascension.
static func levels_title(values: Dictionary) -> String:
	var count: int = values.targets.size()
	if count == 0: return NO_LEVELS_TITLE
	var plural: String = "s" if count > 1 else ""
	return LEVELS_TITLE % [count,plural,plural]

## Promotion (R-44) et Ascension (R-55) : défenseurs améliorés dès le choix et leurs emplacements, puis la légende des statistiques ;
## rend le haut des lignes des défenseurs. Sans bénéficiaire : la phrase d'explication seule (rend 0).
static func levels(sheet: Control, values: Dictionary) -> float:
	var targets: Array = values.targets
	if targets.is_empty():
		Parts.label(sheet,NO_LEVELS_TEXT,NO_LEVELS.position,NO_LEVELS.size,16,SAME_INK)
		return 0.0
	var slots: Array[int] = []
	for rank in range(targets.size()):
		var unit: Dictionary = targets[rank]
		var card: Panel = panel(sheet,Rect2(Vector2(0,LEVEL_STEP*rank),LEVEL_ROW),FRAME[0])
		portrait(card,LEVEL_PORTRAIT,unit)
		Parts.label(card,str(Model.ROSTER[int(unit.type)].name),LEVEL_NAME.position,LEVEL_NAME.size,16,LABEL_INK)
		Parts.label(card,LEVEL_TEXT % [int(unit.level),int(unit.after)],LEVEL_CHANGE.position,LEVEL_CHANGE.size,16,LEVEL_INK)
		slots.append(int(unit.slot))
	marked_map(sheet,LEVELS_MAP,values,slots)
	Parts.label(sheet,STATS_CAPTION_TEXT,STATS_CAPTION.position,STATS_CAPTION.size,14,CAPTION_INK)
	return STATS_TOP

## Dernier rempart (R-29), Embuscade (R-30) et Dernier carré (H-15) : partie du trajet où les ennemis subissent le bonus, route par route.
static func zone(sheet: Control, values: Dictionary) -> float:
	var near_entry: bool = bool(values.near_entry)
	var threshold: float = float(values.threshold)
	var map := RouteMap.new()
	map.position = ZONE_MAP.position
	map.size = ZONE_MAP.size
	map.faction = int(values.faction)
	map.start = 0.0 if near_entry else threshold
	map.end = threshold if near_entry else 1.0
	sheet.add_child(map)
	map.show_map(str(values.map))
	Parts.label(sheet,"Dégâts +%d %%" % int(values.gain),ZONE_GAIN.position,ZONE_GAIN.size,23,ZONE_INK)
	Parts.label(sheet,("Avant %d %% du trajet" if near_entry else "Après %d %% du trajet") % roundi(threshold*100),ZONE_LIMIT.position,ZONE_LIMIT.size,17,LABEL_INK)
	var layout: Dictionary = map.geometry()
	var count: int = 0 if layout.is_empty() else layout.paths.size()
	if count > 1:
		var group := ButtonGroup.new()
		for index in range(count): entry_button(sheet,map,group,index)
	return ZONE_SIZE.y

## Bouton d'une entrée, construit comme `_button` de `main.gd`, puis cadre bleu de l'entrée choisie ; un seul choisi à la fois.
static func entry_button(sheet: Control, map: RouteMap, group: ButtonGroup, index: int) -> Button:
	var button := Button.new()
	button.text = ENTRY_TEXT % (index+1)
	button.position = ZONE_BUTTON.position+Vector2(ZONE_BUTTON_STEP*index,0)
	button.size = ZONE_BUTTON.size
	button.add_theme_font_size_override("font_size",15)
	for state in ["normal","hover","pressed","disabled"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color(BUTTON_COLORS[1] if state == "hover" else BUTTON_COLORS[0])
		if state == "disabled": style.bg_color = Color(BUTTON_COLORS[4])
		style.border_color = Color(BUTTON_COLORS[3] if state == "hover" else BUTTON_COLORS[2])
		style.set_border_width_all(1)
		style.set_corner_radius_all(6)
		button.add_theme_stylebox_override(state,style)
	button.pressed.connect(map.select.bind(index))
	sheet.add_child(button)
	var active := StyleBoxFlat.new()
	active.bg_color = Color(ACTIVE_FRAME[0])
	active.border_color = Color(ACTIVE_FRAME[1])
	active.set_border_width_all(1)
	active.set_corner_radius_all(4)
	button.add_theme_stylebox_override("pressed",active)
	button.add_theme_stylebox_override("hover_pressed",active)
	button.toggle_mode = true
	button.button_group = group
	button.button_pressed = index == 0
	return button
