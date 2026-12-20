extends SceneTree
## v0.332 : états des renforts dans une vague dense. Rangée resserrée contre la jauge, signes au pixel, cadre de la cible inspectée.
const Model = preload("res://scripts/valley_model.gd")
const View = preload("res://scripts/valley_view.gd")
const STATES: Array[String] = ["mark","loot","volatile"]
const BAR := Vector2(100,200)
var checks: int = 0
var failures: int = 0
func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok: failures += 1;push_error(message)
func _initialize() -> void: call_deferred("run_checks")
func run_checks() -> void:
	verify_layout()
	verify_signs()
	for faction in range(2):
		await verify_wave(faction)
		await verify_core(faction)
	print("VISUALS_V332_TESTS checks=%d failures=%d" % [checks,failures]);quit(0 if failures == 0 else 1)

func verify_layout() -> void:
	for count in range(1,4):
		var alone: Dictionary = View.badge_layout(BAR,count,0.0,7.0,false)
		check(alone.center == BAR+Vector2(12,-10) and alone.spacing == 26.0,"Cible isolée : cercles inchangés (%d état(s))" % count)
		check(View.badge_layout(BAR,count,0.0,0.0,true).center == alone.center,"Cible isolée inspectée : même dessin")
		var row: Dictionary = View.badge_layout(BAR,count,1.0,0.0,false)
		check(row.center == BAR+Vector2(12,-7) and row.spacing == 9.0 and row.row.size.y == 10.0 and row.rect == row.row,"Rangée serrée : 7 px au-dessus de la barre, 9 px entre les signes, 10 px de haut")
		check(row.row.end.y <= BAR.y-1.0,"La rangée ne recouvre pas la barre de vie")
		check(row.row.size.x >= (count-1)*9.0+9.0 and row.row.size.x <= 31.0,"Le fond contient ses signes sans s'étaler")
		check(View.badge_layout(BAR,count,1.0,View.BADGE_SHIELD_LIFT.y,false).row.end.y <= BAR.y-8.0,"Au-dessus de l'écu doré des groupes")
		check(View.badge_layout(BAR,count,1.0,View.BADGE_SHIELD_LIFT.x,false).row.end.y <= BAR.y-4.0,"Au-dessus de la jauge de bouclier")
		var frame: Dictionary = View.badge_layout(BAR,count,1.0,0.0,true)
		check(frame.row.size == Vector2(36,14) and frame.center == BAR+Vector2(12,-14),"Cible inspectée : cadre de 36 × 14 px, 14 px au-dessus de la barre")
		check(frame.row.end.y <= BAR.y-7.0 and frame.row.encloses(Rect2(frame.center-Vector2(count*4.5,3.5),Vector2(count*9.0,7.0))),"Le cadre contient les signes et laisse la place du chevron")
		# Voisin à l'écart réel des vagues serrées (0,73 case, soit 22 px) : les deux rangées restent distinctes.
		for other in range(1,4):
			if count+other > 4: continue
			check(not row.row.grow(-1.0).intersects(View.badge_layout(BAR+Vector2(20,10),other,1.0,0.0,false).row),"Rangées de %d et %d états côte à côte" % [count,other])
	var last: float = -INF
	for step in range(11):
		var y: float = View.badge_layout(BAR,3,step/10.0,0.0,false).center.y
		check(y >= last,"La rangée descend vers la jauge sans à-coup")
		last = y

func verify_signs() -> void:
	var tints: Dictionary = {}
	for name in STATES:
		var sign: Texture2D = View.badge_sign(name)
		check(sign != null and sign.get_size() == Vector2(9,7),"Signe au pixel de 9 × 7 : %s" % name)
		check(sign.get_size().x <= View.BADGE_COMPACT_SPACING and sign.get_size().y < View.BADGE_COMPACT_HEIGHT,"Le signe tient dans sa case : %s" % name)
		check(View.badge_sign(name) == sign,"Signe construit une seule fois : %s" % name)
		var image: Image = sign.get_image()
		var mirrored: bool = true
		var filled: int = 0
		for y in range(7):
			for x in range(9):
				mirrored = mirrored and image.get_pixel(x,y).is_equal_approx(image.get_pixel(8-x,y))
				if image.get_pixel(x,y).a > 0.5: filled += 1;tints[image.get_pixel(x,y).to_html(false)] = name
		check(mirrored and filled >= 16,"Signe centré et lisible : %s (%d pixels)" % [name,filled])
	check(tints.get("ff709e","") == "mark" and tints.get("ffdd63","") == "loot" and tints.get("ff8633","") == "volatile","Trois teintes distinctes : rose, or, orange")

func scene_for(faction: int, map: String, distances: Array, routes: Array, states: Array) -> Node2D:
	var model = Model.new(true,Model.Maps.valley() if map.is_empty() else Model.Maps.for_id(map))
	model.select_faction(faction);model.start()
	var enemies: Array[Dictionary] = []
	for index in range(distances.size()):
		var enemy: Dictionary = Model.make_enemy(700+index,1,0.0,faction,100)
		enemy.distance = distances[index]
		if not routes.is_empty(): enemy.route_id = model.routes[routes[index]].id
		for letter in str(states[index]): enemy[{"m":"marked_until","l":"loot_until","v":"volatile_until"}[letter]] = 900.0
		enemies.append(enemy)
	model.enemies.assign(enemies);model.elapsed = 5.0
	var view = View.new();view.model = model;root.add_child(view)
	return view

func bar(view: Node2D, index: int) -> Vector2:
	var enemy: Dictionary = view.model.enemies[index]
	return view.enemy_bar_position(enemy,View.project(view.model.enemy_position(enemy)))

func layout(view: Node2D, index: int) -> Dictionary:
	var enemy: Dictionary = view.model.enemies[index]
	return View.badge_layout(bar(view,index),View.enemy_badges(enemy,view.model.elapsed).size(),view.badge_compactness_now(enemy),view.badge_shield_lift(enemy),int(enemy.id) == view.inspected_enemy_id)

func hover(view: Node2D, id: int) -> void:
	view.inspected_enemy_id = id;view.queue_redraw()
	await process_frame
	await process_frame

func verify_wave(faction: int) -> void:
	var view = scene_for(faction,"",[11.65,10.92,10.19,9.46,8.73,8.0],[],["m","l","v","mlv","lv","m"])
	await hover(view,-1)
	check(not view._badge_frame.has_area(),"Sans survol : aucun cadre")
	for index in range(6):
		check(view.badge_compactness_now(view.model.enemies[index]) == 1.0 and not view.badges_hidden(view.model.enemies[index],layout(view,index).rect),"Groupe serré : les états de chaque ennemi restent affichés")
		if index > 0: check(not layout(view,index).row.grow(-1.0).intersects(layout(view,index-1).row),"Groupe serré : aucune rangée ne recouvre la voisine")
	await hover(view,703)
	check(view._badge_frame == layout(view,3).rect and view._badge_frame.size == Vector2(36,14),"Survol : cadre autour des trois états de la cible")
	check(not view.badges_hidden(view.model.enemies[3],layout(view,3).rect),"La cible inspectée garde ses signes")
	var hidden: Array = range(6).filter(func(index): return view.badges_hidden(view.model.enemies[index],layout(view,index).rect))
	for index in range(6):
		if index != 3: check((index in hidden) == view._badge_frame.intersects(layout(view,index).rect),"Seuls les voisins qui touchent le cadre s'effacent")
	check(4 in hidden and not 0 in hidden and not 5 in hidden,"Le voisin immédiat s'efface, les ennemis éloignés restent lisibles (%s)" % [hidden])
	await hover(view,-1)
	check(not view._badge_frame.has_area() and range(6).all(func(index): return not view.badges_hidden(view.model.enemies[index],layout(view,index).rect)),"Fin du survol : tous les signes reviennent")
	view.model.enemies[3].shield = 10.0
	await hover(view,-1)
	check(view.badge_shield_lift(view.model.enemies[3]) == 3.0 and layout(view,3).row.end.y <= bar(view,3).y-4.0,"Seul protégé du groupe : la rangée passe au-dessus de la jauge de bouclier")
	view.alarm_crowd[703] = 20.0 # voisin à 20 px, comme dans une mission au Cor d'alarme
	check(view.badge_shield_lift(view.model.enemies[3]) == 7.0 and layout(view,3).row.end.y <= bar(view,3).y-7.5,"Voisins protégés : la rangée passe au-dessus de l'écu doré")
	check(view.badge_shield_lift(view.model.enemies[0]) == 0.0,"Sans bouclier : la rangée reste contre la barre")
	for enemy in view.model.enemies: enemy.erase("marked_until");enemy.erase("loot_until");enemy.erase("volatile_until")
	await hover(view,703)
	check(not view._badge_frame.has_area(),"Cible inspectée sans état : aucun cadre")
	view.model.enemies.assign([view.model.enemies[3]]);view.model.enemies[0].marked_until = 900.0
	view._badge_blend.clear()
	await hover(view,703)
	check(not view._badge_frame.has_area(),"Cible isolée inspectée : aucun cadre, cercle habituel")
	view.queue_free();await process_frame

## Confluent de la mission 70 : trois voies, deux ennemis par voie.
func verify_core(faction: int) -> void:
	var length: float = Model.Maps.for_id("volcano_core").path_length
	var view = scene_for(faction,"volcano_core",[length*0.3,length*0.3,length*0.3,length*0.3+0.8,length*0.3+0.8,length*0.3+0.8],[0,1,2,0,1,2],["v","mlv","lv","m","mlv","m"])
	for index in range(6):
		await hover(view,700+index)
		check(view._badge_frame.has_area() and view._badge_frame == layout(view,index).rect,"Mission 70 : cadre sur la cible survolée, quelle que soit sa voie")
		var kept: int = range(6).filter(func(other): return not view.badges_hidden(view.model.enemies[other],layout(view,other).rect)).size()
		check(kept >= 3,"Mission 70 : les groupes éloignés restent visibles (%d sur 6)" % kept)
	view.queue_free();await process_frame
