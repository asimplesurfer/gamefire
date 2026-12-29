extends SceneTree
# Guarda capturas de los relevos y los logros de Cimbel: el título con el botón Logros, el
# panel con la partida a medio camino, Vera que pide el proyector al terminar la cosecha y
# la pantalla de ese final, y Vera como una más en la cubierta central, con su ficha.
#   xvfb-run -a godot --path godot --rendering-driver opengl3 --resolution 1280x800 \
#     --fixed-fps 60 --script res://tests/captura_oficio.gd -- /ruta/de/salida

const Game = preload("res://src/core/game.gd")
const Oficio = preload("res://tests/oficio.gd")

var dir := "user://capturas"
var main: Node


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		dir = args[0]
	DirAccess.make_dir_recursive_absolute(dir)
	limpiar()
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	RenderingServer.render_loop_enabled = false        # solo se dibuja para cada foto. Necesita --fixed-fps 60
	_correr()


func limpiar() -> void:
	for a in Oficio.ARCHIVOS:
		if FileAccess.file_exists(a):
			DirAccess.remove_absolute(a)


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


# espera a que pase algo, pasando los diálogos y tomando la decisión señalada
func hasta_que(que: Callable, tope: int = 14000) -> bool:
	for i in tope:
		if que.call():
			return true
		if main.hud.talking() and i % 4 == 0:
			main.hud.avanzar()
		if main.hud.choosing() and i % 4 == 0:
			main.hud.elegir_habilidad(-1)
		await process_frame
	print("no pasó lo que se esperaba")
	return false


func hasta(modo: String) -> void:
	await hasta_que(func(): return main.mode == modo and not main.hud.talking() and not main.hud.asking())


func dice(parte: String) -> Callable:
	return func(): return main.hud._dlg.visible and main.hud._dlg_txt.text.contains(parte)


# la campaña con Greta y Clara muertas, jugada hasta el capítulo n
func con_legados(n: int) -> void:
	main.dejar_legado(1, null)
	var l: Dictionary = Oficio.avance(true, true, n)
	for k in l:
		main.dejar_legado(int(k), l[k])


func _correr() -> void:
	await cuadros(30)
	var hud = main.hud
	main.elegir_campania("cimbel")
	con_legados(1)
	main.show_title()
	await cuadros(40)
	await foto("01-titulo")
	main._pedido("logros")
	await cuadros(40)
	await foto("02-logros")
	hud.close_logros()

	# la cosecha sin Clara: Vera pide el proyector
	con_legados(2)
	main.elegir_capitulo(2)
	main.new_game(4)
	await hasta("idle")
	main.s.result = "victory"
	main.finish()
	await hasta_que(dice("Puedo llevarlo yo"))
	await cuadros(50)
	await foto("03-vera-lo-pide")
	await hasta_que(dice("La correa todavía"))
	await cuadros(50)
	await foto("04-se-lo-cuelga")
	await hasta("over")
	await cuadros(90)
	await foto("05-final-de-la-cosecha")

	# y en la cubierta central es una más
	main._pedido("onward")
	await hasta_que(func(): return main.cap == 3 and main.mode == "busy")
	con_legados(4)
	main.elegir_capitulo(4)
	main.new_game(4)
	await hasta_que(dice("Hoy, casi siempre"))
	await cuadros(50)
	await foto("06-la-mesa")
	await hasta("idle")
	await cuadros(60)
	var v: Dictionary = Game.unit_by_id(main.s, "vera")
	main.click_tile(v.x, v.y)
	await cuadros(70)
	await foto("07-vera-en-la-mesa")
	main._pedido("detail")
	await cuadros(90)
	await foto("08-detalle-de-vera")
	main.atras()
	await cuadros(60)
	main.atras()
	main.cancel()
	await cuadros(20)
	main._pedido("logros")
	await cuadros(5)
	hud.close_logros()
	main.dejar_legado(1, null)
	main.clear_save()
	limpiar()
	quit(0)
