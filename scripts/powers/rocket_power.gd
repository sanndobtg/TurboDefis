class_name RocketPower
extends SuperPower
## FUSÉE : ruée vers l'avant.


func get_id() -> String:
	return "fusee"


func get_title() -> String:
	return "FUSÉE"


func get_description() -> String:
	return "Ruée vers l'avant"


func get_color() -> Color:
	return Color("#ff6a3d")


func get_combo() -> String:
	return "FFGG"


func activate(player: Player) -> void:
	var dash := player.forward() * 22.0
	player.velocity = Vector3(dash.x, maxf(player.velocity.y, 2.0), dash.z)
