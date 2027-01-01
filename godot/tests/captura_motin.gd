extends "res://tests/captura_helada.gd"
# Capturas del capítulo 9 (Mantener encendido), con el juego de verdad.
#
#   $GODOT --path godot --rendering-driver opengl3 --resolution 1600x1000 --fixed-fps 60 --script res://tests/captura_motin.gd -- <carpeta> <cuáles>
#
#   a  el mapa de la nave, desde los cuatro lados y de cerca
#   b  la bóveda, desde los cuatro lados          c  la bóveda, con la cámara baja
#   l  quién lleva la tarjeta y la llave, y cómo se ven en el suelo
#   d  la bóveda, lo que se puede mirar           e  la bóveda, antes de que entre el enjambre, y cómo entra
#   j  jugado por la interfaz, desde la mesa hasta la baliza, con lo que se ve en la pantalla
#   k  cuánto se dibuja en cada cuadro, adentro de la bóveda
#   m  el otro bando va a buscar a un caído y lo lleva a una sala (jugado)
#   n  a la mesa llegan solo Quiroga e Ibarra: el aviso de «Némesis», el duelo y la pantalla de logros (jugado)

const Motin = preload("res://tests/motin.gd")


func poner_motin(s: Dictionary) -> void:
	main.chapter = Data.chapter("chapter_motin")
	main.s = s
	main.tablero.set_state(s)
	main.tablero.resize()
	main.hud.campania = "cimbel"
	main.hud.capitulo = 8
	main.hud.telon(false)
	main.hud.show_title(false)
	main.set_mode("idle")
	main.refresh()


# Adentro, con todos.
func adentro() -> Dictionary:
	var s: Dictionary = Motin.pelea("verdad", "mision")
	s.gana = "mision"
	s.result = "victory"
	s.reason = "reducido"
	Game.enter_vault(s)
	return s


# A cuántos segundos del último latido.
func fase(q: float) -> void:
	main.tablero.boveda._t0 = main.tablero.now / 1000.0 - q


func desde_lejos(x: float, z: float, zoom: float, cabeceo: float, yaw: float = 0.0) -> void:
	var t = main.tablero
	t.cam.yaw = yaw
	t.cam.yaw_to = yaw
	t.mirar_de_lejos(x, z, zoom, cabeceo)
	t.cam.x = x
	t.cam.z = z
	t.cam.zoom = zoom
	t.cam.pitch = cabeceo
	t._sin_p = sin(cabeceo)
	t._cos_p = cos(cabeceo)


# Hasta que pase cond, contestando lo primero de cada pregunta (o lo que diga respuestas) y pasando lo que dicen.
# fotos: lo que dicen -> cómo se llama la foto de ese momento.
func jugar_hasta(cond: Callable, respuestas: Dictionary = {}, fotos: Dictionary = {}) -> void:
	var hud = main.hud
	for i in 60000:
		if cond.call():
			return
		await process_frame
		for texto in fotos.keys():
			if hud._dlg.visible and hud._dlg_txt.text.contains(texto) or hud.choosing() and hud._elec_titulo.text.contains(texto):
				await esperar(50)
				await foto(fotos[texto])
				fotos.erase(texto)
		if i % 4 != 0:
			continue
		if hud.choosing():
			hud.elegir_habilidad(int(respuestas.get(hud._elec_titulo.text, 0)))
		elif hud.talking() or hud.leveling():
			hud.avanzar()


func jugado() -> void:
	main.hud.visible = true
	main.elegir_campania("cimbel", false)
	main.elegir_capitulo(8)
	main.new_game(3)
	var quieto := func() -> bool: return main.mode == "idle" and not main.hud.talking() and not main.hud.modal_open()
	await jugar_hasta(quieto, {"¿Qué contesta Quiroga?": 0, "¿A quién seguir?": 0},
		{"Hice la cuenta": "mj01-lucio", "Abra la bóveda": "mj02-mesa", "¿Qué contesta": "mj03-pregunta", "Quiero ver qué hay ahí abajo": "mj04-lados", "¿A quién seguir": "mj05-seguir"})
	await esperar(90)
	await foto("mj06-empieza")
	var s: Dictionary = main.s
	# dos que se cruzan por primera vez
	var nico: Dictionary = Game.unit_by_id(s, "nico")
	var mai: Dictionary = Game.unit_by_id(s, "maidana")
	llevar("maidana", int(nico.x) + 1, int(nico.y))
	main.select(mai)
	main.act(func(): return Game.act_attack(s, mai, nico))
	await jugar_hasta(func() -> bool: return bool(mai.acted) and quieto.call(), {}, {" ": "mj07-cruce"})
	# tres turnos de pelea, con la misma IA de los dos lados
	for n in 3:
		var turno: int = s.turn
		Motin.juega(s, "player")
		main.tablero.sync_views()
		main.refresh()
		if s.result != null: break
		main.set_mode("busy")
		main.cycle()
		await jugar_hasta(func(): return s.turn > turno and quieto.call() or s.result != null, {})
		await esperar(60)
		await foto("mj08-pelea-%d" % n)
	# y cae Ibarra
	if s.result == null:
		var ib: Dictionary = Game.unit_by_id(s, "ibarra")
		ib.hp = 1
		ib.spd = 0
		var q: Dictionary = Game.pending_units(s, "player")[0]
		llevar(str(q.id), int(ib.x) - 1, int(ib.y))
		q.skl = 60
		main.select(q)
		main.act(func(): return Game.act_attack(s, q, ib))
	await jugar_hasta(func(): return s.parte == "boveda" and quieto.call(), {}, {"¿Qué se hace con Ibarra": "mj10-destino", "Blindaje de arriba": "mj11-vacia", "Entran por ahí": "mj12a-entran", "Estábamos en el medio": "mj12b-medio", "empujan la puerta": "mj12c-cierran", "¿Cuántos son": "mj12d-cuantos"})
	await esperar(60)
	await foto("mj13-boveda")
	var b: Dictionary = Game.pending_units(s, "player")[0]
	main.select(b)
	await esperar(40)
	await foto("mj14-caminar")
	b.x = 12
	b.y = 10
	main.tablero.sync_views()
	main.refresh()
	main.select(b)
	main.click_tile(12, 10)
	await jugar_hasta(func(): return main.hud.menu_open())
	await esperar(40)
	await foto("mj15-menu")
	main.pick_menu("mirar_placa")
	await jugar_hasta(func(): return s.mirados.size() == 1 and not main.hud.talking() and main.mode in ["idle", "move"], {}, {"Esa letra es mía": "mj16-placa"})
	main.select(Game.pending_units(s, "player")[0])
	b = main.sel
	b.x = 11
	b.y = 9
	main.tablero.sync_views()
	main.select(b)
	main.click_tile(11, 9)
	await jugar_hasta(func(): return main.hud.menu_open())
	main.pick_menu("mirar_baliza")
	await jugar_hasta(func(): return main.mode == "over", {}, {"Es esta. La encendí yo": "mj17-baliza", "Por esto no van a morir ellos": "mj18-ellos"})
	await esperar(60)
	await foto("mj19-final")


# El turno del otro bando, con lo que se ve en la mitad.
func rescate() -> void:
	main.hud.visible = true
	var s: Dictionary = Motin.sin_enjambre(Motin.pelea("verdad", "mision"))
	for p in [["nico", 22, 9], ["duarte", 24, 9], ["clara", 27, 11], ["ibarra", 19, 8], ["maidana", 21, 10], ["quiroga", 30, 8]]:
		Motin.poner(s, p[0], p[1], p[2])
	Motin.tirar(s, "nico")
	poner_motin(s)
	mirar_a(22, 9, 80, 0.0)
	await esperar(60)
	await foto("mm0-caido")
	for n in 3:
		var turno: int = s.turn
		for u in s.units: if u.team == "player": u.acted = true
		main.set_mode("busy")
		main.cycle()
		await jugar_hasta(func() -> bool: return s.turn > turno and main.mode == "idle" and not main.hud.talking() or s.result != null)
		var d: Dictionary = Game.unit_by_id(s, "duarte")
		mirar_a(d.x, d.y, 80, 0.0)
		await esperar(60)
		await foto("mm%d-lleva" % (n + 1))


func nemesis() -> void:
	main.hud.visible = true
	DirAccess.remove_absolute("user://logros.json")
	main.elegir_campania("cimbel", false)
	main.dejar_legado(8, Motin.legado(Motin.LOS_DEMAS))
	main.elegir_capitulo(8)
	main.new_game(3)
	await jugar_hasta(func() -> bool: return main.hud.logro_a_la_vista() != "", {"¿Qué contesta Quiroga?": 0, "¿A quién seguir?": 0}, {"¿Qué contesta": "mn0-mesa", "¿A quién seguir": "mn1-seguir"})
	await esperar(70)
	await foto("mn2-aviso")
	await jugar_hasta(func() -> bool: return main.mode == "idle" and not main.hud.talking() and not main.hud.modal_open() and main.hud.logro_a_la_vista() == "")
	await esperar(40)
	await foto("mn3-duelo")
	main.show_title()
	main._pedido("logros")
	await esperar(40)
	await foto("mn4-logros")


func correr() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	RenderingServer.render_loop_enabled = false
	seed(5)
	await esperar(6)
	if "j" in cuales:
		await jugado()
	if "m" in cuales:
		await rescate()
	if "n" in cuales:
		await nemesis()
	main.hud.visible = false
	if "a" in cuales:
		poner_motin(Motin.pelea("verdad", "mision"))
		await esperar(60)
		for i in 4:
			mirar_a(21, 8, 30, i * PI / 2)
			await esperar(30)
			await foto("ma%d-entero" % i)
		for z in [["mesa", 24, 8, 0.0], ["puente", 38, 8, 0.0], ["boveda", 8, 8, 0.0], ["puerta", 9, 8, -PI / 2]]:
			mirar_a(z[1], z[2], 72, z[3])
			await esperar(30)
			await foto("ma-" + str(z[0]))
	if "l" in cuales:
		var s: Dictionary = Motin.pelea("calla", "planeta")
		for caso in ["cada-uno", "las-dos", "en-el-suelo"]:
			if caso == "las-dos":
				for k in s.llaves: k.por = "ibarra"
				Game.unit_by_id(s, "ibarra").hp -= 6
			elif caso == "en-el-suelo":
				for k in s.llaves:
					k.por = ""
					k.x = 26
					k.y = 11
			poner_motin(s)
			mirar_a(27, 8, 88, 0.0)
			await esperar(40)
			await foto("ml-" + caso)
	for par in [["b", true], ["c", true], ["d", true], ["e", false]]:
		if not par[0] in cuales:
			continue
		poner_motin(adentro())
		if not par[1]:
			main.tablero.boveda.apagar()
		await esperar(90)
		match par[0]:
			"b":
				for i in 4:
					mirar_a(12, 9, 42, i * PI / 2)
					fase(0.1 + 0.5 * i)
					await esperar(24)
					await foto("mb%d-entera" % i)
			"e":
				main.tablero.boveda.encendida = true
				fase(0.45)
				main._mirar_la_baliza()
				await esperar(150)
				fase(0.5)
				await esperar(2)
				await foto("me0-vacia")
				main._mirar_la_puerta()
				await esperar(60)
				main.tablero.boveda.entrar()
				for i in 6:
					await esperar(50)
					await foto("me%d-entran" % (i + 1))
				main.tablero.boveda.cerrar()
				await esperar(90)
				await foto("me7-cierra")
				main._mirar_la_baliza()
				await esperar(150)
				await foto("me8-rodean")
			"c":
				for v in [["1", 12.5, 9.5, 46, 0.5, 0.0], ["2", 12.5, 8.0, 34, 0.42, 0.5], ["3", 12.5, 13.5, 70, 0.36, 0.0]]:
					desde_lejos(v[1], v[2], v[3], v[4], v[5])
					fase(0.45)
					await esperar(20)
					await foto("m%s%s-baja" % [par[0], v[0]])
			"d":
				for m in [["placa", 12, 10], ["carga", 3, 7], ["rumbo", 21, 8], ["enjambre", 12, 2]]:
					mirar_a(m[1], m[2], 90)
					await esperar(30)
					await foto("md-" + str(m[0]))
	if "k" in cuales:
		poner_motin(adentro())
		RenderingServer.render_loop_enabled = true
		for z in [["entera", 12, 9, 40], ["cerca", 12, 14, 84]]:
			mirar_a(z[1], z[2], z[3])
			for i in 8:
				await process_frame
			print("%s: %d triángulos, %d dibujos" % [z[0], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
		RenderingServer.render_loop_enabled = false
	quit()
