class_name SuperPower
extends RefCounted
## Un super pouvoir instantané, déclenché par une combinaison de lettres.


func get_id() -> String:
	return "base"


func get_title() -> String:
	return "POUVOIR"


func get_description() -> String:
	return ""


func get_color() -> Color:
	return Palette.ORANGE


## Combinaison de 4 lettres à taper.
func get_combo() -> String:
	return ""


## Temps de recharge en secondes.
func get_cooldown() -> float:
	return 6.0


func activate(_player: Player) -> void:
	pass
