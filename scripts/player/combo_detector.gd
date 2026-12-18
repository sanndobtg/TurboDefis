class_name ComboDetector
extends RefCounted
## Mémorise les dernières lettres tapées et détecte une combinaison complétée.
## Le temps est injecté pour rester testable.

const MAX_GAP := 0.6
const MAX_LENGTH := 4

var _letters: Array[String] = []
var _last_time := 0.0


## Ajoute une lettre tapée à l'instant `now` (secondes).
## Si l'écart avec la lettre précédente dépasse MAX_GAP, la saisie repart de zéro.
func push(letter: String, now: float) -> void:
	if not _letters.is_empty() and now - _last_time > MAX_GAP:
		_letters.clear()
	_letters.append(letter)
	if _letters.size() > MAX_LENGTH:
		_letters.pop_front()
	_last_time = now


## Vrai si les lettres mémorisées se terminent par `combo`.
func completed(combo: String) -> bool:
	if combo.is_empty() or combo.length() > _letters.size():
		return false
	return "".join(_letters).ends_with(combo)


## Vide le tampon.
func clear() -> void:
	_letters.clear()
