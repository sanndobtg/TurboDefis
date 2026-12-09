class_name MatchDirector
extends Node
## Chef d'orchestre d'une partie : enchaîne les défis toutes les 10 secondes.
##
##   COMPTE À REBOURS → [ ANNONCE 1,5 s → JEU 7 s → RÉSULTAT 1,5 s ] → … → FIN
##
## Il ne connaît ni l'interface ni les règles précises : il émet des signaux
## (écoutés par le HUD) et délègue les règles au GameMode et aux épreuves.

signal challenge_announced(entry: Dictionary, instruction: String, round_label: String, upcoming: Array)
signal play_started
signal timer_updated(remaining: float, total: float)
signal prompt_changed(spec: Dictionary)
signal results_ready(summary: Dictionary)
signal announcement(text: String, color: Color)
signal modifiers_changed(modifiers: Array)
signal players_changed
signal match_finished(ranking: Array, title: String)

enum Phase { IDLE, COUNTDOWN, INTRO, PLAY, RESULT, OVER }

const COUNTDOWN_TIME := 3.6
const INTRO_TIME := 1.5
const PLAY_TIME := 7.0
const RESULT_TIME := 1.5
const STAR_CHANCE := 0.35

var arena: Arena
var fx: Fx
var camera: CameraRig
var mode: GameMode
var players: Array[Player] = []
var challenge_root: Node3D

var phase: int = Phase.IDLE
var current: Challenge
var ctx: ChallengeContext
var deck: ChallengeDeck
var rng := RandomNumberGenerator.new()
var active_modifiers: Array[Modifier] = []

var _phase_time := 0.0
var _last_count := -1
var _last_tick := -1
var _star: BonusStar
var _star_spawn_at := -1.0
var _greedy: Dictionary = {}  # bots qui visent l'étoile bonus
var _finale_announced := false


func configure(p_arena: Arena, p_fx: Fx, p_camera: CameraRig, p_players: Array[Player], p_mode: GameMode, p_root: Node3D) -> void:
	arena = p_arena
	fx = p_fx
	camera = p_camera
	players = p_players
	mode = p_mode
	challenge_root = p_root
	rng.randomize()
	deck = ChallengeDeck.new(rng, Session.forced_challenges)
	mode.setup(players)
	for p in players:
		p.fell.connect(_on_player_fell)
		p.bumped.connect(_on_player_bumped)
		p.ghost_pulsed.connect(_on_ghost_pulsed)
		p.action_router = _route_action
		p.input_yaw = camera.get_yaw()
		if p.controller is BotController:
			(p.controller as BotController).goal_provider = _bot_goal


func begin() -> void:
	phase = Phase.COUNTDOWN
	_phase_time = COUNTDOWN_TIME
	_last_count = -1
	for p in players:
		p.frozen = true
	players_changed.emit()


func _physics_process(delta: float) -> void:
	match phase:
		Phase.COUNTDOWN:
			_update_countdown(delta)
		Phase.INTRO:
			_phase_time -= delta
			timer_updated.emit(PLAY_TIME, PLAY_TIME)
			if _phase_time <= 0.0:
				_start_play()
		Phase.PLAY:
			_phase_time -= delta
			current.elapsed = PLAY_TIME - _phase_time
			current.tick(delta)
			_update_star()
			timer_updated.emit(maxf(_phase_time, 0.0), PLAY_TIME)
			var second := ceili(_phase_time)
			if second != _last_tick and second <= 3 and second > 0:
				Audio.play("tick")
			_last_tick = second
			if _phase_time <= 0.0:
				_end_play()
		Phase.RESULT:
			_phase_time -= delta
			if _phase_time <= 0.0:
				_after_result()


# ---------------------------------------------------------------------------
# Déroulement
# ---------------------------------------------------------------------------

func _update_countdown(delta: float) -> void:
	_phase_time -= delta
	var step := ceili(_phase_time)
	if step != _last_count:
		_last_count = step
		if step >= 4:
			announcement.emit("PRÊTS ?", Palette.YELLOW)
		elif step >= 1:
			announcement.emit(str(step), Color.WHITE)
			Audio.play("countdown")
	if _phase_time <= 0.0:
		announcement.emit("GO !", Palette.YELLOW)
		Audio.play("go")
		for p in players:
			p.frozen = false
		_next_challenge()


func _next_challenge() -> void:
	mode.on_round_start()
	var alive := mode.alive_players()
	var entry := deck.draw(alive.size())
	var script: GDScript = entry["script"]
	current = script.new() as Challenge
	current.info = entry
	current.name = "Challenge_%s" % str(entry["id"])
	current.rng.seed = rng.randi()

	ctx = ChallengeContext.new()
	ctx.arena = arena
	ctx.fx = fx
	ctx.camera = camera
	ctx.participants = alive
	ctx.all_players = players
	ctx.round_index = mode.round_index
	ctx.play_time = PLAY_TIME
	ctx.fail_handler = _on_fail
	ctx.succeed_handler = _on_succeed
	ctx.prompt_handler = _on_prompt
	current.ctx = ctx

	for p in players:
		p.reset_for_challenge(alive.has(p))
	_greedy.clear()
	prompt_changed.emit({})
	challenge_root.add_child(current)
	_apply_modifiers()
	current.setup()

	if mode.is_finale() and not _finale_announced:
		_finale_announced = true
		announcement.emit("FINALE !", Palette.CORAL)
		Audio.play("victory", -6.0)

	challenge_announced.emit(entry, current.get_instruction(), mode.round_label(), deck.peek(3))
	Audio.play("challenge_intro")
	phase = Phase.INTRO
	_phase_time = INTRO_TIME
	players_changed.emit()


func _start_play() -> void:
	phase = Phase.PLAY
	_phase_time = PLAY_TIME
	_last_tick = -1
	current.start()
	Audio.play("whistle")
	play_started.emit()
	_star_spawn_at = rng.randf_range(0.8, 2.0) if current.uses_bonus_star() and rng.randf() < STAR_CHANCE else -1.0


func _end_play() -> void:
	_remove_star()
	current.finish()
	for p in ctx.participants:
		if p.status != Player.Status.PENDING:
			continue
		if current.evaluate(p):
			_on_succeed(p, 0, "", true)
		else:
			_on_fail(p, current.fail_reason(p), true)

	var summary := mode.resolve(ctx.participants)
	var successes: Array[Player] = summary["successes"]
	var fails: Array[Player] = summary["fails"]
	var eliminated: Array[Player] = summary["eliminated"]
	for p in successes:
		fx.popup(p.head_position(), "+%d" % p.round_points, Palette.GREEN if p.bonus_multiplier == 1 else Palette.YELLOW)
		fx.confetti(p.global_position + Vector3(0, 1.0, 0), 14)
	for p in fails:
		if bool(summary["protected"]):
			continue
		if mode.uses_lives():
			fx.popup(p.head_position(), "-1 VIE", Palette.CORAL, 0.9)
		elif p.round_points < 0:
			fx.popup(p.head_position(), "%d" % p.round_points, Palette.CORAL, 0.9)
	if not successes.is_empty():
		Audio.play("success")
	if not fails.is_empty():
		Audio.play("fail", -3.0)
	for p in eliminated:
		p.set_ghost(true)
		fx.burst(p.global_position + Vector3(0, 1.0, 0), Color(0.85, 0.9, 1.0, 0.9), 24, 6.0, 0.25)
	if not eliminated.is_empty():
		Audio.play("eliminated")
		var names := PackedStringArray()
		for p in eliminated:
			names.append(p.display_name)
		var verb := "ÉLIMINÉ" if eliminated.size() == 1 else "ÉLIMINÉS"
		announcement.emit("%s %s !" % [", ".join(names), verb], Palette.CORAL)

	results_ready.emit(summary)
	phase = Phase.RESULT
	_phase_time = RESULT_TIME
	players_changed.emit()


func _after_result() -> void:
	_cleanup_challenge()
	if mode.is_over():
		_finish_match()
	else:
		_next_challenge()


func _cleanup_challenge() -> void:
	_remove_modifiers()
	for p in players:
		p.clear_carry()
	if current:
		current.queue_free()
		current = null
	prompt_changed.emit({})


func _finish_match() -> void:
	phase = Phase.OVER
	var ranking := mode.ranking()
	var title := mode.winner_title()
	if not ranking.is_empty():
		var winner := ranking[0]
		if winner.is_ghost:
			winner.set_ghost(false)
		camera.focus_override = winner
		winner.celebrate()
		fx.confetti(winner.global_position + Vector3(0, 1.5, 0), 80)
	Audio.stop_music()
	Audio.play("victory")
	match_finished.emit(ranking, title)
	players_changed.emit()


# ---------------------------------------------------------------------------
# Verdicts (appelés par les épreuves via ChallengeContext)
# ---------------------------------------------------------------------------

func _on_fail(p: Player, reason: String, at_end: bool = false) -> void:
	if p.status != Player.Status.PENDING:
		return
	p.status = Player.Status.FAIL
	p.sad()
	fx.popup(p.head_position() + Vector3(0, 0.4, 0), reason, Palette.CORAL, 0.75 if at_end else 0.9)
	if not at_end:
		Audio.play_varied("fail", -4.0)
	players_changed.emit()


func _on_succeed(p: Player, bonus: int = 0, text: String = "", at_end: bool = false) -> void:
	if p.status != Player.Status.PENDING:
		return
	p.status = Player.Status.SUCCESS
	p.challenge_bonus += bonus
	p.celebrate()
	if not at_end:
		fx.popup(p.head_position() + Vector3(0, 0.4, 0), text if text != "" else "OK !", Palette.GREEN, 0.9)
		fx.sparkle(p.head_position(), Palette.GREEN)
		Audio.play_varied("success", -6.0)
	players_changed.emit()


func _on_prompt(spec: Dictionary) -> void:
	prompt_changed.emit(spec)


# ---------------------------------------------------------------------------
# Modificateurs
# ---------------------------------------------------------------------------

func _apply_modifiers() -> void:
	active_modifiers = ModifierCatalog.pick(rng, mode.modifier_count(rng))
	for m in active_modifiers:
		m.apply(ctx.participants, arena, camera)
	modifiers_changed.emit(active_modifiers)


func _remove_modifiers() -> void:
	for m in active_modifiers:
		m.remove(players, arena, camera)
	active_modifiers.clear()
	modifiers_changed.emit(active_modifiers)


# ---------------------------------------------------------------------------
# Étoile bonus ×2
# ---------------------------------------------------------------------------

func _update_star() -> void:
	if _star_spawn_at >= 0.0 and current.elapsed >= _star_spawn_at and _star == null:
		_star_spawn_at = -1.0
		_star = BonusStar.new()
		challenge_root.add_child(_star)
		_star.global_position = arena.random_point(rng, Arena.RADIUS * 0.62, Arena.RADIUS - 1.6)
		fx.ring(_star.global_position, Palette.YELLOW, 2.0)
		Audio.play("coin", -6.0)
	if _star == null:
		return
	for p in ctx.participants:
		if p.is_ghost or p.status == Player.Status.FAIL:
			continue
		var to := p.global_position - _star.global_position
		if Vector2(to.x, to.z).length() < 1.1 and absf(to.y) < 2.0:
			p.bonus_multiplier = 2
			fx.popup(p.head_position(), "×2 !", Palette.YELLOW, 1.1)
			fx.sparkle(_star.global_position + Vector3(0, 1.2, 0))
			Audio.play("coin")
			_remove_star()
			break


func _remove_star() -> void:
	if _star and is_instance_valid(_star):
		_star.queue_free()
	_star = null
	_star_spawn_at = -1.0


# ---------------------------------------------------------------------------
# Liens avec les joueurs
# ---------------------------------------------------------------------------

func _route_action(p: Player) -> bool:
	if current == null or ctx == null:
		return false
	if phase != Phase.INTRO and phase != Phase.PLAY:
		return false
	if not ctx.participants.has(p):
		return false
	return current.on_player_action(p)


func _on_player_bumped(attacker: Player, victim: Player) -> void:
	if current and (phase == Phase.INTRO or phase == Phase.PLAY):
		current.on_player_bumped(attacker, victim)


func _on_player_fell(p: Player) -> void:
	if current and ctx and ctx.participants.has(p) and (phase == Phase.INTRO or phase == Phase.PLAY):
		current.on_player_fell(p)
		if phase == Phase.PLAY:
			_on_fail(p, "CHUTE !")
	var tw := create_tween()
	tw.tween_interval(0.7)
	tw.tween_callback(_respawn.bind(p))


func _respawn(p: Player) -> void:
	if not is_instance_valid(p):
		return
	var pos := arena.random_point(rng, 0.0, 5.0)
	p.respawn(pos + Vector3(0, 7.0, 0))
	if not p.is_ghost:
		fx.sparkle(pos + Vector3(0, 1.0, 0), Color.WHITE)
		Audio.play("respawn")


func _on_ghost_pulsed(p: Player) -> void:
	fx.ring(p.global_position, Color(0.8, 0.9, 1.0), 3.2, 0.4)
	Audio.play_varied("wave", -8.0)


## Objectif d'un bot : délégué à l'épreuve en cours.
func _bot_goal(p: Player) -> BotGoal:
	if p.is_ghost:
		return _ghost_goal(p)
	if current == null or ctx == null or not ctx.participants.has(p) or (phase != Phase.INTRO and phase != Phase.PLAY):
		var angle := float(p.index) * 1.7
		return BotGoal.at(Vector3(cos(angle), 0.0, sin(angle)) * 3.5, 1.0, 0.5)
	var goal := current.get_bot_goal(p)
	if phase == Phase.INTRO:
		goal.jump = false
		goal.action = false
	# Certains bots audacieux tentent d'attraper l'étoile ×2
	if _star and is_instance_valid(_star) and _phase_time > 2.0:
		if not _greedy.has(p):
			_greedy[p] = rng.randf() < 0.25 + p.bot_skill * 0.3
		if bool(_greedy[p]) and goal.has_target:
			goal.target = _star.global_position
			goal.stop_radius = 0.2
	return goal


func _ghost_goal(p: Player) -> BotGoal:
	var best: Player = null
	var best_d := INF
	for other in players:
		if other.is_ghost:
			continue
		var d := Challenge.flat_distance(other.global_position, p.global_position)
		if d < best_d:
			best_d = d
			best = other
	if best == null:
		return BotGoal.idle()
	var goal := BotGoal.at(best.global_position, 1.5, 0.6)
	goal.action = best_d < 2.5 and rng.randf() < 0.02
	return goal
