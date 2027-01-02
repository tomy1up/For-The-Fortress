extends SceneTree
## Miniatures de campagne (v0.281, quatorze lots de Codex validés le 30 novembre 2026) : pièces posées sans rien recouvrir, tronçons inondés, entrées, forteresse et légende, sur les 200 missions et dans les deux factions.
const Miniature = preload("res://scripts/campaign_miniature.gd")
const Screen = preload("res://scripts/campaign_screen.gd")
const Catalogue = preload("res://scripts/campaign_catalogue.gd")
const Maps = preload("res://scripts/map_definition.gd")
const View = preload("res://scripts/valley_view.gd")
const SIZE := Vector2(358,144)
## Tailles des miniatures : menu de campagne, puis détail des offres (`offer_maps.gd`, `offer_deployment.gd`).
const RELIEF_SIZES: Array[Vector2] = [SIZE,Vector2(365,186),Vector2(440,230),Vector2(539,230),Vector2(575,240)]
## Pièces attendues par décor : minimum et maximum. Deux au moins sur les champs de bataille propres (missions 11 à 20), dont la route laisse moins de place.
const EXPECTED: Dictionary = {"ford":[4,4],"mountain":[1,3],"marsh":[2,3],"volcanic":[3,3],"citadel":[3,3],"desert":[3,3],"mine":[3,3],"sky":[0,0],"coast":[0,0],"necro":[3,3]}
var checks: int = 0
var failures: int = 0
var mission: int = 1
var flooded_total: int = 0
var entries_total: int = 0

func check(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("ÉCHEC : "+text)

func _process(_delta: float) -> bool:
	if mission <= 200:
		for number in range(mission,mini(mission+5,201)): verify_mission(number)
		mission += 5
		return false
	check(flooded_total == 22,"Vingt-deux tronçons inondés sur les missions 51 à 60 : %d" % flooded_total)
	check(entries_total == 285,"Deux cent quatre-vingt-cinq entrées numérotées : %d" % entries_total)
	verify_citadels()
	verify_relief()
	verify_screen()
	print("TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)
	return true

func preview_for(id: String, faction: int) -> Control:
	var preview: Control = Miniature.new()
	preview.size = SIZE;preview.faction = faction;preview.show_map(id)
	return preview

func verify_mission(number: int) -> void:
	var id: String = str(Catalogue.definition(number).map_id)
	var definition: Dictionary = Maps.for_id(id)
	var kind: String = "ford" if Miniature.DecorArt.ford_map(id) else str(definition.decoration)
	check(EXPECTED.has(kind),"Mission %d : décor connu (%s)" % [number,kind])
	for faction in range(2):
		var preview: Control = preview_for(id,faction)
		var layout: Dictionary = preview.geometry()
		check(layout.id == id and layout.slots.size() == definition.slots.size() and layout.paths.size() == definition.get("routes",[definition]).size(),"Mission %d : tracés et emplacements de la carte" % number)
		var pieces: Array[Dictionary] = preview.pieces(layout)
		check(pieces.size() >= (2 if Catalogue.Unique.CAMPAIGN.has(number) else EXPECTED[kind][0]) and pieces.size() <= EXPECTED[kind][1],"Mission %d, faction %d : %d pièces (%s)" % [number,faction,pieces.size(),kind])
		var fortress: Rect2 = Miniature.fortress_area(layout.paths[0][-1],faction,str(definition.get("fortress_side","east")))
		check(Rect2(Vector2.ZERO,SIZE-Vector2(0,20)).encloses(fortress),"Mission %d, faction %d : forteresse dans la miniature, au-dessus de la légende" % [number,faction])
		for index in range(pieces.size()):
			var box: Rect2 = pieces[index].box
			check(Rect2(Vector2(3,3),SIZE-Vector2(6,25)).encloses(box) and box.size.x >= 2.0 and box.size.y >= 2.0,"Mission %d : %s dans le cadre, au-dessus de la légende" % [number,pieces[index].object])
			check(not box.intersects(fortress),"Mission %d : %s ne recouvre pas la forteresse" % [number,pieces[index].object])
			for slot in layout.slots: check(not box.intersects(Rect2(slot-Vector2(7,4),Vector2(14,8))),"Mission %d : %s ne recouvre pas un emplacement" % [number,pieces[index].object])
			for path in layout.paths:
				check(not box.has_point(Miniature.entry_center(path)),"Mission %d : %s ne recouvre pas une entrée" % [number,pieces[index].object])
				var touches: bool = false
				for step in range(1,path.size()):
					var length: float = path[step-1].distance_to(path[step])
					for part in range(int(length)+1): touches = touches or box.has_point(path[step-1].lerp(path[step],float(part)/maxf(length,1.0)))
				check(not touches,"Mission %d : %s ne recouvre pas la route" % [number,pieces[index].object])
			for other in range(index): check(not box.intersects(pieces[other].box),"Mission %d : deux pièces séparées" % number)
		if faction == 0:
			var runs: Array[PackedVector2Array] = preview.flooded_runs(layout)
			check(runs.size() == definition.get("flooded",[]).size() and (runs.is_empty() or (number >= 51 and number <= 60)),"Mission %d : un tracé par tronçon inondé" % number)
			flooded_total += runs.size()
			if layout.paths.size() > 1: entries_total += layout.paths.size()
			for path in layout.paths:
				check(Rect2(Vector2(6,6),SIZE-Vector2(12,12)).has_point(Miniature.entry_center(path)),"Mission %d : entrée dans le cadre" % number)
				if layout.paths.size() > 1:
					for other in layout.paths:
						if other != path: check(Miniature.entry_center(path).distance_to(Miniature.entry_center(other)) >= 12.0,"Mission %d : deux entrées lisibles" % number)
		preview.free()

## La citadelle reste celle du camp adverse, la forteresse celle du joueur.
func verify_citadels() -> void:
	for number in [81,82,95,100]:
		var id: String = str(Catalogue.definition(number).map_id)
		var textures: Array = []
		for faction in range(2):
			var preview: Control = preview_for(id,faction)
			textures.append(preview.pieces(preview.geometry()).map(func(piece): return piece.texture))
			check(Miniature.fortress_area(Vector2.ZERO,faction).size.x == 24.0,"Forteresse de 24 px de large")
			preview.free()
		check(textures[0] != textures[1],"Mission %d : décor du camp adverse selon la faction jouée" % number)

## L'écran de campagne emploie cette miniature, suit la faction et ne capte pas la souris ; une carte inconnue reste vide.
## Case sous un point projeté, l'inverse de `Miniature.project`.
static func cell_under(point: Vector2) -> Vector2i:
	return Vector2i((Vector2(point.y+point.x*0.5,point.y-point.x*0.5)*0.5).floor())

## Plateaux en relief (Gué, missions 1 à 20) : la miniature montre les cases du combat, sous le même tracé, sans rien couper ni rien poser dans le vide.
func verify_relief() -> void:
	var board: Script = Miniature.TerrainBoard
	for number in range(1,21):
		var id: String = str(Catalogue.definition(number).map_id)
		for extent in RELIEF_SIZES:
			var tag: String = "Mission %d, %d × %d" % [number,extent.x,extent.y]
			var preview: Control = Miniature.new()
			preview.size = extent;preview.show_map(id)
			var layout: Dictionary = preview.geometry()
			var shown: bool = preview._show_relief(layout)
			check(shown and preview._relief.visible and preview._panel.visible and preview._panel.size == extent,"%s : plateau en relief dans son cadre" % tag)
			check(preview.get_children().is_empty(),"%s : plateau interne, les repères posés restent les seuls enfants" % tag)
			if not shown: preview.free();continue
			var cells: Dictionary = preview._relief.shown.cells
			var place: Transform2D = preview._relief.transform
			var inside: bool = true
			for cell: Vector2i in cells:
				for corner in [Vector2i(0,0),Vector2i(1,0),Vector2i(1,1),Vector2i(0,1)]:
					inside = inside and Rect2(Vector2(2,4.99),extent-Vector2(4,6)).has_point(place*(board._corner(cell.x+corner.x,cell.y+corner.y,cells[cell])/board.DETAIL))
			check(inside,"%s : dessus de tous les blocs dans le cadre" % tag)
			# Une dalle est centrée sur chaque sommet du chemin et sur chaque emplacement : le plateau réduit suit la projection du tracé.
			var definition: Dictionary = Maps.for_id(id)
			var logical: Array = definition.path_points+definition.slots
			var drawn: Array = Array(layout.paths[0])+Array(layout.slots)
			for index in range(logical.size()):
				var tile: Vector2 = place*(board._corner(logical[index].x,logical[index].y)/board.DETAIL)
				check(tile.distance_to(drawn[index]) < 0.02,"%s : dalle sous le point %d" % [tag,index])
				check(cells.get(cell_under((drawn[index]-layout.board[0])/(Miniature.BOARD_AXIS.y*place.get_scale().x)+Vector2(0,0.1)),-1.0) == 0.0,"%s : point %d au sol" % [tag,index])
			for piece in preview.pieces(layout):
				check(cells.get(cell_under((piece.foot-layout.board[0])/(Miniature.BOARD_AXIS.y*place.get_scale().x)),-1.0) == 0.0,"%s : %s au sol" % [tag,piece.object])
			var end: float = (place*Vector2(0,preview._relief.mist_end/board.DETAIL)).y
			check(end <= extent.y+0.01,"%s : brume finie au bas du cadre (%.1f)" % [tag,end])
			preview.free()
	var moving: Control = Miniature.new()
	moving.size = SIZE
	for step in [[1,true],[21,false],[2,true],[2,true]]:
		moving.show_map(str(Catalogue.definition(step[0]).map_id))
		check(moving._show_relief(moving.geometry()) == step[1] and moving._relief.visible == step[1] and moving._panel.visible == step[1],"Mission %d choisie : relief %s" % step)
	moving.show_map("")
	check(not moving._show_relief(moving.geometry()) and not moving._relief.visible,"Carte à venir : pas de plateau")
	moving.free()

func verify_screen() -> void:
	for faction in range(2):
		var preview: Control = preview_for("id_inconnu",faction)
		check(preview.geometry().is_empty() and preview.mouse_filter == Control.MOUSE_FILTER_IGNORE,"Carte inconnue vide, souris libre")
		preview.free()
	check(Screen.TerrainPreview == Miniature,"L'écran de campagne utilise la miniature")
	for index in range(3): check(View.entry_color(index) == [Color("e5c779"),Color("83c4c6"),Color("c8a6e3")][index],"Entrée %d à la couleur de la prévision" % (index+1))
