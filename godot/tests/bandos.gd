extends "res://tests/exterior.gd"
# Mantener encendido (Cimbel, capítulo 9) jugado por la interfaz: la mesa y lo que se contesta, a quién se
# sigue, los tres bandos, los que quedan en el suelo, el timón y la bóveda, y lo que hay adentro.
# Las reglas solas se prueban en motin.gd.
#
#   godot --headless --path godot --fixed-fps 60 --script res://tests/bandos.gd
#
# Con -- entera[/caso], partidas enteras: a la mitad del jugador la mueve la misma IA que al otro bando, y
# todo lo que pasa se cuenta en el tablero (caso: 0 a 9; sin él, todos).

const Motin = preload("res://tests/motin.gd")
const QUE := "¿Qué contesta Quiroga?"
const CON_QUIEN := "¿A quién seguir?"

var contesta := true                    # qué se responde a lo que pide confirmar
var pedidos: Array = []                 # lo que pidió confirmar


func limpiar() -> void:
	super()
	for a in ["user://cimbel.motin.v1.json"]:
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
	main.dejar_legado(8, l)
	main.elegir_capitulo(8)
	dichos.clear()
	preguntas.clear()
	pedidos.clear()
	main.new_game(semilla)
	await hasta("idle")


func sin_completar() -> Array:
	return dichos.filter(func(l): return l.contains("{") or l.contains("@"))


# Quien está en el suelo sigue en el tablero, aunque para las reglas no ocupe casilla.
func en_su_lugar() -> String:
	return ", ".join(Array(super().split(", ", false)).filter(func(l): return not (l.ends_with("sigue en el tablero") and gente(l.get_slice(" ", 0)).get("caido", false))))


# Adentro de la bóveda: que esté el tablero de la bóveda, con quienes entran y nadie más.
func adentro() -> String:
	var mal := []
	var s: Dictionary = main.s
	if main.tablero.s != s or s.parte != "boveda": mal.append("no está en la bóveda")
	if not main.mode in ["idle", "move"]: mal.append("modo %s" % main.mode)
	if main.hud.telon_open(): mal.append("el telón sigue puesto")
	if not main.tablero.boveda.encendida: mal.append("a oscuras")
	var lugar := en_su_lugar()
	if lugar != "": mal.append(lugar)
	return ", ".join(mal)


# Mira de a una todas las cosas, tocándolas, y termina en la baliza.
func recorrer() -> Array:
	var vistas := []
	var s: Dictionary = main.s
	for m in s.adentro.mira:
		if m.get("fin", false): continue
		vistas.append(await mirar(m))
	return vistas


func mirar(m: Dictionary) -> String:
	var s: Dictionary = main.s
	for vuelta in 12:                                                # de a tantos pasos como alcance
		var u: Dictionary = Game.pending_units(s, "player")[0]
		if main.sel == null:
			main.click_tile(u.x, u.y)
			await cuadros(20)
		var hay = main.best_spot(func(p): return Game.things_near(s, p.x, p.y).any(func(c): return c.id == m.id))
		if hay != null:
			if m.has("en"):
				main.click_tile(hay.x, hay.y)
				await hasta_que(func(): return main.hud.menu_open(), 900)
				main.pick_menu("mirar_" + str(m.id))
			else:
				main.click_tile(int(m.tiles[0][0]), int(m.tiles[0][1]))
			await cuadros(4)
			await hasta_que(func(): return main.mode in ["idle", "move", "over"] and not main.hud.talking())
			return str(m.id)
		var meta: Array = m.get("tiles", m.get("en", []))[0]
		var mejor := -1
		for k in main.stops:
			if mejor < 0 or _lejos(k, meta) < _lejos(mejor, meta): mejor = k
		main.click_tile(Game.key_x(mejor), Game.key_y(mejor))
		await cuadros(4)
		await hasta_que(func(): return main.mode in ["idle", "move", "menu"], 1200)
		if main.hud.menu_open(): main.pick_menu("wait")
		await cuadros(30)
	return "no llegó a " + str(m.id)


static func _lejos(k: int, a: Array) -> int:
	return absi(Game.key_x(k) - int(a[0])) + absi(Game.key_y(k) - int(a[1]))


func _correr() -> void:
	await cuadros(20)
	var hud = main.hud
	var tab = main.tablero

	# --- el título ---
	main.elegir_campania("cimbel", false)
	main.elegir_capitulo(8)
	await cuadros(10)
	ok(main.chapter.id == "motin" and main.cap == 8, "el capítulo 9 se elige en el título")
	ok(hud._btn_cap.filter(func(x): return x.visible).size() == 9, "son nueve capítulos")

	# --- la mesa: dice la verdad, y se sigue al capitán ---
	respuestas = {QUE: 0, CON_QUIEN: 0}
	await empezar(3)
	var s: Dictionary = main.s
	ok(dijo("Comedor. Están todos sentados.") and dijo("Ibarra: Abra, o diga qué hay adentro."), "la mesa: %s" % [dichos.slice(0, 3)])
	ok(preguntas == [QUE, CON_QUIEN], "se pregunta qué contesta, y a quién seguir: %s" % [preguntas])
	ok(dijo("Quiroga: Lo voy a decir una sola vez. No hay ninguna colonia."), "lo dice")
	ok(sin_completar().is_empty(), "sin datos sin completar: %s" % [sin_completar()])
	ok(s.parte == "motin" and s.modo == "timon" and s.mio == "mision" and gente("ibarra").team == "rival", "y se parte la mesa")
	ok(marcador() == "Reducir a Ibarra antes de que tome el timón", "el marcador dice solo el objetivo: %s" % marcador())
	ok(en_su_lugar() == "", "cada pieza en su lugar: %s" % en_su_lugar())
	ok(hud.toast_open() and hud._aviso_txt.text.contains("queda en el suelo"), "se explica lo de los caídos")

	# --- cerrar una compuerta, tocándola ---
	Motin.sin_enjambre(s)
	for u in s.units: u.acted = false
	for id in Game.side_ids(s, "planeta"): llevar(id, 8 + Game.side_ids(s, "planeta").find(id) % 4, 8 + Game.side_ids(s, "planeta").find(id) / 4)
	llevar("quiroga", 14, 8)
	await menu_de("quiroga")
	ok(menu().has("puerta") and str(hud._menu_items).contains("Cerrar la compuerta"), "al lado de una compuerta, se la cierra: %s" % [menu()])
	main.pick_menu("puerta")
	await hasta("idle")
	ok(not Game.door_by_id(s, "popa").open and gente("quiroga").acted, "y queda cerrada")
	llevar("quiroga", 17, 8)
	gente("quiroga").acted = false
	main.click_tile(17, 8)
	await cuadros(20)
	main.click_tile(13, 8)
	await hasta("idle")
	ok(Game.door_by_id(s, "popa").open and gente("quiroga").acted and gente("quiroga").x == 14, "tocar una cerrada va y la abre: %s" % [[gente("quiroga").x, gente("quiroga").y]])

	# --- el que cae, y levantarlo ---
	llevar("nico", 24, 11)
	llevar("maidana", 25, 11)
	gente("nico").hp = 1
	gente("nico").spd = 0
	gente("maidana").skl = 60
	gente("maidana").acted = false
	dichos.clear()
	main.select(gente("maidana"))
	main.act(func(): return Game.act_attack(s, gente("maidana"), gente("nico")))
	await hasta("idle")
	ok(gente("nico").get("caido", false) and tab.views.nico.alpha == 1.0, "Nico cae, y se lo sigue viendo")
	ok(s.cruces.size() == 1 and dijo("Maidana: ") and dijo("Nico: "), "se dijeron algo: %s" % [dichos])
	ok(sin_completar().is_empty(), "sin datos sin completar: %s" % [sin_completar()])
	llevar("robles", 24, 10)
	gente("robles").acted = false
	await menu_de("robles")
	ok(menu().has("cargar") and not menu().has("rematar"), "con la verdad dicha, se lo levanta y no se lo puede matar: %s" % [menu()])
	ok(str(hud._menu_items).contains("Levantar a Nico") and str(hud._menu_items).contains("del otro lado"), "y dice a quién")
	main.pick_menu("cargar")
	await hasta("idle")
	ok(gente("robles").has("carga"), "lo lleva en brazos")
	gente("robles").acted = false
	llevar("robles", 16, 4)
	await menu_de("robles")
	ok(menu().has("soltar") and hud._menu_items.any(func(it): return it.get("nota", "") == "a salvo"), "en una sala lo puede dejar a salvo: %s" % [menu()])
	main.pick_menu("soltar")
	await hasta("idle")
	ok(not gente("robles").has("carga") and Game.in_refuge(s, gente("nico").x, gente("nico").y), "queda en la sala")

	# --- guardar, salir y continuar ---
	main.checkpoint()
	var turno: int = s.turn
	ok(FileAccess.file_exists("user://cimbel.motin.v1.json"), "se guarda")
	main.resume(main.load_save())
	await hasta("idle")
	ok(en_su_lugar() == "" and main.s.turn == turno and gente("nico").get("caido", false) and tab.views.nico.alpha == 1.0, "y se retoma, con Nico en el suelo: %s" % en_su_lugar())

	# --- se calla, y se sigue a Ibarra: la bóveda ---
	respuestas = {QUE: 1, CON_QUIEN: 1}
	await empezar(5)
	s = main.s
	ok(s.modo == "boveda" and s.mio == "planeta" and gente("quiroga").team == "rival", "ahora se juega con Ibarra")
	ok(marcador().begins_with("Abrir la bóveda | La tarjeta del capitán Quiroga | La llave de Duarte Duarte"), "el marcador, con quién tiene cada llave: %s" % marcador())
	ok(dijo("Quiroga: ") and sin_completar().is_empty(), "sin datos sin completar: %s" % [sin_completar()])
	Motin.sin_enjambre(s)
	for id in Game.side_ids(s, "mision"): llevar(id, 36 + Game.side_ids(s, "mision").find(id) % 6, 4 + Game.side_ids(s, "mision").find(id) / 6)
	llevar("quiroga", 24, 11)
	llevar("clara", 25, 11)
	gente("quiroga").hp = 1
	gente("quiroga").spd = 0
	gente("clara").skl = 60
	for id in Game.side_ids(s, "planeta"): gente(id).acted = false
	main.select(gente("clara"))
	main.act(func(): return Game.act_attack(s, gente("clara"), gente("quiroga")))
	await hasta("idle")
	ok(s.llaves[0].por == "" and marcador().contains("La tarjeta del capitán en el suelo"), "al caer el capitán, la tarjeta queda en el suelo: %s" % marcador())
	await cuadros(3)
	ok(tab.motin._nudos.tarjeta.visible and tab.motin._nudos.tarjeta.position.y < tab.stand(24, 11) + 0.05 and not tab.motin._nudos.llave.visible, "apoyada en el piso")
	# matar a quien está en el suelo: se pregunta, y se puede decir que no
	llevar("ibarra", 23, 11)
	await menu_de("ibarra")
	ok(menu().has("quitar") and menu().has("rematar") and menu().has("cargar"), "al lado: la tarjeta, levantarlo o terminar con él: %s" % [menu()])
	contesta = false
	pedidos.clear()
	main.pick_menu("rematar")
	await cuadros(20)
	if main.mode == "target": main.click_tile(24, 11)
	await hasta_que(func(): return not pedidos.is_empty() and main.hud.menu_open())
	ok(pedidos.size() == 1 and pedidos[0].contains("Quiroga está en el suelo") and gente("quiroga").get("caido", false), "se pregunta antes: %s" % [pedidos])
	contesta = true
	main.pick_menu("quitar")
	await hasta("idle")
	ok(s.llaves[0].por == "ibarra" and marcador().contains("La tarjeta del capitán Ibarra"), "toma la tarjeta: %s" % marcador())
	ok(tab.motin.lleva("ibarra") == ["tarjeta"] and not tab.motin._nudos.tarjeta.visible and not tab.motin._nudos.llave.visible, "con una chapita al lado de la del arma, y nada flotando: %s" % [tab.motin.lleva("ibarra")])
	# la puerta, tocándola
	llevar("duarte", 6, 9)
	llevar("ibarra", 9, 8)
	gente("ibarra").acted = false
	gente("duarte").acted = true
	dichos.clear()
	main.click_tile(9, 8)
	await cuadros(20)
	main.click_tile(5, 8)
	await hasta_que(func(): return s.parte == "boveda" and main.mode == "idle")
	ok(s.gana == "planeta" and s.reason == "boveda", "tocar la puerta con las dos llaves la abre: %s/%s" % [s.gana, s.reason])
	ok(dijo("Las dos llaves giran a la vez.") and dijo("Entonces late."), "y se entra: %s" % [dichos.slice(0, 4)])
	ok(dijo("Adentro no hay nadie.") and dijo("La puerta quedó abierta. Entran por ahí") and dijo("Por esto no se abría."), "adentro no había nadie: entran detrás de la tripulación, y se entiende por qué estaba cerrada")
	ok(tab.boveda._entraron and not tab.boveda._adentro.is_empty() and tab.boveda._adentro.all(func(n): return n.visible), "y se quedan alrededor de la baliza")
	ok(tab.boveda._abierta == 0.0 and tab.boveda.vista == null and is_zero_approx(tab.cam.yaw_to), "con la puerta otra vez cerrada, y la cámara como estaba")

	# --- adentro ---
	ok(adentro() == "", "adentro: %s" % adentro())
	ok(tab.boveda.visible and tab.boveda._noche > 0.95, "a la vista, y con luz: %.2f" % tab.boveda._noche)
	ok(marcador() == "Acercarse a la baliza", "el marcador: %s" % marcador())
	ok(Game.on_map(gente("quiroga")) and s.units.filter(func(u): return Game.on_map(u)).size() == 12, "entran todos, también los que peleaban para que no se abriera")
	dichos.clear()
	var placa: Dictionary = s.adentro.mira[0]
	ok(await mirar(placa) == placa.id and dijo("Una chapa de bronce") and dijo("Amparo: Esa letra es mía."), "se mira de cerca, y lo comentan: %s" % [dichos])
	ok(main.mode == "move" and main.sel != null and s.turn == main.s.turn, "y se sigue caminando con la misma pieza")
	main.end_turn()
	await cuadros(30)
	ok(main.mode == "move" and s.phase == "player", "no hay turno que terminar")
	# salir y volver: sigue adentro
	var guardado = main.load_save()
	ok(guardado != null and guardado.parte == "boveda" and guardado.mirados == [placa.id], "se guarda ahí adentro")
	main.resume(guardado)
	await hasta("idle")
	s = main.s
	ok(adentro() == "" and s.mirados == [placa.id], "y se retoma ahí adentro: %s" % adentro())
	ok(tab.boveda._adentro.all(func(n): return n.visible) and tab.boveda._adentro_mat.all(func(m): return m.get_shader_parameter("llegan") == null or m.get_shader_parameter("llegan") >= 1000.0), "con el enjambre ya en su lugar")
	# antes de que entre, no se lo ve; si se saltea la charla, ya está ahí
	tab.boveda.apagar()
	ok(tab.boveda._adentro.all(func(n): return not n.visible), "al abrir la puerta no hay ninguno adentro")
	tab.boveda.encender()
	ok(tab.boveda._adentro.all(func(n): return n.visible), "y si se saltea la charla, ya entraron")
	# la baliza: se decide qué se hace con el capitán
	dichos.clear()
	preguntas.clear()
	respuestas = {"¿Qué se hace con el capitán?": 1}
	await mirar(s.adentro.mira.filter(func(m): return m.get("fin", false))[0])
	await hasta_que(func(): return main.mode == "over")
	ok(preguntas == ["¿Qué se hace con el capitán?"] and s.decisiones.destino == "baliza", "con todos alrededor, se decide: %s" % [preguntas])
	ok(dijo("No es una carga. Es una baliza.") and dijo("Somos la carnada.") and sin_completar().is_empty(), "y recién ahí saben qué era")
	ok(hud._fin_titulo.text == "Rumbo al planeta" and hud._fin_eleccion.text.contains("Quiroga se queda a cuidar la baliza"), "el final: %s — %s" % [hud._fin_titulo.text, hud._fin_eleccion.text])
	var l = main.legado_de(9)
	ok(l != null and l.motin.gana == "planeta" and l.motin.baliza.has("quiroga"), "y lo que pasa al que sigue")
	_terminar("mantener encendido")


func _enteras(caso: int) -> void:
	await cuadros(20)
	var confian := {"maidana": 5, "lucio": 5, "robles": 5, "noemi": 5, "nico": 5, "dante": 5, "greta": 5, "amparo": 5, "clara": 5, "duarte": 5, "vera": 5}
	var casos := [[{QUE: 0, CON_QUIEN: 0}, 21, []], [{QUE: 0, CON_QUIEN: 1}, 33, []], [{QUE: 1, CON_QUIEN: 0}, 7, []], [{QUE: 1, CON_QUIEN: 1}, 14, []],
		[{QUE: 1}, 5, [], confian], [{CON_QUIEN: 0}, 9, ["quiroga", "greta"]], [{QUE: 0, CON_QUIEN: 1}, 12, ["ibarra", "noemi", "nico"]],
		[{}, 3, ["ibarra", "maidana", "lucio", "robles", "noemi", "nico", "dante", "greta", "amparo", "clara", "vera"]],
		[{QUE: 0, CON_QUIEN: 0}, 4, Motin.LOS_DEMAS], [{QUE: 1, CON_QUIEN: 1}, 6, Motin.LOS_DEMAS]]
	main.tablero.speed = 3.0
	for i in casos.size():
		if caso >= 0 and i != caso:
			continue
		respuestas = casos[i][0]
		await empezar(casos[i][1], Motin.legado(casos[i][2], casos[i][3] if casos[i].size() > 3 else {}))
		var s: Dictionary = main.s
		var que := "%s, sin %s, %s/%s" % [casos[i][0].values(), casos[i][2], s.modo, s.mio]
		print("· ", que)
		var mal := []
		if en_su_lugar() != "": mal.append("al empezar: " + en_su_lugar())
		for n in 40:
			if s.result != null or s.parte == "boveda":
				break
			var turno: int = s.turn
			Motin.juega(s, "player")
			main.tablero.sync_views()
			main.refresh()
			if s.result != null:
				main.finish()
				break
			main.set_mode("busy")
			main.cycle()
			await hasta_que(func(): return (s.turn > turno and main.mode == "idle") or main.mode == "over" or (s.parte == "boveda" and main.mode == "idle"))
			var fuera := en_su_lugar()
			if fuera != "" and s.result == null:
				mal.append("turno %d: %s" % [s.turn, fuera])
		await hasta_que(func(): return main.mode == "over" or (s.parte == "boveda" and main.mode == "idle"))
		ok(mal.is_empty(), "en cada turno el tablero contó lo que pasó: %s" % [mal.slice(0, 4)])
		print("    ", s.gana, "/", s.reason, " en ", s.turn, " turnos; destino ", s.decisiones.get("destino", ""))
		if main.mode != "over":
			ok(adentro() == "", "se entra a la bóveda: %s" % adentro())
			var vistas := await recorrer()
			ok(vistas.size() == 4 and s.mirados.size() == 4, "se mira todo: %s %s" % [vistas, s.mirados])
			ok(adentro() == "" and main.mode != "over", "y se sigue adentro: %s" % adentro())
			await mirar(s.adentro.mira.filter(func(m): return m.get("fin", false))[0])
			await hasta_que(func(): return main.mode == "over")
			var l = main.legado_de(9)
			ok(s.result == "victory" and main.hud.end_open() and l != null and l.de == "motin", "con la baliza termina: %s, %s" % [s.result, main.hud._fin_txt.text])
		ok(sin_completar().is_empty(), "sin datos sin completar: %s" % [sin_completar()])
		print("    ", main.hud._fin_titulo.text, " — ", main.hud._fin_txt.text, " — ", main.hud._fin_eleccion.text)
	_terminar("mantener encendido, partidas enteras")
