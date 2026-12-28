extends RefCounted
# Los dos modos de los menús. Lo que cambia son las fichas: en oscuro son casi negras con el
# símbolo claro, y la elegida, crema; en claro son blancas con el símbolo oscuro, y la
# elegida, azul. Lo demás es igual en los dos: letra clara y fina sobre un velo oscuro muy
# suave, que es lo que se lee sobre cualquier piso (un velo blanco, o la letra oscura con
# borde, se pierden o ensucian en la nave, que es clara). Los colores se piensan en oscuro;
# de(color, claro) da el que le toca a lo que va DENTRO de una ficha blanca. Lo usan las
# fichas del menú, su riel y el marcador.

const TINTA := Color("ece8df")
const TENUE := Color("9aa2b0")
const VERDE := Color("7ed492")
const AMBAR := Color("ecc65a")
const ROJO := Color("e8604f")
const AZUL := Color("7ea6f0")
const NOCHE := Color("0e1524")

const C_TINTA := Color("182032")
const C_TENUE := Color("5c6679")
const C_VERDE := Color("1d8749")
const C_AMBAR := Color("946800")
const C_ROJO := Color("c2392a")
const C_AZUL := Color("2f62d8")
const C_HOJA := Color("f5f7fb")                 # el blanco de una ficha


static func de(color: Color, claro: bool) -> Color:
	if not claro:
		return color
	for par in [[TINTA, C_TINTA], [Color.WHITE, C_TINTA], [TENUE, C_TENUE], [VERDE, C_VERDE], [AMBAR, C_AMBAR], [ROJO, C_ROJO], [AZUL, C_AZUL]]:
		var o: Color = par[0]
		if absf(o.r - color.r) + absf(o.g - color.g) + absf(o.b - color.b) < 0.02:
			return Color(par[1], color.a)
	return Color(color.r * 0.5, color.g * 0.5, color.b * 0.55, color.a)      # cualquier otro, oscurecido


# El contorno de la letra suelta, fino: apenas la despega del piso.
static func contorno() -> Color:
	return Color(0.02, 0.03, 0.06, 0.8)


# El velo que va detrás de un menú o del marcador, y su sombra.
static func velo(fuerza: float = 1.0) -> Color:
	return Color(0.02, 0.03, 0.06, 0.28 * fuerza)


static func sombra() -> Color:
	return Color(0, 0, 0, 0.28)


# La línea que une las fichas.
static func riel() -> Color:
	return Color(1, 1, 1, 0.34)


# El borde fino de una ficha.
static func filo(claro: bool, a: float = 0.34) -> Color:
	return Color(0.09, 0.13, 0.2, a + 0.06) if claro else Color(1, 1, 1, a)


# El fondo de una ficha sin elegir.
static func ficha(claro: bool) -> Color:
	return Color(C_HOJA, 0.97) if claro else Color(0.047, 0.058, 0.086, 0.95)
