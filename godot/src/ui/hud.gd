extends CanvasLayer
# Todo lo que no es el mapa. Durante la partida no hay nada fijo en pantalla: la ficha de
# una unidad (retrato y números) aparece al tocarla, los menús se abren junto a la casilla
# (el de acciones al mover una pieza, el del mapa al tocar una casilla vacía) y los avisos
# son carteles que se van solos. Además: pronóstico de combate, diálogos, preguntas y las
# pantallas de título, ayuda, objetivo y final. Se arma entero por código, sobre un tema
# propio (ver _tema()), y se acomoda al tamaño de la pantalla (ver _acomodar()).
#
# Los botones no hacen nada por sí mismos: avisan con la señal pedido(nombre) y es
# main.gd quien decide.

const Cable = preload("res://src/ui/cable.gd")
const Data = preload("res://src/data/data.gd")
const Game = preload("res://src/core/game.gd")
const Arma = preload("res://src/ui/arma.gd")
const AvisoLogro = preload("res://src/ui/aviso_logro.gd")
const PlanoLogros = preload("res://src/ui/plano_logros.gd")
const IconoArma = preload("res://src/ui/icono_arma.gd")
const IconoMenu = preload("res://src/ui/icono_menu.gd")
const Insignia = preload("res://src/ui/insignia.gd")
const FichaHex = preload("res://src/ui/ficha_hex.gd")
const Riel = preload("res://src/ui/riel.gd")
const Marcador = preload("res://src/ui/marcador.gd")
const Cruz = preload("res://src/core/cruz.gd")
const PlanoCruz = preload("res://src/ui/plano_cruz.gd")
const Tema = preload("res://src/ui/tema.gd")
const Detalle = preload("res://src/ui/detalle.gd")
const Mando = preload("res://src/mando.gd")
const DibujoMando = preload("res://src/ui/dibujo_mando.gd")

signal pedido(nombre: String)
signal toco_la_sala(r: int)                 # en el plano de la nave (ver plano_cruz.gd)

var al_apuntar := Callable()              # (id): la ficha del menú que queda resaltada, por si el tablero tiene algo que mostrar

const TEAM_COLOR := {"player": Color("7ea6f0"), "ally": Color("7fd09c"), "enemy": Color("ef8676"), "rival": Color("f0b75a")}
const BANNER_COLOR := {"player": Color("7ea6f0"), "ally": Color("7fd09c"), "enemy": Color("ef8676"), "rival": Color("f0b75a"), "floor": Color("e0b050")}

const TINTA := Color("ece8df")
const TENUE := Color("9aa2b0")
const ORO := Color("d9b46a")                # solo para acentos
const FONDO := Color(0.047, 0.058, 0.086, 0.9)
const FILO := Color(1, 1, 1, 0.16)
const VERDE := Color("7ed492")
const AMBAR := Color("ecc65a")
const ROJO := Color("e8604f")

const MARGEN := 8                           # de los paneles al borde de la pantalla
const PUNTA := 7.0                          # la punta con que la mini ficha señala a su unidad
const RENGLON := 40.0                       # alto de una entrada de menú: que se pueda tocar con el dedo

var speed := 1.0
var reduced := false
var shown = null                            # la unidad de la mini ficha; null si no hay ninguna
var stats_open := false                     # la mini ficha, con los cinco números desplegados
var sonar := Callable()                     # (nombre, dB, tono): quien hace sonar los efectos
var cede := Callable()                      # (punto de la pantalla) -> bool: ese toque sobre la ficha es para el mapa
var state: Dictionary = {}

var _retratos := {}
var _fuente: Font
var _fuente_fuerte: Font                    # la misma letra con más cuerpo: el rótulo de la ficha elegida
var _raiz: Control
var _pantallas: Array = []                  # las que tapan todo: { v, ancho }
var _apariciones := {}

var _ficha: PanelContainer
var _ficha_margen: MarginContainer
var _ficha_capa: Control                    # donde se dibuja la punta, por encima de la ficha
var _ficha_lugar := Rect2()                 # lo que ocupa la ficha en la pantalla
var _ficha_punta: Array = []                # [x, y, hacia abajo] de la punta; vacío si no va
var _ficha_apretada := false
var _ficha_desde := Vector2.ZERO            # dónde se apretó
var _punta_velo := 1.0                      # la transparencia con que se dibujó la punta
var _marco: PanelContainer
var _retrato: TextureRect
var _nombre: Label
var _pv_barra: ProgressBar
var _pv: Label
var _arma_icono: Control                    # el símbolo del arma, al lado de la vida
var _ficha_ver: Button                      # abre la ficha de detalle
var _detalle: VBoxContainer                 # lo que se despliega: los números y el estado
var _stats: Array = []                      # las etiquetas de Fue, Pre, Vel, Def y Mov
var _marcas: Label
var _nivel: Label                           # «Nv 2», al lado del nombre
var _xp_fila: HBoxContainer                 # la barra de experiencia, bajo la vida
var _xp_barra: ProgressBar
var _xp_txt: Label
var _habs: HFlowContainer                   # las insignias de sus habilidades, con lo desplegado
var _globo: PanelContainer                  # lo que hace la insignia que se está señalando
var _globo_de := ""

var _exp: PanelContainer                    # la barra que se llena al ganar experiencia
var _exp_retrato: TextureRect
var _exp_nombre: Label
var _exp_nivel: Label
var _exp_gana: Label
var _exp_barra: ProgressBar
var _sube: Control                          # la pantalla de subida de nivel
var _sube_retrato: TextureRect
var _sube_nombre: Label
var _sube_titulo: Label
var _sube_numeros: GridContainer
var _elec: Control                          # la pantalla para elegir habilidad
var _elec_titulo: Label
var _elec_nota: Label
var _elec_caja: GridContainer
var _elec_rollo: ScrollContainer
var _elec_ancho: Dictionary                 # su lugar en _pantallas: con muchas opciones es más ancha
var _elec_opciones: Array = []              # los ids de las dos habilidades
var _elec_salida := ""                      # la que deja todo como está, si hay una (ver no_elegir)
var _elec_i := 0
var _elegida = null

var _menu: PanelContainer
var _menu_margen: MarginContainer
var _menu_cab: HFlowContainer
var _menu_sangria: MarginContainer
var _menu_caja: Container               # el riel con las fichas
var _marcador_margen: MarginContainer
var _logro: AvisoLogro                      # el aviso de un logro, arriba a la derecha; y los que esperan
var _logros_por_avisar: Array = []
var _marcador: Control                  # el objetivo, siempre a la vista arriba a la derecha
var _plano: Control                     # el plano de la nave en cruz, debajo del objetivo (La sacudida)
var rumbo := 0:                         # el lado que se está por elegir en el control, para verlo en el plano
	set(v):
		rumbo = v
		if _plano != null and _plano.visible:
			_plano.plano = _plano_de(state)
			_marcador.filas = _filas_del_marcador(state)
var _marcador_dos: Control              # y debajo, el de quien anda aparte de los demás con el suyo
var _menu_velo: StyleBoxFlat
var claro := false                      # los menús y el marcador en modo claro (ver tema.gd y set_claro)
var _aviso_margen: MarginContainer
var _menu_items: Array = []
var sin_objetivo := false                   # mientras se cuenta algo que el marcador adelantaría
var _menu_i := 0
var _al_elegir: Callable

var _pron: PanelContainer
var _pron_caras: Array = []                 # por lado: { retrato, nombre, pv, golpe, acierto }
var _pron_nota: Label
var _pron_contra: Label                     # «contra», o «cura a»
var _pron_filas := {}                       # por dato: sus tres celdas (un lado, el rótulo, el otro)
var _pron_ok: Button
var _al_ok: Callable
var _al_volver: Callable
var _al_otro: Callable

var _orden: PanelContainer                  # lo que se confirma sin nadie enfrente: manejar el carro, echar la espuma
var _orden_titulo: Label
var _orden_nota: Label
var _orden_ok: Button
var _orden_otro: Button
var _orden_teclas: Label
var _jefe: PanelContainer                   # la vida del perforador mayor, arriba al medio
var _jefe_nombre: Label
var _jefe_estado: Label
var _jefe_barra: ProgressBar
var _jefe_vida: Label
var _suben: Control                         # la pantalla para elegir quiénes suben al carro
var _suben_titulo: Label
var _suben_nota: Label
var _suben_grilla: GridContainer
var _suben_ok: Button
var _suben_mapa: Button                      # «Ver el mapa»: solo donde se ofrece (ver choose_riders)
var al_mapa := false                         # se salió de la elección a mirar el mapa
var _suben_lista: Array = []                # las unidades que se pueden elegir
var _suben_van: Array = []                  # los ids elegidos, en orden
var _suben_cuantos := 0
var _suben_notas := {}
var _suben_ancho := 300.0
var _suben_listo := false
var _suben_boton := "Subir al carro"
var _suben_parejas := false                 # la misma pantalla, para elegir quién va atado con quién
var _suben_fijas := 0                       # cuántas de las primeras parejas no se tocan
var _suben_mano := -1                       # el que se tocó primero, a la espera de con quién cambia

var _aviso: PanelContainer
var _aviso_txt: Label
var _aviso_pasos: VBoxContainer         # y debajo, si explica algo por partes, los pasos con su número (ver carta)
var _aviso_resta := 0.0
var _cartel: PanelContainer
var _cartel_txt: Label
var _cartel_sub: Label
var _cartel_pie: Label                      # «Espacio o un toque para seguir»
var espera_cartel := true                   # los carteles del medio se quedan hasta que el jugador siga
var _cartel_espera := false

var _telon: Control                         # el telón: se habla de retrato a retrato, sin el mapa a la vista
var _telon_caras: Array = []                # los dos retratos grandes, izquierda y derecha
var _telon_quien: Array = ["", ""]          # quién ocupa cada lado
var _telon_lugar: Label

var _det: Control                           # la ficha de detalle de un personaje (detalle.gd)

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
var _meta: Control
var _meta_cayo: Label
var _meta_lena: Label
var _meta_vecinos: Label
var _meta_pie: Label
var _meta_aparte: Label                  # el objetivo de quien anda por su cuenta (ver _filas_de_quien_salio)
var _meta_suelo: Label
var _titulo: Control
var _titulo_nombre: Label
var _titulo_ante: Label
var _titulo_sub: Label
var _titulo_txt: Label
var _titulo_medidas: Dictionary             # su entrada en _pantallas
var _titulo_cols: BoxContainer              # en una pantalla baja, dos columnas: qué se juega y con qué empezar
var _btn_camp := {}                         # id de campaña -> su botón en la pantalla de título
var _fila_caps: HFlowContainer              # los capítulos de la campaña elegida, si tiene más de uno
var _btn_cap: Array = []
var _titulo_nota: Label                     # con qué tripulación arranca el capítulo
var campania := "lastre"
var capitulo := 0
var _btn_empezar: Button
var _btn_continuar: Button
var _ayuda: Control
var _ayuda_rollo: ScrollContainer
var _ayuda_txt: Label
var _logros: Control                        # los logros de la campaña y cómo va cada uno
var _logros_rollo: ScrollContainer
var _logros_caja: VBoxContainer
var vista := 0:                         # qué cara de la nave se está mirando como piso: el plano se dibuja igual
	set(v):
		vista = v
		if _plano != null and _plano.visible: _plano.plano = _plano_de(state)
var _logros_plano: PlanoLogros
var _logros_cab: VBoxContainer
var _logros_botones: HBoxContainer
var _logros_panel: PanelContainer
var _logros_cuenta: Label
var _logros_teclas: Label                    # con qué se recorre, los primeros segundos
var _logros_ayuda: Tween
var _logro_abierto := ""                     # de cuál se está viendo la ficha
var _abriendo_logros := false                # que no suene además el cursor
var _btn_logros: Button
var _elencos: Control                       # los elencos guardados, para elegir con cuál se juega
var _elencos_rollo: ScrollContainer
var _elencos_caja: VBoxContainer
var _btn_elencos: Button
var _fila_elencos: HFlowContainer           # con qué elenco se juega, si hay alguno guardado
var _fin_guarda: Button                     # al terminar un capítulo, guardar el elenco que quedó
var _btn_mando: Button                      # configurar el mando: está solo si hay uno
var _fin_logros: VBoxContainer              # y, al terminar un capítulo, lo que sumó a alguno
var _fin: Control
var _fin_antetitulo: Label
var _fin_titulo: Label
var _fin_txt: Label
var _fin_stats: GridContainer
var _fin_eleccion: Label
var _fin_otra: Button
var _fin_sigue: Button                      # al capítulo que sigue, si lo hay


# ---------- armado ----------

func _ready() -> void:
	layer = 1
	_raiz = Control.new()
	_raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	_raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_raiz.theme = _tema()
	add_child(_raiz)
	# de atrás para adelante
	_armar_marcador()
	_armar_ficha()
	_armar_avisos()
	_armar_menu()
	_armar_pronostico()
	_armar_orden()
	_armar_jefe()
	_det = Detalle.new()
	_raiz.add_child(_det)
	_det.armar(self)
	_armar_telon()
	_armar_dialogo()
	_armar_experiencia()
	_armar_suben()
	_armar_titulo()
	_armar_fin()
	_armar_objetivo()
	_armar_ayuda()
	_armar_logros()
	_armar_elencos()
	_armar_mapeo()
	_armar_pregunta()
	_armar_foco()
	set_campaign("lastre")
	_raiz.resized.connect(_acomodar)
	_acomodar()


static func _caja(color: Color, borde: Color, radio: int = 4, margen: int = 10, ancho_borde: int = 1) -> StyleBoxFlat:
	var c := StyleBoxFlat.new()
	c.bg_color = color
	c.border_color = borde
	c.set_border_width_all(ancho_borde)
	c.set_corner_radius_all(radio)
	c.set_content_margin_all(margen)
	return c


# El tema de la interfaz: paneles oscuros y traslúcidos de filo fino, letra clara y
# botones planos. El dorado queda para los acentos (ver _destacar y _marcar_menu).
func _tema() -> Theme:
	var t := Theme.new()
	t.default_font_size = 15
	# La letra de Godot no trae flechas ni marcas de verificación, y en el navegador no hay
	# letras del sistema a las que recurrir: las pone DejaVu Sans, que viaja con el juego.
	var respaldos: Array[Font] = [load("res://art/fuentes/DejaVuSans.ttf") as Font]
	var letra := FontVariation.new()
	letra.base_font = ThemeDB.fallback_font
	letra.fallbacks = respaldos
	_fuente = letra
	var fuerte := FontVariation.new()
	fuerte.base_font = ThemeDB.fallback_font
	fuerte.fallbacks = respaldos
	fuerte.variation_embolden = 0.6
	_fuente_fuerte = fuerte
	t.default_font = letra
	t.set_stylebox("panel", "PanelContainer", _caja(FONDO, FILO))
	t.set_color("font_color", "Label", TINTA)
	for estado in ["normal", "hover", "pressed", "disabled", "focus"]:
		var caja := _caja(Color(1, 1, 1, 0.06), Color(1, 1, 1, 0.22), 3, 9)
		if estado == "hover":
			caja.bg_color = Color(1, 1, 1, 0.13)
			caja.border_color = Color(1, 1, 1, 0.5)
		elif estado == "pressed":
			caja.bg_color = Color(1, 1, 1, 0.2)
			caja.border_color = Color(1, 1, 1, 0.6)
		elif estado == "disabled":
			caja.bg_color = Color(1, 1, 1, 0.03)
			caja.border_color = Color(1, 1, 1, 0.1)
		caja.content_margin_left = 16
		caja.content_margin_right = 16
		t.set_stylebox(estado, "Button", caja)
	t.set_color("font_color", "Button", TINTA)
	t.set_color("font_hover_color", "Button", Color.WHITE)
	t.set_color("font_pressed_color", "Button", Color.WHITE)
	t.set_color("font_disabled_color", "Button", Color(TENUE, 0.6))
	return t


# El botón principal de un panel: el único con dorado.
func _destacar(b: Button) -> void:
	for estado in ["normal", "hover", "pressed", "focus"]:
		var caja := _caja(Color(ORO, 0.16 if estado == "normal" else 0.3), Color(ORO, 0.85), 3, 9)
		caja.content_margin_left = 18
		caja.content_margin_right = 18
		b.add_theme_stylebox_override(estado, caja)
	b.add_theme_color_override("font_color", Color("f1dcae"))
	for c in ["font_hover_color", "font_pressed_color"]:
		b.add_theme_color_override(c, Color("fff3d6"))


# Le saca a un botón el realce de principal.
func _opacar(b: Button) -> void:
	for estado in ["normal", "hover", "pressed", "focus"]:
		b.remove_theme_stylebox_override(estado)
	for c in ["font_color", "font_hover_color", "font_pressed_color"]:
		b.remove_theme_color_override(c)


func _boton(texto: String, nombre: String = "", principal: bool = false) -> Button:
	var b := Button.new()
	b.text = texto
	b.focus_mode = Control.FOCUS_NONE
	if principal:
		_destacar(b)
	if nombre != "":
		b.pressed.connect(func(): pedido.emit(nombre))
	return b


# Una etiqueta. Con envuelve, el texto se parte en renglones según el ancho que le dé
# quien la contiene.
func _texto(texto: String = "", tam: int = 15, color: Color = TINTA, envuelve: bool = false) -> Label:
	var l := Label.new()
	l.text = texto
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", color)
	if envuelve:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


# Una etiqueta de un solo renglón que se recorta con puntos suspensivos si no entra.
func _texto_corto(tam: int, color: Color = TINTA) -> Label:
	var l := _texto("", tam, color)
	l.clip_text = true
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	return l


# Cuelga un panel de la pantalla, pegado a un borde o centrado y con sus márgenes. Va
# dentro de un contenedor para que se achique solo cuando cambia lo que muestra.
func _colgar(nodo: Control, h: int, v: int, izq: int = 0, arr: int = 0, der: int = 0, aba: int = 0) -> MarginContainer:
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
	return m


func _columna(sep: int = 6) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", sep)
	return v


func _fila(sep: int = 8) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", sep)
	return h


# El marco de un retrato: la imagen lo llena entero, recortada por donde sobre (los bustos
# son cuadrados y las láminas de origami, más altas que anchas).
func _retratera(ancho: float, alto: float) -> TextureRect:
	var r := TextureRect.new()
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	r.custom_minimum_size = Vector2(ancho, alto)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS      # achicado tanto, sin esto el contorno sale dentado
	return r


func _ancho_de(texto: String, tam: int) -> float:
	return _fuente.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x


# Muestra un panel con una entrada corta.
func _aparecer(nodo: CanvasItem) -> void:
	nodo.visible = true
	var vieja = _apariciones.get(nodo)
	if vieja != null and vieja.is_valid():
		vieja.kill()
	if reduced:
		nodo.modulate.a = 1.0
		return
	nodo.modulate.a = 0.0
	var t := create_tween()
	t.tween_property(nodo, "modulate:a", 1.0, 0.12)
	_apariciones[nodo] = t


# La mini ficha de la unidad tocada: flota encima de ella y la sigue. Lleva el retrato, el
# nombre, los PV y el arma, si tiene; al tocarla (o con la tecla I) despliega debajo los
# cinco números. Lo demás (clase, bando, notas) lo da el juego.
func _armar_ficha() -> void:
	_ficha = PanelContainer.new()
	_ficha.visible = false
	# Deja pasar el movimiento del puntero, así el cursor del mapa sigue andando por debajo;
	# los toques se los queda (ver _toque_en_ficha).
	_ficha.mouse_filter = Control.MOUSE_FILTER_PASS
	_ficha.add_theme_stylebox_override("panel", _caja(FONDO, FILO, 5, 7))
	_ficha.gui_input.connect(_toque_en_ficha)
	_ficha_margen = _colgar(_ficha, Control.SIZE_SHRINK_BEGIN, Control.SIZE_SHRINK_BEGIN, MARGEN, MARGEN)
	_ficha_capa = Control.new()
	_ficha_capa.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ficha_capa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ficha_capa.draw.connect(_dibujar_punta)
	_raiz.add_child(_ficha_capa)
	var v := _columna(6)
	_ficha.add_child(v)
	var f := _fila(9)
	v.add_child(f)
	_marco = PanelContainer.new()
	_marco.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	f.add_child(_marco)
	_retrato = _retratera(68, 68)
	_marco.add_child(_retrato)
	var d := _columna(4)
	d.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	d.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	f.add_child(d)
	var cab := _fila(7)
	d.add_child(cab)
	_nombre = _texto("", 18)
	_nombre.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	cab.add_child(_nombre)
	_nivel = _texto("", 12, TENUE)
	_nivel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	cab.add_child(_nivel)
	var aire := Control.new()
	aire.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cab.add_child(aire)
	_ficha_ver = Button.new()
	_ficha_ver.focus_mode = Control.FOCUS_NONE
	_ficha_ver.add_theme_font_size_override("font_size", 11)
	_ficha_ver.add_theme_color_override("font_color", Color("c9cfda"))
	for estado in ["normal", "hover", "pressed"]:
		_ficha_ver.add_theme_stylebox_override(estado, _caja(Color(1, 1, 1, 0.16 if estado != "normal" else 0.07), FILO, 9, 0))
	_ficha_ver.custom_minimum_size = Vector2(44, 20)
	_ficha_ver.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_ficha_ver.pressed.connect(func(): pedido.emit("detail"))
	cab.add_child(_ficha_ver)
	var pv := _fila(8)
	d.add_child(pv)
	_pv_barra = ProgressBar.new()
	_pv_barra.show_percentage = false
	_pv_barra.custom_minimum_size = Vector2(96, 8)
	_pv_barra.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pv_barra.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_pv_barra.add_theme_stylebox_override("background", _caja(Color(1, 1, 1, 0.14), Color.TRANSPARENT, 2, 0, 0))
	_pv_barra.add_theme_stylebox_override("fill", _caja(VERDE, Color.TRANSPARENT, 2, 0, 0))
	pv.add_child(_pv_barra)
	_pv = _texto("", 14)
	pv.add_child(_pv)
	_arma_icono = IconoArma.new(24)
	pv.add_child(_arma_icono)
	_xp_fila = _fila(8)
	d.add_child(_xp_fila)
	_xp_barra = _barra(96, 4, Color("7ea6f0"))
	_xp_fila.add_child(_xp_barra)
	_xp_txt = _texto("", 11, TENUE)
	_xp_fila.add_child(_xp_txt)
	# plegado: los cinco números y, si lo hay, el estado que no se ve en el tablero
	_detalle = _columna(5)
	_detalle.visible = false
	v.add_child(_detalle)
	var raya := ColorRect.new()
	raya.color = FILO
	raya.custom_minimum_size = Vector2(0, 1)
	_detalle.add_child(raya)
	var grilla := _fila(6)
	_detalle.add_child(grilla)
	for rotulo in ["Fue", "Pre", "Vel", "Def", "Mov"]:
		var par := _fila(3)
		par.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		par.alignment = BoxContainer.ALIGNMENT_CENTER
		grilla.add_child(par)
		par.add_child(_texto(rotulo, 11, TENUE))
		var valor := _texto("", 14)
		par.add_child(valor)
		_stats.append(valor)
	_marcas = _texto("", 12, AMBAR)
	_marcas.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_detalle.add_child(_marcas)
	_habs = HFlowContainer.new()
	_habs.add_theme_constant_override("h_separation", 5)
	_habs.add_theme_constant_override("v_separation", 5)
	_detalle.add_child(_habs)
	_ficha.mouse_exited.connect(sin_globo)
	_sin_raton(v)
	_ficha_ver.mouse_filter = Control.MOUSE_FILTER_STOP     # el botón sí atiende su toque


# Una barra fina, sin número encima.
func _barra(ancho: float, alto: float, color: Color) -> ProgressBar:
	var b := ProgressBar.new()
	b.show_percentage = false
	b.custom_minimum_size = Vector2(ancho, alto)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.add_theme_stylebox_override("background", _caja(Color(1, 1, 1, 0.14), Color.TRANSPARENT, 2, 0, 0))
	b.add_theme_stylebox_override("fill", _caja(color, Color.TRANSPARENT, 2, 0, 0))
	return b


# Que nada de adentro de un panel se quede con el puntero: lo atiende el panel.
func _sin_raton(nodo: Node) -> void:
	if nodo is Control:
		(nodo as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	for c in nodo.get_children():
		_sin_raton(c)


# El marcador: el objetivo del mapa y cómo viene, siempre a la vista arriba a la derecha
# (ver marcador.gd). Va detrás de todo lo demás: una ficha o un menú que caigan ahí lo tapan.
func _armar_marcador() -> void:
	var v := _columna(8)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_marcador = Marcador.new()
	_marcador_dos = Marcador.new()
	for m in [_marcador, _marcador_dos]:
		m.visible = false
		m.fuente = _fuente
		m.fuente_fuerte = _fuente_fuerte
		m.size_flags_horizontal = Control.SIZE_SHRINK_END
		v.add_child(m)
	_plano = PlanoCruz.new()                                # las cinco salas, como están ahora (solo en La sacudida)
	_plano.toco.connect(func(r: int): toco_la_sala.emit(r))
	_plano.visible = false
	_plano.fuente = _fuente_fuerte
	_plano.size_flags_horizontal = Control.SIZE_SHRINK_END
	v.add_child(_plano)
	_marcador_margen = _colgar(v, Control.SIZE_SHRINK_END, Control.SIZE_SHRINK_BEGIN, MARGEN, MARGEN, MARGEN, MARGEN)


# Lo que dice el marcador. En la nave: sellar, limpiar, la salida que queda siempre a mano y,
# desde que la avisan, cuánto falta para la racha. En Lastre: quién tiene que salir y cuánto
# aguanta el suelo.
func _filas_del_marcador(s: Dictionary) -> Array:
	var filas := []
	if s.get("kind") == "deshielo":
		return _filas_del_deshielo(s)
	if s.get("kind") == "descanso":
		return _filas_del_descanso(s)
	if s.get("kind") == "cosecha":
		return _filas_de_la_cosecha(s)
	if s.get("kind") == "tunel":
		return _filas_del_tunel(s)
	if s.get("kind") == "casco":
		return _filas_del_casco(s)
	if s.get("kind") == "helada":
		return _filas_de_la_helada(s)
	if s.get("kind") == "sacudida":
		return _filas_de_la_sacudida(s)
	if s.get("kind") == "motin":
		return _filas_del_motin(s)
	if s.has("kind"):
		var abiertas: int = Game.open_breaches(s).size()
		var total: int = s.breaches.size()
		var bichos := 0
		for u in s.units:
			if u.team == "enemy" and Game.on_map(u):
				bichos += 1
		if s.flags.get("mustFlee", false):
			filas.append({"marca": "mal", "texto": "Sin ingenieros: ya nadie sella", "color": ROJO})
			filas.append({"marca": "pend", "texto": "Retirarse por el pasillo"})
		else:
			filas.append({"marca": "hecho" if abiertas == 0 else "pend", "texto": "Sellar las aberturas", "valor": "%d/%d" % [total - abiertas, total], "valor_color": VERDE if abiertas == 0 else TINTA})
			filas.append({"marca": "hecho" if bichos == 0 else "pend", "texto": "Limpiar la sala", "valor": "limpia" if bichos == 0 else ("queda 1" if bichos == 1 else "quedan %d" % bichos), "valor_color": VERDE if bichos == 0 else TINTA})
			filas.append({"icono": "salida", "texto": "o retirarse por el pasillo", "color": Color("b9c1ce")})
		var racha: int = Game.gust_in(s)
		var con_racha: bool = s.flags.get("sawGust", false) and racha >= 0      # de la racha no se habla hasta que la avisan
		if con_racha:
			filas.append({"icono": "viento", "aparte": true, "color": ROJO if racha == 0 else TINTA,
				"texto": "Descompresión al final de este turno" if racha == 0 else "Descompresión en %s" % _plural(racha, "turno", "turnos")})
		var cede: int = Game.widen_in(s)
		if cede >= 1 and cede <= 4:                         # el casco está por ceder: avisa con tiempo
			filas.append({"icono": "peligro", "aparte": not con_racha, "color": AMBAR, "texto": "El casco del fondo cede en %s" % _plural(cede, "turno", "turnos")})
		return filas
	for id in ["cayo", "lena"]:
		var u = Game.unit_by_id(s, id)
		if u != null:
			filas.append({"marca": "hecho" if u.escaped else ("mal" if not u.alive else "pend"), "texto": "%s escapa" % u.name, "color": ROJO if not u.alive else TINTA})
	var hecho: bool = s.escapedNpc >= s.npcNeeded
	filas.append({"marca": "hecho" if hecho else "pend", "texto": "Vecinos a salvo", "valor": "%d/%d" % [s.escapedNpc, s.npcNeeded], "valor_color": VERDE if hecho else TINTA})
	var left: int = Game.turns_left(s)
	filas.append({"icono": "peligro", "aparte": true, "color": ROJO if left <= 4 else TINTA, "texto": "El suelo aguanta %s" % _plural(left, "turno", "turnos")})
	return filas


# La sala de relevo: aguantar el deshielo, cada cápsula con su vida y, al final, limpiar la
# sala. Nada más que el objetivo: los conductos no hace falta soldarlos, así que no se cuentan.
func _filas_del_deshielo(s: Dictionary) -> Array:
	var filas := []
	var falta: int = Game.thaw_in(s)
	var listo: bool = s.flags.get("thawed", false)
	if listo:
		filas.append({"marca": "hecho", "texto": "Deshielo terminado"})
	else:
		filas.append({"marca": "pend", "texto": "Aguantar el deshielo", "valor": "último turno" if falta == 1 else "%d turnos" % falta, "valor_color": AMBAR if falta == 1 else TINTA})
	for u in s.units:
		if not u.has("cosa"):
			continue
		var quien: String = u.wakes.name
		if not u.alive:
			filas.append({"marca": "mal", "texto": "Cápsula de %s" % quien, "valor": "rota", "color": ROJO})
		elif u.escaped:
			var despierto = Game.unit_by_id(s, u.wakes.id)
			var en_pie: bool = despierto != null and despierto.alive
			filas.append({"marca": "hecho" if en_pie else "mal", "texto": "%s despertó" % quien if en_pie else "%s cayó" % quien, "color": TINTA if en_pie else ROJO})
		else:
			var r: float = float(u.hp) / u.maxhp
			filas.append({"marca": "pend", "texto": "Cápsula de %s" % quien, "valor": "%d/%d" % [u.hp, u.maxhp], "valor_color": VERDE if r > 0.5 else (AMBAR if r > 0.25 else ROJO)})
	if listo:
		var bichos := 0
		for u in s.units:
			if u.team == "enemy" and Game.on_map(u):
				bichos += 1
		filas.append({"marca": "hecho" if bichos == 0 else "pend", "texto": "Limpiar la sala", "valor": "limpia" if bichos == 0 else ("queda 1" if bichos == 1 else "quedan %d" % bichos), "valor_color": VERDE if bichos == 0 else TINTA})
	return filas


# Cuánto falta para que reviente el registro del piso; -1 si no va a pasar, o si nadie lo
# avisó todavía: antes de eso no se habla de él.
func _registro_en(s: Dictionary) -> int:
	if not s.flags.get("sawHatch", false) or s.flags.get("thawed", false):
		return -1
	for b in s.breaches:
		if b.get("floor", false):
			return Game.entry_in(s, b)
	return -1


# La cubierta central: lo que cuenta cuando el turno franco termina, y cuánto falta. Nada de
# lo que anda suelto ni de lo que le queda por hacer a la consola: eso está en el tablero.
func _filas_del_descanso(s: Dictionary) -> Array:
	var filas := []
	var total: int = s.get("cajas", []).size()
	var cajas: int = Game.supplies_total(s)
	filas.append({"marca": "hecho" if cajas == total else "pend", "texto": "Llevar suministros al comedor", "valor": "%d/%d" % [cajas, total], "valor_color": VERDE if cajas > 0 else TINTA})
	var abiertas: int = Game.open_doors(s)
	filas.append({"marca": "hecho" if abiertas == 0 else "pend", "texto": "Terminar con las compuertas cerradas", "valor": "todas" if abiertas == 0 else _plural(abiertas, "abierta", "abiertas"), "valor_color": VERDE if abiertas == 0 else AMBAR})
	var quedan: int = Game.rest_left(s)
	filas.append({"icono": "reloj", "aparte": true, "texto": "El turno franco termina", "valor": "este turno" if quedan <= 1 else "en %d turnos" % quedan, "valor_color": _color_de_lo_que_queda(quedan)})
	return filas


func _color_de_lo_que_queda(turnos: int) -> Color:
	return ROJO if turnos <= 1 else (AMBAR if turnos <= 3 else TINTA)


# El segundo objetivo: el de quien se llevó la tarjeta, mientras anda por el pasillo de
# servicio. Registrar es optativo; retirarse a tiempo, no. Vacío si no hay nadie ahí.
func _filas_de_quien_salio(s: Dictionary) -> Array:
	if s.get("kind") != "descanso" or not s.flags.get("llego", false):
		return []
	var it = Game.intruder(s)
	if it == null or not Game.on_map(it):
		return []
	var leidos: int = s.get("pruebas", []).size()
	var hay: int = s.get("terminals", []).size()
	var quedan: int = Game.rest_left(s)
	var filas := [{"marca": "hecho" if leidos == hay else "pend", "texto": "Registrar las terminales", "valor": "%d/%d" % [leidos, hay], "valor_color": VERDE if leidos > 0 else TINTA}]
	filas.append({"marca": "pend", "texto": "%s retirarse antes de que termine el turno" % ("O" if leidos == 0 else "Y"), "valor": "este" if quedan <= 1 else "quedan %d" % quedan, "valor_color": _color_de_lo_que_queda(quedan)})
	if s.flags.get("revocada", false):
		filas.append({"icono": "salida", "color": AMBAR, "texto": "Tarjeta anulada: ya no abre nada más"})
	return filas


# La sala de agricultura: la comida que ya está en la antesala y la que falta traer, los
# canteros que quedan en pie y los infestados. Desde que tiembla, cuánto falta para que
# entre; y con el árbol caído, cuánto queda para que se cierre la compuerta.
func _filas_de_la_cosecha(s: Dictionary) -> Array:
	var filas := []
	var salvada: int = Game.food_of(s)
	var afuera: int = Game.food_out(s)
	filas.append({"icono": "caja", "texto": "Comida a salvo", "valor": str(salvada), "valor_color": VERDE if salvada > 0 else TINTA})
	if afuera > 0:
		filas.append({"icono": "dejar", "color": AMBAR, "texto": "Cajas sin llegar a la antesala", "valor": str(afuera), "valor_color": AMBAR})
	if s.flags.get("arrasada", false):
		var quedan: int = Game.closing_in(s)
		var adentro: int = Game.still_inside(s).size()
		filas.append({"icono": "salida", "aparte": true, "color": ROJO, "texto": "La compuerta se cierra", "valor": "este turno" if quedan <= 1 else "en %d turnos" % quedan, "valor_color": ROJO})
		filas.append({"icono": "peligro", "color": ROJO if adentro > 0 else VERDE, "texto": "Todavía adentro", "valor": str(adentro), "valor_color": ROJO if adentro > 0 else VERDE})
	else:
		var sanos: int = Game.beds_in(s, "sano")
		var mal: int = Game.beds_in(s, "infestado")
		filas.append({"icono": "hoja", "aparte": true, "texto": "Canteros sanos", "valor": str(sanos), "valor_color": TINTA if sanos > 0 else TENUE})
		if mal > 0:
			filas.append({"icono": "llama", "color": AMBAR, "texto": "Canteros infestados", "valor": str(mal), "valor_color": AMBAR})
		if not Game.colossus_tiles(s).is_empty():
			filas.append({"icono": "peligro", "aparte": true, "color": ROJO, "texto": "Cruza la sala al final de este turno"})
	return filas


# La garganta. En el túnel: cuánto le falta al carro y al perforador, y las grietas que hay
# abiertas de las que aguanta el casco. En la sala, la puerta de la bodega y las columnas que
# quedan (la vida del perforador va en su barra). En las dos, la espuma.
func _filas_del_tunel(s: Dictionary) -> Array:
	var filas := []
	var abiertas: int = Game.open_breaches(s).size()
	var tope: int = Game.hull_max(s)
	if s.parte == "tunel":
		var falta: int = Game.cart_left(s)
		filas.append({"icono": "bandera", "texto": "Hasta la sala grande", "valor": "llega este turno" if falta == 0 else _plural(falta, "casilla", "casillas"), "valor_color": VERDE if falta == 0 else TINTA})
		if s.carro.movio:
			filas.append({"marca": "hecho", "texto": "Carro", "valor": "ya avanzó", "valor_color": VERDE})
		else:
			filas.append({"marca": "pend", "texto": "Carro: falta manejarlo", "color": AMBAR})
		var llega: int = Game.prey_in(s)
		if llega > 0:
			filas.append({"icono": "reloj", "aparte": true, "texto": "Llega a la bodega", "valor": "en %s" % _plural(llega, "turno", "turnos"), "valor_color": AMBAR if llega <= 2 else TINTA})
	else:
		var m = Game.unit_by_id(s, "mayor")
		if Game.fell(s):                                    # ya cayó: lo único que importa es lo que queda en pie
			filas.append({"marca": "hecho", "texto": "Perforador mayor", "valor": "muerto", "valor_color": VERDE})
			filas.append({"icono": "peligro", "color": ROJO, "texto": "Limpiar la sala", "valor": "quedan %d" % Game._bichos_en_pie(s) if Game._bichos_en_pie(s) != 1 else "queda 1", "valor_color": ROJO})
			return filas
		if s.has("apertura"):                               # la puerta cedió: o se sale a tiempo, o se lo mata
			var quedan: int = int(s.apertura.quedan)
			var adentro: int = Game.still_in_hall(s).size()
			if Game.opening(s) == "detenida":
				filas.append({"marca": "pend", "texto": "Matar al perforador"})
				filas.append({"icono": "compuerta", "color": ROJO, "texto": "Tira la segunda puerta", "valor": "este turno" if quedan <= 1 else "en %d turnos" % quedan, "valor_color": ROJO})
			else:
				filas.append({"marca": "hecho" if adentro == 0 else "pend", "texto": "Salir por la compuerta", "valor": "faltan %d" % adentro if adentro != 1 else "falta 1", "valor_color": VERDE if adentro == 0 else AMBAR})
				filas.append({"icono": "salida", "color": ROJO, "texto": "La antesala se abre al vacío", "valor": "este turno" if quedan <= 1 else "en %d turnos" % quedan, "valor_color": ROJO})
			return filas
		var abierto: bool = m != null and not m.get("coraza", true)
		filas.append({"marca": "pend", "texto": "Garganta a la vista: atacar ya" if abierto else "Hacer que se estrelle", "color": VERDE if abierto else TINTA})
		var bichos: int = Game._bichos_en_pie(s)            # también hay que matarlos a todos para ganar
		filas.append({"marca": "hecho" if bichos == 0 else "pend", "texto": "Limpiar la sala", "valor": "limpia" if bichos == 0 else ("queda 1" if bichos == 1 else "quedan %d" % bichos), "valor_color": VERDE if bichos == 0 else TINTA})
		var enteras: int = s.columnas.filter(func(c): return not c.get("rota", false)).size()
		filas.append({"icono": "columna", "aparte": true, "texto": "Columnas en pie", "valor": "%d/%d" % [enteras, s.columnas.size()], "valor_color": TINTA if enteras > 2 else AMBAR})
	if s.has("puerta"):
		var hp: int = int(s.puerta.hp)
		filas.append({"icono": "compuerta", "color": ROJO if hp <= 3 else TINTA, "texto": "Puerta de la bodega", "valor": "%s" % _plural(hp, "golpe", "golpes"), "valor_color": ROJO if hp <= 3 else (AMBAR if hp <= 5 else TINTA)})
	filas.append({"icono": "chapa", "aparte": s.parte == "tunel" and not s.has("puerta") and Game.prey_in(s) == 0, "color": ROJO if abiertas >= tope - 1 else TINTA, "texto": "Grietas abiertas", "valor": "%d de %d" % [abiertas, tope],
		"valor_color": VERDE if abiertas == 0 else (ROJO if abiertas >= tope - 1 else (AMBAR if abiertas >= tope - 3 else TINTA))})
	if Game._hay_operadora(s):
		filas.append({"icono": "espuma", "texto": "Espuma", "valor": _plural(int(s.espuma), "carga", "cargas"), "valor_color": TINTA if int(s.espuma) > 0 else TENUE})
	return filas


# El casco: las tres grietas y volver todos. La antena, solo si se decidió ir.
func _filas_del_casco(s: Dictionary) -> Array:
	var filas := []
	var total: int = s.breaches.size()
	var cerradas: int = total - Game.open_breaches(s).size()
	filas.append({"marca": "hecho" if cerradas == total else "pend", "texto": "Soldar las grietas", "valor": "%d/%d" % [cerradas, total], "valor_color": VERDE if cerradas == total else TINTA})
	if s.flags.get("ir_antena", false):
		var ya: bool = s.flags.get("antena", false)
		filas.append({"marca": "hecho" if ya else "pend", "texto": "Revisar la antena de popa", "valor": "", "valor_color": TENUE})
	var afuera := 0
	for u in s.units:
		if u.team == "player" and Game.on_map(u) and not u.has("cosa"):
			afuera += 1
	var f = Game.adrift(s)                                  # salió solo, y está afuera de la nave: antes que nada, eso
	if f != null:
		var quedan: int = Game.drift_left(s, f)
		filas.push_front({"marca": "pend", "texto": "Traer a %s con el robot" % f.name, "valor": "último turno" if quedan <= 1 else "%d turnos" % quedan, "color": ROJO, "valor_color": ROJO})
	var toca: bool = cerradas == total
	filas.append({"marca": "pend", "texto": "Volver a la esclusa", "valor": ("falta 1" if afuera == 1 else "faltan %d" % afuera) if toca else "", "valor_color": AMBAR})
	return filas


# La cubierta de carga: a cuántos falta despertar, cuántos hay ya en la plataforma y, si los hay,
# cuántos bichos hay despiertos.
func _filas_de_la_helada(s: Dictionary) -> Array:
	var f: Dictionary = Game.frost_left(s)
	var total: int = s.cunas.filter(func(c): return c.get("hace_falta", false)).size()
	var filas := [{"marca": "hecho" if f.duermen == 0 else "pend", "texto": "Despertar a los dormidos", "valor": "%d/%d" % [total - f.duermen, total], "valor_color": VERDE if f.duermen == 0 else TINTA}]
	filas.append({"marca": "hecho" if f.suben == f.son else "pend", "texto": "Todos al montacargas", "valor": "%d/%d" % [f.suben, f.son] if f.duermen == 0 or f.suben > 0 else "", "valor_color": VERDE if f.suben == f.son else TINTA})
	if f.despiertos > 0:
		filas.append({"marca": "pend", "texto": "Que no quede ningún bicho despierto", "valor": str(f.despiertos), "valor_color": ROJO})
	return filas


# Lo mismo, en una línea: lo que dice el cartel de cada turno.
static func lo_que_falta_del_frio(s: Dictionary) -> String:
	var f: Dictionary = Game.frost_left(s)
	var dichos := []
	if f.duermen > 0:
		dichos.append("Falta despertar a %s" % ["", "uno", "dos", "tres"][mini(f.duermen, 3)])
	elif f.suben < f.son:
		dichos.append("En el montacargas: %d de %d" % [f.suben, f.son])
	dichos.append("Ningún bicho despierto" if f.despiertos == 0 else _plural(f.despiertos, "bicho despierto", "bichos despiertos"))
	return " · ".join(dichos)


# En cuántos turnos se descarga la gravedad. Recién descargada, todavía es el turno en que fue: ese no se cuenta.
static func gira_en(s: Dictionary) -> int:
	return mini(Game.roll_in(s), int(s.cada)) if s.has("cada") else Game.roll_in(s)


# La gravedad que se descarga: cuántos racimos van, y qué viene. Cada racimo está en el plano.
func _filas_de_la_sacudida(s: Dictionary) -> Array:
	var total: int = s.racimos.size()
	var sueltos: int = total - Game.clusters_left(s).size()
	var filas := [{"marca": "hecho" if sueltos == total else "pend", "texto": "Soltar los racimos", "valor": "%d/%d" % [sueltos, total], "valor_color": VERDE if sueltos == total else TINTA}]
	if int(s.final) > 0:
		var n: int = Game.stand_in(s)
		var gente: int = s.units.filter(func(u): return u.team == "player" and Game.on_map(u)).size()
		var firmes: int = gente - Game.final_grip(s).caen.size()
		filas.append({"marca": "hecho" if firmes == gente else "pend", "texto": "Agarrarse", "valor": "%d/%d" % [firmes, gente], "valor_color": VERDE if firmes == gente else TINTA})
		filas.append({"icono": "viento", "aparte": true, "color": ROJO if n <= 1 else AMBAR, "texto": "La nave acelera al final de este turno" if n <= 1 else "La nave acelera en %d turnos" % n})
		return filas
	# los pasos para soltar el racimo de la sala hacia la que va a caer todo: cada uno se marca solo
	var en: int = gira_en(s)
	var p: Dictionary = Game.roll_plan(s, rumbo if rumbo != 0 else int(s.lado))
	filas.append({"icono": "giro", "aparte": true, "color": ROJO if en <= 1 else AMBAR, "texto": "Todo cae hacia %s" % la_sala(s, p.sala), "valor": "este turno" if en <= 1 else "en %d turnos" % en})
	if Game.pilot(s) == null: filas.append({"icono": "timon", "color": AMBAR, "texto": "Nadie en el control"})
	var paso := 1
	if p.racimo != null:
		var va: int = int(p.racimo.lleva) + int(p.peso)
		filas.append(_paso(1, p.abierta, "Abrir su compuerta con la manivela", "abierta" if p.abierta else "cerrada"))
		filas.append(_paso(2, p.alcanza, "Llevar enemigos a las flechas", "peso %d/%d" % [va, int(p.racimo.pide)]))
		paso = 3
	elif int(p.otra) >= 0:
		filas.append(_paso(1, false, "Ya está suelto: elegir en el control", str(s.salas[p.otra].name).to_lower()))
		paso = 2
	else: filas.append({"icono": "reloj", "color": TENUE, "texto": "Esta vez no queda racimo de ningún lado"})
	filas.append(_paso(paso, p.firmes == p.gente, "Agarrarse todos", "%d/%d" % [p.firmes, p.gente]))
	if int(s.aguanta) <= 4: filas.append({"icono": "peligro", "aparte": true, "color": ROJO if int(s.aguanta) <= 2 else AMBAR, "texto": "El casco aguanta %s más" % _plural(int(s.aguanta), "descarga", "descargas")})
	return filas


func _paso(n: int, hecho: bool, texto: String, valor: String) -> Dictionary:
	return {"marca": "hecho" if hecho else "pend", "n": n, "texto": texto, "valor": valor, "valor_color": VERDE if hecho else TINTA}


# Una sala dentro de una frase: «la cubierta de carga», «el taller»; con de, «de la cubierta de carga», «del taller».
static func la_sala(s: Dictionary, r: int, de: bool = false) -> String:
	var ella: bool = str(s.salas[r].id) == "carga"
	return ("de la " if ella else "del ") + str(s.salas[r].name).to_lower() if de else ("la " if ella else "el ") + str(s.salas[r].name).to_lower()


# Lo mismo, en una línea: lo que dice el cartel de cada turno.
static func lo_que_viene(s: Dictionary) -> String:
	var total: int = s.racimos.size()
	if int(s.final) > 0:
		return "La nave acelera al final de este turno: todos agarrados" if Game.stand_in(s) <= 1 else "La nave acelera en %d turnos: hay que agarrarse" % Game.stand_in(s)
	var en: int = gira_en(s)
	return "Racimos sueltos: %d de %d · %s todo cae hacia %s" % [total - Game.clusters_left(s).size(), total, "Al terminar este turno" if en <= 1 else "En %d turnos" % en, la_sala(s, Game.next_down(s, int(s.lado)))]


# El motín: qué tiene que lograr el bando del jugador. Adentro de la bóveda, adónde ir.
func _filas_del_motin(s: Dictionary) -> Array:
	if Game.in_vault(s):
		return [{"marca": "pend", "texto": "Acercarse a la baliza"}]
	var contra := _como_se_llama(s, s.contra)
	if s.get("duelo", false):
		return [{"marca": "pend", "texto": lo_que_falta_del_motin(s)}]
	if s.modo == "timon":
		if s.mio == "planeta":
			return [{"marca": "pend", "texto": "%s tiene que tomar el timón" % contra}]
		return [{"marca": "pend", "texto": "Reducir a %s antes de que tome el timón" % contra}]
	if s.modo == "boveda":
		if s.mio == "mision":
			return [{"marca": "pend", "texto": "Reducir a %s antes de que abran la bóveda" % contra}]
		var filas := [{"marca": "pend", "texto": "Abrir la bóveda"}]
		for k in s.llaves:
			var la_tiene: bool = k.por != "" and Game.side_of_crew(s, str(k.por)) == "planeta"
			filas.append({"marca": "hecho" if la_tiene else "pend", "texto": "%s%s" % [str(k.name).left(1).to_upper(), str(k.name).substr(1)], "valor": "en el suelo" if k.por == "" else _como_se_llama(s, str(k.por)), "valor_color": VERDE if la_tiene else (AMBAR if k.por == "" else TINTA)})
		return filas
	if s.modo == "hablar":
		return [{"marca": "pend", "texto": "Llegar hasta %s y hablar" % contra}]
	return [{"marca": "pend", "texto": "Llegar a la bóveda y abrirla"}]


static func _como_se_llama(s: Dictionary, id: String) -> String:
	var u = Game.unit_by_id(s, id)
	return str(u.name) if u != null else ""


# Lo mismo, en una línea: lo que dice el cartel de cada turno.
static func lo_que_falta_del_motin(s: Dictionary) -> String:
	var contra := _como_se_llama(s, s.contra)
	if s.get("duelo", false):
		return "Reducir a %s" % (contra if s.mio == "mision" else _como_se_llama(s, s.manda))
	match str(s.modo):
		"timon": return ("%s tiene que tomar el timón" if s.mio == "planeta" else "Reducir a %s antes de que tome el timón") % contra
		"boveda": return "Abrir la bóveda, con la tarjeta del capitán" if s.mio == "planeta" else "Reducir a %s antes de que abran la bóveda" % contra
		"hablar": return "Llegar hasta %s y hablar" % contra
	return "Llegar a la bóveda y abrirla"


# Lo que se explica una sola vez, al empezar.
static func aviso_del_motin(s: Dictionary) -> String:
	var contra := _como_se_llama(s, s.contra)
	if s.get("duelo", false):
		return "No queda nadie más a bordo. Termina cuando uno de los dos quede en el suelo."
	var cae := " Quien llega a cero queda en el suelo: hay que levantarlo y dejarlo en una sala, o el enjambre lo termina."
	match str(s.modo):
		"timon": return ("El timón está en el puente, y solo %s sabe bajar la nave." if s.mio == "planeta" else "%s va hacia el timón, en el puente. Si cae antes de llegar, el motín termina.") % contra + cae
		"boveda": return ("La bóveda se abre con la tarjeta del capitán. Quien la lleve la suelta al caer." if s.mio == "planeta" else "Para abrir la bóveda necesitan la tarjeta del capitán. Quien la lleve la suelta al caer.") + cae
		"hablar": return "%s está contra la puerta de la bóveda, sin nadie más, y el enjambre ya está adentro.%s" % [contra, cae]
	return "La bóveda está en la otra punta de la nave, y el enjambre ya está adentro.%s" % cae


# Cómo está cada sala, para el plano (ver plano_cruz.gd).
func _plano_de(s: Dictionary) -> Dictionary:
	if s.get("kind") != "sacudida": return {}
	var salas := []
	for r in range(5):
		salas.append({"r": r, "q": Cruz.ahora(r, int(s.giro) - vista), "propios": 0, "bichos": 0, "abierta": r < 4 and Game.hatch_open(s, r), "racimo": null, "tuvo": r < 4 and Game.cluster(s, r) != null})
		if r < 4 and Game.cluster(s, r) != null and Game.cluster(s, r).vivo: salas[r].racimo = {"lleva": int(Game.cluster(s, r).lleva), "pide": int(Game.cluster(s, r).pide)}
	for u in s.units:
		if not Game.on_map(u) or u.has("cosa"): continue
		var d: Array = Game.spot_of(s, u.x, u.y)
		var r: int = d[0] if not d.is_empty() else 4      # quien está en una puerta cuenta en el puente
		salas[r]["propios" if u.team == "player" else "bichos"] += 1
	if int(s.final) == 0:                                   # y cuánto más le caería al de la sala que va a quedar abajo
		var p: Dictionary = Game.roll_plan(s, rumbo if rumbo != 0 else int(s.lado))
		if p.racimo != null: salas[p.sala].racimo["va"] = p.peso
	return {"salas": salas, "lado": rumbo if rumbo != 0 else int(s.lado), "en": gira_en(s), "vista": vista, "punta": Game.stand_in(s)}


# El marcador se ve mientras hay una partida en el tablero.
func _ver_marcador() -> void:
	var antes := _marcador.visible
	_marcador.visible = state != null and not _titulo.visible and not _fin.visible and not _det.visible and not sin_objetivo
	if _marcador.visible:
		_marcador.filas = _filas_del_marcador(state)
	var aparte := _filas_de_quien_salio(state) if _marcador.visible else []
	_marcador_dos.visible = not aparte.is_empty()
	_marcador_dos.filas = aparte
	_marcador.titulo = "OBJETIVO DE LA TRIPULACIÓN" if _marcador_dos.visible else "OBJETIVO"
	if _marcador_dos.visible:
		_marcador_dos.titulo = "OBJETIVO DE %s" % str(Game.intruder(state).name).to_upper()
	_marcador.titulada = _marcador_dos.visible
	_marcador_dos.titulada = true
	_plano.visible = _marcador.visible and state.get("kind") == "sacudida"
	if _plano.visible:
		_plano.plano = _plano_de(state)
	_ver_jefe()
	if antes != _marcador.visible or _aviso.visible:
		_acomodar_aviso()


# El menú: fichas hexagonales sobre un riel, cada una con su símbolo y su nombre debajo,
# sin panel: apenas un velo suave detrás para que los rótulos se lean sobre cualquier piso
# (ver ficha_hex.gd y riel.gd). Sirve para las acciones de una pieza y para el menú del
# mapa, que además lleva arriba un renglón con el estado.
func _armar_menu() -> void:
	_menu = PanelContainer.new()
	_menu.visible = false
	_menu.mouse_filter = Control.MOUSE_FILTER_STOP
	var velo := StyleBoxFlat.new()
	_menu_velo = velo
	velo.bg_color = Tema.velo()
	velo.set_corner_radius_all(30)
	velo.shadow_color = Tema.sombra()
	velo.shadow_size = 26
	velo.content_margin_left = 10
	velo.content_margin_right = 10
	velo.content_margin_top = 2
	velo.content_margin_bottom = 0
	_menu.add_theme_stylebox_override("panel", velo)
	_menu_margen = _colgar(_menu, Control.SIZE_SHRINK_BEGIN, Control.SIZE_SHRINK_BEGIN, MARGEN, MARGEN)
	var v := _columna(0)
	_menu.add_child(v)
	_menu_cab = HFlowContainer.new()
	_menu_cab.alignment = FlowContainer.ALIGNMENT_CENTER
	_menu_cab.add_theme_constant_override("h_separation", 6)
	_menu_cab.add_theme_constant_override("v_separation", 0)
	_menu_cab.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_menu_sangria = MarginContainer.new()
	_menu_sangria.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_menu_sangria.add_theme_constant_override("margin_left", 4)
	_menu_sangria.add_theme_constant_override("margin_right", 4)
	_menu_sangria.add_theme_constant_override("margin_top", 6)
	_menu_sangria.add_theme_constant_override("margin_bottom", 0)
	_menu_sangria.add_child(_menu_cab)
	v.add_child(_menu_sangria)
	_menu_caja = Riel.new()
	_menu_caja.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(_menu_caja)


# El pronóstico de un combate, en tres columnas: quien ataca, los rótulos y quien recibe.
func _armar_pronostico() -> void:
	_pron = PanelContainer.new()
	_pron.visible = false
	_pron.mouse_filter = Control.MOUSE_FILTER_STOP
	_colgar(_pron, Control.SIZE_SHRINK_CENTER, Control.SIZE_SHRINK_END, MARGEN, MARGEN, MARGEN, 14)
	var v := _columna(8)
	_pron.add_child(v)
	var g := GridContainer.new()
	g.columns = 3
	g.add_theme_constant_override("h_separation", 10)
	g.add_theme_constant_override("v_separation", 3)
	v.add_child(g)
	for lado in 2:
		_pron_caras.append({})
	# cabecera: retrato y nombre de cada lado
	for lado in 2:
		var cab := _fila(8)
		cab.alignment = BoxContainer.ALIGNMENT_BEGIN if lado == 0 else BoxContainer.ALIGNMENT_END
		var cara := _retratera(40, 44)
		var nombre := _texto_corto(17)
		nombre.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nombre.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if lado == 0 else HORIZONTAL_ALIGNMENT_RIGHT
		var arma := IconoArma.new(22)
		if lado == 0:
			cab.add_child(cara)
			cab.add_child(nombre)
			cab.add_child(arma)
		else:
			cab.add_child(arma)
			cab.add_child(nombre)
			cab.add_child(cara)
		_pron_caras[lado].arma = arma
		_pron_caras[lado].cab = cab
		_pron_caras[lado].retrato = cara
		_pron_caras[lado].nombre = nombre
		g.add_child(cab)
		if lado == 0:
			_pron_contra = _texto("contra", 12, TENUE)
			_pron_contra.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			_pron_contra.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			g.add_child(_pron_contra)
	for dato in [["pv", "PV"], ["golpe", "Daño"], ["acierto", "Acierto"]]:
		_pron_filas[dato[0]] = []
		for lado in 2:
			var valor := _texto("", 16)
			valor.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			_pron_caras[lado][dato[0]] = valor
			g.add_child(valor)
			_pron_filas[dato[0]].append(valor)
			if lado == 0:
				var rotulo := _texto(dato[1], 12, TENUE)
				rotulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				rotulo.custom_minimum_size.x = 64
				rotulo.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				g.add_child(rotulo)
				_pron_filas[dato[0]].append(rotulo)
	_pron_nota = _texto("", 13, AMBAR, true)
	_pron_nota.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_pron_nota)
	var b := _fila(8)
	b.alignment = BoxContainer.ALIGNMENT_END
	v.add_child(b)
	var volver := _boton("Volver")
	volver.pressed.connect(func(): if _al_volver.is_valid(): _al_volver.call())
	b.add_child(volver)
	_pron_ok = _boton("Atacar", "", true)
	_pron_ok.pressed.connect(confirmar_pronostico)
	b.add_child(_pron_ok)


# Lo que se confirma sin nadie enfrente: manejar el carro o echar la espuma. Dice qué va a
# pasar con lo que está señalado en el tablero.
func _armar_orden() -> void:
	_orden = PanelContainer.new()
	_orden.visible = false
	_orden.mouse_filter = Control.MOUSE_FILTER_STOP
	_colgar(_orden, Control.SIZE_SHRINK_CENTER, Control.SIZE_SHRINK_END, MARGEN, MARGEN, MARGEN, 14)
	var v := _columna(6)
	_orden.add_child(v)
	_orden_titulo = _texto("", 18)
	_orden_titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_orden_titulo)
	_orden_nota = _texto("", 13, Color("c9cfda"), true)
	_orden_nota.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_orden_nota)
	_orden_teclas = _texto("", 11, TENUE)
	_orden_teclas.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_orden_teclas)
	var b := _fila(8)
	b.alignment = BoxContainer.ALIGNMENT_END
	v.add_child(b)
	var volver := _boton("Volver")
	volver.pressed.connect(func(): if _al_volver.is_valid(): _al_volver.call())
	b.add_child(volver)
	_orden_otro = _boton("")
	_orden_otro.pressed.connect(func(): if _al_otro.is_valid(): _al_otro.call())
	b.add_child(_orden_otro)
	_orden_ok = _boton("Manejar", "", true)
	_orden_ok.pressed.connect(confirmar_orden)
	b.add_child(_orden_ok)


# color: el del título, si lo que va a pasar es bueno o malo. teclas: cómo se elige sin ratón, con
# los nombres de los botones entre llaves (ver BOTONES en src/mando.gd). otro: un botón más, que no
# cierra nada (vacío: no está).
func show_orden(titulo: String, nota: String, ok: String, on_ok: Callable, on_back: Callable, color: Color = TINTA, teclas: String = "", otro: String = "", on_otro: Callable = Callable()) -> void:
	_orden_titulo.text = titulo
	_orden_titulo.add_theme_color_override("font_color", color)
	_orden_nota.text = nota
	_orden_nota.visible = nota != ""
	_orden_teclas.text = teclas.format(Mando.BOTONES[mando])
	_orden_teclas.visible = teclas != "" and _raiz.size.x >= 600
	_orden_ok.text = ok
	_orden_ok.visible = ok != ""
	_orden_otro.text = otro
	_orden_otro.visible = otro != ""
	_al_otro = on_otro
	_al_ok = on_ok
	_al_volver = on_back
	if not _orden.visible:
		_aparecer(_orden)


func hide_orden() -> void:
	_orden.visible = false


func orden_open() -> bool:
	return _orden.visible


func confirmar_orden() -> void:
	if _orden.visible and _orden_ok.visible and _al_ok.is_valid():
		_al_ok.call()


# La vida del perforador mayor: arriba al medio, siempre a la vista mientras se pelea con él.
func _armar_jefe() -> void:
	_jefe = PanelContainer.new()
	_jefe.visible = false
	_jefe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_jefe.add_theme_stylebox_override("panel", _caja(Color(FONDO, 0.78), Color(TEAM_COLOR.enemy, 0.4), 4, 7))
	_colgar(_jefe, Control.SIZE_SHRINK_CENTER, Control.SIZE_SHRINK_BEGIN, MARGEN, MARGEN, MARGEN, MARGEN)
	var v := _columna(4)
	_jefe.add_child(v)
	var f := _fila(10)
	v.add_child(f)
	_jefe_nombre = _texto("Perforador mayor", 14, TEAM_COLOR.enemy)
	f.add_child(_jefe_nombre)
	_jefe_estado = _texto("", 12, TENUE)
	_jefe_estado.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_jefe_estado.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	f.add_child(_jefe_estado)
	_jefe_vida = _texto("", 14)
	f.add_child(_jefe_vida)
	_jefe_barra = _barra(330, 9, Color("d8553f"))
	v.add_child(_jefe_barra)
	_sin_raton(v)


func _ver_jefe() -> void:
	var m = Game.unit_by_id(state, "mayor") if state != null and not state.is_empty() and state.get("kind", "") == "tunel" and state.parte == "sala" else null
	_jefe.visible = _marcador.visible and m != null and m.alive and not _telon.visible
	if not _jefe.visible:
		return
	_jefe_barra.custom_minimum_size.x = clampf(_raiz.size.x * 0.27, 150, 330)
	_jefe_barra.max_value = m.maxhp
	_jefe_barra.value = m.hp
	_jefe_vida.text = "%d/%d" % [int(m.hp), int(m.maxhp)]
	var abierto: bool = not m.get("coraza", true)
	_jefe_estado.text = "trabado: placas separadas" if Game.opening(state) == "detenida" else "trabado en la puerta" if Game.opening(state) == "cuenta" else "aturdido: garganta a la vista" if abierto else ("furioso" if state.flags.get("furia", false) else "coraza cerrada")
	_jefe_estado.add_theme_color_override("font_color", VERDE if abierto else (AMBAR if state.flags.get("furia", false) else TENUE))
	_jefe_estado.visible = _raiz.size.x >= 700


# Quiénes suben al carro: una ficha por tripulante, con su retrato, su arma y su vida.
func _armar_suben() -> void:
	var r := _pantalla(620, 0.45)
	_suben = r[0]
	_suben_titulo = _texto("", 20, TINTA, true)
	r[1].add_child(_suben_titulo)
	_suben_nota = _texto("", 13, Color("c9cfda"), true)
	r[1].add_child(_suben_nota)
	_suben_grilla = GridContainer.new()
	_suben_grilla.add_theme_constant_override("h_separation", 8)
	_suben_grilla.add_theme_constant_override("v_separation", 8)
	r[1].add_child(_suben_grilla)
	var b := _fila(8)
	b.alignment = BoxContainer.ALIGNMENT_END
	r[1].add_child(b)
	_suben_mapa = _boton("Ver el mapa", "", false)
	_suben_mapa.pressed.connect(volver_al_mapa)
	b.add_child(_suben_mapa)
	_suben_ok = _boton("Subir al carro", "", true)
	_suben_ok.pressed.connect(listos_para_subir)
	b.add_child(_suben_ok)


# lista: las unidades entre las que se elige. notas: id -> lo que conviene saber de cada una.
# Devuelve los ids elegidos: tantos como cuantos. mapa: se puede salir a mirar el mapa sin terminar
# de elegir (al_mapa queda en true, y lo que devuelve es lo marcado hasta ahí).
func choose_riders(titulo: String, nota: String, lista: Array, cuantos: int, van: Array, notas: Dictionary = {}, boton: String = "Subir al carro", mapa: bool = false) -> Array:
	_suben_parejas = false
	_suben_boton = boton
	_suben_mapa.visible = mapa
	al_mapa = false
	await _elegir_gente(titulo, nota, lista, cuantos, van, notas)
	_suben_mapa.visible = false
	return _suben_van.duplicate()


# De la elección, a mirar el mapa. Solo donde se ofrece.
func volver_al_mapa() -> void:
	if _suben.visible and _suben_mapa.visible:
		_son("pagina")
		al_mapa = true
		_suben_listo = true


# Quién va atado con quién. parejas: listas de uno o dos ids; las primeras fijas no se tocan.
# gente: id -> unidad. Cada renglón es una pareja, con su cable; se toca a dos y cambian de
# lugar. Si son impares, el último va solo, sin cable. Devuelve las parejas como quedaron.
func choose_pairs(titulo: String, nota: String, parejas: Array, gente: Dictionary, fijas: int, notas: Dictionary = {}) -> Array:
	var lista := []
	for p in parejas:
		for id in p:
			lista.append(gente[id])
	_suben_parejas = true
	_suben_mapa.visible = false
	_suben_fijas = fijas
	_suben_mano = -1
	await _elegir_gente(titulo, nota, lista, lista.size(), lista.map(func(u): return str(u.id)), notas)
	_suben_parejas = false
	var out := []
	for i in range(0, _suben_lista.size(), 2):
		out.append(_suben_lista.slice(i, i + 2).map(func(u): return str(u.id)))
	return out


func pairs_open() -> bool:
	return _suben.visible and _suben_parejas


func _elegir_gente(titulo: String, nota: String, lista: Array, cuantos: int, van: Array, notas: Dictionary) -> void:
	_suben_notas = notas
	_suben_titulo.text = titulo
	_suben_nota.text = nota
	_suben_lista = lista
	_suben_cuantos = cuantos
	_suben_van = van.duplicate()
	_suben_listo = false
	var libre := minf(620.0, _raiz.size.x - 2 * MARGEN - 40)
	_suben_grilla.columns = 2 if libre >= 460 or _suben_parejas else 1
	var hueco := 34 if _suben_parejas else 8                 # entre los dos de una pareja se ve el cable
	_suben_grilla.add_theme_constant_override("h_separation", hueco)
	_suben_ancho = (libre - hueco * (_suben_grilla.columns - 1.0)) / _suben_grilla.columns
	_llenar_grilla()
	_foco = null
	_son("menu")
	_aparecer(_suben)
	while not _suben_listo:
		await get_tree().process_frame
	_suben.visible = false


func _llenar_grilla() -> void:
	var lista := _suben_lista
	var notas := _suben_notas
	var ancho := _suben_ancho
	for viejo in _suben_grilla.get_children():
		_suben_grilla.remove_child(viejo)
		viejo.queue_free()
	for i in lista.size():
		var u: Dictionary = lista[i]
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(ancho, 64)
		b.pressed.connect(tocar_pasajero.bind(i))
		var f := _fila(10)
		f.set_anchors_preset(Control.PRESET_FULL_RECT)
		f.offset_left = 8
		f.offset_right = -12
		b.add_child(f)
		var cara := _retratera(48, 48)
		cara.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		cara.texture = retrato(cara_de(u))
		f.add_child(cara)
		var c := _columna(1)
		c.alignment = BoxContainer.ALIGNMENT_CENTER
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		f.add_child(c)
		var arriba := _fila(8)
		c.add_child(arriba)
		arriba.add_child(_texto(str(u.name), 16))
		var nivel := _texto("Nv %d" % int(u.get("lvl", 1)), 12, TENUE)
		nivel.size_flags_vertical = Control.SIZE_SHRINK_END
		arriba.add_child(nivel)
		var l := _texto_corto(12, Color("c9cfda"))
		l.text = str(notas.get(str(u.id), Game.class_of(u).get("name", "")))
		c.add_child(l)
		var arma := IconoArma.new(22)
		arma.icono = Arma.de(Game.weapon_of(u))
		arma.color = TEAM_COLOR.player.lerp(Color.WHITE, 0.55)
		arma.fondo = Color(TEAM_COLOR.player, 0.2)
		arma.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		f.add_child(arma)
		var vida := _texto("%d/%d" % [int(u.hp), int(u.maxhp)], 14)
		vida.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		f.add_child(vida)
		_sin_raton(f)
		if _suben_parejas and i % 2 == 0 and i + 1 < lista.size():      # el cable, hasta el de al lado
			var cable := Cable.new()
			cable.fijo = i < _suben_fijas * 2
			cable.position = Vector2(ancho, 0)
			cable.size = Vector2(34, 64)
			b.add_child(cable)
		elif _suben_parejas and i % 2 == 0:                             # son impares: a este no lo ata nadie
			var suelto := _texto("Sin cable: nadie lo trae de vuelta", 13, AMBAR)
			suelto.position = Vector2(ancho + 18, 0)
			suelto.size = Vector2(ancho, 64)
			suelto.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			suelto.mouse_filter = Control.MOUSE_FILTER_IGNORE
			b.add_child(suelto)
		_suben_grilla.add_child(b)
	_marcar_pasajeros()


func riders_open() -> bool:
	return _suben.visible


# Sube o baja a uno. Con el carro lleno, el que se toca reemplaza al que subió primero.
func tocar_pasajero(i: int) -> void:
	if not _suben.visible or i < 0 or i >= _suben_lista.size():
		return
	if _suben_parejas:
		_cambiar_pareja(i)
		return
	var id := str(_suben_lista[i].id)
	if _suben_van.has(id):
		_suben_van.erase(id)
		_son("cancelar")
	else:
		if _suben_van.size() >= _suben_cuantos:
			_suben_van.pop_front()
		_suben_van.append(id)
		_son("apoya", -4.0)
	_marcar_pasajeros()


# Se toca a uno y después a otro, y cambian de lugar. Los de una pareja fija no se mueven.
func _cambiar_pareja(i: int) -> void:
	if i < _suben_fijas * 2:
		_son("cancelar")
		return
	if _suben_mano < 0 or _suben_mano == i:
		_suben_mano = -1 if _suben_mano == i else i
		_son("cursor")
		_marcar_pasajeros()
		return
	var u: Dictionary = _suben_lista[i]
	_suben_lista[i] = _suben_lista[_suben_mano]
	_suben_lista[_suben_mano] = u
	_suben_mano = -1
	_son("apoya", -4.0)
	var habia := _suben_grilla.get_children().find(_foco) if _foco != null else -1
	_llenar_grilla()
	if habia >= 0:
		_foco = _suben_grilla.get_child(habia)


func listos_para_subir() -> void:
	if _suben.visible and _suben_van.size() == _suben_cuantos:
		_son("confirmar")
		_suben_listo = true


func _marcar_pasajeros() -> void:
	for i in _suben_grilla.get_child_count():
		var b: Button = _suben_grilla.get_child(i)
		var va: bool = _suben_mano == i if _suben_parejas else _suben_van.has(str(_suben_lista[i].id))
		b.modulate.a = 0.72 if _suben_parejas and i < _suben_fijas * 2 else 1.0
		var caja := _caja(Color(ORO, 0.17) if va else Color(1, 1, 1, 0.05), Color(ORO, 0.9) if va else FILO, 5, 0)
		for estado in ["normal", "hover", "pressed"]:
			b.add_theme_stylebox_override(estado, caja)
	_suben_ok.text = "Salir al casco" if _suben_parejas else "%s (%d de %d)" % [_suben_boton, _suben_van.size(), _suben_cuantos]
	_suben_ok.disabled = _suben_van.size() != _suben_cuantos


func _armar_avisos() -> void:
	_aviso = PanelContainer.new()
	_aviso.visible = false
	_aviso.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_aviso.add_theme_stylebox_override("panel", _caja(FONDO, FILO, 4, 8))
	_aviso_margen = _colgar(_aviso, Control.SIZE_SHRINK_CENTER, Control.SIZE_SHRINK_BEGIN, MARGEN, MARGEN, MARGEN, MARGEN)
	_aviso_txt = _texto("", 14)
	_aviso_txt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var dentro := _columna(7)
	_aviso.add_child(dentro)
	dentro.add_child(_aviso_txt)
	_aviso_pasos = _columna(5)
	_aviso_pasos.visible = false
	dentro.add_child(_aviso_pasos)

	# el cartel de fase: una banda de lado a lado
	_cartel = PanelContainer.new()
	_cartel.visible = false
	_cartel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_colgar(_cartel, Control.SIZE_FILL, Control.SIZE_SHRINK_CENTER)
	var v := _columna(0)
	_cartel.add_child(v)
	_cartel_txt = _texto("", 34)
	_cartel_txt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_cartel_txt)
	_cartel_sub = _texto("", 14, TINTA, true)
	_cartel_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_cartel_sub)
	_cartel_pie = _texto("", 11, TENUE)
	_cartel_pie.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var pie := MarginContainer.new()
	pie.add_theme_constant_override("margin_top", 8)
	pie.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pie.add_child(_cartel_pie)
	v.add_child(pie)


func _armar_dialogo() -> void:
	_dlg = PanelContainer.new()
	_dlg.visible = false
	_dlg.mouse_filter = Control.MOUSE_FILTER_STOP
	_dlg.add_theme_stylebox_override("panel", _caja(FONDO, FILO, 4, 12))
	_colgar(_dlg, Control.SIZE_SHRINK_CENTER, Control.SIZE_SHRINK_END, MARGEN, MARGEN, MARGEN, 14)
	_dlg.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			avanzar())
	var f := _fila(14)
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dlg.add_child(f)
	_dlg_retrato = _retratera(132, 158)
	_dlg_retrato.size_flags_vertical = Control.SIZE_SHRINK_END
	f.add_child(_dlg_retrato)
	var v := _columna(4)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	f.add_child(v)
	_dlg_nombre = _texto("", 18)
	v.add_child(_dlg_nombre)
	_dlg_txt = _texto("", 17, TINTA, true)
	_dlg_txt.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(_dlg_txt)
	var b := _fila(8)
	b.alignment = BoxContainer.ALIGNMENT_END
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(b)
	_dlg_saltar = _boton("Saltar")
	_dlg_saltar.pressed.connect(saltar)
	b.add_child(_dlg_saltar)
	var sig := _boton("Siguiente", "", true)
	sig.pressed.connect(avanzar)
	b.add_child(sig)


# Lo de la experiencia: la barra que se llena cuando alguien gana (abajo, se va sola), la
# pantalla de subida de nivel, con los números que subieron, y la de elegir habilidad.
func _armar_experiencia() -> void:
	_exp = PanelContainer.new()
	_exp.visible = false
	_exp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_exp.add_theme_stylebox_override("panel", _caja(FONDO, FILO, 5, 9))
	_colgar(_exp, Control.SIZE_SHRINK_CENTER, Control.SIZE_SHRINK_END, MARGEN, MARGEN, MARGEN, 22)
	var f := _fila(10)
	_exp.add_child(f)
	_exp_retrato = _retratera(44, 44)
	f.add_child(_exp_retrato)
	var c := _columna(5)
	c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	f.add_child(c)
	var arriba := _fila(8)
	c.add_child(arriba)
	_exp_nombre = _texto("", 15, TEAM_COLOR.player)
	arriba.add_child(_exp_nombre)
	_exp_nivel = _texto("", 12, TENUE)
	_exp_nivel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_exp_nivel.size_flags_vertical = Control.SIZE_SHRINK_END
	arriba.add_child(_exp_nivel)
	_exp_gana = _texto("", 14)
	arriba.add_child(_exp_gana)
	_exp_barra = _barra(230, 7, Color("7ea6f0"))
	c.add_child(_exp_barra)
	_sin_raton(f)

	var r := _pantalla(340, 0.45)
	_sube = r[0]
	_cerrar_al_tocar_afuera(_sube, avanzar)
	r[1].get_parent().mouse_filter = Control.MOUSE_FILTER_PASS      # un toque en cualquier lado sigue
	var cab := _fila(12)
	r[1].add_child(cab)
	_sube_retrato = _retratera(64, 64)
	cab.add_child(_sube_retrato)
	var t := _columna(2)
	t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	cab.add_child(t)
	_sube_nombre = _texto("", 15, TEAM_COLOR.player)
	t.add_child(_sube_nombre)
	_sube_titulo = _texto("", 22)
	t.add_child(_sube_titulo)
	_sube_numeros = GridContainer.new()
	_sube_numeros.columns = 3
	_sube_numeros.add_theme_constant_override("h_separation", 18)
	_sube_numeros.add_theme_constant_override("v_separation", 5)
	r[1].add_child(_sube_numeros)
	var b := _fila(8)
	b.alignment = BoxContainer.ALIGNMENT_END
	r[1].add_child(b)
	var seguir := _boton("Seguir", "", true)
	seguir.pressed.connect(avanzar)
	b.add_child(seguir)

	r = _pantalla(440, 0.45)
	_elec = r[0]
	_elec_titulo = _texto("", 19)
	_elec_titulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	r[1].add_child(_elec_titulo)
	_elec_nota = _texto("", 13, TENUE, true)
	r[1].add_child(_elec_nota)
	_elec_ancho = _pantallas[-1]
	_elec_rollo = ScrollContainer.new()
	_elec_rollo.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	r[1].add_child(_elec_rollo)
	_elec_caja = GridContainer.new()
	_elec_caja.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_elec_caja.add_theme_constant_override("h_separation", 8)
	_elec_caja.add_theme_constant_override("v_separation", 8)
	var aire := MarginContainer.new()
	aire.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_elec_rollo.add_child(aire)
	aire.add_child(_elec_caja)
	var barra := _elec_rollo.get_v_scroll_bar()              # que la barra no quede pegada a las opciones
	barra.visibility_changed.connect(func(): aire.add_theme_constant_override("margin_right", 10 if barra.visible else 0))
	_armar_globo()


# ---------- lo que hace una insignia ----------

# El globo que aparece al pasar por una insignia: la misma, más grande, su nombre, de qué tipo es
# y qué hace.
func _armar_globo() -> void:
	_globo = PanelContainer.new()
	_globo.visible = false
	_globo.z_index = 60
	_globo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_globo.add_theme_stylebox_override("panel", _caja(Color(0.047, 0.058, 0.086, 0.97), FILO, 6, 12))
	_raiz.add_child(_globo)


# Lo muestra junto a donde está la insignia (donde: su lugar en la pantalla).
func globo(id: String, donde: Rect2) -> void:
	if _globo_de == id and _globo.visible:
		return
	_globo_de = id
	for viejo in _globo.get_children():
		_globo.remove_child(viejo)
		viejo.queue_free()
	var f := _fila(12)
	_globo.add_child(f)
	f.add_child(Insignia.new(id, 76))
	var c := _columna(3)
	c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	f.add_child(c)
	c.add_child(_texto(Insignia.nombre(id), 17))
	c.add_child(_texto(Insignia.tipo(id), 11, Insignia.tono(id)))
	var que := _texto(Insignia.que_hace(id), 13, Color("d5dae3"), true)
	que.custom_minimum_size = Vector2(230, 0)
	que.custom_minimum_size.y = _fuente.get_multiline_string_size(que.text, HORIZONTAL_ALIGNMENT_LEFT, 226, 13).y      # un texto partido tarda en saber su alto
	c.add_child(que)
	_sin_raton(f)
	_globo.reset_size()
	var tam := _globo.get_combined_minimum_size()
	var aqui: Rect2 = _raiz.get_global_transform().affine_inverse() * donde
	var p := Vector2(aqui.get_center().x - tam.x / 2, aqui.position.y - tam.y - 8)
	if p.y < 8:                                             # arriba no entra: va debajo
		p.y = aqui.end.y + 8
	_globo.position = Vector2(clampf(p.x, 8, maxf(8, _raiz.size.x - tam.x - 8)), p.y).round()
	_aparecer(_globo)


func sin_globo() -> void:
	_globo_de = ""
	if _globo != null:
		_globo.visible = false


# Una pantalla que tapa todo: velo oscuro y un panel centrado. Devuelve [raíz, columna].
func _pantalla(ancho: float, velo: float = 0.6) -> Array:
	var raiz := ColorRect.new()
	raiz.color = Color(0.02, 0.03, 0.05, velo)
	raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	raiz.visible = false
	_raiz.add_child(raiz)
	var centro := CenterContainer.new()
	centro.set_anchors_preset(Control.PRESET_FULL_RECT)
	raiz.add_child(centro)
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_STOP
	p.add_theme_stylebox_override("panel", _caja(Color(0.047, 0.058, 0.086, 0.96), FILO, 4, 20))
	centro.add_child(p)
	var v := _columna(10)
	p.add_child(v)
	_pantallas.append({"v": v, "ancho": ancho})
	return [raiz, v]


# Un toque en el velo, fuera del panel, cierra la pantalla.
func _cerrar_al_tocar_afuera(pantalla: Control, cerrar: Callable) -> void:
	pantalla.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			cerrar.call())


func _armar_pregunta() -> void:
	var r := _pantalla(400, 0.45)
	_preg = r[0]
	_preg_txt = _texto("", 16, TINTA, true)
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


func _armar_objetivo() -> void:
	var r := _pantalla(340, 0.45)
	_meta = r[0]
	_cerrar_al_tocar_afuera(_meta, close_goal)
	var v: VBoxContainer = r[1]
	v.add_theme_constant_override("separation", 5)
	v.add_child(_texto("OBJETIVO", 12, ORO))
	_meta_cayo = _texto("", 16)
	_meta_lena = _texto("", 16)
	_meta_vecinos = _texto("", 16)
	_meta_aparte = _texto("", 16)
	_meta_pie = _texto("", 13, TENUE, true)
	_meta_suelo = _texto("", 13, TENUE, true)
	for l in [_meta_cayo, _meta_lena, _meta_vecinos, _meta_aparte, _meta_pie, _meta_suelo]:
		v.add_child(l)
	var cerrar := _boton("Cerrar", "", true)
	cerrar.size_flags_horizontal = Control.SIZE_SHRINK_END
	cerrar.pressed.connect(close_goal)
	v.add_child(cerrar)


func _armar_fin() -> void:
	var r := _pantalla(460)
	_fin = r[0]
	var v: VBoxContainer = r[1]
	_fin_antetitulo = _texto("", 12, ORO)
	v.add_child(_fin_antetitulo)
	_fin_titulo = _texto("", 40)
	v.add_child(_fin_titulo)
	_fin_txt = _texto("", 16, TINTA, true)
	v.add_child(_fin_txt)
	_fin_stats = GridContainer.new()
	_fin_stats.columns = 4
	_fin_stats.add_theme_constant_override("h_separation", 20)
	_fin_stats.add_theme_constant_override("v_separation", 8)
	v.add_child(_fin_stats)
	_fin_eleccion = _texto("", 14, AMBAR, true)
	v.add_child(_fin_eleccion)
	_fin_logros = _columna(8)
	_fin_logros.visible = false
	v.add_child(_fin_logros)
	var botones := HFlowContainer.new()
	botones.alignment = FlowContainer.ALIGNMENT_END
	botones.add_theme_constant_override("h_separation", 8)
	botones.add_theme_constant_override("v_separation", 8)
	v.add_child(botones)
	botones.add_child(_boton("Volver al título", "title"))
	_fin_guarda = _boton("Guardar elenco", "elenco_guardar_fin")
	_fin_guarda.visible = false
	botones.add_child(_fin_guarda)
	_fin_otra = _boton("Jugar de nuevo", "again", true)
	botones.add_child(_fin_otra)
	_fin_sigue = _boton("Seguir", "onward", true)
	_fin_sigue.visible = false
	botones.add_child(_fin_sigue)


func _armar_ayuda() -> void:
	var r := _pantalla(560)
	_ayuda = r[0]
	_cerrar_al_tocar_afuera(_ayuda, close_help)
	var v: VBoxContainer = r[1]
	v.add_child(_texto("Cómo se juega", 22))
	# en una pantalla baja el texto no entra: se desliza
	_ayuda_rollo = ScrollContainer.new()
	_ayuda_rollo.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(_ayuda_rollo)
	_ayuda_txt = _texto("", 15, TINTA, true)
	_ayuda_txt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ayuda_rollo.add_child(_ayuda_txt)
	var cerrar := _boton("Entendido", "", true)
	cerrar.size_flags_horizontal = Control.SIZE_SHRINK_END
	cerrar.pressed.connect(close_help)
	v.add_child(cerrar)


func _armar_titulo() -> void:
	var r := _pantalla(420, 0.35)
	_titulo = r[0]
	_titulo_medidas = _pantallas[-1]
	_titulo_cols = BoxContainer.new()
	_titulo_cols.vertical = true
	r[1].add_child(_titulo_cols)
	var v := _columna(6)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_titulo_cols.add_child(v)
	# las campañas: el juego es un contenedor, se elige cuál jugar
	var camps := _fila(6)
	v.add_child(camps)
	camps.add_child(_texto("CAMPAÑA", 11, TENUE))
	for par in [["lastre", "Lastre"], ["cimbel", "Cimbel"]]:
		var bc := _boton(par[1], "camp_" + par[0])
		bc.add_theme_font_size_override("font_size", 13)
		camps.add_child(bc)
		_btn_camp[par[0]] = bc
	# y, dentro de la campaña, el capítulo
	_fila_caps = HFlowContainer.new()
	_fila_caps.add_theme_constant_override("h_separation", 6)
	_fila_caps.add_theme_constant_override("v_separation", 6)
	_fila_caps.visible = false
	v.add_child(_fila_caps)
	_fila_caps.add_child(_texto("CAPÍTULO", 11, TENUE))
	for i in 9:
		var bk := _boton(str(i + 1), "cap_%d" % i)
		bk.add_theme_font_size_override("font_size", 13)
		_fila_caps.add_child(bk)
		_btn_cap.append(bk)
	# y con qué elenco: ninguno (la campaña) o uno de los guardados
	_fila_elencos = HFlowContainer.new()
	_fila_elencos.add_theme_constant_override("h_separation", 6)
	_fila_elencos.add_theme_constant_override("v_separation", 6)
	_fila_elencos.visible = false
	v.add_child(_fila_elencos)
	_fila_elencos.add_child(_texto("ELENCO", 11, TENUE))
	v = _columna(6)
	_titulo_cols.add_child(v)
	_titulo_ante = _texto("CAPÍTULO 1", 12, ORO)
	v.add_child(_titulo_ante)
	_titulo_nombre = _texto("LASTRE", 60)
	v.add_child(_titulo_nombre)
	_titulo_sub = _texto("La Poda", 22, TENUE)
	v.add_child(_titulo_sub)
	_titulo_txt = _texto("", 15, TINTA, true)
	v.add_child(_titulo_txt)
	_titulo_nota = _texto("", 13, AMBAR, true)
	_titulo_nota.visible = false
	v.add_child(_titulo_nota)
	var hueco := Control.new()
	hueco.custom_minimum_size.y = 4
	v.add_child(hueco)
	var b := HFlowContainer.new()
	b.add_theme_constant_override("h_separation", 8)
	b.add_theme_constant_override("v_separation", 8)
	v.add_child(b)
	_btn_empezar = _boton("Empezar", "start", true)
	b.add_child(_btn_empezar)
	_btn_continuar = _boton("Continuar", "continue")
	b.add_child(_btn_continuar)
	b.add_child(_boton("Cómo se juega", "howto"))
	_btn_elencos = _boton("Elencos", "elencos")
	b.add_child(_btn_elencos)
	_btn_logros = _boton("Logros", "logros")
	b.add_child(_btn_logros)
	_btn_mando = _boton("", "pad")                          # va con su dibujo: con la palabra no entra en el renglón
	_btn_mando.custom_minimum_size = Vector2(46, 40)
	_btn_mando.tooltip_text = "Configurar el mando"
	_btn_mando.draw.connect(func(): IconoMenu.dibujar(_btn_mando, "mando", _btn_mando.size / 2, 13, TINTA))
	_btn_mando.visible = false
	b.add_child(_btn_mando)


# Los textos de cada campaña en la pantalla de título, capítulo por capítulo.
const TITULOS := {
	"lastre": [
		["CAPÍTULO 1", "LASTRE", "La Poda", "El Consejo está soltando la celda de los Aljibes con su gente adentro. Sacá a Cayo, a Lena y a los vecinos antes de que el suelo se termine."]],
	"cimbel": [
		["CAPÍTULO 1", "CIMBEL", "El quinto golpe", "Un golpe sacude la nave: algo abrió el casco de la sala trasera y está entrando. Hay que limpiar la sala y sellar las cuatro aberturas, o retirarse por el pasillo y darla por perdida."],
		["CAPÍTULO 2", "CIMBEL", "Deshielo", "En la sala de relevo duerme el resto de la tripulación, y el capitán manda despertar a dos. En pleno deshielo se corta la luz y el enjambre sale de los conductos: hay que plantarse en la tarima del centro, cuidar las cápsulas mientras dura el deshielo y después limpiar la sala. De esta sala no hay retirada."],
		["CAPÍTULO 3", "CIMBEL", "La última cosecha", "Suena una alarma que nadie había oído: la plaga entró en la sala de agricultura, la que da de comer a toda la nave. Hay que elegir qué canteros defender, cuáles cosechar y cuáles quemar, y llevar la comida a la antesala antes de que no quede nada que salvar."],
		["CAPÍTULO 4", "CIMBEL", "La garganta", "El perforador que arrasó la sala de agricultura va por dentro de la nave, derecho a la bodega, y a su paso raja el casco. Cuatro lo persiguen por el túnel en el carro de la cosecha, soldando grietas a la carrera. Al fondo, en la antesala de la bodega, hay que hacer que se estrelle: es la única forma de que abra la coraza."],
		["CAPÍTULO 5", "CIMBEL", "Puertas adentro", "Turno franco en la cubierta central. La tripulación come en el comedor, a puertas cerradas, y en algún lugar de la cubierta, a oscuras, hay suministros para lo que viene. Hay que abrir compuertas para encontrarlos, y por cada compuerta abierta puede entrar el enjambre que corre por los pasillos. Mientras tanto, alguien falta a la mesa."],
		["CAPÍTULO 6", "CIMBEL", "El mismo cable", "Las grietas de la bodega no se pueden cerrar desde adentro: hay que salir al casco, y el casco está cubierto de enjambre. Afuera no hay peso: cualquier golpe puede sacar a alguien de la nave, así que se sale de a dos y atados. El capitán va en el mismo cable que quien más preguntas tiene, con la radio abierta y todos escuchando."],
		["CAPÍTULO 7", "CIMBEL", "Todos arriba", "Hace falta gente, y en la sala de relevo ya no queda nadie. Pero la gente de la bodega dormía aparte: abajo, en la cubierta de carga, sin calefacción. El enjambre también está ahí, congelado. Bajan unos pocos, sin el capitán ni el primer oficial: el calor de cada uno es lo que lo despierta. Se sube por el montacargas, que está al fondo de todo."],
		["CAPÍTULO 8", "CIMBEL", "La sacudida", "El enjambre se prendió del casco en racimos, y la nave se quedó sin gravedad. Desde el puente todavía se la puede descargar de golpe, hacia un lado o hacia el otro: cada dos turnos, una pared pasa a ser el piso y cae todo lo que no esté agarrado. Así se les puede tirar encima el peso de los suyos, por las compuertas abiertas."],
		["CAPÍTULO 9", "CIMBEL", "Mantener encendido", "Ibarra pone sobre la mesa lo que encontró y pide que se abra la bóveda. Lo que conteste el capitán decide quién se levanta de la mesa y de qué lado se para. Después hay que elegir a quién seguir, y pelear contra la gente con la que se hizo todo el viaje, con el enjambre adentro de la nave."]]
}


# El capítulo 6, si a salir llega uno solo.
const TITULO_A_SOLAS := "Las grietas de la bodega no se pueden cerrar desde adentro: hay que salir al casco, y el casco está cubierto de enjambre. Afuera no hay peso: cualquier golpe puede sacar a alguien de la nave, y no queda nadie que sostenga el cable. Habrá que arreglarse con lo que haya en el taller."

func titulo_a_solas() -> void:
	_titulo_txt.text = TITULO_A_SOLAS


# Qué campaña y qué capítulo muestra la pantalla de título (y con qué textos sigue la
# interfaz). cuantos: los capítulos que tiene la campaña. nota: con qué tripulación arranca.
func set_campaign(id: String, cap: int = 0, cuantos: int = 1, nota: String = "") -> void:
	campania = id
	var lista: Array = TITULOS.get(id, TITULOS.lastre)
	capitulo = clampi(cap, 0, lista.size() - 1)
	var t: Array = lista[capitulo]
	_titulo_ante.text = t[0]
	_titulo_nombre.text = t[1]
	_titulo_sub.text = t[2]
	_titulo_txt.text = t[3]
	_titulo_nota.text = nota
	_titulo_nota.visible = nota != ""
	for k in _btn_camp:
		_ficha_de_titulo(_btn_camp[k], k == id)
	_fila_caps.visible = cuantos > 1
	for i in _btn_cap.size():
		var b: Button = _btn_cap[i]
		b.visible = i < cuantos and i < lista.size()
		if b.visible:
			b.text = "%s · %s" % [str(lista[i][0]).get_slice(" ", 1), lista[i][2]]
			_ficha_de_titulo(b, i == capitulo)


# Una ficha de la pantalla de título (una campaña, un capítulo): dorada si es la elegida.
func _ficha_de_titulo(b: Button, elegida: bool) -> void:
	for estado in ["normal", "hover", "pressed", "focus"]:
		var caja := _caja(Color(ORO, 0.2) if elegida else Color(1, 1, 1, 0.05 if estado == "normal" else 0.12), Color(ORO, 0.85) if elegida else FILO, 3, 5)
		caja.content_margin_left = 10
		caja.content_margin_right = 10
		b.add_theme_stylebox_override(estado, caja)
	b.add_theme_color_override("font_color", Color("f1dcae") if elegida else TENUE)


# La campaña de la nave: otros carteles.
func _nave() -> bool:
	return state.has("kind")


# Acomoda los anchos al tamaño de la pantalla: lo mismo sirve para una ventana de
# escritorio que para un teléfono, apaisado o vertical.
func _acomodar() -> void:
	var w := _raiz.size.x
	var h := _raiz.size.y
	if w <= 0 or h <= 0:
		return
	var libre := w - 2 * MARGEN
	var chica := w < 600 or h < 520
	for p in _pantallas:
		var col: VBoxContainer = p.v
		col.custom_minimum_size.x = minf(p.ancho, libre - 40)
	_retrato.custom_minimum_size = Vector2(56, 56) if chica else Vector2(68, 68)
	_nombre.add_theme_font_size_override("font_size", 16 if chica else 18)
	_dlg.custom_minimum_size = Vector2(minf(780, libre), 0)
	_dlg_retrato.custom_minimum_size = Vector2(92, 112) if chica else Vector2(132, 158)
	_dlg_txt.custom_minimum_size.y = 66 if chica else 80
	_dlg_txt.add_theme_font_size_override("font_size", 16 if chica else 17)
	_titulo_nombre.add_theme_font_size_override("font_size", 46 if chica else 60)
	_acomodar_titulo(w, h)
	_fin_titulo.add_theme_font_size_override("font_size", 32 if chica else 40)
	_fin_stats.columns = 2 if w < 520 else 4
	for c in _pron_caras:
		var cab: HBoxContainer = c.cab
		cab.custom_minimum_size.x = minf(168, (libre - 20 - 64 - 20) / 2)
	_pron_nota.custom_minimum_size.x = minf(340, libre - 24)
	_marcador.chica = chica
	_marcador_dos.chica = chica
	_plano.chica = chica
	_acomodar_ayuda()
	_acomodar_logros()
	_acomodar_elencos()
	_acomodar_aviso()
	_acomodar_telon()
	_det.acomodar()
	_nombrar_teclas()


# La pantalla de título entera, con sus botones, tiene que entrar siempre. En una baja (un
# teléfono apaisado) va en dos columnas: a la izquierda qué se juega, con su texto, y a la
# derecha el nombre y los botones.
func _acomodar_titulo(w: float, h: float) -> void:
	var dos := h < 720 and w >= 700
	var columnas := _titulo_cols.get_children()
	_titulo_cols.vertical = not dos
	_titulo_cols.add_theme_constant_override("separation", 26 if dos else 12)
	columnas[1].custom_minimum_size.x = 284.0 if dos else 0.0
	_titulo_medidas.v.custom_minimum_size.x = minf(780.0 if dos else float(_titulo_medidas.ancho), w - 2 * MARGEN - 40)
	var va: Node = columnas[0] if dos else columnas[1]
	if _titulo_txt.get_parent() != va:
		_titulo_txt.reparent(va, false)
		if not dos:
			va.move_child(_titulo_txt, _titulo_sub.get_index() + 1)
	_titulo_txt.add_theme_font_size_override("font_size", 13 if h < 520 else (14 if w < 600 else 15))


# El texto de la ayuda va en un rollo, y un rollo no sabe cuánto mide lo que lleva: acá se
# le da un alto calculado con la letra, que _afinar_ayuda corrige con el de verdad.
func _acomodar_ayuda() -> void:
	var ancho: float = minf(560, _raiz.size.x - 2 * MARGEN - 40)
	var renglon := _fuente.get_height(15)
	var renglones := roundi(_fuente.get_multiline_string_size(_ayuda_txt.text, HORIZONTAL_ALIGNMENT_LEFT, ancho - 2, 15).y / renglon)
	var alto: float = renglones * (renglon + _ayuda_txt.get_theme_constant("line_spacing")) + 8
	_ayuda_rollo.custom_minimum_size = Vector2(ancho, minf(alto, _tope_ayuda()))
	if _ayuda.visible:
		_afinar_ayuda.call_deferred()


func _tope_ayuda() -> float:
	return maxf(80, _raiz.size.y - 2 * MARGEN - 150)


# Con la pantalla ya acomodada, la etiqueta sabe cuántos renglones ocupa.
func _afinar_ayuda() -> void:
	if _ayuda.visible and _ayuda_txt.size.x > 0:
		_ayuda_rollo.custom_minimum_size.y = minf(_ayuda_txt.get_minimum_size().y + 4, _tope_ayuda())


# ---------- retratos ----------

# De quién es la cara: la de una cápsula es la de quien duerme adentro.
static func cara_de(u: Dictionary) -> String:
	if u.get("cosa", false) and u.has("wakes") and str(u.look) == "capsula":
		return "capsula_" + str(u.wakes.id)
	if u.has("coraza"):                                     # el perforador mayor: la misma cara, que es el mismo bicho
		return "perforador"
	return str(u.look)


# El retrato de un personaje: la lámina de origami de quien la tenga, o el busto de su miniatura.
# gesto: otra cara del mismo personaje ("alegre"), si la tiene; si no, la de siempre.
func retrato(look: String, gesto := "") -> Texture2D:
	if gesto != "" and ResourceLoader.exists("res://art/retratos/%s-%s.webp" % [look, gesto]):
		look += "-" + gesto
	if not _retratos.has(look):
		var ruta := "res://art/retratos/%s.webp" % look
		_retratos[look] = load(ruta) if ResourceLoader.exists(ruta) else load("res://art/retratos/civilA.webp")
	return _retratos[look]


# ---------- estado ----------

static func _plural(n: int, uno: String, varios: String) -> String:
	return "%d %s" % [n, uno if n == 1 else varios]


# El estado de la partida, para lo que se muestre de acá en más. Refresca la ficha abierta.
func sync(s: Dictionary) -> void:
	state = s
	_ver_marcador()
	if shown != null:
		show_unit(s, shown)
	if _meta.visible:
		_llenar_objetivo(s)


# ---------- ficha de unidad ----------

# Abre la mini ficha de una unidad, o la cierra con null. Dónde va lo dice place_unit.
func show_unit(s: Dictionary, u) -> void:
	if u == null:
		shown = null
		_ficha.visible = false
		_ficha_apretada = false
		_ficha_capa.queue_redraw()
		return
	if shown == null or not is_same(shown, u):
		stats_open = false                              # cada ficha nueva arranca plegada
	shown = u
	var w = Game.weapon_of(u)
	var color: Color = TEAM_COLOR[u.team]
	_retrato.texture = retrato(cara_de(u))
	_marco.add_theme_stylebox_override("panel", _caja(Color(color, 0.1), Color(color, 0.55), 3, 2))
	_nombre.text = u.name
	_nombre.add_theme_color_override("font_color", color)
	_nivel.text = "Nv %d" % int(u.lvl) if u.has("lvl") else ""
	_nivel.visible = u.has("lvl")
	_xp_fila.visible = u.has("xp")              # solo quien junta experiencia
	if u.has("xp"):
		_xp_barra.value = u.xp
		_xp_txt.text = "exp %d" % int(u.xp)
	var r: float = float(u.hp) / u.maxhp
	_pv_barra.visible = not u.has("robot")                   # no tiene vida que cuidar: en su lugar, lo que lleva
	_pv_barra.value = r * 100
	_pv_barra.add_theme_stylebox_override("fill", _caja(VERDE if r > 0.5 else (AMBAR if r > 0.25 else ROJO), Color.TRANSPARENT, 2, 0, 0))
	_pv.text = "%d/%d" % [u.hp, u.maxhp] if not u.has("robot") else "Espuma: %s" % _plural(int(s.robot.repuesto), "carga", "cargas")
	_arma_icono.icono = Arma.de(w)                      # el arma, solo su símbolo: el alcance se ve en el mapa
	_arma_icono.color = color.lerp(Color.WHITE, 0.55)
	_arma_icono.fondo = Color(color, 0.2)
	_ficha_ver.visible = not u.has("cosa")
	var numeros := [u.str, u.skl, u.spd, u.def - (2 if u.noShield else 0), u.mov]
	for i in 5:
		_stats[i].text = str(numeros[i])
	# el estado que cambia las cuentas y no se ve en el tablero
	var marcas := []
	if Game.frozen(u):
		marcas.append("Congelado · hielo %d/%d" % [int(u.hielo.n), int(u.hielo.max)])
	elif Game.dizzy(s, u) and u.team == "player":
		marcas.append("Recién despierta")
	elif u.stun > 0:
		marcas.append("Aturdido" if _nave() else "En el suelo (%d)" % u.stun)
	if u.noShield:
		marcas.append("Sin escudo")
	if u.wet and w != null and w.type == "arco":
		marcas.append("Cuerda mojada")
	if u.has("robot"):
		marcas.append("Su cable llega a %d casillas" % int(s.robot.alcance))
	_marcas.text = " · ".join(marcas)
	_marcas.visible = not marcas.is_empty()
	# las insignias de lo que aprendió
	sin_globo()
	for viejo in _habs.get_children():
		_habs.remove_child(viejo)
		viejo.queue_free()
	for id in Game.skills_of(u):
		_habs.add_child(Insignia.new(str(id), 34))
	_habs.visible = _habs.get_child_count() > 0
	_detalle.visible = stats_open


# La mini ficha está a la vista (puede haber una unidad elegida y la ficha tapada: ver place_unit).
func unit_open() -> bool:
	return _ficha.visible


# Lo que mide la mini ficha, con su punta.
func unit_size() -> Vector2:
	return _ficha.get_combined_minimum_size() + Vector2(0, PUNTA + 1)


# Lo que ocupa ahora en la pantalla; vacío si no se ve.
func unit_rect() -> Rect2:
	return _ficha_lugar if shown != null and _ficha.visible else Rect2()


# Despliega o pliega los cinco números de la mini ficha.
func toggle_stats() -> void:
	if shown == null:
		return
	stats_open = not stats_open
	_detalle.visible = stats_open
	_son("pagina")


# Un toque sobre la mini ficha despliega o pliega sus números. Si quien manda dice que ese
# punto es para el mapa (hay debajo una casilla a la que la pieza puede ir), lo deja pasar.
func _toque_en_ficha(e: InputEvent) -> void:
	if e is InputEventMouseMotion:                          # al pasar por una insignia, lo que hace
		for i in _habs.get_children():
			if _habs.is_visible_in_tree() and i.get_global_rect().has_point(e.global_position):
				var r: Rect2 = i.get_global_rect()                    # el globo, afuera de la ficha: que no la tape
				var f := _ficha.get_global_rect()
				globo(i.habilidad, Rect2(r.position.x, f.position.y, r.size.x, f.size.y))
				return
		sin_globo()
		return
	if not (e is InputEventMouseButton) or e.button_index != MOUSE_BUTTON_LEFT:
		return
	if e.pressed:
		_ficha_apretada = not (cede.is_valid() and cede.call(e.global_position))
		if _ficha_apretada:
			_ficha_desde = e.global_position
			_ficha.accept_event()
	elif _ficha_apretada:
		_ficha_apretada = false
		_ficha.accept_event()
		if e.global_position.distance_to(_ficha_desde) < 14:        # un toque, no un arrastre
			toggle_stats()


# Pone la mini ficha sobre su unidad. ancla: [x del centro, y de arriba de su barra de
# vida, y del pie de su casilla], en la pantalla; vacío si la unidad no se ve. Va encima
# y centrada; si arriba no entra, debajo; y siempre dentro de la pantalla. Con tapada se
# esconde sin olvidar a quién muestra. Con tenue el fondo se aclara para que se vea el
# tablero de atrás (la pieza elegida todavía puede ir a esas casillas).
func place_unit(ancla: Array, tapada: bool = false, tenue: bool = false) -> void:
	if shown == null:
		return
	var ver: bool = not tapada and ancla.size() >= 3
	if ver != _ficha.visible:
		if ver:
			_aparecer(_ficha)
		else:
			_ficha.visible = false
			_ficha_apretada = false
		_ficha_capa.queue_redraw()
	if not ver:
		return
	var alfa := 0.72 if tenue else 1.0
	if _ficha.self_modulate.a != alfa:
		_ficha.self_modulate.a = alfa
		_ficha_capa.queue_redraw()
	var tam := _raiz.size
	var m := _ficha.get_combined_minimum_size()
	var cx: float = ancla[0]
	var x := clampf(roundf(cx - m.x / 2), MARGEN, maxf(MARGEN, tam.x - m.x - MARGEN))
	var arriba := roundf(ancla[1] - PUNTA - 1 - m.y)
	var debajo := roundf(ancla[2] + PUNTA + 1)
	var tope := maxf(MARGEN, tam.y - m.y - MARGEN)
	var y := arriba
	var hacia_abajo := true                             # la punta, hacia la unidad
	if arriba < MARGEN and debajo <= tope:
		y = debajo
		hacia_abajo = false
	y = clampf(y, MARGEN, tope)
	var punta := []
	if y == (arriba if hacia_abajo else debajo) and cx >= x + 14 and cx <= x + m.x - 14:
		punta = [roundf(cx), y + m.y if hacia_abajo else y, hacia_abajo]
	var lugar := Rect2(x, y, m.x, m.y)
	if lugar != _ficha_lugar or punta != _ficha_punta:
		_ficha_lugar = lugar
		_ficha_punta = punta
		_ficha_margen.add_theme_constant_override("margin_left", int(x))
		_ficha_margen.add_theme_constant_override("margin_top", int(y))
		_ficha_capa.queue_redraw()


# La punta de la mini ficha: un triángulo del color del panel, con su filo, que tapa el
# borde por donde sale.
func _dibujar_punta() -> void:
	if not _ficha.visible or _ficha_punta.is_empty():
		return
	var x: float = _ficha_punta[0]
	var y: float = _ficha_punta[1]
	var k := 1.0 if _ficha_punta[2] else -1.0
	var a := Vector2(x - PUNTA, y - k)
	var b := Vector2(x + PUNTA, y - k)
	var c := Vector2(x, y + k * (PUNTA - 1))
	var velo: float = _ficha.modulate.a
	_punta_velo = velo
	_ficha_capa.draw_colored_polygon(PackedVector2Array([a, b, c]), Color(FONDO, FONDO.a * _ficha.self_modulate.a * velo))
	_ficha_capa.draw_line(a, c, Color(FILO, FILO.a * velo), 1.0, true)
	_ficha_capa.draw_line(b, c, Color(FILO, FILO.a * velo), 1.0, true)


# ---------- menú ----------

# Abre el menú. items: [{ id, label, corto? (el nombre bajo la ficha; si no, label), nota?
# (un dato chico debajo; "Sí" y "No" son una luz prendida o apagada en la ficha), color?
# (el de la nota), dato? (otro dato chico, que no cuenta como nota), icono? (si no, el de
# su id) }]. cabecera: los trozos de un renglón chico
# de estado, cada uno [texto, color]. Al elegir una entrada llama a on_pick(id).
func show_menu(items: Array, on_pick: Callable, cabecera: Array = [], elegido: int = 0) -> void:
	for c in _menu_caja.get_children():
		_menu_caja.remove_child(c)
		c.queue_free()
	for c in _menu_cab.get_children():
		_menu_cab.remove_child(c)
		c.queue_free()
	_menu_items = []
	_al_elegir = on_pick
	for i in cabecera.size():
		var trozo: Array = cabecera[i]
		if i > 0:
			_menu_cab.add_child(_con_contorno(_texto("·", 12, TENUE)))
		_menu_cab.add_child(_con_contorno(_texto(trozo[0], 12, trozo[1])))
	_menu_sangria.visible = not cabecera.is_empty()
	# cada cuánto va una ficha: lo justo para que los nombres no se pisen
	var paso := 70.0
	var con_nota := false
	var anchos := []                                    # de cada rótulo: [normal, elegido]
	for it in items:
		var rotulo: String = it.get("corto", it.label)
		anchos.append([_ancho_de(rotulo, 12), _fuente_fuerte.get_string_size(rotulo, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x])
		var nota: String = it.get("nota", "")
		if (nota != "" and nota != "Sí" and nota != "No") or it.get("dato", "") != "":
			con_nota = true
	for i in anchos.size() - 1:
		paso = maxf(paso, maxf(anchos[i][1] + anchos[i + 1][0], anchos[i][0] + anchos[i + 1][1]) / 2 + 10)
	paso = minf(roundf(paso), 100.0)
	_menu_caja.ancho_max = _raiz.size.x - 2 * MARGEN - 20
	for i in items.size():
		var it: Dictionary = items[i]
		var id: String = it.id
		var nota: String = it.get("nota", "")
		var b: Button = FichaHex.new()
		b.icono = it.get("icono", IconoMenu.DE.get(id, ""))
		b.rotulo = it.get("corto", it.label)
		b.apagada = id == "cancel" or it.get("gris", false)
		b.gris = it.get("gris", false)
		b.paso = paso
		b.con_nota = con_nota
		b.fuente = _fuente
		b.fuente_fuerte = _fuente_fuerte
		b.claro = claro
		if nota == "Sí" or nota == "No":
			b.estado = "si" if nota == "Sí" else "no"
		elif nota != "":
			b.nota = nota
			if it.has("color"):
				b.nota_color = it.color
		elif it.get("dato", "") != "":
			b.nota = it.dato
		b.pressed.connect(func(): elegir_menu(id))
		# el resaltado sigue al ratón, pero solo cuando se mueve: no le gana al teclado
		b.gui_input.connect(func(e: InputEvent):
			if e is InputEventMouseMotion and _menu_i != i:
				_menu_i = i
				_marcar_menu())
		_menu_caja.add_child(b)
		_menu_items.append({"id": id, "boton": b, "texto": it.label, "nota": nota})
	_menu_i = clampi(elegido, 0, maxi(0, _menu_items.size() - 1))
	_marcar_menu()
	if not _menu.visible:
		_aparecer(_menu)


# Sin panel detrás, la letra lleva contorno.
func _con_contorno(l: Label) -> Label:
	l.add_theme_constant_override("outline_size", 5)
	l.add_theme_color_override("font_outline_color", Tema.contorno())
	return l


# Los menús y el marcador, en modo claro o en oscuro. Un menú abierto toma el modo la
# próxima vez que se arma (el del mapa se rearma al elegir la entrada que lo cambia).
func set_claro(v: bool) -> void:
	claro = v
	_menu_caja.claro = claro
	_marcador.claro = claro
	_marcador_dos.claro = claro
	_plano.claro = claro
	for it in _menu_items:
		it.boton.claro = claro


func hide_menu() -> void:
	_menu.visible = false


func menu_open() -> bool:
	return _menu.visible


func menu_index() -> int:
	return _menu_i


# La ficha elegida se ve clara, más grande y con su aro.
func _marcar_menu() -> void:
	for i in _menu_items.size():
		_menu_items[i].boton.elegida = i == _menu_i
	if al_apuntar.is_valid() and not _menu_items.is_empty():
		al_apuntar.call(str(_menu_items[_menu_i].id))


# con el menú abierto, las flechas eligen la opción
func _son(nombre: String, db: float = 0.0, tono: float = 1.0) -> void:
	if sonar.is_valid():
		sonar.call(nombre, db, tono)


func mover_menu(paso: int) -> void:
	if _menu_items.is_empty():
		return
	_son("cursor")
	_menu_i = posmod(_menu_i + paso, _menu_items.size())
	_marcar_menu()


func elegir_menu(id = null) -> void:
	if not _menu.visible or _menu_items.is_empty():
		return
	var cual: String = _menu_items[_menu_i].id if id == null else id
	if _al_elegir.is_valid():
		_al_elegir.call(cual)


# Coloca el menú junto a una casilla (cx, cy: arriba de la cabeza de quien la ocupa; tile:
# cuánto mide la casilla en pantalla). El riel va debajo de la pieza, centrado; si ahí no
# entra, encima, y si no a un costado: el primer lugar donde entra sin tapar la mini ficha.
func place_menu(cx: float, cy: float, tile: float) -> void:
	if not _menu.visible:
		return
	var tam := _raiz.size
	var m := _menu.get_combined_minimum_size()
	var tope := Vector2(maxf(MARGEN, tam.x - m.x - MARGEN), maxf(MARGEN, tam.y - m.y - MARGEN))
	var ficha := _ficha_lugar.grow(6)
	var debajo := cy + tile * 1.66 + 4                  # pasado el pie de la pieza
	var encima := cy - m.y - tile * 0.12
	var al_lado := cy - m.y / 2 + tile * 0.8
	if _ficha.visible:
		# la mini ficha está encima (o debajo) de la pieza: el riel va del otro lado, o pasada la ficha
		if ficha.get_center().y < cy + tile:
			encima = minf(encima, ficha.position.y - m.y)
		else:
			debajo = maxf(debajo, ficha.end.y)
	var al_medio := clampf(roundf(cx - m.x / 2), MARGEN, tope.x)
	var lugares := [
		Vector2(al_medio, debajo), Vector2(al_medio, encima),
		Vector2(cx + tile * 0.7, al_lado), Vector2(cx - tile * 0.7 - m.x, al_lado)]
	var p := Vector2(-1, -1)
	for l in lugares:
		var entra: bool = l.x >= MARGEN and l.x <= tope.x and l.y >= MARGEN and l.y <= tope.y
		if entra and not (_ficha.visible and ficha.intersects(Rect2(l, m))):
			p = l
			break
	if p.x < 0:
		# no entra en ningún lado: debajo, hasta donde se pueda, y corrido de la ficha
		p = Vector2(al_medio, clampf(debajo, MARGEN, tope.y))
		if _ficha.visible and ficha.intersects(Rect2(p, m)):
			p.y = clampf(ficha.end.y if ficha.end.y <= tope.y else ficha.position.y - m.y, MARGEN, tope.y)
	_menu_margen.add_theme_constant_override("margin_left", roundi(p.x))
	_menu_margen.add_theme_constant_override("margin_top", roundi(p.y))


# ---------- pronóstico ----------

func show_forecast(a: Dictionary, d: Dictionary, f: Dictionary, note: String, on_ok: Callable, on_back: Callable) -> void:
	_pron_contra.text = "contra"
	_pron_ok.text = "Atacar"
	_pron_filas.golpe[1].text = "Daño"
	for c in _pron_filas.acierto:
		c.visible = true
	_lado(0, a, f.out, f.back)
	_lado(1, d, f.back, f.out)
	_pron_nota.text = note
	_pron_nota.visible = note != ""
	_al_ok = on_ok
	_al_volver = on_back
	if not _pron.visible:
		_aparecer(_pron)


# Un lado del pronóstico: lo que hace (st) y lo que recibe (otro).
func _lado(lado: int, u: Dictionary, st, otro) -> void:
	var c: Dictionary = _pron_caras[lado]
	c.retrato.texture = retrato(cara_de(u))
	c.nombre.text = "Cápsula" if u.has("cosa") else u.name      # de quién es lo dice la nota: el nombre entero no entra
	c.nombre.add_theme_color_override("font_color", TEAM_COLOR[u.team])
	c.arma.icono = Arma.de(Game.weapon_of(u))
	c.arma.color = TEAM_COLOR[u.team].lerp(Color.WHITE, 0.55)
	c.arma.fondo = Color(TEAM_COLOR[u.team], 0.2)
	var total: int = mini(u.hp, otro.dmg * otro.times) if otro != null and not otro.get("burbuja", false) else 0
	c.pv.text = "%d → %d" % [u.hp, u.hp - total] if total > 0 else str(u.hp)
	c.pv.add_theme_color_override("font_color", ROJO if total >= u.hp else TINTA)
	if st != null and st.get("burbuja", false):             # del otro lado hay una burbuja: no le hace nada
		c.golpe.text = "0"
		c.golpe.add_theme_color_override("font_color", Color("c9b8ff"))
		c.acierto.text = "burbuja"
		c.acierto.add_theme_color_override("font_color", Color("c9b8ff"))
	elif st != null:
		c.golpe.text = "%d%s" % [st.dmg, " ×2" if st.times == 2 else ""]
		c.golpe.add_theme_color_override("font_color", VERDE if st.tri > 0 else (ROJO if st.tri < 0 else TINTA))
		c.acierto.text = "%d%%" % st.hit
		c.acierto.add_theme_color_override("font_color", TINTA)
	else:
		for l in [c.golpe, c.acierto]:
			l.text = "—"
			l.add_theme_color_override("font_color", TENUE)


# Lo mismo que el pronóstico de un combate, para una cura (o una dosis de adrenalina): a
# quién, cuánta vida le devuelve y cómo queda. Hay que confirmarla aunque haya un solo
# compañero a mano.
func show_cure(a: Dictionary, d: Dictionary, amount: int, como: String, note: String, on_ok: Callable, on_back: Callable) -> void:
	var propia := is_same(a, d)
	var dosis := como == "adre"
	_pron_contra.text = ("se aplica" if dosis else "se cura") if propia else ("aplica a" if dosis else "cura a")
	_pron_ok.text = "Aplicar" if dosis else "Curar"
	_pron_filas.golpe[1].text = "Adrenalina" if dosis else "Cura"
	for c in _pron_filas.acierto:
		c.visible = false
	_lado(0, a, null, null)
	_lado(1, d, null, null)
	var ca: Dictionary = _pron_caras[0]
	var cd: Dictionary = _pron_caras[1]
	ca.golpe.text = ""
	ca.pv.text = "" if propia else str(a.hp)
	cd.pv.text = "%d → %d" % [d.hp, d.hp + amount]
	cd.pv.add_theme_color_override("font_color", VERDE)
	cd.golpe.text = "+%d" % amount
	cd.golpe.add_theme_color_override("font_color", VERDE)
	_pron_nota.text = note
	_pron_nota.visible = note != ""
	_al_ok = on_ok
	_al_volver = on_back
	if not _pron.visible:
		_aparecer(_pron)


# Lo mismo, para lo que no cambia la vida de nadie: la burbuja láser de la operadora ("burb"), el
# señuelo ("cebo") y el gancho del contramaestre ("traer"). Lo que hace lo dice la nota.
const APOYOS := {"burb": ["cubre a", "se cubre", "Cubrir", "Burbuja", Color("c9b8ff")], "cebo": ["rocía a", "se rocía", "Rociar", "Señuelo", AMBAR],
	"traer": ["trae a", "", "Traer", "Gancho", Color("ffa24d")]}

func show_apoyo(a: Dictionary, d: Dictionary, como: String, note: String, on_ok: Callable, on_back: Callable, valor: String = "1 turno") -> void:
	var dichos: Array = APOYOS[como]
	_pron_contra.text = dichos[1 if is_same(a, d) else 0]
	_pron_ok.text = dichos[2]
	_pron_filas.golpe[1].text = dichos[3]
	for c in _pron_filas.acierto:
		c.visible = false
	_lado(0, a, null, null)
	_lado(1, d, null, null)
	var ca: Dictionary = _pron_caras[0]
	var cd: Dictionary = _pron_caras[1]
	ca.golpe.text = ""
	ca.pv.text = str(a.hp)
	cd.pv.text = str(d.hp)
	cd.pv.add_theme_color_override("font_color", TINTA)
	cd.golpe.text = valor
	cd.golpe.add_theme_color_override("font_color", dichos[4])
	_pron_nota.text = note
	_pron_nota.visible = note != ""
	_al_ok = on_ok
	_al_volver = on_back
	if not _pron.visible:
		_aparecer(_pron)


func hide_forecast() -> void:
	_pron.visible = false


func forecast_open() -> bool:
	return _pron.visible


func confirmar_pronostico() -> void:
	if _pron.visible and _al_ok.is_valid():
		_al_ok.call()


# ---------- avisos ----------

# Un aviso corto arriba de la pantalla. Con ms se va solo; sin ms queda hasta que lo
# reemplace otro o se lo borre con toast(""). team le da el color del bando.
func toast(text: String, ms: float = 0.0, team: String = "") -> void:
	_aviso_pasos.visible = false
	_aviso_txt.text = text
	_aviso_txt.add_theme_color_override("font_color", TEAM_COLOR.get(team, TINTA))
	_aviso_resta = ms
	if text == "":
		_aviso.visible = false
		return
	_acomodar_aviso()
	if not _aviso.visible:
		_aparecer(_aviso)


# Un aviso que explica algo por partes: el título y, debajo, cada paso con su número, como en el objetivo.
# Sin ms, se queda hasta que se toque algo. numeros: si van numerados, o con la ficha vacía.
func carta(titulo: String, pasos: Array, ms: float = 0.0, numeros: bool = true) -> void:
	toast(titulo, ms)
	for c in _aviso_pasos.get_children():
		_aviso_pasos.remove_child(c)
		c.queue_free()
	for i in range(pasos.size()):
		var fila := HBoxContainer.new()
		fila.add_theme_constant_override("separation", 9)
		fila.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var ficha := Control.new()
		ficha.custom_minimum_size = Vector2(18, 20)
		ficha.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var n := str(i + 1) if numeros else ""
		ficha.draw.connect(func():
			var c := Vector2(9, 10)
			var r := 8.5 if n != "" else 4.5
			ficha.draw_colored_polygon(FichaHex.hexagono(c, r), Tema.ficha(claro))
			ficha.draw_polyline(FichaHex.hexagono(c, r, true), Tema.filo(claro, 0.6), 1.3, true)
			if n != "": ficha.draw_string(_fuente_fuerte, c + Vector2(-_fuente_fuerte.get_string_size(n, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x / 2.0, 4.0), n, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, TINTA))
		fila.add_child(ficha)
		var txt := _texto(str(pasos[i]), 14, TINTA, true)
		txt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		txt.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fila.add_child(txt)
		_aviso_pasos.add_child(fila)
	_aviso_txt.add_theme_color_override("font_color", ORO)
	_aviso_pasos.visible = true
	_acomodar_aviso()


# Lo que dice el aviso, entero.
func aviso_dicho() -> String:
	if not _aviso.visible: return ""
	var out := [_aviso_txt.text]
	if _aviso_pasos.visible:
		for f in _aviso_pasos.get_children(): out.append(f.get_child(1).text)
	return "\n".join(out)


func toast_open() -> bool:
	return _aviso.visible


# El aviso mide lo que su texto, hasta un tope; pasado el tope, se parte en renglones.
# Si centrado pisa al marcador, se centra en lo que queda libre a su izquierda.
func _acomodar_aviso() -> void:
	var libre := _raiz.size.x - 2 * MARGEN - 20
	var pasos: bool = _aviso_pasos.visible
	var tope := minf(600 if pasos else 560, libre)
	var natural := tope if pasos else _ancho_de(_aviso_txt.text, 14) + 2      # los pasos se parten en renglones: a lo ancho
	var corre := 0.0
	var baja := 52.0 if _jefe != null and _jefe.visible else 0.0      # debajo de la vida del perforador
	if _marcador != null and _marcador.visible:
		var ocupa: float = maxf(_marcador.get_combined_minimum_size().x, _marcador_dos.get_combined_minimum_size().x if _marcador_dos.visible else 0.0) + 12
		if pasos and libre - ocupa < 260:                       # en un teléfono parado no queda lugar al costado: abajo del objetivo
			baja = _marcador.get_combined_minimum_size().y + 8 + (_plano.get_combined_minimum_size().y + 8 if _plano.visible else 0.0)
		elif minf(natural + 20, tope + 20) > _raiz.size.x - 2 * (MARGEN + ocupa):
			corre = ocupa
			tope = minf(tope, maxf(160, libre - ocupa))
	_aviso_margen.add_theme_constant_override("margin_right", MARGEN + roundi(corre))
	_aviso_margen.add_theme_constant_override("margin_top", MARGEN + roundi(baja))
	_aviso_txt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if natural > tope or pasos else TextServer.AUTOWRAP_OFF
	_aviso_txt.custom_minimum_size.x = minf(natural, tope)


func _process(delta: float) -> void:
	if _aviso_resta > 0:
		_aviso_resta -= delta * 1000.0
		if _aviso_resta <= 0:
			_aviso.visible = false
	if _ficha.visible and _ficha.modulate.a != _punta_velo:
		_ficha_capa.queue_redraw()                      # la punta entra junto con la ficha
	_ver_foco()


# Cartel de fase: una banda que cruza la pantalla. Se queda hasta que el jugador siga
# (Espacio, Enter o un toque): antes se iba sola y no se llegaba a leer. Con espera_cartel
# apagado se va sola, como antes. Se puede esperar con await.
func banner(text: String, team: String, sub: String = "") -> void:
	var color: Color = BANNER_COLOR.get(team, ORO)
	_son("turno_guardia" if team == "enemy" else ("turno_vecinos" if team == "ally" else "turno"))
	_cartel_txt.text = text
	_cartel_txt.add_theme_color_override("font_color", color)
	_cartel_sub.text = sub
	_cartel_sub.visible = sub != ""
	_cartel_pie.visible = espera_cartel
	var banda := StyleBoxFlat.new()
	banda.bg_color = Color(0.03, 0.04, 0.06, 0.84)
	banda.border_color = Color(color, 0.7)
	banda.border_width_top = 1
	banda.border_width_bottom = 1
	banda.content_margin_top = 12
	banda.content_margin_bottom = 14
	banda.content_margin_left = 16
	banda.content_margin_right = 16
	_cartel.add_theme_stylebox_override("panel", banda)
	_cartel.visible = true
	var ms := (500.0 if reduced else 900.0) / speed
	_cartel.modulate.a = 0.0
	var t := create_tween()
	t.tween_property(_cartel, "modulate:a", 1.0, ms * 0.00018)
	if not espera_cartel:
		t.tween_interval(ms * 0.00064)
	await t.finished
	if espera_cartel:
		_cartel_espera = true
		_avanza = false
		var t0 := Time.get_ticks_msec()
		while true:
			await get_tree().process_frame
			if _avanza and Time.get_ticks_msec() - t0 >= 180:   # un toque que venía de antes no lo cierra
				break
			_avanza = false
		_avanza = false
		_cartel_espera = false
	t = create_tween()
	t.tween_property(_cartel, "modulate:a", 0.0, ms * 0.00018)
	await t.finished
	_cartel.visible = false


# Hay un cartel del medio esperando a que el jugador siga.
func banner_waiting() -> bool:
	return _cartel_espera


# ---------- diálogos ----------

func avanzar() -> void:
	if talking():
		_son("pagina")
	_avanza = true


func saltar() -> void:
	if talking():
		_son("pagina")
	_salta = true


# Muestra las líneas una por una. focus(line, u) mueve la cámara antes de cada una (y hace
# lo que pida su fx: ver src/data/nave2.js). Una línea sin texto es solo eso. Con el telón
# bajo, quien habla sale en grande, de un lado o del otro.
# Si el jugador saltó la última escena que se dijo.
func saltada() -> bool:
	return _salta


# Quien puede hablar en este capítulo sin tener una pieza que se mueva (voices, en los datos
# del capítulo): { id: { name, look } }. Lo llena main.gd.
var voces := {}

# Quién dice una línea: una unidad de la partida o, si no, una de esas voces.
func quien_habla(s: Dictionary, id) -> Variant:
	var u = Game.unit_by_id(s, id)
	if u == null:                                           # quien se quedó en el puente mientras los demás bajan
		for o in s.get("arriba", []):
			if str(o.id) == str(id):
				return o
	if u == null and voces.has(str(id)):
		var v: Dictionary = voces[str(id)]
		return {"id": str(id), "name": str(v.name), "look": str(v.get("look", id)), "team": "player", "alive": true, "voz": true}
	return u


func say(s: Dictionary, lines: Array, focus: Callable) -> void:
	_salta = false
	_dlg_saltar.visible = lines.filter(func(l): return str(l.get("text", "")) != "").size() >= 2
	var abierto := false
	for line in lines:
		if _salta:
			break
		var u = quien_habla(s, line.who) if line.has("who") else null
		var texto: String = str(line.get("text", ""))
		if texto == "":
			if focus.is_valid():
				await focus.call(line, u)
			continue
		var visto := false
		if not abierto and line.has("fx") and focus.is_valid():      # primero lo que pasa, y recién ahí el cuadro
			visto = true
			await focus.call(line, u)
		_dlg_retrato.texture = retrato(u.look, str(line.get("cara", ""))) if u != null else null
		_dlg_retrato.visible = u != null and not _telon.visible
		if not abierto:
			abierto = true
			_aparecer(_dlg)
		_dlg_nombre.text = u.name if u != null else ""
		if u != null and line.get("radio", false) and u.get("reserva", false):
			_dlg_nombre.text += " · por radio"
		_dlg_nombre.visible = u != null
		if u != null:
			_dlg_nombre.add_theme_color_override("font_color", TEAM_COLOR[u.team])
		_dlg_txt.text = texto
		_dlg_txt.visible_characters = 0
		if focus.is_valid() and not visto:
			await focus.call(line, u)
		_dlg_retrato.visible = u != null and not _telon.visible
		_cara_del_telon(u, str(line.get("cara", "")))
		if _salta:
			break
		_avanza = false
		var total: int = texto.length()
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


# Esconde el cuadro de diálogo mientras pasa algo que no lleva texto, y lo devuelve.
func callar(si: bool) -> void:
	_dlg.modulate.a = 0.0 if si else 1.0


# ---------- la ficha de detalle ----------

func show_detail(s: Dictionary, u: Dictionary) -> void:
	if not _det.visible:
		_son("pagina")
	_det.mostrar(s, u)
	_despejar(true)
	_ver_marcador()


# Mientras se mira la ficha, lo demás no se dibuja (el menú sigue abierto: vuelve al cerrarla).
func _despejar(si: bool) -> void:
	for n in [_menu_margen, _aviso_margen, _ficha_margen, _ficha_capa]:
		n.visible = not si


func detail_open() -> bool:
	return _det.visible


func close_detail() -> void:
	if not _det.visible:
		return
	_son("pagina")
	_det.dejar()
	_det.visible = false
	sin_globo()
	_despejar(false)
	_ver_marcador()
	pedido.emit("detail_closed")


# Recorrer los datos de la ficha: empieza (por que, si se dice cuál) o lo deja.
func inspeccionar(que: String = "") -> void:
	if not _det.visible:
		return
	_son("cancelar" if que == "" and inspecting() else "menu")
	_det.inspeccionar(que)


func inspecting() -> bool:
	return _det.visible and _det.mira != ""


func mover_dato(paso: int) -> void:
	_son("cursor")
	_det.mover(paso)


# ---------- el telón ----------

# Un fondo que tapa el mapa mientras se habla de retrato a retrato: antes de llegar a una
# sala, o cuando la escena no pasa en el tablero. Los dos últimos que hablaron quedan en
# grande, uno de cada lado; el que habla, encendido.
func _armar_telon() -> void:
	_telon = Control.new()
	_telon.set_anchors_preset(Control.PRESET_FULL_RECT)
	_telon.mouse_filter = Control.MOUSE_FILTER_STOP
	_telon.visible = false
	_telon.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			avanzar())
	_raiz.add_child(_telon)
	var fondo := TextureRect.new()
	var g := Gradient.new()
	g.set_color(0, Color(0.075, 0.095, 0.14))
	g.set_color(1, Color(0.02, 0.026, 0.045))
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.42)
	gt.fill_to = Vector2(1.05, 1.0)
	gt.width = 64
	gt.height = 64
	fondo.texture = gt
	fondo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fondo.stretch_mode = TextureRect.STRETCH_SCALE
	fondo.set_anchors_preset(Control.PRESET_FULL_RECT)
	fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_telon.add_child(fondo)
	_telon_lugar = _texto("", 13, TENUE)
	_telon_lugar.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_telon_lugar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_telon_lugar.offset_top = 18
	_telon.add_child(_telon_lugar)
	for lado in 2:
		var cara := TextureRect.new()
		cara.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		cara.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		cara.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cara.flip_h = lado == 1                              # se miran
		cara.visible = false
		cara.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		cara.material = ShaderMaterial.new()                 # sin cortes a la vista, como en la ficha
		cara.material.shader = preload("res://src/render/shaders/retrato.gdshader")
		cara.material.set_shader_parameter("fundido", Vector2(0.8, 1.0))
		_telon.add_child(cara)
		_telon_caras.append(cara)


# Baja o levanta el telón. lugar: un renglón chico arriba (dónde transcurre la charla).
# Un golpe seco: con el telón bajo, el lugar y los retratos dan un salto.
func sacudir() -> void:
	var t := create_tween()
	for d in [Vector2(-22, 6), Vector2(15, -5), Vector2(-9, 3), Vector2(5, -2), Vector2.ZERO]:
		t.tween_property(_telon, "position", d, 0.06)


func telon(ver: bool, lugar: String = "", ya: bool = false) -> void:
	if ver == _telon.visible:
		if ver:
			_telon_lugar.text = lugar
		return
	if ver:
		_telon_lugar.text = lugar
		_telon_quien = ["", ""]
		for c in _telon_caras:
			c.visible = false
		_acomodar_telon()
		_telon.modulate.a = 1.0
		_telon.visible = true
		return
	if ya or reduced:
		_telon.visible = false
		return
	var t := create_tween()
	t.tween_property(_telon, "modulate:a", 0.0, 0.45)
	await t.finished
	_telon.visible = false
	_telon.modulate.a = 1.0


func telon_open() -> bool:
	return _telon.visible


func lugar_del_telon() -> String:
	return _telon_lugar.text


func _acomodar_telon() -> void:
	var tam := _raiz.size
	var chico := tam.x < 700
	var lado: float = clampf(tam.y * (0.36 if chico else 0.5), 150.0, 430.0)
	lado = minf(lado, tam.x * 0.47)
	var abajo: float = tam.y - (232.0 if chico else 206.0)       # por encima del cuadro de diálogo
	var centro := tam.x / 2
	var corre: float = minf(tam.x * 0.25, 300.0)
	for i in 2:
		var c: TextureRect = _telon_caras[i]
		c.size = Vector2(lado, lado)
		c.position = Vector2(centro + (-corre if i == 0 else corre) - lado / 2, abajo - lado)


# Con el telón bajo: pone a quien habla en su lado (el que ya tenía, o el que deja libre el
# otro), encendido, y apaga al de enfrente. Sin nadie (una acotación), los dos apagados.
func _cara_del_telon(u, gesto := "") -> void:
	if not _telon.visible:
		return
	var lado := -1
	if u != null:
		lado = _telon_quien.find(u.id)
		if lado < 0:
			lado = 0 if _telon_quien[0] == "" else (1 if _telon_quien[1] == "" else (1 - _telon_quien.find(_telon_ultimo)))
			_telon_quien[lado] = u.id
			var c: TextureRect = _telon_caras[lado]
			c.visible = true
			if not reduced:
				c.modulate = Color(1, 1, 1, 0)
		_telon_caras[lado].texture = retrato(u.look, gesto)
		_telon_ultimo = u.id
	for i in 2:
		var c: TextureRect = _telon_caras[i]
		var meta := Color(1, 1, 1, 1) if i == lado else Color(0.42, 0.45, 0.52, 1)
		if reduced:
			c.modulate = meta
		elif c.visible:
			create_tween().tween_property(c, "modulate", meta, 0.18)


var _telon_ultimo := ""


# Con el telón bajo: saca de su lado el retrato de alguien que ya no está.
func sacar_cara(id: String) -> void:
	var lado := _telon_quien.find(id)
	if not _telon.visible or lado < 0:
		return
	_telon_quien[lado] = ""
	var c: TextureRect = _telon_caras[lado]
	if reduced:
		c.visible = false
		return
	var t := create_tween()
	t.tween_property(c, "modulate", Color(0.42, 0.45, 0.52, 0), 0.7)
	t.tween_callback(func():
		if _telon_quien[lado] == "":
			c.visible = false)


func talking() -> bool:
	return _dlg.visible or _sube.visible or _cartel_espera


# ---------- experiencia ----------

# La barra de u que se llena: de `desde` a lo que ganó. Se puede esperar con await.
func show_xp(u: Dictionary, desde: int, gana: int, nivel: int) -> void:
	_exp_retrato.texture = retrato(cara_de(u))
	_exp_nombre.text = u.name
	_exp_nivel.text = "Nv %d" % nivel
	_exp_gana.text = "+%d exp" % gana
	_exp_barra.value = desde
	_aparecer(_exp)
	_son("exp")
	var t := create_tween()
	t.tween_interval(0.1)
	t.tween_property(_exp_barra, "value", float(mini(100, desde + gana)), (0.22 if reduced else 0.5) / speed)
	t.tween_interval((0.25 if reduced else 0.55) / speed)
	await t.finished
	_exp.visible = false


const NUMEROS := [["hp", "Vida"], ["str", "Fuerza"], ["skl", "Precisión"], ["spd", "Velocidad"], ["def", "Defensa"]]

# u acaba de subir de nivel: sus números, con lo que subió cada uno. Espera a que el
# jugador siga (un toque, Enter o el botón).
func show_level(u: Dictionary, sube: Dictionary, nivel: int, queda: Dictionary = {}) -> void:
	_sube_retrato.texture = retrato(cara_de(u))
	_sube_nombre.text = u.name
	_sube_titulo.text = "Sube a nivel %d" % nivel
	for viejo in _sube_numeros.get_children():
		_sube_numeros.remove_child(viejo)
		viejo.queue_free()
	for par in NUMEROS:
		var n := int(sube.get(par[0], 0))
		var ahora: int = int(queda[par[0]]) if queda.has(par[0]) else (u.maxhp if par[0] == "hp" else u[par[0]])
		_sube_numeros.add_child(_texto(par[1], 15, TINTA if n > 0 else TENUE))
		var valor := _texto(("%d  →  %d" % [ahora - n, ahora]) if n > 0 else str(ahora), 15, TINTA if n > 0 else TENUE)
		valor.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_sube_numeros.add_child(valor)
		_sube_numeros.add_child(_texto("+%d" % n if n > 0 else "", 15, VERDE))
	_son("nivel")
	_aparecer(_sube)
	_avanza = false
	while not _avanza:
		await get_tree().process_frame
	_avanza = false
	_sube.visible = false


func leveling() -> bool:
	return _sube.visible


# u elige una de las habilidades de `opciones` (sus ids): dos o tres nuevas o, si ya no le queda
# ninguna nueva, todas las que fue dejando de lado. Devuelve la elegida.
func choose_skill(u: Dictionary, opciones: Array) -> String:
	var lista := opciones.map(func(id): return {"id": str(id), "name": Insignia.nombre(id), "text": Insignia.que_hace(id), "insignia": str(id)})
	var dejadas: Array = Game.discarded(u)
	var nota := "Se queda con una. Lo que deje de lado se le vuelve a ofrecer cuando no le quede nada nuevo por aprender."
	if opciones.all(func(id): return dejadas.has(id)):
		nota = "Es la última que le quedaba por aprender." if opciones.size() == 1 else "Ya no le queda nada nuevo: ahora puede aprender lo que había dejado de lado."
	elif opciones.size() == 1:
		nota = ""
	return await decide("%s aprende una habilidad" % u.name, nota, lista)


# Una decisión: un título, una nota y las opciones ({ id, name, text, insignia? }), una debajo de
# la otra; si son más de cuatro y hay lugar, en dos columnas. marca: cuál queda señalada al
# abrir. Devuelve el id de la elegida.
func decide(titulo: String, nota: String, opciones: Array, marca: int = 0, salida: String = "") -> String:
	_elec_salida = salida
	_elec_titulo.text = titulo
	_elec_nota.text = nota
	_elec_nota.visible = nota != ""
	_elec_opciones = opciones.map(func(o): return str(o.id))
	_elec_i = clampi(marca, 0, maxi(0, opciones.size() - 1))
	_elegida = null
	for viejo in _elec_caja.get_children():
		_elec_caja.remove_child(viejo)
		viejo.queue_free()
	var dos: bool = opciones.size() > 4 and _raiz.size.x >= 760
	_elec_caja.columns = 2 if dos else 1
	_elec_ancho.ancho = 760.0 if dos else 440.0
	_elec_ancho.v.custom_minimum_size.x = minf(_elec_ancho.ancho, _raiz.size.x - 2 * MARGEN - 40)
	var alto := 0.0
	for i in range(opciones.size()):
		var h: Dictionary = opciones[i]
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(0, 66)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(elegir_habilidad.bind(i))
		b.mouse_entered.connect(func():
			_elec_i = i
			_marcar_eleccion())
		var m := MarginContainer.new()
		m.set_anchors_preset(Control.PRESET_FULL_RECT)
		m.mouse_filter = Control.MOUSE_FILTER_IGNORE
		for lado in ["left", "right"]:
			m.add_theme_constant_override("margin_" + lado, 14)
		for lado in ["top", "bottom"]:
			m.add_theme_constant_override("margin_" + lado, 9)
		b.add_child(m)
		var v := _columna(2)
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var medalla: bool = h.has("insignia")
		if medalla:
			var f := _fila(14)
			f.mouse_filter = Control.MOUSE_FILTER_IGNORE
			m.add_child(f)
			f.add_child(Insignia.new(h.insignia, 64))
			v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			f.add_child(v)
		else:
			m.add_child(v)
		v.add_child(_texto(str(h.get("name", h.id)), 17))
		var detalle := _texto(str(h.get("text", "")), 13, Color("c9cfda"), true)
		v.add_child(detalle)
		_sin_raton(v)
		_elec_caja.add_child(b)
		b.custom_minimum_size.y = maxf(94.0 if medalla else 66.0, 46.0 + 19.0 * ceilf(str(h.get("text", "")).length() / (38.0 if medalla else 46.0)))     # que entre el texto largo
		if i % _elec_caja.columns == 0:
			alto += b.custom_minimum_size.y + (8.0 if i > 0 else 0.0)
	_elec_rollo.custom_minimum_size.y = minf(alto, _raiz.size.y * 0.7)
	_elec_rollo.scroll_vertical = 0
	_marcar_eleccion()
	_son("menu")
	_aparecer(_elec)
	while _elegida == null:
		await get_tree().process_frame
	_elec.visible = false
	return _elegida


func choosing() -> bool:
	return _elec.visible


func _marcar_eleccion() -> void:
	for i in range(_elec_caja.get_child_count()):
		var b: Button = _elec_caja.get_child(i)
		var elegido := i == _elec_i
		var caja := _caja(Color(0.49, 0.65, 0.94, 0.16) if elegido else Color(1, 1, 1, 0.05), Color("7ea6f0") if elegido else FILO, 5, 0)
		for estado in ["normal", "hover", "pressed"]:
			b.add_theme_stylebox_override(estado, caja)


# Con el teclado: las flechas cambian de habilidad y Enter se queda con la marcada. renglon: para
# arriba o para abajo, que con dos columnas salta de a dos.
func mover_eleccion(paso: int, renglon: bool = false) -> void:
	if not _elec.visible or _elec_opciones.is_empty():
		return
	var n := _elec_opciones.size()
	var va: int = _elec_i + paso * (_elec_caja.columns if renglon else 1)
	if renglon and _elec_caja.columns == 2 and (va < 0 or va >= n):      # sin salirse de su columna
		va = _elec_i % 2 if paso > 0 else (n - 1 if (n - 1) % 2 == _elec_i % 2 else n - 2)
	_elec_i = posmod(va, n)
	_son("cursor")
	_marcar_eleccion()
	_elec_rollo.ensure_control_visible(_elec_caja.get_child(_elec_i))


func elegir_habilidad(i: int = -1) -> void:
	if not _elec.visible or _elegida != null:               # ya se eligió en este mismo cuadro
		return
	if i < 0:
		i = _elec_i
	_son("confirmar")
	_elegida = str(_elec_opciones[i])


# Esc (o el botón de volver del mando) en una decisión: vale solo si una de las opciones es
# dejar todo como está.
func no_elegir() -> void:
	var i := _elec_opciones.find(_elec_salida)
	if i >= 0:
		elegir_habilidad(i)


func ask(text: String, yes: String, no: String) -> bool:
	_preg_txt.text = text
	_preg_si.text = yes
	_preg_no.text = no
	_respuesta = null
	_son("menu")
	_aparecer(_preg)
	while _respuesta == null:
		await get_tree().process_frame
	_preg.visible = false
	return _respuesta


func asking() -> bool:
	return _preg.visible


func responder(si: bool) -> void:
	if _preg.visible:
		_son("confirmar" if si else "cancelar")
		_respuesta = si


# ---------- pantallas ----------

func show_title(show: bool, can_continue: bool = false) -> void:
	_titulo.visible = show
	_btn_continuar.visible = can_continue
	_ver_marcador()


func title_open() -> bool:
	return _titulo.visible


func continue_offered() -> bool:
	return _btn_continuar.visible


func show_help() -> void:
	_son("menu")
	if campania == "cimbel" and capitulo == 8:
		_ayuda_txt.text = "\n".join([
			"La tripulación se parte en dos, y el enjambre ya está adentro. Cómo termina depende de lo que conteste el capitán en la mesa y de con quién se vaya el jugador. No hay límite de turnos.",
			"",
			"• Si el capitán dice la verdad, cada uno elige por lo que piensa de la misión: cuánto confíe en él no cuenta. Quien se le oponga necesita llegar al timón, en el puente. Se pelea para reducir: a quien cae no se lo puede matar.",
			"• Si se calla, cada uno elige por cuánto confía en él. Los otros van a la bóveda, que se abre con la tarjeta del capitán. Quien la lleva la suelta al caer, y cualquiera puede tomarla. A quien está en el suelo, además, se lo puede matar.",
			"• Si nadie le discute, o si a Ibarra no lo sigue nadie, no hay motín: hay que cruzar la nave hasta la bóveda.",
			"• Durante la pelea nadie cambia de bando.",
			"• Quien llega a cero queda en el suelo. No muere en el momento: si al final del turno del enjambre tiene un bicho al lado, aguanta unos turnos. Cualquiera puede levantarlo, de un bando o del otro, y dejarlo adentro de una sala, donde el enjambre no entra. Cuando todo termina, vuelve a ponerse de pie.",
			"• El enjambre ataca a quien tenga más cerca, sea del bando que sea, y por cada uno que cae entra otro. Las compuertas lo frenan unos turnos: se abren y se cierran a mano, desde al lado.",
			"• La enfermería, si no se perdió, cura un poco por turno a quien esté adentro.",
			"• Nico y Dante no se pueden atacar entre ellos.",
			"• La derrota de quien encabeza el otro bando termina la pelea. Después, gane quien gane, se entra a la bóveda: ahí no hay turnos, y se puede mirar de cerca lo que hay.",
			"",
			"Ratón: clic para tocar, arrastrar mueve la cámara, la rueda acerca y aleja, el botón derecho cancela. Pantalla táctil: un toque, arrastrar y pellizcar.",
			_ayuda_teclado(), _ayuda_mando()
		])
		_acomodar_ayuda()
		_ayuda_rollo.scroll_vertical = 0
		_aparecer(_ayuda)
		await get_tree().process_frame
		_afinar_ayuda()
		return
	if campania == "cimbel" and capitulo == 7:
		_ayuda_txt.text = "\n".join([
			"El enjambre está prendido del casco en racimos, uno en cada punta de la nave. Hay que soltarlos tirándoles peso encima. Con el último, la nave queda libre, y hay que estar agarrado para cuando acelere.",
			"",
			"Cómo se suelta un racimo:",
			"1. Mirar hacia qué sala va a caer todo en la próxima descarga. Lo dice el objetivo, arriba a la derecha.",
			"2. Abrir la compuerta de esa sala desde una de sus dos manivelas. Lleva la acción de quien la abre.",
			"3. Llevar enemigos al pasillo de las flechas: lo que esté ahí sale por la compuerta y le pega al racimo. El objetivo dice cuánto peso caería y cuánto hace falta.",
			"4. Terminar el turno de la descarga con todos los demás agarrados. Si no alcanzó, el peso que ya recibió no se pierde.",
			"",
			"• No hay gravedad, y las botas sostienen a cualquiera en el piso, en las paredes y en el techo. Para pasar de una cara a otra se llega hasta el borde y se sigue caminando. El enjambre también lo hace.",
			"• Girar la cámara inclina la vista un cuarto de vuelta, y la pared se ve como piso. La nave no se mueve: el dibujo de las cinco salas muestra cómo se la está mirando, y la flecha, hacia dónde va a caer todo.",
			"• Cada dos turnos, al terminar el de la tripulación, la gravedad se descarga hacia un costado: esa pared pasa a ser el piso. Todo lo que no esté agarrado cae hacia ahí, y pierde un punto de vida por cada casilla que cae después de la primera (diez, como mucho). Si cae encima de alguien, se lastiman los dos. Después, deja de haber gravedad otra vez.",
			"• En ese turno, sobre cada pieza se ve lo que va a perder. El arco verde quiere decir que no se cae. Con una pieza en la mano, el número cambia según dónde se la vaya a dejar.",
			"• Las botas no aguantan la descarga. Las agarraderas sí: sostienen a una persona cada una. También sostienen las manivelas de las compuertas. Quien se agarró queda en la cara donde estaba, y desde ahí sigue caminando.",
			"• El puente tiene dos pozos cruzados, y nadie se cae por ellos mientras no haya gravedad. Lo que desde una cara es un pozo, desde la de al lado es el pasillo hacia otra sala.",
			"• Una compuerta abierta sigue así aunque no quede nadie en la manivela, y con la descarga, cuando ya cayó todo, se cierra sola. Para la próxima hay que volver a abrirla.",
			"• Lo que la descarga tira por una compuerta abierta sale al espacio y le pega al racimo: un roedor pesa 1, un cortador 2, una persona 2, un bulto 3 y un perforador 4. Empujar, traer con el gancho o usar una carga sirve para dejarlos donde vayan a caer.",
			"• El control de la gravedad está en el puente. Quien lo tiene elige hacia qué lado cae todo, las veces que quiera antes de terminar el turno, pero no camina, no ataca y no contraataca: hay que cuidarlo. Sin nadie, descarga sola, siempre hacia el mismo lado.",
			"• Ibarra es quien mejor lo maneja: puede demorar la descarga un turno, dos veces. Si falta, cualquiera puede tomar el control, pero no demorarla.",
			"• Los mosquitos vuelan y no se caen: suelen ir por quien está en el control. Los perforadores arrancan de su agarradera a quien golpean. Los roedores se comen las agarraderas.",
			"• Quien sabe soldar arregla las rotas y puede poner tres nuevas. Lucio puede plantar el escudo para no caerse.",
			"• Cuando la nave acelera, quien esté agarrado puede sostener a una persona que tenga al lado.",
			"",
			"Ratón: clic para tocar, arrastrar mueve la cámara, la rueda acerca y aleja, el botón derecho cancela. Pantalla táctil: un toque, arrastrar y pellizcar.",
			_ayuda_teclado(), _ayuda_mando()
		])
		_acomodar_ayuda()
		_ayuda_rollo.scroll_vertical = 0
		_aparecer(_ayuda)
		await get_tree().process_frame
		_afinar_ayuda()
		return
	if campania == "cimbel" and capitulo == 6:
		_ayuda_txt.text = "\n".join([
			"Hay que despertar a los que duermen en la cubierta de carga y llegar al montacargas del fondo del depósito, la única forma de volver a subir. Sube solo, cuando están todos en la plataforma y no queda ningún bicho despierto. Los congelados no lo detienen. No hay límite de turnos ni refuerzos: no llega nadie que no esté ya ahí.",
			"",
			"• Casi todo el enjambre está congelado. Un congelado no se mueve, no esquiva y no responde. Romperlo es fácil, pero enseña cuatro veces menos.",
			"• El número sobre cada congelado es el hielo que le queda, y baja en el momento en que un tripulante termina lo suyo cerca: 4 si se queda al lado, 3 a dos casillas, 2 a tres, 1 a cuatro. Más lejos no llega, y los muros lo cortan. Cada uno cuenta una vez por turno, y quien se quede sin actuar da su calor al terminarlo.",
			"• Un golpe caliente (láser, fusil, remaches, soplete o una carga) calienta como dos personas paradas donde da. Una cuna encendida, como dos personas paradas al lado de ella, cada turno hasta que se abre.",
			"• Al que pasa un turno entero sin nada cerca se le junta otra vez hielo: 4.",
			"• En cero, despierta ahí mismo: ese turno queda aturdido, y desde el siguiente caza como cualquiera. Con una pieza en la mano, el número de cada uno ya se lee como quedaría si se la deja ahí, y en rojo los que despertarían.",
			"• Las cunas: cualquiera las enciende desde al lado, y en otro turno cualquiera saca a quien duerme. Una misma persona puede despertar a todos. Nadie muere adentro de una cuna. Quien despierta no pelea ese turno, y en el siguiente solo camina.",
			"• Quien lo saca le cuenta lo que pasó. Si confía en el capitán, el nuevo empieza con 2 más de lealtad; si desconfía, con 2 menos.",
			"• En la entrada del depósito está el control de la calefacción. Si alguien la enciende, se derrite todo el hielo del depósito y despiertan todos a la vez: ese turno no atacan. También se puede no encenderla y pasar entre ellos. Lo que quede congelado abajo puede volver en el capítulo que sigue.",
			"• Por los huecos del piso no se pasa: hay una sola plancha sana en cada corte. Se dispara por encima.",
			"• Duarte, con el gancho, trae dos casillas a quien golpee: si en el camino hay un hueco, un enemigo se cae. También trae a un compañero, y lo pasa por encima: antes de confirmar se ve hasta dónde. Amparo lanza cargas que estallan en el acto: hieren más a quien está en el centro, y a los de alrededor los empujan dos casillas hacia afuera, también a los compañeros. Antes de confirmar se ve a quién alcanzan y adónde va a parar cada uno. Lucio recibe los golpes dirigidos a quien tenga pegado.",
			"• El capitán y el primer oficial no bajan. Los que se quedan arriba no se pueden llamar.",
			"",
			"Ratón: clic para tocar, arrastrar mueve la cámara, la rueda acerca y aleja, el botón derecho cancela. Pantalla táctil: un toque, arrastrar y pellizcar.",
			_ayuda_teclado(), _ayuda_mando()
		])
		_acomodar_ayuda()
		_ayuda_rollo.scroll_vertical = 0
		_aparecer(_ayuda)
		await get_tree().process_frame
		_afinar_ayuda()
		return
	if campania == "cimbel" and capitulo == 5:
		_ayuda_txt.text = "\n".join([
			"Afuera no hay peso ni paredes. Hay que soldar las grietas del casco y volver todos por la esclusa. No hay límite de turnos. Si se entra con alguna sin soldar, el casco de la bodega se da por perdido y el capitán pierde prestigio. La campaña sigue igual.",
			"",
			"• El empujón: todo golpe manda cuatro casillas hacia atrás a quien lo recibe, del enjambre o de la tripulación. El de un cortador, seis. Pasa por encima de quien haya en el medio, y solo lo frena lo que sobresale del casco. Si llega al vacío, sale despedido: un bicho se pierde para siempre, y cuenta como derribado. En la zanja no se mueve nadie, y a los perforadores no los mueve nada.",
			"• El cable: se sale de a dos, atados. Quien sale despedido queda flotando, y no se pierde mientras su compañero tenga los pies en la nave. El tirón arrastra también al compañero, la mitad de las casillas del golpe y nunca más allá del borde; en la zanja no lo mueve. El compañero lo trae de vuelta con «Recoger el cable», y al que vuelve le queda su turno. Si el enjambre saca también a quien lo sujeta, se pierden los dos. El cable da siete casillas: ninguno de los dos se aleja más que eso del otro, ni caminando ni de un golpe. Si la tripulación es impar, uno sale sin cable, y a ese no lo sostiene nadie. Quien se suelta, o se queda sin compañero, no se vuelve a atar.",
			"• Si sale uno solo, no hay a quién atarse: lo acompaña un robot que arma con lo que encuentra. El robot no pelea, anda tres casillas por turno y el enjambre no le hace caso. A quien salió despedido le lanza el cable desde seis casillas o menos y lo deja a su lado, y al que vuelve le queda su turno; si en dos turnos no llega, se pierde. También lleva espuma de repuesto: quien sale solo carga seis, y con «Recargar la espuma», al lado del robot, vuelve a llenar la mochila.",
			"• Todo el enjambre del casco viene a buscar a la tripulación, y ataca siempre que tenga a alguien a mano. Por cada uno que cae sube otro, por la punta más lejana. Lo que busca es sacarla de la nave: sus golpes, afuera, lastiman bastante menos.",
			"• Las grietas llevan cuatro soldaduras cada una. Suelda la ingeniera desde al lado, y cada carga de espuma cuenta como una soldadura: si en un turno suelda más de uno, se cierra antes. En el piso, la espuma levanta una pared que frena al enjambre y a quien un golpe empuje contra ella; antes de echarla se la puede girar.",
			"• La radio está abierta. Con cada grieta que se cierra, quien va atado con el capitán le hace una pregunta, y lo que él conteste le cambia la lealtad a cada uno. Admitir algo no les gusta a todos; negarlo, si el otro tiene el registro, es peor.",
			"• Al dejar el cursor medio segundo sobre una pieza aparece su ficha; el botón Ficha (o la tecla F) la muestra en detalle, y ahí, al tocar un dato, se lee qué es y de dónde sale.",
			"",
			"Ratón: clic para tocar, arrastrar mueve la cámara, la rueda acerca y aleja, el botón derecho cancela. Pantalla táctil: un toque, arrastrar y pellizcar.",
			_ayuda_teclado(), _ayuda_mando()
		])
		_acomodar_ayuda()
		_ayuda_rollo.scroll_vertical = 0
		_aparecer(_ayuda)
		await get_tree().process_frame
		_afinar_ayuda()
		return
	if campania == "cimbel" and capitulo == 1:
		_ayuda_txt.text = "\n".join([
			"La sala queda asegurada cuando termina el deshielo y no queda enjambre adentro. El deshielo dura ocho turnos: al final del último se abren las cápsulas que sigan enteras, y quien dormía adentro sale a pelear. De esta sala no hay retirada: si se rompen todas las cápsulas de la tarima, quien siga en pie sale corriendo, la sala se da por perdida y el capitán pierde prestigio. La campaña sigue igual.",
			"",
			"• La sala queda a oscuras. La tripulación arranca en la tarima del centro, alrededor de las cápsulas tibias, y el enjambre llega por las dos puntas, por el mamparo y por los costados: hay que aguantar de los dos lados a la vez.",
			"• Lejos de la luz de la tarima se apunta peor: a más de dos casillas de ella, la tripulación pierde 6 de puntería por casilla, hasta 30. Al enjambre no le afecta. Cuando termina el deshielo vuelve la luz.",
			"• Antes de entrar se decide cuánto dura el deshielo: el ciclo completo (ocho turnos) o cortado (cinco). Del ciclo cortado se despierta casi con seguridad, pero con una cuarta parte menos de vida, fuerza, precisión, velocidad y defensa, para toda la campaña. Y si en la sala trasera hubo dos bajas o más, también cuántas cápsulas se traen a la tarima: una sola (Clara), las dos del protocolo (Clara y Dante) o tres (también Robles). Si falta Noemí, la segunda es la de Amparo, que se hace cargo del botiquín, y la tercera, la de Dante. Quien sigue en su cuna despierta más adelante.",
			"• Las cápsulas tibias tienen vida. Noemí las repara igual que cura a un compañero, y una dosis de adrenalina también las sostiene. Si una se rompe, quien dormía adentro muere en pleno deshielo: es una baja definitiva, y su luz se apaga.",
			"• Los roedores no pelean: van derecho a la cápsula más cercana y la muerden. Caen de un golpe, pero son rápidos y llegan de cuatro lados. Los cortadores cazan a la tripulación y a las cápsulas no las tocan.",
			"• Mientras dure el deshielo, por cada conducto abierto (los que respiran rojo) sigue saliendo enjambre. Quien lleve el soplete puede soldarlos desde la casilla de al lado, pero están en las puntas de la sala: para llegar hay que salir de la luz. El del medio de popa, el de los cortadores, lleva dos turnos; los otros, uno. No es obligatorio.",
			"• El registro del piso, al fondo de proa, revienta al final del turno 5: por ahí sube un perforador que sale a cazar. Soldado antes (lleva dos turnos), aguanta. Solo Greta lo advierte a tiempo: sin ella en la sala se oye un ruido que viene de abajo, y nada más.",
			"• Clara, la operadora de radio, es de apoyo: no cura. A cinco casillas o menos mete a un compañero o a una cápsula en una burbuja láser (el próximo ataque no le hace nada) o rocía a un compañero con el señuelo (todo bicho que lo tenga a su alcance lo ataca y deja lo demás, también las cápsulas). También puede usarlos en sí misma. Las dos cosas duran hasta el turno siguiente.",
			"• La lanza de Maidana atraviesa dos casillas en línea y le pega a lo que haya, sea del bando que sea: a una cápsula también.",
			"• Por las cunas no se pasa, ni por las vacías ni por las que todavía tienen a alguien dormido, pero son bajas: se dispara por encima. La consola del centro sí tapa los disparos.",
			"• Lo que pasó en la sala trasera sigue valiendo: quien cayó ya no está, y cada cual llega con su nivel y sus habilidades. Sin médica a bordo, cada tripulante lleva una dosis de adrenalina para todo el mapa: devuelve 10 de vida, a uno mismo, a quien esté al lado o a una cápsula.",
			"• Al dejar el cursor medio segundo sobre una pieza aparece su ficha; el botón Ficha (o la tecla F) la muestra en detalle, y ahí, al tocar un dato, se lee qué es y de dónde sale.",
			"",
			"Ratón: clic para tocar, arrastrar mueve la cámara, la rueda acerca y aleja, el botón derecho cancela. Pantalla táctil: un toque, arrastrar y pellizcar.",
			_ayuda_teclado(), _ayuda_mando()
		])
		_acomodar_ayuda()
		_ayuda_rollo.scroll_vertical = 0
		_aparecer(_ayuda)
		await get_tree().process_frame
		_afinar_ayuda()
		return
	if campania == "cimbel" and capitulo == 2:
		_ayuda_txt.text = "\n".join([
			"No hay forma de salvar esta sala: lo que cuenta es cuánta comida sale de ella. Cada caja que llegue a la antesala, abajo de todo, pasa a la despensa, y es toda la comida que hay para el resto de la campaña.",
			"",
			"• Hay ocho canteros alrededor del árbol. Dos arrancan infestados: de cada uno infestado nace un bicho cada dos turnos.",
			"• Los roedores no pelean: se meten en el cantero sano que tengan más cerca. Si termina el turno con un bicho adentro y nadie de la tripulación, el cantero queda marcado; si pasa otro turno igual, se infesta. Los cortadores y los perforadores cazan a la tripulación.",
			"• Con cada cantero se elige. Defenderlo: con alguien parado adentro, la plaga no prende. Cosecharlo: quien esté parado adentro se lleva una caja, y el cantero queda vacío. Quemarlo, si ya está infestado: puede hacerlo cualquiera, desde la casilla de al lado o desde adentro, y de ahí no nace nada más. El fuego lastima por igual a todo el que esté sobre el cantero, también a la tripulación y a quien lo prende: conviene hacerlo desde afuera.",
			"• Un cantero maduro rinde dos cajas: una en brazos y otra en el piso, que puede cargar cualquiera. El trigo ya está maduro; los demás maduran en distintos turnos (lo dice el cartel del cantero al tocarlo). Esperar da más comida, y más tiempo a la plaga.",
			"• Quien lleva una caja no pelea ni responde, y camina un paso menos. Puede dejarla en el piso o pasársela a quien tenga al lado, y quien tenga las manos libres puede tomarla. A salvo está solo la que termine en la antesala, en el piso o en brazos.",
			"• El enjambre no cruza el arco de la antesala, pero le pega a quien se pare justo en él. El arco es donde baja la compuerta: no cuenta como antesala, y ahí no se puede dejar comida.",
			"• Vera, la agrónoma, no pelea: mira los canteros desde la antesala. Al tocarla dice cuál corre más peligro y cuál conviene cosechar.",
			"• Cuando el piso tiemble, algo que no se puede matar está por atravesar el casco. Al entrar solo empuja a quien esté ahí, y entonces se marca por dónde va a cruzar y dónde va a caer el árbol al final de ese turno. A la tripulación que quede en lo marcado la lastima; a las cajas del piso y a los cultivos los destruye.",
			"• Después quedan cuatro turnos para volver. Cuando se cierra la compuerta, quien haya quedado en la sala o en el arco muere. Si llegan todos antes, no se espera más.",
			"",
			"Ratón: clic para tocar, arrastrar mueve la cámara, la rueda acerca y aleja, el botón derecho cancela. Pantalla táctil: un toque, arrastrar y pellizcar.",
			_ayuda_teclado(), _ayuda_mando()
		])
		_acomodar_ayuda()
		_ayuda_rollo.scroll_vertical = 0
		_aparecer(_ayuda)
		await get_tree().process_frame
		_afinar_ayuda()
		return
	if campania == "cimbel" and capitulo == 3:
		_ayuda_txt.text = "\n".join([
			"El capítulo tiene dos partes: la persecución por el túnel y la pelea en la antesala de la bodega. Se gana cuando cae el perforador mayor y no queda enjambre en la sala. Si la puerta de la bodega cede, o si caen todos los que van en el carro, la antesala se suelta al vacío: se pierde la sala y el capitán pierde prestigio, pero la campaña sigue. Si se abren demasiadas grietas a la vez, la nave se parte.",
			"",
			"EL TÚNEL",
			"• El carro lleva a cuatro: Clara siempre (o quien lleve su equipo) y otros tres que se eligen antes de salir. En el carro se mueven, pelean, curan y sueldan como siempre, pero no pueden bajarse. Quienes quedan afuera llegan después, a la sala grande.",
			"• El carro se maneja una vez por turno, en cualquier momento del turno, y no le gasta la acción a nadie: se toca el carro (o Manejar el carro, en el menú) y después la marca adonde tiene que llegar. De un turno al otro puede acelerar o frenar solo un poco, y a toda velocidad dobla un carril. Si nadie lo maneja, sigue derecho a la velocidad que traía. Al llegar al final del túnel entra en la sala en el momento: lo que haya que hacer en el túnel, antes.",
			"• Al enjambre chico lo aplasta. Contra un escombro o un perforador se clava: pierde toda la velocidad y quienes van arriba se golpean. Las marcas naranjas avisan que hay un choque.",
			"• El túnel lo va abriendo el perforador: por delante de él está la nave, entera, y no hay por dónde pasarlo.",
			"• A su paso raja el casco. Cada grieta abierta suelta un bicho cada tres turnos, y las que queden sin sellar siguen rajando hasta la sala. Quien lleva el soplete las sella desde el carro, a dos casillas o menos. Clara también puede taparlas con espuma, desde más lejos.",
			"• En cada turno aparece por detrás un bicho más, casi siempre un mosquito, aunque no quede ninguna grieta abierta. Conviene que suba gente que aguante.",
			"• Con el señuelo sobre alguien del carro, el perforador afloja el paso.",
			"",
			"LA ANTESALA",
			"• Con la coraza cerrada, nada lastima al perforador. Hay que hacer que se estrelle: Clara rocía a alguien con el señuelo y, al terminar el turno, el perforador corre hacia esa persona en línea recta. Si hay una columna en el medio, se estrella, pierde vida y pasa el turno siguiente aturdido, con la garganta a la vista: se lo puede atacar en cualquiera de las tres casillas que ocupa la boca, marcadas en el piso.",
			"• El camino que va a hacer se ve en ámbar en el piso, y el estallido marca contra qué choca. Necesita tres casillas de carrera; más cerca, el choque no lo aturde. A quien alcance, y a quien se le cruce, lo golpea.",
			"• Todo el enjambre va también detrás de quien lleva el señuelo.",
			"• Cada columna aguanta un solo choque: se derrumba y abre una grieta que hay que soldar, salvo que el choque mate al perforador. Una pared de espuma también lo frena, con menos daño, y dura tres turnos; antes de echarla se la puede girar. El carro sirve una vez.",
			"• Sin nadie rociado, vuelve a la puerta de la bodega y la golpea. Los golpes que le quedan están en el cartel de la puerta. Si la puerta cede, la atraviesa con la cabeza y queda trabado, y la antesala entera se abre al vacío a los cinco turnos: hay que salir por la compuerta de servicio, la de las flechas verdes. A quien quede adentro se lo lleva.",
			"• Los mosquitos caen de un golpe pero son rápidos y se curan con lo que pican. Contra una burbuja no sacan nada.",
			"• En cada turno, Clara elige una sola cosa: señuelo, burbuja o espuma.",
			"• Por la boca del túnel entra enjambre en todos los turnos, y con media vida el perforador se enfurece y entra más. Una pared de espuma en la boca lo frena un rato.",
			"",
			"Ratón: clic para tocar, arrastrar mueve la cámara, la rueda acerca y aleja, el botón derecho cancela. Pantalla táctil: un toque, arrastrar y pellizcar.",
			_ayuda_teclado("C maneja el carro, "), _ayuda_mando()
		])
		_acomodar_ayuda()
		_ayuda_rollo.scroll_vertical = 0
		_aparecer(_ayuda)
		await get_tree().process_frame
		_afinar_ayuda()
		return
	if campania == "cimbel" and capitulo == 4:
		_ayuda_txt.text = "\n".join([
			"Es un turno franco: no hay sala que asegurar. La tripulación come en el comedor, con los mamparos cerrados, y el descanso termina solo al final del último turno. Lo que cuenta es qué hay para entonces sobre el piso del comedor, cuántas compuertas quedaron abiertas y quién sigue en pie.",
			"",
			"• En los depósitos de la cubierta hay cajas, y no se sabe qué guarda cada uno hasta abrirlo. Quien se para sobre una puede cargarla; quien carga no ataca ni responde, y camina un paso menos. La caja se deja en el comedor (o se le pasa a quien esté al lado). Una caja dejada fuera del comedor no cuenta.",
			"• Raciones: van a la despensa, que es lo que se reparte antes de cada capítulo. La ración entera gasta dos cajas y da 3 de vida de más; la media gasta una; sin comer, todos empiezan con 4 de vida menos. Botiquín: una dosis de adrenalina por caja para cada tripulante. Células: 1 más de daño por caja. Chapas: cada caja es un parche que cierra en un turno una abertura que lleve varios.",
			"• Las compuertas (franjas amarillas) frenan a todos, tripulación y enjambre. Cualquiera las abre o las cierra a mano desde la casilla de al lado, y eso gasta su turno.",
			"• Lo que hay detrás de una compuerta cerrada no se ve. Al abrirla aparece todo lo que queda comunicado; al cerrarla se vuelve a tapar, salvo que alguien de la tripulación haya quedado de ese lado.",
			"• Cada pasillo largo tiene dos cortes que arrancan abiertos: por ahí corre el enjambre de punta a punta. Cerrados, cada tramo se queda con lo suyo. Lo más seguro es cerrar el corte, salir por el costado del comedor y doblar por el mamparo de la esquina.",
			"• Quien se sienta a la consola del comedor las maneja desde ahí, sin moverse: Greta da dos órdenes por turno; Nico, una. Para dar una orden se toca la consola (o Compuertas, en el menú) y después la compuerta. La consola marca todas, las cerradas en ámbar y las abiertas en verde, pero no dice qué hay detrás. Quien toma la consola ya no hace otra cosa ese turno. Una compuerta con alguien en el paso no cierra.",
			"• Por los conductos abiertos (los que respiran rojo) sale enjambre. Hay tres en el pasillo de popa y tres en el de proa: entre los seis sueltan dos bichos por turno, que se amontonan contra las compuertas cerradas. Quien lleve el soplete puede soldar un conducto desde al lado. Cada sala perdida antes dejó un mamparo trabado, que ya no cierra, un conducto más abierto y dos turnos menos de descanso; sin la antesala de la bodega, el descanso dura diez turnos.",
			"• Dos que están sentados a la mesa pueden conversar. Al elegir a alguien, un globo marca con quiénes tiene algo pendiente: encendido si puede ser ahora, apagado si falta que alguno vuelva a la mesa. Gasta el turno solo de quien la empieza: se puede conversar con alguien que ya actuó, y una misma persona puede tener varias en un turno. Da experiencia a los dos y mueve lo que piensan del capitán. Cada conversación se tiene una sola vez.",
			"• En el turno 3 alguien aparece en el pasillo de servicio, abajo, con la tarjeta del capitán. Hasta entonces ese pasillo no se ve. Con ella abre a mano las compuertas de ese pasillo y registra las terminales desde al lado: cada una es una prueba, y le resta confianza en el capitán; si vuelve sin leer ninguna, confía bastante más. Por el conducto del fondo le llega enjambre mientras siga ahí. Sale por la flecha por donde entró; si el descanso termina y no volvió, lo echan en falta.",
			"• Quien esté en la consola ve la tarjeta en el registro. Greta decide si avisa o calla; si calla, puede abrirle y cerrarle compuertas desde arriba, y cada una que le abre le resta medio punto de lealtad al capitán. Nico lo dice en voz alta. Si el capitán se entera, anula la tarjeta y, al terminar el descanso, decide qué hacer con quien se la llevó: con prestigio, puede encerrarlo o lanzarlo al espacio.",
			"• Hay dos objetivos a la vez. La tripulación: juntar en el comedor todos los suministros que pueda y terminar con las compuertas de la cubierta cerradas, porque cada una que quede abierta le deja paso al enjambre en lo que sigue. Quien se llevó la tarjeta: registrar las terminales, o no, y retirarse antes de que termine el turno franco. Las compuertas de su pasillo no cuentan. Si ya está todo hecho (las cajas en el comedor, las compuertas cerradas, el pasillo vacío y ninguna conversación pendiente), el descanso termina sin esperar los turnos que falten.",
			"",
			"Ratón: clic para tocar, arrastrar mueve la cámara, la rueda acerca y aleja, el botón derecho cancela. Pantalla táctil: un toque, arrastrar y pellizcar.",
			_ayuda_teclado(), _ayuda_mando()
		])
		_acomodar_ayuda()
		_ayuda_rollo.scroll_vertical = 0
		_aparecer(_ayuda)
		await get_tree().process_frame
		_afinar_ayuda()
		return
	if campania == "cimbel":
		var renglones := [
			"La sala queda asegurada cuando las cuatro aberturas están selladas y no queda enjambre adentro. Si la cosa se complica, la tripulación puede retirarse por las flechas del pasillo: la sala se da por perdida y el capitán pierde prestigio.",
			"",
			"• Solo Greta sella las aberturas: tiene que estar en la casilla de al lado. La del fondo lleva dos turnos. Mientras una abertura siga abierta, por ella sigue entrando enjambre. Si Greta cae, Nico deja la espada y toma su soplete: sella, pero le lleva el doble de turnos hasta que sube de nivel y aprende el oficio. Si cae él también, ya nadie puede sellar y hay que retirarse. Y la del fondo no espera: si sigue abierta al llegar el turno 20, el casco cede. Pasa a ser un boquete de tres casillas que tira más fuerte y desde más lejos, entran dos perforadores y más enjambre. Todavía se puede sellar, pero a esa altura suele convenir retirarse.",
			"• La sala tiene tres alturas. Cuerpo a cuerpo solo se golpea a quien está a la misma altura o a un escalón; la pistola de Noemí dispara sin que importe el desnivel.",
			"• La lanza de Maidana atraviesa dos casillas en línea: al primero le da de lleno y al segundo la mitad, sea del bando que sea.",
			"• El símbolo junto a la vida dice qué arma lleva cada pieza. Al tocar una pieza (o al dejarle el cursor encima medio segundo) se abre su ficha, y el botón Ficha (o la tecla F) la muestra en detalle; al tocar una casilla vacía, el menú del mapa.",
			"• Pelear, curar y sellar dan experiencia. Cuanto más nivel le lleva el enemigo a quien lo derriba, más deja: los veteranos aprenden poco del enjambre menudo. Al llegar a 100 se sube de nivel: suben los números y, las tres primeras veces, se elige una de dos habilidades, que quedan en la ficha.",
			"",
			"Ratón: clic para tocar, arrastrar mueve la cámara, la rueda acerca y aleja, el botón derecho cancela. Pantalla táctil: un toque, arrastrar y pellizcar.",
			_ayuda_teclado(), _ayuda_mando()
		]
		if state != null and state.flags.get("sawGust", false):     # de la racha no se habla hasta que la avisan
			renglones.insert(3,
				"• Cada tres turnos, al final del turno, hay una descompresión. Toda la sala es peligrosa: solo los anclajes (las placas con filete cian, que se encienden ese turno) son seguros. En ese turno suena la sirena y toda la sala queda en rojo. A quien no esté sobre uno lo arrastra cuatro casillas hacia la abertura más cercana, y si con eso queda a dos casillas o menos de ella, lo saca de la nave en esa misma descompresión. Al enjambre no lo mueve.")
		_ayuda_txt.text = "\n".join(renglones)
		_acomodar_ayuda()
		_ayuda_rollo.scroll_vertical = 0
		_aparecer(_ayuda)
		await get_tree().process_frame
		_afinar_ayuda()
		return
	var filas := "se sueltan las filas del fondo"
	var vecinos := "los vecinos"
	if not state.is_empty():
		filas = "se suelta la fila del fondo" if state.fallPerTurn == 1 else "se sueltan las %d filas del fondo" % state.fallPerTurn
		vecinos = _plural(state.npcNeeded, "vecino", "vecinos")
	_ayuda_txt.text = "\n".join([
		"Ganás si escapan Cayo, Lena y al menos %s. Al final de cada turno %s, con quien esté parado encima." % [vecinos, filas],
		"",
		"• Tocá una pieza para ver su ficha encima: retrato, vida y arma. Tocá la ficha (o la tecla I) para ver sus números. Si la pieza es tuya (aro azul) y todavía no actuó, queda elegida: tocá una casilla azul para moverla y después elegí la acción.",
		"• Tocá una casilla vacía para abrir el menú del mapa: terminar el turno, ver la zona de peligro o el objetivo, girar la cámara, cambiar la velocidad o reiniciar.",
		"• Cuando ya movieron todas tus piezas, el turno termina solo. Los vecinos (aro verde) y la Guardia (aro rojo) se mueven solos.",
		"• Urraca abre las puertas del callejón; Pía cura a quien tenga al lado; Lena puede tirar de la palanca del acueducto o cruzar sola a la celda vecina.",
		"• Los lanceros juntos forman un muro de escudos: de frente casi no se los daña. Por la espalda, o en el suelo, sí.",
		"",
		"Ratón: clic para tocar, arrastrar mueve la cámara, la rueda acerca y aleja, el botón derecho cancela. Pantalla táctil: un toque, arrastrar y pellizcar.",
		_ayuda_teclado(), _ayuda_mando()
	])
	_acomodar_ayuda()
	_ayuda_rollo.scroll_vertical = 0
	_aparecer(_ayuda)
	await get_tree().process_frame
	_afinar_ayuda()


func help_open() -> bool:
	return _ayuda.visible


func close_help() -> void:
	if _ayuda.visible:
		_son("pagina")
	_ayuda.visible = false


# ---------- los logros ----------

# Avisa que se consiguió un logro, sin frenar la partida. Si ya hay uno en pantalla, espera.
func avisar_logro(l: Dictionary) -> void:
	_logros_por_avisar.append(l)
	if _logros_por_avisar.size() > 1:
		return
	while not _logros_por_avisar.is_empty():
		await _poner_logro(_logros_por_avisar[0])
		_logros_por_avisar.pop_front()


func _poner_logro(l: Dictionary) -> void:
	var dif := clampi(int(l.get("dificultad", 1)), 1, 4)
	var chico := _raiz.size.x < 600 or _raiz.size.y < 520
	_logro = AvisoLogro.new()
	var caja := _caja(Color(0.043, 0.052, 0.078, 0.97), Color(ORO, 0.55), 5, 0)
	caja.border_width_left = 3
	caja.content_margin_left = 12
	caja.content_margin_right = 20
	caja.content_margin_top = 9
	caja.content_margin_bottom = 9
	caja.shadow_color = Color(0, 0, 0, 0.4)
	caja.shadow_size = 14
	_logro.add_theme_stylebox_override("panel", caja)
	var h := _fila(12)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_logro.add_child(h)
	_logro.chapa = PlanoLogros.insignia(str(l.id), (48.0 if chico else 58.0) + dif * 4.0, true)
	_logro.chapa.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(_logro.chapa)
	var t := _columna(1)
	t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(t)
	t.add_child(_texto("LOGRO DESBLOQUEADO", 11, ORO))
	t.add_child(_texto(str(l.name), 16 if chico else 18, Color("f6ead0")))
	for c in [h, t] + t.get_children():
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_raiz.add_child(_logro)
	_logro.reset_size()
	var lado := _logro.get_combined_minimum_size()
	_logro.size = lado
	_logro.position = Vector2(_raiz.size.x - MARGEN - lado.x, MARGEN)
	_correr_marcador(lado.y + 10.0, AvisoLogro.ENTRA)
	_son("logro%d" % dif)
	await _logro.mostrar(dif, lado.x + MARGEN + 20.0, reduced)
	_logro.queue_free()
	_logro = null
	if _logros_por_avisar.size() <= 1:
		_correr_marcador(0.0, 0.3)


# El objetivo baja para dejarle el lugar al aviso, y después vuelve.
func _correr_marcador(cuanto: float, segundos: float) -> void:
	var baja := func(px: float) -> void: _marcador_margen.add_theme_constant_override("margin_top", roundi(px))
	var de := float(_marcador_margen.get_theme_constant("margin_top"))
	create_tween().tween_method(baja, de, MARGEN + cuanto, segundos).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


# El logro que se está avisando, o "" si ninguno (lo miran las pruebas).
func logro_a_la_vista() -> String:
	return str(_logros_por_avisar[0].id) if _logro != null else ""


# El plano ocupa toda la pantalla. Arriba, cuántos van y los botones; al apretar una insignia, a la
# derecha (con la pantalla parada, abajo), lo que se sabe de ese logro.
func _armar_logros() -> void:
	_logros = Control.new()
	_logros.set_anchors_preset(Control.PRESET_FULL_RECT)
	_logros.visible = false
	_raiz.add_child(_logros)
	_logros_plano = PlanoLogros.new()
	_logros_plano.eligio.connect(_se_eligio_logro)
	_logros_plano.abrio.connect(abrir_logro)
	_logros_plano.toco_el_plano.connect(cerrar_ficha_de_logro)
	_logros.add_child(_logros_plano)
	_logros_cab = _columna(4)
	_logros_cab.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_logros.add_child(_logros_cab)
	var f := _fila(10)
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_logros_cab.add_child(f)
	f.add_child(_con_sombra(_texto("LOGROS", 13, ORO)))
	_logros_cuenta = _con_sombra(_texto("", 13, TINTA))
	f.add_child(_logros_cuenta)
	_logros_teclas = _con_sombra(_texto("", 12, TENUE))
	_logros_cab.add_child(_logros_teclas)
	_logros_botones = _fila(8)
	_logros.add_child(_logros_botones)
	for k in [["−", 1.0 / 1.35], ["+", 1.35]]:
		var b := _boton(k[0])
		b.custom_minimum_size.x = 40
		b.pressed.connect(func(): _logros_plano.acercar(k[1]))
		_logros_botones.add_child(b)
	var cerrar := _boton("Cerrar", "", true)
	cerrar.pressed.connect(close_logros)
	_logros_botones.add_child(cerrar)
	_logros_panel = PanelContainer.new()
	_logros_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_logros_panel.add_theme_stylebox_override("panel", _caja(Color(0.047, 0.058, 0.086, 0.97), FILO, 4, 18))
	_logros_panel.visible = false
	_logros.add_child(_logros_panel)
	_logros_rollo = ScrollContainer.new()
	_logros_rollo.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_logros_panel.add_child(_logros_rollo)
	_logros_caja = _columna(10)
	_logros_caja.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_logros_rollo.add_child(_logros_caja)


func _con_sombra(l: Label) -> Label:
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
	l.add_theme_constant_override("shadow_offset_y", 1)
	return l


# ---------- configurar el mando ----------

# Pide los botones de a uno, con el que toca encendido en el dibujo. Quien lleva la cuenta es
# src/mando.gd: esto solo lo muestra.
var _mapeo: Control
var _mapeo_dibujo: Control
var _mapeo_ante: Label
var _mapeo_txt: Label
var _mapeo_nota: Label
var _mapeo_fabrica: Button
var _mapeo_omitir: Button
var _mapeo_cerrar: Button

func _armar_mapeo() -> void:
	var r := _pantalla(420)
	_mapeo = r[0]
	var v: VBoxContainer = r[1]
	_mapeo_ante = _texto("", 12, ORO)
	v.add_child(_mapeo_ante)
	_mapeo_dibujo = DibujoMando.new()
	v.add_child(_mapeo_dibujo)
	_mapeo_txt = _texto("", 19, TINTA, true)
	_mapeo_txt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_mapeo_txt)
	_mapeo_nota = _texto("", 13, TENUE, true)
	_mapeo_nota.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_mapeo_nota)
	var b := _fila(8)
	b.alignment = BoxContainer.ALIGNMENT_END
	v.add_child(b)
	_mapeo_fabrica = _boton("De fábrica", "pad_fabrica")
	b.add_child(_mapeo_fabrica)
	_mapeo_omitir = _boton("Omitir", "pad_omitir")
	b.add_child(_mapeo_omitir)
	_mapeo_cerrar = _boton("Cancelar", "pad_cerrar", true)
	b.add_child(_mapeo_cerrar)


# paso: el que se pide, de pasos ([acción, qué hace]); si ya no queda ninguno, avisa que está listo.
func show_mapeo(paso: int, pasos: Array, nota: String, guardado: bool) -> void:
	var listo := paso >= pasos.size()
	_mapeo_ante.text = "CONFIGURAR EL MANDO" + ("" if listo else "  ·  %d DE %d" % [paso + 1, pasos.size()])
	_mapeo_dibujo.accion = "" if listo else pasos[paso][0]
	_mapeo_dibujo.familia = mando
	_mapeo_txt.text = "Listo, quedó guardado" if listo else str(pasos[paso][1])
	if listo:
		_mapeo_nota.text = "Se puede volver a configurar cuando haga falta."
	elif nota != "":
		_mapeo_nota.text = nota
	elif paso < 2:
		_mapeo_nota.text = "Apretar en el mando el botón que está encendido en el dibujo."
	else:
		_mapeo_nota.text = "El de confirmar omite este paso. El de volver, vuelve al anterior."
	_mapeo_nota.add_theme_color_override("font_color", AMBAR if nota != "" and not listo else TENUE)
	_mapeo_fabrica.visible = guardado and paso == 0
	_mapeo_omitir.visible = not listo
	_mapeo_cerrar.text = "Cerrar" if listo else "Cancelar"
	_son("cursor" if paso > 0 else "menu")
	if not _mapeo.visible:
		_aparecer(_mapeo)


func mapeo_open() -> bool:
	return _mapeo.visible


func close_mapeo() -> void:
	if _mapeo.visible:
		_son("pagina")
	_mapeo.visible = false


func con_mandos(hay: bool) -> void:
	_btn_mando.visible = hay


# ¿la campaña elegida tiene logros? Si no, el botón no está.
func con_logros(hay: bool) -> void:
	_btn_logros.visible = hay


# lista: ver logros_de_la_campania() en main.gd. Abre en el último que se consiguió o, si todavía no
# hay ninguno, en lo que haya en el medio del plano.
func show_logros(lista: Array) -> void:
	_son("menu")
	_logros_panel.visible = false
	_logros_plano.quieto = reduced
	_aparecer(_logros)
	_acomodar_logros()
	var en := ""
	var cuando := ""
	for it in lista:
		var c: String = str(it.get("como", {}).get("cuando", "")) + str(it.get("como", {}).get("hora", ""))
		if it.conseguido and c >= cuando:
			cuando = c
			en = str(it.logro.id)
	if en == "":
		for it in lista:
			if en == "" or _logros_plano.lugar(str(it.logro.id)).length() < _logros_plano.lugar(en).length():
				en = str(it.logro.id)
	_abriendo_logros = true
	_logros_plano.poner(lista, en)
	_abriendo_logros = false
	_logros_cuenta.text = "%d de %d" % [_logros_plano.conseguidos().size(), lista.size()]
	_decir_como_se_recorre()


# Con qué se recorre el plano: se dice al abrir, y se va solo.
func _decir_como_se_recorre() -> void:
	var b: Dictionary = Mando.BOTONES[mando]
	_logros_teclas.text = "Palanca derecha: recorrer  ·  %s: alejar y acercar" % b.girar if mando != "teclado" else ""
	_logros_teclas.visible = mando != "teclado"
	if _logros_ayuda != null and _logros_ayuda.is_valid():
		_logros_ayuda.kill()
	_logros_teclas.modulate.a = 1.0
	_logros_ayuda = create_tween()
	_logros_ayuda.tween_interval(6.0)
	_logros_ayuda.tween_property(_logros_teclas, "modulate:a", 0.0, 1.2)


func recorrer_logros(px: Vector2) -> void:
	_logros_plano.mover(px)


# hacia: 1 acerca, -1 aleja.
func acercar_logros(hacia: int) -> void:
	_logros_plano.acercar(1.35 if hacia > 0 else 1.0 / 1.35)


# Se eligió otra insignia. Si la ficha está abierta, pasa a contar de esa.
func _se_eligio_logro(id: String) -> void:
	if not _abriendo_logros:
		_son("cursor")
	if _logros_panel.visible:
		_contar_logro(id)


# La ficha de un logro; apretándolo otra vez, se cierra.
func abrir_logro(id: String = "") -> void:
	if id == "":
		id = _logros_plano.elegido
	if _logros_panel.visible and _logro_abierto == id:
		cerrar_ficha_de_logro()
		return
	_logros_plano.elegir(id, false)
	_son("pagina")
	_contar_logro(id)
	if not _logros_panel.visible:
		_aparecer(_logros_panel)
	_acomodar_logros()
	_logros_plano.mostrar(id, false)


func _contar_logro(id: String) -> void:
	_logro_abierto = id
	for c in _logros_caja.get_children():
		_logros_caja.remove_child(c)
		c.queue_free()
	_logros_caja.add_child(_ficha_de_logro(_logros_plano.dato(id)))
	_logros_rollo.scroll_vertical = 0
	_acomodar_logros()


# Si había una ficha abierta, la cierra.
func cerrar_ficha_de_logro() -> bool:
	if not _logros_panel.visible:
		return false
	_logros_panel.visible = false
	_acomodar_logros()
	return true


func logros_open() -> bool:
	return _logros.visible


func close_logros() -> void:
	if _logros.visible:
		_son("pagina")
	_logros.visible = false


func _acomodar_logros() -> void:
	var w: float = _raiz.size.x
	var h: float = _raiz.size.y
	var aire := 24.0 if w > 1000 and h > 600 else 12.0
	_logros_cab.position = Vector2(aire, aire)
	_logros_botones.reset_size()
	_logros_botones.position = Vector2(w - aire - _logros_botones.size.x, aire)
	_logros_plano.size = _raiz.size
	var arriba := aire + _logros_botones.size.y + aire
	var libre := Rect2(0, 0, w, h)
	if _logros_panel.visible or _logro_abierto != "":
		var parado := w < h
		var lado := w - 2 * aire if parado else clampf(w * 0.27, 270.0, 380.0)
		var tope := h * 0.6 if parado else h - arriba - aire
		var alto := _medir_ficha(lado - 36.0) + 36.0
		var cabe := alto <= tope
		if not cabe:                                         # se desliza: la barra le come un poco de ancho
			_medir_ficha(lado - 48.0)
			alto = tope
		_logros_rollo.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED if cabe else ScrollContainer.SCROLL_MODE_AUTO
		_logros_panel.size = Vector2(lado, alto)
		_logros_panel.position = Vector2(aire, h - aire - alto) if parado else Vector2(w - aire - lado, maxf(arriba, (h - alto) / 2.0))
		if _logros_panel.visible and parado:
			libre.size.y = _logros_panel.position.y
		elif _logros_panel.visible:
			libre.size.x = _logros_panel.position.x
	_logros_plano.hueco = libre


# El alto de la ficha con ese ancho. El de un texto sale de su ancho: hay que dárselo antes de medir.
func _medir_ficha(ancho: float) -> float:
	_logros_caja.custom_minimum_size.x = ancho
	for ficha in _logros_caja.get_children():
		for c in ficha.get_children():
			c.size.x = ancho
			c.update_minimum_size()
	return _logros_caja.get_combined_minimum_size().y


# Un logro: el conseguido dice qué se hizo, cuándo, dónde y con quiénes. El que falta no dice ni cómo
# se llama, para no contar la historia antes de tiempo; con la campaña pasada, el nombre y una pista
# (ver logros_de_la_campania en main.gd).
func _ficha_de_logro(it: Dictionary) -> Control:
	var l: Dictionary = it.logro
	var v := _columna(10)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if not it.conseguido and not (it.pista and l.has("pista")):
		v.add_child(_texto("Sin descubrir", 22, TENUE, true))
		return v
	v.add_child(_texto("Conseguido" if it.conseguido else "Sin conseguir", 13, ORO if it.conseguido else TENUE))
	v.add_child(_texto(str(l.name), 24, Color("f1dcae") if it.conseguido else TINTA, true))
	v.add_child(_texto(str(l.text if it.conseguido else l.pista), 15, TENUE, true))
	var como := _como_se_consiguio(it.get("como", {})) if it.conseguido else []
	if not como.is_empty():
		var raya := ColorRect.new()
		raya.color = FILO
		raya.custom_minimum_size.y = 1
		v.add_child(raya)
		for r in como:
			v.add_child(_texto(r, 14, TINTA, true))
	return v


const MESES := ["enero", "febrero", "marzo", "abril", "mayo", "junio", "julio", "agosto", "septiembre", "octubre", "noviembre", "diciembre"]

# Lo que se anotó al conseguirlo, en renglones (ver Logros.conseguir). Los que son de antes de que se
# anotara no dicen nada.
static func _como_se_consiguio(como: Dictionary) -> Array:
	var out := []
	var f := str(como.get("cuando", "")).split("-")
	if f.size() == 3:
		out.append("El %d de %s de %s%s." % [int(f[2]), MESES[clampi(int(f[1]), 1, 12) - 1], f[0], ", a las %s" % como.hora if como.has("hora") else ""])
	if como.has("capitulo"):
		out.append("En «%s»%s." % [como.capitulo, ", en el turno %d" % int(como.turno) if int(como.get("turno", 0)) > 0 else ""])
	var con: Array = como.get("con", [])
	if not con.is_empty():
		out.append("En pie: %s." % (str(con[0]) if con.size() == 1 else "%s y %s" % [", ".join(con.slice(0, -1)), con[-1]]))
	return out


# ---------- los elencos guardados ----------

func _armar_elencos() -> void:
	var r := _pantalla(640)
	_elencos = r[0]
	_cerrar_al_tocar_afuera(_elencos, close_elencos)
	var v: VBoxContainer = r[1]
	v.add_child(_texto("Elencos", 22))
	v.add_child(_texto("Un elenco guardado sirve para empezar cualquier capítulo con esa tripulación, tal como estaba. Lo que se juega con él no cambia la campaña.", 14, TENUE, true))
	_elencos_rollo = ScrollContainer.new()
	_elencos_rollo.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(_elencos_rollo)
	_elencos_caja = _columna(8)
	_elencos_caja.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_elencos_rollo.add_child(_elencos_caja)
	var cerrar := _boton("Cerrar", "", true)
	cerrar.size_flags_horizontal = Control.SIZE_SHRINK_END
	cerrar.pressed.connect(close_elencos)
	v.add_child(cerrar)


const ELENCOS_A_MANO := 3        # cuántos se eligen desde el título; los demás, en su pantalla

# hay: la campaña elegida pasa su tripulación de un capítulo al otro. lista: los elencos
# guardados, del más nuevo al más viejo. uso: el id del que se está usando (0, ninguno).
func con_elencos(hay: bool, lista: Array, uso: int) -> void:
	_btn_elencos.visible = hay
	_fila_elencos.visible = hay and not lista.is_empty()
	for viejo in _fila_elencos.get_children().slice(1):
		_fila_elencos.remove_child(viejo)
		viejo.queue_free()
		if viejo == _foco:
			_foco = null
	var a_mano := lista.slice(0, ELENCOS_A_MANO)
	for e in lista.slice(ELENCOS_A_MANO):
		if int(e.id) == uso:                                # el que está en uso, siempre
			a_mano[-1] = e
	for e in [{"id": 0, "name": "Ninguno"}] + a_mano:
		var b := _boton(str(e.name), "elenco_usar_%d" % int(e.id))
		b.add_theme_font_size_override("font_size", 13)
		_ficha_de_titulo(b, int(e.id) == uso)
		_fila_elencos.add_child(b)


# El nombre de un capítulo de la campaña elegida, por su lugar (desde 0).
func nombre_de_capitulo(n: int) -> String:
	var lista: Array = TITULOS.get(campania, [])
	return str(lista[n][2]) if n >= 0 and n < lista.size() else ""


# lista: ver elencos_para_elegir() en main.gd.
func show_elencos(lista: Array) -> void:
	if not _elencos.visible:
		_son("menu")
		_aparecer(_elencos)
		_elencos_rollo.scroll_vertical = 0
	_foco = null
	for c in _elencos_caja.get_children():
		_elencos_caja.remove_child(c)
		c.queue_free()
	for it in lista:
		_elencos_caja.add_child(_ficha_de_elenco(it))
	_acomodar_elencos()
	await get_tree().process_frame
	_acomodar_elencos()


func elencos_open() -> bool:
	return _elencos.visible


func close_elencos() -> void:
	if _elencos.visible:
		_son("pagina")
	_elencos.visible = false


func _acomodar_elencos() -> void:
	var ancho: float = minf(640, _raiz.size.x - 2 * MARGEN - 40)
	_elencos_rollo.custom_minimum_size = Vector2(ancho, minf(_elencos_caja.get_combined_minimum_size().y + 2, maxf(80, _tope_ayuda() - (90 if _raiz.size.x < 600 else 40))))      # en un teléfono, la explicación ocupa más renglones


# Un elenco: de qué capítulo viene, quiénes lo forman y con qué nivel, y qué se puede hacer con él.
func _ficha_de_elenco(it: Dictionary) -> Control:
	var campana: bool = int(it.id) == 0
	var nueva: bool = int(it.id) < 0                        # la historia desde el principio
	var caja := PanelContainer.new()
	caja.add_theme_stylebox_override("panel", _caja(Color(ORO, 0.08) if it.en_uso else Color(1, 1, 1, 0.04), Color(ORO, 0.55) if it.en_uso else Color(1, 1, 1, 0.08), 3, 12))
	var v := _columna(9)
	caja.add_child(v)
	var cab := _fila(10)
	v.add_child(cab)
	cab.add_child(_texto(str(it.name), 17, Color("f1dcae") if it.en_uso else TINTA))
	var capitulo := nombre_de_capitulo(it.de)
	var de := _texto_corto(13, TENUE)
	de.text = " · ".join(["desde el capítulo 1" if nueva else "", ("después de «%s»" % capitulo) if capitulo != "" else "", str(it.fecha)].filter(func(x): return x != ""))
	de.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	de.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	cab.add_child(de)
	var fila := cab
	if _raiz.size.x < 600:                                  # en un teléfono, los botones van en su renglón
		fila = _fila(10)
		fila.alignment = BoxContainer.ALIGNMENT_END
		v.add_child(fila)
	if nueva:
		fila.add_child(_boton("Empezar", "reiniciar", true))
		v.add_child(_texto("La tripulación del principio, con sus niveles de entonces. Los elencos guardados quedan.", 13, TENUE, true))
	else:
		if not campana:
			fila.add_child(_boton("Borrar", "elenco_borrar_%d" % it.id))
		elif it.avanzo:
			fila.add_child(_boton("Guardar una copia", "elenco_guardar"))
		if not it.en_uso:
			fila.add_child(_boton("Usar", "elenco_usar_%d" % it.id, true))
		elif not campana:
			fila.add_child(_boton("Dejar de usar", "elenco_usar_0"))
		else:
			var uso := _texto("En uso", 14, ORO)
			uso.custom_minimum_size = Vector2(70, 40)
			uso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			uso.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			fila.add_child(uso)
	if campana and not it.avanzo:
		v.add_child(_texto("Todavía no terminó ningún capítulo. Cuando termine uno, su tripulación se puede guardar.", 13, TENUE, true))
	var caras := HFlowContainer.new()
	caras.add_theme_constant_override("h_separation", 8)
	caras.add_theme_constant_override("v_separation", 6)
	v.add_child(caras)
	for p in it.gente:
		caras.add_child(_cara_de_elenco(p))
	return caja


const CABEZA := Rect2(0.215, 0.23, 0.6, 0.6)     # dónde está la cabeza en el busto de una miniatura

# La cara de un tripulante y, debajo, su nombre y su nivel.
func _cara_de_elenco(p: Dictionary) -> Control:
	var v := _columna(0)
	var marco := PanelContainer.new()
	marco.clip_contents = true
	marco.add_theme_stylebox_override("panel", _caja(Color("1b2230"), Color(1, 1, 1, 0.16), 3, 1))
	if p.preso:
		marco.tooltip_text = "En el calabozo"
	var r := _retratera(56, 56)
	r.texture = _de_cerca(retrato(str(p.id)))
	r.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	r.modulate.a = 0.45 if p.preso else 1.0
	marco.add_child(r)
	v.add_child(marco)
	for par in [[str(p.name), 11, TENUE], ["Nv %d" % p.lvl, 12, TINTA]]:
		var n := _texto(par[0], par[1], par[2])
		n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(n)
	return v


# Los bustos de las miniaturas son cuadrados y dejan mucho aire alrededor: acá, solo la cabeza.
func _de_cerca(t: Texture2D) -> Texture2D:
	if t.get_width() != t.get_height():                     # una lámina, que ya viene de cerca
		return t
	var a := AtlasTexture.new()
	a.atlas = t
	a.region = Rect2(Vector2(CABEZA.position) * t.get_width(), CABEZA.size * t.get_width())
	return a


# En la pantalla del final: el botón para guardar la tripulación que quedó.
func ofrecer_guardar(si: bool) -> void:
	_fin_guarda.visible = si
	_fin_guarda.disabled = false
	_fin_guarda.text = "Guardar elenco"


func elenco_guardado(bien: bool) -> void:
	_fin_guarda.disabled = true
	_fin_guarda.text = "Elenco guardado" if bien else "No se pudo guardar"
	if _foco == _fin_guarda:
		_foco = null


# En la pantalla del final de un capítulo, los logros que se consiguieron en él.
func show_logros_del_final(lista: Array) -> void:
	for c in _fin_logros.get_children():
		_fin_logros.remove_child(c)
		c.queue_free()
	for l in lista:
		var caja := PanelContainer.new()
		caja.add_theme_stylebox_override("panel", _caja(Color(ORO, 0.1), Color(ORO, 0.4), 3, 10))
		_fin_logros.add_child(caja)
		var h := _fila(12)
		caja.add_child(h)
		h.add_child(PlanoLogros.insignia(str(l.id), 64, true))
		var t := _columna(1)
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(t)
		t.add_child(_texto("Logro conseguido: %s" % l.name, 14, Color("f1dcae")))
		t.add_child(_texto(str(l.text), 13, TENUE, true))
	_fin_logros.visible = not lista.is_empty()


# El objetivo del capítulo y cómo viene la partida.
func show_goal(s: Dictionary) -> void:
	_son("menu")
	_llenar_objetivo(s)
	_aparecer(_meta)


func _llenar_objetivo(s: Dictionary) -> void:
	_meta_aparte.visible = false
	_meta_pie.visible = true
	if s.get("kind") == "motin":
		var filas: Array = _filas_del_motin(s)
		var nodos := [_meta_cayo, _meta_lena, _meta_vecinos]
		for i in nodos.size():
			nodos[i].visible = i < filas.size()
			if i < filas.size():
				nodos[i].text = "· %s%s" % [filas[i].texto, ": %s" % filas[i].valor if filas[i].has("valor") else ""]
				nodos[i].add_theme_color_override("font_color", filas[i].get("valor_color", TINTA))
		_meta_suelo.visible = not Game.in_vault(s)
		_meta_suelo.add_theme_color_override("font_color", TENUE)
		if Game.in_vault(s):
			_meta_pie.text = "Aquí no hay turnos ni peligro. Se puede mirar de cerca lo que hay antes de llegar a la baliza: ahí termina el capítulo."
			return
		_meta_pie.text = aviso_del_motin(s)
		_meta_suelo.text = "No hay límite de turnos. El enjambre ataca a quien tenga más cerca, sea del bando que sea, y por cada uno que cae entra otro."
		return
	if s.get("kind") == "sacudida":
		var total: int = s.racimos.size()
		var sueltos: int = total - Game.clusters_left(s).size()
		_meta_cayo.visible = true
		_meta_lena.visible = true
		_meta_suelo.visible = true
		_meta_suelo.add_theme_color_override("font_color", TENUE)
		_meta_cayo.text = "%s Soltar los racimos del casco (%d de %d)" % ["✔" if sueltos == total else "·", sueltos, total]
		_meta_cayo.add_theme_color_override("font_color", VERDE if sueltos == total else TINTA)
		_meta_lena.text = "· Después, agarrarse antes de que la nave acelere"
		_meta_lena.add_theme_color_override("font_color", TINTA)
		_meta_vecinos.text = "· Que siga alguien en pie"
		_meta_vecinos.add_theme_color_override("font_color", TINTA)
		_meta_pie.text = "Para soltar uno: 1) abrir la compuerta de la sala hacia la que va a caer todo, con su manivela; 2) llevar enemigos al pasillo de las flechas, que caen por ahí y le pegan; 3) terminar el turno de la descarga con todos los demás agarrados."
		_meta_suelo.text = "El casco aguanta %s más. Quien está en el control de la gravedad elige hacia qué lado cae todo." % _plural(int(s.aguanta), "descarga", "descargas")
		return
	if s.get("kind") == "helada":
		var f: Dictionary = Game.frost_left(s)
		var cunas: int = s.cunas.filter(func(c): return c.get("hace_falta", false)).size()
		_meta_cayo.visible = true
		_meta_lena.visible = true
		_meta_suelo.visible = false
		_meta_cayo.text = "%s Despertar a los que duermen abajo (%d de %d)" % ["✔" if f.duermen == 0 else "·", cunas - f.duermen, cunas]
		_meta_cayo.add_theme_color_override("font_color", VERDE if f.duermen == 0 else TINTA)
		_meta_lena.text = "%s Llegar todos a la plataforma del montacargas, al fondo del depósito (%d de %d)" % ["✔" if f.suben == f.son else "·", f.suben, f.son]
		_meta_lena.add_theme_color_override("font_color", VERDE if f.suben == f.son else TINTA)
		_meta_vecinos.text = "%s Que no quede ningún bicho despierto (ahora: %d)" % ["✔" if f.despiertos == 0 else "·", f.despiertos]
		_meta_vecinos.add_theme_color_override("font_color", VERDE if f.despiertos == 0 else TINTA)
		_meta_pie.text = "El calor de quien se acerca les quita hielo a los congelados, más cuanto más cerca. Los que sigan congelados no impiden subir, pero pueden volver más adelante."
		return
	if s.get("kind") == "casco":
		var total: int = s.breaches.size()
		var cerradas: int = total - Game.open_breaches(s).size()
		_meta_cayo.visible = true
		_meta_suelo.visible = false
		_meta_cayo.text = "%s Soldar las grietas del casco (%d de %d)" % ["✔" if cerradas == total else "·", cerradas, total]
		_meta_cayo.add_theme_color_override("font_color", VERDE if cerradas == total else TINTA)
		var vista: bool = s.flags.get("antena", false)
		_meta_lena.visible = s.flags.get("ir_antena", false)
		_meta_lena.text = "%s Revisar la antena de popa" % ("✔" if vista else "·")
		_meta_lena.add_theme_color_override("font_color", VERDE if vista else TINTA)
		_meta_vecinos.text = "· Volver todos a la esclusa"
		_meta_vecinos.add_theme_color_override("font_color", TINTA)
		_meta_pie.text = "Un golpe empuja cuatro casillas, el de un cortador seis, y hay vacío alrededor. En la zanja nada mueve a nadie. A quien sale despedido lo sostiene su compañero mientras tenga los pies en la nave, pero el tirón también lo arrastra a él. El cable da siete casillas."
		return
	if s.get("kind") == "tunel":
		var abiertas: int = Game.open_breaches(s).size()
		_meta_cayo.visible = true
		_meta_lena.visible = true
		_meta_suelo.visible = true
		_meta_suelo.add_theme_color_override("font_color", TENUE)
		if s.parte == "tunel":
			_meta_cayo.text = "· Llegar con el carro a la sala grande (faltan %s)" % _plural(Game.cart_left(s), "casilla", "casillas")
			_meta_lena.text = "· Sellar las grietas (abiertas: %d de %d)" % [abiertas, Game.hull_max(s)]
			_meta_vecinos.text = "· Que siga en pie alguien en el carro"
			_meta_pie.text = "El carro se maneja una vez por turno, sin gastarle la acción a nadie. Lo que quede sin sellar sigue abierto en la sala."
			_meta_suelo.text = "Desde que el perforador llega a la bodega, golpea la puerta en cada turno."
		elif Game.fell(s):
			_meta_cayo.text = "✔ Derribar al perforador mayor"
			_meta_lena.text = "· Limpiar la sala (en pie: %d)" % Game._bichos_en_pie(s)
			_meta_vecinos.text = "· Que siga alguien en pie"
			_meta_pie.text = "Muerto el perforador, ya no llega más enjambre, ni por el túnel ni por las grietas."
			_meta_suelo.text = ""
		elif Game.opening(s) == "cuenta":
			var quedan: int = int(s.apertura.quedan)
			_meta_cayo.text = "· Salir todos por la compuerta de servicio (adentro: %d)" % Game.still_in_hall(s).size()
			_meta_lena.text = "· Antes de que la antesala se abra al vacío (%s)" % ("este turno" if quedan <= 1 else "quedan %d turnos" % quedan)
			_meta_vecinos.text = "· Que salga alguien con vida"
			_meta_pie.text = "La puerta de la bodega cedió, y el perforador quedó trabado con la cabeza del otro lado: ya no corre ni golpea. El enjambre sí."
			_meta_suelo.text = "A quien quede adentro cuando se termine la cuenta se lo lleva el vacío. El enjambre no pisa la compuerta."
		elif Game.opening(s) == "detenida":
			var quedan: int = int(s.apertura.quedan)
			_meta_cayo.text = "· Derribar al perforador mayor, y después limpiar la sala"
			_meta_lena.text = "· Antes de que tire la segunda puerta (%s)" % ("este turno" if quedan <= 1 else "quedan %d turnos" % quedan)
			_meta_vecinos.text = "· Que siga alguien en pie"
			_meta_pie.text = "Al hacer fuerza se le separan las placas: se le puede pegar en las casillas marcadas, a los dos costados y en la cola, todos los turnos. No responde."
			_meta_suelo.text = "Si la tira, llega a la bodega y se pierde la partida."
		else:
			_meta_cayo.text = "· Derribar al perforador mayor, y después limpiar la sala"
			_meta_lena.text = "· Que la puerta de la bodega aguante (%s)" % _plural(int(s.puerta.hp), "golpe", "golpes")
			_meta_vecinos.text = "· Sellar las grietas (abiertas: %d de %d)" % [abiertas, Game.hull_max(s)]
			_meta_pie.text = "Con la coraza cerrada nada lo lastima. Corre en línea recta hacia quien lleve el señuelo: si se estrella contra una columna, abre la coraza."
			_meta_suelo.text = "Cada columna aguanta un solo choque, y al caer abre una grieta (si el choque lo mata, no)."
		_meta_cayo.add_theme_color_override("font_color", TINTA)
		_meta_lena.add_theme_color_override("font_color", ROJO if s.parte == "sala" and int(s.puerta.hp) <= 3 and not Game.fell(s) else TINTA)
		_meta_vecinos.add_theme_color_override("font_color", ROJO if s.parte == "sala" and abiertas >= Game.hull_max(s) - 1 else TINTA)
		return
	if s.get("kind") == "cosecha":
		var arrasada: bool = s.flags.get("arrasada", false)
		var salvada: int = Game.food_of(s)
		var adentro: int = Game.still_inside(s).size()
		_meta_cayo.visible = true
		_meta_lena.visible = true
		_meta_cayo.text = "%s Llevar comida a la antesala (a salvo: %s)" % ["✔" if salvada > 0 else "·", _plural(salvada, "caja", "cajas")]
		_meta_cayo.add_theme_color_override("font_color", VERDE if salvada > 0 else TINTA)
		if arrasada:
			_meta_lena.text = "· Volver a la antesala (adentro todavía: %d)" % adentro
			_meta_lena.add_theme_color_override("font_color", VERDE if adentro == 0 else ROJO)
			_meta_vecinos.text = "· La compuerta se cierra %s" % ("al final de este turno" if Game.closing_in(s) <= 1 else "en %d turnos" % Game.closing_in(s))
			_meta_vecinos.add_theme_color_override("font_color", ROJO)
		else:
			_meta_lena.text = "· Canteros sanos: %d · infestados: %d" % [Game.beds_in(s, "sano"), Game.beds_in(s, "infestado")]
			_meta_lena.add_theme_color_override("font_color", TINTA)
			_meta_vecinos.text = "· Con cada cantero: defenderlo, cosecharlo o, si se infestó, quemarlo desde afuera"
			_meta_vecinos.add_theme_color_override("font_color", TINTA)
		_meta_pie.text = "Es toda la comida que va a quedar para el resto de la campaña." if arrasada else "Un cantero maduro rinde dos cajas; sin madurar, una."
		_meta_suelo.visible = true
		_meta_suelo.text = "Quien quede en la sala, o en el umbral, cuando se cierre la compuerta, muere." if arrasada else "Quien carga una caja no pelea y camina un paso menos."
		_meta_suelo.add_theme_color_override("font_color", ROJO if arrasada else TENUE)
		return
	if s.get("kind") == "descanso":
		var quedan: int = Game.rest_left(s)
		var sum: Dictionary = Game.supplies(s)
		var partes := []
		for tipo in ["raciones", "botiquin", "celulas", "chapas"]:
			var hay := 0
			for k in s.get("cajas", []):
				if str(k.tipo) == tipo:
					hay += 1
			if hay > 0:
				partes.append("%s %d/%d" % [{"raciones": "Raciones", "botiquin": "Botiquín", "celulas": "Células", "chapas": "Chapas"}[tipo], int(sum.get(tipo, 0)), hay])
		var abiertas: int = Game.open_doors(s)
		_meta_cayo.visible = true
		_meta_lena.visible = true
		_meta_cayo.text = "· Llevar al comedor la mayor cantidad de suministros antes de que termine el turno franco (%s)" % ("es el último turno" if quedan <= 1 else "quedan %d turnos" % quedan)
		_meta_cayo.add_theme_color_override("font_color", TINTA)
		_meta_lena.text = "   %s" % " · ".join(partes)
		_meta_lena.add_theme_color_override("font_color", TENUE)
		_meta_vecinos.text = "%s Terminar con la mayor cantidad de compuertas de la cubierta cerradas (abiertas: %d)" % ["✔" if abiertas == 0 else "·", abiertas]
		_meta_vecinos.add_theme_color_override("font_color", VERDE if abiertas == 0 else TINTA)
		var it = Game.intruder(s)
		var anda: bool = s.flags.get("llego", false) and it != null and Game.on_map(it)
		if anda:
			_meta_aparte.visible = true
			_meta_aparte.text = "· %s: registrar las terminales del pasillo de servicio (%d de %d), o no investigar.\n   En los dos casos, retirarse por donde entró antes de que termine el turno franco." % [it.name, s.get("pruebas", []).size(), s.get("terminals", []).size()]
		_meta_pie.visible = false
		_meta_suelo.visible = true
		_meta_suelo.text = "Cada compuerta de la cubierta que quede abierta le deja paso al enjambre en lo que sigue%s." % (". Las del pasillo de servicio no cuentan" if anda else "")
		_meta_suelo.add_theme_color_override("font_color", TENUE)
		return
	if s.get("kind") == "deshielo":
		var falta: int = Game.thaw_in(s)
		var listo: bool = s.flags.get("thawed", false)
		var bichos := 0
		var adentro := 0
		var afuera := 0
		var caidos := 0
		var capsulas := []
		for u in s.units:
			if u.team == "enemy":
				if Game.on_map(u):
					bichos += 1
			elif u.has("cosa"):
				capsulas.append("%s %s" % [u.wakes.name, "rota" if not u.alive else ("abierta" if u.escaped else "%d/%d" % [u.hp, u.maxhp])])
			elif u.escaped:
				afuera += 1
			elif u.alive:
				adentro += 1
			else:
				caidos += 1
		_meta_cayo.visible = true
		_meta_lena.visible = true
		_meta_cayo.text = "✔ Deshielo terminado" if listo else "· Aguantar el deshielo (%s)" % ("se abren al final de este turno" if falta == 1 else "faltan %d turnos" % falta)
		_meta_cayo.add_theme_color_override("font_color", VERDE if listo else TINTA)
		_meta_lena.text = "· Cápsulas: %s" % " · ".join(capsulas)
		_meta_lena.add_theme_color_override("font_color", TINTA)
		_meta_vecinos.text = "%s %s (queda enjambre: %d)" % ["✔" if listo and bichos == 0 else "·", "Limpiar la sala" if listo else "Después, limpiar la sala", bichos]
		_meta_vecinos.add_theme_color_override("font_color", VERDE if listo and bichos == 0 else TINTA)
		_meta_pie.text = "Tripulación en la sala: %d · retirados: %d · caídos: %d" % [adentro, afuera, caidos]
		_meta_suelo.visible = true
		_meta_suelo.text = "Ya no entra más enjambre: queda limpiar la sala." if listo else "De esta sala no hay retirada. Si se rompen todas las cápsulas de la tarima, la sala se da por perdida y quien siga en pie sale corriendo."
		var revienta := _registro_en(s)
		if revienta >= 0:
			_meta_suelo.text += "\n\nEl registro del piso revienta %s." % ("al final de este turno" if revienta == 0 else "en %s" % _plural(revienta, "turno", "turnos"))
		_meta_suelo.add_theme_color_override("font_color", TENUE)
		return
	if s.has("kind"):
		var abiertas: int = Game.open_breaches(s).size()
		var total: int = s.breaches.size()
		var bichos := 0
		var adentro := 0
		var afuera := 0
		var caidos := 0
		for u in s.units:
			if u.team == "enemy":
				if Game.on_map(u):
					bichos += 1
			elif u.escaped:
				afuera += 1
			elif u.alive:
				adentro += 1
			else:
				caidos += 1
		_meta_cayo.visible = true
		_meta_lena.visible = true
		_meta_cayo.text = "%s Sellar las aberturas (%d/%d)" % ["✔" if abiertas == 0 else "·", total - abiertas, total]
		_meta_cayo.add_theme_color_override("font_color", VERDE if abiertas == 0 else TINTA)
		_meta_lena.text = "%s Limpiar la sala (queda enjambre: %d)" % ["✔" if bichos == 0 else "·", bichos]
		_meta_lena.add_theme_color_override("font_color", VERDE if bichos == 0 else TINTA)
		if s.flags.get("mustFlee", false):
			_meta_vecinos.text = "✘ Sin ingenieros: hay que retirarse"
			_meta_vecinos.add_theme_color_override("font_color", ROJO)
		else:
			_meta_vecinos.text = "· O retirarse por el pasillo (la sala se pierde)"
			_meta_vecinos.add_theme_color_override("font_color", TENUE)
		_meta_pie.text = "Tripulación en la sala: %d · retirados: %d · caídos: %d" % [adentro, afuera, caidos]
		var racha: int = Game.gust_in(s)
		_meta_suelo.visible = s.flags.get("sawGust", false)      # de la racha no se habla hasta que la avisan
		_meta_suelo.text = "Descompresión al final de este turno." if racha == 0 else ("Ya no hay descompresión." if racha < 0 else "Descompresión en %s." % _plural(racha, "turno", "turnos"))
		_meta_suelo.add_theme_color_override("font_color", ROJO if racha == 0 else TENUE)
		return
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
	var left: int = Game.turns_left(s)
	var filas: int = s.h - s.fallen
	var suelo: String = "Queda 1 fila de suelo" if filas == 1 else "Quedan %d filas de suelo" % filas
	_meta_suelo.visible = true
	_meta_suelo.text = "%s: aguanta %s más." % [suelo, _plural(left, "turno", "turnos")]
	_meta_suelo.add_theme_color_override("font_color", ROJO if left <= 4 else TENUE)


func _marcar(l: Label, u: Dictionary, texto: String) -> void:
	l.text = ("✔ " if u.escaped else ("✘ " if not u.alive else "· ")) + texto
	l.add_theme_color_override("font_color", VERDE if u.escaped else (ROJO if not u.alive else TINTA))


func goal_open() -> bool:
	return _meta.visible


func close_goal() -> void:
	if _meta.visible:
		_son("pagina")
	_meta.visible = false


# ---------- el foco: las pantallas con botones, sin ratón ----------

# En las pantallas con varios botones (el título, el final, una pregunta, quiénes suben al
# carro) las flechas o la cruceta llevan un marco de botón en botón, y Enter o ✕ lo aprieta.
# El marco no se ve hasta que se usa: con el ratón o el dedo no hace falta.
var mando := "teclado"                      # con qué se juega: una clave de Mando.BOTONES
var _foco: Button = null
var _anillo: Control
var _anillo_caja: StyleBoxFlat
var _anillo_en := Rect2()

func _armar_foco() -> void:
	_anillo = Control.new()
	_anillo.set_anchors_preset(Control.PRESET_FULL_RECT)
	_anillo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_anillo.draw.connect(_dibujar_foco)
	_raiz.add_child(_anillo)
	_anillo_caja = _caja(Color(1, 1, 1, 0.07), Color("fff3d6"), 7, 0, 2)
	_nombrar_teclas()


# La pantalla de más arriba, si es de las que se recorren con el foco.
func _con_foco() -> Control:
	for p in [_mapeo, _preg, _meta, _elencos, _logros, _ayuda, _fin, _titulo, _suben]:
		if p.visible:
			return p if p in [_preg, _elencos, _logros, _fin, _titulo, _suben] else null
	return null


func _botones_de(pantalla: Control) -> Array:
	return pantalla.find_children("*", "Button", true, false).filter(func(b): return b.is_visible_in_tree() and not b.disabled)


# El botón del que se parte: el principal de esa pantalla.
func _principal_de(pantalla: Control, lista: Array) -> Button:
	var cual: Button = _preg_si
	if pantalla == _titulo:
		cual = _btn_continuar if _btn_continuar.visible else _btn_empezar
	elif pantalla == _fin:
		cual = _fin_sigue if _fin_sigue.visible else _fin_otra
	elif pantalla == _suben:
		cual = _suben_grilla.get_child(0)
	elif pantalla == _logros:
		cual = _logros_plano.boton(_logros_plano.elegido)
	return cual if lista.has(cual) else (lista[0] if not lista.is_empty() else null)


func mover_foco(dx: int, dy: int) -> void:
	var p := _con_foco()
	if p == null:
		return
	if p == _logros:
		_mover_por_logros(dx, dy)
		return
	var lista := _botones_de(p)
	if not lista.has(_foco):
		_foco = _principal_de(p, lista)
	var otro := _vecino_en_filas(lista, dy) if p == _elencos and dy != 0 else _vecino(lista, dx, dy)
	if otro != null:
		_foco = otro
		_son("cursor")
		if _elencos_rollo.is_ancestor_of(otro):
			_elencos_rollo.ensure_control_visible(otro.get_parent().get_parent().get_parent())
			_elencos_rollo.ensure_control_visible(otro)


# En el plano de los logros el foco es la insignia elegida.
func _mover_por_logros(dx: int, dy: int) -> void:
	var id := _logros_plano.saltar(dx, dy)
	if id != "":
		_foco = _logros_plano.boton(id)


# El botón más cercano hacia ese lado. De costado, el de la misma fila o, si se acabó, el que
# sigue en el mismo grupo (los capítulos ocupan más de un renglón).
func _vecino(lista: Array, dx: int, dy: int) -> Button:
	if _foco == null:
		return null
	var a := _foco.get_global_rect()
	var mejor: Button = null
	var menos := INF
	for b in lista:
		if b == _foco:
			continue
		var r: Rect2 = b.get_global_rect()
		var lejos := INF
		if dx != 0:
			if r.position.y < a.end.y and r.end.y > a.position.y and signf(r.get_center().x - a.get_center().x) == float(dx):
				lejos = absf(r.get_center().x - a.get_center().x)
		else:
			var hueco := r.position.y - a.end.y if dy > 0 else a.position.y - r.end.y
			if hueco > -4.0:
				lejos = hueco * 20.0 + absf(r.get_center().x - a.get_center().x)
		if lejos < menos:
			menos = lejos
			mejor = b
	if mejor == null and dx != 0:
		var i := lista.find(_foco) + dx
		if i >= 0 and i < lista.size() and lista[i].get_parent() == _foco.get_parent():
			mejor = lista[i]
	return mejor


# En una lista que se desliza, arriba y abajo es la fila anterior o la que sigue, aunque no se
# vea; de sus botones, el último.
func _vecino_en_filas(lista: Array, dy: int) -> Button:
	var i := lista.find(_foco)
	while i >= 0 and i < lista.size() and lista[i].get_parent() == _foco.get_parent():
		i += dy
	if i < 0 or i >= lista.size():
		return null
	while i + 1 < lista.size() and lista[i + 1].get_parent() == lista[i].get_parent():
		i += 1
	return lista[i]


# Aprieta el botón con el foco. Devuelve si había uno.
func apretar_foco() -> bool:
	var p := _con_foco()
	if p == null or _foco == null or not _botones_de(p).has(_foco):
		return false
	_foco.pressed.emit()
	return true


# Quita el marco: volvió el ratón.
func sin_foco() -> void:
	_foco = null


func _ver_foco() -> void:
	var p := _con_foco()
	if p != null and mando != "teclado" and (_foco == null or not _botones_de(p).has(_foco)):
		_foco = _principal_de(p, _botones_de(p))           # con el mando siempre hay uno marcado
	var donde := _lugar_del_foco()
	if donde != _anillo_en:                                 # solo cuando se mueve: rehacerlo en cada cuadro le cuesta caro a la placa
		_anillo_en = donde
		_anillo.queue_redraw()


func _lugar_del_foco() -> Rect2:
	var p := _con_foco()
	if p == null or _foco == null or not is_instance_valid(_foco) or not p.is_ancestor_of(_foco) or not _foco.is_visible_in_tree() or _foco.has_meta("sin_marco"):
		return Rect2()
	return _foco.get_global_rect().grow(4)


func _dibujar_foco() -> void:
	if _anillo_en.has_area():
		_anillo.draw_style_box(_anillo_caja, _anillo_en)


# Con las flechas, en una pantalla de solo texto: lo desliza.
func rodar(px: float) -> void:
	if _det.visible:
		_det.rodar(px)
	elif _ayuda.visible:
		_ayuda_rollo.scroll_vertical += int(px)
	elif _logros.visible:
		_logros_rollo.scroll_vertical += int(px)
	elif _elencos.visible:
		_elencos_rollo.scroll_vertical += int(px)


# Los dos renglones con que termina toda ayuda: cómo se maneja sin ratón.
func _ayuda_teclado(ademas: String = "") -> String:
	return "Teclado: flechas o WASD mueven el cursor, Enter confirma (sobre una casilla vacía abre el menú), Esc cancela, F abre la ficha de quien está bajo el cursor (y otra vez F recorre sus datos: flechas para elegir uno, Re Pág y Av Pág si no entra todo), N (o Tab) elige la siguiente pieza sin mover, P muestra la zona de peligro, M abre el menú, %sQ y E giran la cámara, + y − acercan y alejan." % ademas


func _ayuda_mando() -> String:
	var b: Dictionary = Mando.BOTONES[mando if mando != "teclado" else "ps"]
	return "Mando: la cruceta o la palanca izquierda mueven el cursor, {confirmar} confirma, {volver} cancela, {ficha} abre la ficha (y otra vez {ficha} recorre sus datos: la cruceta elige uno, la palanca derecha corre el texto si no entra todo), {siguiente} elige la siguiente pieza sin mover ({anterior}, la anterior), {peligro} muestra la zona de peligro, {menu} abre el menú, {girar} giran la cámara, igual que la palanca derecha hacia los costados; hacia arriba acerca y hacia abajo aleja. Si algún botón hace otra cosa, se pueden configurar todos con el botón del mando, en el título, o desde el menú del mapa.".format(b)


# Cómo se llama el botón de una acción, según con qué se juega.
func tecla(accion: String) -> String:
	return str(Mando.BOTONES[mando].get(accion, ""))


func usar(con: String) -> void:
	if con == mando:
		return
	mando = con
	_nombrar_teclas()
	if _det.visible:
		_det.renombrar()


func _nombrar_teclas() -> void:
	var con_mando := mando != "teclado"
	var angosta := _raiz.size.x < 600
	_cartel_pie.text = ("%s para seguir" % tecla("confirmar")) if con_mando else "Espacio o un toque para seguir"
	_dlg_saltar.text = ("Saltar   %s" % tecla("saltar")) if con_mando else "Saltar"
	if _logros.visible:
		_acomodar_logros()
	_ficha_ver.text = "Ficha" if angosta else "Ficha  %s" % tecla("ficha")


# Se está hablando y la escena se puede saltar.
func se_puede_saltar() -> bool:
	return _dlg.visible and _dlg_saltar.visible


func modal_open() -> bool:
	return _ayuda.visible or _logros.visible or _elencos.visible or _preg.visible or _fin.visible or _titulo.visible or _meta.visible or _sube.visible or _elec.visible or _suben.visible or _det.visible or _mapeo.visible


# sigue: la campaña tiene un capítulo más y este terminó de una forma que deja seguir.
func show_end(s: Dictionary, sigue: bool = false) -> void:
	toast("")                                   # que no quede un aviso viejo detrás del velo
	_fin_sigue.visible = sigue
	_fin_logros.visible = false
	var lista: Array = TITULOS.get(campania, [])
	_fin_sigue.text = "Seguir al capítulo %s" % (str(lista[capitulo + 1][0]).get_slice(" ", 1) if capitulo + 1 < lista.size() else str(capitulo + 2))
	if sigue:
		_opacar(_fin_otra)                      # el botón principal es seguir
	else:
		_destacar(_fin_otra)
	if s.get("kind") == "deshielo":
		_fin_del_relevo(s, sigue)
		return
	if s.get("kind") == "descanso":
		_fin_del_descanso(s, sigue)
		return
	if s.get("kind") == "cosecha":
		_fin_de_la_cosecha(s, sigue)
		return
	if s.get("kind") == "tunel":
		_fin_del_tunel(s, sigue)
		return
	if s.get("kind") == "casco":
		_fin_del_casco(s, sigue)
		return
	if s.get("kind") == "helada":
		_fin_de_la_helada(s, sigue)
		return
	if s.get("kind") == "sacudida":
		_fin_de_la_sacudida(s, sigue)
		return
	if s.get("kind") == "motin":
		_fin_del_motin(s, sigue)
		return
	if s.has("kind"):
		_fin_de_la_sala(s)
		if sigue:
			_fin_otra.text = "Jugar de nuevo"
		return
	var win: bool = s.result == "victory"
	_fin_antetitulo.text = "CAPÍTULO 1 · LA PODA"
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
		_fin_stats.remove_child(c)
		c.queue_free()
	for par in [["Turno", s.turn], ["Vecinos a salvo", a_salvo], ["Vecinos perdidos", s.lostNpc], ["Guardias caídos", caidos]]:
		_fin_stats.add_child(_dato(par[0], str(par[1])))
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
	_aparecer(_fin)
	_ver_marcador()


# El final de la sala de popa: asegurada, perdida (retirada) o sin sobrevivientes.
func _fin_de_la_sala(s: Dictionary) -> void:
	var win: bool = s.result == "victory"
	var retirada: bool = s.result == "retreat"
	_fin_antetitulo.text = "CIMBEL · EL QUINTO GOLPE"
	_fin_titulo.text = "Sala asegurada" if win else ("Sala perdida" if retirada else "Sin sobrevivientes")
	_fin_titulo.add_theme_color_override("font_color", VERDE if win else (AMBAR if retirada else ROJO))
	var caidos := []
	var bichos := 0
	var retirados := 0
	for u in s.units:
		if u.team == "enemy":
			if not u.alive:
				bichos += 1
		elif not u.alive:
			caidos.append(u.name)
		elif u.escaped:
			retirados += 1
	var selladas: int = s.breaches.size() - Game.open_breaches(s).size()
	if win:
		_fin_txt.text = "Las cuatro aberturas quedaron soldadas y no queda nada vivo adentro que no sea de la tripulación. La sala trasera de la Candelaria aguanta."
	elif retirada:
		_fin_txt.text = "La tripulación cierra la compuerta del pasillo y da la sala por perdida. Lo que entró por el casco se queda con ella."
	else:
		_fin_txt.text = "Nadie volvió de la sala trasera."
	for c in _fin_stats.get_children():
		_fin_stats.remove_child(c)
		c.queue_free()
	for par in [["Turno", s.turn], ["Aberturas selladas", "%d/%d" % [selladas, s.breaches.size()]], ["Enjambre abatido", bichos], ["Bajas", caidos.size()]]:
		_fin_stats.add_child(_dato(par[0], str(par[1])))
	var notas := []
	if not caidos.is_empty():
		notas.append("Cayeron: %s." % ", ".join(caidos))
	if win or retirada:
		notas.append_array(_notas_de_lealtad(s))
	if win:
		notas.append("El capitán conserva su prestigio ante la tripulación." if caidos.is_empty() else "La sala se sostuvo, pero la tripulación va a recordar a qué precio.")
	elif retirada:
		notas.append("El capitán pierde prestigio para el resto del viaje: ordenó defender la sala trasera y la sala se perdió.")
		if s.reason == "sin_ingeniera":
			notas.append("Sin Greta no hay quien suelde el casco.")
	else:
		notas.append("Conviene retirarse a tiempo: una sala perdida cuesta prestigio, no la tripulación entera.")
	_fin_eleccion.text = " ".join(notas)
	_fin_otra.text = "Jugar de nuevo" if win else "Reintentar"
	_aparecer(_fin)
	_ver_marcador()


# El final de la sala de relevo: asegurada (con las cápsulas que hayan llegado a abrirse),
# perdida (todas las cápsulas rotas, o la retirada) o sin sobrevivientes.
func _fin_del_relevo(s: Dictionary, sigue: bool) -> void:
	var win: bool = s.result == "victory"
	var retirada: bool = s.result == "retreat"
	_fin_antetitulo.text = "CIMBEL · DESHIELO"
	_fin_titulo.text = "Sala asegurada" if win else ("Sala perdida" if retirada else "Sin sobrevivientes")
	_fin_titulo.add_theme_color_override("font_color", VERDE if win else (AMBAR if retirada else ROJO))
	var caidos := []
	var bichos := 0
	var despiertos := []                    # los que salieron de su cápsula
	var dormidos := []                      # los que murieron en la suya, sin llegar a despertar
	var capsulas := 0
	for u in s.units:
		if u.team == "enemy":
			if not u.alive:
				bichos += 1
		elif u.has("cosa"):
			capsulas += 1
			if u.alive and u.escaped:
				despiertos.append(u.wakes.name)
			else:
				dormidos.append(u.wakes.name)
		elif not u.alive:
			caidos.append(u.name)
	if win:
		if dormidos.is_empty():
			_fin_txt.text = "Las cápsulas se abrieron a tiempo y en la sala de relevo no queda nada vivo que no sea de la tripulación. %s." % ("%s ya está en pie" % despiertos[0] if despiertos.size() == 1 else "%s ya están en pie" % _enumerar(despiertos))
		else:
			_fin_txt.text = "La sala de relevo quedó limpia, pero no todas las cápsulas llegaron a abrirse. %s. %s, en pleno deshielo." % [
				"Despertó %s" % despiertos[0] if despiertos.size() == 1 else "Despertaron %s" % _enumerar(despiertos),
				"%s murió en la suya" % dormidos[0] if dormidos.size() == 1 else "%s murieron en las suyas" % _enumerar(dormidos)]
	elif retirada:
		_fin_txt.text = "Las cápsulas se rompieron antes de que terminara el deshielo y quienes dormían adentro murieron. Quien sigue en pie sale corriendo, sella la puerta por fuera y da la sala por perdida. La campaña sigue."
	else:
		_fin_txt.text = "Nadie salió de la sala de relevo."
	for c in _fin_stats.get_children():
		_fin_stats.remove_child(c)
		c.queue_free()
	for par in [["Turno", s.turn], ["Cápsulas abiertas", "%d/%d" % [despiertos.size(), capsulas]], ["Enjambre abatido", bichos], ["Bajas", caidos.size() + dormidos.size()]]:
		_fin_stats.add_child(_dato(par[0], str(par[1])))
	var notas := []
	if not caidos.is_empty():
		notas.append("Cayeron: %s." % ", ".join(caidos))
	if win or retirada:
		notas.append_array(_notas_de_lealtad(s))
	if not dormidos.is_empty():
		notas.append("%s: %s." % ["Murió en su cápsula" if dormidos.size() == 1 else "Murieron en sus cápsulas", _enumerar(dormidos)])
	var debiles: Array = s.units.filter(func(u): return u.team == "player" and u.alive and u.get("debil", false)).map(func(u): return str(u.name))
	if win and not debiles.is_empty():
		notas.append("El ciclo se cortó antes de tiempo: %s con una cuarta parte menos de sus números, para toda la campaña." % ("%s queda" % debiles[0] if debiles.size() == 1 else "%s quedan" % _enumerar(debiles)))
	if win:
		var am = Game.unit_by_id(s, "amparo")
		if am != null and am.alive:
			notas.append("Amparo toma el botiquín de Noemí: cura la mitad hasta que sube de nivel y aprende el oficio.")
		# quien queda en su cuna: Robles, salvo que se trajeran las tres; Dante, si se trajo una
		var en_cuna: Array = s.get("sleepers", []).filter(func(d): return str(d.id) in ["dante", "robles"]).map(func(d): return str(d.name))
		if en_cuna.size() == 1:
			notas.append("%s sigue dormido en su cuna fría: no se lo despertó, y despertará más adelante." % en_cuna[0])
		elif en_cuna.size() > 1:
			notas.append("%s siguen dormidos en sus cunas frías: no se los despertó, y despertarán más adelante." % _enumerar(en_cuna))
		notas.append("Despertar es política: ahora son más los que van a opinar sobre la orden del capitán.")
	elif retirada:
		notas.append("El capitán pierde prestigio para el resto del viaje: mandó despertar a la gente y la sala se perdió.")
		var frios: Array = s.get("sleepers", []).map(func(d): return str(d.name))
		if not frios.is_empty():
			notas.append("%s en las cunas frías, con la sala infestada: para recuperar a quien quedó adentro habrá que volver." % ("%s sigue dormido" % frios[0] if frios.size() == 1 else "%s siguen dormidos" % _enumerar(frios)))
	else:
		notas.append("Las cápsulas no se defienden solas, pero tampoco valen la tripulación entera: quien queda malherido puede apartarse de la pelea.")
	if (win or retirada) and not sigue:
		notas.append("La campaña sigue en el capítulo 3, que todavía no está hecho.")
	_fin_eleccion.text = " ".join(notas)
	_fin_otra.text = "Jugar de nuevo" if win or retirada else "Reintentar"
	_aparecer(_fin)
	_ver_marcador()


# El final de la sala de agricultura: cuánta comida se salvó, para qué quedó la rama y a
# quién costó.
func _fin_de_la_cosecha(s: Dictionary, sigue: bool) -> void:
	var win: bool = s.result == "victory"
	_fin_antetitulo.text = "CIMBEL · LA ÚLTIMA COSECHA"
	_fin_titulo.text = "Sala perdida" if win else "Sin sobrevivientes"
	_fin_titulo.add_theme_color_override("font_color", AMBAR if win else ROJO)
	var caidos := []
	var adentro := []
	var bichos := 0
	for u in s.units:
		if u.team == "enemy":
			if not u.alive:
				bichos += 1
		elif not u.alive:
			(adentro if u.get("adentro", false) else caidos).append(str(u.name))
	var salvada: int = Game.food_of(s)
	var perdidos: int = Game.beds_in(s, "arrasado") + Game.beds_in(s, "quemado")
	if not win:
		_fin_txt.text = "En la sala de agricultura no quedó nadie en pie."
	elif salvada == 0:
		_fin_txt.text = "La sala de agricultura ya no existe, y de ahí no salió una sola caja de comida."
	else:
		_fin_txt.text = "La sala de agricultura ya no existe. En la antesala %s de comida: es toda la que hay para el resto de la campaña." % ("quedó una caja" if salvada == 1 else "quedaron %d cajas" % salvada)
	for c in _fin_stats.get_children():
		_fin_stats.remove_child(c)
		c.queue_free()
	for par in [["Comida", salvada], ["Canteros cosechados", "%d/%d" % [Game.beds_in(s, "cosechado"), s.canteros.size()]], ["Enjambre caído", bichos], ["Bajas", caidos.size() + adentro.size()]]:
		_fin_stats.add_child(_dato(par[0], str(par[1])))
	var notas := []
	if not caidos.is_empty():
		notas.append("Cayeron: %s." % ", ".join(caidos))
	if not adentro.is_empty():
		notas.append("%s del otro lado de la compuerta: %s." % ["Quedó" if adentro.size() == 1 else "Quedaron", ", ".join(adentro)])
	if win:
		if perdidos > 0:
			notas.append("Se perdieron %s." % _plural(perdidos, "cantero", "canteros"))
		notas.append("Antes de cada capítulo, Vera reparte la comida: la ración entera gasta dos cajas y la media, una.")
		if Game.hace_falta_suplir(s):
			notas.append("Vera toma el puesto de Clara: desde el capítulo que sigue pelea con la tripulación, con su burbuja y su señuelo.")
		notas.append({"comida": "De la rama del árbol sale fruta: la despensa suma una caja antes de cada capítulo.",
			"medicina": "De la rama del árbol sale medicina: cada tripulante lleva una dosis de adrenalina por capítulo.",
			"aire": "La rama del árbol limpia el aire: en los dos primeros turnos de cada capítulo, todos se mueven una casilla más."}[str(s.get("decisiones", {}).get("rama", "comida"))])
		notas.append_array(_notas_de_lealtad(s))
	else:
		notas.append("Quien lleva una caja no pelea: conviene que alguien le cubra el camino hasta la antesala.")
	_fin_eleccion.text = " ".join(notas)
	_fin_otra.text = "Jugar de nuevo" if win else "Reintentar"
	_aparecer(_fin)
	_ver_marcador()


# El final de la garganta: cayó el perforador, se perdió la antesala (y él con ella), o la nave
# no aguantó.
func _fin_del_tunel(s: Dictionary, _sigue: bool) -> void:
	var win: bool = s.result == "victory"
	var retirada: bool = s.result == "retreat"
	_fin_antetitulo.text = "CIMBEL · LA GARGANTA"
	_fin_titulo.text = "Cayó el perforador" if win else ("Antesala perdida" if retirada else ("La nave se partió" if s.reason == "casco" else ("Llegó a la bodega" if s.reason == "pared" else "Sin sobrevivientes")))
	_fin_titulo.add_theme_color_override("font_color", VERDE if win else (AMBAR if retirada else ROJO))
	var caidos := []
	var bichos := 0
	for u in s.units:
		if u.team == "enemy":
			if not u.alive and not u.has("coraza"):
				bichos += 1
		elif not u.alive:
			caidos.append(str(u.name))
	var abiertas: int = Game.open_breaches(s).size()
	var hp: int = int(s.puerta.hp) if s.has("puerta") else int(s.sala.puerta.hp)
	var adentro: Array = Game.left_in_hall(s)
	if win and s.has("apertura"):
		_fin_txt.text = "Quiroga detuvo la apertura, y el perforador mayor murió con la cabeza metida en la puerta. La antesala sigue en pie, y la segunda puerta aguantó."
	elif win:
		_fin_txt.text = "El perforador mayor murió a pasos de la puerta de la bodega, y en la sala no quedó enjambre. La puerta sigue cerrada, y solo hay una tarjeta que la abre."
	elif retirada and s.reason == "carro":
		_fin_txt.text = "Nadie volvió del carro. La antesala se soltó al vacío con el perforador adentro, y la bodega sigue cerrada."
	elif retirada and not adentro.is_empty():
		_fin_txt.text = "La puerta cedió, y la antesala entera se abrió al vacío con el perforador y con %s adentro. La bodega sigue cerrada." % ("una persona" if adentro.size() == 1 else "%d personas" % adentro.size())
	elif retirada and s.has("apertura"):
		_fin_txt.text = "La puerta cedió, y la antesala entera se abrió al vacío con el perforador adentro. Salieron todos los que seguían en pie. La bodega sigue cerrada."
	elif retirada:
		_fin_txt.text = "La puerta cedió, y la antesala entera se soltó al vacío con el perforador adentro. La bodega sigue cerrada."
	elif s.reason == "pared":
		_fin_txt.text = "El perforador tiró la segunda puerta y entró. Lo que pasó después no está en ningún registro."
	elif s.reason == "casco":
		_fin_txt.text = "Demasiadas grietas abiertas a la vez. El casco cedió de punta a punta."
	else:
		_fin_txt.text = "Nadie quedó en pie en la antesala de la bodega."
	for c in _fin_stats.get_children():
		_fin_stats.remove_child(c)
		c.queue_free()
	for par in [["Turno", s.turn], ["Puerta", "%d/%d" % [hp, int(s.sala.puerta.hp)]], ["Grietas abiertas", abiertas], ["Bajas", caidos.size()]]:
		_fin_stats.add_child(_dato(par[0], str(par[1])))
	var notas := []
	if not caidos.is_empty():
		notas.append("Cayeron: %s." % ", ".join(caidos))
	if win or retirada:
		for id in ["robles", "dante"]:
			var u = Game.unit_by_id(s, id)
			if s.flags.get("desperto_%s" % id, false) and u != null and u.alive:
				notas.append("%s está despierto y pasa a ser parte de la tripulación." % u.name)
		if abiertas > 0:
			notas.append("%s: por ahí va a seguir entrando el enjambre." % ("Quedó una grieta abierta" if abiertas == 1 else "Quedaron %d grietas abiertas" % abiertas))
	if retirada:
		notas.append("El capitán pierde prestigio para el resto del viaje: soltó media cubierta para que nada llegara a esa puerta.")
		notas.append("En el próximo capítulo el descanso dura diez turnos.")
	if win or retirada:
		notas.append_array(_notas_de_lealtad(s))
	elif s.reason == "pared":
		notas.append("Con las placas separadas se le puede pegar a los dos costados y en la cola, y no responde: conviene que quien pega fuerte ya esté al lado cuando se detiene la apertura.")
	elif s.reason == "casco":
		notas.append("Las grietas se sueldan desde el carro, a dos casillas, y la espuma las tapa desde más lejos. Cada columna que cae abre una más.")
	else:
		notas.append("Quien lleva el señuelo se lleva también a todo el enjambre: conviene que tenga una columna cerca y a alguien que lo cubra.")
	_fin_eleccion.text = " ".join(notas)
	_fin_otra.text = "Jugar de nuevo" if win or retirada else "Reintentar"
	_aparecer(_fin)
	_ver_marcador()


# El final del turno franco: lo que quedó en el comedor y para qué sirve, las compuertas
# abiertas, lo que leyó quien se llevó la tarjeta y lo que el capitán hizo con él.
func _fin_del_descanso(s: Dictionary, sigue: bool) -> void:
	var win: bool = s.result == "victory"
	_fin_antetitulo.text = "CIMBEL · PUERTAS ADENTRO"
	_fin_titulo.text = "Cambio de guardia" if win else "Sin sobrevivientes"
	_fin_titulo.add_theme_color_override("font_color", VERDE if win else ROJO)
	var caidos := []
	var bichos := 0
	var it = Game.intruder(s)
	for u in s.units:
		if u.team == "enemy":
			if not u.alive:
				bichos += 1
		elif not u.alive and not u.has("cosa") and not u.get("ejecutado", false):
			caidos.append(str(u.name))
	var sum: Dictionary = Game.supplies(s)
	var cajas: int = Game.supplies_total(s)
	var total: int = s.get("cajas", []).size()
	var abiertas: int = Game.open_doors(s)
	var leidos: int = s.get("pruebas", []).size()
	var juicio: String = str(s.get("decisiones", {}).get("juicio", ""))
	if not win:
		_fin_txt.text = "En la cubierta central no quedó nadie en pie."
	elif cajas == 0:
		_fin_txt.text = "Termina el turno franco y la tripulación vuelve a sus puestos con las manos vacías: de los depósitos no salió una sola caja."
	else:
		_fin_txt.text = "Termina el turno franco y la tripulación vuelve a sus puestos. En el comedor %s, de las %d que había en los depósitos." % ["quedó una caja" if cajas == 1 else "quedaron %d cajas" % cajas, total]
	for c in _fin_stats.get_children():
		_fin_stats.remove_child(c)
		c.queue_free()
	for par in [["Cajas", "%d/%d" % [cajas, total]], ["Compuertas abiertas", abiertas], ["Registros leídos", "%d/%d" % [leidos, s.get("terminals", []).size()]], ["Bajas", caidos.size() + (1 if juicio == "espacio" else 0)]]:
		_fin_stats.add_child(_dato(par[0], str(par[1])))
	var notas := []
	if not caidos.is_empty():
		notas.append("Cayeron: %s." % ", ".join(caidos))
	if win:
		var guardada: int = int(s.get("despensa", 0)) + int(sum.get("raciones", 0))
		notas.append("Despensa: vacía." if guardada == 0 else "Despensa: %s de comida." % _plural(guardada, "caja", "cajas"))
		var dosis: int = int(sum.get("botiquin", 0))
		if dosis > 0:
			notas.append("Botiquín: %s de adrenalina para cada uno." % ("una dosis" if dosis == 1 else "%d dosis" % dosis))
		var celulas: int = int(sum.get("celulas", 0))
		if celulas > 0:
			notas.append("Células: las armas hacen %d más de daño." % celulas)
		var chapas: int = int(sum.get("chapas", 0))
		if chapas > 0:
			notas.append("Chapas: %s para el casco." % ("un parche" if chapas == 1 else "%d parches" % chapas))
		if abiertas > 0:
			notas.append("%s: por ahí va a pasar el enjambre." % ("Quedó una compuerta abierta" if abiertas == 1 else "Quedaron %d compuertas abiertas" % abiertas))
		else:
			notas.append("La cubierta quedó cerrada.")
		if it != null:
			var quien := str(it.name)
			if not it.alive and juicio != "espacio":
				notas.append("%s no volvió del pasillo de servicio, y lo que averiguó se perdió con él." % quien)
			elif juicio == "espacio":
				notas.append("El capitán mandó lanzar a %s al espacio. Lo que había averiguado se fue con él, y casi toda la tripulación le perdió lealtad al capitán." % quien)
			elif juicio == "preso":
				notas.append("%s queda prisionero: la tripulación lo pierde hasta que alguien lo saque de ahí%s." % [quien, "" if leidos == 0 else ", y se lleva al calabozo lo que leyó"])
			elif juicio == "nada":
				notas.append("El capitán amonestó a %s delante de todos y lo dejó en su puesto: pierde prestigio." % quien)
			elif s.flags.get("descubierto", false):
				notas.append("Todos vieron que %s le robó la tarjeta al capitán, y el capitán no pudo castigarlo: pierde prestigio." % quien)
			elif leidos > 0:
				notas.append("%s volvió a la mesa con %s, y el capitán no sabe nada." % [quien, "un registro leído" if leidos == 1 else "%d registros leídos" % leidos])
			else:
				notas.append("%s volvió a la mesa sin haber leído nada." % quien)
		notas.append_array(_notas_de_lealtad(s))
		if not sigue:
			notas.append("La campaña sigue en el capítulo que viene.")
	else:
		notas.append("Con los mamparos del comedor cerrados, al enjambre le cuesta llegar a la mesa: conviene no abrir más compuertas de las que se puedan vigilar.")
	_fin_eleccion.text = " ".join(notas)
	_fin_otra.text = "Jugar de nuevo" if win else "Reintentar"
	_aparecer(_fin)
	_ver_marcador()


# El final del casco: las grietas, quién no volvió, la antena, y de qué lado quedó cada uno.
func _fin_del_casco(s: Dictionary, sigue: bool) -> void:
	var win: bool = s.result == "victory"
	var retirada: bool = s.result == "retreat"
	_fin_antetitulo.text = "CIMBEL · EL MISMO CABLE"
	_fin_titulo.text = "Casco cerrado" if win else ("Casco perdido" if retirada else "Sin sobrevivientes")
	_fin_titulo.add_theme_color_override("font_color", VERDE if win else (AMBAR if retirada else ROJO))
	var caidos := []
	var al_vacio := []
	for u in s.units:
		if u.team == "player" and not u.alive:
			(al_vacio if u.get("vacio", false) else caidos).append(str(u.name))
	var total: int = s.breaches.size()
	var cerradas: int = total - Game.open_breaches(s).size()
	if win:
		_fin_txt.text = "Las tres grietas quedaron cerradas por afuera, y la esclusa se cerró. Lo que viene detrás de la nave ya no cabe en ninguna cuenta."
	elif retirada:
		_fin_txt.text = "La esclusa se cerró con %s sin soldar. El casco de la bodega se da por perdido." % ("una grieta" if total - cerradas == 1 else "%d grietas" % (total - cerradas))
	else:
		_fin_txt.text = "Nadie volvió a la esclusa."
	for c in _fin_stats.get_children():
		_fin_stats.remove_child(c)
		c.queue_free()
	for par in [["Turno", s.turn], ["Grietas", "%d/%d" % [cerradas, total]], ["Antena", "revisada" if s.flags.get("antena", false) else "sin revisar"], ["Bajas", caidos.size() + al_vacio.size()]]:
		_fin_stats.add_child(_dato(par[0], str(par[1])))
	var notas := []
	if not caidos.is_empty():
		notas.append("Cayeron: %s." % ", ".join(caidos))
	if not al_vacio.is_empty():
		notas.append("%s: %s." % ["Quedó a la deriva" if al_vacio.size() == 1 else "Quedaron a la deriva", ", ".join(al_vacio)])
	if win or retirada:
		if retirada:
			notas.append("El capitán pierde prestigio.")
		notas.append_array(_notas_de_lealtad(s))
		notas.append_array(_notas_de_los_bandos(s))
		if not sigue:
			notas.append("Es el último capítulo hecho hasta ahora.")
	else:
		notas.append("No hay límite de turnos: se puede ir de a una grieta, con alguien que cubra a quien suelda. Conviene que de cada cable uno se quede en la zanja, donde ningún golpe lo mueve, y que trabaje el otro. No hace falta acabar con el enjambre: por cada uno que cae sube otro.")
	_fin_eleccion.text = " ".join(notas)
	_fin_otra.text = "Jugar de nuevo" if win or retirada else "Reintentar"
	_aparecer(_fin)
	_ver_marcador()


# La cubierta de carga: quiénes suben, qué les contaron y qué quedó congelado abajo.
func _fin_de_la_helada(s: Dictionary, sigue: bool) -> void:
	var win: bool = s.result == "victory"
	_fin_antetitulo.text = "CIMBEL · TODOS ARRIBA"
	_fin_titulo.text = "Todos arriba" if win else "Sin sobrevivientes"
	_fin_titulo.add_theme_color_override("font_color", VERDE if win else ROJO)
	var caidos := []
	for u in s.units:
		if u.team == "player" and not u.alive:
			caidos.append(str(u.name))
	var quedan: int = Game.statues(s).size()
	if win:
		_fin_txt.text = "El montacargas subió con todos, y los de la bodega están de pie." + (" Abajo %s." % ("quedó un bicho congelado: puede volver a aparecer" if quedan == 1 else "quedaron %d bichos congelados: pueden volver a aparecer" % quedan) if quedan > 0 else " Abajo no quedó ni uno congelado.")
	else:
		_fin_txt.text = "Nadie volvió de la cubierta de carga. La radio no llegaba: arriba se enteraron por el silencio."
	for c in _fin_stats.get_children():
		_fin_stats.remove_child(c)
		c.queue_free()
	for par in [["Turno", s.turn], ["Despiertos", "%d/%d" % [s.contado.size(), s.cunas.filter(func(c): return c.get("hace_falta", false)).size()]], ["Congelados que quedan", quedan], ["Bajas", caidos.size()]]:
		_fin_stats.add_child(_dato(par[0], str(par[1])))
	var notas := []
	if not caidos.is_empty():
		notas.append("Cayeron: %s." % ", ".join(caidos))
	if win:
		for id in s.contado:
			var c: Dictionary = s.contado[id]
			var quien = Game.unit_by_id(s, id)
			var saco = Game.unit_by_id(s, str(c.por))
			if quien != null and quien.alive and saco != null:
				notas.append("A %s lo que pasó se lo contó %s%s." % [quien.name, saco.name, {"capitan": ", que confía en el capitán", "contra": ", que desconfía del capitán", "duda": ", que no toma partido"}.get(str(c.version), "")])
		notas.append_array(_notas_de_lealtad(s))
		if not sigue:
			notas.append("Es el último capítulo hecho hasta ahora.")
	else:
		notas.append("No hay límite de turnos ni refuerzos. El calor de varios se suma, y cuanto más cerca, más calienta: conviene pasar de a uno, sin pegarse a los congelados. Y en el depósito, esperarlos desde la entrada.")
	_fin_eleccion.text = " ".join(notas)
	_fin_otra.text = "Jugar de nuevo" if win else "Reintentar"
	_aparecer(_fin)
	_ver_marcador()


func _fin_de_la_sacudida(s: Dictionary, sigue: bool) -> void:
	var win: bool = s.result == "victory"
	_fin_antetitulo.text = "CIMBEL · LA SACUDIDA"
	_fin_titulo.text = "Rumbo fijo" if win else ("Sin sobrevivientes" if s.reason == "todos" else "El casco se abrió")
	_fin_titulo.add_theme_color_override("font_color", VERDE if win else ROJO)
	var caidos := []
	for u in s.units:
		if u.team == "player" and not u.alive:
			caidos.append(str(u.name))
	var total: int = s.racimos.size()
	var sueltos: int = total - Game.clusters_left(s).size()
	if win:
		_fin_txt.text = "Sin el enjambre encima, la nave aceleró de golpe y se paró de punta. La pared del fondo de la sala trasera no aguantó. Lo que queda apunta derecho al planeta."
	elif s.reason == "todos":
		_fin_txt.text = "No quedó nadie agarrado a nada. La gravedad siguió descargando sola, de un lado al otro."
	else:
		_fin_txt.text = "Fueron demasiadas descargas con el enjambre encima: el casco se abrió por las juntas."
	for c in _fin_stats.get_children():
		_fin_stats.remove_child(c)
		c.queue_free()
	for par in [["Turno", s.turn], ["Racimos sueltos", "%d/%d" % [sueltos, total]], ["Tirados al espacio", int(s.cuentas.get("afuera", 0))], ["Bajas", caidos.size()]]:
		_fin_stats.add_child(_dato(par[0], str(par[1])))
	var notas := []
	if not caidos.is_empty():
		notas.append("Cayeron: %s." % ", ".join(caidos))
	if win:
		notas.append_array(_notas_de_los_bandos(s))
		notas.append_array(_notas_de_lealtad(s))
		if not sigue:
			notas.append("Es el último capítulo hecho hasta ahora.")
	else:
		notas.append("Conviene elegir una sola punta por vez: su compuerta abierta, la gravedad hacia ese lado, y el resto agarrado o lejos del pasillo con cada descarga, para que lo que venga detrás caiga solo.")
	_fin_eleccion.text = " ".join(notas)
	_fin_otra.text = "Jugar de nuevo" if win else "Reintentar"
	_aparecer(_fin)
	_ver_marcador()


# El motín: con qué rumbo quedó la nave, qué se hizo con quien perdió y quiénes no llegaron.
func _fin_del_motin(s: Dictionary, sigue: bool) -> void:
	var win: bool = s.result == "victory"
	var destino := str(s.decisiones.get("destino", ""))
	var manda := _como_se_llama(s, s.manda)
	var contra := _como_se_llama(s, s.contra)
	var baja: bool = s.gana == "planeta" or destino == "baja"
	_fin_antetitulo.text = "CIMBEL · MANTENER ENCENDIDO"
	_fin_titulo.text = ("Rumbo al planeta" if baja else "Sigue encendida") if win else "Sin sobrevivientes"
	_fin_titulo.add_theme_color_override("font_color", VERDE if win else ROJO)
	var muertos := []
	for u in s.units:
		if u.team != "enemy" and not u.alive and not u.get("caido", false):
			muertos.append(str(u.name))
	if not win:
		_fin_txt.text = "No quedó nadie en pie. La baliza siguió latiendo unos días más, y después se apagó."
	elif s.gana == "planeta":
		_fin_txt.text = "La nave baja. La baliza %s." % ("se queda arriba, con quien la mantenga encendida" if destino == "baliza" else "se queda arriba, sin nadie que la cuide")
	elif s.gana == "mision":
		_fin_txt.text = "%s conserva la nave, y la nave conserva el rumbo: lejos de todos, con el enjambre detrás." % manda
	elif s.reason == "tarde":
		_fin_txt.text = "Ibarra murió sin ver lo que había adentro. Los demás ahora lo saben, y siguen."
	elif destino == "baja":
		_fin_txt.text = "No quedaba nadie que diera la orden. La nave baja."
	else:
		_fin_txt.text = "Nadie ganó, porque nadie peleó. Ahora todos saben qué llevan, y siguen." if Game.crew(s).size() > 1 else "No quedaba con quién discutirlo. La nave sigue."
	for c in _fin_stats.get_children():
		_fin_stats.remove_child(c)
		c.queue_free()
	for par in [["Turno", s.turn], ["Quedaron en el suelo", s.get("cayeron", []).size() + muertos.size()], ["Bajas", muertos.size()]]:
		_fin_stats.add_child(_dato(par[0], str(par[1])))
	var notas := []
	if not muertos.is_empty():
		notas.append("No sobrevivieron: %s." % _enumerar(muertos))
	if win and s.get("duelo", false):
		notas.append("No quedaba nadie más a bordo.")
	elif win and s.modo in ["timon", "boveda"]:
		var nombres := func(lado: String) -> Array: return Game.side_ids(s, lado).filter(func(id): return id != s.manda and id != s.contra).map(func(id): return _como_se_llama(s, id))
		for lado in [[manda if manda != "" else "la misión", nombres.call("mision")], [contra, nombres.call("planeta")]]:
			notas.append("Con %s: %s." % [lado[0], _enumerar(lado[1])] if not lado[1].is_empty() else "Con %s, nadie más." % lado[0])
	var reo: String = contra if s.gana == "mision" else manda
	if win and reo != "":
		match destino:
			"perdona": notas.append((("%s baja también." if s.get("duelo", false) else "%s baja con los demás.") if s.gana == "planeta" else "%s sigue a bordo, sin castigo.") % reo)
			"encierra": notas.append(("%s baja en el calabozo." if s.gana == "planeta" else "%s queda en el calabozo.") % reo)
			"espacio": notas.append("A %s lo sacaron por la esclusa." % reo)
			"baliza":
				var con: Array = Game.keepers(s).map(func(id): return _como_se_llama(s, id))
				notas.append("%s se queda a cuidar la baliza%s." % [reo, ", con %s" % _enumerar(con) if not con.is_empty() else ""])
	if win:
		notas.append_array(_notas_de_lealtad(s))
		if not sigue:
			notas.append("Es el último capítulo hecho hasta ahora.")
	else:
		notas.append("Quien cae no muere en el momento: si se lo levanta y se lo deja en una sala, vuelve a ponerse de pie cuando todo termina.")
	_fin_eleccion.text = " ".join(notas)
	_fin_otra.text = "Jugar de nuevo" if win else "Reintentar"
	_aparecer(_fin)
	_ver_marcador()


# De qué lado quedó cada uno, sin contar a los dos que discuten.
func _notas_de_los_bandos(s: Dictionary) -> Array:
	var contra = Game.unit_by_id(s, str(s.get("contra", "")))
	if contra == null or not contra.alive or not Game._capitan_vivo(s):
		return []
	var lados: Dictionary = Game.sides(s)
	var nombres := func(ids: Array) -> Array: return ids.map(func(id): return str(Game.unit_by_id(s, id).name))
	var notas := []
	if lados.contra.is_empty() and not lados.capitan.is_empty():
		notas.append("Nadie se pondría hoy del lado de %s." % str(contra.name))
	elif not lados.contra.is_empty():
		notas.append("Del lado de %s: %s." % [str(contra.name), _enumerar(nombres.call(lados.contra))])
	if not lados.capitan.is_empty():
		notas.append("Del lado del capitán: %s." % _enumerar(nombres.call(lados.capitan)))
	if not lados.dudan.is_empty():
		notas.append("Sin decidirse: %s." % _enumerar(nombres.call(lados.dudan)))
	return notas


# Lo que esta partida le cambió a la lealtad de los que siguen en la tripulación: quién no
# perdona una muerte (duelo, en src/data/elenco.js) y para qué lado se movió cada uno. Lo
# primero se cuenta en el primer final en que esa persona ya es de la tripulación: Dante, por
# ejemplo, se entera al despertar de lo que pasó en la sala de popa.
func _notas_de_lealtad(s: Dictionary) -> Array:
	var notas := []
	var antes: Dictionary = s.get("legado", {})
	var leg: Dictionary = Game.legado(s)
	var ya := {}
	for c in antes.get("caidos", []):
		if not c.get("dormido", false):
			ya[str(c.id)] = true
	for c in leg.caidos:
		if c.get("dormido", false):
			continue
		var d = Data.ELENCO.get(str(c.id), {}).get("duelo")
		if not (d is Dictionary) or not d.has("nota") or not leg.tripulacion.has(d.who):
			continue
		if not ya.has(str(c.id)) or not antes.get("tripulacion", {}).has(d.who):
			notas.append(str(d.nota))
	if not leg.tripulacion.has(Game.CAPITAN):
		return notas
	var suben := []
	var bajan := []
	var igual := 0
	for id in leg.tripulacion:
		var hoy = Game.loyalty_by(str(id), leg.lealtad)
		if hoy == null:
			continue
		var era: float = float(Game.loyalty_by(str(id), antes.get("lealtad", {})))
		if hoy > era:
			suben.append(str(leg.tripulacion[id].name))
		elif hoy < era:
			bajan.append(str(leg.tripulacion[id].name))
		else:
			igual += 1
	if not suben.is_empty():
		notas.append("Confían más en el capitán: %s." % ("todos" if bajan.is_empty() and igual == 0 else _enumerar(suben)))
	if not bajan.is_empty():
		notas.append("Confían menos en el capitán: %s." % ("todos" if suben.is_empty() and igual == 0 else _enumerar(bajan)))
	return notas


# Una cantidad de lealtad: "3", "−0,5"; con_signo, también el más: "+1".
static func con_medios(n: float) -> String:
	var a := absf(n)
	return ("−" if n < 0 else "") + (str(int(a)) if a == floorf(a) else ("%.1f" % a).replace(".", ","))


static func con_signo(n: float) -> String:
	return ("+" if n > 0 else "") + con_medios(n)


# "Robles", "Robles y Dante", "Robles, Dante y Clara".
static func _enumerar(nombres: Array) -> String:
	if nombres.size() <= 1:
		return "" if nombres.is_empty() else str(nombres[0])
	var ultimo := str(nombres[-1])
	return "%s %s %s" % [", ".join(nombres.slice(0, nombres.size() - 1)), "e" if ultimo.to_lower().begins_with("i") else "y", ultimo]


# El botón para seguir al capítulo que viene está a la vista.
func onward_offered() -> bool:
	return _fin.visible and _fin_sigue.visible


# Un dato con su rótulo arriba, para la grilla del final.
func _dato(rotulo: String, valor: String) -> VBoxContainer:
	var v := _columna(0)
	v.add_child(_texto(rotulo, 12, TENUE))
	v.add_child(_texto(valor, 20))
	return v


func end_open() -> bool:
	return _fin.visible


func hide_end() -> void:
	_fin.visible = false
	_ver_marcador()
