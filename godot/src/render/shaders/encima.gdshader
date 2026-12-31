shader_type spatial;
render_mode depth_test_disabled, unshaded, cull_disabled, blend_mix, depth_draw_never;
// Como sobre.gdshader, pero sin que nada lo tape: las compuertas que muestra la consola, que
// se ven aunque haya un muro adelante.

#include "comun.gdshaderinc"

uniform sampler2D papel : filter_linear_mipmap, repeat_disable;
uniform float alfa = 1.0;

void vertex() {
	v_niebla = niebla_en((MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz);
}

void fragment() {
	ALBEDO = a_lineal(mix(texture(papel, UV).rgb * COLOR.rgb, niebla_color, v_niebla));
	ALPHA = COLOR.a * alfa;
}
