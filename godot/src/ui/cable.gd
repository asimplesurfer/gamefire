extends Control
# El cable que une a los dos de una pareja, en la pantalla donde se eligen: un tramo flojo con
# un mosquetón en cada punta. fijo: la pareja que no se puede cambiar. parado: va de arriba
# abajo, para quien se suma como tercero al cable del renglón de arriba.

var fijo := false
var parado := false


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var c := Color("8d97ab") if fijo else Color("e7b84f")
	var ancho := size.y if parado else size.x
	var y := (size.x if parado else size.y) * 0.5
	var pts := PackedVector2Array()
	for i in 13:
		var k := i / 12.0
		var p := Vector2(3.0 + (ancho - 6.0) * k, y - 3.0 + sin(k * PI) * 7.0)
		pts.append(Vector2(p.y, p.x) if parado else p)
	draw_polyline(pts, Color(0, 0, 0, 0.5), 5.0, true)
	draw_polyline(pts, c, 2.4, true)
	for p in [pts[0], pts[-1]]:
		draw_circle(p, 4.2, Color(0, 0, 0, 0.55))
		draw_arc(p, 3.2, 0, TAU, 16, c, 1.8, true)
