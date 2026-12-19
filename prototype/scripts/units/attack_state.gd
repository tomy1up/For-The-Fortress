extends "state.gd"


var struck := false
var playing := false


func enter() -> void:
	struck = false
	playing = unit.play_action("attack", unit.target.global_position - unit.global_position, true)
	if playing:
		unit.sprite.frame_changed.connect(_impact)
		unit.sprite.animation_finished.connect(_finish)
		_impact()


func _impact() -> void:
	if struck or unit.sprite.frame < unit.impact_frame:
		return
	struck = true
	if unit.has_target():
		unit.target.take_damage(unit.damage)


func physics_update(delta: float) -> void:
	if delta > 0 and (not playing or not unit.has_target()):
		_finish()


func _finish() -> void:
	machine.transition(unit.resting_state())


func exit() -> void:
	if playing:
		unit.sprite.frame_changed.disconnect(_impact)
		unit.sprite.animation_finished.disconnect(_finish)
	playing = false
