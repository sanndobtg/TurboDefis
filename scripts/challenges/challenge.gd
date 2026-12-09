class_name Challenge
extends Node3D
## Classe de base de toutes les épreuves.
##
## Cycle de vie (piloté par MatchDirector) :
##   setup()       pendant l'annonce (1,5 s) : on installe le décor
##   start()       début du jeu (7 s)
##   tick(delta)   chaque frame physique pendant le jeu
##   finish()      fin du chrono : on arrête les dangers
##   evaluate(p)   verdict pour les joueurs encore « en attente »
##
## Pour créer une nouvelle épreuve : hériter de cette classe, surcharger ces
## méthodes et l'ajouter dans ChallengeCatalog. Rien d'autre à modifier
## (principe ouvert/fermé).

var info: Dictionary = {}
var ctx: ChallengeContext
var elapsed := 0.0
var playing := false
var rng := RandomNumberGenerator.new()

var _memory: Dictionary = {}


# ---------------------------------------------------------------------------
# Méthodes à surcharger
# ---------------------------------------------------------------------------

func get_title() -> String:
	return str(info.get("title", "DÉFI"))


## Consigne affichée (peut dépendre du tirage, ex : la couleur de la zone).
func get_instruction() -> String:
	return str(info.get("instruction", ""))


func setup() -> void:
	pass


func start() -> void:
	playing = true


func tick(_delta: float) -> void:
	pass


func finish() -> void:
	playing = false


## true = réussi. Appelé à la fin pour les joueurs encore en attente.
func evaluate(_player: Player) -> bool:
	return true


## Raison affichée quand evaluate() renvoie false.
func fail_reason(_player: Player) -> String:
	return "RATÉ !"


## Objectif des bots (voir BotGoal). Par défaut : se promener près du centre.
func get_bot_goal(player: Player) -> BotGoal:
	return wander_goal(player)


## L'épreuve peut « consommer » le bouton ACTION (sinon : dash).
func on_player_action(_player: Player) -> bool:
	return false


func on_player_bumped(_attacker: Player, _victim: Player) -> void:
	pass


func on_player_fell(_player: Player) -> void:
	pass


## L'étoile bonus ×2 peut-elle apparaître pendant ce défi ?
func uses_bonus_star() -> bool:
	return true


# ---------------------------------------------------------------------------
# Outils communs
# ---------------------------------------------------------------------------

func participants() -> Array[Player]:
	return ctx.participants


func is_pending(p: Player) -> bool:
	return p.status == Player.Status.PENDING


func fail(p: Player, reason: String = "RATÉ !") -> void:
	ctx.fail(p, reason)


func succeed(p: Player, bonus: int = 0, text: String = "") -> void:
	ctx.succeed(p, bonus, text)


static func flat_distance(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


static func flat_direction(from: Vector3, to: Vector3) -> Vector3:
	var d := to - from
	d.y = 0.0
	return d.normalized() if d.length() > 0.001 else Vector3.ZERO


func feet_height(p: Player) -> float:
	return p.global_position.y - Arena.FLOOR_Y


## Mémoire par joueur (pratique pour les bots ou la progression individuelle).
func memory(p: Player) -> Dictionary:
	if not _memory.has(p):
		_memory[p] = {}
	return _memory[p]


## Le bot va-t-il se tromper pendant ce défi ? (tiré une seule fois par défi)
func bot_errs(p: Player, base: float = 0.5) -> bool:
	if p.is_human():
		return false
	var m := memory(p)
	if not m.has("errs"):
		m["errs"] = rng.randf() < (1.0 - p.bot_skill) * base
	return bool(m["errs"])


## Promenade tranquille pour les bots sans objectif particulier.
func wander_goal(p: Player, max_radius: float = 6.0) -> BotGoal:
	var m := memory(p)
	var next_time: float = float(m.get("wander_time", -1.0))
	if next_time < elapsed or not m.has("wander"):
		m["wander"] = ctx.arena.random_point(rng, 0.0, max_radius)
		m["wander_time"] = elapsed + rng.randf_range(1.2, 2.5)
	var target: Vector3 = m["wander"]
	return BotGoal.at(target, 0.8, 0.6)


## Points bien répartis sur la plateforme (tirage avec distance minimale).
func random_points(count: int, min_dist: float, min_r: float, max_r: float) -> Array[Vector3]:
	var pts: Array[Vector3] = []
	var spacing := min_dist
	var attempts := 0
	while pts.size() < count:
		var candidate := ctx.arena.random_point(rng, min_r, max_r)
		var ok := true
		for p in pts:
			if flat_distance(p, candidate) < spacing:
				ok = false
				break
		if ok:
			pts.append(candidate)
		attempts += 1
		if attempts % 200 == 0:
			spacing *= 0.85  # on assouplit si la place manque
	return pts


## Copie mélangée d'un tableau (avec le générateur aléatoire du défi).
func shuffled(items: Array) -> Array:
	var out := items.duplicate()
	for i in range(out.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp = out[i]
		out[i] = out[j]
		out[j] = tmp
	return out


## Points disposés en cercle.
func circle_points(count: int, radius: float, phase: float = 0.0) -> Array[Vector3]:
	var pts: Array[Vector3] = []
	for i in count:
		var angle := phase + TAU * float(i) / float(count)
		pts.append(Vector3(cos(angle) * radius, Arena.FLOOR_Y, sin(angle) * radius))
	return pts


func spawn_pad(pos: Vector3, radius: float, color: Color) -> Pad:
	var pad := Pad.new()
	add_child(pad)
	pad.setup(radius, color)
	pad.global_position = pos
	pad.scale = Vector3(0.05, 1.0, 0.05)
	pad.create_tween().tween_property(pad, "scale", Vector3.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	return pad


## Plateforme la plus proche d'une position (parmi une liste).
static func nearest_pad(pads: Array[Pad], pos: Vector3) -> Pad:
	var best: Pad = null
	var best_d := INF
	for pad in pads:
		var d := flat_distance(pad.global_position, pos)
		if d < best_d:
			best_d = d
			best = pad
	return best


## Joueur le plus proche (en excluant certains joueurs si besoin).
func nearest_player(pos: Vector3, candidates: Array[Player], exclude: Player = null) -> Player:
	var best: Player = null
	var best_d := INF
	for p in candidates:
		if p == exclude or p.is_ghost:
			continue
		var d := flat_distance(p.global_position, pos)
		if d < best_d:
			best_d = d
			best = p
	return best
