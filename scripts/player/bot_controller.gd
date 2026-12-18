class_name BotController
extends PlayerController
## Contrôleur IA. Il demande à l'épreuve en cours un objectif (BotGoal),
## puis le transforme en commandes comme le ferait un humain :
## temps de réaction, petites imprécisions et erreurs selon son niveau.

## Niveau du bot entre 0 (maladroit) et 1 (redoutable).
var skill := 0.6
## Fonction fournie par le MatchDirector : func(player: Player) -> BotGoal
var goal_provider: Callable

var _goal := BotGoal.new()
var _target := Vector3.ZERO
var _has_target := false
var _stop_radius := 0.5
var _speed := 1.0
var _think_in := 0.0
var _jitter := Vector3.ZERO
var _clock := 0.0
var _move := Vector2.ZERO

var _jump_at := -1.0
var _jump_hold_until := -1.0
var _jump_fired := false
var _jump_cooldown := 0.0
var _action_at := -1.0
var _action_fired := false
var _action_cooldown := 0.0


func _init(p_skill: float = 0.6) -> void:
	skill = clampf(p_skill, 0.05, 1.0)


func poll(delta: float, player: Node3D) -> void:
	_clock += delta
	_jump_fired = false
	_action_fired = false
	_jump_cooldown -= delta
	_action_cooldown -= delta
	var p := player as Player
	if p == null:
		return

	# 1. Objectif courant (relu à chaque frame pour les dangers imminents)
	if goal_provider.is_valid():
		var g = goal_provider.call(p)
		if g is BotGoal:
			_goal = g

	# 2. Cible de déplacement : mise à jour à intervalle « humain »
	_think_in -= delta
	if _think_in <= 0.0:
		_think_in = lerpf(0.42, 0.14, skill) + randf() * 0.12
		_has_target = _goal.has_target
		_target = _goal.target
		_stop_radius = _goal.stop_radius
		_speed = _goal.speed
		var wobble := (1.0 - skill) * 0.8
		_jitter = Vector3(randf_range(-wobble, wobble), 0.0, randf_range(-wobble, wobble))

	var to := Vector3.ZERO
	if _has_target:
		to = (_target + _jitter) - p.global_position
		to.y = 0.0
		var dist := to.length()
		if dist < _stop_radius:
			to = Vector3.ZERO
		else:
			to = to / dist * clampf(_speed, 0.0, 1.0) * clampf(dist / 1.2, 0.35, 1.0)
	_move = p.world_to_input(to)

	# 3. Saut, avec délai de réaction et parfois un raté
	if _goal.jump and not _goal.no_jump and _jump_at < 0.0 and _jump_cooldown <= 0.0:
		if randf() < (1.0 - skill) * 0.22:
			_jump_cooldown = 0.45
		else:
			_jump_at = _clock + reaction_time() * 0.45
	if _jump_at >= 0.0 and _clock >= _jump_at:
		_jump_at = -1.0
		_jump_fired = true
		_jump_hold_until = _clock + 0.3
		_jump_cooldown = 0.35

	# 4. Action (dash, appui…)
	if _goal.action and _action_at < 0.0 and _action_cooldown <= 0.0:
		_action_at = _clock + reaction_time() * 0.35
	if _action_at >= 0.0 and _clock >= _action_at:
		_action_at = -1.0
		_action_fired = true
		_action_cooldown = 0.5


func reaction_time() -> float:
	return lerpf(0.45, 0.13, skill)


func get_move() -> Vector2:
	return _move


func jump_just_pressed() -> bool:
	return _jump_fired


func jump_held() -> bool:
	return _clock < _jump_hold_until


func action_just_pressed() -> bool:
	return _action_fired


func device_id() -> String:
	return "bot"


func device_label() -> String:
	if skill < 0.45:
		return "BOT · FACILE"
	if skill < 0.78:
		return "BOT · NORMAL"
	return "BOT · DIFFICILE"


func is_bot() -> bool:
	return true
