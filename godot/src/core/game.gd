extends RefCounted
# Reglas del juego, sin nada de pantalla. El estado es un diccionario plano (se puede
# pasar a JSON): se puede guardar, restaurar y simular sin ventana. Cada acción cambia el
# estado y devuelve una lista de eventos que la capa visual anima.
#
# Es src/core/game.js pasado a GDScript función por función: los mismos nombres (en
# snake_case), los mismos argumentos y las mismas claves en el estado, las unidades y los
# eventos. tests/paridad.gd comprueba que las dos versiones juegan igual, tirada a tirada.
#
#   const Game = preload("res://src/core/game.gd")
#   var s := Game.create_game(Data.chapter("chapter1"), 7919)
#
# Lo que cambia respecto de JS:
#   - Un Map con clave key(x, y) es un Dictionary con claves int (guarda el orden en que
#     se insertó, igual que el Map) y un Set es un Dictionary clave -> true.
#   - Las unidades se comparan con is_same(a, b): == entre diccionarios compara el contenido.
#   - Los números del estado son int de verdad. Una partida leída de JSON trae float:
#     pasarla por Data.ints() antes de usarla.
#   - Los argumentos opcionales que en JS salen del estado (occ, max_cost, ax, ay, x, y,
#     team) acá valen null si no se pasan, y entonces se calculan igual que en JS.
#   - Hay tres cosas que no están en JS: stable_sort(), que hace de Array.prototype.sort;
#     DIR_X y DIR_Y, que acompañan a DIRS; y el tercer argumento de distance_field().
#
# Hilos: todo son funciones sin estado propio, así que se pueden llamar desde un hilo de
# trabajo mientras nadie más toque ese estado (tests/paridad.gd juega varias partidas a la
# vez). Ojo en Godot 4.4: leer una lista const (DIRS, por ejemplo) desde dos hilos a la vez
# da valores cambiados o cuelga el juego; en 4.8 ya no pasa. Fuera del hilo principal,
# usar DIR_X y DIR_Y.

const Data = preload("res://src/data/data.gd")
const Rng = preload("res://src/core/rng.gd")

const DIRS := [[0, -1], [1, 0], [0, 1], [-1, 0]]
# Las mismas cuatro direcciones por componentes, que es lo que se usa acá adentro: salen
# más rápido y, a diferencia de una lista const, se pueden leer desde varios hilos a la
# vez también en Godot 4.4 (ver la nota sobre hilos más arriba).
static var DIR_X := PackedInt32Array([0, 1, 0, -1])
static var DIR_Y := PackedInt32Array([-1, 0, 1, 0])


# En JS es (y << 6) | x. Acá se multiplica: GDScript no deja desplazar números negativos,
# y la IA pregunta por casillas de fuera del mapa. El resultado es el mismo.
static func key(x: int, y: int) -> int:
	return (y * 64) | x


static func key_x(k: int) -> int:
	return k & 63


static func key_y(k: int) -> int:
	@warning_ignore("integer_division")
	return (k - (k & 63)) / 64


# Array.prototype.sort de JS: ordena en el lugar con un comparador que devuelve un número
# y es estable (los empates quedan en el orden en que estaban). El sort_custom de Godot no
# lo es, así que todo lo que en JS se ordena pasa por acá. Devuelve la misma lista.
static func stable_sort(a: Array, cmp: Callable) -> Array:
	for i in range(1, a.size()):
		var v = a[i]
		var lo := 0
		var hi := i
		while lo < hi:
			var mid := (lo + hi) >> 1
			if cmp.call(v, a[mid]) < 0: hi = mid
			else: lo = mid + 1
		if lo < i:
			a.remove_at(i)
			a.insert(lo, v)
	return a


# Math.sign, con resultado entero.
static func _sign(v) -> int:
	return 1 if v > 0 else (-1 if v < 0 else 0)


# ---------- creación ----------

@warning_ignore("shadowed_global_identifier")
static func create_game(chapter: Dictionary, seed: int = 1) -> Dictionary:
	var tiles := []
	for r in chapter.rows:
		tiles.append(Array(str(r).split("")))
	var w: int = str(chapter.rows[0]).length()
	var flood := {"turns": 0}
	flood.merge(Data.ints(chapter.flood.duplicate(true)), true)
	flood["duration"] = int(chapter.flood.turns)
	var units := []
	for i in range(chapter.units.size()):
		units.append(_make_unit(chapter.units[i], i))
	var s := {
		"v": 2,
		"chapter": chapter.id,
		"seed": seed, "rng": seed & 0xFFFFFFFF,
		"w": w,
		"h": chapter.rows.size(),
		"tiles": tiles,
		"fallPerTurn": int(chapter.fallPerTurn),
		"fallen": 0,
		"npcNeeded": int(chapter.npcNeeded),
		"turn": 1,
		"phase": "player",
		"leverPulled": false,
		"flood": flood,
		"units": units,
		"escapedNpc": 0,
		"lostNpc": 0,
		"result": null,
		"reason": null,
		"flags": {}
	}
	flood.turns = 0
	while flood.push.size() < w: flood.push.append(0)
	# de entrada, cada bando mira hacia donde está el otro
	for u in units:
		var n := 0
		var sx := 0
		var sy := 0
		for o in units:
			if friendly(o, u): continue
			n += 1
			sx += o.x
			sy += o.y
		if n > 0: face(u, float(sx) / n, float(sy) / n)
	start_phase(s, "player")
	return s


static func _make_unit(def: Dictionary, i: int) -> Dictionary:
	var c: Dictionary = Data.CLASSES[def.cls]
	var id = def.get("id")
	var name = def.get("name")
	var look = def.get("look")
	var ai = def.get("ai")
	var leash = def.get("leash")
	var x := int(def.x)
	var y := int(def.y)
	return {
		"id": id if id else str(def.cls) + str(i),
		"name": name if name else c.name,
		"cls": def.cls, "team": def.team, "look": look if look else def.cls,
		"x": x, "y": y, "home": [x, y],
		"hp": c.hp, "maxhp": c.hp, "str": c.str, "skl": c.skl, "spd": c.spd, "def": c.def, "mov": c.mov,
		"weapon": c.weapon,
		"ai": ai if ai else null, "leash": int(leash) if leash != null else null,
		"dir": [0, 1],                        # hacia dónde mira: [dx, dy]
		"acted": false, "alive": true, "escaped": false,
		"stun": 0, "wet": false, "noShield": false
	}


# ---------- consultas ----------

static func class_of(u: Dictionary) -> Dictionary:
	return Data.CLASSES[u.cls]


static func weapon_of(u: Dictionary):
	return Data.WEAPONS.get(u.weapon) if u.weapon else null


static func on_map(u: Dictionary) -> bool:
	return u.alive and not u.escaped


static func side_of(u: Dictionary) -> String:
	return "guard" if u.team == "enemy" else "folk"


static func friendly(a: Dictionary, b: Dictionary) -> bool:
	return (a.team == "enemy") == (b.team == "enemy")


static func unit_by_id(s: Dictionary, id):
	for u in s.units:
		if u.id == id: return u
	return null


static func in_map(s: Dictionary, x: int, y: int) -> bool:
	return x >= 0 and y >= 0 and x < s.w and y < s.h - s.fallen


static func tile_at(s: Dictionary, x: int, y: int) -> String:
	if x >= 0 and y >= 0 and x < s.w and y < s.h - s.fallen:
		return s.tiles[y][x]
	return " "


static func walkable(s: Dictionary, x: int, y: int) -> bool:
	return Data.WALKABLE.has(tile_at(s, x, y))


# ¿se puede dar el paso de una casilla a la de al lado? No, si hay más de medio piso de desnivel.
static func can_step(s: Dictionary, x0: int, y0: int, x1: int, y1: int) -> bool:
	var t1 := tile_at(s, x1, y1)
	if not Data.WALKABLE.has(t1): return false
	var alt: Dictionary = Data.HEIGHTS
	return absf(alt.get(t1, 0.0) - alt.get(tile_at(s, x0, y0), 0.0)) <= Data.MAX_STEP


static func is_exit(s: Dictionary, x: int, y: int) -> bool:
	return Data.EXITS.has(tile_at(s, x, y))


static func unit_at(s: Dictionary, x: int, y: int):
	for u in s.units:
		if u.x == x and u.y == y and u.alive and not u.escaped: return u
	return null


# Quién hay en cada casilla: clave -> unidad.
static func occupancy(s: Dictionary) -> Dictionary:
	var m := {}
	for u in s.units:
		if u.alive and not u.escaped: m[key(u.x, u.y)] = u
	return m


# filas que se sueltan al final de este turno
static func doomed(s: Dictionary, y: int) -> bool:
	return y >= s.h - s.fallen - s.fallPerTurn


# turnos que quedan (contando este) antes de que caiga la fila y
static func turns_until_fall(s: Dictionary, y: int) -> int:
	return ceili(float(s.h - s.fallen - y) / float(s.fallPerTurn))


static func turns_left(s: Dictionary) -> int:
	return turns_until_fall(s, 0)


static func _in_rect(r: Dictionary, x: int, y: int) -> bool:
	return x >= r.x0 and x <= r.x1 and y >= r.y0 and y <= r.y1


static func water_at(s: Dictionary, x: int, y: int) -> int:
	if s.flood.turns <= 0 or not walkable(s, x, y): return 0
	if _in_rect(s.flood.deep, x, y): return 2
	if _in_rect(s.flood.shallow, x, y): return 1
	return 0


static func move_cost(s: Dictionary, x: int, y: int) -> int:
	return 2 if water_at(s, x, y) == 2 else 1


# ---------- movimiento ----------

# Casillas alcanzables: clave -> { x, y, cost, prev }. Se puede atravesar a los propios,
# no a los contrarios. Sin occ se usa occupancy(s); sin max_cost, u.mov.
static func reachable(s: Dictionary, u: Dictionary, occ = null, max_cost = null) -> Dictionary:
	if occ == null: occ = occupancy(s)
	if max_cost == null: max_cost = u.mov
	# can_step, move_cost y friendly van escritos acá mismo, con el mapa a mano: esta
	# función y las dos que siguen son las que más se llaman
	var tiles: Array = s.tiles
	var w: int = s.w
	var hh: int = s.h - s.fallen
	var walk: Dictionary = Data.WALKABLE
	var alt: Dictionary = Data.HEIGHTS
	var max_step: float = Data.MAX_STEP
	var hondo: Dictionary = s.flood.deep
	var agua: bool = s.flood.turns > 0
	var enemigo: bool = u.team == "enemy"
	var out := {}
	var start := key(u.x, u.y)
	out[start] = {"x": u.x, "y": u.y, "cost": 0, "prev": -1}
	var open := [start]
	while not open.is_empty():
		var bi := 0
		var bc: int = out[open[0]].cost
		for i in range(1, open.size()):
			var ci: int = out[open[i]].cost
			if ci < bc:
				bi = i
				bc = ci
		var k: int = open[bi]
		open.remove_at(bi)
		var n: Dictionary = out[k]
		var nx: int = n.x
		var ny: int = n.y
		var nc: int = n.cost
		var h0: float = alt.get(tile_at(s, nx, ny), 0.0)
		for j in range(4):
			var x := nx + DIR_X[j]
			var y := ny + DIR_Y[j]
			if x < 0 or y < 0 or x >= w or y >= hh: continue
			var ch: String = tiles[y][x]
			if not walk.has(ch) or absf(alt.get(ch, 0.0) - h0) > max_step: continue
			var kk := (y << 6) | x
			var o = occ.get(kk)
			if o != null and not is_same(o, u) and (o.team == "enemy") != enemigo: continue
			var c := nc + (2 if agua and x >= hondo.x0 and x <= hondo.x1 and y >= hondo.y0 and y <= hondo.y1 else 1)
			if c > max_cost: continue
			var old = out.get(kk)
			if old == null or c < old.cost:
				out[kk] = {"x": x, "y": y, "cost": c, "prev": k}
				if not open.has(kk): open.append(kk)
	return out


static func can_stop(occ: Dictionary, u: Dictionary, x: int, y: int) -> bool:
	var o = occ.get(key(x, y))
	return o == null or is_same(o, u)


static func path_to(reach: Dictionary, x: int, y: int) -> Array:
	var path := []
	var k := key(x, y)
	while k != -1 and reach.has(k):
		var n: Dictionary = reach[k]
		path.append([n.x, n.y])
		k = n.prev
	path.reverse()
	return path


# Distancia a pie desde un conjunto de casillas, ignorando unidades. Para la IA.
# only no está en JS: es un conjunto de claves (clave -> lo que sea). Si se pasa, deja de
# buscar en cuanto tiene la distancia de todas ellas; para esas claves el resultado es el
# mismo, y las demás pueden faltar.
static func distance_field(s: Dictionary, goals: Array, only = null) -> Dictionary:
	var tiles: Array = s.tiles
	var w: int = s.w
	var hh: int = s.h - s.fallen
	var walk: Dictionary = Data.WALKABLE
	var alt: Dictionary = Data.HEIGHTS
	var max_step: float = Data.MAX_STEP
	var faltan: int = only.size() if only != null else -1
	var out := {}
	var q := PackedInt32Array()               # la cola, por claves
	for g in goals:
		var gx: int = g[0]
		var gy: int = g[1]
		if gx < 0 or gy < 0 or gx >= w or gy >= hh: continue
		var k := (gy << 6) | gx
		if faltan > 0 and not out.has(k) and only.has(k): faltan -= 1
		out[k] = 0
		q.append(k)
	var i := 0
	while i < q.size() and faltan != 0:
		var k := q[i]
		i += 1
		var cx := k & 63
		var cy := k >> 6
		var d: int = out[k] + 1
		var h0: float = alt.get(tiles[cy][cx], 0.0)
		for j in range(4):
			var x := cx + DIR_X[j]
			var y := cy + DIR_Y[j]
			if x < 0 or y < 0 or x >= w or y >= hh: continue
			var kk := (y << 6) | x
			if out.has(kk): continue
			var ch: String = tiles[y][x]
			if not walk.has(ch) or absf(alt.get(ch, 0.0) - h0) > max_step: continue
			out[kk] = d
			q.append(kk)
			if faltan > 0 and only.has(kk): faltan -= 1
	return out


static func exit_tiles(s: Dictionary, ch: String) -> Array:
	var out := []
	for y in range(s.h - s.fallen):
		var row: Array = s.tiles[y]
		for x in range(s.w):
			if row[x] == ch: out.append([x, y])
	return out


# ---------- combate ----------

static func line_of_sight(s: Dictionary, x0: int, y0: int, x1: int, y1: int) -> bool:
	var dx := x1 - x0
	var dy := y1 - y0
	var m := maxi(absi(dx), absi(dy))
	var n := m * 2
	var tiles: Array = s.tiles
	var w: int = s.w
	var hh: int = s.h - s.fallen
	var opaco: Dictionary = Data.OPAQUE
	# En JS es Math.round(x0 + (dx * i) / n), que redondea la mitad hacia arriba. Acá va
	# con enteros: floor((dx * i + m) / n) da siempre lo mismo (n es par y m su mitad). Se
	# suma n veces n antes de dividir y se resta n después para no dividir un negativo, que
	# en GDScript trunca hacia el cero.
	var base := m + n * n
	for i in range(1, n):
		@warning_ignore("integer_division")
		var x := x0 + (dx * i + base) / n - n
		@warning_ignore("integer_division")
		var y := y0 + (dy * i + base) / n - n
		if (x == x0 and y == y0) or (x == x1 and y == y1): continue
		# fuera del mapa cuenta como opaco
		if x < 0 or y < 0 or x >= w or y >= hh or opaco.has(tiles[y][x]): return false
	return true


static func can_hit(s: Dictionary, u: Dictionary, ax: int, ay: int, tx: int, ty: int) -> bool:
	var w = weapon_of(u)
	if w == null: return false
	var d := absi(ax - tx) + absi(ay - ty)
	if d < w.min or d > w.max: return false
	return d == 1 or line_of_sight(s, ax, ay, tx, ty)


static func targets_from(s: Dictionary, u: Dictionary, x: int, y: int) -> Array:
	var out := []
	var w = weapon_of(u)
	if w == null: return out
	var wmin: int = w.min
	var wmax: int = w.max
	var enemigo: bool = u.team == "enemy"
	for t in s.units:
		# en el mapa, del otro bando y a tiro (lo mismo que can_hit)
		if not t.alive or t.escaped or (t.team == "enemy") == enemigo: continue
		var d := absi(x - t.x) + absi(y - t.y)
		if d < wmin or d > wmax: continue
		if d == 1 or line_of_sight(s, x, y, t.x, t.y): out.append(t)
	return out


# Muro de escudos: +2 Def por lancero adyacente (máx. +4) contra ataques de frente
# (desde el sur). Por el costado o por la espalda vale la mitad.
static func wall_bonus(s: Dictionary, d: Dictionary, from_y = null) -> int:
	if not class_of(d).get("wall", false) or d.noShield or d.stun > 0: return 0
	var n := 0
	for j in range(4):
		var o = unit_at(s, d.x + DIR_X[j], d.y + DIR_Y[j])
		if o != null and o.team == d.team and class_of(o).get("wall", false) and not o.noShield and o.stun == 0: n += 1
	n = mini(n, 2)
	return n if from_y != null and from_y <= d.y else n * 2


static func defense_of(s: Dictionary, d: Dictionary, from_y = null) -> int:
	return d.def - (2 if d.noShield else 0) + wall_bonus(s, d, from_y)


static func _strike(s: Dictionary, a: Dictionary, d: Dictionary, ax: int, ay: int, dx: int, dy: int):
	var w = weapon_of(a)
	if w == null: return null
	var dist := absi(ax - dx) + absi(ay - dy)
	if dist < w.min or dist > w.max: return null
	if dist > 1 and not line_of_sight(s, ax, ay, dx, dy): return null
	var tri: int = Data.triangle(w, weapon_of(d))
	var dmg: int = maxi(0, a.str + w.mt + tri - defense_of(s, d, ay))
	var hit: int = w.hit + a.skl * 2 + tri * 15 - (0 if d.stun > 0 else d.spd * 2) - (25 if a.wet and w.type == "arco" else 0)
	hit = maxi(0, mini(100, hit))
	return {"dmg": dmg, "hit": hit, "times": 2 if a.spd - d.spd >= 4 else 1, "tri": tri}


# Pronóstico de a atacando a d desde (ax, ay); sin ax y ay, desde donde está. back es la
# respuesta de d, o null.
static func forecast(s: Dictionary, a: Dictionary, d: Dictionary, ax = null, ay = null) -> Dictionary:
	if ax == null: ax = a.x
	if ay == null: ay = a.y
	var out = _strike(s, a, d, ax, ay, d.x, d.y)
	var back = null if d.stun > 0 else _strike(s, d, a, d.x, d.y, ax, ay)
	return {"out": out, "back": back}


static func expected_damage(st) -> float:
	return float(st.dmg * st.hit * st.times) / 100.0 if st != null else 0.0


# ---------- acciones ----------

# Lo que puede hacer u parada en (x, y); sin x e y, donde está.
static func commands_at(s: Dictionary, u: Dictionary, x = null, y = null) -> Dictionary:
	if x == null: x = u.x
	if y == null: y = u.y
	var c := {"attack": [], "heal": [], "open": [], "lever": false, "escape": false}
	var cls := class_of(u)
	c.attack = targets_from(s, u, x, y)
	for j in range(4):
		var tx: int = x + DIR_X[j]
		var ty: int = y + DIR_Y[j]
		var t := tile_at(s, tx, ty)
		if cls.get("opens", false) and t == "D": c.open.append([tx, ty])
		if cls.get("lever", false) and t == "L" and not s.leverPulled: c.lever = true
		if cls.get("heal", 0):
			var o = unit_at(s, tx, ty)
			if o != null and not is_same(o, u) and friendly(o, u) and o.hp < o.maxhp: c.heal.append(o)
	c.escape = is_exit(s, x, y)
	return c


# Deja a la unidad mirando hacia una casilla (por el eje en que queda más lejos).
static func face(u: Dictionary, x, y) -> void:
	var dx = x - u.x
	var dy = y - u.y
	if dx != 0 or dy != 0:
		u.dir = [_sign(dx), 0] if abs(dx) > abs(dy) else [0, _sign(dy)]


# Mueve la unidad. Queda mirando hacia donde dio el último paso (con el camino, si se sabe).
static func move_unit(_s: Dictionary, u: Dictionary, x: int, y: int, path = null) -> void:
	var n: int = path.size() if path else 0
	if n > 1: u.dir = [path[n - 1][0] - path[n - 2][0], path[n - 1][1] - path[n - 2][1]]
	else: face(u, x, y)
	u.x = x
	u.y = y


static func act_wait(_s: Dictionary, u: Dictionary) -> Array:
	u.acted = true
	return []


static func act_attack(s: Dictionary, a: Dictionary, d: Dictionary) -> Array:
	var ev := []
	var f := forecast(s, a, d)
	face(a, d.x, d.y)
	if f.back != null: face(d, a.x, a.y)      # quien contesta se da vuelta
	var order := []
	if f.out != null: order.append([a, d, f.out])
	if f.back != null: order.append([d, a, f.back])
	if f.out != null and f.out.times == 2: order.append([a, d, f.out])
	if f.back != null and f.back.times == 2: order.append([d, a, f.back])
	for o in order:
		var x: Dictionary = o[0]
		var y: Dictionary = o[1]
		var st: Dictionary = o[2]
		if not x.alive or not y.alive: break
		var hit: bool = Rng.next_random(s) * 100 < st.hit
		var dmg: int = st.dmg if hit else 0
		y.hp = maxi(0, y.hp - dmg)
		ev.append({"t": "strike", "from": x.id, "to": y.id, "hit": hit, "dmg": dmg, "hp": y.hp})
		if y.hp == 0: _kill(s, y, ev, "combat")
	a.acted = true
	return ev


static func act_heal(_s: Dictionary, u: Dictionary, target: Dictionary) -> Array:
	var amount: int = mini(class_of(u).get("heal", 0), target.maxhp - target.hp)
	face(u, target.x, target.y)
	target.hp += amount
	u.acted = true
	return [{"t": "heal", "from": u.id, "to": target.id, "amount": amount, "hp": target.hp}]


# Las casillas de una puerta: la que se toca y las cerradas pegadas a ella, que son hojas
# de la misma puerta.
static func door_tiles(s: Dictionary, x: int, y: int) -> Array:
	var out := [[x, y]]
	var i := 0
	while i < out.size():
		for d in DIRS:
			var tx: int = out[i][0] + d[0]
			var ty: int = out[i][1] + d[1]
			if tile_at(s, tx, ty) == "D" and not out.has([tx, ty]):
				out.append([tx, ty])
		i += 1
	return out


# Abre una puerta entera: todas sus casillas de una vez.
static func act_open(s: Dictionary, u: Dictionary, x: int, y: int) -> Array:
	var ev := []
	for p in door_tiles(s, x, y):
		s.tiles[p[1]][p[0]] = "d"
		ev.append({"t": "open", "x": p[0], "y": p[1], "by": u.id})
	face(u, x, y)
	u.acted = true
	return ev


static func act_escape(s: Dictionary, u: Dictionary) -> Array:
	u.escaped = true
	u.acted = true
	if u.team == "ally": s.escapedNpc += 1
	if u.id == "lena" and not s.leverPulled: s.flags["lenaFled"] = true
	var ev := [{"t": "escape", "id": u.id}]
	_check_result(s, ev)
	return ev


# Lena vuelca el acueducto sobre la avenida.
static func act_lever(s: Dictionary, u: Dictionary) -> Array:
	var ev := [{"t": "lever", "by": u.id}]
	var f: Dictionary = s.flood
	s.leverPulled = true
	s.flags["lenaHelped"] = true
	f.turns = f.duration
	ev.append({"t": "flood"})
	# de sur a norte, para que los de adelante dejen sitio a los de atrás
	var hit := []
	for o in s.units:
		if on_map(o) and _in_rect(f.deep, o.x, o.y): hit.append(o)
	stable_sort(hit, func(a, b): return b.y - a.y)
	for o in hit:
		var want: int = f.push[o.x] if o.x >= 0 and o.x < f.push.size() else 0
		var y: int = o.y
		var moved := 0
		while moved < want and can_step(s, o.x, y, o.x, y + 1) and unit_at(s, o.x, y + 1) == null:
			y += 1
			moved += 1
		var w = weapon_of(o)
		if w != null and w.type == "arco": o.wet = true
		var swept := moved >= 2
		if swept:
			o.stun = f.stun
			o.acted = true
			if class_of(o).get("wall", false): o.noShield = true
			if o.team == "enemy":
				o.ai = "regroup"
				o.leash = null
			o.hp = maxi(1, o.hp - f.damage)
		if moved > 0:
			ev.append({"t": "push", "id": o.id, "from": [o.x, o.y], "to": [o.x, y], "swept": swept, "hp": o.hp})
			o.y = y
	u.acted = true
	return ev


static func _kill(s: Dictionary, u: Dictionary, ev: Array, cause: String) -> void:
	u.alive = false
	u.hp = 0
	if u.team == "ally": s.lostNpc += 1
	ev.append({"t": "die", "id": u.id, "cause": cause})
	_check_result(s, ev)


static func _check_result(s: Dictionary, ev: Array) -> void:
	if s.result != null: return
	var cayo = unit_by_id(s, "cayo")
	var lena = unit_by_id(s, "lena")
	var still_possible := 0                   # vivos en el mapa + ya escapados
	for u in s.units:
		if u.team == "ally" and u.alive: still_possible += 1
	var result = null
	var reason = null
	if cayo != null and not cayo.alive:
		result = "defeat"
		reason = "cayo"
	elif lena != null and not lena.alive:
		result = "defeat"
		reason = "lena"
	elif still_possible < s.npcNeeded:
		result = "defeat"
		reason = "npc"
	elif (cayo == null or cayo.escaped) and (lena == null or lena.escaped) and s.escapedNpc >= s.npcNeeded:
		result = "victory"
	if result != null:
		s.result = result
		s.reason = reason
		ev.append({"t": "result", "result": result, "reason": reason})


# ---------- fases ----------

static func start_phase(s: Dictionary, team: String) -> void:
	s.phase = team
	for u in s.units:
		if u.team == team and on_map(u): u.acted = u.stun > 0


# Las unidades de un bando que todavía no actuaron; sin team, el de la fase actual.
static func pending_units(s: Dictionary, team = null) -> Array:
	if team == null: team = s.phase
	var out := []
	for u in s.units:
		if u.team == team and on_map(u) and not u.acted: out.append(u)
	return out


# Cierra la fase actual. Tras la fase enemiga cae el suelo y empieza el turno siguiente.
static func end_phase(s: Dictionary) -> Array:
	var ev := []
	if s.result != null: return ev
	for u in s.units:
		if u.team == s.phase and u.stun > 0: u.stun -= 1
	# el orden de las fases: player, ally, enemy
	if s.phase != "enemy":
		start_phase(s, "ally" if s.phase == "player" else ("enemy" if s.phase == "ally" else "player"))
		ev.append({"t": "phase", "team": s.phase})
		return ev
	# derrumbe
	var rows := []
	var n := 0
	while n < s.fallPerTurn and s.fallen < s.h:
		rows.append(s.h - s.fallen - 1)
		s.fallen += 1
		n += 1
	var victims := []
	var ids := []
	for u in s.units:
		if on_map(u) and rows.has(u.y):
			victims.append(u)
			ids.append(u.id)
	ev.append({"t": "collapse", "rows": rows, "victims": ids})
	for u in victims: _kill(s, u, ev, "fall")
	if s.flood.turns > 0:
		s.flood.turns -= 1
		if s.flood.turns == 0: ev.append({"t": "drain"})
	if s.result != null: return ev
	s.turn += 1
	ev.append({"t": "turn", "n": s.turn})
	start_phase(s, "player")
	ev.append({"t": "phase", "team": "player"})
	return ev
