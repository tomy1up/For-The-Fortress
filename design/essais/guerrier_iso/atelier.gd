extends SceneTree
const Importer = preload("res://tools/animation_pipeline/godot_importer.gd")
const Template = preload("res://scenes/units/unit_template.tscn")

class Ground extends Node2D:
	var paths = []
	func _draw():
		var font = ThemeDB.fallback_font
		draw_string(font, Vector2(26,35), "Guerrier orc   /   Marche", HORIZONTAL_ALIGNMENT_LEFT, -1, 21, Color("f4dfb2"))
		for i in 2:
			var p = Vector2(184+336*i,228)
			draw_set_transform(p,0,Vector2(1,0.42))
			draw_circle(Vector2.ZERO,62,Color("101c1a"))
			draw_set_transform(Vector2.ZERO)
			draw_string(font,Vector2(p.x-100,67),["Descente","Montée"][i],HORIZONTAL_ALIGNMENT_CENTER,200,15,Color("a7cfc2"))
			draw_string(font,Vector2(22,330+i*124),["×1","×2"][i],HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color("edc57b"))
			draw_polyline(paths[i],Color("0c1917"),38,true)
			draw_polyline(paths[i],Color("837356"),32,true)
			draw_polyline(paths[i],Color("c4aa7d"),26,true)
			draw_polyline(paths[i],Color("d9c198"),2,true)

func _initialize():
	run.call_deferred()

func run():
	var d=OS.get_cmdline_user_args()[0]
	assert(Importer.import_unit("orc_iso"))
	var lib=load("res://assets/units/orc_iso/orc_iso_frames.tres")
	root.size=Vector2i(704,540)
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	RenderingServer.set_default_clear_color(Color("20332f"))
	var west=OS.get_cmdline_user_args().has("west")
	var board=Ground.new()
	root.add_child(board)
	var walkers=[]
	for i in 2:
		var big=AnimatedSprite2D.new()
		big.sprite_frames=lib
		big.position=Vector2(184+336*i,153)
		big.flip_h=west
		big.play(["walk_se","walk_ne"][i])
		board.add_child(big)
		var path=PackedVector2Array()
		for q in [Vector2(99,302),Vector2(217,361),Vector2(335,302),Vector2(453,361),Vector2(571,302),Vector2(631,332)]:
			path.append(q+Vector2(0,124*i))
		if west:
			path.reverse()
		board.paths.append(path)
		var u=Template.instantiate()
		u.frames=lib
		u.position=path[0]
		u.waypoints=path.slice(1)
		u.speed_multiplier=i+1
		u.scale=Vector2.ONE*0.235
		board.add_child(u)
		u.bar.hide()
		walkers.append(u)
	board.queue_redraw()
	var seen={}
	var frozen=[]
	for n in 480:
		if n==240:
			paused=true
			for u in walkers:
				frozen.append([u.position,u.sprite.frame,u.sprite.frame_progress])
			for j in 6:
				await RenderingServer.frame_post_draw
			for i in 2:
				var u=walkers[i]
				assert(frozen[i]==[u.position,u.sprite.frame,u.sprite.frame_progress])
			paused=false
		await RenderingServer.frame_post_draw
		var shot=root.get_texture().get_image()
		shot.save_png(d.path_join(("ouest_%03d.png" if west else "route_%03d.png")%n))
		for u in walkers:
			seen[u.direction]=true
			assert(u.sprite.flip_h==u.direction.ends_with("w"))
	print("Route ",seen)
	for u in walkers:
		for v in [Vector2(-1,-1),Vector2(-1,1)]:
			var before=u.sprite.frame
			u.play_action("walk",v)
			assert(u.sprite.flip_h and u.sprite.frame==before)
			seen[u.direction]=true
	print("QA ",seen, " pause OK ",walkers[0].position,walkers[1].position)
	quit()
