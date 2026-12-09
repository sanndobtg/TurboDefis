class_name KeyboardController
extends PlayerController
## Commandes au clavier. Les touches sont « physiques » : la disposition
## W A S D d'un clavier QWERTY devient automatiquement Z Q S D en AZERTY.

const SCHEMES := [
	{
		"id": "kb1", "label": "CLAVIER 1",
		"up": [KEY_W], "down": [KEY_S], "left": [KEY_A], "right": [KEY_D],
		"jump": [KEY_SPACE], "action": [KEY_E],
	},
	{
		"id": "kb2", "label": "CLAVIER 2",
		"up": [KEY_UP], "down": [KEY_DOWN], "left": [KEY_LEFT], "right": [KEY_RIGHT],
		"jump": [KEY_CTRL, KEY_KP_0], "action": [KEY_SHIFT, KEY_KP_PERIOD],
	},
]

var _scheme: Dictionary
var _jump_now := false
var _jump_prev := false
var _action_now := false
var _action_prev := false


func _init(scheme_index: int = 0) -> void:
	_scheme = SCHEMES[clampi(scheme_index, 0, SCHEMES.size() - 1)]


func poll(_delta: float, _player: Node3D) -> void:
	_jump_prev = _jump_now
	_jump_now = _any(_scheme["jump"])
	_action_prev = _action_now
	_action_now = _any(_scheme["action"])


func get_move() -> Vector2:
	var x := float(_any(_scheme["right"])) - float(_any(_scheme["left"]))
	var y := float(_any(_scheme["down"])) - float(_any(_scheme["up"]))
	var v := Vector2(x, y)
	return v.normalized() if v.length() > 1.0 else v


func jump_just_pressed() -> bool:
	return _jump_now and not _jump_prev


func jump_held() -> bool:
	return _jump_now


func action_just_pressed() -> bool:
	return _action_now and not _action_prev


func device_id() -> String:
	return str(_scheme["id"])


func device_label() -> String:
	return str(_scheme["label"])


func _any(keys: Array) -> bool:
	for k in keys:
		if Input.is_physical_key_pressed(k):
			return true
	return false


## Texte d'aide adapté à la disposition du clavier de l'utilisateur.
static func help_text(scheme_index: int) -> String:
	if scheme_index == 0:
		var keys := ""
		for k in [KEY_W, KEY_A, KEY_S, KEY_D]:
			keys += _key_name(k)
		return "%s  ·  SAUT : ESPACE  ·  ACTION : %s" % [keys, _key_name(KEY_E)]
	return "FLÈCHES  ·  SAUT : CTRL DROIT / 0  ·  ACTION : MAJ DROITE"


static func _key_name(physical: Key) -> String:
	var logical := DisplayServer.keyboard_get_keycode_from_physical(physical)
	return OS.get_keycode_string(logical).to_upper()
