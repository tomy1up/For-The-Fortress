extends RefCounted
## Images de l'interface (v0.292, lot 4 de la revue de lisibilité) : portraits et pictogrammes déjà présents dans le jeu, dessinés par Codex, réduits pour les panneaux.
## Aucune donnée de combat. Cadre, pastille de niveau, points, barres et flèches : habillage de prototype à confirmer.
const View = preload("res://scripts/valley_view.gd")
const EnemyArt = preload("res://scripts/enemy_art.gd")
const EnemyCatalogue = preload("res://scripts/enemy_catalogue.gd")
const FortressArt = preload("res://scripts/fortress_art.gd")
const Miniature = preload("res://scripts/campaign_miniature.gd")
const ALARM_SHEET := preload("res://assets/animations/effect.alarm/warning.png")
const ALARM_FRAME := Rect2(12*104+24,47,57,39) # cor au milieu de son annonce, le seul affixe sans pictogramme
const FRAME_FILL := Color("17342a")
const FRAME_EDGE := Color("3a5a49")
const BADGE_FILL := Color("304d42")
const BADGE_GOLD := Color("7b6c41")
const BADGE_INK := Color("efe0b8")
const ENEMY_EXTENT := 96 # hauteur de réduction des attaquants : leurs images n'ont pas toutes de version réduite
## Portraits cadrés de Codex (v0.295, acceptés par le porteur le 2 décembre 2026) : 64 × 64 px, un par type de défenseur et par identité d'attaquant.
## La silhouette entière reste le repli d'un type sans portrait (défenseurs retirés des anciens rapports).
const PORTRAIT_ROOT := "res://assets/ui/portraits/"
## Pictogrammes du lot 5A de Codex (v0.295, validés par le porteur le 2 décembre 2026).
const ICON_ROOT := "res://assets/ui/icons/"
const COIN := preload("res://assets/ui/icons/or_16.png")

static var _textures: Dictionary = {}

static func _region(key: String, atlas: Texture2D, area: Rect2) -> Texture2D:
	if not _textures.has(key):
		var picture := AtlasTexture.new()
		picture.atlas = atlas;picture.region = area;picture.filter_clip = true
		_textures[key] = picture
	return _textures[key]

## Image d'un fichier de Codex, ou rien s'il n'existe pas.
static func _cropped(key: String, path: String) -> Texture2D:
	if not _textures.has(key): _textures[key] = load(path) if ResourceLoader.exists(path) else null
	return _textures[key]

## Pictogramme d'interface par nom de fichier, par exemple « forteresse_24 ».
static func icon(name: String) -> Texture2D:
	return _cropped("icon_"+name,ICON_ROOT+name+".png")

## Image tirée d'un portrait cadré : centrée dans son cadre au lieu d'avoir les pieds posés en bas.
static func is_cropped(picture: Texture2D) -> bool:
	return picture != null and picture.resource_path.begins_with(PORTRAIT_ROOT)

static func defender_portrait(type: int) -> Texture2D:
	return null if type < 0 else _cropped("crop_unit%d" % type,PORTRAIT_ROOT+"defenders/defender_%02d.png" % type)

static func enemy_portrait(id: String) -> Texture2D:
	return null if id.is_empty() else _cropped("crop_"+id,PORTRAIT_ROOT+"enemies/%s.png" % id)

## Portrait cadré d'un défenseur dans les petits cadres, sinon sa silhouette telle que sur le plateau.
static func unit(type: int) -> Texture2D:
	if type < 0: return null
	var cropped: Texture2D = defender_portrait(type)
	return cropped if cropped != null else silhouette(type)

static func silhouette(type: int) -> Texture2D:
	if type < 0: return null
	var art: GDScript = View.defender_art(type)
	return _region("unit%d" % type,art.TEXTURES[type],art.FRAMES[type].source) if art.TEXTURES.has(type) else null

static func enemy(profile: int, defending_faction: int) -> Texture2D:
	var identity: Dictionary = EnemyCatalogue.for_profile(profile,defending_faction)
	if identity.is_empty(): return null
	var cropped: Texture2D = enemy_portrait(str(identity.id))
	if cropped != null: return cropped
	if not EnemyArt.TEXTURES.has(identity.id): return null
	var key: String = "enemy"+str(identity.id)
	if not _textures.has(key):
		var atlas: Texture2D = EnemyArt.TEXTURES[identity.id];var area: Rect2 = EnemyArt.FRAMES[identity.id].source
		var scale: float = minf(1.0,ENEMY_EXTENT/area.size.y)
		var small: Texture2D = null if scale >= 1.0 else Miniature._shrunk(atlas,Vector2i((area.size*scale).round()),false,Rect2i(area))
		if small != null: _textures[key] = small
	return _textures[key] if _textures.has(key) else _region(key,EnemyArt.TEXTURES[identity.id],EnemyArt.FRAMES[identity.id].source)

static func fortress(faction: int) -> Texture2D:
	return _region("fortress%d" % faction,FortressArt.BUILDINGS[faction],FortressArt.SOURCES[faction])

## Pictogramme d'un affixe : celui de son effet en cours, ou le cor d'alarme.
static func affix(id: String) -> Texture2D:
	if id == "alarm": return _region("alarm",ALARM_SHEET,ALARM_FRAME)
	var icons: Array = View.AFFIX_ICONS.get(id,[])
	return null if icons.is_empty() else icons[-1]

## Pastille de niveau : rien au niveau 1, comme sur le plateau.
static func badge_for(level: int, branch: int = -1) -> String:
	return "" if level < 2 else "4"+("A" if branch == 0 else "B") if level >= 4 else str(level)

static func show_unit(portrait: Control, type: int, level: int = 1, branch: int = -1) -> void:
	portrait.set_picture(unit(type),badge_for(level,branch))

## Portrait encadré d'un défenseur, avec sa pastille de niveau (2, 3, 4A ou 4B, comme sur le plateau). Sans défenseur : case vide pointillée.
class Portrait extends Control:
	var texture: Texture2D
	var badge: String = ""
	var framed: bool = true
	var hollow: bool = false
	var faded: bool = false:
		set(value):
			if faded != value: faded = value;queue_redraw()

	func _init(area: Rect2 = Rect2(0,0,32,36), with_frame: bool = true) -> void:
		position = area.position;size = area.size;custom_minimum_size = area.size;framed = with_frame
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS;mouse_filter = Control.MOUSE_FILTER_IGNORE;focus_mode = Control.FOCUS_NONE

	func set_picture(picture: Texture2D, mark: String = "") -> void:
		if texture == picture and badge == mark and hollow == (picture == null): return # appelé à chaque image : rien à redessiner
		texture = picture;badge = mark;hollow = picture == null;queue_redraw()

	## Place de l'image dans le cadre : entière, centrée, pieds posés en bas ; un portrait cadré est centré dans les deux sens (v0.295).
	func picture_area() -> Rect2:
		if texture == null: return Rect2()
		var room: Rect2 = Rect2(Vector2.ZERO,size).grow(-2.0 if framed else 0.0)
		var extent: Vector2 = texture.get_size()
		var scale: float = minf(room.size.x/extent.x,room.size.y/extent.y)
		var drop: float = (room.size.y-extent.y*scale)*(0.5 if texture.resource_path.begins_with(PORTRAIT_ROOT) else 1.0)
		return Rect2(room.position+Vector2((room.size.x-extent.x*scale)*0.5,drop),extent*scale)

	func badge_area() -> Rect2:
		var radius: float = 8.0 if badge.length() > 1 else 7.0
		return Rect2(size-Vector2.ONE*(radius*2.0-2.0),Vector2.ONE*radius*2.0)

	func _draw() -> void:
		if framed:
			var box := StyleBoxFlat.new();box.bg_color = FRAME_FILL;box.border_color = FRAME_EDGE;box.set_border_width_all(1);box.set_corner_radius_all(5)
			if hollow: box.bg_color = Color.TRANSPARENT;box.border_color = Color.TRANSPARENT
			draw_style_box(box,Rect2(Vector2.ZERO,size))
		if hollow and framed:
			for corner in [[Vector2(1,1),Vector2(size.x-1,1)],[Vector2(size.x-1,1),size-Vector2.ONE],[size-Vector2.ONE,Vector2(1,size.y-1)],[Vector2(1,size.y-1),Vector2(1,1)]]:
				draw_dashed_line(corner[0],corner[1],Color("5f7a69"),1.0,4.0)
		if texture == null: return
		draw_texture_rect(texture,picture_area(),false,Color(1,1,1,0.45) if faded else Color.WHITE)
		if badge.is_empty(): return
		var area: Rect2 = badge_area()
		draw_circle(area.get_center(),area.size.x*0.5,BADGE_GOLD if badge.length() > 1 else BADGE_FILL,true,-1,true)
		var font: Font = ThemeDB.fallback_font
		var width: float = font.get_string_size(badge,HORIZONTAL_ALIGNMENT_LEFT,-1,10).x
		draw_string(font,area.get_center()+Vector2(-width*0.5,3.5),badge,HORIZONTAL_ALIGNMENT_LEFT,-1,10,BADGE_INK)

## Prix et places d'une recrue (v0.295, maquette de Codex acceptée par le porteur le 3 décembre 2026), dessinés sur toute la surface de son bouton :
## pièce et montant sous le nom, puis un losange par exemplaire autorisé, plein s'il est déployé, vide pour une place restante.
## État : « ready » (achat possible), « limit » (limite atteinte : losanges dorés, prix atténué), « poor » (or insuffisant : pièce barrée, prix rose pâle),
## « idle » (achats suspendus pendant la vague, ou bouton indisponible pour une autre raison : tout atténué).
class Offer extends Control:
	const STATES: Array[String] = ["ready","limit","poor","idle"]
	const READY_INK := Color("ead198")
	const POOR_INK := Color("f5b5a2")
	const POOR_STROKE := Color("ffc1ac")
	const STROKE_EDGE := Color("10201b")
	const IDLE_INK := Color("a5b4aa")
	const FILLED := Color("e5c27e")
	const FULL := Color("f7dea3")
	const HOLLOW := Color("8fa397")
	const IDLE_FILLED := Color("9aa58c")
	const IDLE_HOLLOW := Color("6c7f72")
	const STEP := 12.0
	const LAST_CENTER := 11.0 # du bord droit au centre du dernier losange
	const HALF := Vector2(4.75,3.6)
	const ROW := 39.0 # centre de la ligne du prix
	var owned: int = 0
	var limit: int = 2
	var price: int = 0
	var state: String = "ready"
	var margin: float = 54.0
	var font: Font
	var font_size: int = 14

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE;focus_mode = Control.FOCUS_NONE

	## Appelé à chaque image : rien à redessiner sans changement.
	func show_offer(area: Vector2, text_margin: float, cost: int, value: int, maximum: int, condition: String, ink: Font, ink_size: int) -> void:
		if size == area and margin == text_margin and price == cost and owned == value and limit == maximum and state == condition and font == ink and font_size == ink_size: return
		position = Vector2.ZERO;size = area;margin = text_margin;price = cost;owned = value;limit = maximum;state = condition;font = ink;font_size = ink_size;queue_redraw()

	func coin_area() -> Rect2:
		return Rect2(margin-1.0,31.0,16.0,16.0)

	func price_origin() -> Vector2:
		return Vector2(margin+18.0,43.0)

	func price_ink() -> Color:
		return POOR_INK if state == "poor" else READY_INK if state == "ready" else IDLE_INK

	func price_width() -> float:
		return 0.0 if font == null else font.get_string_size(str(price),HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x

	func diamond_center(index: int) -> Vector2:
		return Vector2(size.x-LAST_CENTER-STEP*(limit-1-index),ROW)

	## Zone occupée par les losanges, pour vérifier qu'ils ne touchent ni le prix ni le bord.
	func diamonds_area() -> Rect2:
		return Rect2(diamond_center(0)-HALF,Vector2(STEP*(limit-1),0)+HALF*2.0) if limit > 0 else Rect2()

	func _draw() -> void:
		var faded: bool = state in ["limit","idle"]
		draw_texture_rect(COIN,coin_area(),false,Color(1,1,1,0.5) if faded else Color.WHITE)
		if state == "poor": # barre en diagonale, filet sombre dessous
			var from: Vector2 = coin_area().position+Vector2(1.5,14.5);var to: Vector2 = coin_area().position+Vector2(14.5,1.5)
			draw_line(from,to,STROKE_EDGE,3.6,true);draw_line(from,to,POOR_STROKE,1.6,true)
		if font != null: draw_string(font,price_origin(),str(price),HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,price_ink())
		for index in range(limit):
			var center: Vector2 = diamond_center(index)
			var points := PackedVector2Array([center+Vector2(0,-HALF.y),center+Vector2(HALF.x,0),center+Vector2(0,HALF.y),center+Vector2(-HALF.x,0)])
			var filled: bool = index < owned or state == "limit"
			var ink: Color = (IDLE_FILLED if state == "idle" else FULL if state == "limit" else FILLED) if filled else IDLE_HOLLOW if state == "idle" else HOLLOW
			if filled: draw_colored_polygon(points,ink)
			points.append(points[0]);draw_polyline(points,ink,1.0 if filled else 1.2,true) # bords lissés, comme la maquette

## Pastilles de caractéristiques (v0.296, maquettes de Codex acceptées par le porteur le 4 décembre 2026) : fiche d'un défenseur, aperçu avant recrutement,
## avant une amélioration et choix de spécialisation. Une pastille de 24 px de haut : pictogramme de 16 px, valeur, et pour une comparaison un signe + (gain) ou − (recul),
## aux couleurs de la maquette. Les pastilles passent à la ligne quand la largeur manque. Chaque pastille a son infobulle (intitulé et unité).
## Une pastille : {"icon": nom du pictogramme, "picture": Texture2D, "text", "sign": 1, -1 ou 0, "barred": pièce barrée (or insuffisant), "tip"}.
class StatChips extends Control:
	const HEIGHT := 24.0
	const PAD_LEFT := 6.0
	const ICON := 16.0
	const ICON_GAP := 5.0
	const PAD_RIGHT := 8.0
	const SIGN := 16.0
	const SIGN_GAP := 6.0
	const SIGN_PAD := 4.0
	const FILL := Color("1b352d")
	const EDGE := Color("476455")
	const INK := Color("dfe8db")
	const GAIN_EDGE := Color("83bda5")
	const GAIN_FILL := Color("244338")
	const GAIN_INK := Color("c1dcb7")
	const LOSS_EDGE := Color("d69988")
	const LOSS_FILL := Color("4a312e")
	const LOSS_INK := Color("fdc8b7")
	const BAR_EDGE := Color("10201b") # barre de la pièce : mêmes couleurs que le prix d'une recrue trop chère (v0.295)
	const BAR_INK := Color("ffc1ac")
	var chips: Array = []
	var areas: Array[Rect2] = []
	var font: Font
	var font_size: int = 14
	var gap: Vector2 = Vector2(8,4)
	var _box: StyleBoxFlat

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_PASS;focus_mode = Control.FOCUS_NONE
		_box = StyleBoxFlat.new();_box.bg_color = FILL;_box.border_color = EDGE;_box.set_border_width_all(1);_box.set_corner_radius_all(3);_box.anti_aliasing = true

	func text_width(chip: Dictionary) -> float:
		return 0.0 if font == null else font.get_string_size(str(chip.text),HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x

	func chip_width(chip: Dictionary) -> float:
		var width: float = PAD_LEFT+ICON+ICON_GAP+ceilf(text_width(chip))+PAD_RIGHT
		return width+SIGN_GAP+SIGN+SIGN_PAD-PAD_RIGHT if int(chip.get("sign",0)) != 0 else width

	## Pose les pastilles à partir du coin haut gauche, en lignes de `width` px au plus. Appelé à chaque image : rien à refaire sans changement.
	func show_chips(list: Array, width: float, spacing: Vector2, ink: Font, ink_size: int) -> void:
		if chips == list and size.x == width and gap == spacing and font == ink and font_size == ink_size: return
		chips = list.duplicate(true);gap = spacing;font = ink;font_size = ink_size;areas.clear()
		var cursor := Vector2.ZERO
		for chip in chips:
			var extent: float = chip_width(chip)
			if cursor.x > 0.0 and cursor.x+extent > width: cursor = Vector2(0.0,cursor.y+HEIGHT+gap.y)
			areas.append(Rect2(cursor,Vector2(extent,HEIGHT)))
			cursor.x += extent+gap.x
		size = Vector2(width,0.0 if chips.is_empty() else areas[-1].end.y)
		queue_redraw()

	func clear() -> void:
		show_chips([],size.x,gap,font,font_size)

	## Nombre de lignes occupées.
	func rows() -> int:
		return 0 if areas.is_empty() else int(round((areas[-1].position.y)/(HEIGHT+gap.y)))+1

	func _get_tooltip(at_position: Vector2) -> String:
		for index in range(areas.size()):
			if areas[index].has_point(at_position): return str(chips[index].get("tip",""))
		return ""

	func icon_area(index: int) -> Rect2:
		return Rect2(areas[index].position+Vector2(PAD_LEFT,(HEIGHT-ICON)*0.5),Vector2(ICON,ICON))

	func text_origin(index: int) -> Vector2:
		var ascent: float = font.get_ascent(font_size);var descent: float = font.get_descent(font_size)
		return areas[index].position+Vector2(PAD_LEFT+ICON+ICON_GAP,(HEIGHT-ascent-descent)*0.5+ascent)

	func sign_area(index: int) -> Rect2:
		return Rect2(areas[index].position+Vector2(areas[index].size.x-SIGN_PAD-SIGN,(HEIGHT-SIGN)*0.5),Vector2(SIGN,SIGN)) if int(chips[index].get("sign",0)) != 0 else Rect2()

	func _draw() -> void:
		if font == null: return
		for index in range(chips.size()):
			var chip: Dictionary = chips[index]
			draw_style_box(_box,areas[index])
			var picture: Texture2D = chip.get("picture")
			if picture != null: draw_texture_rect(picture,icon_area(index),false)
			if bool(chip.get("barred",false)):
				var from: Vector2 = icon_area(index).position+Vector2(1.5,14.5);var to: Vector2 = icon_area(index).position+Vector2(14.5,1.5)
				draw_line(from,to,BAR_EDGE,3.6,true);draw_line(from,to,BAR_INK,1.6,true)
			draw_string(font,text_origin(index),str(chip.text),HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,INK)
			var mark: int = int(chip.get("sign",0))
			if mark == 0: continue
			var box: Rect2 = sign_area(index);var middle: Vector2 = box.get_center()
			draw_rect(box,GAIN_FILL if mark > 0 else LOSS_FILL)
			draw_rect(box.grow(-0.5),GAIN_EDGE if mark > 0 else LOSS_EDGE,false,1.0)
			var glyph: Color = GAIN_INK if mark > 0 else LOSS_INK
			draw_line(middle+Vector2(-3.5,0.5),middle+Vector2(3.5,0.5),glyph,1.5)
			if mark > 0: draw_line(middle+Vector2(0.5,-3.0),middle+Vector2(0.5,4.0),glyph,1.5)

## Barre de mesure horizontale, sans chiffre.
class Gauge extends Control:
	var share: float = 0.0
	var tone: Color = Color.WHITE

	func _init(area: Rect2 = Rect2(), color: Color = Color.WHITE) -> void:
		position = area.position;size = area.size;tone = color;mouse_filter = Control.MOUSE_FILTER_IGNORE;focus_mode = Control.FOCUS_NONE

	func show_share(value: float) -> void:
		share = clampf(value,0.0,1.0);queue_redraw()

	func _draw() -> void:
		var box := StyleBoxFlat.new();box.bg_color = Color("22392f");box.set_corner_radius_all(2);draw_style_box(box,Rect2(Vector2.ZERO,size))
		if share <= 0.0: return
		box = StyleBoxFlat.new();box.bg_color = tone;box.set_corner_radius_all(2)
		draw_style_box(box,Rect2(0,0,maxf(3.0,size.x*share),size.y))

## Flèche d'une comparaison : sens de l'écart, verte si l'unité y gagne, rouge si elle y perd.
class Trend extends Control:
	const GOOD := Color("8fc27c")
	const BAD := Color("d98b78")
	var direction: int = 0 # 1 : valeur plus haute ; -1 : plus basse ; 0 : égale
	var good: bool = false

	func _init(at: Vector2 = Vector2.ZERO) -> void:
		position = at;size = Vector2(12,12);mouse_filter = Control.MOUSE_FILTER_IGNORE;focus_mode = Control.FOCUS_NONE

	func show_change(before: float, after: float, higher_is_better: bool) -> void:
		direction = 0 if is_equal_approx(before,after) else 1 if after > before else -1
		good = (direction > 0) == higher_is_better
		queue_redraw()

	func clear() -> void:
		direction = 0;queue_redraw()

	func _draw() -> void:
		if direction == 0: return
		var tip: float = 1.0 if direction > 0 else 11.0
		var base: float = 11.0 if direction > 0 else 1.0
		draw_colored_polygon(PackedVector2Array([Vector2(6,tip),Vector2(11.5,base),Vector2(0.5,base)]),GOOD if good else BAD)
