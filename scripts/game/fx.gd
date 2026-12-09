class_name Fx
extends Node3D
## Effets visuels ponctuels : textes flottants, confettis, explosions, ondes…
## Chaque effet se détruit tout seul quand il est terminé.


## Texte qui jaillit au-dessus d'un joueur (« +400 », « RATÉ ! »…).
func popup(pos: Vector3, text: String, color: Color, size: float = 1.0) -> void:
	var label := Label3D.new()
	label.text = text
	label.font = UiTheme.font("title")
	label.font_size = 80
	label.pixel_size = 0.0048 * size
	label.outline_size = 18
	label.outline_modulate = Palette.NAVY
	label.modulate = color
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.render_priority = 6
	label.outline_render_priority = 5
	add_child(label)
	label.global_position = pos
	label.scale = Vector3.ONE * 0.3
	var tw := label.create_tween().set_parallel(true)
	tw.tween_property(label, "global_position", pos + Vector3(0, 1.4, 0), 1.1).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(label, "scale", Vector3.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(label, "modulate:a", 0.0, 0.3).set_delay(0.9)
	tw.chain().tween_callback(label.queue_free)


func confetti(pos: Vector3, amount: int = 36) -> void:
	var p := _particles(pos, amount, 1.8)
	p.direction = Vector3.UP
	p.spread = 55.0
	p.initial_velocity_min = 5.0
	p.initial_velocity_max = 9.0
	p.gravity = Vector3(0, -12.0, 0)
	p.damping_min = 1.0
	p.damping_max = 2.5
	p.angular_velocity_min = -540.0
	p.angular_velocity_max = 540.0
	p.particle_flag_rotate_y = true
	var gradient := Gradient.new()
	gradient.set_color(0, Palette.CORAL)
	gradient.set_color(1, Palette.BLUE)
	gradient.add_point(0.25, Palette.YELLOW)
	gradient.add_point(0.5, Palette.GREEN)
	gradient.add_point(0.75, Palette.PURPLE)
	p.color_initial_ramp = gradient
	var mesh := MeshKit.quad(Vector2(0.16, 0.1))
	mesh.material = Mats.particle()
	p.mesh = mesh
	_fire(p)


func burst(pos: Vector3, color: Color, amount: int = 18, speed: float = 5.0, size: float = 0.16) -> void:
	var p := _particles(pos, amount, 0.7)
	p.direction = Vector3.UP
	p.spread = 180.0
	p.initial_velocity_min = speed * 0.5
	p.initial_velocity_max = speed
	p.gravity = Vector3(0, -6.0, 0)
	p.damping_min = 3.0
	p.damping_max = 5.0
	p.color = color
	var curve := Curve.new()
	curve.add_point(Vector2(0.0, 1.0))
	curve.add_point(Vector2(1.0, 0.0))
	p.scale_amount_curve = curve
	var mesh := MeshKit.sphere(size, 8)
	mesh.material = Mats.particle()
	p.mesh = mesh
	_fire(p)


## Petit nuage de poussière (atterrissage, réapparition).
func puff(pos: Vector3, color: Color = Color(1, 1, 1, 0.9)) -> void:
	burst(pos + Vector3(0, 0.2, 0), color, 14, 3.0, 0.22)


func sparkle(pos: Vector3, color: Color = Palette.YELLOW) -> void:
	burst(pos, color, 24, 6.0, 0.09)


## Anneau qui s'élargit au sol.
func ring(pos: Vector3, color: Color, max_radius: float = 3.0, duration: float = 0.45) -> void:
	var mat := Mats.unshaded(color, 0.85)
	var mi := MeshKit.add(self, MeshKit.torus(0.85, 1.0, 48, 6), mat, Vector3.ZERO, false)
	mi.global_position = pos + Vector3(0, 0.08, 0)
	mi.scale = Vector3(0.2, 0.1, 0.2)
	var tw := mi.create_tween().set_parallel(true)
	tw.tween_property(mi, "scale", Vector3(max_radius, 0.1, max_radius), duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(mat, "albedo_color:a", 0.0, duration)
	tw.chain().tween_callback(mi.queue_free)


func explosion(pos: Vector3) -> void:
	var mat := Mats.transparent(Palette.ORANGE, 0.9, 3.0)
	var ball := MeshKit.add(self, MeshKit.sphere(1.0, 24), mat, Vector3.ZERO, false)
	ball.global_position = pos
	ball.scale = Vector3.ONE * 0.3
	var tw := ball.create_tween().set_parallel(true)
	tw.tween_property(ball, "scale", Vector3.ONE * 3.2, 0.35).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.tween_property(mat, "albedo_color:a", 0.0, 0.45).set_delay(0.1)
	tw.chain().tween_callback(ball.queue_free)
	burst(pos, Palette.YELLOW, 30, 11.0, 0.2)
	burst(pos, Color(0.35, 0.35, 0.4, 0.8), 16, 4.0, 0.45)
	ring(pos - Vector3(0, pos.y, 0), Palette.ORANGE, 5.0, 0.5)


func _particles(pos: Vector3, amount: int, lifetime: float) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = amount
	p.lifetime = lifetime
	p.one_shot = true
	p.explosiveness = 0.95
	p.emitting = false
	add_child(p)
	p.global_position = pos
	return p


func _fire(p: CPUParticles3D) -> void:
	p.emitting = true
	var tw := p.create_tween()
	tw.tween_interval(p.lifetime + 0.6)
	tw.tween_callback(p.queue_free)
