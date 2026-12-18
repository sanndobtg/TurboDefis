class_name FreezePower
extends SuperPower
## GEL : immobilise les joueurs proches.

const RADIUS := 5.0


func get_id() -> String:
	return "gel"


func get_title() -> String:
	return "GEL"


func get_description() -> String:
	return "Immobilise les joueurs proches"


func get_color() -> Color:
	return Color("#36b6e0")


func get_combo() -> String:
	return "GFGF"


func activate(player: Player) -> void:
	for node in player.get_tree().get_nodes_in_group("players"):
		var other := node as Player
		if other == null or other == player or other.is_ghost:
			continue
		var offset := other.global_position - player.global_position
		if offset.length() > RADIUS:
			continue
		offset.y = 0.0
		other.knockback(offset.normalized(), 0.0, 0.0, 1.2)
