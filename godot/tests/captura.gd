extends SceneTree
# Abre el juego, arranca una partida y guarda capturas de pantalla. Para mirar cómo se ve
# sin abrir el editor:
#   xvfb-run -a godot --path godot --rendering-driver opengl3 --resolution 1280x800 \
#     --fixed-fps 60 --script res://tests/captura.gd -- /ruta/de/salida

const Game = preload("res://src/core/game.gd")

var dir := "user://capturas"
var main: Node


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		dir = args[0]
	DirAccess.make_dir_recursive_absolute(dir)
	main = load("res://main.tscn").instantiate()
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


func _correr() -> void:
	await cuadros(20)
	await foto("01-titulo")
	main.new_game(7919)
	await cuadros(40)
	main.hud.avanzar()
	await cuadros(4)
	main.hud.avanzar()
	await cuadros(90)
	await foto("02-dialogo")
	await hasta("idle")
	await cuadros(40)
	await foto("03-turno")

	# Lena: la ficha con su retrato, y la pieza en la mano
	var lena: Dictionary = Game.unit_by_id(main.s, "lena")
	main.tablero.focus(lena.x, lena.y, true)
	await cuadros(40)
	main.point_at(lena.x, lena.y)
	main.click_tile(lena.x, lena.y)
	await cuadros(30)
	await foto("04-lena")
	var destino = null
	for k in main.stops:
		if k != Game.key(lena.x, lena.y):
			destino = [Game.key_x(k), Game.key_y(k)]
	if destino != null:
		main.point_at(destino[0], destino[1])
		await cuadros(12)
		await foto("05-lena-en-la-mano")
		main.click_tile(destino[0], destino[1])
		await hasta("menu")
		await cuadros(10)
		await foto("06-menu")
		main.cancel()
	main.cancel()
	main.tablero.set_zoom(110)
	main.tablero.focus(lena.x, lena.y, true)
	await cuadros(60)
	await foto("07-lena-de-cerca")
	main.tablero.rotate_step(2)
	await cuadros(80)
	await foto("08-lena-de-espaldas")
	main.tablero.rotate_step(-2)
	main.tablero.set_zoom(64)

	# Cayo y la zona de peligro
	var cayo: Dictionary = Game.unit_by_id(main.s, "cayo")
	main._pedido("danger")
	main.tablero.focus(cayo.x, cayo.y, true)
	await cuadros(60)
	main.click_tile(cayo.x, cayo.y)
	await cuadros(20)
	await foto("09-cayo")
	main.cancel()
	main._pedido("danger")
	main.tablero.rotate_step(1)
	await cuadros(50)
	await foto("10-girado")
	main.tablero.rotate_step(-1)

	main.hud.show_help()
	await cuadros(5)
	await foto("11-ayuda")
	main.hud.close_help()
	main.s.result = "victory"
	main.s.escapedNpc = 7
	main.s.flags.lenaHelped = true
	main.finish()
	await cuadros(80)
	await foto("12-final")
	main.clear_save()
	quit()
