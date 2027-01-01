extends SceneTree
# Una partida jugada solo con el mando: el título (campaña, capítulo, ayuda, logros, empezar),
# los diálogos, elegir, mover, el menú, la ficha de detalle, atacar, el menú del mapa, pasar
# el turno, girar, quiénes suben al carro y la pantalla final. Todo entra como entraría de un
# mando de verdad, por el viewport, así también se ve que nada de la interfaz se lo coma.
#
#   godot --headless --path godot --fixed-fps 60 --script res://tests/mando.gd

const Data = preload("res://src/data/data.gd")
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
		if a.begins_with("cimbel.") or a.begins_with("lastre.") or a.begins_with("mandos."):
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


# Con la ficha de Quiroga abierta: △ otra vez, y la cruceta va de un dato a otro.
func recorrer_los_datos(hud) -> void:
	var det = hud._det
	await apretar(TRIANGULO)
	ok(hud.detail_open() and hud.inspecting() and det._panel.visible and not det._izq.visible, "△ otra vez recorre los datos, y la explicación va en el lugar de la historia")
	var primero: String = det.mira
	var vistos := {}
	for i in det.items.size():
		vistos[det.mira] = true
		var textos := _textos(det._panel)
		if textos.size() < 3 or textos.any(func(x): return x.contains("%d") or x.contains("%s")):
			ok(false, "%s se explica: %s" % [det.mira, textos])
		await apretar(ABAJO)
	ok(det.mira == primero and vistos.size() == det.items.size() and vistos.has("clase") and vistos.has("arma") and not vistos.has("lealtad"), "la cruceta pasa por todos y vuelve al primero (el capitán no lleva lealtad): %s" % [vistos.keys()])
	await apretar(ARRIBA)
	ok(det.mira == det.items[-1].que, "hacia arriba, el último")
	await apretar(EQUIS)
	ok(hud.inspecting(), "✕ ahí no hace nada")
	# la lealtad, en la de otro
	Game._sumar_lealtad(main.s, {"nico": -0.5}, "Un motivo de prueba")
	for i in 12:
		if main._en_detalle.id == "nico":
			break
		await gatillo(JOY_AXIS_TRIGGER_RIGHT)
		await cuadros(4)
	ok(main._en_detalle.id == "nico" and hud.inspecting(), "R2 pasa de ficha sin dejar de recorrer")
	for i in 20:
		if det.mira == "lealtad":
			break
		await apretar(ABAJO)
	var de_nico := _textos(det._panel)
	ok(det.mira == "lealtad" and de_nico.has("Un motivo de prueba") and de_nico.has("−0,5") and de_nico.has("Capítulo 1 · El quinto golpe") and de_nico.has("Al empezar la campaña"), "la lealtad cuenta qué la movió, cuánto y en qué capítulo: %s" % [de_nico])
	main.s.motivos.pop_back()
	await apretar(CIRCULO)
	ok(hud.detail_open() and not hud.inspecting() and det._izq.visible, "○ vuelve a la ficha")
	# con el puntero: tocar un dato lo señala; tocar afuera lo deja
	var clic := func(p: Vector2) -> void:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = true
		e.position = p
		det._puntero(e)
	clic.call(det._marco(1).get_center())
	ok(det.mira == "vida", "un clic en la vida la explica")
	clic.call(det.size / 2)
	ok(hud.detail_open() and not hud.inspecting(), "y un clic afuera vuelve a la ficha")
	for i in 12:
		if main._en_detalle.id == "quiroga":
			break
		await gatillo(JOY_AXIS_TRIGGER_RIGHT)
		await cuadros(4)


func _textos(n: Node) -> Array:
	var out := []
	if n is Label:
		out.append(str(n.text))
	for h in n.get_children():
		out.append_array(_textos(h))
	return out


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


# En el título, con la cruceta, hasta el botón que empieza con ese texto: abajo de todo y de ahí
# hacia la izquierda (los botones ocupan dos renglones).
func ir_al_boton(texto: String) -> void:
	for i in 8:
		await apretar(ABAJO)
	for i in 3:
		await apretar(DER)
	for i in 8:
		if main.hud._foco.text.begins_with(texto):
			return
		await apretar(IZQ)


# Aprieta en un punto y suelta en otro, pasando por el medio.
func arrastrar(de: Vector2, a: Vector2) -> void:
	for abajo in [true, false]:
		if not abajo and a != de:
			for i in 4:
				var m := InputEventMouseMotion.new()
				m.position = de.lerp(a, (i + 1) / 4.0)
				m.global_position = m.position
				m.relative = (a - de) / 4.0
				m.button_mask = MOUSE_BUTTON_MASK_LEFT
				root.push_input(m, true)
				await cuadros(1)
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = abajo
		e.position = de if abajo else a
		e.global_position = e.position
		root.push_input(e, true)
		await cuadros(2)
	await cuadros(20)


# El plano de los logros: con la cruceta se llega a todos y la vista los sigue; la palanca derecha lo
# recorre; L1 y R1 alejan y acercan; ✕ abre lo que se sabe del elegido. Con el puntero se arrastra.
func el_plano_de_los_logros() -> void:
	var hud = main.hud
	var tab = hud._logros_plano
	var todos: Array = Data.LOGROS.map(func(l): return str(l.id))
	var en_pantalla := func(id: String) -> Vector2: return tab.boton(id).get_global_rect().get_center()
	ok(hud._foco == tab.boton(tab.elegido) and not hud._lugar_del_foco().has_area(), "el foco es la insignia elegida, encendida y sin marco")
	ok(tab._botones.size() == 37 and todos.all(func(id): return tab.boton(id).visible), "están los 37 en un solo plano")
	ok(not hud._logros_panel.visible and hud._logros_teclas.visible, "abre sin ninguna ficha, y dice con qué se recorre: %s" % hud._logros_teclas.text)
	for desde in todos:
		var vistas := [desde]
		for id in vistas:
			for d in [[1, 0], [-1, 0], [0, 1], [0, -1]]:
				tab.elegir(id)
				var otra: String = tab.vecina(d[0], d[1])
				if otra != "" and not vistas.has(otra): vistas.append(otra)
		if vistas.size() != 37: ok(false, "desde %s no se llega a todos: %d" % [desde, vistas.size()])
	for l in Data.LOGROS:
		if tab.boton(l.id).size.x != float(Data.PLANO.lados[int(l.dificultad) - 1]): ok(false, "%s no tiene el tamaño de su dificultad" % l.id)
	ok(tab.boton("nuevoOficio").size.x > tab.boton("cosechaCompleta").size.x * 2.5, "la más difícil, más del doble que la más fácil")
	# la cruceta
	tab.elegir(todos[0])
	await cuadros(60)
	var hacia := DER if tab.vecina(1, 0) != "" else IZQ
	await apretar(hacia)
	await hasta_que(func(): return tab.centro.is_equal_approx(tab._centro_va))
	ok(tab.elegido != todos[0] and hud._foco == tab.boton(tab.elegido) and tab.centro.is_equal_approx(tab.lugar(tab.elegido)), "la cruceta pasa de uno a otro, y el plano lo sigue: %s" % tab.elegido)
	ok(hud.logros_open() and not hud._logros_panel.visible, "sin abrir nada")
	# la palanca derecha
	var antes: Vector2 = tab.centro
	var rumbo: int = main.tablero.rumbo if "rumbo" in main.tablero else 0
	eje(JOY_AXIS_RIGHT_X, 1.0 if antes.x < 0 else -1.0)
	await cuadros(25)
	eje(JOY_AXIS_RIGHT_X, 0.0)
	await cuadros(5)
	ok(absf(tab.centro.x - antes.x) > 5 and absf(tab.centro.y - antes.y) < 1, "la palanca derecha lo recorre: de %s a %s" % [antes, tab.centro])
	ok(not "rumbo" in main.tablero or main.tablero.rumbo == rumbo, "y no gira la cámara del juego")
	# lejos y cerca
	var z: float = tab._zoom_va
	await apretar(JOY_BUTTON_RIGHT_SHOULDER)
	var cerca: float = tab._zoom_va
	await apretar(JOY_BUTTON_LEFT_SHOULDER, 2)
	ok(cerca > z and tab._zoom_va < z, "R1 acerca y L1 aleja: %s" % [[z, cerca, tab._zoom_va]])
	await apretar(JOY_BUTTON_LEFT_SHOULDER, 8)
	await hasta_que(func(): return is_equal_approx(tab.zoom, tab._zoom_va))
	tab._centro_va = tab._borde.get_center()
	await hasta_que(func(): return tab.centro.is_equal_approx(tab._centro_va))
	ok(todos.all(func(id): return tab.get_global_rect().encloses(tab.boton(id).get_global_rect())), "del todo lejos entran todos")
	# ✕ y ○
	tab.elegir("popaCerrada")
	await apretar(EQUIS)
	ok(hud._logros_panel.visible and _textos(hud._logros_panel) == ["Sin descubrir"], "✕ abre la ficha: %s" % [_textos(hud._logros_panel)])
	await apretar(hacia)
	ok(tab.elegido != "popaCerrada" and hud._logro_abierto == tab.elegido and hud._logros_panel.visible, "con la ficha abierta, pasar a otro cuenta de ese")
	await apretar(CIRCULO)
	ok(hud.logros_open() and not hud._logros_panel.visible, "○ cierra primero la ficha")
	await apretar(EQUIS, 2)
	ok(not hud._logros_panel.visible and hud.logros_open(), "✕ otra vez también la cierra")
	# el puntero
	tab.elegir("popaCerrada")
	await hasta_que(func(): return tab.centro.is_equal_approx(tab._centro_va))
	await arrastrar(en_pantalla.call("popaCerrada"), en_pantalla.call("popaCerrada"))
	ok(hud._logros_panel.visible and hud._logro_abierto == "popaCerrada", "tocar una insignia abre su ficha")
	var libre := Vector2.ZERO                       # un lugar del plano sin insignias
	for y in range(200, 600, 20):
		for x in range(40, 700, 20):
			if libre == Vector2.ZERO and [Vector2(0, 0), Vector2(25, 0), Vector2(-25, 0), Vector2(0, 25), Vector2(0, -25)].all(func(d): return tab.en_el_punto(Vector2(x, y) + d) == ""): libre = Vector2(x, y)
	await arrastrar(libre, libre)
	ok(hud.logros_open() and not hud._logros_panel.visible, "tocar donde no hay nada cierra la ficha, no la pantalla: %s" % libre)
	await hasta_que(func(): return tab.centro.is_equal_approx(tab._centro_va))
	antes = en_pantalla.call("popaCerrada")
	var cual: String = tab.elegido
	await arrastrar(antes, antes + Vector2(-150, 60))
	var corrida: Vector2 = en_pantalla.call("popaCerrada") - antes
	ok(corrida.x < -100 and corrida.y > 30 and not hud._logros_panel.visible and tab.elegido == cual, "arrastrar mueve el plano sin abrir nada, aunque se empiece sobre una insignia: %s" % corrida)
	ok(tab.centro.clamp(tab._borde.position, tab._borde.end).is_equal_approx(tab.centro), "y no se pierden de vista")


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
	for i in 10:
		vistos[hud._btn_cap.find(hud._foco)] = true
		await apretar(DER)
	ok(vistos.size() == 9, "hacia la derecha se pasa por los nueve, aunque ocupen dos renglones: %s" % [vistos.keys()])
	await apretar(EQUIS)
	ok(main.cap == 8, "y ✕ elige el último")
	for i in 9:
		await apretar(IZQ)
	await apretar(EQUIS)
	ok(main.cap == 0, "de vuelta al 1")
	await apretar(CIRCULO)
	ok(hud.title_open(), "○ en el título no hace nada")
	for que in [["_titulo_ayuda", "Cómo se juega", func(): return hud.help_open()], ["_titulo_elencos", "Elencos", func(): return hud.elencos_open()], ["_titulo_logros", "Logros", func(): return hud.logros_open()]]:
		await ir_al_boton(que[1])
		await apretar(EQUIS)
		await cuadros(20)
		ok(que[2].call(), "se abre %s" % que[1])
		if que[1] == "Cómo se juega":
			var antes: int = hud._ayuda_rollo.scroll_vertical
			await apretar(ABAJO, 3)
			ok(hud._ayuda_rollo.scroll_vertical > antes or hud._ayuda_rollo.get_v_scroll_bar().max_value <= hud._ayuda_rollo.size.y, "la cruceta desliza el texto")
		if que[1] == "Logros":
			await el_plano_de_los_logros()
		await apretar(CIRCULO)
		await cuadros(20)
		ok(not que[2].call() and hud.title_open(), "y ○ la cierra")
	await ir_al_boton("Empezar")
	ok(hud._foco == hud._btn_empezar, "hacia la izquierda se llega a Empezar")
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
	await recorrer_los_datos(hud)
	await gatillo(JOY_AXIS_TRIGGER_RIGHT)
	await apretar(CIRCULO)
	await cuadros(30)
	var en: Dictionary = Game.unit_by_id(s, otra)
	ok(not hud.detail_open() and tab.hl.cursor == [en.x, en.y] and main.mode == "idle", "○ la cierra, con el cursor en el último que se miró")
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
	var girada: int = tab.frente()
	await apretar(JOY_BUTTON_LEFT_SHOULDER)
	await cuadros(60)
	ok(tab.frente() == frente, "L1 la devuelve")
	var alto: float = tab.zoom_goal()
	eje(JOY_AXIS_RIGHT_X, 0.6)
	eje(JOY_AXIS_RIGHT_X, 1.0)
	await cuadros(90)
	ok(posmod(tab.frente() - frente, 4) == posmod(girada - frente, 4), "la palanca derecha hacia la derecha gira lo mismo que R1, y una sola vez aunque se la sostenga")
	eje(JOY_AXIS_RIGHT_X, 0.0)
	eje(JOY_AXIS_RIGHT_X, -1.0)
	await cuadros(60)
	ok(tab.frente() == frente, "y hacia la izquierda, lo mismo que L1")
	eje(JOY_AXIS_RIGHT_X, 0.0)
	eje(JOY_AXIS_RIGHT_Y, -0.9)
	eje(JOY_AXIS_RIGHT_X, 0.6)
	await cuadros(3)
	ok(tab.frente() == frente, "en diagonal manda el lado hacia el que más empuja")
	eje(JOY_AXIS_RIGHT_Y, 0.0)
	eje(JOY_AXIS_RIGHT_X, 0.0)
	tab.set_zoom(alto)
	await cuadros(40)
	var z: float = tab.zoom_goal()
	eje(JOY_AXIS_RIGHT_Y, -1.0)
	await cuadros(20)
	eje(JOY_AXIS_RIGHT_Y, 0.0)
	await cuadros(5)
	var cerca: float = tab.zoom_goal()
	ok(cerca > z * 1.2, "la palanca derecha hacia arriba acerca la cámara (%.0f → %.0f)" % [z, cerca])
	await cuadros(20)
	ok(is_equal_approx(tab.zoom_goal(), cerca), "al soltarla, para")
	eje(JOY_AXIS_RIGHT_Y, 1.0)
	await cuadros(20)
	eje(JOY_AXIS_RIGHT_Y, 0.0)
	await cuadros(5)
	ok(tab.zoom_goal() < cerca / 1.2, "y hacia abajo la aleja")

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

	# --- la vista previa del capítulo 7 ---
	main.elegir_capitulo(6)
	main.new_game(7)
	ok(await hasta_que(func():
		if (hud.talking() or hud.choosing()) and Engine.get_process_frames() % 6 == 0:
			apretar(EQUIS)
		return main.mode == "previa", 12000), "en el capítulo 7 primero se ve el mapa")
	await cuadros(5)
	var de: Array = main.tablero.hl.cursor.duplicate()
	await apretar(DER)
	ok(main.tablero.hl.cursor != de, "la cruceta mueve el cursor")
	await apretar(EQUIS)
	await cuadros(5)
	ok(main.mode == "map" and hud._menu_items[0].id == "elegir", "✕ en una casilla vacía abre el menú")
	await apretar(EQUIS)
	await cuadros(8)
	ok(hud.riders_open(), "y otra vez, a elegir")
	await apretar(CIRCULO)
	await cuadros(8)
	ok(main.mode == "previa", "○ vuelve al mapa")
	await apretar(EQUIS)
	await cuadros(5)
	await apretar(EQUIS)
	await cuadros(8)
	for i in 6:
		if hud._foco == hud._suben_ok:
			break
		await apretar(ABAJO)
	if hud._foco == hud._suben_mapa:
		await apretar(DER)
	ok(hud._foco == hud._suben_ok, "con la cruceta se llega al botón de bajar: %s" % (hud._foco.text if hud._foco != null else ""))
	await apretar(EQUIS)
	await cuadros(8)
	ok(not hud.riders_open() and not main._en_previa, "y ✕ confirma")

	await _otros_mandos()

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


# ---------- los mandos que no llegan ordenados ----------

func boton_de(aparato: int, cual: int, baja: bool = true) -> void:
	var e := InputEventJoypadButton.new()
	e.device = aparato
	e.button_index = cual as JoyButton
	e.pressed = baja
	root.push_input(e)


func toque_de(aparato: int, cual: int) -> void:
	boton_de(aparato, cual, true)
	await cuadros(2)
	boton_de(aparato, cual, false)
	await cuadros(2)


func eje_de(aparato: int, cual: int, valor: float) -> void:
	var e := InputEventJoypadMotion.new()
	e.device = aparato
	e.axis = cual as JoyAxis
	e.axis_value = valor
	root.push_input(e)


# La cruceta de un navegador: un eje que da la vuelta en siete pasos, y suelta queda en 1,2857.
func cruceta_de(aparato: int, paso: int) -> void:
	eje_de(aparato, 9, -1.0 + paso * 2.0 / 7.0)
	await cuadros(2)
	eje_de(aparato, 9, 1.2857)
	await cuadros(2)


# Qué teclas hace un mando con cada botón, de 0 a n, sin jugar: mira sus mandadas.
func acciones(m, aparato: int, n: int) -> Array:
	var r := []
	for i in n:
		r.append(",".join(m._aparatos[aparato].botones.get(i, []).map(func(x): return x[0])))
	return r


func _otros_mandos() -> void:
	var m = main.mando
	var hud = main.hud
	var tab = main.tablero
	await hasta("idle")                                      # que termine de empezar el capítulo que estaba en curso
	main.elegir_capitulo(0)
	main.new_game(7)
	await hasta_que(func(): return hud.talking(), 900)
	ok(await hasta("idle"), "otra partida, para probar otros mandos")
	var s: Dictionary = main.s

	# uno que no está en la tabla: △ ○ ✕ □ son 0 1 2 3, y la cruceta es el eje 9
	m.presentar(3, "Joystick genérico (Vendor: ffff Product: fff1)", "MacOSXfffffff1", false)
	ok(acciones(m, 3, 10) == ["ficha", "volver", "confirmar", "peligro", "girar_izq", "girar_der", "anterior", "siguiente", "", "menu"], "un mando desconocido toma el orden más común: △ ○ ✕ □ L1 R1 L2 R2")
	var quiroga: Dictionary = Game.unit_by_id(s, "quiroga")
	await ir_a(quiroga.x, quiroga.y)
	eje_de(3, 9, 1.2857)
	await cuadros(2)
	ok(tab.hl.cursor == [quiroga.x, quiroga.y], "con la cruceta suelta el cursor no se mueve")
	var ejes: Dictionary = tab.screen_dirs()
	for par in [[0, ejes.up, "arriba"], [4, [-ejes.up[0], -ejes.up[1]], "abajo"], [2, ejes.right, "derecha"], [6, [-ejes.right[0], -ejes.right[1]], "izquierda"]]:
		var antes: Array = tab.hl.cursor
		await cruceta_de(3, par[0])
		var ahora: Array = tab.hl.cursor
		ok(ahora[0] - antes[0] == par[1][0] and ahora[1] - antes[1] == par[1][1], "su cruceta mueve el cursor hacia %s" % par[2])
	var pasos := 0
	var ultimo: Array = tab.hl.cursor
	eje_de(3, 9, -1.0)
	for i in 50:
		await process_frame
		if tab.hl.cursor != ultimo:
			pasos += 1
			ultimo = tab.hl.cursor
	eje_de(3, 9, 1.2857)
	await cuadros(30)
	ok(pasos >= 3 and tab.hl.cursor == ultimo, "y apretada sigue sola (%d), hasta que se la suelta" % pasos)
	var habia: bool = main.danger
	await toque_de(3, 3)
	ok(main.danger != habia, "su □ muestra la zona de peligro")
	await toque_de(3, 3)
	await ir_a(quiroga.x, quiroga.y)
	await toque_de(3, 0)
	await cuadros(30)
	ok(hud.detail_open() and tab.a_solas == "quiroga", "su △ muestra la ficha")
	await toque_de(3, 1)
	await cuadros(30)
	ok(not hud.detail_open(), "su ○ la cierra")
	await toque_de(3, 2)
	await cuadros(20)
	ok(main.mode == "move" and main.sel.id == "quiroga", "y su ✕ elige a la pieza")
	await toque_de(3, 1)
	await cuadros(20)
	var frente: int = tab.frente()
	await toque_de(3, 5)
	await cuadros(60)
	var girado: int = tab.frente()
	await toque_de(3, 4)
	await cuadros(60)
	ok(girado != frente and tab.frente() == frente, "su R1 gira la cámara, y su L1 la devuelve")
	var z: float = tab.zoom_goal()
	eje_de(3, 5, -1.0)
	await cuadros(20)
	eje_de(3, 5, 0.0)
	await cuadros(5)
	ok(tab.zoom_goal() > z * 1.2, "su palanca derecha acerca la cámara, aunque llegue por el quinto eje")
	eje_de(3, 5, 1.0)
	await cuadros(20)
	eje_de(3, 5, 0.0)
	await cuadros(5)
	eje_de(3, 2, 1.0)
	await cuadros(60)
	ok(tab.frente() == girado, "y hacia la derecha la gira")
	eje_de(3, 2, 0.0)
	eje_de(3, 2, -1.0)
	await cuadros(60)
	ok(tab.frente() == frente, "y hacia la izquierda la devuelve")
	eje_de(3, 2, 0.0)

	# los de la tabla, por fabricante y producto, vengan como vengan escritos
	m.presentar(4, "Twin USB Joystick (Vendor: 0810 Product: 0001)", "Windows08100001", false)
	ok(acciones(m, 4, 8) == ["ficha", "volver", "confirmar", "peligro", "anterior", "siguiente", "girar_izq", "girar_der"], "de un adaptador de PS2 conocido se sabe que L2 y R2 van antes que L1 y R1")
	ok(m.forma_de("0300000010080000010000000000000", "") == "" and m.forma_de("03000000100800000100000000000000", "") == m.forma_de("Windows08100001", ""), "también por el código que le da SDL")
	m.presentar(5, "0e8f-0003-USB Joystick", "Linux0e8f0003", false)
	ok(m._aparatos[5].perfil.arriba[0][0] == "e" and m._aparatos[5].perfil.arriba[0][2] == -1, "en Linux la cruceta son dos ejes comunes")
	ok(Mando.paso_de_cruceta(-1.0) == 0 and Mando.paso_de_cruceta(-0.428571) == 2 and Mando.paso_de_cruceta(0.142857) == 4 and Mando.paso_de_cruceta(0.714286) == 6 and Mando.paso_de_cruceta(1.2857) == -1 and Mando.paso_de_cruceta(0.0) == -1 and Mando.paso_de_cruceta(3.28571) == -1, "la cruceta se lee bien en cada paso, y suelta no es ninguno")

	# configurarlo a mano, desde el menú del mapa: con los botones en cualquier orden
	m.presentar(3, "Joystick raro (Vendor: ffff Product: fff2)", "MacOSXfffffff2", false)
	await toque_de(3, 9)
	await cuadros(5)
	ok(hud.menu_open() and hud._menu_items.any(func(it): return it.id == "pad"), "con un mando conectado, el menú del mapa deja configurarlo")
	ok(await del_menu("pad"), "se elige")
	await cuadros(5)
	ok(hud.mapeo_open() and m.configurando() and hud._mapeo_dibujo.accion == "confirmar", "y pide el botón de confirmar")
	await toque_de(3, 7)                                     # confirmar
	ok(hud._mapeo_dibujo.accion == "volver", "al apretarlo pasa al de volver")
	await toque_de(3, 7)
	ok(hud._mapeo_dibujo.accion == "volver" and hud._mapeo_nota.text.contains("ya se usó"), "uno repetido no vale")
	await toque_de(3, 6)                                     # volver
	await toque_de(3, 5)                                     # ficha
	await toque_de(3, 6)
	ok(hud._mapeo_dibujo.accion == "ficha", "con el de volver se retrocede un paso")
	await toque_de(3, 5)
	await toque_de(3, 4)                                     # peligro
	for paso in [0, 4, 6, 2]:                               # arriba, abajo, izquierda, derecha
		await cruceta_de(3, paso)
	ok(hud._mapeo_dibujo.accion == "girar_izq", "la cruceta se toma en sus cuatro direcciones")
	await toque_de(3, 0)
	await toque_de(3, 1)
	# un gatillo que es botón y eje a la vez, y que suelto está en -1
	for g in [[10, 3], [11, 4]]:
		eje_de(3, g[1], -1.0)
	await cuadros(2)
	for g in [[10, 3], [11, 4]]:
		eje_de(3, g[1], -0.8)
		boton_de(3, g[0], true)
		eje_de(3, g[1], 0.2)
		eje_de(3, g[1], 1.0)
		await cuadros(2)
		eje_de(3, g[1], 0.1)
		boton_de(3, g[0], false)
		eje_de(3, g[1], -1.0)
		await cuadros(2)
	ok(hud._mapeo_dibujo.accion == "menu" and m._nuevo.siguiente == [["b", 11]], "un gatillo que llega de dos maneras cuenta una sola vez")
	await toque_de(3, 8)
	await toque_de(3, 7)                                     # las dos de la palanca derecha se omiten, con el de confirmar
	ok(hud._mapeo_dibujo.accion == "gira", "de la palanca derecha se piden los dos sentidos")
	await toque_de(3, 7)
	ok(m._paso == Mando.PASOS.size(), "un paso se puede omitir")
	m._avanzar(-2)
	for n in [5, 2]:
		eje_de(3, n, 1.0)
		await cuadros(2)
		eje_de(3, n, 0.0)
		await cuadros(2)
	ok(m._paso == Mando.PASOS.size() and hud._mapeo_txt.text.contains("Listo"), "al terminar avisa que quedó guardado")
	await toque_de(3, 7)
	ok(not hud.mapeo_open() and not m.configurando(), "y cualquier botón lo cierra")
	main.set_mode("idle")
	await ir_a(quiroga.x, quiroga.y)
	await toque_de(3, 5)
	await cuadros(30)
	ok(hud.detail_open(), "el botón elegido para la ficha la muestra")
	await toque_de(3, 6)
	await cuadros(30)
	ok(not hud.detail_open(), "y el elegido para volver, la cierra")
	m._elegidos = null                                       # como al volver otro día
	m.presentar(3, "Joystick raro (Vendor: ffff Product: fff2)", "MacOSXfffffff2", false)
	ok(acciones(m, 3, 9) == ["girar_izq", "girar_der", "", "", "peligro", "ficha", "volver", "confirmar", "menu"], "queda guardado para la próxima vez")
	var desde: Array = tab.hl.cursor
	await cruceta_de(3, 0)
	ok(tab.hl.cursor != desde, "con su cruceta")
	ok(m._aparatos[3].perfil.gira[0][0] == "e" and int(m._aparatos[3].perfil.gira[0][1]) == 2, "y con su palanca derecha")
	m._elegidos[m._aparatos[3].clave].erase("gira")          # uno guardado cuando la palanca derecha no giraba
	m.presentar(3, "Joystick raro (Vendor: ffff Product: fff2)", "MacOSXfffffff2", false)
	ok(m._aparatos[3].perfil.gira == [["e", 2, 1]], "a lo que se guardó antes de que girara se le suma lo que trae el mando: %s" % [m._aparatos[3].perfil.gira])
	m.configurar()
	await cuadros(3)
	ok(hud._mapeo_fabrica.visible, "si ya se lo configuró, se puede volver a como venía")
	hud._mapeo_fabrica.pressed.emit()
	await cuadros(3)
	ok(not hud.mapeo_open() and acciones(m, 3, 4) == ["ficha", "volver", "confirmar", "peligro"], "y vuelve")
	m.configurar()
	await cuadros(3)
	main.atras()
	ok(not hud.mapeo_open() and not m.configurando() and acciones(m, 3, 4) == ["ficha", "volver", "confirmar", "peligro"], "cancelar no cambia nada")
	for n in [3, 4, 5]:
		m._aparatos.erase(n)
