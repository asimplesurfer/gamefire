extends Control
# El cable que une a los dos de una pareja, en la pantalla donde se eligen: un tramo flojo con
# un mosquetón en cada punta. fijo: la pareja que no se puede cambiar.

var fijo := false


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var c := Color("8d97ab") if fijo else Color("e7b84f")
	var y := size.y * 0.5
	var pts := PackedVector2Array()
	for i in 13:
		var k := i / 12.0
		pts.append(Vector2(3.0 + (size.x - 6.0) * k, y - 3.0 + sin(k * PI) * 7.0))
	draw_polyline(pts, Color(0, 0, 0, 0.5), 5.0, true)
	draw_polyline(pts, c, 2.4, true)
	for p in [pts[0], pts[-1]]:
		draw_circle(p, 4.2, Color(0, 0, 0, 0.55))
		draw_arc(p, 3.2, 0, TAU, 16, c, 1.8, true)
