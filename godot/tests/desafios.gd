extends SceneTree
# Los logros de un solo capítulo que se cuentan jugando («El aprendiz», «Bajo el árbol», «Ni una
# columna», «Pies de plomo» y «Carga viva»), los de despertar gente («Todos arriba» y «Cinco bajo
# cero») y los que se deciden en la mesa del 9 («Hermanos», «Capitán de nadie» y «Nadie lo sigue»):
# qué los consigue, qué no, y lo que dice el pizarrón. Los de toda la campaña, con partidas que llegan
# hasta ahí por las reglas de siempre.
#
#   godot --headless --path godot --script res://tests/desafios.gd
#
# Los demás logros están en logros.gd y en oficio.gd.

const Game = preload("res://src/core/game.gd")
const Data = preload("res://src/data/data.gd")
const Logros = preload("res://src/core/logros.gd")
const Cosecha = preload("res://tests/cosecha.gd")
const Tunel = preload("res://tests/tunel.gd")
const Helada = preload("res://tests/helada.gd")
const Peso = preload("res://tests/peso.gd")
const Motin = preload("res://tests/motin.gd")

const IDS := ["nave1", "nave2", "cosecha", "tunel", "nave3", "casco", "helada", "peso", "motin"]
# Tres campañas enteras: a quién se pierde, qué se come y qué contesta el capitán.
const SEPARADOS := {"racion": "ayuno", "casco": {"radio": "confiesa", "carga": "calla", "planeta": "seguir", "antena": "juntos"}, "peso": {"bodega": "orden", "sello": "calla"},
	"relevos": {"duarte": "nico", "amparo": "nico", "lucio": "nico"}, "sueltan": ["carga", "taller", "dormitorio", "comedor"]}
const TODOS_EN_CONTRA := {"racion": "ayuno", "casco": {"radio": "calla", "carga": "calla", "planeta": "despues", "antena": "no"}, "peso": {"bodega": "mentira", "sello": "expone"},
	"relevos": {"duarte": "maidana", "amparo": "nico", "lucio": "maidana"}, "sueltan": ["despensa", "taller", "dormitorio", "comedor"], "mueren": {"peso": ["duarte", "lucio"]}}
const TODOS_CON_EL := {"racion": "media", "casco": {"radio": "confiesa", "carga": "confiesa", "planeta": "mision", "antena": "juntos"}, "peso": {"bodega": "admite", "sello": "calla"},
	"relevos": {"duarte": "maidana", "amparo": "nico", "lucio": "maidana"}, "sueltan": ["carga", "taller", "enfermeria", "despensa"]}
# Y dos que llegan hasta la cubierta helada: con el protocolo de siempre, y con lo que hace falta para que
# ahí duerman cinco (en popa caen los dos que van por refuerzos, y se despierta una sola cápsula).
const PROTOCOLO := {"racion": "media", "capsulas": 2, "rescate": true, "hasta": 6}
const DORMIDOS := {"racion": "media", "capsulas": 1, "rescate": true, "hasta": 6, "mueren": {"nave1": ["ibarra", "maidana"]}}

var fallas := 0
var cuenta := 0


func ok(cond: bool, que: String) -> void:
	cuenta += 1
	print("  %s  %s" % ["bien " if cond else "FALLA", que])
	if not cond: fallas += 1


static func el(id: String) -> Dictionary:
	return Data.LOGROS.filter(func(l): return str(l.id) == id)[0]


# Cómo va el logro con lo que dejó esta partida, terminada así.
static func va(id: String, cap: int, s: Dictionary, como: String = "victory") -> Dictionary:
	var c: Dictionary = s.duplicate(true)
	c.result = como
	return Logros.estado(el(id), {str(cap): Game.legado(c)}, IDS)


static func bicho(s: Dictionary, x: int, y: int) -> Dictionary:
	Game._nace(s, "cortador", [x, y], [], {})
	return s.units[-1]


# id derriba a uno, en su turno o contraatacando.
static func derribar(s: Dictionary, id: String, contra: bool = false) -> void:
	var u: Dictionary = Game.unit_by_id(s, id)
	var p = Game._libre_cerca(s, u.x, u.y)
	var e := bicho(s, p[0], p[1])
	var antes: String = s.phase
	s.phase = "enemy" if contra else "player"
	for i in 60:
		if not e.alive: break
		e.hp = 1
		e.stun = 0
		u.hp = u.maxhp
		u.acted = false
		e.acted = false
		Game.act_attack(s, e if contra else u, u if contra else e)
	s.phase = antes


func el_aprendiz() -> void:
	print("El aprendiz")
	var l := el("elAprendiz")
	var s: Dictionary = Game.create_game(Data.chapter("chapter_nave1"), 3)
	ok(va("elAprendiz", 1, s).pasos == ["perdido"] and va("elAprendiz", 1, s).va.contains("Nico no derribó a nadie"), "ganar sin que Nico derribe a nadie no alcanza")
	derribar(s, "nico")
	derribar(s, "nico")
	derribar(s, "maidana", true)
	ok(s.cuentas.remates == {"nico": 2}, "se cuentan los de Nico, y no el que cayó al contraatacar: %s" % [s.cuentas])
	ok(not Logros.cumplido(l, "nave1", s), "hasta ganar no salta")
	var c: Dictionary = s.duplicate(true)
	c.result = "victory"
	ok(Logros.cumplido(l, "nave1", c) and not Logros.cumplido(l, "nave2", c), "al ganar, sí")
	ok(va("elAprendiz", 1, s).pasos == ["hecho"], "y queda hecho")
	ok(va("elAprendiz", 1, s, "retreat").va.contains("la sala se perdió"), "si se pierde la sala, no")
	c = s.duplicate(true)
	Game._kill(c, Game.unit_by_id(c, "nico"), [], "combat")
	ok(va("elAprendiz", 1, c).va.contains("Nico no salió vivo"), "ni si Nico cae")
	derribar(s, "maidana")
	ok(va("elAprendiz", 1, s).pasos == ["perdido"] and va("elAprendiz", 1, s).va.contains("los demás derribaron a 1"), "ni si otro derriba a uno en su turno: %s" % va("elAprendiz", 1, s).va)


func bajo_el_arbol() -> void:
	print("Bajo el árbol")
	for n in [3, 4]:
		var s: Dictionary = Cosecha.nueva()
		for u in s.units: if u.team == "enemy": u.alive = false
		Game._sale_el_coloso(s, [])
		var paso: Array = Game._casillas(s.coloso.copa) + Game._casillas(s.coloso.tronco)
		var van := 0
		for p in paso:
			if van < n and Game.walkable(s, p[0], p[1]) and Game.unit_at(s, p[0], p[1]) == null:
				bicho(s, p[0], p[1])
				van += 1
		Game._cruza_el_coloso(s, [])
		ok(int(s.cuentas.arrollados) == n and Logros.cumplido(el("bajoElArbol"), "cosecha", s) == (n == 4), "aplasta a %d: %s" % [n, "salta en el momento" if n == 4 else "no alcanza"])
		ok(va("bajoElArbol", 3, s).pasos == ["hecho" if n == 4 else "perdido"] and (n == 4 or va("bajoElArbol", 3, s).va.contains("aplastó a 3")), "y así queda: %s" % [va("bajoElArbol", 3, s)])
	var s: Dictionary = Cosecha.nueva()
	ok(va("bajoElArbol", 3, s).va.contains("no aplastó a ninguno"), "si no aplastó a nadie, lo dice")


func ni_una_columna() -> void:
	print("Ni una columna")
	var l := el("niUnaColumna")
	var s: Dictionary = Tunel.nueva()
	Tunel.a_la_sala(s)
	ok(not Logros.cumplido(l, "tunel", s) and va("niUnaColumna", 4, s).va.contains("no cayó"), "mientras siga en pie, no")
	s.mayor["choques"] = 4
	Game._kill(s, Game.unit_by_id(s, "mayor"), [], "combat")
	ok(Logros.cumplido(l, "tunel", s) and va("niUnaColumna", 4, s).pasos == ["hecho"], "con las columnas enteras, en cuanto cae, las veces que se haya estrellado")
	var c: Dictionary = s.duplicate(true)
	c.columnas[0]["rota"] = true
	ok(not Logros.cumplido(l, "tunel", c) and va("niUnaColumna", 4, c).va.contains("rompió una columna"), "con una rota, no: %s" % va("niUnaColumna", 4, c).va)
	c = s.duplicate(true)
	c["apertura"] = {"estado": "salvada", "quedan": 0}
	ok(not Logros.cumplido(l, "tunel", c) and va("niUnaColumna", 4, c).pasos == ["perdido"], "si antes tiró la puerta, tampoco")


func pies_de_plomo() -> void:
	print("Pies de plomo")
	var l := el("piesDePlomo")
	var s: Dictionary = Helada.nueva()
	var quietos: Array = Game.statues(s)
	Game._kill(s, quietos[0], [], "combat")
	ok(va("piesDePlomo", 7, s).pasos == ["hecho"], "romper a uno mientras duerme no lo despierta")
	ok(not Logros.cumplido(l, "helada", s), "hasta salir del depósito no salta")
	s.result = "victory"
	ok(Logros.cumplido(l, "helada", s), "y al salir, sí")
	s.result = null
	quietos[1].hielo.n = 1
	quietos[1].hielo.golpes = 99
	Game._irradia(s, [])
	ok(not quietos[1].has("hielo") and int(s.cuentas.despiertos) == 1, "el calor despierta a uno: %s" % [s.cuentas])
	var e := va("piesDePlomo", 7, s)
	ok(e.pasos == ["perdido"] and e.va.contains("se despertó uno"), "y ya no: %s" % e.va)


func carga_viva() -> void:
	print("Carga viva")
	for caso in [[3, false], [4, false], [5, true]]:
		var s: Dictionary = Peso.calma(Peso.nueva())
		var m: Dictionary = Game.module_by_id(s, "taller")
		Peso.soltar(s, "taller")
		Peso.poner(s, "dante", 26, 8)
		Peso.poner(s, "nico", 26, 9)
		for i in 2: Peso.pasar(s)
		var van := 0
		for y in range(m.y0, m.y1 + 1):
			for x in range(m.x0, m.x1 + 1):
				if van < caso[0] and Game.walkable(s, x, y) and Game.unit_at(s, x, y) == null:
					bicho(s, x, y).stun = 9
					van += 1
				elif van == caso[0] and caso[1] and Game.walkable(s, x, y) and Game.unit_at(s, x, y) == null:
					Peso.poner(s, "maidana", x, y)
					van += 1
		var ev: Array = Peso.pasar(s)
		var se_fue = Peso.evento(ev, "module_gone")
		ok(se_fue != null and se_fue.victims.size() == van, "la sala se va con %d adentro" % van)
		var bien: bool = caso[0] == 4
		ok(Logros.cumplido(el("cargaViva"), "peso", s) == bien and (va("cargaViva", 8, s).pasos == ["hecho"]) == bien, "%d del enjambre%s: %s" % [caso[0], " y Maidana" if caso[1] else "", "salta" if bien else va("cargaViva", 8, s).va])


# ---------- los de la mesa ----------

# Una campaña entera, de legado en legado: lo que dejó cada capítulo.
static func campania(plan: Dictionary) -> Dictionary:
	var out := {}
	var l = null
	for i in int(plan.get("hasta", 8)):
		var k: String = IDS[i]
		var c := Data.chapter("chapter_" + k)
		var s: Dictionary = Game.create_game(c, 3, l)
		if s.has("despensa"): Game.decidir(s, c, "racion", plan.racion if Game.rations(s).has(plan.racion) else "ayuno")
		if k == "nave2":
			Game.decidir(s, c, "capsulas", int(plan.get("capsulas", 3)))
			for u in s.units: if u.team == "enemy": u.alive = false
			Game._despertar(s, [])
		elif k == "tunel" and plan.get("rescate", false):        # llegan los refuerzos, con quien hayan despertado
			Game.decidir(s, c, "carro", Game.default_riders(s))
			Tunel.a_la_sala(s)
		elif k == "helada":
			for id in ["duarte", "amparo", "lucio"]:
				Game.set_down(s, [plan.relevos[id], "robles"])
				Helada.despertar(s, id, plan.relevos[id])
		for clave in s.get("respuestas", {}):
			if plan.get(k, {}).has(clave) and (clave != "sello" or s.sello != null): Game.decidir(s, c, clave, plan[k][clave])
		if k == "peso":
			for m in s.modulos: if plan.sueltan.has(m.id): Game._perder_la_sala(s, m, [])
		for id in plan.get("mueren", {}).get(k, []): Game._kill(s, Game.unit_by_id(s, id), [], "combat")
		s.result = "victory"
		l = Game.legado(s)
		if k == "cosecha": l["despensa"] = 10
		out[str(i + 1)] = l
	return out


static func en_la_mesa(legados: Dictionary, respuesta: String, bando: String) -> Dictionary:
	var c := Data.chapter("chapter_motin")
	var s: Dictionary = Game.create_game(c, 3, legados["8"])
	Game.decidir(s, c, "racion", "ayuno")
	Game.decidir(s, c, "respuesta", respuesta)
	Game.decidir(s, c, "bando", bando)
	Game.break_table(s)
	return s


# El capítulo de la cubierta helada, con lo que dejó el sexto.
static func abajo(legados: Dictionary, bajan: Array) -> Dictionary:
	var s: Dictionary = Game.create_game(Data.chapter("chapter_helada"), 3, legados["6"])
	Game.set_down(s, bajan)
	return s


func todos_arriba() -> void:
	print("Todos arriba")
	var l := el("todosArriba")
	var van := campania(PROTOCOLO)
	var e: Dictionary = Logros.estado(l, {}, IDS)
	ok(e.pasos == ["falta"] and e.va == "", "sin partida, falta")
	e = Logros.estado(l, {"1": van["1"]}, IDS)
	ok(e.pasos == ["falta"] and e.va == "En la partida en curso todavía duermen Clara, Dante, Robles, Duarte, Amparo y Lucio.", "después del 1 duermen los seis: %s" % e.va)
	e = Logros.estado(l, {"1": van["1"], "2": van["2"]}, IDS)
	ok(e.pasos == ["falta"] and e.va.ends_with("duermen Robles, Duarte, Amparo y Lucio."), "con el protocolo despiertan Clara y Dante: %s" % e.va)
	e = Logros.estado(l, van, IDS)
	ok(e.pasos == ["falta"] and e.va.ends_with("duermen Duarte, Amparo y Lucio."), "a Robles lo despierta Ibarra en el 4: %s" % e.va)
	var s := abajo(van, ["maidana", "nico"])
	for id in ["duarte", "amparo", "lucio"]:
		ok(not Logros.cumplido(l, "helada", s), "antes de sacar a %s todavía no" % id.capitalize())
		Helada.despertar(s, id, "nico")
	ok(Logros.cumplido(l, "helada", s), "con el último, sí, sin esperar a que termine el capítulo")
	Game._kill(s, Game.unit_by_id(s, "lucio"), [], "combat")
	ok(Logros.cumplido(l, "helada", s), "y si después cae alguno, no importa")
	s.result = "victory"
	van["7"] = Game.legado(s)
	ok(Logros.estado(l, van, IDS).pasos == ["hecho"], "queda hecho: %s" % [Logros.estado(l, van, IDS)])
	e = Logros.estado(l, {"6": van["6"], "7": van["7"]}, IDS)
	ok(e.pasos == ["falta"] and e.va.contains("no pasó por todos los capítulos"), "si la partida empezó por el medio, no cuenta: %s" % e.va)
	ok(not Logros.cumplido(l, "helada", Helada.nueva()), "ni con el capítulo suelto")

	# uno que muere dormido, y uno que sigue durmiendo
	s = Game.create_game(Data.chapter("chapter_nave2"), 3, van["1"])
	Game.decidir(s, Data.chapter("chapter_nave2"), "capsulas", 2)
	for p in Game.pods(s): if p.wakes.id == "dante": Game._kill(s, p, [], "combat")
	Game._despertar(s, [])
	s.result = "victory"
	e = Logros.estado(l, {"1": van["1"], "2": Game.legado(s)}, IDS)
	ok(e.pasos == ["perdido"] and e.va == "En la partida en curso, Dante murió sin despertar.", "si se rompe la cápsula de Dante, ya no: %s" % e.va)
	van = campania(DORMIDOS)
	s = abajo(van, ["nico", "greta"])
	for id in ["duarte", "amparo", "lucio"]: Helada.despertar(s, id, "nico")
	ok(not Logros.cumplido(l, "helada", s), "con Dante y Robles en sus cunas, tampoco")
	s.result = "victory"
	van["7"] = Game.legado(s)
	e = Logros.estado(l, van, IDS)
	ok(e.pasos == ["perdido"] and e.va == "En la partida en curso, Dante y Robles quedaron durmiendo en la cubierta de carga.", "y si se los deja ahí, se pierde: %s" % e.va)


func cinco_bajo_cero() -> void:
	print("Cinco bajo cero")
	var l := el("cincoBajoCero")
	var van := campania(PROTOCOLO)
	var e: Dictionary = Logros.estado(l, {"1": van["1"]}, IDS)
	ok(e.pasos == ["falta"], "después del 1 todavía se puede: %s" % e.va)
	e = Logros.estado(l, {"1": van["1"], "2": van["2"]}, IDS)
	ok(e.pasos == ["perdido"] and e.va == "En la partida en curso ya solo duermen Robles, Duarte, Amparo y Lucio.", "con el protocolo, Dante ya despertó: %s" % e.va)
	van = campania(DORMIDOS)
	e = Logros.estado(l, van, IDS)
	ok(e.pasos == ["falta"] and e.va == "En la partida en curso todavía duermen Dante, Robles, Duarte, Amparo y Lucio.", "sin Ibarra ni Maidana no los despertó nadie: %s" % e.va)
	var s := abajo(van, ["nico", "greta"])
	ok(s.cunas.size() == int(l.steps[0].n), "y abajo hay cinco cunas ocupadas: %s" % [s.cunas.map(func(c): return c.id)])
	for id in ["dante", "robles", "duarte", "amparo"]: Helada.despertar(s, id, "nico")
	ok(not Logros.cumplido(l, "helada", s), "con cuatro no alcanza")
	var c: Dictionary = s.duplicate(true)
	c.result = "victory"
	e = Logros.estado(l, van.merged({"7": Game.legado(c)}), IDS)
	ok(e.pasos == ["perdido"] and e.va == "En la partida en curso despertaron ahí 4 de 5. Se puede volver a jugar ese capítulo desde el título.", "y lo dice: %s" % e.va)
	Helada.despertar(s, "lucio", "nico")
	ok(Logros.cumplido(l, "helada", s), "con el quinto, sí")
	ok(Logros.cumplido(el("todosArriba"), "helada", s), "y como Clara ya estaba despierta, son los seis")
	s.result = "victory"
	ok(Logros.estado(l, van.merged({"7": Game.legado(s)}), IDS).pasos == ["hecho"], "queda hecho")

	# el otro camino: Ibarra sigue vivo, pero la sala de relevo se perdió con los dos adentro
	van = {}
	s = Game.create_game(Data.chapter("chapter_nave1"), 3)
	for id in ["greta", "noemi"]: Game._kill(s, Game.unit_by_id(s, id), [], "combat")
	s.result = "victory"
	s = Game.create_game(Data.chapter("chapter_nave2"), 3, Game.legado(s))
	Game.decidir(s, Data.chapter("chapter_nave2"), "capsulas", 1)
	for p in Game.pods(s): Game._kill(s, p, [], "combat")
	Game._check_result(s, [])
	ok(s.result == "retreat", "con una sola cápsula, si se rompe, se pierde la sala")
	s = Game.create_game(Data.chapter("chapter_tunel"), 3, Game.legado(s))
	ok(str(s.rescate.por) == "ibarra" and Game.to_wake(s).is_empty(), "y a los que quedaron adentro no los despierta ni Ibarra")
	s.result = "victory"
	s = Game.create_game(Data.chapter("chapter_helada"), 3, Game.legado(s))
	ok(s.cunas.size() == 5, "así que también se llega con cinco: %s" % [s.cunas.map(func(x): return x.id)])


func los_hermanos() -> void:
	print("Hermanos")
	var l := el("hermanos")
	var van := campania(SEPARADOS)
	ok(van["8"].caidos.is_empty() or van["8"].caidos.all(func(c): return c.get("dormido", false)), "se puede llegar sin ninguna baja")
	var e: Dictionary = Logros.estado(l, van, IDS)
	ok(e.pasos == ["falta"] and e.va == "En la partida en curso, Nico confía en el capitán y Dante desconfía del capitán.", "antes de la mesa, el pizarrón dice cómo vienen: %s" % e.va)
	var s := en_la_mesa(van, "verdad", "mision")
	ok(Motin.lado(s, "nico") == Motin.lado(s, "dante"), "si el capitán dice la verdad, van juntos")
	s = en_la_mesa(van, "calla", "mision")
	ok(Motin.lado(s, "nico") == "mision" and Motin.lado(s, "dante") == "planeta", "si se calla, cada uno va por su lado")
	ok(not Logros.cumplido(l, "motin", s), "con la pelea empezada todavía no")
	var c: Dictionary = s.duplicate(true)
	Motin.tirar(c, "dante")
	Game._termina_el_motin(c, "mision", "", [])
	ok(c.cayeron.has("dante") and not Logros.cumplido(l, "motin", c), "si Dante cae, no")
	Game._termina_el_motin(s, "mision", "", [])
	ok(Logros.cumplido(l, "motin", s), "con los dos en pie al final, sí")
	van["9"] = Game.legado(s)
	ok(Logros.estado(l, van, IDS).pasos == ["hecho"], "y queda hecho")
	van["9"] = Game.legado(c)
	e = Logros.estado(l, van, IDS)
	ok(e.pasos == ["perdido"] and e.va.contains("cayó Dante"), "el otro no: %s" % e.va)
	s = Game.create_game(Data.chapter("chapter_nave1"), 3)
	Game._kill(s, Game.unit_by_id(s, "nico"), [], "combat")
	ok(va("hermanos", 1, s).pasos == ["perdido"], "si Nico muere en el camino, ya no se puede")
	s = Game.create_game(Data.chapter("chapter_nave1"), 3)
	ok(va("hermanos", 1, s).pasos == ["falta"] and va("hermanos", 1, s).va.contains("Dante todavía duerme"), "mientras Dante duerme, falta: %s" % va("hermanos", 1, s).va)


func los_dos_extremos() -> void:
	print("Nadie lo sigue y Capitán de nadie")
	var nadie := el("nadieLoSigue")
	var solo := el("capitanDeNadie")
	var van := campania(TODOS_CON_EL)
	var e: Dictionary = Logros.estado(nadie, van, IDS)
	ok(e.pasos == ["falta"] and e.va.contains("0 desconfían"), "con todos de su lado: %s" % e.va)
	var s := en_la_mesa(van, "verdad", "mision")
	ok(not Logros.cumplido(nadie, "motin", s), "si dice la verdad, alguno se va: %s" % [Game.side_ids(s, "planeta")])
	s = en_la_mesa(van, "calla", "mision")
	ok(s.modo == "hablar" and Game.side_ids(s, "planeta") == ["ibarra"] and Logros.cumplido(nadie, "motin", s) and not Logros.cumplido(solo, "motin", s), "si se calla, no lo sigue nadie, y salta: %s" % [Game.side_ids(s, "mision")])
	s.result = "victory"
	van["9"] = Game.legado(s)
	ok(Logros.estado(nadie, van, IDS).pasos == ["hecho"] and Logros.estado(solo, van, IDS).va.contains("con Quiroga fueron 10 y con Ibarra, 0"), "y queda hecho; el otro dice por qué no: %s" % Logros.estado(solo, van, IDS).va)
	var pocos: Dictionary = van["8"].duplicate(true)
	for id in ["maidana", "greta", "noemi"]:
		pocos.tripulacion.erase(id)
		pocos.caidos.append({"id": id, "name": id.capitalize()})
	ok(Logros.estado(nadie, {"8": pocos}, IDS).pasos == ["perdido"], "con tres bajas ya no llegan a ocho")

	van = campania(TODOS_EN_CONTRA)
	e = Logros.estado(solo, van, IDS)
	ok(e.pasos == ["falta"] and e.va.contains("2 confían") and e.va.contains("5 desconfían"), "con casi todos en contra, y una ración más por quitarles: %s" % e.va)
	for respuesta in ["calla", "verdad"]:
		s = en_la_mesa(van, respuesta, "planeta")
		ok(Logros.cumplido(solo, "motin", s) == (Game.side_ids(s, "mision") == ["quiroga"]), "si %s, con Quiroga quedan %s" % [respuesta, Game.side_ids(s, "mision")])
		if respuesta == "calla":
			ok(Logros.cumplido(solo, "motin", s) and Game.side_ids(s, "planeta").size() == 9, "se van ocho con Ibarra, y salta: %s" % [Game.side_ids(s, "planeta")])
			s.result = "victory"
			van["9"] = Game.legado(s)
			ok(Logros.estado(solo, van, IDS).pasos == ["hecho"], "y queda hecho")
			van.erase("9")
	s = Game.create_game(Data.chapter("chapter_nave1"), 3)
	Game._kill(s, Game.unit_by_id(s, "ibarra"), [], "combat")
	ok(va("nadieLoSigue", 1, s).pasos == ["perdido"] and va("capitanDeNadie", 1, s).pasos == ["perdido"], "sin Ibarra no hay a quién seguir")


# Las pizarras: cada logro cuelga en una sola, entero y sin tocar a otro ni al nombre ni a la repisa.
func el_pizarron() -> void:
	print("Las pizarras")
	var ids := []
	for p in Data.PIZARRAS: ids.append_array(p.logros.keys())
	ids.sort()
	var todos: Array = Data.LOGROS.map(func(l): return str(l.id))
	todos.sort()
	ok(ids == todos, "cada logro está en una pizarra: %d" % ids.size())
	ok(Data.LOGROS.all(func(l): return ResourceLoader.exists("res://art/logros/%s.webp" % l.id) and ResourceLoader.exists("res://art/logros/%s_falta.webp" % l.id)), "y tiene su insignia y su hueco")
	for p in Data.PIZARRAS:
		for forma in ["ancho", "parado"]:
			var m := Vector2(160, 100) if forma == "ancho" else Vector2(100, 140)
			var mal := []
			var puestos := []
			for id in p.logros:
				var r: float = Data.LADOS[int(el(id).dificultad) - 1] / 2.0 * 0.96
				var c := Vector2(p.logros[id][forma][0], p.logros[id][forma][1])
				if not Rect2(Vector2(6, 6), m - Vector2(12, 12)).encloses(Rect2(c - Vector2.ONE * r, Vector2.ONE * r * 2)): mal.append(id)
				for o in puestos: if o[0].distance_to(c) < o[1] + r + 1.0: mal.append(id)
				puestos.append([c, r])
			ok(mal.is_empty(), "%s (%s): %d sin tocarse %s" % [p.name, forma, puestos.size(), mal])


func _init() -> void:
	el_aprendiz()
	bajo_el_arbol()
	ni_una_columna()
	pies_de_plomo()
	carga_viva()
	todos_arriba()
	cinco_bajo_cero()
	los_hermanos()
	los_dos_extremos()
	el_pizarron()
	print("\nlos desafíos: %d comprobaciones, %d fallas" % [cuenta, fallas])
	quit(1 if fallas > 0 else 0)
