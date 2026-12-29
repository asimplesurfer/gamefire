extends SceneTree
# La pieza en la mano sigue al cursor: pasa por casillas a las que no puede ir (ahí se queda
# donde estaba) y, cuando el cursor vuelve a una casilla a la que sí, va a esa.
# Necesita una ventana de verdad (sin ella el ratón no le llega al juego):
#   xvfb-run -a godot --path godot --rendering-driver opengl3 --resolution 1280x800 \
#     --fixed-fps 60 --script res://tests/mano.gd

const Game = preload("res://src/core/game.gd")

var main: Node
var fallas := 0
var n := 0


func ok(c: bool, que: String) -> void:
	n += 1
	if not c:
		fallas += 1
	print("  %s  %s" % ["bien " if c else "FALLA", que])


func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	RenderingServer.render_loop_enabled = false        # no hace falta dibujar: así corre rápido
	_correr()


func cuadros(k: int) -> void:
	for i in k:
		await process_frame


func mover_raton(p: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = p
	e.global_position = p
	Input.parse_input_event(e)
	await cuadros(2)


func en_pantalla(x: int, y: int) -> Vector2:
	var q: Vector3 = main.tablero.project(x + 0.5, main.tablero.surf(x, y), y + 0.5)
	return Vector2(q.x, q.y)


func _correr() -> void:
	await cuadros(20)
	var hud = main.hud
	var tab = main.tablero
	for camp in [["cimbel", 0], ["cimbel", 1], ["cimbel", 2], ["cimbel", 4]]:
		main.elegir_campania(camp[0], false)
		await cuadros(10)
		main.elegir_capitulo(camp[1]) if main.has_method("elegir_capitulo") else null
		main.new_game(7)
		for i in 9000:
			if main.mode == "idle" and not hud.talking():
				break
			if hud.talking() and i % 4 == 0:
				hud.avanzar()
			if hud.choosing() and i % 4 == 0:               # las decisiones de antes del nivel: la señalada
				hud.elegir_habilidad()
			await process_frame
		var s: Dictionary = main.s
		print("capítulo: ", main.chapter.id)
		for u in s.units.filter(func(o): return o.team == "player" and Game.on_map(o) and not o.has("cosa")):
			main.click_tile(u.x, u.y)
			await cuadros(30)
			if main.mode != "move":
				ok(false, "%s no quedó elegida (modo %s)" % [u.name, main.mode])
				continue
			# solo casillas cuyo centro se ve (un escalón de adelante puede taparlo)
			var a_la_vista := func(x: int, y: int) -> bool:
				var q: Vector2 = en_pantalla(x, y)
				var c: Array = tab.pick(q.x, q.y)
				return c[0] == x and c[1] == y and Rect2(40, 40, 1200, 720).has_point(q)
			var paradas: Array = main.stops.keys().filter(func(k): return k != Game.key(u.x, u.y) and a_la_vista.call(Game.key_x(k), Game.key_y(k)))
			var afuera := []                                # casillas del mapa a las que no puede ir
			for y in s.h:
				for x in s.w:
					if not main.stops.has(Game.key(x, y)) and Game.unit_at(s, x, y) == null and a_la_vista.call(x, y):
						afuera.append([x, y])
			var v: Dictionary = tab.views[u.id]
			# con la pieza todavía en su casilla, la mini ficha tapa algunas casillas: el cursor
			# tiene que llegarles igual
			var ficha: Rect2 = hud._ficha.get_global_rect() if hud._ficha.visible else Rect2()
			var bajo_ficha: Array = paradas.filter(func(k): return ficha.has_point(en_pantalla(Game.key_x(k), Game.key_y(k))))
			if not bajo_ficha.is_empty():
				var c: Dictionary = main.reach[bajo_ficha[0]]
				await mover_raton(en_pantalla(c.x, c.y) + Vector2(3, 0))
				await mover_raton(en_pantalla(c.x, c.y))
				ok(v.held != null and int(v.held.x) == c.x and int(v.held.y) == c.y, "%s: el cursor sobre una casilla tapada por su mini ficha también la lleva (%d,%d; la mano en %s)" % [u.name, c.x, c.y, v.held])
				await mover_raton(en_pantalla(u.x, u.y))
				await cuadros(20)
			else:
				print("    (%s: ninguna parada bajo la mini ficha %s)" % [u.name, ficha])
			if paradas.size() < 2 or afuera.is_empty():
				main.atras()
				await cuadros(10)
				continue
			var mal := 0
			var pruebas := 0
			for i in mini(12, paradas.size() - 1):
				var a: Dictionary = main.reach[paradas[i]]
				var b: Dictionary = main.reach[paradas[paradas.size() - 1 - i]]
				var f: Array = afuera[(i * 7) % afuera.size()]
				await mover_raton(en_pantalla(a.x, a.y))
				var en_a: bool = v.held != null and int(v.held.x) == a.x and int(v.held.y) == a.y
				await mover_raton(en_pantalla(f[0], f[1]))
				var quieta: bool = v.held != null and int(v.held.x) == a.x and int(v.held.y) == a.y
				await mover_raton(en_pantalla(b.x, b.y))
				var en_b: bool = v.held != null and int(v.held.x) == b.x and int(v.held.y) == b.y
				pruebas += 1
				if not (en_a and quieta and en_b):
					mal += 1
					print("    %s: a (%d,%d) %s · afuera (%d,%d) %s · b (%d,%d) %s · la mano en %s" % [u.name, a.x, a.y, en_a, f[0], f[1], quieta, b.x, b.y, en_b, v.held])
			ok(mal == 0, "%s sigue al cursor después de pasar por donde no puede ir (%d idas y vueltas)" % [u.name, pruebas])
			# y al soltarla, queda donde se la veía
			var d: Dictionary = main.reach[paradas[0]]
			await mover_raton(en_pantalla(d.x, d.y))
			await cuadros(30)
			var visto := Vector2(v.x, v.y)
			main.click_tile(d.x, d.y)
			for i in 600:
				if main.mode == "menu":
					break
				await process_frame
			ok(u.x == d.x and u.y == d.y and visto.distance_to(Vector2(d.x, d.y)) < 0.2, "y al soltarla queda en la casilla sobre la que flotaba (%s → %d,%d)" % [visto, u.x, u.y])
			main.atras()
			await cuadros(20)
			main.atras()
			await cuadros(20)
	print("la pieza en la mano: %d comprobaciones, %d fallas" % [n, fallas])
	quit(1 if fallas > 0 else 0)
