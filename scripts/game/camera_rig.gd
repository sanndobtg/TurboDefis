class_name CameraRig
extends Node3D
## Caméra partagée façon « party game » : elle cadre tous les joueurs encore
## en jeu, zoome selon leur dispersion et sait trembler lors des impacts.

const PITCH_DEG := 47.0
const MIN_DISTANCE := 20.0
const MAX_DISTANCE := 31.0

var camera: Camera3D
var targets: Array[Player] = []
var base_fov := 46.0
var fov_offset := 0.0
var focus_override: Node3D

var _focus := Vector3.ZERO
var _distance := 40.0
var _trauma := 0.0
var _time := 0.0


func _ready() -> void:
	camera = Camera3D.new()
	camera.fov = base_fov
	camera.near = 0.2
	camera.far = 500.0
	add_child(camera)
	camera.current = true
	_place(1.0)


func _process(delta: float) -> void:
	_time += delta
	_place(delta)


func _place(delta: float) -> void:
	var want_focus := Vector3.ZERO
	var want_distance := MIN_DISTANCE + 4.0
	if focus_override and is_instance_valid(focus_override):
		# Le vainqueur est cadré à gauche, le classement s'affiche à droite
		want_focus = focus_override.global_position + Vector3(3.2, 0.0, 0.0)
		want_distance = 12.0
	else:
		var tracked: Array[Vector3] = []
		for p in targets:
			if is_instance_valid(p) and not p.is_ghost and p.global_position.y > -4.0:
				tracked.append(p.global_position)
		if not tracked.is_empty():
			var center := Vector3.ZERO
			for pos in tracked:
				center += pos
			center /= float(tracked.size())
			var spread := 0.0
			for pos in tracked:
				spread = maxf(spread, Vector2(pos.x - center.x, pos.z - center.z).length())
			# On garde l'arène au centre de l'image : le cadrage suit les joueurs à moitié
			want_focus = center.lerp(Vector3.ZERO, 0.5)
			want_focus.y = 0.0
			want_distance = clampf(15.0 + spread * 1.05, MIN_DISTANCE, MAX_DISTANCE)

	var k := 1.0 - exp(-3.0 * delta)
	_focus = _focus.lerp(want_focus, k)
	_distance = lerpf(_distance, want_distance, 1.0 - exp(-2.0 * delta))

	var pitch := deg_to_rad(PITCH_DEG)
	var offset := Vector3(0.0, sin(pitch), cos(pitch)) * _distance
	var shake := Vector3.ZERO
	if _trauma > 0.0:
		_trauma = move_toward(_trauma, 0.0, delta * 1.5)
		var s := _trauma * _trauma
		shake = Vector3(sin(_time * 47.0) * s * 0.55, sin(_time * 39.0 + 1.3) * s * 0.4, cos(_time * 31.0) * s * 0.3)
	camera.global_position = _focus + offset + shake
	# On vise un peu derrière le centre : l'arène descend à l'écran et laisse
	# de la place au HUD en haut (et on voit mieux les îles du décor).
	var aim_back := 0.0 if focus_override else -3.0
	camera.look_at(_focus + Vector3(0.0, 0.9, aim_back) + shake * 0.3, Vector3.UP)
	camera.fov = lerpf(camera.fov, base_fov + fov_offset, 1.0 - exp(-4.0 * delta))


## Secousse de caméra (0 à 1).
func shake(amount: float) -> void:
	_trauma = clampf(_trauma + amount, 0.0, 1.0)


## Angle de la caméra autour de l'axe vertical (utilisé pour orienter les commandes).
func get_yaw() -> float:
	return 0.0
