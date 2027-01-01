extends SceneTree
# «Mente fría» de punta a punta y el aviso de los logros durante la partida: las reglas de los
# seis capítulos, con cada muerte donde la campaña la permite; cómo va contando el logro; y por
# la interfaz, el aviso arriba a la derecha en el momento en que se consigue cada uno, su
# sonido, el objetivo que le hace lugar y que salte una sola vez. «Nuevo oficio» está en
# oficio.gd.
#
#   godot --headless --path godot --fixed-fps 60 --script res://tests/logros.gd
#
# Y «Némesis»: por dónde se llega al 9 con dos solos, y el aviso cuando se rompe la mesa.

const Game = preload("res://src/core/game.gd")
const Data = preload("res://src/data/data.gd")
const Logros = preload("res://src/core/logros.gd")
const Tunel = preload("res://tests/tunel.gd")
const Motin = preload("res://tests/motin.gd")
const Peso = preload("res://tests/peso.gd")
const Helada = preload("res://tests/helada.gd")
const Desafios = preload("res://tests/desafios.gd")

const ARCHIVOS := ["user://cimbel.avance.v1.json", "user://cimbel.cap1.v1.json", "user://cimbel.cap2.v1.json", "user://cimbel.cosecha.v1.json", "user://cimbel.tunel.v1.json", "user://cimbel.cap3.v1.json", "user://cimbel.casco.v1.json", "user://cimbel.helada.v1.json", "user://cimbel.peso.v1.json", "user://cimbel.motin.v1.json", "user://logros.json"]
const IDS := ["nave1", "nave2", "cosecha", "tunel", "nave3", "casco", "helada", "peso", "motin"]
const DIEZ := ["amparo", "clara", "dante", "greta", "ibarra", "maidana", "nico", "noemi", "robles", "vera"]

var main: Node
var fallas := 0
var cuenta := 0
var fria := {}                          # lo que deja cada capítulo por el camino de «Mente fría»
var solos := {}                         # lo que deja el 8 con Quiroga e Ibarra solos


func _initialize() -> void:
	limpiar()
	el_camino()
	frente_a_frente()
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


static func el(id: String) -> Dictionary:
	return Data.LOGROS.filter(func(l): return str(l.id) == id)[0]


static func matar(s: Dictionary, ids: Array, causa: String) -> void:
	for id in ids: Game._kill(s, Game.unit_by_id(s, id), [], causa)


static func vivos(s: Dictionary) -> Array:
	var out: Array = s.units.filter(func(u): return u.team == "player" and u.alive).map(func(u): return str(u.id))
	out.sort()
	return out


# ---------- las reglas, capítulo por capítulo ----------

# Cuántos hay a la deriva hasta ahora, o -1 si ya no se puede.
func van() -> int:
	return Logros._a_la_deriva(el("menteFria").steps[0], fria.get(str(fria.size())), fria.get("1"))


func el_camino() -> void:
	ok(Logros.de("cimbel").size() == 28 + Logros.del_camino("cimbel").size() and Logros.del_camino("cimbel").size() == IDS.size(), "uno por capítulo, y 28 más")
	ok(not Logros.completo(el("menteFria"), {}, IDS), "sin partida, falta")

	# 1: la racha se lleva a Noemí y a Maidana
	var s: Dictionary = Game.create_game(Data.chapter("chapter_nave1"), 3)
	matar(s, ["noemi", "maidana"], "void")
	s.result = "victory"
	fria["1"] = Game.legado(s)
	ok(van() == 2, "después del 1, dos de diez: %d" % van())

	# 2: las tres cápsulas; sin Noemí, una es la de Amparo
	var c: Dictionary = Data.chapter("chapter_nave2")
	s = Game.create_game(c, 3, fria["1"])
	Game.decidir(s, c, "capsulas", 3)
	for u in s.units:
		if u.team == "enemy": u.alive = false
	Game._despertar(s, [])
	s.result = "victory"
	ok(vivos(s) == ["amparo", "clara", "dante", "greta", "ibarra", "nico", "quiroga"], "en el 2 despiertan Clara, Amparo y Dante: %s" % [vivos(s)])
	fria["2"] = Game.legado(s)
	ok(van() == 2, "Robles, dormido, no cuenta en contra: %d" % van())

	# 3: Clara queda del otro lado de la compuerta, y Vera toma su puesto
	s = Game.create_game(Data.chapter("chapter_cosecha"), 3, fria["2"])
	matar(s, ["clara"], "room")
	s.result = "victory"
	fria["3"] = Game.legado(s)
	ok(fria["3"].tripulacion.has("vera") and van() == 3, "en el 3, tres; y Vera entra a la tripulación")

	# 4: Ibarra trae a Robles, la puerta cede, el capitán sale y no detiene nada
	s = Tunel.puerta_vencida([], fria["3"])
	ok(vivos(s) == ["amparo", "dante", "greta", "ibarra", "nico", "quiroga", "robles", "vera"], "en la antesala están los ocho, con Robles: %s" % [vivos(s)])
	var q: Dictionary = Game.unit_by_id(s, "quiroga")
	Tunel.poner(s, "quiroga", 3, 16)
	ok(Game.can_stop_opening(s, q), "al salir, el capitán puede detenerla")
	Game.act_escape(s, q)
	for i in 14:
		if s.result != null: break
		Game.end_phase(s)
	ok(s.result == "retreat" and s.reason == "bodega" and vivos(s) == ["quiroga"], "la sala se abre con todos adentro, y la campaña sigue: %s" % [[s.result, s.reason, vivos(s)]])
	fria["4"] = Game.legado(s)
	ok(fria["4"].antesala.pudo and fria["4"].antesala.muertos.size() == 7 and van() == 10, "diez de diez: %d" % van())

	# 5: solo en la nave, y a salvo
	s = Game.create_game(Data.chapter("chapter_nave3"), 3, fria["4"])
	ok(vivos(s) == ["quiroga"] and s.result == null, "en el 5 está solo")
	s.result = "victory"
	fria["5"] = Game.legado(s)
	ok(van() == 10 and not Logros.completo(el("menteFria"), fria, IDS), "hasta que no los ve, no está")

	# 6: afuera, los diez
	s = Game.create_game(Data.chapter("chapter_casco"), 3, fria["5"])
	var son: Array = s.cuerpos.map(func(x): return str(x.id))
	son.sort()
	ok(son == DIEZ, "en el 6 están los diez a la deriva: %s" % [son])
	ok(Logros.cumplido(el("menteFria"), "casco", s) and not Logros.cumplido(el("menteFria"), "helada", s), "y ahí se cumple")
	var uno: Dictionary = s.duplicate(true)
	uno.cuerpos.pop_back()
	ok(not Logros.cumplido(el("menteFria"), "casco", uno), "con nueve, no")
	uno = s.duplicate(true)
	var otro: Dictionary = Game.unit_by_id(uno, "quiroga").duplicate(true)
	otro.id = "vera"
	uno.units.append(otro)
	ok(not Logros.cumplido(el("menteFria"), "casco", uno), "acompañado, tampoco")
	s.result = "victory"
	var todo := fria.duplicate()
	todo["6"] = Game.legado(s)
	ok(Logros.completo(el("menteFria"), todo, IDS), "y terminado el 6, queda hecho")

	# por dónde se pierde
	var pide: Dictionary = el("menteFria").steps[0]
	var a: Dictionary = fria["1"].duplicate(true)
	a.caidos[0].erase("vacio")
	ok(Logros._a_la_deriva(pide, a, a) == -1, "si a uno lo mata otra cosa, ya no se puede")
	todo["5"] = fria["5"].duplicate(true)
	todo["5"].caidos[0].erase("vacio")
	ok(not Logros.completo(el("menteFria"), todo, IDS), "y al terminar el 6 no queda hecho")
	s = Game.create_game(Data.chapter("chapter_nave1"), 3)
	matar(s, ["maidana"], "void")
	s.result = "victory"
	ok(Logros._a_la_deriva(pide, Game.legado(s), Game.legado(s)) == -1, "si Noemí pasa del 1, tampoco: Amparo no despierta")
	s = Game.create_game(Data.chapter("chapter_nave1"), 3)
	matar(s, ["noemi", "quiroga"], "void")
	s.result = "victory"
	ok(Logros._a_la_deriva(pide, Game.legado(s), Game.legado(s)) == -1, "ni si se va el capitán")
	a = fria["1"].duplicate(true)
	a.caidos[1].erase("vacio")
	a.caidos[1]["ejecutado"] = true
	ok(Logros._a_la_deriva(pide, a, a) == 2, "a quien el capitán manda al espacio, cuenta")


# «Némesis»: el 7 obliga a despertar a todos, así que los demás caen en el 8, con las reglas de siempre
func frente_a_frente() -> void:
	var l: Dictionary = el("nemesis")
	var siete: Dictionary = Peso.legado_con()
	ok(siete.tripulacion.size() == 12, "al 8 se puede llegar con los doce")
	var pide: Dictionary = l.steps[0]
	var demas := func(leg) -> int: return Logros._ademas_de(pide.who, leg, pide.mira)
	ok(not Logros.completo(l, {}, IDS) and demas.call(siete) == 11, "después del 7, además de los dos hay once, con Vera: %d" % demas.call(siete))
	# con dos salas sueltas, Clara cae primero; Vera entra a pelear, y cae con los demás
	var s: Dictionary = Peso.calma(Peso.nueva(1, siete))
	for id in ["carga", "taller", "enfermeria"]:
		Peso.soltar(s, id)
		Peso.poner(s, "dante", 26, 8)
		Peso.poner(s, "nico", 26, 9)
		for i in 3: Peso.pasar(s)
	matar(s, ["clara"], "combat")
	Game._check_result(s, [])
	ok(s.result == null and vivos(s).has("vera") and not vivos(s).has("clara"), "si cae Clara en el 8, Vera toma su puesto ahí mismo: %s" % [vivos(s)])
	matar(s, vivos(s).filter(func(id): return not id in ["quiroga", "ibarra"]), "combat")
	Game._check_result(s, [])
	ok(s.result == null and vivos(s) == ["ibarra", "quiroga"], "quedan dos, y el capítulo sigue: %s" % [vivos(s)])
	Peso.soltar(s, "despensa", "quiroga", "ibarra")
	Peso.poner(s, "quiroga", 26, 8)
	Peso.poner(s, "ibarra", 26, 9)
	for i in 3: if s.result == null: Peso.pasar(s)
	ok(s.result == "victory" and s.reason == "libres" and vivos(s) == ["ibarra", "quiroga"], "y lo terminan entre los dos: %s %s %s" % [s.result, s.reason, vivos(s)])
	solos = Game.legado(s)
	ok(solos.tripulacion.keys().size() == 2 and solos.caidos.size() == 11, "al 9 llegan solo ellos: %s" % [solos.tripulacion.keys()])
	ok(demas.call(solos) == 0 and not Logros.completo(l, {"7": siete, "8": solos}, IDS), "terminado el 8, falta sentarse a la mesa")
	# en el 9, conteste lo que conteste y se siga a quien se siga
	var c: Dictionary = Data.chapter("chapter_motin")
	for respuesta in ["verdad", "calla"]:
		for bando in ["mision", "planeta"]:
			s = Game.create_game(c, 3, solos)
			ok(not Logros.cumplido(l, "motin", s), "antes de la pelea todavía no")
			Game.decidir(s, c, "respuesta", respuesta)
			Game.decidir(s, c, "bando", bando)
			Game.break_table(s)
			ok(Logros.cumplido(l, "motin", s) and not Logros.cumplido(l, "peso", s), "%s, con %s: se cumple" % [respuesta, bando])
	s.result = "victory"
	ok(Logros.completo(l, {"8": solos, "9": Game.legado(s)}, IDS), "y queda hecho")
	# por dónde se pierde
	s = Game.create_game(c, 3, Motin.legado(["maidana", "lucio", "robles", "noemi", "nico", "dante", "greta", "amparo", "clara", "duarte"]))
	Game.decidir(s, c, "respuesta", "verdad")
	Game.decidir(s, c, "bando", "mision")
	Game.break_table(s)
	ok(not Logros.cumplido(l, "motin", s), "con Vera en el puesto de Clara, son tres")
	var tres: Dictionary = solos.duplicate(true)
	tres.tripulacion["nico"] = siete.tripulacion.nico
	ok(demas.call(tres) == 1 and not Logros.completo(l, {"8": tres, "9": Game.legado(s)}, IDS), "con uno más, no")
	var sin: Dictionary = siete.duplicate(true)
	sin.tripulacion.erase("ibarra")
	ok(demas.call(sin) == -1, "sin Ibarra, tampoco")
	sin["presos"] = [{"id": "ibarra", "name": "Ibarra", "datos": {}}]
	ok(demas.call(sin) == 11, "preso, sí: también se sienta a la mesa")


# ---------- por la interfaz ----------

func cuadros(n: int) -> void:
	for i in n:
		await process_frame


func hasta_que(que: Callable, tope: int = 9000) -> bool:
	for i in tope:
		if que.call(): return true
		var hud = main.hud
		if hud.talking() and i % 4 == 0: hud.avanzar()
		if main.mode == "previa": main.seleccionar_personajes()
		if hud.riders_open(): hud.listos_para_subir()
		elif hud.choosing(): hud.elegir_habilidad(0)
		if hud.banner_waiting(): hud.avanzar()
		await process_frame
	return false


func libre() -> bool:
	return main.mode == "idle"


func baja() -> int:
	return main.hud._marcador_margen.get_theme_constant("margin_top")


# El capítulo n empezado, con la partida quieta en el turno del jugador.
func empezar(n: int, legado) -> void:
	for i in range(1, 10): main.dejar_legado(i, null)
	main.elegir_campania("cimbel", false)
	main.elegir_capitulo(n - 1)
	if legado != null: main.dejar_legado(n - 1, legado)
	main.new_game(4)


func _correr() -> void:
	await cuadros(10)
	var hud = main.hud
	main.tablero.speed = 3.0

	# Mente fría: salta cuando la cámara llega a los trajes
	await empezar(6, fria["5"])
	ok(hud.logro_a_la_vista() == "", "al empezar el 6 no hay ningún aviso")
	await hasta_que(func(): return hud.logro_a_la_vista() != "")
	ok(hud.logro_a_la_vista() == "menteFria" and main.tablero.casco.vista == "cuerpos" and main.mode == "busy", "«Mente fría» salta mirando los cuerpos: %s" % [[hud.logro_a_la_vista(), main.tablero.casco.vista]])
	ok(int(main.sonido.cuenta.get("logro3", 0)) == 1, "con su música")
	ok(Logros.conseguidos().has("menteFria"), "y queda conseguido ahí mismo")
	await cuadros(40)
	var ancho: float = hud._raiz.size.x
	await hasta_que(func(): return hud._logro.get_global_rect().end.x <= ancho)      # que termine de entrar
	var r: Rect2 = hud._logro.get_global_rect()
	ok(r.position.y < 24 and r.end.x > ancho - 24 and r.end.x <= ancho, "arriba a la derecha: %s" % r)
	ok(baja() >= int(r.size.y), "y el objetivo le hace lugar: %d" % baja())
	await hasta_que(func(): return hud._logro == null)
	await cuadros(40)
	ok(baja() == hud.MARGEN and hud.logro_a_la_vista() == "", "se va, y el objetivo vuelve a su lugar: %d" % baja())
	await hasta_que(libre)
	ok(int(main.sonido.cuenta.get("logro3", 0)) == 1, "no salta dos veces")
	await empezar(6, fria["5"])
	await hasta_que(libre)
	ok(int(main.sonido.cuenta.get("logro3", 0)) == 1, "ni al volver a jugar el capítulo")
	limpiar()
	await empezar(6, fria["5"])
	await hasta_que(func(): return hud.se_puede_saltar())
	hud.saltar()
	await hasta_que(func(): return hud.logro_a_la_vista() != "" or main.mode == "idle")
	ok(hud.logro_a_la_vista() == "menteFria", "y si se salta la charla, no se pierde")
	await hasta_que(libre)
	await hasta_que(func(): return hud._logro == null)

	# De un solo choque: en cuanto cae
	await empezar(4, null)
	await hasta_que(libre)
	var s: Dictionary = main.s
	Game._contar(s, "golpes", 1)                             # para que no salte también el de cruzar sin golpes
	Tunel.a_la_sala(s)
	var ev := []
	s.mayor["choques"] = 1
	var m: Dictionary = Game.unit_by_id(s, "mayor")
	var otra: Dictionary = s.duplicate(true)
	otra.mayor.choques = 2
	Game._kill(otra, Game.unit_by_id(otra, "mayor"), [], "combat")
	ok(not Logros.cumplido(el("unSoloChoque"), "tunel", otra), "con dos choques no salta")
	otra.mayor.choques = 1
	ok(Logros.cumplido(el("unSoloChoque"), "tunel", otra), "con uno, sí")
	otra["apertura"] = {"estado": "salvada", "quedan": 0}
	ok(not Logros.cumplido(el("unSoloChoque"), "tunel", otra), "y si antes tiró la puerta, no")
	main.tablero.set_state(s)
	Game._kill(s, m, ev, "combat")
	main.set_mode("busy")
	main.play(ev)
	await hasta_que(func(): return hud.logro_a_la_vista() != "", 3000)
	ok(hud.logro_a_la_vista() == "unSoloChoque" and s.result == null and int(main.sonido.cuenta.get("logro2", 0)) == 1, "«De un solo choque» salta cuando cae el perforador, sin esperar al final")
	await hasta_que(func(): return hud._logro == null)
	main.set_mode("idle")

	# Cosecha completa: con la última caja en la antesala
	await empezar(3, null)
	await hasta_que(libre)
	s = main.s
	var ante := []
	for y in int(s.h):
		for x in int(s.w):
			if Game.in_mess(s, x, y) and Game.walkable(s, x, y): ante.append([x, y])
	s.cajas = []
	for i in 11: s.cajas.append({"id": "k%d" % i, "tipo": "comida", "por": "", "x": ante[i % ante.size()][0], "y": ante[i % ante.size()][1]})
	await main.play([])
	ok(Game.food_of(s) == 11 and hud.logro_a_la_vista() == "", "con once cajas, nada")
	s.cajas.append({"id": "k11", "tipo": "comida", "por": "", "x": ante[0][0], "y": ante[0][1]})
	await main.play([])
	ok(hud.logro_a_la_vista() == "cosechaCompleta" and int(main.sonido.cuenta.get("logro1", 0)) == 1, "«Cosecha completa» salta con la número doce")

	await hasta_que(func(): return hud._logro == null)

	# Némesis: cuando se rompe la mesa, se siga a quien se siga
	await empezar(9, solos)
	ok(hud.logro_a_la_vista() == "", "mientras hablan, nada")
	await hasta_que(func(): return hud.logro_a_la_vista() != "" or libre())
	s = main.s
	ok(hud.logro_a_la_vista() == "nemesis" and s.parte == "motin" and s.duelo and Logros.conseguidos().has("nemesis"), "«Némesis» salta cuando empieza la pelea: %s" % [[hud.logro_a_la_vista(), s.parte, s.modo]])
	await hasta_que(libre)
	ok(hud._marcador.filas.map(func(f): return f.texto) == ["Reducir a Ibarra"], "el objetivo dice solo eso: %s" % [hud._marcador.filas.map(func(f): return f.texto)])
	await hasta_que(func(): return hud._logro == null)

	# Todos arriba: solo si la partida pasó por todos los capítulos de antes
	var antes: Dictionary = Desafios.campania(Desafios.PROTOCOLO)
	for corrido in [false, true]:
		await empezar(7, antes["6"])
		if corrido: for k in range(1, 7): main.dejar_legado(k, antes[str(k)])
		await hasta_que(libre)
		s = Game.create_game(Data.chapter("chapter_helada"), 3, antes["6"])
		Game.set_down(s, ["maidana", "nico"])
		for id in ["duarte", "amparo", "lucio"]: Helada.despertar(s, id, "nico")
		var la_suya: Dictionary = main.s
		main.s = s
		main._ver_logros()
		main.s = la_suya
		ok((hud.logro_a_la_vista() == "todosArriba") == corrido and Logros.conseguidos().has("todosArriba") == corrido, "«Todos arriba»%s: %s" % ["" if corrido else ", empezando por el medio", "salta" if corrido else "no"])
	await hasta_que(func(): return hud._logro == null)

	hud.avisar_logro(el("cosechaCompleta"))

	# dos a la vez van en fila; el más difícil, con la música entera
	hud.avisar_logro(el("nuevoOficio"))
	ok(hud.logro_a_la_vista() == "cosechaCompleta", "si ya hay uno, el otro espera")
	await hasta_que(func(): return hud.logro_a_la_vista() == "nuevoOficio")
	ok(int(main.sonido.cuenta.get("logro4", 0)) == 1 and baja() > hud.MARGEN, "y entra cuando sale el primero, sin que el objetivo suba en el medio: %d" % baja())
	var largos: Array = [1, 2, 3, 4].map(func(i): return main.sonido._streams["logro%d" % i].get_length())
	ok(largos[0] < largos[1] and largos[1] < largos[2] and largos[2] < largos[3], "cuanto más difícil, más larga la música: %s" % [largos])
	await hasta_que(func(): return hud._logro == null)

	limpiar()
	print("\nlos logros: %d comprobaciones, %d fallas" % [cuenta, fallas])
	quit(1 if fallas > 0 else 0)
