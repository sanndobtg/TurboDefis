class_name GamepadController
extends PlayerController
## Commandes à la manette (Xbox, PlayStation, Switch Pro… via SDL).
## Stick gauche / croix : déplacement · A : saut · X, B ou RB : action.

const DEADZONE := 0.22

var device := 0
var _jump_now := false
var _jump_prev := false
var _action_now := false
var _action_prev := false


func _init(device_index: int = 0) -> void:
	device = device_index


func poll(_delta: float, _player: Node3D) -> void:
	_jump_prev = _jump_now
	_jump_now = Input.is_joy_button_pressed(device, JOY_BUTTON_A)
	_action_prev = _action_now
	_action_now = (
		Input.is_joy_button_pressed(device, JOY_BUTTON_X)
		or Input.is_joy_button_pressed(device, JOY_BUTTON_B)
		or Input.is_joy_button_pressed(device, JOY_BUTTON_RIGHT_SHOULDER)
	)


func get_move() -> Vector2:
	var v := Vector2(
		Input.get_joy_axis(device, JOY_AXIS_LEFT_X),
		Input.get_joy_axis(device, JOY_AXIS_LEFT_Y)
	)
	var strength := v.length()
	if strength < DEADZONE:
		v = Vector2.ZERO
	else:
		v = v / strength * inverse_lerp(DEADZONE, 1.0, minf(strength, 1.0))
	var dpad := Vector2(
		float(Input.is_joy_button_pressed(device, JOY_BUTTON_DPAD_RIGHT)) - float(Input.is_joy_button_pressed(device, JOY_BUTTON_DPAD_LEFT)),
		float(Input.is_joy_button_pressed(device, JOY_BUTTON_DPAD_DOWN)) - float(Input.is_joy_button_pressed(device, JOY_BUTTON_DPAD_UP))
	)
	if dpad != Vector2.ZERO:
		v = dpad.normalized()
	return v


func jump_just_pressed() -> bool:
	return _jump_now and not _jump_prev


func jump_held() -> bool:
	return _jump_now


func action_just_pressed() -> bool:
	return _action_now and not _action_prev


func device_id() -> String:
	return "pad%d" % device


func device_label() -> String:
	return "MANETTE %d" % (device + 1)
