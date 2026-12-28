extends SceneTree
# La sala de popa (campaña Buena Fe) jugada por la interfaz: elegir la campaña, el icono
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


func _initialize() -> void:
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
		await process_frame
	print("no llegó al modo ", modo, " (quedó en ", main.mode, ")")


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


func _correr() -> void:
	await cuadros(20)
	var hud = main.hud
	var tab = main.tablero

	# --- la campaña ---
	ok(main.campania.id == "lastre" and hud._titulo_nombre.text == "LASTRE", "el juego arranca en Lastre")
	ok(hud._btn_camp.size() == 2, "el título ofrece las dos campañas")
	main.elegir_campania("buenafe", false)
	await cuadros(10)
	ok(main.campania.id == "buenafe" and main.chapter.id == "nave1", "elegir Buena Fe carga la sala de popa")
	ok(hud._titulo_nombre.text == "BUENA FE" and hud._titulo_sub.text == "La sala de popa", "y el título cambia")
	ok(hud.title_open() and main.mode == "title", "sigue en la pantalla de título")
	main.clear_save()

	main.new_game(7)
	await hasta("idle")
	var s: Dictionary = main.s
	ok(s.has("kind") and s.turn == 1 and main.mode == "idle", "Empezar abre el turno 1 de la sala")
	ok(hud._cartel_txt.text == "Turno 1" and hud._cartel_sub.text.contains("Aberturas sin sellar: 4"), "el cartel del turno cuenta las aberturas")
	ok(hud.toast_open() and not hud._aviso_txt.text.contains("Tocá"), "el aviso del primer turno está en neutro")
	ok(not tab.aviso_racha, "todavía no hay aviso de racha")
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
	ok(tab._nave_puesta, "la capa de luces está puesta")
	ok(hud.toast_open() and hud._aviso_txt.text.contains("anclaje"), "un aviso explica los anclajes")
	ok(hud._cartel_sub.text.contains("La racha sopla al final de este turno"), "el cartel del turno la anuncia")
	var dichos: Array = main.chapter.script.racha.map(func(l): return l.text)
	ok(not " ".join(dichos).contains(" acá") and not " ".join(dichos).contains("ustedes"), "el diálogo no usa giros rioplatenses")

	# el menú avisa qué le hace la racha a la pieza
	for u in s.units:
		if u.team == "enemy":
			u.alive = false
	var nico: Dictionary = llevar("nico", 4, 9)
	main.click_tile(4, 9)
	await cuadros(20)
	main.click_tile(4, 9)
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
	for i in 9000:
		if tab._racha_k() > 0.0:
			soplo = true
		if main.mode == "idle" and s.turn == 4 and not hud.talking():
			break
		await process_frame
	ok(soplo, "la racha tiene su animación")
	ok(s.turn == 4 and not tab.aviso_racha, "turno 4: el aviso se apaga")
	ok(nico.alive and (nico.x != 4 or nico.y != 9), "a Nico, sin anclaje, lo arrastró (quedó en %d,%d)" % [nico.x, nico.y])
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
		await process_frame
	ok(s.result == "retreat" and hud.end_open(), "la retirada termina la partida")
	ok(hud._fin_titulo.text == "Sala perdida" and hud._fin_eleccion.text.contains("prestigio"), "la pantalla final dice que la sala se perdió y lo que cuesta")
	ok(hud._fin_antetitulo.text.contains("BUENA FE"), "y de qué campaña es")
	main.clear_save()

	# --- volver a Lastre ---
	hud.hide_end()
	main.show_title()
	main.elegir_campania("lastre", false)
	await cuadros(10)
	ok(main.chapter.id == "cap1" and hud._titulo_nombre.text == "LASTRE" and not main.s.has("kind"), "volver a Lastre deja todo como estaba")

	print("comprobaciones: %d · fallas: %d" % [cuenta, fallas])
	quit(1 if fallas > 0 else 0)
