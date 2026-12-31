extends SceneTree
# Los elencos guardados (src/core/elenco.gd): con qué tripulación arranca cada capítulo según
# de dónde venga el elenco, y por la interfaz: guardarlo al terminar un capítulo o desde el
# título, usarlo, seguir de un capítulo al otro y borrarlo, sin que la campaña cambie.
#
#   godot --headless --path godot --fixed-fps 60 --script res://tests/elencos.gd

const Game = preload("res://src/core/game.gd")
const Data = preload("res://src/data/data.gd")
const Elenco = preload("res://src/core/elenco.gd")
const Reglas = preload("res://tests/descanso.gd")
const Tunel = preload("res://tests/tunel.gd")

const CAPITULOS := ["nave1", "nave2", "cosecha", "tunel", "nave3", "casco"]
const SEIS := ["greta", "ibarra", "maidana", "nico", "noemi", "quiroga"]
const RIOPLATENSE := ["acá", "vos", "ustedes", "tenés", "podés", "querés", "sabés", "mirá", "andá", "vení", "hacé", "decí", "che", "allá", "sos", "tenéis"]

var main: Node
var fallas := 0
var cuenta := 0
var datos: Array = []


func _initialize() -> void:
	limpiar()
	datos = CAPITULOS.map(func(c): return Data.chapter("chapter_" + c))
	desde_cualquiera_a_cualquiera()
	mas_adelante()
	mas_atras()
	al_despertar()
	el_archivo()
	limpiar()
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	RenderingServer.render_loop_enabled = false        # no dibuja: solo importa la lógica. Necesita --fixed-fps 60
	_correr()


func limpiar() -> void:
	for a in DirAccess.get_files_at("user://"):
		if a.begins_with("elenco") or a.begins_with("cimbel.") or a == "logros.json":
			DirAccess.remove_absolute("user://" + a)


func ok(cond: bool, que: String) -> void:
	cuenta += 1
	print("  %s  %s" % ["bien " if cond else "FALLA", que])
	if not cond:
		fallas += 1


# ---------- las reglas ----------

# Una campaña jugada por las reglas hasta el capítulo k (de 1 a 6): el legado que deja.
# cambia(cap, s): lo que pasa en cada uno antes de terminar.
func campania_hasta(k: int, cambia: Callable = Callable()) -> Dictionary:
	var l = null
	for i in k:
		var s: Dictionary = Game.create_game(datos[i], 3, l)
		for u in s.units:
			if u.team == "enemy": u.alive = false
		if i == 1: Game._despertar(s, [])
		if i == 3:                                            # con los refuerzos llegan quienes dormían
			for def in Game.to_wake(s): s.units.append(Game._make_unit(def, 0))
		if cambia.is_valid(): cambia.call(CAPITULOS[i], s)
		if s.result == null: s.result = "victory"
		l = Data.ints(JSON.parse_string(JSON.stringify(Game.legado(s))))
	return l


# Todos a nivel n, para reconocerlos.
func subir(l: Dictionary, n: int) -> Dictionary:
	for id in l.tripulacion:
		l.tripulacion[id].lvl = n
		l.tripulacion[id].str = 20
	return l


func tripulacion(s: Dictionary) -> Array:
	var out: Array = s.units.filter(func(u): return u.team == "player" and not u.has("cosa") and u.alive).map(func(u): return str(u.id))
	out.sort()
	return out


func entrar(l: Dictionary, n: int) -> Dictionary:
	return Game.create_game(datos[n], 5, Elenco.para(l, n, datos))


func desde_cualquiera_a_cualquiera() -> void:
	for k in range(1, 7):
		var l := subir(campania_hasta(k), 7)
		var antes := JSON.stringify(l)
		for n in 6:
			var s := entrar(l, n)
			var hay := tripulacion(s)
			var normal := tripulacion(Game.create_game(datos[n], 5))
			# Robles llega con los refuerzos del 4: si el elenco ya lo tenía, está desde el 3
			var espera: Array = normal.duplicate()
			if k >= 4 and n >= 2 and not espera.has("robles"):
				espera.append("robles")
				espera.sort()
			ok(hay == espera, "del %d al %d está la tripulación que corresponde: %s" % [k, n + 1, hay])
			ok(SEIS.all(func(id): var u = Game.unit_by_id(s, id); return u.lvl == 7 and u.str == 20 and u.hp == u.maxhp), "y los seis, con lo que habían aprendido")
			s.result = "victory"
			var sigue := Game.legado(s)
			ok(sigue.de == CAPITULOS[n] and sigue.salas.is_empty() and sigue.caidos.filter(func(c): return not c.get("dormido", false)).is_empty(), "y el que sigue arranca de ahí, sin bajas ni salas perdidas")
		ok(JSON.stringify(l) == antes, "usarlo no lo cambia")
	var l := campania_hasta(4)
	ok(Elenco.para(l, 4, datos).hash() == l.hash(), "en el capítulo que sigue al que lo dejó, entra tal cual")


func mas_adelante() -> void:
	# del 1 al 6, sin haber despertado a nadie
	var s := entrar(subir(campania_hasta(1), 6), 5)
	var normal := Game.create_game(datos[5], 1)
	for id in ["clara", "dante", "robles"]:
		var u = Game.unit_by_id(s, id)
		var v = Game.unit_by_id(normal, id)
		ok(u != null and u.lvl == v.lvl and u.str == v.str and u.skills == v.skills, "%s se suma con el nivel de esa altura (%d)" % [id, v.lvl])
	ok(s.despensa == normal.despensa and s.rama == normal.rama, "y la despensa es la de siempre")
	# quien murió no vuelve, y quien quedó dormido tampoco
	var sin_greta := campania_hasta(1, func(_c, e): Game._kill(e, Game.unit_by_id(e, "greta"), [], "combat"))
	s = entrar(sin_greta, 4)
	ok(Game.unit_by_id(s, "greta") == null and Game.murio(s, "greta") and Game.unit_by_id(s, "clara") != null, "sin Greta en el 1, tampoco está en el 5")
	var perdida: Dictionary = Reglas.legado_con([], false, true)
	s = entrar(perdida, 4)
	ok(Game.unit_by_id(s, "clara") == null and Game.unit_by_id(s, "robles") == null and not Game.murio(s, "clara"), "con la sala de relevo perdida, los que duermen siguen dormidos")
	# los suministros eran para el capítulo de al lado
	var del_cinco := campania_hasta(5)
	ok(del_cinco.has("suministros") and Elenco.para(del_cinco, 5, datos).has("suministros") and not Elenco.para(del_cinco, 3, datos).has("suministros"), "los suministros valen solo para el que sigue")


func mas_atras() -> void:
	# una campaña movida: cae Greta en el 1, se pierden dos salas, cae Dante en el 4, Ibarra preso en el 5
	var l := subir(campania_hasta(5, func(c, e):
		if c == "nave1":
			Game._kill(e, Game.unit_by_id(e, "greta"), [], "combat")
			e.result = "retreat"
		if c == "tunel":
			Game._kill(e, Game.unit_by_id(e, "dante"), [], "combat")
			e.result = "retreat"
		if c == "nave3":
			Game.unit_by_id(e, "ibarra")["preso"] = true
			e.decisiones["juicio"] = "preso"), 8)
	l.presos[0].datos.lvl = 8
	ok(l.salas == ["nave1", "tunel"] and l.presos.size() == 1 and not l.tripulacion.has("ibarra") and l.tripulacion.nico.cls == "relevo", "una campaña movida, para probar")
	var s := entrar(l, 5)
	ok(Game.unit_by_id(s, "ibarra").get("preso", false) and Game.unit_by_id(s, "ibarra").lvl == 8, "en el 6 Ibarra sale preso, como en la campaña")
	s = entrar(l, 3)
	ok(Game.unit_by_id(s, "ibarra") != null and not Game.unit_by_id(s, "ibarra").get("preso", false) and Game.unit_by_id(s, "ibarra").lvl == 8, "en el 4 todavía nadie lo encerró, y conserva su nivel")
	ok(s.legado.salas == ["nave1"] and s.legado.perdida and int(s.legado.prestigio) == -1 and not s.legado.has("juicio") and not s.legado.has("intruso"), "ni se había perdido la bodega: %s" % [s.legado.salas])
	ok(Game.unit_by_id(s, "dante") == null and Game.unit_by_id(s, "greta") == null, "los que murieron no vuelven")
	ok(Game.unit_by_id(s, "nico").cls == "relevo" and s.flags.get("relief", false), "y Nico sigue con el soplete")
	s = entrar(l, 1)
	ok(tripulacion(s) == ["ibarra", "maidana", "nico", "noemi", "quiroga"] and s.units.filter(func(u): return u.has("cosa")).size() == 2, "en el 2, Clara y Dante están en sus cápsulas: %s" % [tripulacion(s)])
	s = entrar(l, 0)
	ok(tripulacion(s) == SEIS and not s.legado.perdida and s.legado.salas.is_empty(), "en el 1 están los seis")
	ok(Game.unit_by_id(s, "greta").lvl == 2 and Game.unit_by_id(s, "maidana").lvl == 8, "Greta, como empieza la campaña")
	s = entrar(l, 2)
	s.result = "victory"
	ok(not Game.legado(s).tripulacion.has("greta"), "y lo que sigue se acuerda de quién falta")
	# con Vera en el puesto de Clara
	l = subir(campania_hasta(4, func(c, e): if c == "nave2": Game._kill(e, Game.unit_by_id(e, "clara"), [], "combat")), 5)
	ok(l.tripulacion.vera.cls == "radista", "otra, con Vera en la radio")
	s = entrar(l, 1)
	ok(s.units.filter(func(u): return u.has("cosa")).size() == 2 and not s.legado.tripulacion.has("vera"), "en el 2 Clara todavía duerme, y Vera no tomó ningún puesto")
	s = entrar(l, 2)
	ok(Game.unit_by_id(s, "clara") == null and Game.unit_by_id(s, "vera") == null, "en el 3 Clara ya no está, y Vera sostiene la compuerta")
	s.result = "victory"
	ok(Game.legado(s).tripulacion.vera.lvl == 5, "y al terminar sigue siendo la misma")
	s = entrar(l, 5)
	ok(Game.unit_by_id(s, "vera") != null and Game.unit_by_id(s, "vera").lvl == 5, "en el 6 sale con los demás")


func al_despertar() -> void:
	var l := subir(campania_hasta(4), 9)
	var s := entrar(l, 0)
	ok(s.legado.fichas.has("clara") and s.legado.fichas.has("robles") and not s.legado.tripulacion.has("clara"), "en el 1 duermen, y lo que saben queda guardado")
	s.result = "victory"
	var l1: Dictionary = Data.ints(JSON.parse_string(JSON.stringify(Game.legado(s))))
	s = Game.create_game(datos[1], 5, l1)
	Game._despertar(s, [])
	ok(Game.unit_by_id(s, "clara").lvl == 9 and Game.unit_by_id(s, "dante").str == 20 and Game.unit_by_id(s, "dante").hp == Game.unit_by_id(s, "dante").maxhp, "al despertar en el 2, Clara y Dante lo traen")
	# el ciclo cortado no le saca dos veces lo mismo a quien ya había despertado a medias
	for id in ["clara", "dante"]: l1.fichas[id]["debil"] = id == "clara"
	s = Game.create_game(datos[1], 5, l1)
	Game.decidir(s, datos[1], "deshielo", "corto")
	Game._despertar(s, [])
	ok(Game.unit_by_id(s, "clara").str == 20 and Game.unit_by_id(s, "dante").str == 15 and Game.unit_by_id(s, "dante").debil, "el ciclo cortado se paga una sola vez")
	# y Robles, cuando lo van a buscar en el 4
	s.result = "victory"
	var l2: Dictionary = Game.legado(s)
	ok(l2.tripulacion.clara.lvl == 9 and l2.fichas.robles.lvl == 9, "de ahí en adelante siguen en la tripulación")
	s = Game.create_game(datos[2], 5, l2)
	s.result = "victory"
	s = Game.create_game(datos[3], 5, Game.legado(s))
	ok(Game.unit_by_id(s, "robles") == null and not Game.to_wake(s).is_empty(), "Robles todavía duerme en el 4")
	Game.decidir(s, datos[3], "carro", "")
	Tunel.a_la_sala(s)
	var r = Game.unit_by_id(s, "robles")
	ok(r != null and r.lvl == 9 and r.str == 20, "y llega con lo que sabía")


func el_archivo() -> void:
	ok(Elenco.lista("cimbel").is_empty() and Elenco.por_id(1) == null, "al principio no hay ninguno")
	var l := campania_hasta(3)
	var a = Elenco.guardar("cimbel", l)
	var b = Elenco.guardar("cimbel", campania_hasta(4))
	ok(a.name == "Elenco 1" and b.name == "Elenco 2" and Elenco.lista("cimbel").map(func(e): return e.id) == [2, 1] and Elenco.lista("lastre").is_empty(), "se guardan numerados, y el último va primero")
	ok(JSON.stringify(Elenco.por_id(1).legado) == JSON.stringify(l), "tal como estaban")
	Elenco.borrar(2)
	ok(Elenco.lista("cimbel").size() == 1 and Elenco.guardar("cimbel", l).id == 3, "un número borrado no se repite")
	var g: Array = Elenco.gente(l)
	ok(g.size() == 8 and g[0].id == "quiroga" and g[0].name == "Quiroga" and g[0].lvl >= 1, "quiénes lo forman: %s" % [g.map(func(p): return p.name)])


# ---------- por la interfaz ----------

func cuadros(n: int) -> void:
	for i in n:
		await process_frame


func hasta_que(que: Callable, tope: int = 14000) -> bool:
	for i in tope:
		if que.call():
			return true
		if main.hud.talking() and i % 4 == 0:
			main.hud.saltar()
			main.hud.avanzar()
		if main.hud.riders_open():
			main.hud.listos_para_subir()
		if main.hud.choosing() and i % 4 == 0:
			main.hud.elegir_habilidad(-1)
		await process_frame
	print("  no llegó (quedó en ", main.mode, ")")
	return false


func hasta(modo: String) -> void:
	await hasta_que(func(): return main.mode == modo and not main.hud.talking() and not main.hud.asking())


func textos(n: Node) -> Array:
	var out := []
	for c in n.find_children("*", "", true, false):
		if (c is Label or c is Button) and c.is_visible_in_tree() and c.text != "":
			out.append(c.text)
	return out


func boton(n: Node, texto: String, cual: int = 0) -> Button:
	var lista: Array = n.find_children("*", "Button", true, false).filter(func(b): return b.text == texto and b.is_visible_in_tree())
	return lista[cual] if cual < lista.size() else null


func tecla(k: int) -> void:
	var e := InputEventKey.new()
	e.keycode = k
	e.pressed = true
	main._tecla(e)


func leer(ruta: String) -> String:
	return FileAccess.get_file_as_string(ruta) if FileAccess.file_exists(ruta) else ""


func terminar() -> void:
	main.s.result = "victory"
	main.finish()
	await hasta("over")
	await cuadros(5)


const AVANCE := "user://cimbel.avance.v1.json"

func _correr() -> void:
	await cuadros(5)
	var hud = main.hud
	main.elegir_campania("lastre", false)
	ok(not hud._btn_elencos.visible, "Lastre, con un solo capítulo, no tiene elencos")
	main.elegir_campania("cimbel", false)
	ok(hud._btn_elencos.visible and hud._btn_elencos.text == "Elencos", "Cimbel, sí")
	main._pedido("elencos")
	await cuadros(3)
	var t := textos(hud._elencos)
	ok(hud.elencos_open() and t.has("La campaña") and t.has("En uso") and not t.has("Guardar una copia") and t.any(func(x): return x.contains("Todavía no terminó ningún capítulo")), "sin nada jugado, solo está la campaña: %s" % [t])
	main.atras()
	ok(not hud.elencos_open() and hud.title_open(), "Esc lo cierra")

	# --- al terminar un capítulo ---
	main.elegir_capitulo(0)
	main.new_game(4)
	await hasta("idle")
	Game.unit_by_id(main.s, "nico").lvl = 6
	Game.unit_by_id(main.s, "nico").str = 19
	Game._kill(main.s, Game.unit_by_id(main.s, "maidana"), [], "combat")
	await terminar()
	ok(hud._fin_guarda.visible and not hud._fin_guarda.disabled, "al terminar un capítulo se puede guardar el elenco")
	main._pedido("elenco_guardar_fin")
	await cuadros(3)
	ok(hud._fin_guarda.disabled and hud._fin_guarda.text == "Elenco guardado" and Elenco.lista("cimbel").size() == 1 and Elenco.lista("cimbel")[0].legado.tripulacion.nico.lvl == 6, "y queda guardado con los niveles que tenía")
	main._pedido("title")
	await cuadros(3)

	# --- desde el título, una copia de la campaña ---
	main._pedido("elencos")
	await cuadros(3)
	t = textos(hud._elencos)
	ok(t.has("Elenco 1") and t.has("Usar") and t.has("Borrar") and t.has("Guardar una copia") and t.filter(func(x): return x.begins_with("después de «La sala de popa»")).size() == 2 and t.count("Nv 6") == 2, "el panel muestra los dos, con sus niveles: %s" % [t])
	var caras: int = hud._elencos_caja.find_children("*", "TextureRect", true, false).size()
	ok(caras == 10, "y las caras de los cinco que quedan: %d" % caras)
	boton(hud._elencos, "Guardar una copia").pressed.emit()
	await cuadros(3)
	ok(Elenco.lista("cimbel").size() == 2 and textos(hud._elencos).has("Elenco 2"), "guardar una copia agrega otro")
	boton(hud._elencos, "Borrar").pressed.emit()
	await cuadros(3)
	ok(hud.asking() and hud._preg_txt.text.contains("Elenco 2"), "borrar pide confirmar: %s" % hud._preg_txt.text)
	main.atras()
	await cuadros(3)
	ok(hud.elencos_open() and Elenco.lista("cimbel").size() == 2, "Esc no lo borra, y sigue en el panel")
	boton(hud._elencos, "Borrar").pressed.emit()
	await cuadros(3)
	hud.responder(true)
	await cuadros(5)
	ok(hud.elencos_open() and Elenco.lista("cimbel").size() == 1 and not textos(hud._elencos).has("Elenco 2"), "y confirmado, sí")

	# --- con el mando o el teclado ---
	hud.usar("ps")
	await cuadros(3)
	tecla(KEY_DOWN)
	ok(hud._foco != null and hud._foco.text == "Usar", "abajo pasa a la fila que sigue, en «Usar»: %s" % [hud._foco.text if hud._foco != null else "-"])
	tecla(KEY_LEFT)
	ok(hud._foco.text == "Borrar", "al costado, «Borrar»")
	tecla(KEY_DOWN)
	ok(hud._foco.text == "Cerrar", "y abajo de todo, «Cerrar»")
	tecla(KEY_UP)
	ok(hud._foco.text == "Usar", "y se vuelve")
	var antes := leer(AVANCE)
	tecla(KEY_ENTER)
	await cuadros(5)
	hud.usar("teclado")

	# --- jugar otro capítulo con él ---
	ok(not hud.elencos_open() and main.elenco != null and main.elenco.name == "Elenco 1" and hud._btn_elencos.text == "Elenco 1", "Enter lo elige")
	main.elegir_capitulo(4)
	ok(hud._titulo_nota.text == "Se juega con el Elenco 1. La campaña queda como está.", "el título lo dice: %s" % hud._titulo_nota.text)
	main._pedido("start")
	await hasta("idle")
	ok(main.s.chapter == "nave3" and Game.unit_by_id(main.s, "nico").lvl == 6 and Game.unit_by_id(main.s, "nico").str == 19 and Game.unit_by_id(main.s, "maidana") == null and Game.unit_by_id(main.s, "clara") != null, "el 5 arranca con esa tripulación: %s" % [tripulacion(main.s)])
	ok(leer(AVANCE) == antes and not FileAccess.file_exists("user://cimbel.cap3.v1.json") and FileAccess.file_exists("user://elenco1.cimbel.cap3.v1.json"), "la partida se guarda aparte")
	main.show_title()
	ok(hud.continue_offered(), "y se puede continuar")
	main.usar_elenco(0)
	ok(not hud.continue_offered() and hud._btn_elencos.text == "Elencos", "en la campaña, ese capítulo no está empezado")
	main.usar_elenco(1)
	ok(hud.continue_offered() and main.cap == 4, "y al volver al elenco, sigue ahí")

	# --- terminarlo y seguir ---
	main._pedido("continue")
	await hasta("idle")
	Game.unit_by_id(main.s, "noemi").lvl = 9
	Game._kill(main.s, Game.unit_by_id(main.s, "greta"), [], "combat")
	await terminar()
	ok(leer(AVANCE) == antes, "terminarlo no toca la campaña")
	main._pedido("onward")
	await hasta_que(func(): return main.cap == 5 and main.mode == "busy")
	await hasta("idle")
	ok(Game.unit_by_id(main.s, "noemi").lvl == 9 and Game.unit_by_id(main.s, "greta") == null and Game.unit_by_id(main.s, "nico").cls == "relevo", "el que sigue arranca con lo que quedó")
	main.show_title()
	ok(hud._titulo_nota.text.begins_with("Sigue la partida con el Elenco 1: sin ") and hud._titulo_nota.text.contains("Greta"), "y el título lo dice: %s" % hud._titulo_nota.text)

	# --- volver a empezarlo: hay dos tripulaciones posibles ---
	main._pedido("start")
	await cuadros(5)
	t = textos(hud._elec)
	ok(hud.choosing() and t.has("Con lo que quedó del capítulo anterior") and t.has("Con el Elenco 1, como se guardó"), "pregunta con cuál: %s" % [t])
	hud.elegir_habilidad(1)
	await cuadros(3)
	await hasta("idle")
	ok(Game.unit_by_id(main.s, "greta") != null and Game.unit_by_id(main.s, "noemi").lvl != 9 and Game.unit_by_id(main.s, "nico").lvl == 6, "como se guardó: Greta está")
	ok(Elenco.por_id(1).legado.tripulacion.has("greta"), "el elenco sigue como se guardó")
	main.show_title()

	# --- los seis capítulos arrancan con él ---
	for n in 6:
		main.elegir_capitulo(n)
		main.dejar_legado(1, null)
		main.new_game(4)
		await hasta("idle")
		var quien = Game.unit_by_id(main.s, "nico")
		ok(main.mode == "idle" and quien != null and quien.lvl == 6 and (n == 0) == (Game.unit_by_id(main.s, "maidana") != null), "el %d arranca: %s" % [n + 1, tripulacion(main.s)])
		main.show_title()

	# --- borrarlo ---
	ok(FileAccess.file_exists("user://elenco1.cimbel.casco.v1.json"), "quedaron partidas empezadas")
	main._pedido("elenco_borrar_1")
	await cuadros(3)
	hud.responder(true)
	await cuadros(5)
	hud.close_elencos()
	ok(main.elenco == null and Elenco.lista("cimbel").is_empty() and Array(DirAccess.get_files_at("user://")).filter(func(a): return a.begins_with("elenco1.")).is_empty(), "al borrar el que está en uso se vuelve a la campaña, y se van sus partidas")
	ok(leer(AVANCE) == antes, "que sigue como estaba")
	for x in textos(hud._raiz) + [hud._titulo_nota.text]:
		for w in str(x).to_lower().split(" "):
			if RIOPLATENSE.has(w.rstrip(".,;:?!»").lstrip("«¿¡")): ok(false, "español neutro: %s" % x)

	limpiar()
	print("elencos: %d comprobaciones, %d fallas" % [cuenta, fallas])
	quit(1 if fallas > 0 else 0)
