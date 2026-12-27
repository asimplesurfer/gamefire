extends SceneTree
# Juega el capítulo 1 muchas veces con un jugador automático sencillo, para medir la
# dificultad con y sin la palanca. Es tools/simulate.mjs pasado a GDScript: con las mismas
# partidas imprime la misma tabla (GDScript es bastante más lento que Node: van 20 partidas
# por estrategia si no se pide otra cosa).
#
#   godot --headless --path godot --script res://tests/simulate.gd -- [partidas]
#
# tests/paridad.gd usa play() de acá para comparar las reglas con las de la web:
#   const Sim = preload("res://tests/simulate.gd")

const Data = preload("res://src/data/data.gd")
const Game = preload("res://src/core/game.gd")
const AI = preload("res://src/core/ai.gd")

const STRATEGIES := {
	"palanca, abre las tres puertas": {"lever": true},
	"palanca, directo a la puerta del fondo": {"lever": true, "rush": true},
	"huye, abre las tres puertas": {"lever": false},
	"huye, directo a la puerta del fondo": {"lever": false, "rush": true},
}


# Casillas de un tipo a las que la unidad puede arrimarse: [x, y, desdeX, desdeY].
static func _stands_for(s: Dictionary, u: Dictionary, ch: String) -> Array:
	var field := Game.distance_field(s, [[u.x, u.y]])
	var out := []
	for y in range(s.h - s.fallen):
		for x in range(s.w):
			if s.tiles[y][x] != ch: continue
			var stand := []
			for j in range(4):
				var p := [x + Game.DIR_X[j], y + Game.DIR_Y[j]]
				if field.has(Game.key(p[0], p[1])): stand.append(p)
			Game.stable_sort(stand, func(a, b): return field[Game.key(a[0], a[1])] - field[Game.key(b[0], b[1])])
			if not stand.is_empty(): out.append([x, y, stand[0][0], stand[0][1]])
	return out


static func _apply(s: Dictionary, u: Dictionary, p: Dictionary) -> Array:
	Game.move_unit(s, u, p.x, p.y)
	if p.action == null: return Game.act_wait(s, u)
	if p.action.type == "attack": return Game.act_attack(s, u, Game.unit_by_id(s, p.action.target))
	if p.action.type == "escape": return Game.act_escape(s, u)
	return Game.act_wait(s, u)


static func _stops_of(s: Dictionary, u: Dictionary) -> Array:
	var occ := Game.occupancy(s)
	var reach := Game.reachable(s, u, occ)
	var out := []
	for n in reach.values():
		if Game.can_stop(occ, u, n.x, n.y): out.append(n)
	return out


static func _nearest(s: Dictionary, stops: Array, field: Dictionary):
	var firmes := []
	for p in stops:
		if not Game.doomed(s, p.y): firmes.append(p)
	Game.stable_sort(firmes, func(a, b):
		var da: int = field.get(Game.key(a.x, a.y), 99)
		var db: int = field.get(Game.key(b.x, b.y), 99)
		return da - db if da != db else a.cost - b.cost)
	return firmes[0] if not firmes.is_empty() else null


static func _bot_lena(s: Dictionary, u: Dictionary, st: Dictionary) -> Array:
	var lever = null
	if st.get("lever", false) and not s.leverPulled:
		var stands := _stands_for(s, u, "L")
		if not stands.is_empty(): lever = stands[0]
	var want: bool = lever != null
	var high := Game.exit_tiles(s, "e")
	var goals: Array
	if want: goals = [[lever[2], lever[3]]]
	elif not high.is_empty(): goals = high
	else: goals = Game.exit_tiles(s, "E")
	var field := Game.distance_field(s, goals)
	var n = _nearest(s, _stops_of(s, u), field)
	if n != null: Game.move_unit(s, u, n.x, n.y)
	var c := Game.commands_at(s, u)
	var lever_at = st.get("leverAt")
	if want and c.lever and s.turn >= (lever_at if lever_at else 0): return Game.act_lever(s, u)
	if not want and c.escape: return Game.act_escape(s, u)
	return Game.act_wait(s, u)


# mem guarda, por partida, la puerta más cercana a la salida
static func _bot_urraca(s: Dictionary, u: Dictionary, st: Dictionary, mem: Dictionary) -> Array:
	# de la más cercana al fondo a la más lejana; con rush, solo la que da detrás de la Guardia
	var closed := Game.stable_sort(_stands_for(s, u, "D"), func(a, b): return b[1] - a[1])
	if not mem.has("far_door"):
		mem["far_door"] = "%d,%d" % [closed[-1][0], closed[-1][1]] if not closed.is_empty() else ""
	var doors := closed
	if st.get("rush", false):
		doors = []
		for d in closed:
			if "%d,%d" % [d[0], d[1]] == mem.far_door: doors.append(d)
	if doors.is_empty():
		u.ai = "milicia"
		var p := AI.plan_ally(s, u)
		u.ai = null
		return _apply(s, u, p)
	var dx: int = doors[0][0]
	var dy: int = doors[0][1]
	var n = _nearest(s, _stops_of(s, u), Game.distance_field(s, [[doors[0][2], doors[0][3]]]))
	if n != null: Game.move_unit(s, u, n.x, n.y)
	for o in Game.commands_at(s, u).open:
		if o[0] == dx and o[1] == dy: return Game.act_open(s, u, dx, dy)
	return Game.act_wait(s, u)


static func _bot_cayo(s: Dictionary, u: Dictionary) -> Array:
	var stops := _stops_of(s, u)
	var threat := AI.build_threat(s)
	var exit_field := Game.distance_field(s, Game.exit_tiles(s, "E"))
	var left := Game.turns_left(s)
	var d0 = exit_field.get(Game.key(u.x, u.y))
	var hurry: bool = d0 != null and ceil(float(d0) / float(u.mov)) >= left - 1
	var exit = null
	for p in stops:
		if Game.is_exit(s, p.x, p.y):
			exit = p
			break
	if exit != null and (s.escapedNpc >= s.npcNeeded - 2 or hurry or left <= 3):
		Game.move_unit(s, u, exit.x, exit.y)
		return Game.act_escape(s, u)
	var best = null
	for p in stops:
		if Game.doomed(s, p.y): continue
		var inc := AI.threat_at(s, threat, u, p.x, p.y)
		var d: int = exit_field.get(Game.key(p.x, p.y), 60)
		var base: float = -d - inc * 1.5 - (200 if inc >= u.hp * 0.7 else 0) - p.cost * 0.01
		if best == null or base > best.sc: best = {"sc": base, "p": p, "t": null}
		for t in Game.targets_from(s, u, p.x, p.y):
			var f := Game.forecast(s, u, t, p.x, p.y)
			if f.out == null or f.out.dmg <= 0: continue
			var sc: float = base + Game.expected_damage(f.out) * 1.2 + (20 if f.out.dmg * f.out.times >= t.hp else 0) - Game.expected_damage(f.back)
			if sc > best.sc: best = {"sc": sc, "p": p, "t": t}
	if best == null: return Game.act_wait(s, u)
	Game.move_unit(s, u, best.p.x, best.p.y)
	return Game.act_attack(s, u, best.t) if best.t != null else Game.act_wait(s, u)


static func _bot_pia(s: Dictionary, u: Dictionary) -> Array:
	var cayo: Dictionary = Game.unit_by_id(s, "cayo")
	var stops := _stops_of(s, u)
	var threat := AI.build_threat(s)
	var exit = null
	for p in stops:
		if Game.is_exit(s, p.x, p.y):
			exit = p
			break
	var follow := Game.on_map(cayo)
	if exit != null and (not follow or Game.turns_left(s) <= 3):
		Game.move_unit(s, u, exit.x, exit.y)
		return Game.act_escape(s, u)
	var field := Game.distance_field(s, [[cayo.x, cayo.y]] if follow else Game.exit_tiles(s, "E"))
	var best = null
	for p in stops:
		if Game.doomed(s, p.y): continue
		var d: int = field.get(Game.key(p.x, p.y), 60)
		var base: float = -d - AI.threat_at(s, threat, u, p.x, p.y) * 3 - (6 if follow and p.y <= cayo.y else 0)
		if best == null or base > best.sc: best = {"sc": base, "p": p, "t": null}
		for t in Game.commands_at(s, u, p.x, p.y).heal:
			var miss: int = t.maxhp - t.hp
			if miss < 5: continue
			var sc: float = base + mini(10, miss) * (3.0 if t.id == "cayo" else 1.5)
			if sc > best.sc: best = {"sc": sc, "p": p, "t": t}
	if best == null: return Game.act_wait(s, u)
	Game.move_unit(s, u, best.p.x, best.p.y)
	return Game.act_heal(s, u, best.t) if best.t != null else Game.act_wait(s, u)


static func _bot(id: String, s: Dictionary, u: Dictionary, st: Dictionary, mem: Dictionary) -> Array:
	match id:
		"lena": return _bot_lena(s, u, st)
		"urraca": return _bot_urraca(s, u, st, mem)
		"cayo": return _bot_cayo(s, u)
		_: return _bot_pia(s, u)


# Juega una partida entera y devuelve el estado final. trace, si se pasa, se llama con el
# estado al final de cada turno, antes del derrumbe. tiempos, si se pasa, es un diccionario
# donde se anota (en microsegundos) cuánto tardan las fases y los planes de la IA.
@warning_ignore("shadowed_global_identifier")
static func play(seed: int, st: Dictionary, trace = null, tiempos = null) -> Dictionary:
	var s := Game.create_game(Data.chapter("chapter1"), seed)
	var mem := {}
	var medir: bool = tiempos != null
	var t0 := 0
	var guard := 0
	while s.result == null and guard < 60:
		guard += 1
		if medir: t0 = Time.get_ticks_usec()
		for id in ["lena", "urraca", "cayo", "pia"]:
			var u = Game.unit_by_id(s, id)
			if s.result == null and Game.on_map(u) and not u.acted: _bot(id, s, u, st, mem)
		if medir: _anotar(tiempos, "player", Time.get_ticks_usec() - t0)
		for team in ["ally", "enemy"]:
			if s.result != null: break
			if medir: t0 = Time.get_ticks_usec()
			Game.end_phase(s)
			for u in AI.ai_order(s, team):
				if s.result != null: break
				if Game.on_map(u) and not u.acted:
					var t1 := Time.get_ticks_usec() if medir else 0
					var p := AI.plan_ally(s, u) if team == "ally" else AI.plan_enemy(s, u)
					if medir: _anotar(tiempos, "plan_" + team, Time.get_ticks_usec() - t1)
					_apply(s, u, p)
			if medir: _anotar(tiempos, team, Time.get_ticks_usec() - t0)
		if trace != null: trace.call(s)
		if s.result == null: Game.end_phase(s)
	return s


# tiempos[nombre] = { n, total, max }, en microsegundos
static func _anotar(tiempos: Dictionary, nombre: String, us: int) -> void:
	if not tiempos.has(nombre): tiempos[nombre] = {"n": 0, "total": 0, "max": 0}
	var t: Dictionary = tiempos[nombre]
	t.n += 1
	t.total += us
	if us > t.max: t.max = us


static func ascii(s: Dictionary) -> String:
	var occ := Game.occupancy(s)
	var rows := []
	for y in range(s.h - s.fallen):
		var r := "%2d " % y
		for x in range(s.w):
			var u = occ.get(Game.key(x, y))
			r += _glyph(u) if u != null else s.tiles[y][x]
		rows.append(r)
	return "\n".join(rows)


static func _glyph(u: Dictionary) -> String:
	if u.id == "lena": return "@"
	if u.id == "cayo": return "C"
	if u.id == "pia": return "P"
	if u.id == "urraca": return "U"
	if u.cls == "civil": return "c"
	if u.cls == "miliciano": return "m"
	if u.cls == "lancero": return "x" if u.stun else "l"
	return "a"


# Number.prototype.toFixed para números positivos, con uno o dos decimales: redondea el
# valor exacto del float (y la mitad, hacia arriba), para que la tabla salga igual que en Node.
static func to_fixed(x: float, dec: int) -> String:
	var b := PackedByteArray()
	b.resize(8)
	b.encode_double(0, x)
	var bits := b.decode_s64(0) & 0x7FFFFFFFFFFFFFFF
	var e := (bits >> 52) & 0x7FF
	var m := bits & ((1 << 52) - 1)
	if e == 0: e = 1
	else: m |= 1 << 52
	e -= 1075                                  # x = m * 2^e
	var escala := 1
	for i in range(dec): escala *= 10
	var n := 0
	if e >= 0: n = (m << e) * escala
	elif -e <= 62: n = (m * escala + (1 << (-e - 1))) >> -e
	@warning_ignore("integer_division")
	var entero := n / escala
	if dec == 0: return str(entero)
	return "%d.%s" % [entero, str(n % escala).lpad(dec, "0")]


# Una línea de la tabla: n partidas con una estrategia, con las semillas de simulate.mjs.
static func resumen(nombre: String, st: Dictionary, n: int) -> String:
	var win := 0
	var turns := 0
	var npc := 0
	var civ := 0
	var mil := 0
	var why := {}
	for i in range(1, n + 1):
		var s := play(i * 7919, st)
		if s.result == "victory":
			win += 1
			turns += s.turn
		else:
			var motivo: String = s.reason if s.reason else "tiempo"
			why[motivo] = why.get(motivo, 0) + 1
		npc += s.escapedNpc
		for u in s.units:
			if u.cls == "civil" and u.escaped: civ += 1
			if u.cls == "miliciano" and u.escaped: mil += 1
	var fn := float(n)
	return "%s victorias %s%%  turno medio %s  vecinos a salvo %s (civiles %s, milicia %s)  derrotas %s" % [
		nombre.rpad(40), to_fixed(100.0 * win / fn, 0).lpad(3), to_fixed(turns / float(maxi(1, win)), 1),
		to_fixed(npc / fn, 1), to_fixed(civ / fn, 1), to_fixed(mil / fn, 1), JSON.stringify(why, "", false)]


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var n := int(args[0]) if args.size() > 0 and args[0].is_valid_int() and int(args[0]) > 0 else 20
	for nombre in STRATEGIES:
		print(resumen(nombre, STRATEGIES[nombre], n))
	quit(0)
