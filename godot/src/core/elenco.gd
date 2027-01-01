extends RefCounted
# Los elencos guardados: la tripulación que dejó un capítulo, para volver a usarla en
# cualquier otro sin pasar por la campaña.
#
# Un elenco es el legado de un capítulo terminado (ver Game.legado), tal como quedó: quiénes
# siguen, con qué nivel, números, habilidades y lealtad, y qué salas se perdieron. No cambia
# al usarlo. para() lo acomoda al capítulo que se quiera jugar, como si la campaña hubiera
# pasado por ahí:
#   el capítulo que sigue al que lo dejó   entra tal cual
#   uno posterior     se suman, con el nivel de esa altura, quienes ya tendrían que estar
#                     despiertos y todavía no habían aparecido cuando se guardó
#   uno anterior      se olvida lo que todavía no pasó (salas perdidas, presos, decisiones).
#                     Quien murió no vuelve, salvo en el capítulo 1, donde empiezan los seis.
#                     En el 1 y el 2, quienes duermen siguen dormidos: lo aprendido queda en
#                     legado.fichas y lo recuperan cuando alguien los despierta. Lo mismo con
#                     los tres del relevo, hasta el 7 (salvo Amparo, si se la despertó en el 2
#                     para que tomara el puesto de la médica).
#
# Jugar con un elenco no toca la campaña: main.gd lleva aparte sus partidas y su avance.

const Data = preload("res://src/data/data.gd")
const Game = preload("res://src/core/game.gd")

const ARCHIVO := "user://elencos.v1.json"
const DORMITORIO := 1                           # el capítulo donde despiertan los primeros, desde 0
const TUNEL := 3                                # donde despierta quien haya quedado en sus cunas
const CARGA := 6                                # y donde despiertan los del relevo (ver Game.RELEVO)
# en qué capítulo aparece cada cosa del legado: antes de ese, todavía no pasó
const DESDE := {"cuaderno": 1, "despensa": 2, "rama": 2, "grietas": 3, "pruebas": 4, "descubierto": 4, "tarjeta": 4, "juicio": 4,
	"intruso": 4, "puertas_abiertas": 4, "presos": 4, "dichos": 5, "antena": 5, "bandos": 5, "relevos": 6, "heladas": 6,
	"salas_sueltas": 7, "salas_mordidas": 7, "fardos": 7, "sello": 7}


# Con qué arranca el capítulo n (desde 0) si se juega con ese elenco. datos: los capítulos de
# la campaña, en orden.
static func para(legado: Dictionary, n: int, datos: Array) -> Dictionary:
	var l: Dictionary = legado.duplicate(true)
	if not l.has("leal"): Game._rehacer_lealtad(l)
	for k in ["caidos", "salas"]:
		if not l.has(k): l[k] = []
	if not l.has("tripulacion"): l["tripulacion"] = {}
	var ids: Array = datos.map(func(d): return str(d.id))
	var sigue: int = ids.find(str(l.get("de", ""))) + 1         # el capítulo para el que quedó escrito
	if n == sigue: return l
	l["de"] = ids[n - 1] if n > 0 else ""
	for k in ["suministros", "choques", "grietas_casco"]: l.erase(k)      # eran para el capítulo de al lado
	if n < sigue: _volver(l, n, datos, ids)
	else: _completar(l, n, datos, sigue)
	return l


# Quiénes son de la tripulación en ese capítulo si se lo juega sin partida anterior: id -> ficha.
static func _de_entrada(chapter: Dictionary) -> Dictionary:
	var out := {}
	var s: Dictionary = Game.create_game(chapter, 1)
	for u in s.units + s.get("arriba", []):
		if u.team == "player" and not u.has("cosa"): out[str(u.id)] = Game._ficha(u)
	return out


static func _volver(l: Dictionary, n: int, datos: Array, ids: Array) -> void:
	l.salas = l.salas.filter(func(c): return ids.find(str(c)) < n)
	l["perdida"] = l.salas.has(ids[0])
	l["prestigio"] = -l.salas.size()
	if DESDE.presos >= n:
		for p in l.get("presos", []):
			if not p.get("datos", {}).is_empty(): l.tripulacion[str(p.id)] = p.datos
	for k in DESDE:
		if DESDE[k] >= n: l.erase(k)
	if not l.has("fichas"): l["fichas"] = {}
	if n <= CARGA:                                # los del relevo siguen dormidos
		for id in Game.RELEVO:
			if l.tripulacion.has(id):
				if n > DORMITORIO and str(l.tripulacion[id].get("cls", "")) == "socorrista": continue
				l.fichas[id] = l.tripulacion[id]
			l.tripulacion.erase(id)
		l.caidos = l.caidos.filter(func(c): return not Game.RELEVO.has(str(c.id)) or c.get("dormido", false) or c.get("relevo", false) or c.has("capsula"))
	if n > DORMITORIO: return
	var estan := _de_entrada(datos[n])
	for id in l.tripulacion.keys():
		if estan.has(id): continue
		l.fichas[id] = l.tripulacion[id]
		l.tripulacion.erase(id)
	l.caidos = [] if n == 0 else l.caidos.filter(func(c): return estan.has(str(c.id)))


# Sin Noemí, en el capítulo 2 no se despierta a Dante: se despierta a Amparo (ver pods_sin). El
# capítulo, con los despiertos que corresponden a esa historia; Dante despierta recién en el 4.
static func _sin_medica(chapter: Dictionary, n: int) -> Dictionary:
	var c: Dictionary = chapter.duplicate(true)
	for u in c.units:
		if str(u.get("id", "")) == "amparo" and u.get("despierto", false): u["protocolo"] = true
		elif str(u.get("id", "")) == "dante" and n <= TUNEL: u.erase("protocolo")
	return c


static func _completar(l: Dictionary, n: int, datos: Array, sigue: int) -> void:
	var fuera := {}
	for c in l.caidos + l.get("presos", []): fuera[str(c.id)] = true
	var sin_medica: bool = sigue <= DORMITORIO and l.caidos.any(func(c): return str(c.id) == "noemi")
	var estan := _de_entrada(_sin_medica(datos[n], n) if sin_medica else datos[n])
	for id in estan:
		if l.tripulacion.has(id) or fuera.has(id): continue
		l.tripulacion[id] = l.get("fichas", {}).get(id, estan[id])
	if datos[n].has("pantry") and not l.has("rama"): l["rama"] = str(datos[n].pantry.get("rama", ""))


# Quiénes forman un elenco, para mostrarlos: [{ id, name, lvl, preso }], en el orden del reparto.
static func gente(legado: Dictionary) -> Array:
	var fichas: Dictionary = legado.get("tripulacion", {}).duplicate()
	var presos := {}
	for p in legado.get("presos", []):
		presos[str(p.id)] = true
		if not p.get("datos", {}).is_empty(): fichas[str(p.id)] = p.datos
	var orden: Array = Data.ELENCO.keys().filter(func(id): return fichas.has(id))
	for id in fichas:
		if not orden.has(id): orden.append(id)
	return orden.map(func(id): return {"id": str(id), "name": str(fichas[id].get("name", id)), "lvl": int(fichas[id].get("lvl", 1)), "preso": presos.has(str(id))})


# ---------- el archivo ----------

static func _leer() -> Dictionary:
	if FileAccess.file_exists(ARCHIVO):
		var d = JSON.parse_string(FileAccess.get_file_as_string(ARCHIVO))
		if d is Dictionary and d.get("lista") is Array:
			d = Data.ints(d)
			d.lista = d.lista.filter(func(e): return e is Dictionary and e.has("id") and e.get("legado") is Dictionary)
			return d
	return {"v": 1, "sigue": 1, "lista": []}


static func _escribir(d: Dictionary) -> bool:
	var f := FileAccess.open(ARCHIVO, FileAccess.WRITE)
	if f == null: return false
	f.store_string(JSON.stringify(d))
	f.close()
	return true


# Los de una campaña, del más nuevo al más viejo.
static func lista(campania: String) -> Array:
	var out: Array = _leer().lista.filter(func(e): return str(e.get("campania", "")) == campania)
	out.reverse()
	return out


static func por_id(id: int) -> Variant:
	for e in _leer().lista:
		if int(e.id) == id: return e
	return null


# Guarda ese legado como un elenco nuevo. Devuelve el elenco, o null si no hay dónde guardar.
static func guardar(campania: String, legado: Dictionary) -> Variant:
	var d := _leer()
	var id: int = int(d.get("sigue", 1))
	var t := Time.get_datetime_dict_from_system()
	var e := {"id": id, "campania": campania, "name": "Elenco %d" % id, "fecha": "%02d/%02d · %02d:%02d" % [t.day, t.month, t.hour, t.minute], "legado": legado.duplicate(true)}
	d.lista.append(e)
	d["sigue"] = id + 1
	return e if _escribir(d) else null


static func borrar(id: int) -> void:
	var d := _leer()
	d.lista = d.lista.filter(func(e): return int(e.id) != id)
	_escribir(d)


# Dónde guarda sus partidas quien juega con ese elenco: el archivo de la campaña, con otro nombre.
static func ruta(id: int, base: String) -> String:
	return "user://elenco%d.%s" % [id, base.get_file()]
