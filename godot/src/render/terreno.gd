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


# Triángulos sueltos: posición, textura y color de cada vértice.
class Buf:
	var v := PackedVector3Array()
	var uv := PackedVector2Array()
	var c := PackedColorArray()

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
		return a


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
	var stairs := ch == "t"
	var level := h - 0.5 if stairs else h        # la escalera arranca desde abajo

	if not stairs:
		tops.quad([Vector3(x, h, y), Vector3(x + 1, h, y), Vector3(x + 1, h, y + 1), Vector3(x, h, y + 1)], [Vector2(u0, v0), Vector2(u1, v0), Vector2(u1, v1), Vector2(u0, v1)], BLANCO)

	for side in SIDES:
		var dx: int = side[1]
		var dy: int = side[2]
		var nh: float = -BASE if closed else H.at(x + dx, y + dy)
		if nh >= level - 0.001:
			continue
		if nh < 0:
			_wall(walls, side[0], x, y, maxf(nh, -BASE), minf(level, 0), uvw.canto, true, 0.95, 0.6)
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
			_box(walls, x0, maxf(level, 0), z0, x1, top, z1, CASCO, uvw, "SWEN" if closed else "SWE")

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
# volumen sobre los techos. Devuelve { H, tops: Buf, walls: Buf }.
static func build_terrain(s: Dictionary, rows: int, uvw: Dictionary, prop_list: Array) -> Dictionary:
	var H := Relieve.new(s, rows)
	var tops := Buf.new()
	var walls := Buf.new()
	var props := _por_casilla(s, prop_list)
	for y in rows:
		for x in int(s.w):
			_cell(tops, walls, s, H, x, y, uvw, props, false)
	return {"H": H, "tops": tops, "walls": walls}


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
