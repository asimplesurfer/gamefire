extends Control
# El plano de la nave en el capítulo de la boca (Peso muerto), debajo del objetivo: el pasillo, las
# seis salas a los lados y por dónde va el gigante. Cada sala dice sola cómo está: entera, con una
# palanca baja, soltándose (con los turnos que le quedan), suelta (el hueco) o mordida.
# No recibe toques: lo que hay debajo se sigue pudiendo tocar.

const Tema = preload("res://src/ui/tema.gd")

const TINTA := Color("ece8df")
const AMBAR := Color("ffc24d")
const ROJO := Color("e8604f")
const NOCHE := Color("0e1524")
const ESCALA := 4.0                         # puntos por casilla
const BORDE := 10.0

var fuente: Font
var chica := false:
	set(v):
		chica = v
		_medir()
# { w, pasillo: [x0, x1, y0, y1], puente, salas: [{ x0, x1, y0, y1, como: unida|media|cuenta|suelta|mordida, n }], f, va }
var plano: Dictionary = {}:
	set(v):
		if v == plano: return
		plano = v
		_medir()
var _velo: StyleBoxFlat
var claro := false:
	set(v):
		claro = v
		_velo.bg_color = Tema.velo(2.2)
		_velo.shadow_color = Tema.sombra()
		queue_redraw()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_velo = StyleBoxFlat.new()
	_velo.bg_color = Color(0.02, 0.03, 0.06, 0.62)
	_velo.set_corner_radius_all(14)
	_velo.shadow_color = Color(0, 0, 0, 0.26)
	_velo.shadow_size = 18


func _e() -> float:
	return ESCALA * (0.85 if chica else 1.0)


func _medir() -> void:
	custom_minimum_size = Vector2(plano.w, plano.h) * _e() + Vector2(BORDE, BORDE) * 2 if not plano.is_empty() else Vector2.ZERO
	queue_redraw()


func _marco(r: Rect2, color: Color, ancho: float = 1.0) -> void:
	draw_rect(r.grow(-ancho / 2), color, false, ancho)


func _caja(c: Dictionary) -> Rect2:
	return Rect2(Vector2(c.x0, c.y0) * _e() + Vector2(BORDE, BORDE), Vector2(int(c.x1) - int(c.x0) + 1, int(c.y1) - int(c.y0) + 1) * _e()).grow(-1.0)


func _draw() -> void:
	if plano.is_empty():
		return
	draw_style_box(_velo, Rect2(Vector2.ZERO, size))
	var rojo := Tema.de(ROJO, claro)
	var ambar := Tema.de(AMBAR, claro)
	draw_rect(_caja(plano.pasillo), Color(TINTA, 0.34))
	draw_rect(_caja(plano.puente), Color(TINTA, 0.34))
	for c in plano.salas:
		var r := _caja(c)
		match str(c.como):
			"suelta":                                       # ya no está: queda el hueco, apenas marcado
				_marco(r, Color(TINTA, 0.2))
			"mordida":
				draw_rect(r, Color(rojo, 0.55))
			"cuenta":
				draw_rect(r, ambar)
				draw_string(fuente, Vector2(r.position.x, r.get_center().y + 5), str(int(c.n)), HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 14, NOCHE)
			_:
				draw_rect(r, Color(TINTA, 0.22))
				_marco(r, Color(TINTA, 0.85))
				if c.como == "media":                       # una palanca sola: media sala encendida
					draw_rect(Rect2(r.position + Vector2(0, r.size.y / 2), Vector2(r.size.x, r.size.y / 2)).grow(-2.0), Color(ambar, 0.85))
	# la boca: lo que ya se tragó y, a rayas, hasta dónde llega la próxima vez
	var x: float = BORDE + int(plano.f) * _e()
	if int(plano.f) > 0:
		draw_rect(Rect2(BORDE, BORDE, x - BORDE, size.y - BORDE * 2), Color(rojo, 0.42))
	draw_rect(Rect2(x - 1.0, BORDE, 2.0, size.y - BORDE * 2), rojo)
	var xx: float = BORDE + int(plano.va) * _e()
	var y := BORDE
	while y < size.y - BORDE:
		draw_rect(Rect2(xx - 0.5, y, 1.0, 3.0), Color(rojo, 0.9))
		y += 6.0
