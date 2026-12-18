extends RefCounted

func test_help_kb2_unchanged() -> bool:
	return KeyboardController.help_text(1).begins_with("FLÈCHES  ·  SAUT")


func test_readme_lists_all_combos() -> bool:
	var f := FileAccess.open("res://README.md", FileAccess.READ)
	if f == null:
		return false
	var txt := f.get_as_text()
	for p in PowerCatalog.all():
		var spaced := " ".join(p.get_combo().split(""))
		if not txt.contains(spaced) or not txt.contains(p.get_title()):
			return false
	return true
