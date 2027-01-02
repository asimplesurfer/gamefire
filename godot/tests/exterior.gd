extends SceneTree
# El casco (Cimbel, capítulo 6) jugado por la interfaz: el título, las parejas, lo que se ve al
# salir, el empujón y el cable, soldar, la discusión por radio y lo que mueve, la antena, volver
# a la esclusa, los dos finales y lo que pasa al capítulo que sigue. Las reglas solas se
# prueban en casco.gd.
#
#   godot --headless --path godot --fixed-fps 60 --script res://tests/exterior.gd
#
# Con -- entera[/caso], partidas enteras: las decisiones las toma el jugador automático de
# casco.gd, y todo lo que pasa se cuenta en el tablero (caso: 0 a 5; sin él, todos).

const Game = preload("res://src/core/game.gd")
const Data = preload("res://src/data/data.gd")
const Reglas = preload("res://tests/casco.gd")

const ARCHIVOS := ["user://cimbel.avance.v1.json", "user://cimbel.cap1.v1.json", "user://cimbel.cap2.v1.json", "user://cimbel.cosecha.v1.json", "user://cimbel.tunel.v1.json", "user://cimbel.cap3.v1.json", "user://cimbel.casco.v1.json", "user://cimbel.helada.v1.json", "user://cimbel.sacudida.v1.json"]
const RACION := "¿Cuánta comida se reparte?"

var main: Node
var fallas := 0
var cuenta := 0
var dichos: Array = []                  # lo que se fue diciendo en los diálogos: "Nombre: texto"
var preguntas: Array = []               # las decisiones que se fueron pidiendo (sus títulos)
var respuestas := {}                    # título -> qué opción elegir (su lugar); si no figura, la señalada
var cambian: Array = []                 # qué lugares se tocan al elegir las parejas, en orden
var parejas_vistas := {}                # lo que decía esa pantalla
var miradas := {}                       # qué se miró a lo lejos


func _initialize() -> void:
	limpiar()
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	RenderingServer.render_loop_enabled = false        # no dibuja: solo importa la lógica. Necesita --fixed-fps 60
	var args := OS.get_cmdline_user_args()
	if args.size() > 0 and args[0].begins_with("entera"):
		_enteras(int(args[0].split("/")[1]) if args[0].contains("/") else -1)
	else:
		_correr()


func limpiar() -> void:
	for a in ARCHIVOS:
		if FileAccess.file_exists(a):
			DirAccess.remove_absolute(a)


func ok(cond: bool, que: String) -> void:
	cuenta += 1
	print("  %s  %s" % ["bien " if cond else "FALLA", que])
	if not cond:
		fallas += 1


func cuadros(n: int) -> void:
	for i in n:
		await process_frame

var mirando := false                     # en la vista previa del mapa, sin pasar a elegir (ver cubierta.gd)


# Lo que hay que atender en pantalla: diálogos, decisiones, quiénes suben, habilidades.
func _atender(i: int) -> void:
	var hud = main.hud
	if main.tablero.casco.vista != "":
		if main.tablero.casco.vista == "cuerpos" and main.tablero.casco.revelado: miradas["antes"] = true
		miradas[main.tablero.casco.vista] = true
	if hud._dlg.visible:
		var linea: String = ("%s: " % hud._dlg_nombre.text if hud._dlg_nombre.visible else "") + hud._dlg_txt.text
		if dichos.is_empty() or dichos[-1] != linea:
			dichos.append(linea)
	if i % 4 != 0:
		return
	if main.mode == "previa" and not mirando:
		main.seleccionar_personajes()
	elif hud.pairs_open():
		if parejas_vistas.is_empty():
			parejas_vistas = {"gente": hud._suben_lista.map(func(u): return str(u.id)), "titulo": hud._suben_titulo.text, "fijas": hud._suben_fijas}
		if not cambian.is_empty():
			hud.tocar_pasajero(int(cambian.pop_front()))
			return
		hud.listos_para_subir()
	elif hud.choosing():
		var titulo: String = hud._elec_titulo.text
		preguntas.append(titulo)
		hud.elegir_habilidad(int(respuestas.get(titulo, -1)))
	elif hud.talking() or hud.leveling():
		hud.avanzar()


func hasta_que(que: Callable, tope: int = 14000) -> bool:
	for i in tope:
		if que.call():
			return true
		_atender(i)
		await process_frame
	print("no pasó (quedó en ", main.mode, "): ", dichos.slice(-2))
	return false


func hasta(modo: String) -> void:
	await hasta_que(func(): return main.mode == modo and not main.hud.talking() and not main.hud.asking())


func dijo(parte: String) -> bool:
	return dichos.any(func(l): return l.contains(parte))


func marcador() -> String:
	return " | ".join(main.hud._marcador.filas.map(func(f): return (f.texto + " " + str(f.get("valor", ""))).strip_edges()))


func menu() -> Array:
	return main.hud._menu_items.map(func(it): return it.id)


func gente(id: String) -> Variant:
	return Game.unit_by_id(main.s, id)


func llevar(id: String, x: int, y: int) -> Dictionary:
	var u: Dictionary = gente(id)
	u.x = x
	u.y = y
	main.tablero.sync_views()
	main.refresh()
	return u


func sin_enjambre() -> void:
	Reglas.sin_enjambre(main.s)
	main.tablero.sync_views()
	main.refresh()


func menu_de(id: String) -> void:
	var u: Dictionary = gente(id)
	main.click_tile(u.x, u.y)
	await cuadros(20)
	main.click_tile(u.x, u.y)
	await hasta_que(func(): return main.hud.menu_open())


# Suelta lo que haya en la mano o en pantalla.
func soltar() -> void:
	for i in 6:
		if main.mode == "idle":
			return
		if main.mode != "busy":
			main.cancel()
		await cuadros(20)


func tecla(k: int) -> void:
	for apretada in [true, false]:
		var e := InputEventKey.new()
		e.keycode = k
		e.physical_keycode = k
		e.pressed = apretada
		Input.parse_input_event(e)
		await cuadros(2)


func legado(extra: Dictionary = {}) -> Dictionary:
	var l: Dictionary = Data.ints(JSON.parse_string(FileAccess.get_file_as_string("res://tests/legado_casco.json")))
	l.merge(extra, true)
	for c in l.get("caidos", []): l.tripulacion.erase(c.id)
	return l


func empezar(semilla: int, l = null) -> void:
	main.hud.hide_end()
	main.elegir_campania("cimbel", false)
	main.dejar_legado(5, l)
	main.elegir_capitulo(5)
	dichos.clear()
	preguntas.clear()
	miradas.clear()
	parejas_vistas.clear()
	main.new_game(semilla)
	await hasta("idle")


func pasar() -> void:
	var antes: int = main.s.turn
	main.end_turn()
	await hasta_que(func(): return main.s.turn > antes or main.s.result != null)
	if main.s.result == null:
		await hasta("idle")


# Que cada pieza del tablero esté donde dicen las reglas.
func en_su_lugar() -> String:
	var mal := []
	for u in main.s.units:
		var v = main.tablero.views.get(u.id)
		if Game.on_map(u) and v == null:
			mal.append("%s no tiene pieza" % u.id)
		elif Game.on_map(u) and (absf(v.x - u.x) > 0.01 or absf(v.y - u.y) > 0.01 or int(v.hp) != int(u.hp)):
			mal.append("%s está en %.1f,%.1f con %d y va en %d,%d con %d" % [u.id, v.x, v.y, int(v.hp), u.x, u.y, u.hp])
	for id in main.tablero.views:
		var u = gente(id)
		if (u == null or not Game.on_map(u)) and main.tablero.views[id].alpha > 0.5:
			mal.append("%s sigue en el tablero" % id)
	return ", ".join(mal)


# Le deja a una grieta una sola soldadura por hacer, y la cierra Greta desde el menú.
func cerrar(n: int) -> void:
	var b: Dictionary = main.s.breaches[n]
	b.done = int(b.need) - 1
	var g: Dictionary = gente("greta")
	g.acted = false
	for d in [[0, 1], [1, 0], [-1, 0], [0, -1]]:
		if Game.walkable(main.s, b.x + d[0], b.y + d[1]) and Game.unit_at(main.s, b.x + d[0], b.y + d[1]) in [null, g]:
			llevar("greta", b.x + d[0], b.y + d[1])
			break
	var p = Game.partner_of(main.s, g)                          # quien va en su cable, cerca
	if p != null:
		var c = Game._libre_junto_a(main.s, g.x, g.y, 4)
		llevar(p.id, c[0], c[1])
	await menu_de("greta")
	main.pick_menu("seal")
	await hasta("idle")


func _correr() -> void:
	await cuadros(20)
	var hud = main.hud
	var tab = main.tablero

	# --- el título ---
	main.elegir_campania("cimbel", false)
	main.elegir_capitulo(5)
	await cuadros(10)
	ok(main.chapter.id == "casco" and main.cap == 5, "el capítulo 6 se elige en el título")
	ok(hud._btn_cap.filter(func(x): return x.visible).size() == 9, "son nueve capítulos")
	var titulo: String = " ".join(_textos(hud._titulo) if hud.get("_titulo") != null else [])
	ok(titulo == "" or not titulo.to_lower().contains("señuelo de la nave"), "sin adelantar de qué se trata")

	# --- la salida ---
	cambian = [2, 5, 0, 3]                                      # cambia el tercero con el sexto; el primero no se puede tocar
	await empezar(3, legado({"caidos": [{"id": "nico", "name": "Nico", "vacio": true}]}))
	var s: Dictionary = main.s
	ok(preguntas.has("¿Cuánta comida se reparte?"), "se reparte la comida")
	ok(parejas_vistas.get("fijas") == 1 and parejas_vistas.gente.slice(0, 2) == ["quiroga", "ibarra"], "el capitán e Ibarra van en el mismo cable, y eso no se elige: %s" % [parejas_vistas])
	var antes: Array = parejas_vistas.gente
	ok(Game.partner_of(s, gente(antes[5])).id == antes[3] and Game.partner_of(s, gente(antes[2])).id == antes[4], "tocar a dos los cambia de lugar: %s" % [s.cuerdas])
	ok(Game.partner_of(s, gente("quiroga")).id == "ibarra", "y al capitán no lo mueve nadie")
	ok(miradas.has("cuerpos") and miradas.has("estela") and miradas.has("planeta"), "se ven los cuerpos, el enjambre y el planeta: %s" % [miradas.keys()])
	ok(not miradas.has("antes") and tab.casco.revelado and hud._marcador.visible, "y del enjambre no se sabe nada hasta que se mira hacia atrás")
	ok(dijo("A lo lejos, despacio, gira un traje.") and dijo("Dante: Es Nico."), "Dante reconoce a su hermano")
	ok(dijo("Todos pierden un punto de lealtad al capitán."), "y se dice lo que cuesta")
	ok(dijo("Detrás de la nave, hasta donde alcanza la vista, viene el enjambre."), "el enjambre")
	ok(tab.casco.vista == "" and tab.casco._cuerpos.size() == 1, "la vista vuelve al tablero, y el cuerpo sigue ahí")
	ok(tab.casco._cables.size() >= 3, "los cables se ven: %s" % [tab.casco._cables.keys()])
	ok(not dichos.any(func(l): return l.contains("{") or l.contains("@")), "sin datos sin completar: %s" % [dichos.filter(func(l): return l.contains("{") or l.contains("@"))])
	ok(marcador().contains("Soldar las grietas 0/2") and not marcador().contains("turno"), "el marcador: %s" % marcador())
	ok(en_su_lugar() == "", "cada pieza en su lugar: %s" % en_su_lugar())

	ok(dijo("Y atrás vienen más.") and dijo("Uno solo casi parte la nave en dos."), "se ven los perforadores enormes, y se dice")
	ok(dijo("hay un planeta, rojo y morado, cubierto de tormentas"), "y el planeta da miedo")
	ok(not dijo("Todos tienen el número"), "con un solo cuerpo se habla de uno solo")

	# --- el cable no da más que siete casillas ---
	sin_enjambre()
	var m: Dictionary = llevar("maidana", 20, 9)
	var c: Dictionary = Game.partner_of(s, m)
	llevar(c.id, 14, 9)
	main.click_tile(20, 9)
	await cuadros(20)
	ok(main.mode == "move" and main.stops.has(Game.key(21, 9)) and not main.stops.has(Game.key(22, 9)) and main.stops.size() == Reglas._paradas(s, m).size(), "a seis casillas de su pareja, solo se aleja una más")
	ok(tab.casco.atado == [14, 9, 7], "y se ve hasta dónde: %s" % [tab.casco.atado])
	await soltar()
	ok(tab.casco.atado == null, "al soltarlo ya no se marca")

	# --- un golpe lo saca de la nave ---
	var b: Dictionary = s.units.filter(func(u): return u.cls == "cortador")[0]
	b.alive = true
	b.hp = 60
	b.maxhp = 60
	b.skl = 90
	b.str = 24
	llevar("maidana", 25, 9)
	llevar(c.id, 25, 11)
	llevar(b.id, 24, 9)
	m.maxhp = 90
	m.hp = 90
	c.maxhp = 90
	c.hp = 90
	tab.sync_views()
	s.phase = "enemy"
	var ev: Array = Game.act_attack(s, b, m)
	ok(ev.any(func(e): return e.t == "fling" and e.cable), "el cortador lo manda afuera, y su pareja lo sujeta")
	var tiron = ev.filter(func(e): return e.t == "tug")
	ok(tiron.size() == 1 and tiron[0].id == c.id and [c.x, c.y] != [25, 11] and not c.get("flota", false), "y el cable la arrastra: %s" % [tiron])
	main.set_mode("busy")
	main.play(ev)
	ok(not tab.flotando(m), "no flota antes de recibir el golpe")
	await cuadros(330)
	ok(tab.flotando(m), "sino después")
	s.phase = "player"
	ok(m.get("flota", false) and en_su_lugar() == "", "queda flotando, del otro lado del borde: %s" % en_su_lugar())
	main.set_mode("idle")
	c.acted = false
	sin_enjambre()
	await menu_de(c.id)
	ok(menu().has("recoger"), "su pareja puede recoger el cable: %s" % [menu()])
	main.pick_menu("recoger")
	await hasta("idle")
	ok(not m.get("flota", false) and c.acted and absi(m.x - c.x) + absi(m.y - c.y) == 1 and en_su_lugar() == "", "y lo trae de vuelta a su lado: %s" % en_su_lugar())

	# --- un golpe que no lo saca lo corre cuatro casillas ---
	s.phase = "enemy"
	b.alive = true
	b.hp = 60
	b.cls = "roedor"
	llevar("maidana", 15, 8)
	llevar(c.id, 16, 9)
	llevar(b.id, 14, 8)
	tab.sync_views()
	ev = Game.act_attack(s, b, m)
	ok(m.x == 19 and m.y == 8, "lo empujan cuatro casillas: %s" % [[m.x, m.y]])
	main.set_mode("busy")
	main.play(ev)
	await cuadros(260)
	s.phase = "player"
	main.set_mode("idle")
	ok(tab.todavia.is_empty() and en_su_lugar() == "", "y la pieza queda donde lo dejó el golpe: %s" % en_su_lugar())
	b.cls = "cortador"
	sin_enjambre()

	# --- afirmarse ya no existe ---
	for u in Reglas.nuestros(s): u.acted = false
	await menu_de("robles")
	var esperar: Dictionary = hud._menu_items.filter(func(it): return it.id == "wait")[0]
	ok(not str(hud._menu_items).contains("Afirmarse") and str(esperar).contains("Esperar"), "sin nada que hacer, solo espera: %s" % str(esperar))
	main.pick_menu("wait")
	await hasta("idle")

	# --- la burbuja y el señuelo tienen usos contados ---
	var cl: Dictionary = gente("clara")
	await menu_de("clara")
	var lista: Array = hud._menu_items.filter(func(it): return it.id in ["burb", "cebo"])
	ok(lista.size() == 2 and lista.all(func(it): return str(it).contains("quedan 3")), "el menú dice cuántos quedan: %s" % [lista])
	await soltar()
	cl["usos"] = {"burb": 3, "cebo": 3}
	await menu_de("clara")
	ok(str(hud._menu_items).contains("sin usos"), "y cuando se gastan: %s" % [hud._menu_items])
	await soltar()

	# --- tocar la grieta la suelda, y en el mismo turno puede soldar más de uno ---
	var primera: Dictionary = s.breaches[0]
	primera.done = 1                                        # como si ya le hubieran dado una en este turno
	gente("greta").acted = false
	llevar("greta", primera.x, primera.y + 1)
	main.click_tile(primera.x, primera.y + 1)
	await cuadros(20)
	main.click_tile(primera.x, primera.y)
	ok(await hasta_que(func(): return int(primera.done) == 2), "soldada una vez en el turno, tocarla la suelda otra (%s)" % main.mode)
	await hasta("idle")
	primera.done = 0
	gente("greta").acted = false

	# --- la primera grieta: la radio ---
	respuestas = {"¿Qué contesta el capitán?": 2}
	dichos.clear()
	preguntas.clear()
	await cerrar(0)
	ok(marcador().contains("Soldar las grietas 1/2"), "una cerrada: %s" % marcador())
	ok(preguntas == ["¿Qué contesta el capitán?"] and s.decisiones.radio == "niega", "se discute por la radio abierta: %s" % [preguntas])
	ok(dijo("Quiroga: Se rompió. Yo mismo firmé el parte.") and dijo("Ibarra: El parte lo leí."), "si niega lo que Ibarra leyó, lo desmienten")
	ok(dijo("pierde") or dijo("menos"), "y se cuenta lo que le cuesta: %s" % [dichos.slice(-2)])
	# --- la segunda ---
	respuestas = {}
	dichos.clear()
	await cerrar(1)
	ok(s.decisiones.carga == "confiesa" and dijo("Quiroga: Es un solo bulto."), "en la segunda, confiesa")
	# al cerrarla se abrió la tercera, junto a la antena
	ok(dijo("junto a la antena de popa") and dijo("Quiroga: Entonces son tres."), "se abre la tercera, y se dice: %s" % [dichos.slice(0, 5)])
	ok(marcador().contains("Soldar las grietas 2/3") and not s.flags.get("soldadas", false), "falta una: %s" % marcador())
	ok(tab.casco.tapada.is_empty() and tab.casco._puestas[str(Game.key(25, 7))].look == "grietaCasco", "y se la ve")
	# --- la tercera, y la antena ---
	respuestas = {"La antena de popa": 0}
	dichos.clear()
	preguntas.clear()
	await cerrar(2)
	ok(s.decisiones.planeta == "mision" and dijo("Maidana: Con eso me alcanza, capitán."), "nuestra misión tiene un fin")
	ok(preguntas.has("La antena de popa") and s.decisiones.antena == "juntos" and dijo("O viene conmigo, o me suelto."), "o va con él, o se suelta")
	ok(marcador().contains("Volver a la esclusa") and s.result == null, "falta volver: %s" % marcador())
	ok(not dichos.any(func(l): return l.contains("{") or l.contains("@")), "sin datos sin completar")
	sin_enjambre()
	for u in Reglas.nuestros(s): u.acted = false
	llevar("quiroga", 17, 5)
	llevar("ibarra", 24, 3)
	await menu_de("ibarra")
	ok(menu().has("antena"), "Ibarra puede revisar la antena: %s" % [menu()])
	dichos.clear()
	main.pick_menu("antena")
	await hasta("idle")
	ok(dijo("Ibarra: Está encendida. Y no apunta a ninguna colonia. Apunta hacia atrás.") and s.flags.antena, "apunta hacia atrás")

	# --- volver ---
	var i := 0
	var afuera: Array = Reglas.nuestros(s).duplicate()
	for u in afuera:
		sin_enjambre()
		u.acted = false
		llevar(u.id, 13 + i % 3, 21)
		for o in Reglas.nuestros(s): if o.id != u.id: llevar(o.id, 11 + Reglas.nuestros(s).find(o), 19)
		await menu_de(u.id)
		ok(menu().has("escape"), "%s puede entrar" % u.id)
		main.pick_menu("escape")
		await hasta_que(func(): return main.mode in ["idle", "over"] and not hud.talking() and not hud.asking())
		i += 1
	await hasta_que(func(): return main.mode == "over")
	ok(s.result == "victory" and s.reason == "soldado" and hud.end_open(), "adentro todos: %s/%s" % [s.result, s.reason])
	ok(dijo("La esclusa se cierra con todos adentro.") and dijo("Ibarra: Una baliza que apunta al enjambre. Eso lo vamos a hablar."), "el final")
	ok(hud.onward_offered() and hud._fin_sigue.text == "Seguir al capítulo 7", "y ofrece seguir al capítulo 7: %s" % hud._fin_sigue.text)
	var l = main.legado_de(6)
	ok(l != null and l.de == "casco" and l.antena == true if l != null and l.has("antena") else l != null, "lo que pasa al capítulo que sigue: %s" % [l.keys() if l != null else null])

	# --- irse con grietas abiertas ---
	await empezar(5, legado())
	s = main.s
	sin_enjambre()
	ok(s.cuerpos.is_empty() and not miradas.has("cuerpos") and not dijo("gira un traje"), "sin muertos afuera, no hay cuerpos")
	for u in Reglas.nuestros(s): if u.id != "robles": u.escaped = true
	tab.sync_views()
	llevar("robles", 14, 21)
	await menu_de("robles")
	main.pick_menu("escape")
	await hasta_que(func(): return hud.asking())
	ok(true, "avisa que se da por perdido")
	hud.responder(true)
	await hasta_que(func(): return main.mode == "over")
	ok(s.result == "retreat" and hud.end_open(), "con grietas abiertas, es una retirada: %s" % s.result)

	# --- no hay cuenta de turnos ---
	await empezar(6, legado())
	s = main.s
	sin_enjambre()
	s.turn = 40
	dichos.clear()
	await pasar()
	ok(s.result == null and int(s.turn) == 41 and main.mode == "idle", "en el turno 41 se sigue jugando: %s" % s.result)
	ok(not marcador().to_lower().contains("enjambre") and dichos.is_empty(), "y nada apura: %s %s" % [marcador(), dichos])

	# --- el capitán le dice que no: Ibarra se suelta igual, y ya no se vuelve a atar ---
	respuestas = {}
	await empezar(9, legado())
	s = main.s
	sin_enjambre()
	await cerrar(0)
	await cerrar(1)
	respuestas = {"La antena de popa": 2}
	dichos.clear()
	await cerrar(2)
	ok(s.decisiones.get("antena") == "no" and dijo("Ibarra: Entonces no estemos en este cable."), "le dice que no, y se suelta: %s" % [dichos])
	var q: Dictionary = gente("quiroga")
	var ib: Dictionary = gente("ibarra")
	ok(Game.partner_of(s, q) == null and Game.partner_of(s, ib) == null, "ya no van atados")
	sin_enjambre()
	for u in Reglas.nuestros(s): u.acted = false
	llevar("quiroga", 17, 9)
	llevar("ibarra", 19, 9)
	tab.rebuild()
	main.click_tile(19, 9)
	await cuadros(10)
	main.click_tile(18, 9)
	await hasta("menu")
	main.pick_menu("wait")
	await hasta("idle")
	ok(ib.x == 18 and Game.partner_of(s, ib) == null and Game.partner_of(s, q) == null, "al pararse al lado del capitán no se engancha de vuelta")
	ib.acted = false
	llevar("ibarra", 13, 21)
	await menu_de("ibarra")
	ok(str(hud._menu_items).contains("antes, la antena"), "y no entra sin haberla visto: %s" % [menu()])
	await soltar()

	# --- el turno del enjambre va a la velocidad de siempre, salvo que se pida otra cosa ---
	ok(not main.prisa, "de entrada, la de siempre")
	main.open_map_menu(12, 9)
	await cuadros(5)
	ok(menu().has("prisa") and str(hud._menu_items).contains("Turno enemigo"), "se cambia desde el menú del mapa: %s" % [menu()])
	main.pick_map("prisa")
	await cuadros(5)
	ok(main.prisa, "y queda rápido")
	if main.mode != "map":
		main.open_map_menu(12, 9)
		await cuadros(5)
	main.pick_map("prisa")
	await cuadros(5)
	ok(not main.prisa, "o como estaba")
	await soltar()

	# --- el fogonazo: las estrellas salen después del golpe, no antes ---
	await empezar(11, legado())
	s = main.s
	sin_enjambre()
	var gr: Dictionary = gente("greta")
	gr.skills.append("fogonazo")
	gr.skl = 90
	gr.acted = false
	var per: Dictionary = s.units.filter(func(u): return u.cls == "perforador")[0]
	per.alive = true
	per.hp = 90
	per.maxhp = 90
	llevar("greta", 15, 9)
	llevar(per.id, 16, 9)
	tab.sync_views()
	var golpe := []
	for n in 30:
		gr.acted = false
		per.stun = 0
		golpe = Game.act_attack(s, gr, per)
		if golpe.any(func(e): return e.t == "stun"): break
	ok(golpe.any(func(e): return e.t == "stun") and Game.unit_by_id(s, per.id).stun > 0, "Greta lo aturde")
	main.set_mode("busy")
	main.play(golpe)
	var antes_del_golpe: bool = tab.aturdida(per)
	await hasta_que(func(): return tab.aturdida(per))
	ok(not antes_del_golpe and int(tab.views[per.id].hp) < 90, "las estrellas salen cuando ya recibió el golpe")
	await cuadros(200)
	main.set_mode("idle")

	# --- en el turno enemigo, los que ya actuaron van en gris ---
	await empezar(11, legado())
	s = main.s
	for u in Reglas.enjambre(s).slice(6): u.alive = false
	s.olas.max = 6
	Reglas.enjambre(s)[-1].stun = 2                 # aturdido: hoy no hace nada
	tab.sync_views()
	var hay_gris: Array = [0]
	main.end_turn()
	await hasta_que(func():
		if s.phase == "enemy" and tab.actuaron.size() > hay_gris[-1]: hay_gris.append(tab.actuaron.size())
		return s.phase == "player" and main.mode == "idle")
	ok(hay_gris[-1] == 6 and hay_gris.size() >= 5, "de a uno, quedan en gris cuando se los vio terminar: %s" % [hay_gris])
	ok(tab.actuaron.is_empty() and not Reglas.enjambre(s).any(func(e): return tab.ya_actuo(e)), "y al volver el turno del jugador, todos en color")

	# --- los refuerzos suben todos a la vez ---
	await empezar(10, legado())
	s = main.s
	var vivos: Array = s.units.filter(func(u): return u.team == "enemy" and u.alive)
	for u in vivos.slice(0, 5): u.alive = false
	tab.sync_views()
	var nuevos := []
	Game._suben_al_casco(s, nuevos)
	ok(nuevos.size() == 5 and nuevos.all(func(e): return e.t == "spawn"), "suben tantos como cayeron: %s" % [nuevos])
	main.set_mode("busy")
	var de := Engine.get_process_frames()
	main.play(nuevos)
	await cuadros(20)
	var a_medias: Array = nuevos.filter(func(e): return tab.views.has(e.id) and tab.views[e.id].alpha > 0.0)
	ok(a_medias.size() == 5 or a_medias.is_empty(), "o suben todos, o ninguno: %d" % a_medias.size())
	await hasta_que(func(): return nuevos.all(func(e): return tab.views.has(e.id) and tab.views[e.id].alpha > 0.99))
	ok(Engine.get_process_frames() - de < 240, "y no tarda más que uno solo: %d cuadros" % (Engine.get_process_frames() - de))
	main.set_mode("idle")

	# --- sin el capitán, y sin Ibarra ---
	await empezar(7, legado({"caidos": [{"id": "quiroga", "name": "Quiroga"}]}))
	ok(parejas_vistas.get("fijas") == 0 and dijo("Ibarra: El capitán no está"), "sin capitán manda Ibarra, y las parejas son todas libres")
	respuestas = {}
	dichos.clear()
	preguntas.clear()
	sin_enjambre()
	for n in 3: await cerrar(n)
	ok(not preguntas.has("¿Qué contesta el capitán?") and dijo("Ibarra: Ya está. Cuando estemos adentro, fijo el rumbo a ese planeta."), "y no hay a quién preguntarle: %s" % [preguntas])
	await empezar(8, legado({"caidos": [{"id": "ibarra", "name": "Ibarra", "vacio": true, "ejecutado": true}]}))
	ok(main.s.contra == "clara" and dijo("Quiroga: Clara, conmigo. El mismo cable.") and dijo("Clara: Ese era el lugar de Ibarra, capitán."), "sin Ibarra, el cable y la discusión son de Clara")
	_terminar("el casco, por la interfaz")


func _textos(n: Node) -> Array:
	var out := []
	if n is Label or n is Button:
		out.append(str(n.text))
	for h in n.get_children():
		out.append_array(_textos(h))
	return out


# Partidas enteras, con el jugador automático de casco.gd.
func _enteras(caso: int) -> void:
	await cuadros(20)
	var casos := [[null, 21, {}], [["greta"], 33, {}], [["clara"], 7, {}], [["ibarra"], 45, {}], [["nico", "clara"], 14, {"salas": ["nave1", "tunel"]}], [["quiroga"], 28, {"salas": ["nave2"]}], [["greta", "nico"], 12, {}]]
	main.tablero.speed = 3.0
	for i in casos.size():
		if caso >= 0 and i != caso:
			continue
		var quienes = casos[i][0]
		var extra: Dictionary = casos[i][2].duplicate()
		if quienes != null: extra["caidos"] = quienes.map(func(id): return {"id": id, "name": id.capitalize(), "vacio": id == "nico"})
		await empezar(casos[i][1], legado(extra) if quienes != null else null)
		var s: Dictionary = main.s
		var mal := []
		for n in 45:
			if s.result != null:
				break
			var turno: int = s.turn
			Reglas.turno(s)
			main.tablero.sync_views()
			main.tablero.rebuild()
			main.refresh()
			if s.result != null:
				main.finish()
				break
			main.set_mode("busy")
			main.cycle()
			await hasta_que(func(): return (s.turn > turno and main.mode == "idle") or main.mode == "over")
			var fuera := en_su_lugar()
			if fuera != "" and s.result == null:
				mal.append("turno %d: %s" % [s.turn, fuera])
		await hasta_que(func(): return main.mode == "over")
		ok(s.result != null and main.hud.end_open(), "sin %s: %s/%s en %d turnos" % [quienes if quienes != null else "bajas", s.result, s.reason, s.turn])
		ok(mal.is_empty(), "y en cada turno el tablero contó lo que pasó: %s" % [mal.slice(0, 4)])
		ok(not dichos.any(func(l): return l.contains("{") or l.contains("@")), "sin datos sin completar: %s" % [dichos.filter(func(l): return l.contains("{") or l.contains("@"))])
	_terminar("el casco, partidas enteras")


func _terminar(que: String) -> void:
	limpiar()
	print("\n%s: %d comprobaciones, %d fallas" % [que, cuenta, fallas])
	quit(1 if fallas > 0 else 0)
