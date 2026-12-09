extends Node
## Réglages persistants du jeu (volume, affichage, qualité, difficulté des bots).
## Accessible partout via le singleton « Settings ».

signal changed

const SAVE_PATH := "user://settings.cfg"

var music_volume: float = 0.6
var sfx_volume: float = 0.85
var muted: bool = false
var fullscreen: bool = false
var high_quality: bool = true
var bot_difficulty: int = 1  # 0 = facile, 1 = normal, 2 = difficile


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_register_input_actions()
	load_settings()
	_apply_window()


func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	music_volume = float(cfg.get_value("audio", "music", music_volume))
	sfx_volume = float(cfg.get_value("audio", "sfx", sfx_volume))
	muted = bool(cfg.get_value("audio", "muted", muted))
	fullscreen = bool(cfg.get_value("video", "fullscreen", fullscreen))
	high_quality = bool(cfg.get_value("video", "high_quality", high_quality))
	bot_difficulty = int(cfg.get_value("game", "bot_difficulty", bot_difficulty))


func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "music", music_volume)
	cfg.set_value("audio", "sfx", sfx_volume)
	cfg.set_value("audio", "muted", muted)
	cfg.set_value("video", "fullscreen", fullscreen)
	cfg.set_value("video", "high_quality", high_quality)
	cfg.set_value("game", "bot_difficulty", bot_difficulty)
	cfg.save(SAVE_PATH)


## À appeler après chaque modification : sauvegarde + notification.
func commit() -> void:
	_apply_window()
	save_settings()
	changed.emit()


func toggle_mute() -> void:
	muted = not muted
	commit()


func _apply_window() -> void:
	var wanted: DisplayServer.WindowMode = DisplayServer.WINDOW_MODE_WINDOWED
	if fullscreen:
		wanted = DisplayServer.WINDOW_MODE_FULLSCREEN
	if DisplayServer.window_get_mode() != wanted:
		DisplayServer.window_set_mode(wanted)


## Les actions d'interface communes sont créées ici (plus lisible qu'un
## project.godot rempli d'objets sérialisés).
func _register_input_actions() -> void:
	_add_action("pause", [KEY_ESCAPE, KEY_P], [JOY_BUTTON_START])


func _add_action(action: String, keys: Array, joy_buttons: Array) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	for k in keys:
		var ev := InputEventKey.new()
		ev.physical_keycode = k
		InputMap.action_add_event(action, ev)
	for b in joy_buttons:
		var jev := InputEventJoypadButton.new()
		jev.button_index = b
		jev.device = -1
		InputMap.action_add_event(action, jev)
