extends "res://tests/botiquin.gd"
# El guion de Cimbel de punta a punta en dos extremos: la escena que abre la campaña, con los seis;
# y la campaña entera con Quiroga y nadie más. Cada capítulo empieza por la interfaz y se mira lo que
# se dijo: quién habló, que nadie pregunte sin que haya quien conteste, y que nadie nombre como
# presente a quien murió. Los elencos del medio, miles, los revisa tools/guion/prueba.mjs.
#
#   godot --headless --path godot --fixed-fps 60 --script res://tests/solo.gd
#
# Con -- leer, además imprime lo que se dijo en cada capítulo.

const NOMBRES := ["", "la sala trasera", "la sala de relevo", "la sala de agricultura", "el túnel", "el comedor", "el casco", "la cubierta de carga", "las salas que se sueltan", "la bóveda"]
const VOCES := {"Quiroga": "quiroga", "Ibarra": "ibarra", "Noemí": "noemi", "Greta": "greta", "Maidana": "maidana", "Nico": "nico", "Clara": "clara",
	"Dante": "dante", "Robles": "robles", "Vera": "vera", "Duarte": "duarte", "Amparo": "amparo", "Lucio": "lucio"}


# La campaña hasta terminar el capítulo n, con solo esos vivos: los demás van cayendo en cuanto aparecen.
func con_solo(n: int, quedan: Array) -> Dictionary:
	var l = null
	for i in n:
		var s: Dictionary = Game.create_game(datos[i], 5, l)
		if i == 1: Game.decidir(s, datos[i], "capsulas", 1)
		for u in s.units: if u.team == "enemy": u.alive = false
		if i == 1: Game._despertar(s, [])
		if i == 3: for def in Game.to_wake(s): s.units.append(Game._make_unit(def, 0))
		if i < 6:
			for u in s.units.duplicate():
				if u.team == "player" and not u.has("cosa") and not quedan.has(str(u.id)): Game._kill(s, u, [], "combat")
		s.result = "victory"
		l = Data.ints(JSON.parse_string(JSON.stringify(Game.legado(s))))
	return l


func quien(l: String) -> String:
	return VOCES.get(l.get_slice(": ", 0), "") if l.contains(": ") else ""


# Preguntas que se quedan sin nadie que las conteste: la hace alguien, y sigue hablando la misma persona.
func al_aire() -> Array:
	var malas := []
	for i in dichos.size():
		if quien(dichos[i]) != "" and str(dichos[i]).ends_with("?") and (i + 1 == dichos.size() or quien(dichos[i + 1]) == quien(dichos[i])): malas.append(dichos[i])
	return malas


func abrir(n: int, l) -> void:
	main.hud.hide_end()
	main.elegir_campania("cimbel", false)
	if n > 1: main.dejar_legado(n - 1, l)
	main.elegir_capitulo(n - 1)
	dichos.clear()
	preguntas.clear()
	main.new_game(4)
	await hasta("idle")
	if OS.get_cmdline_user_args().has("leer"):              # -- leer: además, imprime lo que se dijo
		print("\n## %s\n  %s" % [NOMBRES[n], "\n  ".join(dichos)])


func _correr() -> void:
	await cuadros(20)
	var tab = main.tablero

	# --- la escena que abre la campaña ---
	await abrir(1, null)
	var hablan := {}
	for l in dichos: if quien(l) != "": hablan[quien(l)] = true
	ok(hablan.size() == 6 and dijo("Faltan once semanas para llegar a la colonia.") and dijo("Una nave de carga lleva casi un año cruzando el espacio."), "se presentan los seis, y dicen adónde van: %s" % [hablan.keys()])
	ok(dijo("Ya golpearon la nave cuatro veces") and dijo("están entrando.") and dijo("La bodega sigue sellada") and al_aire().is_empty(), "qué llevan, quién los sigue y cómo empieza: %s" % [al_aire()])
	ok(not dichos.any(func(l): return l.to_lower().contains("cimbel")) and dijo("Bitácora del capitán de la Candelaria") and sin_completar().is_empty(), "la nave se llama Candelaria, y el título no se nombra")
	ok(main.s.turn == 1 and tab.ocultos.is_empty() and en_su_lugar() == "" and not tab.en_alarma(), "y al terminar está la sala, con todos en su lugar: %s" % en_su_lugar())
	ok(main.s.units.filter(func(u): return u.team == "enemy" and u.alive).all(func(u): return tab.views.has(u.id) and tab.views[u.id].ficha.visible), "también el enjambre")

	# --- la campaña con el capitán y nadie más ---
	for n in range(2, 10):
		var l := con_solo(n - 1, ["quiroga"])
		await abrir(n, l)
		var s: Dictionary = main.s
		var voces := {}
		for x in dichos: if quien(x) != "": voces[quien(x)] = true
		var sobran: Array = voces.keys().filter(func(id): return not ["quiroga", "vera"].has(id))
		ok(sobran.is_empty() and dichos.size() > (1 if n == 9 else 3), "%s: solo habla el capitán (o Vera): %s" % [NOMBRES[n], sobran])
		ok(al_aire().is_empty() and sin_completar().is_empty(), "%s: nadie pregunta al aire: %s %s" % [NOMBRES[n], al_aire(), sin_completar()])
		ok(en_su_lugar() == "" and Game.awake(s) >= 1, "%s: se puede jugar: %s" % [NOMBRES[n], en_su_lugar()])
		if n == 2: ok(dijo("No queda nadie que me lo discuta.") and dijo("No está en la lista porque la saqué yo."), "lo que calló lo anota en la bitácora")
		if n == 7: ok(not Game.lied_to(s) and not dijo("Todos pierden medio punto"), "sin nadie que lo escuchara, no hay mentira que descubrir")
		if n == 8: ok(dijo("ya no queda nadie que las haga") and s.sello == null, "y a la mesa se sienta solo")
		if n == 9: ok(s.flags.get("solo", false) and s.modo == "abrir" and preguntas.is_empty(), "no hay quien le pida que abra, ni a quién seguir: va él: %s %s" % [s.modo, preguntas])

	# --- el cuaderno sin el capitán: nadie puede explicarlo ---
	var hasta_el_6 := con_solo(6, ["ibarra", "greta", "nico", "clara"])
	await abrir(7, hasta_el_6)
	ok(not hasta_el_6.tripulacion.has("quiroga") and not Game.lied_to(main.s) and not dijo("Quiroga:") and al_aire().is_empty(), "sin el capitán no hay a quién reclamarle: %s" % [al_aire()])

	print("los extremos del guion: %d comprobaciones, %d fallas" % [cuenta, fallas])
	limpiar()
	quit(1 if fallas else 0)
