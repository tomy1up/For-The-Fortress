extends "res://tests/talent_parity.gd"
## Les trois arbres de l'Alliance se valent à 51 points : voir `talent_parity.gd`.
func _initialize() -> void: call_deferred("run_checks")
func run_checks() -> void:
	verify(0)
	print("TALENT_PARITY_ALLIANCE_TESTS checks=%d failures=%d" % [checks,failures])
	quit(1 if failures else 0)
