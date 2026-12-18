class_name Game
extends Node3D
## Scène de jeu : assemble l'arène, les joueurs, la caméra, le chef
## d'orchestre (MatchDirector) et le HUD, puis les relie entre eux.

var arena: Arena
var camera_rig: CameraRig
var fx: Fx
var director: MatchDirector
var hud: Hud
var players: Array[Player] = []
var mode: GameMode
var _challenge_root: Node3D
var _over := false


func _ready() -> void:
	arena = Arena.new()
	arena.name = "Arena"
	add_child(arena)

	_challenge_root = Node3D.new()
	_challenge_root.name = "Challenges"
	add_child(_challenge_root)

	fx = Fx.new()
	fx.name = "Fx"
	add_child(fx)

	camera_rig = CameraRig.new()
	camera_rig.name = "CameraRig"
	add_child(camera_rig)

	_spawn_players()
	camera_rig.targets = players

	mode = GameModeFactory.create(Session.mode_id)
	director = MatchDirector.new()
	director.name = "MatchDirector"
	add_child(director)
	director.configure(arena, fx, camera_rig, players, mode, _challenge_root)

	hud = Hud.new()
	hud.name = "Hud"
	add_child(hud)
	hud.bind(director, players, mode)
	hud.pause_toggled.connect(_toggle_pause)
	hud.restart_requested.connect(_restart)
	hud.menu_requested.connect(_quit_to_menu)
	director.match_finished.connect(_on_match_finished)

	Audio.play_music("music_game")
	director.begin()


func _spawn_players() -> void:
	var list := Session.participants
	if list.is_empty():
		list = Session.default_participants()
	var devices := []
	for info in list:
		devices.append(str(info.get("device", "bot")))
	var shared_keyboard := devices.has("kb1") and devices.has("kb2")
	var human_count := 0
	for i in list.size():
		var info: Dictionary = list[i]
		var device := str(info.get("device", "bot"))
		var controller := ControllerFactory.create(device, float(info.get("skill", 0.6)), shared_keyboard)
		var player := Player.new()
		player.setup(i, str(info.get("name", "JOUEUR")), Palette.player_color(int(info.get("color", i))), controller)
		if not controller.is_bot():
			human_count += 1
			player.set_join_number(human_count)
			player.super_power = PowerCatalog.find(Session.forced_power)
		var angle := TAU * float(i) / float(list.size()) + PI / 2.0
		player.position = Vector3(cos(angle) * 5.0, 0.3, sin(angle) * 5.0)
		player.facing_yaw = atan2(-player.position.x, -player.position.z)
		add_child(player)
		players.append(player)


func _toggle_pause() -> void:
	if _over:
		return
	var paused := not get_tree().paused
	get_tree().paused = paused
	hud.show_pause(paused)
	Audio.play("ui_click")


func _restart() -> void:
	Audio.play("ui_click")
	Session.start_match()


func _quit_to_menu() -> void:
	Audio.play("ui_back")
	Session.goto_menu()


func _on_match_finished(_ranking: Array, _title: String) -> void:
	_over = true
