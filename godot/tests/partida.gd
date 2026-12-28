extends SceneTree
# Juega una partida entera por la interfaz, como lo haría una persona: elige cada pieza,
# la mueve, abre el menú y actúa; el turno termina solo cuando ya movieron todas. Al
# empezar cada turno, además, abre y cierra el menú del mapa y mira la ficha de un guardia.
# Sirve para comprobar que el flujo completo (movimiento, menús, fichas, pronóstico,
# palanca, inundación, derrumbe, turnos de la IA y final) anda sin errores.
#
#   godot --headless --path godot --fixed-fps 60 --script res://tests/partida.gd -- [semilla]
#
# Con una carpeta como segundo argumento guarda capturas de los momentos clave (hace
# falta una pantalla: xvfb-run -a godot --rendering-driver opengl3 --resolution 1280x800 ...).

const Game = preload("res://src/core/game.gd")
const Data = preload("res://src/data/data.gd")

var main: Node
var dir := ""
var vistos := {}
var fallas := 0
var revisado := 0                       # el último turno en que se probaron el menú del mapa y la ficha


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var semilla := int(args[0]) if args.size() > 0 else 7919
	if args.size() > 1:
		dir = args[1]
		DirAccess.make_dir_recursive_absolute(dir)
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	# Mientras juega no dibuja; solo unos cuadros antes de cada captura. Necesita
	# --fixed-fps 60, y hay que sacarlo si el juego llega a tener partículas de GPU.
	RenderingServer.render_loop_enabled = false
	_correr(semilla)


func foto(nombre: String) -> void:
	if dir == "" or vistos.has(nombre):
		return
	vistos[nombre] = true
	RenderingServer.render_loop_enabled = true
	for i in 5:
		await process_frame
	await RenderingServer.frame_post_draw
	RenderingServer.render_loop_enabled = false
	root.get_texture().get_image().save_png(dir.path_join(nombre + ".png"))
	print("captura: ", nombre)


func ok(cond: bool, que: String) -> void:
	if not cond:
		fallas += 1
		print("  FALLA  turno %d: %s" % [main.s.turn, que])


# Con el turno recién empezado y nada elegido: la pantalla limpia, el menú del mapa al
# tocar una casilla vacía y la ficha de un guardia al tocarlo.
func _revisar_turno() -> void:
	var hud = main.hud
	var s: Dictionary = main.s
	ok(not hud.unit_open() and not hud.menu_open() and not hud.forecast_open(), "el turno empieza con la pantalla limpia")
	var libre := []
	for y in range(s.h - s.fallen):
		for x in range(s.w):
			if libre.is_empty() and Game.walkable(s, x, y) and Game.unit_at(s, x, y) == null:
				libre = [x, y]
	main.click_tile(libre[0], libre[1])
	ok(main.mode == "map" and hud.menu_open(), "una casilla vacía abre el menú del mapa")
	await foto("menu-del-mapa")
	main.pick_map("goal")
	ok(hud.goal_open() and main.mode == "idle", "Objetivo abre el objetivo")
	hud.close_goal()
	for u in s.units:
		if u.team == "enemy" and Game.on_map(u):
			main.click_tile(u.x, u.y)
			ok(main.mode == "idle" and hud.unit_open() and is_same(hud.shown, u), "tocar a un guardia abre su ficha")
			await foto("ficha-de-guardia")
			main.click_tile(libre[0], libre[1])
			ok(not hud.unit_open() and main.mode == "idle", "una casilla vacía la cierra")
			break


# A dónde lleva el jugador automático a una pieza: Lena a la palanca y después a su
# salida; el resto, a la puerta de la celda.
func _destino(u: Dictionary) -> Array:
	var s: Dictionary = main.s
	var metas := []
	if u.id == "lena" and not s.leverPulled:
		for y in range(s.h - s.fallen):
			for x in range(s.w):
				if s.tiles[y][x] == "L":
					for d in Game.DIRS:
						metas.append([x + d[0], y + d[1]])
	if metas.is_empty():
		metas = Game.exit_tiles(s, "e" if u.id == "lena" else "E")
	var campo: Dictionary = Game.distance_field(s, metas)
	var mejor := [u.x, u.y]
	var nota: int = campo.get(Game.key(u.x, u.y), 999)
	for k in main.stops:
		var d: int = campo.get(k, 999)
		if d < nota:
			nota = d
			mejor = [Game.key_x(k), Game.key_y(k)]
	return mejor


func _correr(semilla: int) -> void:
	for i in 10:
		await process_frame
	main.new_game(semilla)
	main.tablero.speed = 6.0 if dir == "" else 2.0
	main.hud.speed = main.tablero.speed
	var cuadros := 0
	var acciones := 0
	while main.mode != "over" and cuadros < 400000:
		cuadros += 1
		var hud = main.hud
		var s: Dictionary = main.s
		if hud.talking():
			hud.avanzar()
		elif hud.asking():
			hud.responder(true)
		elif main.mode == "idle":
			var pend: Array = Game.pending_units(s, "player")
			if revisado != s.turn:
				revisado = s.turn
				await _revisar_turno()
			elif not pend.is_empty():
				var u: Dictionary = pend[0]
				main.select(u)
				ok(hud.unit_open() and is_same(hud.shown, u), "elegir una pieza abre su ficha")
				var d := _destino(u)
				main.point_at(d[0], d[1])
				main.click_tile(d[0], d[1])
				acciones += 1
		elif main.mode == "menu" and hud.menu_open():
			var ids: Array = hud._menu_items.map(func(it): return it.id)
			for id in ["lever", "escape", "attack", "open", "heal", "wait"]:
				if ids.has(id):
					if id != "wait":
						await foto("menu-" + id)
					main.pick_menu(id)
					break
		elif main.mode == "target":
			main.click_tile(main.targets[0].x, main.targets[0].y)
		elif main.mode == "forecast":
			await foto("pronostico")
			main._atacar()
		var tab = main.tablero
		if tab._flood != null and tab.now - tab._flood.t0 > tab._flood.dur * 0.6:
			await foto("inundacion")
		if tab._sueltas.size() > 0 and tab.now - tab._sueltas[0].t0 > tab._sueltas[0].dur * 0.45:
			await foto("derrumbe")
		if s.phase == "enemy" and s.turn == 2:
			await foto("guardia")
		await process_frame
	for i in 120:
		await process_frame
	await foto("final")
	var s: Dictionary = main.s
	ok(main.mode == "over" and main.hud.end_open(), "la partida termina en la pantalla final")
	ok(not main.hud.unit_open() and not main.hud.menu_open(), "sin fichas ni menús abiertos")
	print("resultado: %s (%s) · turno %d · vecinos a salvo %d, perdidos %d · acciones del jugador %d · cuadros %d · fallas %d" % [s.result, s.reason, s.turn, s.escapedNpc, s.lostNpc, acciones, cuadros, fallas])
	main.sonido.callar()                                # que no quede nada sonando al cerrar
	for i in 12:                                        # el motor de audio suelta las voces en su propio hilo
		OS.delay_msec(25)
		await process_frame
	quit(fallas)
