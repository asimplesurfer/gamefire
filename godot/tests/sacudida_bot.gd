extends RefCounted
# Un bot que juega «La sacudida», para medir la dificultad y para que las pruebas recorran partidas
# enteras. No es brillante: elige hacia qué lado girar según qué racimo puede bajar, manda a alguien a
# la manivela de esa punta, pelea con los demás y, el turno en que la nave gira, los saca del pozo.
#
#   -- medir 6             6 partidas de cada caso (ver CASOS)
#   -- medir 6 parte=0/2   solo esa parte de los casos
#   -- medir 1 ver=0       cuenta cómo va la primera del caso 0

const Game = preload("res://src/core/game.gd")
const AI = preload("res://src/core/ai.gd")
const Cruz = preload("res://src/core/cruz.gd")
const Data = preload("res://src/data/data.gd")
const CAPITULO := "chapter_sacudida"
const TOPE := 45

const CASOS := [
	{"que": "los doce", "vivos": []},
	{"que": "ocho", "vivos": ["quiroga", "ibarra", "greta", "nico", "maidana", "dante", "clara", "robles"]},
	{"que": "seis", "vivos": ["quiroga", "ibarra", "greta", "nico", "maidana", "noemi"]},
	{"que": "cuatro", "vivos": ["quiroga", "ibarra", "nico", "maidana"]},
	{"que": "dos fuertes", "vivos": ["quiroga", "ibarra"]},
	{"que": "cuatro sin Ibarra", "vivos": ["quiroga", "noemi", "nico", "dante"]},
	{"que": "el capitán solo", "vivos": ["quiroga"]},
	{"que": "los doce, al tuntún", "vivos": [], "torpe": true},
	{"que": "los doce, sin compuertas", "vivos": [], "bruto": true}
]


static func medir(args: PackedStringArray) -> void:
	var n := 6
	var parte := 0
	var partes := 1
	var ver := -1
	var prueba := {}
	for i in range(args.size()):
		if args[i] == "medir" and i + 1 < args.size(): n = int(args[i + 1])
		elif args[i].begins_with("parte="):
			parte = int(args[i].get_slice("=", 1).get_slice("/", 0))
			partes = int(args[i].get_slice("/", 1))
		elif args[i].begins_with("ver="): ver = int(args[i].get_slice("=", 1))
		elif args[i].begins_with("pide="): prueba["pide"] = args[i].get_slice("=", 1).split_floats(",")      # con otros números, para comparar
		elif args[i].begins_with("turno="): prueba["turno"] = int(args[i].get_slice("=", 1))
		elif args[i].begins_with("tope="): prueba["tope"] = int(args[i].get_slice("=", 1))
		elif args[i] == "cebo": prueba["cebo"] = true
		elif args[i].begins_with("cuida="): prueba["cuida"] = float(args[i].get_slice("=", 1))      # cuánto le importa no caerse
		elif args[i].begins_with("aguanta="): prueba["aguanta"] = int(args[i].get_slice("=", 1))
		elif args[i].begins_with("semilla="): prueba["semilla"] = int(args[i].get_slice("=", 1))
		elif args[i] == "dos": prueba["dos"] = true
		elif args[i].begins_with("gratis="): prueba["gratis"] = int(args[i].get_slice("=", 1))
		elif args[i].begins_with("vuelan="): prueba["vuelan"] = int(args[i].get_slice("=", 1))
		elif args[i].begins_with("max="): prueba["max"] = int(args[i].get_slice("=", 1))
	for c in range(CASOS.size()):
		if c % partes != parte or (ver >= 0 and c != ver): continue
		var caso: Dictionary = CASOS[c]
		var gana := 0
		var turnos := 0
		var vivos := 0
		var eran := 0
		var giros := 0
		var sueltos := 0
		var sale := 0
		var giro := 0
		var golpes := 0
		var cargas := []
		for j in range(prueba.get("semilla", 0), prueba.get("semilla", 0) + n):
			var s: Dictionary = Game.create_game(Data.chapter(CAPITULO), 100 + j)
			if not caso.vivos.is_empty(): s = _con(caso.vivos, 100 + j)
			s["bot"] = caso.merged({"cebo": prueba.has("cebo"), "cuida": prueba.get("cuida", 1.0), "dos": prueba.has("dos")})
			for r in s.racimos.size() if prueba.has("pide") else 0: s.racimos[r].pide = int(prueba.pide[r])
			if prueba.has("turno"): s.spawn.turno = prueba.turno
			if prueba.has("tope"): s.caida.tope = prueba.tope
			if prueba.has("max"): s.spawn.max = prueba.max
			if prueba.has("aguanta"): s.aguanta = prueba.aguanta
			if prueba.has("gratis"): s.caida.gratis = prueba.gratis
			if prueba.has("vuelan"): s.spawn.vuelan = prueba.vuelan
			eran = s.units.filter(func(u): return u.team == "player").size()
			jugar(s, func(_x): return [], ver >= 0 and n == 1)
			if s.result == "victory": gana += 1
			turnos += s.turn
			giros += s.giros
			giro += int(s.get("pierde_giro", 0))
			golpes += int(s.get("pierde_golpes", 0))
			sueltos += s.racimos.filter(func(r): return not r.vivo).size()
			sale += int(s.cuentas.get("afuera", 0))
			cargas.append(int(s.cuentas.get("de_carga", 0)))
			vivos += s.units.filter(func(u): return u.team == "player" and u.alive).size()
		print("    la compuerta que más se llevó, sin nadie nuestro: %s" % [cargas])
		print("%-26s gana %d/%d · turnos %.1f · giros %.1f · racimos %.1f · afuera %.1f · llegan %.1f de %d · vida: giros %d, golpes %d" % [caso.que, gana, n, float(turnos) / n, float(giros) / n, float(sueltos) / n, float(sale) / n, float(vivos) / n, eran, giro / n, golpes / n])


# La partida como si los demás hubieran muerto antes.
static func _con(ids: Array, semilla: int) -> Dictionary:
	var c: Dictionary = Data.chapter(CAPITULO).duplicate(true)
	c.units = c.units.filter(func(u): return u.team != "player" or u.id in ids)
	c.erase("stand")
	return Game.create_game(c, semilla)


static func jugar(s: Dictionary, revisar: Callable, ver: bool = false) -> Array:
	var mal := []
	while s.result == null and s.turn < TOPE:
		_turno(s, ver)
		if s.result != null: break
		mal.append_array(revisar.call(s))
		var antes := _vida(s)
		Game.end_phase(s)
		s["pierde_giro"] = int(s.get("pierde_giro", 0)) + antes - _vida(s)
		antes = _vida(s)
		mal.append_array(revisar.call(s))
		if s.result != null or s.phase != "enemy": break
		for e in AI.ai_order(s, "enemy"):
			if not Game.on_map(e) or s.result != null: continue
			var p := AI.plan_enemy(s, e)
			Game.move_unit(s, e, p.x, p.y)
			if p.action != null:
				var t = Game.unit_by_id(s, str(p.action.target))
				if t != null and Game.on_map(t): Game.act_attack(s, e, t)
			e.acted = true
		s["pierde_golpes"] = int(s.get("pierde_golpes", 0)) + antes - _vida(s)
		if s.result == null: Game.end_phase(s)
		mal.append_array(revisar.call(s))
		if not mal.is_empty(): break
	return mal


static func _vida(s: Dictionary) -> int:
	return s.units.reduce(func(n, u): return n + (int(u.hp) if u.team == "player" and u.alive else 0), 0)


static func _turno(s: Dictionary, ver: bool) -> void:
	_subir(s)
	var torpe: bool = s.get("bot", {}).get("torpe", false)
	var bruto: bool = s.get("bot", {}).get("bruto", false)
	var gente: Array = s.units.filter(func(u): return u.team == "player" and Game.on_map(u))
	# el timón
	if Game.pilot(s) == null and gente.size() > 2:
		for u in gente:
			if u.acted or Cruz.en_pared(u.y): continue
			var va = _ir(s, u, func(n): return Game.can_take_helm(s, u, n.x, n.y))
			if va == null: continue
			Game.move_unit(s, u, va.x, va.y)
			Game.act_take_helm(s, u)
			break
	var sueltos: bool = int(s.final) > 0
	var r_: Dictionary = s.get("rumbo_bot", {})       # lo decide una vez por giro
	if r_.is_empty() or int(r_.giros) != int(s.giros) or Game.pilot(s) == null:
		r_ = _elegir_lado(s, gente) if Game.pilot(s) != null else {"lado": int(s.lado), "sala": Game.next_down(s, int(s.lado))}
		r_["giros"] = int(s.giros)
		s["rumbo_bot"] = r_
	if Game.pilot(s) != null and not torpe: Game.act_steer(s, r_.lado)
	var abajo: int = r_.sala
	var falta: int = Game.roll_in(s)
	# quién va a la manivela: el que esté más cerca, aunque todavía no llegue
	if not sueltos and not torpe and not bruto and Game.cluster(s, abajo) != null and Game.cluster(s, abajo).vivo and not Game.hatch_open(s, abajo): _operar(s, gente, abajo)
	# y otro a la del otro costado, para poder elegir
	var otra: int = Game.next_down(s, -int(s.lado))
	if s.get("bot", {}).get("dos", false) and not sueltos and not torpe and not bruto and Game.cluster(s, otra) != null and Game.cluster(s, otra).vivo and not Game.hatch_open(s, otra): _operar(s, gente, otra)
	# la trampa: abrir la de abajo con bichos encima
	var fondo := Cruz.sala_en(0, s.giro)
	if not sueltos and not torpe and not bruto and Game.cluster(s, fondo) != null and Game.cluster(s, fondo).vivo and not Game.hatch_open(s, fondo) and Game.on_hatch(s, fondo).any(func(e): return e.team != "player"):
		for u in gente:
			if u.acted or not Game.on_map(u) or str(u.id) == s.piloto or Game.hatch_open(s, fondo): continue
			var va = _ir(s, u, func(n): return Game.tile_at(s, n.x, n.y) != "ă" and Game.cranks_near(s, n.x, n.y).any(func(m): return m.r == fondo))
			if va == null: continue
			if [va.x, va.y] != [u.x, u.y]: Game.move_unit(s, u, va.x, va.y)
			if not Game.on_hatch(s, fondo).any(func(e): return e.team == "player"): Game.act_hatch(s, u, fondo)
	if s.get("bot", {}).get("cebo", false) and falta == 2 and not sueltos: _cebo(s, gente)
	# cada uno, lo mejor que tenga a mano
	for vuelta in range(2):
		for u in gente:
			if u.acted or not Game.on_map(u) or str(u.id) == s.piloto or s.result != null: continue
			if s.compuertas.keys().any(func(r): return s.compuertas[r].por == str(u.id) and not s.compuertas[r].fija and Game.cluster(s, int(r)) != null and Game.cluster(s, int(r)).vivo):
				_pegar_desde(s, u)
				continue
			if Cruz.en_pared(u.y):
				if falta == 1 or sueltos: 
					_pegar_desde(s, u)
					continue
				Game.act_let_go(s, u)
				if not Game.on_map(u): continue
			_mejor(s, u, abajo, falta, sueltos, torpe)
	# la aguanta si alguno de los suyos se cae al espacio
	var i = Game.pilot(s)
	if i != null and Game.can_hold(s, i) and not Game.lost_if_ends(s).is_empty(): Game.act_hold(s, i)
	if ver:
		var en := s.units.filter(func(u): return u.team != "player" and Game.on_map(u)) as Array
		var donde := {}
		for e in en:
			var l := Cruz.lugar(e.x, e.y)
			var q := str(["abajo", "der", "arriba", "izq", "centro", "puerta", "puerta"][l[0]]) + ("*" if l[3] in Cruz.pasillo(s.giro) else "")
			donde[q] = str(donde.get(q, "")) + str(e.cls).left(1)
		print("  t%d %s→%s %s abiertas %s · %s · gente %s · %s" % [s.turn, s.salas[Cruz.sala_en(0, s.giro)].id.left(3), s.salas[Game.next_down(s, s.lado)].id.left(3), "GIRA" if Game.roll_in(s) == 1 else "", s.compuertas.keys(), s.racimos.map(func(c): return "%d/%d" % [c.lleva, c.pide]), gente.filter(func(u): return u.alive).map(func(u): return "%s%d" % [u.id.substr(0, 2), u.hp]), donde])


# El señuelo de Clara (o de Vera), en alguien que aguante, parado en el pasillo: el enjambre se le junta
# ahí, y al turno siguiente, que es cuando gira, se corre.
static func _cebo(s: Dictionary, gente: Array) -> void:
	var clara = null
	for u in gente:
		if not u.acted and Game.on_map(u) and u.cls in ["operadora", "radista"] and not Cruz.en_pared(u.y): clara = u
	if clara == null: return
	var libres := gente.filter(func(u): return not u.acted and Game.on_map(u) and not Cruz.en_pared(u.y) and str(u.id) != s.piloto and not is_same(u, clara) and u.hp > 12)
	libres.sort_custom(func(a, b): return a.hp + a.def * 3 > b.hp + b.def * 3)
	var pasillo: Array = Cruz.pasillo(s.giro)
	for u in libres.slice(0, 4):
		var mejor = null
		for n in Game.reachable(s, u, Game.occupancy(s)).values():
			if not Game.can_stop(Game.occupancy(s), u, n.x, n.y) or Cruz.en_pared(n.y): continue
			var l := Cruz.lugar(n.x, n.y)
			if l[3] != pasillo[1] or l[0] in [0, 2]: continue
			var v := 0.0
			for e in s.units:
				if e.team == "enemy" and Game.on_map(e) and e.cls != "mosquito" and Game.steps_to(s, n.x, n.y, e.x, e.y) <= int(e.mov) + 1: v += 1.0
			if mejor == null or v > mejor.v: mejor = {"v": v, "n": n}
		if mejor == null or mejor.v < 1.0: continue
		var de := [u.x, u.y]
		Game.move_unit(s, u, mejor.n.x, mejor.n.y)
		for n in Game.reachable(s, clara, Game.occupancy(s)).values():
			if not Game.can_stop(Game.occupancy(s), clara, n.x, n.y): continue
			if not Game.commands_at(s, clara, n.x, n.y).cebo.any(func(o): return is_same(o, u)): continue
			Game.move_unit(s, clara, n.x, n.y)
			Game.act_lure(s, clara, u)
			_pegar_desde(s, u)
			u.acted = true
			return
		u.x = de[0]
		u.y = de[1]


static func _subir(s: Dictionary) -> void:
	for u in s.units:
		if u.team != "player" or not u.alive: continue
		while not Game.skill_options(u).is_empty(): Game.pick_skill(s, u, Game.skill_options(u)[0])


# El que esté más cerca va a la manivela de esa sala: si llega, la abre; si está en otro piso, trepa.
static func _operar(s: Dictionary, gente: Array, r: int) -> void:
	var piso = null
	for m in s.manivelas:
		var p := Game.tile_of(s, m)
		if m.r == r and not Cruz.en_pared(p[1]): piso = p
	if piso == null: return
	var campo := Game.distance_field(s, [piso])
	var quien = null
	for u in gente:
		if u.acted or not Game.on_map(u) or str(u.id) == s.piloto: continue
		if Cruz.en_pared(u.y):
			if u.hp <= 6: continue
		var c := Cruz.cubo(u.x, u.y)
		var q: int = Cruz.lugar(u.x, u.y)[0]
		var d: int = (100 if q in [0, 2] else 0) + Cruz.lejos(u.x, u.y, piso[0], piso[1]) - (3 if Game.class_of(u).get("seals", false) or u.cls == "grumete" else 0) + (200 if u.hp < 8 else 0)
		if quien == null or d < quien.d: quien = {"u": u, "d": d}
	if quien == null: return
	var u: Dictionary = quien.u
	if Cruz.en_pared(u.y): Game.act_let_go(s, u)
	if not Game.on_map(u) or s.result != null: return
	var occ := Game.occupancy(s)
	var reach := Game.reachable(s, u, occ)
	var va = null
	var trepa: bool = Cruz.lugar(u.x, u.y)[0] in [0, 2]
	for n in reach.values():
		if not Game.can_stop(occ, u, n.x, n.y): continue
		var v: float = campo.get(Game.key(n.x, n.y), 99)
		if trepa:
			var e := Game.climbs_from(s, n.x, n.y)
			v = n.cost if (e.baja if Cruz.lugar(u.x, u.y)[0] == 2 else e.sube) != null else 50 + Cruz.lejos(n.x, n.y, 11, 5)
		if va == null or v < va.v: va = {"v": v, "n": n}
	if va == null: return
	Game.move_unit(s, u, va.n.x, va.n.y)
	if trepa:
		var e := Game.climbs_from(s, u.x, u.y)
		var a = e.baja if Cruz.lugar(u.x, u.y)[0] == 2 else e.sube
		if a != null: Game.act_climb(s, u, a)
	elif Game.cranks_near(s, u.x, u.y).any(func(m): return m.r == r): Game.act_hatch(s, u, r)
	else: _pegar_desde(s, u)
	u.acted = true


# Hacia dónde conviene: lo que recibiría cada racimo, menos la gente que se cae.
static func _elegir_lado(s: Dictionary, gente: Array) -> Dictionary:
	var mejor := {"lado": int(s.lado), "v": -999.0, "sala": Game.next_down(s, int(s.lado))}
	for lado in [-1, 1]:
		var r := Game.next_down(s, lado)
		var c = Game.cluster(s, r)
		var v := 0.0
		if c != null and c.vivo:
			v += 10.0 + 10.0 * float(c.lleva) / c.pide
			for e in s.units:
				if e.team == "enemy" and Game.on_map(e) and not Cruz.en_pared(e.y) and Cruz.lugar(e.x, e.y)[3] in Cruz.pasillo(s.giro): v += Game.weight_of(s, e)
			if Game.hatch_open(s, r): v += 12.0
			elif gente.any(func(u): return not u.acted and Game.reachable(s, u).values().any(func(n): return Game.cranks_near(s, n.x, n.y).any(func(m): return m.r == r))): v += 8.0
		if v > mejor.v: mejor = {"lado": lado, "v": v, "sala": r}
	return mejor


static func _ir(s: Dictionary, u: Dictionary, sirve: Callable) -> Variant:
	var occ := Game.occupancy(s)
	var va = null
	for n in Game.reachable(s, u, occ).values():
		if not Game.can_stop(occ, u, n.x, n.y) or not sirve.call(n): continue
		if va == null or n.cost < va.cost: va = n
	return va


static func _pegar_desde(s: Dictionary, u: Dictionary) -> void:
	var m = null
	for t in Game.targets_from(s, u, u.x, u.y):
		var f := Game.forecast(s, u, t, u.x, u.y)
		if f.out != null and (m == null or Game.expected_damage(f.out) > m.v): m = {"v": Game.expected_damage(f.out), "t": t}
	if m != null: Game.act_attack(s, u, m.t)


static func _mejor(s: Dictionary, u: Dictionary, abajo: int, falta: int, final: bool, torpe: bool) -> void:
	var occ := Game.occupancy(s)
	var mejor = null
	var pasillo: Array = Cruz.pasillo(s.giro)
	var piloto = Game.pilot(s)
	var ca = Game.cluster(s, abajo)
	var cy = Game.cluster(s, Cruz.sala_en(0, s.giro))
	var bruto: bool = s.get("bot", {}).get("bruto", false)
	var cuida: float = s.get("bot", {}).get("cuida", 1.0)
	var sirve_abajo: bool = not bruto and not torpe and ca != null and ca.vivo and Game.hatch_open(s, abajo)
	var sirve_ya: bool = not bruto and not torpe and cy != null and cy.vivo and Game.hatch_open(s, Cruz.sala_en(0, s.giro))
	for n in Game.reachable(s, u, occ).values():
		if not Game.can_stop(occ, u, n.x, n.y): continue
		var v: float = -0.02 * n.cost
		var l := Cruz.lugar(n.x, n.y)
		if not torpe:
			if Game.holds(s, u, n.x, n.y): v += 4.0 if falta == 1 or final else 0.5
			elif falta == 1:
				v -= float(l[2] if s.lado > 0 else 6 - l[2]) * 1.5
				for o in s.units:
					if Game.on_map(o) and not is_same(o, u) and not Game.holds(s, o) and not Cruz.en_pared(o.y) and Cruz.lugar(o.x, o.y)[0] == l[0] and Cruz.lugar(o.x, o.y)[3] == l[3]: v -= 2.0
				if l[3] in pasillo: v -= 60.0 if Game.hatch_open(s, abajo) else 12.0 * cuida
			elif final:
				for g in s.agarres + s.manivelas + [s.timon]:
					if g.has("rota"): continue
					var p := Game.tile_of(s, g)
					if Cruz.lejos(n.x, n.y, p[0], p[1]) <= 1 and Game.unit_at(s, p[0], p[1]) != null: v += 3.0
			if piloto != null and not final: v -= 0.15 * Game.steps_to(s, n.x, n.y, piloto.x, piloto.y)
			if final and not Game.holds(s, u, n.x, n.y): v -= 0.1 * n.cost
		var c := Game.commands_at(s, u, n.x, n.y)
		var op = {"v": v, "n": n, "que": ""}
		if mejor == null or v > mejor.v: mejor = op
		for t in c.attack:
			var f := Game.forecast(s, u, t, n.x, n.y)
			if f.out == null: continue
			var w: float = v + Game.expected_damage(f.out) - Game.expected_damage(f.back) * 0.6 + (5.0 if f.out.dmg * f.out.times >= t.hp else 0.0) + 3.0 * (1.0 - float(t.hp) / t.maxhp)
			if not torpe and piloto != null and Game.steps_to(s, t.x, t.y, piloto.x, piloto.y) <= 2: w += 5.0
			elif not torpe and piloto != null and t.cls == "mosquito": w += 2.5 * cuida
			elif not torpe and not bruto and Game.weight_of(s, t) > 0 and t.hp > 5 and not final: w = v + (w - v) * 0.35      # vivo sirve más: pesa
			if not torpe and sirve_abajo and falta == 1 and Cruz.lugar(t.x, t.y)[3] in pasillo and not Cruz.en_pared(t.y): w -= 8.0      # ese ya se va solo
			if w > mejor.v: mejor = {"v": w, "n": n, "que": "attack", "t": t}
		for e in c.empujar:
			var kilos: float = Game.weight_of(s, e.u)
			var w: float = v - 1.0
			if e.pozo: w += 14.0 + 3.0 * kilos if sirve_ya else (4.0 if e.u.team == "enemy" else -3.0)
			elif falta == 1 and sirve_abajo and Cruz.lugar(e.x, e.y)[3] in pasillo and not Cruz.lugar(e.u.x, e.u.y)[3] in pasillo: w += 6.0 + 3.0 * kilos
			if w > mejor.v: mejor = {"v": w, "n": n, "que": "empujar", "t": e.u}
		for h in c.heal:
			var w: float = v + minf(10.0, h.maxhp - h.hp) * 0.8
			if w > mejor.v: mejor = {"v": w, "n": n, "que": "heal", "t": h}
	if mejor == null: return
	Game.move_unit(s, u, mejor.n.x, mejor.n.y)
	match mejor.que:
		"attack": Game.act_attack(s, u, mejor.t)
		"empujar": Game.act_shove(s, u, mejor.t)
		"heal": Game.act_heal(s, u, mejor.t)
	if mejor.que == "" and not final and falta != 1:      # nada que hacer acá: a la sala donde está el timón
		var e: Dictionary = Game.commands_at(s, u, u.x, u.y).escala
		var q: int = Cruz.lugar(u.x, u.y)[0]
		if q == 2 and e.baja != null: Game.act_climb(s, u, e.baja)
		elif q == 0 and e.sube != null: Game.act_climb(s, u, e.sube)
	u.acted = true
