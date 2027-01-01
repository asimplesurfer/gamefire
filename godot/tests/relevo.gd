extends SceneTree
# La sala de relevo (Cimbel, capítulo 2) jugada por la interfaz: elegir el capítulo en la
# pantalla de título, la charla del pasillo (de retrato a retrato, sin el mapa), la llegada a
# la sala con luz y el apagón, el marcador, soldar un conducto desde el menú, curar una
# cápsula con confirmación, la ficha de detalle, el aviso y el reventón del registro del
# piso, las cápsulas que se abren, el final, y el paso desde el capítulo 1 con lo que dejó
# (una baja y la sala perdida): el botón de seguir, la herencia, los diálogos que cambian y
# el guardado. Y las dos cápsulas rotas: nadie se retira, todos huyen. Las reglas solas se
# prueban en deshielo.gd.
#
#   godot --headless --path godot --fixed-fps 60 --script res://tests/relevo.gd

const Game = preload("res://src/core/game.gd")
const Data = preload("res://src/data/data.gd")

const ARCHIVOS := ["user://cimbel.avance.v1.json", "user://cimbel.cap1.v1.json", "user://cimbel.cap2.v1.json", "user://cimbel.cosecha.v1.json", "user://cimbel.cap3.v1.json"]

var main: Node
var fallas := 0
var cuenta := 0
var dichos: Array = []                  # lo que se fue diciendo en los diálogos: "Nombre: texto"
var preguntas: Array = []               # las decisiones que se fueron pidiendo (sus títulos)
var respuestas := {}                    # título -> qué opción elegir (su lugar); si no figura, la señalada
var ofrecido := {}                      # título -> los textos del panel de esa decisión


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
	if not hud._dlg.visible:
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
			_elegir()
		await process_frame
	print("no llegó al modo ", modo, " (quedó en ", main.mode, ")")


# Contesta lo que el juego pregunta: una habilidad, o una decisión del guion. Anota el
# título y elige la opción señalada, salvo que respuestas diga otra.
func _elegir() -> void:
	var titulo: String = main.hud._elec_titulo.text
	preguntas.append(titulo)
	ofrecido[titulo] = _textos(main.hud._elec_caja)
	main.hud.elegir_habilidad(int(respuestas.get(titulo, -1)))


func hasta_que(que: Callable, tope: int = 6000) -> bool:
	for i in tope:
		_anotar()
		if que.call():
			return true
		if main.hud.talking() and i % 4 == 0:
			main.hud.avanzar()
		if main.hud.choosing() and i % 4 == 0:
			_elegir()
		await process_frame
	return false


# lo mismo, pero sin pasar nada: ni diálogos ni carteles
func hasta_solo(que: Callable, tope: int = 600) -> bool:
	for i in tope:
		_anotar()
		if que.call():
			return true
		await process_frame
	return false


func dijo(parte: String) -> bool:
	return dichos.any(func(l): return l.contains(parte))


# Una partida nueva del capítulo 2 llevada hasta que la tropa despierta, con un solo bicho
# inofensivo en la sala (para que no se dé por asegurada).
func despertar_a_la_tropa(semilla: int) -> void:
	main.elegir_capitulo(1)
	main.new_game(semilla)
	await hasta("idle")
	sin_enjambre()
	main.s.turn = 8
	var resto := bicho("resto", "cortador", 8, 1)
	resto.spd = 0
	resto.str = 0
	resto.hp = 90
	main.end_turn()
	await hasta_que(func(): return main.s.flags.get("thawed", false))
	await hasta("idle")


# Deja a alguien solo y malherido en un rincón, con un bicho al lado que lo remata (lejos
# de la tarima: que al bicho no le quede nadie más a su alcance).
func apartar(id: String, x: int, y: int) -> void:
	var u: Dictionary = Game.unit_by_id(main.s, id)
	u.x = x
	u.y = y
	u.hp = 1
	var verdugo := bicho("verdugo", "cortador", x + 1, y)
	verdugo.str = 30
	verdugo.skl = 60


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
	ok(hud._fila_caps.visible and range(5).all(func(i): return hud._btn_cap[i].visible), "el título ofrece sus cinco capítulos")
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
	# la charla del pasillo va de retrato a retrato: el telón tapa el mapa
	await hasta_que(func(): return hud.talking() and hud._dlg_txt.text.begins_with("Entramos seis"))
	ok(hud.telon_open() and hud._telon_lugar.text == "Pasillo de la sala trasera", "la charla del pasillo va con el telón bajo: %s" % hud._telon_lugar.text)
	ok(hud._telon_caras.any(func(c): return c.visible and c.texture != null) and not hud._dlg_retrato.visible, "con el retrato grande de quien habla, y sin el retrato chico")
	await hasta_que(func(): return hud.talking() and hud._dlg_txt.text.begins_with("Sala de relevo."))
	await cuadros(40)
	ok(not hud.telon_open() and tab._pen_meta == 1.0 and tab.ocultos.has("enemy"), "al llegar a la sala se levanta el telón: hay luz y del enjambre no se ve nada")
	ok(not main.s.units.any(func(u): return u.team == "enemy" and tab.views[u.id].cuerpo.visible), "ninguna pieza del enjambre a la vista")
	await hasta_que(func(): return hud.talking() and hud._dlg_txt.text.begins_with("Iniciado."))
	ok(tab._pen_meta == 1.0, "el deshielo se inicia con la sala prendida")
	ok(preguntas == ["¿Cuánto dura el deshielo?"], "con la tripulación entera, antes de entrar solo se decide cuánto dura el ciclo: %s" % [preguntas])
	ok(dijo("Noemí: Una cosa más, antes de entrar.") and dijo("El ciclo completo. Si despiertan, que despierten enteros.") and hud._dlg_txt.text == "Iniciado. Ocho minutos de deshielo.", "lo explica la médica, y sin tocar nada vale el ciclo completo: %s" % hud._dlg_txt.text)
	ok(not dijo("La situación es desesperada") and main.s.decisiones == {"deshielo": "normal"} and Game.pods(main.s).size() == 2, "del protocolo no se habla: dos cápsulas")
	await hasta_que(func(): return hud.talking() and hud._dlg_txt.text.begins_with("Cortaron la línea"))
	ok(tab._pen_meta == 0.0 and tab.ocultos.is_empty() and main.s.units.any(func(u): return u.team == "enemy" and tab.views[u.id].cuerpo.visible), "después se corta la luz, y ahí aparece el enjambre")
	await hasta("idle")
	var s: Dictionary = main.s
	ok(s.get("kind") == "deshielo" and s.units.filter(func(u): return u.team == "player").size() == 6, "sin partida anterior entran los seis")
	ok(dijo("Noemí: Entramos seis y salimos seis. Hoy no pido más."), "Noemí hace el recuento")
	ok(dijo("Greta: El casco está cerrado.") and not dijo("La sala está perdida"), "y la sala de popa quedó cerrada")
	ok(dijo("Quiroga: Faltan once semanas.") and dijo("Ibarra: Once semanas con eso pegado a la popa."), "el capitán y el segundo discuten el rumbo")
	ok(dichos.has("Suena la alarma de los conductos.") and dichos.has("Sala de relevo. Las luces están encendidas y las cunas, frías. La tripulación sube a la tarima de deshielo."), "las acotaciones van sin nombre")
	ok(dichos.has("Se apagan las luces de la sala. En los mamparos, algo roe los cables.") and dijo("Lejos de la tarima no se ve a qué se le apunta.".substr(1)), "y avisan que lejos de la luz se apunta peor")
	ok(not dijo("autorizo la adrenalina"), "con la médica a bordo, de la adrenalina no se habla")
	ok(dijo("Quiroga: Entonces no se rompe ninguna cápsula. Vienen por las dos puntas: Ibarra, proa. Yo tomo popa.") and dijo("Ibarra: A la orden."), "con el prestigio intacto, el capitán reparte las dos puntas de la sala")
	ok(not dichos.any(func(l): return l.contains("{")), "no queda ningún dato sin completar")
	var m := marcador()
	ok(m.contains("Aguantar el deshielo 8 turnos") and m.contains("Cápsula de Clara 12/12") and m.contains("Cápsula de Dante 12/12"), "el marcador: %s" % m)
	ok(not m.contains("retirarse") and not m.contains("Conductos") and not m.contains("registro"), "solo el objetivo: ni conductos, ni retirada, ni registro")
	ok(not tab.aviso_racha and not m.contains("Racha"), "acá no hay racha")
	# la sala está a oscuras: la penumbra cubre el mapa y cada cosa que alumbra tiene su luz
	ok(s.get("dark", false) and tab._pen_tam == Vector2(17, 19) and tab._pen_tex != null and tab._pen_meta == 0.0, "la sala está a oscuras")
	var luces: Array = tab._luces_fijas()
	ok(luces.filter(func(l): return l[3] == tab.PEN_TIBIA).size() == 2 and luces.filter(func(l): return l[3] == tab.PEN_FRIA).size() == 2, "alumbran las dos cápsulas tibias y la cuna donde duerme Robles")
	ok(luces.filter(func(l): return l[3] == tab.PEN_ALARMA).size() == 9 and luces.filter(func(l): return l[3] == tab.PEN_SALIDA).is_empty(), "y la boca de cada conducto abierto; salida no hay")
	# los mamparos están levantados se mire desde donde se mire, y solo baja el tramo que tapa algo
	var muros := [[8, 18], [0, 9], [8, 0], [16, 9]]           # el del medio de cada lado: sur, oeste, norte y este
	var adentro := [[8, 17], [1, 9], [8, 1], [15, 9]]         # y la casilla de la sala que tiene al lado
	for giro in range(1, 5):
		tab.rotate_step(1)
		var f: int = tab.frente()
		tab.hl.cursor = null
		await cuadros(30)
		ok(muros.all(func(m): return tab.surf(m[0], m[1]) > 1.5), "al girar la cámara (%d) los cuatro mamparos siguen enteros" % f)
		tab.hl.cursor = adentro[f]
		await cuadros(30)
		var bajos := muros.map(func(m): return tab.surf(m[0], m[1]) < 0.5)
		ok(bajos[f] and bajos.count(true) == 1, "con el cursor al pie del que queda adelante, ese tramo baja y los demás no: %s" % [bajos])
		var largo := range(1, 16) if f % 2 == 0 else range(1, 18)
		var enteros := largo.filter(func(n): return tab.surf(n if f % 2 == 0 else muros[f][0], muros[f][1] if f % 2 == 0 else n) > 1.5)
		ok(enteros.size() * 2 > largo.size(), "y el resto del mismo mamparo queda entero, salvo donde tapa a un roedor (%d de %d)" % [enteros.size(), largo.size()])
	tab.hl.cursor = null
	await cuadros(30)
	ok(tab.surf(8, 18) > 1.5, "cuando ya no tapa nada, vuelve a subir")
	ok(tab.frente() == 0, "cuatro giros y la cámara vuelve a donde estaba")
	await cuadros(40)
	ok(s.units.filter(func(u): return u.team == "player").all(func(u): return s.tiles[u.y][u.x] == "T"), "la tripulación arranca en la tarima, alrededor de las cápsulas")
	ok(tab.views.has("capsula1") and tab.views["capsula1"].pieza != null, "y las dos tibias son piezas")

	# la ficha de una cápsula
	var capsula: Dictionary = Game.unit_by_id(s, "capsula1")
	main.click_tile(capsula.x, capsula.y)
	await cuadros(30)
	ok(hud.shown != null and hud.shown.id == "capsula1" and hud._nombre.text == "Cápsula de Clara" and not hud._ficha_ver.visible, "al tocar una cápsula sale su ficha, sin botón de detalle")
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
	ok(not marcador().contains("Conductos"), "y el marcador sigue con el objetivo, nada más")
	ok(tab._luces_fijas().filter(func(l): return l[3] == tab.PEN_ALARMA).size() == 8, "y su boca deja de alumbrar")
	ok(not hud._aviso.visible or not hud._aviso_txt.text.contains("fuera de combate"), "sin carteles arriba")

	# --- lejos de la luz se apunta peor, y el pronóstico lo dice ---
	Game.start_phase(s, "player")
	var lejos := bicho("lejos", "cortador", 7, 2)
	lejos.spd = 0
	llevar("nico", 7, 4)
	main.click_tile(7, 4)
	await cuadros(20)
	main.click_tile(7, 3)
	await hasta_que(func(): return hud.menu_open())
	main.pick_menu("attack")
	await hasta_que(func(): return hud.forecast_open() or main.mode == "target")
	if main.mode == "target":
		main.click_tile(7, 2)
		await hasta_que(func(): return hud.forecast_open())
	ok(hud.forecast_open() and hud._pron_nota.visible and hud._pron_nota.text.contains("Lejos de la luz: −%d de acierto" % Game.gloom_at(s, 7, 3)) and Game.gloom_at(s, 7, 3) == 18, "el pronóstico avisa cuánto resta la oscuridad: %s" % hud._pron_nota.text)
	main.atras()
	await cuadros(10)
	main.atras()
	await cuadros(10)
	main.atras()
	await cuadros(10)
	lejos.alive = false
	llevar("nico", 9, 8)

	# --- curar una cápsula: se ofrece al lado, y antes de hacerlo muestra cuánto ---
	Game.unit_by_id(s, "capsula1").hp = 5
	llevar("noemi", 6, 10)
	main.click_tile(6, 10)
	await cuadros(20)
	ok(main.mode == "move", "Noemí elegida, al lado de la cápsula dañada")
	main.click_tile(6, 10)
	await hasta_que(func(): return hud.menu_open())
	ok(hud._menu_items.any(func(it): return it.id == "heal"), "parada al lado, el menú ofrece curar: %s" % [hud._menu_items.map(func(it): return it.texto)])
	main.pick_menu("heal")
	await hasta_que(func(): return hud.forecast_open())
	ok(hud.forecast_open() and Game.unit_by_id(s, "capsula1").hp == 5, "con un solo objetivo no cura de una: primero muestra el pronóstico")
	ok(hud._pron_ok.text == "Curar" and hud._pron_contra.text == "cura a" and not hud._pron_filas.acierto[1].visible, "con su botón de Curar y sin renglón de acierto: %s" % hud._pron_ok.text)
	var lado: Dictionary = hud._pron_caras[1]
	ok(lado.nombre.text == "Cápsula" and lado.pv.text == "5 → 12" and lado.golpe.text == "+7", "y dice cuánto cura: %s (%s)" % [lado.pv.text, lado.golpe.text])
	main._atacar()
	await hasta_que(func(): return Game.unit_by_id(s, "capsula1").hp == 12)
	await hasta("idle")
	ok(Game.unit_by_id(s, "capsula1").hp == 12 and Game.unit_by_id(s, "noemi").x == 6 and Game.unit_by_id(s, "noemi").y == 10, "al confirmar la cura, y Noemí queda donde estaba")
	ok(is_equal_approx(tab.views["noemi"].x, 6.0) and is_equal_approx(tab.views["noemi"].y, 10.0) and not tab.views["noemi"].held, "su pieza también: apoyada en esa misma casilla")
	llevar("noemi", 8, 10)

	# --- la ficha de detalle: zoom a la pieza y, al lado, quién es ---
	main.click_tile(7, 8)
	await cuadros(20)
	main._pedido("detail")
	await cuadros(40)
	ok(hud.detail_open() and hud.modal_open(), "el botón Ficha abre el detalle del personaje")
	var textos := _textos(hud._det)
	ok(textos.has("Quiroga") and textos.any(func(x): return x.contains("Capitán")) and textos.any(func(x): return x == "Lanza láser"), "con su nombre, su cargo y su arma: %s" % [textos.slice(0, 8)])
	ok(textos.any(func(x): return x.length() > 60) and textos.has("Fuerza") and textos.has("Defensa"), "un poco de su historia y sus números")
	ok(tab.zoom_goal() > 60.0 and tab._libre, "y la cámara se acerca a su pieza")
	await cuadros(60)
	var medio: Vector2 = main.get_viewport().get_visible_rect().size / 2
	ok(en_el_centro("quiroga"), "que queda justo en el medio de la pantalla: %s de %s" % [donde("quiroga"), medio])
	ok(tab._visibles.size() == 1 and tab.plain and not hud._marcador.visible, "sola, sin barras ni marcador")
	main._tecla(_tecla(KEY_N))
	await cuadros(80)
	var otro: String = tab.a_solas
	ok(hud.detail_open() and otro != "quiroga" and not _textos(hud._det).has("Quiroga") and en_el_centro(otro), "con N pasa a la ficha del que sigue, también centrada: %s" % otro)
	main._tecla(_tecla(KEY_LEFT))
	await cuadros(80)
	ok(_textos(hud._det).has("Quiroga") and en_el_centro("quiroga"), "y con la flecha vuelve a la anterior")
	tab.rotate_step(1)
	main.atras()
	await cuadros(40)
	ok(not hud.detail_open() and not tab._libre, "Atrás lo cierra y la cámara vuelve")
	main.atras()
	await cuadros(10)

	# --- los turnos: salen roedores, avisa el registro, revienta ---
	llevar("greta", 9, 10)                              # de vuelta a la tarima, lejos de las bocas
	tab.sync_views()
	dichos.clear()
	main.end_turn()
	# los carteles del medio se quedan hasta que el jugador sigue
	var espero := await hasta_solo(func(): return hud.banner_waiting(), 900)
	ok(espero and hud._cartel.visible and hud._cartel_pie.visible and hud.talking(), "el cartel del turno se queda en pantalla: %s" % hud._cartel_txt.text)
	await cuadros(90)
	ok(hud.banner_waiting() and hud._cartel.visible, "y no se va solo")
	var cual: String = hud._cartel_txt.text
	var paso := await hasta_que(func(): return not hud.banner_waiting() or hud._cartel_txt.text != cual, 3000)
	ok(paso, "se va cuando se lo pasa (Espacio o un toque)")
	await hasta_que(func(): return s.turn >= 2)
	await hasta("idle")
	var roedores: Array = s.units.filter(func(u): return u.cls == "roedor" and Game.on_map(u))
	ok(roedores.size() == 1 and roedores[0].y >= 15 and tab.views.has(roedores[0].id) and tab.views[roedores[0].id].pieza != null, "al final del turno 1 sale un roedor por proa (el conducto de popa quedó soldado), con su pieza")
	ok(s.units.any(func(u): return u.cls == "cortador" and Game.on_map(u) and u.id.contains("_n")), "y un cortador por el conducto del medio de popa")
	ok(dijo("El registro del piso, al fondo de proa, está vibrando.") and dijo("Greta: Cuatro minutos, no más."), "al empezar el turno 2 avisan del registro: %s" % [dichos])
	ok(s.flags.get("sawHatch", false) and not marcador().contains("registro") and objetivo().contains("El registro del piso revienta en 3 turnos"), "y desde ahí la pantalla Objetivo dice cuándo: %s" % objetivo())
	for turno in [3, 4, 5]:
		sin_enjambre()
		main.end_turn()
		await hasta_que(func(): return s.turn >= turno)
		await hasta("idle")
	ok(objetivo().contains("El registro del piso revienta al final de este turno"), "en el turno 5, que revienta al final: %s" % objetivo())
	sin_enjambre()
	main.end_turn()
	await hasta_que(func(): return s.turn >= 6)
	await hasta("idle")
	ok(s.tiles[16][8] == "O" and tab.H.at(8, 16) < -0.4, "el registro reventó: queda el boquete, hundido")
	ok(s.units.any(func(u): return u.cls == "perforador" and Game.on_map(u) and u.ai == "hunt"), "y subió el perforador, que sale a cazar")
	ok(not marcador().contains("registro"), "ya no hay qué avisar")

	# --- se rompe una cápsula ---
	sin_enjambre()
	Game.unit_by_id(s, "capsula2").hp = 1
	bicho("roe1", "roedor", 12, 8, "roe")
	main.end_turn()
	await hasta_que(func(): return not Game.unit_by_id(s, "capsula2").alive)
	await hasta_solo(func(): return hud.banner_waiting() and hud._cartel_txt.text == "Se rompe la cápsula", 900)
	ok(hud._cartel_txt.text == "Se rompe la cápsula" and hud._cartel_sub.text == "Dante muere en pleno deshielo", "un roedor rompe la cápsula de Dante, y se avisa: %s · %s" % [hud._cartel_txt.text, hud._cartel_sub.text])
	await hasta_que(func(): return dijo("Nico: Dante… No."), 1500)
	ok(dijo("Nico: Dante… No. Ni siquiera llegó a abrir los ojos."), "y Nico reacciona: su hermano murió sin despertar: %s" % [dichos.slice(-2)])
	await hasta_que(func(): return dijo("Nico: Usted ordenó despertarlo"), 600)
	ok(dijo("Nico: Usted ordenó despertarlo, capitán. No lo voy a olvidar."), "y se lo reprocha al capitán")
	await hasta_que(func(): return s.turn >= 7)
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
	var clara = Game.unit_by_id(s, "clara")
	ok(clara != null and clara.team == "player" and Game.on_map(clara) and clara.x == 6 and clara.y == 9, "Clara sale de su cápsula")
	ok(tab._pen_meta == 1.0 and dichos.has("Termina el ciclo. La tarima suelta su reserva y la sala vuelve a tener luz."), "y la sala vuelve a tener luz")
	ok(tab.views.has("clara") and tab.views["clara"].alpha == 1.0 and tab.views["capsula1"].alpha == 0.0, "la cápsula se va y queda su pieza")
	ok(Game.unit_by_id(s, "dante") == null, "Dante no")
	ok(dijo("Clara: Clara, operadora de radio. Me dormí con el transmisor encendido. ¿Quién me relevó?") and dijo("Ibarra: Nadie. Hay enjambre a bordo.") and dijo("Clara: Entonces cubro."), "Clara se presenta")
	ok(not dijo("¿Dónde está Nico?"), "y Dante no pregunta nada")
	m = marcador()
	ok(m.contains("Deshielo terminado") and m.contains("Clara despertó") and m.contains("Cápsula de Dante rota") and m.contains("Limpiar la sala queda 1"), "el marcador pasa a limpiar la sala: %s" % m)
	ok(not m.contains("Conductos"), "y de los conductos ya no se habla")
	main.click_tile(6, 9)
	await cuadros(30)
	ok(main.mode == "move" and hud.shown != null and hud.shown.id == "clara" and hud._ficha_ver.visible, "Clara se juega")
	main._tecla(_tecla(KEY_F))
	await cuadros(30)
	ok(hud.detail_open() and _textos(hud._det).has("Pistola láser") and _textos(hud._det).any(func(x): return x.contains("Operadora")), "y con F se ve su ficha: la operadora y su pistola")
	main._tecla(_tecla(KEY_F))
	await cuadros(30)
	ok(hud.detail_open() and hud.inspecting(), "F otra vez recorre sus datos")
	main._tecla(_tecla(KEY_F))
	ok(hud.detail_open() and not hud.inspecting(), "y otra más vuelve a la ficha")
	main.atras()
	await cuadros(30)
	ok(not hud.detail_open(), "Esc la cierra")
	main.atras()
	await cuadros(10)

	# --- el final ---
	Game.unit_by_id(s, "resto").alive = false
	tab.sync_views()
	dichos.clear()
	main.end_turn()
	await hasta_que(func(): return hud._dlg.visible and hud._dlg_txt.text.contains("¿Por qué siguen rascando el piso?"))
	ok(hud.telon_open() and hud._telon_lugar.text == "Sala de relevo", "la charla del final también va de retrato a retrato, sin el mapa: %s · %s" % [hud.telon_open(), hud._telon_lugar.text])
	await hasta("over")
	ok(s.result == "victory" and s.reason == "deshielo", "con la sala limpia se gana")
	ok(dijo("¿Por qué siguen rascando el piso?") and dijo("Quiroga: La bodega. Carga para la colonia."), "y la escena final deja la pregunta: %s" % [dichos])
	ok(not hud.telon_open(), "y el telón se va cuando sale la pantalla del final")
	ok(hud.end_open() and hud._fin_titulo.text == "Sala asegurada" and hud._fin_antetitulo.text == "CIMBEL · DESHIELO", "la pantalla del final")
	ok(hud._fin_txt.text.contains("no todas las cápsulas llegaron a abrirse. Despertó Clara. Dante murió en la suya") and hud._fin_eleccion.text.contains("Murió en su cápsula: Dante."), "cuenta quién despertó y quién no: %s · %s" % [hud._fin_txt.text, hud._fin_eleccion.text])
	ok(hud.onward_offered() and hud._fin_sigue.text == "Seguir al capítulo 3" and not hud._fin_eleccion.text.contains("todavía no está hecho"), "y ofrece seguir al capítulo 3: %s" % hud._fin_sigue.text)
	ok(dijo("Nico: Mi hermano se embarcó para no dejarme solo. Y murió en esta sala, por una orden.") and dijo("Quiroga: La orden fue mía."), "en la escena final Nico pide cuentas por su hermano")
	ok(hud._fin_eleccion.text.contains("Nico no le perdona al capitán la muerte de su hermano"), "y el final anota lo que le costó al capitán: %s" % hud._fin_eleccion.text)
	var l2 = main.legado_de(2)
	ok(l2 != null and Game.loyalty_by("nico", l2.lealtad) < 0, "la lealtad de Nico queda quebrada para el resto de la campaña: %s" % [l2.lealtad if l2 != null else null])
	ok(l2 != null and l2.caidos.any(func(c): return c.id == "dante" and not c.get("dormido", false)) and l2.caidos.size() == 1 and l2.tripulacion.has("clara") and not l2.tripulacion.has("robles"), "lo que queda para después: Clara sigue, Dante es una baja definitiva y los de las cunas frías no faltan")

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
	ok(nico.cls == "relevo" and s.flags.get("relief", false) and s.breaches[2].need == 4 and s.breaches[0].need == 2, "Nico lleva el soplete, al doble de pasadas")
	ok(nico.lvl == 2 and nico.skills.has("vigor"), "y llega con su nivel y sus habilidades")
	ok(s.units.filter(func(u): return u.team == "enemy").size() == 5, "con la sala de popa perdida, ya hay más enjambre adentro")
	ok(dijo("Entramos seis. Salimos cinco. Greta se quedó ahí adentro."), "el recuento cambia: %s" % [dichos.slice(0, 3)])
	ok(dijo("Maidana: Otro nombre para la lista.") and dijo("Ibarra: La sala está perdida.") and dijo("Maidana: Es la primera sala que cedemos."), "y lo que dicen de la sala")
	ok(dijo("Ibarra: Solos, y con una sala menos."), "Ibarra se lo cobra al capitán")
	ok(dijo("Ibarra: Entonces no se rompe ninguna cápsula. Vienen por las dos puntas: yo tomo proa. Capitán, popa es suya.") and dijo("Quiroga: …A sus puestos."), "y con el prestigio caído, las puntas las reparte él")
	ok(dijo("Quiroga: Inicien el relevo.") and not dijo("Greta"[0] + "reta, inicie"), "el capitán ya no le habla a Greta")
	ok(not dichos.any(func(l): return l.begins_with("Greta:")), "ni ella dice nada")

	# --- el guardado del capítulo 2 ---
	main.show_title()
	await cuadros(5)
	ok(hud.continue_offered() and hud._titulo_nota.text.contains("sin Greta") and hud._titulo_nota.text.contains("sala trasera perdida"), "el título ofrece continuar y dice con quiénes: %s" % hud._titulo_nota.text)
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
	bicho("roe1", "roedor", 4, 8, "roe")
	bicho("roe2", "roedor", 12, 8, "roe")
	dichos.clear()
	main.end_turn()
	await hasta("over")
	ok(s.result == "retreat" and s.reason == "capsulas", "sin cápsulas enteras, la sala se da por perdida")
	ok(dijo("Las dos cápsulas están rotas.") and dijo("Quiroga: Fuera todos. Sellen la puerta por fuera."), "nadie ordena la retirada antes: cuando se rompe la segunda, salen todos: %s" % [dichos])
	ok(dijo("Nico: Dante… No. Ni siquiera llegó a abrir los ojos."), "Nico reacciona cuando se rompe la cápsula de su hermano")
	ok(dijo("En las cunas frías todavía hay un dormido.") and dijo("Quiroga: Entonces vamos a volver. Hoy no."), "y queda dicho que los de las cunas frías siguen adentro")
	ok(s.units.filter(func(u): return u.team == "player" and u.alive).all(func(u): return u.escaped and tab.views[u.id].alpha == 0.0), "y las piezas de quienes seguían en pie se van del tablero")
	ok(hud._fin_titulo.text == "Sala perdida" and hud._fin_txt.text.contains("Las cápsulas se rompieron") and hud._fin_txt.text.contains("La campaña sigue") and hud._fin_eleccion.text.contains("Murieron en sus cápsulas: Clara y Dante."), "y el final lo cuenta: %s" % hud._fin_eleccion.text)
	ok(hud._fin_eleccion.text.contains("pierde prestigio") and hud._fin_eleccion.text.contains("Robles sigue dormido en ") and hud._fin_eleccion.text.contains("habrá que volver"), "con lo que cuesta y lo que queda pendiente: %s" % hud._fin_eleccion.text)
	var l3 = main.legado_de(2)
	ok(l3 != null and l3.caidos.filter(func(c): return c.get("dormido", false)).map(func(c): return c.id) == ["robles"] and l3.caidos.any(func(c): return c.id == "dante" and not c.get("dormido", false)), "el legado: Clara y Dante muertos, Robles dormido en la sala perdida")
	main._pedido("title")
	await cuadros(5)
	ok(main.mode == "title" and hud.title_open() and not hud.end_open() and not hud.continue_offered(), "y se puede volver al título")

	# --- «Volver al título» desde el menú del mapa: la partida queda guardada ---
	main.elegir_capitulo(1)
	main.new_game(5)
	await hasta("idle")
	main.click_tile(2, 6)                                # una casilla vacía
	await hasta_que(func(): return hud.menu_open())
	ok(hud._menu_items.any(func(it): return it.id == "title" and it.texto == "Volver al título"), "el menú del mapa ofrece volver al título: %s" % [hud._menu_items.map(func(it): return it.texto)])
	ok(main.mode == "map", "(el menú del mapa)")
	main.pick_map("title")
	await hasta_solo(func(): return hud.asking(), 300)
	ok(hud.asking() and main.mode != "title" and hud._preg_txt.text.contains("queda guardada"), "y antes pregunta: %s" % hud._preg_txt.text)
	hud.responder(true)
	await cuadros(20)
	ok(main.mode == "title" and hud.title_open() and hud.continue_offered(), "al aceptar va al título, con la partida guardada para continuar")

	# --- los hermanos: Dante cae ya despierto, y Nico reacciona ---
	await despertar_a_la_tropa(9)
	s = main.s
	var dante = Game.unit_by_id(s, "dante")
	ok(dante != null and Game.on_map(dante) and Game.on_map(Game.unit_by_id(s, "nico")), "Dante despierta, con Nico en la sala")
	apartar("dante", 2, 17)
	dichos.clear()
	main.end_turn()
	await hasta_que(func(): return dijo("Nico: Usted ordenó despertarlo"), 4000)
	ok(not dante.alive and dijo("Dante: Mi hermano… ¿dónde está mi hermano?"), "Dante cae y pregunta por su hermano: %s" % [dichos])
	ok(dijo("Nico: Aquí, Dante. Estoy aquí… Estoy aquí."), "y Nico le contesta")
	ok(dichos.find("Nico: Aquí, Dante. Estoy aquí… Estoy aquí.") == dichos.find("Dante: Mi hermano… ¿dónde está mi hermano?") + 1, "justo después de su última línea")
	ok(dijo("Nico: Usted ordenó despertarlo, capitán. No lo voy a olvidar."), "y se lo reprocha al capitán")
	await hasta("idle")
	ok(Game.loyalty(s, Game.unit_by_id(s, "nico")) == -3, "Nico deja de ser leal al capitán: %s" % [Game.legado(s).lealtad])
	# sin Nico en la sala, nadie dice nada
	Game.unit_by_id(s, "nico").alive = false
	tab.sync_views()
	dichos.clear()
	await main._duelo("dante", "cae")
	await main._duelo("dante", "capsula")
	_anotar()
	ok(dichos.is_empty() and not hud.talking(), "si Nico ya no está, nadie reacciona")
	await main._duelo("clara", "cae")
	ok(not hud.talking(), "y por Clara no reacciona nadie: no conoce a esta tripulación")

	# --- y al revés: Nico cae con Dante despierto ---
	await despertar_a_la_tropa(11)
	s = main.s
	apartar("nico", 2, 17)
	dichos.clear()
	main.end_turn()
	await hasta_que(func(): return dijo("Dante: Era un grumete"), 4000)
	ok(not Game.unit_by_id(s, "nico").alive and dijo("Nico: Que Dante sepa… que no me escondí."), "Nico cae: %s" % [dichos])
	ok(dijo("Dante: Lo sé, Nico. Lo sé.") and dichos.find("Dante: Lo sé, Nico. Lo sé.") == dichos.find("Nico: Que Dante sepa… que no me escondí.") + 1, "y Dante le contesta")
	ok(dijo("Dante: Era un grumete, capitán. Y usted lo puso en la primera línea."), "y se lo reprocha al capitán")
	await hasta("idle")
	# sin el capitán en la sala no hay a quién reprochárselo
	Game.unit_by_id(s, "quiroga").alive = false
	tab.sync_views()
	dichos.clear()
	main._duelo("nico", "cae")
	await hasta_que(func(): return dijo("Dante: Lo sé, Nico."), 1500)
	await hasta("idle")
	ok(dijo("Dante: Lo sé, Nico. Lo sé.") and not dijo("Era un grumete"), "sin el capitán en la sala, Dante llora a su hermano y no reprocha nada: %s" % [dichos])
	Game.unit_by_id(s, "quiroga").alive = true
	tab.sync_views()
	# la sala se asegura igual: el final cuenta lo que le costó al capitán
	sin_enjambre()
	dichos.clear()
	main.end_turn()
	await hasta("over")
	ok(s.result == "victory" and dijo("Dante: Mi hermano entró a pelear con una espada y una orden. Quiero saber quién dio la orden.") and dijo("Quiroga: Yo."), "en la escena final Dante pide cuentas: %s" % [dichos])
	ok(hud._fin_eleccion.text.contains("Dante no le perdona al capitán la muerte de su hermano"), "y el final lo anota: %s" % hud._fin_eleccion.text)
	var l4 = main.legado_de(2)
	ok(l4 != null and Game.loyalty_by("dante", l4.lealtad) == -3 and l4.tripulacion.has("dante") and not l4.tripulacion.has("nico"), "queda para el resto de la campaña: %s" % [l4.lealtad if l4 != null else null])

	await _decisiones()
	await _sin_greta()

	limpiar()
	main.elegir_campania("lastre", false)
	print("\nla sala de relevo por la interfaz: %d comprobaciones, %d fallas" % [cuenta, fallas])
	quit(1 if fallas > 0 else 0)


# Lo que deja la sala de popa asegurada, sin los que se nombran.
func legado_sin(ids: Array) -> Dictionary:
	var s1: Dictionary = Game.create_game(Data.chapter("chapter_nave1"), 3)
	for id in ids:
		Game._kill(s1, Game.unit_by_id(s1, id), [], "combat")
	s1.result = "victory"
	return Game.legado(s1)


# Con dos bajas en popa, la situación es desesperada: se puede saltar el protocolo. Tres
# cápsulas y el ciclo cortado, elegidos en la pantalla; y después, Clara en el tablero.
func _decisiones() -> void:
	var hud = main.hud
	var tab = main.tablero
	limpiar()
	main.elegir_campania("cimbel", false)
	main.dejar_legado(1, legado_sin(["ibarra", "maidana"]))
	main.elegir_capitulo(1)
	dichos.clear()
	preguntas.clear()
	respuestas = {}
	main.new_game(11)
	await hasta_solo(func(): _pasar_charla(); return hud.choosing(), 6000)
	ok(hud.choosing() and hud._elec_titulo.text == "¿Cuántas cápsulas se despiertan?" and hud.telon_open(), "con dos bajas, en el pasillo se pregunta cuántas cápsulas: %s" % hud._elec_titulo.text)
	ok(dijo("La situación es desesperada.") and dijo("Quizás haya que saltárselo.") and dijo("Mejor asegurar una que perder las dos") and dijo("una sola cápsula entibia menos la sala"), "y antes alguien lo plantea: %s" % [dichos.slice(-3)])
	var opciones := _textos(hud._elec_caja)
	ok(hud._elec_caja.get_child_count() == 3 and hud._elec_i == 1 and opciones.has("Una sola: Clara") and opciones.has("Dos: el protocolo") and opciones.has("Tres: saltarse el protocolo"), "tres opciones, con el protocolo señalado: %s" % [opciones])
	ok(hud._elec_nota.visible and hud._elec_nota.text.contains("quien duerme adentro muere"), "y la nota dice lo que se juega")
	ok(Game.pods(main.s).size() == 2, "hasta que se elige, la sala sigue como manda el protocolo")
	hud.mover_eleccion(1)
	ok(hud._elec_i == 2, "con las flechas se cambia de opción")
	hud.elegir_habilidad()
	await hasta_solo(func(): _pasar_charla(); return hud.choosing() and hud._elec_titulo.text == "¿Cuánto dura el deshielo?", 6000)
	ok(Game.pods(main.s).size() == 3 and main.s.decisiones.get("capsulas") == 3 and tab.views.has("capsula3") and tab.views["capsula3"].alpha > 0.5, "elegidas tres, la cápsula de Robles ya está en la tarima")
	ok(dijo("Quiroga: Tres. Que traigan también la cápsula del teniente.") and not dijo("El protocolo se cumple"), "y el capitán lo ordena: %s" % [dichos.slice(-3)])
	ok(hud._elec_caja.get_child_count() == 2 and hud._elec_i == 0 and _textos(hud._elec_caja).has("Ciclo cortado: 5 turnos"), "después, cuánto dura el ciclo: el completo señalado")
	hud.elegir_habilidad(1)
	await cuadros(3)
	await hasta("idle")
	ok(main.s.decisiones == {"capsulas": 3, "deshielo": "corto"} and int(main.s.thaw.turns) == 5, "queda decidido: %s" % [main.s.decisiones])
	ok(dijo("Que se corte el ciclo. Los necesito despiertos, no perfectos.") and dijo("Noemí: Queda anotado que lo advertí."), "el ciclo cortado se ordena, y la médica deja constancia")
	ok(dijo("Greta, inicie el relevo. Cápsulas uno, dos y tres.") and dijo("Iniciado. Cinco minutos de deshielo.") and not dijo("¿Solo dos?"), "al llegar, el relevo se inicia con lo decidido: %s" % [dichos.filter(func(l): return l.contains("relevo") or l.contains("Iniciado"))])
	ok(marcador().contains("Cápsula de Robles") and marcador().contains("5 turnos"), "el marcador cuenta las tres cápsulas y los cinco turnos: %s" % marcador())
	ok(main.s.tiles[8][8] == "P" and main.s.tiles[3][5] == "K" and Game.unit_by_id(main.s, "maidana") == null, "el tercer muelle, en la tarima; la cuna de Robles, vacía")
	var guardada = main.load_save()
	ok(guardada != null and guardada.decisiones == {"capsulas": 3, "deshielo": "corto"} and Game.pods(guardada).size() == 3 and int(guardada.thaw.turns) == 5, "y la partida guardada lo recuerda")
	# una partida de cuando el registro estaba pegado al mamparo (8, 17): al abrirla se acomoda
	var de_antes: Dictionary = guardada.duplicate(true)
	de_antes.tiles[16][8] = "i"
	de_antes.tiles[17][8] = "O"
	de_antes.breaches[9].y = 17
	Game.unit_by_id(de_antes, "greta").merge({"x": 8, "y": 16}, true)
	de_antes = main._al_dia(de_antes)
	var g1: Dictionary = Game.unit_by_id(de_antes, "greta")
	ok(de_antes.tiles[16][8] == "O" and de_antes.tiles[17][8] == "i" and de_antes.breaches[9].y == 16 and [g1.x, g1.y] == [8, 17], "una partida guardada con el registro en su lugar de antes lo pasa al nuevo, y nadie queda en el boquete")
	ok(main._al_dia(guardada.duplicate(true)) == guardada, "y una de ahora queda como estaba")

	# con el ciclo cortado el registro no llega a reventar: nadie avisa de nada
	dichos.clear()
	sin_enjambre()
	main.end_turn()
	await hasta_que(func(): return main.s.turn >= 2)
	await hasta("idle")
	ok(not dijo("registro del piso") and not dijo("Vino de abajo") and not marcador().contains("registro") and not main.s.flags.get("sawHatch", false), "en el turno 2 nadie avisa del registro: %s" % [dichos])

	# la adrenalina no está autorizada (hay médica): lo de la cápsula se prueba más abajo
	# el despertar: salen los tres, a medias
	sin_enjambre()
	for b in main.s.breaches:
		b.open = false
	main.s.turn = 5
	var resto := bicho("resto", "cortador", 8, 1)
	resto.spd = 0
	resto.str = 0
	resto.hp = 90
	dichos.clear()
	main.end_turn()
	await hasta_que(func(): return main.s.flags.get("thawed", false))
	await hasta("idle")
	var cl = Game.unit_by_id(main.s, "clara")
	ok(cl != null and Game.on_map(cl) and cl.cls == "operadora" and cl.get("debil", false) and tab.views.has("clara") and tab.views["clara"].pieza != null, "Clara sale de su cápsula, con su pieza")
	ok(dijo("Clara: Clara, operadora de radio.") and dijo("Llevo el proyector de campo"), "se presenta y dice lo que trae: %s" % [dichos.filter(func(l): return l.begins_with("Clara"))])
	ok(dijo("Me pesan los brazos.") and dijo("Noemí: Menos de lo que debía. Lo que le falta ya no vuelve."), "y el ciclo cortado se nota al despertar")
	ok(Game.unit_by_id(main.s, "robles").maxhp == 18 and Game.unit_by_id(main.s, "robles").get("debil", false), "Robles, con una cuarta parte menos")

	# la ficha de detalle de Clara: de apoyo, y a medias
	llevar("clara", 8, 12)
	llevar("noemi", 8, 14)
	main.ver_detalle(cl)
	await cuadros(40)
	var textos := _textos(hud._det)
	ok(hud.detail_open() and textos.has("Clara") and textos.any(func(x): return x.contains("Operadora de radio")) and textos.any(func(x): return x.contains("burbuja láser o señuelo, a 5 casillas")), "su ficha dice que es de apoyo: %s" % [textos.slice(0, 10)])
	ok(textos.any(func(x): return x.contains("despertó antes de tiempo")), "y que despertó de un ciclo cortado")
	main.atras()
	await cuadros(40)

	# la burbuja, desde el menú
	main.click_tile(8, 12)
	await cuadros(20)
	main.click_tile(8, 12)
	await hasta_que(func(): return hud.menu_open())
	var ids: Array = hud._menu_items.map(func(it): return it.id)
	ok(ids.has("burb") and ids.has("cebo") and not ids.has("heal"), "el menú de Clara ofrece la burbuja y el señuelo, y no curar: %s" % [hud._menu_items.map(func(it): return it.texto)])
	main.pick_menu("burb")
	await cuadros(10)
	ok(main.mode == "target" and main.targets.size() >= 3 and main.targets.any(func(t): return t.unit.id == "noemi"), "primero deja ver a quién llega: %d a su alcance" % main.targets.size())
	main.click_tile(8, 14)
	await hasta_que(func(): return hud.forecast_open())
	ok(hud._pron_ok.text == "Cubrir" and hud._pron_contra.text == "cubre a" and hud._pron_nota.text.contains("el próximo ataque no le hace nada") and not Game.unit_by_id(main.s, "noemi").has("burbuja"), "y antes de ponerla dice lo que hace: %s" % hud._pron_nota.text)
	main._confirmar()
	await hasta_que(func(): return int(Game.unit_by_id(main.s, "noemi").get("burbuja", 0)) == 1)
	await hasta("idle")
	ok(tab.views["noemi"].get("burb", 0.0) == 1.0 and tab.views["noemi"].has("n_burb") and main.sonido.cuenta.get("burbuja", 0) >= 1, "la burbuja queda a la vista sobre Noemí, con su sonido")
	ok(cl.acted and cl.xp == Game.XP_APOYO, "Clara ya actuó, y sumó experiencia")
	# un bicho la ataca: pierde el golpe, y la burbuja se rompe
	var bi := bicho("torpe", "cortador", 8, 15)
	bi.skl = 60
	bi.mov = 0                                  # no se mueve: solo le llega a Noemí
	var vida: int = Game.unit_by_id(main.s, "noemi").hp
	main.end_turn()
	await hasta_que(func(): return main.s.turn >= 7)
	await hasta("idle")
	ok(Game.unit_by_id(main.s, "noemi").hp == vida and not Game.unit_by_id(main.s, "noemi").has("burbuja") and tab.views["noemi"].get("burb", 0.0) == 0.0, "el ataque no le hace nada y la burbuja se gasta")
	ok(main.sonido.cuenta.get("burbuja_rota", 0) >= 1, "con su sonido")

	# el señuelo, desde el menú
	bi.alive = false
	tab.sync_views()
	llevar("clara", 8, 12)
	var ro: Dictionary = llevar("robles", 10, 13)
	main.click_tile(8, 12)
	await cuadros(20)
	main.click_tile(8, 12)
	await hasta_que(func(): return hud.menu_open())
	main.pick_menu("cebo")
	await cuadros(10)
	main.click_tile(10, 13)
	await hasta_que(func(): return hud.forecast_open())
	ok(hud._pron_ok.text == "Rociar" and hud._pron_nota.text.contains("todo bicho con Robles a su alcance ataca a Robles"), "el señuelo también se confirma: %s" % hud._pron_nota.text)
	main._confirmar()
	await hasta_que(func(): return ro.get("senuelo", false))
	await hasta("idle")
	ok(tab.views["robles"].get("cebo", 0.0) == 1.0 and main.sonido.cuenta.get("senuelo", 0) >= 1, "queda marcado en el piso, bajo Robles")
	main.ver_detalle(ro)
	await cuadros(40)
	ok(_textos(hud._det).any(func(x): return x.contains("atrae los ataques")), "y su ficha lo dice")
	main.atras()
	await cuadros(40)
	main.end_turn()
	await hasta_que(func(): return main.s.turn >= 8)
	await hasta("idle")
	ok(not ro.has("senuelo") and tab.views["robles"].get("cebo", 0.0) == 0.0, "al turno siguiente se fue")
	# el final: Clara usó el señuelo y lo dice
	dichos.clear()
	sin_enjambre()
	main.end_turn()
	await hasta("over")
	ok(main.s.result == "victory" and dijo("Clara: Rocié a uno de los nuestros con el aerosol de la carga") and dijo("Clara: Las radios no dejan de responder solas, capitán."), "en la escena final Clara pregunta por el aerosol y por la radio: %s" % [dichos])
	ok(dijo("Greta: Las cápsulas ya están frías") and dijo("Quiroga: La bodega. Carga para la colonia."), "y Greta, por el piso")
	ok(hud._fin_txt.text.contains("Clara, Dante y Robles ya están en pie") and hud._fin_eleccion.text.contains("El ciclo se cortó antes de tiempo: Clara, Dante y Robles quedan con una cuarta parte menos"), "el final cuenta a los tres, y lo que costó: %s · %s" % [hud._fin_txt.text, hud._fin_eleccion.text])
	var l = main.legado_de(2)
	ok(l != null and l.tripulacion.has("clara") and l.tripulacion.clara.get("debil", false) and l.tripulacion.robles.get("debil", false), "y queda para el resto de la campaña")


# Hay cosas que solo percibe cierto personaje: sin Greta, del registro nadie avisa; se oye
# un ruido que viene de abajo y nada más. Tampoco pregunta nadie, al final, por el piso.
# Y sin médica: la adrenalina, que también sostiene una cápsula; y una sola cápsula.
func _sin_greta() -> void:
	var hud = main.hud
	var tab = main.tablero
	limpiar()
	main.elegir_campania("cimbel", false)
	main.dejar_legado(1, legado_sin(["greta", "noemi"]))
	main.elegir_capitulo(1)
	dichos.clear()
	preguntas.clear()
	respuestas = {"¿Cuántas cápsulas se despiertan?": 0}
	main.new_game(13)
	await hasta("idle")
	ok(preguntas == ["¿Cuántas cápsulas se despiertan?", "¿Cuánto dura el deshielo?"], "las dos decisiones: %s" % [preguntas])
	ok(dijo("Sin médica, nadie puede sostener una cápsula que se rompe.") and not dijo("Noemí:"), "sin médica, lo del ciclo cortado lo plantea otro")
	ok(dijo("Ibarra: La operadora de radio. Tal vez ella sí consiga que alguien nos escuche."), "Ibarra espera que la operadora consiga que alguien escuche")
	var opciones: Array = ofrecido.get("¿Cuántas cápsulas se despiertan?", [])
	ok(opciones.has("Una sola: Clara") and opciones.any(func(o): return str(o).contains("salen menos roedores")), "y la pregunta ofrece primero a Clara, y avisa que con una sola viene menos enjambre: %s" % [opciones])
	ok(dijo("Quiroga: Una sola: la operadora de radio. Los demás siguen en sus cunas.") and dijo("Nico: ¿Mi hermano se queda dormido?") and dijo("Cápsula uno: la operadora de radio.") and dijo("En el cuaderno de Noemí hay una persona más que en la lista de a bordo, capitán.") and opciones.any(func(o): return str(o).contains("Clara y Amparo, que se hace cargo del botiquín de Noemí")), "una sola cápsula: la de Clara, aunque se hable de Amparo. Dante sigue dormido, y Nico lo acepta")
	ok(Game.pods(main.s).size() == 1 and Game.pods(main.s)[0].id == "capsula1" and main.s.tiles[3][11] == "Q" and main.s.tiles[3][5] == "Q" and main.s.sleepers.size() == 2
		and tab.views.has("capsula1") and not tab.views.has("capsula2") and not tab.views.has("capsula3"), "en la tarima queda la de Clara; Dante y Robles, en sus cunas frías")
	ok(Game.cool(main.s), "y con una sola cápsula salen menos roedores por los conductos")
	ok(dijo("para sostener una cápsula"), "la adrenalina se autoriza, y se dice que sirve para una cápsula")
	var s: Dictionary = main.s
	# una dosis para la cápsula
	Game.unit_by_id(s, "capsula1").hp = 4
	llevar("quiroga", 6, 8)
	main.click_tile(6, 8)
	await cuadros(20)
	main.click_tile(6, 8)
	await hasta_que(func(): return hud.menu_open())
	ok(hud._menu_items.any(func(it): return it.id == "adre"), "al lado de la cápsula dañada, el menú ofrece la adrenalina: %s" % [hud._menu_items.map(func(it): return it.texto)])
	main.pick_menu("adre")
	await hasta_que(func(): return hud.forecast_open())
	ok(hud._pron_caras[1].nombre.text == "Cápsula" and hud._pron_caras[1].pv.text == "4 → 12" and hud._pron_nota.text.contains("Sostiene la cápsula donde duerme Clara"), "y dice cuánto la sostiene: %s · %s" % [hud._pron_caras[1].pv.text, hud._pron_nota.text])
	main._confirmar()
	await hasta_que(func(): return Game.unit_by_id(s, "capsula1").hp == 12)
	await hasta("idle")
	ok(Game.unit_by_id(s, "quiroga").adre == 0, "la dosis se gasta")
	# el turno 2: un ruido, y nada más
	dichos.clear()
	sin_enjambre()
	main.end_turn()
	await hasta_que(func(): return s.turn >= 2)
	await hasta("idle")
	ok(dijo("¿Oyeron eso? Un golpe sordo. Vino de abajo.") and not dijo("registro") and not dijo("soldar"), "sin Greta, en el turno 2 se oye un ruido que viene de abajo, y nada más: %s" % [dichos])
	ok(not s.flags.get("sawHatch", false) and s.flags.get("heardHatch", false) and not marcador().contains("registro"), "nadie sabe qué es: el marcador no lo cuenta (%s)" % marcador())
	dichos.clear()
	for turno in [3, 4, 5, 6]:
		sin_enjambre()
		main.end_turn()
		await hasta_que(func(): return s.turn >= turno)
		await hasta("idle")
	ok(s.tiles[16][8] == "O" and not dijo("Vino de abajo") and not marcador().contains("registro"), "el registro revienta igual, sin más aviso")
	# el final, sin Greta: nadie pregunta por el piso
	sin_enjambre()
	for b in s.breaches:
		b.open = false
	s.turn = 8
	dichos.clear()
	main.end_turn()
	await hasta("over")
	ok(s.result == "victory" and not dijo("rascando el piso") and not dijo("¿Qué hay debajo de esta sala?") and not dijo("La bodega"), "al final nadie pregunta por el piso ni por la bodega: %s" % [dichos.slice(-4)])
	ok(not dijo("murió en esta sala") and not dijo("La orden fue mía"), "ni Nico da por muerto a su hermano, que sigue dormido en su cuna: %s" % [dichos])
	ok(dijo("Clara: Clara, operadora de radio.") and dijo("Y ya no hay médica a bordo. Va a hacer falta quien cubra.") and not dijo("Teniente Robles"), "despierta Clara, y le dicen por qué hace falta")
	ok(hud._fin_txt.text.contains("Clara ya está en pie") and hud._fin_eleccion.text.contains("Robles y Dante siguen dormidos en sus cunas frías"), "y el final dice que Robles y Dante siguen durmiendo: %s · %s" % [hud._fin_txt.text, hud._fin_eleccion.text])
	var l = main.legado_de(2)
	ok(l != null and l.tripulacion.has("clara") and not l.tripulacion.has("dante") and not l.tripulacion.has("robles") and not l.caidos.any(func(c): return c.id == "dante" or c.id == "robles"), "ni tripulantes ni bajas")


# Pasa la charla sin contestar las decisiones.
func _pasar_charla() -> bool:
	_anotar()
	if main.hud.talking():
		main.hud.avanzar()
	return true


# Todos los textos de un panel, en orden.
# dónde se ve la pieza de alguien, a media altura
func donde(id: String) -> Vector2:
	var v: Dictionary = main.tablero.views[id]
	var p: Vector3 = main.tablero.project(v.x + 0.5, v.hy + v.lift + 0.62, v.y + 0.5)
	return Vector2(p.x, p.y)


func en_el_centro(id: String) -> bool:
	var tam: Vector2 = main.get_viewport().get_visible_rect().size
	var p := donde(id)
	return absf(p.x - tam.x / 2) < 3.0 and absf(p.y - tam.y * 0.53) < 6.0


# lo que dice la pantalla Objetivo
func objetivo() -> String:
	main.hud.show_goal(main.s)
	var t := " ".join(_textos(main.hud._meta))
	main.hud.close_goal()
	return t


func _textos(n: Node) -> Array:
	var out := []
	for c in n.get_children():
		if c is Label and c.visible:
			out.append(c.text)
		out.append_array(_textos(c))
	return out


func _tecla(codigo: Key) -> InputEventKey:
	var e := InputEventKey.new()
	e.keycode = codigo
	e.pressed = true
	return e
