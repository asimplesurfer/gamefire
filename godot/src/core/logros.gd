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
# con los cuerpos que ya hay a la deriva y los que hacen falta, mientras se pueda; de_mas,
# cuántos siguen vivos además de los dos que se tienen que enfrentar; y va, para los demás,
# cómo viene, ya dicho ("" si no hay qué decir).
static func estado(logro: Dictionary, legados: Dictionary, ids: Array, termina: bool = false) -> Dictionary:
	var ultimo := 0                                         # el último capítulo que se terminó
	for k in legados: ultimo = maxi(ultimo, int(k))
	var pasos := []
	var cuenta = null
	var choques = null
	var deriva = null
	var de_mas = null
	var va := ""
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
		if str(p.kind) in ["hermanos", "bando"]:            # y esto, al romperse la mesa; hasta ahí, con quiénes se llega
			if l is Dictionary and l.has("motin"):
				pasos.append("hecho" if _al_final(p, l) else "perdido")
				if pasos[-1] == "perdido": va = "En la partida en curso, " + _como_termino(p, l) + ". Se puede volver a jugar ese capítulo desde el título."
			else:
				var antes = legados.get(str(mini(ultimo, n - 1)))
				pasos.append("falta" if not (antes is Dictionary) or _se_puede(p, antes) else "perdido")
				if antes is Dictionary and pasos[-1] == "falta": va = _quien_confia(p, antes)
			continue
		if str(p.kind) == "capsulas":                       # se mira cómo está hoy cada uno de los que dormían
			var hoy = legados.get(str(ultimo))
			if not (hoy is Dictionary):
				pasos.append("falta")
			elif not de_corrido(legados, ultimo):
				pasos.append("falta")
				va = "La partida en curso no pasó por todos los capítulos, así que no cuenta."
			else:
				var mal: Array = p.who.filter(func(id): return _como_duerme(str(id), hoy) == "murio")
				var duermen: Array = p.who.filter(func(id): return _como_duerme(str(id), hoy) == "duerme")
				pasos.append("hecho" if mal.is_empty() and duermen.is_empty() else ("perdido" if not mal.is_empty() or ultimo >= n else "falta"))
				if not mal.is_empty(): va = "En la partida en curso, %s sin despertar." % _quienes(mal, "murió", "murieron")
				elif ultimo >= n and not duermen.is_empty(): va = "En la partida en curso, %s en la cubierta de carga." % _quienes(duermen, "quedó durmiendo", "quedaron durmiendo")
				elif not duermen.is_empty(): va = "En la partida en curso todavía %s." % _quienes(duermen, "duerme", "duermen", true)
			continue
		if str(p.kind) == "cunas":                          # y esto, con cuántos llegan dormidos
			var antes = legados.get(str(mini(ultimo, n - 1)))
			var duermen: Array = p.who.filter(func(id): return _como_duerme(str(id), antes) == "duerme") if antes is Dictionary else p.who
			if l is Dictionary and l.get("cuentas", {}).has("cunas"):
				var van: int = int(l.cuentas.cunas)
				pasos.append("hecho" if van >= int(p.n) else "perdido")
				if van < int(p.n): va = "En la partida en curso despertaron ahí %d de %d.%s" % [van, int(p.n), " Se puede volver a jugar ese capítulo desde el título." if duermen.size() >= int(p.n) else ""]
			else:
				pasos.append("perdido" if duermen.size() < int(p.n) else "falta")
				if antes is Dictionary and ultimo < n:
					va = "En la partida en curso %s%s." % ["todavía " if pasos[-1] == "falta" else "ya solo ", _quienes(duermen, "duerme", "duermen", true) if not duermen.is_empty() else "no duerme nadie"]
			continue
		if not (l is Dictionary):
			pasos.append("perdido" if ultimo > n else "falta")
			continue
		if DE_UN_CAPITULO.has(str(p.kind)):
			if not l.has("cuentas"):                        # lo dejó una versión anterior, que no lo contaba
				pasos.append("falta")
				continue
			var mal := _le_falto(p, l)
			pasos.append("hecho" if mal == "" else "perdido")
			if mal != "": va = "En la partida en curso, %s. Se puede volver a jugar ese capítulo desde el título." % mal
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
	return {"pasos": pasos, "hechos": pasos.count("hecho"), "perdido": pasos.has("perdido"), "cuenta": cuenta, "choques": choques, "deriva": deriva, "de_mas": de_mas, "va": va}


# Los que se deciden con lo que el capítulo fue contando (ver «lo que se cuenta aparte», en game.gd).
const DE_UN_CAPITULO := ["remates", "aplasta", "columnas", "quietos", "carga"]

# Qué le faltó al capítulo que dejó l para cumplir con p, o "" si se cumplió.
static func _le_falto(p: Dictionary, l: Dictionary) -> String:
	var c: Dictionary = l.cuentas
	match str(p.kind):
		"remates":
			if not c.gano: return "la sala se perdió"
			if not l.get("tripulacion", {}).has(p.who): return "Nico no salió vivo"
			var n := _de_los_demas(c, str(p.who))
			if n > 0: return "los demás derribaron a %d en su turno" % n
			return "" if c.get("remates", {}).has(p.who) else "Nico no derribó a nadie"
		"aplasta":
			var n: int = int(c.get("arrollados", 0))
			return "" if n >= int(p.n) else ("el perforador mayor no aplastó a ninguno" if n == 0 else "el perforador mayor aplastó a %d" % n)
		"columnas":
			if not l.has("choques"): return "el perforador mayor no cayó"
			var n: int = int(c.get("rotas", 0))
			return "" if n == 0 else ("rompió una columna" if n == 1 else "rompió %d columnas" % n)
		"quietos":
			var n: int = int(c.get("despiertos", 0))
			if n > 0: return "se despertó uno" if n == 1 else "se despertaron %d" % n
			return "" if c.gano else "no se salió del depósito"
		"carga":
			var n: int = int(c.get("de_carga", 0))
			return "" if n >= int(p.n) else ("ninguna sala se fue con enemigos adentro" if n == 0 else "la sala más cargada se llevó a %d" % n)
	return ""


# A cuántos derribaron en su turno los demás, además de who.
static func _de_los_demas(cuentas: Dictionary, who: String) -> int:
	var n := 0
	for id in cuentas.get("remates", {}): if str(id) != who: n += int(cuentas.remates[id])
	return n


# --- los que dormían ---

# ¿La partida pasó por todos los capítulos, del primero al k? Una que empieza por el medio trae
# despiertos a los que no despertó nadie.
static func de_corrido(legados: Dictionary, k: int) -> bool:
	return range(1, k + 1).all(func(i): return legados.get(str(i)) is Dictionary)


# Cómo está uno de los que empezaron la campaña dormidos: "duerme", "murio" (sin despertar) o "desperto"
# (haya pasado lo que haya pasado después).
static func _como_duerme(id: String, l: Dictionary) -> String:
	for c in l.get("caidos", []):
		if str(c.id) == id: return "duerme" if c.get("dormido", false) else ("murio" if c.has("capsula") else "desperto")
	var esta: bool = l.get("tripulacion", {}).has(id) or l.get("presos", []).any(func(p): return str(p.id) == id)
	return "desperto" if esta else "duerme"


# "Dante duerme", "Dante y Robles duermen"; al_reves: "duermen Dante y Robles".
static func _quienes(ids: Array, uno: String, varios: String, al_reves: bool = false) -> String:
	var n: Array = ids.map(func(id): return str(id).capitalize())
	var juntos: String = n[0] if n.size() == 1 else ", ".join(n.slice(0, -1)) + " y " + n[-1]
	var que := uno if n.size() == 1 else varios
	return "%s %s" % ([que, juntos] if al_reves else [juntos, que])


# --- los que se deciden en la mesa del capítulo 9 ---

# ¿Se cumplió p, según lo que dejó el capítulo?
static func _al_final(p: Dictionary, l: Dictionary) -> bool:
	var m: Dictionary = l.motin
	if str(p.kind) == "hermanos":
		return m.reparto.get(p.who[0], "") != m.reparto.get(p.who[1], "") and p.who.all(func(id):
			return m.reparto.has(id) and not m.cayeron.has(id) and not l.caidos.any(func(c): return str(c.id) == str(id) and not c.get("ejecutado", false)))
	return _todos_con(p, m.reparto, str(m.manda), str(m.respuesta))


# Por qué no fue, según cómo terminó.
static func _como_termino(p: Dictionary, l: Dictionary) -> String:
	var m: Dictionary = l.motin
	if str(p.kind) == "hermanos":
		if m.reparto.get(p.who[0], "") == m.reparto.get(p.who[1], ""): return "los dos pelearon del mismo lado"
		var caen: Array = p.who.filter(func(id): return m.cayeron.has(id) or l.caidos.any(func(c): return str(c.id) == str(id))).map(func(id): return str(id).capitalize())
		return "cayó " + caen[0] if caen.size() == 1 else "cayeron los dos"
	if p.get("calla", false) and str(m.respuesta) == "verdad": return "el capitán dijo la verdad"
	var van := [0, 0]
	for id in m.reparto:
		if not str(id) in ["quiroga", "ibarra"]: van[0 if m.reparto[id] == "mision" else 1] += 1
	return "con Quiroga fueron %d y con Ibarra, %d" % van


# ¿Van todos con p.who, y son los que pide? reparto: por tripulante, "mision" (con quien manda) o "planeta".
static func _todos_con(p: Dictionary, reparto: Dictionary, manda: String, respuesta: String) -> bool:
	if manda != "quiroga" or reparto.get("ibarra", "") != "planeta" or (p.get("calla", false) and respuesta == "verdad"): return false
	var suyo := "mision" if str(p.who) == "quiroga" else "planeta"
	var con: Array = reparto.keys().filter(func(id): return not str(id) in ["quiroga", "ibarra"])
	return con.size() >= int(p.n) and con.all(func(id): return reparto[id] == suyo)


# ¿Todavía puede darse, con los que quedan?
static func _se_puede(p: Dictionary, l: Dictionary) -> bool:
	var murio := func(id): return l.get("caidos", []).any(func(c): return str(c.id) == str(id) and not c.get("dormido", false))
	if str(p.kind) == "hermanos": return not p.who.any(murio)
	if murio.call("quiroga") or murio.call("ibarra"): return false
	var quedan := 0
	for id in Data.ELENCO:                                  # Vera solo cuenta si tomó el puesto de Clara
		if not Data.ELENCO[id].has("lealtad") or str(id) == "ibarra" or murio.call(id): continue
		if str(id) != "vera" or murio.call("clara"): quedan += 1
	return quedan >= int(p.n)


# Cómo viene la confianza en el capitán de los que importan para p.
static func _quien_confia(p: Dictionary, l: Dictionary) -> String:
	var como := func(id): return _confia(id, l)
	if str(p.kind) == "hermanos":
		var dicho: Array = p.who.map(func(id):
			if not l.get("tripulacion", {}).has(id): return "%s todavía duerme" % str(id).capitalize()
			return "%s %s" % [str(id).capitalize(), ["desconfía del capitán", "duda del capitán", "confía en el capitán"][como.call(id) + 1]])
		return "En la partida en curso, %s y %s." % dicho
	var n := [0, 0, 0]
	for id in l.get("tripulacion", {}):
		if not str(id) in ["quiroga", "ibarra"] and Data.ELENCO.get(str(id), {}).has("lealtad"): n[como.call(str(id)) + 1] += 1
	return "En la partida en curso, además de Ibarra: %d confían en el capitán, %d desconfían y %d dudan." % [n[2], n[0], n[1]]


# 1 si confía en el capitán, -1 si desconfía y 0 si duda: lo mismo que pesa en la mesa (ver split_if).
static func _confia(id: String, l: Dictionary) -> int:
	var n = Game.loyalty_by(id, l.get("lealtad", {}))
	return 0 if n == null else (1 if n >= 1 else (-1 if n <= -1 else 0))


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
		"aplasta": return int(s.get("cuentas", {}).get("arrollados", 0)) >= int(p.n)
		"columnas": return Game.fell(s) and not s.has("apertura") and not s.columnas.any(func(c): return c.get("rota", false))
		"carga": return int(s.get("cuentas", {}).get("de_carga", 0)) >= int(p.n)
		"cunas": return int(s.get("cuentas", {}).get("cunas", 0)) >= int(p.n)
		"capsulas":                                         # y que sea una partida de corrido lo mira main.gd
			if not s.has("legado") or s.cunas.any(func(c): return int(c.fase) < 2): return false
			var hoy: Dictionary = Game.legado(s)
			return p.who.all(func(id): return _como_duerme(str(id), hoy) == "desperto")
		"remates", "quietos": return s.result == "victory" and s.has("cuentas") and _le_falto(p, Game.legado(s)) == ""
		"bando": return s.parte == "motin" and _todos_con(p, _reparto(s), str(s.manda), str(s.decisiones.get("respuesta", "")))
		"hermanos": return s.result == "victory" and s.has("cayeron") and _al_final(p, Game.legado(s))
	return false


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
