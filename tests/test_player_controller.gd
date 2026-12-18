extends RefCounted

func test_default_power_not_requested() -> bool:
	return not PlayerController.new().power_requested("FFGG")


func test_gamepad_inherits_default_power() -> bool:
	return not GamepadController.new(0).power_requested("FFGG")


func test_bot_inherits_default_power() -> bool:
	return not BotController.new().power_requested("FFGG")


func test_default_power_empty_combo() -> bool:
	return not PlayerController.new().power_requested("")
