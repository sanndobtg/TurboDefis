class_name SettingsPanel
extends Control
## Fenêtre des réglages (volume, plein écran, qualité graphique).

signal closed

var _close: Button


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	var dim := ColorRect.new()
	dim.color = Color(0.09, 0.14, 0.27, 0.5)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var card := UiTheme.panel(UiTheme.box(Color.WHITE, 30, 6, Color.WHITE, 12, Palette.SHADOW_STRONG, 50, 40))
	card.custom_minimum_size = Vector2(680, 0)
	center.add_child(card)
	var col := UiTheme.vbox(22)
	card.add_child(col)
	var kicker := UiTheme.pill("RÉGLAGES", Palette.BLUE, Color.WHITE, 14, Palette.BLUE_DARK)
	kicker.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	col.add_child(kicker)
	col.add_child(UiTheme.label("À TA SAUCE.", 52, Palette.NAVY, "title", -2))

	col.add_child(_slider_row("MUSIQUE", Settings.music_volume, func(v: float) -> void:
		Settings.music_volume = v
		Settings.commit()))
	col.add_child(_slider_row("EFFETS SONORES", Settings.sfx_volume, func(v: float) -> void:
		Settings.sfx_volume = v
		Settings.commit()
		Audio.play("ui_click")))
	col.add_child(_toggle_row("PLEIN ÉCRAN", Settings.fullscreen, func(on: bool) -> void:
		Settings.fullscreen = on
		Settings.commit()))
	col.add_child(_toggle_row("GRAPHISMES HAUTE QUALITÉ", Settings.high_quality, func(on: bool) -> void:
		Settings.high_quality = on
		Settings.commit()))
	col.add_child(UiTheme.label("La qualité graphique s'applique à la prochaine partie.", 15, Palette.MUTED, "body_bold"))

	_close = UiTheme.button("TERMINÉ", Palette.BLUE, Palette.BLUE_DARK, Color.WHITE, 19)
	_close.pressed.connect(close)
	col.add_child(_close)


func open() -> void:
	visible = true
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.15)
	_close.grab_focus()


func close() -> void:
	visible = false
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause")):
		close()
		get_viewport().set_input_as_handled()


func _slider_row(title: String, value: float, on_change: Callable) -> Control:
	var row := UiTheme.hbox(20)
	var l := UiTheme.label(title, 17, Palette.INK, "black", 2)
	l.custom_minimum_size = Vector2(280, 0)
	row.add_child(l)
	var slider := HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.05
	slider.value = value
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slider.custom_minimum_size = Vector2(0, 32)
	slider.value_changed.connect(on_change)
	row.add_child(slider)
	return row


func _toggle_row(title: String, value: bool, on_change: Callable) -> Control:
	var row := UiTheme.hbox(20)
	var l := UiTheme.label(title, 17, Palette.INK, "black", 2)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(l)
	var toggle := CheckButton.new()
	toggle.button_pressed = value
	toggle.toggled.connect(on_change)
	row.add_child(toggle)
	return row
