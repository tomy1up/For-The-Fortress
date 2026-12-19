extends Node

const BaseState = preload("state.gd")
const ALLOWED := {
	&"Idle": [&"Walk", &"Attack", &"Death"],
	&"Walk": [&"Idle", &"Attack", &"Death"],
	&"Attack": [&"Idle", &"Walk", &"Death"],
	&"Death": []
}
var current: BaseState
var changing := false


func start(unit: Node, first: StringName) -> void:
	for child in get_children():
		if child is BaseState:
			child.unit = unit
			child.machine = self
	transition(first)


func transition(next: StringName) -> bool:
	if changing or not ALLOWED.has(next):
		return false
	if current and not ALLOWED[current.name].has(next):
		return false
	var state := get_node_or_null(NodePath(next)) as BaseState
	if not state or not state.unit:
		return false
	changing = true
	if current:
		current.exit()
	current = state
	current.enter()
	changing = false
	return true


func _process(delta: float) -> void:
	if current:
		current.update(delta * current.unit.speed_multiplier)


func _physics_process(delta: float) -> void:
	if current:
		current.physics_update(delta * current.unit.speed_multiplier)
