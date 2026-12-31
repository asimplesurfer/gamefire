extends RefCounted
# IA de la Guardia y de los vecinos. Cada plan dice a dónde va la unidad y qué hace al
# llegar; quien lo ejecuta (el juego o el simulador) aplica el movimiento y la acción.
#
# Es src/core/ai.js pasado a GDScript, con los mismos nombres en snake_case. Un plan es
#   { x, y, path: [[x, y], ...], action }      action: null, { type: "attack", target: id }
#                                                       o { type: "escape" }
#
#   const AI = preload("res://src/core/ai.gd")

const Data = preload("res://src/data/data.gd")
const Game = preload("res://src/core/game.gd")


static func _stay(u: Dictionary) -> Dictionary:
	return {"x": u.x, "y": u.y, "path": [[u.x, u.y]], "action": null}


static func _go(reach: Dictionary, n: Dictionary, action) -> Dictionary:
	return {"x": n.x, "y": n.y, "path": Game.path_to(reach, n.x, n.y), "action": action}


# ---------- la Guardia ----------

static func _wall_buddies(s: Dictionary, e: Dictionary) -> int:
	var n := 0
	for j in range(4):
		var o = Game.unit_at(s, e.x + Game.DIR_X[j], e.y + Game.DIR_Y[j])
		if o != null and o.team == e.team and Game.class_of(o).get("wall", false) and not o.noShield: n += 1
	return n


static func _effective_mode(s: Dictionary, e: Dictionary):
	if e.ai == "wall" and _wall_buddies(s, e) == 0: return "zone"   # se quedó solo: rompe filas
	return e.ai


# Casillas donde puede terminar su turno un enemigo, según su modo:
#   guard    no se mueve                 wall     aguanta la línea, solo ataca lo adyacente
#   support  se mueve detrás de la línea zone     ataca lo que tenga a su alcance
#   regroup  arrastrado por el agua: vuelve a su puesto
# Devuelve { stops, reach }; reach es null si no se mueve.
static func _enemy_stops(s: Dictionary, e: Dictionary, occ: Dictionary) -> Dictionary:
	var own := [{"x": e.x, "y": e.y, "cost": 0}]
	if e.stun > 0: return {"stops": [], "reach": null}
	var mode = _effective_mode(s, e)
	if e.mov == 0 or mode == "guard": return {"stops": own, "reach": null}
	if mode == "wall" and not Game.doomed(s, e.y): return {"stops": own, "reach": null}
	var reach := Game.reachable(s, e, occ)
	var stops := []
	for n in reach.values():
		if Game.can_stop(occ, e, n.x, n.y): stops.append(n)
	if mode == "regroup":
		# vuelve a su puesto por el camino más corto y pega solo si le queda alguien a mano
		var safe := []
		for n in stops:
			if not Game.doomed(s, n.y): safe.append(n)
		var lista: Array = stops if safe.is_empty() else safe
		# solo hace falta la distancia de las paradas: no se recorre el mapa entero
		var claves := {}
		for n in lista: claves[Game.key(n.x, n.y)] = true
		var field := Game.distance_field(s, [e.home], claves)
		Game.stable_sort(lista, func(a, b):
			var da: int = field.get(Game.key(a.x, a.y), 99)
			var db: int = field.get(Game.key(b.x, b.y), 99)
			return da - db if da != db else a.cost - b.cost)
		return {"stops": [lista[0] if not lista.is_empty() else null], "reach": reach}
	if mode == "lair" and e.leash != null:      # no se aleja de su guarida
		var guarida := []
		for n in stops:
			if absi(n.x - e.home[0]) + absi(n.y - e.home[1]) <= e.leash: guarida.append(n)
		return {"stops": guarida, "reach": reach}
	if mode == "support" and e.leash != null and _any_wall(s):
		var cerca := []
		for n in stops:
			if n.y <= e.leash or (n.x == e.x and n.y == e.y): cerca.append(n)
		stops = cerca
	return {"stops": stops, "reach": reach}


# ¿queda en el mapa alguien que todavía forma en la línea?
static func _any_wall(s: Dictionary) -> bool:
	for o in s.units:
		if Game.on_map(o) and o.ai == "wall": return true
	return false


# Para cada enemigo, las casillas que puede atacar en su próxima fase:
# [{ e, tiles }], con tiles como conjunto de claves (clave -> true).
static func build_threat(s: Dictionary, occ = null) -> Array:
	if occ == null: occ = Game.occupancy(s)
	# walkable va escrito acá mismo, con el mapa a mano: son muchas casillas por enemigo
	var mapa: Array = s.tiles
	var w: int = s.w
	var hh: int = s.h - s.fallen
	var walk: Dictionary = Data.WALKABLE
	var alturas: bool = s.has("alturas")
	var list := []
	var hay_capsulas: bool = s.has("thaw") and not Game.pods(s).is_empty()
	var hay_canteros: bool = Game.beds_in(s, "sano") > 0
	for e in s.units:
		if not Game.on_map(e) or e.team != "enemy" or e.has("coraza"): continue
		if hay_capsulas and e.ai == "roe": continue     # mientras haya cápsulas, el roedor no ataca a la gente
		if hay_canteros and e.ai == "plaga": continue   # ni mientras haya un cantero sano que morder
		var arma = Game.weapon_of(e)
		if arma == null: continue
		var stops: Array = _enemy_stops(s, e, occ).stops
		var tiles := {}
		var wmin: int = arma.min
		var wmax: int = arma.max
		for p in stops:
			var px: int = p.x
			var py: int = p.y
			for dy in range(-wmax, wmax + 1):
				var y := py + dy
				if y < 0 or y >= hh: continue             # fila fuera del mapa: nada que pisar
				var ady := absi(dy)
				for dx in range(ady - wmax, wmax - ady + 1):
					var d := absi(dx) + ady
					if d < wmin: continue
					var x := px + dx
					if x < 0 or x >= w: continue
					var k := (y << 6) | x
					if tiles.has(k) or not walk.has(mapa[y][x]): continue
					if alturas:
						if Game.weapon_reaches(s, arma, px, py, x, y): tiles[k] = true
					elif d == 1 or Game.line_of_sight(s, px, py, x, y): tiles[k] = true
		list.append({"e": e, "tiles": tiles})
	return list


# Daño esperado que recibiría u si termina su turno en (x, y).
static func threat_at(s: Dictionary, threat: Array, u: Dictionary, x: int, y: int) -> float:
	var sum := 0.0
	var k := Game.key(x, y)
	var wu = Game.weapon_of(u)
	for th in threat:
		if not th.tiles.has(k): continue
		var e: Dictionary = th.e
		var w = Game.weapon_of(e)
		var tri: int = Data.triangle(w, wu)
		var dmg: int = maxi(0, e.str + w.mt + tri - u.def)
		@warning_ignore("integer_division")
		if s.has("empujon"): dmg /= int(s.empujon.get("flojo", 1))
		var hit: int = maxi(0, mini(100, w.hit + e.skl * 2 + tri * 15 - u.spd * 2 - (25 if e.wet else 0)))
		sum += float(dmg * hit) / 100.0
	return sum


# Todas las casillas que la Guardia tiene a tiro: conjunto de claves (clave -> true).
# seen: si no es null, solo cuenta a los que se ven (ver Game.seen_tiles).
static func danger_tiles(s: Dictionary, seen = null) -> Dictionary:
	var all := {}
	for th in build_threat(s):
		if not Game.sees(seen, th.e): continue
		for k in th.tiles: all[k] = true
	return all


static func plan_enemy(s: Dictionary, e: Dictionary) -> Dictionary:
	if not Game.on_map(e) or e.stun > 0 or e.has("coraza"): return _stay(e)
	var cebo := _plan_senuelo(s, e)
	if not cebo.is_empty(): return cebo
	if e.ai == "roe": return _plan_roedor(s, e)
	if e.ai == "plaga": return _plan_plaga(s, e)
	if e.ai == "hunt" or e.ai == "lair": return _plan_swarm(s, e)
	var occ := Game.occupancy(s)
	if e.ai == "wall" and _wall_buddies(s, e) == 0: e.ai = "zone"
	var es := _enemy_stops(s, e, occ)
	var stops: Array = es.stops
	var reach = es.reach
	var best = null
	for p in stops:
		var fall := 1000 if Game.doomed(s, p.y) else 0
		for t in Game.targets_from(s, e, p.x, p.y):
			var f := Game.forecast(s, e, t, p.x, p.y)
			if f.out == null or f.out.dmg <= 0: continue
			var sc: float = Game.expected_damage(f.out)
			if f.out.dmg * f.out.times >= t.hp: sc += float(30 * f.out.hit) / 100.0
			if t.id == "cayo": sc += 4
			sc -= Game.expected_damage(f.back) * 0.4
			sc -= p.cost * 0.05 + fall
			if best == null or sc > best.sc: best = {"sc": sc, "p": p, "t": t}
	if best == null and e.ai == "regroup" and not stops.is_empty() and reach != null:
		return _go(reach, stops[0], null)
	if best != null and best.sc > -500:
		return {"x": best.p.x, "y": best.p.y,
			"path": Game.path_to(reach, best.p.x, best.p.y) if reach != null else [[e.x, e.y]],
			"action": {"type": "attack", "target": best.t.id}}
	# sin nadie a tiro: aguanta, salvo que el suelo se vaya
	if Game.doomed(s, e.y) and e.mov > 0:
		var r := Game.reachable(s, e, occ)
		var safe := []
		for n in r.values():
			if Game.can_stop(occ, e, n.x, n.y) and not Game.doomed(s, n.y): safe.append(n)
		Game.stable_sort(safe, func(a, b): return a.y - b.y if a.y != b.y else a.cost - b.cost)
		if not safe.is_empty(): return _go(r, safe[0], null)
	return _stay(e)


# El señuelo: si e tiene a su alcance, este turno, a alguien rociado con el señuelo, lo
# ataca a él y a nadie más, sea cual sea su manera de pelear (los roedores sueltan la
# cápsula; el que guarda un puesto no lo deja, pero le pega si le llega). De varias
# casillas desde donde atacarlo, la que más daño le haga. {} si no hay señuelo a tiro.
static func _plan_senuelo(s: Dictionary, e: Dictionary) -> Dictionary:
	var cebos := []
	for u in s.units:
		if u.get("senuelo", false) and Game.on_map(u) and not Game.friendly(u, e): cebos.append(u)
	if cebos.is_empty(): return {}
	var es := _enemy_stops(s, e, Game.occupancy(s))
	var stops: Array = es.stops
	var reach = es.reach
	var best = null
	for p in stops:
		if p == null: continue
		for t in cebos:
			if not Game.can_hit(s, e, p.x, p.y, t.x, t.y): continue
			var f := Game.forecast(s, e, t, p.x, p.y)
			if f.out == null: continue
			var sc: float = Game.expected_damage(f.out) - Game.expected_damage(f.back) * 0.3 - p.cost * 0.05
			if best == null or sc > best.sc: best = {"sc": sc, "p": p, "t": t}
	if best == null:
		if s.get("kind") != "tunel" or reach == null or stops.is_empty(): return {}
		var metas := []                             # en la garganta, si no le llega va hacia él igual
		for t in cebos:
			for j in range(4):
				var x: int = t.x + Game.DIR_X[j]
				var y: int = t.y + Game.DIR_Y[j]
				if Game.can_step(s, t.x, t.y, x, y): metas.append([x, y])
		return _acercarse(s, e, reach, stops, metas)
	return {"x": best.p.x, "y": best.p.y,
		"path": Game.path_to(reach, best.p.x, best.p.y) if reach != null else [[e.x, e.y]],
		"action": {"type": "attack", "target": best.t.id}}


# ---------- el enjambre ----------

# hunt: pega a lo que tenga a mano y, si no, va hacia el tripulante más cercano.
# lair: lo mismo, pero sin alejarse de su guarida (leash casillas): si no tiene a quién
# pegarle, vuelve a ella. A igual daño prefieren a quien sella las aberturas.
static func _plan_swarm(s: Dictionary, e: Dictionary) -> Dictionary:
	if s.has("empujon"): return _plan_casco(s, e)
	var occ := Game.occupancy(s)
	var es := _enemy_stops(s, e, occ)
	var stops: Array = es.stops
	var reach = es.reach
	var best = null
	for p in stops:
		for t in Game.targets_from(s, e, p.x, p.y):
			if t.has("cosa"): continue                  # las cápsulas son cosa de los roedores
			var f := Game.forecast(s, e, t, p.x, p.y)
			if f.out == null or f.out.dmg <= 0: continue
			var sc: float = Game.expected_damage(f.out)
			if f.out.dmg * f.out.times >= t.hp: sc += float(30 * f.out.hit) / 100.0
			if Game.class_of(t).get("seals", false): sc += 2.5
			sc -= Game.expected_damage(f.back) * 0.3
			sc -= p.cost * 0.05
			if best == null or sc > best.sc: best = {"sc": sc, "p": p, "t": t}
	if best != null:
		return {"x": best.p.x, "y": best.p.y,
			"path": Game.path_to(reach, best.p.x, best.p.y) if reach != null else [[e.x, e.y]],
			"action": {"type": "attack", "target": best.t.id}}
	if reach == null or stops.is_empty(): return _stay(e)
	var metas := []
	if e.ai == "lair":
		metas.append(e.home)
	else:
		var a_salvo := []                           # quien está en la antesala interesa menos: ahí no se entra
		for u in s.units:
			if not Game.on_map(u) or u.team == "enemy" or u.has("cosa"): continue
			var lista: Array = a_salvo if Game.safe(s, u.x, u.y) else metas
			for j in range(4):
				var x: int = u.x + Game.DIR_X[j]
				var y: int = u.y + Game.DIR_Y[j]
				if Game.can_step(s, u.x, u.y, x, y): lista.append([x, y])
		if metas.is_empty(): metas = a_salvo
	return _acercarse(s, e, reach, stops, metas)


# Afuera, sobre el casco: un golpe empuja, y lo que buscan es sacar a la tripulación de la nave.
# Cada uno mira desde qué lado pegarle a quien tenga a mano para que salga por el borde (sobre
# todo si nadie lo sujeta, o si es él quien sujeta a otro) o para que quede más cerca de él.
# Los chicos solo pegan si empujando ganan algo; si no, buscan otro lado. El que no llega a
# nadie elige a uno que no tenga ya encima a medio enjambre y va a ponerse del
# lado de adentro: así lo van rodeando.
static func _plan_casco(s: Dictionary, e: Dictionary) -> Dictionary:
	var occ := Game.occupancy(s)
	var es := _enemy_stops(s, e, occ)
	var stops: Array = es.stops
	var reach = es.reach
	var chico: bool = e.cls in ["roedor", "mosquito"]
	var best = null
	for p in stops:
		for t in Game.targets_from(s, e, p.x, p.y):
			var f := Game.forecast(s, e, t, p.x, p.y)
			if f.out == null: continue
			var sc: float = Game.expected_damage(f.out)
			var empuja := _lo_que_empuja(s, e, t, f, p, occ)
			if f.out.dmg * f.out.times >= t.hp: sc += 30.0 * f.out.hit / 100.0
			elif empuja <= 0.0 and chico: continue        # así no lo arrima a ningún borde: mejor buscarle el otro lado
			if Game.class_of(t).get("seals", false): sc += 2.5
			sc += empuja
			sc -= Game.expected_damage(f.back) * 0.15 + p.cost * 0.05
			if best == null or sc > best.sc: best = {"sc": sc, "p": p, "t": t}
	if best != null and best.sc > 0.0:
		return {"x": best.p.x, "y": best.p.y,
			"path": Game.path_to(reach, best.p.x, best.p.y) if reach != null else [[e.x, e.y]],
			"action": {"type": "attack", "target": best.t.id}}
	if reach == null or stops.is_empty(): return _stay(e)
	if e.ai == "lair":                             # espera cerca de su grieta hasta que alguien se arrima, y ahí sale a buscarlo
		if not s.units.any(func(u): return u.team == "player" and Game.on_map(u) and absi(u.x - e.home[0]) + absi(u.y - e.home[1]) <= int(e.leash) + 2): return _acercarse(s, e, reach, stops, [e.home])
		e.ai = "hunt"
	var presa = null
	var menos := 0.0
	for t in s.units:
		if t.team != "player" or not Game.on_map(t) or t.get("flota", false): continue
		var lejos: float = absi(t.x - e.x) + absi(t.y - e.y)
		for o in s.units:
			if o.team == "enemy" and Game.on_map(o) and not is_same(o, e) and absi(o.x - t.x) + absi(o.y - t.y) <= 3: lejos += 1.5
		if Game.has_grip(s, t.x, t.y): lejos += 4.0
		if presa == null or lejos < menos:
			presa = t
			menos = lejos
	if presa == null: return _stay(e)
	var metas := []                               # al lado de la presa: primero, donde un golpe la saque de la nave
	var cerca := []
	for j in range(4):
		var x: int = presa.x - Game.DIR_X[j]
		var y: int = presa.y - Game.DIR_Y[j]
		if not Game.can_step(s, presa.x, presa.y, x, y) or occ.has(Game.key(x, y)): continue
		cerca.append([x, y])
		if Game.to_void(s, presa.x, presa.y, Game.DIR_X[j], Game.DIR_Y[j]) <= 8: metas.append([x, y])
	if metas.is_empty(): metas = cerca
	if metas.is_empty(): metas = [[presa.x, presa.y]]
	return _acercarse(s, e, reach, stops, metas)


# Lo que vale el empujón de e a t desde p: mandarlo al vacío es casi todo; si alguien lo
# sujeta, bastante; y si no llega al borde, cuánto lo arrima.
static func _lo_que_empuja(s: Dictionary, e: Dictionary, t: Dictionary, f: Dictionary, p: Dictionary, occ: Dictionary) -> float:
	var sc := 0.0
	var hit: float = f.out.hit / 100.0
	if int(f.out.get("burbuja", 0)) == 0:
		var va := Game.push_plan(s, e, t, p.x, p.y, t.x, t.y, occ)
		if va.que == "fuera":
			sc += (15.0 if va.flota else 40.0) * hit
			if not va.flota and Game.holding(s, t) != null: sc += 40.0 * hit      # y con él, el que colgaba de su cable
		elif va.que == "corre": sc += (Game.void_near(s, t.x, t.y) - Game.void_near(s, va.x, va.y)) * hit
		else: sc -= 1.0
		if Game.holding(s, t) != null: sc += 4.0 * hit
	if f.back != null and Game.push_plan(s, t, e, t.x, t.y, p.x, p.y, occ).que == "fuera": sc -= 3.0 * f.back.hit / 100.0
	return sc


# Va a la parada que lo deje más cerca de alguna de las metas (a igual distancia, la que
# menos camino le lleve). Si ya está en la mejor, se queda.
static func _acercarse(s: Dictionary, e: Dictionary, reach, stops: Array, metas: Array) -> Dictionary:
	if metas.is_empty(): return _stay(e)
	var field := Game.distance_field(s, metas)
	var mejor = null
	var md := 0
	for n in stops:
		var d: int = field.get(Game.key(n.x, n.y), 99)
		if mejor == null or d < md or (d == md and n.cost < mejor.cost):
			mejor = n
			md = d
	# No hay camino: si lo que lo corta es una compuerta cerrada, va hasta ella y espera
	# del otro lado (el campo se mide otra vez, con las compuertas como si estuvieran abiertas).
	if md >= 99 and s.has("doors"):
		var cerradas := []
		for d in s.doors:
			if d.open: continue
			for t in d.tiles:
				cerradas.append(t)
				s.tiles[t[1]][t[0]] = "J"
		if not cerradas.is_empty():
			field = Game.distance_field(s, metas)
			for t in cerradas: s.tiles[t[1]][t[0]] = "I"
			mejor = null
			for n in stops:
				var d: int = field.get(Game.key(n.x, n.y), 99)
				if mejor == null or d < md or (d == md and n.cost < mejor.cost):
					mejor = n
					md = d
		if md >= 99: return _stay(e)
	if mejor == null or (mejor.x == e.x and mejor.y == e.y): return _stay(e)
	return _go(reach, mejor, null)


# roe: el roedor no busca pelea. Va derecho a una cápsula en deshielo y la muerde: de las
# que tenga a mano, la más rota. Si no queda ninguna, se porta como el resto del enjambre.
static func _plan_roedor(s: Dictionary, e: Dictionary) -> Dictionary:
	var capsulas: Array = Game.pods(s)
	if capsulas.is_empty(): return _plan_swarm(s, e)
	var occ := Game.occupancy(s)
	var es := _enemy_stops(s, e, occ)
	var stops: Array = es.stops
	var reach = es.reach
	var best = null
	for p in stops:
		for c in capsulas:
			if not Game.can_hit(s, e, p.x, p.y, c.x, c.y): continue
			var sc: float = -float(c.hp) - p.cost * 0.05
			if best == null or sc > best.sc: best = {"sc": sc, "p": p, "t": c}
	if best != null:
		return {"x": best.p.x, "y": best.p.y,
			"path": Game.path_to(reach, best.p.x, best.p.y) if reach != null else [[e.x, e.y]],
			"action": {"type": "attack", "target": best.t.id}}
	if reach == null or stops.is_empty(): return _stay(e)
	var metas := []
	for c in capsulas:
		for j in range(4):
			var x: int = c.x + Game.DIR_X[j]
			var y: int = c.y + Game.DIR_Y[j]
			if Game.can_step(s, c.x, c.y, x, y): metas.append([x, y])
	return _acercarse(s, e, reach, stops, metas)


# plaga: el roedor de la sala de agricultura. No busca pelea: va al cantero sano más
# cercano y se queda adentro hasta que se infesta. Prefiere los que no tienen a nadie
# parado (ahí no prende). Sin canteros sanos, se porta como el resto del enjambre.
static func _plan_plaga(s: Dictionary, e: Dictionary) -> Dictionary:
	var libres := []
	var cuidados := []
	for b in s.get("canteros", []):
		if b.estado != "sano": continue
		(libres if Game.in_bed(s, b, false).is_empty() else cuidados).append(b)
	var sanos: Array = cuidados if libres.is_empty() else libres
	if sanos.is_empty(): return _plan_swarm(s, e)
	var occ := Game.occupancy(s)
	var es := _enemy_stops(s, e, occ)
	if es.reach == null or es.stops.is_empty(): return _stay(e)
	for b in sanos:                                 # ya está adentro: sigue mordiendo
		if e.x >= b.x0 and e.x <= b.x1 and e.y >= b.y0 and e.y <= b.y1: return _stay(e)
	var metas := []
	for b in sanos:
		for y in range(b.y0, b.y1 + 1):
			for x in range(b.x0, b.x1 + 1):
				if Game.can_stop(occ, e, x, y): metas.append([x, y])
	return _acercarse(s, e, es.reach, es.stops, metas)


# ---------- los vecinos ----------

static func _context(s: Dictionary) -> Dictionary:
	var occ := Game.occupancy(s)
	var fighters := []
	for e in s.units:
		if Game.on_map(e) and e.team == "enemy" and e.ai != "guard": fighters.append(e)
	return {
		"occ": occ,
		"threat": build_threat(s, occ),
		"exitField": Game.distance_field(s, Game.exit_tiles(s, "E")),
		"cayo": Game.unit_by_id(s, "cayo"),
		"urraca": Game.unit_by_id(s, "urraca"),
		"left": Game.turns_left(s),
		"fighters": fighters
	}


# ¿le queda el tiempo justo para llegar a la salida?
static func _must_hurry(c: Dictionary, u: Dictionary) -> bool:
	var d = c.exitField.get(Game.key(u.x, u.y))
	return d != null and ceil(float(d) / float(u.mov)) >= c.left - 1


static func _stops_of(s: Dictionary, u: Dictionary, c: Dictionary) -> Dictionary:
	var reach := Game.reachable(s, u, c.occ)
	var stops := []
	var exits := []
	for n in reach.values():
		if not Game.can_stop(c.occ, u, n.x, n.y): continue
		stops.append(n)
		if Game.is_exit(s, n.x, n.y): exits.append(n)
	Game.stable_sort(exits, func(a, b): return a.cost - b.cost)
	return {"reach": reach, "stops": stops, "exit": exits[0] if not exits.is_empty() else null}


# Elige la parada con mejor nota. La nota la da score(n); el suelo que cae siempre pesa.
static func _pick(s: Dictionary, stops: Array, score: Callable):
	var best = null
	var best_sc := 0.0
	for n in stops:
		var sc: float = score.call(n) - (1000 if Game.doomed(s, n.y) else 0) - n.cost * 0.01
		if best == null or sc > best_sc:
			best = n
			best_sc = sc
	return best


# Civiles: escapan en cuanto pueden. Mientras tanto siguen a Cayo sin adelantarlo,
# evitando las casillas que la Guardia tiene a tiro.
static func _plan_civil(s: Dictionary, u: Dictionary, c: Dictionary) -> Dictionary:
	var so := _stops_of(s, u, c)
	var reach: Dictionary = so.reach
	if so.exit != null: return _go(reach, so.exit, {"type": "escape"})
	var leader = c.cayo if c.cayo != null and Game.on_map(c.cayo) else null
	var rush: bool = leader == null or _must_hurry(c, u) or c.fighters.is_empty()
	var field: Dictionary = c.exitField if rush else Game.distance_field(s, [[leader.x, leader.y]])
	var threat: Array = c.threat
	var n = _pick(s, so.stops, func(p):
		var d = field.get(Game.key(p.x, p.y))
		var sc: float = -(60 if d == null else d) * (2.0 if rush else 1.2)
		sc -= threat_at(s, threat, u, p.x, p.y) * 3
		if not rush and p.y <= leader.y: sc -= 8 + (leader.y - p.y) * 4
		return sc)
	return _go(reach, n, null)


# casillas libres desde las que se puede pegar a un enemigo
static func _attack_spots(s: Dictionary, u: Dictionary, c: Dictionary) -> Array:
	var out := []
	for e in s.units:
		if not Game.on_map(e) or e.team != "enemy": continue
		for j in range(4):
			var x: int = e.x + Game.DIR_X[j]
			var y: int = e.y + Game.DIR_Y[j]
			if Game.walkable(s, x, y) and Game.can_stop(c.occ, u, x, y): out.append([x, y])
	return out


# Milicianos: pegan al que tengan a mano; si no, van hacia el enemigo más cercano;
# si no hay camino, siguen a Urraca. Se van cuando no queda Guardia o se acaba el tiempo.
static func _plan_milicia(s: Dictionary, u: Dictionary, c: Dictionary) -> Dictionary:
	var so := _stops_of(s, u, c)
	var reach: Dictionary = so.reach
	var stops: Array = so.stops
	var exit = so.exit
	var threat: Array = c.threat
	var hurry := _must_hurry(c, u)
	if exit != null and (hurry or c.left <= 2): return _go(reach, exit, {"type": "escape"})

	var best = null
	if not hurry:
		for p in stops:
			if Game.doomed(s, p.y): continue
			for t in Game.targets_from(s, u, p.x, p.y):
				var f := Game.forecast(s, u, t, p.x, p.y)
				if f.out == null or f.out.dmg <= 0: continue
				var sc: float = Game.expected_damage(f.out)
				if f.out.dmg * f.out.times >= t.hp: sc += float(25 * f.out.hit) / 100.0
				sc -= Game.expected_damage(f.back) * 0.5
				sc -= threat_at(s, threat, u, p.x, p.y) * 0.25 + p.cost * 0.05
				if best == null or sc > best.sc: best = {"sc": sc, "p": p, "t": t}
	var weak: bool = u.hp <= 6
	if best != null and not (weak and exit != null):
		return _go(reach, best.p, {"type": "attack", "target": best.t.id})
	if exit != null and (c.fighters.is_empty() or weak): return _go(reach, exit, {"type": "escape"})

	var field = null
	if hurry or c.fighters.is_empty(): field = c.exitField
	else:
		var spots := _attack_spots(s, u, c)
		var f = Game.distance_field(s, spots) if not spots.is_empty() else null
		if f != null and f.has(Game.key(u.x, u.y)): field = f
		elif c.urraca != null and Game.on_map(c.urraca): field = Game.distance_field(s, [[c.urraca.x, c.urraca.y]])
		else: field = c.exitField
	var n = _pick(s, stops, func(p):
		var d = field.get(Game.key(p.x, p.y))
		return -(60 if d == null else d) * 2 - threat_at(s, threat, u, p.x, p.y) * 0.5)
	return _go(reach, n, null)


static func plan_ally(s: Dictionary, u: Dictionary) -> Dictionary:
	if not Game.on_map(u) or u.stun > 0: return _stay(u)
	var c := _context(s)
	return _plan_milicia(s, u, c) if u.ai == "milicia" else _plan_civil(s, u, c)


# Orden en que actúan: primero los de más adelante, para que no se estorben.
static func ai_order(s: Dictionary, team: String) -> Array:
	var list := []
	for u in s.units:
		if u.team == team and Game.on_map(u) and not u.acted and not u.has("coraza"): list.append(u)
	if team == "ally":
		Game.stable_sort(list, func(a, b): return a.y - b.y if a.ai == b.ai else (-1 if a.ai == "milicia" else 1))
	elif s.has("empujon"):                          # en el casco, primero los que ya están encima
		var gente: Array = s.units.filter(func(u): return u.team == "player" and Game.on_map(u) and not u.get("flota", false))
		var lejos := {}
		for e in list: lejos[e.id] = gente.reduce(func(m, u): return mini(m, absi(u.x - e.x) + absi(u.y - e.y)), 99)
		Game.stable_sort(list, func(a, b): return lejos[a.id] - lejos[b.id])
	else:
		Game.stable_sort(list, func(a, b): return b.y - a.y)
	return list
