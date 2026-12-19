extends SceneTree

class Board extends Node2D:
	var views := {}
	var cells := {}
	var direction := "se"

	func _draw():
		for i in 30:
			var entry: Array = cells["poses"][direction][i]
			var view: String = entry[0]
			var a: Array = cells[view][entry[1]]
			var scale_factor: float = entry[2]
			var top: float = entry[4]
			var pos := Vector2(256 * (i % 6) + entry[3], 256 * (i / 6) + top)
			var corner := Vector2(a[7]-3, a[5]-3)
			var box := Rect2(Vector2(a[0], a[1])+corner, Vector2(a[8]-a[7]+7, a[6]-a[5]+7))
			var dst := Rect2(pos-scale_factor*(Vector2(a[4],a[5])-corner),box.size*scale_factor)
			draw_texture_rect_region(views[view], dst, box)

func _initialize():
	run.call_deferred()

func run():
	var folder := OS.get_cmdline_user_args()[0]
	root.transparent_bg = true
	root.size = Vector2i(1536,1280)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	RenderingServer.set_default_clear_color(Color.TRANSPARENT)
	var board := Board.new()
	board.cells = JSON.parse_string(FileAccess.get_file_as_string(folder.path_join("cases30.json")))
	for view in ["se","ne","step","heel","lift"]:
		board.views[view] = ImageTexture.create_from_image(Image.load_from_file(folder.path_join("source_"+view+".png")))
	root.add_child(board)
	for direction in ["se","ne"]:
		board.direction = direction
		board.queue_redraw()
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(folder.path_join("cycle30_"+direction+".png"))
	quit()
