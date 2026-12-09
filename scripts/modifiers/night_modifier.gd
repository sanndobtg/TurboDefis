class_name NightModifier
extends Modifier
## NUIT NOIRE : la lumière s'éteint, seuls les repères lumineux restent visibles.


func get_id() -> String:
	return "nuit"


func get_title() -> String:
	return "NUIT NOIRE"


func get_description() -> String:
	return "Lumières éteintes !"


func get_color() -> Color:
	return Palette.NAVY


func apply(_players: Array[Player], arena: Arena, _camera: CameraRig) -> void:
	arena.set_night(true)


func remove(_players: Array[Player], arena: Arena, _camera: CameraRig) -> void:
	arena.set_night(false)
