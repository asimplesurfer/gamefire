extends SceneTree
# Juega el capítulo 2 de Cimbel (la sala de relevo, a oscuras) y guarda capturas: el título
# con los capítulos, el primer turno, la tarima y las dos puntas de la sala, la ficha de una
# cápsula, un conducto soldado, el registro que revienta, una cápsula rota (su luz se apaga),
# las cápsulas que se abren (se prenden las luces) y el final.
#   xvfb-run -a godot --path godot --rendering-driver opengl3 --resolution 1280x800 \
#     --fixed-fps 60 --script res://tests/captura_relevo.gd -- /ruta/de/salida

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


func foto(nombre: String) -> void:
	RenderingServer.render_loop_enabled = true
	await cuadros(5)
	await RenderingServer.frame_post_draw
	RenderingServer.render_loop_enabled = false
	root.get_texture().get_image().save_png(dir.path_join(nombre + ".png"))
	print("captura: ", nombre)


# espera a que el juego quede en un modo, pasando los diálogos
func hasta(modo: String, tope: int = 9000) -> void:
	for i in tope:
		if main.mode == modo and not main.hud.talking():
			return
		if main.hud.talking() and i % 4 == 0:
			main.hud.avanzar()
		if main.hud.choosing() and i % 4 == 0:
			main.hud.elegir_habilidad()
		await process_frame
	print("no llegó al modo ", modo, " (quedó en ", main.mode, ")")


func hasta_que(que: Callable, tope: int = 6000) -> bool:
	for i in tope:
		if que.call():
			return true
		await process_frame
	return false


func llevar(id: String, x: int, y: int) -> Dictionary:
	var u: Dictionary = Game.unit_by_id(main.s, id)
	u.x = x
	u.y = y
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
	await foto("01-titulo")
	main.new_game(7)
	await hasta_que(func(): return hud.talking())
	await cuadros(40)
	await foto("02-dialogo")
	await hasta("idle")
	await cuadros(60)
	await foto("03-turno-1")
	hud.toast("")
	tab.set_zoom(tab.cam.zoom * 1.5)
	await tab.focus(6, 7, true)
	await cuadros(30)
	await foto("04-tarima")
	await tab.focus(6, 2, true)
	await cuadros(30)
	await foto("05-popa")
	await tab.focus(6, 12, true)
	await cuadros(30)
	await foto("05b-proa")
	await tab.focus(2, 7, true)
	await cuadros(30)
	await foto("05c-compuerta")
	tab.set_zoom(tab.cam.zoom / 1.5)

	# la ficha de una cápsula
	var capsula: Dictionary = Game.unit_by_id(main.s, "capsula1")
	main.click_tile(capsula.x, capsula.y)
	await cuadros(70)
	await foto("06-ficha-de-la-capsula")
	main.atras()
	await cuadros(20)

	# Greta sale de la luz y suelda un conducto de popa
	llevar("greta", 3, 2)
	var greta: Dictionary = Game.unit_by_id(main.s, "greta")
	main.click_tile(3, 2)
	await cuadros(30)
	main.click_tile(3, 1)
	await hasta_que(func(): return hud.menu_open())
	await cuadros(30)
	await foto("07-menu-soldar")
	main.pick_menu("seal")
	await hasta("idle")
	await cuadros(30)
	await foto("08-conducto-soldado")

	# turnos: salen roedores, avisa el registro, revienta
	main.end_turn()
	await hasta_que(func(): return main.s.turn >= 2)
	await hasta("idle")
	await cuadros(30)
	await foto("09-turno-2")
	tab.set_zoom(tab.cam.zoom * 1.5)
	await tab.focus(7, 12, true)
	await cuadros(30)
	await foto("09b-roedores")
	tab.set_zoom(tab.cam.zoom / 1.5)
	llevar("greta", 7, 8)
	despejar()
	main.end_turn()
	await hasta_que(func(): return main.s.turn >= 3)
	await hasta_que(func(): return hud.talking())
	await cuadros(40)
	await foto("10-aviso-del-registro")
	await hasta("idle")
	await cuadros(30)
	await foto("11-turno-3")
	despejar()
	main.end_turn()
	await hasta_que(func(): return main.s.turn >= 4)
	await hasta("idle")
	despejar()
	main.end_turn()
	await hasta_que(func(): return main.s.tiles[10][6] == "O")
	await cuadros(25)
	await foto("12-revienta")
	await hasta_que(func(): return main.s.turn >= 5)
	await hasta("idle")
	await cuadros(30)
	await foto("13-turno-5")
	tab.set_zoom(tab.cam.zoom * 1.5)
	await tab.focus(6, 9, true)
	await cuadros(30)
	await foto("14-boquete")
	tab.set_zoom(tab.cam.zoom / 1.5)

	# un roedor rompe la cápsula de Dante: su luz se apaga
	despejar()
	Game.unit_by_id(main.s, "capsula2").hp = 1
	var roe: Dictionary = Game._make_unit({"id": "roe1", "cls": "roedor", "team": "enemy", "x": 9, "y": 7, "ai": "roe"}, 0)
	main.s.units.append(roe)
	tab.sync_views()
	main.end_turn()
	await hasta_que(func(): return not Game.unit_by_id(main.s, "capsula2").alive)
	await hasta_que(func(): return main.s.turn >= 6)
	await hasta("idle")
	await cuadros(30)
	await foto("14b-capsula-rota")

	# al último turno del deshielo, con la sala despejada, para ver cómo se abren
	despejar()
	main.s.turn = 8
	hud.sync(main.s)
	var bicho: Dictionary = Game._make_unit({"id": "resto", "cls": "cortador", "team": "enemy", "x": 8, "y": 1, "ai": "hunt"}, 0)
	bicho.spd = 0
	bicho.str = 0
	bicho.hp = 90
	main.s.units.append(bicho)
	tab.sync_views()
	await cuadros(10)
	await foto("15-ultimo-turno")
	main.end_turn()
	await hasta_que(func(): return main.s.flags.get("thawed", false))
	await cuadros(30)
	await foto("16-se-abren")
	await hasta_que(func(): return hud.talking())
	await cuadros(40)
	await foto("17-despertar")
	await hasta("idle")
	await cuadros(40)
	await foto("18-turno-9")
	var robles: Dictionary = Game.unit_by_id(main.s, "robles")
	main.click_tile(robles.x, robles.y)
	await cuadros(70)
	await foto("19-ficha-de-robles")
	main.atras()
	await cuadros(20)

	# la sala limpia: el final
	bicho.alive = false
	tab.sync_views()
	main.end_turn()
	await hasta_que(func(): return hud.talking() or hud.end_open())
	await cuadros(40)
	await foto("20-final-dialogo")
	await hasta("over")
	await cuadros(60)
	await foto("21-final")
	main.dejar_legado(1, null)
	quit(0)
