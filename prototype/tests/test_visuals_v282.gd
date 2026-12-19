extends SceneTree
## Lots de Codex validés le 29 novembre et dans la nuit du 30 novembre au 1er décembre 2026 (v0.282) : affichage seulement.
const Main = preload("res://scripts/main.gd")
const Model = preload("res://scripts/valley_model.gd")
const View = preload("res://scripts/valley_view.gd")
const Library = preload("res://scripts/animation_library.gd")
const Catalogue = preload("res://scripts/campaign_catalogue.gd")
## Planches filtrées à la réduction (mipmaps), par dossier.
const FILTERED: Dictionary = {
	"defender.alliance.ballista":["attack","idle"],"defender.alliance.bombard":["attack","idle"],"defender.alliance.crossbow":["attack"],
	"defender.alliance.frostmage":["attack","attack_down","attack_up","idle"],"defender.alliance.lightning":["attack","attack_down12","attack_up12","idle"],
	"defender.alliance.mercenary":["attack","idle"],"defender.alliance.priest":["attack","attack_down","attack_up","idle"],
	"defender.alliance.pyromancer":["attack","attack_down12","attack_up12","idle"],"defender.alliance.trapper":["attack","idle"],"defender.alliance.veteran":["attack","idle"],
	"defender.horde.catapult":["attack","attack_down","attack_up","idle","idle_down","idle_up"],"defender.horde.cinderburner":["attack","attack_down12","attack_up12","idle"],
	"defender.horde.doublethrower":["attack","attack_close","attack_close_down","attack_close_up","attack_down","attack_up","idle"],"defender.horde.elder":["attack","idle"],
	"defender.horde.javelin":["attack","attack_down12","attack_up12","idle"],"defender.horde.minelayer":["attack","idle"],"defender.horde.pillager":["attack","idle"],
	"defender.horde.sapper":["attack"],"defender.horde.swampshaman":["attack","idle"],"defender.horde.warballista":["attack","idle"],
	"defender.horde.wartotem":["attack","idle"],"defender.horde.warveteran":["attack","idle"]
}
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
	verify_updraft()
	verify_crab()
	verify_shields()
	for faction in range(2): verify_inspection(faction)
	verify_tabs()
	print("TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)

func verify_filtering() -> void:
	var count: int = 0
	for id in FILTERED:
		for file in FILTERED[id]:
			var settings := ConfigFile.new()
			check(settings.load("res://assets/animations/%s/%s.png.import" % [id,file]) == OK and bool(settings.get_value("params","mipmaps/generate",false)),"%s/%s : filtrage demandé à l'import" % [id,file])
			var image: Image = load("res://assets/animations/%s/%s.png" % [id,file]).get_image()
			check(image != null and image.has_mipmaps(),"%s/%s : image importée avec ses réductions" % [id,file])
			count += 1
	check(count == 63,"Soixante-trois planches filtrées : %d" % count)
	for file in ["attack","idle"]:
		var settings := ConfigFile.new()
		settings.load("res://assets/animations/defender.alliance.heavycrossbow/%s.png.import" % file)
		check(bool(settings.get_value("params","mipmaps/generate",false)),"L'Arbalète lourde est filtrée depuis la v0.331 (%s)" % file)

func model_for(number: int, faction: int = 0):
	var definition: Dictionary = Catalogue.definition(number)
	var m := Model.new(true,Model.Maps.for_id(str(definition.map_id)))
	m.configure_wave_set(definition.get("wave_set_id",""));m.configure_combat_affix(definition.get("combat_affix",{}));m.select_faction(faction)
	m.max_hp = 100000;m.fortress_hp = 100000
	return m

func verify_updraft() -> void:
	check(Library.has_animation("effect.updraft","warning") and Library.has_animation("effect.updraft","spawn") and Library.has_animation("effect.updraft","hurt") and Library.has_animation("effect.updraft","death"),"Quatre planches des Courants ascendants")
	for number in [141,148,151,160]:
		var m = model_for(number)
		var view := View.new();view.model = m
		check(view.updraft_ready(),"Planches lisibles")
		var spots: Array[Vector2] = view.updraft_spots()
		check(spots.size() >= 3,"Mission %d : remous d'annonce sur les routes" % number)
		for a in range(spots.size()):
			for b in range(a): check(spots[a].distance_to(spots[b]) >= View.UPDRAFT_SPOT_GAP,"Mission %d : remous d'annonce séparés" % number)
		m.start()
		var jumps: int = 0
		for step in range(400):
			m.advance(0.05)
			if not m.active: break
			for event in m.affix_events:
				if str(event.kind) != "updraft" or not is_equal_approx(float(event.time),m.elapsed) and m.elapsed-float(event.time) > 0.05: continue
				check(event.has("enemy_id") and event.has("from_distance") and float(event.hop) > 0.0 and float(event.hop) <= 1.0,"Mission %d : le bond porte de quoi le dessiner" % number)
				for enemy in m.enemies:
					if int(enemy.id) != int(event.enemy_id) or m.enemy_underground(enemy): continue
					jumps += 1
					var age: float = m.elapsed-float(event.time)
					check(view.updraft_event(enemy) == event,"Mission %d : bond en cours retrouvé" % number)
					check(view.display_distance(enemy) >= float(event.from_distance)-0.001 and view.display_distance(enemy) <= float(enemy.distance)+0.001,"Mission %d : dessiné entre le départ et la position du modèle" % number)
					var t: float = age/View.UPDRAFT_HOP
					check(absf(view.updraft_lift(enemy)-clampf(float(event.hop)*20.0,3.0,20.0)*4.0*t*(1.0-t)*(0.47 if int(enemy.type) == 11 else 1.0)) < 0.001,"Mission %d : hauteur du bond" % number)
		check(jumps > 0,"Mission %d : %d bonds observés" % [number,jumps])
		for enemy in m.enemies:
			if m.affix_events.all(func(event): return m.elapsed-float(event.time) >= View.UPDRAFT_HOP): check(view.updraft_lift(enemy) == 0.0 and view.display_distance(enemy) >= 0.0,"Mission %d : retour au sol" % number)
		view.free()
	# Regroupement des remous : deux bonds voisins n'en font qu'un, deux bonds éloignés en font deux ; un bond sous terre ou fini ne lève rien.
	var m = model_for(141);var view := View.new();view.model = m
	m.elapsed = 10.0
	m.affix_events.assign([{"kind":"updraft","time":9.9,"from":Vector2(2,2),"to":Vector2(3,2),"enemy_id":1,"from_distance":4.0,"hop":1.0},{"kind":"updraft","time":9.9,"from":Vector2(2.3,2),"to":Vector2(3.3,2),"enemy_id":2,"from_distance":4.3,"hop":1.0},{"kind":"updraft","time":9.9,"from":Vector2(6,6),"to":Vector2(7,6),"enemy_id":3,"from_distance":9.0,"hop":1.0}])
	check(view.updraft_groups().launches.size() == 2 and view.updraft_groups().launches[0].count == 2 and view.updraft_groups().landings.is_empty(),"Départs voisins partagés")
	m.elapsed = 10.25
	check(view.updraft_groups().launches.is_empty() and view.updraft_groups().landings.size() == 2,"Retours au sol voisins partagés")
	m.elapsed = 10.0
	check(is_equal_approx(view.display_distance({"id":1,"type":1,"distance":5.0}),lerpf(4.0,5.0,smoothstep(0.0,0.34,0.1))),"Raccord progressif du bond")
	check(view.updraft_event({"id":99,"type":1,"distance":5.0}).is_empty(),"Autre ennemi : aucun bond")
	m.elapsed = 9.9+View.UPDRAFT_HOP+0.001
	check(view.updraft_event({"id":1,"type":1,"distance":5.0}).is_empty(),"Bond terminé")
	view.free()

func verify_crab() -> void:
	var sheet: Dictionary = View.elimination_sheet(18)
	check(sheet.get("id","") == "effect.crab_elimination" and is_equal_approx(sheet.scale,0.88) and is_equal_approx(sheet.fade,0.16) and is_equal_approx(sheet.collapse,0.30) and is_equal_approx(sheet.distance,26.0) and is_equal_approx(sheet.time,0.065),"Élimination du Crabe : réglages de la fiche")
	var death: Dictionary = Library.spec_for("effect.crab_elimination").animations.death
	check(int(death.frames) == 24 and is_equal_approx(float(death.duration),0.29) and Library.texture_for("effect.crab_elimination",death) != null,"Planche du Crabe : 24 poses sur 0,29 s")

func verify_shields() -> void:
	var m = model_for(91);var view := View.new();view.model = m
	for distance in [0.0,10.0,21.0,25.0,30.0,34.0,60.0]:
		view.alarm_crowd = {7:distance}
		check(is_equal_approx(view.alarm_compact(7),1.0-smoothstep(21.0,34.0,distance)),"Voisin à %s px : repère compact à %s" % [distance,view.alarm_compact(7)])
	view.alarm_crowd = {7:21.0};check(view.alarm_compact(7) == 1.0,"21 px : entièrement compact")
	view.alarm_crowd = {7:34.0};check(view.alarm_compact(7) == 0.0 and view.alarm_compact(8) == 0.0,"34 px ou ennemi inconnu : enveloppe ordinaire")
	var percent: float = float(m.affix_of("alarm").get("shield_percent",10))
	var enemy: Dictionary = Model.make_enemy(1,1,0)
	enemy.shield = float(enemy.max_hp)*percent/100.0;check(is_equal_approx(view._shield_ratio(enemy),1.0),"Bouclier neuf : réserve pleine")
	enemy.shield *= 0.5;check(is_equal_approx(view._shield_ratio(enemy),0.5),"Bouclier à moitié")
	enemy.shield = 0.0;check(view._shield_ratio(enemy) == 0.0,"Bouclier rompu")
	view.free()

func verify_inspection(faction: int) -> void:
	# Carte à plusieurs entrées : l'entrée de l'ennemi inspecté, en combat seulement.
	var m = Model.new(true,Model.Maps.for_id(str(Catalogue.definition(134).map_id)))
	var scene = Main.new();scene.model = m;scene.mission_definition = {}
	root.add_child(scene);scene.set_process(false);scene._choose_faction(faction);m = scene.model
	m.max_hp = 100000;m.fortress_hp = 100000
	check(m.routes.size() == 3 and scene.map_view.inspected_entry_index() == -1,"Préparation : aucune entrée mise en avant")
	m.start();m.advance(6.0)
	var seen: Dictionary = {}
	for enemy in m.enemies:
		scene.map_view.inspected_enemy_id = int(enemy.id)
		var index: int = scene.map_view.inspected_entry_index()
		check(index >= 0 and m.routes[index].id == enemy.route_id,"Entrée de l'ennemi %d" % int(enemy.id))
		seen[index] = true
	check(seen.size() >= 2,"Plusieurs entrées observées")
	scene.map_view.inspected_enemy_id = 987654;check(scene.map_view.inspected_entry_index() == -1,"Ennemi disparu")
	scene.map_view.inspected_enemy_id = -1;check(scene.map_view.inspected_entry_index() == -1,"Aucun ennemi inspecté")
	# Portrait dans la fiche.
	for type in [0,1,3,4,7]:
		var enemy: Dictionary = Model.make_enemy(900+type,type,0);enemy.distance = 4.0;enemy.route_id = str(m.routes[1].id)
		m.enemies.assign([enemy])
		scene.inspection_pointer = View.enemy_bounds(enemy,m.faction,m.enemy_route_points(enemy),m.enemy_route_length(enemy)).get_center()
		scene._update_enemy_inspector()
		check(scene.enemy_inspector.visible and scene.enemy_portrait.texture == scene._forecast_portrait(type) and scene.enemy_portrait.texture != null,"Portrait du profil %d" % type)
		check(scene.enemy_inspector.get_global_rect().encloses(scene.enemy_portrait.get_global_rect()) and not scene.enemy_portrait.get_global_rect().intersects(scene.enemy_threat.get_global_rect()) and not scene.enemy_portrait.get_global_rect().intersects(scene.enemy_reward.get_global_rect()) and not scene.enemy_portrait.get_global_rect().intersects(scene.enemy_entry.get_global_rect()) and not scene.enemy_portrait.get_global_rect().intersects(scene.enemy_health.get_global_rect()),"Profil %d : portrait sans recouvrement" % type)
		for label in [scene.enemy_threat,scene.enemy_reward]:
			for line in label.text.split("\n"): check(label.get_theme_font("font").get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,label.get_theme_font_size("font_size")).x <= label.size.x,"« %s » tient à côté du portrait" % line)
	check(scene.enemy_portrait.mouse_filter == Control.MOUSE_FILTER_IGNORE and scene.enemy_portrait.get_parent().mouse_filter == Control.MOUSE_FILTER_IGNORE,"Le portrait ne capte pas la souris")
	m.enemies.clear();scene._update_enemy_inspector();check(not scene.enemy_inspector.visible,"Fiche fermée sans ennemi")
	scene.free()
	# Carte à une seule entrée : rien.
	var single = model_for(1,faction);var view := View.new();view.model = single
	single.start();single.advance(3.0);view.inspected_enemy_id = int(single.enemies[0].id)
	check(view.inspected_entry_index() == -1,"Une seule entrée : aucun repère")
	view.free()

func verify_tabs() -> void:
	var scene = Main.new();root.add_child(scene);scene.set_process(false);scene._open_campaign(0)
	for icon in scene.campaign_menu.difficulty_icons: check(icon.position == Vector2(6,9),"Emblème de difficulté écarté du libellé")
	scene.free()
