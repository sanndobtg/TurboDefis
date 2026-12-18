class_name MirrorModifier
extends Modifier
## MIROIR : les commandes sont inversées.


func get_id() -> String:
	return "miroir"


func get_title() -> String:
	return "MIROIR"


func get_description() -> String:
	return "Commandes inversées !"


func get_color() -> Color:
	return Palette.GREEN


func apply(players: Array[Player], _arena: Arena, _camera: CameraRig) -> void:
	for p in players:
		p.tuning.invert = not p.tuning.invert
