extends SceneTree
# Capturas del capítulo del casco (El mismo cable), con el juego de verdad.
#
#   $GODOT --path godot --rendering-driver opengl3 --resolution 1600x1000 --fixed-fps 60 --script res://tests/captura_casco.gd -- <carpeta> <cuáles>
#
# cuáles: letras de la lista de abajo (por defecto, todas).
#   a  el casco al empezar, de cerca y de lejos      b  girado
#   c  los cuerpos a la deriva    d  la estela    e  el planeta
#   f  un golpe que saca a alguien, y el cable que lo sujeta    g  la elección de parejas
#   h  salas perdidas y espuma    i  el enjambre encima
#   k  el título    l  la salida, con lo que se dice    m  el menú, el pronóstico y una respuesta    o  los finales

const Game = preload("res://src/core/game.gd")
const Data = preload("res://src/data/data.gd")

var main
var carpeta := "."
var cuales := "abcdefghiklmo"


func esperar(n: int) -> void:
	for i in n:
		await process_frame


func foto(nombre: String) -> void:
	RenderingServer.render_loop_enabled = true
	await esperar(2)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [carpeta, nombre])
	RenderingServer.render_loop_enabled = false
	print("foto ", nombre)


func legado(extra: Dictionary) -> Dictionary:
	var l: Dictionary = Data.ints(JSON.parse_string(FileAccess.get_file_as_string("res://tests/legado_casco.json")))
	l.merge(extra, true)
	for c in l.get("caidos", []):
		l.tripulacion.erase(c.id)
	return l


func poner(l) -> void:
	var c := Data.chapter("chapter_casco")
	var s: Dictionary = Game.create_game(c, 4, l)
	Game.decidir(s, c, "racion", "media")
	main.chapter = c
	main.s = s
	main.tablero.casco.revelado = true
	main.tablero.set_state(s)
	main.tablero.resize()
	main.hud.campania = "cimbel"
	main.hud.capitulo = 5
	main.hud.telon(false)
	main.hud.show_title(false)
	main.set_mode("idle")
	main.refresh()


func mirar_a(x: float, z: float, zoom: float, yaw: float = 0.0) -> void:
	var t = main.tablero
	t.stop_glide()
	t.set_zoom(zoom)
	t.cam.x = x
	t.cam.z = z
	t.cam.yaw = yaw
	t.cam.yaw_to = yaw


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		carpeta = args[0]
	if args.size() > 1:
		cuales = args[1]
	correr.call_deferred()


func correr() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	RenderingServer.render_loop_enabled = false
	await esperar(6)
	var t = main.tablero
	t.reduced = true
	poner(legado({"caidos": [{"id": "nico", "name": "Nico", "vacio": true}, {"id": "robles", "name": "Robles", "vacio": true}], "salas": []}))
	await esperar(10)
	if "a" in cuales:
		mirar_a(14.5, 17, 84)
		await esperar(4)
		await foto("a1-esclusa")
		mirar_a(14.5, 12, 42)
		await esperar(4)
		await foto("a2-entero")
		mirar_a(7, 13.5, 78)
		await esperar(4)
		await foto("a3-zanja")
		mirar_a(14.5, 4, 56)
		main.s.turn = 22
		main.hud.sync(main.s)
		await esperar(4)
		await foto("a4-popa-turno22")
		main.s.turn = 1
	if "b" in cuales:
		for i in [1, 2, 3]:
			mirar_a(14.5, 12, 44, i * PI / 2)
			await esperar(4)
			await foto("b%d-girado" % i)
	mirar_a(14.5, 17, 72)
	if "c" in cuales:
		await t.casco.mirar("cuerpos")
		await foto("c-cuerpos")
	if "d" in cuales:
		await t.casco.mirar("estela")
		await foto("d-estela")
		main.s.turn = 28
		await esperar(4)
		await foto("d-estela-turno28")
		main.s.turn = 1
	if "e" in cuales:
		await t.casco.mirar("planeta")
		await foto("e-planeta")
	t.casco.bajar_la_vista()
	if "f" in cuales:
		var s: Dictionary = main.s
		Game.decidir(s, main.chapter, "parejas", "quiroga+ibarra,maidana+noemi,greta+clara+dante")
		var pone := func(id: String, x: int, y: int) -> void:
			var u: Dictionary = Game.unit_by_id(s, id)
			assert(Game.walkable(s, x, y))
			u.x = x
			u.y = y
			t.views[id].x = float(x)
			t.views[id].y = float(y)
			t.views[id].hy = t.stand(x, y)
		pone.call("maidana", 27, 9)
		pone.call("noemi", 14, 10)
		pone.call("greta", 24, 8)
		pone.call("clara", 21, 9)
		pone.call("dante", 19, 6)
		pone.call("quiroga", 17, 12)
		pone.call("ibarra", 16, 9)
		var m: Dictionary = Game.unit_by_id(s, "maidana")
		m.x = 28
		m["flota"] = true
		await t.casco.anim_despedido({"id": "maidana", "x": 28, "y": 9, "from": [27, 9], "cable": true})
		mirar_a(21, 9.5, 72)
		await esperar(8)
		await foto("f-cable")
	if "h" in cuales:
		poner(legado({"caidos": [], "salas": ["nave1", "nave2", "tunel"]}))
		await esperar(4)
		main.s.tiles[17][14] = "$"
		main.s.tiles[17][15] = "$"
		main.s.tiles[17][16] = "$"
		main.s.tiles[18][11] = ")"
		t.casco.sincronizar()
		mirar_a(14.5, 12, 46)
		await esperar(6)
		await foto("h-salas")
	if "g" in cuales:
		RenderingServer.render_loop_enabled = true
		main.hud.speed = 1.0
		main._elegir_parejas({"elige": "parejas", "parejas": true, "titulo": "Quién va con quién", "nota": "Se toca a dos, y cambian de lugar."})
		await esperar(30)
		await foto("g-parejas")
	if "k" in cuales or "l" in cuales or "m" in cuales or "o" in cuales:
		await _jugando()
	if "i" in cuales:
		t.casco._mat_enjambre.set_shader_parameter("cubre", 1.0)
		main.s.turn = 31
		mirar_a(14.5, 12, 44)
		await esperar(4)
		await foto("i-cubierto")
	quit(0)


# Pasa lo que se dice hasta que aparezca una línea, una pregunta o un modo.
func hasta(que: Callable, tope: int = 9000) -> bool:
	for i in tope:
		if que.call():
			return true
		if i % 4 == 0:
			if main.hud.pairs_open(): main.hud.listos_para_subir()
			elif main.hud.choosing(): main.hud.elegir_habilidad()
			elif main.hud.talking() or main.hud.leveling(): main.hud.avanzar()
		await process_frame
	print("no llegó")
	return false


func dice(parte: String) -> Callable:
	return func(): return main.hud._dlg.visible and main.hud._dlg_txt.text.contains(parte)


func _jugando() -> void:
	var t = main.tablero
	var hud = main.hud
	t.reduced = false
	main.elegir_campania("cimbel", false)
	main.dejar_legado(5, legado({"caidos": [{"id": "nico", "name": "Nico", "vacio": true}]}))
	main.elegir_capitulo(5)
	hud.show_title(true)
	await esperar(30)
	if "k" in cuales: await foto("k-titulo")
	if not ("l" in cuales or "m" in cuales or "o" in cuales): return
	main.new_game(3)
	if "l" in cuales:
		await hasta(func(): return hud.pairs_open())
		await esperar(30)
		await foto("l1-parejas")
		hud.tocar_pasajero(2)
		await esperar(20)
		await foto("l2-parejas-una-en-la-mano")
		hud.tocar_pasajero(2)
		await hasta(dice("La puerta se abre sin ruido"))
		await esperar(120)
		await foto("l3-se-abre")
		await hasta(dice("gira un traje"))
		await esperar(200)
		await foto("l4-cuerpo")
		await hasta(dice("Es Nico"))
		await esperar(120)
		await foto("l5-es-nico")
		await hasta(dice("viene el enjambre"))
		await esperar(240)
		await foto("l6-enjambre")
		await hasta(dice("rojo y morado"))
		await esperar(240)
		await foto("l7-planeta")
		await hasta(dice("Una grieta a la derecha"))
		await esperar(160)
		await foto("l8-las-grietas")
	await hasta(func(): return main.mode == "idle" and not hud.talking() and not hud.asking())
	await esperar(60)
	if "l" in cuales: await foto("l9-turno-1")
	var s: Dictionary = main.s
	var pone := func(id: String, x: int, y: int) -> void:
		var u: Dictionary = Game.unit_by_id(s, id)
		assert(Game.walkable(s, x, y))
		u.x = x
		u.y = y
	if "m" in cuales:
		pone.call("greta", 20, 19)
		pone.call("quiroga", 17, 15)
		pone.call("ibarra", 16, 17)
		var bicho: Dictionary = s.units.filter(func(u): return u.cls == "cortador" and u.alive)[0]
		bicho.x = 18
		bicho.y = 15
		s.breaches[0].done = 3
		t.sync_views()
		main.refresh()
		main.click_tile(18, 15)                             # la ficha de un bicho, con su nivel
		await esperar(50)
		await foto("m0-enemigo")
		main.cancel()
		await esperar(20)
		main.click_tile(17, 15)
		await esperar(40)
		await foto("m1-mover")
		main.click_tile(17, 15)
		await hasta(func(): return hud.menu_open())
		await esperar(40)
		await foto("m2-menu")
		main.pick_menu("attack")
		await esperar(30)
		if main.mode == "target": main.click_tile(18, 15)
		await esperar(60)
		await foto("m3-pronostico")
		for i in 6:
			if main.mode != "idle": main.cancel()
			await esperar(20)
		main.click_tile(20, 19)
		await esperar(30)
		main.click_tile(20, 19)
		await hasta(func(): return hud.menu_open())
		await esperar(30)
		await foto("m4-soldar")
		main.pick_menu("seal")
		await hasta(func(): return hud.choosing())
		await esperar(60)
		await foto("m5-que-contesta")
		await hasta(dice("La apagué yo"))
		await esperar(60)
		await foto("m6-confiesa")
		await hasta(dice("en el capitán."))
		await esperar(60)
		await foto("m7-lealtad")
		await hasta(func(): return main.mode == "idle" and not hud.talking() and not hud.asking())
	if "o" in cuales:
		for b in s.breaches:
			b.open = false
			b.done = b.need
		s["charlas_dichas"] = 3
		Game.decidir(s, main.chapter, "planeta", "mision")
		for u in s.units:
			if u.team == "enemy": u.alive = false
		for u in s.units:
			if u.team == "player" and u.alive and u.id != "robles": u.escaped = true
		pone.call("robles", 14, 21)
		t.sync_views()
		main.refresh()
		main.click_tile(14, 21)
		await esperar(30)
		main.click_tile(14, 21)
		await hasta(func(): return hud.menu_open())
		await esperar(30)
		await foto("o1-entrar")
		main.pick_menu("escape")
		await hasta(func(): return main.mode == "over")
		await esperar(90)
		await foto("o2-final")
