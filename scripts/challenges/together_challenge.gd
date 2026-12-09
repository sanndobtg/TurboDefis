class_name TogetherChallenge
extends Challenge
## COOPÈRE ! « TOUS ENSEMBLE » — Une zone se déplace dans l'arène.
## Si assez de joueurs sont dedans à la fin, tout le monde passe.
## Sinon, ceux qui sont restés dehors sont punis.

var zone: Pad
var needed := 1
var _waypoint := Vector3.ZERO
var _speed := 2.2
var _velocity := Vector3.ZERO
var _group_ok := false


func setup() -> void:
	var n := participants().size()
	needed = ceili(n * 0.6)
	var radius := clampf(1.4 + 0.24 * n, 1.7, 3.4)
	zone = spawn_pad(ctx.arena.random_point(rng, 0.0, 4.0), radius, Palette.GREEN)
	zone.set_text("0/%d" % needed, Palette.NAVY, 120)
	zone.set_pulse(0.6)
	_waypoint = _new_waypoint()


func get_instruction() -> String:
	return "Tous ensemble ! Il faut %d joueurs dans la zone mobile." % needed


func tick(delta: float) -> void:
	_speed = lerpf(2.0, 3.4, clampf(elapsed / ctx.play_time, 0.0, 1.0))
	var to := _waypoint - zone.global_position
	to.y = 0.0
	if to.length() < 0.4:
		_waypoint = _new_waypoint()
	else:
		_velocity = to.normalized() * _speed
		zone.global_position += _velocity * delta
	var count := _inside().size()
	zone.set_text("%d/%d" % [count, needed], Palette.NAVY, 120)
	zone.set_color(Palette.GREEN if count >= needed else Palette.YELLOW)
	ctx.prompt({"type": "counter", "caption": "DANS LA ZONE", "value": "%d / %d" % [count, needed]})


func _new_waypoint() -> Vector3:
	var limit := Arena.RADIUS - zone.radius - 1.2
	var p := ctx.arena.random_point(rng, 2.0, limit)
	for i in 10:
		if Challenge.flat_distance(p, zone.global_position) > 5.0:
			break
		p = ctx.arena.random_point(rng, 2.0, limit)
	return p


func _inside() -> Array[Player]:
	var list: Array[Player] = []
	for p in participants():
		if not p.is_ghost and zone.contains(p.global_position):
			list.append(p)
	return list


func finish() -> void:
	super()
	var inside := _inside()
	_group_ok = inside.size() >= needed
	if _group_ok:
		for p in inside:
			succeed(p, 150, "ÉQUIPE !")
		ctx.prompt({"type": "text", "caption": "BRAVO L'ÉQUIPE !", "color": Palette.GREEN})
	else:
		ctx.prompt({"type": "text", "caption": "GROUPE INSUFFISANT…", "color": Palette.CORAL})


func evaluate(p: Player) -> bool:
	return _group_ok or zone.contains(p.global_position)


func fail_reason(_p: Player) -> String:
	return "RESTÉ DEHORS !"


func get_bot_goal(p: Player) -> BotGoal:
	if bot_errs(p, 0.3) and elapsed < 3.0:
		return wander_goal(p)
	var lead := zone.global_position + _velocity * 0.6
	return BotGoal.at(lead, zone.radius * 0.45, 1.0)
