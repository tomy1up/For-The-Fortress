extends SceneTree
## Médaillon des Éruptions au-dessus du défenseur visé (v0.289, maquette ffe021e3 de Codex, intégration demandée par le porteur) et bandeau sans numéro d'emplacement. Affichage seulement.
const Model = preload("res://scripts/valley_model.gd")
const View = preload("res://scripts/valley_view.gd")
const Catalogue = preload("res://scripts/campaign_catalogue.gd")
## Largeur du texte du bandeau : cadre de 430 px moins le pictogramme et les marges.
const TEXT_WIDTH := 382.0
var checks: int = 0
var failures: int = 0

func check(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("ÉCHEC : "+text)

func _initialize() -> void:
	verify_shape()
	verify_text()
	for number in range(61,81): verify_mission(number,number%2,false)
	for number in range(1,201):
		if str(Catalogue.recalled_affix(number,1).get("id","")) == "eruptions": verify_mission(number,number%2,true)
	verify_other()
	print("TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)

## Médaillon de 22 px, pictogramme de 18 px, centré 14 px au-dessus du haut de la pose fixe de chaque défenseur.
func verify_shape() -> void:
	check(View.ERUPTION_BADGE_RADIUS*2.0 == 22.0 and View.ERUPTION_BADGE_ICON == 18.0 and View.ERUPTION_BADGE_LIFT == 14.0,"Dimensions de la maquette")
	check(View.ERUPTION_BADGE_COLORS.keys() == ["warning","active"] and View.ERUPTION_BADGE_COLORS.warning.r > 0.9 and View.ERUPTION_BADGE_COLORS.warning.g > 0.5 and View.ERUPTION_BADGE_COLORS.active.g < 0.4,"Orange à l'annonce, rouge pendant l'arrêt")
	check(View.affix_icon({"id":"eruptions","state":"warning"}) != View.affix_icon({"id":"eruptions","state":"active"}) and View.affix_icon({"id":"eruptions","state":"warning"}) != null,"Un pictogramme par phase")
	for type in range(Model.ROSTER.size()):
		var art = View.defender_art(type)
		if not art.TEXTURES.has(type): continue
		var center: Vector2 = View.eruption_badge_center(Vector2(300,400),type)
		check(center.x == 300.0 and is_equal_approx(center.y,400.0+art.destination(type).position.y-14.0),"%s : médaillon au-dessus de la pose" % Model.ROSTER[type].name)
		check(center.y+View.ERUPTION_BADGE_RADIUS+3.0 <= 400.0+art.destination(type).position.y+0.001,"%s : la pointe ne mord pas sur la pose" % Model.ROSTER[type].name)

## Deux phrases, avec ou sans le préfixe du rappel, toujours dans le cadre et sans numéro d'emplacement.
func verify_text() -> void:
	var font: Font = ThemeDB.fallback_font
	for recalled in [false,true]:
		var m := Model.new(true,Model.Maps.for_id("valley_ford"))
		var affix: Dictionary = Catalogue.definition(71).combat_affix
		check(m.configure_recalled_affix(affix) if recalled else m.configure_combat_affix(affix),"Éruptions configurées")
		m.select_faction(0);m.gold = 9000
		for slot in range(6): m.buy(slot,slot%3)
		m.max_hp = 9000;m.fortress_hp = 9000
		m.start()
		var seen: Dictionary = {}
		for step in range(400):
			m.advance(0.1)
			if not m.active: break
			var banner: Dictionary = View.affix_banner_for(m,affix,recalled)
			if banner.is_empty(): continue
			seen[banner.state] = true
			var left: int = int(ceil(float(m.eruption_status().remaining)))
			var wanted: String = ("Rappel · " if recalled else "")+("Éruption dans %d s" % left if banner.state == "warning" else "Éruption · %d s d'arrêt" % left)
			check(str(banner.text) == wanted and not RegEx.create_from_string("\\bE[1-6]\\b").search(str(banner.text)),"Bandeau : « %s »" % banner.text)
			check(font.get_string_size(str(banner.text),HORIZONTAL_ALIGNMENT_LEFT,-1,15).x <= TEXT_WIDTH,"Bandeau dans son cadre : « %s »" % banner.text)
		check(seen.has("warning") and seen.has("active"),"Les deux phases sont observées")

func stage(view: Node2D) -> Array[Dictionary]:
	view._stage.clear();view._flat_marks.clear()
	view._stage_actors({});view._stage_effects({})
	view._stage.sort_custom(View.stage_before)
	return view._stage

## Vraies vagues : un médaillon, et un seul, pendant l'annonce et l'arrêt, à l'appui du défenseur visé, après ses cendres ; rien le reste du temps.
func verify_mission(number: int, faction: int, heroic: bool) -> void:
	var d: Dictionary = Catalogue.definition(number)
	var m := Model.new(true,Model.Maps.for_id(str(d.map_id)))
	m.configure_wave_set(d.get("wave_set_id",""));m.configure_combat_affix(d.get("combat_affix",{}))
	if heroic: m.configure_difficulty(1);m.configure_recalled_affix(Catalogue.recalled_affix(number,1))
	m.select_faction(faction);m.rng.seed = 500+number;m.gold = 9000;m.max_hp = 9000;m.fortress_hp = 9000
	for slot in [0,2,3,5]: m.buy(slot,faction*3+slot%3)
	var view := View.new();view.model = m
	m.start()
	var phases: Dictionary = {}
	var label: String = "Mission %d%s" % [number," héroïque" if heroic else ""]
	for step in range(240):
		m.advance(0.15)
		if not m.active: break
		var status: Dictionary = m.eruption_status()
		var before: String = "%d|%s" % [m.event_log.size(),m.rng.state]
		var items: Array[Dictionary] = stage(view)
		var badges: Array = items.filter(func(i): return i.kind == "eruption_badge")
		check(badges.size() == (0 if status.is_empty() else 1),label+" : un médaillon pendant l'éruption, aucun sinon")
		check(before == "%d|%s" % [m.event_log.size(),m.rng.state],label+" : le combat n'est pas touché")
		if badges.is_empty(): continue
		phases[status.state] = true
		check(not m.defenders[status.slot].is_empty(),label+" : un défenseur est toujours visé")
		var point: Vector2 = View.project(m.slots[status.slot])
		check(badges[0].depth == point.y and badges[0].rank == View.STAGE_ABOVE,label+" : à l'appui du défenseur visé")
		var ashes: Array = items.filter(func(i): return i.kind == "eruption")
		var unit: Array = items.filter(func(i): return i.kind == "defender" and i.depth == point.y)
		check(items.find(badges[0]) > items.find(ashes[0]) and not unit.is_empty() and items.find(badges[0]) > items.find(unit[0]),label+" : après le défenseur et ses cendres")
		var bound: Array = badges[0].draw.get_bound_arguments()
		check(bound[0] == point and int(bound[1]) == int(m.defenders[status.slot].type) and str(bound[2]) == str(status.state),label+" : bonne unité, bonne phase")
	check(phases.has("warning") and phases.has("active"),label+" : annonce et arrêt observés")
	view.free()

## Sans Éruptions, ou hors combat, aucun médaillon.
func verify_other() -> void:
	for number in [5,101,164]:
		var d: Dictionary = Catalogue.definition(number)
		var m := Model.new(true,Model.Maps.for_id(str(d.map_id)));m.configure_wave_set(d.get("wave_set_id",""));m.configure_combat_affix(d.get("combat_affix",{}))
		m.select_faction(0);m.gold = 900;m.buy(1,0)
		var view := View.new();view.model = m
		for step in range(40):
			if step == 1: m.start()
			m.advance(0.5)
			check(stage(view).all(func(i): return i.kind != "eruption_badge"),"Mission %d : pas de médaillon" % number)
		view.free()
	var source: String = FileAccess.get_file_as_string("res://scripts/valley_view.gd")
	check(source.contains("pose.get(\"guard_age\",_ambient_clock())"),"Respiration des défenseurs figée pendant les captures automatiques")
