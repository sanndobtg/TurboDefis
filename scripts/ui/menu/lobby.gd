class_name Lobby
extends Control
## Préparation de la partie : choix du mode, connexion des joueurs, bots.
## Chaque joueur appuie sur SAUT avec son périphérique pour rejoindre.

const MAX_PLAYERS := 10
const DIFFICULTIES := ["FACILE", "NORMAL", "DIFFICILE"]

var _slots: Array[Dictionary] = []  # {name, color, device, skill}
var _mode_id := "survie"
var _difficulty := 1

var _mode_cards: Dictionary = {}  # id -> PanelContainer
var _grid: GridContainer
var _count_label: Label
var _start: Button
var _diff_buttons: Array[Button] = []
var _toast: Label


func _ready() -> void:
	theme = UiTheme.get_theme()
	_mode_id = Session.mode_id
	_difficulty = Settings.bot_difficulty
	_load_slots()
	_build()
	_refresh()
	Audio.play_music("music_menu")


func _load_slots() -> void:
	_slots.clear()
	for info in Session.participants:
		_slots.append(info.duplicate())
	if _slots.is_empty():
		for i in 5:
			_add_bot(false)


# ---------------------------------------------------------------------------
# Entrées : rejoindre / quitter / lancer
# ---------------------------------------------------------------------------

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.is_pressed() and not event.is_echo():
		var key := (event as InputEventKey).physical_keycode
		match key:
			KEY_SPACE:
				_join("kb1")
			KEY_E:
				_leave("kb1")
			KEY_CTRL, KEY_KP_0:
				_join("kb2")
			KEY_SHIFT, KEY_KP_PERIOD:
				_leave("kb2")
			KEY_ENTER, KEY_KP_ENTER:
				_start_match()
			KEY_ESCAPE:
				_back()
			_:
				return
		get_viewport().set_input_as_handled()
	elif event is InputEventJoypadButton and event.is_pressed():
		var jb := event as InputEventJoypadButton
		var device := "pad%d" % jb.device
		match jb.button_index:
			JOY_BUTTON_A:
				_join(device)
			JOY_BUTTON_B, JOY_BUTTON_X:
				_leave(device)
			JOY_BUTTON_START:
				_start_match()
			JOY_BUTTON_BACK:
				_back()
			_:
				return
		get_viewport().set_input_as_handled()


func _join(device: String) -> void:
	if _index_of_device(device) >= 0:
		_flash_toast("%s EST DÉJÀ PRÊT !" % _device_name(device))
		return
	if _slots.size() >= MAX_PLAYERS:
		# On remplace un bot par l'humain qui arrive
		var bot_index := _last_bot_index()
		if bot_index < 0:
			_flash_toast("LA PARTIE EST COMPLÈTE (10 JOUEURS)")
			return
		_slots.remove_at(bot_index)
	var humans := 0
	for s in _slots:
		if str(s["device"]) != "bot":
			humans += 1
	_slots.insert(humans, {"name": _free_name(), "color": _free_color(), "device": device, "skill": 0.0})
	Audio.play("join")
	_flash_toast("%s REJOINT LA PARTIE !" % _device_name(device))
	_refresh()


func _leave(device: String) -> void:
	var index := _index_of_device(device)
	if index < 0:
		return
	_slots.remove_at(index)
	Audio.play("ui_back")
	_refresh()


func _add_bot(refresh: bool = true) -> void:
	if _slots.size() >= MAX_PLAYERS:
		return
	_slots.append({
		"name": _free_name(), "color": _free_color(), "device": "bot",
		"skill": ControllerFactory.bot_skill(_difficulty),
	})
	if refresh:
		_refresh()


func _remove_bot() -> void:
	var index := _last_bot_index()
	if index >= 0:
		_slots.remove_at(index)
		_refresh()


func _set_difficulty(value: int) -> void:
	_difficulty = value
	Settings.bot_difficulty = value
	Settings.commit()
	for s in _slots:
		if str(s["device"]) == "bot":
			s["skill"] = ControllerFactory.bot_skill(value)
	_refresh()


func _start_match() -> void:
	if _slots.size() < 2:
		_flash_toast("IL FAUT AU MOINS 2 JOUEURS (AJOUTE UN BOT)")
		Audio.play("wrong")
		return
	Session.mode_id = _mode_id
	var lineup: Array[Dictionary] = []
	for s in _slots:
		lineup.append(s.duplicate())
	Session.participants = lineup
	Audio.play("go")
	Session.start_match()


func _back() -> void:
	Audio.play("ui_back")
	Session.goto_menu(4)


# ---------------------------------------------------------------------------
# Outils
# ---------------------------------------------------------------------------

func _index_of_device(device: String) -> int:
	for i in _slots.size():
		if str(_slots[i]["device"]) == device:
			return i
	return -1


func _last_bot_index() -> int:
	for i in range(_slots.size() - 1, -1, -1):
		if str(_slots[i]["device"]) == "bot":
			return i
	return -1


func _free_name() -> String:
	var used := {}
	for s in _slots:
		used[str(s["name"])] = true
	var pool := Palette.PLAYER_NAMES.duplicate()
	pool.shuffle()
	for n in pool:
		if not used.has(str(n)):
			return str(n)
	return "JOUEUR %d" % (_slots.size() + 1)


func _free_color() -> int:
	var used := {}
	for s in _slots:
		used[int(s["color"])] = true
	for i in Palette.PLAYER_COLORS.size():
		if not used.has(i):
			return i
	return 0


func _device_name(device: String) -> String:
	if device == "kb1":
		return "CLAVIER 1"
	if device == "kb2":
		return "CLAVIER 2"
	if device.begins_with("pad"):
		return "MANETTE %d" % (int(device.substr(3)) + 1)
	return "BOT"


func _flash_toast(text: String) -> void:
	_toast.text = text
	_toast.modulate.a = 1.0
	var tw := _toast.create_tween()
	tw.tween_interval(1.6)
	tw.tween_property(_toast, "modulate:a", 0.0, 0.4)


# ---------------------------------------------------------------------------
# Construction de l'écran
# ---------------------------------------------------------------------------

func _build() -> void:
	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/menu_background.gdshader")
	mat.set_shader_parameter("show_disc", 0.0)
	bg.material = mat
	bg.resized.connect(func() -> void: mat.set_shader_parameter("rect_size", bg.size))
	add_child(bg)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["margin_left", "margin_right"]:
		margin.add_theme_constant_override(side, 90)
	margin.add_theme_constant_override("margin_top", 36)
	margin.add_theme_constant_override("margin_bottom", 40)
	add_child(margin)
	var col := UiTheme.vbox(26)
	margin.add_child(col)

	# En-tête
	var header := UiTheme.hbox(18)
	var back := UiTheme.secondary_button("RETOUR", 15)
	back.pressed.connect(_back)
	back.focus_mode = Control.FOCUS_NONE
	header.add_child(back)
	var mark := BrandMark.new(46.0)
	mark.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	header.add_child(mark)
	var titles := UiTheme.vbox(-6)
	titles.add_child(UiTheme.label("PRÉPARE LA PARTIE", 52, Palette.NAVY, "title", -2))
	titles.add_child(UiTheme.label("CHOISIS UN MODE, CONNECTE LES JOUEURS, AJOUTE DES BOTS.", 14, Palette.MUTED, "black", 2))
	header.add_child(titles)
	header.add_child(UiTheme.spacer(Vector2.ZERO, true))
	_toast = UiTheme.label("", 18, Palette.BLUE, "black", 2)
	_toast.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	header.add_child(_toast)
	col.add_child(header)

	var body := UiTheme.hbox(30)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(body)

	# Colonne des modes
	var modes := UiTheme.vbox(14)
	modes.custom_minimum_size = Vector2(520, 0)
	modes.add_child(UiTheme.label("MODE DE JEU", 14, Palette.MUTED, "black", 3))
	for info in GameModeFactory.MODES:
		var card := _mode_card(info)
		modes.add_child(card)
		_mode_cards[str(info["id"])] = card
	body.add_child(modes)

	# Joueurs
	var players_col := UiTheme.vbox(16)
	players_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var players_head := UiTheme.hbox(12)
	players_head.add_child(UiTheme.label("JOUEURS", 14, Palette.MUTED, "black", 3))
	_count_label = UiTheme.label("0 / 10", 14, Palette.BLUE, "black", 2)
	players_head.add_child(_count_label)
	players_col.add_child(players_head)

	var join_help := UiTheme.panel(UiTheme.box(Palette.YELLOW_SOFT, 18, 3, Color("#ffe58a"), 0, Color.TRANSPARENT, 22, 14))
	var help_col := UiTheme.vbox(4)
	join_help.add_child(help_col)
	help_col.add_child(UiTheme.label("APPUIE SUR SAUT POUR REJOINDRE  ·  ACTION POUR QUITTER", 16, Color("#7a5a00"), "black", 2))
	help_col.add_child(UiTheme.label("Clavier 1 : ESPACE   ·   Clavier 2 : CTRL DROIT   ·   Manette : A", 16, Palette.INK, "body"))
	players_col.add_child(join_help)

	_grid = GridContainer.new()
	_grid.columns = 5
	_grid.add_theme_constant_override("h_separation", 14)
	_grid.add_theme_constant_override("v_separation", 14)
	_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	players_col.add_child(_grid)

	var bots_row := UiTheme.hbox(12)
	var add := UiTheme.button("+ AJOUTER UN BOT", Palette.GREEN, Palette.GREEN_DARK, Color.WHITE, 15, 20, 14)
	add.pressed.connect(func() -> void: _add_bot())
	bots_row.add_child(add)
	var remove := UiTheme.secondary_button("− RETIRER UN BOT", 15)
	remove.pressed.connect(_remove_bot)
	bots_row.add_child(remove)
	bots_row.add_child(UiTheme.spacer(Vector2(16, 0)))
	var diff_label := UiTheme.label("NIVEAU DES BOTS", 13, Palette.MUTED, "black", 2)
	diff_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bots_row.add_child(diff_label)
	var seg := UiTheme.panel(UiTheme.box(Palette.PILL_BG, 99, 0, Color.WHITE, 0, Color.TRANSPARENT, 5, 5))
	seg.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var seg_row := UiTheme.hbox(4)
	seg.add_child(seg_row)
	for i in DIFFICULTIES.size():
		var b := Button.new()
		b.text = str(DIFFICULTIES[i])
		b.add_theme_font_override("font", UiTheme.font("black", 2))
		b.add_theme_font_size_override("font_size", 13)
		var value := i
		b.pressed.connect(func() -> void: _set_difficulty(value))
		seg_row.add_child(b)
		_diff_buttons.append(b)
	bots_row.add_child(seg)
	players_col.add_child(bots_row)
	body.add_child(players_col)

	# Pied de page
	var footer := UiTheme.hbox(16)
	var hint := UiTheme.label("ENTRÉE / START : LANCER   ·   ÉCHAP : RETOUR", 14, Palette.MUTED, "black", 2)
	hint.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	footer.add_child(hint)
	footer.add_child(UiTheme.spacer(Vector2.ZERO, true))
	_start = UiTheme.button("LANCER LA PARTIE", Palette.CORAL, Palette.CORAL_DARK, Color.WHITE, 22, 46, 22)
	_start.pressed.connect(_start_match)
	_start.focus_mode = Control.FOCUS_NONE
	footer.add_child(_start)
	col.add_child(footer)


func _mode_card(info: Dictionary) -> PanelContainer:
	var color: Color = info["color"]
	var card := PanelContainer.new()
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var row := UiTheme.hbox(18)
	card.add_child(row)
	var dot := UiTheme.panel(UiTheme.box(color, 16, 0, Color.WHITE, 4, color.darkened(0.3)))
	dot.custom_minimum_size = Vector2(54, 54)
	dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	dot.add_child(GlyphIcon.new("play", Color.WHITE, 54.0))
	row.add_child(dot)
	var texts := UiTheme.vbox(4)
	texts.alignment = BoxContainer.ALIGNMENT_CENTER
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texts.add_child(UiTheme.label(str(info["kicker"]), 11, color, "black", 3))
	texts.add_child(UiTheme.label(str(info["title"]), 26, Palette.INK, "title"))
	var copy := UiTheme.label(str(info["copy"]), 14, Color("#7b889f"), "body_bold")
	copy.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	copy.custom_minimum_size = Vector2(360, 0)
	texts.add_child(copy)
	row.add_child(texts)
	var id := str(info["id"])
	_make_clickable(card, func() -> void:
		_mode_id = id
		_refresh())
	return card


func _make_clickable(card: Control, callback: Callable) -> void:
	for child in card.find_children("*", "Control", true, false):
		(child as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	UiTheme.add_juice(card)
	card.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and (event as InputEventMouseButton).pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			Audio.play("ui_click")
			callback.call()
			card.accept_event())


# ---------------------------------------------------------------------------
# Mise à jour de l'affichage
# ---------------------------------------------------------------------------

func _refresh() -> void:
	for id in _mode_cards:
		var info := GameModeFactory.info(str(id))
		var color: Color = info["color"]
		var selected := str(id) == _mode_id
		var card: PanelContainer = _mode_cards[id]
		if selected:
			card.add_theme_stylebox_override("panel", UiTheme.box(Color.WHITE, 22, 5, color, 8, color.darkened(0.2), 22, 16))
		else:
			card.add_theme_stylebox_override("panel", UiTheme.box(Color(1, 1, 1, 0.7), 22, 4, Color.WHITE, 6, Palette.LINE, 22, 16))

	for i in _diff_buttons.size():
		var active := i == _difficulty
		var b := _diff_buttons[i]
		var bg := Palette.BLUE if active else Color.TRANSPARENT
		for state in ["normal", "hover", "pressed", "focus"]:
			b.add_theme_stylebox_override(state, UiTheme.box(bg if state != "hover" or active else Color(1, 1, 1, 0.6), 99, 0, Color.WHITE, 0, Color.TRANSPARENT, 16, 9))
		var fg := Color.WHITE if active else Palette.MUTED
		b.add_theme_color_override("font_color", fg)
		b.add_theme_color_override("font_hover_color", fg if active else Palette.NAVY)
		b.add_theme_color_override("font_pressed_color", fg)
		b.add_theme_color_override("font_focus_color", fg)

	for child in _grid.get_children():
		_grid.remove_child(child)
		child.queue_free()
	for i in MAX_PLAYERS:
		_grid.add_child(_slot_card(i))
	_count_label.text = "%d / %d" % [_slots.size(), MAX_PLAYERS]
	_start.disabled = _slots.size() < 2


func _slot_card(index: int) -> Control:
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(0, 190)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if index >= _slots.size():
		card.add_theme_stylebox_override("panel", UiTheme.box(Color(1, 1, 1, 0.35), 22, 3, Color(0.6, 0.68, 0.8, 0.35), 0, Color.TRANSPARENT, 12, 12))
		var empty := UiTheme.vbox(6)
		empty.alignment = BoxContainer.ALIGNMENT_CENTER
		var plus := UiTheme.label("+", 46, Color(0.55, 0.62, 0.75, 0.6), "title")
		plus.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		empty.add_child(plus)
		var free_label := UiTheme.label("PLACE LIBRE", 12, Color(0.55, 0.62, 0.75, 0.8), "black", 2)
		free_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		empty.add_child(free_label)
		card.add_child(empty)
		return card

	var info: Dictionary = _slots[index]
	var color := Palette.player_color(int(info["color"]))
	var device := str(info["device"])
	var human := device != "bot"
	var bg := Color("#fff8c6") if human else Color(1, 1, 1, 0.9)
	var border := Color("#ffdd35") if human else Color.WHITE
	card.add_theme_stylebox_override("panel", UiTheme.box(bg, 22, 4, border, 7, Palette.LINE, 12, 14))
	var holder := Control.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(holder)
	var col := UiTheme.vbox(8)
	col.set_anchors_preset(Control.PRESET_FULL_RECT)
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	holder.add_child(col)
	var avatar := UiTheme.panel(UiTheme.box(color, 99, 4, Color.WHITE, 4, Palette.SHADOW))
	avatar.custom_minimum_size = Vector2(66, 66)
	avatar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var initial := UiTheme.label(str(info["name"]).substr(0, 1), 30, Color.WHITE, "title")
	initial.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	initial.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	avatar.add_child(initial)
	col.add_child(avatar)
	var name_label := UiTheme.label(str(info["name"]), 22, Palette.INK, "title")
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(name_label)
	var tag_text := _device_name(device)
	if not human:
		tag_text = "BOT · %s" % str(DIFFICULTIES[_difficulty])
	var tag := UiTheme.pill(tag_text, Palette.BLUE if human else Palette.PILL_BG, Color.WHITE if human else Palette.MUTED, 11)
	tag.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(tag)

	var remove := Button.new()
	remove.focus_mode = Control.FOCUS_NONE
	remove.custom_minimum_size = Vector2(30, 30)
	for state in ["normal", "hover", "pressed"]:
		remove.add_theme_stylebox_override(state, UiTheme.box(Palette.CORAL if state == "hover" else Color(0.85, 0.88, 0.94), 99))
	var cross := GlyphIcon.new("cross", Color.WHITE, 22.0)
	cross.position = Vector2(4, 4)
	remove.add_child(cross)
	remove.tooltip_text = "Retirer"
	remove.pressed.connect(func() -> void:
		_slots.remove_at(index)
		Audio.play("ui_back")
		call_deferred("_refresh"))
	holder.add_child(remove)
	holder.resized.connect(func() -> void: remove.position = Vector2(holder.size.x - 26, -6))
	return card
