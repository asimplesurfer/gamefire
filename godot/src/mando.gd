extends Node
# El mando. No sabe jugar: traduce cada botón a la tecla que hace lo mismo y se la pasa a
# main.gd (_tecla), así con el mando se puede todo lo que se puede con el teclado, y nada
# aparte. Las dos palancas: la izquierda mueve el cursor o el foco, como la cruceta; la
# derecha corre la cámara o, con un texto largo abierto, lo desliza.
#
#   cruceta / palanca izq.   el cursor, el menú, el foco de una pantalla
#   ✕  confirmar             ○  volver
#   △  la ficha de detalle   □  la zona de peligro
#   R2 / L2                  la pieza que falta mover, siguiente o anterior (y su ficha)
#   R1 / L1                  girar la cámara
#   R3 / L3                  acercar y alejar
#   Options                  el menú del mapa (en una charla, saltarla)
#
# Los nombres son los de PlayStation; en un mando de Xbox o de Nintendo se usan los mismos
# lugares, y la interfaz los nombra como los llama ese mando (ver BOTONES).

const MUERTA := 0.5                         # cuánto hay que empujar la palanca izquierda para que cuente
const SUELTA := 0.35
const PRIMERA := 0.34                       # al dejar apretado: cuánto espera para repetir, y cada cuánto repite
const REPITE := 0.105
const PASEO := 950.0                        # la cámara, en unidades de pantalla por segundo

# Cómo se llama cada acción en la interfaz, según con qué se está jugando.
const BOTONES := {
	"teclado": {"confirmar": "Enter", "volver": "Esc", "ficha": "F", "peligro": "P", "siguiente": "N", "anterior": "Mayús+N", "girar": "Q y E", "menu": "M", "saltar": "Tab", "moverse": "Flechas"},
	"ps": {"confirmar": "✕", "volver": "○", "ficha": "△", "peligro": "□", "siguiente": "R2", "anterior": "L2", "girar": "L1 y R1", "menu": "Options", "saltar": "Options", "moverse": "Cruceta"},
	"xbox": {"confirmar": "A", "volver": "B", "ficha": "Y", "peligro": "X", "siguiente": "RT", "anterior": "LT", "girar": "LB y RB", "menu": "Menú", "saltar": "Menú", "moverse": "Cruceta"},
	"nintendo": {"confirmar": "B", "volver": "A", "ficha": "X", "peligro": "Y", "siguiente": "ZR", "anterior": "ZL", "girar": "L y R", "menu": "+", "saltar": "+", "moverse": "Cruceta"}}

const TECLA_DE := {
	JOY_BUTTON_A: KEY_ENTER, JOY_BUTTON_B: KEY_ESCAPE, JOY_BUTTON_Y: KEY_F, JOY_BUTTON_X: KEY_P,
	JOY_BUTTON_START: KEY_M, JOY_BUTTON_LEFT_SHOULDER: KEY_Q, JOY_BUTTON_RIGHT_SHOULDER: KEY_E,
	JOY_BUTTON_LEFT_STICK: KEY_MINUS, JOY_BUTTON_RIGHT_STICK: KEY_PLUS,
	JOY_BUTTON_DPAD_UP: KEY_UP, JOY_BUTTON_DPAD_DOWN: KEY_DOWN, JOY_BUTTON_DPAD_LEFT: KEY_LEFT, JOY_BUTTON_DPAD_RIGHT: KEY_RIGHT}
const FLECHAS := [KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT]

var main                                    # quien juega
var _palanca := Vector2.ZERO                # la izquierda
var _mira := Vector2.ZERO                   # la derecha
var _gatillo := {JOY_AXIS_TRIGGER_LEFT: false, JOY_AXIS_TRIGGER_RIGHT: false}
var _de_palanca := 0                        # la flecha que está haciendo la palanca, y la que hace la cruceta
var _de_cruceta := 0
var _repite := 0.0


func _ready() -> void:
	Input.joy_connection_changed.connect(_soltar_todo)


# De qué familia es el mando, por el nombre que da (o por su fabricante, que en el navegador
# viene en el nombre). Si no se sabe, se nombra como uno de PlayStation.
static func familia(nombre: String) -> String:
	var n := nombre.to_lower()
	for pista in ["xbox", "x-box", "xinput", "microsoft", "045e"]:
		if n.contains(pista):
			return "xbox"
	for pista in ["nintendo", "switch", "joy-con", "joycon", "057e"]:
		if n.contains(pista):
			return "nintendo"
	return "ps"


# Lo que llega del mando. Devuelve si era suyo.
func evento(e: InputEvent) -> bool:
	if e is InputEventJoypadButton:
		main.usar_mando(familia(Input.get_joy_name(e.device)))
		if not TECLA_DE.has(e.button_index):
			return true
		var tecla: int = TECLA_DE[e.button_index]
		if FLECHAS.has(tecla):
			if e.pressed:
				_de_cruceta = tecla
				_repite = PRIMERA
				_apretar(tecla)
			elif _de_cruceta == tecla:
				_de_cruceta = 0
		elif e.pressed:
			_apretar(tecla)
		return true
	if e is InputEventJoypadMotion:
		match e.axis:
			JOY_AXIS_LEFT_X:
				_palanca.x = e.axis_value
				_mover_palanca(e.device)
			JOY_AXIS_LEFT_Y:
				_palanca.y = e.axis_value
				_mover_palanca(e.device)
			JOY_AXIS_RIGHT_X:
				_mira.x = e.axis_value
			JOY_AXIS_RIGHT_Y:
				_mira.y = e.axis_value
			JOY_AXIS_TRIGGER_LEFT, JOY_AXIS_TRIGGER_RIGHT:
				var estaba: bool = _gatillo[e.axis]
				var aprieta: bool = e.axis_value > (SUELTA if estaba else MUERTA)
				_gatillo[e.axis] = aprieta
				if aprieta and not estaba:
					main.usar_mando(familia(Input.get_joy_name(e.device)))
					_apretar(KEY_N, e.axis == JOY_AXIS_TRIGGER_LEFT)
		return true
	return false


# La palanca izquierda hace de cruceta: una dirección por vez, la que más empuja.
func _mover_palanca(aparato: int) -> void:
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
		main.usar_mando(familia(Input.get_joy_name(aparato)))
		_apretar(tecla)


func _apretar(tecla: int, mayus: bool = false) -> void:
	var e := InputEventKey.new()
	e.keycode = tecla as Key
	e.shift_pressed = mayus
	e.pressed = true
	main._tecla(e)


func _process(delta: float) -> void:
	var tecla := _de_cruceta if _de_cruceta != 0 else _de_palanca
	if tecla != 0:
		_repite -= delta
		if _repite <= 0.0:
			_repite = REPITE
			_apretar(tecla)
	if _mira.length() > 0.2:
		main.usar_mando("")
		main.correr_camara(_mira * minf(1.0, (_mira.length() - 0.2) / 0.7) * PASEO * delta)


# Si el mando se desconecta con algo apretado, no avisa que se soltó: se da por soltado todo.
func _soltar_todo(_aparato: int, _conectado: bool) -> void:
	_de_cruceta = 0
	_de_palanca = 0
	_palanca = Vector2.ZERO
	_mira = Vector2.ZERO
	for g in _gatillo:
		_gatillo[g] = false
