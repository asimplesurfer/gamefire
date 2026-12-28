extends Container
# El riel de un menú: pone sus fichas (ficha_hex.gd) en fila, centradas, y las une con una
# línea que pasa por el medio de los hexágonos. Si no entran a lo ancho (ancho_max), las
# reparte en renglones parejos.

const Tema = preload("res://src/ui/tema.gd")

var ancho_max := 100000.0:
	set(v):
		ancho_max = v
		update_minimum_size()
		queue_sort()
var claro := false:                         # modo claro (ver tema.gd)
	set(v):
		claro = v
		queue_redraw()
var _tramos: Array = []                     # por renglón: [x del primer centro, x del último, y]


func _fichas() -> Array:
	var out := []
	for c in get_children():
		if c is Control and c.visible:
			out.append(c)
	return out


# Cuántas fichas van por renglón.
func por_renglon() -> int:
	var fichas := _fichas()
	if fichas.is_empty():
		return 1
	var paso: float = fichas[0].get_combined_minimum_size().x
	var caben := maxi(1, int(ancho_max / paso))
	var renglones := ceili(float(fichas.size()) / caben)
	return ceili(float(fichas.size()) / renglones)


func _get_minimum_size() -> Vector2:
	var fichas := _fichas()
	if fichas.is_empty():
		return Vector2.ZERO
	var celda: Vector2 = fichas[0].get_combined_minimum_size()
	var por := por_renglon()
	return Vector2(mini(fichas.size(), por) * celda.x, ceili(float(fichas.size()) / por) * celda.y)


func _notification(what: int) -> void:
	if what != NOTIFICATION_SORT_CHILDREN:
		return
	_tramos = []
	var fichas := _fichas()
	if fichas.is_empty():
		queue_redraw()
		return
	var celda: Vector2 = fichas[0].get_combined_minimum_size()
	var por := por_renglon()
	for i in fichas.size():
		var renglon := int(i / por)
		var en_este := mini(por, fichas.size() - renglon * por)
		var x0 := roundf((size.x - en_este * celda.x) / 2)
		var lugar := Rect2(x0 + (i % por) * celda.x, renglon * celda.y, celda.x, celda.y)
		fit_child_in_rect(fichas[i], lugar)
		var y: float = lugar.position.y + fichas[i].centro().y
		if i % por == 0:
			_tramos.append([lugar.get_center().x, lugar.get_center().x, y])
		else:
			_tramos[renglon][1] = lugar.get_center().x
	queue_redraw()


func _draw() -> void:
	for t in _tramos:
		if t[1] > t[0]:
			draw_line(Vector2(t[0], t[2]), Vector2(t[1], t[2]), Tema.riel(), 2.0, true)
