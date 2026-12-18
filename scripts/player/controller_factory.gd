class_name ControllerFactory
extends RefCounted
## Crée le bon contrôleur à partir de l'identifiant du périphérique.


static func create(device: String, skill: float = 0.6, shared_keyboard: bool = false) -> PlayerController:
	if device == "kb1":
		return KeyboardController.new(0, shared_keyboard)
	if device == "kb2":
		return KeyboardController.new(1)
	if device.begins_with("pad"):
		return GamepadController.new(int(device.substr(3)))
	return BotController.new(skill)


## Niveau des bots selon la difficulté choisie (avec un peu de variété).
static func bot_skill(difficulty: int) -> float:
	match difficulty:
		0:
			return randf_range(0.3, 0.45)
		2:
			return randf_range(0.82, 0.96)
		_:
			return randf_range(0.55, 0.75)
