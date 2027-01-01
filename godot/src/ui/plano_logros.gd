extends Control
# Los logros: un plano que no termina, con todas las insignias sueltas, más grandes cuanto más
# difíciles. Las que faltan son un hueco negro con su forma. Se recorre arrastrando (con un envión, si
# se suelta en movimiento), con dos dedos en el panel táctil, con la rueda o con la palanca derecha; se
# acerca y se aleja con Ctrl y la rueda, pellizcando, con L1 y R1 o con + y −. Con las flechas se salta
# de una insignia a la otra, y el plano la sigue. Lo que se sabe de cada una lo cuenta hud.gd cuando se
# la aprieta.
#
# Las insignias las hace tools/arte/logros.py (art/logros). El tamaño y el lugar de cada una salen de
# tools/godot/plano.mjs (godot/data/logros.json), en las medidas del plano, con el centro en (0, 0).

const Data = preload("res://src/data/data.gd")

signal eligio(id: String)
signal abrio(id: String)                    # se la apretó
signal toco_el_plano                        # se apretó donde no hay ninguna

const CERCA := 1.07                         # cuánto crece la elegida
const QUIETO := {"raton": 6.0, "dedo": 14.0}      # hasta cuánto se puede mover sin que deje de ser un toque
const SIGUE := 9.0                          # qué tan rápido llega la vista adonde va
const FRENA := 4.5                          # y qué tan rápido se frena el envión
const RUEDA := 62.0                         # lo que se mueve con cada paso de la rueda

var elegido := ""
var quieto := false                         # sin animaciones
var hueco := Rect2():                       # lo que queda a la vista, sin la ficha
	set(v):
		hueco = v
		_acomodar()

var centro := Vector2.ZERO                  # qué punto del plano está en el medio del hueco
var zoom := 1.0
var _centro_va := Vector2.ZERO              # adónde va, y a cuánto
var _zoom_va := 1.0
var _medio := Vector2.ZERO                  # dónde cae ese punto en la pantalla
var _borde := Rect2()                       # lo que ocupan las insignias
var _monton: Control
var _luz: TextureRect                       # el resplandor detrás de la elegida
var _fondo: ShaderMaterial
var _botones := {}                          # id -> Button
var _datos := {}                            # id -> lo que mandó hud.gd
var _t: Tween
var _dedos := {}                            # los que están apoyados: número -> dónde
var _agarro = null                          # dónde se apretó, mientras puede ser un toque
var _lleva := false                         # lo está arrastrando
var _envion := Vector2.ZERO
var _web = null                             # en un navegador, la rueda llega por acá


# La insignia sola, para el aviso y el final del capítulo: la de verdad, o su hueco si falta.
static func insignia(id: String, lado: float, listo: bool) -> TextureRect:
	var t := TextureRect.new()
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.custom_minimum_size = Vector2(lado, lado)
	var ruta := "res://art/logros/%s%s.webp" % [id, "" if listo else "_falta"]
	t.texture = load(ruta) if ResourceLoader.exists(ruta) else null
	return t


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	clip_contents = true
	var f := ColorRect.new()
	f.set_anchors_preset(Control.PRESET_FULL_RECT)
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fondo = ShaderMaterial.new()
	_fondo.shader = _cuadricula()
	f.material = _fondo
	add_child(f)
	_monton = Control.new()
	_monton.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_monton)
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	g.colors = PackedColorArray([Color(1, 1, 1, 0.62), Color(1, 1, 1, 0.3), Color(1, 1, 1, 0)])
	var r := GradientTexture2D.new()
	r.gradient = g
	r.fill = GradientTexture2D.FILL_RADIAL
	r.fill_from = Vector2(0.5, 0.5)
	r.fill_to = Vector2(1.0, 0.5)
	r.width = 128
	r.height = 128
	_luz = TextureRect.new()
	_luz.texture = r
	_luz.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_luz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_luz.visible = false
	_monton.add_child(_luz)


func _ready() -> void:
	if OS.has_feature("web"):                              # Godot junta los dos sentidos de la rueda en uno: se la lee entera
		_web = JavaScriptBridge.create_callback(_rueda_del_navegador)
		JavaScriptBridge.get_interface("window").addEventListener("wheel", _web)


# El fondo: pizarra gastada, con puntos que van con el plano, para que se note que se mueve.
static func _cuadricula() -> Shader:
	var s := Shader.new()
	s.code = """shader_type canvas_item;
uniform vec2 tam = vec2(100.0);
uniform vec2 esquina = vec2(0.0);
uniform float zoom = 1.0;
float azar(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float nube(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(azar(i), azar(i + vec2(1, 0)), f.x), mix(azar(i + vec2(0, 1)), azar(i + vec2(1, 1)), f.x), f.y);
}
void fragment() {
	vec2 q = esquina + UV * tam / zoom;
	float borron = nube(q / 430.0) * 0.6 + nube(q / 130.0 + 31.0) * 0.28 + nube(q * vec2(0.004, 0.03) + 7.0) * 0.12;
	vec3 c = mix(vec3(0.150, 0.190, 0.215), vec3(0.225, 0.275, 0.305), borron);
	vec2 d = (fract(q / 48.0) - 0.5) * 48.0 * zoom;
	c += vec3(0.16, 0.18, 0.19) * (1.0 - smoothstep(1.0, 2.1, length(d))) * smoothstep(0.28, 0.6, zoom);
	vec2 o = UV - 0.5;
	COLOR = vec4(c * (1.0 - dot(o, o) * 0.62), 1.0);
}"""
	return s


# lista: ver logros_de_la_campania() en main.gd. en: cuál se elige al abrir.
func poner(lista: Array, en: String) -> void:
	for id in _botones:
		_monton.remove_child(_botones[id])
		_botones[id].queue_free()
	_botones.clear()
	_datos.clear()
	_dedos.clear()
	_agarro = null
	_lleva = false
	_envion = Vector2.ZERO
	elegido = ""
	_luz.visible = false
	_borde = Rect2()
	for it in lista:
		var id := str(it.logro.id)
		_datos[id] = it
		var lado: float = Data.PLANO.lados[clampi(int(it.logro.get("dificultad", 1)), 1, 4) - 1]
		var b := Button.new()                              # es un botón para el foco; el ratón y el dedo los atiende el plano
		b.focus_mode = Control.FOCUS_NONE
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		for e in ["normal", "hover", "pressed", "focus", "disabled"]:
			b.add_theme_stylebox_override(e, StyleBoxEmpty.new())
		b.set_meta("sin_marco", true)                     # al elegirla se enciende: no lleva además el marco del foco
		b.size = Vector2(lado, lado)
		b.pivot_offset = b.size / 2.0
		b.position = lugar(id) - b.size / 2.0
		if it.conseguido:                                  # cuelga: hace sombra en la pizarra
			var s := insignia(id, 0, true)
			s.name = "sombra"
			s.modulate = Color(0, 0, 0, 0.45)
			s.size = b.size
			s.position = Vector2(4, 8)
			b.add_child(s)
		var i := insignia(id, 0, it.conseguido)
		i.name = "insignia"
		i.size = b.size
		b.add_child(i)
		b.pressed.connect(func(): abrio.emit(id))
		_monton.add_child(b)
		_botones[id] = b
		var r := Rect2(b.position, b.size)
		_borde = r if _borde.size == Vector2.ZERO else _borde.merge(r)
	_zoom_va = _zoom_justo()
	zoom = _zoom_va * (1.0 if quieto else 0.82)            # al abrir se acerca un poco
	elegir(en)
	centro = _centro_va
	_acomodar()


# ---------- la vista ----------

# A cuánto se ve al abrir: unas cuantas, no todas. Lo demás hay que recorrerlo.
func _zoom_justo() -> float:
	return clampf(minf(hueco.size.x, hueco.size.y) / 880.0, 0.5, 1.5)


# Del todo lejos entran todas.
func _limites() -> Vector2:
	var todas := minf(hueco.size.x / (_borde.size.x + 120.0), hueco.size.y / (_borde.size.y + 120.0))
	return Vector2(minf(todas, _zoom_justo()), _zoom_justo() * 2.2)


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	if _lleva or _envion.length() < 12.0:
		_envion *= exp(-14.0 * delta)                      # si se lo deja quieto antes de soltarlo, no sale disparado
	else:
		_correr(-_envion * delta)
		_envion *= exp(-FRENA * delta)
	var medio := hueco.get_center()
	if centro.is_equal_approx(_centro_va) and is_equal_approx(zoom, _zoom_va) and _medio.is_equal_approx(medio):
		return
	var k := 1.0 if quieto else 1.0 - exp(-SIGUE * delta)
	centro = centro.lerp(_centro_va, k)
	zoom = lerpf(zoom, _zoom_va, k)
	_medio = _medio.lerp(medio, k)
	if centro.distance_to(_centro_va) * zoom < 0.3 and absf(zoom / _zoom_va - 1.0) < 0.0005 and _medio.distance_to(medio) < 0.3:
		centro = _centro_va
		zoom = _zoom_va
		_medio = medio
	_acomodar()


func _acomodar() -> void:
	if _medio == Vector2.ZERO or quieto:
		_medio = hueco.get_center()
	_monton.scale = Vector2(zoom, zoom)
	_monton.position = _medio - centro * zoom
	_fondo.set_shader_parameter("tam", size)
	_fondo.set_shader_parameter("zoom", zoom)
	_fondo.set_shader_parameter("esquina", -_monton.position / zoom)


# Mueve la vista px píxeles, sin perder de vista las insignias.
func mover(px: Vector2) -> void:
	_envion = Vector2.ZERO
	_correr(px)


func _correr(px: Vector2) -> void:
	_centro_va = (_centro_va + px / _zoom_va).clamp(_borde.position, _borde.end)
	centro = (centro + px / zoom).clamp(_borde.position, _borde.end)
	_acomodar()


# Acerca (más de 1) o aleja, sin que se mueva lo que está en ese punto de la pantalla.
func acercar(k: float, en = null, ya: bool = false) -> void:
	var antes := _zoom_va
	_zoom_va = clampf(_zoom_va * k, _limites().x, _limites().y)
	var d: Vector2 = (en if en != null else hueco.get_center()) - hueco.get_center()
	_centro_va = (_centro_va + d / antes - d / _zoom_va).clamp(_borde.position, _borde.end)
	if ya or quieto:
		zoom = _zoom_va
		centro = _centro_va
		_acomodar()


# Que esa insignia quede en el medio o, si alcanza, apenas a la vista.
func mostrar(id: String, al_medio: bool) -> void:
	_envion = Vector2.ZERO
	if al_medio:
		_centro_va = lugar(id)
		return
	var r: float = _botones[id].size.x / 2.0 + 16.0 / _zoom_va
	var lejos := (hueco.size / 2.0 / _zoom_va - Vector2(r, r)).max(Vector2.ZERO)
	_centro_va = _centro_va.clamp(lugar(id) - lejos, lugar(id) + lejos)


# ---------- el ratón, los dedos y la rueda ----------

func _gui_input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		if e.pressed:
			_dedos[e.index] = e.position
			if _dedos.size() == 1:
				_apretar(e.position)
			else:
				_agarro = null                              # con dos ya no es un toque
				_lleva = true
		elif _dedos.has(e.index):
			_dedos.erase(e.index)
			if _dedos.is_empty():
				_soltar(e.position)
		accept_event()
	elif e is InputEventScreenDrag:
		if not _dedos.has(e.index):
			return
		var antes: Array = _dedos.values()
		_dedos[e.index] = e.position
		var van: Array = _dedos.values()
		if van.size() == 1:
			_arrastrar(e.position, e.relative, QUIETO.dedo)
		else:
			_correr((antes[0] + antes[1] - van[0] - van[1]) / 2.0)
			_envion = Vector2.ZERO
			acercar(van[0].distance_to(van[1]) / maxf(1.0, antes[0].distance_to(antes[1])), (van[0] + van[1]) / 2.0, true)
		accept_event()
	elif e.device == InputEvent.DEVICE_ID_EMULATION:       # el ratón que se inventa Godot con cada dedo
		if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
			accept_event()
	elif e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_LEFT:
			if e.pressed:
				_apretar(e.position)
			else:
				_soltar(e.position)
			accept_event()
		elif e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_LEFT, MOUSE_BUTTON_WHEEL_RIGHT]:
			if _web == null:
				var n: float = e.factor if e.factor > 0.0 else 1.0
				var hacia: Vector2 = {MOUSE_BUTTON_WHEEL_UP: Vector2.UP, MOUSE_BUTTON_WHEEL_DOWN: Vector2.DOWN, MOUSE_BUTTON_WHEEL_LEFT: Vector2.LEFT, MOUSE_BUTTON_WHEEL_RIGHT: Vector2.RIGHT}[e.button_index]
				_rueda(hacia * n * RUEDA, e.ctrl_pressed or e.meta_pressed, e.position, e.shift_pressed)
			accept_event()
	elif e is InputEventMouseMotion:
		if _agarro != null or _lleva:
			_arrastrar(e.position, e.relative, QUIETO.raton)
		else:
			var id := en_el_punto(e.position)
			mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if id != "" else Control.CURSOR_ARROW
			if id != "":
				elegir(id, false)
	elif e is InputEventMagnifyGesture:
		acercar(e.factor, e.position, true)
		accept_event()
	elif e is InputEventPanGesture:
		mover(e.delta * 14.0)
		accept_event()


func _rueda(px: Vector2, acerca: bool, en: Vector2, de_costado: bool) -> void:
	if acerca:
		acercar(exp(-px.y * 0.0042), en, absf(px.y) < RUEDA * 0.5)      # de a poquito, pellizcando: va con los dedos
	else:
		mover(Vector2(px.y, px.x) if de_costado and px.x == 0.0 else px)


func _rueda_del_navegador(a: Array) -> void:
	if not is_visible_in_tree():
		return
	var e = a[0]
	var k: float = size.x / maxf(1.0, float(JavaScriptBridge.get_interface("window").innerWidth))
	var px: Vector2 = Vector2(float(e.deltaX), float(e.deltaY)) * [1.0, 20.0, 400.0][clampi(int(e.deltaMode), 0, 2)]
	var acerca: bool = e.ctrlKey or e.metaKey
	if acerca and absf(px.y) < 50.0:                       # pellizcar el panel táctil llega como una rueda muy corta
		px *= 2.4
	_rueda(px * k, acerca, get_local_mouse_position(), e.shiftKey)


func _apretar(donde: Vector2) -> void:
	_agarro = donde
	_lleva = false
	_envion = Vector2.ZERO
	_centro_va = centro                                    # si venía andando, se queda ahí


func _arrastrar(donde: Vector2, cuanto: Vector2, holgura: float) -> void:
	if _agarro != null:
		if donde.distance_to(_agarro) < holgura:
			return
		cuanto = donde - _agarro
		_agarro = null
		_lleva = true
	_correr(-cuanto)
	_envion = _envion.lerp(cuanto / maxf(get_process_delta_time(), 0.004), 0.35).limit_length(3600.0)
	mouse_default_cursor_shape = Control.CURSOR_DRAG


func _soltar(donde: Vector2) -> void:
	var toque: bool = _agarro != null
	_agarro = null
	_lleva = false
	mouse_default_cursor_shape = Control.CURSOR_ARROW
	if quieto:
		_envion = Vector2.ZERO
	if not toque:
		return
	var id := en_el_punto(donde)
	if id == "":
		toco_el_plano.emit()
	else:
		elegir(id, false)
		_botones[id].pressed.emit()


# La insignia que está en ese punto de la pantalla, o "".
func en_el_punto(p: Vector2) -> String:
	var q := (p - _monton.position) / zoom
	for id in _botones:
		if q.distance_to(lugar(id)) < _botones[id].size.x * 0.5:
			return id
	return ""


# ---------- la elegida ----------

func elegir(id: String, seguir: bool = true) -> void:
	if not _botones.has(id):
		return
	if seguir:
		mostrar(id, true)
	if id == elegido:
		return
	elegido = id
	if _t != null and _t.is_valid():
		_t.kill()
	for otro in _botones:
		_botones[otro].z_index = 1 if otro == id else 0
	if quieto:
		for otro in _botones:
			_botones[otro].scale = Vector2.ONE * (CERCA if otro == id else 1.0)
	else:
		_t = create_tween().set_parallel()
		for otro in _botones:
			_t.tween_property(_botones[otro], "scale", Vector2.ONE * (CERCA if otro == id else 1.0), 0.14).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	var b: Button = _botones[id]
	_luz.visible = true
	_luz.size = b.size * 1.5
	_luz.position = lugar(id) - _luz.size / 2.0
	_luz.modulate = Color("ffcf7a") if _datos[id].conseguido else Color(0.62, 0.76, 0.95, 0.75)
	eligio.emit(id)


# Con las flechas: a la de al lado o, si la elegida quedó fuera de la vista, a la que esté más al medio.
func saltar(dx: int, dy: int) -> String:
	var id := vecina(dx, dy)
	if not _botones.has(elegido) or not hueco.has_point(_medio + (lugar(elegido) - centro) * zoom):
		for otra in _botones:
			if id == "" or lugar(otra).distance_to(centro) < lugar(id).distance_to(centro):
				id = otra
	if id != "":
		elegir(id)
	return id


# La que queda hacia ese lado de la elegida: la más cerca, y mejor cuanto más derecho esté.
func vecina(dx: int, dy: int) -> String:
	if not _botones.has(elegido):
		return ""
	var desde := lugar(elegido)
	var mejor := ""
	var menos := INF
	for id in _botones:
		var d := lugar(id) - desde
		var hacia := d.x * dx + d.y * dy
		var costado := absf(d.x * dy) + absf(d.y * dx)
		if id == elegido or hacia <= 1.0 or costado > hacia * 2.6:
			continue
		var costo := hacia + costado * 1.4
		if costo < menos:
			menos = costo
			mejor = id
	return mejor


func lugar(id: String) -> Vector2:
	var p: Array = Data.PLANO.lugares[id]
	return Vector2(p[0], p[1])


func dato(id: String) -> Dictionary:
	return _datos.get(id, {})


func boton(id: String) -> Button:
	return _botones.get(id)


func conseguidos() -> Array:
	return _datos.keys().filter(func(id): return _datos[id].conseguido)
