extends Node3D
# Lo que hay de bulto en la cubierta helada (los capítulos con kind "helada"): la carga, las
# cunas, el montacargas, el hielo que envuelve a los congelados y los bordes del piso roto. También
# las animaciones de los que despiertan ahí, que van con ellos a los capítulos que siguen: el
# gancho de Duarte y las cargas de Amparo. Lo usa tablero.gd, que pone el piso, los mamparos y las
# unidades.
#
# Lo que se ve es una copia (_hielo, _cunas, _marcha, _frente): cambia cuando el tablero cuenta lo que
# pasó, no cuando las reglas ya lo decidieron.
#
# El calor. El número de cada uno es el hielo que tiene, y baja en el momento (anim_calor). calor es
# lo que pasaría si quien está en la mano hiciera lo suyo ahí (id -> Game.heat_of; lo calcula
# main.gd): a quien le toque perder se le entibia el hielo y su número ya se lee como quedaría; el
# que se quedaría sin nada late en rojo. La luz tibia que lleva cada tripulante dice hasta dónde llega.
#
# La calefacción del depósito. El calor entra por donde está su control y avanza hacia el fondo:
# _frente es hasta qué x llegó. De ese lado no queda escarcha en el piso (el papel que trae el mapa para
# eso), ni en los mamparos, ni en la carga, ni en el aire, y la luz pasa de fría a tibia.

const Game = preload("res://src/core/game.gd")
const Terreno = preload("res://src/render/terreno.gd")
const Relieve = preload("res://src/render/relieve.gd")
const SH_FRIA = preload("res://src/render/shaders/pieza_fria.gdshader")
const SH_HIELO = preload("res://src/render/shaders/hielo.gdshader")
const SH_COPOS = preload("res://src/render/shaders/copos.gdshader")

const CARGAS := ["cargaA", "cargaB", "cargaC"]
const FONDO := Color(0.44, 0.53, 0.68)                  # la luz de la cubierta: poca y fría
const LUZ_TUBO := Color(0.2, 0.32, 0.4)
const LUZ_CUNA := Color(0.16, 0.42, 0.55)
const LUZ_TIBIA := Color(0.85, 0.52, 0.22)
const LUZ_CUERPO := Color(0.25, 0.165, 0.085)           # el calor de cada uno
const RADIO_CUERPO := 3.4
const LUZ_BICHO := Color(0.3, 0.12, 0.2)
const FONDO_TIBIO := Color(0.84, 0.7, 0.55)             # la del depósito con la calefacción encendida
const LUZ_TUBO_TIBIO := Color(0.42, 0.28, 0.13)
const SIN_CALOR := 1.0e6                                # _frente, con la calefacción apagada
const VAPOR := Color("e6f3fa")
const HIELO := Color("bfe8f8")
const BRASA := Color("ffb35c")

var t                                        # el tablero
var s: Dictionary = {}
var calor := {}                              # id -> Game.heat_of: lo que le pasaría con quien está en la mano
var clave = null                             # para qué se calculó (ver _ver_el_calor, en main.gd)
var _piezas := {}                            # look -> { mesh, tex, alto }
var _hielo := {}                             # id -> { n, max, nodo, mat, frio, k }: los que se ven congelados
var _cunas := {}                             # clave de la casilla -> { nodo, look }
var _montacargas: MeshInstance3D            # la plataforma con sus guías y el motor
var _testigo: StandardMaterial3D            # la luz del mando
var _marcha := 0.0                           # el motor: 0 apagado, 1 en marcha
var _sube := 0.0                             # cuánto subió la plataforma
var _control: StandardMaterial3D            # la luz del control de la calefacción
var _frente := SIN_CALOR                     # hasta dónde llegó la calefacción
var _fogonazo = null                         # la luz de un estallido mientras dura: [x, z, radio, color]
var _frias: Array = []                       # los materiales con escarcha, para pasarles la luz
var _copos: ShaderMaterial                  # el de las motas que flotan
var _respira := 0.0


func _init(tablero) -> void:
	t = tablero


static func es_de(estado: Dictionary) -> bool:
	return estado.get("kind", "") == "helada"


# ¿Esta unidad se ve congelada?
func congelado(id) -> bool:
	return _hielo.has(id)


# ---------- armar ----------

func _pieza(look: String) -> Dictionary:
	if not _piezas.has(look):
		var raiz: Node = (load("res://art/helada/%s.glb" % look) as PackedScene).instantiate()
		_piezas[look] = {"mesh": t._buscar_malla(raiz).mesh, "tex": t.textura3d("res://art/helada/%s.webp" % look)}
		raiz.free()
	return _piezas[look]


func soltar() -> void:
	for n in get_children():
		n.queue_free()
	_hielo.clear()
	_cunas.clear()
	_montacargas = null
	_testigo = null
	_marcha = 0.0
	_sube = 0.0
	_control = null
	_fogonazo = null
	_frias.clear()
	calor = {}
	clave = null
	s = {}
	_calentar(SIN_CALOR)


# Al cambiar de estado.
func poner_estado(estado: Dictionary) -> void:
	soltar()
	s = estado
	if not es_de(s):
		_piezas = {}
		return
	_armar_carga()
	_armar_montacargas()
	_armar_calefaccion()
	_armar_bordes()
	_armar_copos()
	_calentar(float(int(s.deposito.x0) - 3) if Game.heater_on(s) else SIN_CALOR)


func _fria(tex: Texture2D, escarcha: float) -> ShaderMaterial:
	var mat: ShaderMaterial = t._material(SH_FRIA, tex)
	mat.set_shader_parameter("penumbra_min", t.PEN_MIN_PIEZA)
	mat.set_shader_parameter("penumbra_max", t.PEN_MAX_PIEZA)
	mat.set_shader_parameter("escarcha", escarcha)
	_frias.append(mat)
	return mat


func _nodo(malla: Mesh, mat: Material) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = malla
	n.material_override = mat
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)
	return n


func _casillas(letra: String) -> Array:
	var out := []
	for y in int(s.h):
		for x in int(s.w):
			if s.tiles[y][x] == letra:
				out.append([x, y])
	return out


# La carga: una de las tres en cada casilla, girada distinto. Donde hay una cuna escondida va la
# de la lona, aparte, porque después se corre.
func _armar_carga() -> void:
	var escondidas := {}
	for c in s.cunas:
		if c.get("oculta", false):
			escondidas[Game.key(c.x, c.y)] = true
	var sitios := {}
	for look in CARGAS:
		sitios[look] = []
	for c in _casillas("É"):
		if escondidas.has(Game.key(c[0], c[1])):
			_poner_cuna(c[0], c[1], "cargaC")
			continue
		var h: float = Relieve.azar(c[0], c[1], 801)
		sitios["cargaA" if h < 0.42 else ("cargaB" if h < 0.76 else "cargaC")].append(c)
	for look in CARGAS:
		if sitios[look].is_empty():
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = _pieza(look).mesh
		mm.instance_count = sitios[look].size()
		for i in sitios[look].size():
			mm.set_instance_transform(i, _en_su_lugar(sitios[look][i][0], sitios[look][i][1]))
		var n := MultiMeshInstance3D.new()
		n.multimesh = mm
		n.material_override = _fria(_pieza(look).tex, 0.5)
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.extra_cull_margin = 1000.0
		add_child(n)


func _en_su_lugar(x: int, y: int) -> Transform3D:
	var giro: float = floorf(Relieve.azar(x, y, 802) * 4.0) * PI / 2.0 + (Relieve.azar(x, y, 803) - 0.5) * 0.14
	return Transform3D(Basis(Vector3.UP, giro).scaled(Vector3.ONE * 0.96), Vector3(x + 0.5, 0.0, y + 0.5))


# Lo que quedó del piso alrededor de cada hueco: la chapa vencida hacia adentro, con el borde
# mordido, y debajo el entrepiso partido. Son dos capas bajas y desparejas, sin puntas.
func _armar_bordes() -> void:
	var b := Terreno.Buf.new()
	for c in _casillas("ú"):
		var x: int = c[0]
		var y: int = c[1]
		for lado in 4:
			var d: Array = Game.DIRS[lado]
			var otra: String = Game.tile_at(s, x + d[0], y + d[1])
			if otra != "ñ":
				continue
			var hacia := Vector3(-d[0], 0, -d[1])
			var largo := Vector3(absf(d[1]), 0, absf(d[0]))
			var de := Vector3(x + (1.0 if d[0] > 0 else 0.0), 0, y + (1.0 if d[1] > 0 else 0.0))
			for capa in 2:
				var piso: float = [-0.004, -0.2][capa]
				var color: Color = [Color("6f8299"), Color("2c3646")][capa]
				var antes := Vector3.ZERO
				for i in 9:
					var u: float = i / 8.0
					var gx: float = de.x + largo.x * u
					var gz: float = de.z + largo.z * u
					var h: float = 0.55 * Relieve.azar(roundi(gx * 8), roundi(gz * 8), 811 + capa) + 0.45 * Relieve.azar(roundi(gx * 4), roundi(gz * 4), 813 + capa)
					var hondo: float = ([0.03, 0.1][capa] + 0.2 * h) * smoothstep(0.0, 0.12, minf(u, 1.0 - u) + 0.05)
					var p: Vector3 = de + largo * u + hacia * hondo + Vector3(0, piso - 0.05 * h, 0)
					if i > 0:
						var a0: Vector3 = de + largo * ((i - 1) / 8.0) + Vector3(0, piso, 0)
						var a1: Vector3 = de + largo * u + Vector3(0, piso, 0)
						Terreno._flat(b, [a0, a1, p, antes], Vector3.UP, color, t._uvw)
						var baja := Vector3(0, -0.05, 0)
						Terreno._flat(b, [antes, p, p + baja, antes + baja], hacia, color.darkened(0.55), t._uvw)
					antes = p
	if b.v.is_empty():
		return
	var malla := ArrayMesh.new()
	malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, b.arrays())
	_nodo(malla, t._mat_walls)


# El montacargas: la plataforma ocupa sus casillas, con las guías contra el mamparo del fondo, y el
# mando queda al lado. El testigo es una luz aparte, porque cambia de color cuando arranca.
func _armar_montacargas() -> void:
	if not s.has("lift") or not Game.in_map(s, int(s.lift.x0), int(s.lift.y0)) or s.tiles[int(s.lift.y0)][int(s.lift.x0)] != "Ó":
		return
	var l: Dictionary = s.lift
	_montacargas = _nodo(_pieza("montacargas").mesh, _fria(_pieza("montacargas").tex, 0.55))
	_montacargas.transform = Transform3D(Basis().scaled(Vector3(1.012, 1.0, 1.015)), _sitio_del_montacargas())
	var pie := Vector3(int(l.mando[0]) + 0.5, 0.0, int(l.mando[1]) + 0.5)
	var caja := _nodo(_pieza("mando").mesh, _fria(_pieza("mando").tex, 0.35))
	caja.position = pie
	_testigo = _luz_chica(pie + Vector3(-0.16, 0.975, -0.165), 0.05)
	_pintar_testigo()


func _luz_chica(donde: Vector3, r: float) -> StandardMaterial3D:
	var bola := SphereMesh.new()
	bola.radius = r
	bola.height = r * 2.0
	bola.radial_segments = 12
	bola.rings = 6
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_nodo(bola, mat).position = donde
	return mat


func _sitio_del_montacargas() -> Vector3:
	return Vector3((int(s.lift.x0) + int(s.lift.x1) + 1) / 2.0, 0.012 + _sube, (int(s.lift.y0) + int(s.lift.y1) + 1) / 2.0)


# El control de la calefacción, en su hueco al lado de la entrada, y el papel del depósito sin hielo.
func _armar_calefaccion() -> void:
	if not s.has("heater") or s.tiles[int(s.heater.y)][int(s.heater.x)] != "å":
		return
	var pie := Vector3(int(s.heater.x) + 0.5, 0.0, int(s.heater.y) + 0.5)
	_nodo(_pieza("calefactor").mesh, _fria(_pieza("calefactor").tex, 0.3)).position = pie
	_control = _luz_chica(pie + Vector3(0.0, 0.5, -0.085), 0.045)
	_control.albedo_color = Color("ffb648")
	for p in t._info.parches:
		if p.cuando == "calefaccion" and not p.has("tex"):
			p.img.generate_mipmaps()
			p["tex"] = ImageTexture.create_from_image(p.img)
			var q: float = float(t._info.casilla) * float(t._info.q)
			p["en"] = Vector4(p.rect[0] / (q * int(s.w)), p.rect[1] / (q * int(s.h)), p.rect[2] / (q * int(s.w)), p.rect[3] / (q * int(s.h)))
		if p.has("tex"):
			t._mat_tops.set_shader_parameter("deshielo", p.tex)
			t._mat_tops.set_shader_parameter("deshielo_en", p.en)


# El calor llegó hasta ahí: se lo dice a todo lo que tenía escarcha. Los mamparos cambian de papel
# cuando el tablero se vuelve a armar (ver anim_calefaccion).
func _calentar(hasta: float) -> void:
	_frente = hasta
	var v := Vector3(hasta, 25.5, 12.0)
	if s.has("deposito"):
		var d: Dictionary = s.deposito
		v = Vector3(hasta, int(d.x1) + 1.5, int(d.y0) - 1.0)
		var desde := clampi(ceili(hasta), int(d.x0), int(d.x1) + 1)
		Terreno.tibio = Rect2i(desde, int(d.y0), int(d.x1) + 1 - desde, int(d.y1) - int(d.y0) + 1)
	else:
		Terreno.tibio = Rect2i()
	t._mat_tops.set_shader_parameter("tibio", v)
	for m in _frias:
		m.set_shader_parameter("tibio", v)
	if _copos != null:
		_copos.set_shader_parameter("tibio", v)


# Lo mismo que tibieza, en comun.gdshaderinc.
func _tibieza(x: float, y: float) -> float:
	if _frente == SIN_CALOR or y < int(s.deposito.y0) - 1:
		return 0.0
	var fin: float = int(s.deposito.x1) + 1.5
	return smoothstep(-1.1, 1.1, x - _frente) * (1.0 - smoothstep(fin - 0.9, fin + 0.9, x))


func _pintar_testigo() -> void:
	_testigo.albedo_color = Color("ffb648").lerp(Color("8dffb0"), _marcha)


func _armar_copos() -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	var q := QuadMesh.new()
	q.size = Vector2(2, 2)
	mm.mesh = q
	var sitios := _casillas("ñ") + _casillas("ú")
	mm.instance_count = sitios.size()
	for i in sitios.size():
		var x: int = sitios[i][0]
		var y: int = sitios[i][1]
		mm.set_instance_transform(i, Transform3D(Basis(), Vector3(x + Relieve.azar(x, y, 821), 0, y + Relieve.azar(x, y, 822))))
		mm.set_instance_custom_data(i, Color(Relieve.azar(x, y, 823), Relieve.azar(x, y, 824), Relieve.azar(x, y, 825), 0))
	_copos = ShaderMaterial.new()
	_copos.shader = SH_COPOS
	_copos.render_priority = 3
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	n.material_override = _copos
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.extra_cull_margin = 1000.0
	add_child(n)


# ---------- las cunas ----------

# Qué se ve en la casilla de una cuna.
func _poner_cuna(x: int, y: int, look: String) -> void:
	var k := Game.key(x, y)
	if _cunas.has(k):
		if _cunas[k].look == look:
			return
		_cunas[k].nodo.queue_free()
	var nodo: MeshInstance3D
	if look == "cargaC":
		nodo = _nodo(_pieza(look).mesh, _fria(_pieza(look).tex, 0.5))
		nodo.transform = _en_su_lugar(x, y)
	else:                                                  # con quien duerme adentro, detrás del vidrio (ver capsulas.gd)
		nodo = t.capsulas.montar(self, look, _quien(x, y)).nodo
		nodo.transform = Transform3D(Basis(Vector3.UP, _hacia_afuera(x, y)).scaled(Vector3.ONE * 1.05), Vector3(x + 0.5, 0.012, y + 0.5))
	_cunas[k] = {"nodo": nodo, "look": look}


func _quien(x: int, y: int) -> String:
	for c in s.cunas:
		if int(c.x) == x and int(c.y) == y:
			return str(c.id)
	return ""


# Una cuna mira hacia donde se la puede abrir.
func _hacia_afuera(x: int, y: int) -> float:
	for d in [[0, 1], [0, -1], [1, 0], [-1, 0]]:
		if Game.walkable(s, x + d[0], y + d[1]):
			return atan2(d[0], d[1])
	return 0.0


# Todo como lo dicen las reglas: al entrar, y cada vez que el tablero se vuelve a armar.
func sincronizar() -> void:
	if not es_de(s):
		return
	var con := {}
	for c in s.cunas:
		if c.get("oculta", false):
			continue
		con[Game.key(c.x, c.y)] = ["cunaFria", "capsula", "cunaVacia"][int(c.fase)]
	for c in _casillas("Ü") + _casillas("Ú"):
		var k := Game.key(c[0], c[1])
		if not _cunas.has(k):                                 # las que ya están cambian cuando se cuenta (ver las animaciones)
			_poner_cuna(c[0], c[1], con.get(k, "cunaVacia"))


# ---------- el hielo ----------

# Los congelados, según las reglas: al entrar.
func congelar() -> void:
	for id in _hielo:
		_hielo[id].nodo.queue_free()
	_hielo.clear()
	if not es_de(s):
		return
	for u in Game.statues(s):
		var v = t.views.get(u.id)
		if v == null or v.pieza == null:
			continue
		var mat: ShaderMaterial = t._material(SH_HIELO, null, 1)
		var nodo := _nodo(_pieza("hielo").mesh, mat)
		_hielo[u.id] = {"n": float(u.hielo.n), "max": float(u.hielo.max), "nodo": nodo, "mat": mat, "frio": _fria(v.pieza.tex, 1.0), "giro": Relieve.azar(u.x, u.y, 831) * TAU, "destello": 0.0}


# El material de la pieza de un congelado (lo pide _poner_unidades, de tablero.gd).
func material_de(id) -> ShaderMaterial:
	var h: Dictionary = _hielo[id]
	h.frio.set_shader_parameter("escarcha", 0.7 + 0.3 * h.n / maxf(1.0, h.max))
	h.frio.set_shader_parameter("destello", 1.0 if t.now < t.views[id].flash else 0.0)
	return h.frio


# Cada cuadro: la luz, y el hielo de cada uno con el tamaño de lo que le queda.
func poner(delta: float, luz: Vector3) -> void:
	for m in _frias:
		m.set_shader_parameter("luz", luz)
	if _hielo.is_empty() and not es_de(s):
		return
	if _montacargas != null and _marcha > 0.0 and not t.reduced:      # el motor sacude un poco la plataforma, y echa vapor
		_montacargas.position = _sitio_del_montacargas() + Vector3(0, 0.004 * _marcha * sin(t.now / 21.0), 0)
		if randf() < delta * 1.6:
			t.puff(int(s.lift.x0) + 1.4, 2.95, int(s.lift.y0) + 0.15, 1, 0.3, VAPOR)
	for id in _hielo:
		var h: Dictionary = _hielo[id]
		var v = t.views.get(id)
		if v == null:
			h.nodo.visible = false
			continue
		h.nodo.visible = v.cuerpo.visible and v.alpha > 0.0
		if not h.nodo.visible:
			continue
		var queda: float = clampf(h.n / maxf(1.0, h.max), 0.0, 1.0)
		var alto: float = v.pieza.alto
		var k: float = 0.5 + 0.5 * queda
		var tiembla := 0.0
		var c = calor.get(id)
		var nivel := 0.0
		if c != null and c.calor > 0:
			nivel = 2.0 if c.despierta else 1.0
			if c.despierta and not t.reduced:
				tiembla = 0.012 * sin(t.now / 32.0)
		h.nodo.transform = Transform3D(Basis(Vector3.UP, h.giro).scaled(Vector3(0.98 + 0.16 * k, alto * (0.42 + 0.5 * k), 0.98 + 0.16 * k)), Vector3(v.x + 0.5 + v.ox + tiembla, v.hy, v.y + 0.5 + v.oz))
		h.mat.set_shader_parameter("luz", luz)
		h.mat.set_shader_parameter("alfa", v.alpha)
		h.mat.set_shader_parameter("calor", nivel)
		h.mat.set_shader_parameter("destello", h.destello)
	if t.reduced or not es_de(s):
		return
	_respira -= delta                                      # el aliento de alguno de los que se ven
	if _respira <= 0.0:
		_respira = 0.7 + randf() * 0.7
		var con_aire: Array = t._visibles.filter(func(it): return it.u.team == "player" and it.v.fall == null and _tibieza(it.p.x, it.p.z) < 0.5)
		if not con_aire.is_empty():
			var it: Dictionary = con_aire[randi() % con_aire.size()]
			var d := Vector3(sin(it.v.yaw), 0, cos(it.v.yaw)) if it.v.yaw != null else Vector3.ZERO
			t.puff(it.p.x + d.x * 0.3, it.p.y + 0.72, it.p.z + d.z * 0.3, 1, 0.04, VAPOR)


# ---------- la luz ----------

func luces_fijas() -> Array:
	var out := []
	for y in int(s.h):
		for x in int(s.w):
			var ch: String = s.tiles[y][x]
			if ch == "ü" and posmod(x + 2 * y, 5) == 1:           # los tubos de los mamparos (los mismos que elige terreno.gd)
				for d in Game.DIRS:
					if Game.walkable(s, x + d[0], y + d[1]):
						out.append([x + 0.5 + d[0] * 0.8, y + 0.5 + d[1] * 0.8, 1.9, LUZ_TUBO.lerp(LUZ_TUBO_TIBIO, _tibieza(x + 0.5 + d[0], y + 0.5 + d[1]))])
			elif ch == "å":
				out.append([x + 0.5, y + 1.0, 2.6, LUZ_TIBIA * (0.34 if _frente == SIN_CALOR else 0.85)])
			elif ch == "Á":
				out.append([x + 1.2, y + 0.5, 1.9, LUZ_TIBIA * 0.4])
	return out


# Cambia cuando hay que volver a iluminar.
func firma() -> int:
	return roundi(_frente)


# La luz de fondo del depósito, hasta donde llegó la calefacción.
func entibiar(bytes: PackedByteArray, w: int, q: int) -> void:
	if _frente == SIN_CALOR:
		return
	var suma := [(FONDO_TIBIO.r - FONDO.r) * 127.5, (FONDO_TIBIO.g - FONDO.g) * 127.5, (FONDO_TIBIO.b - FONDO.b) * 127.5]
	var filas: int = bytes.size() / (w * 3)
	for i in w:
		var k := _tibieza((i + 0.5) / q, int(s.deposito.y0))
		if k <= 0.0:
			continue
		for j in range((int(s.deposito.y0) - 1) * q, filas):
			for c in 3:
				var n := (j * w + i) * 3 + c
				bytes[n] = clampi(bytes[n] + int(suma[c] * k), 0, 255)


# Lo que cambia: el calor de cada uno, y las cunas.
func luces() -> Array:
	var out := []
	for it in t._visibles:
		if it.u.team == "enemy" and not it.u.has("cosa") and not congelado(it.u.id):
			out.append([it.p.x, it.p.z, 2.0, LUZ_BICHO * it.alpha])
	for k in _cunas:
		var look: String = _cunas[k].look
		if look == "capsula":
			out.append([Game.key_x(k) + 0.5, Game.key_y(k) + 0.5, 3.4, LUZ_TIBIA])
		elif look == "cunaFria":
			out.append([Game.key_x(k) + 0.5, Game.key_y(k) + 0.5, 1.9, LUZ_CUNA])
	if _montacargas != null:
		out.append([int(s.lift.mando[0]) + 0.35, int(s.lift.mando[1]) + 0.6, 2.2, LUZ_TIBIA * (0.42 + 0.3 * _marcha)])
		if _marcha > 0.0:
			out.append([int(s.lift.x0) + 1.5, int(s.lift.y0) + 0.7, 5.0, LUZ_TIBIA * 0.6 * _marcha])
	if _fogonazo != null:
		out.append(_fogonazo)
	return out


# ---------- los números ----------

# El hielo que le queda a uno, donde iría su arma: la que tiene no le sirve de nada. Es un solo
# número: con alguien en la mano que le daría calor, ya se lee como quedaría, entibiado (en rojo, si
# con eso despierta). c: el centro; r: medio lado, en píxeles.
func dibujar_hielo(id, c: Vector2, r: float, alfa: float) -> void:
	var h: Dictionary = _hielo[id]
	var n := roundi(h.n)
	var que = calor.get(id)
	var pierde: bool = que != null and que.calor > 0
	if pierde:
		var tono := "alerta" if que.despierta else "tibio"
		_estampar(c, "hielo|%s|%d" % [tono, int(que.queda)], r * (1.0 + (0.07 * sin(t.now / 110.0) if que.despierta else 0.0)), alfa, _pintar_hielo.bind(int(que.queda), tono))
	else:
		var tono := "tibio" if h.get("baja", false) else "frio"
		_estampar(c, "hielo|%s|%d" % [tono, n], r, alfa, _pintar_hielo.bind(n, tono))


func _estampar(c: Vector2, cual: String, r: float, alfa: float, pintar: Callable) -> void:
	t.sellos.estampar(t._estampas, cual, c, r / 12.0, alfa, 14.0, pintar)


const TONOS := {"frio": [Color("0f2a3a"), Color("a8e2f7"), Color("eaf8ff")], "tibio": [Color("4a2a08"), Color("ffb35c"), Color("fff0d6")], "alerta": [Color("5a120c"), Color("ff6a4d"), Color("ffffff")]}

func _pintar_hielo(g: CanvasItem, c: Vector2, n: int, tono: String) -> void:
	var col: Array = TONOS[tono]
	var hex := func(r: float) -> PackedVector2Array:
		var pts := PackedVector2Array()
		for i in 6:
			pts.append(c + Vector2(cos(i * PI / 3.0 + PI / 6.0), sin(i * PI / 3.0 + PI / 6.0)) * r)
		return pts
	g.draw_colored_polygon(hex.call(13.0), Color(0.03, 0.05, 0.09, 0.9))
	g.draw_colored_polygon(hex.call(11.6), col[1])
	g.draw_colored_polygon(hex.call(10.0), col[0])
	var letra := 14 if n < 10 else 12
	g.draw_string(t._fuente, c + Vector2(-13.0, letra * 0.36), str(n), HORIZONTAL_ALIGNMENT_CENTER, 26, letra, col[2])


# ---------- lo que pasa con el hielo ----------

func _astillas(x: float, y: float, z: float, n: int, k: float = 1.0) -> void:
	for i in n:
		var a := randf() * TAU
		var sp := (0.0008 + randf() * 0.0022) * k
		t._fx.append({"type": "dot", "x": x + cos(a) * 0.2, "y": y + randf() * 0.7, "z": z + sin(a) * 0.2, "vx": cos(a) * sp, "vy": 0.0012 + randf() * 0.002, "vz": sin(a) * sp,
			"color": HIELO if i % 3 else Color.WHITE, "t0": t._ahora(), "dur": 460.0 + randf() * 260.0, "size": 0.05 + randf() * 0.05, "spin": randf() * 3})


# El calor les saca hielo a unos y, al terminar el turno, otros vuelven a juntar: el número de cada
# uno corre hasta donde queda. lista: { id, de, a }.
func anim_calor(lista: Array) -> void:
	calor = {}
	clave = null
	var van := lista.filter(func(e): return _hielo.has(e.id) and _hielo[e.id].n != float(e.a))      # a los de la calefacción ya se les fue (ver anim_calefaccion)
	if van.is_empty():
		return
	var pierden := van.filter(func(e): return e.a < e.de)
	if not pierden.is_empty():
		t._son("vapor", -4.0)
	for e in pierden:
		var v: Dictionary = t.views[e.id]
		t.puff(v.x + 0.5, v.hy + 0.5, v.y + 0.5, 3, 0.5, VAPOR)
		_hielo[e.id]["baja"] = true
	var paso := func(q: float) -> void:
		for e in van:
			if _hielo.has(e.id):
				_hielo[e.id].n = lerpf(e.de, e.a, t._smooth(q))
	await t.tween(340 if not pierden.is_empty() else 200, paso)
	if not pierden.is_empty():
		await t.pause(90)
		for e in pierden:
			if _hielo.has(e.id):
				_hielo[e.id]["baja"] = false


# Se quedaron sin hielo: tiembla, se parte y queda el bicho suelto.
func anim_despiertan(ids: Array) -> void:
	var van := ids.filter(func(id): return _hielo.has(id))
	if van.is_empty():
		return
	t._son("grieta", -3.0, 1.35)
	var tiembla := func(q: float) -> void:
		for id in van:
			_hielo[id].destello = 0.55 * q
			t.views[id].ox = 0.03 * sin(q * 60.0) * (0.3 + q)
	await t.tween(520, tiembla)
	t._son("hielo")
	t.shake(200)
	for id in van:
		t.views[id].ox = 0.0
		romper(id)
	await t.pause(320)
	t._son("enjambre")
	await t.pause(260)


# El hielo de uno se deshace en pedazos: porque despertó, o porque lo rompieron con él adentro.
func romper(id) -> void:
	if not _hielo.has(id):
		return
	var v: Dictionary = t.views[id]
	_astillas(v.x + 0.5, v.hy + 0.1, v.y + 0.5, 16)
	t.puff(v.x + 0.5, v.hy + 0.3, v.y + 0.5, 4, 0.6, VAPOR)
	_hielo[id].nodo.queue_free()
	_hielo.erase(id)
	calor.erase(id)


# ---------- las cunas, contadas ----------

func _vapor(x: int, y: int, n: int = 8) -> void:
	t.puff(x + 0.5, 0.35, y + 0.5, n, 0.8, VAPOR)
	t.puff(x + 0.5, 0.9, y + 0.5, n / 2, 0.5, VAPOR)


# Alguien enciende una cuna: el vidrio pasa a tibio.
func anim_cuna(ev: Dictionary) -> void:
	t._son("deshielo")
	_vapor(int(ev.x), int(ev.y))
	await t.pause(240)
	_poner_cuna(int(ev.x), int(ev.y), "capsula")
	await t.pause(560)


# La cuna se abre y queda alguien de pie al lado.
func anim_sale(ev: Dictionary) -> void:
	var u: Dictionary = Game.unit_by_id(s, ev.id)
	var v: Dictionary = t.add_view(u)
	v.alpha = 0.0
	v.x = float(ev.cuna[0])
	v.y = float(ev.cuna[1])
	t._son("deshielo", 0.0, 1.12)
	_vapor(int(ev.cuna[0]), int(ev.cuna[1]), 10)
	await t.pause(300)
	_poner_cuna(int(ev.cuna[0]), int(ev.cuna[1]), "cunaVacia")
	var paso := func(q: float) -> void:
		v.alpha = minf(1.0, q * 1.8)
		v.x = lerpf(ev.cuna[0], ev.x, t._smooth(q))
		v.y = lerpf(ev.cuna[1], ev.y, t._smooth(q))
	await t.tween(620, paso)
	t.place(ev.id, int(ev.x), int(ev.y))
	v.alpha = 1.0
	t._son("apoya", -6.0)
	await t.pause(200)


# Detrás de la carga había una cuna.
func anim_aparece(ev: Dictionary) -> void:
	t._son("arrastre", -4.0, 1.3)
	_vapor(int(ev.x), int(ev.y), 6)
	await t.pause(160)
	_poner_cuna(int(ev.x), int(ev.y), "cunaFria")
	await t.pause(620)


# ---------- el gancho y las cargas ----------

# La cadena de Duarte: sale hasta el blanco, lo agarra y lo trae. Si en el camino hay un hueco del
# piso, se va por ahí. ev: { id, by, from, x, y, hoyo }.
func anim_gancho(ev: Dictionary) -> void:
	var a = t.views.get(ev.by)
	var b = t.views.get(ev.id)
	if a == null or b == null:
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var eslabon := TorusMesh.new()
	eslabon.inner_radius = 0.022
	eslabon.outer_radius = 0.05
	eslabon.rings = 10
	eslabon.ring_segments = 6
	mm.mesh = eslabon
	mm.instance_count = 60
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color("aeb9c6")
	var cadena := MultiMeshInstance3D.new()
	cadena.multimesh = mm
	cadena.material_override = mat
	cadena.extra_cull_margin = 1000.0
	cadena.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(cadena)
	var tender := func(q: float) -> void:                  # de la mano de Duarte hasta donde va la punta
		var de := Vector3(a.x + 0.5, a.hy + 0.62, a.y + 0.5)
		var hasta := Vector3(b.x + 0.5, b.hy + 0.5, b.y + 0.5)
		var punta := de.lerp(hasta, q)
		var n := mini(60, int(de.distance_to(punta) / 0.085))
		mm.visible_instance_count = n
		if n == 0:
			return
		var z := (hasta - de).normalized()
		var x := z.cross(Vector3.UP).normalized()
		for i in n:
			var lado := x if i % 2 else z.cross(x)
			mm.set_instance_transform(i, Transform3D(Basis(z * 1.35, lado, z.cross(lado)), de.lerp(punta, (i + 0.5) / n) - Vector3(0, 0.12 * sin(PI * (i + 0.5) / n) * (1.0 - 0.7 * q), 0)))
	a.face = atan2(b.x - a.x, b.y - a.y)
	t._son("tiron", 0.0, 1.1)
	await t.tween(190, tender)
	t._son("golpe", -5.0)
	b.flash = t._ahora() + 110
	t.sparks(b, Color("d8e2ec"), 6)
	await t.pause(70)
	t._son("arrastre", -3.0, 1.15)
	var x0: float = b.x
	var y0: float = b.y
	var tramos := maxf(absf(ev.x - x0), absf(ev.y - y0))
	var h0: float = b.hy
	var h1: float = 0.0 if ev.hoyo else t.stand(int(ev.x), int(ev.y))
	var trae := func(q: float) -> void:
		b.x = lerpf(x0, ev.x, t._smooth(q))
		b.y = lerpf(y0, ev.y, t._smooth(q))
		b.hy = lerpf(h0, h1, q) + 0.1 * sin(PI * q)
		tender.call(1.0)
	await t.tween(130.0 + 80.0 * tramos, trae)
	cadena.queue_free()
	a.face = null
	if ev.hoyo:
		t._son("cae")
		romper(ev.id)
		var cae := func(q: float) -> void:
			b.hy = h1 - 2.6 * q * q
			b.alpha = 1.0 - q * q
		await t.tween(520, cae)
		b.alpha = 0.0
		return
	t.place(ev.id, int(ev.x), int(ev.y))
	await t.pause(120)


# Una carga de Amparo: la lanza, cae, y estalla en el acto. Hiere más a quien está en el centro, y a
# los de alrededor los manda hacia afuera. ev: { id (quien la lanza), x, y, golpes (Game.blast) }.
func anim_estalla(ev: Dictionary) -> void:
	var a = t.views.get(ev.id)
	var mat: ShaderMaterial = t._material(t.SH_PIEZA, _pieza("explosivo").tex)
	mat.set_shader_parameter("luz", Vector3(-0.5, 0.72, 0.48))
	var n := _nodo(_pieza("explosivo").mesh, mat)
	var fin := Vector3(ev.x + 0.5, t.stand(int(ev.x), int(ev.y)) + 0.02, ev.y + 0.5)
	var de := Vector3(a.x + 0.5, a.hy + 0.62, a.y + 0.5) if a != null else fin
	var lejos := de.distance_to(fin)
	if a != null:
		a.face = atan2(fin.x - de.x, fin.z - de.z)
	t._son("toma", -4.0)
	var vuela := func(q: float) -> void:
		n.transform = Transform3D(Basis(Vector3(0.4, 0.3, 0.86).normalized(), (1.0 - q) * 7.0), de.lerp(fin, q) + Vector3(0, (0.35 + 0.16 * lejos) * 4.0 * q * (1.0 - q), 0))
	await t.tween(220.0 + 55.0 * lejos, vuela)
	t._son("anclaje", -5.0, 1.5)
	await t.pause(170)
	n.queue_free()
	if a != null:
		a.face = null
	_bola_de_fuego(fin)
	t._son("revienta")
	t._son("golpe_fuerte", -5.0, 0.8)
	t.shake(380)
	t.puff(fin.x, 0.3, fin.z, 9, 1.5, Color("ffb066"))
	t.puff(fin.x, 0.7, fin.z, 14, 2.0, Color("7f8792"))
	for i in 26:
		var g := randf() * TAU
		var sp := 0.0018 + randf() * 0.0042
		t._fx.append({"type": "dot", "x": fin.x, "y": 0.25, "z": fin.z, "vx": cos(g) * sp, "vy": 0.002 + randf() * 0.004, "vz": sin(g) * sp,
			"color": [Color("ffd27a"), Color("ff7f4a"), Color("fff1cf")][i % 3], "t0": t._ahora(), "dur": 420.0 + randf() * 320.0, "size": 0.05 + randf() * 0.04, "spin": randf() * 3})
	var vuelan := []                                           # { id, v, de dónde sale, va, y si cae o muere }
	for g in ev.golpes:
		var v = t.views.get(g.id)
		if v == null:
			continue
		v.flash = t._ahora() + 160
		if g.burbuja:
			continue
		v.hp = g.queda
		t.number(v, "-%d" % int(g.dmg), Color("ffb08f") if g.centro else Color("ffd9c9"))
		var muere: bool = int(g.queda) == 0 and Game.unit_by_id(s, g.id).team == "enemy"      # a los de la tripulación se los despide aparte
		if muere:
			romper(g.id)
		if muere or (g.va != null and (int(g.queda) > 0 or g.va.hoyo)):
			var va: Dictionary = g.va if g.va != null else {"x": roundi(v.x), "y": roundi(v.y), "hoyo": false}
			vuelan.append({"id": g.id, "v": v, "x": v.x, "y": v.y, "h": v.hy, "va": va, "h1": v.hy if va.hoyo else t.stand(int(va.x), int(va.y)), "muere": muere and not va.hoyo})
	if vuelan.is_empty():
		await t.pause(560)
		return
	var salen := func(q: float) -> void:                       # todos a la vez: salen de golpe y se van frenando
		var e := 1.0 - (1.0 - q) * (1.0 - q)
		for w in vuelan:
			w.v.x = lerpf(w.x, w.va.x, e)
			w.v.y = lerpf(w.y, w.va.y, e)
			w.v.hy = lerpf(w.h, w.h1, q) + 0.3 * sin(PI * q)
			if w.muere:
				w.v.alpha = 1.0 - q
	await t.tween(430, salen)
	var caen := []
	for w in vuelan:
		if w.muere:
			w.v.alpha = 0.0
		elif w.va.hoyo:
			caen.append(w)
			romper(w.id)
		else:
			t.place(w.id, int(w.va.x), int(w.va.y))
			t.puff(w.va.x + 0.5, 0.1, w.va.y + 0.5, 3, 0.4, VAPOR)
	t._son("apoya" if caen.is_empty() else "cae")
	if not caen.is_empty():
		var bajan := func(q: float) -> void:
			for w in caen:
				w.v.hy = w.h1 - 2.6 * q * q
				w.v.alpha = 1.0 - q * q
		await t.tween(520, bajan)
		for w in caen:
			w.v.alpha = 0.0
	await t.pause(240)


# El fogonazo: una bola que se infla y se apaga, y la luz que tira sobre lo que haya cerca.
func _bola_de_fuego(donde: Vector3) -> void:
	var bola := SphereMesh.new()
	bola.radius = 1.0
	bola.height = 2.0
	bola.radial_segments = 20
	bola.rings = 10
	for capa in [[Color("ff7a2a"), 1.45, 0.5], [Color("ffe9b8"), 0.85, 0.85]]:
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		m.albedo_color = Color(capa[0], capa[2])
		m.render_priority = 4
		var n := _nodo(bola, m)
		n.position = donde + Vector3(0, 0.25, 0)
		n.scale = Vector3.ONE * 0.1
		var crece := func(q: float) -> void:
			var e := 1.0 - pow(1.0 - q, 3.0)
			n.scale = Vector3(1.0, 0.72, 1.0) * maxf(0.05, capa[1] * e)
			m.albedo_color.a = capa[2] * (1.0 - q) * (1.0 - q)
			_fogonazo = [donde.x, donde.z, 6.0, Color(1.0, 0.62, 0.3) * (1.0 - q)]
		var andar := func() -> void:
			await t.tween(560, crece)
			n.queue_free()
			_fogonazo = null
		andar.call()


# ---------- la calefacción del depósito ----------

# Alguien abre el paso: los caños golpean, y el calor entra por la puerta y barre el depósito hasta el
# fondo. A los congelados se les va el hielo a medida que les llega; los pedazos caen todos juntos
# después (ver anim_despiertan).
func anim_calefaccion(ev: Dictionary) -> void:
	var v = t.views.get(ev.id)
	if v != null:
		v.face = atan2(ev.x + 0.5 - v.x - 0.5, ev.y - v.y)
	t._son("palanca")
	await t.pause(300)
	if _control != null:
		_control.albedo_color = Color("ff6a3a")
	t._son("vapor", -2.0, 0.8)
	t.puff(ev.x + 0.25, 1.35, ev.y + 0.2, 4, 0.5, VAPOR)
	t.puff(ev.x + 0.75, 1.35, ev.y + 0.2, 4, 0.5, VAPOR)
	for k in 3:                                            # los golpes del circuito que vuelve a llenarse
		t._son("golpe", -8.0 + 2.0 * k, 0.55 + 0.06 * k)
		t.shake(90)
		await t.pause(210)
	if v != null:
		v.face = null
	var d: Dictionary = s.deposito
	var x0: float = int(d.x0) - 3.0
	var x1: float = int(d.x1) + 3.0
	t.focus((int(d.x0) + int(d.x1)) / 2, (int(d.y0) + int(d.y1)) / 2, true)
	t._son("motor", -4.0, 0.8)
	t._son("deshielo", 0.0, 0.8)
	var tenian := {}
	for id in _hielo:
		if Game.in_depot(s, int(t.views[id].x), int(t.views[id].y)):
			tenian[id] = _hielo[id].n
	var hecho := [ceili(x1)]                               # hasta qué columna se cambiaron ya los mamparos
	var avanza := func(q: float) -> void:
		_calentar(lerpf(x1, x0, q))
		for id in tenian:
			if _hielo.has(id):
				_hielo[id].n = tenian[id] * (1.0 - smoothstep(0.0, 1.0, clampf((t.views[id].x + 1.5 - _frente) / 3.5, 0.0, 1.0)))
				_hielo[id]["baja"] = _hielo[id].n < tenian[id]
		if hecho[0] - _frente >= 4.0 or (q >= 1.0 and hecho[0] > _frente):
			hecho[0] = ceili(_frente)
			t.remesh()
			t.mamparos.armar()
		if not t.reduced and randf() < 0.3:
			var y := int(d.y0) + randi() % (int(d.y1) - int(d.y0) + 1)
			var x := roundi(_frente + randf() * 1.5)
			if Game.in_depot(s, x, y):
				t.puff(x + 0.5, 0.15, y + 0.5, 2, 0.6, VAPOR)
	await t.tween(2600, avanza)
	_calentar(x0)
	for id in tenian:
		if _hielo.has(id):
			_hielo[id].n = 0.0
	await t.pause(260)


# ---------- el montacargas ----------

# Están todos arriba: el motor tose, arranca, y la plataforma se los lleva.
func anim_montacargas() -> void:
	if _montacargas == null:
		return
	t._son("palanca")
	await t.pause(260)
	for k in 2:
		t._son("motor", -7.0, 0.7)
		var tose := func(q: float) -> void:
			_montacargas.position = _sitio_del_montacargas() + Vector3(0, 0.02 * sin(q * 40.0) * (1.0 - q), 0)
			_marcha = 0.45 * sin(PI * q)
			_pintar_testigo()
		await t.tween(420, tose)
		await t.pause(160)
	t._son("motor", 0.0, 0.92)
	t.shake(260)
	for i in 5:
		t.puff(int(s.lift.x0) + 0.4 + i * 0.55, 0.15, int(s.lift.y1) + 0.9, 3, 0.7, VAPOR)
	var arranca := func(q: float) -> void:
		_marcha = q
		_pintar_testigo()
	await t.tween(700, arranca)
	_marcha = 1.0
	t._son("motor", -2.0, 1.05)
	var van := []
	for u in s.units:
		if u.team == "player" and Game.on_map(u) and t.views.has(u.id):
			van.append(t.views[u.id])
			t.views[u.id]["montada"] = true
	var va := func(q: float) -> void:
		_sube = 1.5 * q * q * (3.0 - 2.0 * q)
		for v in van:
			v.lift = _sube
	await t.tween(1900, va)
	await t.pause(160)
