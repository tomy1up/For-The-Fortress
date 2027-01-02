extends Control
## Miniature de la carte d'une mission, dans l'écran de campagne. Dessins de Codex validés le 30 novembre 2026 et branchés en v0.281 : calques et décors du plateau réduits
## à la taille de l'aperçu, rivière et pont du Gué, tronçons inondés, îles suspendues, entrées numérotées et forteresse de la faction jouée.
## Ordre : fond, dessous du terrain, sol, calques, chaussée, pont, tronçons inondés, décor, emplacements, entrées, forteresse, légende (`design/Visuels_Miniatures_Campagne.md`).
const Maps = preload("res://scripts/map_definition.gd")
const DecorArt = preload("res://scripts/decor_art.gd")
const MarshArt = preload("res://scripts/marsh_art.gd")
const FortressArt = preload("res://scripts/fortress_art.gd")
const Routes = preload("res://scripts/route_geometry.gd")
const Plateau = preload("res://scripts/valley_view.gd")
const TerrainBoard = preload("res://scripts/terrain_board.gd")
## Repère du plateau de combat : sommet du terrain et demi-largeur d'une case, pour reprojeter ses calques.
const BOARD_ORIGIN := Vector2(658,174)
const BOARD_AXIS := Vector2(27.0,13.5)
const INK := Color("132621")
## Calques de sol repris du plateau, sous la chaussée.
const LAYERED: Array[String] = ["coast","mine","desert","volcanic"]
## Pièces de décor au plus : trois par carte, quatre au Gué.
const PIECES: int = 3
## Marge entre le haut du cadre et le bloc le plus haut d'un plateau en relief.
const RELIEF_TOP := 5.0
const FORD_PIECES: int = 4
## Décalages essayés pour poser une pièce, du plus fidèle au moins fidèle.
const NUDGES: Array[Vector2] = [Vector2.ZERO,Vector2(0,4),Vector2(-5,0),Vector2(5,0),Vector2(0,-4),Vector2(-5,4),Vector2(5,4),Vector2(0,7)]
## Familles montrées en premier, par décor ; les autres suivent dans l'ordre du plateau.
const PRIORITIES: Dictionary = {
	"volcanic":[["lave_figee"],["fumerolle"]],
	"desert":[["pyramide","sphinx","sphinx_retour"],["obelisque","obelisque_retour","citerne","citerne_retour","sarcophage"]],
	"mine":[["forge","bassin","cristaux","cristaux_retour"],["chariot","chariot_retour","rails","rails_retour"]],
	"citadel":[["tour"],["etendard"]],
	"marsh":[["ruin"]],
	"ford":[["pine"]]
}
## Textures réduites, partagées entre les miniatures (clé : source, taille, recadrage ou miroir).
static var _reduced: Dictionary = {}

var definition: Dictionary = {}
var _relief: TerrainBoard # plateau peint, sous le dessin ; créé pour la première carte qui en a un
var _panel: Panel # fond du cadre, sous le plateau peint
var faction: int = 0 # Faction jouée : la citadelle affichée est celle du camp adverse, la forteresse est la sienne.

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func show_map(id: String) -> void:
	definition = Maps.for_id(id) if not id.is_empty() else {}
	queue_redraw()

static func project(point: Vector2) -> Vector2:
	return Vector2((point.x-point.y)*2,point.x+point.y)

func geometry() -> Dictionary:
	if definition.is_empty() or size.x < 32 or size.y < 48: return {}
	var dimensions: Vector2 = Vector2(definition.size)
	var logical_board: Array[Vector2] = [Vector2.ZERO,Vector2(dimensions.x,0),dimensions,Vector2(0,dimensions.y)]
	var minimum: Vector2 = project(logical_board[0]);var maximum: Vector2 = minimum
	for point in logical_board:
		minimum = minimum.min(project(point));maximum = maximum.max(project(point))
	var extent: Vector2 = maximum-minimum
	var available: Vector2 = size-Vector2(24,38)
	var factor: float = minf(available.x/extent.x,available.y/extent.y)
	var origin: Vector2 = Vector2(12,6)+(available-extent*factor)/2-minimum*factor
	for cell: Vector2i in _terrain_cells(): origin.y = maxf(origin.y,RELIEF_TOP-project(cell).y*factor) # des blocs dépassent le rectangle des cases
	var board := PackedVector2Array();var paths: Array[PackedVector2Array] = [];var slots := PackedVector2Array()
	for point in logical_board: board.append(origin+project(point)*factor)
	for route in definition.get("routes",[definition]):
		var path := PackedVector2Array()
		for point in route.path_points: path.append(origin+project(point)*factor)
		paths.append(path)
	for point in definition.slots: slots.append(origin+project(point)*factor)
	return {"id":definition.id,"board":board,"paths":paths,"slots":slots}

## Cases du plateau en relief de la carte (case -> décalage vers le bas), vides sans plateau peint.
func _terrain_cells() -> Dictionary:
	return DecorArt.terrain(definition.id,str(definition.decoration),faction).get("cells",{})

## Taille d'un pixel du plateau de combat dans la miniature.
func _board_scale(layout: Dictionary) -> float:
	return (layout.board[1].x-layout.board[0].x)/(definition.size.x*BOARD_AXIS.x)

func _draw() -> void:
	var font: Font = ThemeDB.fallback_font
	var layout: Dictionary = geometry()
	var relief: bool = _show_relief(layout)
	if not relief: draw_style_box(_background(),Rect2(Vector2.ZERO,size))
	if layout.is_empty():
		var message: String = "Carte à venir"
		draw_string(font,Vector2((size.x-font.get_string_size(message,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x)/2,size.y/2+5),message,HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("91a799"))
		return
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var decor: String = str(definition.decoration)
	var marsh: bool = decor == "marsh"
	var scale: float = _board_scale(layout)
	var palette: Dictionary = DecorArt.palette(decor,faction)
	if decor == "sky": _draw_sky_island(layout.board)
	if not relief: draw_colored_polygon(layout.board,palette.ground if not palette.is_empty() else MarshArt.GROUND if marsh else Color("3d3837") if decor == "volcanic" else Color("55555d") if decor == "citadel" else Color("405256") if decor == "mountain" else Color("294536"))
	if marsh: _draw_pools(layout,scale)
	if decor in LAYERED: _draw_layer(layout.board[0],scale,decor)
	_draw_ford_overlay("riviere_du_gue",layout.board[0],scale)
	if relief: _draw_ford_overlay("cascade_gue",layout.board[0],scale)
	else:
		var outline: PackedVector2Array = layout.board.duplicate();outline.append(outline[0])
		draw_polyline(outline,Color("48634e"),1,true)
	for path in layout.paths: draw_polyline(path,Color("645b3b"),9,true)
	for path in layout.paths: draw_polyline(path,MarshArt.ROAD if marsh else Color("d6c18a"),5,true)
	_draw_ford_overlay("pont_du_gue",layout.board[0],scale)
	var flooded: Array[PackedVector2Array] = flooded_runs(layout)
	for run in flooded: draw_polyline(run,Color("225e65"),5,true)
	for run in flooded: draw_polyline(run,Color("83c7c6"),2.8,true)
	_draw_route_marks(layout)
	for piece in pieces(layout): _draw_piece(piece)
	for point in layout.slots:
		var diamond := PackedVector2Array([point+Vector2(0,-4),point+Vector2(7,0),point+Vector2(0,4),point+Vector2(-7,0)])
		draw_colored_polygon(diamond,Color("142d28"));diamond.append(diamond[0]);draw_polyline(diamond,Color("bdd0c3"),1.5,true)
	if layout.paths.size() == 1: draw_circle(layout.paths[0][0],4,Color("e9c46a"))
	else:
		for index in range(layout.paths.size()): _draw_entry(layout.paths[index],index,font)
	_draw_fortress(layout.paths[0][-1])
	_draw_legend(not flooded.is_empty(),font)

## Plateau en relief du biome (`terrain_board.gd`), le même qu'en combat, réduit et posé sous le dessin de la miniature ; faux quand le biome n'en a pas.
func _show_relief(layout: Dictionary) -> bool:
	if _relief == null:
		if layout.is_empty() or DecorArt.terrain(definition.id,str(definition.decoration),faction).is_empty(): return false
		_panel = Panel.new()
		_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_panel.show_behind_parent = true
		_panel.add_theme_stylebox_override("panel",_background())
		_relief = TerrainBoard.new()
		_relief.with_backdrop = false
		add_child(_panel,false,Node.INTERNAL_MODE_FRONT)
		add_child(_relief,false,Node.INTERNAL_MODE_FRONT)
	var relief: bool = false
	if not layout.is_empty():
		var scale: float = _board_scale(layout)
		_relief.detail = scale*TerrainBoard.DETAIL
		_relief.scale = Vector2.ONE*scale
		_relief.position = layout.board[0]-BOARD_ORIGIN*scale
		_relief.mist_end = minf(TerrainBoard.MIST.y,(size.y-_relief.position.y)/scale*TerrainBoard.DETAIL) # la brume finit au bas du cadre
		relief = _relief.display(definition.id,str(definition.decoration),faction)
	_relief.visible = relief
	_panel.visible = relief
	_panel.size = size
	return relief

## Tracé posé sur la chaussée, sous les pièces de décor, les emplacements, les entrées et la forteresse : rien ici ; zone d'effet d'un bonus
## dans le détail des offres (`offer_maps.gd`, v0.315).
func _draw_route_marks(_layout: Dictionary) -> void:
	pass

func _draw_legend(flooded: bool, font: Font) -> void:
	if not flooded: return # la miniature montre l'entrée, la forteresse et les emplacements (v0.291)
	var water: String = "Zones inondées"
	var start := Vector2((size.x-(15.0+font.get_string_size(water,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x))*0.5,size.y-8)
	draw_line(start+Vector2(0,-4),start+Vector2(10,-4),Color("83c7c6"),2,true)
	draw_string(font,start+Vector2(15,0),water,HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("b7d5d0"))

## Texture réduite à la taille voulue (Lanczos), gardée en mémoire ; nulle si l'image source n'est pas lisible.
static func _shrunk(texture: Texture2D, extent: Vector2i, mirror: bool = false, region := Rect2i()) -> Texture2D:
	var key: Array = [texture.get_instance_id(),extent,mirror,region]
	if not _reduced.has(key):
		var image: Image = texture.get_image()
		if image == null or extent.x < 1 or extent.y < 1: return null
		if region.has_area(): image = image.get_region(region)
		if mirror: image.flip_x()
		image.resize(extent.x,extent.y,Image.INTERPOLATE_LANCZOS)
		_reduced[key] = ImageTexture.create_from_image(image)
	return _reduced[key]

## Calque de sol du plateau (mer, strates, sable, cendres), recadré à l'intérieur de la miniature ; la mer du littoral se fond dans le haut du cadre.
func _draw_layer(origin: Vector2, scale: float, decor: String) -> void:
	var layer: Dictionary = DecorArt.overlay(decor)
	if layer.is_empty(): return
	var extent: Vector2i = Vector2i((layer.texture.get_size()*scale).round())
	var corner: Vector2 = (origin+(layer.position-BOARD_ORIGIN)*scale).round()
	var area: Rect2 = Rect2(corner,Vector2(extent)).intersection(Rect2(Vector2(3,3),size-Vector2(6,23)))
	if not area.has_area(): return
	var crop := Rect2i(area.position-corner,area.size)
	var key: Array = [decor,extent,crop]
	if not _reduced.has(key):
		var image: Image = layer.texture.get_image()
		if image == null: return
		image.resize(extent.x,extent.y,Image.INTERPOLATE_LANCZOS)
		image = image.get_region(crop)
		for y in range(mini(8,image.get_height()) if decor == "coast" else 0):
			for x in range(image.get_width()):
				var pixel: Color = image.get_pixel(x,y)
				pixel.a *= smoothstep(0.0,8.0,float(y))
				image.set_pixel(x,y,pixel)
		_reduced[key] = ImageTexture.create_from_image(image)
	draw_texture_rect(_reduced[key],area,false)

## Bassins des marais : calque du plateau s'il existe, sinon dessin vectoriel.
func _draw_pools(layout: Dictionary, scale: float) -> void:
	var layer: Dictionary = MarshArt.pool_layer(definition.id)
	var texture: Texture2D = null
	if not layer.is_empty(): texture = _shrunk(layer.texture,Vector2i((layer.area.size*scale).round()))
	if texture == null:
		var factor: float = (layout.board[1].x-layout.board[0].x)/(definition.size.x*2.0)
		MarshArt.draw_ground(self,func(point: Vector2):return layout.board[0]+project(point)*factor,true,definition.get("water_areas",MarshArt.POOLS))
		return
	draw_texture_rect(texture,Rect2((layout.board[0]+(layer.area.position-BOARD_ORIGIN)*scale).round(),(layer.area.size*scale).round()),false)

## Rivière et pont de la première mission.
func _draw_ford_overlay(name: String, origin: Vector2, scale: float) -> void:
	if definition.id != "valley_ford": return
	var layer: Dictionary = DecorArt.ford_overlay(definition.id,name)
	if not layer.is_empty(): draw_texture_rect(layer.texture,Rect2(origin+(layer.rect.position-BOARD_ORIGIN)*scale,layer.rect.size*scale),false)

## Tronçons inondés (missions 51 à 60), le long de la route qui porte l'intervalle.
func flooded_runs(layout: Dictionary) -> Array[PackedVector2Array]:
	var runs: Array[PackedVector2Array] = []
	if str(definition.decoration) != "marsh": return runs
	var origin: Vector2 = layout.board[0]
	var factor: float = (layout.board[1].x-layout.board[0].x)/(definition.size.x*2.0)
	for stretch in definition.get("flooded",[]):
		for route in definition.get("routes",[definition]):
			if definition.has("routes") and route.get("id","main") != stretch.route: continue
			var points: Array[Vector2] = []
			points.assign(route.path_points)
			var line := PackedVector2Array([origin+project(Routes.position_at(float(stretch.from),points,route.path_length))*factor])
			var distance: float = 0.0
			for index in range(1,points.size()):
				distance += points[index-1].distance_to(points[index])
				if distance > float(stretch.from)+0.001 and distance < float(stretch.to)-0.001: line.append(origin+project(points[index])*factor)
			line.append(origin+project(Routes.position_at(float(stretch.to),points,route.path_length))*factor)
			runs.append(line)
			break
	return runs

## Pièces de décor du plateau candidates, à l'échelle du plateau : {texture, point, object, destination, mirror}.
func _candidates() -> Array[Dictionary]:
	var decor: String = str(definition.decoration)
	var found: Array[Dictionary] = []
	if DecorArt.ford_map(definition.id):
		for index in range(definition.trees.size()): _add_piece(found,DecorArt.ford_tree(definition.id,index),definition.trees[index],"pine",0.88)
		for detail in Plateau.scenery_for(definition): _add_piece(found,DecorArt.ford_prop(definition.id,detail.kind,detail.order),detail.point,detail.kind,0.88 if detail.kind == "pine" else 1.30)
	elif decor == "mountain":
		for detail in Plateau.scenery_for(definition):
			var piece: Dictionary = DecorArt.slate_prop(definition.id,detail.kind,detail.order)
			if piece.is_empty(): piece = DecorArt.slate_prop("slate_pass",detail.kind,detail.order) # carte aux formes vectorielles en combat
			_add_piece(found,piece,detail.point,detail.kind,0.80 if detail.kind == "pine" else 1.35)
	elif decor == "marsh":
		for detail in Plateau.scenery_for(definition):
			var texture: Texture2D = MarshArt.prop_texture(definition.id,detail.kind,detail.order)
			if texture == null: continue
			var bounds: Rect2 = MarshArt.bounds(Vector2.ZERO,detail.kind)
			var factor: float = 0.85 if detail.kind == "willow" else 1.12
			found.append({"texture":texture,"point":detail.point,"object":detail.kind,"destination":Rect2(bounds.position*factor,bounds.size*factor)})
	else: found.assign(DecorArt.props(definition.id,decor,faction))
	return found

static func _add_piece(found: Array[Dictionary], piece: Dictionary, point: Vector2, kind: String, factor: float) -> void:
	if piece.is_empty(): return
	var scale: float = float(piece.scale)*factor
	found.append({"texture":piece.texture,"point":point,"object":kind,"destination":Rect2(piece.rect.position*scale,piece.rect.size*scale),"mirror":piece.facing < 0.0})

## Ordre d'essai : chaque famille une fois avant une seconde occurrence, les plus reconnaissables d'abord.
func _ordered_candidates() -> Array[Dictionary]:
	var found: Array[Dictionary] = _candidates()
	var group: String = "ford" if DecorArt.ford_map(definition.id) else str(definition.decoration)
	if group == "mountain": # les pins d'abord, sans autre classement
		found.sort_custom(func(a: Dictionary,b: Dictionary) -> bool: return a.object == "pine" and b.object != "pine")
		return found
	if not PRIORITIES.has(group): return found
	var seen: Dictionary = {}
	for index in range(found.size()):
		var kind: String = found[index].object
		var priority: int = PRIORITIES[group].size()
		for rank in range(PRIORITIES[group].size()):
			if kind in PRIORITIES[group][rank]: priority = mini(priority,rank)
		found[index]["rank"] = int(seen.get(kind,0))*1000+priority*100+index
		seen[kind] = int(seen.get(kind,0))+1
	found.sort_custom(func(a: Dictionary,b: Dictionary) -> bool: return a.rank < b.rank)
	return found

## Pièces retenues : {box, foot, texture, object, mirror}. Aucune ne touche la chaussée, une entrée, un emplacement, la forteresse ni une autre pièce.
func pieces(layout: Dictionary) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var ford: bool = DecorArt.ford_map(definition.id)
	var decor: String = str(definition.decoration)
	if decor in ["sky","coast"]: return result # leurs miniatures n'ont pas de pièces
	var scale: float = _board_scale(layout)
	var piece_scale: float = scale*1.25 if decor == "mine" else scale
	for candidate in _ordered_candidates():
		var foot: Vector2 = layout.board[0]+project(candidate.point)*scale*BOARD_AXIS.y
		for nudge in NUDGES:
			var box := Rect2((foot+nudge+candidate.destination.position*piece_scale).round(),(candidate.destination.size*piece_scale).round())
			if not Geometry2D.is_point_in_polygon(foot+nudge,layout.board) or not _free(box,layout,result): continue
			result.append({"box":box,"foot":foot+nudge,"object":candidate.object,"texture":candidate.texture,"mirror":candidate.get("mirror",false)})
			break
		if result.size() == (FORD_PIECES if ford else PIECES): break
	return result

func _free(box: Rect2, layout: Dictionary, placed: Array[Dictionary]) -> bool:
	if not Rect2(Vector2(3,3),size-Vector2(6,25)).encloses(box): return false
	for path in layout.paths:
		if _path_hits(path,box.grow(4.0)) or box.grow(6).has_point(entry_center(path)): return false
	for slot in layout.slots:
		if box.intersects(Rect2(slot-Vector2(7.75,4.75),Vector2(15.5,9.5))): return false
	if box.intersects(fortress_area(layout.paths[0][-1],faction,str(definition.get("fortress_side","east"))).grow(2)): return false
	for piece in placed:
		if box.grow(1).intersects(piece.box): return false
	return true

static func _path_hits(path: PackedVector2Array, area: Rect2) -> bool:
	var corners := PackedVector2Array([area.position,Vector2(area.end.x,area.position.y),area.end,Vector2(area.position.x,area.end.y)])
	for step in range(1,path.size()):
		if area.has_point(path[step-1]) or area.has_point(path[step]): return true
		for edge in range(4):
			if Geometry2D.segment_intersects_segment(path[step-1],path[step],corners[edge],corners[(edge+1)%4]) != null: return true
	return false

func _draw_piece(piece: Dictionary) -> void:
	var texture: Texture2D = _shrunk(piece.texture,Vector2i(piece.box.size),piece.mirror)
	if texture != null: draw_texture_rect(texture,piece.box,false)

## Îles flottantes : nuages et pans de falaise sous le terrain.
func _draw_sky_island(board: PackedVector2Array) -> void:
	var left: Vector2 = board[3];var peak: Vector2 = board[2];var right: Vector2 = board[1]
	for cloud in [[left+Vector2(-17,21),31.0,"294149"],[left+Vector2(8,30),17.0,"233b44"],[right+Vector2(16,12),29.0,"2d4954"],[right+Vector2(3,26),18.0,"223a44"]]: _draw_cloud(cloud[0],cloud[1],Color(cloud[2]))
	var rim: Array[Vector2] = [left,left.lerp(peak,0.33),left.lerp(peak,0.70),peak,peak.lerp(right,0.38),peak.lerp(right,0.73),right]
	var foot: Array[Vector2] = [left,rim[1]+Vector2(8,7),rim[2]+Vector2(8,9),peak+Vector2(1,11),rim[4]+Vector2(-7,8),rim[5]+Vector2(-7,6),right]
	var tones: Array[String] = ["536772","485e6b","394f5d","354653","344b5a","405662"]
	for side in range(6):
		var face := PackedVector2Array([rim[side],rim[side+1]])
		if side < 5: face.append(foot[side+1])
		if side > 0: face.append(foot[side])
		draw_colored_polygon(face,Color(tones[side]))

func _draw_cloud(anchor: Vector2, width: float, color: Color) -> void:
	draw_circle(anchor+Vector2(-width*0.21,1),width*0.17,color,true,-1,true)
	draw_circle(anchor+Vector2(0,-2),width*0.25,color,true,-1,true)
	draw_circle(anchor+Vector2(width*0.24,1),width*0.16,color,true,-1,true)
	draw_line(anchor+Vector2(-width*0.42,3),anchor+Vector2(width*0.42,3),color,2.0,true)

static func entry_center(path: PackedVector2Array) -> Vector2:
	return path[0]+(path[0]-path[1]).normalized()*3.0

## Entrée numérotée, à la couleur de la prévision de vague (cartes à plusieurs entrées).
func _draw_entry(path: PackedVector2Array, index: int, font: Font) -> void:
	var center: Vector2 = entry_center(path)
	draw_circle(center,6.0,INK,true,-1,true)
	draw_circle(center,5.25,Plateau.entry_color(index),true,-1,true)
	var text: String = str(index+1)
	draw_string(font,center+Vector2(-font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,10).x*0.5,(font.get_ascent(10)-font.get_descent(10))*0.5),text,HORIZONTAL_ALIGNMENT_LEFT,-1,10,INK)

static func fortress_area(point: Vector2, for_faction: int, board_side: String = "east") -> Rect2:
	var source: Rect2 = FortressArt.SOURCES[FortressArt.side(for_faction)]
	var extent := Vector2(24,roundf(24*source.size.y/source.size.x))
	return Rect2(point+{"east":Vector2(4,0),"south":Vector2(-28,0),"north":Vector2(4,-extent.y+2),"west":Vector2(-28,-extent.y+2)}[board_side],extent)

## Forteresse de la faction jouée, reliée à la fin du trajet.
func _draw_fortress(point: Vector2) -> void:
	var side: int = FortressArt.side(faction)
	var tint := Color("b8d7e8") if side == 0 else Color("ecc8a0")
	var board_side: String = str(definition.get("fortress_side","east"))
	var link: Vector2 = Vector2(9,10)*Vector2(Plateau.FORTRESS_SHIFTS[board_side].sign())
	draw_line(point,point+link,INK,3.0,true)
	draw_line(point,point+link,tint,1.2,true)
	draw_circle(point,3.0,INK,true,-1,true)
	draw_circle(point,2.0,tint,true,-1,true)
	var area: Rect2 = fortress_area(point,faction,board_side)
	var texture: Texture2D = _shrunk(FortressArt.BUILDINGS[side],Vector2i(area.size),false,Rect2i(FortressArt.SOURCES[side]))
	if texture != null: draw_texture_rect(texture,area,false)

func _background() -> StyleBoxFlat:
	var box := StyleBoxFlat.new();box.bg_color = Color("0c1d17");box.set_corner_radius_all(6);return box
