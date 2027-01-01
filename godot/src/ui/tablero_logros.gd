extends Control
# El tablero de los logros: una pizarra de la nave donde se cuelga una insignia por cada uno, más
# grande cuanto más difícil. Las que faltan son un hueco negro con su forma. Se elige una con el
# ratón encima, tocándola o con las flechas; qué pide y cómo va lo cuenta hud.gd al lado.
#
# La pizarra y las insignias las hace tools/arte/logros.py (art/logros). El lugar de cada una está
# en src/data/logros.js, en las medidas del dibujo: 160×100 apaisado y 100×140 parado.

signal eligio(id: String)

const MEDIDAS := {false: Vector2(160, 100), true: Vector2(100, 140)}
const LADO := [25.0, 34.0, 42.0, 60.0]      # cuánto mide según la dificultad, en esas medidas
const CERCA := 1.07                         # cuánto se acerca la elegida

var parado := false                         # la pantalla es más alta que ancha
var elegido := ""
var quieto := false                         # sin animaciones

var _fondo: TextureRect
var _luz: TextureRect                       # el resplandor detrás de la elegida
var _botones := {}                          # id -> Button
var _datos := {}                            # id -> lo que mandó hud.gd
var _t: Tween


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
	mouse_filter = Control.MOUSE_FILTER_IGNORE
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
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		for e in ["normal", "hover", "pressed", "focus", "disabled"]:
			b.add_theme_stylebox_override(e, StyleBoxEmpty.new())
		b.set_meta("sin_marco", true)                     # al elegirla se enciende: no lleva además el marco del foco
		if it.conseguido:                                  # cuelga: hace sombra en la pizarra
			var s := insignia(id, 0, true)
			s.name = "sombra"
			s.modulate = Color(0, 0, 0, 0.45)
			b.add_child(s)
		var i := insignia(id, 0, it.conseguido)
		i.name = "insignia"
		b.add_child(i)
		b.pressed.connect(func(): elegir(id))
		b.mouse_entered.connect(func(): elegir(id))
		add_child(b)
		_botones[id] = b
	acomodar()


func acomodar() -> void:
	_fondo.texture = load("res://art/logros/%s.webp" % ("tablero_alto" if parado else "tablero"))
	var k: float = size.x / MEDIDAS[parado].x
	for id in _botones:
		var l: Dictionary = _datos[id].logro
		var lado: float = LADO[clampi(int(l.get("dificultad", 1)), 1, 4) - 1] * k
		var donde: Array = l.lugar.parado if parado else l.lugar.ancho
		var b: Button = _botones[id]
		b.size = Vector2(lado, lado)
		b.position = Vector2(donde[0], donde[1]) * k - b.size / 2.0
		b.pivot_offset = b.size / 2.0
		for c in b.get_children():
			c.size = b.size
			c.position = Vector2(0.7, 1.3) * k if str(c.name) == "sombra" else Vector2.ZERO
	_alumbrar()


func elegir(id: String) -> void:
	if id == elegido or not _botones.has(id):
		return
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
	_luz.position = b.position + b.size / 2.0 - _luz.size / 2.0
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
	for id in _botones:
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
	return _botones[id].position + _botones[id].size / 2.0
