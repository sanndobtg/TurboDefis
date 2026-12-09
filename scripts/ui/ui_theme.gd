class_name UiTheme
extends RefCounted
## Thème graphique de l'interface, fidèle à la maquette Figma :
## polices Fredoka (titres) et Nunito (textes), coins très arrondis,
## bordures blanches épaisses et ombres « décalées » façon jouet.

const FONT_FILES := {
	"title": "res://assets/fonts/fredoka-latin-700-normal.woff",
	"title_semi": "res://assets/fonts/fredoka-latin-600-normal.woff",
	"title_medium": "res://assets/fonts/fredoka-latin-500-normal.woff",
	"body": "res://assets/fonts/nunito-latin-800-normal.woff",
	"body_bold": "res://assets/fonts/nunito-latin-700-normal.woff",
	"black": "res://assets/fonts/nunito-latin-900-normal.woff",
}

static var _fonts: Dictionary = {}
static var _theme: Theme


## Police (avec espacement des lettres optionnel, comme le letter-spacing CSS).
static func font(kind: String, spacing: int = 0) -> Font:
	var key := "%s:%d" % [kind, spacing]
	if _fonts.has(key):
		return _fonts[key]
	var base: Font = load(str(FONT_FILES.get(kind, FONT_FILES["body"])))
	var result: Font = base
	if spacing != 0:
		var variation := FontVariation.new()
		variation.base_font = base
		variation.spacing_glyph = spacing
		result = variation
	_fonts[key] = result
	return result


## Thème global (boutons, champs) appliqué à la racine de chaque écran.
static func get_theme() -> Theme:
	if _theme:
		return _theme
	var t := Theme.new()
	t.default_font = font("body")
	t.default_font_size = 22
	t.set_color("font_color", "Label", Palette.INK)
	t.set_color("font_color", "Button", Palette.WHITE)
	t.set_color("font_hover_color", "Button", Palette.WHITE)
	t.set_color("font_pressed_color", "Button", Palette.WHITE)
	t.set_color("font_focus_color", "Button", Palette.WHITE)
	var empty := StyleBoxEmpty.new()
	t.set_stylebox("focus", "Button", empty)
	# Curseurs (réglages)
	t.set_stylebox("slider", "HSlider", box(Palette.LINE, 8, 0, Color.WHITE, 0, Color.TRANSPARENT, 0, 6))
	t.set_stylebox("grabber_area", "HSlider", box(Palette.BLUE, 8, 0, Color.WHITE, 0, Color.TRANSPARENT, 0, 6))
	t.set_stylebox("grabber_area_highlight", "HSlider", box(Palette.BLUE, 8, 0, Color.WHITE, 0, Color.TRANSPARENT, 0, 6))
	_theme = t
	return t


## Boîte arrondie (équivalent d'un div CSS avec border-radius, border et box-shadow).
static func box(bg: Color, radius: int = 18, border: int = 0, border_color: Color = Color.WHITE,
		shadow_y: int = 0, shadow_color: Color = Palette.SHADOW, pad_h: int = 0, pad_v: int = -1) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(radius)
	sb.corner_detail = 10
	sb.anti_aliasing = true
	if border > 0:
		sb.set_border_width_all(border)
		sb.border_color = border_color
	if shadow_y != 0:
		sb.shadow_color = shadow_color
		sb.shadow_size = 1
		sb.shadow_offset = Vector2(0, shadow_y)
	var v := pad_h if pad_v < 0 else pad_v
	sb.content_margin_left = pad_h
	sb.content_margin_right = pad_h
	sb.content_margin_top = v
	sb.content_margin_bottom = v
	return sb


static func label(text: String, size: int, color: Color, kind: String = "body", spacing: int = 0) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", font(kind, spacing))
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


## Ajoute une ombre portée « dure » au texte (text-shadow: 0 3px 0).
static func text_shadow(l: Label, color: Color, offset_y: int = 3) -> void:
	l.add_theme_color_override("font_shadow_color", color)
	l.add_theme_constant_override("shadow_offset_x", 0)
	l.add_theme_constant_override("shadow_offset_y", offset_y)
	l.add_theme_constant_override("shadow_outline_size", 0)


static func outline(l: Label, color: Color, size: int) -> void:
	l.add_theme_color_override("font_outline_color", color)
	l.add_theme_constant_override("outline_size", size)


## Pastille (petite étiquette arrondie).
static func pill(text: String, bg: Color, fg: Color, size: int = 15, shadow: Color = Color.TRANSPARENT) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", box(bg, 99, 0, Color.WHITE, 3 if shadow.a > 0.0 else 0, shadow, 14, 7))
	p.add_child(label(text, size, fg, "black", 2))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p


## Bouton « jouet » : fond coloré + lèvre plus foncée en dessous.
static func button(text: String, bg: Color, lip: Color, fg: Color = Color.WHITE, size: int = 17, pad_h: int = 26, pad_v: int = 18) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_override("font", font("black", 2))
	b.add_theme_font_size_override("font_size", size)
	b.add_theme_color_override("font_color", fg)
	b.add_theme_color_override("font_hover_color", fg)
	b.add_theme_color_override("font_pressed_color", fg)
	b.add_theme_color_override("font_focus_color", fg)
	b.add_theme_color_override("font_disabled_color", Color(fg.r, fg.g, fg.b, 0.5))
	b.add_theme_stylebox_override("normal", box(bg, 16, 0, Color.WHITE, 6, lip, pad_h, pad_v))
	b.add_theme_stylebox_override("hover", box(bg.lightened(0.08), 16, 0, Color.WHITE, 8, lip, pad_h, pad_v))
	b.add_theme_stylebox_override("pressed", box(bg.darkened(0.05), 16, 0, Color.WHITE, 2, lip, pad_h, pad_v))
	b.add_theme_stylebox_override("disabled", box(bg.lerp(Color(0.8, 0.84, 0.9), 0.6), 16, 0, Color.WHITE, 4, lip.lerp(Color(0.7, 0.74, 0.8), 0.6), pad_h, pad_v))
	b.add_theme_stylebox_override("focus", box(Color.TRANSPARENT, 18, 4, Color(1, 1, 1, 0.85), 0, Color.TRANSPARENT, pad_h, pad_v))
	add_juice(b)
	return b


## Bouton blanc secondaire.
static func secondary_button(text: String, size: int = 17) -> Button:
	var b := button(text, Color.WHITE, Palette.LINE, Palette.NAVY_DEEP, size)
	b.add_theme_stylebox_override("normal", box(Color.WHITE, 16, 3, Palette.LINE, 5, Palette.LINE, 26, 18))
	b.add_theme_stylebox_override("hover", box(Color.WHITE, 16, 3, Palette.MUTED_LIGHT, 7, Palette.LINE, 26, 18))
	b.add_theme_stylebox_override("pressed", box(Palette.BG_ALT, 16, 3, Palette.LINE, 2, Palette.LINE, 26, 18))
	b.add_theme_stylebox_override("focus", box(Color.TRANSPARENT, 18, 4, Palette.BLUE, 0, Color.TRANSPARENT, 26, 18))
	return b


## Petits effets au survol / clic (léger grossissement + sons).
static func add_juice(control: Control) -> void:
	control.mouse_entered.connect(func() -> void:
		Audio.play("ui_hover")
		_pop(control, 1.04))
	control.mouse_exited.connect(func() -> void: _pop(control, 1.0))
	control.focus_entered.connect(func() -> void: _pop(control, 1.04))
	control.focus_exited.connect(func() -> void: _pop(control, 1.0))
	control.resized.connect(func() -> void: control.pivot_offset = control.size * 0.5)
	if control is BaseButton:
		(control as BaseButton).pressed.connect(func() -> void: Audio.play("ui_click"))


static func _pop(control: Control, target: float) -> void:
	if not control.is_inside_tree():
		return
	control.pivot_offset = control.size * 0.5
	var tw := control.create_tween()
	tw.tween_property(control, "scale", Vector2.ONE * target, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Conteneur avec marges.
static func margin(child: Control, left: int, top: int, right: int, bottom: int) -> MarginContainer:
	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_left", left)
	m.add_theme_constant_override("margin_top", top)
	m.add_theme_constant_override("margin_right", right)
	m.add_theme_constant_override("margin_bottom", bottom)
	m.add_child(child)
	return m


static func hbox(separation: int = 10) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", separation)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return h


static func vbox(separation: int = 10) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", separation)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return v


static func panel(style: StyleBox) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", style)
	return p


static func spacer(min_size: Vector2 = Vector2.ZERO, expand_h: bool = false, expand_v: bool = false) -> Control:
	var c := Control.new()
	c.custom_minimum_size = min_size
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if expand_h:
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if expand_v:
		c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	return c
