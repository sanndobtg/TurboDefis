class_name Shapes
extends RefCounted
## Formes géométriques partagées entre l'interface 2D et les objets 3D.
## Une seule définition (des points 2D) sert à dessiner l'icône dans le HUD
## et à fabriquer le symbole en relief posé sur les plateformes.

const ALL := ["circle", "triangle", "square", "diamond", "star", "star6", "hexagon", "octagon", "cross", "heart"]

## Paires de formes proches, utilisées pour l'épreuve « Trouve l'intrus ».
const SIMILAR_PAIRS := [
	["circle", "octagon"], ["square", "diamond"], ["star", "star6"],
	["hexagon", "octagon"], ["triangle", "diamond"], ["cross", "star6"],
]


## Points du contour (repère écran : y vers le bas, la forme « pointe » vers le haut).
static func points(id: String, radius: float = 1.0, rotation: float = 0.0) -> PackedVector2Array:
	var pts := PackedVector2Array()
	match id:
		"circle":
			pts = _regular(40, radius, 0.0)
		"triangle":
			pts = _regular(3, radius * 1.15, -PI / 2.0)
		"square":
			pts = _regular(4, radius * 1.08, PI / 4.0)
		"diamond":
			pts = _regular(4, radius * 1.15, -PI / 2.0)
		"hexagon":
			pts = _regular(6, radius, 0.0)
		"octagon":
			pts = _regular(8, radius, PI / 8.0)
		"star":
			pts = _star(5, radius * 1.18, radius * 0.5)
		"star6":
			pts = _star(6, radius * 1.1, radius * 0.6)
		"cross":
			pts = _cross(radius)
		"heart":
			pts = _heart(radius)
		_:
			pts = _regular(40, radius, 0.0)
	if rotation != 0.0:
		for i in pts.size():
			pts[i] = pts[i].rotated(rotation)
	return pts


## Mesh 3D en relief (prisme) posé dans le plan XZ, face visible vers le haut.
static func make_mesh(id: String, radius: float, depth: float, rotation: float = 0.0) -> ArrayMesh:
	var pts := points(id, radius, rotation)
	var indices := Geometry2D.triangulate_polygon(pts)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Face du dessus
	for i in indices:
		var p: Vector2 = pts[i]
		st.set_normal(Vector3.UP)
		st.add_vertex(Vector3(p.x, depth, p.y))
	# Côtés
	var count := pts.size()
	for i in count:
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[(i + 1) % count]
		var mid := (a + b) * 0.5
		var edge := b - a
		var normal := Vector3(edge.y, 0.0, -edge.x).normalized()
		if normal.dot(Vector3(mid.x, 0.0, mid.y)) < 0.0:
			normal = -normal
		var a0 := Vector3(a.x, 0.0, a.y)
		var b0 := Vector3(b.x, 0.0, b.y)
		var a1 := Vector3(a.x, depth, a.y)
		var b1 := Vector3(b.x, depth, b.y)
		for v in [a0, b0, b1, a0, b1, a1]:
			st.set_normal(normal)
			st.add_vertex(v)
	return st.commit()


static func _regular(sides: int, radius: float, start: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in sides:
		var angle := start + TAU * float(i) / float(sides)
		pts.append(Vector2(cos(angle), sin(angle)) * radius)
	return pts


static func _star(branches: int, outer: float, inner: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in branches * 2:
		var angle := -PI / 2.0 + PI * float(i) / float(branches)
		var r := outer if i % 2 == 0 else inner
		pts.append(Vector2(cos(angle), sin(angle)) * r)
	return pts


static func _cross(radius: float) -> PackedVector2Array:
	var r := radius
	var w := radius * 0.36
	return PackedVector2Array([
		Vector2(-w, -r), Vector2(w, -r), Vector2(w, -w), Vector2(r, -w),
		Vector2(r, w), Vector2(w, w), Vector2(w, r), Vector2(-w, r),
		Vector2(-w, w), Vector2(-r, w), Vector2(-r, -w), Vector2(-w, -w),
	])


static func _heart(radius: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var steps := 40
	for i in steps:
		var t := TAU * float(i) / float(steps)
		var x := 16.0 * pow(sin(t), 3.0)
		var y := -(13.0 * cos(t) - 5.0 * cos(2.0 * t) - 2.0 * cos(3.0 * t) - cos(4.0 * t))
		pts.append(Vector2(x, y + 1.5) * (radius / 16.0))
	return pts
