extends SceneTree
# La sala de agricultura (Cimbel, capítulo 3) jugada por la interfaz: el título, el puente y
# la alarma de Vera, el marcador, el consejo de Vera al tocarla, cosechar, cargar, pasar y
# soltar cajas, quemar un cantero, la plaga que avanza, el temblor, el perforador que cruza
# la sala, la compuerta que se cierra, la rama del árbol, la pantalla del final, lo que
# pasa al capítulo que sigue y el guardado. Las reglas solas se prueban en cosecha.gd.
#
#   godot --headless --path godot --fixed-fps 60 --script res://tests/huerta.gd

const Game = preload("res://src/core/game.gd")
const Data = preload("res://src/data/data.gd")
const Reglas = preload("res://tests/cosecha.gd")

const ARCHIVOS := ["user://cimbel.avance.v1.json", "user://cimbel.cap1.v1.json", "user://cimbel.cap2.v1.json", "user://cimbel.cosecha.v1.json", "user://cimbel.cap3.v1.json"]
const RAMA := "¿Qué hace Vera con la rama?"
const RACION := "¿Cuánta comida se reparte?"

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
func hasta(modo: String, tope: int = 14000) -> void:
	for i in tope:
		_anotar()
		if main.mode == modo and not main.hud.talking() and not main.hud.asking():
			return
		if main.hud.talking() and i % 4 == 0:
			main.hud.avanzar()
		if main.hud.riders_open():
			main.hud.listos_para_subir()
		if main.hud.choosing() and i % 4 == 0:
			_elegir()
		await process_frame
	print("no llegó al modo ", modo, " (quedó en ", main.mode, ")")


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
		if main.hud.riders_open():
			main.hud.listos_para_subir()
		if main.hud.choosing() and i % 4 == 0:
			_elegir()
		await process_frame
	return false


func dijo(parte: String) -> bool:
	return dichos.any(func(l): return l.contains(parte))


func marcador() -> String:
	return " | ".join(main.hud._marcador.filas.map(func(f): return (f.texto + " " + str(f.get("valor", ""))).strip_edges()))


func cabecera() -> Array:
	return _textos(main.hud._menu_cab)


func menu() -> Array:
	return main.hud._menu_items.map(func(it): return it.id)


func rotulo(id: String) -> String:
	for it in main.hud._menu_items:
		if it.id == id:
			return it.texto
	return ""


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


# Elige una pieza y abre su menú en la casilla donde está.
func menu_de(id: String) -> void:
	var u: Dictionary = Game.unit_by_id(main.s, id)
	main.click_tile(u.x, u.y)
	await cuadros(20)
	main.click_tile(u.x, u.y)
	await hasta_que(func(): return main.hud.menu_open())


# Una partida nueva del capítulo 3, ya pasada la charla y sin enjambre suelto.
func empezar(semilla: int, legado = null) -> void:
	main.hud.hide_end()
	main.elegir_campania("cimbel", false)
	main.dejar_legado(2, legado)
	main.elegir_capitulo(2)
	dichos.clear()
	preguntas.clear()
	main.new_game(semilla)
	await hasta("idle")
	sin_enjambre()


func cantero(id: String) -> Dictionary:
	return Game.bed_by_id(main.s, id)


# Pasa el turno y espera a que vuelva a tocarle a la tripulación (o a que termine).
func pasar() -> void:
	var antes: int = main.s.turn
	main.end_turn()
	await hasta_que(func(): return main.s.turn > antes or main.s.result != null)
	if main.s.result == null:
		await hasta("idle")


func _correr() -> void:
	await cuadros(20)
	var hud = main.hud
	var tab = main.tablero

	# --- el título ---
	main.elegir_campania("cimbel", false)
	await cuadros(5)
	main._pedido("cap_2")
	await cuadros(5)
	ok(main.cap == 2 and main.chapter.id == "cosecha" and main.s.get("kind") == "cosecha", "elegir el capítulo 3 carga la sala de agricultura")
	ok(hud._titulo_ante.text == "CAPÍTULO 3" and hud._titulo_sub.text == "La última cosecha" and hud._titulo_txt.text.contains("sala de agricultura"), "con su título")
	ok(hud._titulo_nota.visible and hud._titulo_nota.text.contains("tripulación entera"), "y avisa que va sin partida anterior: %s" % hud._titulo_nota.text)

	# --- el puente, la alarma y la sala ---
	dichos.clear()
	main.new_game(7)
	await hasta_que(func(): return hud.talking() and hud._dlg_txt.text.begins_with("Puente de mando"))
	ok(hud.telon_open() and hud._telon_lugar.text == "Puente de mando", "arranca de retrato a retrato: %s" % hud._telon_lugar.text)
	await hasta_que(func(): return hud.talking() and hud._dlg_txt.text.begins_with("Sala de agricultura"))
	await cuadros(40)
	ok(not hud.telon_open(), "después se levanta el telón sobre la sala")
	await hasta("idle")
	var s: Dictionary = main.s
	ok(dijo("Ibarra: Capitán, repasé el registro de alarmas.") and dijo("Ibarra: Ya está anotado. Le estoy preguntando por qué.") and dichos.has("El capitán mira la pantalla apagada de la radio. No contesta."), "Ibarra pregunta y el capitán no contesta")
	ok(dijo("Vera: Puente, habla Vera, de agricultura.") and dijo("Nico: ¿Vera está despierta?") and dijo("Nunca durmió."), "los corta la alarma de Vera, y se dice por qué no estaba con los demás")
	ok(not dichos.any(func(l): return l.contains("{")), "no queda ningún dato sin completar")
	ok(Game.unit_by_id(s, "vera") == null and tab.huerta._vera != null, "Vera está en la sala y no es una pieza que se mueva")
	ok(tab.huerta._tronco != null and tab.huerta._ramitas.multimesh.visible_instance_count > 400, "el árbol está en pie")
	var m := marcador()
	ok(m.contains("Comida a salvo 0") and m.contains("Canteros sanos 6") and m.contains("Canteros infestados 2") and not m.contains("njambre"), "el marcador: %s" % m)
	ok(hud._aviso.visible and hud._aviso_txt.text.contains("cosecharlo") and hud._aviso_txt.text.contains("Vera"), "el primer turno explica qué hacer: %s" % hud._aviso_txt.text)

	# --- Vera aconseja ---
	dichos.clear()
	main.click_tile(7, 16)
	await hasta_que(func(): return hud.talking())
	await hasta("idle")
	ok(dijo("Vera: Listo para cosechar, a dos cajas: el trigo.") and dijo("Vera: Al final de este turno va a nacer algo de aquí: el maíz.") and dichos.size() == 3, "al tocarla dice qué conviene, en tres frases: %s" % [dichos])

	# --- cosechar ---
	sin_enjambre()
	var nico := llevar("nico", 11, 3)
	await menu_de("nico")
	ok(menu().has("cosechar") and rotulo("cosechar") == "Cosechar: trigo", "parado en un cantero sano, el menú ofrece cosecharlo: %s" % [menu()])
	main.pick_menu("cosechar")
	await hasta("idle")
	ok(cantero("trigo").estado == "cosechado" and s.cajas.size() == 2 and nico.has("carga"), "el trigo maduro da dos cajas: una en brazos y otra a sus pies")
	ok(tab._cajas.size() == 2 and marcador().contains("Cajas sin llegar a la antesala 2") and marcador().contains("Canteros sanos 5"), "el tablero y el marcador las cuentan: %s" % marcador())
	var dante := llevar("dante", 11, 4)
	Game.unit_by_id(s, "nico").acted = false
	await menu_de("nico")
	ok(menu().has("pasar") and not menu().has("cosechar") and not menu().has("attack"), "con la caja en brazos puede pasarla, y no pelea ni cosecha: %s" % [menu()])
	main.pick_menu("pasar")
	if main.mode == "target":
		main.click_tile(11, 4)
	await hasta_que(func(): return dante.has("carga"))
	await hasta("idle")
	ok(dante.has("carga") and not nico.has("carga"), "la caja pasa a Dante")
	# --- tomar: el que llega al lado de quien lleva una caja se la puede sacar de las manos ---
	var maidana := llevar("maidana", 12, 4)
	await menu_de("maidana")
	ok(menu() == ["tomar", "wait", "cancel"] and rotulo("tomar") == "Tomar la caja", "al lado de Dante, que lleva una caja, Maidana la puede tomar: %s" % [menu()])
	main.pick_menu("tomar")
	await hasta_que(func(): return maidana.has("carga"))
	await hasta("idle")
	ok(maidana.has("carga") and not dante.has("carga") and maidana.acted and not dante.acted, "la toma: gasta su turno, y Dante sigue libre")
	maidana.acted = false
	await menu_de("maidana")
	ok(menu() == ["wait", "soltar", "pasar", "cancel"], "con una caja y nada más que dejarla o pasarla, lo primero es quedarse quieto: %s" % [menu()])
	main.pick_menu("pasar")
	await hasta_que(func(): return dante.has("carga"))
	await hasta("idle")
	llevar("maidana", 1, 9)
	nico.acted = false
	await menu_de("nico")
	ok(menu().has("cargar"), "la otra sigue en el piso, y se puede cargar: %s" % [menu()])
	main.pick_menu("cargar")
	await hasta("idle")
	ok(nico.has("carga"), "Nico carga la otra")

	# --- la antesala ---
	dante.acted = false
	llevar("dante", 10, 14)
	await menu_de("dante")
	ok(not menu().has("soltar") and cabecera().any(func(l): return l.contains("En el umbral")), "en el umbral, donde baja la compuerta, no se puede dejar la caja: %s %s" % [menu(), cabecera()])
	main.pick_menu("cancel")
	main.cancel()
	await hasta("idle")
	ok(marcador().contains("Cajas sin llegar a la antesala 2"), "y ahí todavía no cuenta: %s" % marcador())
	llevar("dante", 9, 15)
	await menu_de("dante")
	ok(cabecera().any(func(l): return l.contains("ya cuenta como comida a salvo")) and marcador().contains("Comida a salvo 1"), "en la antesala cuenta aunque la tenga en brazos: %s" % [cabecera()])
	main.pick_menu("soltar")
	await hasta("idle")
	ok(not dante.has("carga") and Game.food_of(s) == 1 and marcador().contains("Comida a salvo 1"), "en la antesala la caja está a salvo: %s" % marcador())
	nico.acted = false
	llevar("nico", 9, 15)
	llevar("dante", 10, 15)
	await menu_de("nico")
	ok(menu().has("soltar"), "se pueden apilar en la misma casilla: %s" % [menu()])
	main.pick_menu("soltar")
	await hasta("idle")
	ok(Game.food_of(s) == 2 and tab._cajas.size() == 2, "dos cajas a salvo")

	# --- quemar ---
	var greta := llevar("greta", 5, 4)
	var b0 := Reglas.bicho(s, "roedor", 5, 3)
	tab.sync_views()
	await menu_de("greta")
	ok(menu().has("quemar") and rotulo("quemar") == "Quemar: maíz", "junto a un cantero infestado, Greta puede quemarlo: %s" % [menu()])
	main.pick_menu("quemar")
	await hasta("idle")
	ok(cantero("maiz").estado == "quemado" and greta.acted and not b0.alive, "el maíz arde, con el roedor adentro")
	ok(marcador().contains("Canteros infestados 1"), "y el marcador lo descuenta: %s" % marcador())

	# parado encima, o con alguien adentro, se puede igual: pero antes avisa a quién alcanza
	var ibarra := llevar("ibarra", 17, 3)
	var clara := llevar("clara", 18, 2)
	ibarra.acted = false
	ibarra.hp = ibarra.maxhp
	clara.hp = clara.maxhp
	tab.sync_views()
	await menu_de("ibarra")
	ok(menu().has("quemar") and main.hud._menu_items.any(func(it): return it.id == "quemar" and it.nota == "alcanza a la tripulación"), "cualquiera puede quemar, y el menú avisa que hay alguien encima: %s" % [menu()])
	main.pick_menu("quemar")
	await cuadros(5)
	ok(main.hud.asking() and main.hud._preg_txt.text.contains("Ibarra (de %d a %d de vida)" % [ibarra.maxhp, ibarra.maxhp - 8]) and main.hud._preg_txt.text.contains("Clara"), "pregunta antes: %s" % main.hud._preg_txt.text)
	main.hud.responder(false)
	await cuadros(5)
	ok(main.mode == "menu" and cantero("frijoles").estado == "infestado" and not ibarra.acted, "al arrepentirse vuelve al menú, sin gastar nada")
	main.pick_menu("quemar")
	await cuadros(5)
	main.hud.responder(true)
	await hasta("idle")
	ok(cantero("frijoles").estado == "quemado" and ibarra.hp == ibarra.maxhp - 8 and clara.hp == clara.maxhp - 8 and tab.views["clara"].hp == clara.hp, "y si se confirma, el fuego los lastima a los dos")
	Game._poner_estado(s, cantero("frijoles"), "infestado")
	tab.huerta.sincronizar()

	# --- la plaga avanza ---
	sin_enjambre()
	for id in ["quiroga", "ibarra", "maidana", "noemi", "greta", "clara", "nico", "dante"]:
		llevar(id, 8 + ["quiroga", "ibarra", "maidana", "noemi", "greta", "clara", "nico", "dante"].find(id), 15)
	cantero("frijoles").sale = 99
	var roe := Reglas.bicho(s, "roedor", 4, 7)
	tab.sync_views()
	await pasar()
	ok(cantero("tomates").mordido and tab.huerta._visto["tomates"].mordido, "un cantero con un bicho adentro queda mordido")
	dichos.clear()
	main.click_tile(6, 16)
	await hasta_que(func(): return hud.talking())
	await hasta("idle")
	ok(dijo("Vera: Lo más urgente: los tomates."), "y Vera avisa cuál es el urgente: %s" % [dichos])
	roe.x = 4; roe.y = 7; roe.hp = roe.maxhp
	tab.sync_views()
	await pasar()
	ok(cantero("tomates").estado == "infestado", "si sigue ahí al turno siguiente, se infesta")

	# --- el guardado ---
	main.show_title()
	await cuadros(5)
	ok(hud.continue_offered(), "el título ofrece continuar la partida a medias")
	main._pedido("continue")
	await hasta("idle")
	s = main.s
	ok(s.get("kind") == "cosecha" and int(s.turn) == 3 and Game.food_of(s) == 2 and cantero("trigo").estado == "cosechado" and cantero("tomates").estado == "infestado", "la partida guardada vuelve como estaba")
	ok(tab._cajas.size() == 2 and marcador().contains("Comida a salvo 2"), "con sus cajas y su marcador: %s" % marcador())

	# --- el temblor ---
	for b in s.canteros:
		b.sale = 99
	sin_enjambre()
	s.turn = 5
	dichos.clear()
	await pasar()
	ok(int(s.turn) == 6 and dijo("El piso tiembla.") and dijo("Vera: Las raíces se están moviendo."), "en el turno 6 tiembla el piso: %s" % [dichos])
	ok(not marcador().contains("casco") and not marcador().contains("Cruza") and tab.huerta._grietas.mesh.get_surface_count() == 0, "y nada más: ni cuenta ni marcas. %s" % marcador())
	sin_enjambre()
	await pasar()
	sin_enjambre()
	dichos.clear()
	await pasar()
	ok(int(s.turn) == 8 and dijo("El casco se abre como si fuera papel.") and dijo("Quiroga: Eso no se pelea. Despejen el centro."), "en el 8 rompe el casco: %s" % [dichos])
	ok(marcador().contains("Cruza la sala al final de este turno") and tab.huerta._s_coloso > 0.0, "y queda asomado")
	ok(tab.huerta._grietas.mesh.get_surface_count() > 0, "y recién ahí se marca por dónde va a cruzar y dónde va a caer el árbol")
	sin_enjambre()

	# --- cruza ---
	clara = llevar("clara", 11, 5)
	var vida: int = clara.hp
	dichos.clear()
	await pasar()
	ok(s.flags.get("arrasada", false) and clara.alive and clara.hp < vida, "al cruzar hiere a quien quedó en el camino, y no lo mata: %d de %d" % [clara.hp, vida])
	ok(not s.canteros.any(func(b): return b.estado == "sano" or b.estado == "infestado") and dijo("Vera: Cortó el riego y rajó el casco.") and dijo("Greta: La sala pierde aire."), "se pierde todo lo que quedaba: %s" % [dichos])
	ok(marcador().contains("La compuerta se cierra en 4 turnos") and not marcador().contains("Canteros sanos"), "y empieza la cuenta de la compuerta: %s" % marcador())
	ok(Game.food_of(s) == 2, "lo que estaba en la antesala sigue ahí")
	dichos.clear()
	main.click_tile(7, 16)
	await hasta_que(func(): return hud.talking())
	await hasta("idle")
	ok(dijo("Vera: Vuelvan. La compuerta se cierra en 4 turnos"), "Vera los llama: %s" % [dichos])

	# --- la compuerta y la rama ---
	respuestas[RAMA] = 1
	llevar("clara", 8, 16)
	llevar("dante", 5, 5)
	s.coloso.cierra = s.turn
	sin_enjambre()
	dichos.clear()
	preguntas.clear()
	main._pedido("end")
	await cuadros(5)
	ok(hud.asking() and hud._preg_txt.text.contains("falta salir uno: Dante"), "antes de cerrar con alguien adentro, pregunta: %s" % hud._preg_txt.text)
	hud.responder(false)
	await cuadros(5)
	ok(main.mode == "idle" and s.result == null, "y se puede seguir jugando")
	main._pedido("end")
	await cuadros(5)
	hud.responder(true)
	await hasta("over")
	ok(s.result == "victory" and not Game.unit_by_id(s, "dante").alive, "la compuerta se cierra, y quien quedó adentro no vuelve")
	ok(dijo("Faltan los que quedaron adentro.") and dijo("Vera: Dos cajas. No alcanza para todos los días."), "se cuenta a la gente y la comida: %s" % [dichos.slice(0, 6)])
	ok(dijo("Ibarra: Debajo de esto está la bodega.") and dichos.has("Todos miran al capitán. El capitán mira el hoyo.") and dijo("Ibarra: Capitán. Sigo esperando la respuesta."), "el perforador siguió hacia la bodega, y la pregunta sigue sin respuesta")
	ok(preguntas == [RAMA] and ofrecido[RAMA].has("Que dé fruto") and ofrecido[RAMA].has("Que dé medicina") and ofrecido[RAMA].has("Que dé aire") and dijo("Vera: Medicina, entonces."), "se decide para qué es la rama: %s" % [preguntas])
	ok(not dichos.any(func(l): return l.contains("{")), "sin datos sin completar")
	ok(hud.end_open() and hud._fin_titulo.text == "Sala perdida" and hud._fin_antetitulo.text == "CIMBEL · LA ÚLTIMA COSECHA" and hud._fin_txt.text.contains("quedaron 2 cajas"), "la pantalla del final: %s" % hud._fin_txt.text)
	ok(hud._fin_eleccion.text.contains("Quedó del otro lado de la compuerta: Dante.") and hud._fin_eleccion.text.contains("sale medicina") and hud._fin_eleccion.text.contains("Nico no le perdona al capitán la muerte de su hermano"), "a quién costó y para qué quedó la rama: %s" % hud._fin_eleccion.text)
	ok(hud.onward_offered() and hud._fin_sigue.text == "Seguir al capítulo 4", "y se puede seguir al 4: %s" % hud._fin_sigue.text)
	var l = main.legado_de(3)
	ok(l != null and int(l.despensa) == 2 and l.rama == "medicina" and l.caidos.any(func(c): return c.id == "dante") and l.tripulacion.has("clara"), "el legado lleva la despensa, la rama y las bajas")

	# --- y sigue en el capítulo 4 ---
	dichos.clear()
	preguntas.clear()
	respuestas[RACION] = 0
	main._pedido("onward")
	await hasta_que(func(): return main.cap == 3 and main.mode == "busy")
	await hasta("idle")
	s = main.s
	ok(main.chapter.id == "tunel" and preguntas.has(RACION) and dijo("Vera: Antes hay que comer algo. En la despensa hay dos cajas"), "en el que sigue, Vera reparte: %s" % [preguntas])
	var q: Dictionary = Game.unit_by_id(s, "quiroga")
	ok(int(s.despensa) == 0 and q.hp == q.maxhp and int(q.get("comida", 0)) == Game.BIEN_COMIDO, "la ración entera gasta las dos y da vida de más")
	ok(int(q.get("adre", 0)) == 1, "y la rama le da a cada uno su dosis")

	# --- sin Greta: la charla es otra, y quema cualquiera ---
	await empezar(5, Reglas.legado_con(["greta", "quiroga"]))
	s = main.s
	ok(dijo("Al margen de cada una de esas cuatro, el capitán escribió la misma palabra. «Previsto».") and dijo("Vera: Tomen una bengala cada uno y enciéndanlo desde afuera. El fuego no distingue: si hay alguien sobre el cantero, también se quema.") and not dijo("Quiroga:") and not dijo("Greta:"), "sin el capitán ni Greta, la charla es otra")
	for b in s.canteros:
		b.sale = 99
	nico = llevar("nico", 5, 4)
	await menu_de("nico")
	main.pick_menu("quemar")
	await hasta("idle")
	ok(cantero("maiz").estado == "quemado", "Nico lo quema en un turno")

	limpiar()
	print("\nla sala de agricultura, por la interfaz: %d comprobaciones, %d fallas" % [cuenta, fallas])
	quit(1 if fallas > 0 else 0)


func _textos(n: Node) -> Array:
	var out := []
	for c in n.get_children():
		if c is Label and c.visible:
			out.append(c.text)
		out.append_array(_textos(c))
	return out
