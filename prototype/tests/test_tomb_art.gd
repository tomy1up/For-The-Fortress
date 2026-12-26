extends SceneTree
## Mort en pierre tombale (décision du porteur, 26 décembre 2026) : images livrées, mouvement, repli, exceptions, et dessin de tous les ennemis. Rendu seulement.
const Model = preload("res://scripts/valley_model.gd")
const View = preload("res://scripts/valley_view.gd")
const Tomb = preload("res://scripts/tomb_art.gd")
const Catalogue = preload("res://scripts/enemy_catalogue.gd")
const Library = preload("res://scripts/animation_library.gd")
var checks: int = 0
var failures: int = 0
func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok: failures += 1;push_error(message)
func _initialize() -> void: call_deferred("run_checks")

func run_checks() -> void:
	var ids: Array[String] = []
	for faction in [0,1]:
		for profile in range(19):
			var id: String = Catalogue.for_profile(profile,faction).id
			if id not in ids: ids.append(id)
	check(ids.size() == 25,"25 ennemis connus")
	# Images livrées : un nom d'ennemi (ou la butte), 256 × 256, appui et encombrement de la commande (design/Tombes_ennemis.md).
	var delivered: int = 0
	for file in DirAccess.get_files_at(Tomb.ROOT):
		if not file.ends_with(".png"): continue
		var name: String = file.trim_suffix(".png")
		var image := Image.load_from_file(ProjectSettings.globalize_path(Tomb.ROOT+file))
		check((name == Tomb.MOUND or name in ids) and image.get_size() == Vector2i(256,256) and Tomb.texture(name) != null,"%s : nom et taille" % file)
		check(FileAccess.get_file_as_string(Tomb.ROOT+file+".import").contains("mipmaps/generate=true"),"%s : importée sans versions réduites, elle scintillerait à taille de jeu" % file)
		var used: Rect2i = image.get_used_rect()
		if name == Tomb.MOUND:
			check(used.position.y < 208 and used.end.y > 212 and used.end.y <= 230 and absf(used.get_center().x-128.0) <= 8.0,"Butte : elle couvre le bas de la pierre (%s)" % used)
			continue
		delivered += 1
		check(used.end.y >= 208 and used.end.y <= 213 and used.size.x <= 124 and used.size.y <= 109 and absf(used.get_center().x-128.0) <= 20.0,"%s : appui en (128, 208), 120 × 105 px au plus (%s)" % [file,used])
	for id in ids: check(Tomb.ready(id) == (id != "enemy.neutral.magma_golem"),"%s : une tombe pour chaque ennemi, sauf le Golem de magma, qui éclate (décisions du porteur, 26 décembre 2026)" % id)
	check(delivered == 24,"24 tombes livrées")
	# Mouvement : continu, l'ennemi a disparu avant la fin du nuage, la tombe tient debout au milieu, tout est rentré à la fin.
	var last: Dictionary = Tomb.stone(Tomb.RISE)
	check(not Tomb.stone(Tomb.RISE-0.001).visible and last.visible and Vector2(last.stretch).y < 0.2,"La tombe sort du sol à 0,10 s")
	for step in range(1,141):
		var age: float = Tomb.RISE+step*0.005
		var now: Dictionary = Tomb.stone(age)
		check(absf(Vector2(now.stretch).y-Vector2(last.stretch).y) < 0.09 and absf(float(now.tilt)-float(last.tilt)) < 1.0 and float(now.sunk) >= float(last.sunk) and float(now.sunk)-float(last.sunk) < 8.0,"Mouvement continu à %.3f s" % age)
		last = now
	var standing: Dictionary = Tomb.stone(0.5)
	check(standing.stretch == Vector2.ONE and standing.tilt == 0.0 and standing.sunk == 0.0 and Tomb.mound(0.5).alpha == 1.0,"Tombe immobile et entière à 0,5 s")
	check(Tomb.stone(0.75).sunk > 110.0 and Tomb.mound(Tomb.DURATION).alpha == 0.0 and Tomb.shadow(Tomb.DURATION) == 0.0 and Tomb.shadow(0.0) < 1.0,"Tout est rentré à 0,8 s, sans anneau d'inspection")
	check(Tomb.crush(0.0) == Vector2.ONE and Tomb.crush(0.045).y > 1.0 and Tomb.crush(Tomb.CRUSHED).y < 0.3,"L'ennemi sursaute puis s'écrase")
	check(Tomb.crush(Tomb.CRUSHED).x < 0.4 and Vector2(Tomb.stone(Tomb.RISE+0.03).stretch).x < 0.6,"L'ennemi est aspiré dans le nuage, la tombe en sort étroite : rien ne dépasse")
	check(Tomb.size_for(0.55) == Tomb.SCALES.x and Tomb.size_for(1.0) == 1.0 and Tomb.size_for(1.7) == Tomb.SCALES.y,"Taille bornée")
	var dust: Dictionary = Library.spec_for(Tomb.DUST_ID)
	check(not dust.is_empty() and Tomb.DUST_AT+float(dust.animations.death.duration) < Tomb.SINK and Tomb.LAST_DUST.x+float(dust.animations.death.duration)/Tomb.LAST_DUST.z < Tomb.DURATION,"Poussière : le premier nuage s'efface avant que la tombe parte, le second avant la fin")
	check(is_equal_approx(View.elimination_window(),maxf(Tomb.DURATION,Library.death_window())),"Une élimination reste dessinée assez longtemps")
	# Repli et exception, avec des images fictives.
	var m = Model.new(true,Model.Maps.for_id("garrison_hall"))
	m.select_faction(0)
	var view := View.new();view.model = m;root.add_child(view)
	check(view.has_tomb(1),"Guerrier orc : tombe")
	var kept: Dictionary = Tomb._textures.duplicate()
	Tomb._textures["enemy.neutral.wolf"] = null
	check(not view.has_tomb(0),"Sans image : la mort d'avant")
	var blank: ImageTexture = ImageTexture.create_from_image(Image.create(256,256,false,Image.FORMAT_RGBA8))
	for id in ids: Tomb._textures[id] = blank
	check(not view.has_tomb(Model.Attackers.GOLEM) and view.has_tomb(0) and view.has_tomb(7),"Le Golem éclate toujours, même avec une image ; loup et boss ont leur tombe")
	Tomb._textures[Tomb.MOUND] = null
	check(not view.has_tomb(1),"Sans la butte : la mort d'avant")
	Tomb._textures[Tomb.MOUND] = kept[Tomb.MOUND]
	# Dessin de chaque ennemi, dans les deux factions, avant l'arrivée du projectile et à chaque étape.
	for faction in [0,1]:
		m.select_faction(faction)
		m.phase = "combat";m.elapsed = 10.0
		for age in [-0.1,0.02,0.09,0.12,0.2,0.5,0.7,0.79]:
			m.elimination_events.clear()
			for type in range(19):
				m.elimination_events.append({"time":10.0-maxf(age,0.0),"enemy_id":100+type,"type":type,"point":Vector2(1+0.3*type,2),"distance":3.0+0.2*type,"route_id":str(m.routes[0].id) if not m.routes.is_empty() else "","source_type":15 if age < 0.0 else -1,"component":"direct"})
			var before: String = JSON.stringify([m.gold,m.fortress_hp,m.enemies,m.elimination_events])
			view.queue_redraw()
			await process_frame
			check(JSON.stringify([m.gold,m.fortress_hp,m.enemies,m.elimination_events]) == before and view._ghost_alpha == 1.0 and view._ghost_squash == 1.0 and view._ghost_stretch == 1.0,"Faction %d, %.2f s : dessiner ne change rien au combat" % [faction,age])
			check(view.recent_eliminations(View.elimination_window()).size() == 19,"Faction %d, %.2f s : les 19 éliminations sont dessinées" % [faction,age])
	# Taupe tuée sous terre : jamais dessinée hors du sol, même avant l'arrivée du projectile.
	m.elimination_events.clear()
	var route: String = str(m.routes[0].id) if not m.routes.is_empty() else ""
	var length: float = m.enemy_route_length({"route_id":route})
	var below: float = -1.0
	for step in range(1,200):
		if m.enemy_underground({"type":Model.Attackers.MOLE,"distance":length*step/200.0,"route_id":route}): below = length*step/200.0;break
	check(below > 0.0,"La Taupe passe sous terre")
	for underground in [true,false]:
		m.elimination_events.clear()
		m.elimination_events.append({"time":10.0,"enemy_id":300,"type":Model.Attackers.MOLE,"point":m.position_at(below),"distance":below if underground else 0.01,"route_id":route,"source_type":-1,"component":"direct"})
		var staged: Array[Dictionary] = view.recent_eliminations(View.elimination_window())
		staged[0].age = -0.05
		view._stage.clear()
		view._stage_eliminations(staged)
		check(view.crushed_in_view({"type":Model.Attackers.MOLE,"distance":below if underground else 0.01,"route_id":route},0.05) != underground,"Taupe %s, touchée : %s" % ["sous terre" if underground else "au sol","elle ne ressort pas" if underground else "elle s'écrase"])
		check(view._stage.is_empty() == underground,"Taupe %s, projectile en vol : %s" % ["sous terre" if underground else "au sol","rien à dessiner" if underground else "encore dessinée"])
	view.free()
	Tomb._textures = kept
	print("TOMB_ART_TESTS checks=%d failures=%d" % [checks,failures]);quit(0 if failures == 0 else 1)
