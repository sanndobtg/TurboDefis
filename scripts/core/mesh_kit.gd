class_name MeshKit
extends RefCounted
## Petites fonctions pour créer des formes 3D en une ligne.


static func add(parent: Node3D, mesh: Mesh, material: Material, pos: Vector3 = Vector3.ZERO, shadows: bool = true) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = material
	mi.position = pos
	if not shadows:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


static func sphere(radius: float, segments: int = 32) -> SphereMesh:
	var m := SphereMesh.new()
	m.radius = radius
	m.height = radius * 2.0
	m.radial_segments = segments
	m.rings = maxi(8, segments / 2)
	return m


static func capsule(radius: float, height: float, segments: int = 24) -> CapsuleMesh:
	var m := CapsuleMesh.new()
	m.radius = radius
	m.height = maxf(height, radius * 2.0)
	m.radial_segments = segments
	m.rings = 8
	return m


static func cylinder(top_radius: float, bottom_radius: float, height: float, segments: int = 32) -> CylinderMesh:
	var m := CylinderMesh.new()
	m.top_radius = top_radius
	m.bottom_radius = bottom_radius
	m.height = height
	m.radial_segments = segments
	m.rings = 1
	return m


static func box(size: Vector3) -> BoxMesh:
	var m := BoxMesh.new()
	m.size = size
	return m


static func torus(inner_radius: float, outer_radius: float, segments: int = 48, rings: int = 12) -> TorusMesh:
	var m := TorusMesh.new()
	m.inner_radius = inner_radius
	m.outer_radius = outer_radius
	m.ring_segments = rings
	m.rings = segments
	return m


static func quad(size: Vector2) -> QuadMesh:
	var m := QuadMesh.new()
	m.size = size
	return m
