class_name ChallengeCard
extends VBoxContainer
## Bloc central du HUD : catégorie, titre du défi, consigne, chrono,
## consigne visuelle et résultat. Fidèle au « challenge-hud » de la maquette.

var _meta: PanelContainer
var _meta_number: Label
var _meta_family: Label
var _title_panel: PanelContainer
var _title: Label
var _instruction_panel: PanelContainer
var _instruction: Label
var _timer: TimerRing
var _track_fill: Panel
var _track_bg: Panel
var _timer_caption: Label
var _prompt: PromptPanel
var _result: PanelContainer
var _result_label: Label
var _accent := Palette.BLUE
var _compact := false


func _init() -> void:
	alignment = BoxContainer.ALIGNMENT_BEGIN
	add_theme_constant_override("separation", 0)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build()


func _build() -> void:
	# Pastille « ● DÉFI 07 · MOUVEMENT »
	_meta = PanelContainer.new()
	_meta.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_meta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var meta_row := UiTheme.hbox(10)
	_meta.add_child(meta_row)
	meta_row.add_child(GlyphIcon.new("dot", Palette.YELLOW, 14.0))
	_meta_number = UiTheme.label("DÉFI 01", 15, Color.WHITE, "black", 2)
	meta_row.add_child(_meta_number)
	var sep := GlyphIcon.new("dot", Color(1, 1, 1, 0.6), 7.0)
	meta_row.add_child(sep)
	_meta_family = UiTheme.label("MOUVEMENT", 15, Color.WHITE, "black", 2)
	meta_row.add_child(_meta_family)
	add_child(_meta)
	add_child(UiTheme.spacer(Vector2(0, 10)))

	# Titre
	_title_panel = PanelContainer.new()
	_title_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_title_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title_panel.add_theme_stylebox_override("panel", UiTheme.box(Color(1, 1, 1, 0.95), 26, 6, Color.WHITE, 10, Palette.SHADOW_STRONG, 36, 6))
	_title = UiTheme.label("ZONE SÛRE", 92, Palette.BLUE, "title", -3)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_panel.add_child(_title)
	add_child(_title_panel)

	# Consigne (bandeau bleu nuit collé sous le titre)
	_instruction_panel = PanelContainer.new()
	_instruction_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_instruction_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var instr_style := UiTheme.box(Palette.NAVY_DEEP, 20, 0, Color.WHITE, 6, Palette.SHADOW, 26, 13)
	instr_style.corner_radius_top_left = 0
	instr_style.corner_radius_top_right = 0
	_instruction_panel.add_theme_stylebox_override("panel", instr_style)
	_instruction = UiTheme.label("Vite, rejoins une zone bleue !", 25, Color.WHITE, "body")
	_instruction.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_instruction_panel.add_child(_instruction)
	add_child(_instruction_panel)
	add_child(UiTheme.spacer(Vector2(0, 22)))

	# Chrono : anneau + carte « temps restant »
	var timer_row := UiTheme.hbox(18)
	timer_row.alignment = BoxContainer.ALIGNMENT_CENTER
	timer_row.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_timer = TimerRing.new()
	timer_row.add_child(_timer)
	var copy := UiTheme.panel(UiTheme.box(Color(1, 1, 1, 0.9), 18, 4, Color.WHITE, 6, Palette.SHADOW, 18, 16))
	copy.custom_minimum_size = Vector2(230, 0)
	copy.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var copy_col := UiTheme.vbox(10)
	copy.add_child(copy_col)
	_timer_caption = UiTheme.label("TEMPS RESTANT", 13, Palette.MUTED, "black", 2)
	copy_col.add_child(_timer_caption)
	_track_bg = Panel.new()
	_track_bg.custom_minimum_size = Vector2(0, 14)
	_track_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_track_bg.add_theme_stylebox_override("panel", UiTheme.box(Color("#dae3ee"), 8))
	copy_col.add_child(_track_bg)
	_track_fill = Panel.new()
	_track_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_track_fill.add_theme_stylebox_override("panel", UiTheme.box(Palette.BLUE, 8))
	_track_bg.add_child(_track_fill)
	timer_row.add_child(copy)
	add_child(timer_row)
	add_child(UiTheme.spacer(Vector2(0, 16)))

	_prompt = PromptPanel.new()
	add_child(_prompt)
	add_child(UiTheme.spacer(Vector2(0, 12)))

	_result = PanelContainer.new()
	_result.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_result.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_result_label = UiTheme.label("", 18, Color.WHITE, "black", 2)
	_result.add_child(_result_label)
	_result.visible = false
	add_child(_result)
	resized.connect(func() -> void: pivot_offset = Vector2(size.x * 0.5, 0.0))


func show_challenge(entry: Dictionary, instruction: String, number: int) -> void:
	var family := int(entry.get("family", 0))
	_accent = ChallengeCatalog.family_color(family)
	var family_info := ChallengeCatalog.family(family)
	_meta.add_theme_stylebox_override("panel", UiTheme.box(_accent, 99, 3, Color.WHITE, 5, _accent.darkened(0.35), 16, 8))
	_meta_number.text = "DÉFI %02d" % number
	_meta_family.text = str(family_info["tag"])
	_title.text = str(entry.get("title", "DÉFI"))
	_title.add_theme_color_override("font_color", _accent)
	UiTheme.text_shadow(_title, _accent.lerp(Color.WHITE, 0.7), 4)
	_instruction.text = instruction
	_timer.accent = _accent
	_timer.progress = 1.0
	_timer.urgent = false
	_timer.set_seconds(7)
	_timer_caption.text = "PRÉPARE-TOI…"
	(_track_fill.get_theme_stylebox("panel") as StyleBoxFlat).bg_color = _accent
	_result.visible = false
	set_compact(false)
	# Animation « title-pop » de la maquette
	_title_panel.pivot_offset = _title_panel.size * 0.5
	_title_panel.scale = Vector2(0.8, 0.8)
	_title_panel.rotation = deg_to_rad(-3.0)
	_title_panel.modulate.a = 0.0
	var tw := _title_panel.create_tween().set_parallel(true)
	tw.tween_property(_title_panel, "scale", Vector2.ONE, 0.46).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(_title_panel, "rotation", 0.0, 0.46).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(_title_panel, "modulate:a", 1.0, 0.2)


func set_time(remaining: float, total: float) -> void:
	var ratio := clampf(remaining / maxf(total, 0.01), 0.0, 1.0)
	_timer.progress = ratio
	_timer.set_seconds(ceili(remaining))
	_timer.urgent = remaining <= 3.0 and remaining > 0.0
	_track_fill.size = Vector2(_track_bg.size.x * ratio, _track_bg.size.y)


func on_play_started() -> void:
	_timer_caption.text = "TEMPS RESTANT"
	set_compact(true)


func set_compact(compact: bool) -> void:
	if compact == _compact:
		return
	_compact = compact
	# Pendant le jeu, on libère la vue : la consigne reste dans le bandeau du bas
	_instruction_panel.visible = not compact
	pivot_offset = Vector2(size.x * 0.5, 0.0)
	var target := Vector2(0.66, 0.66) if compact else Vector2.ONE
	create_tween().tween_property(self, "scale", target, 0.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func show_prompt(spec: Dictionary) -> void:
	_prompt.show_spec(spec)


func show_result(summary: Dictionary) -> void:
	var successes: Array = summary.get("successes", [])
	var fails: Array = summary.get("fails", [])
	var text := ""
	var bg := Palette.GREEN
	var lip := Palette.GREEN_DARK
	if bool(summary.get("protected", false)):
		text = "TOUT LE MONDE A RATÉ : PERSONNE NE PERD DE VIE !"
		bg = Palette.ORANGE
		lip = Palette.ORANGE_DARK
	elif fails.is_empty():
		text = "SANS FAUTE !  TOUT LE MONDE PASSE"
	elif successes.is_empty():
		text = "OUPS !  PERSONNE N'A RÉUSSI"
		bg = Palette.CORAL
		lip = Palette.CORAL_DARK
	else:
		text = "%d RÉUSSITE%s  ·  %d ÉCHEC%s" % [successes.size(), "S" if successes.size() > 1 else "", fails.size(), "S" if fails.size() > 1 else ""]
		if fails.size() > successes.size():
			bg = Palette.CORAL
			lip = Palette.CORAL_DARK
	_result_label.text = text
	_result.add_theme_stylebox_override("panel", UiTheme.box(bg, 99, 3, Color.WHITE, 5, lip, 20, 10))
	_result.visible = true
	_result.pivot_offset = _result.size * 0.5
	_result.scale = Vector2(0.5, 0.5)
	_result.create_tween().tween_property(_result, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	set_compact(false)
