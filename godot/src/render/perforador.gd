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


# Trabado en la puerta de la bodega, al hacer fuerza se le separan las placas: cuánto se corre
# cada parte, y detrás de cuáles queda un hueco con la carne a la vista.
const APARTA := [0.0, -0.3, 0.26, -0.26, 0.26, -0.24, 0.24, -0.16, 0.34]
const HUECOS := [1, 3, 5, 7]

static var _malla: ArrayMesh = null

# Un tramo de músculo de una placa a la otra: largo 1 a lo largo de z, radio 1, con las fibras
# tensas y más angosto en el medio. Por dentro arde, como la garganta.
static func malla_de_carne() -> ArrayMesh:
	if _malla != null:
		return _malla
	const VUELTA := 72
	const TRAMOS := 12
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var punto := func(i: int, j: int) -> Array:
		var a := TAU * i / VUELTA
		var z := float(j) / TRAMOS - 0.5
		var medio := 1.0 - 4.0 * z * z                      # 1 en el medio, 0 contra las placas
		var fibra := 0.5 + 0.5 * cos(a * 18.0 + 1.4 * sin(z * 4.0 + a * 3.0))
		var r := 0.95 - 0.1 * medio + 0.035 * fibra
		var hondo := (1.0 - fibra) * (0.35 + 0.65 * medio)
		var c := Color(0.44, 0.09, 0.07).lerp(Color(0.68, 0.17, 0.11), fibra).lerp(Color(1.0, 0.45, 0.16), hondo * 0.72)
		var sol := 0.72 + 0.28 * sin(a)                     # más claro arriba
		c = Color(c.r * sol, c.g * sol, c.b * sol)
		return [Vector3(cos(a) * r, sin(a) * r, z), c.darkened(0.45 * absf(z * 2.0) ** 4)]
	for i in VUELTA:
		for j in TRAMOS:
			var q := [punto.call(i, j), punto.call(i + 1, j), punto.call(i + 1, j + 1), punto.call(i, j + 1)]
			for n in [0, 2, 1, 0, 3, 2]:
				st.set_color(q[n][1])
				st.add_vertex(q[n][0])
	_malla = st.commit()
	return _malla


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
