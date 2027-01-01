extends Node3D
# Lo que hay adentro de la bóveda (el segundo mapa de los capítulos con kind "motin", ver
# src/data/boveda.map.js): la baliza en el centro, la pasarela que llega hasta ella por encima de un
# pozo, el blindaje por dentro, sin una sola ventana, y la puerta. Lo usa tablero.gd, que pone el piso y a
# los que entraron.
#
# El enjambre no son unidades: es parte del lugar. Al abrir la puerta adentro no hay ninguno. Entran por
# ahí, detrás de la tripulación, y rodean la baliza (entrar; el camino de cada uno está en
# boveda.gdshader). Cuando la puerta se cierra (cerrar) los que pasaron se quedan, quietos, de cara a la luz.
#
# La única luz es la de la baliza. Cada latido sale del centro y corre hasta las paredes (latir, en
# comun.gdshaderinc): todos los materiales del tablero reciben dónde está el frente (_contar).
#
# Lo que queda del lado de la cámara (cuadernas, garras, enjambre) no se dibuja: taparía lo demás.

const Game = preload("res://src/core/game.gd")
const SH_BOVEDA = preload("res://src/render/shaders/boveda.gdshader")
const SH_POZO = preload("res://src/render/shaders/pozo.gdshader")

const FONDO_LUZ := Color(0.4, 0.45, 0.58)               # la luz de siempre, que ahí adentro es poca
const FONDO := -1.4                                     # el fondo del pozo
const MURO := 16.0                                      # a cuánto están las cuadernas del centro
const CUADERNAS := 16
const GRADAS := [[0.0, FONDO], [9.6, -1.05], [11.8, -0.6], [13.8, -0.1]]      # [desde, altura]
const CADA := 3.9                                       # segundos entre un latido y el siguiente
const CORRE := 9.0                                      # casillas por segundo que avanza la luz
const CORRE_EL_PRIMERO := 5.2
const LUCES := [1.62, 2.72]                             # a qué alturas giran los aros
const TARDAN := 12.0                                    # segundos hasta que se acomoda el último de los que entran
const PASARON := 5.6                                    # y hasta que el último cruza la puerta
const PUERTA := 1.16                                    # cuánto más grande que la pieza (es la misma que se ve desde la antesala)
const LEJOS := ["cortador", "roedor", "perforador", "mosquito"]

var t                                                   # el tablero
var s: Dictionary = {}
var centro := Vector2(12.5, 7.5)
var encendida := true                                   # late; si no, todavía está oscuro
var vista = null                                        # un plano bajo, para verla entera: { x, z, zoom, cabeceo }
var _piezas := {}
var _mats := {}                                         # look -> su material
var _adentro: Array = []                                # el enjambre: sus nodos...
var _adentro_mat: Array = []                            # ...y sus materiales
var _hojas: Array = []                                  # las de la puerta
var _abierta := 0.0
var _entraron := true                                   # si no, todavía no pasó ninguno por la puerta
var _entran_desde = null                                # cuándo pasó el primero, mientras siguen llegando
var _pozo: Array = []
var _faro: Node3D
var _aros: Array = []
var _mat_nucleo: StandardMaterial3D
var _halos: Array = []
var _brillo: MeshInstance3D
var _rumbo: Node3D
var _nube: MultiMeshInstance3D
var _t0 := 0.0                                          # cuándo salió el último latido, en segundos
var _primero := false
var _noche := 1.0                                       # cuánto hay de la luz de siempre
var _tenue := 0.0


func _init(tablero) -> void:
	t = tablero


static func es_de(estado: Dictionary) -> bool:
	return estado.get("kind", "") == "motin" and estado.get("parte", "") == "boveda"


# ---------- armar ----------

func _pieza(look: String) -> Dictionary:
	if not _piezas.has(look):
		var de := "motin" if look.begins_with("boveda") else "boveda"
		var raiz: Node = (load("res://art/%s/%s.glb" % [de, look]) as PackedScene).instantiate()
		var tex: String = "piezas/%s" % look.trim_prefix("lejos_") if look.begins_with("lejos_") else "%s/%s" % [de, look]
		_piezas[look] = {"mesh": t._buscar_malla(raiz).mesh, "tex": t.textura3d("res://art/%s.webp" % tex)}
		raiz.free()
	return _piezas[look]


func _material(look: String, otro: String = "") -> ShaderMaterial:
	var k := look + otro
	if not _mats.has(k):
		_mats[k] = t._material(SH_BOVEDA, _pieza(look).tex)
	return _mats[k]


func _nodo(look: String, en: Node3D = self, otro: String = "") -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = _pieza(look).mesh
	n.material_override = _material(look, otro)
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.extra_cull_margin = 2.0
	en.add_child(n)
	return n


# La misma pieza muchas veces, en un solo dibujo.
func _muchas(look: String, lugares: Array, otro: String = "", en: Node3D = self) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = _pieza(look).mesh
	mm.instance_count = lugares.size()
	for i in lugares.size():
		mm.set_instance_transform(i, lugares[i])
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	n.material_override = _material(look, otro)
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	en.add_child(n)
	return n


func soltar() -> void:
	for n in get_children():
		remove_child(n)
		n.queue_free()
	_mats.clear()
	_hojas.clear()
	_abierta = 0.0
	_adentro.clear()
	_adentro_mat.clear()
	_entraron = true
	_entran_desde = null
	_pozo.clear()
	_aros.clear()
	_halos.clear()
	_faro = null
	_brillo = null
	_rumbo = null
	_nube = null
	_tenue = 0.0
	vista = null
	if not s.is_empty():                                # los demás mapas no saben nada de esto
		_contar(Vector4.ZERO, 1.0)
	s = {}


func poner_estado(estado: Dictionary) -> void:
	if es_de(estado) and is_same(estado, s):
		return
	soltar()
	if not es_de(estado):
		_piezas = {}
		return
	s = estado
	var b: Dictionary = s.adentro.baliza
	centro = Vector2((int(b.x0) + int(b.x1) + 1) / 2.0, (int(b.y0) + int(b.y1) + 1) / 2.0)
	encendida = true
	_noche = 1.0
	_primero = false
	_t0 = t.now / 1000.0
	_armar_pozo()
	_armar_faro()
	_armar_pasarela()
	_armar_puerta()
	_armar_cosas()
	_armar_enjambre()
	_contar(_latido(), _noche)


static func _grada(r: float) -> float:
	var y: float = FONDO
	for g in GRADAS:
		if r >= g[0]:
			y = g[1]
	return y


func _malla(mat: ShaderMaterial, v: PackedVector3Array, n: PackedVector3Array) -> void:
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_NORMAL] = n
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	var nodo := MeshInstance3D.new()
	nodo.mesh = m
	nodo.material_override = mat
	nodo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	nodo.extra_cull_margin = 4.0
	add_child(nodo)


static func _tira(v: PackedVector3Array, n: PackedVector3Array, c: Vector2, de: Vector2, a: Vector2, normal: Vector2, partes: int) -> void:
	# una banda alrededor del centro, entre dos puntos (r, y); normal, también en (r, y)
	for i in partes:
		var g0 := TAU * i / partes
		var g1 := TAU * (i + 1) / partes
		var p := []
		for par in [[g0, de], [g1, de], [g1, a], [g0, a]]:
			p.append([Vector3(c.x + sin(par[0]) * par[1].x, par[1].y, c.y + cos(par[0]) * par[1].x), Vector3(sin(par[0]) * normal.x, normal.y, cos(par[0]) * normal.x)])
		for k in [0, 1, 2, 0, 2, 3]:
			v.append(p[k][0])
			n.append(p[k][1])


func _armar_pozo() -> void:
	var fondo := ShaderMaterial.new()
	var muro := ShaderMaterial.new()
	for m in [fondo, muro]:
		m.shader = SH_POZO
		m.set_shader_parameter("paneles", float(CUADERNAS))
		m.set_shader_parameter("salida_lineal", t._salida_lineal)
		_pozo.append(m)
	muro.set_shader_parameter("pared", true)
	muro.set_shader_parameter("corte", 4.0)
	muro.set_shader_parameter("puerta", Vector2(1.36, 1.66) * PUERTA)
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	for i in GRADAS.size():
		var r0: float = GRADAS[i][0]
		var r1: float = GRADAS[i + 1][0] if i + 1 < GRADAS.size() else MURO + 0.3
		_tira(v, n, centro, Vector2(r0, GRADAS[i][1]), Vector2(r1, GRADAS[i][1]), Vector2(0, 1), 64)
		if i > 0:
			_tira(v, n, centro, Vector2(r0, GRADAS[i - 1][1]), Vector2(r0, GRADAS[i][1]), Vector2(-1, 0), 64)
	_malla(fondo, v, n)
	# el casco por dentro: sigue la curva de las cuadernas, un poco más afuera
	v = PackedVector3Array()
	n = PackedVector3Array()
	var curva := [Vector2(MURO + 0.2, -0.2), Vector2(MURO + 0.26, 2.2), Vector2(MURO - 0.06, 4.2), Vector2(MURO - 0.7, 6.0), Vector2(MURO - 1.7, 7.4)]
	for i in curva.size() - 1:
		var va: Vector2 = (curva[i + 1] - curva[i]).normalized()
		_tira(v, n, centro, curva[i], curva[i + 1], Vector2(-va.y, va.x), 64)
	_malla(muro, v, n)
	var cu := []
	for i in CUADERNAS:
		cu.append(_en_ronda((i + 0.5) * TAU / CUADERNAS, MURO, 0.0))
	_muchas("costilla", cu)
	_material("costilla").set_shader_parameter("corte", 5.5)


# Una pieza parada a esa distancia del centro, mirando hacia él. y: la altura.
func _en_ronda(g: float, r: float, y: float, talla: float = 1.0, de_mas: float = 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, g + PI + de_mas).scaled(Vector3.ONE * talla), Vector3(centro.x + sin(g) * r, y, centro.y + cos(g) * r))


func _armar_faro() -> void:
	_faro = Node3D.new()
	add_child(_faro)
	_faro.position = Vector3(centro.x, 0.004, centro.y)
	_nodo("faro", _faro)
	for i in LUCES.size():
		_aros.append(_nodo("aro", _faro, "faro"))
	_mat_nucleo = StandardMaterial3D.new()
	_mat_nucleo.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_cilindro(0.34, 3.3, _mat_nucleo)
	for r in [0.44, 0.58]:
		var h := StandardMaterial3D.new()
		h.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		h.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		h.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		_cilindro(r, 3.3, h)
		_halos.append(h)
	# el resplandor: un disco difuso que siempre da a la cámara
	var g := Gradient.new()
	g.set_color(0, Color(1.0, 0.66, 0.3, 0.9))
	g.set_color(1, Color(1.0, 0.4, 0.1, 0.0))
	g.add_point(0.3, Color(1.0, 0.54, 0.2, 0.3))
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	tex.width = 128
	tex.height = 128
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.billboard_keep_scale = true
	mat.no_depth_test = true
	mat.albedo_texture = tex
	_brillo = MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(1, 1)
	_brillo.mesh = q
	_brillo.material_override = mat
	_brillo.position = Vector3(0, 2.7, 0)
	_brillo.extra_cull_margin = 12.0
	_faro.add_child(_brillo)
	var garras := []
	for i in 4:
		var g4 := PI / 4 + i * PI / 2
		garras.append(Transform3D(Basis(Vector3.UP, g4), Vector3(centro.x, 0, centro.y)))
	_muchas("garra", garras)
	_material("garra").set_shader_parameter("corte", 2.6)
	_material("garra").set_shader_parameter("corte_alto", 0.35)


func _cilindro(r: float, alto: float, mat: Material) -> void:
	var c := CylinderMesh.new()
	c.top_radius = r
	c.bottom_radius = r
	c.height = alto
	c.radial_segments = 24
	c.rings = 1
	var n := MeshInstance3D.new()
	n.mesh = c
	n.material_override = mat
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.position = Vector3(0, 2.68, 0)
	_faro.add_child(n)


# La baranda de cada borde que da al pozo, y lo que sostiene la pasarela.
func _armar_pasarela() -> void:
	var bordes := []
	var pilas := []
	for y in int(s.h):
		for x in int(s.w):
			if Game.tile_at(s, x, y) == " ":
				continue
			for k in 4:
				var d: Array = Game.DIRS[k]
				if Game.tile_at(s, x + d[0], y + d[1]) == " " and not (y == int(s.h) - 2 and d[1] == 1 and absi(x - 12) <= 1):
					bordes.append(Transform3D(Basis(Vector3.UP, atan2(d[0], d[1])), Vector3(x + 0.5 + d[0] * 0.5, 0, y + 0.5 + d[1] * 0.5)))
	for p in [[12.5, 2.5, 0], [12.5, 13.0, 0], [12.5, 15.0, 0], [7.5, 7.5, 1], [17.5, 7.5, 1], [3, 6, 0], [3, 9, 0], [5, 6, 0], [5, 9, 0], [20, 6, 0], [20, 9, 0], [22, 6, 0], [22, 9, 0], [10, 17.5, 0], [15, 17.5, 0]]:
		pilas.append(Transform3D(Basis(Vector3.UP, PI / 2 * p[2]), Vector3(p[0], 0, p[1])))
	_muchas("baranda", bordes)
	_muchas("pila", pilas)
	# hasta la puerta, que queda en la pared, y el pasillo que sigue del otro lado
	var caja := BoxMesh.new()
	caja.size = Vector3(3.0, 0.24, MURO + 8.0 - (int(s.h) - 1 - centro.y))
	var n := MeshInstance3D.new()
	n.mesh = caja
	n.material_override = _pozo[0]
	n.position = Vector3(centro.x, -0.12, int(s.h) - 1 + caja.size.z / 2.0)
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)


# La única entrada: la misma puerta que se ve desde la antesala, del lado de adentro.
func _armar_puerta() -> void:
	var puerta := Node3D.new()
	add_child(puerta)
	puerta.transform = Transform3D(Basis(Vector3.UP, PI).scaled(Vector3.ONE * PUERTA), Vector3(centro.x, 0.0, centro.y + MURO + 0.5))
	_nodo("bovedaMarco", puerta)
	_hojas = [_nodo("bovedaIzq", puerta), _nodo("bovedaDer", puerta)]
	for look in ["bovedaMarco", "bovedaIzq", "bovedaDer"]:
		_material(look).set_shader_parameter("corte", 5.0)
	_correr_las_hojas(0.0)


func _correr_las_hojas(k: float) -> void:
	_abierta = k
	for i in _hojas.size():
		_hojas[i].position.x = (-1.31 if i == 0 else 1.31) * k


# Lo que se puede mirar de cerca: el atril, los cajones y la mesa del rumbo.
func _armar_cosas() -> void:
	var p := _nodo("placa")
	p.position = Vector3(12.5, 0.004, 9.42)
	var falsos := []
	var vacios := []
	for c in [[2, 6, 0.0], [2, 7, 0.05], [2, 8, -0.04]]:                     # de frente a quien llega; por detrás no son nada
		falsos.append(Transform3D(Basis(Vector3.UP, PI / 2 + c[2]), Vector3(c[0] + 0.3, 0.004, c[1] + 0.5)))
	for c in [[2, 5, 0.2], [3, 5, -0.16], [2, 9, 2.9], [3, 9, 3.3]]:
		vacios.append(Transform3D(Basis(Vector3.UP, c[2]), Vector3(c[0] + 0.5, 0.004, c[1] + 0.5)))
	_muchas("cajonFalso", falsos)
	_muchas("cajonVacio", vacios)
	var m := _nodo("mesaRumbo")
	m.position = Vector3(21, 0.004, 7)
	_armar_rumbo(m.position + Vector3(0, 0.74, 0))


# El mapa de luz, sobre la mesa: los mundos con gente a un lado, la nave al otro y, entre medio, la nube.
func _armar_rumbo(en: Vector3) -> void:
	_rumbo = Node3D.new()
	add_child(_rumbo)
	_rumbo.position = en
	var luz := StandardMaterial3D.new()
	luz.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	luz.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	luz.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	luz.vertex_color_use_as_albedo = true
	var azar := RandomNumberGenerator.new()
	azar.seed = 771
	var puntos := []                                    # [dónde, tamaño, color]
	for i in 9:
		puntos.append([Vector3(azar.randf_range(-0.62, -0.3), azar.randf_range(0.14, 0.5), azar.randf_range(-0.42, 0.42)), azar.randf_range(0.03, 0.062), Color(0.5, 0.95, 1.0)])
	puntos.append([Vector3(0.56, 0.3, 0.04), 0.034, Color(1.0, 0.72, 0.3)])
	for i in 190:
		var k := pow(azar.randf(), 0.7)
		puntos.append([Vector3(lerpf(-0.12, 0.46, k), 0.3, 0.04 * k) + Vector3(azar.randfn(), azar.randfn(), azar.randfn()) * lerpf(0.11, 0.03, k), azar.randf_range(0.006, 0.013), Color(1.0, 0.36, 0.26, 0.8)])
	var bola := SphereMesh.new()
	bola.radius = 1.0
	bola.height = 2.0
	bola.radial_segments = 10
	bola.rings = 5
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = bola
	mm.instance_count = puntos.size()
	for i in puntos.size():
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * puntos[i][1]), puntos[i][0]))
		mm.set_instance_color(i, puntos[i][2])
	_nube = MultiMeshInstance3D.new()
	_nube.multimesh = mm
	_nube.material_override = luz
	_nube.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_rumbo.add_child(_nube)


# ---------- el enjambre ----------

func _armar_enjambre() -> void:
	var azar := RandomNumberGenerator.new()
	azar.seed = 20777
	var poco: bool = OS.has_feature("web_android") or OS.has_feature("web_ios")      # en un celular, la mitad
	var van := {}                                       # y aparte ("_alto"), los que taparían algo si quedan del lado de la cámara
	for look in LEJOS:
		van[look] = []
		van[look + "_alto"] = []
	_llenar_el_pozo(van, azar, poco)
	for look in van:
		# repartidos en seis gajos, así no se dibuja lo que queda fuera de la pantalla
		var gajos := {}
		for tr in van[look]:
			var g := floori((atan2(tr.origin.x - centro.x, tr.origin.z - centro.y) + PI) / TAU * 5.999)
			gajos.get_or_add(g, []).append(tr)
		if gajos.is_empty():
			continue
		var alto: String = "_alto" if look.ends_with("_alto") else ""
		for g in gajos:
			_adentro.append(_muchas("lejos_" + look.trim_suffix("_alto"), gajos[g], alto))
		var m := _material("lejos_" + look.trim_suffix("_alto"), alto)
		m.set_shader_parameter("vivo", 1.0)
		m.set_shader_parameter("claro", 1.9)
		m.set_shader_parameter("enciende", 0.0)
		m.set_shader_parameter("muro", MURO)
		m.set_shader_parameter("vuela", 1.0 if look.begins_with("mosquito") else 0.0)
		if alto != "":
			m.set_shader_parameter("entero", 1.0)
			m.set_shader_parameter("corte", 3.0)
		_adentro_mat.append(m)


static func _cual(azar: RandomNumberGenerator) -> String:
	var q := azar.randf()
	return "cortador" if q < 0.42 else ("roedor" if q < 0.76 else "perforador")


# Desde la grada de abajo hasta el techo. Nadie debajo de la pasarela, ni pegado a ella.
func _llenar_el_pozo(van: Dictionary, azar: RandomNumberGenerator, poco: bool) -> void:
	var junto := 1.3 if poco else 0.98
	var r := 5.4
	while r < MURO - 0.5:
		var cuantos := int(TAU * r / junto)
		var desde := azar.randf() * TAU
		for i in cuantos:
			var g := desde + TAU * (i + azar.randf_range(-0.2, 0.2)) / cuantos
			var q := r + azar.randf_range(-0.16, 0.16)
			if not _libre(centro.x + sin(g) * q, centro.y + cos(g) * q):
				continue
			van[_cual(azar)].append(_en_ronda(g, q, _grada(q), azar.randf_range(0.92, 1.12) * lerpf(0.95, 1.3, (r - 5.0) / 11.0), azar.randfn(0.0, 0.07)))
		r += junto
	for i in 15:                                          # los más grandes que pasan por la puerta, atrás de todo
		var g := TAU * (i + 0.5 + azar.randf_range(-0.16, 0.16)) / 15.0
		if absf(angle_difference(g, 0.0)) > 0.3:
			van.perforador_alto.append(_en_ronda(g, 14.6, -0.1, azar.randf_range(1.5, 1.75), azar.randfn(0.0, 0.05)))
	for fila in 5:                                        # en las paredes, hasta donde se cierran
		var y := 0.95 + fila * 1.02
		var r_muro: float = MURO - 0.1 - 0.1 * fila * fila * 0.5
		var cuantos := int(TAU * r_muro / (1.9 if poco else 1.3))
		for i in cuantos:
			if azar.randf() < 0.16 + 0.07 * fila:
				continue
			var g := TAU * (i + 0.5 * (fila % 2) + azar.randf_range(-0.24, 0.24)) / cuantos
			if fila < 2 and absf(angle_difference(g, 0.0)) < 0.17:      # la puerta
				continue
			van[_cual(azar) + "_alto"].append(_en_la_pared(g, r_muro, y + azar.randf_range(-0.2, 0.2), azar.randf_range(0.9, 1.2)))
	for i in (26 if poco else 56):                        # y en el aire, sin ir a ningún lado
		var g := azar.randf() * TAU
		var q := azar.randf_range(7.5, 13.5)
		if _libre(centro.x + sin(g) * q, centro.y + cos(g) * q):
			van.mosquito_alto.append(_en_ronda(g, q, azar.randf_range(1.3, 3.4), azar.randf_range(0.85, 1.15), azar.randfn(0.0, 0.1)))


# Prendido de la pared, con las patas contra ella y el cuerpo hacia la luz.
func _en_la_pared(g: float, r: float, y: float, talla: float) -> Transform3D:
	var adentro := Vector3(-sin(g), 0, -cos(g))
	var arriba := (adentro * 0.82 + Vector3.UP * 0.57).normalized()
	var de_lado := Vector3.UP.cross(adentro).normalized()
	var frente := de_lado.cross(arriba)
	if frente.y > 0:
		frente = -frente
		de_lado = -de_lado
	return Transform3D(Basis(de_lado, arriba, frente).orthonormalized().scaled_local(Vector3.ONE * talla), Vector3(centro.x + sin(g) * r, y, centro.y + cos(g) * r))


func _libre(x: float, z: float) -> bool:
	for dy in [-0.55, 0.55]:
		for dx in [-0.55, 0.55]:
			if Game.tile_at(s, floori(x + dx), floori(z + dy)) != " " and Game.in_map(s, floori(x + dx), floori(z + dy)):
				return false
	return not (absf(x - centro.x) < 2.2 and z > centro.y + 9.0)      # la pasarela de entrada


# ---------- cada cuadro ----------

func _hora() -> float:
	return t.now / 1000.0


# El centro, hasta dónde llegó la luz y con cuánta fuerza.
func _latido() -> Vector4:
	if not encendida:
		return Vector4(centro.x, centro.y, 0.0, 0.0)
	if t.reduced:
		return Vector4(centro.x, centro.y, 9.0, 0.8)
	var q := _hora() - _t0
	var v := CORRE_EL_PRIMERO if _primero else CORRE
	return Vector4(centro.x, centro.y, q * v - 0.4, 1.0)


# Cuánto brilla el centro: se enciende de golpe y baja despacio.
func _brilla() -> float:
	if not encendida:
		return 0.0
	if t.reduced:
		return 0.6
	var q := _hora() - _t0
	return smoothstep(0.0, 0.16, q) * exp(-maxf(0.0, q - 0.16) * 1.15)


# Todos los materiales del tablero tienen que saber dónde está el frente.
func _contar(l: Vector4, noche: float) -> void:
	for r in t._con_niebla:
		var m = r.get_ref()
		if m:
			m.set_shader_parameter("latido", l)
			m.set_shader_parameter("noche", noche)
	for m in _pozo:
		m.set_shader_parameter("latido", l)
		m.set_shader_parameter("noche", noche)


func poner(delta: float) -> void:
	if s.is_empty():
		return
	if encendida and not t.reduced and _hora() - _t0 > CADA:
		_t0 = _hora()
		_primero = false
		t._son("baliza", -17.0)
	if _entran_desde != null:
		var q: float = _hora() - float(_entran_desde)
		_llegan(q if q < TARDAN else 1000.0)
		if q >= TARDAN:
			_entran_desde = null
			_margen(0.0)
	_noche = move_toward(_noche, 1.0 if encendida else 0.0, delta / (2.2 if encendida else 0.3))
	_contar(_latido(), _noche)
	var yaw: float = t.cam.yaw + t.cam.sway
	var hacia := Vector2(-sin(yaw), cos(yaw))
	for k in _mats:
		_mats[k].set_shader_parameter("hacia_camara", hacia)
	for m in _pozo:
		m.set_shader_parameter("hacia_camara", hacia)
	var b := _brilla()
	var base := 0.0 if not encendida else 0.34
	_mat_nucleo.albedo_color = Color(1.0, 0.74, 0.42).lerp(Color(1.0, 0.95, 0.82), b) * (0.0 if not encendida else 0.62 + 0.5 * b)
	_mat_nucleo.albedo_color.a = 1.0
	for i in _halos.size():
		_halos[i].albedo_color = Color(1.0, 0.56, 0.2, (base + 0.6 * b) * (0.5 - 0.2 * i) * (1.0 - _tenue))
	var g: float = 4.6 + 5.0 * b
	_brillo.scale = Vector3(g, g, g)
	_brillo.material_override.albedo_color = Color(1, 1, 1, (base * 0.8 + 0.75 * b) * (1.0 - 0.8 * _tenue))
	_brillo.visible = encendida
	for i in _aros.size():                               # cada uno gira para su lado, apenas ladeado
		var q := _hora() * (0.34 if i % 2 == 0 else -0.27) + i * 1.3
		var ladea := 0.16 * sin(_hora() * 0.31 + i * 2.1)
		_aros[i].transform = Transform3D(Basis(Vector3(cos(i * 2.0), 0, sin(i * 2.0)), ladea) * Basis(Vector3.UP, 0.0 if t.reduced else q), Vector3(0, LUCES[i] + 0.5, 0))
	if _rumbo != null:
		_rumbo.visible = encendida
		_rumbo.rotation.y = 0.16 * sin(_hora() * 0.4)
	_velar(delta, hacia)


# Con alguien detrás de la baliza, o el cursor ahí, se la ve a medias.
func _velar(delta: float, hacia: Vector2) -> void:
	var mira := []
	if vista == null:
		for it in t._visibles:
			mira.append(Vector2(it.p.x, it.p.z))
		if t.hl.cursor != null:
			mira.append(Vector2(t.hl.cursor[0] + 0.5, t.hl.cursor[1] + 0.5))
	var tapa := mira.any(func(p: Vector2) -> bool:
		var q := p - centro
		var lejos := -q.dot(hacia)
		return lejos > 1.4 and lejos < 6.5 and absf(q.dot(Vector2(hacia.y, -hacia.x))) < 1.5)
	_tenue = move_toward(_tenue, 0.62 if tapa else 0.0, delta * 3.0)
	for k in ["faro", "arofaro"]:
		if _mats.has(k):
			_mats[k].set_shader_parameter("tenue", _tenue)
	var hay := clampf(1.0 - _tenue * 1.3, 0.0, 1.0)
	_mat_nucleo.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA if _tenue > 0.0 else BaseMaterial3D.TRANSPARENCY_DISABLED
	_mat_nucleo.albedo_color.a = maxf(0.25, hay)


# ---------- lo que pasa ----------

# Todavía no se ve nada, ni entró nadie más que la tripulación.
func apagar() -> void:
	encendida = false
	_entraron = false
	_entran_desde = null
	_correr_las_hojas(1.0)
	for n in _adentro:
		n.visible = false
	_noche = 0.0
	_contar(_latido(), 0.0)


# Encendida de una vez, sin esperar el primer latido (si se saltó la charla).
func encender() -> void:
	if not _entraron:
		_entraron = true
		_llegan(1000.0)
		for n in _adentro:
			n.visible = true
	_correr_las_hojas(0.0)
	if encendida:
		return
	encendida = true
	_t0 = _hora()


# El primer latido: la luz sale del centro y corre despacio hasta las paredes.
func latir() -> void:
	encendida = true
	_primero = true
	_t0 = _hora()
	t._son("baliza", 2.0)
	t.shake(160)
	await t.pause(3400)


# La puerta quedó abierta: pasan por ahí, al lado de la tripulación, y van a rodear la baliza. Siguen
# llegando mientras la charla sigue.
func entrar() -> void:
	if _entraron:
		return
	_entraron = true
	for n in _adentro:
		n.visible = true
	if t.reduced:
		_llegan(1000.0)
		return
	_entran_desde = _hora()
	_llegan(0.0)
	_margen(60.0)
	t._son("arrastre", -3.0)
	t.shake(900)
	await t.pause(2800)


# La tripulación la vuelve a cerrar, cuando ya no está pasando ninguno.
func cerrar() -> void:
	if _abierta == 0.0:
		return
	if _entran_desde != null:
		await t.pause(maxf(0.0, PASARON - (_hora() - float(_entran_desde))) * 1000.0)
	t._son("boveda", -4.0, 1.25)
	await t.tween(900, func(k: float) -> void: _correr_las_hojas(1.0 - smoothstep(0.0, 1.0, k)))
	_correr_las_hojas(0.0)
	t._son("portazo", -2.0, 0.8)
	t.shake(300)
	await t.pause(500)


func _llegan(q: float) -> void:
	for m in _adentro_mat:
		m.set_shader_parameter("llegan", q)


# De camino, cada uno está lejos de su lugar: no se los puede dejar de dibujar por dónde van a quedar.
func _margen(m: float) -> void:
	for n in _adentro:
		n.extra_cull_margin = m
