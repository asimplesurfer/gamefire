extends SceneTree
# Prueba del capítulo en que un gigante muerde la popa (Peso muerto): las seis salas y sus palancas, la
# cuenta, la boca que avanza, los fardos, lo que sube descongelado, quién cortó el sello y cómo
# termina.
#
#   $GODOT --headless --path godot --script res://tests/peso.gd
#   $GODOT --headless --path godot --script res://tests/peso.gd -- medir 10          juega 10 partidas de cada caso
#   ... -- medir 10 ver=0          muestra, además, cómo va la primera del caso 0
#   ... -- medir 10 parte=0/2      solo esa parte de los casos (para repartirlos)

const Game = preload("res://src/core/game.gd")
const AI = preload("res://src/core/ai.gd")
const Data = preload("res://src/data/data.gd")
const Elenco = preload("res://src/core/elenco.gd")
const Helada = preload("res://tests/helada.gd")
const Tunel = preload("res://tests/tunel.gd")
const CAPITULO := "chapter_peso"
const TOPE := 40
const CAMPANIA := ["nave1", "nave2", "cosecha", "tunel", "nave3", "casco", "helada", "peso"]

var pruebas := 0
var fallas := 0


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


static func u_de(s: Dictionary, id: String) -> Dictionary:
	return Game.unit_by_id(s, id)


static func nuestros(s: Dictionary) -> Array:
	return Helada.nuestros(s)


static func enjambre(s: Dictionary) -> Array:
	return Helada.enjambre(s)


static func poner(s: Dictionary, id: String, x: int, y: int) -> Dictionary:
	return Helada.poner(s, id, x, y)


static func evento(ev: Array, t: String) -> Variant:
	return Helada.evento(ev, t)


# Sin enjambre, ni de entrada ni después.
static func calma(s: Dictionary) -> Dictionary:
	Helada.sin_enjambre(s)
	s.tandas = []
	s.descongelan.quedan = []
	return s


# Termina el turno de la tripulación, y el del enjambre sin que nadie se mueva.
static func pasar(s: Dictionary) -> Array:
	return Tunel.pasar(s)


# El legado de una cubierta helada ya jugada.
static func legado_con(cambios: Dictionary = {}) -> Dictionary:
	var c := Data.chapter("chapter_helada")
	var s: Dictionary = Game.create_game(c, 3, cambios.get("antes", Helada.legado_con({"mueren": cambios.get("mueren", [])})))
	Game.decidir(s, c, "racion", "media")
	var con: String = Helada.nombres(s)[0]
	for id in ["duarte", "amparo", "lucio"]:
		if s.cunas.any(func(x): return x.id == id): Helada.despertar(s, id, con)
	if not cambios.get("hielo", false): Helada.sin_enjambre(s)
	s.result = "victory"
	return Game.legado(s)


# Baja las dos palancas de una sala con quienes se le diga.
static func soltar(s: Dictionary, id: String, afuera: String = "nico", adentro: String = "dante") -> Array:
	var m: Dictionary = Game.module_by_id(s, id)
	var ev := []
	for par in [[afuera, "afuera"], [adentro, "adentro"]]:
		var p: Dictionary = m[par[1]]
		var arriba: bool = m.puerta[0][1] > m.y1
		var dy: int = 1 if arriba else -1
		var u := poner(s, par[0], p.x, p.y + dy)
		ev.append_array(Game.act_latch(s, u, m, par[1]))
		u.acted = false
	return ev


# ---------- las pruebas ----------

func el_mapa() -> void:
	print("el mapa")
	var s := nueva()
	ok(s.modulos.size() == 6, "seis salas")
	ok(nuestros(s).size() == 12, "están los doce: %s" % [Helada.nombres(s)])
	for u in s.units: ok(Game.walkable(s, u.x, u.y), "%s pisa donde se puede (%d, %d)" % [u.id, u.x, u.y])
	ok(s.units.all(func(u): return s.units.all(func(o): return is_same(o, u) or o.x != u.x or o.y != u.y)), "nadie comparte casilla")
	for k in s.cajas: ok(Game.tile_at(s, k.x, k.y) == "â", "%s está en el piso de una sala" % k.id)
	for m in s.modulos:
		ok(m.puerta.all(func(p): return Game.tile_at(s, p[0], p[1]) == "è"), "%s tiene su puerta" % m.id)
		for cual in ["afuera", "adentro"]: ok(Game.tile_at(s, m[cual].x, m[cual].y) == "ì", "%s tiene su palanca de %s" % [m.id, cual])
		# de la palanca del fondo al pasillo se llega en dos turnos, también el más lento
		var arriba: bool = m.puerta[0][1] > m.y1
		var campo := Game.distance_field(s, [[m.adentro.x, m.adentro.y + (1 if arriba else -1)]])
		ok(m.puerta.any(func(p): return int(campo.get(Game.key(p[0], p[1]), 99)) <= 8), "%s: se sale a tiempo (%s)" % [m.id, m.puerta.map(func(p): return campo.get(Game.key(p[0], p[1]))) ])
	ok(Game.module_at(s, 8, 3).id == "carga" and Game.module_at(s, 20, 8) == null, "de qué sala es cada casilla")
	# ninguna casilla es de dos salas
	var ya := {}
	for m in s.modulos:
		for p in Game.module_tiles(m):
			ok(not ya.has(Game.key(p[0], p[1])), "la casilla %s es de una sola sala" % [p])
			ya[Game.key(p[0], p[1])] = true
	ok(Game.bite_in(s) == 3 and Game.bite_to(s) == 4, "la boca avanza en tres turnos, cuatro columnas")


func las_palancas() -> void:
	print("las palancas")
	var s := calma(nueva())
	var m: Dictionary = Game.module_by_id(s, "despensa")
	var greta := poner(s, "greta", 18, 10)
	var c := Game.commands_at(s, greta)
	ok(c.palancas.size() == 1 and c.palancas[0].cual == "afuera" and not c.palancas[0].espera, "la de afuera, desde el pasillo")
	ok(Game.commands_at(s, greta, 18, 12).palancas.is_empty(), "y no desde adentro de la sala")
	var ev := Game.act_latch(s, greta, m, "afuera")
	ok(evento(ev, "latch") != null and not evento(ev, "latch").listo and s.acople == null, "con una sola no pasa nada")
	ok(greta.acted and s.tiles[11][18] == "î", "quien la baja ya actuó, y la palanca queda abajo")
	ok(Game.levers_near(s, 18, 10).is_empty(), "bajada, ya no se ofrece")
	var nico := poner(s, "nico", 22, 16)
	ev = Game.act_latch(s, nico, m, "adentro")
	ok(evento(ev, "latch").listo and s.acople != null and Game.count_in(s) == 3, "con las dos empieza la cuenta")
	pasar(s)
	ok(Game.count_in(s) == 2 and m.estado == "unida", "quedan dos turnos para salir")
	pasar(s)
	ok(Game.count_in(s) == 1 and Game.doomed_by(s, 22, 16) == "sala", "y el último")
	ok(Game.about_to_lose(s).any(func(x): return x.u.id == "nico" and x.por == "sala"), "el juego avisa quién se iría con la sala")
	# mientras dura, otra sala no puede quedar con las dos palancas abajo
	var taller: Dictionary = Game.module_by_id(s, "taller")
	var dante := poner(s, "dante", 10, 10)
	ok(not Game.commands_at(s, dante).palancas[0].espera, "la primera de otra sala se puede bajar antes")
	Game.act_latch(s, dante, taller, "afuera")
	var clara := poner(s, "clara", 14, 16)
	ok(Game.commands_at(s, clara).palancas[0].espera, "la segunda espera a que se vaya la que se está soltando")
	ok(Game.act_latch(s, clara, taller, "adentro").is_empty() and not taller.adentro.baja, "y no baja")
	poner(s, "nico", 19, 11)                                 # en el umbral
	ev = pasar(s)
	var ido = evento(ev, "module_gone")
	ok(ido != null and ido.id == "despensa" and m.estado == "suelta" and s.acople == null, "la sala se va")
	ok(ido != null and ido.victims.is_empty() and nico.alive, "quien estaba en el umbral se salva")
	ok(evento(ev, "step_out") != null and Game.tile_at(s, nico.x, nico.y) == "à", "y queda en el pasillo")
	ok(Game.tile_at(s, 19, 11) == "û" and Game.tile_at(s, 20, 14) == " ", "queda la puerta sellada, y detrás nada")
	ok(Game.tile_at(s, 16, 14) == "ù" and Game.tile_at(s, 14, 14) == "â", "la sala de al lado sigue entera")
	ok(not Game.commands_at(s, clara).palancas[0].espera, "y ahora sí se puede con la otra")


func quien_se_queda() -> void:
	print("quien se queda adentro")
	var s := calma(nueva())
	soltar(s, "enfermeria", "nico", "noemi")
	var bicho: Dictionary = Helada.bicho(s, "roedor", 17, 4)
	pasar(s)
	pasar(s)
	s.turn = 4                                               # lejos de un avance
	var ev := pasar(s)
	var n := u_de(s, "noemi")
	ok(not n.alive and n.get("vacio", false) and n.como == "modulo", "se va con la sala")
	ok(not bicho.alive, "y lo del enjambre, también")
	ok(evento(ev, "module_gone").victims.size() == 2 and s.result == null, "se anotan los dos")
	# el gancho de Duarte la saca a último momento
	s = calma(nueva())
	soltar(s, "enfermeria", "nico", "noemi")
	poner(s, "noemi", 16, 4)
	pasar(s)
	pasar(s)
	var d := poner(s, "duarte", 16, 7)
	ok(Game.commands_at(s, d).traer.any(func(o): return o.id == "noemi"), "Duarte le llega con el gancho")
	Game.act_fetch(s, d, u_de(s, "noemi"))
	ok(u_de(s, "noemi").y == 6, "y la deja en el umbral: %d" % u_de(s, "noemi").y)
	s.turn = 4
	pasar(s)
	ok(u_de(s, "noemi").alive, "se salva")
	# y una carga de Amparo la empuja afuera
	s = calma(nueva())
	soltar(s, "enfermeria", "nico", "noemi")
	poner(s, "noemi", 16, 4)
	pasar(s)
	pasar(s)
	var a := poner(s, "amparo", 16, 2)
	u_de(s, "noemi").hp = 20
	Game.act_charge(s, a, 16, 3)
	ok(u_de(s, "noemi").alive and u_de(s, "noemi").y == 6, "la carga la empuja hasta el umbral: %d" % u_de(s, "noemi").y)


func la_boca() -> void:
	print("la boca")
	var s := calma(nueva())
	pasar(s)
	pasar(s)
	ok(Game.bite_in(s) == 1 and Game.doomed_by(s, 2, 8) == "boca" and Game.doomed_by(s, 4, 8) == "", "avisa qué se va a tragar")
	var nico := poner(s, "nico", 3, 8)
	var bicho: Dictionary = Helada.bicho(s, "cortador", 1, 8)
	var ev := pasar(s)
	ok(evento(ev, "bite") != null and s.boca.f == 4 and Game.tile_at(s, 3, 8) == "ö", "avanza cuatro columnas")
	ok(not nico.alive and not nico.get("vacio", false) and not bicho.alive, "se traga a quien alcance")
	ok(Game.modules_in(s, "mordida").is_empty() and Game.tile_at(s, 4, 8) == "à", "todavía no llega a ninguna sala")
	for i in 3: ev = pasar(s)
	ok(s.boca.f == 8 and Game.modules_in(s, "mordida").map(func(m): return m.id) == ["carga"], "la segunda vez muerde la cubierta de carga")
	ok(Game.levers_near(s, 10, 1).is_empty(), "que ya no se puede soltar")
	ok(Game.tile_at(s, 8, 6) == "è" and Game.tile_at(s, 10, 3) == "â", "lo que queda de ella todavía se pisa")
	for i in 3: pasar(s)
	ok(Game.modules_in(s, "mordida").size() == 2 and s.result == null, "con dos mordidas todavía se puede")
	for i in 3: ev = pasar(s)
	ok(s.result == "defeat" and s.reason == "peso", "con tres, ya no alcanza el peso que queda: %s" % s.reason)
	# la que se estaba soltando deja de contar si la muerden
	s = calma(nueva())
	for i in 4: pasar(s)
	soltar(s, "carga")
	ok(Game.count_in(s) == 3, "empieza en el turno 5")
	poner(s, "dante", 20, 8)
	poner(s, "nico", 20, 9)
	pasar(s)
	pasar(s)
	ok(s.acople == null and Game.module_by_id(s, "carga").estado == "mordida", "la boca llega antes, y se pierde")
	# empujar al enjambre adentro
	s = calma(nueva())
	for i in 3: pasar(s)
	var b: Dictionary = Helada.bicho(s, "cortador", 5, 8)
	var am := poner(s, "amparo", 9, 8)
	ev = Game.act_charge(s, am, 6, 8)
	ok(not b.alive, "una carga puede mandar a un bicho adentro de la boca")
	# con poca gente, da más tiempo
	s = nueva(1, legado_con({"mueren": ["nico", "greta", "noemi", "maidana", "ibarra", "quiroga", "clara"]}))
	ok(s.flags.get("pocos", false) and s.tandas[0].size() == 3, "con poca gente, menos enjambre: %s" % [Helada.nombres(s)])
	while nuestros(s).size() > 4: nuestros(s)[-1].alive = false


func los_fardos() -> void:
	print("los fardos")
	var s := calma(nueva())
	var greta := poner(s, "greta", 11, 15)
	var c := Game.commands_at(s, greta)
	ok(c.cargar != null and c.cargar.tipo == "repuestos", "se puede levantar")
	Game.act_carry(s, greta, c.cargar)
	poner(s, "greta", 18, 10)
	greta.acted = false
	c = Game.commands_at(s, greta)
	ok(c.palancas.is_empty() and c.attack.is_empty() and c.soltar, "con las manos ocupadas no se baja una palanca")
	soltar(s, "taller")
	poner(s, "dante", 20, 8)
	pasar(s)
	pasar(s)
	s.turn = 4
	pasar(s)
	ok(Game.bundles_of(s, "repuestos") == 1 and int(s.perdidos.repuestos) == 1, "uno se salvó en brazos, y el otro se fue con la sala")
	# la despensa: cada fardo es la mitad de la comida
	s = calma(nueva())
	s.despensa = 3
	soltar(s, "despensa")
	poner(s, "dante", 20, 8)
	pasar(s)
	pasar(s)
	s.turn = 4
	pasar(s)
	ok(Game.food_kept(s) == 0, "sin sacar nada, no queda comida")
	s.perdidos.comida = 1
	ok(Game.food_kept(s) == 1, "con un fardo a salvo, la mitad: %d" % Game.food_kept(s))
	# el dormitorio y el comedor pesan en la lealtad
	s = calma(nueva())
	var antes: float = Game.loyalty(s, u_de(s, "maidana"))
	soltar(s, "dormitorio")
	poner(s, "dante", 20, 8)
	pasar(s)
	pasar(s)
	s.turn = 4
	pasar(s)
	ok(is_equal_approx(Game.loyalty(s, u_de(s, "maidana")), antes - 1.0), "el dormitorio con todo adentro: un punto menos")
	s = calma(nueva())
	soltar(s, "comedor")
	poner(s, "dante", 20, 8)
	pasar(s)
	pasar(s)
	s.turn = 4
	pasar(s)
	ok(is_equal_approx(Game.loyalty(s, u_de(s, "maidana")), antes - 2.0), "el comedor: dos")


func los_descongelados() -> void:
	print("lo que se descongela")
	var s := nueva(1, legado_con({"hielo": true}))
	ok(s.descongelan.quedan.size() == 12, "lo que quedó congelado, con un tope: %d" % s.descongelan.quedan.size())
	Helada.sin_enjambre(s)
	s.tandas = []
	pasar(s)
	pasar(s)
	var ev := pasar(s)
	var suben: Array = ev.filter(func(e): return e.t == "spawn" and e.get("sube", false))
	ok(evento(ev, "thawed") != null and suben.size() == 3, "sube de a tres: %d" % suben.size())
	ok(suben.all(func(e): return Game.module_at(s, e.x, e.y).id == "carga"), "por la cubierta de carga")
	Game.module_by_id(s, "carga").estado = "suelta"
	ok(pasar(s).filter(func(e): return e.t == "spawn").is_empty(), "sin ella no sube nadie más")
	s = nueva(1, legado_con())
	ok(s.descongelan.quedan.is_empty(), "si se limpió todo, no viene nadie")


func el_sello() -> void:
	print("el sello")
	var l := legado_con()
	l.lealtad = {"greta": -3, "clara": -2, "ibarra": -5, "duarte": -5}
	var s := calma(nueva(1, l))
	var q = Game.seal_cutter(s)
	ok(q.id == "greta" and q.como == "desconfia", "quien más desconfía, sin contar a Ibarra ni a los recién llegados: %s" % [q])
	l = legado_con({"mueren": ["robles"]})
	l.lealtad = {}
	for id in l.tripulacion: l.lealtad[id] = 3
	s = calma(nueva(1, l))
	q = Game.seal_cutter(s)
	ok(q.id == "robles" and q.como == "muerto", "si nadie desconfía, alguien que ya murió: %s" % [q])
	l = legado_con()
	for id in l.tripulacion: l.lealtad[id] = 3
	s = calma(nueva(1, l))
	q = Game.seal_cutter(s)
	ok(q != null and q.como == "apenas", "y si no murió nadie, quien menos le crea: %s" % [q])
	# se encuentra en el dormitorio
	l = legado_con()
	l.lealtad = {"greta": -3}
	s = calma(nueva(1, l))
	var nico := poner(s, "nico", 24, 1)
	var ev := Game.act_carry(s, nico, Game.crate_at(s, 24, 1))
	ok(evento(ev, "tool") != null and s.sello.id == "greta" and s.sello.halla == "nico", "aparece al vaciar el dormitorio")
	ok(evento(Game.act_carry(s, poner(s, "dante", 25, 3), Game.crate_at(s, 25, 3)), "tool") == null, "una sola vez")
	var antes: float = Game.loyalty(s, u_de(s, "greta"))
	var otro: float = Game.loyalty(s, u_de(s, "maidana"))
	Game.decidir(s, Data.chapter(CAPITULO), "sello", "calla")
	ok(Game.loyalty(s, u_de(s, "greta")) == antes + 2, "si el capitán calla, lo agradece")
	ok(Game.loyalty(s, u_de(s, "maidana")) == otro, "y los demás no se enteran")
	s.result = "victory"
	var out := Game.legado(s)
	ok(out.sello.id == "greta" and out.sello.dicho == "calla", "pasa al capítulo que sigue: %s" % [out.sello])
	# y si nadie entra al dormitorio, no se sabe
	s = calma(nueva(1, l))
	s.result = "victory"
	ok(not Game.legado(s).has("sello"), "sin la herramienta no se sabe quién fue")


func como_termina() -> void:
	print("cómo termina")
	var s := calma(nueva())
	var ev := []
	for id in ["carga", "taller", "enfermeria", "despensa"]:
		soltar(s, id)
		poner(s, "dante", 26, 8)
		poner(s, "nico", 26, 9)
		for i in 3: ev = pasar(s)
	ok(s.result == "victory" and s.reason == "libres", "con cuatro salas sueltas la nave zafa: %s %s, turno %d" % [s.result, s.reason, s.turn])
	var out := Game.legado(s)
	ok(out.salas_sueltas.size() == 4 and out.salas_mordidas.is_empty(), "el legado dice cuáles: %s" % [out.salas_sueltas])
	ok(out.fardos == {"repuestos": 0, "botiquin": 0, "comida": 0, "recuerdos": 2}, "y qué se salvó: %s" % [out.fardos])
	ok(int(out.despensa) == 0 and not out.has("heladas"), "sin comida")
	ok(out.has("bandos") and out.tripulacion.size() == 12, "y quiénes siguen")
	s = calma(nueva())
	for u in nuestros(s): Game._kill(s, u, [], "combat")
	ok(s.result == "defeat" and s.reason == "todos", "sin nadie, se pierde")
	# quien estaba preso sale, y después vuelve a su encierro
	var l := legado_con()
	l["presos"] = [{"id": "ibarra", "name": "Ibarra", "datos": l.tripulacion.ibarra}]
	l.tripulacion.erase("ibarra")
	s = calma(nueva(1, l))
	ok(u_de(s, "ibarra").get("preso", false), "el preso sale con los demás")
	s.result = "victory"
	out = Game.legado(s)
	ok(out.presos.size() == 1 and not out.tripulacion.has("ibarra"), "y vuelve al calabozo")


func lo_que_dice_el_capitan() -> void:
	print("lo que dice de la bodega")
	for v in ["orden", "mentira", "admite"]:
		var s := calma(nueva())
		ok(str(s.contra) == "ibarra", "pregunta Ibarra")
		var antes := {}
		for u in nuestros(s): antes[u.id] = Game.loyalty(s, u)
		Game.decidir(s, Data.chapter(CAPITULO), "bodega", v)
		ok(not s.cambio.is_empty(), "%s mueve la lealtad: %s" % [v, s.cambio])
		s.result = "victory"
		ok(Game.legado(s).dichos.bodega == v, "y se recuerda")


func los_elencos() -> void:
	print("los elencos")
	var datos := CAMPANIA.map(func(c): return Data.chapter("chapter_" + c))
	var l := legado_con()
	var s := nueva(1, Elenco.para(l, 7, datos))
	ok(nuestros(s).size() == 12, "entra tal cual")
	s = nueva(1, Elenco.para(Helada.legado_con(), 7, datos))
	ok(nuestros(s).size() == 12, "desde el casco, se suman los del relevo: %s" % [Helada.nombres(s)])
	s = calma(nueva(1, l))
	s.result = "victory"
	s["sello"] = {"id": "greta", "name": "Greta", "como": "desconfia"}
	var atras := Elenco.para(Game.legado(s), 6, datos)
	ok(not atras.has("fardos") and not atras.has("sello") and not atras.has("salas_sueltas"), "al volver atrás se olvida lo de la nave cortada")
	# una partida guardada es la misma
	s = nueva(1, l)
	soltar(s, "taller")
	var d: Dictionary = Data.ints(JSON.parse_string(JSON.stringify(s)))
	pasar(s)
	pasar(d)
	ok(JSON.stringify(s) == JSON.stringify(d), "guardada y cargada sigue igual")


# ---------- un jugador automático ----------

# Suelta las salas en el orden que se le pida: uno va a la palanca de afuera, otro a la de adentro, y
# los demás pelean sin alejarse. Nadie termina el turno donde se vaya a perder.
static func _malas(s: Dictionary) -> Dictionary:
	var out := {}
	for y in s.h: for x in s.w: if Game.doomed_by(s, x, y) != "": out[Game.key(x, y)] = true
	return out


static func _la_que_sigue(s: Dictionary, orden: Array) -> Variant:
	for id in orden:
		var m: Dictionary = Game.module_by_id(s, id)
		if m.estado == "unida" and not (s.acople != null and s.acople.id == id): return m
	return null


static func _puesto(m: Dictionary, cual: String) -> Array:
	var arriba: bool = m.puerta[0][1] > m.y1
	return [m[cual].x, m[cual].y + (1 if arriba else -1)]


static func turno(s: Dictionary, orden: Array) -> void:
	Helada._aprender(s)
	var malas := _malas(s)
	var m = _la_que_sigue(s, orden)
	var van := {}
	if m != null:
		for cual in ["adentro", "afuera"]:
			if m[cual].baja: continue
			var campo := Game.distance_field(s, [_puesto(m, cual)])
			var mejor = null
			for u in nuestros(s):
				if van.has(u.id) or u.acted or u.hp * 3 < u.maxhp: continue
				var d: float = float(campo.get(Game.key(u.x, u.y), 99)) / maxi(1, int(u.mov))
				if u.cls in ["medica", "artillero"]: d += 1.0
				if mejor == null or d < mejor.d: mejor = {"d": d, "u": u}
			if mejor != null: van[mejor.u.id] = cual
	# primero los que corren peligro o tienen una tarea
	var lista := nuestros(s)
	Game.stable_sort(lista, func(a, b): return (0 if malas.has(Game.key(a.x, a.y)) else (1 if not van.has(a.id) else 2)) - (0 if malas.has(Game.key(b.x, b.y)) else (1 if not van.has(b.id) else 2)))
	for u in lista:
		if u.acted or not Game.on_map(u) or s.result != null: continue
		var threat := AI.build_threat(s)
		if van.has(u.id):
			var p := _puesto(m, van[u.id])
			var hecho := false
			for n in Helada._paradas(s, u):
				if n.x != p[0] or n.y != p[1]: continue
				Game.move_unit(s, u, n.x, n.y)
				if Game.act_latch(s, u, m, van[u.id]).is_empty():
					if not Tunel._pegar(s, u, threat, malas): Game.act_wait(s, u)
				hecho = true
				break
			if hecho: continue
			if Tunel._acercar(s, u, [p], threat, 0.15, malas) < 99:
				var aqui := Game.commands_at(s, u)
				if not aqui.attack.is_empty(): Game.act_attack(s, u, aqui.attack[0])
				else: Game.act_wait(s, u)
				continue
		if u.hp * 2 < u.maxhp:
			var c := Game.commands_at(s, u)
			if c.adre.any(func(x): return x.id == u.id):
				Game.act_adrenaline(s, u, u)
				continue
		if Tunel._curar(s, u, threat, malas): continue
		if Helada._lanzar(s, u): continue
		if Tunel._pegar(s, u, threat, malas): continue
		var metas := []
		var x0: int = m.puerta[0][0] if m != null else 24
		for y in range(7, 11): for x in range(x0 - 1, x0 + 4): if Game.walkable(s, x, y) and not malas.has(Game.key(x, y)): metas.append([x, y])
		Tunel._acercar(s, u, metas, threat, 0.4, malas)
		Game.act_wait(s, u)


static func jugar(semilla: int, orden: Array, legado = null, ver: bool = false) -> Dictionary:
	var s := nueva(semilla, legado)
	var mas := 0
	while s.result == null and s.turn < TOPE:
		turno(s, orden)
		if s.result != null: break
		var ev := Helada.enemigos(s)
		mas = maxi(mas, enjambre(s).size())
		if ver:
			print("    turno %d: boca %d · %s · %s · enjambre %d" % [s.turn, s.boca.f, s.modulos.map(func(m): return m.estado.left(1)), nuestros(s).map(func(u): return "%s %d/%d (%d,%d)" % [u.name, u.hp, u.maxhp, u.x, u.y]), enjambre(s).size()])
			for e in ev: if e.t == "die" and not e.id.contains("_n"): print("      muere %s (%s)" % [e.id, e.cause])
	return {"s": s, "mas": mas}


const DE_POPA := ["carga", "taller", "enfermeria", "despensa", "dormitorio", "comedor"]
const DE_PROA := ["comedor", "dormitorio", "despensa", "enfermeria", "taller", "carga"]
const DEL_MEDIO := ["taller", "enfermeria", "despensa", "dormitorio", "comedor", "carga"]

func medir(n: int, args: Array) -> void:
	var casos := [["de popa a proa", DE_POPA, null], ["sin la cubierta de carga", DEL_MEDIO, null], ["de proa a popa", DE_PROA, null],
		["con descongelados", DEL_MEDIO, legado_con({"hielo": true})],
		["cinco bajas", DEL_MEDIO, legado_con({"mueren": ["maidana", "nico", "dante", "robles", "ibarra"]})],
		["casi nadie", DEL_MEDIO, legado_con({"mueren": ["maidana", "nico", "dante", "robles", "ibarra", "greta", "clara", "noemi"]})]]
	var ver := -1
	var parte := 0
	var partes := 1
	for a in args:
		if a.begins_with("ver="): ver = int(a.substr(4))
		if a.begins_with("parte="):
			parte = int(a.substr(6).split("/")[0])
			partes = int(a.substr(6).split("/")[1])
	for i in range(casos.size()):
		if i % partes != parte: continue
		var gana := 0
		var turnos := 0
		var bajas := 0
		var mas := 0
		var peor := {}
		var fue := {}
		for k in range(n):
			var r := jugar(100 + k, casos[i][1], casos[i][2], ver == i and k == 0)
			if r.s.result == "victory": gana += 1
			peor[str(r.s.reason)] = int(peor.get(str(r.s.reason), 0)) + 1
			turnos += r.s.turn
			bajas += r.s.units.filter(func(u): return u.team == "player" and not u.alive).size()
			mas += r.mas
			for m in Game.modules_in(r.s, "suelta"): fue[m.id] = int(fue.get(m.id, 0)) + 1
		print("  %s: gana %d de %d, %.1f turnos, %.1f bajas, a la vez %.1f  %s %s" % [casos[i][0], gana, n, float(turnos) / n, float(bajas) / n, float(mas) / n, peor, fue])


func _init() -> void:
	var args := Array(OS.get_cmdline_user_args())
	if args.size() > 1 and args[0] == "medir":
		medir(int(args[1]), args.slice(2))
		quit(0)
		return
	el_mapa()
	las_palancas()
	quien_se_queda()
	la_boca()
	los_fardos()
	los_descongelados()
	el_sello()
	lo_que_dice_el_capitan()
	como_termina()
	los_elencos()
	print("%d pruebas, %d fallas" % [pruebas, fallas])
	quit(1 if fallas > 0 else 0)
