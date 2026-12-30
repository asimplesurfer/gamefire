extends SceneTree
# Juega el capítulo 3 de Cimbel (la cubierta central) y guarda capturas: el título, la mesa
# de retrato a retrato, la cubierta con su marcador, la consola de compuertas, una caja en
# brazos, una conversación, la llegada al pasillo de servicio, lo que decide Greta, una
# terminal, el juicio y el final.
#   xvfb-run -a godot --path godot --rendering-driver opengl3 --resolution 1280x800 \
#     --fixed-fps 60 --script res://tests/captura_mesa.gd -- /ruta/de/salida

const Game = preload("res://src/core/game.gd")

const ARCHIVOS := ["user://cimbel.avance.v1.json", "user://cimbel.cap3.v1.json"]

var dir := "user://capturas"
var main: Node


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		dir = args[0]
	DirAccess.make_dir_recursive_absolute(dir)
	for a in ARCHIVOS:
		if FileAccess.file_exists(a):
			DirAccess.remove_absolute(a)
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	RenderingServer.render_loop_enabled = false        # solo se dibuja para cada foto. Necesita --fixed-fps 60
	_correr()


func cuadros(n: int) -> void:
	for i in n:
		await process_frame


func foto(nombre: String) -> void:
	RenderingServer.render_loop_enabled = true
	await cuadros(5)
	await RenderingServer.frame_post_draw
	RenderingServer.render_loop_enabled = false
	root.get_texture().get_image().save_png(dir.path_join(nombre + ".png"))
	print("captura: ", nombre)


# espera a que el juego quede en un modo, pasando los diálogos; las decisiones, la señalada
func hasta(modo: String, tope: int = 14000) -> void:
	for i in tope:
		if main.mode == modo and not main.hud.talking() and not main.hud.asking():
			return
		if main.hud.talking() and i % 4 == 0:
			main.hud.avanzar()
		if main.hud.choosing() and i % 4 == 0:
			main.hud.elegir_habilidad()
		await process_frame
	print("no llegó al modo ", modo, " (quedó en ", main.mode, ")")


# espera a que pase algo, pasando los diálogos pero no las decisiones
func hasta_que(que: Callable, tope: int = 9000) -> bool:
	for i in tope:
		if que.call():
			return true
		if main.hud.talking() and i % 4 == 0:
			main.hud.avanzar()
		await process_frame
	print("no pasó lo que se esperaba")
	return false


func dice(parte: String) -> Callable:
	return func(): return main.hud._dlg.visible and main.hud._dlg_txt.text.contains(parte)


func llevar(id: String, x: int, y: int) -> Dictionary:
	var u: Dictionary = Game.unit_by_id(main.s, id)
	assert(Game.walkable(main.s, x, y), "%s no puede ir a (%d, %d): es un muro" % [id, x, y])
	u.x = x
	u.y = y
	main.tablero.sync_views()
	main.refresh()
	return u


func despejar() -> void:
	for u in main.s.units:
		if u.team == "enemy":
			u.alive = false
	main.tablero.sync_views()
	main.refresh()


func _correr() -> void:
	await cuadros(30)
	var hud = main.hud
	var tab = main.tablero
	main.elegir_campania("cimbel", false)
	main.elegir_capitulo(4)
	await cuadros(30)
	await foto("01-titulo")

	# --- la mesa ---
	main.new_game(7)
	await hasta_que(dice("Sopa de sobre"))
	await cuadros(50)
	await foto("02-mesa")
	await hasta_que(dice("La cubierta central. El comedor está cerrado"))
	await cuadros(80)
	await foto("03-cubierta-llegada")
	await hasta("idle")
	var s: Dictionary = main.s
	await cuadros(60)
	await foto("04-turno-1")

	# --- la consola ---
	main.click_tile(17, 5)
	await cuadros(50)
	await foto("05-consola")
	main.click_tile(18, 6)
	await hasta_que(func(): return Game.door_by_id(s, "comedorEstribor").open)
	await hasta_que(func(): return main.mode == "consola")
	main.click_tile(21, 2)
	await hasta_que(func(): return Game.door_by_id(s, "enfermeria").open)
	await hasta("idle")
	await cuadros(40)
	await foto("06-compuertas-abiertas")

	# --- una caja en brazos, y el enjambre que anda suelto ---
	despejar()
	var nico: Dictionary = llevar("nico", 25, 2)
	Game.act_carry(s, nico, Game.crate_at(s, 25, 2))
	nico.acted = false
	llevar("nico", 20, 4)
	llevar("maidana", 20, 3)
	var suelto: Dictionary = Game._make_unit({"id": "suelto", "cls": "cortador", "team": "enemy", "x": 19, "y": 1, "ai": "hunt"}, 0)
	s.units.append(suelto)
	tab.sync_views()
	main.refresh()
	await cuadros(40)
	await foto("07-con-la-caja")
	main.click_tile(20, 4)
	await cuadros(30)
	main.click_tile(19, 5)
	await hasta_que(func(): return hud.menu_open())
	await cuadros(40)
	await foto("07-menu-con-la-caja")
	main.atras()
	await cuadros(10)
	main.atras()
	await cuadros(20)
	despejar()

	# --- conversar en la mesa ---
	main.click_tile(9, 6)
	await cuadros(30)
	main.click_tile(9, 6)
	await hasta_que(func(): return hud.menu_open())
	await cuadros(30)
	await foto("08-menu-mesa")
	main.pick_menu("charla")
	await cuadros(20)
	if main.mode == "target":
		await foto("09-con-quien")
		var clara: Dictionary = Game.unit_by_id(s, "clara")
		main.click_tile(clara.x, clara.y)
	await hasta_que(dice("Solicito acceso al cuarto de radio"))
	await cuadros(50)
	await foto("10-charla")
	await hasta("idle")

	# --- turno 3: el pasillo de servicio y la tarjeta ---
	llevar("nico", 14, 7)
	for turno in [2, 3]:
		despejar()
		main.end_turn()
		if turno == 3:
			break
		await hasta_que(func(): return s.turn >= turno)
		await hasta("idle")
	await hasta_que(dice("Cuatro puertas que solo él abría"))
	await cuadros(60)
	await foto("11-pasillo")
	await hasta_que(func(): return hud.choosing())
	await cuadros(50)
	await foto("12-tarjeta")
	hud.elegir_habilidad(0)                                 # callar
	await hasta("idle")
	despejar()

	# --- una terminal ---
	var ibarra: Dictionary = llevar("ibarra", 2, 15)
	main.click_tile(2, 15)
	await cuadros(30)
	main.click_tile(2, 15)
	await hasta_que(func(): return hud.menu_open())
	await cuadros(30)
	await foto("13-menu-terminal")
	main.pick_menu("registrar")
	await hasta_que(dice("No se rompió en el abordaje"))
	await cuadros(50)
	await foto("14-registro")
	await hasta("idle")
	# el pasillo, con el enjambre que le llega por el fondo
	Game.start_phase(s, "player")
	llevar("ibarra", 9, 17)
	for p in [[14, 17, "roedor"], [16, 17, "cortador"]]:
		s.units.append(Game._make_unit({"id": "fondo%d" % p[0], "cls": p[2], "team": "enemy", "x": p[0], "y": p[1], "ai": "hunt"}, 0))
	Game._mover_compuerta(s, Game.door_by_id(s, "cartas"), "ibarra", [])
	tab.sync_views()
	tab.rebuild()
	main.refresh()
	main.click_tile(9, 17)
	await cuadros(60)
	await foto("15-pasillo-de-servicio")
	main.atras()
	await cuadros(10)
	main.click_tile(8, 11)
	await hasta_que(func(): return hud.menu_open())
	await cuadros(30)
	await foto("16-menu-del-mapa")
	main.atras()
	await cuadros(10)
	main._pedido("goal")
	await cuadros(40)
	await foto("17-objetivo")
	main.atras()
	await cuadros(10)

	# --- el final, sin que nadie lo descubra ---
	despejar()
	llevar("ibarra", 0, 17)
	Game.act_escape(s, ibarra)
	tab.sync_views()
	s.turn = int(s.rest.turns)
	main.end_turn()
	await hasta("over")
	await cuadros(60)
	await foto("18-final")

	# --- otra partida: Greta avisa, y el capitán lo juzga ---
	hud.hide_end()
	main.elegir_capitulo(4)
	main.new_game(11)
	await hasta("idle")
	s = main.s
	for turno in [2, 3]:
		despejar()
		main.end_turn()
		if turno == 3:
			break
		await hasta_que(func(): return s.turn >= turno)
		await hasta("idle")
	await hasta_que(func(): return hud.choosing())
	hud.elegir_habilidad(1)                                 # avisar
	await hasta_que(dice("Anule esa tarjeta"))
	await cuadros(50)
	await foto("19-aviso")
	await hasta("idle")
	despejar()
	s.turn = int(s.rest.turns)
	main.end_turn()
	await hasta_que(func(): return hud.choosing())
	await cuadros(50)
	await foto("20-juicio")
	hud.elegir_habilidad(2)                                 # al espacio
	await hasta_que(dice("La esclusa de babor se abre una vez"))
	await cuadros(190)                                      # la esclusa se oye antes de que se escriba
	await foto("21-esclusa")
	await hasta("over")
	await cuadros(60)
	await foto("22-final-juicio")
	for a in ARCHIVOS:
		if FileAccess.file_exists(a):
			DirAccess.remove_absolute(a)
	quit(0)
