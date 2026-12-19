extends SceneTree
## Lots de Codex réunis en v0.331 : planches lissées à la réduction, gestes de tir du Rôdeur elfe (type 6) et du Mousquetaire nain (type 7), décor des missions 67 et 75.
## Affichage seulement. La scène modèle et ses scripts (`scenes/units`, `scripts/units`) restent un atelier : le jeu ne les charge pas.
const View = preload("res://scripts/valley_view.gd")
const Library = preload("res://scripts/animation_library.gd")
const ShopArt = preload("res://scripts/shop_art.gd")
## type, dossier, images, durée du geste, écart admis entre la pointe dessinée et le départ du tir (px)
const GESTURES: Array = [[6,"defender.alliance.ranger",20,0.6],[7,"defender.alliance.musketeer",16,0.48]]
const TIP_GAP := 2.0
const FOOT_GAP := 1.0
var checks: int = 0
var failures: int = 0

func check(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("ÉCHEC : "+text)

func _initialize() -> void: call_deferred("run_checks")

func run_checks() -> void:
	verify_filtering()
	for gesture in GESTURES: verify_gesture(gesture)
	verify_scenery()
	verify_workshop_apart()
	print("VISUALS_V331_TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)

## Toutes les planches des défenseurs et des attaquants de faction sont importées avec leurs réductions.
func verify_filtering() -> void:
	var sheets: int = 0
	for id in DirAccess.get_directories_at("res://assets/animations"):
		if not (id.begins_with("defender.") or id.begins_with("enemy.alliance.") or id.begins_with("enemy.horde.") or id in ["enemy.neutral.drowned","enemy.neutral.eagle","enemy.neutral.revenant"]): continue
		for file in DirAccess.get_files_at("res://assets/animations/"+id):
			if not file.ends_with(".png"): continue
			var path: String = "res://assets/animations/%s/%s" % [id,file]
			var settings := ConfigFile.new()
			check(settings.load(path+".import") == OK and bool(settings.get_value("params","mipmaps/generate",false)),path+" : filtrage demandé à l'import")
			check(load(path).get_image().has_mipmaps(),path+" : image importée avec ses réductions")
			sheets += 1
	check(sheets >= 206,"Planches parcourues : %d" % sheets)

func sheet_image(id: String, name: String) -> Image:
	var image: Image = load("res://assets/animations/%s/%s.png" % [id,name]).get_image()
	image.clear_mipmaps()
	if image.is_compressed(): image.decompress()
	image.convert(Image.FORMAT_RGBA8)
	return image

## Colonnes opaques d'une bande de lignes : (première, dernière), ou (-1, -1).
func span(image: Image, top: int, bottom: int) -> Vector2i:
	var found := Vector2i(-1,-1)
	for x in range(image.get_width()):
		for y in range(top,bottom):
			if image.get_pixel(x,y).a <= 0.5: continue
			if found.x < 0: found.x = x
			found.y = x
			break
	return found

func verify_gesture(gesture: Array) -> void:
	var type: int = gesture[0]
	var id: String = gesture[1]
	var spec: Dictionary = Library.spec_for(id)
	check(Library.defender_id(type) == id and not spec.is_empty(),id+" : description chargée")
	var attack: Dictionary = spec.animations.attack
	check(int(attack.frames) == gesture[2] and is_equal_approx(float(attack.duration),gesture[3]) and attack.mode == "event",id+" : geste complet, joué une fois par tir")
	# Le tir part sur la première pose : ni retard de départ, ni changement de règle.
	check(is_zero_approx(View.launch_delay({"type":type})),id+" : départ du tir à 0 s")
	check(Library.defender_state(spec,{"attack_age":0.0,"pulse":0.0}) == "attack" and Library.defender_state(spec,{"attack_age":gesture[3]-0.01,"pulse":0.0}) == "attack",id+" : geste du départ à la fin")
	check(Library.defender_state(spec,{"attack_age":gesture[3]+0.01,"pulse":0.0}) == "idle",id+" : retour à la garde")
	check(Library.frame_index(attack,Library.phase(attack,0.0,0.0,0.0)) == 0,id+" : première pose au départ du tir")
	var idle: Image = sheet_image(id,"idle")
	var sheet: Image = sheet_image(id,"attack")
	var frame: Image = sheet.get_region(Rect2i(Library.frame_region(attack,int(attack.frames)-1)))
	check(frame.get_data() == idle.get_data(),id+" : la dernière pose est la garde, au pixel près")
	var different: int = 0
	for index in range(int(attack.frames)-1):
		if sheet.get_region(Rect2i(Library.frame_region(attack,index))).get_data() != idle.get_data(): different += 1
	check(different == int(attack.frames)-1,id+" : toutes les poses du geste sont dessinées")
	# Les pieds se posent au centre de l'emplacement et le tir part de la pointe de l'arme.
	var destination: Rect2 = Library.destination(spec,attack)
	var scale: float = destination.size.y/idle.get_height()
	var used: Rect2i = idle.get_used_rect()
	var bottom: int = int(spec.foot[1])
	var boots: Vector2i = span(idle,bottom-int(used.size.y*0.08),mini(bottom+1,idle.get_height()))
	check(absf(destination.position.x+(boots.x+boots.y+1)*0.5*scale) < FOOT_GAP,id+" : bottes centrées sur l'emplacement (%.1f px)" % (destination.position.x+(boots.x+boots.y+1)*0.5*scale))
	var right: int = span(idle,0,idle.get_height()).y
	var rows: Vector2i = Vector2i(-1,-1)
	for y in range(idle.get_height()):
		if idle.get_pixel(right-3,y).a <= 0.5: continue
		if rows.x < 0: rows.x = y
		rows.y = y
	var tip: Vector2 = destination.position+Vector2(right+1,(rows.x+rows.y+1)*0.5)*scale
	check(tip.distance_to(ShopArt.MUZZLES[type]) < TIP_GAP,id+" : départ du tir à la pointe de l'arme (%s contre %s)" % [tip,ShopArt.MUZZLES[type]])
	for side in [-1.0,1.0]:
		var shot := {"type":type,"from":Vector2(6,6),"to":Vector2(6+3*side,6-3*side),"slot":0}
		var origin: Vector2 = View.shot_origin(shot)-View.project(shot.from)
		check(origin.distance_to(Vector2(tip.x*View.shot_facing(shot),tip.y)) < TIP_GAP and View.shot_facing(shot) == side,id+" : même départ une fois retourné")

func scenery(map: String, object: String) -> Array[Vector2]:
	var found: Array[Vector2] = []
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/decor/decor.json"))
	for place in find_map(data,map):
		if str(place.object).begins_with(object): found.append(Vector2(place.xy[0],place.xy[1]))
	return found

func find_map(node: Variant, map: String) -> Array:
	if node is Dictionary:
		if node.has(map) and node[map] is Array: return node[map]
		for key in node:
			var inside: Array = find_map(node[key],map)
			if not inside.is_empty(): return inside
	return []

## Mission 67 : deux amas de basalte nets. Mission 75 : fumerolles groupées près du premier coude.
func verify_scenery() -> void:
	var basalt: Array[Vector2] = scenery("volcano_organs","basalte")
	check(basalt.size() == 4,"Mission 67 : quatre basaltes")
	if basalt.size() == 4: check(maxf(basalt[0].distance_to(basalt[1]),basalt[2].distance_to(basalt[3])) < 2.0 and basalt[1].distance_to(basalt[2]) > 3.0,"Mission 67 : deux amas séparés")
	var vents: Array[Vector2] = scenery("ash_geysers","fumerolle")
	check(vents.size() == 3,"Mission 75 : trois fumerolles")
	for vent in vents: check(vent.x < 6.0,"Mission 75 : fumerolle près du premier coude")

## L'atelier d'animation applique ses propres dégâts : aucun script du jeu ne l'utilise et l'export ne l'emporte pas.
func verify_workshop_apart() -> void:
	var folders: Array[String] = ["res://scripts"]
	for folder in folders:
		for file in DirAccess.get_files_at(folder):
			if not file.ends_with(".gd"): continue
			var text: String = FileAccess.get_file_as_string(folder+"/"+file)
			check(not "scripts/units" in text and not "scenes/units" in text and not "UnitController" in text and not "animation_pipeline" in text,file+" : indépendant de l'atelier d'animation")
	for list in ["res://export_presets.cfg","res://Exporter_Windows.ps1","res://tests/export_sources.py"]:
		var text: String = FileAccess.get_file_as_string(list)
		check(text.length() > 500 and not "scripts/units" in text and not "scenes/units" in text and not "animation_pipeline" in text,list+" : atelier d'animation hors du paquet")
