extends SceneTree
# Prueba de «La sacudida»: la cruz que gira, caminar por todas las caras, las caídas, los pozos y sus
# compuertas, los racimos, el control de la gravedad, las agarraderas y cómo termina.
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
			s.compuertas[str(c.r)] = {"por": ""}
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
	_caras()
	_arranque()
	_giros()
	_pozos()
	_timon()
	_agarres()
	_comandos()
	_enjambre()
	_relevo()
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
		if not l.is_empty() and l[0] < 5 and (l[1] == 0 or u.team == "enemy"): (gente if u.team == "player" else bichos).get_or_add(l[0], []).append(u)
	ok(gente.size() == 5 and gente.values().all(func(g): return g.size() >= 2 and g.size() <= 3) and gente.values().reduce(func(n, g): return n + g.size(), 0) == 12, "los doce arrancan repartidos: dos o tres en cada sala")
	ok(bichos.size() == 4 and not bichos.has(4) and bichos.values().all(func(b): return b.size() == 3 and b.filter(func(u): return Cruz.en_pared(u.y)).size() == 1), "y los que ya entraron, de a tres en cada punta, uno por una pared o por el techo")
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
	ok(Cruz.rincon(piso.x, piso.y) == pared and Cruz.rincon(pared.x, pared.y) == piso and Cruz.rincon(piso.x - 1, piso.y) == null, "y por ahí se pasa de una cara a la otra")
	ok(Cruz.rincon(Cruz.casilla(4, 0, 0, 5).x, Cruz.casilla(4, 0, 0, 5).y) == Cruz.casilla(4, 3, 6, 5), "del otro borde del piso se pasa a la pared izquierda")
	for p in range(4):                                # cada cara tiene su tablero, y los dos cuadros dicen lo mismo
		for c in [Vector3i(3, 2, 5), Vector3i(11, -6, 1), Vector3i(20, 5, 10)]: ok(Cruz.al_cuadro(Cruz.del_cuadro(c, p), p) == c, "se va y se vuelve del cuadro de la cara %d" % p)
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
			if not s.tiles[p[1]][p[0]] in ["ē", "ī", "ō"]: mal.append([h.r, h.f, h.a, h.k])
		ok(mal.is_empty(), "con %d cuartos, todas las agarraderas caen en una casilla que se pisa: %s" % [g, mal])
		for q in [0, 2, 3, 1, 4]:
			for p in range(4):
				var libres := 0
				for a in range(7):
					for k in range(12):
						var c := Cruz.casilla(q, p, a, k)
						if Game.walkable(s, c.x, c.y): libres += 1
				ok(libres >= 55, "y la cara %d de la posición %d tiene lugar: %d" % [p, q, libres])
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


# Sin la descarga no hay gravedad: se camina por cualquier cara, y de una a la otra por el borde.
func _caras() -> void:
	var s := solos(["quiroga", "nico"])
	var q: Dictionary = u_de(s, "quiroga")
	poner(u_de(s, "nico"), Cruz.casilla(3, 0, 3, 0))
	poner(q, Cruz.casilla(4, 0, 5, 5))
	var va := Game.reachable(s, q)
	var pared := Cruz.casilla(4, 1, 1, 5)
	ok(va.has(Game.key(pared.x, pared.y)) and va[Game.key(pared.x, pared.y)].cost == 3, "del piso a la pared hay un paso más, como en un piso cualquiera: uno al borde, otro al doblar y otro hacia arriba")
	var camino: Array = Game.path_to(va, pared.x, pared.y)
	ok(camino.size() == 4 and camino[1] == [14, Cruz.casilla(4, 0, 6, 5).y] and Vector2i(camino[2][0], camino[2][1]) == Cruz.casilla(4, 1, 0, 5), "y el camino pasa por los dos tableros: %s" % [camino])
	var hp: int = q.hp
	Game.move_unit(s, q, pared.x, pared.y, camino)
	ok(q.dir == [1, 0], "al llegar mira hacia donde iba: %s" % [q.dir])
	s.turn = 1
	Game.end_phase(s)
	Game.end_phase(s)
	ok([q.x, q.y] == [pared.x, pared.y] and q.hp == hp, "sin descarga, se queda en la pared")
	# dando la vuelta entera se vuelve al piso
	var c := Vector2i(Cruz.casilla(4, 0, 6, 5))
	for n in range(4):
		c = Cruz.rincon(c.x, c.y)
		c.x += 6
	ok(c == Cruz.casilla(4, 0, 6, 5), "y con cuatro caras se da la vuelta")
	# lo que es un pozo para quien está en el piso es un pasillo para quien camina por la pared
	for g in range(4):
		s.giro = g
		Game._armar_cruz(s)
		for p in range(4):
			var campo := Game.distance_field(s, [[Cruz.casilla(4, p, 3, 6).x, Cruz.casilla(4, p, 3, 6).y]])
			var faltan := 0
			for qq in range(5):
				for pp in range(4):
					for a in range(7):
						for k in range(12):
							var d := Cruz.casilla(qq, pp, a, k)
							if Game.walkable(s, d.x, d.y) and not campo.has(Game.key(d.x, d.y)): faltan += 1
			ok(faltan == 0, "con %d cuartos, desde la cara %d del puente se llega caminando a toda la nave: %d" % [g, p, faltan])
	s.giro = 0
	Game._armar_cruz(s)
	# y cae desde donde haya quedado: nada, si esa pared pasa a ser el piso
	poner(q, Cruz.casilla(4, 1, 3, 5))
	s.lado = -1
	var caida = Game.roll_preview(s).caen.filter(func(x): return x.id == "quiroga")[0]
	ok(caida.lejos == 0 and caida.dmg == 0 and caida.a == [Cruz.casilla(4, 0, 3, 5).x, Cruz.casilla(4, 0, 3, 5).y], "parado en la pared que pasa a ser el piso, no cae: %s" % [caida])
	s.lado = 1
	caida = Game.roll_preview(s).caen.filter(func(x): return x.id == "quiroga")[0]
	ok(caida.lejos == 6 and caida.dmg == 5, "en la que pasa a ser el techo, cae seis: %s" % [caida])
	# quien se agarró sigue caminando por esa cara
	var h = s.agarres.filter(func(x): return x.r == 4 and x.f == 1)[0]
	poner(q, Vector2i(Game.tile_of(s, h)[0], Game.tile_of(s, h)[1]))
	s.lado = 1
	Game._girar(s, [])
	ok(Cruz.cara_en(q.y) == 2 and q.hp == hp and Game.reachable(s, q).size() > 15, "agarrado en el giro queda en el techo, y de ahí camina: %s" % Game.reachable(s, q).size())
	# el enjambre también pasa de una cara a la otra
	for u in s.units: u.alive = is_same(u, q)
	poner(q, Cruz.casilla(4, 2, 1, 5))
	var b := bicho(s, "cortador", Cruz.casilla(4, 0, 5, 5))
	for n in range(6):
		var plan := AI.plan_enemy(s, b)
		if plan.action != null: break
		poner(b, Vector2i(plan.x, plan.y))
	ok(AI.plan_enemy(s, b).action != null, "un cortador llega hasta el techo")
	# y un empujón va por la chapa: nadie cae a un pozo sin la descarga
	s = solos(["quiroga"])
	q = u_de(s, "quiroga")
	poner(q, Cruz.casilla(4, 0, 2, 0))
	b = bicho(s, "cortador", Cruz.casilla(4, 0, 2, 1))
	ok(Game.tile_at(s, 10, Cruz.casilla(4, 0, 2, 2).y) == "ū" and Game.commands_at(s, q, q.x, q.y).empujar.is_empty(), "al borde de un pozo no se lo puede empujar adentro")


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
	ok(p.quedan.has("nico"), "quien está en la manivela no cae")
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
	ok(not Game.hatch_open(s, 3) and ev.any(func(e): return e.t == "compuerta" and not e.abre and int(e.r) == 3) and Cruz.en_pared(n.y), "con la descarga se cierra sola, aunque siga alguien en la manivela")
	ok(Game.commands_at(s, n, n.x, n.y).compuerta.abre, "y desde ahí la puede volver a abrir")
	n.acted = false
	Game.act_hatch(s, n, 3)
	ok(Game.hatch_open(s, 3) and n.acted, "pero le lleva la acción")
	# al abrir una compuerta, quien está encima se corre al borde
	s = solos(["nico"])
	n = u_de(s, "nico")
	s.giro = 1                                       # el comedor, abajo
	Game._armar_cruz(s)
	m = s.manivelas.filter(func(x): return x.r == 3)[0]
	poner(n, Vector2i(Game.tile_of(s, m)[0], Game.tile_of(s, m)[1]))
	b = bicho(s, "cortador", Cruz.casilla(0, 0, 3, 8))
	ok(Game.tile_at(s, b.x, b.y) == "ă", "está parado encima de la compuerta")
	ev = Game.act_hatch(s, n, 3)
	ok(b.alive and Game.walkable(s, b.x, b.y) and ev.any(func(e): return e.t == "shove" and e.id == b.id), "se abre, y se corre al borde: sin descarga no cae nadie")
	ok(Game.tile_at(s, 10, Cruz.casilla(0, 0, 2, 8).y) == "ū", "y queda un agujero")
	# si la suelta, sigue abierta; la cierra la descarga, también si todo cae hacia otra sala
	poner(n, Cruz.casilla(0, 0, 0, 0))
	pasar(s)
	ok(Game.hatch_open(s, 3) and int(s.giros) == 0, "si se aleja de la manivela, sigue abierta hasta la descarga")
	pasar(s)
	ok(int(s.giros) == 1 and s.compuertas.is_empty(), "y cualquier descarga las cierra a todas")
	# empujar: una casilla, para dejarlo donde la descarga se lo lleve
	s = solos(["quiroga", "dante"])
	q = u_de(s, "quiroga")
	poner(q, Cruz.casilla(3, 0, 2, 5))
	b = bicho(s, "cortador", Cruz.casilla(3, 0, 2, 6))
	c = Game.commands_at(s, q, q.x, q.y)
	ok(c.empujar.size() == 1 and not Game.drop_from(s, b.x, b.y, 1).pozo and not Game.drop_from(s, b.x, b.y, -1).pozo, "al que tiene al lado lo puede empujar")
	Game.act_shove(s, q, b)
	ok(Vector2i(b.x, b.y) == Cruz.casilla(3, 0, 2, 7) and Game.drop_from(s, b.x, b.y, 1).pozo and Game.drop_from(s, b.x, b.y, -1).pozo, "y lo deja en el pasillo, que va a ser un pozo caiga para donde caiga")
	var d: Dictionary = u_de(s, "dante")
	poner(d, Cruz.casilla(4, 0, 3, 5))
	poner(q, Cruz.casilla(4, 0, 2, 6))
	q.acted = false
	var g := bicho(s, "perforador", Cruz.casilla(4, 0, 3, 6))
	ok(not Game.commands_at(s, q, q.x, q.y).empujar.any(func(v): return v.u == g) and Game.commands_at(s, d, d.x, d.y).empujar.any(func(v): return v.u == g), "a un perforador solo lo empuja Dante")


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
	# con la nave girada, sigue ahí: ahora es una pared, y a pie le llegan igual
	b.alive = false
	s.lado = 1
	Game._girar(s, [])
	ok(Cruz.cara_en(q.y) == 1 and [q.x, q.y] == Game.tile_of(s, s.timon), "con la nave girada, queda en la pared")
	for cls in ["cortador", "mosquito"]:
		b = bicho(s, cls, Cruz.casilla(3, 0, 3, 5) if cls == "mosquito" else Cruz.casilla(4, 0, 6, 5))
		var plan := {}
		for n in range(4):
			plan = AI.plan_enemy(s, b)
			if plan.action != null: break
			poner(b, Vector2i(plan.x, plan.y))
		ok(plan.action != null and plan.action.target == "quiroga", "un %s le llega: %s" % [cls, plan.action])
		b.alive = false
	# lo deja, y sigue con su turno en esa cara
	var hp: int = q.hp
	q.acted = false
	Game.act_leave_helm(s, q)
	ok(s.piloto == "" and q.hp == hp and Cruz.en_pared(q.y) and not q.acted and Game.reachable(s, q).size() > 10, "si lo deja estando en la pared, camina por ahí")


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
	# soldar
	ok(Cruz.lugar(g.x, g.y)[1] == 0, "Greta cayó al piso")
	poner(g, Cruz.casilla(0, 1, 3, 0))
	var c := Game.commands_at(s, g, g.x, g.y)
	ok(c.soldar.size() >= 2 and c.soldar.keys().all(func(k): return Cruz.cara_en(k >> 6) == 1), "Greta puede soldar también en la pared donde esté parada: %s" % c.soldar.size())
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
	# las armas, en cubos
	var s := solos(["robles", "quiroga", "maidana", "duarte"])
	var r: Dictionary = u_de(s, "robles")
	poner(r, Cruz.casilla(4, 0, 6, 5))
	var b := bicho(s, "mosquito", Cruz.casilla(4, 1, 2, 5))
	ok(Game.targets_from(s, r, r.x, r.y).has(b), "Robles le tira a uno que está en la pared")
	poner(b, Cruz.casilla(4, 1, 1, 5))
	ok(not Game.targets_from(s, r, r.x, r.y).has(b), "pero no si lo tiene encima")
	var q: Dictionary = u_de(s, "quiroga")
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
	poner(d, Cruz.casilla(4, 3, 0, 0))
	poner(b, Cruz.casilla(4, 3, 3, 0))
	ok(Game.targets_from(s, d, d.x, d.y).has(b), "y por la pared donde está parado")
	poner(b, Cruz.casilla(4, 0, 3, 0))
	ok(not Game.targets_from(s, d, d.x, d.y).has(b), "pero no a otra cara")
	# la lanza, en una misma pared, pasa a los dos
	var m: Dictionary = u_de(s, "maidana")
	poner(m, Cruz.casilla(4, 3, 1, 1))
	poner(b, Cruz.casilla(4, 3, 2, 1))
	var otro := bicho(s, "roedor", Cruz.casilla(4, 3, 3, 1))
	ok(Game.pierce_hits(s, m, b, m.x, m.y).any(func(h): return str(h).contains(str(otro.id))), "la lanza de Maidana pasa de largo también en una pared")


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
	for i in range(8):
		for o in range(4): ok(Game._donde_entra(s, o, i) != null, "la punta %d siempre tiene por dónde entrar" % o)
	ok(range(8).map(func(i): return Cruz.cara_en(Game._donde_entra(s, 1, i)[1])).any(func(p): return p != 0), "y no siempre por el piso")
	Game.cluster(s, 0).vivo = false
	s.phase = "player"
	Game.start_phase(s, "enemy")
	ev = Game.end_phase(s)
	ok(ev.filter(func(e): return e.t == "spawn").size() == int(s.spawn.turno), "cuando se suelta uno, los que quedan mandan igual")
	ok(ev.filter(func(e): return e.t == "spawn").all(func(e): return e.racimo != 0), "y del que se soltó no sale nadie")
	# lo congelado en el capítulo 7 sale con el racimo de la cubierta
	s = nueva(1, {"tripulacion": {}, "caidos": [], "heladas": {"cortador": 3, "roedor": 1}})
	ok(s.descongelan.size() == 4, "lo que quedó congelado en la cubierta: %s" % [s.descongelan])


# Si Clara muere, Vera entra en el puente, y parada en el piso: los pozos cambian de lugar con cada descarga.
func _relevo() -> void:
	for g in 4:
		for lleno in [false, true]:
			var s := nueva()
			s.giro = g
			Game._armar_cruz(s)
			if lleno:                                          # alguien ya está parado ahí
				var q: Dictionary = Game.unit_by_id(s, "quiroga")
				q.x = int(s.stand.x)
				q.y = int(s.stand.y)
			var clara: Dictionary = Game.unit_by_id(s, "clara")
			var ev := []
			Game._kill(s, clara, ev, "combat")
			var v = Game.unit_by_id(s, "vera")
			ok(v != null and ev.any(func(e): return e.t == "stand") and Game.walkable(s, v.x, v.y) and s.units.filter(func(u): return u.alive and not u.escaped and u.x == v.x and u.y == v.y).size() == 1
				and Cruz.lugar(v.x, v.y)[0] == Cruz.CENTRO and Cruz.cara_en(v.y) == 0,
				"con la gravedad caída %d veces, Vera entra en el piso del puente%s: %s" % [g, ", al lado de quien ya está ahí" if lleno else "", [v.x, v.y] if v != null else null])
	# también si lo que la mata es la descarga misma, cuando el piso acaba de cambiar
	var cayeron := 0
	for g in 4:
		for x in [8, 14]:                                      # contra una pared y contra la otra: de un lado cae de lejos
			var d := nueva()
			d.giro = g
			Game._armar_cruz(d)
			var c: Dictionary = Game.unit_by_id(d, "clara")
			c.hp = 1
			c.x = x
			c.y = 23
			d.turn = int(d.proximo)
			Game._girar(d, [])
			if c.alive: continue
			cayeron += 1
			var w = Game.unit_by_id(d, "vera")
			ok(int(d.giro) != g and w != null and Game.walkable(d, w.x, w.y) and Cruz.cara_en(w.y) == 0, "si Clara muere en la descarga, Vera entra en el piso de ahora: %s" % [[w.x, w.y] if w != null else null])
	ok(cayeron >= 4, "y eso se probó con la nave en las cuatro posiciones: %d" % cayeron)
	# y aunque la casilla no tuviera piso (una partida guardada de antes)
	var s := nueva()
	s.stand.y = 26
	Game._kill(s, Game.unit_by_id(s, "clara"), [], "combat")
	var v = Game.unit_by_id(s, "vera")
	ok(not Game.walkable(s, int(s.stand.x), 26) and v != null and Game.walkable(s, v.x, v.y) and absi(v.y - 26) <= 2, "nadie entra donde no hay piso: va al más cercano, %s" % [[v.x, v.y] if v != null else null])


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
		if not Game.walkable(s, u.x, u.y): out.append("turno %d: %s en %s" % [s.turn, u.id, Game.tile_at(s, u.x, u.y)])
	return out


func _medir(_args: PackedStringArray) -> void:
	load("res://tests/sacudida_bot.gd").medir(_args)
