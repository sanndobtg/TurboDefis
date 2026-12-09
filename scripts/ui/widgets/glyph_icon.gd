class_name GlyphIcon
extends Control
## Petites icônes vectorielles dessinées en code (pause, lecture, son, cible…),
## équivalent du composant <Icon> de la maquette React.

var glyph := "play":
	set(value):
		glyph = value
		queue_redraw()
var color := Color.WHITE:
	set(value):
		color = value
		queue_redraw()
var muted := false:
	set(value):
		muted = value
		queue_redraw()


func _init(p_glyph: String = "play", p_color: Color = Color.WHITE, p_size: float = 22.0) -> void:
	glyph = p_glyph
	color = p_color
	custom_minimum_size = Vector2(p_size, p_size)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var s := minf(size.x, size.y) / 24.0
	var o := (size - Vector2(24, 24) * s) * 0.5
	match glyph:
		"pause":
			draw_style_box(UiTheme.box(color, int(2 * s)), Rect2(o + Vector2(6, 5) * s, Vector2(3.5, 14) * s))
			draw_style_box(UiTheme.box(color, int(2 * s)), Rect2(o + Vector2(14.5, 5) * s, Vector2(3.5, 14) * s))
		"play":
			draw_colored_polygon(_pts([Vector2(8, 5), Vector2(19, 12), Vector2(8, 19)], s, o), color)
		"next":
			draw_colored_polygon(_pts([Vector2(7, 6), Vector2(14, 12), Vector2(7, 18)], s, o), color)
			draw_style_box(UiTheme.box(color, int(1 * s)), Rect2(o + Vector2(16, 6) * s, Vector2(2.2, 12) * s))
		"sound":
			draw_colored_polygon(_pts([Vector2(4, 10), Vector2(8, 10), Vector2(13, 6), Vector2(13, 18), Vector2(8, 14), Vector2(4, 14)], s, o), color)
			if muted:
				draw_line(o + Vector2(15, 9) * s, o + Vector2(21, 15) * s, Palette.CORAL, 2.4 * s, true)
				draw_line(o + Vector2(21, 9) * s, o + Vector2(15, 15) * s, Palette.CORAL, 2.4 * s, true)
			else:
				draw_arc(o + Vector2(13, 12) * s, 4.0 * s, -0.9, 0.9, 12, color, 1.9 * s, true)
				draw_arc(o + Vector2(13, 12) * s, 7.5 * s, -0.95, 0.95, 16, color, 1.9 * s, true)
		"target":
			var c := o + Vector2(12, 12) * s
			draw_arc(c, 7.0 * s, 0.0, TAU, 32, color, 1.9 * s, true)
			draw_circle(c, 2.6 * s, color)
			for d in [Vector2(0, -1), Vector2(1, 0), Vector2(0, 1), Vector2(-1, 0)]:
				var dir: Vector2 = d
				draw_line(c + dir * 8.0 * s, c + dir * 11.0 * s, color, 1.9 * s, true)
		"dot":
			var c2 := size * 0.5
			var r := minf(size.x, size.y) * 0.5
			draw_circle(c2, r, Color.WHITE)
			draw_circle(c2, r - 2.0, color)
		"crown":
			draw_colored_polygon(_pts([Vector2(3, 18), Vector2(4, 7), Vector2(9, 12), Vector2(12, 4), Vector2(15, 12), Vector2(20, 7), Vector2(21, 18)], s, o), color)
		"check":
			draw_polyline(_pts([Vector2(5, 12), Vector2(10, 17), Vector2(19, 7)], s, o), color, 3.2 * s, true)
		"cross":
			draw_line(o + Vector2(6, 6) * s, o + Vector2(18, 18) * s, color, 3.2 * s, true)
			draw_line(o + Vector2(18, 6) * s, o + Vector2(6, 18) * s, color, 3.2 * s, true)
		"gear":
			var cg := o + Vector2(12, 12) * s
			for i in 8:
				var a := TAU * float(i) / 8.0
				var dir2 := Vector2(cos(a), sin(a))
				draw_line(cg + dir2 * 6.0 * s, cg + dir2 * 10.0 * s, color, 3.4 * s, true)
			draw_arc(cg, 5.5 * s, 0.0, TAU, 24, color, 3.2 * s, true)
		"back":
			draw_polyline(_pts([Vector2(14, 5), Vector2(7, 12), Vector2(14, 19)], s, o), color, 3.2 * s, true)


func _pts(points: Array, s: float, o: Vector2) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in points:
		var v: Vector2 = p
		out.append(o + v * s)
	return out
