extends SceneTree
# La sala de relevo (Cimbel, capítulo 2) jugada por la interfaz: elegir el capítulo en la
# pantalla de título, el diálogo de entrada con la tripulación entera, el marcador, soldar
# un conducto desde el menú, el aviso y el reventón del registro del piso, las cápsulas que
# se abren, el final, y el paso desde el capítulo 1 con lo que dejó (una baja y la sala
# perdida): el botón de seguir, la herencia, los diálogos que cambian y el guardado. Las
# reglas solas se prueban en deshielo.gd.
#
#   godot --headless --path godot --fixed-fps 60 --script res://tests/relevo.gd

const Game = preload("res://src/core/game.gd")
const Data = preload("res://src/data/data.gd")

const ARCHIVOS := ["user://cimbel.avance.v1.json", "user://cimbel.cap1.v1.json", "user://cimbel.cap2.v1.json"]

var main: Node
var fallas := 0
var cuenta := 0
var dichos: Array = []                  # lo que se fue diciendo en los diálogos: "Nombre: texto"


func _initialize() -> void:
	limpiar()
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	RenderingServer.render_loop_enabled = false        # no dibuja: solo importa la lógica. Necesita --fixed-fps 60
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


func _anotar() -> void:
	var hud = main.hud
	if not hud.talking():
		return
	var linea: String = ("%s: " % hud._dlg_nombre.text if hud._dlg_nombre.visible else "") + hud._dlg_txt.text
	if dichos.is_empty() or dichos[dichos.size() - 1] != linea:
		dichos.append(linea)


# espera a que el juego quede en un modo, pasando los diálogos (y anotándolos)
func hasta(modo: String, tope: int = 12000) -> void:
	for i in tope:
		_anotar()
		if main.mode == modo and not main.hud.talking():
			return
		if main.hud.talking() and i % 4 == 0:
			main.hud.avanzar()
		if main.hud.choosing() and i % 4 == 0:
			main.hud.elegir_habilidad()
		await process_frame
	print("no llegó al modo ", modo, " (quedó en ", main.mode, ")")


func hasta_que(que: Callable, tope: int = 6000) -> bool:
	for i in tope:
		_anotar()
		if que.call():
			return true
		if main.hud.talking() and i % 4 == 0:
			main.hud.avanzar()
		await process_frame
	return false


func dijo(parte: String) -> bool:
	return dichos.any(func(l): return l.contains(parte))


func marcador() -> String:
	return " | ".join(main.hud._marcador.filas.map(func(f): return (f.texto + " " + f.get("valor", "")).strip_edges()))


func llevar(id: String, x: int, y: int) -> Dictionary:
	var u: Dictionary = Game.unit_by_id(main.s, id)
	u.x = x
	u.y = y
	main.tablero.sync_views()
	main.refresh()
	return u


func sin_enjambre() -> void:
	for u in main.s.units:
		if u.team == "enemy":
			u.alive = false
	main.tablero.sync_views()
	main.refresh()


func bicho(id: String, cls: String, x: int, y: int, ai: String = "hunt") -> Dictionary:
	var u: Dictionary = Game._make_unit({"id": id, "cls": cls, "team": "enemy", "x": x, "y": y, "ai": ai}, 0)
	main.s.units.append(u)
	main.tablero.sync_views()
	main.refresh()
	return u


func _correr() -> void:
	await cuadros(20)
	var hud = main.hud
	var tab = main.tablero

	# --- el título: la campaña tiene dos capítulos ---
	main.elegir_campania("cimbel", false)
	await cuadros(5)
	ok(main.cap == 0 and main.chapter.id == "nave1", "Cimbel arranca en el capítulo 1 si no se jugó nada")
	ok(hud._fila_caps.visible and hud._btn_cap[0].visible and hud._btn_cap[1].visible and not hud._btn_cap[2].visible, "el título ofrece sus dos capítulos")
	ok(hud._btn_cap[1].text == "2 · Deshielo", "cada ficha dice cuál es: %s" % hud._btn_cap[1].text)
	ok(not hud._titulo_nota.visible, "en el capítulo 1 no hay nada que heredar")
	main._pedido("cap_1")
	await cuadros(5)
	ok(main.cap == 1 and main.chapter.id == "nave2" and main.s.get("kind") == "deshielo", "elegir el capítulo 2 carga la sala de relevo")
	ok(hud._titulo_ante.text == "CAPÍTULO 2" and hud._titulo_sub.text == "Deshielo", "con su título")
	ok(hud._titulo_nota.visible and hud._titulo_nota.text.contains("tripulación entera"), "y avisa que va sin partida anterior: %s" % hud._titulo_nota.text)
	main.elegir_campania("lastre", false)
	await cuadros(5)
	ok(not hud._fila_caps.visible and main.chapter.id == "cap1", "Lastre, con un solo capítulo, no muestra fichas de capítulo")
	main.elegir_campania("cimbel", false)
	main.elegir_capitulo(1)

	# --- la entrada, con la tripulación entera ---
	dichos.clear()
	main.new_game(7)
	await hasta("idle")
	var s: Dictionary = main.s
	ok(s.get("kind") == "deshielo" and s.units.filter(func(u): return u.team == "player").size() == 6, "sin partida anterior entran los seis")
	ok(dijo("Noemí: Entramos seis y salimos seis. Hoy no pido más."), "Noemí hace el recuento")
	ok(dijo("Greta: El casco está cerrado.") and not dijo("La sala está perdida"), "y la sala de popa quedó cerrada")
	ok(dijo("Quiroga: Once semanas.") and dijo("Ibarra: Once semanas con eso pegado a la popa."), "el capitán y el segundo discuten el rumbo")
	ok(dichos.has("Suena la alarma de los conductos.") and dichos.has("Sala de relevo, a oscuras. La tripulación sube a la tarima de deshielo."), "las acotaciones van sin nombre")
	ok(dijo("Quiroga: Entonces no se rompe ninguna. Vienen por las dos puntas: Ibarra, proa. Yo tomo popa.") and dijo("Ibarra: A la orden."), "con el prestigio intacto, el capitán reparte las dos puntas de la sala")
	ok(not dichos.any(func(l): return l.contains("{")), "no queda ningún dato sin completar")
	var m := marcador()
	ok(m.contains("Aguantar el deshielo 8 turnos") and m.contains("Cápsula de Robles 12/12") and m.contains("Cápsula de Dante 12/12"), "el marcador: %s" % m)
	ok(m.contains("o retirarse por la compuerta") and m.contains("Conductos abiertos 5") and not m.contains("registro"), "con la salida y los conductos; del registro todavía no se habla")
	ok(not tab.aviso_racha and not m.contains("Racha"), "acá no hay racha")
	# la sala está a oscuras: la penumbra cubre el mapa y cada cosa que alumbra tiene su luz
	ok(s.get("dark", false) and tab._pen_tam == Vector2(13, 15) and tab._pen_tex != null and tab._pen_nivel == 0.0, "la sala está a oscuras")
	var luces: Array = tab._luces_fijas()
	ok(luces.filter(func(l): return l[3] == tab.PEN_TIBIA).size() == 2 and luces.filter(func(l): return l[3] == tab.PEN_FRIA).size() == 6, "alumbran las dos cápsulas tibias y las tres cunas donde duerme alguien")
	ok(luces.filter(func(l): return l[3] == tab.PEN_ALARMA).size() == 5 and luces.filter(func(l): return l[3] == tab.PEN_SALIDA).size() == 3, "y la boca de cada conducto abierto y la compuerta de salida")
	ok(tab.H.at(6, 14) < 0.5 and tab.H.at(6, 0) > 1.5, "el mamparo de adelante va cortado, para que no tape la última fila")
	ok(s.units.filter(func(u): return u.team == "player").all(func(u): return s.tiles[u.y][u.x] == "T"), "la tripulación arranca en la tarima, alrededor de las cápsulas")
	ok(tab.views.has("capsula1") and tab.views["capsula1"].pieza != null, "y las dos tibias son piezas")

	# la ficha de una cápsula
	var capsula: Dictionary = Game.unit_by_id(s, "capsula1")
	main.click_tile(capsula.x, capsula.y)
	await cuadros(30)
	ok(hud.shown != null and hud.shown.id == "capsula1" and hud._nombre.text == "Cápsula de Robles" and not hud._arma.visible, "al tocar una cápsula sale su ficha, sin arma")
	ok(main.mode == "idle", "y no queda elegida: no es de las que se mueven")
	main.atras()
	await cuadros(10)

	# --- soldar un conducto ---
	sin_enjambre()
	llevar("greta", 3, 2)
	main.click_tile(3, 2)
	await cuadros(20)
	ok(main.mode == "move" and tab.hl.targets != null and tab.hl.targets.has([3, 0]), "con Greta elegida se marca el conducto que alcanza")
	main.click_tile(3, 1)
	await hasta_que(func(): return hud.menu_open())
	var item = hud._menu_items.filter(func(it): return it.id == "seal")
	ok(item.size() == 1 and item[0].texto == "Soldar el conducto", "el menú ofrece soldarlo: %s" % [hud._menu_items.map(func(it): return it.texto)])
	main.pick_menu("seal")
	await hasta_que(func(): return s.tiles[0][3] == "v")
	ok(s.tiles[0][3] == "v" and not s.breaches[0].open, "queda soldado")
	await hasta("idle")
	ok(marcador().contains("Conductos abiertos 4"), "y el marcador lo cuenta")
	ok(tab._luces_fijas().filter(func(l): return l[3] == tab.PEN_ALARMA).size() == 4, "y su boca deja de alumbrar")

	# --- los turnos: salen roedores, avisa el registro, revienta ---
	llevar("greta", 7, 8)                               # de vuelta a la tarima, lejos de las bocas
	tab.sync_views()
	main.end_turn()
	await hasta_que(func(): return s.turn >= 2)
	await hasta("idle")
	var roedores: Array = s.units.filter(func(u): return u.cls == "roedor" and Game.on_map(u))
	ok(roedores.size() == 1 and roedores[0].y == 13 and tab.views.has(roedores[0].id) and tab.views[roedores[0].id].pieza != null, "al final del turno 1 sale un roedor por proa (el conducto de popa quedó soldado), con su pieza")
	ok(s.units.any(func(u): return u.cls == "cortador" and Game.on_map(u) and u.id.contains("_n") and u.y == 1), "y un cortador por el conducto del medio de popa")
	sin_enjambre()
	dichos.clear()
	main.end_turn()
	await hasta_que(func(): return s.turn >= 3)
	await hasta("idle")
	ok(dijo("El registro del piso está vibrando.") and dijo("Greta: No mucho. Puedo soldarlo, pero son dos pasadas."), "al empezar el turno 3 avisan del registro")
	ok(s.flags.get("sawHatch", false) and marcador().contains("El registro revienta en 1 turno"), "y desde ahí el marcador lo cuenta: %s" % marcador())
	sin_enjambre()
	main.end_turn()
	await hasta_que(func(): return s.turn >= 4)
	await hasta("idle")
	ok(marcador().contains("El registro revienta al final de este turno"), "en el turno 4, que revienta al final")
	sin_enjambre()
	main.end_turn()
	await hasta_que(func(): return s.turn >= 5)
	await hasta("idle")
	ok(s.tiles[10][6] == "O" and tab.H.at(6, 10) < -0.4, "el registro reventó: queda el boquete, hundido")
	ok(s.units.any(func(u): return u.cls == "perforador" and Game.on_map(u) and u.ai == "lair"), "y subió el perforador")
	ok(not marcador().contains("registro"), "ya no hay qué avisar")

	# --- se rompe una cápsula ---
	sin_enjambre()
	Game.unit_by_id(s, "capsula2").hp = 1
	bicho("roe1", "roedor", 9, 7, "roe")
	main.end_turn()
	await hasta_que(func(): return not Game.unit_by_id(s, "capsula2").alive)
	await hasta_que(func(): return hud._cartel.visible and hud._cartel_txt.text == "Se rompe la cápsula", 600)
	ok(hud._cartel_txt.text == "Se rompe la cápsula" and hud._cartel_sub.text == "Dante ya no va a despertar", "un roedor rompe la cápsula de Dante, y se avisa")
	await hasta_que(func(): return s.turn >= 6)
	await hasta("idle")
	ok(marcador().contains("Cápsula de Dante rota"), "el marcador la da por rota")
	ok(tab._luces_fijas().filter(func(l): return l[3] == tab.PEN_TIBIA).size() == 1, "y su luz se apaga")
	ok(s.result == null, "con una entera, la sala sigue")

	# --- termina el deshielo ---
	sin_enjambre()
	s.turn = 8
	hud.sync(s)
	ok(marcador().contains("Aguantar el deshielo último turno"), "en el turno 8 es el último")
	bicho("resto", "cortador", 8, 1).spd = 0
	Game.unit_by_id(s, "resto").str = 0
	Game.unit_by_id(s, "resto").hp = 90                 # que aguante: la tripulación ahora lo tiene cerca
	dichos.clear()
	main.end_turn()
	await hasta_que(func(): return s.flags.get("thawed", false))
	await hasta("idle")
	var robles = Game.unit_by_id(s, "robles")
	ok(robles != null and robles.team == "player" and Game.on_map(robles) and robles.x == 4 and robles.y == 7, "Robles sale de su cápsula")
	ok(tab._pen_meta == 1.0 and dichos.has("Termina el ciclo. Se encienden las luces de la sala."), "y se prenden las luces de la sala")
	ok(tab.views.has("robles") and tab.views["robles"].alpha == 1.0 and tab.views["capsula1"].alpha == 0.0, "la cápsula se va y queda su pieza")
	ok(Game.unit_by_id(s, "dante") == null, "Dante no")
	ok(dijo("Robles: Teniente Robles. ¿Quién está al mando?") and dijo("Quiroga: Capitán Quiroga.") and dijo("Robles: A la orden."), "Robles se presenta")
	ok(not dijo("¿Dónde está Nico?"), "y Dante no pregunta nada")
	m = marcador()
	ok(m.contains("Deshielo terminado") and m.contains("Robles despertó") and m.contains("Cápsula de Dante rota") and m.contains("Limpiar la sala queda 1"), "el marcador pasa a limpiar la sala: %s" % m)
	ok(not m.contains("Conductos"), "y de los conductos ya no se habla")
	main.click_tile(4, 7)
	await cuadros(30)
	ok(main.mode == "move" and hud.shown != null and hud.shown.id == "robles" and hud._arma_nombre.text == "Fusil de pulso", "Robles se juega, con su fusil")
	main.atras()
	await cuadros(10)

	# --- el final ---
	Game.unit_by_id(s, "resto").alive = false
	tab.sync_views()
	dichos.clear()
	main.end_turn()
	await hasta("over")
	ok(s.result == "victory" and s.reason == "deshielo", "con la sala limpia se gana")
	ok(dijo("¿Por qué siguen rascando el piso?") and dijo("Quiroga: La bodega. Carga para la colonia."), "y la escena final deja la pregunta: %s" % [dichos])
	ok(hud.end_open() and hud._fin_titulo.text == "Sala asegurada" and hud._fin_antetitulo.text == "CIMBEL · DESHIELO", "la pantalla del final")
	ok(hud._fin_txt.text.contains("solo se abrió una cápsula: Robles. Dante no despertó."), "cuenta quién despertó: %s" % hud._fin_txt.text)
	ok(not hud.onward_offered() and hud._fin_eleccion.text.contains("capítulo 3"), "y que la campaña sigue en un capítulo que todavía no está")
	var l2 = main.legado_de(2)
	ok(l2 != null and l2.caidos.any(func(c): return c.id == "dante" and c.get("dormido", false)) and l2.tripulacion.has("robles"), "lo que queda para después: Robles sigue, Dante no")

	# --- desde el capítulo 1: una baja y la sala perdida ---
	hud.hide_end()
	main.elegir_capitulo(0)
	main.new_game(3)
	await hasta("idle")
	s = main.s
	ok(s.get("kind") == "brecha" and main.legado_de(1) == null, "el capítulo 1, de cero")
	var nico: Dictionary = Game.unit_by_id(s, "nico")
	nico.lvl = 2
	nico.str += 3
	nico.skills.append("vigor")
	Game.unit_by_id(s, "greta").alive = false
	for u in s.units:
		if u.team == "player" and u.alive:
			u.escaped = true
	s.result = "retreat"
	s.reason = "retirada"
	main.finish()
	await hasta("over")
	ok(hud.end_open() and hud._fin_titulo.text == "Sala perdida" and hud.onward_offered(), "al perder la sala de popa se puede seguir")
	ok(hud._fin_sigue.text == "Seguir al capítulo 2", "el botón lo dice")
	var l1 = main.legado_de(1)
	ok(l1 != null and l1.perdida and int(l1.prestigio) == -1 and l1.caidos.size() == 1 and l1.caidos[0].id == "greta", "queda anotado: sin Greta, la sala perdida y el prestigio")
	ok(main.legado_de(2) == null, "y lo que venía después de otra partida se borra")
	dichos.clear()
	main._tecla(_tecla(KEY_ENTER))
	await hasta_que(func(): return main.cap == 1 and main.mode != "over")
	await hasta("idle")
	s = main.s
	ok(main.chapter.id == "nave2" and s.get("kind") == "deshielo", "Enter sigue al capítulo 2")
	ok(Game.unit_by_id(s, "greta") == null and s.units.filter(func(u): return u.team == "player").size() == 5, "Greta no está")
	nico = Game.unit_by_id(s, "nico")
	ok(nico.cls == "relevo" and s.flags.get("relief", false) and s.breaches[2].need == 2, "Nico lleva el soplete, al doble de pasadas")
	ok(nico.lvl == 2 and nico.skills.has("vigor"), "y llega con su nivel y sus habilidades")
	ok(s.units.filter(func(u): return u.team == "enemy").size() == 5, "con la sala de popa perdida, ya hay más enjambre adentro")
	ok(dijo("Entramos seis. Salimos cinco. Greta se quedó ahí adentro."), "el recuento cambia: %s" % [dichos.slice(0, 3)])
	ok(dijo("Maidana: Otro nombre para la lista.") and dijo("Ibarra: La sala está perdida.") and dijo("Maidana: Es la primera sala que cedemos."), "y lo que dicen de la sala")
	ok(dijo("Ibarra: Solos, y con una sala menos."), "Ibarra se lo cobra al capitán")
	ok(dijo("Ibarra: Entonces no se rompe ninguna. Vienen por las dos puntas: yo tomo proa. Capitán, popa es suya.") and dijo("Quiroga: …A sus puestos."), "y con el prestigio caído, las puntas las reparte él")
	ok(dijo("Quiroga: Inicien el relevo.") and not dijo("Greta"[0] + "reta, inicie"), "el capitán ya no le habla a Greta")
	ok(not dichos.any(func(l): return l.begins_with("Greta:")), "ni ella dice nada")

	# --- el guardado del capítulo 2 ---
	main.show_title()
	await cuadros(5)
	ok(hud.continue_offered() and hud._titulo_nota.text.contains("sin Greta") and hud._titulo_nota.text.contains("sala de popa perdida"), "el título ofrece continuar y dice con quiénes: %s" % hud._titulo_nota.text)
	main._pedido("continue")
	await hasta("idle")
	ok(main.s.get("kind") == "deshielo" and main.s.legado.perdida and Game.unit_by_id(main.s, "greta") == null and Game.pods(main.s).size() == 2, "la partida guardada vuelve como estaba")
	main.elegir_campania("lastre", false)
	main.elegir_campania("cimbel", false)
	await cuadros(5)
	ok(main.cap == 1, "al volver a Cimbel, el título va al capítulo con la partida a medias")

	# --- las dos cápsulas rotas: la sala se pierde ---
	main._pedido("continue")
	await hasta("idle")
	s = main.s
	sin_enjambre()
	for id in ["capsula1", "capsula2"]:
		Game.unit_by_id(s, id).hp = 1
	bicho("roe1", "roedor", 3, 7, "roe")
	bicho("roe2", "roedor", 9, 7, "roe")
	main.end_turn()
	await hasta("over")
	ok(s.result == "retreat" and s.reason == "capsulas", "sin cápsulas enteras, la sala se da por perdida")
	ok(hud._fin_titulo.text == "Sala perdida" and hud._fin_txt.text.contains("Las cápsulas se rompieron") and hud._fin_eleccion.text.contains("No despertaron: Robles y Dante."), "y el final lo cuenta: %s" % hud._fin_eleccion.text)
	main._pedido("title")
	await cuadros(5)
	ok(main.mode == "title" and hud.title_open() and not hud.end_open() and not hud.continue_offered(), "y se puede volver al título")

	limpiar()
	main.elegir_campania("lastre", false)
	print("\nla sala de relevo por la interfaz: %d comprobaciones, %d fallas" % [cuenta, fallas])
	quit(1 if fallas > 0 else 0)


func _tecla(codigo: Key) -> InputEventKey:
	var e := InputEventKey.new()
	e.keycode = codigo
	e.pressed = true
	return e
