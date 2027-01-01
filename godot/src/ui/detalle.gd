extends Control
# La ficha de detalle de un personaje. En el medio queda su pieza, vista de cerca en el
# tablero (de eso se ocupa main.gd, ver_detalle); a la izquierda, quién es: el retrato en
# grande, el nombre y su historia; a la derecha, lo que sirve para jugar: la clase, el nivel,
# los números, el arma y las habilidades. Nada va en una placa: de cada costado sale una sombra
# desenfocada que se deshace hacia el centro. En una pantalla angosta hay una sola, abajo.
#
# Con la tecla de la ficha otra vez (o tocando un dato) se recorren los datos: uno queda
# señalado, y en el lugar de la historia se lee qué es y de dónde sale (ver explica.gd). El de
# la lealtad cuenta todo lo que la fue moviendo, capítulo por capítulo. En una pantalla angosta
# la explicación se abre debajo del dato.

const Game = preload("res://src/core/game.gd")
const Data = preload("res://src/data/data.gd")
const Arma = preload("res://src/ui/arma.gd")
const IconoArma = preload("res://src/ui/icono_arma.gd")
const IconoMenu = preload("res://src/ui/icono_menu.gd")
const Insignia = preload("res://src/ui/insignia.gd")
const Explica = preload("res://src/ui/explica.gd")
const VELO := preload("res://src/render/shaders/velo.gdshader")
const RETRATO := preload("res://src/render/shaders/retrato.gdshader")

const TINTA := Color("f3f6fc")
const TENUE := Color(0.86, 0.88, 0.92, 0.80)
const ORO := Color("f0c264")
const VERDE := Color("8fe0b0")
const AMBAR := Color("f2cf6b")
const ROJO := Color("f07a6a")
const LILA := Color("cfc0ff")
const ANGOSTA := 700.0                      # de acá para abajo, todo en una sola columna

var hud                                     # la interfaz: de ahí salen la letra y los retratos
var quien = null                            # la unidad que muestra
var _velo: ColorRect                        # la sombra de la izquierda, y la de los datos
var _velo_datos: ColorRect
var _cara: TextureRect
var _izq: VBoxContainer
var _rollo: ScrollContainer
var datos: VBoxContainer
var _pie: HBoxContainer
var _recortes := {}                         # look -> el retrato sin el aire de alrededor
# --- recorrer los datos ---
var _s := {}
var mira := ""                              # el dato señalado (el que de items); "" si no se están recorriendo
var items: Array = []                       # lo que se puede señalar, en orden: { que, nodos }
var _ultimo := ""                           # el que se miró la última vez: por ahí se vuelve a empezar
var _realce: Realce
var _panel: VBoxContainer                   # la explicación, en el lugar de la historia
var _panel_rollo: ScrollContainer
var _adentro: VBoxContainer                 # o debajo del dato, en una pantalla angosta


func armar(interfaz) -> void:
	hud = interfaz
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	gui_input.connect(_puntero)
	mouse_exited.connect(func():
		_realce.encima = Rect2()
		hud.sin_globo())
	_velo = _sombra(Color(0.022, 0.027, 0.042, 0.68), 0)
	add_child(_velo)
	_velo_datos = _sombra(Color(0.022, 0.027, 0.042, 0.72), 1)
	add_child(_velo_datos)
	_cara = TextureRect.new()
	_cara.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_cara.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_cara.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cara.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_cara.material = ShaderMaterial.new()
	_cara.material.shader = RETRATO
	add_child(_cara)
	_izq = hud._columna(0)
	_izq.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_izq)
	_panel = hud._columna(0)
	_panel.visible = false
	add_child(_panel)
	_realce = Realce.new()
	_realce.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_realce)
	_rollo = ScrollContainer.new()
	_rollo.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(_rollo)
	datos = hud._columna(9)
	datos.size_flags_horizontal = Control.SIZE_FILL            # su ancho se lo da acomodar()
	_rollo.add_child(datos)
	_pie = hud._fila(8)
	add_child(_pie)


# desde: de qué costado sale (ver el shader).
func _sombra(tinte: Color, desde: int) -> ColorRect:
	var c := ColorRect.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = VELO
	m.set_shader_parameter("tinte", tinte)
	m.set_shader_parameter("luz", 0.55)
	m.set_shader_parameter("turbio", 3.6)
	m.set_shader_parameter("desde", desde)
	c.material = m
	return c


func angosta() -> bool:
	return hud._raiz.size.x < ANGOSTA


# Cuánto agrandar la letra y los márgenes: 1 en una ventana de 800 de alto.
func _escala() -> float:
	return clampf(hud._raiz.size.y / 800.0, 0.62, 1.25)


# Dónde tiene que quedar la pieza en la pantalla, y cuánto lugar tiene alrededor.
func centro() -> Vector2:
	var tam: Vector2 = hud._raiz.size
	if angosta():
		return Vector2(tam.x / 2, (tam.y - _alto_de_abajo()) / 2)
	return Vector2(tam.x / 2, tam.y * 0.53)


# Cuántas unidades de pantalla mide ahí una casilla.
func zoom() -> float:
	var tam: Vector2 = hud._raiz.size
	var alto := centro().y * 2.0
	return clampf(minf(tam.x, alto) * 0.45 if angosta() else minf(tam.x * 0.62, alto) * 0.33, 78.0, 300.0)


func _alto_de_abajo() -> float:
	return minf(hud._raiz.size.y * 0.58, 500.0)


# ---------- lo que muestra ----------

func mostrar(s: Dictionary, u: Dictionary) -> void:
	var antes := _indice()
	_s = s
	quien = u
	items = []
	_adentro = null
	_realce.encima = Rect2()
	hud.sin_globo()
	for caja in [_izq, datos, _pie]:
		for viejo in caja.get_children():
			caja.remove_child(viejo)
			viejo.queue_free()
	var chica := angosta()
	_cara.visible = not chica
	_velo.visible = not chica
	_izq.visible = not chica and mira == ""
	_cara.texture = _recorte(hud.cara_de(u))
	if chica:
		_cabecera_angosta(u)
	else:
		_quien_es(u)
	_datos(s, u)
	if mira != "" and _indice() < 0:                         # esta persona no tiene ese dato: el que queda en su lugar
		mira = items[clampi(antes, 0, items.size() - 1)].que
	_botones()
	_rollo.scroll_vertical = 0
	_explicar()
	acomodar()
	hud._aparecer(self)


static func _lore(u: Dictionary) -> String:
	var de: Dictionary = Data.ELENCO.get(str(u.id), {})
	return str(de.get("lore", Game.class_of(u).get("note", "")))


# quien tomó el puesto de otro (Nico, Vera) lo lleva en la ficha
static func _cargo(u: Dictionary) -> String:
	var cls: Dictionary = Game.class_of(u)
	var de: Dictionary = Data.ELENCO.get(str(u.id), {})
	return str(cls.name) if cls.has("primero") else str(de.get("cargo", cls.name))


func _acento(u: Dictionary) -> Color:
	return ORO if u.team == "player" else (hud.TEAM_COLOR[u.team] as Color)


# A la izquierda: el nombre, una línea y su historia.
func _quien_es(u: Dictionary) -> void:
	var k := _escala()
	var nombre: Label = hud._texto(str(u.name), int(54 * k), TINTA)
	nombre.add_theme_font_override("font", hud._fuente_fuerte)
	nombre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_izq.add_child(nombre)
	var raya := Raya.new()
	raya.color = _acento(u)
	raya.custom_minimum_size.y = 14 * k
	_izq.add_child(raya)
	var historia := _lore(u)
	if historia != "":
		var l: Label = hud._texto(historia, int(roundf(17 * maxf(k, 0.8))), Color(0.93, 0.95, 1.0, 0.94), true)
		l.add_theme_constant_override("line_spacing", int(5 * k))
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_izq.add_child(l)


# En una pantalla angosta: el retrato chico, el nombre y la historia, arriba de los datos.
func _cabecera_angosta(u: Dictionary) -> void:
	var f: HBoxContainer = hud._fila(14)
	datos.add_child(f)
	var cara: TextureRect = hud._retratera(92, 92)
	cara.texture = _recorte(hud.cara_de(u))
	cara.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	cara.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	f.add_child(cara)
	var c: VBoxContainer = hud._columna(4)
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	f.add_child(c)
	var nombre: Label = hud._texto(str(u.name), 28, TINTA)
	nombre.add_theme_font_override("font", hud._fuente_fuerte)
	c.add_child(nombre)
	var raya := Raya.new()
	raya.color = _acento(u)
	raya.custom_minimum_size.y = 6
	c.add_child(raya)
	var historia := _lore(u)
	if historia != "":
		datos.add_child(hud._texto(historia, 14, Color(0.93, 0.95, 1.0, 0.94), true))
	_aire()


# Lo que separa una parte de la siguiente es el espacio, no una línea.
func _aire() -> void:
	var c := Control.new()
	c.custom_minimum_size.y = 8 if angosta() else 14 * _escala()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	datos.add_child(c)


func _rotulo(texto: String) -> void:
	_aire()
	datos.add_child(hud._texto(texto, 11, Color(TENUE, 0.62)))


# nodos: lo que se ve de ese dato; el recuadro que lo señala los abarca.
func _item(que: String, nodos: Array) -> void:
	items.append({"que": que, "nodos": nodos})


func _renglon(que: String, rotulo: String, valor: String, color: Color = TINTA) -> void:
	var f: HBoxContainer = hud._fila(10)
	var r: Label = hud._texto(rotulo, 13, TENUE)
	r.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	f.add_child(r)
	var v: Label = hud._texto(valor, 13, color, true)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	f.add_child(v)
	datos.add_child(f)
	_item(que, [f])


func _barra(valor: float, color: Color, alto: float) -> ProgressBar:
	var b: ProgressBar = hud._barra(60, alto, color)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.value = valor
	return b


# Cuánto confía en el capitán: el medidor va del rojo al verde, con el medio marcado. El
# capitán no lo lleva, ni nadie si el capitán ya no está.
func _lealtad(s: Dictionary, u: Dictionary) -> void:
	var v = Game.loyalty(s, u)
	if v == null:
		return
	_aire()
	var f: HBoxContainer = hud._fila(10)
	datos.add_child(f)
	var rot: Label = hud._texto("Lealtad al capitán", 13, TENUE)
	rot.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	f.add_child(rot)
	f.add_child(hud._texto(palabra_de_lealtad(v), 14, Medidor.tono(float(v) / Game.LEAL_TOPE).lerp(Color.WHITE, 0.25)))
	var m := Medidor.new()
	m.valor = float(v) / Game.LEAL_TOPE
	m.custom_minimum_size.y = 20
	m.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	datos.add_child(m)
	_item("lealtad", [f, m])


static func palabra_de_lealtad(v: float) -> String:
	if v <= -4: return "En contra"
	if v <= -1: return "Desconfía"
	if v < 1: return "Sin decidir"
	return "Confía" if v < 4 else "Leal"


# A la derecha: lo que sirve para jugar.
func _datos(s: Dictionary, u: Dictionary) -> void:
	var cls: Dictionary = Game.class_of(u)
	var w = Game.weapon_of(u)
	var color: Color = hud.TEAM_COLOR[u.team]
	# la clase y el nivel
	var cab: HBoxContainer = hud._fila(8)
	datos.add_child(cab)
	var k := 1.0 if angosta() else maxf(_escala(), 0.85)
	var cargo: Label = hud._texto(_cargo(u), 17 if angosta() else int(24 * k), TINTA, true)
	cargo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cargo.size_flags_vertical = Control.SIZE_SHRINK_END
	cab.add_child(cargo)
	if u.has("lvl"):
		var n: Label = hud._texto("Nivel %d" % int(u.lvl), 17, ORO if u.team == "player" else TINTA)
		n.size_flags_vertical = Control.SIZE_SHRINK_END
		cab.add_child(n)
	if u.has("xp"):                                          # (del enjambre ya se dice todo del otro lado)
		_item("clase", [cab])
	if not angosta():                                        # la misma línea que bajo el nombre, del otro lado
		var raya := Raya.new()
		raya.color = _acento(u)
		raya.al_reves = true
		raya.custom_minimum_size.y = 12 * k
		datos.add_child(raya)
	# la vida y la experiencia
	var r: float = float(u.hp) / u.maxhp
	var tabla := GridContainer.new()
	tabla.columns = 3
	tabla.add_theme_constant_override("h_separation", 10)
	tabla.add_theme_constant_override("v_separation", 5)
	datos.add_child(tabla)
	tabla.add_child(hud._texto("Vida", 13, TENUE))
	tabla.add_child(_barra(r * 100, VERDE if r > 0.5 else (AMBAR if r > 0.25 else ROJO), 9))
	tabla.add_child(_numero("%d/%d" % [u.hp, u.maxhp], 15))
	_item("vida", [tabla.get_child(0), tabla.get_child(2)])
	if u.has("xp"):
		tabla.add_child(hud._texto("Exp", 13, TENUE))
		tabla.add_child(_barra(u.xp, ORO, 5))
		tabla.add_child(_numero("%d/%d" % [int(u.xp), Game.XP_NIVEL], 13))
		_item("exp", [tabla.get_child(3), tabla.get_child(5)])
	var marcas := []
	if Game.frozen(u):
		marcas.append("Congelado · hielo %d de %d" % [int(u.hielo.n), int(u.hielo.max)])
	elif Game.dizzy(s, u) and u.team == "player":
		marcas.append("Recién despierta: este turno solo camina")
	elif u.stun > 0:
		marcas.append("Aturdido" if s.has("kind") else "En el suelo (%d)" % u.stun)
	if u.noShield:
		marcas.append("Sin escudo")
	if not marcas.is_empty():
		datos.add_child(hud._texto(" · ".join(marcas), 13, AMBAR))
		_item("estado", [datos.get_child(-1)])
	_lealtad(s, u)
	# los números
	_aire()
	for par in [["Fuerza", u.str, "fuerza"], ["Precisión", u.skl, "precision"], ["Velocidad", u.spd, "velocidad"],
			["Defensa", u.def - (2 if u.noShield else 0), "defensa"], ["Movimiento", u.mov, "movimiento"]]:
		var f: HBoxContainer = hud._fila(12)
		var ic := Simbolo.new()
		ic.icono = par[2]
		ic.color = Color(1, 1, 1, 0.78)
		f.add_child(ic)
		var rot: Label = hud._texto(par[0], int(16 * k), TENUE)
		rot.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		f.add_child(rot)
		f.add_child(_numero(str(par[1]), int(20 * k)))
		datos.add_child(f)
		_item(par[2], [f])
	# el arma y lo que lleva encima
	if w != null:
		_aire()
		var f: HBoxContainer = hud._fila(12)
		datos.add_child(f)
		var ic := IconoArma.new(36)
		ic.icono = Arma.de(w)
		ic.color = Color.WHITE
		ic.fondo = Color(1, 1, 1, 0.12)
		f.add_child(ic)
		var c: VBoxContainer = hud._columna(1)
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		f.add_child(c)
		c.add_child(hud._texto(str(w.name), 16, TINTA))
		c.add_child(hud._texto("Poder %d · Golpe %d · Alcance %s" % [w.mt, w.hit, str(w.min) if w.min == w.max else "%d–%d" % [w.min, w.max]], 12, TENUE))
		_item("arma", [f])
	if cls.get("heal", 0) > 0:
		_renglon("cura", "Cura", "+%d por turno, a quien tenga al lado" % Game.heal_of(u), VERDE)
	if Game.apoyo_of(u) > 0:
		_renglon("apoyo", "Apoyo", "burbuja láser o señuelo, a %d casillas o menos" % Game.apoyo_of(u), LILA)
	if cls.has("gancho"):
		_renglon("gancho", "Gancho", "trae a quien engancha, enemigo o compañero", LILA)
	if Game.charges_total(u) > 0:
		_renglon("bomba", "Cargas", "quedan %d de %d" % [Game.charges_left(u), Game.charges_total(u)], LILA)
	if cls.get("escudo", false):
		_renglon("escudo", "Escudo", "recibe los golpes de quien tenga al lado", LILA)
	if s.has("espuma") and Game.foam_of(s, u) > 0:
		_renglon("espuma", "Espuma de sellado", "a %d casillas o menos" % Game.foam_of(s, u), LILA)
	if u.has("adre"):
		var n := int(u.adre)
		_renglon("adrenalina", "Adrenalina", ("%d dosis" % n) if n > 0 else "ya la usó", VERDE if n > 0 else TENUE)
	if int(u.get("burbuja", 0)) > 0:
		_renglon("burbuja", "Burbuja láser", "el próximo ataque no le hace nada" if int(u.burbuja) == 1 else "los dos próximos ataques no le hacen nada", LILA)
	if u.get("senuelo", false):
		_renglon("senuelo", "Señuelo", "atrae los ataques de todo bicho que llegue hasta aquí", AMBAR)
	if u.get("debil", false):
		_renglon("debil", "Ciclo cortado", "despertó antes de tiempo: sus números quedaron más bajos", AMBAR)
	# lo que aprendió: una insignia por habilidad. Al pasar por encima, un globo dice qué hace
	var habs: Array = u.get("skills", [])
	if not habs.is_empty():
		_rotulo("HABILIDADES")
		var f := HFlowContainer.new()
		f.add_theme_constant_override("h_separation", 10)
		f.add_theme_constant_override("v_separation", 10)
		f.mouse_filter = Control.MOUSE_FILTER_IGNORE
		datos.add_child(f)
		var lado := 56.0 if angosta() else minf(58.0 * k, floorf((_ancho_de_los_datos() - 14 - 4 * 10) / 5))      # de a cinco por renglón
		for i in habs.size():
			var ins := Insignia.new(str(habs[i]), lado)
			f.add_child(ins)
			_item("saber:%d" % i, [ins])


func _numero(texto: String, tam: int) -> Label:
	var l: Label = hud._texto(texto, tam, TINTA)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return l


# Abajo a la derecha: pasar a la ficha que sigue, recorrer los datos y cerrar, cada uno con su
# tecla.
func _botones() -> void:
	var sigue := ["Siguiente", "siguiente", func(): hud.pedido.emit("detail_next")]
	for par in [sigue, ["Detalles", "ficha", hud.inspeccionar], ["Cerrar", "volver", hud.close_detail]] if mira == "" else [sigue, ["Volver", "volver", hud.inspeccionar]]:
		var b: Button = hud._boton("%s   %s" % [par[0], hud.tecla(par[1])] if not angosta() else str(par[0]))
		b.add_theme_font_size_override("font_size", 14)
		for estado in ["normal", "hover", "pressed", "focus"]:
			var caja: StyleBoxFlat = hud._caja(Color(1, 1, 1, 0.08 if estado == "normal" else 0.2), Color.TRANSPARENT, 6, 8)
			caja.content_margin_left = 16
			caja.content_margin_right = 16
			b.add_theme_stylebox_override(estado, caja)
		b.pressed.connect(par[2])
		_pie.add_child(b)


# Cambió con qué se juega: los botones nombran otras teclas.
func renombrar() -> void:
	for viejo in _pie.get_children():
		_pie.remove_child(viejo)
		viejo.queue_free()
	_botones()
	acomodar()


# ---------- recorrer los datos ----------

func _indice() -> int:
	for i in items.size():
		if items[i].que == mira:
			return i
	return -1


# Empieza a recorrer los datos, por el último que se miró; si ya se estaba, lo deja.
func inspeccionar(que: String = "") -> void:
	if que == "" and mira != "":
		mira = ""
	else:
		mira = que if que != "" else _ultimo
		if _indice() < 0:
			mira = items[0].que
	_cambio()


# El dato de arriba (-1) o el de abajo (1); del último se vuelve al primero.
func mover(paso: int) -> void:
	if mira != "":
		mira = items[posmod(_indice() + paso, items.size())].que
		_cambio()


func dejar() -> void:
	mira = ""
	_panel.visible = false


func _cambio() -> void:
	if mira != "":
		_ultimo = mira
	_izq.visible = not angosta() and mira == ""
	_explicar()
	renombrar()
	if mira != "":
		_mostrar_el_dato.call_deferred()


# Que el dato señalado y, si va debajo, lo que se cuenta de él queden a la vista; si no entran
# los dos, el dato arriba de todo.
func _mostrar_el_dato() -> void:
	for i in 2:                                               # los textos partidos tardan en saber su alto
		await get_tree().process_frame
	if _indice() < 0:
		return
	var arriba: float = _marco_entero(_indice()).position.y - _rollo.position.y + _rollo.scroll_vertical
	var abajo: float = arriba + _marco_entero(_indice()).size.y
	if _adentro != null:
		abajo = _adentro.position.y + _adentro.size.y + 6
	var va: float = _rollo.scroll_vertical
	if abajo - arriba > _rollo.size.y or arriba < va:
		va = arriba
	elif abajo > va + _rollo.size.y:
		va = abajo - _rollo.size.y
	_rollo.scroll_vertical = roundi(va)


# Los clics y el puntero, que llegan de cualquier parte de la ficha: tocar un dato lo señala;
# tocar afuera deja de recorrerlos o, si no se estaba, cierra la ficha.
func _puntero(e: InputEvent) -> void:
	if e is InputEventMouseMotion:
		var i := _en(e.position)
		_realce.encima = _marco(i) if i >= 0 and items[i].que != mira else Rect2()
		if i >= 0 and _es_insignia(i) and items[i].que != mira and not angosta():
			hud.globo(items[i].nodos[0].habilidad, items[i].nodos[0].get_global_rect())
		else:
			hud.sin_globo()
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if i >= 0 else Control.CURSOR_ARROW
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		var i := _en(e.position)
		if i >= 0:
			hud.sin_globo()
			if items[i].que != mira:
				hud.inspeccionar(items[i].que)
		elif mira == "":
			hud.close_detail()
		elif not (_panel.visible and _panel.get_rect().has_point(e.position)) and not _rollo.get_rect().has_point(e.position):
			hud.inspeccionar()


# El dato que hay en ese punto, o -1.
func _en(p: Vector2) -> int:
	if _rollo.get_rect().grow_individual(12, 6, 12, 6).has_point(p):
		for i in items.size():
			if _marco(i).has_point(p):
				return i
	return -1


func _es_insignia(i: int) -> bool:
	return items[i].nodos[0] is Insignia


# El recuadro del dato i, y lo que se ve de él en la columna. Un dato ocupa el renglón entero; una
# insignia, solo su lugar.
func _marco_entero(i: int) -> Rect2:
	var r := Rect2()
	for n in items[i].nodos:
		var q: Rect2 = get_global_transform().affine_inverse() * n.get_global_rect()
		r = q if r.size == Vector2.ZERO else r.merge(q)
	if _es_insignia(i):
		return r.grow(4)
	return Rect2(_rollo.position.x, r.position.y, datos.size.x, r.size.y).grow_individual(12, 4, 12, 4)


func _marco(i: int) -> Rect2:
	return _marco_entero(i).intersection(_rollo.get_rect().grow_individual(12, 6, 12, 6))


# Escribe lo que se cuenta del dato señalado: a la izquierda, o debajo del dato si es angosta.
func _explicar() -> void:
	for viejo in _panel.get_children():
		_panel.remove_child(viejo)
		viejo.queue_free()
	if _adentro != null:
		datos.remove_child(_adentro)
		_adentro.queue_free()
		_adentro = null
	_panel_rollo = null
	_panel.visible = mira != "" and not angosta()
	if mira == "":
		return
	var e: Dictionary = Explica.de(_s, quien, mira)
	var historia := []
	if mira == "lealtad":
		var v = Game.loyalty(_s, quien)
		historia = Game.loyalty_story(_s, str(quien.id))
		e.titulo = "Lealtad al capitán"
		e.valor = hud.con_signo(v)
		e.parrafos.append("%s. Va de −%d a %d: con 1 o más, confía en el capitán; con −1 o menos, desconfía." % [palabra_de_lealtad(v), Game.LEAL_TOPE, Game.LEAL_TOPE])
	var chica := angosta()
	var k := 0.86 if chica else maxf(_escala(), 0.8)
	var caja: VBoxContainer
	if chica:
		caja = hud._columna(6)
		_adentro = caja
		var tras: Node = items[_indice()].nodos[-1]
		while tras.get_parent() != datos:
			tras = tras.get_parent()
		datos.add_child(caja)
		datos.move_child(caja, tras.get_index() + 1)
	else:
		_panel.add_child(hud._texto(str(quien.name), int(16 * k), _acento(quien)))
		var cab: HBoxContainer = hud._fila(12)
		_panel.add_child(cab)
		var titulo: Label = hud._texto_corto(int(27 * k), TINTA)
		titulo.text = e.titulo
		titulo.add_theme_font_override("font", hud._fuente_fuerte)
		titulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cab.add_child(titulo)
		if e.valor != "":
			var valor: Label = hud._texto(e.valor, int(20 * k), TINTA)
			valor.size_flags_vertical = Control.SIZE_SHRINK_END
			cab.add_child(valor)
		var raya := Raya.new()
		raya.color = _acento(quien)
		raya.custom_minimum_size.y = 14 * k
		_panel.add_child(raya)
	if mira == "lealtad":
		var g := Historia.new()
		g.de(float(Game.loyalty_base(str(quien.id))), historia)
		g.fuente = get_theme_default_font()
		g.custom_minimum_size.y = 118 * k
		(caja if chica else _panel).add_child(g)
	if not chica:
		_panel_rollo = ScrollContainer.new()
		_panel_rollo.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		_panel_rollo.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_panel.add_child(_panel_rollo)
		var m := MarginContainer.new()
		m.add_theme_constant_override("margin_top", int(6 * k))
		m.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_panel_rollo.add_child(m)
		var barra := _panel_rollo.get_v_scroll_bar()
		barra.visibility_changed.connect(func(): m.add_theme_constant_override("margin_right", 12 if barra.visible else 0))
		caja = hud._columna(int(9 * k))
		m.add_child(caja)
	var claro := Color(0.93, 0.95, 1.0, 0.94)
	if mira.begins_with("saber:"):                           # la insignia, en grande; en una angosta, también su nombre
		var id: String = items[_indice()].nodos[0].habilidad
		if chica:
			caja.add_child(hud._texto("%s · %s" % [e.titulo, e.valor], 16, Insignia.tono(id).lerp(Color.WHITE, 0.4)))
		else:
			caja.add_child(Insignia.new(id, 132 * k))
	for p in e.parrafos:
		caja.add_child(hud._texto(p, int(roundf((15.0 if mira == "lealtad" else 16.5) * k)), claro, true))
	for par in e.filas:
		_fila_de(caja, par[0], par[1], k)
	if mira == "lealtad":
		_historial(caja, historia, k)


func _fila_de(caja: VBoxContainer, que: String, cuanto: String, k: float, flecha: float = 0.0) -> void:
	var f: HBoxContainer = hud._fila(10)
	if flecha != 0.0:
		var m := Flecha.new()
		m.sube = flecha > 0
		m.custom_minimum_size = Vector2(11, 20 * k)
		f.add_child(m)
	var l: Label = hud._texto(que, int(roundf(15 * k)), TENUE, true)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	f.add_child(l)
	var v: Label = hud._texto(cuanto, int(roundf(15 * k)), TINTA)
	v.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	f.add_child(v)
	caja.add_child(f)


# Lo que le movió la lealtad, de lo último a lo primero, por capítulo.
func _historial(caja: VBoxContainer, historia: Array, k: float) -> void:
	var cap = null
	for i in range(historia.size() - 1, -1, -1):
		var h: Dictionary = historia[i]
		if cap == null or cap != h.cap:
			cap = h.cap
			_subtitulo(caja, nombre_de_capitulo(cap), k)
		_fila_de(caja, str(h.por) + (" (%d veces)" % int(h.veces) if h.has("veces") else ""), hud.con_signo(h.n), k, h.n)
	_subtitulo(caja, "Al empezar la campaña", k, hud.con_signo(Game.loyalty_base(str(quien.id))))


func _subtitulo(caja: VBoxContainer, texto: String, k: float, valor: String = "") -> void:
	var c := Control.new()
	c.custom_minimum_size.y = 3 * k
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caja.add_child(c)
	var f: HBoxContainer = hud._fila(10)
	var l: Label = hud._texto(texto, int(roundf(14 * k)), ORO)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	f.add_child(l)
	if valor != "":
		f.add_child(hud._texto(valor, int(roundf(15 * k)), TINTA))
	caja.add_child(f)


static func nombre_de_capitulo(id: String) -> String:
	if id == "":
		return "Capítulos anteriores"
	var c: Dictionary = Data.chapter("chapter_" + id)
	return "Capítulo %d · %s" % [int(c.number), c.title]


# ---------- acomodar ----------

func _ancho_de_los_datos() -> float:
	return clampf(hud._raiz.size.x * 0.255, 250, 370)


func acomodar() -> void:
	if hud == null or quien == null:
		return
	_medido = datos.get_combined_minimum_size()
	var tam: Vector2 = hud._raiz.size
	if tam.x <= 0 or tam.y <= 0:
		return
	var chica := angosta()
	var pie := _pie.get_combined_minimum_size()
	var margen: float = 16.0 if chica else clampf(tam.x * 0.022, 14, 34) + 6
	var abajo: float = margen if chica else margen + tam.y * 0.035        # donde terminan las dos columnas
	var ancho: float = tam.x - 2 * margen if chica else _ancho_de_los_datos()
	datos.custom_minimum_size.x = ancho
	datos.size.x = ancho
	for l in datos.find_children("*", "Label", true, false):      # los renglones que se parten necesitan saber su ancho
		if l.autowrap_mode != TextServer.AUTOWRAP_OFF:
			l.custom_minimum_size.x = 0
	var hasta: float = tam.y - abajo - pie.y - (10.0 if chica else 22.0 * _escala())
	var techo: float = tam.y - _alto_de_abajo() if chica else margen
	var alto := minf(datos.get_combined_minimum_size().y, hasta - techo)
	if datos.get_combined_minimum_size().y > hasta - techo:        # no entra: lugar para la barra
		datos.custom_minimum_size.x = ancho - 14
		datos.size.x = ancho - 14
	_rollo.position = Vector2(tam.x - margen - ancho, hasta - alto if chica else techo + (hasta - techo - alto) / 2)
	_rollo.size = Vector2(ancho, alto)
	_pie.size = pie
	_pie.position = Vector2(tam.x - margen - pie.x, tam.y - abajo - pie.y)
	if chica:
		_velo_datos.position = Vector2(0, _rollo.position.y - 90)
		_velo_datos.size = Vector2(tam.x, tam.y - _velo_datos.position.y)
	else:
		_velo_datos.position = Vector2(tam.x * 0.5, 0)
		_velo_datos.size = Vector2(tam.x * 0.5, tam.y)
	_velo_datos.material.set_shader_parameter("desde", 2 if chica else 1)
	_velo_datos.material.set_shader_parameter("fundido", Vector2(1.0 - 90.0 / _velo_datos.size.y, 1.0) if chica else Vector2(0.42, 1.0))
	if chica:
		return
	_velo.position = Vector2.ZERO
	_velo.size = Vector2(tam.x * 0.5, tam.y)
	# la columna de la izquierda: el retrato llega hasta el nombre, que se le monta un poco
	var col: float = clampf(tam.x * 0.3, 230, 430)
	var texto := _alto_de_la_izquierda(col)
	_izq.position = Vector2(margen, tam.y - abajo - texto)
	_izq.size = Vector2(col, texto)
	var sube: float = 46.0 * _escala()
	var piso: float = _izq.position.y + sube
	if mira != "":                                            # recorriendo los datos: siempre el mismo lugar, para que nada salte
		_panel.position = Vector2(margen, tam.y * 0.4)
		_panel.size = Vector2(col, tam.y - abajo - _panel.position.y)
		piso = _panel.position.y - 4 * _escala()
	var hueco := Rect2(0, tam.y * 0.035, col + margen, piso - tam.y * 0.035)
	if _cara.texture != null:
		var t: Vector2 = _cara.texture.get_size()
		var k := minf(hueco.size.x / t.x, hueco.size.y / t.y)
		_cara.size = t * k
		_cara.position = Vector2(hueco.position.x + (hueco.size.x - _cara.size.x) / 2, hueco.end.y - _cara.size.y)
		# contra el borde de la pantalla no hace falta deshacerlo: ahí lo corta la pantalla
		_cara.material.set_shader_parameter("costados", Vector2(0.0 if _cara.position.x < 2.0 else 0.1, 0.1))


# Lo que ocupa el texto de la izquierda con ese ancho. Una etiqueta que se parte no sabe su
# alto hasta que la acomodan: se calcula con la letra.
func _alto_de_la_izquierda(ancho: float) -> float:
	var alto := 0.0
	for n in _izq.get_children():
		if n is Label and n.autowrap_mode != TextServer.AUTOWRAP_OFF:
			n.custom_minimum_size.x = ancho
			var cuerpo: int = n.get_theme_font_size("font_size")
			var f: Font = n.get_theme_font("font")
			var renglones := roundi(f.get_multiline_string_size(n.text, HORIZONTAL_ALIGNMENT_LEFT, ancho, cuerpo).y / f.get_height(cuerpo))
			alto += renglones * (f.get_height(cuerpo) + n.get_theme_constant("line_spacing"))
		else:
			alto += n.get_combined_minimum_size().y
	return alto


# Con todo ya en pantalla, los textos partidos dicen cuánto miden de verdad.
var _medido := Vector2.ZERO

func _process(_delta: float) -> void:
	if not visible:
		return
	var m := datos.get_combined_minimum_size()
	if m != _medido:
		acomodar()
	var i := _indice()
	_realce.llevar(_marco(i) if i >= 0 else Rect2(), hud.reduced)


func rodar(px: float) -> void:
	(_panel_rollo if _panel_rollo != null else _rollo).scroll_vertical += int(px)


# El retrato grande de quien tenga uno (si no, el de siempre), sin el aire de alrededor.
func _recorte(look: String) -> Texture2D:
	if _recortes.has(look):
		return _recortes[look]
	var ruta := "res://art/retratos/grande/%s.webp" % look
	var t: Texture2D = load(ruta) if ResourceLoader.exists(ruta) else hud.retrato(look)
	var img := t.get_image()
	if img.is_compressed():
		img.decompress()
	var a := AtlasTexture.new()
	a.atlas = t
	a.region = Rect2(img.get_used_rect())
	a.filter_clip = true
	_recortes[look] = a
	return a


# La línea bajo el nombre: un trazo del color del bando que se afina.
class Raya extends Control:
	var color := Color.WHITE
	var al_reves := false                   # el trazo, a la derecha

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var y := size.y * 0.35
		draw_rect(Rect2(0, y - 0.5, size.x, 1), Color(color, 0.35))
		draw_rect(Rect2(size.x * 0.7 if al_reves else 0.0, y - 2, size.x * 0.3, 4), color)


# Un medidor de dos lados: rojo a la izquierda, verde a la derecha, y una aguja.
class Medidor extends Control:
	var valor := 0.0                        # de -1 a 1

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	static func tono(v: float) -> Color:
		var medio := Color("d9c98a")
		return medio.lerp(Color("45c98a"), minf(1.0, v * 1.25)) if v > 0.0 else medio.lerp(Color("e5533f"), minf(1.0, -v * 1.25))

	func _draw() -> void:
		var alto := 9.0
		var y := (size.y - alto) / 2
		draw_rect(Rect2(-1, y - 1, size.x + 2, alto + 2), Color(0.02, 0.03, 0.05, 0.75))
		var n := 40
		for i in n:
			var x0 := roundf(size.x * i / n)
			var x1 := roundf(size.x * (i + 1) / n)
			var v := (i + 0.5) / n * 2.0 - 1.0
			# encendido, el tramo del medio a la aguja; lo demás, apagado
			var va := (v >= 0.0 and v <= valor) or (v <= 0.0 and v >= valor)
			draw_rect(Rect2(x0, y, x1 - x0, alto), Color(tono(v), 1.0 if va else 0.5))
		draw_rect(Rect2(size.x / 2 - 1, y - 3, 2, alto + 6), Color(1, 1, 1, 0.55))
		var c := Vector2(clampf(size.x * (valor + 1.0) / 2, 5.0, size.x - 5.0), size.y / 2)
		draw_colored_polygon(PackedVector2Array([c + Vector2(0, -10), c + Vector2(7, 0), c + Vector2(0, 10), c + Vector2(-7, 0)]), Color(0.02, 0.03, 0.05, 0.95))
		draw_colored_polygon(PackedVector2Array([c + Vector2(0, -7.5), c + Vector2(5, 0), c + Vector2(0, 7.5), c + Vector2(-5, 0)]), Color.WHITE)


# El símbolo de un número de la ficha.
class Simbolo extends Control:
	var icono := ""
	var color := Color.WHITE

	func _init() -> void:
		custom_minimum_size = Vector2(17, 17)
		size_flags_vertical = Control.SIZE_SHRINK_CENTER
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		IconoMenu.dibujar(self, icono, size / 2, minf(size.x, size.y) / 2, color)


# Lo que señala un dato: una luz que se apaga hacia la derecha y un filo dorado. El que tiene
# el puntero encima, apenas.
class Realce extends Control:
	var _r := Rect2()
	var encima := Rect2():
		set(v):
			if v != encima:
				encima = v
				queue_redraw()

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func llevar(a: Rect2, de_golpe: bool) -> void:
		if a == _r:
			return
		var salta := de_golpe or _r.size == Vector2.ZERO or a.size == Vector2.ZERO
		_r = a if salta else Rect2(_r.position.lerp(a.position, 0.4), _r.size.lerp(a.size, 0.4))
		if _r.position.distance_to(a.position) + _r.size.distance_to(a.size) < 0.6:
			_r = a
		queue_redraw()

	func _luz(r: Rect2, fuerza: float) -> void:
		var de := Color(1, 1, 1, fuerza)
		var hasta := Color(1, 1, 1, fuerza * 0.18)
		draw_polygon(PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]), PackedColorArray([de, hasta, hasta, de]))

	func _draw() -> void:
		if encima.size.y > 0:
			_luz(encima, 0.07)
		if _r.size.y > 0:
			_luz(_r, 0.17)
			draw_rect(Rect2(_r.position, Vector2(3, _r.size.y)), ORO)


# Subió o bajó.
class Flecha extends Control:
	var sube := true

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		size_flags_vertical = Control.SIZE_SHRINK_BEGIN

	func _draw() -> void:
		var c := Vector2(size.x / 2, custom_minimum_size.y / 2 + 1)
		var d := -4.5 if sube else 4.5
		draw_colored_polygon(PackedVector2Array([c + Vector2(0, d), c + Vector2(5, -d * 0.8), c + Vector2(-5, -d * 0.8)]), Color("45c98a") if sube else Color("e5533f"))


# Cómo fue cambiando la lealtad: un escalón por cada cosa que la movió, de −5 a 5, con los
# capítulos separados.
class Historia extends Control:
	var valores: Array = []                 # cuánto valía después de cada cosa; el primero, al empezar
	var caps: Array = []                    # en qué capítulo; el primero, null
	var fuente: Font

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func de(base: float, historia: Array) -> void:
		valores = [base]
		caps = [null]
		for h in historia:
			valores.append(valores[-1] + float(h.n))
			caps.append(h.cap)

	func _draw() -> void:
		var tope := float(Game.LEAL_TOPE)
		var a := Rect2(28, 8, size.x - 28 - 14, size.y - 8 - 20)
		var y := func(v: float) -> float: return a.position.y + a.size.y * (1.0 - (v + tope) / (2 * tope))
		for v in [tope, 0.0, -tope]:
			draw_rect(Rect2(a.position.x, roundf(y.call(v)), a.size.x, 1), Color(1, 1, 1, 0.34 if v == 0.0 else 0.13))
			var rot := "0" if v == 0.0 else ("+%d" % int(v) if v > 0 else "−%d" % int(-v))
			draw_string(fuente, Vector2(0, y.call(v) + 4), rot, HORIZONTAL_ALIGNMENT_RIGHT, 20, 11, Color(TENUE, 0.7))
		var paso := a.size.x / valores.size()
		var linea := PackedVector2Array()
		var desde := 0                                        # donde empezó el capítulo
		for i in valores.size():
			var x := a.position.x + paso * i
			var v: float = valores[i]
			if v != 0.0:
				var tono := Color("45c98a") if v > 0 else Color("e5533f")
				draw_rect(Rect2(x, minf(y.call(v), y.call(0.0)), paso, absf(y.call(v) - y.call(0.0))), Color(tono, 0.24))
			linea.append(Vector2(x, y.call(v)))
			linea.append(Vector2(x + paso, y.call(v)))
			if i > 0 and caps[i] != caps[i - 1]:
				draw_rect(Rect2(roundf(x), a.position.y, 1, a.size.y + 6), Color(1, 1, 1, 0.16))
				desde = i
			if caps[i] != null and (i == valores.size() - 1 or caps[i + 1] != caps[i]) and caps[i] != "":
				var n := str(int(Data.chapter("chapter_" + str(caps[i])).number))
				var ancho := paso * (i + 1 - desde)
				draw_string(fuente, Vector2(a.position.x + paso * desde, size.y - 3), ("Cap. " + n) if ancho > 42 else n, HORIZONTAL_ALIGNMENT_CENTER, ancho, 11, Color(TENUE, 0.7))
		draw_polyline(linea, Color(0.02, 0.03, 0.05, 0.6), 4.0, true)
		draw_polyline(linea, Color(1, 1, 1, 0.92), 2.0, true)
		var c := linea[-1]
		draw_colored_polygon(PackedVector2Array([c + Vector2(0, -8), c + Vector2(6.5, 0), c + Vector2(0, 8), c + Vector2(-6.5, 0)]), Color(0.02, 0.03, 0.05, 0.95))
		draw_colored_polygon(PackedVector2Array([c + Vector2(0, -6), c + Vector2(4.5, 0), c + Vector2(0, 6), c + Vector2(-4.5, 0)]), Color.WHITE)
