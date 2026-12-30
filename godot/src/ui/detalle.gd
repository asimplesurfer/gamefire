extends Control
# La ficha de detalle de un personaje. En el medio queda su pieza, vista de cerca en el
# tablero (de eso se ocupa main.gd, ver_detalle); a la izquierda, quién es: el retrato en
# grande, el nombre y su historia; a la derecha, lo que sirve para jugar: la clase, el nivel,
# los números, el arma y las habilidades. Nada va en una placa: de cada costado sale una sombra
# desenfocada que se deshace hacia el centro. En una pantalla angosta hay una sola, abajo.

const Game = preload("res://src/core/game.gd")
const Data = preload("res://src/data/data.gd")
const Arma = preload("res://src/ui/arma.gd")
const IconoArma = preload("res://src/ui/icono_arma.gd")
const IconoMenu = preload("res://src/ui/icono_menu.gd")
const VELO := preload("res://src/render/shaders/velo.gdshader")
const RETRATO := preload("res://src/render/shaders/retrato.gdshader")

const TINTA := Color("f3f6fc")
const TENUE := Color(0.86, 0.88, 0.92, 0.80)
const ORO := Color("f0c264")
const VERDE := Color("8fe0b0")
const AMBAR := Color("f2cf6b")
const ROJO := Color("f07a6a")
const LILA := Color("cfc0ff")
const ANGOSTA := 700.0                      # de acá para abajo, todo en una sola columna

var hud                                     # la interfaz: de ahí salen la letra y los retratos
var quien = null                            # la unidad que muestra
var _velo: ColorRect                        # la sombra de la izquierda, y la de los datos
var _velo_datos: ColorRect
var _cara: TextureRect
var _izq: VBoxContainer
var _rollo: ScrollContainer
var datos: VBoxContainer
var _pie: HBoxContainer
var _recortes := {}                         # look -> el retrato sin el aire de alrededor


func armar(interfaz) -> void:
	hud = interfaz
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			hud.close_detail())
	_velo = _sombra(Color(0.022, 0.027, 0.042, 0.68), 0)
	add_child(_velo)
	_velo_datos = _sombra(Color(0.022, 0.027, 0.042, 0.72), 1)
	add_child(_velo_datos)
	_cara = TextureRect.new()
	_cara.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_cara.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_cara.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cara.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_cara.material = ShaderMaterial.new()
	_cara.material.shader = RETRATO
	add_child(_cara)
	_izq = hud._columna(0)
	_izq.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_izq)
	_rollo = ScrollContainer.new()
	_rollo.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(_rollo)
	datos = hud._columna(9)
	datos.size_flags_horizontal = Control.SIZE_FILL            # su ancho se lo da acomodar()
	_rollo.add_child(datos)
	_pie = hud._fila(8)
	add_child(_pie)


# desde: de qué costado sale (ver el shader).
func _sombra(tinte: Color, desde: int) -> ColorRect:
	var c := ColorRect.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = VELO
	m.set_shader_parameter("tinte", tinte)
	m.set_shader_parameter("luz", 0.55)
	m.set_shader_parameter("turbio", 3.6)
	m.set_shader_parameter("desde", desde)
	c.material = m
	return c


func angosta() -> bool:
	return hud._raiz.size.x < ANGOSTA


# Cuánto agrandar la letra y los márgenes: 1 en una ventana de 800 de alto.
func _escala() -> float:
	return clampf(hud._raiz.size.y / 800.0, 0.62, 1.25)


# Dónde tiene que quedar la pieza en la pantalla, y cuánto lugar tiene alrededor.
func centro() -> Vector2:
	var tam: Vector2 = hud._raiz.size
	if angosta():
		return Vector2(tam.x / 2, (tam.y - _alto_de_abajo()) / 2)
	return Vector2(tam.x / 2, tam.y * 0.53)


# Cuántas unidades de pantalla mide ahí una casilla.
func zoom() -> float:
	var tam: Vector2 = hud._raiz.size
	var alto := centro().y * 2.0
	return clampf(minf(tam.x, alto) * 0.45 if angosta() else minf(tam.x * 0.62, alto) * 0.33, 78.0, 300.0)


func _alto_de_abajo() -> float:
	return minf(hud._raiz.size.y * 0.58, 500.0)


# ---------- lo que muestra ----------

func mostrar(s: Dictionary, u: Dictionary) -> void:
	quien = u
	for caja in [_izq, datos, _pie]:
		for viejo in caja.get_children():
			caja.remove_child(viejo)
			viejo.queue_free()
	var chica := angosta()
	_cara.visible = not chica
	_velo.visible = not chica
	_izq.visible = not chica
	_cara.texture = _recorte(str(u.look))
	if chica:
		_cabecera_angosta(u)
	else:
		_quien_es(u)
	_datos(s, u)
	_botones()
	_rollo.scroll_vertical = 0
	acomodar()
	hud._aparecer(self)


static func _lore(u: Dictionary) -> String:
	var de: Dictionary = Data.ELENCO.get(str(u.id), {})
	return str(de.get("lore", Game.class_of(u).get("note", "")))


# quien tomó el puesto de otro (Nico, Vera) lo lleva en la ficha
static func _cargo(u: Dictionary) -> String:
	var cls: Dictionary = Game.class_of(u)
	var de: Dictionary = Data.ELENCO.get(str(u.id), {})
	return str(cls.name) if cls.has("primero") else str(de.get("cargo", cls.name))


func _acento(u: Dictionary) -> Color:
	return ORO if u.team == "player" else (hud.TEAM_COLOR[u.team] as Color)


# A la izquierda: el nombre, una línea y su historia.
func _quien_es(u: Dictionary) -> void:
	var k := _escala()
	var nombre: Label = hud._texto(str(u.name), int(54 * k), TINTA)
	nombre.add_theme_font_override("font", hud._fuente_fuerte)
	nombre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_izq.add_child(nombre)
	var raya := Raya.new()
	raya.color = _acento(u)
	raya.custom_minimum_size.y = 14 * k
	_izq.add_child(raya)
	var historia := _lore(u)
	if historia != "":
		var l: Label = hud._texto(historia, int(roundf(17 * maxf(k, 0.8))), Color(0.93, 0.95, 1.0, 0.94), true)
		l.add_theme_constant_override("line_spacing", int(5 * k))
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_izq.add_child(l)


# En una pantalla angosta: el retrato chico, el nombre y la historia, arriba de los datos.
func _cabecera_angosta(u: Dictionary) -> void:
	var f: HBoxContainer = hud._fila(14)
	datos.add_child(f)
	var cara: TextureRect = hud._retratera(92, 92)
	cara.texture = _recorte(str(u.look))
	cara.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	cara.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	f.add_child(cara)
	var c: VBoxContainer = hud._columna(4)
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	f.add_child(c)
	var nombre: Label = hud._texto(str(u.name), 28, TINTA)
	nombre.add_theme_font_override("font", hud._fuente_fuerte)
	c.add_child(nombre)
	var raya := Raya.new()
	raya.color = _acento(u)
	raya.custom_minimum_size.y = 6
	c.add_child(raya)
	var historia := _lore(u)
	if historia != "":
		datos.add_child(hud._texto(historia, 14, Color(0.93, 0.95, 1.0, 0.94), true))
	_aire()


# Lo que separa una parte de la siguiente es el espacio, no una línea.
func _aire() -> void:
	var c := Control.new()
	c.custom_minimum_size.y = 8 if angosta() else 14 * _escala()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	datos.add_child(c)


func _rotulo(texto: String) -> void:
	_aire()
	datos.add_child(hud._texto(texto, 11, Color(TENUE, 0.62)))


func _renglon(rotulo: String, valor: String, color: Color = TINTA) -> void:
	var f: HBoxContainer = hud._fila(10)
	var r: Label = hud._texto(rotulo, 13, TENUE)
	r.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	f.add_child(r)
	var v: Label = hud._texto(valor, 13, color, true)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	f.add_child(v)
	datos.add_child(f)


func _barra(valor: float, color: Color, alto: float) -> ProgressBar:
	var b: ProgressBar = hud._barra(60, alto, color)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.value = valor
	return b


# Cuánto confía en el capitán: el medidor va del rojo al verde, con el medio marcado. El
# capitán no lo lleva, ni nadie si el capitán ya no está.
func _lealtad(s: Dictionary, u: Dictionary) -> void:
	var v = Game.loyalty(s, u)
	if v == null:
		return
	_aire()
	var f: HBoxContainer = hud._fila(10)
	datos.add_child(f)
	var rot: Label = hud._texto("Lealtad al capitán", 13, TENUE)
	rot.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	f.add_child(rot)
	f.add_child(hud._texto(palabra_de_lealtad(v), 14, Medidor.tono(float(v) / Game.LEAL_TOPE).lerp(Color.WHITE, 0.25)))
	var m := Medidor.new()
	m.valor = float(v) / Game.LEAL_TOPE
	m.custom_minimum_size.y = 20
	m.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	datos.add_child(m)


static func palabra_de_lealtad(v: int) -> String:
	if v <= -4: return "En contra"
	if v < 0: return "Desconfía"
	if v == 0: return "Sin decidir"
	return "Confía" if v < 4 else "Leal"


# A la derecha: lo que sirve para jugar.
func _datos(s: Dictionary, u: Dictionary) -> void:
	var cls: Dictionary = Game.class_of(u)
	var w = Game.weapon_of(u)
	var color: Color = hud.TEAM_COLOR[u.team]
	# la clase y el nivel
	var cab: HBoxContainer = hud._fila(8)
	datos.add_child(cab)
	var k := 1.0 if angosta() else maxf(_escala(), 0.85)
	var cargo: Label = hud._texto(_cargo(u), 17 if angosta() else int(24 * k), TINTA, true)
	cargo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cargo.size_flags_vertical = Control.SIZE_SHRINK_END
	cab.add_child(cargo)
	if u.has("lvl"):
		var n: Label = hud._texto("Nivel %d" % int(u.lvl), 17, ORO if u.team == "player" else TINTA)
		n.size_flags_vertical = Control.SIZE_SHRINK_END
		cab.add_child(n)
	if not angosta():                                        # la misma línea que bajo el nombre, del otro lado
		var raya := Raya.new()
		raya.color = _acento(u)
		raya.al_reves = true
		raya.custom_minimum_size.y = 12 * k
		datos.add_child(raya)
	# la vida y la experiencia
	var r: float = float(u.hp) / u.maxhp
	var tabla := GridContainer.new()
	tabla.columns = 3
	tabla.add_theme_constant_override("h_separation", 10)
	tabla.add_theme_constant_override("v_separation", 5)
	datos.add_child(tabla)
	tabla.add_child(hud._texto("Vida", 13, TENUE))
	tabla.add_child(_barra(r * 100, VERDE if r > 0.5 else (AMBAR if r > 0.25 else ROJO), 9))
	tabla.add_child(_numero("%d/%d" % [u.hp, u.maxhp], 15))
	if u.has("xp"):
		tabla.add_child(hud._texto("Exp", 13, TENUE))
		tabla.add_child(_barra(u.xp, ORO, 5))
		tabla.add_child(_numero("%d/%d" % [int(u.xp), Game.XP_NIVEL], 13))
	var marcas := []
	if u.stun > 0:
		marcas.append("Aturdido" if s.has("kind") else "En el suelo (%d)" % u.stun)
	if u.noShield:
		marcas.append("Sin escudo")
	if not marcas.is_empty():
		datos.add_child(hud._texto(" · ".join(marcas), 13, AMBAR))
	_lealtad(s, u)
	# los números
	_aire()
	for par in [["Fuerza", u.str, "fuerza"], ["Habilidad", u.skl, "habilidad"], ["Velocidad", u.spd, "velocidad"],
			["Defensa", u.def - (2 if u.noShield else 0), "defensa"], ["Movimiento", u.mov, "movimiento"]]:
		var f: HBoxContainer = hud._fila(12)
		var ic := Simbolo.new()
		ic.icono = par[2]
		ic.color = Color(1, 1, 1, 0.78)
		f.add_child(ic)
		var rot: Label = hud._texto(par[0], int(16 * k), TENUE)
		rot.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		f.add_child(rot)
		f.add_child(_numero(str(par[1]), int(20 * k)))
		datos.add_child(f)
	# el arma y lo que lleva encima
	if w != null:
		_aire()
		var f: HBoxContainer = hud._fila(12)
		datos.add_child(f)
		var ic := IconoArma.new(36)
		ic.icono = Arma.de(w)
		ic.color = Color.WHITE
		ic.fondo = Color(1, 1, 1, 0.12)
		f.add_child(ic)
		var c: VBoxContainer = hud._columna(1)
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		f.add_child(c)
		c.add_child(hud._texto(str(w.name), 16, TINTA))
		c.add_child(hud._texto("Poder %d · Golpe %d · Alcance %s" % [w.mt, w.hit, str(w.min) if w.min == w.max else "%d–%d" % [w.min, w.max]], 12, TENUE))
	if cls.get("heal", 0) > 0:
		_renglon("Cura", "+%d por turno, a quien tenga al lado" % Game.heal_of(u), VERDE)
	if Game.apoyo_of(u) > 0:
		_renglon("Apoyo", "burbuja láser o señuelo, a %d casillas o menos" % Game.apoyo_of(u), LILA)
	if s.has("espuma") and Game.foam_of(s, u) > 0:
		_renglon("Espuma de sellado", "a %d casillas o menos" % Game.foam_of(s, u), LILA)
	if u.has("adre"):
		var n := int(u.adre)
		_renglon("Adrenalina", ("%d dosis" % n) if n > 0 else "ya la usó", VERDE if n > 0 else TENUE)
	if int(u.get("burbuja", 0)) > 0:
		_renglon("Burbuja láser", "el próximo ataque no le hace nada" if int(u.burbuja) == 1 else "los dos próximos ataques no le hacen nada", LILA)
	if u.get("senuelo", false):
		_renglon("Señuelo", "atrae los ataques de todo enemigo que llegue hasta aquí", AMBAR)
	if u.get("debil", false):
		_renglon("Ciclo cortado", "despertó antes de tiempo: sus números quedaron más bajos", AMBAR)
	# lo que aprendió
	var habs: Array = u.get("skills", [])
	if not habs.is_empty():
		_rotulo("HABILIDADES")
		for id in habs:
			var h: Dictionary = Data.SKILLS.get(id, {})
			var c: VBoxContainer = hud._columna(1)
			c.add_child(hud._texto(str(h.get("name", id)), 15, TINTA))
			c.add_child(hud._texto(str(h.get("text", "")), 13, TENUE, true))
			datos.add_child(c)


func _numero(texto: String, tam: int) -> Label:
	var l: Label = hud._texto(texto, tam, TINTA)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return l


# Abajo a la derecha: pasar a la ficha que sigue y cerrar, cada uno con su tecla.
func _botones() -> void:
	for par in [["Siguiente", "siguiente", func(): hud.pedido.emit("detail_next")], ["Cerrar", "ficha", hud.close_detail]]:
		var b: Button = hud._boton("%s   %s" % [par[0], hud.tecla(par[1])] if not angosta() else str(par[0]))
		b.add_theme_font_size_override("font_size", 14)
		for estado in ["normal", "hover", "pressed", "focus"]:
			var caja: StyleBoxFlat = hud._caja(Color(1, 1, 1, 0.08 if estado == "normal" else 0.2), Color.TRANSPARENT, 6, 8)
			caja.content_margin_left = 16
			caja.content_margin_right = 16
			b.add_theme_stylebox_override(estado, caja)
		b.pressed.connect(par[2])
		_pie.add_child(b)


# Cambió con qué se juega: los botones nombran otras teclas.
func renombrar() -> void:
	for viejo in _pie.get_children():
		_pie.remove_child(viejo)
		viejo.queue_free()
	_botones()
	acomodar()


# ---------- acomodar ----------

func acomodar() -> void:
	if hud == null or quien == null:
		return
	_medido = datos.get_combined_minimum_size()
	var tam: Vector2 = hud._raiz.size
	if tam.x <= 0 or tam.y <= 0:
		return
	var chica := angosta()
	var pie := _pie.get_combined_minimum_size()
	var margen: float = 16.0 if chica else clampf(tam.x * 0.022, 14, 34) + 6
	var abajo: float = margen if chica else margen + tam.y * 0.035        # donde terminan las dos columnas
	var ancho: float = tam.x - 2 * margen if chica else clampf(tam.x * 0.255, 250, 370)
	datos.custom_minimum_size.x = ancho
	datos.size.x = ancho
	for l in datos.find_children("*", "Label", true, false):      # los renglones que se parten necesitan saber su ancho
		if l.autowrap_mode != TextServer.AUTOWRAP_OFF:
			l.custom_minimum_size.x = 0
	var hasta: float = tam.y - abajo - pie.y - (10.0 if chica else 22.0 * _escala())
	var techo: float = tam.y - _alto_de_abajo() if chica else margen
	var alto := minf(datos.get_combined_minimum_size().y, hasta - techo)
	if datos.get_combined_minimum_size().y > hasta - techo:        # no entra: lugar para la barra
		datos.custom_minimum_size.x = ancho - 14
		datos.size.x = ancho - 14
	_rollo.position = Vector2(tam.x - margen - ancho, hasta - alto if chica else techo + (hasta - techo - alto) / 2)
	_rollo.size = Vector2(ancho, alto)
	_pie.size = pie
	_pie.position = Vector2(tam.x - margen - pie.x, tam.y - abajo - pie.y)
	if chica:
		_velo_datos.position = Vector2(0, _rollo.position.y - 90)
		_velo_datos.size = Vector2(tam.x, tam.y - _velo_datos.position.y)
	else:
		_velo_datos.position = Vector2(tam.x * 0.5, 0)
		_velo_datos.size = Vector2(tam.x * 0.5, tam.y)
	_velo_datos.material.set_shader_parameter("desde", 2 if chica else 1)
	_velo_datos.material.set_shader_parameter("fundido", Vector2(1.0 - 90.0 / _velo_datos.size.y, 1.0) if chica else Vector2(0.42, 1.0))
	if chica:
		return
	_velo.position = Vector2.ZERO
	_velo.size = Vector2(tam.x * 0.5, tam.y)
	# la columna de la izquierda: el retrato llega hasta el nombre, que se le monta un poco
	var col: float = clampf(tam.x * 0.3, 230, 430)
	var texto := _alto_de_la_izquierda(col)
	_izq.position = Vector2(margen, tam.y - abajo - texto)
	_izq.size = Vector2(col, texto)
	var sube: float = 46.0 * _escala()
	var hueco := Rect2(0, tam.y * 0.035, col + margen, _izq.position.y + sube - tam.y * 0.035)
	if _cara.texture != null:
		var t: Vector2 = _cara.texture.get_size()
		var k := minf(hueco.size.x / t.x, hueco.size.y / t.y)
		_cara.size = t * k
		_cara.position = Vector2(hueco.position.x + (hueco.size.x - _cara.size.x) / 2, hueco.end.y - _cara.size.y)


# Lo que ocupa el texto de la izquierda con ese ancho. Una etiqueta que se parte no sabe su
# alto hasta que la acomodan: se calcula con la letra.
func _alto_de_la_izquierda(ancho: float) -> float:
	var alto := 0.0
	for n in _izq.get_children():
		if n is Label and n.autowrap_mode != TextServer.AUTOWRAP_OFF:
			n.custom_minimum_size.x = ancho
			var cuerpo: int = n.get_theme_font_size("font_size")
			var f: Font = n.get_theme_font("font")
			var renglones := roundi(f.get_multiline_string_size(n.text, HORIZONTAL_ALIGNMENT_LEFT, ancho, cuerpo).y / f.get_height(cuerpo))
			alto += renglones * (f.get_height(cuerpo) + n.get_theme_constant("line_spacing"))
		else:
			alto += n.get_combined_minimum_size().y
	return alto


# Con todo ya en pantalla, los textos partidos dicen cuánto miden de verdad.
var _medido := Vector2.ZERO

func _process(_delta: float) -> void:
	if not visible:
		return
	var m := datos.get_combined_minimum_size()
	if m != _medido:
		acomodar()


func rodar(px: float) -> void:
	_rollo.scroll_vertical += int(px)


# El retrato grande de quien tenga uno (si no, el de siempre), sin el aire de alrededor.
func _recorte(look: String) -> Texture2D:
	if _recortes.has(look):
		return _recortes[look]
	var ruta := "res://art/retratos/grande/%s.webp" % look
	var t: Texture2D = load(ruta) if ResourceLoader.exists(ruta) else hud.retrato(look)
	var img := t.get_image()
	if img.is_compressed():
		img.decompress()
	var a := AtlasTexture.new()
	a.atlas = t
	a.region = Rect2(img.get_used_rect())
	a.filter_clip = true
	_recortes[look] = a
	return a


# La línea bajo el nombre: un trazo del color del bando que se afina.
class Raya extends Control:
	var color := Color.WHITE
	var al_reves := false                   # el trazo, a la derecha

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var y := size.y * 0.35
		draw_rect(Rect2(0, y - 0.5, size.x, 1), Color(color, 0.35))
		draw_rect(Rect2(size.x * 0.7 if al_reves else 0.0, y - 2, size.x * 0.3, 4), color)


# Un medidor de dos lados: rojo a la izquierda, verde a la derecha, y una aguja.
class Medidor extends Control:
	var valor := 0.0                        # de -1 a 1

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	static func tono(v: float) -> Color:
		var medio := Color("d9c98a")
		return medio.lerp(Color("45c98a"), minf(1.0, v * 1.25)) if v > 0.0 else medio.lerp(Color("e5533f"), minf(1.0, -v * 1.25))

	func _draw() -> void:
		var alto := 9.0
		var y := (size.y - alto) / 2
		draw_rect(Rect2(-1, y - 1, size.x + 2, alto + 2), Color(0.02, 0.03, 0.05, 0.75))
		var n := 40
		for i in n:
			var x0 := roundf(size.x * i / n)
			var x1 := roundf(size.x * (i + 1) / n)
			var v := (i + 0.5) / n * 2.0 - 1.0
			# encendido, el tramo del medio a la aguja; lo demás, apagado
			var va := (v >= 0.0 and v <= valor) or (v <= 0.0 and v >= valor)
			draw_rect(Rect2(x0, y, x1 - x0, alto), Color(tono(v), 1.0 if va else 0.5))
		draw_rect(Rect2(size.x / 2 - 1, y - 3, 2, alto + 6), Color(1, 1, 1, 0.55))
		var c := Vector2(clampf(size.x * (valor + 1.0) / 2, 5.0, size.x - 5.0), size.y / 2)
		draw_colored_polygon(PackedVector2Array([c + Vector2(0, -10), c + Vector2(7, 0), c + Vector2(0, 10), c + Vector2(-7, 0)]), Color(0.02, 0.03, 0.05, 0.95))
		draw_colored_polygon(PackedVector2Array([c + Vector2(0, -7.5), c + Vector2(5, 0), c + Vector2(0, 7.5), c + Vector2(-5, 0)]), Color.WHITE)


# El símbolo de un número de la ficha.
class Simbolo extends Control:
	var icono := ""
	var color := Color.WHITE

	func _init() -> void:
		custom_minimum_size = Vector2(17, 17)
		size_flags_vertical = Control.SIZE_SHRINK_CENTER
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		IconoMenu.dibujar(self, icono, size / 2, minf(size.x, size.y) / 2, color)
