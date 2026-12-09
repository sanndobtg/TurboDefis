class_name ChallengeCatalog
extends RefCounted
## Liste officielle des familles et des épreuves.
## Ajouter une épreuve = créer sa classe puis ajouter une ligne ici.

enum Family { MOUVEMENT, PRECISION, MEMOIRE, REFLEXE, DUEL, EQUIPE }

const FAMILIES := [
	{"title": "BOUGE !", "tag": "MOUVEMENT", "color": Color("#1689f5"), "icon": "triangle",
		"copy": "Cours, saute et trouve la bonne zone avant la fin du chrono."},
	{"title": "VISE !", "tag": "PRÉCISION", "color": Color("#f24c69"), "icon": "circle",
		"copy": "Trouve le bon symbole et réagis au quart de seconde."},
	{"title": "MÉMORISE !", "tag": "MÉMOIRE", "color": Color("#8c63e8"), "icon": "diamond",
		"copy": "Observe une séquence éclair puis reproduis-la sans hésiter."},
	{"title": "SURVIS !", "tag": "RÉFLEXE", "color": Color("#ff9e18"), "icon": "star",
		"copy": "Évite les obstacles et réagis aux changements de dernière seconde."},
	{"title": "VOLE !", "tag": "DUEL", "color": Color("#ee4966"), "icon": "cross",
		"copy": "Récupère l'objet d'un rival et garde-le jusqu'au gong."},
	{"title": "COOPÈRE !", "tag": "ÉQUIPE", "color": Color("#55c93d"), "icon": "heart",
		"copy": "Forme une alliance temporaire… mais il n'y aura qu'un vainqueur."},
]

static var _entries: Array[Dictionary] = []


static func family(id: int) -> Dictionary:
	return FAMILIES[clampi(id, 0, FAMILIES.size() - 1)]


static func family_color(id: int) -> Color:
	return family(id)["color"]


static func entries() -> Array[Dictionary]:
	if _entries.is_empty():
		var list: Array[Dictionary] = [
			_entry("zone_sure", "ZONE SÛRE", Family.MOUVEMENT, ZoneChallenge,
				"Rejoins une zone de la bonne couleur !"),
			_entry("chaises_musicales", "CHAISES MUSICALES", Family.MOUVEMENT, MusicalChairsChallenge,
				"Une place de moins que de joueurs !"),
			_entry("course_balise", "COURSE À LA BALISE", Family.MOUVEMENT, BeaconRaceChallenge,
				"Touche la balise avant qu'elle ne se téléporte !"),
			_entry("symbole_zero", "SYMBOLE ZÉRO", Family.PRECISION, OddOneOutChallenge,
				"Trouve l'intrus et monte dessus !"),
			_entry("bon_symbole", "BON SYMBOLE", Family.PRECISION, FollowSymbolChallenge,
				"Sois sur le symbole affiché à chaque sifflet !"),
			_entry("feu_vert", "FEU VERT", Family.PRECISION, GreenLightChallenge,
				"Appuie sur ACTION au feu vert… pas avant !"),
			_entry("signal_perdu", "SIGNAL PERDU", Family.MEMOIRE, SequenceChallenge,
				"Répète la séquence lumineuse !"),
			_entry("couleur_fantome", "COULEUR FANTÔME", Family.MEMOIRE, GhostColorChallenge,
				"Mémorise la couleur puis rejoins-la !"),
			_entry("onde_de_choc", "ONDE DE CHOC", Family.REFLEXE, ShockwaveChallenge,
				"Saute au moment de l'impact !"),
			_entry("le_moulin", "LE MOULIN", Family.REFLEXE, WindmillChallenge,
				"Saute par-dessus les bras du moulin !"),
			_entry("coup_de_marteau", "COUP DE MARTEAU", Family.REFLEXE, HammerChallenge,
				"Sors des cercles avant l'impact !"),
			_entry("sol_en_fusion", "SOL EN FUSION", Family.REFLEXE, LavaFloorChallenge,
				"Reste sur les dalles sûres !"),
			_entry("prise_hostile", "PRISE HOSTILE", Family.DUEL, CoreStealChallenge,
				"Garde un noyau jusqu'à la fin !"),
			_entry("patate_chaude", "PATATE CHAUDE", Family.DUEL, HotPotatoChallenge,
				"Refile la bombe avant l'explosion !"),
			_entry("bousculade", "BOUSCULADE", Family.DUEL, SumoChallenge,
				"Reste dans la zone, éjecte les autres !"),
			_entry("duo_obligatoire", "DUO OBLIGATOIRE", Family.EQUIPE, DuoChallenge,
				"Exactement deux par plateforme !"),
			_entry("tous_ensemble", "TOUS ENSEMBLE", Family.EQUIPE, TogetherChallenge,
				"Remplissez la zone mobile !"),
		]
		_entries = list
	return _entries


static func count_in_family(family_id: int) -> int:
	var n := 0
	for e in entries():
		if int(e["family"]) == family_id:
			n += 1
	return n


static func titles_in_family(family_id: int) -> Array[String]:
	var list: Array[String] = []
	for e in entries():
		if int(e["family"]) == family_id:
			list.append(str(e["title"]))
	return list


static func _entry(id: String, title: String, family_id: int, script: GDScript, instruction: String) -> Dictionary:
	return {
		"id": id,
		"title": title,
		"family": family_id,
		"script": script,
		"instruction": instruction,
		"min_players": 2,
	}
