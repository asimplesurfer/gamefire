extends Node3D
# Lo que hay de bulto en la nave en corte (los capítulos con kind "peso"): el gigante que tiene la popa
# en la boca, las salas que se sueltan, las palancas, los muebles y la luz. Lo usa tablero.gd, que pone
# el piso, los mamparos y las unidades.
#
# Lo que se ve es una copia (_tiles, _limite, _brazos): cambia cuando el tablero cuenta lo que pasó, no
# cuando las reglas ya lo decidieron.
#
# El aviso. En el turno de la tripulación que termina con una mordida, o con una sala que se va, el
# suelo de lo que se va a perder se oscurece (Game.doomed_by) y late una luz roja. La sala que se está
# soltando tiene su alarma prendida desde que se baja la segunda palanca.

const Game = preload("res://src/core/game.gd")
const Terreno = preload("res://src/render/terreno.gd")
const Relieve = preload("res://src/render/relieve.gd")
const SH_GIGANTE = preload("res://src/render/shaders/gigante.gdshader")

const FONDO := Color(0.6, 0.64, 0.74)                   # la luz de la nave, con los motores a tope
const LUZ_PASILLO := Color(0.3, 0.27, 0.2)
const LUZ_PUENTE := Color(0.1, 0.24, 0.32)
const LUZ_SALA := {"carga": Color(0.2, 0.14, 0.09), "taller": Color(0.26, 0.21, 0.1), "enfermeria": Color(0.22, 0.32, 0.31), "despensa": Color(0.2, 0.25, 0.14), "dormitorio": Color(0.14, 0.18, 0.3), "comedor": Color(0.36, 0.22, 0.1)}
const ALARMA := Color(0.95, 0.16, 0.1)
const BRASA := Color(0.6, 0.2, 0.07)
const OSCURO := 0.34                                    # cuánta luz le queda al suelo que se va a perder
const ALTO_PALANCA := Relieve.PALANCA                   # a qué altura va el mando
const ARRIBA := -0.62                                   # el brazo, sin bajar y bajado
const ABAJO := 1.16

const ESCALA := 9.0                                     # el gigante, respecto de la pieza
const EJE := Vector3(0.0, 0.4, 9.0)                     # por dónde pasa el eje de la cabeza
const LABIO := 3.5                                      # cuánto hay de la bisagra al borde del labio
# Las mandíbulas: en qué ángulo está cada una, desde arriba, y cuánto se abre en reposo, para tomar
# envión y al cerrarse.
const MANDIBULAS := [[30, 84, 98, 34], [90, 46, 66, 14], [150, 24, 40, 6], [210, 24, 40, 6], [270, 46, 66, 14], [330, 84, 98, 34]]
const ANILLOS := 4
const LARGO := 10.6                                     # de un anillo al siguiente

var t                                        # el tablero
var s: Dictionary = {}
var _piezas := {}                            # look -> { mesh, tex }
var _mats := {}                              # look -> su material
var _tiles: Array = []                       # el mapa, como se ve
var _limite := 0.0                           # hasta dónde llega la boca, como se ve
var _gigante: Node3D
var _mat_gigante: Array = []
var _quijadas: Array = []                    # [nodo, ángulo, cuánto se abre en cada postura]
var _postura := 0.0                          # 0, en reposo; 1, tomando envión; -1, cerrada
var _corrido := 0.0                          # cuánto se corrió la cabeza de su lugar
var _ido := false                            # ya quedó atrás
var _muebles := {}                           # casilla -> nodo
var _brazos := {}                            # casilla -> { base, brazo, mat, fondo, k }
var _fondo: ArrayMesh                        # la chapa del fondo de los nichos
var _deriva: Array = []                      # las salas que se fueron: { nodo, hacia, t0, giro }
var _caen: Array = []                        # los muebles que se tragó: { nodo, t0, desde }
var _cajas := {}                             # las que se ven, para no sacarlas antes de contar que se perdieron
var _contando := false                       # hay una animación en marcha: el aviso espera
var _aviso := {}                             # casilla -> "sala" o "boca": lo que se pierde al terminar este turno
var _aviso_de := 0                           # con qué se calculó
var _suelta := ""                            # la sala con la alarma prendida
var _version := 0                            # cambia cuando hay que volver a iluminar


func _init(tablero) -> void:
	t = tablero


static func es_de(estado: Dictionary) -> bool:
	return estado.get("kind", "") == "peso"


# ---------- armar ----------

func _pieza(look: String) -> Dictionary:
	if not _piezas.has(look):
		var de := "helada" if look.begins_with("carga") else "peso"
		var raiz: Node = (load("res://art/%s/%s.glb" % [de, look]) as PackedScene).instantiate()
		_piezas[look] = {"mesh": t._buscar_malla(raiz).mesh, "tex": t.textura3d("res://art/%s/%s.webp" % [de, look])}
		raiz.free()
	return _piezas[look]


func _material(look: String) -> ShaderMaterial:
	if not _mats.has(look):
		_mats[look] = t._material(t.SH_PIEZA, _pieza(look).tex)
	return _mats[look]


func _nodo(look: String, en: Node3D = self) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = _pieza(look).mesh
	n.material_override = _material(look)
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.extra_cull_margin = 4.0
	en.add_child(n)
	return n


func soltar() -> void:
	for n in get_children():
		remove_child(n)
		n.queue_free()
	_gigante = null
	_quijadas.clear()
	_mat_gigante.clear()
	_mats.clear()
	_muebles.clear()
	_brazos.clear()
	_deriva.clear()
	_caen.clear()
	_cajas = {}
	_postura = 0.0
	_corrido = 0.0
	_contando = false
	_aviso = {}
	_aviso_de = 0
	_suelta = ""
	_version += 1
	s = {}


func poner_estado(estado: Dictionary) -> void:
	soltar()
	if not es_de(estado):
		_piezas = {}
		return
	s = estado
	_tiles = s.tiles.duplicate(true)
	_limite = float(s.boca.f)
	_ido = s.result == "victory"
	_armar_muebles()
	_armar_palancas()
	_armar_gigante()
	_recordar_cajas()


func _pared(x: int, y: int) -> bool:
	return "ùûìîä".contains(_letra(x, y))


func _letra(x: int, y: int) -> String:
	return " " if x < 0 or y < 0 or y >= _tiles.size() or x >= _tiles[y].size() else _tiles[y][x]


# Qué va en cada casilla de mueble, según la sala: los que ocupan varias van una sola vez, desde la
# primera; los demás le dan la espalda al mamparo que tengan al lado.
func _armar_muebles() -> void:
	for y in _tiles.size():
		for x in _tiles[y].size():
			var ch: String = _tiles[y][x]
			if ch != "ê" and ch != "ô":
				continue
			var m = Game.module_at(s, x, y)
			var sala: String = m.id if m != null else ""
			var look := ""
			var largo := 1
			if sala == "carga":
				look = ["cargaA", "cargaB", "cargaC"][int(Relieve.azar(x, y, 851) * 3.0)]
			elif sala == "taller":
				look = "banco" if ch == "ê" else "estante"
			elif sala == "enfermeria":
				look = "camilla" if ch == "ê" else "vitrina"
				largo = 2 if ch == "ê" else 1
			elif sala == "despensa":
				look = "alacena"
			elif sala == "dormitorio":
				look = "litera"
				largo = 2
			elif sala == "comedor":
				look = "mesa" if ch == "ê" else "cocina"
				largo = 4 if ch == "ê" else 2
			else:
				look = "consola" if x > 33 else "bultos"
			if largo > 1 and _letra(x - 1, y) == ch:              # ya la puso la primera
				continue
			var giro := 0.0
			var cx: float = x + 0.5
			if look.begins_with("carga") or look == "bultos":
				giro = floorf(Relieve.azar(x, y, 852) * 4.0) * PI / 2.0 + (Relieve.azar(x, y, 853) - 0.5) * 0.16
			elif largo > 1:
				if _pared(x, y + 1) and not _pared(x, y - 1):      # contra el mamparo de abajo: mira para arriba
					giro = PI
					cx += largo - 1
			else:
				for d in [[-1, 0], [1, 0], [0, -1], [0, 1]]:
					if _pared(x + d[0], y + d[1]):
						giro = atan2(-d[0], -d[1])
						break
			var n := _nodo(look)
			n.transform = Transform3D(Basis(Vector3.UP, giro).scaled(Vector3.ONE * 0.98), Vector3(cx, 0.004, y + 0.5))
			for i in largo:
				_muebles[Game.key(x + i, y)] = n


func _armar_palancas() -> void:
	for y in _tiles.size():
		for x in _tiles[y].size():
			if not _letra(x, y) in ["ì", "î"]:
				continue
			var giro := 0.0                                      # mira a quien la baja
			for d in Game.DIRS:
				if "àâ".contains(_letra(x + d[0], y + d[1])):
					giro = atan2(d[0], d[1])
			var m = Game.module_at(s, x, y)
			if m != null and m.afuera.x == x and m.afuera.y == y:    # la de afuera, desde el pasillo
				giro = 0.0 if y < 8 else PI
			var base := _nodo("palanca")
			base.transform = Transform3D(Basis(Vector3.UP, giro), Vector3(x + 0.5, ALTO_PALANCA, y + 0.5))
			var brazo := _nodo("brazo", base)
			brazo.position = Vector3(0, 0.4, 0)
			var bola := SphereMesh.new()
			bola.radius = 0.055
			bola.height = 0.11
			bola.radial_segments = 12
			bola.rings = 6
			var luz := MeshInstance3D.new()
			luz.mesh = bola
			luz.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var mat := StandardMaterial3D.new()
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			luz.material_override = mat
			luz.position = Vector3(0.0, 0.27, 0.19)
			base.add_child(luz)
			var fondo := MeshInstance3D.new()                    # el fondo del nicho: cierra lo que el mamparo deja abierto
			fondo.mesh = _el_fondo()
			fondo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			base.add_child(fondo)
			var b := {"base": base, "brazo": brazo, "mat": mat, "fondo": fondo, "k": 1.0 if _letra(x, y) == "î" else 0.0}
			_brazos[Game.key(x, y)] = b
			_inclinar(b)


# La chapa del fondo de un nicho, medida desde el pie de la palanca: clara del lado de la palanca y del
# color del casco del otro.
func _el_fondo() -> ArrayMesh:
	if _fondo == null:
		var buf := Terreno.Buf.new()
		var alto: float = 1.5 - ALTO_PALANCA                     # hasta donde llegan los mamparos de al lado
		Terreno._box(buf, -0.5, 0.0, -0.5, 0.5, alto, -0.42, Terreno.CORTE, t._uvw, "TN")
		Terreno._box(buf, -0.5, 0.0, -0.42, 0.5, alto, -0.38, Color(1.12, 1.14, 1.16), t._uvw, "TS")
		Terreno._box(buf, -0.34, 0.5, -0.38, 0.34, 0.62, -0.37, Terreno.GRAFITO, t._uvw, "TS")
		_fondo = ArrayMesh.new()
		_fondo.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, buf.arrays())
		_fondo.surface_set_material(0, t._mat_walls)
	return _fondo


# Mirando desde atrás de un nicho, su fondo baja: lo que hace falta ver es la palanca.
func _bajar_fondos(delta: float) -> void:
	var cam: Vector3 = t._camara.global_position
	for b in _brazos.values():
		var hacia: Vector3 = b.base.global_transform.basis.z       # hacia quien la baja
		var de: Vector3 = (cam - b.base.global_position) * Vector3(1, 0, 1)
		var alto: float = 1.0 if de.normalized().dot(hacia) > -0.12 else 0.08
		b.fondo.scale.y = move_toward(b.fondo.scale.y, alto, delta * 4.0)


func _inclinar(b: Dictionary) -> void:
	b.brazo.rotation = Vector3(lerpf(ARRIBA, ABAJO, b.k), 0, 0)
	b.mat.albedo_color = Color("ffb648").lerp(Color("ff4a36"), smoothstep(0.4, 1.0, b.k))


func _armar_gigante() -> void:
	_gigante = Node3D.new()
	add_child(_gigante)
	var partes := [["fauces", Transform3D.IDENTITY]]
	for i in ANILLOS:                                         # el cuerpo, que se curva hacia abajo y hacia el fondo
		var k := float(i + 1)
		partes.append(["anilloEnorme", Transform3D(Basis(Vector3.RIGHT, 0.09 * k) * Basis(Vector3.UP, 0.07 * k) * Basis(Vector3.BACK, 0.3 * k), Vector3(0.05 * k * k, -0.055 * k * k, -(0.84 + LARGO * (k - 1.0)) / 1.0 * 0.11 - 0.9) )])
	for p in partes:
		var n := MeshInstance3D.new()
		n.mesh = _pieza(p[0]).mesh
		n.material_override = _mat_de_gigante(p[0])
		n.transform = p[1]
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.extra_cull_margin = 200.0
		_gigante.add_child(n)
	for q in MANDIBULAS:
		var n := MeshInstance3D.new()
		n.mesh = _pieza("mandibula").mesh
		n.material_override = _mat_de_gigante("mandibula")
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.extra_cull_margin = 200.0
		_gigante.add_child(n)
		_quijadas.append([n, deg_to_rad(q[0]), deg_to_rad(q[1]), deg_to_rad(q[2]), deg_to_rad(q[3])])
	_acomodar()


func _mat_de_gigante(look: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = SH_GIGANTE
	m.set_shader_parameter("papel", _pieza(look).tex)
	m.set_shader_parameter("tamanio", Vector2(s.w, s.h))
	_mat_gigante.append(m)
	return m


# La cabeza en su lugar, y cada mandíbula según la postura.
func _acomodar() -> void:
	if _gigante == null:
		return
	_gigante.visible = not _ido
	if _ido:
		return
	var aire: float = 0.0 if t.reduced else sin(t.now / 1900.0)      # respira
	var en := Vector3(_limite - LABIO - 0.25 + _corrido + 0.12 * aire, EJE.y, EJE.z)
	_gigante.transform = Transform3D(Basis(Vector3.UP, PI / 2.0) * Basis(Vector3.BACK, 0.012 * aire).scaled(Vector3.ONE * ESCALA), en)
	for i in _quijadas.size():
		var q: Array = _quijadas[i]
		var abre: float = lerpf(q[2], q[3], _postura) if _postura >= 0.0 else lerpf(q[2], q[4], -_postura)
		abre += 0.0 if t.reduced else 0.035 * sin(t.now / 830.0 + i * 1.7)
		var base := Basis(Vector3.BACK, -q[1]) * Basis(Vector3.RIGHT, -abre)
		q[0].transform = Transform3D(base.scaled(Vector3.ONE * 0.62), Vector3(sin(q[1]) * 1.3, cos(q[1]) * 1.3, 0.12))
	for m in _mat_gigante:
		m.set_shader_parameter("limite", _limite)
		m.set_shader_parameter("hondo", en.x + LABIO)
		m.set_shader_parameter("brasa", 0.85 + 0.25 * aire)


# ---------- cada cuadro ----------

# El tablero se volvió a armar: los muebles de lo que ya no está (ver también las animaciones).
func sincronizar() -> void:
	if not es_de(s) or _contando:
		return
	if _tiles != s.tiles:
		for k in _muebles.keys():
			if Game.tile_at(s, Game.key_x(k), Game.key_y(k)) in ["ö", " "]:
				_muebles[k].queue_free()
				_muebles.erase(k)
		for k in _brazos.keys():
			if not Game.tile_at(s, Game.key_x(k), Game.key_y(k)) in ["ì", "î"]:
				_brazos[k].base.queue_free()
				_brazos.erase(k)
		_tiles = s.tiles.duplicate(true)
		_limite = float(s.boca.f)


func _recordar_cajas() -> void:
	_cajas = {}
	for c in s.cajas:
		_cajas[c.id] = c.duplicate()


func poner(delta: float, luz: Vector3) -> void:
	if not es_de(s):
		return
	for look in _mats:
		_mats[look].set_shader_parameter("luz", luz)
	for id in _cajas:                                         # una caja que se perdió se sigue viendo hasta que se cuenta
		if not s.cajas.any(func(c): return c.id == id) and not t.cajas_de_mas.any(func(c): return c.id == id):
			t.cajas_de_mas.append(_cajas[id])
	for c in s.cajas:
		if _cajas.has(c.id):
			_cajas[c.id].x = c.x
			_cajas[c.id].y = c.y
			_cajas[c.id].por = c.por
	_avisar()
	_acomodar()
	_bajar_fondos(delta)
	for d in _deriva.duplicate():
		var k: float = (t.now - d.t0) / 1000.0
		if k > 11.0:
			d.nodo.queue_free()
			_deriva.erase(d)
			continue
		_correr(d, k)
	for c in _caen.duplicate():
		var k: float = (t.now - c.t0) / 900.0
		if k >= 1.0:
			c.nodo.queue_free()
			_caen.erase(c)
		elif k > 0.0:
			c.nodo.transform = Transform3D(Basis(Vector3(0.3, 0.2, 1).normalized(), 2.4 * k * k) * c.desde.basis.scaled(Vector3.ONE * (1.0 - 0.5 * k)), c.desde.origin + Vector3(-9.0 * k * k, 1.2 * sin(k * PI) - 5.0 * k * k, 0))
	if not t.reduced and not _ido and randf() < delta * 2.2:  # el borde roto, que sigue cediendo
		t.puff(_limite + 0.1, 0.1, 7.0 + randf() * 4.0, 1, 0.3, Color("8f98a6"))


# ---------- la luz ----------

func luces_fijas() -> Array:
	var out := []
	for x in range(2, 34, 4):
		if _letra(x, 9) in ["à", "ê"]:
			out.append([x + 0.5, 9.0, 3.3, LUZ_PASILLO])
	for m in s.modulos:
		if _letra(m.x1, m.y0 + 2) != " " and _letra(m.x1, m.y0 + 2) != "ö":
			out.append([maxf((m.x0 + m.x1 + 1) / 2.0, _limite + 1.5), (m.y0 + m.y1 + 1) / 2.0, 4.0, LUZ_SALA[m.id] * (0.25 if _suelta == m.id else 1.0)])
	out.append([40.6, 9.0, 5.2, LUZ_PUENTE])
	out.append([36.6, 9.0, 4.2, LUZ_PASILLO * 0.8])
	return out


# Lo que cambia: la alarma de la sala que se suelta, la del suelo que se va a perder y la garganta.
func luces() -> Array:
	var out := []
	var late: float = 0.7 if t.reduced else 0.5 + 0.5 * sin(t.now / 210.0)
	if not _ido:
		out.append([_limite + 0.4, 9.0, 4.6, BRASA * (0.8 + 0.2 * sin(t.now / 1900.0)) * clampf(1.0 + _corrido / 22.0, 0.0, 1.0)])
	for d in _deriva:                                         # la sala que se va sigue con las suyas prendidas, mientras se la ve
		var p: Vector3 = d.nodo.position
		out.append([p.x, clampf(p.z, 0.6, s.h - 0.6), 5.0, (LUZ_SALA[d.sala] + ALARMA * 0.3 * late) * clampf(1.4 - absf(p.z - d.desde.z) / 9.0, 0.0, 1.0)])
	if _suelta != "":
		var m: Dictionary = Game.module_by_id(s, _suelta)
		out.append([(m.x0 + m.x1 + 1) / 2.0, (m.y0 + m.y1 + 1) / 2.0, 5.0, ALARMA * (0.28 + 0.4 * late)])
		out.append([m.puerta[0][0] + 1.0, m.puerta[0][1] + 0.5, 2.4, ALARMA * (0.3 + 0.4 * late)])
	if "boca" in _aviso.values():
		for z in [3.4, 9.0, 14.6]:
			out.append([_limite + s.boca.paso - 1.6, z, 3.4, ALARMA * (0.16 + 0.3 * late)])
	return out


# Oscurece el suelo que se pierde al terminar el turno. bytes: la luz fija, w muestras por renglón, q por
# casilla. Ver tablero.gd.
func sombrear(bytes: PackedByteArray, w: int, q: int) -> void:
	if _suelta != "" and not "sala" in _aviso.values():        # la que se suelta, a media luz hasta su último turno
		var m: Dictionary = Game.module_by_id(s, _suelta)
		for n in range(int(m.y0) * q, (int(m.y1) + 1) * q):
			for i in range((n * w + int(m.x0) * q) * 3, (n * w + (int(m.x1) + 1) * q) * 3):
				bytes[i] = int(bytes[i] * 0.66)
	for k in _aviso:
		var n: int = (Game.key_y(k) * w + Game.key_x(k)) * q
		for j in q:
			for i in q:
				var c: int = (n + j * w + i) * 3
				bytes[c] = int(bytes[c] * (OSCURO + 0.08))
				bytes[c + 1] = int(bytes[c + 1] * OSCURO)
				bytes[c + 2] = int(bytes[c + 2] * OSCURO)


func firma() -> int:
	return _version


# Lo que se va a perder al terminar este turno. En el turno del enjambre queda como estaba: se apaga
# cuando se cuenta (ver las animaciones).
func _avisar() -> void:
	if s.phase == "enemy" or _contando:
		return
	var de := hash([s.turn, s.phase, s.boca.f, s.acople, s.result])
	if de == _aviso_de:
		return
	_aviso_de = de
	_aviso = {}
	_suelta = str(s.acople.id) if s.get("acople") is Dictionary else ""
	_version += 1
	if s.result != null:
		return
	for y in _tiles.size():
		for x in _tiles[y].size():
			var por := Game.doomed_by(s, x, y)
			if por != "":
				_aviso[Game.key(x, y)] = por


func _apagar(cual: String) -> void:
	for k in _aviso.keys():
		if _aviso[k] == cual:
			_aviso.erase(k)
	if cual == "sala":
		_suelta = ""
	_version += 1


# ---------- las animaciones ----------

# ev: { id, room, cual, x, y, listo }
func anim_palanca(ev: Dictionary) -> void:
	var b = _brazos.get(Game.key(int(ev.x), int(ev.y)))
	if b == null:
		return
	t._son("palanca")
	await t.tween(340, func(k: float) -> void:
		b.k = 1.0 - pow(1.0 - k, 3.0) + 0.06 * sin(k * PI)
		_inclinar(b))
	b.k = 1.0
	_inclinar(b)
	_tiles[int(ev.y)][int(ev.x)] = "î"
	t.puff(ev.x + 0.5, 0.9, ev.y + 0.5, 4, 0.3, Color("dfe8f2"))
	if ev.listo:                                              # los pernos sueltan: la sala se mueve apenas, y empieza la alarma
		await t.pause(160)
		t._son("portazo", -3.0)
		t._son("sirena", -7.0)
		t.shake(260)
		for p in Game.module_by_id(s, str(ev.room)).puerta:
			t.puff(p[0] + 0.5, 0.15, p[1] + 0.5, 5, 0.6, Color("dfe8f2"))
		await t.pause(300)


# El mapa como estaba, pero solo con esas casillas (y el resto vacío).
func _solo(cuales: Dictionary) -> Dictionary:
	var otro := s.duplicate()
	var filas := []
	for y in _tiles.size():
		var fila := []
		for x in _tiles[y].size():
			fila.append(_tiles[y][x] if cuales.has(Game.key(x, y)) else " ")
		filas.append(fila)
	otro["tiles"] = filas
	return otro


# La sala entera en una sola pieza, con sus muebles, las cajas y los que quedaron adentro. Los
# vértices van medidos desde su centro.
func _despegar(casillas: Array, centro: Vector3) -> Node3D:
	var cuales := {}
	for c in casillas:
		cuales[Game.key(c[0], c[1])] = true
	var solo := _solo(cuales)
	var ter := Terreno.build_terrain(solo, _tiles.size(), t._uvw, [])
	var malla := ArrayMesh.new()
	for par in [[ter.tops, t._mat_tops], [ter.walls, t._mat_walls], [ter.mamparos, t._mat_walls]]:
		if par[0].v.is_empty():
			continue
		par[0].de = PackedVector2Array()
		for i in par[0].v.size():
			par[0].v[i] -= centro
		malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, par[0].arrays())
		malla.surface_set_material(malla.get_surface_count() - 1, par[1])
	var raiz := Node3D.new()
	raiz.position = centro
	add_child(raiz)
	var n := MeshInstance3D.new()
	n.mesh = malla
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.extra_cull_margin = 40.0
	raiz.add_child(n)
	var ya := {}
	for k in cuales:
		if _muebles.has(k):
			if not ya.has(_muebles[k]):
				ya[_muebles[k]] = true
				_muebles[k].reparent(raiz)
			_muebles.erase(k)
		if _brazos.has(k):
			_brazos[k].base.reparent(raiz)
			_brazos.erase(k)
	return raiz


# Esas casillas, como están ahora en las reglas; el resto espera a que se cuente lo suyo.
func _copiar_tiles(cuales: Array) -> void:
	for k in cuales:
		_tiles[Game.key_y(k)][Game.key_x(k)] = s.tiles[Game.key_y(k)][Game.key_x(k)]


# El tablero se vuelve a armar con el mapa como se ve, no con el de las reglas: cuando la sala se va, la
# mordida de ese mismo turno todavía no se contó.
func _rearmar() -> void:
	var reglas: Array = s.tiles
	s.tiles = _tiles
	t.rebuild()
	s.tiles = reglas


func _sacar_cajas(ids: Array) -> void:
	t.cajas_de_mas = t.cajas_de_mas.filter(func(c): return not c.id in ids)
	for id in ids:
		_cajas.erase(id)


# Las cajas y los que se van con la sala pasan a ser parte de ella.
func _subir_a_bordo(raiz: Node3D, ev: Dictionary) -> void:
	for id in ev.cajas:
		var nodo = t._cajas.get(id)
		if nodo == null:
			continue
		var copia := MeshInstance3D.new()
		copia.mesh = nodo.mesh
		copia.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		raiz.add_child(copia)
		copia.global_transform = nodo.global_transform
	_sacar_cajas(ev.cajas)
	for id in ev.victims:
		var v = t.views.get(id)
		if v == null or v.alpha <= 0.0:
			continue
		if v.cuerpo.visible and v.cuerpo.mesh != null:
			var copia := MeshInstance3D.new()
			copia.mesh = v.cuerpo.mesh
			copia.material_override = (v.mat as ShaderMaterial).duplicate()
			copia.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			raiz.add_child(copia)
			copia.global_transform = v.cuerpo.global_transform
		v.alpha = 0.0


func _correr(d: Dictionary, k: float) -> void:
	var lejos: float = 0.34 * minf(k, 0.5) + 0.62 * pow(maxf(0.0, k - 0.5), 2.0)
	var gira: float = maxf(0.0, k - 2.4)                        # recién cuando salió de entre las de al lado
	d.nodo.transform = Transform3D(Basis(Vector3.UP, d.giro * 0.05 * gira) * Basis(Vector3.RIGHT, d.hacia * 0.035 * gira * gira) * Basis(Vector3.BACK, d.giro * 0.045 * gira), d.desde + Vector3(-0.3 * gira * gira, -0.16 * gira * gira, d.hacia * lejos))


# ev: { id, victims, cajas, van }
func anim_sala(ev: Dictionary) -> void:
	var m: Dictionary = Game.module_by_id(s, str(ev.id))
	_contando = true
	var casillas: Array = Game.module_tiles(m).filter(func(c): return not _letra(c[0], c[1]) in [" ", "ö"])
	var norte: bool = m.y0 < 7
	var raiz := _despegar(casillas, Vector3((m.x0 + m.x1 + 1) / 2.0, 0.0, (m.y0 + m.y1 + 1) / 2.0))
	_subir_a_bordo(raiz, ev)
	t._son("portazo")
	t.shake(520)
	_copiar_tiles(casillas.map(func(c): return Game.key(c[0], c[1])) + m.puerta.map(func(p): return Game.key(p[0], p[1])))
	_apagar("sala")
	_rearmar()
	for p in m.puerta:
		t.puff(p[0] + 0.5, 0.5, p[1] + (-0.1 if norte else 1.1), 8, 0.7, Color("e6f0f8"))
	t._son("vapor")
	_deriva.append({"nodo": raiz, "sala": str(ev.id), "desde": raiz.position, "hacia": -1.0 if norte else 1.0, "giro": 1.0 if Relieve.azar(m.x0, m.y0, 861) < 0.5 else -1.0, "t0": t.now})
	await t.pause(2500)
	_contando = false


# ev: { f, victims, cajas, rooms }
func anim_mordida(ev: Dictionary) -> void:
	_contando = true
	var f := int(ev.f)
	var desde := int(_limite)
	t._son("coloso", -2.0, 0.86)
	await t.tween(620, func(k: float) -> void:                # toma envión
		_postura = smoothstep(0.0, 1.0, k)
		_corrido = -2.4 * smoothstep(0.0, 1.0, k))
	await t.pause(120)
	await t.tween(190, func(k: float) -> void:                # y se cierra
		_postura = lerpf(1.0, -1.0, k * k)
		_corrido = lerpf(-2.4, f - desde, k * k))
	t._son("derrumbe")
	t._son("muerde", 2.0, 0.6)
	t.shake(900)
	_tragar(desde, f, ev)
	_limite = f
	_corrido = 0.0
	_tiles = s.tiles.duplicate(true)
	_apagar("boca")
	_rearmar()
	await t.pause(260)
	await t.tween(900, func(k: float) -> void:
		_postura = -1.0 + smoothstep(0.0, 1.0, k))
	_postura = 0.0
	for id in ev.victims:
		if t.views.has(id):
			t.views[id].alpha = 0.0
			t.views[id].fall = null
	_contando = false


# Lo que había entre las dos columnas se parte y cae por la garganta, casilla por casilla.
func _tragar(desde: int, hasta: int, ev: Dictionary) -> void:
	var cuales := {}
	for y in _tiles.size():
		for x in range(desde, hasta):
			if not _letra(x, y) in [" ", "ö"]:
				cuales[Game.key(x, y)] = true
	var solo := s.duplicate()
	solo["tiles"] = _tiles
	var relieve = Relieve.new(solo)
	for k in cuales:
		var x := Game.key_x(k)
		var y := Game.key_y(k)
		var p := Terreno.build_piece(solo, relieve, x, y, t._uvw, [])
		var malla := ArrayMesh.new()
		for par in [[p.tops, t._mat_tops], [p.walls, t._mat_walls]]:
			if not par[0].v.is_empty():
				malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, par[0].arrays())
				malla.surface_set_material(malla.get_surface_count() - 1, par[1])
		if malla.get_surface_count() == 0:
			continue
		var n := MeshInstance3D.new()
		n.mesh = malla
		n.position = p.center
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(n)
		_caen.append({"nodo": n, "t0": t.now + (hasta - x) * 40.0 + Relieve.azar(x, y, 863) * 160.0, "desde": n.transform})
	var ya := {}
	for k in cuales:
		for de in [_muebles, _brazos]:
			if not de.has(k):
				continue
			var n: Node3D = de[k] if de == _muebles else de[k].base
			de.erase(k)
			if not ya.has(n):
				ya[n] = true
				_caen.append({"nodo": n, "t0": t.now + Relieve.azar(Game.key_x(k), Game.key_y(k), 862) * 220.0, "desde": n.transform})
	_sacar_cajas(ev.cajas)
	for id in ev.victims:
		if t.views.has(id):
			t.views[id].fall = {"t0": t.now + 60.0, "dur": 800.0}


# La nave se suelta: el gigante queda atrás, con lo que arrancó en la boca.
func anim_salto() -> void:
	if _gigante == null or _ido:
		return
	_contando = true
	t._son("motor", 0.0, 0.7)
	t.shake(1500)
	await t.tween(700, func(k: float) -> void:
		_postura = -smoothstep(0.0, 1.0, k)
		_corrido = 0.35 * sin(k * 31.0) * (1.0 - k))
	t._son("derrumbe")
	t._son("coloso", 0.0, 0.8)
	for z in range(7, 11):
		t.puff(_limite + 0.1, 0.3, z + 0.5, 8, 0.8, Color("c8d2de"))
	await t.tween(2600, func(k: float) -> void:
		_corrido = -95.0 * k * k * k - 6.0 * k)
	_ido = true
	_postura = 0.0
	_corrido = 0.0
	_acomodar()
	_contando = false
