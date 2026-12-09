class_name SequenceChallenge
extends Challenge
## MÉMORISE ! « SIGNAL PERDU » — Observe la séquence lumineuse, puis rejoue-la
## en marchant sur les dalles dans le même ordre. Une erreur et c'est fini !

const STEP := 0.5
const SET := [
	{"shape": "circle", "color": Color("#1689f5"), "pitch": 1.0},
	{"shape": "triangle", "color": Color("#f24c69"), "pitch": 1.26},
	{"shape": "square", "color": Color("#55c93d"), "pitch": 1.5},
	{"shape": "star", "color": Color("#ffb625"), "pitch": 1.68},
]
const RANK_BONUS := [150, 80, 40]

var pads: Array[Pad] = []
var sequence: Array[int] = []
var _show_until := 0.0
var _shown := -1
var _replay := false
var _rank := 0


func setup() -> void:
	var points := circle_points(4, 4.6, PI / 4.0)
	for i in 4:
		var pad := spawn_pad(points[i], 1.5, SET[i]["color"])
		pad.tag = i
		pad.set_symbol(str(SET[i]["shape"]), Color.WHITE)
		pad.set_glow(0.15)
		pads.append(pad)
	var length := 3 if ctx.round_index < 6 else 4
	var last := -1
	for i in length:
		var step := rng.randi() % 4
		while step == last:
			step = rng.randi() % 4
		sequence.append(step)
		last = step
	_send_prompt(-1, "OBSERVE LA SÉQUENCE…")


func get_instruction() -> String:
	return "Observe la séquence lumineuse… puis rejoue-la !"


func start() -> void:
	super()
	_show_until = float(sequence.size()) * STEP + 0.25


func tick(_delta: float) -> void:
	if elapsed < _show_until:
		var step := int(elapsed / STEP)
		if step != _shown and step < sequence.size():
			_shown = step
			var index := sequence[step]
			pads[index].flash(1.6)
			Audio.play("pad", 0.0, float(SET[index]["pitch"]))
			_send_prompt(step, "OBSERVE LA SÉQUENCE…")
		return

	if not _replay:
		_replay = true
		_send_prompt(-1, "À TOI ! REJOUE LA SÉQUENCE")
		Audio.play("go", -6.0)
		for p in participants():
			var m := memory(p)
			m["progress"] = 0
			var under := _pad_under(p)
			m["last"] = under
			if under == sequence[0]:
				_register_step(p, under)

	for p in participants():
		if not is_pending(p):
			continue
		var m := memory(p)
		var under := _pad_under(p)
		if under == int(m["last"]):
			continue
		m["last"] = under
		if under < 0:
			continue
		if under == sequence[int(m["progress"])]:
			_register_step(p, under)
		else:
			fail(p, "MAUVAISE DALLE")
			Audio.play("wrong")


func _register_step(p: Player, index: int) -> void:
	var m := memory(p)
	m["progress"] = int(m["progress"]) + 1
	pads[index].flash(0.8)
	Audio.play("pad", -6.0, float(SET[index]["pitch"]))
	if int(m["progress"]) >= sequence.size():
		var bonus := int(RANK_BONUS[_rank]) if _rank < RANK_BONUS.size() else 0
		_rank += 1
		succeed(p, bonus, "PARFAIT !")


func evaluate(_p: Player) -> bool:
	return false


func fail_reason(_p: Player) -> String:
	return "SÉQUENCE INCOMPLÈTE"


func get_bot_goal(p: Player) -> BotGoal:
	if not _replay or not is_pending(p):
		return BotGoal.at(Vector3.ZERO, 1.0, 0.8)
	var m := memory(p)
	var progress := int(m.get("progress", 0))
	if progress >= sequence.size():
		return wander_goal(p)
	if not m.has("mistake_step"):
		m["mistake_step"] = rng.randi() % sequence.size() if bot_errs(p, 0.55) else -1
	var wanted := sequence[progress]
	if int(m["mistake_step"]) == progress:
		wanted = (wanted + 1 + rng.randi() % 3) % 4
		m["mistake_step"] = -2
		m["wrong_target"] = wanted
	if m.has("wrong_target"):
		wanted = int(m["wrong_target"])
	return BotGoal.at(pads[wanted].global_position, 0.6, 1.0)


func _pad_under(p: Player) -> int:
	for i in pads.size():
		if pads[i].contains(p.global_position):
			return i
	return -1


func _send_prompt(lit: int, caption: String) -> void:
	var colors: Array = []
	var revealed := lit >= 0
	for i in sequence.size():
		if revealed and i <= lit:
			colors.append(SET[sequence[i]]["color"])
		else:
			colors.append(Color("#c9d4e3"))
	ctx.prompt({"type": "sequence", "colors": colors, "caption": caption})
