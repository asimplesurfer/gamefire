extends SceneTree
# La cubierta central (campaña de la nave, capítulo 5: Puertas adentro). Comprueba las
# reglas propias del descanso: quién se sienta a la mesa, las compuertas y la consola, las
# cajas, las conversaciones, la tarjeta del capitán y el pasillo de servicio, el juicio, lo
# que dejan las salas perdidas y lo que pasa al capítulo siguiente. Después lo juega con un
# jugador automático sencillo, para ver que la partida llega al final y cuánto se junta.
#
#   godot --headless --path godot --script res://tests/descanso.gd -- [partidas] [ver=texto] [parte=0/3] [avisa]
#
# Con 0 partidas solo comprueba las reglas. «ver=despensa» dibuja, turno por turno, la primera
# partida de los casos que llevan esa palabra en el nombre. «parte=0/3», «1/3» y
# «2/3» reparten los casos para medirlos a la vez. «avisa»: Greta avisa al capitán al ver la
# tarjeta (si no, el jugador automático calla).

const Data = preload("res://src/data/data.gd")
const Game = preload("res://src/core/game.gd")
const AI = preload("res://src/core/ai.gd")

const CAPITULO := "chapter_nave3"

var fallas := 0
var pruebas := 0
var parte := 0                                 # parte=k/n: de los casos del jugador automático, uno de cada n
var partes := 1
var casos_vistos := 0


# Cuánto se movió la lealtad de id en este capítulo por lo que alguien hizo.
static func movida(s: Dictionary, id: String) -> float:
	var n := 0.0
	for e in Game._anotado(s):
		if str(e.get("id", "")) == id:
			n += float(e.n)
	return n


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


static func sin_enjambre(s: Dictionary) -> void:
	for e in enjambre(s): e.alive = false


static func bicho(s: Dictionary, cls: String, x: int, y: int) -> Dictionary:
	var u: Dictionary = Game._make_unit({"cls": cls, "team": "enemy", "x": x, "y": y, "ai": "hunt"}, 0)
	u.id = "%s_t%d" % [cls, s.units.size()]
	s.units.append(u)
	return u


static func _aplicar(s: Dictionary, u: Dictionary, p: Dictionary) -> Array:
	Game.move_unit(s, u, p.x, p.y)
	if p.action != null and p.action.type == "attack":
		return Game.act_attack(s, u, Game.unit_by_id(s, p.action.target))
	return Game.act_wait(s, u)


# Juega la fase del enjambre con su IA y abre el turno siguiente.
static func enemigos(s: Dictionary) -> Array:
	var ev: Array = Game.end_phase(s)
	if s.result != null or s.phase != "enemy": return ev
	for e in AI.ai_order(s, "enemy"):
		if not Game.on_map(e) or s.result != null: continue
		ev.append_array(_aplicar(s, e, AI.plan_enemy(s, e)))
	if s.result == null: ev.append_array(Game.end_phase(s))
	return ev


# Pasa el turno entero sin que nadie haga nada.
static func pasar(s: Dictionary) -> Array:
	var ev: Array = Game.end_phase(s)
	if s.result == null: ev.append_array(Game.end_phase(s))
	return ev


static func hasta_el_turno(s: Dictionary, n: int) -> void:
	while s.result == null and int(s.turn) < n: pasar(s)


# El legado de una campaña jugada hasta acá: caídos en popa, y si se perdió cada sala.
static func legado_con(caidos: Array, pierde_popa: bool = false, pierde_relevo: bool = false, despiertan: Array = ["clara", "dante"]) -> Dictionary:
	var s1: Dictionary = Game.create_game(Data.chapter("chapter_nave1"), 3)
	for id in caidos: Game._kill(s1, Game.unit_by_id(s1, id), [], "combat")
	s1.result = "retreat" if pierde_popa else "victory"
	var l1: Dictionary = Game.legado(s1)
	var s2: Dictionary = Game.create_game(Data.chapter("chapter_nave2"), 3, l1)
	if despiertan.size() == 3: Game.decidir(s2, Data.chapter("chapter_nave2"), "capsulas", 3)
	elif despiertan == ["clara"]: Game.decidir(s2, Data.chapter("chapter_nave2"), "capsulas", 1)
	if pierde_relevo:
		s2.result = "retreat"
		return Game.legado(s2)
	sin_enjambre(s2)
	Game._despertar(s2, [])
	for id in ["clara", "dante", "amparo"]:       # quien despertó y cayó antes de que terminara
		var u = Game.unit_by_id(s2, id)
		if u != null and not despiertan.has(id) and not (id == "amparo" and despiertan.has("dante")): Game._kill(s2, u, [], "combat")      # sin Noemí, la segunda es Amparo
	s2.result = "victory"
	return Game.legado(s2)


# Ese mismo legado, después de pasar por la sala de agricultura: cajas de comida en la
# despensa y la rama del árbol plantada para rama.
static func por_la_cosecha(l, cajas: int = 3, rama: String = "aire") -> Dictionary:
	var cap: Dictionary = Data.chapter("chapter_cosecha")
	var s: Dictionary = Game.create_game(cap, 3, l)
	sin_enjambre(s)
	Game.decidir(s, cap, "rama", rama)
	s.result = "victory"
	var out: Dictionary = Game.legado(s)
	out.despensa = cajas
	return out


# Y después de pasar por la garganta, con todos los que quedaban y sin grietas abiertas.
static func por_la_garganta(l, victoria: bool = true) -> Dictionary:
	var s: Dictionary = Game.create_game(Data.chapter("chapter_tunel"), 3, l)
	sin_enjambre(s)
	for b in s.breaches: b.open = false
	s.result = "victory" if victoria else "retreat"
	return Game.legado(s)


func ids(lista: Array) -> Array:
	return lista.map(func(u): return u.id)


func tripulacion(s: Dictionary) -> Array:
	var out := []
	for u in s.units:
		if u.team == "player" and u.alive: out.append(u.id)
	out.sort()
	return out


# ---------- las reglas ----------

func mesa() -> void:
	var cap: Dictionary = Data.chapter(CAPITULO)
	ok(cap.kind == "descanso" and int(cap.number) == 5, "el capítulo 5 es un descanso")
	var s := nueva()
	ok(s.kind == "descanso" and s.result == null and s.phase == "player", "arranca en el turno del jugador")
	ok(int(s.rest.turns) == 20 and Game.rest_left(s) == 20, "con las dos salas en pie el descanso dura 20 turnos")
	# sin partida anterior: los seis, los dos que despierta el protocolo y Robles, a quien despiertan en la antesala de la bodega
	ok(tripulacion(s) == ["clara", "dante", "greta", "ibarra", "maidana", "nico", "noemi", "quiroga", "robles"], "sin legado se sientan los seis, Clara, Dante y Robles: %s" % [tripulacion(s)])
	ok(Game.unit_by_id(nueva(1, legado_con([])), "robles") == null, "Robles sigue dormido si no se lo despertó")
	# todos sentados menos quien se fue
	var it: Dictionary = Game.intruder(s)
	ok(it.id == "ibarra" and it.escaped and it.get("fuera", false) and not Game.on_map(it), "Ibarra no está en el tablero al empezar")
	for u in s.units:
		if u.team != "player" or not Game.on_map(u): continue
		ok(Game.tile_at(s, u.x, u.y) == "l", "%s arranca sentado" % u.id)
	var g: Dictionary = Game.unit_by_id(s, "greta")
	ok(Game.at_console(s, g.x, g.y), "Greta arranca al lado de la consola")
	ok(Game.orders_left(s) == 2, "Greta da dos órdenes por turno")
	# las compuertas cerradas, menos los cuatro cortes de los pasillos largos, y las dos zonas sin paso entre sí
	ok(s.doors.size() == 21 and s.doors.all(func(d): return not d.stuck), "21 compuertas, ninguna trabada")
	var abiertas: Array = ids(s.doors.filter(func(d): return d.open))
	abiertas.sort()
	ok(abiertas == ["cortePopaBabor", "cortePopaEstribor", "corteProaBabor", "corteProaEstribor"], "arrancan abiertos los cuatro cortes, y nada más: %s" % [abiertas])
	ok(Game.open_doors(s) == 4, "el marcador cuenta cuatro abiertas")
	for d in s.doors:
		for t in d.tiles: ok(Game.tile_at(s, t[0], t[1]) == ("J" if d.open else "I"), "la compuerta %s está en el mapa como dice" % d.id)
	# con los cortes abiertos, cada pasillo largo es uno solo
	var suelto := bicho(s, "roedor", 6, 1)
	var corre: Dictionary = Game.reachable(s, suelto, null, 99)
	ok(corre.has(Game.key(20, 2)) and not corre.has(Game.key(7, 4)) and not corre.has(Game.key(4, 2)), "por el pasillo de popa se va de punta a punta, y no se sale de él")
	suelto.alive = false
	var q: Dictionary = Game.unit_by_id(s, "quiroga")
	var reach: Dictionary = Game.reachable(s, q, null, 99)
	var afuera := false
	for n in reach.values():
		if not Game.in_mess(s, n.x, n.y): afuera = true
	ok(not afuera, "con todo cerrado, del comedor no se sale")
	# las cajas, las terminales y los conductos
	ok(s.cajas.size() == 8 and Game.supplies_total(s) == 0, "ocho cajas en los depósitos, ninguna en el comedor")
	ok(s.terminals.size() == 4 and s.pruebas.is_empty(), "cuatro terminales sin registrar")
	ok(Game.open_breaches(s).size() == 7, "siete conductos abiertos (tres a popa, tres a proa y el del pasillo de servicio)")
	ok(Game.open_breaches(s).filter(func(b): return not Game.in_service(s, b.y)).size() == 6 and Game.in_service(s, 13) and not Game.in_service(s, 12), "seis de ellos en la cubierta, que es otro tablero que el pasillo de servicio")
	var sueltos: Array = enjambre(s).filter(func(e): return not Game.in_service(s, e.y))
	ok(sueltos.size() == 11 and enjambre(s).size() == 16, "once bichos sueltos en la cubierta y cinco en el pasillo de servicio: %d y %d" % [sueltos.size(), enjambre(s).size() - sueltos.size()])
	for dep in [[1, 4, 1, 2], [22, 25, 1, 2], [1, 4, 10, 11], [22, 25, 10, 11]]:
		ok(sueltos.any(func(e): return e.x >= dep[0] and e.x <= dep[1] and e.y >= dep[2] and e.y <= dep[3]), "hay enjambre dentro del depósito de (%d,%d)" % [dep[0], dep[2]])
	ok(Game.tile_at(s, 5, 6) == "v" and Game.tile_at(s, 21, 6) == "v", "los conductos de las bandas arrancan soldados")
	ok(not s.flags.get("corto", false), "sin salas perdidas no hay apuro")
	ok(not s.flags.get("adrenalina", false), "con médica no hay adrenalina")

	# con legado: solo quien despertó
	var l := legado_con([])
	var s2 := nueva(1, l)
	ok(tripulacion(s2) == ["clara", "dante", "greta", "ibarra", "maidana", "nico", "noemi", "quiroga"], "tras el deshielo normal: los seis, Clara y Dante")
	var l3 := legado_con([], false, false, ["clara", "dante", "robles"])
	var s3 := nueva(1, l3)
	ok(tripulacion(s3).has("robles") and tripulacion(s3).size() == 9, "con tres cápsulas despierta también Robles")
	var l1 := legado_con([], false, false, ["clara"])
	var s4 := nueva(1, l1)
	ok(tripulacion(s4).size() == 7 and not tripulacion(s4).has("dante"), "con una cápsula, uno solo: %s" % [tripulacion(s4)])
	# los números y lo aprendido se heredan
	var con_nivel: Dictionary = l.duplicate(true)
	con_nivel.tripulacion.nico.lvl = 5
	con_nivel.tripulacion.nico.maxhp = 31
	var s5 := nueva(1, con_nivel)
	ok(int(Game.unit_by_id(s5, "nico").lvl) == 5 and int(Game.unit_by_id(s5, "nico").hp) == 31, "Nico trae su nivel y su vida")
	# quién maneja la consola y quién se lleva la tarjeta, según quién falte
	var sg := nueva(1, legado_con(["greta"]))
	ok(Game.unit_by_id(sg, "greta") == null, "sin Greta")
	var n: Dictionary = Game.unit_by_id(sg, "nico")
	ok(Game.at_console(sg, n.x, n.y) and Game.orders_left(sg) == 1, "sin Greta, Nico se sienta a la consola y da una orden por turno")
	ok(n.cls == "relevo", "y ya tomó su soplete")
	var si := nueva(1, legado_con(["ibarra"], false, false, ["dante"]))
	ok(Game.intruder(si).id == "dante", "sin Ibarra ni Clara, la tarjeta se la lleva Dante: %s" % Game.intruder(si).id)
	var sic := nueva(1, legado_con(["ibarra"]))
	ok(Game.intruder(sic).id == "clara", "sin Ibarra, la tarjeta se la lleva Clara")
	var sn := nueva(1, legado_con(["ibarra", "greta"], false, false, []))
	ok(Game.intruder(sn).id == "noemi", "sin Ibarra, con Nico en la consola y sin tropa: Noemí. %s" % Game.intruder(sn).id)
	var solo := nueva(1, legado_con(["ibarra", "noemi", "maidana"], false, true))
	ok(not solo.has("intruder") or Game.intruder(solo).id == "nico", "si casi no queda nadie, se la lleva Nico o nadie")
	# sin médica, adrenalina
	var sm := nueva(1, legado_con(["noemi"], false, false, ["clara"]))
	ok(Game.unit_by_id(sm, "amparo") == null and sm.flags.get("adrenalina", false) and int(Game.unit_by_id(sm, "quiroga").adre) == 1, "sin Noemí ni Amparo cada uno lleva su dosis")
	var sa := nueva(1, legado_con(["noemi"]))
	ok(Game.unit_by_id(sa, "amparo") != null and not sa.flags.get("adrenalina", false), "con Amparo al botiquín, hay quien cure")


func compuertas() -> void:
	var s := nueva()
	sin_enjambre(s)
	var g: Dictionary = Game.unit_by_id(s, "greta")
	var q: Dictionary = Game.unit_by_id(s, "quiroga")
	# a mano: el capitán está al lado de la compuerta de babor del comedor
	var c: Dictionary = Game.commands_at(s, q)
	ok(ids(c.puerta) == ["comedorBabor"], "Quiroga tiene a mano la compuerta de babor: %s" % [ids(c.puerta)])
	var ev: Array = Game.act_door(s, q, c.puerta[0])
	ok(Game.tile_at(s, 8, 6) == "J" and q.acted, "la abre a mano y le gasta el turno")
	ok(ev.size() == 1 and ev[0].t == "door" and ev[0].open and not ev[0].order, "anota la apertura")
	var reach: Dictionary = Game.reachable(s, Game.unit_by_id(s, "maidana"), null, 99)
	ok(reach.has(Game.key(6, 6)) and not reach.has(Game.key(6, 2)), "por ahí se sale al pasillo de babor, y no más allá del mamparo")
	# desde la consola
	c = Game.commands_at(s, g)
	ok(int(c.consola) == 2, "Greta puede dar dos órdenes desde su asiento")
	var puertas: Array = Game.console_doors(s)
	ok(puertas.size() == 16, "la consola manda sobre las dieciséis compuertas de la cubierta, no sobre las de servicio: %d" % puertas.size())
	ok(not ids(puertas).has("radio"), "las del pasillo de servicio no responden")
	ev = Game.act_order(s, Game.door_by_id(s, "baborPopa"))
	ok(Game.tile_at(s, 6, 3) == "J" and Game.tile_at(s, 7, 3) == "J", "el mamparo se abre entero, sus dos hojas")
	ok(g.acted and s.console.op == "greta" and Game.orders_left(s) == 1, "Greta tomó la consola: ya actuó y le queda una orden")
	ok(ev[0].order and ev[0].by == "greta", "la orden queda anotada como de la consola")
	ok(int(Game.commands_at(s, g).consola) == 1, "y le queda una")
	Game.act_order(s, Game.door_by_id(s, "despensa"))
	ok(Game.orders_left(s) == 0 and Game.console_doors(s).is_empty(), "con la segunda se le acaban")
	reach = Game.reachable(s, Game.unit_by_id(s, "maidana"), null, 99)
	ok(reach.has(Game.key(1, 1)), "comedor, pasillo de babor, mamparo, despensa: hay camino")
	# no se cierra con alguien en el umbral
	var m: Dictionary = poner(s, "maidana", 8, 6)
	ok(not Game.can_toggle(s, Game.door_by_id(s, "comedorBabor")), "con Maidana en el umbral la compuerta no cierra")
	ok(Game.can_toggle(s, Game.door_by_id(s, "comedorBabor"), m), "salvo para quien se está corriendo de ahí")
	poner(s, "maidana", 7, 6)
	pasar(s)
	ok(Game.orders_left(s) == 2 and s.console.op == "", "al turno siguiente la consola vuelve a tener sus órdenes")
	c = Game.commands_at(s, m)
	ok(ids(c.puerta).has("comedorBabor"), "Maidana la puede cerrar a mano desde el pasillo")
	Game.act_door(s, m, Game.door_by_id(s, "comedorBabor"))
	ok(Game.tile_at(s, 8, 6) == "I", "cerrada otra vez")
	# quien no está en la consola no da órdenes; quien se aleja tampoco
	ok(int(Game.commands_at(s, q).consola) == 0, "el capitán no sabe usar la consola")
	ok(int(Game.commands_at(s, g, 11, 7).consola) == 0, "Greta lejos de la consola no da órdenes")
	poner(s, "greta", 11, 7)
	ok(Game.orders_left(s) == 0 and Game.operator(s) == null, "sin nadie en la consola no hay órdenes")
	var n: Dictionary = poner(s, "nico", 17, 6)
	ok(Game.orders_left(s) == 1 and Game.operator(s).id == "nico", "Nico en la consola da una")
	poner(s, "greta", 16, 5)
	ok(Game.operator(s).id == "greta", "de los dos, manda quien más sabe")
	g.acted = true
	ok(Game.operator(s).id == "nico", "si Greta ya actuó en otra cosa, queda Nico")
	n.acted = true
	ok(Game.operator(s) == null, "y si los dos actuaron, nadie")
	# el enjambre no pasa una compuerta cerrada, y se amontona contra ella
	var s2 := nueva()
	sin_enjambre(s2)
	var b := bicho(s2, "cortador", 15, 1)
	var plan: Dictionary = AI.plan_enemy(s2, b)
	ok(plan.action == null, "sin camino, no ataca")
	ok(absi(int(plan.x) - 13) + absi(int(plan.y) - 2) <= 1, "va hasta la compuerta del comedor y espera: %s,%s" % [plan.x, plan.y])
	Game.move_unit(s2, b, plan.x, plan.y)
	Game.act_order(s2, Game.door_by_id(s2, "comedorPopa"))
	plan = AI.plan_enemy(s2, b)
	ok(plan.action != null and plan.action.type == "attack", "abierta la compuerta, entra y ataca")
	# con la compuerta cerrada no hay tiro que la pase
	var s3 := nueva(1, legado_con([], false, false, ["clara", "dante", "robles"]))
	sin_enjambre(s3)
	var r: Dictionary = Game.unit_by_id(s3, "robles")
	poner(s3, "robles", 13, 4)
	var e := bicho(s3, "cortador", 13, 2)
	ok(not Game.can_hit(s3, r, 13, 4, e.x, e.y), "el fusil no atraviesa la compuerta cerrada")
	Game.act_order(s3, Game.door_by_id(s3, "comedorPopa"))
	ok(Game.can_hit(s3, r, 13, 4, e.x, e.y), "abierta, sí")
	# por encima de la mesa sí se dispara
	var e2 := bicho(s3, "cortador", 13, 7)
	ok(Game.can_hit(s3, r, 13, 5, e2.x, e2.y), "el fusil tira por encima de la mesa")
	# un corte cerrado parte el pasillo: lo de un tramo no pasa al otro
	var s4 := nueva()
	sin_enjambre(s4)
	var b4 := bicho(s4, "roedor", 7, 1)
	Game.act_order(s4, Game.door_by_id(s4, "cortePopaBabor"))
	ok(Game.tile_at(s4, 10, 1) == "I" and Game.tile_at(s4, 10, 2) == "I" and Game.open_doors(s4) == 3, "la consola cierra el corte de babor del pasillo de popa")
	var tramo: Dictionary = Game.reachable(s4, b4, null, 99)
	ok(tramo.has(Game.key(9, 2)) and not tramo.has(Game.key(11, 2)), "y lo que estaba en ese tramo queda encerrado en él")
	# no cierra con un bicho en el umbral
	var s5 := nueva()
	sin_enjambre(s5)
	bicho(s5, "roedor", 16, 2)
	ok(not Game.can_toggle(s5, Game.door_by_id(s5, "cortePopaEstribor")) and not ids(Game.console_doors(s5)).has("cortePopaEstribor"), "con un bicho parado en el corte, no cierra")


static func ve(s: Dictionary, x: int, y: int) -> bool:
	return Game.seen_tiles(s).has(Game.key(x, y))


static func a_la_vista(s: Dictionary) -> int:
	return enjambre(s).filter(func(u): return Game.sees(Game.seen_tiles(s), u)).size()


# Lo que se ve: todo lo comunicado con la tripulación, y nada de lo que hay detrás de una
# compuerta cerrada.
func niebla() -> void:
	var s := nueva()
	ok(Game.fogged(s) and Game.seen_tiles(Game.create_game(Data.chapter("chapter_nave1"), 1)) == null and Game.seen_tiles(Game.create_game(Data.chapter("chapter_nave2"), 1)) == null, "la niebla es de este capítulo")
	var solo_mesa := true
	for y in int(s.h):
		for x in int(s.w):
			if Game.walkable(s, x, y) and ve(s, x, y) != Game.in_mess(s, x, y): solo_mesa = false
	ok(solo_mesa, "con el comedor cerrado se ve el comedor y nada más")
	ok(ve(s, 13, 3) and ve(s, 8, 6) and ve(s, 13, 6) and ve(s, 17, 5), "con sus compuertas, la mesa y la consola")
	ok(a_la_vista(s) == 0 and enjambre(s).size() > 11, "del enjambre no se ve ninguno, aunque está")
	ok(not Game.open_breaches(s).any(func(b): return ve(s, b.x, b.y)), "ni de los conductos")
	ok(Game.rows_shown(s) == 13, "el pasillo de servicio no existe todavía: %d filas" % Game.rows_shown(s))
	ok(AI.danger_tiles(s, Game.seen_tiles(s)).is_empty() and not AI.danger_tiles(s).is_empty(), "y la zona de peligro no los delata")
	# se abre el comedor a popa: aparece el pasillo entero, porque sus cortes están abiertos
	var popa: Dictionary = Game.door_by_id(s, "comedorPopa")
	Game.act_order(s, popa)
	ok(ve(s, 13, 1) and ve(s, 6, 1) and ve(s, 20, 2), "abierta la compuerta, se ve el pasillo de popa de punta a punta")
	ok(a_la_vista(s) >= 3 and ve(s, 13, 0) and ve(s, 8, 0), "con lo que anda por ahí y sus conductos: %d" % a_la_vista(s))
	ok(not ve(s, 2, 1) and ve(s, 5, 2) and not ve(s, 6, 5) and not ve(s, 13, 10), "la despensa, el pasillo de babor y el de proa siguen tapados")
	ok(not AI.danger_tiles(s, Game.seen_tiles(s)).is_empty(), "los que se ven sí marcan peligro")
	var todos: int = a_la_vista(s)
	# un corte cerrado tapa el resto del pasillo
	Game.act_order(s, Game.door_by_id(s, "cortePopaBabor"))
	ok(not ve(s, 8, 1) and ve(s, 11, 1) and ve(s, 20, 2) and a_la_vista(s) < todos, "al cerrar un corte se tapa su tramo")
	# y al cerrar, todo vuelve a taparse
	s.console.used = 0
	Game.act_order(s, popa)
	ok(not ve(s, 13, 1) and a_la_vista(s) == 0, "al cerrar la compuerta se vuelve a tapar todo")
	# quien queda del otro lado sigue viendo
	poner(s, "maidana", 13, 2)
	ok(ve(s, 13, 1) and ve(s, 20, 2) and not ve(s, 8, 1) and ve(s, 13, 5), "si alguien quedó del otro lado, ese tramo se sigue viendo")
	Game.unit_by_id(s, "maidana").alive = false
	ok(not ve(s, 13, 1), "y si cae, no")
	# el pasillo de servicio: nada hasta el turno 3, y después lo que alumbra quien llega
	s = nueva(4)
	sin_enjambre(s)
	hasta_el_turno(s, 2)
	ok(Game.rows_shown(s) == 13 and not ve(s, 3, 17), "en el turno 2 todavía no se ve el pasillo de servicio")
	hasta_el_turno(s, 3)
	ok(s.flags.get("llego", false) and Game.rows_shown(s) == int(s.h), "aparece con quien trae la tarjeta")
	ok(ve(s, 3, 17) and ve(s, 11, 17) and not ve(s, 14, 17), "se ve hasta el mamparo del medio")
	ok(ve(s, 2, 15) and not ve(s, 8, 15) and not ve(s, 21, 15), "y el cuarto que abrió; los otros, no")
	Game.unit_by_id(s, "ibarra").escaped = true
	ok(not ve(s, 3, 17) and not ve(s, 2, 15), "cuando se retira, el pasillo se vuelve a tapar")
	# nadie puede pegarle a quien no ve, ni recibir un golpe de ahí: lo que está a tiro está comunicado
	var tiros := 0
	var ciegos := 0
	for caso in 3:
		s = nueva(5)
		if caso == 1: Game.act_order(s, Game.door_by_id(s, "baborPopa"))
		elif caso == 2:
			for d in s.doors: Game._mover_compuerta(s, d, "", [])
		for u in s.units:
			if u.team == "player": u.alive = false
		var q: Dictionary = Game.unit_by_id(s, "quiroga")
		q.alive = true
		for y in int(s.h):
			for x in int(s.w):
				if not Game.walkable(s, x, y): continue
				q.x = x
				q.y = y
				var seen: Dictionary = Game.seen_tiles(s)
				for dy in range(-3, 4):
					for dx in range(-3, 4):
						if absi(dx) + absi(dy) > 3 or (dx == 0 and dy == 0) or not Game.in_map(s, x + dx, y + dy) or not Game.walkable(s, x + dx, y + dy): continue
						if absi(dx) + absi(dy) > 1 and not Game.line_of_sight(s, x, y, x + dx, y + dy): continue
						tiros += 1
						if not seen.has(Game.key(x + dx, y + dy)): ciegos += 1
	ok(tiros > 1000 and ciegos == 0, "nada pega desde donde no se ve: %d tiros posibles, %d a ciegas" % [tiros, ciegos])


func cajas() -> void:
	var s := nueva()
	sin_enjambre(s)
	var m: Dictionary = poner(s, "maidana", 2, 1)
	ok(Game.commands_at(s, m).cargar == null, "sin caja en la casilla no hay nada que cargar")
	var c: Dictionary = Game.commands_at(s, m, 1, 1)
	ok(c.cargar != null and c.cargar.tipo == "raciones", "sobre la caja de raciones, la puede cargar")
	Game.move_unit(s, m, 1, 1)
	var ev: Array = Game.act_carry(s, m, c.cargar)
	ok(m.has("carga") and m.acted and Game.crate_of(s, m).tipo == "raciones", "Maidana lleva la caja")
	ok(ev[0].t == "carry", "anota la carga")
	ok(Game.crate_at(s, 1, 1) == null, "ya no está en el piso")
	ok(Game.mov_of(m) == int(m.mov) - 1, "con la caja anda una casilla menos")
	# no pelea ni contesta
	m.acted = false
	var e := bicho(s, "cortador", 2, 1)
	ok(Game.commands_at(s, m).attack.is_empty(), "con una caja en brazos no ataca")
	var f: Dictionary = Game.forecast(s, e, m)
	ok(f.out != null and f.back == null, "y si lo atacan no contesta")
	e.alive = false
	# no carga dos
	ok(Game.commands_at(s, m, 1, 2).cargar == null, "no puede cargar otra")
	# la pasa
	var n: Dictionary = poner(s, "nico", 2, 1)
	c = Game.commands_at(s, m)
	ok(ids(c.pasar) == ["nico"] and c.soltar, "puede pasársela a Nico o soltarla")
	ev = Game.act_pass(s, m, n)
	ok(not m.has("carga") and n.has("carga") and Game.crate_of(s, n) != null and m.acted and not n.acted, "Nico la recibe y todavía puede andar")
	ok(ev[0].t == "pass" and ev[0].to == "nico", "anota el pase")
	ok(Game.commands_at(s, n).pasar.size() == 1, "Nico se la puede devolver")
	m.acted = false
	ok(ids(Game.commands_at(s, m).tomar) == ["nico"], "o Maidana se la puede tomar")
	Game.act_take(s, m, n)
	ok(m.has("carga") and not n.has("carga") and m.acted, "y se la toma")
	m.acted = false
	Game.act_pass(s, m, n)
	# la suelta fuera del comedor: no cuenta
	Game.move_unit(s, n, 2, 2)
	ev = Game.act_drop(s, n)
	ok(not n.has("carga") and Game.crate_at(s, 2, 2) != null and not ev[0].mesa, "soltada en la despensa")
	ok(Game.supplies_total(s) == 0, "fuera del comedor no cuenta")
	ok(not ev.any(func(x): return x.t == "xp"), "y no da experiencia")
	# la lleva al comedor
	n.acted = false
	Game.act_carry(s, n, Game.crate_at(s, 2, 2))
	poner(s, "nico", 9, 4)
	ok(Game.supplies(s).get("raciones", 0) == 1, "en brazos de alguien parado en el comedor ya cuenta")
	n.acted = false
	var xp0: int = n.xp
	var lvl0: int = n.lvl
	ev = Game.act_drop(s, n)
	ok(ev[0].mesa and (n.xp > xp0 or n.lvl > lvl0), "entregarla en el comedor da experiencia")
	ok(Game.supplies(s) == {"raciones": 1}, "una caja de raciones")
	# no se farmea
	n.acted = false
	Game.act_carry(s, n, Game.crate_at(s, 9, 4))
	n.acted = false
	ev = Game.act_drop(s, n)
	ok(not ev.any(func(x): return x.t == "xp"), "volver a soltarla no da más experiencia")
	# no se suelta sobre otra
	var k2: Dictionary = s.cajas[1]
	k2.x = 9
	k2.y = 8
	var q: Dictionary = poner(s, "quiroga", 9, 8)
	Game.act_carry(s, q, k2)
	q.acted = false
	poner(s, "quiroga", 9, 4)
	poner(s, "nico", 11, 7)
	ok(Game.commands_at(s, q).soltar, "en una casilla entran dos cajas")
	var k3: Dictionary = k2.duplicate()
	k3.por = ""
	k3.x = 9
	k3.y = 4
	s.cajas.append(k3)
	ok(Game.crates_at(s, 9, 4) == 2 and not Game.commands_at(s, q).soltar, "la tercera ya no")
	s.cajas.pop_back()
	poner(s, "quiroga", 9, 8)
	Game.act_drop(s, q)
	ok(Game.supplies(s).raciones == 2, "y con esta, dos")
	# quien cae suelta la caja
	var s2 := nueva()
	var d: Dictionary = poner(s2, "dante", 25, 10)
	Game.act_carry(s2, d, Game.crate_at(s2, 25, 10))
	poner(s2, "dante", 20, 10)
	ev = []
	Game._kill(s2, d, ev, "combat")
	ok(Game.crate_at(s2, 20, 10) != null and ev.any(func(x): return x.t == "drop"), "la caja queda donde cayó quien la llevaba")


func charlas() -> void:
	var s := nueva()
	var q: Dictionary = Game.unit_by_id(s, "quiroga")
	var n: Dictionary = Game.unit_by_id(s, "nico")
	var t: Array = Game.talks_of(s, q, q.x, q.y)
	var con: Array = t.map(func(x): return x.con.id)
	con.sort()
	ok(con == ["clara", "maidana", "nico", "noemi", "robles"], "el capitán puede conversar con Clara, Maidana, Nico, Noemí y Robles: %s" % [con])
	ok(ids(Game.commands_at(s, q).charla.map(func(x): return x.con)).size() == 5, "commands_at lo ofrece")
	var xq: int = q.xp
	var xn: int = n.xp
	var ev: Array = Game.act_talk(s, q, "capitan_nico")
	ok(q.acted and not n.acted, "la conversación le gasta el turno solo a quien la empieza")
	ok(ev[0].t == "talk" and ev[0].a == "quiroga" and ev[0].b == "nico", "anota la conversación")
	ok(q.xp + 100 * (int(q.lvl) - 4) > xq and (n.xp > xn or int(n.lvl) > 1), "los dos ganan experiencia")
	ok(movida(s, "nico") == 1, "Nico gana lealtad al capitán")
	ok(ev.any(func(x): return x.t == "loyal" and x.id == "nico" and x.n == 1), "y queda anotado")
	ok(not Game.talks_of(s, q, q.x, q.y).any(func(x): return x.id == "capitan_nico"), "no se repite")
	# el otro sigue libre, y a quien ya actuó se le puede hablar
	ok(ids(Game.talks_of(s, n, n.x, n.y).map(func(x): return x.con)).has("dante"), "Nico todavía puede empezar otra")
	ev = Game.act_talk(s, n, "dante_nico")
	ok(n.acted and not Game.unit_by_id(s, "dante").acted, "y esa se la gasta a él")
	var no: Dictionary = Game.unit_by_id(s, "noemi")
	ok(ids(Game.talks_of(s, no, no.x, no.y).map(func(x): return x.con)).has("nico") and ids(Game.talks_of(s, no, no.x, no.y).map(func(x): return x.con)).has("quiroga"), "a Nico y al capitán, que ya actuaron, se les puede hablar")
	Game.act_talk(s, no, "noemi_nico")
	ok(no.acted and n.acted and s.mesa.filter(func(c): return c.hecha).size() == 3, "y ya van tres en un turno, y a Nico, que ya había hablado, le hablaron igual")
	# hace falta estar sentado
	var sin_robles := nueva(1, legado_con([]))
	ok(not Game.talks_of(sin_robles, Game.unit_by_id(sin_robles, "maidana"), 10, 7).any(func(x): return x.con.id == "robles"), "Robles no está: no hay conversación con él")
	s = nueva(1, legado_con([], false, false, ["clara", "dante", "robles"]))
	var m: Dictionary = Game.unit_by_id(s, "maidana")
	var r: Dictionary = Game.unit_by_id(s, "robles")
	ok(Game.talks_of(s, m, m.x, m.y).any(func(x): return x.con.id == "robles"), "Maidana y Robles pueden conversar")
	ok(Game.talks_of(s, m, 9, 8).is_empty(), "de pie en el comedor no")
	r.acted = true
	ok(Game.talks_of(s, m, m.x, m.y).any(func(x): return x.con.id == "robles"), "aunque Robles ya haya actuado")
	r.acted = false
	poner(s, "robles", 9, 4)
	ok(not Game.talks_of(s, m, m.x, m.y).any(func(x): return x.con.id == "robles"), "si Robles se levantó, tampoco")
	# con Dante muerto, la del capitán y Nico es otra
	var l := legado_con([])
	var s2 := nueva(1, l)
	Game._kill(s2, Game.unit_by_id(s2, "dante"), [], "combat")
	Game.act_talk(s2, Game.unit_by_id(s2, "quiroga"), "capitan_nico")
	ok(movida(s2, "nico") == 0, "con Dante muerto, hablar con el capitán no le devuelve la lealtad")
	# con bajas, la médica le pierde lealtad
	var s3 := nueva(1, legado_con(["maidana"]))
	Game.act_talk(s3, Game.unit_by_id(s3, "noemi"), "noemi_capitan")
	ok(movida(s3, "noemi") == -1, "con bajas, la conversación con el capitán le cuesta la lealtad de Noemí")
	var s4 := nueva()
	Game.act_talk(s4, Game.unit_by_id(s4, "noemi"), "noemi_capitan")
	ok(movida(s4, "noemi") == 0, "sin bajas, no")
	# todas las conversaciones tienen a los dos en el elenco y sus líneas
	for ch in Data.chapter(CAPITULO).charlas:
		ok(ch.entre.size() == 2 and ch.lines.size() >= 3, "la conversación %s es de dos y tiene líneas" % ch.id)
		for linea in ch.lines:
			if linea.has("who"): ok(ch.entre.has(linea.who), "en %s solo hablan los dos: %s" % [ch.id, linea.who])


func tarjeta() -> void:
	var s := nueva()
	var it: Dictionary = Game.intruder(s)
	ok(Game.card_seen_by(s) == null, "antes de que llegue no hay nada que ver")
	var ev := pasar(s)
	ok(not Game.on_map(it) and not ev.any(func(x): return x.t == "arrive"), "en el turno 2 todavía no está")
	ev = pasar(s)
	ok(int(s.turn) == 3 and Game.on_map(it) and it.x == 1 and it.y == 17, "en el turno 3 aparece en el pasillo de servicio")
	ok(ev.any(func(x): return x.t == "arrive" and x.id == "ibarra"), "y queda anotado")
	ok(it.get("tarjeta", false) and not it.acted and s.flags.get("llego", false), "con la tarjeta, y puede actuar")
	ok(Game.door_by_id(s, "radio").open and Game.tile_at(s, 2, 16) == "J", "el cuarto de radio ya está abierto")
	ok(Game.tile_at(s, 0, 17) == "R" and Game.is_exit(s, 0, 17), "tiene la compuerta de retirada a su espalda")
	# la consola lo ve
	var ve = Game.card_seen_by(s)
	ok(ve != null and ve.id == "greta", "Greta, en la consola, lo ve")
	ok(Game.see_card(s, ve) == "decide", "y le toca decidir")
	ok(Game.card_seen_by(s) == null, "se ve una sola vez")
	# callar: lo sigue
	var cap: Dictionary = Data.chapter(CAPITULO)
	Game.decidir(s, cap, "tarjeta", "calla")
	ok(s.flags.get("sigue", false) and not s.flags.get("descubierto", false), "si calla, la consola lo sigue y el capitán no sabe")
	ok(movida(s, "greta") == -1, "y Greta pierde lealtad al capitán")
	ok(ids(Game.console_doors(s)).has("cartas"), "ahora la consola abre las compuertas de servicio")
	Game.act_order(s, Game.door_by_id(s, "cartas"))
	ok(Game.tile_at(s, 8, 16) == "J", "le abre el cuarto de cartas")
	# registra la terminal
	Game.move_unit(s, it, 2, 15)
	var c: Dictionary = Game.commands_at(s, it)
	ok(c.registrar.size() == 1 and c.registrar[0].id == "radio", "al lado de la terminal de radio puede registrarla")
	ev = Game.act_search(s, it, c.registrar[0])
	ok(s.pruebas == ["radio"] and it.acted and ev[0].t == "proof" and ev[0].n == 1, "una prueba")
	ok(Game.commands_at(s, it).registrar.is_empty(), "no se registra dos veces")
	# a mano, con la tarjeta
	it.acted = false
	Game.move_unit(s, it, 11, 17)
	c = Game.commands_at(s, it)
	ok(ids(c.puerta) == ["servicio"], "abre a mano el mamparo del pasillo: %s" % [ids(c.puerta)])
	Game.act_door(s, it, c.puerta[0])
	ok(Game.tile_at(s, 12, 17) == "J", "abierto")
	# la tripulación no mueve las compuertas de servicio
	var q: Dictionary = Game.unit_by_id(s, "quiroga")
	ok(Game.hand_doors(s, q, 11, 17).is_empty(), "sin tarjeta, a mano no se abren")
	# se retira
	it.acted = false
	Game.move_unit(s, it, 0, 17)
	ok(Game.commands_at(s, it).escape, "sobre la compuerta de salida puede retirarse")
	ev = Game.act_escape(s, it)
	ok(not Game.on_map(it) and s.flags.get("retirado", false) and s.result == null, "se retira y la partida sigue")
	hasta_el_turno(s, 99)
	ok(s.result == "victory" and s.reason == "descanso", "el descanso termina solo: %s %s" % [s.result, s.reason])
	ok(not s.flags.get("tarde", false) and not s.flags.get("descubierto", false), "volvió a tiempo: nadie lo sabe")
	ok(not Game.pending_trial(s), "no hay juicio")
	var l: Dictionary = Game.legado(s)
	ok(l.pruebas == ["radio"] and not l.descubierto and l.tarjeta == "calla" and l.intruso == "ibarra", "el legado lleva la prueba y lo decidido")
	ok(l.lealtad.get("greta", 0) == -1.5, "y la lealtad de Greta: una por callar y media por la compuerta que le abrió")
	ok(int(l.lealtad.get("ibarra", 0)) == -1, "Ibarra leyó un registro: uno menos")
	ok(int(l.prestigio) == 0, "el prestigio del capitán no cambia")

	# avisar: la tarjeta queda anulada
	var s2 := nueva()
	hasta_el_turno(s2, 3)
	var it2: Dictionary = Game.intruder(s2)
	Game.see_card(s2, Game.card_seen_by(s2))
	Game.decidir(s2, cap, "tarjeta", "avisa")
	ok(s2.flags.get("revocada", false) and s2.flags.get("descubierto", false) and not s2.flags.get("sigue", false), "si avisa, el capitán anula la tarjeta y sabe")
	ok(movida(s2, "greta") == 1, "Greta gana lealtad al capitán")
	ok(not Game.card_works(s2, it2), "la tarjeta ya no abre")
	ok(Game.hand_doors(s2, it2, 8, 17).is_empty(), "ni a mano")
	ok(not ids(Game.console_doors(s2)).has("cartas"), "ni desde la consola")
	Game.move_unit(s2, it2, 2, 15)
	ok(Game.commands_at(s2, it2).registrar.size() == 1, "pero el cuarto que ya abrió lo puede registrar")
	ok(Game.pending_trial(s2) and Game.can_punish(s2), "hay a quién juzgar, y el capitán conserva su prestigio")

	# Nico en la consola: lo dice
	var s3 := nueva(1, legado_con(["greta"]))
	hasta_el_turno(s3, 3)
	var ve3 = Game.card_seen_by(s3)
	ok(ve3 != null and ve3.id == "nico", "sin Greta lo ve Nico")
	ok(Game.see_card(s3, ve3) == "avisa" and s3.flags.get("revocada", false) and s3.flags.get("descubierto", false), "y lo dice en voz alta")
	ok(Game._anotado(s3).is_empty(), "sin que cambie la lealtad de nadie")

	# nadie en la consola: nadie lo ve; cuando vuelve, sí
	var s4 := nueva()
	poner(s4, "greta", 11, 5)
	hasta_el_turno(s4, 4)
	ok(Game.card_seen_by(s4) == null and not s4.flags.get("visto", false), "con la consola sola, nadie lo ve")
	poner(s4, "greta", 16, 5)
	ok(Game.card_seen_by(s4) != null, "cuando Greta vuelve a la consola, lo ve")

	# sin capitán: la consola lo sigue sin preguntar
	var s5 := nueva(1, legado_con(["quiroga"]))
	hasta_el_turno(s5, 3)
	ok(Game.see_card(s5, Game.card_seen_by(s5)) == "mando" and s5.flags.get("sigue", false), "sin capitán, la consola lo sigue")
	hasta_el_turno(s5, 99)
	ok(s5.flags.get("tarde", false) and not s5.flags.get("descubierto", false), "y aunque no vuelva a tiempo, no hay quién lo descubra")

	# no vuelve a tiempo: lo echan en falta
	var s6 := nueva()
	hasta_el_turno(s6, 3)
	Game.see_card(s6, Game.card_seen_by(s6))
	Game.decidir(s6, cap, "tarjeta", "calla")
	sin_enjambre(s6)
	ev = []
	while s6.result == null: ev = pasar(s6)
	ok(s6.flags.get("tarde", false) and s6.flags.get("descubierto", false), "si el descanso termina con él adentro, el capitán lo descubre")
	ok(ev.any(func(x): return x.t == "late"), "y queda anotado")
	ok(Game.pending_trial(s6), "hay juicio")

	# muere en el pasillo: se pierde lo que averiguó
	var s7 := nueva()
	hasta_el_turno(s7, 3)
	var it7: Dictionary = Game.intruder(s7)
	Game.move_unit(s7, it7, 2, 15)
	Game.act_search(s7, it7, s7.terminals[0])
	Game._kill(s7, it7, [], "combat")
	ok(s7.flags.get("cayo", false) and s7.result == null, "si cae, la partida sigue")
	hasta_el_turno(s7, 99)
	var l7: Dictionary = Game.legado(s7)
	ok(l7.pruebas.is_empty() and l7.caidos.any(func(c): return c.id == "ibarra"), "y sus pruebas se pierden con él")
	ok(not Game.pending_trial(s7), "a un muerto no se lo juzga")

	# el conducto del pasillo solo suelta mientras él está adentro
	var s8 := nueva()
	var boca: Dictionary = s8.breaches[4]
	ok(str(boca.desde) == "intruso" and Game.entry_in(s8, boca) == -1, "antes de que entre, el conducto del pasillo no suelta nada")
	hasta_el_turno(s8, 3)
	ok(Game.entry_in(s8, boca) == 1, "con él adentro, suelta desde el turno 4")
	Game.act_escape(s8, Game.intruder(s8))
	ok(Game.entry_in(s8, boca) == -1, "cuando se retira, deja de soltar")


func juicio() -> void:
	var cap: Dictionary = Data.chapter(CAPITULO)
	var base := func(legado = null) -> Dictionary:
		var s := nueva(1, legado)
		hasta_el_turno(s, 3)
		var ve = Game.card_seen_by(s)
		if Game.see_card(s, ve) == "decide": Game.decidir(s, cap, "tarjeta", "avisa")
		var it: Dictionary = Game.intruder(s)
		Game.move_unit(s, it, 2, 15)
		Game.act_search(s, it, s.terminals[0])
		pasar(s)
		Game.move_unit(s, it, 0, 17)
		Game.act_escape(s, it)
		sin_enjambre(s)
		hasta_el_turno(s, 99)
		return s
	# dejarlo pasar
	var s: Dictionary = base.call()
	ok(s.result == "victory" and Game.pending_trial(s) and Game.can_punish(s), "descubierto, vivo, con prestigio: el capitán decide")
	Game.decidir(s, cap, "juicio", "nada")
	var l: Dictionary = Game.legado(s)
	ok(int(l.prestigio) == -1, "dejarlo pasar le cuesta prestigio")
	ok(l.tripulacion.has("ibarra") and not l.has("presos"), "Ibarra sigue en su puesto")
	ok(l.pruebas == ["radio"] and l.descubierto and l.juicio == "nada", "con lo que averiguó")
	ok(int(l.lealtad.get("greta", 0)) == 1, "Greta, que avisó, quedó más cerca del capitán")
	# encerrarlo
	s = base.call()
	Game.decidir(s, cap, "juicio", "preso")
	l = Game.legado(s)
	ok(int(l.prestigio) == 0, "encerrarlo no le cuesta prestigio")
	ok(not l.tripulacion.has("ibarra") and l.presos.size() == 1 and l.presos[0].id == "ibarra", "Ibarra queda preso")
	ok(l.presos[0].datos.get("cls") == "segundo", "con sus números guardados, por si alguien lo saca")
	ok(not l.caidos.any(func(c): return c.id == "ibarra"), "no es un caído")
	ok(int(l.lealtad.get("noemi", 0)) == -1 and int(l.lealtad.get("nico", 0)) == -1, "Noemí y Nico le pierden lealtad al capitán")
	ok(int(l.lealtad.get("maidana", 0)) == 0, "Maidana no")
	ok(l.pruebas == ["radio"], "lo que averiguó sigue con él")
	# y no está en el capítulo que sigue
	var sig: Dictionary = Game.create_game(Data.chapter("chapter_nave2"), 1, l)
	ok(Game.unit_by_id(sig, "ibarra") == null, "un preso no está en el capítulo siguiente")
	var l2: Dictionary = Game.legado(sig)
	ok(l2.presos.size() == 1 and l2.pruebas == ["radio"] and l2.juicio == "preso", "y lo del juicio sigue en el legado de después")
	# lanzarlo al espacio
	s = base.call()
	Game.decidir(s, cap, "juicio", "espacio")
	l = Game.legado(s)
	var caido = null
	for c in l.caidos:
		if c.id == "ibarra": caido = c
	ok(caido != null and caido.get("ejecutado", false) and not l.tripulacion.has("ibarra"), "Ibarra es un caído, ejecutado")
	ok(l.pruebas.is_empty(), "y lo que averiguó se va con él")
	ok(int(l.lealtad.get("nico", 0)) == -2 and int(l.lealtad.get("dante", 0)) == -2, "casi todos le pierden dos de lealtad")
	ok(int(l.lealtad.get("noemi", 0)) == -3, "y la médica, tres: es un muerto más")
	ok(int(l.lealtad.get("greta", 0)) == -1, "Greta, que había ganado una por avisar, queda en menos uno")
	ok(int(l.lealtad.get("clara", 0)) == -2 and int(l.lealtad.get("maidana", 0)) == 0, "Clara también, y Maidana ninguno")
	s = base.call(legado_con([], false, false, ["clara", "dante", "robles"]))
	var antes_robles: int = Game.loyalty(s, Game.unit_by_id(s, "robles"))
	Game.decidir(s, cap, "juicio", "espacio")
	ok(Game.loyalty_by("robles", Game.legado(s).lealtad) == antes_robles - 1, "a Robles, que conoce el reglamento, le cuesta uno")
	ok(not l.lealtad.has("quiroga") and not l.lealtad.has("ibarra"), "ni el capitán ni el ejecutado cuentan")
	ok(int(l.prestigio) == 0, "el prestigio no baja: nadie vuelve a robarle")
	# si el ejecutado es Dante, Nico además lo llora
	var ld := legado_con(["ibarra"], false, false, ["dante"])
	s = base.call(ld)
	ok(Game.intruder(s).id == "dante", "sin Ibarra, el de la tarjeta es Dante")
	Game.decidir(s, cap, "juicio", "espacio")
	l = Game.legado(s)
	ok(Game.loyalty_by("nico", l.lealtad) == -3, "ejecutar a Dante le quita a Nico toda la confianza: %s" % [l.lealtad.get("nico", 0)])
	# sin prestigio no puede castigar, y encima pierde más
	var lp := legado_con([], true)
	s = base.call(lp)
	ok(Game.pending_trial(s) and not Game.can_punish(s), "con una sala perdida, el capitán no tiene prestigio para castigar")
	l = Game.legado(s)
	ok(int(l.prestigio) == -2, "y que lo hayan visto le cuesta otro punto: %s" % [l.prestigio])
	ok(l.tripulacion.has("ibarra"), "Ibarra sigue en su puesto")


func salas_perdidas() -> void:
	var l1 := legado_con([], true)
	var s := nueva(1, l1)
	ok(int(s.rest.turns) == 18 and s.flags.get("corto", false), "con popa perdida el descanso dura 18 turnos")
	var d: Dictionary = Game.door_by_id(s, "baborPopa")
	ok(d.open and d.stuck and Game.tile_at(s, 6, 3) == "Y" and Game.tile_at(s, 7, 3) == "Y", "el mamparo de babor a popa quedó trabado")
	ok(not Game.can_toggle(s, d) and not ids(Game.console_doors(s)).has("baborPopa"), "y no cierra, ni desde la consola")
	ok(not ids(Game.hand_doors(s, Game.unit_by_id(s, "quiroga"), 6, 2)).has("baborPopa"), "ni a mano")
	ok(Game.tile_at(s, 5, 6) == "V" and s.breaches[2].open, "el conducto de babor está abierto")
	ok(Game.tile_at(s, 21, 6) == "v" and not s.breaches[3].open, "el de estribor sigue soldado")
	ok(enjambre(s).any(func(e): return e.x == 7 and e.y == 4), "y hay un cortador más del lado de babor")
	var sin := nueva()
	ok(enjambre(s).size() == enjambre(sin).size() + 1, "uno más que con la sala en pie")
	var l2 := legado_con([], false, true)
	var s2 := nueva(1, l2)
	ok(int(s2.rest.turns) == 18, "con la sala de relevo perdida, 18 turnos")
	ok(Game.door_by_id(s2, "estriborProa").stuck and s2.breaches[3].open and not s2.breaches[2].open, "trabado el de estribor, abierto su conducto")
	ok(tripulacion(s2) == ["greta", "ibarra", "maidana", "nico", "noemi", "quiroga"], "y nadie despertó: %s" % [tripulacion(s2)])
	var l3 := legado_con([], true, true)
	var s3 := nueva(1, l3)
	ok(int(s3.rest.turns) == 16, "con las dos perdidas, 16 turnos")
	ok(Game.door_by_id(s3, "baborPopa").stuck and Game.door_by_id(s3, "estriborProa").stuck, "los dos mamparos trabados")
	ok(Game.open_breaches(s3).size() == 9, "y los nueve conductos abiertos")
	# el legado no cuenta como abierta una trabada
	sin_enjambre(s3)
	hasta_el_turno(s3, 99)
	ok(int(Game.legado(s3).puertas_abiertas) == 4, "una compuerta trabada no cuenta como una que se dejó abierta: quedan los cuatro cortes")
	var s3b := nueva(1, l3)
	sin_enjambre(s3b)
	for d3 in s3b.doors:
		if d3.open and not d3.stuck: Game._mover_compuerta(s3b, d3, "", [])
	hasta_el_turno(s3b, 99)
	ok(int(Game.legado(s3b).puertas_abiertas) == 0, "y cerrados los cortes, ninguna")


func turnos() -> void:
	var s := nueva()
	# lo que sale por los conductos
	var salio := {}
	var ev: Array
	while s.result == null:
		var t: int = s.turn
		ev = pasar(s)
		for e in ev:
			if e.t == "spawn": salio["%d:%d" % [t, int(e.breach)]] = Game.unit_by_id(s, e.id).cls
	var bocas: Array = Data.chapter(CAPITULO).breaches
	var toca := {}
	for i in bocas.size():
		var b: Dictionary = bocas[i]
		if b.has("si"): continue
		var n := 0
		var t := int(b.get("first", 1))
		if b.get("desde", "") == "intruso": t = maxi(t, 3)
		while t <= 19:
			toca["%d:%d" % [t, i]] = b.cls[n % b.cls.size()]
			n += 1
			t += int(b.get("every", 2))
	# el tope de bichos vivos puede frenar alguna salida: lo que salió tiene que ser parte de lo que toca
	for k in salio:
		ok(toca.has(k) and toca[k] == salio[k], "lo que salió en %s era lo que tocaba (%s)" % [k, salio[k]])
	ok(salio.size() >= 6, "salieron bichos por los conductos: %d" % salio.size())
	ok(not salio.keys().any(func(k): return k.begins_with("20:")), "al final del último turno no sale nada")
	ok(int(s.turn) == 20 and s.result == "victory" and s.reason == "descanso", "el descanso termina al final del turno 20")
	ok(ev.any(func(x): return x.t == "result"), "y anota el resultado")
	# soldar un conducto
	var s2 := nueva()
	sin_enjambre(s2)
	var g: Dictionary = poner(s2, "greta", 13, 1)
	var c: Dictionary = Game.commands_at(s2, g)
	ok(c.seal.size() == 1, "Greta puede soldar el conducto de popa")
	Game.act_seal(s2, g, c.seal[0])
	ok(not s2.breaches[0].open and Game.tile_at(s2, 13, 0) == "v" and Game.entry_in(s2, s2.breaches[0]) == -1, "soldado: por ahí ya no sale nada")
	ok(s2.result == null, "y la partida sigue")
	# si muere quien suelda, Nico toma el soplete
	var s3 := nueva()
	ev = []
	Game._kill(s3, Game.unit_by_id(s3, "greta"), ev, "combat")
	ok(Game.unit_by_id(s3, "nico").cls == "relevo" and ev.any(func(x): return x.t == "relief"), "sin Greta, Nico toma el soplete")
	# derrota: no queda nadie
	var s4 := nueva()
	ev = []
	for u in s4.units:
		if u.team == "player" and Game.on_map(u): Game._kill(s4, u, ev, "combat")
	ok(s4.result == "defeat" and s4.reason == "todos", "si no queda nadie en la cubierta, se pierde")
	# el enjambre de los depósitos no sale de su rincón
	var s5 := nueva()
	for d in s5.doors:
		if d.sector == "cubierta" and not d.open: Game._mover_compuerta(s5, d, "", [])
	var guardia = null
	for e in enjambre(s5):
		if e.ai == "lair" and e.x == 3 and e.y == 11: guardia = e
	ok(guardia != null, "hay un cortador en el pañol")
	for i in 3: enemigos(s5)
	ok(absi(guardia.x - 3) + absi(guardia.y - 11) <= 3, "y no se aleja de ahí aunque esté todo abierto")


func herencia() -> void:
	var s := nueva()
	sin_enjambre(s)
	# dos de raciones, una de botiquín, una de células, las dos de chapas, al comedor
	var destinos := {"raciones1": [9, 4], "raciones2": [10, 4], "botiquin1": [11, 4], "celulas1": [12, 4], "chapas1": [14, 4], "chapas2": [15, 4]}
	for k in s.cajas:
		if destinos.has(k.id):
			k.x = destinos[k.id][0]
			k.y = destinos[k.id][1]
	ok(Game.supplies(s) == {"raciones": 2, "botiquin": 1, "celulas": 1, "chapas": 2}, "seis cajas en el comedor: %s" % [Game.supplies(s)])
	Game.act_order(s, Game.door_by_id(s, "comedorPopa"))
	Game.act_order(s, Game.door_by_id(s, "despensa"))
	hasta_el_turno(s, 3)
	Game.act_escape(s, Game.intruder(s))          # se asoma y vuelve: nadie lo vio
	hasta_el_turno(s, 99)
	var l: Dictionary = Game.legado(s)
	ok(l.de == "nave3" and l.suministros == {"raciones": 2, "botiquin": 1, "celulas": 1, "chapas": 2}, "el legado lleva los suministros: %s" % [l.suministros])
	ok(int(l.despensa) == int(s.despensa) + 2, "y las raciones pasan a la despensa: %d" % int(l.despensa))
	ok(int(l.puertas_abiertas) == 6, "y cuántas compuertas quedaron abiertas: las dos que se abrieron y los cuatro cortes")
	ok(l.pruebas.is_empty() and not l.descubierto, "sin pruebas ni descubierto")
	ok(l.tripulacion.has("clara") and l.tripulacion.has("ibarra"), "y la tripulación de siempre")
	# en el capítulo que sigue (lo probamos sobre la sala de relevo)
	var sig: Dictionary = Game.create_game(Data.chapter("chapter_nave2"), 1, l)
	var q: Dictionary = Game.unit_by_id(sig, "quiroga")
	ok(q.hp == q.maxhp, "todos arrancan con la vida entera")
	ok(sig.flags.get("adrenalina", false) and int(q.adre) == 1, "con una caja de botiquín, una dosis cada uno aunque haya médica")
	ok(int(sig.flags.get("celulas", 0)) == 1 and int(sig.flags.get("chapas", 0)) == 2, "células y chapas quedan a mano")
	var base: Dictionary = Game.create_game(Data.chapter("chapter_nave2"), 1, legado_con([]))
	var e := bicho(sig, "cortador", q.x, q.y - 1)
	var e0 := bicho(base, "cortador", q.x, q.y - 1)
	var con: int = Game.forecast(sig, q, e).out.dmg
	var sin: int = Game.forecast(base, Game.unit_by_id(base, "quiroga"), e0).out.dmg
	ok(con == sin + 1, "con células, un punto más de daño: %d contra %d" % [con, sin])
	ok(Game.forecast(sig, e, q).out.dmg == Game.forecast(base, e0, Game.unit_by_id(base, "quiroga")).out.dmg, "al enjambre no le suma")
	# las chapas: una abertura de varias pasadas, en una
	var popa: Dictionary = Game.create_game(Data.chapter("chapter_nave1"), 1, l)
	var gp: Dictionary = Game.unit_by_id(popa, "greta")
	var b: Dictionary = popa.breaches[0]
	b.need = 3
	Game.act_seal(popa, gp, b)
	ok(not b.open and int(popa.flags.chapas) == 1, "con una chapa, una abertura de tres pasadas se cierra en una")
	var b2: Dictionary = popa.breaches[1]
	b2.need = 1
	Game.act_seal(popa, gp, b2)
	ok(int(popa.flags.chapas) == 1, "y en una de una sola pasada no se gasta")
	# sin traer nada, la despensa queda como estaba
	var s2 := nueva()
	sin_enjambre(s2)
	hasta_el_turno(s2, 99)
	var lh: Dictionary = Game.legado(s2)
	ok(int(lh.suministros.raciones) == 0 and int(lh.despensa) == int(s2.despensa), "sin raciones, la despensa no crece")
	var hamb: Dictionary = Game.create_game(Data.chapter("chapter_nave2"), 1, lh)
	var qh: Dictionary = Game.unit_by_id(hamb, "quiroga")
	ok(qh.hp == qh.maxhp, "y nadie arranca con menos vida por eso: lo que se come se decide en la mesa")
	ok(not hamb.flags.get("adrenalina", false), "y sin botiquín no hay adrenalina con médica a bordo")
	ok(not Game.legado(hamb).has("suministros"), "los suministros se gastan en ese capítulo: no pasan al de después")


func voces() -> void:
	# el guion: las escenas que el juego va a pedir existen y nadie habla en rioplatense
	var cap: Dictionary = Data.chapter(CAPITULO)
	for e in ["intro", "llegada", "tarjeta", "tarjetaNico", "tarjetaMando", "anulada", "prueba_radio", "prueba_cartas", "prueba_manifiesto", "prueba_orden", "retirada", "tarde", "final"]:
		ok(cap.script.has(e) and cap.script[e].size() > 0, "el guion tiene la escena " + e)
	for t in cap.terminals: ok(cap.script.has("prueba_" + str(t.id)), "hay escena para la terminal " + str(t.id))
	var prohibidas := ["acá", "vos", "ustedes", "tenés", "podés", "querés", "sabés", "mirá", "andá", "vení", "hacé", "decí", "che", "allá", "sos", "tenéis"]
	var textos := []
	for nombre in cap.script:
		for l in cap.script[nombre]:
			if l.has("text"): textos.append(str(l.text))
			for o in l.get("opciones", []): textos.append(str(o.text) + " " + str(o.name))
			if l.has("titulo"): textos.append(str(l.titulo) + " " + str(l.get("nota", "")))
	for ch in cap.charlas:
		for l in ch.lines: textos.append(str(l.text))
	for k in cap.kinds.values(): textos.append(str(k.text))
	for d in cap.doors: textos.append(str(d.name))
	ok(textos.size() > 150, "hay guion: %d textos" % textos.size())
	var limpio := RegEx.new()
	limpio.compile("[^a-záéíóúüñ]+")
	for t in textos:
		var palabras: Array = limpio.sub(t.to_lower(), " ", true).split(" ", false)
		for p in prohibidas:
			ok(not palabras.has(p), "«%s» no va en español neutro: %s" % [p, t])
	# las decisiones
	var eligen := []
	for nombre in cap.script:
		for l in cap.script[nombre]:
			if l.has("elige"): eligen.append(l)
	ok(eligen.size() == 3 and eligen[0].elige == "racion" and eligen[1].elige == "tarjeta" and eligen[2].elige == "juicio", "tres decisiones: la comida, la tarjeta y el juicio")
	ok(eligen[0].opciones.map(func(o): return o.v) == Game.RACIONES.keys(), "la comida: entera, media o nada")
	ok(eligen[1].opciones.map(func(o): return o.v) == ["calla", "avisa"], "la tarjeta: callar o avisar")
	ok(eligen[2].opciones.map(func(o): return o.v) == ["nada", "preso", "espacio"], "el juicio: dejarlo pasar, encerrarlo o lanzarlo al espacio")
	for o in eligen[2].opciones: ok(cap.trial.has(o.v), "el mapa dice cuánto cuesta " + str(o.v))
	# el título de la campaña no se explica
	for t in textos:
		if t.contains("CIMBEL"): continue
		ok(not t.to_lower().contains("cimbel"), "nadie explica la palabra: " + t)
	ok(not " ".join(textos).contains("Candelaria"), "la nave no se nombra todavía")


# ---------- el jugador automático ----------
# Sencillo, y sin picardía: sirve para ver que la partida llega al final y cuánto se junta
# según cuánto se arriesgue. Va a buscar los depósitos de PLAN (de a dos por caja, más una
# escolta) por uno de dos caminos (ruta):
#   banda   sale por el costado del comedor, dobla en la esquina por el mamparo y entra al
#           último tramo del pasillo, que antes se separó del resto cerrando el corte
#   medio   sale derecho al medio del pasillo largo, con los tres conductos sueltos
# cierra: si usa las compuertas contra el enjambre (los cortes al salir, y detrás al volver)
# o las deja como están. Quien se queda conversa en la mesa. Quien lleva la tarjeta lee
# «quiere» registros y se retira.

const DEPOSITOS := {
	"despensa": {"tipo": "raciones", "medio": "comedorPopa", "corte": "cortePopaBabor", "banda": "comedorBabor", "mamparo": "baborPopa"},
	"enfermeria": {"tipo": "botiquin", "medio": "comedorPopa", "corte": "cortePopaEstribor", "banda": "comedorEstribor", "mamparo": "estriborPopa"},
	"panol": {"tipo": "celulas", "medio": "comedorProa", "corte": "corteProaBabor", "banda": "comedorBabor", "mamparo": "baborProa"},
	"taller": {"tipo": "chapas", "medio": "comedorProa", "corte": "corteProaEstribor", "banda": "comedorEstribor", "mamparo": "estriborProa"},
}
# quién sale primero: adelante los que pelean (escoltan), atrás los que cargan
const SALIDA := ["dante", "maidana", "robles", "quiroga", "clara", "noemi", "nico", "ibarra", "greta"]
const PUERTA_DE := {"radio": "radio", "cartas": "cartas", "manifiesto": "sobrecargo", "orden": "archivo"}
const TOPE := 24

static var plan := ["despensa"]
static var ruta := "banda"                     # por dónde sale: banda o medio
static var cierra := true                      # si cierra compuertas para frenar al enjambre
static var quiere := 2                         # registros que lee antes de retirarse
static var decide := "calla"                   # lo que hace Greta al ver la tarjeta
static var castigo := "preso"                  # lo que hace el capitán, si puede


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


static func _mejor_ataque(s: Dictionary, u: Dictionary, threat: Array) -> Variant:
	var mejor = null
	if u.has("carga"): return null
	for n in _paradas(s, u):
		var riesgo := _riesgo(s, threat, u, n.x, n.y)
		for t in Game.targets_from(s, u, n.x, n.y):
			var f := Game.forecast(s, u, t, n.x, n.y)
			if f.out == null: continue
			var sc: float = Game.expected_damage(f.out)
			if f.out.dmg * f.out.times >= t.hp: sc += 6.0 * f.out.hit / 100.0
			for g in f.get("also", []):
				var e: float = Game.expected_damage(g.st)
				if g.u.team == "enemy": sc += e
				else: sc -= e * 4.0 + 3.0
			sc -= Game.expected_damage(f.back) * 0.6 + riesgo
			if f.back != null and f.back.dmg * f.back.times >= u.hp: sc -= 30.0
			if mejor == null or sc > mejor.sc: mejor = {"sc": sc, "n": n, "t": t}
	return mejor


# Lleva a u lo más cerca que pueda de alguna de las metas. Devuelve a cuánto quedó.
static func _acercar(s: Dictionary, u: Dictionary, metas: Array, threat: Array) -> int:
	if metas.is_empty(): return 99
	var field := Game.distance_field(s, metas)
	var mejor = null
	for n in _paradas(s, u):
		var d: int = field.get(Game.key(n.x, n.y), 99)
		var sc: float = -float(d) - _riesgo(s, threat, u, n.x, n.y) * 0.5 - n.cost * 0.01
		if mejor == null or sc > mejor.sc: mejor = {"sc": sc, "n": n, "d": d}
	if mejor == null: return 99
	Game.move_unit(s, u, mejor.n.x, mejor.n.y)
	return mejor.d


static func _afuera(s: Dictionary, u: Dictionary) -> bool:
	return not Game.in_service(s, u.y) and not Game.in_mess(s, u.x, u.y)


static func _en_deposito(x: int) -> bool:
	return x <= 4 or x >= 22


# Las cajas que todavía están tiradas en un depósito del plan.
static func _por_buscar(s: Dictionary) -> Array:
	var tipos := plan.map(func(d): return DEPOSITOS[d].tipo)
	var out := []
	for k in s.cajas:
		if k.por == "" and not Game.in_mess(s, k.x, k.y) and (tipos.has(k.tipo) or not _en_deposito(k.x)): out.append(k)
	return out


static func _sillas(s: Dictionary) -> Array:
	var out := []
	for y in range(4, 9):
		for x in range(9, 18):
			if Game.in_mess(s, x, y) and Game.unit_at(s, x, y) == null: out.append([x, y])
	return out


# Las compuertas que hay que abrir para llegar a un depósito, en orden.
static func _camino(id: String) -> Array:
	var dep: Dictionary = DEPOSITOS[id]
	return [dep.medio, dep.corte, id] if ruta == "medio" else [dep.banda, dep.mamparo, id]


# Lo que falta cerrar antes de abrir el paso al depósito: por la banda, el corte.
static func _suelto(s: Dictionary, id: String) -> bool:
	return cierra and ruta == "banda" and Game.door_by_id(s, DEPOSITOS[id].corte).open and int(s.turn) < 5


static func _quedan(faltan: Array, id: String) -> bool:
	return faltan.any(func(k): return k.tipo == DEPOSITOS[id].tipo and _en_deposito(k.x))


# La consola: antes de que salgan (cerrar en falso) separa el tramo y abre el camino; al
# final del turno cierra lo que ya no hace falta.
static func _ordenes(s: Dictionary, salen: Array, cerrar: bool) -> void:
	if Game.operator(s) == null: return
	var faltan := _por_buscar(s)
	var afuera: bool = s.units.any(func(u): return u.team == "player" and Game.on_map(u) and _afuera(s, u))
	if not cerrar:
		if Game.rest_left(s) < 6 or salen.is_empty(): return
		var van: Array = plan.filter(func(id): return _quedan(faltan, id))
		for id in van:
			var corte: Dictionary = Game.door_by_id(s, DEPOSITOS[id].corte)
			if _suelto(s, id) and Game.console_doors(s).has(corte): Game.act_order(s, corte)
		for paso in 3:
			for id in van:
				if paso > 0 and _suelto(s, id): continue
				var d: Dictionary = Game.door_by_id(s, _camino(id)[paso])
				if not d.open and Game.console_doors(s).has(d): Game.act_order(s, d)
		return
	if not cierra and afuera: return
	for id in plan:
		var d: Dictionary = Game.door_by_id(s, id)
		var adentro: bool = s.units.any(func(u): return u.team == "player" and Game.on_map(u) and not Game.in_service(s, u.y) and _en_deposito(u.x) and absi(u.x - d.tiles[0][0]) <= 4 and absi(u.y - d.tiles[0][1]) <= 1)
		if d.open and not _quedan(faltan, id) and not adentro and Game.console_doors(s).has(d): Game.act_order(s, d)
	if afuera: return
	# nadie afuera: primero las del comedor, después lo demás
	for vuelta in 2:
		for d in s.doors:
			if d.sector == "cubierta" and d.open and (vuelta == 1 or str(d.id).begins_with("comedor")) and Game.console_doors(s).has(d): Game.act_order(s, d)


# Abre a mano una compuerta, si llega a ponerse al lado.
static func _a_mano(s: Dictionary, u: Dictionary, id: String) -> bool:
	var d = Game.door_by_id(s, id)
	if d == null or d.open or d.stuck: return false
	for n in _paradas(s, u):
		if Game.hand_doors(s, u, n.x, n.y).has(d):
			Game.move_unit(s, u, n.x, n.y)
			Game.act_door(s, u, d)
			return true
	return false


# Quien lleva la tarjeta: pelea si le conviene, lee los registros que quiere y se retira.
static func _con_la_tarjeta(s: Dictionary, u: Dictionary, threat: Array) -> void:
	var paradas := _paradas(s, u)
	var a = _mejor_ataque(s, u, threat)
	var salida := []
	for y in range(s.h):
		for x in range(s.w):
			if Game.is_exit(s, x, y): salida.append([x, y])
	var lejos: int = Game.distance_field(s, salida).get(Game.key(u.x, u.y), 99)
	var apuro: bool = lejos + 5 >= (Game.rest_left(s) - 1) * 4 or u.hp * 2 <= u.maxhp
	var sigue = null
	if Game.card_works(s, u) and s.pruebas.size() < quiere and not apuro:
		for t in s.terminals:
			if not t.done:
				sigue = t
				break
	if s.flags.get("revocada", false) and not apuro:                  # lo que tenga a mano, y se va
		for t in s.terminals:
			if not t.done and Game.door_by_id(s, PUERTA_DE[t.id]).open:
				sigue = t
				break
	if sigue != null:
		for n in paradas:
			if Game.terminals_at(s, u, n.x, n.y).has(sigue):
				Game.move_unit(s, u, n.x, n.y)
				Game.act_search(s, u, sigue)
				return
	if a != null and a.sc > 0.5 and not apuro:
		Game.move_unit(s, u, a.n.x, a.n.y)
		Game.act_attack(s, u, a.t)
		return
	if sigue != null:
		if int(sigue.x) > 12 and u.x < 12 and _a_mano(s, u, "servicio"): return
		if _a_mano(s, u, PUERTA_DE[sigue.id]): return
		var metas := [[int(sigue.x), int(sigue.y) + 1]]
		if not Game.door_by_id(s, PUERTA_DE[sigue.id]).open: metas = [[int(sigue.x), 17]]
		if int(sigue.x) > 12 and not Game.door_by_id(s, "servicio").open: metas = [[11, 17]]
		_acercar(s, u, metas, threat)
		Game.act_wait(s, u)
		return
	for n in paradas:
		if Game.is_exit(s, n.x, n.y):
			Game.move_unit(s, u, n.x, n.y)
			Game.act_escape(s, u)
			return
	_acercar(s, u, salida, threat)
	Game.act_wait(s, u)


static func turno(s: Dictionary) -> void:
	var cap: Dictionary = Data.chapter(CAPITULO)
	var ve = Game.card_seen_by(s)
	if ve != null and Game.see_card(s, ve) == "decide": Game.decidir(s, cap, "tarjeta", decide)
	var it = Game.intruder(s)
	var op = Game.operator(s)
	# quiénes salen: dos por caja y una escolta por depósito, de los que haya
	var libres := []
	for id in SALIDA:
		var u = Game.unit_by_id(s, id)
		if u == null or u.team != "player" or not Game.on_map(u) or Game.in_service(s, u.y): continue
		if op != null and is_same(u, op): continue
		libres.append(u)
	var salen: Array = libres.slice(0, mini(libres.size(), plan.size() * 3))
	var escoltas: int = clampi(salen.size() - plan.size() * 2, 0, plan.size())
	_ordenes(s, salen, false)
	var faltan := _por_buscar(s)
	var tomadas := {}
	var lista: Array = Game.pending_units(s, "player")
	lista.sort_custom(func(a, b): return (0 if a.has("carga") else 1) < (0 if b.has("carga") else 1))
	for u in lista:
		if s.result != null: return
		if not Game.on_map(u) or u.acted or (op != null and is_same(u, op)): continue
		var threat := AI.build_threat(s)
		if it != null and is_same(u, it):
			_con_la_tarjeta(s, u, threat)
			continue
		# con una caja: a la mesa
		if u.has("carga"):
			_acercar(s, u, _sillas(s), threat)
			if Game.in_mess(s, u.x, u.y) and Game.crate_at(s, u.x, u.y) == null: Game.act_drop(s, u)
			else: Game.act_wait(s, u)
			continue
		var paradas := _paradas(s, u)
		# la médica cura a quien tenga a mano muy herido
		if Game.class_of(u).get("heal", 0) > 0:
			var hecho := false
			for n in paradas:
				for o in Game.commands_at(s, u, n.x, n.y).heal:
					if not hecho and o.hp * 2 <= o.maxhp and (Game.in_mess(s, n.x, n.y) or _afuera(s, u)):
						Game.move_unit(s, u, n.x, n.y)
						Game.act_heal(s, u, o)
						hecho = true
			if hecho: continue
		var a = _mejor_ataque(s, u, threat)
		var sale: bool = salen.has(u)
		var puesto: int = salen.find(u)
		var suyo: String = plan[puesto % plan.size()] if sale else ""       # cada uno a un depósito
		# lo que la consola no llegó a abrir (o si no hay quién la maneje), a mano
		if sale and Game.orders_left(s) == 0 and Game.rest_left(s) >= 6 and not faltan.is_empty():
			var abrio := false
			for id in plan:
				if abrio or not _quedan(faltan, id) or (id != suyo and _quedan(faltan, suyo)): continue
				for paso in 3:
					if not abrio and not (paso > 0 and op != null and _suelto(s, id)): abrio = _a_mano(s, u, _camino(id)[paso])
			if abrio: continue
		# una caja a tiro: la levanta (los que cargan primero; la escolta, si no hay a quién pegarle)
		var carga: bool = sale and (puesto >= escoltas or (a == null and not faltan.is_empty()))
		if carga and Game.rest_left(s) >= 3:
			var mia = null
			for n in paradas:
				var k = Game.crate_at(s, n.x, n.y)
				if k != null and faltan.has(k) and not tomadas.has(k.id) and (mia == null or n.cost < mia.n.cost): mia = {"k": k, "n": n}
			if mia != null and (a == null or a.sc < 4.0):
				Game.move_unit(s, u, mia.n.x, mia.n.y)
				Game.act_carry(s, u, mia.k)
				tomadas[mia.k.id] = true
				continue
		# quien va a cargar no se entretiene: pelea solo si el golpe vale la pena
		var vale: float = 3.0 if (carga and puesto >= escoltas and Game.rest_left(s) >= 4) else 0.5
		if a != null and a.sc > vale and (sale or Game.in_mess(s, a.n.x, a.n.y)):
			Game.move_unit(s, u, a.n.x, a.n.y)
			Game.act_attack(s, u, a.t)
			continue
		if carga and Game.rest_left(s) >= 4:
			var metas := []
			for k in faltan:
				if not tomadas.has(k.id) and (k.tipo == DEPOSITOS[suyo].tipo or not _quedan(faltan, suyo)): metas.append([k.x, k.y])
			if not metas.is_empty() and _acercar(s, u, metas, threat) < 90:
				Game.act_wait(s, u)
				continue
		# la escolta acompaña a los que cargan mientras estén afuera
		if sale:
			var metas := []
			for o in salen:
				if not is_same(o, u) and Game.on_map(o) and _afuera(s, o) and (o.has("carga") or salen.find(o) >= escoltas):
					for d in Game.DIRS: metas.append([o.x + d[0], o.y + d[1]])
			if not metas.is_empty() and Game.rest_left(s) >= 3:
				_acercar(s, u, metas, threat)
				Game.act_wait(s, u)
				continue
		# nada que hacer afuera: a la mesa, y a conversar
		if _afuera(s, u):
			_acercar(s, u, _sillas(s), threat)
			Game.act_wait(s, u)
			continue
		var charla := Game.talks_of(s, u, u.x, u.y)
		if not charla.is_empty():
			Game.act_talk(s, u, str(charla[0].id))
			continue
		Game.act_wait(s, u)
	_ordenes(s, salen, true)


static func _aprender(s: Dictionary) -> void:
	for u in s.units:
		if u.team != "player" or not u.alive: continue
		while not Game.skill_options(u).is_empty():
			Game.pick_skill(s, u, Game.skill_options(u)[0])


static func dibujo(s: Dictionary) -> String:
	var occ := Game.occupancy(s)
	var filas := []
	for y in range(s.h):
		var r := "%2d " % y
		for x in range(s.w):
			var u = occ.get(Game.key(x, y))
			var k = Game.crate_at(s, x, y)
			if u == null: r += "#" if k != null else str(s.tiles[y][x])
			elif u.team == "enemy": r += "r" if u.cls == "roedor" else "*"
			else: r += str(u.id).substr(0, 1).to_upper() if not u.has("carga") else "+"       # + es alguien con una caja
		filas.append(r)
	var vidas := []
	for u in s.units:
		if u.team == "enemy": continue
		vidas.append("%s %s" % [u.id, str(u.hp) if Game.on_map(u) else ("fuera" if u.escaped else "†")])
	return "\n".join(filas) + "\n   " + " · ".join(vidas)


static func jugar(semilla: int, legado, ver: bool = false) -> Dictionary:
	var s := nueva(semilla, legado)
	var cap: Dictionary = Data.chapter(CAPITULO)
	while s.result == null and s.turn <= TOPE:
		turno(s)
		if ver: print("— turno %d · quedan %d · cajas %s · abiertas %d\n%s" % [s.turn, Game.rest_left(s), Game.supplies(s), Game.open_doors(s), dibujo(s)])
		if s.result != null: break
		enemigos(s)
		_aprender(s)
	if s.result == "victory":
		if Game.pending_trial(s) and Game.can_punish(s): Game.decidir(s, cap, "juicio", castigo)
		Game.cumplir_juicio(s)
	return s


func medir(n: int, ver: String, legado, rotulo: String) -> void:
	casos_vistos += 1
	if (casos_vistos - 1) % partes != parte: return
	var cuenta := {"victory": 0, "retreat": 0, "defeat": 0, "tiempo": 0}
	var cajas := {"raciones": 0, "botiquin": 0, "celulas": 0, "chapas": 0}
	var abiertas := 0
	var registros := 0
	var bajas := {}
	var caidos := 0
	var herida := 0
	var fin := {"retirado": 0, "tarde": 0, "cayo": 0, "nadie": 0}
	var t0 := Time.get_ticks_msec()
	for i in range(1, n + 1):
		var s := jugar(i * 7919, legado, ver != "" and rotulo.contains(ver) and i == 1)
		var r: String = s.result if s.result != null else "tiempo"
		cuenta[r] += 1
		var hay: Dictionary = Game.supplies(s)
		for k in cajas: cajas[k] += int(hay.get(k, 0))
		abiertas += Game.open_doors(s)
		registros += s.pruebas.size()
		var marca := "nadie"
		for f in ["retirado", "tarde", "cayo"]:
			if s.flags.get(f, false): marca = f
		fin[marca] += 1
		for u in s.units:
			if u.team == "enemy":
				if not u.alive: caidos += 1
				continue
			herida += int(u.maxhp) - (int(u.hp) if u.alive else 0)
			if not u.alive and not u.get("ejecutado", false):
				bajas[u.id] = bajas.get(u.id, 0) + 1
	var fn := float(n)
	print("%s: %d partidas · llegan al cambio de guardia %d%% · derrota %d%% · trabadas %d · bichos caídos %.1f · %.1f s" % [
		rotulo, n, round(100.0 * cuenta.victory / fn), round(100.0 * cuenta.defeat / fn), cuenta.tiempo, caidos / fn, (Time.get_ticks_msec() - t0) / 1000.0])
	print("  cajas en el comedor: raciones %.2f · botiquín %.2f · células %.2f · chapas %.2f · compuertas sin cerrar %.2f" % [
		cajas.raciones / fn, cajas.botiquin / fn, cajas.celulas / fn, cajas.chapas / fn, abiertas / fn])
	print("  registros leídos %.2f · se retira %d%% · no vuelve %d%% · cae %d%%" % [registros / fn, round(100.0 * fin.retirado / fn), round(100.0 * fin.tarde / fn), round(100.0 * fin.cayo / fn)])
	var lista := []
	var total := 0
	for id in SALIDA:
		if bajas.has(id): lista.append("%s %d%%" % [id, round(100.0 * bajas[id] / fn)])
		total += bajas.get(id, 0)
	print("  vida perdida entre todos: %.1f · bajas por partida: %.2f · %s" % [herida / fn, total / fn, " · ".join(lista) if not lista.is_empty() else "ninguna"])


func reglas() -> void:
	mesa()
	compuertas()
	niebla()
	cajas()
	charlas()
	tarjeta()
	juicio()
	salas_perdidas()
	turnos()
	herencia()
	voces()


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var n := 0
	for a in args:
		if a.is_valid_int(): n = int(a)
	var ver := ""                                 # ver=texto: dibuja la primera partida de los casos que lo digan
	for a in args:
		if a.begins_with("ver="): ver = a.substr(4)
		if a.begins_with("parte="):
			parte = int(a.substr(6).get_slice("/", 0))
			partes = maxi(1, int(a.substr(6).get_slice("/", 1)))
	if args.has("avisa"): decide = "avisa"
	reglas()
	print("reglas de la cubierta central: %d comprobaciones, %d fallas" % [pruebas, fallas])
	if n > 0:
		# por la banda y cerrando los cortes, por la banda sin cerrar nada, y derecho por el medio
		var modos := [["cerrando", "banda", true], ["sin cerrar nada", "banda", false], ["por el medio del pasillo", "medio", false]]
		var casos := [
			["nadie sale", []],
			["solo la despensa", ["despensa"]],
			["despensa y pañol, por el mismo costado", ["despensa", "panol"]],
			["despensa y enfermería, uno a cada lado", ["despensa", "enfermeria"]],
			["tres depósitos", ["despensa", "enfermeria", "panol"]],
			["los cuatro depósitos", ["despensa", "panol", "enfermeria", "taller"]],
		]
		for c in casos:
			for m in modos:
				if c[1].is_empty() and m[0] != "cerrando": continue
				plan.assign(c[1])
				ruta = m[1]
				cierra = m[2]
				medir(n, ver, null, "%s, %s" % [c[0], m[0]])
		ruta = "banda"
		cierra = true
		plan.assign(["despensa"])
		medir(n, ver, legado_con(["greta", "noemi"], true), "solo la despensa, sin Greta ni Noemí y con popa perdida")
		plan.assign(["despensa", "enfermeria"])
		medir(n, ver, legado_con([], true, true), "despensa y enfermería, con las dos salas perdidas")
		quiere = 4
		medir(n, ver, null, "despensa y enfermería, y quien lleva la tarjeta va por los cuatro registros")
		quiere = 2
	quit(1 if fallas > 0 else 0)
