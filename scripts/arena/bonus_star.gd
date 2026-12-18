class_name BonusStar
extends Node3D
## Étoile dorée « ×2 » : objectif secondaire risqué qui double les points du défi.

var _time := 0.0
var _star: MeshInstance3D


func _ready() -> void:
	var mat := Mats.glow(Palette.YELLOW, 1.4)
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_star = MeshKit.add(self, Shapes.make_mesh("star", 0.5, 0.2), mat, Vector3(0, 1.3, 0), false)
	_star.rotation.x = PI / 2.0
	var halo := MeshKit.add(self, MeshKit.torus(0.6, 0.75, 40, 6), Mats.unshaded(Palette.YELLOW, 0.6), Vector3(0, 0.06, 0), false)
	halo.scale = Vector3(1.0, 0.1, 1.0)
	var light := OmniLight3D.new()
	light.light_color = Palette.YELLOW
	light.light_energy = 1.6
	light.omni_range = 3.5
	light.position = Vector3(0, 1.3, 0)
	add_child(light)
	scale = Vector3.ONE * 0.1
	create_tween().tween_property(self, "scale", Vector3.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _process(delta: float) -> void:
	_time += delta
	_star.rotation.y += delta * 3.0
	_star.position.y = 1.3 + sin(_time * 4.0) * 0.15
