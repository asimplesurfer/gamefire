extends Node3D
# Dibuja la partida como un tablero de papel visto en diagonal desde arriba: cada casilla
# es una caja con su altura, la cámara mira hacia el fondo del mapa y se puede girar, y
# las figuras son carteles planos parados sobre su casilla o, las que ya la tienen, su
# pieza 3D de madera. Encima va una capa 2D para lo que es cartel puro (barras de vida,
# números, chispas, vapor).
#
# Lleva su propia copia "visual" de cada unidad (posición, altura, PV, opacidad) para
# poder animar lo que las reglas ya resolvieron de golpe.
#
# Las medidas en pantalla van en unidades del lienzo 2D (las mismas que usan los
# controles y el ratón), no en píxeles reales.

const Game = preload("res://src/core/game.gd")
const Data = preload("res://src/data/data.gd")
const Mamparos = preload("res://src/render/mamparos.gd")
const Relieve = preload("res://src/render/relieve.gd")
const Terreno = preload("res://src/render/terreno.gd")
const Arma = preload("res://src/ui/arma.gd")
const IconoMenu = preload("res://src/ui/icono_menu.gd")
const Huerta = preload("res://src/render/huerta.gd")
const Tunel = preload("res://src/render/tunel.gd")
const Casco = preload("res://src/render/casco.gd")
const Helada = preload("res://src/render/helada.gd")
const Motin = preload("res://src/render/motin.gd")
const Boveda = preload("res://src/render/boveda.gd")
const Sacudida = preload("res://src/render/sacudida.gd")
const Capsulas = preload("res://src/render/capsulas.gd")
const Sellos = preload("res://src/render/sellos.gd")

const SH_TERRENO = preload("res://src/render/shaders/terreno.gdshader")
const SH_MAMPARO = preload("res://src/render/shaders/mamparo.gdshader")
const SH_SUELTO = preload("res://src/render/shaders/terreno_suelto.gdshader")
const SH_SOBRE = preload("res://src/render/shaders/sobre.gdshader")
const SH_ENCIMA = preload("res://src/render/shaders/encima.gdshader")
const SH_FIGURA = preload("res://src/render/shaders/figura.gdshader")
const SH_PIEZA = preload("res://src/render/shaders/pieza.gdshader")
const SH_PIEZA_TENUE = preload("res://src/render/shaders/pieza_tenue.gdshader")
const SH_BURBUJA = preload("res://src/render/shaders/burbuja.gdshader")
const SH_SENUELO = preload("res://src/render/shaders/senuelo.gdshader")

signal glide_done

const FOV := 30.0
const PITCH := 0.8726646259971648          # 50°: cuánto mira hacia abajo la cámara
const TARGET_Y := 0.3
# El fondo es liso y apagado, para que no compita con el tablero.
const SKY_TOP := Color(0.2, 0.235, 0.285)
const SKY_BOTTOM := Color(0.105, 0.125, 0.165)
const FOG := Vector3(0.16, 0.19, 0.235)
# la nave vista desde afuera: el vacío, con estrellas
const ESPACIO_TOP := Color(0.012, 0.018, 0.045)
const ESPACIO_BOTTOM := Color(0.035, 0.05, 0.1)
const ESPACIO_FOG := Vector3(0.03, 0.045, 0.085)
const TALLA := 1.05                         # tamaño de las piezas 3D sobre el tablero
const TEAM := {"player": Color(0.31, 0.5, 0.9), "ally": Color(0.33, 0.7, 0.48), "enemy": Color(0.86, 0.33, 0.26), "rival": Color(0.92, 0.66, 0.2)}
const TEAM_CSS := {"player": Color("4f80e6"), "ally": Color("55b37b"), "enemy": Color("db5443"), "rival": Color("e8a835")}

var s: Dictionary = {}
var cam := {"x": 0.0, "z": 0.0, "yaw": 0.0, "yaw_to": 0.0, "sway": 0.0, "zoom": 48.0, "tx": null, "tz": null, "pitch": PITCH}
var bars_always := false                  # barras de vida sobre todas las piezas, no solo las que hacen falta
var habla := {}                             # con quién le queda algo por conversar a quien está elegido: id -> si puede ser ahora
var habla_a_la_vista := true
var globos := {}                            # dónde quedó cada globo en la pantalla
var tapa := Rect2()                         # lo que tapa la mini ficha: los globos de quienes están al lado la esquivan
var con_ficha := ""                        # id de la unidad con la mini ficha abierta: no lleva barra, la ficha ya dice su vida
var sonar := Callable()                   # (nombre, dB, tono): quien hace sonar los efectos; vacío, el tablero es mudo                 # sube sola cuando las piezas se tapan y aclara las que tapan el cursor
var views := {}
var hl := {"move": null, "attack": null, "heal": null, "danger": null, "path": null, "cursor": null, "targets": null, "tinte": null, "tiro": null, "onda": null, "puertas": null}
var speed := 1.0
var reduced := false
var plain := false                          # sin carteles (pantalla de título)
var view_fallen := 0
var H                                       # el relieve de lo que queda en pie
var now := 0.0

var _fx: Array = []
var _sueltas: Array = []                    # casillas que están cayendo
var _flood = null                           # { t0, dur } mientras el agua avanza
var _shake_until := 0.0
var _last_puff := 0.0
var _last_step := 0.0
var _zoom_set := false
var _min_zoom := 22.0
var _max_zoom := 110.0
var _css := Vector2(1280, 800)
var _focal := 1.0
var _dist := 1.0
var _eye := Vector3.ZERO
var _fwd := Vector3.FORWARD
var _side := Vector2(1, 0)                  # "derecha" de la pantalla, sobre el suelo
var _visibles: Array = []

# arte
var _uvw := {}
var _hoja := [0.0, 0.0, 1.0, 1.0]
var _figuras := {}
var _tex_figuras := {}
var _piezas := {}                           # look -> { mesh, tex, alto }: las de este mapa (ver pieza_de)
var _hay_piezas := {}                       # look -> sus medidas: todas las que hay
var _tex_muros: ImageTexture
var _tex_mapa: ImageTexture
var _tex_grietas: ImageTexture
var _img_mapa: Image
var _img_borde: Image
var _info := {}
var _props: Array = []
var _capitulo := ""
var _cielo: Gradient
var _estrellas: TextureRect
var _en_nave := false

# nodos
var _camara: Camera3D
var _suelo: MeshInstance3D
var _capa_agua: MeshInstance3D
var _capa_derrumbe: MeshInstance3D
var _capa_resaltes: MeshInstance3D
var _nodo_fichas: Node3D
var _nodo_adornos: Node3D                   # lo que va de bulto sobre el tablero y no es de nadie
var _adornos: Array = []                    # los nodos
var _adornos_firma := 0
var _nodo_cajas: Node3D                     # las cajas de suministros del descanso
var _cajas := {}                            # id de la caja -> su nodo
var _mallas_caja := {}                      # tipo -> malla
var huerta: Huerta                          # lo que crece en la sala de agricultura (ver huerta.gd)
var tunel: Tunel                            # el carro, el perforador y lo de la antesala de la bodega (ver tunel.gd)
var motin: Motin                            # la puerta de la bóveda, el puente y los que están en el piso (ver motin.gd)
var boveda: Boveda                          # lo que hay adentro (ver boveda.gd)
var helada: Helada                          # la cubierta helada, el gancho, las cargas y el montacargas (ver helada.gd)
var capsulas: Capsulas                      # las cápsulas y cunas, con quien duerme adentro (ver capsulas.gd)
var sacudida: Sacudida                      # la nave que gira: su tablero no es un plano (ver sacudida.gd)
var casco                                   # el capítulo de afuera: la nave, los cables y el fondo (ver casco.gd)
var _nodo_sueltas: Node3D
var _carteles: Control
var _estampas: Control                  # los iconos sobre las piezas, ya pintados (ver sellos.gd)
var sellos: Sellos
var _mat_tops: ShaderMaterial
var _mat_walls: ShaderMaterial
var _mat_mamparos: ShaderMaterial
var mamparos                                 # cuáles se bajan para no tapar (mamparos.gd)
var _mat_agua: ShaderMaterial
var _mat_derrumbe: ShaderMaterial
var _mat_resaltes: ShaderMaterial
var _con_niebla: Array = []                 # materiales a los que hay que avisarles la niebla
var _niebla := Vector3(1000, 0, 0)
var _mallas_ficha := {}
var _sin_p := sin(PITCH)
var _cos_p := cos(PITCH)
var _muros_casco: Array = []                # los dos muros del casco: { lado, arriba: MeshInstance3D }
var _muros_casco_de := Vector2i(-1, -1)     # el tamaño de mapa para el que se armaron
var _hl_firma: Array = []
var _hl_sucio := true
var _agua_puesta := false
var _fuente: Font
var _reloj := 0.0
var _delta := 0.0
var _salida_lineal := false               # ver shaders/comun.gdshaderinc
# la nave
var aviso_racha := false                  # turno de racha: los anclajes quedan encendidos y la sala, en rojo
var alerta := 0.0                         # cuánta luz de alarma hay en la sala, de 0 a 1
var _capa_nave: MeshInstance3D            # anclajes encendidos y sus haces de luz
var _mat_nave: ShaderMaterial
var _nave_puesta := false
var _haz_t0 := -1.0e12                    # cuándo arrancó el destello de los anclajes
var _haz_desde := Vector2.ZERO            # desde dónde corre la ola del destello
var _viento_hasta := 0.0                  # mientras sopla la racha
var _racha_t0 := -1.0e12                    # cuándo empezó a soplar la racha (ms)
var _racha_dur := 2100.0                    # y cuánto dura
var _last_anillo := 0.0
var _last_wisp := 0.0


# ---------- armado ----------

func _ready() -> void:
	_fuente = ThemeDB.fallback_font
	_salida_lineal = RenderingServer.get_current_rendering_method() != "gl_compatibility"
	_armar_cielo()
	_camara = Camera3D.new()
	_camara.fov = FOV
	_camara.keep_aspect = Camera3D.KEEP_HEIGHT
	add_child(_camara)
	_camara.make_current()

	_cargar_arte()
	_mat_tops = _material(SH_TERRENO, null)
	_mat_walls = _material(SH_TERRENO, _tex_muros)
	_mat_mamparos = _material(SH_MAMPARO, _tex_muros)
	mamparos = Mamparos.new(self)
	_mat_agua = _material(SH_SOBRE, _tex_muros, 0)
	_mat_derrumbe = _material(SH_SOBRE, _tex_muros, 1)
	_mat_resaltes = _material(SH_SOBRE, _tex_muros, 2)

	_suelo = MeshInstance3D.new()
	add_child(_suelo)
	_capa_agua = _capa(_mat_agua)
	_capa_derrumbe = _capa(_mat_derrumbe)
	_capa_resaltes = _capa(_mat_resaltes)
	_mat_nave = _material(SH_SOBRE, _tex_muros, 2)
	_capa_nave = _capa(_mat_nave)
	_nodo_sueltas = Node3D.new()
	add_child(_nodo_sueltas)
	_nodo_fichas = Node3D.new()
	add_child(_nodo_fichas)
	_nodo_adornos = Node3D.new()
	add_child(_nodo_adornos)
	_nodo_cajas = Node3D.new()
	add_child(_nodo_cajas)
	huerta = Huerta.new(self)
	add_child(huerta)
	tunel = Tunel.new(self)
	add_child(tunel)
	casco = Casco.new(self)
	add_child(casco)
	capsulas = Capsulas.new(self)
	helada = Helada.new(self)
	add_child(helada)
	motin = Motin.new(self)
	add_child(motin)
	boveda = Boveda.new(self)
	add_child(boveda)
	sacudida = Sacudida.new(self)
	add_child(sacudida)

	var lienzo := CanvasLayer.new()
	lienzo.layer = 0
	add_child(lienzo)
	sellos = Sellos.new()
	add_child(sellos)
	_estampas = Sellos.capa()                               # los iconos de las piezas, debajo de las barras
	lienzo.add_child(_estampas)
	_carteles = Control.new()
	_carteles.set_anchors_preset(Control.PRESET_FULL_RECT)
	_carteles.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_carteles.draw.connect(_dibujar_carteles)
	lienzo.add_child(_carteles)

	get_viewport().size_changed.connect(resize)
	resize()


func _capa(mat: ShaderMaterial) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = ArrayMesh.new()
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.extra_cull_margin = 1000.0
	add_child(m)
	return m


# El cielo: un degradé liso detrás de todo.
func _armar_cielo() -> void:
	var fondo := CanvasLayer.new()
	fondo.layer = -1
	add_child(fondo)
	var g := Gradient.new()
	g.set_color(0, SKY_TOP)
	g.set_color(1, SKY_BOTTOM)
	_cielo = g
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill_from = Vector2(0, 0)
	t.fill_to = Vector2(0, 1)
	t.width = 4
	t.height = 256
	var r := TextureRect.new()
	r.texture = t
	r.stretch_mode = TextureRect.STRETCH_SCALE
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fondo.add_child(r)
	_estrellas = TextureRect.new()
	_estrellas.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_estrellas.set_anchors_preset(Control.PRESET_FULL_RECT)
	_estrellas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_estrellas.visible = false
	fondo.add_child(_estrellas)
	var env := Environment.new()
	env.background_mode = Environment.BG_CANVAS
	env.background_canvas_max_layer = -1
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color.WHITE
	var mundo := WorldEnvironment.new()
	mundo.environment = env
	add_child(mundo)


static func leer_json(ruta: String):
	return JSON.parse_string(FileAccess.get_file_as_string(ruta))


# Una imagen del arte. Las del tablero se importan como Image, no como textura (ver su
# .import): viaja el webp tal cual, que pesa la mitad, y no hay que subirla a la placa para
# volver a leerla. Si es para pegar pedazos de otras, todas en el mismo formato.
static func imagen(ruta: String, pareja: bool = true) -> Image:
	var img: Image = ResourceLoader.load(ruta, "", ResourceLoader.CACHE_MODE_IGNORE)
	if img.get_format() == Image.FORMAT_RGBA8:
		img.fix_alpha_edges()
	elif pareja:
		img.convert(Image.FORMAT_RGBA8)
	return img


# Una textura para el tablero: con sus reducciones, para que no titile de lejos.
static func textura3d(ruta: String) -> ImageTexture:
	var img := imagen(ruta, false)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


# El fondo según el capítulo: el cielo gris del Panal o, en la nave, el vacío estrellado.
func _ambientar(nave: bool) -> void:
	if nave == _en_nave: return
	_en_nave = nave
	_cielo.set_color(0, ESPACIO_TOP if nave else SKY_TOP)
	_cielo.set_color(1, ESPACIO_BOTTOM if nave else SKY_BOTTOM)
	if nave and _estrellas.texture == null:
		_estrellas.texture = _pintar_estrellas()
	_estrellas.visible = nave
	var color := ESPACIO_FOG if nave else FOG
	for r in _con_niebla:
		var m = r.get_ref()
		if m: m.set_shader_parameter("niebla_color", color)


# Un campo de estrellas, siempre el mismo: puntos chicos, unos pocos más brillantes.
static func _pintar_estrellas() -> ImageTexture:
	var w := 1024
	var h := 640
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var azar := RandomNumberGenerator.new()
	azar.seed = 20481
	for i in 520:
		var x := azar.randi_range(1, w - 2)
		var y := azar.randi_range(1, h - 2)
		var b := azar.randf()
		var a := 0.25 + 0.75 * b * b
		var tinte := Color(0.82, 0.9, 1.0) if azar.randf() < 0.7 else Color(1.0, 0.92, 0.8)
		img.set_pixel(x, y, Color(tinte.r, tinte.g, tinte.b, a))
		if b > 0.9:                                         # las más brillantes, con un halo en cruz
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				img.set_pixel(x + d.x, y + d.y, Color(tinte.r, tinte.g, tinte.b, a * 0.35))
	return ImageTexture.create_from_image(img)


func _cargar_arte() -> void:
	var muros: Dictionary = leer_json("res://art/mapa/muros.json")
	_uvw = muros.uv
	_tex_muros = textura3d("res://art/mapa/muros.webp")
	var h: Dictionary = _uvw.hoja
	var du: float = (h.u1 - h.u0) * 0.2
	var dv: float = (h.v1 - h.v0) * 0.2
	_hoja = [h.u0 + du, h.v0 + dv, h.u1 - du, h.v0 + dv + (h.v1 - h.v0) * 0.35]
	_figuras = leer_json("res://art/figuras/figuras.json")
	_hay_piezas = leer_json("res://art/piezas/piezas.json")


# La pieza tallada de un aspecto, o null si no tiene. Se lee la primera vez que hace falta:
# cada una ocupa unos 6 MB en la placa, y en un mapa entra una parte del elenco.
func pieza_de(look: String):
	if not _hay_piezas.has(look):
		return null
	if not _piezas.has(look):
		var raiz: Node = (load("res://art/piezas/%s.glb" % look) as PackedScene).instantiate()
		_piezas[look] = {"mesh": _buscar_malla(raiz).mesh, "tex": textura3d("res://art/piezas/%s.webp" % look), "alto": float(_hay_piezas[look].alto) * TALLA}
		raiz.free()
	return _piezas[look]


# Al entrar a un mapa: suelta las piezas que no están en él y deja listas las que pueden
# llegar más tarde (los refuerzos), para que el juego no se trabe cuando aparecen.
const DEL_ENJAMBRE := ["cortador", "perforador", "roedor", "mosquito"]

func _repartir_piezas() -> void:
	var usa := {}
	for u in s.units:
		usa[u.look] = true
	if _en_nave:
		for look in DEL_ENJAMBRE:
			usa[look] = true
	if Helada.es_de(s):                                     # los que despiertan acá, y la cápsula en la que lo hacen
		usa["capsula"] = true
		for c in s.cunas:
			usa[str(c.def.look)] = true
	for look in _piezas.keys():
		if not usa.has(look):
			_piezas.erase(look)
	for look in usa:
		pieza_de(look)


func _figura_de(look: String) -> Texture2D:
	if not _tex_figuras.has(look):
		_tex_figuras[look] = textura3d("res://art/figuras/%s.webp" % look)
	return _tex_figuras[look]


func _buscar_malla(n: Node) -> MeshInstance3D:
	if n is MeshInstance3D:
		return n
	for c in n.get_children():
		var m := _buscar_malla(c)
		if m:
			return m
	return null


func _material(shader: Shader, tex: Texture2D, prioridad: int = 0) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = shader
	if tex:
		m.set_shader_parameter("papel", tex)
	m.set_shader_parameter("niebla", _niebla)
	m.set_shader_parameter("niebla_color", ESPACIO_FOG if _en_nave else FOG)
	m.set_shader_parameter("salida_lineal", _salida_lineal)
	if _pen_tex != null:
		m.set_shader_parameter("penumbra", _pen_tex)
		m.set_shader_parameter("penumbra_tam", _pen_tam)
		m.set_shader_parameter("vista", _ver_tex)
	if alerta > 0.0:
		_dar_alerta(m)
	if shader == SH_PIEZA or shader == SH_PIEZA_TENUE:
		m.set_shader_parameter("penumbra_min", PEN_MIN_PIEZA)
		m.set_shader_parameter("penumbra_max", PEN_MAX_PIEZA)
		m.set_shader_parameter("alerta_tope", 0.42)
	m.render_priority = prioridad
	_con_niebla.append(weakref(m))
	return m


# ---------- la penumbra ----------
# Una sala a oscuras (s.dark: el dormitorio de la nave). Nada del tablero tiene luces de
# verdad: todo va pintado. La penumbra es una textura chica, de PEN_Q muestras por casilla,
# con la luz que le llega a cada punto del piso; los materiales del terreno y de las piezas
# multiplican por ella (ver comun.gdshaderinc). Lo que alumbra: cada cápsula en deshielo
# (tibia), cada cuna ocupada (fría), la boca de cada conducto abierto y el registro
# (alarma), la compuerta de salida, la consola y la lámpara que lleva cada tripulante.
# Una cápsula rota o un conducto soldado dejan de alumbrar. Cuando termina el deshielo se
# prenden las luces de la sala (prender_luces).

const PEN_Q := 3
const PEN_MIN_PIEZA := 0.6                  # una pieza nunca queda más oscura que esto
const PEN_MAX_PIEZA := 1.08                 # ni se quema por estar bajo una luz
const PEN_OSCURO := Color(0.3, 0.36, 0.5)   # la luz de fondo, a oscuras
const PEN_CLARO := Color(0.8, 0.84, 0.94)   # y con las luces de la sala prendidas
const PEN_TIBIA := Color(1.0, 0.6, 0.24)
const PEN_FRIA := Color(0.3, 0.72, 0.9)
const PEN_ALARMA := Color(0.95, 0.26, 0.2)
const PEN_SALIDA := Color(0.24, 0.8, 0.52)
const PEN_CONSOLA := Color(0.7, 0.5, 0.3)
const PEN_LAMPARA := Color(0.42, 0.47, 0.54)
const PEN_DESCANSO := Color(0.25, 0.29, 0.38)   # la cubierta central sin sus lámparas: lo que queda en el pasillo de servicio
const PEN_PASILLO := Color(0.25, 0.225, 0.17)   # una lámpara de los pasillos de la cubierta
const PEN_MESA := Color(0.68, 0.42, 0.18)       # las del comedor, sobre la mesa

var _pen_tex: ImageTexture
var _pen_tam := Vector2.ZERO                # el tamaño del mapa, o cero si la sala no está a oscuras
var _pen_w := 0
var _pen_h := 0
var _pen_luz := PackedFloat32Array()        # las luces fijas, sin la de fondo
var _pen_base := PackedByteArray()          # las fijas más la de fondo, listas para la textura
var _pen_firma := 0
var _pen_lamparas := ""
var _pen_nivel := 0.0                       # 0: a oscuras; 1: con las luces de la sala
var _pen_meta := 0.0


# Al cambiar de mapa: prepara la textura, o la saca si la sala tiene luz.
func _preparar_penumbra() -> void:
	var oscura := _con_penumbra()
	_pen_tam = Vector2(s.w, s.h) if oscura else Vector2.ZERO
	_pen_firma = 0
	_pen_lamparas = ""
	_pen_meta = 1.0 if s.get("flags", {}).get("thawed", false) else 0.0
	_pen_nivel = _pen_meta
	if oscura:
		_pen_w = int(s.w) * PEN_Q
		_pen_h = int(s.h) * PEN_Q
		var img := Image.create(_pen_w, _pen_h, false, Image.FORMAT_RGB8)
		img.fill(Color(0.5, 0.5, 0.5))
		_pen_tex = ImageTexture.create_from_image(img)
		var ver := Image.create(_pen_w, _pen_h, false, Image.FORMAT_L8)
		ver.fill(Color.WHITE)
		_ver_tex = ImageTexture.create_from_image(ver)
		_ver.clear()
	for ref in _con_niebla:
		var m = ref.get_ref()
		if m:
			m.set_shader_parameter("penumbra_tam", _pen_tam)
			if oscura:
				m.set_shader_parameter("penumbra", _pen_tex)
				m.set_shader_parameter("vista", _ver_tex)


# El descanso tiene su propia luz: tibia en el comedor, lámparas en los pasillos de la
# cubierta y nada en el pasillo de servicio.
func _de_descanso() -> bool:
	return s.get("kind", "") == "descanso"


# Las que llevan la textura de la luz.
func _con_penumbra() -> bool:
	return s.get("dark", false) or _de_descanso() or Tunel.es_de(s) or Helada.es_de(s) or Motin.es_de(s)


# Se prenden las luces de la sala (al terminar el deshielo).
func prender_luces() -> void:
	_pen_meta = 1.0


# Prende o apaga las luces de la sala. ya: sin el fundido.
func luces(prendidas: bool, ya: bool = false) -> void:
	_pen_meta = 1.0 if prendidas else 0.0
	if ya:
		_pen_nivel = _pen_meta
		_pen_firma = 0                                      # que se vuelva a pintar en el próximo cuadro


# Los bandos que no se muestran (el enjambre, antes de que se corte la luz).
var ocultos := {}


# Las luces fijas: [x, z, radio, color].
func _luces_fijas() -> Array:
	var out := []
	for y in int(s.h):
		for x in int(s.w):
			var ch: String = s.tiles[y][x]
			if ch == "Q":
				out.append([x + 0.5, y + 0.5, 1.9, PEN_FRIA])
			elif ch == "V":
				for d in Game.DIRS:                       # la boca da a la sala
					if Game.walkable(s, x + d[0], y + d[1]):
						out.append([x + 0.5 + d[0] * 0.9, y + 0.5 + d[1] * 0.9, 2.1, PEN_ALARMA])
						break
			elif ch == "G":
				out.append([x + 0.5, y + 0.5, 1.5, PEN_ALARMA * 0.7])
			elif ch == "O":
				out.append([x + 0.5, y + 0.5, 2.0, PEN_ALARMA])
			elif ch == "R":
				out.append([x + 0.7, y + 0.5, 2.0, PEN_SALIDA])
			elif ch == "M":
				out.append([x + 0.5, y + 0.5, 1.6, PEN_CONSOLA])
			elif ch == "A":                                 # el comedor: tres lámparas sobre la mesa
				if x % 2 == 0:
					out.append([x + 0.5, y + 0.5, 3.4, PEN_MESA])
			elif ch == "x":                                 # los pasillos de la cubierta, de a tramos
				if (x + 2 * y) % 4 == 0:
					out.append([x + 0.5, y + 0.5, 2.7, PEN_PASILLO])
			elif ch == "U":
				out.append([x + 0.5, y + 0.5, 1.5, PEN_CONSOLA * 0.6])
			elif ch == "N":                                 # una terminal: la pantalla da a su cuarto
				out.append([x + 0.5, y + 1.1, 1.8, PEN_FRIA * 0.7])
	if tunel.visible:
		out.append_array(tunel.luces_fijas())
	if Helada.es_de(s):
		return helada.luces_fijas()
	if Motin.es_de(s):
		return motin.luces_fijas()
	for u in Game.pods(s):
		out.append([u.x + 0.5, u.y + 0.5, 3.3, PEN_TIBIA])
	return out


# Suma una luz a un arreglo de la textura. en_bytes: sobre los bytes ya listos; si no,
# sobre las luces fijas.
func _sumar_luz(l: Array, bytes: PackedByteArray, k: float = 1.0) -> void:
	var r: float = l[2]
	var c: Color = l[3]
	var i0 := maxi(0, int((l[0] - r) * PEN_Q))
	var i1 := mini(_pen_w - 1, int((l[0] + r) * PEN_Q))
	var j0 := maxi(0, int((l[1] - r) * PEN_Q))
	var j1 := mini(_pen_h - 1, int((l[1] + r) * PEN_Q))
	var r2 := r * r
	for j in range(j0, j1 + 1):
		var dz: float = (j + 0.5) / PEN_Q - l[1]
		for i in range(i0, i1 + 1):
			var dx: float = (i + 0.5) / PEN_Q - l[0]
			var f := 1.0 - (dx * dx + dz * dz) / r2
			if f <= 0.0:
				continue
			f *= f * k
			var n := (j * _pen_w + i) * 3
			if bytes.is_empty():
				_pen_luz[n] += c.r * f
				_pen_luz[n + 1] += c.g * f
				_pen_luz[n + 2] += c.b * f
			else:
				bytes[n] = mini(255, bytes[n] + int(c.r * f * 127.5))
				bytes[n + 1] = mini(255, bytes[n + 1] + int(c.g * f * 127.5))
				bytes[n + 2] = mini(255, bytes[n + 2] + int(c.b * f * 127.5))


# Cada cuadro: rehace la textura si cambió algo de lo que alumbra.
func _poner_penumbra(delta: float) -> void:
	if _pen_tam == Vector2.ZERO or _pen_tex == null:
		return
	var cambio := false
	var firma := hash([s.tiles, Game.pods(s).map(func(u): return u.id), motin.firma(), helada.firma()])
	if firma != _pen_firma:
		_pen_firma = firma
		_pen_luz.resize(_pen_w * _pen_h * 3)
		_pen_luz.fill(0.0)
		for l in _luces_fijas():
			_sumar_luz(l, PackedByteArray())
		cambio = true
	if _pen_nivel != _pen_meta:
		_pen_nivel = _pen_meta if reduced else move_toward(_pen_nivel, _pen_meta, delta / 1.4)
		cambio = true
	if cambio:
		var fondo: Color = PEN_OSCURO.lerp(PEN_CLARO, smoothstep(0.0, 1.0, _pen_nivel))
		if _de_descanso():
			fondo = PEN_DESCANSO
		elif tunel.visible:
			fondo = tunel.fondo()
		elif Helada.es_de(s):
			fondo = Helada.FONDO
		elif Motin.es_de(s):
			fondo = Boveda.FONDO_LUZ if Boveda.es_de(s) else Motin.FONDO
		var f := [fondo.r, fondo.g, fondo.b]
		_pen_base.resize(_pen_luz.size())
		for n in _pen_luz.size():
			_pen_base[n] = mini(255, int((f[n % 3] + _pen_luz[n]) * 127.5))
		if Helada.es_de(s):
			helada.entibiar(_pen_base, _pen_w, PEN_Q)
	var lamparas := []
	var firma_l := ""
	for it in _visibles:
		var u: Dictionary = it.u
		if u.team != "player" or u.has("cosa") or not Game.on_map(u):
			continue
		if Helada.es_de(s):                                 # en el frío, lo que se nota de cada uno es su calor
			lamparas.append([it.p.x, it.p.z, Helada.RADIO_CUERPO, Helada.LUZ_CUERPO * it.alpha])
		else:
			lamparas.append([it.p.x, it.p.z, 2.5, PEN_LAMPARA])
		firma_l += "%d,%d;" % [roundi(it.p.x * 12), roundi(it.p.z * 12)]
	var moviles: Array = tunel.luces() if tunel.visible else (helada.luces() if Helada.es_de(s) else (motin.luces() if Motin.es_de(s) else []))
	for l in moviles:
		firma_l += "%d,%d,%d;" % [roundi(l[0] * 12), roundi(l[1] * 12), roundi(l[3].r * 40)]
	if not cambio and firma_l == _pen_lamparas:
		return
	_pen_lamparas = firma_l
	var bytes := _pen_base.duplicate()
	var k := 1.0 - 0.75 * _pen_nivel                    # con la sala prendida, las lámparas casi no se notan
	if _de_descanso():
		k = 0.45
	elif tunel.visible:
		k = 0.4
	elif Helada.es_de(s):
		k = 1.0
	elif Motin.es_de(s):
		k = 0.14
	for l in lamparas:
		_sumar_luz(l, bytes, k)
	for l in moviles:
		_sumar_luz(l, bytes)
	_pen_tex.update(Image.create_from_data(_pen_w, _pen_h, false, Image.FORMAT_RGB8, bytes))


# ---------- la niebla ----------
#
# En la cubierta central no se ve qué hay detrás de una compuerta cerrada (la regla está en
# Game.seen_tiles). Lo tapado es una mancha oscura: sin piezas, sin cajas, sin conductos que
# respiren. Los materiales mezclan con ella según una textura con la misma cuadrícula que
# la penumbra (vista, en comun.gdshaderinc). Se vuelve a mirar con mirar(), que llaman las
# animaciones: así lo que hay detrás de una compuerta aparece cuando se abre, y no antes.

const VER_FUNDE := 0.45                     # segundos que tarda en verse, o en taparse
var _vista = null                           # las casillas a la vista, o null si se ve todo
var _tapadas := 0                           # filas del fondo que todavía no existen para el jugador
var _ver_tex: ImageTexture
var _ver := PackedFloat32Array()            # por muestra, cuánto se ve ahora
var _ver_meta := PackedFloat32Array()       # y cuánto se tiene que ver
var _ver_quieto := true


# Cuántas filas del mapa se dibujan.
func filas() -> int:
	return int(s.h) - view_fallen - _tapadas


# Vuelve a mirar qué se ve. ya: sin el fundido.
func mirar(ya: bool = false) -> void:
	_vista = Game.seen_tiles(s)
	if _pen_tam == Vector2.ZERO or (_vista == null and _ver.is_empty()):
		return
	_medir_vista()
	if ya or _ver.size() != _ver_meta.size() or reduced:
		_ver = _ver_meta.duplicate()
		_subir_vista()
		for id in views:
			views[id].erase("ver")
	_ver_quieto = false


# El pasillo de servicio pasa a existir (o deja de hacerlo, al empezar otra partida):
# aparece tapado, y recién se ve con quien llega.
func destapar() -> bool:
	var antes := _tapadas
	_tapadas = int(s.h) - Game.rows_shown(s)
	return antes != _tapadas


func se_ve(x: int, y: int) -> bool:
	return _vista == null or _vista.has(Game.key(x, y))


func a_la_vista(u: Dictionary) -> bool:
	return not ocultos.has(u.team) and Game.sees(_vista, u)


# Lo que se tiene que ver de cada muestra. En el piso, todo o nada. Una pared se ve del
# lado que da a lo que está a la vista, y hacia el otro lado se pierde.
func _medir_vista() -> void:
	_ver_meta.resize(_pen_w * _pen_h)
	_ver_meta.fill(1.0 if _vista == null else 0.0)
	if _vista == null:
		return
	for k in _vista:
		var x := Game.key_x(k)
		var y := Game.key_y(k)
		var piso: bool = Game.walkable(s, x, y) or Motin.es_de(s)      # ahí lo único que no se ve es la bóveda, y se ve entera o nada
		var cerca := []
		if not piso:
			for dy in [-1, 0, 1]:
				for dx in [-1, 0, 1]:
					if (dx != 0 or dy != 0) and _vista.has(Game.key(x + dx, y + dy)) and Game.in_map(s, x + dx, y + dy) and Game.walkable(s, x + dx, y + dy):
						cerca.append([dx, dy])
		for j in PEN_Q:
			for i in PEN_Q:
				var v := 1.0
				if not piso:
					var fx := (i + 0.5) / PEN_Q
					var fy := (j + 0.5) / PEN_Q
					var d := 2.0
					for c in cerca:
						var ex: float = 0.0 if c[0] == 0 else (fx if c[0] < 0 else 1.0 - fx)
						var ey: float = 0.0 if c[1] == 0 else (fy if c[1] < 0 else 1.0 - fy)
						d = minf(d, maxf(ex, ey))
					v = 1.0 - smoothstep(0.5, 1.0, d)
				_ver_meta[(y * PEN_Q + j) * _pen_w + x * PEN_Q + i] = v


# Cada cuadro, mientras algo se está viendo o tapando.
func _poner_vista(delta: float) -> void:
	if _ver_quieto or _ver.is_empty() or _pen_tam == Vector2.ZERO:
		return
	var paso := delta / VER_FUNDE * speed
	var quieto := true
	for n in _ver.size():
		var v := _ver[n]
		var m := _ver_meta[n]
		if v != m:
			v = move_toward(v, m, paso)
			_ver[n] = v
			if v != m:
				quieto = false
	_ver_quieto = quieto
	_subir_vista()


func _subir_vista() -> void:
	var bytes := PackedByteArray()
	bytes.resize(_ver.size())
	for n in _ver.size():
		bytes[n] = int(_ver[n] * 255.0)
	_ver_tex.update(Image.create_from_data(_pen_w, _pen_h, false, Image.FORMAT_L8, bytes))


# ---------- estado ----------

func set_state(state: Dictionary) -> void:
	s = state
	todavia.clear()
	actuaron.clear()
	view_fallen = s.fallen
	_tapadas = int(s.h) - Game.rows_shown(s)
	_fx.clear()
	_soltar_sueltas()
	_flood = null
	aviso_racha = false
	_haz_t0 = -1.0e12
	_viento_hasta = 0.0
	_racha_t0 = -1.0e12
	var mapa := str(s.chapter) + str({"sala": "_sala", "boveda": "_boveda"}.get(str(s.get("parte", "")), ""))      # la garganta y el motín tienen dos tableros
	if _capitulo != mapa:
		_capitulo = mapa
		if Casco.es_de(s) or Sacudida.es_de(s):               # no lleva el plano pintado: la nave es una sola malla
			_info = {"casilla": 1, "q": 1, "parches": []}
			_props = []
			_img_mapa = Image.create(int(s.w), int(s.h), false, Image.FORMAT_RGBA8)
			_img_borde = _img_mapa
			_tex_grietas = ImageTexture.create_from_image(_img_mapa)
		else:
			var base := "res://art/mapa/%s" % _capitulo
			_info = leer_json(base + ".json")
			_props = _info.props
			_img_mapa = imagen(base + ".webp")
			_img_borde = imagen(base + "_borde.webp")
			_tex_grietas = textura3d(base + "_grietas.webp")
		_tex_mapa = null
		for p in _info.parches:
			p.img = imagen("res://art/mapa/%s" % p.archivo)
		_mat_tops.set_shader_parameter("grietas", _tex_grietas)
		_mat_tops.set_shader_parameter("filas", float(s.h))
		_muros_casco_de = Vector2i(-1, -1)
		_ambientar(s.has("kind"))
		_preparar_penumbra()
		_repartir_piezas()
	else:
		_pen_meta = 1.0 if s.get("dark", false) and s.flags.get("thawed", false) else 0.0
		_pen_nivel = _pen_meta
	_soltar_cajas()
	huerta.poner_estado(s)                                 # antes que el piso: dice cómo se ve cada cantero
	tunel.poner_estado(s)
	casco.poner_estado(s)
	helada.poner_estado(s)
	motin.poner_estado(s)
	boveda.poner_estado(s)
	sacudida.poner_estado(s)
	_estrellas.visible = _en_nave and not casco.visible     # afuera, las estrellas giran con la cámara
	_suelo.visible = not casco.visible and not sacudida.visible
	rebuild()
	sync_views()
	helada.congelar()
	mirar(true)


# repinta el papel de arriba y vuelve a armar las cajas
func rebuild() -> void:
	if sacudida.visible:
		_armar_muros_casco()
		remesh()
		return
	repaint()
	remesh()
	_armar_muros_casco()
	_armar_adornos()
	mamparos.armar()


# Las cápsulas blindadas de la sala de relevo, una sobre cada zócalo (casilla C), y las cunas del
# dormitorio, que ocupan dos casillas: vacías (K) o con alguien adentro (Q). No son de ningún
# bando ni se tocan.
func _armar_adornos() -> void:
	var van := []                                          # [look, quien, dónde]
	for y in filas():
		for x in int(s.w):
			var ch: String = s.tiles[y][x]
			if ch == "C":
				van.append(["capsulaFria", "", Vector3(x + 0.5, Data.height_of("C") + 0.012, y + 0.5)])
			elif (ch == "K" or ch == "Q") and _cabecera(x, y):
				van.append(["camaFria" if ch == "Q" else "camaVacia", _quien_duerme(x, y) if ch == "Q" else "", Vector3(x + 0.5, 0.012, y + 1.0)])
	var firma := hash(van)
	if firma == _adornos_firma and _adornos.size() == van.size():
		return
	_adornos_firma = firma
	for n in _adornos:
		n.queue_free()
	_adornos.clear()
	for a in van:
		var nodo: Node3D = capsulas.montar(_nodo_adornos, a[0], a[1]).nodo
		nodo.transform = pose(a[2], 0.0, 0.0, TALLA if a[0] == "capsulaFria" else 1.0)
		_adornos.append(nodo)


# ¿Es la casilla de arriba de una cuna? (Dos cunas pueden ir una a continuación de la otra.)
func _cabecera(x: int, y: int) -> bool:
	var arriba := 0
	while Game.tile_at(s, x, y - arriba - 1) == s.tiles[y][x]:
		arriba += 1
	return arriba % 2 == 0


func _quien_duerme(x: int, y: int) -> String:
	for c in s.get("camas", []):
		if int(c.x) == x and int(c.y) == y:
			return str(c.id)
	return "duarte" if s.get("camas", []).is_empty() and y > 9 else "robles"      # una partida guardada antes de que se anotara


# Los muros del casco a los dos costados del mapa. Se arman una vez por mapa: no caen con
# las filas.
func _armar_muros_casco() -> void:
	var de := Vector2i(int(s.w), int(s.h))
	if de == _muros_casco_de:
		return
	_muros_casco_de = de
	for m in _muros_casco:
		m.arriba.queue_free()
		m.abajo.queue_free()
	_muros_casco.clear()
	if s.has("kind"):                                      # la sala de la nave trae su propio casco
		return
	for lado in [-1, 1]:
		var t := Terreno.build_side_wall(s, lado, _uvw)
		var m := {"lado": lado}
		for parte in ["abajo", "arriba"]:
			var malla := ArrayMesh.new()
			malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, t[parte].arrays())
			malla.surface_set_material(0, _mat_walls)
			var nodo := MeshInstance3D.new()
			nodo.mesh = malla
			nodo.extra_cull_margin = 1000.0
			nodo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(nodo)
			move_child(nodo, _suelo.get_index() + 1)
			m[parte] = nodo
		_muros_casco.append(m)


# El muro que queda entre la cámara y el tablero se baja hasta ser un zócalo, para no
# tapar las casillas del borde; al girar la cámara vuelve a subir.
func _poner_muros_casco() -> void:
	var sn: float = sin(cam.yaw + cam.sway)
	for m in _muros_casco:
		var delante: float = -sn * m.lado                # 1: la cámara mira el tablero por encima de este muro
		m.arriba.scale.y = lerpf(1.0, 0.1, smoothstep(0.2, 0.6, delante))


# El papel de arriba tal como está ahora: con las puertas abiertas, la palanca volcada y
# la última fila en pie mostrando su canto.
func repaint() -> void:
	var img: Image = _img_mapa.duplicate()
	var lado := int(_info.casilla) * int(_info.q)
	var rows: int = s.h - s.fallen
	if s.fallen > 0 and rows > 0:
		img.blit_rect(_img_borde, Rect2i(0, (rows - 1) * lado, img.get_width(), lado), Vector2i(0, (rows - 1) * lado))
	for p in _info.parches:
		var va: bool
		if p.cuando == "palanca": va = s.leverPulled
		elif p.cuando == "sellada": va = s.tiles[int(p.y)][int(p.x)] in ["b", "v", "Z"]
		elif p.cuando == "reventado": va = s.tiles[int(p.y)][int(p.x)] == "O"
		elif p.cuando == "vacio": va = s.tiles[int(p.y)][int(p.x)] == "z"
		elif p.cuando == "abierta": va = s.tiles[int(p.y)][int(p.x)] == "J"
		elif p.cuando == "trabada": va = s.tiles[int(p.y)][int(p.x)] == "Y"
		elif p.cuando == "casilla": va = (Game.floor_at(s, int(p.x), int(p.y)) if s.has("mayor") else s.tiles[int(p.y)][int(p.x)]) == p.letra
		elif p.cuando == "sala": va = s.modulos.any(func(m): return str(m.id) == str(p.letra) and int(m.x0) == int(p.x) and int(m.y0) == int(p.y))
		elif p.cuando == "calefaccion": va = false              # este se va descubriendo de a poco (ver helada.gd)
		elif p.cuando == "conducto": va = s.tiles[int(p.y)][int(p.x)] == "V"
		elif p.cuando in ["cantero", "coloso", "arrasada"]: va = huerta.se_pinta(p)
		else: va = s.tiles[int(p.y)][int(p.x)] == "d"
		if va:
			var pi: Image = p.img
			img.blit_rect(pi, Rect2i(0, 0, pi.get_width(), pi.get_height()), Vector2i(int(p.rect[0]), int(p.rect[1])))
	img.generate_mipmaps()
	if _tex_mapa:
		_tex_mapa.update(img)
	else:
		_tex_mapa = ImageTexture.create_from_image(img)
		_mat_tops.set_shader_parameter("papel", _tex_mapa)
	_mat_tops.set_shader_parameter("grietas_desde", float(maxi(0, rows - s.fallPerTurn)))


func remesh() -> void:
	if sacudida.visible:                                    # no hay plano que armar
		_hl_sucio = true
		_poner(_capa_derrumbe, null)
		sacudida.sincronizar()
		return
	var rows := filas()
	var t := Terreno.build_terrain(s, rows, _uvw, _props.filter(func(c): return c[1] < rows))
	H = t.H
	var malla := ArrayMesh.new()
	if t.tops.v.size():
		malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, t.tops.arrays())
		malla.surface_set_material(malla.get_surface_count() - 1, _mat_tops)
	if t.walls.v.size():
		malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, t.walls.arrays())
		malla.surface_set_material(malla.get_surface_count() - 1, _mat_walls)
	if t.mamparos.v.size():
		malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, t.mamparos.arrays())
		malla.surface_set_material(malla.get_surface_count() - 1, _mat_mamparos)
	_suelo.mesh = malla
	_suelo.extra_cull_margin = 1000.0

	# las filas que caen al final del turno, en rojo
	var b := Terreno.Buf.new()
	for y in range(maxi(0, rows - s.fallPerTurn), rows):
		for x in int(s.w):
			_rect(b, x, y, 0, 0, 1, 1, 0.012, Color(0.84, 0.27, 0.13, 1))
	_poner(_capa_derrumbe, b)
	_hl_sucio = true
	tunel.al_rearmar()
	casco.sincronizar()
	helada.sincronizar()


# ---------- las cajas de suministros ----------
#
# En el descanso hay cajas (s.cajas: { id, tipo, x, y, por }) que la tripulación lleva al
# comedor. Cada una es un bulto chico: en el piso queda en un rincón de su casilla, para
# que se vea aunque haya alguien parado ahí; cargada, va sobre la cabeza de quien la lleva.

const CAJA_BANDA := {"raciones": Color("b99530"), "botiquin": Color("dfe5ea"), "celulas": Color("3fc6dd"), "chapas": Color("8d908d"), "comida": Color("6fa84a"), "repuestos": Color("c0702f"), "recuerdos": Color("8a7bc4")}


func _malla_caja(tipo: String) -> ArrayMesh:
	if _mallas_caja.has(tipo):
		return _mallas_caja[tipo]
	var b := Terreno.Buf.new()
	var banda: Color = CAJA_BANDA.get(tipo, Color("8d908d"))
	if tipo == "chapas":                                  # un atado de chapas, con su fleje
		for i in 4:
			var d := 0.014 * (i % 2)
			Terreno._box(b, -0.25 + d, i * 0.058, -0.19 - d, 0.25 + d, i * 0.058 + 0.046, 0.19 + d, banda.lightened(0.07 * i), _uvw)
		for fx in [-0.12, 0.12]:
			Terreno._box(b, fx - 0.022, 0.0, -0.21, fx + 0.022, 0.228, 0.21, Color("a07d23"), _uvw)
	else:                                                 # un cajón: el cuerpo, la banda de su color, la tapa y la manija
		Terreno._box(b, -0.22, 0.0, -0.18, 0.22, 0.3, 0.18, Color("3a4250"), _uvw)
		Terreno._box(b, -0.228, 0.1, -0.188, 0.228, 0.2, 0.188, banda, _uvw, "SWEN")
		Terreno._box(b, -0.236, 0.3, -0.196, 0.236, 0.345, 0.196, Color("566070"), _uvw)
		Terreno._box(b, -0.06, 0.345, -0.03, 0.06, 0.372, 0.03, Color("222832"), _uvw)
		if tipo == "comida":                               # lo cosechado, que asoma por arriba
			for i in 7:
				var a := i * 0.898
				var c := Vector2(cos(a), sin(a)) * (0.13 if i else 0.0)
				var tono: Color = [Color("8fb96a"), Color("5d8942"), Color("e0a03a"), Color("74a152"), Color("d8653a"), Color("8fb96a"), Color("5d8942")][i]
				Terreno._shard(b, c.x, 0.33, c.y, 0.07, 0.12 + 0.03 * (i % 3), a, 4, tono, _uvw)
		if tipo == "botiquin":                             # la cruz, sobre la tapa
			Terreno._box(b, -0.03, 0.345, -0.11, 0.03, 0.352, 0.11, Color("27a877"), _uvw, "T")
			Terreno._box(b, -0.11, 0.345, -0.03, 0.11, 0.352, 0.03, Color("27a877"), _uvw, "T")
	var malla := ArrayMesh.new()
	malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, b.arrays())
	malla.surface_set_material(0, _mat_walls)
	_mallas_caja[tipo] = malla
	return malla


func _soltar_cajas() -> void:
	for id in _cajas:
		_cajas[id].queue_free()
	_cajas.clear()


# Cada cuadro: cada caja donde dice el estado, o sobre quien la lleva.
var cajas_de_mas: Array = []                # cajas que las reglas ya sacaron y todavía se tienen que ver

func _poner_cajas() -> void:
	var lista: Array = s.get("cajas", []) + cajas_de_mas
	if Motin.es_de(s):                                     # en el motín lo que se carga es gente (ver motin.gd)
		return
	if lista.is_empty() and _cajas.is_empty():
		return
	var vivas := {}
	var pilas := {}                                        # los rincones ya ocupados de cada casilla
	for k in lista:
		vivas[k.id] = true
		var nodo: MeshInstance3D = _cajas.get(k.id)
		if nodo == null:
			nodo = MeshInstance3D.new()
			nodo.mesh = _malla_caja(k.tipo)
			nodo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_nodo_cajas.add_child(nodo)
			_cajas[k.id] = nodo
		var por: String = str(k.get("por", ""))
		var v = views.get(por) if por != "" else null
		if v != null:
			var alto: float = (v.pieza.alto if v.pieza != null else 1.0) * TALLA
			nodo.visible = v.alpha > 0.05
			nodo.transform = Transform3D(Basis(Vector3.UP, (v.yaw if v.yaw != null else 0.0)).scaled(Vector3(0.82, 0.82, 0.82)),
				Vector3(v.x + 0.5 + v.ox, v.hy + v.lift + alto + 0.05 + 0.012 * sin(now / 300.0), v.y + 0.5 + v.oz))
		else:
			var n := int(str(k.id).hash() & 0xffff)
			var rincon := Vector2(0.24 if n % 2 == 0 else -0.24, 0.22 if (n >> 1) % 2 == 0 else -0.22)
			var pila: Array = pilas.get_or_add(Game.key(k.x, k.y), [])
			if huerta.visible:
				rincon = Vector2([0.24, -0.24][pila.size() % 2], 0.22 if pila.size() % 4 < 2 else -0.22)
			elif not pila.is_empty():                           # la segunda, en el rincón de enfrente
				rincon = -pila[0]
			@warning_ignore("integer_division")
			var piso: float = 0.35 * (pila.size() / 4)
			pila.append(rincon)
			nodo.visible = _vista == null or _ver.is_empty() or _ver[(int(k.y) * PEN_Q + 1) * _pen_w + int(k.x) * PEN_Q + 1] > 0.02
			nodo.transform = Transform3D(Basis(Vector3.UP, (float(n % 7) - 3.0) * 0.07), Vector3(k.x + 0.5 + rincon.x, stand(k.x, k.y) + 0.005 + piso, k.y + 0.5 + rincon.y))
	for id in _cajas.keys():
		if not vivas.has(id):
			_cajas[id].queue_free()
			_cajas.erase(id)


# Una compuerta que se abre o se cierra. ev: { id, open, tiles, by, order }.
func anim_door(ev: Dictionary) -> void:
	_son("puerta", -4.0, 1.0 if ev.open else 0.86)
	rebuild()
	_hl_sucio = true
	var antes := _bichos_a_la_vista()
	mirar()
	for c in ev.tiles:
		if se_ve(c[0], c[1]):
			puff(c[0] + 0.5, 0.3, c[1] + 0.5, 4, 0.5)
	await pause(240)
	if _bichos_a_la_vista() > antes:                        # lo que había del otro lado
		_son("enjambre", -7.0)
		await pause(420)


func _bichos_a_la_vista() -> int:
	var n := 0
	for u in s.units:
		if u.team == "enemy" and Game.on_map(u) and a_la_vista(u):
			n += 1
	return n


# Alguien que no estaba en el mapa aparece en su casilla (quien robó la tarjeta, en el
# pasillo de servicio).
func anim_arrive(id: String) -> void:
	var u = Game.unit_by_id(s, id)
	if u == null:
		return
	if destapar():
		rebuild()
	var v := add_view(u)
	v.x = float(u.x)
	v.y = float(u.y)
	v.hy = stand(u.x, u.y)
	v.alpha = 0.0
	mirar()                                                # la luz llega con quien entra
	var paso := func(t: float) -> void:
		v.alpha = t
	await tween(520, paso)
	v.alpha = 1.0


# Las reglas resuelven todo de una vez y el tablero lo cuenta después, golpe por golpe. Lo que
# todavía no se contó no se tiene que notar: main anota acá, al empezar a contar, cómo se ve cada
# pieza hasta que le llegue su turno ("flota:id" o "stun:id" -> true o false), y lo va borrando.
var todavia := {}

# Los del enjambre (o la Guardia) que ya hicieron lo suyo en este turno, y se los vio terminar: van
# en gris, como los propios, hasta que le toca de nuevo al jugador. Los anota main (id -> true).
var actuaron := {}

func aturdida(u: Dictionary) -> bool:
	if helada.congelado(u.id):                              # dentro de su hielo está de pie
		return false
	return todavia.get("stun:" + str(u.id), u.stun > 0)


func flotando(u: Dictionary) -> bool:
	return todavia.get("flota:" + str(u.id), u.get("flota", false))


# altura a la que se para una figura en una casilla
func stand(x: int, y: int) -> float:
	if y < 0 or y >= s.h or x < 0 or x >= s.w or sacudida.visible:
		return 0.0
	var ch: String = s.tiles[y][x]
	if casco.visible and casco.alto_en(x, y) != INF:         # flota en el vacío, al final de su cable
		return casco.alto_en(x, y)
	return Data.height_of(ch) + (0.25 if ch == "t" or ch == "u" else 0.0) + (tunel.alto_en(x, y) if tunel.visible else 0.0)


# altura de la superficie de una casilla en un punto suyo (fx, fy entre 0 y 1)
func surf(x: int, y: int, fx: float = 0.5, fy: float = 0.5) -> float:
	if x < 0 or y < 0 or x >= s.w or y >= s.h or sacudida.visible:
		return 0.0
	var ch: String = s.tiles[y][x]
	if ch == "t" or ch == "u":
		var d := Terreno.stair_dir(s, x, y, H)
		var a: float = fx if d[0] > 0 else (1 - fx if d[0] < 0 else (fy if d[1] > 0 else 1 - fy))
		return Data.height_of(ch) - 0.5 + 0.27 + a
	if ch == "a" or ch == "o":
		return Data.height_of(ch) + 0.52
	if tunel.visible and tunel.alto_en(x, y) > 0.0:
		return Tunel.ALTO_CARRO
	if tunel.visible and tunel.macizo != null and s.tiles[y][x] == "^":
		return tunel.macizo.alto_en(x, y)
	return minf(H.at(x, y), mamparos.alto(x, y)) if y < H.rows else Data.height_of(ch)


func sync_views() -> void:
	for c in _nodo_fichas.get_children():
		c.queue_free()
	views.clear()
	for u in s.units:
		var v := {
			"x": float(u.x), "y": float(u.y), "hy": stand(u.x, u.y), "hp": u.hp, "alpha": 1.0 if Game.on_map(u) or u.get("caido", false) else 0.0,
			"ox": 0.0, "oz": 0.0, "lift": 0.0, "flash": 0.0, "fall": null, "face": null, "yaw": null, "held": null,
			"vx": 0.0, "vy": 0.0, "lx": 0.0, "lz": 0.0, "lvx": 0.0, "lvz": 0.0, "gen": 0, "xp": null
		}
		_armar_ficha(u, v)
		views[u.id] = v
	sync_apoyo()


# ---------- el apoyo de la operadora ----------
#
# Sobre una pieza puede haber una burbuja láser (v.burb, de 0 a 1: cuánto se ve) y, en el
# piso, el señuelo (v.cebo). Los nodos se arman la primera vez que hacen falta y van con
# la pieza; _poner_unidades los coloca en cada cuadro.

# Deja a la vista lo que dice el estado (al cargar una partida, al empezar un turno).
func sync_apoyo() -> void:
	for u in s.units:
		var v = views.get(u.id)
		if v == null:
			continue
		v["burb"] = 1.0 if int(u.get("burbuja", 0)) > 0 and Game.on_map(u) else 0.0
		v["capas"] = float(int(u.get("burbuja", 0)))
		v["cebo"] = 1.0 if u.get("senuelo", false) and Game.on_map(u) else 0.0


func _nodo_apoyo(malla: Mesh, sombreador: Shader) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = malla
	var m := ShaderMaterial.new()
	m.shader = sombreador
	m.render_priority = 6
	n.material_override = m
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.visible = false
	_nodo_fichas.add_child(n)
	return n


func _ocultar_apoyo(v: Dictionary) -> void:
	if v.has("n_burb"):
		v.n_burb.visible = false
	if v.has("n_cebo"):
		v.n_cebo.visible = false


func _poner_apoyo(v: Dictionary, p: Vector3, alpha: float, m0: Transform3D = Transform3D()) -> void:
	var b: float = v.get("burb", 0.0)
	if b > 0.0:
		if not v.has("n_burb"):
			var esfera := SphereMesh.new()
			esfera.radius = 0.5
			esfera.height = 1.0
			esfera.radial_segments = 28
			esfera.rings = 14
			v["n_burb"] = _nodo_apoyo(esfera, SH_BURBUJA)
		var n: MeshInstance3D = v.n_burb
		var alto: float = (v.pieza.alto if v.pieza != null else 1.0) * TALLA
		var k: float = lerpf(0.55, 1.0, _smooth(minf(1.0, b))) + maxf(0.0, b - 1.0) * 0.35       # al romperse se abre un poco
		n.visible = true
		n.transform = Transform3D(Basis.from_scale(Vector3(1.18 * k, (alto + 0.2) * k, 1.18 * k)), Vector3(p.x, p.y + v.lift + alto * 0.5, p.z))
		if v.has("aire"):
			n.transform = Transform3D(n.transform.basis, v.aire.origin + v.aire.basis.y.normalized() * alto * 0.5)
		else: n.transform = m0 * n.transform
		var m: ShaderMaterial = n.material_override
		m.set_shader_parameter("alfa", minf(1.0, b) * alpha * (1.0 - maxf(0.0, b - 1.0)))
		m.set_shader_parameter("golpe", 1.0 if now < v.get("burb_golpe", 0.0) else 0.0)
		m.set_shader_parameter("capas", v.get("capas", 1.0))
	elif v.has("n_burb"):
		v.n_burb.visible = false
	var c: float = v.get("cebo", 0.0)
	if c > 0.0:
		if not v.has("n_cebo"):
			var disco := QuadMesh.new()
			disco.size = Vector2(1.5, 1.5)
			disco.orientation = PlaneMesh.FACE_Y
			v["n_cebo"] = _nodo_apoyo(disco, SH_SENUELO)
		var n: MeshInstance3D = v.n_cebo
		n.visible = true
		n.transform = m0 * Transform3D(Basis(), Vector3(p.x, v.hy + 0.05, p.z))
		if v.has("aire"): n.visible = false
		n.material_override.set_shader_parameter("alfa", c * alpha)
	elif v.has("n_cebo"):
		v.n_cebo.visible = false


# Se cierra la burbuja sobre una pieza.
func anim_bubble(id: String, capas: int = 1) -> void:
	var v = views.get(id)
	if v == null:
		return
	_son("burbuja")
	v["capas"] = float(capas)
	var sube := func(t: float) -> void:
		v["burb"] = maxf(0.02, t)
	await tween(300, sube)
	v["burb"] = 1.0
	number(v, "burbuja", Color("c9b8ff"))
	await pause(260)


# La burbuja para un ataque: left dice cuántas capas le quedan. Sin capas, se rompe.
func anim_bubble_pop(id: String, left: int) -> void:
	var v = views.get(id)
	if v == null or v.get("burb", 0.0) <= 0.0:
		return
	v["capas"] = float(left)
	if left > 0:
		return
	_son("burbuja_rota")
	sparks(v, Color("c9b8ff"), 12)
	var rompe := func(t: float) -> void:
		v["burb"] = 1.0 + t                                # de 1 a 2: se abre y se apaga
	await tween(220, rompe)
	v["burb"] = 0.0


# Nadie la atacó: la burbuja se va sola.
func anim_bubble_end(id: String) -> void:
	var v = views.get(id)
	if v == null or v.get("burb", 0.0) <= 0.0:
		return
	var baja := func(t: float) -> void:
		v["burb"] = maxf(0.0, 1.0 - t)
	await tween(260, baja)
	v["burb"] = 0.0


# El señuelo cae sobre una pieza.
func anim_lure(id: String) -> void:
	var v = views.get(id)
	if v == null:
		return
	_son("senuelo")
	sparks(v, Color("ffc24a"), 12)
	var sube := func(t: float) -> void:
		v["cebo"] = maxf(0.02, t)
	await tween(320, sube)
	v["cebo"] = 1.0
	number(v, "señuelo", Color("ffc24a"))
	await pause(260)


func anim_lure_end(id: String) -> void:
	var v = views.get(id)
	if v == null or v.get("cebo", 0.0) <= 0.0:
		return
	var baja := func(t: float) -> void:
		v["cebo"] = maxf(0.0, 1.0 - t)
	await tween(260, baja)
	v["cebo"] = 0.0


# El rebote de una burbuja: lo que le devuelve a quien la golpeó.
func anim_rebote(id: String, dmg: int, hp: int, color: Color = Color("c9b8ff")) -> void:
	var v = views.get(id)
	if v == null:
		return
	_son("golpe")
	v.flash = _ahora() + 130
	v.hp = hp
	number(v, "-%d" % dmg, color)
	sparks(v, color)
	await pause(240)


# Los nodos de una unidad: la ficha del suelo y, encima, su pieza 3D o su figura de papel.
func _armar_ficha(u: Dictionary, v: Dictionary) -> void:
	var pieza = pieza_de(u.look)
	if u.has("coraza"):                                     # el perforador mayor lo dibuja tunel.gd
		pieza = tunel.pieza_del_mayor()
	v["aparte"] = u.has("coraza")
	var ficha := MeshInstance3D.new()
	ficha.mesh = _malla_ficha(u.team, pieza != null)
	v.mat_ficha = _material(SH_SOBRE, _tex_muros, 3)
	ficha.material_override = v.mat_ficha
	ficha.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_nodo_fichas.add_child(ficha)
	v.ficha = ficha

	var cuerpo := MeshInstance3D.new()
	cuerpo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if pieza != null:
		cuerpo.mesh = pieza.mesh
		v.mat = _material(SH_PIEZA, pieza.tex)
		v.mat_tenue = _material(SH_PIEZA_TENUE, pieza.tex, 4)
		v.pieza = pieza
		if u.has("wakes"):                                      # una cápsula en deshielo: quien duerme, y el vidrio
			v["adentro"] = capsulas.llenar(cuerpo, u.look, str(u.wakes.id))
	else:
		var look := _look(u)
		var f: Dictionary = _figuras[look]
		cuerpo.mesh = _malla_figura(f)
		v.mat = _material(SH_FIGURA, _figura_de(look), 4)
		v.pieza = null
	cuerpo.material_override = v.mat
	_nodo_fichas.add_child(cuerpo)
	v.cuerpo = cuerpo


func _look(u: Dictionary) -> String:
	return u.look if _figuras.has(u.look) else (u.cls if _figuras.has(u.cls) else "civilA")


func frame(u: Dictionary) -> Dictionary:
	return _figuras[_look(u)]


# El cartel de una figura: de los pies para arriba, con el ancho repartido según dónde pisa.
func _malla_figura(f: Dictionary) -> ArrayMesh:
	var b := Terreno.Buf.new()
	var x0: float = -f.ax * f.w
	var x1: float = (1 - f.ax) * f.w
	b.quad([Vector3(x0, f.h, 0), Vector3(x1, f.h, 0), Vector3(x1, 0, 0), Vector3(x0, 0, 0)], [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)], Color.WHITE)
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, b.arrays())
	return m


# La ficha del bando bajo cada figura: un hexágono de papel con su sombra. Bajo una pieza
# 3D, solo un anillo fino y brillante del color del bando, con un halo.
func _malla_ficha(team: String, anillo: bool) -> ArrayMesh:
	var clave := team + ("/anillo" if anillo else "")
	if _mallas_ficha.has(clave):
		return _mallas_ficha[clave]
	var b := Terreno.Buf.new()
	var t: Color = TEAM[team]
	if anillo:
		var luz := Color(minf(1, t.r + 0.22), minf(1, t.g + 0.22), minf(1, t.b + 0.1))
		_aro(b, 0.34, 0.47, 0.0, Color(luz.r, luz.g, luz.b, 0.2))
		_aro(b, 0.385, 0.425, 0.004, luz)
	else:
		_abanico(b, _hex(0.07, 0.06, 0.4, 0.0), Color(0.06, 0.07, 0.13, 0.3))
		_abanico(b, _hex(0, 0, 0.38, 0.004), Color(t.r * 0.42, t.g * 0.42, t.b * 0.42, 1))
		var p := _hex(0, 0, 0.31, 0.008)
		var c := Vector3(0, 0.008, 0)
		var brillo := [1.12, 1, 0.86, 0.8, 0.92, 1.06]
		for i in 6:
			var k: float = brillo[i]
			_tri(b, c, p[i], p[(i + 1) % 6], Color(minf(1, t.r * k), minf(1, t.g * k), minf(1, t.b * k), 1))
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, b.arrays())
	_mallas_ficha[clave] = m
	return m


func _hex(cx: float, cz: float, r: float, yy: float) -> Array:
	var p := []
	for i in 6:
		p.append(Vector3(cx + cos(i * 1.0472 + 0.5236) * r, yy, cz + sin(i * 1.0472 + 0.5236) * r * 0.9))
	return p


func _abanico(b, p: Array, c: Color) -> void:
	for i in range(1, p.size() - 1):
		_tri(b, p[0], p[i], p[i + 1], c)


func _aro(b, r0: float, r1: float, yy: float, c: Color) -> void:
	for i in 32:
		var a0 := (i / 32.0) * TAU
		var a1 := ((i + 1) / 32.0) * TAU
		_quad(b, Vector3(cos(a0) * r1, yy, sin(a0) * r1), Vector3(cos(a1) * r1, yy, sin(a1) * r1), Vector3(cos(a1) * r0, yy, sin(a1) * r0), Vector3(cos(a0) * r0, yy, sin(a0) * r0), c)


# ---------- cámara ----------

func resize() -> void:
	_css = get_viewport().get_visible_rect().size
	_css = Vector2(maxf(1, _css.x), maxf(1, _css.y))
	_focal = _css.y / 2.0 / tan(deg_to_rad(FOV) / 2.0)     # unidades de pantalla por casilla a distancia 1
	sellos.escalar(get_viewport().get_final_transform().get_scale().x)
	# Con la pantalla muy fina, o en un celular, alcanza con dos muestras por punto para suavizar
	# los bordes, y las otras dos ocupan más de 100 MB.
	var puntos: Vector2i = get_window().size
	var liviana: bool = puntos.x * puntos.y > 4000000 or OS.has_feature("web_android") or OS.has_feature("web_ios")
	get_viewport().msaa_3d = Viewport.MSAA_2X if liviana else Viewport.MSAA_4X
	if s.is_empty():
		return
	# por defecto: unas 11 casillas a lo ancho, sin que queden diminutas
	if not _zoom_set:
		cam.zoom = maxf(30, minf(64, minf(_css.y / 11, _css.x / 10)))
	clamp_cam()
	_update_camera(0, 0)


# Al cambiar de campaña: la cámara vuelve a su zoom y a su giro de entrada.
func forget_zoom() -> void:
	_zoom_set = false
	_zoom_meta = null
	cam.yaw = 0.0
	cam.yaw_to = 0.0
	cam.tx = null
	cam.tz = null


func set_zoom(z: float) -> void:
	cam.zoom = clampf(z, _min_zoom, _max_zoom)
	_zoom_set = true
	_zoom_meta = null                                   # el zoom del jugador le gana a un deslizamiento en curso
	clamp_cam()


func zoom_step(dir: int) -> void:
	set_zoom(cam.zoom * (1.15 if dir > 0 else 1 / 1.15))


# ---------- acercarse a una unidad (lo usa la mini ficha) ----------

var _zoom_meta = null                       # el zoom hacia el que se desliza la cámara; null si está quieta


# El zoom en el que la cámara va a quedar cuando termine de deslizarse.
func zoom_goal() -> float:
	return _zoom_meta if _zoom_meta != null else cam.zoom


# Lleva el zoom a z con un deslizamiento corto. No cuenta como zoom elegido por el
# jugador: eso es set_zoom, que además corta el deslizamiento.
func zoom_to(z: float, tope: float = 0.0) -> void:
	_zoom_meta = clampf(z, _min_zoom, maxf(_max_zoom, tope))
	if reduced:
		_step_zoom(1.0)


# Se acerca a una casilla: desliza la cámara hasta dejarla `bajo` unidades de pantalla por
# debajo del centro (lugar para un cartel encima) y, a la vez, lleva el zoom a z.
func lean_to(x: int, y: int, z: float, bajo: float = 0.0) -> void:
	if sacudida.visible:
		sacudida.acercarse(x, y, z, bajo)
		return
	z = clampf(z, _min_zoom, _max_zoom)
	var b := _bounds_at(z)
	var f: float = bajo / (z * _sin_p)
	stop_glide()
	cam.tx = clampf(x + 0.5 + sin(cam.yaw_to) * f, b.min_x, b.max_x)
	cam.tz = clampf(y + 0.5 - cos(cam.yaw_to) * f, b.min_z, b.max_z)
	_libre = false
	zoom_to(z)


var _libre := false                         # la cámara puede salirse de los bordes (ficha de detalle)
const DE_CERCA := 0.56                      # cuánto mira hacia abajo la cámara cuando mira a alguien de cerca: 32°
var de_cerca = null                         # la casilla que se está mirando así
var a_solas := ""                           # y a quién: las demás piezas no se ven mientras tanto


# Se acerca a una pieza para verle la cara: la cámara baja y la deja justo en `lugar`, un punto
# de la pantalla. alza: cuánto está levantada la pieza de su casilla. No respeta los bordes
# del mapa, que a ese zoom no dejarían llegar a una pieza de la orilla.
func mirar_de_cerca(quien: String, x: int, y: int, alza: float, z: float, lugar: Vector2) -> void:
	stop_glide()
	a_solas = quien
	if sacudida.visible:
		de_cerca = [x, y]
		sacudida.primer_plano(x, y, alza, z, lugar)
		return
	_libre = true
	de_cerca = [x, y]
	zoom_to(z, z)
	var yaw: float = cam.yaw_to
	var mira := Vector3(cos(DE_CERCA) * sin(yaw), -sin(DE_CERCA), -cos(DE_CERCA) * cos(yaw))
	var costado := Vector3(cos(yaw), 0, sin(yaw))
	var arriba := costado.cross(mira)
	var lejos: float = _focal / z
	# por dónde tiene que estar el ojo para que el rayo de ese punto de la pantalla pase por la pieza
	var rayo := mira + costado * ((lugar.x - _css.x / 2) / _focal) - arriba * ((lugar.y - _css.y / 2) / _focal)
	var pieza := Vector3(x + 0.5, stand(x, y) + alza + 0.62, y + 0.5)
	var alto_del_ojo := TARGET_Y - mira.y * lejos
	var ojo := pieza - rayo * ((pieza.y - alto_del_ojo) / rayo.y)
	cam.tx = ojo.x + mira.x * lejos
	cam.tz = ojo.z + mira.z * lejos


# Baja la cámara, para ver un lugar entero en vez del piso (la bóveda, al entrar y al final). giro: hacia
# dónde, si no es hacia donde miraba.
func mirar_de_lejos(x: float, z: float, zoom: float, cabeceo: float, giro = null) -> void:
	stop_glide()
	_libre = true
	boveda.vista = {"cabeceo": cabeceo, "giro": boveda.vista.giro if boveda.vista != null else cam.yaw_to}
	cam.yaw_to = float(giro) if giro != null else float(boveda.vista.giro)
	cam.tx = x
	cam.tz = z
	zoom_to(zoom, zoom)


# La cámara vuelve a respetar los bordes del mapa.
func soltar_camara() -> void:
	de_cerca = null
	sacudida.soltar_plano()
	if boveda.vista != null:
		cam.yaw_to = boveda.vista.giro
	boveda.vista = null
	a_solas = ""
	if not _libre:
		return
	_libre = false
	var b := _bounds_at(zoom_goal())
	var x: float = cam.tx if cam.tx != null else cam.x
	var y: float = cam.tz if cam.tx != null else cam.z
	cam.tx = clampf(x, b.min_x, b.max_x)
	cam.tz = clampf(y, b.min_z, b.max_z)


# Encuadra dos casillas a la vez (un combate): se centra entre las dos y se acerca.
func lean_between(x0: int, y0: int, x1: int, y1: int, z: float) -> void:
	if sacudida.visible:
		sacudida.entre(x0, y0, x1, y1, z)
		return
	z = clampf(z, _min_zoom, _max_zoom)
	var b := _bounds_at(z)
	stop_glide()
	_libre = false
	cam.tx = clampf((x0 + x1) / 2.0 + 0.5, b.min_x, b.max_x)
	cam.tz = clampf((y0 + y1) / 2.0 + 0.5, b.min_z, b.max_z)
	zoom_to(z)


# Los límites de la cámara con otro zoom.
func _bounds_at(z: float) -> Dictionary:
	var antes: float = cam.zoom
	cam.zoom = z
	var b := bounds()
	cam.zoom = antes
	return b


# Un paso del deslizamiento del zoom. Mientras dura cuida que la cámara termine dentro de
# los límites que va a tener al llegar: al alejarse entra más mapa en la pantalla.
func _step_zoom(f: float) -> void:
	if _zoom_meta == null:
		return
	var z: float = _zoom_meta
	cam.zoom += (z - cam.zoom) * (1.0 if reduced else 1 - pow(0.8, f))
	if absf(z - cam.zoom) < 0.05:
		cam.zoom = z
		_zoom_meta = null
	if _libre:
		return
	var b := _bounds_at(z)
	var x: float = cam.tx if cam.tx != null else cam.x
	var y: float = cam.tz if cam.tx != null else cam.z
	var tx := clampf(x, b.min_x, b.max_x)
	var tz := clampf(y, b.min_z, b.max_z)
	if absf(tx - x) + absf(tz - y) > 0.02:
		cam.tx = tx
		cam.tz = tz


# gira la cámara un cuarto de vuelta
func rotate_step(dir: int) -> void:
	if sacudida.visible:                                    # gira de lado: la pared pasa a ser el piso
		sacudida.rodar(dir)
		return
	cam.yaw_to += dir * PI / 2
	if not s.is_empty() and tunel.visible:             # en el túnel, el frente sin abrir se baja si queda adelante
		tunel.al_girar()


# De qué lado del mapa queda la cámara: 0 al sur (como arranca), 1 al oeste, 2 al norte, 3 al este.
func frente() -> int:
	return posmod(roundi(cam.yaw_to / (PI / 2)), 4)


# Para el teclado: a qué dirección del mapa corresponde "arriba" y "derecha" en pantalla.
func screen_dirs() -> Dictionary:
	var k := posmod(roundi(cam.yaw_to / (PI / 2)), 4)
	return {"up": [[0, -1], [1, 0], [0, 1], [-1, 0]][k], "right": [[1, 0], [0, 1], [-1, 0], [0, -1]][k]}


# media extensión, en casillas, de lo que la pantalla cubre del suelo
func _extent() -> Vector2:
	var hx: float = _css.x / cam.zoom / 2
	var hz: float = _css.y / (cam.zoom * _sin_p) / 2
	var c: float = absf(cos(cam.yaw))
	var sn: float = absf(sin(cam.yaw))
	return Vector2(c * hx + sn * hz, sn * hx + c * hz)


func _span(size: float, e: float, lo: float, hi: float) -> Vector2:
	if 2 * e >= size + lo + hi:
		return Vector2((size + hi - lo) / 2, (size + hi - lo) / 2)
	return Vector2(e - lo, size - e + hi)


func bounds() -> Dictionary:
	var e := _extent()
	if sacudida.visible:
		return sacudida.bounds(e)
	var bx := _span(s.w, e.x, 3.2, 3.2)
	var bz := _span(filas(), e.y, 2.6, 7.0 if s.get("kind") == "motin" else 3.4)      # abajo, lugar para ver entera a la tripulación al entrar en la bóveda
	return {"min_x": bx.x, "max_x": bx.y, "min_z": bz.x, "max_z": bz.y}


func clamp_cam() -> void:
	if _libre:
		return
	var b := bounds()
	cam.x = clampf(cam.x, b.min_x, b.max_x)
	cam.z = clampf(cam.z, b.min_z, b.max_z)


# corta un desplazamiento de cámara en curso y avisa a quien lo esperaba
func stop_glide() -> void:
	cam.tx = null
	glide_done.emit()


# arrastre de la pantalla, en unidades de pantalla
func drag_by(dx: float, dy: float) -> void:
	_libre = false
	stop_glide()
	var c: float = cos(cam.yaw)
	var sn: float = sin(cam.yaw)
	var r: float = -dx / cam.zoom
	var f: float = dy / (cam.zoom * _sin_p)
	cam.x += c * r + sn * f
	cam.z += sn * r - c * f
	clamp_cam()


# Mueve la cámara hasta centrar una casilla. Si ya se ve con margen, no hace nada.
func focus(x: int, y: int, force: bool = false) -> void:
	_libre = false
	if sacudida.visible:
		await sacudida.enfocar(x, y, force)
		return
	if not force:
		var p := project(x + 0.5, surf(x, y), y + 0.5)
		var mx := minf(_css.x * 0.2, cam.zoom * 2)
		var my := minf(_css.y * 0.25, cam.zoom * 3)
		if p.x > mx and p.x < _css.x - mx and p.y > my and p.y < _css.y - my:
			return
	var b := bounds()
	var tx := clampf(x + 0.5, b.min_x, b.max_x)
	var tz := clampf(y + 0.5, b.min_z, b.max_z)
	if absf(tx - cam.x) + absf(tz - cam.z) < 0.05:
		return
	stop_glide()
	cam.tx = tx
	cam.tz = tz
	await glide_done


# Hacia dónde está mirando la cámara, o hacia dónde va si se está moviendo.
func meta() -> Vector2:
	return Vector2(cam.tx, cam.tz) if cam.tx != null else Vector2(cam.x, cam.z)


# Vuelve a mirar ahí (ver meta), sin que nadie tenga que esperarla.
func volver_a(p: Vector2) -> void:
	if meta().distance_to(p) < 0.05:
		return
	_libre = false
	stop_glide()
	cam.tx = p.x
	cam.tz = p.y


# Mueve la cámara para que se vean todas esas casillas a la vez. Si ya se ven, no hace nada; si no
# entran, además se aleja lo justo (quien llama devuelve el zoom después).
func abarcar(casillas: Array) -> void:
	if casillas.is_empty():
		return
	if casillas.size() == 1:
		await focus(int(casillas[0][0]), int(casillas[0][1]))
		return
	_libre = false
	if sacudida.visible:
		await sacudida.abarcar(casillas)
		return
	var x0 := INF
	var x1 := -INF
	var y0 := INF
	var y1 := -INF
	var lejos := 0.0                                          # cuántas veces más de lo que entra hoy en la pantalla
	var c: float = cos(cam.yaw_to)
	var sn: float = sin(cam.yaw_to)
	var a_mano := true
	for q in casillas:
		x0 = minf(x0, q[0])
		x1 = maxf(x1, q[0])
		y0 = minf(y0, q[1])
		y1 = maxf(y1, q[1])
		var p := project(q[0] + 0.5, surf(int(q[0]), int(q[1])), q[1] + 0.5)
		if p.z <= 0 or p.x < _css.x * 0.06 or p.x > _css.x * 0.94 or p.y < _css.y * 0.1 or p.y > _css.y * 0.92:
			a_mano = false
	if a_mano:
		return
	var z: float = cam.zoom
	for n in 6:                                               # al alejarse cambia cuánto agranda la perspectiva lo que está cerca
		lejos = 0.0
		for q in casillas:
			var dx: float = q[0] - (x0 + x1) / 2.0
			var dy: float = q[1] - (y0 + y1) / 2.0
			var hacia: float = c * dy - sn * dx                 # hacia la cámara
			var agranda: float = 1.0 / maxf(0.2, 1.0 - hacia * _cos_p * z / _focal)
			lejos = maxf(lejos, (absf(c * dx + sn * dy) + 0.6) * z * agranda / (_css.x * 0.47))
			lejos = maxf(lejos, absf(hacia) * z * _sin_p * agranda / (_css.y * 0.36))
		if lejos <= 1.0:
			break
		z /= lejos
	z = clampf(z, _min_zoom, _max_zoom)
	var b := _bounds_at(z)
	stop_glide()
	cam.tx = clampf((x0 + x1) / 2.0 + 0.5, b.min_x, b.max_x)
	cam.tz = clampf((y0 + y1) / 2.0 + 0.5, b.min_z, b.max_z)
	if z < cam.zoom:
		zoom_to(z)
	await glide_done


# Paseo lento por el mapa, para la pantalla de título.
func title(t: float) -> void:
	var b := bounds()
	cam.z = b.min_z + (b.max_z - b.min_z) * (0.5 - 0.5 * cos(t / 9000.0))
	cam.sway = 0.16 * sin(t / 6500.0)


func _update_camera(sx: float, sz: float) -> void:
	var yaw: float = cam.yaw + cam.sway
	var f := Vector3(_cos_p * sin(yaw), -_sin_p, -_cos_p * cos(yaw))
	_dist = _focal / cam.zoom
	var target := Vector3(cam.x + sx, sacudida.alto if sacudida.visible else TARGET_Y, cam.z + sz)
	_eye = target - f * _dist
	_fwd = f
	_side = Vector2(cos(yaw), sin(yaw))
	_camara.near = maxf(0.5, _dist * 0.3)
	_camara.far = _dist * 3 + 70
	_camara.look_at_from_position(_eye, target, Vector3.UP)
	if sacudida.visible:
		_camara.near = 0.5
		_camara.far = 700.0
		sacudida.camara(_camara)
	casco.camara()
	var niebla := Vector3(1000, 0, 0) if sacudida.visible else Vector3(_dist + 3, 1.0 / 30.0, 0.5)
	if not niebla.is_equal_approx(_niebla):
		_niebla = niebla
		var vivos := []
		for r in _con_niebla:
			var m = r.get_ref()
			if m:
				m.set_shader_parameter("niebla", niebla)
				vivos.append(r)
		_con_niebla = vivos


# punto del mundo -> (x, y) en pantalla, y en z a qué distancia queda de la cámara
func project(x: float, y: float, z: float) -> Vector3:
	var p := Vector3(x, y, z)
	var q := _camara.unproject_position(p)
	return Vector3(q.x, q.y, (p - _eye).dot(_fwd))


# Casilla bajo un punto de la pantalla: sigue el rayo hasta que toca una caja.
func pick(cx: float, cy: float) -> Array:
	var o := _camara.project_ray_origin(Vector2(cx, cy))
	var d := _camara.project_ray_normal(Vector2(cx, cy))
	if sacudida.visible:
		return sacudida.pick(o, d)
	if casco.visible:                                       # quien flota no está parado en su casilla: cuenta tocar su figura
		for u in s.units:
			var v = views.get(u.id)
			if v == null or not Game.on_map(u) or not flotando(u):
				continue
			var q := project(v.x + 0.5, v.hy + 0.6, v.y + 0.5)
			if Vector2(q.x - cx, q.y - cy).length() < 0.62 * cam.zoom:
				return [int(u.x), int(u.y)]
	if d.y >= -1e-4:
		return [-1, -1]
	var t0 := maxf(0, (2.4 - o.y) / d.y)
	var t1 := (-0.02 - o.y) / d.y
	var rows := filas()
	var moviendo: bool = hl.move != null or hl.targets != null
	var px := 0.0
	var pz := 0.0
	var t := t0
	while t <= t1:
		px = o.x + d.x * t
		pz = o.z + d.z * t
		var x := floori(px)
		var y := floori(pz)
		if x >= 0 and y >= 0 and x < s.w and y < rows:
			var alto := surf(x, y, px - x, pz - y)
			if moviendo:
				alto = minf(alto, mamparos.alto_al_tocar(x, y))
			if o.y + d.y * t <= alto:
				return [x, y]
		t += 0.015
	return [floori(px), floori(pz)]


func _en(lista, k: int) -> bool:
	return lista != null and lista.has(k)


# Casilla que el jugador quiso tocar. Si el dedo cae sobre una figura y la casilla de
# atrás no dice nada (no está resaltada ni ocupada), vale la casilla de la figura.
func tile_at_css(cx: float, cy: float) -> Array:
	var p := pick(cx, cy)
	var x: int = p[0]
	var y: int = p[1]
	var k := Game.key(x, y)
	var inside: bool = x >= 0 and y >= 0 and x < s.w and y < filas()
	if inside:
		if _en(hl.move, k) or _en(hl.attack, k) or _en(hl.heal, k):
			return [x, y]
		if hl.targets != null:
			for t in hl.targets:
				if t[0] == x and t[1] == y:
					return [x, y]
		for u in s.units:
			if Game.on_map(u) and u.x == x and u.y == y:
				return [x, y]
		if Game.mouth_tiles(s).has([x, y]):
			return [x, y]
	var best = null
	var best_w := INF
	for u in s.units:
		var v = views.get(u.id)
		if not Game.on_map(u) or v == null or v.alpha <= 0 or v.held != null or not a_la_vista(u):
			continue                                        # la que va en la mano no está en su casilla: no cuenta
		if sacudida.visible:                                # acostada en una pared o cabeza abajo: lo que se ve de ella
			var w := sacudida.toca(v, Vector2(cx, cy))
			if w < best_w:
				best = u
				best_w = w
			continue
		var q := project(v.x + 0.5, v.hy, v.y + 0.5)
		var ppu := _focal / q.z
		var f := frame(u)
		if absf(cx - q.x) < 0.27 * ppu and cy < q.y + 0.06 * ppu and cy > q.y - f.h * 0.94 * ppu and q.z < best_w:
			best = u
			best_w = q.z
	return [best.x, best.y] if best != null else [x, y]


# Dónde poner un cartel sobre la figura de una casilla: [x, y de arriba de la cabeza, tamaño de la casilla].
func css_of_tile(x: int, y: int) -> Array:
	if sacudida.visible:
		return sacudida.cartel(x, y)
	var q := project(x + 0.5, stand(x, y), y + 0.5)
	var ppu := _focal / q.z
	return [q.x, q.y - 1.35 * ppu, ppu]


# Dónde se ve una unidad, para colgarle un cartel: [x del centro, y de arriba de su barra
# de vida, y del pie de su casilla, tamaño de la casilla]. Sigue a la pieza donde esté
# (caminando o en la mano). Vacío si no está a la vista.
func css_of_unit(id: String) -> Array:
	var v = views.get(id)
	var u = Game.unit_by_id(s, id)
	if v == null or u == null or v.alpha <= 0 or v.fall != null:
		return []
	if sacudida.visible:
		return sacudida.cartel_de(v)
	var px: float = v.x + 0.5 + v.ox
	var pz: float = v.y + 0.5 + v.oz
	var alto: float = v.hy + v.lift
	var q := project(px, alto, pz)
	if q.z <= 0:
		return []
	var ppu := _focal / q.z
	var top: float
	if v.pieza != null:
		top = project(px, alto + v.pieza.alto * (0.8 if aturdida(u) else 1.0), pz).y - 0.2 * ppu
	else:
		top = q.y - frame(u).h * (0.62 if aturdida(u) else 1.0) * ppu
	return [q.x, top - 3.0, q.y + 0.42 * ppu, ppu]         # la unidad con ficha no lleva barra: la ficha va pegada a la cabeza


# ---------- animaciones ----------

# El reloj de las animaciones, en milisegundos de juego (no de pared): avanza con cada cuadro.
func _ahora() -> float:
	return _reloj


static func _ease(t: float) -> float:
	return 1 - (1 - t) * (1 - t)


static func _smooth(t: float) -> float:
	return t * t * (3 - 2 * t)


# Llama a fn(t) en cada cuadro, con t de 0 a 1, durante ms milisegundos.
func tween(ms: float, fn: Callable) -> void:
	var dur := 0.0 if reduced else ms / speed
	var t0 := _ahora()
	while true:
		var t := 1.0 if dur <= 0 else minf(1.0, (_ahora() - t0) / dur)
		fn.call(t)
		if t >= 1.0:
			break
		await get_tree().process_frame


func _son(nombre: String, db: float = 0.0, tono: float = 1.0) -> void:
	if sonar.is_valid():
		sonar.call(nombre, db, tono)


func pause(ms: float) -> void:
	var dur := 0.0 if reduced else ms / speed
	if dur > 0:
		await get_tree().create_timer(dur / 1000.0).timeout


func shake(ms: float) -> void:
	if not reduced:
		_shake_until = _ahora() + ms


func anim_move(id: String, path: Array, ms_per_tile: float = 75) -> void:
	var v: Dictionary = views[id]
	if path.size() > 1:
		_son("desliza")
	for i in range(1, path.size()):
		var a: Array = path[i - 1]
		var b: Array = path[i]
		if sacudida.visible and absi(int(b[1]) - int(a[1])) > 1:      # dobla el rincón, a otra cara
			v.face = null
			v.yaw = PI / 2.0 if int(b[0]) % 8 == 0 else -PI / 2.0
			await sacudida.anim_rincon(v, a[0], a[1], b[0], b[1], ms_per_tile * 1.7)
			continue
		var h0 := stand(a[0], a[1])
		var h1 := stand(b[0], b[1])
		var hop := 0.16 if absf(h1 - h0) > 0.05 else 0.0       # un saltito al cambiar de nivel
		v.face = atan2(b[0] - a[0], b[1] - a[1])                # mira hacia donde pisa
		var paso := func(t: float) -> void:
			v.x = a[0] + (b[0] - a[0]) * t
			v.y = a[1] + (b[1] - a[1]) * t
			v.hy = h0 + (h1 - h0) * _smooth(t) + hop * sin(PI * t)
		await tween(ms_per_tile * (1.5 if hop > 0 else 1.0), paso)
	v.face = null
	if path.size():
		place(id, path[-1][0], path[-1][1])
		if path.size() > 1:
			_son("apoya", -9.0, 1.15)                       # se asienta: un golpe de madera más chico que al soltarla


func place(id: String, x: int, y: int) -> void:
	var v: Dictionary = views[id]
	v.x = float(x)
	v.y = float(y)
	v.hy = stand(x, y)


# la cabeza de una figura, en el mundo
func _head(v: Dictionary) -> Vector3:
	if sacudida.visible:
		return sacudida.cabeza(v) + Vector3(0, 0.4, 0)
	return Vector3(v.x + 0.5, v.hy + 1.3 / _cos_p, v.y + 0.5)


func number(v: Dictionary, text: String, color: Color) -> void:
	var p := _head(v)
	_fx.append({"type": "num", "x": p.x, "y": p.y, "z": p.z, "text": text, "color": color, "t0": _ahora(), "dur": 800.0 / speed})


func sparks(v: Dictionary, color: Color, n: int = 7) -> void:
	var de: Vector3 = sacudida.cabeza(v) if sacudida.visible else Vector3(v.x + 0.5, v.hy + 0.9, v.y + 0.5)
	for i in n:
		var a := randf() * TAU
		var sp := 0.0012 + randf() * 0.002
		_fx.append({"type": "dot", "x": de.x, "y": de.y, "z": de.z, "vx": cos(a) * sp, "vy": 0.001 + randf() * 0.002, "vz": sin(a) * sp, "color": color, "t0": _ahora(), "dur": 420.0, "size": 0.07, "spin": randf() * 3})


func puff(x: float, y: float, z: float, n: int = 6, spread: float = 0.25, color: Color = Color("f4efe4")) -> void:
	for i in n:
		_fx.append({"type": "puff", "x": x + (randf() - 0.5) * spread, "y": y, "z": z + (randf() - 0.5) * spread, "vx": (randf() - 0.5) * 0.0002, "vy": 0.0005 + randf() * 0.0005, "vz": 0.0, "color": color, "t0": _ahora() + i * 40, "dur": 1400 + randf() * 600, "size": 0.09 + randf() * 0.08, "spin": randf() * 3})


# Una pieza golpea. golpes: los eventos «strike» de ese golpe; son varios cuando el arma
# atraviesa, y entonces hay una sola estocada y les llega a todos en el mismo momento.
func anim_strikes(golpes: Array, from: Dictionary) -> void:
	var a: Dictionary = views[from.id]
	var to: Dictionary = Game.unit_by_id(s, golpes[0].to)
	var d: Dictionary = views[to.id]
	var en: Array = Game.aim_at(s, from, to, from.x, from.y) if to.has("coraza") else [d.x, d.y]
	var fondo: float = 0.42 if golpes.size() > 1 else 0.28          # la que atraviesa se tira más a fondo
	var dx: float = signf(en[0] - a.x) * fondo
	var dz: float = signf(en[1] - a.y) * fondo
	if sacudida.visible:                                    # de una cara a otra: hacia donde quede, sobre su propio piso
		var va := sacudida.hacia(a, d) * fondo
		dx = va.x
		dz = va.y
	var ida := func(t: float) -> void:
		a.ox = dx * _ease(t)
		a.oz = dz * _ease(t)
	var arma = Game.weapon_of(from)
	if arma != null and arma.get("tiro", false):
		_son("laser")
	else:
		_son("arco" if absf(en[0] - a.x) + absf(en[1] - a.y) > 1.5 and (arma == null or arma.type == "arco") else "tajo")
	await tween(110, ida)
	if golpes.size() > 1:
		_lanzazo(a, views[golpes[-1].to])
	# el sonido, uno solo: el del golpe que más duele
	var fuerte: Dictionary = golpes[0]
	for ev in golpes:
		if _pesa(ev) > _pesa(fuerte):
			fuerte = ev
	for ev in golpes:
		_golpe(ev, views[ev.to], is_same(ev, fuerte))
	var vuelta := func(t: float) -> void:
		a.ox = dx * (1 - t)
		a.oz = dz * (1 - t)
	await tween(150, vuelta)
	a.ox = 0.0
	a.oz = 0.0
	await pause(120)


static func _pesa(ev: Dictionary) -> int:
	return -1 if not ev.hit else int(ev.dmg)


# Lo que se ve en quien recibe un golpe: el número, el destello, las chispas.
func _golpe(ev: Dictionary, d: Dictionary, suena: bool) -> void:
	if ev.get("burbuja", false):                            # lo para la burbuja: no pasa nada
		if suena:
			_son("bloqueo")
		d["burb_golpe"] = _ahora() + 200
		number(d, "burbuja", Color("c9b8ff"))
		sparks(d, Color("c9b8ff"), 5)
	elif ev.hit:
		if suena:
			_son("bloqueo" if ev.dmg == 0 else ("golpe_fuerte" if ev.dmg >= 8 else "golpe"))
		d.flash = _ahora() + 130
		d.hp = ev.hp
		number(d, "0" if ev.dmg == 0 else "-%d" % ev.dmg, Color("d8d2c4") if ev.dmg == 0 else Color("ffd9c9"))
		sparks(d, Color("d8d2c4") if ev.dmg == 0 else Color("ffe7a3"))
		if ev.dmg >= 8:
			shake(140)
	else:
		if suena:
			_son("fallo")
		number(d, "falla", Color("dbe6ec"))


# La hoja de luz de un lanzazo que atraviesa: sale de quien ataca y cruza hasta el último.
func _lanzazo(a: Dictionary, d: Dictionary) -> void:
	var de := Vector3(a.x + 0.5, a.hy + 0.62, a.y + 0.5)
	var hasta := Vector3(d.x + 0.5, d.hy + 0.62, d.y + 0.5)
	var hacia := (hasta - de).normalized()
	_fx.append({"type": "lanza", "de": de + hacia * 0.3, "a": hasta + hacia * 0.4, "color": Color("bfe9ff"), "t0": _ahora(), "dur": 300.0 / speed})


# Algo enorme lo atropella: sale despedida por el aire y cae en la casilla que le dieron.
# ev: { id, dmg, hp, from, x, y }.
func anim_trample(ev: Dictionary) -> void:
	var v = views.get(ev.id)
	if v == null:
		return
	_son("golpe_fuerte")
	v.flash = _ahora() + 200
	v.hp = int(ev.hp)
	if int(ev.dmg) > 0:
		number(v, "-%d" % int(ev.dmg), Color("ff9d8a"))
	sparks(v, Color("ffd9a0"), 9)
	var x0: float = ev.from[0]
	var y0: float = ev.from[1]
	var h0: float = stand(int(x0), int(y0))
	var h1: float = stand(ev.x, ev.y)
	var paso := func(t: float) -> void:
		v.x = lerpf(x0, float(ev.x), t)
		v.y = lerpf(y0, float(ev.y), t)
		v.hy = lerpf(h0, h1, t) + 0.9 * sin(PI * t)
	await tween(420, paso)
	v.x = float(ev.x)
	v.y = float(ev.y)
	v.hy = h1
	puff(v.x + 0.5, h1 + 0.1, v.y + 0.5, 4, 0.5)


func anim_die(id: String) -> void:
	var v: Dictionary = views[id]
	if helada.congelado(id):                                # se parte con su hielo
		_son("hielo")
		helada.romper(id)
	_son("cae")
	v.flash = _ahora() + 160
	var paso := func(t: float) -> void:
		v.alpha = 1 - t
		v.lift = 0.15 * t
	await tween(420, paso)
	v.alpha = 0.0
	v.lift = 0.0


func anim_escape(id: String) -> void:
	var v: Dictionary = views[id]
	_son("escapa")
	var paso := func(t: float) -> void:
		v.alpha = 1 - t
		v.lift = 0.55 * t
	await tween(360, paso)
	v.alpha = 0.0
	v.lift = 0.0


func anim_heal(id: String, amount: int, hp: int) -> void:
	var v: Dictionary = views[id]
	v.hp = hp
	_son("cura")
	number(v, "+%d" % amount, Color("a8f0bf"))
	sparks(v, Color("a8f0bf"), 9)
	await pause(380)


# La experiencia que gana una pieza: una barra igual a la de vida, encima de ella, que se
# llena ahí mismo. Si pasa de 100 se enciende, se vacía y sigue con lo que sobra.
func anim_xp(id: String, desde: int, gana: int) -> void:
	var v = views.get(id)
	if v == null or v.alpha <= 0 or gana <= 0:
		return
	var x := {"v": float(desde), "alfa": 0.0, "oro": 0.0, "texto": "+%d" % gana}
	v.xp = x
	var aparece := func(t: float) -> void:
		x.alfa = t
	await tween(120, aparece)
	_son("exp")
	var de := float(desde)
	var total := float(desde + gana)
	while true:
		var hasta := minf(100.0, total)
		var sube := func(t: float) -> void:
			x.v = lerpf(de, hasta, _smooth(t))
		await tween(maxf(200.0, (hasta - de) * 8.0), sube)
		if total < 100.0:
			break
		var brilla := func(t: float) -> void:               # llegó a 100: sube de nivel
			x.oro = sin(PI * minf(1.0, t * 1.1))
		await tween(300, brilla)
		x.oro = 0.0
		total -= 100.0
		de = 0.0
		x.v = 0.0
	await pause(430)
	var se_va := func(t: float) -> void:
		x.alfa = 1.0 - t
	await tween(160, se_va)
	if is_same(v.get("xp"), x):
		v.xp = null


func anim_open(x: int, y: int) -> void:
	_son("puerta")
	rebuild()
	puff(x + 0.5, 0.5, y + 0.5, 8, 0.7)
	shake(120)
	await pause(320)


# el agua no se dibuja hasta que arranca anim_flood
func hold_flood() -> void:
	_flood = {"t0": INF, "dur": 1.0}


func anim_flood() -> void:
	_son("agua")
	rebuild()
	_flood = {"t0": _ahora(), "dur": (1.0 if reduced else 1500.0) / speed}
	shake(900)
	for sp in spouts():
		puff(sp[0] + 0.5 + sp[2] * 0.7, 0.9, sp[1] + 0.5, 14, 0.7)
	await pause(1500)
	_flood = null


# bocas del acueducto que quedan en pie: [x, y, hacia dónde tiran (+1 este, -1 oeste)]
func spouts() -> Array:
	var out := []
	var rows: int = s.h - view_fallen
	for y in rows:
		for x in int(s.w):
			if s.tiles[y][x] == "o":
				out.append([x, y, 1 if _bajo(x + 1, y) or not _bajo(x - 1, y) else -1])
	return out


func _bajo(x: int, y: int) -> bool:
	return x >= 0 and x < s.w and Data.height_of(s.tiles[y][x]) < 0.3 and not "#sDao".contains(s.tiles[y][x])


func anim_push(list: Array) -> void:
	var datos := []
	for ev in list:
		datos.append({"ev": ev, "v": views[ev.id], "y0": float(ev.from[1]), "y1": float(ev.to[1]), "h0": stand(ev.from[0], ev.from[1]), "h1": stand(ev.to[0], ev.to[1])})
	_son("arrastre")
	var paso := func(t: float) -> void:
		for d in datos:
			d.v.y = d.y0 + (d.y1 - d.y0) * _ease(t)
			d.v.hy = d.h0 + (d.h1 - d.h0) * _ease(t)
	await tween(520, paso)
	for d in datos:
		d.v.y = d.y1
		d.v.hy = d.h1
		d.v.hp = d.ev.hp
		if d.ev.swept:
			d.v.flash = _ahora() + 140
			sparks(d.v, Color("c8ecf8"), 8)
	await pause(250)


# Las filas se sueltan casilla a casilla, con lo que tengan encima.
func anim_collapse(rows: Array, victims: Array) -> void:
	_son("derrumbe")
	shake(650)
	await pause(420)
	var t0 := _ahora()
	var dur := 1000.0 / speed
	_soltar_sueltas()
	var desde: float = _mat_tops.get_shader_parameter("grietas_desde")
	for y in rows:
		for x in int(s.w):
			var p := Terreno.build_piece(s, H, x, y, _uvw, _props)
			var delay: float = (Relieve.azar(x, y, 31) * 380 + (rows[0] - y) * 160) / speed
			var malla := ArrayMesh.new()
			var mats := []
			for par in [[p.tops, _tex_mapa, true], [p.walls, _tex_muros, false]]:
				if par[0].v.size() == 0:
					continue
				malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, par[0].arrays())
				var m := _material(SH_SUELTO, par[1], -1)
				if par[2]:
					m.set_shader_parameter("grietas", _tex_grietas)
					m.set_shader_parameter("filas", float(s.h))
					m.set_shader_parameter("grietas_desde", desde)
				malla.surface_set_material(malla.get_surface_count() - 1, m)
				mats.append(m)
			var nodo := MeshInstance3D.new()
			nodo.mesh = malla
			nodo.position = p.center
			nodo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_nodo_sueltas.add_child(nodo)
			_sueltas.append({"nodo": nodo, "mats": mats, "t0": t0 + delay, "dur": dur, "center": p.center, "rx": (Relieve.azar(x, y, 32) - 0.5) * 1.6, "rz": (Relieve.azar(x, y, 33) - 0.5) * 1.6})
			for id in victims:
				var u = Game.unit_by_id(s, id)
				if u.x == x and u.y == y:
					views[id].fall = {"t0": t0 + delay, "dur": dur}
	view_fallen += rows.size()
	remesh()                               # las cajas que quedan; el papel de arriba se repinta al final
	await pause(1350)
	for id in victims:
		views[id].alpha = 0.0
		views[id].fall = null
	_soltar_sueltas()
	rebuild()
	clamp_cam()


func _soltar_sueltas() -> void:
	for p in _sueltas:
		p.nodo.queue_free()
	_sueltas.clear()


# ---------- la pieza en la mano ----------

func is_piece(u: Dictionary) -> bool:
	return _hay_piezas.has(u.look)


func is_held(id: String) -> bool:
	var v = views.get(id)
	return v != null and v.held != null


# Levanta una pieza 3D y la lleva flotando sobre la casilla (x, y), como si se la
# tuviera agarrada de la cabeza. face: hacia dónde quedaría mirando si se la suelta ahí.
func hold(id: String, x: int, y: int, face = null) -> void:
	var v: Dictionary = views[id]
	v.gen += 1
	if v.held != null:
		v.held.x = x
		v.held.y = y
		v.held.face = face
	else:
		v.held = {"x": x, "y": y, "face": face}
		v.vx = 0.0
		v.vy = 0.0
		_son("toma")


# La suelta sobre (x, y): termina de llegar, cae y da un rebote corto.
func drop(id: String, x: int, y: int) -> void:
	var v: Dictionary = views[id]
	if v.held == null:
		place(id, x, y)
		return
	v.gen += 1
	var gen: int = v.gen
	var t0 := _ahora()
	v.held.x = x
	v.held.y = y
	while not reduced and v.gen == gen and Vector2(v.x - x, v.y - y).length() > 0.06 and _ahora() - t0 < 500:
		await get_tree().process_frame
	if v.gen != gen:
		return
	v.held = null
	v.face = null
	var x0: float = v.x
	var y0: float = v.y
	var l0: float = v.lift
	var h0: float = v.hy
	var h1 := stand(x, y)
	var caer := func(t: float) -> void:
		if v.gen == gen:
			v.x = x0 + (x - x0) * t
			v.y = y0 + (y - y0) * t
			v.lift = l0 * (1 - t * t)
			v.hy = h0 + (h1 - h0) * t
	await tween(140, caer)
	if v.gen != gen or not is_same(views.get(id), v):       # la tomaron de nuevo, o el tablero ya es otro
		return
	place(id, x, y)
	v.lift = 0.0
	_son("apoya")
	if sacudida.visible and not reduced:
		sacudida.polvo(sacudida.mundo(x + 0.5, 0.0, y + 0.5), 6)
	elif not reduced:                                     # el polvo del golpe, alrededor de la peana
		for i in 6:
			var a := (i / 6.0) * TAU + randf()
			var sp := 0.0011 + randf() * 0.0008
			_fx.append({"type": "dot", "x": x + 0.5 + cos(a) * 0.3, "y": h1 + 0.05, "z": y + 0.5 + sin(a) * 0.3, "vx": cos(a) * sp, "vy": 0.0004, "vz": sin(a) * sp, "color": Color("d9d0bd"), "t0": _ahora(), "dur": 320.0, "size": 0.05, "spin": randf() * 3})
	var rebote := func(t: float) -> void:
		if v.gen == gen:
			v.lift = 0.05 * sin(PI * t)
	await tween(130, rebote)
	if v.gen == gen:
		v.lift = 0.0


# Un paso de la física de las piezas: la que está en la mano sigue a su casilla con un
# resorte y se inclina hacia donde va, más cuanto más rápido; al frenar, se balancea.
func _step_pieces() -> void:
	var f := minf(3, (now - (_last_step if _last_step > 0 else now)) / 16.7)
	_last_step = now
	for u in s.units:
		if not _hay_piezas.has(u.look):
			continue
		var v = views.get(u.id)
		if v == null:
			continue
		var h = v.held
		if h == null and v.lx == 0 and v.lz == 0:
			continue
		var tx := 0.0
		var tz := 0.0
		if h != null:
			if reduced:
				v.x = float(h.x)
				v.y = float(h.y)
				v.vx = 0.0
				v.vy = 0.0
			else:
				v.vx += ((h.x - v.x) * 0.06 - v.vx * 0.4) * f
				v.vy += ((h.y - v.y) * 0.06 - v.vy * 0.4) * f
				v.x += v.vx * f
				v.y += v.vy * f
				var m: float = Vector2(v.vx, v.vy).length() * 3.4
				var k: float = 0.5 / m if m > 0.5 else 1.0
				tx = v.vx * 3.4 * k
				tz = v.vy * 3.4 * k
			var piso := maxf(stand(roundi(v.x), roundi(v.y)), stand(h.x, h.y))
			v.hy += (piso - v.hy) * minf(1, 0.3 * f)
			v.lift += (0.42 - v.lift) * minf(1, 0.22 * f)
			v.face = h.face
		if reduced:
			v.lx = 0.0
			v.lz = 0.0
			v.lvx = 0.0
			v.lvz = 0.0
			continue
		v.lvx += ((tx - v.lx) * 0.13 - v.lvx * 0.26) * f
		v.lvz += ((tz - v.lz) * 0.13 - v.lvz * 0.26) * f
		v.lx += v.lvx * f
		v.lz += v.lvz * f
		if h == null and absf(v.lx) + absf(v.lz) + absf(v.lvx) + absf(v.lvz) < 0.002:
			v.lx = 0.0
			v.lz = 0.0
			v.lvx = 0.0
			v.lvz = 0.0


# ---------- cada cuadro ----------

func _process(delta: float) -> void:
	_reloj += delta * 1000.0
	_delta = delta
	if s.is_empty():
		return
	now = _reloj
	var f := delta * 60.0                                 # los ritmos están medidos a 60 cuadros por segundo
	if cam.tx != null:
		var k := 1 - pow(0.8, f)
		cam.x += (cam.tx - cam.x) * k
		cam.z += (cam.tz - cam.z) * k
		if absf(cam.tx - cam.x) + absf(cam.tz - cam.z) < 0.03 or reduced:
			cam.x = cam.tx
			cam.z = cam.tz
			stop_glide()
	_step_zoom(f)
	if cam.yaw != cam.yaw_to:
		cam.yaw += (cam.yaw_to - cam.yaw) * (1.0 if reduced else 1 - pow(0.84 if boveda.vista == null else 0.93, f))
		if absf(cam.yaw_to - cam.yaw) < 0.002:
			cam.yaw = cam.yaw_to
		clamp_cam()
	var cabeceo := _cabeceo_meta()
	if cam.pitch != cabeceo:
		cam.pitch += (cabeceo - cam.pitch) * (1.0 if reduced else 1 - pow(0.84, f))
		if absf(cabeceo - cam.pitch) < 0.002:
			cam.pitch = cabeceo
		_sin_p = sin(cam.pitch)
		_cos_p = cos(cam.pitch)
		clamp_cam()
	var sx := 0.0
	var sz := 0.0
	if now < _shake_until:
		sx = (randf() - 0.5) * 0.12
		sz = (randf() - 0.5) * 0.12
	_update_camera(sx, sz)
	_poner_muros_casco()

	_step_pieces()
	_visibles = _visible_units()
	if s.has("kind") and not sacudida.visible:
		mamparos.poner(delta)
	_velar(_visibles, f)
	_poner_unidades(f)
	huerta.poner(delta, _luz_de_la_camara())
	tunel.poner(delta, _luz_de_la_camara())
	casco.poner(delta)
	casco.poner_piezas(_visibles)
	helada.poner(delta, _luz_de_la_camara())
	motin.poner(delta, _luz_de_la_camara())
	boveda.poner(delta)
	sacudida.poner(delta)
	_poner_cajas()
	_mover_sueltas()
	_poner_agua()
	_mat_derrumbe.set_shader_parameter("alfa", 0.2 + 0.1 * sin(now / 260.0))
	_poner_resaltes()
	_poner_ensayo(delta)
	_poner_nave()
	_poner_alerta(delta)
	_poner_penumbra(delta)
	_poner_vista(delta)
	_carteles.queue_redraw()
	_ambient()


# ---------- el cabeceo ----------

# A qué ángulo está la cámara: siempre el mismo, menos cuando mira a alguien de cerca. Antes
# se levantaba sola cuando las piezas se amontonaban, y en la partida eso se sentía como un
# salto de la vista.
func _cabeceo_meta() -> float:
	if boveda.vista != null:
		return float(boveda.vista.cabeceo)
	if sacudida.visible:
		return sacudida.cabeceo()
	return DE_CERCA if de_cerca != null else PITCH


# Cuánto tapa cada pieza la casilla del cursor (y a quien esté parado ahí): 1 si está
# más cerca de la cámara y su silueta cae encima. Esas piezas se dibujan casi
# transparentes, para ver qué hay detrás sin girar la cámara.
func _velar(lista: Array, f: float) -> void:
	var cur = hl.cursor
	var c0 := Vector3.ZERO
	var c1 := Vector3.ZERO
	var margen: float = cam.zoom * 0.22
	if cur != null:
		var alto := 0.35
		for it in lista:
			if it.u.x == cur[0] and it.u.y == cur[1] and it.v.held == null:
				alto = 1.0
		var base := Vector3(cur[0] + 0.5, surf(cur[0], cur[1]), cur[1] + 0.5)
		if sacudida.visible: base = sacudida.mundo(base.x, 0.0, base.z)
		c0 = project(base.x, base.y, base.z)
		c1 = project(base.x, base.y + alto, base.z)
	for it in lista:
		var v: Dictionary = it.v
		var meta := 0.0
		if cur != null and v.held == null and not (it.u.x == cur[0] and it.u.y == cur[1]):
			var p: Vector3 = it.p
			var alto: float = (v.pieza.alto * TALLA) if v.pieza != null else 1.3
			var b0 := project(p.x, p.y, p.z)
			var b1 := project(p.x, p.y + alto, p.z)
			if sacudida.visible: b1 = project(it.cima.x, it.cima.y, it.cima.z)
			var ancho: float = cam.zoom * 0.4 + margen
			if b0.z < c0.z - 0.2 and absf(b0.x - c0.x) < ancho and b1.y < c0.y + margen and b0.y > c1.y - margen:
				meta = 1.0
		var velo: float = v.get("velo", 0.0)
		velo = meta if reduced else velo + (meta - velo) * (1 - pow(0.72, f))
		v.velo = 0.0 if velo < 0.01 else velo
		it.alpha *= 1.0 - 0.58 * v.velo


# Las figuras a la vista, de la más lejana a la más cercana.
func _visible_units() -> Array:
	var out := []
	for u in s.units:
		var v = views.get(u.id)
		if v == null:
			continue
		var alpha: float = v.alpha
		var caida := 0.0
		var se_nota := alpha > 0 and not ocultos.has(u.team)
		if _vista != null and u.team != "player":                 # detrás de una compuerta cerrada
			var ver := 1.0 if _vista.has(Game.key(roundi(v.x), roundi(v.y))) else 0.0
			v["ver"] = ver if reduced or not v.has("ver") else move_toward(v.ver, ver, _delta / VER_FUNDE * speed)
			alpha *= v.ver
			se_nota = se_nota and v.ver > 0.0
		var esta := 0.0 if a_solas != "" and u.id != a_solas else 1.0     # mirando a otro de cerca, no estorba
		v["esta"] = esta if reduced else move_toward(v.get("esta", 1.0), esta, _delta / 0.22)
		alpha *= v.esta
		se_nota = se_nota and v.esta > 0.0
		if se_nota and v.fall != null:
			var t: float = (now - v.fall.t0) / v.fall.dur
			if t >= 1:
				se_nota = false
			elif t > 0:
				caida = t * t * 9
				alpha *= 1 - t * t * t
		if sacudida.visible and se_nota and not sacudida.a_la_vista(v): se_nota = false
		v.ficha.visible = se_nota and v.fall == null and not v.get("aparte", false)
		v.cuerpo.visible = se_nota and not v.get("aparte", false)
		if not se_nota:
			_ocultar_apoyo(v)
			continue
		var p := Vector3(v.x + 0.5 + v.ox, v.hy - caida, v.y + 0.5 + v.oz)
		var it := {"u": u, "v": v, "p": p, "alpha": alpha}
		if sacudida.visible: sacudida.ubicar(it)
		it["depth"] = (it.p - _eye).dot(_fwd)
		out.append(it)
	out.sort_custom(func(a, b): return a.depth > b.depth)
	return out


# Para una pieza parada en p: la gira sobre su eje (yaw), la vuelca de costado (tilt) y
# la escala. Con (lx, lz) además la inclina, la cabeza hacia ese lado, colgada de un
# punto a la altura ph: así se balancea una pieza que se lleva en la mano.
static func pose(p: Vector3, yaw: float, tilt: float, k: float, lx: float = 0.0, lz: float = 0.0, ph: float = 0.0) -> Transform3D:
	var b := Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, tilt)
	var a := Vector2(lx, lz).length()
	if a > 1e-4:
		b = Basis(Vector3(lz / a, 0, -lx / a), a) * b
		p += Vector3(-ph * sin(a) * lx / a, ph * (1 - cos(a)), -ph * sin(a) * lz / a)
	return Transform3D(b.scaled(Vector3(k, k, k)), p)


# Coloca la ficha y el cuerpo de cada unidad a la vista.
func _luz_de_la_camara() -> Vector3:            # de dónde viene: siempre de arriba y a la izquierda
	var cy: float = cos(cam.yaw)
	var sy: float = sin(cam.yaw)
	var luz := Vector3(-0.5 * cy - 0.48 * sy, 0.72, -0.5 * sy + 0.48 * cy)
	return luz if not sacudida.visible or not sacudida.rolando else Basis(Vector3.BACK, sacudida._rola) * luz


# ¿Se la ve en gris, porque ya no hace nada más en este turno?
func ya_actuo(u: Dictionary) -> bool:
	return actuaron.has(u.id) or (u.acted and u.team == "player" and s.phase == "player")


func _poner_unidades(f: float) -> void:
	var luz: Vector3 = casco.luz() if casco.visible else _luz_de_la_camara()
	for it in _visibles:
		var u: Dictionary = it.u
		var v: Dictionary = it.v
		var p: Vector3 = it.get("plano", it.p)
		var m0: Transform3D = it.get("marco", Transform3D())       # de qué cara es su casilla (ver sacudida.gd)
		var alpha: float = it.alpha
		var down: bool = aturdida(u) and Game.on_map(u)
		v["down"] = down
		var mine: bool = u.team == s.phase
		var destello := 1.0 if now < v.flash else 0.0
		var apagado: float = 0.0 if not ya_actuo(u) else (2.0 if actuaron.has(u.id) else 1.0)      # 2: ver apagar, en comun.gdshaderinc

		if v.get("tumba", 0.0) >= 1.0: apagado = 2.0
		v.ficha.position = Vector3(p.x, v.hy + 0.02 + (v.lift if v.has("montada") else 0.0), p.z)      # sobre la plataforma, el aro sube con ella
		v.ficha.visible = v.ficha.visible and v.get("lomo") == null and not v.has("aire")
		if it.has("marco"): v.ficha.transform = m0 * Transform3D(Basis(), v.ficha.position)
		v.mat_ficha.set_shader_parameter("alfa", alpha * (0.45 if apagado > 1.0 else (0.22 if helada.congelado(u.id) else 1.0)))

		var cuerpo: MeshInstance3D = v.cuerpo
		if v.pieza != null:
			# la pieza mira hacia donde camina o hacia quien ataca (u.dir), y gira sobre su peana
			var d: Array = u.get("dir", [0, 1])
			var meta: float = v.face if v.face != null else atan2(d[0], d[1])
			if v.yaw == null or reduced:
				v.yaw = meta
			else:
				v.yaw += wrapf(meta - v.yaw, -PI, PI) * (1 - pow(0.76, f))
				v.yaw = wrapf(v.yaw, -PI, PI)
			var bob := 0.0
			if v.held != null:
				bob = 0.03 * sin(now / 380.0)
			var tumba: float = v.get("tumba", 0.0)            # en el piso: la misma pieza, acostada (ver motin.gd)
			var t := pose(Vector3(p.x, p.y + v.lift + bob + (0.1 if down else 0.012) + 0.2 * tumba, p.z), v.get("lomo", v.yaw), 0.62 if down else Motin.ACOSTADO * tumba, TALLA, v.lx, v.lz, v.pieza.alto * 0.85)
			if tumba > 0.0:                                     # al volcarse, queda centrada en su casilla
				t.origin += t.basis.y * (-0.42 * v.pieza.alto * tumba)
			t = v.aire if v.has("aire") else m0 * t
			cuerpo.transform = t
			var mat: ShaderMaterial = v.mat_tenue if alpha < 1 else (helada.material_de(u.id) if helada.congelado(u.id) else v.mat)
			if cuerpo.material_override != mat:
				cuerpo.material_override = mat
			mat.set_shader_parameter("luz", t.basis.orthonormalized().transposed() * luz)
			mat.set_shader_parameter("destello", destello)
			mat.set_shader_parameter("apagado", apagado)
			mat.set_shader_parameter("alfa", alpha)
			for m in v.get("adentro", []):
				m.set_shader_parameter("alfa", alpha)
				m.set_shader_parameter("destello", destello)
		else:
			# Una figura: cartel parado sobre su casilla, de frente a la cámara. Se estira en
			# vertical lo que la cámara lo aplasta, así en pantalla conserva su proporción.
			var bob := 0.0
			if not down and mine and not u.acted and v.fall == null and not reduced and floori(now / 420.0 + Relieve.azar(u.x, u.y, 50) * 2) % 2:
				bob = 0.035
			var ancho := -1.0 if u.team == "enemy" else 1.0
			var alto := (0.62 if down else 1.0) / _cos_p
			cuerpo.transform = Transform3D(Basis(Vector3(_side.x * ancho, 0, _side.y * ancho), Vector3(0, alto, 0), Vector3(-_side.y, 0, _side.x)), Vector3(p.x, p.y + v.lift + bob + 0.012, p.z))
			v.mat.set_shader_parameter("destello", destello)
			v.mat.set_shader_parameter("apagado", apagado)
			v.mat.set_shader_parameter("alfa", alpha)
		_poner_apoyo(v, p, alpha if v.fall == null else 0.0, m0)
	capsulas.poner(luz)


func _mover_sueltas() -> void:
	for p in _sueltas:
		var t: float = (now - p.t0) / p.dur
		if t >= 1:
			p.nodo.visible = false
			continue
		var k := maxf(0, t)
		p.nodo.transform = Transform3D(Basis(Vector3.BACK, p.rz * k) * Basis(Vector3.RIGHT, p.rx * k), p.center + Vector3(0, -k * k * 9, 0))
		for m in p.mats:
			m.set_shader_parameter("alfa", 1 - k * k * k)


# ---------- lo apoyado en las casillas ----------

func _poner(capa: MeshInstance3D, b) -> void:
	var m: ArrayMesh = capa.mesh
	m.clear_surfaces()
	if b != null and b.v.size():
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, b.arrays())


func _quad(b, p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, c: Color) -> void:
	if sacudida.visible:
		var m := sacudida.marco((p0.x + p2.x) / 2.0, (p0.z + p2.z) / 2.0)
		p0 = m * p0
		p1 = m * p1
		p2 = m * p2
		p3 = m * p3
	b.quad([p0, p1, p2, p3], [Vector2(_hoja[0], _hoja[1]), Vector2(_hoja[2], _hoja[1]), Vector2(_hoja[2], _hoja[3]), Vector2(_hoja[0], _hoja[3])], c)


func _tri(b, p0: Vector3, p1: Vector3, p2: Vector3, c: Color) -> void:
	if sacudida.visible:
		var m := sacudida.marco((p0.x + p1.x + p2.x) / 3.0, (p0.z + p1.z + p2.z) / 3.0)
		p0 = m * p0
		p1 = m * p1
		p2 = m * p2
	b.tri([p0, p1, p2], [Vector2(_hoja[0], _hoja[1]), Vector2(_hoja[2], _hoja[1]), Vector2(_hoja[2], _hoja[3])], c)


# polígono apoyado sobre una casilla; pts en coordenadas de la casilla (0 a 1)
func _lay(b, x: int, y: int, pts: Array, lift: float, c: Color) -> void:
	var p := []
	var flota: bool = casco.visible and x >= 0 and y >= 0 and x < s.w and y < s.h and casco.alto_en(x, y) != INF      # en el vacío, a los pies de quien flota
	for q in pts:
		p.append(Vector3(x + q[0], (casco.alto_en(x, y) if flota else surf(x, y, clampf(q[0], 0, 1), clampf(q[1], 0, 1))) + lift, y + q[1]))
	if p.size() == 4:
		_quad(b, p[0], p[1], p[2], p[3], c)
	else:
		for i in range(1, p.size() - 1):
			_tri(b, p[0], p[i], p[i + 1], c)


func _rect(b, x: int, y: int, x0: float, y0: float, x1: float, y1: float, lift: float, c: Color) -> void:
	_lay(b, x, y, [[x0, y0], [x1, y0], [x1, y1], [x0, y1]], lift, c)


func _poner_agua() -> void:
	var prog := 1.0
	if _flood != null:
		prog = minf(1, (now - _flood.t0) / _flood.dur)
	if s.flood.turns <= 0 or prog <= 0:
		if _agua_puesta:
			_poner(_capa_agua, null)
			_agua_puesta = false
		return
	var b := Terreno.Buf.new()
	var rows: int = s.h - view_fallen
	var fl: Dictionary = s.flood
	var y0: int = fl.deep.y0
	var y1: int = fl.shallow.y1
	for y in range(y0, mini(y1, rows - 1) + 1):
		if float(y - y0) / (y1 - y0 + 1) > prog:
			break
		for x in int(s.w):
			var d: int = Game.water_at(s, x, y)
			if d == 0:
				continue
			var lift := 0.1 if d == 2 else 0.05
			_rect(b, x, y, 0, 0, 1, 1, lift, Color(0.22, 0.56, 0.76, 0.66) if d == 2 else Color(0.32, 0.66, 0.84, 0.4))
			for i in 3:                                        # pliegues de luz que corren con el agua
				var off := fposmod(now / (700.0 if d == 2 else 1400.0) + Relieve.azar(x, y, 40 + i), 1.0)
				var sx := 0.1 + i * 0.3 + Relieve.azar(x, y, 43 + i) * 0.08
				_lay(b, x, y, [[sx, off], [sx + 0.2, off], [sx + 0.16, minf(1, off + 0.07)], [sx + 0.04, minf(1, off + 0.07)]], lift + 0.006, Color(0.86, 0.95, 0.99, 0.7 if d == 2 else 0.45))
	# chorros de los aliviaderos: una lámina que cae de la boca a la calle
	for sp in spouts():
		var x: int = sp[0]
		var y: int = sp[1]
		var dir: int = sp[2]
		var top: float = Data.height_of("o") + 0.2
		var mx := x + 0.5 + dir * 0.63
		for i in 4:
			var ka := i / 4.0
			var kb := (i + 1) / 4.0
			var ax := mx + dir * (0.05 + 0.42 * ka * ka)
			var ay := top - (top - 0.1) * ka
			var bx := mx + dir * (0.05 + 0.42 * kb * kb)
			var by := top - (top - 0.1) * kb
			var w := 0.15 + i * 0.03
			var wb := 0.15 + (i + 1) * 0.03
			_quad(b, Vector3(ax, ay, y + 0.5 - w), Vector3(ax, ay, y + 0.5 + w), Vector3(bx, by, y + 0.5 + wb), Vector3(bx, by, y + 0.5 - wb), Color(0.78, 0.92, 0.98, 0.86) if i % 2 else Color(0.9, 0.97, 1, 0.9))
		var fx := mx + dir * 0.47
		var r := 0.24 + 0.03 * sin(now / 90.0)
		var foam := []
		for i in 6:
			foam.append(Vector3(fx + cos(i * 1.047) * r, 0.13, y + 0.5 + sin(i * 1.047) * r))
		_abanico(b, foam, Color(1, 1, 1, 0.8))
	_poner(_capa_agua, b)
	_agua_puesta = true


func _claves(lista) -> Array:
	return lista.keys() if lista is Dictionary else lista


# Los resaltados solo se rearman cuando cambian (o cuando titilan los blancos).
func _poner_resaltes() -> void:
	var fase := floori(now / 180.0) % 3 if hl.targets != null else 0
	var firma := [fase, boveda.vista == null, -1 if hl.cursor == null else hl.cursor[0], -1 if hl.cursor == null else hl.cursor[1], str(hl.get("tinte"))]
	for k in ["danger", "attack", "move", "heal", "path", "targets", "puertas", "tiro", "onda"]:
		var val = hl[k]
		firma.append(val)
		firma.append(-1 if val == null else val.size())
	var igual := not _hl_sucio and firma.size() == _hl_firma.size()
	if igual:
		for i in firma.size():
			var a = firma[i]
			var c = _hl_firma[i]
			if typeof(a) != typeof(c):
				igual = false
			elif a is Dictionary or a is Array:
				igual = is_same(a, c)
			else:
				igual = a == c
			if not igual:
				break
	if igual:
		return
	_hl_firma = firma
	_hl_sucio = false

	var b := Terreno.Buf.new()
	_rellenar(b, hl.danger, Color(0.89, 0.29, 0.2, 0.2), Color(0.89, 0.29, 0.2, 0.34))
	_rellenar(b, hl.attack, Color(0.91, 0.31, 0.24, 0.36), Color(1, 0.7, 0.62, 0.62))
	_rellenar(b, hl.move, Color(0.27, 0.5, 0.98, 0.36), Color(0.72, 0.84, 1, 0.66))
	_rellenar(b, hl.heal, Color(0.35, 0.8, 0.51, 0.36), Color(0.74, 0.97, 0.8, 0.66))
	if sacudida.visible and hl.move != null:                # de las que alcanza, las que sostienen cuando la nave gira
		_rellenar(b, sacudida.sostienen(hl.move), Color(1.0, 0.72, 0.16, 0.5), Color(1, 0.88, 0.5, 0.95))

	# lo que muestra la consola: cada compuerta, abierta o cerrada, se vea o no
	if hl.puertas != null:
		for d in hl.puertas:
			if int(d[1]) >= filas():
				continue
			var tono := Color(0.3, 0.86, 0.72) if d[2] else Color(0.95, 0.68, 0.22)
			_rect(b, d[0], d[1], 0.06, 0.06, 0.94, 0.94, 0.016, Color(tono, 0.2 if d[2] else 0.42))
			for r in [[0.06, 0.06, 0.94, 0.12], [0.06, 0.88, 0.94, 0.94], [0.06, 0.12, 0.12, 0.88], [0.88, 0.12, 0.94, 0.88]]:
				_rect(b, d[0], d[1], r[0], r[1], r[2], r[3], 0.02, Color(tono, 0.85))

	if hl.onda != null:                                     # lo que alcanza una carga: el centro, más fuerte
		_rellenar(b, hl.onda.tiles, Color(1.0, 0.46, 0.12, 0.42), Color(1, 0.72, 0.36, 0.8))
		_casilla_llena(b, hl.onda.x, hl.onda.y, Color("ff6a1a"), 1)
	if hl.path != null and hl.path.size() > 1:
		var c := Color(1, 0.96, 0.78, 0.96)
		var w := 0.07
		for i in range(1, hl.path.size()):
			var p0: Array = hl.path[i - 1]
			var p1: Array = hl.path[i]
			var dx: int = p1[0] - p0[0]
			var dy: int = p1[1] - p0[1]
			if sacudida.visible and absi(dy) > 1:            # dobla un rincón: hasta el borde de una cara, y desde el de la otra
				dx = -1 if int(p0[0]) % 8 == 0 else 1
				dy = 0
			# media tira en cada casilla, cada una a su altura
			for tramo in [[p0[0], p0[1], 0.0, 0.5], [p1[0], p1[1], -0.5, 0.0]]:
				var ax: float = 0.5 + dx * tramo[2]
				var ay: float = 0.5 + dy * tramo[2]
				var bx: float = 0.5 + dx * tramo[3]
				var by: float = 0.5 + dy * tramo[3]
				_rect(b, tramo[0], tramo[1], minf(ax, bx) - w, minf(ay, by) - w, maxf(ax, bx) + w, maxf(ay, by) + w, 0.024, c)
		var fin: Array = hl.path[-1]
		_lay(b, fin[0], fin[1], [[0.5, 0.3], [0.7, 0.5], [0.5, 0.7], [0.3, 0.5]], 0.027, c)
	if hl.targets != null:
		for t in hl.targets:
			if hl.get("tinte") != null:                         # un compañero: la casilla entera, de su color
				_casilla_llena(b, t[0], t[1], hl.tinte, fase)
				continue
			_esquinas(b, t[0], t[1], 0.05 + 0.03 * fase, Color(1, 0.95, 0.76, 1))
	for tiro in _tiros():
		_flecha_del_tiro(b, tiro)
	if hl.cursor != null and boveda.vista == null:          # mirando la bóveda entera no hay casilla que marcar
		_esquinas(b, hl.cursor[0], hl.cursor[1], 0.035, Color(1.0, 0.93, 0.72, 1))
	_mat_resaltes.shader = SH_ENCIMA if hl.puertas != null else SH_SOBRE      # lo que muestra la consola se ve aunque lo tape un muro
	_poner(_capa_resaltes, b)


func _rellenar(b, lista, c: Color, borde: Color) -> void:
	if lista == null:
		return
	var rows := filas()
	for k in _claves(lista):
		var x := Game.key_x(k)
		var y := Game.key_y(k)
		if y >= rows:
			continue
		_rect(b, x, y, 0.04, 0.04, 0.96, 0.96, 0.016, c)
		_rect(b, x, y, 0.04, 0.04, 0.96, 0.09, 0.019, borde)
		_rect(b, x, y, 0.04, 0.91, 0.96, 0.96, 0.019, borde)
		_rect(b, x, y, 0.04, 0.09, 0.09, 0.91, 0.019, borde)
		_rect(b, x, y, 0.91, 0.09, 0.96, 0.91, 0.019, borde)


# La casilla entera, pintada y con un marco grueso que late: a quién le llega lo que se está
# por hacer (ver TINTES en main.gd).
func _casilla_llena(b, x: int, y: int, c: Color, fase: int) -> void:
	if x < 0 or y < 0 or x >= s.w or y >= filas():
		return
	_rect(b, x, y, 0.0, 0.0, 1.0, 1.0, 0.018, Color(c, [0.62, 0.74, 0.86][fase]))
	var w := 0.1
	var borde := Color(c.lerp(Color.WHITE, 0.3), 1.0)
	for r in [[0.0, 0.0, 1.0, w], [0.0, 1.0 - w, 1.0, 1.0], [0.0, w, w, 1.0 - w], [1.0 - w, w, 1.0, 1.0 - w]]:
		_rect(b, x, y, r[0], r[1], r[2], r[3], 0.022, borde)


# Lo que va a cambiar de lugar con lo que se está por hacer: a quien trae el gancho (hl.tiro) o a los
# que empuja una carga (hl.onda.tiros).
func _tiros() -> Array:
	return ([] if hl.tiro == null else [hl.tiro]) + ([] if hl.onda == null else hl.onda.tiros)


# Uno de ellos ({ id, de, a, hoyo, alza }): una flecha desde donde está hasta donde va a parar, y esa casilla enmarcada; en rojo si se cae por un hueco. Va a la altura del piso
# de donde sale, porque en el medio puede no haber piso.
const TIRO := Color("ffa040")

func _flecha_del_tiro(b, tiro: Dictionary) -> void:
	var c := TIRO if not tiro.hoyo else Color("ff5a3c")
	var alto: float = surf(tiro.de[0], tiro.de[1]) + 0.045
	var de := Vector3(tiro.de[0] + 0.5, alto, tiro.de[1] + 0.5)
	var a := Vector3(tiro.a[0] + 0.5, alto if tiro.hoyo else surf(tiro.a[0], tiro.a[1]) + 0.045, tiro.a[1] + 0.5)
	var va := Vector3(a.x - de.x, 0, a.z - de.z).normalized()
	var al := Vector3(-va.z, 0, va.x)
	var x: float = tiro.a[0]
	var z: float = tiro.a[1]
	var cuadro := func(x0: float, z0: float, x1: float, z1: float, sube: float, col: Color) -> void:
		var y: float = a.y + sube
		_quad(b, Vector3(x + x0, y, z + z0), Vector3(x + x1, y, z + z0), Vector3(x + x1, y, z + z1), Vector3(x + x0, y, z + z1), col)
	cuadro.call(0.04, 0.04, 0.96, 0.96, -0.02, Color(c, 0.3))
	for r in [[0.04, 0.04, 0.96, 0.11], [0.04, 0.89, 0.96, 0.96], [0.04, 0.11, 0.11, 0.89], [0.89, 0.11, 0.96, 0.89]]:
		cuadro.call(r[0], r[1], r[2], r[3], -0.015, c)
	var nace := de + va * 0.36
	var cuello := a - va * 0.62
	var punta := a - va * 0.3
	for capa in [[Color(0.05, 0.04, 0.03, 0.75), 0.03, 0.0], [Color(c.lerp(Color.WHITE, 0.25), 1.0), 0.0, 0.006]]:
		var g: float = capa[1]
		var sube := Vector3(0, capa[2], 0)
		var w := al * (0.075 + g)
		var p0 := nace - va * g + sube
		var p1 := cuello + sube
		if (p1 - p0).dot(va) > 0.0:
			_quad(b, p0 - w, p1 - w, p1 + w, p0 + w, capa[0])
		_tri(b, cuello - va * g - al * (0.21 + g * 1.7) + sube, punta + va * g * 1.6 + sube, cuello - va * g + al * (0.21 + g * 1.7) + sube, capa[0])


# La misma pieza, tenue, haciendo el recorrido una y otra vez mientras se decide.
var _ensayos := {}                                          # id -> { nodo, de: el tiro que se está mostrando }
var _ensayo_t := 0.0

func _poner_ensayo(delta: float) -> void:
	var van := {}
	for tiro in _tiros():
		var v = views.get(tiro.id)
		if v != null and v.pieza != null and v.cuerpo.visible:
			van[tiro.id] = tiro
	for id in _ensayos.keys():
		if not van.has(id) or not is_same(_ensayos[id].de, van[id]):
			_ensayos[id].nodo.queue_free()
			_ensayos.erase(id)
			_ensayo_t = 0.0
	if van.is_empty():
		return
	_ensayo_t = fmod(_ensayo_t + delta, 2.6)
	var q := _smooth(clampf((_ensayo_t - 0.15) / 0.75, 0.0, 1.0)) if not reduced else 1.0
	for id in van:
		var tiro: Dictionary = van[id]
		var v: Dictionary = views[id]
		if not _ensayos.has(id):
			var n := MeshInstance3D.new()
			n.mesh = v.cuerpo.mesh
			n.material_override = _material(SH_PIEZA_TENUE, v.pieza.tex, 4)
			n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(n)
			_ensayos[id] = {"nodo": n, "de": tiro}
		var alfa := 0.62 * (1.0 if reduced else minf(clampf(_ensayo_t / 0.3, 0.0, 1.0), clampf((2.6 - _ensayo_t) / 0.3, 0.0, 1.0)))
		var h0: float = stand(tiro.de[0], tiro.de[1])
		var h1: float = h0 if tiro.hoyo else stand(tiro.a[0], tiro.a[1])
		var p := Vector3(lerpf(tiro.de[0], tiro.a[0], q) + 0.5, lerpf(h0, h1, q) + (0.22 * sin(PI * q) if tiro.alza else 0.0) + 0.012, lerpf(tiro.de[1], tiro.a[1], q) + 0.5)
		if tiro.hoyo:                                          # llega al hueco, y se va
			var cae := clampf((_ensayo_t - 0.9) / 0.6, 0.0, 1.0) if not reduced else 0.0
			p.y -= 2.0 * cae * cae
			alfa *= 1.0 - cae
		var tr := pose(p, v.yaw if v.yaw != null else 0.0, 0.0, TALLA)
		if sacudida.visible: tr = sacudida.marco(tiro.de[0] + 0.5, tiro.de[1] + 0.5) * tr
		_ensayos[id].nodo.transform = tr
		var mat: ShaderMaterial = _ensayos[id].nodo.material_override
		mat.set_shader_parameter("luz", tr.basis.orthonormalized().transposed() * _luz_de_la_camara())
		mat.set_shader_parameter("alfa", alfa)


# Cuatro esquineros finos alrededor de una casilla: el cursor y los blancos. Una línea
# clara con un filo oscuro apenas más ancho, para que se lea sobre cualquier piso.
func _esquinas(b, x: int, y: int, inset: float, c: Color) -> void:
	if x < 0 or y < 0 or x >= s.w or y >= filas():
		return
	var l := 0.25
	var w := 0.032
	var dark := Color(0.05, 0.07, 0.13, 0.7)
	var a := inset
	var z := 1 - inset
	for e in [[a, a, 1, 1], [z, a, -1, 1], [a, z, 1, -1], [z, z, -1, -1]]:
		var cx: float = e[0]
		var cy: float = e[1]
		var sx: float = e[2]
		var sy: float = e[3]
		for capa in [[dark, 0.011, 0.03], [c, 0.0, 0.034]]:
			var g: float = capa[1]
			var xa := minf(cx - sx * g, cx + sx * (l + g))
			var xb := maxf(cx - sx * g, cx + sx * (l + g))
			var ya := minf(cy - sy * g, cy + sy * (w + g))
			var yb := maxf(cy - sy * g, cy + sy * (w + g))
			var xc := minf(cx - sx * g, cx + sx * (w + g))
			var xd := maxf(cx - sx * g, cx + sx * (w + g))
			var yc := minf(cy - sy * g, cy + sy * (l + g))
			var yd := maxf(cy - sy * g, cy + sy * (l + g))
			_rect(b, x, y, xa, ya, xb, yb, capa[2], capa[0])
			_rect(b, x, y, xc, yc, xd, yd, capa[2], capa[0])


# ---------- carteles 2D ----------

# Un triángulo o un cuadrilátero, de un color o de uno por punta. Lo que se dibuja en cada
# cuadro va con esto, con rectángulos, líneas o letras: un polígono de los otros le cuesta a la
# placa una malla nueva cada vez (ver sellos.gd).
static func _plano(g: CanvasItem, pts, colores: Array) -> void:
	g.draw_primitive(PackedVector2Array(pts), PackedColorArray(colores), PackedVector2Array())


# El icono del arma de una pieza, sobre su chapita del color del bando; r es medio lado.
static func _pintar_icono(g: CanvasItem, c: Vector2, icono: String, tinta: Color, r: float) -> void:
	Arma.chapa(g, c, r + 1.5, Color(0.063, 0.075, 0.133, 0.82))
	Arma.chapa(g, c, r, Color(tinta.r * 0.34, tinta.g * 0.34, tinta.b * 0.34, 0.9))
	Arma.dibujar(g, icono, c, r * 0.68, tinta.lerp(Color.WHITE, 0.72))


# Lo que lleva encima, además del arma: la tarjeta del capitán.
static func _pintar_tarjeta(g: CanvasItem, c: Vector2, icono: String, r: float) -> void:
	Arma.chapa(g, c, r + 1.5, Color(0.063, 0.075, 0.133, 0.82))
	Arma.chapa(g, c, r, Color("e9b64a"))
	IconoMenu.dibujar(g, icono, c, r * 0.72, Color(0.13, 0.09, 0.03))


static func _pintar_charla(g: CanvasItem, c: Vector2, puede: bool) -> void:
	Arma.chapa(g, c, 23.0, Color(0.03, 0.05, 0.1, 0.9))
	Arma.chapa(g, c, 21.0, Color("58c4ff") if puede else Color(0.33, 0.37, 0.45, 1.0))
	IconoMenu.dibujar(g, "charla", c, 21.0 * 0.56, Color(0.02, 0.06, 0.12) if puede else Color(0.86, 0.89, 0.95))


func _dibujar_carteles() -> void:
	var g := _carteles
	Sellos.limpiar(_estampas)
	globos = {}
	var soplo := _racha_k()
	if soplo > 0.0:                                           # la racha: el aire se enfría y se lleva la luz hacia los bordes
		g.draw_rect(Rect2(Vector2.ZERO, _css), Color(0.78, 0.92, 1.0, 0.11 * soplo))
		var borde := _css.y * 0.2
		var claro := Color(0.86, 0.96, 1.0, 0.0)
		var lleno := Color(0.86, 0.96, 1.0, 0.2 * soplo)
		_plano(g, [Vector2(0, 0), Vector2(_css.x, 0), Vector2(_css.x, borde), Vector2(0, borde)], [lleno, lleno, claro, claro])
		_plano(g, [Vector2(0, _css.y - borde), Vector2(_css.x, _css.y - borde), Vector2(_css.x, _css.y), Vector2(0, _css.y)], [claro, claro, lleno, lleno])
	huerta.dibujar(g)
	tunel.dibujar(g)
	var en_paz := str(s.get("parte", "")) == "boveda"          # en la bóveda no se pelea: ni armas ni barras sobre las piezas
	for it in ([] if en_paz else _visibles):
		var u: Dictionary = it.u
		var v: Dictionary = it.v
		if v.fall != null or it.alpha < 0.5 or plain or v.get("aparte", false) or v.has("sube"):           # el perforador mayor lleva su barra en la interfaz; plain: sin carteles (pantalla de título)
			continue
		var p: Vector3 = it.p
		var q := project(p.x, p.y + v.lift, p.z)
		if sacudida.visible:
			if sacudida.tapada(it.cima): continue
			q = sacudida.medio(it)
		if q.z <= 0:
			continue
		var ppu := _focal / q.z
		if v.get("tumba", 0.0) > 0.0:
			motin.dibujar_caido(g, u, v, q, ppu)
			continue
		var top: float
		if v.pieza != null:
			top = project(p.x, p.y + v.lift + v.pieza.alto * (0.8 if aturdida(u) else 1.0), p.z).y - 0.2 * ppu
			if sacudida.visible: top = sacudida.tope(it) - 0.2 * ppu
		else:
			top = q.y - frame(u).h * (0.62 if aturdida(u) else 1.0) * ppu
		# barra de vida: una tirita de papel sobre la cabeza. Solo la lleva quien está herido,
		# quien está bajo el cursor y a quien se puede elegir como blanco: con todos sanos el
		# tablero queda limpio, y en un amontonamiento no se pisan las barras. Al lado va el
		# símbolo del arma, que sí está siempre: las piezas no la llevan tallada.
		var bw := maxf(18, 0.56 * ppu)
		var bh := maxf(4, roundf(0.085 * ppu))
		var bx := q.x - bw / 2
		var by := top - bh - 3
		var r := maxf(0, float(v.hp) / u.maxhp)
		var aca := [int(u.x), int(u.y)]
		# una cápsula en deshielo lleva la suya siempre: es lo que hay que cuidar
		var xp = v.get("xp")                                 # está sumando experiencia: su barra va encima de la de vida
		var golpe = null if hl.onda == null else hl.onda.golpes.get(u.id)      # lo que le va a hacer la carga que se está por lanzar
		var con_barra: bool = not u.has("robot") and (xp != null or golpe != null or v.hp < u.maxhp or bars_always or u.has("cosa") or (hl.cursor != null and hl.cursor == aca) or (hl.targets != null and hl.targets.has(aca)))
		var icono: String = Arma.de(Game.weapon_of(u))
		var hielo: bool = helada.congelado(u.id)
		if u.id != con_ficha and (icono != "" or hielo):
			var ir := clampf(0.15 * ppu, 6.5, 11.0)             # medio lado de la chapita
			if con_barra:
				bx -= ir + 1.5                                     # la barra le hace lugar
			var encima := motin.lleva(str(u.id))
			var paso := ir * 2.0 + 3.5
			var ic := Vector2(bx + bw + ir + 3.5, by + bh / 2) if con_barra else Vector2(q.x - encima.size() * paso / 2.0, by + bh / 2 - ir * 0.3)
			var base := 7.5 if ir < 9.0 else 11.0                  # pintado en dos tamaños: de lejos, con el trazo más grueso
			if hielo:                                              # congelado: en vez del arma, el hielo que le queda
				helada.dibujar_hielo(u.id, ic, ir * 1.12, it.alpha)
			else: sellos.estampar(_estampas, "%s|%s|%s" % [icono, u.team, base], ic, ir / base, it.alpha, base + 1.5, _pintar_icono.bind(icono, TEAM_CSS[u.team], base))
			for i in encima.size():
				sellos.estampar(_estampas, "encima|%s|%s" % [encima[i], base], ic + Vector2(paso * (i + 1), 0), ir / base, it.alpha, base + 1.5, _pintar_tarjeta.bind(encima[i], base))
		if u.id != con_ficha and con_barra:
			g.draw_rect(Rect2(bx - 1.5, by - 1.5, bw + 3, bh + 3), Color(0.063, 0.075, 0.133, 0.88))
			g.draw_rect(Rect2(bx, by, bw, bh), Color("3b3f52"))
			if r > 0:
				g.draw_rect(Rect2(bx, by, maxf(1.5, bw * r), bh), Color("7ed492") if r > 0.5 else (Color("ecc65a") if r > 0.25 else Color("e8604f")))
			_plano(g, [Vector2(bx - 1.5, by - 1.5), Vector2(bx - 1.5 - bh * 0.9, by + bh / 2), Vector2(bx - 1.5, by + bh + 1.5)], [TEAM_CSS[u.team]])
			if golpe != null:                                      # el pedazo que se va, y cuánto es
				var cae: bool = golpe.queda <= 0 or (golpe.va != null and golpe.va.hoyo)
				var de: float = 0.0 if cae else float(golpe.queda) / u.maxhp
				g.draw_rect(Rect2(bx + bw * de, by, bw * maxf(0.0, r - de), bh), Color(1.0, 0.55, 0.28, 0.72 + 0.28 * sin(now / 150.0)))
				var letra2 := int(clampf(0.26 * ppu, 12, 17))
				var dicho := "cae" if golpe.va != null and golpe.va.hoyo else ("−%d" % int(golpe.dmg))
				var sitio := Vector2(bx + bw / 2 - 60, by - bh * 0.5 - 4)
				g.draw_string_outline(_fuente, sitio, dicho, HORIZONTAL_ALIGNMENT_CENTER, 120, letra2, 5, Color(0.063, 0.075, 0.133, 0.92))
				g.draw_string(_fuente, sitio, dicho, HORIZONTAL_ALIGNMENT_CENTER, 120, letra2, Color("ff9a7a") if cae else Color("ffd9a8"))
		if sacudida.visible and v.get("aire") == null:         # lo que le va a hacer el próximo giro
			sacudida.dibujar_caida(g, str(u.id), Vector2(q.x, by - (bh + 9.0 if con_barra else 15.0)), ppu, _fuente)
		if xp != null and u.id != con_ficha:                   # del mismo tamaño que la de vida, y se llena ahí mismo
			var ey := by - bh - 4.5
			var af: float = xp.alfa
			g.draw_rect(Rect2(bx - 1.5, ey - 1.5, bw + 3, bh + 3), Color(0.063, 0.075, 0.133, 0.88 * af))
			g.draw_rect(Rect2(bx, ey, bw, bh), Color(0.16, 0.19, 0.27, af))
			var lleno: float = clampf(xp.v / 100.0, 0.0, 1.0)
			if lleno > 0:
				g.draw_rect(Rect2(bx, ey, maxf(1.5, bw * lleno), bh), Color("7ea6f0").lerp(Color("ffe9a8"), xp.oro) * Color(1, 1, 1, af))
			if xp.oro > 0:
				g.draw_rect(Rect2(bx - 2.5, ey - 2.5, bw + 5, bh + 5), Color(1.0, 0.93, 0.7, 0.8 * xp.oro * af), false, 1.5)
			var letra := int(clampf(0.2 * ppu, 10, 13))
			var rot := Vector2(bx + bw + 5, ey + bh / 2 + letra * 0.36)
			g.draw_string_outline(_fuente, rot, xp.texto, HORIZONTAL_ALIGNMENT_LEFT, -1, letra, 4, Color(0.063, 0.075, 0.133, 0.9 * af))
			g.draw_string(_fuente, rot, xp.texto, HORIZONTAL_ALIGNMENT_LEFT, -1, letra, Color(0.78, 0.86, 1.0, af))
		if habla.has(str(u.id)) and habla_a_la_vista:                               # quien está elegido tiene algo que conversar con ella
			var puede: bool = habla[str(u.id)]
			var hr := clampf(0.27 * ppu, 13.0, 21.0)
			var hy := by - hr - 9.0
			if tapa.grow(hr + 4.0).has_point(Vector2(q.x, hy)):        # quedaría atrás de la mini ficha: baja hasta la pieza o, si toda ella está tapada, sube
				hy = tapa.end.y + hr + 7.0 if tapa.end.y + hr < q.y else tapa.position.y - hr - 7.0
			var hc := Vector2(q.x, hy - (2.5 * sin(now / 260.0) if puede else 0.0))
			globos[str(u.id)] = Rect2(hc - Vector2(hr, hr), Vector2(hr, hr) * 2.0)
			sellos.estampar(_estampas, "charla|%s" % puede, hc, hr / 21.0, 1.0, 23.0, _pintar_charla.bind(puede))
		if aturdida(u) and Game.on_map(u):                     # aturdido: estrellitas de papel
			for i in 3:
				var a := now / 260.0 + (i * TAU) / 3
				var sx := q.x + cos(a) * 0.24 * ppu
				var sy := by - 0.12 * ppu + sin(a) * 0.07 * ppu
				var k := 0.055 * ppu
				_plano(g, [Vector2(sx, sy - k), Vector2(sx + k, sy), Vector2(sx, sy + k), Vector2(sx - k, sy)], [Color("ffe07a")])

	var vivos := []
	for f in _fx:
		var t: float = (now - f.t0) / f.dur
		if t >= 1:
			continue
		vivos.append(f)
		if t < 0:
			continue
		var el: float = now - f.t0
		if f.type == "num":
			var q := project(f.x, f.y, f.z)
			if q.z <= 0:
				continue
			var size := int(clampf(0.38 * (_focal / q.z), 14, 26))
			var alfa := 1.0 if t < 0.7 else 1 - (t - 0.7) / 0.3
			var pos := Vector2(q.x - 100, q.y - 10 - 24 * _ease(t))
			g.draw_string_outline(_fuente, pos, f.text, HORIZONTAL_ALIGNMENT_CENTER, 200, size, 5, Color(0.063, 0.075, 0.133, 0.92 * alfa))
			g.draw_string(_fuente, pos, f.text, HORIZONTAL_ALIGNMENT_CENTER, 200, size, Color(f.color.r, f.color.g, f.color.b, alfa))
		elif f.type == "estela":                               # una hebra de aire que corre hacia una abertura
			var e := t * t
			var a3: Vector3 = f.de.lerp(f.a, e)
			var b3: Vector3 = f.de.lerp(f.a, maxf(0.0, e - f.largo))
			var qa := project(a3.x, a3.y, a3.z)
			var qb := project(b3.x, b3.y, b3.z)
			if qa.z <= 0 or qb.z <= 0:
				continue
			var alfa: float = f.alfa * sin(PI * minf(1.0, t * 1.15))
			var grueso: float = f.ancho * _focal / qa.z
			var pa := Vector2(qa.x, qa.y)
			var pb := Vector2(qb.x, qb.y)
			g.draw_line(pb, pa, Color(f.color.r, f.color.g, f.color.b, alfa * 0.3), maxf(1.0, grueso * 3.0), true)
			g.draw_line(pb, pa, Color(f.color.r, f.color.g, f.color.b, alfa), maxf(1.0, grueso), true)
			if grueso > 1.6:                                      # la punta, más viva
				g.draw_line(pb.lerp(pa, 0.6), pa, Color(1, 1, 1, alfa), maxf(1.0, grueso * 0.55), true)
		elif f.type == "lanza":                                # una estocada: llega de golpe y se apaga
			var punta: Vector3 = f.de.lerp(f.a, minf(1.0, t / 0.18))
			var qa := project(punta.x, punta.y, punta.z)
			var qb := project(f.de.x, f.de.y, f.de.z)
			if qa.z <= 0 or qb.z <= 0:
				continue
			var pa := Vector2(qa.x, qa.y)
			var pb := Vector2(qb.x, qb.y)
			var alfa: float = 1.0 - smoothstep(0.35, 1.0, t)
			var costado := (pa - pb).orthogonal().normalized()
			for capa in [[0.13, 0.28], [0.05, 0.95]]:             # el halo y el filo: ancho en el medio, fino en las puntas
				var g2: float = capa[0] * (1.0 - 0.5 * t) * _focal / qa.z
				var medio := pb.lerp(pa, 0.62)
				if (pa - pb).length() > 2.0 and g2 > 0.2:
					_plano(g, [pb, medio + costado * g2, pa, medio - costado * g2], [Color(f.color.r, f.color.g, f.color.b, capa[1] * alfa)])
		elif f.type == "trozo":                                # algo suelto que el aire se lleva dando tumbos
			var e := t * t
			var p3: Vector3 = f.de.lerp(f.a, e)
			p3.y += f.salto * sin(PI * e)
			var q := project(p3.x, p3.y, p3.z)
			if q.z <= 0:
				continue
			var lado: float = f.size * _focal / q.z
			var giro: float = f.spin + el * 0.012
			var pts := PackedVector2Array()
			for i in 4:
				var ang := giro + i * PI / 2
				pts.append(Vector2(q.x + cos(ang) * lado, q.y + sin(ang) * lado * (0.35 + 0.65 * absf(sin(giro * 0.7)))))
			_plano(g, pts, [Color(f.color.r, f.color.g, f.color.b, minf(1.0, t * 6.0) * (1.0 - e * e))])
		elif f.type == "anillo":                               # el aire que se cierra sobre una abertura
			var e := 1.0 - (1.0 - t) * (1.0 - t)
			var r: float = lerpf(f.r0, f.r1, e)
			var c3: Vector3 = f.c + f.hacia * lerpf(0.9, 0.0, e)
			var pts := PackedVector2Array()
			var bien := true
			for i in 25:
				var ang := TAU * i / 24.0
				var w: Vector3 = c3 + f.lado * (cos(ang) * r) + Vector3.UP * (sin(ang) * r * 0.8)
				var q := project(w.x, w.y, w.z)
				if q.z <= 0:
					bien = false
					break
				pts.append(Vector2(q.x, q.y))
			if bien:
				var alfa: float = f.alfa * sin(PI * t)
				g.draw_polyline(pts, Color(0.9, 0.98, 1.0, alfa * 0.35), maxf(2.0, 0.09 * ppu_de(c3)), true)
				g.draw_polyline(pts, Color(0.9, 0.98, 1.0, alfa), maxf(1.0, 0.03 * ppu_de(c3)), true)
		else:
			var wy: float = f.y + f.vy * el - (0.000004 * el * el if f.type == "dot" and not f.has("g") else 0.0)
			var q := project(f.x + f.vx * el, wy, f.z + f.vz * el)
			if q.z <= 0:
				continue
			var ppu := _focal / q.z
			var size: float = (f.size * (1 + t * 1.6) if f.type == "puff" else f.size) * ppu
			var alfa := 0.62 * (1 - t) if f.type == "puff" else 1 - t
			var a: float = f.spin + t * 2
			var pts := PackedVector2Array()
			for i in 4:
				var ang := a + i * PI / 2
				pts.append(Vector2(q.x + cos(ang) * size, q.y + sin(ang) * size * 0.8))
			g.draw_colored_polygon(pts, Color(f.color.r, f.color.g, f.color.b, alfa))
	_fx = vivos


# vapor de las chimeneas; en la nave, el aire que se escapa por las aberturas
func _ambient() -> void:
	var soplo := _racha_k()
	if _en_nave and s.get("kind") in ["brecha", "tunel"] and not reduced and not plain and now - _last_wisp > (24.0 if soplo > 0.0 else 300.0):
		_last_wisp = now
		var abiertas: Array = Game.open_breaches(s)
		if not abiertas.is_empty():
			if soplo > 0.0:                                       # la racha: toda la sala corre hacia las aberturas
				for i in int(2 + 5 * soplo):
					_rafaga(abiertas)
				if randf() < 0.55 * soplo:
					_trozo(abiertas)
				if now - _last_anillo > 230.0:
					_last_anillo = now
					for b in abiertas:
						_anillo(b)
			else:
				_estela(abiertas[randi() % abiertas.size()], false)
	if reduced or _props.is_empty() or now - _last_puff < 420:
		return
	_last_puff = now
	var c: Array = _props[randi() % _props.size()]
	if c[2] == "chimenea" and c[1] < H.rows:
		puff(c[0] + 0.5, H.at(int(c[0]), int(c[1])) + 0.86, c[1] + 0.5, 2, 0.1)


# ---------- la nave: anclajes, aberturas, racha y enjambre ----------

# Hacia dónde queda la sala desde una abertura, y la altura del piso de ese lado.
func _boca(b: Dictionary) -> Dictionary:
	if casco.visible:                                       # las grietas del casco están en el piso
		return {"dx": 0, "dy": 0, "piso": -0.4}
	for d in [[0, 1], [1, 0], [-1, 0], [0, -1]]:
		var x: int = b.x + d[0]
		var y: int = b.y + d[1]
		if Game.walkable(s, x, y):
			return {"dx": d[0], "dy": d[1], "piso": stand(x, y)}
	return {"dx": 0, "dy": 1, "piso": 0.0}


# Una hebra de aire: sale de algún punto de la sala y se mete por la abertura b.
func _estela(b: Dictionary, fuerte: bool) -> void:
	var boca := _boca(b)
	var lejos := (2.0 + randf() * 5.0) if fuerte else (0.8 + randf() * 1.6)
	var de_lado := (randf() - 0.5) * lejos * (1.3 if fuerte else 0.9)
	var hasta := Vector3(b.x + 0.5 + (randf() - 0.5) * 0.3, boca.piso + 0.25 + randf() * 0.45, b.y + 0.5 + (randf() - 0.5) * 0.3)
	var de := Vector3(
		b.x + 0.5 + boca.dx * lejos + absf(boca.dy) * de_lado,
		boca.piso + 0.2 + randf() * (1.1 if fuerte else 0.6),
		b.y + 0.5 + boca.dy * lejos + absf(boca.dx) * de_lado)
	_fx.append({"type": "estela", "de": de, "a": hasta, "largo": 0.16 + randf() * 0.14, "ancho": 0.02 if fuerte else 0.012,
		"alfa": (0.75 if fuerte else 0.4), "color": Color("eaf6ff"), "t0": _ahora(), "dur": (520.0 + randf() * 380.0) if fuerte else (900.0 + randf() * 500.0)})


# Cuánto sopla la racha ahora, de 0 a 1: sube de golpe, se sostiene y afloja.
func _racha_k() -> float:
	var t: float = (now - _racha_t0) / _racha_dur
	if t <= 0.0 or t >= 1.0:
		return 0.0
	return minf(1.0, t / 0.12) * minf(1.0, (1.0 - t) / 0.26)


# Cuántos puntos de pantalla mide una casilla a la altura de un punto del mundo.
func ppu_de(w: Vector3) -> float:
	var q := project(w.x, w.y, w.z)
	return _focal / q.z if q.z > 0 else 0.0


# La abertura abierta más cercana a un punto de la sala.
func _abertura_cerca(abiertas: Array, x: float, y: float) -> Dictionary:
	var mejor: Dictionary = abiertas[0]
	var d := INF
	for b in abiertas:
		var e := Vector2(b.x + 0.5 - x, b.y + 0.5 - y).length_squared()
		if e < d:
			d = e
			mejor = b
	return mejor


# Un punto cualquiera de la sala (no del pasillo), a la altura de su piso.
func _punto_de_la_sala() -> Vector3:
	for intento in 12:
		var x := randi() % int(s.w)
		var y := randi() % int(s.h)
		var ch: String = s.tiles[y][x]
		if Game.walkable(s, x, y) and ch != "f" and ch != "F" and ch != "X":
			return Vector3(x + randf(), stand(x, y), y + randf())
	return Vector3(s.w / 2.0, 0.0, s.h / 2.0)


# Una hebra de la racha: cruza la sala desde donde esté hasta la abertura que le queda más cerca.
func _rafaga(abiertas: Array) -> void:
	var de := _punto_de_la_sala()
	var b := _abertura_cerca(abiertas, de.x, de.z)
	var boca := _boca(b)
	var hasta := Vector3(b.x + 0.5 + (randf() - 0.5) * 0.35, boca.piso + 0.2 + randf() * 0.6, b.y + 0.5 + (randf() - 0.5) * 0.35)
	de.y += 0.12 + randf() * 1.0
	var lejos := Vector2(hasta.x - de.x, hasta.z - de.z).length()
	_fx.append({"type": "estela", "de": de, "a": hasta, "largo": 0.2 + randf() * 0.18, "ancho": 0.03 + randf() * 0.035,
		"alfa": 0.5 + randf() * 0.4, "color": Color("e4f4ff"), "t0": _ahora(), "dur": (300.0 + lejos * 70.0 + randf() * 160.0) / speed})


# Algo suelto (una tapa, un papel, una esquirla) que la racha se lleva por la abertura.
func _trozo(abiertas: Array) -> void:
	var de := _punto_de_la_sala()
	var b := _abertura_cerca(abiertas, de.x, de.z)
	var boca := _boca(b)
	var hasta := Vector3(b.x + 0.5 - boca.dx * 0.6, boca.piso + 0.45, b.y + 0.5 - boca.dy * 0.6)
	de.y += 0.05
	var lejos := Vector2(hasta.x - de.x, hasta.z - de.z).length()
	_fx.append({"type": "trozo", "de": de, "a": hasta, "salto": 0.25 + randf() * 0.5, "size": 0.035 + randf() * 0.045, "spin": randf() * TAU,
		"color": [Color("f4f7fb"), Color("c9d3df"), Color("8fe6ff"), Color("3a4352")][randi() % 4], "t0": _ahora(), "dur": (520.0 + lejos * 95.0) / speed})


# Un anillo de aire que se cierra sobre la boca de una abertura.
func _anillo(b: Dictionary) -> void:
	var boca := _boca(b)
	var hacia := Vector3(boca.dx, 0, boca.dy)
	_fx.append({"type": "anillo", "c": Vector3(b.x + 0.5 + boca.dx * 0.35, boca.piso + 0.55, b.y + 0.5 + boca.dy * 0.35), "hacia": hacia,
		"lado": Vector3(-boca.dy, 0, boca.dx), "r0": 1.15, "r1": 0.22, "alfa": 0.6, "t0": _ahora(), "dur": 520.0 / speed})


# Los anclajes de la sala: [x, y] de cada casilla donde agarran las botas.
func anclajes() -> Array:
	var out := []
	for y in int(s.h):
		for x in int(s.w):
			var ch: String = s.tiles[y][x]
			if Data.GRIP.has(ch) and ch != "f" and ch != "F" and ch != "X":      # el pasillo queda fuera de la sala
				out.append([x, y])
	return out


# ¿este turno sopla la racha? Si ya no queda por dónde se vaya el aire, no. En la antesala de
# la bodega, mientras corre la cuenta para que se abra al vacío.
func en_alarma() -> bool:
	if not plain and (Game.opening(s) == "cuenta" or tunel.se_vacia > 0.0):
		return true
	return aviso_racha and _en_nave and not plain and not Game.open_breaches(s).is_empty()


# La luz de alarma: toda la sala en rojo desde que empieza el turno de la racha hasta que
# termina de soplar (ver alertar, en comun.gdshaderinc).
func _poner_alerta(delta: float) -> void:
	var meta := 1.0 if en_alarma() or (_en_nave and _racha_k() > 0.0) else 0.0
	if alerta == meta:
		return
	alerta = meta if reduced else move_toward(alerta, meta, delta / 0.6)
	for r in _con_niebla:
		var m = r.get_ref()
		if m:
			_dar_alerta(m)


func _dar_alerta(m: ShaderMaterial) -> void:
	m.set_shader_parameter("alerta", alerta)
	m.set_shader_parameter("alerta_gira", 0.0 if reduced else 1.0)
	m.set_shader_parameter("alerta_en", Vector2(s.w, s.h) * 0.5)


# Lo que se enciende en un turno de racha: cada anclaje, con su haz de luz. Son los únicos
# lugares seguros; el resto de la sala no se marca.
func _poner_nave() -> void:
	var destello: float = (now - _haz_t0) / 1000.0            # segundos desde que arrancó
	var con_destello: bool = destello >= 0.0 and destello < 3.2
	var soplo := _racha_k()
	if not _en_nave or plain or tunel.visible or not (aviso_racha or con_destello or soplo > 0.0) or Game.open_breaches(s).is_empty():
		if _nave_puesta:
			_poner(_capa_nave, null)
			_nave_puesta = false
		return
	var b := Terreno.Buf.new()
	var late := 0.5 + 0.5 * sin(now / 300.0)
	var uv := [Vector2(_hoja[0], _hoja[1]), Vector2(_hoja[2], _hoja[1]), Vector2(_hoja[2], _hoja[3]), Vector2(_hoja[0], _hoja[3])]
	# Solo se marcan los anclajes: lo peligroso es toda la sala, no unas casillas sueltas.
	var cy: float = cos(cam.yaw)
	var sy: float = sin(cam.yaw)
	for a in anclajes():
		var x: int = a[0]
		var y: int = a[1]
		var piso := surf(x, y) + 0.02
		var k := 0.0                                              # cuánto del destello le toca a este anclaje
		if con_destello:
			var espera: float = Vector2(x + 0.5, y + 0.5).distance_to(_haz_desde) * 0.07
			var tt: float = destello - espera
			if tt > 0:
				k = minf(1.0, tt / 0.18) * clampf(1.0 - (tt - 1.2) / 1.2, 0.0, 1.0)
		var base := (0.6 + 0.25 * late) if aviso_racha else 0.0       # sobre la sala en rojo tienen que saltar a la vista
		if soplo > 0.0:                                           # mientras sopla, los anclajes que sujetan a alguien
			var quien = Game.unit_at(s, x, y)
			if quien != null and quien.team != "enemy":
				k = maxf(k, 0.55 * soplo)
		var fuerza := maxf(base, k)
		if fuerza <= 0.01:
			continue
		# la placa del anclaje se enciende: un resplandor parejo y un filo fino
		_rect(b, x, y, 0.12, 0.12, 0.88, 0.88, 0.018, Color(0.3, 0.9, 1.0, 0.22 * fuerza + 0.2 * k + 0.24 * alerta))
		var filo := Color(0.82, 0.98, 1.0, 0.7 * fuerza + 0.25 * k)
		_rect(b, x, y, 0.12, 0.12, 0.88, 0.145, 0.021, filo)
		_rect(b, x, y, 0.12, 0.855, 0.88, 0.88, 0.021, filo)
		_rect(b, x, y, 0.12, 0.145, 0.145, 0.855, 0.021, filo)
		_rect(b, x, y, 0.855, 0.145, 0.88, 0.855, 0.021, filo)
		# El haz: una sola columna de luz, siempre de frente a la cámara, con el centro vivo y
		# los bordes que se pierden; hacia arriba se apaga. (Antes eran dos láminas cruzadas, y
		# de costado se leían como una cruz.)
		var alto := 0.6 * base + 2.6 * k
		var cx := x + 0.5
		var cz := y + 0.5
		var nada := Color(0.5, 0.95, 1.0, 0.0)
		for capa in [[0.34, 0.2 * base + 0.3 * k, 1.0], [0.11, 0.3 * base + 0.55 * k, 0.8]]:   # el halo ancho y el núcleo
			var medio: float = capa[0]
			var vivo := Color(0.62, 0.97, 1.0, capa[1])
			var tope: float = alto * capa[2]
			for lado in [-1.0, 1.0]:
				var ex: float = cy * medio * lado
				var ez: float = sy * medio * lado
				b.quad([Vector3(cx, piso + tope, cz), Vector3(cx + ex, piso + tope, cz + ez), Vector3(cx + ex, piso, cz + ez), Vector3(cx, piso, cz)], uv, [nada, nada, nada, vivo])
	_poner(_capa_nave, b)
	_nave_puesta = true


# El destello de los anclajes: la luz corre por el piso desde (x, y) y cada anclaje lanza su haz.
func anim_anclajes(x: int, y: int) -> void:
	_haz_desde = Vector2(x + 0.5, y + 0.5)
	_haz_t0 = now
	_son("anclaje")
	await pause(650)
	_son("anclaje", -5.0, 1.19)
	await pause(1400)


# Una unidad que no estaba cuando se armó el tablero (la que entra por una abertura).
func add_view(u: Dictionary, alpha: float = 0.0) -> Dictionary:
	if views.has(u.id):
		return views[u.id]
	var v := {
		"x": float(u.x), "y": float(u.y), "hy": stand(u.x, u.y), "hp": u.hp, "alpha": alpha,
		"ox": 0.0, "oz": 0.0, "lift": 0.0, "flash": 0.0, "fall": null, "face": null, "yaw": null, "held": null,
		"vx": 0.0, "vy": 0.0, "lx": 0.0, "lz": 0.0, "lvx": 0.0, "lvz": 0.0, "gen": 0
	}
	_armar_ficha(u, v)
	views[u.id] = v
	return v


func _abertura_de(id) -> Variant:
	for o in s.get("breaches", []):
		if o.id == id:
			return o
	return null


# El enjambre que entra: cada uno sale de su abertura y baja a su casilla. lista: eventos spawn.
func anim_spawn(lista: Array) -> void:
	if sacudida.visible:
		await sacudida.anim_brotan(lista)
		return
	var entran := []
	for ev in lista:
		var u = Game.unit_by_id(s, ev.id)
		var b = {"x": 0, "y": 8} if ev.has("boca") else _abertura_de(ev.get("breach", -1))      # por la boca del túnel, o por una abertura
		if b == null and s.get("kind") == "motin":                       # por la popa rota, o por un conducto
			for d in [[0, -1], [0, 1], [1, 0], [-1, 0]]:
				if b == null and Game.in_map(s, ev.x + d[0], ev.y + d[1]) and "BV".contains(Game.tile_at(s, ev.x + d[0], ev.y + d[1])):
					b = {"x": ev.x + d[0], "y": ev.y + d[1]}
		if b == null and (tunel.visible or ev.has("sube")):              # lo que el perforador deja a su paso; lo que se descongeló, de abajo
			b = {"x": ev.x, "y": ev.y, "floor": true}
		if u != null and (ev.has("bed") or ev.has("hoyo")):              # nace de un cantero, o sube por el hoyo
			var de: Vector3 = huerta.origen(ev)
			var nace := add_view(u)
			nace.x = de.x
			nace.y = de.z
			nace.hy = de.y
			nace.alpha = 0.0
			entran.append({"v": nace, "bx": de.x, "by": de.z, "h0": de.y, "x": float(ev.x), "y": float(ev.y), "h1": stand(ev.x, ev.y)})
			continue
		if u == null or b == null:
			continue
		var v := add_view(u)
		var h0: float = _boca(b).piso - (0.7 if b.get("floor", false) else 0.0)      # del registro sale desde abajo
		v.x = float(b.x)
		v.y = float(b.y)
		v.hy = h0
		v.alpha = 0.0
		entran.append({"v": v, "bx": float(b.x), "by": float(b.y), "h0": h0, "x": float(ev.x), "y": float(ev.y), "h1": stand(ev.x, ev.y)})
	if entran.is_empty():
		return
	if not entran.any(func(e): return se_ve(int(e.x), int(e.y))):       # del otro lado de una compuerta: no se cuenta
		for e in entran:
			e.v.x = e.x
			e.v.y = e.y
			e.v.hy = e.h1
			e.v.alpha = 1.0
		return
	_son("enjambre")
	var paso := func(t: float) -> void:
		for e in entran:
			var k := _smooth(t)
			e.v.x = e.bx + (e.x - e.bx) * k
			e.v.y = e.by + (e.y - e.by) * k
			e.v.hy = e.h0 + (e.h1 - e.h0) * k + 0.12 * sin(PI * t)
			e.v.alpha = minf(1.0, t * 2.5)
	await tween(420, paso)
	for e in entran:
		e.v.x = e.x
		e.v.y = e.y
		e.v.hy = e.h1
		e.v.alpha = 1.0
	await pause(160)


# El registro del piso revienta: la tapa salta y queda el boquete. ev: { id, x, y }.
func anim_burst(ev: Dictionary) -> void:
	_son("revienta")
	shake(320)
	rebuild()
	_hl_sucio = true
	for i in 3:
		puff(ev.x + 0.5, 0.25 + 0.2 * i, ev.y + 0.5, 6, 0.9)
	for i in 10:                                            # los pedazos de la tapa
		var a := randf() * TAU
		var sp := 0.0012 + randf() * 0.0022
		_fx.append({"type": "dot", "x": ev.x + 0.5, "y": 0.15, "z": ev.y + 0.5, "vx": cos(a) * sp, "vy": 0.003 + randf() * 0.003, "vz": sin(a) * sp,
			"color": Color("59616e") if i % 2 else Color("b4bdc8"), "t0": _ahora(), "dur": 520.0 + randf() * 260.0, "size": 0.07, "spin": randf() * 3})
	await pause(520)


# Termina el deshielo: cada cápsula entera se abre con una bocanada de vapor frío y quien
# dormía adentro queda de pie en su muelle. lista: eventos wake ({ pod, id, x, y }).
func anim_wake(lista: Array) -> void:
	var abren := []
	for ev in lista:
		var u = Game.unit_by_id(s, ev.id)
		if u == null or not views.has(ev.pod):
			continue
		var v := add_view(u)
		v.alpha = 0.0
		abren.append({"capsula": views[ev.pod], "v": v, "x": int(ev.x), "y": int(ev.y)})
	if abren.is_empty():
		return
	_son("deshielo")
	var paso := func(t: float) -> void:
		for a in abren:
			a.capsula.alpha = 1.0 - _smooth(minf(1.0, t * 1.7))
			a.capsula.lift = 0.3 * t
			a.v.alpha = _smooth(clampf(t * 1.7 - 0.6, 0.0, 1.0))
	for a in abren:
		puff(a.x + 0.5, stand(a.x, a.y) + 0.35, a.y + 0.5, 9, 0.8)
	await tween(520, func(t: float) -> void: paso.call(t * 0.5))
	for a in abren:
		puff(a.x + 0.5, stand(a.x, a.y) + 0.7, a.y + 0.5, 7, 0.6)
	await tween(520, func(t: float) -> void: paso.call(0.5 + t * 0.5))
	for a in abren:
		a.capsula.alpha = 0.0
		a.capsula.lift = 0.0
		a.v.alpha = 1.0
		a.v.flash = _ahora() + 220
	await pause(300)


# El casco cede: la abertura del fondo se ensancha. ev.tiles: las casillas que se abren.
func anim_widen(ev: Dictionary) -> void:
	_son("derrumbe")
	shake(260)
	rebuild()
	_hl_sucio = true
	for t in ev.tiles:
		var boca := _boca({"x": t[0], "y": t[1]})
		puff(t[0] + 0.5, boca.piso + 0.6, t[1] + 0.5 + boca.dy * 0.5, 8, 0.6)
	await pause(620)


# La ingeniera suelda una abertura: chispas y, cuando queda cerrada, la plancha en su lugar.
func anim_seal(ev: Dictionary) -> void:
	var boca := _boca({"x": ev.x, "y": ev.y})
	var c := Vector3(ev.x + 0.5 + boca.dx * 0.42, boca.piso + 0.55, ev.y + 0.5 + boca.dy * 0.42)
	_son("soldar")
	for ronda in 4:
		for i in 6:
			var a := randf() * TAU
			var sp := 0.0009 + randf() * 0.0022
			_fx.append({"type": "dot", "x": c.x + (randf() - 0.5) * 0.4, "y": c.y + (randf() - 0.5) * 0.5, "z": c.z + (randf() - 0.5) * 0.4,
				"vx": cos(a) * sp + boca.dx * 0.0012, "vy": 0.0012 + randf() * 0.002, "vz": sin(a) * sp + boca.dy * 0.0012,
				"color": Color("ffd98a") if i % 2 else Color("ffffff"), "t0": _ahora(), "dur": 380.0 + randf() * 200.0, "size": 0.045, "spin": randf() * 3})
		await pause(190)
	if ev.closed:
		_son("sellada")
		rebuild()
		_hl_sucio = true
		shake(110)
		puff(ev.x + 0.5, boca.piso + 0.5, ev.y + 0.5, 5, 0.5)
		await pause(360)
	else:
		await pause(160)


# La racha. lista: eventos drag ({ id, from, to, out, breach }). El aire de toda la sala
# corre hacia las aberturas: arrastra a los que no estaban anclados, saca de la nave a los
# que estaban en la zona de succión y a los anclados los inclina, sujetos por las botas.
func anim_gust(lista: Array) -> void:
	_son("racha")
	_racha_dur = 2100.0 / speed
	_racha_t0 = now
	_viento_hasta = now + _racha_dur
	shake(1500.0 / speed)
	var abiertas: Array = Game.open_breaches(s)
	var movidos := []
	var de_estos := {}
	for ev in lista:
		var v = views.get(ev.id)
		if v == null:
			continue
		de_estos[ev.id] = true
		var b = _abertura_de(ev.breach)
		var de := Vector2(ev.from[0], ev.from[1])
		var hasta := Vector2(ev.to[0], ev.to[1])
		var h0: float = v.hy
		var ruta := [de, hasta]
		var altos := [h0, h0 if ev.out else stand(ev.to[0], ev.to[1])]
		if ev.out and b != null:
			# No atraviesa el casco: primero va hasta la casilla de enfrente de la abertura, pasa
			# por el tajo y recién ahí sale despedida, más allá del casco.
			var boca := _boca(b)
			var frente := Vector2(b.x + boca.dx, b.y + boca.dy)
			hasta = Vector2(b.x - boca.dx * 3.2, b.y - boca.dy * 3.2)
			ruta = [de]
			altos = [h0]
			if de.distance_to(frente) > 0.05:
				ruta.append(frente)
				altos.append(boca.piso)
			ruta.append(Vector2(b.x, b.y))
			altos.append(boca.piso + 0.12)
			ruta.append(hasta)
			altos.append(boca.piso + 0.7)
		var largos := [0.0]
		for n in range(1, ruta.size()):
			largos.append(largos[n - 1] + ruta[n - 1].distance_to(ruta[n]))
		movidos.append({"v": v, "ruta": ruta, "altos": altos, "largos": largos, "out": ev.out, "to": ev.to})
	# los que aguantan: se inclinan hacia la abertura que tira de ellos
	var firmes := []
	if not abiertas.is_empty():
		for u in s.units:
			if u.team == "enemy" or not Game.on_map(u) or de_estos.has(u.id) or not views.has(u.id):
				continue
			var b := _abertura_cerca(abiertas, u.x + 0.5, u.y + 0.5)
			var dir := Vector2(b.x - u.x, b.y - u.y)
			if dir.length() > 0.01:
				firmes.append({"v": views[u.id], "dir": dir.normalized(), "fase": randf() * TAU})
	var aguantar := func(t: float) -> void:
		var k := _racha_k()
		for f in firmes:
			var tiron: float = (0.2 + 0.05 * sin(now / 55.0 + f.fase)) * k
			f.v.lx = f.dir.x * tiron
			f.v.lz = f.dir.y * tiron
	await tween(430, aguantar)
	if not movidos.is_empty():
		_son("arrastre", -4.0)
	var paso := func(t: float) -> void:
		aguantar.call(t)
		for m in movidos:
			var total: float = m.largos[-1]
			var k: float = (t * t * (1.6 - 0.6 * t) if m.out else _smooth(t)) * total   # cuánto lleva recorrido
			var n := 1
			while n < m.ruta.size() - 1 and k > m.largos[n]:
				n += 1
			var tramo: float = m.largos[n] - m.largos[n - 1]
			var e: float = clampf((k - m.largos[n - 1]) / tramo, 0.0, 1.0) if tramo > 0.001 else 1.0
			var p: Vector2 = m.ruta[n - 1].lerp(m.ruta[n], e)
			var dir: Vector2 = (m.ruta[n] - m.ruta[n - 1]).normalized()
			var vuelco: float = (0.55 if m.out else 0.5 * sin(PI * minf(1.0, t * 1.2))) * minf(1.0, t * 5.0)   # se vuelca hacia donde la lleva el aire
			m.v.x = p.x
			m.v.y = p.y
			m.v.lx = dir.x * vuelco
			m.v.lz = dir.y * vuelco
			m.v.hy = lerpf(m.altos[n - 1], m.altos[n], e)
			if m.out and n == m.ruta.size() - 1:             # ya pasó por el tajo: se pierde afuera
				m.v.alpha = clampf(1.0 - (e - 0.25) / 0.6, 0.0, 1.0)
	await tween(1250 if movidos.any(func(m): return m.out) else 900, paso)
	for m in movidos:
		if m.out:
			m.v.alpha = 0.0
			m.v.lx = 0.0
			m.v.lz = 0.0
		else:
			m.v.x = float(m.to[0])
			m.v.y = float(m.to[1])
			m.v.hy = m.altos[-1]
	await tween(770, aguantar)                                # afloja; las piezas vuelven solas a la vertical
	await pause(260)
