extends RefCounted

class FakeController extends PlayerController:
	func power_requested(_combo: String) -> bool:
		return true


func _make(power_id: String, pos: Vector3 = Vector3.ZERO) -> Player:
	var player := Player.new()
	player.setup(0, "T", Palette.BLUE, FakeController.new())
	player.super_power = PowerCatalog.find(power_id)
	(Engine.get_main_loop() as SceneTree).current_scene.add_child(player)
	player.global_position = pos
	return player


func _drop(players: Array) -> void:
	for p in players:
		p.free()


func test_power_activates_once() -> bool:
	var p := _make("super_bond")
	var count := [0]
	p.power_used.connect(func(_p, _pw): count[0] += 1)
	p._physics_process(0.016)
	var jumped := p.velocity.y > Player.JUMP_VELOCITY
	p.velocity.y = 0.0
	p._physics_process(0.016)
	var ok: bool = jumped and count[0] == 1 and p.velocity.y <= Player.JUMP_VELOCITY
	_drop([p])
	return ok


func test_power_blocked_when_frozen_or_ghost() -> bool:
	var p := _make("super_bond")
	p.frozen = true
	p._physics_process(0.016)
	var a := p.velocity.y <= 0.0
	p.frozen = false
	p.is_ghost = true
	p._physics_process(0.016)
	var b := p.velocity.y <= 0.0
	_drop([p])
	return a and b


func test_freeze_affects_near_only() -> bool:
	var p := _make("gel")
	var near := _make("")
	var far := _make("")
	near.global_position = Vector3(3, 0, 0)
	far.global_position = Vector3(8, 0, 0)
	p._physics_process(0.016)
	var ok := not near.can_control() and far.can_control()
	_drop([p, near, far])
	return ok


func test_quake_pushes_near_not_ghost() -> bool:
	var p := _make("seisme")
	var near := _make("")
	var ghost := _make("")
	near.global_position = Vector3(3, 0, 0)
	ghost.global_position = Vector3(0, 0, 3)
	ghost.is_ghost = true
	p._physics_process(0.016)
	var ok := near.velocity.x > 0.0 and ghost.velocity.is_zero_approx()
	_drop([p, near, ghost])
	return ok


func test_power_blocked_when_stunned() -> bool:
	var p := _make("super_bond")
	p.knockback(Vector3.RIGHT, 0.0, 0.0, 0.5)
	p.velocity = Vector3.ZERO
	p._physics_process(0.016)
	var ok := p.velocity.y <= 0.0
	_drop([p])
	return ok


func test_caster_not_affected_by_own_zone_powers() -> bool:
	var g := _make("gel")
	g._physics_process(0.016)
	var a := g.can_control()
	var q := _make("seisme")
	q._physics_process(0.016)
	var b := q.velocity.is_zero_approx()
	_drop([g, q])
	return a and b


func test_rocket_dashes_forward() -> bool:
	var p := _make("fusee")
	p.facing_yaw = 0.0
	p._physics_process(0.016)
	var ok := p.velocity.z > 10.0
	_drop([p])
	return ok


func test_no_power_for_default_controller() -> bool:
	var p := Player.new()
	p.setup(0, "T", Palette.BLUE, PlayerController.new())
	(Engine.get_main_loop() as SceneTree).current_scene.add_child(p)
	p.super_power = PowerCatalog.find("super_bond")
	p._physics_process(0.016)
	var ok := p.velocity.y <= 0.0
	_drop([p])
	return ok
