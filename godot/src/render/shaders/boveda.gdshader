shader_type spatial;
render_mode unshaded, cull_disabled;
// Lo que hay adentro de la bóveda y no es piso: la baliza, lo que la sostiene, las cuadernas y el
// enjambre. Lo único que alumbra es la baliza (latir, en comun.gdshaderinc), y cada punto la recibe
// según de qué lado la mire; lo demás es un resto de luz fría que cae desde arriba.

#include "comun.gdshaderinc"

uniform sampler2D papel : filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec2 hacia_camara = vec2(0.0, 1.0);   // de qué lado está la cámara, en el piso
uniform float corte = 1000.0;                  // lo que queda de ese lado, más allá de esto, no se dibuja: taparía lo demás
uniform float corte_alto = 0.0;                // salvo lo que esté por debajo de esta altura
uniform float entero = 0.0;                    // 1: se corta la pieza entera, por dónde está parada
uniform float enciende = 1.0;                  // cuánto brillan las partes pintadas de ámbar
uniform float tenue = 0.0;                     // para ver qué hay detrás
uniform float foco = 2.7;                      // a qué altura está la luz
uniform float vivo = 0.0;                      // respira (el enjambre)
uniform float claro = 1.0;                     // cuánto devuelve de la luz: las piezas oscuras, más
uniform float llegan = 1000.0;                 // el enjambre que entra: segundos desde que pasó el primero por la puerta
uniform float vuela = 0.0;                     // 1: no va por el piso
uniform float muro = 16.0;                     // a cuánto del centro está la pared, y en ella la puerta (hacia +z)

varying vec3 v_mundo;
varying vec3 v_n;
varying vec3 v_pie;

// A qué altura está el fondo del pozo (las gradas de boveda.gd, con el canto suavizado).
float grada(float r) {
	return -1.4 + 0.35 * smoothstep(9.2, 9.9, r) + 0.45 * smoothstep(11.4, 12.1, r) + 0.5 * smoothstep(13.3, 14.1, r) + 0.1 * smoothstep(14.4, 15.4, r);
}

// Por dónde va quien entra, de la puerta (k = 0) a su lugar (k = 1): en ronda, pegado al muro al principio,
// y por los costados de la plataforma donde está la tripulación y de la pasarela.
vec3 camino(float k, float g, float r, float alto, float f) {
	float de_lado = (g < 0.0 ? -1.0 : 1.0) * (0.008 + 0.05 * f);
	float giro = mix(de_lado, g, smoothstep(0.24, 1.0, k));
	float q = mix(muro + 5.0, r, smoothstep(0.0, 0.66, k));
	float x = sin(giro) * q;
	float z = cos(giro) * q;
	float ancho = z > 0.0 ? mix(2.2, 3.4, smoothstep(7.6, 8.6, z)) * smoothstep(14.2, 12.4, z) : 0.0;
	x = (g < 0.0 ? -1.0 : 1.0) * max(abs(x), ancho);
	float y = max(grada(q), mix(-10.0, 0.5 + 0.7 * f, vuela * smoothstep(0.24, 0.42, k)));
	return vec3(latido.x + x, mix(y, alto, smoothstep(0.72, 1.0, k)), latido.y + z);
}

void vertex() {
	vec3 v = VERTEX;
	if (vivo > 0.0) {
		float f = fract(sin(dot(MODEL_MATRIX[3].xz, vec2(12.9898, 78.233))) * 43758.5453) * 6.2832;
		v.y *= 1.0 + 0.012 * vivo * sin(TIME * 1.1 + f);
		v.xz *= 1.0 + 0.01 * vivo * sin(TIME * 1.1 + f + 1.4);
	}
	v_mundo = (MODEL_MATRIX * vec4(v, 1.0)).xyz;
	v_pie = MODEL_MATRIX[3].xyz;
	v_n = mat3(MODEL_MATRIX) * NORMAL;
	if (llegan < 100.0) {                      // viene de camino: los que van más lejos pasan primero
		vec3 fin = v_pie;
		vec2 p = fin.xz - latido.xy;
		float f = fract(sin(dot(fin.xz, vec2(39.346, 11.135))) * 24634.6345);
		float f2 = fract(f * 57.31);
		float g = atan(p.x, p.y);
		float lejos = abs(g) / 3.14159265;
		float k = (llegan - (1.0 - lejos) * 2.4 - f * 1.9) / ((3.4 + 3.4 * lejos) * (0.9 + 0.25 * f2));
		if (k < 1.0) {
			float r = length(p);
			float anda = clamp(k, 0.0, 1.0);
			vec3 aqui = camino(anda, g, r, fin.y, f2);
			vec3 d = camino(min(1.0, anda + 0.02), g, r, fin.y, f2) - camino(max(0.0, anda - 0.02), g, r, fin.y, f2);
			vec2 va = normalize(d.xz + vec2(0.0001, 0.0));
			float talla = length(MODEL_MATRIX[1].xyz) * mix(0.84, 1.0, smoothstep(0.2, 0.4, k));      // agachados, en la puerta
			float salto = 0.1 * abs(sin(llegan * (9.0 + 3.0 * f) + f2 * 6.28)) * smoothstep(1.0, 0.9, k);
			vec3 w = v * talla;
			vec3 de_pie = aqui + vec3(w.x * va.y + w.z * va.x, w.y + salto, -w.x * va.x + w.z * va.y);
			vec3 n = vec3(NORMAL.x * va.y + NORMAL.z * va.x, NORMAL.y, -NORMAL.x * va.x + NORMAL.z * va.y);
			float quieto = smoothstep(0.86, 1.0, k);        // se acomoda, de cara a la luz
			v_mundo = mix(de_pie, v_mundo, quieto);
			v_pie = mix(aqui, fin, quieto);
			v_n = mix(n, v_n, quieto);
			v = (inverse(MODEL_MATRIX) * vec4(v_mundo, 1.0)).xyz;
		}
	}
	VERTEX = v;
}

void fragment() {
	vec2 centro = latido.xy;
	vec3 de = entero > 0.5 ? v_pie : v_mundo;
	float cerca = dot(de.xz - centro, hacia_camara) - corte;
	float queda = 1.0 - tenue;
	if (cerca > -1.5 && (entero > 0.5 || v_mundo.y > corte_alto)) {
		queda = min(queda, smoothstep(0.0, -1.5, cerca));
	}
	if (queda < 0.999) {                       // se deshace en puntos, sin mezclar colores: no hay que ordenar nada
		ivec2 q = ivec2(FRAGCOORD.xy) % 4;
		float u = (float((q.x * 7 + q.y * 5 + q.x * q.y * 3) % 16) + 0.5) / 16.0;
		if (queda < u) discard;
	}
	vec3 rgb = texture(papel, UV).rgb;
	vec3 visto = rgb * claro;
	vec3 n = normalize(v_n);
	vec3 va = vec3(centro.x, foco, centro.y) - v_mundo;
	float d = length(va.xz);
	vec3 dl = normalize(va);
	vec3 dv = normalize(CAMERA_POSITION_WORLD - v_mundo);
	float de_frente = dot(n, dl);
	vec3 luz = latir(d);
	float contra = pow(1.0 - max(0.0, dot(n, dv)), 3.0);
	vec3 c = visto * vec3(0.17, 0.2, 0.28) * (0.75 + 0.45 * n.y) * noche;
	c += vec3(0.05, 0.075, 0.12) * contra * noche;
	c += visto * luz * (0.16 + 1.25 * max(0.0, de_frente * 0.85 + 0.15));
	c += luz * 0.5 * pow(max(0.0, dot(n, normalize(dl + dv))), 26.0);      // el brillo en los ojos y en los filos
	float ambar = smoothstep(0.28, 0.5, rgb.r - rgb.b) * smoothstep(0.55, 0.8, rgb.r) * enciende;
	c = mix(c, rgb * vec3(1.25, 1.02, 0.8) * (0.35 * noche + length(luz) * 1.1 + 0.25 * min(1.0, latido.w)), ambar);
	ALBEDO = a_lineal(c);
}
