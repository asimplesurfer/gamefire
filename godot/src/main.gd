extends Node
# Arranque, entrada del jugador y flujo de turnos. Las reglas viven en core/, el dibujo
# en render/ y los paneles en ui/; acá solo se decide qué pasa con cada toque.

const Game = preload("res://src/core/game.gd")
const Logros = preload("res://src/core/logros.gd")
const Elenco = preload("res://src/core/elenco.gd")
const AI = preload("res://src/core/ai.gd")
const Data = preload("res://src/data/data.gd")
const Tablero = preload("res://src/render/tablero.gd")
const Hud = preload("res://src/ui/hud.gd")
const Sonido = preload("res://src/audio/sonido.gd")
const Mando = preload("res://src/mando.gd")

# El juego es un contenedor de campañas. Cada una tiene sus capítulos, cada capítulo su
# guardado, y la campaña entera un archivo de avance: lo que cada capítulo le deja al que
# sigue (ver "el avance de la campaña").
const CAMPANIAS := [
	{"id": "lastre", "lider": "cayo", "capitulos": [
		{"datos": "chapter1", "save": "user://lastre.cap1.v2.json"}]},
	{"id": "cimbel", "lider": "quiroga", "avance": "user://cimbel.avance.v1.json", "capitulos": [
		{"datos": "chapter_nave1", "save": "user://cimbel.cap1.v1.json"},
		{"datos": "chapter_nave2", "save": "user://cimbel.cap2.v1.json"},
		{"datos": "chapter_cosecha", "save": "user://cimbel.cosecha.v1.json"},
		{"datos": "chapter_tunel", "save": "user://cimbel.tunel.v1.json"},
		{"datos": "chapter_nave3", "save": "user://cimbel.cap3.v1.json"},
		{"datos": "chapter_casco", "save": "user://cimbel.casco.v1.json"},
		{"datos": "chapter_helada", "save": "user://cimbel.helada.v1.json"},
		{"datos": "chapter_sacudida", "save": "user://cimbel.sacudida.v1.json"},
		{"datos": "chapter_motin", "save": "user://cimbel.motin.v1.json"}]}]
const PREFERENCIA := "user://campania.json"     # la última campaña elegida
const LADOS := [[0, -1], [1, 0], [0, 1], [-1, 0]]


# Varias animaciones andando a la vez: se lanzan y después se espera a que terminen todas.
class Tareas:
	signal vacio
	var pendientes := 0

	func lanzar(c: Callable) -> void:
		pendientes += 1
		await c.call()
		pendientes -= 1
		if pendientes == 0:
			vacio.emit()

	func esperar() -> void:
		if pendientes > 0:
			await vacio


var campania: Dictionary = CAMPANIAS[0]
var cap := 0                            # qué capítulo de la campaña, desde 0
var elenco = null                       # el elenco guardado con el que se juega; null, la campaña
var chapter: Dictionary = {}
var s: Dictionary = {}                  # estado de la partida
var tablero: Node3D
var hud: CanvasLayer
var sonido: Node
var mando: Node
var saved := ""                         # último punto de guardado, como JSON

var mode := "title"                     # title | idle | move | menu | target | forecast | map | busy | over
var sel = null                          # la pieza elegida para mover
var visto = null                        # la unidad tocada solo para ver su ficha
var origin = null
var origin_dir = null
var reach = null
var stops = null
var kind = null
var targets: Array = []
var target = null
var danger := false
var claro := false                      # los menús en modo claro; se recuerda de una vez a la otra
var speed := 1.0
var prisa := false                      # el turno del enemigo, al doble de velocidad (menú del mapa)

const ACERCA := 1.18                    # cuánto se acerca la cámara a la unidad que se toca
var dpr_forzado := 0.0                  # para las pruebas: densidad de pantalla que se simula

var _apretado := false                  # el botón del ratón, bajado sobre el mapa
var _arrastra := false
var _desde := Vector2.ZERO
var _toques := {}
var _pinza := 0.0
var _puntero := Vector2.ZERO            # dónde fue el último toque, en la pantalla
var _zoom_elegido := false              # el jugador ya acercó o alejó la cámara por su cuenta
var _zoom_antes = null                  # el zoom del jugador mientras la cámara está acercada a una unidad
var _zoom_cerca := 0.0                  # y el zoom con que quedó acercada
var _llevada := false                   # la pieza elegida va en la mano hacia otra casilla
var _ancla_mapa: Array = [0.0, 0.0, 0.0]    # dónde se abrió el menú del mapa


# ---------- arranque ----------

func _ready() -> void:
	if OS.has_feature("web"):
		_sacar_carpeta("user://shader_cache")
	campania = _campania_preferida()
	elenco = _elenco_preferido()
	cap = _capitulo_sugerido()
	chapter = Data.chapter(_cap().datos)
	get_tree().root.size_changed.connect(_ajustar_escala)
	_ajustar_escala()
	tablero = Tablero.new()
	add_child(tablero)
	hud = Hud.new()
	add_child(hud)
	sonido = Sonido.new()
	add_child(sonido)
	tablero.sonar = sonido.tocar
	hud.sonar = sonido.tocar
	hud.al_apuntar = _al_apuntar
	hud.pedido.connect(_pedido)
	hud.toco_la_sala.connect(_ir_a_la_sala)
	tablero.sacudida.cambio_vista.connect(func(v: int): hud.vista = v)
	mando = Mando.new()
	mando.main = self
	add_child(mando)
	hud.cede = _toque_para_el_mapa
	get_tree().root.size_changed.connect(_zoom_de_dedo)     # después de que el tablero se acomode
	claro = _preferencias().get("claro", false) == true
	hud.set_claro(claro)
	prisa = _preferencias().get("prisa", false) == true
	show_title()


# En el navegador, cada vez que se guarda algo se compara uno por uno todo lo que hay en user://,
# a un archivo por cuadro: con mucho guardado, el cambio tarda en quedar, y se pierde si antes se
# cierra la página. Las carpetas de los sombreados de Godot eran casi todo, y en la web no se usan:
# ya no se crean (shader_cache/enabled.web, en project.godot) y acá se borran las que quedaron.
static func _sacar_carpeta(ruta: String) -> void:
	if not DirAccess.dir_exists_absolute(ruta):
		return
	for d in DirAccess.get_directories_at(ruta):
		_sacar_carpeta(ruta.path_join(d))
	for a in DirAccess.get_files_at(ruta):
		DirAccess.remove_absolute(ruta.path_join(a))
	DirAccess.remove_absolute(ruta)


# ---------- campañas ----------

# Lo que el juego recuerda de una vez a la otra: la campaña y el modo de los menús.
func _preferencias() -> Dictionary:
	if DisplayServer.get_name() != "headless" and FileAccess.file_exists(PREFERENCIA):
		var d = JSON.parse_string(FileAccess.get_file_as_string(PREFERENCIA))
		if d is Dictionary:
			return d
	return {}


func _recordar() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var f := FileAccess.open(PREFERENCIA, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify({"id": campania.id, "claro": claro, "prisa": prisa, "elenco": 0 if elenco == null else int(elenco.id)}))
		f.close()


func _campania_preferida() -> Dictionary:
	var id = _preferencias().get("id")
	if id == "buenafe":                                     # como se llamó Cimbel al principio
		id = "cimbel"
	for c in CAMPANIAS:
		if c.id == id:
			return c
	return CAMPANIAS[0]


# Cambia de campaña desde la pantalla de título. recordar: que la próxima vez arranque en esta.
func elegir_campania(id: String, recordar: bool = true) -> void:
	for c in CAMPANIAS:
		if c.id == id:
			campania = c
	if elenco != null and str(elenco.campania) != str(campania.id):
		elenco = null
	if recordar:
		_recordar()
	elegir_capitulo(_capitulo_sugerido())


# Cambia de capítulo dentro de la campaña, desde la pantalla de título.
func elegir_capitulo(n: int) -> void:
	cap = clampi(n, 0, campania.capitulos.size() - 1)
	chapter = Data.chapter(_cap().datos)
	_zoom_elegido = false
	_zoom_antes = null
	tablero.forget_zoom()
	show_title()


func _cap() -> Dictionary:
	return campania.capitulos[cap]


# El capítulo en que arranca la pantalla de título: el que tiene una partida a medias y, si
# no hay ninguna, el más avanzado al que ya se llegó.
func _capitulo_sugerido() -> int:
	var n: int = campania.capitulos.size()
	for i in range(n - 1, -1, -1):
		if FileAccess.file_exists(_ruta_partida(i)):
			return i
	for i in range(n - 1, 0, -1):
		if _legado_anotado(i) != null:
			return i
	if elenco != null:                                      # el que sigue al que lo dejó
		return clampi(_ids_de_capitulos().find(str(elenco.legado.get("de", ""))) + 1, 0, n - 1)
	return 0


# La campaña de la nave: otras reglas, otros carteles.
func _nave() -> bool:
	return s.has("kind")


# Dentro de la nave, cada sala trae lo suyo: la de popa (aberturas en el casco, la racha y
# los anclajes) y la de relevo (cápsulas en deshielo y conductos).
func _popa() -> bool:
	return s.get("kind") == "brecha"


func _deshielo() -> bool:
	return s.get("kind") == "deshielo"


# Y la cubierta central: el descanso, con sus compuertas, sus cajas y la mesa del comedor.
func _descanso() -> bool:
	return s.get("kind") == "descanso"


# La sala de agricultura: los canteros, la comida que hay que sacar y lo que rompe el casco.
func _cosecha() -> bool:
	return s.get("kind") == "cosecha"


# La garganta: el túnel, con el carro, y la antesala de la bodega.
func _tunel() -> bool:
	return s.get("kind") == "tunel"


# El casco, por afuera: de a dos y atados, sin peso y sin paredes.
func _casco() -> bool:
	return s.get("kind") == "casco"


# La cubierta de carga: casi todo el enjambre congelado, y lo que despierta es el calor.
func _helada() -> bool:
	return s.get("kind") == "helada"


# La nave da vueltas: el enjambre, prendido del casco, la sacude.
func _sacudida() -> bool:
	return s.get("kind") == "sacudida"


# El motín: la tripulación partida en dos, con el enjambre adentro de la nave.
func _motin() -> bool:
	return s.get("kind") == "motin"


# Y lo que viene después, gane quien gane: la bóveda, que se recorre sin turnos.
func _en_la_boveda() -> bool:
	return _motin() and Game.in_vault(s)


func _en_el_tunel() -> bool:
	return _tunel() and s.parte == "tunel"


# ---------- el avance de la campaña ----------

# Lo que la campaña recuerda de un capítulo al otro: para cada capítulo, lo que le dejó el
# anterior (ver Game.legado): quién cayó, con qué nivel y habilidades sigue cada uno, qué
# salas se perdieron. Sin eso, un capítulo se juega con la tripulación entera.
func _avance() -> Dictionary:
	return _avance_en(_ruta_avance())


func _avance_en(ruta: String) -> Dictionary:
	if ruta != "" and FileAccess.file_exists(ruta):
		var d = JSON.parse_string(FileAccess.get_file_as_string(ruta))
		if d is Dictionary and d.get("v") == 1 and d.get("legados") is Dictionary:
			return Data.ints(d)
	return {"v": 1, "legados": {}}


# Con qué arranca el capítulo n: lo que dejó el anterior. Si no se jugó, el elenco guardado con
# el que se esté jugando o, en la campaña, null.
func legado_de(n: int):
	var l = _legado_anotado(n)
	if l == null and elenco != null and n < campania.capitulos.size():
		return Elenco.para(elenco.legado, n, campania.capitulos.map(func(c): return Data.chapter(c.datos)))
	return l


# Lo que el capítulo anterior al n dejó anotado en el avance, o null.
func _legado_anotado(n: int):
	var l = _avance().legados.get(str(n))
	if n < 1 or not (l is Dictionary and l.get("v") == 1):
		return null
	# un legado de otro capítulo no sirve: el orden de la campaña cambió desde que se guardó
	var antes := str(Data.chapter(campania.capitulos[n - 1].datos).id) if n <= campania.capitulos.size() else ""
	if str(l.get("de", antes)) != antes:
		return null
	# en las partidas de antes de «La última cosecha», Vera figuraba entre los dormidos
	l.caidos = l.get("caidos", []).filter(func(c): return str(c.id) != "vera" or not c.get("dormido", false))
	return l


# Guarda lo que deja el capítulo anterior al n. Lo que venía después ya no vale: salió de
# otra partida.
func dejar_legado(n: int, l) -> void:
	var ruta := _ruta_avance()
	if ruta == "":
		return
	var a := _avance()
	for k in a.legados.keys():
		if int(k) >= n:
			a.legados.erase(k)
	if l != null:
		a.legados[str(n)] = l
	var f := FileAccess.open(ruta, FileAccess.WRITE)
	if f != null:                        # sin dónde guardar, el capítulo que sigue arranca de cero
		f.store_string(JSON.stringify(a))
		f.close()


# ---------- los elencos guardados ----------

# Dónde se guarda lo que se juega: la campaña, en sus archivos; con un elenco guardado (ver
# src/core/elenco.gd), en los de ese elenco, para no pisarla.
func _ruta(base: String) -> String:
	return base if elenco == null or base == "" else Elenco.ruta(int(elenco.id), base)


func _ruta_avance() -> String:
	return _ruta(campania.get("avance", ""))


func _ruta_partida(n: int = cap) -> String:
	return _ruta(campania.capitulos[n].save)


func _elenco_preferido():
	var e = Elenco.por_id(int(_preferencias().get("elenco", 0)))
	return e if e != null and str(e.campania) == str(campania.id) else null


# Lo último que dejó la campaña: la tripulación con la que seguiría.
func _ultimo_de_la_campania():
	var legados: Dictionary = _avance_en(campania.get("avance", "")).legados
	var ultimo := 0
	for k in legados:
		ultimo = maxi(ultimo, int(k))
	return legados.get(str(ultimo))


# La campaña y los elencos guardados, para elegir con cuál se juega. Si la campaña ya avanzó,
# arriba de todo va la historia desde el principio (id -1).
func elencos_para_elegir() -> Array:
	var l = _ultimo_de_la_campania()
	var out := []
	if _hay_avance():
		out.append({"id": -1, "name": "Historia nueva", "fecha": "", "en_uso": false, "gente": _los_del_principio(), "de": -1})
	out.append({"id": 0, "name": "La campaña", "fecha": "", "en_uso": elenco == null, "gente": Elenco.gente(l) if l != null else _los_del_principio(), "de": _como_se_llama(l), "avanzo": l != null})
	for e in Elenco.lista(campania.id):
		out.append({"id": int(e.id), "name": str(e.name), "fecha": str(e.get("fecha", "")), "en_uso": elenco != null and int(elenco.id) == int(e.id), "gente": Elenco.gente(e.legado), "de": _como_se_llama(e.legado)})
	return out


# La tripulación con la que empieza la historia, con los niveles de entonces.
func _los_del_principio() -> Array:
	var gente := {}
	for u in Game.create_game(Data.chapter(campania.capitulos[0].datos), 1).units:
		if u.team == "player":
			gente[str(u.id)] = u
	return Elenco.gente({"tripulacion": gente})


# Si la campaña (no la partida de un elenco) ya pasó del capítulo 1: terminó alguno, o hay una
# partida a medias en otro.
func _hay_avance() -> bool:
	return campania.has("avance") and (_ultimo_de_la_campania() != null
		or campania.capitulos.slice(1).any(func(c): return FileAccess.file_exists(c.save)))


# La historia desde el principio: el capítulo 1 con la tripulación de entonces. Se borra el
# avance de la campaña, y por eso pregunta antes; los elencos guardados quedan.
func reiniciar() -> void:
	hud.close_elencos()
	hud.show_title(false)
	var l = _ultimo_de_la_campania()
	var opciones := [{"id": "nueva", "name": "Empezar de nuevo", "text": "Desde el capítulo 1, con la tripulación del principio."}]
	if l != null and not Elenco.lista(campania.id).any(func(e): return e.legado == l):
		opciones.append({"id": "guardar", "name": "Guardar la tripulación y empezar", "text": "La de ahora queda como un elenco más."})
	opciones.append({"id": "no", "name": "Volver", "text": "La campaña queda como está."})
	var hasta: int = _como_se_llama(l)
	var que: String = await hud.decide("¿Empezar la historia de nuevo?", "Se borra el avance de la campaña%s. Los elencos guardados y los logros conseguidos quedan." % (", que llegó hasta «%s»" % hud.nombre_de_capitulo(hasta) if hasta >= 0 else ""), opciones, 0, "no")
	if que == "no" or (que == "guardar" and not guardar_elenco(l)):
		show_title()
		return
	for ruta in [campania.avance] + campania.capitulos.map(func(c): return c.save):
		if FileAccess.file_exists(ruta):
			DirAccess.remove_absolute(ruta)
	elenco = null
	_recordar()
	elegir_capitulo(0)
	new_game()


# El capítulo que dejó ese legado, por su lugar en la campaña (desde 0); -1 si no hay.
func _como_se_llama(l) -> int:
	return _ids_de_capitulos().find(str(l.get("de", ""))) if l is Dictionary else -1


func guardar_elenco(l) -> bool:
	var e = Elenco.guardar(campania.id, l) if l is Dictionary else null
	hud.toast("%s guardado" % e.name if e != null else "No se pudo guardar el elenco")
	return e != null


# id: el elenco con el que se juega desde ahora; 0, la campaña.
func usar_elenco(id: int) -> void:
	elenco = Elenco.por_id(id) if id > 0 else null
	_recordar()
	elegir_capitulo(cap)


func borrar_elenco(id: int) -> void:
	for base in [campania.get("avance", "")] + campania.capitulos.map(func(c): return c.save):
		var ruta: String = Elenco.ruta(id, base)
		if FileAccess.file_exists(ruta):
			DirAccess.remove_absolute(ruta)
	Elenco.borrar(id)
	if elenco != null and int(elenco.id) == id:
		usar_elenco(0)


# Empezar el capítulo elegido. Con un elenco guardado que ya terminó el anterior, hay dos
# tripulaciones posibles: la que quedó de ahí y la que se guardó. El capítulo 1 de una campaña
# que ya avanzó es empezar la historia de nuevo.
func empezar() -> void:
	if elenco == null and cap == 0 and _hay_avance():
		reiniciar()
		return
	if elenco != null and _legado_anotado(cap) != null:
		hud.show_title(false)
		var con: String = await hud.decide("¿Con quiénes empieza?", "", [
			{"id": "sigue", "name": "Con lo que quedó del capítulo anterior", "text": "%s%s." % [_quienes(_legado_anotado(cap)).left(1).to_upper(), _quienes(_legado_anotado(cap)).substr(1)]},
			{"id": "guardado", "name": "Con el %s, como se guardó" % elenco.name, "text": "Se olvida lo que pasó en el capítulo anterior."}])
		if con == "guardado":
			dejar_legado(cap, null)
	new_game()


# ---------- los logros ----------

# Los capítulos de la campaña, por su id y en orden.
func _ids_de_capitulos() -> Array:
	return campania.capitulos.map(func(c): return str(Data.chapter(c.datos).id))


var _logrados := []                              # los que se consiguieron en esta partida

# Los logros de la campaña, para mostrarlos. Los que faltan no dicen nada hasta que se pasó la
# campaña; desde ahí, dan una pista. como: lo que se anotó al conseguirlo.
func logros_de_la_campania() -> Array:
	var ya: Dictionary = Logros.conseguidos()
	var pasada: bool = Logros.pasada(campania.id, ya)
	return Logros.de(campania.id).map(func(l): return {"logro": l, "conseguido": ya.has(str(l.id)), "pista": pasada,
		"como": ya[str(l.id)] if ya.get(str(l.id)) is Dictionary else {}})


# Los capítulos que la campaña guardada ya tiene pasados, por si son de antes de que hubiera un
# logro por cada uno. No se avisan.
func _ver_el_camino() -> void:
	var legados: Dictionary = _avance_en(campania.get("avance", "")).legados
	for l in Logros.del_camino(campania.id):
		if Logros.completo(l, legados, _ids_de_capitulos()):
			Logros.conseguir(str(l.id), {})


func _lograr(l: Dictionary) -> void:
	if Logros.conseguir(str(l.id), _como_va()):
		hud.avisar_logro(l)
		_logrados.append(l)


# Lo que queda anotado junto a un logro: cuándo fue, en qué capítulo y turno, y quiénes seguían en pie.
func _como_va() -> Dictionary:
	var d := Time.get_datetime_dict_from_system()
	return {"cuando": "%04d-%02d-%02d" % [d.year, d.month, d.day], "hora": "%02d:%02d" % [d.hour, d.minute],
		"capitulo": hud.nombre_de_capitulo(cap), "turno": int(s.turn),
		"con": s.units.filter(func(u): return u.team == "player" and u.alive and not u.has("cosa")).map(func(u): return str(u.name))}


# Si con lo que acaba de pasar se consigue un logro por primera vez, se avisa ahí mismo.
func _ver_logros() -> void:
	if s.is_empty() or campania.is_empty():
		return
	for l in Logros.de(campania.id):
		if Logros.cumplido(l, str(chapter.id), s) and (not l.get("corrido", false) or Logros.de_corrido(_avance().legados, cap)):
			_lograr(l)


# Y los que se completan con lo que dejó el capítulo que acaba de terminar. termina: con él se
# llegó a un final de la campaña.
func _anotar_logros(termina: bool) -> void:
	var legados: Dictionary = _avance().legados
	for l in Logros.de(campania.id):
		if Logros.completo(l, legados, _ids_de_capitulos(), termina):
			_lograr(l)


# Con quiénes arranca el capítulo elegido, para decirlo en la pantalla de título.
func _nota_del_legado() -> String:
	var l = legado_de(cap)
	if elenco != null:
		if _legado_anotado(cap) != null:
			return "Sigue la partida con el %s: %s." % [elenco.name, _quienes(l)]
		return "Se juega con el %s. La campaña queda como está." % elenco.name
	if cap == 0:
		return "La historia empieza de nuevo, con la tripulación del principio." if _hay_avance() else ""
	if l == null:
		return "Sin partida anterior: se juega con la tripulación entera."
	return "Sigue la partida anterior: %s." % _quienes(l)


# "sin Greta, con la sala de popa perdida": lo que cambió en la tripulación que trae un legado.
func _quienes(l: Dictionary) -> String:
	var partes := []
	var caidos: Array = l.get("caidos", []).filter(func(c): return not c.get("dormido", false)).map(func(c): return c.name)
	var dormidos: Array = l.get("caidos", []).filter(func(c): return c.get("dormido", false)).map(func(c): return c.name)
	partes.append("sin bajas" if caidos.is_empty() else "sin %s" % _lista(caidos))
	if l.get("tripulacion", {}).has("vera"):                 # tomó el puesto de la operadora de radio
		partes.append("con Vera en la radio")
	if l.get("perdida", false):
		partes.append("con la sala trasera perdida")
	if not dormidos.is_empty():                              # quedaron en las cunas frías de la sala de relevo
		partes.append("con %s en la sala de relevo perdida" % ("%s dormido" % dormidos[0] if dormidos.size() == 1 else "%s dormidos" % _lista(dormidos)))
	elif l.get("salas", []).has("nave2"):
		partes.append("con la sala de relevo perdida")
	var presos: Array = l.get("presos", []).map(func(c): return c.name)
	if not presos.is_empty():
		partes.append("con %s en el calabozo" % _lista(presos))
	return ", ".join(partes)


# "Greta", "Greta y Nico", "Greta, Nico y Maidana".
static func _lista(nombres: Array, une: String = "y") -> String:
	if nombres.size() <= 1:
		return "" if nombres.is_empty() else str(nombres[0])
	var ultimo := str(nombres[-1])
	if une == "y" and ultimo.to_lower().begins_with("i"):      # "Nico e Ibarra"
		une = "e"
	return "%s %s %s" % [", ".join(nombres.slice(0, nombres.size() - 1)), une, ultimo]


# La interfaz se mide en unidades propias, no en píxeles: acá se decide cuántos píxeles
# vale cada una. En una ventana de escritorio de 1280×800 vale uno, y de ahí crece con la
# ventana. En una pantalla chica (un teléfono) no baja de un píxel de CSS, para que la
# letra se lea y los botones se puedan tocar; solo si el lado corto no llega a 390 se
# achica lo justo para que entren. screen_get_scale() es la densidad de la pantalla: en
# el navegador, el devicePixelRatio.
func _ajustar_escala() -> void:
	if DisplayServer.get_name() == "headless":          # sin pantalla (las pruebas) no hay nada que medir
		return
	var raiz: Window = get_tree().root
	var dpr: float = dpr_forzado if dpr_forzado > 0 else maxf(1.0, DisplayServer.screen_get_scale())
	var css: Vector2 = Vector2(raiz.size) / dpr
	var f: float = maxf(minf(css.x / 1280.0, css.y / 800.0), minf(1.0, minf(css.x, css.y) / 390.0))
	var escala: float = maxf(0.25, f * dpr)
	if raiz.content_scale_mode != Window.CONTENT_SCALE_MODE_DISABLED:
		raiz.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	if absf(raiz.content_scale_factor - escala) > 0.001:
		raiz.content_scale_factor = escala


# En una pantalla chica el zoom de entrada del tablero deja casillas de unos 35 píxeles,
# difíciles de acertar con el dedo: mientras el jugador no elija otro, no baja de 46.
func _zoom_de_dedo() -> void:
	if _zoom_antes != null and not is_equal_approx(tablero.zoom_goal(), _zoom_cerca):
		_zoom_antes = null                              # el tablero recalculó su zoom: no hay nada que restaurar
	if _zoom_elegido or s.is_empty():
		return
	var lienzo: Vector2 = get_viewport().get_visible_rect().size
	if minf(lienzo.x, lienzo.y) < 520 and tablero.cam.zoom < 46.0:
		tablero.cam.zoom = 46.0
		tablero.clamp_cam()


# El zoom que pide el jugador (rueda, pellizco, teclas). Si la cámara estaba acercada a
# una unidad, vale el suyo: al cerrar la ficha no se restaura el de antes.
func zoom(dir: int) -> void:
	_zoom_elegido = true
	_zoom_antes = null
	tablero.zoom_step(dir)


# Al tocar una unidad la cámara se le acerca un poco y la deja algo por debajo del centro,
# con lugar encima para su mini ficha.
func _acercar(u: Dictionary) -> void:
	if not Game.on_map(u):
		return
	var f = Game.adrift(s) if u.has("robot") else null
	if f != null:                                           # el robot va por alguien: que se vean los dos, sin acercarse
		_mirar_entre(u, f)
		return
	if _zoom_antes == null:
		_zoom_antes = tablero.zoom_goal()
	tablero.lean_to(u.x, u.y, _zoom_antes * ACERCA, get_viewport().get_visible_rect().size.y * 0.1)
	_zoom_cerca = tablero.zoom_goal()


# Al soltarla, la cámara vuelve al zoom que tenía el jugador.
func _alejar() -> void:
	if _zoom_antes != null:
		tablero.zoom_to(_zoom_antes)
		_zoom_antes = null


# La pantalla de título, con el mapa de fondo.
func show_title() -> void:
	s = Game.create_game(chapter, 1)
	if _tunel():                                            # con el carro ya cargado
		Game.decidir(s, chapter, "carro", "")
	tablero.casco.revelado = false                          # lo que viene detrás de la nave no se ve desde el título
	tablero.set_state(s)
	tablero.resize()
	_zoom_de_dedo()
	clear_selection()
	hud.sync(s)
	hud.toast("")
	mode = "title"
	hud.set_campaign(campania.id, cap, campania.capitulos.size(), _nota_del_legado())
	if chapter.has("robot") and Game.create_game(chapter, 1, legado_de(cap)).has("robot"):      # llega uno solo
		hud.titulo_a_solas()
	_ver_el_camino()
	hud.con_logros(not Logros.de(campania.id).is_empty())
	hud.con_elencos(campania.has("avance"), Elenco.lista(campania.id), 0 if elenco == null else int(elenco.id))
	hud.show_title(true, load_save() != null)


var _sirenas := 0                                # cuántas veces sonó en este turno
var _sirena_en := 0.0                            # cuándo vuelve a sonar (ms)

func _process(_delta: float) -> void:
	if s.is_empty():
		return
	tablero.plain = mode == "title" or hud.detail_open()
	if mode == "title" and not tablero.reduced:
		tablero.title(tablero.now)
	_ficha_por_cursor()
	_ver_embestida()
	_ubicar_ficha()
	_ubicar_menu()
	_tocar_sirena()


func set_mode(m: String) -> void:
	mode = m
	if _zoom_consola != null and not m in ["consola", "busy"]:      # se había alejado para mostrar todas las compuertas
		tablero.zoom_to(_zoom_consola)
		_zoom_consola = null
	tablero.hl.puertas = _plano() if m == "consola" else null
	tablero.habla_a_la_vista = m in ["move", "menu"] or (m == "target" and kind == "charla")


# Quien está en esa casilla, si se lo ve: lo que hay detrás de una compuerta cerrada no
# tiene ficha, ni se puede tocar.
func _quien_se_ve(x: int, y: int):
	var u = Game.unit_at(s, x, y) if Game.in_map(s, x, y) else null
	if u == null and s.has("mayor") and Game.tile_at(s, x, y) == "!":      # el cuerpo del perforador: vale como su cabeza
		u = Game.unit_by_id(s, "mayor")
	return u if u == null or tablero.a_la_vista(u) else null


# El plano de la consola: [x, y, abierta] de cada hoja de las compuertas que maneja. Dice
# cómo está cada una, no qué hay detrás.
func _plano() -> Array:
	var out := []
	for d in s.get("doors", []):
		if d.sector == "servicio" and not s.flags.get("sigue", false):
			continue
		for hoja in d.tiles:
			out.append([int(hoja[0]), int(hoja[1]), d.open])
	return out


# La mini ficha va sobre su unidad y la sigue. Se esconde mientras estorba: con la pieza
# en el aire camino a otra casilla, al elegir a quién atacar, en el pronóstico y durante
# las animaciones. Con la pieza elegida y todavía sin mover, deja ver el tablero de atrás.
func _ubicar_ficha() -> void:
	var u = hud.shown
	tablero.con_ficha = ""
	tablero.tapa = Rect2()
	if u == null:
		return
	var ancla: Array = tablero.css_of_unit(u.id) if Game.on_map(u) else []
	var tapada: bool = (not mode in ["idle", "move", "menu", "previa"]) or (mode == "move" and _llevada) or hud.detail_open()
	hud.place_unit(ancla, tapada, mode == "move")
	if not tapada and not ancla.is_empty():
		tablero.con_ficha = u.id                        # la ficha ya dice la vida: sin barra debajo
		tablero.tapa = hud.unit_rect()


# Un toque sobre la mini ficha es para el mapa cuando la pieza elegida puede ir, o hacer
# algo, en la casilla que quedó debajo.
func _toque_para_el_mapa(p: Vector2) -> bool:
	if mode != "move" or sel == null:
		return false
	var t: Array = tablero.tile_at_css(p.x, p.y)
	if not Game.in_map(s, t[0], t[1]) or (t[0] == sel.x and t[1] == sel.y):
		return false
	var k: int = Game.key(t[0], t[1])
	if stops.has(k):
		return true
	var hl: Dictionary = tablero.hl
	if (hl.attack != null and hl.attack.has(k) and _quien_se_ve(t[0], t[1]) != null) or (hl.heal != null and hl.heal.has(k)):
		return true
	if hl.targets != null:
		for m in hl.targets:
			if m[0] == t[0] and m[1] == t[1]:
				return true
	return false


# Después de mover, la pieza puede haber quedado contra un borde: si su mini ficha no
# entraría encima, la cámara se le vuelve a acercar.
func _entra_la_ficha(u: Dictionary) -> bool:
	var a: Array = tablero.css_of_unit(u.id)
	if a.is_empty():
		return false
	var lienzo: Vector2 = get_viewport().get_visible_rect().size
	return a[1] > hud.unit_size().y + 12 and a[2] < lienzo.y - 16 and a[0] > lienzo.x * 0.14 and a[0] < lienzo.x * 0.86


# El menú de acciones sigue a la pieza; el del mapa se queda donde se abrió.
func _ubicar_menu() -> void:
	if not hud.menu_open():
		return
	if mode == "map":
		hud.place_menu(_ancla_mapa[0], _ancla_mapa[1], _ancla_mapa[2])
	elif sel != null:
		var p: Array = tablero.css_of_tile(sel.x, sel.y)
		hud.place_menu(p[0], p[1], p[2])


func _mostrar_ficha(u) -> void:
	_por_cursor = null
	hud.show_unit(s, u)
	_ubicar_ficha()


# Dejar el cursor quieto medio segundo sobre una pieza muestra su ficha, sin tocarla; al
# sacarlo de ahí, se va. (Tocarla sigue haciendo lo de siempre.)
const ESPERA_DE_FICHA := 500.0
var _cursor_en = null                       # la casilla donde está el cursor, y desde cuándo
var _cursor_desde := 0.0
var _por_cursor = null                      # la unidad cuya ficha abrió el cursor

func _ficha_por_cursor() -> void:
	var c = tablero.hl.cursor
	if not mode in ["idle", "previa"] or c == null or hud.modal_open() or hud.talking():
		_cursor_en = null
		if _por_cursor != null and mode in ["idle", "previa"] and is_same(hud.shown, _por_cursor) and visto == null:
			_por_cursor = null
			hud.show_unit(s, null)
		return
	if _cursor_en == null or _cursor_en != c:
		_cursor_en = [c[0], c[1]]
		_cursor_desde = Time.get_ticks_msec()
		if _por_cursor != null and is_same(hud.shown, _por_cursor) and visto == null:
			_por_cursor = null
			hud.show_unit(s, null)                          # el cursor se fue de la pieza
		return
	if hud.shown != null:
		_cursor_desde = INF                                # si la cierran, no se vuelve a abrir hasta que el cursor cambie de casilla
		return
	if Time.get_ticks_msec() - _cursor_desde < ESPERA_DE_FICHA:
		return
	var u = _quien_se_ve(c[0], c[1])
	if u == null or not Game.on_map(u):
		return
	hud.show_unit(s, u)
	_por_cursor = u
	_ubicar_ficha()


# La ficha de detalle: la cámara baja y se acerca hasta dejar la pieza en el centro de la
# pantalla, de frente; a los lados, quién es y sus números (ver src/ui/detalle.gd).
var _en_detalle = null
var _marcas_antes = null                    # los resaltados del tablero, guardados mientras se mira la ficha de detalle
var _cara_antes = null                      # [id, hacia dónde miraba la pieza]

func ver_detalle(u = null) -> void:
	if u == null:
		u = hud.shown
	if u == null and sel != null:
		u = sel
	if u == null and tablero.hl.cursor != null:
		u = _quien_se_ve(tablero.hl.cursor[0], tablero.hl.cursor[1])
	if u == null or u.has("cosa") or hud.modal_open() or hud.talking() or not mode in ["idle", "move", "menu", "previa"]:
		return
	_poner_en_detalle(u)


# Con la tecla (o el mando): la ficha de quien esté bajo el cursor; si ahí no hay nadie, la
# del que está elegido.
func ver_detalle_del_cursor() -> void:
	var c = tablero.hl.cursor
	var u = _quien_se_ve(c[0], c[1]) if c != null else null
	ver_detalle(u if u != null and not u.has("cosa") else null)


func _poner_en_detalle(u: Dictionary) -> void:
	_devolver_cara()
	_en_detalle = u
	hud.show_detail(s, u)
	if not Game.on_map(u):
		return
	if _zoom_antes == null:
		_zoom_antes = tablero.zoom_goal()
	# mientras se la mira de cerca, la pieza gira hacia la cámara y el tablero queda sin marcas
	if _marcas_antes == null:
		_marcas_antes = {}
		for k in ["danger", "attack", "move", "heal", "path", "cursor", "targets", "tiro", "onda"]:
			_marcas_antes[k] = tablero.hl[k]
			tablero.hl[k] = null
	var v = tablero.views.get(u.id)
	var x: int = int(v.held.x) if v != null and v.held != null else int(u.x)
	var y: int = int(v.held.y) if v != null and v.held != null else int(u.y)
	if v != null:
		# de frente a la cámara, esté donde esté: 0 es mirar al sur, que es donde arranca la cámara
		var de_frente: float = [0.0, -PI / 2, PI, PI / 2][tablero.frente()]
		_cara_antes = [u.id, v.face, v.held.face if v.held != null else null]
		v.face = de_frente
		if v.held != null:
			v.held.face = de_frente                     # (en la mano manda la cara de la mano)
	var lugar: Vector2 = hud._det.centro()
	tablero.mirar_de_cerca(u.id, x, y, 0.42 if v != null and v.held != null else 0.0, hud._det.zoom(), lugar)
	_zoom_cerca = tablero.zoom_goal()


# De la ficha abierta a la de otro del mismo bando, en orden.
func _otra_ficha(paso: int) -> void:
	if _en_detalle == null or not hud.detail_open():
		return
	var lista: Array = s.units.filter(func(o): return o.team == _en_detalle.team and Game.on_map(o) and not o.has("cosa") and tablero.a_la_vista(o))
	if lista.size() < 2:
		return
	var i := 0
	for j in lista.size():
		if is_same(lista[j], _en_detalle):
			i = j
	sonido.tocar("pagina")
	_poner_en_detalle(lista[posmod(i + paso, lista.size())])


func _devolver_cara() -> void:
	if _cara_antes == null:
		return
	var v = tablero.views.get(_cara_antes[0])
	if v != null:
		v.face = _cara_antes[1]
		if v.held != null and _cara_antes[2] != null:
			v.held.face = _cara_antes[2]
	_cara_antes = null


func _cerrar_detalle() -> void:
	var u = _en_detalle
	_en_detalle = null
	tablero.soltar_camara()
	_devolver_cara()
	if _marcas_antes != null:
		for k in _marcas_antes:
			tablero.hl[k] = _marcas_antes[k]
		_marcas_antes = null
	var sigue = sel if sel != null else visto
	if sigue != null and Game.on_map(sigue) and mode in ["move", "menu", "idle", "previa"]:
		_acercar(sigue)                                     # vuelve al encuadre de la mini ficha
	elif u != null:
		_alejar()
		if mode in ["idle", "previa"] and Game.on_map(u):   # el cursor queda en el último que se miró
			point_at(u.x, u.y)
			tablero.focus(u.x, u.y)


# ---------- guardado ----------

func valid(d) -> bool:
	if not (d is Dictionary and d.get("v") == 2 and d.get("chapter") == chapter.id and d.get("units") is Array and d.get("result") == null and d.get("phase") == "player"):
		return false
	var filas: Array = chapter.get("rows", [])                  # si el mapa cambió de tamaño, esa partida ya no sirve
	match str(d.get("parte", "")):
		"sala": filas = chapter.sala.rows
		"boveda": filas = chapter.adentro.rows
	return filas.is_empty() or (int(d.get("h", 0)) == filas.size() and int(d.get("w", 0)) == str(filas[0]).length())


# Una partida a medio jugar de antes: de cuando la lealtad se llevaba de otra manera, o de
# cuando el registro del piso estaba en otra casilla (el dibujo ya lo muestra en la nueva).
func _al_dia(d: Dictionary) -> Dictionary:
	if d.has("legado") and not d.legado.has("leal"):
		Game._rehacer_lealtad(d.legado)
	var bocas: Array = chapter.get("breaches", [])
	for b in d.get("breaches", []):
		if not b.get("floor", false) or int(b.id) >= bocas.size():
			continue
		var x := int(bocas[int(b.id)].x)
		var y := int(bocas[int(b.id)].y)
		if x == b.x and y == b.y:
			continue
		var piso = d.tiles[y][x]                              # las dos casillas se cambian, con quien esté parado en ellas
		d.tiles[y][x] = d.tiles[b.y][b.x]
		d.tiles[b.y][b.x] = piso
		for u in d.units:
			if u.x == x and u.y == y:
				u.x = b.x
				u.y = b.y
			elif u.x == b.x and u.y == b.y:
				u.x = x
				u.y = y
		b.x = x
		b.y = y
	if d.has("ice"):
		Game._hielo_al_dia(d, chapter)
	if str(d.get("kind", "")) == "casco" and d.flags.get("solo", false) and not d.has("robot"):      # antes, quien salía solo iba atado a la esclusa
		Game._armar_robot(d, chapter.robot)
	if d.has("llaves"):                                       # antes, la bóveda pedía algo más que la tarjeta
		d.llaves = d.llaves.filter(func(k): return k.id == "tarjeta")
	return d


func checkpoint() -> void:
	saved = JSON.stringify(s)
	var f := FileAccess.open(_ruta_partida(), FileAccess.WRITE)
	if f != null:                        # sin dónde guardar se juega igual
		f.store_string(saved)
		f.close()


func clear_save() -> void:
	saved = ""
	if FileAccess.file_exists(_ruta_partida()):
		DirAccess.remove_absolute(_ruta_partida())


func load_save():
	if not FileAccess.file_exists(_ruta_partida()):
		return null
	var d = JSON.parse_string(FileAccess.get_file_as_string(_ruta_partida()))
	if not (d is Dictionary):
		return null
	d = Data.ints(d)
	return _al_dia(d) if valid(d) else null


# ---------- partida ----------

func new_game(semilla: int = 0) -> void:
	tablero.cam.sway = 0.0
	hud.show_title(false)
	hud.hide_end()
	clear_save()
	_logrados = []
	if semilla == 0:
		semilla = randi() & 0x7fffffff
	s = Game.create_game(chapter, semilla if semilla != 0 else 1, legado_de(cap))
	tablero.set_state(s)
	tablero.resize()
	_zoom_de_dedo()
	clear_selection()
	refresh()
	set_mode("busy")
	hud.voces = _voces()
	if s.has("despensa") and int(s.despensa) < 1:           # con la despensa vacía no hay nada que repartir
		Game.decidir(s, chapter, "racion", "ayuno")
		hud.sync(s)
	if _casco():                                            # lo que viene detrás de la nave no se adelanta
		tablero.casco.revelado = false
		hud.sin_objetivo = true
		hud.sync(s)
	if _motin():                                            # ni que la mesa se va a partir
		hud.sin_objetivo = true
		hud.sync(s)
	await scene("intro")
	if _motin():
		await play(Game.break_table(s))
	hud.sin_objetivo = false
	_ver_logros()                                           # si se saltó la charla, no se llegaron a ver los cuerpos
	if _casco():
		tablero.casco.revelado = true
		hud.sync(s)
	checkpoint()
	hud.sync(s)
	if _descanso() or _deshielo() or _cosecha() or _tunel() or _casco() or _helada() or _sacudida() or _motin():      # si se saltó la charla, la cámara todavía no llegó
		var c := _centro_de_arranque()
		if _sacudida(): tablero.zoom_to(tablero.sacudida.zoom_de_juego())      # se la vio entera: a las piezas
		tablero.focus(c.x, c.y, true)
	await cartel_de_turno()
	await begin_player_phase(true)


# Adónde mira la cámara al empezar: en la cubierta central, el medio del comedor, que es
# donde están todos; en el dormitorio, la tarima del centro; en la sala de agricultura, entre
# el árbol y la antesala.
func _centro_de_arranque() -> Vector2i:
	if _tunel():
		return Vector2i(int(s.carro.x) + 4, int(s.carro.y) + 1) if _en_el_tunel() else Vector2i(8, 8)
	if _cosecha():
		return Vector2i(int(s.w) / 2, 10)
	if _casco():
		return Vector2i(12, 13)
	if _helada():                                           # el dormitorio de carga, entero
		return Vector2i(6, 5)
	if _sacudida():                                         # el timón, en el medio de la nave
		return Vector2i(11, 23)
	if _motin():                                            # la mesa; en la bóveda, la baliza con la pasarela delante
		return Vector2i(12, 12) if _en_la_boveda() else Vector2i(24, 8)
	if not _descanso():
		return Vector2i(int(s.w) / 2, int(s.h) / 2)
	var de := Vector2i(int(s.w), int(s.h))
	var a := Vector2i.ZERO
	for y in int(s.h):
		for x in int(s.w):
			if Game.in_mess(s, x, y):
				de = Vector2i(mini(de.x, x), mini(de.y, y))
				a = Vector2i(maxi(a.x, x), maxi(a.y, y))
	return (de + a) / 2


func resume(state: Dictionary) -> void:
	tablero.cam.sway = 0.0
	hud.show_title(false)
	hud.hide_end()
	_logrados = []
	hud.voces = _voces()
	s = state
	if s.has("gust") and chapter.has("gust"):           # una partida guardada sigue con la racha de ahora
		s.gust = Data.ints(chapter.gust.duplicate(true))
	if s.has("breaches") and chapter.has("relief") and not s.has("relief"):
		s["relief"] = chapter.relief.duplicate(true)
	if s.has("breaches") and chapter.has("widen") and not s.has("widen"):
		s["widen"] = Data.ints(chapter.widen.duplicate(true))
	Game.al_dia(s)                                      # una partida de antes de la experiencia
	saved = JSON.stringify(s)
	tablero.casco.revelado = true
	tablero.set_state(s)
	tablero.resize()
	_zoom_de_dedo()
	clear_selection()
	refresh()
	set_mode("busy")
	await cartel_de_turno()
	for u in s.units:                                   # se cerró el juego con una habilidad por elegir
		if u.team == "player" and Game.on_map(u):
			while not Game.skill_options(u).is_empty():
				await elegir_habilidad(u)
	await begin_player_phase(true)


# El cartel que abre cada turno del jugador: el número de turno y, en chico, lo que antes
# estaba siempre a la vista (cuánto suelo queda y cuántos vecinos ya salieron).
func cartel_de_turno() -> void:
	if _deshielo():
		var falta: int = Game.thaw_in(s)
		var enteras: int = Game.pods(s).size()
		var texto := "Las cápsulas ya se abrieron: hay que limpiar la sala"
		if falta == 1:
			texto = "Las cápsulas se abren al final de este turno"
		elif falta > 1:
			texto = "Deshielo: faltan %d turnos · %s" % [falta, "queda 1 cápsula" if enteras == 1 else "quedan %d cápsulas" % enteras]
		await hud.banner("Turno %d" % s.turn, "player", texto)
		return
	if _descanso():
		var quedan: int = Game.rest_left(s)
		var sub := "Cambio de guardia al final de este turno" if quedan <= 1 else "Turno franco: quedan %d turnos" % quedan
		await hud.banner("Turno %d" % s.turn, "player", "%s · Cajas en el comedor: %d de %d" % [sub, Game.supplies_total(s), s.get("cajas", []).size()])
		return
	if _cosecha():
		var salvada: int = Game.food_of(s)
		var texto := "Comida a salvo: %s · Canteros sanos: %d" % ["ninguna caja" if salvada == 0 else ("1 caja" if salvada == 1 else "%d cajas" % salvada), Game.beds_in(s, "sano")]
		if s.flags.get("arrasada", false):
			var quedan: int = Game.closing_in(s)
			texto = "%s · Todavía adentro: %d" % ["La compuerta se cierra al final de este turno" if quedan <= 1 else "La compuerta se cierra en %d turnos" % quedan, Game.still_inside(s).size()]
		elif not Game.colossus_tiles(s).is_empty():
			texto = "Cruza la sala al final de este turno: hay que despejar lo marcado"
		elif Game.rumbles(s):
			texto = "Algo grande golpea el casco desde afuera"
		await hud.banner("Turno %d" % s.turn, "player", texto)
		return
	if _tunel():
		var texto := ""
		var golpes := Hud._plural(int(s.puerta.hp), "golpe", "golpes") if s.has("puerta") else ""
		if _en_el_tunel():
			var abiertas: int = Game.open_breaches(s).size()
			var llega: int = Game.prey_in(s)
			texto = "Grietas abiertas: %d de %d · %s" % [abiertas, Game.hull_max(s), "El perforador llega a la bodega en %s" % Hud._plural(llega, "turno", "turnos") if llega > 0 else ("A la puerta de la bodega le quedan %s" % golpes if golpes != "" else "El perforador ya está en la bodega")]
		elif Game.opening(s) == "cuenta":
			var quedan: int = int(s.apertura.quedan)
			texto = "%s · Todavía adentro: %d" % ["La antesala se abre al vacío al final de este turno" if quedan <= 1 else "La antesala se abre al vacío en %d turnos" % quedan, Game.still_in_hall(s).size()]
		elif Game.opening(s) == "detenida":
			var quedan: int = int(s.apertura.quedan)
			texto = "Tira la segunda puerta al final de este turno" if quedan <= 1 else "Quedan %d turnos antes de que tire la segunda puerta" % quedan
		elif Game.fell(s):
			texto = "Falta limpiar la sala: %s" % Hud._plural(Game._bichos_en_pie(s), "bicho en pie", "bichos en pie")
		elif not Game.unit_by_id(s, "mayor").get("coraza", true):
			texto = "El perforador está aturdido: la garganta queda a la vista solo este turno"
		else:
			texto = "A la puerta de la bodega le quedan %s" % golpes
		await hud.banner("Turno %d" % s.turn, "player", texto)
		return
	if _casco():
		var cerradas: int = s.breaches.size() - Game.open_breaches(s).size()
		var texto := "Grietas soldadas: %d de %d" % [cerradas, s.breaches.size()]
		if s.flags.get("soldadas", false):
			texto = "Las tres grietas están soldadas · Afuera todavía: %d" % _afuera().size()
		await hud.banner("Turno %d" % s.turn, "player", texto)
		return
	if _helada():
		await hud.banner("Turno %d" % s.turn, "player", Hud.lo_que_falta_del_frio(s))
		return
	if _sacudida():
		var aprieta: bool = Game.roll_in(s) == 1 or Game.stand_in(s) == 1
		await hud.banner("Turno %d" % s.turn, "floor" if aprieta else "player", Hud.lo_que_viene(s))
		return
	if _motin():
		if not _en_la_boveda():                             # ahí adentro no hay turnos
			await hud.banner("Turno %d" % s.turn, "player", Hud.lo_que_falta_del_motin(s))
		return
	if _nave():
		var racha: int = Game.gust_in(s) if s.flags.get("sawGust", false) else -1      # de la racha no se habla hasta que la avisan
		var sub := "Aberturas sin sellar: %d" % Game.open_breaches(s).size()
		if racha == 0:
			sub += " · Descompresión al final de este turno"
		elif racha > 0:
			sub += " · Descompresión en %s" % ("1 turno" if racha == 1 else "%d turnos" % racha)
		await hud.banner("Turno %d" % s.turn, "player", sub)
		return
	var filas: int = s.h - s.fallen
	var suelo: String = "Queda 1 fila de suelo" if filas == 1 else "Quedan %d filas de suelo" % filas
	await hud.banner("Turno %d" % s.turn, "player", "%s · Vecinos a salvo: %d/%d" % [suelo, s.escapedNpc, s.npcNeeded])


# Los de la tripulación que siguen en el casco.
func _afuera() -> Array:
	return s.units.filter(func(u): return u.team == "player" and Game.on_map(u) and not u.has("cosa"))


# ---------- escenas ----------

# Una escena del guion del capítulo. Las líneas se dicen de corrido hasta que una pide una
# decisión (elige): ahí se pregunta, la partida queda como se decidió (Game.decidir) y la
# escena sigue. Por eso cada condición se mira recién al llegar a su línea: lo que se dice
# después de una decisión puede depender de ella. Si el jugador salta la escena se saltea lo
# que falta por decir, pero las decisiones se le preguntan igual.
func scene(nombre: String) -> void:
	await _escena(chapter.script.get(nombre, []))


# Lo mismo, con las líneas en la mano (las conversaciones de la mesa no están en el guion).
func _escena(lineas: Array) -> void:
	var filas: String = "se suelta una fila" if s.fallPerTurn == 1 else "se sueltan %d filas" % s.fallPerTurn
	var gente := "%d vecino%s" % [s.npcNeeded, "" if s.npcNeeded == 1 else "s"]
	var tanda := []
	var hubo := false
	var saltada := false
	var hablo := ""                                         # el último que habló: a eso contesta otro (otro: true)
	_arriba_se_oye = false
	for l in lineas:
		if str(l.get("fx", "")) in ["telon", "mapa"]:       # las líneas se juntan antes de decirse: desde acá, dónde pasa lo que sigue
			_arriba_se_oye = l.fx == "telon"
		if l.get("si", []).any(func(c): return not _cumple(c)):
			continue
		if l.has("elige"):
			if not saltada and await _decir(tanda):
				hubo = true
				saltada = hud.saltada()
			tanda = []
			if l.has("solo"):                               # no hay nada que elegir: queda decidido
				Game.decidir(s, chapter, str(l.elige), l.solo)
				continue
			if l.get("bajan", false):
				await _elegir_grupo(l)
			elif l.get("parejas", false):
				await _elegir_parejas(l)
			elif l.get("varios", false):
				await _elegir_pasajeros(l)
			else:
				await _decidir(l)
			hubo = true
			continue
		var linea: Dictionary = l.duplicate()
		if l.has("who"):
			var por_radio: bool = l.get("radio", false)
			if l.who is Array:
				var quienes: Array = l.who
				if l.get("otro", false):                    # nadie se contesta solo
					quienes = l.who.filter(func(id): return str(id) != hablo)
				linea.who = _voz(quienes, por_radio)    # de varios candidatos, el primero que siga en el mapa
			elif str(l.who) == "@rescata":              # quien va por refuerzos, y quien lleva el señuelo
				linea.who = str(s.get("rescate", {}).get("por", ""))
			elif str(l.who) == "@rocia":
				linea.who = _quien_rocia()
			elif str(l.who) == "@intruso":              # quien se llevó la tarjeta del capitán, sea quien sea
				linea.who = str(s.get("intruder", {}).get("id", ""))
			elif str(l.who) == "@contra":               # quien va atado con el capitán y le discute
				linea.who = str(s.get("contra", ""))
			elif str(l.who) == "@antena":
				linea.who = str(s.get("antena", {}).get("por", ""))
			elif str(l.who) in ["@sostiene", "@sostenido"]:      # al final de la sacudida: quien sostuvo a alguien, y a quién
				linea.who = _la_mano()[0 if str(l.who) == "@sostiene" else 1]
			elif str(l.who) == "@piloto":               # quien tiene el control de la gravedad
				linea.who = str(s.get("piloto", ""))
			elif str(l.who) == "@por":                  # quien acaba de despertar a alguien
				linea.who = _quien_lo_saco()
			elif str(l.who) == "@manda":                # en el motín: quien manda, quien leyó los registros…
				linea.who = str(s.get("manda", ""))
			elif str(l.who) == "@lector":
				linea.who = Game.reader(s)
			elif str(l.who) == "@abrio":                # …quien abrió la bóveda, y quien no apartó el arma
				linea.who = str(s.get("abrio", ""))
			elif str(l.who) == "@remata":
				linea.who = str(s.get("suceso", {}).get("remata", ""))
			var quien = hud.quien_habla(s, linea.who)
			if quien != null and not _arriba_se_oye and (Game.upstairs(s, str(linea.who)) or (quien.get("voz", false) and not _es_voz(str(linea.who)))):
				continue
			if quien == null or not quien.alive or (quien.get("reserva", false) and not por_radio):
				continue
			hablo = str(linea.who)
		linea.text = _con_datos(str(l.get("text", ""))).replace("{vecinos}", gente).replace("{filas}", filas)
		tanda.append(linea)
	if not saltada and await _decir(tanda):
		hubo = true
	if hubo:
		await _fin_de_escena()


# Con el telón (el puente, la mesa) hablan también los que se quedaron arriba (s.arriba); en el
# mapa, solo los que bajaron: hasta ahí la radio no llega.
var _arriba_se_oye := false


# De quién se está hablando cuando despierta alguien (s.ultimo), y quién lo sacó de la cuna.
func _quien_lo_saco() -> String:
	var n = Game.unit_by_id(s, str(s.get("ultimo", "")))
	return str(n.get("por", "")) if n != null else ""


# Dice una tanda de líneas. false si no había nada que decir.
func _decir(lines: Array) -> bool:
	if not lines.any(func(l): return str(l.text) != ""):
		return false
	hud.toast("")
	await hud.say(s, lines, _enfocar)
	return true


# Una decisión del guion (ver «las decisiones» en game.gd): { elige: clave, titulo, nota,
# opciones: [{ v, name, text, marca }] }. La opción con marca es la que queda señalada.
func _decidir(l: Dictionary) -> void:
	var opciones := []
	var marca := 0
	var pilla := ""
	if s.has("respuestas") and Game.caught(s, str(l.elige)):      # lo que se sabe de más si se niega
		pilla = "%s tiene el registro que lo desmiente." % str(Game.unit_by_id(s, str(s.contra)).name)
	for o in l.get("opciones", []):
		if o.get("si", []).any(func(c): return not _cumple(c)):
			continue
		if o.get("marca", false):
			marca = opciones.size()
		opciones.append({"id": str(int(o.v)) if (o.v is float or o.v is int) else str(o.v), "name": _con_datos(str(o.get("name", ""))), "text": _con_datos(str(o.get("text", "")))})
	if opciones.is_empty():
		return
	var v: String = await hud.decide(_con_datos(str(l.get("titulo", ""))), _con_datos(str(l.get("nota", ""))).replace("{pilla}", pilla).strip_edges(), opciones, marca)
	Game.decidir(s, chapter, str(l.elige), int(v) if v.is_valid_int() else v)
	tablero.set_state(s)                                    # la sala queda como se decidió
	tablero.resize()
	refresh()


# Quiénes suben al carro (elige: carro, varios: true): una ficha por tripulante.
func _elegir_pasajeros(l: Dictionary) -> void:
	var r: Dictionary = Game.riders(s)
	var van: Array = Game.default_riders(s)
	if r.elige.size() > int(r.cuantos):                     # si suben todos, no hay nada que elegir
		var gente: Array = r.elige.map(func(id): return Game.unit_by_id(s, id))
		var notas := {}
		for u in gente:
			if Game.class_of(u).get("seals", false):
				notas[u.id] = "Suelda las grietas"
			elif int(Game.class_of(u).get("heal", 0)) > 0:
				notas[u.id] = "Cura a los demás"
			elif u.cls == "artillero":
				notas[u.id] = "Golpea a dos en línea"
		van = await hud.choose_riders(_con_datos(str(l.titulo)), _con_datos(str(l.get("nota", ""))), gente, int(r.cuantos), van, notas)
	Game.decidir(s, chapter, "carro", ",".join(van))
	tablero.set_state(s)
	tablero.resize()
	refresh()


# Quiénes bajan a la cubierta de carga (elige: bajan, bajan: true). Cada ficha dice qué aporta y
# qué piensa del capitán: es lo que le va a contar a quien despierte.
func _elegir_grupo(l: Dictionary) -> void:
	var gente: Array = Game.can_go(s).map(func(id): return hud.quien_habla(s, id))
	var notas := {}
	for u in gente:
		var cual: String = Game.version_of(s, u)
		notas[u.id] = {"capitan": "Confía en el capitán", "contra": "Desconfía del capitán", "duda": "No toma partido"}.get(cual, "")
	var van: Array = Game.default_down(s)
	var lugar: String = hud.lugar_del_telon() if hud.telon_open() else ""
	hud.al_mapa = true                                      # primero, el mapa
	while hud.al_mapa:
		await _ver_antes_el_mapa()
		van = await hud.choose_riders(_con_datos(str(l.titulo)), _con_datos(str(l.get("nota", ""))), gente, int(s.grupo.cupo), van, notas, "Bajar", true)
	if lugar != "":
		hud.telon(true, lugar)
	Game.decidir(s, chapter, "bajan", ",".join(van))
	tablero.set_state(s)
	tablero.resize()
	refresh()


# La vista previa: el mapa, antes de elegir quiénes van. Se lo recorre y se mira a cada enemigo como
# en la partida, pero no hay a quién mover: los nuestros no están, y en azul se ve dónde van a
# aparecer. El menú de una casilla vacía lleva a elegirlos (modo "previa"; ver open_map_menu).
var _en_previa := false

func _ver_antes_el_mapa() -> void:
	tablero.ocultos = {"player": true}
	_en_previa = true
	if hud.telon_open():
		var c := _centro_de_arranque()
		tablero.focus(c.x, c.y, true)
		await hud.telon(false)
	set_mode("previa")
	clear_selection()
	if tablero.hl.cursor == null:
		point_at(int(s.grupo.lugares[0][0]), int(s.grupo.lugares[0][1]))
	hud.toast("Vista previa. El menú de una casilla vacía: seleccionar personajes.", 9000.0)
	while _en_previa:
		await get_tree().process_frame
	hud.toast("")
	clear_selection()
	set_mode("busy")


# Del mapa a elegir quiénes van.
func seleccionar_personajes() -> void:
	if not _en_previa:
		return
	close_map_menu()
	danger = false
	sonido.tocar("menu")
	_en_previa = false


# Cómo se llaman los que quedaron a la deriva por eso: racha, sala o lanzado (ver s.cuerpos).
func _cuerpos_de(como: String) -> Array:
	return s.get("cuerpos", []).filter(func(c): return str(c.get("como", "")) == como).map(func(c): return str(c.name))


# Quién va atado con quién (elige: parejas): se tocan dos y cambian de lugar.
func _elegir_parejas(l: Dictionary) -> void:
	var parejas: Array = Game.default_pairs(s)
	var libres: Array = parejas.filter(func(p): return not Game.fixed_pair(s).has(p[0]))
	if libres.reduce(func(n, p): return n + p.size(), 0) > 2:      # con una sola pareja, o uno solo, no hay nada que elegir
		var gente := {}
		var notas := {}
		for p in parejas:
			for id in p:
				var u: Dictionary = Game.unit_by_id(s, id)
				gente[id] = u
				if u.get("preso", false):
					notas[id] = "Sale del calabozo"
				elif Game.class_of(u).get("seals", false):
					notas[id] = "Suelda las grietas"
				elif int(Game.class_of(u).get("heal", 0)) > 0:
					notas[id] = "Cura a los demás"
				elif Game.spray_of(s, u) > 0:
					notas[id] = "Lleva la espuma"
				elif u.get("aerosol", false):
					notas[id] = "Lleva su espuma"
		var impar: String = " Son impares: el último va sin cable, y a ese no lo sostiene nadie." if gente.size() % 2 else ""
		parejas = await hud.choose_pairs(_con_datos(str(l.titulo)), _con_datos(str(l.get("nota", ""))) + impar, parejas, gente, 0 if Game.fixed_pair(s).is_empty() else 1, notas)
	Game.decidir(s, chapter, "parejas", Game.write_pairs(parejas))
	tablero.set_state(s)
	tablero.resize()
	refresh()


# Quien lleva el señuelo y la espuma: la operadora, su relevo o quien cargó con su mochila.
func _quien_rocia() -> String:
	for u in s.units:
		if u.team == "player" and u.alive and (int(Game.class_of(u).get("apoyo", 0)) > 0 or u.get("aerosol", false)):
			return str(u.id)
	return ""


# Cómo nombra quien da la orden las cápsulas que hay en la tarima: por su número y por
# quién duerme adentro ("Cápsulas uno y dos: la operadora de radio y el infante"). Si están
# todas, solo los números.
func _capsulas_dichas() -> String:
	var numeros := ["uno", "dos", "tres", "cuatro", "cinco"]
	var todas := Game.pod_defs(s, chapter)
	var cuales := []
	var quienes := []
	for i in range(todas.size()):
		if Game.unit_by_id(s, str(todas[i].id)) == null:
			continue
		cuales.append(numeros[i] if i < numeros.size() else str(i + 1))
		quienes.append(str(todas[i].wakes.get("rol", todas[i].wakes.name)))
	if cuales.is_empty():
		return "Ninguna cápsula"
	var dicho := "%s %s" % ["Cápsula" if cuales.size() == 1 else "Cápsulas", _lista(cuales)]
	if cuales.size() == todas.size():
		return dicho
	return "%s: %s" % [dicho, _lista(quienes)]


# Lo que una línea dice de esta partida: cuántas cápsulas se despiertan, cuánto dura el
# deshielo y cuántos siguen dormidos en las cunas frías. Y de la anterior (_con_legado).
func _con_datos(texto: String) -> String:
	if not texto.contains("{"):
		return texto
	var numeros := ["ninguno", "uno", "dos", "tres", "cuatro", "cinco", "seis", "siete", "ocho", "nueve", "diez"]
	if s.has("thaw"):
		var min: int = int(s.thaw.turns)
		var frios: int = s.get("sleepers", []).size()
		texto = (texto.replace("{capsulas}", _capsulas_dichas())
			.replace("{minutos}", numeros[min].capitalize() if min < numeros.size() else str(min))
			.replace("{turnos}", numeros[min] if min < numeros.size() else str(min))
			.replace("{frios}", "un dormido" if frios == 1 else "%s dormidos" % (numeros[frios] if frios < numeros.size() else str(frios))))
	if _descanso():
		texto = _con_descanso(texto)
	if _casco():
		texto = _con_casco(texto)
	if _sacudida():
		var mano := _la_mano()
		var piloto = Game.pilot(s)
		texto = (_con_casco(texto).replace("{sostiene}", _nombre(mano[0])).replace("{sostenido}", _nombre(mano[1]))
			.replace("{piloto}", str(piloto.name) if piloto != null else "")
			.replace("{racimos}", _en_letras(s.racimos.size()))
			.replace("{perdido}", _nombre(str(s.get("perdido", {}).get("quien", "")))))
	if _helada():
		var amparo = Game.unit_by_id(s, "amparo")
		var saco = hud.quien_habla(s, _quien_lo_saco())
		texto = (texto.replace("{bajan}", _en_letras(mini(int(s.grupo.cupo), Game.can_go(s).size()))).replace("{por}", str(saco.name) if saco != null else "")
			.replace("{dormidos}", _lista(s.cunas.filter(func(q): return not q.get("hace_falta", false)).map(func(q): return str(q.def.name))))
			.replace("{cargas}", _en_letras(Game.charges_total(amparo) if amparo != null else 0))
			.replace("{cayeron}", "%s %s" % ["Cayó" if _cayeron().size() == 1 else "Cayeron", _lista(_cayeron())]))
	if s.has("despensa"):                                   # lo que queda, con lo que ya está en el comedor
		var hay: String = _cajas_dichas(int(s.despensa) + (int(Game.supplies(s).get("raciones", 0)) if _descanso() else 0)) + " de comida"
		texto = texto.replace("{despensa}", _mayuscula(hay) if texto.begins_with("{despensa}") else hay)
	if _cosecha():
		texto = texto.replace("{comida}", _mayuscula(_cajas_dichas(Game.food_of(s))))
	if _motin():
		texto = _con_motin(texto)
	if _tunel():
		var nombre := func(id: String) -> String:
			var u = Game.unit_by_id(s, id)
			return str(u.name) if u != null else ""
		texto = (texto.replace("{rescata}", nombre.call(str(s.rescate.por))).replace("{rocia}", nombre.call(_quien_rocia()))
			.replace("{despierta}", _lista(Game.to_wake(s).map(func(d): return str(d.name))))
			.replace("{casco}", _en_letras(Game.hull_max(s))).replace("{espuma}", _en_letras(int(s.espuma)))
			.replace("{grietas}", _mayuscula(_grietas_dichas(Game.open_breaches(s).size()))))
	elif texto.contains("{grietas}"):
		texto = texto.replace("{grietas}", _mayuscula(_grietas_dichas(_grietas())))
	if texto.contains("adentro}"):                          # los que quedaron en la antesala; antes de que se abra, los que siguen ahí
		var quienes: Array = _nombres(Game.left_in_hall(s)) if Game.opening(s) != "cuenta" else _siguen_adentro()
		texto = texto.replace("{adentro}", _lista(quienes)).replace("{cuantos_adentro}", "una persona" if quienes.size() == 1 else "%s personas" % _en_letras(quienes.size()))
	return _con_legado(texto)


# Lo que una línea dice del casco: quién discute, a quién se llevó el vacío, cuántas grietas
# quedaron, quién cayó y cómo cayó la última respuesta del capitán.
func _con_casco(texto: String) -> String:
	var contra = Game.unit_by_id(s, str(s.contra))
	var cambios := {true: [], false: []}
	for u in s.units:
		if s.get("cambio", {}).has(u.id):
			cambios[s.cambio[u.id] > 0].append(str(u.name))
	var dicho := ""
	if not cambios[true].is_empty():
		dicho = "%s %s más en el capitán." % [_lista(cambios[true]), "confía" if cambios[true].size() == 1 else "confían"]
	if not cambios[false].is_empty():
		var nombres := _lista(cambios[false])
		dicho += (" %s, menos." % nombres) if dicho != "" else "%s %s menos en el capitán." % [nombres, "confía" if cambios[false].size() == 1 else "confían"]
	return (texto.replace("{contra}", str(contra.name) if contra != null else "").replace("{cambio}", dicho)
		.replace("{cuerpos}", _lista(s.get("cuerpos", []).map(func(c): return str(c.name))))\
		.replace("{barridos}", _lista(_cuerpos_de("sala"))).replace("{de_la_antesala}", _lista(_cuerpos_de("antesala"))).replace("{lanzado}", _lista(_cuerpos_de("lanzado"))).replace("{cayeron}", "%s %s" % ["Cayó" if _cayeron().size() == 1 else "Cayeron", _lista(_cayeron())])
		.replace("{abiertas}", _grietas_dichas(Game.open_breaches(s).size())))


# Lo que una línea dice del motín: quién manda, quién se le planta, cuántos se irían y quiénes se fueron.
func _con_motin(texto: String) -> String:
	var nombre := func(id) -> String: return str(_nombres([id])[0]) if str(id) != "" else ""
	var van := func(n: int) -> String:
		var letras: String = "uno" if n == 1 else _en_letras(n)
		return "no se va nadie" if n == 0 else ("se va uno" if n == 1 else "se van %s" % letras)
	var suceso: Dictionary = s.get("suceso", {})
	var saco := str(s.get("legado", {}).get("relevos", {}).get("duarte", {}).get("por", ""))
	var letras := ["ninguno", "uno", "dos", "tres", "cuatro", "cinco", "seis", "siete", "ocho", "nueve", "diez", "once", "doce", "trece"]
	var en_letras := func(n: int) -> String: return letras[n] if n < letras.size() else str(n)
	var lado := func(cual: String, jefe: String) -> String:
		return _lista(_nombres(Game.side_ids(s, cual).filter(func(id): return id != jefe)))
	return (texto.replace("{manda}", nombre.call(s.manda)).replace("{contra}", nombre.call(s.contra)).replace("{lector}", nombre.call(Game.reader(s)))
		.replace("{van_calla}", van.call(Game.leaving(s, false))).replace("{van_verdad}", van.call(Game.leaving(s, true)))
		.replace("{mision}", lado.call("mision", s.manda)).replace("{planeta}", lado.call("planeta", s.contra))
		.replace("{vivos}", en_letras.call(_cuantos_viven())).replace("{muertos}", en_letras.call(Game.dead_crew(s)))
		.replace("{desperto}", nombre.call(saco)).replace("{guardianes}", _lista(_nombres(Game.keepers(s))))
		.replace("{caido}", nombre.call(suceso.get("caido", ""))).replace("{remata}", nombre.call(suceso.get("remata", "")))
		.replace("{murieron}", _lista(_murieron_aqui())))


# Cuántos quedan con vida, contando a quien mira sin pelear (Vera, mientras viva Clara).
func _cuantos_viven() -> int:
	return Game.crew(s).size() + _voces().keys().filter(func(id): return not s.units.any(func(u): return str(u.id) == str(id))).size()


# Los que no salen vivos del motín: el enjambre los encontró en el piso, o no fue el enjambre.
func _murieron_aqui() -> Array:
	return s.units.filter(func(u): return u.team != "enemy" and not u.alive and not u.get("caido", false)).map(func(u): return str(u.name))


# Cómo se llaman, estén en este capítulo o hayan muerto antes.
func _nombres(ids: Array) -> Array:
	var caidos: Array = s.get("legado", {}).get("caidos", [])
	return ids.map(func(id):
		var u = Game.unit_by_id(s, str(id))
		if u != null:
			return str(u.name)
		for c in caidos:
			if str(c.id) == str(id):
				return str(c.name)
		return str(id))


# Con la cuenta corriendo: quiénes no salieron todavía, sin contar al capitán.
func _siguen_adentro() -> Array:
	return Game.still_in_hall(s, Game.unit_by_id(s, Game.CAPITAN)).map(func(u): return str(u.name))


# Los que murieron en este capítulo.
func _cayeron() -> Array:
	return s.units.filter(func(u): return u.team == "player" and not u.alive).map(func(u): return str(u.name))


# Las grietas que quedan abiertas en la garganta; después, las que dejó.
func _grietas() -> int:
	return Game.open_breaches(s).size() if _tunel() else int(s.get("legado", {}).get("grietas", 0))


static func _grietas_dichas(n: int) -> String:
	return "%s %s" % [_en_letras(n), "grieta" if n == 1 or n == 0 else "grietas"]


static func _cajas_dichas(n: int) -> String:
	return "una caja" if n == 1 else "%s %s" % [_en_letras(n), "caja" if n == 0 else "cajas"]


static func _mayuscula(texto: String) -> String:
	return texto.left(1).to_upper() + texto.substr(1)


# Un número chico, en letras y en femenino ("una", "dos"…); de once en adelante, en cifras.
static func _en_letras(n: int) -> String:
	var numeros := ["ninguna", "una", "dos", "tres", "cuatro", "cinco", "seis", "siete", "ocho", "nueve", "diez"]
	return numeros[n] if n >= 0 and n < numeros.size() else str(n)


# Lo que una línea dice del descanso: las cajas que hay en el comedor, las compuertas que
# quedaron abiertas, lo que leyó quien se llevó la tarjeta y las sillas vacías de la mesa.
func _con_descanso(texto: String) -> String:
	var cajas: int = Game.supplies_total(s)
	var abiertas: int = Game.open_doors(s)
	var pruebas: int = s.get("pruebas", []).size()
	var vacias: int = _bajas_de_antes().size()
	var it = Game.intruder(s)
	return (texto.replace("{cajas}", "Una caja" if cajas == 1 else "%s cajas" % _en_letras(cajas).capitalize())
		.replace("{abiertas}", "una compuerta" if abiertas == 1 else "%s compuertas" % _en_letras(abiertas))
		.replace("{npruebas}", "un registro" if pruebas == 1 else "%s registros" % (_en_letras(pruebas) if pruebas > 0 else "cero"))
		.replace("{intruso}", str(it.name) if it != null else "Alguien")
		.replace("{sillas}", "Hay una silla vacía" if vacias == 1 else "Hay %s sillas vacías" % _en_letras(vacias)))


var _telon_queda := false                   # al terminar la escena, el telón no se levanta (lo saca quien la pidió)

# Lo que una escena pudo dejar a medias (el jugador la puede saltar): el telón bajo, el
# enjambre escondido o las luces de la sala prendidas.
func _fin_de_escena() -> void:
	tablero.ocultos = {}
	tablero.huerta.admirar = false
	if _casco():
		tablero.casco.bajar_la_vista()
	if s.get("dark", false):
		tablero.luces(s.flags.get("thawed", false))
	if _en_la_boveda():
		tablero.boveda.encender()
		_soltar_la_vista()
	if hud.telon_open() and not _telon_queda:
		await hud.telon(false)


# Lo que una línea hace en la pantalla antes de decirse (ver src/data/nave2.js).
func _efecto(line: Dictionary, u = null) -> void:
	match str(line.get("fx", "")):
		"telon":
			hud.telon(true, str(line.get("lugar", "")))
		"mapa":                                             # la sala, con las luces prendidas y nadie más a la vista
			tablero.ocultos = {"enemy": true}
			if s.get("dark", false):
				tablero.luces(true, true)
			if _cosecha() or _tunel() or _helada() or _sacudida() or _motin() or s.get("kind") == "brecha":         # la plaga ya está a la vista: de eso se habla
				tablero.ocultos = {}
			if _casco():                                    # lo primero que se ve es la nave; quién anda por ella, después
				if hud.telon_open():
					tablero.casco.solo_la_nave = true
				else:
					tablero.ocultos = {}
					tablero.casco.solo_la_nave = false
				tablero.casco.bajar_la_vista()
				var c := _centro_de_arranque()
				tablero.focus(c.x, c.y, true)
				if tablero.casco.solo_la_nave:
					tablero.ocultos = {"enemy": true}
			elif _tunel():
				if str(line.get("at", "")) == "mayor":
					tablero.focus(int(s.mayor.x) - 3, int(s.mayor.y), true)
				else:
					var c := _centro_de_arranque()
					tablero.focus(c.x, c.y, true)
			elif _sacudida():                                # las cinco salas, enteras
				tablero.zoom_to(tablero.sacudida.zoom_entera())
				var c := _centro_de_arranque()
				tablero.focus(c.x, c.y, true)
			elif _descanso() or _cosecha() or _helada() or _motin():      # la cubierta: el comedor, que es donde están todos
				var c := _centro_de_arranque()
				tablero.focus(c.x, c.y, true)
			else:
				tablero.focus(int(s.w) / 2, int(s.h) / 2, true)
			await tablero.pause(60)
			await hud.telon(false)
		"cuerpos", "estela", "planeta":                     # la cámara levanta la vista del casco
			if hud.telon_open():
				await hud.telon(false)
			await tablero.casco.mirar(str(line.fx))
			if line.fx == "cuerpos":
				_ver_logros()
		"gancho":                                           # se abre el mosquetón, y el cable se recoge
			sonido.tocar("apoya", 2.0, 1.5)
			await tablero.pause(420)
		"apagon":                                           # se corta la luz, y lo que ya estaba adentro se deja ver
			tablero.luces(false)
			tablero.shake(260)
			await tablero.pause(1100)
			tablero.ocultos = {}
			sonido.tocar("alarma", -5.0)
			await tablero.pause(350)
		"sacudon":                                          # algo agarra la nave, y se frena de golpe
			sonido.tocar("estrella", -1.0, 0.7)
			hud.sacudir()
			await tablero.pause(900)
		"vuelco":                                           # con el telón bajo: la nave se da vuelta por primera vez
			sonido.tocar("giro", 1.0, 0.9)
			hud.sacudir()
			await tablero.pause(350)
			sonido.tocar("golpe_fuerte", 1.0, 0.8)
			hud.sacudir()
			await tablero.pause(1000)
		"golpe":                                            # algo choca contra la nave y salta la alarma, sin nada escrito
			hud.callar(true)
			sonido.tocar("golpe_fuerte", 2.0, 0.7)
			hud.sacudir()
			tablero.shake(300)
			await tablero.pause(450)
			sonido.tocar("alarma", -2.0)
			await tablero.pause(900)
			hud.callar(false)
		"alarma":                                           # la sirena, y la sala en rojo
			sonido.tocar("sirena", -2.0)
			tablero.shake(300)
			await tablero.pause(700)
		"temblor":                                          # algo golpea el casco: el piso tiembla
			await tablero.huerta.anim_temblor()
		"marca":                                            # se ve por dónde va a cruzar y dónde va a caer el árbol
			await tablero.huerta.anim_marca()
		"pasillo":                                          # el pasillo de servicio, donde anda quien lleva la tarjeta
			if hud.telon_open():
				await hud.telon(false)
			var it = Game.intruder(s)
			if it != null and Game.on_map(it):
				await tablero.focus(it.x, it.y, true)
			elif s.has("intruder"):
				await tablero.focus(int(s.intruder.x), int(s.intruder.y), true)
		"pasa":                                             # se levanta de la mesa y va a pararse de un lado
			if u != null and not hud.telon_open() and Game.places(s).has(str(u.id)):
				var a: Array = Game.places(s)[str(u.id)]
				var va := [{"id": u.id, "de": [u.x, u.y], "a": [a[0], a[1]]}]
				u.x = a[0]
				u.y = a[1]
				u.dir = [a[2], 0]
				tablero.motin.anim_bandos(va)
		"oscuro":                                           # se abrió la puerta, y adentro no se ve nada
			tablero.boveda.apagar()
			_mirar_la_baliza()
			if hud.telon_open():
				await hud.telon(false)
		"late":
			if tablero.boveda.vista == null:
				_mirar_la_baliza()
			await tablero.boveda.latir()
		"entran":                                           # por la puerta que quedó abierta
			_mirar_la_puerta()
			await tablero.pause(900)
			await tablero.boveda.entrar()
		"cierra":
			await tablero.boveda.cerrar()
		"rodean":                                           # y al darse vuelta, ya están todos ahí
			_mirar_la_baliza()
			await tablero.pause(1900)
		"esclusa":                                          # se oye desde el comedor, y su retrato se va
			sonido.tocar("racha", -4.0, 0.72)
			if _motin():
				hud.sacar_cara(str(s.contra if s.gana == "mision" else s.manda))
			if s.has("intruder"):
				hud.sacar_cara(str(s.intruder.id))
			await tablero.pause(1500)


# Los que cayeron antes de este capítulo (sin contar a quien quedó dormido en una sala perdida).
func _bajas_de_antes() -> Array:
	return s.get("legado", {}).get("caidos", []).filter(func(c): return not c.get("dormido", false))


# En la bóveda, la cámara baja casi hasta el piso para que la baliza se vea entera, con las paredes detrás.
var _zoom_vista = null                      # el zoom de antes

func _mirar_la_baliza() -> void:
	if _zoom_vista == null:
		_zoom_vista = tablero.zoom_goal()
	var b: Dictionary = s.adentro.baliza
	tablero.mirar_de_lejos((int(b.x0) + int(b.x1) + 1) / 2.0, (int(b.y0) + int(b.y1) + 1) / 2.0 + 2.0, clampf(float(tablero._css.y) / 17.0, 30.0, 62.0), 0.5)


# A espaldas de la tripulación: la puerta por la que entraron.
func _mirar_la_puerta() -> void:
	if _zoom_vista == null:
		_zoom_vista = tablero.zoom_goal()
	var b: Dictionary = s.adentro.baliza
	tablero.mirar_de_lejos((int(b.x0) + int(b.x1) + 1) / 2.0, (int(b.y0) + int(b.y1) + 1) / 2.0 + 11.6, tablero._focal / 11.0, 0.44, PI)


func _soltar_la_vista() -> void:
	if _zoom_vista == null:
		return
	tablero.zoom_to(_zoom_vista)
	_zoom_vista = null
	tablero.soltar_camara()


# Una condición del motín (ver src/data/motin.js); null si no es de las suyas.
func _cumple_el_motin(cond: String) -> Variant:
	var par := cond.split(":")
	var que: String = par[0]
	var id: String = par[1] if par.size() > 1 else ""
	var suceso: Dictionary = s.get("suceso", {})
	var sigue := func(quien: String) -> bool:
		var u = Game.unit_by_id(s, quien) if quien != "" else null
		return u != null and u.alive and not u.get("ejecutado", false)
	match que:
		"hay_manda": return s.manda != ""
		"manda": return s.manda != "" and s.manda == id
		"hay_contra": return s.contra != ""
		"contra": return s.contra != "" and s.contra == id
		"con_manda": return sigue.call(s.manda)
		"con_contra": return sigue.call(s.contra)
		"conviene":
			var calla: int = Game.leaving(s, false)
			var verdad: int = Game.leaving(s, true)
			return id == ("igual" if calla == verdad else ("calla" if calla < verdad else "verdad"))
		"lector": return Game.reader(s) != "" and (id == "" or Game.reader(s) == id)
		"saben_antesala": return Game.knows_hall(s)
		"va":
			var de := id.split("=")
			if de.size() > 1:
				return str(s.reparto.get(de[0], {}).get("por", "")) == de[1]
			return s.reparto.values().any(func(q): return str(q.por) == id)
		"lado":
			var de := id.split("=")
			return Game.side_of_crew(s, de[0]) == (de[1] if de.size() > 1 else "")
		"separados":
			return sigue.call("nico") and sigue.call("dante") and Game.side_of_crew(s, "nico") != Game.side_of_crew(s, "dante")
		"modo": return s.modo == id
		"bando": return s.mio == id
		"gana": return s.gana == id
		"murieron": return not _murieron_aqui().is_empty()
		"remataron": return not s.get("rematados", {}).is_empty()
		"cayeron": return not s.get("cayeron", []).is_empty()
		"guardianes": return not Game.keepers(s).is_empty()
		"guardian": return Game.keepers(s).has(id)
		"falta": return id == "comedor" and not s.mesa
		"bodega_perdida": return s.legado.get("salas", []).has("casco")
		"prueba": return s.legado.get("pruebas", []).has(id)
		"preso":
			var u = Game.unit_by_id(s, id)
			return u != null and u.alive and u.get("preso", false)
		"sin_mision": return Game.side_ids(s, "mision").filter(func(q): return q != s.manda).is_empty()
		"sin_planeta": return Game.side_ids(s, "planeta").filter(func(q): return q != s.contra).is_empty()
		"caido": return str(suceso.get("caido", "")) == id
		"abrio": return str(s.get("abrio", "")) == id
		"solo": return Game.crew(s).size() == 1
		"dos": return _cuantos_viven() == 2
		"duelo": return s.get("duelo", false)
		"entra_uno":
			return (s.units.filter(func(u): return Game.on_map(u)) if _en_la_boveda() else Game.who_enters(s)).size() == 1
	return null


# Una condición de una línea de diálogo (ver src/data/nave2.js). Con ! adelante, lo contrario.
func _cumple(cond: String) -> bool:
	if cond.begins_with("!"):
		return not _cumple(cond.substr(1))
	if _motin():
		var va = _cumple_el_motin(cond)
		if va != null:
			return va
	if cond.begins_with("con:"):
		return _voz(cond.substr(4)) != ""
	if cond.begins_with("sin:"):
		return _voz(cond.substr(4)) == ""
	if cond.begins_with("murio:"):
		return Game.murio(s, cond.substr(6))
	if cond.begins_with("dec:"):                            # dec:clave=valor: lo que se decidió en esta partida
		var par := cond.substr(4).split("=")
		return str(s.get("decisiones", {}).get(par[0], "")) == (par[1] if par.size() > 1 else "")
	if cond.begins_with("capsulas:"):                       # capsulas:n: cuántas cápsulas hay en la tarima (o hubo)
		return Game.pods_brought(s) == int(cond.substr(9))
	if cond.begins_with("sala:"):                           # sala:id: esa sala se perdió en un capítulo anterior
		return s.get("legado", {}).get("salas", []).has(cond.substr(5))
	if cond.begins_with("intruso:"):                        # intruso:id: quién se llevó la tarjeta del capitán
		return str(s.get("intruder", {}).get("id", "")) == cond.substr(8)
	if cond.begins_with("vive:"):                           # vive:id: sigue vivo, esté en el mapa o en la reserva
		var quien = Game.unit_by_id(s, cond.substr(5))
		return (quien != null and quien.alive) or Game.upstairs(s, cond.substr(5))
	if cond == "rescata" or cond.begins_with("rescata:"):   # quién fue por refuerzos, y a quién va a despertar
		var por := str(s.get("rescate", {}).get("por", ""))
		return por != "" and (cond == "rescata" or por == cond.substr(8))
	if cond == "va_solo":                                   # quien va por refuerzos no tiene a nadie más arriba
		return s.units.filter(func(u): return u.get("reserva", false) and u.alive).size() <= 1
	if cond == "llega_solo":                                # y tampoco despierta a nadie
		return bool(s.flags.get("llego_solo", false)) if s.flags.get("refuerzos", false) else _cumple("va_solo") and Game.to_wake(s).is_empty()
	if cond == "despierta" or cond.begins_with("despierta:"):
		return Game.to_wake(s).any(func(def): return cond == "despierta" or str(def.id) == cond.substr(10))
	if cond == "dormidos":                                  # queda gente dormida: en esta sala de relevo, o en la que se perdió
		if _helada():                                       # (ahí, las cunas que bajó el riel)
			return s.cunas.any(func(q): return not q.get("hace_falta", false))
		return not (s.get("sleepers", []) if _deshielo() else s.get("legado", {}).get("caidos", []).filter(func(c): return c.get("dormido", false))).is_empty()
	if cond == "despiertan_dos":
		return Game.to_wake(s).size() > 1
	if cond == "permiso":                                   # para despertarlo, se lo pide al capitán
		return Game.asks_leave(s)
	if cond.begins_with("rocia:"):                          # rocia:oficio la operadora; rocia:aerosol, quien cargó con su mochila
		var quien = Game.unit_by_id(s, _quien_rocia())
		return quien != null and (int(Game.class_of(quien).get("apoyo", 0)) > 0) == (cond.substr(6) == "oficio")
	if cond.begins_with("espuma:"):
		return int(s.get("espuma", 0)) == int(cond.substr(7))
	if cond.begins_with("grietas:"):
		return _grietas() == int(cond.substr(8))
	if cond.begins_with("grietas_min:"):
		return _grietas() >= int(cond.substr(12))
	if cond.begins_with("razon:"):                          # por qué terminó
		return str(s.get("reason", "")) == cond.substr(6)
	if cond.begins_with("flag:"):
		return bool(s.flags.get(cond.substr(5), false))
	if cond.begins_with("pruebas_min:"):
		return s.get("pruebas", []).size() >= int(cond.substr(12))
	if cond.begins_with("pruebas:"):
		return s.get("pruebas", []).size() == int(cond.substr(8))
	if cond.begins_with("cajas:"):
		return _descanso() and Game.supplies_total(s) == int(cond.substr(6))
	if cond.begins_with("comida_min:"):                     # cuántas cajas de comida hay en la antesala
		return _cosecha() and Game.food_of(s) >= int(cond.substr(11))
	if cond.begins_with("comida:"):
		return _cosecha() and Game.food_of(s) == int(cond.substr(7))
	if cond.begins_with("despensa_min:"):                   # y cuántas quedan en la despensa, de ahí en adelante
		return int(s.get("despensa", 0)) >= int(cond.substr(13))
	if cond.begins_with("sirvio:"):                         # cómo se repartió la comida en este capítulo
		return str(s.get("racion", "")) == cond.substr(7)
	if cond.begins_with("trajo:"):
		return _descanso() and int(Game.supplies(s).get(cond.substr(6), 0)) > 0
	if cond.begins_with("en_sala_max:"):                    # en_sala_max:n: quedan en el mapa como mucho tantos de la tripulación
		return s.units.filter(func(u): return u.team == "player" and Game.on_map(u)).size() <= int(cond.substr(12))
	if cond.begins_with("despiertos_max:"):                 # quedan como mucho tantos con vida y despiertos
		return Game.awake(s) <= int(cond.substr(15))
	if cond.begins_with("suben_min:"):                      # cuántos hay para subir al carro, además de quien va siempre
		return s.has("rescate") and Game.riders(s).elige.size() >= int(cond.substr(10))
	if cond.begins_with("dicho:"):                          # dicho:clave=valor: lo que el capitán contestó en el casco (capítulo 6)
		var dicho := cond.substr(6).split("=")
		return str(s.get("legado", {}).get("dichos", {}).get(dicho[0], "")) == (dicho[1] if dicho.size() > 1 else "")
	if cond.begins_with("trae:"):                           # trae:id: su cápsula se trajo a la tarima (entera, rota o ya abierta)
		var quien := cond.substr(5)
		return s.units.any(func(o): return o.has("cosa") and o.has("wakes") and str(o.wakes.id) == quien)
	if _helada():
		var ultimo := str(s.get("ultimo", ""))
		var cuento: Dictionary = s.contado.get(ultimo, {})
		if cond.begins_with("encerrado:"):                      # sigue en el calabozo desde el capítulo 5
			return s.get("legado", {}).get("presos", []).any(func(p): return str(p.id) == cond.substr(10))
		if cond.begins_with("por:"):                            # quién sacó de la cuna a quien acaba de despertar
			return _quien_lo_saco() == cond.substr(4)
		if cond.begins_with("cuenta:"):                         # y qué versión le contó
			return str(cuento.get("version", "")) == cond.substr(7)
		if cond.begins_with("cree:"):                           # cree:id=versión: con cuál se quedó
			var cual := cond.substr(5).split("=")
			return str(s.contado.get(cual[0], {}).get("version", "")) == (cual[1] if cual.size() > 1 else "")
		if cond.begins_with("baja:"):                           # quién baja a la cubierta de carga
			return s.units.any(func(o): return o.team == "player" and o.alive and str(o.id) == cond.substr(5))
		if cond.begins_with("desperto:"):
			return s.contado.has(cond.substr(9))
		if cond.begins_with("cuna:"):                           # la suya está ocupada, o lo estaba al bajar
			return s.cunas.any(func(q): return str(q.id) == cond.substr(5))
		if cond.begins_with("hielo:"):                          # hielo:x,y: ahí sigue uno congelado
			var donde := cond.substr(6).split(",")
			var quien = Game.unit_at(s, int(donde[0]), int(donde[1]))
			return quien != null and quien.has("hielo")
		match cond:
			"calefaccion":                                      # la del depósito está encendida
				return Game.heater_on(s)
			"otra_vez":
				return s.contado.keys().any(func(id): return id != ultimo and str(s.contado[id].por) == str(cuento.get("por", "-")))
			"elige_grupo":
				return Game.picks_party(s)
			"solo_uno":
				return s.units.filter(func(o): return o.team == "player" and o.alive).size() == 1
			"nadie_arriba":
				return s.arriba.is_empty()
			"con_capitan":
				return Game._capitan_vivo(s)
			"cayeron":
				return not _cayeron().is_empty()
	if _sacudida():
		if cond.begins_with("perdido:"):                       # a quién se acaba de perder, o qué se lo llevó: espacio, caida
			var p: Dictionary = s.get("perdido", {})
			return str(p.get("como", "")) == cond.substr(8) or str(p.get("quien", "")) == cond.substr(8)
		if cond.begins_with("piloto:"):                        # quién tiene el timón
			return str(s.piloto) == cond.substr(7)
		if cond.begins_with("sostiene:"):                      # quién sostuvo a quién, al final
			return str(_la_mano()[0]) == cond.substr(9)
		if cond.begins_with("sostenido:"):
			return str(_la_mano()[1]) == cond.substr(10)
		if cond.begins_with("racimos_min:"):
			return s.racimos.size() >= int(cond.substr(12))
		match cond:
			"piloto":
				return Game.pilot(s) != null
			"acelera":
				return int(s.final) > 0
			"manos":
				return _la_mano()[0] != ""
			"bodega_perdida":
				return s.get("legado", {}).get("salas", []).has("casco")
	if _casco() or _sacudida():
		if cond == "contra" or cond.begins_with("contra:"):     # quién le discute al capitán, si están los dos
			var quien := str(s.get("contra", ""))
			return quien != "" and _voz(quien) != "" and _voz(Game.CAPITAN) != "" and (cond == "contra" or quien == cond.substr(7))
		if cond.begins_with("prueba:"):
			return s.get("pruebas", []).has(cond.substr(7))
		if cond.begins_with("pilla:"):
			return Game.caught(s, cond.substr(6))
		if cond.begins_with("vacio:"):
			return not _cuerpos_de(cond.substr(6)).is_empty()
		if cond.begins_with("cuerpo:"):
			return s.get("cuerpos", []).any(func(c): return str(c.id) == cond.substr(7))
		if cond.begins_with("preso:"):
			var p = Game.unit_by_id(s, cond.substr(6))
			return p != null and p.alive and p.get("preso", false)
		if cond.begins_with("cambio:"):                         # esa respuesta le movió la lealtad a alguien
			return str(s.get("cambio_de", "")) == cond.substr(7) and not s.get("cambio", {}).is_empty()
		if cond.begins_with("antena:"):                         # quién la revisó
			return str(s.antena.get("por", "")) == cond.substr(7)
		if cond.begins_with("adentro:"):
			var u = Game.unit_by_id(s, cond.substr(8))
			return u != null and u.alive and u.escaped
		var lados: Dictionary = Game.sides(s)
		match cond:
			"atados":
				return Game.tied(s)
			"harto":
				return Game.fed_up(s)
			"mismo_cable":
				return Game.same_rope(s)
			"impares":
				return s.units.filter(func(o): return o.team == "player" and o.alive and not o.has("cosa")).size() % 2 == 1
			"cuerpos":
				return not s.get("cuerpos", []).is_empty()
			"cuerpos_varios":
				return s.get("cuerpos", []).size() > 1
			"cayeron":
				return not _cayeron().is_empty()
			"con_capitan":
				return Game._capitan_vivo(s)
			"con_contra":
				var u = Game.unit_by_id(s, str(s.contra))
				return u != null and u.alive
			"mayoria":
				return lados.capitan.size() > lados.contra.size()
			"contra_mayoria":
				return lados.contra.size() > lados.capitan.size()
	var l: Dictionary = s.get("legado", {})
	match cond:
		"solo":                                             # no queda nadie más con vida: no hay con quién hablar
			return Game.awake(s) == 1
		"queda_uno":                                        # de los seis de guardia queda uno (los que despertaron no cuentan)
			return chapter.get("crew", []).filter(func(id): return Game.alive_id(s, str(id))).size() == 1
		"cuaderno":                                         # alguien que leyó el cuaderno de Noemí sigue ahí
			return Game.notebook(s)
		"cuenta":                                           # la puerta de la bodega cedió, y hubo una cuenta para salir
			return s.has("apertura")
		"pudo":                                             # el capitán salió y no frenó la apertura
			return (bool(s.apertura.get("salio", false)) and Game.alive_id(s, Game.CAPITAN)) if s.has("apertura") else Game.could_stop(s)
		"antesala_muertos":                                 # se abrió con alguien adentro
			return not Game.left_in_hall(s).is_empty()
		"leyo_antesala":                                    # quien le discute lo leyó en los registros
			return s.has("contra") and str(s.contra) != "" and str(s.get("legado", {}).get("antesala", {}).get("leyo", "")) == str(s.contra)
		"puerta_rota":                                      # la frenó, y la puerta de la bodega quedó partida
			return Game.opening(s) == "salvada" or bool(s.get("legado", {}).get("antesala", {}).get("rota", false))
		"mintio":                                           # y el capitán, que sigue ahí, le dijo que no había nadie más
			return Game.lied_to(s)
		"sella":                                            # queda alguien que sabe soldar
			return s.units.any(func(o): return o.team == "player" and o.alive and Game.class_of(o).get("seals", false))
		"perdida":
			return l.get("perdida", false)
		"bajas":
			return _bajas_de_antes().size() > 0
		"una_baja":
			return _bajas_de_antes().size() == 1
		"varias_bajas":
			return _bajas_de_antes().size() > 1
		"desprestigio":
			return int(l.get("prestigio", 0)) < 0
		"relevo":
			return s.flags.get("relief", false)
		"oficio":
			return s.flags.get("oficio", false)
		"adrenalina":
			return s.flags.get("adrenalina", false)
		"senuelo":                                          # alguien usó el señuelo en este mapa
			return s.flags.get("lured", false)
		"debiles":                                          # el deshielo se cortó antes de tiempo
			return s.has("thaw") and int(s.thaw.get("merma", 0)) > 0
		"intruso":                                          # alguien se llevó la tarjeta del capitán
			return Game.intruder(s) != null
		"quedaron":                                         # la compuerta se cerró con alguien adentro
			return s.units.any(func(o): return o.get("adentro", false))
		"quemados":                                         # se quemó algún cantero
			return _cosecha() and Game.beds_in(s, "quemado") > 0
		"abiertas":                                         # queda alguna compuerta de la cubierta sin cerrar
			return _descanso() and Game.open_doors(s) > 0
		"prestigio_alto":                                   # el capitán conserva el prestigio para castigar
			return _descanso() and Game.can_punish(s)
	return false


# Lo que una línea dice de la partida anterior: cuántos salieron y quiénes no.
func _con_legado(texto: String) -> String:
	if not texto.contains("{"):
		return texto
	var caidos: Array = _bajas_de_antes().map(func(c): return c.name)
	var salieron: int = chapter.get("crew", []).size() - caidos.size()
	var numeros := ["ninguno", "uno", "dos", "tres", "cuatro", "cinco", "seis", "siete", "ocho", "nueve"]
	var cuantos: String = numeros[salieron] if salieron >= 0 and salieron < numeros.size() else str(salieron)
	return (texto.replace("{salieron}", "Salí yo" if salieron == 1 else "Salimos %s" % cuantos)
		.replace("{caidos}", _lista(caidos))
		.replace("{quedaron}", "se quedó" if caidos.size() == 1 else "se quedaron"))


# Quienes hablan en este capítulo sin estar en el tablero (voices, en sus datos), salvo que
# hayan muerto antes.
func _voces() -> Dictionary:
	var out := {}
	var v: Dictionary = chapter.get("voices", {})
	for id in v:
		if not Game.murio(s, str(id)):
			out[id] = v[id]
	return out


# ¿id habla ahora sin estar en el tablero? Quien se quedó arriba (arriba), solo con el telón bajo.
func _es_voz(id: String) -> bool:
	return hud.voces.has(id) and (_arriba_se_oye or not hud.voces[id].get("arriba", false))


# Quién dice una línea: who es un id o una lista de candidatos, y habla el primero que siga
# en el mapa (o que hable sin estar en él). Por radio puede hablar también quien está en la
# reserva. "" si no queda ninguno.
func _voz(who, radio: bool = false) -> String:
	for id in (who if who is Array else [who]):
		var u = Game.unit_by_id(s, id)
		if u != null and who is Array and _motin() and (u.get("ejecutado", false) or u.get("preso", false) and s.decisiones.has("destino")):
			continue                                        # a quien acaban de condenar no le toca opinar
		if (Game.on_map(u) or (u.alive and ((radio and u.get("reserva", false)) or ((_casco() or (s.has("apertura") and not _despedida)) and u.escaped)))) if u != null else (_es_voz(str(id)) or (_arriba_se_oye and Game.upstairs(s, str(id)))):
			return id
	return ""


var _despedida := false                     # hablan los que quedaron en la antesala: los que salieron, no


# De las versiones de una escena, la primera que se puede decir entera, con todas sus voces
# en el mapa: cualquiera puede haber caído antes, y nadie le habla a quien ya no está.
func _version(nombres: Array) -> String:
	for nombre in nombres:
		var lineas: Array = chapter.script.get(nombre, [])
		var entera := not lineas.is_empty()
		var hablo := ""
		for l in lineas:
			if not l.has("who"):
				continue
			var quienes = l.who.filter(func(id): return str(id) != hablo) if l.get("otro", false) else l.who
			var voz := _voz(quienes)
			if voz == "":
				entera = false
			hablo = voz
		if entera:
			return nombre
	return ""


# lleva la cámara a quien habla, o a donde diga la línea
func _enfocar(line: Dictionary, u) -> void:
	if line.has("sound"):
		sonido.tocar(line.sound)
	if line.has("fx"):
		await _efecto(line, u)
	if hud.telon_open():
		return                                              # con el telón bajo no hay adónde mirar
	if _en_la_boveda() and not line.has("at"):              # ahí adentro se mira lo que hay, hable quien hable
		return
	var at = line.get("at")
	tablero.huerta.admirar = at is String and at == "arbol"
	if at is String and at == "registro":                   # el registro del piso de la sala de relevo
		for b in s.get("breaches", []):
			if b.get("floor", false):
				await tablero.focus(b.x, b.y, true)
		return
	if at is Array:
		await tablero.focus(at[0], at[1], true)
		return
	if _casco() and tablero.casco.vista != "":              # se sigue mirando a lo lejos: la cámara no vuelve por cada uno que habla
		return
	if at is String and _tunel() and at in ["presa", "mayor", "puerta", "salida"]:
		match at:
			"presa": await tablero.focus(clampi(int(s.presa.x) + 1, 0, int(s.w) - 1), 4, true)
			"mayor": await tablero.focus(int(s.mayor.x), int(s.mayor.y), true)
			"puerta": await tablero.focus(22, 8, true)
			"salida": await tablero.focus(4, 14, true)
		return
	if at is String and _cosecha():                         # un cantero, o el árbol
		var b = Game.bed_by_id(s, at)
		if b != null:
			await tablero.focus((int(b.x0) + int(b.x1) + 1) / 2, (int(b.y0) + int(b.y1) + 1) / 2, true)
			return
		if at == "arbol":
			await tablero.focus(11, 7, true)
			return
	if at == null and u != null and u.get("voz", false):    # habla sin pieza que se mueva: adonde esté parada
		var v: Dictionary = hud.voces.get(str(u.id), {})
		if v.has("x"):
			await tablero.focus(int(v.x), int(v.y), true)
		return
	if at is String and at == "consola" and s.has("console"):
		await tablero.focus(int(s.console.x), int(s.console.y), true)
		return
	if at is String and at == "guardia":
		var g: Array = s.units.filter(func(o): return o.team == "enemy" and Game.on_map(o) and o.ai != "guard")
		if g.is_empty():
			g = s.units.filter(func(o): return o.team == "enemy" and Game.on_map(o))
		if g.is_empty():
			return
		var sx := 0.0
		var sy := 0.0
		for o in g:
			sx += o.x
			sy += o.y
		await tablero.focus(roundi(sx / g.size()), roundi(sy / g.size()), true)
		return
	var who = Game.unit_by_id(s, at) if at is String else u
	if who == null and at is String and at.begins_with("capsula") and not Game.pods(s).is_empty():
		who = Game.pods(s)[0]                               # esa cápsula no se trajo: la que haya
	if who != null and who.has("x") and Game.on_map(who):
		if _en_el_tunel():                                  # van todos en el carro: la cámara no salta de uno a otro
			await tablero.focus(int(s.carro.x) + 2, int(s.carro.y) + 1)
			return
		await tablero.focus(who.x, who.y, true)


# ---------- animar lo que resolvieron las reglas ----------

static func short(u: Dictionary) -> String:
	return str(u.name).split(" ")[0] if u.team == "enemy" else u.name


func _queda(team: String) -> bool:
	for u in s.units:
		if u.team == team and Game.on_map(u):
			return true
	return false


# Si el golpe de events[i] es de un arma que atraviesa, hasta dónde llegan los demás golpes
# del mismo lanzazo; si no hay más, el propio i. Lo que pase entre uno y otro (alguien que
# cae) se cuenta después.
func _golpes_juntos(events: Array, i: int) -> int:
	var arma = Game.weapon_of(Game.unit_by_id(s, events[i].from))
	var ultimo := i
	if arma == null or not arma.get("pierce", false):
		return ultimo
	var dados := [events[i].to]
	for j in range(i + 1, events.size()):
		if events[j].t == "xp" or (events[j].t == "strike" and (events[j].from != events[i].from or events[j].to in dados)):
			break                                             # golpea otro, o él por segunda vez
		if events[j].t == "strike":
			ultimo = j
			dados.append(events[j].to)
	return ultimo


# Lo que la animación ya cuenta (un golpe, una cura, una puerta) no se repite con texto:
# arriba de la pantalla ya no sale ningún aviso de lo que pasó. Lo que importa de verdad va
# en un cartel del medio, que espera al jugador.
# Lo que estos sucesos le van a hacer a cada pieza no se nota hasta que les llegue su turno: ni
# flota, ni ve estrellas, antes del golpe (ver tablero.todavia).
func _todavia_no(events: Array) -> void:
	for ev in events:
		match ev.t:
			"fling":
				tablero.todavia["flota:" + str(ev.id)] = false
			"haul":
				tablero.todavia["flota:" + str(ev.id)] = true
			"cede":
				tablero.casco.tapada = [int(ev.x), int(ev.y)]
			"cae" when _motin():                                    # para las reglas ya está en el piso
				if tablero.views.has(ev.id):
					tablero.views[ev.id]["cayendo"] = true
			"stun":
				var u = Game.unit_by_id(s, ev.id)
				if u != null and not tablero.views.get(ev.id, {}).get("down", false):      # si ya venía aturdida, sigue viéndose así
					tablero.todavia["stun:" + str(ev.id)] = false


func play(events: Array) -> void:
	_todavia_no(events)
	var i := 0
	while i < events.size():
		var ev: Dictionary = events[i]
		match ev.t:
			"strike":
				var a: Dictionary = Game.unit_by_id(s, ev.from)
				var n := _golpes_juntos(events, i)
				if n > i:                                           # un lanzazo que atraviesa: les da a todos a la vez
					var tramo: Array = events.slice(i, n + 1)
					var golpes := tramo.filter(func(e): return e.t == "strike")
					events = events.slice(0, i + 1) + tramo.filter(func(e): return e.t != "strike") + events.slice(n + 1)
					await _zoom_de_pelea(a, Game.unit_by_id(s, golpes[-1].to))
					await tablero.anim_strikes(golpes, a)
				else:
					await _zoom_de_pelea(a, Game.unit_by_id(s, ev.to))
					await tablero.anim_strikes([ev], a)
			"die":
				var u: Dictionary = Game.unit_by_id(s, ev.id)
				if _casco() and str(ev.get("cause", "")) == "space":
					if not events.slice(0, i).any(func(e): return e.t == "fling" and e.id == ev.id and not e.cable):
						if s.has("robot"):                              # el robot no llegó
							await tablero.focus(int(u.x), int(u.y))
						await tablero.casco.anim_se_pierde(ev)      # se fue quien lo sujetaba
						if s.has("robot"):
							await hud.banner("%s se pierde en el espacio" % str(u.name), "enemy", "El robot no llegó a tiempo")
					if u.team == "player":
						await _ultima_linea(u, false)
						await _duelo(str(u.id), "cae")
				elif str(ev.get("cause", "")) == "hole":            # ya se lo vio caer (ver "hook" y "boom")
					pass
				elif _sacudida() and str(ev.get("cause", "")) in ["space", "fall"]:
					await _se_cae(u, str(ev.cause))
				elif u.team == "enemy" and tablero.views.has(ev.id) and tablero.views[ev.id].alpha <= 0:      # se lo llevó una carga (ver "boom")
					pass
				elif ev.id == "mayor" and _tunel():
					hud.toast("")
					await tablero.focus(int(s.mayor.x), int(s.mayor.y), true)
					await tablero.tunel.anim_muere()
				elif ev.cause == "void":                            # la racha ya se la llevó (ver "gust")
					await _ultima_linea(u, false)
					await _duelo(str(u.id), "cae")
				elif u.has("cosa"):                                 # una cápsula: adentro dormía alguien
					await tablero.anim_die(ev.id)
					sonido.tocar("alarma", -3.0)
					await hud.banner("Se rompe la cápsula", "enemy", "%s muere en pleno deshielo" % u.wakes.name)
					await _duelo(str(u.wakes.id), "capsula")
				elif str(ev.get("cause", "")) in ["comido", "rematado"]:      # ya estaba en el piso: no alcanza a decir nada
					await tablero.focus(int(u.x), int(u.y), true)
					await tablero.anim_die(ev.id)
					hud.sync(s)
					await _pasa_algo(str(ev.cause), {"caido": u.id, "remata": str(s.get("rematados", {}).get(u.id, ""))})
				else:
					if _sacudida():                                 # a este lo mató el enjambre
						s.erase("perdido")
					await _ultima_linea(u, ev.cause != "fall")
					if ev.cause != "fall":
						await tablero.anim_die(ev.id)
					await _duelo(str(u.id), "cae")
			"bandos":                                               # se parte la mesa (o, en la bóveda, todos se acercan)
				await tablero.motin.anim_bandos(ev.van)
				tablero.sync_views()
			"cruce":
				await _se_cruzan(str(ev.a), str(ev.b))
			"cae" when _motin():
				await tablero.motin.anim_cae(ev)
				hud.sync(s)
				if s.result == null:
					await _pasa_algo("caido", {"caido": str(ev.id)})
			"mordido":
				var quien: Dictionary = Game.unit_by_id(s, ev.id)
				await tablero.focus(int(quien.x), int(quien.y), true)
				await tablero.motin.anim_mordido(ev)
				await _pasa_algo("mordido", {"caido": str(ev.id)})
			"remate":
				sonido.tocar("golpe")
			"llave", "llave_cae":
				sonido.tocar("toma" if ev.t == "llave" else "apoya", 0.0, 1.3)
				if tablero.views.has(ev.id):
					tablero.number(tablero.views[ev.id], "%s%s" % ["" if ev.t == "llave" else "cae ", "la tarjeta"], Color("ffe07a"))
				await tablero.pause(420)
			"timon" when _motin():
				await tablero.focus(int(s.timon[0]), int(s.timon[1]), true)
				await tablero.motin.anim_timon(ev)
			"boveda":
				await tablero.focus(int(ev.tiles[0][0]) + 2, int(ev.tiles[1][1]), true)
				await tablero.motin.anim_boveda(ev)
			"habla":                                                # lo que se dicen es el final (ver final, en motin.js)
				var con: Dictionary = Game.unit_by_id(s, ev.con)
				await tablero.focus(int(con.x), int(con.y), true)
			"muerden":
				await tablero.focus(int(ev.tiles[0][0]), int(ev.tiles[0][1]))
				await tablero.motin.anim_muerden(ev)
			"entran":
				pass                                                # ver _entran_en_la_boveda
			"mira":                                                 # de la baliza se habla al final, con todos alrededor
				if str(ev.que) != "baliza":
					await scene("mira_%s" % str(ev.que))
			"heat":                                                 # alguien terminó lo suyo cerca: el calor les saca hielo
				await tablero.helada.anim_calor(ev.lista)
			"awake":
				await _despiertan(ev.ids)
			"berth_lit":
				await tablero.focus(int(ev.x), int(ev.y))
				await tablero.helada.anim_cuna(ev)
				if not s.flags.get("encendida", false):
					s.flags["encendida"] = true
					await scene("encendida")
			"wake_up":                                              # alguien sale de su cuna
				await tablero.focus(int(ev.x), int(ev.y), true)
				tablero.rebuild()
				await tablero.helada.anim_sale(ev)
				await scene("despierta_%s" % str(ev.id))
				var nuevo: Dictionary = Game.unit_by_id(s, ev.id)
				await hud.banner("Despierta %s" % nuevo.name, "player", "%s · este turno y el que viene no pelea" % Game.class_of(nuevo).name)
			"berth_seen":                                           # la cuna estaba detrás de la carga
				tablero.rebuild()
				await tablero.focus(int(ev.x), int(ev.y), true)
				await tablero.helada.anim_aparece(ev)
			"zone":
				await scene(str(ev.id))
			"hook":
				await tablero.helada.anim_gancho(ev)
			"boom":
				await tablero.focus(int(ev.x), int(ev.y))
				await tablero.helada.anim_estalla(ev)
			"heater":                                               # la calefacción del depósito: lo que sigue es todo el hielo cayendo a la vez
				s.flags["calefaccion"] = true
				await tablero.focus(int(ev.x), int(ev.y), true)
				await tablero.helada.anim_calefaccion(ev)
			"lift":                                                 # están todos en la plataforma: se van
				await tablero.focus(int(s.lift.x0) + 1, int(s.lift.y0) + 1, true)
				await tablero.helada.anim_montacargas()
			"escape":
				await tablero.anim_escape(ev.id)
			"heal":
				await tablero.anim_heal(ev.to, ev.amount, ev.hp)
			"bubble":                                               # el apoyo de la operadora
				var cubierto = Game.unit_by_id(s, ev.to)
				await tablero.focus(cubierto.x, cubierto.y)
				await tablero.anim_bubble(ev.to, int(ev.n))
			"bubble_pop":
				await tablero.anim_bubble_pop(ev.id, int(ev.left))
			"bubble_end":
				tablero.anim_bubble_end(ev.id)
			"lure":
				var rociado = Game.unit_by_id(s, ev.to)
				await tablero.focus(rociado.x, rociado.y)
				await tablero.anim_lure(ev.to)
			"lure_end":
				tablero.anim_lure_end(ev.id)
			"rebote":
				await tablero.anim_rebote(ev.id, int(ev.dmg), int(ev.hp))
			"regen":                                                # los cuidados de la médica, al empezar el turno
				var u: Dictionary = Game.unit_by_id(s, ev.id)
				if Game.on_map(u):
					await tablero.focus(u.x, u.y)
					await tablero.anim_heal(ev.id, ev.amount, ev.hp)
			"xp":                                                   # la barra se llena sobre la pieza, encima de su vida
				await tablero.anim_xp(ev.id, ev.from, ev.n)
			"supply":
				sonido.tocar("pagina")
				tablero.rebuild()
				tablero.number(tablero.views[ev.id], "+1 adrenalina", Color("a8f0bf"))
				await tablero.pause(420)
			"level":
				var u: Dictionary = Game.unit_by_id(s, ev.id)
				if Game.on_map(u):
					await tablero.focus(u.x, u.y)
				await hud.show_level(u, ev.up, ev.lvl, ev.now)
				if tablero.views.has(ev.id):                        # la vida que gana se ve enseguida
					tablero.views[ev.id].hp += int(ev.up.get("hp", 0))
				if ev.pick and u.alive:
					await elegir_habilidad(u)
			"fling":                                                # afuera: el golpe lo saca de la nave
				tablero.todavia.erase("flota:" + str(ev.id))
				await tablero.casco.anim_despedido(ev)
				if ev.get("robot", false):
					var flota: Dictionary = Game.unit_by_id(s, ev.id)
					await hud.banner("Un golpe saca a %s de la nave" % str(flota.name), "enemy", "Quedan %s para traerlo con el robot" % Hud._plural(int(s.robot.turnos), "turno", "turnos"))
				if not ev.cable and Game.unit_by_id(s, ev.id).team == "player":
					await hud.banner("%s se pierde en el espacio" % str(Game.unit_by_id(s, ev.id).name), "enemy", "Nadie de su cable tiene los pies en la nave" if ev.atado else "No va atado a nadie")
			"tug":                                                  # y el cable arrastra al que lo sostiene
				await tablero.focus(int(ev.x), int(ev.y))
				await tablero.casco.anim_tiron(ev)
			"haul":
				if str(ev.by) == "robot":                            # que se vean los dos: el cable cruza de uno a otro
					await _mirar_entre(Game.unit_by_id(s, ev.by), tablero.views[ev.id])
				else:
					await tablero.focus(int(ev.x), int(ev.y))
				tablero.todavia.erase("flota:" + str(ev.id))
				await tablero.casco.anim_recoge(ev)
			"antenna":
				sonido.tocar("radio")
				await scene("antena")
			"welded":
				pass                                                # lo dice la tripulación (ver _hablan_en_el_casco)
			"giro", "encima", "racimo", "libre", "compuerta", "timon", "rumbo", "aguanta", "suelda", "planta", "roe", "de_punta", "sin_piloto":
				await _pasa_en_la_sacudida(ev)
			"shove":                                                # el empuje: la corre
				if _casco():
					await tablero.casco.anim_corre(ev)
				else:
					var mira = tablero.views[ev.id].face
					await tablero.anim_move(ev.id, [ev.from, [ev.x, ev.y]], 110)
					tablero.views[ev.id].face = mira
			"stun":
				tablero.todavia.erase("stun:" + str(ev.id))
				if tablero.views.has(ev.id):
					tablero.number(tablero.views[ev.id], "aturdido", Color("ffe07a"))
			"again":
				pass                                                # lo cuenta after_action, con la unidad ya en la mano
			"open":
				await tablero.focus(ev.x, ev.y)
				await tablero.anim_open(ev.x, ev.y)
			"door":                                                 # una compuerta de la cubierta central
				await tablero.focus(int(ev.tiles[0][0]), int(ev.tiles[0][1]))
				await tablero.anim_door(ev)
			"carry":
				sonido.tocar("toma")
				tablero.number(tablero.views[ev.id], _que_lleva(ev), Color("ffe07a"))
				await tablero.pause(380)
			"pass":
				sonido.tocar("toma")
				if tablero.views.has(ev.to):
					tablero.number(tablero.views[ev.to], _que_lleva(ev), Color("ffe07a"))
				await tablero.pause(380)
			"drop":
				sonido.tocar("apoya")
				if (ev.get("mesa", false) and _cosecha() or str(ev.tipo) == "herido" and Game.in_refuge(s, int(ev.x), int(ev.y))) and tablero.views.has(ev.id):
					tablero.number(tablero.views[ev.id], "a salvo", Color("a8f0bf"))
				elif ev.get("mesa", false) and tablero.views.has(ev.id):
					tablero.number(tablero.views[ev.id], "%s, al comedor" % _nombre_de_caja(str(ev.tipo)), Color("a8f0bf"))
				await tablero.pause(380)
			"talk":
				pass                                                # la conversación ya se dijo (ver conversar)
			"loyal":                                                # lo que alguien piensa ahora del capitán
				if tablero.views.has(ev.id) and (ev.get("sale", false) or Game.on_map(Game.unit_by_id(s, ev.id))):
					tablero.number(tablero.views[ev.id], "lealtad %s" % hud.con_signo(ev.n), Color("a8f0bf") if ev.n > 0 else Color("ff9d8a"))
					await tablero.pause(520)
			"proof":                                                # una terminal del pasillo de servicio
				sonido.tocar("pagina")
				tablero.rebuild()
				await scene("prueba_%s" % str(ev.id))
				if tablero.views.has(ev.by):
					tablero.number(tablero.views[ev.by], "registro %d de %d" % [int(ev.n), s.get("terminals", []).size()], Color("9fe3f2"))
					await tablero.pause(420)
			"arrive":                                               # quien se llevó la tarjeta aparece en el pasillo de servicio
				hud.toast("")
				if tablero.destapar():                              # hasta acá, ese pasillo no se veía ni existía
					tablero.rebuild()
				await tablero.focus(int(ev.x), int(ev.y), true)
				await tablero.anim_arrive(str(ev.id))
				await scene("llegada")
			"late":                                                 # terminó el descanso y no volvió
				await scene("tarde")
			"lever":
				sonido.tocar("palanca")
				tablero.rebuild()
				await tablero.pause(450)
			"flood":
				var r: Dictionary = s.flood.deep
				await tablero.focus(roundi((r.x0 + r.x1) / 2.0), roundi((r.y0 + r.y1) / 2.0), true)
				await tablero.anim_flood()
			"push":
				var lista := [ev]
				while i + 1 < events.size() and events[i + 1].t == "push":
					i += 1
					lista.append(events[i])
				await tablero.anim_push(lista)
			"collapse":
				# que el derrumbe siempre se vea
				await tablero.focus(int(s.w) / 2, maxi(0, int(ev.rows.min()) - 2), ev.victims.size() > 0)
				await tablero.anim_collapse(ev.rows, ev.victims)
			"drain":
				pass
			"seal":
				if ev.get("espuma", false):                         # la espuma ya se vio caer (ver "foam")
					sonido.tocar("sellada")
					tablero.rebuild()
					tablero.puff(float(ev.x) + 0.5, 0.6, float(ev.y) + (1.3 if int(ev.y) == 0 else -0.3), 8, 0.7, Color("e0b3b6"))
					await tablero.pause(420)
					hud.sync(s)
					i += 1
					continue
				if _en_el_tunel():
					await tablero.focus(clampi(int(ev.x), int(s.carro.x), int(s.carro.x) + 5), int(s.carro.y) + 1)
				else:
					await tablero.focus(ev.x, ev.y)
				await tablero.anim_seal(ev)
				if not ev.closed and tablero.views.has(ev.by):       # a medias: cuánto lleva, sobre quien suelda
					tablero.number(tablero.views[ev.by], "%d/%d" % [int(ev.done), int(ev.need)], Color("ffd9a0"))
					await tablero.pause(380)
			"gust":
				# la racha y todo lo que arrastra, de una vez
				var arrastres := []
				var j := i + 1
				while j < events.size() and (events[j].t == "drag" or (events[j].t == "die" and events[j].get("cause") == "void")):
					if events[j].t == "drag":
						arrastres.append(events[j])
					j += 1
				hud.toast("")
				await tablero.focus(int(s.w) / 2, int(s.h) / 2 - 2, true)
				await hud.banner("Descompresión", "floor")
				await tablero.anim_gust(arrastres)
				tablero.aviso_racha = false                          # se apaga la alarma
			"drag":
				pass                                                # ya lo mostró la racha
			"spawn":
				var entran := [ev]
				while i + 1 < events.size() and events[i + 1].t == "spawn":
					i += 1
					entran.append(events[i])
				await _entran(entran)
				if entran.any(func(e): return e.get("sube", false)) and not s.flags.get("subieron", false):
					s.flags["subieron"] = true
					await scene("helados")
			"burst":
				# el registro del piso revienta, y lo que empujaba sube a la sala
				hud.toast("")
				await tablero.focus(ev.x, ev.y, true)
				await tablero.anim_burst(ev)
				if i + 1 < events.size() and events[i + 1].t == "spawn":
					i += 1
					await tablero.anim_spawn([events[i]])
				await hud.banner("Revienta el registro", "enemy", "Un perforador sube por el piso, al fondo de proa, y sale a cazar")
			"wake":
				var abren := [ev]
				while i + 1 < events.size() and events[i + 1].t == "wake":
					i += 1
					abren.append(events[i])
				hud.toast("")
				await tablero.focus(int(ev.x), int(ev.y), true)
				tablero.prender_luces()                     # la sala despierta con ellos
				await tablero.anim_wake(abren)
			"thawed":
				tablero.prender_luces()
				var salen := {}                                 # quiénes salieron de una cápsula
				for o in s.units:
					if o.has("cosa") and o.alive and o.escaped:
						salen[o.wakes.id] = true
				var tropa: Array = s.units.filter(func(o): return o.team == "player" and Game.on_map(o) and salen.has(o.id))
				await hud.banner("Termina el deshielo", "player", "No queda ninguna cápsula por abrir" if tropa.is_empty() else "%s: ahora, a limpiar la sala" % ("Despierta %s" % tropa[0].name if tropa.size() == 1 else "Despiertan %s" % _lista(tropa.map(func(o): return o.name))))
				if tropa.any(func(o): return o.get("debil", false)):
					await hud.banner("Ciclo cortado", "floor", "%s a medias: con menos vida, fuerza, precisión, velocidad y defensa, para toda la campaña" % ("%s despierta" % tropa[0].name if tropa.size() == 1 else "%s despiertan" % _lista(tropa.map(func(o): return o.name))))
				await scene("despertar")
			"widen":
				var fondo: Dictionary = s.breaches[int(ev.breach)]
				hud.toast("")
				await tablero.focus(fondo.x, fondo.y + 2, true)
				await tablero.anim_widen(ev)
				await hud.banner("El casco cede", "enemy", "El boquete del fondo ya tiene tres casillas: tira más fuerte y más lejos, y entra más enjambre")
			"relief":
				var relevo = Game.unit_by_id(s, ev.id)
				if Game.on_map(relevo):
					await tablero.focus(relevo.x, relevo.y)
				await hud.banner("%s toma el soplete" % short(relevo), "player", ("Deja la espada: ahora suelda los conductos" if _deshielo() else ("Deja la espada: desde ahora, soldar le toca a él" if _cosecha() else "Deja la espada: ahora sella las aberturas")) + ("" if s.flags.get("oficio", false) else ", pero le lleva el doble de turnos"))
			"stand":                                                # cayó la operadora: quien no peleaba toma su proyector
				await tablero.focus(int(ev.x), int(ev.y), true)
				await tablero.anim_arrive(str(ev.id))
				await scene("proyector")
				var entra: Dictionary = Game.unit_by_id(s, ev.id)
				await hud.banner("%s toma el proyector" % short(entra), "player", "Pone la misma burbuja y el mismo señuelo, a %d casillas o menos hasta que aprenda el oficio" % Game.apoyo_of(entra))
			"harvest":                                              # un cantero que se cosecha entero
				await _ver_cantero(ev)
				await tablero.huerta.anim_cosechar(ev)
				sonido.tocar("toma")
				tablero.number(tablero.views[ev.id], "1 caja" if ev.cajas.size() == 1 else "%d cajas" % ev.cajas.size(), Color("ffe07a"))
				await tablero.pause(420)
			"burn":
				await _ver_cantero(ev)
				await tablero.huerta.anim_quemar(ev)
			"scorch":                                               # el fuego, a quien estaba adentro
				await tablero.anim_rebote(ev.id, int(ev.dmg), int(ev.hp), Color("ffb648"))
			"bite", "infest":
				await _ver_cantero(ev)
				await tablero.huerta.anim_plaga(ev)
			"tremor":
				await tablero.focus(11, 3, true)
				if s.flags.get("temblo", false):
					await tablero.huerta.anim_temblor(0.6)
				else:                                               # la primera vez alguien lo dice
					s.flags["temblo"] = true
					hud.toast("")
					await scene("temblorTemprano" if int(s.coloso.avisa) < int(chapter.colossus.avisa) else "temblor")
			"colossus":
				var golpea := []
				while i + 1 < events.size() and (events[i + 1].t in ["trample", "crate_lost", "razed"] or (events[i + 1].t == "die" and events[i + 1].get("cause") == "colossus")):
					i += 1
					golpea.append(events[i])
				await _pasa_el_coloso(ev, golpea)
			"shut":
				hud.toast("")
				await tablero.focus(11, 14, true)
				await tablero.huerta.anim_cierra()
			"drive":
				hud.toast("")
				await tablero.focus(int(ev.from[0]) + 4, int(ev.from[1]) + 1)
				await tablero.tunel.anim_carro(ev)
				while i + 1 < events.size() and events[i + 1].t == "die" and ev.arrolla.has(events[i + 1].id):
					i += 1                                          # ya se los vio debajo del carro
			"smash":
				await tablero.tunel.anim_rompe(ev.tiles)
			"ram":
				await tablero.anim_rebote(ev.id, int(ev.dmg), int(ev.hp), Color("ffb648"))
			"bump":
				while true:                                         # el sacudón, a todos a la vez
					var v = tablero.views.get(events[i].id)
					if v != null:
						v.flash = tablero.now + 130
						v.hp = int(events[i].hp)
						tablero.number(v, "-%d" % int(events[i].dmg), Color("ffd9a0"))
					if i + 1 >= events.size() or events[i + 1].t != "bump":
						break
					i += 1
				await tablero.pause(460)
			"prey":
				if int(ev.from) < int(s.w):
					await tablero.focus(clampi(int(ev.from) + 1, 0, int(s.w) - 4), 4)
				await tablero.tunel.anim_presa(ev)
			"crack", "debris":
				var rastro := [ev]
				while i + 1 < events.size() and events[i + 1].t in ["crack", "debris"]:
					i += 1
					rastro.append(events[i])
				await tablero.focus(int(rastro[-1].x), clampi(int(rastro[-1].y), 2, int(s.h) - 3))
				await tablero.tunel.anim_rastro(rastro)
			"cede":                                                 # en el casco: se abre la grieta que faltaba
				hud.toast("")
				await tablero.focus(int(ev.x), int(ev.y), true)
				await tablero.casco.anim_cede(ev)
				hud.sync(s)
				await scene("tercera")
			"foam":
				await tablero.focus(int(ev.tiles[0][0]), clampi(int(ev.tiles[0][1]), 1, int(s.h) - 2))
				await (tablero.casco if _casco() else tablero.tunel).anim_espuma(ev)
				if int(ev.left) <= 0 and s.has("robot") and int(s.robot.repuesto) > 0:
					vacia = true
			"refill":                                               # la mochila de repuesto, que lleva el robot
				await tablero.focus(int(Game.unit_by_id(s, ev.id).x), int(Game.unit_by_id(s, ev.id).y))
				await tablero.casco.anim_recarga(ev)
				if tablero.views.has(ev.id):
					tablero.number(tablero.views[ev.id], "+%d de espuma" % int(ev.n), Color("a8f0bf"))
				await tablero.pause(420)
			"foam_end":
				await (tablero.casco if _casco() else tablero.tunel).anim_deshace(ev.tiles)
			"radio":
				if str(ev.por) != "":
					hud.toast("")
					sonido.tocar("radio")
					await scene("radio")
			"hall":
				i = await _entran_en_la_sala(events, i)
			"reinforce":
				pass                                                # ya se los vio llegar (ver _entran_en_la_sala)
			"aerosol":
				await scene("aerosol")
			"mochilas":                                             # ya no queda quien suelde: todos echan espuma
				await scene("mochilas")
				await hud.banner("Todos llevan espuma", "player", "Cada carga cuenta como una soldadura, y se echa desde %d casillas. Quedan %d" % [int(s.aerosol.alcance), int(ev.cargas)])
			"charge":
				var golpea := []
				while i + 1 < events.size() and (events[i + 1].t in ["trample", "bubble_pop"] or (events[i + 1].t == "die" and events[i + 1].get("cause") == "colossus")):
					i += 1
					golpea.append(events[i])
				await _corre_el_mayor(ev, golpea)
			"trample":
				await tablero.anim_trample(ev)
			"crash":
				await tablero.tunel.anim_aturde(ev)
				if int(ev.hp) > 0 and not s.flags.get("vio_abierto", false):
					s.flags["vio_abierto"] = true
					await scene("abierto")
			"boss_fell":                                            # el perforador cayó, y queda enjambre
				hud.toast("")
				await scene("limpiar")
			"boss_up":
				await tablero.focus(int(s.mayor.x), int(s.mayor.y))
				await tablero.tunel.anim_reacciona()
			"fury":
				hud.toast("")
				await tablero.focus(int(s.mayor.x), int(s.mayor.y), true)
				await tablero.tunel.anim_furia()
				await scene("furia")
				await hud.banner("Se enfurece", "enemy", "Desde ahora, por la boca del túnel entran más")
			"ram_door":
				if not ev.lejos:
					await tablero.focus(22, 8)
				await tablero.tunel.anim_golpea_puerta(ev)
				hud.sync(s)
				if ev.lejos and not s.flags.get("se_oyo", false):
					s.flags["se_oyo"] = true
					await scene("lejos")
				elif not ev.lejos and int(ev.hp) > 0 and int(ev.hp) <= 3 and not s.flags.get("vio_puerta", false):
					s.flags["vio_puerta"] = true
					await scene("puerta")
			"opening":                                              # la puerta de la bodega cedió: corre la cuenta para salir
				hud.toast("")
				await tablero.focus(22, 8, true)
				await tablero.tunel.anim_traba(ev)
				hud.sync(s)
				await scene("vencida")
				await tablero.focus(5, 13, true)
				await hud.banner("La antesala se abre al vacío", "enemy", "En %s. Se sale por la compuerta de servicio, marcada con flechas verdes" % Hud._plural(int(ev.quedan), "turno", "turnos"))
			"opening_tick":
				if int(ev.quedan) <= 2:
					sonido.tocar("alarma", -3.0)
				hud.sync(s)
			"opening_stop":                                         # el capitán la frenó, y se quedó
				for m in ev.mueve:
					await tablero.anim_move(m.id, [m.from, m.to])
				sonido.tocar("puerta")
				tablero.rebuild()
				await tablero.focus(18, 8, true)
				await tablero.tunel.anim_separa()
				hud.sync(s)
				await scene("frenada")
				await hud.banner("Contra la segunda puerta", "enemy", "Quedan %s para matarlo. Se le puede pegar donde asoma la carne, a los dos costados y en la cola" % Hud._plural(int(ev.quedan), "turno", "turnos"))
			"strain":                                               # un envión contra la segunda puerta
				await tablero.focus(21, 8)
				await tablero.tunel.anim_envion()
				hud.sync(s)
				if int(ev.quedan) == 1:
					await scene("pared")
			"hall_open":                                            # se terminó la cuenta: la antesala se abre
				await _se_vacia(ev)
				while i + 1 < events.size() and events[i + 1].t == "die" and str(events[i + 1].get("cause", "")) == "hall":
					i += 1
			"drain_hp":                                             # el mosquito se cura con lo que pica
				var v = tablero.views.get(ev.id)
				if v != null:
					v.hp = int(ev.hp)
					tablero.number(v, "+%d" % int(ev.amount), Color("ff9d8a"))
					await tablero.pause(220)
			"must_flee":
				await hud.banner("Sin ingenieros", "floor", "Nadie más puede sellar las aberturas: hay que retirarse por el pasillo")
			"flee":                                                 # la sala se da por perdida: quien sigue en pie sale corriendo
				# para las reglas ya salieron; para la escena, todavía están en la sala
				var huyen: Array = ev.ids.map(func(id): return Game.unit_by_id(s, id))
				for u in huyen:
					u.escaped = false
				await scene("capsulas")
				for u in huyen:
					u.escaped = true
					tablero.anim_escape(u.id)
					await tablero.pause(110)
				await tablero.pause(450)
			"phase":
				if _motin() and ev.team in ["ally", "rival"] and _queda(str(ev.team)):
					var jefe: String = s.contra if s.mio == "mision" else s.manda
					await hud.banner(("Los de %s" % _nombres([jefe])[0]) if ev.team == "rival" else str(_nombres([s.contra])[0]), str(ev.team))
				elif ev.team == "ally" and _queda("ally"):
					await hud.banner("Los vecinos", "ally")
				elif ev.team == "enemy" and _queda("enemy"):
					await hud.banner("El enjambre" if _nave() else "La Guardia", "enemy")
				elif ev.team == "player":
					tablero.actuaron.clear()
					hud.toast("")
					await cartel_de_turno()
		hud.sync(s)
		i += 1
	tablero.mirar()                                         # quien cayó, o se fue, ya no alumbra nada
	_fin_de_pelea()
	_ver_logros()


# Algo que pasa en el motín (caido, mordido, comido, rematado): la primera vez, se habla de eso.
func _pasa_algo(que: String, suceso: Dictionary) -> void:
	s["suceso"] = suceso
	if s.flags.get("hubo_" + que, false):
		return
	s.flags["hubo_" + que] = true
	var quien: Dictionary = Game.unit_by_id(s, str(suceso.caido))
	await tablero.focus(int(quien.x), int(quien.y), true)
	await scene(que)


# La primera vez que dos de la tripulación se pegan: lo que se dicen, según se haya dicho la verdad o
# no. Quien no tenga nada propio para el otro dice lo suyo, una sola vez en todo el capítulo.
func _se_cruzan(a: String, b: String) -> void:
	var ids := [a, b]
	ids.sort()
	var como := "verdad" if str(s.decisiones.get("respuesta", "")) == "verdad" else "calla"
	var lineas: Array = chapter.cruces.get("%s|%s" % ids, {}).get(como, [])
	if lineas.is_empty():
		if not s.has("gritaron"):
			s["gritaron"] = []
		for id in [a, b]:
			var dicho := str(chapter.gritos.get(id, {}).get(como, ""))
			if dicho != "" and not s.gritaron.has(id):
				s.gritaron.append(id)
				lineas.append({"who": id, "text": dicho})
	lineas = lineas.filter(func(l): return not l.get("si", []).any(func(c): return not _cumple(c)))
	hud.toast("")
	await hud.say(s, lineas, _enfocar)                      # sin pasar por _escena: para las reglas, uno de los dos puede haber caído ya


# Qué se cargó, se dejó o se pasó: una caja, o alguien que no se puede levantar.
func _que_lleva(ev: Dictionary) -> String:
	if str(ev.tipo) == "herido":
		return str(_nombres([str(ev.caja).trim_prefix("herido_")])[0])
	return _nombre_de_caja(str(ev.tipo))


# La cámara va al cantero del que habla ev, si no está ya a la vista.
func _ver_cantero(ev: Dictionary) -> void:
	var b = Game.bed_by_id(s, ev.bed)
	await tablero.focus((int(b.x0) + int(b.x1) + 1) / 2, (int(b.y0) + int(b.y1) + 1) / 2)


# La antesala se abre al vacío. Para las reglas, quienes quedaron adentro ya murieron; para la
# escena todavía están en la sala, y se despiden.
func _se_vacia(ev: Dictionary) -> void:
	hud.toast("")
	tablero.tunel.se_vacia = 1.0                            # la alarma sigue
	tablero.rebuild()
	var quedan: Array = ev.ids.map(func(id): return Game.unit_by_id(s, id))
	if not quedan.is_empty():
		for u in quedan:
			u.alive = true
		_despedida = true
		await scene("adentro")
		_despedida = false
		for u in quedan:
			u.alive = false
	await tablero.focus(12, 8, true)
	await tablero.tunel.anim_se_vacia()
	hud.sync(s)


# El perforador mayor rompe el casco (ev.que "sale") o cruza la sala ("cruza"). golpea: lo que
# se lleva por delante (trample, die, crate_lost), que se ve a medida que llega a cada uno.
func _pasa_el_coloso(ev: Dictionary, golpea: Array) -> void:
	var sale: bool = ev.que == "sale"
	var faltan: Array = golpea.filter(func(g): return g.t != "razed")
	var tareas := Tareas.new()
	for g in faltan:
		if g.t == "crate_lost":                             # para las reglas ya no está: se la ve hasta que la pisa
			tablero.cajas_de_mas.append({"id": g.caja, "tipo": "comida", "x": int(g.x), "y": int(g.y), "por": ""})
	hud.toast("")
	await tablero.focus(11, 2 if sale else 5, true)
	var golpear := func(g: Dictionary) -> void:
		if g.t == "trample":
			await tablero.anim_trample(g)
		elif g.t == "die":
			await tablero.anim_die(g.id)
		else:
			tablero.cajas_de_mas = tablero.cajas_de_mas.filter(func(k): return k.id != g.caja)
			tablero.puff(float(g.x) + 0.5, 0.2, float(g.y) + 0.5, 4, 0.5)
	var llega := func(g: Dictionary) -> float:              # hasta dónde tiene que haber avanzado para tocarlo
		var donde: Array = g.from if g.t == "trample" else [g.get("x", 0), g.get("y", 0)]
		if g.t == "die":
			var u: Dictionary = Game.unit_by_id(s, g.id)
			donde = [u.x, u.y]
		return 13.4 if int(donde[0]) > 12 else float(donde[1])      # al árbol le lleva un momento caer
	var estado := {"mira": false}
	var al_pasar := func(punta: float) -> void:
		if not sale and punta > 6.0 and not estado.mira:
			estado.mira = true
			tablero.focus(14, 8, true)
		for g in faltan.duplicate():
			if punta >= llega.call(g):
				faltan.erase(g)
				tareas.lanzar(golpear.bind(g))
	if sale:
		await tablero.huerta.anim_sale(al_pasar)
	else:
		await tablero.huerta.anim_cruza(al_pasar)
	al_pasar.call(99.0)
	await tareas.esperar()
	tablero.cajas_de_mas = []
	if not sale:
		await tablero.huerta.anim_arrasa()
	await scene("coloso" if sale else "caida")
	tablero.huerta.marcar_paso()                            # si se saltó la charla, lo marcado se ve igual


# El carro sale a la sala grande: baja el telón, cambia el tablero, y con el telón bajo hablan
# Vera o quien haya tenido que tomar el equipo de la operadora. Después, la sala, con los que
# llegaron por la compuerta de servicio. Devuelve hasta qué evento se contó.
func _entran_en_la_sala(events: Array, i: int) -> int:
	hud.toast("")
	await hud.telon(true, "Antesala de la bodega")
	tablero.forget_zoom()
	_zoom_elegido = false
	_zoom_antes = null
	tablero.set_state(s)
	tablero.resize()
	_zoom_de_dedo()
	hud.sync(s)
	_telon_queda = true
	var entra := ""
	while i + 1 < events.size() and events[i + 1].t in ["reinforce", "stand", "aerosol", "relief"]:
		i += 1
		if events[i].t == "stand":
			entra = str(events[i].id)
			await scene("proyector")
		elif events[i].t == "aerosol":
			await scene("aerosol")
	_telon_queda = false
	await scene("sala")
	if hud.telon_open():
		await hud.telon(false)
	if entra != "":
		var u: Dictionary = Game.unit_by_id(s, entra)
		await hud.banner("%s toma el proyector" % short(u), "player", "Pone la misma burbuja y el mismo señuelo, a %d casillas o menos hasta que aprenda el oficio" % Game.apoyo_of(u))
	return i


# El perforador mayor corre por la sala. golpea: lo que se lleva por delante, que se ve a
# medida que llega a cada uno.
func _corre_el_mayor(ev: Dictionary, golpea: Array) -> void:
	var faltan: Array = golpea.duplicate()
	var tareas := Tareas.new()
	hud.toast("")
	var fin: Array = ev.path[-1]
	var medio := [(int(ev.from[0]) + int(fin[0])) / 2, (int(ev.from[1]) + int(fin[1])) / 2]
	await tablero.focus(medio[0], medio[1], str(ev.a) != "")
	var golpear := func(g: Dictionary) -> void:
		if g.t == "trample":
			await tablero.anim_trample(g)
		elif g.t == "bubble_pop":
			await tablero.anim_bubble_pop(g.id, int(g.left))
		else:
			await tablero.anim_die(g.id)
	var donde := {}                                         # dónde estaba cada uno antes de que pasara
	for g in golpea:
		var v = tablero.views.get(g.id)
		if v != null and not donde.has(g.id):
			donde[g.id] = Vector2(v.x + 0.5, v.y + 0.5)
	var al_pasar := func(x: float, y: float) -> void:
		for g in faltan.duplicate():
			var p: Vector2 = donde.get(g.id, Vector2(x, y))
			if maxf(absf(p.x - x), absf(p.y - y)) < 2.3:
				faltan.erase(g)
				tareas.lanzar(golpear.bind(g))
	await tablero.tunel.anim_embiste(ev, al_pasar)
	for g in faltan:
		tareas.lanzar(golpear.bind(g))
	await tareas.esperar()
	for g in golpea:                                        # lo último que dice quien cayó
		if g.t == "die":
			var u: Dictionary = Game.unit_by_id(s, g.id)
			await _ultima_linea(u, false)
			await _duelo(str(u.id), "cae")


# Lo último que dice quien cae: lo del capítulo (la primera línea de su escena cae-<id> que
# corresponda) o, si no tiene, lo de src/data/elenco.js. El enjambre y los guardias sin
# nombre no dicen nada. mira: llevar la cámara a su pieza, que todavía está en el tablero.
func _ultima_linea(u: Dictionary, mira: bool) -> void:
	var texto := str(Data.ELENCO.get(str(u.id), {}).get("cae", ""))
	for l in chapter.script.get("cae-" + str(u.id), []):
		if l.get("si", []).all(func(c): return _cumple(c)):
			texto = str(l.text)
			break
	if texto == "":
		return
	if mira:
		await tablero.focus(u.x, u.y)
	await hud.say(s, [{"who": u.id, "text": texto}], Callable())


# Quien reacciona cuando cae alguien cercano (duelo, en src/data/elenco.js), si su pieza
# sigue en el tablero. como: "cae" si el otro cayó peleando, "capsula" si murió en su
# cápsula sin despertar. Después se lo reprocha al capitán, si el capitán también sigue ahí.
func _duelo(id: String, como: String) -> void:
	var d = Data.ELENCO.get(id, {}).get("duelo")
	if not (d is Dictionary):
		return
	var quien = Game.unit_by_id(s, str(d.get("who", "")))
	var texto := str(d.get(como, ""))
	if quien == null or not _en_el_tablero(quien) or texto == "":
		return
	await tablero.focus(quien.x, quien.y)
	var lineas := [{"who": quien.id, "text": texto}]
	var r = d.get("reproche")
	if r is Dictionary:
		var a = Game.unit_by_id(s, str(r.get("a", "")))
		if a != null and a.id != quien.id and _en_el_tablero(a):
			lineas.append({"who": quien.id, "text": str(r.text)})
	await hud.say(s, lineas, Callable())


# Si la pieza de u sigue a la vista. Las reglas van adelante de lo que se muestra (quien cae
# o sale más tarde en la misma tanda ya figura caído o afuera), así que se mira el tablero.
func _en_el_tablero(u: Dictionary) -> bool:
	return tablero.views.has(u.id) and tablero.views[u.id].alpha > 0.5


# Un combate: la cámara se acerca un poco, encuadrando a los dos que pelean. Se queda así
# hasta que termina todo lo que el combate trae (la experiencia y, si la hay, la subida de
# nivel): recién ahí vuelve al zoom de antes (ver _fin_de_pelea).
const PELEA := 1.26
var _zoom_pelea = null                      # el zoom al que hay que volver

func _zoom_de_pelea(a: Dictionary, d: Dictionary) -> void:
	if _zoom_pelea != null:
		return
	_zoom_pelea = _zoom_antes if _zoom_antes != null else tablero.zoom_goal()
	_zoom_antes = null
	if _sacudida():
		var quien: Dictionary = a if a.team == "player" else d
		await tablero.sacudida.de_pie(quien.x, quien.y)
	tablero.lean_between(a.x, a.y, d.x, d.y, minf(96.0, float(_zoom_pelea) * PELEA))
	await tablero.pause(260)


func _fin_de_pelea() -> void:
	if _zoom_pelea == null:
		return
	tablero.zoom_to(_zoom_pelea)
	_zoom_pelea = null


# u sube de nivel y le toca quedarse con una habilidad: una de las dos de su clase o, si
# le falta la primera de su clase (el oficio del relevo), esa sola.
func elegir_habilidad(u: Dictionary) -> void:
	var opciones: Array = Game.skill_options(u)
	if opciones.is_empty():
		return
	var id: String = await hud.choose_skill(u, opciones)
	if Game.pick_skill(s, u, id).is_empty():
		return
	hud.sync(s)


# Unos cuantos se quedan sin hielo: la cámara se aleja lo que haga falta para verlos juntos.
func _despiertan(ids: Array) -> void:
	var zoom: float = tablero.zoom_goal()
	var donde: Vector2 = tablero.meta()
	await tablero.abarcar(ids.map(func(id): return Game.unit_by_id(s, id)).map(func(u): return [int(u.x), int(u.y)]))
	await tablero.helada.anim_despiertan(ids)
	if s.flags.get("calefaccion", false):                   # no es que se acercaran: la encendieron
		s.flags["calefaccion"] = false
		s.flags["despertaron"] = true
		await scene("calefaccion")
	elif not s.flags.get("despertaron", false):
		s.flags["despertaron"] = true
		await scene("despiertan")
	tablero.zoom_to(zoom)
	tablero.volver_a(donde)


# La primera vez que alguien pisa una parte de la cubierta de carga se cuenta lo suyo.
func _mirar_alrededor() -> void:
	if _helada() and s.result == null:
		await play(Game.look_around(s))
		refresh()


# ---------- turnos ----------

func begin_player_phase(first: bool) -> void:
	tablero.actuaron.clear()
	refresh()
	if s.result != null:
		await finish()
		return
	if _en_la_boveda():
		await _caminar_adentro()
		return
	var pending: Array = Game.pending_units(s, "player")
	if pending.is_empty():                              # nadie puede moverse: el turno pasa solo
		await tablero.pause(350)
		await cycle()
		return
	if _descanso():                                     # quien esté en la consola ve la tarjeta del capitán
		await _mirar_tarjeta()
	var lead: Dictionary = pending[0]
	for u in pending:
		if u.id == campania.lider:
			lead = u
	if _en_el_tunel() or (first and _tunel()):
		var c := _centro_de_arranque()
		await tablero.focus(c.x, c.y, first)
	elif first and s.turn == 1 and (_casco() or _deshielo() or _descanso() or _cosecha() or _helada() or _sacudida() or _motin()):   # la tarima del centro, o el comedor entero
		var c := _centro_de_arranque()
		await tablero.focus(c.x, c.y, true)
	else:
		await tablero.focus(lead.x, lead.y, first)
	tablero.sync_apoyo()                                    # burbujas y señuelos: lo que diga la partida
	if _nave():
		if _popa():
			await _aviso_de_racha(lead)
		elif _deshielo():
			await _aviso_del_registro(lead)
		if _casco():
			await _hablan_en_el_casco()
		await _mirar_alrededor()
		set_mode("idle")
		if _helada():
			if s.turn == 1:
				hud.toast("El número sobre cada bicho congelado es el hielo que le queda. Baja en el momento en que alguien termina lo suyo cerca: 4 si se queda al lado, 3 a dos casillas, 2 a tres, 1 a cuatro. En cero, despierta ahí mismo.", 14000.0)
		elif _sacudida():
			_consejo_de_la_sacudida()
		elif _motin():
			if s.turn == 1:
				hud.toast(Hud.aviso_del_motin(s), 14000.0)
		elif _casco():
			if Game.adrift(s) != null:
				var f: Dictionary = Game.adrift(s)
				var ultimo: bool = Game.drift_left(s, f) <= 1
				hud.toast("%s flota a la deriva. El robot lanza su cable hasta seis casillas: hay que traerlo %s." % [f.name, "en este turno" if ultimo else "en este turno o en el próximo"], 12000.0)
			elif s.turn == 1:
				if s.has("robot"):
					hud.toast("Un golpe empuja cuatro casillas, y el de un cortador, seis. En la zanja nadie se mueve. A quien sale despedido lo trae el robot, si llega a seis casillas en dos turnos. Al lado del robot se recarga la espuma.", 14000.0)
				else:
					hud.toast("Un golpe empuja cuatro casillas, y el de un cortador, seis. En la zanja nadie se mueve. A quien sale despedido lo sostiene su compañero mientras tenga los pies en la nave. El cable da siete casillas: ninguno de los dos se aleja más que eso del otro.", 14000.0)
		elif _en_el_tunel():
			if s.turn == 1:
				hud.toast("El carro se maneja una vez por turno, antes o después de pelear: se toca el carro y después la marca adonde tiene que llegar. Las marcas naranjas son un choque.", 12000.0)
		elif _tunel():
			if int(s.turn) == int(s.get("llego", 0)) + 1:
				hud.toast("Hay que hacer que el perforador se estrelle: se rocía a alguien con el señuelo y se lo deja detrás de una columna. En ámbar se ve por dónde va a correr.", 14000.0)
		elif s.turn == 1 and _descanso():
			hud.toast("Hay suministros en algún lugar de la cubierta: hay que encontrarlos y dejarlos en el comedor. Las compuertas se mueven desde la consola (se toca) o a mano, y lo que hay detrás no se ve hasta abrirlas.", 14000.0)
		elif s.turn == 1 and _cosecha():
			hud.toast("Con alguien parado adentro, un cantero no se infesta. Quien esté parado en uno sano puede cosecharlo. Al tocar a Vera, en la antesala, dice cuál corre más peligro.", 12000.0)
		elif s.turn == 1:
			hud.toast("Para mover una pieza con aro azul hay que tocarla. Al tocar una casilla vacía se abre el menú.", 9000.0)
		return
	set_mode("idle")
	if s.turn == 1:
		hud.toast("Tocá una de tus piezas (aro azul) para moverla, o una casilla vacía para abrir el menú.", 9000.0)


# La sirena, en el turno en que va a soplar la racha: arranca fuerte y después sigue de fondo,
# más baja y más espaciada, hasta que el viento se llevó lo que se iba a llevar.
func _tocar_sirena() -> void:
	if not tablero.en_alarma():
		_sirenas = 0
		_sirena_en = 0.0
		return
	if tablero.now < _sirena_en or mode == "over":
		return
	sonido.tocar("sirena", 0.0 if _sirenas < 2 else (-9.0 if _sirenas < 4 else -14.0), 1.0, 0.0)
	_sirenas += 1
	_sirena_en = tablero.now + (2600.0 if _sirenas < 2 else 7800.0)


# En el turno en que va a soplar la racha quedan encendidos los anclajes, los únicos lugares
# seguros de la sala, y toda la sala queda en rojo, con la sirena. La primera vez, Greta y el capitán lo explican y de cada anclaje sale
# un haz de luz.
func _aviso_de_racha(lead: Dictionary) -> void:
	var sopla: bool = Game.gust_in(s) == 0
	tablero.aviso_racha = sopla
	if not sopla:
		return
	if not s.flags.get("sawGust", false):
		set_mode("busy")
		await scene(_version(["racha", "rachaSinGreta", "rachaSinCapitan", "rachaSinLosDos", "rachaSoloQuiroga", "rachaSoloNico", "rachaSolo"]))
		s.flags["sawGust"] = true                      # desde acá la interfaz cuenta cuánto falta para la racha
		hud.sync(s)
		await tablero.focus(int(s.w) / 2, int(s.h) / 2 - 2, true)
		await tablero.anim_anclajes(lead.x, lead.y)
	else:
		tablero.anim_anclajes(lead.x, lead.y)                  # el haz de cada anclaje, sin frenar el turno


# En la sala de relevo, unos turnos antes de que reviente el registro del piso, la
# ingeniera avisa: todavía se llega a soldarlo. Hay cosas que solo percibe cierto
# personaje (sense, en el conducto): sin ella en la sala, los demás oyen un ruido que viene
# de abajo y nada más; nadie sabe qué es ni cuánto falta, y el marcador tampoco lo cuenta.
func _aviso_del_registro(lead: Dictionary) -> void:
	if s.flags.get("sawHatch", false) or s.flags.get("heardHatch", false):
		return
	for b in s.breaches:
		if b.get("floor", false) and b.open and int(b.burst) > 0 and int(s.turn) >= int(b.get("warn", int(b.burst) - 1)) and Game.entry_in(s, b) >= 0:
			var siente := str(b.get("sense", ""))
			set_mode("busy")
			if siente == "" or _voz(siente) != "":
				s.flags["sawHatch"] = true
				sonido.tocar("alarma", -4.0)
				await scene("registro")
				hud.sync(s)                                     # desde acá el marcador cuenta cuánto falta
			else:
				s.flags["heardHatch"] = true
				sonido.tocar("revienta", -14.0, 0.7)
				await scene("ruido")
			await tablero.focus(lead.x, lead.y)


# Cierra el turno del jugador: vecinos, Guardia, derrumbe y vuelta a empezar.
func cycle() -> void:
	clear_selection()
	hud.toast("")
	set_mode("busy")
	if _en_el_tunel() and not s.carro.movio and int(s.carro.vel) > 0:      # nadie lo manejó: sigue derecho
		await play(Game.act_drive(s, Game.drive_plan(s, int(s.carro.vel), 0), true))
		if s.result != null:
			await finish()
			return
	var descarga := {}
	if _sacudida() and Game.roll_in(s) == 1:
		descarga = Game.roll_plan(s)
		if descarga.racimo != null: descarga["lleva"] = int(descarga.racimo.lleva)
	await play(Game.end_phase(s))
	if _recien_giro:                                        # ya se contó quién cayó y quién no
		_recien_giro = false
		await _la_primera("primer_giro")
		if not descarga.is_empty(): _como_fue_la_descarga(descarga)
	if s.result == null and s.phase in ["ally", "rival"]:
		await run_ai(str(s.phase))
		if s.result == null:
			await play(Game.end_phase(s))
	if s.result == null and s.phase == "enemy":
		await run_ai("enemy")
		if s.result == null:
			await play(Game.end_phase(s))
	if s.result != null:
		await finish()
		return
	checkpoint()
	await begin_player_phase(false)


# Los refuerzos aparecen todos a la vez, vengan de donde vengan. Si llegan por un solo lado la
# cámara va ahí; si es por varios, se aleja lo que haga falta para verlos juntos.
func _entran(entran: Array) -> void:
	var a_la_vista: Array = entran.filter(func(e): return tablero.se_ve(int(e.x), int(e.y)))      # lo que no se ve, la cámara no lo delata
	var zoom: float = tablero.zoom_goal()
	var donde: Vector2 = tablero.meta()
	await tablero.abarcar(a_la_vista.map(func(e): return [int(e.x), int(e.y)]))
	if _casco():
		await tablero.casco.anim_suben(entran)
	else:
		await tablero.anim_spawn(entran)
	tablero.zoom_to(zoom)
	tablero.volver_a(donde)


func run_ai(team: String) -> void:
	var caminando := Tareas.new()
	if prisa and team in ["enemy", "rival"]:                # se elige en el menú del mapa: el turno del enemigo, al doble
		tablero.speed = speed * 2.0
	var a_oscuras := false                                  # si algo se movió donde no se ve
	tablero.actuaron.clear()
	var listo := func(cual: String) -> void:                # en gris recién cuando se lo vio terminar
		if team in ["enemy", "rival"]: tablero.actuaron[cual] = true
	for u in s.units:
		if u.team == team and Game.on_map(u) and u.acted: listo.call(u.id)      # los aturdidos, que hoy no hacen nada
	while s.result == null:
		var orden: Array = AI.ai_order(s, team)
		if orden.is_empty():
			break
		var u: Dictionary = orden[0]
		var plan: Dictionary
		if _motin() and team != "enemy":
			plan = AI.plan_mutiny(s, u)
		else:
			plan = AI.plan_ally(s, u) if team == "ally" else AI.plan_enemy(s, u)
		var moved: bool = plan.x != u.x or plan.y != u.y
		var camino: Array = plan.path
		var id: String = u.id
		Game.move_unit(s, u, plan.x, plan.y, camino)
		var accion = plan.get("action")
		var tipo = accion.type if accion != null else null
		if tipo == "attack":
			await caminando.esperar()
			await tablero.focus(plan.x, plan.y)
			if moved:
				await tablero.anim_move(id, camino, 55)
			await play(Game.act_attack(s, u, Game.unit_by_id(s, accion.target)))
			listo.call(id)
		elif tipo == "escape":
			var ev: Array = Game.act_escape(s, u)
			var salida := func() -> void:
				if moved:
					await tablero.anim_move(id, camino, 50)
				await play(ev)
			caminando.lanzar(salida)
			await tablero.pause(60)
		elif tipo != null and _motin() and team != "enemy":     # cura, cierra una compuerta, toma el timón…
			await caminando.esperar()
			await tablero.focus(plan.x, plan.y)
			if moved:
				await tablero.anim_move(id, camino, 55)
			await play(Game.act_plan(s, u, accion))
			listo.call(id)
		else:
			Game.act_wait(s, u)
			if moved and not tablero.a_la_vista(u):              # detrás de una compuerta cerrada: se mueve y no se ve
				tablero.place(id, plan.x, plan.y)
				a_oscuras = true
				listo.call(id)
			elif moved:
				var paseo := func() -> void:
					await tablero.anim_move(id, camino, 50)
					listo.call(id)
				caminando.lanzar(paseo)
				await tablero.pause(45)
			else:
				listo.call(id)
	await caminando.esperar()
	tablero.speed = speed
	if a_oscuras:                                           # se lo oye, eso sí
		sonido.tocar("enjambre", -17.0, 0.8)
		await tablero.pause(260)
	elif not tablero.actuaron.is_empty():                   # que se alcance a ver apagado al último
		await tablero.pause(200)
	hud.sync(s)


func finish() -> void:
	clear_selection()
	set_mode("busy")
	clear_save()
	hud.sync(s)
	await tablero.pause(600)
	tablero.aviso_racha = false
	if _motin() and s.result == "victory" and not _en_la_boveda():      # terminó la pelea; falta ver por qué se peleaba
		_telon_queda = true
		await scene("final")
		_telon_queda = false
		await _entran_en_la_boveda()
		return
	if _en_la_boveda():
		_mirar_la_baliza()
		_telon_queda = true
		await scene("mira_baliza")
		_telon_queda = false
	if ((_deshielo() or _descanso() or _cosecha() or _tunel() or _casco() or _helada() or _sacudida()) and s.result == "victory") or ((_tunel() or _casco()) and s.result == "retreat"):
		_telon_queda = true
		await scene("final" if s.result == "victory" else "retirada")
		_telon_queda = false
		if _descanso():
			Game.cumplir_juicio(s)                          # la sentencia, después de la última palabra
	# la sala ganada o perdida le deja lo suyo al capítulo que sigue; una derrota no deja nada
	var sigue := false
	if s.result == "victory" or s.result == "retreat":
		dejar_legado(cap + 1, Game.legado(s))
		sigue = cap + 1 < campania.capitulos.size()
		_anotar_logros(not sigue and campania.get("termina", false) and s.result == "victory")
	set_mode("over")
	sonido.tocar("victoria" if s.result == "victory" else "derrota")
	hud.show_end(s, sigue)
	hud.ofrecer_guardar(campania.has("avance") and s.result != "defeat")
	hud.show_logros_del_final(_logrados)
	hud.telon(false, "", true)


# ---------- la bóveda ----------

# Baja el telón, cambia el tablero y se entra: primero a oscuras, hasta que la baliza late.
func _entran_en_la_boveda() -> void:
	hud.toast("")
	if not hud.telon_open():
		await hud.telon(true, "La bóveda")
	Game.enter_vault(s)
	_ver_logros()                                           # quiénes entraron, y cuántos llegaron hasta acá
	tablero.hl.cursor = null
	tablero.ocultos = {}
	tablero.forget_zoom()
	_zoom_elegido = false
	_zoom_antes = null
	tablero.set_state(s)
	tablero.resize()
	_zoom_de_dedo()
	hud.sync(s)
	tablero.boveda.apagar()
	await scene("adentro")
	tablero.boveda.encender()
	if hud.telon_open():
		await hud.telon(false)
	checkpoint()
	await _caminar_adentro()


# Ahí adentro no corre el tiempo: cada uno camina cuanto quiera, y se mira lo que haya.
func _caminar_adentro() -> void:
	Game.free_again(s)
	hud.sync(s)
	var guia: Dictionary = Game.pending_units(s, "player")[0]
	await tablero.focus(int(guia.x), int(guia.y) - 3, true)
	set_mode("idle")
	if s.mirados.is_empty():
		hud.toast("Aquí no hay turnos: se puede caminar libremente y mirar de cerca lo que hay. Al acercarse a la baliza, termina.", 9000.0)


# Del final de un capítulo al que sigue, con lo que quedó de la tripulación.
func seguir() -> void:
	if cap + 1 >= campania.capitulos.size():
		return
	cap += 1
	chapter = Data.chapter(_cap().datos)
	_zoom_elegido = false
	_zoom_antes = null
	tablero.forget_zoom()
	hud.set_campaign(campania.id, cap, campania.capitulos.size(), _nota_del_legado())
	await new_game()


# ---------- selección y acciones del jugador ----------

func refresh() -> void:
	tablero.hl.danger = AI.danger_tiles(s, Game.seen_tiles(s)) if danger and not s.is_empty() and s.result == null else null
	if not s.is_empty():
		tablero.mirar()
		if visto != null and not tablero.a_la_vista(visto):      # se cerró una compuerta delante de quien se estaba mirando
			inspect(null)
		_ver_el_calor()
	hud.sync(s)


func _limpiar_resaltes() -> void:
	for k in ["move", "attack", "heal", "path", "targets", "tinte", "tiro", "onda"]:
		tablero.hl[k] = null
	if _en_previa:                                          # dónde van a aparecer los que se elijan
		tablero.hl.move = {}
		for i in mini(int(s.grupo.cupo), Game.can_go(s).size()):
			tablero.hl.move[Game.key(int(s.grupo.lugares[i][0]), int(s.grupo.lugares[i][1]))] = true
	tablero.casco.atado = null


func clear_selection() -> void:
	if sel != null and tablero.is_held(sel.id):
		tablero.drop(sel.id, sel.x, sel.y)          # la pieza vuelve a su casilla
	sel = null
	visto = null
	origin = null
	reach = null
	stops = null
	kind = null
	targets = []
	target = null
	tablero.habla = {}
	_limpiar_resaltes()
	hud.hide_menu()
	hud.hide_forecast()
	hud.hide_orden()
	tablero.tunel.manejo = null
	tablero.tunel.pared = null
	hud.show_unit(s, null)
	if not s.is_empty():
		_ver_el_calor()
	_alejar()


# Hay una casilla donde puede parar a `lejos` pasos o menos de (x, y).
func _cerca(x: int, y: int, lejos: int = 1) -> bool:
	for dy in range(-lejos, lejos + 1):
		for dx in range(-lejos, lejos + 1):
			var d := absi(dx) + absi(dy)
			if d >= 1 and d <= lejos and x + dx >= 0 and y + dy >= 0 and stops.has(Game.key(x + dx, y + dy)):
				return true
	return false


# En la sacudida, quien está atado al control de la gravedad no camina.
func _no_camina(u: Dictionary) -> bool:
	return _sacudida() and str(u.id) == str(s.piloto)


# Elegir a alguien. Si no puede caminar, se abre derecho lo que puede hacer.
func _elegir(u: Dictionary) -> void:
	select(u)
	if _no_camina(u):
		point_at(u.x, u.y)
		await move_sel(u.x, u.y)
		if mode == "busy" and sel != null and is_same(sel, u):
			open_menu()


var _senalada = null                        # a quién señaló la última vez next_unit, sin elegirlo

func select(u: Dictionary) -> void:
	clear_selection()
	_senalada = null
	sel = u
	origin = [u.x, u.y]
	origin_dir = u.dir
	var occ: Dictionary = Game.occupancy(s)
	reach = Game.reachable(s, u, occ)
	stops = {}
	for n in reach.values():
		if Game.can_stop(occ, u, n.x, n.y):
			stops[Game.key(n.x, n.y)] = true
	tablero.hl.move = stops
	if _casco():
		tablero.casco.atado = Game.leash(s, u)          # hasta dónde lo deja llegar el cable
	if tablero.is_piece(u):
		tablero.hold(u.id, u.x, u.y)                # las piezas 3D se levantan del tablero

	# en rojo, lo que podría atacar desde cualquiera de esas casillas
	var solo_mueve: bool = u.has("resto") or Game.dizzy(s, u)      # ya actuó (le queda terminar de moverse), o recién despierta
	var w = Game.weapon_of(u)
	if w != null and not solo_mueve and not _en_la_boveda():
		var borde := {}
		var wmin: int = w.min
		var wmax: int = w.max
		for k in stops:
			var px: int = Game.key_x(k)
			var py: int = Game.key_y(k)
			for dy in range(-wmax, wmax + 1):
				for dx in range(-wmax, wmax + 1):
					var d := absi(dx) + absi(dy)
					var x := px + dx
					var y := py + dy
					if d < wmin or d > wmax or not Game.walkable(s, x, y):
						continue
					var kk: int = Game.key(x, y)
					if stops.has(kk) or borde.has(kk):
						continue
					if Game.weapon_reaches(s, w, px, py, x, y) if _nave() else (d == 1 or Game.line_of_sight(s, px, py, x, y)):
						borde[kk] = true
		if _sacudida():                                     # y a quien esté en una pared, en el techo o en otro piso
			for o in s.units:
				if o.team != "enemy" or not Game.on_map(o) or borde.has(Game.key(o.x, o.y)): continue
				if stops.keys().any(func(k): return Game.weapon_reaches(s, w, Game.key_x(k), Game.key_y(k), o.x, o.y)):
					borde[Game.key(o.x, o.y)] = true
		tablero.hl.attack = borde
	# en verde, a quién podría curar; con esquinas, las puertas o la palanca a mano
	var cls: Dictionary = Game.class_of(u) if not (solo_mueve or u.get("fijo", false)) else {}
	if cls.get("heal", 0):
		var cura := {}
		for o in s.units:
			if Game.on_map(o) and not is_same(o, u) and Game.friendly(o, u) and o.hp < o.maxhp and _cerca(o.x, o.y):
				cura[Game.key(o.x, o.y)] = true
		tablero.hl.heal = cura
	var abre: bool = cls.get("opens", false)
	var palanca: bool = cls.get("lever", false)
	if abre or palanca:
		var marcas := []
		for y in range(s.h - s.fallen):
			for x in range(s.w):
				var t: String = s.tiles[y][x]
				if ((t == "D" and abre) or (t == "L" and palanca and not s.leverPulled)) and _cerca(x, y):
					marcas.append([x, y])
		tablero.hl.targets = marcas if not marcas.is_empty() else null
	if cls.get("seals", false) and _nave():                 # con esquinas, las aberturas que alcanza a soldar
		var bocas := []
		for b in Game.open_breaches(s):
			if _cerca(b.x, b.y, int(s.carro.alcance) if _en_el_tunel() else 1):
				bocas.append([b.x, b.y])
		tablero.hl.targets = bocas if not bocas.is_empty() else null
	if _helada() and not solo_mueve and not u.get("fijo", false):      # y las cunas en las que puede hacer algo, o el control de la calefacción
		var cunas := []
		for q in s.cunas:
			if _cerca(q.x, q.y) and Game.berths_near(s, q.x + 1, q.y).any(func(o): return is_same(o, q)):
				cunas.append([q.x, q.y])
		if stops.keys().any(func(k): return Game.heater_near(s, Game.key_x(k), Game.key_y(k))):
			cunas.append([int(s.heater.x), int(s.heater.y)])
		if not cunas.is_empty():
			tablero.hl.targets = cunas
	if _motin() and not _en_la_boveda() and not solo_mueve and not u.get("fijo", false):      # y lo que termina el capítulo, si llega
		var metas := []
		if s.modo == "timon" and stops.keys().any(func(k): return Game.at_helm(s, u, Game.key_x(k), Game.key_y(k))):
			metas.append(s.timon)
		if stops.keys().any(func(k): return Game.can_open_vault(s, u, Game.key_x(k), Game.key_y(k))):
			metas.append_array(s.boveda.puerta)
		if not metas.is_empty():
			tablero.hl.targets = metas
	if _sacudida() and not solo_mueve and not u.get("fijo", false):      # las manivelas que alcanza, y el control de la gravedad si no lo tiene nadie
		var usos := {}
		for k in stops:
			for m in Game.cranks_near(s, Game.key_x(k), Game.key_y(k)):
				usos[Game.tile_of(s, m)] = true
			if Game.can_take_helm(s, u, Game.key_x(k), Game.key_y(k)):
				usos[Game.tile_of(s, s.timon)] = true
		if not usos.is_empty():
			tablero.hl.targets = usos.keys()
	if u.has("robot") and Game.adrift(s) != null:          # el robot: con esquinas, a quién traer; en verde, desde dónde le llega
		var f: Dictionary = Game.adrift(s)
		var desde := {}
		for k in stops:
			if Game.hauls(s, u, Game.key_x(k), Game.key_y(k)) != null:
				desde[k] = true
		tablero.hl.heal = desde
		tablero.hl.targets = [[int(f.x), int(f.y)]]
	set_mode("move")
	_marcar_charlas(u)
	_llevada = false
	if not _en_la_boveda():
		_acercar(u)
		_mostrar_ficha(u)
	hud.toast("")


# Tocar una unidad que no se puede mover abre su ficha y, si es de la Guardia, marca hasta
# dónde llega su ataque. Con null se cierra.
func inspect(u) -> void:
	visto = u
	tablero.hl.attack = null
	if u != null:
		sonido.tocar("pagina")
		_acercar(u)
		hud.toast("")
	else:
		_alejar()
	_mostrar_ficha(u)
	if u != null and u.team in ["enemy", "rival"] and Game.on_map(u):
		for th in AI.build_threat(s):
			if is_same(th.e, u):
				tablero.hl.attack = th.tiles


# La mejor casilla alcanzable que cumple ok(); desempata por nota y después por pasos.
# Si la pieza ya va en la mano sobre una casilla que cumple, es esa: lo que se ve flotando
# es donde queda, no otra casilla que al juego le parezca mejor.
func best_spot(ok: Callable, nota: Callable = Callable()):
	var v = tablero.views.get(sel.id) if sel != null else null
	if v != null and v.held != null:
		var k: int = Game.key(int(v.held.x), int(v.held.y))
		if stops.has(k) and ok.call(reach[k]):
			return reach[k]
	var best = null
	var best_sc := 0.0
	for k in stops:
		var n: Dictionary = reach[k]
		if not ok.call(n):
			continue
		var sc: float = nota.call(n) if nota.is_valid() else 0.0
		if best == null or sc > best_sc or (sc == best_sc and n.cost < best.cost):
			best = n
			best_sc = sc
	return best


func _al_lado(x: int, y: int) -> Callable:
	return func(p: Dictionary) -> bool: return absi(p.x - x) + absi(p.y - y) == 1


func move_sel(x: int, y: int) -> void:
	var u: Dictionary = sel
	_limpiar_resaltes()
	var held: bool = tablero.is_held(u.id)              # una pieza 3D: va por el aire y cae
	if x == u.x and y == u.y:
		if held:
			set_mode("busy")
			await tablero.drop(u.id, x, y)
		return
	var path: Array = Game.path_to(reach, x, y)
	set_mode("busy")
	Game.move_unit(s, u, x, y, path)
	if held:
		await tablero.drop(u.id, x, y)
	else:
		await tablero.anim_move(u.id, path, 60)
	if _sacudida():                                         # si pasó a otra cara, se la mira como piso
		await tablero.sacudida.pararse_en(x, y)


func undo_move() -> void:
	var u: Dictionary = sel
	sonido.tocar("cancelar")
	Game.move_unit(s, u, origin[0], origin[1])
	u.dir = origin_dir
	tablero.place(u.id, u.x, u.y)
	if _no_camina(u):                                       # al menú llegó derecho: no hay camino que volver a elegir
		clear_selection()
		set_mode("idle")
		return
	select(u)


func open_menu() -> void:
	var c: Dictionary = Game.commands_at(s, sel)
	var items := []
	if c.get("recoger") != null:                            # alguien cuelga del cable: primero, eso
		items.append({"id": "recoger", "label": "Lanzar el cable" if sel.has("robot") else "Recoger el cable", "corto": "Lanzar" if sel.has("robot") else "Recoger", "nota": "vuelve %s" % str(c.recoger.name)})
	if not c.attack.is_empty():
		items.append({"id": "attack", "label": "Atacar"})
	if not c.heal.is_empty():
		items.append({"id": "heal", "label": "Curar"})
	if Game.apoyo_of(sel) > 0:                              # el proyector y el señuelo: contados. Sin ninguno, en gris
		for k in [["burb", "Burbuja láser", "Burbuja"], ["cebo", "Señuelo", "Señuelo"]]:
			var usos: int = Game.uses_left(sel, k[0])
			if not c[k[0]].is_empty():
				items.append({"id": k[0], "label": k[1], "corto": k[2], "nota": "queda 1" if usos == 1 else "quedan %d" % usos})
			elif usos == 0 and not sel.get("flota", false):
				items.append({"id": k[0], "label": k[1], "corto": k[2], "gris": true, "nota": "se recarga abajo" if k[0] == "cebo" and _en_el_tunel() else "sin usos"})
	if c.get("espuma") != null:
		items.append({"id": "espuma", "label": "Espuma de sellado", "corto": "Espuma", "nota": "queda 1" if int(s.espuma) == 1 else "quedan %d" % int(s.espuma)})
	elif s.has("robot") and int(s.espuma) <= 0 and int(c.get("recarga", 0)) <= 0 and Game.spray_of(s, sel) > 0 and not sel.get("flota", false):
		items.append({"id": "espuma", "label": "Espuma de sellado", "corto": "Espuma", "gris": true, "nota": "se recarga en el robot" if int(s.robot.repuesto) > 0 else "no queda"})
	if int(c.get("recarga", 0)) > 0:
		items.append({"id": "recargar", "label": "Recargar la espuma", "corto": "Recargar", "nota": "+%d" % int(c.recarga)})
	for q in c.get("despertar", []):                        # de a una: casi nunca hay dos cunas a mano
		var quien: String = str(q.def.name) if q.id == "duarte" or not q.get("hace_falta", false) else "quien duerme"
		items.append({"id": "despertar", "label": "Encender la cuna" if int(q.fase) == 0 else "Despertar a %s" % quien, "corto": "Encender" if int(q.fase) == 0 else "Despertar", "nota": "se abre en 1 turno" if int(q.fase) == 0 else ""})
		break
	if not c.get("traer", []).is_empty():
		items.append({"id": "traer", "label": "Traer con el gancho", "corto": "Traer"})
	if c.get("calefaccion", false):
		items.append({"id": "calefaccion", "label": "Encender la calefacción", "corto": "Encender"})
	if not c.get("bomba", {}).is_empty():
		var cargas: int = Game.charges_left(sel)
		items.append({"id": "bomba", "label": "Lanzar una carga", "corto": "Carga", "nota": "queda 1" if cargas == 1 else "quedan %d" % cargas})
	elif Game.charges_total(sel) > 0 and Game.charges_left(sel) == 0 and not Game.dizzy(s, sel):
		items.append({"id": "bomba", "label": "Lanzar una carga", "corto": "Carga", "gris": true, "nota": "sin cargas"})
	if not c.adre.is_empty():
		items.append({"id": "adre", "label": "Adrenalina", "nota": "queda 1" if int(sel.get("adre", 0)) == 1 else "quedan %d" % int(sel.get("adre", 0))})
	if c.supply:
		items.append({"id": "supply", "label": "Recoger suministros", "corto": "Recoger"})
	if not c.open.is_empty():
		items.append({"id": "open", "label": "Abrir puerta", "corto": "Abrir"})
	if c.lever:
		items.append({"id": "lever", "label": "Tirar de la palanca", "corto": "Palanca"})
	if not c.seal.is_empty():
		var b: Dictionary = c.seal[0]
		var faltan: int = int(b.need) - int(b.done)
		var turnos := ("%d turnos" % faltan) if faltan > 1 and c.seal.size() == 1 else ""
		if _deshielo():
			items.append({"id": "seal", "label": "Soldar el registro" if b.get("floor", false) and c.seal.size() == 1 else "Soldar el conducto", "corto": "Soldar", "nota": turnos})
		elif _casco():
			items.append({"id": "seal", "label": "Soldar la grieta", "corto": "Soldar", "nota": turnos})
		else:
			items.append({"id": "seal", "label": "Sellar la grieta" if _tunel() else "Sellar la abertura", "corto": "Sellar", "nota": turnos})
	if _cosecha():
		if c.cosechar != null:
			var rinde: int = Game.yield_of(s, c.cosechar)
			items.append({"id": "cosechar", "label": "Cosechar: %s" % str(c.cosechar.name).to_lower(), "corto": "Cosechar", "nota": "1 caja" if rinde == 1 else "%d cajas" % rinde})
		if not c.quemar.is_empty():
			var uno: bool = c.quemar.size() == 1
			items.append({"id": "quemar", "label": "Quemar: %s" % str(c.quemar[0].name).to_lower() if uno else "Quemar un cantero", "corto": "Quemar",
				"nota": "alcanza a la tripulación" if uno and not Game.in_bed(s, c.quemar[0], false).is_empty() else ""})
		if c.cargar != null:
			items.append({"id": "cargar", "label": "Cargar la caja", "corto": "Cargar"})
		if c.soltar:
			var a_salvo: bool = Game.safe(s, sel.x, sel.y)
			items.append({"id": "soltar", "label": "Dejar la caja en la antesala" if a_salvo else "Dejar la caja", "corto": "Dejar", "nota": "" if a_salvo else "no está a salvo"})
		if not c.pasar.is_empty():
			items.append({"id": "pasar", "label": "Pasar la caja", "corto": "Pasar"})
		if not c.tomar.is_empty():
			items.append(_item_tomar(c.tomar))
	if _motin():
		items = _items_del_motin(c, items)
	if _sacudida():
		items = _items_de_la_sacudida(c, items)
	if _descanso():
		if int(c.consola) > 0:
			items.append({"id": "consola", "label": "Compuertas", "nota": "1 orden" if int(c.consola) == 1 else "%d órdenes" % int(c.consola)})
		if not c.puerta.is_empty():
			var abre: bool = c.puerta.any(func(d): return not d.open)
			var cierra: bool = c.puerta.any(func(d): return d.open)
			items.append({"id": "puerta", "label": "Mover una compuerta" if abre and cierra else ("Abrir la compuerta" if abre else "Cerrar la compuerta"), "corto": "Compuerta" if abre and cierra else ("Abrir" if abre else "Cerrar")})
		if c.cargar != null:
			items.append({"id": "cargar", "label": "Cargar: %s" % _nombre_de_caja(str(c.cargar.tipo)).to_lower(), "corto": "Cargar"})
		if c.soltar:
			var en_mesa: bool = Game.in_mess(s, sel.x, sel.y)
			items.append({"id": "soltar", "label": "Dejar la caja en el comedor" if en_mesa else "Dejar la caja", "corto": "Dejar", "nota": "" if en_mesa else "fuera del comedor"})
		if not c.pasar.is_empty():
			items.append({"id": "pasar", "label": "Pasar la caja", "corto": "Pasar"})
		if not c.tomar.is_empty():
			items.append(_item_tomar(c.tomar))
		if not c.charla.is_empty():
			items.append({"id": "charla", "label": "Conversar"})
		elif not c.hablaria.is_empty():                     # hay con quién, pero ahora no se puede: se ve en gris, y dice por qué
			items.append({"id": "charla", "label": "Conversar", "gris": true, "nota": "ambos en la mesa"})
		if not c.registrar.is_empty():
			items.push_front({"id": "registrar", "label": "Registrar la terminal", "corto": "Registrar"})      # primero: a eso vino
	if c.get("antena", false):
		items.append({"id": "antena", "label": "Revisar la antena", "corto": "Antena"})
	if c.get("debe", false):
		items.append({"id": "escape", "label": "Entrar en la nave", "corto": "Entrar", "gris": true, "nota": "antes, la antena"})
	elif c.escape:
		items.append({"id": "escape", "label": "Entrar en la nave" if _casco() else ("Retirarse" if _nave() else "Escapar"), "corto": "Entrar" if _casco() else ("Retirarse" if _nave() else "Escapar")})
	# con una caja en brazos y nada más que hacer con ella que dejarla o pasarla, lo primero
	# es quedarse quieto: la opción de arriba es la que se aprieta sin querer
	var esperar := {"id": "wait", "label": "Seguir caminando" if _en_la_boveda() else "Esperar", "corto": "Seguir" if _en_la_boveda() else "Esperar"}
	if not items.is_empty() and items.all(func(i): return i.id in ["soltar", "pasar"]):
		items.push_front(esperar)
	else:
		items.append(esperar)
	items.append({"id": "cancel", "label": "Cancelar"})
	var cabecera := []
	if _cosecha() and c.cosechar != null and Game.yield_of(s, c.cosechar) == 1:
		var espera: int = int(c.cosechar.madura) - int(s.turn)
		cabecera.append(["Sin madurar. En %s rinde dos cajas" % ("1 turno" if espera == 1 else "%d turnos" % espera), Hud.AMBAR])
	var marca: String = Game.colossus_tiles(s).get(Game.key(sel.x, sel.y), "") if _cosecha() else ""
	if marca != "":
		cabecera.append(["Aquí cae el árbol al final de este turno" if marca == "arbol" else "Por aquí pasa al final de este turno", Hud.ROJO])
	if _tunel() and sel.get("senuelo", false):
		cabecera.append(["Lleva el señuelo: el perforador %s" % ("afloja el paso" if _en_el_tunel() else "corre hacia aquí al final de este turno"), Hud.AMBAR])
	if _cosecha() and Game.in_gate(s, sel.x, sel.y):
		cabecera.append(["En el umbral, donde baja la compuerta: todavía no está a salvo", Hud.ROJO if s.flags.get("arrasada", false) else Hud.AMBAR])
	if _cosecha() and sel.has("carga") and Game.safe(s, sel.x, sel.y):
		cabecera.append(["La caja ya cuenta como comida a salvo, en brazos o en el piso", Hud.VERDE])
	elif (_descanso() or _cosecha()) and sel.has("carga"):
		cabecera.append(["Lleva una caja: no puede atacar y camina un paso menos", Hud.AMBAR])
	if _helada():
		cabecera.append_array(_lo_que_calienta())
	if _sacudida():
		cabecera.append_array(_lo_que_le_espera(c))
	if _motin() and not _en_la_boveda():
		cabecera.append_array(_lo_que_trae_encima(c))
	if _casco():
		var colgado = Game.holding(s, sel)
		var al_otro_lado = Game.partner_of(s, sel)
		if sel.has("robot"):
			cabecera.append_array(_lo_que_puede_el_robot(c))
		elif colgado != null:
			cabecera.append(["Sujeta a %s: si sale despedido, se pierden los dos" % str(colgado.name) if Game.only_holder(s, sel) else "Sujeta a %s" % str(colgado.name), Hud.ROJO])
		elif Game.has_grip(s, sel.x, sel.y):
			cabecera.append(["En la zanja: ningún golpe lo mueve", Hud.VERDE])
		elif Game.al_borde(s, sel.x, sel.y):
			if Game.robot_of(s) != null:
				var n: int = Game.robot_risk(s, sel, sel.x, sel.y)
				cabecera.append(["Un golpe puede sacarlo de la nave, y el robot no llegaría a traerlo", Hud.ROJO] if n > int(s.robot.turnos)
					else ["Un golpe puede sacarlo de la nave. El robot lo traería %s" % ("en el turno siguiente" if n <= 1 else "en %d turnos" % n), Hud.AMBAR])
			elif Game.holder_of(s, sel) != null:
				var firme: Dictionary = Game.holder_of(s, sel)
				cabecera.append(["Un golpe puede sacarlo de la nave. Lo sostiene %s%s" % [str(firme.name), ", firme en la zanja" if Game.has_grip(s, firme.x, firme.y) else ", y el cable lo arrastraría"], Hud.AMBAR])
			else:
				cabecera.append(["Un golpe puede sacarlo de la nave, y nadie lo sostiene" if al_otro_lado != null else "Va sin cable: un golpe puede sacarlo de la nave para siempre", Hud.ROJO])
		if Game.taut(s, sel):
			cabecera.append(["El cable no da más: %s está en la otra punta" % str(al_otro_lado.name), Hud.AMBAR])
	if _nave() and Game.gust_in(s) == 0:                    # qué le hace la racha si termina el turno acá
		var tiron = Game.gust_pull(s, sel)
		var sin_freno = Game.gust_pull(s, sel, null, null, true)      # si quien la frena se corre
		if tiron == null and sin_freno == null:
			cabecera.append(["Sobre un anclaje: la descompresión no la mueve", Hud.VERDE])
		elif tiron != null and tiron.out:
			cabecera.append(["Sin anclaje: la descompresión la saca de la nave", Hud.ROJO])
		elif sin_freno != null and sin_freno.out:
			cabecera.append(["Sin anclaje: si nadie la frena, la descompresión la saca de la nave", Hud.ROJO])
		else:
			cabecera.append(["Sin anclaje: la descompresión la arrastra", Hud.AMBAR])
	_limpiar_resaltes()
	hud.hide_forecast()
	hud.toast("")
	set_mode("menu")
	if not _en_la_boveda():
		if not _entra_la_ficha(sel):
			_acercar(sel)
		_mostrar_ficha(sel)
	_marcar_charlas(sel)
	sonido.tocar("menu")
	hud.show_menu(items, pick_menu, cabecera)
	_ubicar_menu()


# La cámara, en el medio de a y b (piezas, o lo que tenga x e y).
func _mirar_entre(a: Dictionary, b: Dictionary) -> void:
	await tablero.focus(roundi((a.x + b.x) / 2.0), roundi((a.y + b.y) / 2.0), true)


# El robot, en su menú: a cuánto está de quien salió despedido o, si no hay nadie, la espuma que lleva.
func _lo_que_puede_el_robot(c: Dictionary) -> Array:
	var f = Game.adrift(s)
	if f == null:
		return [["Lleva %s de espuma" % Hud._plural(int(s.robot.repuesto), "carga", "cargas") if int(s.robot.repuesto) > 0 else "Ya no lleva espuma", Hud.TINTA]]
	if c.recoger != null:
		return []
	var faltan: int = absi(f.x - sel.x) + absi(f.y - sel.y) - int(s.robot.alcance)
	return [["El cable no llega: hay que acercarse %s más" % Hud._plural(faltan, "casilla", "casillas"), Hud.AMBAR]]


# Lo que se puede hacer en el motín además de pelear. Lo que termina el capítulo, primero de todo.
func _items_del_motin(c: Dictionary, antes: Array) -> Array:
	if _en_la_boveda():
		return c.mirar.map(func(m): return {"id": "mirar_%s" % str(m.id), "label": "Acercarse a %s" % str(m.name) if m.get("fin", false) else "Mirar %s" % str(m.name), "corto": "Acercarse" if m.get("fin", false) else "Mirar"})
	var fin := []
	if c.timon:
		fin.append({"id": "timon", "label": "Tomar el timón", "corto": "Timón"})
	if c.boveda:
		fin.append({"id": "boveda", "label": "Abrir la bóveda", "corto": "Abrir"})
	if c.hablar:
		fin.append({"id": "hablar", "label": "Hablar con %s" % _nombres([s.contra])[0], "corto": "Hablar"})
	var out: Array = fin + antes
	if not c.quitar.is_empty():
		out.append({"id": "quitar", "label": "Tomar %s" % _lista(c.quitar.map(func(k): return str(k.name))), "corto": "Tomar"})
	if c.cargar != null:
		var quien: Dictionary = Game.unit_by_id(s, str(c.cargar.quien))
		out.append({"id": "cargar", "label": "Levantar a %s" % str(quien.name), "corto": "Levantar", "nota": "" if Game.friendly(quien, sel) else "del otro lado"})
	if c.soltar:
		var a_salvo: bool = Game.in_refuge(s, sel.x, sel.y)
		out.append({"id": "soltar", "label": "Dejar a %s" % _a_quien_lleva(sel), "corto": "Dejar", "nota": "a salvo" if a_salvo else "no está a salvo"})
	if not c.pasar.is_empty():
		out.append({"id": "pasar", "label": "Pasar a %s" % _a_quien_lleva(sel), "corto": "Pasar"})
	if not c.tomar.is_empty():
		out.append({"id": "tomar", "label": "Tomar a %s" % _a_quien_lleva(c.tomar[0]) if c.tomar.size() == 1 else "Tomar a quien lleva otro", "corto": "Tomar", "nota": "lo lleva %s" % str(c.tomar[0].name) if c.tomar.size() == 1 else ""})
	if not c.puerta.is_empty():
		var abre: bool = c.puerta.any(func(d): return not d.open)
		var cierra: bool = c.puerta.any(func(d): return d.open)
		out.append({"id": "puerta", "label": "Mover una compuerta" if abre and cierra else ("Abrir la compuerta" if abre else "Cerrar la compuerta"), "corto": "Compuerta" if abre and cierra else ("Abrir" if abre else "Cerrar")})
	if not c.rematar.is_empty():
		out.append({"id": "rematar", "label": "Terminar con %s" % str(c.rematar[0].name) if c.rematar.size() == 1 else "Terminar con alguien", "corto": "Terminar"})
	return out


func _a_quien_lleva(u: Dictionary) -> String:
	var k = Game.crate_of(s, u)
	return str(_nombres([str(k.get("quien", ""))])[0]) if k != null else ""


# Lo que carga o lleva encima la pieza elegida, y qué le falta para abrir la bóveda.
func _lo_que_trae_encima(c: Dictionary) -> Array:
	var out := []
	if sel.has("carga"):
		out.append(["Lleva a %s: no puede atacar y camina un paso menos" % _a_quien_lleva(sel), Hud.AMBAR])
	var llaves: Array = Game.keys_of(s, str(sel.id)).map(func(k): return str(k.name))
	if not llaves.is_empty():
		out.append(["Tiene %s" % _lista(llaves), Hud.AMBAR])
	if s.modo == "boveda" and s.mio == "planeta" and not c.boveda and Game.by_vault(s, sel.x, sel.y):
		out.append(["Para abrir, tiene que venir quien lleve la tarjeta", Hud.TINTA])
	return out


# Lo que dice el menú de quien se queda parado donde está: a cuántos congelados les llega su
# calor y cuáles despiertan por eso.
func _lo_que_calienta() -> Array:
	var out := []
	if Game.dizzy(s, sel):
		out.append(["Recién despierta: este turno solo camina", Hud.AMBAR])
	for q in s.cunas:
		if int(q.fase) == 1 and int(q.turno) >= int(s.turn) and absi(int(q.x) - int(sel.x)) + absi(int(q.y) - int(sel.y)) == 1:
			out.append(["La cuna se abre en el próximo turno", Hud.VERDE])
	var cerca: Dictionary = Game.warm_tiles(s, sel.x, sel.y)
	var llega := 0
	var despiertan := 0
	_ver_el_calor(int(sel.x), int(sel.y))
	for u in Game.statues(s):
		if cerca.has(Game.key(u.x, u.y)) and tablero.helada.calor.has(u.id):
			llega += 1
			despiertan += 1 if tablero.helada.calor[u.id].despierta else 0
	if despiertan > 0:
		out.append(["Si se queda aquí, despierta uno de los congelados" if despiertan == 1 else "Si se queda aquí, despiertan %d de los congelados" % despiertan, Hud.ROJO])
	elif llega > 0:
		out.append(["Su calor le llega a uno de los congelados" if llega == 1 else "Su calor les llega a %d de los congelados" % llega, Hud.AMBAR])
	return out


# Qué falta para que u converse con quienes tiene algo pendiente (Game.talk_partners).
func _por_que_no_habla(u: Dictionary, con: Array) -> String:
	var lejos: Array = con.map(func(h): return str(h.con.name))
	if u.has("carga"):
		return "Para conversar con %s, ambos tienen que estar en la mesa, y con las manos libres." % _lista(lejos, "o")
	return "Para conversar con %s, ambos tienen que estar en la mesa." % _lista(lejos, "o")


# Sobre cada persona con quien le queda algo por conversar a quien está elegido, esté donde
# esté, el tablero muestra un globo: encendido si puede ser ahora, apagado si no.
func _marcar_charlas(u) -> void:
	tablero.habla = {}
	if u == null or not _descanso() or u.team != "player" or u.acted:
		return
	for h in Game.talk_partners(s, u, u.x, u.y):
		tablero.habla[str(h.con.id)] = h.falta == "" and not u.has("carga")


# Tomar la caja que lleva alguien de al lado: dice qué es, o de quién, si es uno solo.
func _item_tomar(quienes: Array) -> Dictionary:
	var uno: bool = quienes.size() == 1
	var k = Game.crate_of(s, quienes[0])
	var que: String = "la caja" if _cosecha() or not uno or k == null else _nombre_de_caja(str(k.tipo)).to_lower()
	return {"id": "tomar", "label": "Tomar %s" % que if uno and not _cosecha() else "Tomar la caja", "corto": "Tomar", "nota": "de %s" % str(quienes[0].name) if uno else ""}


func pick_menu(id: String) -> void:
	if mode != "menu":
		return
	var u: Dictionary = sel
	var c: Dictionary = Game.commands_at(s, u)
	if id in ["burb", "cebo"] and c[id].is_empty():         # en gris: ya no le quedan
		sonido.tocar("cancelar")
		hud.toast("%s ya usó %s todas las veces que podía en este capítulo." % [u.name, "la burbuja" if id == "burb" else "el señuelo"], 5000.0)
		return
	if id == "bomba" and c.bomba.is_empty():
		sonido.tocar("cancelar")
		hud.toast("%s ya lanzó todas las cargas que tenía." % u.name, 5000.0)
		return
	if id == "charla" and c.charla.is_empty():              # en gris: dice qué falta y sigue en el menú
		sonido.tocar("cancelar")
		hud.toast(_por_que_no_habla(u, c.hablaria), 5000.0)
		return
	if id != "cancel":
		sonido.tocar("confirmar")
	if id.begins_with("mirar_"):
		for m in c.mirar:
			if str(m.id) == id.trim_prefix("mirar_"):
				act(func(): return Game.act_look(s, u, m))
				return
	match id:
		"cancel":
			undo_move()
			return
		"wait":
			if _cosecha() and u.has("carga") and Game.safe(s, u.x, u.y) and tablero.views.has(u.id):
				tablero.number(tablero.views[u.id], "a salvo", Color("a8f0bf"))
			act(func(): return Game.act_wait(s, u))
			return
		"lever":
			do_lever()
			return
		"escape":
			do_escape()
			return
		"supply":
			act(func(): return Game.act_supply(s, u))
			return
		"consola":
			abrir_consola(u, true)
			return
		"espuma":
			apuntar_espuma()
			return
		"bomba":
			apuntar_bomba()
			return
		"calefaccion":
			_encender_la_calefaccion(u)
			return
		"rumbo_izq", "rumbo_der":
			_poner_rumbo(1 if id == "rumbo_izq" else -1)
			return
		"aguantar":
			act(func(): return Game.act_hold(s, u))
			return
		"soltar_timon":
			act(func(): return Game.act_leave_helm(s, u))
			return
		"tomar_timon":
			act(func(): return Game.act_take_helm(s, u))
			return
		"compuerta":
			_mover_la_compuerta(u, c.compuerta)
			return
		"plantar":
			act(func(): return Game.act_plant(s, u))
			return
		"recoger":
			act(func(): return Game.act_haul(s, u))
			return
		"recargar":
			act(func(): return Game.act_refill(s, u))
			return
		"antena":
			act(func(): return Game.act_antenna(s, u))
			return
		"cargar":
			act(func(): return Game.act_carry(s, u, c.cargar))
			return
		"soltar":
			act(func(): return Game.act_drop(s, u))
			return
		"cosechar":
			act(func(): return Game.act_harvest(s, u, c.cosechar))
			return
		"timon":
			act(func(): return Game.act_helm(s, u))
			return
		"boveda":
			act(func(): return Game.act_vault(s, u))
			return
		"hablar":
			act(func(): return Game.act_talk_down(s, u))
			return
		"quitar":
			act(func(): return Game.act_take_keys(s, u))
			return
	var lista := []
	var opciones := -1                                      # cuántas cosas distintas hay para elegir (una compuerta puede tener dos casillas)
	if id == "open":
		for p in c.open:
			lista.append({"x": p[0], "y": p[1]})
	elif id == "seal":
		for b in c.seal:
			lista.append({"x": b.x, "y": b.y, "breach": b})
	elif id == "puerta":
		opciones = c.puerta.size()
		for d in c.puerta:
			for hoja in d.tiles:
				lista.append({"x": int(hoja[0]), "y": int(hoja[1]), "door": d})
	elif id == "quemar":                                    # vale tocar cualquier casilla del cantero
		opciones = c.quemar.size()
		for b in c.quemar:
			for y in range(b.y0, b.y1 + 1):
				for x in range(b.x0, b.x1 + 1):
					lista.append({"x": x, "y": y, "bed": b})
	elif id == "charla":
		for ch in c.charla:
			lista.append({"x": int(ch.con.x), "y": int(ch.con.y), "talk": str(ch.id)})
	elif id == "registrar":
		for term in c.registrar:
			lista.append({"x": int(term.x), "y": int(term.y), "term": term})
	elif id == "despertar":
		for q in c.despertar:
			lista.append({"x": int(q.x), "y": int(q.y), "cuna": q})
	elif id == "empujar":
		for v in c.empujar:
			lista.append({"x": int(v.u.x), "y": int(v.u.y), "unit": v.u, "va": v})
	elif id == "soldar":
		for k in c.soldar:
			lista.append({"x": Game.key_x(k), "y": Game.key_y(k)})
	elif id == "reparar":
		for h in c.reparar:
			var p: Array = Game.tile_of(s, h)
			lista.append({"x": p[0], "y": p[1]})
	else:
		opciones = c[id].size()
		for t in c[id]:
			if t.has("coraza"):                             # al perforador mayor, en cualquiera de las casillas de su boca
				for b in Game.mouth_tiles(s):
					lista.append({"x": int(b[0]), "y": int(b[1]), "unit": t})
			else:
				lista.append({"x": t.x, "y": t.y, "unit": t})
	if opciones < 0:
		opciones = lista.size()
	if opciones == 1 and not id in ["burb", "cebo", "soldar"]:            # el apoyo siempre deja ver hasta dónde llega
		run_target(id, lista[0])
		return
	kind = id
	targets = lista
	tablero.hl.targets = lista.map(func(t): return [t.x, t.y])
	tablero.hl.tinte = TINTES.get(id)
	hud.hide_menu()
	if _nave():
		hud.toast({"empujar": "¿A quién empujar?", "soldar": "¿Dónde soldar la agarradera?", "reparar": "¿Qué agarradera arreglar?", "attack": "¿A quién atacar?", "heal": "¿A quién curar?", "burb": "¿A quién cubrir con la burbuja?", "cebo": "¿A quién rociar con el señuelo?", "adre": "¿A quién aplicarle la adrenalina?", "open": "¿Qué puerta abrir?", "seal": "¿Qué abertura sellar?" if _popa() else ("¿Qué grieta sellar?" if _tunel() or _casco() else "¿Qué conducto soldar?"),
			"puerta": "¿Qué compuerta mover?", "pasar": "¿A quién pasárselo?" if _motin() else "¿A quién pasarle la caja?", "tomar": "¿A quién tomárselo?" if _motin() else "¿De quién tomar la caja?", "charla": "¿Con quién conversar?", "registrar": "¿Qué terminal registrar?", "quemar": "¿Qué cantero quemar?", "traer": "¿A quién traer?", "despertar": "¿Qué cuna?", "rematar": "¿Con quién terminar?"}[id])
	else:
		hud.toast({"attack": "Elegí a quién atacar.", "heal": "Elegí a quién curar.", "burb": "Elegí a quién cubrir con la burbuja.", "cebo": "Elegí a quién rociar con el señuelo.", "adre": "Elegí a quién aplicarle la adrenalina.", "open": "Elegí qué puerta abrir.", "seal": "¿Qué abertura sellar?"}[id])
	set_mode("target")


# Lo que se le hace a un compañero pinta su casilla entera, cada cosa de su color: se tiene
# que ver de un vistazo a quiénes les llega.
const TINTES := {"empujar": Color("ff8a1f"), "soldar": Color("ffd02e"), "reparar": Color("ffd02e"), "burb": Color("7d4dff"), "cebo": Color("ff7a1a"), "heal": Color("1fc873"), "adre": Color("1fc873"), "charla": Color("22a6f2"),
	"pasar": Color("22a6f2"), "tomar": Color("22a6f2"), "traer": Color("ff8a1f"), "rematar": Color("ff4b3a")}


func run_target(k: String, t: Dictionary) -> void:
	var u: Dictionary = sel
	if k == "attack":
		show_forecast(t.unit)
	elif k in ["heal", "adre", "burb", "cebo", "traer"]:    # se confirma siempre, aunque haya un solo compañero a mano
		show_cure(t.unit, k)
	elif k == "seal":
		act(func(): return Game.act_seal(s, u, t.breach))
	elif k == "puerta":
		act(func(): return Game.act_door(s, u, t.door))
	elif k == "pasar":
		act(func(): return Game.act_pass(s, u, t.unit))
	elif k == "tomar":
		act(func(): return Game.act_take(s, u, t.unit))
	elif k == "quemar":
		_quemar(u, t.bed)
	elif k == "charla":
		conversar(str(t.talk))
	elif k == "registrar":
		act(func(): return Game.act_search(s, u, t.term))
	elif k == "rematar":
		_rematar(u, t.unit)
	elif k == "despertar":
		_con_la_cuna(u, t.cuna)
	elif k == "empujar":
		act(func(): return Game.act_shove(s, u, t.unit))
	elif k in ["soldar", "reparar"]:
		act(func(): return Game.act_weld(s, u, t.x, t.y))
	else:
		act(func(): return Game.act_open(s, u, t.x, t.y))


# Matar a alguien de la tripulación que ya está en el piso: se pregunta siempre, y no vuelve más.
func _rematar(u: Dictionary, o: Dictionary) -> void:
	if not await hud.ask("%s está en el suelo y no se puede defender. Si %s termina con %s, muere, y no vuelve en lo que queda de la campaña." % [o.name, u.name, o.name], "Terminar", "No"):
		back_to_menu()
		return
	act(func(): return Game.act_finish(s, u, o))


# El fuego también lastima a la tripulación: si alcanza a alguien, antes se pregunta.
func _quemar(u: Dictionary, b: Dictionary) -> void:
	var dentro: Array = Game.in_bed(s, b, false)
	if not dentro.is_empty():
		var fuego := int(s.plaga.fuego)
		var dichos: Array = dentro.map(func(o): return "%s (%s)" % [o.name, "muere" if int(o.hp) <= fuego else "de %d a %d de vida" % [int(o.hp), int(o.hp) - fuego]])
		if not await hud.ask("El fuego también alcanza a quien esté sobre el cantero: %s. ¿Quemarlo igual?" % _lista(dichos), "Quemar", "Todavía no"):
			back_to_menu()
			return
	act(func(): return Game.act_burn(s, u, b))


# ---------- la sacudida ----------

func _nombre(id: String) -> String:
	var u = Game.unit_by_id(s, id)
	return str(u.name) if u != null else ""


# Quién sostuvo a quién cuando la nave se paró de punta. Si fueron varios, el que más importa: primero
# el capitán, sosteniendo o sostenido.
func _la_mano() -> Array:
	var m: Dictionary = s.get("manos", {})
	var mejor := ["", ""]
	for v in m:
		var h := str(m[v])
		if mejor[0] == "" or h == Game.CAPITAN or (str(v) == Game.CAPITAN and mejor[0] != Game.CAPITAN):
			mejor = [h, str(v)]
	return mejor


# La primera vez que pasa algo importante, la tripulación lo dice.
func _la_primera(que: String) -> void:
	if s.flags.get(que, false) or s.result != null:
		return
	s.flags[que] = true
	await scene(que)
	hud.sync(s)


func _pasa_en_la_sacudida(ev: Dictionary) -> void:
	var n = tablero.sacudida
	var v = tablero.views.get(str(ev.get("id", "")))
	match str(ev.t):
		"giro":
			hud.toast("")
			await n.anim_giro(ev)
			hud.sync(s)
			_recien_giro = true
		"encima":
			if v != null and int(ev.dmg) > 0:
				v.flash = tablero.now + 130
				v.hp = int(ev.hp)
				tablero.number(v, "-%d" % int(ev.dmg), Color("ffd9c9"))
				await tablero.pause(260)
		"racimo":
			await n.anim_racimo(ev)
			hud.sync(s)
			if ev.cae:
				var quedan: int = Game.clusters_left(s).size()
				await hud.banner("Se suelta el racimo: %s" % str(s.salas[int(ev.r)].name).to_lower(), "player", "No queda ninguno" if quedan == 0 else ("Queda uno" if quedan == 1 else "Quedan %d" % quedan))
				if quedan > 0:
					await _la_primera("racimo")
		"libre":
			hud.sync(s)
			await scene("libre")
		"compuerta":
			var h: Dictionary = s.manivelas.filter(func(m): return int(m.r) == int(ev.r))[0]
			var donde: Array = Game.tile_of(s, h)
			if str(ev.get("by", "")) != "":
				await tablero.focus(donde[0], donde[1])
			await n.anim_compuerta(ev)
			hud.sync(s)
			if ev.abre:
				await _la_primera("compuerta")
		"timon":
			sonido.tocar("palanca")
			if ev.toma:
				await tablero.anim_move(ev.id, [ev.from, [ev.x, ev.y]], 120)
			if v != null:
				tablero.number(v, "al control" if ev.toma else "deja el control", Color("ffe07a"))
			hud.sync(s)
			await tablero.pause(380)
		"rumbo":
			sonido.tocar("palanca", -3.0, 1.2)
			n.sincronizar()
			hud.sync(s)
		"aguanta":
			sonido.tocar("motores", -4.0)
			tablero.shake(500)
			if v != null:
				tablero.number(v, "la demora", Color("ffe07a"))
			hud.sync(s)
			await tablero.pause(620)
		"suelda":
			sonido.tocar("soldar")
			await tablero.pause(520)
			n.sincronizar()
			sonido.tocar("sellada", -4.0)
			if v != null:
				tablero.number(v, "agarradera", Color("ffe07a"))
			await tablero.pause(300)
		"planta":
			sonido.tocar("anclaje")
			if v != null:
				tablero.number(v, "escudo plantado", Color("ffe07a"))
			await tablero.pause(380)
		"roe":
			await tablero.focus(int(ev.x), int(ev.y))
			sonido.tocar("muerde" if not ev.rota else "bloqueo")
			n.sincronizar()
			if v != null:
				tablero.number(v, "rota" if ev.rota else "la muerde", Color("ffb08a"))
			await tablero.pause(420)
		"de_punta":
			hud.toast("")
			await hud.banner("La nave acelera", "floor", "")
			await n.anim_de_punta(ev)
			tablero.sync_views()
		"sin_piloto":
			hud.sync(s)
			await hud.banner("Nadie en el control de la gravedad", "enemy", "Sigue descargando sola, siempre hacia el mismo lado")


var _recien_giro := false                   # acaba de girar: lo que se diga de eso espera a que se cuente quién cayó

# Alguien que se fue al espacio, o que no aguantó la caída. Del enjambre no se espera a nadie.
func _se_cae(u: Dictionary, como: String) -> void:
	if u.team != "player":
		if como == "fall" and tablero.views.has(u.id):
			tablero.anim_die(u.id)
			await tablero.pause(140)
		return
	s["perdido"] = {"como": "espacio" if como == "space" else "caida", "quien": str(u.id)}
	if como == "fall":
		await tablero.focus(int(u.x), int(u.y))
	await _ultima_linea(u, false)
	if como == "fall":
		await tablero.anim_die(u.id)
	hud.sync(s)
	await _la_primera("perdido")
	await _duelo(str(u.id), "cae")


# Lo que se explica, de a una cosa, cuando hace falta saberlo. Lo que tiene pasos va en una tarjeta que se
# queda hasta que se toque algo: son los mismos del objetivo, que se van marcando solos.
func _consejo_de_la_sacudida() -> void:
	tablero.sacudida.al_dia()
	if int(s.final) > 0:
		hud.toast("Cuando la nave acelere, todo lo que no esté agarrado sale por atrás. Sirve una agarradera, una manivela o el timón, y quien esté agarrado puede sostener a una persona que tenga al lado.", 14000.0)
		return
	var p: Dictionary = Game.roll_plan(s)
	var sala: String = Hud.la_sala(s, p.sala)
	var en: int = Game.roll_in(s)
	if p.racimo != null and not s.flags.get("aviso_racimo", false):
		s.flags["aviso_racimo"] = true
		hud.carta("Cómo se suelta un racimo", [
			"Abrir la compuerta %s desde una de sus dos manivelas. Queda abierta hasta la próxima descarga, y después se cierra sola." % Hud.la_sala(s, p.sala, true),
			"Llevar enemigos al pasillo de las flechas. %s, todo cae hacia %s: lo que esté sobre las flechas sale por la compuerta y le pega al racimo." % ["Al terminar este turno" if en <= 1 else "Dentro de %d turnos" % en, sala],
			"Terminar ese turno con todos los demás en una agarradera. Quien esté suelto también cae."])
	elif en == 1 and not s.flags.get("aviso_giro", false):
		s.flags["aviso_giro"] = true
		hud.carta("Al terminar este turno, todo cae hacia %s" % sala, [
			"El número sobre cada pieza es la vida que pierde al caer. El arco verde quiere decir que está agarrada y no se cae.",
			"«Sale» quiere decir que se va por la compuerta abierta, y el número es el peso que le cae al racimo: un roedor 1, un cortador 2, un bulto 3, un perforador 4. Los mosquitos vuelan y no caen.",
			"Una persona pesa 2 y también le pega al racimo, pero no vuelve.",
			"El peso se acumula. Si ahora no alcanza, lo que falte puede caer en otra descarga."], 0.0, false)
	elif p.racimo == null and int(p.otra) >= 0 and Game.pilot(s) != null:
		hud.toast("El racimo %s ya está suelto. Desde el control se puede elegir que todo caiga hacia %s, donde todavía queda uno." % [Hud.la_sala(s, p.sala, true), Hud.la_sala(s, p.otra)], 14000.0)
	elif int(s.giros) > 0 and p.racimo != null and not s.flags.get("aviso_otra", false):
		s.flags["aviso_otra"] = true
		var cambia := " Quien está en el control puede cambiarlo por %s." % Hud.la_sala(s, p.otra) if int(p.otra) >= 0 and Game.pilot(s) != null else ""
		hud.toast("Con cada descarga cambia la sala, y los pasos son los mismos. Ahora todo va a caer hacia %s.%s" % [sala, cambia], 14000.0)
	elif not s.flags.get("aviso_botas", false):
		_consejo_de_las_botas()


# Cómo se pasa de una cara a otra. Después de la tarjeta de los pasos: cuando ya se movió la primera pieza.
func _consejo_de_las_botas() -> void:
	s.flags["aviso_botas"] = true
	hud.toast("No hay gravedad, y las botas sostienen en cualquier cara. Para pasar del piso a una pared se llega hasta el borde y se sigue caminando. Los botones de girar la cámara ponen esa pared como piso.", 14000.0)


# Qué le llegó al racimo con la descarga que acaba de pasar, y si no le llegó nada, por qué. antes: cómo
# venía (ver Game.roll_plan), de antes de que cayera.
func _como_fue_la_descarga(antes: Dictionary) -> void:
	if antes.racimo == null or int(s.final) > 0 or s.result != null: return
	var c: Dictionary = Game.cluster(s, antes.sala)
	var de: String = Hud.la_sala(s, antes.sala, true)
	if not c.vivo: return                                   # ya se vio cómo se soltaba
	if int(c.lleva) > int(antes.lleva):
		var falta: int = int(c.pide) - int(c.lleva)
		hud.toast("Al racimo %s le cayeron %d de peso. %s %d para soltarlo, y lo que ya recibió no se pierde." % [de, int(c.lleva) - int(antes.lleva), "Falta" if falta == 1 else "Faltan", falta], 8000.0)
	elif not antes.abierta:
		hud.toast("La compuerta %s estaba cerrada: nada le pegó al racimo." % de, 8000.0)
	else:
		hud.toast("La compuerta %s estaba abierta, pero no había nada de peso sobre las flechas." % de, 8000.0)


# Lo que se puede hacer en la sacudida, además de pelear.
func _items_de_la_sacudida(c: Dictionary, antes: Array) -> Array:
	var out := []
	if c.piloto:
		if Game.roll_in(s) > 0:
			for par in [["rumbo_izq", 1], ["rumbo_der", -1]]:
				var hacia: Array = [["Abajo", "hacia abajo"], ["Derecha", "a la derecha"], ["Arriba", "hacia arriba"], ["Izquierda", "a la izquierda"]][posmod((3 if par[1] > 0 else 1) - int(tablero.sacudida.vista), 4)]      # según cómo se esté mirando la nave
				out.append({"id": par[0], "label": "Que todo caiga %s" % hacia[1], "corto": hacia[0],
					"nota": "elegido" if int(s.lado) == int(par[1]) else "abajo: %s" % str(s.salas[Game.next_down(s, par[1])].name).to_lower()})
		if not sel.acted:
			if Game.can_hold(s, sel):
				out.append({"id": "aguantar", "label": "Demorar la descarga un turno", "corto": "Demorar", "nota": "queda 1" if int(s.timon.quedan) == 1 else "quedan %d" % int(s.timon.quedan)})
			out.append({"id": "soltar_timon", "label": "Dejar el control", "corto": "Soltar"})
		return out
	out = antes
	if c.timon:
		out.push_front({"id": "tomar_timon", "label": "Tomar el control de la gravedad", "corto": "Control"})
	if c.compuerta != null:
		var cae := "la próxima no cae aquí" if Game.next_down(s, int(s.lado)) != int(c.compuerta.r) else ("cae aquí este turno" if Game.roll_in(s) == 1 else "cae aquí en %d turnos" % Game.roll_in(s))      # la descarga la cierra, caiga donde caiga
		out.append({"id": "compuerta", "label": "Abrir la compuerta" if c.compuerta.abre else "Cerrar la compuerta", "corto": "Abrir" if c.compuerta.abre else "Cerrar", "nota": cae if c.compuerta.abre and Game.roll_in(s) > 0 else ""})
	if not c.empujar.is_empty():
		out.append({"id": "empujar", "label": "Empujar"})
	if not c.reparar.is_empty():
		out.append({"id": "reparar", "label": "Arreglar la agarradera", "corto": "Arreglar"})
	if not c.soldar.is_empty():
		out.append({"id": "soldar", "label": "Soldar una agarradera", "corto": "Soldar", "nota": "queda 1" if int(s.soldaduras) == 1 else "quedan %d" % int(s.soldaduras)})
	if c.plantar:
		out.append({"id": "plantar", "label": "Plantar el escudo", "corto": "Plantar", "nota": "no se cae"})
	return out


# Lo que dice el menú de quien se queda donde está: qué le pasa con la próxima descarga.
func _lo_que_le_espera(c: Dictionary) -> Array:
	var out := []
	if c.piloto:
		out.append(["Con el arnés puesto: no camina, no ataca y no contraataca", Hud.AMBAR])
		return out
	var firme: bool = Game.holds(s, sel)
	if Game.stand_in(s) > 0:
		var p: Dictionary = Game.final_grip(s)
		if firme:
			out.append(["Firme para cuando la nave acelere", Hud.VERDE])
		elif p.por.has(str(sel.id)):
			out.append(["%s sostiene a %s cuando la nave acelere" % [_nombre(str(p.por[str(sel.id)])), str(sel.name)], Hud.VERDE])
		else:
			out.append(["Aquí no hay de dónde agarrarse cuando la nave acelere", Hud.ROJO if Game.stand_in(s) == 1 else Hud.AMBAR])
	elif firme:
		out.append(["Firme: la descarga no lo mueve", Hud.VERDE])
	elif Game.roll_in(s) == 1:
		for q in Game.roll_preview(s).caen:
			if str(q.id) != str(sel.id): continue
			if q.sale:
				out.append(["Con la descarga sale al espacio por la compuerta abierta", Hud.ROJO])
			elif int(q.dmg) <= 0:
				out.append(["Con la descarga cae una casilla, y no se lastima" if int(q.lejos) > 0 else "La descarga no lo lastima: ya está contra esa pared", Hud.VERDE])
			else:
				out.append(["Con la descarga cae y pierde %d de vida%s" % [int(q.dmg), ": no sobrevive" if int(q.hp) <= 0 else ""], Hud.ROJO if int(q.hp) <= 0 else Hud.AMBAR])
	return out


# El rumbo se elige sin gastar nada, y se puede cambiar hasta que termine el turno. Quien está en el
# control ya no tiene más que hacer: queda como quien ya jugó.
func _poner_rumbo(lado: int) -> void:
	var u: Dictionary = sel
	_mirar_rumbo(0)
	hud.hide_menu()
	if u.acted:
		set_mode("busy")
		await play(Game.act_steer(s, lado))
		clear_selection()
		refresh()
		checkpoint()
		set_mode("idle")
		return
	act(func(): return Game.act_steer(s, lado) + Game.act_wait(s, u))


# Qué rumbo se ve en el plano y en el pasillo: el que se está por elegir, o con 0 el que está puesto.
func _mirar_rumbo(lado: int) -> void:
	if tablero.sacudida.rumbo == lado:
		return
	tablero.sacudida.rumbo = lado
	hud.rumbo = lado


func _mover_la_compuerta(u: Dictionary, q: Dictionary) -> void:
	act(func(): return Game.act_hatch(s, u, int(q.r)) if q.abre else Game.act_shut(s, u, int(q.r)))


# Tocar una manivela o el control de la gravedad: va quien está en la mano, y lo usa.
func _atajo_de_la_sacudida(x: int, y: int) -> bool:
	var me: Dictionary = sel
	var t: Array = Game.tile_of(s, s.timon)
	if int(t[0]) == x and int(t[1]) == y:
		var spot = best_spot(func(p: Dictionary) -> bool: return Game.can_take_helm(s, me, p.x, p.y))
		if spot == null:
			return false
		await move_sel(spot.x, spot.y)
		act(func(): return Game.act_take_helm(s, me))
		return true
	var m = Game.crank_at(s, x, y)
	if m == null:
		return false
	var spot = best_spot(func(p: Dictionary) -> bool: return Game.cranks_near(s, p.x, p.y).any(func(o): return is_same(o, m)))
	if spot == null:
		return false
	await move_sel(spot.x, spot.y)
	var q = Game.commands_at(s, me).compuerta
	if q != null and int(q.r) == int(m.r):
		_mover_la_compuerta(me, q)
	else:
		open_menu()
	return true


# La sala que se está señalando: su compuerta, su racimo y dónde va a quedar.
func _como_esta_la_sala(x: int, y: int) -> Array:
	var r = Game.room_at(s, x, y)
	if r == null:
		return []
	var i: int = s.salas.find(r)
	var dicho := [str(r.name)]
	if i < 4:
		dicho.append("compuerta abierta" if Game.hatch_open(s, i) else "compuerta cerrada")
		var q = Game.cluster(s, i)
		if q != null:
			dicho.append("racimo: %d de %d" % [int(q.lleva), int(q.pide)] if q.vivo else "sin racimo")
	var out := [[" · ".join(dicho), Hud.AMBAR]]
	if Game.roll_in(s) > 0 and Game.next_down(s, int(s.lado)) == i:
		out.append(["Hacia aquí cae todo en la próxima descarga", Hud.TINTA])
	return out


# A quiénes se perdería si el turno terminara ahora.
func _quienes_se_pierden() -> String:
	var van := {"espacio": [], "caida": [], "final": []}
	for q in Game.lost_if_ends(s):
		van[q.por].append(str(q.u.name))
	var dicho := []
	if not van.final.is_empty():
		dicho.append("Al terminar este turno la nave acelera, y nadie sostiene a %s: %s por atrás." % [_lista(van.final), "sale" if van.final.size() == 1 else "salen"])
	if not van.espacio.is_empty():
		dicho.append("La gravedad se descarga al terminar este turno, y %s %s por la compuerta abierta." % [_lista(van.espacio), "sale al espacio" if van.espacio.size() == 1 else "salen al espacio"])
	if not van.caida.is_empty():
		dicho.append("La gravedad se descarga al terminar este turno, y %s no %s a la caída." % [_lista(van.caida), "sobrevive" if van.caida.size() == 1 else "sobreviven"])
	return " ".join(dicho)


# Tocar el plano: la cámara va a esa sala. Si ya la estaba mirando, se aleja hasta ver la nave entera.
func _ir_a_la_sala(r: int) -> void:
	if not _sacudida() or not mode in ["idle", "move", "previa"] or hud.modal_open() or hud.talking():
		return
	sonido.tocar("cursor")
	tablero.sacudida.ir_a(r)
	_zoom_elegido = true
	_zoom_antes = null


# No se puede volver atrás: antes se pregunta.
# Encender una cuna, o sacar a quien duerme. Si con ese calor despierta alguno, antes se pregunta.
func _con_la_cuna(u: Dictionary, c: Dictionary) -> void:
	_ver_la_cuna(u, c)
	var n: int = tablero.helada.calor.values().filter(func(h): return h.despierta).size()
	if n > 0 and not await hud.ask("El calor %s despierta a %s. ¿%s igual?" % ["de la cuna" if int(c.fase) == 0 else "de quien sale", "un congelado" if n == 1 else "%d congelados" % n, "Encenderla" if int(c.fase) == 0 else "Abrirla"], "Encender" if int(c.fase) == 0 else "Abrir", "Todavía no"):
		back_to_menu()
		return
	act(func(): return Game.act_wake(s, u, c))


# En cuánto quedaría el hielo de cada uno, con esa cuna.
func _ver_la_cuna(u: Dictionary, c: Dictionary) -> void:
	tablero.helada.clave = ["cuna", c.id, u.id, s.turn]
	tablero.helada.calor = Game.wake_heat(s, u, c)


# La ficha del menú que queda resaltada: con una cuna, se ve lo que calienta; con las demás, lo que
# calienta quien está en la mano.
func _al_apuntar(id: String) -> void:
	if _sacudida() and mode == "menu" and sel != null:      # el plano y el pasillo ya muestran ese rumbo
		_mirar_rumbo({"rumbo_izq": 1, "rumbo_der": -1}.get(id, 0))
		return
	if mode != "menu" or not _helada() or sel == null:
		return
	var cunas: Array = Game.commands_at(s, sel).get("despertar", []) if id == "despertar" else []
	if not cunas.is_empty():
		_ver_la_cuna(sel, cunas[0])
	else:
		_ver_el_calor(int(sel.x), int(sel.y))


func _encender_la_calefaccion(u: Dictionary) -> void:
	var quedan: int = Game.depot_statues(s).size()
	if not await hud.ask("Se derrite todo el hielo del depósito y %s. Este turno no atacan: el que viene, sí. ¿Encender la calefacción?" % ("despierta el que queda" if quedan == 1 else "despiertan los %d a la vez" % quedan), "Encender", "Todavía no"):
		back_to_menu()
		return
	act(func(): return Game.act_heater(s, u))


var _cura := ""                             # qué espera confirmación en el panel: "" un ataque, "heal" una cura, "adre" una dosis, "burb", "cebo" y "traer" lo que dicen

# Antes de curar (o de gastar una dosis): a quién, cuánto y cómo queda. Igual que el
# pronóstico de un combate, y se confirma igual.
func show_cure(t: Dictionary, k: String) -> void:
	var u: Dictionary = sel
	target = t
	_cura = k
	hud.hide_menu()
	hud.toast("")
	tablero.hl.targets = [[t.x, t.y]]
	tablero.hl.tinte = TINTES.get(k)
	set_mode("forecast")
	sonido.tocar("menu")
	if k == "burb":
		var capas := 2 if Game._sabe(u, "dobleCapa") else 1
		var que := "La cápsula de %s" % t.wakes.name if t.has("cosa") else str(t.name)
		hud.show_apoyo(u, t, "burb", "%s: %s. Dura hasta el próximo turno" % [que,
			"los dos próximos ataques no le hacen nada" if capas == 2 else "el próximo ataque no le hace nada"], _confirmar, back_to_menu)
		return
	if k == "cebo" and _tunel():
		hud.show_apoyo(u, t, "cebo", _aviso_del_senuelo(t), _confirmar, back_to_menu)
		return
	if k == "cebo":
		hud.show_apoyo(u, t, "cebo", "Hasta el próximo turno, todo bicho con %s a su alcance ataca a %s y a nadie más%s%s" % [t.name, t.name, ". A la tripulación no la atrae" if _motin() else "", ". Se rocía a sí misma" if is_same(t, u) else ""], _confirmar, back_to_menu)
		return
	if k == "traer":
		var va: Dictionary = Game.pull_plan(s, u, t, u.x, u.y)
		_ver_el_tiro(u, t)
		_ver_el_calor(int(u.x), int(u.y), null, [], {t.id: [int(va.x), int(va.y)]})      # el calor va con quien se mueve
		hud.show_apoyo(u, t, "traer", _dicho_del_gancho(u, t, va), _confirmar, back_to_menu, Hud._plural(absi(va.x - t.x) + absi(va.y - t.y), "casilla", "casillas"))
		return
	var n: int = Game.adrenaline_of(t) if k == "adre" else mini(Game.heal_of(u), int(t.maxhp) - int(t.hp))
	var nota := ""
	if k == "adre":
		var quedan: int = int(u.get("adre", 0)) - 1
		nota = "Es la última dosis de %s en este mapa" % u.name if quedan <= 0 else "A %s le quedan %d después de esta" % [u.name, quedan]
		if t.has("cosa"):
			nota = "Sostiene la cápsula donde duerme %s. %s" % [t.wakes.name, nota]
	elif t.has("cosa"):
		nota = "Repara la cápsula donde duerme %s" % t.wakes.name
	hud.show_cure(u, t, n, "adre" if k == "adre" else "heal", nota, _confirmar, back_to_menu)


# Lo que va a hacer el gancho con un compañero, en palabras. va: Game.pull_plan.
func _dicho_del_gancho(u: Dictionary, t: Dictionary, va: Dictionary) -> String:
	var n: int = absi(va.x - t.x) + absi(va.y - t.y)
	var hueco := false
	for i in range(1, n):
		if Game.HUECO.has(Game.tile_at(s, t.x + signi(va.x - t.x) * i, t.y + signi(va.y - t.y) * i)):
			hueco = true
	var lejos: int = absi(va.x - u.x) + absi(va.y - u.y)
	return "El gancho trae a %s %s%s: queda %s, sin daño. %s" % [t.name, Hud._plural(n, "casilla", "casillas"), ", por encima del hueco" if hueco else "",
		"al lado de %s" % u.name if lejos == 1 else "a %d casillas de %s" % [lejos, u.name],
		"Este turno ya actuó" if t.acted else "Conserva su turno"]


# El recorrido de quien se trae con el gancho, sobre el tablero (ver hl.tiro, en tablero.gd).
func _ver_el_tiro(u: Dictionary, t) -> void:
	var va = null if t == null else Game.pull_plan(s, u, t, u.x, u.y)
	tablero.hl.tiro = null if va == null else {"id": t.id, "de": [int(t.x), int(t.y)], "a": [int(va.x), int(va.y)], "hoyo": va.hoyo, "alza": Game.friendly(u, t)}


# Lo que el panel tiene a la espera: el ataque, la cura o la dosis.
func _confirmar() -> void:
	if mode != "forecast":
		return
	if _cura == "":
		_atacar()
		return
	sonido.tocar("confirmar")
	var a: Dictionary = sel
	var d: Dictionary = target
	var k := _cura
	_cura = ""
	if k == "adre":
		act(func(): return Game.act_adrenaline(s, a, d))
	elif k == "burb":
		act(func(): return Game.act_bubble(s, a, d))
	elif k == "cebo":
		act(func(): return Game.act_lure(s, a, d))
	elif k == "traer":
		act(func(): return Game.act_fetch(s, a, d))
	else:
		act(func(): return Game.act_heal(s, a, d))


func show_forecast(t: Dictionary) -> void:
	var u: Dictionary = sel
	target = t
	_cura = ""
	hud.hide_menu()
	hud.toast("")
	tablero.hl.targets = [Game.aim_at(s, u, t, u.x, u.y)]
	var f: Dictionary = Game.forecast(s, u, t)
	var notas := []
	var wb: int = Game.wall_bonus(s, t, u.y)
	if wb > 0:
		notas.append("Muro de escudos: +%d de defensa" % wb)
	if f.out != null and f.out.tri > 0:
		notas.append("Ventaja de arma")
	if f.out != null and f.out.tri < 0:
		notas.append("Desventaja de arma")
	var sombra: int = Game.gloom_at(s, u.x, u.y) if s.has("gloom") and u.team == "player" else 0
	if sombra > 0:
		notas.append("Lejos de la luz: −%d de acierto" % sombra)
	if f.out != null and f.out.get("burbuja", false):
		notas.append("Una burbuja lo cubre: este ataque no le hace nada")
	if f.back != null and f.back.get("burbuja", false):
		notas.append("La burbuja de %s para la respuesta" % u.name)
	if f.back == null:
		notas.append("Está congelado: no responde, y roto así enseña poco" if Game.frozen(t) else ("Está trabado: no responde" if t.has("coraza") and s.has("apertura") else "Está aturdido: no responde" if _nave() else "Está en el suelo: no responde") if t.stun > 0 else "No puede responder")
	elif f.get("first", false):
		notas.append("%s se anticipa: golpea primero" % short(t))
	if f.out != null and f.out.times == 2 and f.back != null and u.get("skills", []).has("arremetida"):
		notas.append("Arremetida: da los dos golpes antes de la respuesta")
	for otro in f.get("also", []):                          # la lanza que atraviesa
		var o: Dictionary = otro.u
		if Game.friendly(o, u):
			notas.append("¡Cuidado! La lanza también golpea a %s: −%d" % [o.name, otro.st.dmg])
		else:
			notas.append("Atraviesa: también golpea a %s, −%d" % [short(o), otro.st.dmg])
	if _casco():
		notas.append_array(_notas_del_empujon(u, t, f))
	notas.append_array(_notas_del_frio(u, t, f))
	set_mode("forecast")
	sonido.tocar("menu")
	hud.show_forecast(u, t, f, " · ".join(notas), _confirmar, back_to_menu)


# El gancho mueve a quien golpea, y un arma caliente les quita hielo a los congelados que tenga cerca.
func _notas_del_frio(u: Dictionary, t: Dictionary, f: Dictionary) -> Array:
	var notas := []
	var mata: bool = f.out != null and int(f.out.dmg) * int(f.out.times) >= int(t.hp) and int(f.out.hit) >= 100
	if f.out != null and not mata and Game.class_of(u).has("gancho"):
		var va = Game.pull_plan(s, u, t, u.x, u.y)
		_ver_el_tiro(u, t)
		if va != null and va.hoyo:
			var aguanta: bool = int(f.out.dmg) * int(f.out.times) < int(t.hp)
			notas.append("Si aguanta el golpe, el gancho lo tira por el hueco" if not aguanta else ("El gancho lo tira por el hueco, y de ahí no vuelve" if int(f.out.hit) >= 100 else "Si acierta, el gancho lo tira por el hueco, y de ahí no vuelve"))
		elif va != null:
			notas.append("El gancho lo trae %s" % Hud._plural(absi(va.x - t.x) + absi(va.y - t.y), "casilla", "casillas"))
	if _helada():
		var salvo: Array = [t.id] if mata else []
		if Game.weapon_of(u).get("calor", false):
			_ver_el_calor(int(u.x), int(u.y), [int(t.x), int(t.y)], salvo)
			var n: int = Game.hot_hit(s, t.x, t.y).keys().filter(func(id): return not salvo.has(id)).size()
			if n > 0:
				notas.append("Arma caliente: les quita hielo a %d congelados" % n if n > 1 else "Arma caliente: le quita hielo a un congelado")
		else:
			_ver_el_calor(int(u.x), int(u.y), null, salvo)
	return notas


# Adónde va a parar cada uno si el golpe entra: afuera es la mitad de la pelea.
func _notas_del_empujon(u: Dictionary, t: Dictionary, f: Dictionary) -> Array:
	var notas := []
	if f.out != null and not f.out.get("burbuja", false):
		var va: Dictionary = Game.push_plan(s, u, t, u.x, u.y, t.x, t.y)
		if va.que == "fuera":
			notas.append("El golpe lo saca de la nave" + _nota_del_tiron(u, t, va))
		elif va.que == "queda" and str(va.por) in ["zanja", "peso"]:
			notas.append("En la zanja no se mueve" if va.por == "zanja" else "Pesa demasiado: no se mueve")
	if f.back != null and not f.back.get("burbuja", false):
		var viene: Dictionary = Game.push_plan(s, t, u, t.x, t.y, u.x, u.y)
		if viene.que == "fuera":
			if viene.flota and Game.holder_of(s, u) == null:
				var n: int = Game.robot_reaches(s, int(viene.x), int(viene.y))
				notas.append("Su respuesta saca a %s de la nave, y el robot %s" % [u.name, "no llega a traerlo" if n > int(s.robot.turnos) else "llega a traerlo"])
			else:
				notas.append("Su respuesta saca a %s de la nave%s" % [u.name, _nota_del_tiron(t, u, viene) if viene.flota else ", y nadie lo sostiene"])
	return notas


# Lo que le hace el cable a quien sostiene a d, si un golpe de a lo saca de la nave (va: push_plan).
func _nota_del_tiron(a: Dictionary, d: Dictionary, va: Dictionary) -> String:
	var o = Game.holder_of(s, d) if va.flota else null
	if o == null:
		return ""
	var tira := Game.tug_plan(s, a, o, int(va.x), int(va.y))
	var n: int = absi(int(tira.x) - int(o.x)) + absi(int(tira.y) - int(o.y))
	if n == 0:
		return ". Lo sostiene %s%s" % [o.name, ", firme en la zanja" if tira.por == "zanja" else ""]
	return ", y el cable arrastra a %s %s%s" % [o.name, Hud._plural(n, "casilla", "casillas"), " hasta el borde" if tira.por == "borde" else ""]


func _atacar() -> void:
	if mode != "forecast":
		return
	if _cura != "":
		_confirmar()
		return
	sonido.tocar("confirmar")
	var a: Dictionary = sel
	var d: Dictionary = target
	act(func(): return Game.act_attack(s, a, d))


func back_to_menu() -> void:
	tablero.hl.targets = null
	tablero.hl.tiro = null
	open_menu()


func act(fn: Callable) -> void:
	var u: Dictionary = sel
	set_mode("busy")
	hud.hide_menu()
	hud.hide_forecast()
	hud.show_unit(s, null)
	hud.toast("")
	tablero.hl.targets = null
	tablero.hl.path = null
	tablero.hl.tiro = null
	tablero.hl.onda = null
	var ev: Array = fn.call()
	if not ev.any(func(e): return e.t == "strike"):
		_alejar()                                           # con un combate, el zoom lo lleva la pelea
	await play(ev)
	await after_action(u, ev)


var vacia := false                          # recién echó la última carga que llevaba (ver "foam")

func after_action(_u: Dictionary, ev: Array) -> void:
	clear_selection()
	if s.result == null and ev.any(func(e): return e.t == "open") and not s.flags.get("sawDoor", false):
		s.flags.sawDoor = true
		await scene("firstDoor")
	if s.result == null and ev.any(func(e): return e.t == "escape" and e.id == "cayo"):
		await scene("cayoOut")
	refresh()
	if s.result != null:
		await finish()
		return
	if _en_la_boveda():                                 # sigue en la mano, para seguir caminando
		Game.free_again(s)
		checkpoint()
		set_mode("idle")
		if Game.on_map(_u):
			select(_u)
		return
	if _casco():
		if vacia:                                       # se le terminó la espuma de la mochila: la otra la lleva el robot
			vacia = false
			await _la_primera("vacia")
		await _hablan_en_el_casco()
		refresh()
	if _descanso():                                     # alguien acaba de sentarse a la consola
		await _mirar_tarjeta()
	await _mirar_alrededor()
	checkpoint()
	if Game.pending_units(s, "player").is_empty():      # ya movieron todas: el turno termina solo
		if _falta_manejar():                            # salvo que falte manejar el carro
			set_mode("idle")
			abrir_manejo()
			return
		if _quedan_ordenes():                           # salvo que la consola todavía pueda dar una orden
			set_mode("idle")
			hud.toast("A la consola le quedan órdenes: se toca la consola para darlas. El turno se termina desde el menú.", 9000.0)
			return
		await tablero.pause(350)
		await cycle()
		return
	set_mode("idle")
	if _sacudida() and s.turn == 1 and not s.flags.get("aviso_botas", false): _consejo_de_las_botas()
	# golpe y fuga, cura y sigue, remate: la unidad sigue en la mano, para terminar su turno
	var sigue: Array = ev.filter(func(e): return e.t == "again" and e.id == _u.id)
	if not sigue.is_empty() and Game.on_map(_u) and not _u.acted:
		if tablero.views.has(_u.id):                    # sin cartel arriba: lo dice un rótulo sobre la pieza
			tablero.number(tablero.views[_u.id], "remata" if sigue[-1].how == "remate" else "sigue", Color("ffe07a"))
		select(_u)
		if sigue[-1].how == "remate":                   # no se mueve: derecho a elegir a quién
			await move_sel(_u.x, _u.y)
			open_menu()


# Lo que se dice por la radio abierta: una charla por cada grieta que se cierra, una sola vez.
func _hablan_en_el_casco() -> void:
	var cerradas: int = s.breaches.size() - Game.open_breaches(s).size()
	for n in range(int(s.get("charlas_dichas", 0)) + 1, cerradas + 1):
		s["charlas_dichas"] = n
		hud.toast("")
		await scene("charla%d" % n)


func do_lever() -> void:
	var u: Dictionary = sel
	set_mode("busy")
	hud.hide_menu()
	hud.show_unit(s, null)
	_alejar()
	await scene("lever")
	tablero.hold_flood()
	var ev: Array = Game.act_lever(s, u)
	await play(ev)
	await scene("afterFlood")
	await after_action(u, ev)


func do_escape() -> void:
	var u: Dictionary = sel
	var lena: bool = u.id == "lena"
	set_mode("busy")
	hud.hide_menu()
	if _descanso():                                         # quien lleva la tarjeta sale del pasillo de servicio
		var faltan: int = s.terminals.filter(func(t): return not t.done).size()
		var aviso := ""                                     # con todo leído no hay nada que avisar
		if s.pruebas.is_empty():
			aviso = "%s vuelve al comedor sin leer ningún registro%s. ¿Retirarse?" % [u.name, ", y eso le suma confianza en el capitán" if Game.captain_alive(s) else ""]
		elif faltan > 0:
			aviso = "%s vuelve al comedor. %s. ¿Retirarse?" % [u.name, "Queda un registro sin leer" if faltan == 1 else "Quedan %s registros sin leer" % _en_letras(faltan)]
		if aviso != "" and not await hud.ask(aviso, "Retirarse", "Todavía no"):
			open_menu()
			return
		hud.show_unit(s, null)
		_alejar()
		await scene("retirada")
		var salida: Array = Game.act_escape(s, u)
		await play(salida)
		await after_action(u, salida)
		return
	if _casco():
		var quedan: int = _afuera().size()
		var abiertas: int = Game.open_breaches(s).size()
		var aviso := ""
		if abiertas > 0 and quedan == 1:
			aviso = "%s es lo último que queda afuera. Si entra, %s sin cerrar, el casco de la bodega se da por perdido y el capitán pierde prestigio. ¿Entrar?" % [u.name, "queda una grieta" if abiertas == 1 else "quedan %s grietas" % _en_letras(abiertas)]
		elif abiertas > 0 and Game.class_of(u).get("seals", false):
			aviso = "%s es quien suelda, y %s. ¿Entrar?" % [u.name, "falta una grieta" if abiertas == 1 else "faltan %s grietas" % _en_letras(abiertas)]
		if aviso != "" and not await hud.ask(aviso, "Entrar", "Todavía no"):
			open_menu()
			return
		hud.show_unit(s, null)
		_alejar()
		var entra: Array = Game.act_escape(s, u)
		await play(entra)
		await after_action(u, entra)
		return
	if Game.opening(s) == "cuenta":                         # la antesala se está por abrir: el capitán, con gente adentro, decide
		if Game.can_stop_opening(s, u):
			hud.show_unit(s, null)
			await scene("tarjeta")
			if str(s.get("decisiones", {}).get("apertura", "")) == "detener":
				_alejar()
				var frena: Array = Game.act_stop_opening(s, u)
				await play(frena)
				await after_action(u, frena)
				return
		hud.show_unit(s, null)
		_alejar()
		var sale: Array = Game.act_escape(s, u)
		await play(sale)
		await after_action(u, sale)
		return
	if _nave():
		var adentro: int = s.units.filter(func(o): return o.team == "player" and Game.on_map(o)).size()
		var aviso := ""
		if adentro == 1:                                    # (de la sala de relevo no hay retirada: no tiene salida)
			aviso = "%s es lo último que queda de la tripulación en la sala. Si se retira, la sala trasera se da por perdida y el capitán pierde prestigio. ¿Retirarse?" % u.name
		elif _popa() and Game.class_of(u).get("seals", false) and not Game.open_breaches(s).is_empty():
			aviso = "Solo %s puede sellar las aberturas. Si se retira, quedan abiertas y el resto tendrá que retirarse también. ¿Retirarse?" % u.name
		if aviso != "" and not await hud.ask(aviso, "Retirarse", "Todavía no"):
			open_menu()
			return
		hud.show_unit(s, null)
		_alejar()
		var eventos: Array = Game.act_escape(s, u)
		await play(eventos)
		await after_action(u, eventos)
		return
	if lena and not s.leverPulled:
		var ok: bool = await hud.ask("Si Lena cruza ahora, el acueducto queda cerrado y los de abajo se arreglan solos. ¿Cruzar?", "Cruzar", "Todavía no")
		if not ok:
			open_menu()
			return
	hud.show_unit(s, null)
	_alejar()
	if lena and s.leverPulled:
		await scene("lenaLeaves")
	var ev: Array = Game.act_escape(s, u)
	await play(ev)
	if lena and s.flags.get("lenaFled", false):
		await scene("lenaFlees")
	await after_action(u, ev)


# ---------- el descanso: la consola, la mesa y la tarjeta ----------

var _consola_de = null                      # la pieza en la mano que va a tomar la consola; null: quien ya esté sentado
var _consola_desde_menu := false            # la consola se abrió desde el menú de esa pieza

static func _nombre_de_caja(tipo: String) -> String:
	return {"raciones": "Raciones", "botiquin": "Botiquín", "celulas": "Células", "chapas": "Chapas", "comida": "Comida", "repuestos": "Repuestos", "recuerdos": "Cosas de todos"}.get(tipo, "Caja")


# ¿La consola todavía puede dar una orden este turno?
func _quedan_ordenes() -> bool:
	return _descanso() and s.result == null and s.phase == "player" and Game.orders_left(s) > 0 and not Game.console_doors(s).is_empty()


# La consola de compuertas: quedan resaltadas las compuertas a las que les puede dar una
# orden, y cada toque sobre una la abre o la cierra. Se sigue hasta gastar las órdenes del
# turno o hasta salir (cancelar, o tocar fuera de una compuerta).
func abrir_consola(quien = null, desde_menu: bool = false) -> void:
	if not _descanso() or s.result != null:
		return
	var lista: Array = Game.console_doors(s, quien)
	var quedan: int = Game.orders_left(s, quien)
	var op = Game.operator(s, quien)
	if quedan <= 0 or lista.is_empty() or op == null:
		hud.toast("La consola no puede dar más órdenes en este turno.", 5000.0)
		if desde_menu and sel != null:
			open_menu()
		return
	_consola_de = quien
	_consola_desde_menu = desde_menu
	hud.hide_menu()
	hud.hide_forecast()
	_limpiar_resaltes()
	var casillas := []
	for d in lista:
		for hoja in d.tiles:
			casillas.append([int(hoja[0]), int(hoja[1])])
	tablero.hl.targets = casillas
	var ayuda := ""
	if lista.any(func(d): return not d.open and Game.helps_intruder(s, d)):
		ayuda = " Cada compuerta que le abra a %s en el pasillo de servicio le quita medio punto de lealtad al capitán." % Game.intruder(s).name
	hud.toast("Consola de compuertas, %s: %s. En ámbar, las cerradas; en verde, las abiertas. Se toca una para cambiarla.%s" % [op.name, "queda 1 orden" if quedan == 1 else "quedan %d órdenes" % quedan, ayuda])
	if not desde_menu:
		sonido.tocar("menu")
	set_mode("consola")


func cerrar_consola() -> void:
	if mode != "consola":
		return
	tablero.hl.targets = null
	hud.toast("")
	sonido.tocar("cancelar")
	var u = sel
	if _consola_desde_menu and u != null and not u.acted:
		_consola_de = null
		_consola_desde_menu = false
		open_menu()                                         # la pieza sigue en la mano
		return
	_consola_de = null
	_consola_desde_menu = false
	set_mode("idle")


func _dar_orden(d: Dictionary) -> void:
	var quien = _consola_de
	set_mode("busy")
	hud.toast("")
	tablero.hl.targets = null
	sonido.tocar("confirmar")
	var ev: Array = Game.act_order(s, d, quien)
	tablero.hl.puertas = _plano()                           # el plano sigue a la vista mientras la compuerta se mueve
	_consola_de = null
	_consola_desde_menu = false
	if sel != null:                                         # quien tomó la consola ya no se mueve este turno
		clear_selection()
	await play(ev)
	refresh()
	if s.result != null:
		await finish()
		return
	await _mirar_tarjeta()
	checkpoint()
	if _quedan_ordenes():
		abrir_consola()
		return
	if Game.pending_units(s, "player").is_empty():
		await tablero.pause(350)
		await cycle()
		return
	set_mode("idle")


# Quien está en la consola ve en el registro que la tarjeta del capitán abrió una compuerta
# donde el capitán no está. La ingeniera decide si lo dice; el grumete lo dice en voz alta;
# sin capitán, la consola lo sigue y nada más.
func _mirar_tarjeta() -> void:
	if not _descanso() or s.result != null:
		return
	var quien = Game.card_seen_by(s)
	if quien == null:
		return
	var modo := mode
	set_mode("busy")
	clear_selection()
	var anulada: bool = s.flags.get("revocada", false)
	match Game.see_card(s, quien):
		"mando":
			await scene("tarjetaMando")
		"decide":
			await scene("tarjeta")                          # ahí se pregunta (elige: tarjeta)
		_:
			await scene("tarjetaNico")
	if s.flags.get("revocada", false) and not anulada:
		await scene("anulada")
	hud.sync(s)
	checkpoint()
	set_mode(modo)


# Dos que están sentados a la mesa conversan (ver charlas en src/data/nave3.js): se dice la
# conversación, y después lo que deja.
func conversar(id: String) -> void:
	var u: Dictionary = sel
	set_mode("busy")
	hud.hide_menu()
	hud.show_unit(s, null)
	hud.toast("")
	tablero.hl.targets = null
	_alejar()
	for ch in chapter.get("charlas", []):
		if str(ch.id) == id:
			await _escena(ch.get("lines", []))
	var ev: Array = Game.act_talk(s, u, id)
	await play(ev)
	await after_action(u, ev)


# ---------- la garganta: el carro, la espuma y el señuelo ----------

var _opciones: Array = []                   # las maneras de manejar el carro este turno
var _manejo_firme = false                   # la opción señalada se eligió con un toque: otro toque la confirma
var _donde_espuma = null                    # la casilla elegida para echar la espuma
const TECLAS_ESPUMA := "{moverse} para elegir, {girar} para girar la pared, {confirmar} para echarla"
var _eje_espuma := ""                       # hacia dónde se la giró ("x" o "y"), o vacío: de través a quien la echa
var _clave_embestida = null

# ¿Falta manejar el carro este turno?
func _falta_manejar() -> bool:
	return _en_el_tunel() and s.result == null and s.phase == "player" and not s.carro.movio and s.flags.get("salio", false)


# Manejar el carro: se marca adónde puede llegar, y se elige una de las marcas. Vale en
# cualquier momento del turno y no le gasta la acción a nadie.
func abrir_manejo() -> void:
	if not _falta_manejar() or not mode in ["idle", "move"]:
		return
	clear_selection()
	hud.toast("")
	var vistas := {}
	_opciones = []
	for o in Game.drive_options(s):                         # las que terminan igual son una sola
		var k := "%d,%d,%s" % [o.x, o.y, str(o.choque)]
		if vistas.has(k):
			continue
		vistas[k] = true
		_opciones.append(o)
	var mejor = null
	var nota := -999.0
	for o in _opciones:                                     # señalada de entrada: derecho, lo más rápido que se pueda sin chocar
		var n: float = int(o.x) - 0.6 * absi(int(o.y) - int(s.carro.y)) - (20.0 if not o.choque.is_empty() else 0.0)
		if n > nota:
			nota = n
			mejor = o
	set_mode("manejo")
	_manejo_firme = false
	sonido.tocar("menu")
	tablero.tunel.manejo = {"opciones": _opciones, "elegida": null}
	_senalar_manejo(mejor)
	tablero.focus(int(s.carro.x) + 5, int(s.carro.y) + 1, true)


func _senalar_manejo(o) -> void:
	if o == null or tablero.tunel.manejo == null:
		return
	if not is_same(tablero.tunel.manejo.elegida, o):
		tablero.tunel.manejo = {"opciones": _opciones, "elegida": o}
	var avanza: int = int(o.x) - int(s.carro.x)
	var dobla: int = int(o.y) - int(s.carro.y)
	var titulo := "El carro no se mueve" if avanza == 0 and o.choque.is_empty() else ("Avanza %s" % Hud._plural(avanza, "casilla", "casillas") if avanza > 0 else "Embiste sin avanzar")
	if dobla != 0:
		titulo += ", %s a la %s" % [Hud._plural(absi(dobla), "carril", "carriles"), "izquierda" if dobla < 0 else "derecha"]
	var notas := []
	var color: Color = Hud.TINTA
	if not o.choque.is_empty():
		color = Color("ffb27a")
		var que: String = {"pared": "la pared", "escombro": "un escombro", "presa": "la cola del perforador", "frente": "lo que el perforador todavía no abrió", "perforador": "un perforador"}[str(o.choque[0])]
		notas.append("Choca contra %s: pierde toda la velocidad%s" % [que, "" if str(o.choque[0]) in ["presa", "frente"] else ", y %d de daño a cada uno de los que van arriba" % int(s.carro.golpe)])
		if str(o.choque[0]) == "perforador":
			notas.append("al perforador, −%d" % int(s.carro.plancha))
	elif o.llega:
		color = Hud.VERDE
		var abiertas: int = Game.open_breaches(s).size()
		notas.append("Entra en la sala grande%s" % ("" if abiertas == 0 else ", con una grieta abierta" if abiertas == 1 else ", con %d grietas abiertas" % abiertas))
	if not o.arrolla.is_empty():
		notas.append("aplasta a %s" % ("un bicho" if o.arrolla.size() == 1 else "%d bichos" % o.arrolla.size()))
	for u in s.units:                                       # lo que quien suelda va a tener a mano
		if Game.on_map(u) and u.team == "player" and Game.class_of(u).get("seals", false) and not o.llega:
			var a_mano := 0
			for b in Game.open_breaches(s):
				var cerca := false
				for k in Game.cart_tiles(s, int(o.x), int(o.y)):
					cerca = cerca or absi(int(b.x) - Game.key_x(k)) + absi(int(b.y) - Game.key_y(k)) <= int(s.carro.alcance)
				a_mano += 1 if cerca else 0
			if a_mano > 0:
				notas.append("%s queda a tiro de %s" % [u.name, "una grieta" if a_mano == 1 else "%d grietas" % a_mano])
	if notas.is_empty():
		notas.append("Camino libre")
	var nota := " · ".join(notas)
	hud.show_orden(titulo, nota.left(1).to_upper() + nota.substr(1), "Manejar", _manejar, cerrar_manejo, color, "{moverse} para elegir, {confirmar} para manejar")


# La opción que queda más cerca de una casilla: la punta del carro o, si va a chocar, contra qué.
func _manejo_en(x: int, y: int):
	for o in _opciones:
		if not o.choque.is_empty() and int(o.choque[1]) == x and int(o.choque[2]) == y:
			return o
	var mejor = null
	var md := 999.0
	for o in _opciones:
		var d: float = absf(o.x + Game.LARGO - 1.0 - x) + absf(o.y + 0.5 - y) + (0.4 if not o.choque.is_empty() else 0.0)
		if d < md:
			md = d
			mejor = o
	return mejor


# Con las flechas: más o menos velocidad, y un carril a cada lado.
func _mover_manejo(sx: int, sy: int) -> void:
	var d: Dictionary = tablero.screen_dirs()
	var dx: int = d.right[0] * sx + d.up[0] * sy
	var dy: int = d.right[1] * sx + d.up[1] * sy
	var va = tablero.tunel.manejo.elegida
	var lugar := func(o: Dictionary) -> Vector2: return Vector2(o.x + (0.5 if not o.choque.is_empty() else 0.0), o.y)
	var mejor = null
	var md := 999.0
	for o in _opciones:
		var q: Vector2 = lugar.call(o) - lugar.call(va)
		var anda: float = q.x * dx + q.y * dy
		if anda <= 0.0:
			continue
		var n: float = anda + 1.5 * absf(q.x * dy + q.y * dx)
		if n < md:
			md = n
			mejor = o
	if mejor != null:
		sonido.tocar("cursor", -4.0)
		_senalar_manejo(mejor)


func cerrar_manejo() -> void:
	if mode != "manejo":
		return
	sonido.tocar("cancelar")
	tablero.tunel.manejo = null
	hud.hide_orden()
	set_mode("idle")


func _manejar() -> void:
	if mode != "manejo" or tablero.tunel.manejo == null or tablero.tunel.manejo.elegida == null:
		return
	var o: Dictionary = tablero.tunel.manejo.elegida
	sonido.tocar("confirmar")
	tablero.tunel.manejo = null
	hud.hide_orden()
	set_mode("busy")
	await play(Game.act_drive(s, o))
	refresh()
	if s.result != null:
		await finish()
		return
	checkpoint()
	# al llegar al final del túnel se entra en la sala en el momento, falte actuar quien falte
	if Game.cart_left(s) == 0 or Game.pending_units(s, "player").is_empty():
		await tablero.pause(350)
		await cycle()
		return
	set_mode("idle")


# La espuma: en azul, dónde se puede echar; con esquinas, las grietas que tapa. Se toca una
# vez para ver cómo quedaría, y otra (o el botón) para echarla. Lo que gira la cámara, acá gira
# la pared.
func apuntar_espuma() -> void:
	var c = Game.commands_at(s, sel).espuma
	if c == null:
		return
	hud.hide_menu()
	hud.toast("")
	_donde_espuma = null
	_eje_espuma = ""
	tablero.hl.move = c.tiles
	tablero.hl.targets = c.breaches.map(func(b): return [int(b.x), int(b.y)]) if not c.breaches.is_empty() else null
	set_mode("espuma")
	hud.show_orden("¿Dónde echar la espuma?", "%s En el piso levanta una pared de %s casillas que dura %d turnos. %s." % ["Sobre una grieta, cuenta como una soldadura." if _casco() else "Sobre una grieta, la sella.", "cinco" if Game.foam_long(s, sel) == 5 else "tres", Game.foam_lasts(s, sel), "Es la última carga" if int(s.espuma) == 1 else "Quedan %d cargas" % int(s.espuma)], "", Callable(), cerrar_espuma, Hud.TINTA, "" if c.tiles.is_empty() else TECLAS_ESPUMA, "" if c.tiles.is_empty() else "Girar", girar_espuma)
	var p = tablero.hl.cursor
	if not c.tiles.is_empty() and (p == null or _espuma_en(p[0], p[1]) == null):      # que se vea una desde el principio
		p = _cerca_para_espuma(c.tiles)
	if p != null:
		point_at(p[0], p[1])


# De esas casillas, la más cercana a quien la echa; entre iguales, la del fondo de la pantalla.
func _cerca_para_espuma(tiles: Dictionary) -> Array:
	var d: Dictionary = tablero.screen_dirs()
	var mejor := []
	var cuanto := INF
	for k in tiles:
		var dx: int = Game.key_x(k) - int(sel.x)
		var dy: int = Game.key_y(k) - int(sel.y)
		var n: float = absi(dx) + absi(dy) - 0.1 * (dx * d.up[0] + dy * d.up[1])
		if n < cuanto:
			cuanto = n
			mejor = [Game.key_x(k), Game.key_y(k)]
	return mejor


# Un cuarto de vuelta a la pared que se está por echar. Queda así aunque se cambie de casilla.
func girar_espuma() -> void:
	if mode != "espuma":
		return
	var p = _donde_espuma if _donde_espuma != null else tablero.hl.cursor
	var estaba := _eje_espuma
	if estaba == "":
		estaba = Game.foam_axis(sel, p[0], p[1]) if p != null else "x"
	_eje_espuma = "x" if estaba == "y" else "y"
	sonido.tocar("cursor")
	if _donde_espuma != null:
		_mostrar_espuma()
	elif p != null:
		point_at(p[0], p[1])


# Lo que hacen los botones de girar: la pared de espuma, si hay una por echar, o la cámara.
func girar(dir: int) -> void:
	if mode == "espuma":
		var p = _donde_espuma if _donde_espuma != null else tablero.hl.cursor
		if p == null or not _hay_grieta(p[0], p[1]):
			girar_espuma()
			return
	tablero.rotate_step(dir)


func cerrar_espuma() -> void:
	if mode != "espuma":
		return
	_soltar_espuma()
	sonido.tocar("cancelar")
	open_menu()


func _soltar_espuma() -> void:
	tablero.tunel.pared = null
	_donde_espuma = null
	hud.hide_orden()
	_limpiar_resaltes()


# Dónde caería la espuma con el cursor en (x, y): las casillas, o null si ahí no se puede.
func _espuma_en(x: int, y: int):
	var c = Game.commands_at(s, sel).espuma
	if c == null:
		return null
	for b in c.breaches:
		if int(b.x) == x and int(b.y) == y:
			return [[x, y]]
	return Game.foam_tiles(s, sel, x, y, _eje_espuma) if c.tiles.has(Game.key(x, y)) else null


func _senalar_espuma(x: int, y: int) -> void:
	var tiles = _espuma_en(x, y)
	if tiles == null:
		cerrar_espuma()
		return
	if _donde_espuma != null and _donde_espuma == [x, y]:
		_echar_espuma()
		return
	_donde_espuma = [x, y]
	sonido.tocar("cursor")
	_mostrar_espuma()


func _hay_grieta(x: int, y: int) -> bool:
	var b = Game.breach_at(s, x, y)
	return b != null and b.open


func _mostrar_espuma() -> void:
	var x: int = _donde_espuma[0]
	var y: int = _donde_espuma[1]
	var tiles: Array = _espuma_en(x, y)
	tablero.tunel.pared = tiles
	var grieta := _hay_grieta(x, y)
	var dura := Hud._plural(Game.foam_lasts(s, sel), "turno", "turnos")
	var nota := "La grieta queda sellada." if grieta else "Nadie puede pasar por ahí en %s. Si el perforador corre contra ella, se estrella." % dura
	if _casco():
		var b = Game.breach_at(s, x, y)
		var faltan: int = int(b.need) - int(b.done) - 1 if grieta else 0
		nota = ("La grieta queda sellada." if faltan <= 0 else "Cuenta como una soldadura: a la grieta le %s %d." % ["queda" if faltan == 1 else "quedan", faltan]) if grieta else "Nadie puede pasar por ahí en %s, y frena a quien un golpe empuje contra ella." % dura
	hud.show_orden("Sellar la grieta con espuma" if grieta else "Pared de espuma, de %s" % Hud._plural(tiles.size(), "casilla", "casillas"), "%s %s." % [nota, "Es la última carga" if int(s.espuma) == 1 else "Quedan %d cargas" % int(s.espuma)], "Echar la espuma", _echar_espuma, cerrar_espuma, Hud.TINTA, "" if grieta else TECLAS_ESPUMA, "" if grieta else "Girar", girar_espuma)


func _echar_espuma() -> void:
	if mode != "espuma" or _donde_espuma == null:
		return
	var p: Array = _donde_espuma
	var u: Dictionary = sel
	var eje := _eje_espuma
	sonido.tocar("confirmar")
	_soltar_espuma()
	act(func(): return Game.act_foam(s, u, p[0], p[1], eje))


# --- lanzar una carga ---

var _donde_bomba = null                     # la casilla elegida para lanzarla
const TECLAS_BOMBA := "{moverse} para elegir, {confirmar} para lanzarla"

# La carga de Amparo: en azul, hasta dónde llega. Se toca una vez para ver a quiénes alcanza, cuánto
# les saca y adónde van a parar, y otra (o el botón) para lanzarla.
func apuntar_bomba() -> void:
	var c: Dictionary = Game.commands_at(s, sel).bomba
	if c.is_empty():
		return
	hud.hide_menu()
	hud.toast("")
	_donde_bomba = null
	tablero.hl.move = c
	set_mode("bomba")
	var d: Array = Game.charge_damage(sel)
	hud.show_orden("¿Dónde lanzar la carga?", "Estalla en el acto: −%d a quien esté en el centro, y −%d a los de alrededor, que salen despedidos%s. %s." % [d[0], d[1], "" if Game._sabe(sel, "cargaAmiga") else ", compañeros incluidos", _cargas_que_quedan()], "", Callable(), cerrar_bomba, Hud.TINTA, TECLAS_BOMBA)
	var p := _mejor_para_la_bomba(c)
	point_at(p[0], p[1])


func _cargas_que_quedan() -> String:
	var n: int = Game.charges_left(sel)
	return "Es la última carga" if n == 1 else "Quedan %d cargas" % n


# Por dónde empezar a mirar: donde alcance a más del enjambre y a nadie de la tripulación.
func _mejor_para_la_bomba(tiles: Dictionary) -> Array:
	var mejor := []
	var cuanto := -INF
	for k in tiles:
		var x: int = Game.key_x(k)
		var y: int = Game.key_y(k)
		var n: float = -0.1 * (absi(x - int(sel.x)) + absi(y - int(sel.y)))
		for g in Game.blast(s, sel, x, y):
			var o: Dictionary = Game.unit_by_id(s, g.id)
			n += -20.0 if Game.friendly(sel, o) else (2.0 if g.centro else 1.0) + (2.0 if int(g.queda) == 0 or (g.va != null and g.va.hoyo) else 0.0)
		if n > cuanto:
			cuanto = n
			mejor = [x, y]
	return mejor


# Lo que pasaría si cayera en (x, y), para el tablero (ver hl.onda, en tablero.gd); null si no llega.
func _onda_en(x: int, y: int):
	if not Game.commands_at(s, sel).bomba.has(Game.key(x, y)):
		return null
	var golpes := {}
	var tiros := []
	for g in Game.blast(s, sel, x, y):
		golpes[g.id] = g
		if g.va != null and (int(g.queda) > 0 or g.va.hoyo):
			var o: Dictionary = Game.unit_by_id(s, g.id)
			tiros.append({"id": g.id, "de": [int(o.x), int(o.y)], "a": [int(g.va.x), int(g.va.y)], "hoyo": g.va.hoyo, "alza": true})
	return {"x": x, "y": y, "tiles": _como_claves(Game.blast_tiles(s, x, y)), "golpes": golpes, "tiros": tiros}


func _como_claves(tiles: Array) -> Dictionary:
	var out := {}
	for p in tiles:
		out[Game.key(int(p[0]), int(p[1]))] = true
	return out


func _ver_la_onda(x: int, y: int) -> void:
	tablero.hl.onda = _onda_en(x, y)
	if tablero.hl.onda == null:
		_ver_el_calor(int(sel.x), int(sel.y))
		return
	var con := {}
	var caen := []
	for id in tablero.hl.onda.golpes:
		var g: Dictionary = tablero.hl.onda.golpes[id]
		if int(g.queda) == 0 or (g.va != null and g.va.hoyo):
			caen.append(id)
		elif g.va != null:
			con[id] = [int(g.va.x), int(g.va.y)]
	if _helada():
		_ver_el_calor(int(sel.x), int(sel.y), [x, y], caen, con)


func cerrar_bomba() -> void:
	if mode != "bomba":
		return
	_soltar_bomba()
	sonido.tocar("cancelar")
	open_menu()


func _soltar_bomba() -> void:
	_donde_bomba = null
	hud.hide_orden()
	_limpiar_resaltes()


func _senalar_bomba(x: int, y: int) -> void:
	if not Game.commands_at(s, sel).bomba.has(Game.key(x, y)):
		cerrar_bomba()
		return
	if _donde_bomba != null and _donde_bomba == [x, y]:
		_lanzar_la_bomba()
		return
	_donde_bomba = [x, y]
	sonido.tocar("cursor")
	_ver_la_onda(x, y)
	# a cuántos alcanza; a los de la tripulación, uno por uno
	var bichos := 0
	var caen := 0
	var propios := []
	var muere := false
	for id in tablero.hl.onda.golpes:
		var g: Dictionary = tablero.hl.onda.golpes[id]
		var o: Dictionary = Game.unit_by_id(s, id)
		if not Game.friendly(sel, o):
			bichos += 1
			caen += 1 if int(g.queda) == 0 or (g.va != null and g.va.hoyo) else 0
		elif g.burbuja:
			propios.append("%s: la burbuja lo para" % o.name)
		else:
			muere = muere or int(g.queda) == 0
			propios.append("%s: %s" % [o.name, "muere" if int(g.queda) == 0 else "de %d a %d de vida" % [int(o.hp), int(g.queda)]])
	var titulo := "No alcanza a nadie" if bichos == 0 and propios.is_empty() else "Alcanza a %s" % (Hud._plural(bichos, "bicho", "bichos") if bichos > 0 else "la tripulación")
	if bichos > 0 and caen > 0:
		titulo += ", y %s" % ("cae" if bichos == 1 else ("cae uno" if caen == 1 else ("caen todos" if caen == bichos else "caen %d" % caen)))
	var nota := ("También alcanza a la tripulación. %s. " % ". ".join(propios)) if not propios.is_empty() and bichos > 0 else (("%s. " % ". ".join(propios)) if not propios.is_empty() else "")
	hud.show_orden(titulo, "%s%s." % [nota, _cargas_que_quedan()], "Lanzar la carga", _lanzar_la_bomba, cerrar_bomba, Hud.ROJO if muere else (Hud.AMBAR if not propios.is_empty() else Hud.TINTA), TECLAS_BOMBA)


func _lanzar_la_bomba() -> void:
	if mode != "bomba" or _donde_bomba == null:
		return
	var p: Array = _donde_bomba
	var u: Dictionary = sel
	sonido.tocar("confirmar")
	_soltar_bomba()
	act(func(): return Game.act_charge(s, u, p[0], p[1]))


# Lo que pasa si se rocía a t, dicho antes de confirmarlo.
func _aviso_del_senuelo(t: Dictionary) -> String:
	if _en_el_tunel():
		return "Hasta el próximo turno, el perforador afloja el paso para buscar a %s, y todo el enjambre va detrás" % t.name
	var m = Game.unit_by_id(s, "mayor")
	var dicho := "Todo el enjambre va detrás de %s" % t.name
	if m == null or not m.alive or not m.get("coraza", true):
		return dicho
	var p: Dictionary = Game.charge_plan(s, t)
	if p.aturde:
		return "Al final del turno el perforador corre hacia %s y se estrella antes de llegar. %s" % [t.name, dicho]
	if not p.choque.is_empty():
		return "El perforador choca sin carrera: no se aturde. Hace falta más distancia. %s" % dicho
	if p.pega:
		return "El perforador corre hacia %s y nada se le cruza: lo alcanza, −%d. Todavía puede moverse a otro lugar. %s" % [t.name, int(s.sala.mayor.golpe), dicho]
	return "El perforador no llega hasta %s. %s" % [t.name, dicho]


# Por dónde va a correr el perforador si el turno terminara así: se actualiza con quien lleva
# el señuelo, con quien se está por rociar y con la pieza en la mano.
func _ver_embestida() -> void:
	if not _tunel():
		return
	var u = null
	var donde := []
	if s.parte == "sala" and s.result == null and s.phase == "player" and mode in ["idle", "move", "menu", "target", "forecast", "espuma", "map"]:
		var m = Game.unit_by_id(s, "mayor")
		if m != null and m.alive and m.coraza:
			var cur = tablero.hl.cursor
			if mode == "forecast" and _cura == "cebo":
				u = target
			elif mode == "target" and kind == "cebo" and cur != null:
				for t in targets:
					if t.x == cur[0] and t.y == cur[1]:
						u = t.unit
			if u == null:
				u = Game.prey_of_mayor(s)
			if u != null:
				donde = [int(u.x), int(u.y)]
				var v = tablero.views.get(u.id)
				if mode == "move" and is_same(u, sel) and v != null and v.held != null:
					donde = [int(v.held.x), int(v.held.y)]
	var clave = null if u == null else [u.id, donde, s.mayor.x, s.mayor.y, s.chicle.size(), tablero.tunel.pared, s.units.size(), s.turn]
	if clave == _clave_embestida:
		return
	_clave_embestida = clave
	if u == null:
		tablero.tunel.embestida = null
		return
	var antes := {}                                         # con la pared que se está por levantar
	if tablero.tunel.pared != null:
		for c in tablero.tunel.pared:
			if s.tiles[c[1]][c[0]] == ",":
				antes[c] = s.tiles[c[1]][c[0]]
				s.tiles[c[1]][c[0]] = "$"
	tablero.tunel.embestida = Game.charge_plan(s, u, donde[0], donde[1])
	for c in antes:
		s.tiles[c[1]][c[0]] = antes[c]


# ---------- la cosecha: lo que ve Vera ----------

# Varios canteros, como se nombran en medio de una frase ("el trigo y los tomates").
static func _canteros_dichos(lista: Array) -> String:
	return _lista(lista.map(func(b): return str(b.articulo).left(1).to_lower() + str(b.articulo).substr(1)))


# Vera no pelea, pero mira los canteros: al tocarla dice, de lo más urgente a lo menos, qué
# corre peligro y qué conviene cosechar. Como mucho, tres cosas. Las frases no dependen del
# género ni del número de lo que nombran.
func dichos_de_vera() -> Array:
	if s.flags.get("arrasada", false):
		var quedan: int = Game.closing_in(s)
		if Game.still_inside(s).is_empty():
			return ["Ya están todos aquí. Se puede cerrar."]
		return ["Vuelvan. La compuerta se cierra %s, y ninguna caja vale quedarse adentro." % ("al final de este turno" if quedan <= 1 else "en %d turnos" % quedan)]
	var dichos := []
	if Game.rumbles(s):
		dichos.append("Algo va a atravesar el casco. Lo que se pueda cosechar, que sea pronto.")
	elif not Game.colossus_tiles(s).is_empty():
		dichos.append("Que nadie se quede en el medio, ni del lado en que cae el árbol. Va a cruzar apenas termine este turno, y después no queda nada que cosechar.")
	var sanos: Array = s.canteros.filter(func(b): return b.estado == "sano")
	var mordidos: Array = sanos.filter(func(b): return b.mordido)
	if not mordidos.is_empty():
		dichos.append("Lo más urgente: %s. Con un bicho adentro al final de este turno y nadie que lo cuide, se pierde." % _canteros_dichos(mordidos))
	var maduros: Array = sanos.filter(func(b): return Game.yield_of(s, b) > 1)
	if not maduros.is_empty():
		dichos.append("Listo para cosechar, a dos cajas: %s." % _canteros_dichos(maduros))
	var brotan: Array = s.canteros.filter(func(b): return Game.sprout_in(s, b) == 0)
	if not brotan.is_empty():
		dichos.append("Al final de este turno va a nacer algo de aquí: %s. El fuego lo frena." % _canteros_dichos(brotan))
	var verdes: Array = sanos.filter(func(b): return Game.yield_of(s, b) == 1)
	verdes.sort_custom(func(a, b): return int(a.madura) < int(b.madura))
	if not verdes.is_empty():
		var espera: int = int(verdes[0].madura) - int(s.turn)
		if int(s.turn) < int(s.coloso.avisa) or espera <= Game.colossus_in(s):
			dichos.append("Lo próximo en madurar: %s, en %s." % [_canteros_dichos([verdes[0]]), "un turno" if espera == 1 else "%d turnos" % espera])
	if sanos.is_empty():
		dichos.append("Ya no hay canteros sanos. Queda traer lo que se cosechó." if Game.food_out(s) > 0 else "Ya no hay nada que cosechar.")
	return dichos.slice(0, 3)


func _consejo_de_vera() -> void:
	set_mode("busy")
	hud.toast("")
	await hud.say(s, dichos_de_vera().map(func(texto): return {"who": "vera", "text": texto}), _enfocar)
	set_mode("idle")


# ---------- toques sobre el mapa ----------

func click_tile(x: int, y: int) -> void:
	if s.is_empty() or hud.modal_open() or hud.talking():
		return
	var u = _quien_se_ve(x, y)
	match mode:
		"previa":
			if u != null or hud.shown != null:
				inspect(u)                                  # (a una vacía, con una ficha abierta, solo la cierra)
			else:
				open_map_menu(x, y)
		"idle":
			if u != null and u.team == "player" and not u.acted and s.phase == "player":
				_elegir(u)
			elif u != null and _sacudida() and str(u.id) == str(s.piloto) and s.phase == "player" and Game.roll_in(s) > 0:
				_elegir(u)                                  # ya jugó, pero el lado se puede cambiar hasta el final del turno
			elif u != null:
				inspect(u)
			elif hud.shown != null:
				inspect(null)                               # este toque solo cierra la ficha
			elif _falta_manejar() and Game.cart_tiles(s).has(Game.key(x, y) if Game.in_map(s, x, y) else -1):
				abrir_manejo()                              # tocar el carro, para manejarlo
			elif _quedan_ordenes() and Game.in_map(s, x, y) and (Game.tile_at(s, x, y) == "U" or Game.door_at(s, x, y) != null):
				abrir_consola()                             # tocar la consola, o una compuerta, con órdenes por dar
			elif _cosecha() and Game.in_map(s, x, y) and Game.tile_at(s, x, y) in ["&", "?"] and s.phase == "player":
				_consejo_de_vera()
			else:
				open_map_menu(x, y)
		"consola":
			var d = Game.door_at(s, x, y) if Game.in_map(s, x, y) else null
			if d != null and Game.console_doors(s, _consola_de).any(func(o): return o.id == d.id):
				_dar_orden(d)
			else:
				cerrar_consola()
		"manejo":
			if x < int(s.carro.x) - 1:                      # detrás del carro: no hay nada que elegir
				cerrar_manejo()
				return
			var o = _manejo_en(x, y)
			if o != null and tablero.tunel.manejo != null and is_same(o, tablero.tunel.manejo.elegida) and _manejo_firme:
				_manejar()
			else:
				_manejo_firme = true
				sonido.tocar("cursor")
				_senalar_manejo(o)
		"espuma":
			_senalar_espuma(x, y)
		"bomba":
			_senalar_bomba(x, y)
		"map":
			close_map_menu()                                # tocar afuera lo cierra
		"move":
			click_move(x, y, u)
		"menu":
			if u == null or not is_same(u, sel):
				undo_move()
		"target":
			for t in targets:
				if t.x == x and t.y == y:
					run_target(kind, t)
					return
			back_to_menu()
		"forecast":
			if u != null and is_same(u, target):
				_confirmar()
				return
			if u != null and _cura == "":
				for o in Game.commands_at(s, sel).attack:
					if is_same(o, u):
						show_forecast(u)
						return
			back_to_menu()


func click_move(x: int, y: int, u) -> void:
	var me: Dictionary = sel
	var cls: Dictionary = Game.class_of(me)
	if _en_la_boveda():
		await _caminar_hasta(x, y, u)
		return
	if x == me.x and y == me.y:
		await move_sel(x, y)
		open_menu()
		return
	if not Game.in_map(s, x, y):
		clear_selection()
		set_mode("idle")
		return
	if stops.has(Game.key(x, y)):
		await move_sel(x, y)
		open_menu()
		return

	# Los atajos: tocar a quien se quiere atacar o curar, o lo que se quiere usar. Lo mismo que deja
	# el menú (commands_at): quien ya actuó y sigue con lo que le quedaba de movimiento, nada; quien
	# remató, solo atacar otra vez.
	var solo_mueve: bool = me.has("resto") or Game.dizzy(s, me)
	var actuo: bool = solo_mueve or me.get("fijo", false)
	if u != null and not solo_mueve and not Game.friendly(u, me) and Game.weapon_of(me) != null:
		var spot = best_spot(
			func(p: Dictionary) -> bool:
				var en: Array = Game.aim_at(s, me, u, p.x, p.y)
				return Game.can_hit(s, me, p.x, p.y, en[0], en[1]) and Game.commands_at(s, me, p.x, p.y).attack.any(func(o): return is_same(o, u)),
			func(p: Dictionary) -> float:
				var f: Dictionary = Game.forecast(s, me, u, p.x, p.y)
				return float(f.out.dmg * f.out.times) if f.out != null else 0.0)
		if spot != null:
			await move_sel(spot.x, spot.y)
			show_forecast(u)
			return
	if u != null and not actuo and not is_same(u, me) and Game.friendly(u, me) and cls.get("heal", 0) and u.hp < u.maxhp:
		var spot = best_spot(_al_lado(x, y))
		if spot != null:
			await move_sel(spot.x, spot.y)
			show_cure(u, "heal")
			return
	if u != null and s.has("robot") and not actuo and not is_same(u, me):      # el robot va por quien flota; y al lado del robot se recarga
		var trae: bool = me.has("robot") and u.get("flota", false)
		if trae or (u.has("robot") and Game.refill_at(s, me, u.x - 1, u.y) > 0):
			var spot = best_spot(func(p: Dictionary) -> bool: return Game.hauls(s, me, p.x, p.y) != null if trae else Game.refill_at(s, me, p.x, p.y) > 0)
			if spot != null:
				await move_sel(spot.x, spot.y)
				if trae:
					act(func(): return Game.act_haul(s, me))
				else:
					open_menu()
				return
	var t: String = Game.tile_at(s, x, y) if not actuo else ""
	if _helada() and not actuo:                             # una cuna: se la enciende, o se saca a quien duerme, desde al lado
		var cuna = Game.berth_at(s, x, y)
		if cuna != null:
			var spot = best_spot(func(p: Dictionary) -> bool: return Game.berths_near(s, p.x, p.y).any(func(o): return is_same(o, cuna)))
			if spot != null:
				await move_sel(spot.x, spot.y)
				_con_la_cuna(me, cuna)
				return
		if t == "å":
			var spot = best_spot(func(p: Dictionary) -> bool: return Game.heater_near(s, p.x, p.y))
			if spot != null:
				await move_sel(spot.x, spot.y)
				_encender_la_calefaccion(me)
				return
	if t == "D" and cls.get("opens", false):
		var spot = best_spot(_al_lado(x, y))
		if spot != null:
			await move_sel(spot.x, spot.y)
			act(func(): return Game.act_open(s, me, x, y))
			return
	if _motin() and not actuo and await _atajo_del_motin(x, y, u):
		return
	if _sacudida() and not actuo and u == null and await _atajo_de_la_sacudida(x, y):
		return
	if _descanso() and u == null and not actuo:
		var compuerta = Game.door_at(s, x, y)
		if compuerta != null:                               # una compuerta: se la mueve a mano, desde al lado
			var spot = best_spot(func(p: Dictionary) -> bool: return Game.hand_doors(s, me, p.x, p.y).any(func(d): return d.id == compuerta.id))
			if spot != null:
				await move_sel(spot.x, spot.y)
				act(func(): return Game.act_door(s, me, compuerta))
				return
		if t == "U" and Game.console_of(me) > 0:            # la consola: se sienta y da las órdenes
			var spot = best_spot(func(p: Dictionary) -> bool: return Game.at_console(s, p.x, p.y))
			if spot != null:
				await move_sel(spot.x, spot.y)
				if int(Game.commands_at(s, me).consola) > 0:
					abrir_consola(me, true)
				else:
					open_menu()
				return
		if t == "N":                                        # una terminal del pasillo de servicio
			var spot = best_spot(func(p: Dictionary) -> bool: return Game.terminals_at(s, me, p.x, p.y).any(func(term): return int(term.x) == x and int(term.y) == y))
			if spot != null:
				await move_sel(spot.x, spot.y)
				var terminal = Game.terminals_at(s, me, me.x, me.y).filter(func(term): return int(term.x) == x and int(term.y) == y)[0]
				act(func(): return Game.act_search(s, me, terminal))
				return
	var abertura = Game.breach_at(s, x, y) if _nave() and not actuo else null
	if abertura != null and abertura.open and cls.get("seals", false):
		var spot = best_spot(func(p: Dictionary) -> bool: return Game.commands_at(s, me, p.x, p.y).seal.any(func(b): return is_same(b, abertura)))
		if spot != null:
			await move_sel(spot.x, spot.y)
			act(func(): return Game.act_seal(s, me, abertura))
			return
	if t == "L" and cls.get("lever", false) and not s.leverPulled:
		var spot = best_spot(_al_lado(x, y))
		if spot != null:
			await move_sel(spot.x, spot.y)
			do_lever()
			return
	if u != null and u.team == "player" and not u.acted:
		_elegir(u)
		return
	clear_selection()
	set_mode("idle")
	if u != null:
		inspect(u)


# Adentro de la bóveda se camina y nada más: el menú aparece solo donde hay algo para mirar. Tocar
# eso mismo va y lo mira.
func _caminar_hasta(x: int, y: int, u) -> void:
	var me: Dictionary = sel
	if x == me.x and y == me.y:
		await move_sel(x, y)
		if Game.things_near(s, x, y).is_empty():
			clear_selection()
			set_mode("idle")
		else:
			open_menu()
		return
	if u != null:
		select(u)
		return
	var cosa = Game.thing_at(s, x, y) if Game.in_map(s, x, y) else null
	if cosa != null and not s.mirados.has(cosa.id) and not cosa.has("en"):
		var spot = best_spot(func(p: Dictionary) -> bool: return Game.things_near(s, p.x, p.y).any(func(m): return m.id == cosa.id))
		if spot != null:
			await move_sel(spot.x, spot.y)
			act(func(): return Game.act_look(s, me, cosa))
			return
	if not Game.in_map(s, x, y) or not stops.has(Game.key(x, y)):
		clear_selection()
		set_mode("idle")
		return
	await move_sel(x, y)
	if Game.things_near(s, x, y).is_empty():
		act(func(): return Game.act_wait(s, me))
	else:
		open_menu()


# Tocar el timón, la puerta de la bóveda, a Ibarra (si está solo) o una compuerta: va hasta ahí y lo hace.
func _atajo_del_motin(x: int, y: int, u) -> bool:
	var me: Dictionary = sel
	var hace = null
	var spot = null
	if s.modo == "timon" and x == int(s.timon[0]) and y == int(s.timon[1]):
		spot = best_spot(func(p: Dictionary) -> bool: return Game.at_helm(s, me, p.x, p.y))
		hace = func(): return Game.act_helm(s, me)
	elif s.boveda.puerta.any(func(p): return int(p[0]) == x and int(p[1]) == y):
		spot = best_spot(func(p: Dictionary) -> bool: return Game.can_open_vault(s, me, p.x, p.y))
		hace = func(): return Game.act_vault(s, me)
	elif s.modo == "hablar" and u != null and str(u.id) == s.contra:
		spot = best_spot(func(p: Dictionary) -> bool: return Game.can_talk(s, me, p.x, p.y))
		hace = func(): return Game.act_talk_down(s, me)
	elif u == null and Game.door_at(s, x, y) != null:
		var d: Dictionary = Game.door_at(s, x, y)
		spot = best_spot(func(p: Dictionary) -> bool: return Game.hand_doors(s, me, p.x, p.y).any(func(o): return o.id == d.id))
		hace = func(): return Game.act_door(s, me, d)
	if spot == null:
		return false
	await move_sel(spot.x, spot.y)
	act(hace)
	return true


# ---------- menú del mapa ----------

# Tocar una casilla vacía, sin nada elegido, abre el menú del mapa junto a esa casilla.
func open_map_menu(x: int, y: int) -> void:
	if not mode in ["idle", "previa"] or s.phase != "player" or s.result != null:
		return
	clear_selection()
	hud.toast("")
	if Game.in_map(s, x, y):
		var p: Array = tablero.css_of_tile(x, y)
		_ancla_mapa = [p[0], p[1] + p[2] * 0.85, p[2]]
		tablero.hl.cursor = [x, y]
	else:
		_ancla_mapa = [_puntero.x, _puntero.y, 0.0]
	set_mode("map")
	sonido.tocar("menu")
	_menu_del_mapa(0)
	_ubicar_menu()


func _menu_del_mapa(elegido: int) -> void:
	var filas: int = s.h - s.fallen
	var faltan: int = Game.pending_units(s, "player").size()
	var cabecera := [
		["Turno %d" % s.turn, Hud.TINTA],
		["Suelo: queda 1 fila" if filas == 1 else "Suelo: quedan %d filas" % filas, Hud.ROJO if Game.turns_left(s) <= 4 else Hud.TINTA],
		["Vecinos %d/%d" % [s.escapedNpc, s.npcNeeded], Hud.VERDE if s.escapedNpc >= s.npcNeeded else Hud.TINTA]]
	if _deshielo():
		var falta: int = Game.thaw_in(s)
		var enteras: int = Game.pods(s).size()
		cabecera = [["Turno %d" % s.turn, Hud.TINTA]]
		if falta == 0:
			cabecera.append(["Deshielo terminado: limpiar la sala", Hud.VERDE])
		else:
			cabecera.append(["Deshielo: se abren al final de este turno" if falta == 1 else "Deshielo: faltan %d turnos" % falta, Hud.TINTA])
			cabecera.append(["Cápsulas enteras: %d" % enteras, Hud.TINTA if enteras > 1 else Hud.AMBAR])
	elif _cosecha():
		cabecera = [["Turno %d" % s.turn, Hud.TINTA], ["Comida a salvo: %d" % Game.food_of(s), Hud.VERDE if Game.food_of(s) > 0 else Hud.TINTA]]
		var cur = tablero.hl.cursor
		var b = Game.bed_at(s, cur[0], cur[1]) if cur != null else null
		if s.flags.get("arrasada", false):
			cabecera.append(["La compuerta se cierra al final de este turno" if Game.closing_in(s) <= 1 else "La compuerta se cierra en %d turnos" % Game.closing_in(s), Hud.ROJO])
		elif not Game.colossus_tiles(s).is_empty():
			cabecera.append(["Cruza la sala al final de este turno", Hud.ROJO])
		if b != null:
			cabecera.append(_como_esta(b))
	elif _descanso():
		var quedan: int = Game.rest_left(s)
		var cajas: int = Game.supplies_total(s)
		cabecera = [
			["Turno %d" % s.turn, Hud.TINTA],
			["Cambio de guardia: al final de este turno" if quedan <= 1 else "Cambio de guardia: en %d turnos" % quedan, Hud.ROJO if quedan <= 1 else (Hud.AMBAR if quedan <= 3 else Hud.TINTA)],
			["Cajas en el comedor: %d de %d" % [cajas, s.get("cajas", []).size()], Hud.VERDE if cajas > 0 else Hud.TINTA]]
	elif _tunel():
		var abiertas: int = Game.open_breaches(s).size()
		cabecera = [["Turno %d" % s.turn, Hud.TINTA], ["Grietas abiertas: %d de %d" % [abiertas, Game.hull_max(s)], Hud.ROJO if abiertas >= Game.hull_max(s) - 1 else Hud.TINTA]]
		if _en_el_tunel():
			cabecera.append(["Hasta la sala grande: %s" % Hud._plural(Game.cart_left(s), "casilla", "casillas"), Hud.TINTA])
			cabecera.append(["El carro ya avanzó" if s.carro.movio else "Falta manejar el carro", Hud.TINTA if s.carro.movio else Hud.AMBAR])
		elif s.has("apertura"):
			var quedan: int = int(s.apertura.quedan)
			if Game.opening(s) == "cuenta":
				cabecera.append(["Se abre al vacío: %s" % ("al final de este turno" if quedan <= 1 else "en %d turnos" % quedan), Hud.ROJO if quedan <= 2 else Hud.AMBAR])
			elif Game.opening(s) == "detenida":
				cabecera.append(["La segunda puerta: %s" % ("al final de este turno" if quedan <= 1 else "%d turnos" % quedan), Hud.ROJO if quedan <= 2 else Hud.AMBAR])
		else:
			cabecera.append(["Puerta de la bodega: %s" % Hud._plural(int(s.puerta.hp), "golpe", "golpes"), Hud.ROJO if int(s.puerta.hp) <= 3 else Hud.TINTA])
	elif _casco():
		var abiertas: int = Game.open_breaches(s).size()
		cabecera = [["Turno %d" % s.turn, Hud.TINTA], ["Grietas sin soldar: %d" % abiertas, Hud.VERDE if abiertas == 0 else Hud.TINTA]]
	elif _sacudida():
		cabecera = [["Turno %d" % s.turn, Hud.TINTA]]
		for l in Hud.lo_que_viene(s).split(" · "):
			cabecera.append([l, Hud.ROJO if (Game.roll_in(s) == 1 or Game.stand_in(s) == 1) and not l.begins_with("Racimos") else Hud.TINTA])
		var en = tablero.hl.cursor
		if en != null:
			cabecera.append_array(_como_esta_la_sala(en[0], en[1]))
	elif _motin():
		cabecera = [["Turno %d" % s.turn, Hud.TINTA], [Hud.lo_que_falta_del_motin(s), Hud.TINTA]]
		if _en_la_boveda():
			cabecera = [["La bóveda", Hud.TINTA], ["Aquí no hay turnos", Hud.TENUE]]
		elif not Game.fallen_units(s).is_empty():
			cabecera.append(["En el suelo: %s" % _lista(Game.fallen_units(s).map(func(u): return str(u.name))), Hud.AMBAR])
	elif _helada():
		var falta: Dictionary = Game.frost_left(s)
		cabecera = [["Turno %d" % s.turn, Hud.TINTA], ["Bichos despiertos: %d" % falta.despiertos, Hud.ROJO if falta.despiertos > 0 else Hud.VERDE]]
		var en = tablero.hl.cursor
		if en != null:
			var q = Game.berth_at(s, en[0], en[1])
			if q != null and int(q.fase) < 2:
				cabecera.append(["Una cuna con alguien adentro" if int(q.fase) == 0 else "La cuna está encendida: ya se puede abrir" if int(q.turno) < int(s.turn) else "La cuna está encendida: se abre en el próximo turno", Hud.AMBAR])
			elif Game.HUECO.has(Game.tile_at(s, en[0], en[1])):
				cabecera.append(["El piso cedió: por ahí no se pasa", Hud.AMBAR])
			elif Game.tile_at(s, en[0], en[1]) in ["Ó", "Ñ"]:
				cabecera.append(["El montacargas sube cuando están todos encima: %d de %d" % [falta.suben, falta.son], Hud.AMBAR])
			elif Game.tile_at(s, en[0], en[1]) == "å":
				cabecera.append(["La calefacción del depósito: encendida" if Game.heater_on(s) else "La calefacción del depósito: se enciende desde al lado, y despiertan todos", Hud.AMBAR])
	elif _nave():
		var racha: int = Game.gust_in(s)
		var abiertas: int = Game.open_breaches(s).size()
		cabecera = [
			["Turno %d" % s.turn, Hud.TINTA],
			["Aberturas sin sellar: %d" % abiertas, Hud.VERDE if abiertas == 0 else Hud.TINTA]]
		if s.flags.get("sawGust", false):               # de la racha no se habla hasta que la avisan
			cabecera.append(["Descompresión: al final de este turno" if racha == 0 else ("Descompresión: ya no hay" if racha < 0 else "Descompresión: en %s" % ("1 turno" if racha == 1 else "%d turnos" % racha)), Hud.ROJO if racha == 0 else Hud.TINTA])
	var items := [
		{"id": "end", "label": "Fin del turno", "nota": ("falta 1" if faltan == 1 else "faltan %d" % faltan) if faltan > 0 else ""},
		{"id": "danger", "label": "Zona de peligro", "corto": "Peligro", "nota": "Sí" if danger else "No", "color": Hud.VERDE if danger else Hud.TENUE},
		{"id": "goal", "label": "Objetivo"},
		{"id": "rotate", "label": "Girar cámara", "corto": "Girar"},
		{"id": "speed", "label": "Velocidad ×%d" % int(speed), "corto": "Velocidad", "dato": "×%d" % int(speed)},
		{"id": "prisa", "label": "Turno enemigo", "corto": "Enemigo", "nota": "Rápido" if prisa else "Normal", "color": Hud.VERDE if prisa else Hud.TENUE},
		{"id": "sound", "label": "Sonido", "nota": "Sí" if sonido.activo else "No", "color": Hud.VERDE if sonido.activo else Hud.TENUE},
		{"id": "theme", "label": "Menús claros" if claro else "Menús oscuros", "corto": "Claro" if claro else "Oscuro", "icono": "sol" if claro else "luna"},
		{"id": "help", "label": "Cómo se juega", "corto": "Ayuda"},
		{"id": "pad", "label": "Configurar el mando", "corto": "Mando"},
		{"id": "restart", "label": "Reiniciar"},
		{"id": "title", "label": "Volver al título", "corto": "Título"}]
	if not mando.hay():
		items = items.filter(func(it): return it.id != "pad")
	if _en_la_boveda():                                     # ni turno que terminar, ni de qué cuidarse
		items = items.filter(func(it): return not it.id in ["end", "danger", "prisa"])
	if _en_previa:                                          # todavía no empezó: lo único que hay para hacer es elegir
		items = items.filter(func(it): return not it.id in ["end", "speed", "prisa", "restart", "title"])
		items.insert(0, {"id": "elegir", "label": "Seleccionar personajes", "corto": "Seleccionar"})
		cabecera[0] = ["Vista previa", Hud.TINTA]
	if _falta_manejar():
		items.insert(0, {"id": "manejar", "label": "Manejar el carro", "corto": "Manejar"})
	if _quedan_ordenes():
		var ordenes: int = Game.orders_left(s)
		items.insert(1, {"id": "consola", "label": "Compuertas", "nota": "1 orden" if ordenes == 1 else "%d órdenes" % ordenes})
	hud.show_menu(items, pick_map, cabecera, elegido)


# Un cantero, en una línea: [texto, color].
func _como_esta(b: Dictionary) -> Array:
	match str(b.estado):
		"sano":
			var espera: int = int(b.madura) - int(s.turn)
			var rinde := "rinde 2 cajas" if espera <= 0 else "rinde 1 caja; 2 desde el turno %d" % int(b.madura)
			return ["%s: %s%s" % [b.name, "marcado por la plaga, " if b.mordido else "", rinde], Hud.AMBAR if b.mordido else Hud.VERDE]
		"infestado":
			var n: int = Game.sprout_in(s, b)
			return ["%s: infestado%s" % [b.name, "" if n < 0 else (", nace algo al final de este turno" if n == 0 else ", nace algo en %s" % ("1 turno" if n == 1 else "%d turnos" % n))], Hud.ROJO]
		"cosechado":
			return ["%s: ya se cosechó" % b.name, Hud.TENUE]
	return ["%s: no queda nada" % b.name, Hud.TENUE]


# El menú del mapa sin tocar una casilla vacía: con la tecla M o el botón Options.
func _menu_con_tecla() -> void:
	if mode == "map":
		cancel()
		return
	if mode == "move":
		clear_selection()
		set_mode("idle")
	if not mode in ["idle", "previa"]:
		return
	if tablero.hl.cursor == null:
		step_cursor(0, 0)
	open_map_menu(tablero.hl.cursor[0], tablero.hl.cursor[1])


func close_map_menu() -> void:
	if mode != "map":
		return
	hud.hide_menu()
	set_mode("previa" if _en_previa else "idle")


# Girar la cámara, cambiar la velocidad y prender o apagar el sonido dejan el menú abierto,
# para repetir; el resto lo cierra.
func pick_map(id: String) -> void:
	if mode != "map":
		return
	match id:
		"rotate":
			_pedido("rot_right")
		"speed", "prisa", "sound", "theme":
			_pedido(id)
			_menu_del_mapa(hud.menu_index())
		_:
			close_map_menu()
			_pedido(id)


# ---------- cursor ----------

func hover(pos: Vector2) -> void:
	if s.is_empty() or mode == "title" or mode == "map":
		return
	var t: Array = tablero.tile_at_css(pos.x, pos.y)
	point_at(t[0], t[1])


# Lleva el cursor a una casilla: la marca y, con una pieza elegida, muestra por dónde
# iría. Una pieza 3D no dibuja camino: va por el aire hasta la casilla señalada, ya mirando
# hacia donde quedaría. Pasar el cursor no abre ninguna ficha: eso es al tocar.
func point_at(x: int, y: int) -> void:
	var inside: bool = Game.in_map(s, x, y)
	tablero.hl.cursor = [x, y] if inside else null
	if mode == "manejo" and inside and not _manejo_firme and x >= int(s.carro.x):
		_senalar_manejo(_manejo_en(x, y))
	elif mode == "espuma" and inside and _donde_espuma == null:
		tablero.tunel.pared = _espuma_en(x, y)
	elif mode == "bomba" and inside and _donde_bomba == null:
		_ver_la_onda(x, y)
	elif mode == "target" and kind == "traer":                  # pasar por encima de uno ya muestra adónde iría
		var este = targets.filter(func(t): return t.x == x and t.y == y)
		_ver_el_tiro(sel, null if este.is_empty() else este[0].unit)
	if mode == "move":
		var path = Game.path_to(reach, x, y) if inside and stops.has(Game.key(x, y)) else null
		if _helada():
			_ver_el_calor(x if path != null else int(sel.x), y if path != null else int(sel.y))
		if path != null:
			_llevada = x != sel.x or y != sel.y             # mientras va a otra casilla, su mini ficha se esconde
		if not tablero.is_held(sel.id):
			tablero.hl.path = path
		elif path != null:
			var n: int = path.size()
			tablero.hold(sel.id, x, y, atan2(path[n - 1][0] - path[n - 2][0], path[n - 1][1] - path[n - 2][1]) if n > 1 else null)


# El hielo que le va a quedar a cada congelado (ver helada.gd) si quien está en la mano hace lo
# suyo en (x, y). Sin nadie en la mano no hay nada que adelantar: el calor ya llegó. foco: dónde
# caería un golpe caliente que todavía no se dio ([x, y]). con: dónde van a quedar otros.
func _ver_el_calor(x = null, y = null, foco = null, salvo: Array = [], con: Dictionary = {}) -> void:
	if not _helada():
		return
	var clave := [x, y, foco, salvo, con, s.turn, s.phase]
	if x != null and tablero.helada.clave == clave:
		return
	tablero.helada.clave = clave
	var mapa := {}
	if x != null and sel != null and s.phase == "player" and s.result == null:
		var donde: Dictionary = con.merged({sel.id: [x, y]})
		mapa = Game.heat_map(s, donde, salvo, str(sel.id), foco)
	tablero.helada.calor = mapa


# El cursor con las flechas: "arriba" es hacia el fondo de la pantalla, gire como gire la cámara.
func step_cursor(sx: int, sy: int) -> void:
	var d: Dictionary = tablero.screen_dirs()
	var x: int
	var y: int
	if tablero.hl.cursor != null:
		x = tablero.hl.cursor[0] + d.right[0] * sx + d.up[0] * sy
		y = tablero.hl.cursor[1] + d.right[1] * sx + d.up[1] * sy
	elif sel != null:
		x = sel.x
		y = sel.y
	else:
		var pend: Array = Game.pending_units(s, "player")
		var u = pend[0] if not pend.is_empty() else null
		if u == null:
			for o in s.units:
				if Game.on_map(o):
					u = o
					break
		x = u.x if u != null else int(s.w) / 2
		y = u.y if u != null else int(s.h - s.fallen) / 2
	if _sacudida():
		var desde: Array = tablero.hl.cursor if tablero.hl.cursor != null else [x, y]
		var v: Vector2i = tablero.sacudida.paso(desde[0], desde[1], sx, sy) if tablero.hl.cursor != null else Vector2i(x, y)
		x = v.x
		y = v.y
	x = clampi(x, 0, s.w - 1)
	y = clampi(y, 0, tablero.filas() - 1)
	if tablero.hl.cursor == null or tablero.hl.cursor != [x, y]:
		sonido.tocar("cursor", -4.0)
	var venia = tablero.hl.cursor
	point_at(x, y)
	if _sacudida() and venia != null: tablero.sacudida.seguir(venia[0], venia[1], x, y)
	tablero.focus(x, y)


func cancel() -> void:
	if s.is_empty() or hud.modal_open() or hud.talking():
		return
	match mode:
		"forecast", "target":
			sonido.tocar("cancelar")
			back_to_menu()
		"menu":
			undo_move()
		"move":
			clear_selection()                           # la pieza vuelve a su casilla: suena al apoyarse
			set_mode("idle")
		"map":
			sonido.tocar("cancelar")
			close_map_menu()
		"consola":
			cerrar_consola()
		"manejo":
			cerrar_manejo()
		"espuma":
			cerrar_espuma()
		"bomba":
			cerrar_bomba()
		"idle", "previa":
			if visto != null:
				sonido.tocar("pagina")
			inspect(null)


# Lo que falta mover: paso 1, lo siguiente; -1, lo anterior. Después de las piezas viene lo que
# también espera una orden: la consola de compuertas, si le quedan, o el carro del túnel.
func next_unit(paso: int = 1) -> void:
	var en_consola: bool = mode == "consola" and _consola_de == null
	if mode != "idle" and mode != "move" and not en_consola:
		return
	var lista: Array = Game.pending_units(s, "player")
	if _quedan_ordenes():
		lista.append("consola")
	elif _falta_manejar():
		lista.append("carro")
	if lista.is_empty():
		return
	if en_consola and lista.size() == 1:            # no falta nada más: pasa de compuerta en compuerta
		_senalar_compuerta(paso)
		return
	var i := -1 if paso > 0 else 0
	for j in lista.size():
		if (sel != null and is_same(lista[j], sel)) or (en_consola and lista[j] is String) or (sel == null and _senalada != null and is_same(lista[j], _senalada)):
			i = j
	var va = lista[posmod(i + paso, lista.size())]
	if va is String:
		if va == "carro":
			abrir_manejo()
			return
		clear_selection()
		abrir_consola()
		if mode == "consola":                       # se ven todas las que puede abrir o cerrar, con el cursor en una
			_zoom_consola = tablero.zoom_goal()
			tablero.abarcar(tablero.hl.targets)
			tablero.hl.cursor = null
			_senalar_compuerta(1)
		return
	if en_consola:
		cerrar_consola()
	var u: Dictionary = va
	if _no_camina(u) and mode != "busy":            # se lo señala: apretar es lo que abre su menú
		clear_selection()
		set_mode("idle")
		_senalada = u
		point_at(u.x, u.y)                          # antes de que llegue la cámara: se puede apretar enseguida
		tablero.focus(u.x, u.y, true)
		return
	select(u)                                       # la cámara se le acerca
	point_at(u.x, u.y)                              # el cursor de teclado sale desde la figura elegida


var _zoom_consola = null                            # el zoom de antes de mostrar todas las compuertas

# Lleva el cursor a la compuerta que sigue (o a la anterior) de las que la consola puede mover,
# por cercanía a la consola.
func _senalar_compuerta(paso: int) -> void:
	var lista: Array = Game.console_doors(s, _consola_de)
	if lista.is_empty():
		return
	var lejos := func(d: Dictionary) -> int: return absi(int(d.tiles[0][0]) - int(s.console.x)) + absi(int(d.tiles[0][1]) - int(s.console.y))
	lista.sort_custom(func(a, b): return [lejos.call(a), str(a.id)] < [lejos.call(b), str(b.id)])
	var i := -1 if paso > 0 else 0
	for j in lista.size():
		if tablero.hl.cursor != null and lista[j].tiles.any(func(h): return [int(h[0]), int(h[1])] == [int(tablero.hl.cursor[0]), int(tablero.hl.cursor[1])]):
			i = j
	var h: Array = lista[posmod(i + paso, lista.size())].tiles[0]
	sonido.tocar("cursor")
	point_at(int(h[0]), int(h[1]))


# Termina el turno del jugador aunque queden piezas sin mover. Se pide desde el menú del
# mapa; cuando ya movieron todas, el turno termina solo (ver after_action).
func end_turn() -> void:
	if (mode != "idle" and mode != "move") or _en_la_boveda():
		return
	cycle()


# En el último turno de la cosecha, quien siga en la sala muere al cerrarse la compuerta; y en
# la antesala de la bodega, cuando se abre al vacío; y quien salió solo al casco y flota, si el robot no lo trajo. Antes de pasarlo hay que confirmarlo.
func _dejar_a_alguien() -> bool:
	if Game.opening(s) == "cuenta" and int(s.apertura.quedan) == 1 and (mode == "idle" or mode == "move"):
		var quedan: Array = Game.still_in_hall(s).map(func(u): return str(u.name))
		return quedan.is_empty() or await hud.ask("La antesala se abre al vacío al final de este turno, y %s: %s. A quien quede adentro se lo lleva." % ["falta salir uno" if quedan.size() == 1 else "faltan salir %d" % quedan.size(), _lista(quedan)], "Terminar el turno", "Seguir jugando")
	var f = Game.adrift(s) if _casco() else null
	if f != null and int(f.deriva) <= int(s.turn) and (mode == "idle" or mode == "move"):
		return await hud.ask("Es el último turno para traer a %s con el robot. Si el turno termina así, se pierde en el espacio." % f.name, "Terminar el turno", "Seguir jugando")
	if _sacudida() and (mode == "idle" or mode == "move"):
		var van := _quienes_se_pierden()
		return van == "" or await hud.ask(van, "Terminar el turno", "Seguir jugando")
	if not _cosecha() or Game.closing_in(s) != 1 or (mode != "idle" and mode != "move"):
		return true
	var adentro: Array = Game.still_inside(s).map(func(u): return str(u.name))
	if adentro.is_empty():
		return true
	return await hud.ask("La compuerta se cierra al final de este turno, y %s: %s. Quien quede en la sala, o en el umbral, muere." % ["falta salir uno" if adentro.size() == 1 else "faltan salir %d" % adentro.size(), _lista(adentro)], "Terminar el turno", "Seguir jugando")


# ---------- botones y entradas de menú ----------

func _pedido(nombre: String) -> void:
	match nombre:
		"start", "again", "continue", "end":
			sonido.tocar("confirmar")
		"speed", "prisa", "danger", "rot_left", "rot_right", "zoom_in", "zoom_out":
			sonido.tocar("cursor", 3.0)
	match nombre:
		"sound":
			sonido.alternar()
			sonido.tocar("confirmar")                   # si quedó prendido, se oye
		"theme":
			claro = not claro
			hud.set_claro(claro)
			_recordar()
		"camp_lastre", "camp_cimbel":
			if mode == "title":
				sonido.tocar("pagina")
				elegir_campania(nombre.trim_prefix("camp_"))
		"cap_0", "cap_1", "cap_2", "cap_3", "cap_4", "cap_5", "cap_6", "cap_7", "cap_8", "cap_9":
			if mode == "title":
				sonido.tocar("pagina")
				elegir_capitulo(int(nombre.trim_prefix("cap_")))
		_ when nombre.begins_with("elenco_usar_"):              # tocar el que está en uso lo suelta
			var cual := int(nombre.trim_prefix("elenco_usar_"))
			if hud.elencos_open():
				hud.close_elencos()
			else:
				sonido.tocar("pagina")
			usar_elenco(0 if elenco != null and int(elenco.id) == cual else cual)
		"reiniciar":
			reiniciar()
		_ when nombre.begins_with("elenco_borrar_"):
			var id := int(nombre.trim_prefix("elenco_borrar_"))
			if await hud.ask("¿Borrar el Elenco %d? También se borran las partidas empezadas con él." % id, "Borrar", "Conservar"):
				borrar_elenco(id)
				hud.show_elencos(elencos_para_elegir())
		"onward":
			if mode == "over":
				sonido.tocar("confirmar")
				seguir()
		"title":
			if mode == "over":
				sonido.tocar("pagina")
				hud.hide_end()
				elegir_capitulo(cap)
			elif mode == "idle" or mode == "move":               # desde el menú del mapa, en medio de la partida
				if await hud.ask("¿Volver a la pantalla de título? La partida queda guardada: después se puede continuar.", "Volver al título", "Seguir jugando"):
					clear_selection()
					tablero.aviso_racha = false
					elegir_capitulo(cap)
		"detail":
			ver_detalle()
		"detail_next":
			_otra_ficha(1)
		"detail_closed":
			_cerrar_detalle()
		"start":
			empezar()
		"again":
			new_game()
		"elencos":
			hud.show_elencos(elencos_para_elegir())
		"elenco_guardar":                                       # una copia de la tripulación de la campaña
			if guardar_elenco(_ultimo_de_la_campania()):
				sonido.tocar("confirmar")
				hud.show_elencos(elencos_para_elegir())
		"elenco_guardar_fin":                                   # la que acaba de terminar este capítulo
			if mode == "over":
				var bien := guardar_elenco(_legado_anotado(cap + 1))
				sonido.tocar("confirmar" if bien else "cancelar")
				hud.elenco_guardado(bien)
		"continue":
			var d = load_save()
			if d != null:
				resume(d)
			else:
				new_game()
		"howto", "help":
			hud.show_help()
		"pad":
			mando.configurar()
		"pad_omitir":
			mando.omitir()
		"pad_cerrar":
			mando.dejar_de_configurar()
		"pad_fabrica":
			mando.de_fabrica()
		"logros":
			hud.show_logros(logros_de_la_campania())
		"goal":
			hud.show_goal(s)
		"speed":
			speed = 1.0 if speed >= 3.0 else speed + 1.0
			tablero.speed = speed
			hud.speed = speed
		"prisa":
			prisa = not prisa
			_recordar()
		"restart":
			if mode != "idle" and mode != "move" and mode != "over":
				return
			if await hud.ask("¿Empezar el capítulo de nuevo? Se pierde la partida en curso.", "Reiniciar", "Seguir jugando"):
				new_game()
		"danger":
			danger = not danger and not _en_la_boveda()
			refresh()
		"rot_left":
			girar(-1)
		"rot_right":
			girar(1)
		"zoom_in":
			zoom(1)
		"zoom_out":
			zoom(-1)
		"next":
			next_unit()
		"end":
			if await _dejar_a_alguien():
				end_turn()
		"elegir":
			seleccionar_personajes()
		"consola":
			abrir_consola()
		"manejar":
			abrir_manejo()
		"next":
			next_unit()


# ---------- entrada ----------

# Se juega con el mando: la interfaz nombra sus botones y el puntero del ratón se esconde.
# familia: "" si no se sabe todavía cuál es (o no cambió).
func usar_mando(familia: String) -> void:
	if familia != "":
		hud.usar(familia)
	if Input.mouse_mode != Input.MOUSE_MODE_HIDDEN:
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN


func _dejar_el_mando() -> void:
	hud.usar("teclado")
	if Input.mouse_mode == Input.MOUSE_MODE_HIDDEN:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


# La palanca derecha, hasta 1 hacia cada lado. En los logros, recorre el plano. Si no, hacia arriba o
# hacia abajo acerca o aleja la cámara o, con un texto largo abierto, lo desliza; hacia los costados
# la gira, pero de eso se ocupa mando.gd.
func palanca_derecha(v: Vector2, delta: float) -> void:
	if s.is_empty():
		return
	if hud.logros_open():
		hud.recorrer_logros(v * 1100.0 * delta)
	elif absf(v.x) > absf(v.y):
		return
	elif hud.modal_open():
		hud.rodar(v.y * 950.0 * delta)
	elif not hud.talking():
		_zoom_elegido = true
		_zoom_antes = null
		tablero.set_zoom(tablero.cam.zoom * exp(-v.y * 1.3 * delta))


# El botón derecho cancela esté donde esté el puntero, también encima de un panel.
func _input(e: InputEvent) -> void:
	if (e is InputEventMouseMotion and e.relative.length() > 1.5) or (e is InputEventMouseButton and e.pressed) or e is InputEventScreenTouch:
		_dejar_el_mando()
		hud.sin_foco()
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_RIGHT and not s.is_empty():
		atras()
		get_viewport().set_input_as_handled()


# Esc y el botón derecho: cierran lo que esté abierto encima; si no hay nada, cancelan.
func atras() -> void:
	if hud.mapeo_open():
		mando.dejar_de_configurar()
	elif hud.help_open():
		hud.close_help()
	elif hud.logros_open():                                  # primero, la ficha del que se está viendo
		if not hud.cerrar_ficha_de_logro():
			hud.close_logros()
	elif hud.elencos_open() and not hud.asking():
		hud.close_elencos()
	elif hud.goal_open():
		hud.close_goal()
	elif hud.inspecting():
		hud.inspeccionar()
	elif hud.detail_open():
		hud.close_detail()
	elif hud.asking():
		hud.responder(false)
	elif hud.leveling():
		hud.avanzar()
	elif hud.choosing():
		hud.no_elegir()                                 # si no hay con qué salir, hay que elegir
	elif hud.riders_open():
		hud.volver_al_mapa()                                # si no hay mapa que mirar, hay que elegir
	else:
		cancel()


func _unhandled_input(e: InputEvent) -> void:
	if s.is_empty():
		return
	if mando.evento(e):
		get_viewport().set_input_as_handled()
		return
	if e is InputEventKey:
		if e.pressed:
			_dejar_el_mando()
		if e.pressed and not e.echo:
			_tecla(e)
		elif e.pressed and e.echo and e.keycode in [KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT, KEY_W, KEY_A, KEY_S, KEY_D]:
			_tecla(e)
		return
	if e is InputEventScreenTouch:
		if e.pressed:
			_toques[e.index] = e.position
			if _toques.size() == 2:
				var p: Array = _toques.values()
				_pinza = p[0].distance_to(p[1])
				_arrastra = true
		else:
			_toques.erase(e.index)
		return
	if e is InputEventScreenDrag:
		_toques[e.index] = e.position
		if _toques.size() == 2 and not hud.modal_open():
			var p: Array = _toques.values()
			var d: float = p[0].distance_to(p[1])
			if d > _pinza * 1.22:
				zoom(1)
				_pinza = d
			elif d < _pinza * 0.82:
				zoom(-1)
				_pinza = d
		return
	if e is InputEventMagnifyGesture:
		if not hud.modal_open():
			zoom(1 if e.factor > 1 else -1)
		return
	if e is InputEventPanGesture:
		if not hud.modal_open():
			tablero.drag_by(-e.delta.x * 12, -e.delta.y * 12)
		return
	if e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_LEFT:
			if e.pressed:
				if hud.talking():
					hud.avanzar()
					return
				_apretado = true
				_arrastra = _toques.size() >= 2
				_desde = e.position
			elif _apretado:
				_apretado = false
				if not _arrastra and mode != "title":
					_puntero = e.position
					var t: Array = tablero.tile_at_css(e.position.x, e.position.y)
					if mode != "map" and not hud.modal_open() and not hud.talking():
						point_at(t[0], t[1])                # con el dedo no hay cursor que pase antes
					click_tile(t[0], t[1])
		elif e.pressed and not hud.modal_open() and (e.button_index == MOUSE_BUTTON_WHEEL_UP or e.button_index == MOUSE_BUTTON_WHEEL_DOWN):
			zoom(1 if e.button_index == MOUSE_BUTTON_WHEEL_UP else -1)
		return
	if e is InputEventMouseMotion:
		if _apretado and (e.button_mask & MOUSE_BUTTON_MASK_LEFT) == 0:
			_apretado = false
		if not _apretado:
			hover(e.position)
			return
		if _toques.size() >= 2 or mode == "title":
			return
		# un dedo tiembla más que un ratón: hace falta moverlo más para que cuente como arrastre
		if not _arrastra and e.position.distance_to(_desde) > (12.0 if not _toques.is_empty() else 7.0):
			_arrastra = true
		if _arrastra:
			tablero.drag_by(e.relative.x, e.relative.y)


func _tecla(e: InputEventKey) -> void:
	var k := e.keycode
	var acepta := k == KEY_ENTER or k == KEY_KP_ENTER or k == KEY_SPACE
	if k == KEY_ESCAPE:
		atras()
		return
	if hud.talking():
		if acepta:
			hud.avanzar()
		elif (k == KEY_TAB or k == KEY_M) and hud.se_puede_saltar():
			hud.saltar()
		return
	var dir = {KEY_UP: [0, 1], KEY_DOWN: [0, -1], KEY_LEFT: [-1, 0], KEY_RIGHT: [1, 0], KEY_W: [0, 1], KEY_S: [0, -1], KEY_A: [-1, 0], KEY_D: [1, 0]}.get(k)
	if hud.detail_open() and (k == KEY_N or k == KEY_TAB or (dir != null and dir[0] != 0)):      # la ficha del que sigue, o la del anterior
		_otra_ficha(-1 if e.shift_pressed or (dir != null and dir[0] < 0) else 1)
		get_viewport().set_input_as_handled()
		return
	if k == KEY_F and (hud.detail_open() or not hud.modal_open()):   # la ficha de detalle; con ella abierta, recorrer sus datos
		if hud.detail_open():
			hud.inspeccionar()
		else:
			ver_detalle_del_cursor()
		get_viewport().set_input_as_handled()
		return
	if hud.riders_open():                                   # quiénes suben: las flechas recorren, Espacio sube o baja, Enter sale
		if dir != null:
			hud.mover_foco(dir[0], -dir[1])
		elif k == KEY_M or (k == KEY_ENTER or k == KEY_KP_ENTER) and hud.mando == "teclado":
			hud.listos_para_subir()
		elif acepta:                                        # (con el mando se baja hasta el botón, que también sale)
			hud.apretar_foco()
		get_viewport().set_input_as_handled()
		return
	if hud.mapeo_open():                                    # se está configurando el mando: el teclado solo lo cierra o saltea un paso
		if acepta:
			if mando._paso >= mando.PASOS.size():
				mando.dejar_de_configurar()
			else:
				mando.omitir()
		get_viewport().set_input_as_handled()
		return
	if hud.modal_open():
		# con una pantalla abierta, Enter aprieta su botón principal
		if k == KEY_PAGEUP or k == KEY_PAGEDOWN:
			hud.rodar(-200.0 if k == KEY_PAGEUP else 200.0)
		if hud.logros_open() and k in [KEY_Q, KEY_E, KEY_PLUS, KEY_EQUAL, KEY_KP_ADD, KEY_MINUS, KEY_KP_SUBTRACT]:
			hud.acercar_logros(-1 if k in [KEY_Q, KEY_MINUS, KEY_KP_SUBTRACT] else 1)
		if dir != null:
			if hud.inspecting():
				hud.mover_dato(-dir[1])                     # (hacia los costados se pasa de ficha, más arriba)
			elif hud.choosing():
				hud.mover_eleccion(-1 if dir[1] > 0 or dir[0] < 0 else 1, dir[1] != 0)
			elif hud.help_open() or hud.detail_open():
				hud.rodar(-dir[1] * 64.0)
			else:
				hud.mover_foco(dir[0], -dir[1])
		if acepta:
			if hud.apretar_foco():
				pass
			elif hud.help_open():
				hud.close_help()
			elif hud.logros_open():
				hud.abrir_logro()
			elif hud.elencos_open() and not hud.asking():
				hud.close_elencos()
			elif hud.goal_open():
				hud.close_goal()
			elif hud.inspecting():
				pass
			elif hud.detail_open():
				hud.close_detail()
			elif hud.asking():
				hud.responder(true)
			elif hud.choosing():
				hud.elegir_habilidad()
			elif hud.end_open():
				_pedido("onward" if hud.onward_offered() else "again")
			elif hud.title_open():
				_pedido("continue" if hud.continue_offered() else "start")
		get_viewport().set_input_as_handled()
		return
	var flecha = dir
	if k == KEY_N or k == KEY_TAB:                          # la siguiente pieza sin mover; con Mayús, la anterior
		next_unit(-1 if e.shift_pressed else 1)
	elif k == KEY_PLUS or k == KEY_EQUAL or k == KEY_KP_ADD:
		zoom(1)
	elif k == KEY_MINUS or k == KEY_KP_SUBTRACT:
		zoom(-1)
	elif k == KEY_Q:
		girar(-1)
	elif k == KEY_E:
		girar(1)
	elif k == KEY_M:
		_menu_con_tecla()
	elif k == KEY_P and mode in ["idle", "move", "previa"]:
		_pedido("danger")
	elif k == KEY_I:
		hud.toggle_stats()                              # los números de la mini ficha
	elif hud.menu_open():
		# con el menú abierto, las flechas eligen la opción
		if flecha != null:
			hud.mover_menu(-1 if flecha[1] > 0 or flecha[0] < 0 else 1)
		elif acepta:
			hud.elegir_menu()
	elif mode == "forecast" and acepta:
		_confirmar()
	elif k == KEY_C and mode in ["idle", "move"] and _falta_manejar():
		abrir_manejo()
	elif mode == "manejo" and (flecha != null or acepta):
		if acepta:
			_manejar()
		else:
			_mover_manejo(flecha[0], flecha[1])
	elif mode == "espuma" and acepta and _donde_espuma != null:
		_echar_espuma()
	elif mode == "bomba" and acepta and _donde_bomba != null and tablero.hl.cursor == _donde_bomba:
		_lanzar_la_bomba()
	elif flecha != null and mode in ["idle", "move", "target", "forecast", "consola", "espuma", "bomba", "previa"]:
		step_cursor(flecha[0], flecha[1])
	elif acepta and tablero.hl.cursor != null:
		click_tile(tablero.hl.cursor[0], tablero.hl.cursor[1])
	get_viewport().set_input_as_handled()
