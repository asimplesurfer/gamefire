extends "res://tests/exterior.gd"
# El casco cuando sale uno solo (Cimbel, capítulo 6), por la interfaz: cómo arma el robot, lo que
# se ve de él, salir despedido y que lo traiga, recargar la espuma y el final. Las reglas solas se
# prueban en casco.gd (el_robot).
#
#   godot --headless --path godot --fixed-fps 60 --script res://tests/robot.gd
#   ... -- entera[/caso]     partidas enteras, con el jugador automático de casco.gd
#   ... -- leer              además, imprime lo que se dijo al empezar

const TODOS := ["quiroga", "ibarra", "maidana", "nico", "greta", "clara", "noemi", "dante", "robles", "vera"]


# Lo que deja la campaña cuando solo queda quien.
func a_solas(quien: String, extra: Dictionary = {}) -> Dictionary:
	var l := {"caidos": TODOS.filter(func(id): return id != quien).map(func(id): return {"id": id, "name": id.capitalize()})}
	l.merge(extra)
	return legado(l)


func cabecera() -> String:
	return " ".join(main.hud._menu_cab.get_children().map(func(l): return l.text))


func _correr() -> void:
	await cuadros(20)
	var tab = main.tablero
	var hud = main.hud

	# --- en el título ---
	main.elegir_campania("cimbel", false)
	for quien in ["quiroga", ""]:
		main.dejar_legado(5, a_solas(quien) if quien != "" else legado({}))
		main.elegir_capitulo(5)
		await cuadros(3)
		var texto: String = hud._titulo_txt.text
		ok(texto.contains("se sale de a dos y atados") == (quien == "") and texto.contains("no queda nadie que sostenga el cable") == (quien != ""), "la presentación no habla de parejas si queda uno solo: %s" % texto)

	# --- cómo lo arma, quede quien quede ---
	for quien in ["quiroga", "maidana", "nico", "greta", "clara"]:
		dichos.clear()
		preguntas.clear()
		await empezar(5, a_solas(quien, {"salas": ["tunel"]} if quien == "nico" else {}))
		var nombre: String = gente(quien).name
		if OS.get_cmdline_user_args().has("leer"): print("\n## %s\n  %s" % [nombre, "\n  ".join(dichos)])
		ok(main.mode == "idle" and not preguntas.any(func(p): return str(p).contains("atado")), "%s: sale sin elegir parejas: %s" % [nombre, preguntas])
		ok(dijo("%s: Al casco no se sale de a uno" % nombre) and dijo("%s: Cuatro ruedas, una batería, un cabrestante." % nombre) and dijo("Si quedara alguien más, no haría falta."), "y lo arma con lo que hay, porque no queda nadie")
		ok(dijo("se fue al vacío con la antesala") == (quien == "nico") and dijo("Lo desarma en el piso del taller") != (quien == "nico"), "con el carro o, si se perdió con la antesala, con sus repuestos")
		ok(not dijo("esclusa. Tendrá") and not dichos.any(func(l): return l.contains("{") or l.contains("@")), "sin la cuerda de la esclusa")
		ok(dichos.all(func(l): return not l.contains(": ") or l.begins_with(nombre + ": ") or not l.get_slice(": ", 0) in ["Quiroga", "Ibarra", "Maidana", "Nico", "Greta", "Clara", "Noemí", "Dante", "Robles", "Vera"]), "y no habla nadie que no esté: %s" % [dichos.filter(func(l): return l.contains(": ") and not l.begins_with(nombre))])
		ok(Game.robot_of(main.s) != null and tab.views.has("robot") and tab.views.robot.pieza != null and en_su_lugar() == "", "y está en el tablero, con su pieza: %s" % en_su_lugar())
	ok(dijo("Vera") == false, "Vera tampoco")

	# --- su ficha, su menú y el marcador ---
	dichos.clear()
	await empezar(6, a_solas("quiroga"))
	var s: Dictionary = main.s
	var q: Dictionary = gente("quiroga")
	var r: Dictionary = gente("robot")
	sin_enjambre()
	ok(tab.casco._tramos().is_empty(), "no hay ningún cable atado")
	for g in s.breaches: g.open = false
	main.refresh()
	ok(marcador().contains("Volver a la esclusa falta 1"), "y el marcador cuenta a una persona, no al robot: %s" % marcador())
	for g in s.breaches: g.open = true
	main.refresh()
	llevar("quiroga", 14, 12)
	llevar("robot", 11, 12)
	hud.show_unit(s, r)
	ok(str(_textos(hud._ficha)).contains("Espuma: 12 cargas") and not hud._pv_barra.visible, "en la ficha, lo que lleva; no tiene vida: %s" % hud._pv.text)
	hud.show_unit(s, q)
	ok(hud._pv_barra.visible, "y la de una persona, como siempre")
	hud.show_unit(s, null)
	await menu_de("robot")
	ok(main.mode == "menu" and menu() == ["wait", "cancel"] and cabecera().contains("Lleva 12 cargas de espuma"), "sin nadie a quien traer, el robot solo se mueve: %s" % [menu()])
	await soltar()

	# --- recargar la espuma ---
	s.espuma = 0
	await menu_de("quiroga")
	var it: Array = hud._menu_items.filter(func(x): return x.id == "espuma")
	ok(it.size() == 1 and it[0].boton.gris and str(it[0].nota).contains("se recarga en el robot") and not menu().has("recargar"), "sin espuma, y lejos del robot, el menú dice dónde hay: %s" % [it])
	main.pick_menu("espuma")
	await cuadros(5)
	ok(main.mode == "menu" and int(s.espuma) == 0, "y tocarlo no hace nada")
	await soltar()
	main.click_tile(q.x, q.y)
	await cuadros(10)
	main.click_tile(r.x, r.y)                        # tocar el robot: va a su lado
	await hasta_que(func(): return main.mode == "menu")
	ok(absi(q.x - r.x) + absi(q.y - r.y) == 1 and menu()[0] == "recargar" and not menu().has("espuma"), "al tocar el robot va a su lado, y ahí puede recargar: %s" % [menu()])
	ok(str(hud._menu_items.filter(func(x): return x.id == "recargar")).contains("+6"), "y dice cuánto")
	main.pick_menu("recargar")
	await hasta("idle")
	ok(s.espuma == 6 and s.robot.repuesto == 6 and q.acted, "llena la mochila, y gasta el turno")

	# --- la última carga ---
	dichos.clear()
	q.acted = false
	r.acted = false
	s.espuma = 1
	var g: Dictionary = Game.open_breaches(s)[0]
	llevar("quiroga", g.x, g.y - 1 if Game.walkable(s, g.x, g.y - 1) else g.y + 1)
	main.sel = q
	main.act(func(): return Game.act_foam(s, q, g.x, g.y))
	await hasta("idle")
	ok(dijo("Quiroga: Vacía. La otra la lleva el robot."), "al echar la última, lo dice: %s" % [dichos])

	# --- un golpe lo saca, y el robot lo trae ---
	q.maxhp = 90
	q.hp = 90
	q.def = 0
	var b: Dictionary = s.units.filter(func(u): return u.cls == "cortador")[0]
	b.merge({"alive": true, "hp": 60, "maxhp": 60, "skl": 90, "str": 24}, true)
	llevar("quiroga", 25, 9)
	llevar("robot", 20, 9)
	llevar(b.id, 24, 9)
	r.acted = false
	q.acted = false
	tab.sync_views()
	await menu_de("quiroga")
	ok(Game.robot_risk(s, q, 25, 9) == 2 and cabecera().contains("El robot lo traería en 2 turnos"), "en el borde, el menú avisa que el robot llega: %s" % cabecera())
	await soltar()
	llevar("robot", 5, 9)
	await menu_de("quiroga")
	ok(Game.robot_risk(s, q, 25, 9) == 99 and cabecera().contains("el robot no llegaría"), "o que no llegaría: %s" % cabecera())
	await soltar()
	llevar("robot", 20, 9)
	s.phase = "enemy"
	var ev: Array = Game.act_attack(s, b, q)
	ok(ev.any(func(e): return e.t == "fling" and e.get("robot", false)) and not ev.any(func(e): return e.t == "tug"), "el cortador lo manda afuera, y nadie lo sujeta")
	main.set_mode("busy")
	main.play(ev)
	await hasta_que(func(): return tab.flotando(q) and en_su_lugar() == "", 900)
	await cuadros(200)
	ok(en_su_lugar() == "" and marcador().contains("Traer a Quiroga con el robot 2 turnos"), "queda flotando, y el marcador pide traerlo: %s %s" % [marcador(), en_su_lugar()])
	sin_enjambre()
	b.alive = false
	s.turn += 1
	Game.start_phase(s, "player")
	s.phase = "player"
	main.refresh()
	main.set_mode("idle")
	ok(Game.pending_units(s, "player").map(func(u): return u.id) == ["robot"], "queda por mover el robot, y nadie más")
	main.click_tile(r.x, r.y)
	await cuadros(15)
	var verdes: Dictionary = tab.hl.heal if tab.hl.heal != null else {}
	ok(tab.hl.targets == [[int(q.x), int(q.y)]] and not verdes.is_empty() and verdes.keys().all(func(k): return Game.hauls(s, r, Game.key_x(k), Game.key_y(k)) != null), "con el robot en la mano se ve desde dónde le llega: %d casillas" % verdes.size())
	var v: Dictionary = tab.views.quiroga
	var c: Vector3 = tab.project(v.x + 0.5, v.hy + 0.9, v.y + 0.5)
	ok(tab.pick(c.x, c.y) == [q.x, q.y] and tab.pick(c.x, c.y - tab.cam.zoom * 2) != [q.x, q.y], "se lo elige tocando su figura: %s" % [tab.pick(c.x, c.y)])
	main.click_tile(q.x, q.y)                       # tocar a quien flota: va y lo trae
	await hasta("idle")
	ok(not q.get("flota", false) and absi(q.x - r.x) + absi(q.y - r.y) == 1 and en_su_lugar() == "" and tab.casco._lanza.is_empty(), "y al tocarlo, va y lo trae a su lado: %s" % en_su_lugar())
	ok(r.acted and not q.acted and main.mode == "idle" and s.phase == "player", "y a Quiroga le queda su turno")

	# --- de lejos: no llega en un turno, y en el último avisa antes de pasar ---
	llevar("quiroga", 25, 9)
	llevar("robot", 6, 9)
	b.alive = true
	b.hp = 60
	llevar(b.id, 24, 9)
	q.hp = 90
	s.phase = "enemy"
	for n in 20:
		if q.get("flota", false): break
		b.acted = false
		ev = Game.act_attack(s, b, q)
	main.set_mode("busy")
	main.play(ev)
	await hasta_que(func(): return tab.flotando(q) and en_su_lugar() == "", 900)
	await cuadros(200)
	sin_enjambre()
	s.turn += 1
	Game.start_phase(s, "player")
	main.refresh()
	main.set_mode("idle")
	await menu_de("robot")
	ok(not menu().has("recoger") and cabecera().contains("El cable no llega"), "desde lejos dice cuánto falta: %s %s" % [menu(), cabecera()])
	await soltar()
	s.turn += 1
	main.refresh()
	ok(marcador().contains("último turno"), "en el segundo, el marcador dice que es el último: %s" % marcador())
	main._dejar_a_alguien()
	await cuadros(10)
	ok(hud.asking() and str(_textos(hud)).contains("Es el último turno para traer a Quiroga"), "y antes de pasarlo, pregunta")
	_terminar("el robot, por la interfaz")


# Partidas enteras, con el jugador automático.
func _enteras(caso: int) -> void:
	await cuadros(20)
	var casos := [["quiroga", 21, {}], ["maidana", 33, {}], ["greta", 7, {}], ["nico", 45, {"salas": ["tunel"]}]]
	main.tablero.speed = 3.0
	for i in casos.size():
		if caso >= 0 and i != caso:
			continue
		print("· ", casos[i][0])
		await empezar(casos[i][1], a_solas(casos[i][0], casos[i][2]))
		var s: Dictionary = main.s
		gente(casos[i][0]).merge({"maxhp": 400, "hp": 400}, true)          # para que dure, y pase de todo
		var mal := []
		var pasos := {}
		for n in 40:
			if s.result != null:
				break
			var turno: int = s.turn
			Reglas.turno(s)
			main.tablero.sync_views()
			main.tablero.rebuild()
			main.refresh()
			if s.result != null:
				main.finish()
				break
			main.set_mode("busy")
			main.cycle()
			await hasta_que(func():
				if Game.adrift(s) != null: pasos["flota"] = true
				return (s.turn > turno and main.mode == "idle") or main.mode == "over")
			var fuera := en_su_lugar()
			if fuera != "" and s.result == null:
				mal.append("turno %d: %s" % [s.turn, fuera])
		if s.result == null:
			print("  %s: sigue en pie en el turno %d" % [casos[i][0], s.turn])
		else:
			await hasta_que(func(): return main.mode == "over")
			ok(main.hud.end_open(), "%s, a solas: %s/%s en %d turnos %s" % [casos[i][0], s.result, s.reason, s.turn, pasos])
		ok(mal.is_empty(), "y en cada turno el tablero contó lo que pasó: %s" % [mal.slice(0, 4)])
		ok(not dichos.any(func(l): return l.contains("{") or l.contains("@")), "sin datos sin completar")
	_terminar("el robot, partidas enteras")
