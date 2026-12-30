extends SceneTree
# Una partida jugada solo con el mando: el título (campaña, capítulo, ayuda, logros, empezar),
# los diálogos, elegir, mover, el menú, la ficha de detalle, atacar, el menú del mapa, pasar
# el turno, girar, quiénes suben al carro y la pantalla final. Todo entra como entraría de un
# mando de verdad, por el viewport, así también se ve que nada de la interfaz se lo coma.
#
#   godot --headless --path godot --fixed-fps 60 --script res://tests/mando.gd

const Game = preload("res://src/core/game.gd")
const Mando = preload("res://src/mando.gd")

const EQUIS := JOY_BUTTON_A
const CIRCULO := JOY_BUTTON_B
const TRIANGULO := JOY_BUTTON_Y
const CUADRADO := JOY_BUTTON_X
const OPTIONS := JOY_BUTTON_START
const ARRIBA := JOY_BUTTON_DPAD_UP
const ABAJO := JOY_BUTTON_DPAD_DOWN
const IZQ := JOY_BUTTON_DPAD_LEFT
const DER := JOY_BUTTON_DPAD_RIGHT

var main: Node
var fallas := 0
var cuenta := 0


func limpiar() -> void:
	for a in DirAccess.get_files_at("user://"):
		if a.begins_with("cimbel.") or a.begins_with("lastre."):
			DirAccess.remove_absolute("user://" + a)


func _initialize() -> void:
	limpiar()
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	RenderingServer.render_loop_enabled = false        # no dibuja: solo importa la lógica. Necesita --fixed-fps 60
	_correr()


func ok(cond: bool, que: String) -> void:
	cuenta += 1
	print("  %s  %s" % ["bien " if cond else "FALLA", que])
	if not cond:
		fallas += 1


func cuadros(n: int) -> void:
	for i in n:
		await process_frame


# Aprieta y suelta un botón.
func apretar(cual: int, veces: int = 1) -> void:
	for i in veces:
		for baja in [true, false]:
			var e := InputEventJoypadButton.new()
			e.button_index = cual as JoyButton
			e.pressed = baja
			root.push_input(e)
			await cuadros(2)


func eje(cual: int, valor: float) -> void:
	var e := InputEventJoypadMotion.new()
	e.axis = cual as JoyAxis
	e.axis_value = valor
	root.push_input(e)


func gatillo(cual: int) -> void:
	eje(cual, 0.4)
	eje(cual, 0.9)
	eje(cual, 1.0)
	await cuadros(2)
	eje(cual, 0.0)
	await cuadros(2)


func hasta_que(cond: Callable, tope: int = 6000) -> bool:
	for i in tope:
		if cond.call():
			return true
		await process_frame
	return false


# Hasta que se pueda jugar, pasando con ✕ lo que haga falta.
func hasta(modo: String, tope: int = 9000) -> bool:
	for i in tope:
		if main.mode == modo and not main.hud.talking() and not main.hud.modal_open():
			return true
		if i % 6 == 0 and (main.hud.talking() or main.hud.choosing()):
			await apretar(EQUIS)
		await process_frame
	print("no llegó al modo ", modo, " (quedó en ", main.mode, ")")
	return false


# Lleva el cursor a una casilla con la cruceta, mirando para dónde lo mueve cada flecha.
func ir_a(x: int, y: int) -> void:
	for i in 60:
		var c = main.tablero.hl.cursor
		if c != null and c[0] == x and c[1] == y:
			return
		var mejor := ARRIBA
		var menos := INF
		for b in {ARRIBA: [0, 1], ABAJO: [0, -1], IZQ: [-1, 0], DER: [1, 0]}.keys():
			var d: Array = {ARRIBA: [0, 1], ABAJO: [0, -1], IZQ: [-1, 0], DER: [1, 0]}[b]
			var ejes: Dictionary = main.tablero.screen_dirs()
			var paso := [ejes.right[0] * d[0] + ejes.up[0] * d[1], ejes.right[1] * d[0] + ejes.up[1] * d[1]]
			var desde: Array = c if c != null else [x, y]
			var lejos := Vector2(desde[0] + paso[0] - x, desde[1] + paso[1] - y).length()
			if lejos < menos:
				menos = lejos
				mejor = b
		await apretar(mejor)


# Elige en el menú abierto la opción id.
func del_menu(id: String) -> bool:
	for i in 14:
		var items: Array = main.hud._menu_items
		if items[main.hud.menu_index()].id == id:
			await apretar(EQUIS)
			return true
		await apretar(ABAJO)
	return false


func _correr() -> void:
	await cuadros(20)
	var hud = main.hud
	var tab = main.tablero

	# --- el título ---
	ok(hud.title_open() and hud._foco == null, "en el título, sin mando no hay nada marcado")
	ok(hud.tecla("ficha") == "F" and hud._ficha_ver.text.contains("F"), "y la interfaz nombra las teclas")
	main.elegir_campania("lastre")
	await apretar(DER)
	ok(hud._foco != null and hud.mando == "ps", "con la cruceta aparece el marco")
	ok(hud._ficha_ver.text.contains("△") and hud._cartel_pie.text.begins_with("✕"), "y la interfaz pasa a nombrar los botones del mando")
	for i in 8:
		await apretar(ARRIBA)
	ok(hud._btn_camp.values().has(hud._foco), "hacia arriba se llega a las campañas")
	for i in 3:
		await apretar(DER)
	ok(hud._foco == hud._btn_camp["cimbel"], "de costado, a Cimbel")
	await apretar(EQUIS)
	ok(main.campania.id == "cimbel", "✕ la elige")
	await apretar(ABAJO)
	ok(hud._btn_cap.has(hud._foco), "abajo están los capítulos")
	for i in 6:
		await apretar(IZQ)
	ok(hud._foco == hud._btn_cap[0], "hacia la izquierda, el primero")
	var vistos := {}
	for i in 6:
		vistos[hud._btn_cap.find(hud._foco)] = true
		await apretar(DER)
	ok(vistos.size() == 5, "hacia la derecha se pasa por los cinco, aunque ocupen dos renglones: %s" % [vistos.keys()])
	await apretar(EQUIS)
	ok(main.cap == 4, "y ✕ elige el último")
	for i in 6:
		await apretar(IZQ)
	await apretar(EQUIS)
	ok(main.cap == 0, "de vuelta al 1")
	await apretar(CIRCULO)
	ok(hud.title_open(), "○ en el título no hace nada")
	for que in [["_titulo_ayuda", "Cómo se juega", func(): return hud.help_open()], ["_titulo_logros", "Logros", func(): return hud.logros_open()]]:
		for i in 8:
			await apretar(ABAJO)
		for i in 5:
			if hud._foco.text.begins_with(que[1]):
				break
			await apretar(DER)
		await apretar(EQUIS)
		await cuadros(20)
		ok(que[2].call(), "se abre %s" % que[1])
		if que[1] == "Cómo se juega":
			var antes: int = hud._ayuda_rollo.scroll_vertical
			await apretar(ABAJO, 3)
			ok(hud._ayuda_rollo.scroll_vertical > antes or hud._ayuda_rollo.get_v_scroll_bar().max_value <= hud._ayuda_rollo.size.y, "la cruceta desliza el texto")
		await apretar(CIRCULO)
		await cuadros(20)
		ok(not que[2].call() and hud.title_open(), "y ○ la cierra")
	for i in 5:
		await apretar(IZQ)
	ok(hud._foco == hud._btn_empezar, "a la izquierda, Empezar")
	await apretar(EQUIS)
	ok(await hasta_que(func(): return hud.talking()), "✕ empieza la partida y hablan")

	# --- los diálogos ---
	var que_dice := func() -> String: return "%s|%s" % [hud._cartel_txt.text if hud._cartel.visible else "", hud._dlg_txt.text if hud._dlg.visible else ""]
	var linea: String = que_dice.call()
	for i in 4000:                                       # (un cartel no se va antes de 180 ms de reloj)
		if que_dice.call() != linea:
			break
		if i % 6 == 0:
			await apretar(EQUIS)
		await process_frame
	ok(que_dice.call() != linea, "✕ pasa lo que se dice")
	if hud.se_puede_saltar():
		await apretar(OPTIONS)
		await cuadros(10)
		ok(not hud.se_puede_saltar(), "Options salta la escena")
	ok(await hasta("idle"), "y empieza el turno")
	var s: Dictionary = main.s

	# --- el cursor y las fichas ---
	await gatillo(JOY_AXIS_TRIGGER_RIGHT)
	ok(main.sel != null and main.mode == "move", "R2 toma una pieza sin mover: %s" % (main.sel.id if main.sel != null else ""))
	var primera: String = main.sel.id
	await gatillo(JOY_AXIS_TRIGGER_RIGHT)
	ok(main.sel != null and main.sel.id != primera, "otra vez, la que sigue")
	await gatillo(JOY_AXIS_TRIGGER_LEFT)
	ok(main.sel != null and main.sel.id == primera, "L2, la anterior")
	await apretar(CIRCULO)
	await cuadros(20)
	ok(main.sel == null and main.mode == "idle", "○ la suelta")
	var quiroga: Dictionary = Game.unit_by_id(s, "quiroga")
	await ir_a(quiroga.x, quiroga.y)
	ok(tab.hl.cursor == [quiroga.x, quiroga.y], "la cruceta lleva el cursor hasta Quiroga")
	await apretar(TRIANGULO)
	await cuadros(30)
	ok(hud.detail_open() and tab.a_solas == "quiroga", "△ muestra la ficha de quien está bajo el cursor")
	await gatillo(JOY_AXIS_TRIGGER_RIGHT)
	await cuadros(30)
	var otra: String = tab.a_solas
	ok(hud.detail_open() and otra != "quiroga", "R2 pasa a la del que sigue: %s" % otra)
	await gatillo(JOY_AXIS_TRIGGER_LEFT)
	await cuadros(30)
	ok(tab.a_solas == "quiroga", "y L2 vuelve")
	await gatillo(JOY_AXIS_TRIGGER_RIGHT)
	await apretar(TRIANGULO)
	await cuadros(30)
	var en: Dictionary = Game.unit_by_id(s, otra)
	ok(not hud.detail_open() and tab.hl.cursor == [en.x, en.y] and main.mode == "idle", "△ la cierra, con el cursor en el último que se miró")
	await cuadros(60)

	# dejar apretada la cruceta repite
	await ir_a(quiroga.x, quiroga.y)
	var pasos := 0
	var ultimo: Array = tab.hl.cursor
	var baja := InputEventJoypadButton.new()
	baja.button_index = ARRIBA
	baja.pressed = true
	root.push_input(baja)
	for i in 50:
		await process_frame
		if tab.hl.cursor != ultimo:
			pasos += 1
			ultimo = tab.hl.cursor
	baja = baja.duplicate()
	baja.pressed = false
	root.push_input(baja)
	var quedo: Array = tab.hl.cursor
	await cuadros(40)
	ok(pasos >= 2 and tab.hl.cursor == quedo, "dejándola apretada, el cursor sigue solo (%d más); al soltarla, para" % pasos)
	eje(JOY_AXIS_LEFT_Y, 1.0)
	await cuadros(3)
	eje(JOY_AXIS_LEFT_Y, 0.0)
	await cuadros(3)
	ok(tab.hl.cursor != quedo, "la palanca izquierda también lo mueve")

	# --- mover ---
	await ir_a(quiroga.x, quiroga.y)
	await apretar(EQUIS)
	await cuadros(20)
	ok(main.mode == "move" and main.sel.id == "quiroga", "✕ elige a Quiroga")
	var meta = null
	for dy in [-1, -2, 1, 2]:
		if meta == null and main.stops.has(Game.key(quiroga.x, quiroga.y + dy)):
			meta = [quiroga.x, quiroga.y + dy]
	ok(meta != null, "tiene a dónde ir")
	await ir_a(meta[0], meta[1])
	await apretar(EQUIS)
	ok(await hasta_que(func(): return hud.menu_open(), 400), "✕ en otra casilla lo mueve y abre su menú")
	var eran: int = hud.menu_index()
	await apretar(ABAJO)
	ok(hud.menu_index() != eran or hud._menu_items.size() == 1, "la cruceta recorre el menú")
	ok(await del_menu("wait"), "y ✕ elige Esperar")
	await hasta("idle")
	ok(quiroga.acted and quiroga.x == meta[0] and quiroga.y == meta[1], "Quiroga se movió y ya actuó")

	# --- atacar ---
	var nico: Dictionary = Game.unit_by_id(s, "nico")
	var bicho = null
	for u in s.units:
		if u.team == "enemy" and Game.on_map(u):
			if bicho == null:
				bicho = u
	await ir_a(nico.x, nico.y)
	await apretar(EQUIS)
	await cuadros(20)
	for d in [[0, -1], [1, 0], [-1, 0], [0, 1]]:        # se le pone uno al lado
		if main.stops.has(Game.key(nico.x + d[0], nico.y + d[1])):
			bicho.x = nico.x + d[0]
			bicho.y = nico.y + d[1]
			break
	await apretar(CIRCULO)
	await cuadros(20)
	tab.sync_views()
	main.refresh()
	await ir_a(nico.x, nico.y)
	await apretar(EQUIS)
	await cuadros(20)
	await ir_a(bicho.x, bicho.y)
	await apretar(EQUIS)
	ok(await hasta_que(func(): return main.mode == "forecast", 600), "✕ sobre un enemigo muestra el pronóstico (%s)" % main.mode)
	await apretar(EQUIS)
	ok(await hasta("idle"), "✕ otra vez confirma el ataque")
	ok(nico.acted, "y Nico atacó")

	# --- lo demás ---
	var habia: bool = main.danger
	await apretar(CUADRADO)
	ok(main.danger != habia, "□ muestra la zona de peligro")
	await apretar(CUADRADO)
	ok(main.danger == habia, "y la quita")
	var frente: int = tab.frente()
	await apretar(JOY_BUTTON_RIGHT_SHOULDER)
	await cuadros(60)
	ok(tab.frente() != frente, "R1 gira la cámara")
	await apretar(JOY_BUTTON_LEFT_SHOULDER)
	await cuadros(60)
	ok(tab.frente() == frente, "L1 la devuelve")
	var z: float = tab.zoom_goal()
	await apretar(JOY_BUTTON_RIGHT_STICK)
	ok(tab.zoom_goal() > z, "R3 acerca")
	await apretar(JOY_BUTTON_LEFT_STICK)
	await cuadros(30)
	var estaba := Vector2(tab.cam.x, tab.cam.z)
	eje(JOY_AXIS_RIGHT_X, 1.0)
	await cuadros(20)
	eje(JOY_AXIS_RIGHT_X, 0.0)
	await cuadros(20)
	ok(Vector2(tab.cam.x, tab.cam.z).distance_to(estaba) > 0.3, "la palanca derecha corre la cámara")

	# --- el menú del mapa y el fin del turno ---
	await apretar(OPTIONS)
	await cuadros(5)
	ok(main.mode == "map" and hud.menu_open(), "Options abre el menú del mapa")
	await apretar(OPTIONS)
	await cuadros(5)
	ok(main.mode == "idle", "y lo cierra")
	await apretar(OPTIONS)
	await cuadros(5)
	await del_menu("restart")
	await cuadros(10)
	ok(hud.asking() and hud._foco == hud._preg_si, "Reiniciar pregunta, con el foco puesto en el sí")
	await apretar(IZQ)
	await apretar(DER)
	await apretar(IZQ)
	ok(hud._foco == hud._preg_no, "de costado, el no")
	await apretar(EQUIS)
	await cuadros(10)
	ok(not hud.asking() and s.turn == 1 and is_same(main.s, s), "✕ en el no deja todo como estaba")
	await apretar(OPTIONS)
	await cuadros(5)
	ok(await del_menu("end"), "Fin del turno, desde el menú")
	await cuadros(10)
	if hud.asking():
		await apretar(EQUIS)
	ok(await hasta_que(func():
		if hud.talking() and Engine.get_process_frames() % 6 == 0:
			apretar(EQUIS)
		return s.turn >= 2 and main.mode == "idle" and not hud.talking(), 20000), "pasa el turno del enjambre y vuelve el de uno")

	# --- el final ---
	for u in s.units:
		if u.team == "player":
			u.alive = u.id == "quiroga"
		elif u.team == "enemy":
			u.alive = false
	s.result = "lose"
	main.set_mode("over")
	hud.show_end(s, false)
	await cuadros(60)
	ok(hud.end_open(), "la pantalla final")
	await apretar(DER)
	await apretar(IZQ)
	ok(hud._foco != null and hud._fin.is_ancestor_of(hud._foco), "tiene el foco en uno de sus botones: %s" % (hud._foco.text if hud._foco != null else ""))
	for i in 4:
		if hud._foco.text.contains("ítulo"):
			break
		await apretar(DER)
	await apretar(EQUIS)
	await cuadros(30)
	ok(hud.title_open(), "y con ✕ se vuelve al título")

	# --- quiénes suben al carro ---
	main.elegir_capitulo(3)
	main.new_game(7)
	ok(await hasta_que(func():
		if (hud.talking() or hud.choosing() or hud.asking()) and Engine.get_process_frames() % 6 == 0:
			apretar(EQUIS)
		return hud.riders_open(), 12000), "en el capítulo 4 se elige quiénes suben")
	await cuadros(5)
	ok(hud._foco == hud._suben_grilla.get_child(0), "el marco arranca en el primero")
	var van: int = hud._suben_van.size()
	await apretar(EQUIS)
	ok(hud._suben_van.size() != van, "✕ sube o baja a uno")
	await apretar(EQUIS)
	ok(hud._suben_van.size() == van and hud.riders_open(), "y otra vez lo deja como estaba, sin salir")
	for i in 5:
		await apretar(ABAJO)
	ok(hud._foco == hud._suben_ok, "abajo de todo, el botón")
	await apretar(EQUIS)
	await cuadros(5)
	ok(not hud.riders_open(), "✕ ahí confirma")

	# --- volver al teclado ---
	var raton := InputEventMouseMotion.new()
	raton.relative = Vector2(5, 0)
	raton.position = Vector2(20, 20)
	root.push_input(raton)
	await cuadros(3)
	ok(hud.mando == "teclado" and hud._ficha_ver.text.contains("F"), "al mover el ratón, la interfaz vuelve a nombrar las teclas")
	ok(Mando.familia("Xbox Wireless Controller") == "xbox" and Mando.familia("Wireless Controller (STANDARD GAMEPAD Vendor: 054c Product: 0ce6)") == "ps" and Mando.familia("Nintendo Switch Pro Controller") == "nintendo", "y conoce los mandos por su nombre")

	limpiar()
	print("comprobaciones: %d · fallas: %d" % [cuenta, fallas])
	quit(1 if fallas > 0 else 0)
