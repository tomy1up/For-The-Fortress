extends SceneTree
class Board extends "res://scripts/valley_view.gd":
	var kind=7
	func _draw():
		for i in 156:
			var e={"id":1,"type":kind,"distance":i/27.0,"hp":100,"max_hp":100,"speed":30.0,"champion":kind==5,"traits":["colossus"]}
			_draw_pillager(Vector2(64+128*(i%12),100+128*floor(i/12.0)),e,0.0)
func _initialize():
	call_deferred("run")
func run():
	var v=SubViewport.new()
	v.size=Vector2i(1536,1664)
	v.transparent_bg=true
	v.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(v)
	var board=Board.new()
	board.model=preload("res://scripts/valley_model.gd").new()
	board.model.start()
	board.model.path_points.assign([Vector2(0,3),Vector2(10,3)])
	v.add_child(board)
	for faction in 2:
		board.model.faction=faction
		for k in [5,7,10,14] if faction==0 else [5,7,10]:
			board.kind=k
			print(k," ",board.enemy_art_id({"type":k},faction))
			board.queue_redraw()
			await process_frame
			await RenderingServer.frame_post_draw
			v.get_texture().get_image().save_webp("res://../dist/qaMondes/grand%d_%d.webp"%[faction,k],true)
	quit()
