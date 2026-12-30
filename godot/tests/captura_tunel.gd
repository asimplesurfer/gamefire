extends SceneTree
# Juega el capítulo 4 de Cimbel (la garganta) y guarda capturas. a: la charla, quiénes suben y
# el túnel. b: la sala grande, el señuelo, el choque y el final. c: solo cómo
# el perforador va abriendo el túnel. Sin letra, a y b.
#
#   godot --path godot --resolution 1280x800 --fixed-fps 60 --script res://tests/captura_tunel.gd -- /ruta/de/salida [a|b|c]

const Game = preload("res://src/core/game.gd")
var main: Node
var dir := ""


func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	RenderingServer.render_loop_enabled = false        # solo dibuja al sacar cada foto: necesita --fixed-fps 60
	_correr()


func cuadros(n: int) -> void:
	for i in n: await process_frame


func foto(nombre: String) -> void:
	RenderingServer.render_loop_enabled = true
	await cuadros(4)
	await RenderingServer.frame_post_draw
	RenderingServer.render_loop_enabled = false
	root.get_texture().get_image().save_png(dir.path_join(nombre + ".png"))
	print("foto ", nombre)


func hasta_que(que: Callable, tope: int = 9000) -> bool:
	for i in tope:
		if que.call(): return true
		if main.hud.riders_open() and i % 4 == 0: main.hud.listos_para_subir()
		elif main.hud.choosing() and i % 4 == 0: main.hud.elegir_habilidad(-1)
		elif (main.hud.talking() or main.hud.leveling()) and i % 4 == 0: main.hud.avanzar()
		await process_frame
	print("no paso ", main.mode, " ", main.hud._dlg_txt.text)
	return false


func dice(parte: String) -> Callable:
	return func(): return main.hud._dlg.visible and main.hud._dlg_txt.text.contains(parte)


func libre() -> bool: return main.mode == "idle" and not main.hud.talking()


func poner(id: String, x: int, y: int) -> void:
	var u: Dictionary = Game.unit_by_id(main.s, id)
	u.x = x
	u.y = y
	main.tablero.place(id, x, y)


func _como_abre() -> void:
	for parte in [["a", 0.2], ["b", 1.9], ["c", 3.2], ["d", 4.6]]:
		await hasta_que(func(): return main.tablero.tunel._presa_x > 9.0 + parte[1])
		await foto("08-abre-%s" % parte[0])


func _correr() -> void:
	var args := OS.get_cmdline_user_args()
	dir = args[0] if args.size() > 0 else "."
	var que: String = args[1] if args.size() > 1 else "ab"
	await cuadros(20)
	main.elegir_campania("cimbel", false)
	main.elegir_capitulo(3)
	for i in range(1, 6): main.dejar_legado(i, null)
	if que.contains("c"):                              # solo cómo va abriendo el túnel
		main.new_game(7); await hasta_que(libre)
		main.abrir_manejo(); await cuadros(70); main._manejar(); await cuadros(40); await hasta_que(libre); await cuadros(60)
		main.end_turn(); await _como_abre()
		await hasta_que(libre); await cuadros(60)
		main.tablero.focus(int(main.s.presa.x) + 4, 4, true); await cuadros(60); await foto("08-frente")
	if que.contains("a"):
		await cuadros(30)
		await foto("00-titulo")
		main.new_game(7)
		await hasta_que(dice("Hasta dónde baja")); await cuadros(30); await foto("01-hoyo")
		await hasta_que(func(): return main.hud.riders_open()); await cuadros(30); await foto("02-quienes-suben")
		await hasta_que(dice("El túnel")); await cuadros(110); await foto("03-tunel")
		await hasta_que(libre); await cuadros(110); await foto("04-turno1")
		main.abrir_manejo(); await cuadros(70); await foto("05-manejar")
		main._manejar(); await cuadros(40); await foto("06-anda")
		await hasta_que(libre); await cuadros(60); await foto("07-llego")
		main.end_turn()
		await _como_abre()
		await hasta_que(libre); await cuadros(90); await foto("09-turno2")
		main.abrir_manejo(); await cuadros(60); await foto("10-manejar2")
		main._manejar(); await hasta_que(libre)
		for g in 3:
			main.tablero.rotate_step(1); await cuadros(90); await foto("11-giro%d" % (g + 1))
		main.tablero.rotate_step(1); await cuadros(60)
		main.tablero.set_zoom(30.0); await cuadros(60); await main.tablero.focus(18, 4, true); await cuadros(60); await foto("12-lejos")
		main.end_turn(); await hasta_que(libre); await cuadros(60); await foto("13-turno3")
		main.tablero.set_zoom(70.0); await cuadros(60)
		main.click_tile(Game.unit_by_id(main.s, "clara").x, Game.unit_by_id(main.s, "clara").y); await cuadros(50); await foto("14-clara")
		main.click_tile(Game.unit_by_id(main.s, "clara").x, Game.unit_by_id(main.s, "clara").y); await cuadros(70); await foto("15-menu")
	if que.contains("b"):
		main.new_game(7)
		await hasta_que(libre)
		var s: Dictionary = main.s
		s.units = s.units.filter(func(u): return u.team != "enemy")
		main.tablero.sync_views()
		s.carro.x = int(s.carro.meta) - 2
		for u in s.units:
			if Game.on_map(u): u.x += int(s.carro.x) - 1
		s.presa.x = 40
		main.tablero.set_state(s)
		main.cycle()
		await hasta_que(dice("antesala de la bodega. El")); await cuadros(110); await foto("20-sala")
		await hasta_que(dice("El panel pide")); await cuadros(110); await foto("21-puerta")
		await hasta_que(libre); await cuadros(110); await foto("22-turno")
		main.tablero.set_zoom(30.0); await cuadros(60); await main.tablero.focus(12, 8, true); await cuadros(60); await foto("23-entera")
		for g in 3:
			main.tablero.rotate_step(1); await cuadros(90); await foto("24-giro%d" % (g + 1))
		main.tablero.rotate_step(1); await cuadros(60)
		main.tablero.set_zoom(54.0)
		poner("maidana", 11, 3)
		poner("clara", 8, 4)
		main.click_tile(8, 4); await cuadros(40); main.click_tile(8, 4); await cuadros(60)
		main.pick_menu("cebo"); await cuadros(10); main.click_tile(11, 3); await cuadros(60); await main.tablero.focus(15, 6, true); await cuadros(60); await foto("25-senuelo")
		main._confirmar(); await hasta_que(libre); await cuadros(60); await main.tablero.focus(15, 6, true); await cuadros(50); await foto("26-carril")
		main.end_turn()
		await hasta_que(func(): return main.tablero.tunel._m.k > 0.7); await foto("27-corre")
		await hasta_que(func(): return main.tablero.tunel._m.caida > 0.9); await cuadros(20); await foto("28-choca")
		await hasta_que(libre); await cuadros(60); await main.tablero.focus(int(s.mayor.x), int(s.mayor.y), true); await cuadros(60); await foto("29-aturdido")
	print("fin")
	quit()
