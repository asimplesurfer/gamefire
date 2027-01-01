extends SceneTree
# Prueba del capítulo de la cubierta de carga (Todos arriba): quiénes bajan, el hielo y el calor
# que se acumula, las cunas y lo que se les cuenta, el gancho, las cargas, el escudo, el
# montacargas y cómo termina.
#
#   $GODOT --headless --path godot --script res://tests/helada.gd
#   $GODOT --headless --path godot --script res://tests/helada.gd -- medir 10          juega 10 partidas de cada caso
#   ... -- medir 10 ver=0          muestra, además, cómo va la primera del caso 0
#   ... -- medir 10 parte=0/2      solo esa parte de los casos (para repartirlos)

const Game = preload("res://src/core/game.gd")
const AI = preload("res://src/core/ai.gd")
const Data = preload("res://src/data/data.gd")
const Elenco = preload("res://src/core/elenco.gd")
const Tunel = preload("res://tests/tunel.gd")
const CAPITULO := "chapter_helada"
const TOPE := 60

const CUATRO := ["maidana", "nico", "noemi", "greta"]      # con cuántos se prueban las reglas

var pruebas := 0
var fallas := 0


func ok(cond: bool, que: String) -> void:
	pruebas += 1
	if not cond:
		fallas += 1
		print("  FALLA: ", que)


static func nueva(semilla: int = 1, legado = null, bajan = null) -> Dictionary:
	var c := Data.chapter(CAPITULO)
	if bajan != null and bajan.size() > int(c.party.cupo):      # las reglas se prueban con más gente abajo
		c = c.duplicate(true)
		c.party.cupo = bajan.size()
	var s: Dictionary = Game.create_game(c, semilla, legado)
	if bajan != null: Game.decidir(s, c, "bajan", ",".join(bajan))
	Game.decidir(s, c, "racion", "media")
	return s


static func u_de(s: Dictionary, id: String) -> Dictionary:
	return Game.unit_by_id(s, id)


static func nuestros(s: Dictionary) -> Array:
	return s.units.filter(func(u): return u.team == "player" and Game.on_map(u))


static func enjambre(s: Dictionary) -> Array:
	return s.units.filter(func(u): return u.team == "enemy" and Game.on_map(u))


static func poner(s: Dictionary, id: String, x: int, y: int) -> Dictionary:
	var u := u_de(s, id)
	u.x = x
	u.y = y
	return u


static func sin_enjambre(s: Dictionary) -> void:
	for u in s.units: if u.team == "enemy": u.alive = false


# Un bicho puesto a mano; congelado, si hielo es más que cero.
static func bicho(s: Dictionary, cls: String, x: int, y: int, hielo: int = 0) -> Dictionary:
	var u: Dictionary = Game._make_unit({"cls": cls, "team": "enemy", "x": x, "y": y}, 500 + s.units.size())
	u.ai = "hunt"
	s.units.append(u)
	if hielo > 0:
		Game._congelar(s, u)
		u.hielo.n = hielo
		u.hielo.max = maxi(hielo, u.hielo.max)
	return u


# Lo que le va a llegar a u en todo lo que queda del turno, si cada uno se queda donde está.
static func al_cerrar(s: Dictionary, u: Dictionary, donde: Dictionary = {}) -> Dictionary:
	return Game.heat_of(s, u, donde, 0, "", true)


static func evento(ev: Array, t: String) -> Variant:
	for e in ev: if e.t == t: return e
	return null


static func nombres(s: Dictionary) -> Array:
	return nuestros(s).map(func(u): return str(u.id))


# El turno enemigo entero, como lo juega main.run_ai.
static func enemigos(s: Dictionary) -> Array:
	var ev: Array = Game.end_phase(s)
	if s.result != null or s.phase != "enemy": return ev
	for e in AI.ai_order(s, "enemy"):
		if not Game.on_map(e) or s.result != null: continue
		var plan: Dictionary = AI.plan_enemy(s, e)
		Game.move_unit(s, e, plan.x, plan.y, plan.path)
		if plan.action != null and plan.action.type == "attack": ev.append_array(Game.act_attack(s, e, Game.unit_by_id(s, plan.action.target)))
		else: Game.act_wait(s, e)
	if s.result == null: ev.append_array(Game.end_phase(s))
	return ev


static func pasar(s: Dictionary) -> Array:
	return Tunel.pasar(s)


static func legado_con(cambios: Dictionary = {}) -> Dictionary:
	var c := Data.chapter("chapter_casco")
	var s: Dictionary = Game.create_game(c, 3, cambios.get("antes"))
	Game.decidir(s, c, "racion", "media")
	for id in cambios.get("mueren", []): Game._kill(s, Game.unit_by_id(s, id), [], "combat")
	s.result = "victory"
	return Game.legado(s)


# Despierta a quien duerme en esa cuna con quien se le pida, sin gastar más que dos turnos.
static func despertar(s: Dictionary, cual: String, con: String) -> Array:
	var c: Dictionary = s.cunas.filter(func(x): return x.id == cual)[0]
	if c.get("oculta", false):
		c.erase("oculta")
		s.tiles[c.y][c.x] = "Ú"
	var p = Game._libre_junto_a(s, c.x, c.y, 2)
	poner(s, con, p[0], p[1])
	var ev := Game.act_wake(s, u_de(s, con), c)
	s.turn += 1
	u_de(s, con).acted = false
	ev.append_array(Game.act_wake(s, u_de(s, con), c))
	return ev


# ---------- las pruebas ----------

func quienes_bajan() -> void:
	print("quiénes bajan")
	var s := nueva()
	ok(nuestros(s).size() == 2, "bajan dos: %s" % [nombres(s)])
	ok(not nombres(s).has("quiroga") and not nombres(s).has("ibarra"), "ni el capitán ni el segundo")
	ok(Game.upstairs(s, "quiroga") and Game.upstairs(s, "ibarra"), "se quedan arriba")
	ok(Game.picks_party(s), "hay a quién elegir")
	ok(not Game.can_go(s).has("quiroga") and Game.can_go(s).size() == 7, "pueden bajar siete: %s" % [Game.can_go(s)])
	s = nueva(1, null, ["noemi", "nico"])
	ok(nombres(s) == ["noemi", "nico"], "bajan los elegidos: %s" % [nombres(s)])
	ok(Game.upstairs(s, "maidana") and s.arriba.size() == 7, "y el resto espera: %s" % [s.arriba.map(func(u): return u.id)])
	ok(nuestros(s).all(func(u): return Game.walkable(s, u.x, u.y)), "cada uno en su lugar")
	ok(not s.flags.get("adrenalina", false) and int(u_de(s, "nico").adre) == 0, "con la médica abajo, sin dosis")
	s = nueva(1, null, ["greta", "nico"])
	ok(s.flags.get("adrenalina", false) and int(u_de(s, "nico").adre) == 1, "sin ella, cada uno lleva la suya")
	s = nueva(1, null, ["quiroga", "nico"])
	ok(nombres(s) == ["nico", "maidana"] and not nombres(s).has("quiroga"), "no se los puede mandar ni pidiéndolo: %s" % [nombres(s)])
	ok(Game.loyalty(s, u_de(s, "nico")) != null, "con el capitán arriba, la lealtad se sigue llevando")
	# el que queda
	var l := legado_con({"mueren": ["maidana", "nico", "noemi", "dante", "robles", "clara"]})
	l.tripulacion.erase("vera")
	s = nueva(2, l)
	ok(nombres(s) == ["greta"] and not Game.picks_party(s), "si queda una, baja ella: %s" % [nombres(s)])
	l = legado_con({"mueren": ["maidana", "nico", "noemi", "dante", "robles", "clara", "greta"]})
	l.tripulacion.erase("vera")
	s = nueva(2, l)
	ok(nombres(s) == ["ibarra"] and Game.upstairs(s, "quiroga"), "si no queda nadie más, el segundo: %s" % [nombres(s)])
	l = legado_con({"mueren": ["maidana", "nico", "noemi", "dante", "robles", "clara", "greta", "ibarra"]})
	l.tripulacion.erase("vera")
	s = nueva(2, l)
	ok(nombres(s) == ["quiroga"] and s.arriba.is_empty(), "y si no, el capitán: %s" % [nombres(s)])


func el_hielo() -> void:
	print("el hielo")
	var s := nueva(1, null, CUATRO)
	var congelados := Game.statues(s)
	ok(enjambre(s).size() == 59 and congelados.size() == 53 and congelados.filter(func(u): return Game.in_depot(s, u.x, u.y)).size() == 20, "cincuenta y nueve, cincuenta y tres congelados, veinte en el depósito: %d y %d" % [enjambre(s).size(), congelados.size()])
	ok(congelados.all(func(u): return AI.plan_enemy(s, u).action == null), "un congelado no hace nada")
	ok(enjambre(s).all(func(u): return int(u.lvl) == 5), "todos de nivel 5")
	sin_enjambre(s)
	for u in nuestros(s): u.y = 6
	var e := bicho(s, "cortador", 6, 4, 10)
	poner(s, "maidana", 4, 4)
	poner(s, "nico", 1, 5)
	var h := al_cerrar(s, e)
	ok(h.cuerpos == 1 and h.pierde == 1 and h.queda == 9, "un cuerpo cerca, uno de hielo: %s" % [h])
	# se acumula
	poner(s, "nico", 5, 5)
	poner(s, "noemi", 6, 6)
	ok(al_cerrar(s, e).pierde == 3, "tres cuerpos, tres: %s" % [al_cerrar(s, e)])
	pasar(s)
	ok(int(e.hielo.n) == 7, "el primer turno pierde 3: %s" % [e.hielo])
	ok(al_cerrar(s, e).pierde == 4, "el segundo, 4, con todo igual: %s" % [al_cerrar(s, e)])
	pasar(s)
	ok(int(e.hielo.n) == 3 and al_cerrar(s, e).pierde == 5, "y el tercero, 5: %s" % [e.hielo])
	for id in ["maidana", "nico", "noemi"]: poner(s, id, 1, 4 + ["maidana", "nico", "noemi"].find(id))
	var ev := pasar(s)
	ok(int(e.hielo.n) == 4 and int(e.hielo.racha) == 0, "sin nadie cerca, junta uno y se corta la cuenta: %s" % [e.hielo])
	ok(evento(ev, "heat") != null and evento(ev, "heat").lista[0] == {"id": e.id, "de": 3, "a": 4}, "y se avisa: %s" % [evento(ev, "heat")])
	poner(s, "maidana", 5, 4)
	poner(s, "nico", 7, 4)
	ok(al_cerrar(s, e).pierde == 2, "vuelve a empezar de cero: %s" % [al_cerrar(s, e)])
	# antes de mover
	ok(al_cerrar(s, e, {"nico": [1, 5]}).pierde == 1, "se puede ver qué pasaría si uno se corriera")
	# despierta, y no actúa enseguida
	e.hielo.n = 2
	var vida: int = u_de(s, "maidana").hp + u_de(s, "nico").hp
	ev = enemigos(s)
	ok(not e.has("hielo") and evento(ev, "awake") != null and evento(ev, "awake").ids == [e.id], "sin hielo, despierta")
	ok(u_de(s, "maidana").hp + u_de(s, "nico").hp == vida, "y ese turno no ataca")
	ev = enemigos(s)
	ok(evento(ev, "strike") != null, "al siguiente, sí")
	# los muros cortan el calor
	s = nueva(1, null, CUATRO)
	sin_enjambre(s)
	e = bicho(s, "roedor", 11, 6, 6)
	for u in nuestros(s): poner(s, u.id, 1, 3 + nuestros(s).find(u))
	poner(s, "nico", 8, 6)
	ok(al_cerrar(s, e).calor == 0, "del otro lado del mamparo no llega: %s" % [al_cerrar(s, e)])
	# el enjambre no calienta, ni despierto ni congelado
	bicho(s, "cortador", 12, 6)
	bicho(s, "cortador", 11, 7, 10)
	ok(al_cerrar(s, e).calor == 0, "un bicho despierto al lado no le quita hielo: %s" % [al_cerrar(s, e)])
	# los que esperan despiertos en el fondo del pasillo no despiertan a los congelados que tienen al lado
	s = nueva(1, null, CUATRO)
	var quietos: int = Game.statues(s).size()
	for i in range(12): Game._corre_el_calor(s, [], true)
	ok(Game.statues(s).size() == quietos and quietos > 15, "sin acercarse nadie, en doce turnos no despierta ninguno: %d de %d" % [Game.statues(s).size(), quietos])


func los_golpes() -> void:
	print("golpes calientes y fríos")
	var s := nueva(1, null, ["maidana", "nico", "noemi", "greta"])
	sin_enjambre(s)
	for u in nuestros(s): poner(s, u.id, 1, 3 + nuestros(s).find(u))
	var e := bicho(s, "cortador", 6, 4, 10)
	var v := bicho(s, "perforador", 8, 4, 16)
	var nico := poner(s, "nico", 5, 4)
	var f := Game.forecast(s, nico, e, 5, 4)
	ok(f.back == null and f.out.hit == 100 and f.out.times == 1, "congelado no contesta ni esquiva: %s" % [f.out])
	var suelto := bicho(s, "cortador", 5, 6)
	poner(s, "nico", 5, 5)
	var g := Game.forecast(s, nico, suelto, 5, 5)
	ok(f.out.dmg > g.out.dmg, "y se rompe más fácil: %d contra %d" % [f.out.dmg, g.out.dmg])
	suelto.alive = false
	poner(s, "nico", 5, 4)
	Game.act_attack(s, nico, e)
	ok(int(v.hielo.n) == 16 and not nico.acted, "la espada no calienta, y Nico, que puede seguir, todavía no dio su calor: %s" % [v.hielo])
	var greta := poner(s, "greta", 7, 5)
	var w := bicho(s, "perforador", 8, 5, 16)
	var ev := Game.act_attack(s, greta, w)
	ok(int(v.hielo.n) == 13 and v.hielo.de.has("golpe"), "el soplete calienta lo de al lado, en el momento: 2 por el golpe y 1 por Greta: %s" % [v.hielo])
	ok(ev.any(func(x): return x.t == "strike"), "pegó")
	# la experiencia
	var b := bicho(s, "cortador", 3, 6, 10)
	var d := bicho(s, "cortador", 3, 7)
	Game.level_up(b, 5)
	Game.level_up(d, 5)
	ok(Game.xp_kill(greta, b) * 3 < Game.xp_kill(greta, d) and Game.xp_kill(greta, b) >= 1, "romper a un congelado enseña poco: %d contra %d" % [Game.xp_kill(greta, b), Game.xp_kill(greta, d)])


# El hielo baja apenas llega el calor, y en cero despierta ahí mismo.
func en_el_momento() -> void:
	print("en el momento")
	var s := nueva(1, null, CUATRO)
	sin_enjambre(s)
	for u in nuestros(s): poner(s, u.id, 1, 3 + nuestros(s).find(u))
	var e := bicho(s, "cortador", 6, 4, 10)
	var maidana := poner(s, "maidana", 4, 4)
	var nico := poner(s, "nico", 5, 5)
	ok(Game.heat_of(s, e).calor == 0, "mientras nadie haga nada, no le llega nada")
	ok(Game.heat_of(s, e, {}, 0, "nico").queda == 9 and Game.heat_map(s, {"nico": [1, 5]}, [], "nico")[e.id].queda == 10, "se ve en cuánto quedaría con Nico ahí, y con Nico lejos")
	var ev := Game.act_wait(s, maidana)
	ok(int(e.hielo.n) == 9 and evento(ev, "heat").lista == [{"id": e.id, "de": 10, "a": 9}], "Maidana termina al lado: uno menos en el acto: %s" % [ev])
	ok(Game.act_wait(s, maidana).is_empty() and int(e.hielo.n) == 9, "y el mismo no le saca dos veces en un turno")
	Game.act_wait(s, nico)
	ok(int(e.hielo.n) == 8, "Nico, otro")
	poner(s, "noemi", 6, 6)
	ev = Game.end_phase(s)
	ok(int(e.hielo.n) == 7 and int(e.hielo.racha) == 1 and e.hielo.de.is_empty(), "y Noemí, que no actuó, al terminar el turno: %s" % [e.hielo])
	Game.end_phase(s)
	ok(int(e.hielo.n) == 7, "el turno enemigo no le saca nada")
	Game.act_wait(s, maidana)
	ok(int(e.hielo.n) == 5, "al turno siguiente, el primero que llega le saca uno más: %s" % [e.hielo])
	Game.act_wait(s, nico)
	ok(int(e.hielo.n) == 4, "y el segundo, uno")
	# el último punto
	e.hielo.n = 1
	var vida: int = nuestros(s).reduce(func(n, u): return n + int(u.hp), 0)
	ev = Game.act_wait(s, u_de(s, "noemi"))
	ok(not e.has("hielo") and evento(ev, "awake").ids == [e.id], "con el último punto despierta ahí mismo, en el turno de la tripulación: %s" % [ev])
	ok(s.phase == "player" and e.alive and int(e.stun) == 1, "y queda aturdido")
	enemigos(s)
	ok(nuestros(s).reduce(func(n, u): return n + int(u.hp), 0) == vida, "en el turno enemigo que sigue no ataca")
	ok(evento(enemigos(s), "strike") != null, "en el otro, sí")
	# un golpe caliente lo puede despertar en el acto, y a quien se despierta se lo puede romper antes de que actúe
	s = nueva(1, null, ["maidana", "nico", "noemi", "greta"])
	sin_enjambre(s)
	for u in nuestros(s): poner(s, u.id, 1, 3 + nuestros(s).find(u))
	e = bicho(s, "cortador", 9, 4, 3)
	var blanco := bicho(s, "perforador", 8, 5, 16)
	ev = Game.act_attack(s, poner(s, "greta", 7, 5), blanco)
	ok(not e.has("hielo") and evento(ev, "awake") != null and ev.find(evento(ev, "awake")) > ev.find(evento(ev, "strike")), "primero el golpe y después despierta: %s" % [ev.map(func(x): return x.t)])
	# una cuna encendida calienta al encenderse y en cada turno, hasta que se abre
	s = nueva(1, null, ["noemi", "nico", "maidana", "greta"])
	sin_enjambre(s)
	e = bicho(s, "perforador", 11, 4, 16)
	for id in ["nico", "maidana", "greta"]: poner(s, id, 1, 4 + ["nico", "maidana", "greta"].find(id))
	var noemi := poner(s, "noemi", 9, 3)
	Game.act_wake(s, noemi, Game.commands_at(s, noemi).despertar[0])
	ok(int(e.hielo.n) == 13 and e.hielo.de == ["noemi", "cuna:duarte"], "al encenderla, 2 por la cuna y 1 por quien la encendió: %s" % [e.hielo])
	poner(s, "noemi", 1, 3)
	Game.end_phase(s)
	ok(int(e.hielo.n) == 13, "no se cuenta dos veces")
	Game.end_phase(s)
	ok(s.phase == "player" and int(e.hielo.n) == 10, "al empezar el turno que sigue, 2 más y 1 por la racha: %s" % [e.hielo])


# Con Amparo ya despierta, abajo hay una cuna menos y baja uno más.
func el_cupo() -> void:
	print("cuántos bajan")
	ok(int(nueva(1, legado_con()).grupo.cupo) == 2, "dos, con las tres cunas llenas")
	var l := legado_con()
	l.tripulacion["amparo"] = {"lvl": 2, "xp": 0, "cls": "socorrista", "skills": []}
	var c := Data.chapter(CAPITULO)
	var s: Dictionary = Game.create_game(c, 1, l)
	ok(Game.unit_by_id(s, "amparo") != null or Game.upstairs(s, "amparo"), "Amparo ya está con la tripulación")
	ok(int(s.grupo.cupo) == 3 and nuestros(s).size() == 3 and Game.still_asleep(s).size() == 2, "y entonces bajan tres, a despertar a dos: %s" % [nombres(s)])
	Game.decidir(s, c, "bajan", "noemi,amparo,nico")
	ok(nombres(s) == ["noemi", "amparo", "nico"] and nuestros(s).all(func(u): return Game.walkable(s, u.x, u.y)), "los que se elijan: %s" % [nombres(s)])
	ok(int(Data.chapter(CAPITULO).party.cupo) == 2, "y el capítulo no se queda cambiado")


func las_cunas() -> void:
	print("las cunas")
	var s := nueva(1, null, ["noemi", "nico", "maidana", "greta"])
	sin_enjambre(s)
	var guardia := bicho(s, "perforador", 2, 7, 16)       # para que no termine antes de tiempo
	ok(s.cunas.filter(func(c): return c.get("hace_falta", false)).size() == 3 and Game.still_asleep(s).size() == 3, "tres que despertar")
	ok(Game.berth_at(s, 26, 2) == null and Game.berth_at(s, 28, 18) == null, "las de Amparo y Lucio no se ven")
	ok(s.tiles[2][26] == "É" and s.tiles[18][28] == "É", "las tapa la carga")
	var noemi := poner(s, "noemi", 9, 3)
	var c := Game.commands_at(s, noemi, 9, 3)
	ok(c.despertar.size() == 1 and c.despertar[0].id == "duarte", "desde al lado se la puede encender")
	var ev := Game.act_wake(s, noemi, c.despertar[0])
	ok(evento(ev, "berth_lit") != null and int(Game.berth_at(s, 9, 2).fase) == 1, "se enciende")
	ok(Game.commands_at(s, poner(s, "nico", 8, 7)).despertar.is_empty(), "nadie la abre en el mismo turno")
	var e := bicho(s, "cortador", 9, 4, 10)
	ok(Game.heat_of(s, e).cuna == 2, "encendida, calienta: %s" % [Game.heat_of(s, e)])
	e.alive = false
	pasar(s)
	var antes = Game.loyalty_by("duarte", Game.loyalties(s)) if s.units.any(func(u): return u.id == "duarte") else null
	ok(antes == null, "todavía duerme")
	ev = Game.act_wake(s, noemi, Game.commands_at(s, noemi).despertar[0])
	var duarte := u_de(s, "duarte")
	ok(duarte != null and Game.on_map(duarte) and duarte.team == "player" and s.tiles[2][9] == "Ü", "despierta Duarte")
	ok(duarte.cls == "contramaestre" and int(duarte.lvl) == 5 and duarte.weapon == "gancho", "con su oficio, su nivel y su gancho, no los de quien lo despierta: %s %s" % [duarte.cls, duarte.lvl])
	ok(duarte.acted and Game.dizzy(s, duarte), "ese turno no hace nada")
	ok(s.contado.duarte.por == "noemi", "se anota quién fue: %s" % [s.contado])
	pasar(s)
	ok(not duarte.acted and Game.dizzy(s, duarte), "al siguiente solo camina")
	e = bicho(s, "cortador", duarte.x - 1 if duarte.x > 1 else duarte.x + 1, duarte.y)
	ok(Game.commands_at(s, duarte).attack.is_empty(), "ni ataca")
	e.alive = false
	pasar(s)
	ok(not Game.dizzy(s, duarte), "y al otro ya puede con todo")
	# el mismo puede despertar a los demás
	despertar(s, "amparo", "noemi")
	ok(u_de(s, "amparo") != null and s.contado.amparo.por == "noemi", "la misma persona puede despertar a otro")
	despertar(s, "lucio", "duarte")
	ok(u_de(s, "lucio") != null and s.contado.lucio.por == "duarte", "y uno recién despierto, también")
	ok(Game.still_asleep(s).is_empty(), "no duerme ninguno")
	guardia.alive = true


func lo_que_les_cuentan() -> void:
	print("lo que les cuentan")
	for caso in [[3, "capitan", 2], [-3, "contra", -2], [0, "duda", 0]]:
		var s := nueva(1, null, ["noemi", "nico", "maidana", "greta"])
		var noemi := u_de(s, "noemi")
		var ahora = Game.loyalty(s, noemi)
		Game._sumar_lealtad(s, {"noemi": caso[0] - ahora}, "prueba")
		ok(Game.loyalty(s, noemi) == caso[0], "Noemí en %s: %s" % [caso[0], Game.loyalty(s, noemi)])
		var base: int = int(Data.ELENCO.duarte.lealtad.base)
		var ev := despertar(s, "duarte", "noemi")
		ok(s.contado.duarte.version == caso[1], "cuenta la versión %s: %s" % [caso[1], s.contado.duarte])
		ok(Game.loyalty(s, u_de(s, "duarte")) == base + caso[2], "y Duarte queda en %s: %s" % [base + caso[2], Game.loyalty(s, u_de(s, "duarte"))])
		ok(evento(ev, "wake_up").version == caso[1], "el evento lo dice")
	var l := legado_con({"mueren": ["quiroga"]})
	var s := nueva(1, l, ["noemi", "nico", "maidana", "greta"])
	despertar(s, "lucio", "maidana")
	ok(s.contado.lucio.version == "sola", "sin capitán no hay de quién hablar: %s" % [s.contado])


func el_gancho() -> void:
	print("el gancho")
	var s := nueva(1, null, ["noemi", "nico", "maidana", "greta"])
	sin_enjambre(s)
	bicho(s, "perforador", 2, 7, 16)
	despertar(s, "duarte", "noemi")
	s.turn += 5
	var d := poner(s, "duarte", 3, 4)
	d.acted = false
	for id in ["nico", "maidana", "greta", "noemi"]: poner(s, id, 1, 3 + ["nico", "maidana", "greta", "noemi"].find(id))
	var e := bicho(s, "cortador", 6, 4)
	ok(Game.commands_at(s, d).attack.any(func(x): return x.id == e.id), "llega a tres en línea recta")
	ok(not Game.can_hit(s, d, 3, 4, 5, 5) and not Game.can_hit(s, d, 3, 4, 5, 3), "y no en diagonal")
	e.hp = e.maxhp
	e["def"] = 30
	var va = Game.pull_plan(s, d, e, 3, 4)
	ok(va != null and va.x == 4 and va.y == 4, "lo trae dos casillas: %s" % [va])
	var ev := []
	for i in range(8):
		if evento(ev, "hook") != null: break
		d.acted = false
		e.x = 6
		ev = Game.act_attack(s, d, e)
	ok(evento(ev, "hook") != null and e.x == 4, "si acierta, lo trae: %s" % [e.x])
	e.x = 5
	ok(Game.pull_plan(s, d, e, 3, 4).x == 4, "nunca lo deja encima")
	e.alive = false
	var p := bicho(s, "perforador", 6, 4)
	ok(Game.pull_plan(s, d, p, 3, 4).x == 5, "un perforador pesa: una sola")
	p.alive = false
	# un compañero, por encima del hueco
	poner(s, "duarte", 14, 5)
	poner(s, "nico", 16, 5)
	ok(s.tiles[5][15] == "ú", "hay un hueco en el medio")
	ok(Game.commands_at(s, d).traer.is_empty(), "si no hay dónde dejarlo, no: %s" % [Game.commands_at(s, d).traer.map(func(u): return u.id)])
	poner(s, "duarte", 13, 5)
	ok(Game.commands_at(s, d).traer.any(func(u): return u.id == "nico"), "con lugar, sí")
	d.acted = false
	ev = Game.act_fetch(s, d, u_de(s, "nico"))
	ok(u_de(s, "nico").x == 14 and not u_de(s, "nico").acted and d.acted, "lo pasa por encima, y Nico puede actuar: %d" % u_de(s, "nico").x)
	# un enemigo, al hueco
	e = bicho(s, "cortador", 16, 5)
	e["def"] = 30
	poner(s, "nico", 1, 6)
	ok(Game.pull_plan(s, d, e, 13, 5).hoyo, "a uno de ellos lo tira")
	ev = []
	for i in range(8):
		if evento(ev, "hook") != null: break
		d.acted = false
		ev = Game.act_attack(s, d, e)
	ok(not e.alive and evento(ev, "hook") != null and evento(ev, "hook").hoyo, "y se cae")
	ok(ev.any(func(x): return x.t == "xp" or x.t == "level"), "cuenta como derribo")
	# congelado y todo
	e = bicho(s, "cortador", 16, 5, 10)
	e["def"] = 30
	e.hp = 60
	e.maxhp = 60
	d.acted = false
	Game.act_attack(s, d, e)
	ok(not e.alive, "a uno congelado también se lo lleva")
	# el perforador de la galería, donde lo pone el mapa
	s = nueva(1, null, ["noemi", "nico"])
	despertar(s, "duarte", "noemi")
	s.turn += 5
	p = Game.unit_at(s, 16, 4)
	ok(p != null and p.cls == "perforador" and p.has("hielo"), "el primer perforador está al borde del corte, congelado")
	for x in [13, 14]:
		d = poner(s, "duarte", x, 4)
		ok(Game.commands_at(s, d).attack.any(func(u): return is_same(u, p)) and Game.pull_plan(s, d, p, x, 4).hoyo, "Duarte lo alcanza desde el otro lado del hueco (%d)" % x)
	d.acted = false
	ok(int(Game.forecast(s, d, p, d.x, d.y).out.dmg) < p.hp, "el golpe solo no lo mata: %d de %d" % [Game.forecast(s, d, p, d.x, d.y).out.dmg, p.hp])
	Game.act_attack(s, d, p)
	ok(not p.alive, "pero de un solo gancho se va abajo")


func las_cargas() -> void:
	print("las cargas")
	var s := nueva(1, null, ["noemi", "nico", "maidana", "greta"])
	sin_enjambre(s)
	bicho(s, "perforador", 24, 4, 16)
	despertar(s, "amparo", "noemi")
	s.turn += 5
	for id in ["nico", "maidana", "greta", "noemi"]: poner(s, id, 1, 3 + ["nico", "maidana", "greta", "noemi"].find(id))
	var a := poner(s, "amparo", 3, 4)
	a.acted = false
	ok(Game.charges_left(a) == 4 and Game.charge_damage(a) == [15, 8], "lleva cuatro: %s" % [Game.charge_damage(a)])
	var donde: Dictionary = Game.commands_at(s, a).bomba
	ok(donde.has(Game.key(7, 4)) and donde.has(Game.key(4, 4)) and not donde.has(Game.key(8, 4)) and not donde.has(Game.key(3, 4)), "las lanza a cuatro casillas o menos, a la vista")
	ok(donde.has(Game.key(1, 4)), "también adonde hay alguien")
	# el del centro y los de alrededor
	var medio := bicho(s, "cortador", 6, 5)
	var este := bicho(s, "roedor", 7, 5)
	var sur := bicho(s, "cortador", 5, 6)
	var hielo := bicho(s, "perforador", 6, 4, 16)
	var fuera := bicho(s, "roedor", 8, 4)
	for u in [medio, este, sur, hielo, fuera]:
		u.maxhp = 60
		u.hp = 60
	var plan := Game.blast(s, a, 6, 5)
	ok(plan.size() == 4 and plan[0].id == medio.id and plan[0].centro and plan[0].va == null, "alcanza a cuatro, y primero dice el del centro: %s" % [plan])
	ok(medio.hp == 60 and Game.charges_left(a) == 4, "mirar no hace nada")
	var ev := Game.act_charge(s, a, 6, 5)
	ok(evento(ev, "boom") != null and a.acted and Game.charges_left(a) == 3, "estalla en el acto, y gasta una")
	ok(medio.hp == 45 and medio.x == 6 and medio.y == 5, "15 al del centro, que no se mueve: %d" % medio.hp)
	ok(este.hp == 52 and [este.x, este.y] == [9, 5], "8 al de al lado, y dos casillas hacia afuera: %s" % [[este.hp, este.x, este.y]])
	ok([sur.x, sur.y] == [5, 6] or Game.walkable(s, sur.x, sur.y), "en diagonal, hasta donde se puede: %s" % [[sur.x, sur.y]])
	ok([hielo.x, hielo.y] == [6, 3] and hielo.has("hielo"), "a un perforador, la mitad, aunque esté congelado: %s" % [[hielo.x, hielo.y]])
	ok(fuera.hp == 60, "más allá no llega")
	ok(int(hielo.hielo.n) == 13 and hielo.hielo.de.has("golpe"), "y calienta: 2 por la carga y 1 por ella: %s" % [hielo.hielo])
	ok(ev.any(func(x): return x.t == "xp"), "la experiencia es de Amparo")
	# hacia un hueco
	for u in [medio, este, sur, hielo, fuera]: u.alive = false
	poner(s, "amparo", 11, 4)
	var cae := bicho(s, "cortador", 13, 4)
	cae.hp = 60
	ok(Game.HUECO.has(Game.tile_at(s, 15, 4)) and Game.blast(s, a, 12, 4).any(func(g): return g.id == cae.id and g.va.hoyo), "contra el hueco, avisa que se cae: %s" % [Game.blast(s, a, 12, 4)])
	a.acted = false
	a.hp = a.maxhp
	ev = Game.act_charge(s, a, 12, 4)
	ok(not cae.alive and evento(ev, "die").cause == "hole", "y se cae: %s" % [evento(ev, "die")])
	ok(a.hp == a.maxhp - 8 and a.x == 9, "y como estaba al lado, también la alcanzó: %d (%d, %d)" % [a.hp, a.x, a.y])
	# a los nuestros los frena el borde
	poner(s, "amparo", 11, 5)
	poner(s, "nico", 14, 4)
	var nico := u_de(s, "nico")
	nico.hp = nico.maxhp
	var golpe: Dictionary = Game.blast(s, a, 13, 4).filter(func(g): return g.id == "nico")[0]
	ok(golpe.va == null and golpe.dmg == 8, "un compañero se agarra del borde, y le duele igual: %s" % [golpe])
	# lo que aprende
	a.skills.append("cargaAmiga")
	ok(not Game.blast(s, a, 13, 4).any(func(g): return g.id == "nico"), "con Mecha segura no lo toca")
	a.skills.append("cargasExtra")
	a.skills.append("cargaDoble")
	ok(Game.charges_total(a) == 6 and Game.charge_damage(a) == [20, 13], "y puede llevar dos más, y más fuertes")
	# los muros la paran, y una burbuja también
	poner(s, "nico", 11, 5)
	poner(s, "amparo", 12, 4)
	ok(not Game.blast_tiles(s, 11, 6).has([10, 6]) and not Game.blast_tiles(s, 11, 6).has([10, 7]), "no atraviesa el mamparo: %s" % [Game.blast_tiles(s, 11, 6)])
	a.skills.erase("cargaAmiga")
	nico["burbuja"] = 1
	golpe = Game.blast(s, a, 11, 5).filter(func(g): return g.id == "nico")[0]
	ok(golpe.dmg == 0 and golpe.burbuja and golpe.va == null, "la burbuja la para")
	a.acted = false
	var vida: int = nico.hp
	Game.act_charge(s, a, 11, 5)
	ok(nico.hp == vida and int(nico.get("burbuja", 0)) == 0, "y se gasta")
	# las partidas guardadas con los nombres de antes
	a.skills = ["minasExtra", "minaYPaso", "minaAmiga"]
	Game._sin_viejas(a.skills)
	ok(a.skills == ["cargasExtra", "cargaYPaso", "cargaAmiga"], "lo aprendido con el nombre viejo sigue valiendo: %s" % [a.skills])


func el_montacargas() -> void:
	print("el montacargas")
	var s := nueva(1, null, CUATRO)
	ok(Game.tile_at(s, 5, 14) == "Ó" and Game.walkable(s, 5, 14) and Game.tile_at(s, 7, 13) == "Ñ" and not Game.walkable(s, 7, 13), "la plataforma se pisa y el mando no")
	var campo := Game.distance_field(s, [[2, 4]])
	ok(campo.has(Game.key(8, 13)) and campo.has(Game.key(5, 13)), "se llega a pie")
	var nico := poner(s, "nico", 9, 13)
	ok(not Game.commands_at(s, nico).montacargas, "a dos casillas no se enciende")
	nico.x = 8
	ok(Game.commands_at(s, nico).montacargas, "desde al lado, sí")
	for id in ["maidana", "noemi", "greta"]: poner(s, id, 1, 4 + ["maidana", "noemi", "greta"].find(id))
	var lejos: Dictionary = Game.unit_at(s, 20, 20)
	var arriba: Dictionary = Game.unit_at(s, 13, 3)
	ok(int(Game.heat_of(s, lejos).calor) == 0, "apagado, a uno que está lejos no le llega nada")
	var hay: int = lejos.hielo.n
	var ev := Game.act_lift(s, nico)
	ok(evento(ev, "lift") != null and nico.acted and Game.lift_on(s) and evento(ev, "xp") != null, "se enciende: %s" % [ev.map(func(e): return e.t)])
	ok(int(lejos.hielo.n) == hay - 2 and lejos.hielo.de == ["motor"], "y ahí mismo le llega a todo el depósito: %s" % [lejos.hielo])
	ok(arriba.hielo.de.is_empty(), "pero no a lo que quedó en la galería")
	nico.acted = false
	ok(not Game.commands_at(s, nico).montacargas, "una sola vez")
	Game.end_phase(s)
	ok(int(lejos.hielo.n) == hay - 2 and int(lejos.hielo.racha) == 1, "al terminar el turno no le saca dos veces: %s" % [lejos.hielo])
	Game.end_phase(s)
	ok(not lejos.has("hielo") or int(lejos.hielo.n) == hay - 5, "y al empezar el que sigue, 2 más y 1 por la racha: %s" % [lejos.get("hielo")])
	ok(s.result == null, "y con el depósito lleno, no sube nadie")


func el_escudo() -> void:
	print("el escudo")
	var s := nueva(1, null, ["noemi", "nico", "maidana", "greta"])
	sin_enjambre(s)
	bicho(s, "perforador", 24, 4, 16)
	despertar(s, "lucio", "noemi")
	s.turn += 5
	for id in ["maidana", "greta", "noemi"]: poner(s, id, 1, 3 + ["maidana", "greta", "noemi"].find(id))
	var l := poner(s, "lucio", 4, 5)
	var n := poner(s, "nico", 4, 4)
	n.hp = n.maxhp
	var e := bicho(s, "cortador", 5, 4)
	Game.level_up(e, 3)
	e.skl = 60
	var vida: int = l.hp
	var ev := Game.act_attack(s, e, n)
	var golpes: Array = ev.filter(func(x): return x.t == "strike" and x.from == e.id)
	ok(n.hp == n.maxhp and l.hp < vida, "el golpe lo recibe él: Nico %d/%d, Lucio %d de %d" % [n.hp, n.maxhp, l.hp, vida])
	ok(golpes.all(func(x): return x.to == "lucio" and x.cubre == "nico"), "y se sabe por quién: %s" % [golpes])
	ok(ev.any(func(x): return x.t == "strike" and x.from == "nico"), "Nico contesta igual")
	poner(s, "lucio", 5, 5)
	if not e.alive: e = bicho(s, "cortador", 5, 4)
	e.hp = e.maxhp
	e.skl = 60
	e.acted = false
	Game.act_attack(s, e, n)
	ok(n.hp < n.maxhp, "en diagonal no llega")
	poner(s, "lucio", 4, 5)
	l.skills.append("contragolpe")
	l.hp = l.maxhp
	if not e.alive: e = bicho(s, "cortador", 5, 4)
	n.str = 0
	e.maxhp = 60
	e.hp = 60
	e.skl = 60
	e.acted = false
	ev = Game.act_attack(s, e, n)
	ok(evento(ev, "rebote") != null and evento(ev, "rebote").dmg == 3, "con Contragolpe, el que pega se lastima: %s" % [evento(ev, "rebote")])
	var antes: int = Game._golpe(s, e, l, Game.weapon_of(e), e.x, e.y, l.x, l.y).dmg
	l.skills.append("escudoFirme")
	l.hp = l.maxhp
	e.hp = e.maxhp
	ev = Game.act_attack(s, e, n)
	var uno = ev.filter(func(x): return x.t == "strike" and x.from == e.id)[0]
	ok(uno.dmg == maxi(0, antes - 3), "y con Escudo firme recibe tres menos: %d y %d" % [antes, uno.dmg])


func las_partes() -> void:
	print("el recorrido")
	var s := nueva(1, null, CUATRO)
	ok(Game.look_around(s).is_empty(), "al entrar no hay nada que descubrir")
	poner(s, "nico", 11, 4)
	var ev := Game.look_around(s)
	ok(ev.map(func(x): return x.id) == ["galeria"], "la galería: %s" % [ev])
	ok(Game.look_around(s).is_empty(), "una sola vez")
	poner(s, "nico", 23, 3)
	ev = Game.look_around(s)
	ok(evento(ev, "berth_seen") != null and evento(ev, "berth_seen").id == "amparo" and s.tiles[2][26] == "Ú", "aparece la cuna de Amparo: %s" % [ev])
	poner(s, "nico", 30, 16)
	ev = Game.look_around(s)
	ok(evento(ev, "berth_seen") != null and evento(ev, "berth_seen").id == "lucio", "y la de Lucio")
	# nadie queda encerrado: todo se alcanza a pie
	var campo := Game.distance_field(s, [[2, 4]])
	for p in [[25, 2], [28, 17], [4, 17], [9, 3]]: ok(campo.has(Game.key(p[0], p[1])), "se llega a pie a %s" % [p])


# A quién ataca el enjambre: a quien pueda matar; si no, a quien más le duela sin que la respuesta lo
# mate; y si no hay otra cosa, igual. Nunca se queda parado al lado de alguien.
func a_quien_atacan() -> void:
	print("a quién atacan")
	var s := nueva(1, null, ["noemi", "nico", "maidana", "greta"])
	sin_enjambre(s)
	for id in ["nico", "greta", "noemi"]: poner(s, id, 30, 15 + ["nico", "greta", "noemi"].find(id))
	var m := poner(s, "maidana", 4, 4)
	m["def"] = 60
	m.str = 60
	var r := bicho(s, "roedor", 6, 4)
	r["ai"] = "hunt"
	var p: Dictionary = AI.plan_enemy(s, r)
	ok(int(Game.forecast(s, r, m, 5, 4).out.dmg) == 0 and p.action != null and p.action.target == "maidana", "aunque no le haga nada y la respuesta lo mate, ataca: %s" % [p])
	Tunel._aplicar(s, r, p)
	ok(not r.alive or r.acted, "y pega de verdad")
	# entre dos: a quien le duele y no lo mata, antes que a quien le duele más pero lo mata
	sin_enjambre(s)
	var e := bicho(s, "cortador", 5, 5)
	e["ai"] = "hunt"
	e.skl = 60
	m["def"] = 0
	m.hp = m.maxhp
	m.str = 60
	m.skl = 60
	var n := poner(s, "noemi", 6, 4)
	n["def"] = 4
	n.hp = n.maxhp
	n.str = 0
	e.str = 6
	p = AI.plan_enemy(s, e)
	ok(p.action != null and p.action.target == "noemi", "prefiere a quien no lo mata al responder: %s" % [p.action])
	m.str = 0
	m.hp = m.maxhp
	p = AI.plan_enemy(s, e)
	ok(p.action.target == "maidana", "sin ese riesgo, a quien más daño le hace: %s" % [p.action])
	m.str = 60
	m.hp = 1
	p = AI.plan_enemy(s, e)
	ok(p.action.target == "maidana", "y a quien puede matar, antes que a nadie: %s" % [p.action])
	# la habilidad del mosquito es la misma que puede aprender Nico
	sin_enjambre(s)
	m.hp = m.maxhp
	poner(s, "noemi", 30, 17)
	var q := bicho(s, "mosquito", 32, 11)
	ok(Game.skills_of(q) == ["pasoLigero"] and Game.skills_of(r).is_empty(), "el mosquito trae Paso ligero, y el roedor nada: %s" % [Game.skills_of(q)])
	poner(s, "maidana", 32, 10)
	poner(s, "nico", 33, 10)
	poner(s, "greta", 31, 10)
	ok(Game.reachable(s, q).has(Game.key(32, 9)), "y pasa entre la tripulación")
	q.cls = "roedor"
	ok(not Game.reachable(s, q).has(Game.key(32, 9)), "por donde otro no pasa")


func como_termina() -> void:
	print("cómo termina")
	var s := nueva(1, null, ["noemi", "nico", "maidana", "greta"])
	var calientes := 0                            # los que despierta el calor de las cunas
	for id in ["duarte", "amparo", "lucio"]:
		for e in despertar(s, id, "noemi"): calientes += e.ids.size() if e.t == "awake" else 0
	ok(s.result == null, "con los tres despiertos y el enjambre en el depósito, sigue")
	var f := Game.frost_left(s)
	ok(f.duermen == 0 and f.deposito == 20 and f.despiertos == 6 + calientes and not f.marcha, "lo que falta: %s" % [f])
	for u in enjambre(s):
		if Game.in_depot(s, u.x, u.y) or not u.has("hielo"): u.alive = false
	var quedan := enjambre(s).size()
	pasar(s)
	ok(s.result == null, "limpio el depósito, falta con qué subir")
	poner(s, "nico", 8, 13)
	Game.act_lift(s, u_de(s, "nico"))
	ok(s.result == "victory" and enjambre(s).size() == quedan and quedan == 33 - calientes, "con el montacargas en marcha y sin ninguno despierto, se gana; lo que quedó congelado, quedó: %d" % enjambre(s).size())
	var l: Dictionary = Game.legado(s)
	ok(l.heladas.get("cortador", 0) > 0 and int(l.heladas.values().reduce(func(a, b): return a + b, 0)) == quedan, "y queda anotado: %s" % [l.heladas])
	ok(l.relevos.duarte.por == "noemi" and l.relevos.size() == 3, "quién despertó a cada uno: %s" % [l.relevos])
	for id in ["duarte", "amparo", "lucio", "quiroga", "ibarra", "robles", "clara", "dante", "noemi"]: ok(l.tripulacion.has(id), "%s sigue en la tripulación" % id)
	ok(l.lealtad.has("duarte") and l.lealtad.has("lucio"), "con su lealtad: %s" % [l.lealtad])
	ok(l.caidos.is_empty(), "y sin caídos: %s" % [l.caidos])
	# sin los tres, no
	s = nueva(1, null, ["noemi", "nico", "maidana", "greta"])
	sin_enjambre(s)
	pasar(s)
	ok(s.result == null, "sin despertar a los tres no termina")
	# derrota
	for u in nuestros(s): Game._kill(s, u, [], "combat")
	var ev := []
	Game._check_result(s, ev)
	ok(s.result == "defeat" and s.reason == "todos", "si caen todos los de abajo, se pierde")


func los_dormidos() -> void:
	print("los que siguen dormidos")
	var s0: Dictionary = Game.create_game(Data.chapter("chapter_casco"), 3)
	s0.result = "victory"
	var l: Dictionary = Game.legado(s0)
	l.tripulacion.erase("robles")
	l.caidos.append({"id": "robles", "name": "Robles", "dormido": true})
	var s := nueva(2, l, ["noemi", "nico", "maidana", "greta"])
	ok(not Game.can_go(s).has("robles"), "quien duerme no baja")
	var c: Array = s.cunas.filter(func(x): return x.id == "robles")
	ok(c.size() == 1 and s.tiles[c[0].y][c[0].x] == "Ú", "está en su cuna")
	ok(Game.still_asleep(s).size() == 3, "y no hace falta para terminar")
	despertar(s, "robles", "nico")
	var r := u_de(s, "robles")
	ok(r != null and r.cls == "teniente" and int(r.lvl) >= 4, "se lo puede despertar: %s" % [r.lvl if r != null else null])
	ok(not s.contado.has("robles"), "y no toma partido por lo que le cuenten")
	for u in s.units: if u.team == "enemy": u.alive = false
	s.result = "victory"
	var d: Dictionary = Game.legado(s)
	ok(d.tripulacion.has("robles") and not d.caidos.any(func(x): return x.id == "robles"), "desde ahí es uno más: %s" % [d.caidos])
	# la sala de relevo perdida: más de ellos
	var l2: Dictionary = Game.legado(s0)
	l2.salas = ["nave2"]
	var t := nueva(2, l2)
	ok(enjambre(t).size() == 63, "si la sala de relevo se había perdido, hay cuatro más: %d" % enjambre(t).size())
	ok(enjambre(t).all(func(u): return Game.walkable(t, u.x, u.y)), "todos parados en algún lado")


func los_elencos() -> void:
	print("los elencos guardados")
	var datos: Array = ["nave1", "nave2", "cosecha", "tunel", "nave3", "casco", "helada"].map(func(id): return Data.chapter("chapter_" + id))
	var s := nueva(1, null, ["noemi", "nico", "maidana", "greta"])
	for id in ["duarte", "amparo", "lucio"]: despertar(s, id, "noemi")
	u_de(s, "duarte").lvl = 9
	for u in enjambre(s): u.alive = false
	s.result = "victory"
	var l: Dictionary = Game.legado(s)
	var otra: Dictionary = Elenco.para(l, 5, datos)
	ok(not otra.tripulacion.has("duarte") and otra.fichas.has("duarte") and not otra.has("relevos"), "antes del 7, los tres siguen dormidos")
	var de_nuevo: Dictionary = Elenco.para(l, 6, datos)
	var t := nueva(1, de_nuevo, ["noemi", "nico", "maidana", "greta"])
	ok(Game.still_asleep(t).size() == 3, "al volver a jugarlo, hay que despertarlos")
	despertar(t, "duarte", "noemi")
	ok(int(u_de(t, "duarte").lvl) == 9, "y recuperan lo que habían aprendido: %s" % u_de(t, "duarte").lvl)


# ---------- un jugador automático ----------

# Juega como quien no tiene apuro: primero lo que esté despierto; después, a la cuna que siga o a
# lo que quede en el depósito, rompiendo lo congelado que tenga de paso.
static func _paradas(s: Dictionary, u: Dictionary) -> Array:
	var occ := Game.occupancy(s)
	return Game.reachable(s, u, occ).values().filter(func(n): return Game.can_stop(occ, u, n.x, n.y))


static func _pegar(s: Dictionary, u: Dictionary, threat: Array, congelados: bool) -> bool:
	var mejor = null
	for n in _paradas(s, u):
		var riesgo: float = AI.threat_at(s, threat, u, n.x, n.y)
		for t in Game.targets_from(s, u, n.x, n.y):
			if t.team != "enemy" or (t.has("hielo") and not congelados): continue
			var f := Game.forecast(s, u, t, n.x, n.y)
			if f.out == null: continue
			var sc: float = Game.expected_damage(f.out)
			if f.out.dmg * f.out.times >= t.hp: sc += 8.0 * f.out.hit / 100.0
			sc -= Game.expected_damage(f.back) * 0.7 + riesgo * (0.15 if u.hp * 2 > u.maxhp else 0.6)
			if f.back != null and f.back.dmg * f.back.times >= u.hp: sc -= 30.0
			if mejor == null or sc > mejor.sc: mejor = {"sc": sc, "n": n, "t": t}
	if mejor == null or mejor.sc <= 0.0: return false
	Game.move_unit(s, u, mejor.n.x, mejor.n.y)
	Game.act_attack(s, u, mejor.t)
	return true


# Una carga, si alcanza a tres o más del enjambre (o voltea a dos) y a nadie de los nuestros.
static func _lanzar(s: Dictionary, u: Dictionary) -> bool:
	if Game.charges_left(u) <= 0 or Game.dizzy(s, u): return false
	var mejor = null
	for n in _paradas(s, u):
		var antes := [u.x, u.y]
		u.x = n.x
		u.y = n.y
		for k in Game.charge_tiles(s, u, n.x, n.y):
			var sc := 0.0
			for g in Game.blast(s, u, Game.key_x(k), Game.key_y(k)):
				if Game.friendly(u, Game.unit_by_id(s, g.id)): sc -= 10.0
				else: sc += 1.0 + (1.0 if int(g.queda) == 0 or (g.va != null and g.va.hoyo) else 0.0)
			if sc >= 3.0 and (mejor == null or sc > mejor.sc): mejor = {"sc": sc, "n": n, "k": k}
		u.x = antes[0]
		u.y = antes[1]
	if mejor == null: return false
	Game.move_unit(s, u, mejor.n.x, mejor.n.y)
	Game.act_charge(s, u, Game.key_x(mejor.k), Game.key_y(mejor.k))
	return true


static func _hacia(s: Dictionary, u: Dictionary, metas: Array) -> void:
	var campo := Game.distance_field(s, metas)
	var mejor = null
	for n in _paradas(s, u):
		var d: int = campo.get(Game.key(n.x, n.y), 999)
		if mejor == null or d < mejor.d: mejor = {"d": d, "n": n}
	if mejor != null: Game.move_unit(s, u, mejor.n.x, mejor.n.y)


static func _aprender(s: Dictionary) -> void:
	for u in nuestros(s):
		while int(u.get("pend", 0)) > 0:
			var o: Array = Game.skill_options(u)
			if o.is_empty(): break
			Game.pick_skill(s, u, o[0])


static func turno(s: Dictionary) -> void:
	Game.look_around(s)
	_aprender(s)
	var destino := []
	var falta: Array = Game.still_asleep(s)
	var limpio: bool = Game.frost_left(s).deposito == 0
	if not falta.is_empty(): destino = [[falta[0].x, falta[0].y]]
	elif limpio and not Game.lift_on(s): destino = [s.lift.mando]
	else:
		for e in enjambre(s): if Game.in_depot(s, e.x, e.y) or not e.has("hielo"): destino.append([e.x, e.y])
	var alrededor := []
	for p in destino: for j in range(4):
		if Game.walkable(s, p[0] + Game.DIR_X[j], p[1] + Game.DIR_Y[j]): alrededor.append([p[0] + Game.DIR_X[j], p[1] + Game.DIR_Y[j]])
	for u in nuestros(s):
		if u.acted or not u.alive or s.result != null: continue
		if u.hp * 2 < u.maxhp:                       # se cura quien puede
			var c := Game.commands_at(s, u)
			if not c.get("adre", []).is_empty() and c.adre.any(func(x): return x.id == u.id):
				Game.act_adrenaline(s, u, u)
				continue
		var threat := AI.build_threat(s)
		if int(Game.class_of(u).get("heal", 0)) > 0:
			var cura = null
			for n in _paradas(s, u):
				for t in Game.commands_at(s, u, n.x, n.y).heal:
					if t.maxhp - t.hp >= 8 and (cura == null or t.maxhp - t.hp > cura.n): cura = {"n": t.maxhp - t.hp, "p": n, "t": t}
			if cura != null:
				Game.move_unit(s, u, cura.p.x, cura.p.y)
				Game.act_heal(s, u, cura.t)
				continue
		if not Game.dizzy(s, u) and _pegar(s, u, threat, false): continue
		var hecho := false
		if limpio and not Game.dizzy(s, u):
			for n in _paradas(s, u):
				if not Game.lift_near(s, n.x, n.y): continue
				Game.move_unit(s, u, n.x, n.y)
				Game.act_lift(s, u)
				hecho = true
				break
		if hecho: continue
		if _lanzar(s, u): continue
		for n in _paradas(s, u):
			var c: Array = [] if Game.dizzy(s, u) else Game.berths_near(s, n.x, n.y)
			if c.is_empty(): continue
			Game.move_unit(s, u, n.x, n.y)
			Game.act_wake(s, u, c[0])
			hecho = true
			break
		if hecho: continue
		if not Game.dizzy(s, u) and _pegar(s, u, threat, true): continue
		if not alrededor.is_empty(): _hacia(s, u, alrededor)
		Game.act_wait(s, u)
		Game.look_around(s)


static func jugar(semilla: int, legado = null, bajan = null, ver: bool = false) -> Dictionary:
	var s := nueva(semilla, legado, bajan)
	var despiertan := 0
	var mas := 0
	while s.result == null and s.turn < TOPE:
		turno(s)
		if s.result != null: break
		for e in enemigos(s): if e.t == "awake": despiertan += e.ids.size()
		mas = maxi(mas, enjambre(s).filter(func(e): return not e.has("hielo")).size())
		if ver: print("    turno %d: %s · %s" % [s.turn, nuestros(s).map(func(u): return "%s %d/%d (%d,%d)" % [u.name, u.hp, u.maxhp, u.x, u.y]), Game.frost_left(s)])
	return {"s": s, "despiertan": despiertan, "mas": mas}


func medir(n: int, args: Array) -> void:
	var casos := [["Maidana y Nico", null, null], ["Maidana y Noemí", null, ["maidana", "noemi"]], ["Dante y Robles", null, ["dante", "robles"]], ["Noemí y Greta", null, ["noemi", "greta"]],
		["cuatro bajas", legado_con({"mueren": ["maidana", "nico", "dante", "robles"]}), null], ["Nico y Clara", null, ["nico", "clara"]], ["cuatro abajo", null, CUATRO]]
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
		var despiertan := 0
		var mas := 0
		var peor := {}
		for k in range(n):
			var r := jugar(100 + k, casos[i][1], casos[i][2], ver == i and k == 0)
			if r.s.result == "victory": gana += 1
			peor[str(r.s.reason)] = int(peor.get(str(r.s.reason), 0)) + 1
			turnos += r.s.turn
			bajas += r.s.units.filter(func(u): return u.team == "player" and not u.alive).size()
			despiertan += r.despiertan
			mas += r.mas
		print("  %s: gana %d de %d, %.1f turnos, %.1f bajas, despiertan %.1f, a la vez %.1f  %s" % [casos[i][0], gana, n, float(turnos) / n, float(bajas) / n, float(despiertan) / n, float(mas) / n, peor])


func _init() -> void:
	var args := Array(OS.get_cmdline_user_args())
	if args.size() > 1 and args[0] == "medir":
		medir(int(args[1]), args.slice(2))
		quit(0)
		return
	quienes_bajan()
	el_hielo()
	los_golpes()
	en_el_momento()
	el_cupo()
	las_cunas()
	lo_que_les_cuentan()
	el_gancho()
	las_cargas()
	el_escudo()
	las_partes()
	el_montacargas()
	a_quien_atacan()
	como_termina()
	los_dormidos()
	los_elencos()
	print("%d pruebas, %d fallas" % [pruebas, fallas])
	quit(1 if fallas > 0 else 0)
