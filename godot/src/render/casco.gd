extends Node3D
# El capítulo que se juega afuera, sobre el casco (s.kind = "casco"): lo usa tablero.gd, que
# pone las piezas, los resaltes y la cámara. Acá va todo lo demás:
#
#   la nave     una sola malla con el sol horneado (tools/tallas/casco.py), las tres grietas,
#               los boquetes de las salas perdidas y las paredes de espuma.
#   el sol      las piezas proyectan una sombra larga y dura; SOL es el mismo de la malla.
#   los cables  uno por pareja (s.cuerdas), flojo si están cerca y tirante si están lejos.
#               Quien salió despedido flota al otro lado del suyo.
#   el fondo    las estrellas, el planeta, los cuerpos de los que se llevó la racha y el
#               enjambre: miles en una corriente que viene por popa y queda un poco más
#               cerca con cada grieta que se cierra.
#   la vista    mirar(qué) levanta la cámara del casco para ver lo que hay lejos;
#               bajar_la_vista() la devuelve al tablero.

const Game = preload("res://src/core/game.gd")
const Data = preload("res://src/data/data.gd")
const Terreno = preload("res://src/render/terreno.gd")

const SOL := Vector3(-0.66, 0.6, 0.42)       # el de tools/tallas/casco.py
const SH_CASCO := preload("res://src/render/shaders/casco.gdshader")
const SH_SOMBRA := preload("res://src/render/shaders/sombra.gdshader")
const SH_ENJAMBRE := preload("res://src/render/shaders/enjambre.gdshader")
const SH_MASA := preload("res://src/render/shaders/masa.gdshader")
const SH_ENORME := preload("res://src/render/shaders/enorme.gdshader")
const Perforador = preload("res://src/render/perforador.gd")
const SH_PLANETA := preload("res://src/render/shaders/planeta.gdshader")
const SH_ESTRELLAS := preload("res://src/render/shaders/estrellas.gdshader")
const SH_CABLE := preload("res://src/render/shaders/cable.gdshader")
const MUCHOS := 7200                         # cuántos se dibujan en el enjambre
const POLVO := 26000                         # y cuántos más, tan lejos que son un punto
const BRUMA := 1100
const MADEJAS := 11
const LEJOS := 74.0                          # a cuánto está el frente al empezar el capítulo
const CABLE := Color("e2a63c")
const TIRANTE := Color("e8543a")
const GANCHO := Vector3(0.035, 0.5, 0.5)      # de dónde sale el cable del robot, en su pieza
const ALTO_FLOTA := 0.55                     # a qué altura queda quien cuelga de su cable

# Desde dónde se mira cada cosa: el ojo, adónde apunta y cuánto se abre la vista (grados).
const VISTAS := {
	"cuerpos": [Vector3(19, 9.5, 25), Vector3(-26.4, -11.4, -13), 11.0],
	"estela": [Vector3(15, 15, 37), Vector3(15, -9, -60)],
	"planeta": [Vector3(4, 10.5, 26), Vector3(150, -12, -78)]
}

# Los que quedaron a la deriva, según cuántos sean: cuánto se abre la vista para que entren, y
# dónde va cada uno (hacia la derecha, hacia arriba y hacia el fondo de lo que se mira).
const ABRE_CUERPOS := [11.0, 11.0, 13.0, 16.0, 19.0, 21.0, 23.0, 24.0, 26.0, 27.0, 27.0]
const DERIVA := [Vector3(0, 0, 0), Vector3(4.6, -1.5, 6), Vector3(-5.2, 1.3, 9), Vector3(8.8, 2.3, 14), Vector3(-9.6, -2.4, 4),
	Vector3(1.6, 4.0, 22), Vector3(-2.4, -4.4, 12), Vector3(13.2, -2.6, 20), Vector3(-13.6, 2.6, 24), Vector3(5.6, 5.4, 32)]

# Los perforadores enormes que vienen con el enjambre: a cuánto del frente, hacia qué costado y
# a qué altura, cuánto más grandes que el que cruzó la nave, hacia dónde van y su compás.
const ENORMES := [[10.0, -38.0, -12.0, 3.4, 0.5, 0.0], [34.0, 30.0, -17.0, 3.7, -0.4, 1.7], [78.0, -60.0, -26.0, 4.0, 0.6, 4.4], [104.0, 6.0, -50.0, 4.2, 0.2, 3.1],
	[128.0, 74.0, -24.0, 4.4, -0.6, 0.9], [190.0, -46.0, -44.0, 4.8, 0.34, 5.2], [250.0, 74.0, -62.0, 5.0, -0.3, 2.3]]
# A prueba: cuánto se achican todos, para que el que cruzó la nave siga pareciendo grande al lado de ellos.
# Con 1.0 vuelven a medir lo de antes (de tres a cinco veces aquel).
static var ENORME := 0.5

var t                                        # el tablero
var s: Dictionary = {}
var vista := ""                              # qué se está mirando a lo lejos, o "" si es el tablero
var revelado := true                         # ¿ya vieron lo que viene detrás? Al salir, todavía no
var tapada: Array = []                       # la casilla donde se acaba de abrir una grieta, hasta que se la muestra
var solo_la_nave := false                    # la primera imagen: el casco vacío, sin nadie encima
var _abre := 0.0                             # cuánto se abre la vista a lo lejos
var _k := 0.0                                # cuánto se levantó la vista
var _ojo := Vector3.ZERO
var _mira := Vector3.ZERO
var _piezas := {}
var _puestas := {}
var _cables := {}                            # id de una punta -> { nodo, malla, tira }
var _sombras := {}                           # id -> { nodo, mat }
var _cuerpos: Array = []                     # los que están a la deriva
var _enjambre: MultiMeshInstance3D
var _mat_enjambre: ShaderMaterial
var _masa: MeshInstance3D
var _enormes: Array = []                     # de a uno por pieza: { malla (muchas veces la misma), partes: [[cuál, qué parte]] }
var _mat_masa: ShaderMaterial
var _mat_planeta: ShaderMaterial
var _estrellas: MeshInstance3D
var _mat_estrellas: ShaderMaterial
var _marca: MeshInstance3D
var _pisa: ImageTexture
var _frente := -LEJOS
var _hora := 0.0
var _firma := 0


func _init(tablero) -> void:
	t = tablero
	visible = false


static func es_de(estado: Dictionary) -> bool:
	return estado.get("kind") == "casco"


func soltar() -> void:
	for n in get_children():
		remove_child(n)
		n.queue_free()
	_puestas.clear()
	_cables.clear()
	_sombras.clear()
	_cuerpos.clear()
	_enormes.clear()
	_enjambre = null
	_marca = null
	_firma = 0
	_k = 0.0
	vista = ""
	solo_la_nave = false
	s = {}


func poner_estado(estado: Dictionary) -> void:
	soltar()
	visible = es_de(estado)
	if not visible:
		return
	s = estado
	_cargar()
	_nave()
	_el_cielo()
	_el_enjambre()
	_a_la_deriva()
	_marca = MeshInstance3D.new()
	_marca.material_override = t._material(t.SH_SOBRE, t._tex_muros, 3)
	_marca.mesh = ArrayMesh.new()
	_marca.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_marca.extra_cull_margin = 1000.0
	add_child(_marca)
	_frente = _frente_meta()
	_mapa_de_pisos()
	sincronizar()


func _cargar() -> void:
	if not _piezas.is_empty():
		return
	for look in ["casco", "grietaCasco", "grietaSoldada", "chapaCasco", "boquete"]:
		_piezas[look] = _leer("casco", look)
	for look in ["mayor", "anilloMayor"]:
		_piezas[look] = _leer("huerta", look)
	_piezas["colaMayor"] = _leer("garganta", "colaMayor")
	_piezas["espuma"] = _leer("garganta", "espuma")


func _leer(carpeta: String, look: String) -> Dictionary:
	var raiz: Node = (load("res://art/%s/%s.glb" % [carpeta, look]) as PackedScene).instantiate()
	var malla = t._buscar_malla(raiz)
	var out := {"mesh": malla.mesh, "tex": t.textura3d("res://art/%s/%s.webp" % [carpeta, look])}
	raiz.free()
	return out


func _nodo(look: String, sombreador: Shader = SH_CASCO) -> Dictionary:
	var n := MeshInstance3D.new()
	n.mesh = _piezas[look].mesh
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat: ShaderMaterial = t._material(sombreador, _piezas[look].tex)
	n.material_override = mat
	add_child(n)
	return {"nodo": n, "mat": mat, "look": look}


func _nave() -> void:
	var n := _nodo("casco")
	n.nodo.extra_cull_margin = 100.0


# ---------- el fondo ----------

func _suelta(malla: Mesh, mat: Material) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = malla
	n.material_override = mat
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.extra_cull_margin = 16000.0
	add_child(n)
	return n


func _el_cielo() -> void:
	var azar := RandomNumberGenerator.new()
	azar.seed = 611
	var v := PackedVector3Array()
	var c := PackedColorArray()
	for i in 3600:
		var d := Vector3(azar.randfn(), azar.randfn(), azar.randfn()).normalized()
		if i % 3 == 0:                                   # una banda más tupida, inclinada
			d = (d - Vector3(0.34, 0.86, 0.38).normalized() * d.dot(Vector3(0.34, 0.86, 0.38).normalized()) * 0.84).normalized()
		v.append(d * 1500.0)
		var b := azar.randf()
		var tinte := Color(0.8, 0.88, 1.0).lerp(Color(1.0, 0.88, 0.74), azar.randf() * azar.randf())
		tinte.a = 0.16 + 0.84 * pow(b, 5.0)
		c.append(tinte)
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_COLOR] = c
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_POINTS, a)
	_mat_estrellas = ShaderMaterial.new()
	_mat_estrellas.shader = SH_ESTRELLAS
	_mat_estrellas.render_priority = -10
	_estrellas = _suelta(m, _mat_estrellas)

	var esfera := SphereMesh.new()
	esfera.radius = 150.0
	esfera.height = 300.0
	esfera.radial_segments = 96
	esfera.rings = 48
	_mat_planeta = ShaderMaterial.new()
	_mat_planeta.shader = SH_PLANETA
	_mat_planeta.set_shader_parameter("sol", Vector3(-0.42, 0.72, -0.5))      # corrido, para que la mitad quede de noche y se le vean los relámpagos
	_suelta(esfera, _mat_planeta).position = Vector3(560, -36, -250)


# Un bicho de lejos: el cuerpo, dos pares de patas y las alas, en unas pocas caras. Mira a +z.
static func _bichito() -> ArrayMesh:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var c := PackedColorArray()
	var cara := func(p: Vector3, q: Vector3, r: Vector3, col: Color) -> void:
		var nn := (q - p).cross(r - p).normalized()
		var medio := (p + q + r) / 3.0
		if nn.dot(medio) < 0.0:
			nn = -nn
		for x in [p, q, r]:
			v.append(x)
			n.append(nn)
			c.append(col)
	var quitina := Color("5b4180")
	var dorso := Color("8a63a6")
	for tramo in [[-0.75, 0.0, 0.26, 0.2], [0.0, 0.62, 0.2, 0.17]]:           # la panza y el pecho, dos rombos
		var a := Vector3(0, 0, tramo[0])
		var b := Vector3(0, 0, tramo[1])
		var m: float = (tramo[0] + tramo[1]) / 2.0
		var aro := [Vector3(tramo[2], 0, m), Vector3(0, tramo[3], m), Vector3(-tramo[2], 0, m), Vector3(0, -tramo[3], m)]
		for i in 4:
			var col: Color = dorso if i < 2 else quitina
			cara.call(a, aro[i], aro[(i + 1) % 4], col)
			cara.call(b, aro[i], aro[(i + 1) % 4], col)
	for lado in [-1.0, 1.0]:
		cara.call(Vector3(lado * 0.1, 0.12, 0.15), Vector3(lado * 0.95, 0.34, -0.25), Vector3(lado * 0.62, 0.2, -0.62), Color("a23c7c"))
		cara.call(Vector3(lado * 0.12, -0.05, 0.3), Vector3(lado * 0.6, -0.24, 0.72), Vector3(lado * 0.16, -0.08, 0.1), quitina)
		cara.call(Vector3(lado * 0.05, 0.05, 0.5), Vector3(lado * 0.16, 0.0, 0.58), Vector3(lado * 0.08, -0.02, 0.98), Color("e0a070"))
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_NORMAL] = n
	a[Mesh.ARRAY_COLOR] = c
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return m


func _el_enjambre() -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true                                    # sin esto, el color de las caras llega en negro
	mm.use_custom_data = true
	mm.mesh = _bichito()
	mm.instance_count = MUCHOS
	var azar := RandomNumberGenerator.new()
	azar.seed = 90210
	for i in MUCHOS:
		mm.set_instance_transform(i, Transform3D.IDENTITY)
		mm.set_instance_color(i, Color.WHITE)
		mm.set_instance_custom_data(i, Color(azar.randf(), azar.randf(), azar.randf(), azar.randf()))
	_mat_enjambre = ShaderMaterial.new()
	_mat_enjambre.shader = SH_ENJAMBRE
	_mat_enjambre.set_shader_parameter("sol", SOL)
	_enjambre = MultiMeshInstance3D.new()
	_enjambre.multimesh = mm
	_enjambre.material_override = _mat_enjambre
	_enjambre.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_enjambre.custom_aabb = AABB(Vector3(-900, -300, -900), Vector3(1800, 600, 1800))
	add_child(_enjambre)
	_la_masa()
	_los_enormes()


# Detrás de la corriente, lo demás: hasta donde alcanza la vista. Son madejas largas que se
# abren en abanico y se juntan todas en el mismo punto, detrás de la popa.
func _la_masa() -> void:
	var azar := RandomNumberGenerator.new()
	azar.seed = 4471
	var ruido := FastNoiseLite.new()
	ruido.seed = 12
	ruido.frequency = 0.0085
	ruido.fractal_octaves = 3
	var madejas := []
	for i in MADEJAS:
		var az := lerpf(-0.86, 0.86, (float(i) + azar.randf()) / MADEJAS)
		var el := azar.randf_range(-0.2, 0.09)
		var lejos := Vector3(sin(az) * cos(el), sin(el), -cos(az) * cos(el)) * azar.randf_range(620.0, 960.0)
		var medio := lejos * 0.42 + Vector3(azar.randfn(0.0, 60.0), azar.randfn(-12.0, 22.0), 0.0)
		madejas.append([lejos, medio, Vector3(azar.randfn(0.0, 7.0), -26.0 + azar.randfn(0.0, 5.0), -104.0), azar.randf_range(0.5, 1.35)])
	var v := PackedVector3Array()
	var c := PackedColorArray()
	var u := PackedVector2Array()
	while v.size() < POLVO + BRUMA:
		var bruma := v.size() < BRUMA                       # manchas grandes y casi transparentes: el bulto
		var k: Array = madejas[azar.randi() % MADEJAS]
		var e := pow(azar.randf(), 0.8)
		var p: Vector3 = (k[2] as Vector3).lerp(k[1], e).lerp((k[1] as Vector3).lerp(k[0], e), e)
		var grueso: float = lerpf(5.0, 21.0, e) * k[3]
		p += Vector3(azar.randfn(), azar.randfn() * 0.55, azar.randfn()) * grueso
		var junta := clampf(ruido.get_noise_3d(p.x, p.y * 2.4, p.z * 0.6) * 1.5 + 0.55, 0.0, 1.0)
		if azar.randf() > junta * junta * (1.0 if not bruma else 1.6):
			continue
		v.append(p)
		var b := azar.randf()
		var col := Color(0.35, 0.21, 0.47).lerp(Color(0.98, 0.56, 0.74), b * b * 0.8) * lerpf(1.0, 0.42, e)
		col.a = lerpf(0.5, 0.95, b)
		c.append(col)
		if bruma: c[-1] = Color(0.46, 0.17, 0.41, 0.075)
		u.append(Vector2(azar.randf(), b if not bruma else lerpf(14.0, 40.0, azar.randf())))
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_COLOR] = c
	a[Mesh.ARRAY_TEX_UV] = u
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_POINTS, a)
	_mat_masa = ShaderMaterial.new()
	_mat_masa.shader = SH_MASA
	_mat_masa.render_priority = -8
	_masa = _suelta(m, _mat_masa)
	_masa.position = Vector3(15, -4, 0)


# Todos los enormes con tres mallas repetidas: las cabezas, los anillos y las colas.
func _los_enormes() -> void:
	for look in ["mayor", "anilloMayor", "colaMayor"]:
		var partes := []
		for g in ENORMES.size():
			for i in Perforador.PARTES.size():
				if Perforador.PARTES[i][0] == look:
					partes.append([g, i])
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = _piezas[look].mesh
		mm.instance_count = partes.size()
		var mat := ShaderMaterial.new()
		mat.shader = SH_ENORME
		mat.set_shader_parameter("papel", _piezas[look].tex)
		mat.set_shader_parameter("sol", SOL)
		var n := MultiMeshInstance3D.new()
		n.multimesh = mm
		n.material_override = mat
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.custom_aabb = AABB(Vector3(-900, -300, -900), Vector3(1800, 600, 1800))
		add_child(n)
		_enormes.append({"nodo": n, "partes": partes})


# Por dónde pasa el cuerpo del enorme g, a cierta distancia de su cabeza: nada de lado a lado.
func _en_el_enorme(g: Array, atras: float) -> Vector3:
	var largo: float = g[3] * ENORME * Perforador.LARGO
	var c: float = _hora * 0.42 + g[5]
	var de_lado: float = sin(c - atras * 5.2 / largo) * largo * 0.13 * (0.35 + atras / largo)
	var baja: float = sin(c * 0.7 - atras * 3.6 / largo) * largo * 0.055
	var hacia := Vector3(sin(g[4]), 0.0, cos(g[4]))
	return Vector3(15.0 + g[1], g[2] + baja, _frente - g[0]) - hacia * atras + Vector3(hacia.z, 0.0, -hacia.x) * de_lado


func _mover_enormes() -> void:
	for e in _enormes:
		e.nodo.visible = revelado
		if not revelado:
			continue
		for k in e.partes.size():
			var g: Array = ENORMES[e.partes[k][0]]
			var i: int = e.partes[k][1]
			var m: float = g[3] * ENORME
			var a: float = Perforador.atras(i) * m
			var delante := (_en_el_enorme(g, a - 0.6 * m) - _en_el_enorme(g, a + 0.6 * m)).normalized()
			var arriba := Perforador.lomo(delante, Vector3.UP)
			var b := Basis(arriba.cross(delante), arriba, delante)
			e.nodo.multimesh.set_instance_transform(k, Transform3D(b.scaled_local(Vector3.ONE * Perforador.grueso(i) * m), _en_el_enorme(g, a)))


# Hasta dónde llega la corriente: se acerca con cada grieta que se cierra, y nunca a la popa. Es
# solo el fondo; no hay cuenta de turnos.
func _frente_meta() -> float:
	var cerradas: int = s.breaches.size() - Game.open_breaches(s).size()
	var falta := clampf(1.0 - 0.22 * cerradas, 0.2, 1.0)
	return -5.0 - (LEJOS - 5.0) * pow(falta, 1.25)


# Los que murieron en el espacio (se los llevó una racha, los barrió el perforador con la sala o
# los mandó lanzar el capitán): están ahí todo el capítulo, girando despacio.
func _a_la_deriva() -> void:
	var i := 0
	var mira: Vector3 = ((VISTAS.cuerpos[1] as Vector3) - (VISTAS.cuerpos[0] as Vector3)).normalized()
	var lado := mira.cross(Vector3.UP).normalized()
	for c in s.get("cuerpos", []).slice(0, DERIVA.size()):
		var pieza = t.pieza_de("veraCasco" if str(c.id) == "vera" else str(c.id))      # fuera de su sala, ella también lleva casco
		if pieza == null:
			continue
		var n := MeshInstance3D.new()
		n.mesh = pieza.mesh
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var mat: ShaderMaterial = t._material(t.SH_PIEZA, pieza.tex)
		mat.set_shader_parameter("niebla", Vector3(9000.0, 0.0, 0.0))
		t._con_niebla.pop_back()
		n.material_override = mat
		add_child(n)
		var d: Vector3 = DERIVA[i]
		var donde := Vector3(-25.6, -8.1, -13) + lado * d.x + lado.cross(mira) * d.y + mira * d.z
		_cuerpos.append({"nodo": n, "mat": mat, "en": donde, "eje": Vector3(0.5 + 0.3 * (i % 4), 1.0 - 0.4 * (i % 5), 0.7).normalized(), "fase": i * 2.1 + 0.8, "alto": float(pieza.alto)})
		i += 1


# ---------- lo que cambia en el casco ----------

func _mapa_de_pisos() -> void:
	var img := Image.create(int(s.w), int(s.h), false, Image.FORMAT_R8)
	for y in int(s.h):
		for x in int(s.w):
			img.set_pixel(x, y, Color.BLACK if Game.VACIO.has(Game.tile_at(s, x, y)) else Color.WHITE)
	_pisa = ImageTexture.create_from_image(img)


# Pone y saca lo que dicen las letras del mapa: las grietas, su soldadura, los boquetes de las
# salas perdidas y la espuma.
func sincronizar() -> void:
	if not visible:
		return
	var quedan := {}
	for y in int(s.h):
		for x in int(s.w):
			var look: String = {"(": "grietaCasco", ")": "grietaSoldada", "$": "espuma"}.get(str(s.tiles[y][x]), "")
			if tapada == [x, y]:
				look = "chapaCasco"
			if look != "":
				_puesta(quedan, str(Game.key(x, y)), look, Vector3(x + 0.5, 0, y + 0.5), 0.0 if (x + y) % 2 else PI)
	for g in s.get("tardias", []):                          # donde se va a abrir una, la chapa entera (la malla ahí no trae ninguna)
		if str(s.tiles[int(g.y)][int(g.x)]) != "$":
			_puesta(quedan, str(Game.key(int(g.x), int(g.y))), "chapaCasco", Vector3(int(g.x) + 0.5, 0, int(g.y) + 0.5), 0.0)
	for n in s.nidos:
		var b := _boquete(n)
		if b != Vector3.INF:
			_puesta(quedan, "nido-" + str(n.sala), "boquete", b, float(str(n.sala).length()))
	for k in _puestas.keys():
		if not quedan.has(k):
			_puestas[k].n.nodo.queue_free()
			_puestas.erase(k)
	_mapa_de_pisos()


# El medio del hueco que dejó una sala perdida; INF si no abre ninguno (la huerta ya está en la malla).
func _boquete(n: Dictionary) -> Vector3:
	for d in Data.chapter("chapter_casco").nests:
		if d.sala == n.sala and d.has("tiles"):
			var c := Vector3.ZERO
			for q in d.tiles:
				c += Vector3(q[0] + 0.5, 0, q[1] + 0.5)
			return c / d.tiles.size()
	return Vector3.INF


func _puesta(quedan: Dictionary, k: String, look: String, en: Vector3, giro: float) -> void:
	quedan[k] = true
	if _puestas.has(k) and _puestas[k].look == look:
		return
	if _puestas.has(k):
		_puestas[k].n.nodo.queue_free()
	var n := _nodo(look, t.SH_PIEZA if look == "espuma" else SH_CASCO)
	n.nodo.transform = Transform3D(Basis(Vector3.UP, giro if look == "boquete" else (giro if look != "espuma" else 0.0)), en)
	_puestas[k] = {"look": look, "n": n, "en": en, "k": 1.0, "giro": giro}


# Cuánto más alto o más bajo queda quien está en (x, y): quien flota, sobre el vacío.
func alto_en(x: int, y: int) -> float:
	return ALTO_FLOTA if Game.VACIO.has(Game.tile_at(s, x, y)) else INF


# ---------- en cada cuadro ----------

func poner(delta: float) -> void:
	if not visible:
		return
	_hora += delta
	_enjambre.visible = revelado
	_masa.visible = revelado
	var f: float = 1.0 if t.reduced else 1.0 - exp(-delta * 0.9)
	_frente += (_frente_meta() - _frente) * f
	if vista == "" and _k > 0.0:
		_k = 0.0 if t.reduced else maxf(0.0, _k - delta * t.speed / 1.15)
	_mat_enjambre.set_shader_parameter("hora", _hora)
	_mat_enjambre.set_shader_parameter("frente", _frente)
	_mat_enjambre.set_shader_parameter("cerca", 0.25 + 0.75 * (1.0 - clampf((-_frente - 5.0) / (LEJOS - 5.0), 0.0, 1.0)))
	_mat_enjambre.set_shader_parameter("punto", 2.0 * tan(deg_to_rad(t.FOV) / 2.0) / t._css.y)
	_mat_planeta.set_shader_parameter("hora", _hora)
	var punto: float = maxf(1.0, get_viewport().get_visible_rect().size.y * get_viewport().get_final_transform().get_scale().y / 620.0)
	_mat_masa.set_shader_parameter("hora", _hora)
	_mat_masa.set_shader_parameter("avance", clampf((_frente + LEJOS) / (LEJOS - 5.0), 0.0, 1.0))
	_mat_masa.set_shader_parameter("grande", punto)
	_mat_estrellas.set_shader_parameter("grande", punto)
	_estrellas.position = t._eye
	for c in _cuerpos:
		var giro := Basis(c.eje, _hora * 0.16 + c.fase)
		var en: Vector3 = c.en + Vector3(sin(_hora * 0.05 + c.fase), 0, cos(_hora * 0.04)) * 0.8
		c.nodo.transform = Transform3D(giro.scaled(Vector3.ONE * t.TALLA * 1.15), en - giro * Vector3(0, c.alto * 0.5, 0))
		c.mat.set_shader_parameter("luz", giro.transposed() * SOL.normalized())
	var late := 0.5 + 0.5 * sin(_hora * 2.3)
	for k in _puestas:
		var p: Dictionary = _puestas[k]
		if p.look == "grietaCasco":
			p.n.mat.set_shader_parameter("destello", 0.35 + 0.65 * late)
		elif p.look == "espuma":
			var b := Basis(Vector3.UP, 0.0).scaled(Vector3(1.0, maxf(0.05, p.k), 1.0))
			p.n.nodo.transform = Transform3D(b, p.en)
			p.n.mat.set_shader_parameter("luz", luz())
	_mover_enormes()
	_poner_cables()
	_marcar()


# De dónde les da la luz a las piezas: el sol, corrido un poco hacia la cámara para que no se
# pierdan las caras al girar.
func luz() -> Vector3:
	return (SOL.normalized() + t._luz_de_la_camara() * 0.55).normalized()


# Lo llama el tablero después de poner las piezas: su sombra, y a quien flota lo da vuelta.
func poner_piezas(visibles: Array) -> void:
	if not visible:
		return
	var hay := {}
	for it in visibles:
		var u: Dictionary = it.u
		var v: Dictionary = it.v
		if v.pieza == null:
			continue
		var flota: bool = t.flotando(u) or v.has("vuela")
		if flota:
			var c: float = _hora * 0.7 + float(str(u.id).hash() % 100)
			var medio := Vector3(0, v.pieza.alto * 0.5, 0)
			var giro := Basis(Vector3(0.6, 0.3, 0.74).normalized(), 0.5 + 0.35 * sin(c * 0.6) + float(v.get("vuela", 0.0)))
			var tr: Transform3D = v.cuerpo.transform
			tr.origin += medio - giro * medio + Vector3(0, 0.08 * sin(c), 0)
			tr.basis = giro * tr.basis
			v.cuerpo.transform = tr
			v.ficha.visible = false
			v.cuerpo.material_override.set_shader_parameter("luz", tr.basis.orthonormalized().transposed() * luz())
			continue
		if it.alpha < 0.6 or v.fall != null:
			continue
		hay[u.id] = true
		var so = _sombras.get(u.id)
		if so == null:
			var n := MeshInstance3D.new()
			n.mesh = v.cuerpo.mesh
			n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			n.extra_cull_margin = 4.0
			var mat := ShaderMaterial.new()
			mat.shader = SH_SOMBRA
			mat.set_shader_parameter("sol", SOL)
			mat.render_priority = 1
			n.material_override = mat
			add_child(n)
			so = {"nodo": n, "mat": mat}
			_sombras[u.id] = so
		so.nodo.visible = true
		so.nodo.transform = v.cuerpo.transform
		so.mat.set_shader_parameter("piso", v.hy)
		so.mat.set_shader_parameter("pisa", _pisa)
	for id in _sombras:
		if not hay.has(id):
			_sombras[id].nodo.visible = false


# ---------- los cables ----------

func _punta(id: String) -> Vector3:
	var v = t.views.get(id)
	if v == null or v.alpha < 0.5 or t.ocultos.has("player"):
		return Vector3.INF
	var c: Vector3 = v.cuerpo.transform * Vector3(0, (v.pieza.alto if v.pieza != null else 1.1) * 0.42, -0.12)
	return c


# El cable que lanza el robot, mientras dura: { de, a: a quién, k: cuánto le falta para llegarle (de 0 a 1) }.
var _lanza := {}

# Un tramo por cada pareja atada.
func _tramos() -> Array:
	var out := []
	for c in s.cuerdas:
		var ids: Array = c.ids.filter(func(id):
			var u = Game.unit_by_id(s, id)
			return u != null and u.alive and not u.escaped)
		if ids.size() == 2:
			out.append([str(ids[0]), str(ids[1])])
	return out


func _poner_cables() -> void:
	var quedan := {}
	for par in ([] if solo_la_nave else _tramos() + ([[str(_lanza.de), str(_lanza.a)]] if not _lanza.is_empty() else [])):
		var lanzado: bool = not _lanza.is_empty() and par == [str(_lanza.de), str(_lanza.a)]
		var p := _punta(par[0])
		var q := _punta(par[1])
		if lanzado and p != Vector3.INF and q != Vector3.INF:
			p = t.views[par[0]].cuerpo.transform * GANCHO
			q = p.lerp(q, float(_lanza.k))
		if p == Vector3.INF or q == Vector3.INF:
			continue
		var k: String = par[0] + "|" + par[1]
		quedan[k] = true
		if not _cables.has(k):
			var mat := ShaderMaterial.new()
			mat.shader = SH_CABLE
			_cables[k] = {"nodo": _suelta(ArrayMesh.new(), mat), "tira": 0.0}
		var o: Dictionary = _cables[k]
		var sujeta: bool = not lanzado and par.any(func(id): return t.flotando(Game.unit_by_id(s, id)))
		# cuánto le queda: con largo casillas de por medio, está tirante
		var da: float = float(s.cable.get("largo", Game.LARGO_CABLE))
		var flojo := clampf(1.0 - (absf(p.x - q.x) + absf(p.z - q.z)) / da, 0.0, 1.0) if not lanzado else float(_lanza.get("flojo", 0.3))
		var tirante: bool = flojo < 0.06
		if sujeta:
			flojo *= 0.2
		o.tira = move_toward(o.tira, 0.0, get_process_delta_time() * 1.6)
		var color := CABLE.lerp(TIRANTE, maxf(o.tira, (0.45 + 0.25 * sin(_hora * 4.0)) if sujeta else (0.35 if tirante else 0.0)))
		_tender(o.nodo.mesh, p, q, flojo, color, float(k.hash() % 60), o.tira)
	for k in _cables.keys():
		if not quedan.has(k):
			_cables[k].nodo.queue_free()
			_cables.erase(k)


# Un tirón en los cables de u.
func _tironear(id: String) -> void:
	for k in _cables:
		if id in str(k).split("|"):
			_cables[k].tira = 1.0


const SOMBRA := 0xff241c1a              # Color(0.1, 0.11, 0.14), en abgr

# Un cable de p a q. flojo: de 0 (tirante) a 1; sin peso no cuelga, se curva para cualquier lado.
func _tender(malla: ArrayMesh, p: Vector3, q: Vector3, flojo: float, color: Color, fase: float, tira: float) -> void:
	var d := q - p
	var largo := d.length()
	if largo < 0.05:
		malla.clear_surfaces()
		return
	d /= largo
	var lado := d.cross(Vector3.UP)
	lado = Vector3.RIGHT if lado.length() < 0.01 else lado.normalized()
	var arriba := lado.cross(d)
	const N := 22
	const CARAS := 5
	var pts := []
	for i in N + 1:
		var k := float(i) / N
		var sobre := sin(k * PI)
		var ancho := flojo * 0.62
		pts.append(p + d * largo * k
			+ lado * (sin(k * TAU * 1.5 + fase + _hora * 0.5) * ancho * sobre * 0.7 + sin(k * 40.0 + _hora * 50.0) * 0.05 * tira * sobre)
			+ arriba * ((0.24 * flojo + 0.1 * sin(_hora * 0.8 + fase)) * sobre * (0.4 + flojo) + sin(k * TAU + fase) * ancho * 0.25 * sobre))
	var v := PackedVector3Array()
	var c := PackedInt32Array()
	var sol := SOL.normalized()
	const R := 0.027
	for i in N:
		var a: Vector3 = pts[i]
		var b: Vector3 = pts[i + 1]
		for j in CARAS:
			var g0 := TAU * j / CARAS
			var g1 := TAU * (j + 1) / CARAS
			var n0 := lado * cos(g0) + arriba * sin(g0)
			var n1 := lado * cos(g1) + arriba * sin(g1)
			var tono := color * (0.34 + 0.8 * maxf(0.0, (n0 + n1).normalized().dot(sol)))
			if i % 5 == 0:
				tono = tono.lerp(Color("5c3f16"), 0.45)                 # las vueltas del trenzado
			var tinta := tono.to_abgr32()
			for x in [a + n0 * R, a + n1 * R, b + n1 * R, a + n0 * R, b + n1 * R, b + n0 * R]:
				v.append(x)
				c.append(tinta)
		# su sombra en el casco
		var sa := a - SOL / SOL.y * maxf(0.0, a.y)
		var sb := b - SOL / SOL.y * maxf(0.0, b.y)
		sa.y = 0.022
		sb.y = 0.022
		var w := (sb - sa).cross(Vector3.UP).normalized() * R if _hay_piso(sa) and _hay_piso(sb) else Vector3.ZERO
		if w == Vector3.ZERO:                                      # sin piso no hay sombra: triángulos sin superficie
			sb = sa
		for x in [sa - w, sa + w, sb + w, sa - w, sb + w, sb - w]:
			v.append(x)
			c.append(SOMBRA)
	# Siempre son los mismos puntos: la malla se hace una vez, y después se le corren.
	if malla.get_surface_count() == 0:
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = v
		var colores := PackedColorArray()
		colores.resize(v.size())
		arr[Mesh.ARRAY_COLOR] = colores
		malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, Mesh.ARRAY_FLAG_USE_DYNAMIC_UPDATE)
	else:
		malla.surface_update_vertex_region(0, 0, v.to_byte_array())
	malla.surface_update_attribute_region(0, 0, c.to_byte_array())


func _hay_piso(p: Vector3) -> bool:
	var c := Game.tile_at(s, floori(p.x), floori(p.z))
	return c != "" and not Game.VACIO.has(c) and not Data.GRIP.has(c)


# Las casillas donde caería la espuma (tunel.pared: lo pone main.gd, en este capítulo también).
var atado = null                         # [x, y, largo] mientras se mueve a alguien atado: hasta dónde lo deja llegar el cable

func _marcar() -> void:
	var pared = t.tunel.pared
	var puede = t.hl.move if atado != null else null
	var firma := hash([pared, atado, null if puede == null else puede.size()])
	if firma == _firma:
		return
	_firma = firma
	var b := Terreno.Buf.new()
	if pared != null:
		var g = Game.breach_at(s, pared[0][0], pared[0][1])
		t.tunel.marcar_pared(b, pared.size() == 1 and g != null and g.open)
	if atado != null and puede != null:                        # donde podría dar un paso más si no fuera por el cable
		var dentro := func(x: int, y: int) -> bool: return absi(x - int(atado[0])) + absi(y - int(atado[1])) <= int(atado[2])
		var frena := func(x: int, y: int) -> bool: return not dentro.call(x, y) and Game.walkable(s, x, y)
		var hilo := Color(CABLE, 0.95)
		for y in int(s.h):
			for x in int(s.w):
				if not dentro.call(x, y) or not puede.has(Game.key(x, y)):
					continue
				if frena.call(x, y - 1): t._rect(b, x, y, 0.0, 0.0, 1.0, 0.09, 0.05, hilo)
				if frena.call(x, y + 1): t._rect(b, x, y, 0.0, 0.91, 1.0, 1.0, 0.05, hilo)
				if frena.call(x - 1, y): t._rect(b, x, y, 0.0, 0.0, 0.09, 1.0, 0.05, hilo)
				if frena.call(x + 1, y): t._rect(b, x, y, 0.91, 0.0, 1.0, 1.0, 0.05, hilo)
	t._poner(_marca, b)


# ---------- la vista ----------

# Lo llama el tablero al final de _update_camera.
func camara() -> void:
	if not visible:
		return
	var cam: Camera3D = t._camara
	cam.far = 2600.0
	cam.fov = t.FOV
	if _k <= 0.0:
		return
	var k := smoothstep(0.0, 1.0, _k)
	var meta0: Vector3 = Vector3(t.cam.x, t.TARGET_Y, t.cam.z)
	var ojo: Vector3 = t._eye.lerp(_ojo, k)
	var lejos: Vector3 = (_mira - _ojo).normalized() * float(t._dist) + _ojo
	var mira: Vector3 = meta0.lerp(lejos, k)
	cam.near = lerpf(cam.near, 0.6, k)
	cam.fov = lerpf(t.FOV, _abre, k)
	cam.look_at_from_position(ojo, mira, Vector3.UP)
	t._eye = ojo
	t._fwd = (mira - ojo).normalized()
	t._side = Vector2(-t._fwd.z, t._fwd.x).normalized()


# Levanta la vista hacia algo que está lejos y espera a verlo.
func mirar(que: String) -> void:
	if not VISTAS.has(que) or vista == que:
		return
	var de := [_ojo, _mira]
	var habia: float = _k if vista != "" else 0.0
	vista = que
	if que == "estela":
		revelado = true
	var a: Array = VISTAS[que]
	var abre: float = a[2] if a.size() > 2 else t.FOV
	if que == "cuerpos":
		abre = ABRE_CUERPOS[mini(_cuerpos.size(), ABRE_CUERPOS.size() - 1)]
	if habia <= 0.0:
		_abre = abre
		_ojo = a[0]
		_mira = a[1]
		var k0 := _k
		var sube := func(k: float) -> void: _k = lerpf(k0, 1.0, k)
		await t.tween(1900, sube)
	else:
		var d0: Vector3 = (de[1] - de[0]).normalized()
		var d1: Vector3 = (a[1] - a[0]).normalized()
		var abre0 := _abre
		var gira := func(k: float) -> void:
			var e := smoothstep(0.0, 1.0, k)
			_ojo = (de[0] as Vector3).lerp(a[0], e)
			_abre = lerpf(abre0, abre, e)
			_mira = _ojo + d0.slerp(d1, e) * 100.0
		await t.tween(2100, gira)
	await t.pause(500)


func bajar_la_vista() -> void:
	vista = ""


# ---------- animaciones ----------

func _saltan(en: Vector3, n: int, colores: Array, fuerza: float = 1.0) -> void:
	for i in n:                                             # sin peso y sin aire: salen derecho y no caen
		var d := Vector3(randf() - 0.5, randf() * 0.5, randf() - 0.5).normalized() * (0.0006 + randf() * 0.0016) * fuerza
		t._fx.append({"type": "dot", "x": en.x, "y": en.y, "z": en.z, "vx": d.x, "vy": d.y, "vz": d.z, "g": 0.0,
			"color": colores[i % colores.size()], "t0": t._ahora() + randf() * 60.0, "dur": 520.0 + randf() * 520.0, "size": 0.03 + randf() * 0.05, "spin": randf() * 5})


# Un golpe lo manda lejos y sigue sobre el casco: se despega, pasa por encima de lo que haya en
# el camino y vuelve a tocar chapa. ev: { id, x, y, from }.
func anim_corre(ev: Dictionary) -> void:
	var v = t.views.get(ev.id)
	if v == null:
		return
	var de := Vector2(ev.from[0], ev.from[1])
	var a := Vector2(ev.x, ev.y)
	var largo := maxf(1.0, de.distance_to(a))
	var h0: float = v.hy
	var h1: float = t.stand(int(ev.x), int(ev.y))
	t._son("empuje", -3.0)
	_saltan(Vector3(de.x + 0.5, h0 + 0.1, de.y + 0.5), 5, [Color("ffe2a8"), Color("ffffff")], 0.7)
	v["vuela"] = 0.0
	var paso := func(k: float) -> void:
		var e := 1.0 - pow(1.0 - k, 2.0)
		v.x = lerpf(de.x, a.x, e)
		v.y = lerpf(de.y, a.y, e)
		v.hy = lerpf(h0, h1, e) + sin(PI * k) * (0.18 + 0.12 * largo)
		v.vuela = -0.35 * largo * sin(PI * k) * (1.0 - 0.4 * k) - 0.5 * (1.0 - k)
	await t.tween(190.0 + 75.0 * largo, paso)
	v.erase("vuela")
	t.place(ev.id, int(ev.x), int(ev.y))
	t._son("apoya", -5.0)
	if largo > 2.0:
		t.shake(70)


# Un golpe lo saca de la nave. ev: { id, x, y, from, cable }. Con alguien que lo sostenga,
# queda flotando adonde lo mandó el golpe; sin nadie sigue de largo y se pierde.
func anim_despedido(ev: Dictionary) -> void:
	var v = t.views.get(ev.id)
	if v == null:
		return
	t._son("empuje")
	var de := Vector2(ev.from[0], ev.from[1])
	var a := Vector2(ev.x, ev.y)
	var d := (a - de).normalized()
	var lejos := maxf(1.0, de.distance_to(a))
	var h0: float = v.hy
	v["vuela"] = 0.0
	_saltan(Vector3(de.x + 0.5, h0 + 0.1, de.y + 0.5), 8, [Color("ffe2a8"), Color("ffffff")], 0.8)
	if ev.cable:
		var sale := func(k: float) -> void:
			var e := 1.0 - pow(1.0 - k, 2.4)
			v.x = lerpf(de.x, a.x, e)
			v.y = lerpf(de.y, a.y, e)
			v.ox = d.x * 0.3 * e
			v.oz = d.y * 0.3 * e
			v.hy = lerpf(h0, ALTO_FLOTA, e) + 0.6 * sin(PI * k)
			v.vuela = -1.4 * (1.0 - e)
		await t.tween(420.0 + 90.0 * lejos, sale)
		if not ev.get("robot", false):                             # el tirón del cable. Quien salió solo no va atado: se queda girando
			_tironear(str(ev.id))
			t._son("tiron")
			t.shake(140)
		v.erase("vuela")
		await t.pause(200)
		return
	var largo := func(k: float) -> void:
		var e := k * (lejos + 5.5)
		v.x = de.x + d.x * e
		v.y = de.y + d.y * e
		v.hy = h0 + k * 1.1 - k * k * 2.2
		v.vuela = k * 5.0
		v.alpha = clampf((1.0 - k) * 2.6, 0.0, 1.0)
	await t.tween(950, largo)
	v.alpha = 0.0
	v.erase("vuela")


# El cable se tensa de golpe y arrastra por la chapa a quien sostiene al que salió. ev: { id, by,
# x, y, from }. Si no lo mueve (está en la zanja, o ya en el borde), solo da el tirón.
func anim_tiron(ev: Dictionary) -> void:
	var v = t.views.get(ev.id)
	var w = t.views.get(ev.by)
	if v == null or w == null:
		return
	var de := Vector2(ev.from[0], ev.from[1])
	var a := Vector2(ev.x, ev.y)
	var largo := de.distance_to(a)
	var hacia := (Vector2(w.x, w.y) - de).normalized()
	var h0: float = v.hy
	var h1: float = t.stand(int(ev.x), int(ev.y))
	_tironear(str(ev.id))
	t._son("tiron", -2.0, 1.1)
	if largo < 0.5:
		await t.tween(320.0, func(k: float) -> void:
			var e := sin(PI * k) * (1.0 - k)
			v.ox = hacia.x * 0.22 * e
			v.oz = hacia.y * 0.22 * e)
		v.ox = 0.0
		v.oz = 0.0
		return
	_saltan(Vector3(de.x + 0.5, h0 + 0.05, de.y + 0.5), 6, [Color("ffe2a8"), Color("ffffff")], 0.5)
	v["vuela"] = 0.0
	await t.tween(230.0 + 130.0 * largo, func(k: float) -> void:
		var e := 1.0 - pow(1.0 - k, 2.2)
		v.x = lerpf(de.x, a.x, e)
		v.y = lerpf(de.y, a.y, e)
		v.hy = lerpf(h0, h1, e) + 0.1 * absf(sin(PI * 2.0 * k)) * (1.0 - k)      # las botas, a los saltos por la chapa
		v.vuela = -0.3 * sin(PI * k))
	v.erase("vuela")
	t.place(ev.id, int(ev.x), int(ev.y))
	t._son("apoya", -4.0)
	t.shake(60)


# El robot gira hacia quien flota y le lanza el cable, que se desenrolla hasta engancharlo.
func _lanza_el_cable(r: Dictionary, v: Dictionary, ev: Dictionary) -> void:
	r.face = atan2(v.x - r.x, v.y - r.y)
	await t.pause(180)
	t._son("empuje", -6.0, 1.4)
	_lanza = {"de": str(ev.by), "a": str(ev.id), "k": 0.0, "flojo": 0.35}
	var lejos := Vector2(v.x - r.x, v.y - r.y).length()
	await t.tween(260.0 + 70.0 * lejos, func(k: float) -> void:
		_lanza.k = 1.0 - pow(1.0 - k, 2.0)
		_lanza.flojo = 0.35 * (1.0 - k * k))
	_tironear(str(ev.id))


# La espuma de repuesto: pasa del robot a quien la recarga. ev: { id, by, n }.
func anim_recarga(ev: Dictionary) -> void:
	var v = t.views.get(ev.id)
	var r = t.views.get(ev.by)
	if v == null or r == null:
		return
	v.face = atan2(r.x - v.x, r.y - v.y)
	t._son("espuma", -4.0, 1.2)
	for i in 3:
		_saltan(Vector3(lerpf(r.x, v.x, 0.35 + 0.15 * i) + 0.5, 0.55, lerpf(r.y, v.y, 0.35 + 0.15 * i) + 0.5), 5, [Color("f6b9cf"), Color("ffe6ee")], 0.35)
		await t.pause(150)
	v.face = null


# Vuelve al casco quien colgaba. ev: { id, by, x, y }.
func anim_recoge(ev: Dictionary) -> void:
	var v = t.views.get(ev.id)
	if v == null:
		return
	var r = t.views.get(ev.by) if str(ev.by) != "" and Game.unit_by_id(s, ev.by).has("robot") else null
	if r != null:
		await _lanza_el_cable(r, v, ev)
	t._son("tiron", -4.0, 0.8)
	var de := [v.x, v.y, v.ox, v.oz, v.hy]
	var piso: float = t.stand(int(ev.x), int(ev.y))
	v["vuela"] = 0.0
	var vuelve := func(k: float) -> void:
		var e := smoothstep(0.0, 1.0, k)
		v.x = lerpf(de[0], float(ev.x), e)
		v.y = lerpf(de[1], float(ev.y), e)
		v.ox = de[2] * (1.0 - e)
		v.oz = de[3] * (1.0 - e)
		v.hy = lerpf(de[4], piso, e) + 0.5 * sin(PI * e)
		v.vuela = -0.5 * e
	await t.tween(820, vuelve)
	v.erase("vuela")
	v.hy = piso
	_lanza = {}
	if r != null:
		r.face = null
	t._son("apoya")
	t.shake(80)
	await t.pause(160)


# Se perdió quien lo sujetaba: se aleja girando. ev: { id }.
func anim_se_pierde(ev: Dictionary) -> void:
	var v = t.views.get(ev.id)
	if v == null or v.alpha <= 0.0:
		return
	var de := Vector3(v.x, v.hy, v.y)
	var d := Vector3(v.ox, 0, v.oz)
	d = Vector3(0, 0, -1) if d.length() < 0.01 else d.normalized()
	v["vuela"] = 0.0
	var paso := func(k: float) -> void:
		v.x = de.x + d.x * k * 7.0
		v.y = de.z + d.z * k * 7.0
		v.hy = de.y - k * k * 2.6
		v.vuela = k * 3.4
		v.alpha = clampf((1.0 - k) * 2.4, 0.0, 1.0)
	await t.tween(1700, paso)
	v.alpha = 0.0
	v.erase("vuela")


# Suben varios por el mismo costado, casi a la vez.
func anim_suben(grupo: Array) -> void:
	t._son("enjambre", -3.0)
	var van := []
	for i in grupo.size():
		van.append(false)
		var sube := func(n: int) -> void:
			await anim_sube(grupo[n])
			van[n] = true
		sube.call(i)
	while van.has(false):
		await t.get_tree().process_frame


# Uno más que sube: por el borde, o por el boquete de una sala perdida.
func anim_sube(ev: Dictionary) -> void:
	var u = Game.unit_by_id(s, ev.id)
	if u == null:
		return
	var v: Dictionary = t.add_view(u)
	v["sube"] = true                                         # su cartel no se ve hasta que asoma
	var de := Vector3(ev.x, -2.4, ev.y)
	if ev.has("nido"):
		for n in s.nidos:
			if n.sala == ev.nido:
				var c := _boquete(n)
				de = Vector3(c.x - 0.5, -0.8, c.z - 0.5) if c != Vector3.INF else Vector3(4.0, -1.6, 14.5)
	else:                                                    # del vacío más cercano
		var lejos := 99
		for y in range(-1, int(s.h) + 1):
			for x in range(-1, int(s.w) + 1):
				var d := absi(x - int(ev.x)) + absi(y - int(ev.y))
				if d < lejos and (Game.tile_at(s, x, y) in ["", "/"]):
					lejos = d
					de = Vector3(x, -2.4, y)
	var h1: float = t.stand(int(ev.x), int(ev.y))
	var paso := func(k: float) -> void:
		var e := smoothstep(0.0, 1.0, k)
		v.x = lerpf(de.x, float(ev.x), smoothstep(0.25, 1.0, k))
		v.y = lerpf(de.z, float(ev.y), smoothstep(0.25, 1.0, k))
		v.hy = lerpf(de.y, h1, minf(1.0, e * 1.6)) + 0.3 * sin(PI * smoothstep(0.4, 1.0, k))
		v.alpha = minf(1.0, k * 3.0)
		if k > 0.7: v.erase("sube")
	await t.tween(520, paso)
	v.erase("sube")
	v.x = float(ev.x)
	v.y = float(ev.y)
	v.hy = h1
	v.alpha = 1.0


# La espuma: un chorro, y la pared que se hincha y queda dura. ev: { id, tiles, breach }.
func anim_espuma(ev: Dictionary) -> void:
	t._son("espuma")
	var v = t.views.get(ev.id)
	var nuevas := []
	for c in ev.tiles:
		nuevas.append(Vector3(c[0] + 0.5, 0.2, c[1] + 0.5))
	if v != null:
		var de := Vector3(v.x + 0.5, v.hy + 0.75, v.y + 0.5)
		for i in 46:
			var a: Vector3 = nuevas[i % nuevas.size()] + Vector3((randf() - 0.5) * 0.7, 0, (randf() - 0.5) * 0.7)
			var dur := 300.0 + randf() * 120.0
			t._fx.append({"type": "dot", "x": de.x, "y": de.y, "z": de.z, "vx": (a.x - de.x) / dur, "vy": (a.y - de.y) / dur + 0.0012, "vz": (a.z - de.z) / dur,
				"color": t.tunel.ESPUMA if i % 3 else Color("f6dedf"), "t0": t._ahora() + i * 9.0, "dur": dur, "size": 0.05 + randf() * 0.05, "spin": randf() * 6})
	await t.pause(330)
	if int(ev.breach) >= 0:
		return
	sincronizar()
	var crecen := []
	for c in ev.tiles:
		var p = _puestas.get(str(Game.key(c[0], c[1])))
		if p != null:
			p.k = 0.05
			crecen.append(p)
	var hincha := func(k: float) -> void:
		for p in crecen:
			p.k = 1.0 + 0.12 * sin(PI * minf(1.0, k * 1.3)) if k > 0.75 else maxf(0.05, k / 0.75)
	await t.tween(460, hincha)
	for p in crecen:
		p.k = 1.0
	await t.pause(160)


# La chapa cede y se abre una grieta más.
func anim_cede(ev: Dictionary) -> void:
	var c := Vector3(ev.x + 0.5, 0.1, ev.y + 0.5)
	t._son("temblor")
	t.shake(700)
	for i in 5:
		t.puff(c.x + (randf() - 0.5) * 1.4, 0.1, c.z + (randf() - 0.5) * 1.4, 2, 0.6, Color("aab0bb"))
		await t.pause(130)
	t._son("revienta")
	t.shake(420)
	tapada = []
	sincronizar()
	for i in 34:                                            # el aire de adentro sale con chispas
		var a := randf() * TAU
		var sp := 0.0008 + randf() * 0.0026
		t._fx.append({"type": "dot", "x": c.x + (randf() - 0.5) * 0.7, "y": c.y, "z": c.z + (randf() - 0.5) * 0.3,
			"vx": cos(a) * sp, "vy": 0.002 + randf() * 0.0035, "vz": sin(a) * sp,
			"color": Color("ffd98a") if i % 3 else Color("ffffff"), "t0": t._ahora(), "dur": 420.0 + randf() * 380.0, "size": 0.05, "spin": randf() * 3})
	t.puff(c.x, 0.3, c.z, 10, 1.6, Color("d5dbe6"))
	await t.pause(620)


func anim_deshace(tiles: Array) -> void:
	var bajan := []
	for c in tiles:
		var p = _puestas.get(str(Game.key(c[0], c[1])))
		if p != null and p.look == "espuma":
			bajan.append(p)
	if not bajan.is_empty():
		var hunde := func(k: float) -> void:
			for p in bajan:
				p.k = 1.0 - 0.95 * k
		await t.tween(420, hunde)
	sincronizar()
