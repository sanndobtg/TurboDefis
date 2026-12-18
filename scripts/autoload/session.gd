extends Node
## Données partagées entre les écrans (singleton « Session ») :
## le mode choisi et la liste des participants de la partie.

const MENU_SCENE := "res://scenes/main_menu.tscn"
const LOBBY_SCENE := "res://scenes/lobby.tscn"
const GAME_SCENE := "res://scenes/game.tscn"

## Identifiant du mode : "survie", "score", "equipes" ou "chaos".
var mode_id: String = "survie"

## Chaque participant : {name, color, device, skill}
## device = "kb1", "kb2", "pad0".."pad7" ou "bot".
var participants: Array[Dictionary] = []

## Pour tester une épreuve précise : ["zone_sure", "le_moulin", ...]
var forced_challenges: Array[String] = []

## Pour tester un super pouvoir (id du PowerCatalog) : donné à tous les humains.
var forced_power: String = ""

## Page du menu à afficher au retour (0 = accueil).
var menu_page: int = 0


func goto_menu(page: int = 0) -> void:
	menu_page = page
	_change(MENU_SCENE)


func goto_lobby(new_mode: String = "") -> void:
	if new_mode != "":
		mode_id = new_mode
	_change(LOBBY_SCENE)


func start_match() -> void:
	_change(GAME_SCENE)


## Configuration utilisée si on lance game.tscn directement depuis l'éditeur (F6).
func default_participants() -> Array[Dictionary]:
	var list: Array[Dictionary] = [
		{"name": "NOVA", "color": 0, "device": "kb1", "skill": 0.0},
	]
	var names := ["KAEL", "MIRA", "SOREN", "LUNA", "AXEL"]
	for i in names.size():
		list.append({"name": names[i], "color": i + 1, "device": "bot", "skill": randf_range(0.5, 0.8)})
	return list


func _change(path: String) -> void:
	get_tree().paused = false
	Engine.time_scale = 1.0
	get_tree().change_scene_to_file(path)
