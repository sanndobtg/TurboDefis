class_name PlayersPanel
extends VBoxContainer
## Classement en direct à gauche de l'écran (« LA COURSE » sur la maquette).

const MAX_ROWS := 10

var _alive_pill: Label
var _rows: Array[Dictionary] = []  # widgets de chaque ligne
var _qualified: Label
var _qualified_total: Label
var _list: VBoxContainer


func _init() -> void:
	add_theme_constant_override("separation", 10)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(340, 0)

	var heading := UiTheme.hbox(8)
	var title := UiTheme.label("LA COURSE", 15, Color.WHITE, "black", 3)
	UiTheme.text_shadow(title, Color(0.12, 0.25, 0.47, 0.45), 2)
	heading.add_child(UiTheme.spacer(Vector2(8, 0)))
	heading.add_child(title)
	heading.add_child(UiTheme.spacer(Vector2.ZERO, true))
	var pill := UiTheme.panel(UiTheme.box(Palette.GREEN, 99, 0, Color.WHITE, 3, Palette.GREEN_DARK, 12, 5))
	_alive_pill = UiTheme.label("8 EN JEU", 13, Color.WHITE, "black", 2)
	pill.add_child(_alive_pill)
	heading.add_child(pill)
	add_child(heading)

	_list = UiTheme.vbox(8)
	add_child(_list)
	for i in MAX_ROWS:
		_rows.append(_make_row())

	var qualified := UiTheme.panel(UiTheme.box(Color(0.137, 0.224, 0.388, 0.85), 99, 3, Color.WHITE, 5, Color(0.1, 0.19, 0.34, 0.3), 18, 8))
	var q_row := UiTheme.hbox(6)
	qualified.add_child(q_row)
	q_row.add_child(UiTheme.label("QUALIFIÉS", 13, Color("#c5d3ed"), "black", 2))
	q_row.add_child(UiTheme.spacer(Vector2.ZERO, true))
	_qualified = UiTheme.label("8", 30, Palette.YELLOW, "title")
	q_row.add_child(_qualified)
	_qualified_total = UiTheme.label("/10", 17, Color("#c5d3ed"), "title")
	_qualified_total.size_flags_vertical = Control.SIZE_SHRINK_END
	q_row.add_child(_qualified_total)
	add_child(qualified)


func _make_row() -> Dictionary:
	var panel := PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.custom_minimum_size = Vector2(0, 58)
	var row := UiTheme.hbox(10)
	panel.add_child(row)
	var rank := UiTheme.label("01", 19, Color("#8997b2"), "title")
	rank.custom_minimum_size = Vector2(30, 0)
	rank.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(rank)
	var avatar := PanelContainer.new()
	avatar.custom_minimum_size = Vector2(42, 42)
	avatar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	avatar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var initial := UiTheme.label("N", 19, Color.WHITE, "title")
	initial.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	initial.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	avatar.add_child(initial)
	row.add_child(avatar)
	var info := UiTheme.vbox(3)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.alignment = BoxContainer.ALIGNMENT_CENTER
	var name_label := UiTheme.label("NOVA", 18, Palette.INK, "title")
	info.add_child(name_label)
	var sub_row := UiTheme.hbox(6)
	var hearts := HeartsRow.new()
	sub_row.add_child(hearts)
	var sub := UiTheme.label("J1", 11, Color("#9aa6bc"), "black", 2)
	sub_row.add_child(sub)
	info.add_child(sub_row)
	row.add_child(info)
	var status := GlyphIcon.new("check", Palette.GREEN, 24.0)
	status.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(status)
	var points := UiTheme.label("0", 19, Color("#f19817"), "title")
	points.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	points.custom_minimum_size = Vector2(62, 0)
	points.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(points)
	_list.add_child(panel)
	return {
		"panel": panel, "rank": rank, "avatar": avatar, "initial": initial, "name": name_label,
		"hearts": hearts, "sub": sub, "status": status, "points": points, "player": null,
	}


func refresh(players: Array[Player], mode: GameMode) -> void:
	var ranking := mode.ranking()
	var alive := 0
	for p in players:
		if not p.is_ghost:
			alive += 1
	_alive_pill.text = "%d EN JEU" % alive
	_qualified.text = str(alive)
	_qualified_total.text = "/%d" % players.size()
	var compact := players.size() > 7
	for i in _rows.size():
		var row: Dictionary = _rows[i]
		var panel: PanelContainer = row["panel"]
		if i >= ranking.size():
			panel.visible = false
			continue
		var p := ranking[i]
		panel.visible = true
		panel.custom_minimum_size.y = 50 if compact else 58
		_update_row(row, p, i, mode)


func _update_row(row: Dictionary, p: Player, index: int, mode: GameMode) -> void:
	var panel: PanelContainer = row["panel"]
	var bg := Color(1, 1, 1, 0.9)
	var border := Color(1, 1, 1, 0.95)
	if p.is_human():
		bg = Color("#fff8c6")
		border = Color("#ffdd35")
	if p.status == Player.Status.FAIL:
		border = Palette.CORAL
	elif p.status == Player.Status.SUCCESS:
		border = Palette.GREEN
	var style_key := "%s|%s" % [bg.to_html(), border.to_html()]
	if str(panel.get_meta("style_key", "")) != style_key:
		panel.add_theme_stylebox_override("panel", UiTheme.box(bg, 16, 3, border, 5, Color(0.15, 0.26, 0.45, 0.2), 10, 4))
		panel.set_meta("style_key", style_key)
	var avatar: PanelContainer = row["avatar"]
	if row["player"] != p or str(avatar.get_meta("color_key", "")) != p.color.to_html():
		avatar.add_theme_stylebox_override("panel", UiTheme.box(p.color, 99, 3, Color.WHITE, 3, Color(0.13, 0.29, 0.55, 0.25)))
		avatar.set_meta("color_key", p.color.to_html())
	row["player"] = p
	(row["rank"] as Label).text = "%02d" % (index + 1)
	(row["initial"] as Label).text = p.display_name.substr(0, 1)
	(row["name"] as Label).text = p.display_name
	var hearts: HeartsRow = row["hearts"]
	hearts.visible = mode.uses_lives() and not p.is_ghost
	if mode is TeamMode:
		hearts.max_lives = TeamMode.TEAM_LIVES
	else:
		hearts.max_lives = SurvivalMode.LIVES
	hearts.lives = p.lives
	(row["sub"] as Label).text = mode.row_subtitle(p)
	var status: GlyphIcon = row["status"]
	status.visible = p.status == Player.Status.SUCCESS or p.status == Player.Status.FAIL
	status.glyph = "check" if p.status == Player.Status.SUCCESS else "cross"
	status.color = Palette.GREEN if p.status == Player.Status.SUCCESS else Palette.CORAL
	(row["points"] as Label).text = _format_points(p.score)
	panel.modulate.a = 0.5 if p.is_ghost else 1.0


static func _format_points(value: int) -> String:
	# Séparateur des milliers « à la française » : 2 840
	var s := str(absi(value))
	var out := ""
	var count := 0
	for i in range(s.length() - 1, -1, -1):
		out = s[i] + out
		count += 1
		if count % 3 == 0 and i > 0:
			out = " " + out
	return ("-" if value < 0 else "") + out
