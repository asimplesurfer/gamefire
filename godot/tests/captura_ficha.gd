extends SceneTree
# Capturas de la ficha de detalle: cada tripulante del capítulo que se pida, a la vista de su
# pieza en el tablero; en el primero, también del título con el mando, los logros y la
# pantalla para configurar el mando.
#   xvfb-run -a godot --path godot --rendering-driver opengl3 --resolution 1280x800 \
#     --fixed-fps 60 --script res://tests/captura_ficha.gd -- /ruta/de/salida [capítulo 0-4] [ids…]

const Game = preload("res://src/core/game.gd")

var dir := "user://capturas"
var cap := 0
var ids: Array = []
var main: Node


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		dir = args[0]
	if args.size() > 1:
		cap = int(args[1])
	ids = Array(args.slice(2))
	DirAccess.make_dir_recursive_absolute(dir)
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	RenderingServer.render_loop_enabled = false
	_correr()


func cuadros(n: int) -> void:
	for i in n:
		await process_frame


func foto(nombre: String) -> void:
	RenderingServer.render_loop_enabled = true
	await cuadros(4)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [dir, nombre])
	RenderingServer.render_loop_enabled = false


func boton(cual: int) -> void:
	var e := InputEventJoypadButton.new()
	e.button_index = cual as JoyButton
	e.pressed = true
	main.mando.evento(e)
	e = e.duplicate()
	e.pressed = false
	main.mando.evento(e)


func _correr() -> void:
	await cuadros(5)
	var hud = main.hud
	main.elegir_campania("cimbel")
	main.elegir_capitulo(cap)
	await cuadros(10)
	if cap == 0:
		boton(JOY_BUTTON_DPAD_UP)
		await cuadros(5)
		await foto("titulo-mando")
		main._pedido("logros")
		await cuadros(20)
		await foto("logros")
		main.atras()
		await cuadros(20)
		main._pedido("pad")
		await cuadros(20)
		await foto("mapeo")
		for i in 9:
			main.mando.omitir()
		await cuadros(5)
		await foto("mapeo-cruceta")
		main.atras()
		await cuadros(20)
		main._dejar_el_mando()
		hud.sin_foco()
	hud.espera_cartel = false
	main.new_game(7)
	for i in 6000:
		await process_frame
		if hud.talking():
			hud.saltar()
			hud.avanzar()
		if hud.choosing():
			hud.elegir_habilidad(0)
		if main.mode == "previa":
			main.seleccionar_personajes()
		if hud.riders_open():
			hud.listos_para_subir()
		if hud.asking():
			hud.responder(true)
		if main.mode == "idle" and not hud.talking() and not hud.modal_open():
			break
	await cuadros(40)
	if ids.is_empty():
		ids = main.s.units.filter(func(u): return u.team == "player" and Game.on_map(u)).map(func(u): return u.id)
	for id in ids:
		var u = Game.unit_by_id(main.s, id)
		if u == null:
			continue
		main.ver_detalle(u)
		await cuadros(70)
		await foto("ficha-%d-%s" % [cap, id])
		main.atras()
		await cuadros(50)
	await foto("despues-%d" % cap)
	quit()
