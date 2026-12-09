class_name GhostColorChallenge
extends ZoneChallenge
## MÉMORISE ! « COULEUR FANTÔME » — Une couleur s'affiche une seconde puis
## disparaît : retrouve la bonne zone. Parfois, les zones échangent leurs places !

const REVEAL_TIME := 1.2
const SHUFFLE_TIME := 3.0

var _hidden := false
var _will_shuffle := false
var _shuffled := false


func setup() -> void:
	var count := 4 if participants().size() <= 5 else 5
	var indices := shuffled([0, 1, 2, 3, 4]).slice(0, count)
	target = int(indices[rng.randi() % indices.size()])
	var points := circle_points(count, 7.2, rng.randf() * TAU)
	for i in count:
		_add_zone(points[i], 1.95, int(indices[i]))
	_will_shuffle = rng.randf() < 0.6
	_prompt_target("MÉMORISE CETTE COULEUR !")


func get_instruction() -> String:
	return "Mémorise la couleur… puis rejoins-la !"


func start() -> void:
	playing = true  # pas de pulsation : ce serait tricher !


func tick(_delta: float) -> void:
	if not _hidden and elapsed >= REVEAL_TIME:
		_hidden = true
		ctx.prompt({"type": "hidden", "caption": "SOUVIENS-TOI !"})
	if _will_shuffle and not _shuffled and elapsed >= SHUFFLE_TIME:
		_shuffled = true
		_shuffle_positions()


func _shuffle_positions() -> void:
	var positions: Array[Vector3] = []
	for pad in pads:
		positions.append(pad.global_position)
	# Décalage circulaire : chaque zone prend la place de sa voisine
	var shift := 1 + rng.randi() % (pads.size() - 1)
	for i in pads.size():
		var dest := positions[(i + shift) % pads.size()]
		var tw := pads[i].create_tween()
		tw.tween_property(pads[i], "global_position", dest, 0.9).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	Audio.play("whistle")
	ctx.prompt({"type": "hidden", "caption": "ELLES ONT BOUGÉ !"})


func get_bot_goal(p: Player) -> BotGoal:
	var m := memory(p)
	if not m.has("pad"):
		# Un bot distrait peut oublier la couleur
		var forgets := bot_errs(p, 0.6)
		if forgets:
			m["pad"] = pads[rng.randi() % pads.size()]
		else:
			for pad in pads:
				if int(pad.tag) == target:
					m["pad"] = pad
	var pad: Pad = m["pad"]
	return BotGoal.at(pad.global_position, pad.current_radius() * 0.35, 1.0)
