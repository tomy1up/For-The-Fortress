extends SceneTree
## Miniatures de campagne (v0.281, quatorze lots de Codex validés le 30 novembre 2026) : pièces posées sans rien recouvrir, tronçons inondés, entrées, forteresse et légende, sur les 200 missions et dans les deux factions.
const Miniature = preload("res://scripts/campaign_miniature.gd")
const Screen = preload("res://scripts/campaign_screen.gd")
const Catalogue = preload("res://scripts/campaign_catalogue.gd")
const Maps = preload("res://scripts/map_definition.gd")
const View = preload("res://scripts/valley_view.gd")
const SIZE := Vector2(358,144)
## Pièces attendues par décor : minimum et maximum.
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
	check(entries_total == 277,"Deux cent soixante-dix-sept entrées numérotées : %d" % entries_total)
	verify_citadels()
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
		check(layout.id == id and layout.slots.size() == 6 and layout.paths.size() == definition.get("routes",[definition]).size(),"Mission %d : tracés et emplacements de la carte" % number)
		var pieces: Array[Dictionary] = preview.pieces(layout)
		check(pieces.size() >= EXPECTED[kind][0] and pieces.size() <= EXPECTED[kind][1],"Mission %d, faction %d : %d pièces (%s)" % [number,faction,pieces.size(),kind])
		var fortress: Rect2 = Miniature.fortress_area(layout.paths[0][-1],faction)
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
func verify_screen() -> void:
	for faction in range(2):
		var preview: Control = preview_for("id_inconnu",faction)
		check(preview.geometry().is_empty() and preview.mouse_filter == Control.MOUSE_FILTER_IGNORE,"Carte inconnue vide, souris libre")
		preview.free()
	check(Screen.TerrainPreview == Miniature,"L'écran de campagne utilise la miniature")
	for index in range(3): check(View.entry_color(index) == [Color("e5c779"),Color("83c4c6"),Color("c8a6e3")][index],"Entrée %d à la couleur de la prévision" % (index+1))
