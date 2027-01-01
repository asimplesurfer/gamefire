extends SceneTree
# Prueba del capítulo del motín (Mantener encendido): quién va con quién, los tres bandos, los que caen al
# piso, el timón y la bóveda, el enjambre que no baja de número, y cómo termina.
#
#   $GODOT --headless --path godot --script res://tests/motin.gd
#   $GODOT --headless --path godot --script res://tests/motin.gd -- medir 10          juega 10 partidas de cada caso
#   ... -- medir 10 ver=0          muestra, además, cómo va la primera del caso 0
#   ... -- medir 10 parte=0/2      solo esa parte de los casos (para repartirlos)

const Game = preload("res://src/core/game.gd")
const AI = preload("res://src/core/ai.gd")
const Data = preload("res://src/data/data.gd")
const CAPITULO := "chapter_motin"
const TOPE := 40
const TODOS := ["quiroga", "ibarra", "maidana", "lucio", "robles", "noemi", "nico", "dante", "greta", "amparo", "clara", "duarte"]

var pruebas := 0
var fallas := 0


func ok(cond: bool, que: String) -> void:
	pruebas += 1
	if not cond:
		fallas += 1
		print("  FALLA: ", que)


static func nueva(semilla: int = 1, legado = null) -> Dictionary:
	return Game.create_game(Data.chapter(CAPITULO), semilla, legado)


# Ya en la pelea: lo que contestó el capitán y a quién sigue el jugador.
static func pelea(respuesta: String, bando: String, legado = null, semilla: int = 1) -> Dictionary:
	var s := nueva(semilla, legado)
	var c := Data.chapter(CAPITULO)
	Game.decidir(s, c, "respuesta", respuesta)
	if s.modo in ["timon", "boveda"]: Game.decidir(s, c, "bando", bando)
	Game.break_table(s)
	return s


# Lo que haría en su turno la mitad que maneja el jugador, jugada sola.
static func juega(s: Dictionary, team: String) -> void:
	var vueltas := 0
	while s.result == null and vueltas < 60:
		vueltas += 1
		var orden: Array = AI.ai_order(s, team)
		if orden.is_empty(): return
		var u: Dictionary = orden[0]
		var plan: Dictionary = AI.plan_mutiny(s, u) if team != "enemy" else AI.plan_enemy(s, u)
		Game.move_unit(s, u, plan.x, plan.y, plan.path)
		Game.act_plan(s, u, plan.get("action"))


static func partida(s: Dictionary, ver: bool = false) -> void:
	while s.result == null and s.turn < TOPE:
		juega(s, s.phase)
		if s.result != null: break
		Game.end_phase(s)
		if ver and s.phase == "player": mapa(s)


static func mapa(s: Dictionary) -> void:
	print("turno ", s.turn, "  ", s.modo, " ", s.mio)
	for y in range(s.h):
		var f := ""
		for x in range(s.w):
			var u = Game.unit_at(s, x, y)
			var ch: String = s.tiles[y][x]
			if u != null: ch = {"enemy": "x", "player": str(u.id)[0].to_upper(), "rival": str(u.id)[0], "ally": "?"}[u.team]
			elif Game.fallen_units(s).any(func(o): return o.x == x and o.y == y): ch = "%"
			elif "àâçð".contains(ch): ch = "."
			elif "ùêôäû".contains(ch): ch = "#" if ch == "ù" else "-"
			f += ch
		print(f)
	print(" ".join(Game.crew(s).map(func(u): return "%s:%s%d" % [u.id, "" if u.alive else "*", u.hp])))


func medir(n: int, ver: int, parte: String) -> void:
	var casos := [["verdad", "mision", []], ["verdad", "planeta", []], ["calla", "mision", []], ["calla", "planeta", []],
		["verdad", "mision", ["dante", "greta", "clara"]], ["calla", "planeta", ["noemi", "nico", "robles"]], ["verdad", "planeta", ["maidana", "lucio", "amparo", "duarte"]]]
	var de := 0
	var cada := 1
	if parte != "":
		de = int(parte.split("/")[0])
		cada = int(parte.split("/")[1])
	for i in range(casos.size()):
		if i % cada != de: continue
		var c: Array = casos[i]
		var gano := {}
		var turnos := 0.0
		var caen := 0.0
		var mueren := 0.0
		for k in range(n):
			var s := pelea(c[0], c[1], legado(c[2]), k + 1)
			partida(s, ver == i and k == 0)
			var g: String = "%s:%s" % [s.gana if s.result != null else "nadie", s.reason]
			gano[g] = int(gano.get(g, 0)) + 1
			turnos += s.turn
			caen += s.get("cayeron", []).size()
			mueren += s.units.filter(func(u): return u.team != "enemy" and not u.alive).size()
		print("%s, se juega con %s, sin %s: %s | turnos %.1f | en el piso al final %.1f | mueren %.1f" % [c[0], c[1], c[2], gano, turnos / n, caen / n, mueren / n])


# Un legado con esos muertos y, de cada uno, la lealtad que se pida (cuánto se movió desde su base).
static func legado(muertos: Array = [], lealtad: Dictionary = {}, mas: Dictionary = {}) -> Dictionary:
	var s := nueva()
	if lealtad.is_empty(): lealtad = Data.chapter(CAPITULO).antes.lealtad
	var l := {"v": 1, "de": "peso", "caidos": muertos.map(func(id): return {"id": id, "name": str(id).capitalize()}), "tripulacion": {}, "salas": [], "lealtad": lealtad, "leal": 1,
		"perdida": false, "prestigio": 0, "salas_sueltas": ["carga", "taller", "despensa", "dormitorio"], "salas_mordidas": [], "fardos": {"repuestos": 2, "botiquin": 2}, "despensa": 2}
	for u in s.units:
		if u.team == "player" and not muertos.has(u.id): l.tripulacion[u.id] = Game._ficha(u)
	l.merge(mas, true)
	return l


static func de(s: Dictionary, id: String) -> Dictionary:
	return Game.unit_by_id(s, id)


static func lado(s: Dictionary, id: String) -> String:
	return Game.side_of_crew(s, id)


static func si_dice(l, verdad: bool) -> Dictionary:
	return Game.split_if(nueva(1, l), verdad)


static func evento(ev: Array, tipo: String) -> Variant:
	for e in ev:
		if e.t == tipo: return e
	return null


static func sin_enjambre(s: Dictionary) -> Dictionary:
	s.units = s.units.filter(func(u): return u.team != "enemy")
	s.enjambre.cuantos = 0
	return s


static func poner(s: Dictionary, id: String, x: int, y: int) -> Dictionary:
	var u := de(s, id)
	u.x = x
	u.y = y
	u.sx = x
	u.sy = y
	u.acted = false
	return u


static func bicho(s: Dictionary, x: int, y: int) -> Dictionary:
	Game._nace(s, "cortador", [x, y], [], {})
	return s.units[-1]


# Deja en el suelo a id, como si lo hubieran bajado.
static func tirar(s: Dictionary, id: String) -> Array:
	var ev := []
	Game._cae_al_piso(s, de(s, id), ev, "hit")
	return ev


# Una vuelta entera sin que nadie haga nada.
static func vuelta(s: Dictionary) -> Array:
	var ev := []
	for i in 3:
		ev.append_array(Game.end_phase(s))
		if s.phase == "player" or s.result != null: break
	return ev


# --- quién va con quién ---

func _quien_con_quien() -> void:
	var todos_bien := {}
	var todos_mal := {}
	for id in TODOS + ["vera"]:
		todos_bien[id] = 5
		todos_mal[id] = -5
	# se calla: la lealtad
	var r := si_dice(legado([], todos_bien), false)
	ok(r.keys().filter(func(id): return r[id].lado == "planeta") == ["ibarra"], "si confían todos, a Ibarra no lo sigue nadie: %s" % [r])
	r = si_dice(legado([], todos_mal), false)
	ok(r.keys().filter(func(id): return r[id].lado == "mision") == ["quiroga", "lucio"], "si no confía nadie, se quedan el capitán y Lucio: %s" % [r.keys().filter(func(id): return r[id].lado == "mision")])
	# dice la verdad: los valores, y la lealtad no cuenta
	var bien := si_dice(legado([], todos_bien), true)
	var mal := si_dice(legado([], todos_mal), true)
	ok(bien.keys().all(func(id): return bien[id].lado == mal[id].lado), "con la verdad, la lealtad no cambia nada")
	ok(bien.nico.lado == "planeta" and bien.dante.lado == "planeta" and bien.maidana.lado == "mision" and bien.robles.lado == "mision", "Nico y Dante quieren vivir; Maidana y Robles se quedan: %s" % [bien])
	# cada uno tiene un motivo para cada lado
	var otra := si_dice(legado(["dante"]), true)
	ok(otra.nico.lado == "mision" and otra.robles.lado == "planeta", "sin Dante, Nico se queda y Robles se va")
	ok(si_dice(legado(["nico"]), true).dante.lado == "mision", "sin Nico, Dante se queda")
	var antesala := {"antesala": {"pudo": true, "muertos": ["greta"], "leyo": "ibarra"}}
	ok(si_dice(legado(["greta"], {}, antesala), true).maidana.lado == "planeta", "Maidana se va solo si se sabe lo de la antesala")
	ok(si_dice(legado(["greta", "ibarra"], {}, antesala), true).maidana.lado == "mision", "y si quien lo leyó no llegó a contarlo, se queda")
	ok(si_dice(legado(["robles", "dante", "greta", "clara"]), true).noemi.lado == "planeta", "con cuatro muertos, Noemí no quiere más")
	ok(si_dice(legado([], {}, {"intruso": "ibarra", "pruebas": ["radio", "cartas", "manifiesto", "orden"]}), true).clara.lado == "mision" and bien.clara.lado == "planeta", "a Clara la convencen las pruebas, si están todas")
	ok(si_dice(legado(["noemi"], {}, {"relevos": {"duarte": {"por": "noemi", "version": "cuida"}}}), true).duarte.lado == "mision" and bien.duarte.lado == "planeta", "Duarte se queda por quien murió despertándolo")
	# Lucio: solo se pasa si la cuenta no da, y nunca encabeza a los demás
	ok(si_dice(legado([], todos_mal), false).lucio.lado == "mision" and mal.lucio.lado == "mision", "a Lucio no lo mueve la desconfianza")
	ok(si_dice(legado(["greta", "nico"], {}, {"despensa": -1}), true).lucio.lado == "planeta", "sin quien repare y sin comida, la misión no llega: se pasa")
	ok(si_dice(legado(["greta"], {}, {"despensa": -1}), true).lucio.lado == "mision", "con uno que repare, no")
	# los que no están
	var s := pelea("verdad", "mision", legado(["quiroga"]))
	ok(s.manda == "lucio" and s.contra == "ibarra" and lado(s, "lucio") == "mision", "muerto el capitán, se opone Lucio: %s" % s.manda)
	s = pelea("verdad", "mision", legado(["ibarra"]))
	ok(s.contra != "" and s.contra != "ibarra" and lado(s, s.contra) == "planeta", "muerto Ibarra, los encabeza el que menos confía: %s" % s.contra)
	s = pelea("calla", "mision", legado([], todos_bien))
	ok(s.modo == "hablar" and de(s, "ibarra").team == "ally" and Game.by_vault(s, de(s, "ibarra").x, de(s, "ibarra").y), "sin nadie en contra, Ibarra va solo a la puerta")
	s = pelea("calla", "mision", legado(["ibarra"], todos_bien))
	ok(s.modo == "abrir", "y si además murió, no hay a quién enfrentar: %s" % s.modo)
	s = pelea("verdad", "planeta")
	ok(de(s, "ibarra").team == "player" and de(s, "quiroga").team == "rival" and s.modo == "timon", "se puede seguir a Ibarra")
	for a in [["verdad", "mision"], ["calla", "planeta"], ["calla", "mision"]]:
		s = pelea(a[0], a[1])
		var lugares := {}
		for u in Game.crew(s): lugares[Game.key(u.x, u.y)] = true
		ok(lugares.size() == Game.crew(s).size() and Game.crew(s).all(func(u): return Game.walkable(s, u.x, u.y)), "cada uno en su casilla (%s)" % [a])
	s = pelea("verdad", "mision", legado([], {}, {"presos": [{"id": "ibarra", "name": "Ibarra", "datos": Game._ficha(de(nueva(), "ibarra"))}]}))
	ok(Game.alive_id(s, "ibarra") and s.contra == "ibarra", "si Ibarra estaba preso, lo traen a la mesa")


# --- la pelea entre ellos ---

func _la_pelea() -> void:
	var s := sin_enjambre(pelea("verdad", "mision"))
	poner(s, "nico", 21, 8)
	poner(s, "dante", 22, 8)
	de(s, "nico").team = "player"
	de(s, "dante").team = "rival"
	ok(not Game.commands_at(s, de(s, "nico"), 21, 8).attack.any(func(o): return o.id == "dante"), "Nico y Dante no se atacan")
	# lo que se dicen la primera vez, y el daño contenido
	s = sin_enjambre(pelea("verdad", "mision"))
	poner(s, "maidana", 25, 11)
	poner(s, "ibarra", 24, 11)
	var xp: int = de(s, "maidana").get("xp", 0)
	var ev: Array = Game.act_attack(s, de(s, "maidana"), de(s, "ibarra"))
	ok(evento(ev, "cruce") != null and s.cruces.size() == 1, "la primera vez que se cruzan, se anota")
	de(s, "maidana").acted = false
	if Game.on_map(de(s, "ibarra")):
		ev = Game.act_attack(s, de(s, "maidana"), de(s, "ibarra"))
		ok(evento(ev, "cruce") == null, "la segunda no")
	ok(int(de(s, "maidana").get("xp", 0)) >= xp, "quien ataca suma experiencia")
	# el timón es solo de quien los encabeza
	s = sin_enjambre(pelea("verdad", "planeta"))
	poner(s, "ibarra", 40, 8)
	poner(s, "nico", 41, 9)
	ok(Game.commands_at(s, de(s, "ibarra"), 40, 8).timon and not Game.commands_at(s, de(s, "nico"), 41, 9).timon, "solo Ibarra toma el timón")
	ev = Game.act_helm(s, de(s, "ibarra"))
	ok(s.result == "victory" and s.gana == "planeta" and s.reason == "timon" and evento(ev, "timon") != null, "y con eso ganan los del planeta")
	# la bóveda: las dos llaves, las dos al lado de la puerta
	s = sin_enjambre(pelea("calla", "planeta"))
	ok(Game.keys_of(s, "quiroga").size() == 1 and Game.keys_of(s, "duarte").size() == 1, "la tarjeta la tiene el capitán, y la llave Duarte")
	ok(not Game.can_open_vault(s, de(s, "ibarra"), 6, 8), "sin llaves no se abre")
	tirar(s, "quiroga")
	var suelta: Dictionary = s.llaves[0]
	ok(suelta.por == "" and suelta.x == de(s, "quiroga").x, "al caer, la suelta donde cayó")
	poner(s, "ibarra", suelta.x - 1, suelta.y)
	ok(Game.commands_at(s, de(s, "ibarra"), suelta.x - 1, suelta.y).quitar.size() == 1, "y la puede tomar cualquiera de al lado")
	Game.act_take_keys(s, de(s, "ibarra"))
	ok(suelta.por == "ibarra", "la tiene Ibarra")
	poner(s, "duarte", 20, 8)
	ok(not Game.can_open_vault(s, de(s, "ibarra"), 6, 8), "con la otra lejos, no se abre")
	poner(s, "duarte", 6, 9)
	poner(s, "ibarra", 6, 8)
	ok(Game.can_open_vault(s, de(s, "ibarra"), 6, 8) and Game.can_open_vault(s, de(s, "duarte"), 6, 9), "con las dos en la puerta, sí")
	Game.act_vault(s, de(s, "ibarra"))
	ok(s.gana == "planeta" and s.reason == "boveda" and Game.tile_at(s, 5, 8) == "ð", "y se abre: %s/%s" % [s.gana, s.reason])
	# cae quien los encabeza: se terminó
	s = sin_enjambre(pelea("verdad", "mision"))
	tirar(s, "ibarra")
	ok(s.result == "victory" and s.gana == "mision" and s.reason == "reducido" and Game.on_map(de(s, "ibarra")) and s.cayeron == ["ibarra"], "con Ibarra en el suelo, se termina, y lo levantan")
	# no queda nadie del lado de la misión
	s = sin_enjambre(pelea("verdad", "mision"))
	for id in Game.side_ids(s, "mision"): tirar(s, id)
	ok(s.gana == "planeta" and s.reason == "nadie", "sin nadie en pie de su lado, el capitán pierde la nave: %s/%s" % [s.gana, s.reason])
	# hablar con Ibarra: tiene que ir el capitán, mientras esté en pie
	var bien := {}
	for id in TODOS: bien[id] = 5
	s = sin_enjambre(pelea("calla", "mision", legado([], bien)))
	poner(s, "quiroga", 7, 8)
	ok(Game.can_talk(s, de(s, "quiroga"), 7, 8) and not Game.can_talk(s, de(s, "maidana"), 7, 8), "con Ibarra habla el capitán")
	Game.act_talk_down(s, de(s, "quiroga"))
	ok(s.gana == "nadie" and s.reason == "habla", "y no gana nadie")
	s = sin_enjambre(pelea("calla", "mision", legado([], bien)))
	tirar(s, "ibarra")
	ok(s.result == null, "si Ibarra cae, todavía se puede llegar")
	var caja = Game.fallen_box(s, "ibarra")
	ok(caja != null, "queda en el suelo")
	Game._remata(s, de(s, "ibarra"), "comido", [])
	Game._check_result(s, [])
	ok(s.reason == "tarde", "si se lo comen, se llega tarde")


# --- los que quedan en el suelo ---

func _los_caidos() -> void:
	var s := sin_enjambre(pelea("calla", "mision"))
	var greta: String = Game.side_ids(s, "planeta").filter(func(id): return id != "ibarra")[0]
	poner(s, greta, 24, 11)
	var ev := tirar(s, greta)
	ok(evento(ev, "cae") != null and evento(ev, "die") == null and not Game.on_map(de(s, greta)) and Game.exposed(s, de(s, greta)), "quien llega a cero queda en el suelo, y no muere")
	ok(not Game.murio(s, greta) and Game.crew(s).any(func(u): return u.id == greta), "sigue siendo de la tripulación")
	# se lo puede rematar solo si el capitán se calló, y es otra acción
	poner(s, "robles", 24, 10)
	ok(Game.commands_at(s, de(s, "robles"), 24, 10).rematar.any(func(o): return o.id == greta), "callado el capitán, se lo puede matar")
	var v := sin_enjambre(pelea("verdad", "mision"))
	var otro: String = Game.side_ids(v, "planeta").filter(func(id): return id != "ibarra")[0]
	poner(v, otro, 24, 11)
	tirar(v, otro)
	poner(v, "robles", 24, 10)
	ok(Game.commands_at(v, de(v, "robles"), 24, 10).rematar.is_empty(), "si dijo la verdad, no")
	# se lo levanta, del bando que sea: no ataca y camina uno menos
	var c: Dictionary = Game.commands_at(v, de(v, "robles"), 24, 10)
	ok(c.cargar != null and str(c.cargar.quien) == otro, "se lo puede levantar aunque sea del otro lado")
	var antes: int = Game.mov_of(de(v, "robles"))
	Game.act_carry(v, de(v, "robles"), c.cargar)
	de(v, "robles").acted = false
	poner(v, "clara", 25, 10)
	ok(Game.commands_at(v, de(v, "robles"), 24, 10).attack.is_empty(), "con alguien en brazos no se pelea")
	ok(Game.mov_of(de(v, "robles")) == antes - 1, "y se camina uno menos")
	# en una sala está a salvo
	bicho(v, 24, 9)
	ok(not Game.exposed(v, de(v, otro)), "en brazos no lo alcanzan")
	poner(v, "robles", 16, 4)
	Game.act_drop(v, de(v, "robles"))
	bicho(v, de(v, otro).x + 1, de(v, otro).y)
	ok(Game.in_refuge(v, de(v, otro).x, de(v, otro).y) and not Game.exposed(v, de(v, otro)), "ni adentro de una sala: %s" % [[de(v, otro).x, de(v, otro).y]])
	# afuera, con un bicho al lado, aguanta tres turnos
	bicho(s, 25, 11)
	Game.end_phase(s)
	var mord := []
	for i in 3:
		s.phase = "enemy"
		mord.append_array(Game.end_phase(s))
	ok(mord.filter(func(e): return e.t == "mordido").map(func(e): return e.quedan) == [2, 1] and mord.any(func(e): return e.t == "die" and e.cause == "comido"), "con un bicho encima, al tercer turno muere: %s" % [mord.filter(func(e): return e.t in ["mordido", "die"])])
	ok(Game.murio(s, greta) and Game.fallen_box(s, greta) == null, "y ahí sí, murió")
	# al terminar, se levantan todos
	tirar(s, "maidana")
	tirar(s, "ibarra")
	ok(s.cayeron.size() == 2 and Game.on_map(de(s, "maidana")) and int(de(s, "maidana").hp) > 0 and s.cajas.is_empty(), "al terminar se ponen de pie: %s" % [s.cayeron])


# --- el que cae ya no pega ---

const LOS_DEMAS := ["maidana", "lucio", "robles", "noemi", "nico", "dante", "greta", "amparo", "clara", "duarte", "vera"]


# Cuántos golpes da id, en ev, después de haber caído.
static func golpes_de_un_caido(ev: Array, id: String) -> int:
	var cayo := false
	var n := 0
	for e in ev:
		if e.t == "cae" and str(e.id) == id: cayo = true
		elif e.t == "strike" and cayo and str(e.get("from", e.get("a", ""))) == id: n += 1
	return n


func _el_golpe_del_caido() -> void:
	# Ibarra con la vida justa, atacado o atacando: contra cualquiera, y con muchas semillas
	var malos := []
	var cayo := 0
	for quien in ["maidana", "robles", "quiroga", "greta", "noemi"]:
		for semilla in range(1, 13):
			for ataca in [true, false]:
				var s := sin_enjambre(pelea("verdad", "mision", null, semilla))
				var otro := poner(s, quien, 25, 11)
				otro.team = "player"
				var ib := poner(s, "ibarra", 24, 11)
				ib.hp = 1
				var antes: int = otro.hp
				var ev: Array = Game.act_attack(s, otro, ib) if ataca else Game.act_attack(s, ib, otro)
				if s.result == null: continue
				cayo += 1
				var de_mas := golpes_de_un_caido(ev, "ibarra")
				var pierde := 0
				for e in ev:
					if e.t == "cae" and str(e.id) == "ibarra": break
					if e.t == "strike" and e.hit and str(e.get("from", e.get("a", ""))) == "ibarra": pierde += int(e.dmg)
				if de_mas > 0 or otro.hp < antes - pierde: malos.append([quien, semilla, ataca, de_mas, antes, otro.hp])
				ok(Game.on_map(ib) and ib.hp > 0 and s.cayeron == ["ibarra"] and not s.has("enPelea"), "y cuando termina el ataque, lo levantan")
	ok(malos.is_empty() and cayo >= 60, "después de caer, Ibarra no da ningún golpe más (%d caídas): %s" % [cayo, malos.slice(0, 4)])
	# y con una carga: la explosión que lo baja no se corta a la mitad ni pega dos veces
	var s := sin_enjambre(pelea("verdad", "mision"))
	poner(s, "ibarra", 24, 11).hp = 1
	poner(s, "nico", 24, 10).hp = 1
	var am := poner(s, "amparo", 21, 11)
	am.team = "player"
	var ev: Array = Game.act_charge(s, am, 24, 11)
	ok(s.gana == "mision" and ev.filter(func(e): return e.t == "cae").size() == 2 and Game.on_map(de(s, "nico")) and s.cayeron.size() == 2, "una carga baja a los dos, y después se levantan los dos: %s" % [s.get("cayeron")])


# --- el señuelo ---

func _el_senuelo() -> void:
	# con alguien rociado, la otra mitad de la tripulación hace exactamente lo mismo; el enjambre, no
	var planes := 0
	var cambian := 0
	var bichos := 0
	for caso in [["verdad", "mision"], ["calla", "planeta"]]:
		for semilla in [1, 2]:
			var s := pelea(caso[0], caso[1], null, semilla)
			for vez in 6:
				if s.result != null: break
				juega(s, s.phase)
				if s.result != null: break
				Game.end_phase(s)
				for u in s.units.filter(func(o): return o.team in ["rival", "enemy"] and Game.on_map(o)):
					var antes := str(AI.plan_enemy(s, u))
					for x in s.units.filter(func(o): return o.team == "player" and Game.on_map(o)):
						x["senuelo"] = true
						var igual: bool = str(AI.plan_enemy(s, u)) == antes
						x.erase("senuelo")
						if u.team == "rival":
							planes += 1
							if not igual: cambian += 1
						elif not igual: bichos += 1
	ok(planes > 300 and cambian == 0, "el señuelo no le cambia nada a la tripulación: %d planes, cambian %d" % [planes, cambian])
	ok(bichos > 0, "y al enjambre sí: %d" % bichos)


# --- el duelo: a la mesa llegan solo dos ---

func _el_duelo() -> void:
	for respuesta in ["verdad", "calla"]:
		for bando in ["mision", "planeta"]:
			var s := pelea(respuesta, bando, legado(LOS_DEMAS))
			var q := de(s, "quiroga")
			var ib := de(s, "ibarra")
			ok(s.duelo and s.modo == ("timon" if respuesta == "verdad" else "boveda"), "con dos a bordo se pelea: %s" % s.modo)
			ok(q.team == ("player" if bando == "mision" else "rival") and ib.team == ("player" if bando == "planeta" else "rival"), "uno de cada lado, y el jugador elige")
			ok(Game.face_off(s, ["quiroga", "ibarra"]) and not Game.face_off(s, ["quiroga", "lucio"]), "cara a cara")
			sin_enjambre(s)
			# ni el timón ni la bóveda: hay que bajar al otro
			poner(s, "ibarra", 40, 8)
			ok(not Game.at_helm(s, ib, 40, 8), "el timón no termina nada mientras el otro esté en pie")
			for k in s.llaves: k.por = "ibarra"
			poner(s, "ibarra", 6, 8)
			ok(not Game.can_open_vault(s, ib, 6, 8), "la bóveda tampoco")
			# entre ellos, el mismo golpe contenido para los dos
			poner(s, "ibarra", 24, 11)
			poner(s, "quiroga", 25, 11)
			var n := {"q": Game.forecast(s, ib, q, 24, 11).out.dmg, "i": Game.forecast(s, q, ib, 25, 11).out.dmg}
			var todos: int = s.contenido[0]
			ok(todos == 65 and n.q > 1 and n.i > 1, "los dos se hacen daño: %s" % [n])
			var c: String = "ibarra" if bando == "mision" else "quiroga"
			tirar(s, c)
			ok(s.result == "victory" and s.gana == bando and s.cayeron == [c] and Game.on_map(de(s, c)), "gana el que queda en pie: %s/%s" % [s.gana, s.reason])
			ok(Game.who_enters(s).size() == (1 if respuesta == "calla" and bando == "mision" else 2), "y a la bóveda entran los que corresponde: %s" % [Game.who_enters(s)])
			# jugado solo, termina
			s = pelea(respuesta, bando, legado(LOS_DEMAS), 3)
			partida(s)
			ok(s.result != null and s.turn < 20, "el duelo termina: turno %d, %s/%s" % [s.turn, s.gana, s.reason])
	ok(not pelea("verdad", "mision").duelo and not pelea("calla", "mision", legado(LOS_DEMAS.filter(func(id): return id != "lucio"))).duelo, "con alguien más a bordo no es un duelo")


# --- el rescate: la tripulación que maneja la IA levanta a los suyos antes de volver a atacar ---

static func plan(s: Dictionary, id: String) -> Dictionary:
	return AI.plan_enemy(s, de(s, id))


static func accion(p: Dictionary) -> String:
	return str(p.action.type) if p.get("action") != null else ""


# Juega el turno de la otra mitad de la tripulación, y devuelve qué hizo cada uno.
static func turno_rival(s: Dictionary) -> Dictionary:
	var que := {}
	var vueltas := 0
	while s.result == null and vueltas < 40:
		vueltas += 1
		var orden: Array = AI.ai_order(s, "rival")
		if orden.is_empty(): break
		var u: Dictionary = orden[0]
		var p: Dictionary = AI.plan_enemy(s, u)
		Game.move_unit(s, u, p.x, p.y, p.path)
		Game.act_plan(s, u, p.get("action"))
		if accion(p) != "" or not que.has(str(u.id)): que[str(u.id)] = accion(p)
	return que


# Solo esos, del lado de la IA; los del jugador, lejos y en una punta.
static func apartar(s: Dictionary, rivales: Array) -> void:
	s.units = s.units.filter(func(u): return u.team != "rival" or rivales.has(str(u.id)) or str(u.id) in [s.contra, s.manda])
	var i := 0
	for u in s.units.filter(func(o): return o.team == "player"):
		u.x = 37 + i % 5
		u.y = 4 + i / 5
		i += 1


func _el_rescate() -> void:
	# quien lo tiene más cerca va a levantarlo, aunque haya a quién pegarle
	var s := sin_enjambre(pelea("verdad", "mision"))
	apartar(s, ["nico", "clara", "duarte"])
	poner(s, "nico", 22, 7)
	tirar(s, "nico")
	poner(s, "duarte", 21, 9)
	poner(s, "clara", 27, 11)
	poner(s, "ibarra", 18, 8)
	poner(s, "maidana", 21, 10)
	s.phase = "rival"
	var p := plan(s, "duarte")
	ok(accion(p) == "levantar" and str(p.action.quien) == "nico", "Duarte levanta a Nico, con Maidana al lado: %s" % [p])
	ok(accion(plan(s, "ibarra")) != "levantar" and accion(plan(s, "clara")) != "levantar", "y va uno solo")
	# después lo lleva a una sala, y recién ahí vuelve a pelear
	turno_rival(s)
	ok(de(s, "duarte").has("carga") and str(Game.crate_of(s, de(s, "duarte")).quien) == "nico", "lo tiene en brazos")
	poner(s, "maidana", 38, 4)
	var turnos := 0
	while de(s, "duarte").has("carga") and turnos < 8:
		turnos += 1
		for u in s.units: u.acted = false
		var que := turno_rival(s)
		ok(que.duarte in ["", "dejar"], "con él en brazos no hace otra cosa: %s" % [que])
	ok(Game.in_refuge(s, de(s, "nico").x, de(s, "nico").y) and turnos <= 4, "lo deja adentro de una sala, en %d turnos: %s" % [turnos, [de(s, "nico").x, de(s, "nico").y]])
	poner(s, "duarte", 24, 11)
	poner(s, "maidana", 25, 11)
	ok(accion(plan(s, "duarte")) == "attack", "y vuelve a atacar")

	# mientras hay alguien en el suelo, los demás no avanzan
	s = sin_enjambre(pelea("verdad", "mision"))
	apartar(s, ["nico", "clara", "duarte"])
	poner(s, "nico", 20, 8)
	poner(s, "duarte", 19, 8)
	poner(s, "clara", 22, 11)
	poner(s, "ibarra", 18, 8)
	s.phase = "rival"
	var va := plan(s, "clara")
	tirar(s, "nico")
	var queda := plan(s, "clara")
	ok(va.x > 22 and queda.x <= 22, "Clara iba para el puente, y se queda cerca de Nico: %s, %s" % [[va.x, va.y], [queda.x, queda.y]])
	# quien los encabeza no lo carga si hay otro; si no queda nadie, sí
	poner(s, "ibarra", 21, 8)
	ok(accion(plan(s, "ibarra")) != "levantar", "Ibarra no lo levanta si hay otro")
	s.units = s.units.filter(func(u): return not str(u.id) in ["clara", "duarte"])
	p = plan(s, "ibarra")
	ok(accion(p) == "levantar", "si no queda nadie más, lo levanta él: %s" % [p])
	# un caído del otro lado no es asunto suyo, ni uno que ya está en una sala
	s = sin_enjambre(pelea("verdad", "mision"))
	apartar(s, ["clara", "duarte", "nico"])
	poner(s, "greta", 22, 8)
	tirar(s, "greta")
	poner(s, "nico", 16, 4)
	tirar(s, "nico")
	poner(s, "duarte", 21, 8)
	s.phase = "rival"
	ok(accion(plan(s, "duarte")) != "levantar", "a los del otro bando no los va a buscar, ni a quien ya está a salvo")
	# con la compuerta cerrada, la abre antes de cargarlo
	s = sin_enjambre(pelea("verdad", "mision"))
	apartar(s, ["nico", "duarte"])
	for cierra in [["popa", 14, 7], ["abajoPopa", 8, 14]]:
		Game.act_door(s, poner(s, "duarte", cierra[1], cierra[2]), s.doors.filter(func(d): return d.id == cierra[0])[0])
	poner(s, "nico", 10, 9)
	tirar(s, "nico")
	poner(s, "duarte", 16, 8)
	poner(s, "ibarra", 19, 8)
	s.phase = "rival"
	turnos = 0
	while not Game.in_refuge(s, de(s, "nico").x, de(s, "nico").y) and turnos < 12 and s.result == null:
		turnos += 1
		for u in s.units: u.acted = false
		turno_rival(s)
	ok(Game.in_refuge(s, de(s, "nico").x, de(s, "nico").y) and Game.door_at(s, 13, 7).open, "detrás de una compuerta cerrada: la abre, lo carga y lo lleva, en %d turnos" % turnos)
	# sin ninguna sala en pie, no hay adónde llevarlo: siguen peleando
	s = sin_enjambre(pelea("verdad", "mision", legado([], {}, {"salas_sueltas": [], "salas_mordidas": ["carga", "taller", "despensa", "dormitorio", "enfermeria", "comedor"]})))
	apartar(s, ["nico", "duarte"])
	ok(Game.refuge_tiles(s).is_empty(), "sin salas no hay refugio")
	poner(s, "nico", 22, 8)
	tirar(s, "nico")
	poner(s, "duarte", 21, 8)
	s.phase = "rival"
	ok(accion(plan(s, "duarte")) != "levantar", "sin sala, no lo levanta")


# --- el enjambre ---

func _el_enjambre() -> void:
	var s := pelea("verdad", "mision")
	var n: int = s.units.filter(func(u): return u.team == "enemy").size()
	ok(n == int(s.enjambre.cuantos) and n == 6, "está desde el principio: %d" % n)
	s.units = s.units.filter(func(u): return u.team != "enemy" or u.x < 10)
	s.phase = "enemy"
	var ev: Array = Game.end_phase(s)
	ok(s.units.filter(func(u): return u.team == "enemy" and Game.on_map(u)).size() == 6 and evento(ev, "spawn") != null, "y por cada uno que cae entra otro")
	ok(Game.walkable(s, evento(ev, "spawn").x, evento(ev, "spawn").y), "por donde se puede entrar")
	ok(nueva(1, legado(["ibarra", "robles", "noemi", "nico", "dante", "greta", "amparo", "clara", "duarte", "vera"])).units.filter(func(u): return u.team == "enemy").size() < 6, "con poca gente son menos")
	# ataca al que tenga más cerca, sea de quien sea
	var t := sin_enjambre(pelea("verdad", "mision"))
	poner(t, "quiroga", 30, 8)
	for id in TODOS: if id != "ibarra": poner(t, id, 36 + TODOS.find(id) % 5, 4 + TODOS.find(id) / 5)
	poner(t, "ibarra", 24, 11)
	var b := bicho(t, 24, 10)
	t.phase = "enemy"
	var plan: Dictionary = AI.plan_enemy(t, b)
	ok(plan.get("action") != null and plan.action.target == "ibarra", "ataca a quien tenga al lado, aunque sea del otro bando: %s" % [plan])
	t.phase = "rival"
	ok(not Game.friendly(de(t, "ibarra"), b), "y los del otro bando también son su presa")
	# las compuertas lo frenan dos turnos
	t = sin_enjambre(pelea("verdad", "mision"))
	poner(t, "greta", 14, 8)
	var d: Dictionary = Game.hand_doors(t, de(t, "greta"), 14, 8)[0]
	Game.act_door(t, de(t, "greta"), d)
	ok(not d.open and not Game.walkable(t, 13, 8), "la compuerta se cierra a mano")
	bicho(t, 12, 8)
	var rompe := []
	for i in 2:
		t.phase = "enemy"
		rompe.append_array(Game.end_phase(t))
	ok(evento(rompe, "muerden") != null and d.stuck and evento(rompe, "door").rota, "y el enjambre la rompe en dos turnos")


# --- adentro de la bóveda ---

func _la_boveda() -> void:
	# la verdad: entran todos
	var s := sin_enjambre(pelea("verdad", "mision"))
	tirar(s, "ibarra")
	Game.decidir(s, Data.chapter(CAPITULO), "destino", "perdona")
	Game.enter_vault(s)
	ok(Game.in_vault(s) and s.result == null and s.units.filter(func(u): return Game.on_map(u)).size() == Game.crew(s).size(), "se entra, y entran todos")
	ok(s.units.all(func(u): return not Game.on_map(u) or Game.walkable(s, u.x, u.y)) and str(s.units.filter(func(u): return Game.on_map(u))).length() > 0, "parados donde se puede")
	ok(s.w != 44 and s.tiles.size() == s.h, "es otro mapa: %dx%d" % [s.w, s.h])
	var antes: int = s.turn
	Game.end_phase(s)
	ok(s.turn == antes and s.phase == "player", "ahí no pasan los turnos")
	# a todo lo que hay se llega caminando
	var u: Dictionary = de(s, "quiroga")
	var vistas := {}
	var cola := [[u.x, u.y]]
	vistas[Game.key(u.x, u.y)] = true
	while not cola.is_empty():
		var p: Array = cola.pop_front()
		for q in [[1, 0], [-1, 0], [0, 1], [0, -1]]:
			var x: int = p[0] + q[0]
			var y: int = p[1] + q[1]
			if Game.in_map(s, x, y) and Game.walkable(s, x, y) and not vistas.has(Game.key(x, y)):
				vistas[Game.key(x, y)] = true
				cola.append([x, y])
	for m in s.adentro.mira:
		ok(vistas.keys().any(func(k): return Game.things_near(s, Game.key_x(k), Game.key_y(k)).any(func(o): return o.id == m.id)), "se llega a %s" % m.name)
	var placa: Dictionary = s.adentro.mira[0]
	Game.act_look(s, u, placa)
	ok(s.mirados == [placa.id] and s.result == null, "se mira una vez cada cosa")
	var baliza: Dictionary = s.adentro.mira.filter(func(m): return m.get("fin", false))[0]
	var ev: Array = Game.act_look(s, u, baliza)
	ok(s.result == "victory" and evento(ev, "bandos") != null, "con la baliza termina, con todos alrededor")
	# se calló, y ganó: entra solo
	s = sin_enjambre(pelea("calla", "mision"))
	tirar(s, "ibarra")
	Game.decidir(s, Data.chapter(CAPITULO), "destino", "encierra")
	ok(Game.who_enters(s) == ["quiroga"], "si se calló y ganó, entra solo: %s" % [Game.who_enters(s)])
	Game.enter_vault(s)
	ok(s.units.filter(func(o): return Game.on_map(o)).size() == 1 and Game.crew(s).size() == 12, "y los demás siguen vivos, en la nave")
	# ganan los otros: todos ven lo que hay, y el capitán también
	s = sin_enjambre(pelea("calla", "planeta"))
	for id in Game.side_ids(s, "mision"): tirar(s, id)
	ok(s.gana == "planeta" and Game.who_enters(s)[0] == "ibarra" and Game.who_enters(s).has("quiroga"), "si ganan los otros, entran todos")


# --- lo que pasa al capítulo que sigue ---

func _lo_que_queda() -> void:
	var c := Data.chapter(CAPITULO)
	var s := sin_enjambre(pelea("calla", "mision"))
	tirar(s, "ibarra")
	Game.decidir(s, c, "destino", "espacio")
	var l: Dictionary = Game.legado(s)
	ok(l.de == "motin" and l.motin.gana == "mision" and l.caidos.any(func(x): return x.id == "ibarra" and x.get("ejecutado", false)) and not l.tripulacion.has("ibarra"), "a quien se lanza al espacio no vuelve: %s" % [l.caidos])
	s = sin_enjambre(pelea("verdad", "mision"))
	tirar(s, "ibarra")
	Game.decidir(s, c, "destino", "encierra")
	l = Game.legado(s)
	ok(l.presos.size() == 1 and l.presos[0].id == "ibarra" and not l.tripulacion.has("ibarra"), "el preso queda aparte")
	s = sin_enjambre(pelea("verdad", "planeta"))
	poner(s, "ibarra", 40, 8)
	Game.act_helm(s, de(s, "ibarra"))
	Game.decidir(s, c, "destino", "baliza")
	l = Game.legado(s)
	ok(l.motin.gana == "planeta" and l.motin.baliza[0] == "quiroga" and l.motin.baliza.has("maidana") and l.motin.reparto.nico == "planeta", "quiénes se quedan con la baliza: %s" % [l.motin.baliza])
	ok(JSON.parse_string(JSON.stringify(l)) != null, "y se puede guardar")


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0 and args[0] == "medir":
		var ver := -1
		var parte := ""
		for a in args:
			if a.begins_with("ver="): ver = int(a.substr(4))
			if a.begins_with("parte="): parte = a.substr(6)
		medir(int(args[1]) if args.size() > 1 else 4, ver, parte)
		quit(0)
		return
	_quien_con_quien()
	_la_pelea()
	_los_caidos()
	_el_golpe_del_caido()
	_el_senuelo()
	_el_duelo()
	_el_rescate()
	_el_enjambre()
	_la_boveda()
	_lo_que_queda()
	print("motin: %d comprobaciones, %d fallas" % [pruebas, fallas])
	quit(1 if fallas > 0 else 0)
