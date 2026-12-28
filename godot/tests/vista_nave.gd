extends SceneTree
# Captura rápida del tablero 3D con la sala de popa (para mirar el arte del mapa).
#   xvfb-run -a godot --path godot --rendering-driver opengl3 --resolution 1280x800 \
#     --fixed-fps 60 --script res://tests/vista_nave.gd -- /ruta/de/salida [con_unidades]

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
	_correr(args.size() > 1)


func cuadros(n: int) -> void:
	for i in n:
		await process_frame


func foto(nombre: String) -> void:
	await cuadros(8)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(dir.path_join(nombre + ".png"))
	print("captura: ", nombre)


func _correr(con_unidades: bool) -> void:
	await cuadros(10)
	var s: Dictionary = Game.create_game(Data.chapter("chapter_nave1"), 7)
	if not con_unidades:
		s.units = []
	main.s = s
	main.hud.show_title(false)
	main.mode = "busy"
	var t = main.tablero
	t.plain = false
	t.set_state(s)
	t.resize()
	t.cam.sway = 0.0
	t.set_zoom(46.0)
	t.cam.x = 7.5
	t.cam.z = 7.6
	t.cam.tx = null
	t.cam.tz = null
	await foto("sala")
	t.set_zoom(74.0)
	t.cam.x = 4.5
	t.cam.z = 6.0
	await foto("sala-cerca")
	t.set_zoom(104.0)
	t.cam.x = 2.6
	t.cam.z = 8.4
	await foto("abertura-costado")
	t.cam.x = 7.5
	t.cam.z = 2.2
	await foto("abertura-fondo")
	t.set_zoom(74.0)
	t.cam.x = 9.5
	t.cam.z = 10.5
	await foto("sala-puerta")
	t.set_zoom(60.0)
	t.rotate_step(1)
	await cuadros(60)
	t.cam.x = 7.5
	t.cam.z = 6.0
	await foto("sala-girada")
	quit(0)
