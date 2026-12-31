extends PanelContainer
# El aviso de un logro, mientras se juega: entra por la derecha, arriba de todo, se queda unos
# segundos y se va por donde vino. Lo pone hud.gd (ver avisar_logro), que mientras tanto baja
# el objetivo, y lo acompaña un sonido más largo cuanto más difícil sea (logro1 a logro4).
#
# Se mueve corriéndolo, sin volver a dibujarlo: no recibe toques, y no frena la partida.

signal termino

const ENTRA := 0.42                         # segundos
const SALE := 0.34
const QUEDA := [4.2, 4.6, 5.4, 7.2]         # según la dificultad: que no se vaya antes que su música

var chapa: Control                          # la chapa del logro: es lo último en acomodarse
var _t: Tween


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false


# lejos: cuánto hay que correrlo para que quede fuera de la pantalla.
func mostrar(dificultad: int, lejos: float, quieto: bool) -> void:
	visible = true
	var donde := position
	position = donde + Vector2(0.0 if quieto else lejos, 0.0)
	modulate.a = 0.0
	if chapa != null:
		chapa.pivot_offset = chapa.size / 2.0
		chapa.scale = Vector2.ONE if quieto else Vector2(0.4, 0.4)
	_t = create_tween()
	_t.tween_property(self, "position", donde, ENTRA).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_t.parallel().tween_property(self, "modulate:a", 1.0, ENTRA * 0.5)
	if chapa != null:
		_t.parallel().tween_property(chapa, "scale", Vector2.ONE, 0.5).set_delay(ENTRA * 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_t.tween_interval(QUEDA[clampi(dificultad, 1, 4) - 1])
	_t.tween_property(self, "position", donde + Vector2(0.0 if quieto else lejos, 0.0), SALE).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	_t.parallel().tween_property(self, "modulate:a", 0.0, SALE).set_ease(Tween.EASE_IN)
	await _t.finished
	termino.emit()
