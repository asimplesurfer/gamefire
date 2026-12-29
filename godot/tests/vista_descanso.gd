extends SceneTree
# Captura rápida del tablero 3D con la cubierta central (para mirar el arte del mapa).
#   xvfb-run -a godot --path godot --rendering-driver opengl3 --resolution 1280x800 \
#     --fixed-fps 60 --script res://tests/vista_descanso.gd -- /ruta/de/salida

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
	_correr()


func cuadros(n: int) -> void:
	for i in n:
		await process_frame


func foto(nombre: String) -> void:
	await cuadros(8)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(dir.path_join(nombre + ".png"))
	print("captura: ", nombre)


# Una campaña jugada hasta acá: nadie cayó, se perdió la sala de popa y despertaron los tres.
func _legado() -> Dictionary:
	var s1: Dictionary = Game.create_game(Data.chapter("chapter_nave1"), 3)
	s1.result = "retreat"
	var s2: Dictionary = Game.create_game(Data.chapter("chapter_nave2"), 3, Game.legado(s1))
	Game.decidir(s2, Data.chapter("chapter_nave2"), "capsulas", 3)
	for u in s2.units:
		if u.team == "enemy":
			u.alive = false
	Game._despertar(s2, [])
	s2.result = "victory"
	return Game.legado(s2)


func _correr() -> void:
	await cuadros(10)
	var s: Dictionary = Game.create_game(Data.chapter("chapter_nave3"), 7, _legado())
	main.s = s
	main.hud.show_title(false)
	main.hud.sync(s)                                        # el marcador de este capítulo
	main.mode = "busy"
	var t = main.tablero
	t.plain = false
	t.set_state(s)
	t.resize()
	t.cam.sway = 0.0
	t.set_zoom(34.0)
	t.cam.x = 13.5
	t.cam.z = 9.6
	t.cam.tx = null
	t.cam.tz = null
	await foto("cubierta")
	t.set_zoom(78.0)
	t.cam.x = 13.5
	t.cam.z = 6.6
	await foto("comedor")
	# una compuerta abierta, una caja en camino y otra en el comedor
	for d in s.doors:
		if d.id in ["comedorPopa", "despensa", "radio", "estriborPopa"]:
			Game._mover_compuerta(s, d, "", [], false)
	var nico = Game.unit_by_id(s, "nico")
	nico.x = 8
	nico.y = 2
	Game.act_carry(s, nico, s.cajas[0])
	s.cajas[2].x = 11
	s.cajas[2].y = 8
	var intruso = Game.unit_by_id(s, "ibarra")
	if intruso != null:
		intruso.escaped = false
		intruso.x = 2
		intruso.y = 15
	t.set_state(s)
	await foto("comedor-abierto")
	t.set_zoom(70.0)
	t.cam.x = 4.0
	t.cam.z = 2.6
	await foto("despensa")
	t.cam.x = 5.0
	t.cam.z = 16.2
	await foto("servicio")
	t.cam.x = 20.0
	t.cam.z = 7.0
	await foto("estribor")
	t.set_zoom(52.0)
	t.rotate_step(1)
	await cuadros(60)
	t.cam.x = 13.5
	t.cam.z = 7.5
	await foto("girada")
	quit(0)
