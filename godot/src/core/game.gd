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
#   - Las reglas de la campaña de la nave (un capítulo con kind: "brecha") están solo acá:
#     aberturas que se sellan, enjambre que entra por ellas, la racha, la lanza que
#     atraviesa y la retirada. Todo eso cuelga de claves del estado que el capítulo 1 no
#     tiene (kind, alturas, breaches, spawn, gust), así que con él no cambia nada.
#
# Hilos: todo son funciones sin estado propio, así que se pueden llamar desde un hilo de
# trabajo mientras nadie más toque ese estado (tests/paridad.gd juega varias partidas a la
# vez). Ojo en Godot 4.4: leer una lista const (DIRS, por ejemplo) desde dos hilos a la vez
# da valores cambiados o cuelga el juego; en 4.8 ya no pasa. Fuera del hilo principal,
# usar DIR_X y DIR_Y.

const Data = preload("res://src/data/data.gd")
const Rng = preload("res://src/core/rng.gd")
const Cruz = preload("res://src/core/cruz.gd")

const DIRS := [[0, -1], [1, 0], [0, 1], [-1, 0]]
# Las mismas cuatro direcciones por componentes, que es lo que se usa acá adentro: salen
# más rápido y, a diferencia de una lista const, se pueden leer desde varios hilos a la
# vez también en Godot 4.4 (ver la nota sobre hilos más arriba).
static var DIR_X := PackedInt32Array([0, 1, 0, -1])
static var DIR_Y := PackedInt32Array([-1, 0, 1, 0])

# Un capítulo sin acueducto: el agua que nunca corre.
const SIN_AGUA := {"turns": 0, "damage": 0, "stun": 0, "deep": {"x0": -1, "y0": -1, "x1": -1, "y1": -1}, "shallow": {"x0": -1, "y0": -1, "x1": -1, "y1": -1}, "push": []}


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

# legado: lo que dejó el capítulo anterior de la campaña (ver legado()): quién cayó, con
# qué nivel y habilidades sigue cada uno, y si se perdió alguna sala. Sin legado, el
# capítulo arranca con su gente tal como viene en los datos.
@warning_ignore("shadowed_global_identifier")
static func create_game(chapter: Dictionary, seed: int = 1, legado = null) -> Dictionary:
	var tiles := []
	for r in chapter.rows:
		tiles.append(Array(str(r).split("")))
	var w: int = str(chapter.rows[0]).length()
	var flood := {"turns": 0}
	var agua: Dictionary = chapter.get("flood", SIN_AGUA)
	flood.merge(Data.ints(agua.duplicate(true)), true)
	flood["duration"] = int(agua.turns)
	var units := []
	var defs: Array = chapter.units
	if legado != null and legado.get("perdida", false) and chapter.has("extra"):
		defs = defs + chapter.extra               # lo que quedó en la sala perdida llega antes
	var caidos := {}
	if legado != null:
		for c in legado.get("caidos", []): caidos[c.id] = true
		if not chapter.get("prisoners", false):
			for c in legado.get("presos", []): caidos[c.id] = true      # encerrado: tampoco está
	for i in range(defs.size()):
		var def: Dictionary = defs[i]
		if def.team == "player" and caidos.has(def.get("id")): continue
		# quien dormía (despierto) solo está si ya despertó; sin partida anterior, a quien
		# despierta el protocolo
		if def.get("despierto", false):
			if legado == null:
				if not def.get("protocolo", false): continue
			elif not legado.get("tripulacion", {}).has(def.get("id")) and not (chapter.get("prisoners", false) and legado.get("presos", []).any(func(p): return p.id == def.get("id"))): continue
		var u := _make_unit(def, i)
		if legado != null and def.team == "player": _heredar(u, legado.get("tripulacion", {}).get(u.id))
		units.append(u)
	var s := {
		"v": 2,
		"chapter": chapter.id,
		"seed": seed, "rng": seed & 0xFFFFFFFF,
		"w": w,
		"h": chapter.rows.size(),
		"tiles": tiles,
		"fallPerTurn": int(chapter.get("fallPerTurn", 0)),
		"fallen": 0,
		"npcNeeded": int(chapter.get("npcNeeded", 0)),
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
	if legado != null:
		s["legado"] = {"perdida": legado.get("perdida", false), "prestigio": int(legado.get("prestigio", 0)),
			"caidos": legado.get("caidos", []).duplicate(true), "tripulacion": legado.get("tripulacion", {}).duplicate(true),
			"salas": legado.get("salas", []).duplicate(), "lealtad": legado.get("lealtad", {}).duplicate(), "de": legado.get("de", "")}
		if legado.has("porques"): s.legado["porques"] = legado.porques.duplicate(true)
		if legado.has("leal"): s.legado["leal"] = legado.leal
		else: _rehacer_lealtad(s.legado)
		for k in LEGADO_QUE_SIGUE:
			if legado.has(k): s.legado[k] = _copia(legado[k])
	if chapter.has("stand"): s["stand"] = Data.ints(chapter.stand.duplicate(true))
	if chapter.has("kind"): s["cuentas"] = {}
	if chapter.get("kind", "") == "brecha": _crear_brecha(s, chapter)
	elif chapter.get("kind", "") == "deshielo": _crear_deshielo(s, chapter)
	elif chapter.get("kind", "") == "descanso": _crear_descanso(s, chapter, legado)
	elif chapter.get("kind", "") == "cosecha": _crear_cosecha(s, chapter)
	elif chapter.get("kind", "") == "tunel": _crear_tunel(s, chapter)
	elif chapter.get("kind", "") == "casco": _crear_casco(s, chapter)
	elif chapter.get("kind", "") == "helada": _crear_helada(s, chapter)
	elif chapter.get("kind", "") == "sacudida": _crear_sacudida(s, chapter)
	elif chapter.get("kind", "") == "motin": _crear_motin(s, chapter)
	_autorizar_adrenalina(s, chapter)
	_abrir_despensa(s, chapter, legado)
	if legado != null and legado.get("suministros") is Dictionary: _repartir_suministros(s, legado.suministros)
	if s.has("stand"):                            # si entra a mitad del capítulo, trae las mismas dosis que el resto
		for u in s.units:
			if u.team == "player": s.stand["adre"] = maxi(int(s.stand.get("adre", 0)), int(u.get("adre", 0)))
	start_phase(s, "player")
	return s


# Lo que un tripulante trae del capítulo anterior: su oficio, su nivel, sus números y lo que
# aprendió. Entra con la vida llena.
static func _heredar(u: Dictionary, e) -> void:
	if not (e is Dictionary): return
	for k in ["cls", "weapon", "lvl", "xp", "picks", "pend", "maxhp", "str", "skl", "spd", "def", "mov"]:
		if e.has(k): u[k] = e[k]
	if e.has("dejo"): u["dejo"] = e.dejo.duplicate()
	if e.has("skills"):
		u["skills"] = e.skills.duplicate()
		_sin_viejas(u.skills)
		_lo_que_sabe(u)
	if e.get("debil", false): u["debil"] = true
	u.hp = u.maxhp


# Quien despierta en una partida con un elenco guardado ya había aprendido cosas: legado.fichas
# las guarda mientras duerme (ver elenco.gd). Si esta vez despierta para otro puesto (Amparo, según
# haya médica o no), conserva sus números y lo que aprendió, como cualquier relevo.
static func _recordar_ficha(s: Dictionary, u: Dictionary) -> void:
	var puesto: String = u.cls
	var arma = u.weapon
	_heredar(u, s.get("legado", {}).get("fichas", {}).get(u.id))
	if u.cls == puesto: return
	if u.has("skills"): u.dejo = discarded(u)
	u.cls = puesto
	u.weapon = arma


# Lo propio de un capítulo de aberturas (la sala de popa): ver la sección «la nave».
static func _crear_brecha(s: Dictionary, chapter: Dictionary) -> void:
	s["kind"] = "brecha"
	s["alturas"] = true                       # cuerpo a cuerpo no se pega de un piso a otro
	var lista := []
	for i in range(chapter.breaches.size()):
		var b: Dictionary = chapter.breaches[i]
		lista.append({"id": i, "x": int(b.x), "y": int(b.y), "need": int(b.get("need", 1)), "done": 0, "open": true, "shut": "b"})
	s["breaches"] = lista
	s["spawn"] = Data.ints(chapter.get("spawn", {"cls": "cortador", "every": 2, "max": 9}).duplicate(true))
	s["gust"] = Data.ints(chapter.get("gust", {"every": 3, "drag": 4, "reach": 2}).duplicate(true))
	if chapter.has("relief"): s["relief"] = chapter.relief.duplicate(true)
	if chapter.has("widen"): s["widen"] = Data.ints(chapter.widen.duplicate(true))
	s["born"] = 0                             # cuántos entraron ya por las aberturas
	for u in s.units:                         # la tripulación entra mirando a popa
		if u.team != "enemy": u.dir = [0, -1]


static func _make_unit(def: Dictionary, i: int) -> Dictionary:
	var c: Dictionary = Data.CLASSES[def.cls]
	var id = def.get("id")
	var name = def.get("name")
	var look = def.get("look")
	var ai = def.get("ai")
	var leash = def.get("leash")
	var x := int(def.x)
	var y := int(def.y)
	var u := {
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
	if c.get("cosa", false): u["cosa"] = true     # no es gente: una cápsula (ver «el deshielo»)
	if c.get("robot", false): u["robot"] = true   # ni estorba: se pasa por su casilla (ver «el robot»)
	# la experiencia (ver «la experiencia»): solo donde la clase la trae, así las partidas de
	# las campañas que no la usan quedan como estaban
	if c.has("lvl") or def.has("lvl"): u["lvl"] = int(def.get("lvl", c.get("lvl", 1)))
	if c.has("grow") and def.team == "player":
		u["xp"] = 0
		u["skills"] = []                      # las habilidades que ya eligió
		u["picks"] = 0                        # cuántas elecciones hizo
		u["pend"] = 0                         # cuántas tiene pendientes
		_lo_que_sabe(u)
	return u


# Lo que la clase de u trae aprendido desde el principio (sabe). Si es una de las que se elegían
# (Anticipo), cuenta como su primera elección, ya hecha; si no (lo de Nico), viene de regalo. A
# quien viene de una partida de antes de que lo trajera, se le suma.
static func _lo_que_sabe(u: Dictionary) -> void:
	if not u.has("skills"): return
	var i := 0
	for id in class_of(u).get("sabe", []):
		if not u.skills.has(id):
			u.skills.insert(mini(i, u.skills.size()), id)
			if int(u.picks) == 0 and class_of(u).get("skills", []).any(func(par): return par.has(id)): u.picks = 1
		i += 1


# ---------- consultas ----------

static func class_of(u: Dictionary) -> Dictionary:
	return Data.CLASSES[u.cls]


static func weapon_of(u: Dictionary):
	if not u.weapon: return null
	var w = Data.WEAPONS.get(u.weapon)
	if w == null or not u.has("xp") or u.skills.is_empty(): return w
	# habilidades que alargan el arma: alcance (la pistola), llama (el soplete), linea3 (la
	# lanza que atraviesa) y cadenaLarga (el gancho)
	var sk: Array = u.skills
	var larga: bool = (sk.has("alcance") and w.get("tiro", false)) or (sk.has("llama") and u.weapon == "soplete") or (sk.has("linea3") and w.get("pierce", false)) or (sk.has("cadenaLarga") and w.get("recta", false))
	if not larga: return w
	var c: Dictionary = w.duplicate()
	c.max = int(w.max) + 1
	return c


static func on_map(u: Dictionary) -> bool:
	return u.alive and not u.escaped


static func side_of(u: Dictionary) -> String:
	return "guard" if u.team == "enemy" else "folk"


# De qué lado pelea cada bando: el enjambre (o la Guardia), los nuestros con sus aliados y, en el
# motín, la otra mitad de la tripulación.
const CAMPO := {"enemy": 0, "player": 1, "ally": 1, "rival": 2}


static func friendly(a: Dictionary, b: Dictionary) -> bool:
	return CAMPO[a.team] == CAMPO[b.team]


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
	if s.has("mayor") and mouth_tiles(s).has([x, y]): return unit_by_id(s, "mayor")
	return null


# Quién hay en cada casilla: clave -> unidad.
static func occupancy(s: Dictionary) -> Dictionary:
	var m := {}
	for u in s.units:
		if u.alive and not u.escaped: m[key(u.x, u.y)] = u
	if s.has("mayor"):
		var mayor = unit_by_id(s, "mayor")
		for c in mouth_tiles(s): m[key(c[0], c[1])] = mayor
	return m


# filas que se sueltan al final de este turno
static func doomed(s: Dictionary, y: int) -> bool:
	return y >= s.h - s.fallen - s.fallPerTurn


# turnos que quedan (contando este) antes de que caiga la fila y
static func turns_until_fall(s: Dictionary, y: int) -> int:
	if s.fallPerTurn <= 0: return 999        # un mapa que no se cae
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
# no a los contrarios (salvo con pasoLigero). Sin occ se usa occupancy(s); sin max_cost,
# mov_of(u). Quien va atado a un compañero no llega más lejos de lo que da el cable.
static func reachable(s: Dictionary, u: Dictionary, occ = null, max_cost = null) -> Dictionary:
	if occ == null: occ = occupancy(s)
	if max_cost == null: max_cost = mov_of(u)
	if s.has("giro") and (str(u.id) == s.piloto or flies(u) or Cruz.en_pared(u.y)): return _sin_caminar(s, u, occ, max_cost)
	var pasa: bool = skills_of(u).has("pasoLigero")
	var cab := cart_tiles(s)                  # en el túnel, los nuestros no bajan del carro y el enjambre no sube
	var ata = leash(s, u) if s.has("cuerdas") else null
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
	var campo: int = CAMPO[u.team]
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
			if enemigo and VEDADO.has(ch): continue           # el arco de la sala de agricultura
			var kk := (y << 6) | x
			if not cab.is_empty() and cab.has(kk) == enemigo: continue
			var o = occ.get(kk)
			if o != null and not is_same(o, u) and not o.has("robot") and (o.has("cosa") or (not pasa and CAMPO[o.team] != campo)): continue
			var c := nc + (2 if agua and x >= hondo.x0 and x <= hondo.x1 and y >= hondo.y0 and y <= hondo.y1 else 1)
			if c > max_cost or (ata != null and not _da(ata, x, y, nx, ny)): continue
			var old = out.get(kk)
			if old == null or c < old.cost:
				out[kk] = {"x": x, "y": y, "cost": c, "prev": k}
				if not open.has(kk): open.append(kk)
	return out


# Cuánto puede andar u ahora. Quien ya actuó y se sigue moviendo (curaYPaso, golpeYFuga)
# tiene lo que le quedaba (resto); quien remata ataca otra vez sin moverse (fijo); y quien
# empezó el turno al lado de una orden de avance tiene un paso de más.
static func mov_of(u: Dictionary) -> int:
	if u.has("resto"): return int(u.resto)
	if u.get("fijo", false): return 0
	if u.has("carga"): return maxi(1, int(u.mov) + int(u.get("paso", 0)) - 1)    # con una caja en brazos
	return int(u.mov) + int(u.get("paso", 0))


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


# ¿Llega el arma w desde (ax, ay) hasta (tx, ty)? En la nave (s.alturas) cuerpo a cuerpo
# solo se pega a donde se podría dar el paso (no de un piso a otro), la lanza que
# atraviesa va en línea recta, y lo que dispara (tiro) no mira el desnivel.
static func weapon_reaches(s: Dictionary, w: Dictionary, ax: int, ay: int, tx: int, ty: int) -> bool:
	if s.has("giro"): return _alcanza_girando(s, w, ax, ay, tx, ty)
	var d := absi(ax - tx) + absi(ay - ty)
	if d < w.min or d > w.max: return false
	if w.get("recta", false): return _en_linea(s, ax, ay, tx, ty)
	if not s.has("alturas") or w.get("tiro", false):
		return d == 1 or line_of_sight(s, ax, ay, tx, ty)
	var alt: Dictionary = Data.HEIGHTS
	var h0: float = alt.get(tile_at(s, ax, ay), 0.0)
	var h1: float = alt.get(tile_at(s, tx, ty), 0.0)
	if d == 1: return absf(h1 - h0) <= Data.MAX_STEP
	if not w.get("pierce", false): return line_of_sight(s, ax, ay, tx, ty)
	if ax != tx and ay != ty: return false
	var sx := _sign(tx - ax)
	var sy := _sign(ty - ay)
	for i in range(1, d):                     # las casillas del medio, una por una
		var medio := tile_at(s, ax + sx * i, ay + sy * i)
		if Data.OPAQUE.has(medio): return false
		var hm: float = alt.get(medio, 0.0)
		if absf(hm - h0) > Data.MAX_STEP: return false
		h0 = hm
	return absf(h1 - h0) <= Data.MAX_STEP


# Un arma recta (el gancho): en línea recta, sin muros ni nadie en el medio.
static func _en_linea(s: Dictionary, ax: int, ay: int, tx: int, ty: int) -> bool:
	if ax != tx and ay != ty: return false
	var dx := _sign(tx - ax)
	var dy := _sign(ty - ay)
	for i in range(1, absi(tx - ax) + absi(ty - ay)):
		if Data.OPAQUE.has(tile_at(s, ax + dx * i, ay + dy * i)) or unit_at(s, ax + dx * i, ay + dy * i) != null: return false
	return true


static func can_hit(s: Dictionary, u: Dictionary, ax: int, ay: int, tx: int, ty: int) -> bool:
	var w = weapon_of(u)
	if w == null: return false
	if s.has("alturas"): return weapon_reaches(s, w, ax, ay, tx, ty)
	var d := absi(ax - tx) + absi(ay - ty)
	if d < w.min or d > w.max: return false
	return d == 1 or line_of_sight(s, ax, ay, tx, ty)


static func targets_from(s: Dictionary, u: Dictionary, x: int, y: int) -> Array:
	var out := []
	var w = weapon_of(u)
	if w == null: return out
	var wmin: int = w.min
	var wmax: int = w.max
	if s.has("giro") and str(u.id) == s.piloto: return out      # atado al timón
	var campo: int = CAMPO[u.team]
	var alturas: bool = s.has("alturas")
	var motin: bool = s.get("kind") == "motin"
	for t in s.units:
		# en el mapa, del otro bando y a tiro (lo mismo que can_hit)
		if not t.alive or t.escaped or CAMPO[t.team] == campo or t.get("coraza", false) or t.get("flota", false) or t.has("robot"): continue
		if motin and brothers(u, t): continue
		if t.has("coraza"):                   # el perforador mayor: cualquiera de las casillas de su boca
			if not mouth_reached(s, w, x, y).is_empty(): out.append(t)
			continue
		if alturas:
			if weapon_reaches(s, w, x, y, t.x, t.y): out.append(t)
			continue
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
	if s.has("alturas"):
		if not weapon_reaches(s, w, ax, ay, dx, dy): return null
	else:
		var dist := absi(ax - dx) + absi(ay - dy)
		if dist < w.min or dist > w.max: return null
		if dist > 1 and not line_of_sight(s, ax, ay, dx, dy): return null
	return _golpe(s, a, d, w, ax, ay, dx, dy)


# Los números de un golpe de a, con el arma w y desde (ax, ay), a d, parada en (dx, dy): el
# daño, el % de golpe, cuántas veces pega y el triángulo de armas. Acá entran las
# habilidades de los dos (solo las tiene quien junta experiencia) y las de quienes tengan
# al lado.
static func _golpe(s: Dictionary, a: Dictionary, d: Dictionary, w: Dictionary, ax: int, ay: int, dx: int, dy: int) -> Dictionary:
	var tri: int = Data.triangle(w, weapon_of(d))
	var def: int = defense_of(s, d, ay)
	if s.has("giro") and _atado(s, d): def /= 2              # atado al timón no se cubre
	var dmg: int = a.str + w.mt + tri
	var hit: int = w.hit + a.skl * 2 + tri * 15 - (0 if d.stun > 0 else d.spd * 2) - (25 if a.wet and w.type == "arco" else 0)
	var ventaja := 4                          # de velocidad, para pegar dos veces
	var menos := 0
	if a.has("xp"):
		var lado := _al_lado(s, a, ax, ay)
		if lado.has("mando"): hit += 10
		if lado.has("enlace"): hit += 10
		if lado.has("puesta"): dmg += 1
		var sk: Array = a.skills
		if not sk.is_empty():
			if sk.has("punteria"): hit += 15
			if sk.has("pulso"): hit += 20
			if sk.has("temple") and a.hp * 2 <= a.maxhp: dmg += 2
			if sk.has("plantado") and ax == a.get("sx", -1) and ay == a.get("sy", -1): dmg += 3
			if sk.has("ensanado") and d.hp < d.maxhp: dmg += 3
			if sk.has("dobleFilo"): ventaja = 3
	if d.has("xp"):
		var lado_d := _al_lado(s, d, dx, dy)
		if lado_d.has("cobertura"): menos += 2
		var sd: Array = d.skills
		if not sd.is_empty():
			if sd.has("guardia") and lado_d.has("alguien"): def += 2
			if sd.has("escurridizo"): hit -= 15
	if s.has("gloom") and a.team != "enemy": hit -= gloom_at(s, ax, ay)     # lejos de la luz se apunta peor
	if a.team == "player" and s.flags.has("celulas"): dmg += int(s.flags.celulas)   # células de sobra para las armas
	if s.has("carro") and d.team == "player" and s.parte == "tunel": menos += int(s.carro.baranda)
	if d.has("hielo"): def = 0                # congelado: el golpe entra, entra una vez y lo quiebra (ver «la helada»)
	dmg = maxi(0, dmg - def - menos)
	if d.has("hielo"): dmg *= int(s.ice.fragil)
	if s.has("contenido") and a.team != "enemy" and d.team != "enemy" and dmg > 0:       # entre ellos nadie pega con todo (ver «el motín»)
		@warning_ignore("integer_division")
		dmg = maxi(1, dmg * int(s.contenido[1 if str(d.id) == s.contra and not s.get("duelo", false) else 0]) / 100)
	@warning_ignore("integer_division")
	if s.has("empujon") and a.team == "enemy": dmg /= int(s.empujon.get("flojo", 1))      # sin peso, el enjambre empuja más de lo que lastima
	hit = maxi(0, mini(100, hit))
	var times := 2 if a.spd - d.spd >= ventaja else 1
	if times == 2 and d.has("xp") and d.skills.has("aplomo"): times = 1
	if d.get("coraza", false): dmg = 0        # el perforador mayor, con la coraza cerrada
	if d.has("cosa") or d.has("hielo"):       # una cápsula no esquiva: el golpe entra, y entra una vez
		hit = 100
		times = 1
	var st := {"dmg": dmg, "hit": hit, "times": times, "tri": tri}
	# burbuja: a d lo cubre una burbuja láser y este ataque no le va a hacer nada. Los números
	# son los de siempre: el enjambre no la ve, y ataca igual.
	if int(d.get("burbuja", 0)) > 0: st["burbuja"] = true
	return st


# Lo que le llega a u, parada en (x, y), de los compañeros que tiene al lado: las
# habilidades de ellos, como claves, y "alguien" si hay al menos uno. El enlace de la
# operadora llega un poco más lejos: a dos casillas.
static func _al_lado(s: Dictionary, u: Dictionary, x: int, y: int) -> Dictionary:
	var out := {}
	var campo: int = CAMPO[u.team]
	for o in s.units:
		if not o.alive or o.escaped or CAMPO[o.team] != campo or is_same(o, u) or o.has("cosa"): continue
		var lejos := steps_to(s, x, y, o.x, o.y)
		if lejos == 2 and o.has("xp") and o.skills.has("enlace"): out["enlace"] = true
		if lejos != 1: continue
		out["alguien"] = true
		if o.has("xp"):
			for k in o.skills: out[k] = true
	return out


# A cuántos pasos queda una casilla de otra, contados derecho. En la nave que gira, en cubos: también para arriba.
static func steps_to(s: Dictionary, x0: int, y0: int, x1: int, y1: int) -> int:
	return Cruz.lejos(x0, y0, x1, y1) if s.has("giro") else absi(x1 - x0) + absi(y1 - y0)


# Las habilidades que tiene: las que aprendió o, quien no aprende (el enjambre), las que trae su clase.
static func skills_of(u: Dictionary) -> Array:
	return u.skills if u.has("skills") else class_of(u).get("sabe", [])


static func _sabe(u: Dictionary, habilidad: String) -> bool:
	return u.has("xp") and u.skills.has(habilidad)


# Adónde le pega a a d, si ataca desde (ax, ay): su casilla o, al perforador mayor, la de su
# boca que le quede más cerca.
static func aim_at(s: Dictionary, a: Dictionary, d: Dictionary, ax: int, ay: int) -> Array:
	if d.has("coraza") and weapon_of(a) != null:
		var c := mouth_reached(s, weapon_of(a), ax, ay)
		if not c.is_empty(): return c
	return [d.x, d.y]


# Pronóstico de a atacando a d desde (ax, ay); sin ax y ay, desde donde está. back es la
# respuesta de d, o null.
static func forecast(s: Dictionary, a: Dictionary, d: Dictionary, ax = null, ay = null) -> Dictionary:
	if ax == null: ax = a.x
	if ay == null: ay = a.y
	var w = weapon_of(a)
	if w != null and w.get("pierce", false):
		# la lanza que atraviesa: out es lo que le toca a d; also, a quién más golpea
		var suyo = null
		var otros := []
		for g in pierce_hits(s, a, d, ax, ay):
			if is_same(g.u, d): suyo = g.st
			else: otros.append(g)
		var vuelta = null if d.stun > 0 or d.has("carga") or _atado(s, d) else _strike(s, d, a, d.x, d.y, ax, ay)
		return {"out": suyo, "back": vuelta, "also": otros}
	var en := aim_at(s, a, d, ax, ay)
	var out = _strike(s, a, d, ax, ay, en[0], en[1])
	var back = null if d.stun > 0 or d.has("carga") or _atado(s, d) else _strike(s, d, a, d.x, d.y, ax, ay)
	var f := {"out": out, "back": back}
	if back != null and weapon_of(d).get("pierce", false):
		# contesta con la lanza que atraviesa: también le da a quien esté en la línea (behind: a
		# quiénes, del más cercano al más lejano, con a en su lugar)
		var veces: int = back.times
		f["behind"] = pierce_hits(s, d, a, d.x, d.y, [ax, ay])
		for g in f.behind:
			g.st.times = veces
			if is_same(g.u, a): f.back = g.st
	if back != null and _sabe(d, "anticipo"): f["first"] = true     # d se anticipa: golpea primero
	return f


# La lanza que atraviesa: a quiénes golpea a si ataca hacia t desde (ax, ay), del más
# cercano al más lejano, sean del bando que sean. Cada uno es { u, st }, con st como lo
# que devuelve _strike. Al segundo le llega la mitad del daño. Con parado, t se cuenta en esa
# casilla y no en la suya (un pronóstico, antes de que camine).
static func pierce_hits(s: Dictionary, a: Dictionary, t: Dictionary, ax: int, ay: int, parado: Array = []) -> Array:
	var out := []
	var w = weapon_of(a)
	var en := aim_at(s, a, t, ax, ay) if parado.is_empty() else parado
	var sx := _sign(en[0] - ax)
	var sy := _sign(en[1] - ay)
	if s.has("giro") and w != null and (Cruz.en_pared(ay) or Cruz.en_pared(int(en[1]))):      # alguno cuelga de una pared: el golpe es a uno solo
		if not weapon_reaches(s, w, ax, ay, int(en[0]), int(en[1])): return out
		var uno := _golpe(s, a, t, w, ax, ay, int(en[0]), int(en[1]))
		uno.times = 1
		return [{"u": t, "st": uno}]
	if w == null or (sx != 0 and sy != 0) or (sx == 0 and sy == 0): return out
	var alt: Dictionary = Data.HEIGHTS
	var h0: float = alt.get(tile_at(s, ax, ay), 0.0)
	for i in range(1, int(w.max) + 1):
		var x: int = ax + sx * i
		var y: int = ay + sy * i
		var ch := tile_at(s, x, y)
		var h1: float = alt.get(ch, 0.0)
		var o = unit_at(s, x, y)
		# el cuerpo del perforador es una pared, salvo donde se le ve la carne (ver ring_tiles):
		# ahí la lanza entra, y no sigue de largo
		var carne: bool = ch == "!" and o != null and o.has("coraza")
		if not carne and (Data.OPAQUE.has(ch) or absf(h1 - h0) > Data.MAX_STEP): break
		h0 = h1
		if not parado.is_empty():
			if x == parado[0] and y == parado[1]: o = t
			elif o != null and is_same(o, t): o = null
		if o == null or is_same(o, a) or o.has("robot") or out.any(func(g): return is_same(g.u, o)): continue      # la boca del perforador ocupa varias
		if friendly(o, a) and _sabe(a, "tiroLimpio"): continue      # pasa de largo a los suyos
		var st := _golpe(s, a, o, w, ax, ay, x, y)
		st.times = 1
		if not out.is_empty():
			@warning_ignore("integer_division")
			st.dmg = st.dmg / 2 + (2 if _sabe(a, "perforante") else 0)
		out.append({"u": o, "st": st})
		if carne: break
	return out


static func expected_damage(st) -> float:
	return float(st.dmg * st.hit * st.times) / 100.0 if st != null else 0.0


# ---------- acciones ----------

# Lo que puede hacer u parada en (x, y); sin x e y, donde está.
static func commands_at(s: Dictionary, u: Dictionary, x = null, y = null) -> Dictionary:
	if x == null: x = u.x
	if y == null: y = u.y
	var c := {"attack": [], "heal": [], "open": [], "lever": false, "escape": false, "seal": [], "adre": [], "supply": false, "burb": [], "cebo": []}
	var cls := class_of(u)
	# quien ya actuó y sigue con lo que le quedaba de movimiento (resto) solo se mueve; quien
	# remata (fijo) solo ataca otra vez
	var resto: bool = u.has("resto")
	var libre: bool = not resto and not u.get("fijo", false)
	var sella: bool = libre and cls.get("seals", false) and s.has("breaches")
	var cura: bool = libre and cls.get("heal", 0) > 0
	var dosis: bool = libre and int(u.get("adre", 0)) > 0 and s.flags.get("adrenalina", false)
	if not resto: c.attack = targets_from(s, u, x, y)
	for j in range(4):
		var tx: int = x + DIR_X[j]
		var ty: int = y + DIR_Y[j]
		var t := tile_at(s, tx, ty)
		if libre and cls.get("opens", false) and t == "D": c.open.append([tx, ty])
		if libre and cls.get("lever", false) and t == "L" and not s.leverPulled: c.lever = true
		if cura or dosis:
			var o = unit_at(s, tx, ty)
			if o != null and not is_same(o, u) and friendly(o, u) and o.hp < o.maxhp and not o.get("flota", false):
				if cura: c.heal.append(o)                         # también a una cápsula
				if dosis: c.adre.append(o)                        # y la adrenalina, lo mismo
		if sella:
			var b = breach_at(s, tx, ty)
			if b != null and b.open: c.seal.append(b)
	if u.hp < u.maxhp:
		if cura and _sabe(u, "curaPropia"): c.heal.append(u)    # se cura a sí misma
		if dosis: c.adre.append(u)
	var apoyo: int = apoyo_of(u) if libre else 0
	if apoyo > 0:                                 # la operadora: a quién le llega con el proyector
		for o in s.units:
			if not on_map(o) or not friendly(o, u) or o.get("flota", false) or o.has("robot"): continue
			if not is_same(o, u) and steps_to(s, x, y, o.x, o.y) > apoyo: continue
			if int(o.get("burbuja", 0)) <= 0 and uses_left(u, "burb") > 0: c.burb.append(o)            # también a una cápsula
			if not o.has("cosa") and not o.get("senuelo", false) and uses_left(u, "cebo") > 0: c.cebo.append(o)
	c.supply = libre and u.team == "player" and not u.has("cosa") and tile_at(s, x, y) == "S" and s.flags.get("adrenalina", false)
	c.escape = is_exit(s, x, y)
	if s.get("kind") == "descanso": _comandos_del_descanso(s, u, x, y, c, libre)
	elif s.get("kind") == "cosecha": _comandos_de_la_cosecha(s, u, x, y, c, libre)
	elif s.get("kind") == "tunel": _comandos_del_tunel(s, u, x, y, c, libre)
	elif s.get("kind") == "casco": _comandos_del_casco(s, u, x, y, c, libre)
	elif s.get("kind") == "sacudida": _comandos_de_la_sacudida(s, u, x, y, c, libre)
	elif s.get("kind") == "motin": _comandos_del_motin(s, u, x, y, c, libre)
	if s.has("kind"): _comandos_del_relevo(s, u, x, y, c, libre)
	if dizzy(s, u):                               # recién despierto: solo camina
		for k in c: c[k] = [] if c[k] is Array else (0 if c[k] is int else (false if c[k] is bool else null))
	return c


# Lo propio del descanso (ver «el descanso»): puerta (compuertas que mueve a mano), consola
# (órdenes que puede dar desde ahí), cargar (la caja que hay en la casilla), pasar (a
# quiénes les puede pasar la suya), soltar, charla (conversaciones de la mesa), hablaria (con
# quiénes tiene algo pendiente de conversar, aunque ahora no se pueda) y registrar (terminales).
static func _comandos_del_descanso(s: Dictionary, u: Dictionary, x: int, y: int, c: Dictionary, libre: bool) -> void:
	c["puerta"] = []
	c["consola"] = 0
	c["cargar"] = null
	c["pasar"] = []
	c["tomar"] = []
	c["soltar"] = false
	c["charla"] = []
	c["hablaria"] = []
	c["registrar"] = []
	if u.team != "player" or u.has("cosa"): return
	if u.has("carga"): c.attack = []              # con una caja en brazos no se pelea
	if not libre: return
	c.puerta = hand_doors(s, u, x, y)
	if console_of(u) > 0 and at_console(s, x, y) and str(s.console.op) in ["", str(u.id)]:
		c.consola = maxi(0, console_of(u) - int(s.console.used))
	_comandos_de_caja(s, u, x, y, c)
	if not u.has("carga"): c.charla = talks_of(s, u, x, y)
	c.hablaria = talk_partners(s, u, x, y)
	c.registrar = terminals_at(s, u, x, y)


# Cuánto cura u de una vez.
static func heal_of(u: Dictionary) -> int:
	var n: int = class_of(u).get("heal", 0)
	if _sabe(u, "oficioMedico"): n += 5              # la de relevo aprendió el oficio
	if n > 0: n = maxi(1, n - int(u.get("sinBotiquin", 0)))      # lo que se perdió con la enfermería (ver «el motín»)
	@warning_ignore("integer_division")
	return n + n / 2 if n > 0 and _sabe(u, "curaFuerte") else n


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
	if x != u.x or y != u.y: u.erase("plantado")
	u.x = x
	u.y = y


static func act_wait(s: Dictionary, u: Dictionary) -> Array:
	u.acted = true
	return _irradia(s, [])


static func act_attack(s: Dictionary, a: Dictionary, d: Dictionary) -> Array:
	return _irradia(s, _de_una_vez(s, func() -> Array: return _atacar(s, a, d)))


# En el motín, lo que termina la pelea puede ser el primero de varios golpes. A los caídos no se los
# levanta hasta que se resuelva el ataque entero: quien quedó en el piso ya no devuelve nada.
static func _de_una_vez(s: Dictionary, golpes: Callable) -> Array:
	if s.get("kind") != "motin" or s.result != null: return golpes.call()
	s["enPelea"] = true
	var ev: Array = golpes.call()
	s.erase("enPelea")
	if s.result != null: _se_levantan(s)
	return ev


static func _atacar(s: Dictionary, a: Dictionary, d: Dictionary) -> Array:
	var arma = weapon_of(a)
	if arma != null and arma.get("pierce", false): return _act_pierce(s, a, d)
	var ev := []
	if s.has("cruces"): _se_cruzan(s, a, d, ev)
	var f := forecast(s, a, d)
	var en := aim_at(s, a, d, a.x, a.y)
	face(a, en[0], en[1])
	if f.back != null: face(d, a.x, a.y)      # quien contesta se da vuelta
	var order := _orden_de_golpes(a, d, f)
	var tapa = shield_for(s, a, d) if (a.team == "enemy" or s.get("kind") == "motin") and f.out != null else null      # quien tiene escudo lo recibe por él
	if tapa != null:
		var st_tapa := _golpe(s, a, tapa, arma, a.x, a.y, tapa.x, tapa.y)
		if _sabe(tapa, "escudoFirme"): st_tapa.dmg = maxi(0, st_tapa.dmg - 3)
		for o in order:
			if is_same(o[0], a): o[1] = tapa
		for o in order:
			if is_same(o[0], a): o[2] = st_tapa
		face(tapa, a.x, a.y)
	var devolvio := false
	var dio := {}                                 # a quién le entró el golpe,
	var toco := {}                                # quién lastimó al otro, y quién lo derribó
	var bajo := {}
	var capas := {}                               # a quién le paró el ataque su burbuja
	var tras := []                                # a quién más alcanzó la respuesta, si atraviesa: [a quién, lo lastimó, lo derribó]
	var linea := []                               # y todos los que tocó, del más cercano al más lejano
	for o in order:
		var x: Dictionary = o[0]
		var y: Dictionary = o[1]
		var st: Dictionary = o[2]
		if not x.alive or not y.alive: break
		if f.has("behind") and is_same(x, d):
			_lanzazo_de_vuelta(s, d, a, f.behind, dio, toco, bajo, capas, tras, linea, ev)
			continue
		if _para_la_burbuja(s, x, y, capas, ev): continue
		var hit: bool = Rng.next_random(s) * 100 < st.hit
		var dmg: int = st.dmg if hit else 0
		y.hp = maxi(0, y.hp - dmg)
		ev.append({"t": "strike", "from": x.id, "to": y.id, "hit": hit, "dmg": dmg, "hp": y.hp})
		if tapa != null and is_same(y, tapa): ev[-1]["cubre"] = d.id
		if hit: dio[x.id] = true
		if dmg > 0: toco[x.id] = true
		if dmg > 0 and x.hp < x.maxhp and weapon_of(x).get("drena", false):       # lo que muerde se lo lleva
			var saca: int = mini(dmg, int(x.maxhp) - int(x.hp))
			x.hp += saca
			ev.append({"t": "drain_hp", "id": x.id, "amount": saca, "hp": x.hp})
		if y.hp == 0:
			bajo[x.id] = true
			_kill(s, y, ev, "combat")
		elif hit and _sabe(x, "fogonazo"): _aturdir(s, y, ev)
		if hit and not devolvio and x.alive and not friendly(x, y) and y.team != "enemy" and int(weapon_of(x).max) == 1 and _sabe(y, "contragolpe"):
			devolvio = true
			x.hp = maxi(0, x.hp - CONTRAGOLPE)
			ev.append({"t": "rebote", "id": x.id, "from": y.id, "dmg": CONTRAGOLPE, "hp": x.hp})
			if x.hp == 0:
				bajo[y.id] = true
				_kill(s, x, ev, "combat")
	_gastar_burbujas(s, capas, ev)
	a.acted = true
	if a.team == "player" and arma != null and arma.get("calor", false): _calienta(s, d.x, d.y)
	if dio.has(a.id) and a.alive and d.alive and class_of(a).has("gancho") and _traer(s, a, d, ev): bajo[a.id] = true
	if s.has("empujon"):
		_sacudir(s, a, [d] if dio.has(a.id) else [], d if dio.has(d.id) else null, bajo, ev, linea)
		if f.has("behind"):                          # a quien sacaron del casco, también lo derribó
			for h in tras: h[2] = not h[0].alive
			if a.alive: bajo.erase(d.id)
	elif a.alive and d.alive and toco.has(a.id) and _sabe(a, "empuje"): _empujar(s, a, d, ev)
	if s.has("giro") and dio.has(a.id): _arrancar(s, a, tapa if tapa != null else d, ev)
	if f.out != null: _premiar(s, a, [[d, toco.has(a.id), bajo.has(a.id)]], ev)
	if f.back != null: _premiar(s, d, [[a, toco.has(d.id), bajo.has(d.id)]] + tras, ev)
	if tapa != null and not (f.back != null and bajo.has(d.id)): _premiar(s, tapa, [[a, true, bajo.has(tapa.id)]], ev)
	_seguir(s, a, bajo.has(a.id), ev)
	return ev


# En qué orden se dan los golpes de un combate (f: su pronóstico): uno cada uno, primero quien
# ataca, o quien se anticipa. Quien tiene dos los da en dos veces, salvo con Arremetida: seguidos.
static func _orden_de_golpes(a: Dictionary, d: Dictionary, f: Dictionary) -> Array:
	var faltan := [f.out.times if f.out != null else 0, f.back.times if f.back != null else 0]
	var golpe := [[a, d, f.out], [d, a, f.back]]
	var order := []
	var i := 1 if f.get("first", false) else 0
	while faltan[0] > 0 or faltan[1] > 0:
		for n in (faltan[i] if _sabe(golpe[i][0], "arremetida") else mini(1, faltan[i])):
			order.append(golpe[i])
			faltan[i] -= 1
		i = 1 - i
	return order


# La respuesta de d con la lanza que atraviesa: el mismo lanzazo que cuando ataca, con todo lo
# que haya en la línea de a, amigos incluidos. Anota lo suyo donde lo lleva act_attack.
static func _lanzazo_de_vuelta(s: Dictionary, d: Dictionary, a: Dictionary, golpes: Array, dio: Dictionary, toco: Dictionary, bajo: Dictionary, capas: Dictionary, tras: Array, linea: Array, ev: Array) -> void:
	for g in golpes:
		var o: Dictionary = g.u
		if not o.alive or _para_la_burbuja(s, d, o, capas, ev): continue
		var hit: bool = Rng.next_random(s) * 100 < g.st.hit
		var dmg: int = g.st.dmg if hit else 0
		o.hp = maxi(0, o.hp - dmg)
		ev.append({"t": "strike", "from": d.id, "to": o.id, "hit": hit, "dmg": dmg, "hp": o.hp})
		if hit:
			dio[d.id] = true
			if not linea.any(func(l): return is_same(l, o)): linea.append(o)
		if is_same(o, a):
			if dmg > 0: toco[d.id] = true
			if o.hp == 0: bajo[d.id] = true
		else:
			var h = null
			for t in tras:
				if is_same(t[0], o): h = t
			if h == null:
				h = [o, false, false]
				tras.append(h)
			h[1] = h[1] or dmg > 0
			h[2] = h[2] or o.hp == 0
		if o.hp == 0: _kill(s, o, ev, "combat")


# Un lanzazo que atraviesa: golpea a todo lo que haya en la línea, y después contesta d.
static func _act_pierce(s: Dictionary, a: Dictionary, d: Dictionary) -> Array:
	var ev := []
	if s.has("cruces"): _se_cruzan(s, a, d, ev)
	var golpes := pierce_hits(s, a, d, a.x, a.y)
	var back = null if d.stun > 0 or _atado(s, d) else _strike(s, d, a, d.x, d.y, a.x, a.y)
	var en := aim_at(s, a, d, a.x, a.y)
	face(a, en[0], en[1])
	if back != null: face(d, a.x, a.y)
	var hechos := []                              # para la experiencia: [a quién, lo lastimó, lo derribó, le entró]
	var capas := {}
	for g in golpes:
		var o: Dictionary = g.u
		if not a.alive or not o.alive: continue
		if _para_la_burbuja(s, a, o, capas, ev):
			hechos.append([o, false, false, false])
			continue
		var hit: bool = Rng.next_random(s) * 100 < g.st.hit
		var dmg: int = g.st.dmg if hit else 0
		o.hp = maxi(0, o.hp - dmg)
		ev.append({"t": "strike", "from": a.id, "to": o.id, "hit": hit, "dmg": dmg, "hp": o.hp})
		hechos.append([o, dmg > 0, o.hp == 0, hit])
		if o.hp == 0: _kill(s, o, ev, "combat")
	var vuelta := [a, false, false, false]
	if back != null and a.alive and d.alive and not _para_la_burbuja(s, d, a, capas, ev):
		var hit: bool = Rng.next_random(s) * 100 < back.hit
		var dmg: int = back.dmg if hit else 0
		a.hp = maxi(0, a.hp - dmg)
		ev.append({"t": "strike", "from": d.id, "to": a.id, "hit": hit, "dmg": dmg, "hp": a.hp})
		vuelta = [a, dmg > 0, a.hp == 0, hit]
		if a.hp == 0: _kill(s, a, ev, "combat")
	_gastar_burbujas(s, capas, ev)
	a.acted = true
	if s.has("empujon"):
		_sacudir(s, a, hechos.filter(func(h): return h[3]).map(func(h): return h[0]), d if vuelta[3] else null, {}, ev)
		for h in hechos: h[2] = not h[0].alive
	_premiar(s, a, hechos, ev)
	if back != null: _premiar(s, d, [vuelta], ev)
	_seguir(s, a, hechos.any(func(h): return h[2] and not friendly(h[0], a)), ev)
	return ev


static func act_heal(s: Dictionary, u: Dictionary, target: Dictionary) -> Array:
	var amount: int = mini(heal_of(u), target.maxhp - target.hp)
	if not is_same(u, target): face(u, target.x, target.y)
	target.hp += amount
	u.acted = true
	var ev := [{"t": "heal", "from": u.id, "to": target.id, "amount": amount, "hp": target.hp}]
	gain_xp(s, u, XP_CURA, ev)
	if _sabe(u, "curaYPaso"): _con_resto(s, u, ev)
	return _irradia(s, ev)


# ---------- el apoyo ----------
#
# La operadora no cura ni pega fuerte: cubre. Su clase lleva apoyo (hasta cuántas casillas
# llega su proyector, contadas en pasos, sin que importen muros ni desniveles) y con eso
# puede, en lugar de atacar, una de dos cosas sobre un compañero o sobre sí misma
# (commands_at().burb y .cebo):
#   La burbuja láser (act_bubble; también sobre una cápsula): el próximo ataque que reciba
#   no le hace nada, pegue las veces que pegue ese ataque, y la burbuja se gasta. Vale
#   para cualquier golpe: el de un enemigo, la respuesta a un ataque propio y hasta el
#   lanzazo de un compañero que lo agarra en la línea.
#   El señuelo (act_lure): lo rocía con lo mismo que lleva la bodega, y todo bicho que lo
#   tenga a su alcance en su turno lo ataca a él y a nadie más (ver _plan_senuelo en ai.gd).
#   A la gente no le hace nada: en el motín, la otra mitad de la tripulación ni lo mira.
# Las dos cosas duran, como mucho, hasta que vuelve a empezar el turno de su bando: si
# nadie atacó, se van igual (start_phase). El enjambre no distingue una burbuja: ataca lo
# mismo, y pierde el ataque.
# De cada una lleva USOS cargas para todo el capítulo (u.usos cuenta las gastadas), y una más
# si sabe Cargas extra. El señuelo de «La garganta» se vuelve a cargar al pasar del túnel a la
# sala (_entrar_en_la_sala).

const XP_RECOGER := 2                             # por traer a quien flotaba al otro lado del cable
const XP_APOYO := 8                               # por poner una burbuja o un señuelo
const REBOTE := 4                                 # lo que devuelve la burbuja de quien sabe Rebote
const USOS := 3
const CONTRAGOLPE := 3                            # lo que recibe quien golpea el escudo de quien sabe Contragolpe


# Cuántas veces más puede usar u la burbuja (k: "burb") o el señuelo ("cebo") en este capítulo.
static func uses_left(u: Dictionary, k: String) -> int:
	return maxi(0, uses_total(u) - int(u.get("usos", {}).get(k, 0)))


static func uses_total(u: Dictionary) -> int:
	return maxi(1, USOS + (1 if _sabe(u, "reserva") else 0) - int(u.get("sinRepuestos", 0)))


static func _gastar(u: Dictionary, k: String) -> void:
	if not u.has("usos"): u["usos"] = {}
	u.usos[k] = int(u.usos.get(k, 0)) + 1


# Hasta cuántas casillas llega el proyector de u (0: no tiene).
static func apoyo_of(u: Dictionary) -> int:
	var n: int = class_of(u).get("apoyo", 0)
	if n == 0: return 0
	return n + (2 if _sabe(u, "largoAlcance") else 0) + (2 if _sabe(u, "oficioRadio") else 0)


# u mete a target (uno de commands_at().burb) en una burbuja láser.
static func act_bubble(s: Dictionary, u: Dictionary, target: Dictionary) -> Array:
	face(u, target.x, target.y)
	_gastar(u, "burb")
	target["burbuja"] = 2 if _sabe(u, "dobleCapa") else 1
	if _sabe(u, "rebote"): target["rebota"] = true
	else: target.erase("rebota")
	u.acted = true
	var ev := [{"t": "bubble", "from": u.id, "to": target.id, "n": target.burbuja}]
	gain_xp(s, u, XP_APOYO, ev)
	if _sabe(u, "apoyoYPaso"): _con_resto(s, u, ev)
	return _irradia(s, ev)


# u rocía a target (uno de commands_at().cebo) con el señuelo.
static func act_lure(s: Dictionary, u: Dictionary, target: Dictionary) -> Array:
	face(u, target.x, target.y)
	_gastar(u, "cebo")
	target["senuelo"] = true
	target["rocio"] = u.id                        # quién lo roció: lo mira un logro
	s.flags["lured"] = true                       # en este mapa ya se vio lo que hace (lo mira el guion)
	u.acted = true
	var ev := [{"t": "lure", "from": u.id, "to": target.id}]
	gain_xp(s, u, XP_APOYO, ev)
	if _sabe(u, "apoyoYPaso"): _con_resto(s, u, ev)
	return _irradia(s, ev)


# x le pega a y: ¿lo para la burbuja de y? Si la tiene, anota el golpe sin daño (burbuja:
# true) y, la primera vez en este ataque, lo apunta en capas y devuelve el rebote.
static func _para_la_burbuja(s: Dictionary, x: Dictionary, y: Dictionary, capas: Dictionary, ev: Array) -> bool:
	if int(y.get("burbuja", 0)) <= 0: return false
	ev.append({"t": "strike", "from": x.id, "to": y.id, "hit": true, "dmg": 0, "hp": y.hp, "burbuja": true})
	if not capas.has(y.id):
		capas[y.id] = true
		if y.get("rebota", false) and not friendly(x, y):
			x.hp = maxi(0, x.hp - REBOTE)
			ev.append({"t": "rebote", "id": x.id, "from": y.id, "dmg": REBOTE, "hp": x.hp})
			if x.hp == 0: _kill(s, x, ev, "combat")
	return true


# Termina el ataque: cada burbuja que paró algo pierde una capa, y sin capas se va.
static func _gastar_burbujas(s: Dictionary, capas: Dictionary, ev: Array) -> void:
	for id in capas:
		var u = unit_by_id(s, id)
		if u == null: continue
		u.burbuja = int(u.get("burbuja", 1)) - 1
		ev.append({"t": "bubble_pop", "id": u.id, "left": u.burbuja})
		if u.burbuja <= 0:
			u.erase("burbuja")
			u.erase("rebota")


# Empieza el turno de un bando: lo que la operadora dejó puesto el turno anterior se va.
static func _fin_del_apoyo(s: Dictionary, team: String, ev) -> void:
	var campo: int = CAMPO[team]
	for u in s.units:
		if CAMPO[u.team] != campo: continue
		if u.has("burbuja"):
			u.erase("burbuja")
			u.erase("rebota")
			if ev != null and on_map(u): ev.append({"t": "bubble_end", "id": u.id})
		if u.has("senuelo"):
			u.erase("senuelo")
			if ev != null and on_map(u): ev.append({"t": "lure_end", "id": u.id})


# ---------- la adrenalina ----------
#
# Cuando el capítulo la autoriza (chapter.adrenaline: true, o { sin: id } para autorizarla
# solo si ese tripulante ya no está: la médica), cada tripulante lleva una dosis (u.adre)
# para todo el mapa. Se la puede aplicar a sí mismo, a un compañero de al lado o a una
# cápsula que tenga al lado (sostiene el ciclo de quien duerme adentro): devuelve
# ADRENALINA puntos de vida y gasta el turno. Sobre la casilla de suministros (S) se recoge
# una dosis más; la casilla sirve una sola vez y queda vacía (z).

const ADRENALINA := 10


static func _autorizar_adrenalina(s: Dictionary, chapter: Dictionary) -> void:
	var a = chapter.get("adrenaline")
	if a == null: return
	if a is Dictionary:
		if a.has("sin") and s.units.any(func(u): return u.team == "player" and heal_of(u) > 0): return
	elif not a: return
	s.flags["adrenalina"] = true
	for u in s.units:
		if u.team == "player" and not u.has("cosa"): u["adre"] = 1


# Cuánto le devolvería a target una dosis.
static func adrenaline_of(target: Dictionary) -> int:
	return mini(ADRENALINA, target.maxhp - target.hp)


# u le aplica su dosis a target (uno de commands_at().adre; puede ser u misma).
static func act_adrenaline(s: Dictionary, u: Dictionary, target: Dictionary) -> Array:
	var amount := adrenaline_of(target)
	if not is_same(u, target): face(u, target.x, target.y)
	target.hp += amount
	u.adre = int(u.get("adre", 0)) - 1
	u.acted = true
	return _irradia(s, [{"t": "heal", "from": u.id, "to": target.id, "amount": amount, "hp": target.hp, "adre": true}])


# u recoge la dosis de la casilla de suministros donde está parada.
static func act_supply(s: Dictionary, u: Dictionary) -> Array:
	if tile_at(s, u.x, u.y) != "S": return []
	s.tiles[u.y][u.x] = "z"
	u["adre"] = int(u.get("adre", 0)) + 1
	u.acted = true
	return [{"t": "supply", "id": u.id, "x": u.x, "y": u.y, "adre": u.adre}]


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
	if opening(s) == "cuenta" and str(u.id) == CAPITAN: s.apertura["salio"] = true
	var ev := []
	if s.get("kind") == "descanso":               # volvió del pasillo de servicio
		s.flags["retirado"] = true
		if s.get("pruebas", []).is_empty() and captain_alive(s):       # tenía la tarjeta en la mano y no miró nada
			_sumar_lealtad(s, {str(u.id): LEAL_SIN_LEER}, "Volvió del pasillo de servicio sin leer ningún registro", ev)
			for e in ev: e["sale"] = true         # se le ve subir antes de que se vaya del tablero
	ev.append({"t": "escape", "id": u.id})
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
	if s.get("kind") == "motin" and u.team != "enemy" and not cause in ["comido", "rematado"]:       # en el motín no se muere de una vez
		_cae_al_piso(s, u, ev, cause)
		return
	u.alive = false
	u.hp = 0
	if u.has("hielo"): _contar(s, "quebrados", 1)
	if cause in ["void", "space", "room", "hall", "module"]:          # quedó a la deriva, afuera: se lo llevó la racha, salió despedido, estaba en la sala verde o en la antesala cuando se abrieron, o en la sala que se soltó
		u["vacio"] = true
		u["como"] = {"room": "sala", "hall": "antesala", "module": "modulo"}.get(cause, "racha")
	_anotar_muerte(s, u)
	if u.team == "ally": s.lostNpc += 1
	ev.append({"t": "die", "id": u.id, "cause": cause})
	if s.has("cuerdas"): _soltar_cable(s, u, cause, ev)
	if u.has("carga"):                            # la caja que llevaba queda donde cayó
		var k = crate_of(s, u)
		if k != null:
			_soltar(s, u, k)
			ev.append({"t": "drop", "id": u.id, "caja": k.id, "tipo": k.tipo, "x": k.x, "y": k.y, "mesa": in_mess(s, k.x, k.y)})
	_check_result(s, ev)


static func _check_result(s: Dictionary, ev: Array) -> void:
	if s.result != null: return
	if s.get("kind") == "deshielo":
		_check_deshielo(s, ev)
		return
	if s.get("kind") == "descanso":
		_check_descanso(s, ev)
		return
	if s.get("kind") == "cosecha":
		_check_cosecha(s, ev)
		return
	if s.get("kind") == "tunel":
		_check_tunel(s, ev)
		return
	if s.get("kind") == "casco":
		_check_casco(s, ev)
		return
	if s.get("kind") == "helada":
		_check_helada(s, ev)
		return
	if s.get("kind") == "sacudida":
		_check_sacudida(s, ev)
		return
	if s.get("kind") == "motin":
		_check_motin(s, ev)
		return
	if s.has("breaches"):
		_check_brecha(s, ev)
		return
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

# Con ev se anota lo que pasa al arrancar (los cuidados de la médica).
static func start_phase(s: Dictionary, team: String, ev = null) -> void:
	s.phase = team
	if team != "ally": _fin_del_apoyo(s, team, ev)
	var hay := false                              # alguien que junta experiencia: puede haber habilidades
	for u in s.units:
		if u.team == team and on_map(u):
			u.acted = u.stun > 0 or u.get("flota", false)
			if u.get("flota", false) and team == "player": u["espera"] = true      # si lo traen en este turno, todavía puede jugarlo (ver act_haul)
			if u.has("xp"):
				hay = true
				u["sx"] = u.x                         # dónde empezó el turno (plantado, y lo que le queda de movimiento)
				u["sy"] = u.y
				for k in ["resto", "fijo", "remato", "paso"]: u.erase(k)
	if not hay: return
	for u in s.units:
		if u.team != team or not on_map(u) or not u.has("xp"): continue
		var lado := _al_lado(s, u, u.x, u.y)
		if lado.has("avance"): u["paso"] = 1      # orden de avance: un paso más este turno
		if team == "player" and int(s.turn) <= int(s.flags.get("aire", 0)): u["paso"] = int(u.get("paso", 0)) + 1    # (ver «la despensa»)
		if lado.has("cuidado") and u.hp < u.maxhp:
			var n: int = mini(2, u.maxhp - u.hp)
			u.hp += n
			if ev != null: ev.append({"t": "regen", "id": u.id, "amount": n, "hp": u.hp})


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
		if u.team == s.phase and u.stun > 0 and not u.has("coraza") and not u.has("hielo"): u.stun -= 1
	# el orden de las fases: player, ally, enemy
	if s.get("kind") == "deshielo": return _fin_de_fase_deshielo(s, ev)
	if s.get("kind") == "descanso": return _fin_de_fase_descanso(s, ev)
	if s.get("kind") == "cosecha": return _fin_de_fase_cosecha(s, ev)
	if s.get("kind") == "tunel": return _fin_de_fase_tunel(s, ev)
	if s.get("kind") == "casco": return _fin_de_fase_casco(s, ev)
	if s.get("kind") == "helada": return _fin_de_fase_helada(s, ev)
	if s.get("kind") == "sacudida": return _fin_de_fase_sacudida(s, ev)
	if s.get("kind") == "motin": return _fin_de_fase_motin(s, ev)
	if s.has("breaches"):
		# la nave: no hay vecinos; después del enjambre sopla la racha (cuando toca) y
		# entra más enjambre por las aberturas que sigan abiertas
		if s.phase != "enemy":
			start_phase(s, "enemy")
			ev.append({"t": "phase", "team": "enemy"})
			return ev
		if s.turn % int(s.gust.every) == 0: _gust(s, ev)
		if s.result == null: _spawn(s, ev)
		if s.result != null: return ev
		s.turn += 1
		ev.append({"t": "turn", "n": s.turn})
		_widen(s, ev)
		var arranque := []
		start_phase(s, "player", arranque)
		ev.append({"t": "phase", "team": "player"})
		ev.append_array(arranque)
		return ev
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


# ---------- la experiencia ----------
#
# La juntan las unidades cuya clase trae grow (la tripulación de la nave); el resto no cambia.
# La barra va de 0 a XP_NIVEL: al llenarse se sube de nivel, suben los números (_crecer) y,
# en las tres primeras subidas, queda pendiente elegir una de dos habilidades de la clase
# (skill_options y pick_skill). Hechas esas tres, cada subida vuelve sobre las que dejó de lado
# (discarded), hasta que no le quede ninguna por aprender. Lo que se gana sale de la diferencia de nivel con el enemigo,
# como en Fire Emblem: derribarlo da XP_BAJA + XP_POR_NIVEL por cada nivel que el enemigo le
# lleve a quien lo derriba (entre XP_MIN y XP_MAX), y golpearlo sin derribarlo, la décima
# parte. Con el perforador en nivel 4: Nico (nivel 1) se lleva 100 y el capitán (nivel 4), 40.
# Pasado XP_TOPE_ENJAMBRE, el enjambre sube de nivel por el tiempo que lleva la partida y viene
# de a decenas: cada nivel de más divide lo que deja (en 2, en 3, en 4…). El que manda a todos
# (jefe en su clase) no se divide. Y no todos valen lo mismo a igual nivel: la clase dice qué
# parte de eso deja (xp, en porcentaje: un roedor, la mitad que un cortador), y al que ya nace
# con ese nivel o más (el perforador) se le empieza a dividir un nivel después.
# Curar y hacer lo que pide el mapa (sellar) dan una cantidad fija.

const XP_NIVEL := 100
const XP_BAJA := 40
const XP_POR_NIVEL := 20
const XP_MIN := 5
const XP_MAX := 100
const XP_TOPE_ENJAMBRE := 4
const XP_CURA := 12
const XP_OBJETIVO := 15
const XP_HIELO := 4
const NIVEL_MAX := 20
const PUNTOS_MIN := 2                         # lo menos que sube al pasar de nivel
const NUMEROS := ["hp", "str", "skl", "spd", "def"]


static func level_of(u: Dictionary) -> int:
	return int(u.get("lvl", 1))


# Lo que gana a por derribar a d, y por golpearlo sin derribarlo.
static func xp_kill(a: Dictionary, d: Dictionary) -> int:
	var n: int = clampi(XP_BAJA + XP_POR_NIVEL * (level_of(d) - level_of(a)), XP_MIN, XP_MAX)
	var c := class_of(d)
	var entre: int = 1 + maxi(0, level_of(d) - maxi(XP_TOPE_ENJAMBRE, int(c.get("lvl", 1)) + 1)) if not c.get("jefe", false) else 1
	if d.has("hielo"): entre *= XP_HIELO          # romper a uno congelado no enseña casi nada
	@warning_ignore("integer_division")
	return maxi(XP_MIN if not d.has("hielo") else 1, n * int(c.get("xp", 100)) / (100 * entre))


static func xp_hit(a: Dictionary, d: Dictionary) -> int:
	@warning_ignore("integer_division")
	return maxi(1, xp_kill(a, d) / 10)


# --- lo que se cuenta aparte ---

# Lo que el capítulo no usa para nada, pero sí los logros (ver src/core/logros.gd). Va en
# s.cuentas, y de ahí al legado:
#   remates     a cuántos derribó cada uno en el turno de la tripulación (al contraatacar no cuenta)
#   arrollados  a cuántos del enjambre aplastó el perforador mayor al cruzar la sala de agricultura
#   despiertos  cuántos de los congelados despertaron; quebrados, a cuántos se rompió así como estaban
#   cunas       a cuántos de la tripulación se despertó en la cubierta helada
#   de_carga    cuántos del enjambre salieron por una compuerta en el giro en que más salieron, sin nadie
#               de la tripulación entre ellos; afuera, cuántos salieron en todo el capítulo
#   boquete     si el casco de la sala de popa llegó a ceder
#   quemados    a cuántos canteros se les prendió fuego
#   golpes      cuántas veces se golpeó el carro; lentos, en cuántos turnos avanzó a menos de rapido;
#               cruzo, si entró en la sala de la bodega sin ninguna de las dos cosas
#   rotas       cuántas columnas de la sala de la bodega rompió el perforador mayor
#   carnada     cuántas veces embistió a la operadora, rociada por ella misma ("propia"), y a otros ("ajena")
#   vueltas     cuántas veces volvió a la nave cada uno de los que salieron despedidos del casco
#   raciones    si se sirvió algo de la despensa
#   boveda      quiénes entraron en la bóveda; a_bordo, cuántos seguían vivos en la nave en ese momento
#   gano        si el capítulo terminó en victoria
static func _contar(s: Dictionary, que: String, n: int, quien: String = "") -> void:
	if not s.has("cuentas"): return               # en Lastre no se cuenta nada
	if quien == "": s.cuentas[que] = int(s.cuentas.get(que, 0)) + n
	else:
		if not s.cuentas.has(que): s.cuentas[que] = {}
		s.cuentas[que][quien] = int(s.cuentas[que].get(quien, 0)) + n


# Lo que le deja a u un combate. hechos: [[a quién, lo lastimó, lo derribó], …]. Pegarle a
# un compañero (la lanza que atraviesa) no da nada; errar o no hacer daño, un punto.
static func _premiar(s: Dictionary, u: Dictionary, hechos: Array, ev: Array) -> void:
	if not u.has("xp") or not u.alive: return
	var n := 0
	var peleo := false
	for h in hechos:
		var o: Dictionary = h[0]
		if friendly(o, u): continue
		peleo = true
		if h[2]:
			n += xp_kill(u, o)
			if s.phase == "player": _contar(s, "remates", 1, str(u.id))
			if u.id == CAPITAN or _lleva_lealtad(str(u.id)): u["mato"] = int(u.get("mato", 0)) + 1       # quién peleó más en este capítulo (ver «la lealtad al capitán»)
		elif h[1]: n += xp_hit(u, o)
	if peleo: gain_xp(s, u, maxi(1, n), ev)


# Suma experiencia y, si se llena la barra, sube de nivel. Anota "xp" (cuánto ganó y desde
# dónde) y "level" (a qué nivel llegó, qué números subieron, cómo quedaron y si le toca
# elegir habilidad).
static func gain_xp(s: Dictionary, u: Dictionary, n: int, ev: Array) -> void:
	if n <= 0 or not u.has("xp") or not u.alive or u.team == "rival" or int(u.lvl) >= NIVEL_MAX: return
	n = mini(n, XP_MAX)
	if _sabe(u, "aprendiz"):                      # buen aprendiz: una vez y media, para arriba
		@warning_ignore("integer_division")
		n = (n * 3 + 1) / 2
	ev.append({"t": "xp", "id": u.id, "n": n, "from": u.xp, "lvl": u.lvl})
	u.xp += n
	while u.xp >= XP_NIVEL and u.lvl < NIVEL_MAX:
		u.xp -= XP_NIVEL
		u.lvl += 1
		var sube := _crecer(s, u)
		var elige: bool = int(u.pend) < left_to_learn(u)
		if elige: u.pend += 1
		ev.append({"t": "level", "id": u.id, "lvl": u.lvl, "up": sube, "pick": elige,
			"now": {"hp": u.maxhp, "str": u.str, "skl": u.skl, "spd": u.spd, "def": u.def}})
	if u.lvl >= NIVEL_MAX: u.xp = 0


# Un número de 0 a 99 para la tirada n de u en su nivel de ahora: siempre el mismo en la
# misma partida, y aparte del generador de los combates (subir de nivel no cambia los
# golpes que vienen después).
static func _dado(s: Dictionary, u: Dictionary, n: int) -> int:
	var h := 0
	var id := str(u.id)
	for i in range(id.length()):
		h = (h * 31 + id.unicode_at(i)) & Rng.MASK
	var x: int = (int(s.seed) ^ h ^ Rng._imul(int(u.lvl), 0x9E3779B1) ^ Rng._imul(n + 1, 0x85EBCA6B)) & Rng.MASK
	x ^= x >> 16
	x = Rng._imul(x, 0x7FEB352D)
	x ^= x >> 15
	x = Rng._imul(x, 0x846CA68B)
	x ^= x >> 16
	return x % 100


# Sube los números de u al pasar de nivel, según los crecimientos de su clase (en %). Elija
# la habilidad que elija, nunca suben menos de PUNTOS_MIN: lo que falte va a lo que más
# crece. Devuelve cuánto subió cada uno.
static func _crecer(s: Dictionary, u: Dictionary) -> Dictionary:
	var g: Dictionary = class_of(u).get("grow", {})
	var sube := {}
	var total := 0
	for i in range(NUMEROS.size()):
		var k: String = NUMEROS[i]
		var p := int(g.get(k, 0))
		@warning_ignore("integer_division")
		var n := p / 100
		if _dado(s, u, i) < p % 100: n += 1
		sube[k] = n
		total += n
	if total < PUNTOS_MIN:
		var orden: Array = stable_sort(NUMEROS.duplicate(), func(a, b): return int(g.get(b, 0)) - int(g.get(a, 0)))
		for k in orden:
			if total >= PUNTOS_MIN: break
			if sube[k] == 0:
				sube[k] = 1
				total += 1
	for k in NUMEROS:
		var n: int = sube[k]
		if n == 0: continue
		if k == "hp":
			u.maxhp += n
			u.hp += n
		else:
			u[k] += n
	return sube


# La clase de u trae una habilidad que se aprende antes que ninguna otra (primero) y u
# todavía no la tiene.
static func _falta_lo_primero(u: Dictionary) -> bool:
	var p = class_of(u).get("primero")
	return p != null and u.has("xp") and not u.skills.has(p)


# Las habilidades entre las que u tiene que elegir ahora; vacío si no le toca. Lo primero que
# aprende su clase (el oficio del relevo) va antes que cualquier elección, y solo. Después, de a
# dos (o tres), las de su clase; y con esas elecciones ya hechas, todas las que dejó de lado.
static func skill_options(u: Dictionary) -> Array:
	if int(u.get("pend", 0)) <= 0: return []
	if _falta_lo_primero(u): return [class_of(u).primero]
	var bifurcaciones: Array = class_of(u).get("skills", [])
	var i := int(u.picks)
	return bifurcaciones[i] if i < bifurcaciones.size() else discarded(u)


# Las que u dejó de lado al elegir otra, en el orden en que se le ofrecieron. dejo: las de su
# oficio anterior, si cambió de puesto (ver _relevar).
static func discarded(u: Dictionary) -> Array:
	var out: Array = u.get("dejo", []).filter(func(id): return not u.skills.has(id))
	var bifurcaciones: Array = class_of(u).get("skills", [])
	for i in range(mini(int(u.picks), bifurcaciones.size())):
		for id in bifurcaciones[i]:
			if not u.skills.has(id) and not out.has(id): out.append(id)
	return out


# Cuántas le quedan por aprender en total: una por cada nivel que suba.
static func left_to_learn(u: Dictionary) -> int:
	var bifurcaciones: Array = class_of(u).get("skills", [])
	var n: int = discarded(u).size() + (1 if _falta_lo_primero(u) else 0)
	for i in range(int(u.picks), bifurcaciones.size()): n += bifurcaciones[i].size()
	return n


# u se queda con la habilidad id (una de skill_options). Las que son un número más (vida,
# defensa, movimiento, velocidad) se suman acá; lo que hacen las demás está donde se usa.
static func pick_skill(s: Dictionary, u: Dictionary, id: String) -> Array:
	if not skill_options(u).has(id): return []
	# lo primero no gasta ninguna de sus elecciones, y lo que había dejado de lado, tampoco
	if not _falta_lo_primero(u) and int(u.picks) < class_of(u).get("skills", []).size(): u.picks += 1
	u.skills.append(id)
	u.pend -= 1
	if id == "oficio": _tomar_oficio(s)
	match id:
		"vigor":
			u.maxhp += 3
			u.hp += 3
		"blindaje": u.def += 2
		"zancada": u.mov += 1
		"reflejos": u.spd += 2
	return [{"t": "skill", "id": u.id, "skill": id}]


# Una partida guardada antes de que hubiera experiencia: le pone lo que falta.
static func al_dia(s: Dictionary) -> void:
	if s.has("presa") and s.get("parte", "") == "tunel":
		if int(s.presa.largo) < LARGO_PRESA: s.presa.largo = LARGO_PRESA       # antes era más corto
		_poner_presa(s)                               # y el túnel ya estaba hecho de punta a punta
	if s.has("mayor") and not s.mayor.has("cola"):
		var m = unit_by_id(s, "mayor")
		if m != null and m.alive:
			_poner_mayor(s, int(s.mayor.x), int(s.mayor.y), s.mayor.dir)
			for o in _bajo_el_cuerpo(s, m): _correr_de_lugar(s, o, [])
	for u in s.units:
		var c = Data.CLASSES.get(u.cls)
		if c == null: continue
		if u.has("skills"):
			_sin_viejas(u.skills)
			_lo_que_sabe(u)
		if u.id == "vera" and u.look == "vera" and s.get("kind", "") != "cosecha": u.look = "veraCasco"      # fuera de su sala, con casco
		if c.has("lvl") and not u.has("lvl"): u["lvl"] = int(c.lvl)
		if c.has("grow") and u.team == "player" and not u.has("xp"):
			u["xp"] = 0
			u["skills"] = []
			u["picks"] = 0
			u["pend"] = 0
			_lo_que_sabe(u)
			u["sx"] = u.x
			u["sy"] = u.y


# Habilidades que cambiaron de nombre: lo guardado antes se lleva lo que hay ahora.
const HABILIDADES_VIEJAS := {"curaLejos": "curaPropia", "plasma": "pulso", "minasExtra": "cargasExtra", "minaYPaso": "cargaYPaso", "minaAmiga": "cargaAmiga"}

static func _sin_viejas(skills: Array) -> void:
	for i in range(skills.size()):
		if HABILIDADES_VIEJAS.has(skills[i]): skills[i] = HABILIDADES_VIEJAS[skills[i]]


# Fogonazo: y queda aturdida y pierde su próximo turno (si la aturden en su propia fase,
# el aturdimiento tiene que durarle hasta la siguiente).
static func _aturdir(s: Dictionary, y: Dictionary, ev: Array) -> void:
	if y.has("coraza"): return
	var n := 2 if y.team == s.phase else 1
	if y.stun >= n: return
	y.stun = n
	ev.append({"t": "stun", "id": y.id})


# Empuje: a corre a d una casilla, en línea recta, si del otro lado hay dónde pisar.
static func _empujar(s: Dictionary, a: Dictionary, d: Dictionary, ev: Array) -> void:
	var dx: int = d.x - a.x
	var dy: int = d.y - a.y
	if absi(dx) + absi(dy) != 1 or d.has("coraza"): return
	var x: int = d.x + dx
	var y: int = d.y + dy
	if s.has("giro") and tile_at(s, x, y) == "ū" and not flies(d) and d.team != "player":
		_al_pozo(s, d, ev, Vector2i(x, y))
		return
	if not in_map(s, x, y) or not walkable(s, x, y) or not can_step(s, d.x, d.y, x, y) or unit_at(s, x, y) != null: return
	var de := [d.x, d.y]
	d.x = x
	d.y = y
	ev.append({"t": "shove", "id": d.id, "x": x, "y": y, "from": de})


# Después de atacar: quien remata y derribó a alguien ataca otra vez sin moverse (una vez
# por turno); quien golpea y se va, sigue con lo que le quedaba de movimiento.
static func _seguir(s: Dictionary, a: Dictionary, derribo: bool, ev: Array) -> void:
	if not a.alive or not a.has("xp") or s.result != null or a.get("flota", false): return
	if derribo and a.skills.has("remate") and not a.get("remato", false):
		a["remato"] = true
		a["fijo"] = true
		a.acted = false
		ev.append({"t": "again", "id": a.id, "how": "remate"})
	elif a.skills.has("golpeYFuga") and not a.get("fijo", false):
		_con_resto(s, a, ev)


# u ya actuó, pero se puede seguir moviendo con lo que le quedaba: su movimiento menos el
# camino más corto desde donde empezó el turno.
static func _con_resto(s: Dictionary, u: Dictionary, ev: Array) -> void:
	if not u.alive or s.result != null or not u.has("sx") or u.has("resto"): return      # una sola vez por turno
	var x: int = u.x
	var y: int = u.y
	u.x = u.sx
	u.y = u.sy
	var n = reachable(s, u).get(key(x, y))
	u.x = x
	u.y = y
	var queda: int = mov_of(u) - (int(n.cost) if n != null else mov_of(u))
	if queda <= 0: return
	u["resto"] = queda
	u.acted = false
	ev.append({"t": "again", "id": u.id, "how": "resto", "n": queda})


# ---------- la nave: aberturas, racha y retirada ----------
#
# Un capítulo con kind "brecha" (la sala de popa). El casco tiene aberturas (s.breaches):
# mientras una siga abierta entra enjambre por ella, y solo quien tenga seals en su clase
# (la ingeniera) la sella, desde la casilla de al lado. Cada s.gust.every turnos, al final
# del turno, sopla la racha: arrastra s.gust.drag casillas hacia la abertura abierta más
# cercana a quien no esté parado sobre rejilla (al enjambre no lo mueve), y a quien esté
# en la zona de succión (el panel liso a s.gust.reach casillas de la abertura), o el
# arrastre lo meta en ella, lo saca de la nave en esa misma racha. Se gana con todas selladas y la sala limpia. Cualquiera
# puede retirarse por las flechas: si no queda nadie adentro, la sala se da por perdida
# (result "retreat"). Si cae quien sella, su relevo (s.relief) cambia de clase y toma el
# soplete, a mitad de ritmo; sin nadie que selle hay que retirarse (flags.mustFlee). Y si
# la abertura del fondo sigue abierta al llegar el turno s.widen.turn, el casco cede: se
# ensancha a tres casillas, tira más fuerte y más lejos, y entra más enjambre (ver _widen).

static func breach_at(s: Dictionary, x: int, y: int) -> Variant:
	if not s.has("breaches"): return null
	for b in s.breaches:
		if b.x == x and b.y == y: return b
	return null


static func open_breaches(s: Dictionary) -> Array:
	var out := []
	if s.has("breaches"):
		for b in s.breaches:
			if b.open: out.append(b)
	return out


# Turnos que faltan para la racha: 0 si sopla al final de este turno. -1 si ya no sopla.
static func gust_in(s: Dictionary) -> int:
	if not s.has("gust") or open_breaches(s).is_empty(): return -1
	var e: int = s.gust.every
	return (e - (s.turn % e)) % e


# Cuántos turnos faltan para que el casco ceda y la abertura del fondo se ensanche (ver
# s.widen), o -1 si no va a pasar: ya cedió, o esa abertura ya está sellada.
static func widen_in(s: Dictionary) -> int:
	if not s.has("widen") or s.flags.get("widened", false): return -1
	if not s.breaches[int(s.widen.breach)].open: return -1
	return maxi(0, int(s.widen.turn) - int(s.turn))


# El casco cede: las casillas de s.widen.add pasan a ser aberturas (con el doble de pasadas
# si quien sella es el relevo) y con la del fondo forman un solo boquete, que tira más fuerte
# y desde más lejos. Por cada casilla nueva entra un s.widen.arrive, y sube el tope de
# bichos en la sala.
static func _widen(s: Dictionary, ev: Array) -> void:
	if widen_in(s) != 0: return
	s.flags["widened"] = true
	_contar(s, "boquete", 1)
	var w: Dictionary = s.widen
	var boquete := [s.breaches[int(w.breach)]]
	var nuevas := []
	for a in w.add:
		if tile_at(s, int(a.x), int(a.y)) == "B": continue
		s.tiles[int(a.y)][int(a.x)] = "B"
		var need := int(a.get("need", 1)) * (2 if lento(s) else 1)
		var b := {"id": s.breaches.size(), "x": int(a.x), "y": int(a.y), "need": need, "done": 0, "open": true}
		s.breaches.append(b)
		boquete.append(b)
		nuevas.append([int(a.x), int(a.y)])
	for b in boquete:
		if w.has("drag"): b["drag"] = int(w.drag)
		if w.has("reach"): b["reach"] = int(w.reach)
	s.spawn.max = int(w.get("max", s.spawn.max))
	ev.append({"t": "widen", "tiles": nuevas, "breach": int(w.breach)})
	if not w.has("arrive"): return
	for b in boquete.slice(1):                              # uno por cada casilla nueva
		var p = _free_near(s, b)
		if p == null: continue
		s.born += 1
		var u := _make_unit({"cls": w.arrive, "team": "enemy", "x": p[0], "y": p[1], "ai": "hunt"}, 0)
		u.id = "%s_n%d" % [w.arrive, s.born]
		u.dir = [_sign(p[0] - b.x), _sign(p[1] - b.y) if p[0] == b.x else 0]
		s.units.append(u)
		ev.append({"t": "spawn", "id": u.id, "x": p[0], "y": p[1], "breach": b.id})


static func has_grip(s: Dictionary, x: int, y: int) -> bool:
	return Data.GRIP.has(tile_at(s, x, y))


# La abertura abierta más cercana a (x, y), o null.
# Desde cuántas casillas saca de la nave la abertura b, y cuántas arrastra la racha hacia
# ella: lo de s.gust, salvo que la abertura traiga lo suyo (el boquete ensanchado tira más).
static func reach_of(s: Dictionary, b: Dictionary) -> int:
	return int(b.get("reach", s.gust.get("reach", 2)))


static func drag_of(s: Dictionary, b: Dictionary) -> int:
	return int(b.get("drag", s.gust.drag))


static func nearest_breach(s: Dictionary, x: int, y: int) -> Variant:
	var best = null
	var bd := 0
	for b in s.breaches:
		if not b.open: continue
		var d := absi(b.x - x) + absi(b.y - y)
		if best == null or d < bd:
			best = b
			bd = d
	return best


# Un paso del tirón hacia la abertura b desde (x, y): [x, y] de la casilla siguiente, o
# null si no hay por dónde. Con u, las casillas ocupadas por otras unidades no valen.
static func _pull_step(s: Dictionary, b: Dictionary, x: int, y: int, u = null) -> Variant:
	var dx: int = b.x - x
	var dy: int = b.y - y
	var pasos := []
	if absi(dx) >= absi(dy):
		if dx != 0: pasos.append([_sign(dx), 0])
		if dy != 0: pasos.append([0, _sign(dy)])
	else:
		pasos.append([0, _sign(dy)])
		if dx != 0: pasos.append([_sign(dx), 0])
	for p in pasos:
		var nx: int = x + p[0]
		var ny: int = y + p[1]
		if not can_step(s, x, y, nx, ny): continue
		if u != null:
			var o = unit_at(s, nx, ny)
			if o != null and not is_same(o, u): continue
		return [nx, ny]
	return null


# La zona de succión: la abertura abierta que se lleva a quien termine el turno en
# (x, y) cuando sopla la racha, o null. Son las casillas sin rejilla desde las que el tirón
# alcanza la abertura; no cuenta quién haya en el camino (un bicho en medio no salva).
static func suction_at(s: Dictionary, x: int, y: int) -> Variant:
	if not s.has("gust") or has_grip(s, x, y) or not walkable(s, x, y): return null
	var b = nearest_breach(s, x, y)
	if b == null: return null
	for i in range(reach_of(s, b)):
		if absi(b.x - x) + absi(b.y - y) == 1: return b
		var p = _pull_step(s, b, x, y)
		if p == null: return null
		x = p[0]
		y = p[1]
	return null


# Todas las casillas de la zona de succión: lista de [x, y].
static func suction_tiles(s: Dictionary) -> Array:
	var out := []
	if not s.has("gust"): return out
	for b in s.breaches:
		if not b.open: continue
		var r := reach_of(s, b)
		for y in range(b.y - r, b.y + r + 1):
			for x in range(b.x - r, b.x + r + 1):
				if suction_at(s, x, y) != null: out.append([x, y])
	return out


# A dónde iría a parar u si la racha soplara ahora y estuviera en (x, y) (sin x e y, donde
# está): { x, y, out, breach }, o null si no la mueve (está sobre rejilla, es del enjambre
# o no queda ninguna abertura abierta). La arrastra hasta s.gust.drag casillas hacia la
# abertura más cercana, mientras haya por dónde (otra unidad en el camino la frena). out:
# estaba en la zona de succión, o el arrastre la mete en ella, y sale despedida de la nave
# en esa misma racha. Con libre, como si nadie estorbara en el camino: lo que pasaría si
# quienes hoy la frenan se corren antes de que sople.
static func gust_pull(s: Dictionary, u: Dictionary, x0 = null, y0 = null, libre: bool = false) -> Variant:
	if x0 == null: x0 = u.x
	if y0 == null: y0 = u.y
	if not s.has("gust") or u.team == "enemy" or has_grip(s, x0, y0): return null
	var b = suction_at(s, x0, y0)
	if b != null: return {"x": b.x, "y": b.y, "out": true, "breach": b.id}
	b = nearest_breach(s, x0, y0)
	if b == null: return null
	var x: int = x0
	var y: int = y0
	for i in range(drag_of(s, b)):
		if absi(b.x - x) + absi(b.y - y) == 1: break
		var p = _pull_step(s, b, x, y, null if libre else u)
		if p == null: break
		x = p[0]
		y = p[1]
		var z = suction_at(s, x, y)
		if z != null: return {"x": z.x, "y": z.y, "out": true, "breach": z.id}
	if x == x0 and y == y0: return null
	return {"x": x, "y": y, "out": false, "breach": b.id}


static func _gust(s: Dictionary, ev: Array) -> void:
	if open_breaches(s).is_empty(): return
	var lista := []
	for u in s.units:
		if on_map(u) and u.team != "enemy" and not has_grip(s, u.x, u.y): lista.append(u)
	# primero los que están más cerca de su abertura, para que dejen sitio a los de atrás
	stable_sort(lista, func(a, b):
		var ba = nearest_breach(s, a.x, a.y)
		var bb = nearest_breach(s, b.x, b.y)
		return (absi(ba.x - a.x) + absi(ba.y - a.y)) - (absi(bb.x - b.x) + absi(bb.y - b.y)))
	ev.append({"t": "gust"})
	for u in lista:
		if s.result != null: break
		var p = gust_pull(s, u)
		if p == null: continue
		ev.append({"t": "drag", "id": u.id, "from": [u.x, u.y], "to": [p.x, p.y], "out": p.out, "breach": p.breach})
		if p.out:
			_kill(s, u, ev, "void")
		else:
			u.x = p.x
			u.y = p.y


# Una casilla libre para el que entra por la abertura b: la de adelante o, si está
# ocupada, alguna pegada a esa.
static func _free_near(s: Dictionary, b: Dictionary) -> Variant:
	var frente := []
	for j in range(4):
		var x: int = b.x + DIR_X[j]
		var y: int = b.y + DIR_Y[j]
		if walkable(s, x, y): frente.append([x, y])
	for p in frente:
		if unit_at(s, p[0], p[1]) == null: return p
	for p in frente:
		for j in range(4):
			var x: int = p[0] + DIR_X[j]
			var y: int = p[1] + DIR_Y[j]
			if can_step(s, p[0], p[1], x, y) and unit_at(s, x, y) == null: return [x, y]
	return null


# Cuántos turnos faltan para que entre un bicho por la abertura b: 0 si entra al final de
# este turno. -1 si está sellada.
static func spawn_in(s: Dictionary, b: Dictionary) -> int:
	if not b.open: return -1
	var e: int = s.spawn.every
	return (e - ((s.turn + int(b.id)) % e)) % e


static func _spawn(s: Dictionary, ev: Array) -> void:
	var sp: Dictionary = s.spawn
	var vivos := 0
	for u in s.units:
		if u.team == "enemy" and on_map(u): vivos += 1
	for b in s.breaches:
		if spawn_in(s, b) != 0: continue
		if vivos >= int(sp.max): break
		var p = _free_near(s, b)
		if p == null: continue
		s.born += 1
		var u := _make_unit({"cls": sp.cls, "team": "enemy", "x": p[0], "y": p[1], "ai": "hunt"}, 0)
		u.id = "%s_n%d" % [sp.cls, s.born]
		u.dir = [_sign(p[0] - b.x), _sign(p[1] - b.y) if p[0] == b.x else 0]
		s.units.append(u)
		vivos += 1
		ev.append({"t": "spawn", "id": u.id, "x": p[0], "y": p[1], "breach": b.id})


# La ingeniera suelda la abertura b (una de commands_at().seal).
static func act_seal(s: Dictionary, u: Dictionary, b: Dictionary) -> Array:
	if int(s.flags.get("chapas", 0)) > 0 and int(b.need) - int(b.done) > 1:
		b.done = int(b.need) - 1                  # una chapa de parche: lo que falte, de una vez
		s.flags.chapas = int(s.flags.chapas) - 1
	b.done += 1
	face(u, b.x, b.y)
	u.acted = true
	if b.done >= b.need:
		b.open = false
		b["sealed"] = true
		s.tiles[b.y][b.x] = b.get("shut", "b")
	var ev := [{"t": "seal", "id": b.id, "x": b.x, "y": b.y, "by": u.id, "done": b.done, "need": b.need, "closed": not b.open}]
	_cede_la_chapa(s, b, ev)
	_check_result(s, ev)
	gain_xp(s, u, XP_OBJETIVO, ev)
	return ev


# Sin nadie que selle, el relevo (s.relief: quién, y a qué clase pasa) deja su arma y toma
# el soplete. Le lleva el doble: lo que falta de cada abertura cuenta dos veces. Es una
# sola vez: si cae también el relevo, no hay otro. Devuelve al relevo, o null.
static func _relevar(s: Dictionary, ev: Array) -> Variant:
	if not s.has("relief") or s.flags.get("relief", false): return null
	var r = unit_by_id(s, s.relief.id)
	if r == null or not r.alive or r.team == "enemy": return null
	s.flags["relief"] = true
	if r.has("skills"): r.dejo = discarded(r)  # lo que no eligió en su oficio anterior se le vuelve a ofrecer
	r.cls = s.relief.cls
	r.weapon = Data.CLASSES[r.cls].weapon
	if _sabe(r, "oficio"): s.flags["oficio"] = true
	if lento(s):
		for b in s.breaches:
			if b.open:
				b.need = int(b.need) * 2
				b.done = int(b.done) * 2
	ev.append({"t": "relief", "id": r.id, "cls": r.cls})
	return r


# El otro relevo: el de la operadora de radio (s.stand: a quién reemplaza, quién la
# reemplaza y en qué clase). Si Clara está muerta, Vera, que no peleaba, se hace cargo de su
# proyector y desde entonces es una más de la tripulación. Entra en (x, y), o al lado, y
# puede hacerlo en medio de un capítulo; donde stand no trae una casilla (la cosecha: ahí
# sostiene la compuerta), lo toma al terminar (ver legado). Es una sola vez. Devuelve a
# quien entra, o null.
static func _suplir(s: Dictionary, ev: Array) -> Variant:
	if not s.has("stand") or not s.stand.has("x"): return null
	if not hace_falta_suplir(s): return null
	var p = _lugar_cerca(s, int(s.stand.x), int(s.stand.y))
	if p == null: return null
	var u := _suplente(s)
	u.x = p[0]
	u.y = p[1]
	u.home = [u.x, u.y]
	u["sx"] = u.x
	u["sy"] = u.y
	if int(s.stand.get("adre", 0)) > 0: u["adre"] = int(s.stand.adre)
	if s.has("racion"): _servir(u, str(s.racion))
	s.units.append(u)
	ev.append({"t": "stand", "id": u.id, "cls": u.cls, "x": u.x, "y": u.y})
	return u


# ¿murió la operadora y todavía nadie tomó su puesto?
static func hace_falta_suplir(s: Dictionary) -> bool:
	return s.has("stand") and unit_by_id(s, s.stand.id) == null and murio(s, str(s.stand.de)) and not murio(s, str(s.stand.id))


# Quien toma el puesto, con lo que traiga del capítulo anterior si ya lo tenía.
static func _suplente(s: Dictionary) -> Dictionary:
	var r: Dictionary = s.stand
	var u := _make_unit({"id": r.id, "name": r.name, "look": r.get("look", r.id), "cls": r.cls, "team": "player", "x": 0, "y": 0}, 0)
	_heredar(u, s.get("legado", {}).get("tripulacion", {}).get(r.id))
	_recordar_ficha(s, u)
	return u


# (x, y) si está libre o, si no, la casilla libre más cercana a la que se llegue caminando.
static func _lugar_cerca(s: Dictionary, x: int, y: int) -> Variant:
	var cola := [[x, y]]
	var vistas := {key(x, y): true}
	while not cola.is_empty():
		var p: Array = cola.pop_front()
		if unit_at(s, p[0], p[1]) == null: return p
		for j in range(4):
			var nx: int = p[0] + DIR_X[j]
			var ny: int = p[1] + DIR_Y[j]
			if vistas.has(key(nx, ny)) or not can_step(s, p[0], p[1], nx, ny): continue
			vistas[key(nx, ny)] = true
			cola.append([nx, ny])
	return null


# Si ese tripulante murió: cayó, antes o en este capítulo, o se rompió la cápsula donde
# dormía. Quien sigue dormido en su cuna (o en una cápsula entera) no está, pero no murió.
static func murio(s: Dictionary, id: String) -> bool:
	for c in s.get("legado", {}).get("caidos", []):
		if str(c.id) == id and not c.get("dormido", false): return true
	for u in s.units:
		if u.has("cosa"):
			if not u.alive and u.has("wakes") and str(u.wakes.id) == id: return true
		elif str(u.id) == id and u.team != "enemy" and ((not u.alive and not u.get("caido", false)) or u.get("ejecutado", false)): return true
	return false


# Quien suelda es el relevo y todavía no aprendió el oficio: todo le lleva el doble. (En el
# casco no: ahí cada soldadura vale una, suelde quien suelde.)
static func lento(s: Dictionary) -> bool:
	return not s.has("empujon") and s.flags.get("relief", false) and not s.flags.get("oficio", false)


# El relevo aprende el oficio: lo que falte de cada abertura deja de contar doble.
static func _tomar_oficio(s: Dictionary) -> void:
	if not lento(s):
		s.flags["oficio"] = true
		return
	s.flags["oficio"] = true
	for b in s.get("breaches", []):
		if not b.open: continue
		@warning_ignore("integer_division")
		b.need = maxi(1, (int(b.need) + 1) / 2)
		@warning_ignore("integer_division")
		b.done = mini(int(b.need) - 1, (int(b.done) + 1) / 2)


static func _check_brecha(s: Dictionary, ev: Array) -> void:
	var adentro := 0                          # tripulantes en pie en el mapa
	var afuera := 0                           # los que ya se retiraron
	var sella := false                        # queda adentro quien selle
	var ingeniera := false                    # sigue viva, adentro o afuera
	var bichos := 0
	for u in s.units:
		if not u.alive: continue
		if u.team == "enemy":
			if not u.escaped: bichos += 1
			continue
		var puede: bool = class_of(u).get("seals", false)
		if puede: ingeniera = true
		if u.escaped: afuera += 1
		else:
			adentro += 1
			if puede: sella = true
	if not ingeniera:
		var r = _relevar(s, ev)
		if r != null:
			ingeniera = true
			if not r.escaped: sella = true
	var abiertas := open_breaches(s).size()
	var result = null
	var reason = null
	if abiertas == 0 and bichos == 0 and adentro + afuera > 0:
		result = "victory"
		reason = "sala"
	elif adentro == 0:
		if afuera > 0:
			result = "retreat"
			reason = "retirada" if ingeniera else "sin_ingeniera"
		else:
			result = "defeat"
			reason = "todos"
	elif abiertas > 0 and not sella and not s.flags.get("mustFlee", false):
		s.flags["mustFlee"] = true            # sin quien selle, solo queda retirarse
		ev.append({"t": "must_flee"})
	if result != null:
		s.result = result
		s.reason = reason
		ev.append({"t": "result", "result": result, "reason": reason})


# ---------- la nave: el deshielo ----------
#
# Un capítulo con kind "deshielo" (la sala de relevo). Hay cápsulas de sueño en deshielo:
# cada una es una cosa con vida (clase capsula, u.cosa), del lado de la tripulación, que no
# se mueve y por cuya casilla no pasa nadie; quien cura (la médica) la repara igual que a un
# compañero. El deshielo dura s.thaw.turns
# turnos. Mientras dura, por los conductos (s.breaches, que acá no son tajos del casco) sale
# enjambre: cada conducto abierto suelta lo que dice su cls, uno cada every turnos desde el
# turno first, al final del turno. Los roedores (ai "roe") no pelean: van derecho a la
# cápsula más cercana y la muerden; el resto caza a la tripulación y a las cápsulas no las
# toca. Quien tenga seals suelda un conducto desde la casilla de al lado y por ahí no sale
# nada más; el registro del piso (floor) no suelta nada hasta que lo revienta un perforador
# al final del turno burst, salvo que ya esté soldado (warn: desde qué turno se avisa). La
# sala está a oscuras (dark) y, lejos de la tarima, la tripulación apunta peor (gloom: ver
# gloom_at). Al terminar el último turno del
# deshielo las cápsulas que sigan enteras se abren (ver _despertar): quien dormía adentro
# pasa a ser de la tripulación, y ya no entra más enjambre. Se gana con el deshielo
# terminado y la sala limpia. De esta sala no hay retirada (el mapa no tiene salida): si se
# rompen todas las cápsulas, quien siga en pie sale corriendo (evento "flee"), la sala se da
# por perdida (result "retreat", reason "capsulas"), el capitán pierde prestigio y la
# campaña sigue. Quien dormía en una cápsula que se rompe muere en pleno deshielo: es una
# baja definitiva. Los que siguen en las cunas frías (sleepers) no corren peligro, pero si
# la sala se pierde quedan adentro: el legado los anota como dormidos (ver legado), y un
# capítulo posterior podrá ir a buscarlos.

static func _crear_deshielo(s: Dictionary, chapter: Dictionary) -> void:
	s["kind"] = "deshielo"
	s["alturas"] = true
	if chapter.get("dark", false): s["dark"] = true   # la sala está a oscuras
	if chapter.has("gloom"):                          # y lejos de la tarima se apunta peor (ver gloom_at)
		var g: Dictionary = Data.ints(chapter.gloom.duplicate(true))
		var x0 := 9999
		var y0 := 9999
		var x1 := -1
		var y1 := -1
		for y in range(s.h):
			for x in range(s.w):
				if s.tiles[y][x] in ["T", "P"]:
					x0 = mini(x0, x)
					y0 = mini(y0, y)
					x1 = maxi(x1, x)
					y1 = maxi(y1, y)
		if x1 >= 0:
			g["x0"] = x0
			g["y0"] = y0
			g["x1"] = x1
			g["y1"] = y1
			s["gloom"] = g
	var lista := []
	for i in range(chapter.breaches.size()):
		var b: Dictionary = chapter.breaches[i]
		var piso: bool = b.get("floor", false)
		lista.append({"id": i, "x": int(b.x), "y": int(b.y), "need": int(b.get("need", 1)), "done": 0, "open": true,
			"shut": "Z" if piso else "v", "cls": b.get("cls", ["cortador"]).duplicate(), "first": int(b.get("first", 1)),
			"every": int(b.get("every", 2)), "floor": piso, "burst": int(b.get("burst", 0)), "leash": int(b.get("leash", 0)), "out": 0,
			"warn": int(b.get("warn", maxi(1, int(b.get("burst", 0)) - 1))), "sense": str(b.get("sense", ""))})
	s["breaches"] = lista
	s["spawn"] = Data.ints(chapter.get("spawn", {"max": 12}).duplicate(true))
	s["thaw"] = Data.ints(chapter.get("thaw", {"turns": 8}).duplicate(true))
	s["born"] = 0
	if chapter.has("relief"): s["relief"] = chapter.relief.duplicate(true)
	s["sleepers"] = chapter.get("sleepers", []).duplicate(true)      # los de las cunas frías
	s["camas"] = []                                                  # de quién es cada cuna: { id, x, y } (la cabecera)
	for p in chapter.get("pods", []) + s.sleepers:                   # (las de siempre: ahí están todas las de la sala)
		if p.has("cuna"): s.camas.append({"id": str(p.wakes.id if p.has("wakes") else p.id), "x": int(p.cuna[0][0]), "y": int(p.cuna[0][1])})
	s["decisiones"] = {}
	_traer_capsulas(s, chapter, int(s.thaw.get("pods", 2)))       # el protocolo
	var miran := {}                               # cada uno mira hacia su punta de la sala (dir, en el mapa)
	for d in chapter.units:
		if d.has("id") and d.has("dir"): miran[d.id] = [int(d.dir[0]), int(d.dir[1])]
	for u in s.units:
		if u.team == "player": u.dir = miran.get(u.id, [0, -1])
	_revisar_soplete(s)
	_abrir_cuaderno(s)


# ---------- el cuaderno de Noemí ----------
#
# La médica durmió a casi todos los que están en el hielo, y anotaba a cada uno. Si muere en la
# sala de popa, los que quedan abren su cuaderno y encuentran a Amparo, que no está en la lista
# de a bordo. Si el capitán vive, le preguntan si hay alguien más fuera de la lista, y contesta
# que no: en el capítulo 7 aparece Lucio, y todos se enteran de que mintió (s.cuaderno pasa al
# legado). Solo cuenta mientras siga vivo alguno de los que lo leyeron.

const LEYERON := ["ibarra", "maidana", "greta", "nico"]

static func _abrir_cuaderno(s: Dictionary) -> void:
	if murio(s, "noemi") and LEYERON.any(func(id): return alive_id(s, id)): s["cuaderno"] = {"mintio": alive_id(s, CAPITAN)}


# ¿Sigue ahí alguien que leyó el cuaderno? (Una partida guardada de antes no lo anotó: se sabe
# porque Amparo ya anda con el botiquín.)
static func notebook(s: Dictionary) -> bool:
	if not LEYERON.any(func(id): return alive_id(s, id)): return false
	var l: Dictionary = s.get("legado", {})
	return l.has("cuaderno") or l.get("tripulacion", {}).get("amparo", {}).get("cls", "") == "socorrista"


static func lied_to(s: Dictionary) -> bool:
	return notebook(s) and s.get("legado", {}).get("cuaderno", {}).get("mintio", false) and alive_id(s, CAPITAN)


# ¿id está despierto y vivo, en el mapa o en el puente? Y cuántos son. Quien habla sin ser una
# pieza (Vera) no cuenta.
static func alive_id(s: Dictionary, id: String) -> bool:
	return (s.units + s.get("arriba", [])).any(func(u): return u.team in ["player", "rival"] and (u.alive or u.get("caido", false)) and not u.has("cosa") and str(u.id) == id)


static func awake(s: Dictionary) -> int:
	return (s.units + s.get("arriba", [])).filter(func(u): return u.team in ["player", "rival"] and (u.alive or u.get("caido", false)) and not u.has("cosa")).size()


# ---------- las decisiones ----------
#
# Antes de que empiece el deshielo, quien manda puede apartarse del protocolo. El guion
# del capítulo lo pregunta (una línea con elige, ver main.gd) y decidir() deja la partida
# como quedó decidido; s.decisiones guarda qué se eligió (clave -> valor).
#   capsulas   cuántas se traen a la tarima, en el orden del mapa (pods):
#              1 (solo la primera: menos que cuidar, menos calor que atraiga al enjambre y
#              menos manos al final), 2 (el protocolo) o 3 (todas). La que no se trae sigue
#              en su cuna fría (s.sleepers): no corre peligro y, si la sala se pierde, queda
#              adentro como los demás dormidos.
#   deshielo   "normal" o "corto": el ciclo cortado antes de tiempo (thaw.corto) dura menos
#              turnos, pero quien despierta de él pierde merma % de cada número (uno, como
#              mínimo), para toda la campaña, y queda marcado con debil.

static func decidir(s: Dictionary, chapter: Dictionary, clave: String, valor) -> void:
	if not s.has("decisiones"): s["decisiones"] = {}
	s.decisiones[clave] = valor
	if clave == "capsulas": _traer_capsulas(s, chapter, int(valor))
	elif clave == "tarjeta":                      # lo que hace la ingeniera al ver la tarjeta (ver «el descanso»)
		if str(valor) == "calla": s.flags["sigue"] = true
		else: _revocar(s)
		var c: Dictionary = s.get("card", {}).get(str(valor), {})
		_sumar_lealtad(s, c.get("lealtad", {}), str(c.get("por", "")))
	elif clave == "juicio": _juzgar(s, str(valor))
	elif clave == "racion": _repartir_racion(s, str(valor))
	elif clave == "carro": _subir_al_carro(s, valor)
	elif clave == "parejas": set_pairs(s, parse_pairs(str(valor)))
	elif clave == "bajan": set_down(s, str(valor).split(",", false))
	elif clave == "respuesta" and s.get("kind") == "motin": _contesta(s, str(valor))
	elif clave == "destino" and s.get("kind") == "motin": _sentencia(s, str(valor))
	elif s.has("respuestas") and s.respuestas.has(clave): _responder(s, clave, str(valor))
	elif clave == "deshielo" and s.has("thaw"):
		var corto = s.thaw.get("corto")
		if str(valor) == "corto" and corto is Dictionary:
			s.thaw.turns = int(corto.turns)
			s.thaw["merma"] = int(corto.get("merma", 25))
		else:
			s.thaw.turns = int(chapter.get("thaw", {}).get("turns", s.thaw.turns))
			s.thaw.erase("merma")


# Las cápsulas que se pueden traer en esta partida, en orden: las del mapa (pods) o, si alguien
# de pods_sin no llegó vivo a este capítulo, las que se traen sin esa persona.
static func pod_defs(s: Dictionary, chapter: Dictionary) -> Array:
	var otras: Dictionary = chapter.get("pods_sin", {})
	for id in otras:
		if s.get("legado", {}).get("caidos", []).any(func(c): return str(c.id) == str(id)): return otras[id]
	return chapter.get("pods", [])


# Deja en la tarima las n primeras cápsulas, en el orden del mapa, y las demás en su cuna.
static func _traer_capsulas(s: Dictionary, chapter: Dictionary, n: int) -> void:
	var pods := pod_defs(s, chapter)
	for i in range(pods.size()):
		if i < n: _poner_capsula(s, pods[i])
		else: _sacar_capsula(s, pods[i])


# Cuántas cápsulas se trajeron a la tarima (sigan enteras, rotas o ya abiertas).
static func pods_brought(s: Dictionary) -> int:
	var n := 0
	for u in s.units:
		if u.has("cosa"): n += 1
	return n


# El enjambre viene al calor de las cápsulas: ¿hay tan pocas en la tarima (spawn.calor:
# capsulas o menos) que la sala entibia menos?
static func cool(s: Dictionary) -> bool:
	var c = s.get("spawn", {}).get("calor")
	return c is Dictionary and pods_brought(s) <= int(c.get("capsulas", 0))


# Cada cuántos turnos suelta algo el conducto b. Con la sala menos tibia (cool), los que
# sueltan alguna de las clases de calor.cls tardan más: lento veces, y mas turnos encima.
static func every_of(s: Dictionary, b: Dictionary) -> int:
	var e: int = maxi(1, int(b.every))
	if not cool(s): return e
	var c: Dictionary = s.spawn.calor
	if c.has("cls") and not b.get("cls", []).any(func(k): return c.cls.has(k)): return e
	return e * maxi(1, int(c.get("lento", 1))) + int(c.get("mas", 0))


# Trae a la tarima la cápsula p (del mapa): la para en su muelle, deja vacía su cuna y
# corre a quien estuviera parado ahí. No hace nada si ya está, o si quien duerme adentro
# ya cayó antes.
static func _poner_capsula(s: Dictionary, p: Dictionary) -> void:
	if unit_by_id(s, p.id) != null: return
	if s.has("legado"):
		for c in s.legado.caidos:
			if c.id == p.wakes.id: return
	var x := int(p.x)
	var y := int(p.y)
	var estaba = unit_at(s, x, y)
	s.tiles[y][x] = "P"
	var u := _make_unit({"cls": "capsula", "team": "ally", "id": p.id, "name": p.name, "x": x, "y": y, "look": "capsula"}, 0)
	u["wakes"] = p.wakes.duplicate(true)
	s.units.append(u)
	for c in p.get("cuna", []): s.tiles[int(c[1])][int(c[0])] = "K"
	s["sleepers"] = s.get("sleepers", []).filter(func(d): return d.id != p.wakes.id)
	if estaba != null: _correr(s, estaba)


# Deja en su cuna la cápsula p (y la saca de la tarima, si estaba): quien duerme adentro
# sigue frío, con los demás. No hace nada si ya cayó antes.
static func _sacar_capsula(s: Dictionary, p: Dictionary) -> void:
	if s.has("legado"):
		for c in s.legado.caidos:
			if c.id == p.wakes.id: return
	var u = unit_by_id(s, p.id)
	if u != null: s.units.erase(u)
	for c in p.get("cuna", []): s.tiles[int(c[1])][int(c[0])] = "Q"
	if p.get("abajo", false): return                 # no duerme en esta sala: sigue en la cubierta de carga
	if not s.get("sleepers", []).any(func(d): return d.id == p.wakes.id):
		s.sleepers.append({"id": p.wakes.id, "name": p.wakes.name})


# Le hace lugar a lo que acaba de ocupar la casilla de u: u pasa a la casilla libre que le
# quede más cerca, de preferencia hacia donde mira.
static func _correr(s: Dictionary, u: Dictionary) -> void:
	var mejor = null
	var puntos := 0
	for n in reachable(s, u, {}, 6).values():
		if (n.x == u.x and n.y == u.y) or unit_at(s, n.x, n.y) != null: continue
		var p: int = int(n.cost) * 4 + (0 if n.x == u.x + int(u.dir[0]) and n.y == u.y + int(u.dir[1]) else 1) + (0 if n.x == u.x else 1)
		if mejor == null or p < puntos:
			mejor = n
			puntos = p
	if mejor != null:
		u.x = mejor.x
		u.y = mejor.y


# La penumbra: cuánta puntería pierde un tripulante que ataca parado en (x, y) mientras la
# sala sigue a oscuras. La luz es la de la tarima de deshielo (s.gloom: su rectángulo): a
# free casillas o menos no se pierde nada; de ahí, per puntos por casilla, hasta max.
static func gloom_at(s: Dictionary, x: int, y: int) -> int:
	if not s.has("gloom") or s.flags.get("thawed", false): return 0
	var g: Dictionary = s.gloom
	var dx: int = maxi(0, maxi(int(g.x0) - x, x - int(g.x1)))
	var dy: int = maxi(0, maxi(int(g.y0) - y, y - int(g.y1)))
	return mini(int(g.get("max", 30)), maxi(0, maxi(dx, dy) - int(g.get("free", 2))) * int(g.get("per", 6)))


# Las cápsulas que siguen enteras y sin abrir.
static func pods(s: Dictionary) -> Array:
	var out := []
	for u in s.units:
		if u.has("cosa") and u.alive and not u.escaped: out.append(u)
	return out


# Turnos que le quedan al deshielo contando este: 1 si termina al final de este turno. 0 si
# ya terminó (o el capítulo no tiene).
static func thaw_in(s: Dictionary) -> int:
	if not s.has("thaw") or s.flags.get("thawed", false): return 0
	return maxi(1, int(s.thaw.turns) - int(s.turn) + 1)


# Cuántas aberturas o conductos quedaron soldados.
static func sealed_count(s: Dictionary) -> int:
	var n := 0
	for b in s.get("breaches", []):
		if b.get("sealed", false) or (not b.open and not b.has("cls")): n += 1
	return n


# Cuántos turnos faltan para que salga algo por el conducto b: 0 si sale al final de este
# turno. -1 si por ahí ya no sale nada: está soldado, ya reventó o se termina antes el deshielo.
static func entry_in(s: Dictionary, b: Dictionary) -> int:
	if s.get("kind") == "descanso": return _entrada_del_descanso(s, b)
	if not b.open or s.flags.get("thawed", false) or not s.has("thaw"): return -1
	var ultimo: int = int(s.thaw.turns) - 1       # al final del último turno se abren las cápsulas: ya no entra nada
	var t: int = s.turn
	if int(b.burst) > 0:
		return int(b.burst) - t if t <= int(b.burst) and int(b.burst) <= ultimo else -1
	var e: int = every_of(s, b)                   # con poco calor en la tarima, sale menos
	var cuando: int = maxi(t, int(b.first))
	cuando += (e - ((cuando - int(b.first)) % e)) % e
	return cuando - t if cuando <= ultimo else -1


# Qué sale la próxima vez por el conducto b.
static func entry_class(b: Dictionary) -> String:
	var cls: Array = b.cls
	return cls[int(b.out) % cls.size()]


static func _entrar(s: Dictionary, b: Dictionary, p: Array, ev: Array) -> void:
	var cls := entry_class(b)
	b.out = int(b.out) + 1
	s.born += 1
	var u := _make_unit({"cls": cls, "team": "enemy", "x": p[0], "y": p[1], "ai": "roe" if cls == "roedor" else "hunt"}, 0)
	u.id = "%s_n%d" % [cls, s.born]
	u.dir = [_sign(p[0] - b.x), _sign(p[1] - b.y) if p[0] == b.x else 0]
	if int(b.get("leash", 0)) > 0:                # el que sale se queda cerca de su boca
		u.ai = "lair"
		u.leash = int(b.leash)
		u.home = [b.x, b.y]
	s.units.append(u)
	ev.append({"t": "spawn", "id": u.id, "x": p[0], "y": p[1], "breach": b.id})


# Lo que sale por los conductos al final del turno.
static func _entradas(s: Dictionary, ev: Array) -> void:
	var vivos := 0
	var abajo := 0                                # el pasillo de servicio lleva su propia cuenta
	for u in s.units:
		if u.team == "enemy" and on_map(u):
			if in_service(s, u.y): abajo += 1
			else: vivos += 1
	for b in s.breaches:
		if entry_in(s, b) != 0: continue
		var p = _free_near(s, b)
		if int(b.burst) > 0:
			if p == null:                         # con todo ocupado alrededor, empuja un turno más
				b.burst = int(b.burst) + 1
				continue
			b.open = false                        # la tapa revienta: ya no hay qué soldar
			b["burst_done"] = true
			s.tiles[b.y][b.x] = "O"
			ev.append({"t": "burst", "id": b.id, "x": b.x, "y": b.y})
			_entrar(s, b, p, ev)
			vivos += 1
			continue
		if p == null: continue
		if in_service(s, b.y):
			if abajo >= int(s.spawn.get("servicio", s.spawn.max)): continue
			abajo += 1
		else:
			if vivos >= int(s.spawn.max): continue
			vivos += 1
		_entrar(s, b, p, ev)


# Termina el deshielo: cada cápsula entera se abre y quien dormía adentro queda parado en
# su muelle, listo para pelear en el turno que empieza.
static func _despertar(s: Dictionary, ev: Array) -> void:
	s.flags["thawed"] = true
	for pod in pods(s):
		pod.escaped = true                        # sale del tablero sin caer
		var w: Dictionary = pod.wakes
		var u := _make_unit({"cls": w.cls, "team": "player", "id": w.id, "name": w.name, "look": w.get("look", w.cls), "x": pod.x, "y": pod.y}, 0)
		if s.flags.get("adrenalina", false): u["adre"] = 1
		_recordar_ficha(s, u)
		var merma: int = int(s.thaw.get("merma", 0))
		if merma > 0 and not u.get("debil", false):      # el ciclo cortado antes de tiempo: despierta, pero a medias
			for k in ["maxhp", "str", "skl", "spd", "def"]:
				@warning_ignore("integer_division")
				u[k] = maxi(1, int(u[k]) - maxi(1, (int(u[k]) * merma + 99) / 100))
			u.hp = u.maxhp
			u["debil"] = true
		pod.erase("burbuja")
		s.units.append(u)
		ev.append({"t": "wake", "pod": pod.id, "id": u.id, "x": u.x, "y": u.y, "debil": merma > 0})
	ev.append({"t": "thawed"})


static func _fin_de_fase_deshielo(s: Dictionary, ev: Array) -> Array:
	if s.phase != "enemy":
		start_phase(s, "enemy")
		ev.append({"t": "phase", "team": "enemy"})
		return ev
	if not s.flags.get("thawed", false):
		if int(s.turn) >= int(s.thaw.turns): _despertar(s, ev)
		else: _entradas(s, ev)
	_check_result(s, ev)
	if s.result != null: return ev
	s.turn += 1
	ev.append({"t": "turn", "n": s.turn})
	var arranque := []
	start_phase(s, "player", arranque)
	ev.append({"t": "phase", "team": "player"})
	ev.append_array(arranque)
	return ev


static func _check_deshielo(s: Dictionary, ev: Array) -> void:
	var adentro := 0                          # tripulantes en pie en la sala
	var afuera := 0                           # los que ya se retiraron
	var bichos := 0
	var capsulas := 0                         # enteras y sin abrir
	var ingeniera := false
	for u in s.units:
		if not u.alive: continue
		if u.team == "enemy":
			if not u.escaped: bichos += 1
			continue
		if u.has("cosa"):
			if not u.escaped: capsulas += 1
			continue
		if class_of(u).get("seals", false): ingeniera = true
		if u.escaped: afuera += 1
		else: adentro += 1
	if not ingeniera: _relevar(s, ev)
	var listo: bool = s.flags.get("thawed", false)
	var result = null
	var reason = null
	if adentro == 0:
		if afuera > 0:
			result = "retreat"
			reason = "retirada"
		else:
			result = "defeat"
			reason = "todos"
	elif not listo and capsulas == 0:
		result = "retreat"                    # no queda a quién despertar: la sala se da por perdida
		reason = "capsulas"
		var huyen := []                       # y quien sigue en pie sale corriendo
		for u in s.units:
			if u.team == "player" and not u.has("cosa") and on_map(u):
				u.escaped = true
				huyen.append(u.id)
		ev.append({"t": "flee", "ids": huyen})
	elif listo and bichos == 0:
		result = "victory"
		reason = "deshielo"
	if result != null:
		s.result = result
		s.reason = reason
		ev.append({"t": "result", "result": result, "reason": reason})


# ---------- la nave: el descanso ----------
#
# Un capítulo con kind "descanso" (la cubierta central). No hay sala que defender: es un
# turno franco que dura s.rest.turns turnos (menos por cada sala perdida antes) y termina
# solo, con result "victory" y reason "descanso". Lo que cuenta es lo que se hace mientras:
#
#   las compuertas (s.doors)  Cada una son una o dos casillas que se abren (J) y se cierran
#       (I) juntas. Cerrada no la pasa nadie, tampoco el enjambre, que se amontona contra
#       ella (ver ai.gd). No se cierra con alguien en el umbral, y una trabada (stuck, Y:
#       lo que dejó una sala perdida) no se cierra nunca. Las del sector "cubierta" las
#       mueve cualquiera a mano, desde al lado, y le gasta el turno. Las del sector
#       "servicio" solo las mueve a mano quien lleva la tarjeta del capitán.
#   la consola (s.console)  Quien tenga consola en su clase y esté al lado da órdenes a las
#       compuertas, tantas por turno como diga su clase. Con la primera toma la consola
#       (console.op) y ese turno ya no hace otra cosa, pero las que le quedan las puede dar
#       en cualquier momento del turno: abrir, dejar pasar y cerrar detrás. Sobre el sector
#       "servicio" solo manda si sigue a la tarjeta (flags.sigue).
#   las cajas (s.cajas)  Quien termina su movimiento sobre una la carga (le gasta el turno).
#       Mientras la lleva (u.carga) no ataca ni contesta, y anda una casilla menos. Se la
#       pasa a un compañero de al lado, que la puede seguir llevando ese mismo turno, o la
#       suelta. Al terminar el descanso cuentan las que estén en el comedor (ver supplies).
#   la mesa (s.mesa)  Dos tripulantes sentados (casilla l) pueden tener su conversación, una
#       sola vez. Le gasta el turno solo a quien la empieza: al otro le da igual haber
#       actuado o no, y puede tener varias en el mismo turno. Les deja a los dos
#       experiencia y, a veces, lealtad (ver «la lealtad al capitán»).
#   la tarjeta (s.intruder)  Uno de la tripulación no se sienta: está fuera del tablero
#       (u.fuera) hasta que empieza el turno llega, cuando aparece en el pasillo de servicio
#       con la tarjeta del capitán (u.tarjeta). Ahí abre compuertas, registra terminales
#       (s.terminals: cada una es una prueba, s.pruebas) y se retira por donde entró. Si
#       alguien está en la consola cuando él anda por el pasillo, lo ve (card_seen_by y
#       see_card): la ingeniera decide si avisa o calla; cualquier otro lo dice. Avisado, el
#       capitán anula la tarjeta (flags.revocada) y sabe quién fue (flags.descubierto).
#       También lo descubre si el descanso termina con él todavía adentro (flags.tarde).
#       Sin capitán no hay a quién avisarle: la consola lo sigue.
#   el juicio  Con el descanso terminado, si el capitán lo descubrió y conserva su
#       prestigio (can_punish), el jugador decide (decidir "juicio"): dejarlo pasar,
#       encerrarlo (u.preso: pasa a legado.presos y no está en los capítulos que siguen) o
#       lanzarlo al espacio (u.ejecutado: un caído más). Los costos están en s.trial.
#   los conductos (s.breaches)  Como en el deshielo: sueltan enjambre cada tantos turnos y
#       quien suelda los cierra. Los que tienen desde "intruso" solo sueltan mientras él
#       esté en el pasillo.

static func _crear_descanso(s: Dictionary, chapter: Dictionary, legado) -> void:
	s["kind"] = "descanso"
	s["alturas"] = true
	var perdidas: Array = legado.get("salas", []) if legado != null else []
	var r: Dictionary = Data.ints(chapter.get("rest", {"turns": 10}).duplicate(true))
	s["rest"] = {"turns": maxi(int(r.get("min", 1)), int(r.turns) - int(r.get("menos", 0)) * perdidas.size())}
	if perdidas.has("tunel") and r.has("tunel"): s.rest.turns = mini(int(s.rest.turns), int(r.tunel))      # sin la antesala, entre el vacío y la cubierta no queda casi nada
	if not perdidas.is_empty(): s.flags["corto"] = true
	s["captain"] = str(chapter.get("captain", "quiroga"))
	if chapter.has("servicio"): s["servicio"] = int(chapter.servicio)
	s["trial"] = Data.ints(chapter.get("trial", {}).duplicate(true))
	s["card"] = Data.ints(chapter.get("card", {}).duplicate(true))
	s["decisiones"] = {}
	s["prestigio"] = 0
	s["pruebas"] = []
	s["born"] = 0
	s["spawn"] = Data.ints(chapter.get("spawn", {"max": 12}).duplicate(true))
	if chapter.has("relief"): s["relief"] = chapter.relief.duplicate(true)
	# las compuertas: cerradas, salvo las que el mapa deja abiertas (abierta)
	var puertas := []
	for d in chapter.get("doors", []):
		var hojas := []
		var abierta: bool = d.get("abierta", false)
		for t in d.tiles:
			hojas.append([int(t[0]), int(t[1])])
			s.tiles[int(t[1])][int(t[0])] = "J" if abierta else "I"
		puertas.append({"id": str(d.id), "tiles": hojas, "sector": str(d.get("sector", "cubierta")), "name": str(d.get("name", "")), "open": abierta, "stuck": false})
	s["doors"] = puertas
	# lo que dejó cada sala perdida: un mamparo trabado y lo que entró por él
	var n := 0
	for dm in chapter.get("damage", []):
		if not perdidas.has(dm.si): continue
		var d = door_by_id(s, str(dm.get("door", "")))
		if d != null:
			d.open = true
			d.stuck = true
			for t in d.tiles: s.tiles[t[1]][t[0]] = "Y"
		for def in dm.get("units", []):
			n += 1
			s.units.append(_make_unit(def, 200 + n))
	# los conductos: los que dependen de una sala (si) arrancan soldados si esa sala sigue en pie
	var lista := []
	var bocas: Array = chapter.get("breaches", [])
	var grietas: int = int(s.legado.get("grietas", 0)) if s.has("legado") else 0      # las que quedaron en la antesala de la bodega
	for i in range(bocas.size()):
		var b: Dictionary = bocas[i]
		var abierto: bool = not b.has("si") or perdidas.has(b.si) or (b.has("grietas") and grietas >= int(b.grietas))
		lista.append({"id": i, "x": int(b.x), "y": int(b.y), "need": int(b.get("need", 1)), "done": 0, "open": abierto,
			"shut": "v", "cls": b.get("cls", ["cortador"]).duplicate(), "first": int(b.get("first", 1)),
			"every": int(b.get("every", 2)), "floor": false, "burst": 0, "leash": 0, "out": 0, "warn": 0, "sense": "",
			"desde": str(b.get("desde", ""))})
		s.tiles[int(b.y)][int(b.x)] = "V" if abierto else "v"
	s["breaches"] = lista
	# la consola, las cajas, las terminales y la mesa
	var c: Dictionary = chapter.get("console", {})
	s["console"] = {"x": int(c.get("x", -1)), "y": int(c.get("y", -1)), "op": "", "used": 0}
	var cajas := []
	var cuenta := {}
	for k in chapter.get("crates", []):
		var tipo := str(k.tipo)
		cuenta[tipo] = int(cuenta.get(tipo, 0)) + 1
		cajas.append({"id": "%s%d" % [tipo, cuenta[tipo]], "tipo": tipo, "x": int(k.x), "y": int(k.y), "por": ""})
	s["cajas"] = cajas
	var terminales := []
	for t in chapter.get("terminals", []):
		terminales.append({"id": str(t.id), "x": int(t.x), "y": int(t.y), "name": str(t.get("name", "")), "done": false})
	s["terminals"] = terminales
	var mesa := []
	for m in chapter.get("charlas", []):
		mesa.append({"id": str(m.id), "entre": [str(m.entre[0]), str(m.entre[1])], "efecto": Data.ints(_copia(m.get("efecto", {}))), "hecha": false})
	s["mesa"] = mesa
	# quién maneja la consola y quién se llevó la tarjeta
	var op := ""
	for id in c.get("quien", []):
		var u = unit_by_id(s, str(id))
		if u != null and u.team == "player":
			op = str(id)
			break
	var it: Dictionary = chapter.get("intruder", {})
	for id in it.get("quien", []):
		if str(id) == op or str(id) == s.captain: continue
		var u = unit_by_id(s, str(id))
		if u == null or u.team != "player": continue
		var mira: Array = it.get("dir", [1, 0])
		s["intruder"] = {"id": str(id), "llega": int(it.get("llega", 3)), "x": int(it.x), "y": int(it.y),
			"dir": [int(mira[0]), int(mira[1])], "abre": it.get("abre", []).duplicate()}
		var ausente: Dictionary = u
		ausente.escaped = true                    # todavía no está en el tablero
		ausente["fuera"] = true
		break
	var miran := {}                               # cada uno mira a la mesa (dir, en el mapa)
	for d in chapter.units:
		if d.has("id") and d.has("dir"): miran[d.id] = [int(d.dir[0]), int(d.dir[1])]
	for u in s.units:
		if u.team == "player": u.dir = miran.get(u.id, [0, 1])
	if op != "" and c.has("puesto"):              # quien maneja la consola se sienta al lado
		var o = unit_by_id(s, op)
		var px := int(c.puesto[0])
		var py := int(c.puesto[1])
		var ya = unit_at(s, px, py)
		if ya == null or is_same(ya, o):
			o.x = px
			o.y = py
			o.home = [px, py]
			face(o, s.console.x, s.console.y)
	_revisar_soplete(s)
	var v = _suplir(s, [])                        # la operadora murió antes: su relevo ya está a la mesa
	if v != null: v.dir = s.stand.get("dir", [0, 1]).duplicate()


static func _copia(v):
	return v.duplicate(true) if v is Dictionary or v is Array else v


# Turnos de descanso que quedan contando este: 1 si termina al final de este turno.
# En el descanso hay dos tableros: la cubierta y, desde la fila s.servicio, el pasillo de
# servicio. Lo que anda en uno no cuenta para el otro.
static func in_service(s: Dictionary, y: int) -> bool:
	return s.has("servicio") and y >= int(s.servicio)


# --- lo que se ve ---
#
# En la cubierta central no se ve qué hay detrás de una compuerta cerrada. Se ve todo lo
# que está comunicado con alguien de la tripulación sin pasar por una: abrir una compuerta
# muestra lo que hay del otro lado, y cerrarla lo vuelve a tapar, salvo que quede alguien
# ahí. Es solo lo que se le muestra al jugador: nadie pega a través de una compuerta y el
# enjambre tampoco las pasa, así que las reglas y la IA no necesitan mirarlo.

static func fogged(s: Dictionary) -> bool:
	return s.get("kind", "") == "descanso"


# Las casillas a la vista ({ clave: true }), con las paredes, las compuertas y los
# conductos que las rodean; null si en este capítulo se ve todo.
static func seen_tiles(s: Dictionary) -> Variant:
	if s.get("kind") == "motin": return _menos_la_boveda(s)
	if not fogged(s): return null
	var out := {}
	var cola := []
	for u in s.units:
		if u.team != "player" or not on_map(u): continue
		var k := key(u.x, u.y)
		if not out.has(k):
			out[k] = true
			cola.append([u.x, u.y])
	while not cola.is_empty():
		var c: Array = cola.pop_back()
		for dy in [-1, 0, 1]:
			for dx in [-1, 0, 1]:
				var x: int = c[0] + dx
				var y: int = c[1] + dy
				if (dx == 0 and dy == 0) or not in_map(s, x, y): continue
				var k := key(x, y)
				if out.has(k): continue
				if not walkable(s, x, y): out[k] = true          # una pared: se ve, pero no deja ver más allá
				elif dx == 0 or dy == 0:
					out[k] = true
					cola.append([x, y])
	return out


# ¿Se ve a u? seen: lo que devuelve seen_tiles().
static func sees(seen, u: Dictionary) -> bool:
	return seen == null or u.team == "player" or seen.has(key(u.x, u.y))


# Cuántas filas del mapa se muestran: el pasillo de servicio no existe para el jugador
# hasta que alguien aparece ahí con la tarjeta.
static func rows_shown(s: Dictionary) -> int:
	if fogged(s) and s.has("servicio") and not s.flags.get("llego", false): return int(s.servicio)
	return int(s.h)


static func rest_left(s: Dictionary) -> int:
	if not s.has("rest") or s.result != null: return 0
	return maxi(1, int(s.rest.turns) - int(s.turn) + 1)


# --- las compuertas ---

static func door_by_id(s: Dictionary, id: String) -> Variant:
	for d in s.get("doors", []):
		if d.id == id: return d
	return null


# La compuerta que tiene esa casilla entre sus hojas.
static func door_at(s: Dictionary, x: int, y: int) -> Variant:
	for d in s.get("doors", []):
		for t in d.tiles:
			if t[0] == x and t[1] == y: return d
	return null


# ¿Se puede mover la compuerta d? Trabada, nunca; abierta, solo si no hay nadie en el
# umbral (salvo: a quién no contar, porque es quien se está corriendo de ahí).
static func can_toggle(s: Dictionary, d: Dictionary, salvo = null) -> bool:
	if d.stuck: return false
	if not d.open: return true
	for t in d.tiles:
		var o = unit_at(s, t[0], t[1])
		if o != null and not (salvo != null and is_same(o, salvo)): return false
	return true


static func _mover_compuerta(s: Dictionary, d: Dictionary, por: String, ev: Array, orden: bool = false) -> void:
	d.open = not d.open
	for t in d.tiles: s.tiles[t[1]][t[0]] = "J" if d.open else "I"
	ev.append({"t": "door", "id": d.id, "open": d.open, "tiles": d.tiles.duplicate(true), "by": por, "order": orden})


# ¿La tarjeta que lleva u todavía abre?
static func card_works(s: Dictionary, u: Dictionary) -> bool:
	return u.get("tarjeta", false) and not s.flags.get("revocada", false)


# Las compuertas que u puede mover a mano parada en (x, y).
static func hand_doors(s: Dictionary, u: Dictionary, x: int, y: int) -> Array:
	var out := []
	if u.team != "player" or u.has("cosa"): return out
	for d in s.get("doors", []):
		if d.sector == "servicio" and not card_works(s, u): continue
		var cerca := false
		var encima := false
		for t in d.tiles:
			var dist: int = absi(t[0] - x) + absi(t[1] - y)
			if dist == 1: cerca = true
			elif dist == 0: encima = true
		if cerca and not encima and can_toggle(s, d, u): out.append(d)
	return out


# u mueve a mano la compuerta d (una de commands_at().puerta).
static func act_door(s: Dictionary, u: Dictionary, d: Dictionary) -> Array:
	var ev := []
	face(u, d.tiles[0][0], d.tiles[0][1])
	_mover_compuerta(s, d, u.id, ev)
	u.acted = true
	if s.get("kind") == "descanso": _check_result(s, ev)
	return ev


# --- la consola ---

static func console_of(u: Dictionary) -> int:
	return int(class_of(u).get("consola", 0))


static func at_console(s: Dictionary, x: int, y: int) -> bool:
	return s.has("console") and absi(x - int(s.console.x)) + absi(y - int(s.console.y)) == 1


# Quién puede dar una orden ahora: quien ya tomó la consola este turno o, si nadie la
# tomó, quien esté al lado sin haber actuado (de varios, quien más órdenes da; con quien,
# ese y no otro: es la pieza que el jugador tiene en la mano).
static func operator(s: Dictionary, quien = null) -> Variant:
	if not s.has("console") or s.phase != "player": return null
	if str(s.console.op) != "":
		var op = unit_by_id(s, str(s.console.op))
		return op if op != null and on_map(op) and at_console(s, op.x, op.y) else null
	if quien != null:
		var apto: bool = quien.team == "player" and on_map(quien) and not quien.acted and not quien.has("resto") and not quien.get("fijo", false)
		return quien if apto and console_of(quien) > 0 and at_console(s, quien.x, quien.y) else null
	var mejor = null
	for u in s.units:
		if u.team != "player" or not on_map(u) or u.acted or u.has("resto") or u.get("fijo", false): continue
		if console_of(u) <= 0 or not at_console(s, u.x, u.y): continue
		if mejor == null or console_of(u) > console_of(mejor): mejor = u
	return mejor


# Cuántas órdenes le quedan a la consola este turno.
static func orders_left(s: Dictionary, quien = null) -> int:
	var op = operator(s, quien)
	return maxi(0, console_of(op) - int(s.console.used)) if op != null else 0


# Las compuertas a las que la consola les puede dar una orden ahora.
static func console_doors(s: Dictionary, quien = null) -> Array:
	var out := []
	if orders_left(s, quien) <= 0: return out
	var sigue: bool = s.flags.get("sigue", false)
	for d in s.doors:
		if d.sector == "servicio" and not sigue: continue
		if can_toggle(s, d): out.append(d)
	return out


# La consola le da una orden a la compuerta d (una de console_doors()).
static func act_order(s: Dictionary, d: Dictionary, quien = null) -> Array:
	var ev := []
	var op = operator(s, quien)
	if op == null or console_of(op) <= int(s.console.used): return ev
	if str(s.console.op) == "":
		s.console.op = op.id
		op.acted = true
		face(op, s.console.x, s.console.y)
	s.console.used = int(s.console.used) + 1
	_mover_compuerta(s, d, op.id, ev, true)
	if d.open and helps_intruder(s, d): _sumar_lealtad(s, {str(op.id): LEAL_ABRIR}, "Le abrió una compuerta a %s" % intruder(s).name, ev)
	_check_result(s, ev)
	return ev


# ¿Abrir la compuerta d es ayudar a quien anda por el pasillo de servicio con la tarjeta del
# capitán? Cerrarla no: puede ser para encerrarlo.
static func helps_intruder(s: Dictionary, d: Dictionary) -> bool:
	var it = intruder(s)
	return d.sector == "servicio" and it != null and on_map(it) and captain_alive(s)


# --- las cajas ---

# La caja suelta que hay en esa casilla (la primera, si son dos).
static func crate_at(s: Dictionary, x: int, y: int) -> Variant:
	for k in s.get("cajas", []):
		if k.por == "" and k.x == x and k.y == y: return k
	return null


# Cuántas hay sueltas ahí. En una casilla se dejan hasta CAJAS_POR_CASILLA, en cualquier capítulo.
const CAJAS_POR_CASILLA := 2

static func crates_at(s: Dictionary, x: int, y: int) -> int:
	var n := 0
	for k in s.get("cajas", []):
		if k.por == "" and k.x == x and k.y == y: n += 1
	return n


# La caja que lleva u.
static func crate_of(s: Dictionary, u: Dictionary) -> Variant:
	if not u.has("carga"): return null
	for k in s.get("cajas", []):
		if k.por == u.id: return k
	return null


static func in_mess(s: Dictionary, x: int, y: int) -> bool:
	var t := tile_at(s, x, y)
	return t == "h" or t == "l" or SALVO.has(t)


# Las cajas que están en el comedor, por tipo: sueltas en su piso o en brazos de alguien
# parado ahí. Es lo que la tripulación se lleva del descanso.
static func supplies(s: Dictionary) -> Dictionary:
	var out := {}
	for k in s.get("cajas", []):
		var x: int = k.x
		var y: int = k.y
		if k.por != "":
			var u = unit_by_id(s, k.por)
			if u == null or not on_map(u): continue
			x = u.x
			y = u.y
		if in_mess(s, x, y): out[k.tipo] = int(out.get(k.tipo, 0)) + 1
	return out


static func supplies_total(s: Dictionary) -> int:
	var n := 0
	for v in supplies(s).values(): n += int(v)
	return n


static func act_carry(s: Dictionary, u: Dictionary, k: Dictionary) -> Array:
	k.por = u.id
	u["carga"] = k.id
	u.acted = true
	var ev := [{"t": "carry", "id": u.id, "caja": k.id, "tipo": k.tipo}]
	return ev


# u le pasa su caja a o, que está al lado y tiene las manos libres. Si o todavía no actuó,
# la puede seguir llevando este mismo turno.
static func act_pass(s: Dictionary, u: Dictionary, o: Dictionary) -> Array:
	var k = crate_of(s, u)
	if k == null: return []
	k.por = o.id
	o["carga"] = k.id
	u.erase("carga")
	face(u, o.x, o.y)
	u.acted = true
	return [{"t": "pass", "from": u.id, "to": o.id, "caja": k.id, "tipo": k.tipo}]


# Al revés que act_pass: u toma la caja que lleva o, que está al lado. El turno lo gasta u;
# o, si todavía no actuó, queda con las manos libres.
static func act_take(s: Dictionary, u: Dictionary, o: Dictionary) -> Array:
	var k = crate_of(s, o)
	if k == null or u.has("carga"): return []
	k.por = u.id
	u["carga"] = k.id
	o.erase("carga")
	face(u, o.x, o.y)
	u.acted = true
	return [{"t": "pass", "from": o.id, "to": u.id, "caja": k.id, "tipo": k.tipo}]


# u deja su caja en el piso, donde está parada. La primera vez que una caja queda en el
# comedor, quien la trajo se lleva experiencia.
static func act_drop(s: Dictionary, u: Dictionary) -> Array:
	var k = crate_of(s, u)
	if k == null: return []
	var ev := []
	_apoyar(s, u, k, ev)
	u.acted = true
	if s.get("kind") == "descanso": _check_result(s, ev)           # puede que fuera lo último que faltaba (ver rest_done)
	return ev


static func _apoyar(s: Dictionary, u: Dictionary, k: Dictionary, ev: Array) -> void:
	_soltar(s, u, k)
	var mesa := in_mess(s, u.x, u.y)
	ev.append({"t": "drop", "id": u.id, "caja": k.id, "tipo": k.tipo, "x": k.x, "y": k.y, "mesa": mesa})
	if mesa and not k.get("contada", false):
		k["contada"] = true
		gain_xp(s, u, XP_OBJETIVO, ev)


static func _soltar(s: Dictionary, u: Dictionary, k: Dictionary) -> void:
	k.por = ""
	k.x = u.x
	k.y = u.y
	u.erase("carga")
	if k.has("quien"):                            # a quien llevaba en brazos lo deja en el piso (ver «el motín»)
		var q = unit_by_id(s, str(k.quien))
		q.x = u.x
		q.y = u.y


# --- la mesa ---

# Las conversaciones que u puede tener ahora sentada en (x, y): cada una es { id, con }.
static func talks_of(s: Dictionary, u: Dictionary, x: int, y: int) -> Array:
	return talk_partners(s, u, x, y).filter(func(c): return c.falta == "").map(func(c): return {"id": c.id, "con": c.con})


# Con quiénes le queda a u una conversación pendiente, estén donde estén: { id, con, falta }.
# falta dice por qué no puede ser ahora, con u parada en (x, y): "mesa" (los dos tienen que
# estar sentados a la mesa) o nada, si puede. Que el otro ya haya actuado no importa.
static func talk_partners(s: Dictionary, u: Dictionary, x: int, y: int) -> Array:
	var out := []
	if u.team != "player": return out
	for m in s.get("mesa", []):
		if m.hecha or not m.entre.has(u.id): continue
		var o = unit_by_id(s, m.entre[0] if m.entre[1] == u.id else m.entre[1])
		if o == null or o.team != "player" or not on_map(o): continue
		var sentados: bool = tile_at(s, x, y) == "l" and tile_at(s, o.x, o.y) == "l"
		out.append({"id": m.id, "con": o, "falta": "" if sentados else "mesa"})
	return out


# Lo que deja una conversación: el efecto tal cual o, si es una lista, el primero cuya
# condición (si) se cumpla: murio:id, bajas.
static func _efecto(s: Dictionary, e) -> Dictionary:
	if e is Dictionary: return e
	if e is Array:
		for x in e:
			if not (x is Dictionary): continue
			if not x.has("si") or _paso(s, str(x.si)): return x
	return {}


static func _paso(s: Dictionary, cond: String) -> bool:
	var caidos: Array = s.get("legado", {}).get("caidos", [])
	if cond == "bajas":
		if caidos.any(func(c): return not c.get("dormido", false)): return true
		return s.units.any(func(u): return u.team == "player" and not u.alive and not u.has("cosa"))
	if cond.begins_with("murio:"):
		var id := cond.substr(6)
		if caidos.any(func(c): return str(c.id) == id and not c.get("dormido", false)): return true
		var u = unit_by_id(s, id)
		return u != null and not u.alive
	return false


# u tiene la conversación id (una de talks_of()) con quien corresponde. Solo u gasta el turno.
static func act_talk(s: Dictionary, u: Dictionary, id: String) -> Array:
	var ev := []
	for m in s.get("mesa", []):
		if m.id != id or m.hecha: continue
		var o = unit_by_id(s, m.entre[0] if m.entre[1] == u.id else m.entre[1])
		if o == null: return ev
		m.hecha = true
		u.acted = true
		var e := _efecto(s, m.efecto)
		ev.append({"t": "talk", "id": m.id, "a": u.id, "b": o.id})
		_sumar_lealtad(s, e.get("lealtad", {}), str(e.get("por", "")), ev)
		gain_xp(s, u, int(e.get("xp", 0)), ev)
		gain_xp(s, o, int(e.get("xp", 0)), ev)
		_check_result(s, ev)
		break
	return ev


# --- la tarjeta ---

# Quien se llevó la tarjeta del capitán (esté donde esté), o null.
static func intruder(s: Dictionary) -> Variant:
	return unit_by_id(s, str(s.intruder.id)) if s.has("intruder") else null


static func captain_alive(s: Dictionary) -> bool:
	var c = unit_by_id(s, str(s.get("captain", "")))
	return c != null and c.alive and not c.has("fuera")


# Empieza el turno en que aparece en el pasillo de servicio.
static func _llegar(s: Dictionary, ev: Array) -> void:
	var u = intruder(s)
	if u == null or not u.alive or not u.has("fuera"): return
	var p := [int(s.intruder.x), int(s.intruder.y)]
	if unit_at(s, p[0], p[1]) != null:
		var libre = _free_near(s, {"x": p[0], "y": p[1]})
		if libre == null: return                  # no hay dónde pararse: llega al turno siguiente
		p = libre
	u.x = p[0]
	u.y = p[1]
	u.home = [u.x, u.y]
	u.dir = s.intruder.dir.duplicate()
	u.escaped = false
	u.erase("fuera")
	u["tarjeta"] = true
	s.flags["llego"] = true
	ev.append({"t": "arrive", "id": u.id, "x": u.x, "y": u.y})
	for id in s.intruder.get("abre", []):
		var d = door_by_id(s, str(id))
		if d != null and not d.open and not d.stuck: _mover_compuerta(s, d, u.id, ev)


# Quién está en la consola para ver que la tarjeta del capitán anda por el pasillo de
# servicio: null si nadie, si ya se vio o si él no está ahí.
static func card_seen_by(s: Dictionary) -> Variant:
	if not s.has("intruder") or not s.flags.get("llego", false) or s.flags.get("visto", false): return null
	var it = intruder(s)
	if it == null or not on_map(it): return null
	var mejor = null
	for u in s.units:
		if u.team != "player" or not on_map(u) or console_of(u) <= 0 or not at_console(s, u.x, u.y): continue
		if mejor == null or console_of(u) > console_of(mejor): mejor = u
	return mejor


# quien (el de card_seen_by) lo ve. Devuelve qué pasa: "mando" (no hay capitán: la consola
# lo sigue), "decide" (puede callarlo: falta decidir "tarjeta") o "avisa" (lo dice en voz
# alta y el capitán anula la tarjeta).
static func see_card(s: Dictionary, quien: Dictionary) -> String:
	s.flags["visto"] = true
	if not captain_alive(s):
		s.flags["sigue"] = true
		return "mando"
	if s.get("card", {}).get("decide", []).has(quien.id): return "decide"
	_revocar(s)
	return "avisa"


static func _revocar(s: Dictionary) -> void:
	s.flags["revocada"] = true
	s.flags["descubierto"] = true


# Las terminales que u puede registrar parada en (x, y).
static func terminals_at(s: Dictionary, u: Dictionary, x: int, y: int) -> Array:
	var out := []
	if not u.get("tarjeta", false): return out
	for t in s.get("terminals", []):
		if not t.done and absi(int(t.x) - x) + absi(int(t.y) - y) == 1: out.append(t)
	return out


static func act_search(s: Dictionary, u: Dictionary, t: Dictionary) -> Array:
	t.done = true
	s.pruebas.append(t.id)
	face(u, t.x, t.y)
	u.acted = true
	var ev := [{"t": "proof", "id": t.id, "by": u.id, "n": s.pruebas.size()}]
	if captain_alive(s): _sumar_lealtad(s, {str(u.id): LEAL_PRUEBA}, "Leyó «%s» en el pasillo de servicio" % t.name, ev)      # lo firmó el capitán
	if str(t.id) == "radio" and could_stop(s):    # y lo que quedó anotado al final (ver «la puerta vencida»)
		s.flags["leyo_antesala"] = true
		if captain_alive(s): _sumar_lealtad(s, {str(u.id): LEAL_ANTESALA[left_in_hall(s).is_empty()]}, "Leyó que la apertura de la antesala se cancelaba con la tarjeta del capitán", ev)
	gain_xp(s, u, XP_OBJETIVO, ev)
	return ev


# --- el juicio ---

# ¿Hay a quién juzgar? El capitán lo descubrió y los dos siguen vivos.
static func pending_trial(s: Dictionary) -> bool:
	if not s.flags.get("descubierto", false) or not captain_alive(s): return false
	var it = intruder(s)
	return it != null and it.alive and not it.get("preso", false) and not it.get("ejecutado", false)


# ¿El capitán conserva el prestigio que hace falta para castigar?
static func can_punish(s: Dictionary) -> bool:
	return int(s.get("legado", {}).get("prestigio", 0)) + int(s.get("prestigio", 0)) >= int(s.get("trial", {}).get("prestigio", 0))


static func _juzgar(s: Dictionary, v: String) -> void:
	var it = intruder(s)
	var caso: Dictionary = s.get("trial", {}).get(v, {})
	_sumar_lealtad(s, caso.get("lealtad", {}), str(caso.get("por", "")).format({"intruso": it.name if it != null else ""}), null, it)
	s["prestigio"] = int(s.get("prestigio", 0)) + int(caso.get("prestigio", 0))
	if it == null: return
	if v == "preso": it["preso"] = true
	elif v == "espacio":
		it["ejecutado"] = true                    # sigue en la escena hasta decir lo suyo (ver cumplir_juicio)
		_anotar_muerte(s, it)


# La sentencia se cumple: quien fue lanzado al espacio ya no está.
static func cumplir_juicio(s: Dictionary) -> void:
	var it = intruder(s)
	if it != null and it.get("ejecutado", false):
		it.alive = false
		it.hp = 0


# --- el turno ---

static func _entrada_del_descanso(s: Dictionary, b: Dictionary) -> int:
	if not b.open or s.result != null: return -1
	if str(b.get("desde", "")) == "intruso":
		var it = intruder(s)
		if it == null or not on_map(it): return -1
	var ultimo: int = int(s.rest.turns) - 1       # al final del último turno termina el descanso
	var t: int = s.turn
	var e: int = maxi(1, int(b.every))
	var cuando: int = maxi(t, int(b.first))
	cuando += (e - ((cuando - int(b.first)) % e)) % e
	return cuando - t if cuando <= ultimo else -1


static func _fin_de_fase_descanso(s: Dictionary, ev: Array) -> Array:
	if s.phase != "enemy":
		start_phase(s, "enemy")
		ev.append({"t": "phase", "team": "enemy"})
		return ev
	if int(s.turn) >= int(s.rest.turns):
		_terminar_descanso(s, ev)
		return ev
	_entradas(s, ev)
	_check_result(s, ev)
	if s.result != null: return ev
	s.turn += 1
	ev.append({"t": "turn", "n": s.turn})
	s.console.op = ""
	s.console.used = 0
	if s.has("intruder") and int(s.turn) >= int(s.intruder.llega): _llegar(s, ev)
	var arranque := []
	start_phase(s, "player", arranque)
	ev.append({"t": "phase", "team": "player"})
	ev.append_array(arranque)
	return ev


# Cambio de guardia. Si quien se llevó la tarjeta sigue en el pasillo, lo echan en falta.
static func _terminar_descanso(s: Dictionary, ev: Array) -> void:
	var it = intruder(s)
	if it != null and on_map(it):
		s.flags["tarde"] = true
		if captain_alive(s): s.flags["descubierto"] = true
		it.escaped = true
		ev.append({"t": "late", "id": it.id})
	s.result = "victory"
	s.reason = "descanso"
	ev.append({"t": "result", "result": "victory", "reason": "descanso"})


static func _check_descanso(s: Dictionary, ev: Array) -> void:
	var en_pie := 0
	var ingeniera := false
	for u in s.units:
		if u.team != "player" or not u.alive or u.has("cosa"): continue
		if class_of(u).get("seals", false): ingeniera = true
		if not u.escaped: en_pie += 1
	var it = intruder(s)
	if it != null and not it.alive: s.flags["cayo"] = true
	if not ingeniera: _relevar(s, ev)
	if en_pie > 0:
		_suplir(s, ev)
		if rest_done(s):
			s.flags["temprano"] = true
			_terminar_descanso(s, ev)
		return
	s.result = "defeat"
	s.reason = "todos"
	ev.append({"t": "result", "result": "defeat", "reason": "todos"})


# ¿Ya no queda nada por hacer? Con todas las cajas en el piso del comedor, las compuertas de la
# cubierta cerradas, nadie en el pasillo de servicio y ninguna conversación pendiente entre
# quienes siguen vivos, el descanso termina ahí, sin esperar los turnos que falten. Salvo que
# haya enjambre adentro del comedor: primero hay que sacarlo de encima.
static func rest_done(s: Dictionary) -> bool:
	if open_doors(s) > 0: return false
	for k in s.get("cajas", []):
		if k.por != "" or not in_mess(s, k.x, k.y): return false
	var it = intruder(s)
	if it != null and it.alive and (on_map(it) or not s.flags.get("llego", false)): return false
	for m in s.get("mesa", []):
		if not m.hecha and m.entre.all(func(id):
			var u = unit_by_id(s, str(id))
			return u != null and u.team == "player" and on_map(u)): return false
	return not s.units.any(func(u): return u.team == "enemy" and on_map(u) and in_mess(s, u.x, u.y))


# Cuántas compuertas de la cubierta están abiertas pudiendo cerrarse: las que queden así
# cuando termine el descanso le dejan paso al enjambre.
static func open_doors(s: Dictionary) -> int:
	var n := 0
	for d in s.get("doors", []):
		if d.sector == "cubierta" and d.open and not d.stuck: n += 1
	return n


# Lo que el descanso suma al legado (ver legado()).
static func _legar_descanso(s: Dictionary, out: Dictionary) -> void:
	var sum := supplies(s)
	var suministros := {}
	for k in s.get("cajas", []):
		if not suministros.has(k.tipo): suministros[k.tipo] = 0
	for k in sum: suministros[k] = int(sum[k])
	out["suministros"] = suministros
	if s.has("despensa"): out["despensa"] = int(s.despensa) + int(sum.get("raciones", 0))    # las raciones van a la despensa
	out["puertas_abiertas"] = open_doors(s)
	var it = intruder(s)
	var perdio: bool = it == null or not it.alive or it.get("ejecutado", false)   # con él se pierde lo que averiguó
	out["pruebas"] = [] if perdio else s.get("pruebas", []).duplicate()
	out["descubierto"] = s.flags.get("descubierto", false)
	for k in ["tarjeta", "juicio"]:
		if s.get("decisiones", {}).has(k): out[k] = s.decisiones[k]
	if it != null: out["intruso"] = it.id
	if s.flags.get("leyo_antesala", false) and not perdio: out.antesala["leyo"] = str(it.id)
	var prestigio: int = int(s.get("prestigio", 0))
	if pending_trial(s) and not s.get("decisiones", {}).has("juicio"):
		prestigio += int(s.get("trial", {}).get("nada", {}).get("prestigio", 0))    # lo vieron todos, y no pudo hacer nada
	out.prestigio = int(out.prestigio) + prestigio
	if it != null and it.get("preso", false):
		var presos: Array = out.get("presos", []).duplicate(true)
		presos.append({"id": it.id, "name": it.name, "datos": out.tripulacion.get(it.id, {})})
		out["presos"] = presos
		out.tripulacion.erase(it.id)
	if it != null and it.get("ejecutado", false):
		for c in out.caidos:
			if c.id == it.id: c["ejecutado"] = true


# Lo que el capítulo anterior juntó para este (legado.suministros): con botiquín, cada uno
# lleva dosis de adrenalina; con células, las armas de la tripulación pegan más; con
# chapas, hay parches para el casco. (Las raciones van a la despensa: ver más abajo.)
static func _repartir_suministros(s: Dictionary, sum: Dictionary) -> void:
	var dosis: int = int(sum.get("botiquin", 0))
	for u in s.units:
		if u.team != "player" or u.has("cosa"): continue
		if dosis > 0: u["adre"] = int(u.get("adre", 0)) + dosis
	if dosis > 0: s.flags["adrenalina"] = true
	if int(sum.get("celulas", 0)) > 0: s.flags["celulas"] = int(sum.celulas)
	if int(sum.get("chapas", 0)) > 0:
		if s.get("kind") == "casco": s.espuma = int(s.espuma) + int(sum.chapas)      # afuera no ahorran soldaduras: cada una rinde una carga más de espuma
		else: s.flags["chapas"] = int(sum.chapas)


# ---------- la nave: la cosecha ----------
#
# Un capítulo con kind "cosecha" (la sala de agricultura). Hay canteros (s.canteros)
# alrededor de un árbol y una plaga que los va tomando. Tiene dos partes:
#
#   mientras haya qué cosechar
#     Un cantero está sano, infestado, cosechado, quemado o arrasado (estado; lo dice
#     también la letra de sus casillas). Si al final de un turno hay un bicho dentro de uno
#     sano y nadie de la tripulación, queda marcado (mordido); si al final del siguiente
#     sigue igual, se infesta. Un infestado suelta un bicho cada s.plaga.every turnos. Los
#     roedores (ai "plaga") van derecho a los canteros sanos; el resto caza.
#     Con cada uno se puede: defenderlo (con alguien parado adentro la plaga no prende),
#     cosecharlo (act_harvest: rinde una caja, o dos desde el turno madura) o, si ya está
#     infestado, quemarlo (act_burn, cualquiera, desde al lado o desde adentro). El fuego
#     lastima a todo el que esté sobre el cantero, de la tripulación o no (y a quien lo prende).
#     Las cajas son las del descanso (cargar, pasar, soltar): cargada, una persona no pelea
#     y anda una casilla menos. Cuentan las que terminen en la antesala, que el enjambre no
#     pisa (safe).
#   el perforador mayor (s.coloso)
#     No es una unidad: no se lo puede atacar. Desde el turno avisa tiembla el piso, y nada
#     más. Al empezar el turno sale rompe el casco: empuja a quien esté ahí, sin lastimarlo, y
#     recién entonces se ve por dónde va a pasar y dónde va a caer el árbol (colossus_tiles).
#     Al terminar ese turno cruza la sala, voltea el árbol, arrasa todos los canteros y baja por el
#     piso (flags.arrasada). A la tripulación que esté en el camino la lastima y la tira a
#     un costado, pero no la mata; al enjambre, sí. Desde ahí sube enjambre por el hoyo y
#     quedan coloso.turnos turnos para volver a la antesala: cuando se terminan, o cuando
#     ya no queda nadie adentro, la compuerta se cierra. Quien quede del otro lado muere.
#
# Termina siempre con result "victory" y reason "cosecha", salvo que no quede nadie. Lo que
# cuenta es la comida que se salvó: pasa al legado como despensa, y es toda la que habrá en
# lo que queda de la campaña (ver «la despensa»).

# La antesala es lo único que está a salvo. El arco (9) es el umbral donde baja la compuerta:
# el enjambre no lo cruza, pero ahí no se deja comida, y quien quede en él no se salva.
const SALVO := {"8": true}
const VEDADO := {"8": true, "9": true, "á": true, "Ë": true, "ç": true}            # lo que el enjambre no pisa


static func _crear_cosecha(s: Dictionary, chapter: Dictionary) -> void:
	s["kind"] = "cosecha"
	s["alturas"] = true
	s["breaches"] = []                            # acá no hay nada que soldar
	s["spawn"] = Data.ints(chapter.get("spawn", {"max": 12}).duplicate(true))
	s["plaga"] = Data.ints(chapter.get("plague", {"every": 2, "fuego": 8}).duplicate(true))
	s["coloso"] = Data.ints(chapter.colossus.duplicate(true))
	s["born"] = 0
	s["brotes"] = 0                               # cuántos subieron por el hoyo
	s["decisiones"] = {}
	s["cajas"] = []
	if chapter.has("relief"): s["relief"] = chapter.relief.duplicate(true)
	var lista := []
	for b in chapter.beds:
		var mal: bool = b.get("infestado", false)
		lista.append({"id": str(b.id), "name": str(b.name), "articulo": str(b.articulo), "varios": b.get("varios", false),
			"cultivo": str(b.get("cultivo", b.id)), "x0": int(b.x0), "y0": int(b.y0), "x1": int(b.x1), "y1": int(b.y1),
			"madura": int(b.get("madura", 1)), "estado": "infestado" if mal else "sano", "mordido": false,
			"sale": int(b.get("sale", 1)), "cls": b.get("cls", ["cortador"]).duplicate(), "out": 0})
	s["canteros"] = lista
	for u in s.units:
		if u.team == "player": u.dir = [0, -1]
	_con_poca_gente(s, chapter.get("few", {}))
	_revisar_soplete(s)


# Con few.crew o menos de los nuestros, la sala tiene menos plaga (ver cosecha.map.js).
static func _con_poca_gente(s: Dictionary, few: Dictionary) -> void:
	if few.is_empty() or s.units.filter(func(u): return u.team == "player").size() > int(few.crew): return
	s.flags["pocos"] = true
	s.spawn["max"] = int(few.max)
	s.plaga["every"] = int(few.every)
	s.coloso["brotes"] = int(few.brotes)
	var sin: Array = few.get("sin", []).map(func(p): return Vector2i(int(p[0]), int(p[1])))
	s.units = s.units.filter(func(u): return u.team == "player" or not sin.has(Vector2i(u.x, u.y)))


# Quien ya venía de relevo sigue soldando a su ritmo (el doble de pasadas), y si no queda
# nadie que suelde, el relevo toma el soplete ahora.
static func _revisar_soplete(s: Dictionary) -> void:
	var entera := false
	var relevo := false
	var con_oficio := false
	for u in s.units:
		if u.team != "player": continue
		if s.has("relief") and u.cls == s.relief.cls:
			relevo = true
			if _sabe(u, "oficio"): con_oficio = true
		elif class_of(u).get("seals", false): entera = true
	if relevo and not entera:
		s.flags["relief"] = true
		if con_oficio: s.flags["oficio"] = true
		elif lento(s):
			for b in s.breaches: b.need = int(b.need) * 2
	elif not entera: _relevar(s, [])


# ¿la casilla es de la antesala? Lo que queda ahí está a salvo.
static func safe(s: Dictionary, x: int, y: int) -> bool:
	return SALVO.has(tile_at(s, x, y))


# ¿es el umbral de la antesala, donde baja la compuerta? No cuenta como antesala.
static func in_gate(s: Dictionary, x: int, y: int) -> bool:
	return tile_at(s, x, y) == "9"


# --- los canteros ---

static func bed_by_id(s: Dictionary, id: String) -> Variant:
	for b in s.get("canteros", []):
		if b.id == id: return b
	return null


static func bed_at(s: Dictionary, x: int, y: int) -> Variant:
	for b in s.get("canteros", []):
		if x >= b.x0 and x <= b.x1 and y >= b.y0 and y <= b.y1: return b
	return null


# Quiénes hay parados en el cantero b: los del enjambre, o los demás.
static func in_bed(s: Dictionary, b: Dictionary, bichos: bool) -> Array:
	var out := []
	for u in s.units:
		if not on_map(u) or (u.team == "enemy") != bichos: continue
		if u.x >= b.x0 and u.x <= b.x1 and u.y >= b.y0 and u.y <= b.y1: out.append(u)
	return out


# Cuántas cajas da el cantero b si se cosecha ahora.
static func yield_of(s: Dictionary, b: Dictionary) -> int:
	return 2 if int(s.turn) >= int(b.madura) else 1


# Cuántos canteros hay en cada estado.
static func beds_in(s: Dictionary, estado: String) -> int:
	var n := 0
	for b in s.get("canteros", []):
		if b.estado == estado: n += 1
	return n


const LETRA_DE := {"sano": "1", "infestado": "2", "cosechado": "3", "quemado": "4", "arrasado": "4"}

static func _poner_estado(s: Dictionary, b: Dictionary, estado: String) -> void:
	b.estado = estado
	b.mordido = false
	for y in range(b.y0, b.y1 + 1):
		for x in range(b.x0, b.x1 + 1):
			if s.tiles[y][x] in ["1", "2", "3", "4"]: s.tiles[y][x] = LETRA_DE[estado]


# Turnos que faltan para que el cantero infestado b suelte algo: 0 si es al final de este.
# -1 si no suelta nada más.
static func sprout_in(s: Dictionary, b: Dictionary) -> int:
	if b.estado != "infestado" or s.flags.get("arrasada", false): return -1
	return maxi(0, int(b.sale) - int(s.turn))


# Los canteros infestados que se pueden quemar parado en (x, y): el que se pisa o los de al lado.
static func burnable(s: Dictionary, x: int, y: int) -> Array:
	var out := []
	for b in s.get("canteros", []):
		if b.estado != "infestado": continue
		var cerca: bool = x >= b.x0 - 1 and x <= b.x1 + 1 and y >= b.y0 - 1 and y <= b.y1 + 1
		if cerca and (x < b.x0 or x > b.x1) and (y < b.y0 or y > b.y1): cerca = false     # en diagonal no llega
		if cerca: out.append(b)
	return out


# Lo propio de la cosecha: cosechar (el cantero que pisa), quemar (los que tiene a mano) y
# las cajas, como en el descanso.
static func _comandos_de_la_cosecha(s: Dictionary, u: Dictionary, x: int, y: int, c: Dictionary, libre: bool) -> void:
	c["cosechar"] = null
	c["quemar"] = []
	c["cargar"] = null
	c["pasar"] = []
	c["tomar"] = []
	c["soltar"] = false
	if u.team != "player": return
	if u.has("carga"): c.attack = []              # con una caja en brazos no se pelea
	if not libre: return
	_comandos_de_caja(s, u, x, y, c)
	if not u.has("carga"):
		var b = bed_at(s, x, y)
		if b != null and b.estado == "sano": c.cosechar = b
	c.quemar = burnable(s, x, y)


# Con una caja: soltarla o pasársela a alguien de al lado. Sin ninguna, cargar la que hay ahí
# o tomar la que lleva alguien de al lado. En el umbral de la sala no se deja nada.
static func _comandos_de_caja(s: Dictionary, u: Dictionary, x: int, y: int, c: Dictionary) -> void:
	var lleva: bool = u.has("carga")
	if lleva: c.soltar = not in_gate(s, x, y) and crates_at(s, x, y) < CAJAS_POR_CASILLA
	else: c.cargar = crate_at(s, x, y)
	for j in range(4):
		var o = unit_at(s, x + DIR_X[j], y + DIR_Y[j])
		if o == null or is_same(o, u) or o.team != "player" or o.has("cosa"): continue
		if o.has("carga") != lleva: (c.pasar if lleva else c.tomar).append(o)


# u cosecha el cantero sano b, donde está parada: se lleva una caja en brazos y, si daba
# dos, la otra queda a sus pies.
static func act_harvest(s: Dictionary, u: Dictionary, b: Dictionary) -> Array:
	var n := yield_of(s, b)
	_poner_estado(s, b, "cosechado")
	var ids := []
	for i in range(n):
		var k := {"id": "%s%d" % [b.id, i + 1], "tipo": "comida", "de": b.id, "x": u.x, "y": u.y, "por": ""}
		s.cajas.append(k)
		ids.append(k.id)
	s.cajas[s.cajas.size() - n].por = u.id
	u["carga"] = ids[0]
	u.acted = true
	var ev := [{"t": "harvest", "id": u.id, "bed": b.id, "x": u.x, "y": u.y, "cajas": ids}]
	gain_xp(s, u, XP_OBJETIVO, ev)
	return ev


# u le prende fuego al cantero infestado b. El fuego no distingue: lastima igual a los bichos
# y a la tripulación que haya adentro, y también a u, si lo prende parado encima.
static func act_burn(s: Dictionary, u: Dictionary, b: Dictionary) -> Array:
	face(u, clampi(u.x, b.x0, b.x1), clampi(u.y, b.y0, b.y1))
	u.acted = true
	var ev := [{"t": "burn", "id": u.id, "bed": b.id}]
	var n := XP_OBJETIVO
	_poner_estado(s, b, "quemado")
	_contar(s, "quemados", 1)
	for e in in_bed(s, b, true) + in_bed(s, b, false):
		var dmg: int = mini(int(e.hp), int(s.plaga.fuego))
		e.hp -= dmg
		ev.append({"t": "scorch", "id": e.id, "dmg": dmg, "hp": e.hp})
		if e.hp <= 0:
			if e.team == "enemy": n += xp_kill(u, e)
			_kill(s, e, ev, "fire")
	_check_result(s, ev)
	gain_xp(s, u, n, ev)
	return ev


# Cuánta comida está a salvo: las cajas que hay en la antesala, en el piso o en brazos de
# alguien parado ahí.
static func food_of(s: Dictionary) -> int:
	return int(supplies(s).get("comida", 0))


# Las cajas que están en la sala o en el umbral, fuera de la antesala: las que todavía se pueden perder.
static func food_out(s: Dictionary) -> int:
	return s.get("cajas", []).size() - food_of(s)


# Avanza la plaga, al final del turno del enjambre: marca los canteros sanos que tengan un
# bicho adentro e infesta los que ya estaban marcados.
static func _avanza_la_plaga(s: Dictionary, ev: Array) -> void:
	for b in s.canteros:
		if b.estado != "sano": continue
		if in_bed(s, b, true).is_empty() or not in_bed(s, b, false).is_empty():
			b.mordido = false
		elif b.mordido:
			_poner_estado(s, b, "infestado")
			b.sale = int(s.turn) + int(s.plaga.every)
			ev.append({"t": "infest", "bed": b.id})
		else:
			b.mordido = true
			ev.append({"t": "bite", "bed": b.id})


# Lo que nace de los canteros infestados.
static func _brotar(s: Dictionary, ev: Array) -> void:
	var vivos := _enjambre_en_pie(s)
	for b in s.canteros:
		if sprout_in(s, b) != 0: continue
		b.sale = int(s.turn) + int(s.plaga.every)
		if vivos >= int(s.spawn.max): continue
		@warning_ignore("integer_division")
		var p = _libre_cerca(s, (int(b.x0) + int(b.x1)) / 2, int(b.y1), b)
		if p == null: continue
		_nace(s, str(b.cls[int(b.out) % b.cls.size()]), p, ev, {"bed": b.id})
		b.out = int(b.out) + 1
		vivos += 1


static func _enjambre_en_pie(s: Dictionary) -> int:
	var n := 0
	for u in s.units:
		if u.team == "enemy" and on_map(u): n += 1
	return n


static func _nace(s: Dictionary, cls: String, p: Array, ev: Array, mas: Dictionary) -> void:
	s.born += 1
	var u := _make_unit({"cls": cls, "team": "enemy", "x": p[0], "y": p[1], "ai": "plaga" if cls == "roedor" else "hunt"}, 0)
	u.id = "%s_n%d" % [cls, s.born]
	u.dir = [0, 1]
	s.units.append(u)
	var e := {"t": "spawn", "id": u.id, "x": p[0], "y": p[1], "breach": -1}
	e.merge(mas)
	ev.append(e)


# La casilla libre más cercana a (x, y) donde se pueda estar parado, fuera de la antesala
# y de las casillas de salvo (claves). Con dentro, solo las de ese cantero. null si no hay.
static func _libre_cerca(s: Dictionary, x: int, y: int, dentro = null, salvo: Dictionary = {}) -> Variant:
	var mejor = null
	var md := 9999
	var occ := occupancy(s)
	var y0: int = dentro.y0 if dentro != null else 0
	var y1: int = dentro.y1 if dentro != null else int(s.h) - 1
	var x0: int = dentro.x0 if dentro != null else 0
	var x1: int = dentro.x1 if dentro != null else int(s.w) - 1
	for ty in range(y0, y1 + 1):
		for tx in range(x0, x1 + 1):
			var k := key(tx, ty)
			if not walkable(s, tx, ty) or VEDADO.has(tile_at(s, tx, ty)) or occ.has(k) or salvo.has(k): continue
			var d: int = absi(tx - x) + absi(ty - y)
			if d < md or (d == md and mejor != null and ty > mejor[1]):       # a igual distancia, hacia la salida
				md = d
				mejor = [tx, ty]
	return mejor


# --- el perforador mayor ---

# Las casillas de un rectángulo [x0, y0, x1, y1].
static func _casillas(r: Array) -> Array:
	var out := []
	for y in range(int(r[1]), int(r[3]) + 1):
		for x in range(int(r[0]), int(r[2]) + 1): out.append([x, y])
	return out


# Lo que hay que despejar: { clave: "paso" o "arbol" }, por dónde va a pasar el perforador y
# dónde va a caer el árbol. Solo desde que rompió el casco y hasta que cruza; si no, vacío.
static func colossus_tiles(s: Dictionary) -> Dictionary:
	var out := {}
	if not s.has("coloso") or not s.coloso.get("dentro", false): return out
	for r in ["carril", "tronco", "copa"]:
		for t in _casillas(s.coloso[r]):
			if walkable(s, t[0], t[1]): out[key(t[0], t[1])] = "arbol" if r in ["tronco", "copa"] else "paso"
	return out


# ¿tiembla el piso? Algo empuja el casco y todavía no entró.
static func rumbles(s: Dictionary) -> bool:
	return s.has("coloso") and int(s.turn) >= int(s.coloso.avisa) and colossus_in(s) > 0


# Turnos que faltan para que rompa el casco: 0 si ya entró. -1 si ya pasó.
static func colossus_in(s: Dictionary) -> int:
	if not s.has("coloso") or s.flags.get("arrasada", false): return -1
	return maxi(0, int(s.coloso.sale) - int(s.turn))


# Turnos que quedan, contando este, para volver a la antesala. 0 si todavía no hay apuro.
static func closing_in(s: Dictionary) -> int:
	if not s.has("coloso") or not s.flags.get("arrasada", false): return 0
	return maxi(1, int(s.coloso.cierra) - int(s.turn) + 1)


# Quién de la tripulación sigue en la sala, fuera de la antesala.
static func still_inside(s: Dictionary) -> Array:
	var out := []
	for u in s.units:
		if u.team == "player" and on_map(u) and not safe(s, u.x, u.y): out.append(u)
	return out


# Se lleva por delante lo que haya en esas casillas: el enjambre muere, la tripulación se
# lastima (sin morir) y sale despedida a un costado, y las cajas del piso se pierden. Con
# empuja, no hay daño para nadie: todo termina a un costado, también el enjambre y las cajas.
static func _arrollar(s: Dictionary, casillas: Array, ev: Array, empuja: bool = false) -> void:
	var toca := {}
	for t in casillas: toca[key(t[0], t[1])] = true
	var paso := toca.duplicate()                  # sale despedida fuera de todo el camino, no a lo que sigue
	for r in ["cuerpo", "carril", "tronco", "copa"]:
		for t in _casillas(s.coloso[r]): paso[key(t[0], t[1])] = true
	for u in s.units.duplicate():
		if not on_map(u) or not toca.has(key(u.x, u.y)): continue
		if u.team == "enemy" and not empuja:
			_kill(s, u, ev, "colossus")
			continue
		var dmg: int = 0 if empuja else mini(int(s.coloso.golpe), int(u.hp) - 1)
		u.hp -= dmg
		var p = _libre_cerca(s, u.x, u.y, null, paso)
		var de := [u.x, u.y]
		if p != null:
			u.x = p[0]
			u.y = p[1]
		ev.append({"t": "trample", "id": u.id, "dmg": dmg, "hp": u.hp, "from": de, "x": u.x, "y": u.y})
	for k in s.cajas.duplicate():
		if k.por == "" and toca.has(key(k.x, k.y)):
			if empuja:
				var ya := paso.duplicate()
				for o in s.cajas: if o.por == "": ya[key(o.x, o.y)] = true
				var p = _libre_cerca(s, k.x, k.y, null, ya)
				if p != null:
					k.x = p[0]
					k.y = p[1]
				continue
			s.cajas.erase(k)
			ev.append({"t": "crate_lost", "caja": k.id, "x": k.x, "y": k.y})


# Rompe el casco y se queda a la entrada, ocupando el paso. Nadie sabía por dónde iba a
# entrar: a quien esté ahí lo empuja a un costado, sin lastimarlo.
static func _sale_el_coloso(s: Dictionary, ev: Array) -> void:
	var c: Dictionary = s.coloso
	c["dentro"] = true
	ev.append({"t": "colossus", "que": "sale", "tiles": _casillas(c.cuerpo)})
	for t in _casillas(c.boca): s.tiles[t[1]][t[0]] = "B"
	var cuerpo := _casillas(c.cuerpo)
	_arrollar(s, cuerpo, ev, true)
	for t in cuerpo: s.tiles[t[1]][t[0]] = "!"


# Cruza hasta el árbol, lo voltea y baja por el piso. Se acabó la cosecha.
static func _cruza_el_coloso(s: Dictionary, ev: Array) -> void:
	var c: Dictionary = s.coloso
	c.dentro = false
	c["cierra"] = int(s.turn) + int(c.turnos)
	s.flags["arrasada"] = true
	ev.append({"t": "colossus", "que": "cruza"})
	var arbol := []
	for y in range(s.h):
		for x in range(s.w):
			if s.tiles[y][x] == "5": arbol.append([x, y])
	var paso: Array = _casillas(c.carril) + _casillas(c.tronco) + _casillas(c.copa)
	var antes: int = ev.size()
	_arrollar(s, paso, ev)
	_contar(s, "arrollados", ev.slice(antes).filter(func(e): return e.t == "die" and e.cause == "colossus").size())
	var perdidos := []
	for b in s.canteros:
		if b.estado == "sano" or b.estado == "infestado":
			if b.estado == "sano": perdidos.append(b.id)
			_poner_estado(s, b, "arrasado")
	for t in _casillas(c.copa):
		if s.tiles[t[1]][t[0]] == "3": s.tiles[t[1]][t[0]] = "4"
	for t in _casillas(c.cuerpo) + _casillas(c.carril): s.tiles[t[1]][t[0]] = "*"
	for t in _casillas(c.tronco): s.tiles[t[1]][t[0]] = "6"
	for t in arbol: s.tiles[t[1]][t[0]] = "7"
	c["hoyo"] = arbol
	ev.append({"t": "razed", "beds": perdidos})


# Lo que sube por el hoyo que dejó.
static func _suben_por_el_hoyo(s: Dictionary, ev: Array) -> void:
	var c: Dictionary = s.coloso
	var vivos := _enjambre_en_pie(s)
	var borde := []
	for t in c.hoyo:
		for j in range(4):
			var x: int = t[0] + DIR_X[j]
			var y: int = t[1] + DIR_Y[j]
			if walkable(s, x, y): borde.append([x, y])
	if borde.is_empty(): return
	for i in range(int(c.brotes)):
		if vivos >= int(s.spawn.max): return
		var cls: String = c.cls[int(s.brotes) % c.cls.size()]
		var desde: Array = borde[(int(s.brotes) * 5) % borde.size()]
		var p = _libre_cerca(s, desde[0], desde[1])
		if p == null: return
		s.brotes += 1
		_nace(s, cls, p, ev, {"hoyo": true})
		vivos += 1


# --- el turno ---

# Sin nada más que cosechar ni que salvar, no hay por qué esperar: el piso empieza a
# temblar antes de tiempo.
static func _adelantar(s: Dictionary) -> void:
	var c: Dictionary = s.coloso
	if int(s.turn) >= int(c.avisa) or beds_in(s, "sano") > 0 or food_out(s) > 0: return
	c.sale = int(c.sale) - (int(c.avisa) - int(s.turn))
	c.avisa = int(s.turn)


static func _fin_de_fase_cosecha(s: Dictionary, ev: Array) -> Array:
	var arrasada: bool = s.flags.get("arrasada", false)
	if s.phase != "enemy":
		if arrasada and still_inside(s).is_empty():
			_cerrar_la_sala(s, ev)                 # están todos: no se espera más
			return ev
		start_phase(s, "enemy")
		ev.append({"t": "phase", "team": "enemy"})
		return ev
	if arrasada:
		if int(s.turn) >= int(s.coloso.cierra):
			_cerrar_la_sala(s, ev)
			return ev
		_suben_por_el_hoyo(s, ev)
	else:
		_avanza_la_plaga(s, ev)
		if int(s.turn) >= int(s.coloso.sale): _cruza_el_coloso(s, ev)
		else: _brotar(s, ev)
	_check_result(s, ev)
	if s.result != null: return ev
	s.turn += 1
	ev.append({"t": "turn", "n": s.turn})
	if not s.flags.get("arrasada", false):
		_adelantar(s)
		if int(s.turn) == int(s.coloso.sale): _sale_el_coloso(s, ev)
		elif int(s.turn) >= int(s.coloso.avisa): ev.append({"t": "tremor", "n": int(s.coloso.sale) - int(s.turn)})
	var arranque := []
	start_phase(s, "player", arranque)
	ev.append({"t": "phase", "team": "player"})
	ev.append_array(arranque)
	return ev


# Se cierra la compuerta de la antesala. Quien haya quedado del otro lado, o en el umbral,
# muere. Lo que los demás tengan en brazos ya está adentro: se apoya y cuenta.
static func _cerrar_la_sala(s: Dictionary, ev: Array) -> void:
	ev.append({"t": "shut"})
	for u in still_inside(s):
		u["adentro"] = true
		_kill(s, u, ev, "room")
	if s.result != null: return
	for u in s.units:
		if u.team != "player" or not on_map(u) or not u.has("carga"): continue
		var k = crate_of(s, u)
		if k != null: _apoyar(s, u, k, ev)
	s.result = "victory"
	s.reason = "cosecha"
	ev.append({"t": "result", "result": "victory", "reason": "cosecha"})


static func _check_cosecha(s: Dictionary, ev: Array) -> void:
	var en_pie := 0
	var ingeniera := false
	for u in s.units:
		if u.team != "player" or not u.alive: continue
		en_pie += 1
		if class_of(u).get("seals", false): ingeniera = true
	if not ingeniera: _relevar(s, ev)
	if en_pie > 0: return
	s.result = "defeat"
	s.reason = "todos"
	ev.append({"t": "result", "result": "defeat", "reason": "todos"})


# ---------- la nave: la garganta ----------
#
# Un capítulo con kind "tunel": la persecución del perforador mayor. Tiene dos partes, cada
# una con su mapa (s.parte dice en cuál se está; los datos, en src/data/tunel.map.js):
#
#   "tunel"
#     Cuatro van en el carro (s.carro): la operadora siempre, y otros tres que elige el
#     jugador (decidir "carro"; ver riders). Son unidades como cualquiera, paradas en las
#     casillas del carro: ahí se mueven, y desde ahí pelean, curan y sellan. El carro lo
#     maneja el jugador, una vez por turno (drive_options y act_drive), sin gastarle el
#     turno a nadie. El perforador va delante (s.presa) y es quien abre el túnel: lo que
#     tiene por delante es la nave, entera ('^'; ver undug). A su paso raja el casco y deja
#     escombro y bichos. Los demás esperan fuera del mapa (reserva: true).
#   "sala"
#     Con el carro adentro se pasa a la antesala de la bodega (_entrar_en_la_sala), y ahí
#     llegan los de la reserva con quien fue a buscarlos (s.rescate) y con quien él despertó.
#     El perforador (s.mayor) mide lo mismo que en el túnel: la cabeza ocupa tres por tres,
#     el resto del cuerpo se arrastra detrás por donde pasó (s.mayor.cola; ver _acomodar) y,
#     delante, la boca ocupa otras tres casillas (mouth_tiles). Es una sola unidad (id
#     "mayor", parada en la del medio de la boca), con la coraza cerrada (coraza: true: no se
#     la puede atacar) salvo mientras está aturdido: ahí se le pega en cualquiera de las tres.
#     Al terminar el turno de la tripulación corre hacia quien esté rociado con el señuelo
#     (charge_plan), y si algo se le cruza se estrella; si no hay a quién seguir, golpea la
#     puerta de la bodega (s.puerta).
#
# En las dos, las grietas abiertas (s.breaches) sueltan enjambre, y con s.casco.max a la vez
# la nave se parte. La espuma (act_foam; s.espuma son las cargas que quedan) sella una
# grieta o levanta una pared.
#
# Cuando cae el perforador deja de llegar enjambre, y falta limpiar la sala.
#
# Si vence la puerta (s.apertura; ver «la puerta vencida») se queda trabado en el vano, y la
# antesala se va a abrir al vacío: hay unos turnos para salir por la compuerta de servicio.
#
# Termina con result "victory" si cayó el perforador y no queda enjambre; "retreat" si se abre
# la antesala o si no queda nadie en el carro (la sala se da por perdida); y "defeat" si la
# nave se parte, si el perforador llega a la bodega o si no queda nadie.

const PIEDRA := {"^": true, "=": true, "{": true, "<": true, ">": true, "[": true, "]": true, "}": true}


static func _crear_tunel(s: Dictionary, chapter: Dictionary) -> void:
	s["kind"] = "tunel"
	s["alturas"] = true
	s["parte"] = "tunel"
	s["breaches"] = []
	s["born"] = 0
	s["decisiones"] = {}
	s["carro"] = Data.ints(chapter.cart.duplicate(true))
	s.carro["movio"] = false
	s["presa"] = Data.ints(chapter.prey.duplicate(true))
	s["rastro"] = Data.ints(chapter.trail.duplicate(true))
	s["casco"] = Data.ints(chapter.hull.duplicate(true))
	s["spawn"] = Data.ints(chapter.spawn.duplicate(true))
	if chapter.has("chase"): s["acoso"] = Data.ints(chapter.chase.duplicate(true))
	s["espuma"] = int(chapter.foam.cargas)
	s["chicle"] = []                              # las paredes de espuma que siguen en pie
	s["gomas"] = Data.ints(chapter.foam.duplicate(true))
	s["aerosol"] = Data.ints(chapter.spray.duplicate(true))
	s["sala"] = Data.ints(chapter.sala.duplicate(true))
	if chapter.has("relief"): s["relief"] = chapter.relief.duplicate(true)
	for u in s.units: u.dir = [1, 0]
	_suplir(s, [])
	if s.has("stand"):                            # si hace falta más tarde, entra ya en la sala
		s.stand.erase("x")
		s.stand.erase("y")
	_revisar_soplete(s)
	var nuestros: int = s.units.filter(func(u): return u.team == "player").size()
	if nuestros <= int(chapter.few.crew):
		s.flags["pocos"] = true
		s["pocos"] = Data.ints(chapter.few.duplicate(true))
		s.spawn["max"] = int(chapter.few.max)
		if nuestros <= int(chapter.few.get("solos", 0)): s.erase("acoso")
		elif s.has("acoso"): s.acoso["every"] = int(chapter.few.get("chase", s.acoso.every))
		s.sala.boca["otro"] = 0
	_quien_rescata(s, chapter)
	_pasar_aerosol(s, null)
	_poner_presa(s)
	_deja_el_rastro(s, [])


# Sigue dormido, en una sala de relevo que no se perdió: se lo puede ir a despertar. Quien
# despierta con el protocolo, sin partida anterior ya está despierto.
static func duerme(s: Dictionary, id: String) -> bool:
	if unit_by_id(s, id) != null or murio(s, id): return false
	if not s.has("legado"): return true
	var l: Dictionary = s.legado
	if l.get("tripulacion", {}).has(id): return false
	for c in l.get("caidos", []) + l.get("presos", []):
		if str(c.id) == id: return false
	return true


# Quién se queda afuera del carro para ir por refuerzos, y a quiénes va a despertar: a todos los
# que sigan dormidos en la sala de relevo (s.rescate.defs). Si esa sala se perdió, a nadie: está
# sellada, con el enjambre adentro, y a los que quedaron ahí se los encuentra en el capítulo 7.
static func _quien_rescata(s: Dictionary, chapter: Dictionary) -> void:
	var r: Dictionary = chapter.rescue
	s["rescate"] = {"por": "", "radio": int(r.radio), "defs": [], "bajas": int(r.bajas)}
	var nuestros: Array = s.units.filter(func(u): return u.team == "player" and u.alive)
	if nuestros.size() < 2: return
	for id in r.por:
		var u = unit_by_id(s, id)
		if u != null and u.alive:
			s.rescate.por = str(id)
			break
	if s.rescate.por == "": return
	for id in r.despierta:
		if not duerme(s, str(id)): continue
		for def in chapter.units:
			if str(def.get("id", "")) == str(id): s.rescate.defs.append(Data.ints(def.duplicate(true)))


# A quiénes va a despertar quien va por refuerzos (una partida guardada de antes trae uno solo).
static func to_wake(s: Dictionary) -> Array:
	var r: Dictionary = s.get("rescate", {})
	return r.get("defs", [r.def] if r.get("def") != null else [])


# ¿Quien va por refuerzos le pide autorización al capitán para despertar a alguien? Sí, si el
# capitán conserva su prestigio: ninguna sala perdida y menos de s.rescate.bajas muertos en
# los capítulos anteriores. Si no, o si el capitán murió, lo decide por su cuenta. Cambia lo
# que se dice (permiso, en src/data/tunel.js), no quién llega.
static func asks_leave(s: Dictionary) -> bool:
	if not _capitan_vivo(s): return false
	var l: Dictionary = s.get("legado", {})
	if int(l.get("prestigio", 0)) < 0: return false
	return l.get("caidos", []).filter(func(c): return not c.get("dormido", false)).size() < int(s.get("rescate", {}).get("bajas", 2))


# ¿hay alguien vivo que maneje el proyector o el aerosol?
static func _hay_operadora(s: Dictionary) -> bool:
	return s.units.any(func(u): return u.team == "player" and u.alive and (int(class_of(u).get("apoyo", 0)) > 0 or u.get("aerosol", false)))


# Sin operadora ni relevo que la reemplace, otro carga con el aerosol.
static func _pasar_aerosol(s: Dictionary, ev) -> void:
	if _hay_operadora(s) or (hace_falta_suplir(s) and (str(s.get("parte", "")) == "tunel" and ev != null)): return
	var mejor = null
	for id in s.aerosol.quien:
		var u = unit_by_id(s, id)
		if u == null or not u.alive or u.team != "player" or u.has("cosa"): continue
		if ev != null and not on_map(u): continue
		if mejor == null: mejor = u
		if str(id) != str(s.get("rescate", {}).get("por", "")):      # de preferencia, no quien va por refuerzos
			mejor = u
			break
	if mejor == null: return
	mejor["aerosol"] = true
	if ev != null: ev.append({"t": "aerosol", "id": mejor.id})


# Quiénes pueden ir en el carro: { fijo: quien va siempre, rescata: quien no va ("" si no hay),
# elige: entre quiénes se elige, cuantos: cuántos de ellos suben }.
static func riders(s: Dictionary) -> Dictionary:
	var fijo := ""
	var rescata := str(s.rescate.por)
	var elige := []
	for u in s.units:
		if u.team != "player" or not u.alive: continue
		if fijo == "" and (int(class_of(u).get("apoyo", 0)) > 0 or u.get("aerosol", false)): fijo = str(u.id)
	if rescata == fijo: rescata = ""
	for u in s.units:
		if u.team != "player" or not u.alive or str(u.id) in [fijo, rescata]: continue
		elige.append(str(u.id))
	return {"fijo": fijo, "rescata": rescata, "elige": elige, "cuantos": mini(int(s.carro.lugares) - 1, elige.size())}


# A quiénes sube el juego si no se elige: primero quien sabe sellar, y después quien más aguanta.
const SUBEN_PRIMERO := ["greta", "maidana", "quiroga", "dante", "robles", "nico", "noemi", "amparo", "ibarra"]

static func default_riders(s: Dictionary) -> Array:
	var r := riders(s)
	var lista: Array = r.elige.duplicate()
	stable_sort(lista, func(a, b):
		var ka := 0 if class_of(unit_by_id(s, a)).get("seals", false) else 1 + SUBEN_PRIMERO.find(a)
		var kb := 0 if class_of(unit_by_id(s, b)).get("seals", false) else 1 + SUBEN_PRIMERO.find(b)
		return ka - kb)
	return lista.slice(0, int(r.cuantos))


# Suben al carro quien va siempre y los elegidos; el resto queda fuera del mapa, en la
# reserva. cuales: ids, en una lista o separados por comas.
static func _subir_al_carro(s: Dictionary, cuales) -> void:
	if not s.has("carro") or s.flags.get("salio", false): return
	var r := riders(s)
	var elegidos := []
	for id in (cuales if cuales is Array else str(cuales).split(",", false)):
		if r.elige.has(str(id)) and not elegidos.has(str(id)) and elegidos.size() < int(r.cuantos): elegidos.append(str(id))
	for id in default_riders(s):
		if elegidos.size() < int(r.cuantos) and not elegidos.has(id): elegidos.append(id)
	if r.fijo != "": elegidos.push_front(str(r.fijo))
	s.flags["salio"] = true
	s.carro["gente"] = elegidos
	var lugares := [[1, 0], [2, 0], [2, 1], [1, 1], [0, 0], [0, 1]]
	for u in s.units:
		if u.team != "player": continue
		var i: int = elegidos.find(str(u.id))
		if i < 0:
			u["reserva"] = true
			u.escaped = true
			continue
		u.x = int(s.carro.x) + lugares[i][0]
		u.y = int(s.carro.y) + lugares[i][1]
		u["sx"] = u.x
		u["sy"] = u.y


# ---------- el carro ----------

const LARGO := 3
const ANCHO := 2

# Las casillas del carro: clave -> true. Vacío si ya no se está en el túnel.
static func cart_tiles(s: Dictionary, x = null, y = null) -> Dictionary:
	var out := {}
	if not s.has("carro") or s.parte != "tunel": return out
	var cx: int = int(s.carro.x) if x == null else x
	var cy: int = int(s.carro.y) if y == null else y
	for j in range(ANCHO):
		for i in range(LARGO): out[key(cx + i, cy + j)] = true
	return out


# Qué hay en el camino del carro si queda con su esquina en (x, y): "" si nada; "pared",
# "escombro", "presa", "frente" (lo que el perforador todavía no abrió) o "perforador" si lo
# frena.
static func _frena_al_carro(s: Dictionary, x: int, y: int) -> Array:
	for j in range(ANCHO):
		for i in range(LARGO):
			var ch := tile_at(s, x + i, y + j)
			if ch == "^": return ["frente", x + i, y + j]
			if ch == " " or PIEDRA.has(ch): return ["pared", x + i, y + j]
			if ch == "!": return ["presa", x + i, y + j]
			if ch == "%" or ch == "$": return ["escombro", x + i, y + j]
	for j in range(ANCHO):
		for i in range(LARGO):
			var o = unit_at(s, x + i, y + j)
			if o != null and o.team == "enemy" and o.cls == "perforador": return ["perforador", x + i, y + j]
	return []


# El mejor camino para avanzar v casillas y correrse dy carriles, un carril por paso como
# mucho: el que no choca y, si no hay, el que llega más lejos. Devuelve { path, choque }.
# Al llegar a la meta se detiene, por rápido que venga: ahí termina el túnel y empieza la
# sala. Si llega antes de correrse esos carriles, path viene vacío: esa manera no existe.
static func _camino_del_carro(s: Dictionary, v: int, dy: int) -> Dictionary:
	var x0: int = s.carro.x
	var y0: int = s.carro.y
	var pasos := absi(dy)
	var signo := _sign(dy)
	var mejor = null
	var corto := false
	# las maneras de repartir los cambios de carril entre los v pasos: con dos como mucho,
	# basta con probarlas todas, de la más temprana a la más tardía
	var maneras := [[]]
	if pasos == 1:
		maneras = range(1, v + 1).map(func(i): return [i])
	elif pasos == 2:
		maneras = []
		for i in range(1, v + 1):
			for j in range(i + 1, v + 1): maneras.append([i, j])
	for m in maneras:
		var path := [[x0, y0]]
		var y := y0
		var choque := []
		for i in range(1, v + 1):
			if x0 + i + LARGO - 2 >= int(s.carro.meta): break      # ya llegó
			if m.has(i): y += signo
			choque = _frena_al_carro(s, x0 + i, y)
			if not choque.is_empty(): break
			path.append([x0 + i, y])
		if choque.is_empty():
			if y == y0 + dy: return {"path": path, "choque": []}
			corto = true
			continue
		if mejor == null or path.size() > mejor.path.size(): mejor = {"path": path, "choque": choque}
	if corto: return {"path": [], "choque": []}
	return mejor if mejor != null else {"path": [[x0, y0]], "choque": []}


# Las maneras de manejar el carro este turno. Cada una: { x, y (dónde queda), v, dy, path,
# choque ([] o [qué, x, y]), arrolla (los bichos que aplasta), llega (entra en la sala) }.
# Vacío si ya se manejó.
static func drive_options(s: Dictionary) -> Array:
	if not s.has("carro") or s.parte != "tunel" or s.carro.movio or not s.flags.get("salio", false): return []
	var c: Dictionary = s.carro
	var out := []
	for v in range(maxi(0, int(c.vel) - int(c.freno)), mini(int(c.tope), int(c.vel) + int(c.cambio)) + 1):
		var giro: int = int(c.giroRapido) if v >= int(c.rapido) else int(c.giro)
		giro = mini(giro, v)
		for dy in range(-giro, giro + 1):
			var o := drive_plan(s, v, dy)
			if o.is_empty(): continue
			out.append(o)
	return out


# Una de ellas. {} si contra la pared no se puede: el carro no se tira solo contra la roca
# si hay otro carril (pero sí va derecho a chocar un escombro, si así se lo manda). {} también
# si no le alcanza el túnel para correrse tantos carriles.
static func drive_plan(s: Dictionary, v: int, dy: int) -> Dictionary:
	var c: Dictionary = s.carro
	var r := _camino_del_carro(s, v, dy)
	if r.path.is_empty(): return {}
	var fin: Array = r.path[r.path.size() - 1]
	var que := str(r.choque[0]) if not r.choque.is_empty() else ""
	if que == "pared" and dy != 0: return {}
	var toca := {}
	for p in r.path.slice(1):
		for j in range(ANCHO):
			for i in range(LARGO): toca[key(p[0] + i, p[1] + j)] = true
	var arrolla := []
	for u in s.units:
		if on_map(u) and u.team == "enemy" and toca.has(key(u.x, u.y)): arrolla.append(u.id)
	return {"x": fin[0], "y": fin[1], "v": v, "dy": dy, "path": r.path, "choque": r.choque, "arrolla": arrolla,
		"llega": int(fin[0]) + LARGO - 1 >= int(c.meta)}


# Maneja el carro: o es una de drive_options.
static func act_drive(s: Dictionary, o: Dictionary, solo: bool = false) -> Array:
	var c: Dictionary = s.carro
	var ev := []
	var de := [int(c.x), int(c.y)]
	var gente := []
	var cab := cart_tiles(s)
	for u in s.units:
		if on_map(u) and u.team == "player" and cab.has(key(u.x, u.y)): gente.append(u)
	c.movio = true
	c.vel = int(o.v)
	if int(o.v) < int(c.rapido): _contar(s, "lentos", 1)
	var dx: int = int(o.x) - int(c.x)
	var dy: int = int(o.y) - int(c.y)
	c.x = int(o.x)
	c.y = int(o.y)
	ev.append({"t": "drive", "from": de, "to": [c.x, c.y], "path": o.path, "v": int(o.v), "solo": solo, "choque": o.choque,
		"ids": gente.map(func(u): return u.id), "arrolla": o.arrolla})
	for u in gente:
		u.x += dx
		u.y += dy
		if u.has("sx"):
			u.sx += dx
			u.sy += dy
	for id in o.arrolla:
		var b = unit_by_id(s, id)
		if b != null and b.alive: _kill(s, b, ev, "cart")
	if not o.choque.is_empty():
		var que := str(o.choque[0])
		var x: int = o.choque[1]
		var y: int = o.choque[2]
		c.vel = 0
		if que == "escombro":
			var rotos := []                       # todo lo que tenía delante, no solo lo primero que tocó
			for j in range(ANCHO):
				var ch := tile_at(s, x, int(c.y) + j)
				if ch == "$": rotos.append_array(_quitar_chicle(s, x, int(c.y) + j))
				elif ch == "%":
					s.tiles[int(c.y) + j][x] = "~"
					rotos.append([x, int(c.y) + j])
			if tile_at(s, x, y) == "%":           # chocó de costado, al cambiar de carril
				s.tiles[y][x] = "~"
				rotos.append([x, y])
			elif tile_at(s, x, y) == "$": rotos.append_array(_quitar_chicle(s, x, y))
			ev.append({"t": "smash", "tiles": rotos})
		elif que == "perforador":
			var p = unit_at(s, x, y)
			p.hp = maxi(0, int(p.hp) - int(c.plancha))
			ev.append({"t": "ram", "id": p.id, "dmg": int(c.plancha), "hp": p.hp})
			if p.hp == 0: _kill(s, p, ev, "cart")
		if not que in ["presa", "frente"]:
			_contar(s, "golpes", 1)
			for u in gente:
				if not u.alive: continue
				var dmg: int = mini(int(c.golpe), int(u.hp) - 1)
				u.hp -= dmg
				ev.append({"t": "bump", "id": u.id, "dmg": dmg, "hp": u.hp})
	return ev


# Lo que falta para que el carro entre en la sala, en casillas.
static func cart_left(s: Dictionary) -> int:
	return maxi(0, int(s.carro.meta) - (int(s.carro.x) + LARGO - 1))


# ---------- el perforador, en el túnel ----------

# ¿la casilla (x, y) sigue siendo nave, sin abrir? El túnel lo abre el perforador, y llega
# hasta su cabeza: en las filas de su cuerpo, hasta adelante; en las de los costados, cada vez
# un poco más atrás, así que el frente es redondo. x0: dónde está su cola (si no se dice, donde
# la tenga ahora; puede ser a medio camino, mientras se lo ve avanzar).
static func undug(s: Dictionary, x: int, y: int, x0: float = -1.0) -> bool:
	if prey_gone(s) and x0 < 0.0: return false
	var p: Dictionary = s.presa
	var y0: int = int(p.y)
	var y1: int = y0 + int(p.ancho) - 1
	return float(x) >= (float(p.x) if x0 < 0.0 else x0) + float(p.largo) - float(maxi(0, maxi(y0 - y, y - y1))) - 0.001


# Pone su cuerpo en el mapa: ocupa el paso y tapa la vista. Lo que tiene por delante es la
# nave, entera; lo que ya pasó, túnel.
static func _poner_presa(s: Dictionary) -> void:
	var p: Dictionary = s.presa
	var cab := cart_tiles(s)
	for y in range(s.h):
		for x in range(s.w):
			if s.tiles[y][x] == "!" or s.tiles[y][x] == "^": s.tiles[y][x] = "~"
			if s.tiles[y][x] == "~" and undug(s, x, y) and not cab.has(key(x, y)) and unit_at(s, x, y) == null: s.tiles[y][x] = "^"
	for j in range(int(p.ancho)):
		for i in range(int(p.largo)):
			var x: int = int(p.x) + i
			var y: int = int(p.y) + j
			if in_map(s, x, y) and s.tiles[y][x] == "~": s.tiles[y][x] = "!"


# ¿ya llegó a la sala?
static func prey_gone(s: Dictionary) -> bool:
	return s.has("presa") and int(s.presa.x) >= int(s.w)


# En cuántos turnos llega a la puerta, contando este. 0 si ya está ahí.
static func prey_in(s: Dictionary) -> int:
	if s.parte != "tunel" or prey_gone(s): return 0
	return ceili(float(int(s.w) - int(s.presa.x)) / float(int(s.presa.paso)))


static func _avanza_la_presa(s: Dictionary, ev: Array) -> void:
	if prey_gone(s):                              # ya está en la sala, y golpea la puerta
		_golpea_la_puerta(s, ev, true)
		return
	var de: int = s.presa.x
	var lento: bool = s.units.any(func(u): return on_map(u) and u.get("senuelo", false))
	s.presa.x = mini(int(s.w), de + (int(s.presa.lento) if lento else int(s.presa.paso)))
	_poner_presa(s)
	ev.append({"t": "prey", "from": de, "to": int(s.presa.x), "lento": lento, "sale": prey_gone(s)})
	_deja_el_rastro(s, ev)


# Lo que ya quedó detrás de su cola aparece en el mapa.
static func _deja_el_rastro(s: Dictionary, ev: Array) -> void:
	var cab := cart_tiles(s)
	var sin_nadie := not can_seal(s)
	for r in s.rastro.duplicate():
		if int(r.x) >= int(s.presa.x): continue
		s.rastro.erase(r)
		var x: int = r.x
		var y: int = r.y
		if r.que == "grieta":
			s["salteadas"] = int(s.get("salteadas", 0)) + 1
			if sin_nadie and int(s.salteadas) % 2 == 0: continue       # sin nadie que selle, el casco cede menos
			_abrir_grieta(s, x, y, ev)
		elif r.que == "escombro":
			if s.tiles[y][x] != "~" or cab.has(key(x, y)) or unit_at(s, x, y) != null: continue
			s.tiles[y][x] = "%"
			ev.append({"t": "debris", "x": x, "y": y})
		elif s.tiles[y][x] == "~" and not cab.has(key(x, y)) and unit_at(s, x, y) == null and _bichos_en_pie(s) < int(s.spawn.max):
			_nace(s, str(r.que), [x, y], ev, {})


# ---------- las grietas ----------

static func _abrir_grieta(s: Dictionary, x: int, y: int, ev: Array) -> void:
	var b := {"id": s.breaches.size(), "x": x, "y": y, "need": int(s.casco.need) * (2 if lento(s) else 1), "done": 0, "open": true, "shut": ">",
		"cls": s.casco.cls, "every": int(s.casco.every), "desde": int(s.turn), "out": s.breaches.size()}
	s.breaches.append(b)
	s.tiles[y][x] = "<"
	ev.append({"t": "crack", "id": b.id, "x": x, "y": y, "open": open_breaches(s).size()})


# Cuántas grietas abiertas a la vez aguanta el casco.
static func hull_max(s: Dictionary) -> int:
	return int(s.casco.max) if can_seal(s) else int(s.casco.sinNadie)


# ¿queda alguien vivo que pueda sellar? (con el soplete, o con espuma)
static func can_seal(s: Dictionary) -> bool:
	if s.units.any(func(u): return u.team == "player" and u.alive and class_of(u).get("seals", false)): return true
	return int(s.get("espuma", 0)) > 0 and _hay_operadora(s)


static func _bichos_en_pie(s: Dictionary) -> int:
	var n := 0
	for u in s.units:
		if u.team == "enemy" and on_map(u) and not u.has("coraza"): n += 1
	return n


# Lo que persigue al carro por el túnel: no depende de las grietas. Aparece por detrás, a la
# vista, y la tripulación tiene un turno para recibirlo.
static func _persiguen(s: Dictionary, ev: Array) -> void:
	if not s.has("acoso") or int(s.turn) < int(s.acoso.desde) or (int(s.turn) - int(s.acoso.desde)) % int(s.acoso.every) != 0: return
	var x: int = maxi(0, int(s.carro.x) - int(s.acoso.detras))
	for i in range(int(s.acoso.n)):
		if _bichos_en_pie(s) >= int(s.spawn.max): return
		s.acoso["van"] = int(s.acoso.get("van", 0)) + 1
		var p = _libre_junto_a(s, x, [2, 6, 4][int(s.acoso.van) % 3], 3)
		if p != null: _nace(s, str(s.acoso.cls[(int(s.acoso.van) - 1) % s.acoso.cls.size()]), p, ev, {"boca": true})


# Lo que sueltan las grietas abiertas y, en la sala, la boca del túnel.
static func _entran_por_las_grietas(s: Dictionary, ev: Array) -> void:
	var tope: int = int(s.spawn.max)
	if fell(s): return                            # muerto el perforador, no llega nadie más
	if s.parte == "sala":
		tope = mini(int(s.sala.boca.max), 99) if not s.flags.get("pocos", false) else int(s.pocos.max)
		var otro: int = int(s.sala.boca.get("otro", 0))
		var veces := 1 + (1 if otro > 0 and int(s.turn) % otro == 0 else 0) + (1 if s.flags.get("furia", false) else 0)
		for i in range(veces):
			if _bichos_en_pie(s) >= tope: return
			var p = _libre_junto_a(s, int(s.sala.boca.x), int(s.sala.boca.y), 4)
			if p == null: break                   # la boca está tapada con espuma
			s["boca"] = int(s.get("boca", 0)) + 1
			_nace(s, str(s.sala.boca.cls[(int(s.boca) - 1) % s.sala.boca.cls.size()]), p, ev, {"boca": true})
	for b in s.breaches:
		if not b.open or int(s.turn) <= int(b.desde) or (int(s.turn) - int(b.desde)) % int(b.every) != 0: continue
		if _bichos_en_pie(s) >= tope: return
		var p = _libre_junto_a(s, int(b.x), int(b.y), 3)
		if p == null: continue
		b.out = int(b.out) + 1
		_nace(s, str(b.cls[int(b.out) % b.cls.size()]), p, ev, {"breach": b.id})


# La casilla libre más cercana a (x, y) a la que se llega caminando desde ahí, a lejos pasos
# como mucho. (x, y) puede ser una pared. null si no hay.
static func _libre_junto_a(s: Dictionary, x: int, y: int, lejos: int) -> Variant:
	var cab := cart_tiles(s)
	var cola := [[x, y, 0]]
	var vistas := {key(x, y): true}
	while not cola.is_empty():
		var p: Array = cola.pop_front()
		if walkable(s, p[0], p[1]) and unit_at(s, p[0], p[1]) == null and not cab.has(key(p[0], p[1])): return [p[0], p[1]]
		if p[2] >= lejos: continue
		for j in range(4):
			var nx: int = p[0] + DIR_X[j]
			var ny: int = p[1] + DIR_Y[j]
			if vistas.has(key(nx, ny)) or not walkable(s, nx, ny) or cab.has(key(nx, ny)): continue
			vistas[key(nx, ny)] = true
			cola.append([nx, ny, p[2] + 1])
	return null


# ---------- la espuma ----------

# Lo propio de la garganta en commands_at: grietas a tiro desde el carro, el señuelo de quien
# lleva el aerosol y la espuma (c.espuma: { breaches, tiles: { clave: true } } o null).
static func _comandos_del_tunel(s: Dictionary, u: Dictionary, x: int, y: int, c: Dictionary, libre: bool) -> void:
	c["espuma"] = null
	if u.team != "player" or not libre: return
	if s.parte == "tunel" and class_of(u).get("seals", false):
		for b in s.breaches:
			var d: int = absi(int(b.x) - x) + absi(int(b.y) - y)
			if b.open and d > 1 and d <= int(s.carro.alcance): c.seal.append(b)
	_comandos_de_espuma(s, u, x, y, c)


# El señuelo de quien lleva el aerosol sin ser operadora, y la espuma.
static func _comandos_de_espuma(s: Dictionary, u: Dictionary, x: int, y: int, c: Dictionary) -> void:
	var lejos := spray_of(s, u)
	if lejos <= 0: return
	if u.get("aerosol", false) and apoyo_of(u) == 0 and uses_left(u, "cebo") > 0:
		for o in s.units:
			if on_map(o) and friendly(o, u) and not o.has("cosa") and not is_same(o, u) and not o.get("senuelo", false) and not o.get("flota", false) and absi(o.x - x) + absi(o.y - y) <= lejos: c.cebo.append(o)
	if int(s.espuma) <= 0: return
	lejos = foam_of(s, u)
	var tiles := {}
	var cab := cart_tiles(s)
	for ty in range(maxi(0, y - lejos), mini(int(s.h) - 1, y + lejos) + 1):
		for tx in range(maxi(0, x - lejos), mini(int(s.w) - 1, x + lejos) + 1):
			if absi(tx - x) + absi(ty - y) > lejos or (tx == x and ty == y): continue
			if _para_espuma(s, tx, ty, cab) and (unit_at(s, tx, ty) == null): tiles[key(tx, ty)] = true
	var grietas: Array = s.breaches.filter(func(b): return b.open and absi(int(b.x) - x) + absi(int(b.y) - y) <= lejos)
	if not tiles.is_empty() or not grietas.is_empty(): c.espuma = {"breaches": grietas, "tiles": tiles}


# Hasta dónde llega u con el aerosol y la espuma. 0 si no los lleva.
static func spray_of(s: Dictionary, u: Dictionary) -> int:
	var n := apoyo_of(u)
	return n if n > 0 else (int(s.aerosol.alcance) if u.get("aerosol", false) else 0)


# Hasta dónde llega u con la espuma de sellado: lo que el aerosol, y Vera una casilla más
# (espuma, en su clase).
static func foam_of(s: Dictionary, u: Dictionary) -> int:
	var n := spray_of(s, u)
	return n + int(class_of(u).get("espuma", 0)) if n > 0 else 0


static func _para_espuma(s: Dictionary, x: int, y: int, cab: Dictionary) -> bool:
	return walkable(s, x, y) and tile_at(s, x, y) != "!" and not cab.has(key(x, y))


# Cuántas casillas ocupa una pared de espuma que eche u, y cuántos turnos dura. Con «Pared larga»,
# dos casillas y un turno más.
static func foam_long(s: Dictionary, u: Dictionary) -> int:
	return int(s.gomas.largo) + (2 if _sabe(u, "paredLarga") else 0)


static func foam_lasts(s: Dictionary, u: Dictionary) -> int:
	return int(s.gomas.dura) + (1 if _sabe(u, "paredLarga") else 0)


# Hacia dónde se extiende la pared si nadie la gira ("x" o "y"): de través a la línea que va de
# u a (x, y).
static func foam_axis(u: Dictionary, x: int, y: int) -> String:
	return "y" if absi(x - int(u.x)) >= absi(y - int(u.y)) else "x"


# Las casillas que taparía una pared de espuma echada en (x, y) por u: hasta foam_long(), a lo
# largo de eje (vacío: el de foam_axis). Se saltea lo ocupado.
static func foam_tiles(s: Dictionary, u: Dictionary, x: int, y: int, eje: String = "") -> Array:
	var cab := cart_tiles(s)
	var paso := [0, 1] if (eje if eje != "" else foam_axis(u, x, y)) == "y" else [1, 0]
	var out := []
	@warning_ignore("integer_division")
	var medio: int = foam_long(s, u) / 2
	for i in range(-medio, medio + 1):
		var tx: int = x + paso[0] * i
		var ty: int = y + paso[1] * i
		if _para_espuma(s, tx, ty, cab) and unit_at(s, tx, ty) == null: out.append([tx, ty])
	return out


# u echa una carga de espuma: sobre una grieta abierta la sella; en el piso levanta una
# pared a lo largo de eje (ver foam_tiles), que dura foam_lasts() turnos.
static func act_foam(s: Dictionary, u: Dictionary, x: int, y: int, eje: String = "") -> Array:
	var ev := []
	var b = breach_at(s, x, y)
	face(u, x, y)
	s.espuma = int(s.espuma) - 1
	if b != null and b.open:
		@warning_ignore("integer_division")
		b.done = mini(int(b.need), int(b.done) + int(b.need) / int(b.get("cargas", 1)))      # cargas: cuántas de espuma lleva cerrarla
		if int(b.done) >= int(b.need):
			b.open = false
			b["sealed"] = true
			s.tiles[y][x] = b.get("shut", ">")
		ev.append({"t": "foam", "id": u.id, "tiles": [[x, y]], "breach": b.id, "left": s.espuma})
		ev.append({"t": "seal", "id": b.id, "x": x, "y": y, "by": u.id, "done": b.done, "need": b.need, "closed": not b.open, "espuma": true})
		_cede_la_chapa(s, b, ev)
		if s.has("cuerdas"): _check_result(s, ev)
	else:
		var tiles := foam_tiles(s, u, x, y, eje)
		var bajo := tiles.map(func(t): return s.tiles[t[1]][t[0]])
		for t in tiles: s.tiles[t[1]][t[0]] = "$"
		s.chicle.append({"tiles": tiles, "bajo": bajo, "hasta": int(s.turn) + foam_lasts(s, u)})
		ev.append({"t": "foam", "id": u.id, "tiles": tiles, "breach": -1, "left": s.espuma})
	u.acted = true
	gain_xp(s, u, XP_APOYO, ev)
	if _sabe(u, "apoyoYPaso"): _con_resto(s, u, ev)
	return _irradia(s, ev)


# Saca la pared de espuma que pasa por (x, y), entera. Devuelve sus casillas.
static func _quitar_chicle(s: Dictionary, x: int, y: int) -> Array:
	for g in s.chicle.duplicate():
		if not g.tiles.any(func(t): return int(t[0]) == x and int(t[1]) == y): continue
		for i in range(g.tiles.size()): s.tiles[int(g.tiles[i][1])][int(g.tiles[i][0])] = g.bajo[i]
		s.chicle.erase(g)
		return g.tiles
	return []


static func _se_deshace_la_espuma(s: Dictionary, ev: Array) -> void:
	for g in s.chicle.duplicate():
		if int(s.turn) < int(g.hasta): continue
		var tiles := _quitar_chicle(s, int(g.tiles[0][0]), int(g.tiles[0][1]))
		ev.append({"t": "foam_end", "tiles": tiles})


# ---------- la antesala de la bodega ----------

# El carro sale del túnel: cambia el mapa. Bajan los que venían en él, y por la compuerta de
# servicio llegan los de la reserva. Lo que quedó sin sellar atrás asoma aquí.
static func _entrar_en_la_sala(s: Dictionary, ev: Array) -> void:
	var d: Dictionary = s.sala
	var abiertas := open_breaches(s).size()
	for u in s.units:                             # el enjambre del túnel queda atrás
		if u.team == "enemy" and on_map(u): u.escaped = true
	for u in s.units:
		u.erase("senuelo")
		u.erase("burbuja")
		u.erase("rebota")
		if u.has("usos"): u.usos.erase("cebo")     # en el carro hay repuesto: los que se gastaron en el túnel no faltan acá
	s.parte = "sala"
	s["llego"] = int(s.turn)
	var cuentas: Dictionary = s.get("cuentas", {})
	if int(cuentas.get("golpes", 0)) + int(cuentas.get("lentos", 0)) == 0: _contar(s, "cruzo", 1)
	s.tiles = d.rows.map(func(r): return Array(str(r).split("")))
	s.w = str(d.rows[0]).length()
	s.h = d.rows.size()
	s.chicle = []
	s.rastro = []
	s.breaches = []
	s["columnas"] = d.columnas.duplicate(true)
	for i in range(mini(abiertas, d.arrastre.size())): _abrir_grieta(s, int(d.arrastre[i][0]), int(d.arrastre[i][1]), [])
	if not s.has("puerta"): _hacer_puerta(s)
	var bajan := []
	var i := 0
	for u in s.units:
		if u.team != "player" or not on_map(u): continue
		_dejar_en(s, u, d.bajan[i % d.bajan.size()], [1, 0])
		bajan.append(u.id)
		i += 1
	var def := {"cls": "mayor", "team": "enemy", "id": "mayor", "x": 0, "y": 0}
	var m := _make_unit(def, 0)
	m["coraza"] = true
	if s.flags.get("pocos", false):
		@warning_ignore("integer_division")
		m.maxhp = int(m.maxhp) * int(s.pocos.vida) / 100
		m.hp = m.maxhp
	s.units.append(m)
	s["mayor"] = {"x": int(d.mayor.x), "y": int(d.mayor.y), "dir": [1, 0], "bajo": {}}
	_poner_mayor(s, int(d.mayor.x), int(d.mayor.y), [1, 0])
	for e in d.units:
		if s.flags.get("pocos", false) and (e.cls == "cortador" or e.get("muchos", false)): continue
		_nace(s, str(e.cls), [int(e.x), int(e.y)], [], {})
	ev.append({"t": "hall", "bajan": bajan, "grietas": mini(abiertas, d.arrastre.size())})
	_llegan_los_refuerzos(s, ev)


static func _hacer_puerta(s: Dictionary) -> void:
	s["puerta"] = Data.ints(s.sala.puerta.duplicate(true))
	s.puerta["max"] = int(s.puerta.hp)


static func _dejar_en(s: Dictionary, u: Dictionary, p: Array, dir: Array) -> void:
	var libre = _lugar_cerca(s, int(p[0]), int(p[1]))
	u.x = int(libre[0]) if libre != null else int(p[0])
	u.y = int(libre[1]) if libre != null else int(p[1])
	u.home = [u.x, u.y]
	u["sx"] = u.x
	u["sy"] = u.y
	u.dir = dir.duplicate()


# Llega quien fue por refuerzos con los que no iban en el carro y con quien despertó. Nadie
# que duerma aparece solo: si no queda quien vaya a despertarlo, sigue dormido.
static func _llegan_los_refuerzos(s: Dictionary, ev: Array) -> void:
	var d: Dictionary = s.sala
	var por = unit_by_id(s, str(s.rescate.por)) if str(s.rescate.por) != "" else null
	var llegan := []
	var despiertan := []
	for u in s.units:
		if u.get("reserva", false) and u.alive: llegan.append(u)
	stable_sort(llegan, func(a, b): return (0 if a.id == str(s.rescate.por) else 1) - (0 if b.id == str(s.rescate.por) else 1))
	if por != null and por.alive:
		for def in to_wake(s):
			var u := _make_unit(def, 0)
			_recordar_ficha(s, u)
			if s.flags.get("adrenalina", false): u["adre"] = 1
			if s.has("racion"): _servir(u, str(s.racion))
			s.units.append(u)
			despiertan.append(str(u.id))
			llegan.insert(despiertan.size(), u)
			s.flags["desperto_%s" % u.id] = true
	var i := 0
	for u in llegan:
		u.escaped = true                          # hasta tener lugar, no estorba
	for u in llegan:
		_dejar_en(s, u, d.llegan[i % d.llegan.size()], [1, 0])
		u.escaped = false
		u.erase("reserva")
		i += 1
	if s.has("stand"):                            # y Vera, si la operadora no llegó hasta aquí
		s.stand["x"] = int(d.suplente[0])
		s.stand["y"] = int(d.suplente[1])
	if not llegan.is_empty(): s.flags["refuerzos"] = true
	if llegan.size() == 1: s.flags["llego_solo"] = true
	ev.append({"t": "reinforce", "ids": llegan.map(func(u): return u.id), "por": str(por.id) if por != null and por.alive else "", "despiertan": despiertan})
	_suplir(s, ev)
	_pasar_aerosol(s, ev)


# --- el perforador mayor, en la sala ---

# ¿ya cayó? Desde ahí, falta limpiar la sala.
static func fell(s: Dictionary) -> bool:
	if not s.has("mayor"): return false
	var m = unit_by_id(s, "mayor")
	return m != null and not m.alive


# La casilla (x, y) sin su cuerpo encima.
static func floor_at(s: Dictionary, x: int, y: int) -> String:
	if s.has("mayor") and s.mayor.bajo.has(str(key(x, y))): return s.mayor.bajo[str(key(x, y))]
	return tile_at(s, x, y)


# Cuánto cuerpo arrastra, en casillas, detrás del centro de la cabeza; hasta dónde es tan
# ancho como ella (tres casillas; de ahí para atrás, una), y su largo en el túnel.
const CUERPO := 9.0
const CUERPO_ANCHO := 6.01
const LARGO_PRESA := 11
const RUMBOS := [[1, 0], [1, 1], [0, 1], [-1, 1], [-1, 0], [-1, -1], [0, -1], [1, -1]]


static func _tramo(a: Array, b: Array) -> float:
	return 1.4142 if int(a[0]) != int(b[0]) and int(a[1]) != int(b[1]) else 1.0


# Las casillas que ocupa el cuerpo tendido por cola (la primera, el centro de la cabeza):
# clave -> a qué distancia de la cabeza está.
static func _casillas_de(cola: Array) -> Dictionary:
	var out := {}
	var d := 0.0
	for i in range(cola.size()):
		if i > 0: d += _tramo(cola[i - 1], cola[i])
		if d > CUERPO + 0.5: break
		_sumar_casillas(out, cola[i], d)
	return out


static func _sumar_casillas(out: Dictionary, c: Array, d: float) -> void:
	var r := 1 if d <= CUERPO_ANCHO else 0
	for y in range(int(c[1]) - r, int(c[1]) + r + 1):
		for x in range(int(c[0]) - r, int(c[0]) + r + 1):
			if not out.has(key(x, y)): out[key(x, y)] = d


# Cómo queda tendido el cuerpo cuando la cabeza se detiene. anduvo: por dónde vino, desde donde
# está ahora hacia atrás. Lo que no entra en ese tramo, o taparía la boca (la cabeza se volvió
# sobre sí misma), se acomoda: tuerce y busca un lugar libre, sin columnas, sin nadie y sin
# montarse, si puede, sobre el resto. El cuello sale siempre derecho para atrás o, como mucho,
# en diagonal: para mirar a un costado dobla el cuerpo, de a poco, y no solo la cabeza.
# vieja: cómo estaba tendido antes. Devuelve la cola nueva.
static func _acomodar(s: Dictionary, anduvo: Array, vieja: Array, dir: Array, boca: Array) -> Array:
	var prohibido := {}                           # la boca, y lo que conviene dejar libre para llegar a ella
	var estorba := {}
	for c in boca:
		prohibido[key(c[0], c[1])] = true
		for y in range(c[1] - 1, c[1] + 2):
			for x in range(c[0] - 1, c[0] + 2): estorba[key(x, y)] = true
	var base := [anduvo[0]]
	var largo := [0.0]
	var viene := [-int(dir[0]), -int(dir[1])]     # hacia dónde sale el cuerpo de lo que ya está puesto
	for i in range(1, anduvo.size()):
		var va := [signi(int(anduvo[i][0]) - int(anduvo[i - 1][0])), signi(int(anduvo[i][1]) - int(anduvo[i - 1][1]))]
		if _dobla(viene, va) > 1: break
		viene = va
		var d: float = largo[-1] + _tramo(anduvo[i - 1], anduvo[i])
		var pisa := {}
		_sumar_casillas(pisa, anduvo[i], d)
		if pisa.keys().any(func(k): return prohibido.has(k)): break
		largo.append(d)
		base.append(anduvo[i])
		if d >= CUERPO: return base
	vieja = anduvo.slice(1) + vieja               # si hay que torcer, cerca de por donde vino
	var ya := _casillas_de(base)
	var gente := {}
	for u in s.units:
		if on_map(u) and not u.has("coraza") and not ya.has(key(u.x, u.y)): gente[key(u.x, u.y)] = 60.0 if u.team != "enemy" else 6.0
	for giros in [[0, 1, -1], [0, 1, -1, 2, -2]]:  # un codo de golpe, solo si no hay otra manera
		for n in range(base.size(), 0, -1):         # y suelta de lo andado lo menos posible
			var out := _tenderse(s, base.slice(0, n), largo.slice(0, n), dir, prohibido, estorba, gente, vieja, giros)
			if not out.is_empty(): return out
	return base                                   # sin lugar, el resto se mete en el piso


# Cuánto dobla de un rumbo a otro, en octavos de vuelta: 0 sigue derecho, 4 vuelve para atrás.
static func _dobla(a: Array, b: Array) -> int:
	var n := posmod(RUMBOS.find(b) - RUMBOS.find(a), 8)
	return mini(n, 8 - n)


# La mejor manera de seguir base hasta el largo entero; vacía si no hay ninguna. Prueba de a un
# paso, y en cada uno se queda con las mejores.
static func _tenderse(s: Dictionary, base: Array, largo: Array, dir: Array, prohibido: Dictionary, estorba: Dictionary, gente: Dictionary, vieja: Array, giros: Array) -> Array:
	var de := [-int(dir[0]), -int(dir[1])]        # hacia dónde sigue el cuerpo
	if base.size() > 1: de = [signi(int(base[-1][0]) - int(base[-2][0])), signi(int(base[-1][1]) - int(base[-2][1]))]
	var haz := [{"c": base, "l": largo, "r": RUMBOS.find(de), "p": 0.0}]
	var mejor = null
	while not haz.is_empty():
		var otros := []
		for h in haz:
			for giro in giros:
				var r: int = posmod(int(h.r) + giro, 8)
				var fin: Array = h.c[-1]
				var p := [int(fin[0]) + int(RUMBOS[r][0]), int(fin[1]) + int(RUMBOS[r][1])]
				var d: float = h.l[-1] + _tramo(fin, p)
				var precio := _precio_del_tramo(s, h, p, d, prohibido, estorba, gente, vieja)
				if precio < 0.0: continue
				var n := {"c": h.c + [p], "l": h.l + [d], "r": r, "p": h.p + precio + 0.7 * giro * giro}
				if d < CUERPO: otros.append(n)
				elif mejor == null or n.p < mejor.p: mejor = n
		stable_sort(otros, func(a, b): return -1 if a.p < b.p else (1 if a.p > b.p else 0))
		haz = otros.slice(0, 26)
	return mejor.c if mejor != null else []


# Lo que cuesta seguir el cuerpo hasta p, a distancia d de la cabeza; menos de cero, no se puede.
static func _precio_del_tramo(s: Dictionary, h: Dictionary, p: Array, d: float, prohibido: Dictionary, estorba: Dictionary, gente: Dictionary, vieja: Array) -> float:
	var ancho := d <= CUERPO_ANCHO
	if ancho:
		if not _cabe_mayor(s, p[0], p[1]) or not _se_estrella(s, p[0], p[1]).is_empty(): return -1.0
	elif not Data.WALKABLE.has(floor_at(s, p[0], p[1])): return -1.0
	var precio := 0.0
	var toca := {}
	_sumar_casillas(toca, p, d)
	for k in toca:
		if prohibido.has(k): return -1.0
		if estorba.has(k): precio += 1.5
		precio += gente.get(k, 0.0)
	for i in range(h.c.size()):                   # montado sobre un tramo de más adelante
		if d - h.l[i] > 3.3 and maxi(absi(int(h.c[i][0]) - p[0]), absi(int(h.c[i][1]) - p[1])) <= (2 if ancho else 1): precio += 4.0
	if not vieja.is_empty():                      # mejor cerca de donde ya estaba
		var cerca := 99
		for v in vieja: cerca = mini(cerca, maxi(absi(int(v[0]) - p[0]), absi(int(v[1]) - p[1])))
		precio += 0.2 * cerca
	return precio


static func _levantar_mayor(s: Dictionary) -> void:
	for k in s.mayor.bajo: s.tiles[key_y(int(k))][key_x(int(k))] = s.mayor.bajo[k]
	s.mayor.bajo = {}
	s.mayor["boca"] = []


# Las casillas que ocupa la boca del perforador mayor: las tres que tiene delante, menos las
# que caigan en una pared o una columna. Nadie se para ahí, y mientras está aturdido se le
# pega en cualquiera de ellas. Vacía mientras corre, o si murió.
static func mouth_tiles(s: Dictionary) -> Array:
	if not s.has("mayor"): return []
	var m = unit_by_id(s, "mayor")
	if m == null or not m.alive or m.x < 0: return []
	if not s.mayor.has("boca"): s.mayor["boca"] = _boca_en(s, int(s.mayor.x), int(s.mayor.y), s.mayor.dir)
	return s.mayor.boca


# Con el centro en (cx, cy) y mirando hacia dir. choque: contra qué se estrelló ([qué, x, y]),
# que para entonces ya no está.
static func _boca_en(s: Dictionary, cx: int, cy: int, dir: Array, choque: Array = []) -> Array:
	var out := []
	for k in [0, -1, 1]:
		var x: int = cx + int(dir[0]) * 2 - int(dir[1]) * k
		var y: int = cy + int(dir[1]) * 2 + int(dir[0]) * k
		if _pisable(s, x, y, choque): out.append([x, y])
	return out


static func _pisable(s: Dictionary, x: int, y: int, choque: Array) -> bool:
	var ch := floor_at(s, x, y)
	if Data.WALKABLE.has(ch): return true
	if choque.is_empty(): return false
	return (ch == "|" and x == int(choque[1]) and y == int(choque[2])) or (ch == "@" and str(choque[0]) == "carro") or (ch == "$" and str(choque[0]) == "espuma")


# De las casillas de la boca, la más cercana a la que llega el arma w desde (x, y). [] si a ninguna.
static func mouth_reached(s: Dictionary, w: Dictionary, x: int, y: int) -> Array:
	var mejor := []
	var md := 99
	for c in mouth_tiles(s):
		var d: int = absi(c[0] - x) + absi(c[1] - y)
		if d < md and weapon_reaches(s, w, x, y, c[0], c[1]):
			mejor = c
			md = d
	return mejor


# Hacia dónde queda mirando si llega a (cx, cy) yendo hacia dir: hacia ahí o, si adelante no
# hay dónde (una pared), hacia donde sí.
static func _mira_hacia(s: Dictionary, cx: int, cy: int, dir: Array, choque: Array = []) -> Array:
	if s.has("apertura"): return [int(dir[0]), int(dir[1])]      # trabado en la puerta, no la da vuelta
	var lados := [dir]
	for d in DIRS:
		if d != dir: lados.append([d[0], d[1]])
	for d in lados:
		if _pisable(s, cx + int(d[0]) * 2, cy + int(d[1]) * 2, choque): return [int(d[0]), int(d[1])]
	return [int(dir[0]), int(dir[1])]


# ¿Entra la boca delante de donde termina path, sin torcer la cabeza?
static func _boca_libre(s: Dictionary, path: Array, choque: Array) -> bool:
	var fin: Array = path[-1]
	var va := [int(fin[0]) - int(path[-2][0]), int(fin[1]) - int(path[-2][1])]
	return (va[0] != 0 and _pisable(s, int(fin[0]) + va[0] * 2, int(fin[1]), choque)) or (va[1] != 0 and _pisable(s, int(fin[0]), int(fin[1]) + va[1] * 2, choque))


# Hacia dónde queda mirando al terminar una carrera: hacia donde iba. Si roza una columna con
# el costado no da vuelta la cabeza para mirarla: lo que tiene delante (meta) solo decide
# cuando venía en diagonal, o si no llegó a moverse.
static func _mira_al_llegar(s: Dictionary, path: Array, meta: Array, choque: Array) -> Array:
	var fin: Array = path[-1]
	var de: Array = path[maxi(0, path.size() - 4)]
	var iba := Vector2(int(fin[0]) - int(de[0]), int(fin[1]) - int(de[1])).normalized()
	var va := Vector2(int(meta[0]) - int(fin[0]), int(meta[1]) - int(fin[1])).normalized()
	var lados := []
	for d in DIRS:
		var v := Vector2(int(d[0]), int(d[1]))
		lados.append({"d": [int(d[0]), int(d[1])], "p": iba.dot(v) + 0.2 * va.dot(v)})
	stable_sort(lados, func(a, b): return -1 if a.p > b.p + 0.001 else (1 if b.p > a.p + 0.001 else 0))
	for l in lados:
		if _pisable(s, int(fin[0]) + int(l.d[0]) * 2, int(fin[1]) + int(l.d[1]) * 2, choque): return l.d
	return lados[0].d


# Deja la cabeza, tres por tres, con centro en (cx, cy) y mirando hacia dir, la boca en las tres
# casillas de adelante (su unidad queda en la del medio) y el resto del cuerpo detrás, por
# donde vino (camino: los centros por los que pasó, en orden).
static func _poner_mayor(s: Dictionary, cx: int, cy: int, dir: Array, camino: Array = []) -> void:
	_levantar_mayor(s)
	var m = unit_by_id(s, "mayor")
	dir = _mira_hacia(s, cx, cy, dir)
	s.mayor.x = cx
	s.mayor.y = cy
	s.mayor.dir = [int(dir[0]), int(dir[1])]
	s.mayor["boca"] = _boca_en(s, cx, cy, s.mayor.dir)
	var anduvo := camino.duplicate()
	anduvo.reverse()
	if anduvo.is_empty(): anduvo = [[cx, cy]]
	s.mayor["cola"] = _acomodar(s, anduvo, s.mayor.get("cola", []), s.mayor.dir, s.mayor.boca)
	for k in _casillas_de(s.mayor.cola):
		var x: int = key_x(k)
		var y: int = key_y(k)
		if not Data.WALKABLE.has(s.tiles[y][x]): continue
		s.mayor.bajo[str(k)] = s.tiles[y][x]
		s.tiles[y][x] = "!"
	m.x = cx + int(dir[0]) * 2
	m.y = cy + int(dir[1]) * 2
	m.dir = s.mayor.dir.duplicate()


# ¿Puede estar su cuerpo con el centro en (cx, cy)? Las columnas, la espuma y el carro no
# cuentan como pared: de eso se ocupa quien pregunta.
static func _cabe_mayor(s: Dictionary, cx: int, cy: int) -> bool:
	for y in range(cy - 1, cy + 2):
		for x in range(cx - 1, cx + 2):
			var ch := floor_at(s, x, y)
			if ch == " " or PIEDRA.has(ch): return false
	return true


# Contra qué se estrella con el centro en (cx, cy): [] o [qué, x, y].
static func _se_estrella(s: Dictionary, cx: int, cy: int) -> Array:
	for y in range(cy - 1, cy + 2):
		for x in range(cx - 1, cx + 2):
			match floor_at(s, x, y):
				"|": return ["columna", x, y]
				"@": return ["carro", x, y]
				"$": return ["espuma", x, y]
	return []


# La embestida contra u, parado donde esté (o en (tx, ty)): { path: [[centro x, centro y], …],
# choque ([] o [qué, x, y]), aturde, pega (lo alcanza), pasa: [ids que se lleva por delante],
# tiles: { clave: true }, todo lo que barre, dir: hacia dónde queda mirando, boca: las
# casillas que ocupa su boca al frenar }.
static func charge_plan(s: Dictionary, u: Dictionary, tx = null, ty = null) -> Dictionary:
	if tx == null: tx = u.x
	if ty == null: ty = u.y
	var cx: int = s.mayor.x
	var cy: int = s.mayor.y
	var dx: int = tx - cx
	var dy: int = ty - cy
	var n := maxi(absi(dx), absi(dy))
	var path := [[cx, cy]]
	var choque := []
	var pega := false
	var tiles := {}
	var base := n + 2 * n * n                     # redondeo con enteros, como en line_of_sight
	for i in range(1, n + 1):
		@warning_ignore("integer_division")
		var px: int = cx + (2 * dx * i + base) / (2 * n) - n
		@warning_ignore("integer_division")
		var py: int = cy + (2 * dy * i + base) / (2 * n) - n
		var antes: Array = path[path.size() - 1]
		if not _cabe_mayor(s, px, py):            # contra un muro se desliza, si puede
			if _cabe_mayor(s, px, antes[1]): py = antes[1]
			elif _cabe_mayor(s, antes[0], py): px = antes[0]
			else: break
		if px == antes[0] and py == antes[1]: continue
		choque = _se_estrella(s, px, py)
		if not choque.is_empty():
			tiles[key(int(choque[1]), int(choque[2]))] = true
			break
		path.append([px, py])
		for y in range(py - 1, py + 2):
			for x in range(px - 1, px + 2): tiles[key(x, y)] = true
		if absi(tx - px) <= 1 and absi(ty - py) <= 1:
			pega = true
			break
	var corrio := path.size() - 1
	if path.size() > 2 and not _boca_libre(s, path, choque): path.pop_back()      # contra la pared frena antes: la boca necesita lugar
	var fin: Array = path[path.size() - 1]
	if choque.is_empty() and not pega and absi(tx - fin[0]) <= 2 and absi(ty - fin[1]) <= 2: pega = true      # pegado a él, lo alcanza con la cabeza
	var dir := _mira_al_llegar(s, path, [int(choque[1]), int(choque[2])] if not choque.is_empty() else [tx, ty], choque)
	var boca := _boca_en(s, fin[0], fin[1], dir, choque)
	var pasa := []
	for o in s.units:
		if on_map(o) and not o.has("coraza") and not is_same(o, u) and (tiles.has(key(o.x, o.y)) or boca.has([o.x, o.y])): pasa.append(o.id)
	return {"path": path, "choque": choque, "aturde": not choque.is_empty() and corrio >= int(s.sala.mayor.carrera), "pega": pega, "pasa": pasa, "tiles": tiles, "dir": dir, "boca": boca}


# A quién va a perseguir al terminar este turno: el rociado que tenga más cerca. null si a
# nadie, o si está aturdido.
static func prey_of_mayor(s: Dictionary) -> Variant:
	if s.get("parte") != "sala" or s.result != null or s.has("apertura"): return null
	var m = unit_by_id(s, "mayor")
	if m == null or not m.alive or not m.coraza: return null
	var mejor = null
	var md := 999
	for u in s.units:
		if not on_map(u) or u.team == "enemy" or not u.get("senuelo", false): continue
		var d: int = maxi(absi(u.x - int(s.mayor.x)), absi(u.y - int(s.mayor.y)))
		if d < md:
			mejor = u
			md = d
	return mejor


# Lo que hace al terminar el turno de la tripulación.
static func _turno_del_mayor(s: Dictionary, ev: Array) -> void:
	if s.has("apertura"):
		_corre_la_cuenta(s, ev)
		return
	var m = unit_by_id(s, "mayor")
	if m == null or not m.alive: return
	if not m.coraza:                              # se le pasa el golpe
		m.coraza = true
		m.stun = 0
		ev.append({"t": "boss_up", "id": m.id})
		return
	var u = prey_of_mayor(s)
	if u != null:
		var p := charge_plan(s, u)
		if p.pega or not p.choque.is_empty():
			_embiste(s, m, u, p, ev)
			return
	_va_a_la_puerta(s, m, ev)


static func _embiste(s: Dictionary, m: Dictionary, u: Dictionary, p: Dictionary, ev: Array) -> void:
	var d: Dictionary = s.sala.mayor
	var fin: Array = p.path[p.path.size() - 1]
	var dir: Array = p.dir
	var de := [int(s.mayor.x), int(s.mayor.y)]
	_contar(s, "carnada", 1, "propia" if apoyo_of(u) > 0 and str(u.get("rocio", "")) == str(u.id) else "ajena")
	_levantar_mayor(s)
	m.x = -9                                      # mientras corre no ocupa ninguna casilla
	var e := {"t": "charge", "id": m.id, "a": u.id, "from": de, "path": p.path, "dir": dir, "choque": p.choque, "aturde": p.aturde, "tiles": []}
	ev.append(e)
	if not p.choque.is_empty():
		var que := str(p.choque[0])
		var x: int = p.choque[1]
		var y: int = p.choque[2]
		if que == "columna":
			s.tiles[y][x] = ";"
			_contar(s, "rotas", 1)
		elif que == "carro":
			for ty in range(s.h):
				for tx in range(s.w):
					if s.tiles[ty][tx] == "@":
						s.tiles[ty][tx] = ","
						e.tiles.append([tx, ty])
		else: e.tiles = _quitar_chicle(s, x, y)
	_poner_mayor(s, fin[0], fin[1], dir, p.path)
	e["dir"] = s.mayor.dir.duplicate()
	e["head"] = [m.x, m.y]
	e["cola"] = s.mayor.cola.duplicate(true)
	for id in p.pasa: _se_lleva(s, unit_by_id(s, id), int(d.paso), ev)
	if p.pega: _se_lleva(s, u, int(d.golpe), ev)
	for o in _bajo_la_boca(s, m): _se_lleva(s, o, int(d.paso), ev)      # y a quien quede justo debajo de la boca
	for o in _bajo_el_cuerpo(s, m): _correr_de_lugar(s, o, ev)          # al resto, el cuerpo que se acomoda solo lo empuja
	if s.result != null or p.choque.is_empty(): return
	var dmg: int = int(d.chicle) if str(p.choque[0]) == "espuma" else int(d.choque)
	var ultimo: bool = p.aturde and int(m.hp) <= dmg      # muere del choque: ya no habría cuándo sellar lo que rajara
	if str(p.choque[0]) == "columna":
		for c in s.columnas:
			if int(c.x) == int(p.choque[1]) and int(c.y) == int(p.choque[2]):
				c["rota"] = true
				if not ultimo: _abrir_grieta(s, int(c.grieta[0]), int(c.grieta[1]), ev)
	if p.aturde:
		s.mayor["choques"] = int(s.mayor.get("choques", 0)) + 1
		m.hp = maxi(0, int(m.hp) - dmg)
		m.coraza = false
		m.stun = 1
		ev.append({"t": "crash", "id": m.id, "dmg": dmg, "hp": m.hp, "que": str(p.choque[0]), "x": int(p.choque[1]), "y": int(p.choque[2])})
		if m.hp == 0: _kill(s, m, ev, "crash")
		else: _enfurecer(s, m, ev)
	_check_result(s, ev)


# Con media vida o menos se enfurece: por la boca del túnel entra uno más por turno.
static func _enfurecer(s: Dictionary, m: Dictionary, ev: Array) -> void:
	if s.flags.get("furia", false) or not m.alive or int(m.hp) * 2 > int(m.maxhp): return
	s.flags["furia"] = true
	ev.append({"t": "fury", "id": m.id})


# De las cuatro direcciones, la que va de a hacia b.
static func _hacia(a: Array, b: Array) -> Array:
	var dx: int = int(b[0]) - int(a[0])
	var dy: int = int(b[1]) - int(a[1])
	if absi(dx) >= absi(dy): return [1 if dx >= 0 else -1, 0]
	return [0, 1 if dy >= 0 else -1]


static func _bajo_el_cuerpo(s: Dictionary, m: Dictionary) -> Array:
	return s.units.filter(func(u): return on_map(u) and not is_same(u, m) and tile_at(s, u.x, u.y) == "!")


# Le hace lugar al cuerpo, sin lastimarse; al enjambre lo aplasta.
static func _correr_de_lugar(s: Dictionary, u: Dictionary, ev: Array) -> void:
	if u.team == "enemy":
		_kill(s, u, ev, "colossus")
		return
	var p = _afuera_del_mayor(s, u)
	if p == null: return
	var de := [u.x, u.y]
	u.x = p[0]
	u.y = p[1]
	ev.append({"t": "trample", "id": u.id, "dmg": 0, "hp": u.hp, "from": de, "x": u.x, "y": u.y})


static func _bajo_la_boca(s: Dictionary, m: Dictionary) -> Array:
	var boca := mouth_tiles(s)
	return s.units.filter(func(u): return on_map(u) and not is_same(u, m) and boca.has([u.x, u.y]))


# Se lleva a u por delante: lo lastima y lo deja en la casilla libre que quede más cerca. Al
# enjambre lo aplasta.
static func _se_lleva(s: Dictionary, u: Dictionary, dmg: int, ev: Array) -> void:
	if u == null or not on_map(u): return
	if u.team == "enemy":
		_kill(s, u, ev, "colossus")
		return
	if int(u.get("burbuja", 0)) > 0:              # la burbuja para el golpe, aunque no el empujón
		dmg = 0
		_gastar_burbujas(s, {u.id: true}, ev)
	u.hp = maxi(0, int(u.hp) - dmg)
	var de := [u.x, u.y]
	var p = _afuera_del_mayor(s, u)
	if p != null:
		u.x = p[0]
		u.y = p[1]
	ev.append({"t": "trample", "id": u.id, "dmg": dmg, "hp": u.hp, "from": de, "x": u.x, "y": u.y})
	if u.hp == 0: _kill(s, u, ev, "colossus")


static func _afuera_del_mayor(s: Dictionary, u: Dictionary) -> Variant:
	var occ := occupancy(s)
	if walkable(s, u.x, u.y) and is_same(occ.get(key(u.x, u.y)), u): return [u.x, u.y]
	var mejor = null
	var md := 9999
	for y in range(s.h):
		for x in range(s.w):
			if not walkable(s, x, y) or occ.has(key(x, y)): continue
			var d: int = absi(x - u.x) + absi(y - u.y)
			if d < md:
				md = d
				mejor = [x, y]
	return mejor


# Vuelve a la puerta de la bodega: rodea las columnas y el carro, y la espuma la arranca al
# pasar. Si llega, la golpea en el mismo turno.
static func _va_a_la_puerta(s: Dictionary, m: Dictionary, ev: Array) -> void:
	var d: Dictionary = s.sala.mayor
	var meta := [int(d.x), int(d.y)]
	var de := [int(s.mayor.x), int(s.mayor.y)]
	if de != meta:
		var path := _camino_del_mayor(s, de, meta).slice(0, int(d.anda) + 1)
		var fin: Array = path[path.size() - 1]
		var toca := {}
		var espuma := []
		for p in path:
			for y in range(p[1] - 1, p[1] + 2):
				for x in range(p[0] - 1, p[0] + 2): toca[key(x, y)] = true
		_levantar_mayor(s)
		m.x = -9
		for k in toca:
			if tile_at(s, key_x(k), key_y(k)) == "$": espuma.append_array(_quitar_chicle(s, key_x(k), key_y(k)))
		var dir: Array = [1, 0] if fin == meta else _mira_al_llegar(s, path, meta, [])
		_poner_mayor(s, fin[0], fin[1], dir, path)
		ev.append({"t": "charge", "id": m.id, "a": "", "from": de, "path": path, "dir": s.mayor.dir.duplicate(), "head": [m.x, m.y], "cola": s.mayor.cola.duplicate(true), "choque": [], "aturde": false, "tiles": espuma})
		var boca := mouth_tiles(s)
		for u in s.units.duplicate():
			if on_map(u) and not is_same(u, m) and (toca.has(key(u.x, u.y)) or boca.has([u.x, u.y])): _se_lleva(s, u, int(d.paso), ev)
		for o in _bajo_el_cuerpo(s, m): _correr_de_lugar(s, o, ev)
		if s.result != null or fin != meta: return
	_golpea_la_puerta(s, ev, false)


# El camino más corto de un centro al otro, sin chocar con columnas ni con el carro.
static func _camino_del_mayor(s: Dictionary, de: Array, a: Array) -> Array:
	var prev := {key(de[0], de[1]): -1}
	var q := [key(de[0], de[1])]
	var i := 0
	while i < q.size():
		var k: int = q[i]
		i += 1
		if k == key(a[0], a[1]): break
		for j in range(4):
			var x: int = key_x(k) + DIR_X[j]
			var y: int = key_y(k) + DIR_Y[j]
			if x < 1 or y < 1 or prev.has(key(x, y)) or not _cabe_mayor(s, x, y): continue
			var c := _se_estrella(s, x, y)
			if not c.is_empty() and str(c[0]) != "espuma": continue
			prev[key(x, y)] = k
			q.append(key(x, y))
	var out := []
	var k: int = key(a[0], a[1])
	if not prev.has(k): return [de]
	while k != -1:
		out.append([key_x(k), key_y(k)])
		k = prev[k]
	out.reverse()
	return out


# Un golpe a la puerta de la bodega. lejos: todavía se lo oye desde el túnel.
static func _golpea_la_puerta(s: Dictionary, ev: Array, lejos: bool) -> void:
	if not s.has("puerta"): _hacer_puerta(s)
	s.puerta.hp = maxi(0, int(s.puerta.hp) - 1)
	ev.append({"t": "ram_door", "hp": int(s.puerta.hp), "max": int(s.puerta.max), "lejos": lejos})
	if int(s.puerta.hp) == 0 and s.parte == "sala": _cede_la_puerta(s, ev)
	_check_result(s, ev)


# --- la puerta vencida ---
#
# La puerta cede y el perforador se queda trabado en el vano: ya no corre ni golpea a nadie.
# Detrás hay otra pared, la última antes de la bodega. El capitán había dejado una orden
# cargada para cuando pasara esto: abrir la antesala al vacío. s.apertura:
#   estado  "cuenta"    faltan quedan turnos para que se abra. La compuerta de servicio queda
#                       abierta (Ë) y por ahí se sale (act_escape); el enjambre no la pisa. Al
#                       terminar la cuenta, a quien siga adentro se lo lleva el vacío (causa
#                       "hall"), con todo lo demás. Si salen todos antes, se abre enseguida
#           "detenida"  el capitán la frenó con su tarjeta (act_stop_opening): la sala no se
#                       abre y la compuerta se cierra. Al hacer fuerza, al perforador se le
#                       separan las placas del lomo: se le puede pegar, todos los turnos y sin
#                       aturdirlo, en las casillas donde asoma la carne (ring_tiles). Quedan
#                       quedan turnos antes de que tire la segunda puerta, y ahí se pierde
#           "salvada"   cayó antes de eso
#           "abierta"   se abrió, con muertos (los ids de quienes quedaron adentro)
#   salio   el capitán salió por la compuerta con la cuenta corriendo
#
# Frenarla es decisión suya, y solo suya: se le pregunta al salir, si queda alguien adentro
# (can_stop_opening).

const APERTURA := {"turnos": 5, "pared": 4, "compuerta": [[3, 16], [4, 16]], "entra": 1, "esclusa": [1, 1, 0, 0], "ultima": [1, 1, 0, 0]}      # si la sala no lo dice (partidas guardadas de antes)


static func opening(s: Dictionary) -> String:
	return str(s.apertura.estado) if s.has("apertura") else ""


static func _dato_de_apertura(s: Dictionary, que: String) -> Variant:
	return s.sala.get("apertura", {}).get(que, APERTURA[que])


static func _cede_la_puerta(s: Dictionary, ev: Array) -> void:
	s["apertura"] = {"estado": "cuenta", "quedan": int(_dato_de_apertura(s, "turnos"))}
	var m = unit_by_id(s, "mayor")
	var de := [int(s.mayor.x), int(s.mayor.y)]
	_abrir_la_esclusa(s)
	var camino := [de]
	for i in int(_dato_de_apertura(s, "entra")): camino.append([camino[-1][0] + int(s.mayor.dir[0]), camino[-1][1] + int(s.mayor.dir[1])])
	_poner_mayor(s, camino[-1][0], camino[-1][1], s.mayor.dir, camino)
	s.mayor["boca"] = []                          # quedó del otro lado: no hay cómo llegarle
	for o in _bajo_el_cuerpo(s, m): _correr_de_lugar(s, o, ev)
	for u in s.units: u.erase("senuelo")          # ya no sirve de nada
	_poner_la_compuerta(s, "Ë")
	ev.append({"t": "opening", "id": m.id, "quedan": int(s.apertura.quedan), "from": de, "head": [m.x, m.y], "cola": s.mayor.cola.duplicate(true)})


# Donde estaba la puerta queda el paso, y detrás, la esclusa y la puerta del fondo.
static func _abrir_la_esclusa(s: Dictionary) -> void:
	for c in [["esclusa", ","], ["ultima", "["]]:
		var r: Array = _dato_de_apertura(s, c[0])
		for y in range(int(r[1]), int(r[3]) + 1):
			for x in range(int(r[0]), int(r[2]) + 1): s.tiles[y][x] = c[1]


static func _poner_la_compuerta(s: Dictionary, letra: String) -> void:
	for c in _dato_de_apertura(s, "compuerta"): s.tiles[int(c[1])][int(c[0])] = letra


# Los que siguen en la antesala. salvo: sin contar a este.
static func still_in_hall(s: Dictionary, salvo = null) -> Array:
	return s.units.filter(func(u): return u.team == "player" and on_map(u) and not (salvo != null and is_same(u, salvo)))


# ¿Se le pregunta a u, al salir, si frena la apertura?
static func can_stop_opening(s: Dictionary, u: Dictionary) -> bool:
	return opening(s) == "cuenta" and str(u.id) == CAPITAN and not still_in_hall(s, u).is_empty()


# El capitán pasa la tarjeta desde el umbral y se queda. La compuerta se cierra: quien esté
# parado ahí vuelve a entrar.
static func act_stop_opening(s: Dictionary, u: Dictionary) -> Array:
	s.apertura.estado = "detenida"
	s.apertura.quedan = int(_dato_de_apertura(s, "pared"))
	s.apertura["recien"] = true                   # lo que queda de este turno no cuenta
	var mueve := []
	_poner_la_compuerta(s, "}")
	for o in s.units:
		if not on_map(o) or tile_at(s, o.x, o.y) != "}": continue
		var de := [o.x, o.y]
		var p = _afuera_del_mayor(s, o)
		if p == null: continue
		o.x = p[0]
		o.y = p[1]
		o["sx"] = o.x
		o["sy"] = o.y
		mueve.append({"id": o.id, "from": de, "to": [o.x, o.y]})
	u.acted = true
	var m = unit_by_id(s, "mayor")
	m.coraza = false
	m.stun = 1                                    # con la cabeza en el vano no puede devolver ningún golpe
	s.mayor["boca"] = ring_tiles(s)
	var ev := [{"t": "opening_stop", "by": u.id, "mueve": mueve, "quedan": int(s.apertura.quedan), "id": m.id, "carne": s.mayor.boca.duplicate(true)}]
	_check_result(s, ev)
	return ev


# Dónde se le ve la carne cuando se le separan las placas: a los dos costados del cuerpo, entre
# un anillo y otro, y en la cola, que se alcanza desde cualquier lado. Solo cuentan las casillas
# a las que alguien se puede arrimar.
const CARNE := [2.0, 4.0, 6.0, 8.0]

static func ring_tiles(s: Dictionary) -> Array:
	var out := []
	var cola: Array = s.mayor.cola
	for hondo in CARNE:
		var d := 0.0
		for i in range(1, cola.size()):
			d += _tramo(cola[i - 1], cola[i])
			if d < hondo - 0.45: continue
			var va := [signi(int(cola[i - 1][0]) - int(cola[i][0])), signi(int(cola[i - 1][1]) - int(cola[i][1]))]
			var lados := [[0, 0]]
			if d <= CUERPO_ANCHO: lados = [[-va[1], va[0]], [va[1], -va[0]]]
			for l in lados:
				var c := [int(cola[i][0]) + int(l[0]), int(cola[i][1]) + int(l[1])]
				if out.has(c) or tile_at(s, c[0], c[1]) != "!": continue
				if range(4).any(func(j): return Data.WALKABLE.has(tile_at(s, c[0] + DIR_X[j], c[1] + DIR_Y[j]))): out.append(c)
			break
	return out


# Al terminar cada turno de la tripulación.
static func _corre_la_cuenta(s: Dictionary, ev: Array) -> void:
	match opening(s):
		"cuenta":
			s.apertura.quedan = int(s.apertura.quedan) - 1
			if int(s.apertura.quedan) <= 0: _se_abre_la_antesala(s, ev)
			else: ev.append({"t": "opening_tick", "quedan": int(s.apertura.quedan)})
		"detenida":
			if s.apertura.has("recien"):
				s.apertura.erase("recien")
				return
			s.apertura.quedan = int(s.apertura.quedan) - 1
			ev.append({"t": "strain", "id": "mayor", "quedan": int(s.apertura.quedan)})
			_check_result(s, ev)


# La orden del capitán se cumple: la compuerta se cierra sola y la sala entera se abre al
# vacío, con el perforador, el enjambre y quien siga adentro.
static func _se_abre_la_antesala(s: Dictionary, ev: Array) -> void:
	if opening(s) == "abierta": return
	var quedan := still_in_hall(s)
	s.apertura.estado = "abierta"
	s.apertura.quedan = 0
	s.apertura["muertos"] = quedan.map(func(u): return str(u.id))
	if not quedan.any(func(u): return tile_at(s, u.x, u.y) == "Ë"): _poner_la_compuerta(s, "}")
	s.apertura["barre"] = true                    # hasta que no estén todos, el resultado espera
	ev.append({"t": "hall_open", "ids": s.apertura.muertos.duplicate()})
	for u in quedan: _kill(s, u, ev, "hall")
	for u in s.units:                             # al enjambre no lo mató nadie: no suma
		if u.team != "enemy" or not on_map(u): continue
		u.alive = false
		u.hp = 0
	_levantar_mayor(s)
	s.apertura.erase("barre")
	_check_result(s, ev)


# --- el turno ---

static func _fin_de_fase_tunel(s: Dictionary, ev: Array) -> Array:
	if s.phase != "enemy":
		if s.parte == "tunel":
			if not s.carro.movio:                 # nadie lo manejó: sigue derecho
				var o := drive_plan(s, int(s.carro.vel), 0)
				if int(s.carro.vel) > 0: ev.append_array(act_drive(s, o, true))
				else: _contar(s, "lentos", 1)     # parado también es ir despacio
			if s.result != null: return ev
			if cart_left(s) == 0:
				_entrar_en_la_sala(s, ev)
				_empieza_otro_turno(s, ev)
				return ev
		else:
			_turno_del_mayor(s, ev)
			if s.result != null: return ev
		start_phase(s, "enemy")
		ev.append({"t": "phase", "team": "enemy"})
		return ev
	if s.parte == "tunel": _avanza_la_presa(s, ev)
	if s.result != null: return ev
	if s.parte == "tunel": _persiguen(s, ev)
	_entran_por_las_grietas(s, ev)
	_se_deshace_la_espuma(s, ev)
	_check_result(s, ev)
	if s.result != null: return ev
	_empieza_otro_turno(s, ev)
	return ev


static func _empieza_otro_turno(s: Dictionary, ev: Array) -> void:
	s.turn += 1
	ev.append({"t": "turn", "n": s.turn})
	if s.parte == "tunel":
		s.carro.movio = false
		if not s.flags.get("radio", false) and int(s.carro.x) + LARGO - 1 >= int(s.rescate.radio):
			s.flags["radio"] = true
			ev.append({"t": "radio", "por": str(s.rescate.por)})
	var arranque := []
	start_phase(s, "player", arranque)
	var m = unit_by_id(s, "mayor")
	if m != null: m.acted = true
	ev.append({"t": "phase", "team": "player"})
	ev.append_array(arranque)


static func _check_tunel(s: Dictionary, ev: Array) -> void:
	if opening(s) == "abierta":
		if s.apertura.has("barre"): return
		var alguien: bool = s.units.any(func(u): return u.team == "player" and u.alive)
		s.result = "retreat" if alguien else "defeat"
		s.reason = "bodega" if alguien else "todos"
		ev.append({"t": "result", "result": s.result, "reason": s.reason})
		return
	var en_pie := 0                               # en el mapa
	var afuera := 0                               # en la reserva, o ya del otro lado de la compuerta
	var ingeniera := false
	for u in s.units:
		if u.team != "player" or not u.alive: continue
		if on_map(u): en_pie += 1
		elif u.get("reserva", false) or s.has("apertura"): afuera += 1
		if class_of(u).get("seals", false): ingeniera = true
	if not ingeniera: _relevar(s, ev)
	var m = unit_by_id(s, "mayor")
	if s.parte == "sala" and not s.has("apertura") and _suplir(s, ev) != null: en_pie += 1      # a una sala que se va a abrir no entra nadie
	if en_pie > 0: _pasar_aerosol(s, ev)
	if m != null: _enfurecer(s, m, ev)
	var result = null
	var reason = null
	var cayo := fell(s)
	if cayo and not s.mayor.bajo.is_empty(): _levantar_mayor(s)      # su cuerpo ya no ocupa lugar
	if cayo and opening(s) == "detenida": s.apertura.estado = "salvada"
	if cayo and _bichos_en_pie(s) == 0:
		result = "victory"
		reason = "mayor"
	elif open_breaches(s).size() >= hull_max(s):
		result = "defeat"
		reason = "casco"
	elif en_pie == 0 and opening(s) == "cuenta" and afuera > 0:       # ya salieron todos: no hay a quién esperar
		_se_abre_la_antesala(s, ev)
		return
	elif opening(s) == "detenida" and (en_pie == 0 or int(s.apertura.quedan) <= 0):
		result = "defeat"                         # llegó a la bodega, y ahí se termina
		reason = "pared"
	elif en_pie == 0:
		result = "retreat" if afuera > 0 else "defeat"
		reason = "carro" if afuera > 0 else "todos"
	elif s.has("puerta") and int(s.puerta.hp) <= 0 and not s.has("apertura"):      # cedió con el carro todavía en el túnel: en la sala no había nadie
		result = "retreat"
		reason = "bodega"
	if result == null:
		if cayo and not s.flags.get("cayo_mayor", false):
			s.flags["cayo_mayor"] = true
			ev.append({"t": "boss_fell", "quedan": _bichos_en_pie(s)})
		return
	s.result = result
	s.reason = reason
	ev.append({"t": "result", "result": result, "reason": reason})


# Lo que el túnel suma al legado: las grietas que quedaron abiertas y qué pasó con la antesala
# (antesala; ver «la puerta vencida»):
#   rota      la puerta cedió, y el perforador cayó antes de tirar la pared de atrás
#   abierta   se abrió al vacío por la orden del capitán, con muertos (los que quedaron adentro);
#             pudo: el capitán salió vivo y no la frenó. Queda anotado en los registros de la
#             nave: quien lea la radio en el capítulo que sigue se entera (leyo, quién)
static func could_stop(s: Dictionary) -> bool:
	return s.get("legado", {}).get("antesala", {}).get("pudo", false)


# Quiénes quedaron en la antesala cuando se abrió, en este capítulo o en el que ya pasó: ids.
static func left_in_hall(s: Dictionary) -> Array:
	return s.apertura.get("muertos", []) if s.has("apertura") else s.get("legado", {}).get("antesala", {}).get("muertos", [])


static func _legar_tunel(s: Dictionary, out: Dictionary) -> void:
	out["grietas"] = open_breaches(s).size()
	if fell(s) and not s.has("apertura"): out["choques"] = int(s.mayor.get("choques", 0))      # cuántas veces hizo falta que se estrellara
	if opening(s) == "salvada": out["antesala"] = {"rota": true}
	elif s.result == "retreat" and s.reason == "bodega":
		var a: Dictionary = s.get("apertura", {})     # si la puerta cedió con el carro todavía en el túnel, no hubo cuenta que frenar
		out["antesala"] = {"abierta": true, "muertos": a.get("muertos", []).duplicate(), "pudo": a.get("salio", false) and alive_id(s, CAPITAN)}


# ---------- la nave: el casco ----------
#
# Un capítulo con kind "casco" (El mismo cable). Se pelea afuera, sobre la nave: una isla de
# chapa con el vacío alrededor. Lo suyo:
#   el empujón  (s.empujon) afuera no hay peso: todo golpe que entra manda a quien lo recibe
#               empujon.n casillas más allá (los de fuerte, más), sea de quien sea y aunque no
#               lastime. Vuela por encima de los demás y cae en la última casilla libre; solo lo
#               frena lo que sobresale del casco, o una pared de espuma. Si en el camino hay
#               vacío, sale despedido (push_plan dice adónde va a parar). No empuja a los de
#               salvo ni a quien esté en la zanja (grip).
#   el cable    (s.cuerdas) la tripulación sale de a dos, atada; si son impares, uno va sin
#               cable, y a ese nadie lo sostiene. Da cable.largo casillas (contadas en pasos):
#               ninguno de los dos se aleja más que eso del otro, ni caminando ni de un golpe,
#               que se frena donde el cable se pone tirante. Quien sale despedido queda
#               flotando (flota) mientras su compañero siga con los pies en la nave: no actúa
#               ni lo pueden golpear hasta que lo traen (act_haul), y quien lo sujeta tampoco
#               se puede alejar. Si a este también lo sacan de la nave, se pierden los dos. Si
#               muere de un golpe, el que flotaba trepa por el cable hasta donde cayó. El que
#               se queda sin compañero, o se suelta, no se vuelve a atar a nadie.
#   el robot    (s.robot) si sale uno solo, lo que lo trae de vuelta es un robot, y no un cable
#               (ver «el robot»).
#   las grietas (s.breaches) son tres y llevan cuatro soldaduras cada una. Al salir hay dos: la
#               otra (s.tardias) se abre al cerrar la que tiene por delante. Suelda la ingeniera
#               (o su relevo) desde al lado, y cada carga de espuma cuenta como una soldadura:
#               cuantos más suelden en un turno, antes se cierra.
# El enjambre no espera a nadie: todos cazan, pegan siempre que tengan a quién, y por cada uno
# que cae sube otro al terminar el turno, por la punta más lejos de la tripulación. Siempre son
# los mismos (s.olas.max), y del mismo nivel. No hay cuenta de turnos: afuera se está lo que
# haga falta.
#
# Se gana cuando las tres están cerradas y no queda nadie afuera. Si entran todos con alguna
# abierta, el casco se da por perdido (result "retreat").
#
# La discusión: el capitán va atado con quien le discute (s.contra), y lo que contesta por la
# radio abierta (decidir con una clave de s.respuestas) le cambia la lealtad a cada uno.

const VACIO := {"/": true, "í": true}
const LARGO_CABLE := 7
const BOCAS := 8                                  # por cuántos lados, los más lejanos, suben los que reemplazan a los que caen


static func _hacer_grieta(s: Dictionary, b: Dictionary) -> Dictionary:
	var g := {"id": s.breaches.size(), "x": int(b.x), "y": int(b.y), "need": int(b.need), "cargas": int(b.need), "done": 0, "open": true, "shut": ")"}
	s.breaches.append(g)
	return g


# Se cerró la grieta b: la chapa cede donde esperaba la que tiene esa por delante (tras). Quien
# esté parado ahí queda al lado, y si había una pared de espuma se la lleva.
static func _cede_la_chapa(s: Dictionary, b: Dictionary, ev: Array) -> void:
	if b.open: return
	for t in s.get("tardias", []).duplicate():
		if int(t.tras[0]) != int(b.x) or int(t.tras[1]) != int(b.y): continue
		s.tardias.erase(t)
		if s.tiles[t.y][t.x] == "$": ev.append({"t": "foam_end", "tiles": _quitar_chicle(s, t.x, t.y)})
		s.tiles[t.y][t.x] = "("
		var g := _hacer_grieta(s, t)
		ev.append({"t": "cede", "id": g.id, "x": g.x, "y": g.y})
		var u = unit_at(s, g.x, g.y)
		if u == null: continue
		var p = _libre_junto_a(s, g.x, g.y, 6)
		if p == null: continue
		u.x = p[0]
		u.y = p[1]
		ev.append({"t": "shove", "id": u.id, "x": u.x, "y": u.y, "from": [g.x, g.y]})


static func _crear_casco(s: Dictionary, chapter: Dictionary) -> void:
	s["kind"] = "casco"
	s["alturas"] = true
	s["parte"] = "casco"
	s["born"] = 0
	s["decisiones"] = {}
	s["cable"] = Data.ints(chapter.cable.duplicate(true))
	s["cuerdas"] = []                             # quiénes van en cada cable: { ids: [...] }
	s["empujon"] = Data.ints(chapter.push.duplicate(true))
	s["olas"] = Data.ints(chapter.waves.duplicate(true))
	s["antena"] = Data.ints(chapter.antena.duplicate(true))
	s["respuestas"] = Data.ints(chapter.answers.duplicate(true))
	s["espuma"] = int(chapter.foam.cargas)
	s["chicle"] = []
	s["gomas"] = Data.ints(chapter.foam.duplicate(true))
	s["aerosol"] = Data.ints(chapter.spray.duplicate(true))
	s["breaches"] = []
	s["tardias"] = []                             # las que todavía no se abrieron, y tras cuál se abre cada una
	for b in chapter.breaches:
		if b.has("tras"):
			s.tardias.append(Data.ints(b.duplicate(true)))
			s.tiles[int(b.y)][int(b.x)] = "_"
		else: _hacer_grieta(s, b)
	if chapter.has("relief"): s["relief"] = chapter.relief.duplicate(true)
	var l: Dictionary = s.get("legado", {})
	if not s.has("legado"): _hacer_veteranos(s, chapter.get("veterans", {}))
	_sacar_presos(s)
	_suplir(s, [])
	var nuestros: Array = s.units.filter(func(u): return u.team == "player")
	if nuestros.size() == 1:
		s.flags["solo"] = true
		_armar_robot(s, chapter.robot)
	if nuestros.size() <= int(chapter.few.crew): s.flags["pocos"] = true
	var sobran := {}                              # por el lugar en que empiezan: los del enjambre no traen id en el capítulo
	for d in chapter.units:
		if d.has("con") and nuestros.size() < int(d.con): sobran[key(int(d.x), int(d.y))] = true
	s.units = s.units.filter(func(u): return u.team != "enemy" or not sobran.has(key(u.x, u.y)))
	for u in s.units:
		if u.team == "enemy": level_up(u, int(s.olas.nivel))
		u.dir = [0, 1] if u.team == "enemy" else [0, -1]
	s["nidos"] = []
	for n in chapter.nests:
		if not n.get("siempre", false) and not l.get("salas", []).has(n.sala): continue
		for t in n.get("tiles", []): s.tiles[int(t[1])][int(t[0])] = "í"
		s.nidos.append({"sala": n.sala, "boca": Data.ints(n.boca.duplicate())})
	s.olas["max"] = _bichos_en_pie(s)             # los que hay de entrada son los que hay siempre; cada sala perdida suma los suyos
	for n in s.nidos: if n.sala != "cosecha": s.olas.max += int(s.olas.sala)
	_revisar_soplete(s)
	_a_pura_espuma(s, null)                       # si nadie suelda, salen todos con su espuma
	_pasar_aerosol(s, null)
	# lo que se va a discutir afuera, y con quién
	var it = unit_by_id(s, str(l.get("intruso", "")))
	s["pruebas"] = l.get("pruebas", []).duplicate() if it != null else []
	s["contra"] = ""
	var cap = unit_by_id(s, str(s.cable.fijo))
	if cap != null:
		for id in ["ibarra", str(l.get("intruso", ""))] + s.cable.contra:
			var u = unit_by_id(s, id)
			if u != null and u.team == "player" and u.id != cap.id:
				s.contra = u.id
				break
	# los que quedaron a la deriva: se los llevó la racha, o los mandó lanzar el capitán
	s["cuerpos"] = l.get("caidos", []).filter(func(c): return c.get("vacio", false) or c.get("ejecutado", false)).map(func(c):
		return {"id": c.id, "name": c.name, "como": "lanzado" if c.get("ejecutado", false) else str(c.get("como", "racha"))})
	if not s.cuerpos.is_empty() and cap != null:
		_sumar_lealtad(s, {"resto": chapter.bodies.lealtad}, "Vio a la deriva el cuerpo de %s" % s.cuerpos[0].name if s.cuerpos.size() == 1 else "Vio los cuerpos a la deriva")
	set_pairs(s, default_pairs(s))


# Sin partida anterior, la tripulación llega con los niveles que ya tendría a esta altura.
static func _hacer_veteranos(s: Dictionary, niveles: Dictionary) -> void:
	for u in s.units:
		if u.team != "player" or not u.has("xp"): continue
		while int(u.lvl) < int(niveles.get(u.id, 1)):
			u.lvl += 1
			_crecer(s, u)
			if int(u.pend) < left_to_learn(u): u.pend += 1
			while not skill_options(u).is_empty(): pick_skill(s, u, skill_options(u)[0])
		u.hp = u.maxhp


# Sube a u, del enjambre, hasta el nivel n: sus números crecen lo que diga su clase (crece).
static func level_up(u: Dictionary, n: int) -> void:
	var de: int = int(u.get("lvl", 1))
	var g: Dictionary = class_of(u).get("crece", {})
	if n <= de or g.is_empty(): return
	for k in g:
		@warning_ignore("integer_division")
		var mas: int = int(g[k]) * (n - de) / 100
		if k == "hp":
			u.maxhp += mas
			u.hp = u.maxhp
		else: u[k] += mas
	u.lvl = n


# --- las parejas ---

# El cable que ata a u, o null si va suelto.
static func rope_of(s: Dictionary, u: Dictionary) -> Variant:
	for c in s.get("cuerdas", []):
		if c.ids.has(u.id): return c
	return null


# Quiénes van en el mismo cable que u y siguen afuera, con él.
static func mates_of(s: Dictionary, u: Dictionary) -> Array:
	var c = rope_of(s, u)
	if c == null or not on_map(u): return []
	var out := []
	for id in c.ids:
		var o = unit_by_id(s, id)
		if id != u.id and o != null and on_map(o): out.append(o)
	return out


# Con quién va atado u. null si va suelto.
static func partner_of(s: Dictionary, u: Dictionary) -> Variant:
	var otros := mates_of(s, u)
	return otros[0] if not otros.is_empty() else null


# Hasta cuántas casillas da el cable de u y desde dónde: [x, y, largo], la del compañero. null
# si va suelto (o si el otro ya entró).
static func leash(s: Dictionary, u: Dictionary) -> Variant:
	if not s.has("cuerdas") or u.team != "player": return null
	var o = partner_of(s, u)
	return [int(o.x), int(o.y), int(s.cable.get("largo", LARGO_CABLE))] if o != null else null


# ¿El cable de u está tirante? (No da una casilla más.)
static func taut(s: Dictionary, u: Dictionary) -> bool:
	var c = leash(s, u)
	return c != null and absi(u.x - c[0]) + absi(u.y - c[1]) >= c[2]


# Quién sostendría a u si saliera despedido: alguien de su cable con los pies en la nave. null
# si nadie.
static func holder_of(s: Dictionary, u: Dictionary) -> Variant:
	for o in mates_of(s, u):
		if not o.get("flota", false): return o
	return null


# A quién está sujetando u: a alguien de su cable que salió despedido. null si a nadie.
static func holding(s: Dictionary, u: Dictionary) -> Variant:
	if u.get("flota", false): return null
	for o in mates_of(s, u):
		if o.get("flota", false): return o
	return null


# ¿Depende de u, y de nadie más, que no se pierda quien está flotando en su cable?
static func only_holder(s: Dictionary, u: Dictionary) -> bool:
	return holding(s, u) != null and holder_of(s, u) == null


# Quiénes van siempre juntos ([] si no está el capitán, o si no hay con quién).
static func fixed_pair(s: Dictionary) -> Array:
	return [str(s.cable.fijo), str(s.contra)] if str(s.get("contra", "")) != "" else []


# Las parejas que propone el juego: la fija y, del resto, uno que aguanta con uno que no.
static func default_pairs(s: Dictionary) -> Array:
	var fija := fixed_pair(s)
	var out: Array = [fija] if not fija.is_empty() else []
	var fuertes := []
	var otros := []
	# son impares: uno va sin cable, y conviene que sea el que más aguanta
	var suelto := ""
	var nuestros: Array = s.units.filter(func(u): return u.team == "player" and u.alive and not u.has("cosa"))
	if nuestros.size() % 2 == 1 and nuestros.size() > 1:
		var mejor := -1
		for u in nuestros:
			if fija.has(u.id) or class_of(u).get("seals", false): continue
			var n: int = int(u.maxhp) + 3 * int(u.def)
			if n > mejor:
				mejor = n
				suelto = str(u.id)
	for id in ["dante", "maidana", "robles", "nico", "ibarra", "noemi", "amparo", "greta", "clara", "vera"]:
		var u = unit_by_id(s, id)
		if u == null or not u.alive or u.team != "player" or fija.has(id) or id == suelto: continue
		if id in ["dante", "maidana", "robles", "ibarra"]: fuertes.append(id)
		else: otros.append(id)
	if unit_by_id(s, "nico") != null and otros.has("nico") and otros.size() > fuertes.size() + 1:      # si faltan fuertes, Nico cuida a alguien
		otros.erase("nico")
		fuertes.append("nico")
	otros.sort_custom(func(a, b): return ["greta", "noemi", "amparo", "clara", "vera", "nico"].find(a) < ["greta", "noemi", "amparo", "clara", "vera", "nico"].find(b))
	while not fuertes.is_empty() and not otros.is_empty(): out.append([fuertes.pop_front(), otros.pop_front()])
	var quedan := fuertes + otros
	while quedan.size() > 1: out.append([quedan.pop_front(), quedan.pop_front()])
	if suelto != "": quedan.append(suelto)
	for id in quedan: out.append([id])                    # el que va sin cable, al final
	return out


# Ata las parejas (listas de dos ids; el que venga solo va sin cable). La fija no se toca, y
# nadie va en dos cables.
static func set_pairs(s: Dictionary, parejas: Array) -> void:
	s.cuerdas = []
	var fija := fixed_pair(s)
	var ya := {}
	for p in ([fija] if not fija.is_empty() else []) + parejas:
		var ids := []
		for id in p:
			var u = unit_by_id(s, str(id))
			if u == null or u.team != "player" or ya.has(u.id) or ids.has(u.id): continue
			ids.append(u.id)
		ids = ids.slice(0, 2)
		if ids.size() < 2: continue
		for id in ids: ya[id] = true
		s.cuerdas.append({"ids": ids})


# "a+b,c+d,e" -> [[a, b], [c, d], [e]] y al revés: así viaja en una decisión.
static func parse_pairs(texto: String) -> Array:
	var out := []
	for p in texto.split(",", false): out.append(Array(p.split("+", false)))
	return out


static func write_pairs(parejas: Array) -> String:
	return ",".join(parejas.map(func(p): return "+".join(p)))


# ¿El cable (ver leash) deja pasar de (x0, y0) a (x, y)? Sí mientras no se aleje más de lo que
# da; quien por lo que sea ya esté más lejos solo se puede acercar.
static func _da(ata: Array, x: int, y: int, x0: int, y0: int) -> bool:
	var d: int = absi(x - ata[0]) + absi(y - ata[1])
	return d <= ata[2] or d < absi(x0 - ata[0]) + absi(y0 - ata[1])


# --- el empujón ---

# Cuántas casillas empuja un golpe de a.
static func push_force(s: Dictionary, a: Dictionary) -> int:
	return int(s.empujon.get("fuerte", {}).get(str(a.get("cls", "")), s.empujon.n)) + (1 if _sabe(a, "empuje") else 0)


# Adónde va a parar d si un golpe de a, dado desde (ax, ay), le entra estando en (dx, dy).
# que: "queda" (por: "zanja", "peso", "choca" o "cable", que se puso tirante), "corre", o
# "fuera" (sale despedido; flota: true si alguien de su cable lo retiene). x, y: la casilla. occ: quién hay en cada una, si ya
# se sabe.
static func push_plan(s: Dictionary, a: Dictionary, d: Dictionary, ax: int, ay: int, dx: int, dy: int, occ = null) -> Dictionary:
	var out := {"que": "queda", "por": "", "x": dx, "y": dy, "flota": false}
	if not s.has("empujon"): return out
	var vx := dx - ax
	var vy := dy - ay
	if absi(vx) >= absi(vy): vy = 0
	else: vx = 0
	vx = _sign(vx)
	vy = _sign(vy)
	if vx == 0 and vy == 0: return out
	if s.empujon.salvo.has(d.cls): out.por = "peso"
	elif has_grip(s, dx, dy): out.por = "zanja"
	if out.por != "": return out
	var pasos := push_force(s, a)
	var ata = leash(s, d)
	var x := dx
	var y := dy
	for i in range(pasos):
		x += vx
		y += vy
		if ata != null and not _da(ata, x, y, x - vx, y - vy):        # el cable no da más: lo frena ahí
			out.por = "cable"
			break
		if not in_map(s, x, y) or VACIO.has(tile_at(s, x, y)):
			var p := _a_la_deriva(s, d, x, y, vx, vy, pasos - i, ata)
			out.que = "fuera"
			out.x = p[0]
			out.y = p[1]
			out.flota = holder_of(s, d) != null or (d.team == "player" and robot_of(s) != null)
			return out
		if not walkable(s, x, y):
			if breach_at(s, x, y) != null: continue           # una grieta no sobresale: le pasa por arriba
			out.por = "choca"
			break
		var otro = occ.get(key(x, y)) if occ != null else unit_at(s, x, y)
		if otro != null and not is_same(otro, d) and not is_same(otro, a): continue       # y a los demás también
		out.que = "corre"
		out.x = x
		out.y = y
	return out


# El tirón: si un golpe de a saca de la nave a alguien, que queda flotando en (fx, fy), su cable
# arrastra hacia ahí a o, que lo sostiene, la mitad de las casillas que empuja el golpe. Con esa
# fuerza no alcanza para sacarlo a él también: las botas lo frenan en el borde. En la zanja no se
# mueve, y si el tirón lo mete en una, ahí queda. x, y: dónde termina; por: qué lo frenó
# ("zanja", "borde" o "").
static func tug_plan(s: Dictionary, a: Dictionary, o: Dictionary, fx: int, fy: int) -> Dictionary:
	var x := int(o.x)
	var y := int(o.y)
	var out := {"id": o.id, "x": x, "y": y, "por": ""}
	if has_grip(s, x, y):
		out.por = "zanja"
		return out
	@warning_ignore("integer_division")
	for i in range(push_force(s, a) / 2):
		var ejes := [[_sign(fx - x), 0], [0, _sign(fy - y)]]
		if absi(fy - y) > absi(fx - x): ejes.reverse()
		var paso = null
		for e in ejes:                            # hacia él, por donde se pueda
			if e != [0, 0] and (walkable(s, x + e[0], y + e[1]) or breach_at(s, x + e[0], y + e[1]) != null):
				paso = e
				break
		if paso == null:
			out.por = "borde"
			break
		x += paso[0]
		y += paso[1]
		if not walkable(s, x, y): continue        # una grieta: le pasa por arriba
		var otro = unit_at(s, x, y)
		if otro != null and not is_same(otro, o): continue       # y a los demás también
		out.x = x
		out.y = y
		if has_grip(s, x, y):
			out.por = "zanja"
			break
	return out


# Dónde queda flotando quien salió por (x, y): sigue de largo lo que le quedaba, hasta la última
# casilla de vacío libre a la que lo deje llegar el cable (ata: ver leash).
static func _a_la_deriva(s: Dictionary, d: Dictionary, x: int, y: int, vx: int, vy: int, pasos: int, ata = null) -> Array:
	var out := [x, y]
	for i in range(pasos):
		var nx: int = x + vx * i
		var ny: int = y + vy * i
		if not in_map(s, nx, ny) or not VACIO.has(tile_at(s, nx, ny)): break
		if ata != null and i > 0 and not _da(ata, nx, ny, nx - vx, ny - vy): break
		var o = unit_at(s, nx, ny)
		if o == null or is_same(o, d): out = [nx, ny]
	return out


# Después de un ataque de a: manda lejos a los que tocó (del más lejano al más cercano) y, si la
# respuesta de contesta lo tocó a él, también a a. bajo: a quién derribó cada uno. linea: a
# quiénes tocó la respuesta, del más cercano al más lejano, si fue de una lanza que atraviesa.
static func _sacudir(s: Dictionary, a: Dictionary, tocados: Array, contesta, bajo: Dictionary, ev: Array, linea: Array = []) -> void:
	var golpes := []                              # a quién, de quién, y desde dónde
	for d in tocados: golpes.append([d, a, a.x, a.y])
	golpes.reverse()
	if contesta != null:
		var de_vuelta: Array = linea.duplicate() if not linea.is_empty() else [a]
		de_vuelta.reverse()
		for u in de_vuelta: golpes.append([u, contesta, contesta.x, contesta.y])
	for g in golpes:
		var u: Dictionary = g[0]
		if s.result != null or not u.alive or u.get("flota", false): continue
		var plan := push_plan(s, g[1], u, g[2], g[3], u.x, u.y)
		if plan.que == "queda": continue
		var de := [u.x, u.y]
		u.x = plan.x
		u.y = plan.y
		if plan.que == "corre":
			ev.append({"t": "shove", "id": u.id, "x": u.x, "y": u.y, "from": de})
			continue
		ev.append({"t": "fling", "id": u.id, "x": u.x, "y": u.y, "from": de, "cable": plan.flota, "atado": not mates_of(s, u).is_empty()})
		if plan.flota and holder_of(s, u) == null:          # no va atado a nadie: cuenta los turnos hasta que llegue el robot
			u["flota"] = true
			u["deriva"] = int(s.turn) + int(s.robot.turnos) - (1 if s.phase == "player" and not robot_of(s).acted else 0)
			ev[-1]["robot"] = true
		elif plan.flota:
			var o: Dictionary = holder_of(s, u)
			var tira := tug_plan(s, g[1], o, u.x, u.y)
			u["flota"] = true
			ev.append({"t": "tug", "id": o.id, "by": u.id, "x": tira.x, "y": tira.y, "from": [o.x, o.y], "por": tira.por})
			o.x = tira.x
			o.y = tira.y
		else:
			bajo[g[1].id] = true
			_kill(s, u, ev, "space")


# Murió u: sale de su cable. Si era el único que sujetaba a quien flotaba, y lo sacaron de la
# nave, el otro se pierde con él; si cayó de un golpe, el otro trepa por el cable hasta ahí.
static func _soltar_cable(s: Dictionary, u: Dictionary, cause: String, ev: Array) -> void:
	var c = rope_of(s, u)
	if c == null: return
	c.ids.erase(u.id)
	var quedan: Array = c.ids.map(func(id): return unit_by_id(s, id)).filter(func(o): return o != null and on_map(o))
	if c.ids.size() < 2: s.cuerdas.erase(c)
	if quedan.any(func(o): return not o.get("flota", false)): return
	for f in quedan:
		if not f.alive: continue
		var p: Variant = null
		if cause != "space": p = [u.x, u.y] if walkable(s, u.x, u.y) and unit_at(s, u.x, u.y) == null else _libre_junto_a(s, u.x, u.y, 6)
		if p == null:
			_kill(s, f, ev, "space")
			continue
		for k in ["flota", "espera"]: f.erase(k)
		_contar(s, "vueltas", 1, str(f.id))
		f.x = p[0]
		f.y = p[1]
		ev.append({"t": "haul", "id": f.id, "by": "", "x": f.x, "y": f.y})


# A quién puede traer u desde (x, y): a quien flota al otro lado de su cable o, si u es el robot, a
# quien tenga a tiro. null si a nadie.
static func hauls(s: Dictionary, u: Dictionary, x: int, y: int) -> Variant:
	if not u.has("robot"): return holding(s, u)
	var f = adrift(s)
	return f if f != null and absi(f.x - x) + absi(f.y - y) <= int(s.robot.alcance) else null


# u trae de vuelta a quien flota (ver hauls): cae en la casilla libre más cercana. Gasta el turno
# quien lo trae; el otro, si ya flotaba al empezar este, puede actuar.
static func act_haul(s: Dictionary, u: Dictionary) -> Array:
	var ev := []
	var f = hauls(s, u, u.x, u.y)
	if f == null: return ev
	var p = _junto_al_robot(s, u) if u.has("robot") else null
	if p == null: p = _libre_junto_a(s, u.x, u.y, 6)
	if p == null: return ev
	face(u, f.x, f.y)
	if f.has("espera"): f.acted = f.stun > 0
	for k in ["flota", "deriva", "espera"]: f.erase(k)
	_contar(s, "vueltas", 1, str(f.id))
	f.x = p[0]
	f.y = p[1]
	u.acted = true
	ev.append({"t": "haul", "id": f.id, "by": u.id, "x": f.x, "y": f.y})
	gain_xp(s, u, XP_RECOGER, ev)
	return ev


# --- el robot ---
#
# Quien sale solo no tiene a quién atarse: se arma un robot con partes del carro (s.robot, del
# capítulo) y salen los dos. Es una pieza de la tripulación que no es gente: anda poco, no pelea,
# nadie le pega ni lo empuja, no estorba el paso y no entra en la nave ni en ninguna cuenta. Hace
# dos cosas. A quien salió despedido le lanza el cable, si lo tiene a s.robot.alcance casillas, y
# lo trae; si no llega a tiempo (u.deriva: el último turno), se pierde. Y lleva la mochila de
# repuesto: quien esté al lado recarga la espuma.

static func _armar_robot(s: Dictionary, def: Dictionary) -> void:
	s["robot"] = Data.ints(def.duplicate(true))
	var u := _make_unit({"id": "robot", "cls": "robot", "team": "player", "x": def.x, "y": def.y}, 0)
	var p = _libre_junto_a(s, u.x, u.y, 8)
	if p != null:
		u.x = p[0]
		u.y = p[1]
	u.dir = [0, -1]
	s.units.append(u)


static func robot_of(s: Dictionary) -> Variant:
	if not s.has("robot"): return null
	var r = unit_by_id(s, "robot")
	return r if r != null and on_map(r) else null


# Quien salió despedido y espera al robot. null si nadie.
static func adrift(s: Dictionary) -> Variant:
	for u in s.units:
		if u.has("deriva") and u.get("flota", false) and on_map(u): return u
	return null


# Cuántos turnos le quedan al robot para traer a u, contando este si todavía no lo usó.
static func drift_left(s: Dictionary, u: Dictionary) -> int:
	var r = robot_of(s)
	return maxi(0, int(u.deriva) - int(s.turn) + (1 if s.phase == "player" and r != null and not r.acted else 0))


# ¿Llega el robot a traer a quien quede flotando en (x, y)? En cuántos turnos: 0, desde donde está;
# 99, si no llega antes de que se pierda.
static func robot_reaches(s: Dictionary, x: int, y: int) -> int:
	var r = robot_of(s)
	if r == null: return 99
	var lejos: int = int(s.robot.alcance)
	if absi(r.x - x) + absi(r.y - y) <= lejos: return 0
	var metas := []
	for ty in range(maxi(0, y - lejos), mini(int(s.h) - 1, y + lejos) + 1):
		for tx in range(maxi(0, x - lejos), mini(int(s.w) - 1, x + lejos) + 1):
			if absi(tx - x) + absi(ty - y) <= lejos and walkable(s, tx, ty): metas.append([tx, ty])
	var pasos: int = distance_field(s, metas).get(key(r.x, r.y), 9999) if not metas.is_empty() else 9999
	var n: int = ceili(float(pasos) / maxi(1, int(r.mov)))
	return n if n <= int(s.robot.turnos) else 99


# Lo peor que le puede pasar a u parado en (x, y): que lo saquen por el borde más lejano al robot.
# 0 si de ahí no lo sacan; si no, en cuántos turnos lo trae el robot (1 o más; 99, no llega).
static func robot_risk(s: Dictionary, u: Dictionary, x: int, y: int) -> int:
	if robot_of(s) == null or not al_borde(s, x, y): return 0
	var peor := 0
	var fuerte: int = int(s.empujon.n)
	for k in s.empujon.get("fuerte", {}): fuerte = maxi(fuerte, int(s.empujon.fuerte[k]))
	for j in range(4):
		var d := to_void(s, x, y, DIR_X[j], DIR_Y[j])
		if d > fuerte or not walkable(s, x - DIR_X[j], y - DIR_Y[j]): continue
		var p := _a_la_deriva(s, u, x + DIR_X[j] * d, y + DIR_Y[j] * d, DIR_X[j], DIR_Y[j], fuerte - d + 1)
		peor = maxi(peor, maxi(1, robot_reaches(s, p[0], p[1])))
	return peor


# Dónde deja el robot a quien trae: al lado, en la casilla libre con el vacío más lejos.
static func _junto_al_robot(s: Dictionary, r: Dictionary) -> Variant:
	var mejor = null
	var m := -1
	for j in range(4):
		var x: int = r.x + DIR_X[j]
		var y: int = r.y + DIR_Y[j]
		if not can_step(s, r.x, r.y, x, y) or unit_at(s, x, y) != null: continue
		var n: int = 100 if has_grip(s, x, y) else void_near(s, x, y)
		if n > m:
			m = n
			mejor = [x, y]
	return mejor


# Cuánta espuma podría recargar u desde (x, y): la que le falta para llenar la mochila, de la que
# todavía lleva el robot. 0 si no está al lado, si la lleva llena o si no la sabe usar.
static func refill_at(s: Dictionary, u: Dictionary, x: int, y: int) -> int:
	var r = robot_of(s)
	if r == null or u.has("cosa") or spray_of(s, u) <= 0 or absi(r.x - x) + absi(r.y - y) != 1: return 0
	return clampi(int(s.robot.mochila) - int(s.espuma), 0, int(s.robot.repuesto))


static func act_refill(s: Dictionary, u: Dictionary) -> Array:
	var n := refill_at(s, u, u.x, u.y)
	if n <= 0: return []
	var r: Dictionary = robot_of(s)
	face(u, r.x, r.y)
	s.espuma = int(s.espuma) + n
	s.robot.repuesto = int(s.robot.repuesto) - n
	u.acted = true
	return [{"t": "refill", "id": u.id, "by": r.id, "n": n, "left": s.espuma, "queda": s.robot.repuesto}]


# Terminó el turno de la tripulación: a quien el robot no alcanzó a traer, se lo traga el espacio.
static func _se_pierde_a_la_deriva(s: Dictionary, ev: Array) -> void:
	var f = adrift(s)
	if f != null and int(s.turn) >= int(f.deriva): _kill(s, f, ev, "space")


# --- lo que se puede hacer ---

# Lo propio del casco en commands_at: traer a quien flota (c.recoger: quién, o null), la
# espuma y el aerosol, como en la garganta, recargarla junto al robot (c.recarga: cuántas cargas) y
# revisar la antena (c.antena).
static func _comandos_del_casco(s: Dictionary, u: Dictionary, x: int, y: int, c: Dictionary, libre: bool) -> void:
	c["espuma"] = null
	c["recoger"] = null
	c["antena"] = false
	c["debe"] = false
	c["recarga"] = 0
	if u.team != "player": return
	if u.has("robot"):                            # el robot no entra en la nave, ni hace otra cosa
		c.escape = false
		if libre: c.recoger = hauls(s, u, x, y)
		return
	if u.get("flota", false):
		for k in ["attack", "heal", "seal", "adre", "burb", "cebo"]: c[k] = []
		c.escape = false
		return
	var f = holding(s, u)
	if f != null: c.escape = false                # no se entra dejando a alguien colgado
	c["debe"] = c.escape and owes_antenna(s, u)
	if c.debe: c.escape = false
	if not libre: return
	c.recoger = f
	c.antena = antenna_open(s, u) and absi(int(s.antena.x) - x) + absi(int(s.antena.y) - y) == 1
	c.recarga = refill_at(s, u, x, y)
	_comandos_de_espuma(s, u, x, y, c)


# ¿puede u ir a revisar la antena de popa? Depende de lo que se haya decidido (respuestas.antena).
static func antenna_open(s: Dictionary, u: Dictionary) -> bool:
	if not s.has("antena") or s.flags.get("antena", false) or not s.flags.get("ir_antena", false): return false
	if str(s.contra) == "" or not _capitan_vivo(s): return true
	var contra = unit_by_id(s, str(s.contra))
	if contra == null or not contra.alive: return true
	if s.flags.get("solto", false): return u.id == s.contra
	return u.id == s.contra or u.id == CAPITAN


static func act_antenna(s: Dictionary, u: Dictionary) -> Array:
	face(u, int(s.antena.x), int(s.antena.y))
	u.acted = true
	s.flags["antena"] = true
	s.antena["por"] = u.id
	var ev := [{"t": "antenna", "id": u.id}]
	gain_xp(s, u, XP_OBJETIVO, ev)
	return ev


# --- la discusión ---

# Lo que contesta el capitán (o lo que se decide sobre la antena): a quién le cambia la
# lealtad, y cuánto. s.cambio: por tripulante, lo que se movió de verdad (lo muestra la pantalla).
static func _responder(s: Dictionary, clave: String, valor: String) -> void:
	var r: Dictionary = s.respuestas[clave].get(valor, {})
	var antes := {}
	for u in s.units:
		if u.team == "player" and u.alive: antes[u.id] = loyalty(s, u)
	if _capitan_vivo(s):
		var otro = unit_by_id(s, str(s.contra))
		var cambios: Dictionary = r.get("lealtad", {}).duplicate()
		_sumar_lealtad(s, cambios, str(r.get("por", "")).format({"contra": otro.name if otro != null else ""}))
		if caught(s, clave): _sumar_lealtad(s, r.get("pillado", {}), str(r.get("mentira", "")))
	s["cambio"] = {}
	for u in s.units:
		if u.team != "player" or not u.alive or antes.get(u.id) == null: continue
		var n = _entero(float(loyalty(s, u)) - float(antes[u.id]))
		if n != 0: s.cambio[u.id] = n
	s["cambio_de"] = clave
	if clave == "antena":
		s.flags["ir_antena"] = true               # diga lo que diga el capitán, la va a ver
		if valor in SE_SUELTA and tied(s):        # suelta el cable, y el capitán queda sin nadie del otro lado
			s.flags["solto"] = true
			for c in s.cuerdas: c.ids.erase(s.contra)
			s.cuerdas = s.cuerdas.filter(func(c): return c.ids.size() > 1)


# Lo que termina con quien le discute al capitán fuera de su cable: que él lo deje soltarse, que
# le diga que no van (se suelta igual) o que ni lo haya esperado (ver fed_up).
const SE_SUELTA := ["suelta", "no", "harto"]


# ¿Quien le discute al capitán se suelta del cable sin esperar a ver qué contesta? Sí, si desconfía
# mucho de él (antena.harto, o menos) y al capitán le queda poco prestigio.
static func fed_up(s: Dictionary) -> bool:
	if not tied(s): return false
	var n = loyalty(s, unit_by_id(s, str(s.contra)))
	return n != null and float(n) <= float(s.antena.get("harto", -LEAL_TOPE)) and not respected(s)


# ¿El capitán conserva su prestigio? Sin salas perdidas, y con menos de dos muertos hasta ahora.
static func respected(s: Dictionary) -> bool:
	if not _capitan_vivo(s): return false
	var l: Dictionary = s.get("legado", {})
	if int(l.get("prestigio", 0)) + int(s.get("prestigio", 0)) < 0: return false
	var muertos := {}
	for c in l.get("caidos", []): if not c.get("dormido", false): muertos[str(c.id)] = true
	for u in s.units: if u.team == "player" and not u.alive and not u.has("cosa"): muertos[str(u.id)] = true
	return muertos.size() < 2


# ¿u es quien le discute al capitán y todavía no vio la antena? No entra en la nave hasta verla.
static func owes_antenna(s: Dictionary, u: Dictionary) -> bool:
	return s.has("antena") and u.id == str(s.get("contra", "")) and _capitan_vivo(s) and s.flags.get("ir_antena", false) and not s.flags.get("antena", false)


# Si cayó quien le discutía al capitán, otro toma la palabra (ya sin cable de por medio).
static func _revisar_quien_discute(s: Dictionary) -> void:
	var u = unit_by_id(s, str(s.contra))
	if str(s.contra) == "" or (u != null and u.alive): return
	s.contra = ""
	for id in s.cable.contra:
		var o = unit_by_id(s, id)
		if o != null and on_map(o) and o.id != CAPITAN:
			s.contra = o.id
			return


# Cuántas casillas hay desde (x, y) hasta el vacío yendo derecho hacia (vx, vy). 99 si lo corta
# algo que sobresale.
static func to_void(s: Dictionary, x: int, y: int, vx: int, vy: int) -> int:
	for i in range(1, 64):
		var nx: int = x + vx * i
		var ny: int = y + vy * i
		if not in_map(s, nx, ny) or VACIO.has(tile_at(s, nx, ny)): return i
		if not walkable(s, nx, ny) and breach_at(s, nx, ny) == null: break
	return 99


# Lo más cerca que le queda el vacío a (x, y), en línea recta.
static func void_near(s: Dictionary, x: int, y: int) -> int:
	var n := 99
	for j in range(4): n = mini(n, to_void(s, x, y, DIR_X[j], DIR_Y[j]))
	return n


# ¿un golpe puede sacar de la nave a quien esté en (x, y)? (Hay vacío a un empujón, sin nada en
# el medio que lo frene, y lugar para quien golpee. En la zanja, no.)
static func al_borde(s: Dictionary, x: int, y: int) -> bool:
	if not s.has("empujon") or has_grip(s, x, y): return false
	var pasos: int = int(s.empujon.n)
	for k in s.empujon.get("fuerte", {}): pasos = maxi(pasos, int(s.empujon.fuerte[k]))
	for j in range(4):
		if walkable(s, x - DIR_X[j], y - DIR_Y[j]) and to_void(s, x, y, DIR_X[j], DIR_Y[j]) <= pasos: return true
	return false


# ¿el capitán y quien le discute siguen atados?
static func tied(s: Dictionary) -> bool:
	var cap = unit_by_id(s, CAPITAN)
	return cap != null and mates_of(s, cap).any(func(o): return o.id == str(s.contra))


# ¿y volvieron, o siguen, en el mismo cable? (También cuando ya entraron.)
static func same_rope(s: Dictionary) -> bool:
	var cap = unit_by_id(s, CAPITAN)
	var c = rope_of(s, cap) if cap != null and cap.alive else null
	return c != null and c.ids.has(str(s.contra))


# ¿quien le discute al capitán leyó el registro que lo desmiente en esto?
static func caught(s: Dictionary, clave: String) -> bool:
	return s.respuestas.get(clave, {}).get("prueba", []).any(func(p): return s.get("pruebas", []).has(p))


# De qué lado está cada uno, por su lealtad: { capitan, contra, dudan }, listas de ids. Sin
# contar a los dos que discuten. Con menos de un punto para un lado, todavía duda.
static func sides(s: Dictionary) -> Dictionary:
	var out := {"capitan": [], "contra": [], "dudan": []}
	for u in s.units:
		if u.team != "player" or not u.alive or u.id == str(s.get("contra", "")): continue
		var n = loyalty(s, u)
		if n == null: continue
		(out.capitan if n >= 1 else (out.contra if n <= -1 else out.dudan)).append(u.id)
	return out


# --- el turno ---

static func _fin_de_fase_casco(s: Dictionary, ev: Array) -> Array:
	if s.phase != "enemy":
		_se_pierde_a_la_deriva(s, ev)
		if s.result != null: return ev
		start_phase(s, "enemy")
		ev.append({"t": "phase", "team": "enemy"})
		return ev
	_suben_al_casco(s, ev)
	_se_deshace_la_espuma(s, ev)
	_check_result(s, ev)
	if s.result != null: return ev
	_empieza_otro_turno(s, ev)
	return ev


# Por cada uno que cayó sube otro, todos a la vez, para que siempre haya los mismos: por los
# bordes o los huecos (el de la sala de agricultura y los de las salas perdidas) que más lejos le
# queden a la tripulación. Con la última grieta cerrada vienen olas.final más.
static func _suben_al_casco(s: Dictionary, ev: Array) -> void:
	var tope: int = int(s.olas.max) + (int(s.olas.get("final", 0)) if s.flags.get("soldadas", false) and not s.flags.get("pocos", false) else 0)
	var faltan: int = tope - _bichos_en_pie(s)
	if faltan <= 0: return
	var gente: Array = s.units.filter(func(u): return u.team == "player" and on_map(u) and not u.has("cosa"))
	var bocas: Array = s.olas.bordes.map(func(b): return {"x": int(b[0]), "y": int(b[1]), "de": {"borde": true}})
	for n in s.nidos: bocas.append({"x": int(n.boca[0]), "y": int(n.boca[1]), "de": {"nido": n.sala}})
	for b in bocas: b["lejos"] = gente.reduce(func(m, u): return mini(m, absi(u.x - b.x) + absi(u.y - b.y)), 99)
	stable_sort(bocas, func(a, b): return b.lejos - a.lejos)
	for i in range(faltan):
		var b: Dictionary = bocas[i % mini(bocas.size(), BOCAS)]
		var p = _libre_junto_a(s, b.x, b.y, 3)
		if p == null: continue
		var van: int = int(s.olas.get("van", 0))
		s.olas["van"] = van + 1
		_nace(s, str(s.olas.cls[van % s.olas.cls.size()]), p, ev, b.de)
		level_up(s.units[-1], int(s.olas.nivel))


# ¿queda afuera quien suelde?
static func _alguien_suelda(s: Dictionary) -> bool:
	return s.units.any(func(u): return u.team == "player" and u.alive and not u.escaped and class_of(u).get("seals", false))


# Sin nadie que suelde (murieron antes, cayeron o ya entraron), lo que falta se cierra con la
# espuma de emergencia de los trajes: todos la llevan, y entre todos alcanza para las grietas que
# quedan, contando la que no se abrió, y unas pocas cargas más (foam.sobran). Es una sola vez.
static func _a_pura_espuma(s: Dictionary, ev) -> void:
	if s.flags.get("a_pura_espuma", false) or _alguien_suelda(s): return
	s.flags["a_pura_espuma"] = true
	var falta := 0
	for b in s.breaches: if b.open: falta += int(b.need) - int(b.done)
	for b in s.tardias: falta += int(b.need)
	if not s.has("robot"): s.espuma = maxi(int(s.espuma), falta + int(s.gomas.sobran))      # quien sale solo lleva lo que puede cargar: el resto, en el robot
	for u in s.units:
		if u.team == "player" and u.alive and not u.has("cosa") and apoyo_of(u) == 0: u["aerosol"] = true
	if ev != null: ev.append({"t": "mochilas", "cargas": int(s.espuma)})


static func _check_casco(s: Dictionary, ev: Array) -> void:
	var afuera := 0
	var adentro := 0
	for u in s.units:
		if u.team != "player" or not u.alive or u.has("cosa"): continue
		if u.escaped: adentro += 1
		else: afuera += 1
	var abiertas: int = open_breaches(s).size()
	_revisar_quien_discute(s)
	if afuera > 0:
		if abiertas > 0 and not _alguien_suelda(s):
			var r = unit_by_id(s, s.relief.id) if s.has("relief") else null
			if r == null or r.escaped or _relevar(s, ev) == null: _a_pura_espuma(s, ev)
		_suplir(s, ev)
		_pasar_aerosol(s, ev)
		if abiertas == 0 and not s.flags.get("soldadas", false):
			s.flags["soldadas"] = true
			if not _capitan_vivo(s): s.flags["ir_antena"] = true
			ev.append({"t": "welded"})
		return
	s.result = "defeat" if adentro == 0 else ("victory" if abiertas == 0 else "retreat")
	s.reason = "todos" if adentro == 0 else ("soldado" if abiertas == 0 else "grietas")
	ev.append({"t": "result", "result": s.result, "reason": s.reason})


# Lo que el casco suma al legado: lo que dijo el capitán, si se revisó la antena, de qué lado
# quedó cada uno, y quien salió preso vuelve a su encierro.
static func _legar_casco(s: Dictionary, out: Dictionary) -> void:
	out["dichos"] = s.decisiones.duplicate()
	for k in ["parejas", "racion"]: out.dichos.erase(k)
	var vio = unit_by_id(s, str(s.contra))        # quien le discute la vio igual, desde la esclusa
	out["antena"] = s.flags.get("antena", false) or (s.flags.get("ir_antena", false) and _capitan_vivo(s) and vio != null and vio.alive)
	out["bandos"] = sides(s)
	out["grietas_casco"] = open_breaches(s).size()
	_devolver_presos(out)


# ---------- la nave: la helada ----------
#
# «Todos arriba» (capítulo 7). Hace falta gente, y queda gente dormida más abajo, en la
# cubierta de carga, sin calefacción. Bajan dos (party.cupo), y uno más por cada uno de los de la
# bodega que ya haya despertado antes (Amparo): los que elija el jugador (decidir "bajan", ver
# set_down); el capitán y el segundo se quedan en el puente, vigilándose. Los que no bajan esperan en s.arriba: no están en el mapa, pero siguen a bordo.
#
# Casi todo el enjambre está congelado: u.hielo es { n, max, golpes, de }. Un bicho congelado no
# actúa, no contesta, no esquiva y es frágil (_golpe); roto así deja poca experiencia. Lo que lo
# despierta es el calor, y nada más. El hielo baja en el momento en que le llega (heat_of):
#   - cuando un tripulante termina lo suyo cerca, sin muros en el medio: ice.calor dice cuánto, según a
#     cuántos pasos esté (body_heat): pegado, más; a cuatro, lo mínimo; más lejos, nada. Cada uno,
#     una vez por turno a cada congelado (de: quiénes ya le dieron su calor). El enjambre no
#     calienta: los que montan guardia al lado de uno congelado no lo despiertan;
#   - con cada golpe caliente dado cerca (las armas con calor, y las cargas), lo que ice.golpe
#     personas paradas ahí; y con una cuna encendida, lo que ice.cuna personas paradas al lado de ella:
#     al encenderla, y después al empezar cada turno mientras siga así;
#   - el calor de un turno no le suma nada al del que sigue. Al terminar el turno dan el suyo los que
#     se quedaron sin actuar, y a quien no le llegó nada en todo el turno vuelve a juntar ice.enfria;
#   - en el depósito está la calefacción (s.heater): cualquiera la enciende desde la entrada
#     (act_heater), y pierden todo el hielo, y despiertan, los que haya adentro, todos a la vez.
# Sin hielo, despierta ahí mismo: no actúa ese turno, y desde el que sigue caza como el resto. No
# hay refuerzos: los que hay son los que se ven.
#
# s.cunas: donde duerme alguien ({ id, x, y, fase, turno, por, oculta… }). Cualquiera la
# enciende desde al lado (act_wake) y, en otro turno, él u otro lo saca; quien lo saca le cuenta
# lo que pasó, y de eso depende a quién le cree (ver «lo que les cuentan»). Recién despierto
# solo puede caminar un turno (mareado).
#
# Se vuelve a subir por el montacargas, al fondo de todo (s.lift). Sube solo, y con eso se gana, cuando
# despertaron los tres de la bodega, están todos los de abajo en la plataforma y no hay nadie del
# enjambre despierto (_check_helada). Lo que siga congelado, esté donde esté, no lo detiene: queda
# anotado, y vuelve en el capítulo que sigue. Se pierde si caen todos los que están abajo.

const HUECO := {"ú": true, "ū": true}             # por ahí se cae a la cubierta de abajo
const RELEVO := ["duarte", "amparo", "lucio"]     # los que despiertan recién en este capítulo


static func _crear_helada(s: Dictionary, chapter: Dictionary) -> void:
	s["kind"] = "helada"
	s["alturas"] = true
	s["decisiones"] = {}
	s["ice"] = Data.ints(chapter.ice.duplicate(true))
	s["grupo"] = Data.ints(chapter.party.duplicate(true))
	s["relevo"] = Data.ints(chapter.relay.duplicate(true))
	s["zonas"] = Data.ints(chapter.zones.duplicate(true))
	s["deposito"] = Data.ints(chapter.deposito.duplicate(true))
	s["pisadas"] = []                             # qué partes del recorrido ya se pisaron
	s["cunas"] = []
	s["contado"] = {}                             # a cada uno que despertó, quién y qué le contó: { por, version }
	s["born"] = 0
	var l: Dictionary = s.get("legado", {})
	if not s.has("legado"): _hacer_veteranos(s, chapter.get("veterans", {}))
	# el enjambre: los que trae el mapa y, si en el capítulo 2 se perdió la sala de relevo, los que
	# la tomaron: siguieron bajando hasta acá
	var hielo := {}
	for d in chapter.units:
		if d.get("hielo", false): hielo[key(int(d.x), int(d.y))] = true
	if l.get("salas", []).has("nave2"):
		for d in chapter.get("extra_relevo", []):
			if unit_at(s, int(d.x), int(d.y)) != null: continue
			var u := _make_unit(d, 100 + s.units.size())
			u.ai = "hunt"
			s.units.append(u)
			hielo[key(u.x, u.y)] = true
	for u in s.units:
		if u.team != "enemy": continue
		level_up(u, int(chapter.nivel))
		if not hielo.has(key(u.x, u.y)): continue
		if u.ai == null: u.ai = "hunt"
		_congelar(s, u)
	# las cunas: las tres de la bodega, y las de la tropa que siga durmiendo (cuando la sala de
	# relevo se quedó sin corriente, el riel las bajó solo hasta acá)
	for d in chapter.berths:
		if unit_by_id(s, str(d.id)) != null or murio(s, str(d.id)):      # ya la habían despertado (ver pod_defs): el riel se llevó la cápsula
			s.tiles[int(d.y)][int(d.x)] = "ñ"
			s.grupo.cupo = mini(int(s.grupo.cupo) + 1, s.grupo.lugares.size())      # abajo despierta uno menos: baja uno más
			continue
		var c := {"id": str(d.id), "x": int(d.x), "y": int(d.y), "fase": 0, "turno": 0, "por": "", "hace_falta": true,
			"def": {"id": d.id, "cls": d.cls, "name": d.name, "look": d.look}}
		if d.get("oculta", false):
			c["oculta"] = true
			s.tiles[c.y][c.x] = "É"
		s.cunas.append(c)
	var i := 0
	for id in chapter.spare.quien:
		if i >= chapter.spare.lugares.size(): break
		if not duerme(s, str(id)) and not l.get("caidos", []).any(func(x): return str(x.id) == str(id) and x.get("dormido", false)): continue
		for def in chapter.units:
			if str(def.get("id", "")) != str(id): continue
			var p: Array = chapter.spare.lugares[i]
			s.cunas.append({"id": str(id), "x": int(p[0]), "y": int(p[1]), "fase": 0, "turno": 0, "por": "", "nivel": int(chapter.spare.nivel),
				"def": {"id": def.id, "cls": def.cls, "name": def.name, "look": def.look}})
			s.tiles[int(p[1])][int(p[0])] = "Ú"
			i += 1
	s["lift"] = Data.ints(chapter.lift.duplicate(true))
	s["heater"] = Data.ints(chapter.heater.duplicate(true))
	s.heater["on"] = 0                            # en qué turno se encendió (0: todavía no)
	for u in s.units: u.dir = [-1, 0] if u.team == "enemy" else [1, 0]
	# quiénes bajan
	s["arriba"] = []
	set_down(s, default_down(s))
	# en las cunas hay alguien más, y el capitán había dicho que no
	if lied_to(s): _sumar_lealtad(s, {"resto": chapter.lie.lealtad}, str(chapter.lie.por))


# --- quiénes bajan ---

# Los que pueden bajar, en el orden en que los propone el juego. Los que se quedan siempre
# arriba (party.arriba) solo bajan si no queda nadie más; el segundo, antes que el capitán.
static func can_go(s: Dictionary) -> Array:
	var todos: Array = s.units.filter(func(u): return u.team == "player" and u.alive) + s.arriba
	var out := []
	for id in s.grupo.orden:
		if todos.any(func(u): return str(u.id) == str(id)): out.append(str(id))
	if out.is_empty():
		var quedan: Array = s.grupo.arriba.filter(func(id): return todos.any(func(u): return str(u.id) == str(id)))
		if not quedan.is_empty(): out.append(str(quedan[-1]))
	return out


static func default_down(s: Dictionary) -> Array:
	return can_go(s).slice(0, int(s.grupo.cupo))


# ¿hay algo que elegir? Con cupo o menos, bajan todos.
static func picks_party(s: Dictionary) -> bool:
	return can_go(s).size() > int(s.grupo.cupo)


# Bajan estos (ids, en orden: así se ubican), y los demás esperan arriba.
static func set_down(s: Dictionary, ids: Array) -> void:
	var pueden := can_go(s)
	var van := []
	for id in ids + pueden:
		if pueden.has(str(id)) and not van.has(str(id)) and van.size() < int(s.grupo.cupo): van.append(str(id))
	var todos: Array = s.units.filter(func(u): return u.team == "player") + s.arriba
	s.units = s.units.filter(func(u): return u.team != "player")
	s.arriba = []
	var bajan := []
	for u in todos:
		if van.has(str(u.id)): bajan.append(u)
		else: s.arriba.append(u)
	stable_sort(bajan, func(a, b): return van.find(str(a.id)) - van.find(str(b.id)))
	for i in range(bajan.size()):
		var u: Dictionary = bajan[i]
		var p: Array = s.grupo.lugares[i]
		u.x = int(p[0])
		u.y = int(p[1])
		u.home = [u.x, u.y]
		u["sx"] = u.x
		u["sy"] = u.y
	s.units = bajan + s.units
	s.flags["adrenalina"] = _dosis(s) > 0
	for u in s.units:
		if u.team == "player": u["adre"] = _dosis(s)


# Cuántas dosis de adrenalina lleva cada uno de los que bajan: una si no baja nadie que sepa
# curar, y una más con la rama de medicina.
static func _dosis(s: Dictionary) -> int:
	return (0 if s.units.any(func(u): return u.team == "player" and u.alive and heal_of(u) > 0) else 1) + (1 if s.get("rama", "") == "medicina" else 0)


# ¿id se quedó arriba, en el puente?
static func upstairs(s: Dictionary, id: String) -> bool:
	return s.get("arriba", []).any(func(u): return str(u.id) == id and u.alive)


# --- el hielo ---

static func _congelar(s: Dictionary, u: Dictionary) -> void:
	var n: int = int(s.ice.hielo.get(u.cls, 8))
	u["hielo"] = {"n": n, "max": n, "golpes": 0, "de": []}
	u.stun = 1                                    # mientras dure el hielo no se le pasa (ver end_phase)


static func frozen(u: Dictionary) -> bool:
	return u.has("hielo") and u.alive


static func statues(s: Dictionary) -> Array:
	return s.units.filter(func(u): return u.has("hielo") and on_map(u))


static func in_depot(s: Dictionary, x: int, y: int) -> bool:
	return s.has("deposito") and x >= int(s.deposito.x0) and x <= int(s.deposito.x1) and y >= int(s.deposito.y0) and y <= int(s.deposito.y1)


# Cuánto hielo saca una persona a esos pasos (0 y 1 es lo mismo: pegada).
static func body_heat(s: Dictionary, pasos: int) -> int:
	return int(s.ice.calor[maxi(1, pasos) - 1]) if pasos <= s.ice.calor.size() else 0


# Las casillas a las que llega el calor desde (x, y), sin atravesar muros ni carga. clave -> pasos.
static func warm_tiles(s: Dictionary, x: int, y: int) -> Dictionary:
	var lejos: int = s.ice.calor.size()
	var out := {key(x, y): 0}
	var cola := [[x, y]]
	while not cola.is_empty():
		var p: Array = cola.pop_front()
		var d: int = out[key(p[0], p[1])]
		if d >= lejos: continue
		for j in range(4):
			var nx: int = p[0] + DIR_X[j]
			var ny: int = p[1] + DIR_Y[j]
			if out.has(key(nx, ny)) or not in_map(s, nx, ny) or Data.OPAQUE.has(tile_at(s, nx, ny)): continue
			out[key(nx, ny)] = d + 1
			cola.append([nx, ny])
	return out


# El calor que le llega ahora a u (congelado), y todavía no le había llegado en este turno:
# { cuerpos, golpes, cuna, sala, calor, queda, despierta, de }: los cuatro primeros, cuánto le saca
# cada cosa. Lo dan los que ya hicieron lo suyo. quien: alguien más, que está por hacerlo; y donde,
# casillas supuestas de algunos ({ id: [x, y] }): así se ve qué pasaría antes de mover. mas: el calor
# de un golpe que todavía no se dio (hot_hit). cierra: se termina el turno, y cuentan también los
# que no actuaron.
static func heat_of(s: Dictionary, u: Dictionary, donde: Dictionary = {}, mas: int = 0, quien: String = "", cierra: bool = false) -> Dictionary:
	var yo: Array = donde.get(u.id, [u.x, u.y])
	var cerca := warm_tiles(s, int(yo[0]), int(yo[1]))
	var ya: Array = u.hielo.get("de", [])
	var de := []
	var cuerpos := 0
	for o in s.units:
		if o.team == "enemy" or not on_map(o) or o.has("cosa") or ya.has(o.id): continue
		if not (o.acted or cierra or str(o.id) == quien): continue
		var p: Array = donde.get(o.id, [o.x, o.y])
		var k: int = key(int(p[0]), int(p[1]))
		if not cerca.has(k): continue
		cuerpos += body_heat(s, cerca[k])
		de.append(o.id)
	var cuna := 0
	for c in s.cunas:
		if int(c.fase) != 1 or ya.has("cuna:" + str(c.id)): continue
		var pasos := 99                               # desde la más cercana de sus casillas de al lado
		for j in range(4):
			if walkable(s, c.x + DIR_X[j], c.y + DIR_Y[j]): pasos = mini(pasos, int(cerca.get(key(c.x + DIR_X[j], c.y + DIR_Y[j]), 99)))
		if body_heat(s, pasos) == 0: continue
		cuna += int(s.ice.cuna) * body_heat(s, pasos)
		de.append("cuna:" + str(c.id))
	var golpes: int = int(u.hielo.golpes) + mas
	if golpes > 0 and not ya.has("golpe"): de.append("golpe")
	var sala := 0
	if heater_on(s) and in_depot(s, int(yo[0]), int(yo[1])):      # con la calefacción encendida, ahí no dura nada congelado
		sala = int(u.hielo.n)
		de.append("sala")
	var calor: int = cuerpos + golpes + cuna + sala
	var queda: int = maxi(0, int(u.hielo.n) - calor)
	if cierra and ya.is_empty() and calor == 0: queda = mini(int(u.hielo.max), int(u.hielo.n) + int(s.ice.enfria))
	return {"cuerpos": cuerpos, "golpes": golpes, "cuna": cuna, "sala": sala, "calor": calor, "queda": queda, "despierta": queda <= 0, "de": de}


# Lo que le pasa al hielo de cada uno si quien hace lo suyo ahora, con esas casillas supuestas:
# id -> heat_of. salvo: ids que ya no van a estar (a quien se está por romper). foco: dónde caería,
# antes, un golpe caliente ([x, y]), o null.
static func heat_map(s: Dictionary, donde: Dictionary = {}, salvo: Array = [], quien: String = "", foco = null) -> Dictionary:
	var out := {}
	var golpe: Dictionary = {} if foco == null else hot_hit(s, int(foco[0]), int(foco[1]))
	for u in statues(s):
		if not salvo.has(u.id): out[u.id] = heat_of(s, u, donde, int(golpe.get(u.id, 0)), quien)
	return out


# Lo mismo, si lo que hace u (desde donde está) es con la cuna c: al encenderla, suma lo que calienta
# ella; al abrirla, lo que calienta quien sale.
static func wake_heat(s: Dictionary, u: Dictionary, c: Dictionary) -> Dictionary:
	if int(c.fase) == 0:
		c.fase = 1
		var con := heat_map(s, {}, [], str(u.id))
		c.fase = 0
		return con
	var p = _donde_sale(s, c, str(u.id))
	return heat_map(s, {}, [], str(u.id)) if p == null else _calor_al_salir(s, c, p[0], p[1], str(u.id))


# Dónde queda de pie quien sale de la cuna c: la casilla libre más cercana desde la que no despierta a
# nadie, y entre las igual de cercanas, la que menos calienta.
static func _donde_sale(s: Dictionary, c: Dictionary, quien: String) -> Variant:
	var mejor = null
	var menos := 0
	for paso in range(1, 5):
		for dx in range(-paso, paso + 1):
			for dy in ([paso - absi(dx)] if absi(dx) == paso else [absi(dx) - paso, paso - absi(dx)]):
				var x: int = int(c.x) + dx
				var y: int = int(c.y) + dy
				if not walkable(s, x, y) or unit_at(s, x, y) != null or _pasos_entre(s, c, x, y, 4) != paso: continue
				var costo := paso * 1000
				for q in _calor_al_salir(s, c, x, y, quien).values(): costo += 100000 if q.despierta else int(q.calor)
				if mejor == null or costo < menos:
					mejor = [x, y]
					menos = costo
	return mejor


# Lo que le saca a cada congelado quien sale de la cuna c, de pie en (x, y), y quien la abrió.
static func _calor_al_salir(s: Dictionary, c: Dictionary, x: int, y: int, quien: String) -> Dictionary:
	var out := {}
	var cerca := warm_tiles(s, x, y)
	var fase: int = c.fase
	c.fase = 2                                             # abierta, la cuna ya no calienta
	for e in statues(s): out[e.id] = heat_of(s, e, {}, body_heat(s, cerca.get(key(e.x, e.y), 99)), quien)
	c.fase = fase
	return out


# A cuántos pasos de la cuna c está (x, y), caminando: -1 si son más de lejos.
static func _pasos_entre(s: Dictionary, c: Dictionary, x: int, y: int, lejos: int) -> int:
	var cola := [[int(c.x), int(c.y), 0]]
	var vistas := {key(c.x, c.y): true}
	while not cola.is_empty():
		var p: Array = cola.pop_front()
		if p[0] == x and p[1] == y: return p[2]
		if p[2] >= lejos: continue
		for j in range(4):
			var nx: int = p[0] + DIR_X[j]
			var ny: int = p[1] + DIR_Y[j]
			if vistas.has(key(nx, ny)) or not walkable(s, nx, ny): continue
			vistas[key(nx, ny)] = true
			cola.append([nx, ny, p[2] + 1])
	return -1


# Lo que saca un golpe caliente en (x, y) a cada congelado que tenga cerca: id -> cuánto.
static func hot_hit(s: Dictionary, x: int, y: int) -> Dictionary:
	var out := {}
	var cerca := warm_tiles(s, x, y)
	for u in statues(s):
		if cerca.has(key(u.x, u.y)): out[u.id] = int(s.ice.golpe) * body_heat(s, cerca[key(u.x, u.y)])
	return out


static func _calienta(s: Dictionary, x: int, y: int) -> void:
	if not s.has("ice"): return
	var golpe := hot_hit(s, x, y)
	for u in statues(s): u.hielo.golpes = int(u.hielo.golpes) + int(golpe.get(u.id, 0))


# Alguien de la tripulación terminó lo suyo (o empieza el turno): el calor hace lo suyo ahí mismo,
# en todos a la vez. Lo llaman las acciones, y no hace nada fuera de este capítulo.
static func _irradia(s: Dictionary, ev: Array) -> Array:
	if s.has("ice") and s.phase == "player" and s.result == null:
		_corre_el_calor(s, ev)
		_check_helada(s, ev, true)
	return ev


# cierra: se termina el turno de la tripulación (ver heat_of).
static func _corre_el_calor(s: Dictionary, ev: Array, cierra: bool = false) -> void:
	var lista := []
	var despiertan := []
	var mapa := {}
	for u in statues(s): mapa[u.id] = heat_of(s, u, {}, 0, "", cierra)
	for u in statues(s):
		var h: Dictionary = mapa[u.id]
		var de: int = int(u.hielo.n)
		var ya: Array = u.hielo.get("de", [])
		u.hielo.n = h.queda
		u.hielo.golpes = 0
		u.hielo["de"] = ya + h.de
		if cierra: u.hielo.de = []
		if h.queda != de: lista.append({"id": u.id, "de": de, "a": h.queda})
		if h.despierta: despiertan.append(u)
	if not lista.is_empty(): ev.append({"t": "heat", "lista": lista})
	for u in despiertan: _despierta_el_bicho(s, u)
	if not despiertan.is_empty(): ev.append({"t": "awake", "ids": despiertan.map(func(u): return u.id)})


# u, del enjambre, se queda sin hielo: le dura el aturdimiento hasta que termine el turno enemigo.
# (desperto lo borra _fin_de_fase_helada)
static func _despierta_el_bicho(s: Dictionary, u: Dictionary) -> void:
	_contar(s, "despiertos", 1)
	u.erase("hielo")
	u.stun = 1
	u["desperto"] = true


# --- las cunas ---

static func berth_at(s: Dictionary, x: int, y: int) -> Variant:
	for c in s.get("cunas", []):
		if c.x == x and c.y == y and not c.get("oculta", false): return c
	return null


# Los de la bodega que todavía duermen; en cuántas ya se sabe que hay alguien.
static func still_asleep(s: Dictionary) -> Array:
	return s.get("cunas", []).filter(func(c): return c.get("hace_falta", false) and int(c.fase) < 2)


# Las cunas en las que u puede hacer algo desde (x, y): encenderla, o sacar a quien duerme si se
# encendió en un turno anterior.
static func berths_near(s: Dictionary, x: int, y: int) -> Array:
	var out := []
	for j in range(4):
		var c = berth_at(s, x + DIR_X[j], y + DIR_Y[j])
		if c == null or int(c.fase) >= 2 or (int(c.fase) == 1 and int(c.turno) >= int(s.turn)): continue
		out.append(c)
	return out


static func act_wake(s: Dictionary, u: Dictionary, c: Dictionary) -> Array:
	var ev := []
	face(u, c.x, c.y)
	u.acted = true
	if int(c.fase) == 0:
		c.fase = 1
		c.turno = s.turn
		ev.append({"t": "berth_lit", "id": c.id, "by": u.id, "x": c.x, "y": c.y})
		return _irradia(s, ev)
	var p = _donde_sale(s, c, str(u.id))
	if p == null: return ev
	c.fase = 2
	c.por = str(u.id)
	_contar(s, "cunas", 1)
	s.tiles[c.y][c.x] = "Ü"
	var def: Dictionary = c.def.duplicate()
	def["team"] = "player"
	def["x"] = p[0]
	def["y"] = p[1]
	var n := _make_unit(def, 0)
	s["ultimo"] = n.id                            # de quién hablan por: y cuenta: en el guion
	n["por"] = str(u.id)
	if s.has("legado"):
		s.legado["caidos"] = s.legado.get("caidos", []).filter(func(x): return str(x.id) != str(c.id))
		_recordar_ficha(s, n)
	if c.has("nivel") and int(n.lvl) < int(c.nivel): _subir_a(s, n, int(c.nivel))
	if s.has("racion"): _servir(n, str(s.racion))
	n["adre"] = 1 if s.flags.get("adrenalina", false) else 0
	n["sx"] = n.x
	n["sy"] = n.y
	n.home = [n.x, n.y]
	n.acted = true
	n["mareado"] = int(s.turn) + 1                # y el turno que sigue, solo camina
	face(n, u.x, u.y)
	s.units.append(n)
	var que := {"t": "wake_up", "id": n.id, "by": u.id, "x": n.x, "y": n.y, "cuna": [c.x, c.y], "version": ""}
	ev.append(que)
	if c.get("hace_falta", false):
		que.version = version_of(s, u)
		s.contado[n.id] = {"por": str(u.id), "version": que.version}
		var cuanto: int = int(s.relevo.get(que.version, 0))
		if cuanto != 0: _sumar_lealtad(s, {n.id: cuanto}, ("%s le contó lo que pasó, y le creyó al capitán" if cuanto > 0 else "%s le contó lo que pasó, y desconfía del capitán") % u.name, ev)
	gain_xp(s, u, XP_OBJETIVO, ev)
	_check_result(s, ev)
	return _irradia(s, ev)


# Sube a u, de la tripulación, hasta el nivel n, sin elegir por el jugador ninguna habilidad.
static func _subir_a(s: Dictionary, u: Dictionary, n: int) -> void:
	while int(u.lvl) < n:
		u.lvl += 1
		_crecer(s, u)
		if int(u.pend) < left_to_learn(u): u.pend += 1
	u.hp = u.maxhp


# ¿u acaba de despertar y todavía no puede hacer nada más que caminar?
static func dizzy(s: Dictionary, u: Dictionary) -> bool:
	return int(u.get("mareado", 0)) >= int(s.turn) and u.has("mareado")


# --- lo que les cuentan ---

# Qué versión de lo que pasó cuenta u: "capitan" si confía en él, "contra" si no, "duda" si está
# en el medio, y "sola" si no hay capitán de quien hablar.
static func version_of(s: Dictionary, u: Dictionary) -> String:
	if u.id == CAPITAN: return "capitan"
	var n = loyalty(s, u)
	if n == null: return "sola"
	return "capitan" if n >= 1 else ("contra" if n <= -1 else "duda")


# --- el gancho ---

# Adónde va a parar o si u lo engancha desde (ax, ay): { x, y, hoyo }, o null si no se mueve. Lo
# trae en línea recta hasta quedar al lado, como mucho lo que diga su clase (gancho) y una más
# con Tirón fuerte; a un perforador, la mitad. Un enemigo que pase por un hueco del piso se cae;
# a un compañero lo levanta y lo pasa por encima, y lo deja donde pueda estar parado.
static func pull_plan(s: Dictionary, u: Dictionary, o: Dictionary, ax: int, ay: int) -> Variant:
	var n: int = class_of(u).get("gancho", 0)
	if n == 0 or o.has("coraza") or o.has("cosa") or (ax != o.x and ay != o.y): return null
	n += 1 if _sabe(u, "tironFuerte") else 0
	if o.cls == "perforador":
		@warning_ignore("integer_division")
		n = maxi(1, n / 2)
	var dx := _sign(ax - o.x)
	var dy := _sign(ay - o.y)
	var lejos: int = absi(ax - o.x) + absi(ay - o.y)
	var out = null
	for i in range(1, mini(n, lejos - 1) + 1):
		var x: int = o.x + dx * i
		var y: int = o.y + dy * i
		if HUECO.has(tile_at(s, x, y)):
			if not friendly(u, o): return {"x": x, "y": y, "hoyo": true}
			continue
		if not walkable(s, x, y): break
		var otro = unit_at(s, x, y)
		if otro != null and not is_same(otro, u) and not is_same(otro, o): break
		out = {"x": x, "y": y, "hoyo": false}
	return out


# Lo trae, y anota "hook". Devuelve si se cayó.
static func _traer(s: Dictionary, u: Dictionary, o: Dictionary, ev: Array) -> bool:
	var p = pull_plan(s, u, o, u.x, u.y)
	if p == null: return false
	var de := [o.x, o.y]
	o.x = p.x
	o.y = p.y
	ev.append({"t": "hook", "id": o.id, "by": u.id, "x": p.x, "y": p.y, "from": de, "hoyo": p.hoyo})
	if p.hoyo:
		if s.has("giro"): _al_pozo(s, o, ev, Vector2i(p.x, p.y))
		else: _kill(s, o, ev, "hole")
		return not o.alive
	return false


# u trae a un compañero (uno de commands_at().traer). El otro, si no actuó, puede actuar.
static func act_fetch(s: Dictionary, u: Dictionary, o: Dictionary) -> Array:
	var ev := []
	face(u, o.x, o.y)
	_traer(s, u, o, ev)
	o["sx"] = o.x                                 # lo trajeron: si se mueve, cuenta desde aquí
	o["sy"] = o.y
	u.acted = true
	gain_xp(s, u, XP_RECOGER, ev)
	return _irradia(s, ev)


# --- la carga de Amparo ---

# Una carga que se lanza y estalla en el acto (bomba, en su clase: lleva, lejos, centro, lado y
# empuja). Hiere a todo el que alcance, sea de quien sea: más a quien está en la casilla donde cae, y
# menos a los de las ocho de alrededor, que además salen empujados hacia afuera. No atraviesa muros.

static func charge_of(u: Dictionary) -> Dictionary:
	return class_of(u).get("bomba", {})


static func charges_total(u: Dictionary) -> int:
	var n := int(charge_of(u).get("lleva", 0))
	return maxi(mini(n, 1), n + (2 if n > 0 and _sabe(u, "cargasExtra") else 0) - int(u.get("sinRepuestos", 0)))


static func charges_left(u: Dictionary) -> int:
	return maxi(0, charges_total(u) - int(u.get("usos", {}).get("bomba", 0)))


# A cuántos hiere en el centro y alrededor, con lo que sabe: [centro, lado].
static func charge_damage(u: Dictionary) -> Array:
	var c := charge_of(u)
	var mas := 5 if _sabe(u, "cargaDoble") else 0
	return [int(c.get("centro", 0)) + mas, int(c.get("lado", 0)) + mas]


# Dónde puede hacerla caer u desde (x, y): cualquier casilla que se pise, con o sin alguien encima,
# a la vista y a su alcance. Puede ser al lado suyo: entonces también la alcanza.
static func charge_tiles(s: Dictionary, u: Dictionary, x: int, y: int) -> Dictionary:
	var out := {}
	if charges_left(u) <= 0: return out
	var lejos := int(charge_of(u).lejos)
	for dy in range(-lejos, lejos + 1):
		for dx in range(-(lejos - absi(dy)), lejos - absi(dy) + 1):
			if dx == 0 and dy == 0: continue
			if walkable(s, x + dx, y + dy) and line_of_sight(s, x, y, x + dx, y + dy): out[key(x + dx, y + dy)] = true
	return out


# ¿La explosión en (cx, cy) llega a la casilla de al lado (x, y)? En diagonal, si no la tapan los dos lados.
static func _llega_la_onda(s: Dictionary, cx: int, cy: int, x: int, y: int) -> bool:
	if not in_map(s, x, y) or Data.OPAQUE.has(tile_at(s, x, y)): return false
	if x == cx or y == cy: return true
	return not Data.OPAQUE.has(tile_at(s, x, cy)) or not Data.OPAQUE.has(tile_at(s, cx, y))


# Las casillas que alcanza una carga en (cx, cy).
static func blast_tiles(s: Dictionary, cx: int, cy: int) -> Array:
	var out := []
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			if _llega_la_onda(s, cx, cy, cx + dx, cy + dy): out.append([cx + dx, cy + dy])
	return out


# Adónde sale despedido o si lo empujan n casillas hacia (dx, dy): { x, y, hoyo }, o null si no se
# mueve. Lo frenan un muro, la carga u otra pieza. Un enemigo que llega a un hueco del piso se
# cae; uno de la tripulación se agarra del borde. A un perforador, la mitad.
static func thrown_to(s: Dictionary, u: Dictionary, o: Dictionary, dx: int, dy: int, n: int) -> Variant:
	if o.has("cosa") or o.has("coraza") or o.get("flota", false): return null
	if o.cls == "perforador":
		@warning_ignore("integer_division")
		n = maxi(1, n / 2)
	var out = null
	var x: int = o.x
	var y: int = o.y
	for i in range(n):
		var nx := x + dx
		var ny := y + dy
		if dx != 0 and dy != 0 and Data.OPAQUE.has(tile_at(s, nx, y)) and Data.OPAQUE.has(tile_at(s, x, ny)): break
		if HUECO.has(tile_at(s, nx, ny)):
			if friendly(u, o): break
			return {"x": nx, "y": ny, "hoyo": true}
		if not in_map(s, nx, ny) or not can_step(s, x, y, nx, ny) or unit_at(s, nx, ny) != null: break
		x = nx
		y = ny
		out = {"x": x, "y": y, "hoyo": false}
	return out


# Lo que haría la carga de u si cae en (cx, cy), sin hacerlo: por cada uno al que alcanza, { id,
# centro, dmg, queda (vida), va (thrown_to), burbuja }. Primero el del centro.
static func blast(s: Dictionary, u: Dictionary, cx: int, cy: int) -> Array:
	var dmg := charge_damage(u)
	var out := []
	for o in s.units:
		if not on_map(o) or o.has("coraza") or o.has("robot") or o.get("flota", false): continue
		var dx: int = o.x - cx
		var dy: int = o.y - cy
		if maxi(absi(dx), absi(dy)) > 1 or not _llega_la_onda(s, cx, cy, o.x, o.y): continue
		if friendly(u, o) and _sabe(u, "cargaAmiga"): continue
		var centro := dx == 0 and dy == 0
		var cubre := int(o.get("burbuja", 0)) > 0
		var n: int = 0 if cubre else int(dmg[0 if centro else 1])
		var va = null if centro or cubre else thrown_to(s, u, o, dx, dy, int(charge_of(u).empuja))
		out.append({"id": o.id, "centro": centro, "dmg": n, "queda": maxi(0, int(o.hp) - n), "va": va, "burbuja": cubre})
	stable_sort(out, func(a, b): return int(b.centro) - int(a.centro))
	return out


# u lanza una carga a (x, y), y estalla. La experiencia, como en un ataque.
static func act_charge(s: Dictionary, u: Dictionary, x: int, y: int) -> Array:
	return _irradia(s, _de_una_vez(s, func() -> Array: return _estalla(s, u, x, y)))


static func _estalla(s: Dictionary, u: Dictionary, x: int, y: int) -> Array:
	var golpes := blast(s, u, x, y)
	face(u, x, y)
	_gastar(u, "bomba")
	u.acted = true
	var ev := [{"t": "boom", "id": u.id, "x": x, "y": y, "golpes": golpes}]
	_calienta(s, x, y)
	var capas := {}
	var hechos := []
	for g in golpes:
		var o: Dictionary = unit_by_id(s, g.id)
		if g.burbuja:
			capas[o.id] = true
			continue
		o.hp = g.queda
		if g.va == null or (o.hp == 0 and not g.va.hoyo): continue
		o.x = g.va.x
		o.y = g.va.y
		if o.has("sx"):                              # la empujaron: si se mueve, cuenta desde aquí
			o.sx = o.x
			o.sy = o.y
	_gastar_burbujas(s, capas, ev)
	for g in golpes:
		var o: Dictionary = unit_by_id(s, g.id)
		if g.va != null and g.va.hoyo:
			if s.has("giro"): _al_pozo(s, o, ev, Vector2i(g.va.x, g.va.y))
			else: _kill(s, o, ev, "hole")
		elif o.hp == 0: _kill(s, o, ev, "combat")
		if not friendly(o, u): hechos.append([o, not g.burbuja, not o.alive])
	if u.alive and on_map(u):
		if hechos.is_empty(): gain_xp(s, u, 1, ev)
		else: _premiar(s, u, hechos, ev)
		if _sabe(u, "cargaYPaso"): _con_resto(s, u, ev)
	_check_result(s, ev)
	return ev


# --- la calefacción del depósito ---

# s.heater: su control ({ x, y }), en la entrada del depósito, y en qué turno se encendió (on).
static func heater_on(s: Dictionary) -> bool:
	return s.has("heater") and int(s.heater.on) > 0


static func heater_near(s: Dictionary, x: int, y: int) -> bool:
	return s.has("heater") and int(s.heater.on) == 0 and absi(x - int(s.heater.x)) + absi(y - int(s.heater.y)) == 1 and not depot_statues(s).is_empty()


# Los que siguen congelados adentro del depósito.
static func depot_statues(s: Dictionary) -> Array:
	return statues(s).filter(func(u): return in_depot(s, u.x, u.y))


# u la enciende: se derrite el depósito entero, y despiertan todos los que haya ahí (ver heat_of).
static func act_heater(s: Dictionary, u: Dictionary) -> Array:
	face(u, int(s.heater.x), int(s.heater.y))
	u.acted = true
	s.heater.on = int(s.turn)
	var ev := [{"t": "heater", "id": u.id, "x": int(s.heater.x), "y": int(s.heater.y)}]
	gain_xp(s, u, XP_OBJETIVO, ev)
	return _irradia(s, ev)


# --- el montacargas ---

static func on_lift(s: Dictionary, x: int, y: int) -> bool:
	return s.has("lift") and _in_rect(s.lift, x, y)


# Los de la tripulación que todavía no están en la plataforma. Si son más de los que entran, a los que
# sobran les alcanza con estar pegados a ella.
static func off_lift(s: Dictionary) -> Array:
	if not s.has("lift"): return []
	var gente: Array = s.units.filter(func(u): return u.team == "player" and on_map(u))
	var afuera: Array = gente.filter(func(u): return not on_lift(s, u.x, u.y))
	var entran: int = (int(s.lift.x1) - int(s.lift.x0) + 1) * (int(s.lift.y1) - int(s.lift.y0) + 1)
	if gente.size() <= entran or gente.size() - afuera.size() < entran: return afuera
	return afuera.filter(func(u): return not range(4).any(func(j): return on_lift(s, u.x + DIR_X[j], u.y + DIR_Y[j])))


# --- el escudo ---

# Quién recibe el golpe que a, del enjambre, le tira a d: el compañero con escudo que d tenga
# al lado (el de más vida, si hay dos), o null.
static func shield_for(s: Dictionary, a: Dictionary, d: Dictionary) -> Variant:
	if friendly(a, d) or d.team == "enemy" or d.has("cosa") or class_of(d).get("escudo", false) or int(d.get("burbuja", 0)) > 0: return null
	var mejor = null
	for j in range(4):
		var o = unit_at(s, d.x + DIR_X[j], d.y + DIR_Y[j])
		if o == null or not friendly(o, d) or not class_of(o).get("escudo", false) or o.stun > 0 or o.get("flota", false): continue
		if mejor == null or o.hp > mejor.hp: mejor = o
	return mejor


# --- las partes del recorrido ---

# Lo que se descubre donde está parada la tripulación: la primera vez que alguien pisa una parte,
# "zone", y si tenía una cuna escondida, "berth_seen".
static func look_around(s: Dictionary) -> Array:
	var ev := []
	for z in s.get("zonas", []):
		if s.pisadas.has(z.id): continue
		var quien = null
		for u in s.units:
			if u.team == "player" and on_map(u) and _in_rect(z, u.x, u.y):
				quien = u
				break
		if quien == null: continue
		s.pisadas.append(z.id)
		for c in s.cunas:
			if c.id != str(z.get("ve", "")) or not c.get("oculta", false): continue
			c.erase("oculta")
			s.tiles[c.y][c.x] = "Ú"
			ev.append({"t": "berth_seen", "id": c.id, "x": c.x, "y": c.y})
		ev.append({"t": "zone", "id": z.id, "by": quien.id})
	return ev


# --- lo que se puede hacer ---

# Lo propio de la helada en commands_at: despertar (cunas) y, en cualquier capítulo donde estén
# ellos, traer (compañeros que alcanza el gancho) y bomba (casillas adonde lanzar una carga).
# calefaccion: está al lado de su control, y sigue apagada.
static func _comandos_del_relevo(s: Dictionary, u: Dictionary, x: int, y: int, c: Dictionary, libre: bool) -> void:
	c["traer"] = []
	c["bomba"] = {}
	c["despertar"] = []
	c["calefaccion"] = false
	if u.team != "player" or not libre: return
	if class_of(u).has("gancho"):
		for o in s.units:
			if not on_map(o) or is_same(o, u) or not friendly(o, u) or o.has("cosa") or o.get("flota", false): continue
			if weapon_reaches(s, weapon_of(u), x, y, o.x, o.y) and pull_plan(s, u, o, x, y) != null: c.traer.append(o)
	if class_of(u).has("bomba"): c.bomba = charge_tiles(s, u, x, y)
	if s.has("cunas"): c.despertar = berths_near(s, x, y)
	c.calefaccion = heater_near(s, x, y)


# --- el turno ---

static func _fin_de_fase_helada(s: Dictionary, ev: Array) -> Array:
	if s.phase != "enemy":
		_corre_el_calor(s, ev, true)
		_check_helada(s, ev, true)
		if s.result != null: return ev
		start_phase(s, "enemy")
		ev.append({"t": "phase", "team": "enemy"})
		return ev
	for u in s.units: u.erase("desperto")
	_check_helada(s, ev, true)
	if s.result != null: return ev
	s.turn += 1
	ev.append({"t": "turn", "n": s.turn})
	for u in s.units:
		if u.has("mareado") and not dizzy(s, u): u.erase("mareado")
	var arranque := []
	start_phase(s, "player", arranque)
	ev.append({"t": "phase", "team": "player"})
	ev.append_array(arranque)
	return _irradia(s, ev)                        # las cunas encendidas calientan al empezar


# Lo que falta para subir: { duermen: de la bodega, despiertos: del enjambre, suben y son: cuántos
# están en la plataforma, de cuántos }, y cuántos congelados quedan (quietos).
static func frost_left(s: Dictionary) -> Dictionary:
	var out := {"duermen": still_asleep(s).size(), "despiertos": 0, "quietos": statues(s).size(), "suben": 0, "son": 0}
	for u in s.units:
		if not on_map(u): continue
		if u.team == "player": out.son += 1
		elif u.team == "enemy" and not u.has("hielo"): out.despiertos += 1
	out.suben = out.son - off_lift(s).size()
	return out


# sube: ya se contó el calor de lo último que pasó, y el montacargas puede subir ("lift"). Antes no: el
# último en llegar a la plataforma puede haber despertado a uno.
static func _check_helada(s: Dictionary, ev: Array, sube: bool = false) -> void:
	if not s.units.any(func(u): return u.team == "player" and u.alive):
		s.result = "defeat"
		s.reason = "todos"
	else:
		var f := frost_left(s)
		if not sube or f.duermen > 0 or f.despiertos > 0 or f.suben < f.son: return
		s.result = "victory"
		s.reason = "relevo"
		ev.append({"t": "lift"})
	ev.append({"t": "result", "result": s.result, "reason": s.reason})


# Una partida guardada con otros números de hielo: con los de ahora, y a cada uno le queda la misma
# parte. Si es de antes de que el calor dependiera de a cuántos pasos se esté, también con el mapa de ahora.
static func _hielo_al_dia(s: Dictionary, chapter: Dictionary) -> void:
	var ice: Dictionary = Data.ints(chapter.ice.duplicate(true))
	if s.ice.has("calor") and s.ice.hielo == ice.hielo: return
	var de_antes: bool = not s.ice.has("calor")
	s.ice = ice
	if de_antes: _la_helada_de_antes(s, chapter)
	for u in statues(s):
		var n: int = int(s.ice.hielo.get(u.cls, 8))
		if int(u.hielo.max) == n and not de_antes: continue
		u.hielo.n = maxi(1, roundi(n * float(u.hielo.n) / float(u.hielo.max)))
		u.hielo.max = n
		if de_antes: u.hielo = {"n": u.hielo.n, "max": n, "golpes": 0, "de": []}
	_congelados_en_su_lugar(s, chapter)


# El congelado que ya no está donde dice el mapa va al lugar más cercano de los de su clase que
# quedó vacío: los números del hielo cuentan con que cada uno esté en el suyo.
static func _congelados_en_su_lugar(s: Dictionary, chapter: Dictionary) -> void:
	var occ := occupancy(s)
	var faltan: Array = Data.ints(chapter.units.duplicate(true)).filter(func(d): return d.get("hielo", false))
	var sueltos := []
	for u in statues(s):
		var suyo: Array = faltan.filter(func(d): return d.cls == u.cls and d.x == u.x and d.y == u.y)
		if suyo.is_empty(): sueltos.append(u)
		else: faltan.erase(suyo[0])
	for u in sueltos:
		var libres: Array = faltan.filter(func(d): return d.cls == u.cls and not occ.has(key(d.x, d.y)))
		if libres.is_empty(): continue
		var d: Dictionary = libres.reduce(func(a, b): return a if absi(a.x - u.x) + absi(a.y - u.y) <= absi(b.x - u.x) + absi(b.y - u.y) else b)
		faltan.erase(d)
		occ.erase(key(u.x, u.y))
		u.x = d.x
		u.y = d.y
		occ[key(u.x, u.y)] = u


# Lo que no había: el control de la calefacción, su lugar en la pared y el montacargas que sube solo.
static func _la_helada_de_antes(s: Dictionary, chapter: Dictionary) -> void:
	s.lift = Data.ints(chapter.lift.duplicate(true))
	s.zonas = Data.ints(chapter.zones.duplicate(true))
	s["heater"] = Data.ints(chapter.heater.duplicate(true))
	s.heater["on"] = 0
	for y in int(s.h):
		for x in int(s.w):
			if s.tiles[y][x] in ["ü", " "]: s.tiles[y][x] = chapter.rows[y][x]


# Lo que la helada suma al legado: los que esperaron arriba, quién despertó a cada uno y qué le
# contó (relevos), y cuántos bichos quedaron congelados por el camino (heladas, por clase).
static func _legar_helada(s: Dictionary, out: Dictionary) -> void:
	for u in s.arriba: out.tripulacion[str(u.id)] = _ficha(u)
	out["relevos"] = s.contado.duplicate(true)
	out["heladas"] = {}
	for u in statues(s): out.heladas[u.cls] = int(out.heladas.get(u.cls, 0)) + 1
	out["bandos"] = _bandos_de(s, out)


# De qué lado queda cada uno al terminar, por su lealtad (ver sides).
static func _bandos_de(s: Dictionary, out: Dictionary) -> Dictionary:
	var bandos := {"capitan": [], "contra": [], "dudan": []}
	if _capitan_vivo(s):
		for id in out.tripulacion:
			var n = loyalty_by(str(id), out.lealtad)
			if n == null or str(id) == "ibarra": continue
			(bandos.capitan if n >= 1 else (bandos.contra if n <= -1 else bandos.dudan)).append(str(id))
	return bandos


# ---------- la nave: la sacudida ----------
#
# El capítulo 8 (kind: "sacudida"; el mapa está en src/data/sacudida.map.js, y la geometría en
# cruz.gd). El enjambre se prendió de la nave en racimos, uno en cada punta, y la hace girar: cada
# dos turnos, al terminar el de la tripulación, se recuesta un cuarto de vuelta. La pared pasa a ser
# el piso y todo lo que no esté agarrado se cae.
#   s.giro      cuántos cuartos lleva girados (0 a 3)
#   s.proximo   al final de qué turno gira otra vez, y s.lado, hacia dónde: 1, todo cae a la
#               izquierda; -1, a la derecha
#   s.piloto    quién está en el timón ("" si no hay nadie). Elige el lado (act_steer). Queda atado:
#               no se mueve, no pelea, no contesta un golpe y su defensa vale la mitad. Quien sabe (s.timon.sabe) puede además
#               aguantar la nave un turno más (act_hold), s.timon.quedan veces
#   s.agarres   las agarraderas: { r, f, a, k, rota?, nueva?, mordida }. Sostienen a quien esté en su casilla
#   s.manivelas { r, f, a, k }: también sostienen. Desde ahí, o desde al lado, se abre la compuerta
#   s.compuertas  por sala ("0" a "3"), quién la tiene abierta ({ por, fija }). Se cierra si esa persona
#               se aleja, salvo fija (con poca gente)
#   s.racimos   { r, pide, lleva, vivo, cls, van }: cae cuando por su compuerta, que tiene que haber
#               quedado abajo, salió tanto peso (pide)
#   s.aguanta   cuántos giros más soporta el casco
#   s.final     0 o, cuando ya no quedan racimos, al final de qué turno la nave se para de punta
#
# Por el pasillo de ahora (Cruz.pasillo) se camina de una sala a la otra, y en el próximo giro es un
# pozo: lo que esté ahí cae hasta la última sala, y si su compuerta está abierta sale al espacio. Así
# se sueltan los racimos: con lo que se les tira encima.
#
# El orden: termina el turno de la tripulación y gira la nave (si le toca); juega el enjambre, y los
# racimos que quedan mandan a los suyos.

const PESA := {"roedor": 1, "cortador": 2, "perforador": 4}
const XP_POZO := 10                               # por cada bicho que sale por la compuerta: a quien la tiene abierta
const XP_TIMON := 6                               # y a quien está en el timón, si cayeron en el giro
const XP_MANIOBRA := 6                            # por abrir una compuerta, soldar o empujar

static func _crear_sacudida(s: Dictionary, chapter: Dictionary) -> void:
	s["kind"] = "sacudida"
	s["alturas"] = true
	s["parte"] = "sacudida"
	s["decisiones"] = {}
	s["born"] = 0
	s["giro"] = 0
	s["proximo"] = int(chapter.roll.every)
	s["cada"] = int(chapter.roll.every)
	s["lado"] = int(chapter.roll.sola)
	s["sola"] = int(chapter.roll.sola)
	s["aguanta"] = int(chapter.roll.aguanta)
	s["giros"] = 0
	s["final"] = 0
	s["nivel"] = int(chapter.nivel)
	s["caida"] = Data.ints(chapter.fall.duplicate(true))
	s["pesos"] = Data.ints(chapter.weights.duplicate(true))
	s["soldaduras"] = int(chapter.welds)
	s["muerde"] = int(chapter.gnaw)
	s["respuestas"] = Data.ints(chapter.answers.duplicate(true)) if chapter.has("answers") else {}
	if not s.has("legado"): _hacer_veteranos(s, chapter.get("veterans", {}))
	_sacar_presos(s)
	s["salas"] = []
	s["agarres"] = []
	s["manivelas"] = []
	s["muebles"] = []
	for r in range(chapter.rooms.size()):
		var sala: Dictionary = chapter.rooms[r]
		s.salas.append({"id": str(sala.id), "name": str(sala.name)})
		for p in sala.agarres: s.agarres.append({"r": r, "f": int(p[0]), "a": int(p[1]), "k": int(p[2]), "mordida": 0})
		for p in sala.manivelas: s.manivelas.append({"r": r, "f": int(p[0]), "a": int(p[1]), "k": int(p[2])})
		for p in sala.muebles: s.muebles.append({"r": r, "f": int(p[0]), "a": int(p[1]), "k": int(p[2]), "que": str(p[3]), "n": int(p[4])})
	s["timon"] = {"r": Cruz.CENTRO, "f": int(chapter.helm[0]), "a": int(chapter.helm[1]), "k": int(chapter.helm[2]), "sabe": str(chapter.roll.sabe), "quedan": int(chapter.roll.sostiene)}
	s["piloto"] = ""
	s["compuertas"] = {}
	s["racimos"] = []
	var nuestros: int = s.units.filter(func(u): return u.team == "player").size()
	if nuestros == 1: s.flags["solo"] = true
	if nuestros <= int(chapter.few.crew): s.flags["pocos"] = true
	s["spawn"] = Data.ints(chapter.spawn.duplicate(true))
	var quedan := [0, 1, 2, 3]
	var parte := 1.0
	for p in chapter.pocos:
		if nuestros > int(p.crew): continue
		quedan = Data.ints(p.racimos.duplicate())
		s.spawn.max = int(p.max)
		s.spawn.turno = int(p.turno)
		parte = float(p.peso)
		if p.get("fija", false): s.flags["fijas"] = true
		var sobran: Array = s.units.filter(func(u): return u.team == "enemy").slice(int(p.empiezan))
		s.units = s.units.filter(func(u): return not sobran.has(u))
		break
	for c in chapter.clusters:
		if quedan.has(int(c.r)): s.racimos.append({"r": int(c.r), "pide": ceili(int(c.pide) * parte), "lleva": 0, "vivo": true, "cls": c.cls.duplicate(), "van": 0})
	# lo que quedó congelado en la cubierta de carga (ver «la helada»), de lo más chico a lo más grande
	var suben := []
	for cls in ["roedor", "mosquito", "cortador", "perforador"]:
		for i in range(int(s.get("legado", {}).get("heladas", {}).get(cls, 0))): suben.append(cls)
	s["descongelan"] = suben.slice(0, int(chapter.thawed.tope))
	_armar_cruz(s)
	_suplir(s, [])
	var ibarra = unit_by_id(s, str(s.timon.sabe))
	if ibarra != null: s.piloto = str(ibarra.id)
	for u in s.units:
		if u.team == "enemy": level_up(u, s.nivel)
		u.dir = [0, 1]
	_revisar_contra(s)


# --- el tablero que gira ---

# Arma las casillas según cómo está girada la nave. Hay que volver a llamarla cada vez que cambia algo
# de lo que está atornillado o una compuerta.
static func _armar_cruz(s: Dictionary) -> void:
	s.tiles = _casillas_con(s, int(s.giro))


static func _casillas_con(s: Dictionary, g: int) -> Array:
	var t := _vacias(g).duplicate(true)
	for m in s.muebles:
		for i in range(int(m.n)): _marcar(t, g, m.r, m.f, int(m.a) + i, m.k, "ĕ", "ĕ")
	for h in s.agarres:
		if not h.has("rota"): _marcar(t, g, h.r, h.f, h.a, h.k, "ē", "ŏ")
	for h in s.manivelas: _marcar(t, g, h.r, h.f, h.a, h.k, "ī", "ŏ")
	_marcar(t, g, s.timon.r, s.timon.f, s.timon.a, s.timon.k, "ō", "ŏ")
	# la compuerta de abajo, si está abierta
	if hatch_open(s, Cruz.sala_en(0, g)):
		for k in Cruz.pozo(g):
			for a in range(Cruz.N):
				var p := Cruz.casilla(0, 0, a, k)
				t[p.y][p.x] = "ū"
	return t


static func _marcar(t: Array, g: int, r: int, f: int, a: int, k: int, piso: String, pared: String) -> void:
	var p := Cruz.cara(f, g)
	var c := Cruz.casilla(Cruz.ahora(r, g), p, a, k)
	t[c.y][c.x] = piso if p == 0 else pared


# Las cinco salas vacías, con la nave girada g: se arman una vez para cada posición.
static var _cruces := {}

static func _vacias(g: int) -> Array:
	if _cruces.has(g % 2): return _cruces[g % 2]
	var t := []
	for y in range(Cruz.ALTO):
		var fila := []
		fila.resize(Cruz.ANCHO)
		fila.fill(" ")
		t.append(fila)
	var pozo := Cruz.pozo(g)
	for q in range(5):
		for p in range(4):
			for k in range(Cruz.D):
				var ch := "ā" if p == 0 else "ŏ"
				if k in pozo:
					if p == 0: ch = "ă" if q == 0 else ("ū" if q in [2, 4] else "ā")
					elif p == 2 and q in [0, 4]: ch = "ū"
				if k in Cruz.pasillo(g) and ((p == 1 and q in [3, 4]) or (p == 3 and q in [1, 4])): ch = "ū"
				for a in range(Cruz.N):
					var c := Cruz.casilla(q, p, a, k)
					t[c.y][c.x] = ch
	for k in range(Cruz.D):
		for x in [7, 15]: t[int(Cruz.FRANJA[4]) + Cruz.D - 1 - k][x] = "ā" if k in Cruz.pasillo(g) else "ĭ"
	_cruces[g % 2] = t
	return t


# Dónde está u en la nave: [sala, cara, carril, fondo]. Vacío, en una puerta.
static func spot_of(s: Dictionary, x: int, y: int) -> Array:
	var l := Cruz.lugar(x, y)
	if l.is_empty() or l[0] > 4: return []
	return [Cruz.sala_en(l[0], s.giro), Cruz.cara_de(l[1], s.giro), l[2], l[3]]


# En qué sala está esa casilla ({ id, name }), o null (una puerta, o nada).
static func room_at(s: Dictionary, x: int, y: int) -> Variant:
	var d := spot_of(s, x, y)
	return null if d.is_empty() else s.salas[d[0]]


# Y la casilla donde queda ahora algo de la nave.
static func tile_of(s: Dictionary, h: Dictionary) -> Array:
	var c := Cruz.casilla(Cruz.ahora(h.r, s.giro), Cruz.cara(h.f, s.giro), h.a, h.k)
	return [c.x, c.y]


static func _en_ese_lugar(lista: Array, d: Array) -> Variant:
	for h in lista:
		if h.r == d[0] and h.f == d[1] and h.a == d[2] and h.k == d[3]: return h
	return null


# La agarradera entera que hay en (x, y), o null. Y la manivela.
static func grip_at(s: Dictionary, x: int, y: int) -> Variant:
	var d := spot_of(s, x, y)
	if d.is_empty(): return null
	var h = _en_ese_lugar(s.agarres, d)
	return null if h == null or h.has("rota") else h


static func crank_at(s: Dictionary, x: int, y: int) -> Variant:
	var d := spot_of(s, x, y)
	return null if d.is_empty() else _en_ese_lugar(s.manivelas, d)


static func on_wall(u: Dictionary) -> bool:
	return Cruz.en_pared(u.y)


# ¿Lo sostiene algo, parado en (x, y)? Una agarradera, una manivela, el timón o su escudo plantado.
static func holds(s: Dictionary, u: Dictionary, x = null, y = null) -> bool:
	if u.team != "player": return false
	if str(u.id) == s.piloto: return true
	if x == null: x = u.x
	if y == null: y = u.y
	if u.get("plantado", false) and x == u.x and y == u.y: return true
	return grip_at(s, x, y) != null or crank_at(s, x, y) != null


static func flies(u: Dictionary) -> bool:
	return u.cls == "mosquito"


# --- alcances y movimiento ---

static func _atado(s: Dictionary, u: Dictionary) -> bool:
	return s.has("giro") and str(u.id) == s.piloto


# Las armas, con la nave girando: la distancia se cuenta en cubos, también hacia arriba, y entre los dos
# tiene que haber aire. El gancho y la lanza van derecho.
static func _alcanza_girando(s: Dictionary, w: Dictionary, ax: int, ay: int, tx: int, ty: int) -> bool:
	var d := Cruz.lejos(ax, ay, tx, ty)
	if d < int(w.min) or d > int(w.max): return false
	if w.get("recta", false): return not Cruz.en_pared(ay) and not Cruz.en_pared(ty) and Cruz.nivel_de(ax, ay) == Cruz.nivel_de(tx, ty) and _en_linea(s, ax, ay, tx, ty)
	var a := Cruz.cubo(ax, ay)
	var b := Cruz.cubo(tx, ty)
	if d == 1: return true
	if w.get("pierce", false):
		var v := b - a
		if int(v.x != 0) + int(v.y != 0) + int(v.z != 0) > 1: return false
	return Cruz.se_ven(a, b, s.giro)


# Hasta dónde llega quien no camina: el que está en el timón o cuelga de una pared, a ningún lado; el que
# vuela, a cualquier cara (piso, pared o techo) a la que llegue por el aire.
static func _sin_caminar(s: Dictionary, u: Dictionary, occ: Dictionary, max_cost: int) -> Dictionary:
	var start := key(u.x, u.y)
	var out := {start: {"x": u.x, "y": u.y, "cost": 0, "prev": -1}}
	if not flies(u): return out
	var hasta := Cruz.volar(Cruz.cubo(u.x, u.y), s.giro, max_cost)
	for c in hasta:
		for p in Cruz.caras_de(c):
			var k := key(p.x, p.y)
			if out.has(k) or Cruz.lugar(p.x, p.y)[0] > 4: continue
			var ch: String = s.tiles[p.y][p.x]
			if ch == "ū" or ch == "ĕ" or (occ.has(k) and not is_same(occ[k], u)): continue
			out[k] = {"x": p.x, "y": p.y, "cost": hasta[c][0], "prev": start}
	return out


# Por dónde vuela u de una casilla a otra, cubo por cubo: para dibujarlo.
static func fly_path(s: Dictionary, x0: int, y0: int, x1: int, y1: int) -> Array:
	var de := Cruz.cubo(x0, y0)
	var a := Cruz.cubo(x1, y1)
	var hasta := Cruz.volar(de, s.giro, 40)
	if not hasta.has(a): return [de, a]
	var out := [a]
	while out[0] != de: out.push_front(hasta[out[0]][1])
	return out


# --- lo que viene ---

# Cuántos turnos faltan para el próximo giro, contando este: 1, al terminar este turno. 0, ya no gira.
static func roll_in(s: Dictionary) -> int:
	if s.get("kind") != "sacudida" or s.result != null or int(s.final) > 0: return 0
	return maxi(0, int(s.proximo) - int(s.turn) + 1)


# Y para que se pare de punta. 0, si todavía quedan racimos.
static func stand_in(s: Dictionary) -> int:
	return 0 if s.get("kind") != "sacudida" or s.result != null or int(s.final) == 0 else maxi(0, int(s.final) - int(s.turn) + 1)


static func weight_of(s: Dictionary, u: Dictionary) -> int:
	return int(s.pesos.get(u.cls if u.team == "enemy" else ("carga" if u.has("cosa") else "gente"), 0))


static func cluster(s: Dictionary, r: int) -> Variant:
	for c in s.racimos:
		if int(c.r) == r: return c
	return null


static func clusters_left(s: Dictionary) -> Array:
	return s.racimos.filter(func(c): return c.vivo)


# La sala que va a quedar abajo si la nave gira hacia ese lado.
static func next_down(s: Dictionary, lado: int) -> int:
	return Cruz.sala_en(0, int(s.giro) + lado)


# Qué pasaría si la nave girara ahora hacia ese lado (sin él, el que está puesto):
#   caen    por cada uno que se cae: { id, de: [x, y], a: [x, y] o null, lejos (cubos), dmg, hp (lo que le
#           queda), sale (por la compuerta), choca (a quién le cae encima), burbuja }
#   quedan  id -> [x, y]: los que siguen agarrados, o volando, y dónde quedan
#   peso    lo que recibiría el racimo de la sala que queda abajo, y sala, cuál es
static func roll_preview(s: Dictionary, lado = null) -> Dictionary:
	if lado == null: lado = int(s.lado)
	var g := int(s.giro)
	var g2 := posmod(g + int(lado), 4)
	var abajo := Cruz.sala_en(0, g2)
	var casillas := _casillas_con(s, g2)
	var abierta := hatch_open(s, abajo)
	var quedan := {}
	var ocupa := {}                               # clave -> id
	var sueltos := []
	for u in s.units:
		if not on_map(u): continue
		var d := spot_of(s, u.x, u.y)
		if d.is_empty() or not (flies(u) or holds(s, u)):
			sueltos.append(u)
			continue
		var c := Cruz.casilla(Cruz.ahora(d[0], g2), Cruz.cara(d[1], g2), d[2], d[3])
		quedan[u.id] = [c.x, c.y]
		ocupa[key(c.x, c.y)] = u.id
	var caen := []
	for u in sueltos:
		var l := Cruz.lugar(u.x, u.y)
		var por_el_pozo: bool = u.y >= int(Cruz.FRANJA[4]) and u.y < int(Cruz.FRANJA[0]) and l[3] in Cruz.pasillo(g)
		var lejos: int
		if por_el_pozo: lejos = u.x if lado > 0 else 22 - u.x
		else: lejos = l[2] if lado > 0 else Cruz.N - 1 - l[2]
		var q: int = (3 if lado > 0 else 1) if por_el_pozo else l[0]
		caen.append({"id": u.id, "de": [u.x, u.y], "a": null, "lejos": lejos, "pozo": por_el_pozo, "sala": Cruz.sala_en(q, g), "k": l[3], "dmg": 0, "hp": int(u.hp), "sale": por_el_pozo and abierta, "choca": "", "u": u})
	stable_sort(caen, func(a, b): return a.lejos - b.lejos)
	var golpes := {}                              # a quién le cayeron encima: id -> cuánto
	for c in caen:
		if c.sale: continue
		var u: Dictionary = c.u
		var q2 := Cruz.ahora(c.sala, g2)
		var quiere := Cruz.casilla(q2, 0, Cruz.N - 1 if lado > 0 else 0, c.k)
		c.dmg = clampi(c.lejos - int(s.caida.get("gratis", 0)), 0, int(s.caida.tope))
		if ocupa.has(key(quiere.x, quiere.y)):
			c.choca = str(ocupa[key(quiere.x, quiere.y)])
			c.dmg += int(s.caida.golpe)
			golpes[c.choca] = int(golpes.get(c.choca, 0)) + int(s.caida.carga if u.has("cosa") else s.caida.golpe)
		var p = _donde_para(casillas, ocupa, quiere)
		c.a = [quiere.x, quiere.y] if p == null else p
		ocupa[key(c.a[0], c.a[1])] = u.id
	for c in caen:
		var u: Dictionary = c.u
		c.erase("u")
		if golpes.has(c.id): c.dmg += int(golpes[c.id])
		golpes.erase(c.id)
		c["burbuja"] = int(u.get("burbuja", 0)) > 0 and c.dmg > 0 and not c.sale
		if c.burbuja or u.has("cosa"): c.dmg = 0
		c.hp = 0 if c.sale else maxi(0, int(u.hp) - c.dmg)
	var tocados := []                             # los que estaban quietos y les cayó algo encima
	for id in golpes:
		var u = unit_by_id(s, id)
		if u == null or u.has("cosa"): continue
		var cubre: bool = int(u.get("burbuja", 0)) > 0
		tocados.append({"id": id, "dmg": 0 if cubre else int(golpes[id]), "hp": int(u.hp) if cubre else maxi(0, int(u.hp) - int(golpes[id])), "burbuja": cubre})
	var peso := 0
	for c in caen:
		if c.sale: peso += weight_of(s, unit_by_id(s, c.id))
	return {"lado": int(lado), "giro": g2, "caen": caen, "quedan": quedan, "tocados": tocados, "sala": abajo, "peso": peso}


# La casilla libre más cercana a la que quería, sin salir de esa sala.
static func _donde_para(casillas: Array, ocupa: Dictionary, quiere: Vector2i) -> Variant:
	var q: int = Cruz.lugar(quiere.x, quiere.y)[0]
	var cola := [quiere]
	var vistas := {quiere: true}
	var i := 0
	while i < cola.size():
		var c: Vector2i = cola[i]
		i += 1
		var ch: String = casillas[c.y][c.x]
		if Data.WALKABLE.has(ch) and not ocupa.has(key(c.x, c.y)): return [c.x, c.y]
		for j in range(4):
			var v := Vector2i(c.x + DIR_X[j], c.y + DIR_Y[j])
			if vistas.has(v): continue
			var l := Cruz.lugar(v.x, v.y)
			if l.is_empty() or l[0] != q or l[1] != 0: continue
			vistas[v] = true
			cola.append(v)
	return null


# A quiénes de la tripulación se perdería si el turno terminara ahora: [{ u, por }], con por "espacio"
# (sale por la compuerta), "caida" (no aguanta el golpe) o "final" (nadie lo sostiene al pararse la nave).
static func lost_if_ends(s: Dictionary) -> Array:
	var out := []
	if s.get("kind") != "sacudida" or s.phase != "player": return out
	if stand_in(s) == 1:
		for id in final_grip(s).caen: out.append({"u": unit_by_id(s, id), "por": "final"})
	elif roll_in(s) == 1:
		var p := roll_preview(s)
		for c in p.caen + p.tocados:
			var u: Dictionary = unit_by_id(s, c.id)
			if u.team == "player" and int(c.hp) <= 0: out.append({"u": u, "por": "espacio" if c.get("sale", false) else "caida"})
	return out


# --- caerse ---

# Le saca n de vida a u por una caída, o por lo que le cayó encima.
static func _golpe_de_caida(s: Dictionary, u: Dictionary, n: int, ev: Array) -> void:
	if u.has("cosa") or n <= 0 or not u.alive: return
	if int(u.get("burbuja", 0)) > 0:
		u.burbuja = int(u.burbuja) - 1
		ev.append({"t": "bubble_pop", "id": u.id, "left": u.burbuja})
		if u.burbuja <= 0:
			u.erase("burbuja")
			u.erase("rebota")
		return
	u.hp = maxi(0, u.hp - n)
	if u.hp == 0: _kill(s, u, ev, "fall")


# u se suelta de una pared o del techo, o lo arrancan: cae derecho hasta el piso de esa sala, o por el pozo.
static func _caer(s: Dictionary, u: Dictionary, ev: Array) -> void:
	var l := Cruz.lugar(u.x, u.y)
	if l.is_empty() or l[1] == 0: return
	var c := Cruz.cubo(u.x, u.y)
	var n: int = c.y - Cruz.nivel(l[0])
	var piso := Cruz.casilla(l[0], 0, c.x - int(Cruz.COLUMNA[l[0]]), l[3])
	if s.tiles[piso.y][piso.x] == "ū":
		_al_pozo(s, u, ev, piso, n)
		return
	_cae_en(s, u, piso, n, ev)


# Cae al pozo por la casilla (piso): hasta la sala de abajo, o al espacio. mas: lo que ya venía cayendo.
static func _al_pozo(s: Dictionary, u: Dictionary, ev: Array, piso: Vector2i, mas: int = 0) -> void:
	var l := Cruz.lugar(piso.x, piso.y)
	var abajo := Cruz.sala_en(0, s.giro)
	if l[0] == 0 or hatch_open(s, abajo):
		ev.append({"t": "cae", "id": u.id, "de": [u.x, u.y], "por": [piso.x, piso.y], "a": null, "dmg": 0, "hp": 0, "sale": true, "r": abajo})
		_sale(s, u, abajo, ev)
		return
	var fondo := Cruz.casilla(0, 0, l[2], l[3])
	_cae_en(s, u, fondo, mas + (Cruz.PASO if l[0] == 4 else Cruz.PASO * 2), ev, [piso.x, piso.y])


static func _cae_en(s: Dictionary, u: Dictionary, quiere: Vector2i, n: int, ev: Array, por: Array = []) -> void:
	var occ := {}
	for o in s.units:
		if on_map(o) and not is_same(o, u): occ[key(o.x, o.y)] = o.id
	var abajo = unit_by_id(s, occ[key(quiere.x, quiere.y)]) if occ.has(key(quiere.x, quiere.y)) else null
	var p = _donde_para(s.tiles, occ, quiere)
	if p == null: return
	var dmg: int = clampi(n - int(s.caida.get("gratis", 0)), 0, int(s.caida.tope)) + (int(s.caida.golpe) if abajo != null else 0)
	var de := [u.x, u.y]
	u.x = p[0]
	u.y = p[1]
	u.erase("plantado")
	if u.has("sx"):
		u.sx = u.x
		u.sy = u.y
	var cubre: bool = int(u.get("burbuja", 0)) > 0 or u.has("cosa")
	ev.append({"t": "cae", "id": u.id, "de": de, "por": por, "a": p, "dmg": 0 if cubre else dmg, "hp": u.hp if cubre else maxi(0, u.hp - dmg), "sale": false, "choca": "" if abajo == null else str(abajo.id)})
	_golpe_de_caida(s, u, dmg, ev)
	if abajo != null:
		var m: int = int(s.caida.carga if u.has("cosa") else s.caida.golpe)
		if not abajo.has("cosa"): ev.append({"t": "encima", "id": abajo.id, "dmg": 0 if int(abajo.get("burbuja", 0)) > 0 else m, "hp": maxi(0, abajo.hp - m)})
		_golpe_de_caida(s, abajo, m, ev)


# u salió al espacio por la compuerta de la sala r: pesa en su racimo.
static func _sale(s: Dictionary, u: Dictionary, r: int, ev: Array) -> void:
	if u.team == "enemy":
		_contar(s, "afuera", 1)
		var quien = unit_by_id(s, str(s.compuertas.get(str(r), {}).get("por", "")))
		if quien != null and quien.alive: gain_xp(s, quien, XP_POZO, ev)
	var n := weight_of(s, u)
	_kill(s, u, ev, "space")
	_pesar(s, r, n, ev)


static func _pesar(s: Dictionary, r: int, n: int, ev: Array) -> void:
	var c = cluster(s, r)
	if c == null or not c.vivo or n <= 0: return
	c.lleva = mini(int(c.pide), int(c.lleva) + n)
	c.vivo = int(c.lleva) < int(c.pide)
	ev.append({"t": "racimo", "r": r, "n": n, "lleva": c.lleva, "pide": c.pide, "cae": not c.vivo})
	if c.vivo or not clusters_left(s).is_empty(): return
	# se soltó el último: la nave queda libre, y al próximo giro se para de punta
	s.final = int(s.turn) + (2 if int(s.turn) >= int(s.proximo) else maxi(1, int(s.proximo) - int(s.turn)))
	ev.append({"t": "libre", "en": stand_in(s)})


# --- el giro ---

static func _girar(s: Dictionary, ev: Array) -> void:
	var p := roll_preview(s)
	var r: int = p.sala
	s.giros += 1
	s.aguanta = int(s.aguanta) - 1
	s.giro = p.giro
	s.proximo = int(s.turn) + int(s.cada)
	ev.append({"t": "giro", "lado": p.lado, "giro": p.giro, "caen": p.caen, "quedan": p.quedan, "tocados": p.tocados, "r": r})
	for id in p.quedan:
		var u: Dictionary = unit_by_id(s, id)
		u.x = p.quedan[id][0]
		u.y = p.quedan[id][1]
	for c in p.caen:
		if c.a == null: continue
		var u: Dictionary = unit_by_id(s, c.id)
		u.x = c.a[0]
		u.y = c.a[1]
	_revisar_compuertas(s, ev)
	_armar_cruz(s)
	var sale := 0
	var solo_ellos := true
	for c in p.caen:
		var u: Dictionary = unit_by_id(s, c.id)
		if c.sale:
			if u.team == "enemy": sale += 1
			elif u.team == "player": solo_ellos = false
			_sale(s, u, r, ev)
		else: _golpe_de_caida(s, u, int(c.dmg) if not c.burbuja else 1, ev)
	for c in p.tocados: _golpe_de_caida(s, unit_by_id(s, c.id), int(c.dmg) if not c.burbuja else 1, ev)
	if solo_ellos: _contar(s, "de_carga", maxi(0, sale - int(s.cuentas.get("de_carga", 0))))      # el giro en que más salieron
	var piloto = pilot(s)
	if sale > 0 and piloto != null: gain_xp(s, piloto, XP_TIMON * mini(sale, 4), ev)


# --- las compuertas ---

static func hatch_open(s: Dictionary, r: int) -> bool:
	return s.compuertas.has(str(r))


# Las manivelas que alcanza quien esté en (x, y): en la misma casilla, o a un cubo.
static func cranks_near(s: Dictionary, x: int, y: int) -> Array:
	return s.manivelas.filter(func(m):
		var c := tile_of(s, m)
		return Cruz.lejos(x, y, c[0], c[1]) <= 1)


# u abre la compuerta de esa sala. Si es la de abajo, lo que esté parado encima se va en el acto.
static func act_hatch(s: Dictionary, u: Dictionary, r: int) -> Array:
	var ev := []
	s.compuertas[str(r)] = {"por": str(u.id), "fija": s.flags.get("fijas", false)}
	u.acted = true
	ev.append({"t": "compuerta", "r": r, "abre": true, "by": u.id})
	gain_xp(s, u, XP_MANIOBRA, ev)
	_se_abre_abajo(s, ev)
	return ev


static func act_shut(s: Dictionary, u: Dictionary, r: int) -> Array:
	s.compuertas.erase(str(r))
	_armar_cruz(s)
	u.acted = true
	return [{"t": "compuerta", "r": r, "abre": false, "by": u.id}]


static func _se_abre_abajo(s: Dictionary, ev: Array) -> void:
	_armar_cruz(s)
	var encima: Array = s.units.filter(func(o): return on_map(o) and not on_wall(o) and not flies(o) and s.tiles[o.y][o.x] == "ū")
	for o in encima: _al_pozo(s, o, ev, Vector2i(o.x, o.y))


# Quiénes se irían si se abriera ahora la compuerta r: los que están parados encima, si es la de abajo.
static func on_hatch(s: Dictionary, r: int) -> Array:
	if Cruz.ahora(r, s.giro) != 0: return []
	return s.units.filter(func(o): return on_map(o) and not flies(o) and tile_at(s, o.x, o.y) == "ă")


# Se cierran las que quedaron sin nadie al lado de una de sus manivelas.
static func _revisar_compuertas(s: Dictionary, ev: Array) -> void:
	var cerro := false
	for r in s.compuertas.keys():
		var c: Dictionary = s.compuertas[r]
		if c.fija: continue
		var u = unit_by_id(s, c.por)
		if u != null and on_map(u) and cranks_near(s, u.x, u.y).any(func(m): return str(m.r) == r): continue
		s.compuertas.erase(r)
		cerro = true
		ev.append({"t": "compuerta", "r": int(r), "abre": false, "by": ""})
	if cerro: _armar_cruz(s)


# --- el timón ---

static func pilot(s: Dictionary) -> Variant:
	var u = unit_by_id(s, str(s.get("piloto", "")))
	return u if u != null and on_map(u) else null


# ¿Puede u, parada en (x, y), tomar el timón? Si no hay nadie, y le queda a mano.
static func can_take_helm(s: Dictionary, u: Dictionary, x: int, y: int) -> bool:
	if s.get("kind") != "sacudida" or pilot(s) != null or Cruz.en_pared(y): return false
	var t := tile_of(s, s.timon)
	return Cruz.lejos(x, y, t[0], t[1]) <= 1 and (unit_at(s, t[0], t[1]) == null or is_same(unit_at(s, t[0], t[1]), u))


static func act_take_helm(s: Dictionary, u: Dictionary) -> Array:
	var t := tile_of(s, s.timon)
	var de := [u.x, u.y]
	u.x = t[0]
	u.y = t[1]
	u.dir = [0, -1]
	u.erase("plantado")
	s.piloto = str(u.id)
	u.acted = true
	return [{"t": "timon", "id": u.id, "from": de, "x": u.x, "y": u.y, "toma": true}]


# Quien está en el timón lo deja, y cae si la nave no está derecha.
static func act_leave_helm(s: Dictionary, u: Dictionary) -> Array:
	var ev := [{"t": "timon", "id": u.id, "x": u.x, "y": u.y, "toma": false}]
	s.piloto = ""
	s.lado = int(s.sola)
	_caer(s, u, ev)
	_check_result(s, ev)
	return ev


# Elige hacia qué lado gira: no gasta nada, y se puede cambiar las veces que haga falta.
static func act_steer(s: Dictionary, lado: int) -> Array:
	s.lado = lado
	return [{"t": "rumbo", "lado": lado}]


static func can_hold(s: Dictionary, u: Dictionary) -> bool:
	return str(u.id) == s.piloto and str(u.id) == s.timon.sabe and int(s.timon.quedan) > 0 and roll_in(s) == 1


# La aguanta un turno más.
static func act_hold(s: Dictionary, u: Dictionary) -> Array:
	s.timon.quedan = int(s.timon.quedan) - 1
	s.proximo = int(s.proximo) + 1
	u.acted = true
	var ev := [{"t": "aguanta", "id": u.id, "quedan": s.timon.quedan}]
	gain_xp(s, u, XP_MANIOBRA, ev)
	return ev


# --- la escalerilla ---

# De un piso a otro, al borde del pozo, se baja o se sube por la escalerilla que tiene en los costados:
# de a una sala, y gasta la acción. Devuelve { baja: [x, y], sube: [x, y] }, con null lo que no se pueda.
static func climbs_from(s: Dictionary, x: int, y: int) -> Dictionary:
	var out := {"baja": null, "sube": null}
	if Cruz.en_pared(y): return out
	var l := Cruz.lugar(x, y)
	if l.is_empty() or not int(l[0]) in [0, 2, 4]: return out
	var pozo := Cruz.pozo(s.giro)
	if not (int(l[3]) in pozo or int(l[3]) - 1 in pozo or int(l[3]) + 1 in pozo): return out
	if l[0] != 0 and l[3] in pozo: return out
	var occ := {}
	for o in s.units:
		if on_map(o): occ[key(o.x, o.y)] = o.id
	if l[0] != 0: out.baja = _donde_para(s.tiles, occ, Cruz.casilla(0 if l[0] == 4 else 4, 0, l[2], l[3]))
	if l[0] != 2:
		var k: int = l[3]
		if k in pozo: k = int(pozo[0]) - 1 if k <= int(pozo[1]) else int(pozo[2]) + 1
		out.sube = _donde_para(s.tiles, occ, Cruz.casilla(4 if l[0] == 0 else 2, 0, l[2], k))
	return out


static func act_climb(s: Dictionary, u: Dictionary, p: Array) -> Array:
	var de := [u.x, u.y]
	u.x = p[0]
	u.y = p[1]
	u.erase("plantado")
	u.acted = true
	return [{"t": "trepa", "id": u.id, "de": de, "a": p}]


# --- lo que se puede hacer ---

# Lo propio de este capítulo en commands_at:
#   timon      puede tomar el timón           piloto    es quien lo tiene: rumbo, aguantar y dejarlo
#   compuerta  { r, abre } de la manivela que tiene a mano, o null
#   empujar    a quiénes puede empujar: [{ u, x, y, pozo }]
#   soldar     dónde puede poner una agarradera (clave -> true), y reparar, cuáles arreglar
#   plantar    puede plantar el escudo        soltarse  cuelga de una pared: a cuántos cubos del piso
#   escala     { baja, sube }: adónde va por la escalerilla del pozo (ver climbs_from)
static func _comandos_de_la_sacudida(s: Dictionary, u: Dictionary, x: int, y: int, c: Dictionary, libre: bool) -> void:
	c["timon"] = false
	c["piloto"] = false
	c["compuerta"] = null
	c["empujar"] = []
	c["soldar"] = {}
	c["reparar"] = []
	c["plantar"] = false
	c["soltarse"] = 0
	c["escala"] = {"baja": null, "sube": null}
	if u.team != "player" or u.has("cosa"): return
	if str(u.id) == s.piloto:
		for k in c:                                # atado: todo lo demás le queda vacío
			if k == "escala": continue
			c[k] = [] if c[k] is Array else ({} if c[k] is Dictionary else (0 if c[k] is int else (false if c[k] is bool else null)))
		c.piloto = true
		return
	if Cruz.en_pared(y): c.soltarse = maxi(1, Cruz.alto(x, y))
	if not libre: return
	# a quien cuelga cerca también le llega
	var cura: bool = class_of(u).get("heal", 0) > 0
	var dosis: bool = int(u.get("adre", 0)) > 0 and s.flags.get("adrenalina", false)
	if cura or dosis:
		for o in s.units:
			if not on_map(o) or is_same(o, u) or o.has("cosa") or not friendly(o, u) or o.hp >= o.maxhp or c.heal.has(o) or c.adre.has(o): continue
			if Cruz.lejos(x, y, o.x, o.y) > 1: continue
			if cura: c.heal.append(o)
			if dosis: c.adre.append(o)
	for m in cranks_near(s, x, y):
		if c.compuerta == null: c.compuerta = {"r": m.r, "abre": not hatch_open(s, m.r)}
	if Cruz.en_pared(y): return
	c.timon = can_take_helm(s, u, x, y)
	c.escala = climbs_from(s, x, y)
	for j in range(4):
		var o = unit_at(s, x + DIR_X[j], y + DIR_Y[j])
		if o == null or is_same(o, u): continue
		var v = shove_to(s, u, o, DIR_X[j], DIR_Y[j])
		if v != null: c.empujar.append(v)
	if class_of(u).get("seals", false):
		for h in s.agarres:
			if not h.has("rota") or Cruz.cara(h.f, s.giro) != 0: continue
			var p := tile_of(s, h)
			if absi(p[0] - x) + absi(p[1] - y) <= 1: c.reparar.append(h)
		if int(s.soldaduras) > 0:
			for j in range(4):
				var tx: int = x + DIR_X[j]
				var ty: int = y + DIR_Y[j]
				if tile_at(s, tx, ty) == "ā" and not spot_of(s, tx, ty).is_empty() and not int(Cruz.lugar(tx, ty)[3]) in Cruz.pasillo(s.giro) and _en_ese_lugar(s.agarres, spot_of(s, tx, ty)) == null: c.soldar[key(tx, ty)] = true
	if class_of(u).get("escudo", false) and not u.get("plantado", false) and not holds(s, u, x, y): c.plantar = true


# Adónde iría a parar o si u, que está al lado, lo empuja hacia (dx, dy): { u, x, y, pozo }, o null si
# no se mueve. A un perforador solo lo mueve quien pelea cuerpo a cuerpo con todo el peso (Dante).
static func shove_to(s: Dictionary, u: Dictionary, o: Dictionary, dx: int, dy: int) -> Variant:
	if Cruz.en_pared(o.y) or o.has("coraza") or flies(o) or str(o.id) == s.piloto: return null
	if o.cls == "perforador" and u.cls != "infante": return null
	if o.team == "player": return null
	var x: int = o.x + dx
	var y: int = o.y + dy
	if tile_at(s, x, y) == "ū": return {"u": o, "x": x, "y": y, "pozo": true}
	if not walkable(s, x, y) or unit_at(s, x, y) != null: return null
	return {"u": o, "x": x, "y": y, "pozo": false}


static func act_shove(s: Dictionary, u: Dictionary, o: Dictionary) -> Array:
	var v = shove_to(s, u, o, o.x - u.x, o.y - u.y)
	if v == null: return []
	face(u, o.x, o.y)
	u.acted = true
	var ev := []
	if v.pozo:
		_al_pozo(s, o, ev, Vector2i(v.x, v.y))
	else:
		var de := [o.x, o.y]
		o.x = v.x
		o.y = v.y
		ev.append({"t": "shove", "id": o.id, "x": o.x, "y": o.y, "from": de})
	gain_xp(s, u, XP_MANIOBRA, ev)
	_check_result(s, ev)
	return ev


# u suelda una agarradera nueva en (x, y), o arregla la que hay rota.
static func act_weld(s: Dictionary, u: Dictionary, x: int, y: int) -> Array:
	var d := spot_of(s, x, y)
	var h = _en_ese_lugar(s.agarres, d)
	var nueva := h == null
	if nueva:
		h = {"r": d[0], "f": d[1], "a": d[2], "k": d[3], "mordida": 0, "nueva": true}
		s.agarres.append(h)
		s.soldaduras = int(s.soldaduras) - 1
	h.erase("rota")
	h.mordida = 0
	_armar_cruz(s)
	face(u, x, y)
	u.acted = true
	var ev := [{"t": "suelda", "id": u.id, "x": x, "y": y, "nueva": nueva}]
	gain_xp(s, u, XP_OBJETIVO, ev)
	return ev


static func act_plant(_s: Dictionary, u: Dictionary) -> Array:
	u["plantado"] = true
	u.acted = true
	return [{"t": "planta", "id": u.id}]


# u se suelta de la pared: cae, y después sigue con su turno.
static func act_let_go(s: Dictionary, u: Dictionary) -> Array:
	var ev := []
	_caer(s, u, ev)
	_check_result(s, ev)
	return ev


# El golpe de un perforador arranca de donde esté agarrado a quien lo recibe.
static func _arrancar(s: Dictionary, a: Dictionary, d: Dictionary, ev: Array) -> void:
	if a.cls != "perforador" or not d.alive or d.team != "player" or not holds(s, d) or str(d.id) == s.piloto: return
	d.erase("plantado")
	if on_wall(d): _caer(s, d, ev)
	elif not on_wall(a): _empujar(s, a, d, ev)


# --- el enjambre ---

# Los roedores que están sobre una agarradera la muerden.
static func _roen(s: Dictionary, ev: Array) -> void:
	var rompio := false
	for u in s.units:
		if u.cls != "roedor" or not on_map(u): continue
		var h = grip_at(s, u.x, u.y)
		if h == null: continue
		h.mordida = int(h.mordida) + 1
		var rota: bool = int(h.mordida) >= int(s.muerde)
		if rota:
			h["rota"] = true
			rompio = true
		ev.append({"t": "roe", "id": u.id, "x": u.x, "y": u.y, "rota": rota})
	if rompio: _armar_cruz(s)


# Los racimos que siguen prendidos mandan a los suyos por las costuras de su compuerta: tantos por turno
# entre todos (spawn.turno), repartidos. Cuando quedan menos racimos, a cada uno le toca más seguido.
static func _entran_de_los_racimos(s: Dictionary, ev: Array) -> void:
	if int(s.turn) < int(s.spawn.desde): return
	var vivos := clusters_left(s)
	for i in range(0 if vivos.is_empty() else int(s.spawn.turno)):
		if _enjambre_en_pie(s) >= int(s.spawn.max): return
		vivos.sort_custom(func(a, b): return a.van < b.van if a.van != b.van else a.r < b.r)
		var c: Dictionary = vivos[0]
		var p = _donde_entra(s, int(c.r), int(c.van))
		if p == null: continue
		var cls := str(c.cls[int(c.van) % c.cls.size()])
		if int(c.r) == 0 and not s.descongelan.is_empty(): cls = str(s.descongelan.pop_front())
		if cls == "mosquito" and s.units.filter(func(u): return u.cls == "mosquito" and on_map(u)).size() >= int(s.spawn.get("vuelan", 99)): cls = "cortador"
		c.van = int(c.van) + 1
		_nace_en(s, cls, p, ev, {"racimo": c.r})


static func _donde_entra(s: Dictionary, r: int, n: int) -> Variant:
	var q := Cruz.ahora(r, s.giro)
	var occ := occupancy(s)
	var fondos: Array = Cruz.pasillo(s.giro) if q in [1, 3] else [5, 1, 10, 6, 0, 11]
	var carriles: Array = [6, 5] if q == 1 else ([0, 1] if q == 3 else [3, 1, 5, 2, 4, 0, 6])
	for a in carriles:
		for i in range(fondos.size()):
			var p := Cruz.casilla(q, 0, a, fondos[(i + n) % fondos.size()])
			if walkable(s, p.x, p.y) and not occ.has(key(p.x, p.y)): return [p.x, p.y]
	return null


# --- el final ---

# Cuando la nave se para de punta, todo cae hacia atrás. Quién queda: sostienen (id -> true), los que están
# agarrados; por (a quién -> quién lo sostiene), los que tienen al lado a alguien con una mano libre (uno
# cada uno), y caen, los demás.
static func final_grip(s: Dictionary) -> Dictionary:
	var out := {"sostienen": {}, "por": {}, "caen": []}
	var sueltos := []
	for u in s.units:
		if u.team != "player" or not on_map(u): continue
		if holds(s, u): out.sostienen[str(u.id)] = true
		else: sueltos.append(u)
	# a cada uno le toca una mano: se reparten para que no quede nadie afuera si se puede
	var de_quien := {}                            # quien sostiene -> a quién
	for u in sueltos:
		if _buscar_mano(s, u, out.sostienen, de_quien, {}): continue
		out.caen.append(str(u.id))
	for h in de_quien: out.por[de_quien[h]] = h
	return out


static func _buscar_mano(s: Dictionary, u: Dictionary, manos: Dictionary, de_quien: Dictionary, vistos: Dictionary) -> bool:
	for id in manos:
		if vistos.has(id) or not _a_mano(s, u, unit_by_id(s, id)): continue
		vistos[id] = true
		if not de_quien.has(id) or _buscar_mano(s, unit_by_id(s, de_quien[id]), manos, de_quien, vistos):
			de_quien[id] = str(u.id)
			return true
	return false


static func _a_mano(s: Dictionary, a: Dictionary, b: Dictionary) -> bool:
	var ca := Cruz.cubo(a.x, a.y)
	var cb := Cruz.cubo(b.x, b.y)
	return Cruz.lejos(a.x, a.y, b.x, b.y) <= 1 and (Cruz.hay_aire(ca, s.giro) and Cruz.hay_aire(cb, s.giro))


static func _se_para(s: Dictionary, ev: Array) -> void:
	var p := final_grip(s)
	ev.append({"t": "de_punta", "sostienen": p.sostienen.keys(), "por": p.por, "caen": p.caen})
	s["manos"] = p.por.duplicate()
	for u in s.units.duplicate():
		if on_map(u) and u.team != "player": u.alive = false
	for id in p.caen: _kill(s, unit_by_id(s, id), ev, "space")
	if s.result != null: return
	# quién sostuvo a quién
	var cap = unit_by_id(s, CAPITAN)
	for v in p.por:
		var h: String = p.por[v]
		if h == CAPITAN: _sumar_lealtad(s, {v: 2}, "El capitán lo sostuvo cuando la nave se paró de punta", ev)
		elif v == CAPITAN and cap != null and cap.alive: _sumar_lealtad(s, {h: 1}, "Sostuvo al capitán cuando la nave se paró de punta", ev)
	s.result = "victory"
	s.reason = "planeta"
	ev.append({"t": "result", "result": s.result, "reason": s.reason})


# --- el turno ---

static func _fin_de_fase_sacudida(s: Dictionary, ev: Array) -> Array:
	if s.phase != "enemy":
		if stand_in(s) == 1:
			_se_para(s, ev)
			return ev
		if roll_in(s) == 1: _girar(s, ev)
		_check_result(s, ev)
		if s.result != null: return ev
		start_phase(s, "enemy")
		ev.append({"t": "phase", "team": "enemy"})
		return ev
	_roen(s, ev)
	if int(s.final) == 0: _entran_de_los_racimos(s, ev)
	_check_result(s, ev)
	if s.result != null: return ev
	s.turn += 1
	ev.append({"t": "turn", "n": s.turn})
	_revisar_compuertas(s, ev)
	var arranque := []
	start_phase(s, "player", arranque)
	ev.append({"t": "phase", "team": "player"})
	ev.append_array(arranque)
	return ev


static func _check_sacudida(s: Dictionary, ev: Array) -> void:
	if not s.units.any(func(u): return u.team == "player" and u.alive):
		s.result = "defeat"
		s.reason = "todos"
	elif int(s.final) == 0 and int(s.aguanta) <= 0:
		s.result = "defeat"
		s.reason = "partida"
	else:
		_revisar_contra(s)
		if str(s.piloto) != "" and pilot(s) == null:      # quien estaba en el timón cayó
			s.piloto = ""
			s.lado = int(s.sola)
			ev.append({"t": "sin_piloto"})
		_revisar_compuertas(s, ev)
		_suplir(s, ev)
		return
	ev.append({"t": "result", "result": s.result, "reason": s.reason})


# Lo que suma al legado: los bandos, como al final de cada capítulo, y qué prometió el capitán de la
# bodega (dichos). De la nave no se perdió ninguna sala.
static func _legar_sacudida(s: Dictionary, out: Dictionary) -> void:
	if s.decisiones.has("bodega"):
		if not out.has("dichos"): out["dichos"] = {}
		out.dichos["bodega"] = s.decisiones.bodega
	if s.has("manos"): out["manos"] = s.manos.duplicate()
	out.erase("heladas")                          # salieron todos con el racimo de la cubierta
	_devolver_presos(out)
	out["bandos"] = _bandos_de(s, out)


# ---------- la nave: lo que comparten los últimos capítulos ----------

# Los que estaban encerrados salen con los demás: hacen falta manos.
static func _sacar_presos(s: Dictionary) -> void:
	for p in s.get("legado", {}).get("presos", []):
		for u in s.units:
			if u.id != str(p.id): continue
			_heredar(u, p.get("datos", {}))
			u["preso"] = true


# Y al terminar vuelven a su encierro, como los deja este capítulo.
static func _devolver_presos(out: Dictionary) -> void:
	if not out.has("presos"): return
	var siguen := []
	for p in out.presos:
		if not out.tripulacion.has(p.id): continue              # murió en el capítulo
		p["datos"] = out.tripulacion[p.id]
		out.tripulacion.erase(p.id)
		siguen.append(p)
	if siguen.is_empty(): out.erase("presos")
	else: out["presos"] = siguen


# Quién le pide explicaciones al capitán (s.contra): Ibarra o, si no está, el que le siga.
const PREGUNTAN := ["ibarra", "duarte", "greta", "maidana", "robles", "noemi", "dante", "clara", "nico", "amparo", "lucio", "vera"]

static func _revisar_contra(s: Dictionary) -> void:
	s["contra"] = ""
	for id in PREGUNTAN:
		var u = unit_by_id(s, id)
		if u != null and u.alive:
			s.contra = id
			return


static func module_by_id(s: Dictionary, id: String) -> Variant:
	for m in s.get("modulos", []): if m.id == id: return m
	return null


# ¿(x, y) está adentro de la sala m? El umbral no: queda del lado del pasillo.
static func inside(m: Dictionary, x: int, y: int) -> bool:
	return _in_rect(m, x, y)


# La sala que tiene a (x, y): adentro o en su umbral; null si ninguna.
static func module_at(s: Dictionary, x: int, y: int) -> Variant:
	for m in s.get("modulos", []):
		if inside(m, x, y) or m.puerta.any(func(p): return p[0] == x and p[1] == y): return m
	return null


static func _nace_en(s: Dictionary, cls: String, p: Array, ev: Array, mas: Dictionary) -> void:
	_nace(s, cls, p, ev, mas)
	var u: Dictionary = s.units[-1]
	u.ai = "hunt"
	u.dir = [1, 0]
	level_up(u, s.nivel)


# ---------- la nave: el motín ----------
#
# El capítulo 9 (kind "motin"). En la mesa le piden al capitán que abra la bóveda, y él dice la verdad
# o se la calla (s.decisiones.respuesta: "verdad" o "calla"). Según lo que conteste, cada uno se pone de
# un lado (s.reparto: id -> { lado, por }; lado es "mision" o "planeta"):
#
#   si se calla       decide la lealtad: le creen o no le creen
#   si dice la verdad deciden los valores de cada uno, y la lealtad no cuenta (ver _por_valores)
#
# Los bandos no cambian más: durante la pelea no se convence a nadie. El jugador elige a cuál
# seguir (s.mio) y el otro pasa a ser el equipo "rival", que juega solo (ver plan_mutiny, en ai.gd).
#
#   s.manda     quién defiende la misión: el capitán o, si murió, su reemplazo. "" si no queda ninguno
#   s.contra    quién pide que se abra: Ibarra o, si murió, quien menos confíe en el capitán
#   s.modo      "timon"   los del planeta tienen que llevar a s.contra hasta el timón
#               "boveda"  tienen que abrir la bóveda, con la tarjeta del capitán
#               "hablar"  a Ibarra no lo siguió nadie: está solo contra la puerta, y hay que llegar a él
#                         (si tampoco hay nadie con el que manda, se pelea: ver s.duelo)
#               "abrir"   no hay nadie en contra: el que manda va a la bóveda
#   s.duelo     no queda nadie más a bordo: uno contra el otro. Ni el timón ni la bóveda sirven mientras los
#               dos estén en pie: termina cuando uno cae, y entre ellos se pega igual para los dos lados
#   s.llaves    lo que abre la bóveda, que es la tarjeta: { id, name, por, x, y }; por "" es que está en el piso
#   s.enjambre  { cuantos, nivel, clases, entradas, i }: siempre hay la misma cantidad, y ataca al que
#               tenga más cerca, sea de quien sea
#
# Nadie muere de una vez: el que llega a cero queda en el piso (caido; no está vivo para las reglas,
# pero no murió). Es un bulto más de s.cajas (tipo "herido", quien): se lo carga en brazos y se lo
# deja adentro de una sala, donde el enjambre no entra. Si al terminar el turno del enjambre tiene un
# bicho al lado, aguanta s.aguanta turnos. Si el capitán se calló, además, se lo puede rematar.
# Al terminar el capítulo se levantan todos los que sigan vivos.

static func brothers(a: Dictionary, b: Dictionary) -> bool:
	return (a.id == "nico" and b.id == "dante") or (a.id == "dante" and b.id == "nico")


static func _crear_motin(s: Dictionary, chapter: Dictionary) -> void:
	s["kind"] = "motin"
	s["alturas"] = true
	s["parte"] = "mesa"
	s["decisiones"] = {}
	s["born"] = 0
	s["cruces"] = {}
	s["cajas"] = []
	s["llaves"] = []
	s["modo"] = ""
	s["mio"] = ""
	s["gana"] = ""
	s["reparto"] = {}
	s["cura"] = int(chapter.cura)
	s["aguanta"] = int(chapter.aguanta)
	s["muchos"] = int(chapter.muchos)
	s["timon"] = Data.ints(chapter.timon.duplicate())
	s["boveda"] = Data.ints(chapter.boveda.duplicate(true))
	s["lugares"] = Data.ints(chapter.lugares.duplicate(true))
	s["puestos"] = Data.ints(chapter.puestos.duplicate(true))
	s["frente"] = chapter.frente.duplicate()
	s["desvio"] = Data.ints(chapter.desvio.duplicate(true))
	s["sentencias"] = Data.ints(chapter.sentences.duplicate(true))
	s["adentro"] = Data.ints(chapter.adentro.duplicate(true))
	if not s.has("legado"):
		_hacer_veteranos(s, chapter.get("veterans", {}))
		s["legado"] = Data.ints(chapter.antes.duplicate(true))
	s["contenido"] = [int(chapter.contenido.todos), int(chapter.contenido.contra)]
	_sacar_presos(s)
	_suplir(s, [])
	_poner_las_salas(s, chapter)
	s["doors"] = []
	for d in chapter.doors:
		s.doors.append({"id": str(d.id), "name": str(d.name), "tiles": Data.ints(d.tiles.duplicate(true)), "sector": "cubierta", "open": true, "stuck": false, "muerden": 0})
	s["muerde"] = int(chapter.muerde)
	s["enjambre"] = Data.ints(chapter.swarm.duplicate(true))
	s.enjambre["i"] = 0
	var gente: int = crew(s).size()
	if gente == 1: s.flags["solo"] = true
	for p in chapter.swarm.pocos:
		if gente <= int(p.crew):
			s.enjambre.cuantos = int(p.cuantos)
			break
	var quedan: int = s.enjambre.cuantos
	var estan := []
	for u in s.units:
		if u.team == "enemy":
			if quedan == 0: continue
			quedan -= 1
			level_up(u, int(s.enjambre.nivel))
			u.dir = [1, 0]
		estan.append(u)
	s.units = estan
	_quien_manda(s)


# Las salas que quedaron después del capítulo 8: el comedor es la mesa; las demás, los dos lugares de
# arriba. Donde no quedó ninguna, la puerta está sellada y detrás no hay nada.
static func _poner_las_salas(s: Dictionary, chapter: Dictionary) -> void:
	var l: Dictionary = s.legado
	if not l.has("salas_sueltas"): l["salas_sueltas"] = chapter.antes.salas_sueltas.duplicate()       # un elenco guardado de antes del capítulo 8
	var quedan: Array = (chapter.rooms.keys() + ["comedor"]).filter(func(id): return not l.salas_sueltas.has(id) and not l.get("salas_mordidas", []).has(id))
	s["mesa"] = quedan.has("comedor")
	quedan.erase("comedor")
	s["modulos"] = []
	for i in range(chapter.slots.size()):
		var m: Dictionary = Data.ints(chapter.slots[i].duplicate(true))
		if i < quedan.size():
			m["id"] = str(quedan[i])
			m["name"] = str(chapter.rooms[quedan[i]])
			m["estado"] = "unida"
			s.modulos.append(m)
			continue
		for p in m.puerta: s.tiles[p[1]][p[0]] = "û"
		for y in range(m.y0, m.y1 + 1):
			for x in range(m.x0, m.x1 + 1): s.tiles[y][x] = " "
		for y in range(m.y0 - 1, m.y1 + 1):          # y los mamparos que ya no separan nada de nada
			for x in range(m.x0 - 1, m.x1 + 2):
				if s.tiles[y][x] != " " and not _da_a_un_piso(s, x, y): s.tiles[y][x] = " "
	# lo que se fue con cada sala, menos los bultos que se sacaron a tiempo
	var faltan := {}
	for id in ["taller", "enfermeria"]:
		var tipo: String = {"taller": "repuestos", "enfermeria": "botiquin"}[id]
		if not quedan.has(id): faltan[tipo] = maxi(0, 2 - int(l.get("fardos", {}).get(tipo, 2)))
	for u in crew(s):
		if int(faltan.get("repuestos", 0)) > 0: u["sinRepuestos"] = int(faltan.repuestos)
		if int(faltan.get("botiquin", 0)) > 0: u["sinBotiquin"] = int(faltan.botiquin) * int(chapter.sin_botiquin)


static func _da_a_un_piso(s: Dictionary, x: int, y: int) -> bool:
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			if not tile_at(s, x + dx, y + dy) in [" ", "ù", "û", "B", "V", "ä"]: return true
	return false


# La tripulación que sigue viva, esté en pie o en el piso, de los dos bandos.
static func crew(s: Dictionary) -> Array:
	return s.units.filter(func(u): return u.team != "enemy" and not u.has("cosa") and (u.alive or u.get("caido", false)) and not u.get("ejecutado", false))


# ¿llegaron a la mesa solo esos, y cada uno está en un bando? (lo mira un logro)
static func face_off(s: Dictionary, ids: Array) -> bool:
	if s.get("kind") != "motin" or s.parte != "motin" or not s.get("duelo", false): return false
	var estan: Array = crew(s).map(func(u): return str(u.id))
	return estan.size() == ids.size() and ids.all(func(id): return estan.has(str(id))) and [s.manda, s.contra].all(func(id): return ids.has(id))


# Quién habla por cada lado, antes de que nadie conteste nada.
static func _quien_manda(s: Dictionary) -> void:
	s["manda"] = ""
	for id in [CAPITAN, "lucio"]:
		if s.manda == "" and alive_id(s, id): s.manda = id
	var otros: Array = crew(s).map(func(u): return str(u.id)).filter(func(id): return id != s.manda and id != "lucio")
	s["contra"] = "ibarra" if otros.has("ibarra") else _el_que_menos(s, otros)
	if s.contra == "" and alive_id(s, "lucio") and s.manda != "lucio": s.contra = "lucio"


# De ids, quien menos confía en el capitán; a igual confianza, en el orden de PREGUNTAN.
static func _el_que_menos(s: Dictionary, ids: Array) -> String:
	var lealtad: Dictionary = loyalties(s)
	var mejor := ""
	var m := 99.0
	for id in PREGUNTAN:
		if not ids.has(id): continue
		var n = loyalty_by(id, lealtad)
		if n != null and float(n) < m:
			m = float(n)
			mejor = id
	return mejor


# --- quién va con quién ---

# Cómo quedarían los bandos si el capitán dice la verdad, o si se la calla: id -> { lado, por }.
static func split_if(s: Dictionary, verdad: bool) -> Dictionary:
	var out := {}
	var lealtad: Dictionary = loyalties(s)
	var dudan := []
	for u in crew(s):
		var id := str(u.id)
		if id == s.manda: out[id] = {"lado": "mision", "por": "manda"}
		elif id == "ibarra": out[id] = {"lado": "planeta", "por": "encabeza"}
		elif s.manda == "": out[id] = {"lado": "planeta", "por": "nadie"}
		elif id == "lucio": out[id] = _cuenta_de_lucio(s)
		elif verdad:
			if id == "greta": dudan.append(id)
			else: out[id] = _por_valores(s, u)
		else:
			var n: float = float(loyalty_by(id, lealtad))
			if n >= 1.0: out[id] = {"lado": "mision", "por": "confia"}
			elif n <= -1.0 or s.manda != CAPITAN: out[id] = {"lado": "planeta", "por": "desconfia"}
			else: dudan.append(id)
	if str(out.get("lucio", {}).get("lado", "")) == "planeta" and out.size() > 2 and out.keys().filter(func(id): return out[id].lado == "planeta").size() == 1:
		out.lucio = {"lado": "mision", "por": "causa"}       # a los demás no los va a encabezar él: no es lo suyo dar la cara
	# quien no sabe va con los que sean más; en la duda, con el plan que tiene suelo (si sabe la verdad) o
	# con el capitán (si no)
	var n := {"mision": 0, "planeta": 0}
	for id in out: n[out[id].lado] += 1
	var lado := "mision" if n.mision > n.planeta or (n.mision == n.planeta and not verdad) else "planeta"
	if not verdad and n.planeta == 0: lado = "mision"
	for id in dudan: out[id] = {"lado": lado, "por": "cuenta" if verdad else "duda"}
	return out


# Lo que decide cada uno cuando sabe qué lleva la nave: si daría la vida por eso.
static func _por_valores(s: Dictionary, u: Dictionary) -> Dictionary:
	var l: Dictionary = s.get("legado", {})
	match str(u.id):
		"nico": return {"lado": "mision", "por": "dante_murio"} if murio(s, "dante") else {"lado": "planeta", "por": "dante_vive"}
		"dante": return {"lado": "mision", "por": "nico_murio"} if murio(s, "nico") else {"lado": "planeta", "por": "nico_vive"}
		"maidana": return {"lado": "planeta", "por": "antesala"} if knows_hall(s) else {"lado": "mision", "por": "causa"}
		"robles": return {"lado": "planeta", "por": "dante_murio"} if murio(s, "dante") else {"lado": "mision", "por": "causa"}
		"noemi": return {"lado": "planeta", "por": "muertos"} if dead_crew(s) >= int(s.muchos) else {"lado": "mision", "por": "mundos"}
		"amparo": return {"lado": "planeta", "por": "medica"} if str(u.cls) == "socorrista" else {"lado": "mision", "por": "baliza"}
		"duarte":
			var por := str(l.get("relevos", {}).get("duarte", {}).get("por", ""))
			return {"lado": "mision", "por": "deuda"} if por != "" and murio(s, por) else {"lado": "planeta", "por": "contrato"}
		"clara": return {"lado": "mision", "por": "pruebas"} if read_all(s) else {"lado": "planeta", "por": "carnada"}
		"vera": return {"lado": "mision", "por": "puesto"}
	return {"lado": "mision", "por": "causa"}


# Lucio firmó sabiendo lo que era: está con la misión, salvo que ya no se pueda cumplir. Le mira la
# cara a la cuenta y no a la gente: sin nadie que repare la nave y sin comida, no llega.
static func _cuenta_de_lucio(s: Dictionary) -> Dictionary:
	var sin_manos: bool = not alive_id(s, "greta") and not alive_id(s, "nico")
	return {"lado": "planeta", "por": "cuenta"} if sin_manos and float(s.get("despensa", 0)) <= 0.0 else {"lado": "mision", "por": "causa"}


# ¿quien leyó los registros del capitán (capítulo 5) llegó vivo a la mesa? "" si no, o si no los leyó nadie.
static func reader(s: Dictionary) -> String:
	var l: Dictionary = s.get("legado", {})
	var id := str(l.get("intruso", ""))
	return id if not l.get("pruebas", []).is_empty() and alive_id(s, id) else ""


static func read_all(s: Dictionary) -> bool:
	return reader(s) != "" and s.legado.pruebas.size() >= 4


# ¿se sabe que el capitán pudo frenar la apertura de la antesala (capítulo 4) y la dejó abrirse con gente
# adentro? Hace falta que haya pasado, que alguien lo haya leído, y que esté en la mesa para contarlo.
static func knows_hall(s: Dictionary) -> bool:
	var a: Dictionary = s.get("legado", {}).get("antesala", {})
	return a.get("pudo", false) and not a.get("muertos", []).is_empty() and alive_id(s, str(a.get("leyo", "")))


# Cuántos murieron a bordo, en toda la campaña.
static func dead_crew(s: Dictionary) -> int:
	var n: int = s.get("legado", {}).get("caidos", []).filter(func(c): return not c.get("dormido", false)).size()
	return n + s.units.filter(func(u): return u.team != "enemy" and not u.has("cosa") and not u.alive and not u.get("caido", false)).size()


# Cuántos se le irían al que manda, sin contar a quien los encabeza.
static func leaving(s: Dictionary, verdad: bool) -> int:
	var r := split_if(s, verdad)
	return r.keys().filter(func(id): return r[id].lado == "planeta" and id != s.contra).size()


static func side_of_crew(s: Dictionary, id: String) -> String:
	return str(s.reparto.get(id, {}).get("lado", ""))


static func side_ids(s: Dictionary, lado: String) -> Array:
	return s.reparto.keys().filter(func(id): return s.reparto[id].lado == lado)


# El que manda contestó: cada uno elige, y de ahí sale qué se pelea.
static func _contesta(s: Dictionary, valor: String) -> void:
	var verdad: bool = valor == "verdad"
	s.reparto = split_if(s, verdad)
	var ellos := side_ids(s, "planeta")
	if not alive_id(s, "ibarra"):
		var otro := _el_que_menos(s, ellos.filter(func(id): return id != "lucio"))
		if otro == "" and ellos.has("lucio"): otro = "lucio"
		if otro != "": s.contra = otro                 # si no se va nadie, sigue siendo quien lo preguntó
	if ellos.is_empty() or s.manda == "": s.modo = "abrir"
	elif ellos.size() == 1 and ellos[0] == "ibarra" and side_ids(s, "mision").size() > 1: s.modo = "hablar"      # solo contra uno, se pelea
	else: s.modo = "timon" if verdad else "boveda"
	s["duelo"] = s.modo in ["timon", "boveda"] and s.reparto.size() == 2 and not someone_watches(s)
	s.mio = "planeta" if s.manda == "" else "mision"


# Se rompe la mesa: se decide lo que nadie haya decidido, el jugador se queda con su bando y cada uno
# corre a su lugar. Devuelve { t: "bandos", van: [{ id, de, a }] }.
static func break_table(s: Dictionary) -> Array:
	if s.reparto.is_empty(): _contesta(s, str(s.decisiones.get("respuesta", "calla")))
	s.parte = "motin"
	if s.modo in ["timon", "boveda"] and s.decisiones.has("bando"): s.mio = str(s.decisiones.bando)
	s["via"] = "abajo" if Rng.next_random(s) < 0.5 else "centro"
	_repartir_la_tarjeta(s)
	var van := []
	var a := places(s)
	for lado in ["mision", "planeta"]:
		for u in _en_fila(s, lado):
			if s.modo in ["timon", "boveda"]: u.team = "player" if lado == s.mio else "rival"
			elif s.modo == "hablar" and lado == "planeta": u.team = "ally"
			var p: Array = a[str(u.id)]
			van.append({"id": u.id, "de": [u.x, u.y], "a": [p[0], p[1]]})
			u.x = p[0]
			u.y = p[1]
			u["sx"] = u.x
			u["sy"] = u.y
			u.dir = [p[2], 0]
	var de_mas: Array = s.units.filter(func(e): return e.team == "enemy" and van.any(func(v): return v.a[0] == e.x and v.a[1] == e.y))
	for e in de_mas:                              # no debería pasar: si un bicho estaba en ese lugar, se corre
		var p = _lugar_cerca(s, e.x, e.y)
		if p != null:
			e.x = p[0]
			e.y = p[1]
	return [{"t": "bandos", "van": van}]


# Adónde va cada uno cuando se rompe la mesa: id -> [x, y, hacia dónde mira]. Hace falta que ya se haya
# contestado. Lo usa también la escena, para que cada uno camine mientras lo dice (ver pasa, en main.gd).
static func places(s: Dictionary) -> Dictionary:
	var out := {}
	for lado in ["mision", "planeta"]:
		var proa: bool = (lado == "mision") == (s.modo == "timon") and s.modo in ["timon", "boveda"]
		var donde: Array = s.lugares.proa if proa else s.lugares.popa
		var i := 0
		for u in _en_fila(s, lado):
			var p: Array = donde[i % donde.size()]
			i += 1
			if s.modo == "hablar" and lado == "planeta":       # Ibarra ya está contra la puerta
				p = [int(s.boveda.puerta[1][0]) + 1, int(s.boveda.puerta[1][1])]
			out[str(u.id)] = [int(p[0]), int(p[1]), -1 if proa or not s.modo in ["timon", "boveda"] else 1]
	return out


# Los de un lado, del más adelantado al más retirado: quien los encabeza, en la segunda fila.
static func _en_fila(s: Dictionary, lado: String) -> Array:
	var ids: Array = side_ids(s, lado)
	var jefe: String = s.manda if lado == "mision" else s.contra
	var fila: Array = s.frente.filter(func(id): return ids.has(id) and id != jefe)
	for id in ids:
		if not fila.has(id) and id != jefe: fila.append(id)
	if jefe != "" and ids.has(jefe): fila.insert(mini(fila.size(), 5), jefe)
	return fila.map(func(id): return unit_by_id(s, id))


# La tarjeta la lleva el capitán; si murió, quien encontró la suya (ver el capítulo 5).
static func _repartir_la_tarjeta(s: Dictionary) -> void:
	if s.modo != "boveda": return
	var tarjeta: String = CAPITAN if alive_id(s, CAPITAN) else s.contra
	s.llaves = [{"id": "tarjeta", "name": "la tarjeta del capitán", "por": tarjeta, "x": 0, "y": 0}]


# --- en el piso ---

static func fallen_units(s: Dictionary) -> Array:
	return s.units.filter(func(u): return u.get("caido", false))


static func _cae_al_piso(s: Dictionary, u: Dictionary, ev: Array, cause: String) -> void:
	if u.get("caido", false): return
	u.alive = false
	u.hp = 0
	u["caido"] = true
	u["mordido"] = 0
	for k in ["burbuja", "rebota", "senuelo", "resto", "fijo"]: u.erase(k)
	ev.append({"t": "cae", "id": u.id, "cause": cause, "x": u.x, "y": u.y})
	if u.has("carga"):                            # a quien llevaba en brazos queda donde cayó
		var k = crate_of(s, u)
		if k != null:
			_soltar(s, u, k)
			ev.append({"t": "drop", "id": u.id, "caja": k.id, "tipo": k.tipo, "x": k.x, "y": k.y, "mesa": false})
	s.cajas.append({"id": "herido_%s" % u.id, "tipo": "herido", "quien": str(u.id), "x": u.x, "y": u.y, "por": ""})
	for k in s.llaves:
		if k.por == u.id:
			k.por = ""
			k.x = u.x
			k.y = u.y
			ev.append({"t": "llave_cae", "llave": k.id, "id": u.id, "x": u.x, "y": u.y})
	_check_result(s, ev)


# ¿está adentro de una de las salas, donde el enjambre no entra?
static func in_refuge(s: Dictionary, x: int, y: int) -> bool:
	return tile_at(s, x, y) == "ç" or s.get("modulos", []).any(func(m): return inside(m, x, y))


# Dónde se los puede dejar: adentro de las salas que quedan, sin contar la puerta.
static func refuge_tiles(s: Dictionary) -> Array:
	var out := []
	for m in s.get("modulos", []):
		for y in range(int(m.y0), int(m.y1) + 1):
			for x in range(int(m.x0), int(m.x1) + 1):
				if walkable(s, x, y): out.append([x, y])
	return out


# La caja de quien está en el piso: null si no cayó.
static func fallen_box(s: Dictionary, id: String) -> Variant:
	for k in s.cajas:
		if str(k.get("quien", "")) == id: return k
	return null


# ¿lo pueden alcanzar los bichos? No, si lo llevan en brazos o está adentro de una sala.
static func exposed(s: Dictionary, u: Dictionary) -> bool:
	var k = fallen_box(s, str(u.id))
	return u.get("caido", false) and k != null and k.por == "" and not in_refuge(s, u.x, u.y)


static func bug_beside(s: Dictionary, x: int, y: int) -> bool:
	return s.units.any(func(e): return e.team == "enemy" and on_map(e) and absi(e.x - x) + absi(e.y - y) <= 1)


# Termina el turno del enjambre: al que tiene un bicho encima le queda un turno menos.
static func _muerden_a_los_caidos(s: Dictionary, ev: Array) -> void:
	for u in fallen_units(s):
		if not exposed(s, u) or not bug_beside(s, u.x, u.y):
			u.mordido = 0
			continue
		u.mordido = int(u.get("mordido", 0)) + 1
		if int(u.mordido) >= int(s.aguanta): _remata(s, u, "comido", ev)
		else: ev.append({"t": "mordido", "id": u.id, "quedan": int(s.aguanta) - int(u.mordido)})


static func _remata(s: Dictionary, u: Dictionary, cause: String, ev: Array) -> void:
	u.erase("caido")
	u.erase("mordido")
	s.cajas = s.cajas.filter(func(k): return str(k.get("quien", "")) != str(u.id))
	_kill(s, u, ev, cause)


# --- lo que se puede hacer ---

static func _comandos_del_motin(s: Dictionary, u: Dictionary, x: int, y: int, c: Dictionary, libre: bool) -> void:
	c["puerta"] = []
	c["cargar"] = null
	c["pasar"] = []
	c["tomar"] = []
	c["soltar"] = false
	c["quitar"] = []
	c["rematar"] = []
	c["timon"] = false
	c["boveda"] = false
	c["hablar"] = false
	if u.team != "player" or u.has("cosa"): return
	if s.parte == "boveda":                        # adentro de la bóveda no se hace nada más que mirar
		for k in c: c[k] = [] if c[k] is Array else (false if c[k] is bool else null)
		c["mirar"] = things_near(s, x, y)
		return
	if u.has("carga"): c.attack = []
	if not libre or s.parte != "motin": return
	_comandos_de_caja(s, u, x, y, c)
	if u.has("carga"): return
	c.cargar = _a_quien_levantar(s, u, x, y)
	c.puerta = hand_doors(s, u, x, y)
	c.quitar = loose_keys(s, x, y)
	c.timon = at_helm(s, u, x, y)
	c.boveda = can_open_vault(s, u, x, y)
	c.hablar = can_talk(s, u, x, y)
	if str(s.decisiones.get("respuesta", "")) != "verdad":
		c.rematar = fallen_units(s).filter(func(o): return not friendly(o, u) and fallen_box(s, str(o.id)).por == "" and absi(o.x - x) + absi(o.y - y) <= 1)


# A quién se puede levantar desde (x, y): del piso de al lado, uno de los suyos antes que uno del otro lado.
static func _a_quien_levantar(s: Dictionary, u: Dictionary, x: int, y: int) -> Variant:
	var mejor = null
	for k in s.cajas:
		if k.por != "" or absi(int(k.x) - x) + absi(int(k.y) - y) > 1: continue
		if mejor == null or (not _de_los_suyos(s, u, mejor) and _de_los_suyos(s, u, k)): mejor = k
	return mejor


static func _de_los_suyos(s: Dictionary, u: Dictionary, k: Dictionary) -> bool:
	return friendly(u, unit_by_id(s, str(k.get("quien", u.id))))


# La tarjeta, si está en el piso y al alcance de la mano.
static func loose_keys(s: Dictionary, x: int, y: int) -> Array:
	return s.get("llaves", []).filter(func(k): return k.por == "" and absi(int(k.x) - x) + absi(int(k.y) - y) <= 1)


static func keys_of(s: Dictionary, id: String) -> Array:
	return s.get("llaves", []).filter(func(k): return k.por == id)


static func act_take_keys(s: Dictionary, u: Dictionary) -> Array:
	var ev := []
	for k in loose_keys(s, u.x, u.y):
		k.por = str(u.id)
		ev.append({"t": "llave", "llave": k.id, "id": u.id})
	u.acted = true
	return ev


# El timón: solo sirve de algo en manos de quien los encabeza, que es quien sabe bajar la nave.
static func at_helm(s: Dictionary, u: Dictionary, x: int, y: int) -> bool:
	return s.modo == "timon" and not s.get("duelo", false) and str(u.id) == s.contra and absi(x - int(s.timon[0])) + absi(y - int(s.timon[1])) == 1


static func act_helm(s: Dictionary, u: Dictionary) -> Array:
	face(u, s.timon[0], s.timon[1])
	u.acted = true
	var ev := [{"t": "timon", "id": u.id}]
	_termina_el_motin(s, "planeta", "timon", ev)
	return ev


static func by_vault(s: Dictionary, x: int, y: int) -> bool:
	return s.boveda.puerta.any(func(p): return absi(int(p[0]) - x) + absi(int(p[1]) - y) == 1) and tile_at(s, int(s.boveda.puerta[0][0]), int(s.boveda.puerta[0][1])) == "Ç"


# ¿puede abrir la bóveda u, parada en (x, y)? En la pelea hace falta la tarjeta, y la
# pasa quien la lleva. Sin nadie en contra va el que manda; si se
# calló, él solo, salvo que haya caído.
static func can_open_vault(s: Dictionary, u: Dictionary, x: int, y: int) -> bool:
	if not by_vault(s, x, y): return false
	if s.modo == "abrir":
		var jefe = unit_by_id(s, s.manda) if s.manda != "" else null
		return jefe == null or is_same(jefe, u) or not jefe.alive
	if s.modo != "boveda" or s.get("duelo", false) or side_of_crew(s, str(u.id)) != "planeta": return false
	var propia := false
	for k in s.llaves:
		if k.por == u.id:
			propia = true
			continue
		var o = unit_by_id(s, k.por) if k.por != "" else null
		if o == null or not on_map(o) or not friendly(o, u) or not by_vault(s, o.x, o.y): return false
	return propia


# Todo el mapa menos la bóveda, mientras siga cerrada: nadie sabe qué hay adentro.
static func _menos_la_boveda(s: Dictionary) -> Variant:
	var b: Dictionary = s.boveda
	if tile_at(s, int(b.puerta[0][0]), int(b.puerta[0][1])) != "Ç": return null
	var out := {}
	for y in range(int(s.h)):
		for x in range(int(s.w)):
			if x > int(b.x1) or y < int(b.y0) - 1 or y > int(b.y1) + 1: out[key(x, y)] = true
	return out


static func act_vault(s: Dictionary, u: Dictionary) -> Array:
	face(u, s.boveda.puerta[1][0], s.boveda.puerta[1][1])
	u.acted = true
	for p in s.boveda.puerta: s.tiles[int(p[1])][int(p[0])] = "ð"
	var ev := [{"t": "boveda", "id": u.id, "tiles": s.boveda.puerta.duplicate(true)}]
	s["abrio"] = str(u.id)
	_termina_el_motin(s, "planeta" if s.modo == "boveda" else "nadie", "boveda", ev)
	return ev


static func can_talk(s: Dictionary, u: Dictionary, x: int, y: int) -> bool:
	if s.modo != "hablar" or u.team != "player": return false
	var o = unit_by_id(s, s.contra)
	var jefe = unit_by_id(s, s.manda)
	if jefe != null and jefe.alive and not is_same(jefe, u): return false       # mientras esté en pie, tiene que ir él
	return o != null and (o.alive or o.get("caido", false)) and absi(o.x - x) + absi(o.y - y) == 1


static func act_talk_down(s: Dictionary, u: Dictionary) -> Array:
	var o = unit_by_id(s, s.contra)
	face(u, o.x, o.y)
	u.acted = true
	s["abrio"] = str(u.id)
	var ev := [{"t": "habla", "id": u.id, "con": o.id}]
	_termina_el_motin(s, "nadie", "habla", ev)
	return ev


# Solo si el capitán se calló: terminar con quien ya está en el piso.
static func act_finish(s: Dictionary, u: Dictionary, o: Dictionary) -> Array:
	face(u, o.x, o.y)
	u.acted = true
	var ev := [{"t": "remate", "id": u.id, "a": o.id}]
	if not s.has("rematados"): s["rematados"] = {}
	s.rematados[str(o.id)] = str(u.id)
	_remata(s, o, "rematado", ev)
	return ev


# Lo que decidió un plan de ai.gd, ya parada donde va: la acción y sus eventos.
static func act_plan(s: Dictionary, u: Dictionary, accion) -> Array:
	match str(accion.type) if accion != null else "":
		"attack": return act_attack(s, u, unit_by_id(s, accion.target))
		"heal": return act_heal(s, u, unit_by_id(s, accion.target))
		"burb": return act_bubble(s, u, unit_by_id(s, accion.target))
		"puerta":
			var ev := []
			var d: Dictionary = door_by_id(s, accion.id)
			face(u, d.tiles[0][0], d.tiles[0][1])
			_mover_compuerta(s, d, u.id, ev)
			u.acted = true
			return ev
		"llaves": return act_take_keys(s, u)
		"levantar": return act_carry(s, u, fallen_box(s, str(accion.quien)))
		"dejar": return act_drop(s, u)
		"timon": return act_helm(s, u)
		"boveda": return act_vault(s, u)
		"hablar": return act_talk_down(s, u)
	return act_wait(s, u)


# --- los que se cruzan ---

# La primera vez que dos de la tripulación se pegan queda anotado, para que se digan algo (ver cruces
# en src/data/motin.js).
static func _se_cruzan(s: Dictionary, a: Dictionary, d: Dictionary, ev: Array) -> void:
	if a.team == "enemy" or d.team == "enemy" or friendly(a, d): return
	var ids := [str(a.id), str(d.id)]
	ids.sort()
	var k := "%s|%s" % ids
	if s.cruces.has(k): return
	s.cruces[k] = str(a.id)
	ev.append({"t": "cruce", "a": a.id, "b": d.id})


# --- los turnos ---

static func _fin_de_fase_motin(s: Dictionary, ev: Array) -> Array:
	if s.parte == "boveda":                        # ahí no corre el tiempo
		free_again(s)
		return ev
	if s.phase != "enemy":
		var sigue := "enemy"
		if s.phase == "player":
			for u in s.units:
				if u.team in ["rival", "ally"] and on_map(u): sigue = str(u.team)
		var arranca := []
		start_phase(s, sigue, arranca)
		ev.append({"t": "phase", "team": sigue})
		ev.append_array(arranca)
		_cura_la_enfermeria(s, sigue, ev)
		return ev
	_muerden_a_los_caidos(s, ev)
	if s.result == null: _muerden_las_compuertas(s, ev)
	if s.result == null: _repone_el_enjambre(s, ev)
	_check_result(s, ev)
	if s.result != null: return ev
	s.turn += 1
	ev.append({"t": "turn", "n": s.turn})
	var arranque := []
	start_phase(s, "player", arranque)
	ev.append({"t": "phase", "team": "player"})
	ev.append_array(arranque)
	_cura_la_enfermeria(s, "player", ev)
	return ev


static func _cura_la_enfermeria(s: Dictionary, team: String, ev: Array) -> void:
	var m = module_by_id(s, "enfermeria")
	if m == null or team == "enemy": return
	for u in s.units:
		if u.team != team or not on_map(u) or u.hp >= u.maxhp or not inside(m, u.x, u.y): continue
		var n: int = mini(int(s.cura), int(u.maxhp) - int(u.hp))
		u.hp += n
		ev.append({"t": "regen", "id": u.id, "amount": n, "hp": u.hp})


# Una compuerta cerrada con un bicho al lado aguanta s.muerde turnos. Después queda abierta y trabada.
static func _muerden_las_compuertas(s: Dictionary, ev: Array) -> void:
	for d in s.doors:
		if d.open or not d.tiles.any(func(t): return bug_beside(s, t[0], t[1])): continue
		d.muerden += 1
		if int(d.muerden) < int(s.muerde):
			ev.append({"t": "muerden", "id": d.id, "tiles": d.tiles.duplicate(true)})
			continue
		d.open = true
		d.stuck = true
		for t in d.tiles: s.tiles[t[1]][t[0]] = "Y"
		ev.append({"t": "door", "id": d.id, "open": true, "tiles": d.tiles.duplicate(true), "by": "", "order": false, "rota": true})


# Siempre hay la misma cantidad: por cada uno que cayó entra otro. Entran por donde más lejos quede la
# gente, sin repetir entrada en el mismo turno.
static func _repone_el_enjambre(s: Dictionary, ev: Array) -> void:
	var e: Dictionary = s.enjambre
	var faltan: int = int(e.cuantos) - s.units.filter(func(u): return u.team == "enemy" and on_map(u)).size()
	var gente: Array = s.units.filter(func(u): return u.team != "enemy" and on_map(u))
	var bocas: Array = e.entradas.filter(func(p): return unit_at(s, p[0], p[1]) == null)
	var lejos := func(p): return gente.reduce(func(m, u): return mini(m, absi(u.x - p[0]) + absi(u.y - p[1])), 99)
	stable_sort(bocas, func(a, b): return (lejos.call(b) >> 2) - (lejos.call(a) >> 2))
	for p in bocas.slice(0, maxi(0, faltan)):
		_nace(s, str(e.clases[int(e.i) % e.clases.size()]), p, ev, {})
		e.i = int(e.i) + 1
		level_up(s.units[-1], int(e.nivel))


static func _check_motin(s: Dictionary, ev: Array) -> void:
	if s.parte != "motin": return                  # en la mesa y en la bóveda no se pelea
	var pie: Array = s.units.filter(func(u): return u.team != "enemy" and on_map(u))
	var contra = unit_by_id(s, s.contra) if s.contra != "" else null
	if s.modo == "hablar":
		if contra == null or (not contra.alive and not contra.get("caido", false)):
			_termina_el_motin(s, "nadie", "tarde", ev)
			return
		pie = pie.filter(func(u): return u.team == "player")
	elif s.modo != "abrir":
		if contra == null or not on_map(contra):
			_termina_el_motin(s, "mision", "reducido", ev)
			return
		if not pie.any(func(u): return side_of_crew(s, str(u.id)) == "mision"):
			_termina_el_motin(s, "planeta", "nadie", ev)
			return
	if pie.is_empty():
		s.result = "defeat"
		s.reason = "todos"
		ev.append({"t": "result", "result": s.result, "reason": s.reason})


# Terminó la pelea, gane quien gane: la historia sigue igual. Los que están en el piso se levantan.
static func _termina_el_motin(s: Dictionary, gana: String, reason: String, ev: Array) -> void:
	if s.result != null: return
	s.gana = gana
	s.result = "victory"
	s.reason = reason
	ev.append({"t": "result", "result": s.result, "reason": reason})
	if not s.has("enPelea"): _se_levantan(s)       # si no, cuando termine el ataque (ver _de_una_vez)


static func _se_levantan(s: Dictionary) -> void:
	s["cayeron"] = fallen_units(s).map(func(u): return str(u.id))
	for u in s.units:
		if not u.get("caido", false): continue
		var k = fallen_box(s, str(u.id))
		if k != null and k.por != "":
			var o = unit_by_id(s, k.por)
			o.erase("carga")
			u.x = o.x
			u.y = o.y
		u.alive = true
		u.erase("caido")
		u.erase("mordido")
		@warning_ignore("integer_division")
		u.hp = maxi(1, int(u.maxhp) / 4)
		if unit_at(s, u.x, u.y) != null and not is_same(unit_at(s, u.x, u.y), u):
			u.alive = false
			var p = _lugar_cerca(s, u.x, u.y)
			u.alive = true
			if p != null:
				u.x = p[0]
				u.y = p[1]
	s.cajas = []


# --- adentro de la bóveda ---
#
# Terminado el motín, gane quien gane, se entra: es otro mapa (s.adentro, ver src/data/boveda.map.js),
# sin turnos ni enemigos. El enjambre está ahí, quieto, pero es parte del lugar: no son unidades. Se
# recorre y se mira lo que hay (s.mirados); con la baliza termina el capítulo.

# Quiénes entran, con quien los guía primero. Si el capitán se calló y ganó, entra solo: nadie se entera.
# (Si murió en la pelea, ya no hay quien guarde el secreto, y entran todos.)
static func who_enters(s: Dictionary) -> Array:
	var guia: String = s.contra if s.gana == "planeta" else s.manda
	if s.gana == "nadie" and guia == "": guia = s.contra
	var ids: Array = crew(s).map(func(u): return str(u.id))
	var falta: bool = not ids.has(guia)
	if falta: guia = str(s.get("abrio", "")) if ids.has(str(s.get("abrio", ""))) else str(ids[0])
	if s.gana == "mision":
		if str(s.decisiones.get("respuesta", "")) != "verdad" and not falta: return [guia]
		if str(s.decisiones.get("destino", "")) in ["encierra", "espacio"]: ids.erase(s.contra)
	ids.erase(guia)
	return [guia] + ids


static func enter_vault(s: Dictionary) -> Array:
	var d: Dictionary = s.adentro
	var van := who_enters(s)
	for id in van: _contar(s, "boveda", 1, str(id))
	_contar(s, "a_bordo", aboard(s))
	s.result = null
	s.parte = "boveda"
	s.phase = "player"
	s["mirados"] = []
	s.tiles = d.rows.map(func(r): return Array(str(r).split("")))
	s.w = str(d.rows[0]).length()
	s.h = d.rows.size()
	s.cajas = []
	s.llaves = []
	s.doors = []
	s.modulos = []
	s.units = s.units.filter(func(u): return u.team != "enemy")
	for u in s.units:
		var i: int = van.find(str(u.id))
		if i < 0:                                 # quien no entra sigue en la nave (o ya no está)
			if u.alive: u.escaped = true
			continue
		for k in ["burbuja", "rebota", "senuelo", "resto", "fijo", "carga"]: u.erase(k)
		u.team = "player"
		u.stun = 0
		u["paso"] = int(d.paso) - int(u.mov)
		u.x = int(d.entran[i % d.entran.size()][0])
		u.y = int(d.entran[i % d.entran.size()][1])
		u.home = [u.x, u.y]
		u.dir = [0, -1]
	free_again(s)
	return [{"t": "entran", "ids": van}]


# Todos pueden volver a caminar: adentro de la bóveda no hay turnos.
static func free_again(s: Dictionary) -> void:
	for u in s.units:
		u.acted = false
		u["sx"] = u.x
		u["sy"] = u.y


# ¿Hay a bordo alguien que no pelea? Vera, mientras viva Clara.
static func someone_watches(s: Dictionary) -> bool:
	return s.has("stand") and unit_by_id(s, str(s.stand.id)) == null and not murio(s, str(s.stand.id))


# Cuántos siguen vivos en la nave, peleen o no.
static func aboard(s: Dictionary) -> int:
	return crew(s).size() + (1 if someone_watches(s) else 0)


static func in_vault(s: Dictionary) -> bool:
	return s.get("parte", "") == "boveda"


# Lo que se puede mirar parándose en (x, y), sin lo que ya se miró.
static func things_near(s: Dictionary, x: int, y: int) -> Array:
	return s.adentro.mira.filter(func(m):
		if s.mirados.has(m.id): return false
		if m.has("en"): return m.en.any(func(p): return int(p[0]) == x and int(p[1]) == y)
		return m.tiles.any(func(p): return absi(int(p[0]) - x) + absi(int(p[1]) - y) == 1))


static func thing_at(s: Dictionary, x: int, y: int) -> Variant:
	for m in s.adentro.mira:
		if m.get("tiles", m.get("en", [])).any(func(p): return int(p[0]) == x and int(p[1]) == y): return m
	return null


# Mirar algo de cerca. Con la baliza, todos se acercan, y ahí termina (ver la escena baliza).
static func act_look(s: Dictionary, u: Dictionary, m: Dictionary) -> Array:
	if m.has("tiles"):
		var p: Array = m.tiles[0]
		for q in m.tiles:
			if absi(int(q[0]) - u.x) + absi(int(q[1]) - u.y) == 1: p = q
		face(u, int(p[0]), int(p[1]))
	s.mirados.append(m.id)
	s["mira"] = str(u.id)
	var ev := [{"t": "mira", "id": u.id, "que": m.id}]
	if not m.get("fin", false): return ev
	var van := []
	var i := 0
	var gente: Array = s.units.filter(func(o): return on_map(o) and not is_same(o, u))
	var lugares: Array = s.adentro.rodean.filter(func(p): return int(p[0]) != u.x or int(p[1]) != u.y)
	for o in gente:
		var a: Array = lugares[i % lugares.size()]
		i += 1
		van.append({"id": o.id, "de": [o.x, o.y], "a": [int(a[0]), int(a[1])]})
		o.x = int(a[0])
		o.y = int(a[1])
		var b: Dictionary = s.adentro.baliza
		@warning_ignore("integer_division")
		face(o, (int(b.x0) + int(b.x1)) / 2, (int(b.y0) + int(b.y1)) / 2)
	ev.append({"t": "bandos", "van": van})
	s.result = "victory"
	ev.append({"t": "result", "result": s.result, "reason": s.reason})
	return ev


# --- cómo termina ---

# Cuando se sabe lo que hay en la bóveda, cada uno vuelve a elegir, ahora por lo que vale: quiénes se
# quedarían a mantener la baliza encendida mientras los demás bajan. De los que no están del lado que
# manda ahora, los que estarían con la misión sabiendo la verdad.
static func keepers(s: Dictionary) -> Array:
	var r := split_if(s, true)
	return r.keys().filter(func(id): return r[id].lado == "mision" and r[id].por in ["causa", "dante_murio", "nico_murio", "baliza"] and id != s.manda and id != "lucio")


# Qué se hace con el que perdió (s.decisiones.destino):
#   si gana la misión, con quien los encabezó:  perdona | encierra | espacio
#   si gana el planeta, con quien mandaba:      perdona | encierra | baliza | espacio
static func _sentencia(s: Dictionary, valor: String) -> void:
	var de: Dictionary = s.sentencias.get(s.gana, {}).get(valor, {})
	var otro = unit_by_id(s, s.contra if s.gana == "mision" else s.manda)
	_sumar_lealtad(s, de.get("lealtad", {}), str(de.get("por", "")), null, otro)
	if otro != null and valor in ["encierra", "espacio"]: (otro as Dictionary)[{"encierra": "preso", "espacio": "ejecutado"}[valor]] = true


static func _legar_motin(s: Dictionary, out: Dictionary) -> void:
	var destino := str(s.decisiones.get("destino", ""))
	var reo: String = s.contra if s.gana == "mision" else s.manda
	var m := {"respuesta": str(s.decisiones.get("respuesta", "")), "modo": s.modo, "bando": s.mio, "gana": s.gana, "como": s.reason,
		"reparto": {}, "destino": destino, "manda": s.manda, "contra": s.contra, "cayeron": s.get("cayeron", []).duplicate(), "rematados": s.get("rematados", {}).duplicate()}
	for id in s.reparto: m.reparto[id] = s.reparto[id].lado
	m["baliza"] = []
	if s.gana == "planeta" and destino == "baliza": m.baliza = ([reo] if reo != "" else []) + keepers(s)
	out["motin"] = m
	out.erase("bandos")
	out.erase("presos")
	if destino == "encierra" and out.tripulacion.has(reo):
		out["presos"] = [{"id": reo, "name": str(out.tripulacion[reo].name), "datos": out.tripulacion[reo]}]
		out.tripulacion.erase(reo)
	for c in out.caidos:
		if c.id == reo and destino == "espacio": c["ejecutado"] = true


# ---------- la despensa ----------
#
# Perdida la sala de agricultura, la comida que se salvó es toda la que hay para el resto
# de la campaña. La lleva Vera, la agrónoma, que no pelea: desde el capítulo que sigue
#   - reparte antes de cada capítulo (decidir "racion"): la ración entera gasta dos cajas y
#     todos empiezan con BIEN_COMIDO de vida de más, solo por ese capítulo; la media gasta
#     una y no cambia nada; el ayuno no gasta, pero todos empiezan con AYUNO de vida menos.
#   - cuida lo que haya plantado con la rama que salvó del árbol (decidir "rama", al final
#     de la cosecha; una sola vez): "comida" suma una caja antes de cada capítulo,
#     "medicina" le da a cada uno una dosis de adrenalina por capítulo, y "aire" les deja
#     andar una casilla más en los dos primeros turnos.
# s.despensa es cuántas cajas quedan; pasa de legado en legado.

const RACIONES := {"entera": 2, "media": 1, "ayuno": 0}
const BIEN_COMIDO := 3
const AYUNO := 4
const RAMAS := ["comida", "medicina", "aire"]
const AIRE_TURNOS := 2


# Prepara la despensa de un capítulo que viene después de la cosecha.
static func _abrir_despensa(s: Dictionary, chapter: Dictionary, legado) -> void:
	if not chapter.has("pantry"): return
	var hay: bool = legado != null and legado.has("despensa")
	var rama := str(legado.get("rama", "")) if legado != null else str(chapter.pantry.get("rama", ""))
	s["despensa"] = int(legado.despensa) if hay else int(chapter.pantry.get("cajas", 0))
	s["rama"] = rama
	if rama == "comida": s.despensa += 1
	elif rama == "medicina":
		s.flags["adrenalina"] = true
		for u in s.units:
			if u.team == "player" and not u.has("cosa"): u["adre"] = int(u.get("adre", 0)) + 1
	elif rama == "aire": s.flags["aire"] = AIRE_TURNOS


# Las raciones que alcanzan con lo que queda en la despensa.
static func rations(s: Dictionary) -> Array:
	var out := []
	for r in RACIONES:
		if int(RACIONES[r]) <= int(s.get("despensa", 0)): out.append(r)
	return out


static func _repartir_racion(s: Dictionary, cual: String) -> void:
	if not s.has("despensa") or s.has("racion") or not rations(s).has(cual): return
	s["racion"] = cual
	s.despensa -= int(RACIONES[cual])
	if cual != "ayuno": _contar(s, "raciones", 1)
	if cual == "ayuno" and _capitan_vivo(s): _sumar_lealtad(s, {"resto": LEAL_AYUNO}, "El capitán decidió que no se comiera")
	for u in s.units:
		if u.team == "player" and not u.has("cosa"): _servir(u, cual)


static func _servir(u: Dictionary, cual: String) -> void:
	if cual == "entera":
		u["comida"] = BIEN_COMIDO                 # no es suyo: no pasa al capítulo que sigue (ver legado)
		u.maxhp += BIEN_COMIDO
		u.hp += BIEN_COMIDO
	elif cual == "ayuno": u.hp = maxi(1, int(u.hp) - AYUNO)


# Lo que la cosecha suma al legado (ver legado()).
static func _legar_cosecha(s: Dictionary, out: Dictionary) -> void:
	out["despensa"] = food_of(s)
	out["rama"] = str(s.decisiones.get("rama", "comida"))


# ---------- de un capítulo al siguiente ----------

# --- la lealtad al capitán ---
#
# Cuánto confía cada tripulante en el capitán, de −LEAL_TOPE a LEAL_TOPE (0, en el medio), de a
# medio punto: la muestra la ficha de detalle, con todo lo que la fue moviendo. Cada uno empieza
# la campaña en su lugar (lealtad.base, en src/data/elenco.js; quien no la tiene no lleva la
# cuenta) y la va cambiando lo que pasa, en el orden en que pasa. Nadie pasa de los extremos: lo
# que sobra no se guarda para después.
#
# En s.motivos se anota lo de este capítulo a medida que ocurre: lo que alguien hizo (una
# conversación, una compuerta, el juicio: { id, n, por }) y cada muerte ({ murio: id }). Lo
# demás sale de cómo terminó la partida. Con eso, _cuenta_de_lealtad() lleva la cuenta:
#   una muerte            quien la llora (duelo) no queda por encima de lo que dice queda; y
#                         lealtad.baja a quien lleve la cuenta de los muertos (la médica)
#   una sala perdida      LEAL_SALA a todos (la antesala de la bodega, solo si se abrió con
#                         alguien adentro; ver «la puerta vencida»)
#   una sala defendida sin muertos    lealtad.limpio (uno, si no dice) a todos
#   el capitán al frente  si al terminar nadie derribó más que él (y fueron LEAL_FRENTE o más),
#                         lealtad.frente a los que pelean a su lado
# Al capítulo que sigue pasa cuánto se movió cada uno desde su base (legado.lealtad) y su
# historial (legado.porques: por tripulante, una lista de { cap, n, por } y, si se repitió,
# veces). La suma del historial es siempre lo que se movió.

const CAPITAN := "quiroga"
const LEAL_TOPE := 5
const LEAL_SALA := -1
const LEAL_PRUEBA := -1                           # quien lleva la tarjeta, por cada terminal que registra
const LEAL_SIN_LEER := 4                          # y si vuelve a la mesa sin haber registrado ninguna
const LEAL_ABRIR := -0.5                          # quien está en la consola, por cada compuerta que le abre a quien lleva la tarjeta
const LEAL_AYUNO := -1                            # un capítulo sin comer
const LEAL_FRENTE := 4
const LEAL_ANTESALA := {false: -2, true: -0.5}    # enterarse de que el capitán pudo frenar la apertura de la antesala: con muertos adentro, o si salieron todos
# lo que se perdió, según el capítulo
const LEAL_PERDIDA := {"cosecha": "Se perdió la sala de agricultura con el perforador adentro", "tunel": "No se pudo defender la bodega",
	"casco": "El casco quedó con grietas abiertas"}
const LEAL_DE_ANTES := "Lo que pasó en los capítulos anteriores"      # partidas guardadas antes de que hubiera historial


static func _capitan_vivo(s: Dictionary) -> bool:
	var c = unit_by_id(s, CAPITAN)
	return (c != null and (c.alive or c.get("caido", false)) and not c.get("ejecutado", false)) or upstairs(s, CAPITAN)


static func _lleva_lealtad(id: String) -> bool:
	return Data.ELENCO.get(id, {}).get("lealtad") is Dictionary


# Sin decimales de más: 2.0 es 2, y 1.5 queda como está.
static func _entero(n) -> Variant:
	return int(roundf(n)) if is_equal_approx(n, roundf(n)) else n


static func loyalty_base(id: String) -> Variant:
	return _entero(float(Data.ELENCO[id].lealtad.get("base", 0)))


# La lealtad de id con lo que se movió (lealtad, desde su base); null si no lleva la cuenta.
static func loyalty_by(id: String, lealtad: Dictionary) -> Variant:
	if not _lleva_lealtad(id): return null
	return _entero(clampf(float(loyalty_base(id)) + float(lealtad.get(id, 0)), -LEAL_TOPE, LEAL_TOPE))


# La lealtad de u ahora mismo; null si no es de la tripulación o si no hay capitán a quien tenérsela.
static func loyalty(s: Dictionary, u: Dictionary) -> Variant:
	if not u.team in ["player", "rival"] or u.has("cosa") or not _capitan_vivo(s): return null
	return loyalty_by(str(u.id), loyalties(s))


# Lo que se movió cada uno desde su base, contando lo que va de este capítulo.
static func loyalties(s: Dictionary) -> Dictionary:
	return _cuenta_de_lealtad(s).lealtad


# Todo lo que le movió la lealtad a id, en orden: [{ cap, n, por, veces? }].
static func loyalty_story(s: Dictionary, id: String) -> Array:
	return _cuenta_de_lealtad(s).porques.get(id, [])


static func _cuenta_de_lealtad(s: Dictionary) -> Dictionary:
	var antes: Dictionary = s.get("legado", {})
	var c := {"cap": str(s.chapter), "lealtad": antes.get("lealtad", {}).duplicate()}
	_acotar_lealtad(c.lealtad)
	c["porques"] = _porques_de(antes, c.lealtad)
	var ya := {}
	for x in antes.get("caidos", []): ya[str(x.id)] = true
	var murieron := {}                            # id -> nombre
	var aca := []
	for u in s.units + s.get("arriba", []):
		if u.team == "enemy": continue
		if u.has("cosa"):
			if not u.alive and u.has("wakes") and not ya.has(str(u.wakes.id)): murieron[str(u.wakes.id)] = str(u.wakes.name)
		elif not u.team in ["player", "rival"]: continue
		elif (not u.alive and not u.get("caido", false)) or u.get("ejecutado", false):
			if not ya.has(str(u.id)): murieron[str(u.id)] = str(u.name)
		else: aca.append(str(u.id))
	var muertos: int = murieron.size()
	for e in _anotado(s):                         # en el orden en que pasó
		if not e.has("murio"): _mover_lealtad(c, str(e.id), float(e.n), str(e.por))
		elif murieron.has(str(e.murio)):
			_llorar(c, str(e.murio), murieron[str(e.murio)], aca)
			murieron.erase(str(e.murio))
	for id in murieron: _llorar(c, id, murieron[id], aca)
	for id in aca:
		if not _lleva_lealtad(id): continue
		var de: Dictionary = Data.ELENCO[id].lealtad
		if s.result == "retreat":
			if s.reason != "bodega": _mover_lealtad(c, id, LEAL_SALA, LEAL_PERDIDA.get(s.get("kind", ""), "Se perdió la sala"))
			elif not s.get("apertura", {}).get("muertos", []).is_empty(): _mover_lealtad(c, id, LEAL_SALA, "La antesala se abrió al vacío con gente adentro")
		elif s.result == "victory" and not s.get("kind", "") in ["descanso", "motin"]:
			if muertos == 0: _mover_lealtad(c, id, float(de.get("limpio", 1)), "El capítulo terminó sin muertos")
			if _capitan_al_frente(s): _mover_lealtad(c, id, float(de.get("frente", 0)), "Nadie derribó más enemigos que el capitán")
	return c


# Lo que se anotó en este capítulo. Una partida guardada a mitad de un capítulo, de antes del
# historial, solo tenía cuánto se había movido cada uno (s.lealtad).
static func _anotado(s: Dictionary) -> Array:
	if s.has("motivos"): return s.motivos
	var out := []
	for id in s.get("lealtad", {}): out.append({"id": id, "n": s.lealtad[id], "por": "Lo que pasó en este capítulo"})
	return out


static func _anotar(s: Dictionary, hecho: Dictionary) -> void:
	if not s.has("motivos"): s["motivos"] = _anotado(s)
	s.motivos.append(hecho)


# (solo en las campañas que llevan la cuenta: en Lastre no queda nada anotado)
static func _anotar_muerte(s: Dictionary, u: Dictionary) -> void:
	if u.team in ["player", "rival"] and s.has("kind"): _anotar(s, {"murio": str(u.wakes.id) if u.has("wakes") else str(u.id)})


# Le cambia la lealtad hacia el capitán a cada tripulante vivo, según cambios (por id;
# resto: a todos los demás). El capitán no cuenta, ni salvo. por: el motivo, para el historial.
# En ev queda lo que se movió de verdad.
static func _sumar_lealtad(s: Dictionary, cambios: Dictionary, por: String, ev = null, salvo = null) -> void:
	if cambios.is_empty(): return
	var antes: Dictionary = loyalties(s) if ev != null else {}
	var quienes := []
	for u in s.units + s.get("arriba", []):
		if not u.team in ["player", "rival"] or not u.alive or u.has("cosa") or u.id == CAPITAN: continue
		if salvo != null and is_same(u, salvo): continue
		var n: float = float(cambios.get(u.id, cambios.get("resto", 0)))
		if n == 0.0: continue
		_anotar(s, {"id": u.id, "n": _entero(n), "por": por})
		quienes.append(str(u.id))
	if ev == null or quienes.is_empty(): return
	var luego := loyalties(s)
	for id in quienes:
		var n: float = float(luego.get(id, 0)) - float(antes.get(id, 0))
		if n != 0.0: ev.append({"t": "loyal", "id": id, "n": _entero(n)})


# Mueve a id en la cuenta c, sin pasarse de los extremos, y anota el motivo. Lo mismo varias
# veces seguidas es un solo renglón.
static func _mover_lealtad(c: Dictionary, id: String, n: float, por: String) -> void:
	var v = loyalty_by(id, c.lealtad)
	if v == null or n == 0.0: return
	n = clampf(float(v) + n, -LEAL_TOPE, LEAL_TOPE) - float(v)
	if n == 0.0: return
	c.lealtad[id] = _entero(float(c.lealtad.get(id, 0)) + n)
	if c.lealtad[id] == 0: c.lealtad.erase(id)
	if not c.porques.has(id): c.porques[id] = []
	var lista: Array = c.porques[id]
	if not lista.is_empty() and lista[-1].cap == c.cap and lista[-1].por == por:
		lista[-1].n = _entero(float(lista[-1].n) + n)
		lista[-1]["veces"] = int(lista[-1].get("veces", 1)) + 1
	else: lista.append({"cap": c.cap, "n": _entero(n), "por": por})


# Murió id: a quien le toca de cerca (duelo, en src/data/elenco.js) la confianza en el capitán
# se le va al piso, tenga la que tenga; y a quien lleva la cuenta de los muertos le pesa cada uno.
static func _llorar(c: Dictionary, id: String, nombre: String, aca: Array) -> void:
	var d = Data.ELENCO.get(id, {}).get("duelo")
	if d is Dictionary and d.has("queda"):
		var v = loyalty_by(str(d.who), c.lealtad)
		if v != null and v > d.queda: _mover_lealtad(c, str(d.who), float(d.queda) - float(v), "No le perdona la muerte de %s" % nombre)
	for otro in aca:
		if _lleva_lealtad(otro): _mover_lealtad(c, otro, float(Data.ELENCO[otro].lealtad.get("baja", 0)), "Murió %s" % nombre)


static func _acotar_lealtad(lealtad: Dictionary) -> void:
	for id in lealtad.keys():
		var v = loyalty_by(id, lealtad)
		if v == null: continue
		lealtad[id] = _entero(float(v) - float(loyalty_base(id)))
		if lealtad[id] == 0: lealtad.erase(id)


# El historial que trae un legado. Si es de antes de que se anotara, un solo renglón por
# tripulante, con lo que se había movido.
static func _porques_de(legado: Dictionary, lealtad: Dictionary) -> Dictionary:
	if legado.has("porques"): return legado.porques.duplicate(true)
	var out := {}
	for id in lealtad:
		if _lleva_lealtad(str(id)): out[id] = [{"cap": "", "n": lealtad[id], "por": LEAL_DE_ANTES}]
	return out


static func _capitan_al_frente(s: Dictionary) -> bool:
	if not _capitan_vivo(s) or upstairs(s, CAPITAN): return false
	var n: int = int(unit_by_id(s, CAPITAN).get("mato", 0))
	return n >= LEAL_FRENTE and s.units.all(func(u): return u.team != "player" or int(u.get("mato", 0)) <= n)


# Una partida guardada antes de que la lealtad se llevara así solo había anotado los duelos y
# lo del descanso: se rehace con lo que el legado sí cuenta (muertos, salas y capítulos).
static func _rehacer_lealtad(legado: Dictionary) -> void:
	if legado.has("leal"): return
	legado["leal"] = 1
	var c := {"cap": "", "lealtad": legado.get("lealtad", {}).duplicate(), "porques": {}}
	var muertos: Array = legado.get("caidos", []).filter(func(x): return not x.get("dormido", false))
	var salas: int = legado.get("salas", []).size()
	var limpias: int = maxi(0, ["nave1", "nave2", "cosecha", "tunel", "nave3"].find(str(legado.get("de", ""))) + 1 - salas - muertos.size())
	if str(legado.get("de", "")) == "nave3": limpias = maxi(0, limpias - 1)
	for id in legado.get("tripulacion", {}):
		if not _lleva_lealtad(str(id)): continue
		var de: Dictionary = Data.ELENCO[str(id)].lealtad
		_mover_lealtad(c, str(id), LEAL_SALA * salas + int(de.get("limpio", 1)) * limpias + int(de.get("baja", 0)) * muertos.size(), "")
	for x in muertos: _llorar(c, str(x.id), "", [])
	_acotar_lealtad(c.lealtad)
	legado["lealtad"] = c.lealtad


# Lo que pasa de un legado al siguiente sin que el capítulo del medio lo toque: quién está
# preso, las pruebas que juntó quien robó la tarjeta, si el capitán lo descubrió y lo que
# se decidió entonces. Los suministros no siguen: son para el capítulo que viene después
# del descanso, y ahí se gastan.
const LEGADO_QUE_SIGUE := ["presos", "pruebas", "descubierto", "tarjeta", "juicio", "intruso", "puertas_abiertas", "despensa", "rama", "grietas", "dichos", "antena", "bandos", "fichas", "relevos", "heladas", "cuaderno", "antesala", "salas_sueltas", "salas_mordidas", "fardos", "motin"]

# Cómo sigue un tripulante en el capítulo que viene (ver _heredar).
static func _ficha(u: Dictionary) -> Dictionary:
	var e := {"name": u.name, "cls": u.cls, "weapon": u.weapon, "maxhp": u.maxhp, "str": u.str, "skl": u.skl, "spd": u.spd, "def": u.def, "mov": u.mov}
	e.maxhp -= int(u.get("comida", 0))                # lo que comió de más es de este capítulo, no suyo
	if u.has("lvl"): e["lvl"] = u.lvl
	if u.get("debil", false): e["debil"] = true       # despertó de un deshielo corto: no se le pasa
	if u.has("xp"):
		e["xp"] = u.xp
		e["skills"] = u.skills.duplicate()
		e["picks"] = u.picks
		e["pend"] = u.pend
		if u.has("dejo"): e["dejo"] = u.dejo.duplicate()
	return e


# Lo que esta partida, ya terminada, le deja al capítulo que sigue (ver create_game): quién
# cayó (caidos, que se acumula de capítulo en capítulo), con qué oficio, nivel, números y
# habilidades sigue cada tripulante (tripulacion), si se perdió la sala de popa (perdida),
# qué salas se perdieron (salas) y el prestigio del capitán, que baja uno por cada sala que
# se da por perdida. Quien dormía en una cápsula que se rompió murió: es un caído más. Si
# la sala de relevo se pierde, los de las cunas frías quedan adentro: van a caidos con
# dormido: true (no están, pero se los puede ir a buscar), igual que quien quedó en una
# cápsula entera que no llegó a abrirse. lealtad lleva, por tripulante, cuánto se movió su
# lealtad hacia el capitán desde donde empezó, y porques, por qué (ver «la lealtad al capitán»).
static func legado(s: Dictionary) -> Dictionary:
	var antes: Dictionary = s.get("legado", {})
	var caidos: Array = antes.get("caidos", []).duplicate(true)
	var trip: Dictionary = antes.get("tripulacion", {}).duplicate(true)
	var cuenta := _cuenta_de_lealtad(s)
	var lealtad: Dictionary = cuenta.lealtad
	var ya := {}
	for c in caidos: ya[c.id] = true
	var listo: bool = s.flags.get("thawed", false)
	for u in s.units:
		if u.team == "enemy": continue
		if u.has("cosa"):
			if not (listo and u.alive and u.escaped) and u.has("wakes") and not ya.has(u.wakes.id):
				if u.alive: caidos.append({"id": u.wakes.id, "name": u.wakes.name, "dormido": true})
				else: caidos.append({"id": u.wakes.id, "name": u.wakes.name, "capsula": true})   # murió sin despertar
				ya[u.wakes.id] = true
			continue
		if not u.team in ["player", "rival"]: continue
		if not u.alive or u.get("ejecutado", false):
			if not ya.has(u.id):
				caidos.append({"id": u.id, "name": u.name})
				if str(u.cls) == "socorrista": caidos[-1]["relevo"] = true      # murió despierta desde el capítulo 2 (ver elenco.gd)
				if u.get("vacio", false):                       # su cuerpo sigue afuera (ver «el casco»)
					caidos[-1]["vacio"] = true
					caidos[-1]["como"] = str(u.get("como", "racha"))
			trip.erase(u.id)
			continue
		trip[u.id] = _ficha(u)
	if hace_falta_suplir(s): trip[str(s.stand.id)] = _ficha(_suplente(s))    # toma el puesto entre un capítulo y el otro
	for c in caidos:                              # quien murió ya no cuenta
		if not c.get("dormido", false):
			lealtad.erase(str(c.id))
			cuenta.porques.erase(str(c.id))
	var retirada: bool = s.result == "retreat"
	var salas: Array = antes.get("salas", []).duplicate()
	if retirada:
		salas.append(s.chapter)
		for d in s.get("sleepers", []):               # la sala se perdió con ellos adentro
			if not ya.has(d.id): caidos.append({"id": d.id, "name": d.name, "dormido": true})
	var out := {"v": 1, "de": s.chapter, "caidos": caidos, "tripulacion": trip, "salas": salas, "lealtad": lealtad, "leal": 1, "porques": cuenta.porques,
		"perdida": antes.get("perdida", false) or (retirada and s.get("kind") == "brecha"),
		"prestigio": int(antes.get("prestigio", 0)) - (1 if retirada else 0)}
	for k in LEGADO_QUE_SIGUE:                    # lo que viene de antes y sigue valiendo
		if antes.has(k): out[k] = _copia(antes[k])
	if s.has("cuaderno"): out["cuaderno"] = s.cuaderno.duplicate()
	if s.has("despensa"): out["despensa"] = int(s.despensa)
	if s.has("cuentas"):                          # lo que miran los logros (ver «lo que se cuenta aparte»)
		out["cuentas"] = s.cuentas.duplicate(true)
		out.cuentas["gano"] = s.result == "victory"
	if s.get("kind") == "descanso": _legar_descanso(s, out)
	elif s.get("kind") == "cosecha": _legar_cosecha(s, out)
	elif s.get("kind") == "tunel": _legar_tunel(s, out)
	elif s.get("kind") == "casco": _legar_casco(s, out)
	elif s.get("kind") == "helada": _legar_helada(s, out)
	elif s.get("kind") == "sacudida": _legar_sacudida(s, out)
	elif s.get("kind") == "motin": _legar_motin(s, out)
	return out
