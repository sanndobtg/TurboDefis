class_name ShapeIcon
extends Control
## Dessine une forme de Shapes (cercle, étoile, cœur…) en 2D.

var shape_id := "circle":
	set(value):
		shape_id = value
		queue_redraw()
var color := Color.WHITE:
	set(value):
		color = value
		queue_redraw()
var outline_color := Color.TRANSPARENT:
	set(value):
		outline_color = value
		queue_redraw()
var outline_width := 3.0
var shape_rotation := 0.0:
	set(value):
		shape_rotation = value
		queue_redraw()


func _init(p_shape: String = "circle", p_color: Color = Color.WHITE, p_size: float = 32.0) -> void:
	shape_id = p_shape
	color = p_color
	custom_minimum_size = Vector2(p_size, p_size)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var radius := minf(size.x, size.y) * 0.42
	var pts := Shapes.points(shape_id, radius, shape_rotation)
	var center := size * 0.5
	for i in pts.size():
		pts[i] += center
	if pts.size() >= 3:
		draw_colored_polygon(pts, color)
		if outline_color.a > 0.0:
			var closed := pts.duplicate()
			closed.append(pts[0])
			draw_polyline(closed, outline_color, outline_width, true)
