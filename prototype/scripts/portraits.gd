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

static var _textures: Dictionary = {}

static func _region(key: String, atlas: Texture2D, area: Rect2) -> Texture2D:
	if not _textures.has(key):
		var picture := AtlasTexture.new()
		picture.atlas = atlas;picture.region = area;picture.filter_clip = true
		_textures[key] = picture
	return _textures[key]

## Silhouette d'un défenseur, telle que sur le plateau.
static func unit(type: int) -> Texture2D:
	if type < 0: return null
	var art: GDScript = View.defender_art(type)
	return _region("unit%d" % type,art.TEXTURES[type],art.FRAMES[type].source) if art.TEXTURES.has(type) else null

static func enemy(profile: int, defending_faction: int) -> Texture2D:
	var identity: Dictionary = EnemyCatalogue.for_profile(profile,defending_faction)
	if identity.is_empty() or not EnemyArt.TEXTURES.has(identity.id): return null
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

	## Place de l'image dans le cadre : entière, centrée, pieds posés en bas.
	func picture_area() -> Rect2:
		if texture == null: return Rect2()
		var room: Rect2 = Rect2(Vector2.ZERO,size).grow(-2.0 if framed else 0.0)
		var extent: Vector2 = texture.get_size()
		var scale: float = minf(room.size.x/extent.x,room.size.y/extent.y)
		return Rect2(room.position+Vector2((room.size.x-extent.x*scale)*0.5,room.size.y-extent.y*scale),extent*scale)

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

## Exemplaires recrutés : un point plein par défenseur en place, un point vide par place restante.
class Copies extends Control:
	var owned: int = 0
	var limit: int = 2

	func _init(at: Vector2 = Vector2.ZERO) -> void:
		position = at;size = Vector2(24,10);mouse_filter = Control.MOUSE_FILTER_IGNORE;focus_mode = Control.FOCUS_NONE

	func show_count(value: int, maximum: int) -> void:
		if owned == value and limit == maximum: return
		owned = value;limit = maximum;size.x = 12.0*maximum;queue_redraw()

	func _draw() -> void:
		for index in range(limit):
			var center := Vector2(5+12*index,5)
			if index < owned: draw_circle(center,4.0,Color("e6c987"),true,-1,true)
			else: draw_circle(center,3.6,Color("8fa397"),false,1.2,true)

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
