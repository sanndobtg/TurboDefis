class_name DuoChallenge
extends Challenge
## COOPÈRE ! « DUO OBLIGATOIRE » — Exactement deux joueurs par plateforme.
## Seul ou à trois : c'est raté ! Alliance temporaire… mais un seul vainqueur à la fin.

const PAD_RADIUS := 1.35

var pads: Array[Pad] = []
var _final: Dictionary = {}  # Pad -> Array[Player]


func setup() -> void:
	var count := maxi(1, participants().size() / 2)
	for pos in random_points(count, 4.0, 1.5, Arena.RADIUS - 2.3):
		var pad := spawn_pad(pos, PAD_RADIUS, Color("#eef3fa"))
		pad.set_text("0/2", Palette.NAVY)
		pads.append(pad)


func get_instruction() -> String:
	return "Formez des duos : exactement 2 joueurs par plateforme !"


func tick(_delta: float) -> void:
	for pad in pads:
		var count := _occupants(pad).size()
		pad.set_text("%d/2" % count, Palette.NAVY)
		match count:
			0:
				pad.set_color(Color("#eef3fa"))
				pad.set_glow(0.1)
			1:
				pad.set_color(Palette.ORANGE)
				pad.set_glow(0.4)
			2:
				pad.set_color(Palette.GREEN)
				pad.set_glow(0.9)
			_:
				pad.set_color(Palette.CORAL)
				pad.set_glow(0.9)


func finish() -> void:
	super()
	_final.clear()
	for pad in pads:
		_final[pad] = _occupants(pad)


func evaluate(p: Player) -> bool:
	for pad in pads:
		var group: Array = _final.get(pad, [])
		if group.has(p):
			return group.size() == 2
	return false


func fail_reason(p: Player) -> String:
	for pad in pads:
		var group: Array = _final.get(pad, [])
		if group.has(p):
			return "SEUL !" if group.size() < 2 else "TROP NOMBREUX !"
	return "SANS DUO !"


func _occupants(pad: Pad) -> Array[Player]:
	var list: Array[Player] = []
	for p in participants():
		if not p.is_ghost and pad.contains(p.global_position):
			list.append(p)
	return list


func get_bot_goal(p: Player) -> BotGoal:
	var best: Pad = null
	var best_score := INF
	for pad in pads:
		var group := _occupants(pad)
		var others := group.size() - (1 if group.has(p) else 0)
		if others >= 2:
			continue
		var d := Challenge.flat_distance(pad.global_position, p.global_position)
		# Une plateforme avec déjà 1 joueur est la meilleure option
		var score := d - (6.0 if others == 1 else 0.0)
		if group.has(p) and others == 1:
			score -= 20.0
		if score < best_score:
			best_score = score
			best = pad
	if best == null:
		return wander_goal(p)
	return BotGoal.at(best.global_position, 0.45, 1.0)
