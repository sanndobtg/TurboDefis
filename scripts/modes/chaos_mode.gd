class_name ChaosMode
extends SurvivalMode
## « CHAOS » — Les règles de Dernier en jeu, mais chaque défi reçoit un
## modificateur extrême (parfois deux à la fois !).


func get_id() -> String:
	return "chaos"


func get_title() -> String:
	return "CHAOS"


func modifier_count(rng: RandomNumberGenerator) -> int:
	return 2 if rng.randf() < 0.3 else 1
