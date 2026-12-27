extends SceneTree
# Maneja el juego con entradas de verdad (ratón y teclado, como llegan del sistema) y
# comprueba que la interfaz responde: ficha con retrato al pasar el cursor, elegir y mover
# una pieza, menú, cancelar, teclado, botones, fin de turno, guardado y continuar.
#
#   xvfb-run -a godot --path godot --rendering-driver opengl3 --resolution 1280x800 \
#     --fixed-fps 60 --script res://tests/interfaz.gd

const Game = preload("res://src/core/game.gd")

var main: Node
var fallas := 0


func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	# No dibuja: solo importa la lógica. Necesita --fixed-fps 60.
	RenderingServer.render_loop_enabled = false
	_correr()


func cuadros(n: int) -> void:
	for i in n:
		await process_frame


func ok(cond: bool, que: String) -> void:
	print(("  bien   " if cond else "  FALLA  ") + que)
	if not cond:
		fallas += 1


func hasta(modo: String, tope: int = 6000) -> void:
	for i in tope:
		if main.mode == modo and not main.hud.talking():
			return
		if main.hud.talking():
			main.hud.avanzar()
		await process_frame


# dónde cae una casilla en la pantalla
func en_pantalla(x: int, y: int) -> Vector2:
	var q: Vector3 = main.tablero.project(x + 0.5, main.tablero.surf(x, y), y + 0.5)
	return Vector2(q.x, q.y)


func mover_raton(p: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = p
	e.global_position = p
	Input.parse_input_event(e)
	await cuadros(2)


func clic(p: Vector2, boton: int = MOUSE_BUTTON_LEFT) -> void:
	await mover_raton(p)
	for apretado in [true, false]:
		var e := InputEventMouseButton.new()
		e.position = p
		e.global_position = p
		e.button_index = boton
		e.pressed = apretado
		e.button_mask = MOUSE_BUTTON_MASK_LEFT if apretado and boton == MOUSE_BUTTON_LEFT else 0
		Input.parse_input_event(e)
		await cuadros(2)


func tecla(codigo: int) -> void:
	for apretada in [true, false]:
		var e := InputEventKey.new()
		e.keycode = codigo
		e.physical_keycode = codigo
		e.pressed = apretada
		Input.parse_input_event(e)
		await cuadros(2)


func clic_en(control: Control) -> void:
	await clic(control.get_global_rect().get_center())


func _correr() -> void:
	await cuadros(10)
	var hud = main.hud
	var tab = main.tablero
	ok(main.mode == "title" and hud._titulo.visible, "arranca en la pantalla de título")
	main.clear_save()

	# empezar con el botón
	var empezar: Button = null
	for b in hud._titulo.find_children("*", "Button", true, false):
		if b.text == "Empezar":
			empezar = b
	await clic_en(empezar)
	await cuadros(5)
	ok(not hud._titulo.visible and hud.talking(), "Empezar abre la partida con el diálogo inicial")
	await hasta("idle")
	ok(main.mode == "idle" and main.s.turn == 1, "después del diálogo queda el turno del jugador")

	# pasar el cursor por Lena: ficha con su retrato de origami
	var lena: Dictionary = Game.unit_by_id(main.s, "lena")
	tab.focus(lena.x, lena.y, true)
	await cuadros(60)
	await mover_raton(en_pantalla(lena.x, lena.y))
	ok(hud.shown != null and hud.shown.id == "lena", "pasar el cursor por Lena muestra su ficha")
	ok(hud._retrato.texture != null and hud._retrato.texture.resource_path.ends_with("retratos/lena.webp"), "la ficha de Lena muestra el retrato de origami")
	ok(tab.is_piece(lena), "Lena es una pieza 3D en el tablero")

	# elegirla: se levanta; llevarla a otra casilla y soltarla abre el menú
	await clic(en_pantalla(lena.x, lena.y))
	ok(main.mode == "move" and main.sel.id == "lena" and tab.is_held("lena"), "un clic la elige y la levanta")
	ok(hud._retrato.texture.resource_path.ends_with("retratos/lena.webp"), "elegida, sigue mostrando el retrato")
	var destino := []
	for k in main.stops:
		if absi(Game.key_x(k) - lena.x) + absi(Game.key_y(k) - lena.y) == 2:
			destino = [Game.key_x(k), Game.key_y(k)]
	var x0: int = lena.x
	var y0: int = lena.y
	await mover_raton(en_pantalla(destino[0], destino[1]))
	await cuadros(30)
	ok(absf(tab.views.lena.x - destino[0]) + absf(tab.views.lena.y - destino[1]) < 0.3, "la pieza va por el aire hasta la casilla señalada")
	await clic(en_pantalla(destino[0], destino[1]))
	await hasta("menu")
	await cuadros(5)
	ok(main.mode == "menu" and hud.menu_open() and lena.x == destino[0] and lena.y == destino[1], "soltarla abre el menú de acciones")
	ok(not tab.is_held("lena"), "la pieza quedó apoyada")

	# Esc deshace el movimiento; otro Esc suelta la selección
	await tecla(KEY_ESCAPE)
	ok(main.mode == "move" and lena.x == x0 and lena.y == y0, "Esc deshace el movimiento")
	await tecla(KEY_ESCAPE)
	await cuadros(20)
	ok(main.mode == "idle" and main.sel == null, "otro Esc suelta la figura")

	# teclado: Tab elige, flechas mueven el cursor, Enter confirma, el menú se maneja con flechas
	await tecla(KEY_TAB)
	ok(main.mode == "move" and main.sel != null, "Tab elige la siguiente figura")
	var elegida: Dictionary = main.sel
	var antes: Array = tab.hl.cursor.duplicate()
	await tecla(KEY_UP)
	ok(tab.hl.cursor != antes, "las flechas mueven el cursor")
	await tecla(KEY_DOWN)
	await tecla(KEY_ENTER)
	await hasta("menu")
	await cuadros(5)
	ok(main.mode == "menu", "Enter sobre la figura abre su menú")
	var n: int = hud._menu_items.size()
	for i in n - 1:
		await tecla(KEY_DOWN)
	ok(hud._menu_i == n - 1, "las flechas recorren el menú")
	await tecla(KEY_UP)
	ok(hud._menu_items[hud._menu_i].id == "wait", "queda en Esperar")
	await tecla(KEY_ENTER)
	await hasta("idle")
	ok(elegida.acted, "Enter confirma la acción: la figura ya actuó")

	# cámara: rueda, Q/E y arrastre
	var zoom: float = tab.cam.zoom
	var rueda := InputEventMouseButton.new()
	rueda.position = Vector2(640, 400)
	rueda.button_index = MOUSE_BUTTON_WHEEL_UP
	rueda.pressed = true
	Input.parse_input_event(rueda)
	await cuadros(3)
	ok(tab.cam.zoom > zoom, "la rueda acerca")
	await tecla(KEY_E)
	ok(is_equal_approx(tab.cam.yaw_to, PI / 2), "E gira la cámara")
	await tecla(KEY_Q)
	await cuadros(40)

	# botones de la barra
	var peligro: Button = hud._btn_peligro
	await clic_en(peligro)
	ok(main.danger and tab.hl.danger != null, "el botón Zona de peligro la muestra")
	await clic_en(peligro)
	ok(not main.danger and tab.hl.danger == null, "y la oculta")
	await clic_en(hud._btn_velocidad)
	ok(tab.speed == 2.0, "el botón de velocidad acelera las animaciones")

	# un clic sobre un panel no llega al mapa
	var modo: String = main.mode
	var sel = main.sel
	await clic(Vector2(1100, 300))
	ok(main.mode == modo and is_same(main.sel, sel), "un clic sobre la ficha no toca el mapa")

	# fin del turno: pide confirmar y después corren los vecinos, la Guardia y el derrumbe
	await clic_en(hud._btn_fin)
	ok(hud.end_armed() and main.mode == "idle", "Fin del turno pide confirmar si quedan figuras")
	await clic_en(hud._btn_fin)
	await cuadros(5)
	ok(main.mode == "busy", "el segundo clic cierra el turno")
	for i in 20000:
		if main.mode == "idle" and main.s.turn == 2:
			break
		await process_frame
	ok(main.mode == "idle" and main.s.turn == 2 and main.s.fallen == main.s.fallPerTurn, "vuelve el turno del jugador con el fondo ya caído")
	ok(tab.view_fallen == main.s.fallen, "el tablero quitó las filas caídas")

	# guardado y continuar
	var guardada = main.load_save()
	ok(guardada != null and guardada.turn == 2, "la partida quedó guardada al empezar el turno")
	var huella := JSON.stringify(main.s)
	main.show_title()
	await cuadros(5)
	ok(hud._titulo.visible and hud._btn_continuar.visible, "el título ofrece continuar")
	await clic_en(hud._btn_continuar)
	await hasta("idle")
	ok(main.mode == "idle" and JSON.stringify(main.s) == huella, "Continuar retoma la partida tal cual estaba")

	# reiniciar pregunta antes
	await clic_en(hud.find_children("*", "Button", true, false).filter(func(b): return b.text == "Reiniciar")[0])
	await cuadros(3)
	ok(hud.asking(), "Reiniciar pregunta antes")
	await tecla(KEY_ESCAPE)
	await cuadros(3)
	ok(not hud.asking() and main.s.turn == 2, "y se puede decir que no")

	# ayuda
	await clic_en(hud.find_children("*", "Button", true, false).filter(func(b): return b.text == "Ayuda")[0])
	await cuadros(3)
	ok(hud.help_open(), "Ayuda abre la explicación")
	await tecla(KEY_ESCAPE)
	ok(not hud.help_open(), "Esc la cierra")

	main.clear_save()
	print("fallas: ", fallas)
	quit(fallas)
