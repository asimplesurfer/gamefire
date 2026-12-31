extends SceneTree
# La experiencia de la tripulación de la nave: los niveles con que arranca cada uno, lo que
# deja cada cosa (derribar, golpear, curar, sellar), la subida de nivel con sus números y la
# elección de habilidad, y lo que hace cada una de las habilidades. También que una campaña
# sin experiencia (Lastre) quede como estaba.
#
#   godot --headless --path godot --script res://tests/experiencia.gd

const Data = preload("res://src/data/data.gd")
const Game = preload("res://src/core/game.gd")

const CAPITULO := "chapter_nave1"

var fallas := 0
var pruebas := 0
var _n := 0


func ok(cond: bool, que: String) -> void:
	pruebas += 1
	if not cond:
		fallas += 1
		print("  FALLA: " + que)


# Una sala vacía de enjambre, con la tripulación lejos (abajo, en el pasillo).
func sala(semilla: int = 1) -> Dictionary:
	var s := Game.create_game(Data.chapter(CAPITULO), semilla)
	for u in s.units:
		if u.team == "enemy": u.alive = false
	return s


func poner(s: Dictionary, id: String, x: int, y: int) -> Dictionary:
	var u: Dictionary = Game.unit_by_id(s, id)
	u.x = x
	u.y = y
	u["sx"] = x
	u["sy"] = y
	return u


# Un bicho nuevo en (x, y). Con vida = 1 cae de un golpe; lento, para que no lo esquive.
func bicho(s: Dictionary, cls: String, x: int, y: int, vida: int = 0) -> Dictionary:
	_n += 1
	var u := Game._make_unit({"id": "%s_p%d" % [cls, _n], "cls": cls, "team": "enemy", "x": x, "y": y, "ai": "hunt"}, 0)
	u.spd = 0
	if vida > 0: u.hp = vida
	s.units.append(u)
	return u


# La unidad id con la habilidad puesta, sin pasar por la subida de nivel.
func con(s: Dictionary, id: String, habilidad: String) -> Dictionary:
	var u: Dictionary = Game.unit_by_id(s, id)
	u.skills.append(habilidad)
	return u


func de(ev: Array, tipo: String) -> Array:
	return ev.filter(func(e): return e.t == tipo)


func niveles_y_formula() -> void:
	var s := sala()
	var nivel := {"quiroga": 4, "ibarra": 3, "maidana": 3, "noemi": 2, "greta": 2, "nico": 1}
	for id in nivel:
		var u: Dictionary = Game.unit_by_id(s, id)
		ok(Game.level_of(u) == nivel[id], "%s arranca en nivel %d" % [id, nivel[id]])
		var trae: Array = {"ibarra": ["anticipo"], "nico": ["arremetida", "aprendiz"]}.get(id, [])
		ok(u.xp == 0 and u.skills == trae and u.pend == 0, "%s arranca sin experiencia y con lo que sabe de antes: %s" % [id, trae])
	var perforador := bicho(s, "perforador", 7, 5)
	var cortador := bicho(s, "cortador", 8, 5)
	ok(Game.level_of(perforador) == 4 and Game.level_of(cortador) == 1, "el perforador es nivel 4 y el cortador, nivel 1")
	var nico: Dictionary = Game.unit_by_id(s, "nico")
	var quiroga: Dictionary = Game.unit_by_id(s, "quiroga")
	var greta: Dictionary = Game.unit_by_id(s, "greta")
	var ibarra: Dictionary = Game.unit_by_id(s, "ibarra")
	ok(Game.xp_kill(nico, perforador) == 100, "Nico en nivel 1 derriba un perforador: 100")
	ok(Game.xp_kill(quiroga, perforador) == 40, "Quiroga en nivel 4 derriba un perforador: 40")
	ok(Game.xp_kill(greta, perforador) == 80 and Game.xp_kill(ibarra, perforador) == 60, "nivel 2: 80; nivel 3: 60")
	ok(Game.xp_kill(nico, cortador) == 40 and Game.xp_kill(greta, cortador) == 20, "un cortador: 40 a Nico y 20 a nivel 2")
	ok(Game.xp_kill(ibarra, cortador) == 5 and Game.xp_kill(quiroga, cortador) == 5, "a los veteranos, el mínimo: 5")
	ok(Game.xp_hit(nico, perforador) == 10 and Game.xp_hit(quiroga, perforador) == 4, "golpear sin derribar: la décima parte")
	ok(Game.xp_hit(nico, cortador) == 4 and Game.xp_hit(greta, cortador) == 2 and Game.xp_hit(quiroga, cortador) == 1, "y nunca menos de 1")
	nico.lvl = 9
	ok(Game.xp_kill(nico, perforador) == 5, "con mucho nivel de más, el mínimo")
	nico.lvl = 1
	perforador.lvl = Game.XP_TOPE_ENJAMBRE
	ok(Game.xp_kill(nico, perforador) == 100, "y nunca más de 100")
	# al enjambre que sube de nivel con la campaña se le saca cada vez menos
	nico.lvl = 4
	perforador.lvl = 6
	ok(Game.xp_kill(nico, perforador) == 40, "nivel 4 contra un perforador de nivel 6: la mitad de 80")
	cortador.lvl = 6
	ok(Game.xp_kill(nico, cortador) == 26, "y contra un cortador del mismo nivel, la tercera: vale menos que un perforador")
	perforador.lvl = 12
	ok(Game.xp_kill(nico, perforador) == 12, "cuanto más nivel trae el bicho, entre más se reparte")
	# a igual nivel, no da lo mismo un bicho que otro
	var roedor := bicho(s, "roedor", 9, 5)
	var mosquito := bicho(s, "mosquito", 10, 5)
	for n in [[2, 1], [2, 2], [5, 4], [6, 6]]:
		for u in [roedor, mosquito, cortador, perforador]: u.lvl = n[0]
		nico.lvl = n[1]
		var da: Array = [roedor, mosquito, cortador, perforador].map(func(u): return Game.xp_kill(nico, u))
		ok(da[0] < da[1] and da[1] < da[2] and da[2] <= da[3] and da[0] * 2 <= da[2] + 1, "en nivel %d contra bichos de nivel %d: roedor, mosquito, cortador y perforador dan %s" % [n[1], n[0], da])
	nico.lvl = 1
	perforador.lvl = 12


func lo_que_deja_cada_cosa() -> void:
	# derribar: Nico y un perforador con un punto de vida
	var s := sala()
	var nico := poner(s, "nico", 5, 8)
	var perforador := bicho(s, "perforador", 6, 8, 1)
	var antes: int = nico.maxhp + nico.str + nico.skl + nico.spd + nico.def
	var ev: Array = Game.act_attack(s, nico, perforador)
	var xp := de(ev, "xp")
	var sube := de(ev, "level")
	ok(not perforador.alive, "Nico derriba al perforador")
	ok(xp.size() == 1 and xp[0].n == 150 and xp[0].from == 0, "y gana 100 de experiencia, una vez y media por buen aprendiz (%s)" % [xp])
	ok(sube.size() == 1 and sube[0].lvl == 2 and sube[0].pick, "sube a nivel 2 y le toca elegir habilidad")
	ok(nico.lvl == 2 and nico.xp == 50 and nico.pend == 1, "queda en nivel 2, con la barra por la mitad")
	var puntos := 0
	for k in sube[0].up: puntos += int(sube[0].up[k])
	ok(puntos >= 2 and nico.maxhp + nico.str + nico.skl + nico.spd + nico.def == antes + puntos, "le suben los números: %d puntos" % puntos)
	ok(ev.find(xp[0]) > ev.find(de(ev, "die")[0]), "la experiencia se anota después del golpe")

	# el capitán, el mismo perforador: 40, y no sube
	s = sala()
	var quiroga := poner(s, "quiroga", 5, 8)
	perforador = bicho(s, "perforador", 6, 8, 1)
	ev = Game.act_attack(s, quiroga, perforador)
	ok(not perforador.alive and quiroga.xp == 40 and quiroga.lvl == 4 and de(ev, "level").is_empty(), "Quiroga, en nivel 4, gana 40 y no sube")

	# golpear sin derribar, y golpear sin hacer daño
	s = sala()
	nico = poner(s, "nico", 5, 8)
	perforador = bicho(s, "perforador", 6, 8)
	perforador.str = 0                                  # que la respuesta no lo lastime
	ev = Game.act_attack(s, nico, perforador)
	ok(perforador.alive and perforador.hp < perforador.maxhp and nico.xp == 15, "golpear al perforador sin derribarlo: 10, y media vez más (tiene %d)" % nico.xp)
	perforador.def = 40
	ev = Game.act_attack(s, nico, perforador)
	ok(nico.xp == 17, "un golpe que no lastima deja 1, que a Nico le rinde 2")

	# responder en el turno del enjambre también cuenta
	s = sala()
	nico = poner(s, "nico", 5, 8)
	var cortador := bicho(s, "cortador", 6, 8, 1)
	cortador.str = 0
	ev = Game.act_attack(s, cortador, nico)
	ok(not cortador.alive and nico.xp == 60, "Nico derriba al cortador que lo atacó: 40, y media vez más")

	# curar y sellar
	s = sala()
	var noemi := poner(s, "noemi", 5, 8)
	var greta := poner(s, "greta", 6, 8)
	greta.hp = 5
	ev = Game.act_heal(s, noemi, greta)
	ok(noemi.xp == 12 and de(ev, "xp")[0].n == 12, "curar deja 12")
	greta = poner(s, "greta", 1, 8)
	ev = Game.act_seal(s, greta, s.breaches[0])
	ok(greta.xp == 15 and de(ev, "xp").size() == 1, "una pasada de sellado deja 15")

	# la lanza que atraviesa: suma lo de cada enemigo y nada por el compañero
	s = sala()
	var maidana := poner(s, "maidana", 5, 8)
	var uno := bicho(s, "cortador", 6, 8, 1)
	poner(s, "nico", 7, 8)
	ev = Game.act_attack(s, maidana, uno)
	ok(not uno.alive and maidana.xp == 5, "Maidana derriba un cortador y hiere a Nico: 5, lo del cortador")

	# la barra arrastra lo que sobra
	s = sala()
	greta = poner(s, "greta", 5, 8)
	greta.xp = 70
	perforador = bicho(s, "perforador", 6, 8, 1)
	Game.act_attack(s, greta, perforador)
	ok(greta.lvl == 3 and greta.xp == 50, "Greta con 70 y 80 más: un nivel y quedan 50")
	# Nico, que aprende una vez y media, puede subir dos de una sola vez
	s = sala()
	nico = poner(s, "nico", 5, 8)
	nico.xp = 70
	perforador = bicho(s, "perforador", 6, 8, 1)
	ev = Game.act_attack(s, nico, perforador)
	ok(nico.lvl == 3 and nico.xp == 20 and nico.pend == 2 and de(ev, "level").size() == 2, "Nico con 70 y 150 más: dos niveles, dos elecciones, y quedan 20")

	# los muertos no aprenden
	s = sala()
	nico = poner(s, "nico", 5, 8)
	nico.hp = 1
	cortador = bicho(s, "cortador", 6, 8)
	cortador.skl = 60
	ev = Game.act_attack(s, cortador, nico)
	ok(not nico.alive and de(ev, "xp").is_empty(), "quien cae no gana experiencia")


func subir_de_nivel() -> void:
	# nunca menos de dos puntos, y siempre lo mismo con la misma semilla
	var total := {}
	for id in ["quiroga", "ibarra", "maidana", "noemi", "greta", "nico"]:
		total[id] = 0
	var minimo := 99
	for semilla in range(1, 13):
		var s := sala(semilla)
		var otra := sala(semilla)
		for id in total:
			var u: Dictionary = Game.unit_by_id(s, id)
			var v: Dictionary = Game.unit_by_id(otra, id)
			for i in range(8):
				var ev := []
				var ev2 := []
				Game.gain_xp(s, u, 100, ev)
				Game.gain_xp(otra, v, 100, ev2)
				var sube: Dictionary = de(ev, "level")[0].up
				var puntos := 0
				for k in sube: puntos += int(sube[k])
				minimo = mini(minimo, puntos)
				total[id] += puntos
				if sube != de(ev2, "level")[0].up:
					ok(false, "con la misma semilla sube lo mismo")
	ok(minimo >= 2, "ninguna subida da menos de dos puntos (la menor: %d)" % minimo)
	var resto := 0
	for id in total:
		if id != "nico": resto += total[id]
	ok(total.nico * 5 > resto * 1.8, "Nico crece cerca del doble que el resto (%d contra %d de media)" % [total.nico, resto / 5])

	# las tres elecciones, en orden, y después las que dejó de lado
	var s := sala()
	var nico: Dictionary = Game.unit_by_id(s, "nico")
	ok(Game.skill_options(nico).is_empty(), "sin subir de nivel no hay nada que elegir")
	var ev := []
	var de_a_uno := func() -> void:                     # llena la barra justo una vez
		nico.xp = 0
		Game.gain_xp(s, nico, 67, ev)
	de_a_uno.call()
	ok(Game.skill_options(nico) == ["escurridizo", "pasoLigero"], "primera elección de Nico")
	ok(Game.pick_skill(s, nico, "zancada").is_empty() and nico.skills == ["arremetida", "aprendiz"], "no se puede elegir una que no toca")
	var elegida: Array = Game.pick_skill(s, nico, "pasoLigero")
	ok(elegida.size() == 1 and elegida[0].skill == "pasoLigero" and nico.skills == ["arremetida", "aprendiz", "pasoLigero"] and nico.pend == 0, "elige paso ligero")
	ok(Game.skill_options(nico).is_empty(), "y no le queda nada pendiente")
	ok(Game.discarded(nico) == ["escurridizo"] and Game.left_to_learn(nico) == 5, "dejó de lado Escurridizo, y le quedan cinco por aprender")
	de_a_uno.call()
	ok(Game.skill_options(nico) == ["golpeYFuga", "dobleFilo"], "segunda elección: primero lo nuevo")
	de_a_uno.call()                                     # sube otra vez sin haber elegido
	ok(nico.pend == 2, "dos elecciones pendientes")
	Game.pick_skill(s, nico, "dobleFilo")
	ok(Game.skill_options(nico) == ["ensanado", "zancada"], "tercera elección")
	var mov: int = nico.mov
	Game.pick_skill(s, nico, "zancada")
	ok(nico.mov == mov + 1 and nico.picks == 3 and nico.pend == 0, "zancada: +1 de movimiento")
	for quedan in [["escurridizo", "golpeYFuga", "ensanado"], ["escurridizo", "ensanado"], ["escurridizo"]]:
		ev.clear()
		de_a_uno.call()
		ok(de(ev, "level")[0].pick and Game.skill_options(nico) == quedan, "después de las tres, elige entre las que dejó de lado: %s" % [Game.skill_options(nico)])
		var va: String = "golpeYFuga" if quedan.has("golpeYFuga") else quedan[-1]
		ok(Game.pick_skill(s, nico, va).size() == 1 and nico.skills.has(va) and nico.picks == 3 and nico.pend == 0, "y aprende %s" % va)
	ev.clear()
	de_a_uno.call()
	ok(not de(ev, "level")[0].pick and Game.skill_options(nico).is_empty() and Game.left_to_learn(nico) == 0, "cuando ya las sabe todas, subir no da a elegir")
	# subir varias veces sin elegir no promete más de las que hay
	nico = Game.unit_by_id(sala(), "nico")
	for i in 9: Game.gain_xp(s, nico, 100, ev)
	ok(nico.pend == 6, "nueve subidas de golpe: seis por elegir, que son las que hay")
	for i in 6: Game.pick_skill(s, nico, Game.skill_options(nico)[0])
	ok(nico.pend == 0 and nico.skills.size() == 8 and Game.skill_options(nico).is_empty(), "y se pueden elegir las seis")

	# las que son un número más
	s = sala()
	var quiroga: Dictionary = Game.unit_by_id(s, "quiroga")
	quiroga.picks = 2
	quiroga.pend = 1
	var vida: int = quiroga.maxhp
	Game.pick_skill(s, quiroga, "vigor")
	ok(quiroga.maxhp == vida + 3 and quiroga.hp == vida + 3, "vigor: +3 de vida")
	var greta: Dictionary = Game.unit_by_id(s, "greta")
	greta.picks = 1
	greta.pend = 1
	var defensa: int = greta.def
	Game.pick_skill(s, greta, "blindaje")
	ok(greta.def == defensa + 2, "blindaje: +2 de defensa")
	var noemi: Dictionary = Game.unit_by_id(s, "noemi")
	noemi.picks = 2
	noemi.pend = 1
	var vel: int = noemi.spd
	Game.pick_skill(s, noemi, "reflejos")
	ok(noemi.spd == vel + 2, "reflejos: +2 de velocidad")

	# el tope de nivel
	s = sala()
	nico = Game.unit_by_id(s, "nico")
	nico.lvl = Game.NIVEL_MAX
	ev = []
	Game.gain_xp(s, nico, 100, ev)
	ok(ev.is_empty() and nico.xp == 0, "en el nivel máximo ya no junta")


func habilidades_de_combate() -> void:
	# voz de mando y puesta a punto: lo que da quien está al lado
	var s := sala()
	var ibarra := poner(s, "ibarra", 5, 8)
	var quiroga := poner(s, "quiroga", 5, 7)
	var e := bicho(s, "cortador", 6, 8)
	e.spd = 20
	var base: Dictionary = Game.forecast(s, ibarra, e).out
	con(s, "quiroga", "mando")
	ok(Game.forecast(s, ibarra, e).out.hit == base.hit + 10, "voz de mando: +10 de golpe al de al lado")
	poner(s, "quiroga", 9, 12)
	ok(Game.forecast(s, ibarra, e).out.hit == base.hit, "lejos del capitán, nada")
	poner(s, "greta", 5, 7)
	con(s, "greta", "puesta")
	ok(Game.forecast(s, ibarra, e).out.dmg == base.dmg + 1, "puesta a punto: +1 de daño al de al lado")

	# guardia y cobertura: lo que se recibe
	s = sala()
	quiroga = poner(s, "quiroga", 5, 8)
	e = bicho(s, "perforador", 6, 8)
	var recibe: int = Game.forecast(s, e, quiroga).out.dmg
	con(s, "quiroga", "guardia")
	ok(Game.forecast(s, e, quiroga).out.dmg == recibe, "guardia, solo: nada")
	var nico := poner(s, "nico", 5, 7)
	ok(Game.forecast(s, e, quiroga).out.dmg == recibe - 2, "guardia, con un aliado al lado: +2 de defensa")
	quiroga.skills.clear()
	ibarra = poner(s, "ibarra", 4, 8)
	con(s, "ibarra", "cobertura")
	ok(Game.forecast(s, e, quiroga).out.dmg == recibe - 2, "cobertura: el de al lado recibe 2 menos")
	poner(s, "ibarra", 9, 12)
	ok(Game.forecast(s, e, quiroga).out.dmg == recibe, "sin Ibarra al lado, lo de siempre")

	# temple, puntería, ensañado, pulso firme y plantado
	s = sala()
	quiroga = poner(s, "quiroga", 5, 8)
	e = bicho(s, "perforador", 6, 8)
	e.spd = 9
	base = Game.forecast(s, quiroga, e).out
	con(s, "quiroga", "temple")
	ok(Game.forecast(s, quiroga, e).out.dmg == base.dmg, "temple, entero: nada")
	quiroga.hp = quiroga.maxhp / 2
	ok(Game.forecast(s, quiroga, e).out.dmg == base.dmg + 2, "temple, con media vida: +2 de daño")
	quiroga.skills = ["punteria"]
	ok(Game.forecast(s, quiroga, e).out.hit == base.hit + 15, "puntería: +15 de golpe")
	quiroga.skills = ["ensanado"]
	ok(Game.forecast(s, quiroga, e).out.dmg == base.dmg, "ensañado, contra uno sano: nada")
	e.hp -= 1
	ok(Game.forecast(s, quiroga, e).out.dmg == base.dmg + 3, "ensañado, contra uno herido: +3")
	quiroga.skills.clear()
	e.spd += 12                                             # uno que esquiva, para que el golpe no llegue al 100
	var cuesta: Dictionary = Game.forecast(s, quiroga, e).out
	quiroga.skills = ["pulso"]
	ok(cuesta.hit <= 80 and Game.forecast(s, quiroga, e).out.hit == cuesta.hit + 20 and Game.forecast(s, quiroga, e).out.dmg == cuesta.dmg, "pulso firme: +20 de golpe, y el mismo daño")
	e.spd -= 12
	ok(Data.CLASSES.ingeniera.skills[0] == ["llama", "pulso"] and Data.CLASSES.relevo.skills[0] == ["llama", "pulso"], "quien suelda elige primero entre pegar desde lejos y acertar más")
	var vieja := ["plasma", "vigor"]
	Game._sin_viejas(vieja)
	ok(vieja == ["pulso", "vigor"], "y quien ya había aprendido Plasma a fondo tiene ahora Pulso firme")
	quiroga.skills = ["plantado"]
	ok(Game.forecast(s, quiroga, e).out.dmg == base.dmg + 3, "plantado, sin moverse: +3")
	quiroga.x = 6
	quiroga.y = 7
	ok(Game.forecast(s, quiroga, e).out.dmg == base.dmg, "plantado, después de moverse: nada")

	# doble filo, aplomo y escurridizo
	s = sala()
	nico = poner(s, "nico", 5, 8)
	e = bicho(s, "cortador", 6, 8)
	e.spd = nico.spd - 3
	ok(Game.forecast(s, nico, e).out.times == 1, "con 3 de ventaja no alcanza para pegar dos veces")
	con(s, "nico", "dobleFilo")
	ok(Game.forecast(s, nico, e).out.times == 2, "doble filo: con 3 alcanza")
	e.spd = nico.spd + 6
	ok(Game.forecast(s, e, nico).out.times == 2, "un enemigo mucho más rápido pega dos veces")
	nico.skills = ["aplomo"]
	ok(Game.forecast(s, e, nico).out.times == 1, "aplomo: no le pegan dos veces")
	nico.skills = []
	var golpe: int = Game.forecast(s, e, nico).out.hit
	nico.skills = ["escurridizo"]
	e.skl = 0
	golpe = Game.forecast(s, e, nico).out.hit
	nico.skills = []
	ok(Game.forecast(s, e, nico).out.hit == golpe + 15, "escurridizo: −15 al golpe del enemigo")

	# arremetida: quien da dos golpes los da seguidos, y después le responden
	s = sala()
	nico = poner(s, "nico", 5, 8)
	e = bicho(s, "perforador", 6, 8)
	nico.spd = 40
	nico.str = 2
	nico.skl = 60
	e.str = 1
	var golpes := func(evs: Array) -> Array: return de(evs, "strike").map(func(x): return str(x.from))
	ok(golpes.call(Game.act_attack(s, nico, e)) == ["nico", "nico", e.id], "arremetida: Nico golpea, golpea y recién ahí le responden")
	nico.acted = false
	ok(golpes.call(Game.act_attack(s, e, nico)) == [e.id, "nico", "nico"], "y si lo atacan, responde con los dos seguidos")
	nico.skills = []
	nico.acted = false
	ok(golpes.call(Game.act_attack(s, nico, e)) == ["nico", e.id, "nico"], "sin ella, el segundo va después de la respuesta")
	nico.skills = ["arremetida"]
	nico.spd = e.spd
	nico.acted = false
	ok(golpes.call(Game.act_attack(s, nico, e)) == ["nico", e.id], "con un solo golpe no cambia nada")

	# anticipo: el atacado golpea primero. Ibarra lo trae aprendido, y es su primera elección
	s = sala()
	ibarra = poner(s, "ibarra", 5, 8)
	ok(ibarra.skills == ["anticipo"] and ibarra.picks == 1, "Ibarra empieza con Anticipo")
	ibarra.pend = 1
	ok(Game.skill_options(ibarra) == Data.CLASSES.segundo.skills[1] and not Game.skill_options(ibarra).has("anticipo"), "y cuando le toca elegir, elige entre las que siguen: %s" % [Game.skill_options(ibarra)])
	var viejo := {"units": [ibarra]}                     # de una partida de antes, sin la habilidad
	ibarra.skills = []
	ibarra.picks = 0
	ibarra.pend = 0
	Game.al_dia(viejo)
	ok(ibarra.skills == ["anticipo"] and ibarra.picks == 1, "a una partida guardada de antes también se le suma")
	ibarra.skills = []
	e = bicho(s, "cortador", 6, 8)
	var ev: Array = Game.act_attack(s, e, ibarra)
	ok(de(ev, "strike")[0].from == e.id, "sin anticipo, pega primero quien ataca")
	s = sala()
	ibarra = poner(s, "ibarra", 5, 8)
	e = bicho(s, "cortador", 6, 8)
	ok(Game.forecast(s, e, ibarra).get("first", false), "el pronóstico avisa que se anticipa")
	ev = Game.act_attack(s, e, ibarra)
	ok(de(ev, "strike")[0].from == "ibarra", "con anticipo, Ibarra golpea primero")
	s = sala()
	ibarra = poner(s, "ibarra", 5, 8)
	e = bicho(s, "cortador", 6, 8, 1)
	ev = Game.act_attack(s, e, ibarra)
	ok(not e.alive and de(ev, "strike").size() == 1 and ibarra.hp == ibarra.maxhp, "y si lo derriba, el otro ya no llega a pegar")

	# empuje
	s = sala()
	ibarra = poner(s, "ibarra", 5, 8)
	con(s, "ibarra", "empuje")
	e = bicho(s, "perforador", 6, 8)
	ev = Game.act_attack(s, ibarra, e)
	ok(e.x == 7 and e.y == 8 and de(ev, "shove").size() == 1, "empuje: corre al enemigo una casilla")
	var otro := bicho(s, "cortador", 8, 8)
	poner(s, "ibarra", 6, 8)
	ibarra.acted = false
	ev = Game.act_attack(s, ibarra, e)
	ok(e.x == 7 and de(ev, "shove").is_empty(), "con alguien detrás no lo corre")
	otro.alive = false
	poner(s, "ibarra", 1, 8)                            # sobre la pasarela, contra el casco
	e.x = 1
	e.y = 9
	e.hp = e.maxhp
	ibarra.acted = false
	ev = Game.act_attack(s, ibarra, e)
	ok(e.y == 9 and de(ev, "shove").is_empty(), "ni contra la pared")

	# fogonazo
	s = sala()
	var greta := poner(s, "greta", 5, 8)
	greta.skl = 40
	con(s, "greta", "fogonazo")
	e = bicho(s, "perforador", 6, 8)
	e.str = 0
	ev = Game.act_attack(s, greta, e)
	ok(e.stun == 1 and de(ev, "stun").size() == 1, "fogonazo: el golpeado queda aturdido")
	Game.end_phase(s)
	ok(e.acted, "y pierde su turno")
	Game.end_phase(s)
	ok(e.stun == 0, "al turno siguiente ya se le pasó")
	e.acted = false
	s.phase = "enemy"
	ev = Game.act_attack(s, e, greta)
	ok(e.stun == 2, "si lo aturde al responder, le dura hasta su próximo turno")


func habilidades_de_movimiento() -> void:
	# zancada ya se probó; orden de avance
	var s := sala()
	var quiroga := poner(s, "quiroga", 5, 8)
	con(s, "quiroga", "avance")
	var nico := poner(s, "nico", 5, 7)
	var noemi := poner(s, "noemi", 9, 8)
	Game.start_phase(s, "player")
	ok(Game.mov_of(nico) == nico.mov + 1, "orden de avance: +1 de movimiento a quien empieza al lado")
	ok(Game.mov_of(noemi) == noemi.mov and Game.mov_of(quiroga) == quiroga.mov, "y a nadie más")
	poner(s, "nico", 9, 7)
	Game.start_phase(s, "player")
	ok(Game.mov_of(nico) == nico.mov, "al turno siguiente, lejos, ya no")

	# paso ligero
	s = sala()
	nico = poner(s, "nico", 5, 8)
	bicho(s, "cortador", 6, 8)
	bicho(s, "cortador", 6, 7)
	bicho(s, "cortador", 6, 9)
	bicho(s, "cortador", 5, 7)
	bicho(s, "cortador", 5, 9)
	bicho(s, "cortador", 4, 8)
	ok(Game.reachable(s, nico).size() == 1, "rodeado, no sale")
	con(s, "nico", "pasoLigero")
	var alcanza: Dictionary = Game.reachable(s, nico)
	ok(alcanza.has(Game.key(7, 8)), "paso ligero: pasa entre los enemigos")
	ok(not Game.can_stop(Game.occupancy(s), nico, 6, 8), "pero no se queda encima de uno")

	# golpe y fuga
	s = sala()
	nico = poner(s, "nico", 5, 8)
	con(s, "nico", "golpeYFuga")
	var e := bicho(s, "perforador", 8, 8)
	e.str = 0
	Game.start_phase(s, "player")
	Game.move_unit(s, nico, 7, 8)
	var ev: Array = Game.act_attack(s, nico, e)
	ok(not nico.acted and nico.get("resto") == nico.mov - 2, "golpe y fuga: después de atacar le quedan %d pasos" % (nico.mov - 2))
	ok(de(ev, "again").size() == 1 and de(ev, "again")[0].how == "resto", "y lo avisa")
	ok(Game.commands_at(s, nico).attack.is_empty() and Game.commands_at(s, nico, nico.sx, nico.sy).attack.is_empty(), "y ya no puede atacar, ni ahí ni desde otra casilla")
	var otra: Dictionary = s.duplicate(true)
	var n2: Dictionary = Game.unit_by_id(otra, "nico")
	Game._con_resto(otra, n2, [])
	n2.acted = true
	var ev2 := []
	Game._con_resto(otra, n2, ev2)
	ok(n2.acted and ev2.is_empty(), "seguir moviéndose es una sola vez por turno")
	var c: Dictionary = Game.commands_at(s, nico)
	ok(c.attack.is_empty(), "no puede atacar otra vez")
	var lejos := 0
	for n in Game.reachable(s, nico).values(): lejos = maxi(lejos, n.cost)
	ok(lejos == nico.mov - 2, "y se mueve solo lo que le quedaba")
	Game.move_unit(s, nico, 5, 8)
	Game.act_wait(s, nico)
	ok(nico.acted, "después de moverse, terminó")
	Game.end_phase(s)
	Game.end_phase(s)
	ok(not nico.has("resto") and Game.mov_of(nico) == nico.mov, "al turno siguiente vuelve a tener todo su movimiento")
	# si gastó todo el movimiento, no le queda nada
	s = sala()
	nico = poner(s, "nico", 3, 8)
	con(s, "nico", "golpeYFuga")
	e = bicho(s, "perforador", 10, 8)
	e.str = 0
	Game.start_phase(s, "player")
	Game.move_unit(s, nico, 9, 8)
	Game.act_attack(s, nico, e)
	ok(nico.acted and not nico.has("resto"), "sin movimiento de sobra, el ataque cierra el turno")

	# remate
	s = sala()
	var ibarra := poner(s, "ibarra", 5, 8)
	con(s, "ibarra", "remate")
	var uno := bicho(s, "cortador", 6, 8, 1)
	var dos := bicho(s, "cortador", 5, 7, 1)
	var tres := bicho(s, "cortador", 4, 8, 1)
	Game.start_phase(s, "player")
	ev = Game.act_attack(s, ibarra, uno)
	ok(not uno.alive and not ibarra.acted and de(ev, "again")[0].how == "remate", "remate: derriba a uno y puede atacar otra vez")
	ok(Game.reachable(s, ibarra).size() == 1, "sin moverse")
	c = Game.commands_at(s, ibarra)
	ok(c.attack.size() == 2 and c.seal.is_empty() and c.heal.is_empty(), "solo atacar")
	Game.act_attack(s, ibarra, dos)
	ok(not dos.alive and ibarra.acted and tres.alive, "una sola vez por turno")
	# sin derribar no hay remate
	s = sala()
	ibarra = poner(s, "ibarra", 5, 8)
	con(s, "ibarra", "remate")
	e = bicho(s, "perforador", 6, 8)
	e.str = 0
	Game.act_attack(s, ibarra, e)
	ok(ibarra.acted, "si no lo derriba, el turno se cierra como siempre")


func habilidades_de_cura() -> void:
	var s := sala()
	var noemi := poner(s, "noemi", 5, 8)
	var nico := poner(s, "nico", 7, 8)
	nico.hp = 1
	ok(Game.commands_at(s, noemi).heal.is_empty(), "a dos casillas no cura")
	noemi.hp = 5
	ok(Game.commands_at(s, noemi).heal.is_empty(), "herida, sin la habilidad no se cura a sí misma")
	con(s, "noemi", "curaPropia")
	var propia: Array = Game.commands_at(s, noemi).heal
	ok(propia.size() == 1 and is_same(propia[0], noemi), "cura propia: puede curarse a sí misma")
	var antes: int = noemi.hp
	var evp: Array = Game.act_heal(s, noemi, noemi)
	ok(noemi.hp == mini(noemi.maxhp, antes + 10) and noemi.acted and de(evp, "heal").size() == 1, "y se cura lo mismo que a cualquiera")
	noemi.acted = false
	noemi.hp = noemi.maxhp
	ok(Game.commands_at(s, noemi).heal.is_empty(), "sana, no hay a quién curar")
	ok(Data.CLASSES.medica.skills[0] == ["curaPropia", "curaFuerte"], "es lo primero que puede aprender la médica")
	poner(s, "nico", 6, 8)
	noemi.skills = ["curaFuerte"]
	ok(Game.heal_of(noemi) == 15, "cura fuerte: 15 en lugar de 10")
	var ev: Array = Game.act_heal(s, noemi, nico)
	ok(nico.hp == 16 or nico.hp == nico.maxhp, "y los cura")

	# cura y sigue
	s = sala()
	noemi = poner(s, "noemi", 5, 8)
	con(s, "noemi", "curaYPaso")
	nico = poner(s, "nico", 8, 8)
	nico.hp = 1
	Game.start_phase(s, "player")
	Game.move_unit(s, noemi, 7, 8)
	ev = Game.act_heal(s, noemi, nico)
	ok(not noemi.acted and noemi.get("resto") == noemi.mov - 2, "cura y sigue: le quedan %d pasos" % (noemi.mov - 2))
	var c: Dictionary = Game.commands_at(s, noemi)
	ok(c.heal.is_empty() and c.attack.is_empty(), "sin curar ni disparar otra vez")

	# cuidados
	s = sala()
	noemi = poner(s, "noemi", 5, 8)
	con(s, "noemi", "cuidado")
	nico = poner(s, "nico", 5, 7)
	nico.hp = 5
	var greta := poner(s, "greta", 9, 8)
	greta.hp = 5
	noemi.hp = 5
	ev = []
	Game.start_phase(s, "player", ev)
	ok(nico.hp == 7 and de(ev, "regen").size() == 1 and de(ev, "regen")[0].amount == 2, "cuidados: el de al lado recupera 2 al empezar el turno")
	ok(greta.hp == 5 and noemi.hp == 5, "ni los de lejos ni ella misma")
	ev = Game.end_phase(s) + Game.end_phase(s)
	ok(nico.hp == 9 and de(ev, "regen").size() == 1, "y el turno que viene, otros 2")
	ok(ev.find(de(ev, "regen")[0]) > ev.find(de(ev, "phase")[1]), "se anota después del cambio de turno")


func habilidades_de_arma() -> void:
	# tiro largo
	var s := sala()
	var noemi := poner(s, "noemi", 5, 8)
	var e := bicho(s, "cortador", 8, 8)
	ok(Game.weapon_of(noemi).max == 2 and Game.targets_from(s, noemi, 5, 8).is_empty(), "la pistola llega a 2")
	con(s, "noemi", "alcance")
	ok(Game.weapon_of(noemi).max == 3 and Game.targets_from(s, noemi, 5, 8).size() == 1, "tiro largo: a 3")
	ok(Data.WEAPONS.pistolaLaser.max == 2, "sin tocar el arma de los demás")

	# llama larga
	s = sala()
	var greta := poner(s, "greta", 5, 8)
	e = bicho(s, "cortador", 7, 8)
	ok(Game.targets_from(s, greta, 5, 8).is_empty(), "el soplete llega a 1")
	con(s, "greta", "llama")
	ok(Game.targets_from(s, greta, 5, 8).size() == 1, "llama larga: a 2")
	ok(Game.forecast(s, greta, e).back == null, "y desde ahí no le contestan")

	# la lanza: tiro limpio, perforante y línea de tres
	s = sala()
	var maidana := poner(s, "maidana", 5, 8)
	var uno := bicho(s, "cortador", 7, 8)
	var nico := poner(s, "nico", 6, 8)
	ok(Game.pierce_hits(s, maidana, uno, 5, 8).size() == 2, "la lanza hiere también al compañero que está en la línea")
	con(s, "maidana", "tiroLimpio")
	var golpes: Array = Game.pierce_hits(s, maidana, uno, 5, 8)
	ok(golpes.size() == 1 and is_same(golpes[0].u, uno), "tiro limpio: al compañero no")
	ok(golpes[0].st.dmg == Game._golpe(s, maidana, uno, Game.weapon_of(maidana), 5, 8, 7, 8).dmg, "y el enemigo recibe el golpe entero")
	s = sala()
	maidana = poner(s, "maidana", 5, 8)
	uno = bicho(s, "cortador", 6, 8)
	var dos := bicho(s, "cortador", 7, 8)
	var tres := bicho(s, "cortador", 8, 8)
	golpes = Game.pierce_hits(s, maidana, uno, 5, 8)
	var mitad: int = golpes[1].st.dmg
	ok(golpes.size() == 2 and mitad * 2 == golpes[0].st.dmg, "al segundo, la mitad")
	maidana.skills = ["perforante"]
	ok(Game.pierce_hits(s, maidana, uno, 5, 8)[1].st.dmg == mitad + 2, "perforante: +2 al segundo")
	maidana.skills = ["linea3"]
	golpes = Game.pierce_hits(s, maidana, uno, 5, 8)
	ok(golpes.size() == 3 and golpes[2].st.dmg == mitad, "línea de tres: alcanza al tercero, también a la mitad")
	ok(Game.targets_from(s, maidana, 5, 8).size() == 3, "y puede apuntarle")
	ok(Game.forecast(s, maidana, tres).also.size() == 2, "el pronóstico cuenta a los otros dos")
	maidana.skills = []
	ok(Game.targets_from(s, maidana, 5, 8).size() == 2, "sin la habilidad, hasta el segundo")


func lo_demas() -> void:
	# el relevo conserva nivel, experiencia y habilidades; lo que le queda sale del oficio nuevo
	var s := sala()
	var nico: Dictionary = Game.unit_by_id(s, "nico")
	var ev := []
	Game.gain_xp(s, nico, 67, ev)                        # 101: a él todo le rinde una vez y media
	Game.pick_skill(s, nico, "escurridizo")
	Game.gain_xp(s, nico, 67, ev)
	var segunda: String = Game.skill_options(nico)[0]
	Game.pick_skill(s, nico, segunda)
	var greta: Dictionary = Game.unit_by_id(s, "greta")
	ev = []
	Game._kill(s, greta, ev, "combat")
	ok(nico.cls == "relevo" and nico.lvl == 3 and nico.skills == ["arremetida", "aprendiz", "escurridizo", segunda], "Nico toma el soplete con su nivel y lo que ya aprendió")
	ok(nico.str == Game.unit_by_id(sala(), "nico").str + 2, "Nico arranca con 2 de fuerza base (lo que lleva de más son sus dos subidas)")
	ok(Game.lento(s), "el relevo suelda al doble de pasadas")
	ok(Game.skill_options(nico).is_empty(), "sin subir de nivel no elige nada")
	var fondo: Dictionary = s.breaches.filter(func(b): return int(b.need) > 2)[0]
	var doble: int = fondo.need
	ev = []
	Game.gain_xp(s, nico, 67, ev)
	ok(de(ev, "level").size() == 1 and de(ev, "level")[0].pick, "al subir de nivel, el relevo elige")
	ok(Game.skill_options(nico) == ["oficio"], "y lo único que puede elegir es el oficio")
	ok(Game.pick_skill(s, nico, "blindaje").is_empty(), "otra cosa no")
	var elegidas: int = nico.picks
	Game.pick_skill(s, nico, "oficio")
	ok(Game._sabe(nico, "oficio") and s.flags.get("oficio", false) and not Game.lento(s), "con el oficio ya no tarda el doble")
	ok(int(fondo.need) == doble / 2, "y lo que falta soldar vuelve a las pasadas de una ingeniera (%d → %d)" % [doble, fondo.need])
	ok(nico.picks == elegidas, "el oficio no gasta ninguna de las tres elecciones de la clase")
	ok(Game.skill_options(nico).is_empty(), "ya elegido, no vuelve a ofrecerse")
	Game.gain_xp(s, nico, 67, ev)
	ok(Game.skill_options(nico) == Data.CLASSES.relevo.skills[nico.picks] and Game.skill_options(nico).size() == 2, "y la elección siguiente ya es de ingeniería")
	Game.pick_skill(s, nico, Game.skill_options(nico)[0])
	Game.gain_xp(s, nico, 67, ev)
	ok(nico.picks == 3 and Game.skill_options(nico).has("pasoLigero") and Game.skill_options(nico).has("blindaje"), "después, lo que dejó de lado en sus dos puestos: %s" % [Game.skill_options(nico)])
	ok(Game._sabe(Game.unit_by_id(s, "nico"), "arremetida") and Game._sabe(nico, "aprendiz"), "y lo que traía de antes no lo pierde")
	# eso viaja al capítulo que sigue
	Game.pick_skill(s, nico, "pasoLigero")
	var sigue: Dictionary = Game.create_game(Data.chapter(CAPITULO), 2, Game.legado(s))
	var nico2: Dictionary = Game.unit_by_id(sigue, "nico")
	ok(nico2.skills == nico.skills and Game.discarded(nico2) == Game.discarded(nico), "y todo eso viaja con él al capítulo que sigue: %s" % [Game.discarded(nico2)])

	# la adrenalina: una dosis por tripulante, para sí o para quien tenga al lado
	s = sala()
	ok(not s.flags.get("adrenalina", false) and not Game.unit_by_id(s, "nico").has("adre"), "en la sala de popa nadie lleva adrenalina")
	var con_adre: Dictionary = Data.chapter(CAPITULO).duplicate(true)
	con_adre["adrenaline"] = true
	s = Game.create_game(con_adre, 1)
	for u in s.units:
		if u.team == "enemy": u.alive = false
	nico = poner(s, "nico", 5, 8)
	var maidana := poner(s, "maidana", 6, 8)
	ok(s.flags.get("adrenalina", false) and nico.adre == 1 and maidana.adre == 1, "autorizada, cada tripulante lleva una dosis")
	ok(Game.commands_at(s, nico).adre.is_empty(), "con todos sanos no hay a quién aplicarla")
	maidana.hp = 3
	nico.hp = 4
	var a: Array = Game.commands_at(s, nico).adre
	ok(a.size() == 2 and a.any(func(o): return is_same(o, nico)) and a.any(func(o): return is_same(o, maidana)), "herido él y el de al lado: puede aplicársela a cualquiera de los dos")
	ok(Game.adrenaline_of(maidana) == 10, "devuelve 10 de vida")
	ev = Game.act_adrenaline(s, nico, maidana)
	ok(maidana.hp == 13 and nico.adre == 0 and nico.acted and de(ev, "xp").is_empty(), "se la aplica al compañero: +10, gasta la dosis y el turno, sin experiencia")
	nico.acted = false
	ok(Game.commands_at(s, nico).adre.is_empty(), "sin dosis, no hay más")
	ok(Game.commands_at(s, maidana).adre.size() == 2, "la de Maidana sigue disponible")
	var sin_doc: Dictionary = Data.chapter(CAPITULO).duplicate(true)
	sin_doc["adrenaline"] = {"sin": "noemi"}
	ok(not Game.create_game(sin_doc, 1).flags.get("adrenalina", false), "con la médica a bordo, todavía no se autoriza")
	sin_doc.units = sin_doc.units.filter(func(u): return u.get("id", "") != "noemi")
	ok(Game.create_game(sin_doc, 1).flags.get("adrenalina", false), "sin la médica, sí")

	# la casilla de suministros: una dosis más, una sola vez
	s = Game.create_game(con_adre, 1)
	for u in s.units:
		if u.team == "enemy": u.alive = false
	nico = poner(s, "nico", 5, 8)
	ok(not Game.commands_at(s, nico).supply, "sobre el piso común no hay nada que recoger")
	s.tiles[8][5] = "S"
	ok(Game.commands_at(s, nico).supply, "sobre los suministros, sí")
	ev = Game.act_supply(s, nico)
	ok(nico.adre == 2 and s.tiles[8][5] == "z" and de(ev, "supply").size() == 1 and nico.acted, "recoge una dosis más y la casilla queda vacía")
	nico.acted = false
	ok(not Game.commands_at(s, nico).supply and Game.act_supply(s, nico).is_empty(), "no sirve dos veces")
	ok(Data.is_walkable("S") and Data.is_walkable("z"), "por los suministros se pasa, vacíos o no")
	for mapa in ["chapter1", "chapter_nave1", "chapter_nave2"]:
		ok(not Data.chapter(mapa).rows.any(func(f): return "S" in f), "en %s todavía no hay suministros" % mapa)
	ok(not Data.GRIP.has("u"), "la escalera de la sala ya no es un anclaje")

	# una partida guardada de antes
	s = sala()
	for u in s.units:
		for k in ["lvl", "xp", "skills", "picks", "pend", "sx", "sy"]: u.erase(k)
	Game.al_dia(s)
	nico = Game.unit_by_id(s, "nico")
	ok(nico.lvl == 1 and nico.xp == 0 and nico.skills == ["arremetida", "aprendiz"] and nico.picks == 0 and Game.unit_by_id(s, "quiroga").lvl == 4, "una partida guardada sin experiencia se pone al día")

	# guardar y volver a abrir
	s = sala()
	nico = poner(s, "nico", 5, 8)
	Game.gain_xp(s, nico, 67, [])
	Game.pick_skill(s, nico, "pasoLigero")
	Game.gain_xp(s, nico, 24, [])
	var vuelta: Dictionary = Data.ints(JSON.parse_string(JSON.stringify(s)))
	var n2: Dictionary = Game.unit_by_id(vuelta, "nico")
	ok(n2.lvl == 2 and n2.xp == 37 and n2.skills == ["arremetida", "aprendiz", "pasoLigero"] and n2.picks == 1, "la experiencia se guarda con la partida")
	ok(Game._sabe(n2, "pasoLigero") and typeof(n2.xp) == TYPE_INT, "y sigue sirviendo al volver")

	# una campaña sin experiencia queda como estaba
	var lastre := Game.create_game(Data.chapter("chapter1"), 1)
	var limpio := true
	for u in lastre.units:
		if u.has("xp") or u.has("lvl") or u.has("sx"): limpio = false
	ok(limpio, "en Lastre nadie tiene nivel ni experiencia")
	var lena: Dictionary = Game.unit_by_id(lastre, "lena")
	ev = []
	Game.gain_xp(lastre, lena, 100, ev)
	ok(ev.is_empty(), "ni la junta")
	for id in Data.SKILLS:
		ok(Data.SKILLS[id].has("name") and Data.SKILLS[id].has("text"), "la habilidad %s tiene nombre y texto" % id)
	for cls in Data.CLASSES:
		for par in Data.CLASSES[cls].get("skills", []):
			for id in par:
				ok(Data.SKILLS.has(id), "la habilidad %s de %s existe" % [id, cls])


func _init() -> void:
	niveles_y_formula()
	lo_que_deja_cada_cosa()
	subir_de_nivel()
	habilidades_de_combate()
	habilidades_de_movimiento()
	habilidades_de_cura()
	habilidades_de_arma()
	lo_demas()
	print("experiencia: %d comprobaciones, %d fallas" % [pruebas, fallas])
	quit(1 if fallas > 0 else 0)
