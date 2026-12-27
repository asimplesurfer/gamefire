shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;
// Lo que va apoyado sobre las casillas: agua, resaltados, fichas y anillos. Papel en
// blanco teñido por el color del vértice, que trae también la transparencia.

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
