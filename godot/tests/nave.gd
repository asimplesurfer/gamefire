extends SceneTree
# La sala de popa (campaña Cimbel) jugada por la interfaz: elegir la campaña, el icono
# del arma, sellar una abertura desde el menú, el aviso de la primera racha (diálogo,
# anclajes encendidos), la racha que arrastra, la retirada con su confirmación y la
# pantalla final. Las reglas solas se prueban en popa.gd.
#
#   godot --headless --path godot --fixed-fps 60 --script res://tests/nave.gd

const Game = preload("res://src/core/game.gd")
const Arma = preload("res://src/ui/arma.gd")

var main: Node
var fallas := 0
var cuenta := 0


# Lo que deja guardado Cimbel. Si quedara de una corrida anterior, la campaña arrancaría en
# el capítulo 2 (el título va al capítulo más avanzado al que se llegó).
const ARCHIVOS := ["user://cimbel.avance.v1.json", "user://cimbel.cap1.v1.json", "user://cimbel.cap2.v1.json", "user://cimbel.cosecha.v1.json", "user://cimbel.cap3.v1.json"]


func limpiar() -> void:
	for a in ARCHIVOS:
		if FileAccess.file_exists(a):
			DirAccess.remove_absolute(a)


func _initialize() -> void:
	limpiar()
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	RenderingServer.render_loop_enabled = false        # no dibuja: solo importa la lógica. Necesita --fixed-fps 60
	_correr()


func ok(cond: bool, que: String) -> void:
	cuenta += 1
	print("  %s  %s" % ["bien " if cond else "FALLA", que])
	if not cond:
		fallas += 1


func cuadros(n: int) -> void:
	for i in n:
		await process_frame


# espera a que el juego quede en un modo, pasando los diálogos
func hasta(modo: String, tope: int = 9000) -> void:
	for i in tope:
		if main.mode == modo and not main.hud.talking():
			return
		if main.hud.talking() and i % 4 == 0:
			main.hud.avanzar()
		if main.hud.choosing() and i % 4 == 0:
			main.hud.elegir_habilidad()
		await process_frame
	print("no llegó al modo ", modo, " (quedó en ", main.mode, ")")


# Muestra unos eventos como los muestra el juego, pasando lo que espere a que el jugador siga.
func jugar(eventos: Array) -> void:
	var hecho := [false]
	var correr := func():
		await main.play(eventos)
		hecho[0] = true
	correr.call()
	for i in 9000:
		if hecho[0]:
			return
		if main.hud.talking() and i % 4 == 0:
			main.hud.avanzar()
		await process_frame
	print("los eventos no terminaron de mostrarse")


# espera a que pase algo (o se rinde)
func hasta_que(que: Callable, tope: int = 4000) -> bool:
	for i in tope:
		if que.call():
			return true
		if main.hud.banner_waiting() and i % 4 == 0:   # los carteles del medio esperan a que se los pase
			main.hud.avanzar()
		await process_frame
	return false


# Un bicho de prueba en (x, y): lento y sin fuerza. Con vida 1 cae de un golpe.
func presa(id: String, cls: String, x: int, y: int, vida: int = 0) -> Dictionary:
	var u: Dictionary = Game._make_unit({"id": id, "cls": cls, "team": "enemy", "x": x, "y": y, "ai": "hunt"}, 0)
	u.spd = 0
	u.str = 0
	if vida > 0:
		u.hp = vida
	main.s.units.append(u)
	main.tablero.sync_views()
	main.refresh()
	return u


# Una sala nueva sin enjambre, para probar una cosa sola.
func sala_vacia(semilla: int) -> Dictionary:
	main.hud.hide_end()
	main.new_game(semilla)
	await hasta("idle")
	for u in main.s.units:
		if u.team == "enemy":
			u.alive = false
	main.tablero.sync_views()
	main.refresh()
	return main.s


func _tecla(codigo: Key) -> InputEventKey:
	var e := InputEventKey.new()
	e.keycode = codigo
	e.pressed = true
	return e


# Todo lo que dicen las etiquetas de adentro de n.
func _textos(n: Node) -> String:
	return " ".join(n.find_children("*", "Label", true, false).map(func(l): return l.text))


# ¿sonó alguna vez?
func sonido_de(nombre: String) -> bool:
	return int(main.sonido.cuenta.get(nombre, 0)) > 0


func marcador() -> String:
	return " | ".join(main.hud._marcador.filas.map(func(f): return (f.texto + " " + f.get("valor", "")).strip_edges()))


func ids_del_menu() -> Array:
	return main.hud._menu_items.map(func(it): return it.id)


func texto_del_menu(id: String) -> String:
	for it in main.hud._menu_items:
		if it.id == id:
			return it.texto
	return ""


# Deja a una pieza en otra casilla, sin gastar su turno.
func llevar(id: String, x: int, y: int) -> Dictionary:
	var u: Dictionary = Game.unit_by_id(main.s, id)
	u.x = x
	u.y = y
	main.tablero.sync_views()
	main.refresh()
	return u


func _jugar(eventos: Array, fin: Array) -> void:
	await main.play(eventos)
	fin[0] = true


func _correr() -> void:
	await cuadros(20)
	var hud = main.hud
	var tab = main.tablero

	# --- la campaña ---
	ok(main.campania.id == "lastre" and hud._titulo_nombre.text == "LASTRE", "el juego arranca en Lastre")
	ok(hud._btn_camp.size() == 2, "el título ofrece las dos campañas")
	main.elegir_campania("cimbel", false)
	await cuadros(10)
	ok(main.campania.id == "cimbel" and main.chapter.id == "nave1", "elegir Cimbel carga la sala de popa")
	ok(hud._titulo_nombre.text == "CIMBEL" and hud._titulo_sub.text == "El quinto golpe", "y el título cambia")
	ok(hud.title_open() and main.mode == "title", "sigue en la pantalla de título")
	main.clear_save()

	main.new_game(7)
	await hasta("idle")
	var s: Dictionary = main.s
	ok(s.has("kind") and s.turn == 1 and main.mode == "idle", "Empezar abre el turno 1 de la sala")
	ok(hud._cartel_txt.text == "Turno 1" and hud._cartel_sub.text.contains("Aberturas sin sellar: 4"), "el cartel del turno cuenta las aberturas")
	ok(hud.toast_open() and not hud._aviso_txt.text.contains("Tocá"), "el aviso del primer turno está en neutro")
	ok(not tab.aviso_racha and not tab.en_alarma() and tab.alerta == 0.0 and not sonido_de("sirena"), "todavía no hay aviso de racha, ni alarma")
	ok(hud._marcador.visible and marcador().contains("Sellar las aberturas 0/4") and marcador().contains("Limpiar la sala") and marcador().contains("o retirarse por el pasillo"), "arriba a la derecha está el objetivo: sellar, limpiar o retirarse (%s)" % marcador())
	ok(not marcador().contains("escompresión") and not hud._cartel_sub.text.contains("escompresión"), "de la racha todavía no se dice nada")
	ok(Rect2(Vector2.ZERO, hud._raiz.size).encloses(hud._marcador.get_global_rect()) and hud._marcador.get_global_rect().end.x > hud._raiz.size.x - 40, "y entra en la pantalla, contra el borde derecho")
	ok(Game.unit_by_id(s, "quiroga").look == "quiroga" and tab._piezas.has("quiroga") and tab._piezas.has("cortador"), "la tripulación y el enjambre tienen sus piezas")

	# --- el icono del arma ---
	var maidana: Dictionary = Game.unit_by_id(s, "maidana")
	ok(Arma.de(Game.weapon_of(maidana)) == "lanzaDoble" and Arma.de(Game.weapon_of(Game.unit_by_id(s, "noemi"))) == "pistola" and Arma.de(Game.weapon_of(Game.unit_by_id(s, "greta"))) == "soplete", "cada arma tiene su icono")
	main.click_tile(maidana.x, maidana.y)
	await cuadros(40)
	ok(main.mode == "move" and hud.unit_open() and hud._arma_icono.visible and hud._arma_icono.icono == "lanzaDoble", "la ficha muestra el icono del arma junto a la vida")
	ok(hud._arma_icono.get_parent() == hud._pv.get_parent(), "en el mismo renglón que la vida")
	main.atras()
	await cuadros(20)

	# --- sellar desde el menú ---
	# sin enjambre a la vista, para que nada se cruce
	for u in s.units:
		if u.team == "enemy":
			u.alive = false
	var greta: Dictionary = llevar("greta", 2, 7)
	await cuadros(5)
	main.click_tile(greta.x, greta.y)
	await cuadros(20)
	ok(main.mode == "move" and tab.hl.targets != null and tab.hl.targets.has([0, 8]), "con Greta elegida se marcan las aberturas que alcanza")
	main.click_tile(1, 8)
	await hasta("menu")
	ok(ids_del_menu().has("seal") and texto_del_menu("seal") == "Sellar la abertura", "junto a una abertura el menú ofrece Sellar")
	ok(not ids_del_menu().has("escape"), "y no Retirarse, lejos del pasillo")
	main.pick_menu("seal")
	await hasta("idle")
	var b0: Dictionary = Game.breach_at(s, 0, 8)
	ok(not b0.open and s.tiles[8][0] == "b", "Sellar cierra la abertura")
	ok(Game.open_breaches(s).size() == 3 and greta.acted, "quedan tres y Greta ya actuó")

	# tocar la abertura con Greta elegida: va y suelda
	main.end_turn()
	await hasta("idle")
	ok(s.turn == 2, "turno 2")
	for u in s.units:
		if u.team == "enemy":
			u.alive = false
	llevar("greta", 2, 4)
	tab.sync_views()
	main.click_tile(2, 4)
	await cuadros(20)
	main.click_tile(0, 2)
	await hasta("idle")
	ok(not Game.breach_at(s, 0, 2).open, "tocar una abertura con Greta elegida la sella")

	# --- la lanza que atraviesa: un solo lanzazo, los dos a la vez ---
	var par: Array = s.units.filter(func(u): return u.cls == "cortador").slice(0, 2)
	for k in 2:
		par[k].alive = true
		par[k].x = 8 + k
		par[k].y = 5
		par[k].hp = 30
		par[k].maxhp = 30
		par[k].skl = -40                                 # que la respuesta no estorbe
	maidana = llevar("maidana", 7, 5)
	maidana.skl = 60
	maidana.acted = false
	tab.sync_views()
	var idas := 0
	var antes: Vector2 = Vector2(tab.views["maidana"].ox, tab.views["maidana"].oz)
	var bajo := [-1, -1]                                 # en qué cuadro le baja la vida a cada uno
	var hojas := 0
	var fin := [false]
	_jugar(Game.act_attack(s, maidana, par[0]), fin)
	for i in 2000:
		var ahora := Vector2(tab.views["maidana"].ox, tab.views["maidana"].oz)
		if ahora.length() > 0.3 and antes.length() <= 0.3:
			idas += 1
		antes = ahora
		for k in 2:
			if bajo[k] < 0 and tab.views[par[k].id].hp < 30:
				bajo[k] = i
		hojas = maxi(hojas, tab._fx.filter(func(f): return f.type == "lanza").size())
		if fin[0]:
			break
		await process_frame
	ok(fin[0] and idas == 1, "Maidana se tira una sola vez (%d)" % idas)
	ok(bajo[0] >= 0 and bajo[0] == bajo[1], "y los dos reciben el golpe en el mismo instante: %s" % [bajo])
	ok(hojas == 1, "con una sola hoja de luz que los cruza")
	for u in par:
		u.alive = false
	await hasta("idle")

	# --- el aviso de la primera racha ---
	main.end_turn()
	var hablo := false
	var quien := {}
	for i in 9000:
		if hud.talking():
			hablo = true
			quien[hud._dlg_nombre.text] = true
			if i % 4 == 0:
				hud.avanzar()
		if main.mode == "idle" and s.turn == 3 and not hud.talking():
			break
		await process_frame
	ok(s.turn == 3 and Game.gust_in(s) == 0, "turno 3: la racha sopla al final")
	ok(hablo and quien.has("Greta") and quien.has("Quiroga"), "antes de la primera racha hablan Greta y el capitán")
	ok(s.flags.get("sawGust", false), "y queda anotado que ya se vio")
	ok(tab.aviso_racha, "los anclajes quedan encendidos")
	await cuadros(60)
	ok(tab.en_alarma() and tab.alerta == 1.0 and tab._mat_tops.get_shader_parameter("alerta") == 1.0, "toda la sala queda en rojo")
	ok(sonido_de("sirena"), "y suena la sirena")
	var toques: int = main.sonido.cuenta.sirena
	await cuadros(1200)
	ok(main.sonido.cuenta.sirena > toques and main.sonido.cuenta.sirena <= toques + 4, "que sigue de fondo, espaciada, mientras se piensa el turno")
	ok(tab._nave_puesta, "la capa de luces está puesta")
	ok(not hud.toast_open(), "ya no hay aviso arriba: la racha se ve en el marcador")
	ok(not hud._cartel_sub.text.contains("escompresión"), "el cartel de ese turno, que sale antes del aviso, no la nombra")
	ok(marcador().contains("Descompresión al final de este turno"), "después del aviso, el marcador cuenta cuánto falta para la racha (%s)" % marcador())
	var dichos: Array = main.chapter.script.racha.map(func(l): return l.text)
	ok(not " ".join(dichos).contains(" acá") and not " ".join(dichos).contains("ustedes"), "el diálogo no usa giros rioplatenses")

	# el menú avisa qué le hace la racha a la pieza
	for u in s.units:
		if u.team == "enemy":
			u.alive = false
	maidana = llevar("maidana", 8, 3)      # a cuatro casillas de la abertura del fondo: el arrastre lo mete en la zona de succión
	var nico: Dictionary = llevar("nico", 7, 8)
	main.click_tile(7, 8)
	await cuadros(20)
	main.click_tile(7, 8)
	await hasta("menu")
	var cab := ""
	for c in hud._menu_cab.get_children():
		if c is Label:
			cab += c.text + " "
	ok(cab.contains("Sin anclaje"), "sin anclaje, el menú avisa que la racha la arrastra")
	main.pick_menu("wait")
	await hasta("idle")

	# --- la racha ---
	main.end_turn()
	var soplo := false
	var ultimas := []
	for i in 9000:
		if tab._racha_k() > 0.0:
			soplo = true
		if main.mode == "idle" and s.turn == 4 and not hud.talking():
			break
		if hud.talking() and i % 4 == 0:               # los carteles del medio esperan a que se los pase, y quien cae dice algo
			if hud._dlg.visible:
				ultimas.append(hud._dlg_nombre.text + ": " + hud._dlg_txt.text)
			hud.avanzar()
		await process_frame
	ok(soplo, "la racha tiene su animación")
	ok(ultimas.any(func(l): return l.begins_with("Maidana: ")), "quien se va por la abertura dice su última línea: %s" % [ultimas.slice(0, 1)])
	ok(s.turn == 4 and not tab.aviso_racha, "turno 4: el aviso se apaga")
	ok(not tab.en_alarma() and tab.alerta == 0.0 and tab._mat_tops.get_shader_parameter("alerta") == 0.0, "y la luz roja también")
	ok(nico.alive and absi(nico.x - 7) + absi(nico.y - 8) == 4, "a Nico, sin anclaje, lo arrastró cuatro casillas (quedó en %d,%d)" % [nico.x, nico.y])
	ok(not maidana.alive, "a Maidana el arrastre lo dejó al alcance de la abertura: lo sacó en esa misma racha")
	ok(hud._cartel_sub.text.contains("Descompresión en"), "y el cartel del turno siguiente ya cuenta lo que falta (%s · %s · modo %s · ibarra %s)" % [hud._cartel_txt.text, hud._cartel_sub.text, main.mode, [Game.unit_by_id(s, "ibarra").x, Game.unit_by_id(s, "ibarra").y, Game.unit_by_id(s, "ibarra").alive]])
	ok(Game.unit_by_id(s, "quiroga").x == 7 and Game.unit_by_id(s, "quiroga").y == 12, "al capitán, anclado, no")

	# --- la retirada ---
	for u in s.units:
		if u.team == "enemy":
			u.alive = false
	var ibarra: Dictionary = Game.unit_by_id(s, "ibarra")
	main.click_tile(ibarra.x, ibarra.y)
	await cuadros(20)
	main.click_tile(6, 14)
	await hasta("menu")
	ok(ids_del_menu().has("escape") and texto_del_menu("escape") == "Retirarse", "sobre las flechas el menú ofrece Retirarse")
	main.pick_menu("escape")
	await hasta("idle")
	ok(ibarra.escaped and not hud.asking(), "un tripulante cualquiera se retira sin preguntas")

	# Greta, con aberturas abiertas: pregunta
	llevar("greta", 8, 14)
	main.click_tile(8, 14)
	await cuadros(20)
	main.click_tile(8, 14)
	await hasta("menu")
	main.pick_menu("escape")
	await cuadros(20)
	ok(hud.asking() and hud._preg_txt.text.contains("Greta"), "si se va la ingeniera con aberturas abiertas, pregunta")
	hud.responder(false)
	await hasta("menu")
	ok(not greta.escaped and main.mode == "menu", "decir que no la deja donde estaba")
	main.pick_menu("wait")
	await hasta("idle")

	# el último en la sala: pregunta y, si acepta, la sala se pierde
	for u in s.units:
		if u.team == "player" and Game.on_map(u) and u.id != "quiroga":
			u.escaped = true
	tab.sync_views()
	llevar("quiroga", 7, 14)
	main.click_tile(7, 14)
	await cuadros(20)
	main.click_tile(7, 14)
	await hasta("menu")
	main.pick_menu("escape")
	await cuadros(20)
	ok(hud.asking() and hud._preg_txt.text.contains("prestigio"), "al último le avisa que la sala se pierde y el capitán pierde prestigio")
	hud.responder(true)
	for i in 3000:
		if hud.end_open():
			break
		if hud.banner_waiting() and i % 4 == 0:
			hud.avanzar()
		await process_frame
	ok(s.result == "retreat" and hud.end_open(), "la retirada termina la partida")
	ok(hud._fin_titulo.text == "Sala perdida" and hud._fin_eleccion.text.contains("prestigio"), "la pantalla final dice que la sala se perdió y lo que cuesta")
	ok(hud._fin_antetitulo.text.contains("CIMBEL"), "y de qué campaña es")
	main.clear_save()

	# --- sin Greta: el relevo, y un aviso de racha en el que nadie le habla a quien no está ---
	hud.hide_end()
	main.new_game(7)
	await hasta("idle")
	s = main.s
	var caida := []
	Game._kill(s, Game.unit_by_id(s, "greta"), caida, "combat")
	main.set_mode("busy")
	await jugar(caida)                    # quien cae dice su última línea, y el cartel del relevo espera
	main.set_mode("idle")
	nico = Game.unit_by_id(s, "nico")
	ok(nico.cls == "relevo" and Arma.de(Game.weapon_of(nico)) == "soplete", "si cae Greta, Nico pasa a ingeniero de relevo, con el soplete")
	ok(hud._cartel_txt.text == "Nico toma el soplete" and not s.flags.get("mustFlee", false), "el cartel lo cuenta, y no hay que retirarse")
	ok(marcador().contains("Sellar las aberturas 0/4") and not marcador().contains("Sin ingenieros"), "el objetivo sigue siendo sellar")
	var voces := {}
	var lineas := []
	for turno in [2, 3]:
		for u in s.units:
			if u.team == "enemy":
				u.alive = false
		main.end_turn()
		for i in 9000:
			if hud._dlg.visible:
				voces[hud._dlg_nombre.text] = true
				if not lineas.has(hud._dlg_txt.text):
					lineas.append(hud._dlg_txt.text)
			if hud.talking() and i % 4 == 0:
				hud.avanzar()
			if main.mode == "idle" and s.turn == turno and not hud.talking():
				break
			await process_frame
	ok(s.turn == 3 and voces.size() == 2 and voces.has("Quiroga") and not voces.has("Greta"), "sin Greta, el aviso lo dan el capitán y otro tripulante (%s)" % [voces.keys()])
	ok(lineas == [main.chapter.script.rachaSinGreta[0].text, main.chapter.script.rachaSinGreta[1].text] and lineas[1].begins_with("Todos a los anclajes"), "con sus propias líneas, y la orden es para todos: %s" % [lineas])
	var versiones := ["racha", "rachaSinGreta", "rachaSinCapitan", "rachaSinLosDos", "rachaSoloQuiroga", "rachaSoloNico", "rachaSolo"]
	var quiroga: Dictionary = Game.unit_by_id(s, "quiroga")
	quiroga.alive = false
	ok(main._version(versiones) == "rachaSinLosDos", "sin Greta ni el capitán, lo dicen otros dos")
	ok(not main._cumple("en_sala_max:2"), "y todavía quedan más de dos")
	var resto := ["ibarra", "maidana", "noemi", "nico"].map(func(id): return Game.unit_by_id(s, id))
	var vivos: Array = resto.map(func(u): return u.alive)
	for u in resto: u.alive = u.id == "nico"
	ok(main._version(versiones) == "rachaSoloNico" and main._cumple("en_sala_max:2"), "Nico solo tiene su línea")
	for u in resto: u.alive = u.id == "noemi"
	ok(main._version(versiones) == "rachaSolo", "los demás comparten la suya")
	for u in resto: u.alive = false
	quiroga.alive = true
	ok(main._version(versiones) == "rachaSoloQuiroga", "y el capitán solo, la de él")
	quiroga.alive = false
	for n in resto.size(): resto[n].alive = vivos[n]
	Game.unit_by_id(s, "greta").alive = true
	ok(main._version(versiones) == "rachaSinCapitan", "sin el capitán, Greta avisa y otro da la orden")
	quiroga.alive = true
	ok(main._version(versiones) == "racha", "con los dos, la conversación de siempre")
	var todas := []
	for v in versiones:
		for l in main.chapter.script[v]:
			todas.append(l.text)
	ok(not " ".join(todas).contains(" acá") and not " ".join(todas).contains("ustedes"), "ninguna versión usa giros rioplatenses")
	main.clear_save()

	# --- la experiencia: la barra, la subida de nivel y la habilidad ---
	s = await sala_vacia(11)
	nico = llevar("nico", 5, 8)
	var perforador := presa("presa1", "perforador", 6, 8, 1)
	main.click_tile(5, 8)
	await cuadros(20)
	ok(hud.unit_open() and hud._nivel.visible and hud._nivel.text == "Nv 1", "la ficha muestra el nivel junto al nombre")
	ok(hud._xp_fila.visible and hud._xp_barra.value == 0 and hud._xp_txt.text == "exp 0", "y la barra de experiencia bajo la vida")
	main.click_tile(6, 8)
	await hasta("forecast")
	main._atacar()
	ok(await hasta_que(func(): return tab.views["nico"].xp != null), "al derribar al perforador, la barra de experiencia se llena sobre la pieza, encima de su vida")
	ok(tab.views["nico"].xp.texto == "+150" and not hud._exp.visible, "con lo que ganó (%s), y sin panel aparte" % tab.views["nico"].xp.texto)
	ok(main._zoom_pelea != null and tab.zoom_goal() > float(main._zoom_pelea), "durante el combate la cámara se acerca un poco")
	ok(await hasta_que(func(): return hud.leveling()), "y después, la subida de nivel")
	ok(main._zoom_pelea != null, "que mantiene el acercamiento hasta que se cierra")
	ok(hud._sube_titulo.text == "Sube a nivel 2" and hud._sube_nombre.text == "Nico", "«Sube a nivel 2»")
	var suben := 0
	for c in hud._sube_numeros.get_children():
		if c.text.begins_with("+"):
			suben += int(c.text)
	ok(hud._sube_numeros.get_child_count() == 15 and suben >= 2, "con los cinco números y lo que subió cada uno (%d puntos)" % suben)
	ok(hud.talking() and hud.modal_open(), "mientras tanto el tablero espera")
	main._tecla(_tecla(KEY_ENTER))
	ok(await hasta_que(func(): return hud.choosing()), "Enter sigue, y toca elegir habilidad")
	ok(not hud.leveling() and hud._elec_titulo.text == "Nico aprende una habilidad" and hud._elec_caja.get_child_count() == 2, "dos opciones para Nico")
	ok(hud._elec_opciones == ["escurridizo", "pasoLigero"] and hud._elec_i == 0, "las de su clase, con la primera marcada")
	main.atras()
	await cuadros(5)
	ok(hud.choosing(), "Esc no la cierra: hay que elegir")
	main._tecla(_tecla(KEY_DOWN))
	ok(hud._elec_i == 1, "las flechas cambian de opción")
	main._tecla(_tecla(KEY_ENTER))
	await hasta("idle")
	ok(nico.skills == ["arremetida", "aprendiz", "pasoLigero"] and nico.lvl == 2 and nico.pend == 0, "Enter se queda con la marcada")
	ok(not hud.toast_open() and main._zoom_pelea == null, "sin cartel arriba, y la cámara ya volvió a su lugar")
	ok(main.sonido.cuenta.get("exp", 0) >= 1 and main.sonido.cuenta.get("nivel", 0) >= 1, "con sus sonidos")
	main.click_tile(5, 8)                                   # ya actuó: solo se mira
	await cuadros(20)
	hud.toggle_stats()
	ok(hud._nivel.text == "Nv 2" and hud._habs.visible and hud._habs.get_children().map(func(i): return i.habilidad) == nico.skills and hud._habs.get_children().all(func(i): return i.texture != null), "la ficha desplegada muestra la insignia de cada habilidad")
	var pasa := InputEventMouseMotion.new()
	pasa.global_position = hud._habs.get_child(0).get_global_rect().get_center()
	hud._toque_en_ficha(pasa)
	ok(hud._globo.visible and _textos(hud._globo).contains("Arremetida") and _textos(hud._globo).contains("dos golpes seguidos"), "y al pasar por una, dice qué hace: %s" % _textos(hud._globo))
	pasa.global_position = hud._nombre.get_global_rect().get_center()
	hud._toque_en_ficha(pasa)
	ok(not hud._globo.visible, "al salir de ella se va")
	main.atras()
	await cuadros(10)

	# una partida que se cerró con la habilidad sin elegir
	nico.pend = 1
	main.checkpoint()
	main.resume(main.load_save())
	ok(await hasta_que(func(): return hud.choosing()), "al continuar con una habilidad pendiente, la pide")
	ok(hud._elec_opciones == ["golpeYFuga", "dobleFilo"], "la segunda de Nico")
	hud.elegir_habilidad(0)
	await hasta("idle")
	s = main.s
	nico = Game.unit_by_id(s, "nico")
	ok(nico.skills == ["arremetida", "aprendiz", "pasoLigero", "golpeYFuga"] and nico.picks == 2, "y queda aprendida")

	# sin nada nuevo por aprender: elige entre todas las que dejó de lado
	var como_estaba: Dictionary = nico.duplicate(true)
	nico.cls = "relevo"
	nico.dejo = ["escurridizo", "dobleFilo", "ensanado", "zancada"]
	nico.skills = ["arremetida", "aprendiz", "oficio", "llama", "blindaje"]
	nico.picks = 3
	nico.pend = 1
	var dejadas: Array = Game.discarded(nico)
	main.elegir_habilidad(nico)
	await cuadros(6)
	ok(hud.choosing() and hud._elec_opciones == dejadas and dejadas.size() > 4 and hud._elec_caja.columns == 2, "las que dejó de lado, en dos columnas: %s" % [dejadas])
	ok(hud._elec_nota.text.contains("había dejado de lado"), "y se dice por qué: %s" % hud._elec_nota.text)
	main._tecla(_tecla(KEY_DOWN))
	ok(hud._elec_i == 2, "para abajo salta al renglón siguiente")
	main._tecla(_tecla(KEY_RIGHT))
	ok(hud._elec_i == 3, "para el costado, a la de al lado")
	main._tecla(_tecla(KEY_UP))
	main._tecla(_tecla(KEY_UP))
	ok(hud._elec_i % 2 == 1, "para arriba no se sale de su columna: %d" % hud._elec_i)
	hud.elegir_habilidad(1)
	await cuadros(4)
	ok(nico.skills[-1] == dejadas[1] and nico.pend == 0 and nico.picks == 3, "y la aprende")
	for k in nico.keys(): nico.erase(k)
	nico.merge(como_estaba)

	# golpe y fuga: después de atacar, Nico sigue en la mano
	Game.start_phase(s, "player")                           # un turno nuevo, sin pasar por el del enjambre
	perforador = presa("presa2", "perforador", 8, 8)
	ok(nico.x == 5 and nico.y == 8 and not nico.acted, "Nico, con su turno entero")
	main.click_tile(5, 8)
	await cuadros(20)
	main.click_tile(8, 8)
	await hasta("forecast")
	var pasos: int = absi(nico.x - 5) + absi(nico.y - 8)
	main._atacar()
	await hasta("move")
	ok(main.sel != null and is_same(main.sel, nico) and nico.get("resto") == nico.mov - pasos and not nico.acted, "golpe y fuga: queda elegido, con los %d pasos que le sobraban" % (nico.mov - pasos))
	ok(tab._fx.any(func(f): return f.type == "num" and f.text == "sigue") and not hud.toast_open(), "y lo dice un rótulo sobre la pieza, no un cartel arriba")
	ok(tab.hl.attack == null or tab.hl.attack.is_empty(), "ya no se marca a quién atacar")
	if not Game.on_map(perforador):
		perforador = presa("presa2b", "perforador", 8, 8)
	var vida: int = perforador.hp
	main.click_tile(8, 8)                                    # tocar al enemigo no puede ser otro ataque
	await cuadros(30)
	ok(main.mode == "idle" and perforador.hp == vida and [nico.x, nico.y] != [5, 8] and nico.has("resto") and not nico.acted, "tocar a un enemigo ya no lo ataca: solo muestra su ficha (%s)" % main.mode)
	main.click_tile(nico.x, nico.y)
	await hasta("move")
	main.click_tile(5, 8)
	await hasta("menu")
	ok(ids_del_menu() == ["wait", "cancel"], "el menú solo deja esperar (%s)" % [ids_del_menu()])
	main.pick_menu("wait")
	await hasta("idle")
	ok(nico.acted and nico.x == 5, "y ahí termina su turno")

	# remate: derriba a uno y el menú se abre para el segundo golpe
	s = await sala_vacia(12)
	ibarra = llevar("ibarra", 5, 8)
	ibarra.skills.append("remate")
	var uno := presa("presa3", "cortador", 6, 8, 1)
	var dos := presa("presa4", "cortador", 5, 7, 1)
	main.click_tile(5, 8)
	await cuadros(20)
	main.click_tile(6, 8)
	await hasta("forecast")
	main._atacar()
	await hasta("menu")
	ok(not uno.alive and is_same(main.sel, ibarra) and ids_del_menu().has("attack") and not ibarra.acted, "remate: derriba a uno y se abre el menú para atacar otra vez")
	ok(tab._fx.any(func(f): return f.type == "num" and f.text == "remata") and not hud.toast_open() and not tab.is_held("ibarra"), "con su rótulo, y la pieza apoyada en su casilla")
	main.pick_menu("attack")
	await hasta("forecast")
	main._atacar()
	await hasta("idle")
	ok(not dos.alive and ibarra.acted and ibarra.xp == 10, "el segundo golpe cierra el turno (5 de experiencia por cada cortador)")
	main.clear_save()

	# --- volver a Lastre ---
	hud.hide_end()
	main.show_title()
	main.elegir_campania("lastre", false)
	await cuadros(10)
	ok(main.chapter.id == "cap1" and hud._titulo_nombre.text == "LASTRE" and not main.s.has("kind"), "volver a Lastre deja todo como estaba")

	limpiar()
	print("comprobaciones: %d · fallas: %d" % [cuenta, fallas])
	quit(1 if fallas > 0 else 0)
