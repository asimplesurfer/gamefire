extends Node3D
# Lo que hay de bulto en «La garganta» (los capítulos con kind "tunel"): el carro, el
# perforador mayor, los escombros, las columnas, la puerta de la bodega y las paredes de
# espuma, con sus animaciones. Lo usa tablero.gd, que es quien pone el piso, las paredes y
# las unidades.
#
#   - El carro (_cx, _cy: su esquina) lleva encima a los que van en él: son unidades como
#     cualquiera, paradas a ALTO_CARRO del piso (ver alto_en, que usa tablero.stand).
#   - El perforador es una cabeza, siete anillos y una cola: el mismo cuerpo que en la cosecha
#     (perforador.gd). En el túnel va delante, estirado, con la cola en _presa_x. En la sala el
#     cuerpo sigue a la cabeza (_m: el centro y hacia dónde mira) por donde ella pasó
#     (_rastro) y, si se vuelve sobre sí misma, le pasa por encima. Aturdido, se le ve la
#     garganta. Su unidad ("mayor") no tiene pieza propia en el tablero: la pone este archivo.
#   - Lo que tiene por delante en el túnel es la nave, todavía entera, y se abre a su paso:
#     eso es macizo.gd.
#   - Lo demás sale de las letras del mapa: sincronizar() pone y saca lo que haga falta.
#   - Cuatro avisos se dibujan en el piso (_marca): las maneras de manejar el carro (manejo),
#     por dónde va a embestir el perforador (embestida), dónde caería la espuma (pared) y, con
#     el perforador aturdido, las casillas de su boca: ahí se le puede pegar.

const Game = preload("res://src/core/game.gd")
const Terreno = preload("res://src/render/terreno.gd")
const Relieve = preload("res://src/render/relieve.gd")
const Macizo = preload("res://src/render/macizo.gd")
const Perforador = preload("res://src/render/perforador.gd")

const ALTO_CARRO := 0.42
const PIEZA_DE := {"|": "columna", ";": "columnaRota", "%": "escombro", "$": "espuma"}
const CUELLO := 0.5                                     # y cuánto sale el cuerpo derecho para atrás antes de doblar
const ADELANTE := 0.35                                  # cuánto asoma el eje de la cabeza por delante de su centro
const TIERRA := Color("6b5648")
const POLVO := Color("8d95a0")
const AMBAR := Color(1.0, 0.7, 0.22)
const ESPUMA := Color("e0b3b6")

const LUZ_FONDO := Color(0.6, 0.55, 0.56)               # la luz del túnel
const LUZ_SALA := Color(0.68, 0.7, 0.76)
const LUZ_FARO := Color(0.66, 0.6, 0.46)
const LUZ_GRIETA := Color(0.16, 0.42, 0.6)
const LUZ_SODIO := Color(0.62, 0.4, 0.14)
const LUZ_PUERTA := Color(0.5, 0.12, 0.08)
const LUZ_GARGANTA := Color(1.0, 0.36, 0.16)
const LUZ_ESCLUSA := Color(0.62, 0.3, 0.16)             # la que hay detrás de la puerta rota
const LUZ_SALIDA := Color(0.1, 0.62, 0.36)              # la compuerta de servicio, abierta

var t                                        # el tablero
var s: Dictionary = {}
var manejo = null                            # { opciones, elegida } mientras se maneja el carro
var embestida = null                         # lo que devuelve Game.charge_plan, o null
var pared = null                             # las casillas donde caería la espuma, o null
var _piezas := {}                            # look -> { mesh, tex, alto }
var _luz := Vector3(0, 1, 0)
var _puestas := {}                           # clave de la casilla -> { look, n, k }
var _carro = null
var _cx := 0.0
var _cy := 0.0
var _anda := 0.0                             # de 0 a 1: cuánto tiembla por ir andando
var _ladea := 0.0                            # y cuánto se inclina al cambiar de carril
var _puerta = null
var _golpe_puerta := -1.0e9
var _cuerpo: Array = []                      # la cabeza, los anillos y la cola
var _abierta = null                          # la cabeza con la garganta a la vista
var _presa_x := 100.0
var _corre := 0.0                            # cuánto serpentea
# el perforador en la sala: el centro de la cabeza, hacia dónde mira, cuánto corre (k), cuánto
# está volcado por el golpe (caida), cuánto se adelanta (empuje) y cuánto lleva acomodado el
# cuerpo (acomoda) después de frenar
var _m := {"x": 0.0, "y": 0.0, "giro": 0.0, "k": 0.0, "caida": 0.0, "empuje": 0.0, "acomoda": 0.0, "abre": 0.0, "va": false}
var _carne: Array = []                       # lo que se ve entre los anillos cuando se separan las placas (_m.abre), un nodo por hueco
var _otra_puerta = null                      # la de atrás: se la ve cuando la primera ya cedió
var _vencida := false                        # ya se la vio ceder (las reglas la dan por rota un poco antes)
var se_vacia := 0.0                          # se terminó la cuenta: la antesala se abre al vacío
var _rastro: Array = []                      # por dónde está tendido, de la cabeza para atrás
var _queda: Array = []                       # y cómo tiene que quedar
var _marca: MeshInstance3D = null
var _mat_marca: ShaderMaterial
var _firma := 0
var salida := false                         # las flechas de la compuerta de servicio están encendidas
var macizo                                   # la nave sin abrir, delante del perforador
var _polvo := 0.0                            # cuándo vuelve a caer polvo del frente


func _init(tablero) -> void:
	t = tablero


static func es_de(estado: Dictionary) -> bool:
	return estado.get("kind", "") == "tunel"


# ---------- armar ----------

func _cargar() -> void:
	if not _piezas.is_empty():
		return
	for carpeta in ["garganta", "huerta"]:
		var lista: Dictionary = t.leer_json("res://art/%s/%s.json" % [carpeta, carpeta])
		for look in lista:
			if carpeta == "huerta" and not look in ["mayor", "anilloMayor"]:
				continue
			var raiz: Node = (load("res://art/%s/%s.glb" % [carpeta, look]) as PackedScene).instantiate()
			var malla = t._buscar_malla(raiz)
			if malla:
				_piezas[look] = {"mesh": malla.mesh, "tex": t.textura3d("res://art/%s/%s.webp" % [carpeta, look]), "alto": float(lista[look].alto)}
			raiz.free()


func soltar() -> void:
	for n in get_children():
		n.queue_free()
	_puestas.clear()
	_cuerpo.clear()
	_rastro = []
	_queda = []
	macizo = null
	_carro = null
	_puerta = null
	_otra_puerta = null
	_carne.clear()
	_m.abre = 0.0
	se_vacia = 0.0
	_abierta = null
	_marca = null
	manejo = null
	embestida = null
	pared = null
	_firma = 0
	_anda = 0.0
	_ladea = 0.0
	s = {}


# Al cambiar de estado (otra partida, o la otra mitad del capítulo).
func poner_estado(estado: Dictionary) -> void:
	soltar()
	visible = es_de(estado)
	if not visible:
		return
	s = estado
	_vencida = s.has("apertura")
	_cargar()
	_marca = MeshInstance3D.new()
	_mat_marca = t._material(t.SH_SOBRE, t._tex_muros, 2)
	_marca.material_override = _mat_marca
	_marca.mesh = ArrayMesh.new()
	_marca.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_marca.extra_cull_margin = 1000.0
	add_child(_marca)
	for p in Perforador.PARTES:
		_cuerpo.append(_nodo(p[0]))
	_abierta = _nodo("mayorAbierto")
	if en_tunel():
		_cx = float(s.carro.x)
		_cy = float(s.carro.y)
		_presa_x = float(s.presa.x)
		_carro = _nodo("carro")
		macizo = Macizo.new(t, self)
		add_child(macizo)
	else:
		_puerta = _nodo("puerta")
		_puerta["look"] = "puerta"
	_recoger()
	sincronizar()


func en_tunel() -> bool:
	return s.get("parte", "") == "tunel"


func _nodo(look: String) -> Dictionary:
	var pieza: Dictionary = _piezas[look]
	var nodo := MeshInstance3D.new()
	nodo.mesh = pieza.mesh
	nodo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat: ShaderMaterial = t._material(t.SH_PIEZA, pieza.tex)
	nodo.material_override = mat
	add_child(nodo)
	return {"nodo": nodo, "mat": mat, "tenue": null, "tex": pieza.tex, "alto": pieza.alto, "velo": 0.0}


# El perforador, en su sitio según las reglas.
func _recoger() -> void:
	if en_tunel() or not s.has("mayor"):
		return
	var u = Game.unit_by_id(s, "mayor")
	_m.x = s.mayor.x + 0.5
	_m.y = s.mayor.y + 0.5
	_m.giro = atan2(float(s.mayor.dir[0]), float(s.mayor.dir[1]))
	_m.k = 0.0
	_m.empuje = 0.0
	_m.abre = 1.0 if Game.opening(s) == "detenida" else 0.0      # trabado, no se cae: se le separan las placas
	_m.caida = 0.0 if u == null or u.get("coraza", true) or _m.abre > 0.0 else 1.0
	se_vacia = 0.0
	_m.va = false
	_acomodado()


# Tendido como dicen las reglas.
func _acomodado() -> void:
	_m.acomoda = 0.0
	_queda = []
	_rastro = _centros(s.mayor.get("cola", []), Vector2(_m.x, _m.y))


# Pone y saca lo que dicen las letras del mapa. Devuelve las casillas nuevas: [[x, y, qué]].
func sincronizar() -> Array:
	if not visible:
		return []
	var quedan := {}
	var nuevas := []
	for y in int(s.h):
		for x in int(s.w):
			var ch: String = Game.floor_at(s, x, y)
			if not PIEZA_DE.has(ch):
				continue
			var k := Game.key(x, y)
			quedan[k] = true
			if _puestas.has(k) and _puestas[k].look == PIEZA_DE[ch]:
				continue
			if _puestas.has(k):
				_puestas[k].n.nodo.queue_free()
			var n := _nodo(PIEZA_DE[ch])
			_puestas[k] = {"look": PIEZA_DE[ch], "n": n, "x": x, "y": y, "k": 1.0, "cae": 0.0}
			nuevas.append([x, y, PIEZA_DE[ch]])
	for k in _puestas.keys():
		if not quedan.has(k):
			_puestas[k].n.nodo.queue_free()
			_puestas.erase(k)
	if not en_tunel():
		var parado := false
		for fila in s.tiles:
			if fila.has("@"):
				parado = true
		if parado and _carro == null:
			_carro = _nodo("carro")
			_cx = 1.0
			_cy = 7.0
		elif not parado and _carro != null:
			_carro.nodo.queue_free()
			_carro = null
		var look := "puertaVencida" if _vencida else ("puertaRota" if int(s.puerta.hp) * 2 <= int(s.puerta.max) else "puerta")
		if _puerta != null and _puerta.look != look:
			_puerta.nodo.queue_free()
			_puerta = _nodo(look)
			_puerta["look"] = look
		if _puerta != null and _vencida and _otra_puerta == null:
			_otra_puerta = _nodo("puerta")
	return nuevas


# Cuánto más arriba se para quien esté en (x, y), por ir en el carro.
func alto_en(x: int, y: int) -> float:
	if not visible or not en_tunel():
		return 0.0
	return ALTO_CARRO if x >= int(s.carro.x) and x < int(s.carro.x) + Game.LARGO and y >= int(s.carro.y) and y < int(s.carro.y) + Game.ANCHO else 0.0


# El tablero volvió a armar el piso (otra partida, una grieta, un giro de la cámara).
func al_rearmar() -> void:
	if visible and macizo != null and not macizo.queda_algo():
		macizo.poner(100.0 if Game.prey_gone(s) else _presa_x)


# La cámara giró: cambia qué lado del túnel queda adelante.
func al_girar() -> void:
	if macizo != null:
		macizo.al_girar()


# Lo que la unidad "mayor" necesita saber de su pieza (la ficha y la barra van según su alto).
func pieza_del_mayor() -> Dictionary:
	return {"mesh": _piezas.mayor.mesh, "tex": _piezas.mayor.tex, "alto": 2.0}


# ---------- las luces ----------

func fondo() -> Color:
	return LUZ_FONDO if en_tunel() else LUZ_SALA


# Las que no se mueven: [x, z, radio, color].
func luces_fijas() -> Array:
	var out := []
	for b in s.breaches:
		if b.open:
			out.append([b.x + 0.5, b.y + (1.5 if int(b.y) == 0 else -0.5), 2.4, LUZ_GRIETA])
	if en_tunel():
		return out
	for y in int(s.h):
		for x in int(s.w):
			if x <= int(s.sala.puerta.x) and (x == 0 or y == 0 or x == int(s.sala.puerta.x) or y == int(s.h) - 1) and posmod(x + y, 4) == 2 and s.tiles[y][x] == "{":
				out.append([clampf(x + 0.5, 1.2, s.w - 1.2), clampf(y + 0.5, 1.2, s.h - 1.2), 2.7, LUZ_SODIO])
	out.append([23.4, 8.5, 3.0, LUZ_PUERTA])
	return out


# Y las que sí.
func luces() -> Array:
	var out := []
	if en_tunel():
		for f in [[3.6, 2.2, 1.0], [5.6, 3.0, 0.8], [8.0, 3.8, 0.5]]:       # los faros
			out.append([_cx + f[0], _cy + 1.0, f[1], LUZ_FARO * f[2]])
	elif _m.caida > 0.5:
		out.append([_m.x + sin(_m.giro) * 1.7, _m.y + cos(_m.giro) * 1.7, 2.8, LUZ_GARGANTA * (0.7 + 0.2 * sin(t.now / 260.0))])
	elif _m.abre > 0.5:
		for c in Game.mouth_tiles(s):
			out.append([c[0] + 0.5, c[1] + 0.5 + signf(c[1] - s.mayor.y) * 0.6, 1.7, LUZ_GARGANTA * (0.5 + 0.12 * sin(t.now / 260.0 + c[0]))])
	if Game.opening(s) == "cuenta":
		out.append([4.0, 15.6, 3.2, LUZ_SALIDA])
	if not en_tunel() and s.has("apertura"):
		out.append([26.4, 8.5, 2.6, LUZ_ESCLUSA])
	return out


# ---------- cada cuadro ----------

func poner(delta: float, luz: Vector3) -> void:
	if not visible or s.is_empty():
		return
	_luz = luz
	if _carro != null:
		var tiembla: float = _anda * (0.0 if t.reduced else 1.0)
		var b := Basis(Vector3.UP, PI / 2.0 - _ladea * 0.16) * Basis(Vector3.BACK, 0.012 * tiembla * sin(t.now / 31.0) + _ladea * 0.05)
		_carro.nodo.transform = Transform3D(b, Vector3(_cx + 1.5, 0.012 * tiembla * absf(sin(t.now / 43.0)), _cy + 1.0))
		_carro.mat.set_shader_parameter("luz", b.transposed() * luz)
	for k in _puestas:
		var p: Dictionary = _puestas[k]
		var giro := 0.0
		if p.look == "escombro":
			giro = Relieve.azar(p.x, p.y, 381) * TAU
		elif p.look == "espuma":
			giro = floorf(Relieve.azar(p.x, p.y, 382) * 4.0) * PI / 2.0 + 0.2
		elif p.look == "columnaRota":
			giro = Relieve.azar(p.x, p.y, 383) * TAU
		var b := Basis(Vector3.UP, giro)
		var e: Vector3 = Vector3(1.0, p.k, 1.0) if p.look != "espuma" else Vector3(0.6 + 0.48 * p.k, p.k, 0.6 + 0.48 * p.k)
		p.n.nodo.transform = Transform3D(b.scaled_local(e), Vector3(p.x + 0.5, p.cae, p.y + 0.5))
		if p.look == "columna":
			_aclarar(p, delta)
		(p.n.tenue if p.n.velo > 0.01 else p.n.mat).set_shader_parameter("luz", b.transposed() * luz)
	if _puerta != null:
		var hace: float = (t.now - _golpe_puerta) / 420.0
		var salto := 0.0 if hace < 0.0 or hace > 1.0 else 0.1 * sin(hace * 28.0) * (1.0 - hace)
		var b := Basis(Vector3.UP, -PI / 2.0)
		_puerta.nodo.transform = Transform3D(b.scaled_local(Vector3(1.0, 1.0, 1.0)), Vector3(24.42 + salto, 0.0, 8.5))
		_puerta.mat.set_shader_parameter("luz", b.transposed() * luz)
		_puerta.mat.set_shader_parameter("destello", 0.35 * (1.0 - hace) if hace >= 0.0 and hace < 1.0 else 0.0)
		if _otra_puerta != null:                            # atravesada la primera, los golpes van contra la del fondo de la esclusa
			_puerta.nodo.position.x = 24.42
			_puerta.mat.set_shader_parameter("destello", 0.0)
			_otra_puerta.nodo.transform = Transform3D(b, Vector3(28.42 + salto, 0.0, 8.5))
			_otra_puerta.mat.set_shader_parameter("luz", b.transposed() * luz)
			_otra_puerta.mat.set_shader_parameter("destello", 0.35 * (1.0 - hace) if hace >= 0.0 and hace < 1.0 else 0.0)
	_poner_cuerpo()
	if macizo != null:
		macizo.cuadro()
		if _presa_x < 90.0 and _corre < 0.01 and not t.reduced and t.now > _polvo:       # quieto, sigue mordiendo: cae polvo del frente
			_polvo = t.now + 700.0 + randf() * 900.0
			var z: float = s.presa.y + 0.4 + randf() * (s.presa.ancho - 0.8)
			_saltan(_presa_x + s.presa.largo - 0.1, 0.9, z, 4, Macizo.COLORES, 0.7, 620.0, 1.2)
			t.puff(_presa_x + s.presa.largo - 0.3, 0.2, z, 2, 0.6, TIERRA)
	_marcar()


# Una columna que tapa a alguien (o a la casilla del cursor) se ve transparente.
func _aclarar(p: Dictionary, delta: float) -> void:
	var pie: Vector3 = t.project(p.x + 0.5, 0.0, p.y + 0.5)
	var punta: Vector3 = t.project(p.x + 0.5, p.n.alto, p.y + 0.5)
	var ancho: float = 0.62 * t._focal / maxf(1.0, pie.z)
	var tapa := false
	var mira := []
	for it in t._visibles:
		if it.u.id != "mayor":
			mira.append([it.p.x, it.p.y, it.p.z])
	if t.hl.cursor != null:
		mira.append([t.hl.cursor[0] + 0.5, 0.0, t.hl.cursor[1] + 0.5])
	for q in mira:
		var c: Vector3 = t.project(q[0], q[1] + 0.3, q[2])
		if c.z > pie.z + 0.2 and absf(c.x - pie.x) < ancho and c.y > punta.y and c.y < pie.y:
			tapa = true
			break
	var n: Dictionary = p.n
	n.velo = move_toward(n.velo, 1.0 if tapa else 0.0, 1.0 if t.reduced else delta * 5.0)
	if n.velo > 0.01:
		if n.tenue == null:
			n.tenue = t._material(t.SH_PIEZA_TENUE, n.tex, 4)
		n.tenue.set_shader_parameter("alfa", 1.0 - 0.66 * n.velo)
	var m: ShaderMaterial = n.tenue if n.velo > 0.01 else n.mat
	if n.nodo.material_override != m:
		n.nodo.material_override = m


# Dónde está la parte i sobre el recorrido puntos (del centro de la cabeza para atrás): va a
# la distancia que le toca. Lo que no entra se mete en el piso: el tercer número es cuánto.
static func _a_lo_largo(puntos: Array, largos: Array, d: float) -> Array:
	var total: float = largos[-1]
	if d >= total:
		var fin: Vector2 = puntos[-1]
		var de: Vector2 = (fin - puntos[-2]).normalized() if puntos.size() > 1 else Vector2(-1, 0)
		return [fin + de * minf(d - total, 0.8), maxf(0.0, d - total - 0.4)]
	var i := 0
	while largos[i + 1] < d:
		i += 1
	return [(puntos[i] as Vector2).lerp(puntos[i + 1], (d - largos[i]) / maxf(0.001, largos[i + 1] - largos[i])), 0.0]


# El recorrido, con los codos redondeados. Empieza un poco más adelante del centro: de ahí
# asoman las mandíbulas hasta la boca.
static func _redondear(centros: Array, frente: Vector2) -> Array:
	var p: Array = [centros[0] + frente * ADELANTE, centros[0] - frente * CUELLO]
	p.append_array(centros.slice(1))
	for vez in 2:
		var q: Array = [p[0]]
		for i in p.size() - 1:
			q.append((p[i] as Vector2).lerp(p[i + 1], 0.25))
			q.append((p[i] as Vector2).lerp(p[i + 1], 0.75))
		q.append(p[-1])
		p = q
	return p


# El piso de cada parte del cuerpo tendido por centros: [[Vector2, cuánto se hunde], …].
static func _tender(centros: Array, frente: Vector2, abre: float = 0.0) -> Array:
	var puntos := _redondear(centros, frente)
	var largos := [0.0]
	for i in range(1, puntos.size()):
		largos.append(largos[-1] + (puntos[i] as Vector2).distance_to(puntos[i - 1]))
	var out := []
	for i in Perforador.PARTES.size():
		out.append(_a_lo_largo(puntos, largos, Perforador.atras(i) + Perforador.APARTA[i] * abre))
	return out


# A qué altura va cada parte: apoyada en el piso o, donde el cuerpo se cruza consigo mismo,
# montada encima de lo que pasó antes. Lo que está al lado de una parte levantada sube con ella.
static func _alturas(sitios: Array) -> Array:
	var n := sitios.size()
	var h := []
	h.resize(n)
	for i in range(n - 1, -1, -1):
		h[i] = Perforador.alto(i) - sitios[i][1]
		for j in range(i + 3, n):
			var d: float = (sitios[i][0] as Vector2).distance_to(sitios[j][0])
			var r: float = (Perforador.radio(i) + Perforador.radio(j)) * 0.86
			if d < r and sitios[j][1] < 0.5:
				h[i] = maxf(h[i], h[j] + sqrt(r * r - d * d))
	for i in range(1, n):
		h[i] = maxf(h[i], h[i - 1] - 0.95 * (Perforador.atras(i) - Perforador.atras(i - 1)) - sitios[i][1])
	for i in range(n - 2, -1, -1):
		h[i] = maxf(h[i], h[i + 1] - 0.95 * (Perforador.atras(i + 1) - Perforador.atras(i)))
	return h


# El perforador, parte por parte: en el túnel, en fila; en la sala, tendido por donde pasó
# (_rastro, los centros de adelante hacia atrás) o, al acomodarse, entre eso y como lo dejan
# las reglas (_queda).
func _poner_cuerpo() -> void:
	if _cuerpo.is_empty():
		return
	var tunel := en_tunel()
	var u = null if tunel else Game.unit_by_id(s, "mayor")
	var v = null if tunel else t.views.get("mayor")
	var alfa: float = 1.0 if tunel else (0.0 if v == null else v.alpha)
	var vivo := 0.0 if t.reduced else 1.0
	var frente := Vector2(1, 0) if tunel else Vector2(sin(_m.giro), cos(_m.giro))
	var sitios := []
	if tunel:
		var cabeza := Vector2(_presa_x + Perforador.LARGO, s.presa.y + s.presa.ancho / 2.0)
		for i in _cuerpo.size():
			sitios.append([cabeza - Vector2(Perforador.atras(i), 0), 0.0])
	else:
		if _rastro.is_empty():
			_rastro = _centros(s.mayor.get("cola", []), Vector2(_m.x, _m.y))
		var centros := _rastro.duplicate()
		centros[0] = Vector2(_m.x, _m.y)
		sitios = _tender(centros, frente, _m.abre)
		if _m.acomoda > 0.0 and not _queda.is_empty():
			var fin := _tender(_queda, frente)
			for i in sitios.size():
				sitios[i] = [(sitios[i][0] as Vector2).lerp(fin[i][0], _m.acomoda), lerpf(sitios[i][1], fin[i][1], _m.acomoda)]
	var altos := _alturas(sitios)
	var onda: float = (_corre if tunel else maxf(_m.k, 0.25)) * vivo
	var p: Array = []
	for i in _cuerpo.size():
		var de: Vector2 = sitios[maxi(0, i - 1)][0] - sitios[mini(sitios.size() - 1, i + 1)][0]
		de = de.normalized() if de.length() > 0.05 else frente
		var respira: float = 0.03 * sin(t.now / 560.0 - i * 0.7) * vivo * (1.0 - 0.6 * _m.caida)
		var de_costado: float = (0.04 + 0.1 * onda) * sin(t.now / (150.0 if onda > 0.5 else 620.0) - i * 0.9) * vivo * (0.4 if i == 0 else 1.0)
		var q: Vector2 = sitios[i][0] + Vector2(-de.y, de.x) * de_costado
		if not tunel and i < 3:
			q += frente * _m.empuje * (1.0 - i * 0.3)
		p.append(Vector3(q.x, altos[i] + respira, q.y))
	var abierta: bool = not tunel and _m.caida > 0.5
	var cara := Vector3.ZERO
	for i in _cuerpo.size():
		var n: Dictionary = _abierta if i == 0 and abierta else _cuerpo[i]
		var recto := Vector3(frente.x, 0, frente.y)
		var delante: Vector3
		if i == 0:
			delante = recto + Vector3.UP * clampf((p[0].y - p[1].y) * 0.5, -0.6, 0.6)
			if not tunel:                                 # aturdido, la cabeza queda volcada: hacia atrás y hacia donde se mira, que se le vea la garganta
				var mira: Array = t.mamparos.HACIA_LA_CAMARA[t.frente()]
				delante += Vector3.UP * 0.3 * _m.caida + Vector3(mira[0], 0, mira[1]) * 0.3 * _m.caida + Vector3(frente.y, 0, -frente.x) * 0.07 * sin(t.now / 900.0) * vivo
		elif i == _cuerpo.size() - 1:
			delante = p[i - 1] - p[i]
		else:
			delante = p[i - 1] - p[i + 1]
		delante = delante.normalized() if delante.length() > 0.05 else recto
		if i == 0:
			cara = delante
		elif i < 3:                                       # el cuello acompaña lo que gira la cabeza: el primer anillo la mitad, el segundo un poco
			delante = delante.lerp(cara, 0.45 if i == 1 else 0.15).normalized()
		var arriba := Perforador.lomo(delante, -recto)
		var rolido: float = 0.05 * sin(t.now / 700.0 - i) * vivo + (0.1 * _m.caida if i == 0 else 0.0) + 0.1 * onda * sin(t.now / 170.0 - i * 0.8)
		var b := Basis(arriba.cross(delante), arriba, delante) * Basis(Vector3.BACK, rolido)
		n.nodo.visible = alfa > 0.02 and p[i].x < s.w + 6.0 and p[i].y > -1.4
		var talla := Vector3.ONE * Perforador.grueso(i)
		if i > 0 and i < _cuerpo.size() - 1:              # las placas, recogidas unas sobre otras
			talla.z *= 1.0 - 0.3 * _m.abre
		n.nodo.transform = Transform3D(b.scaled_local(talla), p[i])
		if alfa < 1.0 and n.tenue == null:
			n.tenue = t._material(t.SH_PIEZA_TENUE, n.tex, 4)
		var m: ShaderMaterial = n.tenue if alfa < 1.0 else n.mat
		if n.nodo.material_override != m:
			n.nodo.material_override = m
		m.set_shader_parameter("alfa", alfa)
		m.set_shader_parameter("luz", b.transposed() * _luz)
		m.set_shader_parameter("destello", 1.0 if v != null and t.now < v.flash else 0.0)
	_poner_carne(p, alfa)
	_cuerpo[0].nodo.visible = _cuerpo[0].nodo.visible and not abierta
	_abierta.nodo.visible = abierta and alfa > 0.02
	if v != null and u != null and _m.va:                 # mientras corre, su vista lo sigue (los números, la cámara)
		v.x = _m.x + frente.x * 2.0 - 0.5
		v.y = _m.y + frente.y * 2.0 - 0.5


# La carne que asoma entre los anillos que se apartan (Perforador.HUECOS): un tramo de músculo
# de una placa a la otra, encendido por dentro.
func _poner_carne(p: Array, alfa: float) -> void:
	if _m.abre <= 0.01:
		for n in _carne:
			n.visible = false
		return
	while _carne.size() < Perforador.HUECOS.size():
		var nuevo := MeshInstance3D.new()
		nuevo.mesh = Perforador.malla_de_carne()
		nuevo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.vertex_color_use_as_albedo = true
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_ALWAYS
		nuevo.material_override = mat
		add_child(nuevo)
		_carne.append(nuevo)
	for k in _carne.size():
		var i: int = Perforador.HUECOS[k]
		var a: Vector3 = p[i]
		var b: Vector3 = p[i + 1]
		var largo := a.distance_to(b)
		var n: MeshInstance3D = _carne[k]
		n.visible = alfa > 0.02 and largo > 0.05
		if not n.visible:
			continue
		var eje := (a - b) / largo
		var lomo := Perforador.lomo(eje, Vector3.UP)
		var gordo: float = (Perforador.radio(i) + Perforador.radio(i + 1)) * 0.5 * (1.0 + 0.025 * sin(t.now / 210.0 - k))
		n.transform = Transform3D(Basis(lomo.cross(eje) * gordo, lomo * gordo, eje * largo), (a + b) * 0.5)
		var brilla: float = 0.86 + 0.14 * sin(t.now / 260.0 - k * 0.8)
		(n.material_override as StandardMaterial3D).albedo_color = Color(brilla, brilla, brilla, alfa * _m.abre)


# Las casillas de una cola, como puntos del piso.
static func _centros(cola: Array, si_no: Vector2) -> Array:
	var out := []
	for c in cola:
		out.append(Vector2(c[0] + 0.5, c[1] + 0.5))
	return out if not out.is_empty() else [si_no]


# ---------- los avisos en el piso ----------

func _marcar() -> void:
	var boca := _boca_abierta()
	salida = Game.opening(s) == "cuenta" and se_vacia <= 0.0
	var firma := hash([manejo, embestida, pared, boca, salida])
	if _mat_marca != null:
		_mat_marca.set_shader_parameter("alfa", (0.8 + 0.2 * sin(t.now / 200.0)) if salida else (1.0 if embestida == null and boca.is_empty() else 0.88 + 0.12 * sin(t.now / 240.0)))
	if firma == _firma:
		return
	_firma = firma
	var b := Terreno.Buf.new()
	if manejo != null:
		_marcar_manejo(b)
	if embestida != null:
		_marcar_embestida(b)
	if pared != null:
		marcar_pared(b, false)
	for c in boca:
		_marcar_boca(b, c)
	if salida:
		for c in s.sala.apertura.compuerta:
			_marcar_salida(b, c)
	t._poner(_marca, b)


# Las flechas de la compuerta de servicio, encendidas: la luz roja de la alarma no las apaga.
func _marcar_salida(b, c: Array) -> void:
	t._rect(b, c[0], c[1], 0.03, 0.03, 0.97, 0.97, 0.03, Color(0.1, 0.5, 0.34, 0.42))
	for i in 3:
		var punta := Vector2(c[0] + 0.5, c[1] + 0.4 + 0.25 * i)
		var tono := Color(0.46, 1.0, 0.72, 0.55 + 0.22 * i)
		for lado in [-1.0, 1.0]:
			_linea(b, punta + Vector2(0.27 * lado, -0.17), punta + Vector2(-0.02 * lado, 0.012), 0.048, tono, 0.04)


# Dónde caería la espuma: de un solo trazo, con el borde por fuera, para que se vea de una mirada
# hacia qué lado va la pared. sella: cae en una grieta.
func marcar_pared(b, sella: bool) -> void:
	var borde := Color(1.0, 0.93, 0.78, 1.0) if sella else Color(1.0, 0.95, 0.95, 1.0)
	for c in pared:
		var x: int = c[0]
		var y: int = c[1]
		t._rect(b, x, y, 0.0, 0.0, 1.0, 1.0, 0.05, Color(1.0, 0.86, 0.55, 0.5) if sella else Color(ESPUMA, 0.8))
		if not pared.has([x, y - 1]): t._rect(b, x, y, 0.0, 0.0, 1.0, 0.07, 0.054, borde)
		if not pared.has([x, y + 1]): t._rect(b, x, y, 0.0, 0.93, 1.0, 1.0, 0.054, borde)
		if not pared.has([x - 1, y]): t._rect(b, x, y, 0.0, 0.0, 0.07, 1.0, 0.054, borde)
		if not pared.has([x + 1, y]): t._rect(b, x, y, 0.93, 0.0, 1.0, 1.0, 0.054, borde)


# Las casillas de la boca mientras se le puede pegar (aturdido, y ya en el piso); si no, ninguna.
func _boca_abierta() -> Array:
	if en_tunel() or s.is_empty() or _m.va or maxf(_m.caida, _m.abre) < 0.98:
		return []
	var m = Game.unit_by_id(s, "mayor")
	return [] if m == null or not m.alive or m.get("coraza", true) else Game.mouth_tiles(s)


# Una casilla donde se le puede pegar: el piso encendido del color de la garganta, con las
# cuatro esquinas marcadas.
func _marcar_boca(b, c: Array) -> void:
	var tono := Color(1.0, 0.58, 0.24)
	t._rect(b, c[0], c[1], 0.04, 0.04, 0.96, 0.96, 0.03, Color(tono, 0.9))
	for r in [[0.04, 0.04, 0.96, 0.1], [0.04, 0.9, 0.96, 0.96], [0.04, 0.1, 0.1, 0.9], [0.9, 0.1, 0.96, 0.9]]:
		t._rect(b, c[0], c[1], r[0], r[1], r[2], r[3], 0.033, Color(1.0, 0.82, 0.5, 1.0))
	for e in [[0.06, 0.06, 1, 1], [0.94, 0.06, -1, 1], [0.94, 0.94, -1, -1], [0.06, 0.94, 1, -1]]:
		var p := Vector2(c[0] + e[0], c[1] + e[1])
		_linea(b, p, p + Vector2(0.27 * e[2], 0), 0.04, Color(1.0, 0.95, 0.8, 1.0), 0.036)
		_linea(b, p, p + Vector2(0, 0.27 * e[3]), 0.04, Color(1.0, 0.95, 0.8, 1.0), 0.036)


# Una línea sobre el piso, a una altura.
func _linea(b, p: Vector2, q: Vector2, w: float, c: Color, alto: float = 0.03) -> void:
	var d := (q - p).normalized() * w
	var n := Vector2(-d.y, d.x)
	var pts := []
	for v in [p + n, q + n, q - n, p - n]:
		pts.append(Vector3(v.x, alto, v.y))
	t._quad(b, pts[0], pts[1], pts[2], pts[3], c)


func _marcar_manejo(b) -> void:
	var o = manejo.elegida
	for q in manejo.opciones:                             # a dónde puede llegar la punta del carro
		if o != null and is_same(q, o):
			continue
		var c := Vector2(q.x + Game.LARGO - 0.42, q.y + 1.0)
		var color := Color(0.75, 0.86, 1.0, 0.7)
		if not q.choque.is_empty():
			color = Color(1.0, 0.62, 0.3, 0.75)
		elif q.llega:
			color = Color(0.6, 1.0, 0.74, 0.8)
		_linea(b, c + Vector2(-0.12, -0.17), c + Vector2(0.06, 0), 0.034, color)
		_linea(b, c + Vector2(0.06, 0), c + Vector2(-0.12, 0.17), 0.034, color)
	if o == null:
		return
	var tono := Color(1.0, 0.93, 0.72, 1.0)
	if not o.choque.is_empty():
		tono = Color(1.0, 0.62, 0.3, 1.0)
	elif o.llega:
		tono = Color(0.6, 1.0, 0.74, 1.0)
	for rueda in [0.24, 1.76]:                             # las huellas que va a dejar
		for i in range(1, o.path.size()):
			var p0: Array = o.path[i - 1]
			var p1: Array = o.path[i]
			_linea(b, Vector2(p0[0] + Game.LARGO, p0[1] + rueda), Vector2(p1[0] + Game.LARGO, p1[1] + rueda), 0.05, Color(tono, 0.5), 0.026)
	var x0: float = o.x + 0.04
	var y0: float = o.y + 0.04
	var x1: float = o.x + Game.LARGO - 0.04
	var y1: float = o.y + Game.ANCHO - 0.04
	t._quad(b, Vector3(x0, 0.024, y0), Vector3(x1, 0.024, y0), Vector3(x1, 0.024, y1), Vector3(x0, 0.024, y1), Color(tono, 0.16))
	for r in [[x0, y0, x1, y0], [x1, y0, x1, y1], [x1, y1, x0, y1], [x0, y1, x0, y0]]:
		_linea(b, Vector2(r[0], r[1]), Vector2(r[2], r[3]), 0.045, tono)
	if not o.choque.is_empty():
		_estrella(b, Vector2(o.choque[1] + 0.5, o.choque[2] + 0.5), 0.42, tono)


# Un estallido: dónde va a chocar.
func _estrella(b, c: Vector2, r: float, color: Color) -> void:
	for i in 8:
		var a := i * TAU / 8.0 + 0.2
		var d := Vector2(cos(a), sin(a))
		_linea(b, c + d * r * 0.5, c + d * r * (1.25 if i % 2 == 0 else 0.95), 0.036, color, 0.05)


# Por dónde va a correr: el piso marcado en ámbar alrededor de lo que barre, unas flechas a lo
# largo del camino, y el estallido donde se va a estrellar.
func _marcar_embestida(b) -> void:
	var p: Dictionary = embestida
	var barre := {}
	for c in p.path:
		for y in range(c[1] - 1, c[1] + 2):
			for x in range(c[0] - 1, c[0] + 2):
				barre[Game.key(x, y)] = true
	for c in p.boca:
		barre[Game.key(c[0], c[1])] = true
	for k in barre:
		var x := Game.key_x(k)
		var y := Game.key_y(k)
		for d in [[0, -1, 0, 0, 1, 0], [0, 1, 0, 1, 1, 1], [-1, 0, 0, 0, 0, 1], [1, 0, 1, 0, 1, 1]]:
			if barre.has(Game.key(x + d[0], y + d[1])):
				continue
			var a := Vector2(x + clampf(d[2], 0.03, 0.97), y + clampf(d[3], 0.03, 0.97))
			var z := Vector2(x + clampf(d[4], 0.03, 0.97), y + clampf(d[5], 0.03, 0.97))
			_linea(b, a, z, 0.05, Color(0.12, 0.08, 0.03, 0.5), 0.024)
			_linea(b, a, z, 0.028, Color(AMBAR, 1.0), 0.027)
	for i in range(2, p.path.size()):
		var c0 := Vector2(p.path[i - 1][0] + 0.5, p.path[i - 1][1] + 0.5)
		var c1 := Vector2(p.path[i][0] + 0.5, p.path[i][1] + 0.5)
		var d := (c1 - c0).normalized()
		var n := Vector2(-d.y, d.x)
		for lado in [1.0, -1.0]:
			_linea(b, c1 + d * 0.3, c1 - d * 0.12 + n * 0.5 * lado, 0.05, Color(AMBAR, 0.8), 0.026)
	if not p.choque.is_empty():
		_estrella(b, Vector2(p.choque[1] + 0.5, p.choque[2] + 0.5), 0.74, Color(1.0, 0.9, 0.6, 1.0))


# ---------- los carteles ----------

func _chapita(g: Control, donde: Vector3, texto: String, tono: Color, alto: int) -> void:
	var q: Vector3 = t.project(donde.x, donde.y, donde.z)
	if q.z <= 0:
		return
	var letra: Font = t._fuente
	var ancho := letra.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, alto).x
	var caja := Rect2(roundf(q.x - ancho / 2.0 - 6.0), roundf(q.y - alto * 0.5 - 4.0), roundf(ancho + 12.0), alto + 8.0)
	g.draw_rect(caja, Color(0.05, 0.065, 0.1, 0.82))
	g.draw_rect(Rect2(caja.position, Vector2(2.0, caja.size.y)), tono)
	g.draw_string(letra, Vector2(caja.position.x + 7.0, caja.position.y + alto * 0.86 + 3.0), texto, HORIZONTAL_ALIGNMENT_LEFT, -1, alto, tono.lerp(Color.WHITE, 0.45))


func dibujar(g: Control) -> void:
	if not visible or s.is_empty() or t.plain:
		return
	var alto := clampi(roundi(t.cam.zoom * 0.2), 10, 14)
	for w in s.chicle:
		var c: Array = w.tiles[int(w.tiles.size() / 2.0)]
		var queda: int = int(w.hasta) - int(s.turn)
		if queda > 0:
			_chapita(g, Vector3(c[0] + 0.5, 1.0, c[1] + 0.5), str(queda), ESPUMA, alto)
	if en_tunel():
		return
	var p := Vector3(23.9, 2.05, 8.5)                     # la vida de la puerta de la bodega
	if s.has("apertura"):
		p.x = 28.2
		if Game.opening(s) == "detenida":
			_chapita(g, p, "Segunda puerta: %d" % int(s.apertura.quedan), Color("ff7a5c"), alto + 1)
	else:
		_chapita(g, p, "Bodega %d/%d" % [int(s.puerta.hp), int(s.puerta.max)], Color("f0a35c") if int(s.puerta.hp) > 3 else Color("ff7a5c"), alto + 1)
	if embestida != null:
		var fin: Array = embestida.path[-1]
		var donde := Vector3(fin[0] + 0.5, 0.05, fin[1] + 0.5)
		var texto := ""
		var d: Dictionary = s.sala.mayor
		if embestida.aturde:
			donde = Vector3(embestida.choque[1] + 0.5, 0.05, embestida.choque[2] + 1.1)
			texto = "Se estrella: -%d y queda aturdido" % (int(d.chicle) if str(embestida.choque[0]) == "espuma" else int(d.choque))
		elif not embestida.choque.is_empty():
			donde = Vector3(embestida.choque[1] + 0.5, 0.05, embestida.choque[2] + 1.1)
			texto = "Choca sin carrera: no se aturde"
		elif embestida.pega:
			texto = "Alcanza a quien persigue: -%d" % int(d.golpe)
		else:
			texto = "No llega"
		_chapita(g, donde, texto, AMBAR, alto + 1)


# ---------- lo que pasa ----------

func _saltan(x: float, y: float, z: float, n: int, colores: Array, fuerza: float = 1.0, dura: float = 620.0, grandes: float = 1.0) -> void:
	for i in n:
		var a := randf() * TAU
		var v := (0.0006 + randf() * 0.0022) * fuerza
		t._fx.append({"type": "dot", "x": x + (randf() - 0.5) * 0.5, "y": y + randf() * 0.3, "z": z + (randf() - 0.5) * 0.5, "vx": cos(a) * v, "vy": (0.0014 + randf() * 0.0026) * fuerza, "vz": sin(a) * v,
			"color": colores[i % colores.size()], "t0": t._ahora() + randf() * 60.0, "dur": dura * (0.7 + 0.6 * randf()), "size": (0.04 + randf() * 0.05) * grandes, "spin": randf() * 6})


# El carro anda. ev: el evento drive; gente: las vistas de los que van arriba.
func anim_carro(ev: Dictionary) -> void:
	var path: Array = ev.path
	var gente := []
	for id in ev.ids:
		var v = t.views.get(id)
		var u = Game.unit_by_id(t.s, id)
		if v != null and u != null:
			gente.append({"v": v, "dx": v.x - _cx, "dy": v.y - _cy})
	var aplasta := {}
	for id in ev.arrolla:
		var v = t.views.get(id)
		if v != null:
			aplasta[id] = v
	var n := path.size() - 1
	if n > 0:
		t._son("motor", 0.0, 0.86 + 0.05 * int(ev.v))
	var dura := 170.0 * n * (1.25 - 0.06 * int(ev.v)) + 160.0
	var paso := func(k: float) -> void:
		var e: float = k * k * (3.0 - 2.0 * k) if ev.choque.is_empty() else k * (0.55 + 0.45 * k)
		var d := e * n
		var i := mini(int(d), n - 1) if n > 0 else 0
		if n > 0:
			_cx = lerpf(path[i][0], path[i + 1][0], d - i)
			var fy: float = smoothstep(0.0, 1.0, d - i)
			_cy = lerpf(path[i][1], path[i + 1][1], fy)
			_ladea = lerpf(_ladea, float(path[i + 1][1] - path[i][1]) * sin(PI * clampf(d - i, 0.0, 1.0)), 0.5)
		_anda = sin(PI * minf(1.0, k * 1.02)) * 0.7 + 0.3
		for p in gente:
			p.v.x = _cx + p.dx
			p.v.y = _cy + p.dy
			p.v.hy = ALTO_CARRO
		t.cam.x = lerpf(t.cam.x, _cx + 4.0, 0.12)
		t.clamp_cam()
		for id in aplasta.keys():                             # los que quedan debajo
			var v: Dictionary = aplasta[id]
			if v.x < _cx + Game.LARGO and v.x > _cx - 1.0 and absf(v.y - _cy - 0.5) < 1.6:
				aplasta.erase(id)
				t._son("golpe")
				_saltan(v.x + 0.5, 0.2, v.y + 0.5, 14, [Color("6a4a9a"), Color("2c2542"), Color("9fd4a0")])
				v.alpha = 0.0
	await t.tween(dura if n > 0 else 1.0, paso)
	_anda = 0.0
	_ladea = 0.0
	_cx = float(ev.to[0])
	_cy = float(ev.to[1])
	if not ev.choque.is_empty():
		t._son("golpe_fuerte")
		t.shake(420)
		var x: float = ev.choque[1] + 0.5
		var z: float = ev.choque[2] + 0.5
		_saltan(x, 0.3, z, 26, [Color("59616e"), Color("96591c"), Color("ffd98a"), Color("2d3440")], 1.2)
		var topa := func(k: float) -> void:
			var r: float = 0.16 * sin(PI * k)
			_cx = ev.to[0] + r
			for p in gente:
				p.v.x = _cx + p.dx
				p.v.lx = 0.32 * sin(PI * k)
		await t.tween(260, topa)
		for p in gente:
			p.v.lx = 0.0
		_cx = float(ev.to[0])


# Lo que el carro hizo pedazos.
func anim_rompe(tiles: Array) -> void:
	for c in tiles:
		t.puff(c[0] + 0.5, 0.3, c[1] + 0.5, 6, 0.8, TIERRA)
		_saltan(c[0] + 0.5, 0.2, c[1] + 0.5, 10, [Color("59616e"), Color("7d5a4d"), Color("2d3440")])
	sincronizar()
	await t.pause(180)


# El perforador sigue, y abre el túnel a su paso: la nave se le deshace en la boca. La cámara
# lo acompaña. ev: { from, to, lento, sale }.
func anim_presa(ev: Dictionary) -> void:
	var se_ve: bool = float(ev.from) < _cx + 22.0
	t._son("coloso", 0.0 if se_ve else -8.0)
	t._son("derrumbe", -5.0 if se_ve else -12.0, 0.9)
	t.shake(1300 if se_ve else 400)
	var antes := {"d": float(ev.from)}
	var hasta: float = float(ev.to) + (7.0 if ev.sale else 0.0)
	if macizo != null:
		macizo.abrir(float(ev.from), hasta if not ev.sale else 100.0)
	var paso := func(k: float) -> void:
		_corre = sin(PI * k)
		_presa_x = lerpf(ev.from, hasta, t._smooth(k))
		if macizo != null:
			macizo.morder(_presa_x)
		if t.cam.tx != null:                               # lo que la cámara estuviera por hacer: ahora sigue a este
			t.stop_glide()
		t.cam.x = lerpf(t.cam.x, _presa_x + 3.2, 1.0 - pow(0.94, t._delta * 60.0))
		t.clamp_cam()
		if _presa_x - antes.d > 0.7:
			antes.d = _presa_x
			for z in [3.2, 5.8]:
				t.puff(_presa_x + 1.0, 0.15, z, 3, 0.7, TIERRA)
			_saltan(_presa_x + 1.5, 0.3, 4.5, 5, [Color("7d5a4d"), Color("59616e"), Color("2d3440")], 1.1)
	await t.tween((900.0 + 220.0 * (hasta - float(ev.from))) if not ev.sale else 2400.0, paso)
	_corre = 0.0
	_presa_x = float(ev.to) if not ev.sale else 100.0
	if macizo != null:
		macizo.morder(_presa_x)
		await t.pause(320)
		macizo.poner(_presa_x)


# Se rajó el casco, cayó escombro. lista: los eventos crack y debris seguidos.
func anim_rastro(lista: Array) -> void:
	var nuevas := sincronizar()
	for c in nuevas:
		if c[2] == "escombro":
			_puestas[Game.key(c[0], c[1])].cae = 3.0
	var raja := false
	for ev in lista:
		raja = raja or ev.t == "crack"
	if raja:
		t._son("grieta")
		t.shake(320)
		t.rebuild()
		t._hl_sucio = true
	for ev in lista:
		if ev.t != "crack":
			continue
		var hacia := 1.0 if int(ev.y) == 0 else -1.0
		_saltan(ev.x + 0.5, 0.6, ev.y + 0.5 + hacia * 0.6, 20, [Color("d8ecf6"), Color("59616e"), Color("96591c")])
		for i in 3:
			t.puff(ev.x + 0.5, 0.3 + 0.3 * i, ev.y + 0.5 + hacia * 0.7, 4, 0.7, Color("cfe6f2"))
	var caen := nuevas.filter(func(c): return c[2] == "escombro")
	if not caen.is_empty():
		var baja := func(k: float) -> void:
			for c in caen:
				var p = _puestas.get(Game.key(c[0], c[1]))
				if p != null:
					p.cae = 3.0 * (1.0 - k * k)
		await t.tween(360, baja)
		t._son("golpe")
		for c in caen:
			t.puff(c[0] + 0.5, 0.15, c[1] + 0.5, 4, 0.9, TIERRA)
	await t.pause(360)


# La espuma: el chorro, y lo que se hincha donde cae.
func anim_espuma(ev: Dictionary) -> void:
	t._son("espuma")
	var v = t.views.get(ev.id)
	var nuevas := []
	for c in ev.tiles:
		nuevas.append(Vector3(c[0] + 0.5, 0.25, c[1] + 0.5))
	if v != null:
		var de := Vector3(v.x + 0.5, v.hy + 0.75, v.y + 0.5)
		for i in 46:
			var a: Vector3 = nuevas[i % nuevas.size()] + Vector3((randf() - 0.5) * 0.7, 0, (randf() - 0.5) * 0.7)
			var dur := 300.0 + randf() * 120.0
			t._fx.append({"type": "dot", "x": de.x, "y": de.y, "z": de.z, "vx": (a.x - de.x) / dur, "vy": (a.y - de.y) / dur + 0.0012, "vz": (a.z - de.z) / dur,
				"color": ESPUMA if i % 3 else Color("f6dedf"), "t0": t._ahora() + i * 9.0, "dur": dur, "size": 0.05 + randf() * 0.05, "spin": randf() * 6})
	await t.pause(330)
	if int(ev.breach) >= 0:
		return
	sincronizar()
	var crecen := []
	for c in ev.tiles:
		var p = _puestas.get(Game.key(c[0], c[1]))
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


# Se deshace: se hunde sobre sí misma.
func anim_deshace(tiles: Array) -> void:
	var bajan := []
	for c in tiles:
		var p = _puestas.get(Game.key(c[0], c[1]))
		if p != null and p.look == "espuma":
			bajan.append(p)
	if bajan.is_empty():
		return
	var baja := func(k: float) -> void:
		for p in bajan:
			p.k = maxf(0.03, 1.0 - k)
	await t.tween(420, baja)
	sincronizar()


# --- en la sala ---

# Corre: embiste a alguien o vuelve a la puerta. ev: el evento charge. al_pasar(x, y) se
# llama con el centro a medida que avanza.
func anim_embiste(ev: Dictionary, al_pasar: Callable) -> void:
	var path: Array = ev.path
	var ataca: bool = str(ev.a) != ""
	_m.va = true
	if ataca:
		t._son("coloso")
		t.shake(500)
	var g0: float = _m.giro
	var primera: Array = path[1] if path.size() > 1 else [path[0][0] + int(ev.dir[0]), path[0][1] + int(ev.dir[1])]
	var g1 := g0 + wrapf(atan2(float(primera[0] - path[0][0]), float(primera[1] - path[0][1])) - g0, -PI, PI)
	var gira := func(k: float) -> void:                    # se vuelve hacia allá y toma envión
		_m.giro = lerpf(g0, g1, t._smooth(k))
		_m.empuje = -0.35 * sin(PI * 0.5 * k) if ataca else 0.0
		_m.caida = minf(_m.caida, 1.0 - k)
	await t.tween(420 if ataca else 300, gira)
	var n := path.size() - 1
	var antes := {"d": 0.0}
	var venia := _rastro.duplicate()                      # por donde ya estaba tendido
	_queda = _centros(ev.get("cola", []), Vector2(path[-1][0] + 0.5, path[-1][1] + 0.5))
	var corre := func(k: float) -> void:
		var e: float = k * k if ataca and not ev.choque.is_empty() else t._smooth(k)
		var d := e * n
		var i := mini(int(d), n - 1)
		var a: Array = path[i]
		var b: Array = path[i + 1]
		_m.x = lerpf(a[0], b[0], d - i) + 0.5
		_m.y = lerpf(a[1], b[1], d - i) + 0.5
		_rastro = [Vector2(_m.x, _m.y)]
		for j in range(i, 0, -1):
			_rastro.append(Vector2(path[j][0] + 0.5, path[j][1] + 0.5))
		_rastro.append_array(venia)
		var meta := atan2(float(b[0] - a[0]), float(b[1] - a[1]))
		_m.giro += wrapf(meta - _m.giro, -PI, PI) * 0.25
		_m.k = move_toward(_m.k, 1.0 if k < 0.85 or not ev.choque.is_empty() else 0.0, 0.09)
		_m.empuje = lerpf(_m.empuje, 0.0, 0.2)
		al_pasar.call(_m.x, _m.y)
		if d - antes.d > 0.6:
			antes.d = d
			t.puff(_m.x + (randf() - 0.5) * 2.0, 0.12, _m.y + (randf() - 0.5) * 2.0, 3, 0.8, POLVO)
	if n > 0:
		await t.tween(150.0 + n * (78.0 if ataca else 110.0), corre)
	_m.x = path[-1][0] + 0.5
	_m.y = path[-1][1] + 0.5
	al_pasar.call(_m.x, _m.y)
	if not ev.choque.is_empty():
		var hacia := Vector2(ev.choque[1] + 0.5 - _m.x, ev.choque[2] + 0.5 - _m.y)
		var g2: float = _m.giro + wrapf(atan2(hacia.x, hacia.y) - _m.giro, -PI, PI)
		var g3: float = _m.giro
		var topa := func(k: float) -> void:
			_m.giro = lerpf(g3, g2, k)
			_m.empuje = 0.55 * k
		await t.tween(90, topa)
		_estrellarse(ev)
		var g4: float = g2 + wrapf(atan2(float(ev.dir[0]), float(ev.dir[1])) - g2, -PI, PI)
		var rebota := func(k: float) -> void:
			_m.giro = lerpf(g2, g4, t._smooth(k))
			_m.empuje = 0.55 * (1.0 - t._ease(minf(1.0, k * 1.6)))
			_m.k = 1.0 - k
			_m.acomoda = t._smooth(k)
		await t.tween(520, rebota)
	else:
		if ataca:
			t.shake(260)
			t._son("golpe_fuerte")
		var g3: float = _m.giro
		var g4 := g3 + wrapf(atan2(float(ev.dir[0]), float(ev.dir[1])) - g3, -PI, PI)
		var k0: float = _m.k
		var junta := func(k: float) -> void:
			_m.k = k0 * (1.0 - k)
			_m.giro = lerpf(g3, g4, t._smooth(k))
			_m.empuje = 0.4 * sin(PI * k) if ataca else 0.0
			_m.acomoda = t._smooth(k)
		await t.tween(520, junta)
	_m.va = false
	_m.k = 0.0
	_m.empuje = 0.0
	_m.x = s.mayor.x + 0.5
	_m.y = s.mayor.y + 0.5
	_m.giro = atan2(float(s.mayor.dir[0]), float(s.mayor.dir[1]))
	_acomodado()
	t.place("mayor", ev.head[0], ev.head[1])


# Contra una columna, el carro o una pared de espuma.
func _estrellarse(ev: Dictionary) -> void:
	var x: float = ev.choque[1] + 0.5
	var z: float = ev.choque[2] + 0.5
	t.shake(800)
	if str(ev.choque[0]) == "espuma":
		t._son("espuma", 2.0, 0.7)
		t._son("golpe_fuerte")
		for c in ev.tiles:
			_saltan(c[0] + 0.5, 0.4, c[1] + 0.5, 20, [ESPUMA, Color("f6dedf"), Color("a9737d")], 1.2, 800.0)
	else:
		t._son("derrumbe")
		t._son("golpe_fuerte")
		_saltan(x, 0.8, z, 46, [Color("b99530"), Color("59616e"), Color("8f98a4"), Color("2d3440")], 1.6, 900.0)
		for i in 6:
			t.puff(x, 0.2 + 0.25 * i, z, 6, 1.6, POLVO)
	sincronizar()
	t.rebuild()
	t._hl_sucio = true


# Queda aturdido, con la garganta a la vista. ev: { dmg, hp }.
func anim_aturde(ev: Dictionary) -> void:
	var v = t.views.get("mayor")
	if v == null:
		return
	v.flash = t._ahora() + 180
	v.hp = int(ev.hp)
	t.number(v, "-%d" % int(ev.dmg), Color("ffe08a"))
	t._son("coloso", -4.0, 1.25)
	var cae := func(k: float) -> void:
		_m.caida = k
	await t.tween(520, cae)
	_m.caida = 1.0
	t.puff(_m.x + sin(_m.giro) * 1.8, 0.2, _m.y + cos(_m.giro) * 1.8, 8, 1.2, POLVO)
	await t.pause(420)


# Se le pasa el golpe: vuelve a cerrar la coraza.
func anim_reacciona() -> void:
	t._son("coloso", -3.0, 0.92)
	t.shake(420)
	var sube := func(k: float) -> void:
		_m.caida = 1.0 - k
		_m.empuje = 0.25 * sin(PI * k)
	await t.tween(620, sube)
	_m.caida = 0.0
	_m.empuje = 0.0
	await t.pause(160)


func anim_furia() -> void:
	t._son("coloso", 2.0, 0.8)
	t.shake(1100)
	for i in 5:
		t.puff(_m.x + (randf() - 0.5) * 3.0, 0.2, _m.y + (randf() - 0.5) * 3.0, 6, 1.4, POLVO)
	await t.pause(700)


# Un golpe a la puerta. Desde el túnel solo se oye.
func anim_golpea_puerta(ev: Dictionary) -> void:
	if ev.lejos:
		t._son("portazo", -7.0, 0.8)
		t.shake(300)
		await t.pause(520)
		return
	var golpea := func(k: float) -> void:
		_m.empuje = -0.4 * sin(PI * k / 0.6) if k < 0.6 else 0.5 * sin(PI * (k - 0.6) / 0.4)
	await t.tween(420, golpea)
	_m.empuje = 0.0
	_golpe_puerta = t.now
	t._son("portazo")
	t.shake(420)
	_saltan(23.7, 0.8, 8.5, 18, [Color("b99530"), Color("8f98a4"), Color("7a2f22")], 1.1)
	sincronizar()
	await t.pause(420)


# La puerta cedió: la atraviesa, la cabeza le queda del otro lado, en la esclusa, y el resto no
# pasa. ev: { from, head }.
func anim_traba(ev: Dictionary) -> void:
	var de: float = float(ev.from[0]) + 0.5
	_m.giro = PI / 2.0
	t._son("coloso", -4.0, 1.2)
	var toma := func(k: float) -> void:                    # carrera
		_m.x = de - 0.7 * t._smooth(k)
	await t.tween(380, toma)
	var arrima := func(k: float) -> void:
		_m.x = lerpf(de - 0.7, de + 0.5, k * k)
	await t.tween(170, arrima)
	t._son("derrumbe")
	t._son("portazo", 2.0, 0.8)
	t.shake(1100)
	de += 0.5
	_vencida = true
	sincronizar()
	t.rebuild()
	for i in 3:
		_saltan(24.2, 0.5 + 0.5 * i, 8.0 + 0.5 * i, 26, [Color("6d3a30"), Color("b99530"), Color("8f98a4"), Color("59616e")], 1.5, 900.0)
	var hasta: float = s.mayor.x + 0.5
	var entra := func(k: float) -> void:                   # de un envión, y el último tramo a la fuerza
		_m.x = lerpf(de, hasta, 0.78 * t._ease(minf(1.0, k * 1.9)) + 0.22 * t._smooth(k))
		var detras := _centros(s.mayor.cola, Vector2(_m.x, _m.y)).slice(1)
		while detras.size() > 1 and detras[0].x > _m.x - 0.45:
			detras.pop_front()
		_rastro = [Vector2(_m.x, _m.y)] + detras
		if k > 0.1 and k < 0.75 and randf() < 0.5:
			_saltan(24.5, 0.4 + randf() * 1.6, 7.3 + randf() * 2.4, 5, [Color("6d3a30"), Color("8f98a4"), Color("59616e")], 1.2, 700.0)
	await t.tween(900, entra)
	_m.x = hasta
	_acomodado()
	t.place("mayor", ev.head[0], ev.head[1])
	t.puff(23.6, 0.3, 8.5, 10, 1.6, POLVO)
	t._son("coloso", -1.0, 1.1)
	var tira := func(k: float) -> void:                    # quiere salir, y no puede
		_m.empuje = -0.22 * absf(sin(k * PI * 3.0)) * (1.0 - 0.4 * k)
	await t.tween(1100, tira)
	_m.empuje = 0.0
	await t.pause(260)


# El capitán frenó la apertura: al hacer fuerza se le separan las placas.
func anim_separa() -> void:
	t._son("coloso", 1.0, 0.86)
	t.shake(700)
	var abre := func(k: float) -> void:
		_m.abre = t._smooth(minf(1.0, k * 1.3))
		_m.empuje = 0.3 * sin(PI * k)
	await t.tween(900, abre)
	_m.abre = 1.0
	_m.empuje = 0.0
	for c in Game.mouth_tiles(s):
		_saltan(c[0] + 0.5, 0.9, c[1] + 0.5, 5, [Color("ff9a5c"), Color("d2542a"), Color("7a2f22")], 0.7)
	await t.pause(300)


# Un envión contra la segunda puerta.
func anim_envion() -> void:
	t._son("coloso", -3.0, 0.95)
	var golpea := func(k: float) -> void:
		_m.empuje = -0.3 * sin(PI * k / 0.6) if k < 0.6 else 0.4 * sin(PI * (k - 0.6) / 0.4)
	await t.tween(460, golpea)
	_m.empuje = 0.0
	_golpe_puerta = t.now
	t._son("portazo")
	t.shake(520)
	_saltan(28.1, 0.9, 8.5, 20, [Color("b99530"), Color("8f98a4"), Color("59616e")], 1.1)
	await t.pause(420)


# La antesala se abre al vacío: lo que no está atornillado sale volando hacia arriba y hacia
# afuera, con el aire. ids: a quiénes se lleva (el enjambre se va igual).
func anim_se_vacia() -> void:
	t._son("sirena", -4.0)
	t.shake(2600)
	await t.pause(520)
	t._son("racha", 3.0, 0.8)
	t._son("derrumbe", -2.0, 0.7)
	var vuelan := []
	for id in t.views:
		var v: Dictionary = t.views[id]
		if v.alpha <= 0.02 or id == "mayor":
			continue
		vuelan.append({"v": v, "x": float(v.x), "y": float(v.y), "h": float(v.hy), "va": Vector2(v.x - s.w * 0.5, v.y - s.h * 0.5) * 0.12 + Vector2(randf() - 0.5, -3.5 - 3.0 * randf()), "espera": randf() * 0.25})
	var sale := func(k: float) -> void:
		for m in vuelan:
			var e: float = clampf((k - m.espera) / 0.7, 0.0, 1.0)
			m.v.x = m.x + m.va.x * e * e
			m.v.y = m.y + m.va.y * e * e
			m.v.hy = m.h + 6.5 * e * e
			m.v.lx = 0.8 * e
			m.v.lz = 0.6 * e * signf(m.va.x)
			m.v.alpha = clampf(1.0 - (e - 0.6) / 0.4, 0.0, 1.0)
		if randf() < 0.55:
			_saltan(1.0 + randf() * (s.w - 2.0), 0.2, 1.0 + randf() * (s.h - 2.0), 4, [Color("8f98a4"), Color("59616e"), Color("b99530")], 2.6, 900.0)
	await t.tween(2300, sale)
	for m in vuelan:
		m.v.alpha = 0.0


# Se muere: se desploma y se apaga.
func anim_muere() -> void:
	t._son("coloso", 2.0, 0.62)
	t.shake(1500)
	var v: Dictionary = t.views["mayor"]
	_m.caida = 1.0 if _m.abre < 0.5 else 0.0               # trabado en la puerta no se desploma: se apaga donde está
	var fin := func(k: float) -> void:
		if randf() < 0.25:
			var p: Vector3 = _cuerpo.pick_random().nodo.position
			_saltan(p.x + (randf() - 0.5) * 2.0, 0.5, p.z + (randf() - 0.5) * 2.0, 5, [Color("ff9a5c"), Color("7a2f22"), Color("2c2542")], 1.1)
		if k > 0.6:
			v.alpha = 1.0 - (k - 0.6) / 0.4
	await t.tween(2200, fin)
	v.alpha = 0.0
	t._son("derrumbe")
	for n in _cuerpo:
		t.puff(n.nodo.position.x + (randf() - 0.5) * 1.4, 0.2, n.nodo.position.z + (randf() - 0.5) * 1.4, 6, 1.6, POLVO)
	await t.pause(500)
