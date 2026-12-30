extends Button
# Una entrada de menú: una ficha hexagonal con su símbolo y, debajo, su nombre. No lleva
# panel: va suelta sobre el tablero, unida a las demás por un riel (ver riel.gd). La
# elegida se ve más grande, clara y con un aro azul; las otras, oscuras y de filo fino.
# Toda la ficha, con su rótulo, es el botón: que se pueda tocar con el dedo.

const IconoMenu = preload("res://src/ui/icono_menu.gd")
const Tema = preload("res://src/ui/tema.gd")

const RADIO := 23.0                         # del hexágono elegido; los demás, dos menos
const ARO := 6.0                            # lo que el aro azul sobresale del hexágono
const ARRIBA := 6.0                         # aire sobre el aro
const ALTO := 90.0                          # de la ficha con su rótulo
const NOTA := 14.0                          # lo que suma el renglón de la nota
const TINTA := Color("ece8df")
const TENUE := Color("9aa2b0")
const AZUL := Color("7ea6f0")
const NOCHE := Color("0e1524")
const VERDE := Color("7ed492")

var icono := ""
var rotulo := ""
var nota := ""                              # un dato chico bajo el rótulo
var nota_color := Color(1, 1, 1, 0.72)
var estado := ""                            # "si" o "no": una opción que se prende y se apaga; lleva una luz
var apagada := false                        # la salida (Cancelar): más tenue
var gris := false                           # una acción que ahora no se puede hacer: se ve en gris, y la nota dice por qué
var claro := false:                         # modo claro (ver tema.gd)
	set(v):
		claro = v
		queue_redraw()
var con_nota := false:                      # el riel reserva el renglón de la nota en todas sus fichas
	set(v):
		con_nota = v
		_medir()
var paso := 70.0:                           # el ancho de la ficha: cada cuánto va una en el riel
	set(v):
		paso = v
		_medir()
var fuente: Font
var fuente_fuerte: Font
var elegida := false:
	set(v):
		if v != elegida:
			elegida = v
			queue_redraw()


func _init() -> void:
	focus_mode = Control.FOCUS_NONE
	flat = true
	for e in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
		add_theme_stylebox_override(e, StyleBoxEmpty.new())
	_medir()


# Lo que ocupa. (Un botón no deja que su guion diga cuánto mide: va como tamaño mínimo.)
func _medir() -> void:
	custom_minimum_size = Vector2(paso, ALTO + (NOTA if con_nota else 0.0))


# El centro del hexágono, en las coordenadas de la ficha.
func centro() -> Vector2:
	return Vector2(size.x / 2, ARRIBA + RADIO + ARO)


static func hexagono(c: Vector2, r: float, cerrado: bool = false) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for k in 7 if cerrado else 6:
		var a := deg_to_rad(-90.0 + 60.0 * k)
		pts.append(c + Vector2(cos(a), sin(a)) * r)
	return pts


func _draw() -> void:
	var c := centro()
	var modo := get_draw_mode()
	var k := 0.93 if modo == DRAW_PRESSED or modo == DRAW_HOVER_PRESSED else 1.0      # apretada, se hunde un poco
	if elegida:
		# en oscuro, clara con el símbolo oscuro; en claro, azul con el símbolo blanco
		var lleno: Color = Color("6b7280") if gris else (Tema.C_AZUL if claro else TINTA)
		draw_polyline(hexagono(c, (RADIO + ARO) * k, true), AZUL, 2.0, true)
		draw_colored_polygon(hexagono(c, RADIO * k), lleno)
		draw_polyline(hexagono(c, RADIO * k, true), lleno, 1.0, true)
		IconoMenu.dibujar(self, icono, c, 10.0 * k, Color.WHITE if claro and not gris else NOCHE)
	else:
		if claro:                                           # la blanca flota: su sombra, apenas corrida
			draw_colored_polygon(hexagono(c + Vector2(0, 2.5), (RADIO - 0.5) * k), Color(0.02, 0.03, 0.06, 0.2))
		draw_colored_polygon(hexagono(c, (RADIO - 2) * k), Tema.ficha(claro))
		draw_polyline(hexagono(c, (RADIO - 2) * k, true), Tema.filo(claro, 0.32), 1.2, true)
		IconoMenu.dibujar(self, icono, c, 9.0 * k, Color(Tema.de(TENUE, claro), 0.5) if gris else Tema.de(TENUE if apagada else TINTA, claro))
	if estado != "":
		# la luz: verde si está prendida, apagada si no
		var p := c + Vector2(RADIO * 0.82, -RADIO * 0.62)
		draw_circle(p, 6.5, Color.WHITE if claro else Color(0.047, 0.058, 0.086, 1.0), true, -1.0, true)
		draw_circle(p, 4.2, Tema.de(VERDE, claro) if estado == "si" else Tema.filo(claro, 0.26), true, -1.0, true)
	if fuente == null:
		return
	var y := c.y + RADIO + ARO + 17.0
	var tinta := Color.WHITE
	_letra(rotulo, y, 14 if elegida else 12, tinta if elegida else Color(tinta, 0.62 if apagada else 0.9), fuente_fuerte if elegida and fuente_fuerte != null else fuente)
	if nota != "":
		_letra(nota, y + NOTA, 11, nota_color, fuente)


# Un renglón centrado bajo el hexágono, con contorno.
func _letra(texto: String, y: float, tam: int, color: Color, f: Font) -> void:
	var w := f.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x
	var pos := Vector2(roundf(size.x / 2 - w / 2), y)
	draw_string_outline(f, pos, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, 3, Tema.contorno())
	draw_string(f, pos, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, color)
