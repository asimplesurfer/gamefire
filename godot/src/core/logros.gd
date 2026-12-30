extends RefCounted
# Los logros (src/data/logros.js): maneras poco comunes de jugar una campaña o un capítulo.
# Cada uno tiene pasos que se cumplen en la misma partida, y no dan nada.
#
# Cómo va cada uno no se guarda aparte: sale de lo que la campaña ya recuerda, que es lo que
# cada capítulo le dejó al siguiente (el avance; ver main.gd y Game.legado). Así, si se vuelve
# a jugar un capítulo, los pasos quedan como los deje esa partida. Lo que se guarda, en
# ARCHIVO, son los que ya se consiguieron: esos no se pierden al empezar de nuevo.

const Data = preload("res://src/data/data.gd")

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
# choques, lo mismo con las veces que se estrelló el perforador mayor (0: no cayó).
static func estado(logro: Dictionary, legados: Dictionary, ids: Array, termina: bool = false) -> Dictionary:
	var ultimo := 0                                         # el último capítulo que se terminó
	for k in legados: ultimo = maxi(ultimo, int(k))
	var pasos := []
	var cuenta = null
	var choques = null
	var vivos := true                                       # los que tomaron un puesto siguen vivos
	for p in logro.steps:
		if str(p.kind) == "final":
			var antes: bool = pasos.all(func(x): return x == "hecho")
			pasos.append("hecho" if termina and antes and vivos else ("perdido" if termina or not vivos or pasos.has("perdido") else "falta"))
			continue
		var n: int = ids.find(str(p.chapter)) + 1
		var l = legados.get(str(n))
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
	return {"pasos": pasos, "hechos": pasos.count("hecho"), "perdido": pasos.has("perdido"), "cuenta": cuenta, "choques": choques}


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
