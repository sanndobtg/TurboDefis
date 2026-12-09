class_name TurboModifier
extends Modifier
## TURBO : tout le monde court beaucoup plus vite.


func get_id() -> String:
	return "turbo"


func get_title() -> String:
	return "TURBO"


func get_description() -> String:
	return "Vitesse ×1,5 !"


func get_color() -> Color:
	return Palette.CORAL


func apply(players: Array[Player], _arena: Arena, camera: CameraRig) -> void:
	for p in players:
		p.tuning.speed_mult *= 1.5
		p.tuning.accel_mult *= 1.4
	camera.fov_offset = 7.0


func remove(_players: Array[Player], _arena: Arena, camera: CameraRig) -> void:
	camera.fov_offset = 0.0
