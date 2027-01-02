extends SceneTree
## Missions au champ de bataille propre (décision du porteur, 2 janvier 2027 : « il faut qu'aucune mission ne se ressemble »). Aujourd'hui les missions 11 à 20 :
## tracé, emplacements et vagues propres, pour tous les plateaux et pour les deux factions. Fiche : `design/Missions_uniques.md`.
const Main = preload("res://scripts/main.gd")
const Model = preload("res://scripts/valley_model.gd")
const View = preload("res://scripts/valley_view.gd")
const Catalogue = preload("res://scripts/campaign_catalogue.gd")
const Unique = preload("res://scripts/unique_missions.gd")
const Reference = preload("res://tests/reference_army.gd")
const Replay = preload("res://tests/report_replay.gd")
const Report = preload("res://scripts/run_report.gd")
## Part commune maximale de deux tracés, symétries comprises : 1 pour deux routes identiques. Les dix premières cartes atteignent 0,56.
const LIKENESS := 0.62
var checks := 0
var failures := 0
func check(value: bool, message: String) -> void:
	checks += 1
	if not value:
		failures += 1
		push_error(message)
func _initialize() -> void: call_deferred("run_checks")

func run_checks() -> void:
	check(Unique.CAMPAIGN.keys() == range(11,21) and Unique.BOARDS.size() == 10 and Unique.WAVES.size() == 10,"Dix missions propres, de la 11 à la 20")
	var roads: Dictionary = {}
	for number in range(1,Catalogue.TOTAL_MISSIONS+1): roads[number] = road(Model.Maps.for_id(Catalogue.definition(number).map_id))
	var counts: Dictionary = {};var sides: Dictionary = {}
	for number in Unique.CAMPAIGN:
		verify_board(number)
		verify_waves(number)
		for other in roads:
			if other == number: continue
			var shared: float = likeness(roads[number],roads[other])
			check(shared <= LIKENESS,"Missions %d et %d : %d %% de route commune" % [number,other,roundi(shared*100.0)])
		var map: Dictionary = Model.Maps.for_id(Unique.CAMPAIGN[number])
		counts[map.slots.size()] = true;sides[map.get("fortress_side","east")] = true
	check(counts.size() >= 4 and counts.has(4) and counts.has(8),"De quatre à huit emplacements selon la mission")
	check(sides.size() >= 3,"La forteresse change de côté selon la mission")
	check(likeness(roads[11],roads[11]) == 1.0 and likeness(roads[1],road(Model.Maps.for_id("valley_ford"))) == 1.0,"La mesure reconnaît deux routes identiques")
	var lists: Array = Unique.WAVES.values()
	for index in range(lists.size()):
		for other in range(index): check(JSON.stringify(lists[index]) != JSON.stringify(lists[other]),"Deux missions n'ont jamais les mêmes vagues")
		check(JSON.stringify(lists[index]) != JSON.stringify(Model.Campaign.waves_for("ford_banks")),"Aucune mission ne reprend les anciennes vagues du chapitre")
	for faction in [0,1]:
		for number in Unique.CAMPAIGN: verify_difficulty(number,faction)
	print("UNIQUE_MISSIONS_TESTS checks=%d failures=%d" % [checks,failures]);quit(0 if failures == 0 else 1)

## Cases de la route, à la demi-case.
func road(map: Dictionary) -> Dictionary:
	var cells: Dictionary = {}
	for route in map.get("routes",[map]):
		for step in range(1,route.path_points.size()):
			var from: Vector2 = route.path_points[step-1];var to: Vector2 = route.path_points[step]
			var count: int = maxi(1,roundi(maxf(absf(to.x-from.x),absf(to.y-from.y))*2.0))
			for index in range(count+1): cells[Vector2i((from.lerp(to,float(index)/count)*2.0).round())] = true
	return cells

## Part commune de deux routes, la plus forte entre la première et ses trois symétries.
func likeness(first: Dictionary, second: Dictionary) -> float:
	var best := 0.0
	for flip in [Vector2i(0,0),Vector2i(1,0),Vector2i(0,1),Vector2i(1,1)]:
		var shared := 0
		for cell in first:
			if second.has(Vector2i(36-cell.x if flip.x else cell.x,20-cell.y if flip.y else cell.y)): shared += 1
		best = maxf(best,float(shared)/(first.size()+second.size()-shared))
	return best

func verify_board(number: int) -> void:
	var tag: String = "Mission %d" % number
	var data: Dictionary = Catalogue.definition(number);var map: Dictionary = Model.Maps.for_id(data.map_id)
	check(data.available and data.chapter == 2 and data.title == map.title and data.po == 60 and data.xp == 100 and data.waves == 10,tag+" : jouable, mêmes gains que le chapitre")
	check(Model.Maps.validation_error(map).is_empty(),tag+" : carte valide")
	check(Model.Maps.from_data(JSON.parse_string(JSON.stringify(Model.Maps.to_data(map)))) == map,tag+" : un rapport transporte exactement la carte")
	var routes: Array = map.get("routes",[map])
	var anchor: Vector2 = View.project(map.path_points[-1]);var fortress: Rect2 = View.fortress_bounds(anchor,View.fortress_shift(map))
	check(Rect2(302,90,942,630).encloses(fortress),tag+" : forteresse entière entre les panneaux")
	for index in range(routes.size()):
		var gate: Vector2 = routes[index].path_points[0]
		check(gate.x == 0.0 or (gate.y == 0.0 and gate.x <= 7.0),tag+" : les ennemis arrivent par un bord du fond, jamais par le bas (remarque du porteur, 2 janvier 2027)")
		check(routes[index].path_points[-1] == map.path_points[-1],tag+" : une seule forteresse")
		for other in range(index): check(View.project(gate).distance_to(View.project(routes[other].path_points[0])) >= 40.0,tag+" : entrées séparées")
		for step in range(1,routes[index].path_points.size()-2): check(not fortress.grow(-12.0).has_point(View.project(routes[index].path_points[step])),tag+" : la forteresse ne cache pas un virage")
	for index in range(map.slots.size()):
		var slot: Vector2 = map.slots[index]
		check(not fortress.has_point(View.project(slot)),tag+" : emplacement %d visible devant la forteresse" % (index+1))
		for route in routes:
			for step in range(1,route.path_points.size()): check(slot.distance_to(Geometry2D.get_closest_point_to_segment(slot,route.path_points[step-1],route.path_points[step])) >= 1.0,tag+" : emplacement %d hors de la route" % (index+1))
		for other in range(index): check(slot.distance_to(map.slots[other]) >= 2.0,tag+" : emplacements séparés")
		# Le repère de portée suit la route sans jamais peindre le terrain qu'elle entoure (mission 16, dont la route se recoupe).
		for radius in [3.5,4.0,5.5,8.0]:
			var sections: Array[PackedVector2Array] = []
			for route in routes: sections.append_array(View.covered_route(slot,radius,route.path_points,route.path_length))
			var bands: Dictionary = View.covered_route_bands(sections,slot,radius)
			check(not bands.ink.is_empty(),tag+" : emplacement %d, route couverte visible" % (index+1))
			for patch in bands.ink+bands.accent:
				for place in map.slots: check(not Geometry2D.is_point_in_polygon(View.project(place),patch),tag+" : portée %.1f, le repère ne remplit pas le terrain" % radius)

func verify_waves(number: int) -> void:
	var tag: String = "Mission %d" % number
	var set_id: String = Catalogue.definition(number).wave_set_id
	check(Unique.base_set(set_id) == "ford_banks" and Unique.base_set("ford") == "ford" and Model.Campaign.waves_for(set_id) == Unique.WAVES[set_id],tag+" : vagues propres, rencontres du chapitre")
	var turtles := 0
	for faction in [0,1]:
		for wave in range(1,11):
			var extra: Array = Catalogue.wave_reinforcements(number,faction)
			var forecast: Dictionary = Model.wave_forecast(wave,faction,100,set_id,extra)
			check(forecast.total >= 4 and forecast.total <= 44,tag+", vague %d : %d attaquants" % [wave,forecast.total])
			check(forecast.groups.size() <= Main.FORECAST_GROUPS,tag+", vague %d : tous les groupes tiennent dans la prévision" % wave)
			var schedule: Array = Model.Campaign.schedule(wave,set_id,extra)
			check(schedule.size() == forecast.total and schedule[-1].time <= 60.0,tag+", vague %d : entrées en moins d'une minute" % wave)
			var bosses := 0
			for group in forecast.groups:
				if group.type == 8: turtles += group.count
				if group.type == 7: bosses += group.count
				check(not (group.type in [3,4,5,6] and wave < 4) and not (group.type == 6 and wave < 6),tag+", vague %d : chaque ennemi paraît à sa vague habituelle" % wave)
			check(bosses == (1 if wave == 10 else 0),tag+", vague %d : le boss ferme la mission" % wave)
	check(turtles > 0,tag+" : la nouveauté du chapitre est présente")

## L'armée de référence gagne, et la partie se rejoue à l'identique. Talents d'un joueur arrivé à la mission par son seul parcours.
func verify_difficulty(number: int, faction: int) -> void:
	var data: Dictionary = Catalogue.definition(number)
	var percent: int = Catalogue.faction_hp_percent(number,faction)
	check(percent >= 100 and Catalogue.faction_hp_percent(number,faction,Catalogue.HEROIC) >= roundi(percent*1.05)-1,"Mission %d, faction %d : l'Héroïque reste plus dur que le Normal" % [number,faction])
	var model = Model.new(true,Model.Maps.for_id(data.map_id))
	check(model.configure_wave_set(data.wave_set_id) and model.configure_enemy_hp(percent) and model.configure_wave_reinforcements(Catalogue.wave_reinforcements(number,faction)),"Mission %d : réglages acceptés" % number)
	model.meta_ranks = Reference.ranks(faction,number);model.select_faction(faction);model.rng.seed = 7
	Reference.play(model,Reference.types(faction,number),Reference.slots(faction,number))
	check(model.phase == "victory","Mission %d, faction %d : l'armée de référence gagne (vague %d)" % [number,faction,model.wave])
	check(Replay.verify(JSON.parse_string(JSON.stringify(Report.build(model)))).ok,"Mission %d, faction %d : la partie se rejoue à l'identique" % [number,faction])
