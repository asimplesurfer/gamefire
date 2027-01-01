extends RefCounted
# Los símbolos de las armas. Las piezas no llevan el arma tallada: lo que tiene cada unidad
# lo dice un icono, al lado de su vida (en la barra del tablero, en la mini ficha y en el
# pronóstico). Cada arma nombra el suyo en su campo icon (ver src/data/classes.js). Para
# ponerlo en la interfaz está icono_arma.gd.
#
# Se dibujan con trazos, en un cuadro de -1 a 1, así salen nítidos a cualquier tamaño.

const DIAG := 0.70710678


# El icono de un arma (lo que devuelve Game.weapon_of), o "" si no tiene.
static func de(w) -> String:
	if w == null:
		return ""
	return str(w.get("icon", w.get("type", "")))


# La chapita redonda sobre la que va el icono.
static func chapa(ci: CanvasItem, c: Vector2, r: float, color: Color) -> void:
	var pts := PackedVector2Array()
	var q := r * 0.34                                   # el chaflán de las esquinas
	for e in [[-1, -1], [1, -1], [1, 1], [-1, 1]]:
		var sx: float = e[0]
		var sy: float = e[1]
		if sx * sy > 0:
			pts.append(c + Vector2(sx * r, sy * (r - q)))
			pts.append(c + Vector2(sx * (r - q), sy * r))
		else:
			pts.append(c + Vector2(sx * (r - q), sy * r))
			pts.append(c + Vector2(sx * r, sy * (r - q)))
	ci.draw_colored_polygon(pts, color)


static func _linea(ci: CanvasItem, c: Vector2, r: float, pts: Array, color: Color, w: float) -> void:
	var p := PackedVector2Array()
	for q in pts:
		p.append(c + Vector2(q[0], q[1]) * r)
	ci.draw_polyline(p, color, w, true)
	var m := w * 0.5                                    # puntas redondas
	ci.draw_circle(p[0], m, color)
	ci.draw_circle(p[p.size() - 1], m, color)


static func _forma(ci: CanvasItem, c: Vector2, r: float, pts: Array, color: Color) -> void:
	var p := PackedVector2Array()
	for q in pts:
		p.append(c + Vector2(q[0], q[1]) * r)
	ci.draw_colored_polygon(p, color)


static func _arco(desde: float, hasta: float, cx: float, cy: float, rx: float, ry: float, n: int = 9) -> Array:
	var out := []
	for i in n + 1:
		var a := deg_to_rad(lerpf(desde, hasta, float(i) / n))
		out.append([cx + cos(a) * rx, cy + sin(a) * ry])
	return out


# Un punto sobre la diagonal que va de abajo a la izquierda a arriba a la derecha: t a lo
# largo (0 en el centro), k a los costados.
static func _eje(t: float, k: float) -> Array:
	return [DIAG * (t + k), DIAG * (k - t)]


# Dibuja el icono en ci, centrado en c, dentro de un cuadro de lado 2r.
static func dibujar(ci: CanvasItem, icono: String, c: Vector2, r: float, color: Color) -> void:
	var w := maxf(1.4, r * 0.24)
	var fino := maxf(1.0, w * 0.6)
	match icono:
		"espada":
			_linea(ci, c, r, [[-0.3, 0.3], [0.85, -0.85]], color, w * 1.15)
			_linea(ci, c, r, [[-0.62, 0.02], [-0.02, 0.62]], color, w)
			_linea(ci, c, r, [[-0.4, 0.4], [-0.85, 0.85]], color, w)
		"sable":
			_linea(ci, c, r, [[-0.3, 0.38], [0.12, 0.14], [0.52, -0.24], [0.78, -0.62], [0.86, -0.9]], color, w * 1.1)
			_linea(ci, c, r, [[-0.6, 0.1], [-0.05, 0.62]], color, w)
			_linea(ci, c, r, [[-0.38, 0.42], [-0.82, 0.86]], color, w)
		"daga":
			_linea(ci, c, r, [[-0.12, 0.12], [0.6, -0.6]], color, w * 1.15)
			_linea(ci, c, r, [[-0.42, -0.12], [0.12, 0.42]], color, w)
			_linea(ci, c, r, [[-0.2, 0.2], [-0.7, 0.7]], color, w)
		"lanza", "lanzaLaser", "lanzaDoble":
			# Un asta larga y, en la punta, una hoja angosta: lo que la distingue de un hacha.
			# La de luz lleva el emisor (un nudo redondo) y la hoja suelta; la que atraviesa,
			# dos hojas en fila.
			var asta := 0.5 if icono != "lanzaLaser" else 0.2
			_linea(ci, c, r, [_eje(-1.22, 0), _eje(asta, 0)], color, w * 0.85)
			if icono == "lanzaLaser":
				var nudo: Array = _eje(0.3, 0)
				ci.draw_circle(c + Vector2(nudo[0], nudo[1]) * r, maxf(w * 0.85, r * 0.19), color)
				_forma(ci, c, r, [_eje(1.36, 0), _eje(0.9, 0.18), _eje(0.56, 0), _eje(0.9, -0.18)], color)
			elif icono == "lanzaDoble":
				_forma(ci, c, r, [_eje(1.34, 0), _eje(0.86, 0.19), _eje(0.52, 0), _eje(0.86, -0.19)], color)
				_forma(ci, c, r, [_eje(0.5, 0), _eje(0.06, 0.19), _eje(-0.28, 0), _eje(0.06, -0.19)], color)
			else:
				_forma(ci, c, r, [_eje(1.34, 0), _eje(0.8, 0.2), _eje(0.4, 0), _eje(0.8, -0.2)], color)
		"hacha":
			_linea(ci, c, r, [[-0.62, 0.88], [0.3, -0.78]], color, w)
			_forma(ci, c, r, [[0.14, -0.84], [0.74, -0.74], [0.94, -0.16], [0.62, 0.2], [0.34, -0.14], [-0.06, -0.36]], color)
		"llave":
			_linea(ci, c, r, [[-0.8, 0.8], [0.18, -0.18]], color, w * 1.1)
			_linea(ci, c, r, _arco(-15, 245, 0.42, -0.42, 0.42, 0.42), color, w)
		"arco", "arcoLargo":
			_linea(ci, c, r, _arco(108, 252, 0.1, 0.0, 0.86, 0.94), color, w)
			_linea(ci, c, r, [[-0.17, -0.9], [-0.17, 0.9]], color, fino)
			_linea(ci, c, r, [[-0.6, 0.0], [0.7, 0.0]], color, fino * 1.2)
			_forma(ci, c, r, [[0.98, 0.0], [0.56, -0.25], [0.56, 0.25]], color)
			if icono == "arcoLargo":                        # llega lejos: dos trazos de vuelo
				_linea(ci, c, r, [[0.3, -0.52], [0.84, -0.52]], color, fino)
				_linea(ci, c, r, [[0.3, 0.52], [0.84, 0.52]], color, fino)
		"tiro", "pistola":
			_forma(ci, c, r, [[-0.82, -0.56], [0.62, -0.56], [0.62, -0.14], [-0.82, -0.14]], color)
			_forma(ci, c, r, [[-0.8, -0.2], [-0.24, -0.2], [-0.38, 0.8], [-0.86, 0.8]], color)
			_linea(ci, c, r, [[-0.2, -0.1], [-0.04, 0.2], [-0.3, 0.24]], color, fino)
			_linea(ci, c, r, [[0.76, -0.35], [0.98, -0.35]], color, fino * 1.2)
		"soplete":
			_linea(ci, c, r, [[-0.84, 0.7], [-0.2, 0.06]], color, w * 1.3)
			_linea(ci, c, r, [[-0.2, 0.06], [0.1, -0.24]], color, w * 0.8)
			_forma(ci, c, r, [[0.08, -0.26], [0.56, -0.24], [0.96, -0.96], [0.24, -0.56]], color)
		"garras":
			for i in 3:
				var o := (i - 1) * 0.5
				_linea(ci, c, r, [[-0.5 + o, -0.84], [-0.16 + o, -0.3], [0.0 + o, 0.26], [-0.06 + o, 0.84]], color, w * (1.0 if i == 1 else 0.85))
		"mandibula":
			_linea(ci, c, r, [[-0.14, 0.86], [-0.7, 0.42], [-0.84, -0.2], [-0.5, -0.74], [-0.12, -0.5]], color, w)
			_linea(ci, c, r, [[0.14, 0.86], [0.7, 0.42], [0.84, -0.2], [0.5, -0.74], [0.12, -0.5]], color, w)
			_linea(ci, c, r, [[-0.3, 0.16], [0.0, 0.34], [0.3, 0.16]], color, fino)
		"dientes":                                          # una boca redonda, con los dientes hacia adentro
			ci.draw_arc(c, r * 0.82, 0, TAU, 32, color, fino * 1.15, true)
			for i in 6:
				var a := TAU * i / 6.0 + 0.26
				var d := Vector2(cos(a), sin(a))
				var n := Vector2(-d.y, d.x)
				ci.draw_colored_polygon(PackedVector2Array([c + (d * 0.82 + n * 0.25) * r, c + (d * 0.82 - n * 0.25) * r, c + d * 0.2 * r]), color)
		"fusil":                                            # largo: caño, caja, culata y cargador
			_forma(ci, c, r, [[-0.4, -0.36], [1.0, -0.36], [1.0, -0.14], [-0.4, -0.14]], color)
			_forma(ci, c, r, [[-0.96, -0.44], [0.22, -0.44], [0.22, 0.06], [-0.96, 0.06]], color)
			_forma(ci, c, r, [[-1.0, 0.0], [-0.62, 0.0], [-0.76, 0.62], [-1.0, 0.62]], color)
			_forma(ci, c, r, [[-0.3, 0.02], [0.04, 0.02], [-0.04, 0.72], [-0.36, 0.72]], color)
			_linea(ci, c, r, [[0.62, -0.62], [0.62, -0.4]], color, fino)
		"maza":                                             # un mango corto y una cabeza maciza
			_linea(ci, c, r, [_eje(-1.2, 0), _eje(0.1, 0)], color, w)
			_forma(ci, c, r, [_eje(0.02, -0.46), _eje(0.02, 0.46), _eje(0.9, 0.46), _eje(0.9, -0.46)], color)
		"gancho":                                           # un gancho de carga, colgado de su argolla
			ci.draw_arc(c + Vector2(0.12, -0.7) * r, r * 0.22, 0, TAU, 20, color, fino * 1.2, true)
			var curva := [[0.12, -0.46], [0.12, -0.12], [0.3, 0.06]]
			curva.append_array(_arco(-35, 178, 0.0, 0.36, 0.48, 0.48))
			_linea(ci, c, r, curva, color, w * 1.1)
			_forma(ci, c, r, [[-0.72, 0.42], [-0.24, 0.42], [-0.5, -0.1]], color)
		"remachadora":                                      # corta y panzona, con el remache saliendo
			_forma(ci, c, r, [[-0.9, -0.66], [0.3, -0.66], [0.3, 0.0], [-0.9, 0.0]], color)
			_forma(ci, c, r, [[0.3, -0.48], [0.58, -0.48], [0.58, -0.18], [0.3, -0.18]], color)
			_forma(ci, c, r, [[-0.62, -0.02], [-0.16, -0.02], [-0.3, 0.86], [-0.78, 0.86]], color)
			_linea(ci, c, r, [[-0.14, 0.02], [0.06, 0.28], [-0.2, 0.38]], color, fino)
			_linea(ci, c, r, [[0.74, -0.33], [0.94, -0.33]], color, fino)
			_linea(ci, c, r, [[0.98, -0.56], [0.98, -0.1]], color, fino * 1.2)
		"escudo":                                           # alto, de cantos rectos, con su mirilla
			_linea(ci, c, r, [[0.0, -0.94], [-0.56, -0.8], [-0.68, -0.6], [-0.68, 0.56], [-0.48, 0.82], [0.0, 0.94], [0.48, 0.82], [0.68, 0.56], [0.68, -0.6], [0.56, -0.8], [0.0, -0.94]], color, fino * 1.3)
			_forma(ci, c, r, [[-0.4, -0.5], [0.4, -0.5], [0.4, -0.24], [-0.4, -0.24]], color)
			_linea(ci, c, r, [[-0.34, 0.16], [0.0, 0.4], [0.34, 0.16]], color, fino * 1.2)
		"cruz":                                             # el botiquín (para los logros)
			_linea(ci, c, r, [[0, -0.72], [0, 0.72]], color, w * 1.5)
			_linea(ci, c, r, [[-0.72, 0], [0.72, 0]], color, w * 1.5)
		"copo":                                             # un cristal de hielo (para los logros)
			for k in 6:
				var a := deg_to_rad(30.0 + 60.0 * k)
				var en := func(largo: float, gira: float) -> Array: return [cos(a + gira) * largo, sin(a + gira) * largo]
				_linea(ci, c, r, [[0.0, 0.0], en.call(0.96, 0.0)], color, fino * 1.25)
				_linea(ci, c, r, [en.call(0.84, 0.36), en.call(0.52, 0.0), en.call(0.84, -0.36)], color, fino)
		"choque":                                           # una columna partida al medio, y el golpe
			_forma(ci, c, r, [[-0.36, -0.94], [0.36, -0.94], [0.36, -0.3], [0.1, -0.12], [-0.08, -0.34], [-0.36, -0.16]], color)
			_forma(ci, c, r, [[-0.36, 0.94], [0.36, 0.94], [0.36, 0.14], [0.1, 0.3], [-0.08, 0.1], [-0.36, 0.28]], color)
			for t in [[[-0.98, 0.04], [-0.58, 0.04]], [[-0.86, -0.42], [-0.56, -0.22]], [[-0.86, 0.5], [-0.56, 0.32]], [[0.58, 0.0], [0.98, 0.0]], [[0.56, -0.24], [0.86, -0.44]], [[0.56, 0.3], [0.86, 0.48]]]:
				_linea(ci, c, r, t, color, fino)
		"nemesis":                                          # dos piezas frente a frente, una llena y la otra vacía (para los logros)
			var pieza := func(x: float) -> Array: return [[x - 0.34, 0.84], [x - 0.34, 0.6], [x - 0.13, 0.42], [x - 0.13, -0.06], [x - 0.3, -0.12], [x - 0.3, -0.62], [x - 0.15, -0.82], [x + 0.15, -0.82], [x + 0.3, -0.62], [x + 0.3, -0.12], [x + 0.13, -0.06], [x + 0.13, 0.42], [x + 0.34, 0.6], [x + 0.34, 0.84]]
			_forma(ci, c, r, pieza.call(-0.52), color)
			var otra: Array = pieza.call(0.52)
			otra.append(otra[0])
			_linea(ci, c, r, otra, color, fino)
		"caja":                                             # una caja de comida, con su brote (para los logros)
			_linea(ci, c, r, [[-0.78, -0.12], [-0.78, 0.84], [0.78, 0.84], [0.78, -0.12]], color, w)
			_linea(ci, c, r, [[-0.96, -0.12], [0.96, -0.12]], color, w)
			_linea(ci, c, r, [[-0.3, 0.3], [0.3, 0.3]], color, fino)
			_linea(ci, c, r, [[0.0, -0.16], [0.0, -0.56]], color, fino)
			_forma(ci, c, r, [[0.0, -0.46], [-0.18, -0.86], [-0.62, -0.96], [-0.44, -0.56]], color)
			_forma(ci, c, r, [[0.0, -0.46], [0.18, -0.86], [0.62, -0.96], [0.44, -0.56]], color)
		_:
			ci.draw_circle(c, r * 0.3, color)
