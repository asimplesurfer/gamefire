extends RefCounted
# Datos del juego: clases, armas, casillas y capítulos. Es lo que en la web exportan
# src/data/classes.js, terrain.js y chapter1.js; acá se lee de los JSON de res://data/,
# que escribe   node tools/godot/datos.mjs   (no se editan a mano).
#
#   const Data = preload("res://src/data/data.gd")
#   Data.CLASSES["lancero"].hp     Data.WEAPONS["arco"].max     Data.TERRAIN["#"].name
#   Data.chapter("chapter1")       # o por su id: Data.chapter("cap1")
#
# Los JSON se leen una sola vez, al cargar este script. Godot lee todos los números de
# un JSON como float: acá los que son enteros quedan como int (ver ints()).

const DIR := "res://data/"

# Clases y armas, como en classes.js.
static var CLASSES: Dictionary = {}
static var WEAPONS: Dictionary = {}
static var SKILLS: Dictionary = {}          # las habilidades que se eligen al subir de nivel
static var ELENCO: Dictionary = {}          # por id de personaje: cargo, lore y lo que dice al caer
static var LOGROS: Array = []               # maneras poco comunes de jugar una campaña (ver core/logros.gd)
static var PIZARRAS: Array = []             # dónde cuelga cada uno (ver tools/godot/pizarras.mjs)
static var LADOS: Array = []                # y cuánto mide su insignia, según la dificultad

# Las casillas del mapa: una letra por casilla, como en terrain.js. La altura (h) queda
# siempre como float.
static var TERRAIN: Dictionary = {}
static var TILE_CHARS: Array = []
# Conjuntos de letras (letra -> true). Se consultan con has() o con is_walkable() y demás.
static var WALKABLE: Dictionary = {}
static var OPAQUE: Dictionary = {}      # incluye " ", que es fuera del mapa
static var EXITS: Dictionary = {}
static var WALLS: Dictionary = {}
static var GRIP: Dictionary = {}        # rejilla: la racha no mueve a quien esté encima
static var NAVE: Dictionary = {}        # casillas de la campaña de la nave
static var HEIGHTS: Dictionary = {}     # letra -> altura del piso
# De una casilla a la de al lado no se sube ni se baja más que esto.
static var MAX_STEP: float = 0.6

# espada > hacha > lanza > espada
const BEATS := {"espada": "hacha", "hacha": "lanza", "lanza": "espada"}

static var _chapters: Dictionary = {}   # nombre de archivo o id -> capítulo


static func _static_init() -> void:
	var c: Dictionary = ints(_read("classes"))
	CLASSES = c.classes
	WEAPONS = c.weapons
	SKILLS = c.get("skills", {})
	var e = _read("elenco")
	ELENCO = e if e is Dictionary else {}
	var lg = _read("logros")
	LOGROS = lg.logros if lg is Dictionary else []
	PIZARRAS = lg.pizarras if lg is Dictionary else []
	LADOS = lg.lados if lg is Dictionary else []
	var t: Dictionary = ints(_read("terrain"))
	MAX_STEP = float(t.maxStep)
	TERRAIN = t.terrain
	TILE_CHARS = TERRAIN.keys()
	for ch in TILE_CHARS:
		var def: Dictionary = TERRAIN[ch]
		def.h = float(def.get("h", 0))
		HEIGHTS[ch] = def.h
		if def.get("walk", false): WALKABLE[ch] = true
		if def.get("opaque", false): OPAQUE[ch] = true
		if def.get("exit", false): EXITS[ch] = true
		if def.get("wall", false): WALLS[ch] = true
		if def.get("grip", false): GRIP[ch] = true
		if def.get("nave", false): NAVE[ch] = true
	OPAQUE[" "] = true


static func _read(nombre: String):
	var ruta := DIR + nombre + ".json"
	if not FileAccess.file_exists(ruta):
		return null
	var datos = JSON.parse_string(FileAccess.get_file_as_string(ruta))
	if datos == null:
		push_error("No se pudo leer " + ruta)
	return datos


# Devuelve lo mismo con los float sin decimales pasados a int, por dentro de listas y
# diccionarios (que cambia en el lugar). Sirve también para una partida guardada:
#   var s = Data.ints(JSON.parse_string(texto))
static func ints(v):
	match typeof(v):
		TYPE_FLOAT:
			return int(v) if v == floor(v) and absf(v) < 9.0e15 else v
		TYPE_ARRAY:
			for i in range(v.size()):
				var t := typeof(v[i])
				if t == TYPE_FLOAT or t == TYPE_ARRAY or t == TYPE_DICTIONARY:
					v[i] = ints(v[i])
		TYPE_DICTIONARY:
			for k in v.keys():
				var t := typeof(v[k])
				if t == TYPE_FLOAT or t == TYPE_ARRAY or t == TYPE_DICTIONARY:
					v[k] = ints(v[k])
	return v


static func triangle(wa, wd) -> int:
	if wa == null or wd == null: return 0
	if BEATS.get(wa.type) == wd.type: return 1
	if BEATS.get(wd.type) == wa.type: return -1
	return 0


static func height_of(ch: String) -> float:
	return HEIGHTS.get(ch, 0.0)


static func is_walkable(ch: String) -> bool:
	return WALKABLE.has(ch)


static func is_opaque(ch: String) -> bool:
	return OPAQUE.has(ch)


static func is_exit(ch: String) -> bool:
	return EXITS.has(ch)


static func is_wall(ch: String) -> bool:
	return WALLS.has(ch)


# El capítulo entero (rows, units, flood, fallPerTurn, npcNeeded, script...), por el
# nombre de su archivo en res://data/ ("chapter1") o por su id ("cap1"). Es siempre el
# mismo diccionario, compartido: no hay que modificarlo (create_game no lo toca).
static func chapter(id: String) -> Dictionary:
	if _chapters.has(id):
		return _chapters[id]
	# si no es el nombre de un archivo, es un id: se busca entre los chapter*.json
	var nombres: Array = [id]
	if not FileAccess.file_exists(DIR + id + ".json"):
		nombres = []
		for archivo in DirAccess.get_files_at(DIR):
			if archivo.begins_with("chapter") and archivo.ends_with(".json"):
				nombres.append(archivo.get_basename())
	for nombre in nombres:
		if not _chapters.has(nombre):
			var ch = _read(nombre)
			if typeof(ch) != TYPE_DICTIONARY: continue
			_chapters[nombre] = ints(ch)
			var su_id := str(ch.get("id", nombre))
			if not _chapters.has(su_id): _chapters[su_id] = ch
		if _chapters.has(id):
			return _chapters[id]
	push_error("No existe el capítulo " + id)
	return {}
