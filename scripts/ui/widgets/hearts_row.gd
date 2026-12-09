class_name HeartsRow
extends Control
## Petite rangée de cœurs pour afficher les vies.

var lives := 3:
	set(value):
		lives = value
		queue_redraw()
var max_lives := 3:
	set(value):
		max_lives = value
		custom_minimum_size = Vector2(maxi(value, 1) * 15.0, 14.0)
		queue_redraw()
var color := Palette.CORAL


func _init() -> void:
	custom_minimum_size = Vector2(45, 14)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	for i in max_lives:
		var pts := Shapes.points("heart", 6.0)
		var center := Vector2(7.0 + i * 15.0, size.y * 0.5)
		for k in pts.size():
			pts[k] += center
		var c := color if i < lives else Color(0.75, 0.8, 0.88, 0.55)
		draw_colored_polygon(pts, c)
