extends RefCounted

func _feed(d: ComboDetector, letters: String, times: Array) -> void:
	for i in letters.length():
		d.push(letters[i], times[i])


func test_combo_recognized() -> bool:
	var d := ComboDetector.new()
	_feed(d, "FFGG", [0.0, 0.2, 0.4, 0.6])
	return d.completed("FFGG")


func test_gap_too_long() -> bool:
	var d := ComboDetector.new()
	_feed(d, "FFGG", [0.0, 0.2, 0.9, 1.1])
	return not d.completed("FFGG")


func test_restart_after_gap() -> bool:
	var d := ComboDetector.new()
	_feed(d, "FFGG", [0.0, 0.2, 0.9, 1.1])
	_feed(d, "FFGG", [3.0, 3.2, 3.4, 3.6])
	return d.completed("FFGG")


func test_noise_prefix_and_partial() -> bool:
	var d := ComboDetector.new()
	_feed(d, "XFFGG", [0.0, 0.1, 0.2, 0.3, 0.4])
	var ok := d.completed("FFGG")
	var p := ComboDetector.new()
	_feed(p, "FFG", [0.0, 0.1, 0.2])
	return ok and not p.completed("FFGG")


func test_clear() -> bool:
	var d := ComboDetector.new()
	_feed(d, "FFGG", [0.0, 0.2, 0.4, 0.6])
	d.clear()
	return not d.completed("FFGG")


func test_gap_exactly_max_is_accepted() -> bool:
	var d := ComboDetector.new()
	_feed(d, "FG", [0.0, 0.6])
	return d.completed("FG")


func test_empty_combo_false() -> bool:
	var d := ComboDetector.new()
	_feed(d, "FFGG", [0.0, 0.1, 0.2, 0.3])
	return not d.completed("") and not ComboDetector.new().completed("")


func test_combo_longer_than_buffer_false() -> bool:
	var d := ComboDetector.new()
	_feed(d, "FFGG", [0.0, 0.1, 0.2, 0.3])
	return not d.completed("FFGGF")


func test_buffer_keeps_last_four() -> bool:
	var d := ComboDetector.new()
	_feed(d, "ABFFGG", [0.0, 0.1, 0.2, 0.3, 0.4, 0.5])
	return d.completed("FFGG") and not d.completed("ABFFGG")


func test_wrong_order_false() -> bool:
	var d := ComboDetector.new()
	_feed(d, "FGFG", [0.0, 0.1, 0.2, 0.3])
	return not d.completed("FFGG")
