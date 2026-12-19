class_name UnitController
extends Node2D

@export var frames: SpriteFrames
@export var faction := 0
@export var waypoints := PackedVector2Array() # World coordinates
@export var walk_speed := 36.0
@export var max_health := 100
@export var damage := 10
@export_range(0, 1000) var impact_frame := 0
@export var speed_multiplier := 1.0:
	set(value):
		speed_multiplier = maxf(0.0, value)
		if is_node_ready():
			sprite.speed_scale = speed_multiplier

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var bar: ProgressBar = $Health
@onready var area: Area2D = $Detection
@onready var machine = $StateMachine

var direction := "se"
var health: int
var waypoint := 0
var target: UnitController


func _ready() -> void:
	health = max_health
	bar.max_value = max_health
	bar.value = health
	if frames:
		sprite.sprite_frames = frames
	sprite.centered = false
	sprite.speed_scale = speed_multiplier
	area.area_entered.connect(_detect)
	machine.start(self, resting_state())


func resting_state() -> StringName:
	return &"Walk" if waypoint < waypoints.size() else &"Idle"


func _detect(other: Area2D) -> void:
	var candidate := other.get_parent() as UnitController
	if not has_target() and candidate and candidate.faction != faction and candidate.health > 0:
		target = candidate


func has_target() -> bool:
	return is_instance_valid(target) and target.health > 0 and not target.is_queued_for_deletion() and area.overlaps_area(target.get_node("Hitbox"))


func seek() -> bool:
	if not has_target():
		target = null
		for other in area.get_overlapping_areas():
			_detect(other)
			if has_target():
				break
	return has_target() and machine.transition(&"Attack")


func play_action(action: String, vector := Vector2.ZERO, restart := false) -> bool:
	if not vector.is_zero_approx():
		direction = ("n" if vector.y < 0 else "s") + ("w" if vector.x < 0 else "e")
	sprite.flip_h = direction.ends_with("w")
	var clip := StringName(action + ("_ne" if direction.begins_with("n") else "_se"))
	var library := sprite.sprite_frames
	if not library or not library.has_animation(clip) or library.get_frame_count(clip) == 0:
		sprite.stop()
		return false
	var size := library.get_frame_texture(clip, 0).get_size()
	sprite.offset = Vector2(-size.x * 0.5, -size.y)
	bar.position = Vector2(-bar.size.x * 0.5, -size.y - bar.size.y - 4)
	if action == "walk" and sprite.is_playing() and sprite.animation != clip and sprite.animation.begins_with("walk_"):
		var previous_count := library.get_frame_count(sprite.animation)
		var next_count := library.get_frame_count(clip)
		var index := sprite.frame
		var progress := sprite.frame_progress
		# Keep the exact pose even when progress is 1.0 at the turn.
		if previous_count != next_count:
			var mapped := (index + progress) * next_count / previous_count
			index = mini(floori(mapped), next_count - 1)
			progress = mapped - index
		sprite.play(clip)
		sprite.set_frame_and_progress(index, progress)
		return true
	if restart:
		sprite.stop()
	if sprite.animation != clip or not sprite.is_playing():
		sprite.play(clip)
	return true


func take_damage(amount: int) -> void:
	if health <= 0 or amount <= 0:
		return
	health = maxi(0, health - amount)
	bar.value = health
	if health == 0:
		machine.transition(&"Death")
