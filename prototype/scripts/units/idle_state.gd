extends "state.gd"


func enter() -> void:
	unit.play_action("idle")


func physics_update(delta: float) -> void:
	if delta > 0 and not unit.seek() and unit.resting_state() == &"Walk":
		machine.transition(&"Walk")
