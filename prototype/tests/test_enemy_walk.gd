extends SceneTree
const Walk = preload("res://scripts/enemy_walk_art.gd")
const Model = preload("res://scripts/valley_model.gd")
const View = preload("res://scripts/valley_view.gd")
const Catalogue = preload("res://scripts/campaign_catalogue.gd")
const Library = preload("res://scripts/animation_library.gd")
const WOLF_ID := "enemy.neutral.wolf"
var checks := 0
var failures := 0
func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok: failures += 1;push_error(message)
func _initialize() -> void: call_deferred("run_checks")
func run_checks() -> void:
	# Distance parcourue à l'écran et sens du regard, tronçon par tronçon.
	var corner: Array[Vector2] = [Vector2(0,0),Vector2(4,0),Vector2(4,3),Vector2(1,3)]
	var step: float = View.AXIS.length()
	for item in [[0.0,0.0,Vector2(1,1)],[2.0,2.0,Vector2(1,1)],[4.0,4.0,Vector2(-1,1)],[5.5,5.5,Vector2(-1,1)],[8.0,8.0,Vector2(-1,-1)],[10.0,10.0,Vector2(-1,-1)],[-3.0,0.0,Vector2(1,1)],[99.0,10.0,Vector2(-1,-1)]]:
		var at: Dictionary = Walk.path_motion(item[0],corner,View.AXIS)
		check(is_equal_approx(at.travel,item[1]*step),"Distance à l'écran continue, bornée au départ et à l'arrivée : %s" % item[0])
		check(at.direction.is_equal_approx((item[2]*View.AXIS).normalized()),"Direction du tronçon en cours : %s" % item[0])
	# Marche peinte dans les quatre directions, adoptée par le porteur le 28 décembre 2026.
	var sheet: Dictionary = Library.spec_for(WOLF_ID)
	check(Library.is_four_view(sheet) and not WOLF_ID in View.ROUTE_TILTED_WALKERS,"Le loup marche avec ses quatre vues peintes, sans inclinaison du moteur")
	for item in [["walk_se",Vector2(2,1)],["walk_sw",Vector2(-2,1)],["walk_ne",Vector2(2,-1)],["walk_nw",Vector2(-2,-1)]]:
		check(Library.enemy_state(sheet,{"direction":item[1].normalized()}) == item[0],"Loup : vue %s dans sa direction" % item[0])
		var walk: Dictionary = sheet.animations[item[0]]
		check(walk.file == item[0]+".png","Loup : la direction %s charge sa propre planche" % item[0])
		check(int(walk.frames) == 48 and Library.texture_for(WOLF_ID,walk) != null,"Loup : 48 poses chargées, vue %s" % item[0])
	for direction in [Vector2(2,1),Vector2(-2,1),Vector2(2,-1),Vector2(-2,-1)]:
		var way: Vector2 = direction.normalized()
		var wolf := Model.make_enemy(0, 0, 0.0, 0)
		var recoil := View.enemy_body_transform(wolf, View.route_facing(way), {"offset": Vector2(-3.5, 0.0)}, 0.0, false, way)
		check(recoil.origin.is_equal_approx(way*(-3.5*View._enemy_scale(wolf))), "Le recul du loup suit le trajet dans les quatre directions")
	var body: Rect2 = Library.body_destination(sheet,sheet.animations.walk)
	var zone := Rect2() # Autour de l'appui, la zone de survol est la même dans toutes les directions : aucune vue n'est un miroir.
	var seen: Dictionary = {}
	for faction in [0,1]:
		for number in range(1,21):
			var mission: Dictionary = Catalogue.runtime(Catalogue.id_for(number))
			var model := Model.new(true,Model.Maps.for_id(mission.map_id));model.select_faction(faction)
			for distance in [1.0,5.0,model.path_length-0.01]:
				var enemy: Dictionary = Model.make_enemy(4,0,0.0,faction);enemy.distance = distance
				var before: Dictionary = enemy.duplicate(true)
				var bounds: Rect2 = View.enemy_bounds(enemy,faction,model.path_points,model.path_length)
				var facing: float = View.enemy_facing(enemy,model.path_points,model.path_length)
				var motion: Dictionary=Walk.path_motion(distance,model.path_points,View.AXIS)
				check(absf(motion.direction.x)>0.05,"Les vingt missions utilisent les vues isométriques disponibles")
				var scale: float = View._enemy_scale(enemy)
				check(facing == (-1.0 if motion.direction.x < 0.0 else 1.0),"Le loup regarde dans le sens du chemin")
				check(bounds.encloses(Rect2(View.project(model.point_on_path(distance))+body.position*scale,body.size*scale)),"Survol stable couvrant tout le corps dans les deux factions et sur vingt missions")
				var around := Rect2(bounds.position-View.project(model.point_on_path(distance)),bounds.size)
				if seen.is_empty(): zone = around
				seen[facing] = true
				check(around.position.distance_to(zone.position) < 0.01 and around.size.distance_to(zone.size) < 0.01,"Zone de survol du loup jamais retournée en miroir")
				check(enemy == before,"Rendu sans changement de PV, position ou identité")
	check(seen.has(1.0) and seen.has(-1.0),"Le loup est contrôlé vers la gauche et vers la droite")
	print("TESTS checks=%d failures=%d" % [checks,failures])
	quit(1 if failures else 0)
