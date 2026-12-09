class_name Arena
extends Node3D
## Le monde « Îles Pop » : plateforme flottante circulaire, ciel, lumière,
## îles du décor, nuages, montgolfières et confettis.
## Tout est construit en code pour pouvoir varier les couleurs facilement.

const RADIUS := 13.0
const FLOOR_Y := 0.0
const WORLD_NAME := "ÎLES POP"

var environment: Environment
var sun: DirectionalLight3D
var floor_material: ShaderMaterial

var _rng := RandomNumberGenerator.new()
var _time := 0.0
var _clouds: Array[Node3D] = []
var _floaters: Array[Dictionary] = []
var _fog_tween: Tween
var _ice_tween: Tween
var _night_tween: Tween
var _base_sun_energy := 1.25


func _ready() -> void:
	_rng.seed = 20261209
	_build_environment()
	_build_platform()
	_build_platform_decor()
	_build_background_islands()
	_build_clouds()
	_build_balloons()
	_build_confetti()


func _process(delta: float) -> void:
	_time += delta
	for cloud in _clouds:
		cloud.position.x += delta * float(cloud.get_meta("speed", 0.5))
		if cloud.position.x > 140.0:
			cloud.position.x = -140.0
	for f in _floaters:
		var node: Node3D = f["node"]
		var base: Vector3 = f["base"]
		node.position = base + Vector3(0, sin(_time * float(f["speed"]) + float(f["phase"])) * float(f["amp"]), 0)
		node.rotation.y += delta * float(f["spin"])


# ---------------------------------------------------------------------------
# Requêtes utilisées par les épreuves
# ---------------------------------------------------------------------------

## Point aléatoire sur la plateforme, entre min_r et max_r du centre.
func random_point(rng: RandomNumberGenerator, min_r: float = 0.0, max_r: float = RADIUS - 1.5) -> Vector3:
	var angle := rng.randf() * TAU
	var r := sqrt(lerpf(min_r * min_r, max_r * max_r, rng.randf()))
	return Vector3(cos(angle) * r, FLOOR_Y, sin(angle) * r)


func is_inside(pos: Vector3, margin: float = 0.0) -> bool:
	return Vector2(pos.x, pos.z).length() <= RADIUS - margin


func clamp_inside(pos: Vector3, margin: float = 1.0) -> Vector3:
	var flat := Vector2(pos.x, pos.z)
	var limit := RADIUS - margin
	if flat.length() > limit:
		flat = flat.normalized() * limit
	return Vector3(flat.x, pos.y, flat.y)


# ---------------------------------------------------------------------------
# Effets d'ambiance pilotés par les modificateurs
# ---------------------------------------------------------------------------

func set_fog(on: bool) -> void:
	if _fog_tween:
		_fog_tween.kill()
	_fog_tween = create_tween()
	_fog_tween.tween_property(environment, "fog_density", 0.055 if on else 0.0035, 0.8)


func set_ice(on: bool) -> void:
	if _ice_tween:
		_ice_tween.kill()
	_ice_tween = create_tween()
	_ice_tween.tween_method(func(v: float) -> void: floor_material.set_shader_parameter("ice", v), 1.0 - float(on), float(on), 0.6)


func set_night(on: bool) -> void:
	if _night_tween:
		_night_tween.kill()
	_night_tween = create_tween().set_parallel(true)
	_night_tween.tween_property(sun, "light_energy", 0.12 if on else _base_sun_energy, 0.8)
	_night_tween.tween_property(environment, "ambient_light_energy", 0.25 if on else 1.0, 0.8)
	_night_tween.tween_property(environment, "background_energy_multiplier", 0.18 if on else 1.0, 0.8)


# ---------------------------------------------------------------------------
# Construction
# ---------------------------------------------------------------------------

func _build_environment() -> void:
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color("#2f86e0")
	sky_mat.sky_horizon_color = Color("#bfe7ff")
	sky_mat.ground_bottom_color = Color("#8fd0f2")
	sky_mat.ground_horizon_color = Color("#cdefff")
	sky_mat.sky_curve = 0.12
	sky_mat.ground_curve = 0.06
	sky_mat.sun_angle_max = 22.0
	var sky := Sky.new()
	sky.sky_material = sky_mat

	environment = Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.ambient_light_sky_contribution = 0.85
	environment.ambient_light_energy = 1.0
	environment.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.tonemap_exposure = 1.05
	environment.tonemap_white = 6.0
	environment.fog_enabled = true
	environment.fog_light_color = Color("#d3edff")
	environment.fog_density = 0.0035
	environment.fog_aerial_perspective = 0.55
	environment.fog_sky_affect = 0.0
	environment.adjustment_enabled = true
	environment.adjustment_saturation = 1.12
	environment.adjustment_contrast = 1.04
	var hq := Settings.high_quality
	environment.glow_enabled = hq
	environment.glow_intensity = 0.55
	environment.glow_bloom = 0.04
	environment.glow_hdr_threshold = 1.1
	environment.ssao_enabled = hq
	environment.ssao_radius = 1.3
	environment.ssao_intensity = 1.5

	var world := WorldEnvironment.new()
	world.environment = environment
	add_child(world)

	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52.0, -38.0, 0.0)
	sun.light_color = Color("#fff4e0")
	sun.light_energy = _base_sun_energy
	sun.shadow_enabled = true
	sun.shadow_blur = 1.5
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_max_distance = 75.0
	add_child(sun)

	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-30.0, 150.0, 0.0)
	fill.light_color = Color("#bcd9ff")
	fill.light_energy = 0.28
	add_child(fill)


func _build_platform() -> void:
	# Collision : un cylindre dont le dessus est à y = 0
	var body := StaticBody3D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	var shape := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = RADIUS
	cyl.height = 2.0
	shape.shape = cyl
	shape.position = Vector3(0, FLOOR_Y - 1.0, 0)
	body.add_child(shape)
	add_child(body)

	floor_material = ShaderMaterial.new()
	floor_material.shader = load("res://shaders/floor.gdshader")
	floor_material.set_shader_parameter("radius", RADIUS)
	MeshKit.add(self, MeshKit.cylinder(RADIUS, RADIUS, 1.4, 128), floor_material, Vector3(0, FLOOR_Y - 0.7, 0))

	# Boudin turquoise brillant tout autour (comme sur la maquette)
	var rim := MeshKit.add(self, MeshKit.torus(RADIUS - 0.34, RADIUS + 0.3, 128, 16), Mats.toy(Color("#2fc4d6"), 0.22), Vector3(0, FLOOR_Y - 0.2, 0))
	rim.name = "Rim"

	# Bandeau d'herbe + rocher flottant sous la plateforme
	MeshKit.add(self, MeshKit.cylinder(RADIUS + 0.12, RADIUS - 0.5, 0.7, 96), Mats.solid(Color("#5cc44a"), 0.9), Vector3(0, FLOOR_Y - 1.65, 0))
	MeshKit.add(self, MeshKit.cylinder(RADIUS - 0.5, 3.0, 7.5, 48), Mats.solid(Color("#b3835a"), 1.0), Vector3(0, FLOOR_Y - 5.75, 0))
	MeshKit.add(self, MeshKit.cylinder(3.0, 0.4, 3.0, 24), Mats.solid(Color("#8f6a49"), 1.0), Vector3(0, FLOOR_Y - 11.0, 0))
	for i in 7:
		var angle := TAU * float(i) / 7.0 + 0.4
		var r := _rng.randf_range(4.0, 9.0)
		var rock := MeshKit.add(self, MeshKit.cylinder(_rng.randf_range(0.8, 1.6), 0.1, _rng.randf_range(2.0, 4.0), 10), Mats.solid(Color("#a27650"), 1.0), Vector3(cos(angle) * r, FLOOR_Y - 9.5 + _rng.randf_range(-1.0, 1.0), sin(angle) * r))
		rock.rotation.y = _rng.randf() * TAU


func _build_platform_decor() -> void:
	# Ressorts décoratifs accrochés au bord (hors zone de jeu)
	var spring_colors := [Palette.BLUE, Palette.CORAL]
	for i in 4:
		var angle := TAU * float(i) / 4.0 + PI / 4.0
		var pos := Vector3(cos(angle), 0.0, sin(angle)) * (RADIUS + 1.6)
		var ledge := MeshKit.add(self, MeshKit.cylinder(1.3, 1.0, 0.6, 32), Mats.solid(Color("#e9dcc6"), 0.9), pos + Vector3(0, FLOOR_Y - 0.9, 0))
		ledge.name = "Ledge%d" % i
		for k in 3:
			var c: Color = spring_colors[k % 2]
			MeshKit.add(self, MeshKit.torus(0.55, 0.78, 32, 10), Mats.toy(c), pos + Vector3(0, FLOOR_Y - 0.45 + k * 0.2, 0))
		MeshKit.add(self, MeshKit.cylinder(1.05, 1.05, 0.22, 32), Mats.toy(Palette.YELLOW), pos + Vector3(0, FLOOR_Y + 0.25, 0))
		MeshKit.add(self, MeshKit.cylinder(0.75, 0.75, 0.05, 32), Mats.toy(Palette.ORANGE), pos + Vector3(0, FLOOR_Y + 0.38, 0))

	# Fanions sur poteaux, à l'extérieur
	var flag_colors := [Palette.CORAL, Palette.YELLOW, Palette.BLUE, Palette.GREEN, Palette.PURPLE]
	for i in 10:
		var angle := TAU * float(i) / 10.0
		var pos := Vector3(cos(angle), 0.0, sin(angle)) * (RADIUS + 0.9)
		if i % 5 == 2:
			continue
		var pole := Node3D.new()
		pole.position = pos + Vector3(0, FLOOR_Y - 1.2, 0)
		add_child(pole)
		MeshKit.add(pole, MeshKit.cylinder(0.07, 0.07, 3.2, 8), Mats.toy(Palette.YELLOW), Vector3(0, 1.6, 0))
		MeshKit.add(pole, MeshKit.sphere(0.14, 12), Mats.toy(Palette.YELLOW), Vector3(0, 3.25, 0))
		var flag := MeshKit.add(pole, MeshKit.quad(Vector2(0.8, 0.55)), Mats.unshaded(flag_colors[i % flag_colors.size()]), Vector3(0.4, 2.85, 0))
		flag.rotation.y = -angle + PI / 2.0


func _build_background_islands() -> void:
	# La caméra regarde vers -Z : on place les îles dans la moitié visible,
	# assez bas pour qu'elles apparaissent derrière l'arène.
	for i in 14:
		var t := (float(i) + 0.5) / 14.0
		var angle := lerpf(-PI / 2.0 - 1.75, -PI / 2.0 + 1.75, t) + _rng.randf_range(-0.12, 0.12)
		var dist := _rng.randf_range(36.0, 88.0)
		var height := _rng.randf_range(-24.0, -6.0)
		var size := _rng.randf_range(4.0, 11.0)
		var island := _make_island(size, i)
		island.position = Vector3(cos(angle) * dist, height, sin(angle) * dist)
		island.rotation.y = _rng.randf() * TAU
		add_child(island)
		_floaters.append({"node": island, "base": island.position, "speed": _rng.randf_range(0.2, 0.45), "phase": _rng.randf() * TAU, "amp": _rng.randf_range(0.3, 0.9), "spin": 0.0})


func _make_island(size: float, seed_index: int) -> Node3D:
	var root := Node3D.new()
	var grass := Mats.solid(Color("#62c94e").lerp(Color("#8fd85a"), _rng.randf()), 0.9)
	var rock := Mats.solid(Color("#b8875c").lerp(Color("#9a7150"), _rng.randf()), 1.0)
	MeshKit.add(root, MeshKit.cylinder(size, size * 1.02, size * 0.22, 32), grass, Vector3.ZERO)
	MeshKit.add(root, MeshKit.cylinder(size * 0.98, size * 0.22, size * 1.1, 24), rock, Vector3(0, -size * 0.66, 0))
	# Arbres
	var trees := _rng.randi_range(1, 4)
	for t in trees:
		var p := Vector3(_rng.randf_range(-0.6, 0.6) * size, size * 0.11, _rng.randf_range(-0.6, 0.6) * size)
		var trunk_h := _rng.randf_range(1.2, 2.4)
		MeshKit.add(root, MeshKit.cylinder(0.18, 0.28, trunk_h, 10), Mats.solid(Color("#8b5a3c"), 1.0), p + Vector3(0, trunk_h * 0.5, 0))
		var leaves := Mats.solid(Color("#3fae45").lerp(Color("#7ccf4f"), _rng.randf()), 0.85)
		for b in 3:
			var radius := _rng.randf_range(0.8, 1.4)
			MeshKit.add(root, MeshKit.sphere(radius, 16), leaves, p + Vector3(_rng.randf_range(-0.5, 0.5), trunk_h + radius * 0.6 + b * 0.3, _rng.randf_range(-0.5, 0.5)))
	# Petite maison colorée
	if seed_index % 3 == 0:
		var house_color: Color = [Palette.CORAL, Palette.PURPLE, Palette.YELLOW, Palette.BLUE][seed_index % 4]
		var hp := Vector3(_rng.randf_range(-0.3, 0.3) * size, size * 0.11, _rng.randf_range(-0.3, 0.3) * size)
		MeshKit.add(root, MeshKit.box(Vector3(2.0, 1.8, 2.0)), Mats.solid(Color("#fff3e2"), 0.8), hp + Vector3(0, 0.9, 0))
		var roof_mesh := PrismMesh.new()
		roof_mesh.size = Vector3(2.4, 1.3, 2.4)
		MeshKit.add(root, roof_mesh, Mats.toy(house_color), hp + Vector3(0, 2.45, 0))
		MeshKit.add(root, MeshKit.box(Vector3(0.5, 0.8, 0.05)), Mats.solid(Color("#8b5a3c")), hp + Vector3(0, 0.4, 1.01))
	# Cascade
	if seed_index % 4 == 1:
		var fall := MeshInstance3D.new()
		var q := QuadMesh.new()
		q.size = Vector2(size * 0.35, size * 1.8)
		fall.mesh = q
		var mat := ShaderMaterial.new()
		mat.shader = load("res://shaders/waterfall.gdshader")
		fall.material_override = mat
		fall.position = Vector3(0, -size * 0.85, size * 0.97)
		fall.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(fall)
	return root


func _build_clouds() -> void:
	var cloud_mat := Mats.solid(Color(1, 1, 1), 1.0)
	cloud_mat.rim_enabled = true
	cloud_mat.rim = 0.8
	cloud_mat.rim_tint = 0.2
	# Mer de nuages sous l'arène
	for i in 34:
		var cloud := Node3D.new()
		var angle := _rng.randf() * TAU
		var dist := _rng.randf_range(8.0, 130.0)
		cloud.position = Vector3(cos(angle) * dist, _rng.randf_range(-30.0, -20.0), sin(angle) * dist)
		_fill_cloud(cloud, cloud_mat, _rng.randf_range(5.0, 11.0), 0.45)
		cloud.set_meta("speed", _rng.randf_range(0.2, 0.6))
		add_child(cloud)
		_clouds.append(cloud)
	# Nuages lointains, à hauteur d'horizon
	for i in 16:
		var cloud := Node3D.new()
		var angle := -PI / 2.0 + _rng.randf_range(-1.9, 1.9)
		var dist := _rng.randf_range(70.0, 130.0)
		cloud.position = Vector3(cos(angle) * dist, _rng.randf_range(-16.0, 2.0), sin(angle) * dist)
		_fill_cloud(cloud, cloud_mat, _rng.randf_range(3.0, 7.0), 0.6)
		cloud.set_meta("speed", _rng.randf_range(0.4, 1.0))
		add_child(cloud)
		_clouds.append(cloud)


func _fill_cloud(cloud: Node3D, mat: StandardMaterial3D, size: float, flatten: float) -> void:
	var puffs := _rng.randi_range(4, 7)
	for k in puffs:
		var r := size * _rng.randf_range(0.45, 0.8)
		var puff := MeshKit.add(cloud, MeshKit.sphere(r, 16), mat, Vector3(_rng.randf_range(-1.0, 1.0) * size, _rng.randf_range(-0.2, 0.4) * size * flatten, _rng.randf_range(-0.6, 0.6) * size), false)
		puff.scale = Vector3(1.0, flatten + 0.25, 1.0)


func _build_balloons() -> void:
	var colors := [Palette.CORAL, Palette.PURPLE, Palette.YELLOW, Palette.BLUE]
	for i in 4:
		var balloon := Node3D.new()
		var angle := -PI / 2.0 + lerpf(-1.3, 1.3, float(i) / 3.0)
		balloon.position = Vector3(cos(angle) * 42.0, _rng.randf_range(-6.0, 3.0), sin(angle) * 42.0)
		var c: Color = colors[i]
		var envelope := MeshKit.add(balloon, MeshKit.sphere(2.4, 24), Mats.toy(c), Vector3.ZERO)
		envelope.scale = Vector3(1.0, 1.18, 1.0)
		var band := MeshKit.add(balloon, MeshKit.torus(2.25, 2.55, 40, 8), Mats.toy(Color.WHITE), Vector3(0, 0.4, 0))
		band.scale = Vector3(1.0, 0.6, 1.0)
		MeshKit.add(balloon, MeshKit.cylinder(0.9, 0.5, 0.8, 16), Mats.toy(c.darkened(0.2)), Vector3(0, -2.6, 0))
		MeshKit.add(balloon, MeshKit.box(Vector3(0.8, 0.6, 0.8)), Mats.solid(Color("#a8744a")), Vector3(0, -3.6, 0))
		add_child(balloon)
		_floaters.append({"node": balloon, "base": balloon.position, "speed": _rng.randf_range(0.3, 0.5), "phase": _rng.randf() * TAU, "amp": 1.2, "spin": 0.05})


func _build_confetti() -> void:
	var p := CPUParticles3D.new()
	p.amount = 70
	p.lifetime = 12.0
	p.preprocess = 12.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(22.0, 0.5, 22.0)
	p.position = Vector3(0, 14.0, 0)
	p.direction = Vector3(0, -1, 0)
	p.spread = 25.0
	p.gravity = Vector3(0.3, -0.8, 0.0)
	p.initial_velocity_min = 0.4
	p.initial_velocity_max = 1.0
	p.angular_velocity_min = -180.0
	p.angular_velocity_max = 180.0
	p.particle_flag_rotate_y = true
	p.scale_amount_min = 0.7
	p.scale_amount_max = 1.3
	var gradient := Gradient.new()
	gradient.set_color(0, Palette.CORAL)
	gradient.set_color(1, Palette.BLUE)
	gradient.add_point(0.25, Palette.YELLOW)
	gradient.add_point(0.5, Palette.GREEN)
	gradient.add_point(0.75, Palette.PURPLE)
	p.color_initial_ramp = gradient
	var mesh := MeshKit.quad(Vector2(0.16, 0.1))
	mesh.material = Mats.particle()
	p.mesh = mesh
	add_child(p)
