class_name OddOneOutChallenge
extends Challenge
## VISE ! « SYMBOLE ZÉRO » — Tous les symboles se ressemblent… sauf un.
## Trouve l'intrus et monte dessus avant la fin !
## Trois variantes : forme proche, couleur légèrement différente, symbole retourné.

const PAD_RADIUS := 1.45

var pads: Array[Pad] = []
var odd: Pad
var variant := "shape"


func setup() -> void:
	var count := 6 if participants().size() <= 6 else 7
	var points := circle_points(count, 7.0, rng.randf() * TAU)
	var odd_index := rng.randi() % count
	variant = ["shape", "color", "rotation"][rng.randi() % 3]

	var base_shape := "star"
	var odd_shape := "star6"
	var base_color: Color = [Palette.BLUE, Palette.CORAL, Palette.PURPLE, Palette.GREEN][rng.randi() % 4]
	var odd_color := base_color
	var odd_rotation := 0.0
	match variant:
		"shape":
			var pair: Array = Shapes.SIMILAR_PAIRS[rng.randi() % Shapes.SIMILAR_PAIRS.size()]
			var flip := rng.randf() < 0.5
			base_shape = str(pair[1] if flip else pair[0])
			odd_shape = str(pair[0] if flip else pair[1])
		"color":
			base_shape = ["circle", "square", "heart", "hexagon"][rng.randi() % 4]
			odd_shape = base_shape
			odd_color = Color.from_hsv(fposmod(base_color.h + 0.07, 1.0), base_color.s * 0.85, minf(base_color.v * 1.08, 1.0))
		"rotation":
			base_shape = ["triangle", "heart"][rng.randi() % 2]
			odd_shape = base_shape
			odd_rotation = PI

	for i in count:
		var jitter := Vector3(rng.randf_range(-0.5, 0.5), 0.0, rng.randf_range(-0.5, 0.5))
		var pad := spawn_pad(points[i] + jitter, PAD_RADIUS, Color("#f4f8ff"))
		pad.set_glow(0.15)
		if i == odd_index:
			pad.set_symbol(odd_shape, odd_color, odd_rotation)
			odd = pad
		else:
			pad.set_symbol(base_shape, base_color, 0.0)
		pads.append(pad)


func get_instruction() -> String:
	match variant:
		"color":
			return "Une couleur est différente : trouve l'intrus !"
		"rotation":
			return "Un symbole est à l'envers : trouve l'intrus !"
	return "Une forme n'est pas comme les autres : trouve l'intrus !"


func finish() -> void:
	super()
	odd.flash(2.0)
	odd.set_rim_color(Palette.GREEN)


func evaluate(p: Player) -> bool:
	return odd.contains(p.global_position)


func fail_reason(_p: Player) -> String:
	return "PAS L'INTRUS !"


func get_bot_goal(p: Player) -> BotGoal:
	var m := memory(p)
	if not m.has("look"):
		m["look"] = rng.randf_range(0.5, 1.6) * (1.6 - p.bot_skill)
	if elapsed < float(m["look"]):
		return BotGoal.at(Vector3.ZERO, 2.0, 0.4)  # le bot « observe »
	if not m.has("pad"):
		var pick := odd
		if bot_errs(p, 0.7):
			pick = pads[rng.randi() % pads.size()]
		m["pad"] = pick
	var pad: Pad = m["pad"]
	return BotGoal.at(pad.global_position, 0.5, 1.0)
