shader_type spatial;
render_mode unshaded, cull_disabled;
// El casco por fuera: la pintura ya trae el sol y las sombras (ver tools/tallas/casco.py).
// Hacia abajo, el costado de la nave se pierde en lo negro.

#include "comun.gdshaderinc"

uniform sampler2D papel : filter_linear_mipmap_anisotropic, repeat_disable;
uniform float destello = 0.0;             // la brasa de una grieta, o el resplandor de una soldadura
uniform vec3 brasa = vec3(1.0, 0.62, 0.3);

varying float v_y;

void vertex() {
	v_y = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y;
}

void fragment() {
	vec3 rgb = texture(papel, UV).rgb;
	float calor = smoothstep(0.12, 0.5, rgb.r - rgb.b) * destello;
	rgb = mix(rgb, brasa, calor * 0.6);
	rgb *= 1.0 - smoothstep(-1.0, -3.6, v_y) * 0.94 * step(v_y, -0.9);
	ALBEDO = a_lineal(rgb);
}
