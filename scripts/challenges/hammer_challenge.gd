class_name HammerChallenge
extends Challenge
## SURVIS ! « COUP DE MARTEAU » — Des marteaux géants s'abattent sur l'arène.
## Sors des cercles rouges avant l'impact !

const STRIKE_RADIUS := 2.1
const WARN_TIME := 1.0

var _next_strike := 0.15
var _interval := 0.95
var _strikes: Array[Dictionary] = []  # {pos, time, marker, ring, slammed}


func setup() -> void:
	pass


func get_instruction() -> String:
	return "Sors des cercles rouges avant l'impact du marteau !"


func tick(_delta: float) -> void:
	if elapsed >= _next_strike and elapsed < ctx.play_time - WARN_TIME + 0.05:
		_schedule_strike()
		_interval = maxf(0.5, _interval * 0.92)
		_next_strike += _interval
	for s in _strikes:
		if bool(s["slammed"]):
			continue
		var t := clampf((elapsed - (float(s["time"]) - WARN_TIME)) / WARN_TIME, 0.0, 1.0)
		var ring: Node3D = s["ring"]
		var k := lerpf(1.7, 1.0, t)
		ring.scale = Vector3(k, 0.12, k)
		if elapsed >= float(s["time"]):
			s["slammed"] = true
			_slam(s)


func _schedule_strike() -> void:
	var pos := ctx.arena.random_point(rng, 0.0, Arena.RADIUS - 1.5)
	var victims: Array[Player] = []
	for p in participants():
		if is_pending(p) and not p.is_ghost:
			victims.append(p)
	if not victims.is_empty() and rng.randf() < 0.7:
		var v: Player = victims[rng.randi() % victims.size()]
		var lead := Vector3(v.velocity.x, 0.0, v.velocity.z) * 0.45
		pos = ctx.arena.clamp_inside(v.global_position + lead, 1.2)
		pos.y = Arena.FLOOR_Y
	var marker := MeshKit.add(self, MeshKit.cylinder(STRIKE_RADIUS, STRIKE_RADIUS, 0.04, 48), Mats.transparent(Palette.CORAL, 0.45, 0.6), pos + Vector3(0, 0.05, 0), false)
	var ring := MeshKit.add(self, MeshKit.torus(STRIKE_RADIUS - 0.12, STRIKE_RADIUS, 64, 6), Mats.unshaded(Color.WHITE, 0.9), pos + Vector3(0, 0.08, 0), false)
	ring.scale = Vector3(1.7, 0.12, 1.7)
	_strikes.append({"pos": pos, "time": elapsed + WARN_TIME, "marker": marker, "ring": ring, "slammed": false})
	Audio.play("warning", -4.0)


func _slam(s: Dictionary) -> void:
	var pos: Vector3 = s["pos"]
	var hammer := _make_hammer()
	add_child(hammer)
	hammer.global_position = pos + Vector3(0, 14.0, 0)
	hammer.rotation.y = rng.randf() * TAU
	var tw := hammer.create_tween()
	tw.tween_property(hammer, "global_position", pos + Vector3(0, 1.15, 0), 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(_impact.bind(s))
	tw.tween_interval(0.35)
	tw.tween_property(hammer, "global_position", pos + Vector3(0, 16.0, 0), 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(hammer.queue_free)


func _impact(s: Dictionary) -> void:
	var pos: Vector3 = s["pos"]
	(s["marker"] as Node3D).queue_free()
	(s["ring"] as Node3D).queue_free()
	ctx.fx.ring(pos, Palette.YELLOW, 3.6, 0.4)
	ctx.fx.burst(pos + Vector3(0, 0.3, 0), Color(1, 1, 1, 0.9), 20, 7.0, 0.25)
	ctx.shake(0.35)
	Audio.play_varied("impact")
	for p in participants():
		if p.is_ghost:
			continue
		if Challenge.flat_distance(p.global_position, pos) < STRIKE_RADIUS + 0.35 and feet_height(p) < 2.4:
			p.knockback(Challenge.flat_direction(pos, p.global_position), 9.0, 6.0, 0.6)
			if is_pending(p):
				fail(p, "ÉCRASÉ !")


func get_bot_goal(p: Player) -> BotGoal:
	for s in _strikes:
		if bool(s["slammed"]):
			continue
		var pos: Vector3 = s["pos"]
		var d := Challenge.flat_distance(p.global_position, pos)
		if d < STRIKE_RADIUS + 0.7:
			var away := Challenge.flat_direction(pos, p.global_position)
			if away == Vector3.ZERO:
				away = Vector3(rng.randf_range(-1, 1), 0, rng.randf_range(-1, 1)).normalized()
			var escape := ctx.arena.clamp_inside(p.global_position + away * (STRIKE_RADIUS + 1.6 - d), 1.5)
			# Si le bord est trop proche, on part plutôt vers le centre
			if Challenge.flat_distance(escape, pos) < STRIKE_RADIUS + 0.5:
				escape = pos + Challenge.flat_direction(pos, Vector3.ZERO) * (STRIKE_RADIUS + 1.8)
			return BotGoal.at(escape, 0.3, 1.0)
	return wander_goal(p, 7.0)


func _make_hammer() -> Node3D:
	var root := Node3D.new()
	var head := MeshKit.add(root, MeshKit.cylinder(1.2, 1.2, 2.8, 40), Mats.toy(Color("#ff3d6e")), Vector3.ZERO)
	head.rotation.z = PI / 2.0
	for x in [-0.95, 0.95]:
		var band := MeshKit.add(root, MeshKit.cylinder(1.24, 1.24, 0.3, 40), Mats.toy(Palette.YELLOW), Vector3(x, 0, 0))
		band.rotation.z = PI / 2.0
	MeshKit.add(root, MeshKit.cylinder(0.22, 0.22, 9.0, 16), Mats.toy(Color("#ff3d6e")), Vector3(0, 5.6, 0))
	MeshKit.add(root, MeshKit.cylinder(0.3, 0.3, 0.4, 16), Mats.toy(Palette.YELLOW), Vector3(0, 1.3, 0))
	return root
