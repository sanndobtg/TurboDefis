class_name TimerRing
extends Control
## Chronomètre circulaire (anneau jaune qui se vide), comme sur la maquette.

var progress := 1.0:
	set(value):
		progress = clampf(value, 0.0, 1.0)
		queue_redraw()
var accent := Palette.BLUE:
	set(value):
		accent = value
		queue_redraw()
var urgent := false:
	set(value):
		urgent = value
		queue_redraw()

var _number: Label
var _unit: Label


func _init() -> void:
	custom_minimum_size = Vector2(124, 124)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var box := UiTheme.vbox(0)
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(box)
	_number = UiTheme.label("07", 46, Color.WHITE, "title")
	_number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_number)
	_unit = UiTheme.label("SEC", 12, Color(1, 1, 1, 0.85), "black", 2)
	_unit.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_unit)


func set_seconds(value: int) -> void:
	_number.text = "%02d" % maxi(value, 0)


func _draw() -> void:
	var c := size * 0.5
	var r := minf(size.x, size.y) * 0.5 - 4.0
	# Ombre « jouet »
	draw_circle(c + Vector2(0, 8), r + 3.0, Palette.SHADOW_STRONG)
	# Halo blanc translucide
	draw_circle(c, r + 3.0, Color(1, 1, 1, 0.35))
	# Fond de l'anneau
	draw_circle(c, r, Color(1, 1, 1, 0.5))
	# Progression
	var ring_color := Palette.CORAL if urgent else Palette.YELLOW
	if progress > 0.001:
		draw_arc(c, r - 8.0, -PI / 2.0, -PI / 2.0 + TAU * progress, 72, ring_color, 16.0, true)
	# Bordure blanche
	draw_arc(c, r, 0.0, TAU, 72, Color.WHITE, 6.0, true)
	# Cœur coloré
	var inner := r - 17.0
	draw_circle(c, inner, accent.darkened(0.15) if urgent else accent)
	draw_arc(c, inner, 0.0, TAU, 64, accent.darkened(0.1), 2.0, true)
