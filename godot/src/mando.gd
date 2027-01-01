extends Node
# El mando. No sabe jugar: traduce cada botón a la tecla que hace lo mismo y se la pasa a
# main.gd (_tecla), así con el mando se puede todo lo que se puede con el teclado, y nada
# aparte. Las dos palancas: la izquierda mueve el cursor o el foco, como la cruceta; la
# derecha, hacia arriba acerca la cámara y hacia abajo la aleja (o, con un texto largo
# abierto, lo desliza), y hacia los costados hace lo mismo que L1 y R1. En los logros, mueve el
# plano para cualquier lado.
#
#   cruceta / palanca izq.   el cursor, el menú, el foco de una pantalla
#   ✕  confirmar             ○  volver
#   △  la ficha de detalle   □  la zona de peligro
#   R2 / L2                  la pieza que falta mover, siguiente o anterior (y su ficha)
#   R1 / L1, palanca der.    girar la cámara: un cuarto de vuelta por empujón
#   Options                  el menú del mapa (en una charla, saltarla)
#
# Los nombres son los de PlayStation; en un mando de Xbox o de Nintendo se usan los mismos
# lugares, y la interfaz los nombra como los llama ese mando (ver BOTONES).
#
# No todos los mandos dicen qué botón es cuál. Los que el navegador (o Godot) conoce llegan ya
# ordenados; los demás numeran sus botones cada uno a su manera, y la cruceta no son botones
# sino un eje que da vueltas. Qué hace cada botón de un mando es su perfil:
#
#   1. el que haya elegido el jugador en la pantalla para configurarlo (queda guardado),
#   2. si llega ordenado, el estándar,
#   3. si no, el de la tabla data/mandos.json, por su fabricante y producto,
#   4. y si no está, el orden más común entre los genéricos (△ ○ ✕ □ L1 R1 L2 R2).

const MUERTA := 0.5                         # cuánto hay que empujar la palanca izquierda para que cuente
const SUELTA := 0.35
const PRIMERA := 0.34                       # al dejar apretado: cuánto espera para repetir, y cada cuánto repite
const REPITE := 0.105

# Cómo se llama cada acción en la interfaz, según con qué se está jugando.
const BOTONES := {
	"teclado": {"confirmar": "Enter", "volver": "Esc", "ficha": "F", "peligro": "P", "siguiente": "N", "anterior": "Mayús+N", "girar": "Q y E", "menu": "M", "saltar": "Tab", "moverse": "Flechas"},
	"ps": {"confirmar": "✕", "volver": "○", "ficha": "△", "peligro": "□", "siguiente": "R2", "anterior": "L2", "girar": "L1 y R1", "menu": "Options", "saltar": "Options", "moverse": "Cruceta"},
	"xbox": {"confirmar": "A", "volver": "B", "ficha": "Y", "peligro": "X", "siguiente": "RT", "anterior": "LT", "girar": "LB y RB", "menu": "Menú", "saltar": "Menú", "moverse": "Cruceta"},
	"nintendo": {"confirmar": "B", "volver": "A", "ficha": "X", "peligro": "Y", "siguiente": "ZR", "anterior": "ZL", "girar": "L y R", "menu": "+", "saltar": "+", "moverse": "Cruceta"}}

# Las acciones, y la tecla que hace lo mismo que cada una.
const TECLA_DE := {
	"confirmar": KEY_ENTER, "volver": KEY_ESCAPE, "ficha": KEY_F, "peligro": KEY_P, "menu": KEY_M,
	"girar_izq": KEY_Q, "girar_der": KEY_E, "anterior": KEY_N, "siguiente": KEY_N,
	"arriba": KEY_UP, "abajo": KEY_DOWN, "izquierda": KEY_LEFT, "derecha": KEY_RIGHT}
const DIRECCIONES := ["arriba", "abajo", "izquierda", "derecha"]

# El orden en que cada forma de data/mandos.json nombra los botones (lo mismo en
# tools/godot/mandos.mjs): mira y gira son la palanca derecha, hacia abajo y hacia la derecha. Al
# final va cuántos ejes tiene.
const ORDEN := ["confirmar", "volver", "ficha", "peligro", "girar_izq", "girar_der", "anterior", "siguiente", "menu",
	"arriba", "abajo", "izquierda", "derecha", "mira", "gira"]
const COMUN := "b2 b1 b0 b3 b4 b5 b6 b7 b9 h0.1 h0.4 h0.8 h0.2 a3 a2 4"

# Un perfil: { acción: [mandada, …] }, y cada mandada es una de estas tres:
#   ["b", n]      el botón n
#   ["e", n, s]   el eje n, empujado hacia el lado s (1 o -1)
#   ["h", n, i]   el eje n, que es una cruceta: va de -1 (arriba) a 1 en siete pasos, a favor del
#                 reloj; i es el paso, de 0 a 7. Suelta, da un valor fuera de ese rango (o 0, hasta
#                 que se la toca por primera vez)
const ESTANDAR := {
	"confirmar": [["b", JOY_BUTTON_A]], "volver": [["b", JOY_BUTTON_B]], "ficha": [["b", JOY_BUTTON_Y]], "peligro": [["b", JOY_BUTTON_X]],
	"girar_izq": [["b", JOY_BUTTON_LEFT_SHOULDER]], "girar_der": [["b", JOY_BUTTON_RIGHT_SHOULDER]],
	"anterior": [["e", JOY_AXIS_TRIGGER_LEFT, 1]], "siguiente": [["e", JOY_AXIS_TRIGGER_RIGHT, 1]], "menu": [["b", JOY_BUTTON_START]],
	"arriba": [["b", JOY_BUTTON_DPAD_UP]], "abajo": [["b", JOY_BUTTON_DPAD_DOWN]], "izquierda": [["b", JOY_BUTTON_DPAD_LEFT]], "derecha": [["b", JOY_BUTTON_DPAD_RIGHT]],
	"mira": [["e", JOY_AXIS_RIGHT_Y, 1]], "gira": [["e", JOY_AXIS_RIGHT_X, 1]]}
const EJE_CRUCETA := 9                      # en qué eje pone la cruceta un navegador, en Windows y en Mac
const PASO_DE := {"arriba": 0, "derecha": 2, "abajo": 4, "izquierda": 6}
const GUARDADO := "user://mandos.v1.json"

var main                                    # quien juega
var _palanca := Vector2.ZERO                # la izquierda
var _mira := 0.0                            # la derecha, de arriba (-1) abajo (1)
var _gira := 0.0                            # y de izquierda (-1) a derecha (1)
var _giro := false                          # ya giró con este empujón: hasta soltarla no gira otra vez
var _de_palanca := 0                        # la flecha que está haciendo la palanca
var _de_cruceta: Array[int] = []            # las de la cruceta que están apretadas: manda la última
var _repite := 0.0
var _aparatos := {}                         # por número de mando: { clave, familia, perfil, ejes, apretadas }
var _tabla = null                           # data/mandos.json, si hizo falta
var _elegidos = null                        # lo que configuró el jugador: { clave del mando: perfil }


func _ready() -> void:
	Input.joy_connection_changed.connect(func(aparato: int, _conectado: bool):
		_aparatos.erase(aparato)
		_soltar_todo()
		main.hud.con_mandos(hay()))


# Si el mando se desconecta con algo apretado, no avisa que se soltó: se da por soltado todo.
func _soltar_todo() -> void:
	_de_cruceta.clear()
	_de_palanca = 0
	_palanca = Vector2.ZERO
	_mira = 0.0
	_gira = 0.0
	_giro = false
	for n in _aparatos:
		_aparatos[n].apretadas.clear()


# Hay un mando a la vista. Un navegador recién lo muestra cuando se le aprieta algo.
func hay() -> bool:
	return not _aparatos.is_empty() or not Input.get_connected_joypads().is_empty()


# ---------- qué mando es ----------

# De qué familia es, por el nombre que da (o por su fabricante, que en el navegador viene en el
# nombre). Si no se sabe, se nombra como uno de PlayStation.
static func familia(nombre: String) -> String:
	var n := nombre.to_lower()
	for pista in ["xbox", "x-box", "xinput", "microsoft", "045e"]:
		if n.contains(pista):
			return "xbox"
	for pista in ["nintendo", "switch", "joy-con", "joycon", "057e"]:
		if n.contains(pista):
			return "nintendo"
	return "ps"


func _aparato(n: int) -> Dictionary:
	if not _aparatos.has(n):
		var nombre := Input.get_joy_name(n)
		presentar(n, nombre, Input.get_joy_guid(n), nombre == "" or Input.is_joy_known(n))
	return _aparatos[n]


# Anota un mando. ordenado: llega con los botones en el orden estándar.
func presentar(n: int, nombre: String, guid: String, ordenado: bool) -> void:
	var clave := "%s|%s" % [guid, nombre]
	var a := {"clave": clave, "familia": familia(nombre), "ejes": {}, "apretadas": {}, "nombre": nombre, "guid": guid, "ordenado": ordenado}
	_aparatos[n] = a
	var perfil := _de_fabrica(a)
	if _guardados().has(clave):                              # puede ser de cuando la palanca derecha no giraba
		var suyo: Dictionary = _guardados()[clave]
		var ya: Array = suyo.values().reduce(func(todas, m): return todas + m, []).map(func(m): return [str(m[0]), int(m[1])])
		perfil = suyo.merged({"gira": perfil.get("gira", []).filter(func(m): return not ya.has([m[0], m[1]]))})
	_poner_perfil(a, perfil)
	main.hud.con_mandos(true)


func _de_fabrica(a: Dictionary) -> Dictionary:
	if a.ordenado:
		return ESTANDAR
	var web: bool = a.guid.length() < 32
	var forma := forma_de(a.guid, a.nombre)
	var perfil := perfil_de(forma if forma != "" else COMUN, a.guid.begins_with("Linux"), web)
	if forma == "" and web:                                  # no está en la tabla: puede que la cruceta sí sean botones
		for i in 4:
			perfil[DIRECCIONES[i]].append(["b", 12 + i])
	return perfil


# La forma de un mando que no llega ordenado, según la tabla. Vacía, si no está.
func forma_de(guid: String, nombre: String) -> String:
	var id := ""
	var r := RegEx.create_from_string("(?i)vendor: *([0-9a-f]{4}) *product: *([0-9a-f]{4})").search(nombre)
	if r != null:
		id = (r.get_string(1) + r.get_string(2)).to_lower()
	elif guid.length() == 32:                                # el de SDL: fabricante y producto con los bytes al revés
		id = guid.substr(10, 2) + guid.substr(8, 2) + guid.substr(18, 2) + guid.substr(16, 2)
	elif guid.length() >= 8:                                 # el del navegador: el sistema, el fabricante y el producto
		id = guid.right(8).to_lower()
	if _tabla == null:
		_tabla = JSON.parse_string(FileAccess.get_file_as_string("res://data/mandos.json"))
	return str(_tabla.formas[int(_tabla.mandos[id])]) if _tabla.mandos.has(id) else ""


# De la forma que usa la tabla ("b2 b1 … h0.1 … a3 4") a un perfil. La tabla numera los ejes de
# corrido; un navegador, en Windows y en Mac, les da a cada uno su lugar fijo: X Y Z Rx Ry Rz son
# del 0 al 5, y la cruceta es el 9. Con menos de seis ejes no se sabe cuáles faltan, pero el
# último casi siempre es el Rz: se escuchan los dos lugares.
static func perfil_de(forma: String, linux: bool, web: bool) -> Dictionary:
	var partes := forma.split(" ")
	var ejes := int(partes[partes.size() - 1])
	var perfil := {}
	for i in ORDEN.size():
		var p: String = partes[i] if i < partes.size() else ""
		var accion: String = ORDEN[i]
		if p.begins_with("b"):
			perfil[accion] = [["b", int(p.substr(1))]]
		elif p.begins_with("h"):
			if not web:                                      # Godot, suelto, sí la entrega como botones
				perfil[accion] = ESTANDAR[accion]
			elif linux:                                      # dos ejes más, detrás de los otros
				perfil[accion] = [["e", ejes + (0 if accion in ["izquierda", "derecha"] else 1), -1 if accion in ["izquierda", "arriba"] else 1]]
			else:
				perfil[accion] = [["h", EJE_CRUCETA, PASO_DE.get(accion, 0)]]
		elif p != "":
			var lado := -1 if p.begins_with("-") or p.ends_with("~") else 1
			var n := int(p.trim_prefix("+").trim_prefix("-").trim_prefix("a"))
			perfil[accion] = [["e", n, lado]]
			if web and not linux and ejes < 6 and n == ejes - 1 and n > 2:
				perfil[accion].append(["e", 5, lado])
	return perfil


# El perfil, dado vuelta para buscar por botón y por eje.
func _poner_perfil(a: Dictionary, perfil: Dictionary) -> void:
	a["perfil"] = perfil
	a["botones"] = {}
	a["de_eje"] = {}
	for accion in perfil:
		for m in perfil[accion]:
			var donde: Dictionary = a.botones if m[0] == "b" else a.de_eje
			var n := int(m[1])
			if not donde.has(n):
				donde[n] = []
			donde[n].append([accion, str(m[0]), int(m[2]) if m.size() > 2 else 0])


func _guardados() -> Dictionary:
	if _elegidos == null:
		_elegidos = {}
		if FileAccess.file_exists(GUARDADO):
			var d = JSON.parse_string(FileAccess.get_file_as_string(GUARDADO))
			if d is Dictionary:
				_elegidos = d
	return _elegidos


func _guardar() -> void:
	var f := FileAccess.open(GUARDADO, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(_elegidos))
		f.close()


# ---------- lo que llega ----------

# Devuelve si era del mando.
func evento(e: InputEvent) -> bool:
	if e is InputEventJoypadButton:
		var a := _aparato(e.device)
		if _paso >= 0:
			_configurar(e, a)
			return true
		for m in a.botones.get(int(e.button_index), []):
			_accion(m[0], e.pressed)
		main.usar_mando(a.familia)
		return true
	if e is InputEventJoypadMotion:
		var a := _aparato(e.device)
		var n := int(e.axis)
		var v: float = e.axis_value
		if _paso >= 0:
			_configurar(e, a)
			a.ejes[n] = v
			return true
		a.ejes[n] = v
		if n == JOY_AXIS_LEFT_X or n == JOY_AXIS_LEFT_Y:
			_palanca[n] = v
			_mover_palanca(a)
		for m in a.de_eje.get(n, []):
			if m[0] == "mira":
				_mira = v * m[2] if absf(v) <= 1.05 else 0.0
				continue
			if m[0] == "gira":
				_gira = v * m[2] if absf(v) <= 1.05 else 0.0
				_girar_con_palanca(a)
				continue
			var estaba: bool = a.apretadas.get(m[0], false)
			var ahora: bool = _en_la_cruceta(v, m[2]) if m[1] == "h" else (absf(v) <= 1.05 and v * m[2] > (SUELTA if estaba else MUERTA))
			if ahora != estaba:
				a.apretadas[m[0]] = ahora
				if ahora:
					main.usar_mando(a.familia)
				_accion(m[0], ahora)
		return true
	return false


# Hacia dónde apunta una cruceta que llega como un eje: el paso, de 0 a 7, o -1 si está suelta.
static func paso_de_cruceta(v: float) -> int:
	var p := (v + 1.0) * 3.5
	return roundi(p) if absf(v) <= 1.05 and absf(p - roundf(p)) < 0.2 else -1


# En una esquina valen las dos direcciones.
static func _en_la_cruceta(v: float, paso: int) -> bool:
	var p := paso_de_cruceta(v)
	return p >= 0 and mini(posmod(p - paso, 8), posmod(paso - p, 8)) <= 1


func _accion(accion: String, aprieta: bool) -> void:
	if not TECLA_DE.has(accion):
		return
	var tecla: int = TECLA_DE[accion]
	if DIRECCIONES.has(accion):
		_de_cruceta.erase(tecla)
		if aprieta:
			_de_cruceta.append(tecla)
			_repite = PRIMERA
			_apretar(tecla)
	elif aprieta:
		_apretar(tecla, accion == "anterior")


# La palanca izquierda hace de cruceta: una dirección por vez, la que más empuja.
func _mover_palanca(a: Dictionary) -> void:
	var fuerza := maxf(absf(_palanca.x), absf(_palanca.y))
	if fuerza < (SUELTA if _de_palanca != 0 else MUERTA):
		_de_palanca = 0
		return
	var tecla: int
	if absf(_palanca.x) > absf(_palanca.y):
		tecla = KEY_RIGHT if _palanca.x > 0 else KEY_LEFT
	else:
		tecla = KEY_DOWN if _palanca.y > 0 else KEY_UP
	if tecla != _de_palanca:
		_de_palanca = tecla
		_repite = PRIMERA
		main.usar_mando(a.familia)
		_apretar(tecla)


# La palanca derecha, hacia un costado: lo mismo que R1 o L1, una vez por empujón. En diagonal manda
# el lado hacia el que más empuja.
func _girar_con_palanca(a: Dictionary) -> void:
	if absf(_gira) < SUELTA:
		_giro = false
	elif not _giro and absf(_gira) > MUERTA and absf(_gira) > absf(_mira) and not main.hud.logros_open():
		_giro = true
		main.usar_mando(a.familia)
		_apretar(TECLA_DE["girar_der" if _gira > 0 else "girar_izq"])


func _apretar(tecla: int, mayus: bool = false) -> void:
	var e := InputEventKey.new()
	e.keycode = tecla as Key
	e.shift_pressed = mayus
	e.pressed = true
	main._tecla(e)


func _process(delta: float) -> void:
	if _paso >= 0:
		return
	var tecla: int = _de_palanca if _de_cruceta.is_empty() else _de_cruceta.back()
	if tecla != 0:
		_repite -= delta
		if _repite <= 0.0:
			_repite = REPITE
			_apretar(tecla)
	var derecha := Vector2(_gira, _mira)
	if derecha.length() > 0.2:
		main.usar_mando("")
		main.palanca_derecha(derecha.normalized() * minf(1.0, (derecha.length() - 0.2) / 0.7), delta)


# ---------- configurarlo a mano ----------

# Pide los botones de a uno, en este orden (ver show_mapeo en src/ui/hud.gd). Desde el
# tercero, el de confirmar omite y el de volver retrocede.
const PASOS := [
	["confirmar", "Confirmar"], ["volver", "Volver"], ["ficha", "Ficha del personaje"], ["peligro", "Zona de peligro"],
	["arriba", "Mover hacia arriba"], ["abajo", "Mover hacia abajo"], ["izquierda", "Mover hacia la izquierda"], ["derecha", "Mover hacia la derecha"],
	["girar_izq", "Girar la cámara a la izquierda"], ["girar_der", "Girar la cámara a la derecha"],
	["anterior", "Pieza anterior"], ["siguiente", "Pieza siguiente"], ["menu", "Menú"],
	["mira", "Palanca derecha, hacia abajo"], ["gira", "Palanca derecha, hacia la derecha"]]

var _paso := -1                             # el que se está pidiendo; PASOS.size() es la pantalla de «listo»
var _nuevo := {}
var _quien = null                           # el mando que se configura: el primero que se mueva
var _bajos := {}                            # los botones que siguen apretados y los ejes fuera de lugar. Mientras
var _fuera := {}                            # haya alguno no se toma otro: un gatillo suele ser las dos cosas
var _reposo := {}                           # dónde queda cada eje al soltarlo: algunos gatillos, en -1


func configurando() -> bool:
	return _paso >= 0


func configurar() -> void:
	_soltar_todo()
	_nuevo = {}
	_quien = null
	_bajos = {}
	_fuera = {}
	_reposo = {}
	_paso = 0
	_mostrar_paso()


func dejar_de_configurar() -> void:
	_paso = -1
	_soltar_todo()
	main.hud.close_mapeo()


# Olvida lo elegido para el mando que se está usando y vuelve a lo que traía.
func de_fabrica() -> void:
	for n in _aparatos:
		if _guardados().erase(_aparatos[n].clave):
			_poner_perfil(_aparatos[n], _de_fabrica(_aparatos[n]))
	_guardar()
	dejar_de_configurar()


func omitir() -> void:
	if _paso < 0 or _paso >= PASOS.size():
		return
	_nuevo.erase(PASOS[_paso][0])
	_avanzar(1)


func _mostrar_paso(nota: String = "") -> void:
	var hay_guardado := false
	for n in _aparatos:
		hay_guardado = hay_guardado or _guardados().has(_aparatos[n].clave)
	main.hud.show_mapeo(_paso, PASOS, nota, hay_guardado)


func _avanzar(cuanto: int) -> void:
	_paso = clampi(_paso + cuanto, 0, PASOS.size())
	if cuanto < 0:
		_nuevo.erase(PASOS[_paso][0])
	if _paso == PASOS.size() and _quien != null:
		for accion in ESTANDAR:                              # lo omitido no queda haciendo otra cosa
			if not _nuevo.has(accion):
				_nuevo[accion] = []
		_guardados()[_quien.clave] = _nuevo.duplicate(true)
		_poner_perfil(_quien, _guardados()[_quien.clave])
		_guardar()
	_mostrar_paso()


func _configurar(e: InputEvent, a: Dictionary) -> void:
	if _quien != null and not is_same(_quien, a):
		return
	var m: Array
	if e is InputEventJoypadButton:
		var libre := _bajos.is_empty() and _fuera.is_empty()
		if not e.pressed:
			_bajos.erase(e.button_index)
			return
		_bajos[e.button_index] = true
		if not libre:
			return
		m = ["b", int(e.button_index)]
	else:
		var n := int(e.axis)
		var v: float = e.axis_value
		if not _reposo.has(n):
			var antes: float = a.ejes.get(n, v)
			_reposo[n] = 2.0 if absf(antes) > 1.05 else (-1.0 if antes < -0.9 and n > JOY_AXIS_LEFT_Y and n != EJE_CRUCETA else 0.0)
		if absf(v) > 1.05:
			_reposo[n] = 2.0
		var gira: bool = n == EJE_CRUCETA or _reposo[n] == 2.0       # la cruceta de un mando que no llega ordenado
		var suelto: bool = paso_de_cruceta(v) < 0 if gira else absf(v - _reposo[n]) < SUELTA
		if suelto:
			_fuera.erase(n)
			return
		if _fuera.has(n) or (not gira and absf(v) < 0.7):
			return
		var libre := _bajos.is_empty() and _fuera.is_empty()
		_fuera[n] = true
		if not libre:
			return
		m = ["h", n, paso_de_cruceta(v)] if gira else ["e", n, 1 if v > 0 else -1]
	if _paso >= PASOS.size():                                # ya está: cualquiera cierra
		dejar_de_configurar()
		return
	_quien = a
	var accion: String = PASOS[_paso][0]
	if m[0] == "e" and int(m[1]) <= JOY_AXIS_LEFT_Y:        # la palanca izquierda mueve siempre
		if DIRECCIONES.has(accion):
			omitir()
		return
	var usado := ""
	for otra in _nuevo:
		if _nuevo[otra] == [m]:
			usado = otra
	if usado == "confirmar" and _paso >= 2:
		omitir()
	elif usado == "volver" and _paso >= 2:
		_avanzar(-1)
	elif usado != "":
		_mostrar_paso("Ese ya se usó para otra cosa: hace falta uno distinto.")
	else:
		_nuevo[accion] = [m]
		_avanzar(1)
