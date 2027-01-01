shader_type spatial;
render_mode unshaded, cull_disabled;
// El pozo de la bóveda: el fondo en gradas, con los conductos que salen de la baliza, y el blindaje por
// dentro, cerrado de arriba abajo salvo la puerta. Todo sale de la posición: no lleva textura.

#include "comun.gdshaderinc"

uniform bool pared = false;
uniform vec2 hacia_camara = vec2(0.0, 1.0);
uniform float corte = 1000.0;
uniform float paneles = 16.0;
uniform vec2 puerta = vec2(0.0);               // el hueco en la pared, hacia +z: media anchura y altura

varying vec3 v_mundo;
varying vec3 v_n;

float azar(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

// una línea de ese grosor cada 1, con el borde del ancho de un punto de la pantalla
float linea(float x, float grosor) {
	float e = fwidth(x);
	float q = abs(fract(x - 0.5) - 0.5);
	return 1.0 - smoothstep(grosor, grosor + e * 1.5, q);
}

void vertex() {
	v_mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_n = mat3(MODEL_MATRIX) * NORMAL;
}

void fragment() {
	vec2 centro = latido.xy;
	vec2 p = v_mundo.xz - centro;
	float r = length(p);
	float giro = atan(p.x, p.y) / 6.2831853;
	float a = giro * paneles;
	vec3 luz = latir(r);
	vec3 n = normalize(v_n);
	vec3 va = normalize(vec3(centro.x, 2.7, centro.y) - v_mundo);
	float de_frente = max(0.0, abs(dot(n, va)));
	vec3 base;
	float brilla = 0.0;
	if (pared) {
		if (v_mundo.y > 0.05 && dot(p, hacia_camara) > corte) discard;
		if (p.y > 0.0 && abs(p.x) < puerta.x && v_mundo.y < puerta.y) discard;
		// planchas trabadas como ladrillos, biseladas y con cuatro remaches cada una
		float y = (v_mundo.y + 0.2) / 1.52;
		float x = (a + 0.5) * 2.0 + mod(floor(y), 2.0) * 0.5;
		vec2 q = vec2(fract(x), fract(y));
		vec2 al_borde = min(q, 1.0 - q) * vec2(3.14, 1.52);
		float e = max(0.012, fwidth(v_mundo.y));
		float canto = min(al_borde.x, al_borde.y);
		base = vec3(0.17, 0.195, 0.24) * (0.82 + 0.36 * azar(vec2(mod(floor(x), paneles * 2.0), floor(y))));
		float luz_del_canto = al_borde.y < al_borde.x ? (q.y > 0.5 ? 1.6 : 0.6) : 1.15;
		base *= mix(luz_del_canto, 1.0, smoothstep(0.13, 0.13 + e, canto));
		base *= 1.0 - 0.72 * (1.0 - smoothstep(0.035, 0.035 + e, canto));
		float hundida = smoothstep(0.42, 0.42 + e, canto) - smoothstep(0.46, 0.46 + e, canto);
		base *= 1.0 - 0.3 * hundida;
		float remache = length(al_borde - vec2(0.27, 0.27));
		base *= 1.0 + 0.9 * (1.0 - smoothstep(0.05, 0.05 + e, remache)) - 0.45 * (1.0 - smoothstep(0.02, 0.02 + e, abs(remache - 0.08)));
	} else {
		float anillo = r / 1.5;
		float placas = floor(r * 1.4 + 2.0) * 4.0;
		base = vec3(0.13, 0.15, 0.19) * (0.84 + 0.32 * azar(vec2(floor(giro * placas), floor(anillo))));
		base *= 1.0 - 0.55 * max(linea(anillo, 0.03), linea(giro * placas, 0.02));
		// los conductos: salen del pie de la baliza y llegan hasta las cuadernas
		float w = abs(fract(a) - 0.5) * 6.2831853 / paneles * r;
		float e = fwidth(w);
		brilla = 1.0 - smoothstep(0.035, 0.035 + e * 1.5, w);
		base = mix(base, vec3(0.05), (1.0 - smoothstep(0.1, 0.1 + e * 1.5, w)));
		float aro = abs(fract(r / 3.0) - 0.5) * 3.0;
		brilla = max(brilla, (1.0 - smoothstep(0.02, 0.05, aro)) * 0.6);
		if (n.y < 0.5) { base *= 1.5; brilla = 0.0; }            // el canto de cada grada
	}
	vec3 c = base * vec3(0.55, 0.64, 0.85) * (0.5 + 0.4 * abs(n.y)) * noche;
	c += base * luz * (0.35 + 1.7 * de_frente);
	c += vec3(1.0, 0.62, 0.26) * brilla * (length(luz) * 0.85 + 0.1 * noche * min(1.0, latido.w));
	c *= 1.0 - 0.35 * smoothstep(4.0, 7.4, v_mundo.y);
	ALBEDO = a_lineal(c);
}
