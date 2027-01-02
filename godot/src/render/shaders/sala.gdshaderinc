// Ver sala.gdshader.
#include "comun.gdshaderinc"

uniform vec3 albedo = vec3(1.0);          // para lo que viene en un .glb, que no trae color por vértice
uniform bool suelto = false;
uniform float prende = 0.0;               // cuánto brilla por sí mismo
uniform float metal = 0.25;
uniform float techo = 1000.0;             // de esta altura para arriba no se dibuja: lo que tapa la sala que se mira
uniform float sirena = 0.0;               // la luz de alarma del turno en que gira
uniform vec4 velo = vec4(0.0);            // cuánto se transparentan: los dos mamparos del medio, y el casco de cada costado
uniform float piso = 0.0;                 // desde qué altura
uniform mat4 cuadro = mat4(1.0);          // del mundo a lo que ve la cámara mientras pasa de una vista a otra (ver sacudida.gd)
uniform mat4 cuadro_velo = mat4(1.0);     // y a la vista con la que se decide qué se transparenta

varying vec3 v_m;                         // en el cuadro: la luz y el corte giran con la cámara
varying vec3 v_n;
varying vec3 v_q;

float azar(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void vertex() {
	vec4 m = MODEL_MATRIX * vec4(VERTEX, 1.0);
	v_m = (cuadro * m).xyz;
	v_q = (cuadro_velo * m).xyz;
	v_n = normalize((cuadro * (MODEL_MATRIX * vec4(NORMAL, 0.0))).xyz);
}

// Cuánto se transparenta este punto: lo que tapa la sala que se mira.
float velado() {
	if (suelto || v_q.y < piso + 0.03 || v_q.y > piso + 7.0) {      // solo los de ese piso
		return 0.0;
	}
	if (v_q.x > 6.97 && v_q.x < 8.03) return velo.x;
	if (v_q.x > 14.97 && v_q.x < 16.03) return velo.y;
	if (v_q.x < 0.03) return velo.z;
	if (v_q.x > 22.97) return velo.w;
	return 0.0;
}

// El color de la chapa; en linea, si es una junta o una tira de luz.
vec3 chapa(vec2 uv, vec2 uv2, vec4 col, vec3 ojo_m, out float linea) {
	linea = 0.0;
	vec3 rgb = suelto ? albedo : col.rgb;
	float clase = suelto ? (prende > 0.5 ? 0.0 : 0.5) : col.a;
	float brillo = metal;
	if (clase > 0.75) {
		vec2 f = fract(uv);
		vec2 d = min(f, 1.0 - f);
		float borde = min(d.x, d.y);
		float px = max(fwidth(uv.x), fwidth(uv.y));
		float junta = 1.0 - smoothstep(0.018, 0.018 + px * 1.4 + 0.012, borde);
		float canto = smoothstep(0.03, 0.045, borde) * (1.0 - smoothstep(0.05, 0.075 + px, borde));
		float bulon = 1.0 - smoothstep(0.026, 0.026 + px * 1.3, length(d - vec2(0.115)));
		float tono = azar(floor(uv) + floor(uv / 7.0) * 3.0);
		rgb *= 0.95 + 0.1 * tono;
		rgb *= 1.0 + canto * 0.14 - bulon * 0.3;
		rgb *= 1.0 - junta * 0.52;
		brillo *= 1.0 - junta;
		linea = junta;
	}
	if (clase > 0.25) {
		vec3 n = normalize(v_n);
		vec3 sol = normalize(vec3(-0.36, 0.84, 0.5));
		vec3 ojo = normalize(ojo_m - v_m);
		float k = 0.5 + 0.13 * n.y + 0.55 * max(dot(n, sol), 0.0);
		float e = pow(max(dot(n, normalize(sol + ojo)), 0.0), 26.0) * brillo;
		if (clase > 0.75) {
			k *= mix(0.66, 1.0, smoothstep(0.0, 1.5, uv2.x));      // el rincón
		}
		rgb = rgb * k + vec3(0.9, 0.95, 1.0) * e * 0.5;
		float l = dot(rgb, vec3(0.3, 0.59, 0.11));
		float late = 0.55 + 0.45 * sin(TIME * 4.2);
		rgb = mix(rgb, vec3(l * 1.5 + 0.03, l * 0.45, l * 0.42), sirena * (0.05 + 0.2 * late));
	}
	if (clase < 0.25) linea = 1.6;
	return rgb;
}
