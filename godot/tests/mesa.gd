extends SceneTree
# La cubierta central (Cimbel, capítulo 5) jugada por la interfaz: el título con sus cinco
# capítulos, la mesa del comedor de retrato a retrato, la comida que se reparte, la consola de
# compuertas (tocándola, desde el menú del mapa y desde el menú de quien se sienta), las
# compuertas a mano, cargar, pasar y dejar una caja, conversar en la mesa, la llegada al
# pasillo de servicio en el turno 3, lo que Greta decide al ver la tarjeta, registrar una
# terminal, la retirada, el cambio de guardia y el final; y, con la tarjeta anulada, lo que
# el capitán hace con quien se la llevó. Las reglas solas se prueban en descanso.gd.
#
#   godot --headless --path godot --fixed-fps 60 --script res://tests/mesa.gd

const Game = preload("res://src/core/game.gd")
const Data = preload("res://src/data/data.gd")
const Reglas = preload("res://tests/descanso.gd")

const ARCHIVOS := ["user://cimbel.avance.v1.json", "user://cimbel.cap1.v1.json", "user://cimbel.cap2.v1.json", "user://cimbel.cosecha.v1.json", "user://cimbel.cap3.v1.json"]
const TARJETA := "La tarjeta del capitán se usó donde el capitán no está"
const RACION := "¿Cuánta comida se reparte?"
const JUICIO := "¿Qué hace el capitán con quien le robó la tarjeta?"

var main: Node
var fallas := 0
var cuenta := 0
var dichos: Array = []                  # lo que se fue diciendo en los diálogos: "Nombre: texto"
var preguntas: Array = []               # las decisiones que se fueron pidiendo (sus títulos)
var respuestas := {}                    # título -> qué opción elegir (su lugar); si no figura, la señalada
var ofrecido := {}                      # título -> los textos del panel de esa decisión


func _initialize() -> void:
	limpiar()
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	RenderingServer.render_loop_enabled = false        # no dibuja: solo importa la lógica. Necesita --fixed-fps 60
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


func _anotar() -> void:
	var hud = main.hud
	if not hud._dlg.visible:
		return
	var linea: String = ("%s: " % hud._dlg_nombre.text if hud._dlg_nombre.visible else "") + hud._dlg_txt.text
	if dichos.is_empty() or dichos[dichos.size() - 1] != linea:
		dichos.append(linea)


# espera a que el juego quede en un modo, pasando los diálogos (y anotándolos)
func hasta(modo: String, tope: int = 14000) -> void:
	for i in tope:
		_anotar()
		if main.mode == modo and not main.hud.talking() and not main.hud.asking():
			return
		if main.hud.talking() and i % 4 == 0:
			main.hud.avanzar()
		if main.hud.choosing() and i % 4 == 0:
			_elegir()
		await process_frame
	print("no llegó al modo ", modo, " (quedó en ", main.mode, ")")


func _elegir() -> void:
	var titulo: String = main.hud._elec_titulo.text
	preguntas.append(titulo)
	ofrecido[titulo] = _textos(main.hud._elec_caja)
	main.hud.elegir_habilidad(int(respuestas.get(titulo, -1)))


func hasta_que(que: Callable, tope: int = 6000) -> bool:
	for i in tope:
		_anotar()
		if que.call():
			return true
		if main.hud.talking() and i % 4 == 0:
			main.hud.avanzar()
		if main.hud.choosing() and i % 4 == 0:
			_elegir()
		await process_frame
	return false


func dijo(parte: String) -> bool:
	return dichos.any(func(l): return l.contains(parte))


func marcador() -> String:
	return " | ".join(main.hud._marcador.filas.map(func(f): return (f.texto + " " + str(f.get("valor", ""))).strip_edges()))


# El otro: el de quien anda por el pasillo de servicio. Vacío si no está a la vista.
func marcador_dos() -> String:
	return " | ".join(main.hud._marcador_dos.filas.map(func(f): return (f.texto + " " + str(f.get("valor", ""))).strip_edges())) if main.hud._marcador_dos.visible else ""


func cabecera() -> Array:
	return _textos(main.hud._menu_cab)


func menu() -> Array:
	return main.hud._menu_items.map(func(it): return it.id)


func rotulo(id: String) -> String:
	for it in main.hud._menu_items:
		if it.id == id:
			return it.texto
	return ""


func llevar(id: String, x: int, y: int) -> Dictionary:
	var u: Dictionary = Game.unit_by_id(main.s, id)
	u.x = x
	u.y = y
	main.tablero.sync_views()
	main.refresh()
	return u


func sin_enjambre() -> void:
	for u in main.s.units:
		if u.team == "enemy":
			u.alive = false
	main.tablero.sync_views()
	main.refresh()


# Pasa el turno sin que el enjambre moleste, hasta que empieza el turno n.
func al_turno(n: int) -> void:
	while main.s.turn < n and main.s.result == null:
		var antes: int = main.s.turn
		sin_enjambre()
		main.end_turn()
		await hasta_que(func(): return main.s.turn > antes or main.s.result != null)
		await hasta("idle")
	sin_enjambre()


# Elige una pieza y abre su menú en la casilla donde está.
func menu_de(id: String) -> void:
	var u: Dictionary = Game.unit_by_id(main.s, id)
	main.click_tile(u.x, u.y)
	await cuadros(20)
	main.click_tile(u.x, u.y)
	await hasta_que(func(): return main.hud.menu_open())


# Con el menú abierto de quien lleva una caja: tocar a un bicho que tiene al lado tampoco lo
# ataca. Deja el menú abierto otra vez.
func _con_la_caja_no_pega() -> void:
	var u: Dictionary = main.sel
	var bicho = null
	for o in main.s.units:
		if o.team == "enemy": bicho = o
	var antes := [bicho.x, bicho.y, bicho.alive, bicho.hp]
	for d in [[1, 0], [0, 1], [-1, 0], [0, -1]]:
		if Game.walkable(main.s, u.x + d[0], u.y + d[1]) and Game.unit_at(main.s, u.x + d[0], u.y + d[1]) == null:
			bicho.x = u.x + d[0]
			bicho.y = u.y + d[1]
			break
	bicho.alive = true
	bicho.hp = bicho.maxhp
	main.tablero.sync_views()
	main.undo_move()                                        # del menú se vuelve a elegir adónde ir
	await hasta("move")
	main.click_tile(bicho.x, bicho.y)
	await cuadros(30)
	ok(main.mode == "idle" and bicho.hp == bicho.maxhp and not u.acted, "con la caja en brazos, tocar a un bicho no lo ataca (%s)" % main.mode)
	bicho.x = antes[0]
	bicho.y = antes[1]
	bicho.alive = antes[2]
	bicho.hp = antes[3]
	main.tablero.sync_views()
	await menu_de(u.id)


# Una partida nueva del capítulo 5, ya pasada la mesa y sin enjambre suelto.
func empezar(semilla: int, legado = null) -> void:
	main.hud.hide_end()
	main.elegir_campania("cimbel", false)
	main.dejar_legado(4, legado)
	main.elegir_capitulo(4)
	dichos.clear()
	preguntas.clear()
	main.new_game(semilla)
	await hasta("idle")
	sin_enjambre()


func _correr() -> void:
	await cuadros(20)
	var hud = main.hud
	var tab = main.tablero

	# --- el título: la campaña tiene cinco capítulos ---
	main.elegir_campania("cimbel", false)
	await cuadros(5)
	ok(hud._fila_caps.visible and range(5).all(func(i): return hud._btn_cap[i].visible), "el título ofrece los cinco capítulos de Cimbel")
	ok(hud._btn_cap[2].text == "3 · La última cosecha" and hud._btn_cap[3].text == "4 · La garganta" and hud._btn_cap[4].text == "5 · Puertas adentro", "cada ficha dice su número y cuál es: %s, %s" % [hud._btn_cap[3].text, hud._btn_cap[4].text])
	main._pedido("cap_4")
	await cuadros(5)
	ok(main.cap == 4 and main.chapter.id == "nave3" and main.s.get("kind") == "descanso", "elegir el capítulo 5 carga la cubierta central")
	ok(hud._titulo_ante.text == "CAPÍTULO 5" and hud._titulo_sub.text == "Puertas adentro" and hud._titulo_txt.text.contains("Turno franco"), "con su título")
	ok(hud._titulo_nota.visible and hud._titulo_nota.text.contains("tripulación entera"), "y avisa que va sin partida anterior: %s" % hud._titulo_nota.text)

	# --- la mesa, con la tripulación entera ---
	dichos.clear()
	main.new_game(7)
	await hasta_que(func(): return hud.talking() and hud._dlg_txt.text.begins_with("Comedor de la cubierta central"))
	ok(hud.telon_open() and hud._telon_lugar.text == "Comedor", "la mesa va de retrato a retrato, con el telón bajo: %s" % hud._telon_lugar.text)
	await hasta_que(func(): return hud.talking() and hud._dlg_txt.text.begins_with("La cubierta central. El comedor está cerrado."))
	await cuadros(40)
	ok(not hud.telon_open() and tab.ocultos.has("enemy"), "después se levanta el telón sobre la cubierta, sin el enjambre a la vista")
	await hasta("idle")
	var s: Dictionary = main.s
	ok(dijo("Maidana: Sopa de sobre. Y la mesa completa.") and dijo("Nico: ¿Siempre se come así después de pelear?"), "sin bajas, la mesa está completa: %s" % [dichos.slice(0, 3)])
	ok(dijo("Greta: La sala trasera sellada y la de relevo en pie.") and dijo("Quiroga: Turno franco hasta el cambio de guardia."), "con la nave entera, el turno franco dura lo que tiene que durar")
	ok(dijo("Greta: El comedor y los depósitos están en cierre de emergencia desde el abordaje. Los cortes de los dos pasillos largos quedaron abiertos, y por ahí corren. Desde esta consola abro y cierro dos por turno."), "Greta explica la consola")
	ok(dijo("Ibarra: Con permiso, capitán. Voy a revisar las guardias de proa.") and dijo("Quiroga: No tarde, Ibarra.") and dichos.has("Ibarra se levanta de la mesa y sale del comedor."), "e Ibarra se levanta de la mesa")
	ok(preguntas == [RACION] and ofrecido[RACION].has("Ración entera") and ofrecido[RACION].has("Media ración") and ofrecido[RACION].has("Nada"), "Vera pregunta cuánta comida se reparte: %s" % [ofrecido.get(RACION)])
	ok(dijo("Vera: Cuatro cajas de comida: es lo que queda en la despensa.") and dijo("Vera: Media ración. Alcanza para estar de pie.") and s.racion == "media" and int(s.despensa) == 3, "y la media ración, que es la señalada, gasta una caja")
	ok(not dichos.any(func(l): return l.contains("{")), "no queda ningún dato sin completar")
	ok(tab.ocultos.is_empty(), "terminada la escena, el enjambre ya no se esconde por la escena")
	var gente: Array = s.units.filter(func(u): return u.team == "player")
	ok(gente.size() == 9 and gente.filter(func(u): return Game.on_map(u)).size() == 8 and not Game.on_map(Game.unit_by_id(s, "ibarra")), "sin partida anterior son nueve, con Robles, y ocho a la mesa: falta Ibarra")
	ok(gente.filter(func(u): return Game.on_map(u)).all(func(u): return Game.in_mess(s, u.x, u.y)), "todos arrancan en el comedor")
	var m := marcador()
	ok(m == "Llevar suministros al comedor 0/8 | Terminar con las compuertas cerradas 4 abiertas | El turno franco termina en 20 turnos", "el objetivo es lo que cuenta al terminar, y nada más: %s" % m)
	ok(marcador_dos() == "" and hud._marcador.titulo == "OBJETIVO", "y del pasillo de servicio todavía no dice nada")
	ok(not dichos.any(func(l): return l.contains("babor y a popa")) and dijo("nadie sabe en qué depósito quedó cada cosa"), "nadie dice dónde está cada cosa")
	ok(hud._aviso.visible and hud._aviso_txt.text.contains("comedor") and hud._aviso_txt.text.contains("consola"), "el primer turno explica qué hacer: %s" % hud._aviso_txt.text)
	ok(tab._pen_tex != null and tab._luces_fijas().any(func(l): return l[3] == tab.PEN_MESA), "la cubierta está en penumbra, con la luz tibia de la mesa")
	ok(tab._cajas.size() == 8, "y las ocho cajas están en sus depósitos")
	var mira: Vector2i = main._centro_de_arranque()
	var tope: Dictionary = tab.bounds()                      # lo que deja la pantalla: sin ventana es más chica
	ok(mira == Vector2i(13, 6) and absf(tab.cam.x - clampf(13.5, tope.min_x, tope.max_x)) < 0.6 and absf(tab.cam.z - clampf(6.5, tope.min_z, tope.max_z)) < 0.6, "la cámara arranca sobre el medio del comedor: %s, (%.1f, %.1f)" % [mira, tab.cam.x, tab.cam.z])

	# --- la niebla: detrás de una compuerta cerrada no se ve nada ---
	var sueltos: Array = s.units.filter(func(u): return u.team == "enemy" and Game.on_map(u))
	await cuadros(5)
	ok(sueltos.size() > 11 and not sueltos.any(func(u): return tab.views[u.id].cuerpo.visible or tab.views[u.id].ficha.visible), "el enjambre está, y en el tablero no se ve ninguno")
	ok(not s.cajas.any(func(k): return tab._cajas[k.id].visible), "ni las cajas de los depósitos")
	ok(tab.filas() == 13 and tab.bounds().max_z < 13.5, "el pasillo de servicio ni se dibuja, y la cámara no llega hasta ahí: %.1f" % tab.bounds().max_z)
	var cual: Dictionary = sueltos.filter(func(u): return u.y < 3 and u.x > 10 and u.x < 16)[0]
	main.click_tile(cual.x, cual.y)
	await cuadros(10)
	ok(hud.shown == null and main.mode == "map", "tocar donde hay uno escondido no lo delata: es una casilla más")
	main.cancel()
	await cuadros(10)
	main.click_tile(17, 5)
	await cuadros(10)
	ok(tab.hl.puertas != null and tab.hl.puertas.has([13, 3, false]) and tab.hl.puertas.has([10, 1, true]) and not tab.hl.puertas.any(func(d): return int(d[1]) >= 13), "la consola marca cada compuerta, abierta o cerrada, y nada del pasillo de servicio")
	main.click_tile(13, 3)
	await hasta_que(func(): return Game.door_by_id(s, "comedorPopa").open)
	await hasta_que(func(): return main.mode == "consola")
	await cuadros(40)
	ok(tab.views[cual.id].cuerpo.visible and tab.views[cual.id].ver == 1.0, "al abrir la compuerta aparece lo que había en el pasillo")
	ok(not marcador().contains("vista") and not marcador().contains("njambre"), "y el objetivo no lo cuenta: %s" % marcador())
	ok(not sueltos.any(func(u): return u.y >= 10 and tab.views[u.id].cuerpo.visible) and not s.cajas.any(func(k): return tab._cajas[k.id].visible), "el pasillo de proa y los depósitos siguen tapados")
	main.click_tile(13, 3)
	await hasta_que(func(): return not Game.door_by_id(s, "comedorPopa").open)
	await hasta("idle")
	await cuadros(40)
	ok(not sueltos.any(func(u): return tab.views[u.id].cuerpo.visible) and tab.hl.puertas == null, "al cerrarla se vuelve a tapar: %s" % marcador())
	await empezar(7)
	s = main.s
	gente = s.units.filter(func(u): return u.team == "player")
	sin_enjambre()

	# --- la consola: se la toca y después se toca una compuerta ---
	main.click_tile(17, 5)
	await cuadros(10)
	ok(main.mode == "consola" and tab.hl.targets != null and tab.hl.targets.has([18, 6]) and tab.hl.targets.has([6, 3]) and tab.hl.targets.has([7, 3]) and tab.hl.targets.has([10, 1]), "al tocar la consola quedan resaltadas las compuertas de la cubierta")
	ok(not tab.hl.targets.has([2, 16]), "las del pasillo de servicio no: están cerradas por orden del capitán")
	ok(hud._aviso_txt.text.contains("Greta") and hud._aviso_txt.text.contains("quedan 2 órdenes"), "y dice cuántas órdenes quedan: %s" % hud._aviso_txt.text)
	main.click_tile(18, 6)
	await hasta_que(func(): return Game.door_by_id(s, "comedorEstribor").open)
	await hasta_que(func(): return main.mode == "consola")
	ok(s.tiles[6][18] == "J" and Game.unit_by_id(s, "greta").acted and str(s.console.op) == "greta", "la compuerta de estribor se abre, y Greta ya no hace otra cosa este turno")
	ok(main.mode == "consola" and hud._aviso_txt.text.contains("queda 1 orden"), "con una orden por dar, la consola sigue abierta: %s" % hud._aviso_txt.text)
	main.cancel()
	await cuadros(10)
	ok(main.mode == "idle" and tab.hl.targets == null, "Cancelar sale de la consola")
	m = marcador()
	ok(m.contains("cerradas 5 abiertas") and not m.contains("consola"), "el marcador lo cuenta: %s" % m)
	var guardada = main.load_save()
	ok(guardada != null and Game.door_by_id(guardada, "comedorEstribor").open and int(guardada.console.used) == 1, "y la partida queda guardada con la compuerta abierta")
	# desde el menú del mapa
	main.click_tile(20, 6)
	await hasta_que(func(): return hud.menu_open())
	ok(main.mode == "map" and menu().has("consola") and rotulo("consola") == "Compuertas", "el menú del mapa ofrece la consola mientras le queden órdenes: %s" % [menu()])
	ok(cabecera().has("Cambio de guardia: en 20 turnos") and cabecera().has("Cajas en el comedor: 0 de 8"), "y su cabecera dice cuánto queda de descanso: %s" % [cabecera()])
	main.pick_map("consola")
	await cuadros(10)
	ok(main.mode == "consola", "y la abre")
	main.cancel()
	await cuadros(10)
	# con la tecla de lo que falta mover: después de la última pieza, la consola
	var faltan: Array = Game.pending_units(s, "player")
	for i in faltan.size() + 1:
		main.next_unit(1)
		await cuadros(4)
	ok(main.mode == "consola" and main.sel == null and tab.hl.targets != null and tab.hl.targets.has([21, 2]), "R2, después de la última pieza, abre la consola con sus compuertas")
	ok(tab.hl.cursor != null and tab.hl.targets.has([int(tab.hl.cursor[0]), int(tab.hl.cursor[1])]), "con el cursor en una de ellas: %s" % [tab.hl.cursor])
	await cuadros(60)
	ok(tab.hl.targets.all(func(t):
		var p: Vector3 = tab.project(t[0] + 0.5, 0.0, t[1] + 0.5)
		return p.x > 0 and p.x < tab._css.x and p.y > 0 and p.y < tab._css.y), "y todas a la vista")
	main.next_unit(1)
	await cuadros(4)
	ok(main.mode == "move" and main.sel != null and main.sel.id == faltan[0].id, "otra vez, la primera pieza")
	main.next_unit(-1)
	await cuadros(4)
	ok(main.mode == "consola", "y hacia atrás, de nuevo la consola")
	var otras := faltan.map(func(u): return u.acted)
	for u in faltan: u.acted = true
	var donde: Array = tab.hl.cursor
	main.next_unit(1)
	ok(main.mode == "consola" and tab.hl.cursor != donde and tab.hl.targets.has([int(tab.hl.cursor[0]), int(tab.hl.cursor[1])]), "si solo falta la consola, pasa de compuerta en compuerta")
	main.cancel()
	await cuadros(6)
	main.next_unit(1)
	ok(main.mode == "consola", "y con todas las piezas movidas, R2 va derecho a la consola")
	for i in faltan.size(): faltan[i].acted = otras[i]
	main.click_tile(21, 2)
	await hasta_que(func(): return Game.door_by_id(s, "enfermeria").open)
	await hasta("idle")
	ok(s.tiles[2][21] == "J" and Game.orders_left(s) == 0 and main.mode == "idle", "con la segunda orden se abre la enfermería y la consola se cierra sola")
	main.click_tile(17, 5)
	await hasta_que(func(): return hud.menu_open())
	ok(main.mode == "map" and not menu().has("consola"), "sin órdenes, tocar la consola abre el menú del mapa, que ya no la ofrece")
	main.cancel()
	await cuadros(10)

	# --- cargar una caja: quien la lleva no pelea ---
	llevar("nico", 24, 2)
	main.click_tile(24, 2)
	await cuadros(20)
	main.click_tile(25, 2)
	await hasta_que(func(): return hud.menu_open())
	ok(menu().has("cargar") and rotulo("cargar") == "Cargar: botiquín", "parado sobre una caja, el menú ofrece cargarla: %s" % [hud._menu_items.map(func(it): return it.texto)])
	main.pick_menu("cargar")
	await hasta("idle")
	var nico: Dictionary = Game.unit_by_id(s, "nico")
	var caja = Game.crate_of(s, nico)
	ok(caja != null and str(caja.tipo) == "botiquin" and nico.acted, "Nico carga el botiquín, y eso le gasta el turno")

	# --- una compuerta a mano, desde al lado ---
	llevar("noemi", 13, 4)
	await menu_de("noemi")
	ok(menu().has("puerta") and rotulo("puerta") == "Abrir la compuerta", "al lado de una compuerta, cualquiera puede abrirla a mano: %s" % [hud._menu_items.map(func(it): return it.texto)])
	main.pick_menu("puerta")
	await hasta_que(func(): return Game.door_by_id(s, "comedorPopa").open)
	await hasta("idle")
	ok(s.tiles[3][13] == "J" and Game.unit_by_id(s, "noemi").acted, "Noemí abre la del comedor a popa")
	# con una pieza en la mano, tocar la compuerta la mueve desde donde alcance
	main.click_tile(10, 7)
	await cuadros(20)
	ok(main.mode == "move" and main.sel.id == "maidana", "Maidana elegido")
	main.click_tile(13, 9)
	await hasta_que(func(): return Game.door_by_id(s, "comedorProa").open)
	await hasta("idle")
	var maidana: Dictionary = Game.unit_by_id(s, "maidana")
	ok(s.tiles[9][13] == "J" and maidana.x == 13 and maidana.y == 8 and maidana.acted, "al tocar la compuerta de proa va hasta al lado y la abre")
	ok(marcador().contains("cerradas 8 abiertas"), "van ocho abiertas, con los cuatro cortes: %s" % marcador())

	# --- conversar en la mesa ---
	await menu_de("quiroga")
	ok(menu().has("charla") and not menu().has("cargar"), "sentado a la mesa, el capitán puede conversar: %s" % [menu()])
	var con_quien: Array = Game.commands_at(s, Game.unit_by_id(s, "quiroga")).charla.map(func(c): return str(c.con.id))
	ok(con_quien.has("clara") and not con_quien.has("maidana") and not con_quien.has("nico"), "con quien siga sentado: %s" % [con_quien])
	ok(tab.habla.get("clara", false) and tab.habla.has("maidana") and not tab.habla.maidana and not tab.habla.has("greta"), "un globo sobre cada persona con quien le queda algo por conversar: encendido si puede ser ahora, apagado si no: %s" % [tab.habla])
	main.cancel()
	await cuadros(10)
	main.cancel()
	await cuadros(10)
	ok(tab.habla.is_empty(), "sin nadie elegido no hay globos")
	llevar("robles" if Game.unit_by_id(s, "robles") != null else "clara", 9, 8)
	var parada: Dictionary = Game.unit_at(s, 9, 8)
	await menu_de(str(parada.id))
	var gris = hud._menu_items.filter(func(i): return i.id == "charla")
	ok(gris.size() == 1 and gris[0].boton.gris and gris[0].nota == "ambos en la mesa", "de pie, conversar está en el menú, en gris, y dice qué falta: %s" % [menu()])
	main.pick_menu("charla")
	await cuadros(10)
	ok(main.mode == "menu" and hud.menu_open() and hud._aviso_txt.text.contains("ambos tienen que estar en la mesa"), "elegirlo solo lo explica: %s" % hud._aviso_txt.text)
	main.cancel()
	await cuadros(10)
	main.cancel()
	await cuadros(10)
	var silla: Array = []
	for y in range(s.h):
		for x in range(s.w):
			if s.tiles[y][x] == "l" and Game.unit_at(s, x, y) == null and silla.is_empty():
				silla = [x, y]
	llevar(str(parada.id), silla[0], silla[1])
	await menu_de("quiroga")
	dichos.clear()
	main.pick_menu("charla")
	if main.mode == "target":
		ok(tab.hl.tinte != null and tab.hl.targets.size() >= 1, "al elegir con quién, la casilla de cada uno se pinta entera")
		var clara: Dictionary = Game.unit_by_id(s, "clara")
		main.click_tile(clara.x, clara.y)
	await hasta_que(func(): return s.mesa.any(func(c): return c.id == "clara_capitan" and c.hecha))
	await hasta("idle")
	ok(not dichos.is_empty() and dichos.any(func(l): return l.begins_with("Clara:")) and dichos.any(func(l): return l.begins_with("Quiroga:")), "la conversación se dice entera: %s" % [dichos.slice(0, 2)])
	ok(Game.unit_by_id(s, "quiroga").acted and not Game.unit_by_id(s, "clara").acted, "y le gasta el turno solo a quien la empezó")
	ok(not dichos.any(func(l): return l.contains("{")), "sin datos sin completar")
	# Clara sigue libre, y le habla a Noemí, que ya abrió una compuerta
	silla = []
	for y in range(s.h):
		for x in range(s.w):
			if s.tiles[y][x] == "l" and Game.unit_at(s, x, y) == null and silla.is_empty():
				silla = [x, y]
	llevar("noemi", silla[0], silla[1])
	await menu_de("clara")
	ok(Game.unit_by_id(s, "noemi").acted and tab.habla.get("noemi", false) and not tab.habla.has("quiroga"), "a quien ya actuó también se le puede hablar, y el globo está encendido: %s" % [tab.habla])
	dichos.clear()
	main.pick_menu("charla")
	await cuadros(5)
	if main.mode == "target":
		main.click_tile(silla[0], silla[1])
	await hasta_que(func(): return s.mesa.any(func(c): return c.id == "clara_noemi" and c.hecha))
	await hasta("idle")
	ok(s.turn == 1 and Game.unit_by_id(s, "clara").acted and dichos.any(func(l): return l.begins_with("Noemí:")), "Clara tiene su segunda conversación del turno: %s" % [dichos.slice(0, 1)])

	# --- turno 2: dejar la caja en el comedor, pasarla de mano en mano ---
	await al_turno(2)
	ok(s.turn == 2 and marcador().contains("termina en 19 turnos") and Game.orders_left(s) == 2, "en el turno 2 la consola vuelve a tener sus órdenes: %s" % marcador())
	llevar("nico", 9, 8)
	main.click_tile(9, 8)
	await cuadros(20)
	main.click_tile(9, 8)
	await hasta_que(func(): return hud.menu_open())
	ok(menu().has("soltar") and rotulo("soltar") == "Dejar la caja en el comedor" and not menu().has("attack") and not menu().has("cargar"), "con la caja en el comedor, el menú ofrece dejarla: %s" % [hud._menu_items.map(func(it): return it.texto)])
	ok(cabecera().any(func(x): return x.contains("Lleva una caja")), "y recuerda que quien carga no pelea: %s" % [cabecera()])
	await _con_la_caja_no_pega()
	main.pick_menu("soltar")
	await hasta("idle")
	ok(Game.crate_of(s, nico) == null and Game.supplies_total(s) == 1 and int(Game.supplies(s).get("botiquin", 0)) == 1, "la caja queda en el comedor y cuenta")
	ok(marcador().contains("suministros al comedor 1/8"), "el marcador la suma: %s" % marcador())
	# Dante trae raciones y se las pasa a Clara
	var dante: Dictionary = llevar("dante", 1, 1)
	Game.act_carry(s, dante, Game.crate_at(s, 1, 1))
	dante.acted = false
	llevar("dante", 11, 8)
	llevar("clara", 12, 8)
	await menu_de("dante")
	ok(menu().has("pasar") and menu().has("soltar"), "con un compañero al lado, también puede pasarle la caja: %s" % [menu()])
	main.pick_menu("pasar")
	if main.mode == "target":
		main.click_tile(12, 8)
	await hasta_que(func(): return Game.crate_of(s, Game.unit_by_id(s, "clara")) != null)
	await hasta("idle")
	ok(Game.crate_of(s, dante) == null and str(Game.crate_of(s, Game.unit_by_id(s, "clara")).tipo) == "raciones", "la caja de raciones pasa a Clara")
	ok(Game.supplies_total(s) == 2 and marcador().contains("suministros al comedor 2/8"), "en brazos de alguien parado en el comedor ya cuenta: %s" % marcador())

	# --- turno 3: alguien usa la tarjeta del capitán ---
	respuestas[TARJETA] = 0                                 # callar
	dichos.clear()
	preguntas.clear()
	llevar("greta", 16, 5)
	sin_enjambre()
	main.end_turn()
	await hasta_que(func(): return s.turn >= 3 and s.flags.get("llego", false))
	await hasta("idle")
	var ibarra: Dictionary = Game.unit_by_id(s, "ibarra")
	ok(Game.on_map(ibarra) and ibarra.x == 1 and ibarra.y == 17 and ibarra.get("tarjeta", false), "al empezar el turno 3, Ibarra aparece en el pasillo de servicio con la tarjeta")
	ok(tab.views.has("ibarra") and tab.views["ibarra"].alpha > 0.0, "y su pieza está en el tablero")
	ok(tab.filas() == 19 and tab.se_ve(5, 17) and tab.se_ve(2, 15) and not tab.se_ve(8, 15) and not tab.se_ve(20, 17), "con él aparece el pasillo: se ve su tramo y el cuarto abierto, no los que siguen cerrados")
	ok(dichos.has("Pasillo de servicio de babor. Cerrado por orden del capitán desde el día de la salida.") and dijo("Ibarra: La tarjeta del capitán. Veinte años sin soltarla"), "dice a qué vino")
	ok(Game.door_by_id(s, "radio").open and s.tiles[16][2] == "J", "la primera puerta ya la abrió con la tarjeta")
	ok(preguntas == [TARJETA], "Greta, en la consola, lo ve en el registro, y hay que decidir: %s" % [preguntas])
	ok(ofrecido[TARJETA].has("Callar") and ofrecido[TARJETA].has("Avisar al capitán"), "callar o avisar: %s" % [ofrecido[TARJETA].slice(0, 6)])
	ok(dijo("Greta: El registro de compuertas marca una apertura en el pasillo de servicio de babor.") and dijo("Greta: …Un error del registro. Lo dejo correr."), "si calla, lo deja correr")
	ok(s.flags.get("sigue", false) and not s.flags.get("revocada", false) and not s.flags.get("descubierto", false) and s.decisiones.get("tarjeta") == "calla", "y la consola pasa a seguir esa tarjeta")
	ok(int(s.legado.lealtad.get("greta", 0)) == -1 if s.has("legado") else int(Game.legado(s).lealtad.get("greta", 0)) == -1, "a Greta le cuesta lealtad al capitán")
	ok(marcador_dos() == "Registrar las terminales 0/4 | O retirarse antes de que termine el turno quedan 18" and hud._marcador_dos.titulo == "OBJETIVO DE IBARRA" and hud._marcador.titulo == "OBJETIVO DE LA TRIPULACIÓN", "desde ahora hay dos objetivos: %s" % marcador_dos())
	await cuadros(2)
	ok(hud._marcador_dos.get_global_rect().position.y > hud._marcador.get_global_rect().end.y and Rect2(Vector2.ZERO, hud._raiz.size).encloses(hud._marcador_dos.get_global_rect()), "uno debajo del otro, sin pisarse")
	sin_enjambre()
	# desde la consola, ahora también le abre compuertas a él
	main.click_tile(17, 5)
	await cuadros(10)
	ok(main.mode == "consola" and tab.hl.targets.has([8, 16]) and tab.hl.targets.has([12, 17]), "siguiéndolo, la consola alcanza las compuertas del pasillo de servicio")
	main.click_tile(8, 16)
	await hasta_que(func(): return Game.door_by_id(s, "cartas").open)
	await hasta_que(func(): return main.mode == "consola")
	main.cancel()
	await cuadros(10)
	ok(s.tiles[16][8] == "J", "y le abre el cuarto de las cartas")

	# --- registrar una terminal ---
	llevar("ibarra", 2, 15)
	dichos.clear()
	await menu_de("ibarra")
	ok(menu()[0] == "registrar" and menu().has("puerta") and rotulo("registrar") == "Registrar la terminal", "registrar va primero, antes que la compuerta: al lado de una terminal, quien lleva la tarjeta puede registrarla: %s" % [menu()])
	main.pick_menu("registrar")
	await hasta_que(func(): return s.pruebas.size() == 1)
	await hasta("idle")
	ok(s.pruebas == ["radio"] and dijo("Registro de la radio de largo alcance.") and dijo("Ibarra: No se rompió en el abordaje. La apagaron antes de zarpar."), "lee el registro de la radio: %s" % [dichos])
	ok(marcador_dos().contains("Registrar las terminales 1/4 | Y retirarse"), "y el marcador lo suma")
	ok(s.terminals.any(func(t): return t.id == "radio" and t.done), "esa terminal queda leída")

	# --- la retirada: vuelve a la mesa antes del cambio de guardia ---
	await al_turno(4)
	llevar("ibarra", 0, 17)
	dichos.clear()
	await menu_de("ibarra")
	ok(menu().has("escape") and rotulo("escape") == "Retirarse", "sobre la flecha por donde entró puede retirarse: %s" % [menu()])
	main.pick_menu("escape")
	await hasta_que(func(): return hud.asking())
	ok(hud._preg_txt.text == "Ibarra vuelve al comedor. Quedan tres registros sin leer. ¿Retirarse?", "antes pregunta: %s" % hud._preg_txt.text)
	hud.responder(true)
	await hasta_que(func(): return ibarra.escaped)
	await hasta("idle")
	ok(s.flags.get("retirado", false) and dijo("Ibarra: Suficiente. Si vuelvo a la mesa antes del cambio de guardia, esto no pasó."), "se retira con lo que leyó: %s" % [dichos])
	ok(s.result == null and marcador_dos() == "" and hud._marcador.titulo == "OBJETIVO", "y el descanso sigue, con el objetivo de los demás: %s" % marcador())

	# --- el cambio de guardia ---
	sin_enjambre()
	s.turn = int(s.rest.turns)
	hud.sync(s)
	ok(marcador().contains("El turno franco termina este turno"), "en el último turno el marcador avisa: %s" % marcador())
	dichos.clear()
	main.end_turn()
	await hasta_que(func(): return hud._dlg.visible and hud._dlg_txt.text.begins_with("Cambio de guardia. Termina el turno franco."))
	ok(hud.telon_open() and hud._telon_lugar.text == "Comedor", "la escena final también va de retrato a retrato")
	await hasta("over")
	ok(s.result == "victory" and s.reason == "descanso", "el descanso termina solo, al final del último turno")
	ok(dijo("Dos cajas en el comedor.") and dijo("Vera: Las raciones, a la despensa. Con esto tenemos cuatro cajas de comida.") and dijo("Noemí: Hay botiquín."), "se cuenta lo que hay en el comedor: %s" % [dichos.slice(0, 5)])
	ok(dijo("Greta: Quedaron ocho compuertas sin cerrar."), "y las compuertas que quedaron abiertas")
	ok(dichos.has("Ibarra vuelve a su silla. Nadie pregunta.") and dijo("Quiroga: Llega tarde, Ibarra.") and dijo("Ibarra: Las guardias de proa, capitán. Sin novedad."), "Ibarra volvió a tiempo y nadie sabe nada")
	ok(dichos.has("Desde la consola, Greta lo mira a él. Los dos saben."), "salvo Greta")
	ok(dijo("Quiroga: Se terminó el descanso. A sus puestos.") and not preguntas.has(JUICIO), "sin descubrirlo, no hay juicio")
	ok(not dichos.any(func(l): return l.contains("{")), "sin datos sin completar")
	ok(hud.end_open() and hud._fin_titulo.text == "Cambio de guardia" and hud._fin_antetitulo.text == "CIMBEL · PUERTAS ADENTRO" and not hud.telon_open(), "la pantalla del final")
	ok(hud._fin_txt.text.contains("quedaron 2 cajas, de las 8"), "dice cuántas cajas quedaron: %s" % hud._fin_txt.text)
	var notas: String = hud._fin_eleccion.text
	ok(notas.contains("Despensa: 4 cajas de comida.") and notas.contains("Botiquín: una dosis de adrenalina para cada uno."), "para qué sirve lo que se trajo: %s" % notas)
	ok(notas.contains("Quedaron 8 compuertas abiertas") and notas.contains("Ibarra volvió a la mesa con un registro leído, y el capitán no sabe nada."), "lo que quedó abierto y lo que leyó Ibarra")
	ok(hud.onward_offered() and hud._fin_sigue.text == "Seguir al capítulo 6" and not notas.contains("todavía no está hecho"), "y ofrece seguir al capítulo 6: %s" % hud._fin_sigue.text)
	var l3 = main.legado_de(5)
	ok(l3 != null and l3.suministros == {"raciones": 1, "botiquin": 1, "celulas": 0, "chapas": 0} and int(l3.despensa) == 4, "lo que queda para el capítulo que sigue: %s" % [l3.suministros if l3 != null else null])
	ok(l3 != null and int(l3.puertas_abiertas) == 8 and l3.pruebas == ["radio"] and not l3.descubierto and l3.tarjeta == "calla" and l3.lealtad.get("greta", 0) == -1.5 and int(l3.lealtad.get("ibarra", 0)) == -1, "las compuertas, la prueba, lo que calló Greta y la compuerta que le abrió, y lo que le costó a Ibarra leer un registro: %s" % [l3.lealtad if l3 != null else null])
	ok(l3 != null and l3.tripulacion.has("ibarra") and int(l3.prestigio) == 0, "Ibarra sigue en la tripulación y el capitán conserva su prestigio")

	# --- Greta avisa: el capitán anula la tarjeta y, al final, lo lanza al espacio ---
	respuestas[TARJETA] = 1
	respuestas[JUICIO] = 2
	await empezar(11)
	s = main.s
	await al_turno(3)
	ok(preguntas.has(TARJETA) and dijo("Greta: Capitán. Alguien está usando su tarjeta en el pasillo de servicio de babor.") and dijo("Quiroga: …Anule esa tarjeta. Ahora."), "si Greta avisa, el capitán manda anular la tarjeta")
	ok(dichos.has("Nadie contesta. Todos miran la silla de Ibarra."), "y todos miran la silla vacía")
	ok(dijo("Ibarra: La tarjeta ya no responde. La anularon… Ya lo saben."), "Ibarra lo nota en la primera puerta")
	ok(s.flags.get("revocada", false) and s.flags.get("descubierto", false) and not s.flags.get("sigue", false) and int(Game.legado(s).lealtad.get("greta", 0)) == 1, "la tarjeta queda anulada, el capitán sabe y Greta gana lealtad")
	ibarra = Game.unit_by_id(s, "ibarra")
	ok(not Game.card_works(s, ibarra) and marcador_dos().contains("Tarjeta anulada"), "ya no abre nada, y su marcador lo dice: %s" % marcador_dos())
	main.click_tile(17, 5)
	await cuadros(10)
	ok(main.mode == "consola" and not tab.hl.targets.has([8, 16]), "la consola no lo sigue: las compuertas de servicio no se le ofrecen")
	main.cancel()
	await cuadros(10)
	# no vuelve: termina el descanso con él adentro
	sin_enjambre()
	s.turn = int(s.rest.turns)
	dichos.clear()
	preguntas.clear()
	main.end_turn()
	await hasta("over")
	ok(s.flags.get("tarde", false) and dijo("Cambio de guardia. Falta Ibarra.") and dijo("Quiroga: …Y falta mi tarjeta."), "si no volvió a tiempo, lo echan en falta: %s" % [dichos.slice(0, 2)])
	ok(dijo("Quiroga: Mi tarjeta, Ibarra.") and dijo("Ibarra: Su tarjeta, capitán. No llegué a leer nada."), "el capitán lo enfrenta delante de todos")
	ok(preguntas == [JUICIO], "con su prestigio intacto, el capitán decide qué hacer con él: %s" % [preguntas])
	ok(ofrecido[JUICIO].has("Dejarlo pasar") and ofrecido[JUICIO].has("Encerrarlo") and ofrecido[JUICIO].has("Lanzarlo al espacio"), "amonestarlo, encerrarlo o lanzarlo al espacio")
	ok(dijo("Quiroga: El reglamento tiene una sola pena para esto. Esclusa de babor.") and dijo("Noemí: No. Capitán, no.") and dijo("Ibarra: Si me mata por abrir una puerta, piensen qué hay detrás."), "lo manda a la esclusa, y él dice lo último")
	ok(dichos.has("La esclusa de babor se abre una vez y se cierra. En el comedor nadie habla.") and dijo("Era su primer oficial.") and dijo("Greta: Yo di el aviso. No pensé que…") and dijo("Quiroga: Ahora lo saben. A sus puestos."), "y la mesa queda en silencio")
	ok(not dijo("Se terminó el descanso"), "sin el cierre de siempre")
	ok(not ibarra.alive, "Ibarra ya no está")
	ok(not hud._telon_quien.has("ibarra"), "y su retrato se fue de la mesa con la esclusa: %s" % [hud._telon_quien])
	notas = hud._fin_eleccion.text
	ok(hud.end_open() and notas.contains("El capitán mandó lanzar a Ibarra al espacio") and not notas.contains("Cayeron: Ibarra"), "el final lo anota: %s" % notas)
	l3 = main.legado_de(5)
	ok(l3 != null and not l3.tripulacion.has("ibarra") and l3.caidos.any(func(c): return c.id == "ibarra") and l3.juicio == "espacio" and l3.pruebas.is_empty(), "es una baja más, y lo que sabía se fue con él")
	ok(l3 != null and int(l3.lealtad.get("noemi", 0)) == -3 and int(l3.lealtad.get("clara", 0)) <= -2 and int(l3.lealtad.get("maidana", 0)) == 0 and int(l3.lealtad.get("greta", 0)) == -1, "con un gran costo: casi toda la tripulación le pierde lealtad al capitán: %s" % [l3.lealtad if l3 != null else null])

	# --- encerrarlo: queda prisionero ---
	respuestas[JUICIO] = 1
	await empezar(12)
	s = main.s
	await al_turno(3)
	sin_enjambre()
	s.turn = int(s.rest.turns)
	dichos.clear()
	main.end_turn()
	await hasta("over")
	ok(dijo("Quiroga: Maidana. Al calabozo. Queda relevado de su puesto por traición a las órdenes.") and dijo("Ibarra: Pregúntenle qué guarda detrás de esas puertas.") and dijo("Noemí: Nos quedan pocas manos, capitán."), "encerrado por traición a las órdenes: %s" % [dichos.slice(-6)])
	ok(dijo("Se terminó el descanso. A sus puestos."), "y el descanso se cierra como siempre")
	ok(hud._fin_eleccion.text.contains("Ibarra queda prisionero"), "el final lo anota: %s" % hud._fin_eleccion.text)
	l3 = main.legado_de(5)
	ok(l3 != null and l3.presos.size() == 1 and l3.presos[0].id == "ibarra" and not l3.tripulacion.has("ibarra") and not l3.caidos.any(func(c): return c.id == "ibarra"), "queda preso: ni en la tripulación ni entre los caídos")
	ok(l3 != null and int(l3.lealtad.get("noemi", 0)) == -1 and int(l3.lealtad.get("nico", 0)) == -1 and int(l3.prestigio) == 0, "quienes confiaban en él le pierden lealtad al capitán")

	# --- sin prestigio no hay castigo: popa perdida, y Nico en la consola ---
	respuestas.erase(JUICIO)
	await empezar(13, Reglas.por_la_garganta(Reglas.por_la_cosecha(Reglas.legado_con(["greta"], true), 0)))
	s = main.s
	ok(hud._titulo_nota.text.contains("sin Greta") and hud._titulo_nota.text.contains("sala trasera perdida"), "el título dice con quiénes sigue: %s" % hud._titulo_nota.text)
	ok(dichos.any(func(l): return l.contains("Hay una silla vacía. Nadie la corre de su lugar.")) and dijo("Greta. Que alguien sirva su plato igual."), "con una baja hay una silla vacía: %s" % [dichos.slice(1, 4)])
	ok(dijo("Perdimos la sala trasera. Y el mamparo de babor quedó trabado") and dijo("Quiroga: Turno franco, y más corto de lo que quisiera"), "con popa perdida, el descanso es más corto")
	ok(dijo("Nico: Greta me enseñó la consola de compuertas. No soy ella: una orden por turno."), "y la consola la toma Nico")
	ok(dijo("Vera: La despensa está vacía. Hay agua caliente, y no mucho más.") and not preguntas.has(RACION) and s.racion == "ayuno", "con la despensa vacía no se pregunta nada: no se come")
	ok(int(s.rest.turns) == 18 and marcador().contains("termina en 18 turnos") and Game.orders_left(s) == 1, "dieciocho turnos y una orden: %s" % marcador())
	ok(s.tiles[3][6] == "Y" and s.tiles[3][7] == "Y" and Game.door_by_id(s, "baborPopa").stuck, "el mamparo de babor a popa está trabado")
	main.click_tile(17, 5)
	await cuadros(10)
	ok(main.mode == "consola" and not tab.hl.targets.has([6, 3]) and hud._aviso_txt.text.contains("Nico") and hud._aviso_txt.text.contains("queda 1 orden"), "a un mamparo trabado la consola no le da órdenes: %s" % hud._aviso_txt.text)
	main.cancel()
	await cuadros(10)
	dichos.clear()
	preguntas.clear()
	await al_turno(3)
	ok(not preguntas.has(TARJETA) and dijo("Nico: Capitán… la consola dice que su tarjeta acaba de abrir una compuerta en el pasillo de servicio de babor.") and dijo("Quiroga: …Anule esa tarjeta, grumete. Ahora."), "Nico no decide nada: lo dice en voz alta")
	ok(s.flags.get("revocada", false) and s.flags.get("descubierto", false) and dijo("Ibarra: La tarjeta ya no responde."), "y la tarjeta queda anulada")
	sin_enjambre()
	s.turn = int(s.rest.turns)
	dichos.clear()
	preguntas.clear()
	main.end_turn()
	await hasta("over")
	ok(not preguntas.has(JUICIO) and dichos.has("El capitán mira la mesa. Nadie se mueve para respaldarlo.") and dijo("Quiroga: …Devuélvala. Y que no se repita.") and dijo("Ibarra: No va a hacer falta repetirlo."), "sin prestigio, el capitán no puede castigar a nadie: %s" % [dichos.slice(-5)])
	ok(hud._fin_eleccion.text.contains("el capitán no pudo castigarlo: pierde prestigio"), "y el final lo anota: %s" % hud._fin_eleccion.text)
	l3 = main.legado_de(5)
	ok(l3 != null and l3.tripulacion.has("ibarra") and int(l3.prestigio) == -2 and not l3.has("juicio"), "Ibarra sigue en su puesto y el capitán pierde más prestigio: %s" % [l3.prestigio if l3 != null else null])

	await todo_hecho()

	# --- el enjambre que entra por una compuerta abierta ---
	await empezar(14)
	s = main.s
	var bicho: Dictionary = Game._make_unit({"id": "suelto", "cls": "roedor", "team": "enemy", "x": 19, "y": 6, "ai": "hunt"}, 0)
	s.units.append(bicho)
	tab.sync_views()
	main.refresh()
	main.end_turn()
	await hasta_que(func(): return s.turn >= 2)
	await hasta("idle")
	ok(Game.on_map(bicho) and bicho.x >= 19 and not Game.in_mess(s, bicho.x, bicho.y), "con la compuerta cerrada, el roedor se queda del otro lado: (%d, %d)" % [bicho.x, bicho.y])
	ok(not tab.views[bicho.id].cuerpo.visible, "y el tablero no dice que está ahí")

	# --- el guardado ---
	main.show_title()
	await cuadros(5)
	ok(hud.continue_offered(), "el título ofrece continuar la partida a medias")
	main._pedido("continue")
	await hasta("idle")
	ok(main.s.get("kind") == "descanso" and main.s.turn == 2 and main.s.doors.size() == s.doors.size() and main.s.cajas.size() == 8, "la partida guardada vuelve como estaba")
	ok(tab._cajas.size() == 8 and marcador().contains("termina en 19 turnos"), "con sus cajas y su marcador: %s" % marcador())

	limpiar()
	print("\nla cubierta central, por la interfaz: %d comprobaciones, %d fallas" % [cuenta, fallas])
	quit(1 if fallas > 0 else 0)


# Todo hecho antes de tiempo: Ibarra vuelve sin leer nada, y con la última caja termina.
func todo_hecho() -> void:
	var hud = main.hud
	respuestas[TARJETA] = 0
	await empezar(15)
	var s: Dictionary = main.s
	await al_turno(3)
	sin_enjambre()
	llevar("ibarra", 0, 17)
	var confia: float = Game.loyalty(s, Game.unit_by_id(s, "ibarra"))
	dichos.clear()
	await menu_de("ibarra")
	main.pick_menu("escape")
	await hasta_que(func(): return hud.asking())
	ok(hud._preg_txt.text == "Ibarra vuelve al comedor sin leer ningún registro, y eso le suma confianza en el capitán. ¿Retirarse?", "sin haber leído nada, avisa qué significa: %s" % hud._preg_txt.text)
	hud.responder(true)
	await hasta_que(func(): return s.flags.get("retirado", false))
	await hasta("idle")
	ok(Game.loyalty(s, Game.unit_by_id(s, "ibarra")) == minf(5.0, confia + 4) and dijo("Vuelvo a la mesa."), "y confía más en el capitán: %s -> %s, %s" % [confia, Game.loyalty(s, Game.unit_by_id(s, "ibarra")), dichos])
	ok(s.result == null, "con cosas por hacer, el descanso sigue")
	for m in s.mesa: m.hecha = true
	for d in s.doors:
		if d.sector == "cubierta" and d.open: Game._mover_compuerta(s, d, "greta", [])
	var piso := []
	for y in s.h:
		for x in s.w:
			if Game.tile_at(s, x, y) == "h" and Game.unit_at(s, x, y) == null: piso.append([x, y])
	for i in s.cajas.size():
		s.cajas[i].x = piso[i][0]
		s.cajas[i].y = piso[i][1]
		s.cajas[i].por = ""
	llevar("nico", piso[-1][0], piso[-1][1])
	var nico: Dictionary = Game.unit_by_id(s, "nico")
	s.cajas[0].por = "nico"
	nico["carga"] = s.cajas[0].id
	main.refresh()
	var en_turno: int = s.turn
	dichos.clear()
	await menu_de("nico")
	main.pick_menu("soltar")
	await hasta("over")
	ok(s.result == "victory" and s.reason == "descanso" and s.turn == en_turno and en_turno < int(s.rest.turns), "al dejar la última caja el capítulo termina ahí, en el turno %d de %d" % [s.turn, s.rest.turns])
	ok(dijo("Está todo en su lugar, y todavía queda tiempo. El turno franco termina antes.") and not dijo("Cambio de guardia. Termina el turno franco."), "y se dice por qué: %s" % [dichos.slice(0, 3)])
	ok(dijo("Ibarra se queda con los demás. No hace preguntas."), "Ibarra, que no leyó nada, se queda con los demás")


func _textos(n: Node) -> Array:
	var out := []
	for c in n.get_children():
		if c is Label and c.visible:
			out.append(c.text)
		out.append_array(_textos(c))
	return out
