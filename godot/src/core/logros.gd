extends RefCounted
# Los logros (src/data/logros.js): los de pasar cada capítulo, y maneras poco comunes de jugar un
# capítulo o la campaña entera. Cada uno tiene pasos que se cumplen en la misma partida, y no dan
# nada.
#
# Si uno está cumplido no se guarda aparte: sale de lo que la campaña ya recuerda, que es lo que
# cada capítulo le dejó al siguiente (el avance; ver main.gd y Game.legado). Muchos se ven antes, en
# plena partida (cumplido). Lo que se guarda, en ARCHIVO, son los que ya se consiguieron: esos no se
# pierden al empezar de nuevo.

const Data = preload("res://src/data/data.gd")
const Game = preload("res://src/core/game.gd")

const ARCHIVO := "user://logros.json"


# Los logros de una campaña.
static func de(campania: String) -> Array:
	return Data.LOGROS.filter(func(l): return str(l.campaign) == campania)


# Los de pasar los capítulos, en orden.
static func del_camino(campania: String) -> Array:
	return de(campania).filter(func(l): return str(l.steps[0].kind) == "pasar")


# ¿Ya se pasó la campaña? Recién ahí se dan pistas de los logros que faltan.
static func pasada(campania: String, ya: Dictionary) -> bool:
	var todos := del_camino(campania)
	return not todos.is_empty() and todos.all(func(l): return ya.has(str(l.id)))


# ¿Está cumplido, con lo que cada capítulo le dejó al siguiente?
#   legados   "1" es lo que dejó el primero
#   ids       los capítulos de la campaña, en orden
#   termina   la partida acaba de llegar a un final de la campaña
static func completo(logro: Dictionary, legados: Dictionary, ids: Array, termina: bool = false) -> bool:
	var ultimo := _ultimo(legados)
	if ultimo == 0 or (logro.get("corrido", false) and not de_corrido(legados, ultimo)): return false
	return logro.steps.all(func(p): return _hecho(p, logro, legados, ids, termina))


# El último capítulo que se terminó.
static func _ultimo(legados: Dictionary) -> int:
	var n := 0
	for k in legados: n = maxi(n, int(k))
	return n


# ¿La partida pasó por todos los capítulos, del primero al k? Una que empieza por el medio trae
# cosas que no pasaron.
static func de_corrido(legados: Dictionary, k: int) -> bool:
	return range(1, k + 1).all(func(i): return legados.get(str(i)) is Dictionary)


static func _hecho(p: Dictionary, logro: Dictionary, legados: Dictionary, ids: Array, termina: bool) -> bool:
	if str(p.kind) == "final":                              # los que tomaron un puesto siguen vivos
		var queda: Dictionary = legados[str(_ultimo(legados))].get("tripulacion", {})
		return termina and logro.steps.all(func(o): return not o.has("who") or queda.has(str(o.who)))
	var n: int = ids.find(str(p.chapter)) + 1
	var l = legados.get(str(n))
	if not (l is Dictionary): return false
	var cuentas: Dictionary = l.get("cuentas", {})
	match str(p.kind):
		"pasar": return true
		"cuenta": return _van(cuentas.get(str(p.que))) >= int(p.n) and (not p.get("gana", false) or cuentas.gano)
		"solo": return _solo_de(cuentas.get(str(p.que)), str(p.who))
		"puesto": return str(l.get("tripulacion", {}).get(p.who, {}).get("cls", "")) == str(p.cls)
		"comida": return int(l.get("despensa", 0)) >= int(p.n)
		"cajas":
			var hay := 0
			for k in l.get("suministros", {}): hay += int(l.suministros[k])
			return hay >= int(p.n)
		"registros": return l.get("pruebas", []).size() >= int(p.n) and not l.get("descubierto", false)
		"choque": return int(l.get("choques", 0)) in range(1, int(p.n) + 1)
		"columnas": return l.has("choques") and not cuentas.is_empty() and int(cuentas.get("rotas", 0)) == 0
		"carnada": return l.has("choques") and _solo_de(cuentas.get("carnada"), "propia")
		"remates": return _remato_solo(cuentas, str(p.who)) and l.get("tripulacion", {}).has(p.who)
		"quietos": return cuentas.get("gano", false) and _quietos(p, cuentas)
		"capsulas":                                         # se mira cómo está hoy cada uno de los que dormían
			var hoy: Dictionary = legados[str(_ultimo(legados))]
			return p.who.all(func(id): return _como_duerme(str(id), hoy) == "desperto")
		"ayuno":
			for k in range(ids.find(str(p.desde)) + 1, n + 1):
				if not legados.get(str(k), {}).has("cuentas") or int(legados[str(k)].cuentas.get("raciones", 0)) > 0: return false
			return int(l.get("despensa", 0)) >= int(p.n)
		"decide": return p.es.has(_valor(l, str(p.clave)))
		"gana": return l.has("motin") and _gano_con(p, l.motin)
		"deriva": return _a_la_deriva(p, legados.get(str(n - 1)), legados.get("1")) >= int(p.n)      # esto y lo que sigue, con quiénes se llega
		"duelo": return _ademas_de(p.who, legados.get(str(n - 1)), p.mira) == 0
		"hermanos", "bando": return l.has("motin") and _en_la_mesa(p, l)
	return false


# Lo que se contó: un número o, si es por persona, el de quien más lleva.
static func _van(cuenta) -> int:
	if cuenta is Dictionary: return cuenta.values().reduce(func(a, b): return maxi(a, int(b)), 0)
	return int(cuenta) if cuenta != null else 0


# ¿Se contó algo, y todo de who?
static func _solo_de(cuenta, who: String) -> bool:
	return cuenta is Dictionary and cuenta.keys().map(func(k): return str(k)) == [who]


# ¿Siguen congelados? Con enteros, además, sin que se haya roto ninguno.
static func _quietos(p: Dictionary, cuentas: Dictionary) -> bool:
	return int(cuentas.get("despiertos", 0)) == 0 and (not p.get("enteros", false) or int(cuentas.get("quebrados", 0)) == 0)


static func _remato_solo(cuentas: Dictionary, who: String) -> bool:
	return cuentas.get("gano", false) and _solo_de(cuentas.get("remates"), who)


# Lo que dice el legado en esa clave, que puede ser de adentro de otra ("dichos.radio").
static func _valor(l: Dictionary, clave: String) -> String:
	var v = l
	for k in clave.split("."): v = v.get(k) if v is Dictionary else null
	return str(v) if v != null else ""


# --- los que dormían ---

# Cómo está uno de los que empezaron la campaña dormidos: "duerme", "murio" (sin despertar) o "desperto"
# (haya pasado lo que haya pasado después).
static func _como_duerme(id: String, l: Dictionary) -> String:
	for c in l.get("caidos", []):
		if str(c.id) == id: return "duerme" if c.get("dormido", false) else ("murio" if c.has("capsula") else "desperto")
	var esta: bool = l.get("tripulacion", {}).has(id) or l.get("presos", []).any(func(p): return str(p.id) == id)
	return "desperto" if esta else "duerme"


# --- los que se deciden en la mesa del capítulo 9 ---

# ¿Se cumplió p, según lo que dejó el capítulo?
static func _en_la_mesa(p: Dictionary, l: Dictionary) -> bool:
	var m: Dictionary = l.motin
	if str(p.kind) == "hermanos":
		return m.reparto.get(p.who[0], "") != m.reparto.get(p.who[1], "") and p.who.all(func(id):
			return m.reparto.has(id) and not m.cayeron.has(id) and not l.caidos.any(func(c): return str(c.id) == str(id) and not c.get("ejecutado", false)))
	return _todos_con(p, m.reparto, str(m.manda), str(m.respuesta))


# ¿Van todos con p.who, y son los que pide? reparto: por tripulante, "mision" (con quien manda) o "planeta".
static func _todos_con(p: Dictionary, reparto: Dictionary, manda: String, respuesta: String) -> bool:
	if manda != "quiroga" or reparto.get("ibarra", "") != "planeta" or (p.get("calla", false) and respuesta == "verdad"): return false
	var suyo := "mision" if str(p.who) == "quiroga" else "planeta"
	var con: Array = reparto.keys().filter(func(id): return not str(id) in ["quiroga", "ibarra"])
	return con.size() >= int(p.n) and con.all(func(id): return reparto[id] == suyo)


# ¿Se jugó de ese lado, con p.quien al frente, y ganó? Si a quien se levanta no lo sigue nadie, no se
# pelea: se abre igual, y el que manda no perdió.
static func _gano_con(p: Dictionary, m: Dictionary) -> bool:
	var al_frente := str(m.manda if str(p.bando) == "mision" else m.contra)
	return str(m.bando) == str(p.bando) and al_frente == str(p.quien) and (str(m.gana) == str(p.bando) or (str(p.bando) == "mision" and str(m.modo) == "hablar"))


# --- con quiénes se llega ---

# Cuántos quedaron a la deriva hasta ahí, o -1 si no son todos: a alguno lo mató otra cosa, cayó quien
# tenía que quedar, o Noemí pasó el primer capítulo (sin que ella caiga, a Amparo no la despierta nadie
# antes del casco).
static func _a_la_deriva(p: Dictionary, l, uno) -> int:
	if not (l is Dictionary): return -1
	var van := 0
	for c in l.get("caidos", []):
		if c.get("dormido", false) and not c.get("vacio", false): continue      # no murió: sigue en su cápsula
		if str(c.id) == str(p.who) or not (c.get("vacio", false) or c.get("ejecutado", false)): return -1
		van += 1
	if uno is Dictionary and not uno.get("caidos", []).any(func(c): return str(c.id) == "noemi"): return -1
	return van


# Cuántos siguen vivos además de esos, según lo que dejó un capítulo, o -1 si alguno de ellos ya no está.
# mira: quien está a bordo sin pelear mientras viva otro (mira.de); hasta ahí, el legado no lo nombra.
static func _ademas_de(quienes: Array, l, mira: Dictionary) -> int:
	if not (l is Dictionary): return -1
	var estan := {}
	for id in l.get("tripulacion", {}): estan[str(id)] = true
	for p in l.get("presos", []): estan[str(p.id)] = true       # desde el calabozo también se sienta a la mesa
	if estan.has(str(mira.de)) and not l.get("caidos", []).any(func(c): return str(c.id) == str(mira.id)): estan[str(mira.id)] = true
	if not quienes.all(func(id): return estan.has(str(id))): return -1
	return estan.size() - quienes.size()


# --- en plena partida ---

# ¿Lo que pide un logro de un solo paso se acaba de cumplir en el capítulo que se está jugando?
# s es la partida; capitulo, su id. Los de varios pasos se completan al terminar un capítulo.
static func cumplido(logro: Dictionary, capitulo: String, s: Dictionary) -> bool:
	if logro.steps.size() != 1 or str(logro.steps[0].chapter) != capitulo: return false
	var p: Dictionary = logro.steps[0]
	var cuentas: Dictionary = s.get("cuentas", {})
	match str(p.kind):
		"cuenta": return _van(cuentas.get(str(p.que))) >= int(p.n) and (not p.get("gana", false) or s.result == "victory")
		"solo": return _solo_de(cuentas.get(str(p.que)), str(p.who))
		"comida": return Game.food_of(s) >= int(p.n)
		"cajas": return Game.supplies_total(s) >= int(p.n)
		"choque": return _cayo(s) and int(s.mayor.get("choques", 0)) in range(1, int(p.n) + 1)
		"columnas": return _cayo(s) and int(cuentas.get("rotas", 0)) == 0
		"carnada": return _cayo(s) and _solo_de(cuentas.get("carnada"), "propia")
		"deriva":
			var queda: Array = s.units.filter(func(u): return u.team == "player" and u.alive and not u.has("cosa")).map(func(u): return str(u.id))
			return s.get("cuerpos", []).size() >= int(p.n) and queda == [str(p.who)]
		"duelo": return Game.face_off(s, p.who)
		"capsulas":                                         # y que sea una partida de corrido lo mira main.gd
			if not s.has("legado") or s.cunas.any(func(c): return int(c.fase) < 2): return false
			var hoy: Dictionary = Game.legado(s)
			return p.who.all(func(id): return _como_duerme(str(id), hoy) == "desperto")
		"remates":
			return s.result == "victory" and _solo_de(cuentas.get("remates"), str(p.who)) and s.units.any(func(u): return str(u.id) == str(p.who) and u.alive)
		"quietos": return s.result == "victory" and _quietos(p, cuentas)
		"bando": return s.parte == "motin" and _todos_con(p, _reparto(s), str(s.manda), str(s.decisiones.get("respuesta", "")))
		"hermanos": return s.result == "victory" and s.has("cayeron") and _en_la_mesa(p, Game.legado(s))
	return false


# ¿Cayó el perforador mayor, antes de tirar la puerta de la bodega?
static func _cayo(s: Dictionary) -> bool:
	return Game.fell(s) and not s.has("apertura")


static func _reparto(s: Dictionary) -> Dictionary:
	var out := {}
	for id in s.reparto: out[id] = s.reparto[id].lado
	return out


# ---------- lo que ya se consiguió ----------

static func conseguidos() -> Dictionary:
	if FileAccess.file_exists(ARCHIVO):
		var d = JSON.parse_string(FileAccess.get_file_as_string(ARCHIVO))
		if d is Dictionary and d.get("logros") is Dictionary: return d.logros
	return {}


# Anota un logro, y cómo fue (ver _como_va en main.gd; {} si no se sabe). true si es la primera vez que
# se consigue.
static func conseguir(id: String, como: Dictionary = {}) -> bool:
	var ya := conseguidos()
	if ya.has(id): return false
	ya[id] = como
	var f := FileAccess.open(ARCHIVO, FileAccess.WRITE)
	if f != null:                                           # sin dónde guardar, vale solo por esta vez
		f.store_string(JSON.stringify({"v": 1, "logros": ya}))
		f.close()
	return true
