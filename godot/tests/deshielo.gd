extends SceneTree
# La sala de relevo (campaña de la nave, capítulo 2: Deshielo). Primero comprueba las
# reglas propias del nivel: las cápsulas, el roedor, los conductos y lo que sale por ellos,
# el registro del piso, el deshielo, los finales y lo que pasa de un capítulo al otro.
# Después lo juega muchas veces con un jugador automático sencillo, para medir la
# dificultad. El jugador automático reparte a la tripulación en las dos alas, mata primero
# al roedor que tiene una cápsula a tiro, suelda los conductos de su ala con quien suelde y
# no planea más de un turno.
#
#   godot --headless --path godot --script res://tests/deshielo.gd -- [partidas] [ver] [entera] [perdida] [sinGreta]
#
# «ver» imprime la primera partida turno por turno; «entera» la juega con la tripulación
# entera (es lo que hace si no se pide ningún caso); «perdida», como si la sala de popa se
# hubiera perdido; «sinGreta», sin la ingeniera (Nico de relevo). Con 0 partidas solo
# comprueba las reglas.

const Data = preload("res://src/data/data.gd")
const Game = preload("res://src/core/game.gd")
const AI = preload("res://src/core/ai.gd")

const CAPITULO := "chapter_nave2"
const TOPE := 40
const ORDEN := ["quiroga", "ibarra", "nico", "maidana", "greta", "noemi", "robles", "dante"]
const SIGLAS := {"quiroga": "Q", "ibarra": "I", "nico": "N", "maidana": "A", "greta": "G", "noemi": "O", "robles": "R", "dante": "D"}
# a qué punta de la sala mira cada uno (0 popa, arriba; 1 proa, abajo), como lo reparte el capitán
const PUNTA := {"quiroga": 0, "maidana": 0, "nico": 0, "ibarra": 1, "noemi": 1, "greta": 1, "robles": 0, "dante": 1}

var fallas := 0
var pruebas := 0


func ok(cond: bool, que: String) -> void:
	pruebas += 1
	if not cond:
		fallas += 1
		print("  FALLA: " + que)


static func nueva(semilla: int = 1, legado = null) -> Dictionary:
	return Game.create_game(Data.chapter(CAPITULO), semilla, legado)


static func poner(s: Dictionary, id: String, x: int, y: int) -> Dictionary:
	var u: Dictionary = Game.unit_by_id(s, id)
	u.x = x
	u.y = y
	return u


static func enjambre(s: Dictionary) -> Array:
	var out := []
	for u in s.units:
		if u.team == "enemy" and Game.on_map(u): out.append(u)
	return out


# Un bicho nuevo en (x, y), puesto a mano.
static func bicho(s: Dictionary, cls: String, x: int, y: int) -> Dictionary:
	var u: Dictionary = Game._make_unit({"cls": cls, "team": "enemy", "x": x, "y": y, "ai": "roe" if cls == "roedor" else "hunt"}, 0)
	u.id = "%s_t%d" % [cls, s.units.size()]
	s.units.append(u)
	return u


static func sin_enjambre(s: Dictionary) -> void:
	for e in enjambre(s): e.alive = false


static func _aplicar(s: Dictionary, u: Dictionary, p: Dictionary) -> Array:
	Game.move_unit(s, u, p.x, p.y)
	if p.action != null and p.action.type == "attack":
		return Game.act_attack(s, u, Game.unit_by_id(s, p.action.target))
	return Game.act_wait(s, u)


# Pasa el turno entero sin que nadie haga nada: devuelve lo que anotan las reglas.
static func pasar(s: Dictionary) -> Array:
	var ev: Array = Game.end_phase(s)
	if s.result == null: ev.append_array(Game.end_phase(s))
	return ev


# ---------- las reglas ----------

func reglas() -> void:
	var s := nueva()
	ok(s.w == 13 and s.h == 15, "el mapa mide 13 x 15")
	ok(s.get("dark", false), "la sala está a oscuras")
	ok(s.get("kind") == "deshielo" and s.breaches.size() == 6, "seis conductos, con el registro del piso")
	ok(enjambre(s).size() == 2, "dos cortadores al empezar")
	ok(Game.pending_units(s, "player").size() == 6, "seis tripulantes")
	ok(Game.thaw_in(s) == 8, "el deshielo dura ocho turnos")
	ok(not s.has("gust") and Game.gust_in(s) == -1, "acá no hay racha")
	for b in s.breaches:
		ok(s.tiles[b.y][b.x] == ("G" if b.floor else "V"), "conducto %d sobre su casilla" % b.id)
		ok(Game._free_near(s, b) != null, "conducto %d con sitio por donde salir" % b.id)
	var caps: Array = Game.pods(s)
	ok(caps.size() == 2, "dos cápsulas en deshielo")
	var c1: Dictionary = Game.unit_by_id(s, "capsula1")
	var c2: Dictionary = Game.unit_by_id(s, "capsula2")
	ok(c1.x == 4 and c1.y == 7 and c2.x == 8 and c2.y == 7, "las dos en la tarima, una a cada lado de la consola")
	ok(c1.hp == 12 and c1.has("cosa") and c1.team == "ally" and c1.mov == 0, "cada una es una cosa con 12 de vida")
	ok(s.tiles[7][4] == "P" and s.tiles[7][8] == "P" and s.tiles[7][6] == "M", "paradas en su muelle")
	var mirando := 0
	for u in s.units:
		if u.team == "player":
			ok(s.tiles[u.y][u.x] == "T" and absi(u.y - 7) == 1, "%s arranca en la tarima" % u.id)
			if u.dir == [0, -1 if u.y == 6 else 1]: mirando += 1
	ok(mirando == 6, "tres miran a popa y tres a proa")
	ok(Game.unit_by_id(s, "robles") == null and Game.unit_by_id(s, "dante") == null, "Robles y Dante todavía duermen")
	var libres := 0
	for d in Game.DIRS:
		if Game.can_step(s, 4, 7, 4 + d[0], 7 + d[1]): libres += 1
		if Game.can_step(s, 8, 7, 8 + d[0], 7 + d[1]): libres += 1
	ok(libres == 8, "cada cápsula tiene los cuatro costados libres")
	for b in s.breaches:
		ok(Game.entry_in(s, b) == [0, 1, 1, 0, 3, 0][b.id], "conducto %d: lo primero sale cuando toca" % b.id)

	# nadie pasa por la casilla de una cápsula
	var q := poner(s, "quiroga", 3, 7)
	var reach := Game.reachable(s, q)
	ok(not reach.has(Game.key(4, 7)), "por la casilla de una cápsula no se pasa")
	ok(reach.has(Game.key(4, 8)) and reach[Game.key(5, 7)].cost == 4, "hay que rodearla")
	var e0: Dictionary = enjambre(s)[0]
	e0.x = 3
	e0.y = 8
	poner(s, "quiroga", 5, 6)
	ok(not Game.reachable(s, e0).has(Game.key(4, 7)), "el enjambre tampoco")
	# las cunas cortan el paso pero no los disparos; los mamparos, las dos cosas
	ok(not Game.walkable(s, 2, 2) and not Game.walkable(s, 6, 3) and not Data.OPAQUE.has("K") and not Data.OPAQUE.has("Q"), "por una cuna no se pasa, pero se dispara por encima")
	ok(Data.OPAQUE.has("W") and Data.OPAQUE.has("M"), "los mamparos y la consola tapan los disparos")
	ok(Game.is_exit(s, 0, 6) and Game.is_exit(s, 0, 7) and Game.is_exit(s, 0, 8), "la compuerta de salida está a babor")

	# el roedor va derecho a la cápsula y la muerde
	s = nueva()
	sin_enjambre(s)
	var r := bicho(s, "roedor", 3, 1)             # recién salido del conducto de popa
	var plan := AI.plan_enemy(s, r)
	ok(plan.action != null and plan.action.type == "attack" and plan.action.target == "capsula1", "el roedor llega del conducto a la cápsula en un turno")
	var r2 := bicho(s, "roedor", 9, 13)           # y lo mismo desde la otra punta
	var plan2 := AI.plan_enemy(s, r2)
	ok(plan2.action != null and plan2.action.target == "capsula2", "y desde proa, a la otra")
	r2.alive = false
	var f := Game.forecast(s, r, c1 if false else Game.unit_by_id(s, "capsula1"), plan.x, plan.y)
	ok(f.out.dmg == 3 and f.out.hit == 100 and f.out.times == 1 and f.back == null, "cada mordida saca 3: no falla, no repite y la cápsula no contesta")
	var ev := _aplicar(s, r, plan)
	ok(Game.unit_by_id(s, "capsula1").hp == 9 and ev.any(func(e): return e.t == "strike" and e.to == "capsula1"), "la cápsula queda en 9")
	# aunque tenga tripulación al lado
	s = nueva()
	sin_enjambre(s)
	r = bicho(s, "roedor", 3, 4)
	poner(s, "nico", 3, 5)
	poner(s, "quiroga", 4, 4)
	plan = AI.plan_enemy(s, r)
	ok(plan.action != null and str(plan.action.target).begins_with("capsula"), "el roedor no se entretiene con la tripulación")
	ok(AI.build_threat(s).is_empty(), "y no cuenta como amenaza para la gente")
	# si le tapan los cuatro costados de la única que queda, se queda cerca
	Game.unit_by_id(s, "capsula2").alive = false
	poner(s, "quiroga", 3, 7)
	poner(s, "nico", 5, 7)
	poner(s, "noemi", 4, 8)
	poner(s, "maidana", 4, 6)
	plan = AI.plan_enemy(s, r)
	ok(plan.action == null, "con los cuatro costados cubiertos no llega a morder")
	# sin cápsulas, pelea como cualquiera
	for c in Game.pods(s): c.alive = false
	poner(s, "noemi", 3, 5)
	plan = AI.plan_enemy(s, r)
	ok(plan.action != null and plan.action.type == "attack" and Game.unit_by_id(s, plan.action.target).team == "player", "sin cápsulas, muerde a quien tenga cerca")
	ok(not AI.build_threat(s).is_empty(), "y entonces sí es una amenaza")

	# el cortador no toca las cápsulas
	s = nueva()
	sin_enjambre(s)
	var cor := bicho(s, "cortador", 3, 7)          # pegado a la cápsula de Robles
	plan = AI.plan_enemy(s, cor)
	ok(plan.action != null and plan.action.type == "attack" and not Game.unit_by_id(s, plan.action.target).has("cosa"), "el cortador deja la cápsula y va por la tripulación")

	# la tripulación no la cura, y la lanza de Maidana la golpea si queda en la línea
	s = nueva()
	sin_enjambre(s)
	Game.unit_by_id(s, "capsula1").hp = 6
	var noemi := poner(s, "noemi", 4, 8)
	ok(Game.commands_at(s, noemi).heal.is_empty(), "una cápsula no se cura")
	var mai := poner(s, "maidana", 4, 9)
	poner(s, "noemi", 6, 9)
	var presa := bicho(s, "cortador", 4, 6)
	Game.unit_by_id(s, "capsula1").hp = 12
	f = Game.forecast(s, mai, presa, 4, 9)
	ok(f.out == null and not Game.targets_from(s, mai, 4, 9).has(presa), "a tres casillas la lanza no llega")
	mai = poner(s, "maidana", 4, 8)
	f = Game.forecast(s, mai, presa, 4, 8)
	ok(f.get("also", []).size() == 1 and f.also[0].u.id == "capsula1" and f.also[0].st.dmg == 12, "la lanza que atraviesa golpea de lleno la cápsula que tiene delante")
	ok(f.out != null and f.out.dmg == 7, "y al de atrás le llega la mitad")
	ev = Game.act_attack(s, mai, presa)
	ok(not Game.unit_by_id(s, "capsula1").alive and ev.any(func(e): return e.t == "die" and e.id == "capsula1"), "y la rompe")
	ok(s.result == null, "con una cápsula entera la sala sigue en juego")
	ok(not ev.any(func(e): return e.t == "xp" and e.id == "maidana" and e.n > 20), "romper una cápsula no da experiencia")

	# soldar un conducto
	s = nueva()
	sin_enjambre(s)
	var greta := poner(s, "greta", 3, 1)
	var cmd: Dictionary = Game.commands_at(s, greta)
	ok(cmd.seal.size() == 1 and cmd.seal[0].id == 0, "Greta suelda el conducto que tiene al lado")
	ev = Game.act_seal(s, greta, cmd.seal[0])
	ok(s.tiles[0][3] == "v" and not s.breaches[0].open and Game.entry_in(s, s.breaches[0]) == -1, "soldado, por ahí no sale nada más")
	ok(Game.sealed_count(s) == 1 and Game.open_breaches(s).size() == 5, "queda anotado: uno soldado, cinco abiertos")
	ok(ev.any(func(e): return e.t == "seal" and e.closed) and ev.any(func(e): return e.t == "xp" and e.id == "greta"), "y deja experiencia")
	# el del medio de popa, el de los cortadores, lleva dos pasadas
	Game.start_phase(s, "player")
	greta = poner(s, "greta", 6, 1)
	Game.act_seal(s, greta, s.breaches[5])
	ok(s.breaches[5].open and s.tiles[0][6] == "V" and Game.entry_in(s, s.breaches[5]) == 0, "el conducto de los cortadores, con una pasada, sigue abierto")
	Game.start_phase(s, "player")
	Game.act_seal(s, greta, s.breaches[5])
	ok(not s.breaches[5].open and s.tiles[0][6] == "v", "con dos queda soldado")
	# el registro del piso lleva dos pasadas, y soldado aguanta
	Game.start_phase(s, "player")
	greta = poner(s, "greta", 6, 9)
	cmd = Game.commands_at(s, greta)
	ok(cmd.seal.size() == 1 and cmd.seal[0].floor, "el registro del piso también se suelda")
	Game.act_seal(s, greta, s.breaches[4])
	ok(s.breaches[4].open and s.tiles[10][6] == "G", "con una pasada todavía no")
	Game.start_phase(s, "player")
	Game.act_seal(s, greta, s.breaches[4])
	ok(not s.breaches[4].open and s.tiles[10][6] == "Z", "con dos queda soldado")
	for i in range(5): pasar(s)
	ok(s.tiles[10][6] == "Z" and not enjambre(s).any(func(e): return e.cls == "perforador"), "y el perforador no sale")

	# lo que sale por los conductos, turno por turno
	s = nueva()
	sin_enjambre(s)
	# (la tripulación arranca en la tarima, lejos de las bocas)
	var salio := {}
	for t in range(1, 8):
		for e in pasar(s):
			if e.t == "spawn": salio["%d:%d" % [t, e.breach]] = Game.unit_by_id(s, e.id).cls
		for e in enjambre(s): e.alive = false   # para que no se llene la sala
	var espera := {"4:4": "perforador"}
	for t in range(1, 8):
		espera["%d:0" % t] = "roedor"           # popa es la punta brava: por un conducto, un roedor por turno
		if t % 2 == 1:
			espera["%d:3" % t] = "roedor"       # en proa los dos conductos se alternan: uno por turno entre los dos
			espera["%d:5" % t] = "cortador"     # y por el del medio de popa, un cortador cada dos turnos
		else:
			espera["%d:1" % t] = "roedor"       # el otro de popa, los turnos pares
			espera["%d:2" % t] = "roedor"
	ok(salio == espera, "por cada conducto sale lo que toca, cuando toca: %s" % [salio])
	ok(s.tiles[10][6] == "O" and not s.breaches[4].open and Game.commands_at(s, poner(s, "greta", 6, 9)).seal.is_empty(), "el registro reventó: ya no hay qué soldar")
	# el perforador se queda cuidando la mitad de proa
	s = nueva()
	sin_enjambre(s)
	for t in range(1, 5):
		pasar(s)
		for e in enjambre(s):
			if e.cls != "perforador": e.alive = false
	var perf: Array = enjambre(s)
	ok(perf.size() == 1 and perf[0].ai == "lair" and perf[0].leash == 3 and perf[0].home == [6, 10], "el perforador sale a cuidar la mitad de proa")
	poner(s, "quiroga", 2, 4)
	var pp := AI.plan_enemy(s, perf[0])
	ok(absi(pp.x - 6) + absi(pp.y - 10) <= 3, "y no se aleja del registro")
	s = nueva()
	sin_enjambre(s)
	for t in range(1, 8):
		pasar(s)
		sin_enjambre(s)
	ok(s.turn == 8 and Game.thaw_in(s) == 1, "turno 8: el deshielo termina al final de este turno")
	# los que salen saben a qué vienen
	s = nueva()
	sin_enjambre(s)
	ev = pasar(s)
	var nuevos: Array = enjambre(s)
	ok(nuevos.size() == 3 and nuevos.filter(func(e): return e.cls == "roedor" and e.ai == "roe").size() == 2, "los roedores salen con su manía, uno por cada punta")
	ok(nuevos.filter(func(e): return e.cls == "cortador" and e.ai == "hunt" and e.x == 6 and e.y == 1).size() == 1, "y por el medio de popa, un cortador que sale a cazar")
	ok(ev.any(func(e): return e.t == "spawn" and e.breach == 0 and e.x == 3 and e.y == 1) and ev.any(func(e): return e.t == "spawn" and e.breach == 3 and e.x == 9 and e.y == 13), "salen por la boca del conducto")
	# el tope de enjambre
	s = nueva()
	s.spawn.max = 2
	pasar(s)
	ok(enjambre(s).size() == 2, "con la sala llena no sale nada")

	# el deshielo termina: se abren las cápsulas
	s = nueva()
	sin_enjambre(s)
	Game.unit_by_id(s, "capsula2").hp = 4
	for t in range(1, 8):
		pasar(s)
		sin_enjambre(s)
	var otro := bicho(s, "cortador", 9, 2)
	ok(s.turn == 8 and not s.flags.get("thawed", false), "en el turno 8 todavía duermen")
	ev = pasar(s)
	var robles = Game.unit_by_id(s, "robles")
	var dante = Game.unit_by_id(s, "dante")
	ok(ev.filter(func(e): return e.t == "wake").size() == 2 and ev.any(func(e): return e.t == "thawed"), "al terminar el turno 8 despiertan los dos")
	ok(robles != null and robles.team == "player" and robles.x == 4 and robles.y == 7 and not robles.acted, "Robles sale de su cápsula, listo para pelear")
	ok(dante != null and dante.cls == "infante" and dante.x == 8 and dante.hp == dante.maxhp, "y Dante de la suya, entero aunque la hubieran mordido")
	ok(robles.has("xp") and robles.lvl == 4 and dante.lvl == 3 and Game.weapon_of(robles).min == 2, "la tropa llega con su nivel y sus armas")
	ok(Game.pods(s).is_empty() and Game.thaw_in(s) == 0 and s.turn == 9, "ya no quedan cápsulas en el tablero")
	ok(s.breaches.all(func(b): return Game.entry_in(s, b) == -1), "y no entra más enjambre")
	ok(s.result == null, "pero queda un bicho: la sala no está limpia")
	var sal := enjambre(s).size()
	pasar(s)
	ok(enjambre(s).size() == sal, "en el turno 9 no sale nada")
	ok(Game.pending_units(s, "player").size() == 8, "ocho para mover")
	otro.hp = 1
	poner(s, "nico", 9, 3)
	Game.start_phase(s, "player")
	var nico: Dictionary = Game.unit_by_id(s, "nico")
	nico.skl = 60
	ev = Game.act_attack(s, nico, otro)
	ok(s.result == "victory" and s.reason == "deshielo", "con la sala limpia se gana")

	# si el deshielo termina con la sala ya limpia, se gana ahí mismo
	s = nueva()
	sin_enjambre(s)
	for b in s.breaches: b.open = false
	for t in range(1, 9): ev = pasar(s)
	ok(s.result == "victory" and ev.any(func(e): return e.t == "wake"), "deshielo terminado y sala limpia: victoria")

	# una cápsula rota no despierta; las dos, y la sala se pierde
	s = nueva()
	sin_enjambre(s)
	c1 = Game.unit_by_id(s, "capsula1")
	c1.hp = 3
	r = bicho(s, "roedor", 3, 4)
	ev = _aplicar(s, r, AI.plan_enemy(s, r))
	ok(not c1.alive and s.result == null, "una cápsula rota: la sala sigue")
	r.alive = false
	for b in s.breaches: b.open = false
	for t in range(1, 9): ev = pasar(s)
	ok(Game.unit_by_id(s, "robles") == null and Game.unit_by_id(s, "dante") != null, "de la rota no sale nadie")
	var leg: Dictionary = Game.legado(s)
	ok(leg.caidos.any(func(c): return c.id == "robles" and c.get("dormido", false)) and leg.tripulacion.has("dante"), "y eso pasa al capítulo siguiente")
	s = nueva()
	sin_enjambre(s)
	Game.unit_by_id(s, "capsula1").alive = false
	c2 = Game.unit_by_id(s, "capsula2")
	c2.hp = 3
	r = bicho(s, "roedor", 9, 4)
	ev = _aplicar(s, r, AI.plan_enemy(s, r))
	ok(s.result == "retreat" and s.reason == "capsulas", "sin cápsulas la sala se da por perdida")
	leg = Game.legado(s)
	ok(leg.prestigio == -1 and leg.salas == ["nave2"] and not leg.perdida, "cuesta prestigio, y no es la sala de popa")
	ok(leg.caidos.size() == 2 and leg.tripulacion.size() == 6, "Robles y Dante no despiertan; los seis siguen")

	# retirada y derrota
	s = nueva()
	for u in Game.pending_units(s, "player"):       # de a uno, por la compuerta de babor
		u.x = 0
		u.y = 7
		Game.act_escape(s, u)
	ok(s.result == "retreat" and s.reason == "retirada", "si se van todos, la sala se pierde")
	leg = Game.legado(s)
	ok(leg.caidos.size() == 2 and leg.caidos.all(func(c): return c.get("dormido", false)), "y los dos que dormían quedan adentro")
	s = nueva()
	for u in s.units:
		if u.team == "player" and u.id != "nico": u.alive = false
	Game._kill(s, Game.unit_by_id(s, "nico"), [], "combat")
	ok(s.result == "defeat", "sin nadie en pie: derrota")

	# el relevo: si cae Greta, Nico toma el soplete y le lleva el doble
	s = nueva()
	ev = []
	Game._kill(s, Game.unit_by_id(s, "greta"), ev, "combat")
	nico = Game.unit_by_id(s, "nico")
	ok(nico.cls == "relevo" and ev.any(func(e): return e.t == "relief") and s.breaches[5].need == 4 and s.breaches[4].need == 4, "si cae Greta, Nico la releva: el doble de pasadas")
	ok(s.breaches[2].need == 2, "también en los conductos de una pasada")

	herencia()
	voces()


# Lo que pasa de la sala de popa a la de relevo.
func herencia() -> void:
	var popa: Dictionary = Data.chapter("chapter_nave1")
	# una sala asegurada con todos en pie
	var s1: Dictionary = Game.create_game(popa, 3)
	var ib: Dictionary = Game.unit_by_id(s1, "ibarra")
	Game.gain_xp(s1, ib, 100, [])
	Game.gain_xp(s1, ib, 30, [])
	Game.pick_skill(s1, ib, Game.skill_options(ib)[0])
	Game.unit_by_id(s1, "noemi").hp = 3
	s1.result = "victory"
	var leg: Dictionary = Game.legado(s1)
	ok(leg.caidos.is_empty() and not leg.perdida and leg.prestigio == 0 and leg.tripulacion.size() == 6, "sala asegurada: nadie cayó y el capitán conserva su prestigio")
	leg = Data.ints(JSON.parse_string(JSON.stringify(leg)))         # como queda guardado
	var s := nueva(1, leg)
	var ib2: Dictionary = Game.unit_by_id(s, "ibarra")
	ok(ib2.lvl == ib.lvl and ib2.xp == 30 and ib2.skills == ib.skills and ib2.maxhp == ib.maxhp and ib2.str == ib.str, "Ibarra llega con su nivel, su experiencia y lo que aprendió")
	ok(Game.unit_by_id(s, "noemi").hp == Game.unit_by_id(s, "noemi").maxhp, "todos entran con la vida llena")
	ok(enjambre(s).size() == 2, "sin sala perdida no hay oleada de más")
	ok(s.legado.caidos.is_empty() and not s.legado.perdida, "la partida recuerda de dónde viene")
	# una habilidad sin elegir sigue pendiente
	s1 = Game.create_game(popa, 3)
	Game.gain_xp(s1, Game.unit_by_id(s1, "nico"), 100, [])
	s1.result = "victory"
	s = nueva(1, Game.legado(s1))
	ok(not Game.skill_options(Game.unit_by_id(s, "nico")).is_empty(), "lo que quedó por elegir se elige en el capítulo siguiente")

	# sala perdida, con bajas
	s1 = Game.create_game(popa, 3)
	Game._kill(s1, Game.unit_by_id(s1, "maidana"), [], "combat")
	s1.result = "retreat"
	leg = Game.legado(s1)
	ok(leg.perdida and leg.prestigio == -1 and leg.caidos.size() == 1 and leg.caidos[0].name == "Maidana", "sala perdida: cuesta prestigio y queda anotado quién cayó")
	s = nueva(1, leg)
	ok(Game.unit_by_id(s, "maidana") == null and Game.pending_units(s, "player").size() == 5, "quien cayó en popa no está")
	ok(enjambre(s).size() == 5 and enjambre(s).filter(func(e): return e.cls == "roedor" and e.ai == "roe").size() == 2, "y lo que quedó en popa llega antes: dos roedores y un cortador de más")
	# lo que deja este capítulo suma a lo anterior
	sin_enjambre(s)
	for b in s.breaches: b.open = false
	for t in range(1, 9): pasar(s)
	ok(s.result == "victory", "y se puede ganar igual")
	leg = Game.legado(s)
	ok(leg.perdida and leg.prestigio == -1 and leg.caidos.size() == 1 and leg.tripulacion.size() == 7 and leg.tripulacion.has("robles"), "el legado suma: los cinco, Robles y Dante")

	# Greta cayó en popa y Nico ya venía de relevo
	s1 = Game.create_game(popa, 3)
	Game._kill(s1, Game.unit_by_id(s1, "greta"), [], "combat")
	ok(Game.unit_by_id(s1, "nico").cls == "relevo", "en popa, Nico toma el soplete")
	s1.result = "victory"
	s = nueva(1, Game.legado(s1))
	var nico: Dictionary = Game.unit_by_id(s, "nico")
	ok(nico.cls == "relevo" and nico.weapon == "soplete" and s.flags.get("relief", false), "y sigue de relevo en la sala siguiente")
	ok(s.breaches[5].need == 4 and s.breaches[2].need == 2 and s.breaches[4].need == 4, "soldando al doble de pasadas")
	ok(not Game.commands_at(s, poner(s, "nico", 3, 1)).seal.is_empty(), "y suelda los conductos")


# Los diálogos: en español neutro y con voces que existen.
func voces() -> void:
	var cap: Dictionary = Data.chapter(CAPITULO)
	var ids := ["quiroga", "ibarra", "maidana", "noemi", "greta", "nico", "robles", "dante"]
	var prohibidas := ["acá", "vos", "ustedes", "tenés", "podés", "querés", "sabés", "mirá", "andá", "vení", "hacé", "decí", "che", "allá", "sos", "tenéis"]
	var signos := RegEx.new()
	signos.compile("[^a-záéíóúüñ]+")
	var lineas := 0
	for nombre in cap.script:
		for l in cap.script[nombre]:
			lineas += 1
			var texto: String = l.text
			var palabras: Array = signos.sub(texto.to_lower(), " ", true).split(" ", false)
			for p in prohibidas:
				ok(not palabras.has(p), "«%s» no es español neutro: %s" % [p, texto])
			for w in (l.who if l.get("who") is Array else ([l.who] if l.has("who") else [])):
				ok(ids.has(w), "habla alguien que existe: %s" % w)
			for c in l.get("si", []):
				var k: String = str(c).trim_prefix("!")
				ok(["perdida", "bajas", "una_baja", "varias_bajas", "desprestigio", "relevo"].has(k) or ((k.begins_with("con:") or k.begins_with("sin:")) and ids.has(k.substr(4))), "condición conocida: %s" % c)
	ok(lineas >= 40 and cap.script.has("intro") and cap.script.has("registro") and cap.script.has("despertar") and cap.script.has("final"), "están las cuatro escenas")


# ---------- el jugador automático ----------

static func _paradas(s: Dictionary, u: Dictionary) -> Array:
	var occ := Game.occupancy(s)
	var reach := Game.reachable(s, u, occ)
	var out := []
	for n in reach.values():
		if Game.can_stop(occ, u, n.x, n.y): out.append(n)
	return out


static func _riesgo(s: Dictionary, threat: Array, u: Dictionary, x: int, y: int) -> float:
	var a := AI.threat_at(s, threat, u, x, y)
	var herida := 1.0 - float(u.hp) / float(u.maxhp)
	return a * (0.4 + herida) + (20.0 if a >= u.hp else 0.0)


# ¿Tiene el roedor una cápsula a tiro este turno?
static func _muerde(s: Dictionary, e: Dictionary) -> bool:
	if e.ai != "roe": return false
	var p := AI.plan_enemy(s, e)
	return p.action != null


static func _mejor_ataque(s: Dictionary, u: Dictionary, threat: Array) -> Variant:
	var mejor = null
	for n in _paradas(s, u):
		var riesgo := _riesgo(s, threat, u, n.x, n.y)
		for t in Game.targets_from(s, u, n.x, n.y):
			var f := Game.forecast(s, u, t, n.x, n.y)
			if f.out == null: continue
			var sc: float = Game.expected_damage(f.out)
			var mata: bool = f.out.dmg * f.out.times >= t.hp
			if mata: sc += 6.0 * f.out.hit / 100.0
			if t.ai == "roe" and not Game.pods(s).is_empty(): sc += (14.0 if mata else 4.0) * f.out.hit / 100.0
			for g in f.get("also", []):
				var e: float = Game.expected_damage(g.st)
				if g.u.team == "enemy": sc += e
				elif g.u.has("cosa"): sc -= 40.0
				else: sc -= e * 4.0 + 3.0
			sc -= Game.expected_damage(f.back) * 0.6 + riesgo
			if f.back != null and f.back.dmg * f.back.times >= u.hp: sc -= 30.0
			if mejor == null or sc > mejor.sc: mejor = {"sc": sc, "n": n, "t": t}
	return mejor


static func _acercar(s: Dictionary, u: Dictionary, metas: Array, threat: Array) -> void:
	if not metas.is_empty():
		var field := Game.distance_field(s, metas)
		var mejor = null
		for n in _paradas(s, u):
			var d: int = field.get(Game.key(n.x, n.y), 99)
			var sc: float = -float(d) - _riesgo(s, threat, u, n.x, n.y) - n.cost * 0.01
			if mejor == null or sc > mejor.sc: mejor = {"sc": sc, "n": n}
		if mejor != null: Game.move_unit(s, u, mejor.n.x, mejor.n.y)
	Game.act_wait(s, u)


# Las casillas de guardia de u: los costados de las cápsulas que miran a su punta de la sala
# y que todavía no cubre nadie. Los costados de adentro (los que dan a la consola) se
# reparten: el de la cápsula de Robles para los de popa, el de la de Dante para los de proa.
static func _puesto(s: Dictionary, u: Dictionary) -> Array:
	var caps: Array = Game.pods(s)
	if caps.is_empty(): return []
	var punta: int = PUNTA.get(u.id, 0)
	var occ := Game.occupancy(s)
	var mios := []
	var todos := []
	for c in caps:
		for d in Game.DIRS:
			var x: int = c.x + d[0]
			var y: int = c.y + d[1]
			if not Game.can_step(s, c.x, c.y, x, y): continue
			var o = occ.get(Game.key(x, y))
			if o != null and not is_same(o, u): continue      # ya lo cubre otro, o lo pisa un bicho
			todos.append([x, y])
			var de := 0 if y < c.y else (1 if y > c.y else (0 if x < int(s.w) / 2 else 1))
			if de == punta or caps.size() == 1: mios.append([x, y])
	return mios if not mios.is_empty() else todos


# solo_registro: quien suelda no sale de la luz; suelda el registro, que le queda al lado, y nada más.
static var solo_registro := false


static func _sellar(s: Dictionary, u: Dictionary, threat: Array, solo: Array = []) -> bool:
	var punta: int = PUNTA.get(u.id, 1)
	var orden := [4, 3, 2, 5, 0, 1] if punta == 1 else [4, 5, 0, 1, 3, 2]
	if solo_registro: orden = [4]
	if not solo.is_empty(): orden = solo
	for id in orden:
		var b: Dictionary = s.breaches[id]
		if not b.open or Game.entry_in(s, b) < 0: continue
		if b.floor and Game.entry_in(s, b) < int(b.need) - int(b.done): continue      # ya no llega: mejor lejos de ahí
		var mejor = null
		for n in _paradas(s, u):
			if absi(n.x - b.x) + absi(n.y - b.y) != 1: continue
			var sc: float = -_riesgo(s, threat, u, n.x, n.y) - n.cost * 0.01
			if mejor == null or sc > mejor.sc: mejor = {"sc": sc, "n": n}
		if mejor != null:
			Game.move_unit(s, u, mejor.n.x, mejor.n.y)
			Game.act_seal(s, u, b)
			return true
		var frente := []
		for d in Game.DIRS:
			if Game.walkable(s, b.x + d[0], b.y + d[1]): frente.append([b.x + d[0], b.y + d[1]])
		_acercar(s, u, frente, threat)
		return true
	return false


static func turno(s: Dictionary) -> void:
	var lista: Array = Game.pending_units(s, "player")
	lista.sort_custom(func(a, b): return ORDEN.find(a.id) < ORDEN.find(b.id))
	for u in lista:
		if s.result != null: return
		if not Game.on_map(u) or u.acted: continue
		var threat := AI.build_threat(s)
		var a = _mejor_ataque(s, u, threat)
		var urgente: bool = a != null and a.t.ai == "roe" and not Game.pods(s).is_empty()
		# la médica cura a quien tenga a mano muy herido
		if Game.class_of(u).get("heal", 0) > 0 and not urgente:
			var hecho := false
			for n in _paradas(s, u):
				for o in Game.commands_at(s, u, n.x, n.y).heal:
					if o.hp * 2 <= o.maxhp and not hecho:
						Game.move_unit(s, u, n.x, n.y)
						Game.act_heal(s, u, o)
						hecho = true
			if hecho: continue
		# quien releva a la ingeniera tarda el doble: no sale de la luz a soldar, pelea
		if Game.class_of(u).get("seals", false) and Game.thaw_in(s) > 1 and not s.flags.get("relief", false):
			if _sellar(s, u, threat, [4]): continue                       # el registro primero: revienta en el turno 4
			if not urgente and _sellar(s, u, threat): continue
		if a != null and a.sc > 0.5:
			Game.move_unit(s, u, a.n.x, a.n.y)
			Game.act_attack(s, u, a.t)
			continue
		var metas := _puesto(s, u)
		if metas.is_empty():                    # ya no hay cápsulas: a limpiar
			for e in enjambre(s):
				for d in Game.DIRS:
					if Game.walkable(s, e.x + d[0], e.y + d[1]): metas.append([e.x + d[0], e.y + d[1]])
		_acercar(s, u, metas, threat)


static func _aprender(s: Dictionary) -> void:
	for u in s.units:
		if u.team != "player" or not u.alive: continue
		while not Game.skill_options(u).is_empty():
			Game.pick_skill(s, u, Game.skill_options(u)[0])


static var causas := {}
static var mordidas := 0


static func jugar(semilla: int, legado, ver: bool = false) -> Dictionary:
	var s := nueva(semilla, legado)
	while s.result == null and s.turn <= TOPE:
		turno(s)
		if s.result != null: break
		Game.end_phase(s)
		for u in AI.ai_order(s, "enemy"):
			if s.result != null: break
			if Game.on_map(u) and not u.acted:
				for e in _aplicar(s, u, AI.plan_enemy(s, u)):
					if e.t == "strike" and str(e.to).begins_with("capsula") and e.dmg > 0: mordidas += 1
					if e.t == "die" and ORDEN.has(str(e.id)): causas[u.cls] = causas.get(u.cls, 0) + 1
		_aprender(s)
		if ver: print("— turno %d · deshielo en %d\n%s" % [s.turn, Game.thaw_in(s), dibujo(s)])
		if s.result == null: Game.end_phase(s)
	return s


static func dibujo(s: Dictionary) -> String:
	var occ := Game.occupancy(s)
	var filas := []
	for y in range(s.h):
		var r := "%2d " % y
		for x in range(s.w):
			var u = occ.get(Game.key(x, y))
			if u == null: r += s.tiles[y][x]
			elif u.has("cosa"): r += "@"
			elif u.team == "enemy": r += "%" if u.cls == "perforador" else ("r" if u.cls == "roedor" else "*")
			else: r += str(SIGLAS.get(u.id, "?"))
		filas.append(r)
	var vidas := []
	for u in s.units:
		if u.team == "enemy": continue
		vidas.append("%s %s" % [u.id, str(u.hp) if Game.on_map(u) else ("fuera" if u.escaped else "†")])
	return "\n".join(filas) + "\n   " + " · ".join(vidas)


func medir(n: int, ver: bool, legado, rotulo: String) -> void:
	var cuenta := {"victory": 0, "retreat": 0, "defeat": 0, "tiempo": 0}
	var turnos := 0
	var bajas := {}
	var despiertos := 0
	var caidos := 0
	var soldados := 0
	var salvadas := [0, 0, 0]                   # partidas con 0, 1 y 2 cápsulas que llegan a abrirse
	causas = {}
	mordidas = 0
	var t0 := Time.get_ticks_msec()
	for i in range(1, n + 1):
		var s := jugar(i * 7919, legado, ver and i == 1)
		var r: String = s.result if s.result != null else "tiempo"
		cuenta[r] += 1
		if r == "victory": turnos += s.turn
		soldados += Game.sealed_count(s)
		var abiertas := 0
		for u in s.units:
			if u.id == "robles" or u.id == "dante": abiertas += 1
		salvadas[abiertas] += 1
		for u in s.units:
			if u.team == "enemy":
				if not u.alive: caidos += 1
			elif u.has("cosa"):
				pass
			elif not u.alive:
				bajas[u.id] = bajas.get(u.id, 0) + 1
			elif u.id == "robles" or u.id == "dante":
				despiertos += 1
	var fn := float(n)
	print("%s: %d partidas · victoria %d%% · sala perdida %d%% · derrota %d%% · trabadas %d · turno medio de la victoria %.1f · bichos caídos %.1f · %.1f s" % [
		rotulo, n, round(100.0 * cuenta.victory / fn), round(100.0 * cuenta.retreat / fn), round(100.0 * cuenta.defeat / fn), cuenta.tiempo,
		turnos / float(maxi(1, cuenta.victory)), caidos / fn, (Time.get_ticks_msec() - t0) / 1000.0])
	var lista := []
	var total := 0
	for id in ORDEN:
		lista.append("%s %d%%" % [id, round(100.0 * bajas.get(id, 0) / fn)])
		total += bajas.get(id, 0)
	print("  cápsulas que llegan a abrirse: las dos %d%% · una %d%% · ninguna %d%%" % [round(100.0 * salvadas[2] / fn), round(100.0 * salvadas[1] / fn), round(100.0 * salvadas[0] / fn)])
	print("  siguen en pie al final %.2f de 2 · mordidas a las cápsulas %.1f · conductos soldados %.1f · causas de baja: %s" % [despiertos / fn, mordidas / fn, soldados / fn, causas])
	print("  bajas por partida: %.2f · %s" % [total / fn, " · ".join(lista)])


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var n := 30
	var ver := false
	var casos := []
	for a in args:
		if a.is_valid_int(): n = int(a)
		elif a == "ver": ver = true
		else: casos.append(a)
	reglas()
	print("reglas de la sala de relevo: %d comprobaciones, %d fallas" % [pruebas, fallas])
	if casos.has("soloRegistro"):                 # quien suelda no sale de la tarima más que para el registro
		solo_registro = true
		casos.erase("soloRegistro")
	if n > 0:
		var popa: Dictionary = Data.chapter("chapter_nave1")
		if casos.is_empty() or casos.has("entera"):
			medir(n, ver, null, "tripulación entera")
		if casos.has("perdida"):
			var s1: Dictionary = Game.create_game(popa, 1)
			s1.result = "retreat"
			medir(n, ver, Game.legado(s1), "sala de popa perdida")
		if casos.has("sinGreta"):
			var s2: Dictionary = Game.create_game(popa, 1)
			Game._kill(s2, Game.unit_by_id(s2, "greta"), [], "combat")
			s2.result = "victory"
			medir(n, ver, Game.legado(s2), "sin Greta (Nico de relevo)")
	quit(1 if fallas > 0 else 0)
