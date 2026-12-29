extends SceneTree
# Juega el capítulo 2 de Cimbel (la sala de relevo) y guarda capturas: el título, la charla
# del pasillo de retrato a retrato, la llegada a la sala con luz, el apagón, el cartel del
# turno, la sala desde los cuatro ángulos, la ficha de una cápsula, la ficha de detalle, la
# cura con confirmación, un combate (el zoom y la barra de experiencia), la ficha al dejar
# el cursor quieto, el menú del mapa, la última línea de quien cae, el registro que
# revienta, las cápsulas que se abren, la charla del final y, en otra partida, las dos
# cápsulas rotas. Con «movil» después de la ruta saca solo las de interfaz.
#   xvfb-run -a godot --path godot --rendering-driver opengl3 --resolution 1280x800 \
#     --fixed-fps 60 --script res://tests/captura_relevo.gd -- /ruta/de/salida [movil]

const Game = preload("res://src/core/game.gd")

var dir := "user://capturas"
var movil := false
var main: Node


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		dir = args[0]
	movil = args.has("movil")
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
	await cuadros(5)
	await RenderingServer.frame_post_draw
	RenderingServer.render_loop_enabled = false
	root.get_texture().get_image().save_png(dir.path_join(nombre + ".png"))
	print("captura: ", nombre)


# espera a que el juego quede en un modo, pasando los diálogos y los carteles
func hasta(modo: String, tope: int = 12000) -> void:
	for i in tope:
		if main.mode == modo and not main.hud.talking():
			return
		if main.hud.talking() and i % 4 == 0:
			main.hud.avanzar()
		if main.hud.choosing() and i % 4 == 0:
			main.hud.elegir_habilidad()
		await process_frame
	print("no llegó al modo ", modo, " (quedó en ", main.mode, ")")


# espera a que pase algo, pasando lo que haya en el medio
func hasta_que(que: Callable, tope: int = 9000) -> bool:
	for i in tope:
		if que.call():
			return true
		if main.hud.talking() and i % 4 == 0:
			main.hud.avanzar()
		if main.hud.choosing() and i % 4 == 0:
			main.hud.elegir_habilidad()
		await process_frame
	print("no pasó lo que se esperaba")
	return false


# lo mismo, sin pasar nada
func hasta_solo(que: Callable, tope: int = 3000) -> bool:
	for i in tope:
		if que.call():
			return true
		await process_frame
	print("no pasó lo que se esperaba (sin pasar nada)")
	return false


func dice(parte: String) -> Callable:
	return func(): return main.hud._dlg.visible and main.hud._dlg_txt.text.contains(parte)


func llevar(id: String, x: int, y: int) -> Dictionary:
	var u: Dictionary = Game.unit_by_id(main.s, id)
	u.x = x
	u.y = y
	main.tablero.sync_views()
	main.refresh()
	return u


func bicho(id: String, cls: String, x: int, y: int, ai: String = "hunt") -> Dictionary:
	var u: Dictionary = Game._make_unit({"id": id, "cls": cls, "team": "enemy", "x": x, "y": y, "ai": ai}, 0)
	main.s.units.append(u)
	main.tablero.sync_views()
	main.refresh()
	return u


# Saca del tablero al enjambre que ya entró, para que la partida de las capturas siga.
func despejar() -> void:
	for u in main.s.units:
		if u.team == "enemy":
			u.alive = false
		elif u.team == "player":
			u.hp = u.maxhp
	main.tablero.sync_views()
	main.refresh()


func _correr() -> void:
	await cuadros(20)
	var hud = main.hud
	var tab = main.tablero
	main.elegir_campania("cimbel", false)
	main.dejar_legado(1, null)                              # sin partida anterior: la tripulación entera
	main.elegir_capitulo(1)
	await cuadros(30)
	if not movil:
		await foto("01-titulo")
	main.new_game(7)

	# la charla del pasillo: de retrato a retrato, sin el mapa
	await hasta_que(dice("Entramos seis"))
	await cuadros(50)
	await foto("02-pasillo-noemi")
	await hasta_que(dice("Once semanas. La orden"))
	await cuadros(50)
	await foto("03-pasillo-quiroga")
	await hasta_que(dice("Once semanas con eso"))
	await cuadros(50)
	await foto("04-pasillo-ibarra")
	# la llegada: la sala con luz, y el enjambre que todavía no se ve
	await hasta_que(dice("Sala de relevo."))
	await cuadros(90)
	await foto("05-llegada-con-luz")
	await hasta_que(dice("Iniciado."))
	await cuadros(60)
	await foto("06-inician-el-relevo")
	await hasta_que(dice("Se apagan las luces"))
	await cuadros(90)
	await foto("07-apagon")
	await hasta_que(dice("Cortaron la línea"))
	await cuadros(60)
	await foto("08-a-oscuras")
	# el cartel del turno, que espera
	await hasta_que(func(): return hud.banner_waiting())
	await cuadros(30)
	await foto("09-cartel-del-turno")
	await hasta("idle")
	await cuadros(60)
	main.point_at(4, 6)
	await cuadros(20)
	await foto("10-turno-1")
	hud.toast("")

	if not movil:
		# la sala desde los cuatro ángulos: el mamparo de adelante va cortado
		for giro in range(1, 4):
			tab.rotate_step(1)
			await cuadros(80)
			await foto("11-giro-%d" % giro)
		tab.rotate_step(1)
		await cuadros(80)
		tab.set_zoom(tab.cam.zoom * 1.5)
		await tab.focus(8, 9, true)
		await cuadros(30)
		await foto("12-tarima")
		await tab.focus(8, 3, true)
		await cuadros(30)
		await foto("13-popa")
		await tab.focus(8, 15, true)
		await cuadros(30)
		await foto("14-proa")
		tab.rotate_step(1)
		await cuadros(80)
		await tab.focus(13, 3, true)
		await cuadros(30)
		await foto("14b-popa-de-costado")
		tab.rotate_step(-1)
		await cuadros(80)
		tab.set_zoom(tab.cam.zoom / 1.5)
		await tab.focus(8, 9, true)
		await cuadros(30)

	# la ficha de una cápsula
	var capsula: Dictionary = Game.unit_by_id(main.s, "capsula1")
	main.click_tile(capsula.x, capsula.y)
	await cuadros(70)
	await foto("15-ficha-de-la-capsula")
	main.atras()
	await cuadros(20)

	# dejar el cursor quieto sobre alguien: sale su ficha
	main.point_at(9, 10)
	await cuadros(3)                                        # (el segundo se cuenta desde que el juego ve el cursor ahí)
	OS.delay_msec(1200)
	await cuadros(40)
	await foto("16-ficha-por-cursor")
	main.point_at(4, 6)
	await cuadros(20)

	# la ficha de detalle
	main.click_tile(7, 8)
	await cuadros(30)
	main._pedido("detail")
	await cuadros(90)
	await foto("17-detalle-quiroga")
	main.atras()
	await cuadros(60)
	main.atras()
	await cuadros(20)
	main.click_tile(8, 10)
	await cuadros(30)
	main._pedido("detail")
	await cuadros(90)
	await foto("18-detalle-noemi")
	main.atras()
	await cuadros(60)
	main.atras()
	await cuadros(20)

	# curar una cápsula: primero muestra cuánto
	despejar()
	Game.unit_by_id(main.s, "capsula1").hp = 5
	llevar("noemi", 6, 10)
	main.click_tile(6, 10)
	await cuadros(30)
	main.click_tile(6, 10)
	await hasta_solo(func(): return hud.menu_open())
	await cuadros(30)
	await foto("19-menu-curar")
	main.pick_menu("heal")
	await hasta_solo(func(): return hud.forecast_open())
	await cuadros(40)
	await foto("20-confirmar-la-cura")
	main._atacar()
	await hasta("idle")
	llevar("noemi", 8, 10)

	# un combate lejos de la luz: el pronóstico avisa, la cámara se acerca y la experiencia se llena sobre la pieza
	var presa := bicho("presa", "cortador", 7, 2)
	presa.spd = 0
	presa.str = 0
	presa.hp = 3
	var nico: Dictionary = llevar("nico", 7, 4)
	nico.skl = 40
	nico.xp = 30
	main.click_tile(7, 4)
	await cuadros(30)
	main.click_tile(7, 3)
	await hasta_solo(func(): return hud.menu_open())
	main.pick_menu("attack")
	await hasta_solo(func(): return hud.forecast_open() or main.mode == "target")
	if main.mode == "target":
		main.click_tile(7, 2)
		await hasta_solo(func(): return hud.forecast_open())
	await cuadros(40)
	await foto("21-pronostico-lejos-de-la-luz")
	main._atacar()
	await cuadros(34)
	await foto("22-combate-zoom")
	await hasta_solo(func(): return tab.views["nico"].xp != null, 900)
	await cuadros(14)
	await foto("23-experiencia-llenando")
	await cuadros(26)
	await foto("24-experiencia-llena")
	await hasta("idle")
	await cuadros(60)
	await foto("25-despues-del-combate")
	llevar("nico", 9, 8)

	if not movil:
		# el menú del mapa, con la vuelta al título
		main.click_tile(3, 6)
		await hasta_solo(func(): return hud.menu_open())
		await cuadros(40)
		await foto("26-menu-del-mapa")
		main.atras()
		await cuadros(20)

		# Greta sale de la luz y suelda un conducto de popa
		llevar("greta", 3, 2)
		main.click_tile(3, 2)
		await cuadros(30)
		main.click_tile(3, 1)
		await hasta_solo(func(): return hud.menu_open())
		await cuadros(30)
		await foto("27-menu-soldar")
		main.pick_menu("seal")
		await hasta("idle")
		llevar("greta", 9, 10)

		# turnos: salen roedores, avisa el registro, revienta
		main.end_turn()
		await hasta_que(dice("El registro del piso"))
		await cuadros(60)
		await foto("28-aviso-del-registro")
		await hasta("idle")
		await cuadros(30)
		await foto("29-turno-2")
		for turno in [3, 4, 5]:
			despejar()
			main.end_turn()
			await hasta_que(func(): return main.s.turn >= turno)
			await hasta("idle")
		await foto("30-turno-5")
		despejar()
		main.end_turn()
		await hasta_que(func(): return main.s.tiles[17][8] == "O")
		await cuadros(25)
		await foto("31-revienta")
		await hasta_que(func(): return main.s.turn >= 6)
		await hasta("idle")
		await cuadros(30)
		await foto("32-turno-6")

		# alguien cae: dice su última línea
		despejar()
		var mata := bicho("mata", "cortador", 10, 11)
		mata.str = 30
		mata.skl = 60
		Game.unit_by_id(main.s, "greta").hp = 2
		main.end_turn()
		await hasta_que(dice("soplete"), 4000)
		await cuadros(50)
		await foto("33-ultima-linea")
		await hasta_que(func(): return main.s.turn >= 7)
		await hasta("idle")
		await cuadros(30)
		await foto("34-relevo")

		# al último turno del deshielo, con la sala despejada, para ver cómo se abren
		despejar()
		main.s.turn = 8
		hud.sync(main.s)
		var resto := bicho("resto", "cortador", 8, 1)
		resto.spd = 0
		resto.str = 0
		resto.hp = 90
		main.end_turn()
		await hasta_que(func(): return main.s.flags.get("thawed", false))
		await hasta_que(dice("Clara, operadora"))
		await cuadros(150)
		await foto("35-despertar")
		await hasta("idle")
		await cuadros(40)
		await foto("36-turno-9")
		var dante: Dictionary = Game.unit_by_id(main.s, "dante")
		main.click_tile(dante.x, dante.y)
		await cuadros(40)
		main._pedido("detail")
		await cuadros(90)
		await foto("37-detalle-dante")
		main.atras()
		await cuadros(60)
		main.atras()
		await cuadros(20)

		# la sala limpia: la charla del final, de retrato a retrato
		resto.alive = false
		tab.sync_views()
		main.end_turn()
		await hasta_que(dice("La radio de largo alcance"))
		await cuadros(50)
		await foto("38-final-retratos")
		await hasta_que(dice("No responde desde antes"))
		await cuadros(50)
		await foto("39-final-quiroga")
		await hasta("over")
		await cuadros(60)
		await foto("40-final")

		# otra partida: se rompen las dos cápsulas y todos huyen
		hud.hide_end()
		main.dejar_legado(1, null)
		main.elegir_capitulo(1)
		main.new_game(9)
		await hasta("idle")
		despejar()
		for id in ["capsula1", "capsula2"]:
			Game.unit_by_id(main.s, id).hp = 1
		bicho("roe1", "roedor", 4, 8, "roe")
		bicho("roe2", "roedor", 12, 8, "roe")
		main.end_turn()
		await hasta_que(dice("Las dos cápsulas están rotas"))
		await cuadros(50)
		await foto("41-capsulas-rotas")
		await hasta_que(func(): return main.s.units.any(func(u): return u.team == "player" and u.escaped and tab.views[u.id].alpha < 0.9), 4000)
		await cuadros(6)
		await foto("42-huyen")
		await hasta("over")
		await cuadros(60)
		await foto("43-sala-perdida")
	main.dejar_legado(1, null)
	main.clear_save()
	quit(0)
