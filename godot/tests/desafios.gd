extends SceneTree
# Los logros: los de pasar cada capítulo, los de un solo capítulo que se cuentan jugando y los de
# toda la campaña, qué los consigue y qué no. Los de toda la campaña, con partidas que llegan hasta
# ahí por las reglas de siempre.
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
# Cuatro campañas enteras: a quién se pierde, qué se come y qué contesta el capitán.
const SEPARADOS := {"racion": "ayuno", "casco": {"radio": "confiesa", "carga": "calla", "planeta": "seguir", "antena": "juntos"}, "peso": {"bodega": "orden", "sello": "calla"},
	"relevos": {"duarte": "nico", "amparo": "nico", "lucio": "nico"}, "sueltan": ["carga", "taller", "dormitorio", "comedor"]}
const TODOS_EN_CONTRA := {"racion": "ayuno", "casco": {"radio": "calla", "carga": "calla", "planeta": "despues", "antena": "no"}, "peso": {"bodega": "mentira", "sello": "expone"},
	"relevos": {"duarte": "maidana", "amparo": "nico", "lucio": "maidana"}, "sueltan": ["despensa", "taller", "dormitorio", "comedor"], "mueren": {"peso": ["duarte", "lucio"]}}
const TODOS_CON_EL := {"racion": "media", "casco": {"radio": "confiesa", "carga": "confiesa", "planeta": "mision", "antena": "juntos"}, "peso": {"bodega": "admite", "sello": "calla"},
	"relevos": {"duarte": "maidana", "amparo": "nico", "lucio": "maidana"}, "sueltan": ["carga", "taller", "enfermeria", "despensa"]}
const CALLADO := {"racion": "media", "casco": {"radio": "calla", "carga": "calla", "planeta": "despues", "antena": "juntos"}, "peso": {"bodega": "orden", "sello": "calla"},
	"relevos": {"duarte": "maidana", "amparo": "nico", "lucio": "maidana"}, "sueltan": ["carga", "taller", "enfermeria", "dormitorio"]}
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


# ¿Queda conseguido con lo que dejó esta partida, terminada así?
static func va(id: String, cap: int, s: Dictionary, como: String = "victory") -> bool:
	return Logros.completo(el(id), {str(cap): dejar(s, como)}, IDS)


static func dejar(s: Dictionary, como: String = "victory") -> Dictionary:
	var c: Dictionary = s.duplicate(true)
	c.result = como
	return Game.legado(c)


# Los que se consiguen con esa campaña, sin los de pasar capítulos.
static func los_de(legados: Dictionary) -> Array:
	return Data.LOGROS.filter(func(l): return str(l.steps[0].kind) != "pasar" and Logros.completo(l, legados, IDS)).map(func(l): return str(l.id))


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
	ok(not va("elAprendiz", 1, s), "ganar sin que Nico derribe a nadie no alcanza")
	derribar(s, "nico")
	derribar(s, "nico")
	derribar(s, "maidana", true)
	ok(s.cuentas.remates == {"nico": 2}, "se cuentan los de Nico, y no el que cayó al contraatacar: %s" % [s.cuentas])
	ok(not Logros.cumplido(l, "nave1", s), "hasta ganar no salta")
	var c: Dictionary = s.duplicate(true)
	c.result = "victory"
	ok(Logros.cumplido(l, "nave1", c) and not Logros.cumplido(l, "nave2", c), "al ganar, sí")
	ok(va("elAprendiz", 1, s), "y queda hecho")
	ok(not va("elAprendiz", 1, s, "retreat"), "si se pierde la sala, no")
	Game._kill(c, Game.unit_by_id(c, "nico"), [], "combat")
	ok(not va("elAprendiz", 1, c) and not Logros.cumplido(l, "nave1", c), "ni si Nico cae")
	derribar(s, "maidana")
	c = s.duplicate(true)
	c.result = "victory"
	ok(not va("elAprendiz", 1, s) and not Logros.cumplido(l, "nave1", c), "ni si otro derriba a uno en su turno")


func el_boquete() -> void:
	print("Boquete")
	var l := el("boquete")
	var s: Dictionary = Game.create_game(Data.chapter("chapter_nave1"), 3)
	ok(not va("boquete", 1, s), "ganar antes de que ceda el casco no alcanza")
	for i in 60:
		if s.flags.get("widened", false): break
		s.turn += 1
		Game._widen(s, [])
	ok(int(s.turn) == 20 and int(s.cuentas.boquete) == 1, "el casco cede en el turno 20, y se cuenta: %d" % s.turn)
	ok(not Logros.cumplido(l, "nave1", s), "hay que ganar igual")
	s.result = "victory"
	ok(Logros.cumplido(l, "nave1", s) and va("boquete", 1, s), "y al ganar, salta")
	ok(not va("boquete", 1, s, "retreat"), "retirándose, no")


func bajo_el_arbol() -> void:
	print("Bajo el árbol")
	for n in [0, 3, 4]:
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
		ok(int(s.cuentas.get("arrollados", 0)) == n and Logros.cumplido(el("bajoElArbol"), "cosecha", s) == (n == 4) and va("bajoElArbol", 3, s) == (n == 4), "aplasta a %d: %s" % [n, "salta en el momento" if n == 4 else "no alcanza"])


func tierra_quemada() -> void:
	print("Tierra quemada")
	var l := el("tierraQuemada")
	var s: Dictionary = Cosecha.nueva()
	ok(s.canteros.size() == int(l.steps[0].n), "son todos los canteros: %d" % s.canteros.size())
	for i in s.canteros.size():
		ok(not Logros.cumplido(l, "cosecha", s), "con %d quemados, no" % i)
		var b: Dictionary = s.canteros[i]
		Game._poner_estado(s, b, "infestado")
		var u: Dictionary = s.units.filter(func(x): return x.team == "player" and x.alive)[0]
		var donde = null
		for y in range(b.y0 - 1, b.y1 + 2):
			for x in range(b.x0 - 1, b.x1 + 2):
				if donde == null and Game.walkable(s, x, y) and Game.unit_at(s, x, y) == null and Game.burnable(s, x, y).any(func(o): return is_same(o, b)): donde = [x, y]
		u.x = donde[0]
		u.y = donde[1]
		u.hp = u.maxhp
		Game.act_burn(s, u, b)
	ok(Logros.cumplido(l, "cosecha", s) and va("tierraQuemada", 3, s) and Game.food_of(s) == 0, "con el último, sí, y no queda ni una caja")


func en_la_sala() -> Dictionary:
	var s: Dictionary = Tunel.nueva()
	Tunel.a_la_sala(s)
	return s


func ni_una_columna() -> void:
	print("Ni una columna")
	var l := el("niUnaColumna")
	var s := en_la_sala()
	ok(not Logros.cumplido(l, "tunel", s) and not va("niUnaColumna", 4, s), "mientras siga en pie, no")
	s.mayor["choques"] = 4
	Game._kill(s, Game.unit_by_id(s, "mayor"), [], "combat")
	ok(Logros.cumplido(l, "tunel", s) and va("niUnaColumna", 4, s), "con las columnas enteras, en cuanto cae, las veces que se haya estrellado")
	var c: Dictionary = s.duplicate(true)
	c.cuentas["rotas"] = 1
	ok(not Logros.cumplido(l, "tunel", c) and not va("niUnaColumna", 4, c), "con una rota, no")
	c = s.duplicate(true)
	c["apertura"] = {"estado": "salvada", "quedan": 0}
	ok(not Logros.cumplido(l, "tunel", c) and not va("niUnaColumna", 4, c), "si antes tiró la puerta, tampoco")


# El perforador mayor embiste, de verdad, contra lo que tenga en la fila.
func llevame_a_mi() -> void:
	print("Llévame a mí")
	var l := el("llevameAMi")
	for caso in ["propia", "ajena", "sin"]:
		var s := en_la_sala()
		var clara: Dictionary = Game.unit_by_id(s, "clara")
		var otro: Dictionary = Game.unit_by_id(s, "quiroga")
		var quien: Dictionary = otro if caso == "ajena" else clara
		if caso != "sin":
			clara.acted = false
			clara.x = quien.x + (0 if is_same(quien, clara) else 1)
			clara.y = quien.y
			Game.act_lure(s, clara, quien)
			ok(str(quien.rocio) == "clara" and quien.senuelo, "Clara rocía a %s" % quien.name)
		Game._embiste(s, Game.unit_by_id(s, "mayor"), quien, Game.charge_plan(s, quien), [])
		ok(s.cuentas.get("carnada", {}) == {"propia" if caso == "propia" else "ajena": 1}, "se cuenta como %s: %s" % [caso, s.cuentas])
		ok(not Logros.cumplido(l, "tunel", s), "hasta que caiga, nada")
		s.mayor["choques"] = 1
		Game._kill(s, Game.unit_by_id(s, "mayor"), [], "combat")
		ok(Logros.cumplido(l, "tunel", s) == (caso == "propia") and va("llevameAMi", 4, s) == (caso == "propia"), "y al caer, %s" % ("salta" if caso == "propia" else "no"))
	var s := en_la_sala()
	s.mayor["choques"] = 1
	Game._kill(s, Game.unit_by_id(s, "mayor"), [], "combat")
	ok(not Logros.cumplido(l, "tunel", s), "si cae sin haber embestido a nadie, tampoco")


func licencia() -> void:
	print("Licencia de conducir")
	var l := el("licenciaDeConducir")
	for caso in ["rápido y sin un golpe", "golpes", "lentos"]:      # que se pueda de verdad lo mira revisar_el_camino, en tunel.gd
		var s: Dictionary = Tunel.nueva()
		var sale: bool = caso == "rápido y sin un golpe"
		if not sale: Game._contar(s, caso, 1)
		ok(not Logros.cumplido(l, "tunel", s), "en el túnel todavía no")
		Tunel.a_la_sala(s)
		ok(Logros.cumplido(l, "tunel", s) == sale and va("licenciaDeConducir", 4, s) == sale, "al entrar en la sala, con %s: %s" % [caso, "sí" if sale else "no"])


func pies_de_plomo() -> void:
	print("Pies de plomo y No molestar")
	var l := el("piesDePlomo")
	var s: Dictionary = Helada.nueva()
	var n := el("noMolestar")
	var quietos: Array = Game.statues(s)
	ok(not Logros.cumplido(l, "helada", s) and not Logros.cumplido(n, "helada", s), "hasta subir no salta ninguno de los dos")
	var despierto: Dictionary = s.units.filter(func(u): return u.team == "enemy" and not u.has("hielo"))[0]
	Game._kill(s, despierto, [], "combat")
	s.result = "victory"
	ok(Logros.cumplido(l, "helada", s) and Logros.cumplido(n, "helada", s) and va("noMolestar", 7, s), "matar a uno que ya estaba despierto no molesta a nadie")
	s.result = null
	Game._kill(s, quietos[0], [], "combat")
	ok(va("piesDePlomo", 7, s) and not va("noMolestar", 7, s), "romper a uno mientras duerme no lo despierta, pero no es dejarlo en paz: %s" % [s.cuentas])
	s.result = "victory"
	ok(Logros.cumplido(l, "helada", s) and not Logros.cumplido(n, "helada", s), "y al subir, lo mismo")
	s.result = null
	quietos[1].hielo.n = 1
	quietos[1].hielo.golpes = 99
	Game._irradia(s, [])
	ok(not quietos[1].has("hielo") and int(s.cuentas.despiertos) == 1, "el calor despierta a uno: %s" % [s.cuentas])
	s.result = "victory"
	ok(not va("piesDePlomo", 7, s) and not Logros.cumplido(l, "helada", s) and not va("noMolestar", 7, s), "y ya no")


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
		ok(Logros.cumplido(el("cargaViva"), "peso", s) == bien and va("cargaViva", 8, s) == bien, "%d del enjambre%s: %s" % [caso[0], " y Maidana" if caso[1] else "", "salta" if bien else "no"])


func el_comedor() -> void:
	print("Mudanza y Coartada perfecta")
	var s: Dictionary = Game.create_game(Data.chapter("chapter_nave3"), 3)
	var l := el("mudanza")
	ok(s.cajas.size() == int(l.steps[0].n), "son todas las cajas: %d" % s.cajas.size())
	var libres := []
	for y in s.h: for x in s.w: if Game.in_mess(s, x, y) and Game.walkable(s, x, y): libres.append([x, y])
	for i in s.cajas.size():
		ok(not Logros.cumplido(l, "nave3", s) and not va("mudanza", 5, s), "con %d en el comedor, no" % i)
		s.cajas[i].x = libres[i][0]
		s.cajas[i].y = libres[i][1]
	ok(Logros.cumplido(l, "nave3", s) and va("mudanza", 5, s), "con las ocho, sí, sin esperar al final")
	ok(s.terminals.size() == int(el("coartadaPerfecta").steps[0].n), "y son todos los registros: %d" % s.terminals.size())
	var it: Dictionary = Game.intruder(s)
	for t in s.terminals:
		ok(not va("coartadaPerfecta", 5, s), "con %d leídos, no" % s.pruebas.size())
		Game.act_search(s, it, t)
	ok(va("coartadaPerfecta", 5, s), "con los cuatro, sí")
	var c: Dictionary = s.duplicate(true)
	Game._revocar(c)
	ok(not va("coartadaPerfecta", 5, c), "si el capitán se entera, no")
	c = s.duplicate(true)
	Game._kill(c, Game.intruder(c), [], "combat")
	ok(not va("coartadaPerfecta", 5, c), "y si Ibarra no vuelve, tampoco: con él se pierde lo que leyó")


func el_yoyo() -> void:
	print("Yoyó")
	var l := el("yoyo")
	var s: Dictionary = Game.create_game(Data.chapter("chapter_casco"), 3)
	var nico: Dictionary = Game.unit_by_id(s, "nico")
	var otro: Dictionary = Game.mates_of(s, nico)[0]
	for i in 5:
		ok(not Logros.cumplido(l, "casco", s), "con %d vueltas, no" % i)
		nico["flota"] = true
		otro.acted = false
		ok(is_same(Game.holding(s, otro), nico), "%s lo tiene del cable" % otro.name)
		Game.act_haul(s, otro)
	ok(not nico.get("flota", false) and s.cuentas.vueltas == {"nico": 5} and Logros.cumplido(l, "casco", s) and va("yoyo", 6, s), "a la quinta, salta: %s" % [s.cuentas])
	s.cuentas.vueltas = {"nico": 4, "clara": 4}
	ok(not Logros.cumplido(l, "casco", s), "repartidas entre dos no valen")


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
		elif k == "nave3" and plan.get("juicio", "nada") != "nada":      # lo descubren, y el capitán decide
			Game._revocar(s)
			Game.decidir(s, c, "juicio", plan.juicio)
			Game.cumplir_juicio(s)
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
	ok(not Logros.completo(l, {}, IDS) and not Logros.completo(l, van, IDS), "con tres durmiendo todavía, no")
	var s := abajo(van, ["maidana", "nico"])
	for id in ["duarte", "amparo", "lucio"]:
		ok(not Logros.cumplido(l, "helada", s), "antes de sacar a %s todavía no" % id.capitalize())
		Helada.despertar(s, id, "nico")
	ok(Logros.cumplido(l, "helada", s), "con el último, sí, sin esperar a que termine el capítulo")
	Game._kill(s, Game.unit_by_id(s, "lucio"), [], "combat")
	ok(Logros.cumplido(l, "helada", s), "y si después cae alguno, no importa")
	van["7"] = dejar(s)
	ok(Logros.completo(l, van, IDS), "queda hecho")
	ok(not Logros.completo(l, {"6": van["6"], "7": van["7"]}, IDS), "si la partida empezó por el medio, no cuenta")
	ok(not Logros.cumplido(l, "helada", Helada.nueva()), "ni con el capítulo suelto")

	# uno que muere dormido, y uno que sigue durmiendo
	s = Game.create_game(Data.chapter("chapter_nave2"), 3, van["1"])
	Game.decidir(s, Data.chapter("chapter_nave2"), "capsulas", 2)
	for p in Game.pods(s): if p.wakes.id == "dante": Game._kill(s, p, [], "combat")
	Game._despertar(s, [])
	ok(Logros._como_duerme("dante", dejar(s)) == "murio" and Logros._como_duerme("clara", dejar(s)) == "desperto" and Logros._como_duerme("lucio", dejar(s)) == "duerme", "si se rompe la cápsula de Dante, murió sin despertar")
	van = campania(DORMIDOS)
	s = abajo(van, ["nico", "greta"])
	for id in ["duarte", "amparo", "lucio"]: Helada.despertar(s, id, "nico")
	ok(not Logros.cumplido(l, "helada", s), "con Dante y Robles en sus cunas, tampoco")
	van["7"] = dejar(s)
	ok(not Logros.completo(l, van, IDS), "y si se los deja ahí, no")


func cinco_bajo_cero() -> void:
	print("Cinco bajo cero")
	var l := el("cincoBajoCero")
	var van := campania(DORMIDOS)
	var s := abajo(van, ["nico", "greta"])
	ok(s.cunas.size() == int(l.steps[0].n), "sin Ibarra ni Maidana, abajo hay cinco cunas ocupadas: %s" % [s.cunas.map(func(c): return c.id)])
	for id in ["dante", "robles", "duarte", "amparo"]: Helada.despertar(s, id, "nico")
	ok(not Logros.cumplido(l, "helada", s) and not Logros.completo(l, van.merged({"7": dejar(s)}), IDS), "con cuatro no alcanza")
	Helada.despertar(s, "lucio", "nico")
	ok(Logros.cumplido(l, "helada", s), "con el quinto, sí")
	ok(Logros.cumplido(el("todosArriba"), "helada", s), "y como Clara ya estaba despierta, son los seis")
	ok(Logros.completo(l, van.merged({"7": dejar(s)}), IDS), "queda hecho")

	# el otro camino: Ibarra sigue vivo, pero la sala de relevo se perdió con los dos adentro
	s = Game.create_game(Data.chapter("chapter_nave1"), 3)
	for id in ["greta", "noemi"]: Game._kill(s, Game.unit_by_id(s, id), [], "combat")
	s = Game.create_game(Data.chapter("chapter_nave2"), 3, dejar(s))
	Game.decidir(s, Data.chapter("chapter_nave2"), "capsulas", 1)
	for p in Game.pods(s): Game._kill(s, p, [], "combat")
	Game._check_result(s, [])
	ok(s.result == "retreat", "con una sola cápsula, si se rompe, se pierde la sala")
	s = Game.create_game(Data.chapter("chapter_tunel"), 3, Game.legado(s))
	ok(str(s.rescate.por) == "ibarra" and Game.to_wake(s).is_empty(), "y a los que quedaron adentro no los despierta ni Ibarra")
	s = Game.create_game(Data.chapter("chapter_helada"), 3, dejar(s))
	ok(s.cunas.size() == 5, "así que también se llega con cinco: %s" % [s.cunas.map(func(x): return x.id)])


func los_hermanos() -> void:
	print("Hermanos")
	var l := el("hermanos")
	var van := campania(SEPARADOS)
	ok(van["8"].caidos.is_empty() or van["8"].caidos.all(func(c): return c.get("dormido", false)), "se puede llegar sin ninguna baja")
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
	ok(Logros.completo(l, van, IDS), "y queda hecho")
	van["9"] = Game.legado(c)
	ok(not Logros.completo(l, van, IDS), "el otro no")


func los_dos_extremos() -> void:
	print("Nadie lo sigue y Capitán de nadie")
	var nadie := el("nadieLoSigue")
	var solo := el("capitanDeNadie")
	var van := campania(TODOS_CON_EL)
	var s := en_la_mesa(van, "verdad", "mision")
	ok(not Logros.cumplido(nadie, "motin", s), "si dice la verdad, alguno se va: %s" % [Game.side_ids(s, "planeta")])
	s = en_la_mesa(van, "calla", "mision")
	ok(s.modo == "hablar" and Game.side_ids(s, "planeta") == ["ibarra"] and Logros.cumplido(nadie, "motin", s) and not Logros.cumplido(solo, "motin", s), "si se calla, no lo sigue nadie, y salta: %s" % [Game.side_ids(s, "mision")])
	van["9"] = dejar(s)
	ok(Logros.completo(nadie, van, IDS) and not Logros.completo(solo, van, IDS), "y queda hecho; el otro no")

	van = campania(TODOS_EN_CONTRA)
	for respuesta in ["calla", "verdad"]:
		s = en_la_mesa(van, respuesta, "planeta")
		ok(Logros.cumplido(solo, "motin", s) == (Game.side_ids(s, "mision") == ["quiroga"]), "si %s, con Quiroga quedan %s" % [respuesta, Game.side_ids(s, "mision")])
		if respuesta == "calla":
			ok(Logros.cumplido(solo, "motin", s) and Game.side_ids(s, "planeta").size() == 9, "se van ocho con Ibarra, y salta: %s" % [Game.side_ids(s, "planeta")])
			ok(Logros.completo(solo, van.merged({"9": dejar(s)}), IDS), "y queda hecho")


# Termina la pelea así, se decide qué hacer con quien perdió, y se entra en la bóveda.
static func terminar(s: Dictionary, gana: String, destino: String = "") -> void:
	if s.result == null: Game._termina_el_motin(s, gana, "", [])
	if destino != "": Game.decidir(s, Data.chapter("chapter_motin"), "destino", destino)
	Game.enter_vault(s)


func los_de_toda_la_campania() -> void:
	print("El que las hace las paga y Del calabozo al timón")
	for caso in [["espacio", "planeta", "espacio"], ["espacio", "mision", "espacio"], ["espacio", "mision", "encierra"], ["preso", "planeta", "perdona"], ["preso", "mision", "espacio"], ["nada", "planeta", "espacio"]]:
		var plan: Dictionary = (TODOS_EN_CONTRA if caso[1] == "planeta" else SEPARADOS).duplicate(true)
		plan["juicio"] = caso[0]
		var van := campania(plan)
		ok(str(van["5"].get("juicio", "nada")) == caso[0], "en el 5, a Ibarra: %s" % caso[0])
		var s := en_la_mesa(van, "calla", caso[1])
		if caso[0] == "espacio": ok(s.contra != "ibarra" and not van["8"].tripulacion.has("ibarra"), "a la mesa se levanta %s" % s.contra)
		terminar(s, caso[1], caso[2])
		van["9"] = dejar(s)
		ok(str(van["9"].motin.destino) == caso[2], "en el 9 gana %s, y a %s: %s" % [caso[1], s.contra if caso[1] == "mision" else s.manda, caso[2]])
		ok(Logros.completo(el("elQueLasHace"), van, IDS) == (caso[0] == "espacio" and caso[2] == "espacio"), "«El que las hace las paga»: %s" % Logros.completo(el("elQueLasHace"), van, IDS))
		ok(Logros.completo(el("delCalabozoAlTimon"), van, IDS) == (caso[0] == "preso" and caso[1] == "planeta"), "«Del calabozo al timón»: %s" % Logros.completo(el("delCalabozoAlTimon"), van, IDS))
		van.erase("2")
		ok(not los_de(van).has("elQueLasHace") and not los_de(van).has("delCalabozoAlTimon"), "sin haber pasado por todos los capítulos, no valen")

	print("Boca cerrada")
	var van := campania(CALLADO)
	for caso in [["calla", "nadie", true], ["verdad", "mision", false]]:
		var s := en_la_mesa(van, caso[0], "mision")
		terminar(s, caso[1])
		var nueve := dejar(s)
		ok(Logros.completo(el("bocaCerrada"), van.merged({"9": nueve}), IDS) == caso[2], "%s (%s, gana %s): %s" % [caso[0], s.modo, s.gana, caso[2]])
		if not caso[2]: continue
		for como in [["mision", "timon", "mision", true], ["mision", "timon", "planeta", false], ["planeta", "timon", "planeta", false], ["planeta", "timon", "mision", false]]:
			nueve.motin.merge({"bando": como[0], "modo": como[1], "gana": como[2]}, true)
			ok(Logros.completo(el("bocaCerrada"), van.merged({"9": nueve}), IDS) == como[3], "peleando con %s y si gana %s: %s" % [como[0], como[2], como[3]])
	for otra in [["casco", "radio", "niega"], ["casco", "planeta", "mision"], ["peso", "bodega", "mentira"]]:
		var plan := CALLADO.duplicate(true)
		plan[otra[0]][otra[1]] = otra[2]
		var o := campania(plan)
		var s := en_la_mesa(o, "calla", "mision")
		terminar(s, "mision")
		ok(not Logros.completo(el("bocaCerrada"), o.merged({"9": dejar(s)}), IDS), "si en %s contesta «%s», no" % [otra[1], otra[2]])

	print("Huelga de hambre")
	var plan := CALLADO.duplicate(true)
	var l := el("huelgaDeHambre")
	ok(not Logros.completo(l, van, IDS), "comiendo media ración, no")
	plan.racion = "ayuno"
	van = campania(plan)
	ok(int(van["8"].despensa) >= 12 and Logros.completo(l, van, IDS), "sin servir nunca y con la rama dando de comer, sí: %d cajas" % van["8"].despensa)
	var pocas := van.duplicate(true)
	pocas["8"].despensa = 11
	ok(not Logros.completo(l, pocas, IDS), "con once cajas, no")
	var s7 := van.duplicate(true)
	s7["6"].cuentas["raciones"] = 1
	ok(not Logros.completo(l, s7, IDS), "ni si se sirvió una sola vez")
	s7.erase("8")
	ok(not Logros.completo(l, s7, IDS), "y antes de terminar el 8 no se sabe")

	print("Lista completa y El último grumete")
	l = el("listaCompleta")
	van = campania(TODOS_CON_EL)
	var s := en_la_mesa(van, "calla", "mision")
	ok(Game.aboard(s) == int(l.steps[0].n), "a la mesa llegan los trece, con Vera")
	ok(not Logros.cumplido(l, "motin", s), "hasta la bóveda no salta")
	terminar(s, "nadie")
	ok(Logros.cumplido(l, "motin", s) and Logros.completo(l, van.merged({"9": dejar(s)}), IDS), "al entrar, sí")
	s = en_la_mesa(van, "verdad", "mision")
	Motin.tirar(s, "lucio")
	terminar(s, "mision")
	ok(Logros.cumplido(l, "motin", s), "si alguno cae en la pelea, después se levanta, y también cuenta")
	var doce: Dictionary = van["8"].duplicate(true)
	doce.tripulacion.erase("lucio")
	doce.caidos.append({"id": "lucio", "name": "Lucio"})
	s = en_la_mesa(van.merged({"8": doce}, true), "calla", "mision")
	terminar(s, "nadie")
	ok(not Logros.cumplido(l, "motin", s), "con uno menos, no: %s" % [s.cuentas])
	l = el("ultimoGrumete")
	for quedan in [["nico"], ["nico", "greta"], ["quiroga"], ["nico", "ibarra"]]:
		var leg: Dictionary = van["8"].duplicate(true)
		for id in leg.tripulacion.keys():
			if not quedan.has(id):
				leg.tripulacion.erase(id)
				leg.caidos.append({"id": id, "name": str(id).capitalize()})
		leg.caidos.append({"id": "vera", "name": "Vera"})
		s = en_la_mesa({"8": leg}, "calla", "mision")
		terminar(s, "nadie" if s.manda == "" else "mision")
		ok(Logros.cumplido(l, "motin", s) == (Game.crew(s).size() == 1 and quedan == ["nico"]), "quedan %s: entran %s" % [quedan, s.cuentas.boveda.keys()])


func el_camino() -> void:
	print("Capítulo a capítulo")
	var camino: Array = Logros.del_camino("cimbel")
	ok(camino.map(func(l): return str(l.steps[0].chapter)) == IDS, "hay uno por capítulo, en orden")
	ok(camino.all(func(l): return not l.has("pista") and int(l.dificultad) == 1) and Data.LOGROS.all(func(l): return l.has("pista") or camino.has(l)), "no llevan pista, y todos los demás sí")
	var van := campania(SEPARADOS)
	ok(camino.map(func(l): return Logros.completo(l, van, IDS)) == [true, true, true, true, true, true, true, true, false], "con ocho capítulos pasados, ocho")
	ok(camino.map(func(l): return Logros.completo(l, {"4": van["4"]}, IDS)).count(true) == 1, "y vale también empezando por el medio")
	var s: Dictionary = Game.create_game(Data.chapter("chapter_nave1"), 3)
	ok(Logros.completo(camino[0], {"1": dejar(s, "retreat")}, IDS), "en retirada también se pasa")
	var ya := {}
	for l in camino:
		ok(not Logros.pasada("cimbel", ya), "con %d, la campaña no está pasada" % ya.size())
		ya[str(l.id)] = {}
	ok(Logros.pasada("cimbel", ya) and not Logros.pasada("lastre", ya), "con los nueve, sí")
	# lo que se lee antes de tiempo no cuenta la solución
	var largas: Array = Data.LOGROS.filter(func(l): return l.has("pista") and (str(l.pista).length() > 85 or str(l.pista).contains("«")))
	ok(largas.is_empty(), "las pistas son cortas y no nombran capítulos: %s" % [largas.map(func(l): return l.id)])


# El plano: todos los logros juntos, sin tocarse, y la insignia tanto más grande cuanto más difícil.
func el_plano() -> void:
	print("El plano")
	var ids: Array = Data.PLANO.lugares.keys()
	ids.sort()
	var todos: Array = Data.LOGROS.map(func(l): return str(l.id))
	todos.sort()
	ok(ids == todos, "cada logro tiene su lugar: %d" % ids.size())
	ok(Data.LOGROS.all(func(l): return ResourceLoader.exists("res://art/logros/%s.webp" % l.id) and ResourceLoader.exists("res://art/logros/%s_falta.webp" % l.id)), "y tiene su insignia y su hueco")
	var lados: Array = Data.PLANO.lados
	ok(lados.size() == 4 and lados[0] < lados[1] and lados[1] < lados[2] and lados[2] < lados[3], "cuanto más difícil, más grande: %s" % [lados])
	var mal := []
	var puestos := []
	var vecinos := 0                              # los que tienen más cerca a uno de otra dificultad
	for l in Data.LOGROS:
		var p: Array = Data.PLANO.lugares[l.id]
		puestos.append({"id": str(l.id), "p": Vector2(p[0], p[1]), "r": float(lados[int(l.dificultad) - 1]) / 2.0, "d": int(l.dificultad)})
	for a in puestos:
		var cerca: Dictionary = {}
		for b in puestos:
			if is_same(a, b): continue
			if a.p.distance_to(b.p) < a.r + b.r + 20.0: mal.append([a.id, b.id])
			if cerca.is_empty() or a.p.distance_to(b.p) < a.p.distance_to(cerca.p): cerca = b
		if cerca.d != a.d: vecinos += 1
	ok(mal.is_empty(), "ninguno toca a otro: %s" % [mal])
	ok(vecinos >= puestos.size() / 3, "y van mezclados, no por dificultad: %d al lado de uno distinto" % vecinos)


func _init() -> void:
	el_camino()
	el_aprendiz()
	el_boquete()
	bajo_el_arbol()
	tierra_quemada()
	licencia()
	ni_una_columna()
	llevame_a_mi()
	el_comedor()
	el_yoyo()
	pies_de_plomo()
	carga_viva()
	todos_arriba()
	cinco_bajo_cero()
	los_hermanos()
	los_dos_extremos()
	los_de_toda_la_campania()
	el_plano()
	print("\nlos desafíos: %d comprobaciones, %d fallas" % [cuenta, fallas])
	quit(1 if fallas > 0 else 0)
