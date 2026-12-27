extends SceneTree
# Comprueba que todos los scripts del juego cargan sin errores.
func _init() -> void:
	var mal := 0
	for ruta in ["res://src/data/data.gd", "res://src/core/rng.gd", "res://src/core/game.gd", "res://src/core/ai.gd", "res://src/render/relieve.gd", "res://src/render/terreno.gd", "res://src/render/tablero.gd", "res://src/ui/hud.gd", "res://src/main.gd"]:
		var sc = load(ruta)
		if sc == null or not sc.can_instantiate():
			print("NO CARGA: ", ruta)
			mal += 1
	print("scripts con errores: ", mal)
	quit(mal)
