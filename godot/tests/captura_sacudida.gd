extends "res://tests/captura_helada.gd"
# Capturas del capítulo 8 (La sacudida), con el juego de verdad.
#
#   $GODOT --path godot --rendering-driver opengl3 --resolution 1600x1000 --fixed-fps 60 --script res://tests/captura_sacudida.gd -- <carpeta> <cuáles>
#
#   a  la cruz entera, en las cuatro posiciones     b  cada piso, de cerca
#   o  la sala de arriba de cerca, con gente debajo del casco de las otras
#   v  la vista que rota: las cuatro caras como piso, y un cuarto de vuelta cuadro por cuadro
#   k  cuánto se dibuja en cada cuadro
#   q  cómo arranca: de lejos, de cerca y con alguien elegido, tal como queda después de la charla
#   p  una partida, desde la mesa hasta el final, jugada por el jugador automático (sacudida_bot.gd)

const Cruz = preload("res://src/core/cruz.gd")


func poner_sacudida(l = null, seed_: int = 4) -> void:
	var c := Data.chapter("chapter_sacudida")
	var s: Dictionary = Game.create_game(c, seed_, l)
	main.chapter = c
	main.s = s
	main.tablero.set_state(s)
	main.tablero.resize()
	main.hud.campania = "cimbel"
	main.hud.capitulo = 7
	main.hud.telon(false)
	main.hud.show_title(false)
	main.set_mode("idle")
	main.refresh()


func de_lejos() -> void:
	main.tablero.cam.zoom = main.tablero.sacudida.zoom_entera()
	main.tablero._zoom_set = true
	main.tablero.cam.yaw = 0.0
	main.tablero.cam.yaw_to = 0.0


func cerca(x: int, y: int, zoom: float, yaw: float = 0.0) -> void:
	var t = main.tablero
	t._zoom_set = true
	t.cam.zoom = zoom
	t.sacudida._nivel = Cruz.nivel_de(x, y)
	var p: Vector3 = t.sacudida.adonde(x, y)
	t.stop_glide()
	t.cam.x = p.x
	t.cam.z = p.z
	t.cam.yaw = yaw
	t.cam.yaw_to = yaw
	t.clamp_cam()


func correr() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	RenderingServer.render_loop_enabled = false
	seed(5)
	await esperar(6)
	poner_sacudida()
	await esperar(60)
	main.hud.visible = "g" in cuales or "m" in cuales or "h" in cuales
	if "a" in cuales:
		for g in 4:
			main.s.giro = g
			main.tablero.sacudida.nave.transform = main.tablero.sacudida._giro(g * PI / 2)
			de_lejos()
			await esperar(60)
			await foto("sa%d-entera" % g)
	if "b" in cuales:
		for c in [["medio", 11, 24, 62, 0.0], ["medio-derecha", 11, 24, 62, 0.46], ["abajo", 11, 42, 80, 0.0], ["arriba", 11, 6, 80, 0.0], ["muy-cerca", 11, 24, 110, 0.0], ["izquierda", 3, 24, 100, 0.0]]:
			cerca(c[1], c[2], c[3], c[4])
			await esperar(60)
			await foto("sb-" + str(c[0]))
	if "c" in cuales:                                     # gente en las paredes y en el techo
		acomodar()
		for c in [["piloto", 8, 24, 62, 0.0], ["piloto-asomada", 8, 24, 80, -0.46], ["techo", 11, 24, 70, 0.0]]:
			if c[0] == "techo": gira(-1)
			cerca(c[1], c[2], c[3], c[4])
			await esperar(50)
			await foto("sc-" + str(c[0]))
		de_lejos()
		await esperar(50)
		await foto("sc-entera")
	if "d" in cuales:                                     # cómo gira
		cerca(11, 24, 56)
		await esperar(30)
		await gira_de_verdad("sd")
	if "g" in cuales: await pantalla()
	if "m" in cuales: await manos()
	if "h" in cuales or "z" in cuales: await final()
	if "e" in cuales: await empujones()
	if "p" in cuales: await partida()
	if "q" in cuales: await arranque()
	if "v" in cuales: await vistas()
	if "o" in cuales:
		main.hud.visible = true
		var arriba := Cruz.casilla(2, 0, 3, 6)
		cerca(arriba.x, arriba.y, 62)
		await esperar(90)
		await foto("so-arriba")
		main.tablero.sacudida.ir_a(Cruz.sala_en(0, int(main.s.giro)))
		await esperar(90)
		await foto("so-abajo")
	if "k" in cuales:
		RenderingServer.render_loop_enabled = true
		for z in ["entera", "cerca"]:
			if z == "entera": de_lejos()
			else: cerca(11, 24, 62)
			for i in 30: await process_frame
			print("%s: %d triángulos, %d dibujos" % [z, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
		RenderingServer.render_loop_enabled = false
	quit()


# Las cuatro caras como piso, de cerca y enteras, y el paso de una a otra.
func vistas() -> void:
	var n = main.tablero.sacudida
	main.hud.visible = true
	await esperar(4)
	for z in ["cerca", "entera"]:
		for v in 4:
			if z == "entera": de_lejos()
			else: main.tablero.cam.zoom = 62.0
			await esperar(70)
			await foto("sv-%s-%d" % [z, n.vista])
			main.girar(1)
			for i in 200:
				if not n.rolando: break
				await esperar(1)
	main.tablero.cam.zoom = 62.0
	main.tablero.hl.cursor = [11, 24]
	await esperar(60)
	await foto("sv-pasa-0")
	n.rodar(1)
	for i in 6:
		await esperar(1)
		await foto("sv-pasa-%d" % (i + 1))
		await esperar(3)
	await esperar(60)
	# alguien en una pared: se lo elige y la pared pasa a ser el piso
	var u := quien("maidana")
	var c := Cruz.casilla(4, 1, 2, 6)
	pone("maidana", c.x, c.y)
	main._elegir(u)
	await esperar(90)
	await foto("sv-elegida")
	var lejos: Array = main.stops.keys().filter(func(k): return Cruz.cara_en(Game.key_y(k)) != Cruz.cara_en(u.y))
	if not lejos.is_empty():
		var k: int = lejos[0]
		for o in lejos: if int(main.reach[o].cost if main.reach[o] is Dictionary and main.reach[o].has("cost") else 0) > 0: k = o
		main.point_at(Game.key_x(k), Game.key_y(k))
		await esperar(40)
		await foto("sv-camino")


func quien(id: String) -> Dictionary: return Game.unit_by_id(main.s, id)


func pone(id: String, x: int, y: int) -> void:
	var u = quien(id)
	u.x = x
	u.y = y
	main.tablero.place(id, x, y)


# La nave ya girada un cuarto hacia la derecha, con Ibarra al timón y tres más agarrados.
func acomodar() -> void:
	var s: Dictionary = main.s
	var n := 0
	for h in s.agarres:
		if int(h.r) == 4 and int(h.f) == 0 and n < 3:
			var c: Array = Game.tile_of(s, h)
			pone(["nico", "duarte", "clara"][n], c[0], c[1])
			n += 1
	gira(-1)


func gira(lado: int) -> void:
	var s: Dictionary = main.s
	s.lado = lado
	var ev := []
	s.proximo = s.turn
	Game._girar(s, ev)
	main.tablero.set_state(s)


func gira_de_verdad(nombre: String) -> void:
	var s: Dictionary = main.s
	var ev := []
	Game._girar(s, ev)
	var listo := [false]
	var corre := func() -> void:
		for e in ev:
			if e.t == "giro": await main.tablero.sacudida.anim_giro(e)
		listo[0] = true
	corre.call()
	var i := 0
	while not listo[0] and i < 24:
		await esperar(13)
		await foto("%s-%02d" % [nombre, i])
		i += 1


func sobre(x: int, y: int) -> void:
	main.hover(main.tablero.sacudida.toca(x, y))


# La pantalla como se juega: el primer turno, a quién se lleva el giro, el timón y una pieza en la mano.
func pantalla() -> void:
	main.hud.toast("")
	de_lejos()
	await esperar(40)
	await foto("sg0-turno-1")
	var s: Dictionary = main.s
	s.turn = 2
	s.proximo = 2
	main.refresh()
	await esperar(20)
	await foto("sg1-turno-del-giro")
	cerca(11, 24, 64)
	await esperar(30)
	await foto("sg2-de-cerca")
	main.click_tile(11, 24)
	await esperar(40)
	await foto("sg3-timon")
	main._mirar_rumbo(1)
	await esperar(30)
	await foto("sg4-para-el-otro-lado")
	main._mirar_rumbo(0)
	main.clear_selection()
	main.set_mode("idle")
	main.refresh()


func manos() -> void:
	main.hud.toast("")
	var s: Dictionary = main.s
	s.turn = 2
	s.proximo = 2
	main.refresh()
	cerca(5, 24, 70)
	var u = quien("nico")
	main.click_tile(u.x, u.y)
	await esperar(40)
	await foto("sm0-nico")
	main.clear_selection()
	main.set_mode("idle")
	u = quien("greta")
	main.click_tile(u.x, u.y)
	await esperar(40)
	await foto("sm1-greta")
	main.clear_selection()
	main.set_mode("idle")
	main.hud.show_detail(s, u) if main.hud.has_method("show_detail") else null
	await esperar(40)
	await foto("sm2-detalle")


func final() -> void:
	var s: Dictionary = main.s
	for r in s.racimos: r.vivo = false
	s.final = 1
	s.proximo = s.turn
	for u in s.units:
		if u.team == "enemy" and u.cls != "roedor": u.hp = 0; u.alive = false
	main.tablero.set_state(s)
	main.hud.toast("")
	main.refresh()
	de_lejos()
	await esperar(40)
	await foto("sh0-antes")
	main.hud.visible = false
	var listo := [false]
	var ev: Dictionary = Game.final_grip(s)
	ev["t"] = "de_punta"
	var corre := func() -> void:
		await main.tablero.sacudida.anim_de_punta(ev)
		listo[0] = true
	corre.call()
	var i := 0
	while not listo[0] and i < 14:
		await esperar(24)
		await foto("sh1-%02d" % i)
		i += 1
	await foto("sh2-fin")
	if "z" in cuales:
		for n in main.tablero.find_children("*", "MeshInstance3D", true, false):
			if n.is_visible_in_tree() and n.mesh != null and not main.tablero.sacudida.is_ancestor_of(n): print("queda ", n.get_path(), " ", n.mesh.get_aabb())
		for n in main.tablero.sacudida.get_children(): print("nave ", n.name, " ", n.get("visible"), " ", n.mesh.get_aabb() if n is MeshInstance3D and n.mesh != null else "")


func empujones() -> void:
	var s: Dictionary = main.s
	de_lejos()
	pone("nico", 11, 21)
	await esperar(30)
	s.compuertas["0"] = {"por": "", "fija": true}
	main.tablero.sacudida.anim_compuerta({"r": 0, "abre": true, "by": ""})
	await esperar(60)
	await foto("se0-abierta")
	s.racimos[0].lleva = 4
	main.tablero.sacudida.anim_racimo({"r": 0, "n": 3, "lleva": 6, "pide": 6, "cae": true})
	for i in 6:
		await esperar(18)
		await foto("se1-%d" % i)


const Bot = preload("res://tests/sacudida_bot.gd")
const Sacudida = preload("res://tests/sacudida.gd")
const DICHOS := ["Siéntense, que hoy", "El capitán deja el vaso", "La mesa se va de costado", "Lo veo en las cámaras", "Cuiden a quien esté", "Hasta hace un momento", "El racimo se desprende", "Es eso lo que quieren", "Ahora no podemos parar", "El último racimo", "Agárrense de lo que sea", "La nave deja de temblar", "En la ventana del puente"]

# La partida de verdad, con una foto de cada cosa nueva. Entre turno y turno decide el jugador automático.
func partida() -> void:
	var hud = main.hud
	hud.visible = true
	hud.hide_end()
	main.elegir_campania("cimbel", false)
	main.dejar_legado(7, Sacudida.legado_con())
	main.elegir_capitulo(7)
	await esperar(40)
	await foto("sp00-titulo")
	main.new_game(3)
	var n := 1
	var vistos := {}
	var turno := 0
	var desde := 0
	for i in 60000:
		if hud.end_open():
			await esperar(60)
			await foto("sp%02d-fin" % n)
			return
		var que := ""
		if hud._dlg.visible:
			for d in DICHOS: if hud._dlg_txt.text.contains(d): que = d.left(14)
		elif hud.choosing(): que = "elige " + hud._elec_titulo.text.left(20)
		elif main.tablero.sacudida.girando: que = "giro %d.%d" % [main.s.giros, (i - desde) / 14] if main.s.giros <= 2 else ""
		else: desde = i
		if que != "" and not vistos.has(que):
			vistos[que] = true
			if not que.begins_with("giro"): await esperar(50)
			await foto("sp%02d-%s" % [n, que.replace(" ", "_")])
			n += 1
		if i % 4 == 0:
			if main.mode == "previa": main.seleccionar_personajes()
			elif hud.asking(): hud.responder(true)
			elif hud.choosing(): hud.elegir_habilidad(-1)
			elif hud.talking() or hud.leveling(): hud.avanzar()
		if main.mode == "idle" and not hud.talking() and main.s.turn != turno:
			turno = main.s.turn
			if turno <= 4:
				await esperar(60)
				await foto("sp%02d-turno%d" % [n, turno])
				n += 1
			Bot._turno(main.s, false)
			main.tablero.sync_views()
			main.tablero.sacudida.al_dia()
			main.refresh()
			main.set_mode("busy")
			main.cycle()
		await process_frame


func arranque() -> void:
	main.hud.visible = true
	main.hud.hide_end()
	main.elegir_campania("cimbel", false)
	main.dejar_legado(7, Sacudida.legado_con())
	main.elegir_capitulo(7)
	main.new_game(3)
	for i in 9000:
		if main.mode == "idle" and not main.hud.talking(): break
		if i % 4 == 0:
			if main.mode == "previa": main.seleccionar_personajes()
			elif main.hud.asking(): main.hud.responder(true)
			elif main.hud.choosing(): main.hud.elegir_habilidad(-1)
			elif main.hud.talking(): main.hud.avanzar()
		await process_frame
	await esperar(90)
	await foto("sq1-empieza")
	var n: Dictionary = quien("nico")
	main.click_tile(n.x, n.y)
	await esperar(60)
	await foto("sq2-nico")
	main.cancel()
	await esperar(40)
	pone("maidana", 7, 24)
	pone("robles", 15, 25)
	main.refresh()
	de_lejos()
	await esperar(60)
	await foto("sq3-de-lejos")
