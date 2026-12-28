extends Control
# El icono de un arma, para la interfaz: una chapita con su símbolo (ver arma.gd).

const Arma = preload("res://src/ui/arma.gd")

var icono := "":
	set(v):
		icono = v
		visible = v != ""
		queue_redraw()
var color := Color("ece8df"):
	set(v):
		color = v
		queue_redraw()
var fondo := Color(1, 1, 1, 0.1)


func _init(lado: float = 22.0) -> void:
	custom_minimum_size = Vector2(lado, lado)
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false


func _draw() -> void:
	if icono == "":
		return
	var r := minf(size.x, size.y) / 2
	Arma.chapa(self, size / 2, r, fondo)
	Arma.dibujar(self, icono, size / 2, r * 0.7, color)
