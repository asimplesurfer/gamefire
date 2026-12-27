extends SceneTree
# Comprueba que las reglas y la IA de Godot (src/core/) juegan exactamente igual que las de
# la web. tools/godot/paridad.mjs juega partidas enteras con las reglas de la web y deja en
# tests/paridad.json una huella del estado completo por turno; acá se repiten las mismas
# partidas, con las mismas semillas y el mismo jugador automático, y se comparan.
#
#   node tools/godot/paridad.mjs
#   godot --headless --path godot --script res://tests/paridad.gd [-- opciones]
#
#   --partidas a-b   solo las partidas a..b de cada política (o --partidas n: las n primeras)
#   --politica k     solo la política k (1 es la primera)
#   --hilos n        partidas a la vez (todos los núcleos si no se dice). Para medir
#                    tiempos, --hilos 1.
#   --sin-sondas     no compara las sondas (va más rápido)
#   --traza archivo  otra traza en vez de tests/paridad.json
#
# Termina con código 0 solo si todas las partidas son iguales. Si alguna no lo es, dice en
# qué turno se separa; con   node tools/godot/paridad.mjs --detalle <partida>   la traza
# lleva además los estados completos y acá sale en qué unidad y en qué campo. Esa traza
# pesa varios MB: después de depurar hay que volver a generarla sin --detalle.

const Data = preload("res://src/data/data.gd")
const Game = preload("res://src/core/game.gd")
const AI = preload("res://src/core/ai.gd")
const Sim = preload("res://tests/simulate.gd")

const RUTA := "res://tests/paridad.json"

var _trabajos := []
var _resultados := []
var _siguiente := 0
var _mutex := Mutex.new()


# ---------- huellas ----------

static func _hex(v: float) -> String:
	var b := PackedByteArray()
	b.resize(8)
	b.encode_double(0, v + 0.0)
	return b.hex_encode()


# Texto canónico de un valor, igual al que arma canon() en paridad.mjs. Distingue int de
# float, así que también se nota si en el estado se cuela un float donde va un int.
static func canon(v) -> String:
	match typeof(v):
		TYPE_NIL:
			return "n"
		TYPE_BOOL:
			return "T" if v else "F"
		TYPE_INT:
			return "i" + str(v)
		TYPE_FLOAT:
			return "f" + _hex(v)
		TYPE_STRING, TYPE_STRING_NAME:
			return JSON.stringify(str(v))
		TYPE_ARRAY:
			var p := PackedStringArray()
			for x in v: p.append(canon(x))
			return "[" + ",".join(p) + "]"
		TYPE_DICTIONARY:
			var p := PackedStringArray()
			for k in v: p.append(canon(k) + ":" + canon(v[k]))
			return "{" + ",".join(p) + "}"
	return "?" + str(v)


static func huella(v) -> String:
	return canon(v).md5_text().substr(0, 8)


# ---------- sonda ----------

static func _ids(us: Array) -> Array:
	var out := []
	for u in us: out.append(u.id)
	return out


static func _ordenes(c: Dictionary) -> Dictionary:
	return {"attack": _ids(c.attack), "heal": _ids(c.heal), "open": c.open, "lever": c.lever, "escape": c.escape}


# Todo lo que exportan game.gd y ai.gd, consultado sobre una copia del estado, y después un
# turno más: el jugador hace lo primero que tenga a mano y la IA juega con sus caminos.
# Devuelve una lista de [nombre, valor], la misma que arma sonda() en paridad.mjs.
static func sonda(s0: Dictionary) -> Array:
	var s: Dictionary = s0.duplicate(true)
	var out := []

	# el tablero, con una casilla de borde por fuera
	var filas := []
	for y in range(-1, s.h + 1):
		var fila := [y, Game.doomed(s, y), Game.turns_until_fall(s, y), ""]
		var letras := ""
		for x in range(-1, s.w + 1):
			var k := Game.key(x, y)
			letras += Game.tile_at(s, x, y)
			fila.append(k)
			fila.append(Game.key_x(k))
			fila.append(Game.key_y(k))
			fila.append((1 if Game.in_map(s, x, y) else 0) + (2 if Game.walkable(s, x, y) else 0)
				+ (4 if Game.is_exit(s, x, y) else 0) + Game.water_at(s, x, y) * 8 + Game.move_cost(s, x, y) * 32
				+ (128 if Game.can_step(s, x, y, x + 1, y) else 0) + (256 if Game.can_step(s, x, y, x, y + 1) else 0)
				+ (512 if Game.can_step(s, x + 1, y, x, y) else 0) + (1024 if Game.can_step(s, x, y + 1, x, y) else 0))
		fila[3] = letras
		filas.append(fila)
	out.append(["tablero", filas])
	out.append(["turnos", Game.turns_left(s)])
	out.append(["salidas", [Game.exit_tiles(s, "E"), Game.exit_tiles(s, "e"), Game.exit_tiles(s, "D"), Game.exit_tiles(s, "L")]])
	out.append(["campo", Game.distance_field(s, Game.exit_tiles(s, "E"))])
	out.append(["campo2", Game.distance_field(s, [[-1, 3], [4, 9], [4, 9], [0, 8], [5, s.h]])])
	var occ := Game.occupancy(s)
	var ocupadas := []
	for k in occ: ocupadas.append([k, occ[k].id])
	out.append(["ocupadas", ocupadas])
	var threat := AI.build_threat(s)
	var amenaza := []
	for th in threat: amenaza.append([th.e.id, th.tiles])
	out.append(["amenaza", amenaza])
	out.append(["peligro", AI.danger_tiles(s)])
	out.append(["pendientes", [_ids(Game.pending_units(s)), _ids(Game.pending_units(s, "player")),
		_ids(Game.pending_units(s, "ally")), _ids(Game.pending_units(s, "enemy"))]])
	out.append(["orden", [_ids(AI.ai_order(s, "ally")), _ids(AI.ai_order(s, "enemy")), _ids(AI.ai_order(s, "player"))]])

	# cada unidad: adónde llega, qué puede hacer y qué le espera contra cada contrario
	for u in s.units:
		var w = Game.weapon_of(u)
		out.append(["unidad:" + u.id, [Game.class_of(u).name, w.name if w != null else null, Game.on_map(u), Game.side_of(u),
			is_same(Game.unit_by_id(s, u.id), u), is_same(Game.unit_at(s, u.x, u.y), u),
			Game.friendly(u, s.units[0]), Game.friendly(u, s.units[-1])]])
		if not Game.on_map(u): continue
		var reach := Game.reachable(s, u)
		out.append(["alcance:" + u.id, reach])
		out.append(["alcance3:" + u.id, Game.reachable(s, u, occ, 3)])
		var lejos: Dictionary = {}
		for n in reach.values():
			if Game.can_stop(occ, u, n.x, n.y): lejos = n
		out.append(["camino:" + u.id, [Game.path_to(reach, lejos.x, lejos.y), Game.path_to(reach, u.x, u.y),
			Game.path_to(reach, -1, 0), Game.path_to(reach, u.x, s.h)]])
		out.append(["ordenes:" + u.id, [_ordenes(Game.commands_at(s, u)), _ordenes(Game.commands_at(s, u, lejos.x, lejos.y))]])
		out.append(["blancos:" + u.id, [_ids(Game.targets_from(s, u, u.x, u.y)), _ids(Game.targets_from(s, u, lejos.x, lejos.y))]])
		out.append(["muro:" + u.id, [Game.wall_bonus(s, u), Game.wall_bonus(s, u, u.y - 1), Game.wall_bonus(s, u, u.y),
			Game.wall_bonus(s, u, u.y + 1), Game.defense_of(s, u), Game.defense_of(s, u, u.y - 1), Game.defense_of(s, u, u.y + 1)]])
		out.append(["riesgo:" + u.id, [AI.threat_at(s, threat, u, u.x, u.y), AI.threat_at(s, threat, u, lejos.x, lejos.y)]])
		var pron := []
		for t in s.units:
			if not Game.on_map(t) or Game.friendly(t, u): continue
			var f := Game.forecast(s, u, t)
			pron.append([t.id, f, Game.expected_damage(f.out), Game.expected_damage(f.back), Game.forecast(s, u, t, lejos.x, lejos.y),
				Game.can_hit(s, u, u.x, u.y, t.x, t.y), Game.line_of_sight(s, u.x, u.y, t.x, t.y)])
		out.append(["pronostico:" + u.id, pron])

	# hacia dónde queda mirando una unidad
	var m := {"x": 5, "y": 5, "dir": [0, 1]}
	var giros := []
	for p in [[5, 5], [7, 6], [4, 9], [5.5, 5.25], [3.5, 2.5], [5, 4.75], [6, 4]]:
		Game.face(m, p[0], p[1])
		giros.append(m.dir.duplicate())
	Game.move_unit(s, m, 6, 5)
	giros.append([m.x, m.y, m.dir[0], m.dir[1]])
	Game.move_unit(s, m, 6, 5)
	giros.append([m.x, m.y, m.dir[0], m.dir[1]])
	Game.move_unit(s, m, 4, 8, [[6, 5], [6, 6], [5, 6], [5, 7], [5, 8], [4, 8]])
	giros.append([m.x, m.y, m.dir[0], m.dir[1]])
	Game.move_unit(s, m, 4, 2, [[4, 8]])
	giros.append([m.x, m.y, m.dir[0], m.dir[1]])
	Game.move_unit(s, m, 1, 2, [])
	giros.append([m.x, m.y, m.dir[0], m.dir[1]])
	out.append(["giros", giros])

	# un turno más, con eventos y caminos
	var turno := [["derrumbe", Game.end_phase(s)]]
	if s.result == null:
		for u in Game.pending_units(s):
			var c := Game.commands_at(s, u)
			if c.lever: turno.append([u.id, "palanca", Game.act_lever(s, u)])
			elif not c.open.is_empty(): turno.append([u.id, "abre", Game.act_open(s, u, c.open[0][0], c.open[0][1])])
			elif not c.heal.is_empty(): turno.append([u.id, "cura", Game.act_heal(s, u, c.heal[0])])
			elif not c.attack.is_empty(): turno.append([u.id, "ataca", Game.act_attack(s, u, c.attack[0])])
			else: turno.append([u.id, "espera", Game.act_wait(s, u)])
			if s.result != null: break
		for team in ["ally", "enemy"]:
			if s.result != null: break
			turno.append(["fase", Game.end_phase(s)])
			for u in AI.ai_order(s, team):
				if s.result != null: break
				if not Game.on_map(u) or u.acted: continue
				var p := AI.plan_ally(s, u) if team == "ally" else AI.plan_enemy(s, u)
				Game.move_unit(s, u, p.x, p.y, p.path)
				var ev: Array
				if p.action == null: ev = Game.act_wait(s, u)
				elif p.action.type == "attack": ev = Game.act_attack(s, u, Game.unit_by_id(s, p.action.target))
				else: ev = Game.act_escape(s, u)
				turno.append([u.id, p, ev])
		turno.append(["derrumbe", Game.end_phase(s)])
	out.append(["turno", turno])
	out.append(["estado", s])
	return out


# ---------- comparación ----------

# Juega una partida de la traza y la compara. Devuelve { errores, turnos, us, tiempos }.
static func comparar(pol: Dictionary, j: Dictionary, con_sondas: bool) -> Dictionary:
	var semilla: int = j.semilla
	var esperados: PackedStringArray = str(j.turnos).split(" ", false)
	var sondas_esperadas := PackedStringArray()
	if con_sondas and j.has("sondas"): sondas_esperadas = str(j.sondas).split(" ", false)
	var hay_sondas := not sondas_esperadas.is_empty()
	var errores := []
	if huella(Game.create_game(Data.chapter("chapter1"), semilla)) != j.inicio:
		errores.append("el estado recién creado es distinto")
	var turnos := []
	var sondas := []
	var tiempos := {}
	var aparte := [0]                         # lo que tarda la traza no cuenta como partida
	var traza := func(e: Dictionary) -> void:
		var t1 := Time.get_ticks_usec()
		turnos.append(huella(e))
		if hay_sondas: sondas.append(huella(sonda(e)))
		aparte[0] += Time.get_ticks_usec() - t1
	var t0 := Time.get_ticks_usec()
	var s := Sim.play(semilla, pol.st, traza, tiempos)
	var us: int = Time.get_ticks_usec() - t0 - aparte[0]

	var distinto := -1                        # primer turno (desde 0) que no coincide
	for i in range(mini(turnos.size(), esperados.size())):
		if turnos[i] != esperados[i]:
			distinto = i
			errores.append("el estado se separa en el turno %d (huella %s, se esperaba %s)" % [i + 1, turnos[i], esperados[i]])
			break
	if turnos.size() != esperados.size():
		errores.append("jugó %d turnos y se esperaban %d" % [turnos.size(), esperados.size()])
	var sonda_distinta := -1
	if hay_sondas:
		for i in range(mini(sondas.size(), sondas_esperadas.size())):
			if sondas[i] != sondas_esperadas[i]:
				sonda_distinta = i
				errores.append("la sonda del turno %d es distinta (huella %s, se esperaba %s)" % [i + 1, sondas[i], sondas_esperadas[i]])
				break
	var f: Dictionary = j.final
	for campo in ["result", "reason", "turn", "escapedNpc", "lostNpc", "rng"]:
		if typeof(s[campo]) != typeof(f[campo]) or s[campo] != f[campo]:
			errores.append("final: %s es %s y se esperaba %s" % [campo, str(s[campo]), str(f[campo])])
	if huella(s) != f.estado: errores.append("el estado final es distinto")
	if not errores.is_empty():
		errores.append_array(_detalle(pol, j, distinto, sonda_distinta, turnos.size()))
	return {"errores": errores, "turnos": turnos.size(), "us": us, "tiempos": tiempos, "sondas": hay_sondas}


# Vuelve a jugar la partida para decir dónde está la diferencia: campo por campo si la
# traza se generó con --detalle, y si no, cómo generarla.
static func _detalle(pol: Dictionary, j: Dictionary, turno: int, turno_sonda: int, jugados: int) -> Array:
	var out := []
	if not j.has("detalle"):
		out.append("para ver la diferencia campo por campo:  node tools/godot/paridad.mjs %d --detalle %d" % [pol.partidas, j.n])
		return out
	var d: Dictionary = j.detalle
	var estados := []
	var final: Dictionary = Sim.play(j.semilla, pol.st, func(e: Dictionary) -> void: estados.append(e.duplicate(true)))
	if turno >= 0 and turno < d.estados.size():
		out.append("turno %d, al terminar la fase enemiga:" % (turno + 1))
		_diferencias(d.estados[turno], estados[turno], "s", out)
	elif turno < 0 and d.has("final"):
		var antes := out.size()
		_diferencias(d.final, final, "s", out)
		if out.size() > antes: out.insert(antes, "estado final:")
	if turno_sonda >= 0 and turno_sonda < d.sondas.size() and turno_sonda < jugados:
		var mias := sonda(estados[turno_sonda])
		var suyas: Array = d.sondas[turno_sonda]
		var n := 0
		for i in range(mini(mias.size(), suyas.size())):
			if mias[i][0] == suyas[i][0] and huella(mias[i][1]) == suyas[i][1]: continue
			var donde := "sonda del turno %d, «%s»" % [turno_sonda + 1, mias[i][0]]
			if mias[i][0] != suyas[i][0]:
				out.append("%s: se esperaba «%s»" % [donde, suyas[i][0]])
				break
			# dentro de esa consulta, qué elementos son distintos
			var p := _partes(mias[i][1])
			var hs: PackedStringArray = str(suyas[i][2]).split(" ", false)
			if p.size() != hs.size(): out.append("%s: tiene %d elementos y se esperaban %d" % [donde, p.size(), hs.size()])
			var m := 0
			for q in range(mini(p.size(), hs.size())):
				if huella(p[q]) == hs[q]: continue
				out.append("%s, elemento %d: da %s" % [donde, q, canon(p[q]).left(400)])
				m += 1
				if m >= 2: break
			n += 1
			if n >= 4: break
		if mias.size() != suyas.size(): out.append("la sonda tiene %d consultas y se esperaban %d" % [mias.size(), suyas.size()])
	return out


# Las partes de un valor: los elementos de una lista o los pares de un diccionario.
static func _partes(v) -> Array:
	if typeof(v) == TYPE_ARRAY: return v
	if typeof(v) != TYPE_DICTIONARY: return [v]
	var out := []
	for k in v: out.append([k, v[k]])
	return out


static func _corto(v) -> String:
	var t := JSON.stringify(v, "", false)
	return t if t.length() <= 90 else t.left(87) + "..."


# Diferencias entre el estado esperado (el de la web) y el obtenido, con la ruta de cada una.
static func _diferencias(esp, obt, ruta: String, out: Array) -> void:
	if out.size() >= 40: return
	var te := typeof(esp)
	var to := typeof(obt)
	if te == TYPE_DICTIONARY and to == TYPE_DICTIONARY:
		var faltas := 0
		for k in esp:
			if obt.has(k): _diferencias(esp[k], obt[k], ruta + "." + str(k), out)
			else:
				faltas += 1
				out.append("  %s.%s: falta (se esperaba %s)" % [ruta, k, _corto(esp[k])])
		for k in obt:
			if not esp.has(k):
				faltas += 1
				out.append("  %s.%s: sobra (%s)" % [ruta, k, _corto(obt[k])])
		if faltas == 0 and esp.keys() != obt.keys():
			out.append("  %s: las claves están en otro orden: %s y se esperaba %s" % [ruta, _corto(obt.keys()), _corto(esp.keys())])
	elif te == TYPE_ARRAY and to == TYPE_ARRAY:
		if esp.size() != obt.size():
			out.append("  %s: tiene %d elementos y se esperaban %d" % [ruta, obt.size(), esp.size()])
		for i in range(mini(esp.size(), obt.size())):
			var nombre := "[%d]" % i
			if typeof(esp[i]) == TYPE_DICTIONARY and esp[i].has("id"): nombre = "[%d: %s]" % [i, esp[i].id]
			_diferencias(esp[i], obt[i], ruta + nombre, out)
	elif te != to:
		out.append("  %s: es %s (%s) y se esperaba %s (%s)" % [ruta, _corto(obt), type_string(to), _corto(esp), type_string(te)])
	elif esp != obt:
		out.append("  %s: es %s y se esperaba %s" % [ruta, _corto(obt), _corto(esp)])


# ---------- corrida ----------

func _trabajar() -> void:
	while true:
		_mutex.lock()
		var i := _siguiente
		_siguiente += 1
		_mutex.unlock()
		if i >= _trabajos.size(): return
		var t: Dictionary = _trabajos[i]
		_resultados[i] = comparar(t.pol, t.juego, t.sondas)


static func _opcion(args: Array, nombre: String, def: String) -> String:
	var i := args.find(nombre)
	return args[i + 1] if i >= 0 and i + 1 < args.size() else def


static func _ms(us) -> String:
	return "%7.1f" % (us / 1000.0)


func _correr() -> int:
	var args := Array(OS.get_cmdline_user_args())
	var ruta := _opcion(args, "--traza", RUTA)
	if not FileAccess.file_exists(ruta):
		print("paridad: falta %s. Se genera con:  node tools/godot/paridad.mjs" % ruta)
		return 2
	var traza = Data.ints(JSON.parse_string(FileAccess.get_file_as_string(ruta)))
	if typeof(traza) != TYPE_DICTIONARY or int(traza.get("version", 0)) != 1:
		print("paridad: %s no se entiende. Se genera con:  node tools/godot/paridad.mjs" % ruta)
		return 2

	var desde := 1
	var hasta := int(traza.partidas)
	var rango := _opcion(args, "--partidas", "")
	if rango != "":
		var partes := rango.split("-")
		if partes.size() == 2:
			desde = int(partes[0])
			hasta = int(partes[1])
		else:
			hasta = int(partes[0])
	var solo := int(_opcion(args, "--politica", "0"))
	var hilos := clampi(int(_opcion(args, "--hilos", str(OS.get_processor_count()))), 1, 16)
	var con_sondas := not args.has("--sin-sondas")

	Data.chapter("chapter1")                  # se lee antes de repartir el trabajo
	var k := 0
	for pol in traza.politicas:
		k += 1
		pol["partidas"] = traza.partidas
		if solo > 0 and k != solo: continue
		for j in pol.juegos:
			if j.n >= desde and j.n <= hasta: _trabajos.append({"pol": pol, "juego": j, "sondas": con_sondas})
	_resultados.resize(_trabajos.size())
	hilos = mini(hilos, maxi(1, _trabajos.size()))

	var t0 := Time.get_ticks_msec()
	if hilos == 1:
		_trabajar()
	else:
		var lista := []
		for i in range(hilos):
			var h := Thread.new()
			h.start(_trabajar)
			lista.append(h)
		for h in lista: h.wait_to_finish()
	var segundos := (Time.get_ticks_msec() - t0) / 1000.0

	# resumen por política, y los errores
	var iguales := 0
	var turnos := 0
	var con_sonda := 0
	var por_politica := {}
	var tiempos := {}
	var partida := {"n": 0, "total": 0, "max": 0}
	for i in range(_trabajos.size()):
		var t: Dictionary = _trabajos[i]
		var r: Dictionary = _resultados[i]
		var nombre: String = t.pol.nombre
		if not por_politica.has(nombre): por_politica[nombre] = [0, 0]
		por_politica[nombre][1] += 1
		turnos += r.turnos
		if r.sondas: con_sonda += 1
		partida.n += 1
		partida.total += r.us
		partida.max = maxi(partida.max, r.us)
		for nombre_t in r.tiempos:
			var a: Dictionary = r.tiempos[nombre_t]
			if not tiempos.has(nombre_t): tiempos[nombre_t] = {"n": 0, "total": 0, "max": 0}
			tiempos[nombre_t].n += a.n
			tiempos[nombre_t].total += a.total
			tiempos[nombre_t].max = maxi(tiempos[nombre_t].max, a.max)
		if r.errores.is_empty():
			iguales += 1
			por_politica[nombre][0] += 1
		else:
			print("DISTINTA: «%s», partida %d (semilla %d)" % [nombre, t.juego.n, t.juego.semilla])
			for e in r.errores: print("  ", e)
	for nombre in por_politica:
		print("%s %d/%d iguales" % [nombre.rpad(46), por_politica[nombre][0], por_politica[nombre][1]])
	print("paridad: %d/%d partidas iguales (%d turnos, %d partidas con sondas; Godot %s, %d %s, %.0f s)" % [
		iguales, _trabajos.size(), turnos, con_sonda, Engine.get_version_info().string, hilos,
		"hilo" if hilos == 1 else "hilos", segundos])

	if partida.n > 0:
		print("tiempos en ms, con %d %s%s:" % [hilos, "hilo" if hilos == 1 else "hilos", "" if hilos == 1 else " (para medir bien, --hilos 1)"])
		var nombres := {"player": "fase del jugador (los cuatro bots)", "ally": "fase de los vecinos", "enemy": "fase de la Guardia",
			"plan_ally": "plan de un vecino", "plan_enemy": "plan de un guardia"}
		print("  %s media %s   máx %s" % ["partida entera".rpad(36), _ms(partida.total / float(partida.n)), _ms(partida.max)])
		for nombre_t in nombres:
			if not tiempos.has(nombre_t): continue
			var a: Dictionary = tiempos[nombre_t]
			print("  %s media %s   máx %s" % [nombres[nombre_t].rpad(36), _ms(a.total / float(maxi(1, a.n))), _ms(a.max)])
	if not traza.get("detalle", []).is_empty():
		print("esta traza lleva el detalle de algunas partidas y pesa mucho más. Para dejarla como estaba:  node tools/godot/paridad.mjs %d" % traza.partidas)
	return 0 if iguales == _trabajos.size() and not _trabajos.is_empty() else 1


func _init() -> void:
	quit(_correr())
