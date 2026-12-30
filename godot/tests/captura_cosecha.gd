extends SceneTree
# Juega el capítulo 3 de Cimbel (la sala de agricultura) y guarda capturas. a: la charla, la
# sala desde los cuatro ángulos, el consejo de Vera, cosechar y quemar. b: el temblor, el
# perforador que cruza, el árbol caído, la compuerta, la rama y el final. c: el umbral, tomar
# la caja de otro y lo que se tiene en brazos en la antesala. Sin letra, a y b.
#
#   godot --path godot --resolution 1280x800 --fixed-fps 60 --script res://tests/captura_cosecha.gd -- /ruta/de/salida [a|b|c]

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
		if main.hud.choosing() and i % 4 == 0: main.hud.elegir_habilidad(-1)
		elif main.hud.talking() and i % 4 == 0: main.hud.avanzar()
		await process_frame
	print("no paso ", main.mode, " ", main.hud._dlg_txt.text)
	return false


func dice(parte: String) -> Callable:
	return func(): return main.hud._dlg.visible and main.hud._dlg_txt.text.contains(parte)


func libre() -> bool: return main.mode == "idle" and not main.hud.talking()


func _correr() -> void:
	var args := OS.get_cmdline_user_args()
	dir = args[0] if args.size() > 0 else "."
	var que: String = args[1] if args.size() > 1 else "ab"
	await cuadros(20)
	main.elegir_campania("cimbel", false)
	main.elegir_capitulo(2)
	for i in range(1, 5): main.dejar_legado(i, null)
	if que.contains("a"):
		await foto("00-titulo")
		main.new_game(7)
		await hasta_que(dice("Tres tonos")); await cuadros(30); await foto("01-alarma")
		await hasta_que(dice("Puente, habla")); await cuadros(60); await foto("02-vera")
		await hasta_que(dice("siempre es")); await cuadros(110); await foto("03-sala")
		await hasta_que(dice("El maíz y los")); await cuadros(110); await foto("04-maiz")
		await hasta_que(dice("Con cada cantero")); await cuadros(110); await foto("05-trigo")
		await hasta_que(dice("maduro rinde")); await cuadros(110); await foto("06-calabazas")
		await hasta_que(dice("No sé pelear")); await cuadros(110); await foto("07-antesala")
		await hasta_que(libre); await cuadros(90); await foto("08-turno1")
		main.tablero.set_zoom(30.0); await cuadros(60); await main.tablero.focus(11, 8, true); await cuadros(60); await foto("09-entera")
		for g in 3:
			main.tablero.rotate_step(1); await cuadros(90); await foto("10-giro%d" % (g + 1))
		main.tablero.rotate_step(1); await cuadros(60)
		main.tablero.set_zoom(62.0)
		main.click_tile(7, 16); await hasta_que(func(): return main.hud.talking()); await cuadros(70); await foto("11-consejo")
		await hasta_que(libre)
		var n: Dictionary = Game.unit_by_id(main.s, "nico")
		n.x = 11; n.y = 3; main.tablero.place("nico", 11, 3); main.click_tile(11, 3); await cuadros(60); await main.click_tile(12, 3); await cuadros(90); await foto("12-menu-cosechar")
		main.pick_menu("cosechar"); await cuadros(12); await foto("13-cosecha"); await hasta_que(libre); await cuadros(60); await foto("14-cosechado")
		var g: Dictionary = Game.unit_by_id(main.s, "greta")
		main.s.units = main.s.units.filter(func(u): return u.team != "enemy" or u.x > 8)
		main.tablero.sync_views()
		g.x = 5; g.y = 5; main.tablero.place("greta", 5, 5); main.click_tile(5, 5); await cuadros(60); await main.click_tile(5, 4); await cuadros(90); await foto("15-menu-quemar")
		main.pick_menu("quemar"); await cuadros(26); await foto("16-fuego"); await hasta_que(libre); await cuadros(60); await foto("17-quemado")
	if que.contains("b"):
		main.new_game(7)
		await hasta_que(libre)
		var s: Dictionary = main.s
		s.units = s.units.filter(func(u): return u.team != "enemy" or u.x > 14)
		main.tablero.sync_views()
		for p in [["maidana", 3, 7], ["clara", 18, 11], ["dante", 10, 9], ["noemi", 12, 10], ["nico", 13, 5]]:
			var u: Dictionary = Game.unit_by_id(s, p[0]); u.x = p[1]; u.y = p[2]; main.tablero.place(p[0], p[1], p[2])
		s.turn = 5
		main.tablero.set_zoom(44.0)
		main.end_turn()
		await hasta_que(dice("El piso tiembla")); await cuadros(20); print(main.hud._dlg_txt.text); await foto("20-tiembla")
		await hasta_que(libre); await cuadros(90); await foto("21-aviso")
		main.tablero.focus(11, 4, true); await cuadros(90); await foto("22-grietas")
		s.turn = 7
		main.cycle()
		await hasta_que(func(): return main.tablero.huerta._s_coloso > 0.4); await foto("23-rompe")
		await hasta_que(dice("El casco se abre")); await cuadros(60); await foto("24-asomado")
		await hasta_que(dice("Va hacia")); await cuadros(110); await foto("25-hacia")
		await hasta_que(libre); await cuadros(60); await main.tablero.focus(11, 4, true); await cuadros(60); await foto("26-turno8")
		main.cycle()
		for z in [4.2, 6.5, 8.6, 10.5, 13.0]:
			await hasta_que(func(): return main.tablero.huerta._s_coloso > z); await foto("27-cruza-%d" % int(z * 10))
		await hasta_que(dice("El árbol tarda")); await cuadros(100); await foto("28-caido")
		await hasta_que(libre); await cuadros(60)
		main.tablero.set_zoom(30.0); await cuadros(40); await main.tablero.focus(11, 8, true); await cuadros(60); await foto("29-entera")
		main.tablero.set_zoom(62.0); await cuadros(40); await main.tablero.focus(12, 7, true); await cuadros(60); await foto("30-hoyo")
		for id in ["quiroga", "ibarra", "maidana", "noemi", "greta", "nico", "clara", "dante"]:
			var u = Game.unit_by_id(s, id)
			if u == null or id == "dante": continue
			var k := ["quiroga", "ibarra", "maidana", "noemi", "greta", "nico", "clara"].find(id)
			u.x = 8 + k; u.y = 15; main.tablero.place(id, u.x, 15)
		s.coloso.cierra = s.turn
		main.cycle()
		await hasta_que(func(): return main.tablero.huerta._puerta != null); await cuadros(50); await foto("31-puerta")
		await hasta_que(dice("salvé una rama")); await cuadros(50); await foto("32-rama")
		main.hud.avanzar(); await cuadros(6); main.hud.avanzar(); await cuadros(60); await foto("33-decision")
		await hasta_que(func(): return main.mode == "over"); await cuadros(120); await foto("34-final")
	if que.contains("c"):
		main.new_game(7)
		await hasta_que(libre)
		var s: Dictionary = main.s
		for u in s.units:
			if u.team == "enemy" and u.y > 6: u.alive = false
		var pon := func(id: String, x: int, y: int) -> Dictionary:
			var u: Dictionary = Game.unit_by_id(s, id); u.x = x; u.y = y; u.acted = false; main.tablero.place(id, x, y); return u
		var dante: Dictionary = pon.call("dante", 11, 12)
		pon.call("nico", 12, 13); pon.call("maidana", 9, 15); pon.call("noemi", 14, 15)
		Game.act_harvest(s, dante, Game.bed_by_id(s, "calabazas")); dante.acted = false
		main.tablero.sync_views(); main.tablero.repaint(); main.refresh()
		main.tablero.set_zoom(62.0); await main.tablero.focus(11, 14, true); await cuadros(60); await foto("40-umbral")
		main.click_tile(12, 13); await cuadros(60); await main.click_tile(12, 12); await cuadros(90); await foto("41-tomar")
		main.pick_menu("tomar"); await hasta_que(libre); await cuadros(40)
		var n: Dictionary = pon.call("nico", 11, 14); main.click_tile(11, 14); await cuadros(60); main.click_tile(11, 14); await cuadros(90); await foto("42-en-el-umbral")
		main.pick_menu("cancel"); main.cancel(); await cuadros(40)
		n = pon.call("nico", 11, 15); main.click_tile(11, 15); await cuadros(60); main.click_tile(11, 15); await cuadros(90); await foto("43-a-salvo")
	quit()
