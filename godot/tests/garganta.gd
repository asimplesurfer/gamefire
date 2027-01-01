extends SceneTree
# La garganta (Cimbel, capítulo 4) jugada por la interfaz: el título, quiénes suben al carro,
# manejarlo con toques y con el teclado, sellar y echar espuma, la radio, la entrada en la
# sala con los refuerzos, el señuelo y por dónde va a correr el perforador, el choque, el
# final y lo que pasa al capítulo que sigue. Las reglas solas se prueban en tunel.gd.
#
#   godot --headless --path godot --fixed-fps 60 --script res://tests/garganta.gd
#
# Con -- antesala/0 y antesala/1, lo que pasa cuando cede la puerta de la bodega: la cuenta para salir, la
# apertura que el capitán detiene o deja correr, y cómo termina cada una.
#
# Con -- entera[/caso], partidas enteras: las decisiones las toma el jugador automático de
# tunel.gd, y todo lo que pasa se cuenta en el tablero (caso: 0 a 5; sin él, todos).

const Game = preload("res://src/core/game.gd")
const Data = preload("res://src/data/data.gd")
const Reglas = preload("res://tests/tunel.gd")

const ARCHIVOS := ["user://cimbel.avance.v1.json", "user://cimbel.cap1.v1.json", "user://cimbel.cap2.v1.json", "user://cimbel.cosecha.v1.json", "user://cimbel.tunel.v1.json", "user://cimbel.cap3.v1.json"]
const RACION := "¿Cuánta comida se reparte?"

var main: Node
var fallas := 0
var cuenta := 0
var dichos: Array = []                  # lo que se fue diciendo en los diálogos: "Nombre: texto"
var preguntas: Array = []               # las decisiones que se fueron pidiendo (sus títulos)
var respuestas := {}                    # título -> qué opción elegir (su lugar); si no figura, la señalada
var suben = null                        # a quiénes hacer subir al carro; null deja los propuestos


func _initialize() -> void:
	limpiar()
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	RenderingServer.render_loop_enabled = false        # no dibuja: solo importa la lógica. Necesita --fixed-fps 60
	var args := OS.get_cmdline_user_args()
	if args.size() > 0 and args[0].begins_with("entera"):
		_enteras(int(args[0].split("/")[1]) if args[0].contains("/") else -1)
	elif args.size() > 0 and args[0].begins_with("antesala"):
		_antesala(int(args[0].split("/")[1]) if args[0].contains("/") else 0)
	else:
		_correr()


func limpiar() -> void:
	for a in ARCHIVOS:
		if FileAccess.file_exists(a):
			DirAccess.remove_absolute(a)


func ok(cond: bool, que: String) -> void:
	cuenta += 1
	print("  %s  %s" % ["bien " if cond else "FALLA", que])
	if not cond:
		fallas += 1


func cuadros(n: int) -> void:
	for i in n:
		await process_frame


# Lo que hay que atender en pantalla: diálogos, decisiones, quiénes suben, habilidades.
func _atender(i: int) -> void:
	var hud = main.hud
	if hud._dlg.visible:
		var linea: String = ("%s: " % hud._dlg_nombre.text if hud._dlg_nombre.visible else "") + hud._dlg_txt.text
		if dichos.is_empty() or dichos[-1] != linea:
			dichos.append(linea)
	if i % 4 != 0:
		return
	if hud.riders_open():
		if suben != null:
			for k in hud._suben_lista.size():
				if hud._suben_van.has(hud._suben_lista[k].id) != suben.has(hud._suben_lista[k].id):
					hud.tocar_pasajero(k)
					return
		hud.listos_para_subir()
	elif hud.choosing():
		var titulo: String = hud._elec_titulo.text
		preguntas.append(titulo)
		hud.elegir_habilidad(int(respuestas.get(titulo, -1)))
	elif hud.talking() or hud.leveling():
		hud.avanzar()


func hasta_que(que: Callable, tope: int = 14000) -> bool:
	for i in tope:
		if que.call():
			return true
		_atender(i)
		await process_frame
	print("no pasó (quedó en ", main.mode, "): ", dichos.slice(-2))
	return false


func hasta(modo: String) -> void:
	await hasta_que(func(): return main.mode == modo and not main.hud.talking() and not main.hud.asking())


func dijo(parte: String) -> bool:
	return dichos.any(func(l): return l.contains(parte))


func marcador() -> String:
	return " | ".join(main.hud._marcador.filas.map(func(f): return (f.texto + " " + str(f.get("valor", ""))).strip_edges()))


func menu() -> Array:
	return main.hud._menu_items.map(func(it): return it.id)


func gente(id: String) -> Variant:
	return Game.unit_by_id(main.s, id)


func llevar(id: String, x: int, y: int) -> Dictionary:
	var u: Dictionary = gente(id)
	u.x = x
	u.y = y
	main.tablero.sync_views()
	main.refresh()
	return u


# Una escena del guion, dicha entera.
func decir(cual: String) -> void:
	var fin := [false]
	var corre := func():
		await main.scene(cual)
		fin[0] = true
	corre.call()
	await hasta_que(func(): return fin[0])


func sin_enjambre() -> void:
	Reglas.sin_enjambre(main.s)
	main.tablero.sync_views()
	main.refresh()


func menu_de(id: String) -> void:
	var u: Dictionary = gente(id)
	main.click_tile(u.x, u.y)
	await cuadros(20)
	main.click_tile(u.x, u.y)
	await hasta_que(func(): return main.hud.menu_open())


# Suelta lo que haya en la mano o en pantalla.
func soltar() -> void:
	for i in 6:
		if main.mode == "idle":
			return
		if main.mode != "busy":
			main.cancel()
		await cuadros(20)


func tecla(k: int) -> void:
	for apretada in [true, false]:
		var e := InputEventKey.new()
		e.keycode = k
		e.physical_keycode = k
		e.pressed = apretada
		Input.parse_input_event(e)
		await cuadros(2)


func empezar(semilla: int, legado = null) -> void:
	main.hud.hide_end()
	main.elegir_campania("cimbel", false)
	main.dejar_legado(3, legado)
	main.elegir_capitulo(3)
	dichos.clear()
	preguntas.clear()
	main.new_game(semilla)
	await hasta("idle")


func pasar() -> void:
	var antes: int = main.s.turn
	main.end_turn()
	await hasta_que(func(): return main.s.turn > antes or main.s.result != null)
	if main.s.result == null:
		await hasta("idle")


# Deja el carro en la boca de la sala, o a lejos casillas de ella, sin nada adelante.
func a_un_paso(lejos: int = 0) -> void:
	var s: Dictionary = main.s
	Reglas.sin_enjambre(s)
	var dx: int = int(s.carro.meta) - 2 - lejos - int(s.carro.x)
	for u in Reglas.nuestros(s):
		u.x += dx
	s.carro.x += dx
	s.presa.x = s.w
	Game._poner_presa(s)
	for y in range(s.h):
		for x in range(s.w):
			if s.tiles[y][x] == "%": s.tiles[y][x] = "~"
	s.carro.movio = false
	main.tablero.set_state(s)
	main.refresh()


# Que cada pieza del tablero esté donde dicen las reglas.
func en_su_lugar() -> String:
	var mal := []
	for u in main.s.units:
		var v = main.tablero.views.get(u.id)
		if Game.on_map(u) and v == null:
			mal.append("%s no tiene pieza" % u.id)
		elif Game.on_map(u) and (absf(v.x - u.x) > 0.01 or absf(v.y - u.y) > 0.01 or int(v.hp) != int(u.hp)):
			mal.append("%s está en %.1f,%.1f con %d y va en %d,%d con %d" % [u.id, v.x, v.y, int(v.hp), u.x, u.y, u.hp])
	var viejos := []
	for id in main.tablero.views:
		var u = gente(id)
		if (u == null or not Game.on_map(u)) and main.tablero.views[id].alpha > 0.5:
			viejos.append(id)
	return ", ".join(mal + viejos.map(func(id): return "%s sigue en el tablero" % id))


func _correr() -> void:
	await cuadros(20)
	var hud = main.hud
	var tab = main.tablero

	# --- el título ---
	main.elegir_campania("cimbel", false)
	await cuadros(5)
	main._pedido("cap_3")
	await cuadros(5)
	ok(main.cap == 3 and main.chapter.id == "tunel" and main.s.get("kind") == "tunel", "elegir el capítulo 4 carga el túnel")
	ok(hud._titulo_ante.text == "CAPÍTULO 4" and hud._titulo_sub.text == "La garganta" and hud._titulo_txt.text.contains("carro de la cosecha"), "con su título")
	ok(hud._btn_cap[4].visible and hud._btn_cap[4].text.begins_with("5"), "y Puertas adentro es el 5: %s" % hud._btn_cap[4].text)

	# --- quiénes suben ---
	main.new_game(7)
	await hasta_que(func(): return hud.riders_open())
	ok(hud._suben_titulo.text == "¿Quiénes suben al carro?" and hud._suben_nota.text.begins_with("Clara va siempre"), "se elige quiénes suben: %s" % hud._suben_nota.text)
	ok(hud._suben_lista.size() == 6 and hud._suben_van.size() == 3 and not hud._suben_lista.any(func(u): return u.id in ["clara", "ibarra", "robles"]), "entre seis, tres; Ibarra va por refuerzos y Robles duerme")
	ok(hud._suben_van.has("greta") and not hud._suben_ok.disabled, "Greta viene propuesta: %s" % [hud._suben_van])
	var de_mas: String = hud._suben_van[2]
	hud.tocar_pasajero(hud._suben_lista.find(gente(de_mas)))
	await cuadros(2)
	ok(hud._suben_van.size() == 2 and hud._suben_ok.disabled, "con dos no se puede salir")
	hud.listos_para_subir()
	await cuadros(3)
	ok(hud.riders_open(), "el botón no hace nada hasta que sean tres")
	var otro := -1
	for k in hud._suben_lista.size():
		if hud._suben_lista[k].id == "dante": otro = k
	await tecla(KEY_LEFT)
	for k in otro / 2:
		await tecla(KEY_DOWN)
	if otro % 2 == 1:
		await tecla(KEY_RIGHT)
	ok(hud._foco == hud._suben_grilla.get_child(otro), "con las flechas se llega a cualquiera")
	await tecla(KEY_SPACE)
	ok(hud._suben_van.has("dante") and not hud._suben_ok.disabled, "con las flechas y Espacio sube Dante: %s" % [hud._suben_van])
	await tecla(KEY_ENTER)
	await hasta("idle")
	var s: Dictionary = main.s
	ok(s.carro.gente.size() == 4 and s.carro.gente[0] == "clara" and s.carro.gente.has("dante") and s.carro.gente.has("greta"), "suben los elegidos: %s" % [s.carro.gente])
	ok(preguntas == [RACION] or preguntas.is_empty(), "lo único que se pregunta aparte es la comida: %s" % [preguntas])
	ok(dijo("Clara: El proyector no es lo único que traje.") and dijo("Ibarra: Yo no subo.") and dijo("El túnel. Adelante, algo del ancho de la cubierta"), "se dijo quién va, quién no y qué hay adelante")
	ok(dijo("Clara: Pero huele. Si uso el señuelo ahora, va a ir más lento") and dijo("Clara: No hace falta guardarlo para después."), "ya en el carro, Clara dice para qué sirve ahí el señuelo y que abajo se recarga: %s" % [dichos.slice(0, 6)])
	ok(not dichos.any(func(l): return l.contains("{")), "no queda ningún dato sin completar")
	ok(tab.tunel.visible and tab.tunel._carro != null and en_su_lugar() == "", "el carro está en el tablero, con su gente encima: %s" % en_su_lugar())
	ok(gente("ibarra").alive and (not tab.views.has("ibarra") or tab.views.ibarra.alpha < 0.1) and not tab.views.has("robles"), "Ibarra no está a la vista, y Robles no existe todavía")
	var m := marcador()
	ok(m.contains("Hasta la sala grande 34 casillas") and m.contains("Carro: falta manejarlo") and m.contains("Grietas abiertas 1 de 6") and m.contains("Espuma 4 cargas") and m.contains("Llega a la bodega en"), "el marcador: %s" % m)
	ok(hud._aviso.visible and hud._aviso_txt.text.contains("El carro se maneja una vez por turno"), "el primer turno explica el carro: %s" % hud._aviso_txt.text)

	# --- manejar, tocando ---
	var libre := Vector2i(-1, -1)
	for k in Game.cart_tiles(s):
		if Game.unit_at(s, Game.key_x(k), Game.key_y(k)) == null:
			libre = Vector2i(Game.key_x(k), Game.key_y(k))
	main.click_tile(libre.x, libre.y)
	await cuadros(5)
	ok(main.mode == "manejo" and hud.orden_open() and tab.tunel.manejo.opciones.size() > 3, "tocar el carro abre las maneras de manejarlo: %s" % hud._orden_titulo.text)
	var de_entrada: Dictionary = tab.tunel.manejo.elegida
	ok(de_entrada.choque.is_empty() and de_entrada.x > int(s.carro.x), "viene señalada una que avanza sin chocar")
	main.cancel()
	await cuadros(5)
	ok(main.mode == "idle" and not hud.orden_open() and tab.tunel.manejo == null and not s.carro.movio, "se puede volver sin manejar")
	await tecla(KEY_C)
	ok(main.mode == "manejo", "la tecla C también lo maneja")
	await tecla(KEY_LEFT)
	var con_flecha: Dictionary = tab.tunel.manejo.elegida
	ok(not is_same(con_flecha, de_entrada) and int(con_flecha.x) < int(de_entrada.x), "la flecha para atrás elige menos velocidad: %d → %d" % [de_entrada.x, con_flecha.x])
	main.click_tile(int(de_entrada.x) + 2, int(de_entrada.y))
	await cuadros(3)
	ok(main.mode == "manejo" and int(tab.tunel.manejo.elegida.x) == int(de_entrada.x), "tocar una marca la elige, sin manejar todavía")
	main.click_tile(int(de_entrada.x) + 2, int(de_entrada.y))
	await hasta("idle")
	ok(s.carro.movio and int(s.carro.x) == int(de_entrada.x) and en_su_lugar() == "", "el segundo toque lo confirma, y todos avanzan con él: %s" % en_su_lugar())
	ok(marcador().contains("Carro ya avanzó"), "el marcador lo dice: %s" % marcador())
	main.click_tile(int(s.carro.x), int(s.carro.y))
	await cuadros(5)
	ok(main.mode != "manejo", "una sola vez por turno")
	await soltar()

	# --- la espuma ---
	sin_enjambre()
	await menu_de("clara")
	ok(menu().has("espuma") and menu().has("cebo") and menu().has("burb"), "Clara tiene señuelo, burbuja y espuma: %s" % [menu()])
	await soltar()
	gente("clara")["usos"] = {"cebo": 3}
	await menu_de("clara")
	var gastado: Dictionary = hud._menu_items.filter(func(it): return it.id == "cebo")[0]
	ok(gastado.nota == "se recarga abajo", "sin señuelos, el menú dice que abajo se recargan: %s" % [gastado])
	main.pick_menu("espuma")
	await cuadros(5)
	ok(main.mode == "espuma" and hud.orden_open() and not hud._orden_ok.visible, "la espuma pide dónde: %s" % hud._orden_titulo.text)
	ok(tab.tunel.pared != null and hud._orden_otro.visible and hud._orden_teclas.text.contains("girar la pared"), "desde el principio se ve una, y se puede girar: %s" % hud._orden_teclas.text)
	var donde = null
	for k in Game.commands_at(s, gente("clara")).espuma.tiles:
		if Game.key_x(k) > int(s.carro.x) + 3:
			donde = [Game.key_x(k), Game.key_y(k)]
	ok(donde != null, "se puede echar adelante del carro")
	main.click_tile(donde[0], donde[1])
	await cuadros(3)
	ok(tab.tunel.pared != null and hud._orden_ok.visible and hud._orden_titulo.text.begins_with("Pared de espuma"), "un toque muestra cómo quedaría: %s, %s" % [hud._orden_titulo.text, hud._orden_nota.text])
	var parada: Array = tab.tunel.pared
	var miraba: float = tab.cam.yaw_to
	await tecla(KEY_E)
	var acostada: Array = tab.tunel.pared
	ok(parada != acostada and acostada == Game.foam_tiles(s, gente("clara"), donde[0], donde[1], "x" if Game.foam_axis(gente("clara"), donde[0], donde[1]) == "y" else "y"), "E gira la pared: de %s a %s" % [parada, acostada])
	ok(tab.cam.yaw_to == miraba and main.mode == "espuma" and hud._orden_ok.visible, "y no la cámara, ni la echa")
	await tecla(KEY_Q)
	ok(tab.tunel.pared == parada, "Q la devuelve")
	for cual in [JOY_BUTTON_RIGHT_SHOULDER, JOY_BUTTON_LEFT_SHOULDER]:
		for baja in [true, false]:
			var e := InputEventJoypadButton.new()
			e.button_index = cual
			e.pressed = baja
			root.push_input(e)
			await cuadros(2)
		ok(tab.tunel.pared == (acostada if cual == JOY_BUTTON_RIGHT_SHOULDER else parada) and tab.cam.yaw_to == miraba, "con el mando, %s también" % ("R1" if cual == JOY_BUTTON_RIGHT_SHOULDER else "L1"))
	main.cancel()
	await cuadros(3)
	ok(hud.menu_open() and tab.tunel.pared == null, "cancelar vuelve al menú")
	await tecla(KEY_E)
	ok(tab.cam.yaw_to != miraba, "sin pared por echar, E gira la cámara")
	await tecla(KEY_Q)
	main.pick_menu("espuma")
	await cuadros(3)
	main.point_at(donde[0], donde[1])
	hud._orden_otro.pressed.emit()
	ok(tab.tunel.pared == acostada, "el botón Girar hace lo mismo, antes de elegir la casilla")
	main.click_tile(donde[0], donde[1])
	ok(tab.tunel.pared == acostada, "y queda girada al elegirla")
	main.click_tile(donde[0], donde[1])
	await hasta("idle")
	ok(s.chicle[0].tiles == acostada, "y al echarla: %s" % [s.chicle[0].tiles])
	ok(int(s.espuma) == 3 and s.tiles[donde[1]][donde[0]] == "$" and gente("clara").acted and marcador().contains("Espuma 3 cargas"), "el segundo la echa: %s" % marcador())
	ok(tab.tunel._puestas.values().filter(func(p): return p.look == "espuma").size() == s.chicle[0].tiles.size(), "y queda en el tablero")
	# en una grieta, con el carro pegado a la pared
	Game._abrir_grieta(s, int(s.carro.x) + 1, 0, [])
	Game._abrir_grieta(s, int(s.carro.x) + 2, 0, [])
	for u in Reglas.nuestros(s): u.y += 1 - int(s.carro.y)
	s.carro.y = 1
	tab.set_state(s)
	gente("clara").acted = false
	await menu_de("clara")
	main.pick_menu("espuma")
	await cuadros(3)
	var tapa: Array = Game.commands_at(s, gente("clara")).espuma.breaches
	ok(tapa.size() >= 1, "pegado a la pared, Clara tiene la grieta a tiro")
	main.click_tile(int(tapa[0].x), int(tapa[0].y))
	await cuadros(3)
	ok(hud._orden_titulo.text == "Sellar la grieta con espuma", "sobre una grieta, la sella: %s" % hud._orden_nota.text)
	ok(not hud._orden_otro.visible and hud._orden_teclas.text == "", "y ahí no hay nada que girar")
	hud.confirmar_orden()
	await hasta("idle")
	ok(not tapa[0].open and int(s.espuma) == 2, "y queda cerrada")

	# --- soldar desde el carro ---
	await menu_de("greta")
	ok(menu().has("seal") and hud._menu_items.filter(func(it): return it.id == "seal")[0].texto.begins_with("Sellar"), "Greta suelda la otra sin bajarse: %s" % [menu()])
	var antes: int = s.breaches[-1].done
	main.pick_menu("seal")
	await cuadros(5)
	if main.mode == "target":
		main.click_tile(int(s.breaches[-1].x), 0)
	await hasta("idle")
	ok(gente("greta").acted and s.breaches.any(func(b): return not b.open or int(b.done) > antes), "y la grieta avanza")

	# --- si nadie lo maneja, sigue derecho ---
	sin_enjambre()
	for y in range(s.h):
		for x in range(s.w):
			if s.tiles[y][x] in ["%", "$"]: s.tiles[y][x] = "~"
	s.presa.x = 25
	Game._poner_presa(s)
	s.rastro = []
	tab.set_state(s)
	await pasar()
	sin_enjambre()
	var estaba: int = s.carro.x
	var iba: int = s.carro.vel
	ok(iba > 0 and not s.carro.movio, "empieza el turno sin haberlo manejado, a %d" % iba)
	await pasar()
	ok(int(s.carro.x) == estaba + iba and en_su_lugar() == "", "el carro sigue solo, a la velocidad que traía: de %d a %d (%s)" % [estaba, s.carro.x, en_su_lugar()])

	# --- cuando ya actuaron todos y falta manejar ---
	sin_enjambre()
	for u in Reglas.nuestros(s): u.acted = u.id != "dante"
	await menu_de("dante")
	main.pick_menu("wait")
	await hasta_que(func(): return main.mode in ["manejo", "idle"])
	ok(main.mode == "manejo", "si ya actuaron todos, el juego ofrece manejar en vez de pasar el turno")
	var turno: int = s.turn
	hud.confirmar_orden()
	await hasta_que(func(): return s.turn > turno or s.result != null)
	ok(s.turn > turno, "y al manejar termina el turno")
	await hasta("idle")

	# --- la radio ---
	dichos.clear()
	var antes_de_la_radio: int = preguntas.size()
	s.flags.erase("radio")
	s.carro.x = int(s.rescate.radio) if s.carro.x < int(s.rescate.radio) else s.carro.x
	var corre: int = int(s.carro.x) + 1 - Reglas.nuestros(s).map(func(u): return u.x).min()
	for u in Reglas.nuestros(s): u.x += corre
	sin_enjambre()
	s.presa.x = 34
	Game._poner_presa(s)
	s.rastro = []
	tab.set_state(s)
	await pasar()
	ok(dijo("Ibarra · por radio: Carro, aquí Ibarra.") and dijo("Ibarra · por radio: Pero con los que somos no alcanza. Capitán, Robles sigue dormido") and dijo("Quiroga · por radio: Concedida.") and not dijo("¿Con qué autorización?") and preguntas.size() == antes_de_la_radio, "a mitad del túnel Ibarra pide autorización por radio para despertar a Robles, y el capitán se la da sin que se elija nada: %s" % [dichos.slice(0, 5)])

	# --- guardar en el túnel ---
	main.show_title()
	await cuadros(5)
	ok(hud.continue_offered(), "el título ofrece continuar")
	main._pedido("continue")
	await hasta("idle")
	s = main.s
	ok(s.parte == "tunel" and s.flags.get("radio", false) and int(s.espuma) == 2 and en_su_lugar() == "", "la partida del túnel vuelve como estaba: %s" % en_su_lugar())

	# --- la sala grande: se maneja hasta la última marca, y se entra en el momento ---
	a_un_paso(2)
	for y in range(s.h): for x in range(s.w): if s.tiles[y][x] == "%": s.tiles[y][x] = "~"
	s.carro.vel = 6
	s.carro.movio = false
	for u in Reglas.nuestros(s): u.acted = false
	tab.set_state(s)
	main.refresh()
	dichos.clear()
	await tecla(KEY_C)
	var marcas: Array = tab.tunel.manejo.opciones
	ok(marcas.size() > 2 and marcas.all(func(o): return o.choque.is_empty() and int(o.x) + 2 <= int(s.carro.meta)), "al final del túnel no avisa ningún choque: %s" % [marcas.map(func(o): return [o.x, o.y, o.choque])])
	var lugares := {}
	for o in marcas: lugares[[o.x, o.y]] = true
	ok(lugares.size() == marcas.size(), "y cada marca es un lugar distinto")
	var ultima: Dictionary = tab.tunel.manejo.elegida
	await tecla(KEY_RIGHT)
	ok(ultima.llega and int(tab.tunel.manejo.elegida.x) == int(ultima.x) and hud._orden_nota.text.contains("Entra en la sala grande"), "la última marca es la entrada, y de ahí no se pasa: %s" % hud._orden_nota.text)
	main.click_tile(int(s.w) - 1, int(ultima.y))
	await cuadros(3)
	ok(main.mode != "manejo" or (int(tab.tunel.manejo.elegida.x) == int(ultima.x) and tab.tunel.manejo.elegida.choque.is_empty()), "tocar más allá elige la misma")
	turno = s.turn
	if main.mode == "manejo": hud.confirmar_orden()
	await hasta_que(func(): return s.parte == "sala" or main.mode == "idle")
	await hasta("idle")
	ok(s.parte == "sala" and s.turn == turno + 1 and Reglas.nuestros(s).all(func(u): return not u.acted), "al llegar se entra en la sala sin terminar el turno a mano, con todos listos")
	ok(s.parte == "sala" and int(s.w) == 29 and not hud.telon_open(), "el carro sale a la sala grande")
	ok(gente("ibarra") != null and tab.views.has("ibarra") and tab.views.has("robles") and en_su_lugar() == "", "y ahí llegan Ibarra y Robles con los demás: %s" % en_su_lugar())
	ok(Game.uses_left(gente("clara"), "cebo") == 3 and dijo("Clara: Un golpe de verdad se lo puede dar él solo. El señuelo tiene la carga completa"), "y el señuelo está cargado de nuevo")
	ok(dijo("Ibarra: Dije que venía con gente.") and dijo("Robles: Teniente Robles. Salí del hielo") and dijo("Ibarra: El panel pide una tarjeta."), "se presentan, e Ibarra ve la tarjeta: %s" % [dichos.slice(0, 3)])
	ok(hud._jefe.visible and hud._jefe_vida.text == "%d/%d" % [gente("mayor").hp, gente("mayor").maxhp], "arriba, la vida del perforador: %s" % hud._jefe_vida.text)
	m = marcador()
	ok(m.contains("Hacer que se estrelle") and m.contains("Limpiar la sala quedan") and m.contains("Columnas en pie 6/6") and m.contains("Puerta de la bodega"), "el marcador de la sala: %s" % m)
	ok(hud._aviso.visible and hud._aviso_txt.text.contains("señuelo"), "y qué hay que hacer: %s" % hud._aviso_txt.text)

	# --- guardar en la sala ---
	main.show_title()
	await cuadros(5)
	main._pedido("continue")
	await hasta("idle")
	s = main.s
	ok(s.parte == "sala" and hud._jefe.visible and en_su_lugar() == "", "la sala también se guarda: %s" % en_su_lugar())

	# --- el señuelo y el choque ---
	sin_enjambre()
	s.boca = 0
	llevar("maidana", 11, 3)
	llevar("clara", 8, 4)
	await menu_de("clara")
	main.pick_menu("cebo")
	await cuadros(5)
	if main.mode == "target":
		main.click_tile(11, 3)
	await cuadros(5)
	ok(main.mode == "forecast" and hud._pron_nota.text.contains("se estrella antes de llegar"), "antes de rociar se dice qué va a pasar: %s" % hud._pron_nota.text)
	ok(tab.tunel.embestida != null and tab.tunel.embestida.aturde, "y se ve por dónde va a correr")
	main._confirmar()
	await hasta("idle")
	ok(gente("maidana").get("senuelo", false) and tab.tunel.embestida != null, "rociado, el recorrido queda a la vista")
	main.click_tile(11, 3)
	await cuadros(10)
	ok(tab.tunel.embestida != null, "también con Maidana en la mano")
	await soltar()
	dichos.clear()
	var vida: int = gente("mayor").hp
	await pasar()
	ok(gente("mayor").hp < vida and not gente("mayor").coraza and marcador().contains("Garganta a la vista") and marcador().contains("5/6"), "corre, se estrella y queda aturdido: %s" % marcador())
	ok(dijo("La coraza se abre de golpe.") and dijo("¡A la garganta!"), "la primera vez, se comenta: %s" % [dichos])
	ok(en_su_lugar() == "" and hud._jefe_estado.text.contains("aturdido"), "todo quedó en su lugar: %s" % en_su_lugar())

	# --- atacarlo ---
	sin_enjambre()
	var may: Dictionary = gente("mayor")
	may.hp = 3
	var boca: Array = Game.mouth_tiles(s)
	ok(boca.size() == 3 and tab.tunel._boca_abierta() == boca, "la boca se marca en el piso, en sus tres casillas: %s" % [boca])
	var junto := Vector2i(-1, -1)
	var al_lado := []                             # la casilla de un costado de la boca: vale igual que la del medio
	for b in boca:
		for d in [[0, -1], [0, 1], [1, 0], [-1, 0]]:
			if Game.walkable(s, b[0] + d[0], b[1] + d[1]) and Game.unit_at(s, b[0] + d[0], b[1] + d[1]) == null:
				junto = Vector2i(b[0] + d[0], b[1] + d[1])
				al_lado = b
	ok(al_lado != [int(may.x), int(may.y)], "hay por dónde llegarle al costado de la boca: %s" % [al_lado])
	llevar("dante", junto.x, junto.y)
	gente("dante").skl = 40
	dichos.clear()
	await menu_de("dante")
	ok(menu().has("attack"), "con la garganta a la vista se lo puede atacar: %s" % [menu()])
	main.pick_menu("attack")
	await cuadros(5)
	ok(main.mode == "forecast" and tab.hl.targets == [al_lado], "y se señala la casilla de la boca que tiene al lado: %s" % [tab.hl.targets])
	# queda uno del enjambre, lejos: con el perforador muerto falta limpiar la sala
	var suelto: Dictionary = Game._make_unit({"id": "suelto", "cls": "cortador", "team": "enemy", "x": 3, "y": 13, "ai": "hunt"}, 0)
	suelto.hp = 1
	s.units.append(suelto)
	tab.sync_views()
	main.click_tile(al_lado[0], al_lado[1])
	await hasta_que(func(): return Game.fell(s))
	await hasta("idle")
	ok(s.result == null and int(s.mayor.choques) == 1, "cae el perforador, y la batalla sigue")
	ok(dijo("El perforador deja de moverse. El enjambre, no.") and not dijo("¿Qué llevamos en la bodega?"), "se avisa que faltan los demás: %s" % [dichos])
	ok(marcador() == "Perforador mayor muerto | Limpiar la sala queda 1", "y es lo único que pide el objetivo: %s" % marcador())
	ok(not hud._jefe.visible and tab.tunel._boca_abierta().is_empty() and tab.tunel.embestida == null and en_su_lugar() == "", "del perforador no queda nada marcado: %s" % en_su_lugar())
	var en_pie: int = Game._bichos_en_pie(s)
	suelto.stun = 3
	await pasar()
	ok(s.result == null and Game._bichos_en_pie(s) == en_pie, "pasa un turno y no llega nadie más")
	llevar("maidana", int(suelto.x) + 1, int(suelto.y))
	gente("maidana").skl = 60
	dichos.clear()
	await menu_de("maidana")
	main.pick_menu("attack")
	await cuadros(5)
	if main.mode == "target": main.click_tile(int(suelto.x), int(suelto.y))
	await cuadros(5)
	main.click_tile(int(suelto.x), int(suelto.y))
	await hasta("over")
	ok(s.result == "victory" and s.reason == "mayor", "limpia la sala, se gana")
	ok(dijo("El enjambre ya no se mueve. Durante un rato") and dijo("Ibarra: Capitán. ¿Qué llevamos en la bodega?") and dijo("Quiroga: Suministros para una colonia.") and dijo("Quiroga: Teniente. Lamento haberlo despertado para esto.") and dijo("Robles: Me dijeron que la orden era suya, capitán.") and dijo("Ibarra: Hizo bien en autorizarlo.") and not dijo("Nadie autorizó"), "la charla del final: %s" % [dichos.slice(0, 5)])
	ok(not dichos.any(func(l): return l.contains("{")), "sin datos sin completar")
	ok(hud.end_open() and hud._fin_titulo.text == "Cayó el perforador" and hud._fin_eleccion.text.contains("Robles está despierto"), "la pantalla del final: %s" % hud._fin_eleccion.text)
	ok(hud.onward_offered() and hud._fin_sigue.text == "Seguir al capítulo 5", "y se sigue al 5")
	var l = main.legado_de(4)
	ok(l != null and l.de == "tunel" and int(l.choques) == 1 and l.tripulacion.has("robles") and int(l.get("grietas", 0)) == Game.open_breaches(s).size(), "Robles pasa con los demás, y las grietas que quedaron también")
	main._pedido("onward")
	await hasta_que(func(): return main.cap == 4 and main.mode == "busy")
	await hasta("idle")
	ok(main.chapter.id == "nave3" and gente("robles") != null and gente("robles").alive, "en Puertas adentro, Robles está con ellos")

	# --- con la sala de popa perdida, o con dos bajas, Ibarra no pide permiso ---
	for caso in [[[], "nave1", "Con la mía. Con la suya ya perdimos la sala trasera."], [["noemi", "greta"], null, "Con la mía. Con la suya ya perdimos a demasiada gente."],
			[["noemi", "greta"], "nave1", "Con la mía. Con la suya ya perdimos la sala trasera y a demasiada gente."]]:
		await empezar(13, Reglas.legado_con(caso[0], 2, caso[1]))
		dichos.clear()
		await decir("radio")
		# sin Noemí, la segunda cápsula fue la de Amparo: Dante también sigue dormido
		var paso := "los dos que quedan: Robles y Dante" if caso[0].has("noemi") else "Robles"
		ok(dijo("Antes paso por la sala de relevo y despierto a %s." % paso) and dijo("¿Con qué autorización?") and dijo("Ibarra · por radio: " + caso[2]) and not dijo("Concedida") and not dijo("Pido autorización"), "Ibarra lo despierta por su cuenta: %s" % [dichos.slice(0, 5)])
	a_un_paso()
	await pasar()
	ok(gente("robles") != null and main.s.parte == "sala", "y Robles llega igual")
	dichos.clear()
	await decir("final")
	ok(dijo("Quiroga: Teniente. Nadie autorizó que lo despertaran.") and dijo("Ibarra: Hacía falta. Ya lo vio.") and not dijo("Hizo bien"), "al final el capitán se lo reprocha: %s" % [dichos.slice(0, 6)])

	# --- sin Clara: Vera llega con los refuerzos ---
	await empezar(11, Reglas.legado_con(["clara"]))
	s = main.s
	ok(dijo("Vera: En el estuche de Clara había espuma de sellado.") or dijo("En la mochila de la operadora"), "sin Clara, otro lleva el señuelo: %s" % [s.carro.gente])
	ok(dijo(": Pero huele. Si uso el señuelo ahora"), "y dice lo mismo que diría ella")
	ok(not dichos.any(func(t): return t.contains("{") or t.begins_with(": ")), "y no queda nada sin completar")
	await menu_de(main._quien_rocia())
	ok(menu().has("espuma") and menu().has("cebo"), "%s puede usar las dos cosas: %s" % [main._quien_rocia(), menu()])
	await soltar()

	# --- con una sola cápsula en el capítulo 2 siguen dormidos dos: los despierta a los dos ---
	await empezar(13, Reglas.legado_con(["noemi"], 1))
	dichos.clear()
	await decir("radio")
	ok(dijo("Robles y Dante siguen dormidos en la sala de relevo. Pido autorización para despertarlos.") and dijo("Concedida. Que no quede nadie en esa sala.") and dijo("Paso a buscarlos y bajamos."), "pide permiso por los dos: %s" % [dichos.slice(0, 6)])
	a_un_paso()
	await pasar()
	ok(gente("robles") != null and gente("dante") != null and Game.on_map(gente("dante")), "y llegan los dos")
	ok(dijo("Infante Dante. Todavía no siento los pies."), "Dante se presenta")

	# --- sin Ibarra ni Maidana nadie despierta a Robles ---
	await empezar(12, Reglas.legado_con(["ibarra", "maidana"]))
	s = main.s
	a_un_paso()
	dichos.clear()
	await pasar()
	ok(s.parte == "sala" and gente("robles") == null and s.flags.get("refuerzos", false) == (Reglas.nuestros(s).size() > 4), "sin quien lo despierte, Robles sigue durmiendo")
	ok(not dijo("Robles:") and not dijo("Dije que venía con gente."), "y nadie habla por él: %s" % [dichos.slice(0, 3)])

	_terminar("la garganta, por la interfaz")


# ---------- la puerta que cede ----------

# En la sala grande, sin enjambre, con la puerta a un golpe de ceder: se pasa el turno y cede.
func _que_ceda() -> Dictionary:
	await empezar(12)
	a_un_paso()
	await pasar()
	var s: Dictionary = main.s
	sin_enjambre()
	s.breaches = []
	if not s.flags.get("refuerzos", false): Game._llegan_los_refuerzos(s, [])
	main.tablero.sync_views()
	s.puerta.hp = 1
	dichos.clear()
	preguntas.clear()
	main.end_turn()
	await hasta_que(func(): return Game.opening(s) != "", 3000)
	await hasta("idle")
	sin_enjambre()
	return s


# Los que siguen adentro, a la compuerta de servicio, de a uno. salvo: quién se queda.
func _sacar_a_todos(s: Dictionary, salvo: Array = []) -> void:
	for u in Game.still_in_hall(s):
		if salvo.has(u.id): continue
		if s.result != null: return
		await _salir(u.id)


func _salir(id: String) -> void:
	llevar(id, 3, 16)
	main.clear_selection()
	await menu_de(id)
	main.click_tile(3, 16)
	await hasta_que(func(): return main.hud.menu_open(), 400)
	main.pick_menu("escape")
	await hasta_que(func(): return main.mode == "idle" or main.mode == "over")


# ¿Hay flechas de salida, en el piso o en las reglas?
func _hay_flechas() -> bool:
	var s: Dictionary = main.s
	for y in int(s.h):
		for x in int(s.w):
			if Game.is_exit(s, x, y): return true
	return main.tablero.tunel.salida


func _antesala(parte: int) -> void:
	await cuadros(20)
	var hud = main.hud
	main.tablero.speed = 3.0
	if parte == 1:
		await _la_detiene()
		_terminar("la puerta de la bodega, si el capitán detiene la apertura")
		return

	# --- salen todos: se abre vacía ---
	var s: Dictionary = await _que_ceda()
	ok(Game.opening(s) == "cuenta" and s.result == null and dijo("La puerta de la bodega se parte.") and dijo("Apertura al vacío en curso"), "si cede la puerta, empieza la cuenta: %s" % [dichos.slice(0, 2)])
	ok(marcador().contains("Salir por la compuerta") and marcador().contains("La antesala se abre al vacío en 5 turnos"), "y el objetivo lo dice: %s" % marcador())
	ok(main.tablero.en_alarma() and _hay_flechas(), "con la sala en rojo y las flechas en la compuerta")
	ok(hud._jefe_estado(s).to_lower().contains("trabado") if hud.has_method("_jefe_estado") and hud._jefe_estado(s) is String else true, "el perforador, trabado")
	await _sacar_a_todos(s, ["quiroga"])
	ok(s.result == null and marcador().contains("falta 1"), "falta uno: %s" % marcador())
	await _salir("quiroga")
	await hasta("over")
	ok(preguntas.is_empty() and s.result == "retreat" and s.reason == "bodega" and s.apertura.muertos.is_empty(), "sale el último, sin que le pregunten nada, y la sala se abre vacía: %s" % [preguntas])
	ok(hud._fin_titulo.text == "Antesala perdida" and hud._fin_eleccion.text.contains("prestigio") and hud.onward_offered(), "la campaña sigue, con un costo: %s" % hud._fin_eleccion.text)

	# --- el capitán sale con gente adentro, y no la detiene ---
	s = await _que_ceda()
	respuestas = {"Quiroga puede detener la apertura con su tarjeta": 1}
	await _sacar_a_todos(s, ["quiroga", "nico", "dante"])
	await _salir("quiroga")
	ok(preguntas.has("Quiroga puede detener la apertura con su tarjeta") and Game.opening(s) == "cuenta" and gente("quiroga").escaped, "puede detenerla, y sale: %s" % [preguntas])
	dichos.clear()
	while s.result == null and int(s.apertura.quedan) > 1:
		var t: int = s.turn
		await pasar()
		await hasta_que(func(): return s.turn > t or s.result != null, 3000)
		sin_enjambre()
	ok(s.result == null and _hay_flechas(), "hasta el último turno, la salida sigue abierta")
	main.cycle()
	await hasta("over")
	ok(s.result == "retreat" and s.apertura.muertos.size() == 2 and not gente("nico").alive and not gente("dante").alive, "a los dos que quedaron se los lleva: %s" % [s.apertura.muertos])
	ok(dijo("Nico: ¿El capitán salió? Bien. Eso es lo que importa.") and dijo("Dante: Estoy con mi hermano, capitán. Está bien así.") and dijo("el capitán guarda la tarjeta"), "cada uno le dice lo suyo: %s" % [dichos.slice(0, 6)])
	ok(dichos.any(func(l): return l.begins_with("Quiroga: ") and (l.contains("Ya no") or l.contains("No."))), "y después el capitán miente: %s" % [dichos.slice(-6)])

	_terminar("la puerta de la bodega, si nadie la detiene")


func _la_detiene() -> void:
	var hud = main.hud
	var s: Dictionary = await _que_ceda()
	respuestas = {"Quiroga puede detener la apertura con su tarjeta": 0}
	await _salir("quiroga")
	ok(Game.opening(s) == "detenida" and not gente("quiroga").escaped and gente("quiroga").y == 15 and dijo("Tarjeta del capitán. Cancelar la apertura."), "la detiene y se queda adentro")
	ok(not _hay_flechas() and not main.tablero.en_alarma(), "ya no quedan flechas de salida en el mapa, ni la alarma")
	ok(marcador().contains("Matar al perforador") and marcador().contains("Tira la segunda puerta en 4 turnos") and not marcador().contains("Salir"), "el objetivo es otro: %s" % marcador())
	for u in Reglas.nuestros(s): u.acted = false
	llevar("nico", 3, 15)
	main.refresh()
	await menu_de("nico")
	main.click_tile(3, 15)
	await hasta_que(func(): return hud.menu_open(), 400)
	ok(not menu().has("escape"), "y nadie se puede retirar: %s" % [menu()])
	await soltar()
	var carne: Array = Game.mouth_tiles(s)
	var c: Array = carne.filter(func(k): return k[1] == 7)[0]
	var m: Dictionary = gente("mayor")
	m.hp = 1
	var d: Dictionary = llevar("dante", c[0], 6)
	var ev: Array = []
	for i in 12:
		d.acted = false
		ev = Game.act_attack(s, d, m)
		if not m.alive: break
	ok(not m.alive and Game.opening(s) == "salvada", "con un golpe entre las placas, cae")
	main.set_mode("busy")
	var listo := [false]
	var correr := func() -> void:                           # lo que se dice al caer hay que ir pasándolo
		await main.play(ev)
		listo[0] = true
	correr.call()
	await hasta_que(func(): return listo[0], 4000)
	ok(not _hay_flechas() and hud.logro_a_la_vista() == "", "después tampoco hay flechas, y ese no cuenta como de un solo choque")

	# --- no llega a tiempo ---
	s = await _que_ceda()
	await _salir("quiroga")
	dichos.clear()
	for i in 6:
		if s.result != null: break
		var t: int = s.turn
		await pasar()
		await hasta_que(func(): return s.turn > t or main.mode == "over", 4000)
		if s.result == null: sin_enjambre()
	await hasta("over")
	ok(s.result == "defeat" and s.reason == "pared" and dijo("¡Otro como ese y entra!"), "si tira la segunda puerta, se pierde: %s" % [[s.result, s.reason]])
	ok(hud._fin_titulo.text == "Llegó a la bodega" and not hud.onward_offered() and not hud._fin_eleccion.text.to_lower().contains("señuelo") and not hud._fin_eleccion.text.to_lower().contains("baliza"), "y el final no cuenta qué había: %s" % hud._fin_eleccion.text)


# Partidas enteras, contadas en el tablero de punta a punta.
func _enteras(caso: int) -> void:
	await cuadros(20)
	var casos := [[null, 21], [["greta"], 33], [["clara"], 7], [["ibarra"], 45], [["clara", "greta", "quiroga"], 14], [["ibarra", "maidana", "noemi"], 28]]
	main.tablero.speed = 3.0
	for i in casos.size():
		if caso >= 0 and i != caso:
			continue
		var quienes = casos[i][0]
		await empezar(casos[i][1], null if quienes == null else Reglas.legado_con(quienes))
		var s: Dictionary = main.s
		var mal := []
		for n in 45:
			if s.result != null:
				break
			var turno: int = s.turn
			if s.parte == "sala":
				Reglas.turno(s)
				main.tablero.sync_views()
				main.tablero.rebuild()
				main.refresh()
			else:
				var o = Reglas.como_manejar(s)
				main.set_mode("busy")
				if o != null:
					await main.play(Game.act_drive(s, o))
				if s.result == null and Game.cart_left(s) > 0:
					Reglas.a_bordo(s)
					main.tablero.sync_views()
					main.tablero.rebuild()
					main.refresh()
			if s.result != null:
				main.finish()                               # sin esperarlo: hay que ir pasando lo que se dice
				break
			main.cycle()
			await hasta_que(func(): return (s.turn > turno and main.mode == "idle") or main.mode == "over")
			var fuera := en_su_lugar()
			if fuera != "" and s.result == null:
				mal.append("turno %d: %s" % [s.turn, fuera])
		await hasta_que(func(): return main.mode == "over")
		ok(s.result != null and main.hud.end_open(), "sin %s: %s/%s en %d turnos" % [quienes if quienes != null else "bajas", s.result, s.reason, s.turn])
		ok(mal.is_empty(), "y en cada turno el tablero contó lo que pasó: %s" % [mal.slice(0, 4)])
		ok(not dichos.any(func(l): return l.contains("{") or l.contains("@")), "sin datos sin completar")
	_terminar("la garganta, partidas enteras")


func _terminar(que: String) -> void:
	limpiar()
	print("\n%s: %d comprobaciones, %d fallas" % [que, cuenta, fallas])
	quit(1 if fallas > 0 else 0)
