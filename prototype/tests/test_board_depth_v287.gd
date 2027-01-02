extends SceneTree
## Profondeur du plateau (v0.287, règle du porteur du 1er décembre 2026, `AGENTS.md`) : tout ce qui occupe l'espace du monde est dessiné du plus lointain au plus proche, d'après son
## appui au sol. Affichage seulement : le modèle n'est jamais modifié.
const Main = preload("res://scripts/main.gd")
const Model = preload("res://scripts/valley_model.gd")
const View = preload("res://scripts/valley_view.gd")
const Catalogue = preload("res://scripts/campaign_catalogue.gd")
const DecorArt = preload("res://scripts/decor_art.gd")
const TombArt = preload("res://scripts/tomb_art.gd")
## Éléments triés. Les nappes (vapeurs toxiques, volutes du Drain d'âmes), les voiles, les anneaux et les marques au sol n'en font pas partie.
const KINDS: Array[String] = ["tree","detail","prop","fortress","defender","enemy","ghost","eruption_warning","eruption","eruption_badge","rockfall","death","death_effect","golem_burst","volatile","wind","soul","alarm","charge","burst","protection","projectile","impact","bolt","trail","sold"]
var checks: int = 0
var failures: int = 0
var mission: int = 1
var seen: Dictionary = {}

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
	verify_order()
	verify_source()
	verify_hop()
	verify_golem()
	verify_hits()
	for number in [5,16,71,75,104,113,134,145,164,181]: verify_game(number,number%2)
	# Un ennemi sans tombe garde l'ancienne mort (secours) : sa profondeur reste contrôlée, sur une mission jouée sans la butte commune.
	var mound: Texture2D = TombArt.texture(TombArt.MOUND)
	check(mound != null and not seen.has("death_effect"),"Avec les tombes, plus aucune ancienne particule de mort")
	TombArt._textures[TombArt.MOUND] = null
	verify_game(16,0)
	TombArt._textures[TombArt.MOUND] = mound
	for kind in ["tree","detail","prop","fortress","defender","enemy","death","death_effect","projectile","impact","bolt","trail","eruption_warning","eruption","eruption_badge","rockfall","wind","alarm"]: check(seen.has(kind),"Élément rencontré dans les contrôles : %s" % kind)
	verify_screen()
	print("TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)
	return true

func model_for(number: int, faction: int, heroic: bool = false) -> RefCounted:
	var d: Dictionary = Catalogue.definition(number)
	var m := Model.new(true,Model.Maps.for_id(str(d.map_id)))
	m.configure_wave_set(d.get("wave_set_id",""));m.configure_combat_affix(d.get("combat_affix",{}))
	if heroic: m.configure_difficulty(1);m.configure_recalled_affix(Catalogue.recalled_affix(number,1))
	m.select_faction(faction);m.rng.seed = 900+number
	return m

## File de profondeur complète, comme `_draw` la construit, sans rien dessiner.
func stage(view: Node2D, ghost: Dictionary = {}) -> Array[Dictionary]:
	view._stage.clear();view._flat_marks.clear()
	var m: RefCounted = view.model
	if "updraft" in m.biome_affix_ids():
		var status: Dictionary = m.biome_affix_status("updraft")
		if not status.is_empty(): view._draw_updraft_warning(status,m.affix_of("updraft"))
	view._stage_actors(ghost)
	view._stage_effects({})
	view._stage_board(m.map_definition)
	view._stage.sort_custom(View.stage_before)
	for item in view._stage: seen[str(item.kind)] = true
	return view._stage

func of(items: Array[Dictionary], kind: String) -> Array:
	return items.filter(func(item): return item.kind == kind)

func verify_order() -> void:
	var far := {"depth":100.0,"rank":View.STAGE_ABOVE,"order":9}
	var near := {"depth":100.5,"rank":View.STAGE_BEHIND,"order":0}
	check(View.stage_before(far,near) and not View.stage_before(near,far),"L'appui le plus haut à l'écran est dessiné d'abord, quel que soit le rang")
	var behind := {"depth":100.0,"rank":View.STAGE_BEHIND,"order":7}
	var unit := {"depth":100.0,"rank":View.STAGE_UNIT,"order":3}
	var other := {"depth":100.0,"rank":View.STAGE_UNIT,"order":4}
	check(View.stage_before(behind,unit) and View.stage_before(unit,far) and View.stage_before(unit,other) and not View.stage_before(other,unit),"À égalité : volume ou sol, unité, effet attaché, puis ordre d'arrivée")

## Chaque carte, dans les deux factions : volumes à leur appui, et un ennemi devant ou derrière chacun selon son appui.
func verify_map(number: int) -> void:
	for faction in range(2):
		var m: RefCounted = model_for(number,faction)
		var view := View.new();view.model = m
		var d: Dictionary = m.map_definition
		m.gold = 9000
		var army: int = mini(6,m.slots.size())
		for slot in range(army): m.buy(slot,faction*3+slot%3)
		var routes: Array = m.routes if not m.routes.is_empty() else [{}]
		var id: int = 1
		for route in routes:
			for at in [0.0,0.5,0.9,1.0]:
				var enemy: Dictionary = Model.make_enemy(id,1,0.0,faction,100);enemy.id = id;id += 1
				if not route.is_empty(): enemy.route_id = route.id
				enemy.distance = m.enemy_route_length(enemy)*float(at);m.enemies.append(enemy)
		var items: Array[Dictionary] = stage(view)
		var label: String = "Mission %d, camp %d" % [number,faction]
		var props: Array = DecorArt.props(str(d.id),str(d.decoration),faction)
		check(of(items,"tree").size() == d.trees.size() and of(items,"detail").size() == view.terrain_details.size() and of(items,"prop").size() == props.size(),label+" : chaque décor une fois")
		check(items.size() == d.trees.size()+view.terrain_details.size()+props.size()+1+army+m.enemies.size(),label+" : rien d'autre hors combat")
		var castle: Array = of(items,"fortress")
		check(castle.size() == 1 and castle[0].depth == View.fortress_center(View.project(m.path_points[-1]),View.fortress_shift(d)).y and castle[0].rank == View.STAGE_BEHIND,label+" : forteresse à l'appui du bâtiment")
		for pair in [["tree",d.trees.map(func(p): return View.project(p).y)],["detail",view.terrain_details.map(func(i): return View.project(i.point).y)],["prop",props.map(func(p): return View.project(p.point).y)]]:
			var wanted: Array = pair[1];wanted.sort()
			var found: Array = of(items,pair[0]).map(func(i): return i.depth);found.sort()
			check(wanted == found,label+" : %s à leur appui" % pair[0])
		var place: int = items.find(castle[0])
		for enemy in m.enemies:
			var foot: float = View.project(m.enemy_position(enemy)).y
			var spots: Array = items.filter(func(i): return i.kind == "enemy" and is_equal_approx(i.depth,foot))
			check(not spots.is_empty() and spots.all(func(i): return (items.find(i) > place) == (foot >= castle[0].depth)),label+" : ennemi devant ou derrière la forteresse selon son appui")
		for index in range(1,items.size()): if not View.stage_before(items[index-1],items[index]): check(false,label+" : file en désordre")
		check(view._flat_marks.size() == army+m.enemies.size(),label+" : une marque à plat par unité")
		var anchor: Vector2 = View.project(m.path_points[-1])
		for slot in m.slots:
			var point: Vector2 = View.project(slot)
			var spot: Vector2 = View.level_badge_spot(point,anchor)
			if point.y < View.fortress_center(anchor).y: check(not View.behind_fortress(point+spot-View.fortress_center(anchor)),label+" : pastille de niveau jamais cachée par la forteresse")
			check(spot != View.BADGE_FAR_SPOT or number == 122,label+" : seule la mission 122 écarte sa pastille (v0.293)")
			if spot != View.BADGE_SPOTS[0] and spot != View.BADGE_FAR_SPOT: check(View.behind_fortress(point+View.BADGE_SPOTS[0]-View.fortress_center(anchor)),label+" : pastille déplacée seulement si elle serait cachée")
		view.free()

## Plus aucune passe fixe dans `_draw` : une seule boucle dessine les volumes, après les calques à plat et avant l'interface.
func verify_source() -> void:
	var source: String = FileAccess.get_file_as_string("res://scripts/valley_view.gd")
	var start: int = source.find("func _draw() -> void:")
	var body: String = source.substr(start,source.find("\nfunc ",start+10)-start)
	var marks: int = body.find("for mark in _flat_marks: mark.draw.call()")
	var loop: int = body.find("for item in _stage: item.draw.call()")
	check(marks > 0 and loop > marks and body.count("for item in _stage") == 1,"Marques à plat, puis une seule boucle de volumes")
	for veil in ["_draw_sandstorm()","_draw_seamist()","_draw_biome_affix()","_draw_headwinds_sheet()","_draw_fortress_yard("]: check(body.find(veil) > 0 and body.find(veil) < marks,"%s à plat, sous les volumes" % veil)
	for screen in ["_draw_compact_shield(","_draw_inspection_marks(","_draw_thefts()","_draw_affix_banner()"]: check(body.find(screen) > loop,"%s au-dessus du plateau" % screen)
	for fixed in ["_draw_fortress(","_draw_tree(","_draw_terrain_detail(","_draw_decor_prop","_draw_eliminations","_stage_impact","_draw_eruption","_draw_rockfall","_draw_golem","_draw_volatile","_draw_sold","_draw_defender(","_draw_pillager("]: check(not body.contains(fixed),"Aucune passe fixe : %s" % fixed)
	# Libellés (v0.288) : au-dessus des volumes, sous les repères de combat ; la cour n'écrit plus rien.
	var captions: int = body.find("_draw_board_captions()")
	check(captions > loop and captions < body.find("_draw_compact_shield(") and captions < body.find("_draw_affix_banner()"),"Jauge de la forteresse au-dessus des unités, sous les repères de combat")
	check(not source.contains("\"ENTRÉE") and not source.contains("\"FORTERESSE"),"Plus aucun mot pour l'entrée ni la forteresse sur le plateau (v0.293)")
	var yard: int = source.find("func _draw_fortress_yard")
	check(not source.substr(yard,source.find("\nfunc ",yard+10)-yard).contains("draw_string"),"La cour de la forteresse reste un calque à plat")
	check(not source.contains("draw_circle(Vector2(0,3),10,Color(0,0,0,0.25*_ghost_alpha)"),"L'ombre n'est plus dessinée avec la silhouette")

## Bond des Courants ascendants : la silhouette monte, la profondeur reste celle de l'appui sur la route.
func verify_hop() -> void:
	var m: RefCounted = model_for(145,0);m.gold = 9000;m.max_hp = 9000;m.fortress_hp = 9000
	var view := View.new();view.model = m
	m.start()
	var lifted: int = 0
	for step in range(2600):
		m.advance(0.02)
		if not m.active: break
		for enemy in m.enemies:
			if view.updraft_lift(enemy) <= 4.0: continue
			lifted += 1
			var foot: float = View.project(m.position_at(view.display_distance(enemy),m.enemy_route_points(enemy),m.enemy_route_length(enemy))).y
			var items: Array[Dictionary] = stage(view)
			check(items.any(func(i): return i.kind == "enemy" and is_equal_approx(i.depth,foot)) and is_equal_approx(view._feet[int(enemy.id)].y,foot),"Bond : profondeur à l'appui")
			if lifted > 40: break
		if lifted > 40: break
	check(lifted > 10,"Bonds observés (%d)" % lifted)
	view.free()

## Naissance des Braises : la levée ne change pas leur profondeur ; l'éclatement du Golem reste sous elles.
func verify_golem() -> void:
	var m := Model.new(true,Model.Maps.for_id("valley_ford"))
	m.configure_wave_set("ash_golems");m.select_faction(0);m.spawn_schedule = [{"type":14,"time":0.0}] as Array[Dictionary]
	m.start();m.advance(5.0)
	var view := View.new();view.model = m
	m._apply_damage({m.enemies[0].id:99999.0});m.elimination_events[-1].source_type = -1
	var raised: int = 0
	for step in range(18):
		m.advance(0.02)
		var items: Array[Dictionary] = stage(view)
		for enemy in m.enemies.filter(func(e): return int(e.type) == 15):
			var offset: Vector2 = view.ember_offset(enemy,view.ember_birth(enemy))
			var foot: float = View.project(m.position_at(view.display_distance(enemy),m.enemy_route_points(enemy),m.enemy_route_length(enemy))).y
			if offset.y < -0.5: raised += 1
			check(items.any(func(i): return i.kind == "enemy" and is_equal_approx(i.depth,foot)),"Braise : profondeur sans la levée (%.1f px)" % offset.y)
		check(of(items,"golem_burst").all(func(i): return i.rank == View.STAGE_BEHIND),"Éclatement du Golem posé au sol")
	check(raised > 0,"Levées observées (%d)" % raised)
	view.free()

## Tir : le projectile va du tireur à la cible ; l'impact suit la cible qui a avancé ; près de son départ, le projectile reste devant son tireur.
func verify_hits() -> void:
	var m: RefCounted = model_for(1,0);var view := View.new();view.model = m
	view._feet.clear()
	var shot := {"time":0.0,"slot":0,"type":0,"target_id":7,"from":Vector2(3,2),"to":Vector2(7,5),"secondary":[],"radius":0.0}
	var from: float = View.project(shot.from).y;var to: float = View.project(shot.to).y
	check(view.shot_depth(shot) == to and view.link_depth(shot) == maxf(from,to),"Sans cible affichée : profondeur du point visé")
	view._feet[7] = View.project(Vector2(7.4,5.4));check(view.shot_depth(shot) == view._feet[7].y and view._feet[7].y > to,"L'impact suit la cible qui a avancé vers l'observateur")
	view._feet[7] = View.project(Vector2(6.6,4.6));check(view.shot_depth(shot) == to,"Il ne recule pas derrière le point touché")
	view._feet.clear()
	check(view.flight_depth(shot,0.0) == from or view.flight_depth(shot,0.0) == maxf(from,to),"Départ : à l'appui du tireur")
	check(is_equal_approx(view.flight_depth(shot,View.PROJECTILE_FLIGHT),to),"Arrivée : à l'appui de la cible")
	var last: float = -INF
	for step in range(9):
		var depth: float = view.flight_depth(shot,View.PROJECTILE_FLIGHT*step/8.0)
		check(depth >= last and depth >= from-0.001 and depth <= to+0.001,"Vol vers l'observateur : profondeur croissante");last = depth
	# Vers le fond : devant le tireur tant que le projectile est près de lui, puis de plus en plus loin.
	var back := {"time":0.0,"slot":0,"type":0,"target_id":7,"from":Vector2(9,6),"to":Vector2(5,3),"secondary":[],"radius":0.0}
	check(view.flight_depth(back,0.0) == View.project(back.from).y,"Vers le fond : le départ reste devant le tireur")
	check(view.flight_depth(back,View.PROJECTILE_FLIGHT) == View.project(back.to).y,"Vers le fond : l'arrivée est à la cible")
	for type in View.CONTACT_TYPES:
		var contact: Dictionary = back.duplicate();contact.type = type
		check(view.flight_depth(contact,0.05) == View.project(back.from).y,"Type %d : coup qui relie tireur et cible" % type)
	# Cercle d'effet de zone : marque à plat, jamais dans la file.
	view._stage.clear();view._flat_marks.clear()
	var mage: Dictionary = shot.duplicate();mage.type = 2;mage.radius = 1.4
	view._stage_impact_body(mage,0.05,true)
	check(view._flat_marks.size() == 1 and view._stage.any(func(i): return i.kind == "impact" and i.depth == to),"Cercle de zone à plat, éclat à la cible")
	# Cible secondaire : l'éclat suit l'ennemi que ce tir a blessé.
	view._feet = {9:View.project(Vector2(8.3,5.3))};m.damage_events.append({"time":0.0,"enemy_id":9,"hp_before":5.0,"hp_after":2.0,"source_type":2,"component":"secondary"})
	check(view.hit_depth(View.project(Vector2(8,5)),0.0) == view._feet[9].y,"Éclat secondaire sur la cible qui a avancé")
	check(view.hit_depth(View.project(Vector2(8,5)),0.4) == View.project(Vector2(8,5)).y,"Seules les victimes de ce tir comptent")
	view.free()

## Vraies vagues Héroïques : file ordonnée à chaque instant, chaque unité une fois, chutes à leur point de chute, rien d'inconnu, et le modèle intact.
func verify_game(number: int, faction: int) -> void:
	var m: RefCounted = model_for(number,faction,true);m.gold = 9000;m.max_hp = 9000;m.fortress_hp = 9000
	for slot in range(mini(6,m.slots.size())): m.buy(slot,faction*3+slot%3);m.upgrade(slot)
	var army: int = m.defenders.filter(func(unit: Dictionary) -> bool: return not unit.is_empty()).size()
	var view := View.new();view.model = m
	for wave in range(4):
		if not m.start(): break
		for step in range(60):
			m.advance(0.73)
			if not m.active: break
			var before: String = "%s|%s|%s" % [m.event_log.size(),m.elapsed,m.rng.state]
			var items: Array[Dictionary] = stage(view)
			var label: String = "Mission %d, vague %d, %.1f s" % [number,wave+1,m.elapsed]
			var ordered: bool = true
			for index in range(1,items.size()): ordered = ordered and View.stage_before(items[index-1],items[index])
			check(ordered,label+" : file ordonnée")
			check(items.all(func(i): return i.kind in KINDS and is_finite(i.depth) and i.draw.is_valid()),label+" : éléments connus, à une profondeur finie")
			var waiting: int = m.enemies.filter(func(e): return not view.ember_birth(e).is_empty() and float(view.ember_birth(e).age) < 0.0).size()
			check(of(items,"defender").size() == army and army >= mini(5,m.slots.size()) and of(items,"enemy").size() == m.enemies.size()-waiting,label+" : chaque unité une fois")
			check(of(items,"death").all(func(i): return view._feet.values().any(func(foot): return is_equal_approx(foot.y,i.depth))),label+" : chutes à leur appui")
			check(of(items,"impact").all(func(i): return i.rank == View.STAGE_ABOVE) and of(items,"eruption_warning").all(func(i): return i.rank == View.STAGE_BEHIND),label+" : rangs")
			check(before == "%s|%s|%s" % [m.event_log.size(),m.elapsed,m.rng.state],label+" : le combat n'est pas touché")
		m.advance(10000.0)
		if m.phase == "bonus": m.choose_bonus(m.bonus_offer[0])
		if m.phase != "finished" or not m.prepare_next_wave(): break
	view.free()

## Aperçu d'achat : sa silhouette est triée à son emplacement, son anneau est à plat.
func verify_screen() -> void:
	for faction in range(2):
		var m: RefCounted = model_for(1,faction);var view := View.new();view.model = m;m.gold = 500
		var empty: int = stage(view).size();var marks: int = view._flat_marks.size()
		view.selected = 2;view.purchase_preview = {"type":faction*3,"range":3.0}
		var ghost: Dictionary = view.purchase_ghost()
		var items: Array[Dictionary] = stage(view,ghost)
		check(items.size() == empty+1 and of(items,"ghost").size() == 1 and of(items,"ghost")[0].depth == View.project(m.slots[2]).y and view._flat_marks.size() == marks+1,"Aperçu d'achat à l'appui de son emplacement, anneau à plat")
		view.free()
	var bare := View.new();bare._stage_board(Model.Maps.valley())
	check(bare._stage.any(func(i): return i.kind == "fortress"),"Plateau sans partie : décor et forteresse présents");bare.free()
