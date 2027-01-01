extends SceneTree
# La garganta (campaña de la nave, capítulo 4). Comprueba las reglas propias del capítulo:
# quién va en el carro, cómo se maneja, el perforador que raja el casco a su paso, las
# grietas y la espuma, el paso del túnel a la sala, los refuerzos (y que nadie dormido
# aparezca si no lo despertó alguien), la embestida, las columnas, la garganta a la vista,
# la puerta de la bodega y los mosquitos. Después lo juega con un jugador automático
# sencillo, para medir cuánto cuesta.
#
#   godot --headless --path godot --script res://tests/tunel.gd -- [partidas] [ver=texto] [caso=texto] [parte=0/3]
#     [con=acoso.n:2,spawn.max:10] [suben=greta,noemi]
#
# Con 0 partidas solo comprueba las reglas. «ver=entera» dibuja, turno por turno, la primera
# partida de los casos que llevan esa palabra en el nombre. «parte=0/3», «1/3» y «2/3»
# reparten los casos para medirlos a la vez; «caso=Clara» mide solo los que llevan ese texto.

const Data = preload("res://src/data/data.gd")
const Game = preload("res://src/core/game.gd")
const AI = preload("res://src/core/ai.gd")
const Explica = preload("res://src/ui/explica.gd")

const CAPITULO := "chapter_tunel"
const TOPE := 40

var fallas := 0
var pruebas := 0
var parte := 0
var partes := 1
var casos_vistos := 0
static var cambios := []
static var suben_al_carro = null                 # quiénes van, en lugar de los de siempre (suben=greta,noemi)
var caso := ""                                   # solo los casos que lleven esta palabra


func ok(cond: bool, que: String) -> void:
	pruebas += 1
	if not cond:
		fallas += 1
		print("  FALLA: " + que)


static func nueva(semilla: int = 1, legado = null, suben = null) -> Dictionary:
	var s: Dictionary = Game.create_game(Data.chapter(CAPITULO), semilla, legado)
	Game.decidir(s, Data.chapter(CAPITULO), "racion", "media")
	Game.decidir(s, Data.chapter(CAPITULO), "carro", suben if suben != null else Game.default_riders(s))
	return s


static func enjambre(s: Dictionary) -> Array:
	return s.units.filter(func(u): return u.team == "enemy" and Game.on_map(u) and not u.has("coraza"))


static func nuestros(s: Dictionary) -> Array:
	return s.units.filter(func(u): return u.team == "player" and Game.on_map(u))


static func poner(s: Dictionary, id: String, x: int, y: int) -> Dictionary:
	var u: Dictionary = Game.unit_by_id(s, id)
	u.x = x
	u.y = y
	return u


static func sin_enjambre(s: Dictionary) -> void:
	for e in enjambre(s): e.alive = false


static func evento(ev: Array, t: String) -> Variant:
	for e in ev:
		if e.t == t: return e
	return null


static func _aplicar(s: Dictionary, u: Dictionary, p: Dictionary) -> Array:
	Game.move_unit(s, u, p.x, p.y)
	if p.action != null and p.action.type == "attack":
		return Game.act_attack(s, u, Game.unit_by_id(s, p.action.target))
	return Game.act_wait(s, u)


# Termina el turno: el perforador, el enjambre y lo que entra.
static func enemigos(s: Dictionary) -> Array:
	var ev: Array = Game.end_phase(s)
	if s.result != null or s.phase != "enemy": return ev
	for e in AI.ai_order(s, "enemy"):
		if not Game.on_map(e) or s.result != null: continue
		ev.append_array(_aplicar(s, e, AI.plan_enemy(s, e)))
	if s.result == null: ev.append_array(Game.end_phase(s))
	return ev


# Pasa el turno entero sin que nadie se mueva.
static func pasar(s: Dictionary) -> Array:
	var ev: Array = Game.end_phase(s)
	if s.result == null and s.phase == "enemy": ev.append_array(Game.end_phase(s))
	return ev


# Lleva la partida a la sala de un salto, con el carro en la meta.
static func a_la_sala(s: Dictionary) -> Array:
	sin_enjambre(s)
	var dx: int = int(s.carro.meta) - 2 - int(s.carro.x)
	for u in nuestros(s): u.x += dx
	s.carro.x += dx
	s.presa.x = s.w
	Game._poner_presa(s)
	for y in range(s.h):
		for x in range(s.w):
			if s.tiles[y][x] == "%": s.tiles[y][x] = "~"
	s.carro.movio = true
	return Game.end_phase(s)


static func legado_con(caidos: Array, despiertan: int = 2, pierde = null) -> Dictionary:
	var s1: Dictionary = Game.create_game(Data.chapter("chapter_nave1"), 3)
	for id in caidos: if Game.unit_by_id(s1, id) != null: Game._kill(s1, Game.unit_by_id(s1, id), [], "combat")
	s1.result = "retreat" if pierde == "nave1" else "victory"
	var c2: Dictionary = Data.chapter("chapter_nave2")
	var s2: Dictionary = Game.create_game(c2, 3, Game.legado(s1))
	Game.decidir(s2, c2, "capsulas", despiertan)
	for u in s2.units: if u.team == "enemy": u.alive = false
	if pierde == "nave2":
		s2.result = "retreat"
	else:
		Game._despertar(s2, [])
		s2.result = "victory"
	for id in caidos:
		var u = Game.unit_by_id(s2, id)
		if u != null and u.alive: Game._kill(s2, u, [], "combat")
	s2.result = "victory" if pierde != "nave2" else "retreat"
	var s3: Dictionary = Game.create_game(Data.chapter("chapter_cosecha"), 3, Game.legado(s2))
	s3.result = "victory"
	return Game.legado(s3)


# El mismo legado, con Nico como suele llegar: ya subió de nivel y su primera elección fue el oficio.
static func con_oficio(l: Dictionary) -> Dictionary:
	l.tripulacion.nico.skills = ["oficio"]
	return l


# ---------- el jugador automático ----------

static func _paradas(s: Dictionary, u: Dictionary) -> Array:
	var occ := Game.occupancy(s)
	var out := []
	for n in Game.reachable(s, u, occ).values():
		if Game.can_stop(occ, u, n.x, n.y): out.append(n)
	return out


static func _riesgo(s: Dictionary, threat: Array, u: Dictionary, x: int, y: int, carril: Dictionary = {}) -> float:
	var a := AI.threat_at(s, threat, u, x, y)
	var herida := 1.0 - float(u.hp) / float(u.maxhp)
	return a * (0.3 + herida * 0.8) + (15.0 if a >= u.hp else 0.0) + (25.0 if carril.has(Game.key(x, y)) else 0.0)


static func _mejor_ataque(s: Dictionary, u: Dictionary, threat: Array, carril: Dictionary) -> Variant:
	var mejor = null
	for n in _paradas(s, u):
		var riesgo := _riesgo(s, threat, u, n.x, n.y, carril)
		for t in Game.targets_from(s, u, n.x, n.y):
			var f := Game.forecast(s, u, t, n.x, n.y)
			if f.out == null: continue
			var sc: float = Game.expected_damage(f.out)
			if t.has("coraza"): sc = sc * 2.0 + 10.0
			if f.out.dmg * f.out.times >= t.hp: sc += 6.0 * f.out.hit / 100.0
			for g in f.get("also", []):
				var e: float = Game.expected_damage(g.st)
				if g.u.team == "enemy": sc += e
				else: sc -= e * 4.0 + 3.0
			sc -= Game.expected_damage(f.back) * 0.6 + riesgo
			if f.back != null and f.back.dmg * f.back.times >= u.hp: sc -= 30.0
			if mejor == null or sc > mejor.sc: mejor = {"sc": sc, "n": n, "t": t}
	return mejor


static func _pegar(s: Dictionary, u: Dictionary, threat: Array, carril: Dictionary = {}, minimo: float = 0.0) -> bool:
	var a = _mejor_ataque(s, u, threat, carril)
	if a == null or a.sc <= minimo: return false
	Game.move_unit(s, u, a.n.x, a.n.y)
	Game.act_attack(s, u, a.t)
	return true


static func _curar(s: Dictionary, u: Dictionary, threat: Array, carril: Dictionary = {}) -> bool:
	if Game.heal_of(u) <= 0: return false
	var mejor = null
	for n in _paradas(s, u):
		for o in Game.commands_at(s, u, n.x, n.y).heal:
			var falta: int = mini(Game.heal_of(u), int(o.maxhp) - int(o.hp))
			if falta < 6: continue
			var sc: float = float(falta) - _riesgo(s, threat, u, n.x, n.y, carril)
			if mejor == null or sc > mejor.sc: mejor = {"sc": sc, "n": n, "o": o}
	if mejor == null: return false
	Game.move_unit(s, u, mejor.n.x, mejor.n.y)
	Game.act_heal(s, u, mejor.o)
	return true


static func _acercar(s: Dictionary, u: Dictionary, metas: Array, threat: Array, cuidado: float = 0.5, carril: Dictionary = {}) -> int:
	if metas.is_empty(): return 99
	var field := Game.distance_field(s, metas)
	var mejor = null
	for n in _paradas(s, u):
		var d: int = field.get(Game.key(n.x, n.y), 99)
		var sc: float = -float(d) - _riesgo(s, threat, u, n.x, n.y, carril) * cuidado - n.cost * 0.01
		if mejor == null or sc > mejor.sc: mejor = {"sc": sc, "n": n, "d": d}
	if mejor == null: return 99
	Game.move_unit(s, u, mejor.n.x, mejor.n.y)
	return mejor.d


# Sella la primera grieta que tenga a mano sin salir de donde pueda llegar.
static func _sellar(s: Dictionary, u: Dictionary, threat: Array, carril: Dictionary = {}) -> bool:
	if not Game.class_of(u).get("seals", false): return false
	var mejor = null
	for n in _paradas(s, u):
		for b in Game.commands_at(s, u, n.x, n.y).seal:
			var sc: float = -_riesgo(s, threat, u, n.x, n.y, carril) - n.cost * 0.05
			if mejor == null or sc > mejor.sc: mejor = {"sc": sc, "n": n, "b": b}
	if mejor == null: return false
	Game.move_unit(s, u, mejor.n.x, mejor.n.y)
	Game.act_seal(s, u, mejor.b)
	return true


static func _quien_sella(s: Dictionary) -> Variant:
	for u in nuestros(s):
		if Game.class_of(u).get("seals", false): return u
	return null


static func _quien_rocia(s: Dictionary) -> Variant:
	for u in nuestros(s):
		if Game.spray_of(s, u) > 0: return u
	return null


# Cuántas grietas quedan a tiro del soplete con el carro en (x, y).
static func _grietas_a_tiro(s: Dictionary, x: int, y: int) -> int:
	var n := 0
	for b in s.breaches:
		if not b.open: continue
		var cerca := false
		for j in range(2):
			for i in range(3):
				if absi(int(b.x) - x - i) + absi(int(b.y) - y - j) <= int(s.carro.alcance): cerca = true
		if cerca: n += 1
	return n


# Lo que vale manejar así, mirando dos turnos más adelante.
static func _vale(s: Dictionary, o: Dictionary, hondo: int) -> float:
	var sc: float = float(int(o.x) - int(s.carro.x)) + o.arrolla.size() * 0.8
	if not o.choque.is_empty() and str(o.choque[0]) != "presa": sc -= 3.5
	if hondo == 0 or o.llega: return sc + (3.0 if o.llega else 0.0)
	var antes := {"x": int(s.carro.x), "y": int(s.carro.y), "vel": int(s.carro.vel), "movio": s.carro.movio}
	s.carro.x = int(o.x)
	s.carro.y = int(o.y)
	s.carro.vel = int(o.v) if o.choque.is_empty() else 0
	s.carro.movio = false
	var tapa := ""                                # un escombro que se choca deja de estar
	if not o.choque.is_empty() and str(o.choque[0]) == "escombro":
		tapa = s.tiles[int(o.choque[2])][int(o.choque[1])]
		s.tiles[int(o.choque[2])][int(o.choque[1])] = "~"
	var sigue := -5.0
	for q in Game.drive_options(s): sigue = maxf(sigue, _vale(s, q, hondo - 1))
	if tapa != "": s.tiles[int(o.choque[2])][int(o.choque[1])] = tapa
	s.carro.merge(antes, true)
	return sc + sigue * 0.9


static func como_manejar(s: Dictionary, prudente: bool = true) -> Variant:
	var g = _quien_sella(s)
	var puede: bool = g != null and not g.acted
	var mejor = null
	var hondo := 2 if int(s.carro.vel) == 0 else 1      # parado mira un turno más: si no, prefiere quedarse a romper lo que lo frena
	for o in Game.drive_options(s):
		var sc := _vale(s, o, hondo)
		if puede and _grietas_a_tiro(s, o.x, o.y) > 0: sc += 4.0 if prudente else 1.0
		if mejor == null or sc > mejor.sc: mejor = {"sc": sc, "o": o}
	return mejor.o if mejor != null else null


static func turno_tunel(s: Dictionary, prudente: bool = true) -> void:
	var g = _quien_sella(s)
	if g != null: _sellar(s, g, [])
	var o = como_manejar(s, prudente)
	if o != null: Game.act_drive(s, o)
	if s.result == null and Game.cart_left(s) > 0: a_bordo(s)       # si llegó, ya está en la sala


# Con varias grietas abiertas, quien lleva la espuma se corre a donde alcance una y la tapa. Sin
# quien suelde de una pasada no espera tanto.
static func _tapar(s: Dictionary, u: Dictionary) -> bool:
	if int(s.espuma) < 1 or Game.open_breaches(s).size() < (2 if Game.lento(s) else 3): return false
	for n in _paradas(s, u):
		var c := Game.commands_at(s, u, n.x, n.y)
		if c.get("espuma") == null or c.espuma.breaches.is_empty(): continue
		if n.x != u.x or n.y != u.y: Game.move_unit(s, u, n.x, n.y)
		var b: Dictionary = c.espuma.breaches[0]
		Game.act_foam(s, u, b.x, b.y)
		return true
	return false


# Lo que hace cada uno desde el carro, ya manejado.
static func a_bordo(s: Dictionary) -> void:
	var threat := AI.build_threat(s)
	for u in nuestros(s):
		if u.acted or s.result != null: continue
		if _sellar(s, u, threat): continue
		if _curar(s, u, threat): continue
		if _tapar(s, u): continue
		var c := Game.commands_at(s, u)
		# la operadora, si la van a buscar a ella, los manda contra quien más aguanta
		if not c.cebo.is_empty() and AI.threat_at(s, threat, u, u.x, u.y) >= float(u.maxhp) * 0.3:
			var duro: Dictionary = c.cebo[0]
			for o in c.cebo:
				if o.hp + o.def * 4 > duro.hp + duro.def * 4: duro = o
			if duro.hp > u.hp:
				Game.act_lure(s, u, duro)
				continue
		if _pegar(s, u, threat): continue
		if not c.burb.is_empty() and not enjambre(s).is_empty():
			var peor: Dictionary = c.burb[0]
			for o in c.burb:
				if float(o.hp) / o.maxhp < float(peor.hp) / peor.maxhp: peor = o
			Game.act_bubble(s, u, peor)
			continue
		Game.act_wait(s, u)


# La mejor carnada: { u, n (dónde se para), p (la embestida) }. Que se estrelle y se aturda.
static func _carnada(s: Dictionary, op: Dictionary, threat: Array) -> Variant:
	var mejor = null
	var lejos := Game.spray_of(s, op)
	for u in nuestros(s):
		if u.acted or is_same(u, op): continue
		for n in _paradas(s, u):
			var p := Game.charge_plan(s, u, n.x, n.y)
			if not p.aturde: continue
			var llega := false                    # la operadora tiene que poder rociarlo ahí
			for m in _paradas(s, op):
				if absi(m.x - n.x) + absi(m.y - n.y) <= lejos and (m.x != n.x or m.y != n.y) and not p.tiles.has(Game.key(m.x, m.y)):
					llega = true
					break
			if not llega: continue
			var sc: float = 10.0 - p.pasa.size() * 1.0 - _riesgo(s, threat, u, n.x, n.y) * 0.5 + float(u.hp) * 0.15 + float(u.def) * 0.5
			if str(p.choque[0]) == "espuma": sc -= 2.0
			if str(p.choque[0]) == "carro": sc += 3.0
			if Game.class_of(u).get("seals", false) and not Game.open_breaches(s).is_empty(): sc -= 6.0
			if mejor == null or sc > mejor.sc: mejor = {"sc": sc, "u": u, "n": n, "p": p}
	return mejor


static func turno_sala(s: Dictionary) -> void:
	var threat := AI.build_threat(s)
	var m: Dictionary = Game.unit_by_id(s, "mayor")
	var carril := {}
	var op = _quien_rocia(s)
	var abierto: bool = not m.coraza
	if not abierto and op != null and not op.acted:
		var c = _carnada(s, op, threat)
		if c != null and Game.open_breaches(s).size() + 1 >= Game.hull_max(s) and str(c.p.choque[0]) == "columna": c = null
		if c != null:
			carril = c.p.tiles
			Game.move_unit(s, c.u, c.n.x, c.n.y)
			var mejor = null
			for n in _paradas(s, op):
				if absi(n.x - c.n.x) + absi(n.y - c.n.y) > Game.spray_of(s, op): continue
				var sc: float = -_riesgo(s, threat, op, n.x, n.y, carril)
				if mejor == null or sc > mejor.sc: mejor = {"sc": sc, "n": n}
			if mejor != null:
				Game.move_unit(s, op, mejor.n.x, mejor.n.y)
				Game.act_lure(s, op, c.u)
			var at := Game.targets_from(s, c.u, c.u.x, c.u.y)
			if not at.is_empty(): Game.act_attack(s, c.u, at[0])
			else: Game.act_wait(s, c.u)
		elif int(s.espuma) > 0:                   # sin columna que sirva: una pared en medio de la sala
			var medio = null
			for n in _paradas(s, op):
				var e = Game.commands_at(s, op, n.x, n.y).get("espuma")
				if e == null: continue
				for k in e.tiles:
					var x: int = Game.key_x(k)
					var y: int = Game.key_y(k)
					var d: int = maxi(absi(x - int(s.mayor.x)), absi(y - int(s.mayor.y)))
					if d < 6 or d > 9: continue
					var sc: float = -absf(d - 7) - _riesgo(s, threat, op, n.x, n.y) - absi(y - int(s.mayor.y)) * 0.3
					if medio == null or sc > medio.sc: medio = {"sc": sc, "n": n, "x": x, "y": y}
			if medio != null:
				Game.move_unit(s, op, medio.n.x, medio.n.y)
				Game.act_foam(s, op, medio.x, medio.y)
	for u in nuestros(s):
		if u.acted or not Game.on_map(u) or s.result != null: continue
		if Game.class_of(u).get("seals", false) and not Game.open_breaches(s).is_empty():
			if _sellar(s, u, threat, carril): continue
			if Game.open_breaches(s).size() >= 3:
				var metas := []
				for b in Game.open_breaches(s):
					for j in range(4):
						if Game.walkable(s, b.x + Game.DIR_X[j], b.y + Game.DIR_Y[j]): metas.append([b.x + Game.DIR_X[j], b.y + Game.DIR_Y[j]])
				_acercar(s, u, metas, threat, 0.5, carril)
				Game.act_wait(s, u)
				continue
		if _curar(s, u, threat, carril): continue
		if _pegar(s, u, threat, carril): continue
		var c := Game.commands_at(s, u)
		if not c.burb.is_empty():
			var peor: Dictionary = c.burb[0]
			for o in c.burb:
				if float(o.hp) / o.maxhp < float(peor.hp) / peor.maxhp: peor = o
			Game.act_bubble(s, u, peor)
			continue
		var metas := []
		if abierto:
			metas = junto_a_la_boca(s)
		else:
			for e in enjambre(s):
				for j in range(4): metas.append([e.x + Game.DIR_X[j], e.y + Game.DIR_Y[j]])
		if metas.is_empty(): metas = [[10, 8]]
		_acercar(s, u, metas, threat, 0.8, carril)
		Game.act_wait(s, u)


# Con la cuenta corriendo: todos a la compuerta, y quien llega, sale. El capitán la frena desde
# el umbral si se le pide (frena).
static var frena := false

static func turno_salida(s: Dictionary) -> void:
	var threat := AI.build_threat(s)
	for u in nuestros(s):
		if u.acted or not Game.on_map(u) or s.result != null or Game.opening(s) != "cuenta": continue
		if frena and u.id != Game.CAPITAN and Game.alive_id(s, Game.CAPITAN):      # él va a frenarla: los demás, a esperar al costado del perforador
			if not _pegar(s, u, threat):
				_acercar(s, u, [[19, 5], [18, 5], [16, 5], [19, 11], [18, 11], [16, 11], [12, 8]], threat, 0.4)
				Game.act_wait(s, u)
			continue
		_acercar(s, u, [[3, 16], [4, 16]], threat, 0.1)
		if frena and Game.is_exit(s, u.x, u.y) and Game.can_stop_opening(s, u): Game.act_stop_opening(s, u)
		elif Game.commands_at(s, u).escape: Game.act_escape(s, u)
		elif not _pegar(s, u, threat): Game.act_wait(s, u)


static func turno(s: Dictionary) -> void:
	if s.parte == "tunel": turno_tunel(s)
	elif Game.opening(s) == "cuenta": turno_salida(s)
	else: turno_sala(s)


static func _aprender(s: Dictionary) -> void:
	for u in s.units:
		if u.team != "player" or not u.alive: continue
		while not Game.skill_options(u).is_empty():
			Game.pick_skill(s, u, Game.skill_options(u)[0])


static func dibujo(s: Dictionary) -> String:
	var occ := Game.occupancy(s)
	var cab := Game.cart_tiles(s)
	var filas := []
	for y in range(s.h):
		var r := "%2d " % y
		for x in range(s.w):
			var u = occ.get(Game.key(x, y))
			if u == null: r += "o" if cab.has(Game.key(x, y)) else str(s.tiles[y][x]).replace("~", ".").replace(",", ".")
			elif u.team == "enemy": r += {"roedor": "r", "cortador": "c", "perforador": "p", "mosquito": "m", "mayor": "W" if u.get("coraza", false) else "w"}[u.cls]
			else: r += str(u.id).substr(0, 1).to_upper()
		filas.append(r)
	var vidas := []
	for u in s.units:
		if u.team == "player": vidas.append("%s %s" % [u.id, (str(u.hp) + ("*" if u.get("reserva", false) else "") + ("~" if u.get("senuelo", false) else "")) if u.alive else "†"])
	return "\n".join(filas) + "\n   " + " · ".join(vidas)


static func jugar(semilla: int, legado, ver: bool = false) -> Dictionary:
	var s := nueva(semilla, legado, suben_al_carro)
	for c in cambios:                             # números a probar sin tocar los datos (con=acoso.n:1,sala.boca.n:1)
		var d: Dictionary = s
		var ruta: PackedStringArray = c[0].split(".")
		for k in ruta.slice(0, -1): d = d[k]
		d[ruta[-1]] = c[1]
	while s.result == null and s.turn <= TOPE:
		turno(s)
		if ver:
			var m = Game.unit_by_id(s, "mayor")
			print("— turno %d · %s · grietas %d · espuma %d · puerta %s · mayor %s\n%s" % [s.turn, "vel %d, faltan %d" % [s.carro.vel, Game.cart_left(s)] if s.parte == "tunel" else "sala", Game.open_breaches(s).size(), s.espuma, s.puerta.hp if s.has("puerta") else "-", m.hp if m != null else "-", dibujo(s)])
		if s.result != null: break
		var ev := enemigos(s)
		if ver:
			for e in ev:
				if e.t in ["charge", "crash", "ram_door", "trample", "crack", "die", "bump", "hall", "reinforce", "boss_up", "fury", "result", "prey"]: print("     ", str(e).substr(0, 220))
		_aprender(s)
		if s.parte == "tunel": s["caidos_en_el_carro"] = s.units.filter(func(u): return u.team == "player" and not u.alive).size()
	return s


func medir(n: int, ver: String, legado, rotulo: String) -> void:
	if caso != "" and not rotulo.contains(caso): return
	casos_vistos += 1
	if (casos_vistos - 1) % partes != parte: return
	var cuenta := {}
	var bajas := {}
	var choques := 0
	var columnas := 0
	var llega := 0.0
	var salieron := 0
	var tuneles := 0
	var puerta := 0
	var sin_bajas := 0
	var turnos := 0
	var grietas := 0
	var herida := 0
	var en_el_carro := 0
	var bichos := 0
	var t0 := Time.get_ticks_msec()
	for i in range(1, n + 1):
		var s := jugar(i * 7919, legado, ver != "" and rotulo.contains(ver) and i == 1)
		var como := "%s/%s" % [s.result, s.reason] if s.result != null else "trabada"
		cuenta[como] = int(cuenta.get(como, 0)) + 1
		turnos += s.turn
		bichos += int(s.born) + 3                      # los tres que ya andan sueltos no los cuenta born
		if s.parte == "sala":
			salieron += 1
			llega += int(s.llego)
			en_el_carro += int(s.get("caidos_en_el_carro", 0))
			columnas += s.columnas.filter(func(c): return c.get("rota", false)).size()
			puerta += int(s.puerta.hp)
		grietas += Game.open_breaches(s).size()
		var cayeron := 0
		for u in s.units:
			if u.team != "player": continue
			herida += int(u.maxhp) - (int(u.hp) if u.alive else 0)
			if not u.alive:
				cayeron += 1
				bajas[u.id] = bajas.get(u.id, 0) + 1
		if cayeron == 0: sin_bajas += 1
	var fn := float(n)
	var claves := cuenta.keys()
	claves.sort()
	print("%s: %d partidas · %s · turnos %.1f · %.1f s" % [rotulo, n, " · ".join(claves.map(func(k): return "%s %d%%" % [k, round(100.0 * cuenta[k] / fn)])), turnos / fn, (Time.get_ticks_msec() - t0) / 1000.0])
	var total := 0
	var lista := []
	for id in ["quiroga", "ibarra", "maidana", "noemi", "greta", "nico", "robles", "dante", "clara", "vera"]:
		if bajas.has(id): lista.append("%s %d%%" % [id, round(100.0 * bajas[id] / fn)])
		total += bajas.get(id, 0)
	print("  llega a la sala %d%% (turno %.1f) · columnas %.1f · puerta %.1f · grietas al final %.1f · sin bajas %d%% · bajas %.2f (%.2f en el carro) · bichos %.0f · vida perdida %.0f · %s" % [
		round(100.0 * salieron / fn), llega / maxf(1, salieron), columnas / maxf(1, salieron), puerta / maxf(1, salieron), grietas / fn, round(100.0 * sin_bajas / fn), total / fn, en_el_carro / maxf(1, salieron), bichos / fn, herida / fn, " · ".join(lista) if not lista.is_empty() else "ninguna"])


# ---------- las reglas ----------

func revisar_quien_va() -> void:
	var c: Dictionary = Data.chapter(CAPITULO)
	var s: Dictionary = Game.create_game(c, 1)
	var r := Game.riders(s)
	ok(r.fijo == "clara", "Clara va siempre")
	ok(r.rescata == "ibarra", "Ibarra queda para ir por refuerzos")
	ok(not r.elige.has("clara") and not r.elige.has("ibarra") and r.elige.size() == 6 and r.cuantos == 3, "entre los otros seis se eligen tres")
	ok(Game.unit_by_id(s, "robles") == null and Game.to_wake(s).map(func(d): return d.id) == ["robles"], "Robles todavía duerme")
	Game.decidir(s, c, "carro", "quiroga,ibarra,noemi,dante,nico")
	ok(s.carro.gente == ["clara", "quiroga", "noemi", "dante"], "suben Clara y los tres primeros válidos")
	var cab := Game.cart_tiles(s)
	ok(cab.size() == 6, "el carro mide tres por dos")
	for id in s.carro.gente:
		var u: Dictionary = Game.unit_by_id(s, id)
		ok(Game.on_map(u) and cab.has(Game.key(u.x, u.y)), "%s está en el carro" % id)
	for id in ["ibarra", "maidana", "greta", "nico"]:
		var u: Dictionary = Game.unit_by_id(s, id)
		ok(u.alive and not Game.on_map(u) and u.get("reserva", false), "%s espera afuera" % id)
	Game.decidir(s, c, "carro", "greta,nico,maidana")
	ok(s.carro.gente[1] == "quiroga", "una vez en marcha no se cambia")
	ok(Game.legado(s).tripulacion.has("ibarra") and Game.legado(s).tripulacion.has("greta"), "los de la reserva siguen en el legado")
	ok(not Game.legado(s).tripulacion.has("robles"), "y Robles no, que sigue dormido")
	s = Game.create_game(c, 1)
	ok(Game.default_riders(s) == ["greta", "maidana", "quiroga"], "si no se elige, suben Greta, que sella, y los dos que más aguantan: Maidana y Quiroga")

	# según a quiénes se perdió
	s = nueva(1, legado_con(["ibarra"]))
	ok(Game.riders(s).rescata == "maidana", "sin Ibarra, va Maidana por refuerzos")
	ok(not Game.on_map(Game.unit_by_id(s, "maidana")), "y no sube al carro")
	s = nueva(1, legado_con(["ibarra", "maidana"]))
	ok(Game.riders(s).rescata == "" and Game.to_wake(s).is_empty(), "sin ninguno de los dos, nadie va a despertar a Robles")
	s = nueva(1, legado_con(["clara"]))
	ok(s.carro.gente[0] == "vera" and Game.unit_by_id(s, "vera").cls == "radista", "sin Clara, va Vera con el proyector")
	s = nueva(1, legado_con([], 1))
	ok(s.carro.gente[0] == "clara" and Game.unit_by_id(s, "dante") == null and Game.unit_by_id(s, "robles") == null, "con una sola cápsula, Dante y Robles siguen dormidos")
	s = nueva(1, legado_con([], 2, "nave2"))
	ok(Game.unit_by_id(s, "clara") == null and Game.unit_by_id(s, "robles") == null, "si se perdió la sala de relevo no queda a quién despertar")
	ok(Game.to_wake(s).is_empty(), "ni Robles")
	var con: Array = s.units.filter(func(u): return u.get("aerosol", false))
	ok(con.size() == 1 and s.carro.gente[0] == con[0].id, "y otro lleva el aerosol, en el carro")
	ok(con[0].id == "noemi", "Noemí")


func revisar_carro() -> void:
	var s := nueva()
	sin_enjambre(s)
	var ops := Game.drive_options(s)
	var vs := {}
	for o in ops: vs[o.v] = true
	ok(vs.keys() == [0, 1, 2, 3, 4, 5], "de 3 se puede frenar del todo o llegar a 5")
	ok(ops.all(func(o): return absi(o.dy) <= 2 and absi(o.dy) <= o.v and (o.v < 5 or absi(o.dy) <= 1)), "y correrse hasta dos carriles, uno a toda velocidad")
	var o: Dictionary = Game.drive_plan(s, 4, 2)
	var g: Dictionary = Game.unit_by_id(s, "greta")
	var antes := [g.x, g.y]
	var ev: Array = Game.act_drive(s, o)
	ok(ev[0].t == "drive" and s.carro.x == 5 and s.carro.y == 5 and s.carro.vel == 4, "avanza cuatro y se corre dos")
	ok(g.x == antes[0] + 4 and g.y == antes[1] + 2 and not g.acted, "los que van arriba se mueven con él, sin gastar el turno")
	ok(Game.drive_options(s).is_empty(), "una vez por turno")
	Game.move_unit(s, g, 5, 5)

	# contra la pared no, contra el escombro sí
	s = nueva()
	sin_enjambre(s)
	s.tiles[3][6] = "%"
	s.tiles[4][6] = "%"
	o = Game.drive_plan(s, 4, 0)
	ok(o.choque[0] == "escombro" and o.x == 3, "de frente, choca")
	ok(Game.drive_plan(s, 4, 2).choque.is_empty(), "corriéndose dos carriles, pasa")
	var vidas := {}
	for id in s.carro.gente: vidas[id] = Game.unit_by_id(s, id).hp
	ev = Game.act_drive(s, o)
	ok(s.carro.vel == 0 and s.carro.x == 3, "se frena en seco")
	ok(s.tiles[3][6] == "~" and s.tiles[4][6] == "~", "y lo que tenía delante queda hecho pedazos")
	ok(s.carro.gente.all(func(id): return Game.unit_by_id(s, id).hp == vidas[id] - 3), "cada uno pierde 3")
	s.carro.y = 1
	ok(Game.drive_plan(s, 3, -1).is_empty(), "contra la pared no se tira")

	# el final del túnel: la meta es lo más lejos que se llega, y ahí no hay contra qué chocar
	s = nueva()
	sin_enjambre(s)
	s.presa.x = s.w
	Game._poner_presa(s)
	for lejos in [2, 1]:                          # a cuántas casillas de la meta
		s.carro.x = int(s.carro.meta) - 2 - lejos
		s.carro.y = 3
		s.carro.vel = 6
		var fin := Game.drive_options(s)
		ok(fin.size() > 3 and fin.all(func(q): return q.choque.is_empty() and int(q.x) + 2 <= int(s.carro.meta)), "a %d de la sala no choca con nada ni se pasa: %s" % [lejos, fin.filter(func(q): return not q.choque.is_empty())])
		ok(Game.drive_plan(s, 6, 0).llega and int(Game.drive_plan(s, 6, 0).x) == int(s.carro.meta) - 2 and Game.drive_plan(s, 6, 0).path.size() == lejos + 1, "a toda velocidad se detiene en la meta")
	s.carro.vel = 4
	ok(Game.drive_plan(s, 4, 2).is_empty() and Game.drive_plan(s, 4, 1).llega, "en una casilla no alcanza a correrse dos carriles, pero sí uno")
	s.tiles[3][int(s.carro.meta)] = "%"
	ok(str(Game.drive_plan(s, 4, 0).choque[0]) == "escombro", "y un escombro de verdad se sigue avisando")

	# los bichos
	s = nueva()
	sin_enjambre(s)
	Game._nace(s, "cortador", [6, 3], [], {})
	o = Game.drive_plan(s, 5, 0)
	ok(o.arrolla.size() == 1 and o.choque.is_empty(), "a los chicos los aplasta")
	Game.act_drive(s, o)
	ok(enjambre(s).is_empty(), "y no quedan")
	s = nueva()
	sin_enjambre(s)
	Game._nace(s, "perforador", [6, 3], [], {})
	o = Game.drive_plan(s, 5, 0)
	ok(o.choque[0] == "perforador", "un perforador lo frena")
	Game.act_drive(s, o)
	ok(enjambre(s).is_empty() and s.carro.vel == 0, "aunque no lo cuenta")
	ok(Game.drive_plan(s, 2, 0).x < 9, "no pasa por encima del perforador mayor")

	# nadie baja ni sube
	s = nueva()
	sin_enjambre(s)
	var cab := Game.cart_tiles(s)
	for id in s.carro.gente:
		for n in Game.reachable(s, Game.unit_by_id(s, id)).values(): ok(cab.has(Game.key(n.x, n.y)), "%s no baja del carro" % id)
	Game._nace(s, "roedor", [5, 3], [], {})
	for n in Game.reachable(s, enjambre(s)[0]).values(): ok(not cab.has(Game.key(n.x, n.y)), "el enjambre no sube")
	ok(enjambre(s).size() == 1, "hay uno")

	# si no se lo maneja, sigue derecho
	s = nueva()
	sin_enjambre(s)
	ev = Game.end_phase(s)
	ok(evento(ev, "drive") != null and evento(ev, "drive").solo and s.carro.x == 4, "sin manejar, sigue derecho a la misma velocidad")
	# la baranda
	s = nueva()
	var m: Dictionary = enjambre(s)[0]
	g = Game.unit_by_id(s, "greta")
	var con: int = Game._golpe(s, m, g, Game.weapon_of(m), g.x - 1, g.y, g.x, g.y).dmg
	s.parte = "sala"
	ok(Game._golpe(s, m, g, Game.weapon_of(m), g.x - 1, g.y, g.x, g.y).dmg == con + 1, "la baranda quita 1 de daño")


# El túnel lo abre el perforador: lo que tiene por delante es la nave, entera.
func revisar_excavado() -> void:
	var s := nueva()
	var entero := func(que: Dictionary) -> int:
		var n := 0
		for y in range(que.h): for x in range(que.w): if que.tiles[y][x] == "^": n += 1
		return n
	ok(s.presa.x == 9 and s.tiles[4][19] == "!" and s.tiles[4][20] == "^" and s.tiles[4][39] == "^", "por delante de su cabeza no hay túnel: es la nave, entera")
	ok(s.tiles[2][19] == "^" and s.tiles[2][18] == "~" and s.tiles[1][18] == "^" and s.tiles[1][17] == "~", "y a los costados el frente va quedando atrás: es redondo")
	ok(not Game.walkable(s, 22, 4) and Data.OPAQUE.has("^") and s.tiles[0][20] == "=", "no se pisa ni se ve a través, y las paredes siguen en su lugar")
	var antes: int = entero.call(s)
	sin_enjambre(s)
	pasar(s)
	ok(s.presa.x == 14 and entero.call(s) == antes - 33 and s.tiles[4][24] == "!" and s.tiles[4][25] == "^" and s.tiles[6][23] == "~", "avanza cinco, y abre cinco columnas (menos dos casillas, que son pared)")
	for i in range(8):
		sin_enjambre(s)
		if s.parte != "tunel" or Game.prey_gone(s): break
		s.carro.vel = 0
		for b in s.breaches: b.open = false
		pasar(s)
	ok(Game.prey_gone(s) and entero.call(s) == 0, "cuando llega a la sala, el túnel queda abierto de punta a punta")
	# nadie nace del otro lado, ni el carro lo pasa por un costado
	s = nueva()
	sin_enjambre(s)
	s.carro.x = 14
	s.carro.y = 6
	var o := Game.drive_plan(s, 5, 0)
	ok(not o.choque.is_empty() and str(o.choque[0]) == "frente", "el carro no puede pasarse adelante: %s" % [o.choque])
	var gente: Array = s.carro.gente.map(func(id): return Game.unit_by_id(s, id))
	var vidas: Array = gente.map(func(u): return u.hp)
	Game.act_drive(s, o)
	ok(gente.map(func(u): return u.hp) == vidas and int(s.carro.vel) == 0, "ahí se frena, y no lastima a nadie")
	# una partida guardada antes, con el túnel ya hecho
	s = nueva()
	for y in range(s.h): for x in range(s.w): if s.tiles[y][x] == "^": s.tiles[y][x] = "~"
	s.presa.largo = 6                             # y más corto
	Game.al_dia(s)
	ok(entero.call(s) == antes and s.presa.largo == 11, "una partida guardada antes también lo ve sin abrir, y con el cuerpo entero")


# Todas las maneras de cruzar el túnel sin bajar de velocidad ni chocar, con el jugador automático a
# bordo. En cada una: los cambios de carril, las grietas que quedaron abiertas y lo que se contó.
static func _caminos(s: Dictionary, van: Array, out: Array) -> void:
	for o in Game.drive_options(s):
		if int(o.v) < int(s.carro.rapido) or not o.choque.is_empty(): continue
		var c: Dictionary = s.duplicate(true)
		Game.act_drive(c, o)
		if not o.llega: a_bordo(c)
		if c.result != null: continue
		if c.parte == "tunel": enemigos(c)
		if c.result != null: continue
		if c.parte == "tunel": _caminos(c, van + [int(o.dy)], out)
		else: out.append({"dy": van + [int(o.dy)], "abiertas": Game.open_breaches(c).size(), "cuentas": c.cuentas})


func revisar_el_camino() -> void:
	var c: Dictionary = Data.chapter(CAPITULO)
	var montones := {}                            # de qué lado está cada escombro, de a uno por turno yendo a velocidad 5
	for r in c.trail:
		if str(r.que) == "escombro": montones.get_or_add((int(r.x) - 4) / 5, {})["arriba" if int(r.y) < 4 else "abajo"] = true
	var lados: Array = montones.values().map(func(m): return m.keys())
	ok(lados == [["abajo"], ["arriba"], ["abajo"], ["arriba"]], "los escombros caen en cuatro montones, uno de cada lado por vez: %s" % [lados])
	var s := nueva(7919)
	Game.unit_by_id(s, "clara")["usos"] = {"cebo": 99}      # rociar a alguien a bordo lo frena al perforador, y el carro se lo lleva por delante
	var hay := []
	_caminos(s, [], hay)
	ok(hay.size() >= 10, "se puede cruzar siempre a 5 o más sin chocar, de %d maneras" % hay.size())
	ok(hay.all(func(h): return h.dy.reduce(func(a, b): return a + absi(b), 0) >= 3), "pero ninguna es derecho: siempre hay que correrse tres veces o más")
	ok(hay.all(func(h): return int(h.cuentas.get("cruzo", 0)) == 1 and int(h.cuentas.get("golpes", 0)) + int(h.cuentas.get("lentos", 0)) == 0), "y todas cuentan como haber cruzado rápido y sin golpes")
	var menos: int = hay.map(func(h): return int(h.abiertas)).min()
	var mas: int = hay.map(func(h): return int(h.abiertas)).max()
	ok(menos <= 3 and mas > menos, "según por dónde se vaya quedan más o menos grietas abiertas: de %d a %d" % [menos, mas])
	# un turno despacio, aunque no se choque nada, ya no es rápido
	s = nueva(7919)
	sin_enjambre(s)
	Game.act_drive(s, Game.drive_plan(s, 4, 0))
	a_la_sala(s)
	ok(int(s.cuentas.lentos) == 1 and not s.cuentas.has("golpes") and not s.cuentas.has("cruzo"), "a 4, aunque sea un turno, no cuenta: %s" % [s.cuentas])
	s = nueva(7919)
	sin_enjambre(s)
	s.carro.vel = 0
	pasar(s)
	ok(int(s.cuentas.lentos) == 1, "ni quedarse parado: %s" % [s.cuentas])


func revisar_persecucion() -> void:
	var s := nueva()
	ok(Game.open_breaches(s).size() == 1, "al empezar ya hay una grieta atrás")
	ok(Game.prey_in(s) == 7, "llega a la puerta en siete turnos")
	sin_enjambre(s)
	var ev := pasar(s)
	var p = evento(ev, "prey")
	ok(p != null and p.to - p.from == 5 and not p.lento, "avanza cinco por turno")
	ok(evento(ev, "crack") != null and evento(ev, "debris") != null, "y deja grietas y escombro")
	Game.unit_by_id(s, "maidana")["senuelo"] = true
	sin_enjambre(s)
	Game.end_phase(s)
	ev = Game.end_phase(s)
	p = evento(ev, "prey")
	ok(p != null and p.to - p.from == 3 and p.lento, "con alguien rociado, tres")

	# la radio: a mitad de camino avisa quien va por refuerzos, y no llega nadie todavía
	s = nueva()
	var radio = null
	for i in range(9):
		sin_enjambre(s)
		for u in nuestros(s): u.hp = u.maxhp
		for y in range(s.h): for x in range(s.w): if s.tiles[y][x] == "%": s.tiles[y][x] = "~"
		for b in s.breaches: b.open = false
		var evs := pasar(s)
		var e = evento(evs, "radio")
		if e != null:
			ok(radio == null, "avisa una sola vez")
			radio = e
			ok(s.carro.x + 2 >= 18 and s.carro.x + 2 < 24, "a mitad del túnel")
			ok(nuestros(s).size() == 4 and Game.unit_by_id(s, "robles") == null, "y en el carro siguen los cuatro")
	ok(radio != null and radio.por == "ibarra", "por radio avisa Ibarra")
	s = nueva(1, legado_con(["ibarra"]))
	s.carro.x = 17
	Game._empieza_otro_turno(s, ev)
	ok(evento(ev, "radio").por == "maidana", "o Maidana, si murió")
	# a quien duerme lo despierta con permiso del capitán, si conserva su prestigio; si no, sin él
	ok(Game.asks_leave(nueva()), "sin partida anterior, le pide autorización al capitán")
	ok(Game.asks_leave(nueva(1, legado_con([]))) and Game.asks_leave(nueva(1, legado_con(["noemi"]))), "sin salas perdidas y con una sola baja, también")
	ok(not Game.asks_leave(nueva(1, legado_con(["noemi", "greta"]))), "con dos bajas, ya no se la pide")
	s = nueva(1, legado_con([], 2, "nave1"))
	ok(Game.to_wake(s).map(func(d): return d.id) == ["robles"] and not Game.asks_leave(s), "con una sala perdida, tampoco, aunque estén todos")
	ok(not Game.asks_leave(nueva(1, legado_con(["quiroga"]))), "y sin capitán no hay a quién pedírsela")
	s = nueva()
	Game._kill(s, Game.unit_by_id(s, "quiroga"), [], "combat")
	ok(not Game.asks_leave(s), "ni si cae en el túnel")

	# demorarse le da golpes a la puerta
	s = nueva()
	sin_enjambre(s)
	s.presa.x = s.w
	Game._poner_presa(s)
	s.rastro = []
	s.carro.vel = 0
	ev = pasar(s)
	ok(evento(ev, "ram_door") != null and evento(ev, "ram_door").lejos and s.puerta.hp == s.puerta.max - 1, "si el carro tarda, golpea la puerta")


func revisar_grietas() -> void:
	var s := nueva()
	sin_enjambre(s)
	var g: Dictionary = Game.unit_by_id(s, "greta")
	Game.act_drive(s, Game.drive_plan(s, 4, -2))
	poner(s, "greta", 6, 2)
	poner(s, "nico", 7, 2)
	var b: Dictionary = s.breaches[0]
	ok(b.x == 6 and b.y == 0, "la primera grieta")
	ok(Game.commands_at(s, g).seal.has(b), "a dos casillas, desde el carro, la alcanza el soplete")
	ok(Game.commands_at(s, Game.unit_by_id(s, "maidana")).seal.is_empty(), "Maidana no sabe sellar")
	Game.act_seal(s, g, b)
	ok(not b.open and s.tiles[0][6] == ">", "y queda sellada")
	# con seis abiertas, la nave se parte
	s = nueva()
	for i in range(4): Game._abrir_grieta(s, 10 + i, 0, [])
	Game._check_result(s, [])
	ok(s.result == null, "cinco abiertas todavía aguanta")
	Game._abrir_grieta(s, 20, 0, [])
	Game._check_result(s, [])
	ok(s.result == "defeat" and s.reason == "casco", "con seis se parte")
	s = nueva()
	s.espuma = 0
	ok(Game.hull_max(s) == 6 and Game.can_seal(s), "Greta sella")
	Game._kill(s, Game.unit_by_id(s, "greta"), [], "combat")
	ok(Game.unit_by_id(s, "nico").cls == "relevo", "sin Greta, Nico toma el soplete")
	Game._kill(s, Game.unit_by_id(s, "nico"), [], "combat")
	ok(Game.hull_max(s) == 9 and not Game.can_seal(s), "sin nadie que selle, el casco aguanta más")
	# sueltan bichos
	s = nueva()
	sin_enjambre(s)
	s.rastro = []
	s.turn = 4
	var ev := []
	Game._entran_por_las_grietas(s, ev)
	ok(enjambre(s).size() == 1 and absi(enjambre(s)[0].x - 6) + absi(enjambre(s)[0].y) <= 3, "cada tres turnos, una grieta abierta suelta un bicho al lado")
	s.turn = 5
	Game._entran_por_las_grietas(s, ev)
	ok(enjambre(s).size() == 1, "y en los otros no")


# El dibujo de una casilla que cambia no pasa de su entorno: si no, al sellar una grieta se
# taparían las otras.
func revisar_parches() -> void:
	for mapa in ["tunel", "tunel_sala"]:
		var info: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://art/mapa/%s.json" % mapa))
		var lado: float = info.casilla * info.q
		ok(not info.parches.is_empty(), mapa + ": tiene sus parches")
		for p in info.parches:
			var tope: Array = [7, 5] if int(p.x) == 24 else [3, 3]      # la esclusa de atrás de la puerta se abre toda junta
			ok(p.rect[2] <= lado * tope[0] and p.rect[3] <= lado * tope[1], "%s: el parche de %d,%d (%s) es chico: %s" % [mapa, p.x, p.y, p.letra, p.rect])
			ok(absf(p.rect[0] / lado - p.x) <= 2 and absf(p.rect[1] / lado - p.y) <= 2, "y está en su lugar")


func revisar_espuma() -> void:
	var s := nueva()
	sin_enjambre(s)
	var c: Dictionary = Game.unit_by_id(s, "clara")
	Game.act_drive(s, Game.drive_plan(s, 4, -2))
	var com = Game.commands_at(s, c).espuma
	ok(com != null and com.breaches.size() == 1 and not com.tiles.is_empty(), "Clara puede echar espuma a una grieta o al piso")
	ok(Game.commands_at(s, Game.unit_by_id(s, "greta")).espuma == null, "Greta no")
	Game.act_foam(s, c, 6, 0)
	ok(s.espuma == 3 and Game.open_breaches(s).is_empty() and c.acted, "una carga sella la grieta")
	s = nueva()
	a_la_sala(s)
	sin_enjambre(s)
	c = poner(s, "clara", 6, 8)
	var tiles := Game.foam_tiles(s, c, 9, 8)
	ok(tiles == [[9, 7], [9, 8], [9, 9]], "la pared va de través a quien la echa")
	ok(Game.foam_tiles(s, c, 9, 8, "x") == [[8, 8], [9, 8], [10, 8]] and Game.foam_tiles(s, c, 9, 8, "y") == tiles, "y se puede girar: %s" % [Game.foam_tiles(s, c, 9, 8, "x")])
	ok(Game.foam_axis(c, 6, 10) == "x" and Game.foam_tiles(s, c, 6, 10, "y") == [[6, 9], [6, 10], [6, 11]], "también para echarla a lo largo, hacia adelante: %s" % [Game.foam_tiles(s, c, 6, 10, "y")])
	var s3: Dictionary = s.duplicate(true)
	Game.act_foam(s3, Game.unit_by_id(s3, "clara"), 9, 8, "x")
	ok(s3.chicle[0].tiles == [[8, 8], [9, 8], [10, 8]], "y así queda")
	var corta: int = Game.foam_lasts(s, c)
	c.skills.append("paredLarga")
	ok(Game.foam_tiles(s, c, 9, 8) == [[9, 6], [9, 7], [9, 8], [9, 9], [9, 10]], "con Pared larga, cinco casillas: %s" % [Game.foam_tiles(s, c, 9, 8)])
	var s2: Dictionary = s.duplicate(true)
	Game.act_foam(s2, Game.unit_by_id(s2, "clara"), 9, 8)
	ok(s2.chicle[0].tiles.size() == 5 and int(s2.chicle[0].hasta) == int(s2.turn) + corta + 1, "y un turno más")
	ok(Explica.de(s, c, "espuma").parrafos[0].contains("5 casillas") and Explica.de(s, c, "espuma").parrafos[0].contains("Pared larga"), "su ficha lo cuenta")
	c.skills.erase("paredLarga")
	var ev: Array = Game.act_foam(s, c, 9, 8)
	ok(tiles.all(func(t): return s.tiles[t[1]][t[0]] == "$") and evento(ev, "foam").left == s.espuma, "y ocupa tres casillas")
	ok(not Game.walkable(s, 9, 8), "no se pasa")
	var d: Dictionary = Game.unit_by_id(s, "dante")
	poner(s, "dante", 8, 8)
	ok(not Game.reachable(s, d).values().any(func(n): return n.x == 9 and n.y == 8), "ni la cruza nadie")
	var hasta: int = s.chicle[0].hasta
	while s.turn < hasta:
		ok(s.tiles[8][9] == "$", "sigue en pie")
		sin_enjambre(s)
		s.breaches = []
		s.puerta.hp = 9
		pasar(s)
	s.turn = hasta
	Game._se_deshace_la_espuma(s, [])
	ok(s.tiles[8][9] == "," and s.chicle.is_empty(), "a los tres turnos se deshace")
	s.espuma = 0
	ok(Game.commands_at(s, c).espuma == null, "sin cargas no hay espuma")


func revisar_la_sala() -> void:
	var s := nueva()
	Game._abrir_grieta(s, 11, 0, [])
	var cl = Game.unit_by_id(s, "clara")
	cl["usos"] = {"cebo": 3, "burb": 2}
	ok(Game.uses_left(cl, "cebo") == 0, "en el túnel el señuelo se puede gastar entero")
	var ev := a_la_sala(s)
	ok(Game.uses_left(cl, "cebo") == 3, "y al llegar a la sala está cargado de nuevo")
	ok(Game.uses_left(cl, "burb") == 1, "la burbuja no: sigue contada para todo el capítulo")
	ok(s.parte == "sala" and s.w == 29 and s.h == 17, "al llegar cambia el mapa")
	ok(evento(ev, "hall") != null and evento(ev, "hall").bajan.size() == 4, "bajan los cuatro")
	var r = evento(ev, "reinforce")
	ok(r != null and r.por == "ibarra" and r.despiertan == ["robles"], "y llega Ibarra con Robles, a quien despertó")
	ok(r != null and r.ids.slice(0, 2) == ["ibarra", "robles"] and r.ids.size() == 5, "y con los que no iban en el carro")
	ok(nuestros(s).size() == 9, "son nueve")
	var vistos := {}
	for u in s.units:
		if not Game.on_map(u): continue
		ok(not vistos.has(Game.key(u.x, u.y)), "cada uno en su casilla (%s)" % u.id)
		vistos[Game.key(u.x, u.y)] = true
		if not u.has("coraza"): ok(Game.walkable(s, u.x, u.y), "%s en una casilla que se pisa" % u.id)
	ok(Game.open_breaches(s).size() == 2, "las dos grietas sin sellar asoman en la sala")
	ok(s.phase == "player" and s.turn == 2, "y sigue el turno siguiente")
	ok(nuestros(s).all(func(u): return not u.acted), "con todos listos")
	ok(Game.legado(s).tripulacion.has("robles"), "Robles ya es de la tripulación")

	# nadie dormido aparece solo
	s = nueva(1, legado_con(["ibarra", "maidana"]))
	ev = a_la_sala(s)
	ok(Game.unit_by_id(s, "robles") == null and evento(ev, "reinforce").despiertan.is_empty(), "sin Ibarra ni Maidana, Robles sigue dormido")
	ok(evento(ev, "reinforce").ids.size() == nuestros(s).size() - 4, "pero los demás llegan igual")
	s = nueva(1, legado_con(["ibarra"]))
	ev = a_la_sala(s)
	ok(evento(ev, "reinforce").por == "maidana" and Game.unit_by_id(s, "robles") != null, "sin Ibarra lo despierta Maidana")
	s = nueva(1, legado_con([], 3))
	ev = a_la_sala(s)
	ok(Game.unit_by_id(s, "robles") != null and evento(ev, "reinforce").despiertan.is_empty(), "si ya estaba despierto, no hay a quién despertar")
	s = nueva(1, legado_con([], 1))
	ev = a_la_sala(s)
	ok(evento(ev, "reinforce").despiertan == ["robles", "dante"] and ["robles", "dante"].all(func(id): return Game.on_map(Game.unit_by_id(s, id))), "con una sola cápsula, despierta a los dos que quedaban: %s" % [evento(ev, "reinforce")])
	ok(Game.legado(s).tripulacion.has("dante") and Game.legado(s).tripulacion.has("robles"), "y en la sala de relevo ya no queda nadie")
	s = nueva(1, legado_con([], 2, "nave2"))
	ev = a_la_sala(s)
	ok(Game.unit_by_id(s, "robles") == null and Game.unit_by_id(s, "dante") == null, "con la sala de relevo perdida no despierta nadie")
	# Clara muere en el túnel: Vera llega con los refuerzos
	s = nueva()
	Game._kill(s, Game.unit_by_id(s, "clara"), [], "combat")
	ok(Game.unit_by_id(s, "vera") == null, "Vera no aparece en medio del túnel")
	ev = a_la_sala(s)
	ok(Game.unit_by_id(s, "vera") != null and Game.on_map(Game.unit_by_id(s, "vera")), "llega a la sala")
	# y si caen los cuatro del carro
	s = nueva()
	for id in s.carro.gente: Game._kill(s, Game.unit_by_id(s, id), [], "combat")
	ok(s.result == "retreat" and s.reason == "carro", "si caen todos los del carro, se pierde la antesala")
	ok(Game.legado(s).perdidos.has("tunel") if Game.legado(s).has("perdidos") else true, "y queda anotada")


# Las casillas libres que tocan alguna de la boca del perforador.
static func junto_a_la_boca(s: Dictionary) -> Array:
	var out := []
	for b in Game.mouth_tiles(s):
		for j in range(4):
			var p := [b[0] + Game.DIR_X[j], b[1] + Game.DIR_Y[j]]
			if not out.has(p) and Game.walkable(s, p[0], p[1]) and Game.unit_at(s, p[0], p[1]) == null: out.append(p)
	return out


func revisar_perforador() -> void:
	var s := nueva()
	a_la_sala(s)
	sin_enjambre(s)
	var m: Dictionary = Game.unit_by_id(s, "mayor")
	ok(m.x == 23 and m.y == 8 and s.mayor.x == 21, "está contra la puerta, con la cabeza delante")
	ok(s.tiles[7][20] == "!" and Game.floor_at(s, 20, 7) == ",", "su cuerpo ocupa tres por tres")
	var boca := Game.mouth_tiles(s)
	ok(boca == [[23, 8], [23, 7], [23, 9]], "y su boca, las tres casillas de adelante: %s" % [boca])
	ok(boca.all(func(b): return is_same(Game.unit_at(s, b[0], b[1]), m) and is_same(Game.occupancy(s).get(Game.key(b[0], b[1])), m)), "nadie más puede pararse ahí")
	var d: Dictionary = poner(s, "dante", 23, 6)
	ok(Game.targets_from(s, d, 23, 6).is_empty(), "con la coraza cerrada no se lo puede atacar")
	# golpea la puerta
	var antes: int = s.puerta.hp
	var ev: Array = Game.end_phase(s)
	ok(s.puerta.hp == antes - 1 and evento(ev, "ram_door") != null, "si no hay a quién seguir, golpea la puerta")
	Game.end_phase(s)
	sin_enjambre(s)

	# la carnada detrás de una columna
	s = nueva()
	a_la_sala(s)
	sin_enjambre(s)
	m = Game.unit_by_id(s, "mayor")
	d = poner(s, "dante", 11, 12)
	var c: Dictionary = poner(s, "clara", 8, 13)
	ok(Game.commands_at(s, c).cebo.has(d), "Clara puede rociar a Dante")
	Game.act_lure(s, c, d)
	ok(is_same(Game.prey_of_mayor(s), d), "y el perforador lo va a seguir")
	var p := Game.charge_plan(s, d)
	ok(p.choque.size() == 3 and p.choque[0] == "columna" and p.choque[1] == 12 and p.choque[2] == 11 and p.aturde and not p.pega, "con la columna en medio, se estrella")
	var vida: int = m.hp
	var vd: int = d.hp
	var abiertas := Game.open_breaches(s).size()
	ev = Game.end_phase(s)
	ok(evento(ev, "crash") != null and m.hp == vida - 14 and d.hp == vd, "pierde 14 y a Dante no le hace nada")
	ok(s.tiles[11][12] == ";" and s.columnas[3].get("rota", false), "la columna se derrumba")
	ok(Game.open_breaches(s).size() == abiertas + 1, "y raja el casco")
	ok(not m.coraza and m.stun > 0, "queda aturdido con la garganta a la vista")
	Game.end_phase(s)
	sin_enjambre(s)
	ok(not m.coraza, "sigue así todo el turno de la tripulación")
	boca = Game.mouth_tiles(s)
	ok(boca.size() == 3, "la boca queda a la vista, en sus tres casillas: %s" % [boca])
	var lados := junto_a_la_boca(s)
	ok(lados.size() >= 4, "se le llega por varios lados: %s" % [lados])
	for b in boca:                              # en cualquiera de las tres se le puede pegar
		var alguno: bool = lados.any(func(p): return absi(p[0] - b[0]) + absi(p[1] - b[1]) == 1)
		ok(alguno, "a la casilla %s se le llega" % [b])
	for l in lados:
		poner(s, "dante", l[0], l[1])
		var blancos := Game.targets_from(s, d, d.x, d.y)
		ok(blancos == [m], "desde %s se lo ataca, y es uno solo" % [l])
		var en := Game.aim_at(s, d, m, d.x, d.y)
		ok(boca.has(en) and absi(en[0] - d.x) + absi(en[1] - d.y) == 1, "y se le pega a la casilla de la boca que queda al lado: %s" % [en])
	var lanza: Dictionary = poner(s, "maidana", lados[0][0], lados[0][1])
	var hacia := Game.aim_at(s, lanza, m, lanza.x, lanza.y)
	ok(Game.pierce_hits(s, lanza, m, lanza.x, lanza.y).filter(func(g): return is_same(g.u, m)).size() == 1, "la lanza que atraviesa le pega una sola vez: %s" % [hacia])
	poner(s, "maidana", 1, 1)
	poner(s, "dante", lados[0][0], lados[0][1])
	var f := Game.forecast(s, d, m)
	ok(f.out.dmg > 0 and f.back == null, "y no contesta")
	vida = m.hp
	Game.act_attack(s, d, m)
	ok(m.hp < vida, "y pierde vida")
	ev = Game.end_phase(s)
	ok(m.coraza and evento(ev, "boss_up") != null and evento(ev, "charge") == null, "al final del turno se repone, sin embestir")

	# sin nada en medio, lo alcanza
	s = nueva()
	a_la_sala(s)
	sin_enjambre(s)
	d = poner(s, "dante", 10, 8)
	d["senuelo"] = true
	poner(s, "nico", 15, 8)
	p = Game.charge_plan(s, d)
	ok(p.choque.is_empty() and p.pega and p.pasa == ["nico"], "sin nada en medio, lo alcanza y se lleva a quien se cruce")
	vd = d.hp
	var vn: int = Game.unit_by_id(s, "nico").hp
	Game.end_phase(s)
	ok(d.hp == vd - 14 and Game.unit_by_id(s, "nico").hp == vn - 8, "14 al rociado y 8 al que se cruzó")
	ok(Game.unit_by_id(s, "mayor").coraza, "y no queda aturdido")
	var vistos := {}
	for u in s.units:
		if not Game.on_map(u): continue
		ok(not vistos.has(Game.key(u.x, u.y)), "nadie queda encima de otro")
		ok(u.has("coraza") or not Game.mouth_tiles(s).has([u.x, u.y]), "ni debajo de la boca")
		vistos[Game.key(u.x, u.y)] = true
	# la burbuja para el golpe
	s = nueva()
	a_la_sala(s)
	sin_enjambre(s)
	d = poner(s, "dante", 10, 8)
	d["senuelo"] = true
	d["burbuja"] = 1
	vd = d.hp
	Game.end_phase(s)
	ok(d.hp == vd, "la burbuja para la embestida")

	# la espuma también, y pega menos; el carro, igual que una columna
	s = nueva()
	a_la_sala(s)
	sin_enjambre(s)
	c = poner(s, "clara", 9, 8)
	Game.act_foam(s, c, 12, 8)
	d = poner(s, "dante", 10, 8)
	d["senuelo"] = true
	m = Game.unit_by_id(s, "mayor")
	vida = m.hp
	Game.end_phase(s)
	ok(m.hp == vida - 8 and not m.coraza and s.chicle.is_empty(), "contra la espuma pierde 8, queda aturdido y la pared se va")
	s = nueva()
	a_la_sala(s)
	sin_enjambre(s)
	d = poner(s, "dante", 0, 8)
	d["senuelo"] = true
	m = Game.unit_by_id(s, "mayor")
	vida = m.hp
	Game.end_phase(s)
	ok(m.hp == vida - 14 and s.tiles[8][3] == ",", "contra el carro pierde 14, y del carro no queda nada")
	# desde muy cerca no alcanza a aturdirse
	s = nueva()
	a_la_sala(s)
	sin_enjambre(s)
	Game._poner_mayor(s, 14, 9, [-1, 0])
	d = poner(s, "dante", 11, 12)
	d["senuelo"] = true
	p = Game.charge_plan(s, d)
	ok(p.choque.size() == 3 and not p.aturde, "sin carrera, rompe la columna y no se aturde")

	# si el choque lo mata, la columna cae pero el casco no se raja: ya no habría cuándo sellarlo
	for vivo in [true, false]:
		s = nueva()
		a_la_sala(s)
		sin_enjambre(s)
		m = Game.unit_by_id(s, "mayor")
		m.hp = 15 if vivo else 14
		var detras = null
		for col in s.columnas:                     # detrás de alguna columna hay dónde pararse para que se estrelle
			for lugar in [[int(col.x) - 1, int(col.y)], [int(col.x) - 2, int(col.y)]]:
				var prueba: Dictionary = poner(s, "dante", lugar[0], lugar[1])
				p = Game.charge_plan(s, prueba)
				if detras == null and not p.choque.is_empty() and str(p.choque[0]) == "columna" and p.aturde: detras = [lugar[0], lugar[1]]
		ok(detras != null, "hay una columna contra la que se estrella")
		var rajas: int = Game.open_breaches(s).size()
		var u: Dictionary = poner(s, "dante", detras[0], detras[1])
		u["senuelo"] = true
		ev = Game.end_phase(s)
		ok(evento(ev, "crash") != null and s.columnas.filter(func(col): return col.get("rota", false)).size() == 1, "se estrella y la columna cae")
		ok(m.alive == vivo and (s.result == null) == vivo, "con %d de vida, %s" % [15 if vivo else 14, "aguanta el choque" if vivo else "muere del choque"])
		ok(Game.open_breaches(s).size() == rajas + (1 if vivo else 0) and (evento(ev, "crack") != null) == vivo, "y se abre la grieta" if vivo else "y no se abre ninguna grieta")

	# termina
	s = nueva()
	a_la_sala(s)
	m = Game.unit_by_id(s, "mayor")
	m.hp = 70
	ev = []
	Game._check_result(s, ev)
	ok(evento(ev, "fury") != null and s.flags.furia, "con media vida se enfurece")
	ev = []
	Game._check_result(s, ev)
	ok(evento(ev, "fury") == null, "una sola vez")
	var quedan := enjambre(s)
	var debajo: Array = s.mayor.bajo.keys()
	s.mayor["choques"] = 1
	ev = []
	Game._kill(s, m, ev, "combat")
	ok(s.result == null and not quedan.is_empty() and evento(ev, "boss_fell") != null and evento(ev, "boss_fell").quedan == quedan.size(), "si cae y queda enjambre, la batalla sigue")
	ok(debajo.all(func(k): return s.tiles[Game.key_y(int(k))][Game.key_x(int(k))] == ",") and Game.mouth_tiles(s).is_empty(), "su cuerpo deja libre el piso")
	Game._abrir_grieta(s, 3, 0, [])
	s.breaches[-1].desde = int(s.turn) - int(s.breaches[-1].every)
	ev = []
	Game._entran_por_las_grietas(s, ev)
	ok(ev.is_empty() and enjambre(s).size() == quedan.size(), "y no llega nadie más, ni por el túnel ni por las grietas")
	for u in quedan.slice(1): Game._kill(s, u, [], "combat")
	ok(s.result == null, "falta uno")
	Game._kill(s, quedan[0], [], "combat")
	ok(s.result == "victory" and s.reason == "mayor", "con la sala limpia, se gana")
	ok(int(Game.legado(s).choques) == 1, "y queda anotado cuántas veces se estrelló")
	s = nueva()
	a_la_sala(s)
	for u in enjambre(s): Game._kill(s, u, [], "combat")
	ok(s.result == null, "limpiar la sala no alcanza")
	Game._kill(s, Game.unit_by_id(s, "mayor"), [], "combat")
	ok(s.result == "victory", "y si cae último, se gana ahí mismo")


# La puerta de la bodega acaba de ceder, con todos adentro y sin enjambre.
static func puerta_vencida(ev: Array = [], legado = null) -> Dictionary:
	var s := nueva(1, legado)
	a_la_sala(s)
	sin_enjambre(s)
	s.breaches = []
	for u in s.units:
		if u.get("reserva", false):              # quien fue por refuerzos ya volvió, con quien fue a buscar
			Game._llegan_los_refuerzos(s, [])
			break
	s.puerta.hp = 1
	ev.append_array(Game.end_phase(s))
	Game.end_phase(s)
	sin_enjambre(s)
	return s


static func sacar(s: Dictionary, u: Dictionary) -> Array:
	poner(s, u.id, 3, 16)
	return Game.act_escape(s, u)


# La puerta vencida: la cuenta para salir, quién queda adentro, y el capitán que la frena.
func revisar_antesala() -> void:
	var ev := []
	var s := puerta_vencida(ev)
	var m: Dictionary = Game.unit_by_id(s, "mayor")
	ok(s.result == null and Game.opening(s) == "cuenta" and int(s.apertura.quedan) == 5 and evento(ev, "opening") != null, "si cede la puerta, empieza una cuenta de cinco turnos")
	ok(Game.floor_at(s, 24, 8) == "," and s.tiles[8][28] == "[" and s.mayor.x == 25 and s.mayor.y == 8 and m.x == 27 and s.mayor.dir == [1, 0], "el perforador atraviesa la puerta con la cabeza y queda trabado: %s" % [[m.x, m.y, s.mayor.x, s.mayor.dir]])
	ok(Game.mouth_tiles(s).is_empty() and Game.prey_of_mayor(s) == null, "sin boca a la que pegarle, y sin seguir a nadie")
	ok(s.tiles[16][3] == "Ë" and s.tiles[16][4] == "Ë" and Game.walkable(s, 3, 16) and Game.is_exit(s, 3, 16), "la compuerta de servicio queda abierta")
	var bicho: Dictionary = Game.unit_by_id(s, "dante").duplicate(true)
	bicho.merge({"id": "bicho", "team": "enemy", "x": 3, "y": 15, "sx": 3, "sy": 15}, true)
	bicho.erase("moved")
	s.units.append(bicho)
	ok(not Game.reachable(s, bicho).values().any(func(n): return s.tiles[n.y][n.x] == "Ë"), "el enjambre no la pisa")
	s.units.erase(bicho)
	var adentro := nuestros(s)
	ok(adentro.size() >= 6 and Game.still_in_hall(s).size() == adentro.size(), "están todos adentro: %d" % adentro.size())
	var d: Dictionary = poner(s, "dante", 3, 16)
	ok(Game.commands_at(s, d).escape and not Game.can_stop_opening(s, d), "desde ahí cualquiera sale, y solo el capitán la frena")
	var c: Dictionary = poner(s, "quiroga", 4, 16)
	ok(Game.can_stop_opening(s, c), "él sí, si queda alguien adentro")

	# salen todos: se abre enseguida, sin muertos
	var t: Dictionary = s.duplicate(true)
	for u in nuestros(t): ev = sacar(t, u)
	ok(t.result == "retreat" and t.reason == "bodega" and Game.opening(t) == "abierta" and evento(ev, "hall_open") != null and t.apertura.muertos.is_empty(), "si salen todos, se abre sin nadie adentro")
	var l: Dictionary = Game.legado(t)
	ok(l.antesala == {"abierta": true, "muertos": [], "pudo": true} and l.salas.has("tunel") and l.caidos.is_empty(), "y queda anotado que el capitán la pudo frenar: %s" % [l.antesala])
	ok(not l.has("choques"), "sin contar choques")
	ok(not str(l.porques).contains("antesala"), "nadie pierde lealtad por la sala")

	# queda gente adentro
	t = s.duplicate(true)
	sacar(t, Game.unit_by_id(t, "quiroga"))
	sacar(t, Game.unit_by_id(t, "ibarra"))
	ok(t.result == null and t.apertura.get("salio", false), "el capitán salió, y la cuenta sigue")
	for i in 4:
		sin_enjambre(t)
		ok(int(t.apertura.quedan) == 5 - i and t.result == null, "faltan %d" % int(t.apertura.quedan))
		pasar(t)
	sin_enjambre(t)
	var quedaban := Game.still_in_hall(t).map(func(u): return u.id)
	ev = Game.end_phase(t)
	ok(t.result == "retreat" and t.reason == "bodega" and evento(ev, "hall_open").ids == quedaban and quedaban.size() == adentro.size() - 2, "al quinto turno se abre, con %d adentro" % quedaban.size())
	ok(quedaban.all(func(id): return not Game.unit_by_id(t, id).alive and Game.unit_by_id(t, id).get("vacio", false)), "y se los lleva el vacío")
	ok(ev.filter(func(e): return e.t == "result").size() == 1 and ev[-1].t == "result", "el final llega después de todos")
	l = Game.legado(t)
	ok(l.antesala.pudo and l.antesala.muertos == quedaban and l.caidos.filter(func(x): return str(x.get("como", "")) == "antesala").size() == quedaban.size(), "queda anotado quiénes: %s" % [l.antesala])
	ok(int(l.prestigio) == -1, "el capitán pierde prestigio por la sala")
	ok(str(l.porques.ibarra).contains("antesala"), "y a quien queda le baja la lealtad: %s" % [l.porques.ibarra])

	# el enjambre que quedaba no le suma a nadie, y el perforador tampoco
	ok(ev.all(func(e): return e.t != "xp") and not Game.unit_by_id(t, "mayor").alive, "nadie gana experiencia por lo que se llevó el vacío")

	# el capitán también puede quedar adentro
	t = s.duplicate(true)
	sacar(t, Game.unit_by_id(t, "ibarra"))
	Game._se_abre_la_antesala(t, [])
	ok(t.result == "retreat" and not Game.legado(t).antesala.pudo and not Game.unit_by_id(t, "quiroga").alive, "si queda él, la campaña sigue sin capitán, y no hay nada que reprocharle")
	t = s.duplicate(true)
	Game._se_abre_la_antesala(t, [])
	ok(t.result == "defeat" and t.reason == "todos", "si no salió nadie, se pierde")
	t = s.duplicate(true)
	Game._kill(t, Game.unit_by_id(t, "quiroga"), [], "combat")
	ok(not nuestros(t).any(func(u): return Game.can_stop_opening(t, u)), "muerto el capitán, no la frena nadie")
	t = s.duplicate(true)
	for u in nuestros(t):
		if u.id != "quiroga": sacar(t, u)
	ok(t.result == null and not Game.can_stop_opening(t, Game.unit_by_id(t, "quiroga")), "ni se le pregunta si sale último")

	# la frena
	t = s.duplicate(true)
	poner(t, "dante", 3, 16)
	c = Game.unit_by_id(t, "quiroga")
	ev = Game.act_stop_opening(t, c)
	m = Game.unit_by_id(t, "mayor")
	ok(Game.opening(t) == "detenida" and int(t.apertura.quedan) == 4 and c.acted and t.tiles[16][3] == "}" and t.tiles[16][4] == "}", "la frena: la compuerta se cierra")
	ok(evento(ev, "opening_stop").mueve.size() == 2 and c.y == 15 and Game.unit_by_id(t, "dante").y == 15, "y quien estaba en el umbral vuelve a entrar: %s" % [evento(ev, "opening_stop").mueve])
	var carne: Array = Game.mouth_tiles(t)
	ok(carne.size() >= 5 and carne.all(func(k): return t.tiles[k[1]][k[0]] == "!") and carne.any(func(k): return k[1] == 7) and carne.any(func(k): return k[1] == 9), "se le ve la carne a los dos costados: %s" % [carne])
	ok(not m.coraza, "y se le puede pegar")
	var g: Dictionary = poner(t, "dante", carne[0][0], 6)
	ok(Game.targets_from(t, g, g.x, g.y).any(func(o): return o.id == "mayor"), "desde el costado")
	var hp: int = m.hp
	ev = Game.act_attack(t, g, m)
	ok(not ev.any(func(e): return e.t == "attack" and str(e.get("by", "")) == "mayor"), "sin que devuelva el golpe")
	# cada quien con su arma, desde cada casilla en que se lo ofrecen: el pronóstico tiene que decir
	# cuánto daño le hace, y cuando pega, sacárselo. La lanza de Maidana, además, no sigue de largo
	for quien in nuestros(t):
		var r := t.duplicate(true)
		var v: Dictionary = Game.unit_by_id(r, quien.id)
		if Game.weapon_of(v) == null: continue
		var desde := []
		for y in range(1, 16):
			for x in range(1, 24):
				if Game.walkable(r, x, y) and (Game.unit_at(r, x, y) == null or Game.unit_at(r, x, y).id == v.id) and Game.targets_from(r, v, x, y).any(func(o): return o.id == "mayor"): desde.append([x, y])
		var mm: Dictionary = Game.unit_by_id(r, "mayor")
		var mal := desde.filter(func(k): return Game.forecast(r, v, mm, k[0], k[1]).out == null or Game.forecast(r, v, mm, k[0], k[1]).out.dmg <= 0)
		ok(desde.size() >= 4 and mal.is_empty(), "%s le hace daño desde las %d casillas en que lo alcanza%s" % [v.name, desde.size(), "" if mal.is_empty() else ", menos desde %s" % [mal]])
		v.x = desde[0][0]
		v.y = desde[0][1]
		var antes: int = mm.hp
		for i in 12:                                    # con doce golpes, alguno acierta
			v.acted = false
			Game.act_attack(r, v, mm)
		ok(mm.hp < antes, "y al pegarle se lo saca: de %d a %d" % [antes, mm.hp])
	for i in 5:
		sin_enjambre(t)
		if t.result != null: break
		ok(not Game.unit_by_id(t, "mayor").coraza and int(t.apertura.quedan) == (4 if i == 0 else 5 - i), "turno %d: sigue abierto, y a la pared le quedan %d" % [i, int(t.apertura.quedan)])
		pasar(t)
	ok(t.result == "defeat" and t.reason == "pared", "si tira la pared, se pierde: %s" % [t.reason])
	t = s.duplicate(true)
	Game.act_stop_opening(t, Game.unit_by_id(t, "quiroga"))
	t.units.append(bicho.duplicate(true))
	Game._kill(t, Game.unit_by_id(t, "mayor"), [], "combat")
	ok(t.result == null and Game.opening(t) == "salvada", "si lo matan antes, falta limpiar la sala")
	Game.end_phase(t)
	ok(t.result == null, "sin más cuenta")
	Game._kill(t, Game.unit_by_id(t, "bicho"), [], "combat")
	l = Game.legado(t)
	ok(t.result == "victory" and l.antesala == {"rota": true} and not l.salas.has("tunel") and not l.has("choques"), "y la sala se salva, con la puerta rota: %s" % [l.antesala])
	ok(hp > 0, "")

	# guardar y seguir en medio de la cuenta
	t = JSON.parse_string(JSON.stringify(s))
	t = Data.ints(t)
	Game._se_abre_la_antesala(t, [])
	ok(t.apertura.muertos.size() == adentro.size(), "se puede guardar en medio de la cuenta")

	# si cede con el carro todavía en el túnel, no había nadie en la sala
	s = nueva()
	s["puerta"] = {"hp": 0, "max": 7, "x": 24, "y": 8}
	Game._check_result(s, [])
	l = Game.legado(s)
	ok(s.result == "retreat" and s.reason == "bodega" and l.antesala == {"abierta": true, "muertos": [], "pudo": false} and l.caidos.is_empty(), "si cede antes de llegar, se abre vacía, y no hubo nada que frenar: %s" % [l.antesala])
	ok(l.grietas == 1 and l.de == "tunel", "y el legado dice cuántas grietas quedaron")
	ok(Game.create_game(Data.chapter("chapter_nave3"), 1, l) != null, "con el que se puede seguir")


# Más enjambre, aunque se sellen todas las grietas: lo que persigue al carro y lo que entra
# por la boca del túnel.
# El cuerpo entero, tendido detrás de la cabeza: el mismo largo en el túnel y en la sala.
func revisar_cuerpo() -> void:
	var s := nueva()
	a_la_sala(s)
	ok(s.mayor.cola.size() == 10 and s.mayor.cola[0] == [21, 8] and s.mayor.cola[9] == [12, 8], "arranca tendido desde la puerta: %s" % [s.mayor.cola])
	ok(s.tiles[7][15] == "!" and s.tiles[9][15] == "!" and s.tiles[8][12] == "!" and s.tiles[7][13] == "," and s.tiles[8][11] == ",", "tres casillas de ancho, y una donde se afina")
	ok(not Game.walkable(s, 16, 8), "no se pasa por encima")
	# corre a cualquier lado de la sala: siempre entero, sin nadie debajo, con la boca libre y
	# sin quebrarse (en un rincón, encerrado contra sí mismo, puede no haber otra)
	var codos := 0
	for semilla in range(60):
		s = nueva(semilla)
		a_la_sala(s)
		for vez in range(5):
			var m: Dictionary = Game.unit_by_id(s, "mayor")
			m.coraza = true
			m.hp = 150
			for u in nuestros(s): u.hp = u.maxhp
			var quien: Dictionary = nuestros(s)[(semilla + vez) % nuestros(s).size()]
			var libres := []
			for y in range(s.h): for x in range(s.w):
				if Game.walkable(s, x, y) and Game.unit_at(s, x, y) == null and not Game.mouth_tiles(s).has([x, y]): libres.append([x, y])
			var c: Array = libres[(semilla * 37 + vez * 101) % libres.size()]
			quien.x = c[0]
			quien.y = c[1]
			var ev := []
			if vez == 4: Game._va_a_la_puerta(s, m, ev)
			else: Game._embiste(s, m, quien, Game.charge_plan(s, quien), ev)
			if s.result != null: break
			var largo := 0.0
			for i in range(1, s.mayor.cola.size()): largo += Game._tramo(s.mayor.cola[i - 1], s.mayor.cola[i])
			var bien: bool = s.mayor.cola[0] == [int(s.mayor.x), int(s.mayor.y)] and s.units.all(func(u): return not Game.on_map(u) or u.id == "mayor" or s.tiles[u.y][u.x] != "!")
			var boca: bool = Game.mouth_tiles(s).all(func(b): return s.tiles[b[1]][b[0]] != "!")
			var c0: Array = s.mayor.cola              # la cabeza no queda torcida: el cuerpo dobla de a poco
			var rumbo: Array = [-int(s.mayor.dir[0]), -int(s.mayor.dir[1])]
			for i in range(1, c0.size()):
				var va := [signi(int(c0[i][0]) - int(c0[i - 1][0])), signi(int(c0[i][1]) - int(c0[i - 1][1]))]
				if Game._dobla(rumbo, va) > 1:
					codos += 1
					if i < 3: ok(false, "semilla %d, vez %d: el cuerpo dobla de golpe en %d: %s mira %s" % [semilla, vez, i, c0, s.mayor.dir])
				rumbo = va
			if largo < Game.CUERPO or not bien or not boca:
				ok(false, "semilla %d, vez %d: largo %.1f, sin nadie debajo %s, boca libre %s: %s mira %s" % [semilla, vez, largo, bien, boca, s.mayor.cola, s.mayor.dir])
				break
		ok(true, "")
	ok(codos <= 3, "el cuerpo casi nunca dobla de golpe: %d veces en 300 carreras" % codos)


func revisar_acoso() -> void:
	var s := nueva()
	sin_enjambre(s)
	for b in s.breaches: b.open = false
	s.rastro = []
	s.carro.x = 12
	var clases := {}
	for i in range(5):
		var ev := []
		Game._persiguen(s, ev)
		var n = evento(ev, "spawn")
		ok(n != null and ev.size() == 1 and int(n.x) < 12 and int(n.x) >= 12 - 4 - 3, "cada turno aparece uno detrás del carro, a la vista: %s" % [n])
		clases[Game.unit_by_id(s, n.id).cls] = true
		s.turn += 1
	ok(clases.has("mosquito") and clases.has("cortador") and clases.has("roedor"), "mosquitos, y también cortadores y roedores")
	for i in range(8): Game._persiguen(s, [])
	ok(enjambre(s).size() == int(s.spawn.max), "hasta que hay %d a la vez" % s.spawn.max)
	# en la sala, uno por turno, y cada dos turnos uno más
	s = nueva()
	a_la_sala(s)
	sin_enjambre(s)
	for b in s.breaches: b.open = false
	for par in [[20, 2], [21, 1]]:
		s.turn = par[0]
		var ev := []
		Game._entran_por_las_grietas(s, ev)
		ok(ev.filter(func(e): return e.t == "spawn").size() == par[1], "por la boca del túnel, en el turno %d entran %d" % par)
	s.flags["furia"] = true
	var otra := []
	s.turn = 22
	Game._entran_por_las_grietas(s, otra)
	ok(otra.filter(func(e): return e.t == "spawn").size() == 3, "y con furia, uno más")
	# con poca gente, menos
	s = nueva(1, legado_con(["greta", "noemi", "maidana"]))
	ok(s.flags.get("pocos", false) and int(s.acoso.every) == 3, "con seis, los persigue uno cada tres turnos")
	s = nueva(1, legado_con(["greta", "noemi", "maidana", "ibarra"]))
	ok(not s.has("acoso") if s.units.filter(func(u): return u.team == "player").size() <= 4 else s.has("acoso"), "con cuatro, ninguno")


func revisar_mosquitos() -> void:
	var s := nueva()
	a_la_sala(s)
	sin_enjambre(s)
	Game._nace(s, "mosquito", [9, 7], [], {})
	var m: Dictionary = enjambre(s)[0]
	m.hp = 2
	var d: Dictionary = poner(s, "dante", 8, 7)
	d.def = 0
	var ev := []
	for i in range(30):
		m.hp = 2
		d.hp = d.maxhp
		var ds: String = d.weapon if d.has("weapon") else ""
		ev = Game.act_attack(s, m, d)
		if evento(ev, "drain_hp") != null: break
		if not m.alive:
			m.alive = true
		m.acted = false
		if ds == "": pass
	ok(evento(ev, "drain_hp") != null, "con cada mordida se cura")
	m.alive = true
	m.hp = 2
	d["burbuja"] = 1
	m.acted = false
	ev = Game.act_attack(s, m, d)
	ok(evento(ev, "drain_hp") == null, "contra la burbuja no saca nada")
	# vuela por encima de los demás
	s = nueva()
	a_la_sala(s)
	sin_enjambre(s)
	for u in nuestros(s): u.y = 15 if u.id != "dante" else 1
	poner(s, "dante", 2, 9)
	poner(s, "nico", 1, 9)
	Game._nace(s, "mosquito", [0, 9], [], {})
	poner(s, "greta", 0, 8)
	m = enjambre(s)[0]
	ok(Game.reachable(s, m).values().any(func(n): return n.x > 2), "pasa por encima de quien le corte el paso")
	# todos van tras el rociado
	s = nueva()
	a_la_sala(s)
	sin_enjambre(s)
	d = poner(s, "dante", 12, 14)
	d["senuelo"] = true
	poner(s, "nico", 14, 2)
	Game._nace(s, "mosquito", [15, 2], [], {})
	m = enjambre(s)[0]
	var plan := AI.plan_enemy(s, m)
	ok(absi(plan.x - 12) + absi(plan.y - 14) < absi(15 - 12) + absi(2 - 14), "aunque tenga a otro al lado, va tras el rociado")


func revisar_guardar() -> void:
	var s := jugar(5, null)
	ok(s.result != null, "el bot termina la partida")
	s = nueva(3)
	for i in range(4):
		turno(s)
		enemigos(s)
	var copia: Dictionary = Data.ints(JSON.parse_string(JSON.stringify(s)))
	for i in range(8):
		if s.result != null: break
		turno(s)
		enemigos(s)
		turno(copia)
		enemigos(copia)
	ok(JSON.stringify(Data.ints(JSON.parse_string(JSON.stringify(s)))) == JSON.stringify(Data.ints(JSON.parse_string(JSON.stringify(copia)))), "una partida guardada sigue igual que la original")
	ok(s.parte == "sala", "y ya pasó a la sala")


func _init() -> void:
	var n := 0
	var ver := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("ver="): ver = a.substr(4)
		elif a.begins_with("caso="): caso = a.substr(5)
		elif a.begins_with("suben="): suben_al_carro = Array(a.substr(6).split(","))
		elif a.begins_with("con="): cambios = Array(a.substr(4).split(",")).map(func(c): return [c.split(":")[0], int(c.split(":")[1])])
		elif a.begins_with("parte="):
			parte = int(a.substr(6).split("/")[0])
			partes = int(a.substr(6).split("/")[1])
		else: n = int(a)
	if n == 0 and partes == 1:
		revisar_quien_va()
		revisar_carro()
		revisar_el_camino()
		revisar_persecucion()
		revisar_grietas()
		revisar_parches()
		revisar_excavado()
		revisar_espuma()
		revisar_la_sala()
		revisar_perforador()
		revisar_antesala()
		revisar_cuerpo()
		revisar_acoso()
		revisar_mosquitos()
		revisar_guardar()
	if n > 0:
		medir(n, ver, null, "entera")
		medir(n, ver, legado_con(["greta"]), "sin Greta")
		medir(n, ver, legado_con(["noemi"]), "sin Noemí")
		medir(n, ver, legado_con(["ibarra"]), "sin Ibarra")
		medir(n, ver, legado_con(["clara"]), "sin Clara")
		medir(n, ver, legado_con(["greta", "clara"]), "sin Greta ni Clara")
		medir(n, ver, legado_con(["greta", "clara", "quiroga"]), "sin Greta, Clara ni Quiroga")
		medir(n, ver, con_oficio(legado_con(["greta", "clara"])), "sin Greta ni Clara, y Nico con el oficio")
		medir(n, ver, legado_con(["ibarra", "maidana"]), "sin Ibarra ni Maidana")
		medir(n, ver, legado_con(["greta", "noemi", "quiroga"]), "sin Greta, Noemí ni Quiroga")
		medir(n, ver, legado_con(["greta", "noemi", "maidana", "ibarra"]), "con cuatro")
	print("%d comprobaciones, %d fallas" % [pruebas, fallas])
	quit(1 if fallas > 0 else 0)
