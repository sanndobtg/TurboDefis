class_name PromptPanel
extends PanelContainer
## Consigne visuelle affichée sous le chrono, envoyée par l'épreuve.
## Formats acceptés (dictionnaire « spec ») :
##   {type: "shape",    shape, color, caption, progress?}
##   {type: "color",    color, shape, caption}
##   {type: "hidden",   caption}
##   {type: "light",    state: "red"/"yellow"/"green", caption}
##   {type: "sequence", colors: [Color...], caption}
##   {type: "counter",  caption, value}
##   {type: "text",     caption, color?}

var _row: HBoxContainer
var _icon_holder: HBoxContainer
var _caption: Label
var _value: Label
var _bar_bg: Panel
var _bar_fill: Panel
var _current_type := ""
var _lights: Array[ShapeIcon] = []
var _icon: ShapeIcon
var _question: Label


func _init() -> void:
	add_theme_stylebox_override("panel", UiTheme.box(Color(1, 1, 1, 0.94), 20, 4, Color.WHITE, 6, Palette.SHADOW, 18, 10))
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var col := UiTheme.vbox(6)
	add_child(col)
	_row = UiTheme.hbox(14)
	_row.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_child(_row)
	_icon_holder = UiTheme.hbox(8)
	_row.add_child(_icon_holder)
	_caption = UiTheme.label("", 22, Palette.INK, "black", 1)
	_caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_row.add_child(_caption)
	_value = UiTheme.label("", 30, Palette.BLUE, "title")
	_row.add_child(_value)
	_bar_bg = Panel.new()
	_bar_bg.custom_minimum_size = Vector2(0, 10)
	_bar_bg.add_theme_stylebox_override("panel", UiTheme.box(Palette.LINE, 6))
	_bar_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(_bar_bg)
	_bar_fill = Panel.new()
	_bar_fill.add_theme_stylebox_override("panel", UiTheme.box(Palette.BLUE, 6))
	_bar_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bar_bg.add_child(_bar_fill)
	visible = false


func show_spec(spec: Dictionary) -> void:
	if spec.is_empty():
		visible = false
		_current_type = ""
		return
	visible = true
	var kind := str(spec.get("type", "text"))
	if kind != _current_type:
		_rebuild_icons(kind, spec)
		_current_type = kind
		pivot_offset = size * 0.5
		scale = Vector2(0.85, 0.85)
		create_tween().tween_property(self, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_caption.text = str(spec.get("caption", ""))
	_caption.add_theme_color_override("font_color", spec.get("color", Palette.INK) if kind == "text" else Palette.INK)
	_value.text = str(spec.get("value", ""))
	_value.visible = _value.text != ""

	match kind:
		"shape", "color":
			if _icon:
				_icon.shape_id = str(spec.get("shape", "circle"))
				_icon.color = spec.get("color", Palette.BLUE)
		"light":
			var state := str(spec.get("state", "red"))
			var on: int = int({"red": 0, "yellow": 1, "green": 2}.get(state, 0))
			var colors := [Color("#ff3b4e"), Color("#ffcf2e"), Color("#35d14a")]
			for i in _lights.size():
				var c: Color = colors[i]
				_lights[i].color = c if i == on else Color(0.82, 0.86, 0.92)
		"sequence":
			var cols: Array = spec.get("colors", [])
			if _icon_holder.get_child_count() != cols.size():
				_rebuild_icons(kind, spec)
			for i in mini(cols.size(), _icon_holder.get_child_count()):
				var dot := _icon_holder.get_child(i) as ShapeIcon
				if dot:
					dot.color = cols[i]

	var has_progress := spec.has("progress")
	_bar_bg.visible = has_progress
	if has_progress:
		var progress := clampf(float(spec["progress"]), 0.0, 1.0)
		_bar_fill.size = Vector2(_bar_bg.size.x * progress, _bar_bg.size.y)
		var fill_color: Color = spec.get("color", Palette.BLUE)
		(_bar_fill.get_theme_stylebox("panel") as StyleBoxFlat).bg_color = fill_color


func _rebuild_icons(kind: String, spec: Dictionary) -> void:
	for child in _icon_holder.get_children():
		_icon_holder.remove_child(child)
		child.queue_free()
	_lights.clear()
	_icon = null
	_question = null
	match kind:
		"shape", "color":
			_icon = ShapeIcon.new(str(spec.get("shape", "circle")), spec.get("color", Palette.BLUE), 54.0)
			_icon.outline_color = Color.WHITE
			_icon_holder.add_child(_icon)
		"hidden":
			var holder := UiTheme.panel(UiTheme.box(Palette.NAVY, 14, 0, Color.WHITE, 0, Color.TRANSPARENT, 14, 2))
			_question = UiTheme.label("?", 40, Palette.YELLOW, "title")
			holder.add_child(_question)
			_icon_holder.add_child(holder)
		"light":
			var housing := UiTheme.panel(UiTheme.box(Palette.NAVY, 16, 0, Color.WHITE, 0, Color.TRANSPARENT, 10, 6))
			var row := UiTheme.hbox(6)
			housing.add_child(row)
			for i in 3:
				var lamp := ShapeIcon.new("circle", Color(0.82, 0.86, 0.92), 40.0)
				row.add_child(lamp)
				_lights.append(lamp)
			_icon_holder.add_child(housing)
		"sequence":
			var cols: Array = spec.get("colors", [])
			for i in cols.size():
				var dot := ShapeIcon.new("circle", cols[i], 34.0)
				dot.outline_color = Color.WHITE
				_icon_holder.add_child(dot)
	_icon_holder.visible = kind != "text" and kind != "counter"
