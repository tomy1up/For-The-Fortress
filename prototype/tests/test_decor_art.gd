extends SceneTree
const Decor = preload("res://scripts/decor_art.gd")
const Model = preload("res://scripts/valley_model.gd")
const View = preload("res://scripts/valley_view.gd")
const Catalogue = preload("res://scripts/campaign_catalogue.gd")
var checks := 0
var failures := 0
func check(value: bool, message: String) -> void:
	checks += 1
	if not value:
		failures += 1
		push_error(message)
func _initialize() -> void: call_deferred("run_checks")
func run_checks() -> void:
	verify_data()
	verify_palettes()
	verify_props()
	verify_margins()
	verify_water()
	verify_marsh_layers()
	verify_all_active()
	verify_slate_props()
	verify_ford_props()
	verify_terrain_choice()
	verify_terrains()
	await verify_backdrop_texts()
	await verify_rendering()
	print("DECOR_ART_TESTS checks=%d failures=%d" % [checks,failures])
	quit(1 if failures else 0)

func verify_data() -> void:
	Decor.clear_cache()
	check(not Decor.data().is_empty() and Decor.data().version == 1,"decor.json chargé")
	check(Decor.set_for("valley").is_empty() and Decor.set_for("inconnu").is_empty() and Decor.palette("marsh",0).is_empty() and Decor.props("marsh_stagnant","marsh",0).is_empty(),"Les marais n'ont que des calques d'eau : ni palette ni pièces")
	check(not Decor.set_for("citadel").is_empty() and not Decor.set_for("volcanic").is_empty(),"Citadelle et volcan décrits")
	for decoration in ["citadel","volcanic"]:
		var assets: Dictionary = Decor.set_for(decoration).assets
		var groups: Array = assets.values() if decoration == "citadel" else [assets]
		for group in groups:
			for name in group:
				var asset: Dictionary = group[name]
				var image: Texture2D = Decor.texture(str(asset.file))
				check(image != null and Vector2i(image.get_size()) == Vector2i(int(asset.size[0]),int(asset.size[1])),"Image de %s présente et de la taille déclarée" % name)
				check(Rect2(Vector2.ZERO,Vector2(float(asset.size[0]),float(asset.size[1]))).has_point(Vector2(float(asset.anchor[0]),float(asset.anchor[1]))) and float(asset.height) > 0.0,"Ancre de %s dans l'image" % name)
	check(Decor.overlay("volcanic").has("texture") and Decor.overlay("citadel").is_empty() and Decor.overlay("valley").is_empty(),"Calque de cendres pour le volcan seulement")
	check(Decor.citadel_faction(0) == "horde" and Decor.citadel_faction(1) == "alliance","La citadelle affichée est celle du camp adverse")

func verify_palettes() -> void:
	var horde_citadel: Dictionary = Decor.palette("citadel",0)
	var alliance_citadel: Dictionary = Decor.palette("citadel",1)
	check(horde_citadel.ground.is_equal_approx(Color8(82,72,71)) and alliance_citadel.ground.is_equal_approx(Color8(79,89,100)),"Sol de la citadelle selon le camp adverse")
	check(horde_citadel.face_right.is_equal_approx(Color8(68,58,57)) and horde_citadel.face_left.is_equal_approx(Color8(50,44,45)),"Faces de la citadelle de la Horde")
	var volcano: Dictionary = Decor.palette("volcanic",0)
	check(volcano.ground.is_equal_approx(Color8(68,60,65)) and Decor.palette("volcanic",1) == volcano,"Palette volcanique commune aux deux camps")
	check(Decor.palette("valley",0).is_empty() and Decor.palette("mountain",1).is_empty(),"Les autres décors gardent leurs couleurs")

func verify_props() -> void:
	for faction in [0,1]:
		var glacis: Array[Dictionary] = Decor.props("citadel_glacis","citadel",faction)
		var gates: Array[Dictionary] = Decor.props("citadel_gates","citadel",faction)
		check(glacis.size() == 6 and gates.size() >= 5,"Pièces de citadelle des missions 81 et 87 (faction %d)" % faction)
		check(Decor.props("citadel_drawbridge","citadel",faction).size() == 6 and Decor.props("citadel_inconnue","citadel",faction).is_empty(),"Pont-levis décoré, carte inconnue sans pièce")
		check(Decor.props("citadel_glacis","valley",faction).is_empty() and Decor.props("inconnue","volcanic",faction).is_empty(),"Pas de pièce hors décor ou carte décrite")
	var positions_a: Array = Decor.props("citadel_gates","citadel",0).map(func(prop):return prop.point)
	var positions_b: Array = Decor.props("citadel_gates","citadel",1).map(func(prop):return prop.point)
	var textures_a: Array = Decor.props("citadel_gates","citadel",0).map(func(prop):return prop.texture)
	var textures_b: Array = Decor.props("citadel_gates","citadel",1).map(func(prop):return prop.texture)
	check(positions_a == positions_b and textures_a != textures_b,"Même placement logique, architecture différente selon le camp")
	var volcanic_maps: Array = []
	for number in range(61,81): volcanic_maps.append(Catalogue.definition(number).map_id)
	for map_id in volcanic_maps:
		var pieces: Array[Dictionary] = Decor.props(str(map_id),"volcanic",0)
		check(pieces.size() == 6 and pieces.all(func(prop):return prop.destination.size.y > 0.0),"Six pièces volcaniques sur %s" % map_id)
	var piece: Dictionary = Decor.props("volcano_threshold","volcanic",0)[0]
	check(is_equal_approx(piece.destination.size.y,float(Decor.set_for("volcanic").assets[piece.object].height)),"Hauteur de jeu respectée")

## Les pièces de toutes les cartes décrites ne chevauchent ni la chaussée ni les emplacements (volcan et citadelle, deux camps).
func verify_margins() -> void:
	var counted := 0
	for decoration in ["volcanic","citadel","desert","mine","sky","coast","necro"]: # Toutes les cartes décorées depuis la v0.242.
		var placements: Dictionary = Decor.set_for(decoration).get("placements",{})
		for id in placements:
			var board: Dictionary = Model.Maps.for_id(str(id))
			check(not board.is_empty() and board.decoration == decoration,"La carte %s existe avec le décor %s" % [id,decoration])
			if board.is_empty(): continue
			for faction in [0,1]:
				for prop in Decor.props(str(id),decoration,faction):
					counted += 1
					var point: Vector2 = prop.point
					check(point.x >= 0.0 and point.x <= float(board.size.x) and point.y >= 0.0 and point.y <= float(board.size.y),"Pièce dans le plateau (%s)" % id)
					for slot in board.slots: check(point.distance_to(slot) >= 1.0,"Pièce loin des emplacements (%s, %s)" % [id,prop.object])
					for route in (board.routes if board.has("routes") else [{"path_points":board.path_points}]):
						var points: Array = route.path_points
						for index in range(points.size()-1):
							var closest: Vector2 = Geometry2D.get_closest_point_to_segment(point,points[index],points[index+1])
							check(point.distance_to(closest) >= 0.9,"Pièce loin de la chaussée (%s, %s)" % [id,prop.object])
	check(counted >= 250,"Toutes les pièces décrites sont contrôlées (%d)" % counted)

func verify_rendering() -> void:
	for faction in [0,1]:
		for id in ["valley_ford","ford_glade","citadel_glacis","citadel_gates","volcano_threshold","ash_crater"]:
			var model := Model.new(true,Model.Maps.for_id(id))
			model.select_faction(faction)
			model.rng.seed = 7
			var before: String = JSON.stringify([model.gold,model.rng.state,model.defenders,model.action_history])
			var view := View.new();view.model = model;root.add_child(view)
			await process_frame
			view.queue_redraw()
			await process_frame
			check(before == JSON.stringify([model.gold,model.rng.state,model.defenders,model.action_history]),"Dessiner le décor de %s ne modifie pas le jeu (faction %d)" % [id,faction])
			view.free()

## Les calques d'eau suivent la géométrie actuelle des cartes : routes et tronçons inondés identiques à ceux du jeu.
func verify_water() -> void:
	var overlays: Dictionary = Decor.set_for("marsh").get("overlays",{})
	check(overlays.has("marsh_stagnant") and overlays.has("marsh_crossroads"),"Calques d'eau des missions 51 et 58")
	for id in overlays:
		var entry: Dictionary = overlays[id]
		var board: Dictionary = Model.Maps.for_id(str(id))
		check(not board.is_empty() and board.has("flooded"),"La carte %s a des tronçons inondés" % id)
		var image: Texture2D = Decor.texture(str(entry.file))
		check(image != null and Vector2i(image.get_size()) == Vector2i(int(entry.size[0]),int(entry.size[1])),"Calque d'eau de %s présent et de la bonne taille" % id)
		check(not Decor.water_overlay(str(id)).is_empty() and Decor.water_overlay("valley_ford").is_empty(),"Calque disponible pour %s seulement" % id)
		check(not Decor.water_overlay_for(board).is_empty(),"Calque utilisé quand la géométrie correspond (%s)" % id)
		var moved: Dictionary = board.duplicate(true)
		var moved_route: Array = (moved.routes if moved.has("routes") else [{"path_points":moved.path_points}])[0].path_points
		moved_route[1] = moved_route[1]+Vector2(0.5,0)
		if not moved.has("routes"): moved.path_points = moved_route
		check(Decor.water_overlay_for(moved).is_empty(),"Tracé différent sous le même identifiant : repère calculé (%s)" % id)
		var shifted: Dictionary = board.duplicate(true)
		shifted.flooded[0].to = float(shifted.flooded[0].to)+1.0
		check(Decor.water_overlay_for(shifted).is_empty(),"Tronçon inondé différent sous le même identifiant : repère calculé (%s)" % id)
		var routes: Array = board.routes if board.has("routes") else [{"id":"main","path_points":board.path_points}]
		check(routes.size() == entry.routes.size(),"Même nombre de routes (%s)" % id)
		for index in range(mini(routes.size(),entry.routes.size())):
			var expected: Array = entry.routes[index].path_points
			var actual: Array = routes[index].path_points
			var same: bool = expected.size() == actual.size()
			for point in range(mini(expected.size(),actual.size())): same = same and is_equal_approx(float(expected[point][0]),actual[point].x) and is_equal_approx(float(expected[point][1]),actual[point].y)
			check(same,"Route %d de %s identique à celle du calque" % [index,id])
		var flooded: Array = board.flooded
		check(flooded.size() == entry.flooded.size(),"Même nombre de tronçons inondés (%s)" % id)
		for index in range(mini(flooded.size(),entry.flooded.size())): check(is_equal_approx(float(flooded[index].from),float(entry.flooded[index].from)) and is_equal_approx(float(flooded[index].to),float(entry.flooded[index].to)),"Tronçon %d de %s identique" % [index,id])

## Marais 41 à 60 (v0.242, lots 5ae3c06, 65638f3 et 933da20 de Codex) : calque de bassins par carte et quatre pièces dessinées.
func verify_marsh_layers() -> void:
	const MarshArt = preload("res://scripts/marsh_art.gd")
	var expected: Array = []
	for number in range(41,61): expected.append(str(Catalogue.definition(number).map_id))
	check(MarshArt.POOL_LAYERS.keys().size() == 20 and expected.all(func(id) -> bool: return MarshArt.POOL_LAYERS.has(id)),"Un calque de bassins pour chacune des cartes des missions 41 à 60")
	var references: Dictionary = {}
	for lot in ["marais_41_45","marais_46_50","marais_51_60"]:
		var path: String = ProjectSettings.globalize_path("res://").path_join("../design/essais/%s/Implantation.json" % lot)
		if FileAccess.file_exists(path): references.merge(JSON.parse_string(FileAccess.get_file_as_string(path)).pools)
	check(references.size() == 20,"Implantations de Codex lues pour les vingt cartes")
	for id in expected:
		var definition: Dictionary = Model.Maps.for_id(id)
		var layer: Dictionary = MarshArt.pool_layer(id)
		check(not layer.is_empty() and layer.texture.get_size() == layer.area.size*2.0,"Calque de bassins de %s dessiné au double de sa taille d'affichage" % id)
		if layer.is_empty(): continue
		var water: Array = definition.get("water_areas",MarshArt.POOLS)
		if references.has(id):
			var reference: Dictionary = references[id]
			check(layer.area == Rect2(reference.position[0],reference.position[1],reference.size[0],reference.size[1]),"Position et taille du calque de %s conformes à l'implantation" % id)
			check(water.size() == reference.water_areas.size() and range(water.size()).all(func(i: int) -> bool: return Rect2(water[i]).is_equal_approx(Rect2(reference.water_areas[i][0],reference.water_areas[i][1],reference.water_areas[i][2],reference.water_areas[i][3]))),"Les bassins de %s n'ont pas bougé depuis le dessin" % id)
		for pool in water:
			var rect: Rect2 = pool
			for corner in [rect.position,Vector2(rect.end.x,rect.position.y),rect.end,Vector2(rect.position.x,rect.end.y)]:
				check(layer.area.grow(1.0).has_point(View.project(corner)),"Le calque de %s couvre ses bassins" % id)
		for item in View.scenery_for(definition):
			check(MarshArt.prop_texture(id,item.kind,int(item.order)) != null,"Pièce dessinée pour chaque objet de %s (%s)" % [id,item.kind])
	for kind in ["willow","reeds"]: check(MarshArt.prop_key("marsh_court",kind,4) == kind and MarshArt.prop_key("marsh_nave",kind,3) == kind,"Saule et roseaux gardent leur pièce")
	check(MarshArt.prop_key("marsh_court","ruin",4) == "ruin_fallen" and MarshArt.prop_key("marsh_court","ruin",5) == "ruin","Arche ou mur effondré selon la parité de l'ordre de placement")
	check(MarshArt.prop_key("marsh_cloister","ruin",4) == "ruin" and MarshArt.prop_key("marsh_nave","ruin",5) == "ruin_fallen","Arche au Cloître submergé, mur effondré à la Nef")
	for key in MarshArt.PROP_FILES:
		var texture: Texture2D = Decor.texture(MarshArt.PROP_FILES[key])
		var frame: Rect2 = MarshArt.bounds(Vector2.ZERO,"ruin" if key == "ruin_fallen" else key)
		check(texture != null and absf(texture.get_width()/float(texture.get_height())-frame.size.x/frame.size.y) < 0.02,"Pièce %s au format de son cadre" % key)
	check(MarshArt.prop_texture("valley_ford","willow",1) == null and MarshArt.pool_layer("slate_pass").is_empty(),"Pas de pièce ni de bassin des marais hors des missions 41 à 60")

## Plus aucune carte refondue sans décor (v0.242) : garnison, aire de l'aigle, côtes et nécropole ont leurs pièces.
func verify_all_active() -> void:
	check(Decor.REWORKED_MAPS.is_empty(),"Aucune carte refondue n'est privée de décor")
	for number in [91,100,151,160,161,180,181,200]:
		var definition: Dictionary = Catalogue.definition(number)
		var board: Dictionary = Model.Maps.for_id(str(definition.map_id))
		for faction in [0,1]:
			check(not Decor.props(str(definition.map_id),str(board.decoration),faction).is_empty(),"Mission %d : décor refait affiché (faction %d)" % [number,faction])

## Pins et ardoises des missions 21 à 40 (v0.242, lot 6ecb5d3 de Codex) : pièces dessinées sur les pins et rochers de `scenery_for`, dans leurs cadres.
func verify_slate_props() -> void:
	var path: String = ProjectSettings.globalize_path("res://").path_join("../design/essais/ardoises_21_40/Implantation.json")
	if FileAccess.file_exists(path):
		var reference: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
		check(reference.maps.keys().size() == Decor.SLATE_MAPS.size() and reference.maps.keys().all(func(id) -> bool: return Decor.SLATE_MAPS.get(id,[]) == reference.maps[id]),"Choix de pièces par carte conformes à l'implantation de Codex")
		for key in reference.assets: check(Decor.SLATE_ASSETS[key][1] == Rect2(reference.assets[key].box[0],reference.assets[key].box[1],reference.assets[key].box[2],reference.assets[key].box[3]),"Cadre de la pièce %s conforme" % key)
	for key in Decor.SLATE_ASSETS:
		var image: Texture2D = Decor.texture(str(Decor.SLATE_ASSETS[key][0]))
		check(image != null and image.get_size() == Decor.SLATE_ASSETS[key][1].size*4.0,"Pièce %s dessinée au quadruple de son cadre" % key)
	var maps: Dictionary = {}
	for number in range(21,41):
		var definition: Dictionary = Model.Maps.for_id(str(Catalogue.definition(number).map_id))
		maps[definition.id] = true
		var scenery: Array[Dictionary] = View.scenery_for(definition)
		check(not scenery.is_empty(),"Mission %d : décor présent" % number)
		for item in scenery:
			var prop: Dictionary = Decor.slate_prop(str(definition.id),item.kind,int(item.order))
			check(not prop.is_empty(),"Mission %d : pièce dessinée pour chaque %s" % [number,item.kind])
			if prop.is_empty(): continue
			var options: Array = Decor.SLATE_MAPS[definition.id]
			var expected: String = options[2] if item.kind == "pine" else options[int(item.order)%2]
			check(prop.texture == Decor.texture(str(Decor.SLATE_ASSETS[expected][0])),"Mission %d : pin de la carte ou rocher selon la parité de l'ordre" % number)
			var rect: Rect2 = prop.rect
			var drawn := Rect2(View.project(item.point)+Vector2(rect.position.x*float(prop.scale)*(1.0 if float(prop.facing) > 0.0 else -1.0)-(rect.size.x*float(prop.scale) if float(prop.facing) < 0.0 else 0.0),rect.position.y*float(prop.scale)),rect.size*float(prop.scale))
			check(View.scenery_bounds(item).grow(0.01).encloses(drawn),"Mission %d : pièce dans le cadre de l'objet, même réduite ou retournée" % number)
	check(maps.size() == 11 and maps.keys().all(func(id) -> bool: return Decor.SLATE_MAPS.has(id)),"Onze cartes des Ardoises habillées")
	check(Decor.slate_prop("slate_pass","shrub",1).is_empty() and Decor.slate_prop("valley_ford","pine",1).is_empty() and Decor.slate_prop("marsh_basins","rock",1).is_empty(),"Pas de pièce des Ardoises ailleurs")
	check(Decor.slate_prop("slate_pass","rock",0).scale == 1.0 and Decor.slate_prop("slate_pass","rock",1).scale == 0.89 and Decor.slate_prop("slate_pass","rock",5).scale == 0.95,"Échelle 1, 0,89 ou 0,95 selon l'ordre")
	check(Decor.slate_prop("slate_pass","rock",1).facing == -1.0 and Decor.slate_prop("slate_pass","rock",7).facing == 1.0,"Miroir quand l'ordre modulo 5 est inférieur à 2")

## Décor du Gué, missions 1 à 20 (v0.243, lot 3feb9b09 de Codex) : cinq pièces sur les objets et arbres fixes, rivière et pont sur la carte d'ouverture.
func verify_ford_props() -> void:
	var path: String = ProjectSettings.globalize_path("res://").path_join("../design/essais/gue_01_20/Implantation.json")
	if FileAccess.file_exists(path):
		var reference: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
		for key in reference.props: check(Decor.FORD_ASSETS.has(key) and Decor.FORD_ASSETS[key][1] == Rect2(reference.props[key].rect[0],reference.props[key].rect[1],reference.props[key].rect[2],reference.props[key].rect[3]),"Cadre de %s conforme à l'implantation" % key)
		for key in reference.overlays: check(Decor.FORD_OVERLAYS.has(key) and Decor.FORD_OVERLAYS[key][1] == Rect2(reference.overlays[key].rect[0],reference.overlays[key].rect[1],reference.overlays[key].rect[2],reference.overlays[key].rect[3]),"Rectangle de %s conforme à l'implantation" % key)
	for key in Decor.FORD_ASSETS:
		var image: Texture2D = Decor.texture(str(Decor.FORD_ASSETS[key][0]))
		check(image != null and image.get_size() == Decor.FORD_ASSETS[key][1].size*4.0,"Pièce %s dessinée au quadruple de son cadre" % key)
	for key in Decor.FORD_OVERLAYS:
		var image: Texture2D = Decor.texture(str(Decor.FORD_OVERLAYS[key][0]))
		check(image != null and image.get_size() == Decor.FORD_OVERLAYS[key][1].size*2.0,"Calque %s dessiné au double de sa taille" % key)
	var maps: Dictionary = {}
	for number in range(1,21):
		var definition: Dictionary = Model.Maps.for_id(str(Catalogue.definition(number).map_id))
		maps[definition.id] = true
		for item in View.scenery_for(definition):
			var piece: Dictionary = Decor.ford_prop(str(definition.id),item.kind,int(item.order))
			check(not piece.is_empty(),"Mission %d : pièce dessinée pour chaque %s" % [number,item.kind])
			if piece.is_empty(): continue
			var rect: Rect2 = piece.rect
			var scale: float = float(piece.scale)
			var drawn := Rect2(View.project(item.point)+Vector2((rect.position.x if float(piece.facing) > 0.0 else -rect.end.x)*scale,rect.position.y*scale),rect.size*scale)
			check(View.scenery_bounds(item).grow(0.01).encloses(drawn),"Mission %d : pièce dans le cadre de l'objet, même réduite ou retournée" % number)
		for index in range(definition.trees.size()):
			check(not Decor.ford_tree(str(definition.id),index).is_empty(),"Mission %d : arbre fixe dessiné" % number)
	check(maps.size() == 10 and maps.keys().all(func(id) -> bool: return Decor.ford_map(str(id))),"Dix cartes du Gué habillées")
	check(Decor.ford_prop("ford_glade","pine",2).texture == Decor.texture("gue/pin_du_bois.png") and Decor.ford_prop("ford_glade","pine",3).texture == Decor.texture("gue/pin_du_gue.png"),"Pins du bois et du gué selon la parité de l'ordre")
	check(Decor.ford_prop("ford_glade","shrub",2).texture == Decor.texture("gue/buisson_fleuri.png") and Decor.ford_prop("ford_glade","shrub",3).texture == Decor.texture("gue/fougeres.png") and Decor.ford_prop("ford_glade","rock",3).texture == Decor.texture("gue/rocher_moussu.png"),"Buisson fleuri, fougères et roche moussue")
	check(is_equal_approx(float(Decor.ford_prop("ford_glade","rock",0).scale),0.91) and is_equal_approx(float(Decor.ford_prop("ford_glade","rock",1).scale),0.955) and is_equal_approx(float(Decor.ford_prop("ford_glade","rock",2).scale),1.0),"Taille 0,91, 0,955 ou 1 selon l'ordre")
	check(Decor.ford_prop("ford_glade","rock",6).facing == -1.0 and Decor.ford_prop("ford_glade","rock",7).facing == 1.0,"Miroir quand l'ordre modulo 5 est inférieur à 2")
	check(Decor.ford_prop("slate_pass","rock",1).is_empty() and Decor.ford_tree("marsh_basins",0).is_empty() and Decor.ford_overlay("ford_woods","riviere_du_gue").is_empty(),"Pièces du Gué limitées aux missions 1 à 20, rivière et pont à la carte d'ouverture")
	var river: Rect2 = Decor.ford_overlay("valley_ford","riviere_du_gue").rect
	for corner in [Vector2(5.86,0),Vector2(7.14,0),Vector2(7.14,10),Vector2(5.86,10)]: check(river.has_point(View.project(corner)),"La rivière dessinée couvre le lit de la rivière d'origine")
	var bridge: Rect2 = Decor.ford_overlay("valley_ford","pont_du_gue").rect
	for corner in [Vector2(5.8,6.55),Vector2(7.2,6.55),Vector2(7.2,7.45),Vector2(5.8,7.45)]: check(bridge.has_point(View.project(corner)),"Le pont dessiné couvre le tablier d'origine")

## Choix du terrain peint : biome, carte et camp. Des images déjà présentes tiennent lieu de couches.
func verify_terrain_choice() -> void:
	const A := "gue/pin_du_gue.png"
	const B := "gue/pin_du_bois.png"
	const C := "gue/rocher_moussu.png"
	const D := "gue/buisson_fleuri.png"
	const E := "gue/fougeres.png"
	var path := func(terrain: Dictionary, layer: String) -> String: return str(terrain[layer].resource_path).trim_prefix(Decor.ROOT) if terrain.has(layer) else ""
	Decor.clear_cache()
	Decor.data()["terrains"] = {
		"ford":{"backdrop":A,"base":B,"ground":C,"maps":{"valley_ford":{"base":D,"ground":E},"ford_glade":{"ground":E},"ford_woods":{"base":D,"ground":"gue/absente.png"}}},
		"slate":{"ground":C},
		"citadel":{"horde":{"backdrop":A},"alliance":{"backdrop":B}}}
	var own: Dictionary = Decor.terrain("valley_ford","valley",0)
	check(path.call(own,"backdrop") == A and path.call(own,"base") == D and path.call(own,"ground") == E,"Carte à silhouette propre : son socle et son sol, le fond du biome")
	for id in ["ford_glade","ford_woods","ford_ramparts"]:
		var shared: Dictionary = Decor.terrain(id,"none",0)
		check(path.call(shared,"backdrop") == A and path.call(shared,"base") == B and path.call(shared,"ground") == C,"Couple absent ou incomplet : socle et sol communs (%s)" % id)
	check(Decor.terrain("slate_pass","mountain",0).keys() == ["ground"],"Une couche absente laisse le dessin calculé")
	check(path.call(Decor.terrain("citadel_gates","citadel",0),"backdrop") == A and path.call(Decor.terrain("citadel_gates","citadel",1),"backdrop") == B,"Citadelle : terrain du camp adverse")
	check(Decor.terrain("volcano_threshold","volcanic",0).is_empty() and Decor.terrain("workshop_confluence","none",0).is_empty(),"Biome sans terrain peint : affichage actuel")
	Decor.clear_cache()

func alpha_at(image: Image, point: Vector2) -> float:
	var ratio: float = image.get_width()/Decor.TERRAIN_AREA.size.x
	var pixel := Vector2i((point*ratio).floor())
	return image.get_pixelv(pixel).a if Rect2i(Vector2i.ZERO,image.get_size()).has_point(pixel) else 0.0

## Terrains livrés : images à la bonne taille, et un sol peint sous tout ce que la carte pose dessus. À relancer pour chaque silhouette propre à une carte.
func verify_terrains() -> void:
	var declared: Dictionary = Decor.data().get("terrains",{})
	check(declared.has("ford"),"Le Gué a son terrain peint")
	var seen: Dictionary = {}
	for number in range(1,201):
		var definition: Dictionary = Model.Maps.for_id(str(Catalogue.definition(number).map_id))
		var id: String = str(definition.id)
		var biome: String = Decor.terrain_biome(id,str(definition.decoration))
		check((biome == "ford") == (number <= 20) and (biome == "slate") == (number > 20 and number <= 40),"Mission %d : biome du terrain reconnu" % number)
		if not declared.has(biome) or seen.has(id): continue
		seen[id] = true
		for faction in [0,1] if biome == "citadel" else [0]:
			var terrain: Dictionary = Decor.terrain(id,str(definition.decoration),faction)
			check(terrain.size() == 3,"Fond, socle et sol présents (%s)" % id)
			if terrain.size() != 3: continue
			for layer in terrain: check(terrain[layer].get_size() in [Vector2(1280,800),Vector2(2560,1600)],"Couche %s de %s à la taille de l'écran de jeu ou au double" % [layer,id])
			var ground: Image = terrain.ground.get_image()
			var carried := func(point: Vector2, message: String) -> void: check(alpha_at(ground,point) >= 0.9,"%s : %s sur le sol peint, %s" % [id,message,point])
			for route in (definition.routes if definition.has("routes") else [{"path_points":definition.path_points}]):
				var points: Array = route.path_points
				for index in range(points.size()-1):
					var start: Vector2 = View.project(points[index])
					var finish: Vector2 = View.project(points[index+1])
					var side: Vector2 = (finish-start).normalized().orthogonal()*10.0
					var steps: int = maxi(1,int(start.distance_to(finish)/6.0))
					for step in range(steps+1):
						var point: Vector2 = start.lerp(finish,float(step)/steps)
						for offset in [Vector2.ZERO,side,-side]: carried.call(point+offset,"chaussée")
			for slot in definition.slots:
				for offset in [Vector2.ZERO,Vector2(-26,0),Vector2(26,0),Vector2(0,-13),Vector2(0,13)]: carried.call(View.project(slot)+offset*0.98,"emplacement")
			for tree in definition.trees: carried.call(View.project(tree),"arbre")
			for item in View.scenery_for(definition): carried.call(View.project(item.point),"décor naturel")
			for prop in Decor.props(id,str(definition.decoration),faction): carried.call(View.project(prop.point),"pièce de décor")
			var anchor: Vector2 = View.project(definition.path_points[-1])
			var center: Vector2 = View.fortress_center(anchor)
			for corner in [anchor,center+Vector2(43,3),center+Vector2(0,23),center]: carried.call(corner,"cour de la forteresse")
			if id == "valley_ford":
				for along in range(41):
					for across in [5.9,6.5,7.1]: carried.call(View.project(Vector2(across,0.1+9.8*along/40.0)),"rivière")
	check(seen.size() >= 10,"Dix cartes du Gué contrôlées (%d)" % seen.size())

## Les textes posés à même le décor gardent un contour sombre : ils restent lisibles sur un fond clair.
func verify_backdrop_texts() -> void:
	var scene: Node = load("res://scripts/main.gd").new()
	root.add_child(scene)
	await process_frame
	for text in [scene.map_caption,scene.affix_label,scene.faction_label,scene.loadout_label,scene.hint_label,scene.version_label,scene.enemy_prompt]:
		check(text.get_theme_constant("outline_size") >= 4 and text.get_theme_color("font_outline_color").get_luminance() < 0.1,"Contour sombre sur « %s »" % text.text)
	scene.free()
