extends "res://tests/exterior.gd"
# La sacudida (Cimbel, capítulo 8) jugada por la interfaz: la mesa, el plano, el timón, las manivelas,
# empujar al pozo, el giro, el racimo que se suelta, lo que contesta el capitán, guardar y el final.
# Las reglas solas se prueban en sacudida.gd.
#
#   godot --headless --path godot --fixed-fps 60 --script res://tests/vuelcos.gd
#
# Con -- entera[/caso], partidas enteras: las decisiones las toma el jugador automático de
# sacudida_bot.gd, y todo lo que pasa se cuenta en el tablero (caso: 0 a 5; sin él, todos).

const Sacudida = preload("res://tests/sacudida.gd")
const Bot = preload("res://tests/sacudida_bot.gd")
const Cruz = preload("res://src/core/cruz.gd")
const POR_QUE := "¿Qué contesta el capitán?"

var contesta := true                    # qué se responde a lo que pide confirmar
var pedidos: Array = []                 # lo que pidió confirmar


func limpiar() -> void:
	super()
	for a in ["user://cimbel.sacudida.v1.json", "user://cimbel.motin.v1.json"]:
		if FileAccess.file_exists(a):
			DirAccess.remove_absolute(a)


func _atender(i: int) -> void:
	if i % 4 == 0 and main.hud.asking():
		pedidos.append(main.hud._preg_txt.text)
		main.hud.responder(contesta)
		return
	super(i)


func empezar(semilla: int, l = null) -> void:
	main.hud.hide_end()
	main.elegir_campania("cimbel", false)
	main.dejar_legado(7, l)
	main.elegir_capitulo(7)
	dichos.clear()
	preguntas.clear()
	pedidos.clear()
	main.new_game(semilla)
	await hasta("idle")


func sin_completar() -> Array:
	return dichos.filter(func(l): return l.contains("{") or l.contains("@"))


func nuestros() -> Array:
	return main.s.units.filter(func(u): return u.team == "player" and Game.on_map(u))


# Nadie más que la tripulación, y no entra ninguno.
func calma() -> void:
	for u in main.s.units:
		if u.team == "enemy":
			u.hp = 0
			u.alive = false
	main.s.spawn.max = 0
	main.tablero.sync_views()
	main.refresh()


# A un lugar de la cruz como está ahora: posición, cara, carril y fondo.
func a_la(id: String, q: int, p: int, a: int, k: int) -> void:
	var c := Cruz.casilla(q, p, a, k)
	llevar(id, c.x, c.y)


func al_lado_de(m: Dictionary) -> Vector2i:
	var t: Array = Game.tile_of(main.s, m)
	for d in [[1, 0], [-1, 0], [0, 1], [0, -1]]:
		if Game.walkable(main.s, t[0] + d[0], t[1] + d[1]) and Game.unit_at(main.s, t[0] + d[0], t[1] + d[1]) == null: return Vector2i(t[0] + d[0], t[1] + d[1])
	return Vector2i(t[0], t[1])


# A todos los que no estén firmes, a una agarradera libre o contra la pared que va a ser el piso.
func a_salvo(menos: Array = []) -> void:
	var s: Dictionary = main.s
	for u in nuestros():
		if u.id in menos or Game.holds(s, u): continue
		for h in s.agarres:
			if h.has("rota"): continue
			var t: Array = Game.tile_of(s, h)
			if Game.unit_at(s, t[0], t[1]) == null:
				u.x = t[0]
				u.y = t[1]
				break
	main.tablero.sync_views()
	main.refresh()


func hacer(id: String, que: String) -> bool:
	gente(id).acted = false
	await menu_de(id)
	if not menu().has(que): return false
	main.pick_menu(que)
	return true


func otro_turno() -> void:
	var turno: int = main.s.turn
	main._pedido("end")
	await hasta_que(func(): return (main.s.turn > turno and main.mode == "idle" and not main.hud.talking()) or main.mode == "over")


func _correr() -> void:
	await cuadros(20)
	var hud = main.hud
	var nave = main.tablero.sacudida

	# --- el título y la mesa ---
	main.elegir_campania("cimbel", false)
	main.elegir_capitulo(7)
	await cuadros(10)
	ok(main.chapter.id == "sacudida" and main.cap == 7, "el capítulo 8 se elige en el título")
	ok(hud._btn_cap.filter(func(x): return x.visible).size() == 9, "son nueve capítulos")
	await empezar(3, Sacudida.legado_con())
	var s: Dictionary = main.s
	ok(dijo("Lo que llevamos en la bodega…") and dijo("La mesa se va de costado") and dijo("en cuatro racimos"), "la mesa, y el vuelco: %s" % [dichos.slice(-3)])
	ok(dijo("Ibarra: Voy al timón.") and dijo("Cada punta de la nave tiene una compuerta"), "y cómo se sale de esta")
	ok(preguntas.has(RACION), "se reparte la comida: %s" % [preguntas])
	ok(sin_completar().is_empty(), "sin datos sin completar: %s" % [sin_completar()])
	ok(nave.visible and nuestros().size() == 12 and en_su_lugar() == "", "están los doce, cada pieza en su lugar: %s" % en_su_lugar())
	ok(marcador().contains("Soltar los racimos 0/4") and marcador().contains("La nave gira en 2 turnos"), "el marcador: %s" % marcador())
	ok(hud._plano.visible and hud._plano.plano.salas.size() == 5 and hud._plano.plano.salas.filter(func(c): return c.racimo != null).size() == 4, "y el plano, con las cinco salas y los cuatro racimos")

	# --- tocar una sala en el plano lleva la cámara ahí; otra vez, se aleja ---
	hud.toco_la_sala.emit(2)
	await cuadros(60)
	ok(not nave.entera() and nave._nivel == Cruz.nivel(Cruz.ahora(2, int(s.giro))), "tocar el dormitorio en el plano lo muestra de cerca")
	var al_costado: Dictionary = nuestros().filter(func(u): return Cruz.lugar(u.x, u.y)[0] in [1, 3])[0]
	ok(nave._nivel == 8 and nave.tapada(nave.cabeza(main.tablero.views[al_costado.id])) and is_inf(nave.toca(main.tablero.views[al_costado.id], Vector2.ZERO)), "a quien queda debajo del casco de la sala de al lado no se le ve ni la barra de vida")
	ok(not nave.tapada(nave.cabeza(main.tablero.views["quiroga"])) and not nave.tapada(nave.cabeza(main.tablero.views["dante"])), "a quien está en esa sala, o justo debajo del pozo, sí")
	hud.toco_la_sala.emit(2)
	await cuadros(60)
	ok(nave.entera(), "y tocarlo otra vez vuelve a la nave entera")
	ok(nuestros().all(func(u): return not nave.tapada(nave.cabeza(main.tablero.views[u.id]))), "de lejos se los ve a los doce, cada uno en su sala")
	var duarte: Dictionary = Game.unit_by_id(s, "duarte")
	var estaba := [duarte.x, duarte.y]
	a_la("duarte", 0, 0, 4, 11)
	await cuadros(4)
	ok(nave.tapada(nave.cabeza(main.tablero.views["duarte"])), "a quien está en el fondo de la sala de abajo lo tapa el piso del medio: no se le asoma el icono por el borde")
	llevar("duarte", estaba[0], estaba[1])
	await cuadros(4)

	# --- el timón ---
	calma()
	ok(str(s.piloto) == "ibarra", "Ibarra empieza en el timón")
	await menu_de("ibarra")
	ok(menu().slice(0, 3) == ["rumbo_izq", "rumbo_der", "soltar_timon"] and not menu().has("attack"), "su menú es el del timón: %s" % [menu()])
	main.pick_menu("rumbo_izq")
	await hasta("idle")
	ok(int(s.lado) == 1 and hud._plano.plano.lado == 1, "elige el otro lado, y el plano lo muestra")
	await menu_de("ibarra")
	ok(menu().has("rumbo_der"), "y se puede cambiar de idea: %s" % [menu()])
	main.pick_menu("rumbo_der")
	await hasta("idle")
	ok(int(s.lado) == -1, "vuelve a la derecha")

	# --- la manivela ---
	var taller: Dictionary = s.manivelas.filter(func(m): return int(m.r) == 1 and not Cruz.en_pared(Game.tile_of(s, m)[1]))[0]
	var p := al_lado_de(taller)
	llevar("nico", p.x, p.y)
	dichos.clear()
	ok(await hacer("nico", "compuerta"), "al lado de la manivela se puede abrir la compuerta: %s" % [menu()])
	await hasta("idle")
	ok(Game.hatch_open(s, 1) and nave._abiertas.has(1) and dijo("La compuerta está abierta."), "se abre, y lo explican: %s" % [dichos])
	ok(hud._plano.plano.salas.any(func(c): return c.r == 1 and c.abierta), "y en el plano")

	# --- el turno del giro: qué le pasa a cada uno ---
	await otro_turno()
	s = main.s
	ok(Game.roll_in(s) == 1 and marcador().contains("gira al final de este turno"), "llega el turno del giro: %s" % marcador())
	calma()
	a_salvo(["nico", "dante", "duarte"])
	a_la("dante", 4, 0, 0, Cruz.pasillo(s.giro)[1])        # en el pasillo: se va por la compuerta abierta
	a_la("duarte", 3, 0, 3, 0)
	await cuadros(4)
	var c: Dictionary = nave.caidas()
	ok(c.dante.dicho == "sale" and c.dante.tono == "mal" and c.duarte.dicho.begins_with("−") and c.nico.tono == "bien" and c.nico.dicho == "", "se ve quién sale, quién se lastima y quién no: %s" % [c])
	pedidos.clear()
	contesta = false
	main._pedido("end")
	await cuadros(30)
	for i in 8:
		_atender(i)
		await cuadros(2)
	ok(pedidos.size() == 1 and pedidos[0].contains("Dante"), "antes de perder a alguien, se pregunta: %s" % [pedidos])
	ok(s.phase == "player" and main.mode == "idle", "y decir que no deja seguir jugando")
	contesta = true

	# --- Ibarra la aguanta un turno más ---
	gente("ibarra").acted = false
	await menu_de("ibarra")
	ok(menu().has("aguantar"), "el turno del giro, Ibarra la puede aguantar: %s" % [menu()])
	main.pick_menu("aguantar")
	await hasta("idle")
	ok(Game.roll_in(s) == 2 and int(s.timon.quedan) == 1 and marcador().contains("La nave gira en 2 turnos"), "un turno más: %s" % marcador())
	s.proximo -= 1
	main.refresh()

	# --- gira, con cuatro del enjambre en el pasillo ---
	a_la("dante", 4, 0, 0, 0)
	var ev := []
	for i in 4: Game._nace_en(s, "cortador", _xy(Cruz.casilla(4, 0, 1 + i, Cruz.pasillo(s.giro)[0])), ev, {})
	main.tablero.sync_views()
	main.refresh()
	dichos.clear()
	preguntas.clear()
	pedidos.clear()
	respuestas = {POR_QUE: 2}
	await otro_turno()
	ok(pedidos.is_empty() and int(s.giros) == 1 and nave._g == int(s.giro) and nave.entera() == nave.entera(), "la nave gira: %s" % [pedidos])
	ok(en_su_lugar() == "", "y cada pieza queda donde cayó: %s" % en_su_lugar())
	ok(dijo("Hasta hace un momento eso era una pared."), "la primera vez, lo comentan")
	ok(Game.cluster(s, 1).lleva >= int(Game.cluster(s, 1).pide) and not Game.cluster(s, 1).vivo and marcador().contains("1/4"), "los cuatro cortadores sueltan el racimo del taller: %s" % marcador())
	ok(dijo("El racimo se desprende entero") and dijo("no tiene ni uno solo encima") and preguntas.has(POR_QUE), "y vuelve la pregunta: %s" % [preguntas])
	ok(dijo("Quiroga: No puedo abrirla.") and s.decisiones.bodega == "admite" and sin_completar().is_empty(), "el capitán contesta lo elegido: %s" % [s.decisiones])

	# --- colgar de la pared, soltarse y empujar al pozo ---
	calma()
	var colgado = nuestros().filter(func(u): return Game.on_wall(u))
	ok(not colgado.is_empty(), "alguno quedó colgado de una pared")
	var id: String = colgado[0].id
	gente(id).acted = false
	main.click_tile(gente(id).x, gente(id).y)
	await hasta_que(func(): return main.hud.menu_open())
	ok(menu().has("soltarse") and not menu().has("bajar"), "quien cuelga abre el menú directo, y puede soltarse: %s" % [menu()])
	main.pick_menu("soltarse")
	await hasta("idle")
	ok(not Game.on_wall(gente(id)) and en_su_lugar() == "", "cae al piso de su sala: %s" % en_su_lugar())
	var borde: int = Cruz.pozo(s.giro)[0] - 1
	var hondo: int = Cruz.pozo(s.giro)[0]
	if gente("maidana").alive:
		a_la("maidana", 4, 0, 2, borde - 1)
		Game._nace_en(s, "roedor", _xy(Cruz.casilla(4, 0, 2, borde)), ev, {})
		main.tablero.sync_views()
		var b: Dictionary = s.units[-1]
		ok(await hacer("maidana", "empujar"), "al lado del pozo se puede empujar: %s" % [menu()])
		await cuadros(20)
		if main.mode == "target": main.confirm_target() if main.has_method("confirm_target") else main.click_tile(b.x, b.y)
		await hasta("idle")
		ok(not b.alive or Cruz.nivel_de(b.x, b.y) < 0, "y cae a la sala de abajo: %s" % [[b.alive, b.x, b.y]])
		ok(Cruz.hay_aire(Cruz.cubo(Cruz.casilla(4, 0, 2, hondo).x, Cruz.casilla(4, 0, 2, hondo).y), s.giro), "porque ahí no hay piso")

	# --- la escalerilla ---
	a_la("noemi", 4, 0, 3, borde)
	gente("noemi").acted = false
	await menu_de("noemi")
	ok(menu().has("bajar"), "desde el borde del pozo se baja por la escalerilla: %s" % [menu()])
	main.pick_menu("bajar")
	await hasta("idle")
	ok(Cruz.nivel_de(gente("noemi").x, gente("noemi").y) < 0 and en_su_lugar() == "", "y llega a la sala de abajo: %s" % en_su_lugar())

	# --- guardar, salir y continuar ---
	main.checkpoint()
	var antes: String = JSON.stringify(s)
	main.resume(main.load_save())
	await hasta("idle")
	s = main.s
	ok(JSON.stringify(s) == antes, "la partida a medias se guarda entera")
	ok(nave._g == int(s.giro) and en_su_lugar() == "" and not nave._grupos[1].nodo.visible, "y la nave vuelve girada, sin el racimo que se soltó: %s" % en_su_lugar())

	# --- el cursor da la vuelta a la sala ---
	var x := Cruz.casilla(0, 0, 6, 0)
	var caras := []
	var v := x
	for i in 7 * 4:
		v = nave.paso(v.x, v.y, 1, 0)
		var l := Cruz.lugar(v.x, v.y)
		if not l[1] in caras: caras.append(l[1])
	ok(caras.size() == 4 and v == x, "con las flechas se recorren el piso, las paredes y el techo: %s" % [caras])

	# --- los otros racimos, y el final ---
	calma()
	dichos.clear()
	for r in s.racimos:
		if r.vivo and int(r.r) != 3: r.vivo = false
	s.compuertas["3"] = {"por": "", "fija": true}
	nave.al_dia()
	var n := 0
	while Game.next_down(s, int(s.lado)) != 3 and n < 4:
		s.lado = -int(s.lado)
		if Game.next_down(s, int(s.lado)) == 3: break
		a_salvo()
		while Game.roll_in(s) != 1: await otro_turno()
		a_salvo()
		await otro_turno()
		calma()
		n += 1
	while Game.roll_in(s) != 1: await otro_turno()
	a_salvo()
	calma()
	for i in 3: Game._nace_en(s, "cortador", _xy(Cruz.casilla(4, 0, 1 + i, Cruz.pasillo(s.giro)[1])), ev, {})
	main.tablero.sync_views()
	dichos.clear()
	await otro_turno()
	ok(Game.clusters_left(s).is_empty() and int(s.final) > 0 and dijo("El último racimo se desprende"), "se suelta el último: %s" % [dichos.slice(0, 3)])
	ok(marcador().contains("4/4") and marcador().contains("Agarrarse") and marcador().contains("acelera"), "ahora hay que agarrarse: %s" % marcador())
	while Game.stand_in(s) > 1: await otro_turno()
	a_salvo()
	# Greta, sin agarradera, al lado de quien tenga una
	var firme = nuestros().filter(func(u): return Game.holds(s, u) and not Game.on_wall(u) and u.id != "greta")[0]
	for d in [[1, 0], [-1, 0], [0, 1], [0, -1]]:
		if Game.walkable(s, firme.x + d[0], firme.y + d[1]) and Game.unit_at(s, firme.x + d[0], firme.y + d[1]) == null and Game.grip_at(s, firme.x + d[0], firme.y + d[1]) == null:
			llevar("greta", firme.x + d[0], firme.y + d[1])
			break
	ok(Game.final_grip(s).por.has("greta"), "a Greta la sostiene %s" % firme.id)
	dichos.clear()
	await otro_turno()
	ok(s.result == "victory" and s.reason == "planeta" and hud.end_open(), "la nave acelera, y el capítulo termina: %s/%s" % [s.result, s.reason])
	ok(gente("greta").alive and dijo("está el planeta que habían visto desde el casco") and dijo("Corrija el rumbo.") and sin_completar().is_empty(), "la última escena: %s" % [dichos.slice(-5)])
	ok(hud._fin_titulo.text == "Rumbo fijo" and hud.onward_offered(), "y la campaña sigue en el capítulo 9")
	var l9 = main.legado_de(8)
	ok(l9 != null and l9.de == "sacudida" and not l9.has("salas_sueltas") and l9.dichos.get("bodega") == "admite", "lo que pasa al que sigue: %s" % [[l9.de, l9.dichos] if l9 != null else null])
	_terminar("la sacudida")


func _xy(c: Vector2i) -> Array: return [c.x, c.y]


func _enteras(caso: int) -> void:
	await cuadros(20)
	var casos := [[{}, 21], [{"hielo": true, "mueren": ["greta", "nico", "noemi", "maidana"]}, 33], [{"mueren": ["quiroga", "clara", "robles", "dante", "greta"]}, 7],
		[{"mueren": ["maidana", "nico", "dante", "robles", "ibarra", "greta", "clara"]}, 14], [{"mueren": ["quiroga", "ibarra", "noemi"]}, 5], [{"mueren": ["ibarra", "noemi", "greta", "maidana", "nico", "clara", "dante", "robles"]}, 9]]
	main.tablero.speed = 3.0
	for i in casos.size():
		if caso >= 0 and i != caso:
			continue
		await empezar(casos[i][1], Sacudida.legado_con(casos[i][0]))
		var s: Dictionary = main.s
		var mal := []
		for n in 45:
			if s.result != null:
				break
			var turno: int = s.turn
			Bot._turno(s, false)
			main.tablero.sync_views()
			main.tablero.sacudida.al_dia()
			main.refresh()
			if s.result != null:
				main.finish()
				break
			main.set_mode("busy")
			main.cycle()
			await hasta_que(func(): return (s.turn > turno and main.mode == "idle") or main.mode == "over")
			var fuera := en_su_lugar()
			if fuera != "" and s.result == null:
				mal.append("turno %d: %s" % [s.turn, fuera])
			if main.tablero.sacudida._g != int(s.giro):
				mal.append("turno %d: la nave que se ve no está girada como en las reglas" % s.turn)
		await hasta_que(func(): return main.mode == "over")
		ok(s.result != null and main.hud.end_open(), "%s: %s/%s en %d turnos" % [casos[i][0], s.result, s.reason, s.turn])
		ok(mal.is_empty(), "y en cada turno el tablero contó lo que pasó: %s" % [mal.slice(0, 4)])
		ok(sin_completar().is_empty(), "sin datos sin completar: %s" % [sin_completar()])
	_terminar("la sacudida, partidas enteras")
