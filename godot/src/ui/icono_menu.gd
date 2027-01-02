extends RefCounted
# Los símbolos de las entradas de menú: dibujos de línea, en un cuadro de -1 a 1 como los
# de las armas (ver arma.gd), así salen nítidos a cualquier tamaño.

const Arma = preload("res://src/ui/arma.gd")

# El símbolo de cada entrada, por su id. Lo que no está acá no lleva ninguno.
const DE := {
	"attack": "espada", "heal": "cruz", "open": "puerta", "lever": "palanca", "seal": "chapa",
	"escape": "salida", "wait": "reloj", "cancel": "volver",
	"end": "fin", "danger": "peligro", "goal": "bandera", "rotate": "girar", "speed": "rapido", "prisa": "garras",
	"sound": "sonido", "theme": "luna", "help": "ayuda", "restart": "reiniciar",
	"adre": "jeringa", "supply": "caja", "title": "casa", "pad": "mando", "burb": "burbuja", "cebo": "senuelo",
	"consola": "consola", "puerta": "compuerta", "cargar": "caja", "soltar": "dejar", "pasar": "pasar", "tomar": "tomar",
	"despertar": "cuna", "traer": "gancho", "bomba": "bomba", "calefaccion": "calefaccion", "palanca": "palanca",
	"charla": "charla", "registrar": "terminal", "cosechar": "hoja", "quemar": "llama", "espuma": "espuma", "recargar": "recarga", "recoger": "gancho", "manejar": "carro",
	"elegir": "gente", "timon": "timon", "boveda": "boveda", "hablar": "charla", "quitar": "tarjeta", "rematar": "peligro",
	"rumbo_izq": "cae_izq", "rumbo_der": "cae_der", "aguantar": "firme", "soltar_timon": "suelta", "tomar_timon": "timon", "soltarse": "suelta",
	"compuerta": "compuerta", "empujar": "empujar", "soldar": "agarradera", "reparar": "agarradera", "plantar": "defensa", "bajar": "escala_baja", "subir": "escala_sube",
	"mirar_placa": "ojo", "mirar_carga": "ojo", "mirar_rumbo": "ojo", "mirar_enjambre": "ojo", "mirar_baliza": "baliza"}


# Dibuja el símbolo en ci, centrado en c, dentro de un cuadro de lado 2r.
static func dibujar(ci: CanvasItem, icono: String, c: Vector2, r: float, color: Color) -> void:
	var w := maxf(1.5, r * 0.19)
	match icono:
		"":
			pass
		"cruz":
			Arma._linea(ci, c, r, [[0, -0.72], [0, 0.72]], color, w * 1.25)
			Arma._linea(ci, c, r, [[-0.72, 0], [0.72, 0]], color, w * 1.25)
		"jeringa":                                          # en diagonal: émbolo arriba, aguja abajo
			Arma._linea(ci, c, r, [[0.34, -0.74], [0.74, -0.34]], color, w)
			Arma._linea(ci, c, r, [[0.54, -0.54], [0.3, -0.3]], color, w)
			Arma._linea(ci, c, r, [[0.06, -0.54], [0.54, -0.06], [-0.06, 0.54], [-0.54, 0.06], [0.06, -0.54]], color, w)
			Arma._linea(ci, c, r, [[-0.3, 0.3], [-0.84, 0.84]], color, w)
		"burbuja":                                          # la burbuja láser: un campo con alguien adentro
			ci.draw_arc(c, r * 0.84, 0, TAU, 40, color, w, true)
			ci.draw_arc(c, r * 0.52, -2.5, -1.0, 12, color, w * 0.8, true)
			ci.draw_circle(c + Vector2(0, r * 0.14), r * 0.2, color)
		"senuelo":                                          # el señuelo: tres flechas que se cierran sobre un punto
			ci.draw_circle(c, r * 0.2, color)
			for a in [-PI / 2, PI / 6, 5 * PI / 6]:
				var d := Vector2(cos(a), sin(a))
				var n := Vector2(-d.y, d.x)
				ci.draw_line(c + d * r * 0.9, c + d * r * 0.42, color, w, true)
				ci.draw_line(c + d * r * 0.42, c + d * r * 0.62 + n * r * 0.2, color, w, true)
				ci.draw_line(c + d * r * 0.42, c + d * r * 0.62 - n * r * 0.2, color, w, true)
		"espuma":                                           # la espuma de sellado: burbujas pegadas unas a otras
			for b in [[-0.42, 0.3, 0.42], [0.36, 0.36, 0.38], [0.0, -0.3, 0.44]]:
				ci.draw_arc(c + Vector2(b[0], b[1]) * r, r * b[2], 0, TAU, 28, color, w, true)
		"recarga":                                          # la mochila que se llena: la espuma que entra, y el envase
			for b in [[-0.2, -0.66, 0.2], [0.24, -0.5, 0.16]]:
				ci.draw_arc(c + Vector2(b[0], b[1]) * r, r * b[2], 0, TAU, 20, color, w * 0.9, true)
			Arma._linea(ci, c, r, [[-0.62, -0.3], [-0.62, 0.8], [0.62, 0.8], [0.62, -0.3]], color, w)
			Arma._linea(ci, c, r, [[0, -0.14], [0, 0.5]], color, w)
			Arma._linea(ci, c, r, [[-0.28, 0.22], [0, 0.5], [0.28, 0.22]], color, w)
		"carro":                                            # el carro, de costado, con sus dos ruedas
			Arma._linea(ci, c, r, [[-0.86, -0.3], [-0.86, 0.3], [0.86, 0.3], [0.86, -0.1], [0.42, -0.1], [0.42, -0.3], [-0.86, -0.3]], color, w)
			for x in [-0.46, 0.46]:
				ci.draw_circle(c + Vector2(x, 0.56) * r, r * 0.24, color)
		"columna":                                          # una columna entre el piso y el techo
			Arma._linea(ci, c, r, [[-0.62, -0.78], [0.62, -0.78]], color, w * 1.2)
			Arma._linea(ci, c, r, [[-0.62, 0.78], [0.62, 0.78]], color, w * 1.2)
			Arma._linea(ci, c, r, [[-0.28, -0.7], [-0.28, 0.7]], color, w)
			Arma._linea(ci, c, r, [[0.28, -0.7], [0.28, 0.7]], color, w)
		"caja":                                             # una caja de suministros, con su cruz
			Arma._linea(ci, c, r, [[-0.82, -0.5], [0.82, -0.5], [0.82, 0.74], [-0.82, 0.74], [-0.82, -0.5]], color, w)
			Arma._linea(ci, c, r, [[-0.36, -0.5], [-0.36, -0.82], [0.36, -0.82], [0.36, -0.5]], color, w)
			Arma._linea(ci, c, r, [[0, -0.2], [0, 0.44]], color, w)
			Arma._linea(ci, c, r, [[-0.32, 0.12], [0.32, 0.12]], color, w)
		"hoja":                                             # una hoja con su nervio: lo que se cosecha
			Arma._linea(ci, c, r, [[-0.62, 0.62], [-0.7, 0.0], [-0.36, -0.5], [0.2, -0.78], [0.8, -0.8], [0.78, -0.2], [0.5, 0.36], [0.0, 0.7], [-0.62, 0.62]], color, w)
			Arma._linea(ci, c, r, [[-0.88, 0.88], [0.3, -0.3]], color, w)
		"llama":                                            # el fuego del soplete
			Arma._linea(ci, c, r, [[0.02, -0.92], [0.4, -0.36], [0.64, 0.1], [0.56, 0.56], [0.2, 0.86], [-0.2, 0.86], [-0.56, 0.56], [-0.62, 0.08], [-0.34, -0.3], [-0.2, -0.02], [0.02, -0.92]], color, w)
			Arma._linea(ci, c, r, [[0.02, 0.2], [0.24, 0.5], [0.0, 0.72], [-0.22, 0.5], [0.02, 0.2]], color, w * 0.8)
		"consola":                                          # la consola de compuertas: una pantalla con el plano
			Arma._linea(ci, c, r, [[-0.86, -0.78], [0.86, -0.78], [0.86, 0.36], [-0.86, 0.36], [-0.86, -0.78]], color, w)
			Arma._linea(ci, c, r, [[-0.4, 0.82], [0.4, 0.82]], color, w)
			Arma._linea(ci, c, r, [[0, 0.36], [0, 0.82]], color, w)
			Arma._linea(ci, c, r, [[-0.44, -0.44], [0.44, -0.44], [0.44, 0.04], [-0.44, 0.04], [-0.44, -0.44]], color, w * 0.8)
		"compuerta":                                        # dos hojas que se juntan en el medio
			Arma._linea(ci, c, r, [[-0.86, -0.8], [-0.86, 0.8]], color, w)
			Arma._linea(ci, c, r, [[0.86, -0.8], [0.86, 0.8]], color, w)
			Arma._linea(ci, c, r, [[-0.86, -0.8], [0.86, -0.8]], color, w)
			Arma._linea(ci, c, r, [[0, -0.8], [0, 0.8]], color, w)
			Arma._linea(ci, c, r, [[-0.58, 0], [-0.2, 0]], color, w)
			Arma._linea(ci, c, r, [[0.2, 0], [0.58, 0]], color, w)
		"dejar":                                            # la caja, apoyada: una flecha que baja a la mesa
			Arma._linea(ci, c, r, [[-0.9, 0.82], [0.9, 0.82]], color, w)
			Arma._linea(ci, c, r, [[-0.5, 0.2], [0.5, 0.2], [0.5, 0.82], [-0.5, 0.82], [-0.5, 0.2]], color, w)
			Arma._linea(ci, c, r, [[0, -0.9], [0, -0.16]], color, w)
			Arma._linea(ci, c, r, [[-0.3, -0.44], [0, -0.14], [0.3, -0.44]], color, w)
		"pasar":                                            # la caja, de una mano a otra
			Arma._linea(ci, c, r, [[-0.9, -0.34], [-0.22, -0.34], [-0.22, 0.34], [-0.9, 0.34], [-0.9, -0.34]], color, w)
			Arma._linea(ci, c, r, [[0.02, 0], [0.9, 0]], color, w)
			Arma._linea(ci, c, r, [[0.5, -0.4], [0.9, 0], [0.5, 0.4]], color, w)
		"tomar":                                            # la caja, que viene a la mano
			Arma._linea(ci, c, r, [[0.9, -0.34], [0.22, -0.34], [0.22, 0.34], [0.9, 0.34], [0.9, -0.34]], color, w)
			Arma._linea(ci, c, r, [[-0.02, 0], [-0.9, 0]], color, w)
			Arma._linea(ci, c, r, [[-0.5, -0.4], [-0.9, 0], [-0.5, 0.4]], color, w)
		"charla":                                           # un globo de diálogo
			Arma._linea(ci, c, r, [[-0.84, -0.72], [0.84, -0.72], [0.84, 0.3], [-0.1, 0.3], [-0.52, 0.8], [-0.46, 0.3], [-0.84, 0.3], [-0.84, -0.72]], color, w)
			Arma._linea(ci, c, r, [[-0.46, -0.36], [0.46, -0.36]], color, w * 0.8)
			Arma._linea(ci, c, r, [[-0.46, -0.04], [0.16, -0.04]], color, w * 0.8)
		"terminal":                                         # una tarjeta que entra en la ranura
			Arma._linea(ci, c, r, [[-0.86, 0.36], [0.86, 0.36], [0.86, 0.84], [-0.86, 0.84], [-0.86, 0.36]], color, w)
			Arma._linea(ci, c, r, [[-0.44, 0.36], [-0.44, -0.84], [0.44, -0.84], [0.44, 0.36]], color, w)
			Arma._linea(ci, c, r, [[-0.2, -0.5], [0.2, -0.5]], color, w * 0.8)
			Arma._linea(ci, c, r, [[-0.2, -0.2], [0.2, -0.2]], color, w * 0.8)
		"casa":                                             # la pantalla de título
			Arma._linea(ci, c, r, [[-0.9, -0.02], [0, -0.84], [0.9, -0.02]], color, w)
			Arma._linea(ci, c, r, [[-0.62, -0.2], [-0.62, 0.8], [0.62, 0.8], [0.62, -0.2]], color, w)
			Arma._linea(ci, c, r, [[-0.18, 0.8], [-0.18, 0.26], [0.18, 0.26], [0.18, 0.8]], color, w)
		"puerta":
			Arma._linea(ci, c, r, [[-0.56, 0.86], [-0.56, -0.86], [0.56, -0.86], [0.56, 0.86]], color, w)
			Arma._linea(ci, c, r, [[-0.9, 0.86], [0.9, 0.86]], color, w)
			ci.draw_circle(c + Vector2(0.22, 0.06) * r, w * 0.75, color)
		"chapa":                                            # la placa que tapa una abertura, con sus cuatro remaches
			Arma._linea(ci, c, r, [[-0.8, -0.8], [0.8, -0.8], [0.8, 0.8], [-0.8, 0.8], [-0.8, -0.8]], color, w)
			for e in [[-1, -1], [1, -1], [1, 1], [-1, 1]]:
				ci.draw_circle(c + Vector2(e[0], e[1]) * r * 0.36, w * 0.62, color)
		"palanca":
			Arma._linea(ci, c, r, [[-0.8, 0.8], [0.8, 0.8]], color, w)
			Arma._linea(ci, c, r, [[-0.1, 0.8], [0.42, -0.5]], color, w)
			ci.draw_circle(c + Vector2(0.5, -0.64) * r, w * 1.5, color)
		"salida":
			Arma._linea(ci, c, r, [[-0.06, -0.86], [-0.84, -0.86], [-0.84, 0.86], [-0.06, 0.86]], color, w)
			Arma._linea(ci, c, r, [[-0.3, 0], [0.9, 0]], color, w)
			Arma._linea(ci, c, r, [[0.46, -0.44], [0.9, 0], [0.46, 0.44]], color, w)
		"reloj":
			ci.draw_arc(c, r * 0.84, 0, TAU, 40, color, w, true)
			Arma._linea(ci, c, r, [[0, -0.46], [0, 0], [0.34, 0.2]], color, w)
		"volver":
			Arma._linea(ci, c, r, [[0.8, 0], [-0.76, 0]], color, w)
			Arma._linea(ci, c, r, [[-0.2, -0.56], [-0.76, 0], [-0.2, 0.56]], color, w)
		"fin":
			Arma._linea(ci, c, r, [[-0.76, 0.06], [-0.26, 0.56], [0.78, -0.5]], color, w * 1.2)
		"peligro":
			Arma._linea(ci, c, r, [[0, -0.8], [0.88, 0.72], [-0.88, 0.72], [0, -0.8]], color, w)
			Arma._linea(ci, c, r, [[0, -0.26], [0, 0.2]], color, w)
			ci.draw_circle(c + Vector2(0, 0.46) * r, w * 0.6, color)
		"bandera":
			Arma._linea(ci, c, r, [[-0.56, 0.9], [-0.56, -0.86]], color, w)
			Arma._linea(ci, c, r, [[-0.56, -0.8], [0.78, -0.42], [-0.56, 0.02]], color, w)
		"girar":                                            # una media vuelta con dos puntas, sobre su eje
			var o := c + Vector2(0, 0.2) * r
			ci.draw_arc(o, r * 0.78, deg_to_rad(200), deg_to_rad(340), 24, color, w, true)
			for lado in [-1.0, 1.0]:
				var p: Vector2 = o + Vector2(lado * 0.733, -0.267) * r
				Arma._linea(ci, Vector2.ZERO, 1.0, [[p.x + lado * 0.15 * r, p.y - 0.42 * r], [p.x, p.y], [p.x - lado * 0.39 * r, p.y - 0.22 * r]], color, w)
			ci.draw_circle(o + Vector2(0, 0.34) * r, w * 0.9, color)
		"rapido":
			Arma._linea(ci, c, r, [[-0.78, -0.56], [-0.14, 0], [-0.78, 0.56]], color, w)
			Arma._linea(ci, c, r, [[0.06, -0.56], [0.7, 0], [0.06, 0.56]], color, w)
		"sonido":
			Arma._forma(ci, c, r, [[-0.86, -0.26], [-0.46, -0.26], [0.0, -0.66], [0.0, 0.66], [-0.46, 0.26], [-0.86, 0.26]], color)
			ci.draw_arc(c + Vector2(0.06, 0) * r, r * 0.46, deg_to_rad(-48), deg_to_rad(48), 14, color, w * 0.9, true)
			ci.draw_arc(c + Vector2(0.06, 0) * r, r * 0.82, deg_to_rad(-42), deg_to_rad(42), 16, color, w * 0.9, true)
		"ayuda":
			ci.draw_arc(c, r * 0.86, 0, TAU, 40, color, w, true)
			ci.draw_arc(c + Vector2(0, -0.2) * r, r * 0.26, deg_to_rad(-180), deg_to_rad(70), 14, color, w, true)
			Arma._linea(ci, c, r, [[0.09, 0.05], [0, 0.2]], color, w)
			ci.draw_circle(c + Vector2(0, 0.5) * r, w * 0.62, color)
		"viento":                                           # tres ráfagas que se enrulan en la punta
			Arma._linea(ci, c, r, [[-0.92, -0.36], [0.2, -0.36]], color, w)
			ci.draw_arc(c + Vector2(0.2, -0.62) * r, r * 0.26, deg_to_rad(90), deg_to_rad(-150), 12, color, w, true)
			Arma._linea(ci, c, r, [[-0.92, 0.1], [0.56, 0.1]], color, w)
			ci.draw_arc(c + Vector2(0.56, -0.2) * r, r * 0.3, deg_to_rad(90), deg_to_rad(-150), 12, color, w, true)
			Arma._linea(ci, c, r, [[-0.92, 0.54], [0.08, 0.54]], color, w)
			ci.draw_arc(c + Vector2(0.08, 0.76) * r, r * 0.22, deg_to_rad(-90), deg_to_rad(150), 12, color, w, true)
		"sol":
			ci.draw_arc(c, r * 0.36, 0, TAU, 24, color, w, true)
			for i in 8:
				var a := TAU * i / 8.0
				var d := Vector2(cos(a), sin(a))
				ci.draw_line(c + d * r * 0.64, c + d * r * 0.92, color, w, true)
		"luna":                                             # una media luna llena
			Arma._forma(ci, c, r, Arma._arco(55, 305, -0.06, 0.0, 0.82, 0.82, 16) + Arma._arco(277.7, 82.3, 0.32, 0.0, 0.676, 0.676, 14), color)
		"reiniciar":                                        # una vuelta entera que vuelve al principio
			ci.draw_arc(c, r * 0.74, deg_to_rad(120), deg_to_rad(400), 32, color, w, true)
			var q := c + Vector2(cos(deg_to_rad(120)), sin(deg_to_rad(120))) * r * 0.74
			Arma._linea(ci, Vector2.ZERO, 1.0, [[q.x - r * 0.17, q.y - r * 0.47], [q.x, q.y], [q.x - r * 0.49, q.y + r * 0.09]], color, w)
		"cuna":                                             # la cuna con su tapa levantada, y alguien adentro
			Arma._linea(ci, c, r, [[-0.82, 0.1], [-0.82, 0.66], [0.82, 0.66], [0.82, 0.1]], color, w)
			Arma._linea(ci, c, r, [[-0.82, 0.1], [0.5, -0.72]], color, w)
			ci.draw_circle(c + Vector2(-0.36, 0.3) * r, w * 1.1, color)
			Arma._linea(ci, c, r, [[-0.06, 0.36], [0.5, 0.36]], color, w * 1.3)
		"bomba":                                            # tres barras atadas, con su detonador y la chispa
			Arma._linea(ci, c, r, [[-0.78, -0.06], [0.78, -0.06], [0.78, 0.8], [-0.78, 0.8], [-0.78, -0.06]], color, w)
			for x in [-0.26, 0.26]:
				Arma._linea(ci, c, r, [[x, -0.06], [x, 0.8]], color, w * 0.8)
			Arma._linea(ci, c, r, [[0.0, -0.06], [0.0, -0.34], [0.28, -0.5]], color, w)
			for i in 5:
				var d := Vector2.from_angle(-PI / 2 - 0.9 + i * 0.62)
				ci.draw_line(c + Vector2(0.42, -0.62) * r + d * r * 0.12, c + Vector2(0.42, -0.62) * r + d * r * 0.34, color, w * 0.8, true)
		"calefaccion":                                      # un radiador, y el calor que sube
			for i in 4:
				Arma._linea(ci, c, r, [[-0.66 + i * 0.44, 0.02], [-0.66 + i * 0.44, 0.78]], color, w * 1.5)
			Arma._linea(ci, c, r, [[-0.84, 0.14], [0.84, 0.14]], color, w * 0.8)
			Arma._linea(ci, c, r, [[-0.84, 0.66], [0.84, 0.66]], color, w * 0.8)
			for i in 3:
				var x := -0.44 + i * 0.44
				Arma._linea(ci, c, r, [[x, -0.24], [x + 0.13, -0.38], [x - 0.05, -0.56], [x + 0.08, -0.74], [x, -0.86]], color, w * 0.8)
		"mando":                                            # un mando, con su cruceta y sus botones
			Arma._linea(ci, c, r, [[-0.5, -0.46], [0.5, -0.46], [0.8, -0.2], [0.92, 0.42], [0.7, 0.6], [0.4, 0.24], [-0.4, 0.24], [-0.7, 0.6], [-0.92, 0.42], [-0.8, -0.2], [-0.5, -0.46]], color, w)
			Arma._linea(ci, c, r, [[-0.42, -0.3], [-0.42, 0.06]], color, w * 0.8)
			Arma._linea(ci, c, r, [[-0.6, -0.12], [-0.24, -0.12]], color, w * 0.8)
			ci.draw_circle(c + Vector2(0.32, -0.02) * r, w * 0.6, color)
			ci.draw_circle(c + Vector2(0.54, -0.22) * r, w * 0.6, color)
		"gente":                                            # tres bustos: quiénes van
			for p in [[-0.56, 0.0, 0.2], [0.56, 0.0, 0.2], [0.0, -0.3, 0.27]]:
				ci.draw_circle(c + Vector2(p[0], p[1]) * r, r * p[2], color)
			for p in [[-0.56, 0.66, 0.34], [0.56, 0.66, 0.34]]:
				ci.draw_arc(c + Vector2(p[0], p[1]) * r, r * p[2], PI * (1.0 if p[0] < 0 else 1.25), PI * (1.75 if p[0] < 0 else 2.0), 14, color, w, true)
			ci.draw_arc(c + Vector2(0, 0.62) * r, r * 0.46, PI, TAU, 18, color, w * 1.1, true)
		"timon":                                            # la rueda, con sus cabillas
			ci.draw_arc(c, r * 0.5, 0, TAU, 32, color, w, true)
			for i in 8:
				var q := Vector2.from_angle(i * TAU / 8.0)
				ci.draw_line(c + q * r * (0.14 if i % 2 == 0 else 0.5), c + q * r * 0.88, color, w * 0.9, true)
		"cae_izq", "cae_der":                               # la nave que gira, y hacia dónde cae todo
			var l := -1.0 if icono == "cae_izq" else 1.0
			ci.draw_arc(c + Vector2(0, 0.24) * r, r * 0.72, -PI * 0.5 - 1.15, -PI * 0.5 + 1.15, 22, color, w, true)
			var punta := c + Vector2(0, 0.24) * r + Vector2(l * sin(1.15), -cos(1.15)) * r * 0.72
			Arma._linea(ci, c, r, [[(punta.x - c.x) / r - l * 0.42, (punta.y - c.y) / r - 0.06], [(punta.x - c.x) / r, (punta.y - c.y) / r], [(punta.x - c.x) / r + l * 0.06, (punta.y - c.y) / r - 0.42]], color, w)
			Arma._linea(ci, c, r, [[-0.3, 0.16], [0.3, 0.16], [0.3, 0.72], [-0.3, 0.72], [-0.3, 0.16]], color, w)
		"giro":                                             # una vuelta entera, con su punta
			ci.draw_arc(c, r * 0.72, -PI * 0.5, PI * 1.12, 30, color, w, true)
			Arma._linea(ci, c, r, [[-0.36, -1.0], [0.0, -0.72], [-0.34, -0.38]], color, w)
		"firme":                                            # algo quieto entre dos paredes que aprietan
			Arma._linea(ci, c, r, [[-0.9, -0.7], [-0.9, 0.7]], color, w)
			Arma._linea(ci, c, r, [[0.9, -0.7], [0.9, 0.7]], color, w)
			Arma._linea(ci, c, r, [[-0.66, 0], [-0.3, 0]], color, w)
			Arma._linea(ci, c, r, [[0.66, 0], [0.3, 0]], color, w)
			ci.draw_circle(c, r * 0.26, color)
		"suelta":                                           # de una barra, hacia abajo
			Arma._linea(ci, c, r, [[-0.7, -0.78], [0.7, -0.78]], color, w * 1.2)
			Arma._linea(ci, c, r, [[0, -0.36], [0, 0.78]], color, w)
			Arma._linea(ci, c, r, [[-0.44, 0.34], [0, 0.78], [0.44, 0.34]], color, w)
		"empujar":
			Arma._linea(ci, c, r, [[-0.9, 0], [0.24, 0]], color, w)
			Arma._linea(ci, c, r, [[-0.18, -0.42], [0.24, 0], [-0.18, 0.42]], color, w)
			Arma._linea(ci, c, r, [[0.48, -0.5], [0.9, -0.5], [0.9, 0.5], [0.48, 0.5], [0.48, -0.5]], color, w)
		"agarradera":                                       # el arco, con sus dos pies
			ci.draw_arc(c + Vector2(0, 0.24) * r, r * 0.58, PI, TAU, 22, color, w * 1.5, true)
			Arma._linea(ci, c, r, [[-0.58, 0.24], [-0.58, 0.6]], color, w * 1.5)
			Arma._linea(ci, c, r, [[0.58, 0.24], [0.58, 0.6]], color, w * 1.5)
			Arma._linea(ci, c, r, [[-0.9, 0.66], [-0.26, 0.66]], color, w)
			Arma._linea(ci, c, r, [[0.26, 0.66], [0.9, 0.66]], color, w)
		"escala_baja", "escala_sube":
			var l := 1.0 if icono == "escala_baja" else -1.0
			for x in [-0.78, -0.14]: Arma._linea(ci, c, r, [[x, -0.84], [x, 0.84]], color, w)
			for y in [-0.5, 0.0, 0.5]: Arma._linea(ci, c, r, [[-0.78, y], [-0.14, y]], color, w * 0.9)
			Arma._linea(ci, c, r, [[0.54, -0.6], [0.54, 0.6]], color, w)
			Arma._linea(ci, c, r, [[0.24, 0.28 * l], [0.54, 0.6 * l], [0.84, 0.28 * l]], color, w)
		"cajon":                                            # una caja de carga, con sus flejes
			Arma._linea(ci, c, r, [[-0.8, -0.62], [0.8, -0.62], [0.8, 0.7], [-0.8, 0.7], [-0.8, -0.62]], color, w)
			Arma._linea(ci, c, r, [[-0.8, -0.2], [0.8, -0.2]], color, w)
			Arma._linea(ci, c, r, [[-0.24, 0.16], [0.24, 0.16]], color, w)
		"llave_inglesa":
			ci.draw_arc(c + Vector2(-0.4, -0.4) * r, r * 0.38, -PI * 0.5, PI, 22, color, w * 1.3, true)
			Arma._linea(ci, c, r, [[-0.12, -0.12], [0.74, 0.74]], color, w * 1.7)
		"cama":
			Arma._linea(ci, c, r, [[-0.88, -0.56], [-0.88, 0.6]], color, w)
			Arma._linea(ci, c, r, [[-0.88, 0.3], [0.88, 0.3], [0.88, 0.6]], color, w)
			Arma._linea(ci, c, r, [[-0.3, 0.22], [-0.3, -0.12], [0.6, -0.12], [0.88, 0.1], [0.88, 0.3]], color, w)
			ci.draw_circle(c + Vector2(-0.6, 0.02) * r, r * 0.17, color)
		"taza":
			Arma._linea(ci, c, r, [[-0.72, -0.5], [-0.72, 0.28], [-0.46, 0.62], [0.14, 0.62], [0.4, 0.28], [0.4, -0.5], [-0.72, -0.5]], color, w)
			ci.draw_arc(c + Vector2(0.42, -0.06) * r, r * 0.34, -PI * 0.5, PI * 0.5, 14, color, w, true)
		"boveda":                                           # una puerta redonda con sus cerrojos
			ci.draw_arc(c, r * 0.82, 0, TAU, 40, color, w, true)
			ci.draw_arc(c, r * 0.32, 0, TAU, 24, color, w, true)
			for i in 4:
				var q := Vector2.from_angle(PI / 4.0 + i * TAU / 4.0)
				ci.draw_line(c + q * r * 0.32, c + q * r * 0.66, color, w, true)
		"tarjeta":
			Arma._linea(ci, c, r, [[-0.82, -0.54], [0.82, -0.54], [0.82, 0.54], [-0.82, 0.54], [-0.82, -0.54]], color, w)
			Arma._linea(ci, c, r, [[-0.8, -0.16], [0.8, -0.16]], color, w * 1.5)
			Arma._linea(ci, c, r, [[-0.48, 0.22], [0.02, 0.22]], color, w)
		"ojo":
			Arma._linea(ci, c, r, [[-0.9, 0], [-0.5, -0.4], [0, -0.54], [0.5, -0.4], [0.9, 0], [0.5, 0.4], [0, 0.54], [-0.5, 0.4], [-0.9, 0]], color, w)
			ci.draw_circle(c, r * 0.2, color)
		"baliza":                                           # una luz, y lo que llega de ella
			ci.draw_circle(c, r * 0.18, color)
			for k in [0.5, 0.84]:
				ci.draw_arc(c, r * k, -PI * 0.3, PI * 0.3, 16, color, w, true)
				ci.draw_arc(c, r * k, PI * 0.7, PI * 1.3, 16, color, w, true)
		"fuerza":                                           # una pesa
			Arma._linea(ci, c, r, [[-0.4, 0], [0.4, 0]], color, w)
			for lado in [-1.0, 1.0]:
				Arma._linea(ci, c, r, [[lado * 0.46, -0.6], [lado * 0.46, 0.6]], color, w * 1.5)
				Arma._linea(ci, c, r, [[lado * 0.8, -0.34], [lado * 0.8, 0.34]], color, w * 1.3)
		"precision":                                        # una mira
			ci.draw_arc(c, r * 0.58, 0, TAU, 32, color, w, true)
			ci.draw_circle(c, w * 0.8, color)
			for d in [Vector2.UP, Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT]:
				ci.draw_line(c + d * r * 0.58, c + d * r * 0.92, color, w, true)
		"velocidad":
			Arma._linea(ci, c, r, [[-0.78, -0.56], [-0.14, 0], [-0.78, 0.56]], color, w)
			Arma._linea(ci, c, r, [[0.06, -0.56], [0.7, 0], [0.06, 0.56]], color, w)
		"defensa":                                          # un escudo
			Arma._linea(ci, c, r, [[0, -0.84], [0.68, -0.58], [0.68, 0.06], [0.42, 0.52], [0, 0.86], [-0.42, 0.52], [-0.68, 0.06], [-0.68, -0.58], [0, -0.84]], color, w)
		"movimiento":                                       # para los cuatro lados
			for d in [Vector2.UP, Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT]:
				var n := Vector2(-d.y, d.x)
				var punta: Vector2 = c + d * r * 0.9
				ci.draw_line(c + d * r * 0.18, punta, color, w, true)
				ci.draw_line(punta, punta - d * r * 0.3 + n * r * 0.28, color, w, true)
				ci.draw_line(punta, punta - d * r * 0.3 - n * r * 0.28, color, w, true)
		_:
			Arma.dibujar(ci, icono, c, r * 0.9, color)      # el de un arma
