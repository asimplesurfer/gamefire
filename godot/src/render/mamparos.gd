extends RefCounted
# Los mamparos que quedan entre la cámara y la sala. Están siempre levantados, se mire desde
# donde se mire, y solo se baja a un zócalo, un momento, el tramo que tapa algo que hace falta
# ver: a una pieza parada (o que pasa) justo detrás, la casilla del cursor, las cajas y,
# mientras se mueve una pieza, las casillas adonde puede ir. Cuando ya no tapa nada, sube.
#
# El piso se arma una sola vez con los mamparos enteros. Los que se pueden bajar van aparte
# (ver Terreno.build_terrain) y cada vértice sabe de qué casilla es; a qué altura se corta
# cada casilla está en una textura chica, una muestra por casilla, que leen terreno.gdshader
# (las tapas bajan) y mamparo.gdshader (las caras se cortan).
#
# En el túnel de la garganta el lado que da a la cámara va siempre bajo: es un corte.

const Game = preload("res://src/core/game.gd")
const Data = preload("res://src/data/data.gd")

const ENTERO := 2.0               # más alto que cualquier mamparo: no se corta nada
const ZOCALO := 0.3               # hasta dónde baja, si del otro lado el piso está abajo
const EN_CORTE := 0.48             # y el del túnel, que tiene tierra amontonada al pie
const ASOMA := 0.15               # y cuánto asoma sobre el piso de atrás, si está más alto
const PENDIENTE := 1.19           # cuánto sube, por casilla, el rayo que va del piso a la cámara
const PIES := 0.2                 # lo que se puede tapar de una pieza sin que moleste
const RITMO := 7.0                # casillas de alto por segundo
const HACIA_LA_CAMARA := [[0, 1], [-1, 0], [0, -1], [1, 0]]   # por lado donde está la cámara: 0 sur, 1 oeste, 2 norte, 3 este

var t                             # el tablero
var _w := 0
var _h := 0
var _alto := PackedFloat32Array()
var _img: Image
var _tex: ImageTexture
var _de                           # el relieve del que salió _muros
var _muros := {}                  # los que se pueden bajar: casilla -> su altura entera
var _meta := {}                   # casilla -> a qué altura tiene que quedar; las que no están, enteras


func _init(tablero) -> void:
	t = tablero


# Un mapa nuevo: todo levantado.
func armar() -> void:
	_w = int(t.s.w)
	_h = int(t.s.h)
	_alto.resize(_w * _h)
	_alto.fill(ENTERO)
	_img = Image.create(_w, _h, false, Image.FORMAT_R8)
	_img.fill(Color(1, 0, 0))
	_tex = ImageTexture.create_from_image(_img)
	for m in [t._mat_tops, t._mat_mamparos]:
		m.set_shader_parameter("cortes", _tex)
	_meta = {}
	poner(0.0, true)


# Se puede bajar: es un mamparo alto de la nave (no una abertura ni una máquina). La lista se
# rehace cuando el tablero arma de nuevo el piso (el túnel, por ejemplo, se va abriendo).
func _alta(x: int, y: int) -> bool:
	if t.H != _de:
		_de = t.H
		_muros = {}
		for j in _h:
			for i in _w:
				if t.H.baja(i, j):
					_muros[Game.key(i, j)] = t.H.at(i, j)
	return x >= 0 and y >= 0 and _muros.has(Game.key(x, y))


# El mamparo que tapa a quien esté en (x, y), y a qué altura deja de taparlo; vacío si no hay.
func _tapa_a(x: int, y: int, d: Array) -> Array:
	var cx: int = x + d[0]
	var cy: int = y + d[1]
	if not _alta(cx, cy) or x < 0 or y < 0 or x >= _w or y >= _h:
		return []
	var piso: float = t.stand(x, y)
	if t.H.at(cx, cy) <= piso + PIES + 0.5 * PENDIENTE:
		return []
	return [cx, cy, maxf(ZOCALO, piso + ASOMA)]


# Lo que hay que ver ahora mismo, en casillas.
func _que_se_ve() -> Dictionary:
	var ver := {}
	var hl: Dictionary = t.hl
	if hl.cursor != null:
		ver[Game.key(int(hl.cursor[0]), int(hl.cursor[1]))] = true
	for cual in ["move", "heal"]:
		if hl[cual] != null:
			for k in hl[cual]:
				ver[int(k)] = true
	if hl.targets != null:
		for c in hl.targets:
			ver[Game.key(int(c[0]), int(c[1]))] = true
	for u in t.s.units:
		var v = t.views.get(u.id)
		if v == null or v.alpha <= 0 or not Game.on_map(u) or not t.a_la_vista(u):
			continue
		ver[Game.key(roundi(v.x), roundi(v.y))] = true
		if v.held != null:
			ver[Game.key(roundi(v.held.x), roundi(v.held.y))] = true
	for c in t.s.get("cajas", []):
		if t.se_ve(int(c.x), int(c.y)):
			ver[Game.key(int(c.x), int(c.y))] = true
	for c in t.huerta.a_mostrar():
		ver[Game.key(int(c[0]), int(c[1]))] = true
	return ver


func _medir() -> void:
	_meta = {}
	if t.tunel.visible and t.tunel.en_tunel():               # el túnel se ve en corte
		for k in _muros:
			if adelante(Game.key_x(k), Game.key_y(k)):
				_meta[k] = EN_CORTE
		return
	var d: Array = HACIA_LA_CAMARA[t.frente()]
	if t.de_cerca != null:                                   # la cámara está baja: estorban también los de más adelante
		for paso in range(1, 5):
			for lado in range(-2, 3):
				var cx: int = t.de_cerca[0] + d[0] * paso + lado * absi(d[1])
				var cy: int = t.de_cerca[1] + d[1] * paso + lado * absi(d[0])
				if _alta(cx, cy):
					_meta[Game.key(cx, cy)] = ZOCALO
	for k in _que_se_ve():
		var x := Game.key_x(k)
		var y := Game.key_y(k)
		for lado in [0, -1, 1]:                                # y uno a cada lado: de cerca se mira en diagonal
			var c := _tapa_a(x + lado * absi(d[1]), y + lado * absi(d[0]), d)
			if c.is_empty():
				if lado == 0:
					break
				continue
			var kk := Game.key(c[0], c[1])
			_meta[kk] = minf(_meta.get(kk, ENTERO), c[2])


# Cada cuadro: mira qué hay que ver y lleva cada mamparo a su altura.
func poner(delta: float, ya: bool = false) -> void:
	if _tex == null or t.H == null:
		return
	_alta(0, 0)                                              # la lista, al día
	_medir()
	var cambio := ya
	for k in _muros:
		var x := Game.key_x(k)
		var y := Game.key_y(k)
		var i := y * _w + x
		var tope: float = _muros[k]
		var meta: float = minf(_meta.get(k, tope), tope)
		var va: float = minf(_alto[i], tope)
		if absf(va - meta) < 0.001 and not ya:
			continue
		va = meta if ya or t.reduced else move_toward(va, meta, RITMO * delta)
		_alto[i] = va
		_img.set_pixel(x, y, Color(1.0 if va >= tope - 0.001 else va / ENTERO, 0, 0))
		cambio = true
	if cambio:
		_tex.update(_img)


# A qué altura se ve ahora la casilla.
func alto(x: int, y: int) -> float:
	return _alto[y * _w + x] if _alta(x, y) else ENTERO


# Queda entre la cámara y una casilla que se pisa.
func adelante(x: int, y: int) -> bool:
	var d: Array = HACIA_LA_CAMARA[t.frente()]
	return Game.walkable(t.s, x - d[0], y - d[1]) or Game.tile_at(t.s, x - d[0], y - d[1]) == "^"


# Mientras se mueve una pieza, el cursor pasa por encima de los mamparos que tapan: lo que se
# toca es la casilla de atrás.
func alto_al_tocar(x: int, y: int) -> float:
	if not _alta(x, y):
		return ENTERO
	var d: Array = HACIA_LA_CAMARA[t.frente()]
	var c := _tapa_a(x - d[0], y - d[1], d) if Game.walkable(t.s, x - d[0], y - d[1]) else []
	return c[2] if not c.is_empty() else _alto[y * _w + x]
