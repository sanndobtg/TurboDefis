class_name IceModifier
extends Modifier
## PATINOIRE : le sol devient glissant, impossible de s'arrêter net.


func get_id() -> String:
	return "patinoire"


func get_title() -> String:
	return "PATINOIRE"


func get_description() -> String:
	return "Ça glisse !"


func get_color() -> Color:
	return Color("#36b6e0")


func apply(players: Array[Player], arena: Arena, _camera: CameraRig) -> void:
	for p in players:
		p.tuning.accel_mult *= 0.2
	arena.set_ice(true)


func remove(_players: Array[Player], arena: Arena, _camera: CameraRig) -> void:
	arena.set_ice(false)
