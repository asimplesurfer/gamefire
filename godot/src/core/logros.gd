extends RefCounted
# Los logros (src/data/logros.js): maneras poco comunes de jugar una campaña o un capítulo.
# Cada uno tiene pasos que se cumplen en la misma partida, y no dan nada.
#
# Cómo va cada uno no se guarda aparte: sale de lo que la campaña ya recuerda, que es lo que
# cada capítulo le dejó al siguiente (el avance; ver main.gd y Game.legado). Así, si se vuelve
# a jugar un capítulo, los pasos quedan como los deje esa partida. Lo que se guarda, en
# ARCHIVO, son los que ya se consiguieron: esos no se pierden al empezar de nuevo.

const Data = preload("res://src/data/data.gd")
const Game = preload("res://src/core/game.gd")

const ARCHIVO := "user://logros.json"


# Los logros de una campaña.
static func de(campania: String) -> Array:
	return Data.LOGROS.filter(func(l): return str(l.campaign) == campania)


# Cómo va un logro en la partida en curso.
#   legados   lo que cada capítulo le dejó al siguiente: "1" es lo que dejó el primero
#   ids       los capítulos de la campaña, en orden
#   termina   la partida acaba de llegar a un final de la campaña
# Devuelve { pasos: [por cada uno "hecho", "falta" o "perdido"], hechos, perdido, cuenta,
# choques }: perdido es que en esta partida ya no se puede; cuenta, las cajas que se salvaron
# y las que hacían falta, si uno de los pasos es ese y su capítulo ya se jugó (si no, null);
# choques, lo mismo con las veces que se estrelló el perforador mayor (0: no cayó); deriva,
# con los cuerpos que ya hay a la deriva y los que hacen falta, mientras se pueda; y de_mas,
# cuántos siguen vivos además de los dos que se tienen que enfrentar.
static func estado(logro: Dictionary, legados: Dictionary, ids: Array, termina: bool = false) -> Dictionary:
	var ultimo := 0                                         # el último capítulo que se terminó
	for k in legados: ultimo = maxi(ultimo, int(k))
	var pasos := []
	var cuenta = null
	var choques = null
	var deriva = null
	var de_mas = null
	var vivos := true                                       # los que tomaron un puesto siguen vivos
	for p in logro.steps:
		if str(p.kind) == "final":
			var antes: bool = pasos.all(func(x): return x == "hecho")
			pasos.append("hecho" if termina and antes and vivos else ("perdido" if termina or not vivos or pasos.has("perdido") else "falta"))
			continue
		var n: int = ids.find(str(p.chapter)) + 1
		var l = legados.get(str(n))
		if str(p.kind) == "deriva":                         # se decide con lo que dejaron los capítulos de antes
			var van := _a_la_deriva(p, legados, mini(ultimo, n - 1))
			if van < 0: pasos.append("perdido")
			else:
				pasos.append(("hecho" if van >= int(p.n) else "perdido") if ultimo >= n else "falta")
				if ultimo > 0: deriva = [van, int(p.n)]
			continue
		if str(p.kind) == "duelo":                          # y esto, con quiénes llegan a ese capítulo
			if n < 1:
				pasos.append("falta")
				continue
			var k: int = mini(ultimo, n - 1)
			var van := _ademas_de(p.who, legados.get(str(k)), p.mira if k > ids.find(str(p.mira.desde)) else {})
			if van < 0: pasos.append("perdido")
			elif ultimo < n - 1: pasos.append("falta")
			else: pasos.append("perdido" if van > 0 else ("hecho" if ultimo >= n else "falta"))
			if van > 0: de_mas = van
			continue
		if not (l is Dictionary):
			pasos.append("perdido" if ultimo > n else "falta")
			continue
		if str(p.kind) == "comida":
			cuenta = [int(l.get("despensa", 0)), int(p.n)]
			pasos.append("hecho" if cuenta[0] >= cuenta[1] else "perdido")
			continue
		if str(p.kind) == "choque":
			choques = int(l.get("choques", 0))
			pasos.append("hecho" if choques > 0 and choques <= int(p.n) else "perdido")
			continue
		var tomo: bool = str(l.get("tripulacion", {}).get(p.who, {}).get("cls", "")) == str(p.cls)
		pasos.append("hecho" if tomo else "perdido")
		if tomo and not legados[str(ultimo)].get("tripulacion", {}).has(p.who): vivos = false
	return {"pasos": pasos, "hechos": pasos.count("hecho"), "perdido": pasos.has("perdido"), "cuenta": cuenta, "choques": choques, "deriva": deriva, "de_mas": de_mas}


# Cuántos quedaron a la deriva hasta el capítulo k, o -1 si ya no pueden ser todos: a alguno lo
# mató otra cosa, cayó quien tenía que quedar, o Noemí pasó el primer capítulo (sin que ella
# caiga, a Amparo no la despierta nadie antes del casco).
static func _a_la_deriva(p: Dictionary, legados: Dictionary, k: int) -> int:
	var l = legados.get(str(k))
	if not (l is Dictionary): return 0
	var van := 0
	for c in l.get("caidos", []):
		if c.get("dormido", false) and not c.get("vacio", false): continue      # no murió: sigue en su cápsula
		if str(c.id) == str(p.who) or not (c.get("vacio", false) or c.get("ejecutado", false)): return -1
		van += 1
	var uno = legados.get("1")
	if uno is Dictionary and not uno.get("caidos", []).any(func(c): return str(c.id) == "noemi"): return -1
	return van


# Cuántos siguen vivos además de esos, según lo que dejó un capítulo, o -1 si alguno de ellos ya no está.
# mira: quien está a bordo sin pelear mientras viva otro (mira.de); hasta ahí, el legado no lo nombra.
static func _ademas_de(quienes: Array, l, mira: Dictionary) -> int:
	if not (l is Dictionary): return 0
	var estan := {}
	for id in l.get("tripulacion", {}): estan[str(id)] = true
	for p in l.get("presos", []): estan[str(p.id)] = true       # desde el calabozo también se sienta a la mesa
	if not mira.is_empty() and estan.has(str(mira.de)) and not l.get("caidos", []).any(func(c): return str(c.id) == str(mira.id)): estan[str(mira.id)] = true
	if not quienes.all(func(id): return estan.has(str(id))): return -1
	return estan.size() - quienes.size()


# ¿Lo que pide un logro de un solo paso se acaba de cumplir en el capítulo que se está jugando?
# s es la partida; capitulo, su id. Los de varios pasos se completan al terminar un capítulo.
static func cumplido(logro: Dictionary, capitulo: String, s: Dictionary) -> bool:
	if logro.steps.size() != 1 or str(logro.steps[0].chapter) != capitulo: return false
	var p: Dictionary = logro.steps[0]
	match str(p.kind):
		"comida": return Game.food_of(s) >= int(p.n)
		"choque": return Game.fell(s) and not s.has("apertura") and int(s.mayor.get("choques", 0)) in range(1, int(p.n) + 1)
		"deriva":
			var queda: Array = s.units.filter(func(u): return u.team == "player" and u.alive).map(func(u): return str(u.id))
			return s.get("cuerpos", []).size() >= int(p.n) and queda == [str(p.who)]
		"duelo": return Game.face_off(s, p.who)
	return false


# ---------- lo que ya se consiguió ----------

static func conseguidos() -> Dictionary:
	if FileAccess.file_exists(ARCHIVO):
		var d = JSON.parse_string(FileAccess.get_file_as_string(ARCHIVO))
		if d is Dictionary and d.get("logros") is Dictionary: return d.logros
	return {}


# Anota un logro. true si es la primera vez que se consigue.
static func conseguir(id: String) -> bool:
	var ya := conseguidos()
	if ya.has(id): return false
	ya[id] = {"cuando": Time.get_date_string_from_system()}
	var f := FileAccess.open(ARCHIVO, FileAccess.WRITE)
	if f != null:                                           # sin dónde guardar, vale solo por esta vez
		f.store_string(JSON.stringify({"v": 1, "logros": ya}))
		f.close()
	return true
