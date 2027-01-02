extends SceneTree
# Los relevos de punta a punta (Cimbel) y el logro «Nuevo oficio»: Vera se hace cargo del
# proyector de Clara cuando Clara muere, al terminar «La última cosecha» o en medio de un
# capítulo; qué puede hacer con él antes y después de aprender el oficio; qué cambia en lo
# que se dice; y cómo se cuenta el logro, capítulo por capítulo, en el título y en la
# pantalla del final. Primero las reglas solas y después por la interfaz.
#
#   godot --headless --path godot --fixed-fps 60 --script res://tests/oficio.gd

const Game = preload("res://src/core/game.gd")
const Data = preload("res://src/data/data.gd")
const Logros = preload("res://src/core/logros.gd")
const Reglas = preload("res://tests/descanso.gd")
const Tunel = preload("res://tests/tunel.gd")

const ARCHIVOS := ["user://cimbel.avance.v1.json", "user://cimbel.cap1.v1.json", "user://cimbel.cap2.v1.json", "user://cimbel.cosecha.v1.json", "user://cimbel.cap3.v1.json", "user://logros.json"]
const IDS := ["nave1", "nave2", "cosecha", "tunel", "nave3", "casco", "helada"]
# lo que no se dice en la nave: la tripulación habla en español neutro
const RIOPLATENSE := ["acá", "vos", "ustedes", "tenés", "podés", "querés", "sabés", "mirá", "andá", "vení", "hacé", "decí", "che", "allá", "sos", "tenéis"]

var main: Node
var fallas := 0
var cuenta := 0
var dichos: Array = []


func _initialize() -> void:
	limpiar()
	reglas()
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


# ---------- las reglas ----------

func cosechar(l) -> Dictionary:
	return Reglas.por_la_cosecha(l)


func reglas() -> void:
	var sin_clara: Dictionary = Reglas.legado_con([], false, false, ["dante"])
	var c := Game.create_game(Data.chapter("chapter_cosecha"), 1, sin_clara)
	ok(Game.murio(c, "clara") and Game.unit_by_id(c, "vera") == null, "en la cosecha Vera sostiene la compuerta: no sale al tablero aunque falte Clara")
	var l := cosechar(sin_clara)
	var v: Dictionary = l.tripulacion.get("vera", {})
	ok(v.get("cls") == "radista" and v.weapon == "pistolaLaser" and int(v.lvl) == 1 and v.name == "Vera", "al terminar, toma el puesto: %s" % [v])
	ok(not cosechar(Reglas.legado_con([])).tripulacion.has("vera"), "con Clara viva, no")
	ok(not Data.CLASSES.radista.get("seals", false) and int(Data.CLASSES.radista.apoyo) < int(Data.CLASSES.operadora.apoyo) and int(Data.CLASSES.radista.str) < int(Data.CLASSES.operadora.str), "su clase es la de Clara, con menos alcance y menos fuerza")

	# el capítulo que sigue: está sentada a la mesa, con su proyector
	var s: Dictionary = Game.create_game(Data.chapter("chapter_nave3"), 1, l)
	var vera = Game.unit_by_id(s, "vera")
	ok(vera != null and Game.in_mess(s, vera.x, vera.y) and vera.team == "player" and Game.unit_by_id(s, "clara") == null, "en el 5 arranca a la mesa")
	ok(s.units.filter(func(u): return u.x == vera.x and u.y == vera.y).size() == 1, "en una silla libre")
	var q: Dictionary = Game.unit_by_id(s, "quiroga")
	vera.x = 9
	vera.y = 4
	q.x = 9
	q.y = 7
	ok(Game.apoyo_of(vera) == 3 and Game.commands_at(s, vera, vera.x, vera.y).burb.has(q), "llega a tres casillas")
	q.y = 8
	ok(not Game.commands_at(s, vera, vera.x, vera.y).burb.has(q), "y a cuatro no")
	q.y = 7
	var aparte := {"aerosol": {"alcance": 3}}
	ok(Game.spray_of(aparte, vera) == 3 and Game.foam_of(aparte, vera) == 4, "la espuma la tira una casilla más lejos: a cuatro")
	ok(Game.foam_of(aparte, {"cls": "operadora", "skills": []}) == 5 and Game.foam_of(aparte, {"cls": "medica", "skills": [], "aerosol": true}) == 3 and Game.foam_of(aparte, q) == 0, "la de Clara y la de quien carga con su mochila quedan como estaban")
	var ev: Array = Game.act_bubble(s, vera, q)
	ok(int(q.get("burbuja", 0)) == 1 and ev.any(func(e): return e.t == "bubble"), "pone la misma burbuja que Clara")
	vera.acted = false
	Game.act_lure(s, vera, q)
	ok(q.get("cebo", false) or s.flags.get("lured", false), "y el mismo señuelo")

	# aprende el oficio la primera vez que sube de nivel, sin gastar una elección
	Game.gain_xp(s, vera, 100, [])
	ok(int(vera.lvl) == 2 and Game.skill_options(vera) == ["oficioRadio"], "la primera vez que sube de nivel aprende el oficio: %s" % [Game.skill_options(vera)])
	Game.pick_skill(s, vera, "oficioRadio")
	ok(Game.apoyo_of(vera) == int(Data.CLASSES.operadora.apoyo) and int(vera.picks) == 0, "y llega tan lejos como Clara")
	ok(not s.flags.get("oficio", false), "el oficio de la radio no es el del soplete")
	var l2: Dictionary = Game.legado(s)
	ok(l2.tripulacion.vera.skills == ["oficioRadio"] and int(l2.tripulacion.vera.lvl) == 2, "lo que aprendió le queda para el que sigue")

	# Clara cae en medio del 5: Vera se levanta en el momento
	var m: Dictionary = Game.create_game(Data.chapter("chapter_nave3"), 1, cosechar(Reglas.legado_con([])))
	Game.decidir(m, Data.chapter("chapter_nave3"), "racion", "entera")
	ok(Game.unit_by_id(m, "vera") == null and not Game.hace_falta_suplir(m), "con Clara en pie, Vera no está en el tablero")
	var clara: Dictionary = Game.unit_by_id(m, "clara")
	var e2 := []
	Game._kill(m, clara, e2, "combat")
	var entra = Game.unit_by_id(m, "vera")
	ok(entra != null and e2.any(func(e): return e.t == "stand" and e.id == "vera") and Game.in_mess(m, entra.x, entra.y), "cae Clara y Vera entra en el mismo turno")
	ok(entra.look == "veraCasco", "ya con el casco puesto: fuera de su sala no hay aire para todos")
	entra.look = "vera"                                      # de una partida guardada antes de que lo llevara
	Game.al_dia(m)
	ok(entra.look == "veraCasco", "y a una partida de antes también se lo pone")
	ok(int(entra.get("comida", 0)) == Game.BIEN_COMIDO and entra.hp == entra.maxhp, "comió lo mismo que el resto")
	ok(Game.legado(m).tripulacion.vera.maxhp == Data.CLASSES.radista.hp, "y esa vida de más no le queda")
	var e3 := []
	Game._kill(m, entra, e3, "combat")
	ok(m.units.filter(func(u): return u.id == "vera").size() == 1 and not e3.any(func(e): return e.t == "stand"), "si cae ella, no hay otro relevo")
	var l3: Dictionary = Game.legado(m)
	ok(not l3.tripulacion.has("vera") and l3.caidos.any(func(x): return x.id == "vera"), "y es una caída más")
	ok(Game.unit_by_id(Game.create_game(Data.chapter("chapter_nave3"), 1, l3), "vera") == null, "que no vuelve")

	# a quien el capitán lanza al espacio también se lo releva; a quien está preso, no
	var j: Dictionary = Game.create_game(Data.chapter("chapter_nave3"), 1, cosechar(Reglas.legado_con(["ibarra"])))
	Game.unit_by_id(j, "clara")["ejecutado"] = true
	ok(Game.legado(j).tripulacion.has("vera"), "si el capitán manda a Clara al espacio, Vera toma el puesto para el capítulo que sigue")
	var p: Dictionary = l.duplicate(true)
	p.caidos = p.caidos.filter(func(x): return x.id != "clara")
	p.tripulacion.erase("vera")
	p["presos"] = [{"id": "clara", "name": "Clara"}]
	ok(Game.unit_by_id(Game.create_game(Data.chapter("chapter_nave3"), 1, p), "vera") == null, "presa no es muerta")
	p.presos = []
	p.caidos.append({"id": "clara", "name": "Clara", "dormido": true})
	ok(Game.unit_by_id(Game.create_game(Data.chapter("chapter_nave3"), 1, p), "vera") == null, "ni dormida")
	# una partida guardada antes de que Vera pudiera tomar el puesto
	p.caidos[p.caidos.size() - 1].erase("dormido")
	ok(Game.unit_by_id(Game.create_game(Data.chapter("chapter_nave3"), 1, p), "vera") != null, "si Clara murió antes y nadie tomó el puesto, lo toma ahora")

	# en todos los capítulos entra parada en el piso, sea que Clara haya muerto antes o ahí mismo
	for cap in ["chapter_nave3", "chapter_tunel", "chapter_casco", "chapter_sacudida", "chapter_motin"]:
		var n: Dictionary = Game.create_game(Data.chapter(cap), 1, {"caidos": [{"id": "clara", "name": "Clara"}], "tripulacion": {}, "leal": {}})
		var w = Game.unit_by_id(n, "vera")
		ok(w != null and Game.walkable(n, w.x, w.y) and n.units.filter(func(u): return u.alive and not u.escaped and u.x == w.x and u.y == w.y).size() == 1, "%s: Vera arranca en una casilla con piso, y sola: %s" % [cap, [w.x, w.y] if w != null else null])

	el_logro()


# Lo que cada capítulo le deja al siguiente, como lo guarda el juego.
static func avance(greta_cae: bool, clara_cae: bool, hasta: int, noemi_cae: bool = greta_cae) -> Dictionary:
	var out := {}
	var s1: Dictionary = Game.create_game(Data.chapter("chapter_nave1"), 3)
	var caen: Array = (["greta"] if greta_cae else []) + (["noemi"] if noemi_cae else [])
	for id in caen: Game._kill(s1, Game.unit_by_id(s1, id), [], "combat")
	s1.result = "victory"
	out["1"] = Game.legado(s1)
	var l2: Dictionary = Reglas.legado_con(caen, false, false, ["dante"] if clara_cae else ["clara", "dante"])
	if hasta >= 2: out["2"] = l2
	if hasta >= 3: out["3"] = Reglas.por_la_cosecha(l2)
	if hasta >= 4: out["4"] = Reglas.por_la_garganta(out["3"])
	if hasta >= 5:
		var s5: Dictionary = Game.create_game(Data.chapter("chapter_nave3"), 3, out["4"])
		s5.result = "victory"
		out["5"] = Game.legado(s5)
	return out


# Aprieta un logro en el plano, y devuelve lo que cuenta su ficha.
func ficha(id: String) -> Array:
	main.hud.cerrar_ficha_de_logro()
	main.hud._logros_plano.elegir(id)
	main.hud._logros_plano.boton(id).pressed.emit()
	return _textos(main.hud._logros_panel) if main.hud._logros_panel.visible and main.hud._logro_abierto == id else []


static func el(id: String) -> Dictionary:
	return Data.LOGROS.filter(func(l): return str(l.id) == id)[0]


func el_logro() -> void:
	ok(Data.LOGROS.size() == 38 and Logros.de("cimbel").size() == 38 and Logros.de("lastre").is_empty(), "por ahora hay %d logros, y son de Cimbel" % Data.LOGROS.size())
	var n: Dictionary = el("nuevoOficio")
	ok(n.name == "Nuevo oficio" and n.steps.size() == 4 and str(n.steps[3].kind) == "final", "«Nuevo oficio», en cuatro pasos")
	for l in Logros.de("cimbel"):
		for t in [l.name, l.text, l.get("pista", "")]:
			for w in str(t).to_lower().split(" "):
				ok(not RIOPLATENSE.has(w.rstrip(".,;:?!»").lstrip("«¿¡")), "español neutro: %s" % w)
	ok(not Logros.completo(n, {}, IDS), "sin partida, está todo por hacer")
	ok(avance(true, true, 2)["2"].tripulacion.amparo.cls == "socorrista" and not avance(true, true, 2)["2"].tripulacion.has("vera"), "en el 2 Amparo toma el puesto de Noemí; cae Clara, y Vera todavía no tomó el suyo")
	ok(not Logros.completo(n, avance(true, true, 3), IDS) and not Logros.completo(n, avance(true, true, 5), IDS), "con los tres puestos tomados, terminar un capítulo no es un final")
	ok(Logros.completo(n, avance(true, true, 5), IDS, true), "con la campaña terminada, está")
	ok(not Logros.completo(n, avance(false, true, 5), IDS, true), "si Greta sale viva del 1, no")
	ok(not Logros.completo(n, avance(true, false, 5), IDS, true), "si Clara sale viva del 3, tampoco")
	ok(not Logros.completo(n, avance(true, true, 5, false), IDS, true), "ni si Noemí sale viva del 1")
	for id in ["nico", "amparo", "vera"]:
		var b := avance(true, true, 5)
		b["5"].tripulacion.erase(id)
		ok(not Logros.completo(n, b, IDS, true), "si cae %s, tampoco" % id.capitalize())
	var a := avance(true, true, 5)
	a.erase("1")
	ok(not Logros.completo(n, a, IDS, true), "empezada en el 2, la partida no sirve")
	ok(Logros.conseguidos().is_empty() and Logros.conseguir("nuevoOficio") and Logros.conseguidos().has("nuevoOficio") and not Logros.conseguir("nuevoOficio"), "un logro se consigue una vez y queda guardado")
	limpiar()
	# la cosecha completa: dos cajas por cada cantero que no empieza infestado
	var c: Dictionary = el("cosechaCompleta")
	var sala: Dictionary = Game.create_game(Data.chapter("chapter_cosecha"), 1)
	ok(int(c.steps[0].n) == 2 * Game.beds_in(sala, "sano") and Game.beds_in(sala, "sano") == 6, "pide todas las que se pueden salvar: %d" % c.steps[0].n)
	for b in sala.canteros:
		if b.estado == "sano": ok(int(b.madura) < int(sala.coloso.sale), "%s madura antes de que pase el perforador" % b.name)
	ok(not Logros.completo(c, avance(false, false, 2), IDS), "antes de llegar a la sala, falta")
	a = avance(false, false, 4)
	a["3"]["despensa"] = 12
	a["4"]["despensa"] = 9
	ok(Logros.completo(c, a, IDS), "con las doce está, aunque después se coma")
	a["3"]["despensa"] = 11
	ok(not Logros.completo(c, a, IDS), "con once, no")
	# de un solo choque: el perforador mayor cae la primera vez que abre la garganta
	c = el("unSoloChoque")
	a = avance(false, false, 4)
	for caso in [[null, false], [1, true], [2, false]]:
		a["4"].erase("choques")
		if caso[0] != null: a["4"]["choques"] = caso[0]
		ok(Logros.completo(c, a, IDS) == caso[1], "%s choques: %s" % [caso[0], caso[1]])
	a.erase("4")
	ok(not Logros.completo(c, a, IDS), "antes de llegar, falta")


# ---------- por la interfaz ----------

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


func hasta_que(que: Callable, tope: int = 14000) -> bool:
	for i in tope:
		_anotar()
		if que.call():
			return true
		if main.hud.talking() and i % 4 == 0:
			main.hud.avanzar()
		if main.mode == "previa":
			main.seleccionar_personajes()
		if main.hud.riders_open():
			main.hud.listos_para_subir()
		if main.hud.choosing() and i % 4 == 0:
			main.hud.elegir_habilidad(-1)
		await process_frame
	print("  no llegó (quedó en ", main.mode, ")")
	return false


func hasta(modo: String) -> void:
	await hasta_que(func(): return main.mode == modo and not main.hud.talking() and not main.hud.asking())


func dijo(parte: String) -> bool:
	return dichos.any(func(l): return l.contains(parte))


func _textos(n: Node) -> Array:
	var out := []
	for c in n.get_children():
		if c is Label and c.visible:
			out.append(c.text)
		out.append_array(_textos(c))
	return out


func nuevo_capitulo(n: int, legados: Dictionary) -> void:
	main.hud.hide_end()
	main.elegir_campania("cimbel", false)
	main.dejar_legado(1, null)
	for k in legados:
		main.dejar_legado(int(k), legados[k])
	main.elegir_capitulo(n)
	dichos.clear()
	main.new_game(4)
	await hasta("idle")


# Termina el capítulo en juego con ese resultado.
func terminar() -> void:
	main.s.result = "victory"
	main.finish()
	await hasta("over")


func _correr() -> void:
	await cuadros(20)
	var hud = main.hud

	# --- el título ---
	main.elegir_campania("lastre", false)
	await cuadros(5)
	ok(not hud._btn_logros.visible, "Lastre todavía no tiene logros: no hay botón")
	main.elegir_campania("cimbel", false)
	await cuadros(5)
	ok(hud._btn_logros.visible and hud._btn_logros.text == "Logros", "Cimbel sí")
	main._pedido("logros")
	await cuadros(5)
	var tab = hud._logros_plano
	ok(hud.logros_open() and tab.conseguidos().is_empty() and hud._logros_cuenta.text == "0 de 38" and not hud._logros_panel.visible, "con ninguno conseguido, abre en lo que haya en el medio: %s" % [[tab.elegido, hud._logros_cuenta.text]])
	ok(Data.LOGROS.all(func(l): return tab.lugar(tab.elegido).length() <= tab.lugar(str(l.id)).length()) and _textos(hud._logros).all(func(x): return not x.contains("descubrir")), "y no dice nada hasta que se aprieta uno")
	var t := []
	for l in Data.LOGROS:
		t = ficha(str(l.id))
		if not t.has("Sin descubrir") or t.any(func(x): return Data.LOGROS.any(func(o): return x in [str(o.name), str(o.text), str(o.get("pista", ""))])): ok(false, "%s cuenta algo: %s" % [l.id, t])
	ok(t.has("Sin descubrir") and not t.has("Sin conseguir"), "hasta pasar la campaña no dicen ni cómo se llaman: %s" % [t])
	main.atras()
	await cuadros(3)
	ok(hud.logros_open() and not hud._logros_panel.visible, "Esc cierra la ficha")
	main.atras()
	await cuadros(3)
	ok(not hud.logros_open(), "y después los logros")

	# --- el capítulo 1 sin Greta ---
	await nuevo_capitulo(0, {})
	Game._kill(main.s, Game.unit_by_id(main.s, "greta"), [], "combat")
	await terminar()
	t = _textos(hud._fin_logros)
	ok(hud._fin_logros.visible and t.size() == 2 and t[0] == "Logro conseguido: Sala trasera cerrada" and t[1] == str(el("popaCerrada").text), "al terminar el 1, la pantalla del final dice el logro del capítulo, y nada de los que van por la mitad: %s" % [t])
	await nuevo_capitulo(0, {})
	await terminar()
	ok(not hud._fin_logros.visible, "la segunda vez no dice nada")

	# --- el capítulo 3 sin Clara: Vera toma el proyector ---
	var a := avance(true, true, 2)
	await nuevo_capitulo(2, a)
	ok(hud._titulo_nota.text.contains("sin Noemí, Greta y Clara"), "el título dice quién falta: %s" % hud._titulo_nota.text)
	await terminar()
	ok(dijo("Vera: Y otra cosa. El proyector de la operadora sigue en su estuche") and dijo("Acaba de decir que no sabe pelear.") and dichos.has("Vera se cuelga el proyector. La correa todavía tiene la medida de otra persona."), "al final de la cosecha, Vera lo pide")
	t = _textos(hud._fin_logros)
	ok(t.size() == 2 and t[0] == "Logro conseguido: Adiós al árbol" and Logros.conseguidos().has("buenosDias"), "y el logro es el del capítulo; el del 2, que ya venía pasado, está sin aviso: %s" % [t])
	ok(hud._fin_eleccion.text.contains("Vera toma el puesto de Clara"), "la pantalla del final dice que ahora es de la tripulación: %s" % hud._fin_eleccion.text)

	# --- y con las doce cajas en la antesala, la cosecha completa ---
	ok(not t.has("Logro conseguido: Cosecha completa") and not Logros.conseguidos().has("cosechaCompleta"), "sin la comida a salvo no hay logro")
	await nuevo_capitulo(2, a)
	main.s.cajas = []
	for i in 12:
		main.s.cajas.append({"id": "prueba%d" % i, "tipo": "comida", "x": 9 + i % 6, "y": 15 + i / 6, "por": ""})
	await terminar()
	t = _textos(hud._fin_logros)
	ok(t.has("Logro conseguido: Cosecha completa") and t.has(str(el("cosechaCompleta").text)) and Logros.conseguidos().has("cosechaCompleta"), "con las doce, sí, al terminar el capítulo: %s" % [t])

	# --- en el 4 va en el carro, con el señuelo ---
	dichos.clear()
	main._pedido("onward")
	await hasta_que(func(): return main.cap == 3 and main.mode == "busy")
	await hasta("idle")
	ok(main.s.carro.gente[0] == "vera" and main.tablero.views.has("vera") and dijo("Vera: En el estuche de Clara había espuma de sellado."), "en el 4 sube siempre, en el lugar de Clara: %s" % [main.s.carro.gente])

	# --- y si el perforador cae en el primer choque, el logro ---
	Tunel.a_la_sala(main.s)
	main.s.mayor["choques"] = 1
	Game._kill(main.s, Game.unit_by_id(main.s, "mayor"), [], "combat")
	main.tablero.sync_views()
	main.tablero.rebuild()
	main.refresh()
	await terminar()
	t = _textos(hud._fin_logros)
	ok(t.has("Logro conseguido: De un solo choque") and Logros.conseguidos().has("unSoloChoque"), "de un solo choque, al terminar el capítulo: %s" % [t])

	# --- y en el 5 es una más ---
	await nuevo_capitulo(4, avance(true, true, 4))
	var vera = Game.unit_by_id(main.s, "vera")
	ok(vera != null and main.tablero.views.has("vera") and hud._titulo_nota.text.contains("con Vera en la radio"), "en el 5 tiene su pieza en el tablero: %s" % hud._titulo_nota.text)
	ok(dijo("Vera: Tres cajas de comida: es lo que queda en la despensa.") and dijo("Vera. ¿Ya sabe usar el proyector de Clara?") and dijo("Vera: Ayer alumbré la pared."), "sigue repartiendo la comida, y le preguntan por el proyector: %s" % [dichos.filter(func(l): return l.begins_with("Vera"))])
	for u in main.s.units:
		if u.team == "enemy": u.alive = false
	main.tablero.sync_views()
	main.refresh()
	main.click_tile(vera.x, vera.y)
	await cuadros(20)
	main.click_tile(vera.x, vera.y)
	await hasta_que(func(): return hud.menu_open())
	var menu: Array = hud._menu_items.map(func(it): return it.id)
	ok(menu.has("burb") and menu.has("cebo"), "su menú tiene la burbuja y el señuelo: %s" % [menu])
	main.cancel()
	main.cancel()
	await cuadros(5)
	main.ver_detalle(vera)
	await cuadros(60)
	t = _textos(hud._det)
	ok(t.has("Operadora de relevo") and not t.has("Agrónoma"), "su ficha dice el puesto que tomó: %s" % [t.slice(0, 4)])
	main.atras()
	await cuadros(60)
	main.cancel()
	main.cancel()
	await cuadros(5)
	main.show_title()
	main._pedido("logros")
	await cuadros(5)
	t = ficha("nuevoOficio")
	ok(t.has("Sin descubrir") and not t.has("Nuevo oficio"), "la ficha no dice cómo va: %s" % [t])
	var tiene: Array = tab.conseguidos()
	ok(tiene == ["popaCerrada", "buenosDias", "adiosAlArbol", "finDelTunel", "cosechaCompleta", "licenciaDeConducir", "unSoloChoque", "niUnaColumna"] and hud._logros_cuenta.text == "%d de 38" % tiene.size(), "cuatro capítulos pasados, la cosecha completa y los tres del perforador: %s" % [tiene])
	t = ficha("cosechaCompleta")
	ok(t.has("Conseguido") and t.has("Cosecha completa") and t.has(str(el("cosechaCompleta").text)), "el conseguido sí se explica: %s" % [t])
	var hoy := Time.get_datetime_dict_from_system()
	var dia := "El %d de %s de %d, a las " % [hoy.day, hud.MESES[hoy.month - 1], hoy.year]
	ok(t.size() == 6 and t[3].begins_with(dia) and t[4].begins_with("En «La última cosecha», en el turno ") and t[5].begins_with("En pie: Quiroga, ") and t[5].contains(" y ") and not t[5].contains("Greta"), "con cuándo fue, dónde y quiénes seguían en pie: %s" % [t.slice(3)])
	ok(Logros.conseguidos()["cosechaCompleta"].has_all(["cuando", "hora", "capitulo", "turno", "con"]), "eso queda anotado en el archivo: %s" % [Logros.conseguidos()["cosechaCompleta"]])
	ok(hud._como_se_consiguio({}).is_empty() and hud._como_se_consiguio({"cuando": "2026-03-09"}) == ["El 9 de marzo de 2026."] and hud._como_se_consiguio({"con": ["Quiroga"]}) == ["En pie: Quiroga."], "y de los viejos se dice lo que haya")
	hud.close_logros()
	main._pedido("logros")
	await cuadros(3)
	ok(tab.conseguidos().has(tab.elegido) and not hud._logros_panel.visible, "al volver, abre en el último conseguido: %s" % tab.elegido)
	hud.close_logros()

	# --- cae Vera: alguien más hace la cuenta de la comida ---
	await nuevo_capitulo(4, avance(true, true, 4))
	Game._kill(main.s, Game.unit_by_id(main.s, "vera"), [], "combat")
	dichos.clear()
	await terminar()
	ok(not dichos.any(func(x): return x.begins_with("Vera:")) and dijo("Vera era la única que sabía estirar las que quedan."), "si cae, no habla: %s" % [dichos.slice(0, 5)])

	# --- con todos los capítulos pasados, una pista de los que faltan ---
	for l in Logros.del_camino("cimbel"): Logros.conseguir(str(l.id))
	main.show_title()
	main._pedido("logros")
	await cuadros(3)
	for id in ["nuevoOficio", "nemesis", "boquete"]:
		t = ficha(id)
		ok(t.has("Sin conseguir") and t.has(str(el(id).name)) and t.has(str(el(id).pista)) and not t.has(str(el(id).text)) and not t.has("Sin descubrir"), "con la campaña pasada, el nombre y una pista: %s" % [t])
	hud.close_logros()

	# --- Clara cae en medio del 5: Vera deja la mesa ---
	await nuevo_capitulo(4, avance(false, false, 4))
	ok(Game.unit_by_id(main.s, "vera") == null and dijo("Vera: Tres cajas de comida") and not dijo("proyector de Clara"), "con Clara viva, Vera solo reparte")
	var ev := []
	Game._kill(main.s, Game.unit_by_id(main.s, "clara"), ev, "combat")
	dichos.clear()
	main.set_mode("busy")
	main.play(ev)
	await hasta_que(func(): return dijo("Vera: Su proyector sigue encendido."), 6000)
	ok(dijo("Clara: Sigo transmitiendo…") and dijo("Vera: Su proyector sigue encendido. Alguien tiene que sostenerlo."), "cae Clara y Vera toma el proyector: %s" % [dichos])
	await hasta_que(func(): return not main.hud.talking())
	await cuadros(200)
	main.set_mode("idle")

	# --- una campaña que sí termina: el logro se consigue ---
	var campania: Dictionary = main.campania.duplicate(true)
	campania["termina"] = true
	campania.capitulos = campania.capitulos.slice(0, 5)          # acá termina en el quinto
	hud.hide_end()
	main.elegir_campania("cimbel", false)
	main.campania = campania
	var todo := avance(true, true, 4)
	main.dejar_legado(1, null)
	for k in todo: main.dejar_legado(int(k), todo[k])
	main.elegir_capitulo(4)
	main.new_game(4)
	await hasta("idle")
	await terminar()
	t = _textos(hud._fin_logros)
	ok(t.has("Logro conseguido: Nuevo oficio") and Logros.conseguidos().has("nuevoOficio"), "con un final, el logro queda conseguido: %s" % [t])
	hud.hide_end()
	main.dejar_legado(1, null)
	main.show_title()
	main._pedido("logros")
	await cuadros(3)
	t = ficha("nuevoOficio")
	ok(t.has("Conseguido") and t.has(str(el("nuevoOficio").text)) and tab.conseguidos().has("nuevoOficio"), "y no se pierde al empezar otra partida: %s" % [t])

	limpiar()
	print("\nlos relevos y el logro: %d comprobaciones, %d fallas" % [cuenta, fallas])
	quit(1 if fallas > 0 else 0)
