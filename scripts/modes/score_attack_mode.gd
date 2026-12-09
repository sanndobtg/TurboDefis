class_name ScoreAttackMode
extends GameMode
## « SCORE ATTACK » — 20 défis, personne n'est éliminé.
## Chaque réussite rapporte des points, chaque erreur en coûte.

const ROUNDS := 20
const FAIL_PENALTY := 150


func get_id() -> String:
	return "score"


func get_title() -> String:
	return "SCORE ATTACK"


func round_label() -> String:
	return "%02d / %d" % [round_index, ROUNDS]


func resolve(participants: Array[Player]) -> Dictionary:
	var summary := super(participants)
	var fails: Array[Player] = summary["fails"]
	for p in fails:
		var lost := mini(FAIL_PENALTY, p.score)
		p.round_points = -lost
		p.score -= lost
	return summary


func is_over() -> bool:
	return round_index >= ROUNDS


func winner_title() -> String:
	var list := ranking()
	if list.is_empty():
		return "FIN DE PARTIE"
	return "%s GAGNE AVEC %d POINTS !" % [list[0].display_name, list[0].score]
