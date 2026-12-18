class_name Player
extends CharacterBody3D
## Un participant (humain ou bot) : déplacements, saut, dash, état dans la partie.
## Les commandes viennent d'un PlayerController (clavier, manette ou IA).

signal fell(player: Player)
signal bumped(attacker: Player, victim: Player)
signal ghost_pulsed(player: Player)
signal power_used(player: Player, power: SuperPower)

enum Status { NONE, PENDING, SUCCESS, FAIL }

const SPEED := 7.2
const GROUND_ACCEL := 48.0
const AIR_ACCEL := 22.0
const GRAVITY := 26.0
const JUMP_VELOCITY := 8.8
const DASH_SPEED := 15.0
const DASH_TIME := 0.17
const DASH_COOLDOWN := 0.85
const GHOST_PULSE_COOLDOWN := 2.5
const COYOTE_TIME := 0.12
const JUMP_BUFFER := 0.12
const FALL_LIMIT := -9.0
const HEIGHT := 1.75
const RADIUS := 0.4
const HEAD_Y := 2.25

# Identité
var index := 0
var display_name := "NOVA"
var color := Palette.BLUE
var team := -1
var join_number := 0  # J1, J2… pour les humains (0 = bot)
var bot_skill := 0.0

# Composants
var controller: PlayerController
var super_power: SuperPower
var tuning := PlayerTuning.new()
var visual: PlayerVisual
var name_tag: Label3D
var carry_point: Node3D
var action_router: Callable  # func(player) -> bool : true si l'épreuve « consomme » l'action
var input_yaw := 0.0

# État de partie
var is_ghost := false
var lives := 3
var score := 0
var status: int = Status.NONE
var bonus_multiplier := 1
var challenge_bonus := 0
var round_points := 0
var eliminated_round := -1
var frozen := false
var carry_speed_mult := 1.0
var facing_yaw := 0.0

var _stun := 0.0
var _dash_time := 0.0
var _dash_cd := 0.0
var _power_cd := 0.0
var _coyote := 0.0
var _jump_buffer := 0.0
var _was_on_floor := true
var _fall_speed := 0.0
var _dash_dir := Vector3.FORWARD
var _dash_hits: Array[Player] = []
var _fall_reported := false


func setup(p_index: int, p_name: String, p_color: Color, p_controller: PlayerController) -> void:
	index = p_index
	display_name = p_name
	color = p_color
	controller = p_controller
	if controller is BotController:
		bot_skill = (controller as BotController).skill
	name = "Player_%d" % index

	collision_layer = 2
	collision_mask = 1 | 2
	floor_snap_length = 0.3
	floor_max_angle = deg_to_rad(50.0)

	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = RADIUS
	capsule.height = HEIGHT
	shape.shape = capsule
	shape.position = Vector3(0, HEIGHT * 0.5, 0)
	add_child(shape)

	visual = PlayerVisual.new()
	add_child(visual)
	visual.build(color)

	carry_point = Node3D.new()
	carry_point.position = Vector3(0, 2.4, 0)
	add_child(carry_point)

	name_tag = Label3D.new()
	name_tag.font = UiTheme.font("title")
	name_tag.font_size = 54
	name_tag.pixel_size = 0.0045
	name_tag.outline_size = 14
	name_tag.outline_modulate = Palette.NAVY
	name_tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	name_tag.no_depth_test = true
	name_tag.render_priority = 2
	name_tag.outline_render_priority = 1
	name_tag.position = Vector3(0, HEAD_Y, 0)
	add_child(name_tag)
	_refresh_name_tag()
	add_to_group("players")


func is_human() -> bool:
	return controller != null and not controller.is_bot()


func tag_text() -> String:
	if join_number > 0:
		return "J%d · %s" % [join_number, display_name]
	return display_name


func set_join_number(number: int) -> void:
	join_number = number
	_refresh_name_tag()


func apply_color(p_color: Color) -> void:
	color = p_color
	visual.recolor(p_color)
	_refresh_name_tag()


func _refresh_name_tag() -> void:
	name_tag.text = tag_text()
	var c := color.lightened(0.35)
	name_tag.modulate = Color(c.r, c.g, c.b, 0.45 if is_ghost else 1.0)


func head_position() -> Vector3:
	return global_position + Vector3(0, HEAD_Y + 0.2, 0)


func can_control() -> bool:
	return not frozen and _stun <= 0.0


func _physics_process(delta: float) -> void:
	if controller:
		controller.poll(delta, self)
	_dash_cd = maxf(_dash_cd - delta, 0.0)
	_power_cd = maxf(_power_cd - delta, 0.0)
	_stun = maxf(_stun - delta, 0.0)

	var input := Vector2.ZERO
	if controller and can_control():
		input = controller.get_move()
	if tuning.invert:
		input = -input
	var dir := Vector3(input.x, 0.0, input.y).rotated(Vector3.UP, input_yaw)
	if dir.length_squared() > 1.0:
		dir = dir.normalized()

	var on_floor := is_on_floor()
	if not on_floor:
		velocity.y -= GRAVITY * tuning.gravity_mult * delta
		_fall_speed = maxf(_fall_speed, -velocity.y)

	# Déplacement horizontal (accélération progressive = sensation de contrôle)
	var hv := Vector3(velocity.x, 0.0, velocity.z)
	if _dash_time > 0.0:
		_dash_time -= delta
		_check_dash_hits()
	else:
		var max_speed := SPEED * tuning.speed_mult * carry_speed_mult
		var accel := (GROUND_ACCEL if on_floor else AIR_ACCEL) * tuning.accel_mult
		if _stun > 0.0:
			accel *= 0.12
		hv = hv.move_toward(dir * max_speed, accel * delta)
	hv += tuning.wind * delta
	velocity.x = hv.x
	velocity.z = hv.z

	# Saut (avec « coyote time » et mémoire d'appui pour plus de tolérance)
	_coyote = COYOTE_TIME if on_floor else _coyote - delta
	if controller and can_control() and controller.jump_just_pressed():
		_jump_buffer = JUMP_BUFFER
	else:
		_jump_buffer -= delta
	if _jump_buffer > 0.0 and _coyote > 0.0:
		velocity.y = JUMP_VELOCITY * tuning.jump_mult
		_jump_buffer = 0.0
		_coyote = 0.0
		visual.on_jump()
		Audio.play_varied("jump")
	elif velocity.y > 0.0 and controller and not controller.jump_held() and not on_floor:
		velocity.y -= GRAVITY * 0.9 * tuning.gravity_mult * delta  # saut plus court si on relâche

	if controller and can_control() and controller.action_just_pressed():
		_on_action(dir)

	_try_power()

	move_and_slide()
	_handle_collisions(delta)

	var now_on_floor := is_on_floor()
	if now_on_floor and not _was_on_floor:
		visual.on_land()
		if _fall_speed > 7.0:
			Audio.play_varied("land")
		_fall_speed = 0.0
	_was_on_floor = now_on_floor

	if hv.length() > 0.6 and _stun <= 0.0:
		facing_yaw = lerp_angle(facing_yaw, atan2(hv.x, hv.z), clampf(delta * 14.0, 0.0, 1.0))
	visual.rotation.y = facing_yaw
	visual.animate(delta, hv.length() / SPEED, now_on_floor, velocity.y, _stun > 0.0, _dash_time > 0.0)

	if global_position.y < FALL_LIMIT and not _fall_reported:
		_fall_reported = true
		fell.emit(self)


## Convertit une direction du monde en commande « manette » (utilisé par l'IA).
func world_to_input(world_dir: Vector3) -> Vector2:
	var v := world_dir.rotated(Vector3.UP, -input_yaw)
	var out := Vector2(v.x, v.z)
	if tuning.invert:
		out = -out
	return out


func _try_power() -> void:
	if super_power == null or controller == null or _power_cd > 0.0 or is_ghost or not can_control():
		return
	if not controller.power_requested(super_power.get_combo()):
		return
	_power_cd = super_power.get_cooldown()
	super_power.activate(self)
	Audio.play_varied("dash")
	power_used.emit(self, super_power)


func forward() -> Vector3:
	return Vector3(sin(facing_yaw), 0.0, cos(facing_yaw))


func _on_action(dir: Vector3) -> void:
	if action_router.is_valid() and bool(action_router.call(self)):
		return
	if is_ghost:
		_ghost_pulse()
	else:
		_start_dash(dir)


func _start_dash(dir: Vector3) -> void:
	if _dash_cd > 0.0:
		return
	_dash_dir = dir.normalized() if dir.length() > 0.2 else forward()
	facing_yaw = atan2(_dash_dir.x, _dash_dir.z)
	_dash_time = DASH_TIME
	_dash_cd = DASH_COOLDOWN
	_dash_hits.clear()
	var dash_v := _dash_dir * DASH_SPEED * tuning.dash_mult
	velocity.x = dash_v.x
	velocity.z = dash_v.z
	velocity.y = maxf(velocity.y, 1.6)
	visual.on_dash()
	Audio.play_varied("dash")


func _check_dash_hits() -> void:
	for node in get_tree().get_nodes_in_group("players"):
		var other := node as Player
		if other == null or other == self or other.is_ghost or _dash_hits.has(other):
			continue
		var to := other.global_position - global_position
		if absf(to.y) < 1.4 and Vector2(to.x, to.z).length() < 1.05:
			_hit_with_dash(other)


func _hit_with_dash(other: Player) -> void:
	if _dash_hits.has(other) or other.is_ghost:
		return
	_dash_hits.append(other)
	var push := other.global_position - global_position
	push.y = 0.0
	push = push.normalized() if push.length() > 0.05 else _dash_dir
	other.knockback(push, 9.5 * tuning.dash_mult, 4.0, 0.45)
	velocity.x *= 0.25
	velocity.z *= 0.25
	_dash_time = 0.0
	Audio.play_varied("bump")
	bumped.emit(self, other)


func _handle_collisions(delta: float) -> void:
	if is_ghost:
		return
	for i in get_slide_collision_count():
		var collision := get_slide_collision(i)
		var other := collision.get_collider() as Player
		if other == null or other.is_ghost:
			continue
		if _dash_time > 0.0:
			_hit_with_dash(other)
		else:
			var push := other.global_position - global_position
			push.y = 0.0
			if push.length() > 0.05:
				other.nudge(push.normalized() * 28.0 * delta)


func knockback(direction: Vector3, force: float, up: float = 3.0, stun_time: float = 0.45) -> void:
	var d := direction
	d.y = 0.0
	d = d.normalized() if d.length() > 0.01 else Vector3.BACK
	velocity = d * force + Vector3.UP * up
	_stun = maxf(_stun, stun_time)
	_dash_time = 0.0
	visual.on_hit()


func nudge(v: Vector3) -> void:
	velocity += v


func respawn(pos: Vector3) -> void:
	global_position = pos
	velocity = Vector3.ZERO
	_stun = 0.25
	_fall_reported = false
	_fall_speed = 0.0
	visual.pop_in()


func _ghost_pulse() -> void:
	if _dash_cd > 0.0:
		return
	_dash_cd = GHOST_PULSE_COOLDOWN
	for node in get_tree().get_nodes_in_group("players"):
		var other := node as Player
		if other == null or other == self or other.is_ghost:
			continue
		var to := other.global_position - global_position
		to.y = 0.0
		if to.length() < 3.2:
			other.knockback(to, 6.5, 3.0, 0.3)
	ghost_pulsed.emit(self)


func set_ghost(on: bool) -> void:
	is_ghost = on
	collision_layer = 0 if on else 2
	collision_mask = 1 if on else (1 | 2)
	visual.set_ghost(on)
	clear_carry()
	_refresh_name_tag()


## Prépare le joueur pour un nouveau défi.
func reset_for_challenge(participating: bool) -> void:
	status = Status.PENDING if participating else Status.NONE
	bonus_multiplier = 1
	challenge_bonus = 0
	round_points = 0
	carry_speed_mult = 1.0
	tuning.reset()
	clear_carry()


func attach_carry(item: Node3D) -> void:
	clear_carry()
	if item.get_parent():
		item.reparent(carry_point, false)
	else:
		carry_point.add_child(item)
	item.position = Vector3.ZERO
	visual.set_carrying(true)


## Retire l'objet porté sans le détruire (pour le donner à quelqu'un d'autre).
func take_carry() -> Node3D:
	visual.set_carrying(false)
	carry_speed_mult = 1.0
	for child in carry_point.get_children():
		if child is Node3D and not child.is_queued_for_deletion():
			return child as Node3D
	return null


func is_carrying() -> bool:
	for child in carry_point.get_children():
		if not child.is_queued_for_deletion():
			return true
	return false


func clear_carry() -> void:
	for child in carry_point.get_children():
		child.queue_free()
	visual.set_carrying(false)


func celebrate() -> void:
	visual.celebrate()


func sad() -> void:
	visual.sad()
