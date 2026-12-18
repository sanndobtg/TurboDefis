class_name WindModifier
extends Modifier
## TEMPÊTE : un vent violent pousse tout le monde dans la même direction.

var _direction := Vector3.RIGHT


func get_id() -> String:
	return "tempete"


func get_title() -> String:
	return "TEMPÊTE"


func get_description() -> String:
	return "Le vent te pousse !"


func get_color() -> Color:
	return Color("#5aa9e6")


func apply(players: Array[Player], _arena: Arena, _camera: CameraRig) -> void:
	var angle := randf() * TAU
	_direction = Vector3(cos(angle), 0.0, sin(angle))
	for p in players:
		p.tuning.wind += _direction * 9.0
