extends "res://tests/mando.gd"
# La sacudida (Cimbel, capítulo 8) jugada solo con el mando: la mesa, abrir una compuerta, elegir el rumbo,
# agarrarse de una pared, girar la vista, la descarga, caminar por la pared, la ficha y la nave entera.
#
#   godot --headless --path godot --fixed-fps 60 --script res://tests/mando_sacudida.gd

const Cruz = preload("res://src/core/cruz.gd")
const Sacudida = preload("res://tests/sacudida.gd")

const PASOS := {ARRIBA: [0, 1], ABAJO: [0, -1], IZQ: [-1, 0], DER: [1, 0]}


# Con la cruceta, por el piso, las paredes y el techo: el camino más corto, un paso por toque.
func ir_a(x: int, y: int) -> void:
	var nave = main.tablero.sacudida
	for i in 80:
		var c = main.tablero.hl.cursor
		if c != null and c[0] == x and c[1] == y: return
		if c == null:
			await apretar(DER)
			continue
		var meta := Vector2i(x, y)
		var de := {Vector2i(c[0], c[1]): null}
		var cola := [Vector2i(c[0], c[1])]
		var primero = null
		while not cola.is_empty() and primero == null:
			var v: Vector2i = cola.pop_front()
			for b in PASOS:
				var d: Array = PASOS[b]
				var n: Vector2i = nave.paso(v.x, v.y, d[0], d[1])
				if de.has(n): continue
				de[n] = b if de[v] == null else de[v]
				if n == meta: primero = de[n]
				cola.append(n)
		if primero == null: return
		await apretar(primero)


func tomar(id: String) -> bool:
	for i in 14:
		if main.sel != null and str(main.sel.id) == id: return true
		if main.sel == null and main._senalada != null and str(main._senalada.id) == id: return true      # no camina: se lo señala
		await gatillo(JOY_AXIS_TRIGGER_RIGHT)
	return false


# Lleva a esa pieza ahí y deja abierto su menú.
func llevar_a(id: String, x: int, y: int) -> bool:
	if not await tomar(id): return false
	await ir_a(x, y)
	await apretar(EQUIS)
	return await hasta_que(func(): return main.hud.menu_open(), 1200)


func cerca_de(id: String, sirve: Callable) -> Variant:
	var s: Dictionary = main.s
	var mejor = null
	for n in Game.reachable(s, Game.unit_by_id(s, id), Game.occupancy(s)).values():
		if Game.can_stop(Game.occupancy(s), Game.unit_by_id(s, id), n.x, n.y) and sirve.call(n) and (mejor == null or n.cost < mejor.cost): mejor = n
	return mejor


func _correr() -> void:
	await cuadros(20)
	main.dejar_legado(7, Sacudida.legado_con())
	var hud = main.hud
	# --- el título ---
	await apretar(DER)
	for i in 8: await apretar(ARRIBA)
	for i in 3: await apretar(DER)
	await apretar(EQUIS)
	await apretar(ABAJO)
	for i in 10: await apretar(DER)
	for i in 6:
		await apretar(EQUIS)
		if main.cap == 7: break
		await apretar(IZQ)
	ok(main.chapter.id == "sacudida" and main.cap == 7, "con la cruceta se llega al capítulo 8: %s" % main.chapter.id)
	await ir_al_boton("Empezar")
	await apretar(EQUIS)
	ok(await hasta_que(func(): return hud.talking()), "✕ empieza, y hablan")
	for i in 20000:
		if hud.choosing(): break
		if i % 6 == 0: await apretar(EQUIS)
		await process_frame
	ok(hud.choosing(), "cuánta comida se reparte")
	ok(await hasta("idle", 40000), "✕ contesta y pasa lo que dicen")
	var s: Dictionary = main.s
	ok(s.kind == "sacudida" and not main.tablero.sacudida.entera(), "empieza, con la cámara cerca de las piezas")

	# --- la manivela ---
	var n = cerca_de("nico", func(p): return Game.cranks_near(s, p.x, p.y).any(func(m): return m.r == 3))
	ok(n != null, "Nico llega a la manivela del comedor")
	ok(await llevar_a("nico", n.x, n.y), "R2 lo toma, la cruceta lo lleva, ✕ abre el menú")
	ok(await del_menu("compuerta"), "Abrir la compuerta")
	await hasta("idle")
	ok(Game.hatch_open(s, 3), "queda abierta")

	# --- el control de la gravedad ---
	ok(await tomar(str(s.piloto)), "R2 también pasa por quien está en el control")
	await apretar(EQUIS)
	ok(await hasta_que(func(): return hud.menu_open(), 900), "✕ abre su menú")
	ok(await del_menu("rumbo_izq"), "que todo caiga a la izquierda")
	await hasta_que(func(): return not hud.menu_open(), 900)
	await cuadros(20)
	ok(int(s.lado) == 1, "y queda elegido")
	for i in 4:
		if main.mode == "idle": break
		await apretar(CIRCULO)

	# --- una agarradera en la pared: se llega con la cruceta, dando la vuelta ---
	var va = null
	var quien := ""
	for id in ["dante", "maidana", "robles", "greta", "lucio"]:
		va = cerca_de(id, func(p): return Game.grip_at(s, p.x, p.y) != null and Cruz.cara_en(p.y) in [1, 2])      # (la otra pared va a ser el piso)
		quien = id
		if va != null: break
	if va == null:
		va = cerca_de("dante", func(p): return Game.grip_at(s, p.x, p.y) != null)
		quien = "dante"
	ok(va != null and await llevar_a(quien, va.x, va.y), "%s llega a una agarradera%s" % [quien, " de la pared" if va != null and Cruz.en_pared(va.y) else ""])
	ok(await del_menu("wait"), "y espera ahí")
	await hasta("idle")
	ok(Game.holds(s, Game.unit_by_id(s, quien)), "agarrado")

	# --- la cámara ---
	var nave = main.tablero.sacudida
	var antes: int = nave.vista
	await apretar(JOY_BUTTON_RIGHT_SHOULDER)
	await cuadros(60)
	var luego: int = nave.vista
	await apretar(JOY_BUTTON_LEFT_SHOULDER)
	await cuadros(60)
	ok(posmod(luego - antes, 4) in [1, 3] and nave.vista == antes and not nave.rolando, "R1 pone una pared como piso, y L1 vuelve: %s" % [[antes, luego, nave.vista]])
	await ir_a(int(Game.unit_by_id(s, "clara").x), int(Game.unit_by_id(s, "clara").y))
	await apretar(TRIANGULO)
	await cuadros(30)
	ok(hud.detail_open(), "△ abre la ficha")
	await apretar(CIRCULO)
	await cuadros(40)
	ok(not hud.detail_open() and main.mode == "idle", "○ la cierra")

	# --- dos turnos, y la descarga ---
	Sacudida.calma(s)
	main.tablero.sync_views()
	for vuelta in 2:
		var t: int = s.turn
		for i in 20000:
			if int(s.turn) > t and main.mode == "idle" and not hud.talking(): break
			if i % 12 == 0:
				if hud.talking() or hud.choosing() or hud.asking() or hud.leveling(): await apretar(EQUIS)
				elif main.mode == "idle" and int(s.turn) == t: await apretar(JOY_BUTTON_START if not hud.menu_open() else EQUIS)
				elif hud.menu_open(): await del_menu("end") if hud._menu_items.any(func(m): return m.id == "end") else await apretar(EQUIS)
			await process_frame
	ok(int(s.giros) == 1 and int(s.turn) == 3 and main.mode == "idle", "se termina el turno desde el menú, y la gravedad se descarga: %s" % [[s.giros, s.turn, main.mode]])
	var en_pared = s.units.filter(func(u): return u.team == "player" and Game.on_wall(u) and str(u.id) != str(s.piloto))
	ok(not en_pared.is_empty(), "alguno quedó en una pared")
	if not en_pared.is_empty():
		var u: Dictionary = en_pared[0]
		var cara: int = Cruz.cara_en(u.y)
		ok(await tomar(str(u.id)) and main.mode == "move", "R2 lo toma")
		await cuadros(60)
		ok(nave.vista == cara, "y su pared pasa a ser el piso")
		var x := Game.key(u.x, u.y)
		var otra: Array = main.stops.keys().filter(func(k): return k != x and Cruz.cara_en(Game.key_y(k)) == cara)
		ok(not otra.is_empty(), "desde ahí camina")
	limpiar()
	print("\nmando, capítulo 8 · comprobaciones: %d · fallas: %d" % [cuenta, fallas])
	quit(1 if fallas > 0 else 0)
