extends "res://tests/cubierta.gd"
# Amparo, la médica de relevo (Cimbel), de punta a punta: si Noemí no llega viva a la sala de
# relevo, la cápsula que se trae con la de Clara es la suya, se hace cargo del botiquín y sigue en
# todos los capítulos; en el 7 su cuna ya está vacía. Si Noemí vive, o si se trae una sola cápsula,
# Amparo duerme abajo como siempre.
#
#   godot --headless --path godot --fixed-fps 60 --script res://tests/botiquin.gd

const Elenco = preload("res://src/core/elenco.gd")
const CAPITULOS := ["nave1", "nave2", "cosecha", "tunel", "nave3", "casco", "helada", "sacudida"]

var datos: Array = CAPITULOS.map(func(c): return Data.chapter("chapter_" + c))


# La campaña hasta terminar el capítulo n (desde 1): caen esos en el 1, y se traen tantas cápsulas.
func seguir(n: int, caen: Array = ["noemi"], capsulas: int = 2) -> Dictionary:
	var l = null
	for i in n:
		var s: Dictionary = Game.create_game(datos[i], 5, l)
		if i == 0:
			for id in caen: Game._kill(s, Game.unit_by_id(s, id), [], "combat")
		if i == 1: Game.decidir(s, datos[i], "capsulas", capsulas)
		for u in s.units: if u.team == "enemy": u.alive = false
		if i == 1: Game._despertar(s, [])
		if i == 3: for def in Game.to_wake(s): s.units.append(Game._make_unit(def, 0))
		s.result = "victory"
		l = Data.ints(JSON.parse_string(JSON.stringify(Game.legado(s))))
	return l


func esta(s: Dictionary, id: String) -> bool:
	return Game.unit_by_id(s, id) != null or s.get("arriba", []).any(func(u): return u.id == id)


func las_reglas() -> void:
	# --- en la sala de relevo ---
	var s: Dictionary = Game.create_game(datos[1], 1, seguir(1))
	var am: Dictionary = Game.unit_by_id(s, "capsula2")
	ok(Game.pods(s).map(func(c): return c.wakes.id) == ["clara", "amparo"], "sin Noemí se traen las de Clara y Amparo: %s" % [Game.pods(s).map(func(c): return c.wakes.id)])
	ok(s.sleepers.map(func(d): return d.id).has("dante") and s.sleepers.map(func(d): return d.id).has("robles") and not s.sleepers.any(func(d): return d.id == "amparo"), "Dante y Robles siguen en sus cunas: %s" % [s.sleepers])
	ok(s.tiles[3][11] == "Q" and s.tiles[3][5] == "Q", "con sus cunas ocupadas")
	Game.decidir(s, datos[1], "capsulas", 3)
	ok(Game.pods(s).map(func(c): return c.wakes.id) == ["clara", "amparo", "dante"] and s.tiles[3][11] != "Q", "con tres, también Dante")
	Game.decidir(s, datos[1], "capsulas", 1)
	ok(Game.pods(s).map(func(c): return c.wakes.id) == ["clara"] and not s.sleepers.any(func(d): return d.id == "amparo"), "con una sola, Clara: Amparo no duerme en esta sala")
	ok(Game.create_game(datos[1], 1).units.filter(func(u): return u.has("cosa")).map(func(u): return u.wakes.id) == ["clara", "dante"], "con Noemí viva, las de siempre")
	# --- el puesto ---
	s = Game.create_game(datos[1], 1, seguir(1))
	Frio.sin_enjambre(s)
	Game._despertar(s, [])
	am = Game.unit_by_id(s, "amparo")
	ok(am.cls == "socorrista" and am.weapon == "pistolaLaser" and Game.heal_of(am) == 5 and not Data.CLASSES.socorrista.has("bomba"), "despierta como médica de relevo: cura 5")
	var q: Dictionary = Game.unit_by_id(s, "quiroga")
	q.hp = 3
	q.x = am.x
	q.y = am.y + 1
	ok(Game.commands_at(s, am).heal.any(func(u): return u.id == "quiroga"), "cura a quien tenga al lado")
	Game.gain_xp(s, am, 100, [])
	ok(Game.skill_options(am) == ["oficioMedico"], "al subir de nivel, lo único que puede elegir es el oficio: %s" % [Game.skill_options(am)])
	Game.pick_skill(s, am, "oficioMedico")
	ok(Game.heal_of(am) == 10 and Game.heal_of(am) == int(Data.CLASSES.medica.heal), "y con el oficio cura lo mismo que Noemí")
	# --- los capítulos que siguen ---
	for i in range(2, 6):
		s = Game.create_game(datos[i], 1, seguir(i))
		am = Game.unit_by_id(s, "amparo")
		ok(am != null and am.cls == "socorrista" and Game.walkable(s, am.x, am.y) and is_same(Game.unit_at(s, am.x, am.y), am), "en el %d está, en una casilla libre" % (i + 1))
		ok(not s.flags.get("adrenalina", false), "y con quien cure a bordo no se reparte la adrenalina")
		ok(esta(s, "dante") == (i > 3), "Dante despierta en el 4: %s" % esta(s, "dante"))
		ok(not esta(Game.create_game(datos[i], 1), "amparo") and not esta(Game.create_game(datos[i], 1, seguir(i, [])), "amparo"), "si Noemí vive, Amparo no aparece")
		s = Game.create_game(datos[i], 1, seguir(i, ["noemi"], 1))
		ok(not esta(s, "amparo") and s.flags.get("adrenalina", false), "con una sola cápsula, tampoco, y sí hay adrenalina")
	# --- en el 7 ---
	s = Game.create_game(datos[6], 1, seguir(6))
	ok(esta(s, "amparo") and s.cunas.filter(func(c): return c.get("hace_falta", false)).map(func(c): return c.id) == ["duarte", "lucio"] and s.tiles[2][26] == "ñ", "en el 7 su cápsula no está (la subió el riel), y faltan dos")
	Game.set_down(s, ["amparo", "nico", "greta", "maidana"])
	ok(not s.flags.adrenalina and Game.unit_by_id(s, "amparo") != null, "si baja ella, no hace falta la adrenalina")
	Game.set_down(s, ["robles", "nico", "greta", "maidana"])
	ok(s.flags.adrenalina, "si se queda arriba, una dosis cada uno")
	s = Game.create_game(datos[6], 1, seguir(6, []))
	ok(s.cunas.any(func(c): return c.id == "amparo") and not esta(s, "amparo"), "con Noemí viva duerme en su cuna, como siempre")
	s = Game.create_game(datos[6], 1, seguir(6, ["noemi"], 1))
	ok(s.cunas.any(func(c): return c.id == "amparo") and str(s.cunas.filter(func(c): return c.id == "amparo")[0].def.cls) == "tecnica", "y si no se la trajo en el 2, también: con sus cargas")
	# sin Noemí ni Maidana, con las tres cápsulas en el 2 y Robles despierto en el 4: llegan los ocho, y abajo solo faltan dos
	s = Game.create_game(datos[6], 1, seguir(6, ["noemi", "maidana"], 3))
	ok(["quiroga", "ibarra", "greta", "nico", "clara", "dante", "robles", "amparo"].all(func(id): return esta(s, id)) and s.cunas.map(func(c): return c.id) == ["duarte", "lucio"], "con tres cápsulas y Robles despierto, abajo quedan dos cunas: %s" % [s.cunas.map(func(c): return c.id)])
	# muerta despierta, no vuelve a dormir
	var l := seguir(6)
	l.caidos.append({"id": "amparo", "name": "Amparo", "relevo": true})
	l.tripulacion.erase("amparo")
	s = Game.create_game(datos[6], 1, l)
	ok(not s.cunas.any(func(c): return c.id == "amparo") and s.tiles[2][26] == "ñ", "si murió, su cápsula tampoco está")


func los_elencos() -> void:
	# guardado al terminar el 1, sin Noemí: más adelante está Amparo, y Dante recién desde el 5
	var l := seguir(1)
	for n in range(2, 7):
		var s: Dictionary = Game.create_game(datos[n], 1, Elenco.para(l, n, datos))
		ok(esta(s, "amparo") and esta(s, "clara") and esta(s, "dante") == (n > 3), "del 1 al %d: Amparo está; Dante, %s" % [n + 1, "también" if n > 3 else "todavía no"])
	# guardado al terminar el 6, jugado antes
	l = seguir(6)
	l.tripulacion.amparo.lvl = 9
	for n in range(2, 6):
		var s: Dictionary = Game.create_game(datos[n], 1, Elenco.para(l, n, datos))
		var am = Game.unit_by_id(s, "amparo")
		ok(am != null and am.cls == "socorrista" and int(am.lvl) == 9, "del 6 al %d, con lo que aprendió" % (n + 1))
	var dos: Dictionary = Game.create_game(datos[1], 1, Elenco.para(l, 1, datos))
	ok(Game.unit_by_id(dos, "amparo") == null and Game.pods(dos).any(func(c): return c.wakes.id == "amparo"), "en el 2 vuelve a dormir en su cápsula")
	Frio.sin_enjambre(dos)
	Game._despertar(dos, [])
	ok(int(Game.unit_by_id(dos, "amparo").lvl) == 9 and Game.unit_by_id(dos, "amparo").cls == "socorrista", "y al despertar recuerda lo aprendido")
	var muerta: Dictionary = l.duplicate(true)
	muerta.tripulacion.erase("amparo")
	muerta.caidos.append({"id": "amparo", "name": "Amparo", "relevo": true})
	ok(not esta(Game.create_game(datos[4], 1, Elenco.para(muerta, 4, datos)), "amparo") and Elenco.para(muerta, 4, datos).caidos.any(func(c): return c.id == "amparo"), "si murió como médica, tampoco está antes")
	# despertada en el 7 como técnica: en los de antes duerme
	var t: Dictionary = Game.create_game(datos[6], 1, seguir(6, []))
	Frio.sin_enjambre(t)
	Frio.despertar(t, "amparo", "maidana")
	t.result = "victory"
	var lt: Dictionary = Game.legado(t)
	ok(lt.tripulacion.amparo.cls == "tecnica" and not esta(Game.create_game(datos[4], 1, Elenco.para(lt, 4, datos)), "amparo"), "quien despertó en el 7 no está en el 5")


# Cuenta esos sucesos en el tablero, pasando lo que se diga.
func contar(ev: Array) -> void:
	var listo := [false]
	var va := func() -> void:
		await main.play(ev)
		listo[0] = true
	va.call()
	await hasta_que(func(): return listo[0])


func _correr() -> void:
	await cuadros(20)
	las_reglas()
	los_elencos()
	var hud = main.hud
	var tab = main.tablero

	# --- el 2 por la interfaz: solo cayó Noemí ---
	main.elegir_campania("cimbel", false)
	main.dejar_legado(1, seguir(1))
	main.elegir_capitulo(1)
	dichos.clear()
	preguntas.clear()
	main.new_game(13)
	await hasta("idle")
	var s: Dictionary = main.s
	ok(dijo("Abren el cuaderno de Noemí.") and dijo("«Amparo. Técnica de carga. Curso de primeros auxilios. Duerme en la cubierta de carga».") and dijo("En el cuaderno de Noemí hay una persona más que en la lista de a bordo, capitán."), "a Amparo la descubre el cuaderno de Noemí")
	ok(dijo("Quiroga: No figura porque la saqué yo.") and dijo("¿Hay alguien más fuera de la lista?") and dichos.has("Quiroga: No."), "y el capitán dice que no hay nadie más")
	ok(dijo("Cápsulas uno y dos: la operadora de radio y la técnica de carga.") and dijo("quien cubre y, hoy, quien cura"), "y se dice a quiénes se despierta: %s" % [dichos.filter(func(x): return x.contains("ápsula"))])
	ok(dijo("Nico: ¿Mi hermano se queda dormido?") and sin_completar().is_empty(), "Dante espera: %s" % [sin_completar()])
	ok(tab.views.has("capsula2") and en_su_lugar() == "", "su cápsula está en la tarima, con ella adentro: %s" % en_su_lugar())
	Frio.sin_enjambre(s)
	for b in s.breaches: b.open = false
	s.turn = 8
	dichos.clear()
	main.end_turn()
	await hasta("over")
	ok(s.result == "victory" and dijo("Amparo: ¿Ya está? ¿Llegamos?") and dijo("Este es el botiquín de Noemí, la médica.") and dijo("La refrigeración de la carga") and dijo("El segundo día falté."), "despierta y toma el botiquín: %s" % [dichos])
	ok(not dijo("Y ya no hay médica a bordo.") and sin_completar().is_empty(), "nadie dice que no hay quien cure")
	ok(hud._fin_txt.text.contains("Amparo") and hud._fin_eleccion.text.contains("Dante"), "el final la nombra: %s · %s" % [hud._fin_txt.text, hud._fin_eleccion.text])
	ok(tab.views.has("amparo") and Game.unit_by_id(s, "amparo") != null, "y tiene su pieza")
	var l2 = main.legado_de(2)
	ok(l2 != null and l2.tripulacion.has("amparo") and l2.tripulacion.amparo.cls == "socorrista", "queda en la tripulación")

	# --- el 5: los dos que tomaron un puesto conversan ---
	main.dejar_legado(4, seguir(4, ["noemi", "greta"]))
	main.elegir_capitulo(4)
	dichos.clear()
	main.new_game(4)
	await hasta("idle")
	s = main.s
	ok(Game.unit_by_id(s, "amparo") != null and en_su_lugar() == "", "en el 5 está a la mesa: %s" % en_su_lugar())
	ok(Game.commands_at(s, Game.unit_by_id(s, "amparo")).charla.any(func(c): return str(c.id) == "amparo_nico"), "y puede conversar con Nico")

	# --- el 7: baja, y su cuna está vacía ---
	grupo = ["amparo", "nico", "greta"]                     # con Amparo despierta bajan tres
	await empezar(3, seguir(6))
	s = main.s
	ok(vistos.gente.has("amparo") and Frio.nombres(s).has("amparo"), "se la puede elegir: %s" % [vistos.gente])
	ok(dijo("de donde subimos a Amparo.") and dijo("El tablero marca otras dos cunas con corriente.") and dijo("Amparo: Yo no sabía que hubiera nadie más.") and not dijo("tres cunas"), "la charla cuenta dos cunas")
	ok(dijo("Se lo preguntamos el primer día, capitán.") and dijo("Quiroga: Les dije que no.") and Game.lied_to(s), "y se descubre que el capitán mintió")
	ok(marcador().contains("0/2") and sin_completar().is_empty() and en_su_lugar() == "", "y el marcador también: %s · %s" % [marcador(), en_su_lugar()])
	Frio.sin_enjambre(s)
	tab.sync_views()
	# el fondo de la galería: lo que se encuentra es su cuna, abierta
	dichos.clear()
	s.pisadas.append("galeria")
	llevar("amparo", 21, 3)
	await menu_de("amparo")
	await soltar()
	llevar("amparo", 23, 3)
	await contar(Game.look_around(s))
	ok(dijo("Amparo: Aquí estaba la mía.") and not dijo("Es otra cuna."), "al llegar a su cuna, la reconoce: %s" % [dichos])
	# ella despierta a Duarte y le cuenta lo suyo
	dichos.clear()
	var c: Dictionary = s.cunas.filter(func(x): return x.id == "duarte")[0]
	llevar("amparo", int(c.x), int(c.y) + 1)
	await contar(Game.act_wake(s, gente("amparo"), c))
	s.turn += 1
	gente("amparo").acted = false
	await contar(Game.act_wake(s, gente("amparo"), c))
	ok(dijo("Amparo: No. No llegamos. Hola.") and dijo("Amparo: Nos abordaron") and not dijo("Yo recién me despierto"), "y le cuenta lo que vivió, no lo que le contaron: %s" % [dichos])
	ok(sin_completar().is_empty(), "sin datos sin completar: %s" % [sin_completar()])
	_terminar("el botiquín")
