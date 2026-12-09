class_name ModifierCatalog
extends RefCounted
## Liste des modificateurs disponibles.


static func all() -> Array[Modifier]:
	var list: Array[Modifier] = [
		LowGravityModifier.new(), TurboModifier.new(), IceModifier.new(), MirrorModifier.new(),
		FogModifier.new(), WindModifier.new(), NightModifier.new(),
	]
	return list


## Tire `count` modificateurs différents.
static func pick(rng: RandomNumberGenerator, count: int) -> Array[Modifier]:
	var pool := all()
	var out: Array[Modifier] = []
	for i in mini(count, pool.size()):
		var index := rng.randi_range(0, pool.size() - 1)
		out.append(pool[index])
		pool.remove_at(index)
	return out
