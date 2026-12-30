extends RefCounted
# El cuerpo del perforador mayor: uno solo, el mismo en «La última cosecha», en el túnel y en
# la antesala de la bodega. Son la cabeza, siete anillos y la cola, ensartados: acá está cuánto
# mide cada parte y a qué distancia va de la cabeza. Cómo se dobla en cada lugar lo decide
# quien lo dibuja (huerta.gd y tunel.gd).

const ESCALA := 0.98
const RADIO := 1.274                         # el de la cabeza y los primeros anillos, en casillas
const HUNDIDO := 0.2                         # lo que se clava en el piso, de puro pesado
const PUNTA := 2.25                          # lo que asoman las mandíbulas por delante del eje de la cabeza
const LARGO := 9.75                          # del eje de la cabeza a la punta de la cola

# [qué pieza es, cuánto más chica que la cabeza, a qué distancia va de ella]
const PARTES := [["mayor", 1.0, 0.0],
	["anilloMayor", 1.0, 1.18], ["anilloMayor", 1.0, 2.32], ["anilloMayor", 0.98, 3.45], ["anilloMayor", 0.93, 4.54],
	["anilloMayor", 0.86, 5.56], ["anilloMayor", 0.77, 6.49], ["anilloMayor", 0.67, 7.31], ["colaMayor", 0.6, 7.97]]


static func grueso(i: int) -> float:
	return PARTES[i][1] * ESCALA


static func radio(i: int) -> float:
	return PARTES[i][1] * RADIO


static func atras(i: int) -> float:
	return PARTES[i][2]


# A qué altura va el eje de la parte i cuando está apoyada en el piso.
static func alto(i: int) -> float:
	return maxf(0.3, radio(i) - HUNDIDO)


# Hacia dónde va el lomo de una parte que mira hacia adelante; antes es hacia dónde iba: vale
# mientras sube o baja a pique, que es cuando no se sabe.
static func lomo(adelante: Vector3, antes: Vector3) -> Vector3:
	var l := Vector3.UP - adelante * adelante.y
	if l.length() < 0.35:
		l = l * 0.4 + (antes - adelante * antes.dot(adelante))
	return l.normalized() if l.length() > 0.001 else Vector3.BACK
