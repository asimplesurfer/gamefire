extends Node3D
# La nave que gira (los capítulos con kind "sacudida"): las cinco salas en cruz vistas de frente, las
# compuertas, los racimos, lo atornillado y cómo se cae lo demás. Lo usa tablero.gd, que pone las piezas
# y los resaltes.
#
# En este capítulo el tablero no es un plano: cada casilla (x, y) es de una cara de una sala (ver
# core/cruz.gd). marco(x, z) dice cómo se lleva al mundo lo que se dibujaría sobre el plano en esa
# casilla: el tablero lo aplica a las piezas, a los resaltes y a los carteles (mundo), y lo demás queda
# igual que en los otros capítulos.
#
# La cámara: de cerca mira una franja (un piso) desde arriba, y no se dibuja lo que le queda encima
# (techo); al alejarse baja y se ve la cruz entera.

const Game = preload("res://src/core/game.gd")
const Cruz = preload("res://src/core/cruz.gd")
const Terreno = preload("res://src/render/terreno.gd")
const SH_SALA := preload("res://src/render/shaders/sala.gdshader")
const SH_VELO := preload("res://src/render/shaders/sala_velo.gdshader")
const SH_PLANETA := preload("res://src/render/shaders/planeta.gdshader")

const EJE := Vector3(11.5, 3.5, 0.0)          # por dónde pasa el eje del giro
const ANCHO := 23.0                           # las tres salas del medio
const FONDO := 12.0
const GRUESO := 1.0                           # los mamparos y el casco
# Lo que tapa a quien esté debajo: [altura de arriba, de qué x, a qué x, si la atraviesa el pozo]. El
# techo de la sala de arriba, su piso con el casco de las dos de al lado, y el piso del medio.
const LOSAS := [[16.0, 7.0, 16.0, false], [8.0, -1.0, 24.0, true], [0.0, -1.0, 24.0, true]]
const CERCA := 0.84                           # cuánto mira hacia abajo la cámara sobre un piso: 48°
const LEJOS := 0.46                           # y con la cruz entera: 26°
const ASOMA := 0.46                           # cuánto se corre la cámara para ver de frente una pared del costado

# La chapa de cada sala, y su luz.
const TINTE := [Color("47627c"), Color("77674c"), Color("5d5478"), Color("47695c"), Color("5c6775")]
const LUZ := [Color("6cb8ff"), Color("ffb964"), Color("bba0ff"), Color("72e3b6"), Color("e4eefb")]
const CASCO := Color("232a34")
const CORTE := Color("3c4654")
const AMBAR := Color("ffb02e")
const ROJO := Color("ff5138")

var t                                         # el tablero
var s: Dictionary = {}
var nave: Node3D                              # todo lo que gira
var _marcos := {}                             # bloque -> Transform3D
var _mats := []                               # los materiales de la nave, para avisarles el techo y la alarma
var _modelos := {}                            # nombre -> [{ mesh, mat, xf, nombre }]
var _hojas := {}                              # sala -> [hoja, hoja], y cuánto está abierta (_abre)
var _abre := {}
var _ruedas := {}                             # manivela -> nodo de la rueda
var _mat_velo: ShaderMaterial
var _cartelas: MeshInstance3D                 # las que atan un casco con el otro, en los rincones de la cruz
var _trama: MeshInstance3D                    # los mamparos transparentados: la misma malla de las salas
var _velo := Vector4.ZERO
var _zocalos: MeshInstance3D                  # y lo que queda de ellos al ras del piso
var _zocalos_de := -99
var _fijos := []                              # lo atornillado: [nodo, sala, cara]
var _firma_fijos := 0
var _bultos := {}                             # id -> nodo: la carga suelta
var _agarres: Node3D
var _firma_agarres := 0
var _grupos := {}                             # sala -> { nodo, suelto }
var _avisos: MeshInstance3D                   # las flechas del pasillo, en el mundo
var _firma_avisos := 0
var _fondos := []                             # las paredes de atrás: se abren al final
var _planeta: MeshInstance3D
var _mat_planeta: ShaderMaterial
var _techo := 1000.0
var _sirena := 0.0
var _nivel := 0                               # el piso que se mira: -8, 0 u 8
var girando := false
var de_punta := 0.0                           # al final: 0 a 1
var alto := 1.1                               # a qué altura apunta la cámara
var _g := 0                                   # cómo está girada, a la vista: las reglas van adelante de lo que se cuenta
var _abiertas := {}                           # y qué compuertas se ven abiertas
var _asomada := false                         # se corrió sola: vuelve sola
var _era_entera := false
var _plano = null                             # la cámara que mira a alguien de cerca (ver primer_plano), y cuánto de ella
var _plano_k := 0.0
var _hora := 0.0
var rumbo := 0                                # el que se está por elegir en el timón; 0, el que está puesto
var _caidas := {}                             # a quién le va a doler el próximo giro, y cuánto (ver caidas)
var _firma_caidas := 0


func _init(tablero) -> void:
	t = tablero
	visible = false


static func es_de(estado: Dictionary) -> bool:
	return estado.get("kind", "") == "sacudida"


# ---------- del tablero al mundo ----------

# De qué cara es lo que está en (x, z) del plano: la más cercana, para lo que se sale un poco.
static func _bloque(x: float, z: float) -> Vector2i:
	if z >= Cruz.MUROS - 3:
		return Vector2i(clampi(floori((x + 3.0) / 13.0), 0, 4), clampi(floori((z - Cruz.MUROS + 3.0) / 18.0) + 1, 1, 3))
	return Vector2i(-1 - clampi(floori((z + 3.0) / 18.0), 0, 2), 0)


func marco(x: float, z: float) -> Transform3D:
	var b := _bloque(x, z)
	if not _marcos.has(b):
		_marcos[b] = _marco_de(b)
	return _marcos[b]


static func _marco_de(b: Vector2i) -> Transform3D:
	if b.y == 0:
		var franja := -1 - b.x
		return Transform3D(Basis(), Vector3(0, [Cruz.PASO, 0, -Cruz.PASO][franja], -18.0 * franja))
	var q := b.x
	var p := b.y
	var base := Basis(Vector3.BACK, p * PI / 2.0)
	# el principio del carril 0 de esa cara, adelante... y de dónde sale en el plano
	var n := float(Cruz.N)
	var esquina: Vector3 = Vector3(Cruz.COLUMNA[q], Cruz.nivel(q), 0) + [Vector3.ZERO, Vector3(n, 0, 0), Vector3(n, n, 0), Vector3(0, n, 0)][p]
	var plano := Vector3(13.0 * q, 0, Cruz.MUROS + (p - 1) * 18.0)
	return Transform3D(base, esquina - base * plano)


func mundo(x: float, h: float, z: float) -> Vector3:
	return marco(x, z) * Vector3(x, h, z)


# El centro de una casilla.
func centro(x: int, y: int, h: float = 0.0) -> Vector3:
	return mundo(x + 0.5, h, y + 0.5)


# Un lugar de la nave (sala, cara, carril y fondo), en la nave sin girar.
static func _en_la_nave(r: int, f: int) -> Transform3D:
	var base := Basis(Vector3.BACK, f * PI / 2.0)
	var n := float(Cruz.N)
	var q := Cruz.ahora(r, 0)
	var esquina: Vector3 = Vector3(Cruz.COLUMNA[q], Cruz.nivel(q), 0) + [Vector3.ZERO, Vector3(n, 0, 0), Vector3(n, n, 0), Vector3(0, n, 0)][f]
	return Transform3D(base, esquina)


static func _giro(angulo: float) -> Transform3D:
	var b := Basis(Vector3.BACK, angulo)
	return Transform3D(b, EJE - b * EJE)


# ---------- armar ----------

func soltar() -> void:
	for n in get_children():
		remove_child(n)
		n.queue_free()
	_marcos.clear()
	_mats.clear()
	_modelos.clear()
	_hojas.clear()
	_abre.clear()
	_ruedas.clear()
	_grupos.clear()
	_bultos.clear()
	_fijos.clear()
	_firma_fijos = 0
	_zocalos = null
	_zocalos_de = -99
	_velo = Vector4.ZERO
	_fondos.clear()
	_firma_agarres = 0
	_firma_avisos = 0
	_agarres = null
	_avisos = null
	_planeta = null
	nave = null
	girando = false
	de_punta = 0.0
	_techo = 1000.0
	_plano = null
	_plano_k = 0.0
	_asomada = false
	s = {}


func poner_estado(estado: Dictionary) -> void:
	var misma: bool = visible and es_de(estado) and nave != null and de_punta == 0.0
	if not misma:
		soltar()
	visible = es_de(estado)
	if not visible:
		return
	s = estado
	girando = false
	if not misma:
		nave = Node3D.new()
		add_child(nave)
		_salas()
		_muebles()
		_compuertas()
		_racimos()
		_zocalos = _nodo(ArrayMesh.new(), _mat(), self)
		_avisos = MeshInstance3D.new()
		_avisos.mesh = ArrayMesh.new()
		_avisos.material_override = t._material(t.SH_SOBRE, t._tex_muros, 1)
		_avisos.extra_cull_margin = 1000.0
		add_child(_avisos)
	_g = s.giro
	nave.transform = _giro(_g * PI / 2.0)
	_nivel = 0
	for c in s.racimos:
		_grupos[int(c.r)].nodo.visible = c.vivo
	for r in range(4):
		if not s.racimos.any(func(c): return int(c.r) == r):
			_grupos[r].nodo.visible = false
		_abre[r] = 1.0 if Game.hatch_open(s, r) else 0.0
	al_dia()
	sincronizar()


# Cuando ya se contó todo: lo que se ve es lo que dicen las reglas.
func al_dia() -> void:
	if not visible: return
	_g = s.giro
	if not girando: nave.transform = _giro(_g * PI / 2.0)
	_abiertas.clear()
	for r in range(4):
		if Game.hatch_open(s, r): _abiertas[r] = true
	for c in s.racimos: _grupos[int(c.r)].nodo.visible = c.vivo
	_firma_avisos = 0


func _mat(prende: bool = false) -> ShaderMaterial:
	var m: ShaderMaterial = t._material(SH_SALA, null)
	if prende: m.set_shader_parameter("prende", 1.0)
	_mats.append(m)
	return m


# Una malla que se va armando por cuadriláteros: p, las cuatro esquinas vistas de frente, en el orden de
# las agujas del reloj; uv, en casillas; clase, lo que dice el sombreador en COLOR.a.
class Malla:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var c := PackedColorArray()
	var uv := PackedVector2Array()
	var uv2 := PackedVector2Array()

	func quad(p: Array, normal: Vector3, col: Color, clase: float = 0.5, u: Array = [], borde: Array = []) -> void:
		var k := Color(col.r, col.g, col.b, clase)
		for i in [0, 1, 2, 0, 2, 3]:
			v.append(p[i])
			n.append(normal)
			c.append(k)
			uv.append(u[i] if not u.is_empty() else Vector2.ZERO)
			uv2.append(Vector2(borde[i], 0) if not borde.is_empty() else Vector2(9, 0))

	# una caja, con sus seis caras
	func caja(a: Vector3, b: Vector3, col: Color, clase: float = 0.5) -> void:
		var o := [Vector3(a.x, a.y, a.z), Vector3(b.x, a.y, a.z), Vector3(b.x, b.y, a.z), Vector3(a.x, b.y, a.z), Vector3(a.x, a.y, b.z), Vector3(b.x, a.y, b.z), Vector3(b.x, b.y, b.z), Vector3(a.x, b.y, b.z)]
		quad([o[7], o[6], o[5], o[4]], Vector3.BACK, col, clase)
		quad([o[2], o[3], o[0], o[1]], Vector3.FORWARD, col, clase)
		quad([o[3], o[2], o[6], o[7]], Vector3.UP, col, clase)
		quad([o[0], o[4], o[5], o[1]], Vector3.DOWN, col, clase)
		quad([o[6], o[2], o[1], o[5]], Vector3.RIGHT, col, clase)
		quad([o[3], o[7], o[4], o[0]], Vector3.LEFT, col, clase)

	func malla() -> ArrayMesh:
		var a := []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = v
		a[Mesh.ARRAY_NORMAL] = n
		a[Mesh.ARRAY_COLOR] = c
		a[Mesh.ARRAY_TEX_UV] = uv
		a[Mesh.ARRAY_TEX_UV2] = uv2
		var m := ArrayMesh.new()
		if not v.is_empty(): m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		return m


func _nodo(malla: Mesh, mat: Material, padre: Node = null) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = malla
	n.material_override = mat
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	(nave if padre == null else padre).add_child(n)
	return n


# Las cinco salas: sus cuatro caras de chapa, con los pozos abiertos, la pared de atrás, las tiras de luz
# y el corte de los mamparos, que es lo que se ve de frente.
func _salas() -> void:
	var m := Malla.new()
	var mat := _mat()
	for r in range(5):
		for f in range(4):
			var x := _en_la_nave(r, f)
			var up := x.basis.y
			var hueco := Cruz.abertura(r, f)
			var punta := Cruz.es_punta(r, f)
			for k in range(Cruz.D):
				if k in hueco: continue
				var z0 := FONDO - k - 1.0
				for a in range(Cruz.N):
					var b := func(px: float, pz: float) -> float: return minf(minf(px, Cruz.N - px), pz + 0.6)
					var lado: Color = TINTE[r]
					m.quad([x * Vector3(a, 0, z0), x * Vector3(a + 1, 0, z0), x * Vector3(a + 1, 0, z0 + 1), x * Vector3(a, 0, z0 + 1)], up, lado, 1.0,
						[Vector2(a + 7 * r, z0), Vector2(a + 1 + 7 * r, z0), Vector2(a + 1 + 7 * r, z0 + 1), Vector2(a + 7 * r, z0 + 1)],
						[b.call(a, z0), b.call(a + 1, z0), b.call(a + 1, z0 + 1), b.call(a, z0 + 1)])
			if not hueco.is_empty():
				var z0: float = FONDO - hueco[2] - 1.0
				var z1: float = FONDO - hueco[0]
				# los costados del hueco, a través del mamparo, y su reborde encendido
				var hondo := -GRUESO if punta or r == Cruz.CENTRO else 0.0
				if hondo < 0.0:
					m.quad([x * Vector3(0, 0, z0), x * Vector3(0, hondo, z0), x * Vector3(7, hondo, z0), x * Vector3(7, 0, z0)], x.basis.z, CORTE)
					m.quad([x * Vector3(7, 0, z1), x * Vector3(7, hondo, z1), x * Vector3(0, hondo, z1), x * Vector3(0, 0, z1)], -x.basis.z, CORTE)
					var piso: Color = TINTE[Cruz.CENTRO] if not punta else CORTE       # por el pasillo se pisa el canto del mamparo
					for i in range(3):
						var za := z0 + i
						m.quad([x * Vector3(0, 0, za + 1), x * Vector3(0, hondo, za + 1), x * Vector3(0, hondo, za), x * Vector3(0, 0, za)], x.basis.x, piso, 0.5 if punta else 1.0, [Vector2(0, za + 1), Vector2(1, za + 1), Vector2(1, za), Vector2(0, za)])
						m.quad([x * Vector3(7, 0, za), x * Vector3(7, hondo, za), x * Vector3(7, hondo, za + 1), x * Vector3(7, 0, za + 1)], -x.basis.x, piso, 0.5 if punta else 1.0, [Vector2(0, za), Vector2(1, za), Vector2(1, za + 1), Vector2(0, za + 1)])
				var tono: Color = AMBAR if punta else Color("d98a3a")
				for z in [z0 - 0.13, z1 + 0.03]:
					m.quad([x * Vector3(0, 0.014, z), x * Vector3(7, 0.014, z), x * Vector3(7, 0.014, z + 0.1), x * Vector3(0, 0.014, z + 0.1)], up, tono, 0.0)
			# la tira de luz, en el rincón de la cara con la que sigue
			m.quad([x * Vector3(6.9, 0.016, 0.3), x * Vector3(6.97, 0.016, 0.3), x * Vector3(6.97, 0.016, 11.7), x * Vector3(6.9, 0.016, 11.7)], up, (LUZ[r] as Color).darkened(0.35), 0.0)
	# el corte de los mamparos y del casco, de frente
	for r in range(5):
		for f in range(4):
			var x := _en_la_nave(r, f)
			if r != Cruz.CENTRO and f == (r + 2) % 4: continue      # ese mamparo es del puente
			m.quad([x * Vector3(0, 0, FONDO), x * Vector3(7, 0, FONDO), x * Vector3(7, -GRUESO, FONDO), x * Vector3(0, -GRUESO, FONDO)], Vector3.BACK, CORTE)
			m.quad([x * Vector3(0, 0.0, FONDO + 0.01), x * Vector3(7, 0.0, FONDO + 0.01), x * Vector3(7, -0.12, FONDO + 0.01), x * Vector3(0, -0.12, FONDO + 0.01)], Vector3.BACK, LUZ[r], 0.0)
			if r != Cruz.CENTRO:                                     # el casco, por afuera
				m.quad([x * Vector3(7, -GRUESO, 0), x * Vector3(0, -GRUESO, 0), x * Vector3(0, -GRUESO, FONDO), x * Vector3(7, -GRUESO, FONDO)], -x.basis.y, CASCO, 1.0,
					[Vector2(2.8, 0), Vector2(0, 0), Vector2(0, 4), Vector2(2.8, 4)])
	var todo := m.malla()
	_nodo(todo, mat).name = "salas"
	_mat_velo = t._material(SH_VELO, null, 3)
	_mats.append(_mat_velo)
	_trama = _nodo(todo, _mat_velo)
	# los cuatro rincones de la cruz: cartelas que atan un casco con el otro. Solo se ven con la nave entera:
	# de cerca, con el resto cortado, quedarían flotando.
	m = Malla.new()
	for e in [[7.0, -1.0, -1.0, -1.0], [16.0, -1.0, 1.0, -1.0], [7.0, 8.0, -1.0, 1.0], [16.0, 8.0, 1.0, 1.0]]:
		for z in [[FONDO, FONDO - 0.9], [6.5, 5.6], [0.9, 0.0]]:
			var a := Vector3(e[0], e[1], z[0])
			var b := Vector3(e[0] + e[2] * 2.3, e[1], z[0])
			var c := Vector3(e[0], e[1] + e[3] * 2.3, z[0])
			var atras := Vector3(0, 0, z[1] - z[0])
			var horario: bool = e[2] * e[3] > 0
			m.quad([a, c, b, b] if horario else [a, b, c, c], Vector3.BACK, CORTE)
			m.quad([c + atras, c, b, b + atras] if not horario else [c, c + atras, b + atras, b], Vector3(e[2], e[3], 0).normalized(), CASCO)
	_cartelas = _nodo(m.malla(), mat)
	# las paredes de atrás, cada una por su lado: al final se abren
	for r in range(5):
		var q := Cruz.ahora(r, 0)
		var o := Vector3(Cruz.COLUMNA[q], Cruz.nivel(q), 0)
		var b := Malla.new()
		var c: Color = (TINTE[r] as Color).darkened(0.18)
		for i in range(7):
			for j in range(7):
				var borde := func(px: float, py: float) -> float: return minf(minf(px, 7 - px), minf(py, 7 - py))
				b.quad([Vector3(i, j + 1, 0), Vector3(i + 1, j + 1, 0), Vector3(i + 1, j, 0), Vector3(i, j, 0)], Vector3.BACK, c, 1.0,
					[Vector2(i, j + 1), Vector2(i + 1, j + 1), Vector2(i + 1, j), Vector2(i, j)], [borde.call(i, j + 1), borde.call(i + 1, j + 1), borde.call(i + 1, j), borde.call(i, j)])
		for y in [0.55, 6.35]:
			b.quad([Vector3(0.4, y + 0.1, 0.02), Vector3(6.6, y + 0.1, 0.02), Vector3(6.6, y, 0.02), Vector3(0.4, y, 0.02)], Vector3.BACK, (LUZ[r] as Color).darkened(0.1), 0.0)
		var n := _nodo(b.malla(), mat)
		n.position = o
		_fondos.append(n)


# ---------- los modelos ----------

# Un .glb como una lista de partes: la malla, su material (el de las salas, con el color del original) y
# dónde va.
func modelo(nombre: String) -> Array:
	if _modelos.has(nombre): return _modelos[nombre]
	var out := []
	var ruta := "res://art/sacudida/%s.glb" % nombre
	if ResourceLoader.exists(ruta):
		var raiz: Node = (load(ruta) as PackedScene).instantiate()
		_partes(raiz, Transform3D(), out)
		raiz.free()
	_modelos[nombre] = out
	return out


func _partes(n: Node, xf: Transform3D, out: Array) -> void:
	if n is Node3D: xf = xf * (n as Node3D).transform
	if n is MeshInstance3D and n.mesh != null:
		for i in n.mesh.get_surface_count():
			var de = n.mesh.surface_get_material(i)
			if n.get_surface_override_material(i) != null: de = n.get_surface_override_material(i)
			var una := ArrayMesh.new()
			una.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, n.mesh.surface_get_arrays(i))
			out.append({"mesh": una, "mat": _mat_de(de), "xf": xf, "nombre": String(n.name)})
	for c in n.get_children(): _partes(c, xf, out)


func _mat_de(de) -> ShaderMaterial:
	var m := _mat()
	m.set_shader_parameter("suelto", true)
	if de is BaseMaterial3D:
		var c: Color = de.albedo_color
		if de.emission_enabled and de.emission_energy_multiplier > 0.0 and de.emission.get_luminance() > 0.02:
			c = c.lerp(de.emission, 0.8)
			m.set_shader_parameter("prende", 1.0)
		m.set_shader_parameter("albedo", Vector3(c.r, c.g, c.b))
		m.set_shader_parameter("metal", 0.2 + 0.7 * de.metallic)
	return m


func _montar(nombre: String, xf: Transform3D, padre: Node, r: int = -1, f: int = 0) -> Node3D:
	var n := Node3D.new()
	n.transform = xf
	padre.add_child(n)
	if r >= 0: _fijos.append([n, r, f])
	for p in modelo(nombre):
		var m := _nodo(p.mesh, p.mat, n)
		m.transform = p.xf
		m.set_meta("de", p.nombre)
	return n


# Muchos iguales, de una sola vez.
func _muchos(nombre: String, lugares: Array, padre: Node) -> void:
	if lugares.is_empty(): return
	for p in modelo(nombre):
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = p.mesh
		mm.instance_count = lugares.size()
		for i in lugares.size(): mm.set_instance_transform(i, lugares[i] * p.xf)
		var n := MultiMeshInstance3D.new()
		n.multimesh = mm
		n.material_override = p.mat
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.extra_cull_margin = 40.0
		padre.add_child(n)


# Dónde va atornillado algo, en la nave.
static func _atornillado(h: Dictionary) -> Transform3D:
	return _en_la_nave(h.r, h.f) * Transform3D(Basis(), Vector3(h.a + 0.5, 0, FONDO - h.k - 0.5))


func _muebles() -> void:
	for m in s.muebles: _montar(str(m.que), _atornillado(m), nave, m.r, m.f)
	var i := 0
	for m in s.manivelas:
		var n := _montar("manivela", _atornillado(m), nave, m.r, m.f)
		for c in n.get_children():
			if str(c.get_meta("de", "")).begins_with("rueda"): _ruedas.get_or_add(i, []).append(c)
		i += 1
	var h := _montar("timon", _atornillado(s.timon), nave, s.timon.r, s.timon.f)
	_ruedas["yugo"] = h.get_children().filter(func(c): return str(c.get_meta("de", "")).begins_with("yugo"))
	for r in range(5):
		for f in range(4):
			var hueco := Cruz.abertura(r, f)
			if hueco.is_empty() or (r != Cruz.CENTRO and f == (r + 2) % 4): continue
			_montar("marco_pozo", _en_la_nave(r, f) * Transform3D(Basis(), Vector3(3.5, 0, FONDO - hueco[1] - 0.5)), nave, r, f)


# De cerca no se muestra lo que cuelga del techo ni lo atornillado a un mamparo transparentado: flotaría
# delante de lo que se mira. q: qué sala (por su lugar), p: qué cara.
func _cuelga(q: int, p: int) -> bool:
	if girando or de_punta > 0.0 or Cruz.nivel(q) != _piso_velado(): return false
	if p == 2: return not entera()
	if p == 0: return false
	var i: int = [0, 1][int(p == 1)] if q != 3 and q != 1 else (([2, 0] if q == 3 else [1, 3])[int(p == 1)])
	return _velo[i] > 0.5


func _mostrar() -> void:
	var tomados := {}
	for u in s.units:
		if Game.on_map(u) and Cruz.en_pared(u.y): tomados[Game.key(u.x, u.y)] = true
	var firma := hash([entera(), girando, de_punta > 0.0, _piso_velado(), _g, _velo.x > 0.5, _velo.y > 0.5, _velo.z > 0.5, _velo.w > 0.5, tomados])
	if firma == _firma_fijos: return
	_firma_fijos = firma
	for e in _fijos: e[0].visible = not _cuelga(Cruz.ahora(e[1], _g), Cruz.cara(e[2], _g))
	for r in _hojas:
		for h in _hojas[r]: h[0].visible = not _cuelga(Cruz.ahora(r, _g), Cruz.cara(r, _g))
	_firma_agarres = 0
	_poner_agarres()


func _se_ve_agarre(h: Dictionary) -> bool:
	if not _cuelga(Cruz.ahora(h.r, _g), Cruz.cara(h.f, _g)): return true
	var c: Array = Game.tile_of(s, h)
	return Game.unit_at(s, c[0], c[1]) != null


func _poner_agarres() -> void:
	var firma := hash([_firma_fijos, s.agarres.map(func(h): return [h.r, h.f, h.a, h.k, h.has("rota"), h.mordida])])
	if firma == _firma_agarres and _agarres != null: return
	_firma_agarres = firma
	if _agarres != null: _agarres.queue_free()
	_agarres = Node3D.new()
	nave.add_child(_agarres)
	var van: Array = s.agarres.filter(_se_ve_agarre)
	_muchos("agarradera", van.filter(func(h): return not h.has("rota") and not h.has("nueva")).map(_atornillado), _agarres)
	_muchos("agarradera_nueva", van.filter(func(h): return not h.has("rota") and h.has("nueva")).map(_atornillado), _agarres)
	_muchos("agarradera_rota", van.filter(func(h): return h.has("rota")).map(_atornillado), _agarres)


# ---------- las compuertas y los racimos ----------

func _compuertas() -> void:
	for r in range(4):
		var hueco := Cruz.abertura(r, r)
		var x := _en_la_nave(r, r) * Transform3D(Basis(), Vector3(0, -0.02, FONDO - hueco[1] - 0.5))
		var izq := _montar("compuerta_hoja", x, nave)
		var der := _montar("compuerta_hoja", x * Transform3D(Basis(Vector3.UP, PI), Vector3(7, 0, 0)), nave)
		_hojas[r] = [[izq, izq.transform, 1.0], [der, der.transform, 1.0]]


func _poner_hojas(delta: float) -> void:
	for r in _hojas:
		var meta := 1.0 if _abiertas.has(r) else 0.0
		_abre[r] = meta if t.reduced else move_toward(float(_abre.get(r, 0.0)), meta, delta / 0.45)
		var k: float = smoothstep(0.0, 1.0, _abre[r])
		for h in _hojas[r]:
			h[0].transform = (h[1] as Transform3D) * Transform3D(Basis(Vector3.BACK, -1.75 * k * h[2]), Vector3.ZERO)


const CLASES := {0: ["cortador", "cortador", "roedor"], 1: ["perforador", "cortador"], 2: ["mosquito", "mosquito", "roedor"], 3: ["roedor", "roedor", "cortador"]}

func _racimos() -> void:
	for r in range(4):
		var hueco := Cruz.abertura(r, r)
		var n := Node3D.new()
		n.transform = _en_la_nave(r, r) * Transform3D(Basis(Vector3.BACK, PI), Vector3(3.5, -GRUESO - 0.05, FONDO - hueco[1] - 0.5))
		nave.add_child(n)
		var azar := RandomNumberGenerator.new()
		azar.seed = 40 + r
		_muchos("racimo_base", [Transform3D(Basis(), Vector3(-1.7, 0, 0.2)), Transform3D(Basis(Vector3.UP, 2.0), Vector3(1.6, 0, -0.3)), Transform3D(Basis(Vector3.UP, 4.0).scaled(Vector3.ONE * 1.15), Vector3(0, 0.05, 1.0))], n)
		var van := {}
		for i in range(34):
			var ang := azar.randf() * TAU
			var rad := sqrt(azar.randf())
			var p := Vector3(cos(ang) * rad * 3.5, 0.18 + 1.35 * (1.0 - rad * rad) * azar.randf_range(0.5, 1.0), sin(ang) * rad * 2.1)
			var hacia := (Vector3(p.x * 0.3, 1.0, p.z * 0.4) + Vector3(azar.randf() - 0.5, 0, azar.randf() - 0.5) * 0.8).normalized()
			var eje := Vector3.UP.cross(hacia)
			var b := Basis(eje.normalized(), Vector3.UP.angle_to(hacia)) if eje.length() > 0.01 else Basis()
			var cls: String = CLASES[r][i % CLASES[r].size()]
			van.get_or_add(cls, []).append(Transform3D((b * Basis(Vector3.UP, azar.randf() * TAU)).scaled(Vector3.ONE * azar.randf_range(0.8, 1.05) * (0.62 if cls == "perforador" else 1.0)), p))
		for cls in van:
			var pieza = t.pieza_de(cls)
			if pieza == null: continue
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = pieza.mesh
			mm.instance_count = van[cls].size()
			for i in van[cls].size(): mm.set_instance_transform(i, van[cls][i])
			var nodo := MultiMeshInstance3D.new()
			nodo.multimesh = mm
			var mat: ShaderMaterial = t._material(t.SH_PIEZA, pieza.tex)
			mat.set_shader_parameter("luz", Vector3(-0.36, 0.84, 0.5).normalized())
			mat.set_shader_parameter("apagado", 0.35)
			nodo.material_override = mat
			nodo.extra_cull_margin = 40.0
			nodo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			n.add_child(nodo)
		_grupos[r] = {"nodo": n, "de": n.transform}


# Dónde se ve un racimo en la pantalla, para colgarle su peso. null si no está o queda tapado.
func lugar_del_racimo(r: int) -> Variant:
	if not _grupos.has(r) or not _grupos[r].nodo.visible: return null
	var p: Vector3 = nave.transform * ((_grupos[r].de as Transform3D) * Vector3(0, 0.7, 3.2))
	if p.y > _techo + 1.5: return null
	return p


# ---------- cada cuadro ----------

func sincronizar() -> void:
	if not visible: return
	_poner_agarres()
	_firma_avisos = 0


func poner(delta: float) -> void:
	if not visible: return
	_hora += delta
	_poner_hojas(delta)
	# lo que queda encima del piso que se mira no se dibuja, salvo de lejos
	var meta: float = 30.0 if entera() or girando or de_punta > 0.0 else _nivel + Cruz.N - 0.14
	_techo = meta if t.reduced else lerpf(_techo, meta, 1.0 - pow(0.00001, delta)) if absf(_techo - meta) > 0.02 else meta
	_cartelas.visible = _techo > _nivel + Cruz.N + 0.5
	var ahora := entera()
	if _era_entera and not ahora and t._zoom_meta == null and t.hl.cursor != null:      # el jugador se acerca con la rueda: al piso que está señalando
		_nivel = Cruz.nivel_de(t.hl.cursor[0], t.hl.cursor[1])
		_ir(adonde(t.hl.cursor[0], t.hl.cursor[1]))
	_era_entera = ahora
	var alto_meta := altura(t.cam.zoom)
	alto = alto_meta if t.reduced or absf(alto_meta - alto) < 0.01 else lerpf(alto, alto_meta, 1.0 - pow(0.0009, delta))
	_plano_k = move_toward(_plano_k, 1.0 if _plano != null and t.de_cerca != null else 0.0, 1.0 if t.reduced else delta / 0.34)
	var aviso: float = 1.0 if girando or (s.result == null and s.phase == "player" and (Game.roll_in(s) == 1 or Game.stand_in(s) == 1)) else 0.0
	_sirena = move_toward(_sirena, aviso, delta * 2.0)
	_velar(delta)
	_mostrar()
	_poner_bultos()
	for m in _mats:
		m.set_shader_parameter("velo", _velo)
		m.set_shader_parameter("piso", float(_piso_velado()))
		m.set_shader_parameter("techo", _techo)
		m.set_shader_parameter("sirena", _sirena)
	for r in _grupos:
		var g: Dictionary = _grupos[r]
		if g.nodo.visible and not g.has("suelto"):
			g.nodo.transform = (g.de as Transform3D) * Transform3D(Basis().scaled(Vector3(1, 1.0 + 0.03 * sin(_hora * 2.1 + r), 1)), Vector3.ZERO)
	_poner_avisos()
	if _mat_planeta != null: _mat_planeta.set_shader_parameter("hora", _hora)


# ---------- las piezas ----------

# ¿Se ve esta pieza? No, si quedó por encima de lo que se mira.
func a_la_vista(v: Dictionary) -> bool:
	return cabeza(v).y < _techo + 0.6


# ¿La tapa la nave? Lo que está debajo de un piso se ve solo por el hueco del pozo: lo demás queda detrás
# de ese piso, de su canto o del casco de las salas de al lado. Con toda la cruz a la vista también.
func tapada(p: Vector3) -> bool:
	var h := Cruz.pozo(_g)
	var z0: float = FONDO - h[2] - 1.0
	var z1: float = FONDO - h[0]
	for l in LOSAS:
		if p.y > l[0]: continue
		var y1: float = minf(l[0], _techo)                    # de ahí para arriba está cortada
		var y0: float = l[0] - GRUESO
		if y1 <= y0: continue
		if not l[3]:
			if _cruza(p, l[1], l[2], y0, y1, 0.0, FONDO): return true
			continue
		for c in [[l[1], 8.0, 0.0, FONDO], [15.0, l[2], 0.0, FONDO], [8.0, 15.0, 0.0, z0], [8.0, 15.0, z1, FONDO]]:
			if _cruza(p, c[0], c[1], y0, y1, c[2], c[3]): return true
	return false


# ¿Pasa por esa caja la mirada que va de la cámara a p?
func _cruza(p: Vector3, x0: float, x1: float, y0: float, y1: float, z0: float, z1: float) -> bool:
	var o: Vector3 = t._eye
	var d := p - o
	var a := 0.0
	var b := 1.0
	for e in [[o.x, d.x, x0, x1], [o.y, d.y, y0, y1], [o.z, d.z, z0, z1]]:
		if absf(e[1]) < 0.0001:
			if e[0] < e[2] or e[0] > e[3]: return false
			continue
		var u: float = (e[2] - e[0]) / e[1]
		var w: float = (e[3] - e[0]) / e[1]
		a = maxf(a, minf(u, w))
		b = minf(b, maxf(u, w))
	return a < b


# Dónde tiene la cabeza, en el mundo.
func cabeza(v: Dictionary) -> Vector3:
	var h: float = v.pieza.alto if v.pieza != null else 1.0
	if v.has("aire"): return v.aire.origin + v.aire.basis.y.normalized() * h * 0.9
	return mundo(v.x + 0.5 + v.ox, v.hy + v.lift + h * 0.9, v.y + 0.5 + v.oz)


# Lo que el tablero necesita para ponerla: de qué cara es y dónde quedan sus dos puntas.
func ubicar(it: Dictionary) -> void:
	var v: Dictionary = it.v
	it["plano"] = it.p
	it["marco"] = marco(it.p.x, it.p.z)
	it["cima"] = cabeza(v)
	it.p = v.aire.origin if v.has("aire") else it.marco * (it.p + Vector3(0, v.lift, 0))


# El medio de la pieza en la pantalla (y a qué distancia), y lo más alto de ella: para colgarle la barra.
func medio(it: Dictionary) -> Vector3:
	var a: Vector3 = t.project(it.p.x, it.p.y, it.p.z)
	var b: Vector3 = t.project(it.cima.x, it.cima.y, it.cima.z)
	return Vector3((a.x + b.x) / 2.0, maxf(a.y, b.y), a.z)


func tope(it: Dictionary) -> float:
	var n: Vector3 = (it.marco as Transform3D).basis.y if not it.v.has("aire") else Vector3.UP
	var ppu: float = t._focal / maxf(0.1, (it.p - t._eye).dot(t._fwd))
	return minf(t.project(it.p.x, it.p.y, it.p.z).y - (0.35 * ppu if n.y < 0.5 else 0.0), t.project(it.cima.x, it.cima.y, it.cima.z).y)


func cartel_de(v: Dictionary) -> Array:
	var it := {"v": v, "p": Vector3(v.x + 0.5 + v.ox, v.hy, v.y + 0.5 + v.oz)}
	ubicar(it)
	var q := medio(it)
	if q.z <= 0: return []
	var ppu: float = t._focal / q.z
	return [q.x, tope(it) - 0.2 * ppu - 3.0, q.y + 0.42 * ppu, ppu]


func cartel(x: int, y: int) -> Array:
	var m := marco(x + 0.5, y + 0.5)
	var p := m * Vector3(x + 0.5, 0.0, y + 0.5)
	var c := m * Vector3(x + 0.5, 1.0, y + 0.5)
	var a: Vector3 = t.project(p.x, p.y, p.z)
	var b: Vector3 = t.project(c.x, c.y, c.z)
	var ppu: float = t._focal / a.z
	return [(a.x + b.x) / 2.0, minf(a.y, b.y) - 0.35 * ppu, ppu]


# ¿El dedo cae sobre ella? A qué distancia queda de la cámara, o INF si no.
func toca(v: Dictionary, en: Vector2) -> float:
	if not a_la_vista(v) or tapada(cabeza(v)): return INF
	var it := {"v": v, "p": Vector3(v.x + 0.5, v.hy, v.y + 0.5)}
	ubicar(it)
	var a: Vector3 = t.project(it.p.x, it.p.y, it.p.z)
	var b: Vector3 = t.project(it.cima.x, it.cima.y, it.cima.z)
	var q := Geometry2D.get_closest_point_to_segment(en, Vector2(a.x, a.y), Vector2(b.x, b.y))
	return a.z if q.distance_to(en) < 0.31 * t._focal / a.z else INF


# Hacia dónde le queda otra pieza, sobre el plano de su propia cara.
func hacia(a: Dictionary, b: Dictionary) -> Vector2:
	var d := marco(a.x + 0.5, a.y + 0.5).affine_inverse() * mundo(b.x + 0.5, 0.5, b.y + 0.5) - Vector3(a.x + 0.5, 0, a.y + 0.5)
	var v := Vector2(d.x, d.z)
	return v.normalized() if v.length() > 0.3 else Vector2.ZERO


# De qué piso son los mamparos que se transparentan: con la cruz entera a la vista, los del medio.
func _piso_velado() -> int:
	return 0 if entera() else _nivel


# Los dos mamparos del medio taparían a quien está en una puerta, y las salas de al lado: quedan en su
# trama, sobre un zócalo. De cerca, si la cámara está corrida, también el costado del casco que le queda adelante.
func _velar(delta: float) -> void:
	var meta := Vector4.ZERO
	var piso := _piso_velado()
	if girando or de_punta > 0.0: pass
	elif entera(): meta = Vector4(1, 1, 0, 0)
	else:
		var yaw: float = t.cam.yaw
		if _nivel == 0: meta = Vector4(1, 1, 1.0 if yaw > 0.12 else 0.0, 1.0 if yaw < -0.12 else 0.0)
		else: meta = Vector4(1.0 if yaw > 0.12 else 0.0, 1.0 if yaw < -0.12 else 0.0, 0, 0)
	for i in 4: _velo[i] = meta[i] if t.reduced else move_toward(_velo[i], meta[i], delta / 0.22)
	_trama.visible = _velo != Vector4.ZERO
	var firma := hash([piso, _g, _velo.x > 0.0, _velo.y > 0.0, _velo.z > 0.0, _velo.w > 0.0])
	if firma == _zocalos_de: return
	_zocalos_de = firma
	var m := Malla.new()
	var libre := Cruz.pasillo(_g)
	for e in [[7.0, 8.0, _velo.x], [15.0, 16.0, _velo.y], [-1.0, 0.0, _velo.z], [23.0, 24.0, _velo.w]]:
		if e[2] <= 0.0: continue
		var tramos := [[0.0, FONDO]]
		if piso == 0 and e[0] > 0.0 and e[0] < 20.0: tramos = [[0.0, FONDO - libre[2] - 1.0], [FONDO - libre[0], FONDO]]
		for z in tramos:
			m.caja(Vector3(e[0], piso, z[0]), Vector3(e[1], piso + 0.34, z[1]), CORTE)
			for x in [e[0], e[1] - 0.07]: m.caja(Vector3(x, piso + 0.34, z[0]), Vector3(x + 0.07, piso + 0.36, z[1]), LUZ[Cruz.sala_en(4 if (x > 7.5 and x < 15.5) else (3 if x < 8 else 1), _g) if piso == 0 else Cruz.sala_en(2 if piso > 0 else 0, _g)], 0.0)
	_zocalos.mesh = m.malla()


# La carga suelta: no es una pieza, así que la dibuja la nave, donde esté.
func _poner_bultos() -> void:
	for u in s.units:
		if u.cls != "bulto": continue
		var v = t.views.get(u.id)
		if v == null: continue
		v["aparte"] = true
		if not _bultos.has(u.id):
			_bultos[u.id] = _montar("bulto_a" if _bultos.size() % 2 == 0 else "bulto_b", Transform3D(), self)
		var n: Node3D = _bultos[u.id]
		n.visible = v.alpha > 0.02 and a_la_vista(v)
		if v.has("aire"): n.transform = Transform3D(v.aire.basis.orthonormalized(), v.aire.origin)
		else: n.transform = marco(v.x + 0.5, v.y + 0.5) * Transform3D(Basis(Vector3.UP, 0.0), Vector3(v.x + 0.5 + v.ox, v.lift, v.y + 0.5 + v.oz))


# Las flechas del suelo: por dónde se va a caer lo que esté en el pasillo, y hacia dónde. Van siempre, tenues;
# en el turno en que gira, encendidas, y en rojo si la compuerta de esa punta está abierta.
func _poner_avisos() -> void:
	var falta := Game.roll_in(s)
	var late := floori(_hora * 3.0) % 4 if falta == 1 else 0
	var lado: int = rumbo if rumbo != 0 else int(s.lado)
	var firma := hash([_g, lado, falta, late, _abiertas.keys(), girando, int(s.final) > 0])
	if firma == _firma_avisos: return
	_firma_avisos = firma
	var b := Terreno.Buf.new()
	if not girando and falta > 0 and de_punta == 0.0:
		var abajo := Game.next_down(s, lado)
		var tono := ROJO if _abiertas.has(abajo) else AMBAR
		var hacia := -1.0 if lado > 0 else 1.0
		for x in range(23):
			for k in [Cruz.pasillo(_g)[1]]:
				var y: int = int(Cruz.FRANJA[4]) + Cruz.D - 1 - k
				var n := posmod(x if hacia > 0 else -x, 4)
				var fuerza := 0.3 if falta > 1 else (0.95 if n == late else 0.42)
				var cx := x + 0.5
				# una punta de flecha ancha, del ancho del pasillo
				var z := y + 0.5
				var w := 0.16
				var p := [Vector3(cx - hacia * 0.3, 0.02, z - 1.05), Vector3(cx + hacia * 0.2, 0.02, z), Vector3(cx - hacia * 0.3, 0.02, z + 1.05)]
				var g := Vector3(hacia * w, 0, 0)
				if x % 2 == 0:
					t._quad(b, p[0], p[0] + g, p[1] + g, p[1], Color(tono, fuerza * 0.8))
					t._quad(b, p[1], p[1] + g, p[2] + g, p[2], Color(tono, fuerza * 0.8))
			for k in [Cruz.pasillo(_g)[0], Cruz.pasillo(_g)[2]]:
				var y: int = int(Cruz.FRANJA[4]) + Cruz.D - 1 - k
				var z: float = y + (0.94 if k == Cruz.pasillo(_g)[0] else 0.0)
				t._quad(b, Vector3(x, 0.018, z), Vector3(x + 1, 0.018, z), Vector3(x + 1, 0.018, z + 0.06), Vector3(x, 0.018, z + 0.06), Color(tono, 0.75 if falta == 1 else 0.35))
	t._poner(_avisos, b)


# ---------- lo que viene ----------

# En el turno en que la nave gira (o se para de punta), qué le va a pasar a cada uno si se queda donde
# está: id -> { dicho, tono }, con tono "mal" (se pierde), "duele", "bien" (agarrado) o "afuera" (uno del
# enjambre que sale). Con una pieza en la mano, cuenta donde la están por apoyar.
func caidas() -> Dictionary:
	var punta: bool = Game.stand_in(s) == 1
	if s.phase != "player" or s.result != null or girando or not (punta or Game.roll_in(s) == 1): return {}
	var mano = null                                       # la que va en la mano, y sobre qué casilla
	var donde := []
	for u in s.units:
		if not Game.on_map(u): continue
		var v = t.views.get(u.id)
		if v != null and v.held != null: mano = [u, int(v.held.x), int(v.held.y)]
		donde.append([u.id, u.x, u.y, u.hp, u.get("plantado", false), u.get("burbuja", 0)])
	var lado: int = rumbo if rumbo != 0 else int(s.lado)
	var firma := hash([donde, mano.slice(1) if mano != null else null, lado, s.piloto, s.compuertas, s.agarres, punta, s.turn])
	if firma == _firma_caidas: return _caidas
	_firma_caidas = firma
	_caidas = {}
	var antes := []
	if mano != null and Game.in_map(s, mano[1], mano[2]):
		antes = [mano[0].x, mano[0].y]
		mano[0].x = mano[1]
		mano[0].y = mano[2]
	if punta:
		var p := Game.final_grip(s)
		for id in p.sostienen: _caidas[id] = {"dicho": "", "tono": "bien"}
		for id in p.por: _caidas[id] = {"dicho": "", "tono": "bien"}
		for id in p.caen: _caidas[id] = {"dicho": "sale", "tono": "mal"}
	else:
		var p := Game.roll_preview(s, lado)
		for id in p.quedan:
			var u = Game.unit_by_id(s, id)
			if u.team == "player": _caidas[id] = {"dicho": "", "tono": "bien"}
		for c in p.caen + p.tocados:
			var u = Game.unit_by_id(s, c.id)
			if u.has("cosa"): continue
			var sale: bool = c.get("sale", false)
			var nuestro: bool = u.team == "player"
			if sale: _caidas[c.id] = {"dicho": "sale", "tono": "mal" if nuestro else "afuera"}
			elif c.get("burbuja", false): _caidas[c.id] = {"dicho": "burbuja", "tono": "duele"}
			elif int(c.dmg) > 0: _caidas[c.id] = {"dicho": "−%d" % int(c.dmg), "tono": ("mal" if nuestro else "afuera") if int(c.hp) <= 0 else "duele"}
			elif nuestro: _caidas[c.id] = {"dicho": "", "tono": "bien"}
	if not antes.is_empty():
		mano[0].x = antes[0]
		mano[0].y = antes[1]
	return _caidas


const TONOS := {"mal": Color("ff6a55"), "duele": Color("ffd08a"), "bien": Color("8fe3b0"), "afuera": Color("9fd0ff")}

# Lo mismo, dibujado debajo de la barra de vida: el número de lo que pierde, o la agarradera si no se cae.
func dibujar_caida(g: CanvasItem, id: String, en: Vector2, ppu: float, fuente: Font) -> void:
	var q = caidas().get(id)
	if q == null: return
	var tono: Color = TONOS[q.tono]
	var letra := int(clampf(0.27 * ppu, 12.0, 18.0))
	if q.dicho == "":                                       # agarrado: el arco de una agarradera
		var r := letra * 0.42
		g.draw_arc(en + Vector2(0, r * 0.5), r, PI, TAU, 10, Color(0.063, 0.075, 0.133, 0.9), 6.0)
		g.draw_arc(en + Vector2(0, r * 0.5), r, PI, TAU, 10, tono, 2.6, true)
		return
	var de := en - Vector2(50, -letra * 0.36)
	g.draw_string_outline(fuente, de, q.dicho, HORIZONTAL_ALIGNMENT_CENTER, 100, letra, 6, Color(0.063, 0.075, 0.133, 0.94))
	g.draw_string(fuente, de, q.dicho, HORIZONTAL_ALIGNMENT_CENTER, 100, letra, tono)


# De estas casillas, las que tienen una agarradera entera y libre.
func sostienen(donde) -> Dictionary:
	var out := {}
	for h in s.agarres:
		if h.has("rota"): continue
		var c: Array = Game.tile_of(s, h)
		if donde.has(Game.key(c[0], c[1])): out[Game.key(c[0], c[1])] = true
	return out


# ---------- el cursor con las flechas ----------

# La casilla que sigue. Hacia los costados se da la vuelta a la sala: del piso a la pared, al techo y a
# la otra pared, o por la puerta a la sala de al lado. Hacia el fondo, del final de una sala se pasa al
# piso de arriba, y desde el frente, al de abajo.
func paso(x: int, y: int, dx: int, dy: int) -> Vector2i:
	var v := Vector2i(x + dx, y - dy)
	if dx != 0:
		var l := Cruz.lugar(x, y)
		if l.is_empty(): return Vector2i(x, y)
		var b := Cruz.lugar(v.x, y)
		if not b.is_empty():
			if b[0] == l[0] and b[1] == l[1]: return Vector2i(v.x, y)
			if l[0] > 4 or (b[0] > 4 and Game.walkable(s, v.x, y)): return Vector2i(v.x, y)
		if l[0] > 4: return Vector2i(x, y)
		var p: int = posmod(int(l[1]) + (1 if dx > 0 else -1), 4)
		return Cruz.casilla(l[0], p, 0 if dx > 0 else Cruz.N - 1, l[3])
	if dy != 0:
		var l := Cruz.lugar(x, y)
		if l.is_empty(): return Vector2i(x, y)
		if l[0] > 4: return v if Game.walkable(s, v.x, v.y) else Vector2i(x, y)      # en una puerta: a lo ancho de ella
		var k: int = int(l[3]) + dy
		if k >= 0 and k < Cruz.D: return Cruz.casilla(l[0], l[1], l[2], k)
		if l[1] != 0 or not l[0] in [0, 2, 4]: return Vector2i(x, y)
		var q = {0: {1: 4}, 4: {1: 2, -1: 0}, 2: {-1: 4}}[int(l[0])].get(dy)
		if q == null: return Vector2i(x, y)
		return Cruz.casilla(q, 0, l[2], 0 if dy > 0 else Cruz.D - 1)
	return v


# Mira una sala de cerca; si ya la estaba mirando, se aleja hasta que entra la nave.
func ir_a(r: int) -> void:
	var q := Cruz.ahora(r, _g)
	var c := Cruz.casilla(q, 0, 3, 6)
	var p := adonde(c.x, c.y)
	var cerca: bool = not entera() and _nivel == Cruz.nivel(q) and absf(t.cam.x - p.x) < 2.5
	t.cam.yaw_to = 0.0
	_asomada = false
	if cerca:
		t.zoom_to(zoom_entera())
		return
	_nivel = Cruz.nivel(q)
	t.stop_glide()
	var z := maxf(zoom_entera() * 1.7, maxf(30, minf(64, minf(t._css.y / 12.5, t._css.x / 10))))
	var b: Dictionary = t._bounds_at(z)
	t.cam.tx = clampf(p.x, b.min_x, b.max_x)
	t.cam.tz = clampf(p.z, b.min_z, b.max_z)
	t.zoom_to(z)


# ---------- la cámara ----------

# El zoom con el que entra la cruz entera.
func zoom_entera() -> float:
	return minf(t._css.y / 28.6, t._css.x / 26.0)


# El zoom con el que se juega: el pasillo entero, de punta a punta, con las piezas del tamaño de siempre.
func zoom_de_juego() -> float:
	return clampf(t._css.x / 24.5, maxf(zoom_entera() * 1.62, 46.0), 64.0)


# Cuánto de la cruz entera se está viendo: 0, un piso de cerca; 1, toda.
func cuanto_entera(z: float) -> float:
	var z0 := zoom_entera()
	return 1.0 - smoothstep(z0 * 1.12, z0 * 1.55, z)


func entera() -> bool:
	return cuanto_entera(t.cam.zoom) > 0.5


func cabeceo() -> float:
	if de_punta > 0.0: return lerpf(LEJOS, 0.1, smoothstep(0.0, 1.0, de_punta))
	return lerpf(CERCA, LEJOS, cuanto_entera(t.cam.zoom))


# Adónde apunta la cámara para centrar una casilla: en el mundo, y a la altura de su piso.
func adonde(x: float, y: float) -> Vector3:
	var p := mundo(x + 0.5, 0.0, y + 0.5)
	return Vector3(p.x, 0, clampf(p.z, 0.0, FONDO))


func _ir(p: Vector3) -> void:
	var b: Dictionary = t.bounds()
	t.stop_glide()
	t.cam.tx = clampf(p.x, b.min_x, b.max_x)
	t.cam.tz = clampf(p.z, b.min_z, b.max_z)


# Se corre un poco al costado si lo que mira está en una pared, y vuelve al frente cuando deja de hacer falta.
func _asomar(x: int, y: int) -> void:
	var l := Cruz.lugar(x, y)
	var p: int = l[1] if not l.is_empty() else 0
	if p == 1 or p == 3:
		t.cam.yaw_to = ASOMA if p == 1 else -ASOMA
		_asomada = true
	elif _asomada:
		t.cam.yaw_to = 0.0
		_asomada = false


# Centra una casilla. Con la cruz entera a la vista no hace falta moverse.
func enfocar(x: int, y: int, force: bool) -> void:
	if entera() and t._zoom_meta == null: return
	var n := Cruz.nivel_de(x, y)
	var p := adonde(x, y)
	var cambia := n != _nivel
	if not force and not cambia and not Cruz.en_pared(y):
		var w := mundo(x + 0.5, 0.0, y + 0.5)
		var q: Vector3 = t.project(w.x, w.y, w.z)
		var mx: float = minf(t._css.x * 0.2, t.cam.zoom * 2)
		var my: float = minf(t._css.y * 0.25, t.cam.zoom * 3)
		if q.x > mx and q.x < t._css.x - mx and q.y > my and q.y < t._css.y - my:
			_asomar(x, y)
			return
	_nivel = n
	_asomar(x, y)
	var b: Dictionary = t.bounds()
	var tx := clampf(p.x, b.min_x, b.max_x)
	var tz := clampf(p.z, b.min_z, b.max_z)
	if absf(tx - t.cam.x) + absf(tz - t.cam.z) >= 0.05:
		t.stop_glide()
		t.cam.tx = tx
		t.cam.tz = tz
		await t.glide_done
	elif cambia: await t.pause(260)


func acercarse(x: int, y: int, z: float, bajo: float) -> void:
	z = clampf(z, t._min_zoom, t._max_zoom)
	_nivel = Cruz.nivel_de(x, y)
	_asomar(x, y)
	var p := mundo(x + 0.5, 0.0, y + 0.5)
	var f: float = bajo / (z * sin(CERCA))
	var b: Dictionary = t._bounds_at(z)
	t.stop_glide()
	t._libre = false
	t.cam.tx = clampf(p.x + sin(t.cam.yaw_to) * f, b.min_x, b.max_x)
	t.cam.tz = clampf(p.z - cos(t.cam.yaw_to) * f, b.min_z, b.max_z)
	t.zoom_to(z)


func entre(x0: int, y0: int, x1: int, y1: int, z: float) -> void:
	z = clampf(z, t._min_zoom, t._max_zoom)
	_nivel = Cruz.nivel_de(x1, y1)
	if Cruz.en_pared(y0): _asomar(x0, y0)
	else: _asomar(x1, y1)
	var p := (mundo(x0 + 0.5, 0.5, y0 + 0.5) + mundo(x1 + 0.5, 0.5, y1 + 0.5)) / 2.0
	var b: Dictionary = t._bounds_at(z)
	t.stop_glide()
	t._libre = false
	t.cam.tx = clampf(p.x, b.min_x, b.max_x)
	t.cam.tz = clampf(p.z, b.min_z, b.max_z)
	t.zoom_to(z)


# Que se vean todas esas casillas: las de un mismo piso, de cerca; si son de varios, la cruz entera.
func abarcar(casillas: Array) -> void:
	if entera() and t._zoom_meta == null: return
	var n := Cruz.nivel_de(casillas[0][0], casillas[0][1])
	var c := Vector3.ZERO
	var x0 := INF
	var x1 := -INF
	for q in casillas:
		if Cruz.nivel_de(q[0], q[1]) != n:
			t.zoom_to(zoom_entera())
			await t.pause(420)
			return
		var w := adonde(q[0], q[1])
		c += w / casillas.size()
		x0 = minf(x0, w.x)
		x1 = maxf(x1, w.x)
	_nivel = n
	var z: float = minf(t.cam.zoom, t._css.x / (x1 - x0 + 3.0))
	if z < zoom_entera() * 1.6: z = t.cam.zoom
	var b: Dictionary = t._bounds_at(z)
	t.stop_glide()
	t.cam.tx = clampf((x0 + x1) / 2.0, b.min_x, b.max_x)
	t.cam.tz = clampf(c.z, b.min_z, b.max_z)
	if z < t.cam.zoom: t.zoom_to(z)
	await t.glide_done


# Mirar a alguien de cerca: la cámara se acomoda a su propia cara de la sala, así se lo ve parado
# aunque esté en una pared o en el techo.
func primer_plano(x: int, y: int, alza: float, z: float, lugar: Vector2) -> void:
	var baja: float = t.DE_CERCA
	var mira := Vector3(0, -sin(baja), -cos(baja))
	var costado := Vector3.RIGHT
	var arriba := costado.cross(mira)
	var lejos: float = t._focal / z
	var rayo: Vector3 = mira + costado * ((lugar.x - t._css.x / 2) / t._focal) - arriba * ((lugar.y - t._css.y / 2) / t._focal)
	var pieza := Vector3(x + 0.5, alza + 0.62, y + 0.5)
	var ojo := pieza - rayo * lejos
	_plano = marco(x + 0.5, y + 0.5) * Transform3D(Basis(), ojo).looking_at(ojo + mira, Vector3.UP)
	_nivel = Cruz.nivel_de(x, y)


func soltar_plano() -> void:
	if _plano_k <= 0.0: _plano = null


func camara(c: Camera3D) -> void:
	if _plano != null and _plano_k > 0.0:
		c.global_transform = c.global_transform.interpolate_with(_plano, smoothstep(0.0, 1.0, _plano_k))
	elif _plano != null and t.de_cerca == null: _plano = null
	t._eye = c.global_position
	t._fwd = -c.global_basis.z


func nivel() -> int:
	return _nivel


# La altura a la que apunta: sobre el piso que se mira o, con la cruz entera, en su centro.
func altura(z: float) -> float:
	return lerpf(_nivel + 1.1, EJE.y + 1.0, cuanto_entera(z))


# Hasta dónde se puede mover la cámara.
func bounds(e: Vector2) -> Dictionary:
	var k := cuanto_entera(t.cam.zoom)
	var x0 := 0.0 if _nivel == 0 else 8.0
	var x1 := ANCHO if _nivel == 0 else 15.0
	var mx := (x0 + x1) / 2.0
	var ax := maxf(0.0, (x1 - x0) / 2.0 + 1.6 - e.x)
	var mz := FONDO / 2.0
	var az := maxf(0.0, FONDO / 2.0 + 1.8 - e.y)
	ax = lerpf(ax, 0.0, k)
	az = lerpf(az, 0.0, k)
	mx = lerpf(mx, EJE.x, k)
	mz = lerpf(mz, FONDO * 0.5, k)
	return {"min_x": mx - ax, "max_x": mx + ax, "min_z": mz - az, "max_z": mz + az}


# Casilla bajo un rayo: la cara de adelante más cercana, de las que se ven.
func pick(o: Vector3, d: Vector3) -> Array:
	var mejor := INF
	var out := [-1, -1]
	for q in range(5):
		for p in range(4):
			var c0 := Cruz.casilla(q, p, 0, Cruz.D - 1)
			var m := marco(c0.x + 0.5, c0.y + 0.5)
			var n := m.basis.y
			var baja := d.dot(n)
			if baja >= -1e-4: continue
			var l := (m.origin - o).dot(n) / baja
			if l <= 0.0 or l >= mejor: continue
			var w := o + d * l
			if w.y > _techo: continue
			var u := m.affine_inverse() * w
			var x := floori(u.x)
			var y := floori(u.z)
			var esta := Cruz.lugar(x, y)
			if esta.is_empty() or esta[1] != p: continue
			if p == 0 and int(Cruz.FRANJA[q]) != floori(y / 18.0) * 18: continue
			if p != 0 and esta[0] != q: continue
			mejor = l
			out = [x, y]
	return out


# ---------- las caídas ----------

# Gira la nave un cuarto de vuelta. Lo que está agarrado gira con ella; lo demás resbala hacia la pared
# que pasa a ser el piso, o se va por el pozo. ev: el aviso de las reglas (ver _girar en game.gd).
func anim_giro(ev: Dictionary) -> void:
	var antes: float = t.zoom_goal()
	var donde: Vector2 = t.meta()
	var piso := _nivel
	if not entera():                                        # se ve siempre entera: es la gracia
		t.zoom_to(zoom_entera())
		t.cam.yaw_to = 0.0
		await t.pause(460)
	girando = true
	var de: float = (int(ev.giro) - int(ev.lado)) * PI / 2.0
	var a: float = int(ev.giro) * PI / 2.0
	if a - de > PI or (ev.lado > 0 and a < de): a += TAU
	var vuelta0 := _giro(de)
	# quién hace qué
	var quietos := []
	for id in ev.quedan:
		var v = t.views.get(id)
		if v != null: quietos.append([v, _pose_de(v)])
	var caen := []
	for c in ev.caen:
		var v = t.views.get(c.id)
		if v == null or v.alpha <= 0.0: continue
		var x0 := marco(c.de[0] + 0.5, c.de[1] + 0.5)
		var va: Vector3 = Vector3(-1, 0, 0) if ev.lado > 0 else Vector3(1, 0, 0)      # en el mundo, antes de girar
		var largo: float = float(c.lejos) + 0.5 + (16.0 if c.sale else 0.0)
		var fin = null if c.a == null else _pose_en(v, c.a[0], c.a[1])
		caen.append({"v": v, "p0": _pose_de(v), "va": va, "largo": largo, "fin": fin, "c": c, "t": 0.34 + 0.05 * sqrt(float(c.lejos)) + randf() * 0.05, "cayo": false})
	for c in caen: c.v["aire"] = c.p0
	for q in quietos: q[0]["aire"] = q[1]
	var dur := 1750.0
	t._son("giro")
	var paso := func(k: float) -> void:
		var ang := lerpf(de, a, smoothstep(0.0, 1.0, clampf(k / 0.62, 0.0, 1.0)))
		var r := _giro(ang)
		if nave == null: return
		nave.transform = r
		var ya := r * vuelta0.affine_inverse()
		for q in quietos: q[0].aire = ya * (q[1] as Transform3D)
		for c in caen:
			# en la nave: resbala por su carril; en el mundo, se endereza mientras cae
			var u := clampf((k - 0.2) / c.t, 0.0, 1.0)
			var corre: float = c.largo * u * u
			var p0: Transform3D = c.p0
			var pos := ya * (p0.origin + (c.va as Vector3) * corre)
			var tumba := clampf((k - 0.2) / c.t, 0.0, 1.0)
			var recta := (ya.basis * p0.basis)
			var b: Basis = recta
			if c.fin != null:
				var f: Transform3D = c.fin
				b = Basis(recta.get_rotation_quaternion().slerp(f.basis.get_rotation_quaternion(), smoothstep(0.35, 1.0, tumba))).scaled(p0.basis.get_scale())
				pos = pos.lerp(f.origin, smoothstep(0.72, 1.0, tumba))
				if u >= 1.0 and not c.cayo:
					c.cayo = true
					if int(c.c.lejos) > 0:
						t._son("cae" if int(c.c.dmg) < 5 else "golpe_fuerte", -4.0)
						polvo(f.origin, 6)
					if int(c.c.dmg) > 0:
						c.v.hp = int(c.c.hp)
						c.v.flash = t._ahora() + 130
			else:
				b = recta * Basis(Vector3(0.4, 0.2, 1).normalized(), tumba * 3.0)
				c.v.alpha = 1.0 - smoothstep(0.82, 1.0, tumba)
			c.v.aire = Transform3D(b, pos)
	await t.tween(dur, paso)
	if nave == null: return
	_g = int(ev.giro)
	nave.transform = _giro(_g * PI / 2.0)
	_firma_avisos = 0
	for id in ev.quedan:
		if t.views.has(id): t.place(id, ev.quedan[id][0], ev.quedan[id][1])
	for c in ev.caen:
		if c.a != null and t.views.has(c.id): t.place(c.id, c.a[0], c.a[1])
	for q in quietos: q[0].erase("aire")
	for c in caen: c.v.erase("aire")
	t.shake(260)
	t._son("golpe_fuerte")
	for c in ev.caen + ev.tocados:
		var v = t.views.get(c.id)
		if v == null or int(c.dmg) <= 0: continue
		v.hp = int(c.hp)
		t.number(v, "-%d" % int(c.dmg), Color("ffd9c9"))
	girando = false
	t._hl_sucio = true
	await t.pause(520)
	if antes > zoom_entera() * 1.3:
		_nivel = piso
		t.zoom_to(antes)
		t.volver_a(donde)
		await t.pause(260)


func polvo(p: Vector3, n: int) -> void:
	for i in n:
		var ang := (i / float(n)) * TAU + randf()
		t._fx.append({"type": "dot", "mundo": true, "x": p.x + cos(ang) * 0.3, "y": p.y + 0.05, "z": p.z + sin(ang) * 0.3, "vx": cos(ang) * 0.0014, "vy": 0.0005, "vz": sin(ang) * 0.0014, "color": Color("d9d0bd"), "t0": t._ahora(), "dur": 360.0, "size": 0.05, "spin": randf() * 3})


# Cómo está puesta una pieza en el mundo, y cómo quedaría en otra casilla.
func _pose_de(v: Dictionary) -> Transform3D:
	return marco(v.x + 0.5, v.y + 0.5) * t.pose(Vector3(v.x + 0.5, 0.012, v.y + 0.5), v.yaw if v.yaw != null else 0.0, 0.0, t.TALLA)


func _pose_en(v: Dictionary, x: int, y: int) -> Transform3D:
	return marco(x + 0.5, y + 0.5) * t.pose(Vector3(x + 0.5, 0.012, y + 0.5), v.yaw if v.yaw != null else 0.0, 0.0, t.TALLA)


# Una sola cae: la empujaron al pozo, se soltó de la pared o le abrieron la compuerta debajo.
# ev: { id, de, por, a, dmg, hp, sale }.
func anim_cae(ev: Dictionary) -> void:
	var v = t.views.get(ev.id)
	if v == null: return
	var p0 := _pose_de(v)
	var por: Vector3 = centro(ev.por[0], ev.por[1], 0.012) if not ev.get("por", []).is_empty() else p0.origin
	var desde := Vector3(por.x, p0.origin.y, por.z)
	var fin: Transform3D
	if ev.a != null: fin = _pose_en(v, ev.a[0], ev.a[1])
	else: fin = Transform3D(p0.basis, Vector3(por.x, -Cruz.PASO - 12.0, por.z))
	var cae: float = absf(desde.y - fin.origin.y)
	v["aire"] = p0
	if desde.distance_to(p0.origin) > 0.05:
		await t.tween(170, func(k: float) -> void: v.aire = Transform3D(p0.basis, p0.origin.lerp(desde, k)))
	_mirar_caida(fin.origin.y if ev.a != null else -float(Cruz.PASO))
	t._son("desliza")
	var q0 := p0.basis.get_rotation_quaternion()
	var q1 := fin.basis.get_rotation_quaternion()
	var esc := p0.basis.get_scale()
	await t.tween(140.0 + 95.0 * sqrt(cae) * 1.6, func(k: float) -> void:
		var alto := lerpf(desde.y, fin.origin.y, k * k)
		var lado := smoothstep(0.6, 1.0, k)
		var b := Basis(q0.slerp(q1, smoothstep(0.0, 0.8, k))) * Basis(Vector3.RIGHT, sin(k * PI) * 0.5)
		v.aire = Transform3D(b.scaled(esc), Vector3(lerpf(desde.x, fin.origin.x, lado), alto, lerpf(desde.z, fin.origin.z, lado)))
		if ev.a == null: v.alpha = 1.0 - smoothstep(0.7, 1.0, k))
	if ev.a == null:
		v.alpha = 0.0
		v.erase("aire")
		return
	v.erase("aire")
	t.place(ev.id, ev.a[0], ev.a[1])
	t._son("golpe_fuerte" if int(ev.dmg) >= 5 else "cae")
	polvo(fin.origin, 7)
	if int(ev.dmg) > 0:
		v.hp = int(ev.hp)
		v.flash = t._ahora() + 130
		t.number(v, "-%d" % int(ev.dmg), Color("ffd9c9"))
		if int(ev.dmg) >= 5: t.shake(120)
	await t.pause(200)


# Que se vea adónde cae: si es a otro piso, la cámara se aleja hasta que entran los dos.
func _mirar_caida(y: float) -> void:
	if y < _nivel - 1.0 and not entera(): t.zoom_to(zoom_entera())


# Un mosquito vuela de una cara a otra.
func anim_vuelo(id: String, x: int, y: int) -> void:
	var v = t.views.get(id)
	if v == null: return
	var p0 := _pose_de(v)
	var fin := _pose_en(v, x, y)
	var camino: Array = Game.fly_path(s, roundi(v.x), roundi(v.y), x, y).map(func(c): return Vector3(c.x + 0.5, c.y + 0.45, FONDO - c.z - 0.5))
	camino[0] = p0.origin
	camino[-1] = fin.origin
	if camino.size() > 1:
		v["aire"] = p0
		t._son("desliza", -6.0)
		var q0 := p0.basis.get_rotation_quaternion()
		var q1 := fin.basis.get_rotation_quaternion()
		var esc := p0.basis.get_scale()
		await t.tween(90.0 + 62.0 * camino.size(), func(k: float) -> void:
			var u: float = k * (camino.size() - 1)
			var i := mini(int(u), camino.size() - 2)
			var a: Vector3 = camino[maxi(0, i - 1)]
			var b: Vector3 = camino[i]
			var c: Vector3 = camino[i + 1]
			var d: Vector3 = camino[mini(camino.size() - 1, i + 2)]
			v.aire = Transform3D(Basis(q0.slerp(q1, smoothstep(0.25, 1.0, k))).scaled(esc), b.cubic_interpolate(c, a, d, u - i)))
		v.erase("aire")
	t.place(id, x, y)
	t._hl_sucio = true


# Los que se meten por las juntas de una compuerta. lista: avisos «spawn», con su racimo.
func anim_brotan(lista: Array) -> void:
	var van := []
	for ev in lista:
		var u = Game.unit_by_id(s, ev.id)
		if u == null: continue
		var v: Dictionary = t.add_view(u)
		t.place(ev.id, ev.x, ev.y)
		v.alpha = 0.0
		var fin := _pose_en(v, ev.x, ev.y)
		var r := int(ev.get("racimo", -1))
		var de := fin.origin - Vector3(0, 0.9, 0)
		if r >= 0:
			var x := nave.transform * _en_la_nave(r, r)
			de = x * Vector3(3.5 + randf_range(-2.4, 2.4), -0.5, FONDO - Cruz.abertura(r, r)[1] - 0.5 + (1.5 if randf() < 0.5 else -1.5))
		v["aire"] = Transform3D(fin.basis, de)
		van.append({"v": v, "de": de, "fin": fin, "n": x_normal(r), "t": randf() * 0.25})
	if van.is_empty(): return
	t._son("enjambre")
	await t.tween(620, func(k: float) -> void:
		for e in van:
			var u := clampf((k - e.t) / 0.75, 0.0, 1.0)
			var p: Vector3 = (e.de as Vector3).lerp(e.fin.origin, smoothstep(0.0, 1.0, u)) + (e.n as Vector3) * 1.1 * sin(u * PI)
			e.v.aire = Transform3D(e.fin.basis, p)
			e.v.alpha = minf(1.0, u * 3.0))
	for e in van:
		e.v.erase("aire")
		e.v.alpha = 1.0
	t._hl_sucio = true
	await t.pause(160)


# Hacia adentro de una punta, desde su compuerta.
func x_normal(r: int) -> Vector3:
	return nave.transform.basis * _en_la_nave(r, r).basis.y if r >= 0 else Vector3.ZERO


# Por la escalerilla del pozo, de un piso a otro.
func anim_trepa(ev: Dictionary) -> void:
	var v = t.views.get(ev.id)
	if v == null: return
	var p0 := _pose_de(v)
	var fin := _pose_en(v, ev.a[0], ev.a[1])
	var borde := Vector3(p0.origin.x, 0, p0.origin.z)
	var k_pozo: int = Cruz.pozo(_g)[1]
	borde.z += signf((FONDO - k_pozo - 0.5) - p0.origin.z) * 0.62
	v["aire"] = p0
	_mirar_caida(minf(fin.origin.y, p0.origin.y))
	t._son("desliza")
	await t.tween(720, func(k: float) -> void:
		var hacia := smoothstep(0.0, 0.18, k) * (1.0 - smoothstep(0.82, 1.0, k))
		var pos := p0.origin.lerp(fin.origin, smoothstep(0.18, 0.82, k))
		pos.z = lerpf(pos.z, borde.z, hacia)
		v.aire = Transform3D(p0.basis, pos + Vector3(0, 0.05 * absf(sin(k * 18.0)), 0)))
	v.erase("aire")
	t.place(ev.id, ev.a[0], ev.a[1])
	t._son("apoya")


func anim_compuerta(ev: Dictionary) -> void:
	if ev.abre: _abiertas[int(ev.r)] = true
	else: _abiertas.erase(int(ev.r))
	for i in range(s.manivelas.size()):
		if int(s.manivelas[i].r) != int(ev.r) or not _ruedas.has(i): continue
		for n in _ruedas[i]:
			var de: Transform3D = n.transform
			t.tween(700, func(k: float) -> void: n.transform = de * Transform3D(Basis(Vector3.UP, TAU * smoothstep(0.0, 1.0, k) * (1.0 if ev.abre else -1.0)), Vector3.ZERO))
	t._son("compuerta", 0.0, 1.0 if ev.abre else 0.86)
	t._hl_sucio = true
	await t.pause(460)


# Lo que le cayó encima a un racimo y, si ya no aguanta, cómo se desprende.
func anim_racimo(ev: Dictionary) -> void:
	var g: Dictionary = _grupos[int(ev.r)]
	if not ev.cae:
		t._son("golpe")
		await t.tween(260, func(k: float) -> void: g.nodo.transform = (g.de as Transform3D) * Transform3D(Basis(), Vector3(0, 0.22 * sin(k * PI), 0)))
		return
	if not entera():
		t.zoom_to(zoom_entera())
		await t.pause(380)
	t.shake(420)
	t._son("desprende")
	g["suelto"] = true
	var gira := Vector3(0.5, 0.3, 1).normalized()
	await t.tween(1700, func(k: float) -> void:
		g.nodo.transform = (g.de as Transform3D) * Transform3D(Basis(gira, 1.1 * k * k), Vector3(0, 18.0 * k * k, 0)))
	g.nodo.visible = false
	g.erase("suelto")


# El final: la nave acelera y se para de punta. Lo que no está sujeto se va hacia atrás; las paredes del
# fondo ceden y se ve el planeta.
func anim_de_punta(ev: Dictionary) -> void:
	_poner_planeta()
	t.zoom_to(zoom_entera() * 1.02)
	de_punta = 0.001
	t._son("motores")
	var quedan := {}
	for id in ev.sostienen: quedan[id] = true
	for id in ev.por: quedan[id] = true
	var van := []
	for u in s.units:
		var v = t.views.get(u.id)
		if v == null or v.alpha <= 0.0 or quedan.has(str(u.id)): continue
		van.append({"v": v, "p0": _pose_de(v), "t": randf() * 0.18, "gira": Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5).normalized()})
	for c in van: c.v["aire"] = c.p0
	t.shake(1500)
	await t.tween(1100, func(k: float) -> void:
		de_punta = maxf(0.001, k))
	t._son("desprende")
	t.shake(900)
	await t.tween(2600, func(k: float) -> void:
		for i in range(_fondos.size()):
			var n: Node3D = _fondos[i]
			var u := clampf(k * 1.25 - 0.05 * i, 0.0, 1.0)
			n.position.z = -46.0 * u * u
			n.rotation = Vector3(0.9 * u * (1 if i % 2 else -1), 0.6 * u * (1 if i % 3 else -1), 0.2 * u)
			n.visible = u < 0.98
		for c in van:
			var u := clampf((k - c.t) / 0.72, 0.0, 1.0)
			var p: Transform3D = c.p0
			c.v.aire = Transform3D(Basis(c.gira, 3.4 * u * u) * p.basis, p.origin + Vector3(0, 0.25 * sin(u * PI), -52.0 * u * u))
			c.v.alpha = 1.0 - smoothstep(0.8, 1.0, u))
	for c in van:
		c.v.alpha = 0.0
		c.v.erase("aire")
	await t.pause(900)


func _poner_planeta() -> void:
	if _planeta != null: return
	var esfera := SphereMesh.new()
	esfera.radius = 92.0
	esfera.height = 184.0
	esfera.radial_segments = 72
	esfera.rings = 36
	_mat_planeta = ShaderMaterial.new()
	_mat_planeta.shader = SH_PLANETA
	_mat_planeta.set_shader_parameter("sol", Vector3(-0.42, 0.62, 0.66))
	_planeta = MeshInstance3D.new()
	_planeta.mesh = esfera
	_planeta.material_override = _mat_planeta
	_planeta.position = Vector3(20, -34, -240)
	_planeta.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_planeta)
