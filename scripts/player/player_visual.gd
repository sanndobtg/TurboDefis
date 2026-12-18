class_name PlayerVisual
extends Node3D
## Modèle 3D du personnage (combinaison + casque à visière), construit en code,
## et ses animations procédurales : course, saut, atterrissage, dash, joie…
## Le modèle regarde vers +Z.

const HIP_Y := 0.6

var color := Color.WHITE

var _root: Node3D
var _upper: Node3D
var _head: Node3D
var _arm_l: Node3D
var _arm_r: Node3D
var _leg_l: Node3D
var _leg_r: Node3D
var _ring: MeshInstance3D
var _ring_mat: StandardMaterial3D
var _suit_mat: StandardMaterial3D
var _suit_dark_mat: StandardMaterial3D
var _materials: Array[StandardMaterial3D] = []
var _meshes: Array[MeshInstance3D] = []

var _time := 0.0
var _phase := 0.0
var _squash := 0.0
var _celebrate := 0.0
var _sad := 0.0
var _hit := 0.0
var _carrying := false
var _ghost := false


func build(p_color: Color) -> void:
	color = p_color
	_suit_mat = _track(Mats.toy(color, 0.38))
	_suit_dark_mat = _track(Mats.toy(color.darkened(0.28), 0.45))
	var white := _track(Mats.toy(Color(0.97, 0.98, 1.0), 0.3))
	var visor := _track(Mats.solid(Color(0.06, 0.09, 0.2), 0.06, 0.35))
	visor.clearcoat_enabled = true
	visor.clearcoat = 1.0
	visor.clearcoat_roughness = 0.05
	visor.rim_enabled = true
	visor.rim = 0.6
	var gleam := _track(Mats.unshaded(Color.WHITE, 0.85))

	# Anneau de couleur au sol (repère du joueur)
	_ring_mat = Mats.unshaded(color, 0.75)
	_ring = MeshKit.add(self, MeshKit.torus(0.5, 0.64, 40, 6), _ring_mat, Vector3(0, 0.035, 0), false)
	_ring.scale = Vector3(1.0, 0.08, 1.0)

	_root = Node3D.new()
	add_child(_root)

	# Jambes + chaussures
	_leg_l = _make_leg(-0.17, white)
	_leg_r = _make_leg(0.17, white)

	# Haut du corps (pivote au niveau des hanches)
	_upper = Node3D.new()
	_upper.position = Vector3(0, HIP_Y, 0)
	_root.add_child(_upper)

	var body := _mesh(_upper, MeshKit.capsule(0.37, 0.95), _suit_mat, Vector3(0, 0.36, 0))
	body.scale = Vector3(1.0, 1.0, 0.9)
	var belt := _mesh(_upper, MeshKit.torus(0.31, 0.39, 40, 8), white, Vector3(0, 0.14, 0))
	belt.scale = Vector3(1.0, 0.55, 0.9)
	var chest := _mesh(_upper, MeshKit.sphere(0.2, 20), white, Vector3(0, 0.42, 0.3))
	chest.scale = Vector3(1.1, 1.15, 0.32)
	var badge := _mesh(_upper, MeshKit.sphere(0.075, 12), _suit_dark_mat, Vector3(0, 0.44, 0.36))
	badge.scale = Vector3(1.0, 1.0, 0.4)
	var pack := _mesh(_upper, MeshKit.box(Vector3(0.44, 0.48, 0.2)), white, Vector3(0, 0.42, -0.33))
	pack.rotation.x = -0.08
	_mesh(_upper, MeshKit.capsule(0.06, 0.34), _suit_dark_mat, Vector3(-0.14, 0.45, -0.44))
	_mesh(_upper, MeshKit.capsule(0.06, 0.34), _suit_dark_mat, Vector3(0.14, 0.45, -0.44))

	# Tête : casque, bande blanche, visière et reflet
	_head = Node3D.new()
	_head.position = Vector3(0, 0.74, 0)
	_upper.add_child(_head)
	_mesh(_head, MeshKit.sphere(0.36, 36), _suit_mat, Vector3(0, 0.24, 0))
	var stripe := _mesh(_head, MeshKit.torus(0.345, 0.385, 48, 6), white, Vector3(0, 0.24, 0))
	stripe.rotation.z = PI / 2.0
	stripe.scale = Vector3(1.0, 1.0, 0.55)
	var visor_mesh := _mesh(_head, MeshKit.sphere(0.27, 32), visor, Vector3(0, 0.2, 0.19))
	visor_mesh.scale = Vector3(1.16, 0.78, 0.62)
	var shine := _mesh(_head, MeshKit.capsule(0.028, 0.16, 8), gleam, Vector3(0.11, 0.27, 0.33), false)
	shine.rotation = Vector3(0.3, 0.0, 0.7)
	for side in [-1.0, 1.0]:
		var ear := _mesh(_head, MeshKit.cylinder(0.09, 0.09, 0.08, 16), white, Vector3(0.355 * side, 0.22, 0.0))
		ear.rotation.z = PI / 2.0

	# Bras (pivot à l'épaule) + gants
	_arm_l = _make_arm(-1.0, white)
	_arm_r = _make_arm(1.0, white)


func _make_leg(x: float, white: StandardMaterial3D) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = Vector3(x, HIP_Y, 0)
	_root.add_child(pivot)
	_mesh(pivot, MeshKit.capsule(0.13, 0.52), _suit_dark_mat, Vector3(0, -0.24, 0))
	var shoe := _mesh(pivot, MeshKit.sphere(0.16, 20), white, Vector3(0, -0.52, 0.05))
	shoe.scale = Vector3(0.9, 0.58, 1.3)
	return pivot


func _make_arm(side: float, white: StandardMaterial3D) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = Vector3(0.41 * side, 0.66, 0)
	_upper.add_child(pivot)
	_mesh(pivot, MeshKit.capsule(0.105, 0.44), _suit_mat, Vector3(0, -0.2, 0))
	_mesh(pivot, MeshKit.sphere(0.125, 16), white, Vector3(0, -0.44, 0))
	return pivot


func _mesh(parent: Node3D, mesh: Mesh, material: StandardMaterial3D, pos: Vector3, shadows: bool = true) -> MeshInstance3D:
	var mi := MeshKit.add(parent, mesh, material, pos, shadows)
	_meshes.append(mi)
	return mi


func _track(m: StandardMaterial3D) -> StandardMaterial3D:
	_materials.append(m)
	return m


## Change la couleur de la combinaison (mode Par équipes).
func recolor(p_color: Color) -> void:
	color = p_color
	_suit_mat.albedo_color = Color(p_color.r, p_color.g, p_color.b, _suit_mat.albedo_color.a)
	var dark := p_color.darkened(0.28)
	_suit_dark_mat.albedo_color = Color(dark.r, dark.g, dark.b, _suit_dark_mat.albedo_color.a)
	_ring_mat.albedo_color = Color(p_color.r, p_color.g, p_color.b, 0.75)


## Appelé par Player à chaque frame physique.
func animate(delta: float, speed_ratio: float, on_floor: bool, vertical_speed: float, stunned: bool, dashing: bool) -> void:
	_time += delta
	_celebrate = maxf(_celebrate - delta, 0.0)
	_sad = maxf(_sad - delta, 0.0)
	_hit = maxf(_hit - delta, 0.0)
	var s := clampf(speed_ratio, 0.0, 1.6)
	var run := minf(s * 1.6, 1.0)
	if on_floor:
		_phase += delta * (6.0 + 8.0 * s) * run

	var swing := sin(_phase) * 0.95 * run
	var leg_l := swing
	var leg_r := -swing
	var arm_lx := -swing * 0.8
	var arm_rx := swing * 0.8
	var arm_lz := -0.16
	var arm_rz := 0.16
	var tilt := 0.16 * minf(s, 1.0)
	var bob := absf(sin(_phase)) * 0.075 * run
	var head_x := 0.0

	if not on_floor:
		leg_l = 0.55
		leg_r = -0.35
		arm_lx = -0.2
		arm_rx = -0.2
		var raise := 1.9 if vertical_speed > 0.0 else 1.25
		arm_lz = -raise
		arm_rz = raise
		tilt = 0.05
		bob = 0.0
	if dashing:
		tilt = 0.6
		arm_lx = 1.1
		arm_rx = 1.1
		arm_lz = -0.3
		arm_rz = 0.3
	if _carrying:
		arm_lx = 0.0
		arm_rx = 0.0
		arm_lz = -2.75
		arm_rz = 2.75
	if _celebrate > 0.0:
		var wave := sin(_time * 16.0) * 0.35
		arm_lz = -2.45 + wave
		arm_rz = 2.45 + wave
		arm_lx = 0.0
		arm_rx = 0.0
		bob += absf(sin(_time * 11.0)) * 0.14
		head_x = -0.15
	if _sad > 0.0:
		tilt = 0.32
		head_x = 0.45
		arm_lz = -0.05
		arm_rz = 0.05
		arm_lx = 0.25
		arm_rx = 0.25

	var k := clampf(delta * 16.0, 0.0, 1.0)
	_leg_l.rotation.x = lerpf(_leg_l.rotation.x, leg_l, k)
	_leg_r.rotation.x = lerpf(_leg_r.rotation.x, leg_r, k)
	_arm_l.rotation.x = lerpf(_arm_l.rotation.x, arm_lx, k)
	_arm_r.rotation.x = lerpf(_arm_r.rotation.x, arm_rx, k)
	_arm_l.rotation.z = lerpf(_arm_l.rotation.z, arm_lz, k)
	_arm_r.rotation.z = lerpf(_arm_r.rotation.z, arm_rz, k)
	_upper.rotation.x = lerpf(_upper.rotation.x, tilt, k)
	_head.rotation.x = lerpf(_head.rotation.x, head_x, k)
	_head.rotation.y = sin(_time * 0.9) * 0.12 * (1.0 - run)

	# Squash & stretch
	_squash = move_toward(_squash, 0.0, delta * 3.5)
	var breath := sin(_time * 3.1) * 0.018 * (1.0 - run)
	var stretch := 0.0
	if not on_floor:
		stretch = clampf(vertical_speed * 0.012, -0.08, 0.1)
	var sq := _squash
	_root.scale = Vector3(1.0 + sq * 0.22, 1.0 - sq * 0.28 + breath + stretch, 1.0 + sq * 0.22)
	_root.position.y = bob

	# Étourdi : le personnage vacille
	if stunned:
		_root.rotation.z = sin(_time * 28.0) * 0.32
	else:
		_root.rotation.z = lerpf(_root.rotation.z, 0.0, k)

	# Flash blanc quand on est touché
	if _hit > 0.0:
		_suit_mat.emission_enabled = true
		_suit_mat.emission = Color.WHITE
		_suit_mat.emission_energy_multiplier = _hit * 3.0
	elif _suit_mat.emission_enabled:
		_suit_mat.emission_enabled = false

	_ring.visible = on_floor and not _ghost
	var ring_pulse := 1.0 + sin(_time * 5.0) * 0.04
	_ring.scale = Vector3(ring_pulse, 0.08, ring_pulse)


func on_jump() -> void:
	_squash = -0.55


func on_land() -> void:
	_squash = 0.75


func on_dash() -> void:
	_squash = -0.35


func on_hit() -> void:
	_hit = 0.35


func celebrate() -> void:
	_celebrate = 1.3
	_sad = 0.0


func sad() -> void:
	_sad = 1.3
	_celebrate = 0.0


func set_carrying(on: bool) -> void:
	_carrying = on


func pop_in() -> void:
	_root.scale = Vector3.ONE * 0.2
	_squash = -0.6


func set_ghost(on: bool) -> void:
	_ghost = on
	for m in _materials:
		if on:
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.albedo_color.a = 0.32
		else:
			m.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED
			m.albedo_color.a = 1.0
	for mi in _meshes:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if on else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
