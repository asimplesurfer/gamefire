shader_type spatial;
render_mode unshaded, cull_back;
// El planeta: mares, tierra y nubes, con el borde de su aire y la mitad en sombra.

uniform vec3 sol = vec3(-0.66, 0.6, 0.42);
uniform float hora = 0.0;

varying vec3 v_n;
varying vec3 v_m;

float azar(vec3 p) {
	p = fract(p * 0.3183099 + 0.1);
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

float ruido(vec3 x) {
	vec3 i = floor(x);
	vec3 f = fract(x);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(azar(i), azar(i + vec3(1, 0, 0)), f.x), mix(azar(i + vec3(0, 1, 0)), azar(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(azar(i + vec3(0, 0, 1)), azar(i + vec3(1, 0, 1)), f.x), mix(azar(i + vec3(0, 1, 1)), azar(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}

float capas(vec3 p) {
	float s = 0.0;
	float a = 0.5;
	for (int i = 0; i < 5; i++) {
		s += a * ruido(p);
		p = p * 2.03 + 7.1;
		a *= 0.5;
	}
	return s;
}

void vertex() {
	v_n = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	v_m = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 n = normalize(v_n);
	vec3 ve = normalize(CAMERA_POSITION_WORLD - v_m);
	float luz = dot(n, normalize(sol));
	float dia = smoothstep(-0.12, 0.35, luz);
	float tierra = capas(n * 2.6 + 3.0);
	vec3 rgb = mix(vec3(0.05, 0.13, 0.21), vec3(0.10, 0.22, 0.30), smoothstep(0.3, 0.5, tierra));
	rgb = mix(rgb, vec3(0.34, 0.31, 0.24), smoothstep(0.5, 0.56, tierra));
	rgb = mix(rgb, vec3(0.46, 0.43, 0.37), smoothstep(0.58, 0.72, tierra));
	float nubes = smoothstep(0.48, 0.74, capas(n * vec3(3.2, 6.5, 3.2) + vec3(hora * 0.006, 0.0, capas(n * 5.0) * 1.4)));
	rgb = mix(rgb, vec3(0.86, 0.89, 0.92), nubes * 0.85);
	float borde = 1.0 - max(0.0, dot(n, ve));
	vec3 aire = vec3(0.42, 0.66, 0.95);
	rgb = mix(rgb, aire, pow(borde, 2.6) * 0.75);
	rgb = rgb * (dia * 1.05) + aire * pow(borde, 5.0) * 0.25 * dia;
	ALBEDO = rgb;
}
