class_name GreenLightChallenge
extends Challenge
## VISE ! « FEU VERT » — Appuie sur ACTION dès que le feu passe au vert.
## Trop tôt : éliminé. Trop tard : éliminé. Le plus lent aussi (à partir de 3 joueurs).

enum Light { RED, YELLOW, GREEN }

const TOO_SLOW := 1.5
const RANK_BONUS := [300, 150, 75]

var state: int = Light.RED
var green_at := 3.0
var fake_at := -1.0
var _times: Dictionary = {}  # Player -> temps de réaction
var _late_checked := false
var _lamps: Array[StandardMaterial3D] = []


func setup() -> void:
	green_at = rng.randf_range(1.6, 4.4)
	if rng.randf() < 0.5 and green_at > 1.4:
		fake_at = rng.randf_range(0.5, green_at - 0.7)
	_build_light()
	_apply_state(Light.RED)


func get_instruction() -> String:
	return "Appuie sur ACTION au feu vert… pas avant !"


func uses_bonus_star() -> bool:
	return false


func tick(_delta: float) -> void:
	var wanted: int = Light.RED
	if elapsed >= green_at:
		wanted = Light.GREEN
	elif fake_at >= 0.0 and elapsed >= fake_at and elapsed < fake_at + 0.3:
		wanted = Light.YELLOW
	if wanted != state:
		_apply_state(wanted)
		if wanted == Light.GREEN:
			Audio.play("go")
			ctx.fx.ring(Vector3.ZERO, Palette.GREEN, 6.0, 0.5)
		elif wanted == Light.YELLOW:
			Audio.play("warning")
	if state == Light.GREEN and not _late_checked and elapsed > green_at + TOO_SLOW:
		_late_checked = true
		for p in participants():
			if is_pending(p) and not _times.has(p):
				fail(p, "TROP LENT !")


func on_player_action(p: Player) -> bool:
	if not participants().has(p):
		return false
	if not playing or not is_pending(p) or _times.has(p):
		return true  # on bloque le dash pendant tout le défi
	if state != Light.GREEN:
		fail(p, "TROP TÔT !")
		Audio.play("wrong")
		return true
	var reaction := elapsed - green_at
	_times[p] = reaction
	p.celebrate()
	ctx.fx.popup(p.head_position(), "%.2f s" % reaction, Palette.YELLOW, 0.8)
	return true


func finish() -> void:
	super()
	var pressed: Array[Player] = []
	for p in participants():
		if is_pending(p) and _times.has(p):
			pressed.append(p)
	pressed.sort_custom(func(a: Player, b: Player) -> bool: return float(_times[a]) < float(_times[b]))
	if pressed.size() >= 3:
		var slowest: Player = pressed.pop_back()
		fail(slowest, "LE PLUS LENT !")
	for i in pressed.size():
		var bonus := int(RANK_BONUS[i]) if i < RANK_BONUS.size() else 0
		succeed(pressed[i], bonus, "")


func evaluate(p: Player) -> bool:
	return _times.has(p)


func fail_reason(_p: Player) -> String:
	return "PAS APPUYÉ !"


func get_bot_goal(p: Player) -> BotGoal:
	var m := memory(p)
	if not m.has("press_at"):
		if bot_errs(p, 0.35):
			m["press_at"] = maxf(0.3, green_at - rng.randf_range(0.15, 0.9))  # faux départ
		else:
			m["press_at"] = green_at + lerpf(0.55, 0.16, p.bot_skill) + rng.randf() * 0.18
	var goal := BotGoal.at(p.global_position, 5.0, 0.0)
	goal.action = playing and elapsed >= float(m["press_at"]) and not _times.has(p) and is_pending(p)
	return goal


func _apply_state(new_state: int) -> void:
	state = new_state
	var colors := [Color("#ff3b4e"), Color("#ffcf2e"), Color("#35d14a")]
	for i in _lamps.size():
		var on := i == state
		var c: Color = colors[i]
		_lamps[i].albedo_color = c if on else c.darkened(0.75)
		_lamps[i].emission = c
		_lamps[i].emission_energy_multiplier = 3.0 if on else 0.0
	match state:
		Light.RED:
			ctx.prompt({"type": "light", "state": "red", "caption": "ATTENDS LE VERT…"})
		Light.YELLOW:
			ctx.prompt({"type": "light", "state": "yellow", "caption": "PIÈGE ! PAS ENCORE…"})
		Light.GREEN:
			ctx.prompt({"type": "light", "state": "green", "caption": "MAINTENANT !"})


func _build_light() -> void:
	var root := Node3D.new()
	add_child(root)
	MeshKit.add(root, MeshKit.cylinder(1.2, 1.4, 0.4, 40), Mats.toy(Palette.NAVY), Vector3(0, 0.2, 0))
	MeshKit.add(root, MeshKit.cylinder(0.22, 0.22, 3.0, 16), Mats.toy(Color("#3a4f77")), Vector3(0, 1.9, 0))
	MeshKit.add(root, MeshKit.box(Vector3(1.3, 3.4, 1.0)), Mats.toy(Palette.NAVY), Vector3(0, 4.9, 0))
	for i in 3:
		var lamp_mat := Mats.glow(Color.WHITE, 0.0)
		_lamps.append(lamp_mat)
		MeshKit.add(root, MeshKit.sphere(0.4, 24), lamp_mat, Vector3(0, 5.95 - i * 1.05, 0.38))
		var ring := MeshKit.add(root, MeshKit.torus(0.4, 0.5, 32, 8), Mats.toy(Color("#1a2c52")), Vector3(0, 5.95 - i * 1.05, 0.52))
		ring.rotation.x = PI / 2.0
