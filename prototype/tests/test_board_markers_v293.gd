extends SceneTree
## Neuf repères de plateau de Codex (v0.293, acceptés par le porteur le 1er décembre 2026, branchement demandé : « Oui, branche-les ») : liseré de synergie, pastille de niveau en mission 122,
## touches de clavier, flèches d'entrée, cartouches d'entrées multiples, jauge de la forteresse, bulle courte et sa place, barres des ennemis indemnes. Affichage seulement.
const Main = preload("res://scripts/main.gd")
const Model = preload("res://scripts/valley_model.gd")
const View = preload("res://scripts/valley_view.gd")
const Catalogue = preload("res://scripts/campaign_catalogue.gd")
const Report = preload("res://scripts/run_report.gd")
var checks: int = 0
var failures: int = 0
var breaths: int = 0

func check(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("ÉCHEC : "+text)

func _initialize() -> void: call_deferred("run")

## Une image de temps en temps : le lanceur n'en accorde que 120 à une suite.
func breathe() -> void:
	breaths += 1
	if breaths%6 == 0: await process_frame

func run() -> void:
	for number in range(1,201):
		await breathe()
		verify_map(number)
	verify_labels()
	verify_gauge()
	verify_bubble()
	verify_bars()
	for faction in range(2): await verify_screen(faction)
	verify_source()
	print("TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)

func routes_of(m: RefCounted) -> Array[PackedVector2Array]:
	var result: Array[PackedVector2Array] = []
	for route in View.routes_for(m.map_definition):
		var points := PackedVector2Array()
		for point in route.path_points: points.append(View.project(point))
		result.append(points)
	return result

func diamond(center: Vector2) -> PackedVector2Array:
	return PackedVector2Array([center+Vector2(-26,0),center+Vector2(0,-13),center+Vector2(26,0),center+Vector2(0,13)])

func verify_map(number: int) -> void:
	var tag: String = "Mission %d" % number
	var m := Model.new(true,Model.Maps.for_id(str(Catalogue.definition(number).map_id)))
	var view := View.new();view.model = m
	# Flèches d'entrée : dans l'axe du premier tronçon, devant le point de départ, hors des cases.
	for route in routes_of(m):
		var arrow: PackedVector2Array = View.entrance_arrow(route)
		check(arrow.size() == 7 and not Geometry2D.triangulate_polygon(arrow).is_empty(),tag+" : flèche dessinable")
		var forward: Vector2 = route[0].direction_to(route[1])
		check(arrow[3].is_equal_approx(route[0]-forward*10.0),tag+" : pointe à 10 px du départ, dans l'axe de la route")
		check(is_equal_approx((arrow[0].lerp(arrow[6],0.5)).distance_to(arrow[3]),22.0) and is_equal_approx(arrow[2].distance_to(arrow[4]),12.0) and is_equal_approx(arrow[0].distance_to(arrow[6]),5.4),tag+" : 22 px de long, tête de 12, tige de 5,4")
		for slot in m.slots: check(Geometry2D.intersect_polygons(arrow,diamond(View.project(slot))).is_empty(),tag+" : flèche hors des cases")
		for point in arrow: check(Rect2(302,60,978,540).has_point(point),tag+" : flèche dans la zone de carte")
	# Cartouches d'entrées multiples : avec et sans effectif.
	for busiest in range(-2,m.routes.size()):
		if m.routes.size() < 2: break
		var forecast: Array[Dictionary] = []
		if busiest > -2:
			for index in range(m.routes.size()): forecast.append({"route_id":m.routes[index].id,"count":112 if index == busiest else 8})
		view.entry_forecast = forecast
		var labels: Array[Dictionary] = view.entry_label_layouts()
		check(labels.size() == m.routes.size(),tag+" : un cartouche par entrée")
		for index in range(labels.size()):
			var label: Dictionary = labels[index]
			check(label.number == index+1 and label.count == (-1 if busiest == -2 else 112 if index == busiest else 8) and label.main == (index == busiest) and label.color == View.entry_color(index),tag+" : numéro, effectif et entrée principale")
			check(label.area.size.y == 24.0 and (label.area.size.x == 28.0 if busiest == -2 else label.area.size.x >= 64.0),tag+" : taille du cartouche")
			if busiest > -2: check(35.0+view.font.get_string_size("×%d" % label.count,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x+6.0 <= label.area.size.x,tag+" : l'effectif tient")
			check(is_equal_approx(label.area.end.y,View.project(m.routes[index].path_points[0]).y-76.0) or label.area.position.distance_to(View.project(m.routes[index].path_points[0])+Vector2(-label.area.size.x*0.5,-100.0)) <= 40.0,tag+" : cartouche au-dessus de son entrée")
			for route in routes_of(m): check(Geometry2D.intersect_polygons(View.entrance_arrow(route),PackedVector2Array([label.area.position,Vector2(label.area.end.x,label.area.position.y),label.area.end,Vector2(label.area.position.x,label.area.end.y)])).is_empty(),tag+" : cartouche et flèche séparés")
	# Pastille de niveau : dégagée partout, écartée en 122 seulement.
	var anchor: Vector2 = View.project(m.path_points[-1]);var castle: Vector2 = View.fortress_center(anchor)
	for slot in range(6):
		var point: Vector2 = View.project(m.slots[slot])
		var spot: Vector2 = View.level_badge_spot(point,anchor)
		check((spot == View.BADGE_FAR_SPOT) == (number == 122 and slot == 5),tag+", emplacement %d : pastille écartée en 122 seulement" % (slot+1))
		if point.y < castle.y: check(not View.behind_fortress(point+spot-castle),tag+", emplacement %d : pastille jamais cachée par la forteresse" % (slot+1))
		if spot == View.BADGE_FAR_SPOT: check(not View.near_fortress(point+spot-castle,12.0),tag+" : pastille dégagée à 12 px")
	# Jauge de la forteresse : au pied du bâtiment, au-dessus du panneau de la fiche.
	var gauge: Rect2 = View.fortress_gauge_area(anchor)
	check(gauge.size == Vector2(70,8) and gauge.position.y == castle.y+27.0 and is_equal_approx(gauge.get_center().x,castle.x) and gauge.end.y < 572.0 and gauge.end.x < 1256.0,tag+" : jauge au pied de la forteresse")
	# Touches : la première place libre, jamais l'une sur l'autre.
	for army in range(4):
		m.reset();m.select_faction(number%2);m.gold = 90000
		for slot in range(6): if army == 1 or (army == 2 and slot%2 == 0) or (army == 3 and slot%2 == 1): m.buy(slot,(number%2)*3+slot%3)
		var places: Array[int] = view.keycap_places()
		check(places.size() == 6 and (army != 0 or places[0] == 0),tag+" : une place par case")
		for slot in range(6):
			var area: Rect2 = View.keycap_area(View.project(m.slots[slot]),places[slot])
			check(area.size == Vector2(18,16) and Rect2(302,60,978,540).encloses(area),tag+" : touche %d dans la zone de carte" % (slot+1))
			for other in range(slot): check(not area.grow(0.5).intersects(View.keycap_area(View.project(m.slots[other]),places[other])),tag+" : touches %d et %d séparées" % [other+1,slot+1])
			for place in range(places[slot]): # une place d'avant n'est laissée que si elle est prise
				var box: Rect2 = View.keycap_area(View.project(m.slots[slot]),place).grow(1.0)
				var taken: bool = false
				for other in range(6):
					if not m.defenders[other].is_empty() and View.defender_footprint(View.project(m.slots[other]),int(m.defenders[other].type)).intersects(box): taken = true
					if other < slot and View.keycap_area(View.project(m.slots[other]),places[other]).grow(1.0).intersects(box): taken = true
				check(taken,tag+" : touche %d écartée seulement si sa place est prise" % (slot+1))
			# une place libre de tout défenseur et de toute touche déjà posée est toujours préférée
			var open: Array = range(View.KEYCAP_PLACES.size()).filter(func(place: int) -> bool: return keycap_free(m,places,slot,place))
			check(open.is_empty() or places[slot] == int(open[0]),tag+" : touche %d à la première place libre" % (slot+1))
	view.free()

func keycap_free(m: RefCounted, places: Array[int], slot: int, place: int) -> bool:
	var box: Rect2 = View.keycap_area(View.project(m.slots[slot]),place).grow(1.0)
	for other in range(6):
		if not m.defenders[other].is_empty() and View.defender_footprint(View.project(m.slots[other]),int(m.defenders[other].type)).intersects(box): return false
		if other < slot and View.keycap_area(View.project(m.slots[other]),places[other]).grow(1.0).intersects(box): return false
	return true

func verify_labels() -> void:
	for case in [[0,0,[],true],[0,-1,[0],true],[0,-1,[1],false],[1,0,[2],false],[2,-1,[0,2],true]]: check(View.entry_label_filled(case[0],case[1],case[2]) == case[3],"Cartouche rempli : survol ou ennemi inspecté")
	for type in range(Model.ROSTER.size()): # encombrement fixe : les deux orientations
		var area: Rect2 = View.defender_art(type).destination(type);var body: Rect2 = View.defender_footprint(Vector2(100,100),type)
		check(body.grow(0.01).encloses(Rect2(area.position+Vector2(100,100),area.size)) and is_equal_approx(body.get_center().x,100.0),"Défenseur %d : encombrement des deux côtés" % type)
	var outline: PackedVector2Array = View.keycap_outline(Rect2(0,0,18,16),2.0)
	check(outline.size() == 8 and not outline.has(Vector2.ZERO) and outline.has(Vector2(2,0)) and outline.has(Vector2(18,14)),"Touche aux angles coupés")

func verify_gauge() -> void:
	for maximum in [1,5,20,31,90]:
		var last: float = -1.0
		for hp in range(maximum+1):
			var fill: float = View.fortress_gauge_fill(hp,maximum)
			check((fill == 0.0) == (hp == 0) and fill >= last and fill <= 68.0 and (hp == 0 or fill >= 2.0) and fill == roundf(fill),"Jauge %d/%d : %s px" % [hp,maximum,fill])
			last = fill
		check(last == 68.0,"Jauge pleine à %d PV" % maximum)
	check(View.fortress_gauge_fill(10,0) == 0.0 and View.fortress_gauge_fill(-3,20) == 0.0,"Jauge vide sans PV")
	var view := View.new();view.model = Model.new()
	for case in [[20,20,false],[19,20,true],[0,20,true],[24,24,false],[20,24,true]]:
		view.model.max_hp = case[1];view.model.fortress_hp = case[0]
		check(view.fortress_gauge_visible() == case[2],"Jauge visible dès le premier PV perdu : %d/%d" % [case[0],case[1]])
	view.model = null;check(not view.fortress_gauge_visible(),"Aucune jauge sans partie")
	check(View.FORTRESS_GAUGE_FILLS.size() == 4 and View.FORTRESS_GAUGE_FILLS[0] != View.FORTRESS_GAUGE_FILLS[1] and View.FORTRESS_GAUGE_FILLS[1] != View.FORTRESS_GAUGE_FILLS[2],"Une couleur par état")
	view.free()

func verify_bubble() -> void:
	check(View.breach_text(1,1) == "−1 PV" and View.breach_text(1,20) == "−20 PV" and View.breach_text(2,3) == "−3 PV · 2 passés" and View.breach_text(12,40) == "−40 PV · 12 passés","Bulle courte")
	var center := Vector2(800,300)
	var none: Array[Rect2] = []
	check(View.breach_shift(center,90.0,200.0,none) == 0.0,"Sans barre : bulle centrée")
	var bars: Array[Rect2] = [Rect2(820,210,24,4)]
	check(View.breach_shift(center,90.0,200.0,bars) == -32.0,"Barre à droite : premier décalage qui la dégage")
	bars = [Rect2(740,210,24,4)];check(View.breach_shift(center,90.0,200.0,bars) == 16.0,"Barre à gauche : 16 px suffisent")
	bars = [Rect2(700,210,200,4)];check(View.breach_shift(center,90.0,200.0,bars) == 0.0,"Aucune place libre : la moins couvrante, la première")
	bars = [Rect2(700,260,200,4)];check(View.breach_shift(center,90.0,200.0,bars) == 0.0,"Une barre ailleurs ne décale rien")
	var rng := RandomNumberGenerator.new();rng.seed = 293
	for step in range(400):
		var at := Vector2(rng.randf_range(400,1230),300);var width: float = rng.randf_range(80,170)
		var list: Array[Rect2] = []
		for index in range(rng.randi_range(0,4)): list.append(Rect2(at+Vector2(rng.randf_range(-110,90),rng.randf_range(-115,-60)),Vector2(24,4)))
		var chosen: float = View.breach_shift(at,width,200.0,list)
		check(chosen in View.BREACH_SHIFTS,"Décalage de la liste")
		var cover := func(shift: float) -> float:
			var box := Rect2(Vector2(clampf(at.x-width*0.5+shift,330.0,1256.0-width),200.0),Vector2(width,30))
			if shift != 0.0 and (at.x < box.position.x+12.0 or at.x > box.end.x-12.0): return INF
			var total: float = 0.0
			for bar in list: total += box.grow(3.0).intersection(bar).get_area()
			return total
		var best: float = INF
		for shift in View.BREACH_SHIFTS: best = minf(best,cover.call(shift))
		check(is_equal_approx(cover.call(chosen),best),"Bulle à la place la moins couvrante")
		for shift in View.BREACH_SHIFTS:
			if shift == chosen: break
			check(cover.call(shift) > best or is_equal_approx(cover.call(shift),best) == false,"Premier décalage parmi les meilleurs")
	# La place est choisie une fois, à l'apparition du signal.
	var view := View.new()
	view.breach_feedback = {"count":1,"damage":1};check(is_nan(view._breach_shift),"Nouveau signal : place à choisir")
	view._breach_shift = 32.0;view._process(0.1);check(view._breach_shift == 32.0,"La bulle ne bouge plus")
	view.breach_feedback = {"count":2,"damage":4};check(is_nan(view._breach_shift),"Signal suivant : nouvelle place")
	view.free()

func verify_bars() -> void:
	for type in range(19):
		for champion in [false,true]:
			for shield in [0.0,6.0]:
				for ratio in [1.0,0.999,0.5,0.0]:
					for inspected in [-1,7]:
						var enemy: Dictionary = {"id":7,"type":type,"champion":champion,"shield":shield}
						var expected: Color = View.BAR_INSPECTED if inspected == 7 else View.BAR_UNHARMED if type <= 5 and not champion and shield == 0.0 and ratio >= 1.0 else View.BAR_ORDINARY
						check(View.enemy_bar_color(enemy,ratio,inspected) == expected,"Barre : profil %d, champion %s, bouclier %s, part %s, inspecté %s" % [type,champion,shield,ratio,inspected == 7])
	check(View.BAR_UNHARMED.get_luminance() < View.BAR_ORDINARY.get_luminance(),"Barre indemne moins lumineuse")

func verify_screen(faction: int) -> void:
	for number in [1,122,124]:
		var s = Main.new();s.model = Model.new(true,Model.Maps.for_id(str(Catalogue.definition(number).map_id)));s.mission_definition = {}
		root.add_child(s);s.set_process(false);s._choose_faction(faction);s.model.gold = 5000
		s.model.buy(0,faction*3);s._select_slot(0);s.map_view.show_slot_numbers();s.map_view.queue_redraw();await process_frame
		var before: String = JSON.stringify([Report.build(s.model),str(s.model.rng.state)])
		for hp in [20,15,9,4,0]: s.model.fortress_hp = hp;s.map_view.queue_redraw();await process_frame
		s.model.fortress_hp = 20
		check(before == JSON.stringify([Report.build(s.model),str(s.model.rng.state)]),"Mission %d : les repères ne changent rien à la partie" % number)
		if s.model.routes.size() >= 2:
			var labels: Array[Dictionary] = s.map_view.entry_label_layouts()
			for index in range(labels.size()):
				check(labels[index].count == int(s.forecast_data.entries[index].count),"Mission %d : effectif annoncé" % number)
				s._update_wave_forecast(s.map_view.to_global(labels[index].area.get_center()));check(s.map_view.highlighted_entries == [index],"Mission %d : survol du cartouche" % number)
			s.map_view.queue_redraw();await process_frame
		s.model.sell(0);s._start();s.wave_notice_remaining = 0.0
		for step in range(1200):
			s._process(0.05)
			if not s.map_view.breach_feedback.is_empty(): break
		check(not s.map_view.breach_feedback.is_empty() and s.model.fortress_hp < s.model.max_hp and s.map_view.fortress_gauge_visible(),"Mission %d : première perte de PV, bulle et jauge" % number)
		s.map_view.queue_redraw();await process_frame
		check(not is_nan(s.map_view._breach_shift) and not s.map_view._enemy_bars.is_empty(),"Mission %d : place de la bulle choisie d'après les barres dessinées" % number)
		var shift: float = s.map_view._breach_shift
		s._process(0.3);s.map_view.queue_redraw();await process_frame
		if not s.map_view.breach_feedback.is_empty() and s.model.fortress_hp == s.model.fortress_hp: check(s.map_view._breach_shift == shift or is_nan(shift),"Mission %d : la bulle garde sa place" % number)
		# une place déjà choisie n'est jamais recalculée, même si les barres passent dessous
		s.map_view.breach_feedback = {"count":1,"damage":1};s.map_view._breach_shift = 48.0;s.map_view.queue_redraw();await process_frame
		check(s.map_view._breach_shift == 48.0,"Mission %d : la place choisie ne bouge plus" % number)
		if s.model.routes.size() >= 2: check(s.map_view.entry_label_layouts().all(func(label: Dictionary) -> bool: return label.count == -1),"Mission %d : le numéro seul en combat" % number)
		s.free()

func verify_source() -> void:
	var source: String = FileAccess.get_file_as_string("res://scripts/valley_view.gd").replace("\r\n","\n")
	var start: int = source.find("func _draw() -> void:")
	var body: String = source.substr(start,source.find("\nfunc ",start+10)-start)
	var volumes: int = body.find("for item in _stage: item.draw.call()")
	check(body.find("_draw_entrance_arrow(") > 0 and body.find("_draw_entrance_arrow(") < volumes and body.find("_draw_entrance_arrow(") < body.find("draw_circle(entrance,5"),"Flèches sous les volumes, sous le point de départ")
	check(body.find("_draw_board_captions()") > volumes and body.find("_draw_entry_labels(inspected_entry)") > volumes and body.find("_draw_slot_numbers()") > volumes,"Jauge, cartouches et touches au-dessus des unités")
	check(body.find("_enemy_bars.clear()") > 0 and body.find("_enemy_bars.clear()") < volumes and body.find("_draw_breach_feedback()") > volumes,"Barres relevées à chaque image, avant la bulle")
	var slot: String = source.substr(source.find("func _draw_open_synergy_slot("),600)
	check(slot.find("draw_polyline(rim,SYNERGY_INK,4.0,true)") > 0 and slot.find("draw_polyline(rim,SYNERGY_INK") < slot.find("draw_polyline(rim,OPEN_SLOT_COLOR,2.0,true)") and slot.find("draw_polyline(rim,OPEN_SLOT_COLOR") < slot.find("draw_circle("),"Liseré du losange sous le maillon")
	check(body.find("_draw_open_synergy_slot(center,diamond)") < volumes,"Liseré sous les volumes")
	check(not source.contains("\"ENTRÉE") and not source.contains("\"FORTERESSE"),"Plus de mot pour l'entrée ni la forteresse sur le plateau")
