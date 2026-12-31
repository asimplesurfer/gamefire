extends "res://tests/captura_casco.gd"
# Capturas del capítulo de la cubierta helada (Todos arriba), con el juego de verdad.
#
#   $GODOT --path godot --rendering-driver opengl3 --resolution 1600x1000 --fixed-fps 60 --script res://tests/captura_helada.gd -- <carpeta> <cuáles>
#
#   a  el mapa entero, desde los cuatro lados     b  las cuatro zonas, de cerca
#   c  las cunas: cerrada, encendida y vacía       d  el calor antes de mover, y al terminar el turno
#   e  un hielo que se parte     f  el gancho, el hueco y una mina     g  elegir a los cuatro

const GRUPO := ["maidana", "noemi", "greta", "clara"]


func legado_helada(extra: Dictionary) -> Dictionary:
	var l := legado(extra)
	return l


func poner_helada(l, van: Array = GRUPO) -> void:
	var c := Data.chapter("chapter_helada")
	var s: Dictionary = Game.create_game(c, 4, l)
	Game.set_down(s, van)
	main.chapter = c
	main.s = s
	main.tablero.set_state(s)
	main.tablero.resize()
	main.hud.campania = "cimbel"
	main.hud.capitulo = 6
	main.hud.telon(false)
	main.hud.show_title(false)
	main.set_mode("idle")
	main.refresh()


func llevar(id: String, x: int, y: int) -> void:
	var u: Dictionary = Game.unit_by_id(main.s, id)
	assert(Game.walkable(main.s, x, y))
	u.x = x
	u.y = y
	var v = main.tablero.views[id]
	v.x = float(x)
	v.y = float(y)
	v.hy = main.tablero.stand(x, y)


func correr() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	RenderingServer.render_loop_enabled = false
	seed(5)
	await esperar(6)
	var t = main.tablero
	poner_helada(legado_helada({"caidos": [], "salas": []}))
	await esperar(60)
	if "a" in cuales:
		main.hud.visible = false
		for i in 4:
			mirar_a(18, 11.5, 40, i * PI / 2)
			await esperar(30)
			await foto("a%d-entero" % i)
		main.hud.visible = true
	if "b" in cuales:
		for z in [["relevo", 6, 5], ["galeria", 20, 5], ["pasillo", 30, 13], ["deposito", 14, 18]]:
			mirar_a(z[1], z[2], 84)
			await esperar(30)
			await foto("b-" + z[0])
	quit()
