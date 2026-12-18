class_name FollowSymbolChallenge
extends Challenge
## VISE ! « BON SYMBOLE » — Le symbole à atteindre change en cours de route.
## À chaque coup de sifflet, il faut être sur la bonne plateforme.

const CHECKS := [2.4, 4.7]
const SYMBOLS := [
	{"shape": "circle", "color": Color("#1689f5")},
	{"shape": "triangle", "color": Color("#f24c69")},
	{"shape": "square", "color": Color("#55c93d")},
	{"shape": "star", "color": Color("#ffb625")},
]

var pads: Array[Pad] = []
var target := 0
var _check := 0
var _changed_at := 0.0


func setup() -> void:
	var points := circle_points(4, 6.2, rng.randf() * TAU)
	var order := shuffled([0, 1, 2, 3])
	for i in 4:
		var sym: Dictionary = SYMBOLS[int(order[i])]
		var pad := spawn_pad(points[i], 1.7, Color("#f4f8ff"))
		pad.tag = int(order[i])
		pad.set_symbol(str(sym["shape"]), sym["color"])
		pad.set_glow(0.15)
		pads.append(pad)
	target = rng.randi() % 4
	_send_prompt(0.0)


func get_instruction() -> String:
	return "Suis le symbole affiché : il change à chaque coup de sifflet !"


func tick(_delta: float) -> void:
	var prev := 0.0 if _check == 0 else float(CHECKS[_check - 1])
	var next := ctx.play_time if _check >= CHECKS.size() else float(CHECKS[_check])
	_send_prompt(clampf((elapsed - prev) / maxf(next - prev, 0.01), 0.0, 1.0))
	for pad in pads:
		pad.set_pulse(1.0 if int(pad.tag) == target else 0.0)
	if _check < CHECKS.size() and elapsed >= float(CHECKS[_check]):
		_check += 1
		var target_pad := _target_pad()
		target_pad.flash(1.5)
		for p in participants():
			if is_pending(p) and not target_pad.contains(p.global_position):
				fail(p, "MAUVAIS SYMBOLE")
		Audio.play("whistle")
		var new_target := target
		while new_target == target:
			new_target = rng.randi() % 4
		target = new_target
		_changed_at = elapsed


func evaluate(p: Player) -> bool:
	return _target_pad().contains(p.global_position)


func fail_reason(_p: Player) -> String:
	return "MAUVAIS SYMBOLE"


func get_bot_goal(p: Player) -> BotGoal:
	var m := memory(p)
	var reaction := lerpf(0.8, 0.25, p.bot_skill)
	if elapsed - _changed_at >= reaction or not m.has("seen"):
		m["seen"] = target
	var seen := int(m["seen"])
	# Un bot peut confondre deux symboles au dernier moment
	if _check >= CHECKS.size() and bot_errs(p, 0.5):
		seen = (target + 1) % 4
	for pad in pads:
		if int(pad.tag) == seen:
			return BotGoal.at(pad.global_position, 0.5, 1.0)
	return wander_goal(p)


func _target_pad() -> Pad:
	for pad in pads:
		if int(pad.tag) == target:
			return pad
	return pads[0]


func _send_prompt(progress: float) -> void:
	var sym: Dictionary = SYMBOLS[target]
	ctx.prompt({
		"type": "shape",
		"shape": sym["shape"],
		"color": sym["color"],
		"caption": "SOIS SUR CE SYMBOLE !",
		"progress": progress,
	})
