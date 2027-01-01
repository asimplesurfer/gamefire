extends Control
# Un mando dibujado con líneas, con un botón encendido: el que se está pidiendo en la pantalla
# para configurarlo (ver src/mando.gd). Los nombres de los botones, según la familia.

const Mando = preload("res://src/mando.gd")

const CUERPO := Color("252c3d")
const LINEA := Color("7f8aa3")
const LUZ := Color("f0c264")

# lo que lleva escrito cada gatillo, por familia
const ARRIBA := {"ps": ["L1", "R1", "L2", "R2"], "xbox": ["LB", "RB", "LT", "RT"], "nintendo": ["L", "R", "ZL", "ZR"]}

var accion := "":                           # el botón encendido
	set(v):
		accion = v
		queue_redraw()
var familia := "ps":
	set(v):
		familia = v if ARRIBA.has(v) else "ps"
		queue_redraw()


func _init() -> void:
	custom_minimum_size = Vector2(300, 190)
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var o := Vector2(size.x / 2, 100)
	# los de arriba, que asoman por detrás del cuerpo
	var nombres: Array = ARRIBA[familia]
	for i in 4:
		var lado := -1.0 if i % 2 == 0 else 1.0
		var de_atras := i >= 2
		var r := Rect2(o.x + lado * 84 - 31, o.y - (92 if de_atras else 66), 62, 22)
		_placa(r, 7, ["girar_izq", "girar_der", "anterior", "siguiente"][i] == accion)
		_letra(r.get_center(), nombres[i], 12, ["girar_izq", "girar_der", "anterior", "siguiente"][i] == accion)
	# el cuerpo y las empuñaduras
	var caja := StyleBoxFlat.new()
	caja.bg_color = CUERPO
	caja.set_corner_radius_all(34)
	for lado in [-1.0, 1.0]:
		draw_set_transform(o + Vector2(lado * 100, 40), lado * -0.32)
		draw_style_box(caja, Rect2(-27, -46, 54, 92))
	draw_set_transform(Vector2.ZERO)
	draw_style_box(caja, Rect2(o.x - 128, o.y - 44, 256, 88))
	# la cruceta
	var c := o + Vector2(-84, -8)
	var hacia_donde := {"arriba": Vector2.UP, "abajo": Vector2.DOWN, "izquierda": Vector2.LEFT, "derecha": Vector2.RIGHT}
	for d in hacia_donde:
		var hacia: Vector2 = hacia_donde[d]
		var medio := c + hacia * 17
		var t := Vector2(14, 18) if hacia.x == 0 else Vector2(18, 14)
		_placa(Rect2(medio - t / 2, t), 4, accion == d)
	# los cuatro de la derecha
	c = o + Vector2(84, -8)
	for par in [["ficha", Vector2.UP], ["volver", Vector2.RIGHT], ["confirmar", Vector2.DOWN], ["peligro", Vector2.LEFT]]:
		var p: Vector2 = c + par[1] * 20
		var si: bool = accion == par[0]
		draw_circle(p, 11, LUZ if si else Color(1, 1, 1, 0.05), true, -1, true)
		draw_arc(p, 11, 0, TAU, 32, LUZ if si else LINEA, 1.5, true)
		_letra(p, str(Mando.BOTONES[familia][par[0]]), 13, si)
	# el del menú, y su par
	_placa(Rect2(o.x - 38, o.y - 30, 18, 9), 4, false)
	_placa(Rect2(o.x + 20, o.y - 30, 18, 9), 4, accion == "menu")
	# las palancas
	for lado in [-1.0, 1.0]:
		var p := o + Vector2(lado * 36, 22)
		var empuja: Vector2 = {"mira": Vector2.DOWN, "gira": Vector2.RIGHT}.get(accion, Vector2.ZERO) if lado > 0 else Vector2.ZERO
		draw_arc(p, 19, 0, TAU, 40, LINEA, 1.5, true)
		draw_circle(p + empuja * 7, 12, LUZ if empuja != Vector2.ZERO else Color("3a4359"), true, -1, true)
		if empuja != Vector2.ZERO:                        # hacia dónde
			var punta := p + empuja * 36
			var n := Vector2(-empuja.y, empuja.x)
			draw_line(p + empuja * 24, punta, LUZ, 2.5, true)
			draw_line(punta, punta - empuja * 7 + n * 6, LUZ, 2.5, true)
			draw_line(punta, punta - empuja * 7 - n * 6, LUZ, 2.5, true)


func _placa(r: Rect2, radio: int, si: bool) -> void:
	var caja := StyleBoxFlat.new()
	caja.bg_color = LUZ if si else Color("313a50")
	caja.border_color = LUZ if si else LINEA
	caja.set_border_width_all(1)
	caja.set_corner_radius_all(radio)
	draw_style_box(caja, r)


func _letra(c: Vector2, texto: String, cuerpo: int, si: bool) -> void:
	var f := get_theme_font("font", "Label")
	var t := f.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, cuerpo)
	draw_string(f, c + Vector2(-t.x / 2, (f.get_ascent(cuerpo) - f.get_descent(cuerpo)) / 2), texto, HORIZONTAL_ALIGNMENT_LEFT, -1, cuerpo, Color("1a1f2c") if si else Color("d5dbe8"))
