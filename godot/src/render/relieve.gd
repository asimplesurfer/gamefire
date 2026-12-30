extends RefCounted
# El relieve del mapa: a qué altura queda el piso (o el techo) de cada casilla, y de qué
# está hecho cada edificio. Todo el capítulo es un distrito pobre del Borde: los
# edificios son contenedores apilados, cada uno con su color y su alto, salvo los que
# envuelven un puesto de guardia, que son de chapa blindada.
# Las alturas van en casillas: la calle está en 0, la pasarela en 1.
#
# Se usa así: var H = Relieve.new(s, filas); H.at(x, y), H.post(x, y), H.color(x, y).

const Data = preload("res://src/data/data.gd")

const BASE := 1.3                 # espesor de la placa por debajo de la calle
const PUESTO_H := 1.25
const CORTE_DEL_FRENTE := 0.3     # hasta dónde se corta un mamparo de la nave que queda entre la cámara y la sala
const HACIA_LA_CAMARA := [[0, 1], [-1, 0], [0, -1], [1, 0]]   # por lado donde está la cámara: 0 sur, 1 oeste, 2 norte, 3 este
const PUESTO := "gsDd"
const COLORES := ["oxido", "teja", "oxido", "arena", "teja", "oxido"]   # una sola familia, tres tonos
const ALTOS := [1.1, 1.3, 1.5, 1.7]

var w := 0
var rows := 0
var _s: Dictionary
var _h := PackedFloat32Array()
var _post := PackedByteArray()
var _color := PackedByteArray()


# Número pseudoaleatorio estable por casilla (el mismo que da la versión web).
static func azar(x: int, y: int, salt: int = 0) -> float:
	var h: int = (x * 374761393 + y * 668265263 + salt * 2147483647) & 0xFFFFFFFF
	h = ((h ^ (h >> 13)) * 1274126177) & 0xFFFFFFFF
	return float(h ^ (h >> 16)) / 4294967296.0


# Para las filas que quedan: at(x, y) la altura (-BASE fuera del mapa o en una fila
# caída), post(x, y) si el edificio es la cáscara blindada de un puesto de guardia y
# color(x, y) el papel del contenedor cuando no lo es.
# frente: de qué lado del mapa está la cámara (ver tablero.frente()); -1 si no importa. En
# la nave, los mamparos que quedan entre la cámara y una casilla pisable van cortados a la
# altura de un zócalo: así no tapan a las piezas de esa orilla, gire como gire la cámara.
func _init(s: Dictionary, filas: int = -1, frente: int = -1) -> void:
	_s = s
	w = s.w
	rows = s.h - s.fallen if filas < 0 else filas
	var n := w * rows
	_h.resize(n)
	_post.resize(n)
	_color.resize(n)
	for y in rows:
		for x in w:
			var ch: String = s.tiles[y][x]
			var i := y * w + x
			if ch == "B":                                      # una abertura del casco: hueco, se ve a través
				_h[i] = -BASE
				continue
			if ch == "[" or ch == "]":                          # la puerta de la bodega es una pieza (tunel.gd): debajo va el piso
				_h[i] = 0.0
				continue
			if ch == "^":                                       # la nave que el perforador todavía no abrió va encima (macizo.gd): debajo ya está el túnel
				_h[i] = 0.0
				continue
			if ch != "#":
				_h[i] = Data.height_of(ch)
				if frente >= 0 and _h[i] > 1.0 and Data.WALLS.has(ch) and _tapa(x, y, HACIA_LA_CAMARA[frente]):
					_h[i] = CORTE_DEL_FRENTE
				continue
			for dy in [-1, 0, 1]:
				for dx in [-1, 0, 1]:
					if PUESTO.contains(_tile(x + dx, y + dy)):
						_post[i] = 1
			if _post[i]:
				_h[i] = PUESTO_H
				continue
			var cx := x >> 1                                   # un contenedor ocupa dos casillas a lo ancho
			_color[i] = int(floor(azar(cx, y, 78) * COLORES.size()))
			var top: float = ALTOS[int(floor(azar(cx, y, 77) * ALTOS.size()))]
			_h[i] = minf(top, 1.1) if Data.is_walkable(_tile(x, y - 1)) else top   # que no tape a quien está detrás


# Un mamparo tapa si, yendo desde él hacia el fondo de la pantalla, hay algo que pisar a
# una o dos casillas: es lo que su altura alcanza a cubrir con la cámara inclinada.
func _tapa(x: int, y: int, d: Array) -> bool:
	for n in [1, 2]:
		var ch := _tile(x - d[0] * n, y - d[1] * n)
		if Data.is_walkable(ch) or ch == "^":
			return true
	return false


func _tile(x: int, y: int) -> String:
	return " " if x < 0 or y < 0 or x >= w or y >= rows else _s.tiles[y][x]


func _inside(x: int, y: int) -> bool:
	return x >= 0 and y >= 0 and x < w and y < rows


func at(x: int, y: int) -> float:
	return _h[y * w + x] if _inside(x, y) else -BASE


func post(x: int, y: int) -> bool:
	return _inside(x, y) and _post[y * w + x] == 1


func color(x: int, y: int) -> String:
	return COLORES[_color[y * w + x] if _inside(x, y) else 0]
