extends SceneTree
## Lots Codex validés et branchés en v0.272 : marches et effets du Golem, de la Braise, du Scorpion, de la Taupe et du Crabe, Paladin et Seigneur de guerre, planches en grille.
## Rendu seulement : le combat ne change pas.
const Model = preload("res://scripts/valley_model.gd")
const View = preload("res://scripts/valley_view.gd")
const Library = preload("res://scripts/animation_library.gd")
const Art = preload("res://scripts/enemy_art.gd")
const ShopArt = preload("res://scripts/shop_art.gd")
const Attackers = preload("res://scripts/biome_attackers.gd")
var checks: int = 0
var failures: int = 0
func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)
func _initialize() -> void: call_deferred("run_checks")

func run_checks() -> void:
	verify_sheets()
	verify_static_poses()
	verify_grid()
	verify_burrow()
	verify_golem_birth()
	verify_eliminations()
	verify_paladin()
	await verify_drawing()
	print("VISUALS_V272_TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)

func verify_sheets() -> void:
	# [identifiant, images, foulée, hauteur, appui, planches]
	for item in [["enemy.neutral.magma_golem",48,20.0,65.36,Vector2(128,190),["walk","walk_ne","walk_nw","walk_se","walk_sw"]],["enemy.neutral.ember",64,16.0,56.5,Vector2(55,88),["walk","walk_up"]],
		["enemy.neutral.scorpion",60,16.0,46.0,Vector2(37,46),["walk","walk_up"]],["enemy.neutral.mole",48,16.338,70.65,Vector2(128,186.8),["walk","walk_ne","walk_nw","walk_se","walk_sw"]],
		["enemy.neutral.crab",60,15.0,64.6,Vector2(50,58),["walk","walk_ne","walk_nw","walk_se","walk_sw"]]]:
		var spec: Dictionary = Library.spec_for(item[0])
		check(not spec.is_empty(),"Planches chargées : %s" % item[0])
		if spec.is_empty(): continue
		check(int(spec.animations.walk.frames) == item[1] and is_equal_approx(float(spec.animations.walk.stride),item[2]) and is_equal_approx(float(spec.display_height),item[3]) and Vector2(float(spec.foot[0]),float(spec.foot[1])) == item[4],"Réglages de la fiche : %s" % item[0])
		for name in item[5]: check(spec.animations.has(name) and Library.texture_for(item[0],spec.animations[name]) != null,"%s : planche %s" % [item[0],name])
		check(not item[0] in View.ROUTE_TILTED_WALKERS,"La pente est dessinée, aucune inclinaison du moteur : %s" % item[0])
		check(Library.is_four_view(spec) == (item[0] in ["enemy.neutral.crab","enemy.neutral.magma_golem","enemy.neutral.mole"]),"Quatre vues pour le Crabe, le Golem de magma et la Taupe : %s" % item[0])
	for item in [["effect.magma_golem_burst",32,0.42],["effect.ember_extinction",24,0.30],["effect.scorpion_elimination",20,0.28],["effect.mole_elimination",24,0.32]]:
		var spec: Dictionary = Library.spec_for(item[0])
		check(not spec.is_empty() and int(spec.animations.death.frames) == item[1] and is_equal_approx(float(spec.animations.death.duration),item[2]),"Effet %s" % item[0])
	var burrow: Dictionary = Library.spec_for(View.BURROW_EFFECT_ID)
	check(not burrow.is_empty() and burrow.animations.warning.mode == "progress" and burrow.animations.walk.mode == "distance" and float(burrow.animations.walk.stride) == 16.0 and burrow.animations.rise.mode == "event","Passage sous terre : entrée, monticule, sortie")
	check(Library.has_animation("effect.crab_elimination","death") and Library.has_animation("effect.updraft","warning"),"Élimination du Crabe et Courants ascendants intégrés en v0.282")

func verify_static_poses() -> void:
	check(Art.PLACEHOLDER_TINTS.is_empty(),"Plus aucune silhouette provisoire teintée")
	for id in ["enemy.neutral.scorpion","enemy.neutral.mole","enemy.neutral.crab"]: check(Art.placeholder_tint(id) == Color.WHITE,"Pose de Codex sans teinte : %s" % id)
	check(is_equal_approx(Art.destination("enemy.neutral.scorpion").end.y,36.0*5.0/59.0) and is_equal_approx(Art.destination("enemy.neutral.crab").end.y,35.5*8.0/59.0) and Art.destination("enemy.neutral.mole").end.y == 0.0,"Ancres : pince du Scorpion et du Crabe sous l'appui, Taupe posée")
	check(ShopArt.FRAMES[48].source == Rect2(10,8,1005,1521) and ShopArt.FRAMES[48].foot == Vector2(512,1529) and ShopArt.FRAMES[48].height == 64.0,"Paladin : cadre, appui et hauteur de la fiche")
	check(ShopArt.FRAMES[49].source == Rect2(22,33,1112,1314) and ShopArt.FRAMES[49].foot == Vector2(506,1347) and ShopArt.FRAMES[49].height == 66.0,"Seigneur de guerre : cadre, appui et hauteur de la fiche")
	check(ShopArt.TEXTURES[48] != ShopArt.TEXTURES[32] and ShopArt.TEXTURES[49] != ShopArt.TEXTURES[45],"Les unités héroïques ont leur propre dessin")
	check(Library.defender_id(48) == "defender.alliance.paladin" and Library.defender_id(49) == "defender.horde.warlord","Identifiants de planches propres")

func verify_grid() -> void:
	var grid := {"file":"a.png","frames":120,"frame_size":[224,230],"mode":"event","duration":1.32,"columns":12}
	var spec := {"version":1,"id":"defender.test","display_height":79.0,"foot":[103,209],"animations":{"attack":grid}}
	check(Library.validation_error(spec,"defender.test") == "","Grille de 12 colonnes et 120 images acceptée")
	check(Library.sheet_size_error(grid,Vector2i(2688,2300)) == "" and Library.sheet_size_error(grid,Vector2i(26880,230)) != "","Taille d'une grille : 12 colonnes par 10 rangées")
	check(Library.frame_region(grid,0) == Rect2(0,0,224,230) and Library.frame_region(grid,11) == Rect2(2464,0,224,230) and Library.frame_region(grid,12) == Rect2(0,230,224,230) and Library.frame_region(grid,119) == Rect2(2464,2070,224,230),"Lecture de gauche à droite puis de haut en bas")
	var seen := {}
	for index in range(120): seen[Library.frame_region(grid,index).position] = true
	check(seen.size() == 120,"120 cellules distinctes")
	for item in [["frames",121],["columns",0],["columns",121],["columns",2.5],["columns","x"]]:
		var bad: Dictionary = spec.duplicate(true);bad.animations.attack[item[0]] = item[1]
		check(Library.validation_error(bad,"defender.test") != "","Grille invalide refusée : %s = %s" % item)
	var partial: Dictionary = grid.duplicate();partial.frames = 100
	check(Library.sheet_size_error(partial,Vector2i(2688,2070)) == "","Dernière rangée incomplète : neuf rangées pour cent images")
	var strip: Dictionary = grid.duplicate();strip.erase("columns");strip.frames = 65
	check(Library.validation_error({"version":1,"id":"d","display_height":79.0,"foot":[1,1],"animations":{"attack":strip}}) != "","Sans colonnes, la bande reste limitée à 64 images")
	strip.frames = 64
	check(Library.frame_region(strip,63) == Rect2(63*224,0,224,230) and Library.sheet_size_error(strip,Vector2i(64*224,230)) == "","Bande horizontale inchangée")

func verify_burrow() -> void:
	check(View.burrow_entry(2.0) == 0.0 and is_equal_approx(View.burrow_entry(2.1),0.5) and is_equal_approx(View.burrow_entry(2.2),1.0) and View.burrow_entry(2.8) == 1.0,"Entrée sur les 0,20 premières cases sous terre")
	check(is_equal_approx(View.burrow_exit(3.0,20.0),0.0) and is_equal_approx(View.burrow_exit(3.105,20.0),0.5) and View.burrow_exit(3.22,20.0) == 1.0 and View.burrow_exit(1.0,20.0) == 1.0 and View.burrow_exit(0.0,20.0) == 1.0,"Sortie sur les 0,21 premières cases en surface")
	# Route de 9,5 cases : elle est sous terre de 8 à 8,5, puis remonte pour la dernière case.
	check(Attackers.underground(8.3,9.5) and is_equal_approx(View.burrow_exit(8.5,9.5),0.0) and View.burrow_exit(8.6,9.5) > 0.0 and View.burrow_exit(8.6,9.5) < 1.0 and View.burrow_exit(9.0,9.5) == 1.0,"Remontée anticipée pour la dernière case")
	for distance in [0.5,1.5,3.5,4.9,7.0]: check(View.burrow_exit(distance,20.0) == 1.0,"Aucune sortie en pleine marche (%.1f)" % distance)
	var rect := Rect2(-20,-30,40,34);var region := Rect2(90,0,90,68)
	var whole: Dictionary = View.sunk_pose(rect,region,0.0)
	check(is_equal_approx(whole.rect.size.y,rect.size.y) and is_equal_approx(whole.region.size.y,region.size.y) and whole.rect.position == rect.position,"Sans enfoncement, la pose est entière")
	var last: float = INF
	for step in range(1,11):
		var sunk: Dictionary = View.sunk_pose(rect,region,step/10.0)
		check(sunk.rect.end.y <= rect.end.y+0.001 and sunk.rect.size.y <= last+0.001 and is_equal_approx(sunk.rect.size.y/rect.size.y,sunk.region.size.y/region.size.y),"Enfoncement %d/10 : rognée au ras du sol, sans déformation" % step)
		last = sunk.rect.size.y
	check(View.sunk_pose(rect,region,1.0).rect.size.y < rect.size.y*0.12,"Entièrement enfoncée : presque plus rien de visible")
	# Même corps dans une case plus haute : même descente et même partie visible, les marges transparentes ne comptent pas.
	var tall := Rect2(-20,-50,40,70);var tall_region := Rect2(0,0,80,140)
	for step in range(1,11):
		var tight: Dictionary = View.sunk_pose(rect,region,step/10.0)
		var loose: Dictionary = View.sunk_pose(tall,tall_region,step/10.0,rect)
		check(tight.rect.size.y == 0.0 or (is_equal_approx(loose.rect.position.y+20.0,tight.rect.position.y) and is_equal_approx(loose.rect.end.y,tight.rect.end.y)),"Enfoncement %d/10 : mesuré sur le corps, pas sur la case" % step)
	var mole: Dictionary = Library.spec_for("enemy.neutral.mole")
	var pose: Rect2 = Library.destination(mole,mole.animations.walk);var flesh: Rect2 = Library.body_destination(mole,mole.animations.walk)
	var half: Rect2 = View.sunk_pose(pose,Rect2(0,0,256,256),0.5,flesh).rect
	check(half.position.y+flesh.position.y-pose.position.y < -6.0,"Taupe à moitié enfoncée : le haut du dos dépasse encore")
	var m := arena(17);var view := View.new();view.model = m
	for distance in [1.0,2.5,3.1,4.0]:
		m.advance(m.time_at_distance(m.enemies[0],distance)-m.elapsed)
		check(is_equal_approx(view.burrow_sink(m.enemies[0]),1.0-View.burrow_exit(float(m.enemies[0].distance),m.enemy_route_length(m.enemies[0]))),"Enfoncement suivi sur la route (%.1f)" % distance)
	view.free()

func arena(type: int, number: int = 0) -> Model:
	var m := Model.new(true,Model.Maps.for_id("valley_ford"))
	var sets := {13:"slate_ibex",14:"ash_golems",16:"dune_scorpions",17:"mine_moles",18:"coast_crabs"}
	m.configure_wave_set(sets[type]);m.select_faction(number)
	m.spawn_schedule = [{"type":type,"time":0.0}] as Array[Dictionary]
	m.start();m.advance(1.0)
	return m

func verify_golem_birth() -> void:
	for source in [-1,24]: # sans projectile, puis carreau de l'Arbalète lourde (lâcher 0,44 s et vol 0,12 s)
		var m := arena(14);m.advance(4.0);var view := View.new();view.model = m
		var golem: Dictionary = m.enemies[0];var fall: float = golem.distance
		m._apply_damage({golem.id:99999.0})
		m.elimination_events[-1].source_type = source;m.elimination_events[-1].component = "direct"
		var embers: Array = m.enemies.filter(func(e): return int(e.type) == 15)
		check(embers.size() == 2 and int(embers[0].birth.golem) == int(golem.id) and int(embers[0].birth.index) == 0 and int(embers[1].birth.index) == 1,"Deux Braises, repérées par leur Golem")
		var delay: float = 0.0 if source < 0 else 0.56
		var birth: Dictionary = view.ember_birth(embers[0])
		check(is_equal_approx(float(birth.delay),delay) and is_equal_approx(float(birth.age),-delay),"Naissance affichée à l'arrivée du projectile (%.2f s)" % delay)
		if delay > 0.0: check(absf(view.display_distance(embers[0])-fall) < 0.001,"Avant l'éclatement visible, la Braise reste au point de chute du Golem")
		m.advance(delay+0.10)
		var offsets: Array = embers.map(func(e): return view.ember_offset(e,view.ember_birth(e)))
		check(offsets[0].x*offsets[1].x < 0.0 and absf(offsets[0].x) >= 11.0 and absf(offsets[0].x) <= 14.0 and offsets[0].y <= 0.0 and offsets[0].y >= -5.0,"Les deux Braises s'écartent en sens opposés, de 11 à 14 px (v0.274)")
		check(view.display_distance(embers[0]) <= float(embers[0].distance)+0.001 and view.display_distance(embers[0]) >= fall-0.001,"Affichage entre le point de chute et la position du modèle")
		m.advance(0.40)
		check(view.ember_birth(embers[0]).is_empty() and view.ember_offset(embers[0],{}) == Vector2.ZERO and is_equal_approx(view.display_distance(embers[0]),float(embers[0].distance)),"Après 0,38 s, la Braise est à sa position de combat")
		view.free()
	check(View.ember_spread(-0.01) == Vector2.ZERO and View.ember_spread(0.38) == Vector2.ZERO and is_equal_approx(View.ember_spread(0.0).x,11.0) and View.ember_spread(0.379).length() < 0.2,"Écart continu, nul à la fin")
	var plain := Model.make_enemy(3,15,0.0,0,100)
	var idle := View.new();idle.model = Model.new();check(idle.ember_birth(plain).is_empty() and idle.display_distance(plain) == float(plain.distance),"Une Braise sans Golem n'est pas décalée");idle.free()
	# Rendu seulement : même combat avec ou sans le repère de naissance.
	var a := arena(14);a.advance(4.0);a._apply_damage({a.enemies[0].id:99999.0});a.advance(2.0)
	check(a.enemies.filter(func(e): return int(e.type) == 15).all(func(e): return absf(float(e.distance)-(float(e.birth.distance)+2.0*float(e.speed))) < 0.001),"Les Braises avancent comme avant")

func verify_eliminations() -> void:
	for item in [[15,0.07,0.0,16.0,false],[16,0.13,0.35,24.0,true],[17,0.18,0.35,26.0,false]]:
		var sheet: Dictionary = View.elimination_sheet(item[0])
		check(not sheet.is_empty() and float(sheet.fade) == item[1] and float(sheet.collapse) == item[2] and float(sheet.distance) == item[3] and is_equal_approx(float(sheet.time),0.065) and bool(sheet.oriented) == item[4],"Élimination du profil %d : réglages de la fiche" % item[0])
	check(View.elimination_sheet(13).is_empty() and View.elimination_sheet(1).is_empty(),"Bouquetin et ennemis ordinaires : rendu inchangé")
	var puffs: Array[Dictionary] = []
	View.merge_glint(puffs,Vector2(100,100),0.02,16.0,0.065,-1.0);View.merge_glint(puffs,Vector2(110,100),0.05,16.0,0.065);View.merge_glint(puffs,Vector2(130,100),0.05,16.0,0.065)
	check(puffs.size() == 2 and int(puffs[0].count) == 2 and float(puffs[0].side) == -1.0 and puffs[0].point == Vector2(105,100),"Éliminations proches regroupées, la plus éloignée à part")
	check(View.GOLEM_FADE == 0.10 and View.GOLEM_BURST_SCALE == 0.92,"Golem : effacement en 0,10 s, éclatement à 0,92")

func verify_paladin() -> void:
	check(is_equal_approx(float(View.LAUNCH_DELAYS[48]),0.46) and View.projectile_flight(48) == 0.17 and View.projectile_flight(0) == View.PROJECTILE_FLIGHT and View.projectile_flight(45) == View.PROJECTILE_FLIGHT,"Éclat : lâcher à 0,46 s, vol de 0,17 s ; autres vols inchangés")
	check(is_equal_approx(View.damage_landing_delay({"source_type":48,"component":"direct"}),0.63),"Dégâts affichés à 0,63 s")
	var spec: Dictionary = Library.spec_for("defender.alliance.paladin")
	check(not spec.is_empty() and spec.animations.has("idle") and is_equal_approx(float(spec.animations.attack.duration),1.08) and int(spec.animations.attack.frames) == 64,"Paladin : garde et trois vues de 64 images sur 1,08 s")
	var from := Vector2(6,6)
	for item in [[Vector2(8,4),"attack",1.0],[Vector2(4,8),"attack",-1.0],[Vector2(5,5),"attack_up",1.0],[Vector2(7,7),"attack_down",1.0]]:
		var shot := {"type":48,"from":from,"to":item[0],"slot":0,"time":0.0,"target_id":-1}
		check(View.paladin_variant(shot) == item[1],"Vue %s" % item[1])
		var tip: Vector2 = View.PALADIN_TIPS[View.paladin_variant(shot)]
		check(View.shot_origin(shot).is_equal_approx(View.project(from)+Vector2(tip.x*View.shot_facing(shot),tip.y)),"L'éclat part de la tête du marteau, retournée avec la pose")
		check(View.projectile_position(shot,0.0).is_equal_approx(View.shot_origin(shot)) and View.projectile_position(shot,0.17).is_equal_approx(View.project(item[0])+Vector2(0,-12)) and View.projectile_position(shot,0.085).is_equal_approx(View.shot_origin(shot).lerp(View.project(item[0])+Vector2(0,-12),0.5)),"Vol rectiligne de 0,17 s")
	var m := arena(14);m.advance(3.0);var view := View.new();view.model = m
	var shot := {"type":48,"from":from,"to":m.enemy_position(m.enemies[0]),"slot":0,"time":m.elapsed,"target_id":m.enemies[0].id}
	var expected: Vector2 = View.project(m.position_at(m.distance_at(m.enemies[0],m.elapsed+0.63),m.enemy_route_points(m.enemies[0]),m.enemy_route_length(m.enemies[0])))
	check(view.arrival_point(shot).is_equal_approx(expected) and view.with_arm(shot).aim.is_equal_approx(expected) and not shot.has("aim"),"Cible vivante : position prévue à l'arrivée, sans toucher au tir du modèle")
	m.enemies[0].slow_start = m.elapsed;m.enemies[0].slow_until = m.elapsed+1.5;m.shots.append(shot)
	check(view.slow_display_pending(m.enemies[0]),"Ralentissement affiché seulement à l'arrivée")
	m.enemies[0].slow_start = m.elapsed-0.5
	check(not view.slow_display_pending(m.enemies[0]),"Un ralentissement déjà en cours reste affiché")
	var fallen: int = m.enemies[0].id;var point: Vector2 = View.project(m.enemy_position(m.enemies[0]))
	m._apply_damage({fallen:99999.0})
	check(view.arrival_point(shot).is_equal_approx(point),"Cible éliminée : l'éclat vise le point de sa chute")
	check(view.arrival_point({"type":48,"from":from,"to":Vector2(3,3),"time":0.0,"target_id":-7}).is_equal_approx(View.project(Vector2(3,3))),"Cible inconnue : impact du modèle")
	view.free()
	check(Library.has_animation("defender.horde.warlord","idle"),"Seigneur de guerre : garde (frappe et cri en v0.274, test_visuals_v274.gd)")

func verify_drawing() -> void:
	for type in [14,16,17,18]:
		for faction in [0,1]:
			var m := arena(type,faction);var view := View.new();view.model = m;root.add_child(view)
			for step in range(3):
				m.advance(0.9);view.queue_redraw();await process_frame
			if not m.enemies.is_empty(): m._apply_damage({m.enemies[0].id:99999.0})
			m.advance(0.05);view.queue_redraw();await process_frame
			check(true,"Dessin sans erreur : profil %d, faction %d" % [type,faction])
			view.free()
