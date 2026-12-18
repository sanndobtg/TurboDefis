class_name PauseMenu
extends Control
## Menu de pause (Échap / P / Start).

signal resume_pressed
signal restart_pressed
signal menu_pressed

var _resume: Button


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false

	var dim := ColorRect.new()
	dim.color = Color(0.09, 0.14, 0.27, 0.62)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var card := UiTheme.panel(UiTheme.box(Color.WHITE, 32, 6, Color.WHITE, 12, Palette.SHADOW_STRONG, 56, 46))
	card.custom_minimum_size = Vector2(720, 0)
	center.add_child(card)
	var col := UiTheme.vbox(18)
	card.add_child(col)

	var kicker := UiTheme.pill("JEU EN PAUSE", Palette.BLUE, Color.WHITE, 14, Palette.BLUE_DARK)
	kicker.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(kicker)
	var title := UiTheme.label("ON SOUFFLE UN PEU…", 58, Palette.NAVY, "title", -2)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(title)

	_resume = UiTheme.button("REPRENDRE", Palette.BLUE, Palette.BLUE_DARK, Color.WHITE, 20)
	_resume.pressed.connect(func() -> void: resume_pressed.emit())
	col.add_child(_resume)
	var restart := UiTheme.secondary_button("RECOMMENCER LA PARTIE", 18)
	restart.pressed.connect(func() -> void: restart_pressed.emit())
	col.add_child(restart)
	var quit := UiTheme.button("MENU PRINCIPAL", Palette.CORAL, Palette.CORAL_DARK, Color.WHITE, 18)
	quit.pressed.connect(func() -> void: menu_pressed.emit())
	col.add_child(quit)

	col.add_child(UiTheme.spacer(Vector2(0, 6)))
	var help := UiTheme.panel(UiTheme.box(Palette.BG_ALT, 18, 0, Color.WHITE, 0, Color.TRANSPARENT, 22, 16))
	var help_col := UiTheme.vbox(8)
	help.add_child(help_col)
	help_col.add_child(UiTheme.label("COMMANDES", 13, Palette.MUTED, "black", 2))
	help_col.add_child(UiTheme.label("CLAVIER 1 :  " + KeyboardController.help_text(0), 15, Palette.INK, "body"))
	help_col.add_child(UiTheme.label("CLAVIER 2 :  " + KeyboardController.help_text(1), 15, Palette.INK, "body"))
	help_col.add_child(UiTheme.label("MANETTE :  STICK  ·  SAUT : A  ·  ACTION : X / B / RB", 15, Palette.INK, "body"))
	var powers: Array[String] = []
	for power in PowerCatalog.all():
		powers.append("%s : %s" % [power.get_title(), power.get_combo()])
	help_col.add_child(UiTheme.label("SUPER POUVOIRS :  " + "  ·  ".join(powers), 15, Palette.INK, "body"))
	help_col.add_child(UiTheme.label("ACTION = DASH (bousculer)  ·  FANTÔMES : ACTION = ONDE DE CHOC", 13, Palette.MUTED, "body_bold"))
	col.add_child(help)


func open() -> void:
	visible = true
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.15)
	_resume.grab_focus()


func close() -> void:
	visible = false
