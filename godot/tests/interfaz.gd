extends SceneTree
# Maneja el juego con entradas de verdad (ratón y teclado, como llegan del sistema) y
# comprueba que la interfaz responde: la pantalla limpia mientras no se toca nada, la
# mini ficha que aparece encima de la unidad que se toca (y no al pasarle el cursor), con
# la cámara que se le acerca y vuelve, sus números plegados y lo que pasa al tocarla; el
# menú del mapa al tocar una casilla vacía con cada una de sus entradas, elegir y mover
# una pieza, el menú de acciones, cancelar, el teclado, la cámara, el fin del turno desde
# el menú y el que llega solo, el guardado y continuar.
#
#   xvfb-run -a godot --path godot --rendering-driver opengl3 --resolution 1280x800 \
#     --fixed-fps 60 --script res://tests/interfaz.gd
#
# Con otra --resolution (844x390, 390x844) comprueba lo mismo en el tamaño de un teléfono.
# Un argumento después de -- simula la densidad de la pantalla (ver tests/captura.gd).

const Game = preload("res://src/core/game.gd")

const ENTRADAS := ["end", "danger", "goal", "rotate", "speed", "sound", "theme", "help", "restart", "title"]

var main: Node
var fallas := 0
var total := 0


func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		main.dpr_forzado = float(args[0])
	root.add_child(main)
	# No dibuja: solo importa la lógica. Necesita --fixed-fps 60.
	RenderingServer.render_loop_enabled = false
	_correr()


func cuadros(n: int) -> void:
	for i in n:
		await process_frame


func ok(cond: bool, que: String) -> void:
	total += 1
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


func lienzo() -> Vector2:
	return root.get_visible_rect().size


# dónde cae una casilla en la pantalla (en unidades de la interfaz)
func en_pantalla(x: int, y: int) -> Vector2:
	var q: Vector3 = main.tablero.project(x + 0.5, main.tablero.surf(x, y), y + 0.5)
	return Vector2(q.x, q.y)


# Los eventos llegan del sistema en píxeles de la ventana: los puntos de la interfaz se
# pasan por la escala.
func mover_raton(p: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = root.get_final_transform() * p
	e.global_position = e.position
	Input.parse_input_event(e)
	await cuadros(2)


func clic(p: Vector2, boton: int = MOUSE_BUTTON_LEFT) -> void:
	await mover_raton(p)
	for apretado in [true, false]:
		var e := InputEventMouseButton.new()
		e.position = root.get_final_transform() * p
		e.global_position = e.position
		e.button_index = boton
		e.pressed = apretado
		e.button_mask = MOUSE_BUTTON_MASK_LEFT if apretado and boton == MOUSE_BUTTON_LEFT else 0
		Input.parse_input_event(e)
		await cuadros(2)


# Un toque sin movimiento previo del puntero, como el de un dedo.
func toque(p: Vector2) -> void:
	for apretado in [true, false]:
		var e := InputEventMouseButton.new()
		e.position = root.get_final_transform() * p
		e.global_position = e.position
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = apretado
		e.button_mask = MOUSE_BUTTON_MASK_LEFT if apretado else 0
		Input.parse_input_event(e)
		await cuadros(2)


func rueda(arriba: bool) -> void:
	var e := InputEventMouseButton.new()
	e.position = root.get_final_transform() * (lienzo() / 2)
	e.global_position = e.position
	e.button_index = MOUSE_BUTTON_WHEEL_UP if arriba else MOUSE_BUTTON_WHEEL_DOWN
	e.pressed = true
	Input.parse_input_event(e)
	await cuadros(3)


# La mini ficha está encima de su unidad, centrada en ella y pegada a su barra de vida.
func encima_de(u: Dictionary) -> bool:
	var a: Array = main.tablero.css_of_unit(u.id)
	var r: Rect2 = main.hud._ficha.get_global_rect()
	return main.hud.unit_open() and absf(r.get_center().x - a[0]) <= 1.5 and r.end.y <= a[1] and r.end.y >= a[1] - 12


# Todo lo que dice la mini ficha.
func letras_de_la_ficha() -> String:
	var partes := []
	for l in main.hud._ficha.find_children("*", "Label", true, false):
		if l.is_visible_in_tree():
			partes.append(l.text)
	return " | ".join(partes)


func en_pantalla_entera(r: Rect2) -> bool:
	return Rect2(Vector2.ZERO, lienzo()).encloses(r)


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


func boton(texto: String) -> Button:
	for b in main.hud.find_children("*", "Button", true, false):
		if b.text == texto and b.is_visible_in_tree():
			return b
	return null


# Los botones a la vista, sin contar el que dice cuántas piezas faltan mover, que es lo único
# que queda siempre abajo mientras se elige.
func botones_a_la_vista() -> int:
	var n := 0
	for b in main.hud.find_children("*", "Button", true, false):
		if b.is_visible_in_tree() and b != main.hud._faltan:
			n += 1
	return n


# Los paneles que hay en pantalla: un clic ahí no llega al mapa.
func paneles() -> Array:
	var hud = main.hud
	var lista := []
	for p in [hud._ficha, hud._menu, hud._pron, hud._faltan]:
		if p.is_visible_in_tree():
			lista.append(p.get_global_rect().grow(24))
	return lista


func _libre(p: Vector2, evitar: Array) -> bool:
	var tam := lienzo()
	var borde := minf(70, tam.x * 0.12)
	if p.x < borde or p.y < borde or p.x > tam.x - borde or p.y > tam.y - borde:
		return false
	for r in evitar:
		if r.has_point(p):
			return false
	return true


# Una casilla sin nadie que se vea entera, que no quede bajo un panel y que al tocarla no
# se confunda con una pieza vecina. La más cercana al centro de la pantalla.
func vacia(evitar: Array = []) -> Array:
	var tab = main.tablero
	var s: Dictionary = main.s
	var centro := lienzo() / 2
	var mejor := []
	var nota := INF
	for y in range(s.h - s.fallen):
		for x in range(s.w):
			if Game.unit_at(s, x, y) != null or not Game.walkable(s, x, y):
				continue
			var p := en_pantalla(x, y)
			if not _libre(p, evitar + paneles()) or tab.tile_at_css(p.x, p.y) != [x, y]:
				continue
			var d := p.distance_to(centro)
			if d < nota:
				nota = d
				mejor = [x, y]
	return mejor


# Una unidad de un bando que se pueda tocar sin confundirla con otra.
func a_la_vista(team: String, ya_actuo = null):
	var tab = main.tablero
	for u in main.s.units:
		if u.team != team or not Game.on_map(u) or (ya_actuo != null and u.acted != ya_actuo):
			continue
		var p := en_pantalla(u.x, u.y)
		if _libre(p, paneles()) and tab.tile_at_css(p.x, p.y) == [u.x, u.y]:
			return u
	return null


# Corta lo que esté sonando y espera a que se libere, para cerrar sin avisos del motor.
func callar() -> void:
	main.sonido.callar()
	for i in 12:                                        # el motor de audio suelta las voces en su propio hilo
		OS.delay_msec(25)
		await process_frame


# Cuántas veces sonó un efecto desde que arrancó la prueba.
func veces(nombre: String) -> int:
	return int(main.sonido.cuenta.get(nombre, 0))


# Los vecinos que siguen en el mapa, del más cercano a la unidad u al más lejano.
func vecinos_cerca(u: Dictionary) -> Array:
	var lista := []
	for v in main.s.units:
		if v.team == "ally" and Game.on_map(v):
			lista.append(v)
	lista.sort_custom(func(a, b): return absi(a.x - u.x) + absi(a.y - u.y) < absi(b.x - u.x) + absi(b.y - u.y))
	return lista


# Un guardia que se pueda tocar; si no hay ninguno a la vista, lleva la cámara hasta uno.
func un_guardia():
	var g = a_la_vista("enemy")
	if g != null:
		return g
	for u in main.s.units:
		if u.team == "enemy" and Game.on_map(u):
			main.tablero.focus(u.x, u.y, true)
			await cuadros(60)
			g = a_la_vista("enemy")
			if g != null:
				return g
	return null


func abrir_menu_del_mapa() -> void:
	var c := vacia()
	await clic(en_pantalla(c[0], c[1]))
	await cuadros(3)


func entrada(id: String) -> Dictionary:
	for it in main.hud._menu_items:
		if it.id == id:
			return it
	return {}


func elegir(id: String) -> void:
	await clic_en(entrada(id).boton)
	await cuadros(3)


func _correr() -> void:
	await cuadros(10)
	var hud = main.hud
	var tab = main.tablero
	print("ventana ", root.size, " · escala ", root.content_scale_factor, " · lienzo ", lienzo())
	ok(main.mode == "title" and hud.title_open(), "arranca en la pantalla de título")
	main.clear_save()
	var son = main.sonido
	son.activo = true                                   # por si una corrida anterior lo dejó apagado
	ok(son._streams.size() == son.NOMBRES.size(), "los efectos de sonido están todos cargados")

	# empezar con el botón (la semilla de la partida sale del azar general: se fija)
	seed(7919)
	await clic_en(boton("Empezar"))
	await cuadros(5)
	ok(not hud.title_open() and hud.talking(), "Empezar abre la partida con el diálogo inicial")
	ok(veces("confirmar") == 1, "el botón suena")
	await hasta("idle")
	ok(veces("pagina") > 0 and veces("turno") == 1, "suenan las páginas del diálogo y el cartel del turno")
	ok(main.mode == "idle" and main.s.turn == 1, "después del diálogo queda el turno del jugador")
	ok(hud._cartel_txt.text == "Turno 1" and hud._cartel_sub.text.contains("32 filas") and hud._cartel_sub.text.contains("0/6"), "el cartel del turno dice el turno, las filas de suelo y los vecinos a salvo")

	# la pantalla limpia: ni botones ni paneles; solo el aviso del primer turno, que se va
	ok(botones_a_la_vista() == 0 and not hud.unit_open() and not hud.menu_open() and not hud.forecast_open(), "en el turno no hay ningún botón ni panel a la vista")
	ok(hud.toast_open(), "el primer turno arranca con un aviso de cómo se juega")
	await cuadros(600)
	ok(not hud.toast_open(), "y el aviso se va solo")

	# pasar el cursor mueve el cursor de casilla, pero no abre nada
	var lena: Dictionary = Game.unit_by_id(main.s, "lena")
	tab.focus(lena.x, lena.y, true)
	await cuadros(60)
	await mover_raton(en_pantalla(lena.x, lena.y))
	ok(tab.hl.cursor == [lena.x, lena.y], "pasar el cursor por Lena lleva el cursor a su casilla")
	ok(not hud.unit_open() and hud.shown == null and botones_a_la_vista() == 0, "pero no abre su ficha ni nada")
	var guardia = await un_guardia()
	await mover_raton(en_pantalla(guardia.x, guardia.y))
	ok(not hud.unit_open() and tab.hl.attack == null, "tampoco al pasar por un guardia")

	# tocarla: queda elegida, se levanta, la cámara se le acerca y aparece su mini ficha
	var zoom0: float = tab.cam.zoom
	await clic(en_pantalla(lena.x, lena.y))
	ok(main.mode == "move" and main.sel.id == "lena" and tab.is_held("lena"), "un clic en Lena la elige y la levanta")
	ok(veces("toma") == 1 and veces("apoya") == 0, "al levantarla suena la madera, y todavía no el golpe de apoyarla")
	ok(hud.unit_open() and hud.shown.id == "lena", "y abre su mini ficha")
	await cuadros(60)
	ok(is_equal_approx(tab.cam.zoom, zoom0 * 1.18), "la cámara se le acerca un poco")
	ok(hud._retrato.texture != null and hud._retrato.texture.resource_path.ends_with("retratos/lena.webp"), "la ficha de Lena muestra el retrato de origami")
	ok(hud._nombre.text == "Lena" and hud._pv.text == "16/16", "con su nombre y sus PV")
	ok(not hud._arma_icono.is_visible_in_tree() and not hud._detalle.is_visible_in_tree(), "sin símbolo de arma, porque no lleva, y con los números plegados")
	var letras := letras_de_la_ficha()
	ok(letras == "Lena | 16/16", "y nada más: ni clase, ni bando, ni notas (%s)" % letras)
	var ancla: Array = tab.css_of_unit("lena")
	var ficha: Rect2 = hud._ficha.get_global_rect()
	ok(en_pantalla_entera(ficha), "la ficha entra en la pantalla")
	ok(ficha.end.y <= ancla[1] and ficha.end.y >= ancla[1] - 12 and absf(ficha.get_center().x - ancla[0]) < ficha.size.x / 2, "y va encima de la pieza, sin taparla")

	# llevarla a otra casilla esconde la ficha; soltarla abre el menú y la ficha vuelve
	var destino := []
	for k in main.stops:
		var c := [Game.key_x(k), Game.key_y(k)]
		var p := en_pantalla(c[0], c[1])
		if absi(c[0] - lena.x) + absi(c[1] - lena.y) == 2 and _libre(p, paneles()) and tab.tile_at_css(p.x, p.y) == c:
			destino = c
	var x0: int = lena.x
	var y0: int = lena.y
	await mover_raton(en_pantalla(destino[0], destino[1]))
	await cuadros(30)
	ok(absf(tab.views.lena.x - destino[0]) + absf(tab.views.lena.y - destino[1]) < 0.3, "la pieza va por el aire hasta la casilla señalada")
	ok(not hud.unit_open() and hud.shown.id == "lena", "con la pieza en el aire la ficha se esconde, para no tapar a dónde va")
	await mover_raton(en_pantalla(x0, y0))
	await cuadros(30)
	ok(hud.unit_open() and hud.shown.id == "lena", "y vuelve cuando la pieza regresa a su casilla")
	await mover_raton(en_pantalla(destino[0], destino[1]))
	await cuadros(10)
	await clic(en_pantalla(destino[0], destino[1]))
	await hasta("menu")
	await cuadros(50)
	ok(main.mode == "menu" and hud.menu_open() and lena.x == destino[0] and lena.y == destino[1], "soltarla abre el menú de acciones")
	ok(not tab.is_held("lena"), "la pieza quedó apoyada")
	ok(hud.unit_open() and hud.shown.id == "lena" and en_pantalla_entera(hud._ficha.get_global_rect()), "la ficha vuelve, sobre la pieza ya apoyada")
	ok(en_pantalla_entera(hud._menu.get_global_rect()) and not hud._menu.get_global_rect().intersects(hud._ficha.get_global_rect()), "el menú entra en la pantalla y no se pisa con la ficha")

	# Esc deshace el movimiento; otro Esc suelta la selección, cierra la ficha y la cámara vuelve
	await tecla(KEY_ESCAPE)
	ok(main.mode == "move" and lena.x == x0 and lena.y == y0, "Esc deshace el movimiento")
	await tecla(KEY_ESCAPE)
	await cuadros(60)
	ok(main.mode == "idle" and main.sel == null, "otro Esc suelta la pieza")
	ok(veces("apoya") > 0, "y al apoyarse en el tablero suena el golpe de madera")
	ok(not hud.unit_open() and hud.shown == null and botones_a_la_vista() == 0, "y la pantalla vuelve a quedar limpia")
	ok(is_equal_approx(tab.cam.zoom, zoom0), "la cámara vuelve al zoom que tenía")

	# tocar a un guardia: su mini ficha encima y hasta dónde llega, sin elegir nada
	guardia = await un_guardia()
	await clic(en_pantalla(guardia.x, guardia.y))
	ok(main.mode == "idle" and main.sel == null and hud.unit_open() and is_same(hud.shown, guardia), "un clic en un guardia abre su ficha")
	ok(tab.hl.attack != null and not tab.hl.attack.is_empty(), "y marca hasta dónde llega su ataque")
	await cuadros(60)
	ok(is_equal_approx(tab.cam.zoom, zoom0 * 1.18), "la cámara también se le acerca")
	ok(encima_de(guardia) and en_pantalla_entera(hud._ficha.get_global_rect()), "la ficha queda encima del guardia, centrada en él")
	ok(hud._nombre.get_theme_color("font_color") == hud.TEAM_COLOR.enemy, "el nombre va con el color de su bando")
	ok(hud._arma_icono.is_visible_in_tree() and hud._arma_icono.icono in ["lanza", "arco", "arcoLargo"] and not letras_de_la_ficha().contains("alc."), "y muestra qué arma lleva con su símbolo, sin nombre ni alcance (%s)" % hud._arma_icono.icono)

	# la ficha sigue a la unidad cuando la cámara se mueve
	tab.drag_by(70, 30)
	await cuadros(4)
	ok(encima_de(guardia), "al mover la cámara, la ficha sigue a su unidad")

	# tocar la ficha despliega los números; otro toque los pliega; la tecla I hace lo mismo
	await clic_en(hud._ficha)
	ok(hud.stats_open and hud._detalle.is_visible_in_tree() and hud._stats[4].text == str(guardia.mov), "un clic sobre la ficha despliega sus cinco números")
	ok(is_same(hud.shown, guardia) and main.mode == "idle" and not hud.menu_open(), "sin tocar el mapa")
	await cuadros(3)
	ok(encima_de(guardia) and en_pantalla_entera(hud._ficha.get_global_rect()), "desplegada sigue encima de su unidad")
	await toque(hud._ficha.get_global_rect().get_center())
	ok(not hud.stats_open and not hud._detalle.is_visible_in_tree(), "otro toque los pliega")
	await tecla(KEY_I)
	ok(hud.stats_open, "la tecla I también los despliega")
	await tecla(KEY_I)
	ok(not hud.stats_open, "y los pliega")

	# tocar una casilla vacía: primero solo cierra la ficha; el toque siguiente abre el menú
	var libre := vacia()
	await clic(en_pantalla(libre[0], libre[1]))
	ok(not hud.unit_open() and tab.hl.attack == null and main.mode == "idle" and not hud.menu_open(), "un clic en una casilla vacía cierra la ficha, y nada más")
	await cuadros(60)
	ok(is_equal_approx(tab.cam.zoom, zoom0), "y la cámara vuelve a su zoom")
	libre = vacia()
	await clic(en_pantalla(libre[0], libre[1]))
	await cuadros(3)
	ok(main.mode == "map" and hud.menu_open(), "otro clic en la casilla vacía abre el menú del mapa")
	ok(hud._menu_items.map(func(it): return it.id) == ENTRADAS, "con sus diez entradas, la última para volver al título")
	var cabecera := " ".join(hud._menu_cab.get_children().map(func(l): return l.text))
	ok(cabecera.contains("Turno 1") and cabecera.contains("Suelo: quedan 32 filas") and cabecera.contains("Vecinos 0/6"), "y una cabecera con el turno, el suelo y los vecinos")
	ok(entrada("end").nota == "faltan 4" and entrada("danger").nota == "No" and entrada("speed").texto == "Velocidad ×1", "las entradas muestran cuántas piezas faltan, la zona de peligro y la velocidad")
	await cuadros(10)
	ok(Rect2(Vector2.ZERO, lienzo()).encloses(hud._menu.get_global_rect()), "el menú entra en la pantalla")
	ok(not hud.unit_open(), "sin ninguna ficha")

	# se cierra con Esc, con el botón derecho y tocando afuera
	await tecla(KEY_ESCAPE)
	ok(main.mode == "idle" and not hud.menu_open(), "Esc cierra el menú del mapa")
	await abrir_menu_del_mapa()
	ok(main.mode == "map", "se vuelve a abrir")
	await clic(lienzo() / 2, MOUSE_BUTTON_RIGHT)
	ok(main.mode == "idle" and not hud.menu_open(), "el botón derecho lo cierra")
	await abrir_menu_del_mapa()
	var afuera := vacia()
	await clic(en_pantalla(afuera[0], afuera[1]))
	await cuadros(3)
	ok(main.mode == "idle" and not hud.menu_open(), "tocar afuera lo cierra, sin abrir otro")

	# cada entrada hace lo suyo
	await abrir_menu_del_mapa()
	await elegir("danger")
	ok(main.danger and tab.hl.danger != null and main.mode == "idle" and not hud.menu_open(), "Zona de peligro la muestra y cierra el menú")
	await abrir_menu_del_mapa()
	ok(entrada("danger").nota == "Sí", "el menú dice que está activa")
	await elegir("danger")
	ok(not main.danger and tab.hl.danger == null, "y la entrada la vuelve a ocultar")

	await abrir_menu_del_mapa()
	await elegir("speed")
	ok(tab.speed == 2.0 and hud.speed == 2.0 and main.mode == "map" and entrada("speed").texto == "Velocidad ×2", "Velocidad acelera las animaciones y deja el menú abierto")
	await elegir("speed")
	await elegir("speed")
	ok(tab.speed == 1.0 and entrada("speed").texto == "Velocidad ×1", "y da la vuelta: ×2, ×3, ×1")
	await elegir("speed")
	await elegir("speed")
	ok(tab.speed == 3.0, "queda en ×3 para lo que sigue")

	# el sonido se apaga y se prende desde el menú, que queda abierto
	ok(entrada("sound").nota == "Sí", "el menú dice que el sonido está prendido")
	await elegir("sound")
	var ticks: int = veces("cursor")
	ok(not son.activo and main.mode == "map" and entrada("sound").nota == "No", "Sonido lo apaga y deja el menú abierto")
	await tecla(KEY_DOWN)
	ok(veces("cursor") == ticks, "apagado no suena nada")
	await tecla(KEY_UP)
	await elegir("sound")
	ok(son.activo and entrada("sound").nota == "Sí", "y lo vuelve a prender")
	ok(not hud.claro and entrada("theme").texto == "Menús oscuros", "los menús arrancan en modo oscuro")
	await elegir("theme")
	ok(hud.claro and hud._marcador.claro and main.mode == "map" and entrada("theme").texto == "Menús claros" and entrada("theme").boton.claro, "la entrada del modo los pasa a claro y deja el menú abierto")
	await elegir("theme")
	ok(not hud.claro and not hud._marcador.claro and entrada("theme").texto == "Menús oscuros", "y de vuelta a oscuro")
	ok(hud._marcador.visible and hud._marcador.filas.size() == 4 and hud._marcador.filas[0].texto == "Cayo escapa" and hud._marcador.filas[2].valor == "0/6", "arriba a la derecha está siempre el objetivo del mapa")
	await tecla(KEY_DOWN)
	ok(veces("cursor") == ticks + 1, "prendido, moverse por el menú suena")
	await tecla(KEY_UP)

	await elegir("rotate")
	ok(is_equal_approx(tab.cam.yaw_to, PI / 2) and main.mode == "map" and hud.menu_open(), "Girar cámara la gira un cuarto de vuelta y deja el menú abierto")
	var quieto: Vector2 = hud._menu.get_global_rect().position
	await cuadros(40)
	ok(hud._menu.get_global_rect().position.is_equal_approx(quieto), "el menú no se mueve mientras la cámara gira")
	await tecla(KEY_Q)
	ok(is_equal_approx(tab.cam.yaw_to, 0.0), "Q la devuelve")
	await cuadros(40)

	await elegir("goal")
	ok(hud.goal_open() and not hud.menu_open(), "Objetivo abre el objetivo del capítulo")
	ok(hud._meta_cayo.text.ends_with("Cayo escapa") and hud._meta_vecinos.text.contains("(0/6)") and hud._meta_suelo.text.contains("32 filas"), "con lo que hay que lograr y cómo viene la partida")
	await tecla(KEY_ESCAPE)
	ok(not hud.goal_open() and main.mode == "idle", "Esc lo cierra")

	await abrir_menu_del_mapa()
	await elegir("help")
	await cuadros(3)
	ok(hud.help_open() and hud._ayuda_txt.text.contains("casilla vacía") and hud._ayuda_txt.text.contains("ficha"), "Cómo se juega abre la ayuda, que explica los toques nuevos")
	await cuadros(10)
	ok(Rect2(Vector2.ZERO, lienzo()).encloses(hud._ayuda.get_child(0).get_child(0).get_global_rect()), "la ayuda entra en la pantalla")
	await tecla(KEY_ESCAPE)
	ok(not hud.help_open(), "Esc la cierra")

	await abrir_menu_del_mapa()
	await elegir("restart")
	ok(hud.asking(), "Reiniciar pregunta antes")
	await tecla(KEY_ESCAPE)
	await cuadros(3)
	ok(not hud.asking() and main.s.turn == 1 and main.mode == "idle", "y se puede decir que no")

	# con una pieza propia elegida, la ficha no tapa a dónde puede ir: un toque sobre ella
	# donde hay debajo una casilla de destino es para el mapa
	var cayo: Dictionary = Game.unit_by_id(main.s, "cayo")
	tab.focus(cayo.x, cayo.y, true)
	await cuadros(60)
	await toque(en_pantalla(cayo.x, cayo.y))
	await cuadros(60)
	ok(main.mode == "move" and is_same(main.sel, cayo) and encima_de(cayo), "un toque en Cayo lo elige, con su ficha encima y centrada")
	ok(hud._arma_icono.is_visible_in_tree() and hud._arma_icono.icono == "sable" and not letras_de_la_ficha().contains("Sable"), "con el símbolo de su arma (%s), sin el nombre" % hud._arma_icono.icono)
	ok(hud._ficha.self_modulate.a < 1.0, "mientras puede moverse, el fondo de la ficha deja ver las casillas de atrás")
	var sobre := Vector2(-1, -1)
	var marco: Rect2 = hud._ficha.get_global_rect().grow(-6)
	for iy in 4:
		for ix in 6:
			var q := marco.position + Vector2(marco.size.x * (ix + 0.5) / 6, marco.size.y * (iy + 0.5) / 4)
			if sobre.x < 0 and main._toque_para_el_mapa(q):
				sobre = q
	ok(sobre.x >= 0, "la ficha de Cayo tiene debajo alguna casilla a la que puede ir")
	var bajo: Array = tab.tile_at_css(sobre.x, sobre.y)
	await toque(sobre)
	await hasta("menu")
	await cuadros(50)
	ok(main.mode == "menu" and [cayo.x, cayo.y] == bajo and not hud.stats_open, "un toque ahí lleva la pieza a esa casilla en vez de desplegar la ficha")
	ok(hud.unit_open() and hud._ficha.self_modulate.a == 1.0 and not hud._menu.get_global_rect().intersects(hud._ficha.get_global_rect()), "con el menú abierto la ficha vuelve entera, sin pisarse con él")
	await toque(hud._ficha.get_global_rect().get_center())
	ok(hud.stats_open and main.mode == "menu", "y ahí un toque sobre ella sí despliega los números")
	await cuadros(3)
	ok(not hud._menu.get_global_rect().intersects(hud._ficha.get_global_rect()), "desplegada tampoco se pisa con el menú")
	await tecla(KEY_ESCAPE)
	await tecla(KEY_ESCAPE)
	await cuadros(60)
	ok(main.mode == "idle" and not hud.unit_open() and is_equal_approx(tab.cam.zoom, zoom0), "dos Esc: todo como estaba")

	# teclado: Tab elige, flechas mueven el cursor, Enter confirma, el menú se maneja con flechas
	await tecla(KEY_TAB)
	ok(main.mode == "move" and main.sel != null, "Tab elige la siguiente pieza")
	ok(hud.unit_open() and is_same(hud.shown, main.sel), "y abre su ficha")
	var elegida: Dictionary = main.sel
	await cuadros(2)
	var sin_mover: int = Game.pending_units(main.s, "player").size()
	ok(hud._faltan.visible and hud._faltan_txt.text == "Faltan mover %d piezas" % sin_mover, "abajo dice cuántas faltan: %s" % hud._faltan_txt.text)
	await tecla(KEY_N)
	ok(main.mode == "move" and not is_same(main.sel, elegida) and not main.sel.acted, "N elige otra que falte mover")
	var otra: Dictionary = main.sel
	await toque(hud._faltan.get_global_rect().get_center())
	ok(main.mode == "move" and not is_same(main.sel, otra), "y tocar el botón, también")
	for i in sin_mover - 2:
		await tecla(KEY_N)
	ok(is_same(main.sel, elegida), "después de la última vuelve a la primera")
	var antes: Array = tab.hl.cursor.duplicate()
	await tecla(KEY_UP)
	ok(tab.hl.cursor != antes, "las flechas mueven el cursor")
	await tecla(KEY_DOWN)
	await tecla(KEY_ENTER)
	await hasta("menu")
	await cuadros(5)
	ok(main.mode == "menu", "Enter sobre la pieza abre su menú")
	var n: int = hud._menu_items.size()
	for i in n - 1:
		await tecla(KEY_DOWN)
	ok(hud._menu_i == n - 1, "las flechas recorren el menú")
	await tecla(KEY_UP)
	ok(hud._menu_items[hud._menu_i].id == "wait", "queda en Esperar")
	await tecla(KEY_ENTER)
	await hasta("idle")
	ok(elegida.acted, "Enter confirma la acción: la pieza ya actuó")
	ok(not hud.unit_open() and botones_a_la_vista() == 0, "y después de actuar la pantalla queda limpia")

	# una pieza propia que ya actuó: se ve su ficha, pero no se la puede elegir
	await tecla(KEY_ENTER)
	ok(main.mode == "idle" and main.sel == null and hud.unit_open() and is_same(hud.shown, elegida), "Enter sobre una pieza que ya actuó solo abre su ficha")
	await tecla(KEY_ESCAPE)
	ok(not hud.unit_open(), "Esc la cierra")

	# el menú del mapa con el teclado: el cursor a una casilla vacía y Enter
	for i in 12:
		var c: Array = tab.hl.cursor
		if Game.unit_at(main.s, c[0], c[1]) == null:
			break
		await tecla(KEY_RIGHT if i % 2 == 0 else KEY_UP)
	await cuadros(30)
	await tecla(KEY_ENTER)
	await cuadros(3)
	ok(main.mode == "map" and hud.menu_open(), "Enter con el cursor en una casilla vacía abre el menú del mapa")
	ok(entrada("end").nota == "faltan 3", "que ahora dice que faltan tres piezas")
	await tecla(KEY_DOWN)
	await tecla(KEY_DOWN)
	ok(hud._menu_items[hud._menu_i].id == "goal", "las flechas recorren sus entradas")
	await tecla(KEY_ENTER)
	await cuadros(3)
	ok(hud.goal_open(), "Enter elige la entrada")
	await tecla(KEY_ENTER)
	ok(not hud.goal_open() and main.mode == "idle", "y Enter cierra el objetivo")

	# cámara: rueda, Q/E
	var zoom: float = tab.cam.zoom
	await rueda(true)
	ok(tab.cam.zoom > zoom, "la rueda acerca")
	tab.set_zoom(zoom)
	await tecla(KEY_E)
	ok(is_equal_approx(tab.cam.yaw_to, PI / 2), "E gira la cámara")
	await tecla(KEY_Q)
	await cuadros(40)

	# si el jugador cambia el zoom con una ficha abierta, vale el suyo: no se restaura
	guardia = await un_guardia()
	await clic(en_pantalla(guardia.x, guardia.y))
	await cuadros(60)
	ok(is_equal_approx(tab.cam.zoom, zoom * 1.18), "con la ficha abierta la cámara está acercada")
	await rueda(false)
	var elegido: float = tab.cam.zoom
	ok(elegido < zoom * 1.18, "la rueda aleja con la ficha abierta")
	await tecla(KEY_ESCAPE)
	await cuadros(60)
	ok(not hud.unit_open() and is_equal_approx(tab.cam.zoom, elegido), "y al cerrar la ficha queda el zoom que eligió el jugador")
	tab.set_zoom(zoom)
	await cuadros(5)

	# con movimiento reducido no hay deslizamiento: la cámara se acerca y vuelve de golpe
	tab.reduced = true
	hud.reduced = true
	guardia = await un_guardia()
	await clic(en_pantalla(guardia.x, guardia.y))
	ok(is_equal_approx(tab.cam.zoom, zoom * 1.18) and hud.unit_open(), "con movimiento reducido la cámara se acerca de golpe")
	await tecla(KEY_ESCAPE)
	ok(is_equal_approx(tab.cam.zoom, zoom) and not hud.unit_open(), "y vuelve de golpe")
	tab.reduced = false
	hud.reduced = false
	await cuadros(5)

	# la ficha de un vecino, y de una ficha a otra. Los vecinos están desperdigados y en una
	# pantalla angosta no cualquiera deja una pieza propia a mano: se prueba con los más
	# cercanos a Cayo hasta dar con uno.
	var vecino = null
	var propia = null
	for candidato in vecinos_cerca(cayo):
		tab.focus(cayo.x, cayo.y, true)
		await cuadros(60)
		var pc := en_pantalla(candidato.x, candidato.y)
		if not (_libre(pc, paneles()) and tab.tile_at_css(pc.x, pc.y) == [candidato.x, candidato.y]):
			continue
		await clic(pc)
		await cuadros(60)
		vecino = candidato
		propia = a_la_vista("player", false)
		if propia != null:
			break
		await tecla(KEY_ESCAPE)
		await cuadros(40)
	ok(vecino != null and propia != null, "hay un vecino con una pieza propia a mano")
	if vecino == null or propia == null:
		main.clear_save()
		print("comprobaciones: ", total, " · fallas: ", fallas)
		await callar()
		quit(fallas)
		return
	ok(main.mode == "idle" and hud.unit_open() and is_same(hud.shown, vecino) and hud._nombre.text == vecino.name, "un clic en un vecino abre su ficha")
	ok(hud._nombre.get_theme_color("font_color") == hud.TEAM_COLOR.ally and encima_de(vecino), "con su color, encima de él")
	await clic(en_pantalla(propia.x, propia.y))
	await cuadros(60)
	ok(main.mode == "move" and is_same(main.sel, propia) and is_same(hud.shown, propia), "un clic en una pieza propia pasa a su ficha y la elige")
	ok(is_equal_approx(tab.cam.zoom, zoom * 1.18), "de una ficha a otra la cámara sigue igual de cerca")
	await clic(lienzo() / 2, MOUSE_BUTTON_RIGHT)
	await cuadros(60)
	ok(main.mode == "idle" and not hud.unit_open(), "el botón derecho la suelta y cierra la ficha")
	ok(is_equal_approx(tab.cam.zoom, zoom), "y la cámara vuelve")

	# fin del turno desde el menú: corren los vecinos, la Guardia y el derrumbe
	await abrir_menu_del_mapa()
	await elegir("end")
	await cuadros(3)
	ok(main.mode == "busy" and not hud.menu_open(), "Fin del turno cierra el turno aunque queden piezas")
	for i in 20000:
		if main.mode == "idle" and main.s.turn == 2 and not hud.banner_waiting():
			break
		if hud.banner_waiting() and i % 4 == 0:        # los carteles del medio esperan a que se los pase
			hud.avanzar()
		await process_frame
	ok(main.mode == "idle" and main.s.turn == 2 and main.s.fallen == main.s.fallPerTurn, "vuelve el turno del jugador con el fondo ya caído")
	ok(tab.view_fallen == main.s.fallen, "el tablero quitó las filas caídas")
	ok(hud._cartel_txt.text == "Turno 2" and hud._cartel_sub.text.contains("30 filas"), "el cartel anuncia el turno 2 y el suelo que queda")
	ok(veces("turno_vecinos") == 1 and veces("turno_guardia") == 1 and veces("derrumbe") == 1 and veces("turno") == 2, "sonaron los carteles de cada bando y el derrumbe")
	ok(veces("desliza") > 0, "y las piezas que se movieron solas")
	await cuadros(200)
	ok(botones_a_la_vista() == 0 and not hud.unit_open() and not hud.toast_open(), "y la pantalla vuelve a estar limpia")

	# guardado y continuar
	var guardada = main.load_save()
	ok(guardada != null and guardada.turn == 2, "la partida quedó guardada al empezar el turno")
	var huella := JSON.stringify(main.s)
	main.show_title()
	await cuadros(5)
	ok(hud.title_open() and hud.continue_offered(), "el título ofrece continuar")
	await clic_en(boton("Continuar"))
	await hasta("idle")
	ok(main.mode == "idle" and JSON.stringify(main.s) == huella, "Continuar retoma la partida tal cual estaba")

	# cuando ya movieron todas las piezas, el turno termina solo
	var faltan: int = Game.pending_units(main.s, "player").size()
	for i in faltan:
		await tecla(KEY_TAB)
		await tecla(KEY_ENTER)
		await hasta("menu")
		await cuadros(5)
		for j in hud._menu_items.size():
			if hud._menu_items[hud._menu_i].id == "wait":
				break
			await tecla(KEY_DOWN)
		if i == faltan - 1:
			ok(main.s.turn == 2 and Game.pending_units(main.s, "player").size() == 1, "queda una sola pieza por mover")
		await tecla(KEY_ENTER)
		if i < faltan - 1:
			await hasta("idle")
	await cuadros(40)
	ok(Game.pending_units(main.s, "player").is_empty() or main.s.turn == 3, "al mover la última no queda ninguna")
	ok(main.mode == "busy" or main.s.turn == 3, "y el turno termina solo, sin tocar nada")
	for i in 20000:
		if main.mode == "idle" and main.s.turn == 3 and not hud.banner_waiting():
			break
		if hud.banner_waiting() and i % 4 == 0:        # los carteles del medio esperan a que se los pase
			hud.avanzar()
		await process_frame
	ok(main.mode == "idle" and main.s.turn == 3 and main.s.fallen == 2 * main.s.fallPerTurn, "llega el turno 3")

	main.clear_save()
	print("comprobaciones: ", total, " · fallas: ", fallas)
	await callar()
	quit(fallas)
