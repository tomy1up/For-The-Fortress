extends SceneTree

class Board extends Node2D:
	var views := {}
	var cells := {}
	var direction := "se"

	func _draw():
		for i in 24:
			var view := direction
			var index := i
			if direction == "se" and i >= 14 and i <= 22:
				view = "step"
				index = i - 14
			var a: Array = cells[view][index]
			var scale_factor := 0.71 if view == "step" else 1.0
			var center := 155.0 if direction == "se" else 126.0
			if view == "step":
				center -= 2.0 + 5.0 * index / 8.0
			var top := 16.0 + 2.0 * cos(TAU * (i - 1) / 12.0)
			if view == "step":
				top += 0.5
			if view == "ne":
				top += 1.6 * sin(TAU * (i - 3) / 12.0)
			var pos := Vector2(256 * (i % 6) + center, 256 * (i / 6) + top)
			var box := Rect2(a[0], a[1], a[2], a[3])
			var dst := Rect2(pos - scale_factor*Vector2(a[4],a[5]), box.size*scale_factor)
			draw_texture_rect_region(views[view], dst, box)

func _initialize():
	run.call_deferred()

func run():
	var folder := OS.get_cmdline_user_args()[0]
	root.transparent_bg = true
	root.size = Vector2i(1536,1024)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	RenderingServer.set_default_clear_color(Color.TRANSPARENT)
	var board := Board.new()
	board.cells = JSON.parse_string(FileAccess.get_file_as_string(folder.path_join("cases.json")))
	for view in ["se","ne","step"]:
		board.views[view] = ImageTexture.create_from_image(Image.load_from_file(folder.path_join("source_"+view+".png")))
	root.add_child(board)
	for direction in ["se","ne"]:
		board.direction = direction
		board.queue_redraw()
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(folder.path_join("walk_"+direction+".png"))
	quit()
