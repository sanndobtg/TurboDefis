class_name CoreStealChallenge
extends Challenge
## VOLE ! « PRISE HOSTILE » — Il y a moins de noyaux que de joueurs.
## Attrape-en un et garde-le jusqu'au gong. Fonce (ACTION) sur un porteur pour le lui voler !

const PICK_RADIUS := 1.15
const IMMUNITY := 1.0

var _free: Array[Node3D] = []
var _holders: Dictionary = {}  # Player -> noyau
var _immune: Dictionary = {}   # Player -> temps de fin d'immunité


func setup() -> void:
	var n := participants().size()
	var count := maxi(1, n - maxi(1, n / 3))
	var points := circle_points(count, 1.8 if count > 1 else 0.0, rng.randf() * TAU)
	for pos in points:
		var core := _make_core()
		add_child(core)
		core.global_position = pos + Vector3(0, 1.0, 0)
		_free.append(core)


func get_instruction() -> String:
	var n := participants().size()
	var count := maxi(1, n - maxi(1, n / 3))
	return "%d noyaux pour %d joueurs : garde le tien jusqu'au bout !" % [count, n]


func tick(_delta: float) -> void:
	for core in _free:
		core.position.y = 1.0 + sin(elapsed * 4.0 + core.position.x) * 0.15
		core.rotation.y += 0.05
	for p in participants():
		if p.is_ghost or _holders.has(p) or _free.is_empty():
			continue
		for core in _free:
			if Challenge.flat_distance(p.global_position, core.global_position) < PICK_RADIUS and feet_height(p) < 2.0:
				_free.erase(core)
				_give(p, core, "NOYAU !")
				break


func _give(p: Player, core: Node3D, text: String) -> void:
	_holders[p] = core
	p.attach_carry(core)
	p.carry_speed_mult = 0.9
	_immune[p] = elapsed + IMMUNITY
	ctx.fx.sparkle(p.head_position(), Palette.PURPLE)
	ctx.fx.popup(p.head_position(), text, Palette.PURPLE, 0.8)
	Audio.play("steal")


func on_player_bumped(attacker: Player, victim: Player) -> void:
	if not _holders.has(victim) or _holders.has(attacker) or not participants().has(attacker):
		return
	if float(_immune.get(victim, -1.0)) > elapsed:
		return
	var core := victim.take_carry()
	_holders.erase(victim)
	if core:
		_give(attacker, core, "VOLÉ !")


func on_player_fell(p: Player) -> void:
	if not _holders.has(p):
		return
	var core := p.take_carry()
	_holders.erase(p)
	if core:
		core.reparent(self, false)
		core.position = Vector3(0, 1.0, 0)
		_free.append(core)


func evaluate(p: Player) -> bool:
	return _holders.has(p)


func fail_reason(_p: Player) -> String:
	return "SANS NOYAU"


func get_bot_goal(p: Player) -> BotGoal:
	if _holders.has(p):
		# Je porte un noyau : je fuis le poursuivant le plus proche
		var threat: Player = null
		var threat_d := INF
		for other in participants():
			if other == p or other.is_ghost or _holders.has(other):
				continue
			var d := Challenge.flat_distance(other.global_position, p.global_position)
			if d < threat_d:
				threat_d = d
				threat = other
		if threat == null or threat_d > 7.0:
			return wander_goal(p, 7.0)
		var away := Challenge.flat_direction(threat.global_position, p.global_position)
		var flee := p.global_position + away * 4.0
		flee = flee.lerp(Vector3.ZERO, 0.3)  # on évite de longer le bord
		return BotGoal.at(ctx.arena.clamp_inside(flee, 2.5), 0.3, 1.0)
	# Pas de noyau : on en ramasse un ou on vole un porteur
	if not _free.is_empty():
		var nearest: Node3D = _free[0]
		for core in _free:
			if Challenge.flat_distance(core.global_position, p.global_position) < Challenge.flat_distance(nearest.global_position, p.global_position):
				nearest = core
		return BotGoal.at(nearest.global_position, 0.2, 1.0)
	var holders: Array[Player] = []
	for h in _holders:
		holders.append(h)
	var target := nearest_player(p.global_position, holders)
	if target == null:
		return wander_goal(p)
	var aim := target.global_position + Vector3(target.velocity.x, 0, target.velocity.z) * 0.25
	var goal := BotGoal.at(aim, 0.1, 1.0)
	goal.action = Challenge.flat_distance(target.global_position, p.global_position) < 1.8
	return goal


func _make_core() -> Node3D:
	var root := Node3D.new()
	var mat := Mats.glow(Palette.PURPLE, 2.0)
	MeshKit.add(root, MeshKit.sphere(0.34, 24), mat, Vector3.ZERO, false)
	var ring := MeshKit.add(root, MeshKit.torus(0.42, 0.5, 32, 6), Mats.toy(Palette.YELLOW), Vector3.ZERO, false)
	ring.rotation.x = 0.6
	var light := OmniLight3D.new()
	light.light_color = Palette.PURPLE
	light.light_energy = 1.2
	light.omni_range = 2.5
	root.add_child(light)
	return root
