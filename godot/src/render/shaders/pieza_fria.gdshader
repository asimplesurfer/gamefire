shader_type spatial;
render_mode unshaded, cull_disabled;
// Una pieza tomada por la escarcha: la misma pintura, más fría, y una capa que se junta en lo que
// mira para arriba y se corta a manchas en los costados. La llevan los bichos congelados, la
// carga y las cunas de la cubierta helada. La luz llega en el espacio del mundo, porque la misma
// malla se repite girada (MultiMesh).

#include "comun.gdshaderinc"

uniform sampler2D papel : filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec3 luz = vec3(0.0, 1.0, 0.0);
uniform float escarcha = 1.0;       // cuánta: 0, ninguna; 1, congelado del todo
uniform float destello = 0.0;
uniform float grano = 9.0;          // qué tan chicas son las manchas
uniform float alfa = 1.0;           // menos de 1: se deshace en puntos, sin pasar a los traslúcidos
uniform vec3 tibio = vec3(1.0e6, 0.0, 0.0);      // hasta dónde llegó el calor (ver tibieza): ahí no queda escarcha

varying vec3 v_normal;
varying vec3 v_en;
varying float v_frio;

float azar3(vec3 p) {
	p = fract(p * vec3(0.1031, 0.1030, 0.0973));
	p += dot(p, p.yxz + 33.33);
	return fract((p.x + p.y) * p.z);
}

float ruido3(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(azar3(i), azar3(i + vec3(1, 0, 0)), f.x), mix(azar3(i + vec3(0, 1, 0)), azar3(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(azar3(i + vec3(0, 0, 1)), azar3(i + vec3(1, 0, 1)), f.x), mix(azar3(i + vec3(0, 1, 1)), azar3(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}

void vertex() {
	v_normal = normalize(mat3(MODEL_MATRIX) * NORMAL);
	v_en = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_niebla = niebla_en((MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz);
	v_penumbra = penumbra_en((MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz);
	v_frio = escarcha * (1.0 - tibieza(MODEL_MATRIX[3].xz, tibio));
}

void fragment() {
	if (alfa < 1.0 && fract(52.9829189 * fract(dot(floor(FRAGCOORD.xy), vec2(0.06711056, 0.00583715)))) >= alfa) discard;
	vec3 n = normalize(v_normal);
	float l = 0.58 + 0.1 * n.y + 0.56 * max(0.0, dot(n, luz));
	vec3 rgb = texture(papel, UV).rgb;
	float gris = dot(rgb, vec3(0.3, 0.59, 0.11));
	rgb = mix(rgb, vec3(gris) * vec3(0.78, 0.96, 1.14) + vec3(0.03, 0.06, 0.09), 0.62 * v_frio);
	float manchas = 0.65 * ruido3(v_en * grano) + 0.35 * ruido3(v_en * grano * 2.7);
	float k = smoothstep(0.46, 0.74, manchas * 0.72 + 0.5 * max(0.0, n.y) + 0.34 * (v_frio - 0.62)) * min(1.0, v_frio * 1.5);
	rgb = mix(rgb, vec3(0.8, 0.9, 0.96), k * 0.86) * l;
	rgb = mix(alumbrar(rgb), vec3(1.0), destello);
	ALBEDO = a_lineal(mix(rgb, niebla_color, v_niebla));
}
