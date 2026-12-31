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
	if OS.get_environment("FTF_PASSAGES") == "1":
		s=s.replace("func _stage_board(definition: Dictionary) -> void:", """
var passages = []
var walker: Texture2D
var step_x := -26
func _stage_board(definition: Dictionary) -> void:
	for gate in passages:
		_at(gate.y+step_x*0.5,STAGE_UNIT,"enemy",_test_passage.bind(gate))
""")
		# The original route starts after the painted approach. Keep the
		# badge over its own opening, clear of the neighbour's silhouette.
		var old_origin="project(model.routes[index].path_points[0])+Vector2(-width/2.0,-76.0-ENTRY_LABEL_HEIGHT)"
		assert(s.contains(old_origin))
		s=s.replace(old_origin,"Vector2(passages[index].x-width/2.0,passages[index].y-104.0) if index<passages.size() else "+old_origin)
		s+="""
func _test_passage(g: Dictionary):
	var dx=mini(step_x,int(g.d)+40)
	var foot=Vector2(g.x+dx,g.y+dx*0.5)
	var frame=dx+29
	var color=Color.WHITE * (0.06+0.94*clampf((step_x+10)/34.0,0,1))
	color.a=clampf((step_x+26)/22.0,0,1)
	var source=Vector2(128*(frame%12),128*floor(frame/12.0))
	var pos=foot-Vector2(64,100)
	var exit=smoothstep(-1.0,21.0,float(dx))
	if g.ceiling < 51:
		# Low beams hide the head until it clears the opening.
		exit=smoothstep(-6.0,12.0,float(dx))
		color.a*=smoothstep(-11.0,5.0,float(dx))
	var rise=lerpf(g.ceiling,maxf(g.ceiling,84.0),exit)
	var upper=maxf(0.0,g.y-rise-pos.y)
	# Follow the near bank in screen coordinates, without stretching the sprite.
	for row in range(-6,7):
		var radius=21.0*sqrt(1.0-pow(row/6.5,2))
		var start_x=maxf(foot.x-radius,_front_x(g.front,foot.y+row))
		if start_x<foot.x+radius:
			draw_rect(Rect2(start_x,foot.y+row,foot.x+radius-start_x,1),Color(0,0,0,0.28*color.a))
	for row in range(ceili(upper),128):
		var offset=maxf(0.0,ceil(_front_x(g.front,pos.y+row+0.5)-pos.x))
		if offset<128:
			var strip=Rect2(Vector2(offset,row),Vector2(128-offset,1))
			var tint=color
			tint.a*=smoothstep(upper,upper+6.0,row+0.5)
			draw_texture_rect_region(walker,Rect2(pos+strip.position,strip.size),Rect2(source+strip.position,strip.size),tint)

func _front_x(points:Array,y:float)->float:
	for i in range(1,points.size()):
		var a=points[i-1]
		var b=points[i]
		if y<=b[1]:
			return lerpf(a[0],b[0],clampf(inverse_lerp(a[1],b[1],y),0,1))
	return points[-1][0]
"""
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
		if OS.get_environment("FTF_PASSAGES") == "1":
			scene.model.enemies.clear()
			scene.model.shots.clear()
			var view=scene.map_view
			view.passages=JSON.parse_string(FileAccess.get_file_as_string(OUT+"occultation.json"))[n-1]
			scene._update_interface()
			var length=0
			for gate in view.passages:
				length=maxi(length,mini(131,67+int(gate.d)))
			assert(length<=132)
			for kind in [5,14]:
				var sheets=[]
				for gate in view.passages:
					sheets.append(Image.create(216*12,168*ceili(length/12.0),false,Image.FORMAT_RGB8))
				view.walker=ImageTexture.create_from_image(Image.load_from_file(OUT+"grand0_%d.webp"%kind))
				for step in range(-26, length-26):
					view.step_x=step
					view.queue_redraw()
					await process_frame
					await RenderingServer.frame_post_draw
					var capture_image=root.get_texture().get_image()
					capture_image.convert(Image.FORMAT_RGB8)
					var f=step+26
					if f==0 and kind==5:
						capture_image.save_webp(OUT+"passages/%d.webp"%n,false,0.96)
					for j in view.passages.size():
						var g=view.passages[j]
						var zone=Rect2i(int(g.x)-68,int(g.y)-92,216,168)
						sheets[j].blit_rect(capture_image,zone,Vector2i((f%12)*216,floori(f/12.0)*168))
				for j in sheets.size():
					assert(sheets[j].save_webp(OUT+"passages/%d_%d_gate%d.webp"%[n,kind,j],false,0.94)==OK)
			scene.free()
			continue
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
