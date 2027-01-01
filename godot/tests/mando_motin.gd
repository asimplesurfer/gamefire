extends "res://tests/mando.gd"
# Mantener encendido (Cimbel, capítulo 9) jugado solo con el mando: la mesa y las dos preguntas, pelear
# contra la propia tripulación, y recorrer la bóveda hasta la baliza.
#
#   godot --headless --path godot --fixed-fps 60 --script res://tests/mando_motin.gd

const Motin = preload("res://tests/motin.gd")


func llevar(id: String, x: int, y: int) -> void:
	var u: Dictionary = Game.unit_by_id(main.s, id)
	u.x = x
	u.y = y
	main.tablero.sync_views()
	main.refresh()


# Toma a esa pieza con R2, tantas veces como haga falta.
func tomar(id: String) -> bool:
	for i in 14:
		if main.sel != null and str(main.sel.id) == id:
			return true
		await gatillo(JOY_AXIS_TRIGGER_RIGHT)
	return false


# Ya con alguien tomado: lo lleva a donde se alcanza esa cosa, y la mira de cerca desde el menú.
func mirar(m: Dictionary) -> bool:
	var s: Dictionary = main.s
	var antes: int = s.mirados.size()
	for vuelta in 14:
		if main.sel == null:
			await gatillo(JOY_AXIS_TRIGGER_RIGHT)
		var hay = main.best_spot(func(p): return Game.things_near(s, p.x, p.y).any(func(c): return c.id == m.id))
		var meta: Array = m.get("tiles", m.get("en", []))[0]
		var k := -1
		if hay != null:
			k = Game.key(hay.x, hay.y)
		else:
			for q in main.stops:
				if k < 0 or absi(Game.key_x(q) - int(meta[0])) + absi(Game.key_y(q) - int(meta[1])) < absi(Game.key_x(k) - int(meta[0])) + absi(Game.key_y(k) - int(meta[1])): k = q
		await ir_a(Game.key_x(k), Game.key_y(k))
		await apretar(EQUIS)
		await hasta_que(func(): return main.hud.menu_open() or main.mode in ["idle", "move"], 900)
		if main.hud.menu_open():
			if hay != null:
				if not await del_menu("mirar_" + str(m.id)): return false
				for i in 9000:
					if main.mode == "over" or (main.mode in ["idle", "move"] and not main.hud.talking() and not main.hud.modal_open()): break
					if i % 6 == 0 and (main.hud.talking() or main.hud.choosing()): await apretar(EQUIS)
					await process_frame
				return main.mode == "over" or s.mirados.size() > antes
			await del_menu("wait")
		await cuadros(40)
	return false


func _correr() -> void:
	await cuadros(20)
	var hud = main.hud
	# --- el título, hasta el último capítulo ---
	await apretar(DER)
	for i in 8: await apretar(ARRIBA)
	for i in 3: await apretar(DER)
	await apretar(EQUIS)
	await apretar(ABAJO)
	for i in 10: await apretar(DER)
	await apretar(EQUIS)
	ok(main.chapter.id == "motin" and main.cap == 8, "con la cruceta se llega al capítulo 9")
	await ir_al_boton("Empezar")
	await apretar(EQUIS)

	# --- la mesa: ✕ pasa lo que dicen, y contesta ---
	ok(await hasta_que(func(): return hud.talking()), "✕ empieza, y hablan")
	for i in 20000:
		if hud.choosing(): break
		if i % 6 == 0: await apretar(EQUIS)
		await process_frame
	ok(hud.choosing() and main.s.parte != "motin", "se llega a la pregunta")
	ok(await hasta("idle", 40000), "✕ contesta, elige a quién seguir, y empieza la pelea")
	var s: Dictionary = main.s
	ok(s.parte == "motin" and s.modo in ["timon", "boveda"], "se partió la mesa: %s, %s" % [s.modo, s.mio])

	# --- la pelea ---
	Motin.sin_enjambre(s)
	var mio: String = Game.side_ids(s, s.mio).filter(func(id): return id == "maidana" or id == "robles")[0]
	var jefe: String = s.contra if s.mio == "mision" else s.manda
	ok(Game.unit_by_id(s, jefe).team == "rival", "enfrente, %s" % jefe)
	await ir_a(int(Game.unit_by_id(s, jefe).x), int(Game.unit_by_id(s, jefe).y))
	await apretar(TRIANGULO)
	await cuadros(30)
	ok(hud.detail_open() and main.tablero.a_solas == jefe, "△ abre la ficha de quien quedó del otro lado")
	await apretar(CIRCULO)
	await cuadros(30)
	llevar(mio, 24, 11)
	llevar(jefe, 25, 11)
	Game.unit_by_id(s, jefe).hp = 1
	Game.unit_by_id(s, jefe).spd = 0
	Game.unit_by_id(s, mio).skl = 60
	ok(await tomar(mio), "R2 toma a %s" % mio)
	await apretar(EQUIS)
	ok(await hasta_que(func(): return hud.menu_open(), 900), "✕ en su casilla abre el menú")
	ok(await del_menu("attack"), "Atacar")
	await cuadros(20)
	await apretar(EQUIS)
	for i in 30000:
		if s.parte == "boveda" and main.mode == "idle" and not hud.talking() and not hud.modal_open(): break
		if i % 6 == 0 and (hud.talking() or hud.choosing() or main.mode == "target"): await apretar(EQUIS)
		await process_frame
	ok(s.gana == ("mision" if jefe == s.contra else "planeta") and s.parte == "boveda" and main.mode == "idle", "✕ ataca, %s queda en el suelo, se decide qué se hace, y se entra en la bóveda: %s" % [jefe, [s.gana, s.parte, main.mode]])

	# --- la bóveda ---
	await gatillo(JOY_AXIS_TRIGGER_RIGHT)
	ok(main.sel != null and main.mode == "move", "R2 toma a alguien")
	await apretar(JOY_BUTTON_RIGHT_SHOULDER)
	await cuadros(40)
	await apretar(JOY_BUTTON_LEFT_SHOULDER)
	await cuadros(40)
	for m in s.adentro.mira:
		ok(await mirar(m), "se llega con la cruceta hasta «%s», y se mira con ✕" % m.id)
	ok(main.mode == "over" and hud.end_open(), "con la baliza termina el capítulo")
	await cuadros(60)
	ok(hud._foco != null and hud._fin.is_ancestor_of(hud._foco), "el marco está en uno de sus botones: %s" % (hud._foco.text if hud._foco != null else ""))
	for i in 10:
		if hud.title_open(): break
		await apretar(EQUIS)
		await cuadros(20)
	ok(hud.title_open() or main.mode != "over", "y de la pantalla final se sale con ✕: %s" % main.mode)
	limpiar()
	print("\nmando, capítulo 9 · comprobaciones: %d · fallas: %d" % [cuenta, fallas])
	quit(1 if fallas else 0)
