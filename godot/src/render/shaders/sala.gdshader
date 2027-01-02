shader_type spatial;
render_mode unshaded, cull_back;
// Las salas de «La sacudida» (ver sacudida.gd): chapa, mamparos y todo lo atornillado. La luz viene de
// arriba y de adelante, y no gira con la nave: por eso se ve qué cara es ahora el piso.
//
//   COLOR.a   1 chapa por casillas (UV en casillas, con sus juntas y bulones), 0.5 lisa, 0 encendida
//   UV2       a cuánto queda del borde más cercano de su cara, en casillas (para la sombra del rincón)

#include "sala.gdshaderinc"

void fragment() {
	if (v_m.y > techo || velado() > 0.001) {
		discard;
	}
	float linea;
	ALBEDO = a_lineal(chapa(UV, UV2, COLOR, (cuadro * (INV_VIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0))).xyz, linea));
}
