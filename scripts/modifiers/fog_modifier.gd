class_name FogModifier
extends Modifier
## BROUILLARD : un épais brouillard envahit l'arène.


func get_id() -> String:
	return "brouillard"


func get_title() -> String:
	return "BROUILLARD"


func get_description() -> String:
	return "On n'y voit rien !"


func get_color() -> Color:
	return Color("#7b8aa8")


func apply(_players: Array[Player], arena: Arena, _camera: CameraRig) -> void:
	arena.set_fog(true)


func remove(_players: Array[Player], arena: Arena, _camera: CameraRig) -> void:
	arena.set_fog(false)
