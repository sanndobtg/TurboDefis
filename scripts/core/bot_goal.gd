class_name BotGoal
extends RefCounted
## Ce qu'une épreuve demande à un bot de faire « maintenant ».
## L'IA (BotController) se charge ensuite de le traduire en commandes,
## avec un temps de réaction et des imprécisions selon son niveau.

var has_target := false
var target := Vector3.ZERO
var stop_radius := 0.5
var speed := 1.0
var jump := false
var no_jump := false
var action := false


static func at(pos: Vector3, stop: float = 0.5, spd: float = 1.0) -> BotGoal:
	var g := BotGoal.new()
	g.has_target = true
	g.target = pos
	g.stop_radius = stop
	g.speed = spd
	return g


static func idle() -> BotGoal:
	return BotGoal.new()
