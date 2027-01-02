extends "res://tests/captura_casco.gd"
# Capturas del capítulo de la cubierta helada (Todos arriba), con el juego de verdad.
#
#   $GODOT --path godot --rendering-driver opengl3 --resolution 1600x1000 --fixed-fps 60 --script res://tests/captura_helada.gd -- <carpeta> <cuáles>
#
#   a  el mapa entero, desde los cuatro lados     b  las cuatro zonas, de cerca
#   c  las cunas: cerrada, encendida y vacía       d  el calor antes de mover, y al terminar el turno
#   h  la pared del fondo, la que no pudieron tirar
#   e  un hielo que se parte     f  el gancho y el hueco     g  elegir quiénes bajan
#   m  el calor con alguien en la mano, el menú junto al control, y el objetivo
#   i  la carga de Amparo: antes de lanzarla, y cómo estalla     j  el montacargas: quieto, y subiendo
#   l  la calefacción del depósito: el control, a medio derretir, y la sala tibia
#   k  cuánto se dibuja en cada cuadro, mirando el depósito

const Frio = preload("res://tests/helada.gd")
const GRUPO := ["maidana", "noemi", "greta", "clara"]


func legado_helada(extra: Dictionary) -> Dictionary:
	var l := legado(extra)
	return l


func poner_helada(l, van: Array = GRUPO) -> void:
	var c := Data.chapter("chapter_helada")
	var s: Dictionary = Game.create_game(c, 4, l)
	s.grupo.cupo = van.size()                                # para la foto, más gente que en el juego
	Game.set_down(s, van)
	main.chapter = c
	main.s = s
	main.tablero.set_state(s)
	main.tablero.resize()
	main.hud.campania = "cimbel"
	main.hud.capitulo = 6
	main.hud.telon(false)
	main.hud.show_title(false)
	main.set_mode("idle")
	main.refresh()


func llevar(id: String, x: int, y: int) -> void:
	var u: Dictionary = Game.unit_by_id(main.s, id)
	assert(Game.walkable(main.s, x, y))
	u.x = x
	u.y = y
	var v = main.tablero.views[id]
	v.x = float(x)
	v.y = float(y)
	v.hy = main.tablero.stand(x, y)


func correr() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	RenderingServer.render_loop_enabled = false
	seed(5)
	await esperar(6)
	var t = main.tablero
	poner_helada(legado_helada({"caidos": [], "salas": []}))
	await esperar(60)
	if "h" in cuales:
		main.hud.visible = false
		for par in [["h1-pared", 9, 18.0, 70, -PI / 2], ["h2-pared", 9, 18.0, 62, -PI / 4]]:
			mirar_a(par[1], par[2], par[3], par[4])
			await esperar(40)
			await foto(par[0])
		main.hud.visible = true
	if "a" in cuales:
		main.hud.visible = false
		for i in 4:
			mirar_a(18, 11.5, 40, i * PI / 2)
			await esperar(30)
			await foto("a%d-entero" % i)
		main.hud.visible = true
	if "b" in cuales:
		for z in [["relevo", 6, 5], ["galeria", 20, 5], ["pasillo", 30, 13], ["deposito", 14, 18]]:
			mirar_a(z[1], z[2], 84)
			await esperar(30)
			await foto("b-" + z[0])
	if "g" in cuales:
		poner_helada(legado_helada({"caidos": [], "salas": []}), ["maidana", "nico"])
		mirar_a(6, 5, 84)
		main._elegir_grupo(main.chapter.script.intro.filter(func(l): return l.get("bajan", false))[0])
		await esperar(60)
		await foto("g-eligen")
		main.hud.listos_para_subir()
		await esperar(20)
	if "k" in cuales:
		RenderingServer.render_loop_enabled = true
		for z in [["entero", 18, 11.5, 40], ["deposito", 14, 18, 84]]:
			mirar_a(z[1], z[2], z[3])
			for i in 8:
				await process_frame
			print("%s: %d triángulos, %d dibujos" % [z[0], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
		RenderingServer.render_loop_enabled = false
	if "j" in cuales:
		await montacargas()
	if "l" in cuales:
		await calefaccion()
	if "m" in cuales:
		await en_la_mano()
	if "i" in cuales:
		await carga()
	if "f" in cuales:
		await gancho()
	quit()


# El montacargas al fondo del depósito: quieto, y cuando se lleva a los que están encima.
func montacargas() -> void:
	main.hud.visible = false
	for par in [["j1-quieto", 7, 15.0, 118, 0.35], ["j2-de-frente", 6, 14.6, 150, 0.0]]:
		mirar_a(par[1], par[2], par[3], par[4])
		await esperar(40)
		await foto(par[0])
	var n := 0
	for id in GRUPO:
		llevar(id, 4 + n % 3, 13 + n / 3)
		n += 1
	main.tablero.sync_views()
	mirar_a(7, 15.0, 118, 0.35)
	main.tablero.helada.anim_montacargas()
	await esperar(250)
	await foto("j3-sube")
	main.hud.visible = true


# La calefacción: el control de la entrada, y el depósito antes, a medio derretir y tibio.
func calefaccion() -> void:
	var s: Dictionary = main.s
	var frio = main.tablero.helada
	for q in [["maidana", 26, 16], ["noemi", 27, 17], ["greta", 28, 16], ["clara", 29, 17]]: llevar(q[0], q[1], q[2])
	main.tablero.sync_views()
	main.hud.visible = false
	mirar_a(27, 15.6, 150, 0.0)
	await esperar(40)
	await foto("l1-control")
	mirar_a(14, 17.6, 62)
	await esperar(40)
	await foto("l2-helado")
	var ev := Game.act_heater(s, Game.unit_by_id(s, "maidana"))
	frio.anim_calefaccion(ev[0])
	while frio._frente == frio.SIN_CALOR or frio._frente > 14.0: await esperar(1)
	mirar_a(14, 17.6, 62)
	await esperar(2)
	await foto("l3-a-medias")
	while frio._frente > 1.0: await esperar(1)
	await esperar(40)
	frio.congelar()
	main.tablero.rebuild()
	main.tablero.sync_views()
	mirar_a(14, 17.6, 62)
	await esperar(40)
	await foto("l4-tibio")
	mirar_a(9, 18.0, 84, -PI / 4)
	await esperar(40)
	await foto("l5-tibio-de-cerca")
	main.hud.visible = true


# Con alguien en la mano se ve en cuánto quedaría cada uno según la casilla; al lado del control, el menú.
func en_la_mano() -> void:
	llevar("noemi", 20, 17)
	llevar("maidana", 26, 16)
	main.tablero.sync_views()
	mirar_a(19.5, 16.5, 100)
	await esperar(20)
	main.click_tile(20, 17)
	await esperar(30)
	main.point_at(20, 15)
	await esperar(30)
	await foto("m1-en-la-mano")
	main.cancel()
	await esperar(20)
	main.click_tile(26, 16)
	await esperar(30)
	main.click_tile(26, 16)
	await esperar(60)
	await foto("m2-menu")
	main.pick_menu("calefaccion")
	await esperar(40)
	await foto("m3-pregunta")
	main.hud.responder(false)
	await esperar(30)
	main.cancel()
	main.cancel()
	main.hud.show_goal(main.s)
	await esperar(40)
	await foto("m4-objetivo")


# La carga: qué alcanza y adónde manda a cada uno, y el estallido.
func carga() -> void:
	poner_helada(legado_helada({"caidos": [], "salas": []}))
	var s: Dictionary = main.s
	Frio.despertar(s, "amparo", "greta")
	for u in Frio.nuestros(s):
		u.acted = false
		u.erase("mareado")
	s.turn += 3
	main.tablero.rebuild()
	main.tablero.sync_views()
	llevar("amparo", 22, 18) if Game.unit_at(s, 22, 18) == null else llevar("amparo", 22, 17)
	llevar("maidana", 21, 16)
	for p in [["perforador", 19, 18], ["cortador", 18, 18], ["cortador", 18, 17], ["cortador", 20, 19], ["cortador", 19, 19]]:
		if Game.unit_at(s, p[1], p[2]) == null:
			Frio.bicho(s, p[0], p[1], p[2])
	main.tablero.sync_views()
	main.refresh()
	var a: Dictionary = Game.unit_by_id(s, "amparo")
	mirar_a(19, 18.0, 118, 0.3)
	main.click_tile(a.x, a.y)
	await esperar(30)
	main.click_tile(a.x, a.y)
	await esperar(50)
	await foto("i0-menu")
	main.pick_menu("bomba")
	await esperar(20)
	mirar_a(19, 18.0, 118, 0.3)
	main.click_tile(19, 18)
	await esperar(70)
	await foto("i1-antes")
	main._lanzar_la_bomba()
	var n := 0
	while main.tablero.helada._fogonazo == null and n < 400:
		await esperar(1)
		n += 1
	for i in 5:
		await esperar(5)
		await foto("i2-estalla-%d" % i)
	await esperar(90)
	await foto("i3-despues")


# El gancho de Duarte: a quiénes les llega, el recorrido antes de confirmar, y un bicho hacia el hueco.
func gancho() -> void:
	var s: Dictionary = main.s
	Frio.despertar(s, "duarte", "greta")
	Frio.sin_enjambre(s)
	for u in Frio.nuestros(s):
		u.acted = false
		u.erase("mareado")
	s.turn += 3
	main.tablero.rebuild()
	main.tablero.sync_views()
	var d: Dictionary = Game.unit_by_id(s, "duarte")
	var salta := {}                                          # un lugar desde donde el que viene pasa por encima de un hueco
	for y in int(s.h):
		for x in range(11, 26):
			if salta.is_empty() and Game.walkable(s, x, y) and Game.walkable(s, x + 1, y) and Game.HUECO.has(Game.tile_at(s, x + 2, y)) and Game.walkable(s, x + 3, y) and Game.walkable(s, x, y + 2) and Game.walkable(s, x, y + 1):
				salta = {"x": x, "y": y}
	print("lugar ", salta)
	llevar("duarte", salta.x, salta.y)
	llevar("noemi", salta.x + 3, salta.y)
	llevar("maidana", salta.x, salta.y + 2)
	llevar("greta", salta.x - 1, salta.y)
	main.refresh()
	mirar_a(salta.x + 1.5, salta.y + 1.0, 105, 0.5)
	main.click_tile(d.x, d.y)
	await esperar(30)
	main.click_tile(d.x, d.y)
	await esperar(60)
	mirar_a(salta.x + 1.5, salta.y + 1.0, 105, 0.5)
	main.pick_menu("traer")
	await esperar(40)
	await foto("f1-a-quien")
	main.point_at(int(salta.x), int(salta.y) + 2)
	await esperar(50)
	await foto("f2-encima")
	main.click_tile(int(salta.x) + 3, int(salta.y))
	await esperar(60)
	await foto("f3-tarjeta")
	main.cancel()
	await esperar(20)
	main.cancel()
	await esperar(40)
	llevar("noemi", salta.x - 1, salta.y + 1)
	var b := Frio.bicho(s, "cortador", salta.x + 3, salta.y)
	b.hp = 40
	b.maxhp = 40
	main.tablero.sync_views()
	main.refresh()
	await esperar(20)
	main.click_tile(d.x, d.y)
	await esperar(30)
	main.click_tile(d.x, d.y)
	await esperar(40)
	mirar_a(salta.x + 1.5, salta.y + 1.0, 105, 0.5)
	main.pick_menu("attack")
	await esperar(75)
	await foto("f4-hueco")
