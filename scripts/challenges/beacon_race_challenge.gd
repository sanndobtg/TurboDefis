class_name BeaconRaceChallenge
extends Challenge
## BOUGE ! « COURSE À LA BALISE » — Touche la balise avant la fin du chrono.
## Elle se téléporte toutes les 2,6 s ! Les premiers arrivés gagnent un bonus.

const TOUCH_RADIUS := 1.35
const JUMP_EVERY := 2.6
const RANK_BONUS := [200, 120, 60]

var beacon: Node3D
var _orb_mat: StandardMaterial3D
var _next_jump := JUMP_EVERY
var _rank := 0
var _orbit := false
var _orbit_angle := 0.0
var _orbit_radius := 9.0


func setup() -> void:
	beacon = _make_beacon()
	add_child(beacon)
	# Balise placée à l'opposé du groupe de joueurs
	var center := Vector3.ZERO
	for p in participants():
		center += p.global_position
	center /= float(maxi(1, participants().size()))
	var angle := atan2(center.z, center.x) + PI + rng.randf_range(-0.6, 0.6)
	if Vector2(center.x, center.z).length() < 1.0:
		angle = rng.randf() * TAU
	_orbit_angle = angle
	_orbit_radius = rng.randf_range(8.5, 10.5)
	beacon.global_position = Vector3(cos(angle) * _orbit_radius, 0.0, sin(angle) * _orbit_radius)
	_orbit = rng.randf() < 0.4


func get_instruction() -> String:
	if _orbit:
		return "Touche la balise ! Elle tourne… et se téléporte !"
	return "Touche la balise avant qu'elle ne se téléporte !"


func tick(delta: float) -> void:
	if _orbit:
		_orbit_angle += delta * 0.45
		beacon.global_position = Vector3(cos(_orbit_angle) * _orbit_radius, 0.0, sin(_orbit_angle) * _orbit_radius)
	# Clignote juste avant de se téléporter
	var warn := elapsed > _next_jump - 0.5
	_orb_mat.emission_energy_multiplier = 1.0 + (3.0 * (0.5 + 0.5 * sin(elapsed * 30.0)) if warn else 1.5)
	if elapsed >= _next_jump:
		_next_jump += JUMP_EVERY
		_teleport()

	for p in participants():
		if not is_pending(p):
			continue
		if Challenge.flat_distance(p.global_position, beacon.global_position) < TOUCH_RADIUS and feet_height(p) < 2.5:
			var bonus := 0
			if _rank < RANK_BONUS.size():
				bonus = int(RANK_BONUS[_rank])
			_rank += 1
			succeed(p, bonus, "%d%s !" % [_rank, "ER" if _rank == 1 else "E"])
			ctx.fx.ring(beacon.global_position, p.color, 2.5)


func _teleport() -> void:
	ctx.fx.ring(beacon.global_position, Palette.CORAL, 2.0)
	var from := beacon.global_position
	var dest := from
	for i in 20:
		dest = ctx.arena.random_point(rng, 4.0, Arena.RADIUS - 2.0)
		if Challenge.flat_distance(dest, from) > 8.0:
			break
	_orbit_angle = atan2(dest.z, dest.x)
	_orbit_radius = Vector2(dest.x, dest.z).length()
	beacon.global_position = dest
	ctx.fx.ring(dest, Palette.CORAL, 2.5)
	Audio.play("warning")


func evaluate(_p: Player) -> bool:
	return false  # ceux qui sont encore en attente n'ont pas touché la balise


func fail_reason(_p: Player) -> String:
	return "TROP LENT !"


func get_bot_goal(p: Player) -> BotGoal:
	if not is_pending(p):
		return wander_goal(p)
	return BotGoal.at(beacon.global_position, 0.3, 1.0)


func _make_beacon() -> Node3D:
	var root := Node3D.new()
	MeshKit.add(root, MeshKit.cylinder(0.95, 1.05, 0.16, 40), Mats.toy(Color.WHITE), Vector3(0, 0.08, 0))
	MeshKit.add(root, MeshKit.cylinder(0.75, 0.75, 0.05, 40), Mats.toy(Palette.CORAL), Vector3(0, 0.18, 0))
	MeshKit.add(root, MeshKit.cylinder(0.09, 0.09, 2.6, 12), Mats.toy(Palette.YELLOW), Vector3(0, 1.4, 0))
	_orb_mat = Mats.glow(Palette.CORAL, 2.5)
	MeshKit.add(root, MeshKit.sphere(0.32, 24), _orb_mat, Vector3(0, 2.85, 0))
	var flag := MeshKit.add(root, MeshKit.quad(Vector2(1.0, 0.65)), Mats.unshaded(Palette.CORAL), Vector3(0.55, 2.3, 0))
	flag.name = "Flag"
	var beam_mat := Mats.unshaded(Palette.CORAL, 0.18)
	beam_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	MeshKit.add(root, MeshKit.cylinder(0.5, 0.5, 12.0, 24), beam_mat, Vector3(0, 6.0, 0), false)
	var light := OmniLight3D.new()
	light.light_color = Palette.CORAL
	light.light_energy = 2.0
	light.omni_range = 4.0
	light.position = Vector3(0, 2.8, 0)
	root.add_child(light)
	return root
