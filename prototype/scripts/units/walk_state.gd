extends "state.gd"


func enter() -> void:
	if unit.waypoint < unit.waypoints.size():
		unit.play_action("walk", unit.waypoints[unit.waypoint] - unit.global_position)


func physics_update(delta: float) -> void:
	if delta <= 0 or unit.seek():
		return
	var budget: float = unit.walk_speed * delta
	while unit.waypoint < unit.waypoints.size():
		var goal: Vector2 = unit.waypoints[unit.waypoint]
		var step: Vector2 = goal - unit.global_position
		unit.play_action("walk", step)
		unit.global_position = unit.global_position.move_toward(goal, budget)
		if step.length() > budget:
			return
		budget -= step.length()
		unit.waypoint += 1
	machine.transition(&"Idle")
