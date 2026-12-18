extends RefCounted

## Clavier simulé : les lettres « enfoncées » sont fixées par le test.
class FakeKeyboard extends KeyboardController:
	var held := PackedStringArray()

	func _pressed_letters() -> PackedStringArray:
		return held if _scheme["combos"] else PackedStringArray()

	func tap(letter: String) -> void:
		held = PackedStringArray([letter])
		poll(0.016, null)
		held = PackedStringArray()
		poll(0.016, null)

	func tap_no_release(letter: String) -> void:
		held = PackedStringArray([letter])
		poll(0.016, null)


func _arrows() -> Array:
	return [KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT]


func _has_arrows(kb: KeyboardController) -> bool:
	var s: Dictionary = kb._scheme
	return s["up"].has(KEY_UP) and s["down"].has(KEY_DOWN) and s["left"].has(KEY_LEFT) and s["right"].has(KEY_RIGHT)


func test_kb1_alone_has_arrows() -> bool:
	return _has_arrows(KeyboardController.new(0, false))


func test_kb1_alone_keeps_wasd() -> bool:
	var s: Dictionary = KeyboardController.new(0, false)._scheme
	return s["up"].has(KEY_W) and s["left"].has(KEY_A)


func test_kb1_shared_has_no_arrows() -> bool:
	var s: Dictionary = KeyboardController.new(0, true)._scheme
	for key in _arrows():
		for dir in ["up", "down", "left", "right"]:
			if s[dir].has(key):
				return false
	return true


func test_kb2_has_arrows_and_no_combos() -> bool:
	var kb := KeyboardController.new(1, true)
	return _has_arrows(kb) and kb._scheme["combos"] == false


func test_kb1_has_combos() -> bool:
	return KeyboardController.new(0)._scheme["combos"] == true


func test_schemes_not_mutated() -> bool:
	KeyboardController.new(0, false)
	return not KeyboardController.SCHEMES[0]["up"].has(KEY_UP)


func test_factory_passes_shared_flag() -> bool:
	var alone := ControllerFactory.create("kb1", 0.6, false) as KeyboardController
	var shared := ControllerFactory.create("kb1", 0.6, true) as KeyboardController
	return _has_arrows(alone) and not _has_arrows(shared)


func test_combo_recognized_on_last_letter() -> bool:
	var kb := FakeKeyboard.new(0)
	kb.tap("F")
	kb.tap("F")
	kb.tap("G")
	if kb.power_requested("FFGG"):
		return false
	kb.tap_no_release("G")
	return kb.power_requested("FFGG")


func test_combo_not_repeated_next_frame() -> bool:
	var kb := FakeKeyboard.new(0)
	for l in ["F", "F", "G"]:
		kb.tap(l)
	kb.tap_no_release("G")
	kb.power_requested("FFGG")
	kb.poll(0.016, null)
	return not kb.power_requested("FFGG")


func test_held_key_counts_once() -> bool:
	var kb := FakeKeyboard.new(0)
	kb.tap_no_release("F")
	for i in 5:
		kb.poll(0.016, null)
	kb.tap("F")
	kb.tap("G")
	kb.tap_no_release("G")
	return not kb.power_requested("FFGG")


func test_combo_lost_if_not_asked_that_frame() -> bool:
	var kb := FakeKeyboard.new(0)
	for l in ["F", "F", "G", "G"]:
		kb.tap(l)
	return not kb.power_requested("FFGG")


func test_empty_combo_false() -> bool:
	var kb := FakeKeyboard.new(0)
	kb.tap_no_release("F")
	return not kb.power_requested("")


func test_kb2_never_requests_power() -> bool:
	var kb := FakeKeyboard.new(1)
	for l in ["F", "F", "G"]:
		kb.tap(l)
	kb.tap_no_release("G")
	return not kb.power_requested("FFGG")
