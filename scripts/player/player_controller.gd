class_name PlayerController
extends RefCounted
## Abstraction d'une source de commandes : clavier, manette ou IA.
## Player ne dépend que de cette interface : on peut brancher n'importe quel
## périphérique sans modifier le code du joueur (inversion des dépendances).


## Appelé une fois par frame physique, avant la lecture des commandes.
func poll(_delta: float, _player: Node3D) -> void:
	pass


## Direction voulue dans le repère de l'écran (x : droite, y : bas).
func get_move() -> Vector2:
	return Vector2.ZERO


func jump_just_pressed() -> bool:
	return false


func jump_held() -> bool:
	return false


func action_just_pressed() -> bool:
	return false


## Identifiant unique du périphérique ("kb1", "pad0", "bot"...).
func device_id() -> String:
	return ""


## Libellé affiché dans l'interface.
func device_label() -> String:
	return ""


func is_bot() -> bool:
	return false


## Vrai pendant la frame où la combinaison de lettres `combo` vient d'être
## tapée. Faux par défaut (manette, IA).
func power_requested(_combo: String) -> bool:
	return false
