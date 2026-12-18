class_name HighJumpPower
extends SuperPower
## SUPER BOND : un saut très haut.


func get_id() -> String:
	return "super_bond"


func get_title() -> String:
	return "SUPER BOND"


func get_description() -> String:
	return "Saut surpuissant"


func get_color() -> Color:
	return Color("#7be04a")


func get_combo() -> String:
	return "VVBB"


func activate(player: Player) -> void:
	player.velocity.y = Player.JUMP_VELOCITY * 1.7
