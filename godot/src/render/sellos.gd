extends SubViewport
# Los iconos que van sobre las piezas, pintados una sola vez en una hoja; el tablero después
# los estampa donde haga falta. Dibujarlos trazo por trazo en cada cuadro (hay uno por pieza,
# y en el casco son más de cuarenta) le hacía crear y borrar a la placa cientos de mallas por
# cuadro: era lento y, en el navegador, terminaba por agotar la memoria de la pestaña.
#
#   sellos.estampar(capa, "lanza|player", centro, k, alfa, medio, pintar)
#
# pintar(lienzo, centro) lo dibuja la primera vez; medio es lo que ocupa del centro al borde.
# La capa es un CanvasItem con el material de capa(): lo pintado sale con el color ya
# multiplicado por su transparencia.

const LADO := 320.0                     # de la hoja, en unidades del lienzo
const FINO := 1.5                       # se pinta más grande de como se ve, para que no pierda filo

var _lienzo: Control
var _lugar := {}                        # clave -> { r: Rect2 en la hoja, pintar }
var _x := 0.0                           # dónde va el que sigue, y lo que mide su renglón
var _y := 0.0
var _alto := 0.0
var _k := 1.0                           # cuántos puntos de la hoja hay por unidad del lienzo


func _init() -> void:
	disable_3d = true
	transparent_bg = true
	render_target_update_mode = SubViewport.UPDATE_DISABLED
	_lienzo = Control.new()
	_lienzo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lienzo.draw.connect(_pintar)
	add_child(_lienzo)
	escalar(1.0)


# Cuántos puntos de pantalla mide una unidad del lienzo: la hoja se rehace a esa medida.
func escalar(pantalla: float) -> void:
	var k := clampf(ceilf(pantalla * FINO * 2.0) / 2.0, 1.0, 4.0)
	if k == _k and size.x == int(LADO * k):
		return
	_k = k
	size = Vector2i(int(LADO * k), int(LADO * k))
	_lienzo.scale = Vector2(k, k)
	_rehacer()


static func capa() -> Control:
	var c := Control.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_PREMULT_ALPHA
	c.material = m
	return c


func _rehacer() -> void:
	_lienzo.queue_redraw()
	render_target_update_mode = SubViewport.UPDATE_ONCE


func _pintar() -> void:
	for clave in _lugar:
		var l: Dictionary = _lugar[clave]
		l.pintar.call(_lienzo, l.r.get_center())


func _reservar(clave: String, medio: float, pintar: Callable) -> Dictionary:
	var lado := ceilf(medio) * 2.0 + 2.0
	if _x + lado > LADO:
		_x = 0.0
		_y += _alto
		_alto = 0.0
	if _y + lado > LADO:                                  # no entra más: se empieza la hoja de nuevo
		_lugar.clear()
		_x = 0.0
		_y = 0.0
		_alto = 0.0
	var l := {"r": Rect2(_x, _y, lado, lado), "pintar": pintar}
	_lugar[clave] = l
	_x += lado
	_alto = maxf(_alto, lado)
	_rehacer()
	return l


# Lo pone en la capa, centrado en c y k veces su tamaño. Se puede llamar en cualquier momento;
# la capa se vacía aparte (ver limpiar).
func estampar(en: CanvasItem, clave: String, c: Vector2, k: float, alfa: float, medio: float, pintar: Callable) -> void:
	var l = _lugar.get(clave)
	if l == null:
		l = _reservar(clave, medio, pintar)
	var t: Vector2 = l.r.size * k
	RenderingServer.canvas_item_add_texture_rect_region(en.get_canvas_item(), Rect2(c - t * 0.5, t), get_texture().get_rid(),
		Rect2(l.r.position * _k, l.r.size * _k), Color(alfa, alfa, alfa, alfa))


static func limpiar(en: CanvasItem) -> void:
	RenderingServer.canvas_item_clear(en.get_canvas_item())
