class_name MainMenu
extends Control
## Menu principal, reprise fidèle de la « présentation » de la maquette Figma :
## Accueil · Le concept · Gameplay · Les défis · Multijoueur.

enum Page { HOME, CONCEPT, GAMEPLAY, CHALLENGES, MODES }

const NAV := [
	{"page": Page.HOME, "label": "Accueil", "index": "00"},
	{"page": Page.CONCEPT, "label": "Le concept", "index": "01"},
	{"page": Page.GAMEPLAY, "label": "Gameplay", "index": "02"},
	{"page": Page.CHALLENGES, "label": "Les défis", "index": "03"},
	{"page": Page.MODES, "label": "Multijoueur", "index": "04"},
]

var _page_holder: Control
var _current_page: Control
var _tabs: Array[Button] = []
var _dots: Array[Button] = []
var _settings: SettingsPanel
var _background_mat: ShaderMaterial
var _page := -1
var _first_focus: Control


func _ready() -> void:
	theme = UiTheme.get_theme()
	_build_background()
	_page_holder = Control.new()
	_page_holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	_page_holder.offset_top = 100
	_page_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_page_holder)
	_build_nav()
	_build_page_switcher()
	_settings = SettingsPanel.new()
	_settings.closed.connect(func() -> void:
		if _first_focus:
			_first_focus.grab_focus())
	add_child(_settings)
	Audio.play_music("music_menu")
	show_page(Session.menu_page)


func _unhandled_input(event: InputEvent) -> void:
	if _settings.visible:
		return
	if event is InputEventKey and event.is_pressed() and not event.is_echo():
		var key := (event as InputEventKey).physical_keycode
		if key == KEY_PAGEDOWN:
			show_page(mini(_page + 1, Page.MODES))
		elif key == KEY_PAGEUP:
			show_page(maxi(_page - 1, Page.HOME))
	if event is InputEventJoypadButton and event.is_pressed():
		var b := (event as InputEventJoypadButton).button_index
		if b == JOY_BUTTON_RIGHT_SHOULDER:
			show_page(mini(_page + 1, Page.MODES))
		elif b == JOY_BUTTON_LEFT_SHOULDER:
			show_page(maxi(_page - 1, Page.HOME))


func show_page(page: int) -> void:
	if page == _page:
		return
	_page = page
	if _current_page:
		_current_page.queue_free()
	_first_focus = null
	match page:
		Page.CONCEPT:
			_current_page = _page_concept()
		Page.GAMEPLAY:
			_current_page = _page_gameplay()
		Page.CHALLENGES:
			_current_page = _page_challenges()
		Page.MODES:
			_current_page = _page_modes()
		_:
			_current_page = _page_home()
	_page_holder.add_child(_current_page)
	# Animation d'entrée « page-enter » de la maquette
	_current_page.modulate.a = 0.0
	_current_page.position.y = 14.0
	var tw := _current_page.create_tween().set_parallel(true)
	tw.tween_property(_current_page, "modulate:a", 1.0, 0.44).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(_current_page, "position:y", 0.0, 0.44).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	for i in _tabs.size():
		_style_tab(_tabs[i], i == page)
		_style_dot(_dots[i], i == page)
	if _first_focus:
		_first_focus.call_deferred("grab_focus")
	_background_mat.set_shader_parameter("show_disc", 1.0 if page == Page.HOME else 0.0)


# ---------------------------------------------------------------------------
# Cadre commun
# ---------------------------------------------------------------------------

func _build_background() -> void:
	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_background_mat = ShaderMaterial.new()
	_background_mat.shader = load("res://shaders/menu_background.gdshader")
	bg.material = _background_mat
	bg.resized.connect(func() -> void: _background_mat.set_shader_parameter("rect_size", bg.size))
	add_child(bg)


func _build_nav() -> void:
	var bar := PanelContainer.new()
	bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	bar.offset_bottom = 100
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.973, 0.984, 1.0, 0.86)
	style.border_width_bottom = 1
	style.border_color = Color(0.125, 0.247, 0.431, 0.08)
	style.content_margin_left = 76
	style.content_margin_right = 76
	bar.add_theme_stylebox_override("panel", style)
	add_child(bar)
	var row := UiTheme.hbox(14)
	bar.add_child(row)
	row.add_child(_brand(46.0, 30, 20))
	row.add_child(UiTheme.spacer(Vector2.ZERO, true))

	var gear := Button.new()
	gear.custom_minimum_size = Vector2(54, 54)
	gear.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	gear.tooltip_text = "Réglages"
	for state in ["normal", "hover", "pressed", "focus"]:
		var sb := UiTheme.box(Palette.PILL_BG if state != "hover" else Color("#dde9f6"), 16, 3 if state == "focus" else 0, Palette.BLUE)
		gear.add_theme_stylebox_override(state, sb)
	var gear_icon := GlyphIcon.new("gear", Palette.MUTED, 30.0)
	gear_icon.position = Vector2(12, 12)
	gear.add_child(gear_icon)
	gear.pressed.connect(func() -> void: _settings.open())
	UiTheme.add_juice(gear)
	row.add_child(gear)

	var play := UiTheme.button("JOUER", Palette.CORAL, Palette.CORAL_DARK, Color.WHITE, 16, 24, 14)
	play.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	play.pressed.connect(func() -> void: Session.goto_lobby())
	row.add_child(play)

	# Onglets centrés
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_TOP_WIDE)
	center.offset_bottom = 100
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	var tabs_bg := UiTheme.panel(UiTheme.box(Palette.PILL_BG, 99, 0, Color.WHITE, 0, Color.TRANSPARENT, 7, 7))
	center.add_child(tabs_bg)
	var tabs := UiTheme.hbox(4)
	tabs_bg.add_child(tabs)
	for item in NAV:
		var tab := Button.new()
		tab.text = str(item["label"])
		tab.add_theme_font_override("font", UiTheme.font("body"))
		tab.add_theme_font_size_override("font_size", 18)
		var page_id := int(item["page"])
		tab.pressed.connect(func() -> void: show_page(page_id))
		tab.mouse_entered.connect(func() -> void: Audio.play("ui_hover"))
		tabs.add_child(tab)
		_tabs.append(tab)


func _style_tab(tab: Button, active: bool) -> void:
	var bg := Color.WHITE if active else Color.TRANSPARENT
	var fg := Palette.BLUE if active else Color("#73829f")
	var normal := UiTheme.box(bg, 99, 0, Color.WHITE, 3 if active else 0, Color(0.16, 0.28, 0.46, 0.12), 22, 12)
	tab.add_theme_stylebox_override("normal", normal)
	tab.add_theme_stylebox_override("hover", UiTheme.box(Color.WHITE if active else Color(1, 1, 1, 0.5), 99, 0, Color.WHITE, 0, Color.TRANSPARENT, 22, 12))
	tab.add_theme_stylebox_override("pressed", normal)
	tab.add_theme_stylebox_override("focus", UiTheme.box(Color.TRANSPARENT, 99, 3, Palette.BLUE, 0, Color.TRANSPARENT, 22, 12))
	tab.add_theme_color_override("font_color", fg)
	tab.add_theme_color_override("font_hover_color", Palette.NAVY if not active else Palette.BLUE)
	tab.add_theme_color_override("font_pressed_color", fg)
	tab.add_theme_color_override("font_focus_color", fg)


func _build_page_switcher() -> void:
	var holder := Control.new()
	holder.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(holder)
	var pill := UiTheme.panel(UiTheme.box(Color(1, 1, 1, 0.78), 99, 0, Color.WHITE, 6, Color(0.14, 0.27, 0.46, 0.13), 9, 9))
	holder.add_child(pill)
	var col := UiTheme.vbox(9)
	pill.add_child(col)
	for item in NAV:
		var dot := Button.new()
		dot.text = str(item["index"])
		dot.custom_minimum_size = Vector2(40, 40)
		dot.focus_mode = Control.FOCUS_NONE
		dot.add_theme_font_override("font", UiTheme.font("title"))
		dot.add_theme_font_size_override("font_size", 12)
		var page_id := int(item["page"])
		dot.pressed.connect(func() -> void: show_page(page_id))
		col.add_child(dot)
		_dots.append(dot)
	pill.resized.connect(func() -> void: pill.position = Vector2(-pill.size.x - 24, -pill.size.y * 0.5))


func _style_dot(dot: Button, active: bool) -> void:
	var bg := Palette.BLUE if active else Color.TRANSPARENT
	for state in ["normal", "hover", "pressed"]:
		dot.add_theme_stylebox_override(state, UiTheme.box(bg if state != "hover" or active else Palette.PILL_BG, 99))
	var fg := Color.WHITE if active else Color("#9aa8bc")
	dot.add_theme_color_override("font_color", fg)
	dot.add_theme_color_override("font_hover_color", fg if active else Palette.NAVY)
	dot.add_theme_color_override("font_pressed_color", fg)


func _brand(mark_size: float, title_size: int, sub_size: int) -> Control:
	var row := UiTheme.hbox(12)
	row.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var mark := BrandMark.new(mark_size)
	mark.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(mark)
	var col := UiTheme.vbox(-4)
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_child(UiTheme.label("TURBO", title_size, Palette.NAVY, "title", -1))
	col.add_child(UiTheme.label("DÉFIS", sub_size, Palette.BLUE, "title", 2))
	row.add_child(col)
	return row


# ---------------------------------------------------------------------------
# Briques réutilisables des pages
# ---------------------------------------------------------------------------

func _page_root() -> MarginContainer:
	var m := MarginContainer.new()
	m.set_anchors_preset(Control.PRESET_FULL_RECT)
	m.add_theme_constant_override("margin_left", 130)
	m.add_theme_constant_override("margin_right", 130)
	m.add_theme_constant_override("margin_top", 52)
	m.add_theme_constant_override("margin_bottom", 50)
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return m


func _eyebrow(number: String, text: String) -> Control:
	var row := UiTheme.hbox(14)
	var tag := UiTheme.panel(UiTheme.box(Palette.BLUE, 10, 0, Color.WHITE, 4, Palette.BLUE_DARK, 12, 6))
	tag.add_child(UiTheme.label(number, 14, Color.WHITE, "black", 2))
	row.add_child(tag)
	row.add_child(UiTheme.label(text, 15, Color("#7182a2"), "black", 3))
	return row


func _headline(line1: String, line2: String, size: int) -> Control:
	var col := UiTheme.vbox(-int(size * 0.14))
	col.add_child(UiTheme.label(line1, size, Palette.NAVY, "title", -int(size * 0.05)))
	col.add_child(UiTheme.label(line2, size, Palette.BLUE, "title", -int(size * 0.05)))
	return col


func _paragraph(text: String, size: int = 19, width: float = 640.0, color: Color = Color("#697895")) -> Label:
	var l := UiTheme.label(text, size, color, "body_bold")
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(width, 0)
	l.add_theme_constant_override("line_spacing", 6)
	return l


func _card(bg: Color = Color(1, 1, 1, 0.82), radius: int = 24, lip: Color = Palette.LINE, pad: int = 26) -> PanelContainer:
	return UiTheme.panel(UiTheme.box(bg, radius, 4, Color.WHITE, 8, lip, pad, pad))


## Rend une carte cliquable (souris, clavier et manette).
func _make_clickable(card: Control, callback: Callable) -> void:
	_ignore_mouse_recursive(card)
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	card.focus_mode = Control.FOCUS_ALL
	card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	UiTheme.add_juice(card)
	card.gui_input.connect(func(event: InputEvent) -> void:
		var click := event is InputEventMouseButton and (event as InputEventMouseButton).pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT
		if click or event.is_action_pressed("ui_accept"):
			Audio.play("ui_click")
			callback.call()
			card.accept_event())


func _ignore_mouse_recursive(node: Node) -> void:
	for child in node.get_children():
		if child is Control:
			(child as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
		_ignore_mouse_recursive(child)


func _float_loop(node: Control, amplitude: float, duration: float, delay: float = 0.0) -> void:
	var base := node.position.y
	var tw := node.create_tween().set_loops()
	tw.tween_interval(delay)
	tw.tween_property(node, "position:y", base - amplitude, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(node, "position:y", base, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


# ---------------------------------------------------------------------------
# 00 — ACCUEIL
# ---------------------------------------------------------------------------

func _page_home() -> Control:
	var root := _page_root()
	root.add_theme_constant_override("margin_left", 120)
	root.add_theme_constant_override("margin_right", 110)
	var row := UiTheme.hbox(70)
	root.add_child(row)

	var copy := UiTheme.vbox(0)
	copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	copy.size_flags_stretch_ratio = 0.9
	copy.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(copy)
	copy.add_child(_eyebrow("NOUVEAU", "PARTY GAME 3D · 2 À 10 JOUEURS"))
	copy.add_child(UiTheme.spacer(Vector2(0, 26)))
	copy.add_child(_headline("DIX SECONDES.", "UN NOUVEAU DÉFI.", 94))
	copy.add_child(UiTheme.spacer(Vector2(0, 24)))
	copy.add_child(_paragraph("Un jeu d'arcade multijoueur où chaque épreuve bouleverse les règles. Observe, réagis et survis au chaos jusqu'à la dernière seconde.", 21, 620.0))
	copy.add_child(UiTheme.spacer(Vector2(0, 36)))
	var actions := UiTheme.hbox(14)
	var play := UiTheme.button("JOUER MAINTENANT", Palette.BLUE, Palette.BLUE_DARK, Color.WHITE, 17)
	play.pressed.connect(func() -> void: Session.goto_lobby())
	actions.add_child(play)
	var discover := UiTheme.secondary_button("DÉCOUVRIR LE GAMEPLAY", 17)
	discover.pressed.connect(func() -> void: show_page(Page.GAMEPLAY))
	actions.add_child(discover)
	copy.add_child(actions)
	_first_focus = play
	copy.add_child(UiTheme.spacer(Vector2(0, 52)))
	var stats := UiTheme.hbox(48)
	stats.add_child(_stat("10", "SECONDES\nPAR DÉFI"))
	stats.add_child(_stat(str(ChallengeCatalog.entries().size()), "ÉPREUVES\nDIFFÉRENTES"))
	stats.add_child(_stat("10", "JOUEURS\nEN SIMULTANÉ"))
	copy.add_child(stats)

	var visual := Control.new()
	visual.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	visual.size_flags_stretch_ratio = 1.1
	visual.custom_minimum_size = Vector2(0, 680)
	visual.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	visual.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(visual)
	var image := RoundedImage.new("res://assets/textures/arena.png", 0.03)
	image.set_anchors_preset(Control.PRESET_FULL_RECT)
	image.offset_left = 24
	image.offset_top = 20
	image.offset_bottom = -20
	visual.add_child(image)

	# Chaque étiquette flotte à l'intérieur d'un support positionné, pour que
	# l'animation ne se batte pas avec le placement.
	var tag_one := _float_tag("01", "ZONE SÛRE", Palette.BLUE, -4.0)
	var holder_one := UiTheme.spacer()
	visual.add_child(holder_one)
	holder_one.add_child(tag_one)
	holder_one.position = Vector2(-28, 90)
	var tag_two := _float_tag("+400", "SUPER !", Palette.GREEN, 4.0)
	var holder_two := UiTheme.spacer()
	visual.add_child(holder_two)
	holder_two.add_child(tag_two)
	visual.resized.connect(func() -> void:
		holder_two.position = Vector2(visual.size.x - tag_two.size.x + 10, visual.size.y * 0.74))
	_float_loop(tag_one, 10.0, 2.0)
	_float_loop(tag_two, 10.0, 2.0, 0.8)

	var badge := HeroTimer.new()
	visual.add_child(badge)
	visual.resized.connect(func() -> void: badge.position = Vector2(visual.size.x - 150, 40))
	return root


func _stat(value: String, caption: String) -> Control:
	var row := UiTheme.hbox(12)
	row.add_child(UiTheme.label(value, 46, Palette.NAVY, "title"))
	var cap := UiTheme.label(caption, 12, Color("#94a0b6"), "black", 2)
	cap.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(cap)
	return row


func _float_tag(big: String, small: String, color: Color, angle: float) -> PanelContainer:
	var tag := UiTheme.panel(UiTheme.box(color, 18, 5, Color.WHITE, 8, Color(0.12, 0.25, 0.47, 0.22), 18, 12))
	var row := UiTheme.hbox(12)
	tag.add_child(row)
	row.add_child(UiTheme.label(big, 30, Color.WHITE, "title"))
	var s := UiTheme.label(small, 14, Color.WHITE, "black", 2)
	s.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(s)
	tag.rotation = deg_to_rad(angle)
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return tag


# ---------------------------------------------------------------------------
# 01 — LE CONCEPT
# ---------------------------------------------------------------------------

func _page_concept() -> Control:
	var root := _page_root()
	var col := UiTheme.vbox(0)
	root.add_child(col)
	col.add_child(_eyebrow("01", "LE CONCEPT"))
	col.add_child(UiTheme.spacer(Vector2(0, 18)))
	col.add_child(_headline("FACILE À COMPRENDRE.", "IMPOSSIBLE À PRÉVOIR.", 76))
	col.add_child(UiTheme.spacer(Vector2(0, 14)))
	col.add_child(_paragraph("Une règle unique structure toute l'expérience : toutes les dix secondes, le jeu change. Nouvelle consigne, nouvelle mécanique, aucun répit."))
	col.add_child(UiTheme.spacer(Vector2(0, 32)))

	var layout := UiTheme.hbox(26)
	layout.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(layout)
	var image_holder := Control.new()
	image_holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	image_holder.size_flags_stretch_ratio = 1.15
	image_holder.custom_minimum_size = Vector2(0, 380)
	image_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layout.add_child(image_holder)
	var image := RoundedImage.new("res://assets/textures/arena.png", 0.0)
	image.set_corner(9.0)
	image.set_anchors_preset(Control.PRESET_FULL_RECT)
	image_holder.add_child(image)
	var caption := UiTheme.panel(UiTheme.box(Color(0.137, 0.227, 0.412, 0.9), 16, 0, Color.WHITE, 0, Color.TRANSPARENT, 22, 14))
	var cap_col := UiTheme.vbox(3)
	caption.add_child(cap_col)
	cap_col.add_child(UiTheme.label("UNE ARÈNE", 12, Color("#80c9ff"), "black", 2))
	cap_col.add_child(UiTheme.label("DES POSSIBILITÉS INFINIES", 24, Color.WHITE, "title"))
	image_holder.add_child(caption)
	image_holder.resized.connect(func() -> void:
		caption.position = image_holder.size - caption.size - Vector2(30, 30))

	var pillars := UiTheme.vbox(14)
	pillars.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pillars.size_flags_stretch_ratio = 0.85
	layout.add_child(pillars)
	pillars.add_child(_pillar("01", Palette.BLUE, -4.0, "COMPRENDRE", "Une consigne courte apparaît. Tu as moins de deux secondes pour l'assimiler."))
	pillars.add_child(_pillar("02", Palette.CORAL, 3.0, "AGIR", "L'arène se transforme. Position, mémoire et réflexes font la différence."))
	pillars.add_child(_pillar("03", Palette.GREEN, 0.0, "S'ADAPTER", "Pas de pause : le défi suivant démarre immédiatement avec une nouvelle règle."))

	col.add_child(UiTheme.spacer(Vector2(0, 26)))
	var band := UiTheme.panel(UiTheme.box(Palette.NAVY, 20, 0, Color.WHITE, 0, Color.TRANSPARENT, 30, 24))
	var band_row := UiTheme.hbox(30)
	band.add_child(band_row)
	var band_tag := UiTheme.label("LA PROMESSE", 14, Palette.YELLOW, "black", 3)
	band_tag.custom_minimum_size = Vector2(180, 0)
	band_tag.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	band_row.add_child(band_tag)
	var promise := UiTheme.label("Chaque partie raconte une histoire différente, faite de retournements, de rivalités et de victoires à la dernière seconde.", 23, Color.WHITE, "title_semi")
	promise.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	promise.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	band_row.add_child(promise)
	col.add_child(band)
	return root


func _pillar(number: String, color: Color, angle: float, title: String, text: String) -> Control:
	var card := _card(Color(1, 1, 1, 0.78), 22, Color("#e1eaf3"), 22)
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var row := UiTheme.hbox(20)
	card.add_child(row)
	var num := UiTheme.panel(UiTheme.box(color, 16, 0, Color.WHITE, 4, color.darkened(0.3)))
	num.custom_minimum_size = Vector2(62, 62)
	num.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	num.rotation = deg_to_rad(angle)
	var n := UiTheme.label(number, 24, Color.WHITE, "title")
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	n.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	num.add_child(n)
	row.add_child(num)
	var texts := UiTheme.vbox(6)
	texts.alignment = BoxContainer.ALIGNMENT_CENTER
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texts.add_child(UiTheme.label(title, 26, Palette.INK, "title"))
	var p := _paragraph(text, 16, 360.0, Color("#7b879d"))
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texts.add_child(p)
	row.add_child(texts)
	return card


# ---------------------------------------------------------------------------
# 02 — GAMEPLAY
# ---------------------------------------------------------------------------

func _page_gameplay() -> Control:
	var root := _page_root()
	var col := UiTheme.vbox(0)
	root.add_child(col)
	var intro := UiTheme.hbox(50)
	var left := UiTheme.vbox(18)
	left.add_child(_eyebrow("02", "LA BOUCLE DE GAMEPLAY"))
	left.add_child(_headline("10 SECONDES", "CHRONO.", 76))
	intro.add_child(left)
	intro.add_child(UiTheme.spacer(Vector2.ZERO, true))
	var p := _paragraph("Un rythme conçu pour ne jamais laisser retomber la tension. Chaque seconde a une fonction claire.", 18, 420.0)
	p.size_flags_vertical = Control.SIZE_SHRINK_END
	intro.add_child(p)
	col.add_child(intro)
	col.add_child(UiTheme.spacer(Vector2(0, 36)))

	var steps := [
		{"time": "0—1,5", "title": "LIS", "text": "La nouvelle consigne surgit à l'écran. Le décor apparaît.", "color": Palette.BLUE},
		{"time": "1,5—8,5", "title": "JOUE", "text": "L'arène s'anime. Réagis plus vite que les autres.", "color": Palette.CORAL},
		{"time": "8,5—10", "title": "RÉSULTAT", "text": "Les réussites et les erreurs sont révélées.", "color": Palette.PURPLE},
		{"time": "10+", "title": "RECOMMENCE", "text": "Un nouveau défi remplace immédiatement le précédent.", "color": Palette.GREEN},
	]
	var timeline := UiTheme.hbox(16)
	for i in steps.size():
		var step: Dictionary = steps[i]
		var c: Color = step["color"]
		var card := _card(Color(1, 1, 1, 0.84), 24, Palette.LINE, 24)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.custom_minimum_size = Vector2(0, 230)
		var cc := UiTheme.vbox(8)
		card.add_child(cc)
		var top := UiTheme.hbox(6)
		top.add_child(UiTheme.label(str(step["time"]), 40, c, "title", -1))
		var sec := UiTheme.label("SEC", 14, c, "title")
		sec.size_flags_vertical = Control.SIZE_SHRINK_END
		top.add_child(sec)
		top.add_child(UiTheme.spacer(Vector2.ZERO, true))
		top.add_child(UiTheme.label("0%d" % (i + 1), 15, Color("#aab6c8"), "title"))
		cc.add_child(top)
		cc.add_child(UiTheme.spacer(Vector2(0, 34)))
		var dot := ShapeIcon.new("circle", c, 20.0)
		dot.outline_color = Color.WHITE
		cc.add_child(dot)
		cc.add_child(UiTheme.label(str(step["title"]), 30, Palette.INK, "title"))
		cc.add_child(_paragraph(str(step["text"]), 15, 250.0, Color("#7d8aa1")))
		timeline.add_child(card)
	col.add_child(timeline)
	col.add_child(UiTheme.spacer(Vector2(0, 24)))

	var stakes := UiTheme.hbox(16)
	stakes.add_child(_stake_card(Palette.CORAL, "SYSTÈME DE SURVIE", "3 VIES.\nPAS UNE DE PLUS.", "Une erreur coûte une vie. Les joueurs éliminés deviennent des fantômes qui peuvent encore perturber l'arène.", "lives"))
	stakes.add_child(_stake_card(Palette.PURPLE, "PRISE DE RISQUE", "JOUE LA SÉCURITÉ\nOU VISE LE BONUS.", "Une étoile ×2 apparaît parfois près du bord : elle double tes points… si tu ne tombes pas.", "bonus"))
	stakes.add_child(_controls_card())
	col.add_child(stakes)
	return root


func _stake_card(color: Color, kicker: String, title: String, text: String, decoration: String) -> Control:
	var card := UiTheme.panel(UiTheme.box(color, 26, 0, Color.WHITE, 0, Color.TRANSPARENT, 30, 26))
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.custom_minimum_size = Vector2(0, 230)
	var holder := Control.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(holder)
	var col := UiTheme.vbox(10)
	col.set_anchors_preset(Control.PRESET_FULL_RECT)
	holder.add_child(col)
	col.add_child(UiTheme.label(kicker, 12, Color(1, 1, 1, 0.8), "black", 3))
	col.add_child(UiTheme.label(title, 34, Color.WHITE, "title", -1))
	var p := _paragraph(text, 15, 380.0, Color(1, 1, 1, 0.85))
	col.add_child(p)
	if decoration == "lives":
		var hearts := UiTheme.hbox(8)
		for i in 3:
			hearts.add_child(ShapeIcon.new("heart", Color.WHITE, 34.0))
		holder.add_child(hearts)
		holder.resized.connect(func() -> void: hearts.position = Vector2(holder.size.x - 120, 0))
	else:
		var bubble := UiTheme.panel(UiTheme.box(Color.WHITE, 99, 6, Palette.YELLOW))
		bubble.custom_minimum_size = Vector2(84, 84)
		bubble.rotation = deg_to_rad(7.0)
		var x2 := UiTheme.label("×2", 32, color, "title")
		x2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		x2.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		bubble.add_child(x2)
		holder.add_child(bubble)
		holder.resized.connect(func() -> void: bubble.position = Vector2(holder.size.x - 90, -6))
	return card


func _controls_card() -> Control:
	var card := _card(Color.WHITE, 26, Palette.LINE, 28)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var col := UiTheme.vbox(10)
	card.add_child(col)
	col.add_child(UiTheme.label("COMMANDES", 12, Palette.MUTED, "black", 3))
	col.add_child(UiTheme.label("CLAVIER OU MANETTE.", 30, Palette.INK, "title", -1))
	for line in [
		["CLAVIER 1", KeyboardController.help_text(0)],
		["CLAVIER 2", KeyboardController.help_text(1)],
		["MANETTE", "STICK · SAUT : A · ACTION : X / B / RB"],
	]:
		var item: Array = line
		var row := UiTheme.vbox(2)
		row.add_child(UiTheme.label(str(item[0]), 12, Palette.BLUE, "black", 2))
		var l := UiTheme.label(str(item[1]), 14, Palette.INK, "body_bold")
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(380, 0)
		row.add_child(l)
		col.add_child(row)
	return card


# ---------------------------------------------------------------------------
# 03 — LES DÉFIS
# ---------------------------------------------------------------------------

func _page_challenges() -> Control:
	var root := _page_root()
	var col := UiTheme.vbox(0)
	root.add_child(col)
	var intro := UiTheme.hbox(50)
	var left := UiTheme.vbox(18)
	left.add_child(_eyebrow("03", "LES FAMILLES D'ÉPREUVES"))
	left.add_child(_headline("TOUJOURS COURT.", "JAMAIS PAREIL.", 76))
	intro.add_child(left)
	intro.add_child(UiTheme.spacer(Vector2.ZERO, true))
	var p := _paragraph("Six mécaniques principales qui se combinent avec des modificateurs aléatoires et quatre modes de jeu.", 18, 430.0)
	p.size_flags_vertical = Control.SIZE_SHRINK_END
	intro.add_child(p)
	col.add_child(intro)
	col.add_child(UiTheme.spacer(Vector2(0, 30)))

	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 16)
	grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i in ChallengeCatalog.FAMILIES.size():
		grid.add_child(_family_card(i))
	col.add_child(grid)
	col.add_child(UiTheme.spacer(Vector2(0, 22)))

	var formula := UiTheme.panel(UiTheme.box(Palette.NAVY, 20, 0, Color.WHITE, 0, Color.TRANSPARENT, 24, 20))
	var row := UiTheme.hbox(22)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	formula.add_child(row)
	var parts := [["1 DÉFI", Color.WHITE], ["+", Palette.YELLOW], ["1 MODIFICATEUR", Color.WHITE], ["+", Palette.YELLOW], ["1 MODE", Color.WHITE], ["=", Palette.YELLOW], ["DES CENTAINES DE COMBINAISONS", Color("#63d45b")]]
	for part in parts:
		var item: Array = part
		var font_size := 32 if str(item[0]).length() == 1 else 19
		row.add_child(UiTheme.label(str(item[0]), font_size, item[1], "title", 1))
	col.add_child(formula)
	return root


func _family_card(index: int) -> Control:
	var family := ChallengeCatalog.family(index)
	var color: Color = family["color"]
	var card := _card(Color(1, 1, 1, 0.84), 24, Palette.LINE, 24)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.custom_minimum_size = Vector2(530, 250)
	card.clip_contents = true
	var holder := Control.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(holder)
	var big := UiTheme.label("0%d" % (index + 1), 130, Color(color.r, color.g, color.b, 0.11), "title")
	holder.add_child(big)
	holder.resized.connect(func() -> void: big.position = Vector2(holder.size.x - 150, holder.size.y - 120))
	var col := UiTheme.vbox(8)
	col.set_anchors_preset(Control.PRESET_FULL_RECT)
	holder.add_child(col)
	var top := UiTheme.hbox(10)
	var icon_box := UiTheme.panel(UiTheme.box(color, 16, 0, Color.WHITE, 4, color.darkened(0.3)))
	icon_box.custom_minimum_size = Vector2(56, 56)
	icon_box.rotation = deg_to_rad(-4.0)
	icon_box.add_child(ShapeIcon.new(str(family["icon"]), Color.WHITE, 56.0))
	top.add_child(icon_box)
	top.add_child(UiTheme.spacer(Vector2.ZERO, true))
	var count := ChallengeCatalog.count_in_family(index)
	top.add_child(UiTheme.label("%d DÉFI%s" % [count, "S" if count > 1 else ""], 12, Color("#9aa8be"), "black", 2))
	col.add_child(top)
	col.add_child(UiTheme.spacer(Vector2(0, 4)))
	col.add_child(UiTheme.label(str(family["tag"]), 12, color, "black", 3))
	col.add_child(UiTheme.label(str(family["title"]), 32, Palette.INK, "title"))
	col.add_child(_paragraph(str(family["copy"]), 15, 440.0, Color("#7b889f")))
	var chips := HFlowContainer.new()
	chips.add_theme_constant_override("h_separation", 6)
	chips.add_theme_constant_override("v_separation", 6)
	chips.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for title in ChallengeCatalog.titles_in_family(index):
		chips.add_child(UiTheme.pill(title, Color(color.r, color.g, color.b, 0.12), color.darkened(0.15), 11))
	col.add_child(chips)
	return card


# ---------------------------------------------------------------------------
# 04 — MULTIJOUEUR
# ---------------------------------------------------------------------------

func _page_modes() -> Control:
	var root := _page_root()
	var col := UiTheme.vbox(0)
	root.add_child(col)
	var intro := UiTheme.hbox(50)
	var left := UiTheme.vbox(18)
	left.add_child(_eyebrow("04", "L'EXPÉRIENCE MULTIJOUEUR"))
	left.add_child(_headline("ENSEMBLE.", "JUSQU'À LA FIN.", 76))
	intro.add_child(left)
	intro.add_child(UiTheme.spacer(Vector2.ZERO, true))
	var p := _paragraph("En local, sur un même écran : jusqu'à 2 claviers et 8 manettes, complétés par des bots. Choisis un mode pour lancer une partie.", 18, 470.0)
	p.size_flags_vertical = Control.SIZE_SHRINK_END
	intro.add_child(p)
	col.add_child(intro)
	col.add_child(UiTheme.spacer(Vector2(0, 30)))

	var showcase := UiTheme.hbox(16)
	col.add_child(showcase)
	var main_info := GameModeFactory.info("survie")
	var main := _main_mode_card(main_info)
	main.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main.size_flags_stretch_ratio = 1.05
	showcase.add_child(main)
	var side := UiTheme.vbox(14)
	side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	side.size_flags_stretch_ratio = 0.95
	showcase.add_child(side)
	var numbers := ["02", "03", "04"]
	var k := 0
	for info in GameModeFactory.MODES:
		if info["id"] == "survie":
			continue
		side.add_child(_side_mode_card(info, numbers[k]))
		k += 1

	col.add_child(UiTheme.spacer(Vector2(0, 24)))
	var cta := UiTheme.panel(UiTheme.box(Palette.YELLOW, 22, 0, Color.WHITE, 0, Color.TRANSPARENT, 30, 22))
	var cta_row := UiTheme.hbox(20)
	cta.add_child(cta_row)
	var cta_texts := UiTheme.vbox(4)
	cta_texts.add_child(UiTheme.label("PRÊT À ENTRER DANS L'ARÈNE ?", 13, Color("#243c6b"), "black", 3))
	cta_texts.add_child(UiTheme.label("CHOISIS TES JOUEURS ET C'EST PARTI.", 30, Color("#243c6b"), "title"))
	cta_row.add_child(cta_texts)
	cta_row.add_child(UiTheme.spacer(Vector2.ZERO, true))
	var go := UiTheme.button("LANCER UNE PARTIE", Palette.CORAL, Palette.CORAL_DARK, Color.WHITE, 17)
	go.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	go.pressed.connect(func() -> void: Session.goto_lobby())
	cta_row.add_child(go)
	col.add_child(cta)
	_first_focus = go
	return root


func _main_mode_card(info: Dictionary) -> Control:
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(0, 420)
	card.add_theme_stylebox_override("panel", UiTheme.box(Palette.NAVY, 30, 7, Color.WHITE, 14, Color(0.13, 0.25, 0.45, 0.17)))
	card.clip_contents = true
	var holder := Control.new()
	card.add_child(holder)
	var image := RoundedImage.new("res://assets/textures/arena.png", 0.0)
	image.set_corner(10.0)
	image.set_anchors_preset(Control.PRESET_FULL_RECT)
	holder.add_child(image)
	var shade := TextureRect.new()
	var gradient := Gradient.new()
	gradient.set_color(0, Color(0.114, 0.224, 0.424, 0.95))
	gradient.set_color(1, Color(0.114, 0.224, 0.424, 0.2))
	var gradient_tex := GradientTexture2D.new()
	gradient_tex.gradient = gradient
	gradient_tex.fill_from = Vector2(0, 0)
	gradient_tex.fill_to = Vector2(1, 0)
	shade.texture = gradient_tex
	shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shade.stretch_mode = TextureRect.STRETCH_SCALE
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	holder.add_child(shade)
	var content := UiTheme.vbox(14)
	content.set_anchors_preset(Control.PRESET_FULL_RECT)
	content.offset_left = 40
	content.offset_top = 38
	content.offset_right = -40
	content.offset_bottom = -34
	holder.add_child(content)
	var kicker := UiTheme.pill(str(info["kicker"]), Palette.CORAL, Color.WHITE, 12)
	kicker.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	content.add_child(kicker)
	var title := UiTheme.label("DERNIER\nEN JEU", 84, Color.WHITE, "title", -2)
	title.add_theme_constant_override("line_spacing", -22)
	content.add_child(title)
	content.add_child(_paragraph(str(info["copy"]), 17, 420.0, Color("#d4e1f2")))
	content.add_child(UiTheme.spacer(Vector2.ZERO, false, true))
	var bottom := UiTheme.hbox(0)
	var play := UiTheme.button("JOUER", Palette.CORAL, Palette.CORAL_DARK, Color.WHITE, 16, 26, 14)
	play.focus_mode = Control.FOCUS_NONE
	bottom.add_child(play)
	bottom.add_child(UiTheme.spacer(Vector2.ZERO, true))
	var pills := UiTheme.hbox(-10)
	var letters := ["N", "K", "M", "S", "A", "L", "R", "J"]
	for i in letters.size():
		var dot := UiTheme.panel(UiTheme.box(Palette.player_color(i), 99, 3, Color.WHITE))
		dot.custom_minimum_size = Vector2(48, 48)
		var l := UiTheme.label(str(letters[i]), 17, Color.WHITE, "title")
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		dot.add_child(l)
		pills.add_child(dot)
	pills.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bottom.add_child(pills)
	content.add_child(bottom)
	var mode_id := str(info["id"])
	_make_clickable(card, func() -> void: Session.goto_lobby(mode_id))
	return card


func _side_mode_card(info: Dictionary, number: String) -> Control:
	var color: Color = info["color"]
	var card := _card(Color(1, 1, 1, 0.84), 24, Palette.LINE, 24)
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var row := UiTheme.hbox(22)
	card.add_child(row)
	var num := UiTheme.panel(UiTheme.box(color, 16, 0, Color.WHITE, 4, color.darkened(0.3)))
	num.custom_minimum_size = Vector2(60, 60)
	num.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var n := UiTheme.label(number, 22, Color.WHITE, "title")
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	n.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	num.add_child(n)
	row.add_child(num)
	var texts := UiTheme.vbox(5)
	texts.alignment = BoxContainer.ALIGNMENT_CENTER
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texts.add_child(UiTheme.label(str(info["kicker"]), 11, color, "black", 3))
	texts.add_child(UiTheme.label(str(info["title"]), 28, Palette.INK, "title"))
	var p := _paragraph(str(info["copy"]), 15, 400.0, Color("#7b889f"))
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texts.add_child(p)
	row.add_child(texts)
	row.add_child(GlyphIcon.new("play", color, 30.0))
	var mode_id := str(info["id"])
	_make_clickable(card, func() -> void: Session.goto_lobby(mode_id))
	return card
