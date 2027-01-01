extends RefCounted
# La geometría del tablero: cada casilla es una caja de papel con su altura. La cara de
# arriba lleva el plano pintado del mapa (art/mapa/<capítulo>.webp); las paredes, los
# papeles de muros.webp; y lo que tiene volumen propio (el caño del acueducto con sus
# válvulas, la palanca, los postes de la salida, las chimeneas, los tanques, la
# chatarra, los escalones) se arma acá con caras lisas teñidas.
#
# Un vértice lleva posición, textura (u, v) y color. x crece hacia el este, z hacia el
# sur (la fila del mapa) e y hacia arriba.

const Game = preload("res://src/core/game.gd")
const Data = preload("res://src/data/data.gd")
const Relieve = preload("res://src/render/relieve.gd")

const WALL_H := 1.75
const BASE := Relieve.BASE
const SHADE := {"S": 0.72, "W": 0.95, "E": 0.6, "N": 0.86}
const SIDES := [["S", 0, 1], ["W", -1, 0], ["E", 1, 0], ["N", 0, -1]]
const DIRS := [[0, -1], [1, 0], [0, 1], [-1, 0]]

const COBRE := Color("d98f58")
const ORO := Color("e6bd7e")
const NOCHE := Color("10151f")
const HIERRO := Color("565e6a")
const ROJO := Color("dc503c")
const AGUA := Color("6fb9d8")
const VERDE := Color("8fe0b4")
const CENIZA := Color("8a8f96")
const CASCO := Color("6c7f86")
const CHAPA := {"oxido": Color("9a5038"), "teja": Color("7d5a4d"), "arena": Color("a38a6a"), "ceniza": Color("8a8f96"), "hierro": Color("565e6a")}
const RESTOS := ["oxido", "teja", "arena", "teja", "ceniza", "hierro"]
const BLANCO := Color(1, 1, 1, 1)
# la nave (campaña Cimbel): blancos fríos y grafito
const PERLA := Color("dfe5ea")
const BRUMA := Color("b4bdc8")
const GRAFITO := Color("2d3440")
const CORTE := Color("272d38")          # el casco cortado: las tapas de los mamparos
const TIZNE := Color("4d525b")          # chapa tiznada
const ROTO := Color("1f232b")           # el corte de una chapa rasgada
const AISLANTE := Color("96591c")       # el aislante del casco, a la vista en una rotura
const ZOCALO := 0.3               # hasta dónde se baja un mamparo que tapa (ver mamparos.gd)
const PASILLO_LARGO := 3          # cuánto sigue el pasillo más allá de las flechas de retirada

static var tibio := Rect2i()      # las casillas del depósito de la cubierta helada que ya se descongelaron (lo pone helada.gd)


# Triángulos sueltos: posición, textura y color de cada vértice.
class Buf:
	var v := PackedVector3Array()
	var uv := PackedVector2Array()
	var c := PackedColorArray()
	var de := PackedVector2Array()          # de qué mamparo es cada vértice (ver marcar); vacío si de ninguno

	# cuatro esquinas en orden (arriba-izq, arriba-der, abajo-der, abajo-izq); col es un color o uno por esquina
	func quad(p: Array, t: Array, col) -> void:
		for i in [0, 1, 2, 0, 2, 3]:
			v.append(p[i])
			uv.append(t[i])
			c.append(col[i] if col is Array else col)

	func tri(p: Array, t: Array, col: Color) -> void:
		for i in 3:
			v.append(p[i])
			uv.append(t[i])
			c.append(col)

	func arrays() -> Array:
		var a := []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = v
		a[Mesh.ARRAY_TEX_UV] = uv
		a[Mesh.ARRAY_COLOR] = c
		if not de.is_empty():
			de.resize(v.size())
			a[Mesh.ARRAY_TEX_UV2] = de
		return a

	# Los vértices desde el número `desde` son del mamparo (x, y), que se puede bajar. Las
	# tapas (los triángulos acostados) van con x negativa: esas bajan; las caras se cortan.
	func marcar(desde: int, x: int, y: int) -> void:
		de.resize(v.size())
		for i in range(desde, v.size(), 3):
			var acostado := absf(v[i].y - v[i + 1].y) < 0.0001 and absf(v[i].y - v[i + 2].y) < 0.0001
			for j in 3:
				de[i + j] = Vector2(-(x + 1) if acostado else x + 1, y + 1)


static func _lit(n: Vector3) -> float:
	return 0.72 + 0.3 * n.dot(Vector3(-0.5, 0.75, -0.4).normalized())


static func _tint(color: Color, k: float) -> Color:
	return Color(color.r * k, color.g * k, color.b * k, 1)


# ---------- piezas lisas ----------

# Un pedacito de la hoja en blanco: así las piezas lisas también llevan el grano del papel.
static func _swatch(uvw: Dictionary, salt: float = 0.0) -> Array:
	var r: Dictionary = uvw.hoja
	var du: float = (r.u1 - r.u0) * 0.4
	var dv: float = (r.v1 - r.v0) * 0.3
	var u: float = r.u0 + (r.u1 - r.u0) * (0.08 + 0.4 * (salt * 0.37 - floor(salt * 0.37)))
	var w: float = r.v0 + (r.v1 - r.v0) * (0.08 + 0.5 * (salt * 0.61 - floor(salt * 0.61)))
	return [Vector2(u, w), Vector2(u + du, w), Vector2(u + du, w + dv), Vector2(u, w + dv)]


static func _flat(buf: Buf, pts: Array, normal: Vector3, color: Color, uvw: Dictionary, k: float = 1.0) -> void:
	var p: Vector3 = pts[0]
	buf.quad(pts, _swatch(uvw, p.x + p.z * 3 + p.y * 7), _tint(color, _lit(normal) * k))


static func _box(buf: Buf, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, color: Color, uvw: Dictionary, faces: String = "TSWEN") -> void:
	if faces.contains("T"):
		_flat(buf, [Vector3(x0, y1, z0), Vector3(x1, y1, z0), Vector3(x1, y1, z1), Vector3(x0, y1, z1)], Vector3(0, 1, 0), color, uvw)
	if faces.contains("S"):
		_flat(buf, [Vector3(x0, y1, z1), Vector3(x1, y1, z1), Vector3(x1, y0, z1), Vector3(x0, y0, z1)], Vector3(0, 0, 1), color, uvw)
	if faces.contains("W"):
		_flat(buf, [Vector3(x0, y1, z0), Vector3(x0, y1, z1), Vector3(x0, y0, z1), Vector3(x0, y0, z0)], Vector3(-1, 0, 0), color, uvw)
	if faces.contains("E"):
		_flat(buf, [Vector3(x1, y1, z1), Vector3(x1, y1, z0), Vector3(x1, y0, z0), Vector3(x1, y0, z1)], Vector3(1, 0, 0), color, uvw)
	if faces.contains("N"):
		_flat(buf, [Vector3(x1, y1, z0), Vector3(x0, y1, z0), Vector3(x0, y0, z0), Vector3(x1, y0, z0)], Vector3(0, 0, -1), color, uvw)


static func _ring8() -> Array:
	var ring := []
	for i in 8:
		var a := deg_to_rad(i * 45 + 22.5)
		ring.append(Vector2(cos(a), sin(a)))
	return ring


# Prisma de ocho caras a lo largo de z (el caño) con tapa opcional hacia el sur.
static func _pipe_z(buf: Buf, cx: float, cy: float, r: float, z0: float, z1: float, color: Color, uvw: Dictionary, cap: bool = false) -> void:
	var ring := _ring8()
	for i in 8:
		var a: Vector2 = ring[i]
		var b: Vector2 = ring[(i + 1) % 8]
		var n := ((a + b) / 2.0).normalized()
		_flat(buf, [Vector3(cx + a.x * r, cy + a.y * r, z0), Vector3(cx + a.x * r, cy + a.y * r, z1), Vector3(cx + b.x * r, cy + b.y * r, z1), Vector3(cx + b.x * r, cy + b.y * r, z0)], Vector3(n.x, n.y, 0), color, uvw)
	if cap:
		var c := _tint(color, _lit(Vector3(0, 0, 1)) * 0.9)
		var uv := _swatch(uvw, cx)
		for i in 8:
			var a: Vector2 = ring[i]
			var b: Vector2 = ring[(i + 1) % 8]
			buf.tri([Vector3(cx, cy, z1), Vector3(cx + a.x * r, cy + a.y * r, z1), Vector3(cx + b.x * r, cy + b.y * r, z1)], uv, c)


# Prisma de ocho caras parado (chimeneas, tanques, volantes), con su tapa. cap: el color
# de la tapa, o null para dejarlo abierto.
static func _prism_y(buf: Buf, cx: float, cz: float, r: float, y0: float, y1: float, color: Color, uvw: Dictionary, cap = "igual") -> void:
	var ring := _ring8()
	for i in 8:
		var a: Vector2 = ring[i]
		var b: Vector2 = ring[(i + 1) % 8]
		var n := ((a + b) / 2.0).normalized()
		_flat(buf, [Vector3(cx + a.x * r, y1, cz + a.y * r), Vector3(cx + b.x * r, y1, cz + b.y * r), Vector3(cx + b.x * r, y0, cz + b.y * r), Vector3(cx + a.x * r, y0, cz + a.y * r)], Vector3(n.x, 0, n.y), color, uvw)
	if cap == null:
		return
	var tapa: Color = color if cap is String else cap
	var c := _tint(tapa, _lit(Vector3(0, 1, 0)))
	var uv := _swatch(uvw, cx + cz)
	for i in 8:
		var a: Vector2 = ring[i]
		var b: Vector2 = ring[(i + 1) % 8]
		buf.tri([Vector3(cx, y1, cz), Vector3(cx + a.x * r, y1, cz + a.y * r), Vector3(cx + b.x * r, y1, cz + b.y * r)], uv, c)


# Un recorte de papel parado: pirámide de base torcida con la punta corrida.
static func _shard(buf: Buf, cx: float, y0: float, cz: float, r: float, alto: float, giro: float, lados: int, color: Color, uvw: Dictionary) -> void:
	var base := []
	for i in lados:
		var a := giro + (i * TAU) / lados
		base.append(Vector3(cx + cos(a) * r * (0.7 if i % 2 else 1.1), y0, cz + sin(a) * r))
	var apex := Vector3(cx + cos(giro * 3) * r * 0.35, y0 + alto, cz + sin(giro * 3) * r * 0.35)
	var uv := _swatch(uvw, cx * 3 + cz)
	for i in lados:
		var a: Vector3 = base[i]
		var b: Vector3 = base[(i + 1) % lados]
		var n := (b - a).cross(apex - a)
		n = n.normalized() if n.length() > 0 else n
		if n.x * ((a.x + b.x) / 2 - cx) + n.z * ((a.z + b.z) / 2 - cz) < 0:
			n = -n
		buf.tri([apex, a, b], uv, _tint(color, _lit(n)))


static func _octahedron(buf: Buf, cx: float, cy: float, cz: float, r: float, color: Color, uvw: Dictionary) -> void:
	var top := Vector3(cx, cy + r, cz)
	var bot := Vector3(cx, cy - r, cz)
	var eq := [Vector3(cx - r, cy, cz), Vector3(cx, cy, cz + r), Vector3(cx + r, cy, cz), Vector3(cx, cy, cz - r)]
	var uv := _swatch(uvw, cx + cz)
	for i in 4:
		var a: Vector3 = eq[i]
		var b: Vector3 = eq[(i + 1) % 4]
		for par in [[top, 1.0], [bot, -1.0]]:
			var n := Vector3((a.x + b.x) / 2 - cx, par[1] * r * 0.6, (a.z + b.z) / 2 - cz).normalized()
			buf.tri([par[0], a, b], uv, _tint(color, _lit(n)))


# ---------- una casilla ----------

# Cuatro escalones que suben hacia la casilla vecina más alta.
static func stair_dir(s: Dictionary, x: int, y: int, H) -> Array:
	var best: Array = [0, -1]
	var top := -INF
	for d in DIRS:
		var h: float = H.at(x + d[0], y + d[1])
		if Game.walkable(s, x + d[0], y + d[1]) and h > top:
			top = h
			best = d
	return best


# La sala que tiene adentro a (x, y); "" en el pasillo y en el puente.
static func _sala_de(s: Dictionary, x: int, y: int) -> String:
	for m in s.get("modulos", []):
		if Game.inside(m, x, y):
			return m.id
	return ""


# La cubierta helada: cuál de sus papeles lleva un mamparo.
static func _mamparo_helado(s: Dictionary, x: int, y: int, dx: int, h: float, bajo: bool) -> String:
	if not bajo:
		return "helada_mamparo"
	if posmod(x + 2 * y, 5) == 1:
		return "helada_mamparo_luz"
	if dx == 1 and s.has("deposito") and x == int(s.deposito.x0) - 1 and y > int(s.deposito.y0) and y < int(s.deposito.y1):
		return "helada_golpeado_%d" % posmod(y, 5)           # la pared del fondo: la que el enjambre no pudo tirar
	return "helada_mamparo_cano" if h < 0.36 else "helada_mamparo"


static func _wall_paper(ch: String, s: Dictionary, H, x: int, y: int, dx: int, dy: int, start: float) -> String:
	var near: bool = Game.walkable(s, x + dx, y + dy)
	var bajo := start < 0.05
	var h := Relieve.azar(x * 4 + dx, y * 4 + dy, 64)
	if ch == "#":
		if H.post(x, y):
			return "blindado_luz" if bajo and h < 0.28 else "blindado"
		var color: String = H.color(x, y)
		if not bajo:
			return color + "_liso"
		if h < 0.2:
			return color + "_ventana"
		if h < 0.28:
			return color + "_tubo"
		if h < 0.34:
			return color + "_pinta"
		if h < 0.46 and near:
			return color + "_puerta"
		return color + "_liso"
	if Data.NAVE.has(ch) and Game.tile_at(s, x + dx, y + dy) in ["B", "ö"]:
		return "nave_rotura"                                # da a una abertura: el casco roto, de canto
	if ch == "H":                                           # la nave: mamparos blancos por dentro, grafito por fuera
		if x + dx < 0 or x + dx >= int(s.w) or y + dy < 0 or y + dy >= int(s.h):
			return "nave_exterior_luz" if h < 0.16 else "nave_exterior"
		if Game.tile_at(s, x + dx, y + dy) == ch:            # el escalón entre dos mamparos (uno cortado y el otro no): del color del techo
			return "nave_exterior"
		var izq: String = Game.tile_at(s, x - dy, y + dx)    # la casilla de la izquierda de esta cara, vista de frente
		var der: String = Game.tile_at(s, x + dy, y - dx)
		if izq == "B" or izq == "b":
			return "nave_casco_grieta_izq"
		if der == "B" or der == "b":
			return "nave_casco_grieta_der"
		if not bajo:
			return "nave_casco"
		return "nave_casco_panel" if h < 0.13 else ("nave_casco_reja" if h < 0.27 else "nave_casco")
	if ch == "ü" and tibio.has_point(Vector2i(x + dx, y + dy)):      # los que dan al depósito con la calefacción encendida: sin hielo
		return _mamparo_helado(s, x, y, dx, h, bajo) + "_tibio"
	if ch == "ü" or ch == "Á":                              # la cubierta helada: los mamparos con escarcha
		var otra: String = Game.tile_at(s, x + dx, y + dy)
		if otra == " ":
			return "nave_exterior_luz" if h < 0.1 else "nave_exterior"
		if ch == "Á":
			return "helada_compuerta"
		if Data.WALLS.has(otra):
			return "nave_exterior"
		return _mamparo_helado(s, x, y, dx, h, bajo)
	if "ùûìîä".contains(ch):                                # la nave en corte: cada sala con su color
		var otra: String = Game.tile_at(s, x + dx, y + dy)
		if otra == " ":
			return "nave_exterior_luz" if h < 0.1 else "nave_exterior"
		if ch == "û":
			return "peso_sellada"
		if ch == "ä":
			return "peso_ventanal"
		if Data.WALLS.has(otra):
			return "nave_exterior"
		var sala := _sala_de(s, x + dx, y + dy)
		if sala != "":
			return "peso_%s_panel" % sala if bajo and h < 0.3 else "peso_%s" % sala
		if not bajo or ch != "ù":
			return "nave_casco"
		return "nave_casco_panel" if h < 0.16 else ("nave_casco_reja" if h < 0.3 else "nave_casco")
	if ch == "I":                                           # la cubierta central: compuertas, mesa y puestos
		return "central_compuerta"
	if ch == "A":
		return "central_mesa"
	if ch == "U":
		return "central_consola"
	if ch == "N" or ch == "?":
		return "central_terminal"
	if "1234".contains(ch):                                 # la sala de agricultura
		return "huerta_cantero"
	if ch == "5":
		return "huerta_arbol"
	if "={}<>".contains(ch) and ch != "":                   # la garganta: las paredes del túnel y los mamparos de la sala
		if x + dx < 0 or x + dx >= int(s.w) or y + dy < 0 or y + dy >= int(s.h):
			return "nave_exterior_luz" if h < 0.1 else "nave_exterior"
		var sala := de_sala(s)
		var otra: String = Game.tile_at(s, x + dx, y + dy)
		if not sala:
			if ch == ">":
				return "tunel_sellada"
			if "=<>".contains(otra) or not bajo:
				return "tunel_pared"
			return "tunel_pared_plancha" if h < 0.16 else ("tunel_pared_cables" if h < 0.3 else "tunel_pared")
		if ch == "}":
			return "carga_compuerta"
		if ch == ">":
			return "carga_sellada"
		if otra == ":":
			return "tunel_pared"
		if "{}<>".contains(otra):
			return "nave_exterior"
		if not bajo:
			return "carga_mamparo"
		if posmod(x + y, 4) == 2:
			return "carga_mamparo_luz"
		return "carga_mamparo_reja" if h < 0.16 else ("carga_mamparo_tablero" if h < 0.26 else "carga_mamparo")
	var dorm: bool = s.get("dark", false)                   # el dormitorio tiene su juego de papeles
	if not dorm and (ch == "V" or ch == "v"):               # y también el pasillo de servicio, que es igual de frío
		for d in DIRS:
			if Game.tile_at(s, x + d[0], y + d[1]) == "i":
				dorm = true
	if ch == "W":                                           # sus mamparos: aislante de pizarra
		if x + dx < 0 or x + dx >= int(s.w) or y + dy < 0 or y + dy >= int(s.h):
			return "nave_exterior_luz" if h < 0.16 else "nave_exterior"
		if Game.tile_at(s, x + dx, y + dy) == ch:
			return "nave_exterior"
		if not bajo or not near:
			return "dorm_mamparo"
		return "dorm_mamparo_monitor" if h < 0.2 else ("dorm_mamparo_taquilla" if h < 0.42 else "dorm_mamparo")
	if ch == "V" or ch == "v":                              # un conducto: la boca da a la sala
		if x + dx < 0 or x + dx >= int(s.w) or y + dy < 0 or y + dy >= int(s.h):
			return "nave_exterior"
		if not near:
			return "dorm_mamparo" if dorm else "nave_casco"
		if dorm:
			return "dorm_conducto" if ch == "V" else "dorm_conducto_soldado"
		return "nave_conducto" if ch == "V" else "nave_conducto_soldado"
	if ch == "T" or (ch == "P" and dorm):
		return "dorm_tarima"
	if ch == "M" and dorm:
		return "dorm_consola"
	if ch == "b":
		return "nave_parche"
	if ch == "M":
		return "nave_maquina"
	if ch == "k" or ch == "y":
		return "nave_pasarela"
	if Data.NAVE.has(ch):
		return "nave_repisa"
	if ch == "c":
		return "chatarra"
	if ch == "s":
		return "aspillera"
	if ch == "D":
		return "puerta" if near else "blindado"
	if ch == "w" or ch == "e" or ch == "L":
		return "celosia"
	if ch == "g":
		return "galeria"
	if ch == "a" or ch == "o":
		if not bajo or not near:
			return "zocalo"
		return "zocalo_reloj" if h < 0.3 else ("zocalo_valvula" if h < 0.5 else "zocalo")
	return "blindado"


# ---------- la abertura del casco ----------

# Cara lisa (tres o cuatro puntos) con un color, o uno por esquina. mira: hacia dónde da;
# sin eso, la cara se ilumina por el lado de arriba.
static func _cara(buf: Buf, pts: Array, cols, uvw: Dictionary, mira: Vector3 = Vector3.ZERO) -> void:
	var p0: Vector3 = pts[0]
	var n: Vector3 = (pts[1] - p0).cross(pts[pts.size() - 1] - p0)
	n = n.normalized() if n.length() > 0.00001 else Vector3.UP
	if (mira != Vector3.ZERO and n.dot(mira) < 0) or (mira == Vector3.ZERO and n.y < -0.001):
		n = -n
	var k := _lit(n)
	var uv := _swatch(uvw, p0.x * 5 + p0.z * 3 + p0.y * 7)
	if pts.size() == 3:
		buf.tri(pts, uv, _tint(cols if cols is Color else cols[0], k))
	elif cols is Color:
		buf.quad(pts, uv, _tint(cols, k))
	else:
		buf.quad(pts, uv, [_tint(cols[0], k), _tint(cols[1], k), _tint(cols[2], k), _tint(cols[3], k)])


# Una varilla entre dos puntos: dos tiras cruzadas.
static func _viga(buf: Buf, a: Vector3, b: Vector3, g: float, color: Color, uvw: Dictionary) -> void:
	var d := (b - a).normalized()
	var l1 := d.cross(Vector3.UP)
	l1 = l1.normalized() if l1.length() > 0.001 else Vector3.RIGHT
	var l2 := d.cross(l1).normalized()
	for l in [l1, l2]:
		_cara(buf, [a - l * g, a + l * g, b + l * g, b - l * g], color, uvw)


# Una abertura abierta. Al enjambre lo metieron desde afuera, así que el casco está roto
# hacia la sala: a cada lado queda el muñón mellado del mamparo (el boquete se abre hacia
# arriba), con las capas de la chapa a la vista en el corte; la piel blanca, doblada hacia
# adentro; costillas torcidas y cables que cruzan el hueco, y esquirlas en el piso. Nada
# sobresale por encima del mamparo. Por el hueco se ve el espacio.
# Dos aberturas pegadas son un solo boquete: entre ellas no queda mamparo ni nada que lo
# cruce; solo las chapas abolladas de los dos bordes de afuera, que son del casco y no se
# mueven: si se sella una casilla del boquete, del lado de la plancha el hueco queda limpio.
static func _abertura(buf: Buf, s: Dictionary, H, x: int, y: int, uvw: Dictionary) -> void:
	var ix := 0
	var iy := 0
	for d in DIRS:                                          # hacia dónde queda la sala
		if Game.walkable(s, x + d[0], y + d[1]):
			ix = d[0]
			iy = d[1]
			break
	if ix == 0 and iy == 0:
		return
	var piso: float = maxf(0.0, H.at(x + ix, y + iy))
	var alto: float = Data.height_of("H")
	# a: a lo largo del mamparo (0 a 1); d: de la cara de afuera (0) a la de la sala (1), y
	# más allá, sala adentro; h: altura
	var P := func(a: float, d: float, h: float) -> Vector3:
		if ix != 0:
			return Vector3(x + d if ix > 0 else x + 1 - d, h, y + a)
		return Vector3(x + a, h, y + d if iy > 0 else y + 1 - d)
	var adentro := Vector3(ix, 0, iy)
	var largo: Vector3 = P.call(1.0, 0.0, 0.0) - P.call(0.0, 0.0, 0.0)
	var piel := _tint(PERLA, 0.9)
	var n := 5
	# si la casilla de al lado, a lo largo del mamparo, también es una abertura (abierta o ya
	# sellada), de ese lado no hay casco roto: sigue el hueco, o está la plancha
	var sigue := [
		"Bb".contains(Game.tile_at(s, x - (0 if ix != 0 else 1), y - (1 if ix != 0 else 0))),
		"Bb".contains(Game.tile_at(s, x + (0 if ix != 0 else 1), y + (1 if ix != 0 else 0)))]

	for lado in 2:
		if sigue[lado]:
			continue
		var A := func(a: float) -> float: return a if lado == 0 else 1.0 - a
		var hacia_hueco: Vector3 = largo if lado == 0 else -largo
		var hs := [0.0]
		for i in n:
			var corre := 0.0 if i == n - 1 else (Relieve.azar(x * 3 + lado, y, 300 + i) - 0.5) * 0.12
			hs.append(alto * (i + 1) / n + corre)
		for i in n:
			var base := lerpf(0.27, 0.06, float(i) / (n - 1))   # el boquete se abre hacia arriba
			var pb: float = maxf(0.03, base + (Relieve.azar(x, y * 3 + lado, 310 + i) - 0.3) * 0.13)
			var pt: float = maxf(0.02, base - 0.08 + (Relieve.azar(x + lado, y, 320 + i) - 0.5) * 0.1)
			var h0: float = hs[i]
			var h1: float = hs[i + 1]
			# la cara de la sala: blanca, tiznada hacia el borde roto
			_cara(buf, [P.call(A.call(0.0), 1.0, h1), P.call(A.call(pt), 1.0, h1), P.call(A.call(pb), 1.0, h0), P.call(A.call(0.0), 1.0, h0)],
				[_tint(PERLA, 0.78), TIZNE, TIZNE, _tint(PERLA, 0.74)], uvw, adentro)
			# la de afuera
			_cara(buf, [P.call(A.call(0.0), 0.0, h1), P.call(A.call(pt), 0.0, h1), P.call(A.call(pb), 0.0, h0), P.call(A.call(0.0), 0.0, h0)],
				[CORTE, ROTO, ROTO, CORTE], uvw, -adentro)
			# el corte: la piel de afuera, el aislante, la estructura y la piel de la sala
			for capa in [[0.0, 0.1, GRAFITO], [0.1, 0.27, AISLANTE], [0.27, 0.9, ROTO], [0.9, 1.0, piel]]:
				_cara(buf, [P.call(A.call(pt), capa[0], h1), P.call(A.call(pt), capa[1], h1), P.call(A.call(pb), capa[1], h0), P.call(A.call(pb), capa[0], h0)],
					capa[2], uvw, hacia_hueco)
			# la tapa del tramo
			_cara(buf, [P.call(A.call(0.0), 0.0, h1), P.call(A.call(pt), 0.0, h1), P.call(A.call(pt), 0.9, h1), P.call(A.call(0.0), 0.9, h1)], CORTE, uvw)
			_cara(buf, [P.call(A.call(0.0), 0.9, h1), P.call(A.call(pt), 0.9, h1), P.call(A.call(pt), 1.0, h1), P.call(A.call(0.0), 1.0, h1)], piel, uvw)

		# la piel del mamparo, abierta hacia la sala: una solapa roma, pegada al borde del hueco
		var ha: float = piso + (alto - piso) * 0.1
		var hb: float = piso + (alto - piso) * 0.82
		var ra: float = 0.17 + 0.04 * Relieve.azar(x + lado, y, 330)
		var b0: Vector3 = P.call(A.call(ra), 1.0, ha)
		var b1: Vector3 = P.call(A.call(ra - 0.03), 1.0, hb)
		var o0: Vector3 = P.call(A.call(ra - 0.13), 1.15, ha + (hb - ha) * 0.12)
		var o1: Vector3 = P.call(A.call(ra - 0.14), 1.13, hb - (hb - ha) * 0.16)
		_cara(buf, [b1, o1, o0, b0], [piel, _tint(PERLA, 0.8), _tint(PERLA, 0.8), piel], uvw, adentro)
		var e: Vector3 = hacia_hueco * 0.014
		_cara(buf, [b1 + e, o1 + e, o0 + e, b0 + e], TIZNE, uvw, hacia_hueco)

	if not sigue[0] and not sigue[1]:
		# costillas torcidas y cables que cruzan el hueco
		_viga(buf, P.call(0.14, 0.42, alto - 0.14), P.call(0.9, 0.6, 0.42), 0.035, _tint(GRAFITO, 1.5), uvw)
		_viga(buf, P.call(0.9, 0.28, alto - 0.04), P.call(0.6, 0.44, alto - 0.78), 0.03, _tint(GRAFITO, 1.3), uvw)
		_viga(buf, P.call(0.1, 0.7, 0.5), P.call(0.5, 0.52, 0.86), 0.028, _tint(GRAFITO, 1.2), uvw)
		_viga(buf, P.call(0.16, 0.8, alto - 0.22), P.call(0.3, 0.86, alto - 0.9), 0.011, Color("3fc6dd"), uvw)
		_viga(buf, P.call(0.82, 0.72, alto - 0.1), P.call(0.72, 0.78, alto - 0.66), 0.011, ROJO, uvw)
	else:
		# un boquete ancho: nada lo cruza; del borde que queda en pie cuelgan una costilla corta y un cable
		for lado in 2:
			if sigue[lado]:
				continue
			var A := func(a: float) -> float: return a if lado == 0 else 1.0 - a
			_viga(buf, P.call(A.call(0.12), 0.45, alto - 0.16), P.call(A.call(0.44), 0.62, alto * 0.52), 0.032, _tint(GRAFITO, 1.4), uvw)
			_viga(buf, P.call(A.call(0.16), 0.8, alto - 0.22), P.call(A.call(0.28), 0.86, alto - 0.9), 0.011, Color("3fc6dd") if lado == 0 else ROJO, uvw)

	# esquirlas en el piso de la sala
	for q in [[0.1, 1.1, PERLA], [0.9, 1.16, TIZNE], [0.15, 1.36, TIZNE], [0.88, 1.42, PERLA]]:
		var c: Vector3 = P.call(q[0], q[1], piso)
		var r := 0.045 + 0.04 * Relieve.azar(int(c.x * 7), int(c.z * 7), 350)
		_shard(buf, c.x, piso - 0.01, c.z, r, 0.05 + 0.1 * Relieve.azar(int(c.x * 5), int(c.z * 5), 351), Relieve.azar(int(c.x * 3), int(c.z * 3), 352) * 6.3, 3, q[2], uvw)


# ---------- la garganta ----------

const TIERRA := Color("4b352b")         # el material molido al pie de las paredes del túnel
const TIERRA_BAJA := Color("2f2522")
const COSTILLA := Color("454c58")
const SIGUE := 9                        # cuánto sigue el túnel más allá del borde del tablero


# La antesala de la bodega (y no el túnel): se sabe por sus mamparos.
static func de_sala(s: Dictionary) -> bool:
	return s.tiles[0][0] == "{"


# Una grieta abierta en la pared: el casco se partió de arriba abajo. La pared sigue siendo la
# de al lado, con un tajo mellado que la cruza entera y baja por el canto del piso; en el
# corte se ven las capas de la chapa, y por el tajo, el espacio.
static func _grieta(tops: Buf, walls: Buf, s: Dictionary, H, x: int, y: int, uvw: Dictionary) -> void:
	var h: float = H.at(x, y)
	var al_sur: bool = y == 0                               # hacia dónde queda la sala
	var r: Dictionary = uvw.carga_mamparo if de_sala(s) else uvw.tunel_pared
	var P := func(a: float, d: float, alto: float) -> Vector3:
		return Vector3(x + a, alto, y + d if al_sur else y + 1 - d)
	var adentro := Vector3(0, 0, 1 if al_sur else -1)
	var k: float = SHADE["S" if al_sur else "N"]
	var hs := [-BASE, 0.0, h * 0.34, h * 0.68, h]
	var bordes := [[], []]
	for j in hs.size():
		var c := 0.5 + (Relieve.azar(x * 3 + j, y, 360) - 0.5) * 0.17
		var w: float = [0.1, 0.13, 0.13, 0.16, 0.2][j] + (Relieve.azar(x, y * 3 + j, 361) - 0.5) * 0.06
		bordes[0].append(c - w)
		bordes[1].append(c + w)
	for lado in 2:
		var orilla := float(lado)                             # el borde de la casilla de este lado
		var al_hueco := Vector3(1 - 2 * lado, 0, 0)
		for j in hs.size() - 1:
			var h0: float = hs[j]
			var h1: float = hs[j + 1]
			var a0: float = bordes[lado][j]
			var a1: float = bordes[lado][j + 1]
			if j > 0:                                            # la cara de la sala, con el papel de la pared
				var va: float = r.v0 + (1.0 - minf(1.0, h1 / WALL_H)) * (r.v1 - r.v0)
				var vb: float = r.v0 + (1.0 - minf(1.0, h0 / WALL_H)) * (r.v1 - r.v0)
				var u := func(a: float) -> float: return r.u0 + (a if al_sur else 1.0 - a) * (r.u1 - r.u0)
				var claro := Color(k, k, k, 1)
				var tizne := Color(k * 0.5, k * 0.5, k * 0.54, 1)
				walls.quad([P.call(orilla, 1.0, h1), P.call(a1, 1.0, h1), P.call(a0, 1.0, h0), P.call(orilla, 1.0, h0)],
					[Vector2(u.call(orilla), va), Vector2(u.call(a1), va), Vector2(u.call(a0), vb), Vector2(u.call(orilla), vb)], [claro, tizne, tizne, claro])
			_cara(walls, [P.call(orilla, 0.0, h1), P.call(a1, 0.0, h1), P.call(a0, 0.0, h0), P.call(orilla, 0.0, h0)], [CORTE, ROTO, ROTO, CORTE], uvw, -adentro)
			for capa in [[0.0, 0.12, GRAFITO], [0.12, 0.3, AISLANTE], [0.3, 0.86, ROTO], [0.86, 1.0, TIZNE]]:
				_cara(walls, [P.call(a1, capa[0], h1), P.call(a1, capa[1], h1), P.call(a0, capa[1], h0), P.call(a0, capa[0], h0)], capa[2], uvw, al_hueco)
		var u0: float = float(x) / s.w
		var v0: float = float(y) / s.h
		var arriba: float = bordes[lado][-1]
		var esq := [P.call(orilla, 0.0, h), P.call(arriba, 0.0, h), P.call(arriba, 1.0, h), P.call(orilla, 1.0, h)]
		tops.quad(esq, esq.map(func(p): return Vector2(u0 + (p.x - x) / s.w, v0 + (p.z - y) / s.h)), BLANCO)
	# el canto del piso, del otro lado del tajo
	_cara(walls, [P.call(bordes[0][1], 1.0, 0.0), P.call(bordes[1][1], 1.0, 0.0), P.call(bordes[1][0], 1.0, -BASE), P.call(bordes[0][0], 1.0, -BASE)], [TIZNE, TIZNE, ROTO, ROTO], uvw, -adentro)


# Lo que se junta al pie de una pared del túnel: el piso sube en curva, como el caño que es.
static func _talud(buf: Buf, s: Dictionary, H, x: int, y: int, uvw: Dictionary) -> void:
	for side in SIDES:
		if Game.tile_at(s, x + side[1], y + side[2]) != "=":
			continue
		var alto: float = minf(0.46, H.at(x + side[1], y + side[2]) * 0.85)
		var c := _corners(side[0], x, y)
		var adentro := Vector3(-side[1], 0, -side[2])
		var L := Vector3(c[0].x, 0, c[0].y)
		var R := Vector3(c[1].x, 0, c[1].y)
		var perfil := [[0.0, 1.0], [0.05, 0.62], [0.13, 0.32], [0.25, 0.11], [0.42, 0.004]]
		for i in perfil.size() - 1:
			var a: Array = perfil[i]
			var b: Array = perfil[i + 1]
			var ca := TIERRA.lerp(TIERRA_BAJA, float(i) / 4.0)
			var cb := TIERRA.lerp(TIERRA_BAJA, float(i + 1) / 4.0)
			var pts := [L + adentro * a[0] + Vector3.UP * a[1] * alto, R + adentro * a[0] + Vector3.UP * a[1] * alto, R + adentro * b[0] + Vector3.UP * b[1] * alto, L + adentro * b[0] + Vector3.UP * b[1] * alto]
			_cara(buf, pts, [ca, ca, cb, cb], uvw)
			for p in [[L, 0, 3], [R, 1, 2]]:                      # las puntas, tapadas
				var pie: Vector3 = p[0]
				_cara(buf, [pts[p[1]], pts[p[2]], pie], TIERRA_BAJA, uvw)


# Una costilla de la nave, partida: sale de la pared del túnel y se curva hacia adentro. Las
# pone macizo.gd, a medida que el túnel llega hasta cada una.
static func _costilla(buf: Buf, x: int, y: int, al_sur: bool, uvw: Dictionary) -> void:
	var z := float(y + 1) if al_sur else float(y)
	var sg := 1.0 if al_sur else -1.0
	var largo := 5 if Relieve.azar(x, y, 370) < 0.5 else 4   # unas se cortaron antes que otras
	var eje := [[-0.02, 0.0], [0.03, 0.85], [0.12, 1.4], [0.3, 1.86], [0.56, 2.2]]
	var medio := 0.13
	for i in largo - 1:
		var a: Array = eje[i]
		var b: Array = eje[i + 1]
		var g0 := 0.2 - i * 0.016                                # el canto, que se afina hacia la punta
		var g1 := 0.2 - (i + 1) * 0.016
		var A := func(dx: float, g: float, p: Array) -> Vector3:
			var n := Vector2(b[1] - a[1], -(b[0] - a[0])).normalized()   # hacia el medio del túnel
			return Vector3(x + 0.35 + dx, p[1] + n.y * g, z + sg * (p[0] + n.x * g))
		_cara(buf, [A.call(-medio, g1, b), A.call(medio, g1, b), A.call(medio, g0, a), A.call(-medio, g0, a)], COSTILLA, uvw, Vector3(0, -0.2, sg))
		_cara(buf, [A.call(-medio, 0.0, b), A.call(medio, 0.0, b), A.call(medio, 0.0, a), A.call(-medio, 0.0, a)], _tint(COSTILLA, 1.25), uvw, Vector3(0, 0.6, -sg))
		_cara(buf, [A.call(-medio, 0.0, b), A.call(-medio, g1, b), A.call(-medio, g0, a), A.call(-medio, 0.0, a)], _tint(COSTILLA, 0.86), uvw, Vector3(-1, 0, 0))
		_cara(buf, [A.call(medio, 0.0, b), A.call(medio, g1, b), A.call(medio, g0, a), A.call(medio, 0.0, a)], _tint(COSTILLA, 0.7), uvw, Vector3(1, 0, 0))
		if i == largo - 2:                                       # la punta, cortada
			_cara(buf, [A.call(-medio, 0.0, b), A.call(medio, 0.0, b), A.call(medio, g1, b), A.call(-medio, g1, b)], Color("7d6a5c"), uvw, Vector3(0, 0.3, sg))


# El túnel sigue más allá del borde del tablero (hacia: -1, al oeste; 1, al este) y se pierde
# en la oscuridad. piso: esta casilla es de las que se pisan; si no, es pared.
static func _sigue_tunel(tops: Buf, walls: Buf, s: Dictionary, H, x: int, y: int, uvw: Dictionary, hacia: int) -> void:
	var ch: String = s.tiles[y][x]
	var sala := de_sala(s)
	var h: float = H.at(x, y)
	var luz := func(n: int) -> Color:
		var k: float = pow(1.0 - float(n) / SIGUE, 1.7)
		return Color(k, k, k, 1)
	for n in SIGUE:
		var xa := float(x - n - 1) if hacia < 0 else float(x + 1 + n)
		var fuente := x if sala else (n if hacia < 0 else int(s.w) - 1 - n)     # el dibujo, espejado desde el borde
		var ua: float = float(fuente + 1) / s.w
		var ub: float = float(fuente) / s.w
		if sala:                                                # la boca: del dibujo de la casilla, la mitad de afuera
			ua = (x + 0.55) / s.w
			ub = float(x) / s.w
			if n % 2:
				ua = float(x) / s.w
				ub = (x + 0.55) / s.w
		var c0: Color = luz.call(n if hacia > 0 else n + 1)
		var c1: Color = luz.call(n + 1 if hacia > 0 else n)
		tops.quad([Vector3(xa, h, y), Vector3(xa + 1, h, y), Vector3(xa + 1, h, y + 1), Vector3(xa, h, y + 1)],
			[Vector2(ua, float(y) / s.h), Vector2(ub, float(y) / s.h), Vector2(ub, float(y + 1) / s.h), Vector2(ua, float(y + 1) / s.h)], [c0, c1, c1, c0])
		if ch == "~" or ch == ":" or ch == "%" or ch == "!" or ch == "^":
			continue
		for lado in [["S", 1], ["N", -1]]:                      # la cara que da al túnel
			var otra: String = Game.tile_at(s, x, y + lado[1])
			var k: float = SHADE[lado[0]]
			var z := float(y + 1) if lado[1] > 0 else float(y)
			if otra != "~" and otra != ":" and otra != "^":
				if not sala and y + lado[1] >= 0 and y + lado[1] < int(s.h):
					continue
				for f in [[h, 0.0, uvw.nave_exterior_luz], [0.0, -BASE, uvw.nave_canto]]:      # por afuera, el casco
					var e: Dictionary = f[2]
					var arriba: float = e.v0 + (1.0 - minf(1.0, h / WALL_H)) * (e.v1 - e.v0) if f[1] == 0.0 else e.v0
					walls.quad([Vector3(xa, f[0], z), Vector3(xa + 1, f[0], z), Vector3(xa + 1, f[1], z), Vector3(xa, f[1], z)],
						[Vector2(e.u0, arriba), Vector2(e.u1, arriba), Vector2(e.u1, e.v1), Vector2(e.u0, e.v1)], [_tint(c0, k), _tint(c1, k), _tint(c1, k * 0.7), _tint(c0, k * 0.7)])
				continue
			var r: Dictionary = uvw.tunel_pared
			var va: float = r.v0 + (1.0 - minf(1.0, h / WALL_H)) * (r.v1 - r.v0)
			walls.quad([Vector3(xa, h, z), Vector3(xa + 1, h, z), Vector3(xa + 1, 0, z), Vector3(xa, 0, z)],
				[Vector2(r.u0, va), Vector2(r.u1, va), Vector2(r.u1, r.v1), Vector2(r.u0, r.v1)], [_tint(c0, k), _tint(c1, k), _tint(c1, k * 0.84), _tint(c0, k * 0.84)])


# La pantalla de un puesto: un marco de grafito parado sobre el mueble, del lado del
# mamparo (atras), con el vidrio encendido mirando a la sala.
static func _pantalla(buf: Buf, x: int, y: int, h: float, atras: Array, luz: Color, uvw: Dictionary) -> void:
	var ax: float = atras[0]
	var az: float = atras[1]
	var cx: float = x + 0.5 + ax * 0.39
	var cz: float = y + 0.5 + az * 0.39
	var hx := 0.055 if ax != 0.0 else 0.4
	var hz := 0.055 if az != 0.0 else 0.4
	_box(buf, cx - hx, h, cz - hz, cx + hx, h + 0.46, cz + hz, _tint(GRAFITO, 1.25), uvw)
	var fx: float = cx - ax * (hx + 0.004)
	var fz: float = cz - az * (hz + 0.004)
	var lx := 0.0 if ax != 0.0 else 0.34
	var lz := 0.0 if az != 0.0 else 0.34
	var mira := Vector3(-ax, 0, -az)
	_cara(buf, [Vector3(fx - lx, h + 0.41, fz - lz), Vector3(fx + lx, h + 0.41, fz + lz), Vector3(fx + lx, h + 0.06, fz + lz), Vector3(fx - lx, h + 0.06, fz - lz)],
		[_tint(luz, 0.5), _tint(luz, 0.5), _tint(luz, 0.24), _tint(luz, 0.24)], uvw, mira)
	for i in 3:                                             # los renglones
		var ya: float = h + 0.34 - i * 0.085
		var k := 0.62 if i == 1 else 0.86
		_cara(buf, [Vector3(fx - lx * 0.82 - ax * 0.002, ya, fz - lz * 0.82 - az * 0.002), Vector3(fx + lx * (k * 2 - 0.82) - ax * 0.002, ya, fz + lz * (k * 2 - 0.82) - az * 0.002),
			Vector3(fx + lx * (k * 2 - 0.82) - ax * 0.002, ya - 0.035, fz + lz * (k * 2 - 0.82) - az * 0.002), Vector3(fx - lx * 0.82 - ax * 0.002, ya - 0.035, fz - lz * 0.82 - az * 0.002)], _tint(luz, 1.25), uvw, mira)


static func _corners(side: String, x: int, y: int) -> Array:
	if side == "S":
		return [Vector2(x, y + 1), Vector2(x + 1, y + 1)]
	if side == "W":
		return [Vector2(x, y), Vector2(x, y + 1)]
	if side == "E":
		return [Vector2(x + 1, y + 1), Vector2(x + 1, y)]
	return [Vector2(x + 1, y), Vector2(x, y)]


# Una pared entre y0 e y1. r es el recorte del papel; canto: el papel del canto de la
# placa (se estira de la calle para abajo) en vez de un papel de muro (de la calle para arriba).
static func _wall(buf: Buf, side: String, x: int, y: int, y0: float, y1: float, r: Dictionary, canto: bool, k_top: float, k_bot: float) -> void:
	var c := _corners(side, x, y)
	var L: Vector2 = c[0]
	var R: Vector2 = c[1]
	var k: float = SHADE[side]
	var va: float
	var vb: float
	if canto:
		va = r.v0 + (-y1 / BASE) * (r.v1 - r.v0)
		vb = r.v0 + (-y0 / BASE) * (r.v1 - r.v0)
	else:
		va = r.v0 + (1 - minf(1, y1 / WALL_H)) * (r.v1 - r.v0)
		vb = r.v0 + (1 - minf(1, y0 / WALL_H)) * (r.v1 - r.v0)
	var ct := Color(k * k_top, k * k_top, k * k_top, 1)
	var cb := Color(k * k_bot, k * k_bot, k * k_bot, 1)
	buf.quad(
		[Vector3(L.x, y1, L.y), Vector3(R.x, y1, R.y), Vector3(R.x, y0, R.y), Vector3(L.x, y0, L.y)],
		[Vector2(r.u0, va), Vector2(r.u1, va), Vector2(r.u1, vb), Vector2(r.u0, vb)],
		[ct, ct, cb, cb])


# closed: la casilla se arma como pieza suelta, con sus cuatro costados hasta el fondo.
static func _cell(tops: Buf, walls: Buf, s: Dictionary, H, x: int, y: int, uvw: Dictionary, props: Dictionary, closed: bool) -> void:
	var ch: String = s.tiles[y][x]
	var h: float = H.at(x, y)
	var u0: float = float(x) / s.w
	var u1: float = float(x + 1) / s.w
	var v0: float = float(y) / s.h
	var v1: float = float(y + 1) / s.h
	var stairs := ch == "t" or ch == "u"
	var nave: bool = Data.NAVE.has(ch)
	var level := h - 0.5 if stairs else h        # la escalera arranca desde abajo
	var hondo: float = 0.26 if str(s.get("parte", "")) == "boveda" else BASE      # la pasarela de la bóveda cuelga sobre un pozo

	if ch == " " or ch == "ö":                              # ahí no hay nave
		return
	if ch == "B":                                           # una abertura: no hay casilla, hay un boquete
		_abertura(walls, s, H, x, y, uvw)
		return
	if ch == "<" and not closed:                            # una grieta: la pared, partida
		_grieta(tops, walls, s, H, x, y, uvw)
		return
	if nave and not closed:
		var sala := de_sala(s)
		var tunel: bool = s.tiles[0][0] == "="
		if (tunel and (x == 0 or x == int(s.w) - 1)) or (sala and x == 0 and (ch == ":" or Game.tile_at(s, x, y - 1) == ":" or Game.tile_at(s, x, y + 1) == ":")):
			_sigue_tunel(tops, walls, s, H, x, y, uvw, -1 if x == 0 else 1)
		if tunel and "~%!^".contains(ch):
			_talud(walls, s, H, x, y, uvw)

	if not stairs:
		tops.quad([Vector3(x, h, y), Vector3(x + 1, h, y), Vector3(x + 1, h, y + 1), Vector3(x, h, y + 1)], [Vector2(u0, v0), Vector2(u1, v0), Vector2(u1, v1), Vector2(u0, v1)], BLANCO)

	for side in SIDES:
		var dx: int = side[1]
		var dy: int = side[2]
		var nh: float = -BASE if closed else H.at(x + dx, y + dy)
		if not closed and nh > ZOCALO and H.baja(x + dx, y + dy) and h > 1.0:      # el de al lado puede bajar: lo que se vería de este
			nh = ZOCALO
		if nh >= level - 0.001:
			continue
		if nh < 0:
			_wall(walls, side[0], x, y, maxf(nh, -hondo), minf(level, 0), uvw.nave_canto if nave else uvw.canto, true, 0.95, 0.6)
		if level > 0:
			var start := maxf(nh, 0)
			_wall(walls, side[0], x, y, start, level, uvw[_wall_paper(ch, s, H, x, y, dx, dy, start)], false, 1, 0.84 if start < 0.05 else 0.94)

	if stairs:                                              # cuatro escalones hacia la casilla alta
		var d := stair_dir(s, x, y, H)
		for i in 4:
			var a := i / 4.0
			var b := (i + 1) / 4.0
			var top := level + (i + 1) * 0.25
			var x0 := float(x)
			var x1 := float(x + 1)
			var z0 := float(y)
			var z1 := float(y + 1)
			if d[1] < 0:
				z0 = y + 1 - b
				z1 = y + 1 - a
			elif d[1] > 0:
				z0 = y + a
				z1 = y + b
			elif d[0] < 0:
				x0 = x + 1 - b
				x1 = x + 1 - a
			else:
				x0 = x + a
				x1 = x + b
			var ua: float = u0 + (x0 - x) * (u1 - u0)
			var ub: float = u0 + (x1 - x) * (u1 - u0)
			var wa: float = v0 + (z0 - y) * (v1 - v0)
			var wb: float = v0 + (z1 - y) * (v1 - v0)
			tops.quad([Vector3(x0, top, z0), Vector3(x1, top, z0), Vector3(x1, top, z1), Vector3(x0, top, z1)], [Vector2(ua, wa), Vector2(ub, wa), Vector2(ub, wb), Vector2(ua, wb)], BLANCO)
			_box(walls, x0, maxf(level, 0), z0, x1, top, z1, PERLA if nave else CASCO, uvw, "SWEN" if closed else "SWE")

	if nave and not closed and y == int(s.h) - 1 and (ch == "F" or ch == "H"):
		# la nave sigue hacia proa, más allá de las flechas: el piso del pasillo y el casco
		var z0 := float(y + 1)
		var z1 := z0 + PASILLO_LARGO
		if ch == "F":
			_box(walls, x, h - 0.2, z0, x + 1, h, z1, BRUMA, uvw, "TS")
			for i in range(1, PASILLO_LARGO):
				_box(walls, x, h, z0 + i - 0.02, x + 1, h + 0.006, z0 + i + 0.02, GRAFITO, uvw, "T")
		else:
			var borde_o: bool = x == 0
			var borde_e: bool = x == int(s.w) - 1
			_box(walls, x, -BASE, z0, x + 1, h, z1, CORTE, uvw, "TS" + ("W" if borde_o else "") + ("E" if borde_e else ""))
			if Game.tile_at(s, x - 1, y) == "F":            # la cara que da al pasillo, blanca, con su zócalo
				_box(walls, x - 0.002, 0, z0, x, h, z1, PERLA, uvw, "W")
				_box(walls, x - 0.012, 0, z0, x, 0.16, z1, GRAFITO, uvw, "W")
			if Game.tile_at(s, x + 1, y) == "F":
				_box(walls, x + 1, 0, z0, x + 1.002, h, z1, PERLA, uvw, "E")
				_box(walls, x + 1, 0, z0, x + 1.012, 0.16, z1, GRAFITO, uvw, "E")

	if nave and not closed and x == 0 and (ch == "R" or (ch == "W" and (Game.tile_at(s, x, y - 1) == "R" or Game.tile_at(s, x, y + 1) == "R"))):
		# la compuerta de babor: la nave sigue hacia afuera, con el piso del pasillo y sus mamparos
		var x0 := float(x) - PASILLO_LARGO
		if ch == "R":
			_box(walls, x0, h - 0.2, y, x, h, y + 1, _tint(GRAFITO, 1.45), uvw, "TW" + ("S" if Game.tile_at(s, x, y + 1) != "R" else ""))
			for i in range(1, PASILLO_LARGO):
				_box(walls, x - i - 0.02, h, y, x - i + 0.02, h + 0.006, y + 1, _tint(GRAFITO, 0.9), uvw, "T")
		else:
			_box(walls, x0, -BASE, y, x, h, y + 1, CORTE, uvw, "TSWN")
			var al_sur: bool = Game.tile_at(s, x, y + 1) == "R"
			var z := float(y + 1) if al_sur else float(y)   # la cara que da al pasillo, oscura, con su zócalo
			_box(walls, x0, 0, z - (0.0 if al_sur else 0.002), x, h, z + (0.002 if al_sur else 0.0), _tint(GRAFITO, 1.25), uvw, "S" if al_sur else "N")

	if ch == "9":                                           # el arco de la antesala: un poste con su luz contra cada mamparo
		for lado in [-1, 1]:
			if Game.tile_at(s, x + lado, y) == "9":
				continue
			var px := x + 0.02 if lado < 0 else x + 0.8
			for z in [y + 0.02, y + 0.8]:
				_box(walls, px, 0, z, px + 0.18, 1.02, z + 0.18, _tint(BRUMA, 0.8), uvw, "SWEN")
				_box(walls, px - 0.02, 1.02, z - 0.02, px + 0.2, 1.1, z + 0.2, GRAFITO, uvw)
				var lx := px + 0.18 if lado < 0 else px - 0.012
				_box(walls, lx, 0.14, z + 0.05, lx + 0.012, 0.94, z + 0.13, Color("9df2c8"), uvw)

	if ch == "U" or ch == "N" or ch == "?":                 # un puesto: la pantalla, parada contra el mamparo
		var atras := [0, -1]
		for d in DIRS:                                       # el mamparo que tiene enfrente a quien la usa
			if Data.WALLS.has(Game.tile_at(s, x + d[0], y + d[1])) and Game.walkable(s, x - d[0], y - d[1]):
				atras = d
				break
		var luz := Color("7fdcec")
		if ch == "?":                                        # el de Vera: contra el mamparo de babor, en verde
			atras = [-1, 0]
			luz = Color("a5e88a")
		elif ch == "U":
			luz = Color("f2b45c")
		else:
			for term in s.get("terminals", []):                # ya registrada: la pantalla queda apagada
				if int(term.x) == x and int(term.y) == y and term.get("done", false):
					luz = Color("3c5560")
		_pantalla(walls, x, y, h, atras, luz, uvw)

	if ch == "Y":                                           # una compuerta trabada: la hoja torcida, a medio salir
		var pared := "HWIJYVvù"
		var a_lo_ancho: bool = pared.contains(Game.tile_at(s, x - 1, y)) or pared.contains(Game.tile_at(s, x + 1, y))
		if a_lo_ancho:
			_cara(walls, [Vector3(x, 0.62, y + 0.36), Vector3(x + 0.42, 0.5, y + 0.33), Vector3(x + 0.46, 0, y + 0.33), Vector3(x, 0, y + 0.36)], _tint(GRAFITO, 1.5), uvw, Vector3(0, 0, -1))
			_cara(walls, [Vector3(x, 0.62, y + 0.64), Vector3(x + 0.42, 0.5, y + 0.67), Vector3(x + 0.46, 0, y + 0.67), Vector3(x, 0, y + 0.64)], _tint(GRAFITO, 1.7), uvw, Vector3(0, 0, 1))
			_cara(walls, [Vector3(x, 0.62, y + 0.36), Vector3(x + 0.42, 0.5, y + 0.33), Vector3(x + 0.42, 0.5, y + 0.67), Vector3(x, 0.62, y + 0.64)], _tint(GRAFITO, 2.1), uvw)
			_cara(walls, [Vector3(x + 0.42, 0.5, y + 0.33), Vector3(x + 0.42, 0.5, y + 0.67), Vector3(x + 0.46, 0, y + 0.67), Vector3(x + 0.46, 0, y + 0.33)], Color("a07d23"), uvw, Vector3(1, 0, 0))
		else:
			_cara(walls, [Vector3(x + 0.36, 0.62, y), Vector3(x + 0.33, 0.5, y + 0.42), Vector3(x + 0.33, 0, y + 0.46), Vector3(x + 0.36, 0, y)], _tint(GRAFITO, 1.5), uvw, Vector3(-1, 0, 0))
			_cara(walls, [Vector3(x + 0.64, 0.62, y), Vector3(x + 0.67, 0.5, y + 0.42), Vector3(x + 0.67, 0, y + 0.46), Vector3(x + 0.64, 0, y)], _tint(GRAFITO, 1.7), uvw, Vector3(1, 0, 0))
			_cara(walls, [Vector3(x + 0.36, 0.62, y), Vector3(x + 0.33, 0.5, y + 0.42), Vector3(x + 0.67, 0.5, y + 0.42), Vector3(x + 0.64, 0.62, y)], _tint(GRAFITO, 2.1), uvw)
			_cara(walls, [Vector3(x + 0.33, 0.5, y + 0.42), Vector3(x + 0.67, 0.5, y + 0.42), Vector3(x + 0.67, 0, y + 0.46), Vector3(x + 0.33, 0, y + 0.46)], Color("a07d23"), uvw, Vector3(0, 0, 1))

	if ch == "a" or ch == "o":                              # el caño, sus bridas, las válvulas y la boca
		var cy := h + 0.25
		var cx := x + 0.5
		var abajo: String = Game.tile_at(s, x, y + 1)
		var end: bool = closed or not (abajo == "a" or abajo == "o") or y + 1 >= H.rows
		_pipe_z(walls, cx, cy, 0.25, y, y + 1, COBRE, uvw, end)
		_pipe_z(walls, cx, cy, 0.315, y, y + 0.13, ORO, uvw, true)
		if end:
			_pipe_z(walls, cx, cy, 0.33, y + 0.84, y + 1.001, ORO, uvw, true)
		if ch == "a" and not end and Relieve.azar(x, y, 81) < 0.34:   # volante rojo sobre el lomo del caño
			var cz := y + 0.58
			_box(walls, cx - 0.09, cy + 0.2, cz - 0.09, cx + 0.09, cy + 0.3, cz + 0.09, ORO, uvw)
			_box(walls, cx - 0.025, cy + 0.3, cz - 0.025, cx + 0.025, cy + 0.42, cz + 0.025, HIERRO, uvw, "SWEN")
			_prism_y(walls, cx, cz, 0.19, cy + 0.42, cy + 0.47, ROJO, uvw)
			_prism_y(walls, cx, cz, 0.06, cy + 0.47, cy + 0.5, NOCHE, uvw)
		if ch == "o":
			var east: bool = closed or Game.walkable(s, x + 1, y) or not Game.walkable(s, x - 1, y)
			var a := x + 0.5 if east else x - 0.1
			var b := x + 1.1 if east else x + 0.5
			_box(walls, a, cy - 0.17, y + 0.33, b, cy + 0.15, y + 0.67, COBRE, uvw, "TSWE")
			var m0 := b - 0.1 if east else a - 0.03
			var m1 := b + 0.03 if east else a + 0.1
			_box(walls, m0, cy - 0.22, y + 0.28, m1, cy + 0.2, y + 0.72, ORO, uvw, "TSWE")
			var mx := m1 + 0.002 if east else m0 - 0.002
			var dark: Color = AGUA if s.leverPulled else NOCHE
			walls.quad([Vector3(mx, cy + 0.13, y + 0.66), Vector3(mx, cy + 0.13, y + 0.34), Vector3(mx, cy - 0.15, y + 0.34), Vector3(mx, cy - 0.15, y + 0.66)], _swatch(uvw, 3), dark)

	if ch == "L":                                           # la palanca
		var cx := x + 0.5
		var cz := y + 0.6
		var dir := 1.0 if s.leverPulled else -1.0
		_box(walls, cx - 0.3, h, cz - 0.18, cx + 0.3, h + 0.07, cz + 0.18, HIERRO, uvw)
		_box(walls, cx - 0.24, h + 0.07, cz - 0.13, cx + 0.24, h + 0.2, cz + 0.13, ORO, uvw)
		var kx := cx + dir * 0.27
		var ky := h + 0.8
		walls.quad([Vector3(cx - 0.035, h + 0.18, cz + 0.01), Vector3(cx + 0.035, h + 0.18, cz + 0.01), Vector3(kx + 0.035, ky, cz + 0.01), Vector3(kx - 0.035, ky, cz + 0.01)], _swatch(uvw, 5), HIERRO)
		_octahedron(walls, kx, ky, cz, 0.13, AGUA if s.leverPulled else ROJO, uvw)

	if ch == "E":                                           # postes de hierro con su farol verde, en los extremos del portal
		for lado in [-1, 1]:
			if not closed and Game.tile_at(s, x + lado, y) == "E":
				continue
			var px := x + 0.05 if lado < 0 else x + 0.79
			var top := 1.2
			_box(walls, px - 0.04, 0, y + 0.38, px + 0.2, 0.12, y + 0.62, HIERRO, uvw)
			_box(walls, px, 0.12, y + 0.42, px + 0.16, top, y + 0.58, CENIZA, uvw)
			_box(walls, px - 0.03, top, y + 0.39, px + 0.19, top + 0.05, y + 0.61, HIERRO, uvw)
			_octahedron(walls, px + 0.08, top + 0.2, y + 0.5, 0.13, VERDE, uvw)

	if (ch == "E" or ch == "e") and not closed:              # el puente de servicio, más allá de la salida
		var largo := 9
		for d in [[0, -1]]:                                  # solo hacia el norte: a los costados está el casco
			var dx: int = d[0]
			var dy: int = d[1]
			var ox := x + dx
			var oy := y + dy
			if ox >= 0 and ox < s.w and oy >= 0:
				continue                                        # solo hacia afuera del mapa
			var x0 := float(x - largo) if dx < 0 else (float(x + 1) if dx > 0 else float(x))
			var x1 := float(x + 1 + largo) if dx > 0 else (float(x) if dx < 0 else float(x + 1))
			var z0 := float(y - largo) if dy < 0 else float(y)
			var z1 := float(y) if dy < 0 else float(y + 1)
			_box(walls, x0, h - 0.2, z0, x1, h, z1, CASCO, uvw, "TWE" if dy else "TSN")
			for i in range(1, largo):                        # juntas de los paños
				var e := 0.008
				if dy:
					_box(walls, x, h, y - i - 0.03, x + 1, h + e, y - i + 0.03, HIERRO, uvw, "T")
				else:
					var jx := float(x - i) if dx < 0 else float(x + 1 + i)
					_box(walls, jx - 0.03, h, y, jx + 0.03, h + e, y + 1, HIERRO, uvw, "T")
			for lado in [-1, 1]:                             # cordón de hierro donde no sigue el puente
				var vx: int = x + lado if dy else x
				var vy: int = y if dy else y + lado
				if vx >= 0 and vx < s.w and vy >= 0 and vy < H.rows and (s.tiles[vy][vx] == "E" or s.tiles[vy][vx] == "e"):
					continue
				if dy:
					var a := float(x) if lado < 0 else x + 0.9
					_box(walls, a, h, z0, a + 0.1, h + 0.1, z1, HIERRO, uvw, "TWE")
				else:
					var a := float(y) if lado < 0 else y + 0.9
					_box(walls, x0, h, a, x1, h + 0.1, a + 0.1, HIERRO, uvw, "TSN")

	if ch == "c":                                           # chatarra: recortes parados de todos los papeles
		for i in 7:
			var r := 0.12 + Relieve.azar(x, y, 140 + i) * 0.16
			var m := 0.14 + r * 0.5
			var cx := x + m + Relieve.azar(x, y, 150 + i) * (1 - 2 * m)
			var cz := y + m + Relieve.azar(x, y, 160 + i) * (1 - 2 * m)
			var color: Color = CHAPA[RESTOS[int(floor(Relieve.azar(x, y, 170 + i) * RESTOS.size()))]]
			_shard(walls, cx, h - 0.02, cz, r, 0.16 + Relieve.azar(x, y, 180 + i) * 0.42, Relieve.azar(x, y, 190 + i) * 6.3, 3 if Relieve.azar(x, y, 200 + i) < 0.45 else 4, color, uvw)

	var prop = props.get(y * int(s.w) + x)
	var pcx := x + 0.5
	var pcz := y + 0.5
	if prop == "chimenea":                                  # chimenea de escape, con el aro de latón
		_box(walls, pcx - 0.2, h, pcz - 0.2, pcx + 0.2, h + 0.06, pcz + 0.2, HIERRO, uvw)
		_prism_y(walls, pcx, pcz, 0.14, h + 0.06, h + 0.78, HIERRO, uvw, NOCHE)
		_prism_y(walls, pcx, pcz, 0.17, h + 0.36, h + 0.41, HIERRO, uvw, null)
		_prism_y(walls, pcx, pcz, 0.18, h + 0.7, h + 0.782, ORO, uvw, null)
	elif prop == "tanque":                                  # tanque de agua sobre cuatro patas
		var color: Color = CHAPA.teja
		for pata in [[-0.24, -0.24], [0.18, -0.24], [-0.24, 0.18], [0.18, 0.18]]:
			_box(walls, pcx + pata[0], h, pcz + pata[1], pcx + pata[0] + 0.06, h + 0.16, pcz + pata[1] + 0.06, HIERRO, uvw, "SWEN")
		_prism_y(walls, pcx, pcz, 0.36, h + 0.16, h + 0.66, color, uvw)
		_prism_y(walls, pcx, pcz, 0.375, h + 0.36, h + 0.41, ORO, uvw, null)
		_prism_y(walls, pcx, pcz, 0.11, h + 0.66, h + 0.72, ORO, uvw)


# ---------- los muros del casco ----------

const MURO_ALTO := 3.5          # dos hiladas de chapa blindada
const MURO_GROSOR := 1.4
const MURO_NORTE := 9           # cuánto sigue más allá de la salida, acompañando al puente
const MURO_SUR := 4             # y más allá del fondo
const MURO_FONDO := 9.0         # cuánto baja por debajo de la calle
const MURO_HUECO := 0.16        # lo que la chapa queda metida respecto del borde del tablero


# Una hilada de papel de muro en la cara que mira al tablero.
static func _chapa(buf: Buf, lado: int, x: float, z: float, y0: float, y1: float, r: Dictionary, k: float) -> void:
	var za: float = z + 1.0 if lado < 0 else z
	var zb: float = z if lado < 0 else z + 1.0
	var ct := Color(k, k, k, 1)
	var cb := Color(k * 0.84, k * 0.84, k * 0.84, 1)
	buf.quad(
		[Vector3(x, y1, za), Vector3(x, y1, zb), Vector3(x, y0, zb), Vector3(x, y0, za)],
		[Vector2(r.u0, r.v0), Vector2(r.u1, r.v0), Vector2(r.u1, r.v1), Vector2(r.u0, r.v1)],
		[ct, ct, cb, cb])


# El muro del casco a un costado del mapa: lado -1 es el oeste (x < 0) y +1 el este
# (x > ancho). No es parte del suelo que se suelta: es la nave, y queda en pie. Devuelve
# { arriba: Buf, abajo: Buf }: lo que asoma sobre la calle (medido desde ella, para poder
# bajarlo cuando queda entre la cámara y el tablero) y lo que sigue hacia el fondo.
static func build_side_wall(s: Dictionary, lado: int, uvw: Dictionary) -> Dictionary:
	var arriba := Buf.new()
	var abajo := Buf.new()
	var borde: float = 0.0 if lado < 0 else float(s.w)
	var cara: float = borde + lado * MURO_HUECO
	var fuera: float = borde + lado * MURO_GROSOR
	var xa := minf(cara, fuera)
	var xb := maxf(cara, fuera)
	var z0 := -MURO_NORTE
	var z1 := int(s.h) + MURO_SUR
	var k := 0.74 if lado < 0 else 0.92                 # la luz viene del noroeste
	var hacia := "E" if lado < 0 else "W"               # la cara que mira al tablero
	var afuera := "W" if lado < 0 else "E"

	for z in range(z0, z1):
		var h := Relieve.azar(z * 3 + lado, 7 + lado, 91)
		_chapa(arriba, lado, cara, z, 0.0, WALL_H, uvw.blindado, k)
		_chapa(arriba, lado, cara, z, WALL_H, MURO_ALTO, uvw.blindado_luz if h < 0.14 else uvw.blindado, k * 0.94)
		# un contrafuerte cada cuatro casillas
		if posmod(z, 4) == 0:
			_box(arriba, minf(cara, borde + lado * 0.02), 0.0, z - 0.13, maxf(cara, borde + lado * 0.02), MURO_ALTO, z + 0.13, HIERRO, uvw, "TSN" + hacia)
	# el zócalo que tapa la junta con el tablero, el cuerpo del muro y la albardilla
	_box(arriba, minf(cara, borde), 0.0, z0, maxf(cara, borde), 0.22, z1, _tint(HIERRO, 0.8), uvw, "TSN" + hacia)
	_box(arriba, xa, 0.0, z0, xb, MURO_ALTO, z1, _tint(HIERRO, 0.7), uvw, "SN" + afuera)
	_box(arriba, minf(fuera, cara - lado * 0.1), MURO_ALTO, z0, maxf(fuera, cara - lado * 0.1), MURO_ALTO + 0.2, z1, _tint(CASCO, 0.82), uvw)

	# hacia abajo: una pared lisa que se pierde en la niebla
	var xc := borde + lado * 0.02
	var arr := _tint(HIERRO, 0.62 * k)
	var fon := _tint(NOCHE, 1.0)
	var za: float = z1 if lado < 0 else z0
	var zb: float = z0 if lado < 0 else z1
	abajo.quad(
		[Vector3(xc, 0, za), Vector3(xc, 0, zb), Vector3(xc, -MURO_FONDO, zb), Vector3(xc, -MURO_FONDO, za)],
		_swatch(uvw, lado * 3.0), [arr, arr, fon, fon])
	_box(abajo, minf(xc, fuera), -MURO_FONDO, z0, maxf(xc, fuera), 0.0, z1, _tint(HIERRO, 0.45), uvw, "SN" + afuera)
	return {"arriba": arriba, "abajo": abajo}


# ---------- el mapa y las piezas sueltas ----------

static func _por_casilla(s: Dictionary, lista: Array) -> Dictionary:
	var m := {}
	for p in lista:
		m[int(p[1]) * int(s.w) + int(p[0])] = p[2]
	return m


# Todo lo que queda en pie. uvw son los recortes de muros.json; prop_list, lo que va con
# volumen sobre los techos. Devuelve { H, tops: Buf, walls: Buf, mamparos: Buf }; en el último
# van las paredes de los mamparos que se pueden bajar.
static func build_terrain(s: Dictionary, rows: int, uvw: Dictionary, prop_list: Array) -> Dictionary:
	var H := Relieve.new(s, rows)
	var tops := Buf.new()
	var walls := Buf.new()
	var mamparos := Buf.new()
	var props := _por_casilla(s, prop_list)
	for y in rows:
		for x in int(s.w):
			if H.baja(x, y):
				var t0 := tops.v.size()
				var m0 := mamparos.v.size()
				_cell(tops, mamparos, s, H, x, y, uvw, props, false)
				tops.marcar(t0, x, y)
				mamparos.marcar(m0, x, y)
			else:
				_cell(tops, walls, s, H, x, y, uvw, props, false)
	return {"H": H, "tops": tops, "walls": walls, "mamparos": mamparos}


# Una casilla como pieza suelta, cerrada por los cuatro costados, para verla caer.
# Los vértices quedan medidos desde el centro de la pieza.
static func build_piece(s: Dictionary, H, x: int, y: int, uvw: Dictionary, prop_list: Array) -> Dictionary:
	var tops := Buf.new()
	var walls := Buf.new()
	_cell(tops, walls, s, H, x, y, uvw, _por_casilla(s, prop_list), true)
	var center := Vector3(x + 0.5, maxf(0, H.at(x, y)) / 2 - BASE / 2, y + 0.5)
	for b in [tops, walls]:
		for i in b.v.size():
			b.v[i] -= center
	return {"tops": tops, "walls": walls, "center": center}
