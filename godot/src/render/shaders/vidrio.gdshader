shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
// El vidrio de una cápsula o de una cuna: casi no se ve de frente, así que manda lo que hay
// adentro. Lo delatan los cantos, un reflejo en diagonal que se corre al girar la cámara y, si
// está fría, la escarcha que entra desde el marco. Frente a la cara se empaña y se aclara, despacio:
// quien duerme respira. UV va de lado a lado (x) y de los pies a la cabeza (y).

#include "comun.gdshaderinc"

uniform vec2 medida = vec2(0.5, 0.7);     // el tamaño de la hoja, en casillas
uniform float helada = 0.0;               // cuánta escarcha
uniform vec3 tinte = vec3(0.7, 0.88, 0.96);
uniform vec3 luz = vec3(0.0, 1.0, 0.0);
uniform float alfa = 1.0;
uniform float destello = 0.0;
uniform float fase = 0.0;

varying vec3 v_normal;

float azar(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float ruido(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(azar(i), azar(i + vec2(1.0, 0.0)), f.x), mix(azar(i + vec2(0.0, 1.0)), azar(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	v_normal = normalize(mat3(MODEL_MATRIX) * NORMAL);
	v_niebla = niebla_en((MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz);
	v_penumbra = penumbra_en((MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz);
}

void fragment() {
	vec2 q = UV * medida;
	float canto = pow(1.0 - abs(dot(normalize(NORMAL), VIEW)), 2.6);
	vec3 n = normalize(v_normal);
	float brillo = pow(max(0.0, dot(n, normalize(luz + vec3(0.0, 0.35, 0.0)))), 60.0);
	float raya = q.x + q.y * 0.45 + 0.35 * dot(NORMAL, vec3(1.0, 0.0, 0.0)) * 0.25;
	float reflejo = smoothstep(0.30, 0.32, raya) * smoothstep(0.42, 0.40, raya) + 0.6 * smoothstep(0.455, 0.465, raya) * smoothstep(0.495, 0.485, raya);
	float orilla = min(min(UV.x, 1.0 - UV.x) * medida.x, min(UV.y, 1.0 - UV.y) * medida.y);
	float grano = 0.6 * ruido(q * 26.0) + 0.4 * ruido(q * 61.0);
	float escarcha = helada * smoothstep(0.17, 0.0, orilla + (grano - 0.5) * 0.13);
	float vaho = smoothstep(0.17, 0.02, length((UV - vec2(0.5, 0.8)) * medida * vec2(1.0, 1.3))) * (0.5 + 0.5 * sin(TIME * 1.1 + fase)) * (0.7 + 0.3 * grano);
	vec3 rgb = mix(tinte, vec3(1.0), clamp(0.6 * canto + brillo + 0.75 * escarcha + 0.6 * vaho, 0.0, 1.0));
	rgb = max(alumbrar(rgb), rgb * 0.5);
	rgb = mix(rgb, vec3(1.0), destello);
	ALBEDO = a_lineal(mix(rgb, niebla_color, v_niebla));
	ALPHA = clamp(0.05 + 0.5 * canto + 0.13 * reflejo + 0.6 * brillo + 0.72 * escarcha + 0.2 * vaho + 0.5 * destello, 0.0, 0.94) * alfa;
}
