class_name ZoneChallenge
extends Challenge
## BOUGE ! « ZONE SÛRE » — Rejoins une zone de la bonne couleur avant la fin.
## Variante : les zones rétrécissent pendant le défi.

## Chaque couleur a aussi un symbole (lisible même pour les daltoniens).
const COLORS := [
	{"name": "BLEUE", "color": Color("#1689f5"), "shape": "circle"},
	{"name": "ROUGE", "color": Color("#f24c69"), "shape": "triangle"},
	{"name": "VERTE", "color": Color("#55c93d"), "shape": "square"},
	{"name": "JAUNE", "color": Color("#ffc21f"), "shape": "star"},
	{"name": "VIOLETTE", "color": Color("#8c63e8"), "shape": "diamond"},
]

var pads: Array[Pad] = []
var target := 0
var shrink := false


func setup() -> void:
	var n := participants().size()
	var color_count := 3 if n <= 4 else 4
	var palette := shuffled([0, 1, 2, 3, 4]).slice(0, color_count)
	target = int(palette[0])
	var target_pads := clampi(ceili(n / 3.0), 1, 3)
	var other_pads := clampi(2 + n / 3, 3, 5)
	var points := random_points(target_pads + other_pads, 4.4, 2.2, Arena.RADIUS - 2.4)
	for i in points.size():
		var color_index := target
		if i >= target_pads:
			color_index = int(palette[1 + (i - target_pads) % (palette.size() - 1)])
		_add_zone(points[i], 1.75, color_index)
	shrink = rng.randf() < 0.4
	_prompt_target("REJOINS LA ZONE %s" % str(COLORS[target]["name"]))


func get_instruction() -> String:
	var text := "Vite, rejoins une zone %s !" % str(COLORS[target]["name"])
	if shrink:
		text += " Elles rétrécissent !"
	return text


func start() -> void:
	super()
	for pad in pads:
		if int(pad.tag) == target:
			pad.set_pulse(1.0)
		if shrink:
			var tw := pad.create_tween()
			tw.tween_method(pad.set_radius_scale, 1.0, 0.55, ctx.play_time).set_trans(Tween.TRANS_SINE)


func evaluate(p: Player) -> bool:
	for pad in pads:
		if int(pad.tag) == target and pad.contains(p.global_position):
			return true
	return false


func fail_reason(_p: Player) -> String:
	return "MAUVAISE ZONE"


func get_bot_goal(p: Player) -> BotGoal:
	var m := memory(p)
	if not m.has("pad"):
		m["pad"] = _choose_pad_for_bot(p)
	var pad: Pad = m["pad"]
	return BotGoal.at(pad.global_position, pad.current_radius() * 0.35, 1.0)


func _choose_pad_for_bot(p: Player) -> Pad:
	var good: Array[Pad] = []
	var bad: Array[Pad] = []
	for pad in pads:
		if int(pad.tag) == target:
			good.append(pad)
		else:
			bad.append(pad)
	if bot_errs(p, 0.45) and not bad.is_empty():
		return bad[rng.randi() % bad.size()]
	return Challenge.nearest_pad(good, p.global_position)


func _add_zone(pos: Vector3, radius: float, color_index: int) -> Pad:
	var pad := spawn_pad(pos, radius, COLORS[color_index]["color"])
	pad.tag = color_index
	pad.set_symbol(str(COLORS[color_index]["shape"]), Color.WHITE)
	pads.append(pad)
	return pad


func _prompt_target(caption: String) -> void:
	ctx.prompt({
		"type": "color",
		"color": COLORS[target]["color"],
		"shape": COLORS[target]["shape"],
		"caption": caption,
	})
