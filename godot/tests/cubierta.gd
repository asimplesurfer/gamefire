extends "res://tests/exterior.gd"
# La cubierta de carga (Cimbel, capítulo 7) jugada por la interfaz: elegir a los dos que bajan, el hielo
# que se anuncia antes de mover, encender y abrir una cuna, el gancho, las minas, lo que se cuenta
# y el final. Las reglas solas se prueban en helada.gd.
#
#   godot --headless --path godot --fixed-fps 60 --script res://tests/cubierta.gd
#
# Con -- entera[/caso], partidas enteras: las decisiones las toma el jugador automático de
# helada.gd, y todo lo que pasa se cuenta en el tablero (caso: 0 a 3; sin él, todos).

const Frio = preload("res://tests/helada.gd")

var grupo: Array = []                   # a quiénes elegir (vacío: los que propone el juego)
var vistos := {}                        # lo que decía la pantalla de elegir


func limpiar() -> void:
	super()
	if FileAccess.file_exists("user://cimbel.helada.v1.json"):
		DirAccess.remove_absolute("user://cimbel.helada.v1.json")


func _atender(i: int) -> void:
	var hud = main.hud
	if i % 4 == 0 and hud.riders_open() and not hud.pairs_open() and not mirando:
		if vistos.is_empty():
			vistos = {"gente": hud._suben_lista.map(func(u): return str(u.id)), "titulo": hud._suben_titulo.text, "van": hud._suben_van.duplicate(), "textos": _textos(hud._suben)}
		for k in hud._suben_lista.size():                      # primero saca a los que sobran
			var id := str(hud._suben_lista[k].id)
			if not grupo.is_empty() and hud._suben_van.has(id) and not grupo.has(id):
				hud.tocar_pasajero(k)
				return
		for k in hud._suben_lista.size():
			var id := str(hud._suben_lista[k].id)
			if grupo.has(id) and not hud._suben_van.has(id):
				hud.tocar_pasajero(k)
				return
		hud.listos_para_subir()
		return
	super(i)


func empezar(semilla: int, l = null) -> void:
	main.hud.hide_end()
	main.elegir_campania("cimbel", false)
	main.dejar_legado(6, l)
	main.elegir_capitulo(6)
	dichos.clear()
	preguntas.clear()
	vistos.clear()
	main.new_game(semilla)
	await hasta("idle")


# Los que se quedaron en el puente, abajo con el resto.
func sumar(ids: Array) -> void:
	var s: Dictionary = main.s
	for id in ids:
		var u: Dictionary = s.arriba.filter(func(o): return str(o.id) == id)[0]
		s.arriba.erase(u)
		s.units.append(u)
	main.tablero.rebuild()
	main.tablero.sync_views()
	for i in ids.size(): llevar(ids[i], 1, 2 + i)
	main.refresh()


# Antes de elegir se ve el mapa: se lo recorre, se mira a cada enemigo, y de una casilla vacía sale
# el menú que lleva a elegir. De ahí se puede volver al mapa sin perder lo marcado.
func la_vista_previa() -> void:
	var hud = main.hud
	var tab = main.tablero
	mirando = true
	main.hud.hide_end()
	main.elegir_campania("cimbel", false)
	main.dejar_legado(6, Frio.legado_con())
	main.elegir_capitulo(6)
	dichos.clear()
	main.new_game(3)
	await hasta_que(func(): return main.mode == "previa")
	await cuadros(5)
	var s: Dictionary = main.s
	ok(main.mode == "previa" and not hud.telon_open() and not hud.riders_open(), "antes de elegir, el mapa")
	ok(dijo("Bajan dos."), "después de que se dice cuántos bajan")
	ok(hud.toast_open() and hud._aviso_txt.text.contains("Vista previa"), "y se explica: %s" % hud._aviso_txt.text)
	ok(not s.units.any(func(u): return u.team == "player" and tab.a_la_vista(u)), "los nuestros todavía no están")
	ok(tab.hl.move.keys() == [Game.key(2, 4), Game.key(2, 5)], "se ve dónde van a aparecer los dos")
	ok(tab.hl.cursor != null, "hay cursor")
	# el cursor y la cámara se mueven, y un enemigo se puede mirar
	var de: Array = tab.hl.cursor.duplicate()
	for i in 4:
		tecla(KEY_RIGHT)
		await cuadros(2)
	ok(tab.hl.cursor != de, "las flechas mueven el cursor: %s a %s" % [de, tab.hl.cursor])
	var bicho: Dictionary = Game.statues(s).filter(func(u): return tab.a_la_vista(u))[0]
	main.click_tile(int(bicho.x), int(bicho.y))
	await cuadros(5)
	ok(hud.shown != null and is_same(hud.shown, bicho) and main.mode == "previa", "al tocar a un enemigo se ve su ficha, y no hay menú")
	main.cancel()
	await cuadros(3)
	ok(hud.shown == null and main.mode == "previa", "y se cierra")
	tecla(KEY_N)
	await cuadros(3)
	ok(main.mode == "previa" and main.sel == null, "no hay a quién mover")
	# el menú de una casilla vacía
	main.click_tile(6, 5)
	await cuadros(3)
	ok(main.mode == "map" and menu()[0] == "elegir" and str(hud._menu_items[0].texto) == "Seleccionar personajes", "en una casilla vacía, el menú ofrece elegir: %s" % [menu()])
	ok(not ["end", "restart", "title"].any(func(id): return menu().has(id)), "y nada que todavía no se pueda hacer")
	main.cancel()
	await cuadros(3)
	ok(main.mode == "previa" and tab.hl.move != null, "se puede cerrar y seguir mirando")
	main.click_tile(6, 5)
	await cuadros(3)
	main.pick_map("elegir")
	await cuadros(8)
	ok(hud.riders_open() and hud._suben_mapa.visible, "elige, y hay con qué volver al mapa")
	ok(not hud.telon_open(), "con el mapa detrás")
	# se cambia a uno, se vuelve al mapa y sigue marcado
	var otro: int = range(hud._suben_lista.size()).filter(func(k): return not hud._suben_van.has(str(hud._suben_lista[k].id)))[0]
	hud.tocar_pasajero(otro)
	var van: Array = hud._suben_van.duplicate()
	tecla(KEY_ESCAPE)
	await cuadros(8)
	ok(main.mode == "previa" and not hud.riders_open(), "Esc vuelve al mapa")
	tecla(KEY_M)
	await cuadros(3)
	ok(main.mode == "map", "con la tecla del menú también se abre")
	tecla(KEY_ENTER)
	await cuadros(8)
	ok(hud.riders_open() and hud._suben_van == van, "y lo marcado sigue: %s" % [hud._suben_van])
	hud._suben_mapa.pressed.emit()
	await cuadros(8)
	ok(main.mode == "previa", "el botón hace lo mismo que Esc")
	main.seleccionar_personajes()
	await cuadros(8)
	hud.listos_para_subir()
	await cuadros(8)
	ok(hud.telon_open() and main.mode == "busy", "al confirmar vuelve la charla del puente")
	mirando = false
	await hasta("idle")
	ok(Frio.nombres(main.s) == van and not main._en_previa, "y bajan los elegidos: %s" % [Frio.nombres(main.s)])
	ok(main.s.units.filter(func(u): return u.team == "player").all(func(u): return tab.a_la_vista(u)), "ya están en el mapa")


func tecla(k: int) -> void:
	var e := InputEventKey.new()
	e.keycode = k as Key
	e.pressed = true
	main._tecla(e)


func sin_enjambre() -> void:
	Frio.sin_enjambre(main.s)
	main.tablero.sync_views()
	main.refresh()


# Un bicho puesto a mano, con su pieza.
func bicho(cls: String, x: int, y: int, hielo: int = 0) -> Dictionary:
	var u: Dictionary = Frio.bicho(main.s, cls, x, y, hielo)
	main.tablero.sync_views()
	main.tablero.rebuild()
	main.refresh()
	return u


func sin_completar() -> Array:
	return dichos.filter(func(l): return l.contains("{") or l.contains("@"))


func _correr() -> void:
	await cuadros(20)
	var hud = main.hud
	var tab = main.tablero
	var frio = tab.helada

	# --- el título ---
	main.elegir_campania("cimbel", false)
	main.elegir_capitulo(6)
	await cuadros(10)
	ok(main.chapter.id == "helada" and main.cap == 6, "el capítulo 7 se elige en el título")
	ok(hud._btn_cap.filter(func(x): return x.visible).size() == 9, "son nueve capítulos")

	await la_vista_previa()

	# --- quiénes bajan ---
	grupo = ["noemi", "nico"]
	await empezar(3, Frio.legado_con())
	var s: Dictionary = main.s
	ok(vistos.get("titulo") == "¿Quiénes bajan?" and not vistos.gente.has("quiroga") and not vistos.gente.has("ibarra"), "se elige entre los que pueden bajar: %s" % [vistos.get("gente")])
	ok(" ".join(vistos.textos).contains("capitán"), "y de cada uno se sabe qué piensa del capitán")
	ok(Frio.nombres(s).size() == 2 and vistos.van.size() == 2 and grupo.all(func(id): return Frio.nombres(s).has(id)), "bajan los elegidos: %s" % [Frio.nombres(s)])
	ok(dijo("En la sala de relevo no queda nadie. La última cuna la vaciamos nosotros.") and dijo("Hay otro dormitorio."), "es otro lugar, y se dice")
	ok(dijo("Ibarra: Yo tampoco se lo dejo a usted.") and dijo("La radio no llega"), "y por qué el capitán e Ibarra no")
	ok(sin_completar().is_empty(), "sin datos sin completar: %s" % [sin_completar()])
	ok(marcador().contains("Despertar a los dormidos 0/3") and marcador().contains("Todos al montacargas"), "el marcador: %s" % marcador())
	ok(en_su_lugar() == "", "cada pieza en su lugar: %s" % en_su_lugar())
	ok(frio._hielo.size() == Game.statues(s).size() and frio._hielo.size() > 20, "cada congelado con su hielo: %d" % frio._hielo.size())

	# --- el calor se ve antes de mover ---
	sumar(["greta", "maidana"])                              # para probar el resto hace falta más gente
	sin_enjambre()
	var b := bicho("cortador", 5, 4, 5)
	llevar("noemi", 5, 8)
	llevar("greta", 1, 4)
	llevar("maidana", 1, 5)
	llevar("nico", 2, 5)
	await soltar()
	main._ver_el_calor()
	ok(frio.calor.is_empty(), "sin nadie en la mano, el número es el hielo que hay: %s" % [frio.calor.get(b.id)])
	main.click_tile(5, 8)
	await cuadros(20)
	ok(main.mode == "move", "Noemí en la mano: %s" % main.mode)
	main.hover_tile(5, 5) if main.has_method("hover_tile") else null
	main._ver_el_calor(5, 5)
	ok(int(frio.calor[b.id].queda) == 1 and int(b.hielo.n) == 5, "y con ella en la mano, cuánto quedaría: %s" % [frio.calor[b.id]])
	main._ver_el_calor(1, 8)
	ok(int(frio.calor[b.id].queda) == 5, "según la casilla a la que se la lleve: %s" % [frio.calor[b.id]])
	await soltar()

	# --- el turno se termina: el calor le saca hielo ---
	llevar("noemi", 5, 5)
	var hay := [int(b.hielo.n)]
	for n in 6:
		if not b.has("hielo"): break
		await pasar()
		hay.append(int(b.hielo.n) if b.has("hielo") else 0)
	ok(not b.has("hielo") and dijo("Se movió. Ese se movió."), "se queda sin hielo y despierta: %s" % [hay])
	ok(not frio._hielo.has(b.id), "y del tablero también se va el hielo")
	ok(en_su_lugar() == "", "todo en su lugar: %s" % en_su_lugar())
	b.alive = false
	sin_enjambre()
	bicho("perforador", 20, 21, 16)

	# --- encender y abrir la cuna ---
	for u in Frio.nuestros(s): u.acted = false
	var duarte_en: Dictionary = Game.berth_at(s, 9, 2)
	llevar("noemi", 9, 3)
	await menu_de("noemi")
	ok(menu().has("despertar") and str(hud._menu_items).contains("Encender la cuna"), "el menú ofrece encenderla: %s" % [menu()])
	main.pick_menu("despertar")
	await hasta("idle")
	ok(int(duarte_en.fase) == 1 and dijo("La cuna zumba y empieza a gotear."), "se enciende")
	ok(gente("noemi").acted, "y gasta el turno de quien la enciende")
	await pasar()
	dichos.clear()
	await menu_de("noemi")
	ok(str(hud._menu_items).contains("Despertar"), "al turno siguiente se abre: %s" % [menu()])
	main.pick_menu("despertar")
	await hasta("idle")
	ok(gente("duarte") != null and Game.on_map(gente("duarte")) and dijo("Duarte: ¿Llegamos?") and dijo("Noemí: No. Quédese sentado un momento. Mire mi dedo."), "Duarte despierta y habla con quien lo sacó: %s" % [dichos.slice(0, 3)])
	ok(sin_completar().is_empty() and marcador().contains("1/3"), "el marcador lo cuenta: %s" % marcador())
	ok(en_su_lugar() == "", "y tiene su pieza: %s" % en_su_lugar())
	await pasar()
	main.click_tile(gente("duarte").x, gente("duarte").y)
	await cuadros(10)
	ok(main.mode == "move", "mareado, igual camina")
	await soltar()
	await pasar()
	ok(not Game.dizzy(s, gente("duarte")), "y después ya puede con todo")

	# --- el gancho ---
	for u in Frio.nuestros(s): u.acted = false
	llevar("noemi", 5, 5)
	llevar("greta", 1, 4)
	llevar("maidana", 1, 5)
	llevar("nico", 8, 4)
	llevar("duarte", 5, 4)
	tab.rebuild()
	await menu_de("duarte")
	ok(menu().has("traer"), "Duarte puede traer a alguien: %s" % [menu()])
	main.pick_menu("traer")
	await cuadros(20)
	ok(tab.hl.tinte == main.TINTES.traer and tab.hl.targets.has([8, 4]), "la casilla entera de quien puede traer, de su color: %s" % [tab.hl.targets])
	if main.mode == "target":
		main.point_at(8, 4)
		ok(tab.hl.tiro != null and tab.hl.tiro.a == [6, 4], "al señalarlo ya se ve adónde va: %s" % [tab.hl.tiro])
		main.point_at(5, 4)
		ok(tab.hl.tiro == null, "y sobre otra casilla, nada")
		main.click_tile(8, 4)
	await cuadros(20)
	var nota: String = main.hud._pron_nota.text
	ok(main.mode == "forecast" and gente("nico").x == 8 and nota.contains("trae a Nico 2 casillas") and nota.contains("al lado de Duarte") and nota.contains("Conserva su turno"), "antes de traerlo dice qué va a pasar: %s" % nota)
	ok(tab.hl.tiro != null and tab.hl.tiro.de == [8, 4] and tab.hl.tiro.a == [6, 4] and not tab._ensayos.is_empty(), "y muestra el recorrido: %s" % [tab.hl.tiro])
	ok(main.hud._pron_ok.text == "Traer" and main.hud._pron_caras[1].golpe.text == "2 casillas", "con su botón: %s" % main.hud._pron_ok.text)
	main.cancel()
	await cuadros(10)
	ok(main.mode == "menu" and tab.hl.tiro == null and tab._ensayos.is_empty() and gente("nico").x == 8 and not gente("duarte").acted, "volver no hace nada")
	main.pick_menu("traer")
	await cuadros(10)
	if main.mode == "target":
		main.click_tile(8, 4)
	await cuadros(10)
	main._confirmar()
	await hasta("idle")
	ok(tab.hl.tiro == null, "al confirmar se borra el recorrido")
	ok(gente("nico").x == 6 and gente("nico").y == 4 and en_su_lugar() == "", "y lo deja a su lado: %s %s" % [[gente("nico").x, gente("nico").y], en_su_lugar()])

	# --- la habilidad del mosquito, en la ficha ---
	var vuela := bicho("mosquito", 12, 2, 4)
	main.ver_detalle(vuela)
	await cuadros(20)
	ok(hud._det.items.any(func(i): return str(i.que) == "saber:0" and i.nodos[0].habilidad == "pasoLigero"), "la ficha del mosquito muestra Paso ligero")
	hud.close_detail()
	await cuadros(30)
	hud.show_unit(s, vuela)
	ok(hud._habs.get_children().map(func(i): return i.habilidad) == ["pasoLigero"], "y la mini ficha también")
	vuela.alive = false
	tab.sync_views()

	# --- el perforador del borde ---
	var borde := bicho("perforador", 16, 4, 10)
	borde.hp = 33
	ok(main._cumple("hielo:16,4") and not main._cumple("hielo:14,4"), "Duarte lo señala solo si sigue ahí, congelado")
	for u in Frio.nuestros(s): u.acted = false
	llevar("duarte", 14, 4)
	tab.sync_views()
	await menu_de("duarte")
	main.pick_menu("attack")
	await cuadros(20)
	if main.mode == "target":
		main.click_tile(16, 4)
	await cuadros(20)
	ok(main.mode == "forecast" and hud._pron_nota.text.contains("El gancho lo tira por el hueco, y de ahí no vuelve"), "a un perforador al borde de un hueco, avisa que se cae: %s" % hud._pron_nota.text)
	main._confirmar()
	await hasta("idle")
	ok(not borde.alive, "y se cae")
	ok(not main._cumple("hielo:16,4"), "y ya no hay a quién señalar")
	llevar("duarte", 5, 4)

	# --- Amparo y sus cargas ---
	Frio.despertar(s, "amparo", "greta")
	for u in Frio.nuestros(s): u.acted = false
	s.turn += 3
	tab.rebuild()
	tab.sync_views()
	for u in Frio.nuestros(s): llevar(u.id, 1 + Frio.nuestros(s).find(u) % 2, 2 + Frio.nuestros(s).find(u))
	llevar("greta", 5, 6)
	llevar("amparo", 3, 5)
	var centro := bicho("cortador", 6, 5)
	var lado := bicho("cortador", 7, 5)
	centro.hp = 40
	lado.hp = 40
	tab.sync_views()
	var cargas: int = Game.charges_left(gente("amparo"))
	await menu_de("amparo")
	ok(menu().has("bomba"), "Amparo puede lanzar una carga: %s" % [menu()])
	main.pick_menu("bomba")
	await cuadros(20)
	ok(main.mode == "bomba" and tab.hl.move.has(Game.key(6, 5)) and tab.hl.onda != null, "se ve hasta dónde llega, y qué alcanza")
	main.point_at(6, 5)
	ok(tab.hl.onda.golpes.size() == 3 and tab.hl.onda.tiros.any(func(t): return t.id == lado.id and t.a == [9, 5]), "al señalar una casilla, a quiénes y adónde van: %s" % [tab.hl.onda.tiros])
	main.click_tile(6, 5)
	await cuadros(10)
	ok(main.mode == "bomba" and hud._orden_ok.text == "Lanzar la carga" and hud._orden_nota.text.contains("Greta: de") and centro.hp == 40, "tocar una vez la elige, y avisa que alcanza a Greta: %s" % hud._orden_nota.text)
	ok(tab._ensayos.has(lado.id), "y se ve el recorrido")
	main.cancel()
	await cuadros(10)
	ok(main.mode == "menu" and tab.hl.onda == null and Game.charges_left(gente("amparo")) == cargas, "volver no gasta nada")
	main.pick_menu("bomba")
	await cuadros(10)
	main.click_tile(6, 5)
	await cuadros(10)
	hud.confirmar_orden()
	await hasta("idle")
	ok(centro.hp == 25 and lado.hp == 32 and [lado.x, lado.y] == [9, 5] and Game.charges_left(gente("amparo")) == cargas - 1, "estalla: %s" % [[centro.hp, lado.hp, lado.x, lado.y]])
	ok(en_su_lugar() == "", "y el tablero lo sigue: %s" % en_su_lugar())
	sin_enjambre()

	# --- la calefacción del depósito ---
	Frio.despertar(s, "lucio", "nico")
	tab.rebuild()
	tab.sync_views()
	for u in Frio.nuestros(s): u.acted = false
	s.turn += 3
	var helado := bicho("perforador", 9, 14, 40)
	var afuera := bicho("roedor", 3, 5, 12)
	for id in ["noemi", "greta", "nico", "maidana", "duarte", "amparo", "lucio"]:
		llevar(id, 28 + ["noemi", "greta", "nico", "maidana", "duarte", "amparo", "lucio"].find(id) % 4, 16 if ["noemi", "greta", "nico", "maidana"].has(id) else 17)
	frio.congelar()
	dichos.clear()
	llevar("nico", 26, 16)
	await menu_de("nico")
	ok(menu().has("calefaccion"), "al lado del control, se puede encender: %s" % [menu()])
	ok(frio._frente == frio.SIN_CALOR, "el depósito está helado")
	main.pick_menu("calefaccion")
	await hasta_que(func(): return hud.asking())
	ok(hud._preg_txt.text.contains("despierta el que queda") and int(s.heater.on) == 0, "antes pregunta: %s" % hud._preg_txt.text)
	hud.responder(false)
	await hasta_que(func(): return main.mode == "menu")
	ok(helado.has("hielo") and not gente("nico").acted, "y si no, no gasta nada")
	main.pick_menu("calefaccion")
	await hasta_que(func(): return hud.asking())
	hud.responder(true)
	await hasta("idle")
	ok(Game.heater_on(s) and not helado.has("hielo") and afuera.has("hielo"), "se derriten los del depósito, y solo esos")
	ok(frio._frente < 3.0 and not frio._hielo.has(helado.id) and frio._hielo.has(afuera.id), "el hielo se fue de toda la sala: hasta %s, %s, %s" % [frio._frente, frio._hielo.has(helado.id), frio._hielo.has(afuera.id)])
	ok(dijo("Están despertando. Todos. Atrás, a la entrada."), "y se dice: %s" % [dichos])
	ok(en_su_lugar() == "", "cada pieza en su lugar: %s" % en_su_lugar())
	sin_enjambre()

	# --- el final ---
	for u in Frio.nuestros(s): u.acted = false
	var ultimo := bicho("roedor", 8, 14)
	ultimo.hp = 1
	ultimo.def = 0
	for q in [["noemi", 4, 13], ["greta", 5, 13], ["nico", 6, 13], ["duarte", 4, 14], ["amparo", 5, 14], ["lucio", 6, 14], ["maidana", 7, 14]]:
		gente(q[0]).hp = maxi(1, int(gente(q[0]).hp))
		llevar(q[0], q[1], q[2])
	gente("maidana").skl = 90
	await menu_de("nico")
	main.pick_menu("wait")
	await hasta("idle")
	ok(s.result == null and marcador().contains("7/7"), "con todos en el montacargas, pero un bicho despierto, no sube: %s" % marcador())
	dichos.clear()
	await menu_de("maidana")
	main.pick_menu("attack")
	await cuadros(20)
	if main.mode == "target":
		main.click_tile(8, 14)
		await cuadros(20)
	if main.mode == "forecast":
		main._confirmar()
	await hasta_que(func(): return main.mode == "over")
	ok(s.result == "victory" and hud.end_open(), "con todo hecho, termina: %s/%s" % [s.result, s.reason])
	ok(sin_completar().is_empty() and dichos.size() > 4, "la mesa: %s" % [dichos.slice(-6)])
	ok(hud.onward_offered(), "y la campaña sigue: %s" % hud._fin_eleccion.text)
	var l = main.legado_de(7)
	ok(l != null and l.de == "helada" and ["duarte", "amparo", "lucio"].all(func(id): return l.tripulacion.has(id)), "los tres pasan al que sigue: %s" % [l.tripulacion.keys() if l != null else null])
	_terminar("la cubierta")


func _enteras(caso: int) -> void:
	await cuadros(20)
	var casos := [[null, 21, []], [["greta", "nico"], 33, ["maidana", "robles"]], [["quiroga", "clara"], 7, ["greta", "vera"]], [["maidana", "nico", "dante", "robles"], 14, []]]
	main.tablero.speed = 3.0
	for i in casos.size():
		if caso >= 0 and i != caso:
			continue
		grupo = casos[i][2]
		await empezar(casos[i][1], Frio.legado_con({"mueren": casos[i][0] if casos[i][0] != null else []}))
		var s: Dictionary = main.s
		var mal := []
		for n in 90:
			if s.result != null:
				break
			var turno: int = s.turn
			Frio.turno(s)
			main.tablero.sync_views()
			main.tablero.rebuild()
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
		await hasta_que(func(): return main.mode == "over")
		ok(s.result != null and main.hud.end_open(), "sin %s: %s/%s en %d turnos" % [casos[i][0] if casos[i][0] != null else "bajas", s.result, s.reason, s.turn])
		ok(mal.is_empty(), "y en cada turno el tablero contó lo que pasó: %s" % [mal.slice(0, 4)])
		ok(sin_completar().is_empty(), "sin datos sin completar: %s" % [sin_completar()])
	_terminar("la cubierta, partidas enteras")
