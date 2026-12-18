class_name GameModeFactory
extends RefCounted
## Liste des modes (pour les menus) et création du bon objet GameMode.

const MODES := [
	{"id": "survie", "title": "DERNIER EN JEU", "kicker": "MODE PRINCIPAL", "color": Color("#f24c69"),
		"copy": "Trois vies, douze manches et une finale. Le dernier joueur debout remporte la couronne."},
	{"id": "equipes", "title": "PAR ÉQUIPES", "kicker": "COOPÉRATIF", "color": Color("#1689f5"),
		"copy": "Deux à cinq équipes partagent leurs vies. Chaque erreur coûte à toute l'équipe."},
	{"id": "score", "title": "SCORE ATTACK", "kicker": "SANS ÉLIMINATION", "color": Color("#8c63e8"),
		"copy": "Personne n'est éliminé : le meilleur total après vingt défis remporte la partie."},
	{"id": "chaos", "title": "CHAOS", "kicker": "EXTRÊME", "color": Color("#ff9e18"),
		"copy": "Des modificateurs extrêmes changent toutes les règles, à chaque défi."},
]


static func create(id: String) -> GameMode:
	match id:
		"score":
			return ScoreAttackMode.new()
		"equipes":
			return TeamMode.new()
		"chaos":
			return ChaosMode.new()
		_:
			return SurvivalMode.new()


static func info(id: String) -> Dictionary:
	for m in MODES:
		if m["id"] == id:
			return m
	return MODES[0]
