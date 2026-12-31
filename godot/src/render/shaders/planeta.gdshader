shader_type spatial;
render_mode unshaded, cull_back;
// El planeta: todo tormenta. Franjas rojas y moradas que se arrastran unas contra otras, ojos
// de huracán, y relámpagos que prenden las nubes desde adentro, sobre todo del lado sin sol.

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

vec3 girar(vec3 p, vec3 eje, float a) {
	return p * cos(a) + cross(eje, p) * sin(a) + eje * dot(eje, p) * (1.0 - cos(a));
}

// Un huracán: lo que esté cerca de su ojo da vueltas alrededor.
vec3 torcer(vec3 n, vec3 ojo, float ancho, float fuerza) {
	float d = distance(n, ojo);
	return girar(n, ojo, fuerza * exp(-d * d / (ancho * ancho)));
}

// Un relámpago: prende un manchón de nube, dos o tres parpadeos, y se apaga un rato.
float rayo(vec3 n, float k) {
	float t = hora * 0.42 + k * 3.7;
	float ciclo = floor(t);
	float f = fract(t);
	vec3 c = normalize(vec3(-0.85, 0.0, 0.45) + (vec3(azar(vec3(ciclo, k, 1.0)), azar(vec3(k, ciclo, 2.0)), azar(vec3(2.0, k, ciclo))) - 0.5) * 1.5);      // de este lado, que se vean
	float prende = step(f, 0.24) * (0.35 + 0.65 * step(0.45, azar(vec3(floor(f * 46.0), ciclo, k)))) * (1.0 - f * 3.6);
	float d = distance(n, c);
	float nervio = 1.0 - smoothstep(0.0, 0.03, abs(capas(n * 11.0 + c * 5.0) - 0.5));
	return prende * (exp(-d * d * 60.0) * 0.55 + exp(-d * d * 30.0) * nervio * 1.8);
}

void vertex() {
	v_n = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	v_m = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 n = normalize(v_n);
	vec3 ve = normalize(CAMERA_POSITION_WORLD - v_m);
	float luz = dot(n, normalize(sol));
	float dia = smoothstep(-0.12, 0.55, luz);

	// el eje va inclinado, y las franjas con él
	vec3 p = girar(n, normalize(vec3(0.3, 0.1, 1.0)), 0.42);
	p = torcer(p, normalize(vec3(-0.80, 0.22, 0.55)), 0.15, 2.9);
	p = torcer(p, normalize(vec3(-0.93, -0.30, 0.20)), 0.085, -3.0);
	p = torcer(p, normalize(vec3(-0.62, -0.10, 0.78)), 0.07, 2.6);
	p = girar(p, vec3(0.0, 1.0, 0.0), hora * 0.003);
	// lo que revuelve a las nubes: dos vueltas de ruido, una dentro de la otra
	vec3 q = p * vec3(3.0, 7.5, 3.0);
	float a = capas(q + vec3(hora * 0.006, 0.0, 0.0));
	float b = capas(q * 1.7 + a * 3.4 + 4.0);
	float franja = 0.5 + 0.5 * sin(p.y * 31.0 + a * 7.0 + b * 3.0);
	float fino = capas(p * vec3(9.0, 34.0, 9.0) + b * 4.5);

	vec3 rgb = mix(vec3(0.085, 0.02, 0.085), vec3(0.32, 0.055, 0.075), smoothstep(0.15, 0.8, franja));
	rgb = mix(rgb, vec3(0.20, 0.055, 0.25), smoothstep(0.46, 0.66, a));
	rgb = mix(rgb, vec3(0.56, 0.17, 0.12), smoothstep(0.5, 0.78, b) * 0.85);
	rgb = mix(rgb, vec3(0.74, 0.42, 0.36), smoothstep(0.58, 0.8, fino * 0.62 + b * 0.42) * 0.55);
	rgb *= 0.5 + 1.0 * fino;

	float chispa = rayo(n, 1.0) + rayo(n, 2.3) + rayo(n, 4.1) + rayo(n, 5.9) + rayo(n, 7.7);
	float borde = 1.0 - max(0.0, dot(n, ve));
	vec3 aire = vec3(0.72, 0.22, 0.34);
	rgb = mix(rgb, aire, pow(borde, 3.2) * 0.5);
	rgb = rgb * mix(0.05, 1.2, dia) + aire * pow(borde, 5.0) * 0.32 * max(dia, 0.16);
	rgb += vec3(0.74, 0.66, 1.0) * chispa * (0.4 + 0.9 * fino) * mix(1.0, 0.55, dia);
	ALBEDO = rgb;
}
