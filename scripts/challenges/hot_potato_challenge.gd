class_name HotPotatoChallenge
extends Challenge
## VOLE ! « PATATE CHAUDE » — Une bombe passe de main en main au moindre contact.
## Débarrasse-t'en avant qu'elle n'explose au gong !

const PASS_RADIUS := 1.1
const PASS_LOCK := 0.6

var _holders: Dictionary = {}  # Player -> bombe
var _lock: Dictionary = {}     # Player -> temps de fin du verrou
var _next_fuse := 0.0


func setup() -> void:
	var list := shuffled(participants())
	var count := maxi(1, list.size() / 4)
	for i in count:
		var p: Player = list[i]
		var bomb := _make_bomb()
		add_child(bomb)
		_holders[p] = bomb
		p.attach_carry(bomb)
		p.carry_speed_mult = 1.08


func get_instruction() -> String:
	return "Refile la bombe à quelqu'un avant qu'elle n'explose !"


func uses_bonus_star() -> bool:
	return false


func tick(_delta: float) -> void:
	var t := clampf(elapsed / ctx.play_time, 0.0, 1.0)
	if elapsed >= _next_fuse:
		_next_fuse = elapsed + lerpf(0.55, 0.12, t)
		Audio.play("fuse")
	for holder in _holders:
		var bomb: Node3D = _holders[holder]
		if is_instance_valid(bomb):
			bomb.scale = Vector3.ONE * (1.0 + 0.14 * sin(elapsed * lerpf(6.0, 32.0, t)))
	# Transmission par simple contact
	for holder in _holders.keys():
		var h: Player = holder
		if float(_lock.get(h, -1.0)) > elapsed:
			continue
		for other in participants():
			if other == h or other.is_ghost or _holders.has(other) or float(_lock.get(other, -1.0)) > elapsed:
				continue
			var to := other.global_position - h.global_position
			if Vector2(to.x, to.z).length() < PASS_RADIUS and absf(to.y) < 1.5:
				_transfer(h, other)
				break


func on_player_bumped(attacker: Player, victim: Player) -> void:
	if _holders.has(attacker) and not _holders.has(victim) and participants().has(victim):
		if float(_lock.get(attacker, -1.0)) <= elapsed:
			_transfer(attacker, victim)


func _transfer(from: Player, to: Player) -> void:
	var bomb := from.take_carry()
	_holders.erase(from)
	if bomb == null:
		return
	to.attach_carry(bomb)
	to.carry_speed_mult = 1.08
	_holders[to] = bomb
	_lock[to] = elapsed + PASS_LOCK
	_lock[from] = elapsed + PASS_LOCK
	ctx.fx.popup(to.head_position(), "À TOI !", Palette.ORANGE, 0.8)
	Audio.play("steal")


func finish() -> void:
	super()
	for holder in _holders.keys():
		var p: Player = holder
		ctx.fx.explosion(p.global_position + Vector3(0, 1.6, 0))
		p.knockback(Vector3(rng.randf_range(-1, 1), 0, rng.randf_range(-1, 1)), 6.0, 9.0, 0.8)
		p.clear_carry()
		fail(p, "BOUM !")
	if not _holders.is_empty():
		Audio.play("explosion")
		ctx.shake(0.6)
	_holders.clear()


func get_bot_goal(p: Player) -> BotGoal:
	if _holders.has(p):
		var victims: Array[Player] = []
		for other in participants():
			if other != p and not _holders.has(other) and float(_lock.get(other, -1.0)) <= elapsed:
				victims.append(other)
		var target := nearest_player(p.global_position, victims)
		if target == null:
			return wander_goal(p)
		var aim := target.global_position + Vector3(target.velocity.x, 0, target.velocity.z) * 0.3
		var goal := BotGoal.at(aim, 0.1, 1.0)
		goal.action = Challenge.flat_distance(target.global_position, p.global_position) < 2.0
		return goal
	var holders: Array[Player] = []
	for h in _holders:
		holders.append(h)
	var danger := nearest_player(p.global_position, holders)
	if danger and Challenge.flat_distance(danger.global_position, p.global_position) < 6.0:
		var away := Challenge.flat_direction(danger.global_position, p.global_position)
		var flee := (p.global_position + away * 4.0).lerp(Vector3.ZERO, 0.25)
		return BotGoal.at(ctx.arena.clamp_inside(flee, 2.5), 0.3, 1.0)
	return wander_goal(p, 8.0)


func _make_bomb() -> Node3D:
	var root := Node3D.new()
	var body := Mats.toy(Color("#20253a"), 0.25)
	MeshKit.add(root, MeshKit.sphere(0.38, 24), body, Vector3.ZERO, false)
	MeshKit.add(root, MeshKit.cylinder(0.12, 0.14, 0.16, 12), Mats.toy(Color("#5b6385")), Vector3(0, 0.42, 0), false)
	MeshKit.add(root, MeshKit.cylinder(0.03, 0.03, 0.22, 8), Mats.solid(Color("#c9a36b")), Vector3(0.04, 0.58, 0), false)
	MeshKit.add(root, MeshKit.sphere(0.08, 10), Mats.glow(Palette.ORANGE, 4.0), Vector3(0.06, 0.72, 0), false)
	var light := OmniLight3D.new()
	light.light_color = Palette.ORANGE
	light.light_energy = 1.5
	light.omni_range = 2.0
	light.position = Vector3(0, 0.7, 0)
	root.add_child(light)
	return root
