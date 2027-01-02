extends Control
# El plano de la nave en «La sacudida», debajo del objetivo: las cinco salas en cruz, puestas como se las
# está mirando (la vista se puede girar: ver render/sacudida.gd). De cada una se ve cuánta gente hay (azul),
# cuánto enjambre (rojo), si su compuerta está abierta y cuánto peso le falta a su racimo para soltarse. La
# flecha dice hacia dónde va a tirar la gravedad en la próxima descarga, y el número, en cuántos turnos; la
# sala con el borde encendido es adonde va a caer todo.
# Tocar una sala lleva la cámara ahí.

signal toco(r: int)

const Tema = preload("res://src/ui/tema.gd")
const IconoMenu = preload("res://src/ui/icono_menu.gd")

const TINTA := Color("ece8df")
const TENUE := Color("9aa2b0")
const AMBAR := Color("ffc24d")
const ROJO := Color("ff6a55")
const VERDE := Color("7ed492")
const AZUL := Color("7ea6f0")
const NOCHE := Color("0e1524")
const ICONOS := ["cajon", "llave_inglesa", "cama", "taza", "timon"]
const LADO := 44.0                          # una sala
const AIRE := 5.0                           # entre una y otra: la compuerta, o la puerta
const MARCO := 27.0                         # lo que queda afuera para la barra del racimo
# dónde va cada posición: abajo, derecha, arriba, izquierda y centro
const DONDE := [Vector2(1, 2), Vector2(2, 1), Vector2(1, 0), Vector2(0, 1), Vector2(1, 1)]
const AFUERA := [Vector2(0, 1), Vector2(1, 0), Vector2(0, -1), Vector2(-1, 0)]

var fuente: Font
var chica := false:
	set(v):
		chica = v
		_medir()
# { salas: [{ r, q, propios, bichos, abierta, racimo: { lleva, pide, va? (lo que está por caerle) } o null, tuvo }], lado, en, vista, punta }
var plano: Dictionary = {}:
	set(v):
		if v == plano: return
		plano = v
		_medir()
var _velo: StyleBoxFlat
var _sobre := -1
var claro := false:
	set(v):
		claro = v
		_velo.bg_color = Tema.velo(2.2)
		_velo.shadow_color = Tema.sombra()
		queue_redraw()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_velo = StyleBoxFlat.new()
	_velo.bg_color = Color(0.02, 0.03, 0.06, 0.62)
	_velo.set_corner_radius_all(16)
	_velo.shadow_color = Color(0, 0, 0, 0.26)
	_velo.shadow_size = 18
	mouse_exited.connect(func():
		_sobre = -1
		queue_redraw())


func _e() -> float:
	return 0.82 if chica else 1.0


func _medir() -> void:
	var l := (LADO * 3 + AIRE * 2 + MARCO * 2) * _e()
	custom_minimum_size = Vector2(l, l) if not plano.is_empty() else Vector2.ZERO
	queue_redraw()


func caja(q: int) -> Rect2:
	return Rect2((Vector2(MARCO, MARCO) + DONDE[q] * (LADO + AIRE)) * _e(), Vector2(LADO, LADO) * _e())


func _en(p: Vector2) -> int:
	for c in plano.get("salas", []):
		if caja(c.q).grow(2.0).has_point(p): return int(c.r)
	return -1


func _has_point(p: Vector2) -> bool:
	return _en(p) >= 0


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion:
		var r := _en(e.position)
		if r != _sobre:
			_sobre = r
			queue_redraw()
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed:
		var r := _en(e.position)
		if r >= 0:
			accept_event()
			toco.emit(r)


func _draw() -> void:
	if plano.is_empty(): return
	var e := _e()
	draw_style_box(_velo, Rect2(Vector2.ZERO, size).grow(-3.0))
	var ambar := Tema.de(AMBAR, claro)
	var aviso: Color = Tema.de(ROJO, claro) if int(plano.en) == 1 else ambar
	var abajo := -1
	if int(plano.en) > 0: abajo = posmod((1 if int(plano.lado) < 0 else 3) - int(plano.vista), 4)      # de la que quedó abajo, la de la derecha o la de la izquierda
	for c in plano.salas:
		var q: int = c.q
		var r := caja(q)
		var centro := r.get_center()
		draw_rect(r, Color(TINTA, 0.2 if int(c.r) == _sobre else 0.11))
		IconoMenu.dibujar(self, ICONOS[c.r], centro - Vector2(0, 10.0 * e), 8.0 * e, Color(TINTA, 0.82))
		_puntos(centro + Vector2(0, 5.0 * e), int(c.propios), Tema.de(AZUL, claro), e)
		_puntos(centro + Vector2(0, 14.0 * e), int(c.bichos), Tema.de(ROJO, claro), e)
		var borde := aviso if q == abajo else Color(TINTA, 0.42)
		var grueso := 2.5 if q == abajo else 1.2
		if q == 4:
			draw_rect(r, borde, false, grueso)
			continue
		# el costado de afuera es la compuerta: abierta, le falta el medio
		var f: Vector2 = AFUERA[q]
		var n := Vector2(-f.y, f.x)
		var m := r.size.x / 2.0
		for g in [-f, n, -n]:
			var k := Vector2(-g.y, g.x)
			draw_line(centro + g * m - k * m, centro + g * m + k * m, borde, grueso)
		if c.abierta:
			for l in [-1.0, 1.0]: draw_line(centro + f * m + n * m * l, centro + f * m + n * m * 0.56 * l, ambar, 3.0)
		else: draw_line(centro + f * m - n * m, centro + f * m + n * m, borde, grueso)
		if not c.tuvo: continue
		# y del otro lado, el racimo: cuánto peso lleva encima
		var b := centro + f * (m + 7.0 * e)
		var largo := m * 0.92
		if c.racimo == null:
			draw_line(b - n * largo, b + n * largo, Color(Tema.de(VERDE, claro), 0.55), 2.0)
			continue
		draw_line(b - n * largo, b + n * largo, Color(NOCHE, 0.85), 7.0 * e)
		draw_line(b - n * largo, b + n * largo, Color(Tema.de(ROJO, claro), 0.5), 4.0 * e)
		var va := clampf(float(c.racimo.lleva) / int(c.racimo.pide), 0.0, 1.0)
		var de := b - n * largo if f.x == 0.0 and n.x > 0 or f.y == 0.0 and n.y < 0 else b + n * largo
		var hacia := n if de == b - n * largo else -n
		var mas := clampf(float(c.racimo.lleva + c.racimo.get("va", 0)) / int(c.racimo.pide), 0.0, 1.0)      # lo que le caería en la próxima
		if mas > va: draw_line(de + hacia * largo * 2.0 * va, de + hacia * largo * 2.0 * mas, Color(ambar, 0.5), 4.0 * e)
		if va > 0: draw_line(de, de + hacia * largo * 2.0 * va, ambar, 4.0 * e)
		var txt := "%d/%d" % [int(c.racimo.lleva), int(c.racimo.pide)]
		var tam := int(11 * e)
		var ancho := fuente.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x
		var pt := b + f * (9.0 * e) - Vector2(ancho / 2.0, 0)
		if f.y > 0: pt.y += 7.0 * e
		elif f.y == 0:
			draw_set_transform(b + f * 9.0 * e, -PI / 2.0 if f.x < 0 else PI / 2.0, Vector2.ONE)
			draw_string(fuente, Vector2(-ancho / 2.0, 4.0 * e), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, Tema.de(TINTA, claro))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			continue
		draw_string(fuente, pt, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, Tema.de(TINTA, claro))
	if int(plano.en) > 0: _flecha(abajo, aviso, e)


func _puntos(c: Vector2, n: int, color: Color, e: float) -> void:
	var van := mini(n, 6)
	var paso := 6.0 * e
	for i in van: draw_circle(c + Vector2((i - (van - 1) / 2.0) * paso, 0), 2.1 * e, color)
	if n > 6: draw_string(fuente, c + Vector2(van / 2.0 * paso, 4.0 * e), "+", HORIZONTAL_ALIGNMENT_LEFT, -1, int(10 * e), color)


# En el rincón entre la sala hacia la que va a caer todo y la que ahora está abajo: para dónde, y en
# cuántos turnos.
func _flecha(q: int, color: Color, e: float) -> void:
	var d: Vector2 = AFUERA[q]
	var f: Vector2 = AFUERA[posmod(-int(plano.vista), 4)]
	var c := size / 2.0 + (d + f) * (LADO + AIRE) * 0.96 * e
	var a := c - f * 9.0 * e
	var punta := a + d * 17.0 * e
	var n := Vector2(-d.y, d.x)
	draw_line(a - d * 15.0 * e, punta, color, 3.4 * e, true)
	for l in [-1.0, 1.0]: draw_line(punta + d * 1.2 * e, punta - d * 9.0 * e + n * 8.0 * e * l, color, 3.4 * e, true)
	var txt := str(int(plano.en))
	var tam := int(19 * e)
	var ancho := fuente.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x
	draw_string(fuente, c + f * 9.0 * e + Vector2(-ancho / 2.0, tam * 0.36), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, color)
