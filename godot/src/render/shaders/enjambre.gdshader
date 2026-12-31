shader_type spatial;
render_mode unshaded, cull_disabled, skip_vertex_transform;
// El grueso del enjambre, detrás de la nave: miles de cuerpos en una sola corriente que
// viene desde el fondo. Cada uno sale de cuatro números al azar (INSTANCE_CUSTOM) y de la
// hora: nada de esto se calcula fuera del dibujo.

uniform float frente = -40.0;             // hasta dónde llegó la corriente (z): la popa está en 0
uniform float cubre = 0.0;                // 1: ya están encima del casco
uniform float cerca = 0.0;                // cuántos acompañan a la nave por los costados
uniform float hora = 0.0;
uniform float punto = 0.0005;             // cuánto mide una unidad de pantalla a distancia 1
uniform vec3 sol = vec3(-0.66, 0.6, 0.42);
uniform bool salida_lineal = false;

varying vec3 v_color;

vec3 corriente(float d, vec4 r) {
	float a = r.z * 6.2832 + d * 0.012 + hora * 0.05;
	float ancho = (3.4 + d * 0.17) * sqrt(r.w);
	// se pliega sobre sí misma, como una bandada
	float pliegue = sin(d * 0.045 + a * 2.0 + hora * 0.13);
	vec3 c = vec3(15.0 + sin(d * 0.017 + 0.6) * d * 0.11, -4.2 - 60.0 * (1.0 - exp(-d / 96.0)), frente - d);
	return c + vec3(cos(a) * ancho * (1.5 + 0.7 * pliegue), sin(a) * ancho * (0.62 + 0.3 * pliegue), 0.0);
}

void vertex() {
	vec4 r = INSTANCE_CUSTOM;
	float paso = fract(r.y + hora * mix(0.010, 0.017, r.x));
	vec3 p;
	vec3 va;
	float talla = mix(0.55, 1.05, r.x * r.x);
	if (r.x < 0.17) {                     // los que ya van a la par, por debajo, a los lados y detrás de la popa
		bool atras = fract(r.w * 5.3) < 0.36;
		float lado = r.z < 0.5 ? -1.0 : 1.0;
		p = vec3(15.0 + lado * (19.0 + 17.0 * r.w), -7.0 - 17.0 * fract(r.z * 7.3), mix(-62.0, 46.0, paso));
		if (atras) p = vec3(15.0 + 38.0 * (r.z * 2.0 - 1.0), -5.0 - 19.0 * fract(r.z * 7.3), mix(-70.0, -5.0, paso));
		p.x += sin(hora * 0.5 + r.w * 40.0) * 1.2;
		talla *= step(fract(r.w * 17.0), cerca) * smoothstep(0.0, 0.1, paso) * smoothstep(1.0, 0.86, paso);
		va = vec3(0.0, 0.0, 1.0);
	} else {
		float d = pow(1.0 - paso, 1.9) * 560.0;
		p = corriente(d, r);
		va = normalize(corriente(max(0.0, d - 1.5), r) - corriente(d + 1.5, r));
		talla *= smoothstep(0.0, 0.03, paso);
		talla *= mix(smoothstep(1.0, 0.985, paso), 1.0, step(0.01, cubre));
	}
	float t = hora * mix(3.0, 6.0, r.w) + r.y * 90.0;
	p += vec3(sin(t), cos(t * 1.31), sin(t * 0.7)) * 0.28;
	// cuando llegan: cada uno cae sobre un punto del casco, de popa a proa
	float turno = fract(r.y * 13.7);
	vec3 encima = vec3(mix(-1.0, 31.0, fract(r.z * 31.7)), 0.35 + 1.5 * fract(r.w * 9.1), mix(-2.0, 25.0, turno));
	float k = smoothstep(turno * 0.7, turno * 0.7 + 0.3, cubre * 1.02);
	vec3 medio = mix(p, encima, k) + vec3(0.0, sin(k * 3.1416) * 5.0, 0.0);
	va = normalize(mix(va, vec3(sin(t * 0.2), 0.0, 1.0), k) + vec3(sin(t * 0.9), cos(t * 0.8), 0.0) * 0.22);

	vec4 c = VIEW_MATRIX * vec4(medio, 1.0);
	float lejos = max(1.0, -c.z);
	float chico = lejos * punto * mix(1.0, 2.1, r.w);          // de lejos no baja de un punto
	float g = max(talla * mix(1.0, 0.72, k), chico * step(0.001, talla));
	vec3 dx = normalize(cross(vec3(0.0, 1.0, 0.0), va));
	vec3 dy = cross(va, dx);
	vec3 v = VERTEX;
	v.x *= 1.0 + 0.35 * sin(t * 3.0) * step(0.2, abs(v.x));     // las alas
	vec3 mundo = medio + (dx * v.x + dy * v.y + va * v.z) * g;
	vec3 n = normalize(dx * NORMAL.x + dy * NORMAL.y + va * NORMAL.z);
	float l = max(0.0, dot(n, normalize(sol)));
	float puntito = clamp(chico / max(talla, 0.001) - 0.5, 0.0, 1.0);
	vec3 cuerpo = COLOR.rgb * mix(0.14 + 1.25 * l, 0.05 + 0.5 * l, k);
	vec3 brillo = mix(vec3(0.31, 0.21, 0.40), vec3(0.93, 0.58, 0.72), r.w * r.w) * mix(0.5, 1.0, r.z);
	v_color = mix(cuerpo, brillo * mix(1.0, 0.42, smoothstep(160.0, 560.0, lejos)), puntito);
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(mundo, 1.0);
}

void fragment() {
	ALBEDO = v_color;
}
