extends CanvasLayer
# Todo lo que no es el mapa: barra superior, objetivo, ficha de unidad con su retrato,
# menú de acciones, pronóstico de combate, diálogos, carteles de fase y pantallas de
# título y final. Se arma entero por código, sobre un tema propio (ver _tema()).
#
# Los botones no hacen nada por sí mismos: avisan con la señal pedido(nombre) y es
# main.gd quien decide.

const Game = preload("res://src/core/game.gd")

signal pedido(nombre: String)

const TEAM_LABEL := {"player": "A tus órdenes", "ally": "Vecino", "enemy": "Guardia"}
const TEAM_COLOR := {"player": Color("7ea6f0"), "ally": Color("7fd09c"), "enemy": Color("ef8676")}
const BANNER_COLOR := {"player": Color("5b8ae8"), "ally": Color("58b47c"), "enemy": Color("e0604e"), "floor": Color("e0b050")}

const TINTA := Color("e9e3d3")
const TENUE := Color("9aa3b2")
const ORO := Color("d9b46a")
const FONDO := Color(0.066, 0.08, 0.115, 0.93)
const VERDE := Color("7ed492")
const AMBAR := Color("ecc65a")
const ROJO := Color("e8604f")

var speed := 1.0
var reduced := false
var shown = null                       # la unidad que muestra la ficha
var state: Dictionary = {}

var _retratos := {}
var _raiz: Control
var _chip_turno: Label
var _chip_suelo: Label
var _chip_vecinos: Label
var _btn_peligro: Button
var _btn_velocidad: Button
var _meta_cayo: Label
var _meta_lena: Label
var _meta_vecinos: Label
var _meta_pie: Label
var _registro: PanelContainer
var _lista: VBoxContainer
var _ficha_vacia: Label
var _ficha: VBoxContainer
var _retrato: TextureRect
var _nombre: Label
var _clase: Label
var _pv_barra: ProgressBar
var _pv: Label
var _stats: GridContainer
var _arma: Label
var _marcas: Label
var _nota: Label
var _btn_fin: Button
var _btn_sig: Button
var _arm_hasta := 0.0
var _menu: PanelContainer
var _menu_caja: VBoxContainer
var _menu_items: Array = []
var _menu_i := 0
var _al_elegir: Callable
var _pron: PanelContainer
var _pron_a: VBoxContainer
var _pron_d: VBoxContainer
var _pron_nota: Label
var _al_ok: Callable
var _al_volver: Callable
var _aviso: PanelContainer
var _aviso_txt: Label
var _cartel: PanelContainer
var _cartel_txt: Label
var _cartel_sub: Label
var _dlg: PanelContainer
var _dlg_retrato: TextureRect
var _dlg_nombre: Label
var _dlg_txt: Label
var _dlg_saltar: Button
var _avanza := false
var _salta := false
var _preg: Control
var _preg_txt: Label
var _preg_si: Button
var _preg_no: Button
var _respuesta = null
var _titulo: Control
var _btn_continuar: Button
var _ayuda: Control
var _ayuda_txt: Label
var _fin: Control
var _fin_antetitulo: Label
var _fin_titulo: Label
var _fin_txt: Label
var _fin_stats: GridContainer
var _fin_eleccion: Label
var _fin_otra: Button


# ---------- armado ----------

func _ready() -> void:
	layer = 1
	_raiz = Control.new()
	_raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	_raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_raiz.theme = _tema()
	add_child(_raiz)
	_armar_barra()
	_armar_izquierda()
	_armar_derecha()
	_armar_menu()
	_armar_pronostico()
	_armar_avisos()
	_armar_dialogo()
	_armar_pregunta()
	_armar_fin()
	_armar_ayuda()
	_armar_titulo()


static func _caja(color: Color, borde: Color, radio: int = 6, margen: int = 10, ancho_borde: int = 1) -> StyleBoxFlat:
	var c := StyleBoxFlat.new()
	c.bg_color = color
	c.border_color = borde
	c.set_border_width_all(ancho_borde)
	c.set_corner_radius_all(radio)
	c.set_content_margin_all(margen)
	return c


# El tema de la interfaz: paneles oscuros con filo dorado y botones de dos clases.
func _tema() -> Theme:
	var t := Theme.new()
	t.default_font_size = 15
	# La letra de Godot no trae flechas ni marcas de verificación, y en el navegador no hay
	# letras del sistema a las que recurrir: las pone DejaVu Sans, que viaja con el juego.
	var respaldos: Array[Font] = [load("res://art/fuentes/DejaVuSans.ttf") as Font]
	var letra := FontVariation.new()
	letra.base_font = ThemeDB.fallback_font
	letra.fallbacks = respaldos
	t.default_font = letra
	t.set_stylebox("panel", "PanelContainer", _caja(FONDO, Color(ORO, 0.45)))
	t.set_color("font_color", "Label", TINTA)
	for estado in ["normal", "hover", "pressed", "disabled", "focus"]:
		var caja := _caja(Color(0.13, 0.155, 0.21, 0.96), Color(ORO, 0.4), 5, 8)
		if estado == "hover":
			caja.bg_color = Color(0.19, 0.225, 0.3, 0.98)
			caja.border_color = ORO
		elif estado == "pressed":
			caja.bg_color = Color(0.25, 0.29, 0.38, 1)
			caja.border_color = ORO
		elif estado == "disabled":
			caja.bg_color = Color(0.1, 0.115, 0.15, 0.8)
			caja.border_color = Color(ORO, 0.15)
		caja.content_margin_left = 14
		caja.content_margin_right = 14
		t.set_stylebox(estado, "Button", caja)
	t.set_color("font_color", "Button", TINTA)
	t.set_color("font_hover_color", "Button", Color.WHITE)
	t.set_color("font_pressed_color", "Button", Color.WHITE)
	t.set_color("font_disabled_color", "Button", Color(TENUE, 0.6))
	return t


# Un botón principal: dorado, con la tinta oscura.
func _dorar(b: Button) -> void:
	for estado in ["normal", "hover", "pressed", "focus"]:
		var caja := _caja(ORO if estado == "normal" else Color("ecca84"), Color("f4dfae"), 5, 8)
		caja.content_margin_left = 16
		caja.content_margin_right = 16
		b.add_theme_stylebox_override(estado, caja)
	for c in ["font_color", "font_hover_color", "font_pressed_color"]:
		b.add_theme_color_override(c, Color("1a1d27"))


func _boton(texto: String, nombre: String = "", principal: bool = false) -> Button:
	var b := Button.new()
	b.text = texto
	b.focus_mode = Control.FOCUS_NONE
	if principal:
		_dorar(b)
	if nombre != "":
		b.pressed.connect(func(): pedido.emit(nombre))
	return b


func _texto(texto: String = "", tam: int = 15, color: Color = TINTA, ancho: float = 0.0) -> Label:
	var l := Label.new()
	l.text = texto
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", color)
	if ancho > 0:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = ancho
	return l


# Cuelga un panel de la pantalla, pegado a un borde o centrado y con sus márgenes. Va
# dentro de un contenedor para que se achique solo cuando cambia lo que muestra.
func _colgar(nodo: Control, h: int, v: int, izq: int = 0, arr: int = 0, der: int = 0, aba: int = 0) -> void:
	var m := MarginContainer.new()
	m.set_anchors_preset(Control.PRESET_FULL_RECT)
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_theme_constant_override("margin_left", izq)
	m.add_theme_constant_override("margin_top", arr)
	m.add_theme_constant_override("margin_right", der)
	m.add_theme_constant_override("margin_bottom", aba)
	_raiz.add_child(m)
	nodo.size_flags_horizontal = h
	nodo.size_flags_vertical = v
	m.add_child(nodo)


func _columna(sep: int = 6) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", sep)
	return v


func _fila(sep: int = 8) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", sep)
	return h


func _armar_barra() -> void:
	var p := PanelContainer.new()
	_colgar(p, Control.SIZE_FILL, Control.SIZE_SHRINK_BEGIN, 10, 8, 10, 0)
	var f := _fila(14)
	p.add_child(f)
	f.add_child(_texto("LASTRE", 17, ORO))
	f.add_child(_texto("Capítulo 1 · La Poda", 14, TENUE))
	var hueco := Control.new()
	hueco.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	f.add_child(hueco)
	_chip_turno = _texto("Turno 1", 15)
	_chip_suelo = _texto("Suelo 16", 15)
	_chip_suelo.mouse_filter = Control.MOUSE_FILTER_STOP
	_chip_vecinos = _texto("Vecinos 0/6", 15)
	for c in [_chip_turno, _chip_suelo, _chip_vecinos]:
		f.add_child(c)
	var hueco2 := Control.new()
	hueco2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	f.add_child(hueco2)
	_btn_peligro = _boton("Zona de peligro", "danger")
	_btn_peligro.toggle_mode = true
	f.add_child(_btn_peligro)
	f.add_child(_boton("⟲", "rot_left"))
	f.add_child(_boton("⟳", "rot_right"))
	f.add_child(_boton("−", "zoom_out"))
	f.add_child(_boton("+", "zoom_in"))
	_btn_velocidad = _boton("Velocidad ×1", "speed")
	f.add_child(_btn_velocidad)
	f.add_child(_boton("Ayuda", "help"))
	f.add_child(_boton("Reiniciar", "restart"))


func _armar_izquierda() -> void:
	# el objetivo
	var p := PanelContainer.new()
	_colgar(p, Control.SIZE_SHRINK_BEGIN, Control.SIZE_SHRINK_BEGIN, 10, 66, 0, 0)
	var v := _columna(3)
	p.add_child(v)
	v.add_child(_texto("OBJETIVO", 12, ORO))
	_meta_cayo = _texto("Cayo escapa", 14)
	_meta_lena = _texto("Lena escapa", 14)
	_meta_vecinos = _texto("", 14)
	_meta_pie = _texto("", 12, TENUE)
	for l in [_meta_cayo, _meta_lena, _meta_vecinos, _meta_pie]:
		v.add_child(l)

	# el registro de lo que va pasando
	_registro = PanelContainer.new()
	_colgar(_registro, Control.SIZE_SHRINK_BEGIN, Control.SIZE_SHRINK_END, 10, 0, 0, 10)
	_registro.custom_minimum_size = Vector2(270, 0)
	_registro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_registro.self_modulate = Color(1, 1, 1, 0.8)
	_registro.visible = false
	_lista = _columna(1)
	_registro.add_child(_lista)


func _armar_derecha() -> void:
	var col := _columna(8)
	col.custom_minimum_size.x = 300
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_colgar(col, Control.SIZE_SHRINK_END, Control.SIZE_FILL, 0, 66, 10, 10)

	var p := PanelContainer.new()
	col.add_child(p)
	var caja := _columna(6)
	p.add_child(caja)
	_ficha_vacia = _texto("Pasá el cursor por una figura para ver su ficha.", 14, TENUE, 270)
	caja.add_child(_ficha_vacia)
	_ficha = _columna(6)
	_ficha.visible = false
	caja.add_child(_ficha)

	_retrato = TextureRect.new()
	_retrato.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_retrato.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_retrato.custom_minimum_size = Vector2(278, 300)
	_ficha.add_child(_retrato)
	_nombre = _texto("", 22)
	_ficha.add_child(_nombre)
	_clase = _texto("", 13, TENUE)
	_ficha.add_child(_clase)
	var pv := _fila(8)
	_ficha.add_child(pv)
	pv.add_child(_texto("PV", 13, TENUE))
	_pv_barra = ProgressBar.new()
	_pv_barra.show_percentage = false
	_pv_barra.custom_minimum_size = Vector2(0, 12)
	_pv_barra.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pv_barra.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_pv_barra.add_theme_stylebox_override("background", _caja(Color("3b3f52"), Color.TRANSPARENT, 3, 0, 0))
	_pv_barra.add_theme_stylebox_override("fill", _caja(VERDE, Color.TRANSPARENT, 3, 0, 0))
	pv.add_child(_pv_barra)
	_pv = _texto("", 14)
	pv.add_child(_pv)
	_stats = GridContainer.new()
	_stats.columns = 5
	_stats.add_theme_constant_override("h_separation", 6)
	_ficha.add_child(_stats)
	_arma = _texto("", 13, TINTA, 270)
	_ficha.add_child(_arma)
	_marcas = _texto("", 13, AMBAR, 270)
	_ficha.add_child(_marcas)
	_nota = _texto("", 13, TENUE, 270)
	_ficha.add_child(_nota)

	var hueco := Control.new()
	hueco.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hueco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(hueco)
	var botones := _fila(8)
	botones.alignment = BoxContainer.ALIGNMENT_END
	col.add_child(botones)
	_btn_sig = _boton("Siguiente", "next")
	botones.add_child(_btn_sig)
	_btn_fin = _boton("Fin del turno", "end", true)
	botones.add_child(_btn_fin)


func _armar_menu() -> void:
	_menu = PanelContainer.new()
	_menu.visible = false
	_raiz.add_child(_menu)
	_menu_caja = _columna(5)
	_menu.add_child(_menu_caja)


func _armar_pronostico() -> void:
	_pron = PanelContainer.new()
	_pron.visible = false
	_colgar(_pron, Control.SIZE_SHRINK_CENTER, Control.SIZE_SHRINK_END, 0, 0, 0, 24)
	var v := _columna(8)
	_pron.add_child(v)
	var f := _fila(28)
	v.add_child(f)
	_pron_a = _columna(2)
	_pron_a.custom_minimum_size.x = 170
	_pron_d = _columna(2)
	_pron_d.custom_minimum_size.x = 170
	f.add_child(_pron_a)
	f.add_child(_texto("contra", 13, TENUE))
	f.add_child(_pron_d)
	_pron_nota = _texto("", 13, AMBAR, 400)
	v.add_child(_pron_nota)
	var b := _fila(8)
	b.alignment = BoxContainer.ALIGNMENT_END
	v.add_child(b)
	var volver := _boton("Volver")
	volver.pressed.connect(func(): if _al_volver.is_valid(): _al_volver.call())
	b.add_child(volver)
	var ok := _boton("Atacar", "", true)
	ok.pressed.connect(confirmar_pronostico)
	b.add_child(ok)


func _armar_avisos() -> void:
	_aviso = PanelContainer.new()
	_aviso.visible = false
	_aviso.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_colgar(_aviso, Control.SIZE_SHRINK_CENTER, Control.SIZE_SHRINK_BEGIN, 0, 66, 0, 0)
	_aviso_txt = _texto("", 14)
	_aviso.add_child(_aviso_txt)

	_cartel = PanelContainer.new()
	_cartel.visible = false
	_cartel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_colgar(_cartel, Control.SIZE_SHRINK_CENTER, Control.SIZE_SHRINK_CENTER)
	var v := _columna(2)
	_cartel.add_child(v)
	_cartel_txt = _texto("", 40)
	_cartel_txt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_cartel_txt.custom_minimum_size.x = 460
	v.add_child(_cartel_txt)
	_cartel_sub = _texto("", 15, TENUE)
	_cartel_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_cartel_sub)


func _armar_dialogo() -> void:
	_dlg = PanelContainer.new()
	_dlg.visible = false
	_colgar(_dlg, Control.SIZE_SHRINK_CENTER, Control.SIZE_SHRINK_END, 0, 0, 0, 20)
	_dlg.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			avanzar())
	var f := _fila(16)
	_dlg.add_child(f)
	_dlg_retrato = TextureRect.new()
	_dlg_retrato.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_dlg_retrato.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_dlg_retrato.custom_minimum_size = Vector2(150, 190)
	_dlg_retrato.mouse_filter = Control.MOUSE_FILTER_IGNORE
	f.add_child(_dlg_retrato)
	var v := _columna(6)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	f.add_child(v)
	_dlg_nombre = _texto("", 19, ORO)
	v.add_child(_dlg_nombre)
	_dlg_txt = _texto("", 17, TINTA, 600)
	_dlg_txt.custom_minimum_size.y = 96
	_dlg_txt.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(_dlg_txt)
	var b := _fila(8)
	b.alignment = BoxContainer.ALIGNMENT_END
	v.add_child(b)
	_dlg_saltar = _boton("Saltar")
	_dlg_saltar.pressed.connect(saltar)
	b.add_child(_dlg_saltar)
	var sig := _boton("Siguiente", "", true)
	sig.pressed.connect(avanzar)
	b.add_child(sig)


# Una pantalla que tapa todo: velo oscuro y un panel centrado. Devuelve [raíz, columna].
func _pantalla(ancho: float, velo: float = 0.62) -> Array:
	var raiz := ColorRect.new()
	raiz.color = Color(0.03, 0.04, 0.06, velo)
	raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	raiz.visible = false
	_raiz.add_child(raiz)
	var centro := CenterContainer.new()
	centro.set_anchors_preset(Control.PRESET_FULL_RECT)
	raiz.add_child(centro)
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _caja(Color(0.066, 0.08, 0.115, 0.97), Color(ORO, 0.6), 8, 26))
	centro.add_child(p)
	var v := _columna(12)
	v.custom_minimum_size.x = ancho
	p.add_child(v)
	return [raiz, v]


func _armar_pregunta() -> void:
	var r := _pantalla(420, 0.45)
	_preg = r[0]
	_preg_txt = _texto("", 16, TINTA, 420)
	r[1].add_child(_preg_txt)
	var b := _fila(8)
	b.alignment = BoxContainer.ALIGNMENT_END
	r[1].add_child(b)
	_preg_no = _boton("No")
	_preg_no.pressed.connect(func(): _respuesta = false)
	b.add_child(_preg_no)
	_preg_si = _boton("Sí", "", true)
	_preg_si.pressed.connect(func(): _respuesta = true)
	b.add_child(_preg_si)


func _armar_fin() -> void:
	var r := _pantalla(460)
	_fin = r[0]
	var v: VBoxContainer = r[1]
	_fin_antetitulo = _texto("", 13, ORO)
	v.add_child(_fin_antetitulo)
	_fin_titulo = _texto("", 44)
	v.add_child(_fin_titulo)
	_fin_txt = _texto("", 16, TINTA, 460)
	v.add_child(_fin_txt)
	_fin_stats = GridContainer.new()
	_fin_stats.columns = 4
	_fin_stats.add_theme_constant_override("h_separation", 22)
	v.add_child(_fin_stats)
	_fin_eleccion = _texto("", 14, AMBAR, 460)
	v.add_child(_fin_eleccion)
	_fin_otra = _boton("Jugar de nuevo", "again", true)
	_fin_otra.size_flags_horizontal = Control.SIZE_SHRINK_END
	v.add_child(_fin_otra)


func _armar_ayuda() -> void:
	var r := _pantalla(560)
	_ayuda = r[0]
	var v: VBoxContainer = r[1]
	v.add_child(_texto("Cómo se juega", 26, ORO))
	_ayuda_txt = _texto("", 15, TINTA, 560)
	v.add_child(_ayuda_txt)
	var cerrar := _boton("Entendido", "", true)
	cerrar.size_flags_horizontal = Control.SIZE_SHRINK_END
	cerrar.pressed.connect(func(): _ayuda.visible = false)
	v.add_child(cerrar)


func _armar_titulo() -> void:
	var r := _pantalla(420, 0.35)
	_titulo = r[0]
	var v: VBoxContainer = r[1]
	v.add_child(_texto("Capítulo 1", 14, ORO))
	v.add_child(_texto("LASTRE", 64))
	v.add_child(_texto("La Poda", 24, TENUE))
	v.add_child(_texto("El Consejo está soltando la celda de los Aljibes con su gente adentro. Sacá a Cayo, a Lena y a los vecinos antes de que el suelo se termine.", 15, TINTA, 420))
	var b := _fila(8)
	v.add_child(b)
	b.add_child(_boton("Empezar", "start", true))
	_btn_continuar = _boton("Continuar", "continue")
	b.add_child(_btn_continuar)
	b.add_child(_boton("Cómo se juega", "howto"))


# ---------- retratos ----------

# El retrato de un personaje: la lámina de origami de quien la tenga, o el busto de su miniatura.
func retrato(look: String) -> Texture2D:
	if not _retratos.has(look):
		var ruta := "res://art/retratos/%s.webp" % look
		_retratos[look] = load(ruta) if ResourceLoader.exists(ruta) else load("res://art/retratos/civilA.webp")
	return _retratos[look]


# ---------- barra y objetivo ----------

static func _plural(n: int, uno: String, varios: String) -> String:
	return "%d %s" % [n, uno if n == 1 else varios]


func sync(s: Dictionary) -> void:
	state = s
	_chip_turno.text = "Turno %d" % s.turn
	var left: int = Game.turns_left(s)
	_chip_suelo.text = "Suelo %d" % left
	_chip_suelo.tooltip_text = "La celda entera cae en %d turno%s" % [left, "" if left == 1 else "s"]
	_chip_suelo.add_theme_color_override("font_color", ROJO if left <= 4 else TINTA)
	_chip_vecinos.text = "Vecinos %d/%d" % [s.escapedNpc, s.npcNeeded]
	_chip_vecinos.add_theme_color_override("font_color", VERDE if s.escapedNpc >= s.npcNeeded else TINTA)

	var cayo = Game.unit_by_id(s, "cayo")
	var lena = Game.unit_by_id(s, "lena")
	_meta_cayo.visible = cayo != null
	_meta_lena.visible = lena != null
	if cayo != null:
		_marcar(_meta_cayo, cayo, "Cayo escapa")
	if lena != null:
		_marcar(_meta_lena, lena, "Lena escapa")
	var hecho: bool = s.escapedNpc >= s.npcNeeded
	_meta_vecinos.text = "%s %s (%d/%d)" % ["✔" if hecho else "·", _plural(s.npcNeeded, "vecino escapa", "vecinos escapan"), s.escapedNpc, s.npcNeeded]
	_meta_vecinos.add_theme_color_override("font_color", VERDE if hecho else TINTA)
	var en_pie := 0
	for u in s.units:
		if u.team == "ally" and Game.on_map(u):
			en_pie += 1
	_meta_pie.text = "Vecinos en el mapa: %d · perdidos: %d" % [en_pie, s.lostNpc]
	if shown != null:
		show_unit(s, shown)


func _marcar(l: Label, u: Dictionary, texto: String) -> void:
	l.text = ("✔ " if u.escaped else ("✘ " if not u.alive else "· ")) + texto
	l.add_theme_color_override("font_color", VERDE if u.escaped else (ROJO if not u.alive else TINTA))


func set_danger(on: bool) -> void:
	_btn_peligro.set_pressed_no_signal(on)


func set_speed(n: float) -> void:
	speed = n
	_btn_velocidad.text = "Velocidad ×%d" % int(n)


func set_end_turn(enabled: bool, pending: int) -> void:
	_btn_fin.disabled = not enabled
	_btn_sig.disabled = not enabled or pending == 0
	if not enabled:
		disarm_end()


func arm_end(pending: int) -> void:
	_btn_fin.text = "¿Seguro? Queda 1" if pending == 1 else "¿Seguro? Quedan %d" % pending
	_arm_hasta = Time.get_ticks_msec() + 3000.0


func disarm_end() -> void:
	_arm_hasta = 0.0
	_btn_fin.text = "Fin del turno"


func end_armed() -> bool:
	return _arm_hasta > 0


func _process(_delta: float) -> void:
	if _arm_hasta > 0 and Time.get_ticks_msec() > _arm_hasta:
		disarm_end()


# ---------- ficha de unidad ----------

func show_unit(s: Dictionary, u) -> void:
	shown = u
	_ficha_vacia.visible = u == null
	_ficha.visible = u != null
	if u == null:
		return
	var cls: Dictionary = Game.class_of(u)
	var w = Game.weapon_of(u)
	_retrato.texture = retrato(u.look)
	_nombre.text = u.name
	_nombre.add_theme_color_override("font_color", TEAM_COLOR[u.team])
	_clase.text = TEAM_LABEL[u.team] if cls.name == u.name else "%s · %s" % [cls.name, TEAM_LABEL[u.team]]
	var r: float = float(u.hp) / u.maxhp
	_pv_barra.value = r * 100
	_pv_barra.add_theme_stylebox_override("fill", _caja(VERDE if r > 0.5 else (AMBAR if r > 0.25 else ROJO), Color.TRANSPARENT, 3, 0, 0))
	_pv.text = "%d/%d" % [u.hp, u.maxhp]
	for c in _stats.get_children():
		c.queue_free()
	for par in [["Fue", u.str], ["Hab", u.skl], ["Vel", u.spd], ["Def", u.def - (2 if u.noShield else 0)], ["Mov", u.mov]]:
		_stats.add_child(_dato(par[0], str(par[1]), 50))
	if w != null:
		var alcance: String = "alcance %d" % w.min if w.min == w.max else "alcance %d–%d" % [w.min, w.max]
		_arma.text = "%s · %s · poder %d · %s" % [w.name, w.type, w.mt, alcance]
	else:
		_arma.text = "Sin arma"
	var marcas := []
	if not u.alive:
		marcas.append("Caído")
	elif u.escaped:
		marcas.append("A salvo")
	if u.stun > 0:
		marcas.append("En el suelo (%d)" % u.stun)
	if u.noShield:
		marcas.append("Sin escudo")
	if u.wet and w != null and w.type == "arco":
		marcas.append("Cuerda mojada")
	_marcas.text = " · ".join(marcas)
	_marcas.visible = not marcas.is_empty()
	_nota.text = cls.get("note", "")


# Un dato con su rótulo arriba, para las grillas de números.
func _dato(rotulo: String, valor: String, ancho: float) -> VBoxContainer:
	var v := _columna(0)
	v.custom_minimum_size.x = ancho
	v.add_child(_texto(rotulo, 12, TENUE))
	v.add_child(_texto(valor, 18))
	return v


# ---------- menú de acciones ----------

func show_menu(items: Array, on_pick: Callable) -> void:
	for c in _menu_caja.get_children():
		c.queue_free()
	_menu_items = []
	_al_elegir = on_pick
	for it in items:
		var b := _boton(it.label, "", it.get("primary", false))
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size.x = 190
		var id: String = it.id
		b.pressed.connect(func(): elegir_menu(id))
		_menu_caja.add_child(b)
		_menu_items.append({"id": id, "boton": b, "texto": it.label})
	_menu_i = 0
	_marcar_menu()
	_menu.visible = true
	_menu.reset_size()


func hide_menu() -> void:
	_menu.visible = false


func menu_open() -> bool:
	return _menu.visible


func _marcar_menu() -> void:
	for i in _menu_items.size():
		_menu_items[i].boton.text = ("▸ " if i == _menu_i else "   ") + _menu_items[i].texto


# con el menú abierto, las flechas eligen la opción
func mover_menu(paso: int) -> void:
	if _menu_items.is_empty():
		return
	_menu_i = posmod(_menu_i + paso, _menu_items.size())
	_marcar_menu()


func elegir_menu(id = null) -> void:
	if not _menu.visible or _menu_items.is_empty():
		return
	var cual: String = _menu_items[_menu_i].id if id == null else id
	if _al_elegir.is_valid():
		_al_elegir.call(cual)


# Coloca el menú al lado de la casilla.
func place_menu(cx: float, cy: float, tile: float) -> void:
	if not _menu.visible:
		return
	var tam := _raiz.size
	var m := _menu.size
	var x := cx + tile * 0.7
	if x + m.x > tam.x - 320:
		x = cx - tile * 0.7 - m.x
	_menu.position = Vector2(maxf(8, x), clampf(cy - m.y / 2 + tile / 2, 64, tam.y - m.y - 8))


# ---------- pronóstico ----------

func show_forecast(a: Dictionary, d: Dictionary, f: Dictionary, note: String, on_ok: Callable, on_back: Callable) -> void:
	_lado(_pron_a, a, f.out, f.back)
	_lado(_pron_d, d, f.back, f.out)
	_pron_nota.text = note
	_pron_nota.visible = note != ""
	_al_ok = on_ok
	_al_volver = on_back
	_pron.visible = true


func _lado(caja: VBoxContainer, u: Dictionary, st, otro) -> void:
	for c in caja.get_children():
		c.queue_free()
	caja.add_child(_texto(u.name, 19, TEAM_COLOR[u.team]))
	var total: int = mini(u.hp, otro.dmg * otro.times) if otro != null else 0
	caja.add_child(_renglon("PV", "%d → %d" % [u.hp, u.hp - total] if total > 0 else str(u.hp), TINTA))
	if st != null:
		caja.add_child(_renglon("Daño", "%d%s" % [st.dmg, " ×2" if st.times == 2 else ""], VERDE if st.tri > 0 else (ROJO if st.tri < 0 else TINTA)))
		caja.add_child(_renglon("Acierto", "%d%%" % st.hit, TINTA))
	else:
		caja.add_child(_renglon("Daño", "—", TENUE))
		caja.add_child(_renglon("Acierto", "—", TENUE))


func _renglon(k: String, v: String, color: Color) -> HBoxContainer:
	var f := _fila(10)
	var a := _texto(k, 14, TENUE)
	a.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	f.add_child(a)
	f.add_child(_texto(v, 16, color))
	return f


func hide_forecast() -> void:
	_pron.visible = false


func forecast_open() -> bool:
	return _pron.visible


func confirmar_pronostico() -> void:
	if _pron.visible and _al_ok.is_valid():
		_al_ok.call()


# ---------- avisos ----------

func toast(text: String) -> void:
	_aviso_txt.text = text
	_aviso.visible = text != ""


# Cartel de fase: se muestra un momento y se va. Se puede esperar con await.
func banner(text: String, team: String, sub: String = "") -> void:
	var color: Color = BANNER_COLOR.get(team, ORO)
	_cartel_txt.text = text
	_cartel_txt.add_theme_color_override("font_color", color)
	_cartel_sub.text = sub
	_cartel_sub.visible = sub != ""
	_cartel.add_theme_stylebox_override("panel", _caja(Color(0.05, 0.06, 0.09, 0.9), Color(color, 0.8), 8, 22, 2))
	_cartel.visible = true
	var ms := (500.0 if reduced else 900.0) / speed
	_cartel.modulate.a = 0.0
	var t := create_tween()
	t.tween_property(_cartel, "modulate:a", 1.0, ms * 0.00018)
	t.tween_interval(ms * 0.00064)
	t.tween_property(_cartel, "modulate:a", 0.0, ms * 0.00018)
	await t.finished
	_cartel.visible = false


func anotar(text: String, team: String = "") -> void:
	var l := _texto(text, 13, TEAM_COLOR.get(team, TINTA))
	_lista.add_child(l)
	_registro.visible = true
	while _lista.get_child_count() > 9:
		var viejo := _lista.get_child(0)
		_lista.remove_child(viejo)
		viejo.queue_free()


func clear_log() -> void:
	_registro.visible = false
	for c in _lista.get_children():
		c.queue_free()


# ---------- diálogos ----------

func avanzar() -> void:
	_avanza = true


func saltar() -> void:
	_salta = true


# Muestra las líneas una por una. focus(line, u) mueve la cámara antes de cada una.
func say(s: Dictionary, lines: Array, focus: Callable) -> void:
	_salta = false
	_dlg_saltar.visible = lines.size() >= 2
	_dlg.visible = true
	for line in lines:
		if _salta:
			break
		var u = Game.unit_by_id(s, line.who) if line.has("who") else null
		_dlg_nombre.text = u.name if u != null else ""
		_dlg_nombre.visible = u != null
		_dlg_retrato.texture = retrato(u.look) if u != null else null
		_dlg_retrato.visible = u != null
		_dlg_txt.text = line.text
		_dlg_txt.visible_characters = 0
		if focus.is_valid():
			await focus.call(line, u)
		if _salta:
			break
		_avanza = false
		var total: int = line.text.length()
		var t0 := Time.get_ticks_msec()
		while not reduced and not _avanza and not _salta and _dlg_txt.visible_characters < total:
			_dlg_txt.visible_characters = mini(total, int((Time.get_ticks_msec() - t0) / 22.0) * 2)
			await get_tree().process_frame
		_dlg_txt.visible_characters = -1
		_avanza = false
		while not _avanza and not _salta:
			await get_tree().process_frame
	_avanza = false
	_dlg.visible = false


func talking() -> bool:
	return _dlg.visible


func ask(text: String, yes: String, no: String) -> bool:
	_preg_txt.text = text
	_preg_si.text = yes
	_preg_no.text = no
	_respuesta = null
	_preg.visible = true
	while _respuesta == null:
		await get_tree().process_frame
	_preg.visible = false
	return _respuesta


func asking() -> bool:
	return _preg.visible


func responder(si: bool) -> void:
	if _preg.visible:
		_respuesta = si


# ---------- pantallas ----------

func show_title(show: bool, can_continue: bool = false) -> void:
	_titulo.visible = show
	_btn_continuar.visible = can_continue


func show_help() -> void:
	var filas := "se sueltan las filas del fondo"
	var vecinos := "los vecinos"
	if not state.is_empty():
		filas = "se suelta la fila del fondo" if state.fallPerTurn == 1 else "se sueltan las %d filas del fondo" % state.fallPerTurn
		vecinos = _plural(state.npcNeeded, "vecino", "vecinos")
	_ayuda_txt.text = "\n".join([
		"Ganás si escapan Cayo, Lena y al menos %s. Al final de cada turno %s, con quien esté parado encima." % [vecinos, filas],
		"",
		"• Hacé clic en una figura de ficha azul para elegirla, en una casilla azul para moverla y después elegí la acción.",
		"• Los vecinos (ficha verde) y la Guardia (ficha roja) se mueven solos.",
		"• Urraca abre las puertas del callejón; Pía cura a quien tenga al lado; Lena puede tirar de la palanca del acueducto o cruzar sola a la celda vecina.",
		"• Los lanceros juntos forman un muro de escudos: de frente casi no se los daña. Por la espalda, o en el suelo, sí.",
		"",
		"Teclado: flechas o WASD mueven el cursor, Enter confirma, Esc cancela, Tab pasa a la siguiente figura, Q y E giran la cámara, + y − acercan y alejan. Con el ratón: arrastrar mueve la cámara, la rueda acerca, el botón derecho cancela."
	])
	_ayuda.visible = true


func help_open() -> bool:
	return _ayuda.visible


func close_help() -> void:
	_ayuda.visible = false


func modal_open() -> bool:
	return _ayuda.visible or _preg.visible or _fin.visible or _titulo.visible


func show_end(s: Dictionary) -> void:
	var win: bool = s.result == "victory"
	_fin_antetitulo.text = "Capítulo 1 · La Poda"
	_fin_titulo.text = "A salvo" if win else "Derrota"
	_fin_titulo.add_theme_color_override("font_color", VERDE if win else ROJO)
	var razones := {
		"cayo": "Cayo cayó, y sin él la columna se deshizo antes de llegar a la puerta.",
		"lena": "Lena se fue al vacío con la celda.",
		"npc": "Ya no quedan %s para cruzar la puerta." % _plural(s.npcNeeded, "vecino", "vecinos")
	}
	var a_salvo: int = s.escapedNpc
	if win:
		_fin_txt.text = "La celda de los Aljibes se desprende del Panal, pero %s la puerta con Cayo." % _plural(a_salvo, "vecino cruzó", "vecinos cruzaron")
	else:
		_fin_txt.text = razones.get(s.reason, "La celda cayó.")
	var caidos := 0
	for u in s.units:
		if u.team == "enemy" and not u.alive:
			caidos += 1
	for c in _fin_stats.get_children():
		c.queue_free()
	for par in [["Turno", s.turn], ["Vecinos a salvo", a_salvo], ["Vecinos perdidos", s.lostNpc], ["Guardias caídos", caidos]]:
		_fin_stats.add_child(_dato(par[0], str(par[1]), 80))
	var consejos := {
		"cayo": "Cayo no tiene que ir al frente: la milicia puede romper la línea por la espalda si Urraca le abre la puerta del fondo.",
		"lena": "La pasarela también se desprende. Lena tiene que estar arriba antes de que el fondo la alcance.",
		"npc": "Los civiles siguen a Cayo: si él espera lejos de los arcos y de las lanzas, ellos también."
	}
	if not win:
		_fin_eleccion.text = consejos.get(s.reason, "")
	elif s.flags.get("lenaHelped", false):
		_fin_eleccion.text = "Lena abrió el acueducto. En el Borde ya corre la voz: una cartógrafa del Consejo eligió a los de abajo."
	else:
		_fin_eleccion.text = "Lena cruzó sola. Nadie abajo supo que alguien miraba desde la pasarela."
	_fin_otra.text = "Jugar de nuevo" if win else "Reintentar"
	_fin.visible = true


func hide_end() -> void:
	_fin.visible = false
