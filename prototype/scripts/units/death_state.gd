extends "state.gd"


func enter() -> void:
	unit.bar.hide()
	unit.area.set_deferred("monitoring", false)
	for shape in [unit.get_node("Detection/Shape"), unit.get_node("Hitbox/Shape")]:
		shape.set_deferred("disabled", true)
	if unit.play_action("death", Vector2.ZERO, true):
		unit.sprite.animation_finished.connect(unit.queue_free, CONNECT_ONE_SHOT)
	else:
		unit.queue_free()
