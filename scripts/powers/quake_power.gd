class_name QuakePower
extends SuperPower
## SÉISME : repousse les joueurs proches.

const RADIUS := 4.0


func get_id() -> String:
	return "seisme"


func get_title() -> String:
	return "SÉISME"


func get_description() -> String:
	return "Repousse les joueurs proches"


func get_color() -> Color:
	return Color("#b07a3a")


func get_combo() -> String:
	return "CXCX"


func activate(player: Player) -> void:
	for node in player.get_tree().get_nodes_in_group("players"):
		var other := node as Player
		if other == null or other == player or other.is_ghost:
			continue
		var offset := other.global_position - player.global_position
		if offset.length() > RADIUS:
			continue
		offset.y = 0.0
		other.knockback(offset.normalized(), 8.0, 3.0, 0.4)
