class_name BrandMark
extends Control
## Logo TurboDéfis : un carré arrondi incliné avec trois barres d'égaliseur.

var background := Palette.BLUE
var lip := Palette.BLUE_DARK
var bar_colors: Array[Color] = [Color.WHITE, Palette.YELLOW, Color.WHITE]


func _init(p_size: float = 40.0) -> void:
	custom_minimum_size = Vector2(p_size, p_size)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	rotation = deg_to_rad(-5.0)
	resized.connect(func() -> void: pivot_offset = size * 0.5)


func _draw() -> void:
	var s := minf(size.x, size.y)
	var bg := UiTheme.box(background, int(s * 0.3), 0, Color.WHITE, int(s * 0.1), lip)
	draw_style_box(bg, Rect2(Vector2.ZERO, Vector2(s, s)))
	var heights := [0.32, 0.6, 0.45]
	var bar_w := s * 0.15
	var gap := s * 0.08
	var total := bar_w * 3.0 + gap * 2.0
	var x := (s - total) * 0.5
	var bottom := s * 0.78
	for i in 3:
		var h: float = s * float(heights[i])
		var bar := UiTheme.box(bar_colors[i], int(bar_w * 0.5))
		draw_style_box(bar, Rect2(Vector2(x, bottom - h), Vector2(bar_w, h)))
		x += bar_w + gap
