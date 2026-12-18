class_name LowGravityModifier
extends Modifier
## GRAVITÉ LUNAIRE : sauts géants et chutes au ralenti.


func get_id() -> String:
	return "lunaire"


func get_title() -> String:
	return "GRAVITÉ LUNAIRE"


func get_description() -> String:
	return "Sauts géants !"


func get_color() -> Color:
	return Palette.PURPLE


func apply(players: Array[Player], _arena: Arena, _camera: CameraRig) -> void:
	for p in players:
		p.tuning.gravity_mult *= 0.42
		p.tuning.jump_mult *= 0.82
