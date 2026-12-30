extends SceneTree
# La lealtad al capitán (Cimbel): dónde empieza cada uno, qué la mueve, hasta dónde llega y
# cómo pasa de un capítulo al otro.
#
#   godot --headless --path godot --script res://tests/lealtad.gd

const Game = preload("res://src/core/game.gd")
const Data = preload("res://src/data/data.gd")
const Reglas = preload("res://tests/descanso.gd")
const Detalle = preload("res://src/ui/detalle.gd")

var fallas := 0
var cuenta := 0


func ok(cond: bool, que: String) -> void:
	cuenta += 1
	print("  %s  %s" % ["bien " if cond else "FALLA", que])
	if not cond:
		fallas += 1


func jugar(cap: String, legado = null) -> Dictionary:
	return Game.create_game(Data.chapter("chapter_" + cap), 3, legado)


func de(s: Dictionary, id: String):
	return Game.loyalty(s, Game.unit_by_id(s, id))


func _initialize() -> void:
	bases()
	salas_y_muertos()
	al_frente()
	del_descanso()
	extremos()
	el_historial()
	sin_leer_nada()
	todo_hecho()
	partidas_viejas()
	campanias()
	print("lealtad: %d comprobaciones, %d fallas" % [cuenta, fallas])
	quit(1 if fallas else 0)


func bases() -> void:
	var s := jugar("nave1")
	ok(de(s, "maidana") > de(s, "nico") and de(s, "nico") > de(s, "noemi") and de(s, "noemi") > de(s, "greta"), "Maidana, Nico y Noemí empiezan confiando en el capitán, en ese orden; Greta, en el medio")
	ok(de(s, "greta") == 0 and de(s, "ibarra") == 0, "Greta e Ibarra, sin decidir")
	ok(de(s, "quiroga") == null, "el capitán no tiene medidor")
	for u in s.units:
		if u.team == "enemy":
			ok(Game.loyalty(s, u) == null, "ni el enjambre")
			break
	Game.unit_by_id(s, "quiroga").alive = false
	ok(de(s, "maidana") == null, "y sin capitán no hay a quién serle leal")
	var lastre: Dictionary = Game.create_game(Data.chapter("chapter1"), 3)
	ok(lastre.units.all(func(u): return Game.loyalty(lastre, u) == null), "en Lastre no hay medidor")
	ok(Detalle.palabra_de_lealtad(-5) == "En contra" and Detalle.palabra_de_lealtad(-1) == "Desconfía" and Detalle.palabra_de_lealtad(0) == "Sin decidir" and Detalle.palabra_de_lealtad(2) == "Confía" and Detalle.palabra_de_lealtad(5) == "Leal", "la palabra que lo acompaña")
	ok(Detalle.palabra_de_lealtad(-0.5) == "Sin decidir" and Detalle.palabra_de_lealtad(0.5) == "Sin decidir" and Detalle.palabra_de_lealtad(-3.5) == "Desconfía", "medio punto todavía no inclina a nadie")


func salas_y_muertos() -> void:
	var s := jugar("nave1")
	s.result = "retreat"
	ok(de(s, "maidana") == 2 and de(s, "greta") == -1 and de(s, "ibarra") == -1 and de(s, "noemi") == 0, "una sala perdida: todos pierden uno")
	s.result = "victory"
	ok(de(s, "maidana") == 4 and de(s, "greta") == 1 and de(s, "ibarra") == 0, "una sala defendida sin muertos: todos ganan uno, menos Ibarra")
	Game.unit_by_id(s, "greta").alive = false
	ok(de(s, "maidana") == 3 and de(s, "noemi") == 0, "con un muerto nadie gana, y la médica pierde uno")
	s.result = null
	Game.unit_by_id(s, "greta").alive = true
	Game.unit_by_id(s, "nico").alive = false
	ok(de(s, "noemi") == 0, "se ve en el momento, sin esperar al final del capítulo")
	s.result = "victory"
	var l: Dictionary = Game.legado(s)
	ok(Game.loyalty_by("dante", l.lealtad) == -3 and not l.lealtad.has("nico"), "muerto Nico, Dante deja de confiar aunque todavía duerma; quien murió ya no cuenta: %s" % [l.lealtad])
	var s2 := jugar("nave2", l)
	ok(de(s2, "maidana") == 3 and de(s2, "noemi") == 0, "al capítulo que sigue pasa tal cual")
	ok(Game.legado(s2).lealtad == l.lealtad, "y no se vuelve a contar")


func al_frente() -> void:
	var s := jugar("nave1")
	s.result = "victory"
	var q: Dictionary = Game.unit_by_id(s, "quiroga")
	q["mato"] = 3
	ok(de(s, "maidana") == 4, "tres bajas no alcanzan")
	q["mato"] = 4
	ok(de(s, "maidana") == 5 and de(s, "nico") == 4 and de(s, "greta") == 1, "si nadie peleó más que el capitán, los que pelean a su lado ganan uno más")
	Game.unit_by_id(s, "maidana")["mato"] = 5
	ok(de(s, "nico") == 3, "si otro derribó más, no")
	# la cuenta se lleva sola
	s = jugar("nave1")
	q = Game.unit_by_id(s, "quiroga")
	var e := {}
	for u in s.units:
		if u.team == "enemy":
			e = u
			break
	if not e.is_empty():
		Game._premiar(s, q, [[e, true, true]], [])
		ok(int(q.get("mato", 0)) == 1, "cada enemigo que derriba el capitán se anota")


func del_descanso() -> void:
	var l: Dictionary = Reglas.legado_con([])
	var s := Reglas.nueva(1, l)
	var it: Dictionary = Game.intruder(s)
	var antes: float = Game.loyalty_by("ibarra", Game.loyalties(s))
	Reglas.hasta_el_turno(s, 3)
	Game.see_card(s, Game.card_seen_by(s))
	var g: float = de(s, "greta")
	Game.decidir(s, Data.chapter("chapter_nave3"), "tarjeta", "calla")
	ok(de(s, "greta") == g - 1, "Greta calla: uno menos")
	var cartas: Dictionary = Game.door_by_id(s, "cartas")
	ok(Game.helps_intruder(s, cartas), "la compuerta de las cartas le sirve a quien lleva la tarjeta")
	var ev: Array = Game.act_order(s, cartas)
	ok(de(s, "greta") == g - 1.5 and ev.any(func(x): return x.t == "loyal" and x.id == "greta" and x.n == -0.5), "le abre una compuerta: medio punto menos, y se ve")
	Game.act_order(s, cartas)
	ok(not cartas.open and de(s, "greta") == g - 1.5, "cerrarla no le cuesta nada")
	var comun = null
	for d in Game.console_doors(s):
		if d.sector != "servicio" and not d.open:
			comun = d
			break
	if comun != null:
		s.console.used = 0
		Game.act_order(s, comun)
		ok(de(s, "greta") == g - 1.5, "ni las compuertas de la cubierta")
	s.console.used = 0
	Game.act_order(s, cartas)
	var suyo: Array = Game.loyalty_story(s, "greta")
	ok(suyo[-1].por == "Le abrió una compuerta a Ibarra" and suyo[-1].n == -1 and suyo[-1].veces == 2 and suyo[-2].por.contains("no dijo nada") and suyo[-2].n == -1,
		"su historial dice por qué, con las compuertas juntas en un renglón: %s" % [suyo.slice(-2)])
	Game.move_unit(s, it, 2, 15)
	ev = Game.act_search(s, it, Game.commands_at(s, it).registrar[0])
	ok(de(s, "ibarra") == antes - 1 and ev.any(func(x): return x.t == "loyal" and x.id == "ibarra"), "cada registro que lee le quita uno a Ibarra")
	# el ayuno
	var con_comida: Dictionary = Reglas.por_la_cosecha(Reglas.legado_con([]))
	s = Reglas.nueva(1, con_comida)
	var m: int = de(s, "maidana")
	var c: int = de(s, "clara")
	Game.decidir(s, Data.chapter("chapter_nave3"), "racion", "ayuno")
	ok(de(s, "clara") == c - 1 and de(s, "maidana") == m - 1, "un capítulo sin comer: todos pierden uno")
	# con quién se puede conversar, estén donde estén
	s = Reglas.nueva()
	var q: Dictionary = Game.unit_by_id(s, "quiroga")
	var todos: Array = Game.talk_partners(s, q, q.x, q.y)
	ok(todos.size() >= 4 and todos.all(func(h): return h.falta == ""), "sentados a la mesa, el capitán puede hablar con todos")
	Reglas.poner(s, "nico", 9, 8)
	todos = Game.talk_partners(s, q, q.x, q.y)
	ok(todos.any(func(h): return h.con.id == "nico" and h.falta == "mesa") and not Game.talks_of(s, q, q.x, q.y).any(func(h): return h.con.id == "nico"), "si Nico se levantó, sigue siendo alguien con quien hablar, pero hace falta que vuelva a la mesa")
	Game.unit_by_id(s, "noemi").acted = true
	ok(Game.talk_partners(s, q, q.x, q.y).any(func(h): return h.con.id == "noemi" and h.falta == ""), "y si Noemí ya actuó, se puede igual")
	ok(Game.commands_at(s, q, 9, 9).charla.is_empty() and Game.commands_at(s, q, 9, 9).hablaria.size() == todos.size(), "lejos de la mesa: ninguna conversación, y todas pendientes")


func extremos() -> void:
	var l := {"v": 1, "de": "cosecha", "caidos": [], "tripulacion": {}, "salas": [], "lealtad": {"maidana": 2, "greta": -5, "clara": 40}, "leal": 1, "prestigio": 0}
	var s := jugar("nave1", l)
	s.result = "victory"
	ok(de(s, "maidana") == 5 and de(s, "greta") == -4, "nadie pasa de cinco: %s %s" % [de(s, "maidana"), de(s, "greta")])
	ok(int(Game.legado(s).lealtad.maidana) == 2 and int(Game.legado(s).lealtad.clara) == 5, "y lo que sobra no se guarda para después")


# La suma de lo anotado es siempre lo que se movió.
func cuadra(s: Dictionary) -> bool:
	var c: Dictionary = Game.loyalties(s)
	for u in s.units:
		if u.team != "player" or u.has("cosa") or Game.loyalty_by(str(u.id), c) == null: continue
		var suma := 0.0
		for h in Game.loyalty_story(s, str(u.id)):
			suma += float(h.n)
			if str(h.por) == "": return false
		if suma != float(c.get(u.id, 0)): return false
	return true


func el_historial() -> void:
	var s := jugar("nave1")
	ok(Game.loyalty_story(s, "greta").is_empty(), "al empezar no hay nada que contar")
	Game._kill(s, Game.unit_by_id(s, "nico"), [], "")
	s.result = "retreat"
	var de_noemi: Array = Game.loyalty_story(s, "noemi")
	ok(de_noemi.map(func(h): return [h.por, h.n]) == [["Murió Nico", -1], ["Se perdió la sala", -1]] and de_noemi[0].cap == "nave1", "cada cosa con su motivo y su capítulo: %s" % [de_noemi])
	ok(cuadra(s), "y la suma da lo que dice el medidor")
	var l: Dictionary = Game.legado(s)
	ok(l.porques.dante.map(func(h): return h.por) == ["No le perdona la muerte de Nico"] and not l.porques.has("nico"), "Dante, dormido, también tiene el suyo; quien murió, no")
	var s2 := jugar("nave2", Data.ints(JSON.parse_string(JSON.stringify(l))))
	s2.result = "victory"
	ok(Game.loyalty_story(s2, "noemi").size() == 3 and Game.loyalty_story(s2, "noemi")[-1].cap == "nave2" and cuadra(s2), "pasa al capítulo que sigue, guardado y todo: %s" % [Game.loyalty_story(s2, "noemi")])
	# en el tope no se anota lo que no movió nada, y lo que baja después baja de verdad
	s = jugar("nave1", {"v": 1, "de": "", "caidos": [], "tripulacion": {}, "salas": [], "lealtad": {"maidana": 2}, "leal": 1, "prestigio": 0})
	ok(Game.loyalty_story(s, "maidana").map(func(h): return [h.cap, h.n]) == [["", 2]], "una campaña de antes del historial: un renglón con lo que ya se había movido")
	var ev := []
	Game._sumar_lealtad(s, {"maidana": 1}, "algo bueno", ev)
	ok(ev.is_empty() and Game.loyalty_story(s, "maidana").size() == 1, "en cinco ya no sube, ni se anota")
	Game._sumar_lealtad(s, {"maidana": -1}, "algo malo", ev)
	ok(de(s, "maidana") == 4 and ev.size() == 1 and ev[0].n == -1 and cuadra(s), "y lo que baja, baja")
	# a mitad de un capítulo, guardada antes del historial
	s = jugar("nave1")
	s["lealtad"] = {"greta": -2}
	ok(de(s, "greta") == -2 and Game.loyalty_story(s, "greta").size() == 1, "una partida a medias de antes: vale lo que ya tenía")
	Game._sumar_lealtad(s, {"greta": -0.5}, "otra cosa")
	ok(de(s, "greta") == -2.5 and Game.loyalty_story(s, "greta").size() == 2 and cuadra(s), "y desde ahí se anota")


# Quien se llevó la tarjeta y vuelve a la mesa sin haber leído nada.
func sin_leer_nada() -> void:
	for leidos in [0, 1]:
		var s := Reglas.nueva(1, Reglas.legado_con([]))
		var it: Dictionary = Game.intruder(s)
		Reglas.hasta_el_turno(s, 3)
		var antes: float = de(s, "ibarra")
		if leidos == 1:
			Game.move_unit(s, it, 2, 15)
			Game.act_search(s, it, Game.commands_at(s, it).registrar[0])
			it.acted = false
		var ev: Array = Game.act_escape(s, it)
		if leidos == 0:
			ok(de(s, "ibarra") == minf(5.0, antes + 4) and ev[0].t == "loyal" and ev[-1].t == "escape", "vuelve sin leer nada: cuatro puntos más: %s -> %s" % [antes, de(s, "ibarra")])
			ok(Game.loyalty_story(s, "ibarra")[-1].por.contains("sin leer ningún registro"), "y queda en su historial")
		else:
			ok(de(s, "ibarra") == antes - 1 and not ev.any(func(x): return x.t == "loyal"), "si leyó algo, no")


# El turno franco, sin nada más que hacer: termina antes.
func casi_todo(sin: String = "") -> Dictionary:
	var s := Reglas.nueva(1, Reglas.legado_con([]))
	Reglas.hasta_el_turno(s, 3)
	Reglas.sin_enjambre(s)
	if sin != "ibarra":
		var it: Dictionary = Game.intruder(s)
		it.escaped = true
	if sin != "charla":
		for m in s.mesa: m.hecha = true
	for d in s.doors:
		if d.sector == "cubierta" and d.open and not d.stuck: Game._mover_compuerta(s, d, "greta", [])
	var piso := []                            # el piso libre del comedor
	for y in s.h:
		for x in s.w:
			if Game.tile_at(s, x, y) == "h" and Game.unit_at(s, x, y) == null: piso.append([x, y])
	for i in s.cajas.size():
		s.cajas[i].x = piso[i][0]
		s.cajas[i].y = piso[i][1]
	s["libre"] = piso[-1]
	return s


func todo_hecho() -> void:
	var s := casi_todo()
	ok(Game.rest_done(s) and s.result == null, "con todo guardado, cerrado y dicho, no queda nada por hacer")
	Game.unit_by_id(s, "nico")["carga"] = s.cajas[0].id
	s.cajas[0].por = "nico"
	Reglas.poner(s, "nico", s.libre[0], s.libre[1])
	ok(not Game.rest_done(s), "una caja en brazos todavía no está guardada")
	var ev: Array = Game.act_drop(s, Game.unit_by_id(s, "nico"))
	ok(s.result == "victory" and s.reason == "descanso" and s.flags.temprano and ev[-1].t == "result", "al dejar la última, el capítulo termina en el momento, en el turno %d" % s.turn)
	ok(not s.flags.get("tarde", false) and not s.flags.get("descubierto", false), "y nadie echa en falta a Ibarra")
	s = casi_todo("ibarra")
	ok(not Game.rest_done(s), "con Ibarra todavía en el pasillo, no")
	Game.act_escape(s, Game.intruder(s))
	ok(s.result == "victory" and s.flags.temprano, "si lo que faltaba era que volviera, termina cuando vuelve")
	s = casi_todo("charla")
	ok(not Game.rest_done(s), "con conversaciones pendientes, no")
	for m in s.mesa: m.hecha = m.id != "capitan_nico"
	Game.act_talk(s, Game.unit_by_id(s, "quiroga"), "capitan_nico")
	ok(s.result == "victory", "termina con la última conversación")
	s = casi_todo("charla")
	for m in s.mesa: m.hecha = m.id != "capitan_nico"
	Game.unit_by_id(s, "nico").alive = false
	ok(Game.rest_done(s), "la que ya no se puede tener no cuenta")
	s = casi_todo()
	var d = s.doors.filter(func(x): return x.sector == "cubierta" and not x.stuck)[0]
	Game._mover_compuerta(s, d, "greta", [])
	ok(not Game.rest_done(s), "con una compuerta abierta, no")
	s.console.used = 0
	Game.act_order(s, d)
	ok(s.result == "victory", "termina al cerrar la última, también desde la consola")
	s = casi_todo()
	Reglas.bicho(s, "cortador", s.libre[0], s.libre[1])
	ok(not Game.rest_done(s), "con enjambre adentro del comedor, primero hay que sacarlo")
	s = Reglas.nueva(1, Reglas.legado_con([]))
	for m in s.mesa: m.hecha = true
	ok(not Game.rest_done(s), "antes de que Ibarra aparezca no termina")


func partidas_viejas() -> void:
	# una campaña empezada antes del medidor: se rehace con lo que el legado sí contaba
	var l := {"v": 1, "de": "cosecha", "salas": ["nave2"], "prestigio": -1, "lealtad": {"nico": -1},
		"caidos": [{"id": "dante", "name": "Dante", "capsula": true}, {"id": "robles", "name": "Robles", "dormido": true}],
		"tripulacion": {"quiroga": {}, "nico": {}, "maidana": {}, "noemi": {}, "greta": {}, "ibarra": {}}}
	Game._rehacer_lealtad(l)
	ok(int(l.leal) == 1 and Game.loyalty_by("nico", l.lealtad) <= -3, "Nico sigue sin perdonar: %s" % [l.lealtad])
	ok(Game.loyalty_by("maidana", l.lealtad) == 3 and Game.loyalty_by("noemi", l.lealtad) == 0, "una sala perdida, una muerte y una sala limpia: %s" % [l.lealtad])
	var otra: Dictionary = l.duplicate(true)
	Game._rehacer_lealtad(otra)
	ok(otra == l, "se rehace una sola vez")


# Un capitán que hizo todo bien conserva a casi todos aunque Ibarra haya leído todo; uno que
# perdió salas y gente, no.
func campanias() -> void:
	var bien := cuentas(true)
	print("    bien: %s" % [bien])
	ok(bien.values().filter(func(v): return v > 0).size() >= bien.size() - 2, "un capitán que no perdió nada tiene a la mayoría de su lado")
	var mal := cuentas(false)
	print("    mal: %s" % [mal])
	ok(mal.values().filter(func(v): return v < 0).size() >= mal.size() - 2, "uno que perdió las salas y a dos de los suyos, no")


func cuentas(bien: bool) -> Dictionary:
	var l = null
	for cap in ["nave1", "nave2", "cosecha", "tunel", "nave3"]:
		var s := jugar(cap, l)
		Reglas.sin_enjambre(s)
		if cap == "nave2":
			Game._despertar(s, [])
		if not bien and cap == "nave1":
			Game.unit_by_id(s, "greta").alive = false
		if not bien and cap == "tunel":
			Game.unit_by_id(s, "dante").alive = false
		if bien and cap != "nave3":
			Game.unit_by_id(s, "quiroga")["mato"] = 4
		if cap == "nave3" and bien:
			Game._sumar_lealtad(s, {"greta": -2.5, "ibarra": -4}, "lo de la tarjeta")      # Greta calló y abrió tres; Ibarra leyó todo
		s.result = "victory" if bien or not cap in ["nave1", "nave2"] else "retreat"
		ok(cuadra(s), "%s: el historial suma lo que dice el medidor" % cap)
		l = Game.legado(s)
	var out := {}
	for id in l.tripulacion:
		var v = Game.loyalty_by(str(id), l.lealtad)
		if v != null:
			out[id] = v
	return out
