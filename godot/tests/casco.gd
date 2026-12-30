extends SceneTree
# Prueba del capítulo del casco (El mismo cable): el cable y las parejas, el empujón sin
# gravedad, quién sale despedido y cómo vuelve, las grietas de varias soldaduras, la espuma,
# las respuestas del capitán y su lealtad, los cuerpos a la deriva, la antena y cómo termina.
#
#   $GODOT --headless --path godot --script res://tests/casco.gd
#   $GODOT --headless --path godot --script res://tests/casco.gd -- medir 30      juega 30 partidas de cada caso
#   ... -- medir 30 ver="con todos"      muestra, además, la primera de ese caso
#   ... -- medir 30 parte=0/2            solo esa parte de los casos (para repartirlos)
#   ... -- medir 30 legado=/ruta.json    con ese legado

const Game = preload("res://src/core/game.gd")
const AI = preload("res://src/core/ai.gd")
const Data = preload("res://src/data/data.gd")
const Tunel = preload("res://tests/tunel.gd")
const CAPITULO := "chapter_casco"
const TOPE := 40

var pruebas := 0
var fallas := 0
var partes := 1
var parte := 0
var casos_vistos := 0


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


static func enjambre(s: Dictionary) -> Array:
	return s.units.filter(func(u): return u.team == "enemy" and Game.on_map(u))


static func nuestros(s: Dictionary) -> Array:
	return s.units.filter(func(u): return u.team == "player" and Game.on_map(u))


static func poner(s: Dictionary, id: String, x: int, y: int) -> Dictionary:
	var u: Dictionary = Game.unit_by_id(s, id)
	u.x = x
	u.y = y
	return u


static func sin_enjambre(s: Dictionary) -> void:
	for u in s.units: if u.team == "enemy": u.alive = false


static func evento(ev: Array, t: String) -> Variant:
	for e in ev: if e.t == t: return e
	return null


static func enemigos(s: Dictionary) -> Array:
	return Tunel.enemigos(s)


static func pasar(s: Dictionary) -> Array:
	return Tunel.pasar(s)


# ---------- un jugador automático ----------

static func _paradas(s: Dictionary, u: Dictionary) -> Array:
	var occ := Game.occupancy(s)
	var out := []
	for n in Game.reachable(s, u, occ).values():
		if Game.can_stop(occ, u, n.x, n.y) and Game.cable_ok(s, u, n.x, n.y): out.append(n)
	return out


# Cuánto conviene no quedarse en (x, y): el daño que puede entrar ahí, y si un golpe desde
# alguno de los lados lo tira de la nave.
static func _riesgo(s: Dictionary, threat: Array, u: Dictionary, x: int, y: int) -> float:
	var a := AI.threat_at(s, threat, u, x, y)
	var herida := 1.0 - float(u.hp) / float(u.maxhp)
	var r := a * (0.3 + herida * 0.8) + (15.0 if a >= u.hp else 0.0)
	if a > 0.0:
		for j in range(4):
			var ax: int = x + Game.DIR_X[j]
			var ay: int = y + Game.DIR_Y[j]
			if not Game.walkable(s, ax, ay): continue
			var va := Game.push_plan(s, {"skills": []}, u, ax, ay, x, y)
			if va.que == "fuera":
				r += 3.0 if va.flota else 9.0
				break
	return r


static func _pegar(s: Dictionary, u: Dictionary, threat: Array, minimo: float = 0.0) -> bool:
	var mejor = null
	for n in _paradas(s, u):
		var riesgo := _riesgo(s, threat, u, n.x, n.y)
		for t in Game.targets_from(s, u, n.x, n.y):
			var f := Game.forecast(s, u, t, n.x, n.y)
			if f.out == null: continue
			var sc: float = Game.expected_damage(f.out)
			if f.out.dmg * f.out.times >= t.hp: sc += 6.0 * f.out.hit / 100.0
			elif f.out.dmg > 0 and Game.push_plan(s, u, t, n.x, n.y, t.x, t.y).que == "fuera": sc += 10.0 * f.out.hit / 100.0
			for g in f.get("also", []):
				var e: float = Game.expected_damage(g.st)
				if g.u.team == "enemy": sc += e
				else: sc -= e * 4.0 + 3.0
			sc -= Game.expected_damage(f.back) * 0.6 + riesgo
			if f.back != null and f.back.dmg * f.back.times >= u.hp: sc -= 30.0
			if f.back != null and f.back.dmg > 0 and Game.push_plan(s, t, u, t.x, t.y, n.x, n.y).que == "fuera": sc -= 8.0
			if mejor == null or sc > mejor.sc: mejor = {"sc": sc, "n": n, "t": t}
	if mejor == null or mejor.sc <= minimo: return false
	Game.move_unit(s, u, mejor.n.x, mejor.n.y)
	Game.act_attack(s, u, mejor.t)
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


static func _junto_a(s: Dictionary, x: int, y: int) -> Array:
	var out := []
	for j in range(4):
		if Game.walkable(s, x + Game.DIR_X[j], y + Game.DIR_Y[j]): out.append([x + Game.DIR_X[j], y + Game.DIR_Y[j]])
	return out


static func turno(s: Dictionary) -> void:
	var exits := Game.exit_tiles(s, "á")
	var vuelta := Game.distance_field(s, exits)
	var abiertas: Array = Game.open_breaches(s)
	for u in nuestros(s):                           # primero, traer a quien flota
		if s.result == null and Game.holding(s, u) != null: Game.act_haul(s, u)
	var gente: Array = nuestros(s).filter(func(u): return not u.acted)
	var lejos := 0
	for u in gente: lejos = maxi(lejos, int(ceil(float(vuelta.get(Game.key(u.x, u.y), 0)) / float(u.mov))))
	var volver: bool = abiertas.is_empty() or Game.tide_in(s) <= lejos + 1
	var meta = null
	var md := 9999
	var quien = null
	for u in gente:
		if Game.class_of(u).get("seals", false): quien = u
	if quien == null:
		for u in gente: if Game.spray_of(s, u) > 0: quien = u
	for b in abiertas:                              # la grieta que le quede más cerca a quien suelda
		var d := 0
		if quien != null: d = Game.distance_field(s, _junto_a(s, b.x, b.y)).get(Game.key(quien.x, quien.y), 99) - 3 * int(b.done)
		if d < md:
			md = d
			meta = b
	gente.sort_custom(func(a, b): return _orden(s, a) < _orden(s, b))
	for u in gente:
		if s.result != null: return
		if not Game.on_map(u) or u.acted: continue
		var threat := AI.build_threat(s)
		if volver:
			if Game.is_exit(s, u.x, u.y) and Game.commands_at(s, u).escape:
				Game.act_escape(s, u)
				continue
			var sale = null
			for n in _paradas(s, u):
				if Game.is_exit(s, n.x, n.y) and (sale == null or n.cost < sale.cost): sale = n
			if sale != null and Game.holding(s, u) == null:
				Game.move_unit(s, u, sale.x, sale.y)
				Game.act_escape(s, u)
				continue
			if Game.tide_in(s) > lejos + 3 and _pegar(s, u, threat, 3.0): continue
			_acercar(s, u, exits, threat, 0.15)
			var cerca: Array = Game.targets_from(s, u, u.x, u.y)
			if not cerca.is_empty() and Game.forecast(s, u, cerca[0]).out != null: Game.act_attack(s, u, cerca[0])
			else: Game.act_wait(s, u)
			continue
		if _curar(s, u, threat): continue
		if Game.class_of(u).get("seals", false) and meta != null:
			var hecho := false
			var mejor = null
			for n in _paradas(s, u):
				for b in Game.commands_at(s, u, n.x, n.y).seal:
					var sc: float = -_riesgo(s, threat, u, n.x, n.y)
					if mejor == null or sc > mejor.sc: mejor = {"sc": sc, "n": n, "b": b}
			if mejor != null and mejor.sc > -14.0:
				Game.move_unit(s, u, mejor.n.x, mejor.n.y)
				Game.act_seal(s, u, mejor.b)
				hecho = true
			if hecho: continue
			if _pegar(s, u, threat, 4.0): continue
			_acercar(s, u, _junto_a(s, meta.x, meta.y), threat, 0.6)
			Game.act_wait(s, u)
			continue
		if Game.spray_of(s, u) > 0 and meta != null:
			var mejor = null
			if int(s.espuma) > 0:
				for n in _paradas(s, u):
					var c = Game.commands_at(s, u, n.x, n.y).get("espuma")
					if c == null: continue
					for b in c.breaches:
						var sc: float = -_riesgo(s, threat, u, n.x, n.y)
						if mejor == null or sc > mejor.sc: mejor = {"sc": sc, "n": n, "b": b}
			if mejor != null and mejor.sc > -12.0:
				Game.move_unit(s, u, mejor.n.x, mejor.n.y)
				Game.act_foam(s, u, int(mejor.b.x), int(mejor.b.y))
				continue
			_acercar(s, u, _junto_a(s, meta.x, meta.y), threat, 0.8)
			var cubre: Array = Game.commands_at(s, u).burb
			cubre.sort_custom(func(a, b): return float(a.hp) / a.maxhp < float(b.hp) / b.maxhp)
			if not cubre.is_empty(): Game.act_bubble(s, u, cubre[0])
			else: Game.act_wait(s, u)
			continue
		if _pegar(s, u, threat): continue
		if meta != null: _acercar(s, u, _junto_a(s, meta.x, meta.y), threat, 0.5)
		Game.act_wait(s, u)


# Primero los que pelean, después quien suelda y rocía, y al final la médica.
static func _orden(_s: Dictionary, u: Dictionary) -> int:
	if Game.heal_of(u) > 0: return 9
	if Game.class_of(u).get("seals", false): return 6
	if Game.apoyo_of(u) > 0 or u.get("aerosol", false): return 7
	return {"teniente": 0, "artillero": 1, "infante": 2, "capitan": 3, "segundo": 4}.get(u.cls, 5)


static func dibujo(s: Dictionary) -> String:
	var occ := Game.occupancy(s)
	var filas := []
	for y in range(s.h):
		var r := "%2d " % y
		for x in range(s.w):
			var u = occ.get(Game.key(x, y))
			if u == null: r += str(s.tiles[y][x]).replace("/", " ").replace("_", ".")
			elif u.team == "enemy": r += {"roedor": "r", "cortador": "c", "perforador": "p", "mosquito": "m"}[u.cls]
			else: r += str(u.id).substr(0, 1).to_upper()
		filas.append(r)
	var vidas := []
	for u in s.units:
		if u.team == "player": vidas.append("%s %s" % [u.id, (str(u.hp) + ("~" if u.get("flota", false) else "") + (">" if u.escaped else "")) if u.alive else "†"])
	return "\n".join(filas) + "\n   " + " · ".join(vidas)


static func jugar(semilla: int, legado, ver: bool = false) -> Dictionary:
	var s := nueva(semilla, legado)
	s["vuelos"] = 0
	s["tirados"] = 0
	while s.result == null and s.turn <= TOPE:
		var antes: Array = nuestros(s).map(func(u): return u.id)
		turno(s)
		s.tirados += s.units.filter(func(u): return u.team == "enemy" and u.get("vacio", false) and not u.has("contado")).size()
		for u in s.units: if u.team == "enemy" and u.get("vacio", false): u["contado"] = true
		if ver: print("— turno %d · grietas %s · espuma %d · llega en %d\n%s" % [s.turn, s.breaches.map(func(b): return "%d/%d" % [b.done, b.need]), s.espuma, Game.tide_in(s), dibujo(s)])
		if s.result != null: break
		var ev := enemigos(s)
		for e in ev:
			if e.t == "fling" and antes.has(e.id): s.vuelos += 1
			if ver and e.t in ["fling", "haul", "die", "cable", "relief", "stand", "result", "tide"]: print("     ", e)
		Tunel._aprender(s)
	return s


func medir(n: int, ver: String, legado, rotulo: String) -> void:
	casos_vistos += 1
	if (casos_vistos - 1) % partes != parte: return
	var cuenta := {}
	var bajas := {}
	var turnos := 0
	var sin_bajas := 0
	var vuelos := 0
	var tirados := 0
	var nacidos := 0
	var derribos := 0
	var perdida := 0
	var niveles := 0.0
	var t0 := Time.get_ticks_msec()
	for i in range(1, n + 1):
		var s := jugar(i * 7919, legado, ver != "" and rotulo.contains(ver) and i == 1)
		var como := "%s/%s" % [s.result, s.reason] if s.result != null else "trabada"
		cuenta[como] = int(cuenta.get(como, 0)) + 1
		turnos += s.turn
		vuelos += s.vuelos
		tirados += s.tirados
		nacidos += s.born
		var cayeron := 0
		for u in s.units:
			if u.team == "enemy":
				if not u.alive: derribos += 1
				continue
			perdida += int(u.maxhp) - (int(u.hp) if u.alive else 0)
			if not u.alive:
				cayeron += 1
				bajas[u.id] = bajas.get(u.id, 0) + 1
		if cayeron == 0: sin_bajas += 1
	var fn := float(n)
	var claves := cuenta.keys()
	claves.sort()
	var total := 0
	var lista := []
	for id in bajas:
		total += bajas[id]
		lista.append("%s %d%%" % [id, round(100.0 * bajas[id] / fn)])
	print("%s: %d partidas · %s · turnos %.1f · %.1f s" % [rotulo, n, " · ".join(claves.map(func(k): return "%s %d%%" % [k, round(100.0 * cuenta[k] / fn)])), turnos / fn, (Time.get_ticks_msec() - t0) / 1000.0])
	print("  sin bajas %d%% · bajas %.2f · despedidos %.1f · tirados al vacío %.1f · llegan %.1f · derribados %.1f · vida perdida %.0f · %s" % [round(100.0 * sin_bajas / fn), total / fn, vuelos / fn, tirados / fn, nacidos / fn, derribos / fn, perdida / fn, " · ".join(lista)])


# En todos los capítulos: nadie empieza parado en un muro ni puede terminar en uno.
func _nadie_en_los_muros() -> void:
	for f in DirAccess.get_files_at("res://data"):
		if not f.begins_with("chapter"): continue
		var c := Data.chapter(f.get_basename())
		if not c.has("units"): continue
		var s: Dictionary = Game.create_game(c, 7, null)
		var occ := Game.occupancy(s)
		for u in s.units:
			if not Game.on_map(u): continue
			ok(Game.walkable(s, u.x, u.y), "%s: %s empieza en un muro (%d, %d)" % [f, u.id, u.x, u.y])
			ok(Game.reachable(s, u, occ).values().all(func(n): return Game.walkable(s, n.x, n.y)), "%s: %s no llega a ningún muro" % [f, u.id])


# ---------- las reglas ----------

# Un golpe seguro de a contra d, con la fuerza justa para lastimar sin matar.
static func _pega(s: Dictionary, a: Dictionary, d: Dictionary) -> Array:
	d.hp = d.maxhp
	var en := [a.x, a.y]
	for i in 60:
		a.x = en[0]
		a.y = en[1]
		var ev := Game.act_attack(s, a, d)
		if ev.any(func(e): return e.t == "attack" and e.get("hit", false) and int(e.get("dmg", 0)) > 0) or d.hp < d.maxhp or not d.alive: return ev
		a.acted = false
	return []


func el_cable() -> void:
	var s := nueva(3)
	var q: Dictionary = Game.unit_by_id(s, "quiroga")
	ok(s.contra == "ibarra" and Game.partner_of(s, q).id == "ibarra", "el capitán sale atado con Ibarra")
	ok(Game.tied(s), "y siguen atados")
	ok(Game.fixed_pair(s) == ["quiroga", "ibarra"], "esa pareja no se elige")
	var c := Data.chapter(CAPITULO)
	Game.decidir(s, c, "parejas", "quiroga+maidana,ibarra+noemi,greta+nico,robles+dante,clara")
	ok(Game.partner_of(s, q).id == "ibarra", "aunque se pida otra cosa")
	Game.decidir(s, c, "parejas", "quiroga+ibarra,maidana+nico,greta+clara,noemi+dante,robles")
	ok(Game.partner_of(s, Game.unit_by_id(s, "maidana")).id == "nico", "las demás, sí: Maidana con Nico")
	ok(Game.write_pairs(Game.parse_pairs("quiroga+ibarra,maidana+nico,robles")) == "quiroga+ibarra,maidana+nico,robles", "las parejas se escriben y se leen igual")
	# hasta dónde da
	sin_enjambre(s)
	var m := poner(s, "maidana", 12, 11)
	poner(s, "nico", 12, 13)
	ok(Game.cable_ok(s, m, 12, 9) and Game.cable_ok(s, m, 14, 10), "a cinco pasos se puede")
	ok(not Game.cable_ok(s, m, 15, 10), "a seis, no")
	poner(s, "robles", 16, 8)
	ok(Game.cable_ok(s, Game.unit_by_id(s, "robles"), 5, 8), "quien va suelto va adonde quiere")


func el_empujon() -> void:
	var s := nueva(5)
	sin_enjambre(s)
	var c := Data.chapter(CAPITULO)
	Game.decidir(s, c, "parejas", "quiroga+ibarra,maidana+nico,greta+clara,noemi+dante,robles")
	for id in ["quiroga", "ibarra", "greta", "clara", "noemi", "dante", "robles"]: Game.unit_by_id(s, id).escaped = true
	var b: Dictionary = s.units.filter(func(u): return u.cls == "cortador")[0]
	b.alive = true
	b.hp = b.maxhp
	var m := poner(s, "maidana", 14, 12)
	var n := poner(s, "nico", 16, 12)
	b.x = 13
	b.y = 12
	var p := Game.push_plan(s, b, m, 13, 12, 14, 12)
	ok(p.que == "corre" and p.x == 16 and p.y == 12 or p.por == "choca" and p.x == 15, "el golpe de un cortador corre dos casillas: %s" % p)
	var r: Dictionary = b.duplicate()
	r.cls = "roedor"
	p = Game.push_plan(s, r, m, 13, 12, 14, 12)
	ok(p.que == "corre" and p.x == 15 and p.y == 12, "y el de los demás, una")
	n.x = 15
	ok(Game.push_plan(s, b, m, 13, 12, 14, 12).por == "choca", "si hay alguien atrás, choca y se queda")
	n.x = 16
	m["firme"] = true
	ok(Game.push_plan(s, b, m, 13, 12, 14, 12).por == "firme", "afirmado al casco no se mueve")
	m.erase("firme")
	poner(s, "maidana", 15, 8)
	ok(Game.has_grip(s, 15, 8) and Game.push_plan(s, b, m, 14, 8, 15, 8).por == "zanja", "en la zanja tampoco")
	poner(s, "maidana", 20, 10)
	poner(s, "nico", 18, 10)
	var fuera := Game.push_plan(s, r, m, 19, 10, 20, 10)
	ok(Game.VACIO.has(Game.tile_at(s, 22, 10)) and fuera.que == "corre", "a dos del borde, un roedor todavía lo deja en el casco")
	ok(Game.push_plan(s, b, m, 19, 10, 20, 10).que == "fuera", "y un cortador lo saca")
	poner(s, "maidana", 21, 10)
	b.x = 20
	b.y = 10
	fuera = Game.push_plan(s, b, m, 20, 10, 21, 10)
	ok(fuera.que == "fuera" and fuera.flota, "en el borde sale de la nave, y el cable lo retiene")
	ok(Game.al_borde(s, 21, 10) and not Game.al_borde(s, 14, 12), "el borde se sabe de antes")
	# de verdad
	b.str = 30
	b.skl = 60
	b.maxhp = 200
	b.hp = 200
	for u in [m, n]: u.maxhp = 200
	s.phase = "enemy"
	var ev := _pega(s, b, m)
	var f = evento(ev, "fling")
	ok(f != null and f.id == "maidana" and f.cable and m.flota and m.alive, "el golpe lo despide y queda flotando")
	ok(Game.holding(s, n) == m, "Nico lo sujeta")
	ok(not Game.targets_from(s, b, b.x, b.y).has(m), "a quien flota no lo pueden golpear")
	ok(Game.push_plan(s, b, n, 17, 10, 18, 10).por == "sujeta", "a quien sujeta no lo mueve nada")
	# el cable aguanta dos
	b.x = 17
	b.y = 10
	b.acted = false
	n.def = 0
	n.spd = 0
	ev = _pega(s, b, n)
	var t = evento(ev, "cable")
	ok(t != null and t.to == "maidana" and int(t.left) == 1 and m.alive, "el primer golpe a quien sujeta lo resiente")
	s.phase = "player"
	n.acted = false
	n.hp = n.maxhp
	var com := Game.commands_at(s, n)
	ok(com.get("recoger") == m, "el menú ofrece recogerlo")
	ev = Game.act_haul(s, n)
	ok(evento(ev, "haul") != null and not m.get("flota", false) and Game.walkable(s, m.x, m.y) and m.acted and n.acted, "vuelve al casco, y los dos gastan el turno")
	ok(int(Game.rope_of(s, n).hp) == int(s.cable.aguanta), "y el cable queda como nuevo")
	# si lo cortan
	poner(s, "maidana", 22, 10)
	m["flota"] = true
	s.phase = "enemy"
	for i in 2:
		b.acted = false
		n.hp = n.maxhp
		b.x = 17
		b.y = 10
		ev = _pega(s, b, n)
	ok(not m.alive and m.get("vacio", false) and Game.rope_of(s, n) == null, "al segundo se corta, y se pierde")
	ok(evento(ev, "die") != null and evento(ev, "die").cause == "space", "se dice cómo")


func quien_sujeta_cae() -> void:
	var s := nueva(6)
	sin_enjambre(s)
	Game.decidir(s, Data.chapter(CAPITULO), "parejas", "quiroga+ibarra,maidana+nico,greta+clara,noemi+dante,robles")
	var b: Dictionary = s.units.filter(func(u): return u.cls == "cortador")[0]
	b.alive = true
	b.hp = b.maxhp
	b.x = 17
	b.y = 10
	b.str = 90
	b.skl = 60
	var n := poner(s, "nico", 18, 10)
	var m := poner(s, "maidana", 22, 10)
	m["flota"] = true
	s.phase = "enemy"
	n.def = 0
	n.spd = 0
	for i in 40:
		if not n.alive: break
		b.acted = false
		n.hp = 1
		Game.act_attack(s, b, n)
	ok(not n.alive and m.alive and not m.get("flota", false) and Game.walkable(s, m.x, m.y), "si cae quien lo sujetaba, trepa por el cable hasta ahí")


func las_grietas() -> void:
	var s := nueva(8)
	sin_enjambre(s)
	var g: Dictionary = Game.unit_by_id(s, "greta")
	var b: Dictionary = s.breaches[0]
	ok(Game.tile_at(s, b.x, b.y) == "(" and int(b.need) == 4, "cada grieta lleva cuatro soldaduras")
	poner(s, "greta", b.x, b.y + 1)
	for i in 3:
		g.acted = false
		Game.act_seal(s, g, b)
	ok(b.open and int(b.done) == 3, "con tres no alcanza")
	var cl := poner(s, "clara", b.x + 1, b.y)
	ok(Game.commands_at(s, cl).get("espuma") != null, "Clara lleva la espuma de sellado")
	var carga: int = s.espuma
	var ev := Game.act_foam(s, cl, b.x, b.y)
	ok(not b.open and Game.tile_at(s, b.x, b.y) == ")" and s.espuma == carga - 1, "una carga de espuma cuenta por una, y la cierra")
	ok(evento(ev, "seal") != null and evento(ev, "seal").closed, "se cuenta en la pantalla")
	ok(Game.walkable(s, b.x, b.y), "soldada, se puede pisar")
	for x in s.breaches: x.open = false
	ev = []
	Game._check_result(s, ev)
	ok(evento(ev, "welded") != null and s.result == null, "con las tres cerradas todavía hay que volver")
	for u in nuestros(s): u.escaped = true
	Game._check_result(s, ev)
	ok(s.result == "victory" and s.reason == "soldado", "y adentro todos, está hecho")
	# irse antes
	s = nueva(8)
	sin_enjambre(s)
	for u in nuestros(s): u.escaped = true
	Game._check_result(s, [])
	ok(s.result == "retreat", "irse con grietas abiertas es una retirada")


func la_marea() -> void:
	var s := nueva(9)
	sin_enjambre(s)
	for u in nuestros(s): if u.id != "robles": u.escaped = true
	s.turn = int(s.marea.llega)
	ok(Game.tide_in(s) == 0, "llega al final de este turno")
	s.phase = "enemy"
	var ev := Game.end_phase(s)
	ok(evento(ev, "tide") != null and not Game.unit_by_id(s, "robles").alive, "quien sigue afuera muere")
	ok(evento(ev, "die").cause == "tide", "debajo del enjambre")


# Suben de nivel, y pegan más que los de la garganta.
func mas_fuertes() -> void:
	var s := nueva(10)
	var tun: Dictionary = Game.create_game(Data.chapter("chapter_nave3"), 1, null)
	for cls in ["cortador"]:
		var a: Dictionary = s.units.filter(func(u): return u.cls == cls)[0]
		var otros: Array = tun.units.filter(func(u): return u.cls == cls)
		ok(int(a.lvl) == 6, "el %s llega en nivel 6" % cls)
		if not otros.is_empty(): ok(a.maxhp > otros[0].maxhp and a.str > otros[0].str and a.skl > otros[0].skl, "y es más fuerte que el del capítulo anterior")
	s.turn = 14
	var ev := []
	sin_enjambre(s)
	Game._suben_al_casco(s, ev)
	ok(ev.size() > 0 and int(s.units[-1].lvl) == 8, "los que suben más tarde vienen con más nivel")


static func _legado(pruebas_de: Array, caidos: Array = [], salas: Array = []) -> Dictionary:
	var l: Dictionary = Data.ints(JSON.parse_string(FileAccess.get_file_as_string("res://tests/legado_casco.json")))
	l["pruebas"] = pruebas_de
	l["intruso"] = "ibarra"
	l["caidos"] = caidos
	l["salas"] = salas
	for c in caidos: l.tripulacion.erase(c.id)
	return l


func la_discusion() -> void:
	var c := Data.chapter(CAPITULO)
	var lealtades := func(s: Dictionary) -> Dictionary:
		var out := {}
		for u in s.units: if u.team == "player": out[u.id] = Game.loyalty(s, u)
		return out
	# confesar le suma a Maidana; negar le resta, y más si lo desmienten
	var s := nueva(11, _legado(["radio", "cartas", "manifiesto", "orden"]))
	ok(s.contra == "ibarra" and s.pruebas.size() == 4, "Ibarra trae los cuatro registros")
	var antes: Dictionary = lealtades.call(s)
	Game.decidir(s, c, "radio", "confiesa")
	var luego: Dictionary = lealtades.call(s)
	ok(luego.maidana >= antes.maidana and s.cambio_de == "radio" and int(s.cambio.get("maidana", 1)) == 1, "si el capitán confiesa, Maidana confía más")
	ok(luego.greta <= antes.greta, "Greta no: a ella le importa salir viva")
	s = nueva(11, _legado(["radio"]))
	antes = lealtades.call(s)
	ok(Game.caught(s, "radio") and not Game.caught(s, "planeta"), "el registro que leyó lo desmiente en eso, y en lo demás no")
	Game.decidir(s, c, "radio", "niega")
	luego = lealtades.call(s)
	ok(luego.maidana < antes.maidana and luego.clara < antes.clara, "si niega y lo desmienten, le cuesta con Maidana y con Clara")
	s = nueva(11, _legado([]))
	antes = lealtades.call(s)
	Game.decidir(s, c, "radio", "niega")
	luego = lealtades.call(s)
	ok(luego.clara == antes.clara, "sin el registro, con Clara no le cuesta")
	Game.decidir(s, c, "planeta", "mision")
	ok(int(s.cambio.get("maidana", 0)) > 0, "decir que la misión tiene un fin le suma con Maidana")
	# un capitán que hizo todo bien tiene a la mayoría
	s = nueva(11, _legado(["radio", "cartas", "manifiesto", "orden"]))
	for u in s.units: if u.team == "player" and u.id != "quiroga": s["lealtad"] = s.get("lealtad", {}).merged({u.id: 2}, true)
	for par in [["radio", "confiesa"], ["carga", "confiesa"], ["planeta", "mision"], ["antena", "juntos"]]: Game.decidir(s, c, par[0], par[1])
	var l := Game.sides(s)
	ok(l.capitan.size() > l.contra.size() * 2, "con todo bien hecho, la mayoría está con el capitán: %s" % l)
	for par in [["radio", "niega"], ["carga", "calla"], ["planeta", "seguir"], ["antena", "no"]]: Game.decidir(s, c, par[0], par[1])
	ok(Game.sides(s).capitan.has("maidana"), "y Maidana sigue con él aunque conteste mal")


func los_cuerpos() -> void:
	var limpio := nueva(12, _legado([]))
	ok(limpio.cuerpos.is_empty(), "sin muertos afuera no hay cuerpos")
	var s := nueva(12, _legado([], [{"id": "nico", "name": "Nico", "vacio": true}]))
	ok(s.cuerpos.size() == 1 and s.cuerpos[0].id == "nico", "a quien se lo llevó la racha se lo ve a lo lejos")
	var baja := 0
	for u in s.units:
		if u.team != "player" or u.id in ["quiroga", "nico"]: continue
		var a = Game.unit_by_id(limpio, u.id)
		if a != null and Game.loyalty(s, u) != null and int(Game.loyalty(s, u)) < int(Game.loyalty(limpio, a)): baja += 1
	ok(baja >= 5, "y verlo le baja la lealtad a los demás: %d" % baja)
	s = nueva(12, _legado([], [{"id": "nico", "name": "Nico"}]))
	ok(s.cuerpos.is_empty(), "quien murió adentro no está ahí")


func la_antena() -> void:
	var c := Data.chapter(CAPITULO)
	for modo in ["juntos", "suelta", "no", "libre"]:
		var s := nueva(13)
		sin_enjambre(s)
		var q := poner(s, "quiroga", 18, 4)
		var i := poner(s, "ibarra", 18, 3)
		var m := poner(s, "maidana", 19, 4)
		ok(not Game.antenna_open(s, i), "antes de decidirlo nadie va a la antena")
		Game.decidir(s, c, "antena", modo)
		ok(Game.antenna_open(s, i) == (modo != "no") and Game.antenna_open(s, q) == (modo in ["juntos", "libre"]) and not Game.antenna_open(s, m), "%s: quién puede" % modo)
		ok((Game.rope_of(s, q) == null) == (modo == "suelta"), "%s: el cable" % modo)
		if modo == "juntos":
			ok(Game.commands_at(s, i).get("antena", false), "el menú ofrece revisarla")
			var ev := Game.act_antenna(s, i)
			ok(evento(ev, "antenna") != null and s.antena.por == "ibarra" and not Game.antenna_open(s, q), "se revisa una sola vez")
	# si cae Ibarra, otro toma la palabra, sin cable
	var s := nueva(13)
	Game.unit_by_id(s, "ibarra").alive = false
	Game._check_result(s, [])
	ok(s.contra == "clara" and not Game.tied(s), "si cae Ibarra, le discute Clara, que no está atada al capitán")


func el_guion() -> void:
	var cap: Dictionary = Data.chapter(CAPITULO)
	for e in ["intro", "charla1", "charla2", "charla3", "antena", "cerca", "ultimo", "final", "retirada"]:
		ok(cap.script.has(e) and cap.script[e].size() > 0, "el guion tiene la escena " + e)
	var prohibidas := ["acá", "vos", "ustedes", "tenés", "podés", "querés", "sabés", "mirá", "andá", "vení", "hacé", "decí", "che", "allá", "sos", "tenéis"]
	var textos := []
	for nombre in cap.script:
		for l in cap.script[nombre]:
			if l.has("text"): textos.append(str(l.text))
			for o in l.get("opciones", []): textos.append(str(o.text) + " " + str(o.name))
			if l.has("titulo"): textos.append(str(l.titulo) + " " + str(l.get("nota", "")))
			for id in (l.who if l.get("who") is Array else ([l.who] if l.has("who") else [])):
				ok(Data.ELENCO.has(str(id)) or str(id).begins_with("@"), "quien habla está en el elenco: " + str(id))
	ok(textos.size() > 120, "hay guion: %d textos" % textos.size())
	var limpio := RegEx.new()
	limpio.compile("[^a-záéíóúüñ]+")
	for t in textos:
		var palabras: Array = limpio.sub(t.to_lower(), " ", true).split(" ", false)
		for p in prohibidas: ok(not palabras.has(p), "«%s» no va en español neutro: %s" % [p, t])
		ok(not t.to_lower().contains("cimbel") and not t.contains("Buena Fe"), "ni el título ni la nave se nombran: " + t)


func lo_que_queda() -> void:
	var s := nueva(14)
	sin_enjambre(s)
	Game.decidir(s, Data.chapter(CAPITULO), "radio", "confiesa")
	for b in s.breaches: b.open = false
	for u in nuestros(s): u.escaped = true
	Game._check_result(s, [])
	var l: Dictionary = Game.legado(s)
	ok(str(l).contains("confiesa"), "lo que contestó pasa al capítulo que viene")


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var ver := ""
	var legado = null
	for a in args:
		if a.begins_with("ver="): ver = a.substr(4)
		elif a.begins_with("parte="):
			parte = int(a.substr(6).split("/")[0])
			partes = int(a.substr(6).split("/")[1])
		elif a.begins_with("legado="): legado = Data.ints(JSON.parse_string(FileAccess.get_file_as_string(a.substr(7))))
	if args.size() > 1 and args[0] == "medir":
		var n := int(args[1])
		if legado != null: medir(n, ver, legado, "con el legado")
		else:
			medir(n, ver, null, "sin partida anterior")
			for i in range(1, 9):
				var ruta := "/tmp/claude-0/s/175550425000/scratchpad/casco/legado_%d.json" % i
				if FileAccess.file_exists(ruta): medir(n, ver, Data.ints(JSON.parse_string(FileAccess.get_file_as_string(ruta))), "legado %d" % i)
		quit(0)
		return
	_nadie_en_los_muros()
	el_cable()
	el_empujon()
	quien_sujeta_cae()
	las_grietas()
	la_marea()
	mas_fuertes()
	la_discusion()
	los_cuerpos()
	la_antena()
	el_guion()
	lo_que_queda()
	print("casco: %d comprobaciones, %d fallas" % [pruebas, fallas])
	quit(1 if fallas > 0 else 0)
