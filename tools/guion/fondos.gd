extends "res://tests/captura_motin.gd"
# Los fondos del simulador de diálogos (docs/guion/fondos/): cada sala tal como se ve en el juego,
# sin la interfaz. Cada una sale dos veces: con la tripulación y, con «-v» al final, vacía, para
# cuando en la partida falta alguien. tools/guion/fondos.sh las saca todas y las achica.
#
#   $GODOT --path godot --rendering-driver opengl3 --resolution 1600x900 --fixed-fps 60 --script <esto> -- <carpeta> <capítulos>
#
# El cuadro de diálogo tapa la parte de abajo: lo que importa va de la mitad para arriba.

const Cruz = preload("res://src/core/cruz.gd")
const PERFIL := ["player", "ally", "rival"]


func cuadros(n: int) -> void:
	await esperar(n)


# La foto con la tripulación y la foto sin ella. sola: no se ve a nadie, alcanza con una.
func par(nombre: String, sola: bool = false) -> void:
	await foto(nombre)
	if sola:
		return
	var antes: Dictionary = main.tablero.ocultos.duplicate()
	for b in PERFIL:
		main.tablero.ocultos[b] = true
	await esperar(50)
	await foto(nombre + "-v")
	main.tablero.ocultos = antes
	await esperar(50)


func empezar(cap: int, hasta_donde: Callable) -> void:
	main.elegir_campania("cimbel", false)
	main.elegir_capitulo(cap)
	for i in range(1, 9):
		main.dejar_legado(i, null)
	main.new_game(7)
	main.hud.visible = false
	assert(await pasar(hasta_donde))


# Pasa lo que se dice, contestando lo que el juego deja señalado, hasta que se cumpla que.
func pasar(que: Callable, tope: int = 14000) -> bool:
	for i in tope:
		if que.call():
			return true
		if i % 5 == 0:
			var hud = main.hud
			if main.mode == "previa":
				main.seleccionar_personajes()
			elif hud.riders_open():
				hud.listos_para_subir()
			elif hud.modal_open():
				hud.elegir_habilidad(hud._elec_i)
			elif hud.talking() or hud.leveling():
				hud.avanzar()
		await process_frame
	print("no llegó")
	return false


func se_dice(parte: String) -> Callable:
	return func(): return main.hud._dlg.visible and parte in main.hud._dlg_txt.text


func quieto() -> bool:
	return main.mode == "idle" and not main.hud.talking() and not main.hud.modal_open()


func ver(x: float, z: float, zoom: float, yaw: float = 0.0) -> void:
	mirar_a(x, z, zoom, yaw)
	await esperar(70)


func correr() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	RenderingServer.render_loop_enabled = false
	seed(5)
	await esperar(10)
	var t = main.tablero
	if "1" in cuales:
		await empezar(0, quieto)
		await ver(main.s.w / 2.0, main.s.h / 2.0 + 2.5, 66)
		await par("popa")
		t.aviso_racha = true
		await ver(main.s.w / 2.0, main.s.h / 2.0 + 2.5, 66)
		await par("popa-racha")
	if "2" in cuales:
		await empezar(1, se_dice("Las luces están encendidas"))
		await ver(8.0, 9.5, 58)
		await par("relevo")
		await ver(7.5, 9.6, 104)
		await par("relevo-tarima")
		assert(await pasar(quieto))
		await ver(8.0, 9.5, 62)
		await par("relevo-oscuro")
		for b in main.s.breaches:
			if b.get("floor", false):
				await ver(b.x + 0.5, b.y + 2.0, 92)
		await par("relevo-registro")
	if "3" in cuales:
		await empezar(2, quieto)
		await ver(11.5, 10.5, 50)
		await par("huerta")
		await ver(11.5, 8.5, 74)
		await par("huerta-arbol")
		await ver(4.5, 7.5, 88)
		await par("huerta-maiz")
		await ver(18.0, 7.5, 88)
		await par("huerta-trigo")
		await ver(12.0, 15.5, 88)
		await par("huerta-antesala")
		var s: Dictionary = main.s
		s.units = s.units.filter(func(u): return u.team != "enemy")
		t.sync_views()
		for p in [["maidana", 3, 7], ["clara", 18, 11], ["dante", 10, 9], ["noemi", 12, 10], ["nico", 13, 5]]:
			var u: Dictionary = Game.unit_by_id(s, p[0])
			u.x = p[1]
			u.y = p[2]
			t.place(p[0], p[1], p[2])
		s.turn = 5
		main.end_turn()
		assert(await pasar(se_dice("tiembla")))
		assert(await pasar(quieto))
		s.turn = 7
		main.cycle()
		assert(await pasar(se_dice("El casco se abre")))
		await ver(11.5, 5.0, 74)
		await par("huerta-coloso")
		assert(await pasar(quieto))
		main.cycle()
		assert(await pasar(se_dice("El árbol tarda")))
		await ver(11.5, 9.0, 58)
		await par("huerta-caido")
	if "4" in cuales:
		await empezar(3, se_dice("El túnel"))
		await esperar(110)
		await ver(main.s.presa.x - 1.5 if main.s.presa.x > 6 else 7.5, 5.5, 74)
		await par("tunel")
		assert(await pasar(quieto))
		await ver(float(main.s.carro.x) + 2.5, float(main.s.carro.y) + 2.5, 92)
		await par("tunel-carro")
		var s: Dictionary = main.s
		s.units = s.units.filter(func(u): return u.team != "enemy")
		t.sync_views()
		s.carro.x = int(s.carro.meta) - 2
		for u in s.units:
			if Game.on_map(u): u.x += int(s.carro.x) - 1
		s.presa.x = 40
		t.set_state(s)
		main.cycle()
		assert(await pasar(se_dice("antesala de la bodega. El")))
		await esperar(60)
		await ver(float(main.s.mayor.x) - 2.0, float(main.s.mayor.y) + 2.5, 62)
		await par("sala-mayor")
		assert(await pasar(quieto))
		await ver(8.5, 9.5, 62)
		await par("sala")
		await main._enfocar({"at": "puerta"}, null)
		await ver(t.cam.x, t.cam.z + 1.5, 84)
		await par("sala-puerta")
		await main._enfocar({"at": "salida"}, null)
		await ver(t.cam.x, t.cam.z + 1.5, 84)
		await par("sala-salida")
	if "5" in cuales:
		await empezar(4, quieto)
		var c: Vector2i = main._centro_de_arranque()
		await ver(c.x + 0.5, c.y + 2.0, 74)
		await par("comedor")
		await main._enfocar({"at": "consola"}, null)
		await ver(t.cam.x, t.cam.z + 1.0, 100)
		await par("comedor-consola")
		main.s.units = main.s.units.filter(func(u): return u.team != "enemy")
		t.sync_views()
		main.s.turn = int(main.s.intruder.get("llega", main.chapter.intruder.llega)) - 1
		main.end_turn()
		assert(await pasar(se_dice("Pasillo de servicio de babor")))
		await ver(t.cam.x + 1.0, t.cam.z + 1.0, 100)
		await par("pasillo")
	if "6" in cuales:
		poner(legado({"caidos": [], "salas": []}))
		main.hud.visible = false
		await ver(14.5, 15.5, 62)
		await par("casco")
		poner(legado({"caidos": [{"id": "nico", "name": "Nico", "vacio": true}, {"id": "robles", "name": "Robles", "vacio": true}], "salas": []}))
		main.hud.visible = false
		await t.casco.mirar("cuerpos")
		await par("casco-cuerpos", true)
		await t.casco.mirar("estela")
		await par("casco-estela", true)
		await t.casco.mirar("planeta")
		await par("casco-planeta", true)
	if "7" in cuales:
		poner_helada(legado_helada({"caidos": [], "salas": []}), ["maidana", "nico"])
		main.hud.visible = false
		await ver(6.5, 7.0, 78)
		await par("helada")
		for z in [["galeria", 20, 7, 78], ["pasillo", 30, 14.5, 78], ["deposito", 14, 19.5, 78], ["entrada", 26.5, 16.6, 120]]:
			await ver(z[1], z[2], z[3])
			await par("helada-" + str(z[0]), true)
		for c in main.s.cunas:
			if c.id == "lucio":                             # la suya no se ve hasta llegar al depósito
				continue
			await ver(c.x + 0.5, c.y + 1.6, 130)
			await par("cuna-" + str(c.id), true)
		var frio = t.helada                                 # el depósito, con la calefacción encendida
		var quien: Dictionary = Game.unit_by_id(main.s, "maidana")
		quien.x = 26
		quien.y = 16
		frio.anim_calefaccion(Game.act_heater(main.s, quien)[0])
		while frio._frente > 1.0: await esperar(1)
		await esperar(40)
		frio.congelar()
		t.rebuild()
		t.sync_views()
		await ver(14, 19.5, 78)
		await par("helada-tibia", true)
	if "8" in cuales:
		poner_sacudida()
		main.hud.visible = false
		await cruz(Vector2i(11, 23), 64)
		await par("cruz")
		t.cam.zoom = t.sacudida.zoom_entera()
		await esperar(70)
		await foto("cruz-entera")
		# la compuerta de la punta de abajo, abierta, con el racimo del otro lado
		main.s.compuertas["0"] = {"por": "nico", "fija": true}
		Game._armar_cruz(main.s)
		t.set_state(main.s)
		t.resize()
		for b in PERFIL: main.tablero.ocultos[b] = true        # estas dos valen esté quien esté con vida: sin nadie
		await cruz(Vector2i(10, 41), 62)
		await par("cruz-pozo", true)
		poner_sacudida()
		main.hud.visible = false
		main.s.lado = -1
		Game._girar(main.s, [])
		t.set_state(main.s)
		t.resize()
		for b in PERFIL: main.tablero.ocultos[b] = true
		await cruz(Vector2i(11, 23), 64)
		await par("cruz-girada", true)
	if "9" in cuales:
		await empezar(8, se_dice("De un lado de la mesa"))
		await esperar(60)
		await ver(24.5, 9.5, 72)
		await foto("salon-mesa")
		poner_motin(Motin.pelea("verdad", "mision"))
		main.hud.visible = false
		await ver(24.5, 9.5, 72)
		await par("salon")
		await ver(9, 9.5, 62)
		await par("salon-puerta", true)
		poner_motin(adentro())
		main.hud.visible = false
		await esperar(60)
		main._mirar_la_baliza()
		t.boveda.apagar()
		await esperar(150)
		await par("boveda-oscura")
		t.boveda.encendida = true
		fase(0.45)
		await esperar(4)
		fase(0.5)
		await esperar(2)
		await par("boveda-sola")
		t.boveda.encender()
		await esperar(150)
		fase(0.45)
		await esperar(4)
		await par("boveda")
		main._mirar_la_puerta()
		await esperar(60)
		t.boveda.entrar()
		await esperar(150)
		await par("boveda-entran")
		main._soltar_la_vista()
		for m in [["placa", 12, 10], ["carga", 3, 7], ["rumbo", 21, 8], ["enjambre", 12, 2]]:
			await ver(m[1], m[2] + 1.0, 84)
			await par("boveda-" + str(m[0]), true)
	quit()


func poner_sacudida() -> void:
	var c := Data.chapter("chapter_sacudida")
	var s: Dictionary = Game.create_game(c, 4, null)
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


# De cerca, mirando a una casilla de la nave que gira.
func cruz(p: Vector2i, zoom: float) -> void:
	var t = main.tablero
	t._zoom_set = true
	t.cam.zoom = zoom
	t.sacudida._nivel = Cruz.nivel_de(p.x, p.y)
	var donde: Vector3 = t.sacudida.adonde(p.x, p.y)
	t.stop_glide()
	t.cam.x = donde.x
	t.cam.z = donde.z
	t.clamp_cam()
	await esperar(90)
