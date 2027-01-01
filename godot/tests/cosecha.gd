extends SceneTree
# La sala de agricultura (campaña de la nave, capítulo 3: La última cosecha). Comprueba las
# reglas propias del capítulo: los canteros y cómo los toma la plaga, cosechar, quemar y
# defender, las cajas y la antesala, el perforador que arrasa con todo, el cierre de la
# compuerta y la despensa que pasa al resto de la campaña. Después lo juega con un jugador
# automático sencillo, para medir cuánta comida se salva y cuánta gente cuesta.
#
#   godot --headless --path godot --script res://tests/cosecha.gd -- [partidas] [ver=texto] [parte=0/3]
#
# Con 0 partidas solo comprueba las reglas. «ver=madura» dibuja, turno por turno, la primera
# partida de los casos que llevan esa palabra en el nombre. «parte=0/3», «1/3» y «2/3»
# reparten los casos para medirlos a la vez.

const Data = preload("res://src/data/data.gd")
const Game = preload("res://src/core/game.gd")
const AI = preload("res://src/core/ai.gd")

const CAPITULO := "chapter_cosecha"
const TOPE := 20

var fallas := 0
var pruebas := 0
var parte := 0
var partes := 1
var casos_vistos := 0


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
	var u: Dictionary = Game._make_unit({"cls": cls, "team": "enemy", "x": x, "y": y, "ai": "plaga" if cls == "roedor" else "hunt"}, 0)
	u.id = "%s_t%d" % [cls, s.units.size()]
	s.units.append(u)
	return u


static func cantero(s: Dictionary, id: String) -> Dictionary:
	return Game.bed_by_id(s, id)


# Que nada brote por su cuenta: para mirar una regla sola.
static func sin_brotes(s: Dictionary) -> void:
	for b in s.canteros: b.sale = 999


static func _aplicar(s: Dictionary, u: Dictionary, p: Dictionary) -> Array:
	Game.move_unit(s, u, p.x, p.y)
	if p.action != null and p.action.type == "attack":
		return Game.act_attack(s, u, Game.unit_by_id(s, p.action.target))
	return Game.act_wait(s, u)


static func enemigos(s: Dictionary) -> Array:
	var ev: Array = Game.end_phase(s)
	if s.result != null or s.phase != "enemy": return ev
	for e in AI.ai_order(s, "enemy"):
		if not Game.on_map(e) or s.result != null: continue
		ev.append_array(_aplicar(s, e, AI.plan_enemy(s, e)))
	if s.result == null: ev.append_array(Game.end_phase(s))
	return ev


# Pasa el turno entero sin que nadie se mueva.
static func pasar(s: Dictionary) -> Array:
	var ev: Array = Game.end_phase(s)
	if s.result == null: ev.append_array(Game.end_phase(s))
	return ev


static func hasta_el_turno(s: Dictionary, n: int) -> void:
	while s.result == null and int(s.turn) < n: pasar(s)


static func evento(ev: Array, t: String) -> Variant:
	for e in ev:
		if e.t == t: return e
	return null


static func legado_con(caidos: Array, despiertan: int = 2) -> Dictionary:
	var s1: Dictionary = Game.create_game(Data.chapter("chapter_nave1"), 3)
	for id in caidos: Game._kill(s1, Game.unit_by_id(s1, id), [], "combat")
	s1.result = "victory"
	var s2: Dictionary = Game.create_game(Data.chapter("chapter_nave2"), 3, Game.legado(s1))
	Game.decidir(s2, Data.chapter("chapter_nave2"), "capsulas", despiertan)
	sin_enjambre(s2)
	Game._despertar(s2, [])
	s2.result = "victory"
	return Game.legado(s2)


# ---------- las reglas ----------

func el_mapa() -> void:
	var s := nueva()
	ok(s.kind == "cosecha" and s.canteros.size() == 8, "ocho canteros")
	ok(Game.beds_in(s, "infestado") == 2 and Game.beds_in(s, "sano") == 6, "dos arrancan infestados")
	for b in s.canteros:
		var bien := true
		for y in range(b.y0, b.y1 + 1):
			for x in range(b.x0, b.x1 + 1):
				if s.tiles[y][x] != Game.LETRA_DE[b.estado]: bien = false
		ok(bien, "el rectángulo de %s coincide con el mapa" % b.id)
	var sueltas := 0
	for y in range(s.h):
		for x in range(s.w):
			if s.tiles[y][x] in ["1", "2"] and Game.bed_at(s, x, y) == null: sueltas += 1
	ok(sueltas == 0, "no hay tierra plantada fuera de los canteros")
	for u in s.units:
		ok(Game.walkable(s, u.x, u.y), "%s empieza en una casilla que se pisa" % u.id)
		ok(Game.unit_at(s, u.x, u.y) != null and is_same(Game.unit_at(s, u.x, u.y), u), "y solo: " + u.id)
	ok(Game.unit_by_id(s, "clara") != null and Game.unit_by_id(s, "dante") != null and Game.unit_by_id(s, "robles") == null, "sin partida anterior están los del protocolo")
	ok(Game.unit_by_id(s, "vera") == null, "Vera no es una pieza que se mueva")
	# todo lo que se pisa está comunicado, antes y después de que pase el perforador
	for cuando in ["antes", "después"]:
		if cuando == "después":
			sin_enjambre(s)
			Game._sale_el_coloso(s, [])
			Game._cruza_el_coloso(s, [])
		var campo := Game.distance_field(s, [[11, 15]])
		for y in range(s.h):
			for x in range(s.w):
				if Game.walkable(s, x, y) and not campo.has(Game.key(x, y)): ok(false, "%s: no se llega a %d,%d" % [cuando, x, y])
	pruebas += 1


func la_plaga() -> void:
	var s := nueva()
	sin_enjambre(s)
	sin_brotes(s)
	var tomates := cantero(s, "tomates")
	var r := bicho(s, "roedor", 3, 7)
	var ev := pasar(s)
	ok(tomates.mordido and tomates.estado == "sano" and evento(ev, "bite").bed == "tomates", "un turno con un bicho adentro: queda marcado")
	ev = pasar(s)
	ok(tomates.estado == "infestado" and evento(ev, "infest").bed == "tomates", "al segundo se infesta")
	ok(s.tiles[7][3] == "2", "y cambian sus casillas")
	ok(Game.sprout_in(s, tomates) == 1, "suelta el primero al final del turno que viene: %d" % Game.sprout_in(s, tomates))
	# si se lo saca a tiempo, no pasa nada
	var papas := cantero(s, "papas")
	r.x = 18
	pasar(s)
	ok(papas.mordido, "marcado")
	r.alive = false
	pasar(s)
	ok(not papas.mordido and papas.estado == "sano", "sin nadie adentro, se le pasa")
	# defenderlo: con alguien parado adentro no prende
	var s2 := nueva()
	sin_enjambre(s2)
	sin_brotes(s2)
	bicho(s2, "roedor", 18, 7)
	poner(s2, "maidana", 17, 6)
	for i in 3: pasar(s2)
	ok(cantero(s2, "papas").estado == "sano" and not cantero(s2, "papas").mordido, "con alguien adentro, la plaga no prende")
	# la IA: el roedor va al cantero sano y no pelea; los demás cazan
	var s3 := nueva()
	sin_enjambre(s3)
	sin_brotes(s3)
	var e := bicho(s3, "roedor", 8, 5)
	poner(s3, "quiroga", 8, 6)
	Game.start_phase(s3, "enemy")
	var p := AI.plan_enemy(s3, e)
	var b = Game.bed_at(s3, p.x, p.y)
	ok(p.action == null and b != null and b.estado == "sano", "el roedor se mete en un cantero, no pelea")
	Game.move_unit(s3, e, p.x, p.y)
	p = AI.plan_enemy(s3, e)
	ok(p.x == e.x and p.y == e.y, "y ahí se queda")
	for c in s3.canteros:
		if c.estado == "sano": Game._poner_estado(s3, c, "quemado")
	poner(s3, "nico", e.x, e.y + 1)
	p = AI.plan_enemy(s3, e)
	ok(p.action != null and p.action.target == "nico", "sin canteros sanos, muerde a la gente")


func los_brotes() -> void:
	var s := nueva()
	sin_enjambre(s)
	var ev := pasar(s)
	var sp = evento(ev, "spawn")
	ok(sp != null and sp.bed == "maiz" and Game.bed_at(s, sp.x, sp.y).id == "maiz", "el maíz suelta uno al final del primer turno, dentro del cantero")
	ev = pasar(s)
	ok(evento(ev, "spawn").bed == "frijoles", "los frijoles, al final del segundo")
	ev = pasar(s)
	ok(evento(ev, "spawn").bed == "maiz", "y se turnan, cada dos")
	var s2 := nueva()
	sin_enjambre(s2)
	for i in int(s2.spawn.max): bicho(s2, "cortador", 1 + i, 4)
	ev = pasar(s2)
	ok(evento(ev, "spawn") == null, "con el tope de enjambre no nace nadie más")


func cosechar() -> void:
	var s := nueva()
	sin_enjambre(s)
	sin_brotes(s)
	var u := poner(s, "noemi", 11, 11)
	var c := Game.commands_at(s, u)
	ok(c.cosechar != null and c.cosechar.id == "calabazas", "parada en un cantero sano, puede cosechar")
	ok(Game.commands_at(s, u, 1, 9).cosechar == null, "en un sendero, no")
	ok(Game.commands_at(s, u, 4, 3).cosechar == null, "ni en uno infestado")
	var calabazas := cantero(s, "calabazas")
	ok(Game.yield_of(s, calabazas) == 1, "verde rinde una caja")
	var ev := Game.act_harvest(s, u, calabazas)
	ok(calabazas.estado == "cosechado" and s.tiles[11][11] == "3" and u.has("carga") and s.cajas.size() == 1 and u.acted, "se lleva la caja y el cantero queda vacío")
	ok(evento(ev, "xp").n == Game.XP_OBJETIVO, "y gana experiencia")
	ok(Game.commands_at(s, u).attack.is_empty(), "con una caja no pelea")
	ok(Game.mov_of(u) == int(u.mov) - 1, "y anda una casilla menos")
	# maduro rinde dos: una en brazos y otra en el piso
	var n := poner(s, "nico", 11, 3)
	var trigo := cantero(s, "trigo")
	ok(Game.yield_of(s, trigo) == 2, "el trigo ya está maduro")
	Game.act_harvest(s, n, trigo)
	ok(s.cajas.size() == 3 and Game.crate_at(s, 11, 3) != null and n.has("carga"), "dos cajas: una en brazos y otra en el piso")
	var m := poner(s, "maidana", 11, 3)
	n.x = 11
	n.y = 4
	ok(Game.commands_at(s, m).cargar != null, "la del piso la levanta otro")
	Game.act_carry(s, m, Game.commands_at(s, m).cargar)
	ok(m.has("carga") and Game.crate_at(s, 11, 3) == null, "y se la lleva")
	# un cantero cosechado no se infesta ni se vuelve a cosechar
	bicho(s, "roedor", 10, 3)
	for i in 3: pasar(s)
	ok(trigo.estado == "cosechado", "donde no hay nada plantado la plaga no prende")
	ok(Game.food_of(s) == 0 and Game.food_out(s) == 3, "todavía no hay nada a salvo")
	# las cajas a salvo
	poner(s, "nico", 11, 14)
	ok(Game.food_of(s) == 0 and Game.food_out(s) == 3, "en el arco, donde baja la compuerta, todavía no cuenta")
	ok(not Game.commands_at(s, n).soltar, "ni se la puede dejar ahí")
	poner(s, "nico", 11, 15)
	ok(Game.food_of(s) == 1 and Game.commands_at(s, n).soltar, "en brazos de alguien que está en la antesala, cuenta")
	n.acted = false
	ev = Game.act_drop(s, n)
	ok(Game.food_of(s) == 1 and evento(ev, "xp") != null, "y dejada en el piso, también")
	poner(s, "maidana", 11, 15)
	ok(Game.commands_at(s, m).soltar, "se pueden apilar en la misma casilla")
	Game.act_drop(s, m)
	ok(Game.food_of(s) == 2, "dos a salvo")
	# de mano en mano: quien llega al lado de alguien que lleva una caja se la puede tomar
	var s2 := nueva()
	sin_enjambre(s2)
	var g := poner(s2, "greta", 11, 11)
	Game.act_harvest(s2, g, cantero(s2, "calabazas"))
	var d := poner(s2, "dante", 11, 13)
	ok(Game.commands_at(s2, d).tomar.is_empty(), "de lejos no se toma nada")
	Game.move_unit(s2, d, 11, 12)
	c = Game.commands_at(s2, d)
	ok(c.tomar.size() == 1 and is_same(c.tomar[0], g) and c.pasar.is_empty() and not c.soltar, "al lado de quien lleva una caja, la puede tomar")
	ok(Game.commands_at(s2, g).tomar.is_empty() and Game.commands_at(s2, g).pasar.size() == 1, "y quien la lleva solo la puede pasar")
	g.acted = false
	ev = Game.act_take(s2, d, g)
	ok(d.get("carga") == s2.cajas[0].id and not g.has("carga") and s2.cajas[0].por == "dante", "la caja cambia de manos")
	ok(d.acted and not g.acted and evento(ev, "pass").to == "dante", "el turno lo gasta quien la toma")
	ok(Game.act_take(s2, d, g).is_empty(), "y de unas manos vacías no se toma nada")


func quemar() -> void:
	var s := nueva()
	sin_enjambre(s)
	sin_brotes(s)
	var g := poner(s, "greta", 7, 3)
	var c := Game.commands_at(s, g)
	ok(c.quemar.size() == 1 and c.quemar[0].id == "maiz", "desde al lado, Greta puede quemar el maíz")
	ok(Game.commands_at(s, g, 7, 4).quemar.is_empty(), "en diagonal no llega")
	ok(s.units.filter(func(u): return u.team == "player" and Game.on_map(u)).all(func(u): return Game.commands_at(s, u, 7, 2).quemar.size() == 1), "y cualquiera puede, lleve o no el soplete")
	ok(Game.commands_at(s, g, 5, 5).quemar.is_empty(), "a dos casillas, no")
	var r := bicho(s, "roedor", 4, 3)
	var k := bicho(s, "cortador", 5, 3)
	var ev := Game.act_burn(s, g, cantero(s, "maiz"))
	ok(cantero(s, "maiz").estado == "quemado" and s.tiles[3][4] == "4", "queda quemado")
	ok(not r.alive and k.alive and k.hp == k.maxhp - int(s.plaga.fuego), "el fuego mata al roedor y lastima al cortador")
	ok(evento(ev, "xp").n > Game.XP_OBJETIVO, "y lo que mata también le da experiencia")
	ok(Game.sprout_in(s, cantero(s, "maiz")) == -1, "de ahí no nace nada más")
	# desde adentro también, pero el fuego no distingue: alcanza a quien lo prende y a los suyos
	var s2: Dictionary = nueva()
	sin_enjambre(s2)
	sin_brotes(s2)
	var q := poner(s2, "quiroga", 17, 3)
	var n := poner(s2, "nico", 18, 2)
	var d := poner(s2, "dante", 15, 3)
	var fuego := int(s2.plaga.fuego)
	ok(Game.commands_at(s2, q).quemar.size() == 1, "se puede quemar desde adentro")
	q.hp = q.maxhp
	n.hp = fuego + 3
	d.hp = d.maxhp
	ev = Game.act_burn(s2, q, cantero(s2, "frijoles"))
	ok(cantero(s2, "frijoles").estado == "quemado", "prende en un turno, lo queme quien lo queme")
	ok(q.hp == q.maxhp - fuego and n.hp == 3, "y a los dos que estaban encima les saca %d, como a los bichos" % fuego)
	ok(d.hp == d.maxhp, "al de al lado no le hace nada")
	ok(evento(ev, "xp").id == "quiroga" and evento(ev, "xp").n == Game.XP_OBJETIVO, "herir a los propios no da experiencia")
	# y puede matar: a un compañero, o a quien lo prende
	var s4: Dictionary = nueva()
	sin_enjambre(s4)
	n = poner(s4, "nico", 5, 3)
	n.hp = fuego
	var dd := poner(s4, "dante", 7, 3)
	ev = Game.act_burn(s4, dd, cantero(s4, "maiz"))
	ok(not n.alive and evento(ev, "die").id == "nico" and evento(ev, "die").cause == "fire" and evento(ev, "xp").n == Game.XP_OBJETIVO, "con poca vida, el fuego mata a un compañero, y tampoco da experiencia")
	var q2 := poner(s4, "quiroga", 17, 3)
	q2.hp = 2
	ev = Game.act_burn(s4, q2, cantero(s4, "frijoles"))
	ok(not q2.alive and evento(ev, "xp") == null and s4.result == null, "o a quien lo prende")
	# si cae quien suelda, el relevo toma el soplete
	var s3 := nueva()
	ev = []
	Game._kill(s3, Game.unit_by_id(s3, "greta"), ev, "combat")
	ok(evento(ev, "relief") != null and Game.unit_by_id(s3, "nico").cls == "relevo", "si cae Greta, Nico toma el soplete")


func la_antesala() -> void:
	var s := nueva()
	sin_enjambre(s)
	var e := bicho(s, "cortador", 11, 13)
	for u in s.units:
		if u.team == "player": u.y = 16
	var ids := ["quiroga", "ibarra", "maidana", "noemi", "greta", "nico", "clara", "dante"]
	for i in ids.size(): poner(s, ids[i], 8 + i, 16)
	var alcanza := Game.reachable(s, e)
	ok(not alcanza.values().any(func(n): return Game.safe(s, n.x, n.y)), "el enjambre no cruza el arco")
	ok(not alcanza.values().any(func(n): return Game.in_gate(s, n.x, n.y)), "ni se para en él")
	poner(s, "quiroga", 11, 14)
	Game.start_phase(s, "enemy")
	var p := AI.plan_enemy(s, e)
	ok(p.action != null and p.action.target == "quiroga", "pero a quien se para en el arco le llega")
	poner(s, "quiroga", 8, 16)
	poner(s, "nico", 1, 9)
	e.x = 11
	e.y = 9
	p = AI.plan_enemy(s, e)
	ok(absi(p.x - 1) + absi(p.y - 9) < absi(e.x - 1) + absi(e.y - 9), "y va primero por quien está afuera")


func el_perforador() -> void:
	var s := nueva()
	sin_enjambre(s)
	sin_brotes(s)
	ok(Game.colossus_tiles(s).is_empty() and Game.colossus_in(s) == 7, "al principio nadie avisa nada")
	var ev := []
	while int(s.turn) < 6: ev = pasar(s)
	ok(evento(ev, "tremor") != null and evento(ev, "tremor").n == 2, "el turno 6 tiembla")
	var t := Game.colossus_tiles(s)
	ok(t.is_empty() and Game.rumbles(s), "pero no se marca nada: solo se oye")
	# quien esté en el camino
	var q := poner(s, "quiroga", 11, 2)
	var r := bicho(s, "cortador", 10, 2)
	q.hp = q.maxhp
	s.cajas.append({"id": "x1", "tipo": "comida", "x": 12, "y": 3, "por": ""})
	s.cajas.append({"id": "x2", "tipo": "comida", "x": 8, "y": 3, "por": ""})
	pasar(s)
	r.x = 10
	r.y = 2
	ev = pasar(s)
	ok(s.turn == 8 and evento(ev, "colossus").que == "sale" and s.tiles[2][11] == "!" and s.tiles[0][11] == "B", "el turno 8 rompe el casco y tapa el paso")
	ok(not Game.rumbles(s) and q.alive and q.hp == q.maxhp and not Game.colossus_tiles(s).has(Game.key(q.x, q.y)) and s.tiles[q.y][q.x] != "!", "a Quiroga lo empuja a un costado, sin lastimarlo: %d,%d" % [q.x, q.y])
	t = Game.colossus_tiles(s)
	ok(t.get(Game.key(11, 4)) == "paso" and t.get(Game.key(14, 7)) == "arbol" and t.get(Game.key(18, 7)) == "arbol", "y recién ahí se ve por dónde va a pasar y dónde va a caer el árbol, con todo un turno para salir")
	ok(r.alive and r.hp == r.maxhp and s.tiles[r.y][r.x] != "!", "al cortador también lo empuja: %d,%d" % [r.x, r.y])
	ok(s.cajas.size() == 2 and s.cajas.all(func(k): return Game.walkable(s, k.x, k.y)) and evento(ev, "crate_lost") == null, "y la caja que estaba en el medio queda al lado")
	r.x = 10
	r.y = 4
	s.cajas[0].x = 12
	s.cajas[0].y = 5
	q.hp = 4
	q.x = 11
	q.y = 5
	var d := poner(s, "dante", 14, 7)
	ev = pasar(s)
	ok(evento(ev, "colossus").que == "cruza" and s.flags.arrasada, "al final del turno cruza la sala")
	ok(q.alive and q.hp == 1, "no mata a nadie de la tripulación")
	ok(not r.alive and s.cajas.size() == 1 and s.cajas[0].id == "x2", "al cortador que quedó en el medio lo aplasta, y la caja se pierde")
	ok(d.hp < d.maxhp and s.tiles[d.y][d.x] != "6", "a quien le cae el árbol encima lo lastima")
	ok(s.tiles[7][11] == "7" and s.tiles[7][14] == "6" and s.tiles[4][11] == "*", "quedan el hoyo, el tronco y el piso roto")
	ok(Game.beds_in(s, "sano") == 0 and Game.beds_in(s, "infestado") == 0, "y se acabó la cosecha")
	ok(Game.commands_at(s, poner(s, "noemi", 11, 11)).cosechar == null, "ya no hay qué cosechar")
	ok(s.turn == 9 and Game.closing_in(s) == 4, "quedan cuatro turnos: %d" % Game.closing_in(s))
	ev = pasar(s)
	var suben: Array = ev.filter(func(x): return x.t == "spawn")
	ok(suben.size() == 2 and suben.all(func(x): return x.get("hoyo", false)), "por el hoyo suben dos por turno")
	# se adelanta si no queda nada que cuidar ni que llevar
	var s2 := nueva()
	sin_enjambre(s2)
	sin_brotes(s2)
	for b in s2.canteros: Game._poner_estado(s2, b, "quemado")
	pasar(s2)
	ok(Game.colossus_in(s2) == 2 and Game.rumbles(s2), "sin canteros sanos ni cajas, tiembla antes")
	pasar(s2)
	pasar(s2)
	ok(s2.tiles[2][11] == "!", "y dos turnos después ya está adentro")


func el_cierre() -> void:
	# se quedan todos adentro menos dos
	var s := nueva()
	sin_enjambre(s)
	sin_brotes(s)
	hasta_el_turno(s, 9)
	for u in s.units:
		if u.team == "player": u.x = 1 + s.units.find(u)
		if u.team == "player": u.y = 9
	poner(s, "ibarra", 11, 15)
	var n := poner(s, "noemi", 12, 15)
	s.cajas.append({"id": "y1", "tipo": "comida", "x": 12, "y": 14, "por": "noemi"})
	n["carga"] = "y1"
	s.cajas.append({"id": "y2", "tipo": "comida", "x": 5, "y": 10, "por": ""})
	# uno se queda justo en el umbral, con otra caja
	var d := poner(s, "dante", 10, 14)
	s.cajas.append({"id": "y3", "tipo": "comida", "x": 10, "y": 14, "por": "dante"})
	d["carga"] = "y3"
	ok(Game.still_inside(s).has(d), "quien está en el umbral todavía no salió")
	var antes: int = int(n.xp) + 100 * int(n.lvl)
	var ev := []
	while s.result == null:
		for e in enjambre(s): e.alive = false
		ev = pasar(s)
	ok(s.result == "victory" and s.reason == "cosecha" and s.turn == 12, "al terminar el turno 12 se cierra")
	ok(not d.alive, "quien quedó en el umbral, donde baja la compuerta, no se salva")
	ok(not n.has("carga") and ev.any(func(e): return e.t == "drop" and e.id == "noemi" and e.mesa), "lo que alguien tenía en brazos adentro se apoya al cerrar")
	ok(int(n.xp) + 100 * int(n.lvl) > antes, "y le da la misma experiencia que si lo hubiera dejado")
	var vivos: Array = s.units.filter(func(u): return u.team == "player" and u.alive).map(func(u): return u.id)
	vivos.sort()
	ok(vivos == ["ibarra", "noemi"], "quien quedó adentro muere: %s" % [vivos])
	ok(Game.food_of(s) == 1, "y solo cuenta la caja que estaba en la antesala")
	var l: Dictionary = Game.legado(s)
	ok(int(l.despensa) == 1 and l.caidos.size() == 6, "el legado lleva la despensa y los caídos")
	# si ya están todos, no se espera
	var s2 := nueva()
	sin_enjambre(s2)
	sin_brotes(s2)
	hasta_el_turno(s2, 9)
	var i := 0
	for u in s2.units:
		if u.team != "player": continue
		u.x = 8 + i
		u.y = 15
		i += 1
	Game.end_phase(s2)
	ok(s2.result == "victory" and s2.turn == 9, "con todos en la antesala, se cierra al terminar el turno")
	ok(Game.legado(s2).caidos.is_empty(), "sin bajas")
	# y si no llega nadie
	var s3 := nueva()
	sin_enjambre(s3)
	sin_brotes(s3)
	hasta_el_turno(s3, 9)
	for u in s3.units:
		if u.team == "player": u.y = 10
	while s3.result == null:
		for e in enjambre(s3): e.alive = false
		pasar(s3)
	ok(s3.result == "defeat" and s3.reason == "todos", "si no llega nadie, es una derrota")


# con cinco o menos, hay menos plaga
func con_pocos() -> void:
	var s := nueva(1, legado_con(["ibarra", "maidana", "noemi"], 1))
	var quedan: int = s.units.filter(func(u): return u.team == "player").size()
	ok(quedan <= 5 and s.flags.get("pocos", false), "quedan %d: son pocos" % quedan)
	ok(enjambre(s).size() == 4 and int(s.spawn.max) == 8 and int(s.plaga.every) == 3 and int(s.coloso.brotes) == 1, "hay menos plaga de entrada, y sale más despacio")
	s = nueva()
	ok(enjambre(s).size() == 6 and not s.flags.has("pocos") and int(s.spawn.max) == 13 and int(s.plaga.every) == 2 and int(s.coloso.brotes) == 2, "con la tripulación entera, la de siempre")


func la_despensa() -> void:
	var s := nueva()
	sin_enjambre(s)
	for i in 5: s.cajas.append({"id": "z%d" % i, "tipo": "comida", "x": 8 + i, "y": 15, "por": ""})
	s.result = "victory"
	var l: Dictionary = Game.legado(s)
	ok(int(l.despensa) == 5 and l.rama == "comida", "sin decidir, la rama da fruto")
	ok(l.salas.is_empty() and int(l.prestigio) == 0, "la sala perdida no le cuesta prestigio al capitán: no fue una retirada")
	var cap5: Dictionary = Data.chapter("chapter_nave3")
	if not cap5.has("pantry"): return
	for r in Game.RAMAS:
		Game.decidir(s, Data.chapter(CAPITULO), "rama", r)
		var lr: Dictionary = Game.legado(s)
		var x: Dictionary = Game.create_game(cap5, 1, lr)
		ok(x.rama == r and int(x.despensa) == (6 if r == "comida" else 5), "%s: %d cajas en la despensa" % [r, x.despensa])
		var g: Dictionary = Game.unit_by_id(x, "greta")
		ok(int(g.get("adre", 0)) == (1 if r == "medicina" else 0) and x.flags.get("adrenalina", false) == (r == "medicina"), r + ": la dosis de adrenalina")
		ok(Game.mov_of(g) == int(g.mov) + (1 if r == "aire" else 0), r + ": la casilla de más")
		if r == "aire":
			pasar(x)
			ok(Game.mov_of(g) == int(g.mov) + 1, "también en el segundo turno")
			pasar(x)
			ok(Game.mov_of(g) == int(g.mov), "en el tercero ya no")
	# las raciones
	Game.decidir(s, Data.chapter(CAPITULO), "rama", "medicina")
	l = Game.legado(s)
	for r in Game.RACIONES:
		var x: Dictionary = Game.create_game(cap5, 1, l)
		var q: Dictionary = Game.unit_by_id(x, "quiroga")
		var antes: int = q.maxhp
		Game.decidir(x, cap5, "racion", r)
		ok(int(x.despensa) == 5 - int(Game.RACIONES[r]), "%s: quedan %d" % [r, x.despensa])
		var hp: int = {"entera": antes + Game.BIEN_COMIDO, "media": antes, "ayuno": antes - Game.AYUNO}[r]
		ok(q.hp == hp, "%s: empieza con %d de vida (tiene %d)" % [r, hp, q.hp])
		Game.decidir(x, cap5, "racion", "entera")
		ok(x.racion == r, "se decide una sola vez")
		x.result = "victory"
		var lx: Dictionary = Game.legado(x)
		ok(int(lx.tripulacion.quiroga.maxhp) == antes, "%s: al capítulo siguiente pasa con su vida de siempre" % r)
		ok(lx.rama == "medicina" and lx.has("despensa"), "y la despensa sigue")
	l.despensa = 0
	var vacia: Dictionary = Game.create_game(cap5, 1, l)
	ok(Game.rations(vacia) == ["ayuno"], "con la despensa vacía solo queda el ayuno")
	Game.decidir(vacia, cap5, "racion", "entera")
	ok(not vacia.has("racion"), "no se reparte lo que no hay")


func voces() -> void:
	var cap: Dictionary = Data.chapter(CAPITULO)
	for e in ["intro", "temblor", "temblorTemprano", "coloso", "caida", "final"]:
		ok(cap.script.has(e) and cap.script[e].size() > 0, "el guion tiene la escena " + e)
	ok(cap.voices.has("vera"), "Vera habla sin estar en el tablero")
	var prohibidas := ["acá", "vos", "ustedes", "tenés", "podés", "querés", "sabés", "mirá", "andá", "vení", "hacé", "decí", "che", "allá", "sos", "tenéis"]
	var textos := []
	for nombre in cap.script:
		for l in cap.script[nombre]:
			if l.has("text"): textos.append(str(l.text))
			for o in l.get("opciones", []): textos.append(str(o.text) + " " + str(o.name))
			if l.has("titulo"): textos.append(str(l.titulo) + " " + str(l.get("nota", "")))
			for id in (l.who if l.get("who") is Array else ([l.who] if l.has("who") else [])):
				ok(Data.ELENCO.has(str(id)), "quien habla está en el elenco: " + str(id))
	ok(textos.size() > 60, "hay guion: %d textos" % textos.size())
	var limpio := RegEx.new()
	limpio.compile("[^a-záéíóúüñ]+")
	for t in textos:
		var palabras: Array = limpio.sub(t.to_lower(), " ", true).split(" ", false)
		for p in prohibidas: ok(not palabras.has(p), "«%s» no va en español neutro: %s" % [p, t])
		ok(not t.to_lower().contains("cimbel") and not t.contains("Candelaria"), "ni el título ni la nave se nombran: " + t)
	var eligen: Array = cap.script.final.filter(func(l): return l.has("elige"))
	ok(eligen.size() == 1 and eligen[0].opciones.map(func(o): return o.v) == Game.RAMAS, "una decisión: para qué es la rama")


func reglas() -> void:
	el_mapa()
	la_plaga()
	los_brotes()
	cosechar()
	quemar()
	la_antesala()
	el_perforador()
	el_cierre()
	con_pocos()
	la_despensa()
	voces()


# ---------- el jugador automático ----------
# Sencillo: sirve para ver que la partida llega al final, cuánta comida se salva y cuánta
# gente cuesta según cómo se juegue (modo):
#   apurado   cosecha todo lo que puede desde el primer turno, aunque rinda la mitad
#   madura    espera a que cada cantero madure, salvo que lo estén mordiendo o ya tiemble
#   aguanta   nunca cosecha antes de que tiemble: defiende hasta el final
#   pelea     no cosecha nada: solo pelea y quema
# Al que lleva una caja lo hace volver; cuando el árbol cae, vuelven todos.

const COSECHAN := ["noemi", "clara", "nico", "ibarra", "robles"]
static var modo := "madura"


static func _paradas(s: Dictionary, u: Dictionary) -> Array:
	var occ := Game.occupancy(s)
	var out := []
	for n in Game.reachable(s, u, occ).values():
		if Game.can_stop(occ, u, n.x, n.y): out.append(n)
	return out


static func _riesgo(s: Dictionary, threat: Array, u: Dictionary, x: int, y: int) -> float:
	var a := AI.threat_at(s, threat, u, x, y)
	var herida := 1.0 - float(u.hp) / float(u.maxhp)
	return a * (0.4 + herida) + (20.0 if a >= u.hp else 0.0) + (30.0 if Game.colossus_tiles(s).has(Game.key(x, y)) and Game.colossus_in(s) <= 1 else 0.0)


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
			var b = Game.bed_at(s, t.x, t.y)
			if b != null and b.estado == "sano": sc += 4.0 + (4.0 if b.mordido else 0.0)
			for g in f.get("also", []):
				var e: float = Game.expected_damage(g.st)
				if g.u.team == "enemy": sc += e
				else: sc -= e * 4.0 + 3.0
			sc -= Game.expected_damage(f.back) * 0.6 + riesgo
			if f.back != null and f.back.dmg * f.back.times >= u.hp: sc -= 30.0
			if mejor == null or sc > mejor.sc: mejor = {"sc": sc, "n": n, "t": t}
	return mejor


static func _acercar(s: Dictionary, u: Dictionary, metas: Array, threat: Array, cuidado: float = 0.5) -> int:
	if metas.is_empty(): return 99
	var field := Game.distance_field(s, metas)
	var mejor = null
	for n in _paradas(s, u):
		var d: int = field.get(Game.key(n.x, n.y), 99)
		var sc: float = -float(d) - _riesgo(s, threat, u, n.x, n.y) * cuidado - n.cost * 0.01
		if mejor == null or sc > mejor.sc: mejor = {"sc": sc, "n": n, "d": d}
	if mejor == null: return 99
	Game.move_unit(s, u, mejor.n.x, mejor.n.y)
	return mejor.d


static func _antesala(s: Dictionary) -> Array:
	var out := []
	var occ := Game.occupancy(s)
	for y in range(14, s.h):
		for x in range(s.w):
			if Game.safe(s, x, y) and not occ.has(Game.key(x, y)): out.append([x, y])
	return out


static func _conviene(s: Dictionary, b: Dictionary) -> bool:
	if b.estado != "sano" or modo == "pelea": return false
	var tiembla: bool = int(s.turn) >= int(s.coloso.avisa)
	if tiembla or modo == "apurado": return true
	if modo == "aguanta": return false
	return b.mordido or Game.yield_of(s, b) == 2


static func _pegar(s: Dictionary, u: Dictionary, threat: Array, minimo: float = 0.0) -> bool:
	var a = _mejor_ataque(s, u, threat)
	if a == null or a.sc <= minimo: return false
	Game.move_unit(s, u, a.n.x, a.n.y)
	Game.act_attack(s, u, a.t)
	return true


static func _curar(s: Dictionary, u: Dictionary, threat: Array) -> bool:
	if Game.heal_of(u) <= 0: return false
	var mejor = null
	for n in _paradas(s, u):
		for o in Game.commands_at(s, u, n.x, n.y).heal:
			var falta: int = mini(Game.heal_of(u), int(o.maxhp) - int(o.hp))
			if falta < 6: continue
			var sc: float = float(falta) - _riesgo(s, threat, u, n.x, n.y)
			if mejor == null or sc > mejor.sc: mejor = {"sc": sc, "n": n, "o": o}
	if mejor == null: return false
	Game.move_unit(s, u, mejor.n.x, mejor.n.y)
	Game.act_heal(s, u, mejor.o)
	return true


static func _casillas_de(s: Dictionary, b: Dictionary) -> Array:
	var out := []
	var occ := Game.occupancy(s)
	for y in range(b.y0, b.y1 + 1):
		for x in range(b.x0, b.x1 + 1):
			if Game.walkable(s, x, y) and not occ.has(Game.key(x, y)): out.append([x, y])
	return out


static func turno(s: Dictionary) -> void:
	var threat := AI.build_threat(s)
	var fuera: bool = s.flags.get("arrasada", false)
	var orden: Array = s.units.filter(func(u): return u.team == "player" and Game.on_map(u))
	# primero quienes llevan algo, después quienes pelean, y al final quienes cosechan
	orden.sort_custom(func(a, b): return _prioridad(a) < _prioridad(b))
	var pedidos := {}
	for u in orden:
		if not Game.on_map(u) or u.acted or s.result != null: continue
		if u.has("carga"):
			_acercar(s, u, _antesala(s) if not Game.safe(s, u.x, u.y) else [[u.x, u.y]], threat, 0.15)
			if Game.safe(s, u.x, u.y): Game.act_drop(s, u)
			else: Game.act_wait(s, u)
			continue
		if fuera:                                 # a la antesala; de camino, pega si no lo demora
			if not Game.safe(s, u.x, u.y):
				var campo := Game.distance_field(s, [[11, 15]])
				var d: int = campo.get(Game.key(u.x, u.y), 99)
				var sobra: int = (Game.closing_in(s) - 1) * int(u.mov) - d
				var caja = _caja_cerca(s, u)
				if caja != null and sobra > 6:
					if _acercar(s, u, [[caja.x, caja.y]], threat, 0.2) == 0: Game.act_carry(s, u, caja)
					else: Game.act_wait(s, u)
					continue
				if sobra > 5 and _pegar(s, u, threat, 2.0): continue
				_acercar(s, u, _antesala(s), threat, 0.1)
			if not Game.commands_at(s, u).attack.is_empty(): Game.act_attack(s, u, Game.commands_at(s, u).attack[0])
			else: Game.act_wait(s, u)
			continue
		if _curar(s, u, threat): continue
		if _quemar(s, u, threat, Game.class_of(u).get("seals", false)): continue
		if COSECHAN.has(u.id):
			var caja = _caja_cerca(s, u)
			if caja != null and _acercar(s, u, [[caja.x, caja.y]], threat, 0.3) == 0:
				Game.act_carry(s, u, caja)
				continue
			if u.has("sx") and (u.x != u.sx or u.y != u.sy):
				Game.act_wait(s, u)
				continue
			var metas := []
			for b in s.canteros:
				if not _conviene(s, b) or pedidos.has(b.id): continue
				metas.append_array(_casillas_de(s, b))
			if not metas.is_empty():
				_acercar(s, u, metas, threat, 0.6)
				var b = Game.bed_at(s, u.x, u.y)
				if b != null and b.estado == "sano" and _conviene(s, b):
					Game.act_harvest(s, u, b)
					continue
				if b == null or not _conviene(s, b):
					var cerca = _cantero_cerca(s, u, pedidos)
					if cerca != null: pedidos[cerca.id] = true
				if not Game.commands_at(s, u).attack.is_empty(): Game.act_attack(s, u, Game.commands_at(s, u).attack[0])
				else: Game.act_wait(s, u)
				continue
		if _pegar(s, u, threat): continue
		var bichos := []
		for e in enjambre(s):
			for j in range(4): bichos.append([e.x + Game.DIR_X[j], e.y + Game.DIR_Y[j]])
		_acercar(s, u, bichos if not bichos.is_empty() else [[11, 9]], threat, 0.8)
		Game.act_wait(s, u)


static func _prioridad(u: Dictionary) -> int:
	if u.has("carga"): return 0
	if u.id == "greta" or u.cls == "relevo": return 1
	return 3 if COSECHAN.has(u.id) else 2


static func _cantero_cerca(s: Dictionary, u: Dictionary, pedidos: Dictionary) -> Variant:
	var mejor = null
	var md := 999
	for b in s.canteros:
		if not _conviene(s, b) or pedidos.has(b.id): continue
		@warning_ignore("integer_division")
		var d: int = absi((b.x0 + b.x1) / 2 - u.x) + absi((b.y0 + b.y1) / 2 - u.y)
		if d < md:
			md = d
			mejor = b
	return mejor


static func _caja_cerca(s: Dictionary, u: Dictionary) -> Variant:
	var mejor = null
	var md := 999
	for k in s.cajas:
		if k.por != "" or Game.safe(s, k.x, k.y): continue
		var o = Game.unit_at(s, k.x, k.y)
		if o != null and not is_same(o, u): continue
		var d: int = absi(k.x - u.x) + absi(k.y - u.y)
		if d < md:
			md = d
			mejor = k
	return mejor


# Quema cualquiera que llegue en este turno; ir hasta un cantero lejano, solo quien suelda (va).
static func _quemar(s: Dictionary, u: Dictionary, threat: Array, va: bool) -> bool:
	var metas := []
	for b in s.canteros:
		if b.estado != "infestado": continue
		for y in range(b.y0 - 1, b.y1 + 2):
			for x in range(b.x0 - 1, b.x1 + 2):
				if x >= b.x0 and x <= b.x1 and y >= b.y0 and y <= b.y1: continue          # desde adentro, el fuego también lo alcanza
				if Game.walkable(s, x, y) and Game.burnable(s, x, y).any(func(o): return is_same(o, b)): metas.append([x, y])
	if metas.is_empty(): return false
	if not va:
		var casillas: Dictionary = {}
		for n in Game.reachable(s, u).values(): casillas[Game.key(n.x, n.y)] = true
		if not metas.any(func(m): return casillas.has(Game.key(m[0], m[1]))): return false
	if _acercar(s, u, metas, threat, 0.6) == 0:
		var lista := Game.burnable(s, u.x, u.y).filter(func(b): return Game.in_bed(s, b, false).is_empty())
		if not lista.is_empty():
			Game.act_burn(s, u, lista[0])
			return true
	var c := Game.commands_at(s, u)
	if not c.attack.is_empty(): Game.act_attack(s, u, c.attack[0])
	else: Game.act_wait(s, u)
	return true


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
			if u == null: r += "$" if Game.crate_at(s, x, y) != null else str(s.tiles[y][x]).replace("0", ".")
			elif u.team == "enemy": r += {"roedor": "r", "cortador": "c", "perforador": "p"}[u.cls]
			else: r += str(u.id).substr(0, 1).to_upper() if not u.has("carga") else "€"
		filas.append(r)
	var vidas := []
	for u in s.units:
		if u.team == "player": vidas.append("%s %s" % [u.id, str(u.hp) if u.alive else "†"])
	return "\n".join(filas) + "\n   " + " · ".join(vidas)


static func jugar(semilla: int, legado, ver: bool = false) -> Dictionary:
	var s := nueva(semilla, legado)
	while s.result == null and s.turn <= TOPE:
		turno(s)
		if ver: print("— turno %d · a salvo %d · afuera %d · sanos %d · infestados %d\n%s" % [s.turn, Game.food_of(s), Game.food_out(s), Game.beds_in(s, "sano"), Game.beds_in(s, "infestado"), dibujo(s)])
		if s.result != null: break
		enemigos(s)
		_aprender(s)
	return s


func medir(n: int, ver: String, legado, rotulo: String) -> void:
	casos_vistos += 1
	if (casos_vistos - 1) % partes != parte: return
	var cuenta := {"victory": 0, "retreat": 0, "defeat": 0, "tiempo": 0}
	var comida := 0
	var reparto := {}
	var infestados := 0
	var quemados := 0
	var cosechados := 0
	var bajas := {}
	var adentro := 0
	var caidos := 0
	var herida := 0
	var sin_bajas := 0
	var niveles := 0
	var turnos := 0
	var t0 := Time.get_ticks_msec()
	for i in range(1, n + 1):
		var s := jugar(i * 7919, legado, ver != "" and rotulo.contains(ver) and i == 1)
		cuenta[s.result if s.result != null else "tiempo"] += 1
		turnos += s.turn
		var f := Game.food_of(s)
		comida += f
		reparto[f] = int(reparto.get(f, 0)) + 1
		for b in s.canteros:
			if b.estado == "quemado": quemados += 1
			elif b.estado == "cosechado": cosechados += 1
		infestados += s.born
		var cayeron := 0
		for u in s.units:
			if u.team == "enemy":
				if not u.alive: caidos += 1
				continue
			herida += int(u.maxhp) - (int(u.hp) if u.alive else 0)
			niveles += int(u.lvl)
			if not u.alive:
				cayeron += 1
				bajas[u.id] = bajas.get(u.id, 0) + 1
		if cayeron == 0: sin_bajas += 1
	var fn := float(n)
	print("%s: %d partidas · llegan al final %d%% · derrota %d%% · trabadas %d · turnos %.1f · %.1f s" % [
		rotulo, n, round(100.0 * cuenta.victory / fn), round(100.0 * cuenta.defeat / fn), cuenta.tiempo, turnos / fn, (Time.get_ticks_msec() - t0) / 1000.0])
	var claves := reparto.keys()
	claves.sort()
	print("  comida a salvo: %.2f (%s) · canteros cosechados %.2f, quemados %.2f · nacieron %.1f, cayeron %.1f" % [
		comida / fn, " ".join(claves.map(func(k): return "%d:%d%%" % [k, round(100.0 * reparto[k] / fn)])), cosechados / fn, quemados / fn, infestados / fn, caidos / fn])
	var lista := []
	var total := 0
	for id in ["quiroga", "ibarra", "maidana", "noemi", "greta", "nico", "robles", "dante", "clara"]:
		if bajas.has(id): lista.append("%s %d%%" % [id, round(100.0 * bajas[id] / fn)])
		total += bajas.get(id, 0)
	print("  sin bajas %d%% · bajas por partida %.2f · vida perdida %.1f · %s" % [round(100.0 * sin_bajas / fn), total / fn, herida / fn, " · ".join(lista) if not lista.is_empty() else "ninguna"])


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var n := 0
	var ver := ""
	for a in args:
		if a.is_valid_int(): n = int(a)
		if a.begins_with("ver="): ver = a.substr(4)
		if a.begins_with("parte="):
			parte = int(a.substr(6).get_slice("/", 0))
			partes = maxi(1, int(a.substr(6).get_slice("/", 1)))
	reglas()
	print("reglas de la sala de agricultura: %d comprobaciones, %d fallas" % [pruebas, fallas])
	if n > 0:
		for m in ["madura", "apurado", "aguanta", "pelea"]:
			modo = m
			medir(n, ver, null, m + ", con los del protocolo")
		modo = "madura"
		medir(n, ver, legado_con(["greta", "noemi"], 3), "madura, sin Greta ni Noemí y con las tres cápsulas")
		medir(n, ver, legado_con(["ibarra", "maidana", "noemi"], 1), "madura, sin Ibarra, Maidana ni Noemí y con Clara sola")
	quit(1 if fallas > 0 else 0)
