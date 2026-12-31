extends SceneTree
# La sala de popa (campaña de la nave, capítulo 1). Primero comprueba las reglas propias
# del nivel: el desnivel, la lanza que atraviesa, sellar, la racha, el enjambre que entra
# y los tres finales. Después lo juega muchas veces con un jugador automático sencillo,
# para medir la dificultad. El jugador automático avanza en grupo, rota la punta (adelante
# va el más entero), y el herido se aleja del enjambre, se arrima a sus compañeros y busca
# a la médica, que sale a su encuentro para curarlo. No planea más de un turno.
#
#   godot --headless --path godot --script res://tests/popa.gd -- [partidas] [ver]
#
# «ver» imprime la primera partida turno por turno.

const Data = preload("res://src/data/data.gd")
const Game = preload("res://src/core/game.gd")
const AI = preload("res://src/core/ai.gd")

const CAPITULO := "chapter_nave1"
const TOPE := 40                               # turnos antes de dar la partida por trabada
const ORDEN := ["quiroga", "ibarra", "nico", "maidana", "greta", "noemi"]
const SIGLAS := {"quiroga": "Q", "ibarra": "I", "nico": "N", "maidana": "A", "greta": "G", "noemi": "O"}

var fallas := 0
var pruebas := 0


func ok(cond: bool, que: String) -> void:
	pruebas += 1
	if not cond:
		fallas += 1
		print("  FALLA: " + que)


static func nueva(semilla: int = 1) -> Dictionary:
	return Game.create_game(Data.chapter(CAPITULO), semilla)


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


# Saca al enjambre del tablero sin pasar por las reglas, y deja n bichos donde se pida.
static func solo(s: Dictionary, donde: Array) -> Array:
	var lista := enjambre(s)
	for i in range(lista.size()):
		var e: Dictionary = lista[i]
		if i < donde.size():
			e.x = donde[i][0]
			e.y = donde[i][1]
		else:
			e.alive = false
	return lista.slice(0, donde.size())


# ---------- las reglas ----------

func reglas() -> void:
	var s := nueva()
	ok(s.w == 15 and s.h == 15, "el mapa mide 15 x 15")
	ok(s.get("kind") == "brecha" and s.breaches.size() == 4, "cuatro aberturas")
	ok(enjambre(s).size() == 7, "siete del enjambre al empezar")
	ok(Game.pending_units(s, "player").size() == 6, "seis tripulantes")
	ok(Game.gust_in(s) == 2, "la racha sopla al final del turno 3")
	for b in s.breaches:
		ok(s.tiles[b.y][b.x] == "B", "abertura %d sobre una casilla de abertura" % b.id)
		ok(Game._free_near(s, b) != null, "abertura %d con sitio por donde entrar" % b.id)

	# desnivel: del foso a la pasarela no se pega cuerpo a cuerpo, pero sí se dispara
	s = nueva()
	solo(s, [[2, 5]])
	var nico := poner(s, "nico", 3, 5)
	var noemi := poner(s, "noemi", 4, 5)
	ok(not Game.can_hit(s, nico, 3, 5, 2, 5), "la espada no llega del foso a la pasarela")
	ok(Game.can_hit(s, noemi, 4, 5, 2, 5), "la pistola sí, a dos casillas")
	ok(Game.can_hit(s, noemi, 3, 5, 2, 5), "y a una, aunque haya desnivel")
	ok(Game.targets_from(s, nico, 3, 5).is_empty(), "sin blancos para la espada desde el foso")
	ok(Game.can_hit(s, nico, 2, 4, 2, 5), "en la misma pasarela sí llega")

	# la lanza que atraviesa: dos en fila, al segundo la mitad
	s = nueva()
	var par := solo(s, [[8, 5], [9, 5]])
	var maidana := poner(s, "maidana", 7, 5)
	poner(s, "nico", 3, 12)
	var f := Game.forecast(s, maidana, par[0])
	ok(f.out != null and f.out.dmg == 14, "al primero le quita 14 (le quita %s)" % [f.out])
	ok(f.also.size() == 1 and f.also[0].st.dmg == 7 and is_same(f.also[0].u, par[1]), "al segundo, la mitad")
	ok(f.back != null, "el de al lado contesta")
	f = Game.forecast(s, maidana, par[1])
	ok(f.back == null, "el de dos casillas no llega a contestar")
	ok(Game.targets_from(s, maidana, 7, 5).size() == 2, "los dos son blanco")
	ok(Game.targets_from(s, maidana, 7, 4).is_empty(), "en diagonal no llega")
	var ev := Game.act_attack(s, maidana, par[0])
	var golpes := 0
	for e in ev:
		if e.t == "strike" and e.from == "maidana": golpes += 1
	ok(golpes == 2, "dos golpes de un solo lanzazo")
	# con un compañero en medio, lo golpea a él primero
	s = nueva()
	par = solo(s, [[9, 5]])
	maidana = poner(s, "maidana", 7, 5)
	nico = poner(s, "nico", 8, 5)
	f = Game.forecast(s, maidana, par[0])
	ok(f.also.size() == 1 and is_same(f.also[0].u, nico) and f.also[0].st.dmg > 0, "un compañero en medio recibe el lanzazo")
	ok(f.out.dmg == 7, "y al bicho de atrás le llega la mitad")
	# al contraatacar, el mismo lanzazo: a quien lo ataca y a quien esté detrás, sea quien sea
	s = nueva()
	par = solo(s, [[8, 5], [9, 5]])
	maidana = poner(s, "maidana", 7, 5)
	poner(s, "nico", 3, 12)
	f = Game.forecast(s, par[0], maidana)
	ok(f.back.dmg == 14 and f.behind.size() == 2 and is_same(f.behind[1].u, par[1]) and f.behind[1].st.dmg == 7, "la respuesta le da al que ataca y, a la mitad, al de atrás: %s" % [f.behind.map(func(g): return [g.u.id, g.st.dmg])])
	f = Game.forecast(s, par[0], maidana, 7, 4)
	ok(f.behind.size() == 1 and is_same(f.behind[0].u, par[0]), "el pronóstico lo cuenta desde donde va a atacar")
	var xp0: int = int(maidana.xp) + 100 * int(maidana.lvl)
	for i in 60:                                    # con distinta suerte, hasta que entren los dos golpes
		for u in [par[0], par[1], maidana]:
			u.hp = u.maxhp
		ev = Game.act_attack(s, par[0], maidana)
		if ev.filter(func(e): return e.t == "strike" and e.from == "maidana" and e.hit).size() == 2: break
	var suyos: Array = ev.filter(func(e): return e.t == "strike" and e.from == "maidana").map(func(e): return e.to)
	ok(suyos.slice(0, 2) == [par[0].id, par[1].id], "contesta y les da a los dos: %s" % [suyos])
	ok(par[0].hp < par[0].maxhp and par[1].hp < par[1].maxhp, "y los lastima")
	ok(int(maidana.xp) + 100 * int(maidana.lvl) > xp0, "y junta experiencia")
	s = nueva()
	par = solo(s, [[8, 5]])
	maidana = poner(s, "maidana", 7, 5)
	nico = poner(s, "nico", 9, 5)
	var herido := false
	for i in 60:
		for u in [par[0], nico, maidana]:
			u.hp = u.maxhp
		Game.act_attack(s, par[0], maidana)
		if nico.hp < nico.maxhp: herido = true
	ok(herido, "si detrás hay un compañero, también lo golpea")
	maidana.skills = ["linea3"]
	nico.x = 10
	ok(Game.forecast(s, par[0], maidana).behind.size() == 2, "con Línea de tres, contesta a tres casillas")
	maidana.skills = ["tiroLimpio"]
	nico.x = 9
	ok(Game.forecast(s, par[0], maidana).behind.size() == 1, "y con Tiro limpio, a los suyos no los toca")
	# un mamparo o un escalón cortan la línea
	s = nueva()
	par = solo(s, [[6, 4]])
	maidana = poner(s, "maidana", 4, 5)
	ok(Game.targets_from(s, maidana, 4, 4).is_empty(), "la maquinaria tapa el lanzazo")

	# la racha: arrastra a quien no pisa rejilla, y a quien está pegado a la abertura lo saca
	s = nueva()
	par = solo(s, [[1, 7]])
	var quiroga := poner(s, "quiroga", 1, 8)
	var ibarra := poner(s, "ibarra", 2, 7)
	var greta := poner(s, "greta", 5, 3)
	ok(Game.gust_pull(s, quiroga).out, "pegado a la abertura sobre panel liso: sale despedido")
	ok(Game.gust_pull(s, ibarra) == null, "sobre un anclaje no lo mueve")
	ok(Game.gust_pull(s, par[0]) == null, "al enjambre no lo mueve")
	var tiron = Game.gust_pull(s, greta, 7, 8)
	ok(tiron != null and not tiron.out and absi(tiron.x - 7) + absi(tiron.y - 8) == 4, "en medio de la sala la arrastra cuatro casillas")
	ok(Game.gust_pull(s, greta, 7, 3) == null, "el anclaje del foso también agarra")
	ok(Game.gust_pull(s, greta, 1, 9).out, "un bicho en medio no salva de la succión")
	ok(Game.suction_at(s, 4, 9) == null and Game.gust_pull(s, greta, 4, 9).out, "a quien el arrastre mete en la zona de succión lo saca en esa misma racha")
	ok(Game.gust_pull(s, greta).out, "desde el foso, también")
	# un compañero en el camino la frena... mientras se quede ahí
	var s2 := nueva()
	for u in s2.units:
		if u.team == "enemy": u.alive = false
	var freno := poner(s2, "nico", 5, 1)
	var atras := poner(s2, "maidana", 4, 1)
	ok(Game.gust_pull(s2, atras) == null, "con un compañero en el camino, la racha no la mueve")
	var sin_freno = Game.gust_pull(s2, atras, null, null, true)
	ok(sin_freno != null and sin_freno.out, "pero si el compañero se corre, la saca de la nave: el aviso lo cuenta")
	ok(freno.x == 5 and atras.x == 4, "y preguntar no mueve a nadie")
	ok(Game.suction_tiles(s).size() == 16, "dieciséis casillas de succión, cuatro por abertura (%d)" % Game.suction_tiles(s).size())
	s.turn = 3
	s.phase = "enemy"
	ev = Game.end_phase(s)
	var tipos := []
	for e in ev: tipos.append(e.t)
	ok(tipos.has("gust") and tipos.has("drag"), "al final del turno 3 sopla")
	ok(not quiroga.alive, "y Quiroga sale de la nave")
	ok(par[0].x == 1 and par[0].y == 7, "el bicho sigue en su sitio")
	ok(s.turn == 4 and s.phase == "player", "y empieza el turno 4")
	ok(Game.gust_in(s) == 2, "la próxima, al final del turno 6")

	# el enjambre entra por las aberturas abiertas, una vez cada dos turnos
	s = nueva()
	solo(s, [])
	s.phase = "enemy"
	ev = Game.end_phase(s)                     # final del turno 1
	var nacen := []
	for e in ev:
		if e.t == "spawn": nacen.append(e.breach)
	ok(nacen == [1, 3], "al final del turno 1 entran por las aberturas 1 y 3 (%s)" % [nacen])
	s.phase = "enemy"
	ev = Game.end_phase(s)
	nacen = []
	for e in ev:
		if e.t == "spawn": nacen.append(e.breach)
	ok(nacen == [0, 2], "al final del turno 2, por la 0 y la 2 (%s)" % [nacen])
	ok(enjambre(s).size() == 4, "cuatro bichos nuevos en el tablero")

	# sellar: solo la ingeniera, desde al lado; la grande lleva dos turnos
	s = nueva()
	solo(s, [])
	greta = poner(s, "greta", 1, 8)
	quiroga = poner(s, "quiroga", 1, 2)
	ok(Game.commands_at(s, greta).seal.size() == 1, "Greta puede sellar la abertura de al lado")
	ok(Game.commands_at(s, quiroga).seal.is_empty(), "el capitán no")
	ev = Game.act_seal(s, greta, Game.commands_at(s, greta).seal[0])
	ok(ev[0].closed and s.tiles[8][0] == "b" and not s.breaches[0].open, "queda sellada")
	ok(Game.spawn_in(s, s.breaches[0]) == -1, "y por ahí no entra nadie más")
	greta = poner(s, "greta", 7, 1)
	ev = Game.act_seal(s, greta, s.breaches[3])
	ok(not ev[0].closed and s.breaches[3].open and s.breaches[3].done == 1, "la grande, a medias")
	ev = Game.act_seal(s, greta, s.breaches[3])
	ok(ev[0].closed, "y al segundo turno, sellada")

	# victoria: todo sellado y la sala limpia
	s = nueva()
	par = solo(s, [[5, 5]])
	greta = Game.unit_by_id(s, "greta")
	for b in s.breaches: Game.act_seal(s, greta, b)
	Game.act_seal(s, greta, s.breaches[3])
	ok(s.result == null, "con un bicho adentro todavía no se gana")
	ev = []
	Game._kill(s, par[0], ev, "combat")
	ok(s.result == "victory", "sellado y limpio: victoria")

	# sin Greta, Nico toma el soplete y sella a mitad de ritmo; sin los dos, a retirarse
	s = nueva()
	greta = Game.unit_by_id(s, "greta")
	nico = Game.unit_by_id(s, "nico")
	ok(nico.cls == "grumete" and nico.weapon == "espada" and nico.str < Game.unit_by_id(s, "greta").str, "Nico empieza de grumete, con espada y más flojo que nadie")
	Game.act_seal(s, greta, s.breaches[3])
	ev = []
	Game._kill(s, greta, ev, "combat")
	ok(nico.cls == "relevo" and nico.weapon == "soplete" and Game.class_of(nico).get("seals", false), "si cae Greta, Nico deja la espada y toma el soplete")
	ok(ev.any(func(e): return e.t == "relief") and not s.flags.get("mustFlee", false) and s.result == null, "y la sala sigue en juego")
	ok(s.breaches[0].need == 2 and s.breaches[3].need == 4 and s.breaches[3].done == 2, "le lleva el doble: dos pasadas las chicas y cuatro la grande, y lo ya hecho vale")
	nico = poner(s, "nico", 1, 8)
	ok(Game.commands_at(s, nico, 1, 8).seal.size() == 1, "sella desde la casilla de al lado, como Greta")
	ev = Game.act_seal(s, nico, s.breaches[0])
	ok(not ev[0].closed and s.breaches[0].open, "una pasada suya no alcanza")
	ev = Game.act_seal(s, nico, s.breaches[0])
	ok(ev[0].closed and not s.breaches[0].open, "con la segunda queda sellada")
	ev = []
	Game._kill(s, nico, ev, "combat")
	ok(s.flags.get("mustFlee", false) and s.result == null and not ev.any(func(e): return e.t == "relief"), "si cae también Nico no hay otro relevo: a retirarse")
	for id in ORDEN:
		var u = Game.unit_by_id(s, id)
		if u.alive: Game.act_escape(s, u)
	ok(s.result == "retreat" and s.reason == "sin_ingeniera", "y la sala se pierde (%s, %s)" % [s.result, s.reason])

	# el casco cede: si la abertura del fondo sigue abierta al llegar el turno, se ensancha
	s = nueva()
	ok(Game.widen_in(s) == 19 and s.breaches.size() == 4 and s.spawn.max == 9, "la abertura del fondo cede en el turno 20")
	var antes_zona := Game.suction_tiles(s).size()
	var bichos_antes := 0
	for u in s.units:
		if u.team == "enemy" and Game.on_map(u): bichos_antes += 1
	s.turn = 19
	s.phase = "enemy"
	ev = Game.end_phase(s)
	ok(s.turn == 20 and ev.any(func(e): return e.t == "widen") and s.breaches.size() == 6, "llegado el turno, se abren dos casillas más")
	ok(Game.tile_at(s, 6, 0) == "B" and Game.tile_at(s, 8, 0) == "B" and Game.open_breaches(s).size() == 6, "queda de tres de ancho")
	ok(s.spawn.max == 16 and Game.widen_in(s) == -1, "entra más enjambre, y no vuelve a ceder")
	var perfos := []
	for u in s.units:
		if u.team == "enemy" and Game.on_map(u) and u.cls == "perforador" and u.id != "perforador": perfos.append(u)
	ok(perfos.size() == 2 and perfos.all(func(u): return u.y == 1 and absi(u.x - 7) <= 2 and u.ai == "hunt") and perfos[0].x < 7 and perfos[1].x > 7, "entran dos perforadores, uno por cada casilla nueva, y salen a cazar")
	ok(Game.reach_of(s, s.breaches[3]) == 3 and Game.drag_of(s, s.breaches[4]) == 6 and Game.reach_of(s, s.breaches[0]) == 2 and Game.drag_of(s, s.breaches[0]) == 4, "el boquete tira más fuerte y más lejos; las otras aberturas, como siempre")
	ok(Game.suction_tiles(s).size() > antes_zona, "la zona de la que saca de la nave crece")
	var lejos := poner(s, "maidana", 7, 6)
	var jalon = Game.gust_pull(s, lejos)
	ok(jalon != null and jalon.out, "desde seis casillas, el boquete ya saca de la nave")
	greta = poner(s, "greta", 6, 1)
	ok(Game.commands_at(s, greta, 6, 1).seal.size() >= 1, "las casillas nuevas también se sellan")
	s = nueva()
	greta = Game.unit_by_id(s, "greta")
	Game.act_seal(s, greta, s.breaches[3])
	Game.act_seal(s, greta, s.breaches[3])
	s.turn = 19
	s.phase = "enemy"
	ev = Game.end_phase(s)
	ok(Game.widen_in(s) == -1 and s.breaches.size() == 4 and not ev.any(func(e): return e.t == "widen"), "con la del fondo sellada a tiempo, el casco no cede")

	# retirada por decisión propia
	s = nueva()
	for id in ORDEN: Game.act_escape(s, Game.unit_by_id(s, id))
	ok(s.result == "retreat" and s.reason == "retirada", "se retiran todos: sala perdida")

	# nadie en pie
	s = nueva()
	ev = []
	for id in ORDEN: Game._kill(s, Game.unit_by_id(s, id), ev, "combat")
	ok(s.result == "defeat", "sin tripulación: derrota")

	# el jugador automático: un herido se aleja del enjambre, se arrima a los suyos y busca a la médica
	s = nueva()
	var bicho: Dictionary = solo(s, [[7, 5]])[0]
	quiroga = poner(s, "quiroga", 7, 6)
	quiroga.hp = 8
	noemi = poner(s, "noemi", 5, 9)
	poner(s, "ibarra", 6, 9)
	ok(_herido(quiroga) and not _herido(noemi), "con 8 de 26 PV el capitán cuenta como herido")
	var d_bicho := absi(bicho.x - quiroga.x) + absi(bicho.y - quiroga.y)
	var d_medica := absi(noemi.x - quiroga.x) + absi(noemi.y - quiroga.y)
	var d_suyos := _solo(s, quiroga, quiroga.x, quiroga.y)
	_replegar(s, quiroga, AI.build_threat(s))
	ok(absi(bicho.x - quiroga.x) + absi(bicho.y - quiroga.y) > d_bicho, "el herido se aleja del enjambre")
	ok(_solo(s, quiroga, quiroga.x, quiroga.y) < d_suyos, "se arrima a sus compañeros")
	ok(absi(noemi.x - quiroga.x) + absi(noemi.y - quiroga.y) < d_medica, "y va hacia la médica")
	ok(quiroga.acted and quiroga.hp == 8, "sin pegar: no se expone a un contragolpe")
	_curar(s, noemi, [], AI.build_threat(s), null)
	ok(quiroga.hp > 8, "y la médica lo cura (queda en %d)" % quiroga.hp)
	# la médica sale a buscar al herido que no alcanza
	s = nueva()
	solo(s, [[7, 1]])
	quiroga = poner(s, "quiroga", 7, 5)
	quiroga.hp = 8
	noemi = Game.unit_by_id(s, "noemi")
	d_medica = absi(noemi.x - quiroga.x) + absi(noemi.y - quiroga.y)
	_curar(s, noemi, [], AI.build_threat(s), null)
	ok(quiroga.hp == 8 and absi(noemi.x - quiroga.x) + absi(noemi.y - quiroga.y) < d_medica, "si no lo alcanza, la médica va a su encuentro")


# ---------- el jugador automático ----------

static func _paradas(s: Dictionary, u: Dictionary) -> Array:
	var occ := Game.occupancy(s)
	var reach := Game.reachable(s, u, occ)
	var out := []
	for n in reach.values():
		if Game.can_stop(occ, u, n.x, n.y): out.append(n)
	return out


# Lo que cuesta terminar el turno en (x, y) por la racha. Si sopla al final de este: salir
# despedida no tiene precio, y que la arrastre cuesta un poco. Si sopla al final del que
# viene: quedar donde ya no llega a ningún anclaje es dejarla a su suerte.
static func _racha(s: Dictionary, u: Dictionary, x: int, y: int) -> float:
	var falta := Game.gust_in(s)
	if falta == 1:
		return 6.0 if int(ANCLAS.get(Game.key(x, y), 99)) > int(u.mov) else 0.0
	if falta != 0: return 0.0
	var p = Game.gust_pull(s, u, x, y)
	var q = Game.gust_pull(s, u, x, y, true)                # y si los que hoy la frenan se corren
	if p == null and q == null: return 0.0
	return 1000.0 if (p != null and p.out) or (q != null and q.out) else 1.5


# A cuántas casillas de (x, y) queda el compañero más cercano de u (99 si no queda ninguno).
static func _solo(s: Dictionary, u: Dictionary, x: int, y: int) -> int:
	var cerca := 99
	for o in s.units:
		if o.team != "enemy" and Game.on_map(o) and o.id != u.id:
			cerca = mini(cerca, absi(o.x - x) + absi(o.y - y))
	return cerca


# Con 40% de la vida o menos, la pieza deja de pelear y se retira.
static func _herido(u: Dictionary) -> bool:
	return u.hp * 5 <= u.maxhp * 2


# Lo que cuesta terminar el turno en (x, y): el daño que puede recibir ahí (pesa más cuanto
# más herida está), pararse junto a una abertura y adelantarse sola. El grupo avanza junto:
# cada casilla de más que se aleja del compañero más cercano, a partir de la segunda, cuenta.
static func _riesgo(s: Dictionary, threat: Array, u: Dictionary, x: int, y: int) -> float:
	var a := AI.threat_at(s, threat, u, x, y)
	var herida := 1.0 - float(u.hp) / float(u.maxhp)
	var r := a * (0.5 + herida) + (20.0 if a >= u.hp else 0.0)
	if not _sella(u):                          # el puesto desde donde se sella es de quien sella
		for b in Game.open_breaches(s):
			if absi(b.x - x) + absi(b.y - y) == 1: r += 3.0
	if JUNTOS > 0.0:
		var cerca := _solo(s, u, x, y)
		if cerca < 99: r += JUNTOS * maxf(0.0, cerca - 2.0)
	return r


static func _acercar(s: Dictionary, u: Dictionary, metas: Array, threat: Array) -> void:
	var field := Game.distance_field(s, metas)
	var mejor = null
	for n in _paradas(s, u):
		var d: int = field.get(Game.key(n.x, n.y), 99)
		var sc: float = -float(d) - _riesgo(s, threat, u, n.x, n.y) - _racha(s, u, n.x, n.y) - n.cost * 0.01
		if mejor == null or sc > mejor.sc: mejor = {"sc": sc, "n": n}
	if mejor != null: Game.move_unit(s, u, mejor.n.x, mejor.n.y)
	Game.act_wait(s, u)


# El mejor ataque de u, o null: { sc, n, t }.
static func _mejor_ataque(s: Dictionary, u: Dictionary, threat: Array, estorbo) -> Variant:
	var mejor = null
	for n in _paradas(s, u):
		var castigo := _racha(s, u, n.x, n.y)
		if castigo >= 1000.0: continue
		var riesgo := _riesgo(s, threat, u, n.x, n.y)
		for t in Game.targets_from(s, u, n.x, n.y):
			var f := Game.forecast(s, u, t, n.x, n.y)
			if f.out == null: continue
			var sc: float = Game.expected_damage(f.out)
			if f.out.dmg * f.out.times >= t.hp: sc += 6.0 * f.out.hit / 100.0
			if estorbo != null and is_same(t, estorbo): sc += 4.0
			for g in f.get("also", []):
				var e: float = Game.expected_damage(g.st)
				if g.u.team == "enemy": sc += e
				else: sc -= e * 4.0 + 3.0
			sc -= Game.expected_damage(f.back) * 0.6 + riesgo + castigo
			if f.back != null and f.back.dmg * f.back.times >= u.hp: sc -= 30.0
			if mejor == null or sc > mejor.sc: mejor = {"sc": sc, "n": n, "t": t}
	return mejor


static func _pelear(s: Dictionary, u: Dictionary, metas: Array, threat: Array, estorbo) -> void:
	var a = _mejor_ataque(s, u, threat, estorbo)
	if a != null and a.sc > 0.5:
		Game.move_unit(s, u, a.n.x, a.n.y)
		Game.act_attack(s, u, a.t)
	else:
		_acercar(s, u, metas, threat)


# Un herido se retira: se aleja del enjambre, se arrima a sus compañeros y busca a la
# médica para que lo cure. Desde donde quede, solo pega si no le pueden contestar.
static func _replegar(s: Dictionary, u: Dictionary, threat: Array) -> void:
	var noemi = Game.unit_by_id(s, "noemi")
	var hay_medica: bool = Game.on_map(noemi)
	var a_la_medica := Game.distance_field(s, _al_lado(s, noemi)) if hay_medica else {}
	var bichos := enjambre(s)
	var mejor = null
	for n in _paradas(s, u):
		var castigo := _racha(s, u, n.x, n.y)
		if castigo >= 1000.0: continue
		var a := AI.threat_at(s, threat, u, n.x, n.y)
		var sc: float = -a * 2.0 - (40.0 if a >= u.hp else 0.0) - castigo - n.cost * 0.01
		var lejos := 6                                      # lejos del enjambre (más de seis casillas ya da igual)
		for e in bichos: lejos = mini(lejos, absi(e.x - n.x) + absi(e.y - n.y))
		sc += 0.6 * lejos
		var cerca := _solo(s, u, n.x, n.y)                  # junto a un compañero
		if cerca < 99: sc -= 0.8 * maxf(0.0, cerca - 1.0)
		if hay_medica: sc -= 0.5 * float(a_la_medica.get(Game.key(n.x, n.y), 30))      # y camino de la médica
		if mejor == null or sc > mejor.sc: mejor = {"sc": sc, "n": n}
	if mejor != null: Game.move_unit(s, u, mejor.n.x, mejor.n.y)
	var golpe = null
	for t in Game.targets_from(s, u, u.x, u.y):
		var f := Game.forecast(s, u, t, u.x, u.y)
		if f.out == null or f.back != null: continue
		var hiere_a_uno_propio := false
		for g in f.get("also", []):
			if g.u.team != "enemy": hiere_a_uno_propio = true
		if hiere_a_uno_propio: continue
		var sc: float = Game.expected_damage(f.out)
		if golpe == null or sc > golpe.sc: golpe = {"sc": sc, "t": t}
	if golpe != null: Game.act_attack(s, u, golpe.t)
	else: Game.act_wait(s, u)


static func _curar(s: Dictionary, u: Dictionary, metas: Array, threat: Array, estorbo) -> void:
	var mejor = null
	for n in _paradas(s, u):
		var castigo := _racha(s, u, n.x, n.y)
		if castigo >= 1000.0: continue
		for o in Game.commands_at(s, u, n.x, n.y).heal:
			var falta: int = o.maxhp - o.hp
			if falta < 6: continue
			var sc: float = float(mini(falta, 10)) + (6.0 if _herido(o) else 0.0) - _riesgo(s, threat, u, n.x, n.y) - castigo
			if mejor == null or sc > mejor.sc: mejor = {"sc": sc, "n": n, "o": o}
	if mejor != null and mejor.sc > 0:
		Game.move_unit(s, u, mejor.n.x, mejor.n.y)
		Game.act_heal(s, u, mejor.o)
		return
	# nadie a mano para curar: va al encuentro del más herido, que viene retirándose
	var peor = null
	for o in s.units:
		if o.team == "enemy" or not Game.on_map(o) or o.id == u.id or o.maxhp - o.hp < 6: continue
		if peor == null or o.hp * peor.maxhp < peor.hp * o.maxhp: peor = o
	if peor != null:
		_acercar(s, u, _al_lado(s, peor), threat)
	else:
		_pelear(s, u, metas, threat, estorbo)


# Greta: si llega a una abertura, la sella; si no, va hacia la que le quede más cerca.
# Devuelve true si selló.
static func _sellar(s: Dictionary, u: Dictionary, threat: Array) -> bool:
	var mejor = null
	for n in _paradas(s, u):
		for b in Game.commands_at(s, u, n.x, n.y).seal:
			var cierra: bool = b.done + 1 >= b.need
			if Game.gust_in(s) == 0:
				if not cierra: continue                             # a medias y con racha: afuera
				# y si la cierra, que la racha no la saque por otra abertura
				var era: String = s.tiles[b.y][b.x]
				b.open = false
				s.tiles[b.y][b.x] = "b"
				var tiron = Game.gust_pull(s, u, n.x, n.y)
				b.open = true
				s.tiles[b.y][b.x] = era
				if tiron != null and tiron.out: continue
			var sc: float = 50.0 + (5.0 if cierra else 0.0) - _riesgo(s, threat, u, n.x, n.y) - n.cost * 0.01
			if mejor == null or sc > mejor.sc: mejor = {"sc": sc, "n": n, "b": b}
	if mejor == null or mejor.sc < 35.0: return false
	Game.move_unit(s, u, mejor.n.x, mejor.n.y)
	Game.act_seal(s, u, mejor.b)
	return true


# Las casillas pisables pegadas a una pieza: desde ahí se la alcanza (para curarla).
static func _al_lado(s: Dictionary, o: Dictionary) -> Array:
	var out := []
	for j in range(4):
		var x: int = o.x + Game.DIR_X[j]
		var y: int = o.y + Game.DIR_Y[j]
		if Game.can_step(s, o.x, o.y, x, y): out.append([x, y])
	return out


# Dónde hay que pararse para sellar cada abertura abierta: [x, y, abertura].
static func _puestos(s: Dictionary) -> Array:
	var out := []
	for b in Game.open_breaches(s):
		for j in range(4):
			var x: int = b.x + Game.DIR_X[j]
			var y: int = b.y + Game.DIR_Y[j]
			if Game.walkable(s, x, y): out.append([x, y, b])
	return out


# En qué orden mueve la tripulación este turno. Primero se retiran los heridos, así dejan
# libre el frente; después avanza el resto, el más entero adelante (la punta va rotando);
# después Greta, con el camino ya cubierto, y al final Noemí, que cura a quien haga falta.
static func _fila(s: Dictionary) -> Array:
	var con_nota := []
	for i in range(ORDEN.size()):
		var u = Game.unit_by_id(s, ORDEN[i])
		if not Game.on_map(u) or u.acted: continue
		var nota := 1000.0 - float(u.hp)
		if u.id == "noemi": nota = 3000.0
		elif _sella(u): nota = 2000.0
		elif _herido(u): nota = float(u.hp)
		con_nota.append([nota + i * 0.001, u])
	con_nota.sort_custom(func(a, b): return a[0] < b[0])
	return con_nota.map(func(par): return par[1])


# Puede sellar: la ingeniera o su relevo.
static func _sella(u: Dictionary) -> bool:
	return Game.class_of(u).get("seals", false)


static func turno(s: Dictionary) -> void:
	var greta = null                           # quien sella: Greta o, si cayó, su relevo
	for o in s.units:
		if o.team == "player" and Game.on_map(o) and _sella(o): greta = o
	var huir: bool = s.flags.get("mustFlee", false)
	var metas := []
	var estorbo = null
	var anclajes := []
	for y in int(s.h):
		for x in int(s.w):
			if Game.has_grip(s, x, y) and Game.walkable(s, x, y): anclajes.append([x, y])
	ANCLAS = Game.distance_field(s, anclajes)
	if huir:
		metas = Game.exit_tiles(s, "F")
	elif not Game.open_breaches(s).is_empty() and greta != null:
		# todos van hacia la abertura que le queda más cerca a Greta
		var campo := Game.distance_field(s, [[greta.x, greta.y]])
		var mejor = null
		for p in _puestos(s):
			var d: int = campo.get(Game.key(p[0], p[1]), 99)
			if mejor == null or d < mejor.d: mejor = {"d": d, "p": p}
		if mejor != null:
			metas = [[mejor.p[0], mejor.p[1]]]
			estorbo = Game.unit_at(s, mejor.p[0], mejor.p[1])
			if estorbo != null and estorbo.team != "enemy": estorbo = null
	if metas.is_empty():
		for e in enjambre(s):
			for j in range(4):
				var x: int = e.x + Game.DIR_X[j]
				var y: int = e.y + Game.DIR_Y[j]
				if Game.can_step(s, e.x, e.y, x, y): metas.append([x, y])
	JUNTOS = 0.0 if huir else 1.0              # en la retirada nadie espera a nadie
	for u in _fila(s):
		if s.result != null: return
		if not Game.on_map(u) or u.acted: continue
		var id: String = u.id
		var threat := AI.build_threat(s)
		if huir:
			var sale = null
			for n in _paradas(s, u):
				if Game.is_exit(s, n.x, n.y) and (sale == null or n.cost < sale.cost): sale = n
			if sale != null:
				Game.move_unit(s, u, sale.x, sale.y)
				Game.act_escape(s, u)
			else:
				_acercar(s, u, metas, threat)
		elif _sella(u):
			if not _sellar(s, u, threat):
				if Game.open_breaches(s).is_empty():
					_pelear(s, u, metas, threat, estorbo)
				else:
					_acercar(s, u, metas, threat)
		elif id == "noemi":
			_curar(s, u, metas, threat, estorbo)
		elif _herido(u):
			_replegar(s, u, threat)
		else:
			_pelear(s, u, metas, threat, estorbo)
		_aprender(s)


# Quien subió de nivel se queda con la primera de las dos habilidades que le tocan. El
# jugador automático no aprovecha las que dejan seguir después de actuar (remate, golpe y
# fuga, cura y sigue): quien las tiene se queda donde está.
static func _aprender(s: Dictionary) -> void:
	for u in s.units:
		if u.team != "player" or not u.alive: continue
		while not Game.skill_options(u).is_empty():
			Game.pick_skill(s, u, Game.skill_options(u)[0])


static func _aplicar(s: Dictionary, u: Dictionary, p: Dictionary) -> Array:
	Game.move_unit(s, u, p.x, p.y)
	if p.action != null and p.action.type == "attack":
		return Game.act_attack(s, u, Game.unit_by_id(s, p.action.target))
	return Game.act_wait(s, u)


static var DEPURAR := false
static var JUNTOS := 1.0                       # cuánto le pesa al jugador automático adelantarse solo
static var ANCLAS := {}                        # a cuántos pasos queda el anclaje más cercano de cada casilla
static var causas := {}                        # de qué muere la tripulación, en todas las partidas


static func jugar(semilla: int, ver: bool = false) -> Dictionary:
	var s := nueva(semilla)
	while s.result == null and s.turn <= TOPE:
		turno(s)
		if s.result != null: break
		if Game.gust_in(s) == 0:                # ¿a quién dejó el bot donde la racha lo saca?
			for u in s.units:
				if u.team != "enemy" and Game.on_map(u):
					var p = Game.gust_pull(s, u, null, null, true)
					if p != null and p.out:
						causas["racha: lo dejó el bot"] = causas.get("racha: lo dejó el bot", 0) + 1
						if DEPURAR: print("turno %d: el bot deja a %s en %d,%d (anclaje más cercano a %d)\n%s" % [s.turn, u.id, u.x, u.y, int(ANCLAS.get(Game.key(u.x, u.y), 99)), dibujo(s)])
		Game.end_phase(s)                       # le toca al enjambre
		for u in AI.ai_order(s, "enemy"):
			if s.result != null: break
			if Game.on_map(u) and not u.acted:
				for e in _aplicar(s, u, AI.plan_enemy(s, u)):
					if e.t == "die" and not str(e.id).begins_with("cortador") and not str(e.id).begins_with("perforador"):
						causas[u.cls] = causas.get(u.cls, 0) + 1
		_aprender(s)
		if ver: print("— turno %d · racha en %d\n%s" % [s.turn, Game.gust_in(s), dibujo(s)])
		if s.result == null:                    # racha, enjambre que entra y turno nuevo
			var antes := dibujo(s) if DEPURAR else ""
			for e in Game.end_phase(s):
				if e.t == "drag" and DEPURAR and e.out: print("turno %d: %s sale por la abertura %d desde %s\n%s" % [s.turn - 1, e.id, e.breach, e.from, antes])
				if e.t == "die": causas["racha"] = causas.get("racha", 0) + 1
	return s


static func dibujo(s: Dictionary) -> String:
	var occ := Game.occupancy(s)
	var filas := []
	for y in range(s.h):
		var r := "%2d " % y
		for x in range(s.w):
			var u = occ.get(Game.key(x, y))
			if u == null: r += s.tiles[y][x]
			elif u.team == "enemy": r += "%" if u.cls == "perforador" else "*"
			else: r += str(SIGLAS.get(u.id, "?"))
		filas.append(r)
	var vidas := []
	for id in ORDEN:
		var u = Game.unit_by_id(s, id)
		vidas.append("%s %s" % [id, str(u.hp) if Game.on_map(u) else ("fuera" if u.escaped else "†")])
	return "\n".join(filas) + "\n   " + " · ".join(vidas)


func medir(n: int, ver: bool) -> void:
	var cuenta := {"victory": 0, "retreat": 0, "defeat": 0, "tiempo": 0}
	var turnos := 0
	var bajas := {}
	var caidos := 0
	var heridas := 0
	var niveles := {}                          # cuántos niveles subió cada uno, sumados
	var t0 := Time.get_ticks_msec()
	for i in range(1, n + 1):
		var s := jugar(i * 7919, ver and i == 1)
		var r: String = s.result if s.result != null else "tiempo"
		cuenta[r] += 1
		if r == "victory": turnos += s.turn
		for u in s.units:
			if u.has("xp"):
				niveles[u.id] = niveles.get(u.id, 0.0) + (u.lvl - int(Data.CLASSES[u.cls if u.cls != "relevo" else "grumete"].lvl)) + u.xp / 100.0
			if u.team == "enemy":
				if not u.alive: caidos += 1
			elif not u.alive:
				bajas[u.id] = bajas.get(u.id, 0) + 1
			else:
				heridas += u.maxhp - u.hp
	var fn := float(n)
	print("%d partidas · victoria %d%% · retirada %d%% · derrota %d%% · trabadas %d · turno medio de la victoria %.1f · bichos caídos %.1f · %.1f s" % [
		n, round(100.0 * cuenta.victory / fn), round(100.0 * cuenta.retreat / fn), round(100.0 * cuenta.defeat / fn), cuenta.tiempo,
		turnos / float(maxi(1, cuenta.victory)), caidos / fn, (Time.get_ticks_msec() - t0) / 1000.0])
	var lista := []
	var total := 0
	for id in ORDEN:
		lista.append("%s %d%%" % [id, round(100.0 * bajas.get(id, 0) / fn)])
		total += bajas.get(id, 0)
	print("causas: %s" % [causas])
	print("niveles subidos por partida: %s" % " · ".join(ORDEN.map(func(id): return "%s %.2f" % [id, niveles.get(id, 0.0) / fn])))
	print("bajas por partida: %.2f · %s · PV perdidos por los que quedan en pie: %.1f" % [total / fn, " · ".join(lista), heridas / fn])


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var n := 30
	var ver := false
	for a in args:
		if a.is_valid_int(): n = int(a)
		elif a == "ver": ver = true
		elif a == "racha": DEPURAR = true
	reglas()
	print("reglas de la sala de popa: %d comprobaciones, %d fallas" % [pruebas, fallas])
	if n > 0: medir(n, ver)
	quit(1 if fallas > 0 else 0)
