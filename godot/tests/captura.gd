extends SceneTree
# Abre el juego, arranca una partida y guarda capturas de pantalla de cada parte de la
# interfaz. Para mirar cómo se ve sin abrir el editor:
#   xvfb-run -a godot --path godot --rendering-driver opengl3 --resolution 1280x800 \
#     --fixed-fps 60 --script res://tests/captura.gd -- /ruta/de/salida [densidad]
#
# Con otra --resolution (y una pantalla de xvfb de ese tamaño) muestra cómo queda en un
# teléfono: 844x390 apaisado, 390x844 vertical. El segundo argumento simula la densidad
# de la pantalla (el devicePixelRatio del navegador): con 3, una ventana de 2532x1170 se
# comporta como un teléfono de 844x390.

const Game = preload("res://src/core/game.gd")

var dir := "user://capturas"
var main: Node


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		dir = args[0]
	DirAccess.make_dir_recursive_absolute(dir)
	main = load("res://main.tscn").instantiate()
	if args.size() > 1:
		main.dpr_forzado = float(args[1])
	root.add_child(main)
	RenderingServer.render_loop_enabled = false
	_correr()


func cuadros(n: int) -> void:
	for i in n:
		await process_frame


# Mientras espera no dibuja (sin tarjeta de video, dibujar es lo que más tarda); vuelve a
# dibujar unos cuadros antes de cada captura. Necesita --fixed-fps 60, y hay que sacarlo
# si el juego llega a tener partículas de GPU.
func foto(nombre: String) -> void:
	RenderingServer.render_loop_enabled = true
	await cuadros(5)
	await RenderingServer.frame_post_draw
	RenderingServer.render_loop_enabled = false
	root.get_texture().get_image().save_png(dir.path_join(nombre + ".png"))
	print("captura: ", nombre)


# espera a que el juego quede en un modo, pasando los diálogos
func hasta(modo: String, tope: int = 4000) -> void:
	for i in tope:
		if main.mode == modo and not main.hud.talking():
			return
		if main.hud.talking() and i % 4 == 0:
			main.hud.avanzar()
		await process_frame
	print("no llegó al modo ", modo, " (quedó en ", main.mode, ")")


# Una casilla sin nadie, cerca de (x, y), que se vea entera y que al tocarla no se confunda
# con una pieza vecina.
func vacia_cerca(x: int, y: int) -> Array:
	var tab = main.tablero
	var lienzo: Vector2 = root.get_visible_rect().size
	var mejor := []
	var nota := INF
	for dy in range(-5, 6):
		for dx in range(-5, 6):
			var cx := x + dx
			var cy := y + dy
			if not Game.in_map(main.s, cx, cy) or Game.unit_at(main.s, cx, cy) != null or not Game.walkable(main.s, cx, cy):
				continue
			var q: Vector3 = tab.project(cx + 0.5, tab.surf(cx, cy), cy + 0.5)
			if q.x < 60 or q.y < 60 or q.x > lienzo.x - 60 or q.y > lienzo.y - 60:
				continue
			if tab.tile_at_css(q.x, q.y) != [cx, cy]:
				continue
			var d := absf(dx) + absf(dy) + (0.0 if absi(dx) + absi(dy) >= 2 else 10.0)
			if d < nota:
				nota = d
				mejor = [cx, cy]
	return mejor


func _correr() -> void:
	await cuadros(20)
	var hud = main.hud
	var tab = main.tablero
	print("ventana ", root.size, " · escala ", root.content_scale_factor, " · lienzo ", root.get_visible_rect().size)
	await foto("01-titulo")
	main.new_game(7919)
	await cuadros(40)
	hud.avanzar()
	await cuadros(4)
	hud.avanzar()
	await cuadros(90)
	await foto("02-dialogo")
	hud.avanzar()
	await cuadros(90)
	await foto("03-dialogo-largo")
	for i in 400:
		if main.mode == "busy" and not hud.talking() and hud._cartel.visible and hud._cartel.modulate.a > 0.99:
			break
		if hud.talking() and i % 4 == 0:
			hud.avanzar()
		await process_frame
	await foto("04-cartel-de-turno")
	await hasta("idle")
	await cuadros(40)
	await foto("05-turno-con-aviso")
	hud.toast("")
	await cuadros(5)
	await foto("06-turno-limpio")

	# el menú del mapa, junto a una casilla vacía
	var cayo: Dictionary = Game.unit_by_id(main.s, "cayo")
	var libre := vacia_cerca(cayo.x, cayo.y - 3)
	main.point_at(libre[0], libre[1])
	main.click_tile(libre[0], libre[1])
	await cuadros(20)
	await foto("07-menu-del-mapa")
	main.pick_map("goal")
	await cuadros(20)
	await foto("08-objetivo")
	hud.close_goal()
	main._pedido("restart")
	await cuadros(20)
	await foto("09-pregunta")
	hud.responder(false)
	await cuadros(5)

	# la mini ficha de una pieza propia con arma: Cayo elegido, con la cámara ya acercada.
	# Mientras se puede mover, el fondo de la ficha deja ver las casillas de atrás.
	main.click_tile(cayo.x, cayo.y)
	await cuadros(50)
	await foto("10-ficha-propia")
	hud.toggle_stats()
	await cuadros(8)
	await foto("11-ficha-desplegada")
	hud.toggle_stats()
	var destino = null
	for k in main.stops:
		if absi(Game.key_x(k) - cayo.x) + absi(Game.key_y(k) - cayo.y) == 2 and Game.key_y(k) < cayo.y:
			destino = [Game.key_x(k), Game.key_y(k)]
	if destino != null:
		main.point_at(destino[0], destino[1])
		await cuadros(12)
		main.click_tile(destino[0], destino[1])
		await hasta("menu")
		await cuadros(40)
		await foto("12-menu-de-acciones")
		main.cancel()
	main.cancel()
	await cuadros(30)

	# Lena, sin arma: la ficha no lleva ese renglón
	var lena: Dictionary = Game.unit_by_id(main.s, "lena")
	main.click_tile(lena.x, lena.y)
	await cuadros(70)
	await foto("13-ficha-lena")
	main.cancel()
	await cuadros(30)

	# un guardia: su ficha y hasta dónde llega; y la misma, desplegada
	var guardia = null
	for u in main.s.units:
		if u.team == "enemy" and Game.on_map(u) and u.cls == "lancero":
			guardia = u
	main.click_tile(guardia.x, guardia.y)
	await cuadros(70)
	await foto("14-ficha-enemigo")
	hud.toggle_stats()
	await cuadros(8)
	await foto("15-ficha-enemigo-desplegada")
	main.cancel()
	await cuadros(30)

	# un vecino
	var vecino = null
	for u in main.s.units:
		if u.team == "ally" and Game.on_map(u) and u.cls == "civil":
			vecino = u
			break
	main.click_tile(vecino.x, vecino.y)
	await cuadros(70)
	await foto("16-ficha-vecino")
	main.cancel()
	await cuadros(30)

	# la zona de peligro
	main._pedido("danger")
	await cuadros(20)
	await foto("17-zona-de-peligro")
	main._pedido("danger")

	# el pronóstico: para la foto, un lancero se para a dos pasos de Cayo
	var frente := vacia_cerca(cayo.x, cayo.y - 2)
	guardia.x = frente[0]
	guardia.y = frente[1]
	tab.place(guardia.id, guardia.x, guardia.y)
	tab.focus(cayo.x, cayo.y, true)
	await cuadros(50)
	main.click_tile(cayo.x, cayo.y)
	await cuadros(10)
	main.click_tile(guardia.x, guardia.y)
	await hasta("forecast")
	await cuadros(20)
	await foto("18-pronostico")
	main.back_to_menu()
	main.cancel()
	main.cancel()

	# un aviso de los que se van solos
	main.avisar("Rosa escapa · Vecinos a salvo: 1/6", "ally")
	await cuadros(15)
	await foto("19-aviso")
	hud.toast("")

	hud.show_help()
	await cuadros(15)
	await foto("20-ayuda")
	hud.close_help()
	main.s.result = "victory"
	main.s.escapedNpc = 7
	main.s.flags.lenaHelped = true
	main.finish()
	await cuadros(80)
	await foto("21-final")
	main.clear_save()
	quit()
