extends SceneTree
# Juega el arranque de la sala de popa (campaña Cimbel) y guarda capturas: el título con
# las campañas, el primer turno, la ficha con el icono del arma, el aviso de la primera
# racha (diálogo, anclajes con su haz de luz) y la racha misma.
#   xvfb-run -a godot --path godot --rendering-driver opengl3 --resolution 1280x800 \
#     --fixed-fps 60 --script res://tests/captura_nave.gd -- /ruta/de/salida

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
func hasta(modo: String, tope: int = 6000) -> void:
	for i in tope:
		if main.mode == modo and not main.hud.talking():
			return
		if main.hud.talking() and i % 4 == 0:
			main.hud.avanzar()
		await process_frame
	print("no llegó al modo ", modo, " (quedó en ", main.mode, ")")


func _correr() -> void:
	await cuadros(20)
	var hud = main.hud
	var tab = main.tablero
	main.elegir_campania("cimbel", false)
	await cuadros(30)
	await foto("01-titulo")
	main.new_game(7)
	await hasta("idle")
	await cuadros(60)
	await foto("02-turno-1")
	hud.toast("")

	# la sala desde los cuatro ángulos: los mamparos que quedan adelante están enteros
	for giro in range(1, 4):
		tab.rotate_step(1)
		await cuadros(80)
		await foto("02b-giro-%d" % giro)
	tab.rotate_step(1)
	await cuadros(80)
	# la cámara baja, sobre el pasillo de entrada, y de cerca: no tiene que volcarse
	tab.set_zoom(tab.cam.zoom * 1.6)
	await tab.focus(7, 13, true)
	await cuadros(40)
	await foto("02c-pasillo-de-cerca")
	await tab.focus(7, 11, true)
	await cuadros(40)
	await foto("02d-pasillo-de-cerca")
	await tab.focus(7, 2, true)
	await cuadros(40)
	await foto("02e-escaleras-de-arriba")
	tab.set_zoom(tab.cam.zoom / 1.6)
	await tab.focus(7, 7, true)
	await cuadros(30)

	# la ficha de Maidana: el icono de la lanza doble junto a la vida
	var maidana: Dictionary = Game.unit_by_id(main.s, "maidana")
	main.click_tile(maidana.x, maidana.y)
	await cuadros(70)
	await foto("03-ficha")
	main.atras()
	await cuadros(30)

	# dos turnos sin moverse: llega el turno de la primera racha
	main.end_turn()
	await hasta_turno(2)
	await hasta("idle")
	main.end_turn()
	await hasta_turno(3)
	# el diálogo del aviso
	for i in 3000:
		if hud._dlg.visible:
			break
		if hud.banner_waiting() and i % 4 == 0:
			hud.avanzar()
		await process_frame
	await cuadros(50)
	await foto("04-aviso-dialogo")
	for i in 2000:
		if not hud._dlg.visible:
			break
		if i % 6 == 0:
			hud.avanzar()
		await process_frame
	# los anclajes se encienden
	await cuadros(55)
	await foto("05-anclajes")
	tab.set_zoom(tab.cam.zoom * 1.5)
	await cuadros(25)
	await foto("05b-anclajes-de-cerca")
	tab.set_zoom(tab.cam.zoom / 1.5)
	await hasta("idle")
	await cuadros(40)
	await foto("06-turno-de-racha")
	tab.set_zoom(tab.cam.zoom * 1.35)
	await cuadros(20)
	await foto("07-turno-de-racha-cerca")
	tab.set_zoom(tab.cam.zoom / 1.35)

	# Para ver la racha entera: Nico queda suelto en la repisa (la racha lo arrastra) y Noemí
	# junto a una abertura (la saca de la nave). El resto aguanta en el pasillo.
	var nico: Dictionary = Game.unit_by_id(main.s, "nico")
	nico.x = 4
	nico.y = 9
	var noemi: Dictionary = Game.unit_by_id(main.s, "noemi")
	noemi.x = 2
	noemi.y = 8
	tab.sync_views()
	main.refresh()
	await cuadros(10)
	await foto("08-antes-de-la-racha")

	# fin del turno: después del enjambre sopla la racha
	main.end_turn()
	for i in 9000:
		if hud._cartel.visible and hud._cartel_txt.text == "Descompresión" and hud.banner_waiting():
			break
		if hud.talking() and i % 4 == 0:
			hud.avanzar()
		await process_frame
	await foto("09-cartel-de-la-racha")
	for i in 3000:                                          # hasta que empieza a soplar
		if tab._racha_k() > 0.0:
			break
		if hud.talking() and i % 4 == 0:
			hud.avanzar()
		await process_frame
	for n in 9:
		await cuadros(9)
		await foto("09-racha-%d" % (n + 1))
	for i in 3000:                                          # quien salió por la abertura dice su última línea
		if hud._dlg.visible or main.mode == "idle":
			break
		await process_frame
	await cuadros(40)
	await foto("09z-ultima-linea")
	await hasta("idle")
	await cuadros(30)
	await foto("10-despues")
	print("turno ", main.s.turn, " · tripulación ", main.s.units.filter(func(u): return u.team == "player" and Game.on_map(u)).size())
	quit(0)


func hasta_turno(n: int) -> void:
	for i in 12000:
		if main.s.turn >= n:
			return
		if main.hud.talking() and i % 4 == 0 and n != 3:   # (en el turno 3 el aviso se deja para la foto)
			main.hud.avanzar()
		elif main.hud.banner_waiting() and i % 4 == 0:
			main.hud.avanzar()
		await process_frame
	print("no llegó al turno ", n)
