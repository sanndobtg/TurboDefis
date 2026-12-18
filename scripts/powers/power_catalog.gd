class_name PowerCatalog
extends RefCounted
## Liste des super pouvoirs disponibles.

## Lettres utilisables dans une combinaison (hors déplacement, action et pause).
const ALLOWED_LETTERS := "BCFGHIJKLMNORTUVXY"


static func all() -> Array[SuperPower]:
	var list: Array[SuperPower] = [
		RocketPower.new(), HighJumpPower.new(), QuakePower.new(), FreezePower.new(),
	]
	return list


## Renvoie le pouvoir d'id `id`, ou null s'il est inconnu.
static func find(id: String) -> SuperPower:
	for power in all():
		if power.get_id() == id:
			return power
	return null
