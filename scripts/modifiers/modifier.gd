class_name Modifier
extends RefCounted
## Un modificateur change les règles pendant un défi (gravité, vitesse…).
## Il est appliqué après la remise à zéro des joueurs et retiré à la fin du défi.


func get_id() -> String:
	return "base"


func get_title() -> String:
	return "MODIFICATEUR"


func get_description() -> String:
	return ""


func get_color() -> Color:
	return Palette.ORANGE


func apply(_players: Array[Player], _arena: Arena, _camera: CameraRig) -> void:
	pass


func remove(_players: Array[Player], _arena: Arena, _camera: CameraRig) -> void:
	pass
