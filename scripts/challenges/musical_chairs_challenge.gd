class_name MusicalChairsChallenge
extends Challenge
## BOUGE ! « CHAISES MUSICALES » — Il y a une place de moins que de joueurs.
## Une seule personne par plateforme : à la fin, c'est le plus proche du centre qui la garde.
## Bousculer (ACTION) est vivement conseillé…

const PAD_RADIUS := 0.95

var pads: Array[Pad] = []
var _owners: Dictionary = {}       # Pad -> Player
var _assignment: Dictionary = {}   # Player -> Pad (répartition des bots)
var _assign_timer := 0.0
var _will_move := false
var _moved := false


func setup() -> void:
	var count := maxi(1, participants().size() - 1)
	for pos in random_points(count, 3.2, 1.5, Arena.RADIUS - 2.2):
		var pad := spawn_pad(pos, PAD_RADIUS, Palette.YELLOW)
		pad.set_symbol("circle", Color.WHITE)
		pads.append(pad)
	_will_move = rng.randf() < 0.35


func get_instruction() -> String:
	var n := participants().size()
	return "%d places pour %d joueurs : prends-en une !" % [maxi(1, n - 1), n]


func tick(delta: float) -> void:
	_owners = _compute_owners()
	for pad in pads:
		if _owners.has(pad):
			var holder: Player = _owners[pad]
			pad.set_color(holder.color)
			pad.set_glow(0.9)
		else:
			pad.set_color(Palette.YELLOW)
			pad.set_glow(0.35)
	_assign_timer -= delta
	if _assign_timer <= 0.0:
		_assign_timer = 0.4
		_assign_bots()
	if _will_move and not _moved and elapsed >= 3.5:
		_moved = true
		_move_pads()


func _move_pads() -> void:
	var points := random_points(pads.size(), 3.2, 1.5, Arena.RADIUS - 2.2)
	for i in pads.size():
		var tw := pads[i].create_tween()
		tw.tween_property(pads[i], "global_position", points[i], 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	Audio.play("whistle")
	ctx.prompt({"type": "text", "caption": "LES PLACES BOUGENT !", "color": Palette.CORAL})


func finish() -> void:
	super()
	_owners = _compute_owners()


func evaluate(p: Player) -> bool:
	return _owners.values().has(p)


func fail_reason(_p: Player) -> String:
	return "PAS DE PLACE !"


## Pour chaque plateforme, le joueur le plus proche de son centre (s'il est dessus).
func _compute_owners() -> Dictionary:
	var owners := {}
	for pad in pads:
		var best: Player = null
		var best_d := INF
		for p in participants():
			if p.is_ghost or not pad.contains(p.global_position, 0.15):
				continue
			var d := Challenge.flat_distance(p.global_position, pad.global_position)
			if d < best_d:
				best_d = d
				best = p
		if best:
			owners[pad] = best
	return owners


## Répartition gloutonne : chaque plateforme va au joueur le plus proche.
func _assign_bots() -> void:
	_assignment.clear()
	var pairs: Array = []
	for p in participants():
		for pad in pads:
			pairs.append([Challenge.flat_distance(p.global_position, pad.global_position), p, pad])
	pairs.sort_custom(func(a, b): return a[0] < b[0])
	var taken := {}
	for pair in pairs:
		var p: Player = pair[1]
		var pad: Pad = pair[2]
		if _assignment.has(p) or taken.has(pad):
			continue
		_assignment[p] = pad
		taken[pad] = true


func get_bot_goal(p: Player) -> BotGoal:
	var pad: Pad = _assignment.get(p, null)
	if pad == null:
		pad = Challenge.nearest_pad(pads, p.global_position)
	if pad == null:
		return wander_goal(p)
	var goal := BotGoal.at(pad.global_position, 0.25, 1.0)
	# Si quelqu'un d'autre est sur « ma » place : je le bouscule
	if pad.contains(p.global_position, 0.6):
		for other in participants():
			if other != p and not other.is_ghost and pad.contains(other.global_position, 0.3):
				if Challenge.flat_distance(other.global_position, p.global_position) < 1.6:
					goal = BotGoal.at(other.global_position, 0.1, 1.0)
					goal.action = true
				break
	return goal
