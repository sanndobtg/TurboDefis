class_name SumoChallenge
extends Challenge
## VOLE ! « BOUSCULADE » — La zone rouge se referme vers le centre.
## Reste dans la zone sûre et éjecte tes rivaux avec un dash surpuissant (ACTION) !

const FINAL_RADIUS := 5.0
const OUT_LIMIT := 1.0

var safe_radius := Arena.RADIUS
var _danger_mesh: TorusMesh
var _edge_mesh: TorusMesh
var _out: Dictionary = {}


func setup() -> void:
	_danger_mesh = MeshKit.torus(Arena.RADIUS - 0.01, Arena.RADIUS + 0.6, 128, 4)
	var danger := MeshKit.add(self, _danger_mesh, Mats.transparent(Palette.CORAL, 0.38, 0.8), Vector3(0, 0.06, 0), false)
	danger.scale = Vector3(1.0, 0.02, 1.0)
	_edge_mesh = MeshKit.torus(Arena.RADIUS - 0.12, Arena.RADIUS, 128, 6)
	var edge := MeshKit.add(self, _edge_mesh, Mats.unshaded(Color.WHITE, 0.95), Vector3(0, 0.08, 0), false)
	edge.scale = Vector3(1.0, 0.1, 1.0)


func get_instruction() -> String:
	return "Reste dans la zone et éjecte tes rivaux (ACTION) !"


func start() -> void:
	super()
	for p in participants():
		p.tuning.dash_mult *= 1.6


func tick(delta: float) -> void:
	safe_radius = lerpf(Arena.RADIUS, FINAL_RADIUS, clampf(elapsed / (ctx.play_time * 0.8), 0.0, 1.0))
	_danger_mesh.inner_radius = safe_radius
	_edge_mesh.inner_radius = safe_radius - 0.12
	_edge_mesh.outer_radius = safe_radius
	for p in participants():
		if not is_pending(p):
			continue
		var d := Vector2(p.global_position.x, p.global_position.z).length()
		var out_time := float(_out.get(p, 0.0))
		if d > safe_radius:
			out_time += delta
			if out_time > OUT_LIMIT:
				fail(p, "HORS ZONE !")
		else:
			out_time = maxf(0.0, out_time - delta * 0.5)
		_out[p] = out_time


func evaluate(p: Player) -> bool:
	return Vector2(p.global_position.x, p.global_position.z).length() <= safe_radius + 0.2


func fail_reason(_p: Player) -> String:
	return "HORS ZONE !"


func get_bot_goal(p: Player) -> BotGoal:
	var m := memory(p)
	var my_r := Vector2(p.global_position.x, p.global_position.z).length()
	# Un rival tout proche et plus près du bord que moi ? Je fonce dessus.
	if playing:
		for other in participants():
			if other == p or other.is_ghost:
				continue
			var d := Challenge.flat_distance(other.global_position, p.global_position)
			var other_r := Vector2(other.global_position.x, other.global_position.z).length()
			if d < 2.0 and other_r > my_r - 0.3 and rng.randf() < p.bot_skill:
				var goal := BotGoal.at(other.global_position, 0.1, 1.0)
				goal.action = true
				return goal
	if not m.has("spot") or float(m.get("spot_time", 0.0)) < elapsed:
		m["spot"] = ctx.arena.random_point(rng, 0.0, maxf(safe_radius * 0.5, 1.5))
		m["spot_time"] = elapsed + rng.randf_range(0.8, 1.6)
	return BotGoal.at(m["spot"], 0.6, 1.0)
