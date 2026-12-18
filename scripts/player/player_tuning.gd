class_name PlayerTuning
extends RefCounted
## Multiplicateurs appliqués aux déplacements d'un joueur.
## Les modificateurs (Turbo, Patinoire, Gravité lunaire…) ne touchent qu'à
## ces valeurs : le code du joueur n'a pas besoin de les connaître.

var speed_mult := 1.0
var accel_mult := 1.0
var gravity_mult := 1.0
var jump_mult := 1.0
var dash_mult := 1.0
var invert := false
var wind := Vector3.ZERO


func reset() -> void:
	speed_mult = 1.0
	accel_mult = 1.0
	gravity_mult = 1.0
	jump_mult = 1.0
	dash_mult = 1.0
	invert = false
	wind = Vector3.ZERO
