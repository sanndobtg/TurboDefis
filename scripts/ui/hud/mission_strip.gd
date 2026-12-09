class_name MissionStrip
extends PanelContainer
## Bandeau du bas : « TON OBJECTIF », file des prochains défis et modificateurs.

var _objective: Label
var _target_box: PanelContainer
var _queue_items: Array[Dictionary] = []
var _modifier_box: PanelContainer
var _modifier_title: Label
var _modifier_desc: Label


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(0, 100)
	add_theme_stylebox_override("panel", UiTheme.box(Color(1, 1, 1, 0.92), 22, 4, Color.WHITE, 8, Palette.SHADOW_STRONG, 0, 0))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 0)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(row)

	# Objectif courant (fond jaune pâle, comme la maquette)
	var mission := PanelContainer.new()
	mission.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mission.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mission.size_flags_stretch_ratio = 1.0
	var mission_style := UiTheme.box(Palette.YELLOW_SOFT, 18, 0, Color.WHITE, 0, Color.TRANSPARENT, 22, 0)
	mission_style.corner_radius_top_right = 0
	mission_style.corner_radius_bottom_right = 0
	mission.add_theme_stylebox_override("panel", mission_style)
	var mission_row := UiTheme.hbox(16)
	mission.add_child(mission_row)
	_target_box = PanelContainer.new()
	_target_box.custom_minimum_size = Vector2(54, 54)
	_target_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_target_box.rotation = deg_to_rad(-4.0)
	_target_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var target_icon := GlyphIcon.new("target", Color.WHITE, 32.0)
	target_icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	target_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_target_box.add_child(target_icon)
	mission_row.add_child(_target_box)
	var texts := UiTheme.vbox(5)
	texts.alignment = BoxContainer.ALIGNMENT_CENTER
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texts.add_child(UiTheme.label("TON OBJECTIF", 11, Color("#8b98ad"), "black", 2))
	_objective = UiTheme.label("", 19, Color("#283d66"), "body")
	_objective.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_objective.clip_text = true
	_objective.custom_minimum_size = Vector2(200, 0)
	texts.add_child(_objective)
	mission_row.add_child(texts)
	row.add_child(mission)

	# File d'attente des prochains défis
	var queue := HBoxContainer.new()
	queue.add_theme_constant_override("separation", 0)
	queue.mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	queue.size_flags_stretch_ratio = 1.6
	for i in 3:
		var item := _make_queue_item(i)
		queue.add_child(item["root"])
		_queue_items.append(item)
	row.add_child(queue)

	# Modificateur actif
	_modifier_box = PanelContainer.new()
	_modifier_box.custom_minimum_size = Vector2(230, 0)
	_modifier_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mod_col := UiTheme.vbox(3)
	mod_col.alignment = BoxContainer.ALIGNMENT_CENTER
	_modifier_box.add_child(mod_col)
	_modifier_title = UiTheme.label("RÈGLES NORMALES", 16, Color.WHITE, "title")
	_modifier_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_modifier_desc = UiTheme.label("AUCUN MODIFICATEUR", 11, Color(1, 1, 1, 0.85), "black", 2)
	_modifier_desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mod_col.add_child(_modifier_desc)
	mod_col.add_child(_modifier_title)
	row.add_child(UiTheme.margin(_modifier_box, 8, 8, 8, 8))
	set_modifiers([])


func _make_queue_item(index: int) -> Dictionary:
	var holder := PanelContainer.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var style := StyleBoxFlat.new()
	style.bg_color = Color.TRANSPARENT
	style.border_width_left = 2
	style.border_color = Color("#d7deea")
	style.content_margin_left = 18
	style.content_margin_right = 12
	holder.add_theme_stylebox_override("panel", style)
	var row := UiTheme.hbox(12)
	holder.add_child(row)
	var badge := UiTheme.panel(UiTheme.box(Color("#e8eff8"), 10, 0, Color.WHITE, 0, Color.TRANSPARENT, 9, 6))
	badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	badge.add_child(UiTheme.label("+%ds" % ((index + 1) * 10), 15, Color("#8190aa"), "title"))
	row.add_child(badge)
	var col := UiTheme.vbox(4)
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var family := UiTheme.label("", 11, Color("#8b98ad"), "black", 2)
	var title := UiTheme.label("", 17, Color("#3a4f77"), "title")
	title.clip_text = true
	title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	col.add_child(family)
	col.add_child(title)
	row.add_child(col)
	return {"root": holder, "family": family, "title": title}


func set_objective(text: String, accent: Color) -> void:
	_objective.text = text
	_target_box.add_theme_stylebox_override("panel", UiTheme.box(accent, 16, 0, Color.WHITE, 4, accent.darkened(0.3)))


func set_queue(upcoming: Array) -> void:
	for i in _queue_items.size():
		var item: Dictionary = _queue_items[i]
		var family_label: Label = item["family"]
		var title_label: Label = item["title"]
		if i < upcoming.size():
			var entry: Dictionary = upcoming[i]
			var family_id := int(entry.get("family", 0))
			family_label.text = str(ChallengeCatalog.family(family_id)["tag"])
			family_label.add_theme_color_override("font_color", ChallengeCatalog.family_color(family_id))
			title_label.text = str(entry.get("title", ""))
		else:
			family_label.text = ""
			title_label.text = "—"


func set_modifiers(modifiers: Array) -> void:
	if modifiers.is_empty():
		_modifier_box.add_theme_stylebox_override("panel", UiTheme.box(Color("#b7c3d6"), 14, 0, Color.WHITE, 4, Color("#94a3bb"), 12, 6))
		_modifier_desc.text = "AUCUN MODIFICATEUR"
		_modifier_title.text = "RÈGLES NORMALES"
		return
	var first: Modifier = modifiers[0]
	var color := first.get_color()
	_modifier_box.add_theme_stylebox_override("panel", UiTheme.box(color, 14, 0, Color.WHITE, 4, color.darkened(0.3), 12, 6))
	var titles := PackedStringArray()
	for m in modifiers:
		titles.append((m as Modifier).get_title())
	_modifier_title.text = " + ".join(titles)
	_modifier_desc.text = first.get_description().to_upper() if modifiers.size() == 1 else "DOUBLE MODIFICATEUR !"
	_modifier_box.pivot_offset = _modifier_box.size * 0.5
	_modifier_box.scale = Vector2(1.15, 1.15)
	_modifier_box.create_tween().tween_property(_modifier_box, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
