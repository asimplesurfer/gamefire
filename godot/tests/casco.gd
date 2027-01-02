extends SceneTree
# Prueba del capítulo del casco (El mismo cable): el cable y las parejas, el empujón sin
# gravedad, quién sale despedido y cómo vuelve, las grietas de varias soldaduras, la espuma,
# las respuestas del capitán y su lealtad, los cuerpos a la deriva, la antena y cómo termina.
#
#   $GODOT --headless --path godot --script res://tests/casco.gd
#   $GODOT --headless --path godot --script res://tests/casco.gd -- medir 30      juega 30 partidas de cada caso
#   ... -- medir 30 ver="con todos"      muestra, además, la primera de ese caso
#   ... -- medir 30 parte=0/2            solo esa parte de los casos (para repartirlos)
#   ... -- medir 30 legado=/ruta.json    con ese legado
#   ... -- medir 30 'olas={"nivel":4}'   con otros números en waves ('golpe={"flojo":3}', en push)
#   ... -- medir 30 cable=7 llega=36   con otro largo del cable, y otro plazo
#   ... -- medir 30 quita=0.4            con cuatro de cada diez enemigos menos
#   ... -- medir 30 uno=quiroga          sale uno solo, con el robot
#   ... -- medir 30 solo=0,8             solo sin partida anterior (0) y con el legado 8

const Game = preload("res://src/core/game.gd")
const AI = preload("res://src/core/ai.gd")
const Data = preload("res://src/data/data.gd")
const Tunel = preload("res://tests/tunel.gd")
const CAPITULO := "chapter_casco"
const TOPE := 40

var pruebas := 0
var fallas := 0
var partes := 1
var parte := 0
var casos_vistos := 0


func ok(cond: bool, que: String) -> void:
	pruebas += 1
	if not cond:
		fallas += 1
		print("  FALLA: ", que)


static func nueva(semilla: int = 1, legado = null) -> Dictionary:
	var c := Data.chapter(CAPITULO)
	var s: Dictionary = Game.create_game(c, semilla, legado)
	Game.decidir(s, c, "racion", "media")
	return s


static func enjambre(s: Dictionary) -> Array:
	return s.units.filter(func(u): return u.team == "enemy" and Game.on_map(u))


static func nuestros(s: Dictionary) -> Array:
	return s.units.filter(func(u): return u.team == "player" and Game.on_map(u) and not u.has("cosa"))


static func poner(s: Dictionary, id: String, x: int, y: int) -> Dictionary:
	var u: Dictionary = Game.unit_by_id(s, id)
	u.x = x
	u.y = y
	return u


static func sin_enjambre(s: Dictionary) -> void:
	for u in s.units: if u.team == "enemy": u.alive = false


static func evento(ev: Array, t: String) -> Variant:
	for e in ev: if e.t == t: return e
	return null


static func enemigos(s: Dictionary) -> Array:
	return Tunel.enemigos(s)


static func pasar(s: Dictionary) -> Array:
	return Tunel.pasar(s)


# ---------- un jugador automático ----------

static func _paradas(s: Dictionary, u: Dictionary) -> Array:
	var occ := Game.occupancy(s)
	var out := []
	for n in Game.reachable(s, u, occ).values():
		if Game.can_stop(occ, u, n.x, n.y): out.append(n)
	return out


# Cuánto conviene no quedarse en (x, y): el daño que puede entrar ahí, y si un golpe desde
# alguno de los lados lo tira de la nave.
static func _riesgo(s: Dictionary, threat: Array, u: Dictionary, x: int, y: int) -> float:
	var a := AI.threat_at(s, threat, u, x, y)
	var herida := 1.0 - float(u.hp) / float(u.maxhp)
	var r := a * (0.3 + herida * 0.8) + (15.0 if a >= u.hp else 0.0)
	if a > 0.0:
		for j in range(4):
			var ax: int = x + Game.DIR_X[j]
			var ay: int = y + Game.DIR_Y[j]
			if not Game.walkable(s, ax, ay): continue
			var va := Game.push_plan(s, {"skills": []}, u, ax, ay, x, y)
			if va.que == "fuera":
				var ancla: bool = Game.mates_of(s, u).any(func(o): return not o.get("flota", false) and Game.has_grip(s, o.x, o.y))
				if Game.robot_of(s) != null: r += 4.0 if Game.robot_risk(s, u, x, y) < 99 else 14.0
				else: r += (1.0 if ancla else 5.0) if va.flota and Game.holding(s, u) == null else 14.0
				break
	return r


static func _pegar(s: Dictionary, u: Dictionary, threat: Array, minimo: float = 0.0, zanja: bool = false) -> bool:
	var mejor = null
	var paradas: Array = _paradas(s, u).filter(func(n): return not zanja or Game.has_grip(s, n.x, n.y))
	var piso := 999.0                               # lo que se arriesga en cualquier lado no cuenta
	for n in paradas:
		n["riesgo"] = _riesgo(s, threat, u, n.x, n.y)
		piso = minf(piso, n.riesgo)
	for n in paradas:
		var riesgo: float = (n.riesgo - piso) * 0.6
		for t in Game.targets_from(s, u, n.x, n.y):
			var f := Game.forecast(s, u, t, n.x, n.y)
			if f.out == null: continue
			var sc: float = Game.expected_damage(f.out)
			if f.out.dmg * f.out.times >= t.hp: sc += 6.0 * f.out.hit / 100.0
			elif Game.push_plan(s, u, t, n.x, n.y, t.x, t.y).que == "fuera": sc += 12.0 * f.out.hit / 100.0
			for g in f.get("also", []):
				var e: float = Game.expected_damage(g.st)
				if g.u.team == "enemy": sc += e
				else: sc -= e * 4.0 + 3.0
			sc -= Game.expected_damage(f.back) * 0.6 + riesgo
			if f.back != null and f.back.dmg * f.back.times >= u.hp: sc -= 30.0
			if f.back != null and Game.push_plan(s, t, u, t.x, t.y, n.x, n.y).que == "fuera": sc -= 8.0
			if mejor == null or sc > mejor.sc: mejor = {"sc": sc, "n": n, "t": t}
	if mejor == null or mejor.sc <= minimo: return false
	Game.move_unit(s, u, mejor.n.x, mejor.n.y)
	Game.act_attack(s, u, mejor.t)
	return true


static func _a_la_zanja(s: Dictionary, u: Dictionary, zanja: Array, threat: Array) -> bool:
	if not zanja.any(func(t): return t[0] == u.x and t[1] == u.y):
		_acercar(s, u, zanja, threat, 0.1 if Game.holder_of(s, u) != null else 0.6)
		if Game.spray_of(s, u) > 0:
			var cubre: Array = Game.commands_at(s, u).burb
			cubre.sort_custom(func(a, b): return float(a.hp) / a.maxhp < float(b.hp) / b.maxhp)
			if not cubre.is_empty() and float(cubre[0].hp) / cubre[0].maxhp < 0.6:
				Game.act_bubble(s, u, cubre[0])
				return true
		var cerca: Array = Game.targets_from(s, u, u.x, u.y)
		if not cerca.is_empty() and Game.forecast(s, u, cerca[0]).out != null: Game.act_attack(s, u, cerca[0])
		else: Game.act_wait(s, u)
	elif not _pegar(s, u, threat, 0.0, true): Game.act_wait(s, u)
	return true


# Las casillas de la zanja desde donde el cable alcanza para trabajar en la grieta b.
static func _zanja_de(s: Dictionary, zanja: Array, b) -> Array:
	if b == null: return zanja
	return zanja.filter(func(t): return absi(t[0] - b.x) + absi(t[1] - b.y) <= 7)


static func _curar(s: Dictionary, u: Dictionary, threat: Array, zanja: bool = false) -> bool:
	if Game.heal_of(u) <= 0: return false
	var mejor = null
	for n in _paradas(s, u):
		if zanja and not Game.has_grip(s, n.x, n.y): continue
		for o in Game.commands_at(s, u, n.x, n.y).heal:
			var falta: int = mini(Game.heal_of(u), int(o.maxhp) - int(o.hp))
			if falta < 6: continue
			var sc: float = float(falta) - _riesgo(s, threat, u, n.x, n.y)
			if mejor == null or sc > mejor.sc: mejor = {"sc": sc, "n": n, "o": o}
	if mejor == null: return false
	Game.move_unit(s, u, mejor.n.x, mejor.n.y)
	Game.act_heal(s, u, mejor.o)
	return true


static func _acercar(s: Dictionary, u: Dictionary, metas: Array, threat: Array, cuidado: float = 0.5) -> int:
	if metas.is_empty(): return 99
	var field := Game.distance_field(s, metas)
	var mejor = null
	for n in _paradas(s, u):
		var d: int = field.get(Game.key(n.x, n.y), 99)
		var sc: float = -float(d) - _riesgo(s, threat, u, n.x, n.y) * cuidado - n.cost * 0.01
		if Game.robot_of(s) != null and not u.has("cosa") and Game.robot_risk(s, u, n.x, n.y) == 99: sc -= 12.0      # no se aleja del robot
		if mejor == null or sc > mejor.sc: mejor = {"sc": sc, "n": n, "d": d}
	if mejor == null: return 99
	Game.move_unit(s, u, mejor.n.x, mejor.n.y)
	return mejor.d


static func _junto_a(s: Dictionary, x: int, y: int) -> Array:
	var out := []
	for j in range(4):
		if Game.walkable(s, x + Game.DIR_X[j], y + Game.DIR_Y[j]): out.append([x + Game.DIR_X[j], y + Game.DIR_Y[j]])
	return out


# De cada cable, quién se mete en la zanja a sujetar: el que más aguante, sin contar a quien suelda.
static func _anclas(s: Dictionary) -> Dictionary:
	var out := {}
	for c in s.cuerdas:
		var mejor = null
		for id in c.ids:
			var u = Game.unit_by_id(s, id)
			if u == null or not Game.on_map(u) or u.get("flota", false) or Game.class_of(u).get("seals", false) or Game.spray_of(s, u) > 0: continue
			if mejor == null or u.hp + u.def * 3 > mejor.hp + mejor.def * 3: mejor = u
		if mejor != null: out[mejor.id] = true
	return out


# El robot de quien sale solo: va por quien flota o, si no hay nadie, se queda cerca.
static func _el_robot(s: Dictionary, al_final: bool) -> void:
	var r = Game.robot_of(s)
	if r == null or r.acted or s.result != null: return
	var f = Game.adrift(s)
	if f != null:
		var desde: Array = _paradas(s, r).filter(func(n): return Game.hauls(s, r, n.x, n.y) != null)
		desde.sort_custom(func(a, b): return Game.void_near(s, a.x, a.y) > Game.void_near(s, b.x, b.y))
		if desde.is_empty():
			var metas := []
			for y in s.h: for x in s.w: if Game.walkable(s, x, y) and absi(f.x - x) + absi(f.y - y) <= int(s.robot.alcance): metas.append([x, y])
			_acercar(s, r, metas, [], 0.0)
			Game.act_wait(s, r)
		else:
			Game.move_unit(s, r, desde[0].x, desde[0].y)
			Game.act_haul(s, r)
	elif al_final and not nuestros(s).is_empty():
		var u: Dictionary = nuestros(s)[0]
		_acercar(s, r, _junto_a(s, u.x, u.y), [], 0.0)
		Game.act_wait(s, r)


# Con la mochila vacía: al lado del robot, a llenarla.
static func _recargar(s: Dictionary, u: Dictionary, threat: Array) -> bool:
	var r = Game.robot_of(s)
	if r == null or int(s.espuma) > 0 or int(s.robot.repuesto) <= 0 or Game.open_breaches(s).is_empty(): return false
	_acercar(s, u, _junto_a(s, r.x, r.y), threat, 0.1)
	if Game.act_refill(s, u).is_empty(): Game.act_wait(s, u)
	return true


static func turno(s: Dictionary) -> void:
	_el_robot(s, false)
	_mover_a_todos(s)
	_el_robot(s, true)


static func _mover_a_todos(s: Dictionary) -> void:
	var exits := Game.exit_tiles(s, "á")
	var abiertas: Array = Game.open_breaches(s)
	for u in nuestros(s):                           # primero, traer a quien flota
		if s.result == null and Game.holding(s, u) != null: Game.act_haul(s, u)
	var gente: Array = nuestros(s).filter(func(u): return not u.acted)
	var volver: bool = abiertas.is_empty()
	var meta = null
	var md := 9999
	var quien = null
	for u in gente:
		if Game.class_of(u).get("seals", false): quien = u
	if quien == null:
		for u in gente: if Game.spray_of(s, u) > 0: quien = u
	for b in abiertas:                              # la grieta que le quede más cerca a quien suelda
		var d := 0
		if quien != null: d = Game.distance_field(s, _junto_a(s, b.x, b.y)).get(Game.key(quien.x, quien.y), 99) - 3 * int(b.done)
		if d < md:
			md = d
			meta = b
	if s.has("bot_meta") and s.bot_meta.open: meta = s.bot_meta      # hasta cerrarla, no cambia de grieta
	elif meta != null: s["bot_meta"] = meta
	var anclas := _anclas(s)
	var otra = meta                                 # y la operadora, con su espuma, a la que quede más lejos de esa
	if meta != null and int(s.espuma) > 0:
		for b in abiertas:
			if absi(b.x - meta.x) + absi(b.y - meta.y) > absi(otra.x - meta.x) + absi(otra.y - meta.y): otra = b
		if s.has("bot_otra") and s.bot_otra.open and s.bot_otra != meta: otra = s.bot_otra
		s["bot_otra"] = otra
	gente.sort_custom(func(a, b): return _orden(s, a) - (20 if anclas.has(a.id) else 0) < _orden(s, b) - (20 if anclas.has(b.id) else 0))
	var zanja := Game.exit_tiles(s, "-")
	if abiertas.is_empty() and not s.decisiones.has("antena"):
		Game.decidir(s, Data.chapter(CAPITULO), "antena", "harto" if Game.fed_up(s) else ("juntos" if Game.tied(s) else "libre"))
	var a_la_antena: Array = _junto_a(s, int(s.antena.x), int(s.antena.y))
	var debe = null                                 # quien le discute al capitán no entra sin haberla visto
	for u in gente: if Game.owes_antenna(s, u): debe = u
	# al salir, mientras haya muchos encima, todos a la zanja, a dejar que vengan
	var encima := 0
	for e in enjambre(s):
		if gente.any(func(u): return absi(u.x - e.x) + absi(u.y - e.y) <= 7): encima += 1
	var aguantar: bool = not volver and s.turn <= 3 and encima > gente.size()
	for u in gente:
		if s.result != null: return
		if not Game.on_map(u) or u.acted: continue
		var threat := AI.build_threat(s)
		if debe != null and (is_same(u, debe) or Game.mates_of(s, debe).has(u)) and Game.owes_antenna(s, debe):
			_acercar(s, u, a_la_antena, threat, 0.1)
			if Game.commands_at(s, u).get("antena", false): Game.act_antenna(s, u)
			else:
				var cerca: Array = Game.targets_from(s, u, u.x, u.y)
				if not cerca.is_empty() and Game.forecast(s, u, cerca[0]).out != null: Game.act_attack(s, u, cerca[0])
				else: Game.act_wait(s, u)
			continue
		if volver:
			if Game.is_exit(s, u.x, u.y) and Game.commands_at(s, u).escape:
				Game.act_escape(s, u)
				continue
			var sale = null
			for n in _paradas(s, u):
				if Game.is_exit(s, n.x, n.y) and (sale == null or n.cost < sale.cost): sale = n
			if sale != null and Game.holding(s, u) == null:
				Game.move_unit(s, u, sale.x, sale.y)
				Game.act_escape(s, u)
				continue
			_acercar(s, u, exits, threat, 0.8)
			var cerca: Array = Game.targets_from(s, u, u.x, u.y)
			if not cerca.is_empty() and Game.forecast(s, u, cerca[0]).out != null: Game.act_attack(s, u, cerca[0])
			else: Game.act_wait(s, u)
			continue
		if _recargar(s, u, threat): continue
		var suya = otra if (Game.mates_of(s, u) + [u]).any(func(o): return Game.spray_of(s, o) > 0) and not (Game.mates_of(s, u) + [u]).any(func(o): return Game.class_of(o).get("seals", false)) else meta
		var firme: bool = Game.mates_of(s, u).any(func(o): return not o.get("flota", false) and Game.has_grip(s, o.x, o.y))      # lo sujeta alguien a quien no van a mover
		if (anclas.has(u.id) or aguantar or not firme) and Game.robot_of(s) == null and not (Game.heal_of(u) > 0 and _curar(s, u, threat, aguantar)) and _a_la_zanja(s, u, _zanja_de(s, zanja, suya), threat): continue
		if u.acted: continue
		if _curar(s, u, threat): continue
		if Game.class_of(u).get("seals", false) and meta != null:
			var hecho := false
			var mejor = null
			for n in _paradas(s, u):
				for b in Game.commands_at(s, u, n.x, n.y).seal:
					var sc: float = -_riesgo(s, threat, u, n.x, n.y)
					if mejor == null or sc > mejor.sc: mejor = {"sc": sc, "n": n, "b": b}
			if mejor != null and (mejor.sc > -14.0 or AI.threat_at(s, threat, u, mejor.n.x, mejor.n.y) * 0.45 < u.hp):
				Game.move_unit(s, u, mejor.n.x, mejor.n.y)
				Game.act_seal(s, u, mejor.b)
				hecho = true
			if hecho: continue
			_acercar(s, u, _junto_a(s, meta.x, meta.y), threat, 0.2 if u.hp * 2 > u.maxhp else 0.6)
			Game.act_wait(s, u)
			continue
		if Game.spray_of(s, u) > 0 and meta != null:
			var mejor = null
			if int(s.espuma) > 0:
				for n in _paradas(s, u):
					var c = Game.commands_at(s, u, n.x, n.y).get("espuma")
					if c == null: continue
					for b in c.breaches:
						var sc: float = -_riesgo(s, threat, u, n.x, n.y)
						if mejor == null or sc > mejor.sc: mejor = {"sc": sc, "n": n, "b": b}
			if mejor != null and (mejor.sc > -12.0 or AI.threat_at(s, threat, u, mejor.n.x, mejor.n.y) * 0.45 < u.hp):
				Game.move_unit(s, u, mejor.n.x, mejor.n.y)
				Game.act_foam(s, u, int(mejor.b.x), int(mejor.b.y))
				continue
			_acercar(s, u, _junto_a(s, otra.x, otra.y), threat, 0.25)
			var cubre: Array = Game.commands_at(s, u).burb
			cubre.sort_custom(func(a, b): return float(a.hp) / a.maxhp < float(b.hp) / b.maxhp)
			if not cubre.is_empty(): Game.act_bubble(s, u, cubre[0])
			else: Game.act_wait(s, u)
			continue
		if _pegar(s, u, threat): continue
		if suya != null: _acercar(s, u, _junto_a(s, suya.x, suya.y), threat, 0.2)
		Game.act_wait(s, u)


# Primero los que pelean, después quien suelda y rocía, y al final la médica.
static func _orden(_s: Dictionary, u: Dictionary) -> int:
	if Game.heal_of(u) > 0: return 9
	if Game.class_of(u).get("seals", false): return 6
	if Game.apoyo_of(u) > 0 or u.get("aerosol", false): return 7
	return {"teniente": 0, "artillero": 1, "infante": 2, "capitan": 3, "segundo": 4}.get(u.cls, 5)


static func dibujo(s: Dictionary) -> String:
	var occ := Game.occupancy(s)
	var filas := []
	for y in range(s.h):
		var r := "%2d " % y
		for x in range(s.w):
			var u = occ.get(Game.key(x, y))
			if u == null: r += str(s.tiles[y][x]).replace("/", " ").replace("_", ".")
			elif u.team == "enemy": r += {"roedor": "r", "cortador": "c", "perforador": "p", "mosquito": "m"}[u.cls]
			else: r += str(u.id).substr(0, 1).to_upper()
		filas.append(r)
	var vidas := []
	for u in s.units:
		if u.team == "player" and not u.has("cosa"): vidas.append("%s %s" % [u.id, (str(u.hp) + ("~" if u.get("flota", false) else "") + (">" if u.escaped else "")) if u.alive else "†"])
	return "\n".join(filas) + "\n   " + " · ".join(vidas)


static func jugar(semilla: int, legado, ver: bool = false) -> Dictionary:
	var s := nueva(semilla, legado)
	s["vuelos"] = 0
	s["tirados"] = 0
	s["muertes"] = {}
	while s.result == null and s.turn <= TOPE:
		var antes: Array = nuestros(s).map(func(u): return u.id)
		turno(s)
		s.tirados += s.units.filter(func(u): return u.team == "enemy" and u.get("vacio", false) and not u.has("contado")).size()
		for u in s.units: if u.team == "enemy" and u.get("vacio", false): u["contado"] = true
		if ver: print("— turno %d · grietas %s · espuma %d\n%s" % [s.turn, s.breaches.map(func(b): return "%d/%d" % [b.done, b.need]), s.espuma, dibujo(s)])
		if s.result != null: break
		var ev := enemigos(s)
		for e in ev:
			if e.t == "fling" and antes.has(e.id): s.vuelos += 1
			if e.t == "die" and antes.has(e.id): s.muertes[e.cause] = int(s.muertes.get(e.cause, 0)) + 1
			if ver and e.t in ["fling", "haul", "die", "cable", "relief", "stand", "result"]: print("     ", e)
		Tunel._aprender(s)
	return s


func medir(n: int, ver: String, legado, rotulo: String) -> void:
	casos_vistos += 1
	if (casos_vistos - 1) % partes != parte: return
	var cuenta := {}
	var bajas := {}
	var turnos := 0
	var sin_bajas := 0
	var causas := {}
	var soldado := 0
	var vuelos := 0
	var tirados := 0
	var nacidos := 0
	var derribos := 0
	var perdida := 0
	var niveles := 0.0
	var t0 := Time.get_ticks_msec()
	for i in range(1, n + 1):
		var s := jugar(i * 7919, legado, ver != "" and rotulo.contains(ver) and i == 1)
		var como := "%s/%s" % [s.result, s.reason] if s.result != null else "trabada"
		cuenta[como] = int(cuenta.get(como, 0)) + 1
		turnos += s.turn
		vuelos += s.vuelos
		for b in s.breaches: soldado += int(b.done)
		for k in s.muertes: causas[k] = causas.get(k, 0) + s.muertes[k]
		tirados += s.tirados
		nacidos += s.born
		var cayeron := 0
		for u in s.units:
			if u.team == "enemy":
				if not u.alive: derribos += 1
				continue
			perdida += int(u.maxhp) - (int(u.hp) if u.alive else 0)
			if not u.alive:
				cayeron += 1
				bajas[u.id] = bajas.get(u.id, 0) + 1
		if cayeron == 0: sin_bajas += 1
	var fn := float(n)
	var claves := cuenta.keys()
	claves.sort()
	var total := 0
	var lista := []
	for id in bajas:
		total += bajas[id]
		lista.append("%s %d%%" % [id, round(100.0 * bajas[id] / fn)])
	print("%s: %d partidas · %s · turnos %.1f · %.1f s" % [rotulo, n, " · ".join(claves.map(func(k): return "%s %d%%" % [k, round(100.0 * cuenta[k] / fn)])), turnos / fn, (Time.get_ticks_msec() - t0) / 1000.0])
	print("  sin bajas %d%% · bajas %.2f · despedidos %.1f · tirados al vacío %.1f · llegan %.1f · derribados %.1f · vida perdida %.0f · %s · por %s · soldaduras %.1f" % [round(100.0 * sin_bajas / fn), total / fn, vuelos / fn, tirados / fn, nacidos / fn, derribos / fn, perdida / fn, " · ".join(lista), ", ".join(causas.keys().map(func(k): return "%s %.1f" % [k, causas[k] / fn])), soldado / fn])


# En todos los capítulos: nadie empieza parado en un muro ni puede terminar en uno. (En «La sacudida»,
# quien vuela se posa en cualquier cara de la sala: ver sacudida.gd.)
func _nadie_en_los_muros() -> void:
	for f in DirAccess.get_files_at("res://data"):
		if not f.begins_with("chapter"): continue
		var c := Data.chapter(f.get_basename())
		if not c.has("units"): continue
		var s: Dictionary = Game.create_game(c, 7, null)
		var occ := Game.occupancy(s)
		for u in s.units:
			if not Game.on_map(u): continue
			ok(Game.walkable(s, u.x, u.y), "%s: %s empieza en un muro (%d, %d)" % [f, u.id, u.x, u.y])
			ok(Game.reachable(s, u, occ).values().all(func(n): return Game.walkable(s, n.x, n.y) or (s.has("giro") and Game.flies(u))), "%s: %s no llega a ningún muro" % [f, u.id])


# ---------- las reglas ----------

# Un golpe seguro de a contra d, con la fuerza justa para lastimar sin matar.
static func _pega(s: Dictionary, a: Dictionary, d: Dictionary) -> Array:
	d.hp = d.maxhp
	var en := [a.x, a.y]
	for i in 60:
		a.x = en[0]
		a.y = en[1]
		var ev := Game.act_attack(s, a, d)
		if ev.any(func(e): return e.t == "attack" and e.get("hit", false) and int(e.get("dmg", 0)) > 0) or d.hp < d.maxhp or not d.alive: return ev
		a.acted = false
	return []


const PAREJAS := "quiroga+ibarra,maidana+nico,greta+clara,noemi+dante,robles"


# Un mapa con los de quienes (los demás ya entraron) y un cortador que no muere, si hace falta.
func _solos(semilla: int, quienes: Array) -> Dictionary:
	var s := nueva(semilla)
	sin_enjambre(s)
	Game.decidir(s, Data.chapter(CAPITULO), "parejas", PAREJAS)
	for u in s.units:
		if u.team != "player": continue
		u.maxhp = 200
		u.hp = 200
		u.def = 0
		u.spd = 0
		if not quienes.has(u.id): u.escaped = true
	return s


static func _bicho(s: Dictionary, cls: String, x: int, y: int) -> Dictionary:
	var b: Dictionary = s.units.filter(func(u): return u.cls == cls)[0]
	b.alive = true
	b.maxhp = 200
	b.hp = 200
	b.skl = 60
	b.ai = "hunt"
	b.acted = false
	b.x = x
	b.y = y
	return b


func el_cable() -> void:
	var s := nueva(3)
	var q: Dictionary = Game.unit_by_id(s, "quiroga")
	ok(s.contra == "ibarra" and Game.mates_of(s, q).any(func(o): return o.id == "ibarra"), "el capitán sale atado con Ibarra")
	ok(Game.tied(s), "y siguen atados")
	ok(Game.fixed_pair(s) == ["quiroga", "ibarra"], "esa pareja no se elige")
	ok(s.cuerdas.size() == 4 and s.cuerdas.all(func(x): return x.ids.size() == 2), "son nueve: cuatro parejas")
	var sueltos: Array = nuestros(s).filter(func(u): return Game.mates_of(s, u).is_empty())
	ok(sueltos.size() == 1 and Game.default_pairs(s)[-1] == [sueltos[0].id] and not Game.class_of(sueltos[0]).get("seals", false), "y uno sin cable, el último de la lista: %s" % [Game.default_pairs(s)])
	ok(nuestros(s).all(func(u): return Game.fixed_pair(s).has(u.id) or Game.class_of(u).get("seals", false) or u.maxhp + 3 * u.def <= sueltos[0].maxhp + 3 * sueltos[0].def), "que es el que más aguanta")
	var c := Data.chapter(CAPITULO)
	Game.decidir(s, c, "parejas", "quiroga+maidana,ibarra+noemi,greta+nico,robles+dante,clara")
	ok(Game.mates_of(s, q).map(func(o): return o.id) == ["ibarra"], "aunque se pida otra cosa")
	Game.decidir(s, c, "parejas", PAREJAS)
	ok(Game.partner_of(s, Game.unit_by_id(s, "maidana")).id == "nico", "las demás, sí: Maidana con Nico")
	ok(Game.partner_of(s, Game.unit_by_id(s, "robles")) == null, "y quien queda solo no va en el cable de nadie")
	ok(Game.write_pairs(Game.parse_pairs(PAREJAS)) == PAREJAS, "las parejas se escriben y se leen igual")
	# el cable tiene largo, y vale para los dos
	var largo: int = s.cable.largo
	s = _solos(4, ["maidana", "nico", "greta"])
	var g := poner(s, "greta", 10, 9)
	var m := poner(s, "maidana", 11, 9)
	var n := poner(s, "nico", 9, 11 - largo)
	ok(Game.taut(s, m) and Game.taut(s, n) and not Game.taut(s, g), "a %d casillas el cable de Maidana y Nico está tirante" % largo)
	for u in [m, n]:
		var o: Dictionary = n if u == m else m
		var paradas := Game.reachable(s, u).values()
		ok(paradas.size() > 3 and paradas.all(func(p): return absi(p.x - o.x) + absi(p.y - o.y) <= largo), "%s no se aleja más de su compañero, pero sí se le acerca" % u.name)
	ok(Game.reachable(s, g).values().any(func(p): return absi(p.x - 11) + absi(p.y - 9) >= g.mov), "a Greta, que quedó sin nadie, no la frena nada")
	n["flota"] = true
	ok(Game.reachable(s, m).values().all(func(p): return absi(p.x - n.x) + absi(p.y - n.y) <= largo), "quien sujeta a alguien que flota tampoco se puede alejar")
	n.erase("flota")
	# quien se queda solo ya no se ata a nadie
	ok(Game.mates_of(s, g).is_empty(), "Clara entró: Greta quedó sin nadie en su cable")
	s.phase = "player"
	Game.end_phase(s)
	ok(Game.mates_of(s, g).is_empty() and Game.partner_of(s, m) == n, "y no se engancha al de Maidana por terminar el turno a su lado")


func el_empujon() -> void:
	var s := _solos(5, ["maidana", "nico"])
	var b := _bicho(s, "cortador", 9, 9)
	var m := poner(s, "maidana", 10, 9)
	var n := poner(s, "nico", 20, 5)
	var p := Game.push_plan(s, b, m, 9, 9, 10, 9)
	ok(p.que == "corre" and p.x == 16 and p.y == 9, "el golpe de un cortador manda seis casillas más allá: %s" % p)
	var r: Dictionary = b.duplicate()
	r.cls = "roedor"
	p = Game.push_plan(s, r, m, 9, 9, 10, 9)
	ok(p.que == "corre" and p.x == 14, "y el de los demás, cuatro")
	n.x = 14
	n.y = 9
	ok(Game.push_plan(s, r, m, 9, 9, 10, 9).x == 13, "si cae donde hay alguien, queda en la anterior")
	poner(s, "nico", 6, 9)
	p = Game.push_plan(s, b, m, 9, 9, 10, 9)
	ok(p.que == "corre" and p.por == "cable" and p.x == 6 + int(s.cable.largo), "si el cable no da más, lo frena ahí: %s" % p)
	poner(s, "nico", 10, 9 - int(s.cable.largo))
	ok(Game.push_plan(s, b, m, 9, 9, 10, 9).que == "queda", "y si ya estaba tirante, no se mueve")
	poner(s, "nico", 12, 9)
	ok(Game.push_plan(s, r, m, 9, 9, 10, 9).x == 14, "y a quien esté en el medio le pasa por arriba")
	ok(Game.push_plan(s, r, m, 9, 8, 10, 8).x == 14, "lo mismo en cualquier fila")
	poner(s, "maidana", 15, 16)
	poner(s, "nico", 15, 14)
	p = Game.push_plan(s, b, m, 14, 16, 15, 16)
	ok(p.que == "corre" and p.por == "choca" and p.x == 17, "lo que sobresale del casco lo frena")
	poner(s, "maidana", 10, 11)
	ok(Game.has_grip(s, 10, 11) and Game.push_plan(s, b, m, 9, 11, 10, 11).por == "zanja", "en la zanja no se mueve")
	poner(s, "maidana", 22, 9)
	poner(s, "nico", 26, 8)
	ok(Game.push_plan(s, r, m, 21, 9, 22, 9).x == 26, "a seis del borde, un roedor todavía lo deja en el casco")
	var fuera := Game.push_plan(s, b, m, 21, 9, 22, 9)
	ok(fuera.que == "fuera" and fuera.flota and absi(fuera.x - 26) + absi(fuera.y - 8) <= int(s.cable.largo), "un cortador lo saca, y el cable de Nico lo retiene")
	poner(s, "nico", 20, 9)
	ok(Game.push_plan(s, b, m, 21, 9, 22, 9).que == "corre", "con Nico del lado de adentro, el cable no lo deja ni llegar al borde")
	poner(s, "nico", 26, 8)
	ok(Game.al_borde(s, 22, 9) and not Game.al_borde(s, 14, 9) and not Game.al_borde(s, 10, 11), "de dónde puede salir volando se sabe de antes")
	n["flota"] = true
	ok(not Game.push_plan(s, b, m, 21, 9, 22, 9).flota, "si el otro también está flotando, no lo retiene nadie")
	n.erase("flota")
	# de verdad
	b.x = 21
	b.str = 0
	s.phase = "enemy"
	m.def = 90
	var ev := []
	for i in 60:
		b.acted = false
		ev = Game.act_attack(s, b, m)
		if evento(ev, "fling") != null: break
	var f = evento(ev, "fling")
	ok(f != null and f.id == "maidana" and f.cable and m.flota and m.alive and m.hp == m.maxhp, "el golpe lo despide aunque no le haga daño, y queda flotando")
	ok(Game.VACIO.has(Game.tile_at(s, m.x, m.y)), "afuera de la nave")
	ok(Game.holding(s, n) == m and Game.only_holder(s, n), "Nico lo sujeta, y nadie más")
	var tira = evento(ev, "tug")
	ok(tira != null and tira.id == "nico" and tira.by == "maidana" and tira.from == [26, 8] and n.x == tira.x and n.y == tira.y and ev.find(tira) == ev.find(f) + 1, "el tirón del cable arrastra a Nico, después de que Maidana sale")
	ok([n.x, n.y] != [26, 8] and Game.walkable(s, n.x, n.y) and not n.get("flota", false), "se mueve, y no sale de la nave: %s" % [[n.x, n.y]])
	ok(not Game.targets_from(s, b, 27, 9).has(m), "a quien flota no lo pueden golpear")
	# el que sujeta aguanta los golpes que sean
	s.phase = "player"
	n.acted = false
	ok(Game.commands_at(s, n).get("recoger") == m, "el menú ofrece recogerlo")
	ev = Game.act_haul(s, n)
	ok(evento(ev, "haul") != null and not m.get("flota", false) and absi(m.x - n.x) + absi(m.y - n.y) == 1 and n.acted and not m.acted, "vuelve al lado de Nico; el turno lo gasta quien lo trae")
	# si también lo sacan a él, se pierden los dos
	poner(s, "maidana", 29, 9)
	m["flota"] = true
	poner(s, "nico", 26, 9)
	b.x = 25
	s.phase = "enemy"
	for i in 60:
		b.acted = false
		ev = Game.act_attack(s, b, n)
		if evento(ev, "fling") != null: break
	ok(not n.alive and not m.alive and n.get("vacio", false) and m.get("vacio", false), "si a quien lo sujeta también lo sacan de la nave, se pierden los dos")
	ok(evento(ev, "die") != null and evento(ev, "die").cause == "space" and s.cuerdas.all(func(x): return not x.ids.has("nico") and not x.ids.has("maidana")), "se dice cómo")


# Cuando a uno lo sacan de la nave, su cable arrastra al otro: la mitad de lo que empuja el golpe.
func el_tiron() -> void:
	var s := _solos(8, ["maidana", "nico"])
	var corta := _bicho(s, "cortador", 9, 9)
	var roe: Dictionary = corta.duplicate()
	roe.cls = "roedor"
	var n := poner(s, "nico", 20, 9)
	var va := Game.tug_plan(s, roe, n, 27, 9)
	ok(va.x == 22 and va.y == 9 and va.por == "", "un roedor empuja cuatro: el tirón lo arrastra dos: %s" % va)
	va = Game.tug_plan(s, corta, n, 27, 9)
	ok(va.x == 23, "un cortador empuja seis: tres")
	va = Game.tug_plan(s, corta, n, 21, 14)
	ok(va.x == 20 and va.y == 12, "siempre hacia el que salió: %s" % va)
	poner(s, "nico", 26, 9)
	va = Game.tug_plan(s, corta, n, 32, 9)
	ok(va.por == "borde" and Game.walkable(s, va.x, va.y) and not Game.walkable(s, va.x + 1, va.y), "las botas lo frenan en el borde: %s" % va)
	poner(s, "maidana", 22, 9)
	poner(s, "nico", 20, 9)
	ok(Game.tug_plan(s, roe, n, 27, 9).x == 21, "si termina donde hay alguien, queda en la anterior")
	poner(s, "maidana", 21, 9)
	ok(Game.tug_plan(s, roe, n, 27, 9).x == 22, "y a quien esté en el medio le pasa por arriba")
	poner(s, "nico", 10, 11)
	va = Game.tug_plan(s, corta, n, 10, 18)
	ok(va.por == "zanja" and va.x == 10 and va.y == 11, "en la zanja no lo mueve")
	# nunca saca a los dos, ni aleja más de lo que da el cable
	var mal := 0
	for y in range(s.h):
		for x in range(s.w):
			if not Game.walkable(s, x, y): continue
			poner(s, "nico", x, y)
			for f in [[x + 5, y], [x - 5, y], [x + 2, y + 4], [x - 3, y - 3]]:
				var p := Game.tug_plan(s, corta, n, f[0], f[1])
				if not Game.walkable(s, p.x, p.y) or absi(p.x - f[0]) + absi(p.y - f[1]) > absi(x - f[0]) + absi(y - f[1]): mal += 1
	ok(mal == 0, "desde ninguna casilla lo saca también a él, ni lo aleja (%d)" % mal)


func quien_sujeta_cae() -> void:
	var s := _solos(6, ["maidana", "nico", "noemi", "dante", "robles"])
	var b := _bicho(s, "cortador", 17, 9)
	b.str = 90
	var n := poner(s, "nico", 18, 9)
	var m := poner(s, "maidana", 29, 9)
	m["flota"] = true
	s.phase = "enemy"
	for i in 40:
		if not n.alive: break
		b.acted = false
		n.hp = 1
		Game.act_attack(s, b, n)
	ok(not n.alive and m.alive and not m.get("flota", false) and Game.walkable(s, m.x, m.y), "si a quien lo sujetaba lo matan de un golpe, trepa por el cable hasta ahí")
	# quien va sin cable se pierde
	var r := poner(s, "robles", 26, 5)
	b.x = 25
	b.y = 5
	b.str = 0
	for i in 60:
		if not r.alive: break
		b.acted = false
		Game.act_attack(s, b, r)
	ok(not r.alive and r.get("vacio", false), "a quien va sin cable no lo sostiene nadie")


# Maidana contesta con la lanza que atraviesa: empuja a quien la ataca y a quien esté detrás.
func la_lanza_contesta() -> void:
	var s := _solos(23, ["maidana", "robles"])
	s.cuerdas = []
	var m := poner(s, "maidana", 12, 9)
	var r := poner(s, "robles", 14, 9)
	m.skills = []                                  # sin Tiro limpio, que pasa de largo a los suyos
	var b := _bicho(s, "roedor", 13, 9)
	b.str = 0
	var los_dos := false
	for i in 60:
		for u in [m, r, b]: u.hp = u.maxhp
		m.x = 12
		m.y = 9
		b.x = 13
		b.y = 9
		r.x = 14
		r.y = 9
		b.acted = false
		var ev := Game.act_attack(s, b, m)
		if not [r, b].all(func(o): return ev.any(func(e): return e.t == "strike" and e.from == "maidana" and e.to == o.id and e.hit)): continue
		los_dos = r.x > 14 and (not b.alive or b.x > 13) and ev.filter(func(e): return e.t == "shove").size() >= (2 if b.alive else 1)
		ok([r.x, r.y] != [b.x, b.y] or not b.alive, "y no caen en la misma casilla")
		break
	ok(los_dos, "al contestar, Maidana empuja a los dos de la línea, también al compañero: %s" % [[r.x, b.x, b.alive]])


func las_grietas() -> void:
	var s := nueva(8)
	sin_enjambre(s)
	var g: Dictionary = Game.unit_by_id(s, "greta")
	var b: Dictionary = s.breaches[0]
	for x in s.breaches:
		ok(Game.tile_at(s, x.x, x.y) == "(" and int(x.need) == 4, "cada grieta lleva cuatro soldaduras")
		var a_la_zanja := 99
		for t in Game.exit_tiles(s, "-"): a_la_zanja = mini(a_la_zanja, absi(t[0] - x.x) + absi(t[1] - x.y))
		ok(a_la_zanja >= 6, "y queda lejos de la zanja: a %d" % a_la_zanja)
		for y in s.breaches: ok(x == y or absi(x.x - y.x) + absi(x.y - y.y) >= 14, "y de las otras")
	poner(s, "greta", b.x, b.y - 1)
	Game.act_seal(s, g, b)
	g.acted = false
	ok(int(b.done) == 1 and Game.commands_at(s, g).seal == [b], "una soldadura no cierra la puerta a otra en el mismo turno")
	var cl := poner(s, "clara", b.x + 1, b.y)
	ok(Game.commands_at(s, cl).espuma.breaches == [b], "Clara lleva la espuma de sellado, y también puede en el turno en que ya se soldó")
	var carga: int = s.espuma
	Game.act_foam(s, cl, b.x, b.y)
	ok(b.open and int(b.done) == 2 and s.espuma == carga - 1, "el soplete y la espuma en el mismo turno: van dos")
	cl.acted = false
	Game.act_seal(s, g, b)
	ok(b.open and int(b.done) == 3, "con tres no alcanza")
	carga = s.espuma
	var ev := Game.act_foam(s, cl, b.x, b.y)
	ok(not b.open and Game.tile_at(s, b.x, b.y) == ")" and s.espuma == carga - 1, "una carga de espuma cuenta por una, y la cierra")
	ok(evento(ev, "seal") != null and evento(ev, "seal").closed, "se cuenta en la pantalla")
	ok(Game.walkable(s, b.x, b.y), "soldada, se puede pisar")
	# la tercera: se abre al cerrar la de arriba a la izquierda, junto a la antena
	ok(s.breaches.size() == 2 and evento(ev, "cede") == null, "al salir hay dos, y cerrar la de la derecha no abre otra")
	var c: Dictionary = s.breaches[1]
	ok(c.x < 10 and c.y < 8 and Game.tile_at(s, 25, 7) == "_" and Game.walkable(s, 25, 7), "la otra es la de arriba a la izquierda; donde irá la tercera, el casco está sano")
	poner(s, "greta", c.x, c.y - 1)
	poner(s, "nico", 25, 7)
	s.tiles[8][25] = "$"                           # y una pared de espuma al lado
	s.chicle = [{"tiles": [[25, 8]], "bajo": ["_"], "hasta": 99}]
	c.done = 3
	g.acted = false
	ev = Game.act_seal(s, g, c)
	ok(not c.open and evento(ev, "cede") != null and evento(ev, "welded") == null, "al cerrarla se abre la que faltaba: no terminó")
	ok(s.breaches.size() == 3 and Game.open_breaches(s).size() == 1 and s.tardias.is_empty(), "son tres en total, y queda una")
	var u3: Dictionary = s.breaches[2]
	ok(Game.tile_at(s, u3.x, u3.y) == "(" and int(u3.need) == 4 and absi(u3.x - int(s.antena.x)) + absi(u3.y - int(s.antena.y)) <= 5, "está cerca de la antena, y lleva cuatro como las demás")
	var n: Dictionary = Game.unit_by_id(s, "nico")
	ok([n.x, n.y] != [u3.x, u3.y] and Game.walkable(s, n.x, n.y) and evento(ev, "shove") != null, "quien estaba parado ahí queda al lado: %s" % [[n.x, n.y]])
	for x in s.breaches: ok(x == u3 or absi(x.x - u3.x) + absi(x.y - u3.y) >= 14, "también queda lejos de las otras")
	for x in s.breaches: x.open = false
	ev = []
	Game._check_result(s, ev)
	ok(evento(ev, "welded") != null and s.result == null, "con las tres cerradas todavía hay que volver")
	for u in nuestros(s): u.escaped = true
	Game._check_result(s, ev)
	ok(s.result == "victory" and s.reason == "soldado", "y adentro todos, está hecho")
	# en el otro orden, y con espuma: la tercera se abre igual, aunque quede otra sin cerrar
	s = nueva(9)
	sin_enjambre(s)
	c = s.breaches[1]
	c.done = 3
	cl = poner(s, "clara", c.x + 1, c.y)
	s.tiles[7][25] = "$"
	s.chicle = [{"tiles": [[25, 7], [26, 7]], "bajo": ["_", "_"], "hasta": 99}]
	ev = Game.act_foam(s, cl, c.x, c.y)
	ok(evento(ev, "cede") != null and Game.open_breaches(s).size() == 2, "si se empieza por ella, quedan dos")
	ok(Game.tile_at(s, 25, 7) == "(" and s.chicle.is_empty() and evento(ev, "foam_end") != null, "y si había una pared de espuma encima, se cae")
	# sin quien suelde: todos llevan espuma, y alcanza
	for sin_ellos in [["greta", "nico"], ["greta", "nico", "clara"], ["greta", "nico", "clara", "vera"]]:
		s = nueva(9, _legado([], sin_ellos.map(func(id): return {"id": id, "name": id.capitalize()})))
		sin_enjambre(s)
		ok(int(s.espuma) == 15 and Game.can_seal(s), "sin %s hay 15 cargas: 12 para las tres grietas y 3 más" % [sin_ellos])
		for u in nuestros(s): ok(Game.foam_of(s, u) >= 3, "%s lleva espuma" % u.id)
		_a_espuma(s, sin_ellos)
	# y si caen los dos afuera, también, contando lo que ya estaba hecho y la que no se abrió
	s = nueva(9)
	sin_enjambre(s)
	Game.act_seal(s, poner(s, "greta", int(s.breaches[0].x) + 1, int(s.breaches[0].y)), s.breaches[0])
	ev = []
	Game.unit_by_id(s, "greta").alive = false
	Game._check_result(s, ev)
	ok(evento(ev, "relief") != null and evento(ev, "mochilas") == null and int(s.espuma) == 6, "si cae Greta, suelda Nico")
	Game.unit_by_id(s, "nico").alive = false
	Game._check_result(s, ev)
	ok(evento(ev, "mochilas") != null and int(s.espuma) == 14, "si cae también Nico, todos echan espuma: %s" % s.espuma)
	for u in nuestros(s): ok(Game.foam_of(s, u) >= 3, "%s lleva espuma desde ahí" % u.id)
	ev = []
	s.espuma = 2
	Game._check_result(s, ev)
	ok(evento(ev, "mochilas") == null and int(s.espuma) == 2, "es una sola vez: lo que se gaste en paredes no vuelve")
	s.espuma = 14
	_a_espuma(s, ["greta y nico, afuera"])
	# y si quien suelda ya entró, los de afuera tampoco se quedan sin nada
	s = nueva(9, _legado([], [{"id": "greta", "name": "Greta"}]))
	sin_enjambre(s)
	Game.unit_by_id(s, "nico").escaped = true
	ev = []
	Game._check_result(s, ev)
	ok(evento(ev, "mochilas") != null and int(s.espuma) == 15, "con Nico adentro, espuma para todos")
	# irse antes
	s = nueva(8)
	sin_enjambre(s)
	for u in nuestros(s): u.escaped = true
	Game._check_result(s, [])
	ok(s.result == "retreat", "irse con grietas abiertas es una retirada")
	# las chapas que se juntaron en el comedor no ahorran turnos: son más espuma
	var l := _legado([])
	var sin: int = nueva(8, l).espuma
	l["suministros"] = {"chapas": 2}
	s = nueva(8, l)
	ok(s.espuma == sin + 2 and not s.flags.has("chapas"), "dos chapas, dos cargas más")
	b = s.breaches[1]
	Game.act_seal(s, poner(s, "greta", b.x - 1, b.y), b)
	ok(int(b.done) == 1, "y cada soldadura vale una")


# Se cierran las tres grietas solo con la espuma de quien no la lleva por oficio.
func _a_espuma(s: Dictionary, que: Array) -> void:
	var u = nuestros(s).filter(func(x): return x.id in ["maidana", "ibarra"])[0]
	for n in 12:
		var abiertas := Game.open_breaches(s)
		if abiertas.is_empty(): break
		var b: Dictionary = abiertas[0]
		poner(s, u.id, b.x, b.y - 2)
		u.acted = false
		ok(Game.commands_at(s, u).espuma != null and Game.commands_at(s, u).espuma.breaches.has(b), "%s puede echarla en la grieta" % u.id)
		Game.act_foam(s, u, b.x, b.y)
	ok(Game.open_breaches(s).is_empty() and s.breaches.size() == 3 and s.flags.get("soldadas", false), "sin %s se cierran las tres con espuma, y sobran %d cargas" % [que, s.espuma])


# ---------- uno solo, con el robot ----------

# El capítulo con uno solo: los demás no llegaron vivos hasta acá.
static func solo_con(semilla: int, id: String) -> Dictionary:
	var l: Dictionary = Data.ints(JSON.parse_string(FileAccess.get_file_as_string("res://tests/legado_casco.json")))
	for k in l.tripulacion.keys() + ["vera"]:          # Vera también: sin Clara, sale ella
		if k == id: continue
		l.tripulacion.erase(k)
		l.caidos.append({"id": k, "donde": "nave3", "como": "hit"})
	return nueva(semilla, l)


# Y sin enjambre, con quien sale bien entero.
func _a_solas(semilla: int, id: String = "quiroga") -> Dictionary:
	var s := solo_con(semilla, id)
	sin_enjambre(s)
	var u: Dictionary = Game.unit_by_id(s, id)
	u.merge({"maxhp": 200, "hp": 200, "def": 0, "spd": 0}, true)
	return s


func el_robot() -> void:
	# se arma solo cuando sale uno
	for s in [nueva(31), _solos(31, ["maidana"])]:
		ok(not s.has("robot") and Game.unit_by_id(s, "robot") == null, "con tripulación no hay robot, ni aunque después quede uno")
	for id in ["quiroga", "ibarra", "maidana", "greta", "noemi", "dante", "nico", "clara", "robles"]:
		var s := solo_con(32, id)
		var u = Game.unit_by_id(s, id)
		var r = Game.robot_of(s)
		ok(nuestros(s).size() == 1 and u != null and r != null and s.flags.get("solo", false) and s.cuerdas.is_empty(), "%s: sale con el robot, sin cable" % id)
		ok(r.weapon == null and Game.targets_from(s, r, r.x, r.y).is_empty() and r.mov < u.mov, "y el robot no pelea, y anda menos")
		ok(int(s.espuma) == int(s.robot.mochila) and Game.spray_of(s, u) > 0 and int(s.espuma) + int(s.robot.repuesto) >= s.breaches.size() * 4 + 4, "%s: lleva una mochila, y entre las dos alcanza para las tres grietas" % id)
		ok(Game.walkable(s, r.x, r.y) and not (r.x == u.x and r.y == u.y), "y empieza en el piso, al lado")
	# el enjambre no le hace caso, y no estorba
	var s := _a_solas(33)
	var q: Dictionary = poner(s, "quiroga", 14, 12)
	var r: Dictionary = poner(s, "robot", 14, 9)
	var b := _bicho(s, "cortador", 14, 8)
	ok(Game.targets_from(s, b, b.x, b.y).is_empty(), "el robot no es un blanco")
	var plan := AI.plan_enemy(s, b)
	ok(plan.action != null and str(plan.action.target) == "quiroga", "y el que lo tiene al lado va por la persona: %s" % [[plan.x, plan.y, plan.action]])
	ok(Game.reachable(s, b, Game.occupancy(s)).has(Game.key(14, 10)) and not Game.can_stop(Game.occupancy(s), b, 14, 9), "le pasa por encima, pero no se queda en su casilla")
	ok(Game.reachable(s, q, Game.occupancy(s)).has(Game.key(14, 8)) == false and not Game.can_stop(Game.occupancy(s), q, 14, 9), "y la persona, igual")
	# despedido: queda flotando y el robot lo trae
	s = _a_solas(34)
	q = poner(s, "quiroga", 25, 9)
	r = poner(s, "robot", 20, 9)
	b = _bicho(s, "cortador", 24, 9)
	s.phase = "enemy"
	var ev := _pega(s, b, q)
	var e = evento(ev, "fling")
	ok(e != null and e.cable and e.get("robot", false) and q.alive and q.get("flota", false) and Game.holder_of(s, q) == null and Game.adrift(s) == q, "un golpe lo saca de la nave y queda a la deriva")
	ok(evento(ev, "tug") == null and [r.x, r.y] == [20, 9], "sin cable, no arrastra a nadie")
	ok(Game.drift_left(s, q) == 2, "y quedan dos turnos: %d" % Game.drift_left(s, q))
	s.turn += 1
	Game.start_phase(s, "player")
	ok(Game.drift_left(s, q) == 2 and q.acted and not r.acted, "al empezar el turno, los dos, y mueve el robot")
	var c := Game.commands_at(s, r)
	ok(c.recoger == null or absi(q.x - r.x) + absi(q.y - r.y) <= 6, "desde seis casillas: está a %d" % (absi(q.x - r.x) + absi(q.y - r.y)))
	poner(s, "robot", q.x - 7, q.y)
	ok(Game.commands_at(s, r).recoger == null, "a siete no llega")
	poner(s, "robot", q.x - 6, q.y)
	ok(Game.commands_at(s, r).recoger == q and not Game.commands_at(s, r).escape and int(Game.commands_at(s, r).get("recarga", 0)) == 0, "a seis, sí")
	ev = Game.act_haul(s, r)
	e = evento(ev, "haul")
	ok(e != null and e.by == "robot" and absi(q.x - r.x) + absi(q.y - r.y) == 1 and not q.has("flota") and not q.has("deriva") and Game.adrift(s) == null, "lo deja a su lado")
	ok(r.acted and not q.acted, "el robot gasta su turno, y a la persona le queda el suyo")
	ok(evento(ev, "xp") == null, "y el robot no junta experiencia")
	# dos turnos sin llegar, y se pierde
	s = _a_solas(35)
	q = poner(s, "quiroga", 25, 9)
	r = poner(s, "robot", 3, 9)
	ok(Game.robot_risk(s, q, 25, 9) == 99 and Game.robot_risk(s, q, 14, 12) == 0, "de lejos no llega; en la zanja no hace falta")
	b = _bicho(s, "cortador", 24, 9)
	s.phase = "enemy"
	_pega(s, b, q)
	b.alive = false
	s.turn += 1
	Game.start_phase(s, "player")
	ev = Game.end_phase(s)
	ok(q.alive and s.result == null, "al terminar el primer turno sigue ahí")
	while s.phase != "player" and s.result == null: ev = Game.end_phase(s)
	for u in s.units: if u.team == "enemy": u.alive = false
	ok(Game.drift_left(s, q) == 1, "el segundo es el último")
	ev = Game.end_phase(s)
	ok(not q.alive and evento(ev, "die") != null and evento(ev, "die").cause == "space" and s.result == "defeat", "al terminar el segundo se pierde, y con él la partida: %s" % s.result)
	# en su propio turno, por un contragolpe
	for movio in [false, true]:
		s = _a_solas(36)
		q = poner(s, "quiroga", 25, 9)
		r = poner(s, "robot", 21, 9)
		r.acted = movio
		q["flota"] = false
		b = _bicho(s, "cortador", 24, 9)
		q.str = 0
		for i in 60:
			if q.get("flota", false): break
			poner(s, "quiroga", 25, 9)
			b.x = 24
			b.y = 9
			b.hp = 200
			q.hp = 200
			q.acted = false
			Game.act_attack(s, q, b)
		ok(q.get("flota", false) and Game.drift_left(s, q) == 2, "de un contragolpe también, y son dos turnos %s: %d" % ["después de este" if movio else "contando este", Game.drift_left(s, q)])
	# la espuma
	s = _a_solas(37)
	q = poner(s, "quiroga", 14, 12)
	r = poner(s, "robot", 13, 12)
	ok(int(Game.commands_at(s, q).recarga) == 0, "con la mochila llena no hay nada que recargar")
	s.espuma = 0
	ok(int(Game.commands_at(s, q).recarga) == 6 and int(Game.commands_at(s, q, 15, 12).recarga) == 0, "vacía, seis cargas, desde al lado")
	ev = Game.act_refill(s, q)
	ok(evento(ev, "refill").n == 6 and s.espuma == 6 and s.robot.repuesto == 6 and q.acted, "se llena, y gasta el turno")
	s.espuma = 2
	ok(int(Game.commands_at(s, q).recarga) == 4, "a medio llenar, lo que falta")
	s.robot.repuesto = 1
	ok(int(Game.commands_at(s, q).recarga) == 1, "y lo que quede en el robot")
	s.robot.repuesto = 0
	ok(int(Game.commands_at(s, q).recarga) == 0 and Game.act_refill(s, q).is_empty(), "cuando no queda nada, nada")
	# los tres agujeros, con lo que hay entre las dos mochilas
	s = _a_solas(38, "maidana")
	var m: Dictionary = Game.unit_by_id(s, "maidana")
	for n in 20:
		var abiertas := Game.open_breaches(s)
		if abiertas.is_empty(): break
		m.acted = false
		if int(s.espuma) == 0:
			poner(s, "maidana", 14, 12)
			poner(s, "robot", 13, 12)
			ok(not Game.act_refill(s, m).is_empty(), "se recarga")
			continue
		poner(s, "maidana", abiertas[0].x, abiertas[0].y - 2)
		Game.act_foam(s, m, abiertas[0].x, abiertas[0].y)
	ok(Game.open_breaches(s).is_empty() and s.breaches.size() == 3 and s.espuma + s.robot.repuesto >= 4, "se cierran las tres, y sobran %d cargas" % (s.espuma + s.robot.repuesto))
	# entra la persona y se termina: al robot nadie lo espera
	poner(s, "maidana", Game.exit_tiles(s, "á")[0][0], Game.exit_tiles(s, "á")[0][1])
	m.acted = false
	Game.act_escape(s, m)
	ok(s.result == "victory", "con la persona adentro se termina: %s" % s.result)
	ok(not Game.legado(s).tripulacion.has("robot") and not str(Game.legado(s)).contains("\"robot\""), "y el robot no sigue en el capítulo siguiente")
	# y si muere la persona, el robot no sostiene la partida
	s = _a_solas(39)
	Game._kill(s, Game.unit_by_id(s, "quiroga"), [], "hit")
	ok(s.result == "defeat", "sin la persona, se pierde")
	# a quien flota no lo pueden golpear: lo esperan en el borde
	s = _a_solas(40)
	q = poner(s, "quiroga", 25, 9)
	poner(s, "robot", 20, 9)
	b = _bicho(s, "cortador", 24, 9)
	s.phase = "enemy"
	_pega(s, b, q)
	b.x = 10
	b.y = 9
	b.acted = false
	plan = AI.plan_enemy(s, b)
	ok(plan.action == null and absi(plan.x - q.x) + absi(plan.y - q.y) < absi(10 - q.x) + absi(9 - q.y), "y el enjambre lo espera en el borde")
	# también con parejas: a quien recogen le queda su turno
	s = _solos(41, ["maidana", "nico"])
	poner(s, "maidana", 22, 9)
	var n := poner(s, "nico", 25, 9)
	b = _bicho(s, "cortador", 24, 9)
	s.phase = "enemy"
	_pega(s, b, n)
	b.alive = false
	if n.get("flota", false):
		s.turn += 1
		Game.start_phase(s, "player")
		Game.act_haul(s, Game.unit_by_id(s, "maidana"))
		ok(not n.acted, "a quien recoge su pareja le queda el turno")
	else: ok(false, "Nico tenía que quedar flotando")


# Vienen de a decenas, por todos lados, y buscan ponerse del lado de adentro para sacar a la
# tripulación por el borde.
func los_rodean() -> void:
	var s := nueva(21)
	var hay: int = enjambre(s).size()
	ok(hay == 35 and enjambre(s).filter(func(e): return e.cls == "perforador").size() >= 10, "de entrada hay %d, y diez o más son perforadores" % hay)
	ok(enjambre(s).all(func(e): return e.ai == "hunt" and e.leash == null), "y todos salen a cazar")
	var lados := {}
	for e in enjambre(s): lados["%d,%d" % [1 if e.x > 14 else 0, 1 if e.y > 11 else 0]] = lados.get("%d,%d" % [1 if e.x > 14 else 0, 1 if e.y > 11 else 0], 0) + 1
	ok(lados.size() == 4 and lados.values().all(func(k): return k >= 2), "en las cuatro partes del casco: %s" % lados)
	s = _solos(22, ["maidana"])
	var m := poner(s, "maidana", 25, 9)
	var b := _bicho(s, "cortador", 26, 6)
	var plan := AI.plan_enemy(s, b)
	ok(plan.action != null and Game.push_plan(s, b, m, plan.x, plan.y, m.x, m.y).que == "fuera", "pudiendo pegarle de cualquier lado, elige uno que lo saca de la nave: %s" % [[plan.x, plan.y]])
	b.x = 14
	b.y = 6
	poner(s, "maidana", 14, 9)
	plan = AI.plan_enemy(s, b)
	ok(plan.action != null, "y si no llega a sacarlo, igual lo golpea")
	var va := Game.push_plan(s, b, m, plan.x, plan.y, m.x, m.y)
	ok(va.que == "fuera" or Game.void_near(s, va.x, va.y) <= Game.void_near(s, m.x, m.y), "y lo arrima al borde")
	# pegado a alguien le pega siempre, aunque no gane nada
	for cls in ["cortador", "roedor", "mosquito", "perforador"]:
		s = _solos(23, ["maidana", "nico"])
		poner(s, "nico", 13, 12)
		m = poner(s, "maidana", 12, 12)
		b = _bicho(s, cls, 11, 12)
		b.str = 0
		m.def = 90
		ok(AI.plan_enemy(s, b).action != null, "%s: a quien tiene al lado le pega, aunque esté en la zanja y no lo lastime" % cls)
	# todos se le vienen encima
	s = nueva(24)
	var cerca := func() -> float:
		var n := 0.0
		for e in enjambre(s): n += nuestros(s).reduce(func(x, u): return mini(x, absi(u.x - e.x) + absi(u.y - e.y)), 99)
		return n / enjambre(s).size()
	var antes: float = cerca.call()
	enemigos(s)
	ok(cerca.call() < antes, "en un turno todos se acercan: de %.1f casillas a %.1f" % [antes, cerca.call()])
	# por cada uno que cae sube otro, lejos y todos juntos
	for k in 3: enjambre(s)[0].alive = false
	var ev := []
	Game._suben_al_casco(s, ev)
	ok(ev.filter(func(e): return e.t == "spawn").size() == hay - (enjambre(s).size() - ev.size()) and enjambre(s).size() == hay, "siempre son los mismos: %d" % enjambre(s).size())
	ok(ev.all(func(e): return nuestros(s).all(func(u): return absi(u.x - e.x) + absi(u.y - e.y) >= 8)), "y suben por la otra punta")
	var otro := []
	Game._suben_al_casco(s, otro)
	ok(otro.is_empty(), "sin bajas no sube nadie")
	ok(nueva(5, _legado([], [], ["nave1", "nave2"])).olas.max == hay + 2, "cada sala perdida suma uno")


# A quienes llegan pocos los espera menos enjambre.
func con_pocos() -> void:
	var hay := func(caidos: Array) -> int: return enjambre(nueva(5, _legado([], caidos.map(func(id): return {"id": id, "name": id})))).size()
	var todos: int = hay.call([])
	var seis: int = hay.call(["nico", "maidana", "greta"])
	var dos: int = hay.call(["nico", "clara", "greta", "dante", "robles", "noemi", "maidana"])
	ok(todos == 35 and seis < todos and dos < seis and dos > 0, "con todos, %d; con seis, %d; con dos, %d" % [todos, seis, dos])


# No hay cuenta de turnos: pase lo que pase con el reloj, quien está afuera sigue afuera.
func sin_reloj() -> void:
	var s := nueva(9)
	for u in nuestros(s): if u.id != "robles": u.escaped = true
	for t in [32, 33, 60, 200]:
		sin_enjambre(s)
		s.turn = t
		s.phase = "enemy"
		var ev := Game.end_phase(s)
		ok(s.result == null and Game.unit_by_id(s, "robles").alive and s.turn == t + 1, "turno %d: sigue" % t)
		ok(evento(ev, "die") == null, "y nadie muere por la hora")
	var c: Dictionary = Data.chapter(CAPITULO)
	ok(not c.has("tide") and not c.script.has("cerca") and not c.script.has("ultimo"), "ni quedan los avisos de que se acaba el tiempo")


# Suben de nivel, y pegan más que los de la garganta.
func mas_fuertes() -> void:
	var s := nueva(10)
	var tun: Dictionary = Game.create_game(Data.chapter("chapter_nave3"), 1, null)
	for cls in ["cortador"]:
		var a: Dictionary = s.units.filter(func(u): return u.cls == cls)[0]
		var otros: Array = tun.units.filter(func(u): return u.cls == cls)
		ok(int(a.lvl) == 6, "el %s llega en nivel 6" % cls)
		if not otros.is_empty(): ok(a.maxhp >= otros[0].maxhp and a.str >= otros[0].str and a.lvl > otros[0].lvl, "y es más fuerte que el del capítulo anterior")
	for t in [1, 20, 90]:
		s.turn = t
		var ev := []
		sin_enjambre(s)
		Game._suben_al_casco(s, ev)
		ok(ev.size() > 0 and int(s.units[-1].lvl) == 6, "los que suben en el turno %d vienen con el mismo nivel" % t)


static func _legado(pruebas_de: Array, caidos: Array = [], salas: Array = []) -> Dictionary:
	var l: Dictionary = Data.ints(JSON.parse_string(FileAccess.get_file_as_string("res://tests/legado_casco.json")))
	l["pruebas"] = pruebas_de
	l["intruso"] = "ibarra"
	l["caidos"] = caidos
	l["salas"] = salas
	for c in caidos: l.tripulacion.erase(c.id)
	return l


func la_discusion() -> void:
	var c := Data.chapter(CAPITULO)
	var lealtades := func(s: Dictionary) -> Dictionary:
		var out := {}
		for u in s.units: if u.team == "player": out[u.id] = Game.loyalty(s, u)
		return out
	# confesar le suma a Maidana; negar le resta, y más si lo desmienten
	var s := nueva(11, _legado(["radio", "cartas", "manifiesto", "orden"]))
	ok(s.contra == "ibarra" and s.pruebas.size() == 4, "Ibarra trae los cuatro registros")
	var antes: Dictionary = lealtades.call(s)
	Game.decidir(s, c, "radio", "confiesa")
	var luego: Dictionary = lealtades.call(s)
	ok(luego.maidana >= antes.maidana and s.cambio_de == "radio" and int(s.cambio.get("maidana", 1)) == 1, "si el capitán confiesa, Maidana confía más")
	ok(luego.greta <= antes.greta, "Greta no: a ella le importa salir viva")
	s = nueva(11, _legado(["radio"]))
	antes = lealtades.call(s)
	ok(Game.caught(s, "radio") and not Game.caught(s, "planeta"), "el registro que leyó lo desmiente en eso, y en lo demás no")
	Game.decidir(s, c, "radio", "niega")
	luego = lealtades.call(s)
	ok(luego.maidana < antes.maidana and luego.clara < antes.clara, "si niega y lo desmienten, le cuesta con Maidana y con Clara")
	s = nueva(11, _legado([]))
	antes = lealtades.call(s)
	Game.decidir(s, c, "radio", "niega")
	luego = lealtades.call(s)
	ok(luego.clara == antes.clara, "sin el registro, con Clara no le cuesta")
	Game.decidir(s, c, "planeta", "mision")
	ok(int(s.cambio.get("maidana", 0)) > 0, "decir que la misión tiene un fin le suma con Maidana")
	# un capitán que hizo todo bien tiene a la mayoría
	s = nueva(11, _legado(["radio", "cartas", "manifiesto", "orden"]))
	for u in s.units: if u.team == "player" and u.id != "quiroga": Game._sumar_lealtad(s, {u.id: 2}, "de antes")
	for par in [["radio", "confiesa"], ["carga", "confiesa"], ["planeta", "mision"], ["antena", "juntos"]]: Game.decidir(s, c, par[0], par[1])
	var l := Game.sides(s)
	ok(l.capitan.size() > l.contra.size() * 2, "con todo bien hecho, la mayoría está con el capitán: %s" % l)
	for par in [["radio", "niega"], ["carga", "calla"], ["planeta", "seguir"], ["antena", "no"]]: Game.decidir(s, c, par[0], par[1])
	ok(Game.sides(s).capitan.has("maidana"), "y Maidana sigue con él aunque conteste mal")


func los_cuerpos() -> void:
	var limpio := nueva(12, _legado([]))
	ok(limpio.cuerpos.is_empty(), "sin muertos afuera no hay cuerpos")
	var s := nueva(12, _legado([], [{"id": "nico", "name": "Nico", "vacio": true}]))
	ok(s.cuerpos.size() == 1 and s.cuerpos[0].id == "nico", "a quien se lo llevó la racha se lo ve a lo lejos")
	var baja := 0
	for u in s.units:
		if u.team != "player" or u.id in ["quiroga", "nico"]: continue
		var a = Game.unit_by_id(limpio, u.id)
		if a != null and Game.loyalty(s, u) != null and Game.loyalty(s, u) < Game.loyalty(limpio, a): baja += 1
	ok(baja >= 5, "y verlo le baja la lealtad a los demás: %d" % baja)
	s = nueva(12, _legado([], [{"id": "nico", "name": "Nico"}]))
	ok(s.cuerpos.is_empty(), "quien murió adentro no está ahí")
	s = nueva(12, _legado([], [{"id": "nico", "name": "Nico", "vacio": true, "como": "sala"}, {"id": "ibarra", "name": "Ibarra", "ejecutado": true}, {"id": "dante", "name": "Dante", "vacio": true}]))
	ok(s.cuerpos.map(func(x): return x.como) == ["sala", "lanzado", "racha"], "también quien quedó en la sala de agricultura y quien fue lanzado, y se sabe cómo")
	# y así llegan desde los capítulos anteriores
	var h: Dictionary = Game.create_game(Data.chapter("chapter_cosecha"), 3, null)
	var u = h.units.filter(func(x): return x.team == "player")[0]
	Game._kill(h, u, [], "room")
	var cae: Array = Game.legado(h).caidos
	ok(cae.any(func(x): return x.id == u.id and x.vacio and x.como == "sala"), "quien queda del otro lado de la compuerta de la sala de agricultura se fue al vacío")


func la_antena() -> void:
	var c := Data.chapter(CAPITULO)
	for modo in ["juntos", "suelta", "no", "harto"]:
		var s := nueva(13)
		sin_enjambre(s)
		var q := poner(s, "quiroga", 24, 4)
		var i := poner(s, "ibarra", 24, 3)
		var m := poner(s, "maidana", 25, 4)
		ok(not Game.antenna_open(s, i), "antes de decidirlo nadie va a la antena")
		Game.decidir(s, c, "antena", modo)
		ok(Game.antenna_open(s, i) and Game.antenna_open(s, q) == (modo == "juntos") and not Game.antenna_open(s, m), "%s: quién puede" % modo)
		ok(Game.tied(s) == (modo == "juntos") and s.flags.get("solto", false) == (modo != "juntos"), "%s: el cable" % modo)
		# diga lo que diga el capitán, Ibarra no entra sin haberla visto
		poner(s, "ibarra", 14, 21)
		var c1 := Game.commands_at(s, i)
		ok(not c1.escape and c1.debe, "%s: Ibarra no entra todavía" % modo)
		s.turn = 90
		ok(not Game.commands_at(s, i).escape, "%s: por tarde que sea" % modo)
		s.turn = 1
		poner(s, "ibarra", 24, 3)
		if modo == "juntos":
			ok(Game.commands_at(s, i).get("antena", false), "el menú ofrece revisarla")
			var ev := Game.act_antenna(s, i)
			ok(evento(ev, "antenna") != null and s.antena.por == "ibarra" and not Game.antenna_open(s, q), "se revisa una sola vez")
			i.acted = false
			poner(s, "ibarra", 14, 21)
			ok(Game.commands_at(s, i).escape, "y ya puede entrar")
	# si desconfía mucho y al capitán no le queda prestigio, no espera la respuesta
	var harto := func(lealtad: int, caidos: int, salas: int) -> bool:
		var l := _legado([], [["maidana", "Maidana"], ["dante", "Dante"]].slice(0, caidos).map(func(p): return {"id": p[0], "name": p[1]}))
		l.lealtad["ibarra"] = lealtad
		l["prestigio"] = -salas
		return Game.fed_up(nueva(13, l))
	ok(not harto.call(-4, 0, 0) and not harto.call(-4, 1, 0), "con un capitán respetado, por mucho que desconfíe, pregunta")
	ok(harto.call(-4, 2, 0) and harto.call(-4, 0, 1), "con dos muertos o una sala perdida, se suelta sin preguntar")
	ok(not harto.call(1, 2, 1), "y si confía en él, pregunta igual")
	# si cae Ibarra, otro toma la palabra, sin cable
	var s := nueva(13)
	Game.unit_by_id(s, "ibarra").alive = false
	Game._check_result(s, [])
	ok(s.contra == "clara" and not Game.tied(s), "si cae Ibarra, le discute Clara, que no está atada al capitán")


func el_guion() -> void:
	var cap: Dictionary = Data.chapter(CAPITULO)
	for e in ["intro", "mochilas", "charla1", "charla2", "charla3", "antena", "final", "retirada"]:
		ok(cap.script.has(e) and cap.script[e].size() > 0, "el guion tiene la escena " + e)
	var prohibidas := ["acá", "vos", "ustedes", "tenés", "podés", "querés", "sabés", "mirá", "andá", "vení", "hacé", "decí", "che", "allá", "sos", "tenéis"]
	var textos := []
	for nombre in cap.script:
		for l in cap.script[nombre]:
			if l.has("text"): textos.append(str(l.text))
			for o in l.get("opciones", []): textos.append(str(o.text) + " " + str(o.name))
			if l.has("titulo"): textos.append(str(l.titulo) + " " + str(l.get("nota", "")))
			for id in (l.who if l.get("who") is Array else ([l.who] if l.has("who") else [])):
				ok(Data.ELENCO.has(str(id)) or str(id).begins_with("@"), "quien habla está en el elenco: " + str(id))
	ok(textos.size() > 120, "hay guion: %d textos" % textos.size())
	var limpio := RegEx.new()
	limpio.compile("[^a-záéíóúüñ]+")
	for t in textos:
		var palabras: Array = limpio.sub(t.to_lower(), " ", true).split(" ", false)
		for p in prohibidas: ok(not palabras.has(p), "«%s» no va en español neutro: %s" % [p, t])
		ok(not t.to_lower().contains("cimbel") and not t.contains("Candelaria"), "ni el título ni la nave se nombran: " + t)


func lo_que_queda() -> void:
	var s := nueva(14)
	sin_enjambre(s)
	Game.decidir(s, Data.chapter(CAPITULO), "radio", "confiesa")
	for b in s.breaches: b.open = false
	for u in nuestros(s): u.escaped = true
	Game._check_result(s, [])
	var l: Dictionary = Game.legado(s)
	ok(str(l).contains("confiesa"), "lo que contestó pasa al capítulo que viene")


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var ver := ""
	var legado = null
	var solitario := ""
	var cuales := range(0, 9)
	for a in args:
		if a.begins_with("ver="): ver = a.substr(4)
		elif a.begins_with("parte="):
			parte = int(a.substr(6).split("/")[0])
			partes = int(a.substr(6).split("/")[1])
		elif a.begins_with("olas="): Data.chapter(CAPITULO).waves.merge(JSON.parse_string(a.substr(5)), true)
		elif a.begins_with("golpe="): Data.chapter(CAPITULO).push.merge(JSON.parse_string(a.substr(6)), true)
		elif a.begins_with("cable="): Data.chapter(CAPITULO).cable["largo"] = int(a.substr(6))
		elif a.begins_with("solo="): cuales = Array(a.substr(5).split(",")).map(func(x): return int(x))
		elif a.begins_with("quita="):
			var c := Data.chapter(CAPITULO)
			var van := [0]
			c.units = c.units.filter(func(u):
				if u.team != "enemy": return true
				van[0] += 1
				return fmod(van[0] * 0.6180339, 1.0) >= float(a.substr(6)))
		elif a.begins_with("uno="): solitario = a.substr(4)
		elif a.begins_with("legado="): legado = Data.ints(JSON.parse_string(FileAccess.get_file_as_string(a.substr(7))))
	if args.size() > 1 and args[0] == "medir":
		var n := int(args[1])
		if solitario != "": medir(n, ver, solo_con(1, solitario).legado, "%s, a solas" % solitario)
		elif legado != null: medir(n, ver, legado, "con el legado")
		else:
			if cuales.has(0): medir(n, ver, null, "sin partida anterior")
			for i in range(1, 9):
				if not cuales.has(i): continue
				var ruta := "/tmp/claude-0/s/175550425000/scratchpad/casco/legado_%d.json" % i
				if FileAccess.file_exists(ruta): medir(n, ver, Data.ints(JSON.parse_string(FileAccess.get_file_as_string(ruta))), "legado %d" % i)
		quit(0)
		return
	_nadie_en_los_muros()
	el_cable()
	el_empujon()
	el_tiron()
	quien_sujeta_cae()
	las_grietas()
	la_lanza_contesta()
	los_rodean()
	con_pocos()
	el_robot()
	sin_reloj()
	mas_fuertes()
	la_discusion()
	los_cuerpos()
	la_antena()
	el_guion()
	lo_que_queda()
	print("casco: %d comprobaciones, %d fallas" % [pruebas, fallas])
	quit(1 if fallas > 0 else 0)
