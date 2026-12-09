class_name ChallengeContext
extends RefCounted
## Tout ce dont une épreuve a besoin pour fonctionner, sans dépendre
## directement du MatchDirector (les actions passent par des Callables).

var arena: Arena
var fx: Fx
var camera: CameraRig
## Joueurs encore en lice au début du défi (les fantômes n'y sont pas).
var participants: Array[Player] = []
var all_players: Array[Player] = []
var round_index := 0
var play_time := 7.0

var fail_handler: Callable     # func(player: Player, reason: String)
var succeed_handler: Callable  # func(player: Player, bonus: int, text: String)
var prompt_handler: Callable   # func(spec: Dictionary)


func fail(player: Player, reason: String = "RATÉ !") -> void:
	if fail_handler.is_valid():
		fail_handler.call(player, reason)


func succeed(player: Player, bonus: int = 0, text: String = "") -> void:
	if succeed_handler.is_valid():
		succeed_handler.call(player, bonus, text)


## Affiche une consigne visuelle dans le HUD (voir PromptPanel pour les formats).
func prompt(spec: Dictionary) -> void:
	if prompt_handler.is_valid():
		prompt_handler.call(spec)


func clear_prompt() -> void:
	prompt({})


func shake(amount: float) -> void:
	if camera:
		camera.shake(amount)
