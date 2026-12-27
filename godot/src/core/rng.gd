extends RefCounted
# Generador con semilla (mulberry32). El estado vive en state.rng para que la partida
# entera sea un diccionario plano y se pueda guardar y reproducir. Da exactamente los
# mismos números que src/core/rng.js: las cuentas de 32 bits sin signo se hacen sobre
# enteros de 64 bits, recortando con una máscara.

const MASK := 0xFFFFFFFF


# Math.imul: los 32 bits bajos del producto. Se multiplica por mitades de 16 bits para
# que ningún paso intermedio pase de 2^48.
static func _imul(a: int, b: int) -> int:
	var al := a & 0xFFFF
	var ah := (a >> 16) & 0xFFFF
	return (al * b + (((ah * (b & 0xFFFF)) & 0xFFFF) << 16)) & MASK


static func next_random(state: Dictionary) -> float:
	var t: int = (int(state.rng) + 0x6D2B79F5) & MASK
	state.rng = t
	t = _imul(t ^ (t >> 15), t | 1)
	t ^= (t + _imul(t ^ (t >> 7), t | 61)) & MASK
	return float((t ^ (t >> 14)) & MASK) / 4294967296.0
