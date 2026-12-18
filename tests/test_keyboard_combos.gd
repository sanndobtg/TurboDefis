extends RefCounted
## Compléments T5 : délais, lettres hors liste, lettres sans combo valide.

class FakeKb extends KeyboardController:
	var held := PackedStringArray()

	func _pressed_letters() -> PackedStringArray:
		return held if _scheme["combos"] else PackedStringArray()

	func tap_at(letter: String, t: float) -> void:
		held = PackedStringArray([letter])
		_poll_letters(t)
		held = PackedStringArray()
		_poll_letters(t + 0.01)


func test_gap_over_0_6_breaks_combo() -> bool:
	var kb := FakeKb.new(0)
	kb.tap_at("F", 0.0)
	kb.tap_at("F", 0.3)
	kb.tap_at("G", 1.0)
	kb.tap_at("G", 1.2)
	kb._letter_typed = true
	return not kb.power_requested("FFGG")


func test_gap_under_0_6_keeps_combo() -> bool:
	var kb := FakeKb.new(0)
	kb.tap_at("F", 0.0)
	kb.tap_at("F", 0.5)
	kb.tap_at("G", 1.0)
	kb.held = PackedStringArray(["G"])
	kb._poll_letters(1.5)
	return kb.power_requested("FFGG")


func test_letters_without_valid_combo_do_nothing() -> bool:
	var kb := FakeKb.new(0)
	for l in ["B", "C", "H", "K"]:
		kb.held = PackedStringArray([l])
		kb._poll_letters(0.0)
		if kb.power_requested("FFGG"):
			return false
		kb.held = PackedStringArray()
		kb._poll_letters(0.01)
	return true


func test_letter_outside_allowed_never_polled() -> bool:
	for l in ["W", "A", "S", "D", "E", "Z", "P", "Q"]:
		if PowerCatalog.ALLOWED_LETTERS.contains(l):
			return false
	return true


func test_real_pressed_letters_empty_without_input() -> bool:
	return KeyboardController.new(0)._pressed_letters().is_empty()


func test_kb2_real_pressed_letters_empty() -> bool:
	return KeyboardController.new(1)._pressed_letters().is_empty()
