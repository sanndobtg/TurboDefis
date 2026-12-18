class_name GameMode
extends RefCounted
## Règles d'un mode de jeu : points, vies, fin de partie, classement.
## Chaque mode hérite de cette classe (patron « Stratégie ») : le MatchDirector
## ne connaît que cette interface.

const SUCCESS_POINTS := 400

var players: Array[Player] = []
var round_index := 0


func get_id() -> String:
	return "base"


func get_title() -> String:
	return "MODE"


func setup(p_players: Array[Player]) -> void:
	players = p_players


func on_round_start() -> void:
	round_index += 1


## Joueurs qui participent au prochain défi.
func alive_players() -> Array[Player]:
	var list: Array[Player] = []
	for p in players:
		if not p.is_ghost:
			list.append(p)
	return list


## Texte « MANCHE 06 / 12 ».
func round_label() -> String:
	return "%02d" % round_index


func is_finale() -> bool:
	return false


func uses_lives() -> bool:
	return false


## Nombre de modificateurs à appliquer à ce défi (0, 1 ou 2).
func modifier_count(rng: RandomNumberGenerator) -> int:
	if round_index <= 2:
		return 0
	return 1 if rng.randf() < 0.25 else 0


## Applique le résultat du défi. Renvoie un résumé pour le HUD :
## {successes: Array[Player], fails: Array[Player], eliminated: Array[Player], protected: bool}
func resolve(participants: Array[Player]) -> Dictionary:
	var successes: Array[Player] = []
	var fails: Array[Player] = []
	for p in participants:
		if p.status == Player.Status.SUCCESS:
			successes.append(p)
			p.round_points = (SUCCESS_POINTS + p.challenge_bonus) * p.bonus_multiplier
			p.score += p.round_points
		else:
			fails.append(p)
	var eliminated: Array[Player] = []
	return {"successes": successes, "fails": fails, "eliminated": eliminated, "protected": false}


func is_over() -> bool:
	return false


## Classement final (meilleur en premier).
func ranking() -> Array[Player]:
	var list: Array[Player] = []
	list.assign(players)
	list.sort_custom(_compare)
	return list


func _compare(a: Player, b: Player) -> bool:
	return a.score > b.score


func winner_title() -> String:
	var list := ranking()
	if list.is_empty():
		return "FIN DE PARTIE"
	return "%s GAGNE !" % list[0].display_name


## Petite ligne sous le nom du joueur dans le HUD.
func row_subtitle(p: Player) -> String:
	if p.join_number > 0:
		return "J%d" % p.join_number
	return "BOT"
