class_name Hud
extends CanvasLayer
## Interface de jeu, reprise de la démo Figma (« GameDemo ») :
## barre du haut, classement à gauche, défi au centre, objectif en bas.
## Le HUD ne fait qu'écouter les signaux du MatchDirector.

signal pause_toggled
signal restart_requested
signal menu_requested

var _root: Control
var _round_label: Label
var _mode_label: Label
var _sound_icon: GlyphIcon
var _pause_icon: GlyphIcon
var _pause_text: Label
var _players_panel: PlayersPanel
var _card: ChallengeCard
var _strip: MissionStrip
var _announce: Label
var _pause_menu: PauseMenu
var _end_screen: EndScreen

var _director: MatchDirector
var _players: Array[Player] = []
var _mode: GameMode
var _refresh := 0.0
var _over := false


func _ready() -> void:
	layer = 5
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.theme = UiTheme.get_theme()
	add_child(_root)
	_build_top_bar()
	_build_players_panel()
	_build_challenge_card()
	_build_mission_strip()
	_build_announce()
	_pause_menu = PauseMenu.new()
	_pause_menu.resume_pressed.connect(func() -> void: pause_toggled.emit())
	_pause_menu.restart_pressed.connect(func() -> void: restart_requested.emit())
	_pause_menu.menu_pressed.connect(func() -> void: menu_requested.emit())
	_root.add_child(_pause_menu)
	_end_screen = EndScreen.new()
	_end_screen.replay_pressed.connect(func() -> void: restart_requested.emit())
	_end_screen.menu_pressed.connect(func() -> void: menu_requested.emit())
	_root.add_child(_end_screen)
	Settings.changed.connect(_sync_sound_icon)
	_sync_sound_icon()


func bind(director: MatchDirector, players: Array[Player], mode: GameMode) -> void:
	_director = director
	_players = players
	_mode = mode
	_mode_label.text = mode.get_title()
	director.challenge_announced.connect(_on_challenge_announced)
	director.play_started.connect(_on_play_started)
	director.timer_updated.connect(_card.set_time)
	director.prompt_changed.connect(_card.show_prompt)
	director.results_ready.connect(_card.show_result)
	director.announcement.connect(show_announce)
	director.modifiers_changed.connect(_strip.set_modifiers)
	director.players_changed.connect(_refresh_players)
	director.match_finished.connect(_on_match_finished)
	_card.visible = false
	_refresh_players()


func _process(delta: float) -> void:
	_refresh -= delta
	if _refresh <= 0.0:
		_refresh = 0.25
		_refresh_players()


func _unhandled_input(event: InputEvent) -> void:
	if _over:
		return
	if event.is_action_pressed("pause"):
		pause_toggled.emit()
		get_viewport().set_input_as_handled()


func show_pause(paused: bool) -> void:
	if paused:
		_pause_menu.open()
	else:
		_pause_menu.close()
	_pause_icon.glyph = "play" if paused else "pause"
	_pause_text.text = "C'EST REPARTI" if paused else "PAUSE"


func show_announce(text: String, color: Color) -> void:
	_announce.text = text
	_announce.add_theme_color_override("font_color", color)
	var big := text.length() <= 8
	_announce.add_theme_font_size_override("font_size", 150 if big else 74)
	_announce.pivot_offset = _announce.size * 0.5
	_announce.scale = Vector2(0.4, 0.4)
	_announce.modulate.a = 1.0
	_announce.visible = true
	var tw := _announce.create_tween()
	tw.tween_property(_announce, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(0.5 if big else 1.2)
	tw.tween_property(_announce, "modulate:a", 0.0, 0.3)


# ---------------------------------------------------------------------------
# Réactions aux signaux du MatchDirector
# ---------------------------------------------------------------------------

func _on_challenge_announced(entry: Dictionary, instruction: String, round_label: String, upcoming: Array) -> void:
	_card.visible = true
	_card.show_challenge(entry, instruction, _mode.round_index)
	_center_card.call_deferred()
	_round_label.text = round_label
	var accent := ChallengeCatalog.family_color(int(entry.get("family", 0)))
	_strip.set_objective(instruction, accent)
	_strip.set_queue(upcoming)


func _center_card() -> void:
	_card.position = Vector2(-_card.size.x * 0.5, 0.0)


func _on_play_started() -> void:
	_card.on_play_started()


func _on_match_finished(ranking: Array, title: String) -> void:
	_over = true
	_card.visible = false
	_end_screen.open(ranking, title, _mode)


func _refresh_players() -> void:
	if _mode and _players_panel:
		_players_panel.refresh(_players, _mode)


func _sync_sound_icon() -> void:
	if _sound_icon:
		_sound_icon.muted = Settings.muted


# ---------------------------------------------------------------------------
# Construction
# ---------------------------------------------------------------------------

func _build_top_bar() -> void:
	var bar := MarginContainer.new()
	bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	bar.offset_bottom = 110
	bar.add_theme_constant_override("margin_left", 46)
	bar.add_theme_constant_override("margin_right", 46)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(bar)
	var row := UiTheme.hbox(16)
	bar.add_child(row)

	# Logo
	var mark := BrandMark.new(46.0)
	mark.background = Color.WHITE
	mark.lip = Color(0.12, 0.25, 0.47, 0.22)
	var bars: Array[Color] = [Color("#ffb625"), Color("#ee4966"), Color("#4ac63f")]
	mark.bar_colors = bars
	mark.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(mark)
	var name_col := UiTheme.vbox(-4)
	name_col.alignment = BoxContainer.ALIGNMENT_CENTER
	var turbo := UiTheme.label("TURBO", 40, Color.WHITE, "title", -2)
	UiTheme.text_shadow(turbo, Color(0.12, 0.25, 0.47, 0.3), 4)
	var defis := UiTheme.label("DÉFIS", 26, Color("#fff138"), "title", 2)
	UiTheme.text_shadow(defis, Color(0.12, 0.25, 0.47, 0.3), 3)
	name_col.add_child(turbo)
	name_col.add_child(defis)
	row.add_child(name_col)
	var tagline := UiTheme.pill("ÇA VA TRÈS VITE !", Color(1, 1, 1, 0.85), Color("#385280"), 12, Color(0.12, 0.25, 0.47, 0.15))
	tagline.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(tagline)
	row.add_child(UiTheme.spacer(Vector2.ZERO, true))

	# Bouton son
	var sound_btn := _round_button()
	_sound_icon = GlyphIcon.new("sound", Color("#29436e"), 26.0)
	_sound_icon.set_anchors_preset(Control.PRESET_CENTER)
	sound_btn.add_child(_sound_icon)
	_sound_icon.position = Vector2(14, 14)
	sound_btn.pressed.connect(func() -> void: Settings.toggle_mute())
	row.add_child(sound_btn)

	# Bouton pause
	var pause_btn := Button.new()
	pause_btn.focus_mode = Control.FOCUS_NONE
	pause_btn.custom_minimum_size = Vector2(0, 58)
	pause_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	for state in ["normal", "hover", "pressed"]:
		var shadow := 6 if state != "pressed" else 2
		pause_btn.add_theme_stylebox_override(state, UiTheme.box(Color(1, 1, 1, 0.92), 99, 4, Color.WHITE, shadow, Color(0.12, 0.25, 0.47, 0.2), 22, 0))
	var pause_row := UiTheme.hbox(10)
	pause_row.set_anchors_preset(Control.PRESET_FULL_RECT)
	pause_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_pause_icon = GlyphIcon.new("pause", Color("#29436e"), 22.0)
	_pause_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pause_row.add_child(_pause_icon)
	_pause_text = UiTheme.label("PAUSE", 15, Color("#29436e"), "black", 2)
	pause_row.add_child(_pause_text)
	pause_btn.add_child(pause_row)
	pause_btn.custom_minimum_size.x = 160
	pause_btn.pressed.connect(func() -> void: pause_toggled.emit())
	UiTheme.add_juice(pause_btn)
	row.add_child(pause_btn)

	# Pastille centrale « MONDE · MANCHE »
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_TOP_WIDE)
	center.offset_bottom = 110
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(center)
	var round_pill := UiTheme.panel(UiTheme.box(Color(1, 1, 1, 0.8), 99, 4, Color(1, 1, 1, 0.9), 6, Color(0.12, 0.25, 0.47, 0.18), 24, 13))
	center.add_child(round_pill)
	var data := UiTheme.hbox(12)
	round_pill.add_child(data)
	data.add_child(UiTheme.label("MONDE", 13, Color("#7182a4"), "black", 2))
	data.add_child(UiTheme.label(Arena.WORLD_NAME, 15, Color("#233964"), "black", 2))
	data.add_child(GlyphIcon.new("dot", Color("#ffb623"), 9.0))
	data.add_child(UiTheme.label("MANCHE", 13, Color("#7182a4"), "black", 2))
	_round_label = UiTheme.label("01 / 12", 15, Color("#233964"), "black", 2)
	data.add_child(_round_label)
	data.add_child(GlyphIcon.new("dot", Color("#ffb623"), 9.0))
	_mode_label = UiTheme.label("", 13, Palette.CORAL, "black", 2)
	data.add_child(_mode_label)


func _round_button() -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(58, 58)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.add_theme_stylebox_override("normal", UiTheme.box(Color(1, 1, 1, 0.92), 99, 4, Color.WHITE, 6, Color(0.12, 0.25, 0.47, 0.2)))
	b.add_theme_stylebox_override("hover", UiTheme.box(Color.WHITE, 99, 4, Color.WHITE, 8, Color(0.12, 0.25, 0.47, 0.2)))
	b.add_theme_stylebox_override("pressed", UiTheme.box(Color(0.95, 0.97, 1.0), 99, 4, Color.WHITE, 2, Color(0.12, 0.25, 0.47, 0.2)))
	UiTheme.add_juice(b)
	return b


func _build_players_panel() -> void:
	_players_panel = PlayersPanel.new()
	_players_panel.position = Vector2(42, 136)
	_root.add_child(_players_panel)


func _build_challenge_card() -> void:
	var holder := Control.new()
	holder.set_anchors_preset(Control.PRESET_CENTER_TOP)
	holder.offset_top = 118
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(holder)
	_card = ChallengeCard.new()
	holder.add_child(_card)
	_card.resized.connect(func() -> void: _card.position = Vector2(-_card.size.x * 0.5, 0.0))


func _build_mission_strip() -> void:
	var bar := MarginContainer.new()
	bar.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bar.offset_top = -138
	bar.add_theme_constant_override("margin_left", 42)
	bar.add_theme_constant_override("margin_right", 42)
	bar.add_theme_constant_override("margin_bottom", 30)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(bar)
	_strip = MissionStrip.new()
	bar.add_child(_strip)


func _build_announce() -> void:
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(center)
	_announce = UiTheme.label("", 150, Color.WHITE, "title", -4)
	_announce.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.outline(_announce, Palette.NAVY, 26)
	UiTheme.text_shadow(_announce, Color(0.12, 0.2, 0.4, 0.4), 10)
	_announce.visible = false
	center.add_child(_announce)
