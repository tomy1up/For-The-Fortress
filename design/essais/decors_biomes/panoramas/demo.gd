extends SceneTree
const Maps=preload("res://scripts/map_definition.gd")
const Catalogue=preload("res://scripts/campaign_catalogue.gd")
var OUT=ProjectSettings.globalize_path("res://../../qaMondes/")
const Main=preload("res://scripts/main.gd")
const Model=preload("res://scripts/valley_model.gd")
var trial:=GDScript.new()
func _initialize():
	var s=FileAccess.get_file_as_string("res://scripts/valley_view.gd")
	var start=s.find("\tvar relief: bool = _terrain_board.display")
	assert(start>0)
	s=s.left(start)+"\tif tableau: draw_texture(tableau,Vector2.ZERO)\n"+s.substr(s.find("\tvar screen_routes:",start),s.find("\t_draw_road(definition,",start)-s.find("\tvar screen_routes:",start))+s.substr(s.find("\tvar preview: Dictionary = purchase_preview",start))
	s=s.replace("func _draw() -> void:","var tableau: Texture2D\nfunc _draw() -> void:")
	start=s.find("func _stage_board(")
	s=s.left(s.find("\n",start)+1)+s.substr(s.find("\tvar anchor: Vector2 = project(_map_path()[-1])",start))
	s=s.replace("\t\t_draw_entrance_arrow(screen_routes","\t\tif model.active: continue\n\t\t_draw_entrance_arrow(screen_routes")
	trial.source_code=s.replace("\t_draw_fortress_yard(project(_map_path()[-1]))","\tif false: pass")
	if trial.reload()!=OK: quit(1);return
	call_deferred("capture")
func capture():
	var args=OS.get_cmdline_user_args()
	var missions = range(int(args[0]),int(args[1])+1)
	if args.size()>2:
		missions.clear()
		for value in args: missions.append(int(value))
	for n in missions:
		var faction=n%2
		var scene=Main.new()
		scene.map_view.free()
		scene.map_view=trial.new()
		scene.map_view.tableau=ImageTexture.create_from_image(Image.load_from_file(OUT+"plateaux/%d.webp"%n))
		scene.model=Model.new(true, Maps.for_id(Catalogue.definition(n).map_id))
		root.add_child(scene)
		scene.set_process(false)
		scene._choose_faction(faction)
		assert(scene.meta_profile==null)
		scene.model.gold=300
		for i in 3: scene.model.buy([0,1,3][i],3*faction+i)
		scene.model.start()
		for j in 160: scene.model.advance(.04)
		scene._update_interface()
		scene.map_view.queue_redraw()
		for wait in 3: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_webp(OUT+"combat/%d.webp"%n,false,0.92)
		scene.free()
	# Allow the dummy audio driver to release the last combat sound.
	await create_timer(0.5).timeout
	quit()
