extends RefCounted
## Chemin des attaquants posé dalle par dalle (demande du porteur, 27 décembre 2026 : concordance systématique entre les dalles et les chemins, pour tous les
## biomes). Les sommets de tous les tracés sont entiers et leurs segments suivent les axes : une dalle est centrée sur chaque pas entier du chemin, ses joints
## tombent aux demi-entiers. Dessin seulement : les ennemis gardent leur déplacement continu.
const HALF := 0.5
const STEPS: Array[Vector2i] = [Vector2i(1,0),Vector2i(0,1),Vector2i(-1,0),Vector2i(0,-1)]

## Teintes proposées par Codex pour le Gué, proches de la chaussée d'origine ; les marais gardent leur pierre grise.
const EARTH := {"tones":[Color("b29f7a"),Color("bca883"),Color("b6a27c")],"joint":Color("948665"),"edge":Color("283a32")}
const STONE := {"tones":[Color("b5b399"),Color("bebca3"),Color("b8b69c")],"joint":Color("8a9680"),"edge":Color("26372e")}
const JOINT_WIDTH := 0.75
const EDGE_WIDTH := 2.0

static func style(decoration: String) -> Dictionary:
	return STONE if decoration == "marsh" else EARTH

## Dalles et passages d'une dalle à l'autre : {"cells": {Vector2i: true}, "links": {[Vector2i, Vector2i]: true}}. Deux couloirs voisins ne sont pas reliés.
static func layout(routes: Array) -> Dictionary:
	var cells: Dictionary = {}
	var links: Dictionary = {}
	for route in routes:
		var points: Array = route.path_points
		for index in range(points.size()-1):
			var here := Vector2i(points[index].round())
			var last := Vector2i(points[index+1].round())
			cells[here] = true
			while here != last:
				var next: Vector2i = here+(last-here).sign()
				cells[next] = true
				links[[here,next]] = true
				links[[next,here]] = true
				here = next
	return {"cells":cells,"links":links}

## Formes à dessiner, en pixels du jeu : {"mesh": dalles teintées, "joints": couples de points, "edges": couples de points}.
## `board` arrête les dalles au bord d'un plateau rectangulaire ; un plateau assemblé porte ses dalles entières (rectangle vide).
static func build(routes: Array, projection: Callable, tones: Array, board := Rect2()) -> Dictionary:
	var plan: Dictionary = layout(routes)
	var vertices := PackedVector2Array()
	var colors := PackedColorArray()
	var joints := PackedVector2Array()
	var edges := PackedVector2Array()
	for cell: Vector2i in plan.cells:
		var area := Rect2(Vector2(cell)-Vector2(HALF,HALF),Vector2.ONE)
		if board.has_area(): area = area.intersection(board)
		var corners: Array[Vector2] = [Vector2(area.end.x,area.position.y),area.end,Vector2(area.position.x,area.end.y),area.position]
		var quad: Array[Vector2] = []
		for corner in corners: quad.append(projection.call(corner))
		for index in [0,1,2,0,2,3]:
			vertices.append(quad[index])
			colors.append(tones[posmod(cell.x+5*cell.y,3)])
		for side in range(4): # côté u+, v+, u-, v- : de `corners[side]` au suivant ou au précédent
			var first: int = [0,1,2,3][side]
			var second: int = [1,2,3,0][side]
			var step: Vector2i = STEPS[side]
			if board.has_area() and not board.grow(0.001).has_point(Vector2(cell)+Vector2(step)*HALF): continue # dalle coupée par le bord du plateau
			if plan.links.has([cell,cell+step]):
				if side < 2: joints.append_array([quad[first],quad[second]])
			elif not plan.cells.has(cell+step) or side < 2: edges.append_array([quad[first],quad[second]])
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_COLOR] = colors
	var mesh := ArrayMesh.new()
	if not vertices.is_empty(): mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	return {"mesh":mesh,"joints":joints,"edges":edges}
