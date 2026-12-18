class_name TeamMode
extends GameMode
## « PAR ÉQUIPES » — Deux à cinq équipes partagent un même stock de vies.
## Chaque joueur qui rate fait perdre une vie à son équipe.
## La dernière équipe en jeu gagne (ou la mieux classée après 14 manches + finale).

const TEAM_LIVES := 5
const ROUNDS := 14
const FINALE_MAX := 8

var teams: Array[Dictionary] = []  # {name, color, lives, members: Array[Player], out_round}
var _finale_rounds := 0


func get_id() -> String:
	return "equipes"


func get_title() -> String:
	return "PAR ÉQUIPES"


func setup(p_players: Array[Player]) -> void:
	super(p_players)
	var count := clampi(players.size() / 2, 2, 5)
	teams.clear()
	for i in count:
		var members: Array[Player] = []
		teams.append({
			"name": Palette.TEAM_NAMES[i], "color": Palette.TEAM_COLORS[i],
			"lives": TEAM_LIVES, "members": members, "out_round": -1,
		})
	for i in players.size():
		var p := players[i]
		p.team = i % count
		var team := teams[p.team]
		var team_members: Array = team["members"]
		team_members.append(p)
		# Nuance de la couleur d'équipe pour distinguer les coéquipiers
		var base: Color = team["color"]
		var shade := base.lightened(0.12 * float((i / count) % 3))
		p.apply_color(shade)
		p.lives = TEAM_LIVES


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
			var team := teams[p.team]
			var loss := 2 if is_finale() else 1
			team["lives"] = maxi(0, int(team["lives"]) - loss)
		for team in teams:
			for m in team["members"]:
				var member: Player = m
				member.lives = int(team["lives"])
			if int(team["lives"]) <= 0 and int(team["out_round"]) < 0:
				team["out_round"] = round_index
				for m in team["members"]:
					var member: Player = m
					if not member.is_ghost:
						member.eliminated_round = round_index
						eliminated.append(member)
	summary["eliminated"] = eliminated
	summary["protected"] = protected
	return summary


func alive_teams() -> int:
	var n := 0
	for team in teams:
		if int(team["lives"]) > 0:
			n += 1
	return n


func is_over() -> bool:
	return alive_teams() <= 1 or _finale_rounds >= FINALE_MAX


func _team_score(team_index: int) -> int:
	var total := 0
	for m in teams[team_index]["members"]:
		var member: Player = m
		total += member.score
	return total


func _team_rank_key(team_index: int) -> float:
	var team := teams[team_index]
	var out := int(team["out_round"])
	var survival := 10000.0 if out < 0 else float(out) * 100.0
	return survival + float(team["lives"]) * 10.0 + float(_team_score(team_index)) / 100000.0


func _compare(a: Player, b: Player) -> bool:
	if a.team != b.team:
		return _team_rank_key(a.team) > _team_rank_key(b.team)
	return a.score > b.score


func winner_title() -> String:
	var list := ranking()
	if list.is_empty():
		return "FIN DE PARTIE"
	return "LES %s GAGNENT !" % str(teams[list[0].team]["name"])


func row_subtitle(p: Player) -> String:
	if p.team < 0:
		return super(p)
	return "%s%s" % [teams[p.team]["name"], "" if p.join_number <= 0 else " · J%d" % p.join_number]
