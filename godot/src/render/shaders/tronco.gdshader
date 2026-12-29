shader_type spatial;
render_mode unshaded, cull_back, blend_mix, depth_draw_always;
// El tronco del árbol mientras tapa algo: se aclara solo en esa parte (ver abierto.gdshaderinc).

#include "comun.gdshaderinc"
#include "abierto.gdshaderinc"

uniform sampler2D papel : filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec3 luz = vec3(0.0, 1.0, 0.0);

varying vec3 v_normal;
varying vec3 v_mundo;

void vertex() {
	v_normal = NORMAL;
	v_mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_niebla = niebla_en((MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz);
	v_penumbra = penumbra_en((MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz);
}

void fragment() {
	vec3 n = normalize(v_normal);
	vec3 rgb = texture(papel, UV).rgb * (0.58 + 0.1 * n.y + 0.56 * max(0.0, dot(n, luz)));
	ALBEDO = a_lineal(mix(alumbrar(rgb), niebla_color, v_niebla));
	float a = max(abierto_en(CAMERA_POSITION_WORLD, v_mundo), cerca_en(CAMERA_POSITION_WORLD, v_mundo));
	ALPHA = 1.0 - 0.84 * smoothstep(0.2, 0.7, a);
}
