extends "res://tests/captura_helada.gd"
# Capturas del capítulo 8 (Peso muerto), con el juego de verdad.
#
#   $GODOT --path godot --rendering-driver opengl3 --resolution 1600x1000 --fixed-fps 60 --script res://tests/captura_peso.gd -- <carpeta> <cuáles>
#
#   a  el mapa entero, desde los cuatro lados     b  cada sala, de cerca
#   c  la boca del gigante: de costado, de atrás y de cerca
#   d  la boca que avisa, avanza y se lleva la popa     e  una sala que se suelta
#   f  las palancas     g  la pantalla: el marcador, el menú y el detalle     h  la nave se suelta
#   k  cuánto se dibuja en cada cuadro

const Peso = preload("res://tests/peso.gd")


func poner_peso(l = null) -> void:
	var c := Data.chapter("chapter_peso")
	var s: Dictionary = Game.create_game(c, 4, l)
	main.chapter = c
	main.s = s
	main.tablero.set_state(s)
	main.tablero.resize()
	main.hud.campania = "cimbel"
	main.hud.capitulo = 7
	main.hud.telon(false)
	main.hud.show_title(false)
	main.set_mode("idle")
	main.refresh()


func correr() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	RenderingServer.render_loop_enabled = false
	seed(5)
	await esperar(6)
	poner_peso()
	await esperar(60)
	var sin_hud := not ("g" in cuales)
	main.hud.visible = not sin_hud
	if "a" in cuales:
		for i in 4:
			mirar_a(19, 9, 33, i * PI / 2)
			await esperar(30)
			await foto("pa%d-entero" % i)
	if "b" in cuales:
		for r in main.chapter.rooms:
			mirar_a((r.x0 + r.x1) / 2.0, (r.y0 + r.y1) / 2.0, 100)
			await esperar(30)
			await foto("pb-" + str(r.id))
		mirar_a(37, 8.5, 90)
		await esperar(30)
		await foto("pb-puente")
	if "c" in cuales:
		for par in [["pc1-de-costado", 1, 8.5, 60, 0.0], ["pc2-de-atras", 3, 8.5, 60, PI / 2], ["pc3-de-frente", 3, 8.5, 60, -PI / 2], ["pc4-cerca", 1, 8.5, 110, 0.5]]:
			mirar_a(par[1], par[2], par[3], par[4])
			await esperar(40)
			await foto(par[0])
	if "d" in cuales:
		await boca()
	if "e" in cuales:
		await sala()
	if "f" in cuales:
		await palancas()
	if "g" in cuales:
		await pantalla()
	if "h" in cuales:
		await salto()
	if "k" in cuales:
		RenderingServer.render_loop_enabled = true
		for z in [["entero", 19, 9, 33], ["cerca", 8, 8.5, 84]]:
			mirar_a(z[1], z[2], z[3])
			for i in 8:
				await process_frame
			print("%s: %d triángulos, %d dibujos" % [z[0], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
		RenderingServer.render_loop_enabled = false
	quit()


# Una foto cada tantos cuadros, mientras dura la animación.
func serie(nombre: String, cada: int, cuantas: int) -> void:
	for i in cuantas:
		await esperar(cada)
		await foto("%s-%d" % [nombre, i])


# El turno en que la boca va a avanzar, y cómo avanza.
func boca() -> void:
	var s: Dictionary = main.s
	s.turn = int(s.boca.every)
	Peso.calma(s)
	main.tablero.sync_views()
	llevar("robles", 2, 8)
	main.refresh()
	mirar_a(6, 8.5, 62, 0.2)
	await esperar(50)
	await foto("pd0-avisa")
	var ev: Array = Game.end_phase(s)
	var m = ev.filter(func(e): return e.t == "bite")[0]
	main.tablero.peso.anim_mordida(m)
	await serie("pd1", 16, 8)
	await esperar(120)
	await foto("pd2-despues")
	mirar_a(6, 8.5, 62, PI / 2)
	await esperar(50)
	await foto("pd3-desde-popa")


# La enfermería con las dos palancas abajo, y cómo se va con quien la soltó.
func sala() -> void:
	var s: Dictionary = main.s
	Peso.calma(s)
	Peso.soltar(s, "enfermeria")
	main.tablero.sync_views()
	main.tablero.rebuild()
	main.tablero.set_state(s)
	main.refresh()
	mirar_a(17, 4.5, 74)
	await esperar(50)
	await foto("pe0-suelta")
	Peso.pasar(s)
	s.acople.en = 1
	main.tablero.sync_views()
	main.refresh()
	await esperar(40)
	await foto("pe1-ultimo-turno")
	var ev: Array = Game.end_phase(s)
	var m = ev.filter(func(e): return e.t == "module_gone")[0]
	main.tablero.peso.anim_sala(m)
	await serie("pe2", 50, 8)
	mirar_a(17, 8, 60, PI)
	await esperar(40)
	await foto("pe3-del-otro-lado")


func palancas() -> void:
	var s: Dictionary = main.s
	Peso.calma(s)
	main.tablero.sync_views()
	llevar("nico", 18, 1)
	llevar("greta", 14, 7)
	main.refresh()
	mirar_a(17, 3.5, 120)
	await esperar(40)
	await foto("pf0-arriba")
	var m: Dictionary = Game.module_by_id(s, "enfermeria")
	for par in [["greta", "afuera"], ["nico", "adentro"]]:
		for e in Game.act_latch(s, Game.unit_by_id(s, par[0]), m, par[1]):
			if e.t == "latch":
				main.tablero.peso.anim_palanca(e)
		await esperar(12)
		await foto("pf1-%s-mitad" % par[1])
		await esperar(50)
		await foto("pf2-%s" % par[1])


# La pantalla de verdad: el marcador, el menú al lado de una palanca y el cartel de confirmar.
func pantalla() -> void:
	var s: Dictionary = main.s
	await esperar(40)
	await foto("pg0-empieza")
	Peso.calma(s)
	main.tablero.sync_views()
	llevar("nico", 18, 1)
	llevar("greta", 14, 7)
	main.refresh()
	mirar_a(17, 4.5, 84)
	var u: Dictionary = Game.unit_by_id(s, "nico")
	main.click_tile(u.x, u.y)
	await esperar(30)
	main.click_tile(u.x, u.y)
	await esperar(50)
	await foto("pg1-menu")
	main.pick_menu("palanca")
	await esperar(120)
	await foto("pg2-bajada")
	u = Game.unit_by_id(s, "greta")
	main.click_tile(u.x, u.y)
	await esperar(30)
	main.click_tile(u.x, u.y)
	await esperar(40)
	main.pick_menu("palanca")
	await esperar(60)
	await foto("pg3-pregunta")
	main.hud.responder(true)
	await esperar(100)
	await foto("pg3-las-dos")
	while main.mode == "busy":                                 # el cartel se va solo
		await process_frame
	main._pedido("end")
	await esperar(60)
	await foto("pg4-terminar")


func salto() -> void:
	Peso.calma(main.s)
	main.tablero.sync_views()
	mirar_a(12, 8.5, 40, 0.3)
	await esperar(40)
	main.tablero.peso.anim_salto()
	await serie("ph", 24, 8)
