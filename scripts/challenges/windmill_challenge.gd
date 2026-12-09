class_name WindmillChallenge
extends Challenge
## SURVIS ! « LE MOULIN » — Des bras géants balaient l'arène de plus en plus vite.
## Saute par-dessus les bras bas… et reste au sol quand passe la barre haute !

const HUB_RADIUS := 1.2
const ARM_RADIUS := 0.32
const LOW_Y := 0.48
const HIGH_Y := 2.3

var _rotor: Node3D
var _arms: Array[Dictionary] = []  # {offset, high}
var _angle := 0.0
var _speed := 1.1
var _direction := 1.0
var _cooldown: Dictionary = {}
var _has_high := false


func setup() -> void:
	_direction = 1.0 if rng.randf() < 0.5 else -1.0
	_angle = rng.randf() * TAU
	var low_count := rng.randi_range(2, 3)
	_has_high = low_count == 2 and rng.randf() < 0.55
	for i in low_count:
		_arms.append({"offset": TAU * float(i) / float(low_count), "high": false})
	if _has_high:
		for i in low_count:
			_arms.append({"offset": TAU * (float(i) + 0.5) / float(low_count), "high": true})
	_build()


func get_instruction() -> String:
	if _has_high:
		return "Saute les bras bas… mais pas la barre haute !"
	return "Saute par-dessus les bras du moulin !"


func tick(delta: float) -> void:
	_speed = lerpf(1.15, 2.7, clampf(elapsed / ctx.play_time, 0.0, 1.0))
	_angle += _speed * _direction * delta
	_rotor.rotation.y = -_angle

	for p in participants():
		if p.is_ghost or float(_cooldown.get(p, -1.0)) > elapsed:
			continue
		var flat := Vector2(p.global_position.x, p.global_position.z)
		var r := flat.length()
		if r < HUB_RADIUS or r > Arena.RADIUS + 0.4:
			continue
		var theta := atan2(flat.y, flat.x)
		for arm in _arms:
			var diff := wrapf(theta - (_angle + float(arm["offset"])), -PI, PI)
			if absf(diff) * r > ARM_RADIUS + Player.RADIUS * 0.8:
				continue
			var high := bool(arm["high"])
			var feet := feet_height(p)
			var hit := feet > 0.35 if high else feet < LOW_Y + ARM_RADIUS - 0.08
			if hit:
				_hit(p, theta)
				break


func _hit(p: Player, theta: float) -> void:
	_cooldown[p] = elapsed + 0.8
	var tangent := Vector3(-sin(theta), 0.0, cos(theta)) * _direction
	var outward := Vector3(cos(theta), 0.0, sin(theta))
	p.knockback(tangent + outward * 0.4, 10.0, 5.0, 0.5)
	ctx.fx.burst(p.global_position + Vector3(0, 0.8, 0), Palette.CORAL, 12, 5.0)
	ctx.shake(0.2)
	Audio.play_varied("bump")
	if is_pending(p):
		fail(p, "BALAYÉ !")


func get_bot_goal(p: Player) -> BotGoal:
	var m := memory(p)
	if not m.has("spot") or float(m.get("spot_time", 0.0)) < elapsed:
		var a := rng.randf() * TAU
		var r := rng.randf_range(4.0, 9.0)
		m["spot"] = Vector3(cos(a) * r, 0.0, sin(a) * r)
		m["spot_time"] = elapsed + rng.randf_range(1.5, 3.0)
	var goal := BotGoal.at(m["spot"], 0.8, 0.6)
	var flat := Vector2(p.global_position.x, p.global_position.z)
	if flat.length() < HUB_RADIUS:
		return goal
	var theta := atan2(flat.y, flat.x)
	for arm in _arms:
		# Temps avant que le bras n'atteigne le bot (dans le sens de rotation)
		var gap := fposmod((theta - (_angle + float(arm["offset"]))) * _direction, TAU)
		var time_to_hit := gap / maxf(_speed, 0.01)
		if bool(arm["high"]):
			if time_to_hit < 0.75:
				goal.no_jump = true
		elif time_to_hit < 0.3:
			goal.jump = true
	return goal


func _build() -> void:
	# Moyeu central (bloque le passage, comme sur la maquette)
	var hub := StaticBody3D.new()
	hub.collision_layer = 1
	var shape := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = HUB_RADIUS
	cyl.height = 3.0
	shape.shape = cyl
	shape.position = Vector3(0, 1.5, 0)
	hub.add_child(shape)
	add_child(hub)
	MeshKit.add(hub, MeshKit.cylinder(HUB_RADIUS + 0.35, HUB_RADIUS + 0.5, 0.35, 48), Mats.toy(Palette.YELLOW), Vector3(0, 0.18, 0))
	MeshKit.add(hub, MeshKit.cylinder(HUB_RADIUS, HUB_RADIUS, 2.4, 48), Mats.toy(Palette.BLUE), Vector3(0, 1.4, 0))
	MeshKit.add(hub, MeshKit.torus(HUB_RADIUS - 0.05, HUB_RADIUS + 0.2, 48, 10), Mats.toy(Palette.CORAL), Vector3(0, 0.6, 0))
	MeshKit.add(hub, MeshKit.cylinder(HUB_RADIUS + 0.15, HUB_RADIUS + 0.15, 0.3, 48), Mats.toy(Palette.YELLOW), Vector3(0, 2.75, 0))

	_rotor = Node3D.new()
	add_child(_rotor)
	var length := Arena.RADIUS - HUB_RADIUS + 0.4
	for arm in _arms:
		var pivot := Node3D.new()
		pivot.rotation.y = -float(arm["offset"])
		_rotor.add_child(pivot)
		var high := bool(arm["high"])
		var y := HIGH_Y if high else LOW_Y
		var color := Palette.PURPLE if high else Palette.CORAL
		var bar := MeshKit.add(pivot, MeshKit.capsule(ARM_RADIUS, length), Mats.toy(color), Vector3(HUB_RADIUS + length * 0.5, y, 0))
		bar.rotation.z = PI / 2.0
		var stripes := int(length / 1.6)
		for k in stripes:
			var band := MeshKit.add(pivot, MeshKit.torus(ARM_RADIUS - 0.02, ARM_RADIUS + 0.05, 24, 6), Mats.toy(Color.WHITE), Vector3(HUB_RADIUS + 1.0 + k * 1.6, y, 0))
			band.rotation.z = PI / 2.0
		MeshKit.add(pivot, MeshKit.sphere(ARM_RADIUS + 0.12, 20), Mats.toy(Palette.YELLOW), Vector3(HUB_RADIUS + length, y, 0))
