extends Node3D
# La nave que el perforador mayor tiene por delante en el túnel de «La garganta»: el entrepiso
# técnico entre dos cubiertas, macizo, con sus conductos, sus caños y sus vigas. El túnel lo
# va abriendo él a la vista de todos, así que esto se le deshace en la boca a medida que
# avanza (anim_presa, en tunel.gd).
#
# Debajo de cada casilla maciza el terreno ya es el del túnel terminado (ver Relieve y
# terreno.gd): al romperse no hay que volver a armar ni a pintar el tablero, y lo que aparece
# es el piso, las paredes y las costillas que estaban tapadas.
#
#   poner(cola)          arma lo que queda macizo con la cola del perforador en esa casilla
#   abrir(de, a)         lo que va a comerse entre una y otra pasa a pedazos sueltos
#   morder(cola)         rompe los pedazos a los que ya llegó
#   cuadro()             cada cuadro: los que se están rompiendo

const Game = preload("res://src/core/game.gd")
const Terreno = preload("res://src/render/terreno.gd")
const Relieve = preload("res://src/render/relieve.gd")

const ALTO := 1.56                                      # apenas más que las paredes del túnel, para taparlas
const BAJO := 0.32                                      # con la cámara mirando desde proa: que no tape al perforador
const DURA := 420.0                                     # lo que tarda en deshacerse un pedazo
const DUCTO := Color("4a525f")
const CANIO := Color("767f8b")
const VIGA := Color("3a414d")
const BANDEJA := Color("242932")
const CABLES := [Color("8a5a3a"), Color("6d7682"), Color("3f7583")]
const HUECO := Color("0a0b0f")
const COLORES := [Color("59616e"), Color("2d3440"), Color("7d8693"), Color("454c58"), Color("3a3330"), Color("4d525b"), Color("7a5128")]

var t                                                    # el tablero
var tunel
var _fijo: MeshInstance3D = null
var _pedazos: Array = []                                 # { nodo, x, y, k, t0, c, giro }
var _costillas: Array = []                               # { nodo, x }
var _cola := 0.0


func _init(tablero, dueno) -> void:
	t = tablero
	tunel = dueno


func soltar() -> void:
	for n in get_children():
		n.queue_free()
	_fijo = null
	_pedazos.clear()
	_costillas.clear()


# ---------- armar ----------

func poner(cola: float) -> void:
	_cola = cola
	for p in _pedazos:
		p.nodo.queue_free()
	_pedazos.clear()
	if _fijo == null:
		_fijo = _malla_nueva()
	var b := Terreno.Buf.new()
	if cola < tunel.s.w:
		for y in int(tunel.s.h):
			for x in range(maxi(0, floori(cola)), int(tunel.s.w) + Terreno.SIGUE):
				if _macizo(x, y):
					_celda(b, x, y, _macizo)
	_vestir(_fijo, b)
	_poner_costillas()


func _macizo(x: int, y: int) -> bool:
	return x >= 0 and y >= 0 and y < int(tunel.s.h) and Game.undug(tunel.s, x, y, _cola)


# Lo que está entre donde tiene la cola y adonde la va a tener queda en pedazos sueltos.
func abrir(de: float, a: float) -> void:
	poner(de)
	var enteras := {}
	for y in int(tunel.s.h):
		for x in range(maxi(0, floori(de)), int(tunel.s.w) + Terreno.SIGUE):
			if _macizo(x, y) and not Game.undug(tunel.s, x, y, a):
				enteras[Game.key(x, y)] = [x, y]
	poner(a)
	for k in enteras:
		var c: Array = enteras[k]
		var b := Terreno.Buf.new()
		_celda(b, c[0], c[1], func(_x: int, _y: int) -> bool: return false)
		var centro := Vector3(c[0] + 0.5, _alto() / 2.0, c[1] + 0.5)
		for i in b.v.size():
			b.v[i] -= centro
		var n := _malla_nueva()
		_vestir(n, b)
		n.position = centro
		var medio: float = tunel.s.presa.y + tunel.s.presa.ancho / 2.0
		_pedazos.append({"nodo": n, "x": c[0], "y": c[1], "t0": -1.0, "c": centro, "hacia": signf(medio - (c[1] + 0.5)) if absf(medio - (c[1] + 0.5)) > 1.6 else 0.0, "giro": (Relieve.azar(c[0], c[1], 391) - 0.5) * 1.6})


func _malla_nueva() -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.extra_cull_margin = 1000.0
	add_child(n)
	return n


func _vestir(n: MeshInstance3D, b) -> void:
	if b.v.is_empty():
		n.mesh = null
		return
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, b.arrays())
	m.surface_set_material(0, t._mat_walls)
	n.mesh = m


# Con la cámara a proa, lo que falta abrir queda entre ella y el perforador: se corta bajo.
func _alto() -> float:
	return BAJO if t.frente() == 3 else ALTO


func al_girar() -> void:
	if tunel.en_tunel():
		poner(_cola)


# A qué altura queda el techo de la casilla: 0 si ya está abierta (para el cursor).
func alto_en(x: int, y: int) -> float:
	return _alto() if _fijo != null and _macizo(x, y) else 0.0


# Las costillas que el perforador partió al pasar: están donde ya hay túnel.
func _poner_costillas() -> void:
	for c in _costillas:
		c.nodo.queue_free()
	_costillas.clear()
	for y in [0, int(tunel.s.h) - 1]:
		for x in range(5, int(tunel.s.w), 8):
			if tunel.s.tiles[y][x] != "=" or t.H == null or t.H.at(x, y) < 1.0:
				continue
			var b := Terreno.Buf.new()
			Terreno._costilla(b, x, y, y == 0, t._uvw)
			var n := _malla_nueva()
			_vestir(n, b)
			n.visible = not _macizo(x, y)
			_costillas.append({"nodo": n, "x": x, "y": y})


# ---------- una casilla ----------

# Las puntas de la reja de casillas, corridas un poco: el frente no es una pared recta. Solo
# se corren las que asoman; las de afuera del casco, nunca.
func _punta(ix: int, iy: int, nivel: int, asoma: bool) -> Vector2:
	if not asoma:
		return Vector2(ix, iy)
	var dx := (Relieve.azar(ix * 5 + nivel, iy, 392) - 0.42) * 0.34
	var dz := (Relieve.azar(ix, iy * 5 + nivel, 393) - 0.5) * 0.26 if iy > 0 and iy < int(tunel.s.h) else 0.0
	return Vector2(ix + dx, iy + dz)


func _celda(b, x: int, y: int, macizo: Callable) -> void:
	var uvw: Dictionary = t._uvw
	var desde: int = b.v.size()
	var h := _alto()
	var filas: int = tunel.s.h
	var libre := func(dx: int, dy: int) -> bool:
		return y + dy >= 0 and y + dy < filas and not macizo.call(x + dx, y + dy)
	var asoma := func(ix: int, iy: int) -> bool:           # ¿a esa punta llega el hueco del túnel?
		for d in [[-1, -1], [0, -1], [-1, 0], [0, 0]]:
			var cy: int = iy + d[1]
			if cy >= 0 and cy < filas and not macizo.call(ix + d[0], cy):
				return true
		return false
	var niveles := [0.0, h * 0.36, h * 0.7, h]
	var esq := {}
	for q in [[0, 0], [1, 0], [1, 1], [0, 1]]:
		var a: bool = asoma.call(x + q[0], y + q[1])
		esq[q] = range(4).map(func(n): return _punta(x + q[0], y + q[1], n, a))

	# el techo
	var cual := Relieve.azar(x, y, 394)
	var r: Dictionary = uvw["macizo_techo_reja" if cual < 0.2 else ("macizo_techo_registro" if cual < 0.36 else "macizo_techo")]
	var pts := []
	var uv := []
	for q in [[0, 0], [1, 0], [1, 1], [0, 1]]:
		var p: Vector2 = esq[q][3]
		pts.append(Vector3(p.x, h, p.y))
		uv.append(Vector2(lerpf(r.u0, r.u1, clampf(p.x - x, 0.0, 1.0)), lerpf(r.v0, r.v1, clampf(p.y - y, 0.0, 1.0) / Terreno.WALL_H)))
	b.quad(pts, uv, Color(0.94, 0.94, 0.96, 1))

	# los costados que dan al hueco, y el casco por afuera
	for lado in [["S", 0, 1, [0, 1], [1, 1]], ["W", -1, 0, [0, 0], [0, 1]], ["E", 1, 0, [1, 1], [1, 0]], ["N", 0, -1, [1, 0], [0, 0]]]:
		var afuera: bool = y + lado[2] < 0 or y + lado[2] >= filas
		if not afuera and not libre.call(lado[1], lado[2]):
			continue
		var papel: Dictionary = uvw[("nave_exterior_luz" if Relieve.azar(x, y, 64) < 0.1 else "nave_exterior") if afuera else ("macizo_corte" if Relieve.azar(x * 2 + int(lado[1]), y, 395) < 0.55 else "macizo_corte_b")]
		var k: float = Terreno.SHADE[lado[0]]
		var fuera := Vector3(lado[1], 0, lado[2]) * (0.006 if afuera else 0.0)
		for n in 3:
			var a1: Vector2 = esq[lado[3]][n + 1]
			var b1: Vector2 = esq[lado[4]][n + 1]
			var a0: Vector2 = esq[lado[3]][n]
			var b0: Vector2 = esq[lado[4]][n]
			var v1: float = lerpf(papel.v1, papel.v0, niveles[n + 1] / Terreno.WALL_H)
			var v0: float = lerpf(papel.v1, papel.v0, niveles[n] / Terreno.WALL_H)
			var sube: float = lerpf(0.72, 1.0, (n + 1) / 3.0) * k
			var baja: float = lerpf(0.72, 1.0, n / 3.0) * k
			b.quad([Vector3(a1.x, niveles[n + 1], a1.y) + fuera, Vector3(b1.x, niveles[n + 1], b1.y) + fuera, Vector3(b0.x, niveles[n], b0.y) + fuera, Vector3(a0.x, niveles[n], a0.y) + fuera],
				[Vector2(papel.u0, v1), Vector2(papel.u1, v1), Vector2(papel.u1, v0), Vector2(papel.u0, v0)], [Color(sube, sube, sube, 1), Color(sube, sube, sube, 1), Color(baja, baja, baja, 1), Color(baja, baja, baja, 1)])
	if h > 1.0:
		_cosas(b, x, y, h, libre)
	if libre.call(-1, 0):
		_pie(b, x, y)
		if h > 1.0:
			_cortados(b, x, y)

	if x >= int(tunel.s.w):                                 # más allá del tablero se pierde en la oscuridad, como el túnel
		var n: int = x - int(tunel.s.w)
		for i in range(desde, b.v.size()):
			var k: float = pow(clampf(1.0 - (b.v[i].x - x + n) / Terreno.SIGUE, 0.0, 1.0), 1.7)
			var c: Color = b.c[i]
			b.c[i] = Color(c.r * k, c.g * k, c.b * k, c.a)


# Un caño acostado a lo largo de x, con la punta cortada a la vista del lado del túnel.
func _canio(b, cy: float, cz: float, r: float, x0: float, x1: float, color: Color, punta: bool) -> void:
	var ring: Array = Terreno._ring8()
	for i in 8:
		var p: Vector2 = ring[i] * r
		var q: Vector2 = ring[(i + 1) % 8] * r
		var n := Vector3(0, p.y + q.y, p.x + q.x).normalized()
		if n.y < -0.5:
			continue
		Terreno._flat(b, [Vector3(x0, cy + p.y, cz + p.x), Vector3(x1, cy + p.y, cz + p.x), Vector3(x1, cy + q.y, cz + q.x), Vector3(x0, cy + q.y, cz + q.x)], n, color, t._uvw)
	if punta:
		var uv: Array = Terreno._swatch(t._uvw, cz)
		for i in 8:
			var p: Vector2 = ring[i]
			var q: Vector2 = ring[(i + 1) % 8]
			b.quad([Vector3(x0, cy + p.y * r, cz + p.x * r), Vector3(x0, cy + q.y * r, cz + q.x * r), Vector3(x0, cy + q.y * r * 0.72, cz + q.x * r * 0.72), Vector3(x0, cy + p.y * r * 0.72, cz + p.x * r * 0.72)], uv, Terreno._tint(color, 1.1))
			b.tri([Vector3(x0, cy, cz), Vector3(x0, cy + p.y * r * 0.72, cz + p.x * r * 0.72), Vector3(x0, cy + q.y * r * 0.72, cz + q.x * r * 0.72)], uv, HUECO)


# Lo que corre por encima del entrepiso: el conducto de aire, los caños, la bandeja de cables,
# las vigas que cruzan y alguna caja.
func _cosas(b, x: int, y: int, h: float, libre: Callable) -> void:
	var uvw: Dictionary = t._uvw
	var corta: bool = libre.call(-1, 0)
	var x0: float = x - (0.12 if corta else 0.0)
	var caras := "TSN" + ("W" if corta else "")
	if x % 4 == 2:
		Terreno._box(b, x + 0.4, h, y, x + 0.6, h + 0.09, y + 1, VIGA, uvw, "TWE" + ("S" if libre.call(0, 1) or y == int(tunel.s.h) - 1 else ""))
	if y == 2:
		Terreno._box(b, x0, h, y + 0.16, x + 1, h + 0.26, y + 0.84, DUCTO, uvw, caras)
		Terreno._box(b, x + 0.46, h, y + 0.12, x + 0.54, h + 0.3, y + 0.88, Terreno._tint(DUCTO, 1.25), uvw, "TSWEN")
		if corta:
			Terreno._cara(b, [Vector3(x0 - 0.004, h + 0.22, y + 0.21), Vector3(x0 - 0.004, h + 0.22, y + 0.79), Vector3(x0 - 0.004, h + 0.03, y + 0.79), Vector3(x0 - 0.004, h + 0.03, y + 0.21)], HUECO, uvw, Vector3(-1, 0, 0))
	elif y == 6:
		_canio(b, h + 0.12, y + 0.3, 0.12, x0 - 0.1, x + 1, CANIO, corta)
		_canio(b, h + 0.09, y + 0.66, 0.085, x0, x + 1, Terreno._tint(CABLES[0], 0.8), corta)
		if x % 4 == 0:
			Terreno._box(b, x + 0.42, h, y + 0.12, x + 0.52, h + 0.26, y + 0.8, VIGA, uvw, "TSWEN")
	elif y == 4:
		Terreno._box(b, x0, h, y + 0.24, x + 1, h + 0.05, y + 0.76, BANDEJA, uvw, caras)
		for i in 3:
			Terreno._box(b, x0 - 0.05 * i, h + 0.05, y + 0.33 + i * 0.13, x + 1, h + 0.09, y + 0.39 + i * 0.13, Terreno._tint(CABLES[i], 0.9), uvw, caras)
	elif Relieve.azar(x, y, 396) < 0.12:
		var a := 0.24 + Relieve.azar(x, y, 397) * 0.2
		Terreno._box(b, x + a, h, y + 0.3, x + a + 0.36, h + 0.2, y + 0.74, DUCTO, uvw, "TSWEN")
		Terreno._box(b, x + a + 0.05, h + 0.2, y + 0.36, x + a + 0.31, h + 0.215, y + 0.68, Terreno._tint(DUCTO, 1.3), uvw, "T")


# Los caños y las vigas que quedaron mordidos: asoman del frente.
func _cortados(b, x: int, y: int) -> void:
	var uvw: Dictionary = t._uvw
	if Relieve.azar(x, y, 398) < 0.6:
		var cz := y + 0.25 + Relieve.azar(x, y, 399) * 0.5
		_canio(b, 0.52 + Relieve.azar(x, y, 400) * 0.6, cz, 0.075, x - 0.14 - Relieve.azar(x, y, 401) * 0.22, x + 0.2, CANIO, true)
	if Relieve.azar(x, y, 402) < 0.45:
		var cz := y + 0.2 + Relieve.azar(x, y, 403) * 0.5
		var x0 := x - 0.1 - Relieve.azar(x, y, 404) * 0.2
		Terreno._box(b, x0, 1.26, cz, x + 0.2, 1.31, cz + 0.2, VIGA, uvw, "TSWN")
		Terreno._box(b, x0, 1.1, cz + 0.08, x + 0.2, 1.26, cz + 0.12, VIGA, uvw, "SWN")
		Terreno._box(b, x0, 1.06, cz, x + 0.2, 1.1, cz + 0.2, VIGA, uvw, "TSWN")


# Lo molido que se amontona al pie del frente, como al pie de las paredes.
func _pie(b, x: int, y: int) -> void:
	if y == 0 or y == int(tunel.s.h) - 1:
		return
	var perfil := [[0.0, 0.42], [0.08, 0.26], [0.2, 0.12], [0.42, 0.004]]
	for i in perfil.size() - 1:
		var p: Array = perfil[i]
		var q: Array = perfil[i + 1]
		var ca := Terreno.TIERRA.lerp(Terreno.TIERRA_BAJA, i / 3.0)
		var cb := Terreno.TIERRA.lerp(Terreno.TIERRA_BAJA, (i + 1) / 3.0)
		var alto := func(iy: int) -> float: return 0.75 + 0.5 * Relieve.azar(x, iy, 405)
		var a0: float = alto.call(y)
		var a1: float = alto.call(y + 1)
		Terreno._cara(b, [Vector3(x - p[0], p[1] * a0, y), Vector3(x - p[0], p[1] * a1, y + 1), Vector3(x - q[0], q[1] * a1, y + 1), Vector3(x - q[0], q[1] * a0, y)], [ca, ca, cb, cb], t._uvw)


# ---------- romperse ----------

# La cola va por ahí (a medio camino): se rompe todo lo que la boca ya alcanzó.
func morder(cola: float) -> void:
	for p in _pedazos:
		if p.t0 >= 0.0 or Game.undug(tunel.s, p.x, p.y, cola + 0.55):
			continue
		p.t0 = t.now
		var x: float = p.x + 0.5
		var z: float = p.y + 0.5
		if p.x > int(tunel.s.w) + 2:
			continue
		tunel._saltan(x - 0.3, 0.7, z, 9, COLORES, 1.1, 640.0, 1.25)
		t.puff(x - 0.2, 0.25, z, 3, 0.9, Terreno.TIERRA.lightened(0.14))
		if p.hacia != 0.0:
			t.puff(x, 1.0, z, 2, 0.8, Color("8d95a0"))
	for c in _costillas:
		if not c.nodo.visible and not Game.undug(tunel.s, c.x, c.y, cola + 0.2):
			c.nodo.visible = true


# Los del medio se los traga; los de los costados se vuelcan adentro del túnel y se deshacen.
func cuadro() -> void:
	if _pedazos.is_empty():
		return
	for p in _pedazos.duplicate():
		if p.t0 < 0.0:
			continue
		var k: float = clampf((t.now - p.t0) / (1.0 if t.reduced else DURA), 0.0, 1.0)
		if k >= 1.0:
			p.nodo.queue_free()
			_pedazos.erase(p)
			continue
		var e := k * k
		var g: Basis
		var pos: Vector3 = p.c
		if p.hacia == 0.0:
			g = Basis(Vector3.BACK, 0.5 * e * p.giro) * Basis(Vector3.UP, e * p.giro)
			pos += Vector3(-0.7 * e, -0.25 * e, 0)
			g = g.scaled_local(Vector3.ONE * (1.0 - 0.9 * e))
		else:
			g = Basis(Vector3.RIGHT, 0.75 * e * p.hacia) * Basis(Vector3.BACK, 0.4 * e * p.giro)
			pos += Vector3(-0.25 * e, -1.15 * e, 0.45 * e * p.hacia)
			g = g.scaled_local(Vector3(1.0 - 0.25 * e, 1.0 - 0.8 * e, 1.0 - 0.25 * e))
		p.nodo.transform = Transform3D(g, pos)


func queda_algo() -> bool:
	return not _pedazos.is_empty()
