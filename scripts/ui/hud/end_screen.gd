class_name EndScreen
extends Control
## Écran de fin de partie : vainqueur, classement complet, rejouer.

signal replay_pressed
signal menu_pressed

var _title: Label
var _list: VBoxContainer
var _replay: Button
var _card: PanelContainer


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false

	var dim := ColorRect.new()
	dim.color = Color(0.09, 0.14, 0.27, 0.45)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	var right := MarginContainer.new()
	right.set_anchors_preset(Control.PRESET_FULL_RECT)
	right.add_theme_constant_override("margin_left", 960)
	right.add_theme_constant_override("margin_right", 70)
	right.add_theme_constant_override("margin_top", 60)
	right.add_theme_constant_override("margin_bottom", 60)
	add_child(right)
	var center := CenterContainer.new()
	right.add_child(center)
	_card = UiTheme.panel(UiTheme.box(Color.WHITE, 32, 6, Color.WHITE, 12, Palette.SHADOW_STRONG, 44, 38))
	_card.custom_minimum_size = Vector2(820, 0)
	center.add_child(_card)
	var col := UiTheme.vbox(14)
	_card.add_child(col)

	var top := UiTheme.hbox(12)
	top.alignment = BoxContainer.ALIGNMENT_CENTER
	var crown_box := UiTheme.panel(UiTheme.box(Palette.YELLOW, 16, 0, Color.WHITE, 4, Palette.YELLOW_DARK, 8, 6))
	crown_box.add_child(GlyphIcon.new("crown", Palette.ORANGE_DARK, 34.0))
	top.add_child(crown_box)
	top.add_child(UiTheme.label("FIN DE PARTIE", 16, Palette.MUTED, "black", 3))
	col.add_child(top)

	_title = UiTheme.label("NOVA REMPORTE LA COURONNE !", 50, Palette.NAVY, "title", -2)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_title.custom_minimum_size = Vector2(700, 0)
	col.add_child(_title)

	_list = UiTheme.vbox(7)
	col.add_child(_list)

	var buttons := UiTheme.hbox(14)
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	_replay = UiTheme.button("REJOUER", Palette.CORAL, Palette.CORAL_DARK, Color.WHITE, 20, 40, 18)
	_replay.pressed.connect(func() -> void: replay_pressed.emit())
	buttons.add_child(_replay)
	var menu := UiTheme.secondary_button("MENU PRINCIPAL", 18)
	menu.pressed.connect(func() -> void: menu_pressed.emit())
	buttons.add_child(menu)
	col.add_child(UiTheme.spacer(Vector2(0, 6)))
	col.add_child(buttons)


func open(ranking: Array, title: String, mode: GameMode) -> void:
	_title.text = title
	for child in _list.get_children():
		child.queue_free()
	for i in ranking.size():
		var p: Player = ranking[i]
		_list.add_child(_make_row(p, i, mode))
	visible = true
	modulate.a = 0.0
	_card.pivot_offset = _card.size * 0.5
	_card.scale = Vector2(0.85, 0.85)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(self, "modulate:a", 1.0, 0.3).set_delay(1.2)
	tw.tween_property(_card, "scale", Vector2.ONE, 0.45).set_delay(1.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.chain().tween_callback(_replay.grab_focus)


func _make_row(p: Player, index: int, mode: GameMode) -> Control:
	var first := index == 0
	var bg := Color("#fff8c6") if first else Palette.BG_ALT
	var border := Color("#ffdd35") if first else Color.WHITE
	var row_panel := UiTheme.panel(UiTheme.box(bg, 16, 3, border, 4, Palette.LINE, 14, 6))
	var row := UiTheme.hbox(12)
	row_panel.add_child(row)
	var rank := UiTheme.label("%02d" % (index + 1), 22, Palette.ORANGE if first else Palette.MUTED_LIGHT, "title")
	rank.custom_minimum_size = Vector2(36, 0)
	row.add_child(rank)
	var avatar := UiTheme.panel(UiTheme.box(p.color, 99, 3, Color.WHITE, 3, Palette.SHADOW))
	avatar.custom_minimum_size = Vector2(40, 40)
	var initial := UiTheme.label(p.display_name.substr(0, 1), 18, Color.WHITE, "title")
	initial.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	initial.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	avatar.add_child(initial)
	row.add_child(avatar)
	var name_col := UiTheme.vbox(2)
	name_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_col.add_child(UiTheme.label(p.display_name, 20, Palette.INK, "title"))
	name_col.add_child(UiTheme.label(mode.row_subtitle(p), 11, Palette.MUTED_LIGHT, "black", 2))
	row.add_child(name_col)
	if first:
		row.add_child(GlyphIcon.new("crown", Palette.ORANGE, 26.0))
	row.add_child(UiTheme.label("%s PTS" % PlayersPanel._format_points(p.score), 20, Color("#f19817"), "title"))
	return row_panel
