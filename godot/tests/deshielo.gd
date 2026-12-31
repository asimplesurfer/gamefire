extends SceneTree
# La sala de relevo (campaña de la nave, capítulo 2: Deshielo). Primero comprueba las
# reglas propias del nivel: las cápsulas, el roedor, los conductos y lo que sale por ellos,
# el registro del piso, el deshielo, los finales y lo que pasa de un capítulo al otro.
# Después lo juega muchas veces con un jugador automático sencillo, para medir la
# dificultad. El jugador automático reparte a la tripulación en las dos alas, mata primero
# al roedor que tiene una cápsula a tiro, suelda los conductos de su ala con quien suelde y
# no planea más de un turno.
#
#   godot --headless --path godot --script res://tests/deshielo.gd -- [partidas] [ver] [entera] [perdida] [sinGreta] [sinNoemi] [dosBajas] [suelda] [soloRegistro] [una] [tres] [corto] [muro] [sinCalor]
#
# «ver» imprime la primera partida turno por turno; «entera» la juega con la tripulación
# entera (es lo que hace si no se pide ningún caso); «perdida», como si la sala de popa se
# hubiera perdido; «sinGreta», sin la ingeniera (Nico de relevo); «sinNoemi», sin la médica
# (con adrenalina). Quien suelda se queda en la luz, peleando, salvo con «suelda» (sale a
# soldar: el registro primero) o «soloRegistro» (sale, pero solo hasta el registro).
# «dosBajas», sin Ibarra ni Maidana (el caso en que el juego deja elegir cuántas cápsulas).
# Las decisiones de antes del deshielo: «una» o «tres» cápsulas en lugar de dos, y «corto»
# para el ciclo cortado.
# Con 0 partidas solo comprueba las reglas.

const Data = preload("res://src/data/data.gd")
const Game = preload("res://src/core/game.gd")
const AI = preload("res://src/core/ai.gd")

const CAPITULO := "chapter_nave2"
const TOPE := 40
const ORDEN := ["quiroga", "ibarra", "nico", "maidana", "greta", "noemi", "robles", "dante", "clara"]
const SIGLAS := {"quiroga": "Q", "ibarra": "I", "nico": "N", "maidana": "A", "greta": "G", "noemi": "O", "robles": "R", "dante": "D", "clara": "C"}
const TROPA := ["robles", "dante", "clara"]         # los que pueden salir de una cápsula
# a qué punta de la sala mira cada uno (0 popa, arriba; 1 proa, abajo), como lo reparte el capitán
const PUNTA := {"quiroga": 0, "maidana": 0, "nico": 0, "ibarra": 1, "noemi": 1, "greta": 1, "robles": 0, "dante": 1, "clara": 0}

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
	ok(registro.floor and registro.x == 8 and registro.y == 16 and registro.burst == 5 and registro.warn == 2, "el registro está al fondo de proa: revienta en el turno 5 y se avisa desde el 2")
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
	ok(["clara", "dante", "robles"].all(func(id): return Game.unit_by_id(s, id) == null) and c1.wakes.id == "clara" and c2.wakes.id == "dante", "Clara y Dante todavía duermen en las suyas, y Robles en su cuna")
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
	ok(s.tiles[3][3] == "K" and s.tiles[3][5] == "Q" and not Game.walkable(s, 3, 3) and not Game.walkable(s, 5, 3) and not Data.OPAQUE.has("K") and not Data.OPAQUE.has("Q"), "por una cuna no se pasa, pero se dispara por encima")
	ok(Data.OPAQUE.has("W") and Data.OPAQUE.has("M"), "los mamparos y la consola tapan los disparos")
	var ocupadas := 0
	var vacias := 0
	for fila in s.tiles:
		for ch in fila:
			if ch == "Q": ocupadas += 1
			if ch == "K": vacias += 1
	ok(ocupadas == 2 and vacias == 16, "una cuna con alguien durmiendo y ocho vacías (cada una ocupa dos casillas)")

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
	var cor := bicho(s, "cortador", 5, 9)          # pegado a la cápsula de babor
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
	greta = poner(s, "greta", 8, 15)
	cmd = Game.commands_at(s, greta)
	ok(cmd.seal.size() == 1 and cmd.seal[0].floor, "el registro del piso también se suelda")
	Game.act_seal(s, greta, s.breaches[9])
	ok(s.breaches[9].open and s.tiles[16][8] == "G", "con una pasada todavía no")
	Game.start_phase(s, "player")
	Game.act_seal(s, greta, s.breaches[9])
	ok(not s.breaches[9].open and s.tiles[16][8] == "Z", "con dos queda soldado")
	for i in range(6): pasar(s)
	ok(s.tiles[16][8] == "Z" and not enjambre(s).any(func(e): return e.cls == "perforador"), "y el perforador no sale")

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
	ok(s.tiles[16][8] == "O" and not s.breaches[9].open and Game.commands_at(s, poner(s, "greta", 8, 15)).seal.is_empty(), "el registro reventó: ya no hay qué soldar")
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
	var clara = Game.unit_by_id(s, "clara")
	var dante = Game.unit_by_id(s, "dante")
	ok(ev.filter(func(e): return e.t == "wake").size() == 2 and ev.any(func(e): return e.t == "thawed"), "al terminar el turno 8 despiertan los dos")
	ok(clara != null and clara.team == "player" and clara.x == 6 and clara.y == 9 and not clara.acted, "Clara sale de su cápsula, lista para jugar")
	ok(dante != null and dante.cls == "infante" and dante.x == 10 and dante.hp == dante.maxhp, "y Dante de la suya, entero aunque la hubieran mordido")
	ok(clara.has("xp") and clara.lvl == 2 and dante.lvl == 3 and clara.cls == "operadora", "cada uno llega con su nivel y su oficio")
	ok(Game.unit_by_id(s, "robles") == null and s.sleepers.any(func(d): return d.id == "robles"), "Robles sigue dormido en su cuna: llega más adelante")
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
	ok(Game.unit_by_id(s, "clara") == null and Game.unit_by_id(s, "dante") != null, "de la rota no sale nadie")
	var leg: Dictionary = Game.legado(s)
	ok(leg.caidos.any(func(c): return c.id == "clara" and c.get("capsula", false) and not c.get("dormido", false)) and leg.tripulacion.has("dante"), "Clara murió en su cápsula: es una baja definitiva, y eso pasa al capítulo siguiente")
	ok(leg.caidos.size() == 1 and s.sleepers.size() == 1, "con la sala asegurada, el que sigue en su cuna fría no falta: %s" % [leg.caidos])
	ok(leg.lealtad == {"noemi": -1}, "por Clara nadie se quiebra: solo la médica lleva la cuenta de los muertos: %s" % [leg.lealtad])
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
	ok(muertos == ["clara", "dante"] and leg.tripulacion.size() == 6, "Clara y Dante murieron en sus cápsulas: no se los recupera; los seis siguen: %s" % [muertos])
	ok(frios == ["robles"], "y Robles queda dormido en la sala perdida: a él sí se lo puede ir a buscar: %s" % [frios])
	ok(Game.loyalty_by("nico", leg.lealtad) == -4 and Game.loyalty_by("maidana", leg.lealtad) == 2 and Game.loyalty_by("noemi", leg.lealtad) == -2, "Dante murió en su cápsula: Nico ya no confía en el capitán; por la sala perdida, uno menos a todos; y la médica cuenta a los dos muertos: %s" % [leg.lealtad])
	var s3: Dictionary = nueva(7, leg)
	ok(Game.pods(s3).is_empty(), "de vuelta en esa sala, las cápsulas de Clara y Dante ya no están")
	ok(s3.legado.lealtad == leg.lealtad and Game.legado(s3).lealtad == leg.lealtad, "y la lealtad pasa de capítulo en capítulo sin volver a contarse")

	# la lealtad de los hermanos: depende de que el otro siga vivo
	s = nueva()
	sin_enjambre(s)
	for b in s.breaches: b.open = false
	for t in range(1, 9): pasar(s)
	leg = Game.legado(s)
	ok(s.result == "victory" and Game.loyalty_by("nico", leg.lealtad) == 3 and Game.loyalty_by("dante", leg.lealtad) == 2 and leg.tripulacion.has("dante") and leg.tripulacion.has("nico"), "con los dos hermanos vivos y la sala limpia, los dos confían un poco más: %s" % [leg.lealtad])
	s = nueva()
	sin_enjambre(s)
	for b in s.breaches: b.open = false
	Game.unit_by_id(s, "nico").alive = false
	for t in range(1, 9): pasar(s)
	leg = Game.legado(s)
	ok(Game.loyalty_by("dante", leg.lealtad) == -3 and leg.tripulacion.has("dante"), "si Nico cae, es Dante el que deja de ser leal al capitán: %s" % [leg.lealtad])
	s = nueva()
	sin_enjambre(s)
	for b in s.breaches: b.open = false
	for t in range(1, 9): pasar(s)
	Game.unit_by_id(s, "dante").alive = false
	leg = Game.legado(s)
	ok(Game.loyalty_by("nico", leg.lealtad) == -3 and leg.caidos.any(func(c): return c.id == "dante" and not c.get("capsula", false)), "si Dante cae ya despierto, lo mismo que si muere en su cápsula: %s" % [leg.lealtad])
	var sala1: Dictionary = Game.create_game(Data.chapter("chapter_nave1"), 3)
	Game.unit_by_id(sala1, "nico").alive = false
	sala1.result = "victory"
	leg = Game.legado(sala1)
	ok(Game.loyalty_by("dante", leg.lealtad) == -3 and Game.create_game(Data.chapter("chapter_nave2"), 3, leg).legado.lealtad.dante == -4, "y si Nico cae en la sala de popa, Dante ya despierta sin lealtad al capitán: %s" % [leg.lealtad])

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
	ok(s.units.filter(func(u): return u.team == "player" and u.get("adre", 0) == 1).size() == 5 and not Game.unit_by_id(s, "capsula2").has("adre") and Game.unit_by_id(s, "capsula2").wakes.id == "amparo", "una dosis por tripulante; las cápsulas no llevan")
	var ib: Dictionary = Game.unit_by_id(s, "ibarra")
	ib.hp = 4
	var gr: Dictionary = Game.unit_by_id(s, "greta")
	ok(Game.commands_at(s, ib).adre.size() == 1 and is_same(Game.commands_at(s, ib).adre[0], ib), "Ibarra, herido, puede aplicarse la suya")
	Game.unit_by_id(s, "capsula2").hp = 5
	poner(s, "greta", 10, 10)
	var cap1: Dictionary = Game.unit_by_id(s, "capsula2")
	ok(Game.commands_at(s, gr).adre.any(func(o): return is_same(o, cap1)), "a una cápsula dañada que tenga al lado también se le aplica")
	ok(Game.adrenaline_of(cap1) == 7, "y le devuelve lo que le falta, hasta 10")
	var dosis: Array = Game.act_adrenaline(s, gr, cap1)
	ok(cap1.hp == cap1.maxhp and gr.adre == 0 and gr.acted and dosis[0].t == "heal" and dosis[0].get("adre", false), "la dosis sostiene la cápsula, y se gasta")
	ok(Game.commands_at(s, gr).adre.is_empty(), "sin dosis, ya no hay a quién")
	gr.adre = 1                                   # para lo que sigue: que no cuente como gastada
	gr.acted = false
	for b in s.breaches: b.open = false
	for t in range(1, 9): pasar(s)
	ok(Game.unit_by_id(s, "clara").get("adre", 0) == 1 and Game.unit_by_id(s, "amparo").get("adre", 0) == 1 and Game.unit_by_id(s, "dante") == null, "quien despierta también trae su dosis")

	herencia()
	decisiones()
	apoyo()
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
	ok(leg.perdida and leg.prestigio == -1 and leg.caidos.size() == 1 and leg.tripulacion.size() == 7 and leg.tripulacion.has("clara"), "el legado suma: los cinco, Clara y Dante")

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


# Un legado de la sala de popa asegurada, sin los que se nombran.
static func legado_sin(ids: Array) -> Dictionary:
	var s1: Dictionary = Game.create_game(Data.chapter("chapter_nave1"), 3)
	for id in ids: Game._kill(s1, Game.unit_by_id(s1, id), [], "combat")
	s1.result = "victory"
	return Game.legado(s1)


# Lo que se decide antes del deshielo: cuántas cápsulas y cuánto dura.
func decisiones() -> void:
	var cap: Dictionary = Data.chapter(CAPITULO)
	var s := nueva(3)
	ok(Game.pods(s).size() == 2 and Game.unit_by_id(s, "capsula3") == null and s.decisiones.is_empty(), "sin decidir nada vale el protocolo: dos cápsulas")
	ok(s.sleepers.map(func(d): return d.id) == ["robles"] and s.tiles[3][5] == "Q" and s.tiles[4][5] == "Q" and s.tiles[8][8] == "T", "Robles duerme en su cuna, y el tercer muelle es tarima")
	# tres: saltarse el protocolo
	Game.decidir(s, cap, "capsulas", 3)
	var c3 = Game.unit_by_id(s, "capsula3")
	ok(Game.pods(s).size() == 3 and c3 != null and c3.x == 8 and c3.y == 8 and c3.wakes.id == "robles" and c3.wakes.cls == "teniente", "con tres, la cápsula de Robles va al tercer muelle")
	ok(s.tiles[8][8] == "P" and s.tiles[3][5] == "K" and s.tiles[4][5] == "K", "el muelle es un muelle, y su cuna queda vacía")
	ok(s.sleepers.is_empty() and not s.tiles.any(func(f): return f.has("Q")), "y no queda nadie dormido: todas las cunas están vacías")
	var ma: Dictionary = Game.unit_by_id(s, "maidana")
	ok(ma.x == 8 and ma.y == 7 and is_same(Game.unit_at(s, 8, 8), c3), "Maidana, que estaba parado ahí, se corre un paso hacia popa")
	ok(s.decisiones.capsulas == 3, "queda anotado lo que se decidió")
	var una_por_casilla := {}
	for u in s.units:
		if Game.on_map(u): una_por_casilla[Game.key(u.x, u.y)] = una_por_casilla.get(Game.key(u.x, u.y), 0) + 1
	ok(una_por_casilla.values().all(func(n): return n == 1), "nadie queda encimado")
	# tres cápsulas: se pierde la sala recién cuando se rompen las tres
	sin_enjambre(s)
	Game._kill(s, Game.unit_by_id(s, "capsula1"), [], "combat")
	Game._kill(s, Game.unit_by_id(s, "capsula2"), [], "combat")
	ok(s.result == null, "con dos rotas y una entera, la sala sigue")
	for b in s.breaches: b.open = false
	for t in range(1, 9): pasar(s)
	var ro3 = Game.unit_by_id(s, "robles")
	ok(s.flags.get("thawed", false) and ro3 != null and ro3.cls == "teniente" and ro3.x == 8 and ro3.y == 8 and Game.on_map(ro3) and not ro3.get("debil", false), "al terminar el deshielo Robles sale de la suya, entero")
	ok(s.result == "victory", "sin enjambre, la sala queda asegurada")
	var leg: Dictionary = Game.legado(s)
	ok(leg.tripulacion.has("robles") and leg.tripulacion.robles.cls == "teniente" and not leg.tripulacion.robles.has("debil"), "y sigue en la tripulación")
	ok(leg.caidos.filter(func(c): return c.get("capsula", false)).map(func(c): return c.id) == ["clara", "dante"] and Game.loyalty_by("nico", leg.lealtad) == -3, "los otros dos murieron en la suya (y Nico no lo perdona)")
	# vuelta al protocolo, y a una sola
	s = nueva(3)
	Game.decidir(s, cap, "capsulas", 3)
	Game.decidir(s, cap, "capsulas", 2)
	ok(Game.pods(s).size() == 2 and Game.unit_by_id(s, "capsula3") == null and s.tiles[3][5] == "Q" and s.sleepers.any(func(d): return d.id == "robles") and s.sleepers.size() == 1, "se puede volver al protocolo: Robles vuelve a su cuna")
	Game.decidir(s, cap, "capsulas", 1)
	ok(Game.pods(s).size() == 1 and Game.pods(s)[0].wakes.id == "clara" and Game.unit_by_id(s, "capsula2") == null, "con una sola queda la de Clara")
	ok(s.tiles[3][11] == "Q" and s.tiles[4][11] == "Q" and s.sleepers.any(func(d): return d.id == "dante") and s.sleepers.size() == 2, "Dante sigue en su cuna fría, como Robles")
	sin_enjambre(s)
	var ev := []
	Game._kill(s, Game.unit_by_id(s, "capsula1"), ev, "combat")
	ok(s.result == "retreat" and s.reason == "capsulas", "con una sola cápsula, si se rompe se pierde la sala")
	leg = Game.legado(s)
	ok(leg.caidos.filter(func(c): return c.get("capsula", false)).map(func(c): return c.id) == ["clara"], "Clara murió en la suya")
	var frios: Array = leg.caidos.filter(func(c): return c.get("dormido", false)).map(func(c): return c.id)
	frios.sort()
	ok(frios == ["dante", "robles"] and int(leg.lealtad.get("nico", 0)) == -1, "Dante quedó adentro, dormido y vivo: se lo puede ir a buscar, y Nico solo le reprocha la sala perdida")
	s = nueva(3)
	Game.decidir(s, cap, "capsulas", 1)
	sin_enjambre(s)
	for b in s.breaches: b.open = false
	for t in range(1, 9): pasar(s)
	leg = Game.legado(s)
	ok(s.result == "victory" and leg.tripulacion.has("clara") and not leg.tripulacion.has("dante") and not leg.caidos.any(func(c): return c.id == "dante"), "y si la sala se asegura, Dante sigue durmiendo: ni tripulante ni baja")
	# el orden: Clara, que cubre; Dante; y el teniente, al final (sin Noemí es otro: ver botiquin.gd)
	for leg_antes in [null, legado_sin(["maidana"])]:
		s = nueva(3, leg_antes)
		ok(Game.pods(s).map(func(p): return str(p.wakes.id)) == ["clara", "dante"], "el protocolo despierta a Clara y a Dante")
		ok(s.tiles[3][5] == "Q" and s.tiles[4][5] == "Q" and s.tiles[3][8] == "K" and s.tiles[3][11] == "K", "Robles sigue en su cuna, y las de Clara y Dante quedan vacías")
		una_por_casilla = {}
		for u in s.units:
			if Game.on_map(u): una_por_casilla[Game.key(u.x, u.y)] = una_por_casilla.get(Game.key(u.x, u.y), 0) + 1
		ok(una_por_casilla.values().all(func(n): return n == 1), "nadie queda encimado")
		Game.decidir(s, cap, "capsulas", 1)
		ok(Game.pods(s).size() == 1 and Game.pods(s)[0].wakes.id == "clara", "con una sola despierta Clara")
		ok(s.tiles[3][11] == "Q" and s.sleepers.size() == 2 and ["robles", "dante"].all(func(id): return s.sleepers.any(func(d): return d.id == id)), "Dante y Robles siguen en sus cunas")
		Game.decidir(s, cap, "capsulas", 3)
		ok(Game.pods(s).size() == 3 and s.sleepers.is_empty() and s.tiles[3][5] == "K", "con tres despiertan los tres")
	Game.decidir(s, cap, "capsulas", 2)
	sin_enjambre(s)
	for b in s.breaches: b.open = false
	for t in range(1, 9): pasar(s)
	leg = Game.legado(s)
	ok(s.result == "victory" and leg.tripulacion.has("clara") and leg.tripulacion.has("dante") and not leg.tripulacion.has("robles") and not leg.caidos.any(func(c): return c.id == "robles"), "asegurada la sala, Robles sigue durmiendo: ni tripulante ni baja")

	# el enjambre viene al calor: con una sola cápsula sale la mitad de los roedores
	s = nueva(3)
	ok(not Game.cool(s) and Game.pods_brought(s) == 2 and Game.every_of(s, s.breaches[0]) == 2, "con dos cápsulas los conductos van a su ritmo")
	ok(Game.entry_in(s, s.breaches[1]) == 1 and Game.entry_in(s, s.breaches[0]) == 0, "(el segundo conducto suelta en el turno 2)")
	var salen := func(g: Dictionary) -> Array:
		var cuenta := {"roedor": 0, "cortador": 0, "perforador": 0}
		for t in range(1, 9):
			for e in pasar(g):
				if e.t == "spawn": cuenta[str(Game.unit_by_id(g, e.id).cls)] += 1
			sin_enjambre(g)
		return [cuenta.roedor, cuenta.cortador, cuenta.perforador]
	var de_dos: Array = salen.call(s)
	s = nueva(3)
	Game.decidir(s, cap, "capsulas", 3)
	ok(not Game.cool(s) and salen.call(s) == de_dos, "con tres, lo mismo que con dos")
	s = nueva(3)
	Game.decidir(s, cap, "capsulas", 1)
	ok(Game.cool(s) and Game.pods_brought(s) == 1, "con una sola la sala entibia menos")
	ok(Game.every_of(s, s.breaches[0]) > 2 and Game.every_of(s, s.breaches[3]) > 3, "los conductos de roedores tardan más entre uno y otro")
	ok(Game.every_of(s, s.breaches[2]) == 3 and Game.entry_in(s, s.breaches[9]) == 4, "el de los cortadores va a su ritmo, y el registro del piso revienta igual")
	var de_una: Array = salen.call(s)
	ok(de_dos == [21, 4, 1] and de_una[0] < de_dos[0] and de_una[1] >= 3 and de_una[2] == 1, "en todo el deshielo salen menos roedores con una cápsula que con dos (salieron %s y %s)" % [de_dos, de_una])
	print("  roedores, cortadores y perforadores en todo el deshielo: %s con dos cápsulas, %s con una" % [de_dos, de_una])
	s = nueva(3)
	Game.decidir(s, cap, "capsulas", 1)
	Game._kill(s, Game.unit_by_id(s, "capsula1"), [], "combat")
	ok(Game.pods_brought(s) == 1 and Game.cool(s), "cuenta la que se trajo, aunque se rompa")

	# quien ya cayó no vuelve a una cápsula
	# el ciclo cortado
	s = nueva(3)
	var normal := nueva(3)
	ok(int(s.thaw.turns) == 8 and Game.thaw_in(s) == 8 and Game.entry_in(s, s.breaches[9]) == 4, "el ciclo completo dura ocho turnos, y el registro revienta en el quinto")
	Game.decidir(s, cap, "deshielo", "corto")
	ok(int(s.thaw.turns) == 5 and Game.thaw_in(s) == 5 and int(s.thaw.merma) == 25 and s.decisiones.deshielo == "corto", "cortado, dura cinco")
	ok(Game.entry_in(s, s.breaches[9]) == -1, "y el registro del piso no llega a reventar")
	Game.decidir(s, cap, "deshielo", "normal")
	ok(int(s.thaw.turns) == 8 and not s.thaw.has("merma"), "se puede volver al ciclo completo")
	Game.decidir(s, cap, "deshielo", "corto")
	for st in [s, normal]:
		Game.decidir(st, cap, "capsulas", 3)          # con Robles, que es el de los números más altos
		sin_enjambre(st)
		for b in st.breaches: b.open = false
	for t in range(1, 5): pasar(s)
	ok(not s.flags.get("thawed", false) and Game.thaw_in(s) == 1, "en el quinto turno todavía dura")
	ev = pasar(s)
	for t in range(1, 9): pasar(normal)
	var ro: Dictionary = Game.unit_by_id(s, "robles")
	var ro0: Dictionary = Game.unit_by_id(normal, "robles")
	ok(s.flags.get("thawed", false) and ro != null and ro.get("debil", false) and ev.any(func(e): return e.t == "wake" and e.get("debil", false)), "al final del quinto se abren, y quien sale queda marcado")
	ok(not ro0.get("debil", false) and [ro0.maxhp, ro0.str, ro0.skl, ro0.spd, ro0.def] == [24, 7, 9, 6, 5], "del ciclo completo Robles sale entero")
	ok([ro.maxhp, ro.str, ro.skl, ro.spd, ro.def] == [18, 5, 6, 4, 3] and ro.hp == ro.maxhp and ro.mov == ro0.mov, "del cortado, con una cuarta parte menos de cada número (el movimiento no cambia)")
	var da: Dictionary = Game.unit_by_id(s, "dante")
	var da0: Dictionary = Game.unit_by_id(normal, "dante")
	ok(da.get("debil", false) and da.maxhp < da0.maxhp and da.str < da0.str and da.def < da0.def and da.spd >= 1, "Dante, lo mismo")
	ok(Game.unit_by_id(s, "quiroga").maxhp == Game.unit_by_id(normal, "quiroga").maxhp and not Game.unit_by_id(s, "quiroga").has("debil"), "a los que ya estaban despiertos no les cambia nada")
	leg = Game.legado(s)
	ok(leg.tripulacion.robles.get("debil", false) and leg.tripulacion.robles.maxhp == 18 and leg.tripulacion.robles.str == 5, "la debilidad pasa al capítulo siguiente")
	var heredero := {"hp": 1, "maxhp": 24, "str": 7}
	Game._heredar(heredero, leg.tripulacion.robles)
	ok(heredero.get("debil", false) and heredero.maxhp == 18 and heredero.hp == 18 and heredero.str == 5, "y quien la hereda sigue así: no se le pasa")
	# las dos decisiones juntas
	s = nueva(3, legado_sin(["ibarra", "maidana"]))
	Game.decidir(s, cap, "capsulas", 3)
	Game.decidir(s, cap, "deshielo", "corto")
	ok(Game.pods(s).size() == 3 and Game.unit_at(s, 8, 8).id == "capsula3" and Game.unit_by_id(s, "maidana") == null, "con dos bajas y tres cápsulas, el tercer muelle estaba libre")
	sin_enjambre(s)
	for b in s.breaches: b.open = false
	for t in range(1, 6): pasar(s)
	ok(TROPA.all(func(id): return Game.unit_by_id(s, id) != null and Game.unit_by_id(s, id).get("debil", false)), "tres despiertos, los tres a medias")
	ok(s.breaches[9].sense == "greta", "lo que empuja bajo el registro lo percibe Greta")


# Clara, la operadora de radio: la burbuja láser, el señuelo y sus habilidades.
func apoyo() -> void:
	var s := nueva(5)
	sin_enjambre(s)
	for b in s.breaches: b.open = false
	var cl: Dictionary = Game._make_unit({"cls": "operadora", "team": "player", "id": "clara", "name": "Clara", "look": "clara", "x": 8, "y": 11}, 0)
	s.units.append(cl)
	Game.start_phase(s, "player")
	var c: Dictionary = Game.commands_at(s, cl)
	ok(Game.apoyo_of(cl) == 5 and int(Game.class_of(cl).get("heal", 0)) == 0 and c.heal.is_empty(), "Clara es de apoyo: su proyector llega a cinco casillas, y no cura")
	ok(Game.weapon_of(cl).icon == "pistola" and cl.has("xp") and Game.class_of(cl).skills.size() == 3, "lleva una pistola y aprende como los demás")
	ok(c.burb.size() == 9 and c.burb.any(func(o): return o.has("cosa")) and c.burb.any(func(o): return is_same(o, cl)), "la burbuja: a cualquier compañero a su alcance, también a una cápsula, y a sí misma")
	ok(c.cebo.size() == 7 and not c.cebo.any(func(o): return o.has("cosa")) and c.cebo.any(func(o): return is_same(o, cl)), "el señuelo: a un compañero o a sí misma, no a una cápsula")
	var qu: Dictionary = poner(s, "quiroga", 2, 11)
	ok(not Game.commands_at(s, cl).burb.any(func(o): return is_same(o, qu)), "a seis casillas no llega")
	cl.skills.append("largoAlcance")
	ok(Game.apoyo_of(cl) == 7 and Game.commands_at(s, cl).burb.any(func(o): return is_same(o, qu)) and Game.commands_at(s, cl).cebo.any(func(o): return is_same(o, qu)), "con Largo alcance, a siete")
	cl.skills.erase("largoAlcance")
	var bi := bicho(s, "cortador", 12, 12)
	ok(not Game.commands_at(s, cl).burb.any(func(o): return is_same(o, bi)) and not Game.commands_at(s, cl).cebo.any(func(o): return is_same(o, bi)), "al enjambre no se le pone ni una cosa ni la otra")
	bi.alive = false

	# la burbuja para un ataque entero, pegue las veces que pegue
	var no: Dictionary = poner(s, "noemi", 4, 12)
	var ev: Array = Game.act_bubble(s, cl, no)
	ok(int(no.get("burbuja", 0)) == 1 and cl.acted and ev[0].t == "bubble" and ev[0].to == "noemi" and cl.xp == Game.XP_APOYO, "poner la burbuja gasta el turno y da experiencia de apoyo")
	cl.acted = false
	ok(not Game.commands_at(s, cl).burb.any(func(o): return is_same(o, no)), "a quien ya tiene una no se le pone otra")
	var co := bicho(s, "cortador", 4, 13)
	co.spd = 30
	co.skl = 60
	var f: Dictionary = Game.forecast(s, co, no)
	ok(f.out.times == 2 and f.out.dmg > 0 and f.out.get("burbuja", false), "el pronóstico avisa de la burbuja sin cambiar los números: el enjambre no la ve")
	var vida: int = no.hp
	ev = Game.act_attack(s, co, no)
	var golpes: Array = ev.filter(func(e): return e.t == "strike" and e.to == "noemi")
	ok(golpes.size() == 2 and golpes.all(func(e): return e.get("burbuja", false) and e.dmg == 0) and no.hp == vida, "los dos golpes de un mismo ataque quedan en la burbuja")
	ok(not no.has("burbuja") and ev.any(func(e): return e.t == "bubble_pop" and e.id == "noemi" and e.left == 0), "y la burbuja se gasta")
	ok(ev.any(func(e): return e.t == "strike" and e.from == "noemi"), "quien está adentro contesta igual")
	co.acted = false
	ev = Game.act_attack(s, co, no)
	ok(no.hp < vida and not ev.any(func(e): return e.get("burbuja", false)), "el ataque siguiente ya entra")
	# si nadie la ataca, se va sola
	no.hp = no.maxhp
	co.alive = false
	Game.act_bubble(s, cl, no)
	Game.end_phase(s)
	ok(int(no.get("burbuja", 0)) == 1, "durante el turno del enjambre sigue puesta")
	ev = Game.end_phase(s)
	ok(not no.has("burbuja") and ev.any(func(e): return e.t == "bubble_end" and e.id == "noemi"), "al empezar el turno siguiente, sin que nadie la atacara, se termina")
	# doble capa y rebote
	cl.skills.append("dobleCapa")
	cl.skills.append("rebote")
	Game.act_bubble(s, cl, no)
	ok(int(no.burbuja) == 2 and no.get("rebota", false), "con Doble capa aguanta dos ataques")
	co = bicho(s, "cortador", 4, 13)
	co.skl = 60
	var vida_bicho: int = co.hp
	ev = Game.act_attack(s, co, no)
	ok(int(no.get("burbuja", 0)) == 1 and no.hp == no.maxhp and ev.any(func(e): return e.t == "bubble_pop" and e.left == 1), "el primero le quita una capa")
	ok(ev.any(func(e): return e.t == "rebote" and e.id == co.id and e.dmg == Game.REBOTE) and co.alive, "y con Rebote, quien la golpea recibe 4")
	co.hp = 3
	co.acted = false
	ev = Game.act_attack(s, co, no)
	ok(not no.has("burbuja") and not no.has("rebota") and no.hp == no.maxhp and not co.alive and ev.any(func(e): return e.t == "die" and e.id == co.id), "el segundo la gasta; y el rebote puede matar")
	ok(vida_bicho > Game.REBOTE, "un cortador sano aguanta un rebote")
	cl.skills.erase("dobleCapa")
	cl.skills.erase("rebote")
	# la burbuja también para la respuesta, y el lanzazo de un compañero
	cl.acted = false
	var ib: Dictionary = poner(s, "ibarra", 4, 11)
	poner(s, "noemi", 14, 12)
	Game.act_bubble(s, cl, ib)
	co = bicho(s, "cortador", 4, 12)
	co.hp = 60
	co.skl = 60
	vida = ib.hp
	ev = Game.act_attack(s, ib, co)
	ok(ib.hp == vida and not ib.has("burbuja") and ev.any(func(e): return e.t == "strike" and e.to == "ibarra" and e.get("burbuja", false)), "ataca desde adentro: la respuesta queda en la burbuja")
	co.alive = false
	var ma: Dictionary = poner(s, "maidana", 12, 5)
	var gr: Dictionary = poner(s, "greta", 12, 6)
	poner(s, "clara", 10, 6)
	cl.acted = false
	Game.act_bubble(s, cl, gr)
	co = bicho(s, "cortador", 12, 7)
	co.hp = 60
	vida = gr.hp
	ev = Game.act_attack(s, ma, co)
	ok(gr.hp == vida and not gr.has("burbuja") and ev.any(func(e): return e.t == "strike" and e.to == "greta" and e.get("burbuja", false)), "el lanzazo de un compañero que la agarra en la línea tampoco le hace nada")
	co.alive = false
	# sobre una cápsula: el roedor muerde y pierde el mordisco
	var c1: Dictionary = Game.unit_by_id(s, "capsula1")
	poner(s, "clara", 6, 12)
	cl.acted = false
	Game.act_bubble(s, cl, c1)
	var ra := bicho(s, "roedor", 5, 9)
	var plan: Dictionary = AI.plan_enemy(s, ra)
	ok(plan.action != null and plan.action.target == "capsula1", "el roedor va a la cápsula igual: no distingue la burbuja")
	ev = _aplicar(s, ra, plan)
	ok(c1.hp == c1.maxhp and not c1.has("burbuja"), "y pierde el mordisco")

	# el señuelo: todo enemigo que lo tenga a su alcance lo ataca a él
	ra.acted = false
	c1.hp = 6
	ib = poner(s, "ibarra", 4, 9)
	ok(AI.plan_enemy(s, ra).action.target == "capsula1", "sin señuelo, el roedor muerde la cápsula que tiene al lado")
	cl.acted = false
	ev = Game.act_lure(s, cl, ib)
	ok(ib.get("senuelo", false) and s.flags.get("lured", false) and cl.acted and ev[0].t == "lure" and ev[0].to == "ibarra", "rociar con el señuelo gasta el turno")
	plan = AI.plan_enemy(s, ra)
	ok(plan.action != null and plan.action.target == "ibarra", "con Ibarra rociado a su alcance, el roedor suelta la cápsula y lo ataca a él")
	var lejos := bicho(s, "roedor", 14, 16)
	var plan_lejos: Dictionary = AI.plan_enemy(s, lejos)
	ok(plan_lejos.action == null or plan_lejos.action.target != "ibarra", "el que no lo tiene a su alcance sigue con lo suyo")
	lejos.alive = false
	var caza := bicho(s, "cortador", 6, 11)
	poner(s, "nico", 6, 12).hp = 1
	plan = AI.plan_enemy(s, caza)
	ok(plan.action != null and plan.action.target == "ibarra", "el cortador también: deja a Nico, que estaba a un golpe, y va por el rociado")
	cl.acted = false
	ok(not Game.commands_at(s, cl).cebo.any(func(o): return is_same(o, ib)), "a quien ya está rociado no se lo rocía otra vez")
	caza.alive = false
	ra.alive = false
	Game.end_phase(s)
	ok(ib.get("senuelo", false), "el señuelo dura todo el turno del enjambre")
	ev = Game.end_phase(s)
	ok(not ib.has("senuelo") and ev.any(func(e): return e.t == "lure_end" and e.id == "ibarra"), "y se termina al empezar el turno siguiente")

	# las otras habilidades
	var blanco := bicho(s, "cortador", 13, 12)
	blanco.spd = 20
	var tira: Dictionary = poner(s, "quiroga", 12, 12)
	poner(s, "clara", 12, 10)
	var antes: int = Game.forecast(s, tira, blanco).out.hit
	cl.skills.append("enlace")
	ok(antes < 90 and Game.forecast(s, tira, blanco).out.hit == antes + 10, "Enlace: +10 de golpe a los aliados a dos casillas")
	poner(s, "clara", 12, 9)
	ok(Game.forecast(s, tira, blanco).out.hit == antes, "a tres ya no llega")
	cl.skills.erase("enlace")
	blanco.alive = false
	Game.start_phase(s, "player")
	Game.move_unit(s, cl, 12, 8)
	cl.skills.append("apoyoYPaso")
	ev = Game.act_bubble(s, cl, tira)
	ok(not cl.acted and int(cl.get("resto", 0)) == int(cl.mov) - 1 and ev.any(func(e): return e.t == "again"), "Apoyo y sigue: después de cubrir se mueve lo que le quedaba")
	ok(Game.commands_at(s, cl).burb.is_empty() and Game.commands_at(s, cl).cebo.is_empty() and Game.commands_at(s, cl).attack.is_empty(), "pero ya no hace otra cosa")
	for k in ["largoAlcance", "enlace", "dobleCapa", "rebote", "paredLarga", "apoyoYPaso", "reserva"]:
		ok(Data.SKILLS.has(k) and Game.class_of(cl).skills.any(func(par): return par.has(k)), "la habilidad existe y es de su clase: %s" % k)
	for par in Game.class_of(cl).skills:
		for k in par:
			var texto: String = str(Data.SKILLS[k].text).to_lower()
			ok(not texto.contains("cápsula") and not texto.contains("conducto") and not texto.contains("racha"), "ninguna depende de un nivel en particular: %s" % k)


# Los diálogos: en español neutro y con voces que existen.
func voces() -> void:
	var cap: Dictionary = Data.chapter(CAPITULO)
	var ids := ["quiroga", "ibarra", "maidana", "noemi", "greta", "nico", "robles", "dante", "clara", "amparo"]
	var decisiones := 0
	var prohibidas := ["acá", "vos", "ustedes", "tenés", "podés", "querés", "sabés", "mirá", "andá", "vení", "hacé", "decí", "che", "allá", "sos", "tenéis"]
	var signos := RegEx.new()
	signos.compile("[^a-záéíóúüñ]+")
	var lineas := 0
	for nombre in cap.script:
		for l in cap.script[nombre]:
			lineas += 1
			var texto: String = l.get("text", "")
			if l.has("elige"):                        # una decisión: se lee entera, con sus opciones
				decisiones += 1
				texto = "%s %s" % [l.get("titulo", ""), l.get("nota", "")]
				var marcadas := 0
				for o in l.get("opciones", []):
					texto += " %s %s" % [o.get("name", ""), o.get("text", "")]
					ok(o.has("v") and str(o.get("name", "")) != "" and str(o.get("text", "")) != "", "cada opción dice qué es y qué cuesta (%s)" % l.elige)
					if o.get("marca", false): marcadas += 1
				ok(l.get("opciones", []).size() >= 2 and marcadas == 1 and ["capsulas", "deshielo"].has(l.elige), "una decisión conocida, con una opción señalada: %s" % l.elige)
			ok(texto != "" or l.has("fx"), "una línea sin texto es un efecto (%s)" % nombre)
			ok(not l.has("fx") or ["telon", "mapa", "apagon"].has(l.fx), "efecto conocido: %s" % l.get("fx", ""))
			var palabras: Array = signos.sub(texto.to_lower(), " ", true).split(" ", false)
			for p in prohibidas:
				ok(not palabras.has(p), "«%s» no es español neutro: %s" % [p, texto])
			for w in (l.who if l.get("who") is Array else ([l.who] if l.has("who") else [])):
				ok(ids.has(w), "habla alguien que existe: %s" % w)
			for c in l.get("si", []):
				var k: String = str(c).trim_prefix("!")
				ok(["perdida", "dormidos", "bajas", "una_baja", "varias_bajas", "desprestigio", "relevo", "oficio", "adrenalina", "senuelo", "debiles",
					"dec:capsulas=1", "dec:capsulas=2", "dec:capsulas=3", "dec:deshielo=normal", "dec:deshielo=corto", "capsulas:1", "capsulas:2", "capsulas:3", "solo", "queda_uno"].has(k)
					or ((k.begins_with("con:") or k.begins_with("sin:")) and ids.has(k.substr(4)))
					or (k.begins_with("murio:") and ids.has(k.substr(6)))
					or (k.begins_with("trae:") and ids.has(k.substr(5))), "condición conocida: %s" % c)
	var claves := {}
	for l in cap.script.intro:
		if l.has("elige"): claves[str(l.elige)] = true
	ok(decisiones == 3 and claves.keys() == ["capsulas", "deshielo"], "las dos decisiones se toman en el pasillo, antes de entrar")
	var de_capsulas: Array = cap.script.intro.filter(func(l): return l.get("elige", "") == "capsulas")
	ok(de_capsulas.size() == 2 and de_capsulas.all(func(l): return l.opciones[0].name == "Una sola: Clara") and de_capsulas[0].si.has("!murio:noemi") and de_capsulas[1].si.has("murio:noemi"), "la pregunta ofrece primero a Clara, y hay una con Noemí viva y otra sin ella")
	var antes_del_mapa := true
	for l in cap.script.intro:
		if l.get("fx", "") == "mapa": antes_del_mapa = false
		if l.has("elige"): ok(antes_del_mapa, "se decide antes de que aparezca la sala: %s" % l.elige)
	# hay cosas que solo percibe cierto personaje: lo del registro, y lo del calor, son de Greta
	ok(cap.script.registro.filter(func(l): return l.has("who") and l.who is String and l.who == "greta").size() == 2 and cap.script.registro.all(func(l): return l.get("who") is String or not l.who.has("greta")), "del registro del piso avisa Greta, y nadie en su lugar")
	ok(cap.script.has("ruido") and cap.script.ruido.size() == 2 and cap.script.ruido.all(func(l): return not l.who.has("greta") and not str(l.text).to_lower().contains("registro")), "sin ella, los demás oyen un ruido que viene de abajo y nada más")
	ok(cap.script.final.filter(func(l): return str(l.get("text", "")).contains("calor")).map(func(l): return l.get("who")) == ["greta"], "lo del calor, al final, lo dice Greta y solo ella")
	ok(cap.script.final.filter(func(l): return str(l.get("text", "")).contains("bodega") and not l.get("si", []).has("senuelo")).all(func(l): return l.get("si", []).has("con:greta") or str(l.get("who")) == "greta"), "y sin Greta nadie pregunta qué hay debajo")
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


# desde: solo desde esa casilla ([x, y]), sin moverse a otra.
static func _mejor_ataque(s: Dictionary, u: Dictionary, threat: Array, desde = null) -> Variant:
	var mejor = null
	for n in _paradas(s, u):
		if desde != null and (n.x != desde[0] or n.y != desde[1]): continue
		var riesgo := _riesgo(s, threat, u, n.x, n.y)
		for t in Game.targets_from(s, u, n.x, n.y):
			var f := Game.forecast(s, u, t, n.x, n.y)
			if f.out == null: continue
			var sc: float = Game.expected_damage(f.out)
			var mata: bool = f.out.dmg * f.out.times >= t.hp
			if mata: sc += 6.0 * f.out.hit / 100.0
			if desde != null and muro:              # en el muro los roedores no llegan a morder: primero, lo que caza
				if t.ai != "roe": sc += 6.0 + (8.0 if mata else 0.0) * f.out.hit / 100.0
			elif t.ai == "roe" and not Game.pods(s).is_empty(): sc += (14.0 if mata else 4.0) * f.out.hit / 100.0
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
# reparten: el de la cápsula de babor para los de popa, el de la de Dante para los de proa.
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
# Lo que se decide antes del deshielo: cuántas cápsulas (0: no se pregunta, vale el
# protocolo) y si el ciclo se corta.
static var dec_capsulas := 0
static var dec_corto := false
# muro: con una sola cápsula en la tarima, la tripulación se para en sus cuatro costados y
# no se mueve de ahí: los roedores no tienen por dónde morderla. Es lo que haría una
# persona; el bot de siempre sale a pelear y deja el hueco. sin_calor: mide sin la regla
# del calor (con una sola cápsula salen tantos roedores como con dos).
static var muro := false
static var sin_calor := false


# El lugar de u en el muro: se para en un costado libre de la cápsula (o se queda en el
# suyo) y desde ahí hace lo que pueda sin moverse. false si no hay lugar para él.
static func _al_muro(s: Dictionary, u: Dictionary, threat: Array) -> bool:
	var c: Dictionary = Game.pods(s)[0]
	var costados := []
	for d in Game.DIRS:
		if Game.can_step(s, c.x, c.y, c.x + d[0], c.y + d[1]): costados.append([c.x + d[0], c.y + d[1]])
	var lugar = null
	for p in costados:
		if p[0] == u.x and p[1] == u.y: lugar = p
	if lugar == null:
		var mejor = null
		for n in _paradas(s, u):
			if costados.any(func(p): return p[0] == n.x and p[1] == n.y) and (mejor == null or n.cost < mejor.cost): mejor = n
		if mejor == null: return false
		lugar = [mejor.x, mejor.y]
		Game.move_unit(s, u, lugar[0], lugar[1])
	if int(u.get("adre", 0)) > 0 and u.hp * 3 <= u.maxhp and Game.commands_at(s, u).adre.has(u):
		Game.act_adrenaline(s, u, u)
		return true
	if Game.class_of(u).get("heal", 0) > 0 and c.maxhp - c.hp >= 4 and Game.commands_at(s, u).heal.has(c):
		Game.act_heal(s, u, c)
		return true
	if int(u.get("adre", 0)) > 0 and c.maxhp - c.hp >= 6 and Game.commands_at(s, u).adre.has(c):
		Game.act_adrenaline(s, u, c)
		return true
	var a = _mejor_ataque(s, u, threat, lugar)
	if a != null and a.sc > -8.0: Game.act_attack(s, u, a.t)
	else: Game.act_wait(s, u)
	return true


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


# u gasta su dosis en la cápsula más rota de las que le quedan a un paso, si le falta la
# mitad de la vida o más.
static func _sostener(s: Dictionary, u: Dictionary, threat: Array) -> bool:
	var mejor = null
	for n in _paradas(s, u):
		for o in Game.commands_at(s, u, n.x, n.y).adre:
			if not o.has("cosa") or o.hp * 2 > o.maxhp: continue
			var sc: float = -float(o.hp) - _riesgo(s, threat, u, n.x, n.y) * 0.2 - n.cost * 0.01
			if mejor == null or sc > mejor.sc: mejor = {"sc": sc, "n": n, "o": o}
	if mejor == null: return false
	Game.move_unit(s, u, mejor.n.x, mejor.n.y)
	Game.act_adrenaline(s, u, mejor.o)
	return true


# La operadora mete en una burbuja a quien el enjambre puede dejar peor este turno: una
# cápsula con un roedor a tiro, o un compañero al que le pueden sacar la mitad de lo que le queda.
static func _cubrir(s: Dictionary, u: Dictionary, threat: Array) -> bool:
	var roen := enjambre(s).filter(func(e): return _muerde(s, e))
	var mejor = null
	for n in _paradas(s, u):
		var riesgo := _riesgo(s, threat, u, n.x, n.y)
		for o in Game.commands_at(s, u, n.x, n.y).burb:
			var apuro := 0.0
			if o.has("cosa"):
				if roen.any(func(e): return AI.plan_enemy(s, e).action.target == o.id): apuro = 20.0 - o.hp
			else:
				var a := AI.threat_at(s, threat, o, o.x, o.y)
				if a * 2 >= o.hp: apuro = 6.0 + a - o.hp * 0.3
			if apuro <= 0.0: continue
			var sc: float = apuro - riesgo - n.cost * 0.01
			if mejor == null or sc > mejor.sc: mejor = {"sc": sc, "n": n, "o": o}
	if mejor == null: return false
	Game.move_unit(s, u, mejor.n.x, mejor.n.y)
	Game.act_bubble(s, u, mejor.o)
	return true


static func turno(s: Dictionary) -> void:
	var lista: Array = Game.pending_units(s, "player")
	lista.sort_custom(func(a, b): return ORDEN.find(a.id) < ORDEN.find(b.id))
	for u in lista:
		if s.result != null: return
		if not Game.on_map(u) or u.acted: continue
		var threat := AI.build_threat(s)
		if muro and Game.pods(s).size() == 1 and Game.thaw_in(s) > 0 and _al_muro(s, u, threat): continue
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
		# una cápsula a punto de romperse, y una dosis a mano: la sostiene
		if int(u.get("adre", 0)) > 0 and not urgente and _sostener(s, u, threat): continue
		# la operadora cubre a quien más lo necesite
		if Game.apoyo_of(u) > 0 and not urgente and _cubrir(s, u, threat): continue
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
	if dec_capsulas > 0: Game.decidir(s, Data.chapter(CAPITULO), "capsulas", dec_capsulas)
	if dec_corto: Game.decidir(s, Data.chapter(CAPITULO), "deshielo", "corto")
	if sin_calor: s.spawn.erase("calor")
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
	var salvadas := [0, 0, 0, 0]                # partidas con 0, 1, 2 y 3 cápsulas que llegan a abrirse
	var habia := 2                              # cuántas cápsulas se trajeron a la tarima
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
			if TROPA.has(u.id): abiertas += 1
		salvadas[abiertas] += 1
		habia = s.units.filter(func(u): return u.has("cosa")).size()
		for u in s.units:
			if u.team == "enemy":
				if not u.alive: caidos += 1
			elif u.has("cosa"):
				pass
			elif not u.alive:
				bajas[u.id] = bajas.get(u.id, 0) + 1
			elif TROPA.has(u.id):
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
	print("  cápsulas que llegan a abrirse (de %d): tres %d%% · dos %d%% · una %d%% · ninguna %d%%" % [habia, round(100.0 * salvadas[3] / fn), round(100.0 * salvadas[2] / fn), round(100.0 * salvadas[1] / fn), round(100.0 * salvadas[0] / fn)])
	print("  siguen en pie al final %.2f de %d · mordidas a las cápsulas %.1f · conductos soldados %.1f · causas de baja: %s" % [despiertos / fn, habia, mordidas / fn, soldados / fn, causas])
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
	var decidido := ""
	if casos.has("una"):
		dec_capsulas = 1
		decidido += " · una cápsula"
		casos.erase("una")
	if casos.has("tres"):
		dec_capsulas = 3
		decidido += " · tres cápsulas"
		casos.erase("tres")
	if casos.has("muro"):
		muro = true
		decidido += " · en muro"
		casos.erase("muro")
	if casos.has("sinCalor"):
		sin_calor = true
		decidido += " · sin la regla del calor"
		casos.erase("sinCalor")
	if casos.has("corto"):
		dec_corto = true
		decidido += " · ciclo cortado"
		casos.erase("corto")
	if n > 0:
		var popa: Dictionary = Data.chapter("chapter_nave1")
		if casos.is_empty() or casos.has("entera"):
			medir(n, ver, null, "tripulación entera" + decidido)
		if casos.has("perdida"):
			var s1: Dictionary = Game.create_game(popa, 1)
			s1.result = "retreat"
			medir(n, ver, Game.legado(s1), "sala de popa perdida" + decidido)
		if casos.has("sinGreta"):
			var s2: Dictionary = Game.create_game(popa, 1)
			Game._kill(s2, Game.unit_by_id(s2, "greta"), [], "combat")
			s2.result = "victory"
			medir(n, ver, Game.legado(s2), "sin Greta (Nico de relevo)" + decidido)
		if casos.has("sinNoemi"):
			var s3: Dictionary = Game.create_game(popa, 1)
			Game._kill(s3, Game.unit_by_id(s3, "noemi"), [], "combat")
			s3.result = "victory"
			medir(n, ver, Game.legado(s3), "sin Noemí (con adrenalina)" + decidido)
		if casos.has("dosBajas"):
			medir(n, ver, legado_sin(["ibarra", "maidana"]), "sin Ibarra ni Maidana" + decidido)
		if casos.has("tresBajas"):
			medir(n, ver, legado_sin(["ibarra", "maidana", "noemi"]), "sin Ibarra, Maidana ni Noemí" + decidido)
	quit(1 if fallas > 0 else 0)
