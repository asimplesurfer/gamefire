shader_type spatial;
render_mode unshaded, cull_back, blend_mix, depth_draw_never;
// Los mamparos que taparían lo que se mira: quedan en su trama, para saber que la pared está ahí y quién
// se sostiene de ella (ver sala.gdshader).

#include "sala.gdshaderinc"

void fragment() {
	float k = velado();
	if (v_m.y > techo || k <= 0.001 || COLOR.a < 0.25) {      // ni las tiras de luz del marco, que cruzarían la vista
		discard;
	}
	float linea;
	ALBEDO = a_lineal(chapa(UV, UV2, COLOR, (cuadro * (INV_VIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0))).xyz, linea) * mix(1.0, 1.25, k));
	ALPHA = mix(1.0, 0.1 + 0.24 * linea, k);
}
