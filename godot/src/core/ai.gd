extends RefCounted
# IA de la Guardia y de los vecinos. Cada plan dice a dónde va la unidad y qué hace al
# llegar; quien lo ejecuta (el juego o el simulador) aplica el movimiento y la acción.
#
# Es src/core/ai.js pasado a GDScript, con los mismos nombres en snake_case. Un plan es
#   { x, y, path: [[x, y], ...], action }      action: null, { type: "attack", target: id }
#                                                       o { type: "escape" }
# (en el motín hay más: ver plan_mutiny)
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
		if not Game.on_map(e) or not e.team in ["enemy", "rival"] or e.has("coraza"): continue
		if hay_capsulas and e.ai == "roe": continue     # mientras haya cápsulas, el roedor no ataca a la gente
		if hay_canteros and e.ai == "plaga": continue   # ni mientras haya un cantero sano que morder
		var arma = Game.weapon_of(e)
		if arma == null: continue
		var stops: Array = _enemy_stops(s, e, occ).stops
		var tiles := {}
		var wmin: int = arma.min
		var wmax: int = arma.max
		if s.has("giro"):                             # también le llega a quien cuelga de una pared
			list.append({"e": e, "tiles": _alcance_girando(s, e, stops, wmax)})
			continue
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
		if s.has("giro") and Game.flies(th.e): continue      # el que vuela llega a todos lados: marcarlo todo no dice nada
		if not Game.sees(seen, th.e): continue
		for k in th.tiles: all[k] = true
	return all


static func plan_enemy(s: Dictionary, e: Dictionary) -> Dictionary:
	if not Game.on_map(e) or e.stun > 0 or e.has("coraza"): return _stay(e)
	if e.team == "rival": return plan_mutiny(s, e)
	var cebo := _plan_senuelo(s, e)
	if not cebo.is_empty(): return cebo
	if s.has("giro"): return _plan_sacudida(s, e)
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

const SUICIDA := 8.0                              # lo que pesa que la respuesta lo mate, al elegir a quién atacar
const INUTIL := 20.0                              # y que el golpe no le haga nada: último recurso

# hunt: pega a lo que tenga a mano y, si no, va hacia el tripulante más cercano.
# lair: lo mismo, pero sin alejarse de su guarida (leash casillas): si no tiene a quién
# pegarle, vuelve a ella. A igual daño prefieren a quien sella las aberturas.
# A quién: primero, a quien pueden matar; después, a quien más daño le hagan sin que la
# respuesta los mate. Pero quien tiene a alguien a mano ataca siempre, aunque no le haga
# nada o le cueste la vida: nunca se queda parado al lado.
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
			if f.out == null: continue
			var sc: float = Game.expected_damage(f.out)
			var mata: bool = f.out.dmg * f.out.times >= t.hp
			if mata: sc += float(30 * f.out.hit) / 100.0
			if f.out.dmg <= 0: sc -= INUTIL
			if f.back != null and f.back.dmg * f.back.times >= e.hp:
				sc -= SUICIDA * float(f.back.hit) / 100.0 * (1.0 - float(f.out.hit) / 100.0 if mata else 1.0)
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
		if s.get("kind") == "motin":                # quien está en el piso no se defiende: también van por él
			for u in Game.fallen_units(s):
				if Game.exposed(s, u): metas.append([u.x, u.y])
		if metas.is_empty(): metas = a_salvo
	return _acercarse(s, e, reach, stops, metas)


# Afuera, sobre el casco: un golpe empuja, y lo que buscan es sacar a la tripulación de la nave.
# Quien tenga a alguien a mano le pega siempre. Los grandes eligen a quién y desde qué lado para
# que salga por el borde (sobre todo si va sin cable) o quede más cerca de él; los chicos muerden adonde más duela, para el lado que caiga. El que no llega a nadie va hacia uno que no tenga ya encima a medio enjambre, y se pone
# del lado de adentro: así lo van rodeando.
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
			if f.out.dmg * f.out.times >= t.hp: sc += 30.0 * f.out.hit / 100.0
			if Game.class_of(t).get("seals", false): sc += 2.5
			if not chico: sc += _lo_que_empuja(s, e, t, f, p, occ)
			sc -= Game.expected_damage(f.back) * 0.15 + p.cost * 0.05
			if best == null or sc > best.sc: best = {"sc": sc, "p": p, "t": t}
	if best != null:
		return {"x": best.p.x, "y": best.p.y,
			"path": Game.path_to(reach, best.p.x, best.p.y) if reach != null else [[e.x, e.y]],
			"action": {"type": "attack", "target": best.t.id}}
	if reach == null or stops.is_empty(): return _stay(e)
	var presa = null
	var menos := 0.0
	for t in s.units:
		if t.team != "player" or not Game.on_map(t) or t.get("flota", false) or t.has("cosa"): continue
		var lejos: float = absi(t.x - e.x) + absi(t.y - e.y)
		for o in s.units:
			if o.team == "enemy" and Game.on_map(o) and not is_same(o, e) and absi(o.x - t.x) + absi(o.y - t.y) <= 3: lejos += 1.5
		if presa == null or lejos < menos:
			presa = t
			menos = lejos
	if presa == null: return _acercarse(s, e, reach, stops, _el_borde_de(s, Game.adrift(s)))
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


# Quien salió solo flota lejos de la nave: las casillas desde donde más cerca se lo ve. [] si nadie.
static func _el_borde_de(s: Dictionary, f) -> Array:
	var out := []
	if f == null: return out
	var menos := 99
	for y in range(s.h):
		for x in range(s.w):
			var d: int = absi(x - f.x) + absi(y - f.y)
			if d > menos or not Game.walkable(s, x, y): continue
			if d < menos: out.clear()
			menos = d
			out.append([x, y])
	return out


# Lo que vale el empujón de e a t desde p: mandarlo al vacío es casi todo; si alguien lo
# sujeta, bastante; y si no llega al borde, cuánto lo arrima.
static func _lo_que_empuja(s: Dictionary, e: Dictionary, t: Dictionary, f: Dictionary, p: Dictionary, occ: Dictionary) -> float:
	var sc := 0.0
	var hit: float = f.out.hit / 100.0
	if int(f.out.get("burbuja", 0)) == 0:
		var va := Game.push_plan(s, e, t, p.x, p.y, t.x, t.y, occ)
		if va.que == "fuera":
			sc += (15.0 if va.flota or Game.holding(s, t) != null else 40.0) * hit      # a quien sujeta a otro no lo buscan más que a los demás
		elif va.que == "corre": sc += (Game.void_near(s, t.x, t.y) - Game.void_near(s, va.x, va.y)) * hit
		else: sc -= 1.0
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
	if s.get("kind") == "motin": return plan_mutiny(s, u)
	var c := _context(s)
	return _plan_milicia(s, u, c) if u.ai == "milicia" else _plan_civil(s, u, c)


# Orden en que actúan: primero los de más adelante, para que no se estorben.
static func ai_order(s: Dictionary, team: String) -> Array:
	var list := []
	for u in s.units:
		if u.team == team and Game.on_map(u) and not u.acted and not u.has("coraza"): list.append(u)
	if s.get("kind") == "motin":                    # primero quien lleva a un caído, y después quien tenga a alguien más cerca; quien los encabeza, al final
		var frente := {}
		for e in list: frente[e.id] = s.units.reduce(func(m, u): return m if not Game.on_map(u) or Game.friendly(u, e) else mini(m, absi(u.x - e.x) + absi(u.y - e.y)), 99) + (100 if e.id == s.contra and team != "enemy" else 0) - (200 if e.has("carga") else 0)
		Game.stable_sort(list, func(a, b): return frente[a.id] - frente[b.id])
		return list
	if team == "ally":
		Game.stable_sort(list, func(a, b): return a.y - b.y if a.ai == b.ai else (-1 if a.ai == "milicia" else 1))
	elif s.has("empujon"):                          # en el casco, primero los que ya están encima
		var gente: Array = s.units.filter(func(u): return u.team == "player" and Game.on_map(u) and not u.get("flota", false) and not u.has("cosa"))
		var lejos := {}
		for e in list: lejos[e.id] = gente.reduce(func(m, u): return mini(m, absi(u.x - e.x) + absi(u.y - e.y)), 99)
		Game.stable_sort(list, func(a, b): return lejos[a.id] - lejos[b.id])
	else:
		Game.stable_sort(list, func(a, b): return b.y - a.y)
	return list


# ---------- la sacudida ----------
#
# El enjambre no sabe cuándo va a girar la nave: por eso se lo puede tirar por la compuerta. El mosquito,
# que no se cae, va derecho a quien tenga el timón. El roedor busca una agarradera libre y la muerde
# (Game._roen), salvo que tenga a alguien al lado. Los demás van a lo más cercano, y primero al timón.

static func _plan_sacudida(s: Dictionary, e: Dictionary) -> Dictionary:
	var occ := Game.occupancy(s)
	var es := _enemy_stops(s, e, occ)
	var reach = es.reach
	if reach == null or es.stops.is_empty(): return _stay(e)
	var best = null
	for p in es.stops:
		for t in Game.targets_from(s, e, p.x, p.y):
			if t.has("cosa"): continue
			var f := Game.forecast(s, e, t, p.x, p.y)
			if f.out == null: continue
			var sc: float = Game.expected_damage(f.out) - Game.expected_damage(f.back) * 0.3 - p.cost * 0.05
			if f.out.dmg * f.out.times >= t.hp: sc += float(20 * f.out.hit) / 100.0
			if str(t.id) == s.piloto: sc += 40.0 if Game.flies(e) else 4.0
			if best == null or sc > best.sc: best = {"sc": sc, "p": p, "t": t}
	var pegado: bool = best != null and best.p.x == e.x and best.p.y == e.y
	if e.cls == "roedor" and not pegado and Game.targets_from(s, e, e.x, e.y).is_empty():
		var libre = null
		for p in es.stops:
			if Game.grip_at(s, p.x, p.y) == null: continue
			if libre == null or p.cost < libre.cost: libre = p
		if libre != null: return _go(reach, libre, null)
	if best != null: return _go(reach, best.p, {"type": "attack", "target": best.t.id})
	if Game.flies(e):                               # todavía no llega: se acerca por el aire a quien tiene el timón, o a alguien
		var a = Game.pilot(s)
		if a == null:
			for u in s.units:
				if u.team == "player" and Game.on_map(u) and (a == null or Game.steps_to(s, e.x, e.y, u.x, u.y) < Game.steps_to(s, e.x, e.y, a.x, a.y)): a = u
		if a == null: return _stay(e)
		var m = null
		for p in es.stops:
			var d := Game.steps_to(s, p.x, p.y, a.x, a.y)
			if m == null or d < m.d: m = {"d": d, "p": p}
		return _stay(e) if m == null or m.d >= Game.steps_to(s, e.x, e.y, a.x, a.y) else _go(reach, m.p, null)
	# a pie, por el pasillo: hacia las casillas que quedan debajo o al lado de la gente
	var metas := []
	for u in s.units:
		if u.team != "player" or not Game.on_map(u): continue
		var c := Game.Cruz.cubo(u.x, u.y)
		var piso := Vector2i(u.x, u.y) if not Game.Cruz.en_pared(u.y) else Game.Cruz.casilla(Game.Cruz.lugar(u.x, u.y)[0], 0, c.x - int(Game.Cruz.COLUMNA[Game.Cruz.lugar(u.x, u.y)[0]]), c.z)
		metas.append([piso.x, piso.y])
	return _acercarse(s, e, reach, es.stops, metas)


static func _alcance_girando(s: Dictionary, e: Dictionary, stops: Array, wmax: int) -> Dictionary:
	var out := {}
	if Game.flies(e): return out
	for p in stops:
		var c := Game.Cruz.cubo(p.x, p.y)
		for dz in range(-wmax, wmax + 1):
			for dy in range(0, wmax - absi(dz) + 1):
				var queda := wmax - absi(dz) - dy
				for dx in range(-queda, queda + 1):
					var v := Vector3i(c.x + dx, c.y + dy, c.z + dz)
					if not Game.Cruz.hay_aire(v, s.giro): continue
					for q in Game.Cruz.caras_de(v):
						var k := Game.key(q.x, q.y)
						if not out.has(k) and Data.WALKABLE.has(s.tiles[q.y][q.x]) or Game.grip_at(s, q.x, q.y) != null or Game.crank_at(s, q.x, q.y) != null: out[k] = true
	return out


# ---------- el motín ----------
#
# Cómo juega la mitad de la tripulación que no maneja el jugador (ver «la nave: el motín» en game.gd).
# Sirve para los dos lados, y también para probar el capítulo con las dos mitades jugando solas.
#
#   del lado del planeta  van hacia el timón o la bóveda por el camino que tenga menos gente encima, y
#                         abren lo que encuentren cerrado. Quien los encabeza va detrás de los suyos.
#   del lado de la misión cada uno cuida un puesto, entre la gente del otro lado y lo que quieren. Sale a
#                         pegar, pero sin dejar que le pasen por detrás.
#   los dos               si a uno de los suyos lo bajaron, primero está él: quien lo tenga más cerca va, lo
#                         levanta y lo lleva a una sala; los demás no avanzan, y solo pegan a lo que se les
#                         acerque a esos dos. Cuando está adentro, siguen con lo suyo (ver «el rescate»).
#
# Nadie remata a los que están en el piso. Además de atacar, las acciones que puede traer el plan son
# { type: "timon" | "boveda" | "llaves" | "dejar" }, { type: "levantar", quien }, { type: "puerta", id },
# { type: "heal" | "burb", target }.

const TEMOR := 2.0                                # cuánto se cuida quien los encabeza, mientras tenga a alguien con él
const SENUELO := 3                                # cuál de los que atacan va por el otro lado, para distraer
const CORREA := 6                                 # hasta dónde se aleja de su puesto quien defiende


static func plan_mutiny(s: Dictionary, u: Dictionary) -> Dictionary:
	if u.stun > 0: return _stay(u)
	var occ := Game.occupancy(s)
	var reach := Game.reachable(s, u, occ)
	var stops := []
	for n in reach.values():
		if Game.can_stop(occ, u, n.x, n.y): stops.append(n)
	if stops.is_empty(): return _stay(u)
	var pelea: bool = s.modo in ["timon", "boveda"]
	var duelo: bool = s.get("duelo", false)                          # son dos: cada uno va a buscar al otro
	var ataca: bool = duelo or (Game.side_of_crew(s, str(u.id)) == "planeta" if pelea else u.team == "player")
	var libre: bool = not u.has("resto") and not u.get("fijo", false)
	var jefe: bool = str(u.id) == s.contra and not duelo
	if u.has("carga"): return _llevarlo(s, u, reach, stops)
	# lo que termina el capítulo, si llega
	if libre:
		for p in stops:
			if Game.at_helm(s, u, p.x, p.y): return _go(reach, p, {"type": "timon"})
			if Game.can_open_vault(s, u, p.x, p.y): return _go(reach, p, {"type": "boveda"})
			if Game.can_talk(s, u, p.x, p.y): return _go(reach, p, {"type": "hablar"})
	var heridos := _rescates(s, u) if pelea else []
	if libre:
		for h in heridos:
			if h.va == str(u.id): return _ir_a_buscarlo(s, u, h, reach, stops)
		if s.modo == "boveda":
			var p = _mas_barata(stops, func(n): return not Game.loose_keys(s, n.x, n.y).is_empty())
			if p != null: return _go(reach, p, {"type": "llaves"})
	var metas := _metas_del_motin(s, u)
	var field := _campo_abierto(s, metas)
	var aqui: int = field.get(Game.key(u.x, u.y), 99)
	if libre:
		var cura = _a_quien_curar(s, u, stops)
		if cura != null: return _go(reach, cura.p, {"type": "heal", "target": cura.t.id})
		var burb = _a_quien_cubrir(s, u)
		if burb != null: return {"x": u.x, "y": u.y, "path": [[u.x, u.y]], "action": {"type": "burb", "target": burb.id}}
	# pegar, si vale la pena desde donde queda parado
	var limite := 99 if ataca or not pelea else CORREA               # quien defiende no se aleja de su puesto
	var cubre := not heridos.is_empty()                              # y con uno de los suyos en el piso, nadie sale a buscar pelea
	var best = null
	if not u.has("resto"):
		for p in stops:
			var d: int = field.get(Game.key(p.x, p.y), 99)
			if d > limite and d >= aqui + (1 if aqui <= limite else 0): continue
			for t in Game.targets_from(s, u, p.x, p.y):
				if cubre and p.cost > 1 and not heridos.any(func(h): return absi(h.x - t.x) + absi(h.y - t.y) <= CUBRE): continue
				var f := Game.forecast(s, u, t, p.x, p.y)
				if f.out == null or f.out.dmg <= 0: continue
				var sc: float = Game.expected_damage(f.out)
				if f.out.dmg * f.out.times >= t.hp: sc += float(8 * f.out.hit) / 100.0
				if t.team == "enemy": sc -= 3.0
				elif str(t.id) == s.contra: sc += 6.0
				elif not Game.keys_of(s, str(t.id)).is_empty(): sc += 5.0
				if t.team == "enemy" and Game.fallen_units(s).any(func(o): return Game.friendly(o, u) and Game.exposed(s, o) and absi(o.x - t.x) + absi(o.y - t.y) <= 1): sc += 6.0
				if f.has("also"):
					for g in f.also: sc += Game.expected_damage(g.st) * (-1.5 if Game.friendly(g.u, u) else 1.0)
				sc -= Game.expected_damage(f.back) * (0.9 if jefe else 0.4)
				sc -= p.cost * 0.05 + d * (0.5 if ataca else 0.2)
				if jefe: sc -= 2.5 * (_peligro(s, u, p.x, p.y) - (1 if t.team != "enemy" and f.out.dmg * f.out.times >= t.hp else 0))
				if best == null or sc > best.sc: best = {"sc": sc, "p": p, "t": t, "d": d}
	# quien los encabeza no se para a pelear si tiene camino
	var n = _mejor_parada(s, u, stops, field, ataca, jefe) if not cubre or not ataca else _cerca_del_herido(s, u, stops, heridos)
	if best != null and jefe and ataca and not cubre and n != null and aqui - int(field.get(Game.key(n.x, n.y), 99)) >= 3: best = null
	if best != null: return _go(reach, best.p, {"type": "attack", "target": best.t.id})
	if n == null: return _stay(u)
	if libre and ataca and not cubre:                 # lo cerrado que le corta el paso
		for d in s.doors:
			if d.open or d.stuck or not Game.can_toggle(s, d): continue
			for t in d.tiles:
				if absi(t[0] - n.x) + absi(t[1] - n.y) == 1 and int(field.get(Game.key(t[0], t[1]), 99)) < int(field.get(Game.key(n.x, n.y), 99)):
					return _go(reach, n, {"type": "puerta", "id": d.id})
	return _go(reach, n, null) if n.x != u.x or n.y != u.y else _stay(u)


# --- el rescate ---
#
# Un caído propio que nadie lleva y que no está en una sala. Va a buscarlo quien lo tenga más cerca con
# las manos libres; quien los encabeza (o el que manda), solo si no queda otro. Nadie lo levanta si no
# hay por dónde llevarlo: con una compuerta cerrada primero se la abre, porque con alguien en brazos no se
# puede; y si lo que tapa el camino es gente o bichos, se pelea como siempre hasta que se abra.

const CUBRE := 3                                  # a cuántas casillas de un herido se pelea por él

# Los suyos que todavía no están a salvo: { id, x, y, va }. va es quién lo va a buscar, o "" si ya lo
# llevan en brazos.
static func _rescates(s: Dictionary, u: Dictionary) -> Array:
	var out := []
	var salas := Game.refuge_tiles(s)
	if salas.is_empty(): return out
	var libres := []
	for o in s.units:
		if not Game.on_map(o) or not Game.friendly(o, u): continue
		if not o.has("carga"):
			if o.stun == 0: libres.append(o)
			continue
		var k = Game.crate_of(s, o)
		if k != null and k.has("quien") and Game.friendly(u, Game.unit_by_id(s, str(k.quien))) and not Game.in_refuge(s, o.x, o.y):
			out.append({"id": str(k.quien), "x": o.x, "y": o.y, "va": ""})
	var faltan: Array = Game.fallen_units(s).filter(func(o): return Game.friendly(o, u) and not Game.in_refuge(s, o.x, o.y) and Game.fallen_box(s, str(o.id)) != null and Game.fallen_box(s, str(o.id)).por == "")
	if faltan.is_empty(): return out
	var tropa := libres.filter(func(o): return not str(o.id) in [s.contra, s.manda])
	if not tropa.is_empty(): libres = tropa
	var hasta_la_sala := _campo(s, u, salas, true)
	Game.stable_sort(faltan, func(a, b): return int(b.get("mordido", 0)) - int(a.get("mordido", 0)))      # primero, a quien ya se lo están comiendo
	for h in faltan:
		if not hasta_la_sala.has(Game.key(h.x, h.y)): continue
		var hasta_el := _campo(s, u, [[h.x, h.y]], true)
		var mejor = null
		for o in libres:
			if mejor == null or int(hasta_el.get(Game.key(o.x, o.y), 99)) < int(hasta_el.get(Game.key(mejor.x, mejor.y), 99)): mejor = o
		if mejor == null or not hasta_el.has(Game.key(mejor.x, mejor.y)): continue
		libres.erase(mejor)
		out.append({"id": str(h.id), "x": h.x, "y": h.y, "va": str(mejor.id)})
	return out


# Las distancias hasta metas, con los del otro bando y los bichos como paredes. abiertas: como si no
# hubiera compuertas cerradas.
static func _campo(s: Dictionary, u: Dictionary, metas: Array, abiertas: bool) -> Dictionary:
	var eran := []
	if abiertas:
		for d in s.doors:
			if d.open: continue
			for t in d.tiles: eran.append([t[0], t[1], "J"])
	for o in s.units:
		if Game.on_map(o) and not Game.friendly(o, u): eran.append([o.x, o.y, "ù"])
	for c in eran:
		var ch: String = c[2]
		c[2] = s.tiles[c[1]][c[0]]
		s.tiles[c[1]][c[0]] = ch
	var field := Game.distance_field(s, metas)
	eran.reverse()
	for c in eran: s.tiles[c[1]][c[0]] = c[2]
	return field


# La parada que queda más cerca según field, o null si ninguna lo acerca.
static func _un_paso(u: Dictionary, stops: Array, field: Dictionary) -> Variant:
	var mejor = null
	var md: int = field.get(Game.key(u.x, u.y), 99)
	for n in stops:
		var d: int = field.get(Game.key(n.x, n.y), 99)
		if d < md or (mejor != null and d == md and n.cost < mejor.cost):
			mejor = n
			md = d
	return mejor


# A buscar a h: si lo alcanza, lo levanta; si no, se acerca y abre lo que encuentre cerrado.
static func _ir_a_buscarlo(s: Dictionary, u: Dictionary, h: Dictionary, reach: Dictionary, stops: Array) -> Dictionary:
	var donde := [int(h.x), int(h.y)]
	if not _campo(s, u, Game.refuge_tiles(s), false).has(Game.key(h.x, h.y)):       # hay una compuerta cerrada entre él y las salas
		var puerta = _la_que_lo_encierra(s, u, h)
		if puerta != null: return _ir_a_abrir(s, u, puerta, reach, stops)
	else:
		var p = _mas_barata(stops, func(n): return absi(n.x - h.x) + absi(n.y - h.y) <= 1)
		if p != null: return _go(reach, p, {"type": "levantar", "quien": h.id})
	var n = _un_paso(u, stops, _campo(s, u, [donde], true))
	if n == null: n = {"x": u.x, "y": u.y}
	for d in s.doors:                              # la que lo separa de él
		if d.open or d.stuck or not Game.can_toggle(s, d): continue
		if _campo(s, u, [donde], false).has(Game.key(n.x, n.y)): break
		if d.tiles.any(func(t): return absi(t[0] - n.x) + absi(t[1] - n.y) == 1): return _go(reach, n, {"type": "puerta", "id": d.id})
	return _go(reach, n, null) if n.x != u.x or n.y != u.y else _stay(u)


# De las compuertas cerradas que dan al lugar donde está h, la que queda más cerca de él y de las salas.
static func _la_que_lo_encierra(s: Dictionary, u: Dictionary, h: Dictionary) -> Variant:
	var suyo := _campo(s, u, [[h.x, h.y]], false)
	var salas := _campo(s, u, Game.refuge_tiles(s), true)
	var mejor = null
	var md := 999
	for d in s.doors:
		if d.open or d.stuck or not Game.can_toggle(s, d): continue
		for t in d.tiles:
			for j in range(4):
				var k := Game.key(t[0] + Game.DIR_X[j], t[1] + Game.DIR_Y[j])
				if not suyo.has(k) or not salas.has(k): continue
				var v: int = int(suyo[k]) + int(salas[k])
				if v < md:
					md = v
					mejor = d
	return mejor


static func _ir_a_abrir(s: Dictionary, u: Dictionary, d: Dictionary, reach: Dictionary, stops: Array) -> Dictionary:
	var p = _mas_barata(stops, func(n): return d.tiles.any(func(t): return absi(t[0] - n.x) + absi(t[1] - n.y) == 1))
	if p != null: return _go(reach, p, {"type": "puerta", "id": d.id})
	var n = _un_paso(u, stops, _campo(s, u, d.tiles, true))
	return _go(reach, n, null) if n != null else _stay(u)


# Con uno de los suyos en brazos: derecho a una sala. Si lo que le tapa el camino es gente o bichos, espera
# con él a que los demás le abran paso; si no queda quien, o si lo que hay es una compuerta cerrada, lo
# deja en el piso para tener las manos libres.
static func _llevarlo(s: Dictionary, u: Dictionary, reach: Dictionary, stops: Array) -> Dictionary:
	var salas := Game.refuge_tiles(s)
	var hay := {}
	for p in salas: hay[Game.key(p[0], p[1])] = true
	var libre: bool = not u.has("resto") and not u.get("fijo", false)
	var adentro = _mas_barata(stops, func(n): return hay.has(Game.key(n.x, n.y)) and Game.crates_at(s, n.x, n.y) == 0)
	if adentro == null: adentro = _mas_barata(stops, func(n): return hay.has(Game.key(n.x, n.y)))
	if adentro != null: return _go(reach, adentro, {"type": "dejar"} if libre else null)
	var n = _un_paso(u, stops, _campo(s, u, salas, false))
	if n != null: return _go(reach, n, null)
	var field := Game.distance_field(s, salas)
	if field.has(Game.key(u.x, u.y)) and s.units.any(func(o): return Game.on_map(o) and not is_same(o, u) and Game.friendly(o, u) and o.stun == 0 and not o.has("carga")):
		n = _un_paso(u, stops, field)
		return _go(reach, n, null) if n != null else _stay(u)
	return {"x": u.x, "y": u.y, "path": [[u.x, u.y]], "action": {"type": "dejar"}} if libre else _stay(u)


# Los que no lo llevan se quedan cerca, sin taparle el paso a quien va: a dos casillas.
static func _cerca_del_herido(s: Dictionary, u: Dictionary, stops: Array, heridos: Array) -> Variant:
	var campos := heridos.map(func(h): return _campo(s, u, [[h.x, h.y]], true))
	var mejor = null
	var mv := 0.0
	for n in stops:
		if Game.in_refuge(s, n.x, n.y): continue
		var d := 99
		for c in campos: d = mini(d, int(c.get(Game.key(n.x, n.y), 99)))
		var v: float = -absf(float(d) - 2.0) - n.cost * 0.05 - TEMOR * 0.5 * _peligro(s, u, n.x, n.y) * (1.0 if str(u.id) == s.contra else 0.0)
		if mejor == null or v > mv:
			mejor = n
			mv = v
	return mejor


# Cuántos le pueden llegar en el turno que viene si se queda en (x, y): los bichos cuentan la mitad.
static func _peligro(s: Dictionary, u: Dictionary, x: int, y: int) -> float:
	var n := 0.0
	for o in s.units:
		if not Game.on_map(o) or Game.friendly(o, u): continue
		var w = Game.weapon_of(o)
		if absi(o.x - x) + absi(o.y - y) <= int(o.mov) + (int(w.max) if w != null else 0): n += 0.5 if o.team == "enemy" else 1.0
	return n


static func _mas_barata(stops: Array, sirve: Callable) -> Variant:
	var mejor = null
	for n in stops:
		if (mejor == null or n.cost < mejor.cost) and sirve.call(n): mejor = n
	return mejor


# El campo de distancias como si todas las compuertas estuvieran abiertas: la tripulación las abre.
static func _campo_abierto(s: Dictionary, metas: Array) -> Dictionary:
	var cerradas := []
	for d in s.doors:
		if d.open: continue
		for t in d.tiles:
			cerradas.append(t)
			s.tiles[t[1]][t[0]] = "J"
	var field := Game.distance_field(s, metas)
	for t in cerradas: s.tiles[t[1]][t[0]] = "I"
	return field


# Adónde va cada uno.
static func _metas_del_motin(s: Dictionary, u: Dictionary) -> Array:
	if s.get("duelo", false):
		var otro = Game.unit_by_id(s, s.manda if str(u.id) == s.contra else s.contra)
		return _al_lado_de(s, otro.x, otro.y)
	if s.modo == "hablar":
		var c = Game.unit_by_id(s, s.contra)
		return _al_lado_de(s, c.x, c.y) if u.team == "player" and c != null else [[u.x, u.y]]
	if s.modo == "abrir": return s.boveda.puerta.map(func(p): return [int(p[0]) + 1, int(p[1])])
	if Game.side_of_crew(s, str(u.id)) == "mision":
		var fila: Array = s.frente.filter(func(id): return Game.side_of_crew(s, id) == "mision")
		if s.manda != "": fila.erase(s.manda)
		if s.manda != "": fila.insert(mini(2, fila.size()), s.manda)
		var puestos: Array = s.puestos[s.modo] if s.puestos.has(s.modo) else []
		var i: int = fila.find(str(u.id))
		return [puestos[maxi(0, i) % puestos.size()]] if not puestos.is_empty() else [[u.x, u.y]]
	var desvio = _por_abajo(s, u)
	if desvio != null: return [desvio]
	if s.modo == "timon": return _al_lado_de(s, int(s.timon[0]), int(s.timon[1]))
	# la bóveda: primero lo que falte, esté en el piso o en el bolsillo de alguien del otro lado
	var out := []
	for k in s.llaves:
		var o = Game.unit_by_id(s, k.por) if k.por != "" else null
		if o == null: out.append([int(k.x), int(k.y)])
		elif not Game.friendly(o, u): out.append_array(_al_lado_de(s, o.x, o.y))
	if out.is_empty():
		for p in s.boveda.puerta: out.append([int(p[0]) + 1, int(p[1])])
	return out


# Los que atacan se reparten entre los dos pasillos. Quien los encabeza elige uno al empezar (s.via) y por
# ahí van también los dos primeros de la fila; los demás, uno y uno. Devuelve la casilla de abajo por
# la que tiene que pasar u antes de buscar lo suyo; null si va por el centro o si ya pasó.
static func _por_abajo(s: Dictionary, u: Dictionary) -> Variant:
	var fila: Array = s.frente.filter(func(id): return Game.side_of_crew(s, id) == "planeta" and id != s.contra)
	var i: int = fila.find(str(u.id))
	var abajo: bool = s.via == "abajo"
	if str(u.id) != s.contra and i == SENUELO: abajo = not abajo
	if not abajo: return null
	var p: Array = s.desvio[s.modo]
	var falta: int = absi(u.x - int(p[0])) + absi(u.y - int(p[1]))
	if falta <= 2 or (s.modo == "timon" and u.x > int(p[0]) - 4) or (s.modo == "boveda" and u.x < int(p[0]) + 4): return null
	return p


static func _al_lado_de(s: Dictionary, x: int, y: int) -> Array:
	var out := []
	for j in range(4):
		if Game.walkable(s, x + Game.DIR_X[j], y + Game.DIR_Y[j]): out.append([x + Game.DIR_X[j], y + Game.DIR_Y[j]])
	return out


# La parada que más lo acerca. Quien los encabeza no se adelanta a los suyos mientras quede quien lo
# pare, y de dos casillas iguales prefiere la que menos gente del otro lado tenga a mano.
static func _mejor_parada(s: Dictionary, u: Dictionary, stops: Array, field: Dictionary, ataca: bool, jefe: bool) -> Variant:
	var piso := 0
	if ataca and jefe:
		var suyos: Array = s.units.filter(func(o): return Game.on_map(o) and not is_same(o, u) and Game.friendly(o, u))
		if suyos.size() > 1:
			var ds := suyos.map(func(o): return int(field.get(Game.key(o.x, o.y), 99)))
			ds.sort()
			piso = maxi(0, int(ds[mini(1, ds.size() - 1)]))
		if s.units.filter(func(o): return Game.on_map(o) and Game.side_of_crew(s, str(o.id)) == "mision").size() <= 1: piso = 0
	var mejor = null
	var mv := 0.0
	var temor: float = TEMOR if s.units.any(func(o): return Game.on_map(o) and not is_same(o, u) and Game.friendly(o, u)) else 0.3
	for n in stops:
		var d: int = field.get(Game.key(n.x, n.y), 99)
		var v: float = -float(d) - (float(piso - d) * 1.5 if d < piso else 0.0) - n.cost * 0.01
		if jefe: v -= temor * _peligro(s, u, n.x, n.y)
		if mejor == null or v > mv:
			mejor = n
			mv = v
	return mejor


# La médica: a quién llega a curar de los suyos, si está a menos de dos tercios. Primero el peor.
static func _a_quien_curar(s: Dictionary, u: Dictionary, stops: Array) -> Variant:
	if Game.heal_of(u) <= 0: return null
	var mejor = null
	for p in stops:
		for j in range(4):
			var o = Game.unit_at(s, p.x + Game.DIR_X[j], p.y + Game.DIR_Y[j])
			if o == null or is_same(o, u) or not Game.friendly(o, u) or o.hp * 3 > o.maxhp * 2: continue
			var v: float = float(o.hp) / o.maxhp + p.cost * 0.02 - (0.3 if str(o.id) in [s.contra, s.manda] else 0.0)
			if mejor == null or v < mejor.v: mejor = {"v": v, "p": p, "t": o}
	return mejor


# La operadora: una burbuja para quien los encabeza o, si no, para el más golpeado que tenga pelea cerca.
static func _a_quien_cubrir(s: Dictionary, u: Dictionary) -> Variant:
	var llega: int = Game.apoyo_of(u)
	if llega <= 0 or Game.uses_left(u, "burb") <= 0: return null
	var mejor = null
	var mv := 99.0
	for o in s.units:
		if not Game.on_map(o) or not Game.friendly(o, u) or int(o.get("burbuja", 0)) > 0 or absi(o.x - u.x) + absi(o.y - u.y) > llega: continue
		var cerca: bool = s.units.any(func(e): return Game.on_map(e) and not Game.friendly(e, u) and absi(e.x - o.x) + absi(e.y - o.y) <= 3)
		if not cerca: continue
		var v: float = float(o.hp) / o.maxhp - (0.5 if str(o.id) in [s.contra, s.manda] else 0.0)
		if v < 0.7 and v < mv:
			mejor = o
			mv = v
	return mejor
