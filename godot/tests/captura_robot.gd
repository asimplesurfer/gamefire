extends "res://tests/captura_casco.gd"
# Capturas del casco cuando sale uno solo, con el robot que arma.
#
#   $GODOT --path godot --rendering-driver opengl3 --resolution 1600x1000 --fixed-fps 60 --script res://tests/captura_robot.gd -- <carpeta> <cuáles>
#
#   a  los dos al salir    b  de cerca, girado    c  a la deriva, y el cable que lo trae
#   x  con c: sin la tira de fotos del cable
#   d  los menús    e  recargar    f  lo que se dice al armarlo

const TODOS := ["ibarra", "maidana", "nico", "greta", "clara", "noemi", "dante", "robles", "vera"]


func correr() -> void:
	if cuales == "abcdefghklmo": cuales = "abcdef"
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	RenderingServer.render_loop_enabled = false
	await esperar(6)
	var t = main.tablero
	t.reduced = true
	var l := legado({"caidos": TODOS.map(func(id): return {"id": id, "name": id.capitalize()}), "salas": []})
	poner(l)
	await esperar(10)
	var s: Dictionary = main.s
	var q: Dictionary = Game.unit_by_id(s, "quiroga")
	var r: Dictionary = Game.unit_by_id(s, "robot")
	if "a" in cuales:
		mirar_a(13.5, 17, 110)
		await esperar(8)
		await foto("a-salida")
		mirar_a(14.5, 12, 46)
		await esperar(8)
		await foto("a-entero")
	if "b" in cuales:
		for i in 4:
			mirar_a(r.x + 0.5, r.y + 0.5, 210, i * PI / 2)
			await esperar(8)
			await foto("b%d" % i)
	if "d" in cuales:
		mirar_a(13.5, 17, 90)
		s.espuma = 0
		main.refresh()
		main.click_tile(q.x, q.y)
		await esperar(40)
		main.click_tile(q.x, q.y)
		await esperar(60)
		await foto("d1-sin-espuma")
		main.cancel()
		await esperar(20)
		main.cancel()
		await esperar(20)
		main.click_tile(r.x, r.y)
		await esperar(60)
		await foto("d2-robot-en-la-mano")
		main.cancel()
		await esperar(20)
	if "e" in cuales:
		s.espuma = 0
		q.x = r.x - 1
		q.y = r.y
		t.sync_views()
		main.refresh()
		main.click_tile(q.x, q.y)
		await esperar(40)
		main.click_tile(q.x, q.y)
		await esperar(60)
		await foto("e1-recargar")
		main.pick_menu("recargar")
		await esperar(28)
		await foto("e2-recargando")
		await esperar(160)
	if "c" in cuales:
		t.reduced = false
		for u in s.units: if u.team == "enemy": u.alive = false
		q.merge({"x": 25, "y": 9, "hp": 28, "acted": false}, true)
		r.merge({"x": 21, "y": 10, "acted": false}, true)
		var b: Dictionary = s.units.filter(func(u): return u.cls == "cortador")[0]
		b.merge({"alive": true, "hp": 60, "maxhp": 60, "skl": 90, "str": 12, "x": 24, "y": 9}, true)
		t.sync_views()
		t.rebuild()
		main.refresh()
		s.phase = "enemy"
		var ev := []
		for n in 20:
			ev = Game.act_attack(s, b, q)
			if q.get("flota", false): break
		main.set_mode("busy")
		main.play(ev)
		await hasta(func(): return main.hud._cartel.visible and main.hud._cartel_espera)
		await esperar(20)
		await foto("c0-cartel")
		main.hud.avanzar()
		await esperar(90)
		s.turn += 1
		Game.start_phase(s, "player")
		main.refresh()
		main.set_mode("idle")
		mirar_a(25, 9.5, 84)
		await esperar(100)
		mirar_a(25, 9.5, 84)
		await esperar(4)
		await foto("c1-a-la-deriva")
		main.click_tile(r.x, r.y)
		await esperar(50)
		await foto("c2-robot-en-la-mano")
		main.click_tile(q.x, q.y)
		for i in (12 if not "x" in cuales else 0):
			await esperar(14)
			await foto("c3-%02d" % i)
	if "f" in cuales:
		t.reduced = true
		main.elegir_campania("cimbel", false)
		main.dejar_legado(5, l)
		main.elegir_capitulo(5)
		main.new_game(4)
		for x in [["f1", "sigue en la antesala"], ["f2", "Cuatro ruedas"], ["f3", "desarma en el piso"], ["f4", "Si quedara alguien"], ["f5", "la otra mochila"], ["f6", "viene el enjambre"]]:
			await hasta(dice(x[1]))
			await esperar(70)
			await foto(x[0])
	quit()
