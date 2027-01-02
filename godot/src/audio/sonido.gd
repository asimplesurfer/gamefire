extends Node
# Los efectos de sonido. Los WAV de res://audio/ los sintetiza tools/sonido/sonidos.py;
# acá solo se cargan y se reparten entre unas pocas voces.
#
#   sonido.tocar("apoya")                 a su volumen, con una variación chica de tono
#   sonido.tocar("apoya", -9.0, 1.15)     más bajo y más agudo
#
# El tablero y la interfaz no conocen este nodo: reciben `tocar` como un Callable.

const DIR := "res://audio/"
const NOMBRES := [
	"toma", "apoya", "desliza", "cursor", "menu", "confirmar", "cancelar", "pagina",
	"tajo", "arco", "golpe", "golpe_fuerte", "bloqueo", "fallo", "cae", "cura", "escapa",
	"puerta", "palanca", "agua", "arrastre", "derrumbe",
	"turno", "turno_vecinos", "turno_guardia", "victoria", "derrota",
	"racha", "soldar", "sellada", "enjambre", "anclaje", "alarma", "laser", "exp", "nivel", "deshielo", "revienta", "apagon",
	"burbuja", "burbuja_rota", "senuelo",
	"cosecha", "muerde", "infesta", "fuego", "temblor", "coloso", "arbol",
	"sirena", "motor", "grieta", "espuma", "portazo", "radio", "empuje", "tiron",
	"vapor", "hielo", "boveda", "baliza", "giro", "desprende", "compuerta", "motores", "logro1", "logro2", "logro3", "logro4"]
const VOCES := 12
const AJUSTES := "user://lastre.ajustes.json"
const SEPARACION := 45                  # ms: el mismo sonido no se repite antes (varias piezas a la vez dan un solo golpe)

var activo := true
var cuenta := {}                        # nombre -> cuántas veces sonó (lo miran las pruebas)
var _voces: Array = []
var _streams := {}
var _ultimo := {}                       # nombre -> ms del último disparo
var _turno := 0


func _ready() -> void:
	for n in NOMBRES:
		var st = load(DIR + n + ".wav")
		if st != null:
			_streams[n] = st
	for i in VOCES:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_voces.append(p)
	_leer()


func tocar(nombre: String, db: float = 0.0, tono: float = 1.0, variar: float = 0.04) -> void:
	if not activo:
		return
	var st = _streams.get(nombre)
	if st == null:
		return
	var ahora := Time.get_ticks_msec()
	if ahora - int(_ultimo.get(nombre, -100000)) < SEPARACION:
		return
	_ultimo[nombre] = ahora
	cuenta[nombre] = int(cuenta.get(nombre, 0)) + 1
	var p: AudioStreamPlayer = _libre()
	p.stream = st
	p.volume_db = db
	p.pitch_scale = maxf(0.1, tono * (1.0 + randf_range(-variar, variar)))
	p.play()


# Corta todo lo que esté sonando.
func callar() -> void:
	for p in _voces:
		p.stop()


# Una voz que no esté sonando; si están todas ocupadas, se pisa la más vieja.
func _libre() -> AudioStreamPlayer:
	for p in _voces:
		if not p.playing:
			return p
	_turno = (_turno + 1) % VOCES
	return _voces[_turno]


func alternar() -> void:
	activo = not activo
	if not activo:
		callar()
	_guardar()


# ---------- el ajuste se recuerda entre partidas ----------

func _leer() -> void:
	if not FileAccess.file_exists(AJUSTES):
		return
	var f := FileAccess.open(AJUSTES, FileAccess.READ)
	if f == null:
		return
	var d = JSON.parse_string(f.get_as_text())
	if d is Dictionary:
		activo = bool(d.get("sonido", true))


func _guardar() -> void:
	var f := FileAccess.open(AJUSTES, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify({"sonido": activo}))
