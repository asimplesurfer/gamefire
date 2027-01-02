extends Control
# El objetivo del mapa, siempre a la vista arriba a la derecha: qué hay que lograr y cómo
# viene, en renglones cortos. No lleva panel: letra con contorno sobre un velo suave, y una
# ficha hexagonal chica por objetivo, unidas por un riel como las del menú (ficha_hex.gd).
# No recibe toques: lo que hay debajo se sigue pudiendo tocar.

const IconoMenu = preload("res://src/ui/icono_menu.gd")
const FichaHex = preload("res://src/ui/ficha_hex.gd")
const Tema = preload("res://src/ui/tema.gd")

const TINTA := Color("ece8df")
const TENUE := Color("9aa2b0")
const VERDE := Color("7ed492")
const ROJO := Color("e8604f")
const NOCHE := Color("0e1524")
const BORDE := 10.0                         # del velo a la letra
const SANGRIA := 24.0                       # de la ficha a la letra

var fuente: Font
var fuente_fuerte: Font
var titulo := "OBJETIVO"
# Los renglones: { texto, valor? (un dato a la derecha), color? (el de la letra), marca?
# ("pend", "hecho" o "mal": un objetivo, con su ficha), icono? (un símbolo en vez de la
# ficha), n? (el número del paso, adentro de la ficha), aparte? (deja aire arriba: no es un objetivo sino un dato) }
var filas: Array = []:
	set(v):
		filas = v
		_medir()
var chica := false:                         # pantalla chica: todo un punto más apretado, y sin título
	set(v):
		chica = v
		_medir()
var titulada := false:                      # lleva título aunque la pantalla sea chica: hay más de uno
	set(v):
		titulada = v
		_medir()
var claro := false:                         # modo claro (ver tema.gd)
	set(v):
		claro = v
		_velo.bg_color = Tema.velo(1.5)
		_velo.shadow_color = Tema.sombra()
		queue_redraw()
var _velo: StyleBoxFlat


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_velo = StyleBoxFlat.new()
	_velo.bg_color = Color(0.02, 0.03, 0.06, 0.42)
	_velo.set_corner_radius_all(14)
	_velo.shadow_color = Color(0, 0, 0, 0.26)
	_velo.shadow_size = 18


func _tam() -> int:
	return 12 if chica else 13


func _alto() -> float:
	return 20.0 if chica else 23.0


func _cabeza() -> float:
	return 0.0 if (chica and not titulada) or titulo == "" else 17.0


func _ancho(texto: String, f: Font) -> float:
	return f.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, _tam()).x if f != null else 0.0


func _ancho_n(n: String) -> float:
	return fuente_fuerte.get_string_size(n, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x


func _medir() -> void:
	var ancho := 0.0
	var alto := BORDE * 2 - 4 + _cabeza()
	for f in filas:
		var w := SANGRIA + _ancho(f.texto, fuente)
		if f.get("valor", "") != "":
			w += 14 + _ancho(f.valor, fuente_fuerte)
		ancho = maxf(ancho, w)
		alto += _alto() + (5.0 if f.get("aparte", false) else 0.0)
	if _cabeza() > 0 and fuente != null:
		ancho = maxf(ancho, fuente.get_string_size(titulo, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x)
	custom_minimum_size = Vector2(ceilf(ancho + BORDE * 2), ceilf(alto)) if not filas.is_empty() else Vector2.ZERO
	queue_redraw()


func _letra(texto: String, x: float, y: float, color: Color, f: Font, tam: int) -> void:
	draw_string_outline(f, Vector2(roundf(x), roundf(y)), texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, 3, Tema.contorno())
	draw_string(f, Vector2(roundf(x), roundf(y)), texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, color)


func _draw() -> void:
	if filas.is_empty() or fuente == null:
		return
	draw_style_box(_velo, Rect2(Vector2.ZERO, size))
	var y := BORDE - 2
	if _cabeza() > 0:
		_letra(titulo, BORDE, y + 11, TENUE, fuente, 10)
		y += _cabeza()
	var cx := BORDE + 8.0
	var anterior := -1.0                                # el centro de la ficha del renglón de arriba, si era un objetivo
	for f in filas:
		if f.get("aparte", false):
			y += 5.0
		var cy := y + _alto() / 2
		var color: Color = f.get("color", TINTA)
		var marca: String = f.get("marca", "")
		if marca != "":
			if anterior >= 0:
				draw_line(Vector2(cx, anterior + 7.5), Vector2(cx, cy - 7.5), Tema.riel(), 1.5, true)
			_ficha(Vector2(cx, cy), marca, int(f.get("n", 0)))
			anterior = cy
		else:
			anterior = -1.0
			if f.get("icono", "") != "":
				IconoMenu.dibujar(self, f.icono, Vector2(cx, cy), 6.5, color)
		var base := cy + _tam() * 0.36
		_letra(f.texto, BORDE + SANGRIA, base, color, fuente, _tam())
		var valor: String = f.get("valor", "")
		if valor != "":
			_letra(valor, size.x - BORDE - _ancho(valor, fuente_fuerte), base, f.get("valor_color", color), fuente_fuerte, _tam())
		y += _alto()


# La ficha de un objetivo: vacía si falta, verde con su tilde si está, roja con su cruz si
# ya no se puede.
func _ficha(c: Vector2, marca: String, n: int = 0) -> void:
	var r := 7.0 if n == 0 else 8.5
	var verde := VERDE
	var rojo := Tema.de(ROJO, claro)
	match marca:
		"hecho":
			draw_colored_polygon(FichaHex.hexagono(c, r), verde)
			draw_polyline(FichaHex.hexagono(c, r, true), verde, 1.0, true)
			draw_polyline(PackedVector2Array([c + Vector2(-3.2, 0.2), c + Vector2(-1.0, 2.6), c + Vector2(3.4, -2.4)]), NOCHE, 1.8, true)
		"mal":
			draw_colored_polygon(FichaHex.hexagono(c, r), Tema.ficha(claro))
			draw_polyline(FichaHex.hexagono(c, r, true), rojo, 1.4, true)
			draw_line(c + Vector2(-2.6, -2.6), c + Vector2(2.6, 2.6), rojo, 1.6, true)
			draw_line(c + Vector2(-2.6, 2.6), c + Vector2(2.6, -2.6), rojo, 1.6, true)
		_:
			draw_colored_polygon(FichaHex.hexagono(c, r), Tema.ficha(claro))
			draw_polyline(FichaHex.hexagono(c, r, true), Tema.filo(claro, 0.6), 1.3, true)
			if n > 0: draw_string(fuente_fuerte, c + Vector2(-_ancho_n(str(n)) / 2.0, 4.0), str(n), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Tema.de(TINTA, claro))
