extends SceneTree
## Plateau sans étiquettes E1 à E6 (v0.286, décision du porteur) : les losanges, les pointes dorées, la sélection à la souris et au clavier, la fiche et les entrées ennemies restent.
const Main = preload("res://scripts/main.gd")
const Model = preload("res://scripts/valley_model.gd")
const View = preload("res://scripts/valley_view.gd")
const Catalogue = preload("res://scripts/campaign_catalogue.gd")
var checks: int = 0
var failures: int = 0
var mission: int = 1

func check(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("ÉCHEC : "+text)

func _process(_delta: float) -> bool:
	if mission <= 200:
		for number in range(mission,mini(mission+10,201)): verify_map(number)
		mission += 10
		return false
	verify_source()
	for faction in range(2): verify_screen(faction)
	print("TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)
	return true

## Sur chaque carte : six emplacements, chacun retrouvé au centre de son losange, et des pointes dorées dans ses bouts.
func verify_map(number: int) -> void:
	var m := Model.new(true,Model.Maps.for_id(str(Catalogue.definition(number).map_id)))
	check(m.slots.size() == 6,"Mission %d : six emplacements" % number)
	for slot in range(m.slots.size()):
		var center: Vector2 = View.project(m.slots[slot])
		var corners: Array[PackedVector2Array] = View.slot_corners(center)
		check(corners.size() == 2 and corners[0][1] == center+Vector2(-26,0) and corners[1][1] == center+Vector2(26,0),"Mission %d, emplacement %d : pointes aux deux bouts du losange" % [number,slot+1])
		for corner in corners:
			for point in corner: check(Rect2(center-Vector2(26,4.5),Vector2(52,9)).grow(0.01).has_point(point),"Mission %d, emplacement %d : pointes dans le losange" % [number,slot+1])

## Plus aucun numéro d'emplacement dessiné sur le plateau ; le bandeau d'éruption, hors plateau, garde le sien.
func verify_source() -> void:
	var source: String = FileAccess.get_file_as_string("res://scripts/valley_view.gd")
	check(source.count("\"E%d") == 1 and source.contains("effect = \"E%d %s\""),"Aucun numéro d'emplacement dessiné sur le plateau")
	check(not source.contains("_draw_slot_marker") and source.contains("if selected == index: _draw_slot_selection(center)"),"Les pointes dorées ne marquent que l'emplacement sélectionné")

func verify_screen(faction: int) -> void:
	var scene = Main.new();root.add_child(scene);scene.set_process(false);scene._choose_faction(faction)
	scene.model.gold = 5000
	scene._update_interface()
	check(scene.hint_label.text.contains("E1 à E6") and scene.hint_label.text.contains("touches 1–6"),"L'aide clavier garde les numéros : %s" % scene.hint_label.text)
	for slot in range(6):
		scene.selected = slot;scene.map_view.selected = slot;scene._update_interface()
		check(scene.title_label.text.begins_with("E%d" % (slot+1)),"La fiche nomme l'emplacement libre : %s" % scene.title_label.text)
		check(scene.model.buy(slot,faction*3+slot%3),"Défenseur posé en E%d" % (slot+1))
		scene._update_interface()
		check(scene.title_label.text.begins_with("E%d" % (slot+1)),"La fiche nomme l'emplacement occupé : %s" % scene.title_label.text)
	scene.free()
	# Entrées ennemies toujours numérotées sur les cartes à plusieurs routes.
	var m := Model.new(true,Model.Maps.for_id(str(Catalogue.definition(134).map_id)))
	scene = Main.new();scene.model = m;scene.mission_definition = {};root.add_child(scene);scene.set_process(false);scene._choose_faction(faction);scene._update_interface()
	var labels: Array[Dictionary] = scene.map_view.entry_label_layouts()
	check(labels.size() == 3 and labels[0].title.begins_with("ENTRÉE 1") and labels[2].title.begins_with("ENTRÉE 3"),"Étiquettes d'entrée conservées")
	scene.free()
