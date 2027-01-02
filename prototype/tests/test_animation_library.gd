extends SceneTree
const Library = preload("res://scripts/animation_library.gd")
const Model = preload("res://scripts/valley_model.gd")
const View = preload("res://scripts/valley_view.gd")
var checks := 0
var failures := 0
func check(value: bool, message: String) -> void:
	checks += 1
	if not value:
		failures += 1
		push_error(message)
func _initialize() -> void: call_deferred("run_checks")
func run_checks() -> void:
	verify_validation()
	verify_maths()
	verify_defender_state()
	verify_assets_on_disk()
	verify_event_animations()
	verify_walk_variants_and_warning()
	verify_route_tilted_walkers()
	verify_body_hover()
	await verify_rendering()
	await verify_event_rendering()
	await verify_headwinds_marker()
	await verify_warning_rendering()
	Library.clear_cache()
	print("ANIMATION_LIBRARY_TESTS checks=%d failures=%d" % [checks,failures])
	quit(1 if failures else 0)

## Zone de survol sur le corps visible (`body`, v0.334) : les cases de 256 px du Guerrier orc captaient le survol de ses voisins à travers leurs marges transparentes.
func verify_body_hover() -> void:
	var id := "enemy.horde.warrior"
	var spec: Dictionary = Library.spec_for(id)
	var plain: Dictionary = spec.duplicate(true);plain.erase("body")
	check(Library.validation_error(spec,id) == "" and Library.validation_error(plain,id) == "","Champ body accepté et facultatif")
	check(Library.body_destination(plain,plain.animations.walk) == Library.destination(plain,plain.animations.walk),"Sans body, la case entière sert au survol")
	for wrong in [[1,2,3],"corps",[0,0,0,10],[-1,0,10,10],[200,0,100,10],[0,200,10,100],[0,0,"a",10]]:
		var broken: Dictionary = spec.duplicate(true);broken.body = wrong
		check(Library.validation_error(broken,id) != "","Rectangle body refusé : %s" % str(wrong))
	verify_body_of_unit(id,0,"orc")
	verify_body_of_unit("enemy.alliance.infantry",1,"Fantassin")
	verify_body_of_unit("enemy.horde.colossus",0,"Colosse")
	verify_body_of_unit("enemy.alliance.siegebreaker",1,"Brise-remparts")
	verify_body_of_unit("enemy.alliance.garrison",1,"Capitaine humain")
	verify_body_of_unit("enemy.alliance.guard",1,"Garde royal")
	verify_body_of_unit("enemy.horde.guard",0,"Garde noir")
	verify_body_of_unit("enemy.horde.garrison",0,"Capitaine orc")
	verify_body_of_unit("enemy.horde.scout",0,"Éclaireur gobelin")
	verify_body_of_unit("enemy.horde.warchief",0,"Chef de guerre")
	verify_body_of_unit("enemy.alliance.marshal",1,"Maréchal")
	verify_body_of_unit("enemy.alliance.scout",1,"Éclaireur elfe")
	verify_body_of_unit("enemy.neutral.boar",0,"Sanglier")
	verify_body_of_unit("enemy.neutral.wolf",0,"Loup")
	verify_body_of_unit("enemy.neutral.bear",0,"Ours")
	verify_body_of_unit("enemy.neutral.turtle",0,"Tortue")
	verify_eagle_flight()

## Une unité à quatre vues : zone de survol juste dans chaque pose, puis dans un groupe serré (faction du joueur : 0 Alliance, 1 Horde).
func verify_body_of_unit(id: String, faction: int, label: String) -> void:
	var spec: Dictionary = Library.spec_for(id)
	check(spec.has("body") and Library.validation_error(spec,id) == "","%s : zone de survol déclarée" % label)
	# Le corps de chaque pose tient dans le rectangle, et le rectangle ne déborde pas du corps.
	var body := Rect2(spec.body[0],spec.body[1],spec.body[2],spec.body[3])
	var visible := Rect2()
	for view in ["walk_se","walk_sw","walk_ne","walk_nw"]:
		var anim: Dictionary = spec.animations[view]
		var image := Image.load_from_file(ProjectSettings.globalize_path(Library.ROOT+id+"/"+anim.file))
		for index in range(int(anim.frames)):
			var used := Rect2(image.get_region(Rect2i(Library.frame_region(anim,index))).get_used_rect())
			check(body.grow(3.0).encloses(used),"%s, %s, pose %d : le survol couvre le corps" % [label,view,index+1])
			visible = used if visible.size == Vector2.ZERO else visible.merge(used)
	check(visible.grow(3.0).encloses(body),"%s : le survol ne déborde pas du corps visible" % label)
	# Tortue gardienne masquée en partie par l'unité et un sanglier : pointer sa carapace la désigne, pointer l'unité la désigne.
	var model := Model.new(true);model.select_faction(faction)
	for type in [8,1,2]:
		var enemy: Dictionary = Model.make_enemy(model.enemies.size(),type,0,0,110)
		enemy.distance = 8.0+model.enemies.size()*0.7;model.enemies.append(enemy)
	var view := View.new();view.model = model
	check(view.enemy_at(View.project(model.point_on_path(8.0))+Vector2(0,-42)) == 0,"%s : le survol de la carapace désigne la tortue, pas l'unité voisine" % label)
	check(view.enemy_at(View.project(model.point_on_path(8.7))+Vector2(-6,-34)) == 1,"%s : le survol de la tête désigne l'unité" % label)
	var own: int = -1 # Type de l'unité contrôlée : sa taille et sa zone de survol, pas celles d'une voisine.
	for type in range(19):
		if View.enemy_art_id({"type":type},faction) == id: own = type
	check(own >= 0,"%s : type trouvé dans le catalogue" % label)
	var four: Dictionary = Model.make_enemy(9,maxi(own,0),0,0,110)
	for distance in [1.0,5.0]:
		four.distance = distance
		var center: Vector2 = View.project(Model.position_at(distance))
		var drawn: Rect2 = Library.body_destination(spec,spec.animations.walk)
		var scale: float = View._enemy_scale(four)
		check(View.enemy_bounds(four,faction).encloses(Rect2(center+drawn.position*scale,drawn.size*scale)),"Quatre vues : zone de survol jamais retournée en miroir")
	view.free()

## Aigle en vol : ses ailes dépassent exprès de la zone de survol, pour que chaque oiseau d'une file serrée reste désignable (à recouvrement, le premier plan l'emporte). Aucune pose ne touche le bord de sa case, et le corps est dessiné dans la zone à chaque pose.
func verify_eagle_flight() -> void:
	var spec: Dictionary = Library.spec_for("enemy.neutral.eagle")
	check(spec.has("body") and Library.validation_error(spec,"enemy.neutral.eagle") == "" and is_equal_approx(float(spec.display_height),72.0) and is_equal_approx(float(spec.animations.walk.stride),36.0),"Aigle : taille et rythme adoptés par le porteur, zone de survol déclarée")
	var body := Rect2(spec.body[0],spec.body[1],spec.body[2],spec.body[3])
	for state in ["walk_se","walk_sw","walk_ne","walk_nw"]:
		var anim: Dictionary = spec.animations[state]
		var image := Image.load_from_file(ProjectSettings.globalize_path(Library.ROOT+"enemy.neutral.eagle/"+anim.file))
		for index in range(int(anim.frames)):
			var region: Rect2 = Library.frame_region(anim,index)
			var used := Rect2(image.get_region(Rect2i(region)).get_used_rect())
			check(Rect2(1,1,254,254).encloses(used) and image.get_pixelv(Vector2i(region.position+body.get_center()+Vector2(0,20))).a > 0.9,"Aigle, %s, pose %d : entier dans sa case, corps dans la zone de survol" % [state,index+1])
	for faction in [0,1]:
		var model := Model.new(true);model.select_faction(faction)
		for index in range(4):
			var eagle: Dictionary = Model.make_enemy(index,Model.Eagle.TYPE,0,0,110);eagle.distance = 8.0+index*0.9;model.enemies.append(eagle)
		var view := View.new();view.model = model
		for eagle in model.enemies:
			var scale: float = View._enemy_scale(eagle)
			var box: Rect2 = Library.body_destination(spec,spec.animations.walk)
			var reached := false
			for column in range(21):
				for row in range(21): reached = reached or view.enemy_at(View.project(model.point_on_path(eagle.distance))+(box.position+box.size*Vector2(column,row)/20.0)*scale) == eagle.id
			check(reached,"Aigles en file serrée, camp %d : l'oiseau %d reste désignable" % [faction,eagle.id])
		view.free()

## Marche du Bouquetin (v0.265) : planches validées par le porteur, inclinaison de 13,3° autour de l'ancre ; les marches de la v0.272 dessinent la pente.
func verify_route_tilted_walkers() -> void:
	var turtle: Dictionary = Library.spec_for("enemy.neutral.turtle")
	var bear: Dictionary = Library.spec_for("enemy.neutral.bear")
	# Ours, Tortue, Golem de magma, Taupe et Aigle : quatre vues peintes (adoptées par le porteur les 27 et 28 décembre 2026, 1er et 2 janvier 2027). La pente est dans le dessin : ni inclinaison, ni miroir.
	for unit in [["enemy.neutral.bear",bear,"Ours"],["enemy.neutral.turtle",turtle,"Tortue"],["enemy.neutral.magma_golem",Library.spec_for("enemy.neutral.magma_golem"),"Golem de magma"],["enemy.neutral.mole",Library.spec_for("enemy.neutral.mole"),"Taupe"],["enemy.neutral.eagle",Library.spec_for("enemy.neutral.eagle"),"Aigle"]]:
		var sheet: Dictionary = unit[1]
		check(not sheet.is_empty() and Library.is_four_view(sheet) and not sheet.animations.has("walk_up") and not unit[0] in View.ROUTE_TILTED_WALKERS,"%s : quatre vues réelles, sans inclinaison du moteur" % unit[2])
		for item in [["walk_se",Vector2(2,1)],["walk_sw",Vector2(-2,1)],["walk_ne",Vector2(2,-1)],["walk_nw",Vector2(-2,-1)]]:
			check(Library.enemy_state(sheet,{"direction":item[1].normalized()}) == item[0] and sheet.animations[item[0]].file == item[0]+".png" and int(sheet.animations[item[0]].frames) == 48 and is_equal_approx(float(sheet.animations[item[0]].stride),float(sheet.animations.walk.stride)) and Library.texture_for(unit[0],sheet.animations[item[0]]) != null,"%s : 48 poses chargées, vue %s" % [unit[2],item[0]])
	# Éclat de protection de la Tortue : ses deux bouts et son sommet restent sur la carapace, dans chaque pose des quatre vues.
	var foot := Vector2(turtle.foot[0],turtle.foot[1])
	var unit_scale: float = float(turtle.display_height)/float(turtle.animations.walk.frame_size[1])
	for view in ["walk_se","walk_sw","walk_ne","walk_nw"]:
		var sheet_image := Image.load_from_file(ProjectSettings.globalize_path(Library.ROOT+"enemy.neutral.turtle/"+turtle.animations[view].file))
		var covered := true
		for index in range(48):
			for tip in [Vector2.ZERO,Vector2(-10,0),Vector2(10,0),Vector2(0,-10)]:
				var pixel: Vector2 = Library.frame_region(turtle.animations[view],index).position+foot+(View.GUARD_SHELL+tip)/unit_scale
				covered = covered and sheet_image.get_pixelv(Vector2i(pixel)).a > 0.9
		check(covered,"Tortue : éclat de protection posé sur la carapace, vue %s" % view)
	var ibex: Dictionary = Library.spec_for("enemy.neutral.ibex") # Bouquetin des crêtes (lot Codex 6b9c4c9b, validé le 28 novembre 2026, branché en v0.265)
	check(not ibex.is_empty() and int(ibex.animations.walk.frames) == 60 and int(ibex.animations.walk_up.frames) == 60 and float(ibex.animations.walk.stride) == 16.0 and float(ibex.display_height) == 51.0 and Vector2(float(ibex.foot[0]),float(ibex.foot[1])) == Vector2(50,106),"Bouquetin : deux planches de 60 images, foulée 16, hauteur 51, ancre (50 ; 106)")
	check(Library.enemy_state(ibex,{"direction":Vector2(2,-1).normalized()}) == "walk_up" and Library.enemy_state(ibex,{"direction":Vector2(2,1).normalized()}) == "walk","Bouquetin : vue montante sur un trajet qui monte")
	# Charge du Bouquetin (lot Codex 3fd547c7, branché en v0.265) : quatre degrés de posture, mêmes réglages que la marche.
	for degree in range(1,5):
		var charge: Dictionary = Library.spec_for("enemy.neutral.ibex.charge_%d" % degree)
		check(not charge.is_empty() and int(charge.animations.walk.frames) == 60 and int(charge.animations.walk_up.frames) == 60 and float(charge.animations.walk.stride) == 16.0 and float(charge.display_height) == 51.0 and Vector2(float(charge.foot[0]),float(charge.foot[1])) == Vector2(50,106) and Library.texture_for("enemy.neutral.ibex.charge_%d" % degree,charge.animations.walk_up) != null,"Charge du Bouquetin, degré %d : deux planches de 60 images, réglages de la marche" % degree)
	var charging: Dictionary = {"charged":true,"boost_start":10.0,"boost_until":12.0,"boost_rate":Model.Attackers.CHARGE_RATE}
	check(View.ibex_charge_degree(charging,10.0) == 0 and View.ibex_charge_degree(charging,10.28) == 4 and View.ibex_charge_degree(charging,11.0) == 4 and View.ibex_charge_degree(charging,11.95) == 0,"Charge : montée en 0,28 s, retour dans les 0,33 dernières secondes")
	check(View.ibex_charge_degree(charging,10.14) in [2,3] and View.ibex_charge_effort(charging,11.835) > 0.3 and View.ibex_charge_effort(charging,11.835) < 0.7,"Charge : degrés intermédiaires pendant les raccords")
	var galvanized: Dictionary = charging.duplicate();galvanized.boost_rate = 0.3
	check(View.ibex_charge_effort({"boost_start":10.0,"boost_until":12.0,"boost_rate":Model.Attackers.CHARGE_RATE},11.0) == 0.0 and View.ibex_charge_effort(galvanized,11.0) == 0.0 and View.ibex_charge_effort({"charged":true},11.0) == 0.0,"Charge : seulement la charge propre au Bouquetin")
	# Élimination du Bouquetin (lot Codex 9ce24ce7, branché en v0.265) : poussière de 15 images sur 0,25 s ; posture de charge figée à l'élimination.
	var dust: Dictionary = Library.spec_for(View.IBEX_DUST_ID)
	check(not dust.is_empty() and int(dust.animations.death.frames) == 15 and float(dust.animations.death.duration) == 0.25 and Library.texture_for(View.IBEX_DUST_ID,dust.animations.death) != null and Library.death_state(Library.spec_for("enemy.neutral.ibex"),Vector2.RIGHT) == "","Bouquetin : poussière d'élimination, la silhouette garde sa dernière posture")
	var frozen: Dictionary = charging.duplicate();frozen.charge_time = 11.0
	check(View.ibex_charge_degree(frozen,float(frozen.charge_time)) == 4 and View.ibex_charge_degree(frozen,11.99) == 0,"Charge : degré figé à l'instant de l'élimination")
	var ibex_model := Model.new(true,Model.Maps.for_id("valley_ford"));ibex_model.select_faction(0)
	var victim: Dictionary = Model.make_enemy(7,Model.Attackers.IBEX,0.0,0,100);victim.distance = 3.0;victim.charged = true;victim.boost_start = 0.0;victim.boost_until = 2.0;victim.boost_rate = Model.Attackers.CHARGE_RATE
	ibex_model.enemies.append(victim);ibex_model._apply_damage({7:10000.0})
	check(ibex_model.elimination_events.size() == 1 and ibex_model.elimination_events[0].get("charged",false) and float(ibex_model.elimination_events[0].boost_until) == 2.0,"Élimination en charge : début et fin du bonus gardés pour figer la posture")
	check(Library.texture_for("enemy.neutral.ibex",ibex.animations.walk) != null and "enemy.neutral.ibex" in View.ROUTE_TILTED_WALKERS,"Bouquetin : planche de marche chargée, inclinaison active")
	for id in ["enemy.neutral.scorpion","enemy.neutral.crab","enemy.neutral.mole"]:
		check(Library.has_animation(id,"walk") and not id in View.ROUTE_TILTED_WALKERS,"Marche de Codex (v0.272), pente dessinée sans inclinaison : %s" % id)
	var expected: float = deg_to_rad(13.28)
	for item in [[Vector2(2,1),1.0],[Vector2(2,-1),-1.0],[Vector2(-2,1),-1.0],[Vector2(-2,-1),1.0]]:
		check(absf(View.route_tilt(item[0].normalized())-expected*item[1]) < 0.001,"Angle signé de 13,3° : %s" % item[0])
	check(View.route_tilt(Vector2.DOWN) == 0.0 and View.route_tilt(Vector2.RIGHT) == 0.0,"Aucune inclinaison sur un trajet frontal ou à plat")
	var body := Transform2D(Vector2(-1.2,0),Vector2(0,1.2),Vector2(40,70))
	var tilted: Transform2D = View.route_tilted(body,Vector2(-2,1).normalized())
	check(tilted.origin.is_equal_approx(body.origin),"L'ancre au sol ne bouge pas")
	check(absf(tilted.determinant()-body.determinant()) < 0.0001,"Le miroir et l'échelle sont conservés")
	check(absf(Vector2(-1,0).angle_to(tilted.basis_xform(Vector2.RIGHT))-View.route_tilt(Vector2(-2,1).normalized())) < 0.001 and tilted.basis_xform(Vector2.RIGHT).y > 0.0,"En descendant vers la gauche, la tête penche vers le bas")
	var image := Rect2(-30,-40,60,44)
	var covered: Rect2 = View.route_tilted_bounds(image,Vector2(2,1).normalized())
	for corner in [image.position,image.position+Vector2(image.size.x,0),image.end,image.position+Vector2(0,image.size.y)]:
		check(covered.grow(0.001).has_point(Transform2D(View.route_tilt(Vector2(2,1).normalized()),Vector2.ZERO)*corner),"L'emprise couvre la silhouette inclinée")

func sample() -> Dictionary:
	return {"version":1,"id":"enemy.test.walker","display_height":34.0,"foot":[32,60],"facing":"right","muzzle":[50,20],"animations":{
		"walk":{"file":"walk.png","frames":12,"frame_size":[64,64],"mode":"distance","stride":40.0},
		"idle":{"file":"idle.png","frames":4,"frame_size":[64,64],"mode":"time","fps":6.0},
		"attack":{"file":"attack.png","frames":6,"frame_size":[64,64],"mode":"event","duration":0.4},
		"disabled":{"file":"disabled.png","frames":5,"frame_size":[64,64],"mode":"event","duration":1.0}}}

func mutated(path: Array, value: Variant) -> Dictionary:
	var data: Dictionary = sample().duplicate(true)
	var node: Variant = data
	for index in range(path.size()-1): node = node[path[index]]
	if value is String and value == "<erase>": node.erase(path[-1])
	else: node[path[-1]] = value
	return data

func verify_validation() -> void:
	check(Library.validation_error(sample(),"enemy.test.walker") == "","Description complète valide")
	check(Library.validation_error(sample()) == "" and Library.validation_error(sample(),"autre") != "","Identifiant comparé au dossier")
	var bad: Array = [null,"x",[],{},mutated(["version"],2),mutated(["version"],1.5),mutated(["display_height"],0),mutated(["display_height"],500),mutated(["display_height"],INF),
		mutated(["foot"],[1]),mutated(["foot"],["a",1]),mutated(["facing"],"up"),mutated(["muzzle"],[1,2,3]),mutated(["extra"],1),mutated(["animations"],{}),mutated(["animations"],[]),
		mutated(["animations","jump"],{"file":"j.png","frames":1,"frame_size":[8,8],"mode":"time","fps":1}),
		mutated(["animations","walk","file"],"../walk.png"),mutated(["animations","walk","file"],"walk.jpg"),mutated(["animations","walk","file"],"sub/walk.png"),mutated(["animations","walk","file"],".png"),
		mutated(["animations","walk","frames"],0),mutated(["animations","walk","frames"],65),mutated(["animations","walk","frames"],2.5),
		mutated(["animations","walk","frame_size"],[0,64]),mutated(["animations","walk","frame_size"],[64,2000]),mutated(["animations","walk","frame_size"],[64]),
		mutated(["animations","walk","mode"],"magic"),mutated(["animations","walk","stride"],"<erase>"),mutated(["animations","walk","stride"],0),mutated(["animations","walk","stride"],NAN),
		mutated(["animations","idle","fps"],"<erase>"),mutated(["animations","idle","fps"],61),mutated(["animations","attack","duration"],"<erase>"),mutated(["animations","attack","duration"],11),
		mutated(["animations","attack","loop"],true),mutated(["animations","walk","loop"],false),mutated(["animations","walk","loop"],"oui"),mutated(["animations","walk","extra"],1),
		mutated(["animations","idle","frame_size"],[32,64])]
	for index in range(bad.size()): check(Library.validation_error(bad[index]) != "","Description invalide refusée (cas %d)" % index)
	var plain: Dictionary = sample().duplicate(true);plain.erase("facing");plain.erase("muzzle")
	check(Library.validation_error(plain) == "","Côté et projectile facultatifs")
	var anim: Dictionary = sample().animations.walk
	check(Library.sheet_size_error(anim,Vector2i(768,64)) == "" and Library.sheet_size_error(anim,Vector2i(768,63)) != "" and Library.sheet_size_error(anim,Vector2i(64,64)) != "","Taille de planche contrôlée")
	check(Library.defender_id(0) == "defender.alliance.archer" and Library.defender_id(9) == "defender.horde.grenadier" and Library.defender_id(10) == "defender.alliance.sentinel" and Library.defender_id(21) == "defender.horde.cinderburner" and Library.defender_id(50) == "" and Library.defender_id(-1) == "" and Library.DEFENDER_IDS.size() == Model.ROSTER.size(),"Un identifiant par défenseur du modèle")
	check(Library.spec_for("") == {} and Library.spec_for("enemy.test.inexistant") == {},"Unité sans description : aucun résultat")

func verify_maths() -> void:
	var spec: Dictionary = sample()
	var walk: Dictionary = spec.animations.walk
	check(is_equal_approx(Library.phase(walk,20.0,99.0,99.0),0.5) and is_equal_approx(Library.phase(walk,40.0,0.0,0.0),0.0) and is_equal_approx(Library.phase(walk,50.0,0.0,0.0),0.25),"Phase de marche selon la distance parcourue")
	check(is_equal_approx(Library.phase(walk,10.0,0.0,0.0,0.5),0.75) and is_equal_approx(Library.phase(walk,-10.0,0.0,0.0),0.75),"Décalage individuel et distances négatives restent dans la boucle")
	var idle: Dictionary = spec.animations.idle
	check(is_equal_approx(Library.phase(idle,0.0,1.0/3.0,0.0),0.5),"Phase de repos selon le temps et la cadence")
	var attack: Dictionary = spec.animations.attack
	check(is_equal_approx(Library.phase(attack,0.0,0.0,0.2),0.5) and Library.phase(attack,0.0,0.0,9.0) == 1.0 and Library.phase(attack,0.0,0.0,-1.0) == 0.0,"Phase d'un événement bornée à [0, 1]")
	check(Library.frame_index(walk,0.0) == 0 and Library.frame_index(walk,0.5) == 6 and Library.frame_index(walk,0.999) == 11 and Library.frame_index(walk,1.0) == 0 and Library.frame_index(walk,-0.01) == 11,"Image d'une boucle fermée")
	check(Library.frame_index(attack,0.0) == 0 and Library.frame_index(attack,1.0) == 5 and Library.frame_index(attack,0.5) == 3,"Un événement se maintient sur sa dernière image")
	var seen := {}
	for step in range(240): seen[Library.frame_index(walk,Library.phase(walk,step*0.5,0.0,0.0))] = true
	check(seen.size() == 12,"Les douze images sont parcourues sur un cycle")
	check(Library.frame_region(walk,3) == Rect2(192,0,64,64) and Library.frame_region(walk,99) == Rect2(704,0,64,64) and Library.frame_region(walk,-4) == Rect2(0,0,64,64),"Découpe de la planche")
	var destination: Rect2 = Library.destination(spec,walk)
	var scale: float = 34.0/64.0
	check(is_equal_approx(destination.size.y,34.0) and is_equal_approx(destination.size.x,64.0*scale) and is_equal_approx(destination.position.x,-32.0*scale) and is_equal_approx(destination.position.y,-60.0*scale),"Pieds sur l'origine, hauteur d'affichage respectée")
	check(Library.base_facing(spec) == 1.0 and Library.base_facing(mutated(["facing"],"left")) == -1.0,"Côté regardé par défaut")
	check(Library.muzzle(spec).is_equal_approx(Vector2(18.0,-40.0)*scale),"Point de départ des projectiles relatif aux pieds")
	var plain: Dictionary = sample().duplicate(true);plain.erase("muzzle")
	check(Library.muzzle(plain) == Vector2.ZERO,"Sans point de départ : origine")

func verify_defender_state() -> void:
	var spec: Dictionary = sample()
	check(Library.defender_state(spec,{}) == "idle","Repos par défaut")
	check(Library.defender_state(spec,{"attack_age":0.1}) == "attack" and Library.defender_state(spec,{"attack_age":0.5}) == "idle","Tir événementiel jusqu'au bout de sa durée")
	check(Library.defender_state(spec,{"disabled":true,"attack_age":0.1}) == "disabled" and Library.defender_state(spec,{"disabled":false}) == "idle","La désactivation prime sur le tir")
	var only_idle: Dictionary = sample().duplicate(true);only_idle.animations = {"idle":only_idle.animations.idle}
	check(Library.defender_state(only_idle,{"disabled":true,"attack_age":0.1}) == "idle","Repli sur le repos quand l'état manque")
	var no_idle: Dictionary = sample().duplicate(true);no_idle.animations = {"attack":no_idle.animations.attack}
	check(Library.defender_state(no_idle,{}) == "" and Library.defender_state(no_idle,{"attack_age":0.1}) == "attack","Sans repos ni tir : aucun état, le rendu retombe sur l'illustration fixe")
	var timed: Dictionary = sample().duplicate(true);timed.animations.attack = {"file":"a.png","frames":4,"frame_size":[64,64],"mode":"time","fps":8.0}
	check(Library.defender_state(timed,{"attack_age":0.1,"pulse":0.5}) == "attack" and Library.defender_state(timed,{"attack_age":0.1,"pulse":0.0}) == "idle","Attaque en boucle suivant l'impulsion de tir")

func verify_assets_on_disk() -> void:
	var directory := DirAccess.open(Library.ROOT)
	if directory == null: return
	for name in directory.get_directories():
		var spec: Dictionary = Library.spec_for(name)
		var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(Library.description_path(name)))
		check(not spec.is_empty(),"Animation livrée « %s » : %s" % [name,Library.validation_error(data,name) if Library.validation_error(data,name) != "" else "planche absente ou de mauvaise taille"])

func sheet(frames: int, color: Color) -> Texture2D:
	var image := Image.create(frames*64,64,false,Image.FORMAT_RGBA8)
	image.fill(color)
	return ImageTexture.create_from_image(image)

func verify_rendering() -> void:
	Library.clear_cache()
	var walker: Dictionary = sample().duplicate(true);walker.id = "enemy.horde.warrior"
	Library.register_for_test("enemy.horde.warrior",walker,{"walk":sheet(12,Color.RED),"idle":sheet(4,Color.GREEN),"attack":sheet(6,Color.BLUE),"disabled":sheet(5,Color.GRAY)})
	var archer: Dictionary = sample().duplicate(true);archer.id = "defender.alliance.archer"
	Library.register_for_test("defender.alliance.archer",archer,{"walk":sheet(12,Color.RED),"idle":sheet(4,Color.GREEN),"attack":sheet(6,Color.BLUE),"disabled":sheet(5,Color.GRAY)})
	check(Library.has_animation("enemy.horde.warrior","walk") and not Library.has_animation("enemy.horde.warrior","death") and not Library.has_animation("enemy.horde.inconnu","walk"),"Animations disponibles par unité")
	var model := Model.new(true)
	model.select_faction(0)
	model.rng.seed = 7
	check(model.buy(3,0),"Défenseur placé pour le rendu")
	model.start()
	model.advance(6.0)
	var before: String = JSON.stringify([model.gold,model.fortress_hp,model.rng.state,model.enemies,model.defenders])
	var view := View.new();view.model = model;root.add_child(view)
	await process_frame
	await process_frame
	var warrior: Dictionary = {}
	for enemy in model.enemies:
		if View.enemy_art_id(enemy,model.faction) == "enemy.horde.warrior": warrior = enemy;break
	check(not warrior.is_empty(),"Un guerrier orc est à l'écran pour le rendu animé")
	if not warrior.is_empty():
		var bounds: Rect2 = View.enemy_bounds(warrior,model.faction)
		var destination: Rect2 = Library.destination(Library.spec_for("enemy.horde.warrior"),walker.animations.walk)
		check(bounds.size.y >= destination.size.y*View._enemy_scale(warrior)-0.001,"Le survol englobe l'image animée")
	view.queue_redraw()
	await process_frame
	await process_frame
	check(JSON.stringify([model.gold,model.fortress_hp,model.rng.state,model.enemies,model.defenders]) == before,"Dessiner avec des planches ne modifie pas le combat")
	var pose: Dictionary = view.defender_pose(3)
	check(pose.has("attack_age") or not model.shots.any(func(shot):return shot.slot == 3),"La pose de défenseur porte l'âge du dernier tir")
	check(not pose.get("disabled",false),"Défenseur actif hors éruption")
	view.free()
	var eruptions := Model.new(true)
	eruptions.configure_combat_affix({"id":"eruptions","interval":14,"warning":3,"duration":5})
	eruptions.rng.seed = 7
	eruptions.buy(3,0)
	eruptions.start()
	eruptions.advance(14.0)
	var struck: int = eruptions.eruption_slot(1)
	var eruption_view := View.new();eruption_view.model = eruptions;root.add_child(eruption_view)
	await process_frame
	var disabled_pose: Dictionary = eruption_view.defender_pose(struck)
	check(disabled_pose.get("disabled",false) and disabled_pose.disabled_age >= 0.0 and disabled_pose.disabled_age < 0.01,"Un défenseur frappé par l'éruption est désactivé dès son début")
	eruptions.advance(3.0)
	check(is_equal_approx(eruption_view.defender_pose(struck).disabled_age,3.0),"Âge de la désactivation")
	eruptions.advance(2.1)
	check(not eruption_view.defender_pose(struck).get("disabled",false),"Fin de la désactivation")
	eruption_view.free()

func event_sample() -> Dictionary:
	var data: Dictionary = sample().duplicate(true)
	for name in ["death","hurt","spawn","buy","sell","level_up"]:
		data.animations[name] = {"file":name+".png","frames":4,"frame_size":[64,64],"mode":"event","duration":0.5}
	return data

func verify_event_animations() -> void:
	var data: Dictionary = event_sample()
	check(Library.validation_error(data) == "","Toutes les animations d'événements sont acceptées en mode event")
	for name in ["death","hurt","spawn","buy","sell","level_up"]:
		var timed: Dictionary = event_sample();timed.animations[name] = {"file":"x.png","frames":4,"frame_size":[64,64],"mode":"time","fps":8.0}
		check(Library.validation_error(timed) != "","%s : le mode time est refusé" % name)
		var long: Dictionary = event_sample();long.animations[name].duration = 3.5
		check(Library.validation_error(long) != "","%s : durée au-delà de 3 s refusée" % name)
	var info_spec: Dictionary = data
	check(Library.enemy_state(info_spec,{}) == "walk" and Library.enemy_state(info_spec,{"spawn_age":0.2}) == "spawn" and Library.enemy_state(info_spec,{"spawn_age":0.6}) == "walk","Apparition puis marche")
	check(Library.enemy_state(info_spec,{"hurt_age":0.1,"spawn_age":0.2}) == "hurt" and Library.enemy_state(info_spec,{"hurt_age":-1.0}) == "walk" and Library.enemy_state(info_spec,{"hurt_age":0.6}) == "walk","Le coup reçu prime sur l'apparition et reste borné à sa durée")
	var no_walk: Dictionary = sample().duplicate(true);no_walk.animations.erase("walk")
	check(Library.enemy_state(no_walk,{}) == "","Sans marche : aucune animation d'ennemi")
	check(Library.defender_state(data,{"sell_age":0.1,"disabled":true,"attack_age":0.1}) == "sell" and Library.defender_state(data,{"sell_age":0.6}) == "idle","La revente prime sur tout, dans sa durée")
	check(Library.defender_state(data,{"disabled":true,"buy_age":0.1}) == "disabled" and Library.defender_state(data,{"attack_age":0.1,"buy_age":0.1}) == "attack","Désactivation puis tir priment sur l'achat")
	check(Library.defender_state(data,{"buy_age":0.1,"level_up_age":0.1}) == "buy" and Library.defender_state(data,{"level_up_age":0.1}) == "level_up" and Library.defender_state(data,{"level_up_age":0.7}) == "idle","Achat, niveau, puis retour au repos")
	check(Library.defender_state(data,{"buy_age":-0.5}) == "idle","Un âge négatif ne déclenche rien")
	Library.clear_cache()
	check(Library.death_window() == 0.0,"Sans animation chargée : aucune fenêtre de mort")
	Library.register_for_test("enemy.test.walker",data)
	check(is_equal_approx(Library.death_window(),0.5),"Fenêtre de mort égale à la plus longue durée chargée")
	Library.clear_cache()

func verify_event_rendering() -> void:
	Library.clear_cache()
	var sheets := {}
	for name in ["walk","idle","attack","disabled","death","hurt","spawn","buy","sell","level_up"]: sheets[name] = sheet(12,Color.WHITE)
	var warrior: Dictionary = event_sample();warrior.id = "enemy.horde.warrior"
	var archer: Dictionary = event_sample();archer.id = "defender.alliance.archer"
	Library.register_for_test("enemy.horde.warrior",warrior,sheets)
	Library.register_for_test("defender.alliance.archer",archer,sheets)
	# Combat : mort, coup reçu et apparition, sans modifier le déroulement.
	var model := Model.new(true)
	model.select_faction(0);model.rng.seed = 7
	model.buy(3,0);model.buy(4,1)
	model.start()
	var view := View.new();view.model = model;root.add_child(view)
	await process_frame
	var guard := 0
	var saw_hurt := false
	var saw_spawn := false
	while model.active and guard < 400:
		model.advance(0.25);guard += 1 # Pas de pause d'image ici : le lanceur coupe les suites à 120 images.
		for enemy in model.enemies:
			if view.last_hit_age(enemy.id) >= 0.0: saw_hurt = true
			if model.elapsed-float(enemy.spawn_time) < 0.5: saw_spawn = true
	check(saw_hurt and saw_spawn,"Âges de coup reçu et d'apparition disponibles pour le rendu")
	check(model.elimination_events.size() > 0 and model.elimination_events.all(func(event):return event.has("distance") and event.has("route_id")),"Les éliminations portent leur distance et leur trajet")
	check(view.recent_eliminations(5.0).size() > 0,"Fenêtre d'éliminations étendue pour les morts animées")
	check(view.last_hit_age(-5) < 0.0,"Aucun coup pour un ennemi inconnu")
	view.free()
	# Préparation : achat, niveau, revente observés sans état de jeu.
	var shop := Model.new(true)
	shop.select_faction(0);shop.rng.seed = 7
	shop.buy(3,0)
	var shop_view := View.new();shop_view.model = shop;root.add_child(shop_view)
	await process_frame
	await process_frame
	check(shop_view._defender_events.is_empty() and shop_view._sold_ghosts.is_empty(),"Un défenseur déjà posé à l'ouverture n'est pas animé")
	var before: String = JSON.stringify([shop.gold,shop.rng.state,shop.defenders,shop.action_history])
	check(shop.buy(4,1),"Achat en préparation")
	await process_frame
	check(shop_view._defender_events.get(4,{}).get("kind","") == "buy" and shop_view.defender_pose(4).has("buy_age"),"Achat détecté et âge exposé à la pose")
	shop.gold += 300 # Essai du suivi visuel seul : de quoi financer l'amélioration.
	check(shop.upgrade(3),"Amélioration en préparation")
	await process_frame
	check(shop_view._defender_events.get(3,{}).get("kind","") == "level_up" and shop_view.defender_pose(3).has("level_up_age") and Library.defender_state(Library.spec_for("defender.alliance.archer"),shop_view.defender_pose(3)) == "level_up","Passage de niveau détecté et animé")
	check(shop.sell(4),"Revente en préparation")
	await process_frame
	check(shop_view._sold_ghosts.size() == 1 and shop_view._sold_ghosts[0].slot == 4 and not shop_view._defender_events.has(4),"Revente détectée, fantôme conservé pour l'animation")
	var after_actions: String = JSON.stringify([shop.gold,shop.rng.state,shop.defenders,shop.action_history])
	shop_view.queue_redraw()
	await process_frame
	await process_frame
	check(after_actions == JSON.stringify([shop.gold,shop.rng.state,shop.defenders,shop.action_history]) and before != after_actions,"Le suivi visuel ne modifie pas le jeu")
	shop_view.free()
	Library.clear_cache()

func verify_headwinds_marker() -> void:
	var windy := Model.new(true)
	check(windy.configure_combat_affix({"id":"headwinds","cadence_percent":90}),"Vents contraires configurés")
	windy.rng.seed = 7
	windy.buy(3,0)
	var before: String = JSON.stringify([windy.gold,windy.rng.state,windy.defenders,windy.action_history])
	var view := View.new();view.model = windy;root.add_child(view)
	await process_frame
	check(view._sheet_animation_running(),"Le repère des vents contraires demande un redessin continu")
	view.queue_redraw()
	await process_frame
	await process_frame
	check(before == JSON.stringify([windy.gold,windy.rng.state,windy.defenders,windy.action_history]),"Dessiner le vent ne modifie pas le jeu")
	view.free()
	var calm := Model.new(true)
	var calm_view := View.new();calm_view.model = calm;root.add_child(calm_view)
	await process_frame
	check(not calm_view._sheet_animation_running(),"Sans affixe ni planche : aucun redessin continu")
	calm_view.free()

func variant_sample() -> Dictionary:
	var data: Dictionary = sample().duplicate(true)
	data.animations.walk_up = {"file":"walk_up.png","frames":12,"frame_size":[64,64],"mode":"distance","stride":40.0}
	data.animations.walk_down = {"file":"walk_down.png","frames":12,"frame_size":[64,64],"mode":"distance","stride":40.0}
	return data

func verify_walk_variants_and_warning() -> void:
	var data: Dictionary = variant_sample()
	check(Library.validation_error(data) == "","Variantes de marche montante et descendante acceptées")
	var other_frames: Dictionary = variant_sample();other_frames.animations.walk_up.frames = 8
	var other_stride: Dictionary = variant_sample();other_stride.animations.walk_down.stride = 50.0
	var no_base: Dictionary = variant_sample();no_base.animations.erase("walk")
	var timed: Dictionary = variant_sample();timed.animations.walk_up = {"file":"u.png","frames":12,"frame_size":[64,64],"mode":"time","fps":8.0}
	for bad in [other_frames,other_stride,no_base,timed]: check(Library.validation_error(bad) != "","Variante incompatible avec la marche de base refusée")
	var up := Vector2(0.9,-0.4).normalized()
	var down := Vector2(0.9,0.4).normalized()
	check(Library.enemy_state(data,{"direction":up}) == "walk_up" and Library.enemy_state(data,{"direction":down}) == "walk_down","Variante choisie selon la pente du trajet à l'écran")
	check(Library.enemy_state(data,{"direction":Vector2.RIGHT}) == "walk" and Library.enemy_state(data,{}) == "walk","Trajet horizontal ou direction absente : marche de base")
	var only_up: Dictionary = sample().duplicate(true);only_up.animations.walk_up = variant_sample().animations.walk_up
	check(Library.enemy_state(only_up,{"direction":down}) == "walk" and Library.enemy_state(only_up,{"direction":up}) == "walk_up","Variante manquante : marche de base")
	check(Library.enemy_state(data,{"direction":up,"hurt_age":0.1}) == "walk_up","Sans animation de coup reçu, la marche continue")
	# Continuité du pas au virage : la phase ne dépend que de la distance parcourue, identique pour les deux variantes.
	var walk: Dictionary = data.animations.walk
	var before_turn: float = Library.phase(data.animations.walk_up,137.3,0.0,0.0,0.25)
	var after_turn: float = Library.phase(data.animations.walk_down,137.3,0.0,0.0,0.25)
	check(is_equal_approx(before_turn,after_turn) and Library.frame_index(data.animations.walk_up,before_turn) == Library.frame_index(data.animations.walk_down,after_turn) and Library.frame_index(walk,before_turn) == Library.frame_index(data.animations.walk_up,before_turn),"Même image de foulée de part et d'autre du virage")
	var warning: Dictionary = {"version":1,"id":"effect.test","display_height":60,"foot":[40,40],"animations":{"warning":{"file":"w.png","frames":24,"frame_size":[80,60],"mode":"progress"}}}
	check(Library.validation_error(warning) == "","Animation d'avertissement en mode progress acceptée")
	var wrong_mode: Dictionary = warning.duplicate(true);wrong_mode.animations.warning = {"file":"w.png","frames":24,"frame_size":[80,60],"mode":"event","duration":3.0}
	var extra: Dictionary = warning.duplicate(true);extra.animations.warning.duration = 3.0
	var stray: Dictionary = variant_sample();stray.animations.idle = {"file":"i.png","frames":4,"frame_size":[64,64],"mode":"progress"}
	for bad in [wrong_mode,extra,stray]: check(Library.validation_error(bad) != "","Mode progress réservé à warning, sans durée")
	var progress: Dictionary = warning.animations.warning
	check(Library.phase(progress,0.0,0.0,0.5) == 0.5 and Library.phase(progress,0.0,0.0,2.0) == 1.0 and Library.phase(progress,0.0,0.0,-1.0) == 0.0,"Progression bornée à [0, 1]")
	check(Library.frame_index(progress,0.0) == 0 and Library.frame_index(progress,1.0) == 23 and Library.frame_index(progress,0.5) == 12,"Image selon la progression")

func verify_warning_rendering() -> void:
	Library.clear_cache()
	var effect: Dictionary = {"version":1,"id":"effect.eruption","display_height":60,"foot":[40,40],"animations":{"warning":{"file":"warning.png","frames":24,"frame_size":[80,60],"mode":"progress"}}}
	var strip := Image.create(24*80,60,false,Image.FORMAT_RGBA8)
	strip.fill(Color(1.0,0.4,0.1,0.5))
	Library.register_for_test("effect.eruption",effect,{"warning":ImageTexture.create_from_image(strip)})
	var model := Model.new(true)
	model.configure_combat_affix({"id":"eruptions","interval":14,"warning":3,"duration":5})
	model.rng.seed = 7
	model.buy(3,0)
	model.start()
	model.advance(12.0)
	var before: String = JSON.stringify([model.gold,model.rng.state,model.defenders,model.eruption_status()])
	var view := View.new();view.model = model;root.add_child(view)
	await process_frame
	check(view._eruption_warning_sheet() and model.eruption_status().get("state","") == "warning","Avertissement en cours avec une planche disponible")
	view.queue_redraw()
	await process_frame
	await process_frame
	check(before == JSON.stringify([model.gold,model.rng.state,model.defenders,model.eruption_status()]),"Dessiner l'avertissement ne modifie pas le jeu")
	model.advance(2.0)
	view.queue_redraw()
	await process_frame
	check(model.eruption_status().get("state","") == "active","Désactivation après l'avertissement : la planche cède la place")
	view.free()
	Library.clear_cache()
	Library.register_for_test("effect.eruption",{}) # Planche absente (la vraie est livrée dans les ressources).
	var bare := View.new();bare.model = model;root.add_child(bare)
	await process_frame
	check(not bare._eruption_warning_sheet(),"Sans planche : repère provisoire conservé")
	bare.free()
	# Capitaine orc (v0.216) : quatre vues diagonales dessinées, sans miroir, phase de marche liée à la distance.
	Library.clear_cache()
	var captain: Dictionary = Library.spec_for("enemy.horde.garrison")
	check(not captain.is_empty() and Library.is_four_view(captain) and Library.validation_error(captain,"enemy.horde.garrison") == "","Capitaine orc : description à quatre vues valide")
	var expected := {Vector2(1,-1):"walk_ne",Vector2(-1,-1):"walk_nw",Vector2(1,1):"walk_se",Vector2(-1,1):"walk_sw"}
	for direction in expected:
		check(Library.enemy_state(captain,{"direction":direction}) == expected[direction],"Capitaine orc : la direction %s joue %s" % [str(direction),expected[direction]])
	check(Library.enemy_state(captain,{"direction":Vector2.ZERO}) == "walk","Capitaine orc : sans direction, repli sur la marche de base")
	var broken: Dictionary = captain.duplicate(true)
	broken.animations.erase("walk_nw")
	check(Library.validation_error(broken,"enemy.horde.garrison") != "","Capitaine orc : une vue diagonale manquante est refusée")
	var stray: Dictionary = variant_sample() # exemple fictif : les vraies unités passent une à une à quatre vues
	check(Library.validation_error(stray,stray.id) == "","Témoin : l'exemple sans vue diagonale est valide")
	stray.animations["walk_ne"] = stray.animations.walk.duplicate(true)
	check(Library.validation_error(stray,stray.id) != "","Une vue diagonale sans directions = four est refusée")
	var phases: Array = []
	for direction in expected:
		phases.append(Library.frame_index(captain.animations[expected[direction]],Library.phase(captain.animations[expected[direction]],30.0,0.0,0.0)))
	check(phases.all(func(index): return index == phases[0]),"Capitaine orc : la même distance donne la même image dans les quatre vues (phase conservée au virage)")
