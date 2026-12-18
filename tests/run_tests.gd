extends Node
## Lanceur de tests : godot --headless --path . res://tests/run_tests.tscn

func _ready() -> void:
	var failures := 0
	var dir := DirAccess.open("res://tests")
	var files: Array[String] = []
	for f in dir.get_files():
		if f.begins_with("test_") and f.ends_with(".gd"):
			files.append(f)
	files.sort()
	for f in files:
		var script = load("res://tests/" + f)
		if script == null:
			print("ÉCHEC  %s (chargement impossible)" % f)
			failures += 1
			continue
		var instance = script.new()
		for m in instance.get_method_list():
			var name: String = m["name"]
			if not name.begins_with("test_"):
				continue
			var ok: bool = instance.call(name)
			print("%s %s.%s" % ["OK    " if ok else "ÉCHEC ", f, name])
			if not ok:
				failures += 1
	get_tree().quit(1 if failures > 0 else 0)
