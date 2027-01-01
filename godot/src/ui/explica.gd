extends RefCounted
# Lo que la ficha de detalle cuenta de cada cosa que muestra (ver «recorrer los datos», en
# detalle.gd): para qué sirve ese número, de dónde sale y qué lo cambia. Todo sale de las
# reglas (src/core/game.gd): si una cuenta cambia allá, acá hay que cambiar lo que se dice.
#
# de() devuelve { titulo, valor, parrafos, filas }: valor es lo que vale ahora (o nada); filas,
# renglones de dos columnas: [qué, cuánto].

const Game = preload("res://src/core/game.gd")
const Data = preload("res://src/data/data.gd")
const Insignia = preload("res://src/ui/insignia.gd")

const NOMBRE := {"hp": "Vida", "str": "Fuerza", "skl": "Precisión", "spd": "Velocidad", "def": "Defensa"}
# las habilidades que cambian la cuenta de cada número, y las que ya vienen sumadas en él
const TOCAN := {
	"vida": ["temple", "cuidado"],
	"fuerza": ["temple", "plantado", "ensanado", "perforante"],
	"precision": ["punteria", "pulso"],
	"velocidad": ["dobleFilo", "arremetida", "escurridizo", "aplomo"],
	"defensa": ["guardia"],
	"movimiento": ["golpeYFuga", "curaYPaso", "apoyoYPaso", "pasoLigero"]}
const SUMADAS := {"vida": ["vigor"], "velocidad": ["reflejos"], "defensa": ["blindaje"], "movimiento": ["zancada"]}


static func de(s: Dictionary, u: Dictionary, que: String) -> Dictionary:
	var e := {"titulo": "", "valor": "", "parrafos": [], "filas": []}
	if que.begins_with("saber:"):
		_saber(u, int(que.substr(6)), e)
		return e
	match que:
		"clase": _clase(u, e)
		"vida": _vida(s, u, e)
		"exp": _exp(u, e)
		"estado": _estado(s, u, e)
		"fuerza", "precision", "velocidad", "defensa", "movimiento": _numero(s, u, que, e)
		"arma": _arma(s, u, e)
		"cura":
			e.titulo = "Cura"
			e.valor = "+%d" % Game.heal_of(u)
			e.parrafos.append("Le devuelve %d de vida a quien tenga al lado, una vez por turno. Ese turno no ataca." % Game.heal_of(u))
		"apoyo":
			e.titulo = "Apoyo"
			e.valor = "a %d casillas" % Game.apoyo_of(u)
			e.parrafos.append("Burbuja láser: el próximo ataque que reciba quien está adentro no le hace nada.")
			e.parrafos.append("Señuelo: todo bicho que tenga a su alcance a quien lo lleva lo ataca, y deja lo demás. A las personas no las atrae.")
			e.parrafos.append("Una de las dos por turno, en alguien que esté a %d casillas o menos, o en sí mismo. Duran hasta el turno siguiente." % Game.apoyo_of(u))
			e.parrafos.append("En cada capítulo hay %d burbujas y %d señuelos%s. Quedan %d y %d." % [Game.uses_total(u), Game.uses_total(u), " (uno más de cada uno por «Cargas extra»)" if Game._sabe(u, "reserva") else "", Game.uses_left(u, "burb"), Game.uses_left(u, "cebo")])
		"gancho":
			var trae := 3 if Game._sabe(u, "tironFuerte") else 2
			e.titulo = "Gancho"
			e.valor = "trae %d casillas" % trae
			e.parrafos.append("Alcanza en línea recta, y a quien golpea lo arrastra hacia sí. A un perforador, la mitad.")
			e.parrafos.append("Si en el camino hay un hueco del piso, el enemigo se cae y no vuelve.")
			e.parrafos.append("También trae a un compañero sin lastimarlo, por encima de los huecos. El compañero conserva su turno.")
		"bomba":
			var carga: Dictionary = Game.charge_of(u)
			var saca: Array = Game.charge_damage(u)
			e.titulo = "Cargas"
			e.valor = "%d de %d" % [Game.charges_left(u), Game.charges_total(u)]
			e.parrafos.append("Se lanzan a una casilla a la vista, a %d pasos o menos, y estallan en el acto. No fallan." % int(carga.lejos))
			e.filas.append(["A quien esté en el centro", "%d de daño" % saca[0]])
			e.filas.append(["A los de alrededor", "%d de daño" % saca[1]])
			e.filas.append(["Y los empuja", "%d casillas" % int(carga.empuja)])
			e.parrafos.append("El empujón es hacia afuera, alejándolos del centro. A un perforador, la mitad. Si llegan a un hueco del piso, el enemigo se cae y no vuelve; un compañero se agarra del borde.")
			e.parrafos.append("A los compañeros no los hiere ni los mueve, por «Mecha segura»." if Game._sabe(u, "cargaAmiga") else "También alcanza a los compañeros.")
		"escudo":
			e.titulo = "Escudo"
			e.valor = "a quien tenga al lado"
			e.parrafos.append("Cuando un enemigo ataca a un compañero que está pegado a %s, el golpe lo recibe %s, con su propia defensa." % [u.name, u.name])
			if Game._sabe(u, "escudoFirme"): e.parrafos.append("Por «Escudo firme», esos golpes le hacen 3 menos.")
			if Game._sabe(u, "contragolpe"): e.parrafos.append("Por «Contragolpe», quien lo golpea cuerpo a cuerpo recibe 3 de daño.")
		"espuma":
			e.titulo = "Espuma de sellado"
			e.valor = "a %d casillas" % Game.foam_of(s, u)
			e.parrafos.append("Tapa grietas sin tener que llegar hasta ellas, y en el piso levanta una pared de %d casillas que frena al enjambre durante %d turnos%s." % ([Game.foam_long(s, u), Game.foam_lasts(s, u), " (dos casillas y un turno más por «Pared larga»)" if Game._sabe(u, "paredLarga") else ""] if s.has("gomas") else [3, 3, ""]))
			e.parrafos.append("La pared se puede girar antes de echarla.")
			e.filas.append(["Cargas que quedan", str(int(s.get("espuma", 0)))])
		"adrenalina":
			e.titulo = "Adrenalina"
			e.valor = "ya la usó" if int(u.adre) <= 0 else ("una dosis" if int(u.adre) == 1 else "%d dosis" % int(u.adre))
			e.parrafos.append("Cada dosis devuelve %d de vida: a sí mismo o a quien esté al lado. Usarla gasta el turno." % Game.ADRENALINA)
		"burbuja":
			e.titulo = "Burbuja láser"
			e.parrafos.append("%s no le %s nada. Se apaga al empezar el turno siguiente." % (["El próximo ataque", "hace"] if int(u.burbuja) == 1 else ["Los dos próximos ataques", "hacen"]))
		"senuelo":
			e.titulo = "Señuelo"
			e.parrafos.append("Todo bicho que lo tenga a su alcance lo ataca y deja lo demás. A las personas no las atrae. Se le va al empezar el turno siguiente.")
		"debil":
			e.titulo = "Ciclo cortado"
			e.parrafos.append("Despertó antes de que terminara el deshielo. Perdió un poco de cada número, y no lo recupera en toda la campaña.")
	return e


static func _nuestro(u: Dictionary) -> bool:
	return u.team == "player"


static func _clase(u: Dictionary, e: Dictionary) -> void:
	var cls: Dictionary = Game.class_of(u)
	e.titulo = str(cls.name)
	if u.has("lvl"): e.valor = "Nivel %d" % int(u.lvl)
	if cls.has("note"): e.parrafos.append(str(cls.note))
	if not u.has("xp"): return
	var faltan: int = cls.get("skills", []).size() - int(u.get("picks", 0)) - int(u.get("pend", 0))
	if faltan > 0:
		e.parrafos.append("Todavía puede aprender %s: elige una en %s." % (["una habilidad nueva", "el próximo nivel"] if faltan == 1 else ["%d habilidades nuevas" % faltan, "cada uno de los próximos niveles"]))
	var dejadas: Array = Game.discarded(u).map(func(id): return Insignia.nombre(id))
	if not dejadas.is_empty():
		e.parrafos.append("%s lo que dejó de lado, una por nivel: %s." % ["Después puede aprender" if faltan > 0 else "En los próximos niveles puede aprender", ", ".join(dejadas)])
	var crece: Dictionary = cls.get("grow", {})
	for k in NOMBRE:
		if crece.has(k): e.filas.append(["%s, al subir de nivel" % NOMBRE[k], _cuanto_crece(int(crece[k]))])


static func _cuanto_crece(p: int) -> String:
	if p >= 100: return "+1 siempre" if p == 100 else "+1 o +2"
	return "+1 el %d%%" % p


static func _vida(s: Dictionary, u: Dictionary, e: Dictionary) -> void:
	e.titulo = "Vida"
	e.valor = "%d/%d" % [u.hp, u.maxhp]
	var nave: bool = s.has("kind")
	if _nuestro(u) and nave:
		e.parrafos.append("Si llega a cero, muere, y la campaña sigue sin esa persona.")
		e.parrafos.append("Se recupera con una cura o con adrenalina, y vuelve a estar llena al empezar cada capítulo.")
	else: e.parrafos.append("Cuando llega a cero, cae.")
	if int(u.get("comida", 0)) > 0: e.parrafos.append("%d son de la ración entera: valen solo en este capítulo." % int(u.comida))
	_habilidades(u, "vida", e)
	_crecimiento(u, "hp", e)


static func _exp(u: Dictionary, e: Dictionary) -> void:
	e.titulo = "Experiencia"
	e.valor = "%d/%d" % [int(u.xp), Game.XP_NIVEL]
	e.parrafos.append("Con %d más pasa al nivel %d: suben sus números y, mientras le quede alguna, aprende una habilidad." % [Game.XP_NIVEL - int(u.xp), int(u.lvl) + 1])
	if Game._sabe(u, "aprendiz"): e.parrafos.append("Por «Buen aprendiz», todo lo que gana vale una vez y media.")
	e.filas.append(["Derribar a alguien de su nivel", str(Game.XP_BAJA)])
	e.filas.append(["Por cada nivel que el otro le lleve", "+%d" % Game.XP_POR_NIVEL])
	e.filas.append(["Por cada nivel que le lleve al otro", "−%d" % Game.XP_POR_NIVEL])
	e.filas.append(["Golpear sin derribar", "la décima parte"])
	if Game.heal_of(u) > 0: e.filas.append(["Curar", str(Game.XP_CURA)])
	if Game.apoyo_of(u) > 0: e.filas.append(["Poner una burbuja o un señuelo", str(Game.XP_APOYO)])
	e.filas.append(["Cumplir algo que pide el mapa", str(Game.XP_OBJETIVO)])


static func _estado(s: Dictionary, u: Dictionary, e: Dictionary) -> void:
	e.titulo = "Estado"
	if Game.frozen(u):
		e.parrafos.append("Congelado: no se mueve, no esquiva y no responde. Romperlo enseña cuatro veces menos que derribarlo despierto.")
		e.parrafos.append("Cada tripulante que termina lo suyo a %d casillas o menos le quita hielo en el momento, y cada turno seguido le quita más. Sin hielo, despierta ahí mismo." % int(s.ice.cerca))
		e.filas.append(["Hielo que le queda", "%d de %d" % [int(u.hielo.n), int(u.hielo.max)]])
		if int(u.hielo.racha) > 0: e.filas.append(["Turnos seguidos con calor cerca", str(int(u.hielo.racha))])
	elif Game.dizzy(s, u) and u.team == "player": e.parrafos.append("Recién sale de la cuna: en este turno solo puede caminar.")
	elif u.stun > 0: e.parrafos.append("Aturdido: pierde su próximo turno, y no contesta cuando lo atacan." if s.has("kind") else "En el suelo: no actúa ni contesta, y quien lo ataca no falla por su velocidad.")
	if u.noShield: e.parrafos.append("Sin escudo: 2 menos de defensa.")


static func _numero(s: Dictionary, u: Dictionary, que: String, e: Dictionary) -> void:
	var w = Game.weapon_of(u)
	match que:
		"fuerza":
			e.titulo = "Fuerza"
			e.valor = str(u.str)
			e.parrafos.append("Se suma al poder del arma: es el daño de cada golpe, antes de restarle la defensa del otro.")
			if w != null: e.filas.append([str(w.name), "%d + %d = %d de daño" % [u.str, w.mt, u.str + w.mt]])
			_crecimiento(u, "str", e)
		"precision":
			e.titulo = "Precisión"
			e.valor = str(u.skl)
			e.parrafos.append("Cada punto suma 2 al golpe, que es cuántas veces de cada cien acierta. A eso se le resta el doble de la velocidad del otro.")
			if w != null: e.filas.append([str(w.name), "%d + %d = %d de golpe" % [w.hit, u.skl * 2, w.hit + u.skl * 2]])
			_crecimiento(u, "skl", e)
		"velocidad":
			e.titulo = "Velocidad"
			e.valor = str(u.spd)
			e.parrafos.append("Cada punto le resta 2 al golpe de quien ataque a %s. Y con %d de ventaja sobre el otro, golpea dos veces." % [u.name, 3 if Game.skills_of(u).has("dobleFilo") else 4])
			e.filas.append(["Golpe que le quita al rival", "−%d" % (u.spd * 2)])
			_crecimiento(u, "spd", e)
		"defensa":
			e.titulo = "Defensa"
			e.valor = str(u.def - (2 if u.noShield else 0))
			e.parrafos.append("Se le resta al daño de cada golpe que recibe.")
			_crecimiento(u, "def", e)
		"movimiento":
			e.titulo = "Movimiento"
			e.valor = str(u.mov)
			e.parrafos.append("Cuántas casillas puede andar en un turno.%s" % (({"peso": " Con un bulto en brazos, una menos.", "motin": " Con alguien en brazos, una menos."}.get(s.get("kind"), " Con una caja en brazos, una menos.")) if s.has("cajas") else ""))
			if int(u.get("paso", 0)) > 0: e.parrafos.append("En este turno tiene %d más." % int(u.paso))
	_habilidades(u, que, e)


static func _crecimiento(u: Dictionary, k: String, e: Dictionary) -> void:
	var g: Dictionary = Game.class_of(u).get("grow", {})
	if u.has("xp") and g.has(k): e.filas.append(["Al subir de nivel", _cuanto_crece(int(g[k]))])


static func _habilidades(u: Dictionary, que: String, e: Dictionary) -> void:
	for id in Game.skills_of(u):
		var h: Dictionary = Data.SKILLS.get(id, {})
		if TOCAN.get(que, []).has(id): e.parrafos.append("%s: %s" % [h.name, _minuscula(str(h.text))])
		elif SUMADAS.get(que, []).has(id): e.parrafos.append("%s ya está sumado: %s" % [h.name, _minuscula(str(h.text))])


static func _minuscula(t: String) -> String:
	return t.left(1).to_lower() + t.substr(1)


static func _arma(s: Dictionary, u: Dictionary, e: Dictionary) -> void:
	var w = Game.weapon_of(u)
	if w == null: return
	e.titulo = str(w.name)
	if w.get("pierce", false): e.parrafos.append("Atraviesa: en el mismo golpe le da a todo lo que haya en la línea, también a un compañero. Al contraatacar, igual.")
	if w.get("tiro", false): e.parrafos.append("Dispara sin que importe el desnivel.")
	if w.min > 1: e.parrafos.append("No sirve contra quien esté pegado.")
	if w.get("drena", false): e.parrafos.append("Recupera de vida lo que hace de daño.")
	e.filas.append(["Daño, con su fuerza", "%d + %d = %d" % [w.mt, u.str, w.mt + u.str]])
	e.filas.append(["Golpe, con su precisión", "%d + %d = %d" % [w.hit, u.skl * 2, w.hit + u.skl * 2]])
	e.filas.append(["Alcance", "%d casilla%s" % [w.min, "" if w.min == 1 else "s"] if w.min == w.max else "de %d a %d casillas" % [w.min, w.max]])
	# a qué le gana y qué le gana, de lo que llevan los del otro bando
	var gana := []
	var pierde := []
	for o in s.units:
		if not o.alive or Game.friendly(o, u): continue
		var suya = Game.weapon_of(o)
		if suya == null: continue
		var t: int = Data.triangle(w, suya)
		var n := str(suya.name)
		if t > 0 and not gana.has(n): gana.append(n)
		elif t < 0 and not pierde.has(n): pierde.append(n)
	if not gana.is_empty(): e.filas.append(["Contra %s" % ", ".join(gana), "+1 de daño, +15 de golpe"])
	if not pierde.is_empty(): e.filas.append(["Contra %s" % ", ".join(pierde), "−1 de daño, −15 de golpe"])


# La habilidad n de las que sabe: qué hace, y qué se dejó de lado al elegirla.
static func _saber(u: Dictionary, n: int, e: Dictionary) -> void:
	var habs: Array = Game.skills_of(u)
	if n >= habs.size(): return
	var id: String = habs[n]
	var h: Dictionary = Data.SKILLS.get(id, {})
	e.titulo = str(h.get("name", id))
	e.valor = Insignia.tipo(id)
	e.parrafos.append(str(h.get("text", "")))
	e.parrafos.append("Funciona sola: no hay que usarla ni gasta el turno.")
	var cls: Dictionary = Game.class_of(u)
	if not u.has("xp"): e.parrafos.append("La tienen todos los de su clase.")
	elif cls.get("sabe", []).has(id): e.parrafos.append("La sabe desde el principio de la campaña.")
	elif str(cls.get("primero", "")) == id: e.parrafos.append("Es lo primero que aprende en su puesto nuevo.")
	else:
		for par in cls.get("skills", []):
			if not par.has(id): continue
			for otra in par:
				if not habs.has(otra): e.parrafos.append("Al elegirla dejó de lado «%s»: %s Podrá aprenderla más adelante." % [Insignia.nombre(otra), _minuscula(Insignia.que_hace(otra))])
