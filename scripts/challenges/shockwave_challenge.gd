class_name ShockwaveChallenge
extends Challenge
## SURVIS ! « ONDE DE CHOC » — Des ondes s'élargissent sur le sol :
## saute au bon moment pour passer par-dessus !

const BAND := 0.5
const HIT_HEIGHT := 0.55
const WARN_TIME := 0.6

var _schedule: Array[Dictionary] = []  # {time, origin, speed, warned, launched}
var _waves: Array[Dictionary] = []     # {origin, radius, speed, mesh, node, hits}
var _core_mat: StandardMaterial3D


func setup() -> void:
	var core := Node3D.new()
	add_child(core)
	MeshKit.add(core, MeshKit.cylinder(1.0, 1.25, 0.35, 40), Mats.toy(Palette.NAVY), Vector3(0, 0.18, 0))
	_core_mat = Mats.glow(Palette.ORANGE, 1.2)
	var dome := MeshKit.add(core, MeshKit.sphere(0.75, 32), _core_mat, Vector3(0, 0.35, 0))
	dome.scale = Vector3(1.0, 0.6, 1.0)

	var t := 0.25
	var count := rng.randi_range(4, 5)
	for i in count:
		var origin := Vector3.ZERO
		if i > 0 and rng.randf() < 0.45:
			origin = ctx.arena.random_point(rng, 3.0, 8.0)
		_schedule.append({
			"time": t, "origin": origin, "speed": rng.randf_range(6.3, 8.0) + i * 0.35,
			"warned": false, "launched": false,
		})
		t += rng.randf_range(1.05, 1.5)


func get_instruction() -> String:
	return "Saute au-dessus des ondes de choc !"


func tick(delta: float) -> void:
	_core_mat.emission_energy_multiplier = 1.2 + 0.8 * sin(elapsed * 8.0)
	for s in _schedule:
		var origin: Vector3 = s["origin"]
		if not bool(s["warned"]) and elapsed >= float(s["time"]) - WARN_TIME:
			s["warned"] = true
			ctx.fx.ring(origin, Palette.ORANGE, 1.6, WARN_TIME)
		if not bool(s["launched"]) and elapsed >= float(s["time"]):
			s["launched"] = true
			_launch(origin, float(s["speed"]))

	for w in _waves.duplicate():
		w["radius"] = float(w["radius"]) + float(w["speed"]) * delta
		var r: float = w["radius"]
		var mesh: TorusMesh = w["mesh"]
		mesh.inner_radius = maxf(0.02, r - BAND * 0.5)
		mesh.outer_radius = r + BAND * 0.5
		if r > Arena.RADIUS * 2.2:
			(w["node"] as Node3D).queue_free()
			_waves.erase(w)
			continue
		_check_hits(w)


func _launch(origin: Vector3, speed: float) -> void:
	var mesh := MeshKit.torus(0.02, BAND, 96, 10)
	var node := MeshKit.add(self, mesh, Mats.glow(Palette.ORANGE, 2.2), origin + Vector3(0, 0.28, 0), false)
	node.scale = Vector3(1.0, 1.2, 1.0)
	_waves.append({"origin": origin, "radius": 0.0, "speed": speed, "mesh": mesh, "node": node, "hits": {}})
	Audio.play_varied("wave")
	ctx.shake(0.12)


func _check_hits(w: Dictionary) -> void:
	var origin: Vector3 = w["origin"]
	var r: float = w["radius"]
	var hits: Dictionary = w["hits"]
	for p in participants():
		if hits.has(p) or p.is_ghost or not ctx.arena.is_inside(p.global_position, -0.5):
			continue
		var d := Challenge.flat_distance(p.global_position, origin)
		if absf(d - r) < BAND * 0.5 + 0.3 and feet_height(p) < HIT_HEIGHT:
			hits[p] = true
			p.knockback(Challenge.flat_direction(origin, p.global_position), 7.0, 6.5, 0.5)
			ctx.fx.burst(p.global_position + Vector3(0, 0.5, 0), Palette.ORANGE, 14, 5.0)
			Audio.play_varied("impact", -6.0)
			if is_pending(p):
				fail(p, "TOUCHÉ !")


func get_bot_goal(p: Player) -> BotGoal:
	var goal := wander_goal(p, 7.0)
	for w in _waves:
		var d := Challenge.flat_distance(p.global_position, w["origin"])
		var ahead := d - float(w["radius"])
		if ahead > -0.2 and ahead < float(w["speed"]) * 0.3:
			goal.jump = true
	return goal
