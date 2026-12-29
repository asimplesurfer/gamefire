extends SceneTree
# Capturas de las decisiones del deshielo y del apoyo de Clara: el panel de cuántas cápsulas
# (con dos bajas en popa), el de cuánto dura el ciclo, la tarima con tres cápsulas, Clara
# recién despierta, el menú con la burbuja y el señuelo, la burbuja puesta, el señuelo
# puesto y la ficha de detalle de Clara.
#   xvfb-run -a godot --path godot --rendering-driver opengl3 --resolution 1280x800 \
#     --fixed-fps 60 --script res://tests/captura_apoyo.gd -- /ruta/de/salida

const Game = preload("res://src/core/game.gd")
const Data = preload("res://src/data/data.gd")

var dir := "user://capturas"
var main: Node


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		dir = args[0]
	DirAccess.make_dir_recursive_absolute(dir)
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	RenderingServer.render_loop_enabled = false
	_correr()


func cuadros(n: int) -> void:
	for i in n:
		await process_frame


func foto(nombre: String) -> void:
	RenderingServer.render_loop_enabled = true
	await cuadros(5)
	await RenderingServer.frame_post_draw
	RenderingServer.render_loop_enabled = false
	root.get_texture().get_image().save_png(dir.path_join(nombre + ".png"))
	print("captura: ", nombre)


# espera a que pase algo, pasando la charla; las decisiones no las contesta
func hasta_que(que: Callable, tope: int = 9000) -> bool:
	for i in tope:
		if que.call():
			return true
		if main.hud.talking() and i % 4 == 0:
			main.hud.avanzar()
		await process_frame
	print("no pasó lo que se esperaba")
	return false


# lo mismo, contestando también las decisiones con la opción señalada
func hasta(modo: String, tope: int = 12000) -> void:
	for i in tope:
		if main.mode == modo and not main.hud.talking():
			return
		if main.hud.talking() and i % 4 == 0:
			main.hud.avanzar()
		if main.hud.choosing() and i % 4 == 0:
			main.hud.elegir_habilidad()
		await process_frame
	print("no llegó al modo ", modo, " (quedó en ", main.mode, ")")


func llevar(id: String, x: int, y: int) -> Dictionary:
	var u: Dictionary = Game.unit_by_id(main.s, id)
	u.x = x
	u.y = y
	main.tablero.sync_views()
	main.refresh()
	return u


func bicho(id: String, cls: String, x: int, y: int) -> Dictionary:
	var u: Dictionary = Game._make_unit({"id": id, "cls": cls, "team": "enemy", "x": x, "y": y, "ai": "hunt"}, 0)
	main.s.units.append(u)
	main.tablero.sync_views()
	main.refresh()
	return u


func despejar() -> void:
	for u in main.s.units:
		if u.team == "enemy":
			u.alive = false
	main.tablero.sync_views()
	main.refresh()


func _correr() -> void:
	await cuadros(20)
	var hud = main.hud
	var tab = main.tablero
	# lo que deja la sala de popa asegurada, sin Ibarra ni Maidana
	var s1: Dictionary = Game.create_game(Data.chapter("chapter_nave1"), 3)
	for id in ["ibarra", "maidana"]:
		Game._kill(s1, Game.unit_by_id(s1, id), [], "combat")
	s1.result = "victory"
	main.elegir_campania("cimbel", false)
	main.dejar_legado(1, Game.legado(s1))
	main.elegir_capitulo(1)
	main.new_game(11)

	# --- las dos decisiones, en el pasillo ---
	await hasta_que(func(): return hud.choosing())
	await cuadros(30)
	await foto("01-decision-capsulas")
	hud.mover_eleccion(1)
	await cuadros(10)
	await foto("02-decision-tres")
	hud.elegir_habilidad()
	await hasta_que(func(): return hud.choosing() and hud._elec_titulo.text.contains("deshielo"))
	await cuadros(30)
	await foto("03-decision-ciclo")
	hud.elegir_habilidad(1)
	await cuadros(3)

	# --- la sala con tres cápsulas ---
	await hasta_que(func(): return hud.talking() and hud._dlg_txt.text.begins_with("Iniciado."))
	await cuadros(40)
	await foto("04-tres-capsulas")
	await hasta("idle")
	tab.set_zoom(tab.cam.zoom * 1.5)
	await tab.focus(8, 9, true)
	await cuadros(40)
	await foto("05-tarima-a-oscuras")

	# --- el despertar ---
	despejar()
	for b in main.s.breaches:
		b.open = false
	main.s.turn = 5
	var resto := bicho("resto", "cortador", 8, 1)
	resto.spd = 0
	resto.str = 0
	resto.hp = 90
	resto.mov = 0
	main.end_turn()
	await hasta_que(func(): return hud.talking() and hud._dlg_txt.text.begins_with("Clara, operadora"))
	await cuadros(60)
	await foto("06-clara-despierta")
	await hasta("idle")

	# --- la burbuja ---
	var cl: Dictionary = llevar("clara", 8, 12)
	llevar("noemi", 8, 14)
	llevar("robles", 10, 13)
	llevar("quiroga", 6, 13)
	await tab.focus(8, 13, true)
	await cuadros(30)
	main.click_tile(8, 12)
	await cuadros(20)
	main.click_tile(8, 12)
	await hasta_que(func(): return hud.menu_open())
	await cuadros(30)
	await foto("07-menu-de-clara")
	main.pick_menu("burb")
	await cuadros(30)
	await foto("08-burbuja-alcance")
	main.click_tile(8, 14)
	await hasta_que(func(): return hud.forecast_open())
	await cuadros(30)
	await foto("09-burbuja-confirmar")
	main._confirmar()
	await hasta_que(func(): return int(Game.unit_by_id(main.s, "noemi").get("burbuja", 0)) == 1)
	await hasta("idle")
	await cuadros(50)
	await foto("10-burbuja-puesta")

	# --- el señuelo ---
	cl.acted = false
	main.refresh()
	main.click_tile(8, 12)
	await cuadros(20)
	main.click_tile(8, 12)
	await hasta_que(func(): return hud.menu_open())
	main.pick_menu("cebo")
	await cuadros(20)
	main.click_tile(10, 13)
	await hasta_que(func(): return hud.forecast_open())
	await cuadros(30)
	await foto("11-senuelo-confirmar")
	main._confirmar()
	await hasta_que(func(): return Game.unit_by_id(main.s, "robles").get("senuelo", false))
	await hasta("idle")
	await cuadros(50)
	await foto("12-burbuja-y-senuelo")

	# --- la ficha de detalle ---
	main.ver_detalle(cl)
	await cuadros(70)
	await foto("13-ficha-de-clara")
	main.atras()
	await cuadros(40)

	# --- un bicho gasta el ataque contra la burbuja ---
	var bi := bicho("torpe", "cortador", 8, 15)
	bi.skl = 60
	bi.mov = 0
	main.end_turn()
	await hasta_que(func(): return tab.views.has("noemi") and tab.views["noemi"].get("burb_golpe", 0.0) > 0.3, 2000)
	await foto("14-la-burbuja-para-el-golpe")
	await hasta("idle")
	quit(0)
