extends Control
# El tablero de los logros: pizarras de la nave donde se cuelga una insignia por cada uno, más
# grande cuanto más difícil. Las que faltan son un hueco negro con su forma. Se elige una con el
# ratón encima, tocándola o con las flechas; qué pide y cómo va lo cuenta hud.gd al lado.
#
# Se ve una pizarra por vez: los de un solo capítulo van en una y los de toda la campaña en otra,
# y si algún día no entran más, el grupo sigue en la que viene. Se pasa de una a otra con las
# flechas de tiza, arrastrando de costado, o con L1 y R1.
#
# La pizarra y las insignias las hace tools/arte/logros.py (art/logros). El tamaño y el lugar de
# cada una salen de tools/godot/pizarras.mjs (godot/data/logros.json), en las medidas del dibujo:
# 160×100 apaisado y 100×140 parado.

const Data = preload("res://src/data/data.gd")

signal eligio(id: String)
signal paso_de_pizarra

const MEDIDAS := {false: Vector2(160, 100), true: Vector2(100, 140)}
const CERCA := 1.07                         # cuánto se acerca la elegida
const TIZA := Color(0.86, 0.9, 0.9, 0.86)
const NOMBRE := 5.4                         # la letra del nombre de la pizarra, en esas medidas

var parado := false                         # la pantalla es más alta que ancha
var elegido := ""
var quieto := false                         # sin animaciones
var pizarra := 0                            # cuál se está mirando

var _fondo: TextureRect
var _luz: TextureRect                       # el resplandor detrás de la elegida
var _nombre: Label
var _flechas := []                          # a la pizarra de antes y a la que sigue
var _van := []                              # las pizarras que tienen algo de esta lista
var _botones := {}                          # id -> Button, los de todas las pizarras
var _datos := {}                            # id -> lo que mandó hud.gd
var _t: Tween
var _pasa: Tween
var _desde = null                           # dónde empezó a arrastrar
var _arrastro := false                      # está pasando de pizarra por eso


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
	mouse_filter = Control.MOUSE_FILTER_STOP              # tocar la pizarra donde no hay nada no la cierra
	_fondo = TextureRect.new()
	_fondo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_fondo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_fondo.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fondo)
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
	add_child(_luz)
	_nombre = Label.new()
	_nombre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_nombre.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_nombre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_nombre.add_theme_color_override("font_color", TIZA)
	_nombre.material = _tiza()
	add_child(_nombre)
	for hacia in [-1, 1]:
		var b := _sin_caja()
		b.set_meta("sin_foco", true)                      # con el mando se pasa con L1 y R1, o siguiendo de largo
		b.pressed.connect(func(): pasar(hacia))
		b.draw.connect(_dibujar_flecha.bind(b, hacia))
		b.material = _nombre.material
		add_child(b)
		_flechas.append(b)


static func _sin_caja() -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for e in ["normal", "hover", "pressed", "focus", "disabled"]:
		b.add_theme_stylebox_override(e, StyleBoxEmpty.new())
	return b


# Lo escrito con tiza: al trazo le faltan granos.
static func _tiza() -> ShaderMaterial:
	var s := Shader.new()
	s.code = """shader_type canvas_item;
float azar(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void fragment() {
	vec2 p = floor(FRAGCOORD.xy / 1.6);
	COLOR.a *= 0.62 + 0.38 * smoothstep(0.18, 0.5, azar(p) * 0.7 + azar(floor(p / 3.0)) * 0.45);
}"""
	var m := ShaderMaterial.new()
	m.shader = s
	return m


func _dibujar_flecha(b: Button, hacia: int) -> void:
	var c := b.size / 2.0
	var l: float = b.size.y * 0.19
	var tiza := TIZA if b.is_hovered() else Color(TIZA, 0.66)
	b.draw_polyline(PackedVector2Array([c + Vector2(-hacia * l * 0.55, -l), c + Vector2(hacia * l * 0.55, 0), c + Vector2(-hacia * l * 0.55, l)]), tiza, maxf(2.0, l * 0.26), true)


# lista: ver logros_de_la_campania() en main.gd.
func poner(lista: Array) -> void:
	for id in _botones:
		remove_child(_botones[id])
		_botones[id].queue_free()
	_botones.clear()
	_datos.clear()
	elegido = ""
	_luz.visible = false
	for it in lista:
		var id := str(it.logro.id)
		_datos[id] = it
		var b := _sin_caja()
		b.set_meta("sin_marco", true)                     # al elegirla se enciende: no lleva además el marco del foco
		if it.conseguido:                                  # cuelga: hace sombra en la pizarra
			var s := insignia(id, 0, true)
			s.name = "sombra"
			s.modulate = Color(0, 0, 0, 0.45)
			b.add_child(s)
		var i := insignia(id, 0, it.conseguido)
		i.name = "insignia"
		b.add_child(i)
		b.pressed.connect(func(): if not _arrastro: elegir(id))
		b.mouse_entered.connect(func(): elegir(id))
		add_child(b)
		_botones[id] = b
	_van = Data.PIZARRAS.filter(func(p): return p.logros.keys().any(func(id): return _botones.has(id)))
	pizarra = 0
	acomodar()


func acomodar() -> void:
	_fondo.texture = load("res://art/logros/%s.webp" % ("tablero_alto" if parado else "tablero"))
	var m: Vector2 = MEDIDAS[parado]
	var k: float = size.x / m.x
	for i in _van.size():
		for id in _van[i].logros:
			if not _botones.has(id):
				continue
			var lado: float = Data.LADOS[clampi(int(_datos[id].logro.get("dificultad", 1)), 1, 4) - 1] * k
			var donde: Array = _van[i].logros[id]["parado" if parado else "ancho"]
			var b: Button = _botones[id]
			b.visible = i == pizarra
			b.size = Vector2(lado, lado)
			b.position = Vector2(donde[0], donde[1]) * k - b.size / 2.0
			b.pivot_offset = b.size / 2.0
			for c in b.get_children():
				c.size = b.size
				c.position = Vector2(0.7, 1.3) * k if str(c.name) == "sombra" else Vector2.ZERO
	_nombre.text = _rotulo(pizarra)
	_nombre.add_theme_font_size_override("font_size", roundi(NOMBRE * k * (1.0 if not parado else 1.06)))
	_nombre.size = Vector2(0, 11 * k)
	_nombre.size.x = _nombre.get_combined_minimum_size().x
	_nombre.position = Vector2((size.x - _nombre.size.x) / 2.0, 4.2 * k)
	for i in 2:                                            # a los costados del nombre, y para el dedo nunca más chicas que eso
		var f: Button = _flechas[i]
		f.visible = _van.size() > 1
		f.size = Vector2.ONE * maxf(11 * k, 44.0)
		f.position = Vector2(size.x / 2.0 + [-1, 1][i] * (_ancho_del_nombre() / 2.0 + f.size.x * 0.55) - f.size.x / 2.0, _nombre.position.y + _nombre.size.y / 2.0 - f.size.y / 2.0)
		f.queue_redraw()
	_alumbrar()


func _rotulo(i: int) -> String:
	if i >= _van.size():
		return ""
	return str(_van[i].name) + ("" if int(_van[i].de) == 1 else " · %d" % int(_van[i].parte))


# El más largo de los nombres: así las flechas no se mueven al pasar.
func _ancho_del_nombre() -> float:
	var letra := _nombre.get_theme_font("font")
	var n := 0.0
	for i in _van.size():
		n = maxf(n, letra.get_string_size(_rotulo(i), HORIZONTAL_ALIGNMENT_LEFT, -1, _nombre.get_theme_font_size("font_size")).x)
	return n


func cuantas() -> int:
	return _van.size()


# Pasa a la pizarra de al lado (de la última se vuelve a la primera) y elige la que corresponde:
# viniendo con las flechas, la que esté del lado por donde se entra; si no, la primera que falta.
func pasar(hacia: int, siguiendo: bool = false) -> void:
	if _van.size() < 2:
		return
	_mostrar(posmod(pizarra + hacia, _van.size()), hacia)
	var ids: Array = _a_la_vista()
	if siguiendo:
		ids.sort_custom(func(a, b): return _centro(a).x * hacia < _centro(b).x * hacia)
	else:
		var faltan := ids.filter(func(id): return not _datos[id].conseguido)
		ids = faltan if not faltan.is_empty() else ids
	elegir(ids[0])
	paso_de_pizarra.emit()


func _mostrar(i: int, hacia: int) -> void:
	pizarra = i
	if _t != null and _t.is_valid():
		_t.kill()
	for id in _botones:
		_botones[id].scale = Vector2.ONE
	elegido = ""
	acomodar()
	if _pasa != null and _pasa.is_valid():
		_pasa.kill()
	var entran: Array = _a_la_vista().map(func(id): return _botones[id]) + [_nombre]
	for c in entran:
		c.modulate.a = 1.0
	if quieto or hacia == 0:
		return
	_pasa = create_tween().set_parallel()
	for c in entran:
		var x: float = c.position.x
		c.position.x = x + hacia * size.x * 0.05
		c.modulate.a = 0.0
		_pasa.tween_property(c, "position:x", x, 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_pasa.tween_property(c, "modulate:a", 1.0, 0.18)


func _a_la_vista() -> Array:
	return _van[pizarra].logros.keys().filter(func(id): return _botones.has(id)) if pizarra < _van.size() else []


# Arrastrar de costado pasa de pizarra (también si se empieza sobre una insignia).
func _input(e: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if e is InputEventScreenTouch or (e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT):
		if e.pressed:
			_desde = e.position if get_global_rect().has_point(e.position) else null
		elif _desde != null:
			var d: Vector2 = e.position - _desde
			_desde = null
			if absf(d.x) > maxf(50.0, size.x * 0.12) and absf(d.x) > absf(d.y) * 1.6:
				_arrastro = true                            # al esconderse, la insignia de donde salió cree que la soltaron
				pasar(-1 if d.x > 0 else 1)
				set_deferred("_arrastro", false)


func elegir(id: String) -> void:
	if id == elegido or not _botones.has(id):
		return
	if not _botones[id].visible:                           # está en otra pizarra
		for i in _van.size():
			if _van[i].logros.has(id):
				_mostrar(i, 0)
	elegido = id
	for otro in _botones:
		_botones[otro].z_index = 1 if otro == id else 0
	if _t != null and _t.is_valid():
		_t.kill()
	if quieto:
		for otro in _botones:
			_botones[otro].scale = Vector2.ONE * (CERCA if otro == id else 1.0)
	else:
		_t = create_tween().set_parallel()
		for otro in _botones:
			_t.tween_property(_botones[otro], "scale", Vector2.ONE * (CERCA if otro == id else 1.0), 0.14).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_alumbrar()
	eligio.emit(id)


func _alumbrar() -> void:
	_luz.visible = _botones.has(elegido)
	if not _luz.visible:
		return
	var b: Button = _botones[elegido]
	_luz.size = b.size * 1.5
	_luz.position = _lugar(elegido) - _luz.size / 2.0
	_luz.modulate = Color("ffcf7a") if _datos[elegido].conseguido else Color(0.62, 0.76, 0.95, 0.75)


func dato(id: String) -> Dictionary:
	return _datos.get(id, {})


func boton(id: String) -> Button:
	return _botones.get(id)


func de(b: Button) -> String:
	for id in _botones:
		if _botones[id] == b:
			return id
	return ""


func conseguidos() -> Array:
	return _datos.keys().filter(func(id): return _datos[id].conseguido)


# La que queda hacia ese lado de la elegida: la más cerca, y mejor cuanto más derecho esté.
func vecina(dx: int, dy: int) -> String:
	if not _botones.has(elegido):
		return ""
	var desde: Vector2 = _centro(elegido)
	var mejor := ""
	var menos := INF
	for id in _a_la_vista():
		var d: Vector2 = _centro(id) - desde
		var hacia := d.x * dx + d.y * dy
		var costado := absf(d.x * dy) + absf(d.y * dx)
		if id == elegido or hacia <= 1.0 or costado > hacia * 2.6:
			continue
		var costo := hacia + costado * 1.4
		if costo < menos:
			menos = costo
			mejor = id
	return mejor


func _centro(id: String) -> Vector2:
	return _lugar(id)


# El centro de su insignia, aunque todavía se esté acomodando.
func _lugar(id: String) -> Vector2:
	for p in _van:
		if p.logros.has(id):
			var donde: Array = p.logros[id]["parado" if parado else "ancho"]
			return Vector2(donde[0], donde[1]) * size.x / MEDIDAS[parado].x
	return Vector2.ZERO
