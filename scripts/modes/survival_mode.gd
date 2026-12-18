class_name SurvivalMode
extends GameMode
## « DERNIER EN JEU » — 3 vies, 12 manches puis une finale en mort subite.
## Le dernier joueur debout remporte la couronne.
## Si tout le monde rate le même défi, personne ne perd de vie.

const LIVES := 3
const ROUNDS := 12
const FINALE_MAX := 10

var _finale_rounds := 0


func get_id() -> String:
	return "survie"


func get_title() -> String:
	return "DERNIER EN JEU"


func setup(p_players: Array[Player]) -> void:
	super(p_players)
	for p in players:
		p.lives = LIVES


func uses_lives() -> bool:
	return true


func on_round_start() -> void:
	super()
	if is_finale():
		_finale_rounds += 1


func is_finale() -> bool:
	return round_index > ROUNDS


func round_label() -> String:
	if is_finale():
		return "FINALE"
	return "%02d / %d" % [round_index, ROUNDS]


func resolve(participants: Array[Player]) -> Dictionary:
	var summary := super(participants)
	var fails: Array[Player] = summary["fails"]
	var eliminated: Array[Player] = []
	var protected := not fails.is_empty() and fails.size() == participants.size()
	if not protected:
		for p in fails:
			p.lives = 0 if is_finale() else p.lives - 1
			if p.lives <= 0:
				p.lives = 0
				p.eliminated_round = round_index
				eliminated.append(p)
	summary["eliminated"] = eliminated
	summary["protected"] = protected
	return summary


func is_over() -> bool:
	if alive_players().size() <= 1:
		return true
	return _finale_rounds >= FINALE_MAX


func _compare(a: Player, b: Player) -> bool:
	if a.is_ghost != b.is_ghost:
		return not a.is_ghost
	if a.is_ghost and a.eliminated_round != b.eliminated_round:
		return a.eliminated_round > b.eliminated_round
	if a.lives != b.lives:
		return a.lives > b.lives
	return a.score > b.score


func winner_title() -> String:
	var list := ranking()
	if list.is_empty():
		return "FIN DE PARTIE"
	return "%s REMPORTE LA COURONNE !" % list[0].display_name


func row_subtitle(p: Player) -> String:
	if p.is_ghost:
		return "ÉLIMINÉ"
	return super(p)
