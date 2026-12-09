class_name ChallengeDeck
extends RefCounted
## « Paquet de cartes » d'épreuves : toutes les épreuves passent une fois
## avant qu'on remélange, et on évite deux épreuves de la même famille d'affilée.

var _rng: RandomNumberGenerator
var _queue: Array[Dictionary] = []
var _forced: Array[String] = []


func _init(rng: RandomNumberGenerator, forced: Array[String] = []) -> void:
	_rng = rng
	_forced.assign(forced)


func draw(alive: int) -> Dictionary:
	_fill(2)
	for i in _queue.size():
		var entry: Dictionary = _queue[i]
		if int(entry.get("min_players", 2)) <= maxi(alive, 2):
			_queue.remove_at(i)
			return entry
	return _queue.pop_front()


## Aperçu des prochaines épreuves (pour la file d'attente du HUD).
func peek(count: int) -> Array[Dictionary]:
	_fill(count + 1)
	var out: Array[Dictionary] = []
	for i in mini(count, _queue.size()):
		out.append(_queue[i])
	return out


func _fill(minimum: int) -> void:
	while _queue.size() < minimum:
		if not _forced.is_empty():
			_queue.append_array(_forced_entries())
			continue
		var bag: Array[Dictionary] = []
		bag.assign(ChallengeCatalog.entries())
		for i in range(bag.size() - 1, 0, -1):
			var j := _rng.randi_range(0, i)
			var tmp: Dictionary = bag[i]
			bag[i] = bag[j]
			bag[j] = tmp
		_spread_families(bag)
		# Évite la même épreuve deux fois de suite au raccord entre deux paquets
		if not _queue.is_empty() and bag.size() > 1 and bag[0]["id"] == _queue.back()["id"]:
			var first: Dictionary = bag.pop_front()
			bag.append(first)
		_queue.append_array(bag)


## Réordonne pour éviter deux épreuves de la même famille à la suite.
func _spread_families(bag: Array[Dictionary]) -> void:
	for i in range(1, bag.size()):
		if int(bag[i]["family"]) != int(bag[i - 1]["family"]):
			continue
		for j in range(i + 1, bag.size()):
			if int(bag[j]["family"]) != int(bag[i - 1]["family"]):
				var tmp: Dictionary = bag[i]
				bag[i] = bag[j]
				bag[j] = tmp
				break


func _forced_entries() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for id in _forced:
		for e in ChallengeCatalog.entries():
			if e["id"] == id:
				out.append(e)
	if out.is_empty():
		_forced.clear()
	return out
