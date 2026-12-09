class_name RoundedImage
extends TextureRect
## Image découpée en forme de « blob » arrondi qui ondule doucement
## (reprend le style de l'image d'accueil de la maquette).

var _material: ShaderMaterial


func _init(texture_path: String = "res://assets/textures/arena.png", wobble: float = 0.03) -> void:
	texture = load(texture_path)
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_material = ShaderMaterial.new()
	_material.shader = load("res://shaders/blob_image.gdshader")
	_material.set_shader_parameter("wobble", wobble)
	material = _material
	resized.connect(_on_resized)


func set_corner(value: float) -> void:
	_material.set_shader_parameter("roundness", value)


func _on_resized() -> void:
	_material.set_shader_parameter("rect_size", size)
