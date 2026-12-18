class_name LavaFloorChallenge
extends Challenge
## SURVIS ! « SOL EN FUSION » — Des dalles se transforment en lave.
## Elles clignotent avant de fondre : reste toujours sur une dalle sûre !

enum Tile { SAFE, WARN, LAVA }

const TILE := 2.0
const WARN_TIME := 0.9
const WAVES := [0.2, 1.4, 2.6, 3.8, 5.0]
const COVERAGE := [0.14, 0.27, 0.41, 0.55, 0.66]

var pattern := "random"
var _tiles: Dictionary = {}  # Vector2i -> {state, at, node}
var _wave := 0
var _warn_mat: ShaderMaterial
var _lava_mat: ShaderMaterial


func setup() -> void:
	pattern = ["random", "outside", "sweep", "rings"][rng.randi() % 4]
	var shader: Shader = load("res://shaders/lava.gdshader")
	_warn_mat = ShaderMaterial.new()
	_warn_mat.shader = shader
	_warn_mat.set_shader_parameter("warn", 1.0)
	_lava_mat = ShaderMaterial.new()
	_lava_mat.shader = shader
	_lava_mat.set_shader_parameter("warn", 0.0)
	var limit := int(Arena.RADIUS / TILE) + 1
	for x in range(-limit, limit + 1):
		for z in range(-limit, limit + 1):
			if Vector2(x, z).length() * TILE <= Arena.RADIUS - 1.2:
				_tiles[Vector2i(x, z)] = {"state": Tile.SAFE, "at": 0.0, "node": null}


func get_instruction() -> String:
	return "Le sol fond ! Reste sur les dalles sûres !"


func tick(_delta: float) -> void:
	if _wave < WAVES.size() and elapsed >= float(WAVES[_wave]):
		_melt(float(COVERAGE[_wave]))
		_wave += 1
	for cell in _tiles:
		var tile: Dictionary = _tiles[cell]
		if int(tile["state"]) == Tile.WARN and elapsed >= float(tile["at"]) + WARN_TIME:
			tile["state"] = Tile.LAVA
			(tile["node"] as MeshInstance3D).material_override = _lava_mat
	for p in participants():
		if p.is_ghost or feet_height(p) > 0.25 or not p.is_on_floor():
			continue
		if _state_at(p.global_position) == Tile.LAVA:
			p.knockback(Vector3(rng.randf_range(-1, 1), 0, rng.randf_range(-1, 1)), 2.5, 10.0, 0.3)
			ctx.fx.burst(p.global_position + Vector3(0, 0.3, 0), Palette.ORANGE, 16, 6.0)
			Audio.play_varied("lava")
			if is_pending(p):
				fail(p, "BRÛLÉ !")


func _melt(coverage: float) -> void:
	var total := _tiles.size()
	var hot := 0
	var safe: Array[Vector2i] = []
	for cell in _tiles:
		if int(_tiles[cell]["state"]) == Tile.SAFE:
			safe.append(cell)
		else:
			hot += 1
	var wanted := int(coverage * total) - hot
	if wanted <= 0:
		return
	_order_cells(safe)
	for i in mini(wanted, safe.size()):
		var cell := safe[i]
		var tile: Dictionary = _tiles[cell]
		tile["state"] = Tile.WARN
		tile["at"] = elapsed
		var node := MeshKit.add(self, MeshKit.box(Vector3(TILE - 0.1, 0.06, TILE - 0.1)), _warn_mat, Vector3(cell.x * TILE, Arena.FLOOR_Y + 0.035, cell.y * TILE), false)
		tile["node"] = node
	Audio.play("warning", -6.0)


## Ordre dans lequel les dalles fondent (selon le motif tiré).
func _order_cells(cells: Array[Vector2i]) -> void:
	var angle := rng.randf() * TAU
	var keys := {}
	for cell in cells:
		var noise := rng.randf()
		var key := noise
		match pattern:
			"outside":
				key = -Vector2(cell).length() + noise * 1.5
			"sweep":
				key = Vector2(cell).dot(Vector2(cos(angle), sin(angle))) + noise * 1.2
			"rings":
				key = fposmod(Vector2(cell).length(), 2.0) + noise * 0.8
		keys[cell] = key
	cells.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return float(keys[a]) < float(keys[b]))


func _cell_of(pos: Vector3) -> Vector2i:
	return Vector2i(roundi(pos.x / TILE), roundi(pos.z / TILE))


func _state_at(pos: Vector3) -> int:
	var cell := _cell_of(pos)
	if not _tiles.has(cell):
		return Tile.SAFE
	return int(_tiles[cell]["state"])


func get_bot_goal(p: Player) -> BotGoal:
	# Un bot distrait ne réagit qu'à la lave, pas aux dalles qui clignotent
	var careless := bot_errs(p, 0.4)
	var here := _cell_of(p.global_position)
	var state_here := _state_at(p.global_position)
	var ok_here := state_here == Tile.SAFE or (careless and state_here == Tile.WARN)
	if ok_here and _tiles.has(here):
		return BotGoal.at(Vector3(here.x * TILE, 0, here.y * TILE), 0.4, 0.6)
	# Cherche la dalle sûre la plus proche
	var best := Vector2i.ZERO
	var best_d := INF
	for cell in _tiles:
		var state := int(_tiles[cell]["state"])
		if state == Tile.LAVA or (state == Tile.WARN and not careless):
			continue
		var c: Vector2i = cell
		var d := Vector2(c - here).length()
		if d < best_d:
			best_d = d
			best = c
	if best_d == INF:
		return wander_goal(p)
	return BotGoal.at(Vector3(best.x * TILE, 0, best.y * TILE), 0.4, 1.0)
