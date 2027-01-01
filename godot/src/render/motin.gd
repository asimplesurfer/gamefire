extends Node3D
# Lo que hay de bulto en lo que queda de la nave (los capítulos con kind "motin"): la puerta de la bóveda
# (lo que hay adentro es otro mapa: ver boveda.gd), la mesa, el puente, los muebles de las dos salas que se salvaron, las dos llaves, los
# que están en el piso y la luz. Lo usa tablero.gd, que pone el piso, los mamparos y las unidades.
#
# Los que caen siguen siendo la misma pieza, volcada (v.tumba, de 0 a 1: la vuelca _poner_unidades, en
# tablero.gd). En brazos, van acostados sobre quien los lleva.

const Game = preload("res://src/core/game.gd")
const Relieve = preload("res://src/render/relieve.gd")

const FONDO := Color(0.56, 0.6, 0.7)                    # la luz de la nave, con los motores a tope
const LUZ_PASILLO := Color(0.3, 0.27, 0.2)
const LUZ_PUENTE := Color(0.1, 0.26, 0.34)
const LUZ_MESA := Color(0.42, 0.28, 0.13)
const LUZ_SERVICIO := Color(0.1, 0.1, 0.12)
const LUZ_SALA := {"carga": Color(0.2, 0.14, 0.09), "taller": Color(0.26, 0.21, 0.1), "enfermeria": Color(0.22, 0.32, 0.31), "despensa": Color(0.2, 0.25, 0.14), "dormitorio": Color(0.14, 0.18, 0.3)}
const ALARMA := Color(0.95, 0.16, 0.1)
const BALIZA := Color(1.15, 0.66, 0.24)
const Boveda = preload("res://src/render/boveda.gd")
const SH_POZO = preload("res://src/render/shaders/pozo.gdshader")
const TAMBOR := Vector2(-11.5, 8.5)          # la bóveda vista de afuera: dónde está el centro
const ABRE := 1.34                                      # cuánto corre cada hoja
const ACOSTADO := 1.46                                  # cuánto se vuelca quien cae
const NEGRO := Color("10131b")
const DIENTE := Color("ff6a4d")

var t                                        # el tablero
var s: Dictionary = {}
var _piezas := {}                            # look -> { mesh, tex }
var _mats := {}                              # look -> su material
var _hojas: Array = []                       # las dos de la puerta
var _abierta := 0.0                          # cuánto corrieron, de 0 a 1
var _tambor: ShaderMaterial = null
var _nudos := {}                             # "tarjeta" y "llave" -> su nodo
var _version := 0                            # cambia cuando hay que volver a iluminar


func _init(tablero) -> void:
	t = tablero


static func es_de(estado: Dictionary) -> bool:
	return estado.get("kind", "") == "motin"


# ---------- armar ----------

func _pieza(look: String) -> Dictionary:
	if not _piezas.has(look):
		var de := "motin"
		if look.begins_with("carga"): de = "helada"
		elif look in ["banco", "estante", "camilla", "vitrina", "alacena", "litera", "consola", "bultos"]: de = "peso"
		var raiz: Node = (load("res://art/%s/%s.glb" % [de, look]) as PackedScene).instantiate()
		_piezas[look] = {"mesh": t._buscar_malla(raiz).mesh, "tex": t.textura3d("res://art/%s/%s.webp" % [de, look])}
		raiz.free()
	return _piezas[look]


func _nodo(look: String, en: Node3D = self) -> MeshInstance3D:
	if not _mats.has(look):
		_mats[look] = t._material(t.SH_PIEZA, _pieza(look).tex)
	var n := MeshInstance3D.new()
	n.mesh = _pieza(look).mesh
	n.material_override = _mats[look]
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.extra_cull_margin = 2.0
	en.add_child(n)
	return n


func soltar() -> void:
	for n in get_children():
		remove_child(n)
		n.queue_free()
	_mats.clear()
	_hojas.clear()
	_nudos.clear()
	_abierta = 0.0
	_version += 1
	_tambor = null
	s = {}


func poner_estado(estado: Dictionary) -> void:
	soltar()
	if not es_de(estado):
		_piezas = {}
		return
	s = estado
	if s.parte == "boveda":                                # es otro mapa: ver boveda.gd
		return
	_abierta = 1.0 if cerrada_en(s) == false else 0.0
	_armar_muebles()
	_armar_puerta()
	_armar_tambor()
	for id in ["tarjeta", "llave"]:
		_nudos[id] = _nodo(id)
		_nudos[id].visible = false


static func cerrada_en(estado: Dictionary) -> bool:
	var p: Array = estado.boveda.puerta[0]
	return Game.tile_at(estado, int(p[0]), int(p[1])) == "Ç"


func _pared(x: int, y: int) -> bool:
	return Game.tile_at(s, x, y) in ["ù", "û", "ä", "Ç"]


# Qué va en cada casilla de mueble: depende de la sala. Los que ocupan dos van una sola vez, desde la
# primera; todos le dan la espalda al mamparo que tengan al lado.
func _armar_muebles() -> void:
	var m: Dictionary = {"x0": 23, "y0": 7, "x1": 25, "y1": 9}
	var ya := {}
	if s.mesa:
		var n := _nodo("mesaGrande")
		n.transform = Transform3D(Basis(Vector3.UP, PI / 2.0), Vector3(m.x0 + 1.5, 0.004, m.y0 + 1.5))
		for y in range(m.y0, m.y1 + 1):
			for x in range(m.x0, m.x1 + 1): ya[Game.key(x, y)] = true
	for y in int(s.h):
		for x in int(s.w):
			var ch: String = Game.tile_at(s, x, y)
			if not ch in ["ê", "ô"] or ya.has(Game.key(x, y)):
				continue
			var sala = Game.module_at(s, x, y)
			var dos: bool = Game.tile_at(s, x + 1, y) == ch and not ya.has(Game.key(x + 1, y))
			var look := ""
			match str(sala.id) if sala != null else "":
				"taller": look = "banco" if ch == "ê" else "estante"
				"enfermeria": look = ("camilla" if dos else "vitrina") if ch == "ô" else "bultos"
				"despensa": look = "alacena" if ch == "ô" else "bultos"
				"dormitorio": look = ("litera" if dos else "estante") if ch == "ô" else "bultos"
				"carga": look = ["cargaA", "cargaB", "cargaC"][int(Relieve.azar(x, y, 851) * 3.0)]
				_: look = "consola" if x >= 36 else ["cargaA", "cargaB", "cargaC", "bultos"][int(Relieve.azar(x, y, 854) * 4.0)]
			var largo := 2 if look in ["camilla", "litera"] else 1
			for i in largo: ya[Game.key(x + i, y)] = true
			var giro := 0.0
			var cx: float = x + 0.5
			if look.begins_with("carga") or look == "bultos":
				giro = floorf(Relieve.azar(x, y, 852) * 4.0) * PI / 2.0 + (Relieve.azar(x, y, 853) - 0.5) * 0.16
			elif largo == 1:
				for d in [[0, -1], [0, 1], [-1, 0], [1, 0]]:
					if _pared(x + d[0], y + d[1]):
						giro = atan2(-d[0], -d[1])
						break
			var n := _nodo(look)
			n.transform = Transform3D(Basis(Vector3.UP, giro).scaled(Vector3.ONE * 0.98), Vector3(cx, 0.004, y + 0.5))
	var rueda := _nodo("timon")                             # de frente al ventanal: quien maneja queda del lado del puente
	rueda.transform = Transform3D(Basis(Vector3.UP, -PI / 2.0), Vector3(int(s.timon[0]) + 0.5, 0.004, int(s.timon[1]) + 0.5))


func _armar_puerta() -> void:
	var puerta := Node3D.new()
	add_child(puerta)
	puerta.transform = Transform3D(Basis(Vector3.UP, PI / 2.0), Vector3(int(s.boveda.puerta[1][0]) + 0.42, 0.0, int(s.boveda.puerta[1][1]) + 0.5))
	_nodo("bovedaMarco", puerta).scale = Vector3(1, 0.95, 1)
	_hojas = [_nodo("bovedaIzq", puerta), _nodo("bovedaDer", puerta)]
	_correr_las_hojas()


# La bóveda desde afuera: un casco redondo, más grande que todo lo que queda de la nave. Cuando la puerta
# se abre, se le encienden las juntas.
func _armar_tambor() -> void:
	_tambor = ShaderMaterial.new()
	_tambor.shader = SH_POZO
	_tambor.set_shader_parameter("paneles", 24.0)
	_tambor.set_shader_parameter("salida_lineal", t._salida_lineal)
	_tambor.set_shader_parameter("noche", 1.9)
	_tambor.set_shader_parameter("latido", Vector4(TAMBOR.x, TAMBOR.y, 0, 0))
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var curva := [Vector2(13.4, -4.2), Vector2(16.1, -2.2), Vector2(16.1, 1.3), Vector2(14.6, 2.1), Vector2(10.6, 2.9), Vector2(5.0, 3.5), Vector2(0.0, 3.7)]
	for i in curva.size() - 1:
		var va: Vector2 = (curva[i + 1] - curva[i]).normalized()
		Boveda._tira(v, n, TAMBOR, curva[i], curva[i + 1], Vector2(va.y, -va.x), 48)
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_NORMAL] = n
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	var nodo := MeshInstance3D.new()
	nodo.mesh = m
	nodo.material_override = _tambor
	nodo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(nodo)


func _correr_las_hojas() -> void:
	for i in 2:
		var h: Node3D = _hojas[i]
		h.visible = _abierta < 1.0
		h.transform = Transform3D(Basis.IDENTITY.scaled(Vector3(1, 0.95, 1)), Vector3((-1.0 if i == 0 else 1.0) * ABRE * _abierta, 0, 0))


# ---------- cada cuadro ----------

func poner(delta: float, luz: Vector3) -> void:
	if not es_de(s):
		return
	for look in _mats:
		_mats[look].set_shader_parameter("luz", luz)
	if _tambor != null:
		_tambor.set_shader_parameter("latido", Vector4(TAMBOR.x, TAMBOR.y, 11.0 + 6.0 * _latido(), _abierta))
	_poner_las_llaves()
	_poner_a_los_caidos(delta)


func _latido() -> float:
	return 0.5 if t.reduced else pow(0.5 + 0.5 * sin(t.now / 620.0), 1.6)


# La tarjeta y la llave, apoyadas en la casilla donde cayeron. Si alguien las lleva no se ven: lo dice una
# chapita al lado de la del arma (tablero.gd) y el objetivo.
func _poner_las_llaves() -> void:
	for id in _nudos:
		_nudos[id].visible = false
	for k in s.llaves:
		if str(k.por) != "":
			continue
		var n: MeshInstance3D = _nudos[k.id]
		n.visible = true
		var es_llave: bool = k.id == "llave"
		n.transform = Transform3D(Basis(Vector3.UP, 0.5 if es_llave else -0.35).scaled(Vector3.ONE * 1.35), Vector3(k.x + (0.62 if es_llave else 0.34), t.stand(k.x, k.y) + 0.006, k.y + (0.3 if es_llave else 0.76)))


# Cuáles de las dos lleva encima.
func lleva(id: String) -> Array:
	if not es_de(s) or s.parte == "boveda":
		return []
	return s.llaves.filter(func(k): return str(k.por) == id).map(func(k): return str(k.id))


# Los que están en el piso: volcados donde cayeron o, si alguien los lleva, sobre sus hombros.
func _poner_a_los_caidos(delta: float) -> void:
	for k in s.cajas:
		if str(k.tipo) != "herido":
			continue
		var v = t.views.get(str(k.quien))
		var o = t.views.get(str(k.por)) if str(k.por) != "" else null
		if v == null or v.get("cayendo", false):
			continue
		v["tumba"] = 1.0
		v.alpha = 1.0
		if o != null:
			v.x = o.x
			v.y = o.y
			v.ox = o.ox
			v.oz = o.oz
			v.hy = o.hy
			v.lift = o.lift + (o.pieza.alto if o.pieza != null else 1.0) * t.TALLA * 0.96
			v["lomo"] = (o.yaw if o.yaw != null else 0.0) + PI / 2.0
		else:
			v.erase("lomo")
			v.lift = move_toward(v.lift, 0.0, delta * 4.0)
			v.hy = t.stand(k.x, k.y)
			var q = Vector2(v.x, v.y).move_toward(Vector2(k.x, k.y), delta * 6.0)
			v.x = q.x
			v.y = q.y
			var encima: bool = Game.unit_at(s, int(k.x), int(k.y)) != null      # alguien parado en la misma casilla: se corre a un costado
			v.oz = move_toward(v.oz, 0.3 if encima else 0.0, delta * 2.0)


# ---------- la luz ----------

func luces_fijas() -> Array:
	var out := []
	if s.is_empty() or s.parte == "boveda":
		return out
	for x in [15, 18, 31, 34]:
		out.append([x + 0.5, 8.5, 3.0, LUZ_PASILLO])
	out.append([24.5, 8.5, 5.4, LUZ_MESA if s.mesa else LUZ_MESA * 0.6])
	for m in s.modulos:
		out.append([(m.x0 + m.x1 + 1) / 2.0, (m.y0 + m.y1 + 1) / 2.0, 4.0, LUZ_SALA[m.id]])
	out.append([40.6, 8.5, 5.4, LUZ_PUENTE])
	out.append([37.5, 5.5, 3.6, LUZ_PUENTE * 0.6])
	for x in range(10, 41, 7):
		out.append([x + 0.5, 15.0, 2.6, LUZ_SERVICIO])
	return out


# Lo que cambia: la alarma de las entradas del enjambre y, con la puerta abierta, la luz que sale de adentro.
func luces() -> Array:
	var out := []
	if s.is_empty() or s.parte == "boveda":
		return out
	var late: float = 0.7 if t.reduced else 0.5 + 0.5 * sin(t.now / 260.0)
	if s.parte == "motin" or t.get("alarma_de_la_mesa") == true:
		for p in s.enjambre.entradas:
			out.append([int(p[0]) + 0.5, int(p[1]) + 0.5, 3.0, ALARMA * (0.2 + 0.24 * late)])
	if _abierta > 0.0:
		var k: float = (0.62 + 0.38 * _latido()) * smoothstep(0.0, 0.7, _abierta)
		var x := float(s.boveda.puerta[1][0])
		var z: float = float(s.boveda.puerta[1][1]) + 0.5
		out.append([x - 1.6, z, 4.6, BALIZA * 0.8 * k])
		out.append([x + 1.6, z, 5.0, BALIZA * 0.46 * k])
	return out


func firma() -> int:
	return _version


# ---------- las animaciones ----------

# Alguien llega a cero: la pieza se vuelca y queda en el piso. ev: { id, x, y }
func anim_cae(ev: Dictionary) -> void:
	var v = t.views.get(str(ev.id))
	if v == null:
		return
	v["cayendo"] = true
	v.hp = 0
	t._son("cae")
	v.flash = t._ahora() + 160
	await t.tween(420, func(k: float) -> void:
		v["tumba"] = k * k
		v.lift = 0.16 * sin(k * PI))
	v["tumba"] = 1.0
	v.lift = 0.0
	t._son("portazo", -9.0, 1.3)
	t.puff(v.x + 0.5, 0.1, v.y + 0.5, 7, 0.45, Color("c9ced8"))
	v.erase("cayendo")


# El mismo, de pie otra vez (al terminar la pelea).
func levantar(ids: Array) -> void:
	var vs := []
	for id in ids:
		var v = t.views.get(str(id))
		var u = Game.unit_by_id(s, str(id))
		if v == null or u == null or not u.alive:
			continue
		v.erase("lomo")
		v.x = float(u.x)
		v.y = float(u.y)
		v.ox = 0.0
		v.oz = 0.0
		v.hp = u.hp
		v.alpha = 1.0
		vs.append(v)
	if vs.is_empty():
		return
	await t.tween(520, func(k: float) -> void:
		for v in vs:
			v["tumba"] = 1.0 - k
			v.lift = 0.1 * sin(k * PI))
	for v in vs:
		v.erase("tumba")


# Un bicho encima de quien está en el piso. ev: { id, quedan }
func anim_mordido(ev: Dictionary) -> void:
	var v = t.views.get(str(ev.id))
	if v == null:
		return
	t._son("muerde", -4.0)
	v.flash = t._ahora() + 200
	t.sparks(v, DIENTE, 8)
	t.number(v, "queda 1 turno" if int(ev.quedan) == 1 else "quedan %d turnos" % int(ev.quedan), DIENTE)
	await t.pause(520)


# Las hojas corren hacia los costados, y se ve lo que había. ev: { tiles }
func anim_boveda(_ev: Dictionary) -> void:
	t._son("boveda", 0.0, 1.0)
	t.shake(240)
	await t.pause(700)
	t.mirar()
	_version += 1
	await t.tween(1700, func(k: float) -> void:
		_abierta = smoothstep(0.0, 1.0, k)
		_correr_las_hojas())
	_abierta = 1.0
	_correr_las_hojas()
	t.rebuild()
	t._son("baliza")
	await t.pause(900)


# El rumbo cambia: la nave entera se inclina un momento. ev: { id }
func anim_timon(_ev: Dictionary) -> void:
	t._son("palanca")
	await t.pause(260)
	t._son("sirena", -9.0, 0.8)
	t.shake(700)
	await t.pause(760)


# Una compuerta cerrada que aguanta otra mordida. ev: { tiles }
func anim_muerden(ev: Dictionary) -> void:
	t._son("muerde", -5.0)
	t.shake(160)
	for c in ev.tiles:
		t.puff(c[0] + 0.5, 0.5, c[1] + 0.5, 5, 0.5, Color("c9ced8"))
	await t.pause(320)


# Cada uno a su lugar. van: [{ id, de, a }]
func anim_bandos(van: Array) -> void:
	var pasos := []
	for m in van:
		var v = t.views.get(str(m.id))
		if v != null and Vector2(v.x, v.y).distance_to(Vector2(m.a[0], m.a[1])) > 0.05:
			pasos.append([v, Vector2(v.x, v.y), Vector2(m.a[0], m.a[1])])
	if not pasos.is_empty():
		t._son("desliza")
		for p in pasos:
			var va: Vector2 = p[2] - p[1]
			p[0].face = atan2(va.x, va.y)
		await t.tween(720, func(k: float) -> void:
			var e := smoothstep(0.0, 1.0, k)
			for p in pasos:
				var q: Vector2 = p[1].lerp(p[2], e)
				p[0].x = q.x
				p[0].y = q.y
				p[0].lift = 0.07 * absf(sin(k * PI * 4.0)) * (1.0 - k))
	for m in van:
		var v = t.views.get(str(m.id))
		if v == null:
			continue
		v.x = float(m.a[0])
		v.y = float(m.a[1])
		v.hy = t.stand(int(m.a[0]), int(m.a[1]))
		v.lift = 0.0
		v.face = null
		v.ficha.mesh = t._malla_ficha(Game.unit_by_id(s, str(m.id)).team, v.pieza != null)      # el aro, del color de su bando


# ---------- lo que se dibuja encima ----------

# Cuántos turnos le quedan a quien tiene un bicho encima, en la misma tirita de la vida.
func dibujar_caido(g: CanvasItem, u: Dictionary, v: Dictionary, q: Vector3, ppu: float) -> void:
	if int(u.get("mordido", 0)) <= 0 or v.get("lomo") != null:
		return
	var n := int(s.aguanta)
	var quedan: int = n - int(u.mordido)
	var bw := maxf(18, 0.56 * ppu)
	var bh := maxf(4, roundf(0.085 * ppu))
	var bx := q.x - bw / 2
	var by := q.y - 0.62 * ppu
	g.draw_rect(Rect2(bx - 1.5, by - 1.5, bw + 3, bh + 3), Color(NEGRO, 0.88))
	for i in n:
		g.draw_rect(Rect2(bx + bw * i / n + (0.7 if i > 0 else 0.0), by, bw / n - 1.4, bh), DIENTE if i < quedan else Color("3b3f52"))
