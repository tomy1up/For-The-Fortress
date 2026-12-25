extends RefCounted
## Prévision de vague (v0.311), reprise de trois maquettes de Codex acceptées pour le prototype par le porteur le 5 décembre 2026 :
## capacités des attaquants des biomes (28e99ec5), chronologie des groupes (fa26ce63) et survol croisé des entrées (6c76c7ec).
## v0.320 : capacités de la Gardienne, de Gueule-de-Vase et du Revenant (maquette 89d760cc, acceptée pour le prototype par le porteur le 9 décembre 2026), dans le même cadre.
## Rendu seulement : la prévision lit la partie sans la modifier.
const Model = preload("res://scripts/valley_model.gd")
const View = preload("res://scripts/valley_view.gd")
const Portraits = preload("res://scripts/portraits.gd")

## Capacités : cadre de 18 px à y = 20 de la ligne, collé à son bord droit ; pictogramme 14 × 14 en (3, 2), texte en 10 px à x = 20
## et 6 px après lui. Pictogramme seul (20 px) quand le cadre entier laisserait moins de 6 px après la menace ; rien s'il ne tient pas non plus.
const ABILITY_TOP := 20.0
const ABILITY_HEIGHT := 18.0
const ABILITY_TEXT_X := 20.0
const ABILITY_PADDING := 26.0
const ABILITY_ICON_ONLY := 20.0
const ABILITY_CLEARANCE := 6.0
const ABILITY_FONT := 10
const ABILITY_ICON := Rect2(3,2,14,14)
const THREAT_FONT := 12
## Teinte de chaque attaquant ; le fond et le bord partent de ABILITY_BASE et prennent 10 % et 35 % de la teinte.
const ABILITY_TINTS: Dictionary = {
	Model.Attackers.IBEX:"edd8a8",
	Model.Attackers.GOLEM:"edb38d",
	Model.Attackers.SCORPION:"eccf9a",
	Model.Attackers.MOLE:"c6bdf0",
	Model.Attackers.CRAB:"edcf88",
	Model.Banks.GUARD_TYPE:"bde4e9",
	Model.Drowned.TYPE:"c4e6ad",
	Model.Revenant.TYPE:"d3afe4",
}
const ABILITY_BASE: Array[String] = ["172b26","3d594f"]
const ABILITY_MIX: Array[float] = [0.10,0.35]
## Bouclier de la Gardienne (89d760cc) : dessin du repère du plateau et de la fiche d'inspection, à la place du pictogramme ; trait de 1,5 px et filet central de 1 px.
const GUARD_SHIELD: Array[Vector2] = [Vector2(5,6),Vector2(10,4),Vector2(15,6),Vector2(14,11),Vector2(10,15),Vector2(6,11),Vector2(5,6)]
const GUARD_SHIELD_LINE: Array[Vector2] = [Vector2(10,7),Vector2(10,12)]
const GUARD_SHIELD_INKS: Array[String] = ["bde4e9","172b33","467482"]

## Chronologie : échelle commune arrondie aux 5 s supérieures (5 s au moins) ; libellé en 10 px aligné à droite en (64, 28) ;
## piste de 229 × 4 px à x = 51, au bas de chaque ligne (y = hauteur de la ligne − 1), fond de 2 px, intervalle en 4 px, apparition en 4 × 4.
const SCALE_STEP := 5.0
const SCALE_LABEL := Rect2(64,28,227,13)
const SCALE_FONT := 10
const SCALE_INK := Color("a8c0b5")
const TRACK := Rect2(51,0,229,4)
const TRACK_BED := Color("2d4740")
const TRACK_LIGHT := Color("f0deaa")
const TRACK_LIGHTEN := 0.38
const MARK := 4.0

## Survol croisé : puce remplie de la couleur de son entrée, filet éclairci de 20 %, texte sombre.
const CHIP_LIGHTEN := 0.20
const CHIP_INK := Color("10271f")

## Horaires par entrée (v0.322, maquette f58451d1 de Codex acceptée pour le prototype par le porteur le 10 décembre 2026) : au survol d'une puce
## (sa ligne) ou d'un cartouche d'entrée du plateau (toutes les lignes), le trait du groupe s'assombrit à 70 % vers le fond de piste et chaque
## apparition par cette entrée prend un repère de 3 × 4 px à la couleur de l'entrée, sur la projection de la piste (même échelle commune).
const ENTRY_DIM := 0.70
const ENTRY_MARK := Vector2(3,4)

## Nombre au format de la prévision (deux décimales au plus, virgule).
static func number(value: float) -> String:
	return ("%.2f" % value).trim_suffix("0").trim_suffix("0").trim_suffix(".").replace(".", ",")

## Repère d'un groupe : texte, pictogramme et teinte, lus dans le modèle ; vide pour un attaquant sans capacité signalée,
## et pour le Scorpion sur une carte sans Tempête de sable.
static func ability(model: Model, type: int) -> Dictionary:
	var text := ""
	var icon: Texture2D = null
	match type:
		Model.Attackers.IBEX:
			text = "Charge"; icon = Portraits.icon("si_rapides_16")
		Model.Attackers.GOLEM:
			text = "%d Braises" % Model.Attackers.EMBERS; icon = Portraits.icon("explosion_mort_24")
		Model.Attackers.SCORPION:
			if not model.storm_enabled(): return {}
			text = "Vitesse ×%s" % number(1.0+Model.Attackers.STORM_RATE); icon = Portraits.affix("sandstorm")
		Model.Attackers.MOLE:
			text = "Sous terre"; icon = Portraits.icon("biome_mines_24")
		Model.Attackers.CRAB:
			text = "Vole %d or" % Model.Attackers.CRAB_THEFT; icon = Portraits.icon("or_16")
		Model.Banks.GUARD_TYPE:
			text = "Protège" # le bouclier remplace le pictogramme
		Model.Drowned.TYPE:
			text = "Soin · eau"; icon = Portraits.icon("soin_24")
		Model.Revenant.TYPE:
			text = "Relève"; icon = trait_glyph("revenant")
		_:
			return {}
	return {"text":text,"icon":icon,"tint":Color(str(ABILITY_TINTS[type])),"shield":type == Model.Banks.GUARD_TYPE}

## Pictogramme d'un trait, tiré de la planche des champions du plateau, comme dans la fiche d'inspection.
static func trait_glyph(id_trait: String) -> Texture2D:
	var texture := AtlasTexture.new()
	texture.atlas = View.CHAMPION_TRAITS_TEXTURE
	texture.region = Rect2(Model.Champions.TRAITS.find(id_trait)*View.CHAMPION_ICON_STEP,0,View.CHAMPION_ICON_SIZE,View.CHAMPION_ICON_SIZE)
	texture.filter_clip = true
	return texture

## Borne de l'échelle commune, en secondes de combat.
static func scale_end(groups: Array) -> float:
	var end := 0.0
	for group in groups: end = maxf(end,float(group.last_at))
	return maxf(SCALE_STEP,ceilf(end/SCALE_STEP)*SCALE_STEP)

## Libellé de l'échelle à la vitesse choisie, à la demi-seconde la plus proche (×1,5 donnerait sinon « 16,67 s »).
static func scale_text(groups: Array, speed: float) -> String:
	return "Apparitions · 0–%s s" % number(snappedf(scale_end(groups)/speed,0.5))

## Première et dernière apparition projetées sur la piste (pixels depuis son bord gauche).
static func span(group: Dictionary, end: float) -> Vector2:
	var last_x: float = TRACK.size.x-MARK
	return Vector2(roundf(float(group.first_at)/end*last_x),roundf(float(group.last_at)/end*last_x))

## Horaires des apparitions de chaque groupe, rangés par numéro d'entrée (1, 2, 3) : même planification et même affectation des trajets que
## `forecast_for_routes`. Vide avec moins de deux entrées (prévision sans puce ni cartouche à survoler).
static func entry_times(model: Model, number: int, groups: Array) -> Array:
	var result: Array = []
	if model.routes.size() < 2: return result
	var numbers: Dictionary = {}
	for index in range(model.routes.size()): numbers[model.routes[index].id] = index+1
	var schedule: Array[Dictionary] = Model.Campaign.schedule(number,model.wave_set_id,model.extra_groups())
	var offset: int = 0
	for group in groups:
		var times: Dictionary = {}
		for index in range(offset,mini(offset+int(group.count),schedule.size())):
			var entry: int = int(numbers.get(model.spawn_route_id(index,schedule[index],number),0))
			if not times.has(entry): times[entry] = []
			times[entry].append(float(schedule[index].time))
		result.append(times)
		offset += int(group.count)
	return result

## Couleur de la piste d'un groupe : la couleur du groupe éclaircie vers le sable.
static func track_color(type: int) -> Color:
	return View.enemy_color(type).lerp(TRACK_LIGHT,TRACK_LIGHTEN)

## Puce remplie par le survol croisé.
static func fill_chip(chip: Dictionary, route: int) -> void:
	var accent: Color = View.entry_color(route)
	chip.style.bg_color = accent
	chip.style.border_color = accent.lightened(CHIP_LIGHTEN)
	chip.text.add_theme_color_override("font_color",CHIP_INK)

## Repère de capacité posé dans une ligne de la prévision.
class Ability extends Panel:
	var style := StyleBoxFlat.new()
	var text := Label.new()
	var icon := TextureRect.new()
	var shield: Array[Node2D] = [] # bouclier de la Gardienne : remplissage, contour, filet
	var type: int = -1

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		focus_mode = Control.FOCUS_NONE
		style.set_border_width_all(1)
		style.set_corner_radius_all(4)
		add_theme_stylebox_override("panel",style)
		text.position = Vector2(ABILITY_TEXT_X,0)
		text.size = Vector2(0,ABILITY_HEIGHT)
		text.mouse_filter = Control.MOUSE_FILTER_IGNORE
		text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		text.add_theme_font_size_override("font_size",ABILITY_FONT)
		add_child(text)
		icon.position = ABILITY_ICON.position
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon.focus_mode = Control.FOCUS_NONE
		add_child(icon)
		icon.size = ABILITY_ICON.size
		var fill := Polygon2D.new()
		fill.polygon = PackedVector2Array(GUARD_SHIELD)
		fill.color = Color(GUARD_SHIELD_INKS[0])
		var outline := Line2D.new()
		outline.points = PackedVector2Array(GUARD_SHIELD)
		outline.width = 1.5
		outline.default_color = Color(GUARD_SHIELD_INKS[1])
		outline.antialiased = true
		var detail := Line2D.new()
		detail.points = PackedVector2Array(GUARD_SHIELD_LINE)
		detail.width = 1.0
		detail.default_color = Color(GUARD_SHIELD_INKS[2])
		shield.assign([fill,outline,detail])
		for part in shield:
			part.hide()
			add_child(part)
		hide()

	## Pose le repère au bord droit de la ligne, après la menace ; `threat` est le libellé de menace de la ligne.
	func place(entry: Dictionary, group_type: int, row_width: float, threat: Label) -> void:
		type = group_type
		if entry.is_empty():
			hide()
			return
		var tint: Color = entry.tint
		style.bg_color = Color(ABILITY_BASE[0]).lerp(tint,ABILITY_MIX[0])
		style.border_color = Color(ABILITY_BASE[1]).lerp(tint,ABILITY_MIX[1])
		text.text = entry.text
		text.add_theme_color_override("font_color",tint)
		icon.texture = entry.icon
		for part in shield: part.visible = bool(entry.get("shield",false))
		var font: Font = text.get_theme_font("font")
		var threat_end: float = threat.position.x+threat.get_theme_font("font").get_string_size(threat.text,HORIZONTAL_ALIGNMENT_LEFT,-1,THREAT_FONT).x
		var available: float = row_width-threat_end-ABILITY_CLEARANCE
		var width: float = ABILITY_PADDING+ceilf(font.get_string_size(entry.text,HORIZONTAL_ALIGNMENT_LEFT,-1,ABILITY_FONT).x)
		text.visible = width <= available
		if not text.visible: width = ABILITY_ICON_ONLY
		visible = width <= available
		position = Vector2(row_width-width,ABILITY_TOP)
		size = Vector2(width,ABILITY_HEIGHT)

## Piste d'apparition d'un groupe, au bas de sa ligne.
class Track extends Control:
	var bed := ColorRect.new()
	var marks: Array[ColorRect] = [] # intervalle, dernière puis première apparition, dans l'ordre de la maquette
	var spawns: Array[ColorRect] = [] # apparitions par l'entrée survolée (v0.322), au-dessus du trait

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		size = TRACK.size
		bed.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(bed)
		bed.position = Vector2(0,1)
		bed.size = Vector2(TRACK.size.x,2)
		bed.color = TRACK_BED
		for index in range(3):
			var mark := ColorRect.new()
			mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(mark)
			marks.append(mark)
		hide()

	func place(points: Vector2, color: Color, row_height: float) -> void:
		position = Vector2(TRACK.position.x,row_height-1.0)
		var first: float = points.x
		var last: float = points.y
		marks[0].visible = last > first
		marks[1].visible = last > first
		marks[0].position = Vector2(first+2.0,0); marks[0].size = Vector2(maxf(last-first,0.0),MARK)
		marks[1].position = Vector2(last,0); marks[1].size = Vector2(MARK,MARK)
		marks[2].position = Vector2(first,0); marks[2].size = Vector2(MARK,MARK)
		for mark in marks: mark.color = color
		for spawn in spawns: spawn.hide()
		show()

	## Entrée survolée : trait assombri, puis un repère par apparition de cette entrée (aucun si le groupe ne l'emprunte pas).
	func focus(times: Array, end: float, route: int) -> void:
		var dim: Color = marks[0].color.lerp(TRACK_BED,ENTRY_DIM)
		for mark in marks: mark.color = dim
		for index in range(times.size()):
			if index >= spawns.size():
				var spawn := ColorRect.new()
				spawn.mouse_filter = Control.MOUSE_FILTER_IGNORE
				add_child(spawn)
				spawns.append(spawn)
			spawns[index].position = Vector2(roundf(float(times[index])/end*(TRACK.size.x-MARK)),0) # même projection que `span`
			spawns[index].size = ENTRY_MARK
			spawns[index].color = View.entry_color(route)
			spawns[index].show()
		for index in range(times.size(),spawns.size()): spawns[index].hide()
