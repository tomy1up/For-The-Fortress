extends "res://tests/talent_parity.gd"
## Les trois arbres de la Horde se valent à 51 points, au début et en fin de campagne : voir `talent_parity.gd` (environ trois minutes).
func _initialize() -> void: call_deferred("run_checks")
func run_checks() -> void:
	verify(1)
	print("TALENT_PARITY_HORDE_TESTS checks=%d failures=%d" % [checks,failures])
	quit(1 if failures else 0)
