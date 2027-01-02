extends SceneTree
# Prueba de «La sacudida»: la cruz que gira, las caídas, los pozos y sus compuertas, los racimos, el
# timón, las agarraderas y cómo termina.
#
#   $GODOT --headless --path godot --script res://tests/sacudida.gd
#   $GODOT --headless --path godot --script res://tests/sacudida.gd -- medir 6        juega 6 partidas de cada caso
#   ... -- medir 6 parte=0/2       solo esa parte de los casos (para repartirlos)
#   ... -- medir 1 ver=0           muestra, además, cómo va la primera del caso 0

const Game = preload("res://src/core/game.gd")
const AI = preload("res://src/core/ai.gd")
const Cruz = preload("res://src/core/cruz.gd")
const Data = preload("res://src/data/data.gd")
const Elenco = preload("res://src/core/elenco.gd")
const Helada = preload("res://tests/helada.gd")
const CAPITULO := "chapter_sacudida"

var pruebas := 0
var fallas := 0


func ok(cond: bool, que: String) -> void:
	pruebas += 1
	if not cond:
		fallas += 1
		print("  FALLA: ", que)


static func nueva(semilla: int = 1, legado = null) -> Dictionary:
	return Game.create_game(Data.chapter(CAPITULO), semilla, legado)


static func u_de(s: Dictionary, id: String) -> Variant:
	return Game.unit_by_id(s, id)


# La partida sin nadie más que los que se piden, para probar una cosa a la vez.
static func solos(ids: Array, semilla: int = 1) -> Dictionary:
	var s := nueva(semilla)
	s.units = s.units.filter(func(u): return u.id in ids)
	s.spawn.max = 0
	return s


static func bicho(s: Dictionary, cls: String, p: Vector2i) -> Dictionary:
	var ev := []
	Game._nace_en(s, cls, [p.x, p.y], ev, {})
	return s.units[-1]


static func poner(u: Dictionary, p: Vector2i) -> void:
	u.x = p.x
	u.y = p.y


# Con lo que se llega a este capítulo: el 7 terminado, con quienes sigan vivos.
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


# Nadie más que la tripulación, y no entra ninguno.
static func calma(s: Dictionary) -> Dictionary:
	for u in s.units:
		if u.team == "enemy":
			u.hp = 0
			u.alive = false
	s.spawn.max = 0
	return s


# A cada uno, una agarradera: nadie se cae en el próximo giro.
static func a_salvo(s: Dictionary) -> void:
	for u in s.units:
		if u.team != "player" or not Game.on_map(u) or Game.holds(s, u): continue
		for h in s.agarres:
			if h.has("rota"): continue
			var t: Array = Game.tile_of(s, h)
			if Game.unit_at(s, t[0], t[1]) == null:
				poner(u, Vector2i(t[0], t[1]))
				break


static func pasar(s: Dictionary) -> Array:
	var ev: Array = Game.end_phase(s)
	if s.result == null: ev.append_array(Game.end_phase(s))
	return ev


# Lo termina con los que queden: se sueltan los cuatro racimos, y todos agarrados hasta que acelera.
static func ganar(s: Dictionary) -> Dictionary:
	calma(s)
	for r in s.racimos: r.vivo = int(r.r) == Game.next_down(s, int(s.lado))
	for i in 12:
		if s.result != null: break
		a_salvo(s)
		if Game.clusters_left(s).size() == 1 and Game.roll_in(s) == 1:
			var c: Dictionary = Game.cluster(s, Game.next_down(s, int(s.lado)))
			c.lleva = int(c.pide) - 1
			s.compuertas[str(c.r)] = {"por": "", "fija": true}
			bicho(s, "cortador", Cruz.casilla(4, 0, 3, Cruz.pasillo(s.giro)[1]))
		pasar(s)
	return s


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.has("medir"):
		_medir(args)
	else:
		_correr()
	quit(1 if fallas > 0 else 0)


func _correr() -> void:
	_geometria()
	_tablero()
	_arranque()
	_giros()
	_pozos()
	_timon()
	_agarres()
	_comandos()
	_enjambre()
	_final()
	_partida_entera()
	print("%d pruebas, %d fallas" % [pruebas, fallas])


# Cómo empieza: la tripulación repartida por toda la nave, y nadie en un lugar sin salida.
func _arranque() -> void:
	var s := nueva()
	var gente := {}
	var bichos := {}
	for u in s.units:
		if u.team == "ally": continue
		var l := Cruz.lugar(u.x, u.y)
		if not l.is_empty() and l[0] < 5 and l[1] == 0: (gente if u.team == "player" else bichos).get_or_add(l[0], []).append(u)
	ok(gente.size() == 5 and gente.values().all(func(g): return g.size() >= 2 and g.size() <= 3) and gente.values().reduce(func(n, g): return n + g.size(), 0) == 12, "los doce arrancan repartidos: dos o tres en cada sala")
	ok(bichos.size() == 4 and not bichos.has(4) and bichos.values().all(func(b): return b.size() == 2), "y los que ya entraron, de a dos en cada punta")
	ok(gente[4].any(func(u): return u.id == "ibarra") and Game.pilot(s).id == "ibarra", "Ibarra ya está en el timón")
	var mal := []
	for u in s.units:
		var l := Cruz.lugar(u.x, u.y)
		if s.units.any(func(o): return not is_same(o, u) and o.x == u.x and o.y == u.y) or (not Game.walkable(s, u.x, u.y) and u.id != s.piloto): mal.append("%s no está parado en el piso" % u.id)
		if u.team != "player" or u.id == s.piloto: continue
		if l[3] in Cruz.pozo(0) and l[0] in [0, 2, 4]: mal.append("%s está sobre un pozo" % u.id)
		if s.units.any(func(o): return o.team == "enemy" and Cruz.lejos(u.x, u.y, o.x, o.y) < 3): mal.append("%s arranca encima de un bicho" % u.id)
	for q in gente:
		var agarres: int = s.agarres.filter(func(h): return Cruz.lugar(Game.tile_of(s, h)[0], Game.tile_of(s, h)[1]).slice(0, 2) == [q, 0]).size() + s.manivelas.filter(func(h): return Cruz.lugar(Game.tile_of(s, h)[0], Game.tile_of(s, h)[1]).slice(0, 2) == [q, 0]).size()
		if agarres < gente[q].filter(func(u): return u.id != s.piloto).size(): mal.append("no alcanzan las agarraderas del piso en la posición %d" % q)
	ok(mal.is_empty(), "nadie arranca en un pozo ni al lado de un bicho, y cada uno tiene de dónde agarrarse en su sala: %s" % [mal])
	# con poca gente, los que entraron están donde se puede llegar a ellos: uno encerrado en la punta de abajo es peso regalado
	for n in [["quiroga"], ["quiroga", "ibarra"]]:
		s = load("res://tests/sacudida_bot.gd")._con(n, 1)
		ok(s.units.filter(func(u): return u.team == "enemy").all(func(u): return Cruz.lugar(u.x, u.y)[0] in [1, 3]), "con %d, los bichos del principio están en las puntas de los costados" % n.size())


func _geometria() -> void:
	var vistas := {}
	var bien := true
	for q in range(5):
		for p in range(4):
			for a in range(Cruz.N):
				for k in range(Cruz.D):
					var c := Cruz.casilla(q, p, a, k)
					if vistas.has(c) or Cruz.lugar(c.x, c.y) != [q, p, a, k] or c.x >= 64: bien = false
					vistas[c] = true
	ok(bien and vistas.size() == 5 * 4 * 84, "cada casilla de cada cara tiene su lugar en el tablero, y se vuelve de ella")
	ok(Cruz.lugar(7, 20)[0] == Cruz.PUERTA_IZQ and Cruz.lugar(15, 20)[0] == Cruz.PUERTA_DER, "las puertas del pasillo no son de ninguna sala")
	ok(Cruz.ahora(0, 1) == 1 and Cruz.ahora(3, 1) == 0 and Cruz.sala_en(0, 1) == 3, "con un cuarto de vuelta a la izquierda, el comedor queda abajo")
	# el rincón: el último carril del piso y el primero de la pared derecha están uno al lado del otro
	var piso := Cruz.casilla(4, 0, 6, 5)
	var pared := Cruz.casilla(4, 1, 0, 5)
	ok(Cruz.cubo(piso.x, piso.y) == Cruz.cubo(pared.x, pared.y) and Cruz.lejos(piso.x, piso.y, pared.x, pared.y) == 1, "en el rincón se tocan")
	ok(Cruz.alto(Cruz.casilla(4, 1, 3, 5).x, Cruz.casilla(4, 1, 3, 5).y) == 3 and Cruz.alto(Cruz.casilla(4, 2, 3, 5).x, Cruz.casilla(4, 2, 3, 5).y) == 6, "y el techo queda a seis")
	# de la pared que va a ser piso, no hay caída; de la otra punta, seis
	for g in range(4):
		ok(Cruz.pasillo(g) != Cruz.pozo(g) and Cruz.pasillo(g) == Cruz.pozo(g + 1), "con %d cuartos, el pasillo es el pozo del giro que sigue" % g)
	ok(Cruz.se_ven(Vector3i(1, 0, 5), Vector3i(1, 4, 5), 0) and not Cruz.se_ven(Vector3i(5, 0, 1), Vector3i(9, 0, 1), 0), "no se ve a través de un mamparo")
	ok(Cruz.se_ven(Vector3i(5, 0, 8), Vector3i(9, 0, 8), 0), "y sí por el pasillo")
	ok(Cruz.volar(Vector3i(11, 9, 3), 0, 12).has(Vector3i(11, 2, 3)), "por el pozo se vuela de una sala a la otra")


func _tablero() -> void:
	var s := nueva()
	ok(s.tiles.size() == Cruz.ALTO and s.tiles[0].size() == Cruz.ANCHO, "el tablero tiene su tamaño")
	for g in range(4):
		s.giro = g
		Game._armar_cruz(s)
		var mal := []
		for h in s.agarres + s.manivelas + [s.timon]:
			var p := Game.tile_of(s, h)
			if not s.tiles[p[1]][p[0]] in ["ē", "ī", "ō", "ŏ"]: mal.append([h.r, h.f, h.a, h.k])
		ok(mal.is_empty(), "con %d cuartos, todas las agarraderas caen en una casilla que se pisa o una pared: %s" % [g, mal])
		for q in [0, 2, 3, 1, 4]:
			var libres := 0
			for a in range(7):
				for k in range(12):
					var p := Cruz.casilla(q, 0, a, k)
					if Game.walkable(s, p.x, p.y): libres += 1
			ok(libres >= 55, "y el piso de la posición %d tiene lugar: %d" % [q, libres])
	# nada atornillado se pisa con otra cosa
	var usa := {}
	var choca := []
	for h in s.agarres + s.manivelas + [s.timon]:
		var k := str([h.r, h.f, h.a, h.k])
		if usa.has(k): choca.append(k)
		usa[k] = true
	for m in s.muebles:
		for i in range(int(m.n)):
			var k := str([m.r, m.f, m.a + i, m.k])
			if usa.has(k): choca.append(k)
			usa[k] = true
	ok(choca.is_empty(), "no hay dos cosas atornilladas en el mismo lugar: %s" % [choca])
	s = nueva()
	ok(s.units.all(func(u): return Game.walkable(s, u.x, u.y)), "todos empiezan en una casilla que se pisa: %s" % [s.units.filter(func(u): return not Game.walkable(s, u.x, u.y)).map(func(u): return [u.id, u.x, u.y])])
	ok(s.piloto == "ibarra" and [u_de(s, "ibarra").x, u_de(s, "ibarra").y] == Game.tile_of(s, s.timon), "Ibarra empieza en el timón")
	var lejos := true
	for h in s.agarres:
		if h.r == 4 and h.f == 0 and absi(h.a - s.timon.a) + absi(h.k - s.timon.k) < 4: lejos = false
	ok(lejos, "y no hay ninguna agarradera cerca")


func _giros() -> void:
	var s := solos(["quiroga", "maidana"])
	var q: Dictionary = u_de(s, "quiroga")
	var m: Dictionary = u_de(s, "maidana")
	poner(q, Cruz.casilla(3, 0, 0, 5))                 # contra la pared izquierda del comedor
	poner(m, Cruz.casilla(3, 0, 6, 6))                 # y contra la de la puerta
	ok(Game.roll_in(s) == 2, "el primer giro es al terminar el segundo turno")
	var p := Game.roll_preview(s, 1)
	var dq = p.caen.filter(func(c): return c.id == "quiroga")[0]
	var dm = p.caen.filter(func(c): return c.id == "maidana")[0]
	ok(dq.dmg == 0 and dm.dmg == 5, "quien está contra la pared que va a ser el piso no se lastima, y desde la otra punta, seis casillas, son 5: %s y %s" % [dq.dmg, dm.dmg])
	ok(Cruz.lugar(dq.a[0], dq.a[1])[0] == 0, "el comedor queda abajo")
	p = Game.roll_preview(s, -1)
	dq = p.caen.filter(func(c): return c.id == "quiroga")[0]
	ok(p.caen.filter(func(c): return c.id == "quiroga")[0].dmg == 5 and Cruz.lugar(dq.a[0], dq.a[1])[0] == 2, "para el otro lado es al revés, y queda arriba")
	poner(m, Cruz.casilla(3, 0, 1, 6))
	ok(Game.roll_preview(s, 1).caen.filter(func(c): return c.id == "maidana")[0].dmg == 0, "caer de una sola casilla no lastima")
	# dos en el mismo lugar: chocan
	poner(m, Cruz.casilla(3, 0, 3, 5))
	p = Game.roll_preview(s, 1)
	dq = p.caen.filter(func(c): return c.id == "quiroga")[0]
	dm = p.caen.filter(func(c): return c.id == "maidana")[0]
	ok(dm.choca == "quiroga" and dm.dmg == 2 + 2 and dq.dmg == 2, "el que cae encima de otro lo lastima, y se lastima: %s %s" % [dm, dq])
	ok(dm.a != dq.a, "y no quedan los dos en la misma casilla")
	# el giro de verdad hace lo que anunciaba
	s.lado = 1
	s.turn = 2
	var hp: int = m.hp
	var ev := Game.end_phase(s)
	ok(s.giro == 1 and [m.x, m.y] == dm.a and [q.x, q.y] == dq.a and m.hp == hp - 4, "y el giro hace lo mismo que se anunció")
	ok(ev.any(func(e): return e.t == "giro"), "con su aviso")
	ok(s.proximo == 4, "el próximo, dos turnos después")
	# cuatro giros a un lado: todo vuelve a donde estaba
	s = solos(["ibarra", "quiroga"])
	var i: Dictionary = u_de(s, "ibarra")
	var de := [i.x, i.y]
	poner(u_de(s, "quiroga"), Cruz.casilla(3, 0, 0, 0))
	for n in range(4):
		Game._girar(s, [])
		ok([i.x, i.y] == Game.tile_of(s, s.timon) and i.hp == i.maxhp, "en el giro %d, Ibarra sigue atado al timón" % (n + 1))
	ok([i.x, i.y] == de and s.giro == 0, "y a los cuatro vuelve a estar derecha")
	# una burbuja aguanta la caída
	s = solos(["quiroga"])
	q = u_de(s, "quiroga")
	poner(q, Cruz.casilla(3, 0, 6, 5))
	q["burbuja"] = 1
	hp = q.hp
	s.lado = 1
	Game._girar(s, [])
	ok(q.hp == hp and not q.has("burbuja"), "la burbuja se come la caída")


func _pozos() -> void:
	# el pasillo es un pozo: cerrada, se golpea contra la compuerta; abierta, sale al espacio
	var s := solos(["quiroga", "nico"])
	var q: Dictionary = u_de(s, "quiroga")
	var n: Dictionary = u_de(s, "nico")
	poner(q, Vector2i(11, Cruz.casilla(4, 0, 3, 8).y))
	var b := bicho(s, "perforador", Cruz.casilla(1, 0, 2, 7))
	var p := Game.roll_preview(s, 1)
	var dq = p.caen.filter(func(c): return c.id == "quiroga")[0]
	ok(dq.pozo and not dq.sale and dq.dmg == 10, "cerrada, cae hasta el fondo y se lastima 10: %s" % [dq])
	# la manivela del comedor, en el piso
	var m = s.manivelas.filter(func(x): return x.r == 3 and x.f == 0)[0]
	poner(n, Vector2i(Game.tile_of(s, m)[0], Game.tile_of(s, m)[1]))
	var c := Game.commands_at(s, n, n.x, n.y)
	ok(c.compuerta != null and c.compuerta.r == 3 and c.compuerta.abre, "desde la manivela se abre la compuerta de esa sala")
	Game.act_hatch(s, n, 3)
	ok(Game.hatch_open(s, 3), "queda abierta")
	p = Game.roll_preview(s, 1)
	dq = p.caen.filter(func(x): return x.id == "quiroga")[0]
	ok(dq.sale and p.peso == 4 + 2, "abierta, sale al espacio: el perforador pesa 4, y el capitán, 2")
	ok(p.quedan.has("nico"), "quien está en la manivela no se cae")
	s.lado = 1
	s.turn = 2
	ok(Game.lost_if_ends(s).any(func(x): return x.u.id == "quiroga" and x.por == "espacio"), "y avisa a quién se pierde")
	poner(q, Cruz.casilla(3, 0, 0, 1))
	ok(Game.lost_if_ends(s).is_empty(), "corrido del pozo, no se pierde a nadie")
	s.racimos = [{"r": 3, "pide": 4, "lleva": 0, "vivo": true, "cls": ["roedor"], "van": 0}, {"r": 0, "pide": 4, "lleva": 0, "vivo": true, "cls": ["roedor"], "van": 0}]
	var xp: int = n.xp + n.lvl * 100
	var ev := Game.end_phase(s)
	ok(not b.alive and b.get("vacio", false), "el perforador sale al espacio")
	ok(not Game.cluster(s, 3).vivo and ev.any(func(e): return e.t == "racimo" and e.cae), "y se lleva el racimo del comedor")
	ok(n.xp + n.lvl * 100 > xp, "a quien tenía la compuerta abierta le da experiencia")
	ok(int(s.final) == 0 and Game.clusters_left(s).size() == 1, "queda el otro racimo: no termina")
	ok(Game.hatch_open(s, 3) and Cruz.en_pared(n.y), "sigue abierta mientras no la suelte, colgado de la pared")
	# la compuerta de abajo es una trampa: abrirla se lleva a los que estén encima
	s = solos(["nico"])
	n = u_de(s, "nico")
	s.giro = 1                                       # el comedor, abajo
	Game._armar_cruz(s)
	m = s.manivelas.filter(func(x): return x.r == 3)[0]
	poner(n, Vector2i(Game.tile_of(s, m)[0], Game.tile_of(s, m)[1]))
	b = bicho(s, "cortador", Cruz.casilla(0, 0, 3, 8))
	ok(Game.tile_at(s, b.x, b.y) == "ă" and Game.on_hatch(s, 3).size() == 1, "está parado encima de la compuerta")
	var antes: int = Game.cluster(s, 3).lleva
	Game.act_hatch(s, n, 3)
	ok(not b.alive and Game.cluster(s, 3).lleva == antes + 2, "se abre, y se va: pesa 2")
	ok(Game.tile_at(s, 10, Cruz.casilla(0, 0, 2, 8).y) == "ū", "y queda un agujero")
	# si la suelta, se cierra
	poner(n, Cruz.casilla(0, 0, 0, 0))
	Game._revisar_compuertas(s, [])
	ok(not Game.hatch_open(s, 3) and Game.tile_at(s, 10, Cruz.casilla(0, 0, 2, 8).y) == "ă", "si se aleja de la manivela, se cierra")
	# empujar: al pozo, desde el borde
	s = solos(["quiroga", "dante"])
	q = u_de(s, "quiroga")
	poner(q, Cruz.casilla(4, 0, 2, 0))
	b = bicho(s, "cortador", Cruz.casilla(4, 0, 2, 1))
	c = Game.commands_at(s, q, q.x, q.y)
	ok(c.empujar.size() == 1 and c.empujar[0].pozo, "al borde del pozo, lo empuja adentro")
	hp_antes = b.hp
	Game.act_shove(s, q, b)
	ok(b.hp == hp_antes - 7 or not b.alive, "y cae ocho: %d de %d" % [b.hp, hp_antes])
	ok(Cruz.lugar(b.x, b.y)[0] == 0, "hasta la sala de abajo")
	var d: Dictionary = u_de(s, "dante")
	poner(d, Cruz.casilla(4, 0, 3, 6))
	poner(q, Cruz.casilla(4, 0, 2, 5))
	q.acted = false
	var g := bicho(s, "perforador", Cruz.casilla(4, 0, 3, 5))
	ok(not Game.commands_at(s, q, q.x, q.y).empujar.any(func(v): return v.u == g) and Game.commands_at(s, d, d.x, d.y).empujar.any(func(v): return v.u == g), "a un perforador solo lo empuja Dante")


var hp_antes := 0


func _timon() -> void:
	var s := solos(["ibarra", "quiroga", "noemi"])
	var i: Dictionary = u_de(s, "ibarra")
	var q: Dictionary = u_de(s, "quiroga")
	var c := Game.commands_at(s, i, i.x, i.y)
	ok(c.piloto and c.attack.is_empty() and c.empujar.is_empty(), "quien está en el timón solo maneja")
	ok(Game.reachable(s, i).size() == 1, "no se mueve")
	var b := bicho(s, "cortador", Vector2i(i.x, i.y - 1))
	ok(Game.targets_from(s, i, i.x, i.y).is_empty(), "ni ataca")
	ok(Game.forecast(s, b, i, b.x, b.y).back == null, "ni contesta")
	ok(Game.forecast(s, b, i, b.x, b.y).out != null, "pero lo pueden atacar")
	Game.act_steer(s, 1)
	ok(s.lado == 1 and not i.acted, "elegir el lado no gasta nada")
	s.turn = 2
	ok(Game.can_hold(s, i), "Ibarra la puede aguantar")
	Game.act_hold(s, i)
	ok(Game.roll_in(s) == 2 and s.timon.quedan == 1 and not Game.can_hold(s, i), "y gira un turno más tarde")
	# si cae quien maneja, nadie elige
	b.stun = 9
	Game._kill(s, i, [], "sword")
	Game._check_result(s, [])
	ok(Game.pilot(s) == null and s.lado == s.sola, "sin nadie en el timón, cae siempre para el mismo lado")
	poner(q, Vector2i(i.x - 1, i.y))
	c = Game.commands_at(s, q, q.x, q.y)
	ok(c.timon, "otro lo puede tomar")
	Game.act_take_helm(s, q)
	ok(s.piloto == "quiroga" and [q.x, q.y] == Game.tile_of(s, s.timon) and not Game.can_hold(s, q), "pero no la sabe aguantar")
	# en la pared, a ese puesto solo se llega de lejos o volando
	b.alive = false
	s.lado = 1
	Game._girar(s, [])
	ok(Cruz.en_pared(q.y) and Cruz.alto(q.x, q.y) == 3, "con la nave girada, queda en la pared")
	b = bicho(s, "cortador", Cruz.casilla(4, 0, 6, 5))
	b.stun = 0
	var plan := AI.plan_enemy(s, b)
	ok(plan.action == null or plan.action.target != "quiroga", "a pie no le llegan")
	b = bicho(s, "mosquito", Cruz.casilla(3, 0, 3, 5))
	for n in range(4):
		plan = AI.plan_enemy(s, b)
		if plan.action != null: break
		poner(b, Vector2i(plan.x, plan.y))
	ok(plan.action != null and plan.action.target == "quiroga", "un mosquito, sí: %s" % [plan.action])
	# dejarlo ahí arriba es caerse
	for u in s.units:
		if u.team == "enemy": u.alive = false
	var hp: int = q.hp
	Game.act_leave_helm(s, q)
	ok(s.piloto == "" and q.hp == hp - 2 and not Cruz.en_pared(q.y), "si lo deja estando en la pared, se cae")


func _agarres() -> void:
	var s := solos(["lucio", "greta", "quiroga"])
	var l: Dictionary = u_de(s, "lucio")
	var g: Dictionary = u_de(s, "greta")
	var q: Dictionary = u_de(s, "quiroga")
	var a = s.agarres.filter(func(h): return h.r == 3 and h.f == 0)[0]
	var p := Game.tile_of(s, a)
	poner(q, Vector2i(p[0], p[1]))
	ok(Game.holds(s, q), "en una agarradera no se cae")
	poner(l, Cruz.casilla(3, 0, 5, 0))
	ok(not Game.holds(s, l) and Game.commands_at(s, l, l.x, l.y).plantar, "Lucio puede plantar el escudo")
	Game.act_plant(s, l)
	ok(Game.holds(s, l), "y queda firme donde esté")
	s.lado = 1
	Game._girar(s, [])
	ok(Cruz.en_pared(q.y) and Cruz.en_pared(l.y) and Game.holds(s, l) and Game.holds(s, q), "los dos quedan en la pared")
	ok(Game.reachable(s, q).size() == 1, "colgado no se camina")
	var c := Game.commands_at(s, q, q.x, q.y)
	ok(c.soltarse == 4, "se puede soltar: %s" % c.soltarse)
	var hp: int = q.hp
	Game.act_let_go(s, q)
	ok(q.hp == hp - 3 and not Cruz.en_pared(q.y) and not q.acted, "cae cuatro y sigue con su turno")
	# soldar
	ok(Cruz.lugar(g.x, g.y)[1] == 0, "Greta cayó al piso")
	poner(g, Cruz.casilla(0, 0, 3, 0))
	c = Game.commands_at(s, g, g.x, g.y)
	ok(c.soldar.size() >= 2, "Greta puede soldar alrededor: %s" % c.soldar.size())
	var t := Cruz.casilla(0, 0, 2, 0)
	var antes: int = s.agarres.size()
	Game.act_weld(s, g, t.x, t.y)
	ok(s.agarres.size() == antes + 1 and Game.tile_at(s, t.x, t.y) == "ē" and s.soldaduras == 2, "queda una agarradera nueva")
	# el roedor la rompe a mordidas
	var b := bicho(s, "roedor", Cruz.casilla(0, 0, 0, 0))
	poner(q, Cruz.casilla(4, 0, 0, 0))
	poner(g, Cruz.casilla(4, 0, 1, 0))
	poner(l, Cruz.casilla(4, 0, 2, 0))
	var plan := AI.plan_enemy(s, b)
	ok(Vector2i(plan.x, plan.y) == t and plan.action == null, "el roedor va a la agarradera libre: %s" % [[plan.x, plan.y]])
	poner(b, t)
	Game._roen(s, [])
	ok(Game.tile_at(s, t.x, t.y) == "ē", "aguanta una mordida")
	Game._roen(s, [])
	ok(Game.tile_at(s, t.x, t.y) == "ā", "y a la segunda se rompe")
	b.alive = false
	poner(g, Cruz.casilla(0, 0, 3, 0))
	g.acted = false
	c = Game.commands_at(s, g, g.x, g.y)
	ok(c.reparar.size() == 1, "Greta la puede arreglar")
	Game.act_weld(s, g, t.x, t.y)
	ok(Game.tile_at(s, t.x, t.y) == "ē" and s.soldaduras == 2, "sin gastar una nueva")


func _comandos() -> void:
	# la escalerilla
	var s := solos(["quiroga"])
	var q: Dictionary = u_de(s, "quiroga")
	poner(q, Cruz.casilla(4, 0, 3, 5))
	var c := Game.commands_at(s, q, q.x, q.y)
	ok(c.escala.baja != null and Cruz.lugar(c.escala.baja[0], c.escala.baja[1])[0] == 0, "desde el borde del pozo se baja a la cubierta")
	ok(c.escala.sube != null and Cruz.lugar(c.escala.sube[0], c.escala.sube[1])[0] == 2, "y se sube al dormitorio")
	Game.act_climb(s, q, c.escala.baja)
	ok(q.acted and q.hp == q.maxhp, "gasta la acción, y no lastima")
	poner(q, Cruz.casilla(3, 0, 3, 5))
	ok(Game.commands_at(s, q, q.x, q.y).escala.baja == null, "en el comedor no hay pozo")
	# las armas, en cubos
	s = solos(["robles", "quiroga", "maidana", "duarte"])
	var r: Dictionary = u_de(s, "robles")
	poner(r, Cruz.casilla(4, 0, 6, 5))
	var b := bicho(s, "mosquito", Cruz.casilla(4, 1, 2, 5))
	ok(Game.targets_from(s, r, r.x, r.y).has(b), "Robles le tira a uno que está en la pared")
	poner(b, Cruz.casilla(4, 1, 1, 5))
	ok(not Game.targets_from(s, r, r.x, r.y).has(b), "pero no si lo tiene encima")
	q = u_de(s, "quiroga")
	poner(q, Cruz.casilla(4, 0, 6, 6))
	poner(b, Cruz.casilla(4, 1, 1, 6))
	ok(Game.targets_from(s, q, q.x, q.y).has(b), "a la altura de la cabeza, llega cualquiera")
	var d: Dictionary = u_de(s, "duarte")
	poner(d, Cruz.casilla(4, 0, 0, 0))
	poner(q, Cruz.casilla(3, 0, 0, 0))
	poner(r, Cruz.casilla(3, 0, 1, 0))
	b.alive = false
	b = bicho(s, "cortador", Cruz.casilla(4, 0, 3, 0))
	ok(Game.targets_from(s, d, d.x, d.y).has(b), "el gancho llega por el piso")


func _enjambre() -> void:
	var s := nueva()
	for u in s.units:
		if u.team == "enemy": u.alive = false
	s.turn = 1
	Game.start_phase(s, "enemy")
	var ev := Game.end_phase(s)
	var n: int = ev.filter(func(e): return e.t == "spawn").size()
	ok(n == int(s.spawn.turno), "los racimos mandan %d por turno, entre todos: %d" % [int(s.spawn.turno), n])
	ok(s.units.filter(func(u): return u.team == "enemy" and u.alive).all(func(u): return Game.walkable(s, u.x, u.y)), "y entran en una casilla que se pisa")
	Game.cluster(s, 0).vivo = false
	s.phase = "player"
	Game.start_phase(s, "enemy")
	ev = Game.end_phase(s)
	ok(ev.filter(func(e): return e.t == "spawn").size() == int(s.spawn.turno), "cuando se suelta uno, los que quedan mandan igual")
	ok(ev.filter(func(e): return e.t == "spawn").all(func(e): return e.racimo != 0), "y del que se soltó no sale nadie")
	# lo congelado en el capítulo 7 sale con el racimo de la cubierta
	s = nueva(1, {"tripulacion": {}, "caidos": [], "heladas": {"cortador": 3, "roedor": 1}})
	ok(s.descongelan.size() == 4, "lo que quedó congelado en la cubierta: %s" % [s.descongelan])


func _final() -> void:
	var s := solos(["quiroga", "ibarra", "noemi", "nico"])
	for c in s.racimos: c.vivo = false
	s.racimos[0].vivo = true
	s.racimos[0].lleva = 7
	s.turn = 2
	var ev := []
	Game._pesar(s, 0, 2, ev)
	ok(s.final == 4 and Game.stand_in(s) == 3 and Game.roll_in(s) == 0, "sin racimos, la nave deja de girar y se para de punta al final del turno 4: %s" % s.final)
	var q: Dictionary = u_de(s, "quiroga")
	var n: Dictionary = u_de(s, "noemi")
	var i: Dictionary = u_de(s, "ibarra")
	var c: Dictionary = u_de(s, "nico")
	var a = s.agarres.filter(func(h): return h.r == 4 and h.f == 0)[0]
	var p := Game.tile_of(s, a)
	poner(q, Vector2i(p[0], p[1]))
	poner(n, Vector2i(p[0] + 1, p[1]))
	poner(c, Cruz.casilla(3, 0, 3, 5))
	s.turn = 4
	var g := Game.final_grip(s)
	ok(g.sostienen.has("ibarra") and g.sostienen.has("quiroga") and g.por.get("noemi") == "quiroga" and g.caen == ["nico"], "el capitán sostiene a Noemí, Ibarra está atado y Nico se cae: %s" % [g])
	ok(Game.lost_if_ends(s).size() == 1, "y avisa a quién se pierde")
	ev = Game.end_phase(s)
	ok(s.result == "victory" and s.reason == "planeta" and not c.alive and n.alive, "termina")
	ok(ev.any(func(e): return e.t == "de_punta"), "con su aviso")
	var leg := Game.legado(s)
	ok(leg.tripulacion.has("quiroga") and not leg.tripulacion.has("nico") and leg.manos == {"noemi": "quiroga"}, "el legado: quién llega, y quién sostuvo a quién")
	# el casco no aguanta para siempre
	s = solos(["quiroga"])
	poner(u_de(s, "quiroga"), Cruz.casilla(3, 0, 0, 0))
	s.aguanta = 1
	s.turn = 2
	Game.end_phase(s)
	ok(s.result == "defeat" and s.reason == "partida", "si se acaban los giros, el casco se parte")


# Una partida entera, sin que nada se rompa: el bot juega y se revisa el tablero en cada turno.
func _partida_entera() -> void:
	var bot = load("res://tests/sacudida_bot.gd")
	if bot == null: return
	for semilla in [3, 8]:
		var s := nueva(semilla)
		var mal := bot.jugar(s, func(x): return _revisar(x)) as Array
		ok(mal.is_empty(), "partida %d: %s" % [semilla, mal.slice(0, 3)])
		ok(s.result != null, "y termina: %s en el turno %d" % [s.result, s.turn])


static func _revisar(s: Dictionary) -> Array:
	var out := []
	var occ := {}
	for u in s.units:
		if not Game.on_map(u): continue
		var k := Game.key(u.x, u.y)
		if occ.has(k): out.append("turno %d: %s y %s en la misma casilla" % [s.turn, u.id, occ[k]])
		occ[k] = u.id
		if Cruz.en_pared(u.y):
			if not (Game.flies(u) or Game.holds(s, u)): out.append("turno %d: %s en la pared sin agarrarse" % [s.turn, u.id])
		elif not Game.walkable(s, u.x, u.y) and not Game.flies(u): out.append("turno %d: %s en %s" % [s.turn, u.id, Game.tile_at(s, u.x, u.y)])
	return out


func _medir(_args: PackedStringArray) -> void:
	load("res://tests/sacudida_bot.gd").medir(_args)
