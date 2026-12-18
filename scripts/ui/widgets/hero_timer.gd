class_name HeroTimer
extends Control
## Pastille chrono décorative de l'écran d'accueil (compte de 10 à 0 en boucle).

var _label: Label
var _seconds := 10
var _accum := 0.0


func _init() -> void:
	custom_minimum_size = Vector2(118, 118)
	size = custom_minimum_size
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	rotation = deg_to_rad(6.0)
	pivot_offset = custom_minimum_size * 0.5
	var col := UiTheme.vbox(0)
	col.set_anchors_preset(Control.PRESET_FULL_RECT)
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(col)
	_label = UiTheme.label("10", 44, Color.WHITE, "title")
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(_label)
	var unit := UiTheme.label("SEC", 12, Color.WHITE, "black", 2)
	unit.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(unit)


func _process(delta: float) -> void:
	_accum += delta
	if _accum >= 1.0:
		_accum -= 1.0
		_seconds = 10 if _seconds <= 0 else _seconds - 1
		_label.text = "%02d" % _seconds
		scale = Vector2(1.12, 1.12)
		create_tween().tween_property(self, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _draw() -> void:
	var c := size * 0.5
	var r := minf(size.x, size.y) * 0.5 - 6.0
	draw_circle(c + Vector2(0, 10), r + 6.0, Color(0.12, 0.25, 0.47, 0.2))
	draw_circle(c, r + 6.0, Color.WHITE)
	draw_circle(c, r, Palette.YELLOW)
	draw_circle(c, r - 8.0, Palette.CORAL)
	draw_arc(c, r + 6.0, 0.0, TAU, 64, Color.WHITE, 2.0, true)
