class_name Pad
extends Node3D
## Plateforme ronde posée au sol, utilisée par de nombreuses épreuves
## (zones de couleur, chaises musicales, symboles, séquences…).

var radius := 1.6
var color := Color.WHITE
## Donnée libre attachée par l'épreuve (index de couleur, forme…).
var tag: Variant = null

var _disc_mat: StandardMaterial3D
var _rim_mat: StandardMaterial3D
var _rim: MeshInstance3D
var _symbol: MeshInstance3D
var _label: Label3D
var _glow := 0.35
var _flash := 0.0
var _pulse := 0.0
var _time := 0.0
var _scale := 1.0


func setup(p_radius: float, p_color: Color) -> Pad:
	radius = p_radius
	color = p_color
	_disc_mat = Mats.solid(color, 0.4)
	_disc_mat.emission_enabled = true
	_disc_mat.emission = color
	_disc_mat.emission_energy_multiplier = _glow
	MeshKit.add(self, MeshKit.cylinder(radius, radius, 0.08, 56), _disc_mat, Vector3(0, 0.04, 0), false)
	_rim_mat = Mats.toy(Color.WHITE, 0.25)
	_rim = MeshKit.add(self, MeshKit.torus(radius - 0.1, radius + 0.07, 64, 10), _rim_mat, Vector3(0, 0.08, 0), false)
	_rim.scale = Vector3(1.0, 0.55, 1.0)
	return self


func set_color(c: Color) -> void:
	color = c
	_disc_mat.albedo_color = c
	_disc_mat.emission = c


func set_rim_color(c: Color) -> void:
	_rim_mat.albedo_color = c


func set_glow(value: float) -> void:
	_glow = value


func set_pulse(amount: float) -> void:
	_pulse = amount


func flash(strength: float = 1.0) -> void:
	_flash = maxf(_flash, strength)


## Symbole en relief au centre de la plateforme.
func set_symbol(shape_id: String, symbol_color: Color = Color.WHITE, rotation_angle: float = 0.0) -> void:
	if _symbol:
		_symbol.queue_free()
	var mat := Mats.toy(symbol_color, 0.3)
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_symbol = MeshKit.add(self, Shapes.make_mesh(shape_id, radius * 0.5, 0.07, rotation_angle), mat, Vector3(0, 0.085, 0), false)


## Texte posé à plat sur la plateforme (ex : « 1/2 »).
func set_text(text: String, text_color: Color = Palette.NAVY, size: int = 96) -> void:
	if _label == null:
		_label = Label3D.new()
		_label.font = UiTheme.font("title")
		_label.pixel_size = 0.006
		_label.outline_size = 20
		_label.outline_modulate = Color.WHITE
		_label.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
		_label.position = Vector3(0, 0.14, 0)
		add_child(_label)
	_label.text = text
	_label.font_size = size
	_label.modulate = text_color


## Change la taille (ex : zones qui rétrécissent).
func set_radius_scale(factor: float) -> void:
	_scale = factor
	scale = Vector3(factor, 1.0, factor)


func current_radius() -> float:
	return radius * _scale


## Le joueur est-il sur la plateforme ? (on tolère un petit saut)
func contains(pos: Vector3, margin: float = 0.0) -> bool:
	var flat := Vector2(pos.x - global_position.x, pos.z - global_position.z).length()
	var dy := pos.y - global_position.y
	return flat <= current_radius() + margin and dy > -0.6 and dy < 1.6


func _process(delta: float) -> void:
	_time += delta
	_flash = move_toward(_flash, 0.0, delta * 2.5)
	var pulse := (0.5 + 0.5 * sin(_time * 7.0)) * _pulse
	_disc_mat.emission_energy_multiplier = _glow + pulse * 0.8 + _flash * 2.2
	var rim_scale := 1.0 + pulse * 0.05 + _flash * 0.06
	_rim.scale = Vector3(rim_scale, 0.55, rim_scale)
