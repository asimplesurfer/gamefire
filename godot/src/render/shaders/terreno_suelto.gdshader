shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_always;
// Una casilla que se suelta y cae: lo mismo que terreno.gdshader, pero se va apagando.

#include "comun.gdshaderinc"

uniform sampler2D papel : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D grietas : filter_linear_mipmap, repeat_disable;
uniform float filas = 1.0;
uniform float grietas_desde = 1.0e6;
uniform float alfa = 1.0;

void vertex() {
	v_niebla = niebla_en((MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz);
	v_penumbra = penumbra_en((MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz);
}

void fragment() {
	vec3 rgb = texture(papel, UV).rgb;
	if (UV.y * filas >= grietas_desde) {
		vec4 g = texture(grietas, UV);
		rgb = mix(rgb, g.rgb, g.a);
	}
	ALBEDO = a_lineal(mix(alumbrar(rgb * COLOR.rgb), niebla_color, v_niebla));
	ALPHA = alfa;
}
