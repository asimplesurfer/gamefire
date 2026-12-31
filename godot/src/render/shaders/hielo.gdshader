shader_type spatial;
render_mode unshaded, blend_mix, cull_back, depth_draw_always, shadows_disabled;
// El hielo que envuelve a un bicho: se ve a través, y brilla en los cantos de cada cara. calor lo
// entibia: es lo que le va a pasar al terminar el turno (0, nada; 1, pierde hielo; 2, despierta).

#include "comun.gdshaderinc"

uniform vec3 luz = vec3(0.0, 1.0, 0.0);
uniform float alfa = 1.0;
uniform float calor = 0.0;
uniform float destello = 0.0;

varying vec3 v_normal;
varying float v_alto;

void vertex() {
	v_normal = normalize(mat3(MODEL_MATRIX) * NORMAL);
	v_alto = VERTEX.y;
	v_niebla = niebla_en((MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz);
	v_penumbra = penumbra_en((MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz);
}

void fragment() {
	vec3 n = normalize(v_normal);
	float borde = pow(1.0 - abs(dot(normalize(NORMAL), VIEW)), 1.8);
	float l = max(0.0, dot(n, luz));
	vec3 rgb = mix(vec3(0.34, 0.6, 0.76), vec3(0.88, 0.97, 1.0), clamp(0.25 + 0.6 * l + 0.5 * borde, 0.0, 1.0));
	rgb = max(alumbrar(rgb), rgb * 0.55);
	float late = calor > 1.5 ? 0.72 + 0.28 * sin(TIME * 6.0) : 0.8;
	vec3 tibio = calor > 1.5 ? vec3(1.0, 0.36, 0.22) : vec3(1.0, 0.68, 0.3);
	float c = min(calor, 1.0) * late;
	rgb = mix(rgb, tibio, c * (0.22 + 0.6 * borde));
	rgb = mix(rgb, vec3(1.0), destello);
	ALBEDO = a_lineal(mix(rgb, niebla_color, v_niebla));
	ALPHA = clamp(0.3 + 0.24 * l + 0.5 * borde + 0.1 * smoothstep(0.35, 0.0, v_alto) + 0.4 * destello, 0.0, 0.92) * alfa;
}
