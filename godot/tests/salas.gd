extends "res://tests/exterior.gd"
# Peso muerto (Cimbel, capítulo 8) jugado por la interfaz: la mesa, las palancas en el menú, la sala que
# se suelta y se va, la boca que avanza, los bultos, la sierra, lo que contesta el capitán y el final.
# Las reglas solas se prueban en peso.gd.
#
#   godot --headless --path godot --fixed-fps 60 --script res://tests/salas.gd
#
# Con -- entera[/caso], partidas enteras: las decisiones las toma el jugador automático de peso.gd, y
# todo lo que pasa se cuenta en el tablero (caso: 0 a 4; sin él, todos).

const Peso = preload("res://tests/peso.gd")
const POR_QUE := "¿Qué contesta el capitán?"
const SABE := "¿Qué hace el capitán con lo que sabe?"

var contesta := true                    # qué se responde a lo que pide confirmar
var pedidos: Array = []                 # lo que pidió confirmar


func limpiar() -> void:
	super()
	for a in ["user://cimbel.helada.v1.json", "user://cimbel.peso.v1.json"]:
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


func calma() -> void:
	Peso.calma(main.s)
	main.tablero.sync_views()
	main.refresh()


func sin_completar() -> Array:
	return dichos.filter(func(l): return l.contains("{") or l.contains("@"))


# Termina el turno, y espera al siguiente o al final.
func otro_turno() -> void:
	var turno: int = main.s.turn
	main._pedido("end")
	await hasta_que(func(): return (main.s.turn > turno and main.mode == "idle" and not main.hud.talking()) or main.mode == "over")


# u baja la palanca de al lado, por el menú.
func bajar(id: String) -> void:
	gente(id).acted = false
	await menu_de(id)
	main.pick_menu("palanca")
	await hasta("idle")


# Las dos palancas de una sala: quiénes, desde dónde.
func soltar_sala(id: String, afuera: String, adentro: String) -> void:
	var m: Dictionary = Game.module_by_id(main.s, id)
	for par in [[afuera, "afuera"], [adentro, "adentro"]]:
		var p := Peso._puesto(m, par[1])
		llevar(par[0], p[0], p[1])
	await bajar(afuera)
	await bajar(adentro)


func _correr() -> void:
	await cuadros(20)
	var hud = main.hud
	var tab = main.tablero
	var peso = tab.peso

	# --- el título ---
	main.elegir_campania("cimbel", false)
	main.elegir_capitulo(7)
	await cuadros(10)
	ok(main.chapter.id == "peso" and main.cap == 7, "el capítulo 8 se elige en el título")
	ok(hud._btn_cap.filter(func(x): return x.visible).size() == 9, "son nueve capítulos")

	# --- la mesa ---
	var de := Peso.legado_con()
	await empezar(3, de)
	var s: Dictionary = main.s
	ok(dijo("Comedor. Es de mañana") and dijo("La nave se frena de golpe.") and dijo("Muestra dientes."), "la mesa, y el tirón")
	ok(dijo("Duarte: Cada una tiene dos palancas") and dijo("Hay que pesar menos."), "y cómo se sale de esta")
	ok(preguntas.has(RACION), "se reparte la comida: %s" % [preguntas])
	ok(sin_completar().is_empty(), "sin datos sin completar: %s" % [sin_completar()])
	ok(marcador().contains("Soltar cuatro salas 0/4") and marcador().contains("La boca avanza en 3 turnos"), "el marcador: %s" % marcador())
	ok(hud._plano.visible and hud._plano.plano.salas.size() == 6, "y el plano de la nave, con las seis salas")
	ok(en_su_lugar() == "", "cada pieza en su lugar: %s" % en_su_lugar())
	ok(peso._brazos.size() == 12 and peso._quijadas.size() == 6 and peso._gigante.visible, "doce palancas, y el gigante: %s" % [peso._brazos.size()])
	ok(Peso.nuestros(s).size() == 12 or Peso.nuestros(s).size() == 11, "están todos: %d" % Peso.nuestros(s).size())

	# --- la primera palanca: no pasa nada todavía ---
	calma()
	for u in Peso.nuestros(s): u.acted = false
	var m: Dictionary = Game.module_by_id(s, "enfermeria")
	var p := Peso._puesto(m, "afuera")
	llevar("greta", p[0], p[1])
	await menu_de("greta")
	ok(menu().has("palanca") and str(hud._menu_items).contains("Bajar la palanca: enfermería") and str(hud._menu_items).contains("falta la otra"), "la palanca en el menú: %s" % [menu()])
	main.pick_menu("palanca")
	await hasta("idle")
	ok(m.afuera.baja and s.acople == null and gente("greta").acted and pedidos.is_empty(), "la primera se baja sin preguntar, y gasta el turno")
	ok(peso._brazos[Game.key(m.afuera.x, m.afuera.y)].k == 1.0 and hud._plano.plano.salas.any(func(c): return c.como == "media"), "el brazo queda abajo, y el plano lo marca")

	# --- la segunda pregunta antes, y la condena ---
	p = Peso._puesto(m, "adentro")
	llevar("nico", p[0], p[1])
	contesta = false
	await menu_de("nico")
	main.pick_menu("palanca")
	await hasta_que(func(): return not pedidos.is_empty() and main.hud.menu_open())
	ok(pedidos[-1].contains("La enfermería se va con todo lo que tenga adentro") and pedidos[-1].contains("Adentro hay 2 bultos: botiquín"), "antes de la segunda dice qué se pierde: %s" % [pedidos])
	ok(not m.adentro.baja and not gente("nico").acted, "decir que no, no hace nada")
	contesta = true
	main.pick_menu("palanca")
	await hasta("idle")
	ok(m.adentro.baja and s.acople != null and s.acople.id == "enfermeria" and Game.count_in(s) == 3, "con las dos, empieza la cuenta: %s" % [s.acople])
	ok(marcador().contains("Se suelta: enfermería en 3 turnos") and peso._suelta == "enfermeria", "el marcador y la alarma: %s" % marcador())

	# --- de a una ---
	var otra: Dictionary = Game.module_by_id(s, "taller")
	p = Peso._puesto(otra, "afuera")
	llevar("dante", p[0], p[1])
	await bajar("dante")
	p = Peso._puesto(otra, "adentro")
	llevar("robles", p[0], p[1])
	gente("robles").acted = false
	await menu_de("robles")
	var it = hud._menu_items.filter(func(x): return x.id == "palanca")
	ok(it.size() == 1 and it[0].boton.gris and it[0].get("nota", "") == "espera a la otra sala", "la segunda de otra sala espera, en gris: %s" % [it])
	await soltar()
	llevar("robles", 24, 9)
	llevar("dante", 25, 9)

	# --- el último turno: se ve qué se pierde, y se confirma ---
	await otro_turno()
	await otro_turno()
	ok(Game.count_in(s) == 1 and marcador().contains("este turno"), "llega el último turno: %s" % marcador())
	ok(peso._aviso.size() > 30 and "sala" in peso._aviso.values(), "el suelo de la sala se oscurece: %d casillas" % peso._aviso.size())
	pedidos.clear()
	contesta = false
	main._pedido("end")
	await cuadros(30)
	for i in 8:
		_atender(i)
		await cuadros(2)
	ok(pedidos.size() == 1 and pedidos[0].contains("La enfermería se va al final de este turno con Nico adentro."), "con alguien adentro, se pregunta: %s" % [pedidos])
	ok(s.phase == "player" and main.mode == "idle", "y decir que no deja seguir jugando")
	contesta = true

	# --- en la puerta, el acople lo empuja al pasillo; lo que se carga no se pierde ---
	var caja: Dictionary = s.cajas.filter(func(k): return str(k.tipo) == "botiquin")[0]
	llevar("nico", caja.x, caja.y)
	gente("nico").acted = false
	await menu_de("nico")
	ok(menu().has("cargar"), "sobre un bulto, se lo puede cargar: %s" % [menu()])
	main.pick_menu("cargar")
	await hasta("idle")
	ok(gente("nico").has("carga") and str(Game.crate_of(s, gente("nico")).tipo) == "botiquin", "y lo lleva en brazos")
	llevar("nico", 15, 6)
	dichos.clear()
	preguntas.clear()
	respuestas = {POR_QUE: 2}
	await otro_turno()
	ok(m.estado == "suelta" and gente("nico").alive and gente("nico").y == 7 and en_su_lugar() == "", "la sala se va, y a Nico lo empuja al pasillo: %s %s" % [[gente("nico").x, gente("nico").y], en_su_lugar()])
	ok(Game.bundles_of(s, "botiquin") == 1, "con lo que llevaba")
	ok(dijo("Por la ventanilla de la puerta se la ve alejarse") and dijo("La bodega pesa más que las seis salas juntas") and preguntas.has(POR_QUE), "y Greta hace la cuenta: %s" % [preguntas])
	ok(dijo("Quiroga: No. Hay un motivo, y no puedo decirlo.") and s.decisiones.bodega == "admite", "el capitán contesta lo elegido: %s" % [s.decisiones])
	ok(sin_completar().is_empty() and marcador().contains("1/4"), "va una: %s" % marcador())
	ok(not Game.walkable(s, 16, 3) and peso._tiles == s.tiles, "queda el hueco: «%s»" % Game.tile_at(s, 16, 3))
	ok(not peso._muebles.keys().any(func(k): return Game.key_x(k) in range(14, 20) and Game.key_y(k) < 6), "con sus muebles")
	ok(hud._plano.plano.salas.any(func(c): return c.como == "suelta"), "y en el plano")

	# --- la boca: avisa el turno antes, y se lleva lo que alcance ---
	while Game.bite_in(s) != 1:
		await otro_turno()
	var f: int = int(s.boca.f)
	ok("boca" in peso._aviso.values() and marcador().contains("La boca avanza este turno"), "el turno en que avanza, se ve hasta dónde llega: %s" % marcador())
	llevar("robles", f + 2, 9)
	gente("robles").hp = gente("robles").maxhp
	dichos.clear()
	pedidos.clear()
	await otro_turno()
	ok(pedidos.size() == 1 and pedidos[0].contains("La boca avanza al final de este turno, y hay alguien donde llega: Robles."), "se pregunta antes: %s" % [pedidos])
	ok(int(s.boca.f) == f + int(s.boca.paso) and not gente("robles").alive and peso._limite == float(s.boca.f), "la boca se cierra sobre Robles: %s" % [s.boca])
	ok(dijo("Donde estaba Robles") or dijo("Robles"), "y se lo despide: %s" % [dichos.slice(0, 5)])
	ok(en_su_lugar() == "" and peso._tiles == s.tiles, "el tablero lo sigue: %s" % en_su_lugar())

	# --- guardar, salir y continuar ---
	await soltar()
	p = Peso._puesto(otra, "adentro")
	llevar("dante", p[0], p[1])
	await bajar("dante")                                     # el taller, con la cuenta en marcha
	main.checkpoint()
	var antes: String = JSON.stringify(s)
	main.resume(main.load_save())
	await hasta("idle")
	s = main.s
	ok(s.acople != null and s.acople.id == "taller" and JSON.stringify(s) == antes, "la partida a medias se guarda entera")
	ok(peso._suelta == "taller" and peso._tiles == s.tiles and peso._limite == float(s.boca.f) and peso._brazos[Game.key(otra.adentro.x, otra.adentro.y)].k == 1.0, "y el tablero vuelve como estaba: la alarma, la boca y las palancas")
	ok(en_su_lugar() == "" and hud._plano.plano.salas.any(func(c): return c.como == "suelta") and not peso._muebles.keys().any(func(k): return Game.key_x(k) in range(14, 20) and Game.key_y(k) < 6), "sin la enfermería: %s" % en_su_lugar())
	llevar("dante", 25, 9)

	# --- el dormitorio: la sierra ---
	await soltar()
	var cama: Dictionary = s.cajas.filter(func(k): return str(k.tipo) == "recuerdos")[0]
	llevar("noemi", cama.x, cama.y)
	gente("noemi").acted = false
	dichos.clear()
	preguntas.clear()
	respuestas = {SABE: 0}
	await menu_de("noemi")
	main.pick_menu("cargar")
	await hasta("idle")
	ok(s.sello != null and dijo("Es el plomo del sello de la bodega.") and preguntas.has(SABE), "entre las mantas aparece la sierra: %s" % [s.sello])
	ok(s.decisiones.sello == "expone" and sin_completar().is_empty(), "y el capitán decide qué hacer: %s" % [dichos.slice(-4)])

	# --- las otras tres, y el final ---
	dichos.clear()
	llevar("noemi", 30, 8)
	for id in ["taller", "despensa", "dormitorio"]:
		var mm: Dictionary = Game.module_by_id(s, id)
		if mm.estado != "unida":
			mm = Game.module_by_id(s, "comedor")
		if s.acople == null:
			mm.afuera.baja = false
			mm.adentro.baja = false
			await soltar_sala(mm.id, "greta", "maidana")
		for par in [["greta", 30, 9], ["maidana", 30, 10]]: llevar(par[0], par[1], par[2])
		while s.result == null and mm.estado == "unida":
			for u in Peso.nuestros(s):
				if id == "taller" and u.id == "lucio":             # uno no llega a salir
					llevar("lucio", 15, 14)
					continue
				if u.x < int(s.boca.f) + 9 or Game.module_at(s, u.x, u.y) != null: llevar(u.id, 34 + Peso.nuestros(s).find(u) % 7, 4 + Peso.nuestros(s).find(u) / 7)
			await otro_turno()
		ok(mm.estado == "suelta", "se suelta %s" % mm.id)
		if id == "taller":
			ok(not gente("lucio").alive and not tab.views.has("lucio") or tab.views.get("lucio", {}).get("alpha", 0.0) <= 0.0, "Lucio se va con el taller")
			ok(dijo("Lucio: El sobre…"), "y se despide: %s" % [dichos.slice(0, 5)])
	await hasta_que(func(): return main.mode == "over")
	ok(s.result == "victory" and s.reason == "libres" and hud.end_open(), "con la cuarta, la nave se suelta: %s/%s" % [s.result, s.reason])
	ok(peso._ido and not peso._gigante.visible, "y el gigante queda atrás")
	ok(dijo("La cuarta sala se va, y la nave salta") and dijo("Mañana hay que abrir esa bodega.") and sin_completar().is_empty(), "la última escena: %s" % [dichos.slice(-4)])
	ok(not hud._fin_eleccion.text.contains("Es el último capítulo hecho hasta ahora.") and hud.onward_offered(), "y la campaña sigue en el capítulo 9: %s" % hud._fin_eleccion.text)
	var l = main.legado_de(8)
	ok(l != null and l.de == "peso" and l.salas_sueltas.size() == 4 and l.fardos.has("botiquin") and l.sello != null, "lo que pasa al que sigue: %s" % [[l.salas_sueltas, l.salas_mordidas, l.fardos, l.sello] if l != null else null])
	_terminar("peso muerto")


func _enteras(caso: int) -> void:
	await cuadros(20)
	var casos := [[{}, 21, Peso.DEL_MEDIO], [{"hielo": true, "mueren": ["greta", "nico"]}, 33, Peso.DEL_MEDIO], [{"mueren": ["quiroga", "clara"]}, 7, Peso.DE_POPA],
		[{"mueren": ["maidana", "nico", "dante", "robles", "ibarra", "greta", "clara"]}, 14, Peso.DEL_MEDIO], [{"mueren": ["quiroga", "ibarra", "noemi"]}, 5, Peso.DE_PROA]]
	main.tablero.speed = 3.0
	for i in casos.size():
		if caso >= 0 and i != caso:
			continue
		await empezar(casos[i][1], Peso.legado_con(casos[i][0]))
		var s: Dictionary = main.s
		var mal := []
		for n in 40:
			if s.result != null:
				break
			var turno: int = s.turn
			Peso.turno(s, casos[i][2])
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
			if s.result == null and main.tablero.peso._tiles != s.tiles:
				mal.append("turno %d: el mapa que se ve no es el de las reglas" % s.turn)
		await hasta_que(func(): return main.mode == "over")
		ok(s.result != null and main.hud.end_open(), "%s: %s/%s en %d turnos" % [casos[i][0], s.result, s.reason, s.turn])
		ok(mal.is_empty(), "y en cada turno el tablero contó lo que pasó: %s" % [mal.slice(0, 4)])
		ok(sin_completar().is_empty(), "sin datos sin completar: %s" % [sin_completar()])
	_terminar("peso muerto, partidas enteras")
