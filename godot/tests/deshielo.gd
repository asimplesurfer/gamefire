extends SceneTree
# La sala de relevo (campaña de la nave, capítulo 2: Deshielo). Primero comprueba las
# reglas propias del nivel: las cápsulas, el roedor, los conductos y lo que sale por ellos,
# el registro del piso, el deshielo, los finales y lo que pasa de un capítulo al otro.
# Después lo juega muchas veces con un jugador automático sencillo, para medir la
# dificultad. El jugador automático reparte a la tripulación en las dos alas, mata primero
# al roedor que tiene una cápsula a tiro, suelda los conductos de su ala con quien suelde y
# no planea más de un turno.
#
#   godot --headless --path godot --script res://tests/deshielo.gd -- [partidas] [ver] [entera] [perdida] [sinGreta] [sinNoemi] [suelda] [soloRegistro]
#
# «ver» imprime la primera partida turno por turno; «entera» la juega con la tripulación
# entera (es lo que hace si no se pide ningún caso); «perdida», como si la sala de popa se
# hubiera perdido; «sinGreta», sin la ingeniera (Nico de relevo); «sinNoemi», sin la médica
# (con adrenalina). Quien suelda se queda en la luz, peleando, salvo con «suelda» (sale a
# soldar: el registro primero) o «soloRegistro» (sale, pero solo hasta el registro).
# Con 0 partidas solo comprueba las reglas.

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

# Lo que tiene que salir por cada boca en los turnos 1 a `hasta`, según el mapa: "turno:boca" -> clase.
static func _lo_que_toca(hasta: int) -> Dictionary:
	var out := {}
	var bocas: Array = Data.chapter(CAPITULO).breaches
	for i in bocas.size():
		var b: Dictionary = bocas[i]
		if b.get("floor", false):
			if int(b.burst) <= hasta: out["%d:%d" % [int(b.burst), i]] = b.cls[0]
			continue
		var n := 0
		var t := int(b.get("first", 1))
		while t <= hasta:
			out["%d:%d" % [t, i]] = b.cls[n % b.cls.size()]
			n += 1
			t += int(b.get("every", 2))
	return out


func reglas() -> void:
	var s := nueva()
	ok(s.w == 17 and s.h == 19, "el mapa mide 17 x 19")
	ok(s.get("dark", false) and s.has("gloom"), "la sala está a oscuras, y lejos de la luz se apunta peor")
	ok(s.get("kind") == "deshielo" and s.breaches.size() == 10, "diez bocas: nueve conductos y el registro del piso")
	ok(s.breaches.filter(func(b): return b.x == 0 or b.x == 16).size() == 4, "cuatro de los conductos están en los costados")
	ok(enjambre(s).size() == 2, "dos cortadores al empezar")
	ok(Game.pending_units(s, "player").size() == 6, "seis tripulantes")
	ok(Game.thaw_in(s) == 8, "el deshielo dura ocho turnos")
	ok(not s.has("gust") and Game.gust_in(s) == -1, "acá no hay racha")
	var salidas := 0
	for y in range(s.h):
		for x in range(s.w):
			if Game.is_exit(s, x, y): salidas += 1
	ok(salidas == 0, "de esta sala no hay retirada: no tiene salida")
	for b in s.breaches:
		ok(s.tiles[b.y][b.x] == ("G" if b.floor else "V"), "conducto %d sobre su casilla" % b.id)
		ok(Game._free_near(s, b) != null, "conducto %d con sitio por donde salir" % b.id)
	var registro: Dictionary = s.breaches[9]
	ok(registro.floor and registro.x == 8 and registro.y == 17 and registro.burst == 5 and registro.warn == 2, "el registro está al fondo de proa: revienta en el turno 5 y se avisa desde el 2")
	var caps: Array = Game.pods(s)
	ok(caps.size() == 2, "dos cápsulas en deshielo")
	var c1: Dictionary = Game.unit_by_id(s, "capsula1")
	var c2: Dictionary = Game.unit_by_id(s, "capsula2")
	ok(c1.x == 6 and c1.y == 9 and c2.x == 10 and c2.y == 9, "las dos en la tarima, una a cada lado de la consola")
	ok(c1.hp == 12 and c1.has("cosa") and c1.team == "ally" and c1.mov == 0, "cada una es una cosa con 12 de vida")
	ok(s.tiles[9][6] == "P" and s.tiles[9][10] == "P" and s.tiles[9][8] == "M", "paradas en su muelle")
	var mirando := 0
	for u in s.units:
		if u.team == "player":
			ok(s.tiles[u.y][u.x] == "T" and absi(u.y - 9) == 1, "%s arranca en la tarima" % u.id)
			if u.dir == [0, -1 if u.y == 8 else 1]: mirando += 1
	ok(mirando == 6, "tres miran a popa y tres a proa")
	ok(Game.unit_by_id(s, "robles") == null and Game.unit_by_id(s, "dante") == null, "Robles y Dante todavía duermen")
	var libres := 0
	for d in Game.DIRS:
		if Game.can_step(s, 6, 9, 6 + d[0], 9 + d[1]): libres += 1
		if Game.can_step(s, 10, 9, 10 + d[0], 9 + d[1]): libres += 1
	ok(libres == 8, "cada cápsula tiene los cuatro costados libres")
	var cap: Dictionary = Data.chapter(CAPITULO)
	for b in s.breaches:
		var cuando: int = int(cap.breaches[b.id].burst) if b.floor else int(cap.breaches[b.id].get("first", 1))
		ok(Game.entry_in(s, b) == cuando - 1, "conducto %d: lo primero sale cuando toca" % b.id)

	# nadie pasa por la casilla de una cápsula
	var q := poner(s, "quiroga", 5, 9)
	var reach := Game.reachable(s, q)
	ok(not reach.has(Game.key(6, 9)), "por la casilla de una cápsula no se pasa")
	ok(reach.has(Game.key(6, 10)) and reach[Game.key(7, 9)].cost == 4, "hay que rodearla")
	var e0: Dictionary = enjambre(s)[0]
	e0.x = 5
	e0.y = 10
	poner(s, "quiroga", 7, 8)
	ok(not Game.reachable(s, e0).has(Game.key(6, 9)), "el enjambre tampoco")
	# las cunas cortan el paso pero no los disparos; los mamparos, las dos cosas
	ok(s.tiles[3][3] == "K" and s.tiles[3][8] == "Q" and not Game.walkable(s, 3, 3) and not Game.walkable(s, 8, 3) and not Data.OPAQUE.has("K") and not Data.OPAQUE.has("Q"), "por una cuna no se pasa, pero se dispara por encima")
	ok(Data.OPAQUE.has("W") and Data.OPAQUE.has("M"), "los mamparos y la consola tapan los disparos")
	var ocupadas := 0
	var vacias := 0
	for fila in s.tiles:
		for ch in fila:
			if ch == "Q": ocupadas += 1
			if ch == "K": vacias += 1
	ok(ocupadas == 6 and vacias == 12, "tres cunas con alguien durmiendo y seis vacías (cada una ocupa dos casillas)")

	# el roedor va derecho a la cápsula y la muerde
	s = nueva()
	sin_enjambre(s)
	var r := bicho(s, "roedor", 3, 1)             # recién salido del conducto de popa
	var plan := AI.plan_enemy(s, r)
	ok(plan.action == null and absi(plan.x - 6) + absi(plan.y - 9) < absi(3 - 6) + absi(1 - 9), "el roedor sale del conducto derecho hacia la cápsula: la sala es grande y no llega en un turno")
	_aplicar(s, r, plan)
	r.acted = false
	plan = AI.plan_enemy(s, r)
	ok(plan.action != null and plan.action.type == "attack" and plan.action.target == "capsula1", "al segundo turno ya la muerde")
	var r2 := bicho(s, "roedor", 13, 17)          # y lo mismo desde la otra punta
	_aplicar(s, r2, AI.plan_enemy(s, r2))
	r2.acted = false
	var plan2 := AI.plan_enemy(s, r2)
	ok(plan2.action != null and plan2.action.target == "capsula2", "y desde proa, a la otra")
	r2.alive = false
	var f := Game.forecast(s, r, Game.unit_by_id(s, "capsula1"), plan.x, plan.y)
	ok(f.out.dmg == 3 and f.out.hit == 100 and f.out.times == 1 and f.back == null, "cada mordida saca 3: no falla, no repite y la cápsula no contesta")
	var ev := _aplicar(s, r, plan)
	ok(Game.unit_by_id(s, "capsula1").hp == 9 and ev.any(func(e): return e.t == "strike" and e.to == "capsula1"), "la cápsula queda en 9")
	# aunque tenga tripulación al lado
	s = nueva()
	sin_enjambre(s)
	r = bicho(s, "roedor", 5, 6)
	poner(s, "nico", 5, 7)
	poner(s, "quiroga", 6, 6)
	plan = AI.plan_enemy(s, r)
	ok(plan.action != null and str(plan.action.target).begins_with("capsula"), "el roedor no se entretiene con la tripulación")
	ok(AI.build_threat(s).is_empty(), "y no cuenta como amenaza para la gente")
	# si le tapan los cuatro costados de la única que queda, se queda cerca
	Game.unit_by_id(s, "capsula2").alive = false
	poner(s, "quiroga", 5, 9)
	poner(s, "nico", 7, 9)
	poner(s, "noemi", 6, 10)
	poner(s, "maidana", 6, 8)
	plan = AI.plan_enemy(s, r)
	ok(plan.action == null, "con los cuatro costados cubiertos no llega a morder")
	# sin cápsulas, pelea como cualquiera
	for c in Game.pods(s): c.alive = false
	poner(s, "noemi", 5, 7)
	plan = AI.plan_enemy(s, r)
	ok(plan.action != null and plan.action.type == "attack" and Game.unit_by_id(s, plan.action.target).team == "player", "sin cápsulas, muerde a quien tenga cerca")
	ok(not AI.build_threat(s).is_empty(), "y entonces sí es una amenaza")

	# el cortador no toca las cápsulas
	s = nueva()
	sin_enjambre(s)
	var cor := bicho(s, "cortador", 5, 9)          # pegado a la cápsula de Robles
	plan = AI.plan_enemy(s, cor)
	ok(plan.action != null and plan.action.type == "attack" and not Game.unit_by_id(s, plan.action.target).has("cosa"), "el cortador deja la cápsula y va por la tripulación")

	# la médica repara una cápsula igual que cura a un compañero; los demás, no
	s = nueva()
	sin_enjambre(s)
	Game.unit_by_id(s, "capsula1").hp = 6
	var noemi := poner(s, "noemi", 6, 10)
	var cura: Array = Game.commands_at(s, noemi).heal
	ok(cura.size() == 1 and cura[0].id == "capsula1", "parada al lado de la cápsula dañada, a Noemí le sale curarla")
	ok(Game.commands_at(s, poner(s, "greta", 5, 9)).heal.is_empty(), "a quien no cura, no")
	ev = Game.act_heal(s, noemi, Game.unit_by_id(s, "capsula1"))
	ok(Game.unit_by_id(s, "capsula1").hp == 12 and ev.any(func(e): return e.t == "heal" and e.to == "capsula1" and e.amount == 6), "y la deja entera")
	ok(Game.commands_at(s, poner(s, "ibarra", 7, 9)).adre.is_empty() and not s.flags.get("adrenalina", false), "con la médica a bordo todavía no hay adrenalina")
	# la lanza de Maidana la golpea si queda en la línea
	var mai := poner(s, "maidana", 6, 11)
	poner(s, "noemi", 8, 11)
	poner(s, "greta", 9, 10)
	poner(s, "ibarra", 7, 10)
	var presa := bicho(s, "cortador", 6, 8)
	f = Game.forecast(s, mai, presa, 6, 11)
	ok(f.out == null and not Game.targets_from(s, mai, 6, 11).has(presa), "a tres casillas la lanza no llega")
	mai = poner(s, "maidana", 6, 10)
	f = Game.forecast(s, mai, presa, 6, 10)
	ok(f.get("also", []).size() == 1 and f.also[0].u.id == "capsula1" and f.also[0].st.dmg == 12, "la lanza que atraviesa golpea de lleno la cápsula que tiene delante")
	ok(f.out != null and f.out.dmg == 7, "y al de atrás le llega la mitad")
	ev = Game.act_attack(s, mai, presa)
	ok(not Game.unit_by_id(s, "capsula1").alive and ev.any(func(e): return e.t == "die" and e.id == "capsula1"), "y la rompe")
	ok(s.result == null, "con una cápsula entera la sala sigue en juego")
	ok(not ev.any(func(e): return e.t == "xp" and e.id == "maidana" and e.n > 20), "romper una cápsula no da experiencia")

	# la penumbra: lejos de la luz de la tarima, la tripulación apunta peor
	s = nueva()
	sin_enjambre(s)
	ok(Game.gloom_at(s, 8, 8) == 0 and Game.gloom_at(s, 8, 6) == 0 and Game.gloom_at(s, 3, 9) == 0, "en la tarima y hasta dos casillas de ella no hay penumbra")
	ok(Game.gloom_at(s, 8, 5) == 6 and Game.gloom_at(s, 2, 9) == 6 and Game.gloom_at(s, 8, 4) == 12, "desde la tercera, 6 de acierto menos por casilla")
	ok(Game.gloom_at(s, 8, 1) == 30 and Game.gloom_at(s, 1, 1) == 30 and Game.gloom_at(s, 15, 17) == 30, "hasta 30 en las puntas de la sala")
	var nico := poner(s, "nico", 8, 2)
	nico.skl = 0
	var lejos := bicho(s, "cortador", 8, 1)
	var a_oscuras: Dictionary = Game.forecast(s, nico, lejos)
	s.flags["thawed"] = true
	var con_luz: Dictionary = Game.forecast(s, nico, lejos)
	s.flags.erase("thawed")
	ok(con_luz.out.hit < 100 and con_luz.out.hit - a_oscuras.out.hit == Game.gloom_at(s, 8, 2) and Game.gloom_at(s, 8, 2) == 24, "a oscuras Nico acierta %d; con luz, %d" % [a_oscuras.out.hit, con_luz.out.hit])
	ok(a_oscuras.back.hit == con_luz.back.hit, "al enjambre la oscuridad no le afecta")
	ok(a_oscuras.out.dmg == con_luz.out.dmg, "y el golpe es el mismo: lo que baja es el acierto")
	lejos.alive = false
	var cerca := bicho(s, "cortador", 8, 7)
	nico = poner(s, "nico", 8, 8)
	a_oscuras = Game.forecast(s, nico, cerca)
	s.flags["thawed"] = true
	ok(Game.forecast(s, nico, cerca).out.hit == a_oscuras.out.hit and Game.gloom_at(s, 8, 1) == 0, "desde la tarima se acierta igual, y con la sala prendida no hay penumbra en ningún lado")

	# soldar un conducto
	s = nueva()
	sin_enjambre(s)
	var greta := poner(s, "greta", 3, 1)
	var cmd: Dictionary = Game.commands_at(s, greta)
	ok(cmd.seal.size() == 1 and cmd.seal[0].id == 0, "Greta suelda el conducto que tiene al lado")
	ev = Game.act_seal(s, greta, cmd.seal[0])
	ok(s.tiles[0][3] == "v" and not s.breaches[0].open and Game.entry_in(s, s.breaches[0]) == -1, "soldado, por ahí no sale nada más")
	ok(Game.sealed_count(s) == 1 and Game.open_breaches(s).size() == 9, "queda anotado: uno soldado, nueve abiertos")
	ok(ev.any(func(e): return e.t == "seal" and e.closed) and ev.any(func(e): return e.t == "xp" and e.id == "greta"), "y deja experiencia")
	# los de los costados también
	Game.start_phase(s, "player")
	greta = poner(s, "greta", 1, 2)
	cmd = Game.commands_at(s, greta)
	ok(cmd.seal.size() == 1 and cmd.seal[0].id == 3, "los conductos de los costados se sueldan igual")
	# el del medio de popa, el de los cortadores, lleva dos pasadas
	greta = poner(s, "greta", 8, 1)
	Game.act_seal(s, greta, s.breaches[2])
	ok(s.breaches[2].open and s.tiles[0][8] == "V" and Game.entry_in(s, s.breaches[2]) == 0, "el conducto de los cortadores, con una pasada, sigue abierto")
	Game.start_phase(s, "player")
	Game.act_seal(s, greta, s.breaches[2])
	ok(not s.breaches[2].open and s.tiles[0][8] == "v", "con dos queda soldado")
	# el registro del piso lleva dos pasadas, y soldado aguanta
	Game.start_phase(s, "player")
	greta = poner(s, "greta", 8, 16)
	cmd = Game.commands_at(s, greta)
	ok(cmd.seal.size() == 1 and cmd.seal[0].floor, "el registro del piso también se suelda")
	Game.act_seal(s, greta, s.breaches[9])
	ok(s.breaches[9].open and s.tiles[17][8] == "G", "con una pasada todavía no")
	Game.start_phase(s, "player")
	Game.act_seal(s, greta, s.breaches[9])
	ok(not s.breaches[9].open and s.tiles[17][8] == "Z", "con dos queda soldado")
	for i in range(6): pasar(s)
	ok(s.tiles[17][8] == "Z" and not enjambre(s).any(func(e): return e.cls == "perforador"), "y el perforador no sale")

	# lo que sale por los conductos, turno por turno
	s = nueva()
	sin_enjambre(s)
	# (la tripulación arranca en la tarima, lejos de las bocas)
	var salio := {}
	for t in range(1, 8):
		for e in pasar(s):
			if e.t == "spawn": salio["%d:%d" % [t, e.breach]] = Game.unit_by_id(s, e.id).cls
		for e in enjambre(s): e.alive = false   # para que no se llene la sala
	var espera := _lo_que_toca(7)
	ok(salio == espera, "por cada conducto sale lo que toca, cuando toca: %s (se esperaba %s)" % [salio, espera])
	ok(salio.get("5:9") == "perforador", "el perforador sube por el registro al final del turno 5")
	ok(s.tiles[17][8] == "O" and not s.breaches[9].open and Game.commands_at(s, poner(s, "greta", 8, 16)).seal.is_empty(), "el registro reventó: ya no hay qué soldar")
	# el perforador sale a cazar
	s = nueva()
	sin_enjambre(s)
	for t in range(1, 6):
		pasar(s)
		for e in enjambre(s):
			if e.cls != "perforador": e.alive = false
	var perf: Array = enjambre(s)
	ok(perf.size() == 1 and perf[0].ai == "hunt" and perf[0].leash == null, "el perforador no se queda cuidando el registro: sale a cazar")
	var antes: int = absi(perf[0].x - 8) + absi(perf[0].y - 10)
	var pp := AI.plan_enemy(s, perf[0])
	ok(absi(pp.x - 8) + absi(pp.y - 10) < antes, "y va hacia la tarima")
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
	var del_uno: Array = _lo_que_toca(1).values()
	ok(nuevos.size() == del_uno.size() and nuevos.filter(func(e): return e.cls == "roedor" and e.ai == "roe").size() == del_uno.count("roedor"), "los roedores salen con su manía")
	ok(nuevos.filter(func(e): return e.cls == "cortador" and e.ai == "hunt" and e.x == 8 and e.y == 1).size() == 1, "y por el medio de popa, un cortador que sale a cazar")
	ok(ev.any(func(e): return e.t == "spawn" and e.breach == 0 and e.x == 3 and e.y == 1) and ev.any(func(e): return e.t == "spawn" and e.breach == 5 and e.x == 3 and e.y == 17), "salen por la boca del conducto")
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
	var otro := bicho(s, "cortador", 12, 3)
	ok(s.turn == 8 and not s.flags.get("thawed", false), "en el turno 8 todavía duermen")
	ev = pasar(s)
	var robles = Game.unit_by_id(s, "robles")
	var dante = Game.unit_by_id(s, "dante")
	ok(ev.filter(func(e): return e.t == "wake").size() == 2 and ev.any(func(e): return e.t == "thawed"), "al terminar el turno 8 despiertan los dos")
	ok(robles != null and robles.team == "player" and robles.x == 6 and robles.y == 9 and not robles.acted, "Robles sale de su cápsula, listo para pelear")
	ok(dante != null and dante.cls == "infante" and dante.x == 10 and dante.hp == dante.maxhp, "y Dante de la suya, entero aunque la hubieran mordido")
	ok(robles.has("xp") and robles.lvl == 4 and dante.lvl == 3 and Game.weapon_of(robles).min == 2, "la tropa llega con su nivel y sus armas")
	ok(Game.pods(s).is_empty() and Game.thaw_in(s) == 0 and s.turn == 9, "ya no quedan cápsulas en el tablero")
	ok(s.breaches.all(func(b): return Game.entry_in(s, b) == -1), "y no entra más enjambre")
	ok(s.result == null, "pero queda un bicho: la sala no está limpia")
	var sal := enjambre(s).size()
	pasar(s)
	ok(enjambre(s).size() == sal, "en el turno 9 no sale nada")
	ok(Game.pending_units(s, "player").size() == 8, "ocho para mover")
	otro.hp = 1
	poner(s, "nico", 12, 4)
	Game.start_phase(s, "player")
	nico = Game.unit_by_id(s, "nico")
	nico.skl = 60
	ev = Game.act_attack(s, nico, otro)
	ok(s.result == "victory" and s.reason == "deshielo", "con la sala limpia se gana")

	# si el deshielo termina con la sala ya limpia, se gana ahí mismo
	s = nueva()
	sin_enjambre(s)
	for b in s.breaches: b.open = false
	for t in range(1, 9): ev = pasar(s)
	ok(s.result == "victory" and ev.any(func(e): return e.t == "wake"), "deshielo terminado y sala limpia: victoria")

	# quien duerme en una cápsula que se rompe muere; las dos, y la sala se pierde
	s = nueva()
	sin_enjambre(s)
	c1 = Game.unit_by_id(s, "capsula1")
	c1.hp = 3
	r = bicho(s, "roedor", 5, 6)
	ev = _aplicar(s, r, AI.plan_enemy(s, r))
	ok(not c1.alive and s.result == null, "una cápsula rota: la sala sigue")
	ok(not ev.any(func(e): return e.t == "flee"), "y nadie sale corriendo todavía")
	r.alive = false
	for b in s.breaches: b.open = false
	for t in range(1, 9): ev = pasar(s)
	ok(Game.unit_by_id(s, "robles") == null and Game.unit_by_id(s, "dante") != null, "de la rota no sale nadie")
	var leg: Dictionary = Game.legado(s)
	ok(leg.caidos.any(func(c): return c.id == "robles" and c.get("capsula", false) and not c.get("dormido", false)) and leg.tripulacion.has("dante"), "Robles murió en su cápsula: es una baja definitiva, y eso pasa al capítulo siguiente")
	ok(leg.caidos.size() == 1 and s.sleepers.size() == 3, "con la sala asegurada, los tres de las cunas frías no faltan: %s" % [leg.caidos])
	ok(leg.lealtad.is_empty(), "por Robles no cambia la lealtad de nadie: %s" % [leg.lealtad])
	s = nueva()
	sin_enjambre(s)
	Game.unit_by_id(s, "capsula1").alive = false
	c2 = Game.unit_by_id(s, "capsula2")
	c2.hp = 3
	r = bicho(s, "roedor", 11, 6)
	ev = _aplicar(s, r, AI.plan_enemy(s, r))
	ok(s.result == "retreat" and s.reason == "capsulas", "sin cápsulas la sala se da por perdida: no es el fin de la campaña")
	var huyen: Array = ev.filter(func(e): return e.t == "flee")
	ok(huyen.size() == 1 and huyen[0].ids.size() == 6, "y los seis que siguen en pie salen corriendo, sin que nadie lo ordene")
	ok(s.units.filter(func(u): return u.team == "player" and u.alive and u.escaped).size() == 6, "quedan fuera de la sala, vivos")
	ok(ev.find(huyen[0]) < ev.find(ev.filter(func(e): return e.t == "result")[0]), "primero huyen, después se cierra la sala")
	leg = Game.legado(s)
	ok(leg.prestigio == -1 and leg.salas == ["nave2"] and not leg.perdida, "cuesta prestigio, y queda anotado que la sala de relevo se cedió")
	var muertos: Array = leg.caidos.filter(func(c): return not c.get("dormido", false)).map(func(c): return c.id)
	var frios: Array = leg.caidos.filter(func(c): return c.get("dormido", false)).map(func(c): return c.id)
	ok(muertos == ["robles", "dante"] and leg.tripulacion.size() == 6, "Robles y Dante murieron en sus cápsulas: no se los recupera; los seis siguen: %s" % [muertos])
	ok(frios == ["clara", "vera", "duarte"], "y los tres de las cunas frías quedan dormidos en la sala perdida: a ellos sí se los puede ir a buscar: %s" % [frios])
	ok(leg.lealtad == {"nico": -1}, "Dante murió en su cápsula: Nico deja de ser leal al capitán: %s" % [leg.lealtad])
	var s3: Dictionary = nueva(7, leg)
	ok(Game.pods(s3).is_empty(), "de vuelta en esa sala, las cápsulas de Robles y Dante ya no están")
	ok(s3.legado.lealtad == {"nico": -1} and Game.legado(s3).lealtad == {"nico": -1}, "y la lealtad pasa de capítulo en capítulo sin volver a contarse")

	# la lealtad de los hermanos: depende de que el otro siga vivo
	s = nueva()
	sin_enjambre(s)
	for b in s.breaches: b.open = false
	for t in range(1, 9): pasar(s)
	leg = Game.legado(s)
	ok(s.result == "victory" and leg.lealtad.is_empty() and leg.tripulacion.has("dante") and leg.tripulacion.has("nico"), "con los dos hermanos vivos, la lealtad de ninguno cambia: %s" % [leg.lealtad])
	s = nueva()
	sin_enjambre(s)
	for b in s.breaches: b.open = false
	Game.unit_by_id(s, "nico").alive = false
	for t in range(1, 9): pasar(s)
	leg = Game.legado(s)
	ok(leg.lealtad == {"dante": -1} and leg.tripulacion.has("dante"), "si Nico cae, es Dante el que deja de ser leal al capitán: %s" % [leg.lealtad])
	s = nueva()
	sin_enjambre(s)
	for b in s.breaches: b.open = false
	for t in range(1, 9): pasar(s)
	Game.unit_by_id(s, "dante").alive = false
	leg = Game.legado(s)
	ok(leg.lealtad == {"nico": -1} and leg.caidos.any(func(c): return c.id == "dante" and not c.get("capsula", false)), "si Dante cae ya despierto, lo mismo que si muere en su cápsula: %s" % [leg.lealtad])
	var sala1: Dictionary = Game.create_game(Data.chapter("chapter_nave1"), 3)
	Game.unit_by_id(sala1, "nico").alive = false
	sala1.result = "victory"
	leg = Game.legado(sala1)
	ok(leg.lealtad == {"dante": -1}, "y si Nico cae en la sala de popa, Dante ya despierta sin lealtad al capitán: %s" % [leg.lealtad])

	# no hay retirada, y sin nadie en pie es derrota
	s = nueva()
	var alguno := false
	for u in Game.pending_units(s, "player"):
		for n in Game.reachable(s, u).values():
			if Game.commands_at(s, u, n.x, n.y).escape: alguno = true
	ok(not alguno, "nadie tiene por dónde retirarse")
	for u in s.units:
		if u.team == "player" and u.id != "nico": u.alive = false
	Game._kill(s, Game.unit_by_id(s, "nico"), [], "combat")
	ok(s.result == "defeat", "sin nadie en pie: derrota")

	# el relevo: si cae Greta, Nico toma el soplete y le lleva el doble, hasta que aprende el oficio
	s = nueva()
	ev = []
	Game._kill(s, Game.unit_by_id(s, "greta"), ev, "combat")
	nico = Game.unit_by_id(s, "nico")
	ok(nico.cls == "relevo" and ev.any(func(e): return e.t == "relief") and s.breaches[2].need == 4 and s.breaches[9].need == 4, "si cae Greta, Nico la releva: el doble de pasadas")
	ok(s.breaches[0].need == 2, "también en los conductos de una pasada")
	ev = []
	Game.gain_xp(s, nico, 100, ev)
	ok(Game.skill_options(nico) == ["oficio"], "al subir de nivel, lo único que puede elegir es el oficio")
	Game.pick_skill(s, nico, "oficio")
	ok(s.breaches[2].need == 2 and s.breaches[9].need == 2 and s.breaches[0].need == 1, "y con el oficio suelda al ritmo de Greta")

	# la adrenalina: se autoriza si la médica ya no está
	var popa: Dictionary = Data.chapter("chapter_nave1")
	var s1: Dictionary = Game.create_game(popa, 3)
	Game._kill(s1, Game.unit_by_id(s1, "noemi"), [], "combat")
	s1.result = "victory"
	s = nueva(1, Game.legado(s1))
	sin_enjambre(s)
	ok(s.flags.get("adrenalina", false) and Game.unit_by_id(s, "noemi") == null, "sin Noemí, en la sala de relevo el capitán autoriza la adrenalina")
	ok(s.units.filter(func(u): return u.team == "player" and u.get("adre", 0) == 1).size() == 5 and not Game.unit_by_id(s, "capsula1").has("adre"), "una dosis por tripulante; las cápsulas no llevan")
	var ib: Dictionary = Game.unit_by_id(s, "ibarra")
	ib.hp = 4
	var gr: Dictionary = Game.unit_by_id(s, "greta")
	ok(Game.commands_at(s, ib).adre.size() == 1 and is_same(Game.commands_at(s, ib).adre[0], ib), "Ibarra, herido, puede aplicarse la suya")
	Game.unit_by_id(s, "capsula1").hp = 5
	poner(s, "greta", 6, 10)
	ok(not Game.commands_at(s, gr).adre.any(func(o): return o.has("cosa")), "a una cápsula no se le aplica")
	for b in s.breaches: b.open = false
	for t in range(1, 9): pasar(s)
	ok(Game.unit_by_id(s, "robles").get("adre", 0) == 1 and Game.unit_by_id(s, "dante").get("adre", 0) == 1, "quien despierta también trae su dosis")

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
	# la médica que venía con la cura a distancia de antes llega con la cura propia
	s1 = Game.create_game(popa, 3)
	Game.unit_by_id(s1, "noemi").skills = ["curaLejos"]
	s1.result = "victory"
	s = nueva(1, Game.legado(s1))
	ok(Game.unit_by_id(s, "noemi").skills == ["curaPropia"], "una habilidad que ya no existe pasa a la que la reemplaza")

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
	ok(s.breaches[2].need == 4 and s.breaches[0].need == 2 and s.breaches[9].need == 4, "soldando al doble de pasadas")
	ok(not Game.commands_at(s, poner(s, "nico", 3, 1)).seal.is_empty(), "y suelda los conductos")
	# y si en popa ya había aprendido el oficio, acá suelda como Greta
	s1 = Game.create_game(popa, 3)
	Game._kill(s1, Game.unit_by_id(s1, "greta"), [], "combat")
	var n1: Dictionary = Game.unit_by_id(s1, "nico")
	Game.gain_xp(s1, n1, 100, [])
	Game.pick_skill(s1, n1, "oficio")
	s1.result = "victory"
	s = nueva(1, Game.legado(s1))
	ok(s.flags.get("oficio", false) and not Game.lento(s) and s.breaches[2].need == 2 and s.breaches[0].need == 1, "con el oficio aprendido en popa, en la sala de relevo ya no tarda el doble")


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
			var texto: String = l.get("text", "")
			ok(texto != "" or l.has("fx"), "una línea sin texto es un efecto (%s)" % nombre)
			ok(not l.has("fx") or ["telon", "mapa", "apagon"].has(l.fx), "efecto conocido: %s" % l.get("fx", ""))
			var palabras: Array = signos.sub(texto.to_lower(), " ", true).split(" ", false)
			for p in prohibidas:
				ok(not palabras.has(p), "«%s» no es español neutro: %s" % [p, texto])
			for w in (l.who if l.get("who") is Array else ([l.who] if l.has("who") else [])):
				ok(ids.has(w), "habla alguien que existe: %s" % w)
			for c in l.get("si", []):
				var k: String = str(c).trim_prefix("!")
				ok(["perdida", "bajas", "una_baja", "varias_bajas", "desprestigio", "relevo", "oficio", "adrenalina"].has(k) or ((k.begins_with("con:") or k.begins_with("sin:")) and ids.has(k.substr(4))), "condición conocida: %s" % c)
	ok(lineas >= 40 and cap.script.has("intro") and cap.script.has("registro") and cap.script.has("despertar") and cap.script.has("final") and cap.script.has("capsulas"), "están las cinco escenas")
	ok(cap.script.intro[0].get("fx") == "telon" and cap.script.final[0].get("fx") == "telon", "la charla del pasillo y la del final son de retrato a retrato, sin el mapa")
	var orden: Array = cap.script.intro.map(func(l): return l.get("fx", ""))
	ok(orden.find("telon") < orden.find("mapa") and orden.find("mapa") < orden.find("apagon"), "el mapa aparece al llegar, con luz, y recién después se corta")
	var iniciado := -1
	for n in cap.script.intro.size():
		if str(cap.script.intro[n].get("text", "")).begins_with("Iniciado"): iniciado = n
	ok(iniciado > orden.find("mapa") and iniciado < orden.find("apagon"), "el deshielo arranca con la sala prendida")
	# lo que dice cada uno al caer, y quién es
	for id in ids:
		var e: Dictionary = Data.ELENCO.get(id, {})
		ok(str(e.get("cae", "")) != "" and str(e.get("lore", "")) != "" and str(e.get("cargo", "")) != "", "%s tiene cargo, historia y última línea" % id)
		for campo in ["cae", "lore", "cargo"]:
			var palabras: Array = signos.sub(str(e.get(campo, "")).to_lower(), " ", true).split(" ", false)
			for p in prohibidas:
				ok(not palabras.has(p), "«%s» no es español neutro (%s de %s)" % [p, campo, id])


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


# nadie_suelda: quien suelda no sale de la luz: pelea como los demás. Es lo que hace el bot
# si no se le dice otra cosa, porque ir solo hasta una boca, a oscuras, sale caro. Con
# «suelda» va (el registro primero); con «soloRegistro», al registro del fondo y a nada más.
static var solo_registro := false
static var nadie_suelda := true


static func _sellar(s: Dictionary, u: Dictionary, threat: Array, solo: Array = []) -> bool:
	var punta: int = PUNTA.get(u.id, 1)
	var orden := [9, 5, 6, 7, 8, 2, 0, 1, 3, 4] if punta == 1 else [9, 2, 0, 1, 3, 4, 5, 6, 7, 8]
	if solo_registro: orden = [9]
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
					var hace_falta: bool = (o.maxhp - o.hp >= 6) if o.has("cosa") else (o.hp * 2 <= o.maxhp)     # también repara las cápsulas
					if hace_falta and not hecho:
						Game.move_unit(s, u, n.x, n.y)
						Game.act_heal(s, u, o)
						hecho = true
			if hecho: continue
		# malherido y con su dosis: se la aplica
		if int(u.get("adre", 0)) > 0 and u.hp * 3 <= u.maxhp and not urgente and Game.commands_at(s, u).adre.has(u):
			Game.act_adrenaline(s, u, u)
			continue
		# quien releva a la ingeniera tarda el doble: no sale de la luz a soldar, pelea
		if Game.class_of(u).get("seals", false) and Game.thaw_in(s) > 1 and not s.flags.get("relief", false) and not nadie_suelda:
			if _sellar(s, u, threat, [9]): continue                       # el registro primero: revienta en el turno 5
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
	if casos.has("soloRegistro"):                 # quien suelda sale de la luz, pero solo hasta el registro
		solo_registro = true
		nadie_suelda = false
		casos.erase("soloRegistro")
	if casos.has("suelda"):                       # quien suelda sale de la luz: el registro primero, después los conductos
		nadie_suelda = false
		casos.erase("suelda")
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
		if casos.has("sinNoemi"):
			var s3: Dictionary = Game.create_game(popa, 1)
			Game._kill(s3, Game.unit_by_id(s3, "noemi"), [], "combat")
			s3.result = "victory"
			medir(n, ver, Game.legado(s3), "sin Noemí (con adrenalina)")
	quit(1 if fallas > 0 else 0)
