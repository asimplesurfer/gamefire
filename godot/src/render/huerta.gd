extends Node3D
# La huerta: todo lo que va de bulto en la sala de agricultura (kind "cosecha"). El piso lo
# pinta src/render/huerta.js; acá van las piezas de tools/tallas/huerta.py:
#
#   los cultivos     una planta por casilla, repetida con un MultiMesh por cultivo. Crecen
#                    con los turnos, el fruto toma color cuando el cantero ya rinde el doble,
#                    y se aplastan donde hay alguien parado
#   el nido          sobre los canteros infestados
#   el árbol         el tronco y una copa de cientos de ramitas (un MultiMesh). Es enorme y tapa
#                    media sala, así que se abre, hoja por hoja, donde haya alguien o algo que
#                    mirar (ver «lo que el árbol deja ver»)
#   el perforador    la cabeza y siete anillos ensartados en un recorrido que entra por el
#                    casco, llega al árbol y baja por el piso
#   lo que deja      el tronco tendido, la copa desarmada y el borde roto del hoyo
#
# Lo que se ve de los canteros es una copia (visto): cambia cuando el tablero cuenta lo que
# pasó, no cuando las reglas ya lo decidieron (ver sincronizar).

const Game = preload("res://src/core/game.gd")
const Terreno = preload("res://src/render/terreno.gd")
const Relieve = preload("res://src/render/relieve.gd")
const Perforador = preload("res://src/render/perforador.gd")
const SH_CULTIVO = preload("res://src/render/shaders/cultivo.gdshader")
const SH_COPA = preload("res://src/render/shaders/copa.gdshader")
const SH_TRONCO = preload("res://src/render/shaders/tronco.gdshader")
const SH_SOMBRA = preload("res://src/render/shaders/sombra_copa.gdshader")

const ARBOL := Vector3(11.5, 0.3, 7.5)
# La copa, en bultos: dónde va el centro de cada uno (desde el pie del árbol) y cuánto mide
# para cada lado. Las ramitas van por afuera, donde un bulto no se mete en otro.
const BULTOS := [
	[Vector3(0.1, 7.35, 0.0), Vector3(2.3, 1.5, 2.2)],
	[Vector3(2.1, 6.55, 0.75), Vector3(1.75, 1.25, 1.6)], [Vector3(0.75, 6.4, 2.15), Vector3(1.7, 1.2, 1.55)], [Vector3(-1.3, 6.6, 1.9), Vector3(1.65, 1.25, 1.55)],
	[Vector3(-2.35, 6.5, 0.1), Vector3(1.65, 1.2, 1.7)], [Vector3(-1.4, 6.65, -1.75), Vector3(1.75, 1.25, 1.55)], [Vector3(0.6, 6.5, -2.2), Vector3(1.7, 1.2, 1.5)], [Vector3(2.1, 6.4, -1.15), Vector3(1.6, 1.2, 1.55)],
	[Vector3(3.15, 5.75, -0.2), Vector3(1.15, 0.8, 1.15)], [Vector3(2.0, 5.6, 2.35), Vector3(1.15, 0.8, 1.1)], [Vector3(-0.5, 5.65, 3.1), Vector3(1.2, 0.8, 1.05)], [Vector3(-2.7, 5.75, 1.75), Vector3(1.15, 0.8, 1.15)],
	[Vector3(-2.8, 5.65, -1.45), Vector3(1.15, 0.8, 1.15)], [Vector3(-0.5, 5.75, -3.15), Vector3(1.2, 0.8, 1.05)], [Vector3(2.05, 5.6, -2.45), Vector3(1.15, 0.8, 1.1)]]
const CENTRO_COPA := Vector3(0, 6.3, 0)
const RADIO_COPA := 4.4
const TUPIDO := 7.2                          # cuántas ramitas por casilla cuadrada de copa
# y alrededor de dónde queda amontonada cuando el árbol cae
const MONTON := Vector3(18.6, 0.0, 7.5)
const POLVO := Color("9a8a74")
const ASOMADO := 2.25                        # hasta dónde asoma al romper el casco (la z de la cabeza)

var t                                        # el tablero
var s: Dictionary = {}
var _piezas := {}                            # look -> { mesh, tex }
var _luz := Vector3(0, 1, 0)
var _celdas: Array = []                      # { b, x, y, giro, azar, k, meta, dato }
var _visto := {}                             # id del cantero -> { estado, mordido }
var _rota := false                           # si ya se ve el casco roto, y el suelo que deja al cruzar
var _hundida := false
var admirar := false                         # se está hablando del árbol: la copa no se abre
var _multi := {}                             # look -> MultiMeshInstance3D
var _mats: Array = []                        # los materiales de cultivo, para pasarles la luz
var _firma := 0
var _sueltos: Array = []                     # lo que va una sola vez: { nodo, mat, tenue, velo, r }
var _hojas: Array = []                       # cada ramita, y después cada bulto: cómo va en la copa y cómo queda en el suelo
var _ramitas: MultiMeshInstance3D = null
var _grumos: MultiMeshInstance3D = null
var _tronco = null                           # el árbol en pie
var _caido = null                            # o tendido
var _sombra: MeshInstance3D = null
var _abre := PackedFloat32Array()            # por dónde se abre la copa: cuánto, en cada punto del piso
var _abre_meta := PackedFloat32Array()
var _abre_tam := Vector2i.ZERO
var _abre_firma := 0
var _abre_quieto := true
var _abre_tope := 0.0
var _abre_tex: ImageTexture = null
var _borde: MeshInstance3D = null            # los pedazos de piso alrededor del hoyo
var _puerta: MeshInstance3D = null
var _coloso: Array = []
var _s_coloso := -100.0                      # por dónde va la cabeza en su recorrido
var _coloso_quieto := false
var _grietas: MeshInstance3D = null          # el aviso de por dónde va a pasar
var _mat_grietas: ShaderMaterial
var _vera = null
var _vera_en := [0, 0]


func _init(tablero) -> void:
	t = tablero


# Lo que un mamparo no tiene que tapar, además de las piezas: Vera, en la antesala.
func a_mostrar() -> Array:
	return [_vera_en] if visible and _vera != null else []


# ---------- armar ----------

func _cargar() -> void:
	if not _piezas.is_empty():
		return
	for look in t.leer_json("res://art/huerta/huerta.json"):
		var raiz: Node = (load("res://art/huerta/%s.glb" % look) as PackedScene).instantiate()
		var malla = t._buscar_malla(raiz)
		if malla:
			_piezas[look] = {"mesh": malla.mesh, "tex": t.textura3d("res://art/huerta/%s.webp" % look)}
		raiz.free()
	var cola: Node = (load("res://art/garganta/colaMayor.glb") as PackedScene).instantiate()      # la misma que en la garganta
	_piezas["colaMayor"] = {"mesh": t._buscar_malla(cola).mesh, "tex": t.textura3d("res://art/garganta/colaMayor.webp")}
	cola.free()


func soltar() -> void:
	for n in get_children():
		n.queue_free()
	_celdas.clear()
	_visto.clear()
	_multi.clear()
	_mats.clear()
	_sueltos.clear()
	_hojas.clear()
	_ramitas = null
	_grumos = null
	_sombra = null
	_coloso.clear()
	_tronco = null
	_caido = null
	_borde = null
	_puerta = null
	_grietas = null
	_vera = null
	_firma = 0
	s = {}


# Al cambiar de estado: con canteros, arma la sala entera; sin ellos, la saca.
func poner_estado(estado: Dictionary) -> void:
	soltar()
	visible = estado.has("canteros")
	if not visible:
		return
	s = estado
	_cargar()
	admirar = false
	_hundida = s.flags.get("arrasada", false)
	_rota = _hundida or s.coloso.get("dentro", false)
	var cuantas := {}
	for b in s.canteros:
		_visto[b.id] = {"estado": b.estado, "mordido": b.mordido}
		for y in range(b.y0, b.y1 + 1):
			for x in range(b.x0, b.x1 + 1):
				cuantas[b.cultivo] = cuantas.get(b.cultivo, 0) + 1
				_celdas.append({"b": b, "x": x, "y": y, "giro": (PI if Relieve.azar(x, y, 401) < 0.5 else 0.0) + (Relieve.azar(x, y, 402) - 0.5) * 0.16,
					"azar": Relieve.azar(x, y, 403), "k": 1.0, "meta": 1.0, "dato": Color(1, 0, 0, 0), "pisada": false,
					"nido": (x * 2 + y * 3 + int(b.x0)) % 5 == 0})
	for look in cuantas:
		_multi[look] = _varias(look, cuantas[look])
	_multi["rastrojo"] = _varias("rastrojo", _celdas.size())
	_multi["nido"] = _varias("nido", _celdas.size(), 0.0, 1.0)

	for y in int(s.h):
		for x in int(s.w):
			var ch: String = s.tiles[y][x]
			if ch == "+":
				_suelta("torre", Transform3D(Basis(Vector3.UP, Relieve.azar(x, y, 404) * TAU), Vector3(x + 0.5, 0.0, y + 0.5)))
			elif ch == "&":
				var pieza = t.pieza_de("vera")
				if pieza != null:
					_vera_en = [x, y]
					_vera = _nodo(pieza, t.pose(Vector3(x + 0.5, 0.012, y + 0.5), 0.5, 0.0, t.TALLA))
					_sueltos.append(_vera)
	_grietas = MeshInstance3D.new()
	_mat_grietas = t._material(t.SH_SOBRE, t._tex_muros, 1)
	_grietas.material_override = _mat_grietas
	_grietas.mesh = ArrayMesh.new()
	_grietas.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_grietas)
	_preparar_abierto()
	_armar_arbol()
	if s.flags.get("arrasada", false):
		_tirar_arbol()
	_s_coloso = ASOMADO if s.coloso.get("dentro", false) else -100.0
	_coloso_quieto = s.coloso.get("dentro", false)
	_armar_coloso()
	for m in [_ramitas.material_override, _grumos.material_override]:
		_con_abierto(m)
	marcar_paso()
	for c in _celdas:
		_meta_de(c)
		c.k = c.meta
	_firma = 0


func _nodo(pieza: Dictionary, donde: Transform3D) -> Dictionary:
	var nodo := MeshInstance3D.new()
	nodo.mesh = pieza.mesh
	nodo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat: ShaderMaterial = t._material(t.SH_PIEZA, pieza.tex)
	mat.set_shader_parameter("alfa", 1.0)
	nodo.material_override = mat
	nodo.transform = donde
	add_child(nodo)
	return {"nodo": nodo, "mat": mat, "tenue": null, "tex": pieza.tex, "velo": 0.0}


func _suelta(look: String, donde: Transform3D) -> Dictionary:
	var n := _nodo(_piezas[look], donde)
	_sueltos.append(n)
	return n


func _varias(look: String, n: int, brisa: float = 1.0, brasa: float = 0.0, shader: Shader = SH_CULTIVO) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = _piezas[look].mesh
	mm.instance_count = n
	mm.visible_instance_count = 0
	var nodo := MultiMeshInstance3D.new()
	nodo.multimesh = mm
	nodo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	nodo.extra_cull_margin = 1000.0
	var mat: ShaderMaterial = t._material(shader, _piezas[look].tex)
	mat.set_shader_parameter("brisa", brisa)
	mat.set_shader_parameter("brasa", brasa)
	nodo.material_override = mat
	_mats.append(mat)
	add_child(nodo)
	return nodo


# ---------- los cultivos ----------

# Pone al día lo que se ve de los canteros con lo que dicen las reglas.
func sincronizar() -> void:
	for b in s.get("canteros", []):
		_mostrar(b.id, b.estado, b.mordido)


func _mostrar(id: String, estado: String, mordido: bool = false) -> void:
	_visto[id].estado = estado
	_visto[id].mordido = mordido
	_firma = 0


# Si va ese parche del piso (ver parches en art/mapa/cosecha.json), según lo que ya se vio.
func se_pinta(p: Dictionary) -> bool:
	if not visible or s.is_empty():
		return false
	if p.cuando == "coloso":
		return _rota and not _hundida
	if p.cuando == "arrasada":
		return _hundida
	for b in s.canteros:
		if int(b.x0) == int(p.x) and int(b.y0) == int(p.y):
			return Game.LETRA_DE[_visto[b.id].estado] == p.letra
	return false


# Cuánto maduró un cantero, de 0 a 1: en 1 ya rinde el doble.
func _madurez(b: Dictionary) -> float:
	if int(s.turn) >= int(b.madura):
		return 1.0
	return 0.1 + 0.6 * float(int(s.turn) - 1) / maxf(1.0, float(int(b.madura) - 1))


func _meta_de(c: Dictionary) -> void:
	var v: Dictionary = _visto[c.b.id]
	var m := _madurez(c.b)
	if v.estado == "sano":
		c.meta = (0.7 + 0.3 * m) * (0.93 + 0.14 * c.azar)
		c.dato = Color(m, 1.0 if v.mordido else 0.0, 0.0, c.azar)
	elif v.estado == "infestado":
		c.meta = 0.82 * (0.9 + 0.2 * c.azar)
		c.dato = Color(m, 0.4, 1.0, c.azar)
	elif v.estado == "cosechado":
		c.meta = 0.0
		c.dato = Color(1, 0, 0, c.azar)
	else:
		c.meta = 0.0
		c.dato = Color(0, 0.3, 1.0, c.azar)
	if c.meta > 0.0 and c.pisada:
		c.meta *= 0.34


# Cada cuadro: las casillas pisadas, y las plantas que crecen o se acuestan.
func _poner_cultivos(delta: float) -> void:
	var pisadas := {}
	for id in t.views:
		var v: Dictionary = t.views[id]
		if v.alpha > 0.3 and v.held == null and v.fall == null:
			pisadas[Game.key(roundi(v.x), roundi(v.y))] = true
	var firma: int = int(s.turn) * 7919 + 1
	for k in pisadas:
		firma = firma * 31 + int(k)
	var cambio := firma != _firma
	if cambio:
		_firma = firma
		for c in _celdas:
			c.pisada = pisadas.has(Game.key(c.x, c.y))
			_meta_de(c)
	var mueve := false
	var f: float = 1.0 if t.reduced else 1.0 - pow(0.0025, delta * t.speed)
	for c in _celdas:
		if absf(c.meta - c.k) > 0.004:
			c.k += (c.meta - c.k) * f
			mueve = true
		elif c.k != c.meta:
			c.k = c.meta
			mueve = true
	if not (cambio or mueve):
		return
	var n := {}
	for look in _multi:
		n[look] = 0
	for c in _celdas:
		var v: Dictionary = _visto[c.b.id]
		if c.k > 0.03:
			_poner_en(c.b.cultivo, n, c, Vector3(0.96, c.k, 0.96), c.dato)
		if v.estado in ["cosechado", "quemado", "arrasado"]:
			_poner_en("rastrojo", n, c, Vector3(1, 0.4 if c.pisada else 1.0, 1), Color(1, 0, 0.0 if v.estado == "cosechado" else 1.0, c.azar))
		if v.estado == "infestado" and c.nido:
			var e: float = (0.42 if c.pisada else 0.92 + 0.3 * c.azar)
			_poner_en("nido", n, c, Vector3(e, e, e), Color(1, 0, 0, c.azar))
	for look in _multi:
		_multi[look].multimesh.visible_instance_count = n[look]


func _poner_en(look: String, n: Dictionary, c: Dictionary, talla: Vector3, dato: Color) -> void:
	var mm: MultiMesh = _multi[look].multimesh
	var i: int = n[look]
	n[look] = i + 1
	mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, c.giro).scaled_local(talla), Vector3(c.x + 0.5, 0.1, c.y + 0.5)))
	mm.set_instance_custom_data(i, dato)


# ---------- el árbol ----------

func _armar_arbol() -> void:
	_tronco = _nodo(_piezas.arbol, Transform3D(Basis(Vector3.UP, 0.35), ARBOL))
	_repartir_hojas()
	_ramitas = _varias("ramo", _hojas.filter(func(h): return not h.grumo).size(), 1.0, 0.0, SH_COPA)
	_grumos = _varias("grumo", BULTOS.size(), 0.0, 0.0, SH_COPA)
	_grumos.material_override.set_shader_parameter("grumo", 1.0)
	_poner_hojas(0.0)
	# la sombra moteada que deja en el piso
	var ruido := FastNoiseLite.new()
	ruido.seed = 7
	ruido.frequency = 0.045
	ruido.fractal_octaves = 2
	var plano := PlaneMesh.new()
	plano.size = Vector2.ONE * (RADIO_COPA * 2.0 + 3.4)
	var mat := ShaderMaterial.new()
	mat.shader = SH_SOMBRA
	mat.render_priority = -2
	mat.set_shader_parameter("motas", ImageTexture.create_from_image(ruido.get_seamless_image(128, 128)))
	_sombra = MeshInstance3D.new()
	_sombra.mesh = plano
	_sombra.material_override = mat
	_sombra.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_sombra.position = Vector3(ARBOL.x, 0.011, ARBOL.z)
	add_child(_sombra)


# Dónde va cada ramita: repartidas por la cara de afuera de cada bulto, mirando hacia afuera
# y un poco hacia arriba. Las que quedan entre dos bultos van en sombra. De paso, dónde queda
# cada una cuando el árbol cae.
func _repartir_hojas() -> void:
	_hojas.clear()
	var aureo := PI * (3.0 - sqrt(5.0))
	for b in BULTOS.size():
		var c: Vector3 = BULTOS[b][0]
		var r: Vector3 = BULTOS[b][1]
		var n := roundi(4.0 * PI * pow((pow(r.x * r.y, 1.6) + pow(r.x * r.z, 1.6) + pow(r.y * r.z, 1.6)) / 3.0, 1.0 / 1.6) * TUPIDO)
		for i in n:
			var y := 1.0 - (i + 0.5) / n * 2.0
			if y < -0.62:
				break                                    # por debajo no se la mira nunca
			var a := i * aureo + b * 1.7
			var rr := sqrt(1.0 - y * y)
			var u := Vector3(sin(a) * rr, y, cos(a) * rr)
			var p := c + u * r * (0.9 + 0.16 * Relieve.azar(i, b, 431))
			var hondo := 9.0
			for o in BULTOS.size():
				if o != b:
					hondo = minf(hondo, ((p - BULTOS[o][0]) / BULTOS[o][1]).length())
			if hondo < 0.9:
				continue
			var al_sol := clampf((hondo - 0.95) / 0.45, 0.0, 1.0) * clampf(0.62 + 0.45 * y, 0.0, 1.0) * clampf(0.5 + (p.y - 5.2) / 3.2, 0.35, 1.0)
			var arriba := ((u / r).normalized() + Vector3(0, 0.55, 0)).normalized()
			_hojas.append({"grumo": false, "p": p, "q": _hacia(arriba, Relieve.azar(i, b, 432) * TAU), "e": Vector3.ONE * (0.92 + 0.34 * Relieve.azar(i, b, 433)),
				"b": b, "dato": Color(al_sol, Relieve.azar(i, b, 434) * Relieve.azar(i, b, 435), 0.0, Relieve.azar(i, b, 436)), "n": _hojas.size()})
	for b in BULTOS.size():
		_hojas.append({"grumo": true, "b": b, "p": BULTOS[b][0], "q": Quaternion.IDENTITY, "e": BULTOS[b][1] * 0.86, "dato": Color(0.25, 0, 0, 0.5), "n": b})
	var hay := []                                             # cuántas tiene cada bulto, y cuántas van
	hay.resize(BULTOS.size())
	hay.fill(0)
	for h in _hojas:
		hay[h.b] += 0 if h.grumo else 1
	var van := hay.duplicate()
	for h in _hojas:
		var i: int = h.n
		var c: Vector3 = BULTOS[h.b][0]
		var r: Vector3 = BULTOS[h.b][1]
		# cada bulto se aplasta por su lado: los de arriba quedan más lejos
		var medio := MONTON + Vector3((c.y - 6.4) * 1.9 - c.x * 0.52 + (Relieve.azar(h.b, 1, 441) - 0.5) * 0.7, 0.1 + 0.3 * Relieve.azar(h.b, 2, 441), c.z * 0.86 + (Relieve.azar(h.b, 3, 441) - 0.5) * 0.6)
		var tam := Vector3(r.x * 0.92, r.y * (0.75 + 0.35 * Relieve.azar(h.b, 4, 441)), r.z * 0.92)
		if h.grumo:
			h["fin"] = medio
			h["fin_q"] = Quaternion.IDENTITY
			h["fin_e"] = Vector3(tam.x * 0.7, tam.y * 0.62, tam.z * 0.7)
			continue
		var suelta: bool = Relieve.azar(i, 2, 450) < 0.1      # las que saltaron lejos
		van[h.b] -= 1
		var sube: float = (van[h.b] + 0.5) / hay[h.b]                # parejas por toda la mitad de arriba
		var gira: float = van[h.b] * aureo
		var u := Vector3(sin(gira) * sqrt(1.0 - sube * sube), sube, cos(gira) * sqrt(1.0 - sube * sube))
		var fin: Vector3 = medio + u * tam * (0.9 + 0.2 * Relieve.azar(i, 5, 450))
		if suelta:
			fin = Vector3(13.6 + Relieve.azar(i, 3, 450) * 8.0, 0.05, 4.3 + Relieve.azar(i, 4, 450) * 6.4)
		fin.x = minf(fin.x, 21.75)
		h["fin"] = fin
		h["fin_q"] = _hacia(Vector3.UP if suelta else ((u / tam).normalized() + Vector3(0, 0.35, 0)).normalized(), Relieve.azar(i, 6, 450) * TAU)
		h["fin_e"] = h.e * (0.7 if suelta else 0.95)


func _hacia(arriba: Vector3, giro: float) -> Quaternion:
	return Quaternion(Vector3.UP, arriba) * Quaternion(Vector3.UP, giro)


# Las hojas en su lugar. k: cuánto cayó el árbol, de 0 (en pie) a 1 (desarmado en el piso).
func _poner_hojas(k: float) -> void:
	var a := -PI * 0.5 * k * k
	var gira := Quaternion(Vector3.BACK, a)
	var pie := _pie(k)
	var suelta := clampf((k - 0.6) / 0.4, 0.0, 1.0)
	for h in _hojas:
		var donde := Transform3D(Basis(h.q).scaled_local(h.e), ARBOL + h.p)
		if k > 0.0:
			var q: Quaternion = (gira * h.q).slerp(h.fin_q, suelta)
			donde = Transform3D(Basis(q).scaled_local(h.e.lerp(h.fin_e, suelta)), (pie + gira * h.p).lerp(h.fin, suelta))
			donde.origin.y = maxf(donde.origin.y, 0.05)
		var mm: MultiMesh = (_grumos if h.grumo else _ramitas).multimesh
		mm.set_instance_transform(h.n, donde)
		mm.set_instance_custom_data(h.n, Color(h.dato.r if k < 0.6 else maxf(h.dato.r, 0.35 * suelta + 0.3 * h.dato.a), h.dato.g, suelta * h.dato.a, h.dato.a))
	for n in [_ramitas, _grumos]:
		n.multimesh.visible_instance_count = n.multimesh.instance_count
		n.material_override.set_shader_parameter("centro", (ARBOL + CENTRO_COPA + Vector3(0, -1.0, 0)).lerp(MONTON + Vector3(0, -1.6, 0), k))


func _pie(k: float) -> Vector3:
	return ARBOL + Vector3(1.6 * k, 0.12 * sin(PI * k), 0)


# Lo que deja: el árbol tendido hacia estribor, con la copa sobre las papas, y el piso roto
# alrededor del hoyo.
func _tirar_arbol() -> void:
	if _caido != null:
		return
	if _tronco != null:
		_tronco.nodo.queue_free()
		_tronco = null
	_caido = _nodo(_piezas.tronco, Transform3D(Basis(Vector3.UP, 0.03), Vector3(13.3, -0.02, 7.5)))
	_poner_hojas(1.0)
	if _sombra != null:
		_sombra.visible = false
	if _borde == null:
		_armar_borde()


# El borde del hoyo: losas y pedazos de tierra que se hundieron hacia adentro, apoyados
# contra la orilla. Tapan el corte recto de las casillas.
func _armar_borde() -> void:
	var b := Terreno.Buf.new()
	var hoyo: Array = s.coloso.get("hoyo", [])
	if hoyo.is_empty():
		return
	var losa := Color("b6bca3")
	var tierra := Color("5a4332")
	var i := 0
	for lado in [[0, -1], [1, 0], [0, 1], [-1, 0]]:
		for k in 7:
			i += 1
			var a: float = -1.5 + 0.22 + k * 0.43 + (Relieve.azar(i, k, 411) - 0.5) * 0.2
			var dentro: float = 0.1 + Relieve.azar(i, k, 412) * 0.34
			var ancho: float = 0.17 + Relieve.azar(i, k, 413) * 0.15
			var largo: float = 0.34 + Relieve.azar(i, k, 414) * 0.34
			var cae: float = 0.45 + Relieve.azar(i, k, 415) * 0.6
			var n := Vector3(lado[0], 0, lado[1])
			var u := Vector3(-lado[1], 0, lado[0])
			var c := Vector3(11.5, 0.012, 7.5) + n * (1.5 + 0.1) + u * a
			var d := (-n * cos(cae) + Vector3.DOWN * sin(cae))
			var arriba := (n * -1.0 * sin(cae) * -1.0 + Vector3.UP * cos(cae)).normalized()
			var giro: float = (Relieve.azar(i, k, 416) - 0.5) * 0.5
			var u2 := (u * cos(giro) + d * sin(giro)).normalized()
			var d2 := (d * cos(giro) - u * sin(giro)).normalized()
			var color: Color = Terreno._tint(losa, 0.72 + 0.3 * Relieve.azar(i, k, 417)) if k % 3 != 1 else Terreno._tint(tierra, 0.8 + 0.4 * Relieve.azar(i, k, 418))
			var p0 := c - u2 * ancho
			var p1 := c + u2 * ancho
			var p2 := c + u2 * ancho * 0.8 + d2 * largo
			var p3 := c - u2 * ancho * 0.86 + d2 * (largo * (0.7 + 0.3 * dentro))
			var g := arriba * 0.07
			Terreno._cara(b, [p0 + g, p1 + g, p2 + g, p3 + g], color, t._uvw, Vector3.UP)
			Terreno._cara(b, [p3 + g, p2 + g, p2, p3], Terreno._tint(color, 0.6), t._uvw, -n)
			Terreno._cara(b, [p0 + g, p3 + g, p3, p0], Terreno._tint(color, 0.75), t._uvw, -u)
			Terreno._cara(b, [p1 + g, p2 + g, p2, p1], Terreno._tint(color, 0.75), t._uvw, u)
	var malla := ArrayMesh.new()
	malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, b.arrays())
	malla.surface_set_material(0, t._mat_walls)
	_borde = MeshInstance3D.new()
	_borde.mesh = malla
	_borde.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_borde)


# ---------- lo que el árbol deja ver ----------
#
# Una cuadrícula del piso, de ABRE_Q puntos por casilla y con un margen alrededor, dice qué
# hay que ver: donde está cada pieza (y lo que ocupa de alto), la casilla del cursor con su
# cantero, las casillas marcadas y el camino del perforador. La copa y el tronco miran ahí,
# punto por punto, si lo que tapan importa (abierto.gdshaderinc).

const ABRE_Q := 2
const ABRE_MARGEN := 4

func _preparar_abierto() -> void:
	_abre_tam = Vector2i((int(s.w) + ABRE_MARGEN * 2) * ABRE_Q, (int(s.h) + ABRE_MARGEN * 2) * ABRE_Q)
	_abre.resize(_abre_tam.x * _abre_tam.y)
	_abre.fill(0.0)
	_abre_meta = _abre.duplicate()
	_abre_firma = 0
	_abre_tope = 0.0
	_abre_quieto = true
	_abre_tex = ImageTexture.create_from_image(Image.create(_abre_tam.x, _abre_tam.y, false, Image.FORMAT_L8))


# Qué hay que ver ahora: cada punto, con su radio.
func _que_importa() -> Array:
	var out := []
	if admirar and _coloso_quieto == false and _s_coloso < -50.0:
		return out
	var atras := Vector2(t._fwd.x, t._fwd.z).normalized()      # hacia dónde se corre lo que está en alto
	for it in t._visibles:
		if it.alpha > 0.2:
			var p := Vector2(it.p.x, it.p.z)
			out.append([p, 1.4])
			out.append([p + atras * 0.6, 1.2])
			out.append([p + atras * 1.15, 1.0])
	for l in [t.hl.move, t.hl.attack, t.hl.heal, t.hl.danger, Game.colossus_tiles(s)]:
		if l != null:
			for k in l:
				out.append([Vector2(Game.key_x(k) + 0.5, Game.key_y(k) + 0.5), 0.8])
	for l in [t.hl.path, t.hl.targets]:
		if l != null:
			for c in l:
				out.append([Vector2(c[0] + 0.5, c[1] + 0.5), 0.9])
	var cur = t.hl.cursor
	if cur != null:
		out.append([Vector2(cur[0] + 0.5, cur[1] + 0.5), 1.25])
		var b = Game.bed_at(s, cur[0], cur[1])
		if b != null:
			for y in range(b.y0, b.y1 + 1):
				for x in range(b.x0, b.x1 + 1):
					out.append([Vector2(x + 0.5, y + 0.5), 0.9])
	if _s_coloso > -50.0 and not _coloso.is_empty():           # el perforador, de la punta al casco
		var z := minf(_s_coloso + 1.6, ARBOL.z + 0.5)
		while z > -1.0:
			for d in [0.0, 1.2, 2.4]:
				out.append([Vector2(11.5, z) + atras * d, 1.75])
			z -= 1.0
	return out


func _abrir(delta: float) -> void:
	if _ramitas == null:
		return
	var puntos := _que_importa()
	var firma := 17
	for p in puntos:
		firma = hash([firma, roundi(p[0].x * 8.0), roundi(p[0].y * 8.0), p[1]])
	if firma != _abre_firma:
		_abre_firma = firma
		_abre_quieto = false
		_abre_meta.fill(0.0)
		# lo que cae lejos de la sombra que hace la copa en pantalla no hace falta anotarlo
		var c: Vector3 = ARBOL + CENTRO_COPA if _caido == null else MONTON + Vector3(0, 0.8, 0)
		var baja := maxf(0.12, (t._eye.y - c.y) / t._eye.y)
		var piso := Vector2(t._eye.x, t._eye.z) + Vector2(c.x - t._eye.x, c.z - t._eye.z) / baja
		var lejos := (RADIO_COPA + 2.6) / baja + 1.0 if _caido == null else 7.0
		for p in puntos:
			if p[0].distance_to(piso) < lejos or p[0].distance_to(Vector2(ARBOL.x, ARBOL.z)) < 5.0:
				_anotar(p[0], p[1])
	if _abre_quieto:
		return
	var f: float = 1.0 if t.reduced else 1.0 - pow(0.0009, delta * t.speed)
	var bytes := PackedByteArray()
	bytes.resize(_abre.size())
	_abre_quieto = true
	_abre_tope = 0.0
	for i in _abre.size():
		var v := _abre[i]
		var m := _abre_meta[i]
		if v != m:
			v += (m - v) * f
			if absf(m - v) < 0.01:
				v = m
			else:
				_abre_quieto = false
			_abre[i] = v
		if v > 0.0:
			bytes[i] = int(v * 255.0)
			_abre_tope = maxf(_abre_tope, v)
	_abre_tex.update(Image.create_from_data(_abre_tam.x, _abre_tam.y, false, Image.FORMAT_L8, bytes))


func _anotar(p: Vector2, r: float) -> void:
	var c := (p + Vector2.ONE * ABRE_MARGEN) * ABRE_Q
	var rr := r * 1.2 * ABRE_Q
	for y in range(maxi(1, floori(c.y - rr)), mini(_abre_tam.y - 1, ceili(c.y + rr))):
		for x in range(maxi(1, floori(c.x - rr)), mini(_abre_tam.x - 1, ceili(c.x + rr))):
			var d := Vector2(x + 0.5 - c.x, y + 0.5 - c.y).length() / ABRE_Q
			var v := 1.0 - smoothstep(r * 0.72, r * 1.2, d)
			var i := y * _abre_tam.x + x
			if v > _abre_meta[i]:
				_abre_meta[i] = v


func _con_abierto(m: ShaderMaterial) -> void:
	m.set_shader_parameter("abierto", _abre_tex)
	m.set_shader_parameter("abierto_donde", Vector4(-ABRE_MARGEN, -ABRE_MARGEN, float(ABRE_Q) / _abre_tam.x, float(ABRE_Q) / _abre_tam.y))


# El tronco usa el material que se aclara solo mientras haya algo abierto, o con la cámara
# metida entre las ramas.
func _aclarar(n: Dictionary) -> void:
	var va: bool = _abre_tope > 0.02 or t._eye.y < 14.0
	if va and n.tenue == null:
		n.tenue = t._material(SH_TRONCO, n.tex, -1)            # por detrás de las piezas y de los resaltes
		_con_abierto(n.tenue)
	n.velo = 1.0 if va else 0.0
	var m: ShaderMaterial = n.tenue if va else n.mat
	if n.nodo.material_override != m:
		n.nodo.material_override = m


# ---------- el perforador mayor ----------

# Un punto del recorrido de la cabeza: s es la distancia andada, contada como la z del mapa
# mientras va derecho, con el eje a esa altura. Después dobla hacia abajo y se hunde.
const CURVA := 1.9                           # el radio de la curva con la que se mete en el piso

func _recorrido(d: float, alto: float) -> Array:
	var z1 := ARBOL.z - CURVA                  # dónde empieza a doblar
	if d <= z1:
		return [Vector3(11.5, alto, d), Vector3(0, 0, 1)]
	var a := (d - z1) / CURVA
	if a < PI / 2:
		return [Vector3(11.5, alto - CURVA * (1 - cos(a)), z1 + CURVA * sin(a)), Vector3(0, -sin(a), cos(a))]
	return [Vector3(11.5, alto - CURVA - (d - z1 - CURVA * PI / 2), ARBOL.z), Vector3(0, -1, 0)]


func _armar_coloso() -> void:
	if s.flags.get("arrasada", false):
		return
	_coloso.append(_nodo(_piezas.mayor, Transform3D()))
	for i in range(1, Perforador.PARTES.size()):
		_coloso.append(_nodo(_piezas[Perforador.PARTES[i][0]], Transform3D()))
	_poner_coloso()


func _poner_coloso() -> void:
	var quieto := 0.0
	if _coloso_quieto and not t.reduced:       # espera, asomado: respira y tantea a los costados
		quieto = 1.0
	for i in _coloso.size():
		var n: Dictionary = _coloso[i]
		var d := _s_coloso - Perforador.atras(i)
		var p := _recorrido(d + quieto * 0.05 * sin(t.now / 520.0 - i * 0.5), Perforador.alto(i))
		n.nodo.visible = _s_coloso > -50.0 and d > -9.0 and p[0].y > -5.5
		if not n.nodo.visible:
			continue
		var adelante: Vector3 = p[1]
		var arriba := Vector3(0, adelante.z, -adelante.y)
		var lado := arriba.cross(adelante)
		var rolido: float = 0.09 * sin(t.now / 700.0 - i * 0.7) * quieto + (0.16 * sin(d * 2.2) if not _coloso_quieto else 0.0)
		var e: float = Perforador.grueso(i)
		n.nodo.transform = Transform3D((Basis(lado, arriba, adelante) * Basis(Vector3.BACK, rolido)).scaled_local(Vector3.ONE * e), p[0] + lado * (0.06 * sin(t.now / 900.0 - i * 0.6) * quieto))


# ---------- el aviso ----------

# Lo que hay que despejar, rodeado por una línea ámbar. Por donde va a pasar, el piso se
# resquebraja, con polvo en las grietas; donde va a caer el árbol, sombra y hojas sueltas.
func marcar_paso() -> void:
	if _grietas == null:
		return
	var casillas: Dictionary = Game.colossus_tiles(s)
	var b := Terreno.Buf.new()
	for k in casillas:
		var x := Game.key_x(k)
		var y := Game.key_y(k)
		if casillas[k] == "arbol":
			var alto: float = t.surf(x, y) + 0.016
			t._quad(b, Vector3(x, alto, y), Vector3(x + 1, alto, y), Vector3(x + 1, alto, y + 1), Vector3(x, alto, y + 1), Color(0.03, 0.07, 0.04, 0.42))
			for i in 7:
				var p := Vector2(0.1 + 0.8 * Relieve.azar(x, y, 441 + i), 0.1 + 0.8 * Relieve.azar(x, y, 451 + i))
				var q := p + Vector2.from_angle(TAU * Relieve.azar(x, y, 461 + i)) * 0.11
				_tira(b, x, y, p, q, 0.026, [Color("74ac55"), Color("4b8a47"), Color("8fb96a")][i % 3], 0.02)
		for i in 3 if casillas[k] == "paso" else 0:          # cada casilla, tres quiebres que cruzan de lado a lado
			var vertical: bool = i < 2
			var q := 0.18 + 0.64 * Relieve.azar(x, y, 421 + i)
			var antes := Vector2(q, 0) if vertical else Vector2(0, q)
			for j in range(1, 5):
				var f := j / 4.0
				var w := q + (Relieve.azar(x * 5 + j, y, 425 + i) - 0.5) * 0.34
				var p := Vector2(w, f) if vertical else Vector2(f, w)
				_tira(b, x, y, antes, p, 0.026 - 0.004 * i, Color(0.1, 0.07, 0.05, 0.85), 0.017)
				_tira(b, x, y, antes + Vector2(0.018, 0.012), p + Vector2(0.018, 0.012), 0.008, Color(1.0, 0.8, 0.5, 0.5), 0.019)
				antes = p
		for d in [[0, -1, [0, 0, 1, 0]], [0, 1, [0, 1, 1, 1]], [-1, 0, [0, 0, 0, 1]], [1, 0, [1, 0, 1, 1]]]:
			if casillas.has(Game.key(x + d[0], y + d[1])) or not Game.walkable(s, x + d[0], y + d[1]):
				continue
			var e: Array = d[2]
			var ax := clampf(e[0], 0.03, 0.97)
			var ay := clampf(e[1], 0.03, 0.97)
			var bx := clampf(e[2], 0.03, 0.97)
			var by := clampf(e[3], 0.03, 0.97)
			_tira(b, x, y, Vector2(ax, ay), Vector2(bx, by), 0.045, Color(0.12, 0.08, 0.03, 0.55), 0.021)
			_tira(b, x, y, Vector2(ax, ay), Vector2(bx, by), 0.026, Color(1.0, 0.7, 0.22, 1.0), 0.023)
	t._poner(_grietas, b)


func _tira(b, x: int, y: int, p: Vector2, q: Vector2, w: float, c: Color, alto: float) -> void:
	var d := (q - p).normalized() * w
	var n := Vector2(-d.y, d.x)
	var pts := []
	for v in [p + n, q + n, q - n, p - n]:
		pts.append(Vector3(x + v.x, t.surf(x, y) + alto, y + v.y))
	t._quad(b, pts[0], pts[1], pts[2], pts[3], c)


# ---------- los carteles ----------

# Al pie de cada cantero, una chapita oscura: qué es, cuántas cajas da (los cuadraditos;
# el segundo, hueco, hasta que madure) y lo que le esté pasando.
func dibujar(g: Control) -> void:
	if not visible or s.is_empty() or t.plain:
		return
	var letra: Font = t._fuente
	var alto := clampi(roundi(t.cam.zoom * 0.19), 9, 13)
	for b in s.canteros:
		var v: Dictionary = _visto[b.id]
		if v.estado in ["cosechado", "quemado", "arrasado"]:
			continue
		var borde: Vector3 = [Vector3((b.x0 + b.x1 + 1) / 2.0, 0.1, b.y1 + 1.02), Vector3(b.x0 - 0.02, 0.1, (b.y0 + b.y1 + 1) / 2.0),
			Vector3((b.x0 + b.x1 + 1) / 2.0, 0.1, b.y0 - 0.02), Vector3(b.x1 + 1.02, 0.1, (b.y0 + b.y1 + 1) / 2.0)][t.frente()]
		var q: Vector3 = t.project(borde.x, borde.y, borde.z)
		if q.z <= 0:
			continue
		var rinde := 0
		var nota := ""
		var tono := Color(0.86, 0.92, 0.88)
		if v.estado == "infestado":
			var n: int = Game.sprout_in(s, b)
			nota = "" if n < 0 else ("brota ahora" if n == 0 else "brota en %d" % n)
			tono = Color(1.0, 0.62, 0.86)
		else:
			rinde = Game.yield_of(s, b)
			if v.mordido:
				nota = "mordido"
				tono = Color(1.0, 0.8, 0.42)
		var nombre: String = b.name
		var w1: float = letra.get_string_size(nombre, HORIZONTAL_ALIGNMENT_LEFT, -1, alto).x
		var w2: float = letra.get_string_size(nota, HORIZONTAL_ALIGNMENT_LEFT, -1, alto).x if nota != "" else 0.0
		var lado := alto * 0.62
		var w3: float = 2.0 * (lado + 3.0) if rinde > 0 else 0.0
		var ancho: float = w1 + (w2 + 7.0 if w2 > 0 else 0.0) + (w3 + 6.0 if w3 > 0 else 0.0) + 14.0
		var caja := Rect2(roundf(q.x - ancho / 2), roundf(q.y - 1.0), ancho, alto + 7.0)
		var filo := Color.TRANSPARENT
		if v.mordido or v.estado == "infestado":
			filo = Color(tono, 0.45 + (0.4 * sin(t.now / 260.0) if v.mordido else 0.2))
		_placa(g, caja, Color(0.05, 0.08, 0.09, 0.78), filo)
		var x: float = caja.position.x + 7.0
		var y: float = caja.position.y + alto + 1.5
		g.draw_string(letra, Vector2(x, y), nombre, HORIZONTAL_ALIGNMENT_LEFT, -1, alto, Color(0.93, 0.96, 0.92))
		x += w1 + 7.0
		if rinde > 0:
			for i in 2:
				var r := Rect2(x, caja.position.y + (caja.size.y - lado) / 2, lado, lado)
				if i < rinde:
					g.draw_rect(r, Color(0.56, 0.8, 0.4))
				else:
					g.draw_rect(r.grow(-0.5), Color(0.56, 0.8, 0.4, 0.6), false, 1.0)
				x += lado + 3.0
			x += 4.0
		if nota != "":
			g.draw_string(letra, Vector2(x, y), nota, HORIZONTAL_ALIGNMENT_LEFT, -1, alto, tono)


# Una chapita con las puntas cortadas y, si hace falta, un filo.
func _placa(g: Control, r: Rect2, color: Color, filo: Color) -> void:
	const Q := 2.5
	var a := r.position
	var b := r.end
	g.draw_rect(Rect2(a.x, a.y + Q, r.size.x, r.size.y - Q * 2.0), color)
	t._plano(g, [Vector2(a.x + Q, a.y), Vector2(b.x - Q, a.y), Vector2(b.x, a.y + Q), Vector2(a.x, a.y + Q)], [color])
	t._plano(g, [Vector2(a.x, b.y - Q), Vector2(b.x, b.y - Q), Vector2(b.x - Q, b.y), Vector2(a.x + Q, b.y)], [color])
	if filo.a > 0.0:
		var pts := [Vector2(a.x + Q, a.y), Vector2(b.x - Q, a.y), Vector2(b.x, a.y + Q), Vector2(b.x, b.y - Q), Vector2(b.x - Q, b.y), Vector2(a.x + Q, b.y), Vector2(a.x, b.y - Q), Vector2(a.x, a.y + Q)]
		for i in pts.size():
			g.draw_line(pts[i], pts[(i + 1) % pts.size()], filo, 1.0)


# ---------- cada cuadro ----------

func poner(delta: float, luz: Vector3) -> void:
	if not visible or s.is_empty():
		return
	if luz != _luz:
		_luz = luz
		for m in _mats:
			m.set_shader_parameter("luz", luz)
	_poner_cultivos(delta)
	_abrir(delta)
	for n in [_tronco, _caido]:
		if n != null:
			_aclarar(n)
	if _coloso_quieto:
		_poner_coloso()
	if _mat_grietas != null:
		_mat_grietas.set_shader_parameter("alfa", 0.74 + 0.26 * sin(t.now / 240.0))
	for lista in [_sueltos, _coloso, [_tronco] if _tronco != null else [], [_caido] if _caido != null else []]:
		for n in lista:
			if n.nodo.visible:
				(n.tenue if n.velo > 0.0 else n.mat).set_shader_parameter("luz", n.nodo.transform.basis.orthonormalized().transposed() * luz)


# ---------- lo que pasa ----------

func _centro(b: Dictionary) -> Vector3:
	return Vector3((b.x0 + b.x1 + 1) / 2.0, 0.3, (b.y0 + b.y1 + 1) / 2.0)


# Hojas (o lo que sea) que saltan de un cantero.
func _vuelan(b: Dictionary, colores: Array, n: int, fuerza: float = 1.0, dura: float = 700.0) -> void:
	for i in n:
		var a := randf() * TAU
		var v := (0.0004 + randf() * 0.0012) * fuerza
		t._fx.append({"type": "dot", "x": b.x0 + randf() * (b.x1 - b.x0 + 1), "y": 0.25 + randf() * 0.35, "z": b.y0 + randf() * (b.y1 - b.y0 + 1),
			"vx": cos(a) * v, "vy": (0.0014 + randf() * 0.002) * fuerza, "vz": sin(a) * v, "color": colores[i % colores.size()],
			"t0": t._ahora() + randf() * 160.0, "dur": dura * (0.7 + 0.6 * randf()), "size": 0.045 + randf() * 0.035, "spin": randf() * 6})


# Se cosecha un cantero: las plantas se acuestan y queda el rastrojo.
func anim_cosechar(ev: Dictionary) -> void:
	var b = Game.bed_by_id(s, ev.bed)
	t._son("cosecha")
	_vuelan(b, [Color("8fb96a"), Color("5d8942"), Color("dba63e")], 26)
	await t.pause(160)
	_mostrar(b.id, "cosechado")
	t.repaint()
	await t.pause(420)


# Le prenden fuego: las llamas corren de una punta a la otra y dejan ceniza.
func anim_quemar(ev: Dictionary) -> void:
	var b = Game.bed_by_id(s, ev.bed)
	t._son("fuego")
	for ronda in 11:
		var k := (ronda + 1) / 11.0                         # el frente del fuego, de una punta a la otra
		_arde(b, k, 9)
		if ronda == 6:
			_mostrar(b.id, "quemado")
			t.repaint()
		await t.pause(90)
	await t.pause(380)


# Las llamas suben desde las plantas, del amarillo al rojo, y encima el humo.
func _arde(b: Dictionary, hasta: float, n: int) -> void:
	var ancho: float = (b.x1 - b.x0 + 1) * hasta
	for i in n:
		var x: float = b.x0 + ancho * sqrt(randf())
		var z: float = b.y0 + 0.15 + randf() * (b.y1 - b.y0 + 0.7)
		var color: Color = [Color("ffd873"), Color("ff9a34"), Color("f2601f"), Color("c93a16")][i % 4]
		t._fx.append({"type": "dot", "x": x, "y": 0.12 + randf() * 0.12, "z": z, "vx": (randf() - 0.5) * 0.0004, "vy": 0.0011 + randf() * 0.0012, "vz": 0.0,
			"color": color, "t0": t._ahora() + randf() * 90.0, "dur": 380.0 + randf() * 320.0, "size": 0.07 + randf() * 0.1, "spin": randf() * 3})
	for i in 2:
		t._fx.append({"type": "puff", "x": b.x0 + ancho * randf(), "y": 0.5 + randf() * 0.3, "z": b.y0 + randf() * (b.y1 - b.y0 + 1), "vx": 0.0002, "vy": 0.0008 + randf() * 0.0005, "vz": 0.0,
			"color": Color(0.2, 0.19, 0.2), "t0": t._ahora() + 120.0, "dur": 900.0 + randf() * 500.0, "size": 0.1 + randf() * 0.1, "spin": randf() * 3})


# La plaga muerde un cantero, o lo toma.
func anim_plaga(ev: Dictionary) -> void:
	var b = Game.bed_by_id(s, ev.bed)
	if ev.t == "infest":
		t._son("infesta")
		_vuelan(b, [Color("6a4a9a"), Color("d8479a"), Color("2c2542")], 30, 0.9, 900.0)
		await t.pause(140)
		_mostrar(b.id, "infestado")
		t.repaint()
		await t.pause(520)
	else:
		t._son("muerde", -3.0)
		_vuelan(b, [Color("8fb96a"), Color("7b6a3a")], 12, 0.7)
		_mostrar(b.id, "sano", true)
		await t.pause(340)


# Los que nacen de un cantero o suben por el hoyo. Devuelve de dónde sale cada uno.
func origen(ev: Dictionary) -> Vector3:
	if ev.has("bed"):
		return Vector3(ev.x, -0.35, ev.y)
	var de := Vector2(ev.x + 0.5 - 11.5, ev.y + 0.5 - 7.5)
	var p := Vector2(11.0, 7.0) + de.limit_length(0.8)
	return Vector3(p.x, -1.4, p.y)


# Algo golpea el casco: tiembla el piso, cae polvo de la pared del fondo y se sueltan hojas.
func anim_temblor(fuerte: float = 1.0) -> void:
	t._son("temblor")
	t.shake(900 * fuerte)
	for i in 6:
		t.puff(9.0 + i, 0.9, 1.2, 2, 0.9, POLVO)
	_llueven(60)
	await t.pause(900 * fuerte)


# El árbol se sacude, y queda marcado por dónde va a cruzar y para qué lado va a caer.
func anim_marca() -> void:
	t._son("temblor")
	t.shake(500)
	_llueven(70)
	marcar_paso()
	for k in Game.colossus_tiles(s):
		if randf() < 0.45:
			t.puff(Game.key_x(k) + 0.5, 0.05, Game.key_y(k) + 0.5, 2, 0.7, POLVO)
	await t.pause(500)


# Rompe el casco y asoma. al_pasar(z) se llama a medida que avanza, con hasta dónde llegó.
func anim_sale(al_pasar: Callable) -> void:
	t._son("revienta")
	t._son("coloso")
	t.shake(1500)
	_rota = true
	t.rebuild()
	for i in 5:
		t.puff(11.5, 0.6 + 0.3 * i, 1.2, 8, 3.0, POLVO)
	_coloso_quieto = false
	var paso := func(k: float) -> void:
		_s_coloso = lerpf(-3.2, ASOMADO, t._ease(k))
		_poner_coloso()
		al_pasar.call(_s_coloso + 2.0)
	await t.tween(1150, paso)
	_coloso_quieto = true
	await t.pause(420)


# Cruza la sala, voltea el árbol y se mete en el piso.
func anim_cruza(al_pasar: Callable) -> void:
	_coloso_quieto = false
	t._son("coloso")
	t.shake(3600)
	t._poner(_grietas, null)
	var voltea := {"ya": false, "piso": false}
	var paso := func(k: float) -> void:
		var antes := _s_coloso
		_s_coloso = lerpf(ASOMADO, 20.6, k * k * (1.6 - 0.6 * k))
		_poner_coloso()
		var punta := _s_coloso + 2.0
		al_pasar.call(punta)
		if int(antes * 2.0) != int(_s_coloso * 2.0) and _s_coloso < 9.0:
			t.puff(10.4, 0.1, _s_coloso + 0.8, 4, 0.6, POLVO)
			t.puff(12.6, 0.1, _s_coloso + 0.8, 4, 0.6, POLVO)
		if punta > ARBOL.z - 1.5 and not voltea.ya:
			voltea.ya = true
			t._son("arbol")
			_caer()
		if _s_coloso > ARBOL.z - 1.6 and not voltea.piso:
			voltea.piso = true
			t._son("derrumbe")
			_hundida = true
			t.rebuild()
			if _borde == null:
				_armar_borde()
			for i in 6:
				t.puff(11.5, 0.2, 7.5, 6, 2.6, POLVO)
	await t.tween(3800, paso)
	for n in _coloso:
		n.nodo.queue_free()
	_coloso.clear()


# El árbol cae hacia estribor y su copa se desarma sobre las papas.
func _caer() -> void:
	var tronco = _tronco
	var sombra: ShaderMaterial = _sombra.material_override
	var paso := func(k: float) -> void:
		if tronco != null and k < 1.0:
			tronco.nodo.transform = Transform3D(Basis(Vector3.BACK, -PI * 0.5 * k * k) * Basis(Vector3.UP, 0.35), _pie(k))
		_poner_hojas(k)
		sombra.set_shader_parameter("fuerza", 1.0 - k)
	_llueven(70)
	await t.tween(1500, paso)
	_tirar_arbol()
	_abre_firma = 0
	t.shake(700)
	t._son("golpe_fuerte")
	_vuelan({"x0": 14, "x1": 21, "y0": 4, "y1": 10}, [Color("74ac55"), Color("4b8a47"), Color("8fb96a")], 110, 1.5, 1700.0)
	for i in 8:
		t.puff(13.6 + i * 1.05, 0.3, 7.5, 6, 2.4, POLVO)


# Hojas que se desprenden de la copa y bajan.
func _llueven(n: int) -> void:
	for i in n:
		var a := randf() * TAU
		var r := RADIO_COPA * sqrt(randf())
		t._fx.append({"type": "dot", "x": ARBOL.x + cos(a) * r, "y": 4.6 + randf() * 1.6, "z": ARBOL.z + sin(a) * r,
			"vx": (randf() - 0.5) * 0.0012, "vy": 0.0006 + randf() * 0.0012, "vz": (randf() - 0.5) * 0.0012, "color": [Color("74ac55"), Color("4b8a47"), Color("8fb96a")][i % 3],
			"t0": t._ahora() + randf() * 700.0, "dur": 1500.0 + randf() * 400.0, "size": 0.05 + randf() * 0.035, "spin": randf() * 6})


# Lo que quedaba en pie se pierde: la onda pasa por todos los canteros.
func anim_arrasa() -> void:
	sincronizar()
	t.repaint()
	for b in s.canteros:
		_vuelan(b, [Color("6d533f"), Color("5d8942"), Color("8fb96a")], 10, 1.0, 900.0)
	await t.pause(700)


# Baja la compuerta de la antesala.
func anim_cierra() -> void:
	t._son("puerta")
	if _puerta == null:
		var b := Terreno.Buf.new()
		var hojas := []
		for y in int(s.h):
			for x in int(s.w):
				if s.tiles[y][x] == "9":
					hojas.append([x, y])
		for h in hojas:
			Terreno._box(b, h[0], 0, h[1] + 0.42, h[0] + 1.0, 0.98, h[1] + 0.58, Color("8d98a3"), t._uvw)
			Terreno._box(b, h[0] + 0.02, 0.62, h[1] + 0.4, h[0] + 0.98, 0.7, h[1] + 0.6, Color("43c591"), t._uvw)
			Terreno._box(b, h[0] + 0.485, 0, h[1] + 0.41, h[0] + 0.515, 0.98, h[1] + 0.59, Color("3a4250"), t._uvw)
		var malla := ArrayMesh.new()
		malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, b.arrays())
		malla.surface_set_material(0, t._mat_walls)
		_puerta = MeshInstance3D.new()
		_puerta.mesh = malla
		_puerta.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_puerta)
	var paso := func(k: float) -> void:
		_puerta.scale.y = maxf(0.01, t._ease(k))
	await t.tween(520, paso)
	t.shake(140)
	await t.pause(300)
