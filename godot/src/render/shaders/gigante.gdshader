shader_type spatial;
render_mode unshaded, cull_disabled;
// El gigante que tiene la popa en la boca: la pintura de la pieza, un sol de costado, el grano de la
// costra (se lo mira de muy cerca para el tamaño que tiene) y la brasa de la garganta.
//
// Nunca tapa el tablero: lo que quedaría entre la cámara y una casilla en pie no se dibuja, se mire
// desde donde se mire. Y desde popa, donde taparía todo, se lo ve cortado a la altura del piso.

uniform sampler2D papel : filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec3 sol = vec3(-0.42, 0.78, 0.46);
uniform float limite = 0.0;               // la primera columna que queda en pie
uniform vec2 tamanio = vec2(43.0, 18.0);  // del mapa
uniform float brasa = 1.0;                // cuánto alumbra la garganta
uniform float hondo = 0.0;                // dónde está la cabeza: el fondo de la garganta queda detrás

varying vec3 v_n;
varying vec3 v_m;
varying vec3 v_o;

void vertex() {
	v_n = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	v_m = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_o = VERTEX;
}

float azar(vec3 p) {
	p = fract(p * vec3(0.1031, 0.103, 0.0973));
	p += dot(p, p.yxz + 33.33);
	return fract((p.x + p.y) * p.z);
}

float ruido(vec3 p) {
	vec3 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(azar(i), azar(i + vec3(1, 0, 0)), f.x), mix(azar(i + vec3(0, 1, 0)), azar(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(azar(i + vec3(0, 0, 1)), azar(i + vec3(1, 0, 1)), f.x), mix(azar(i + vec3(0, 1, 1)), azar(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}

void fragment() {
	vec3 mira = -normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz);           // de la cámara al punto
	if (v_m.y > 0.1 && mira.y < -0.05) {
		vec2 g = v_m.xz + mira.xz * (v_m.y / -mira.y);                         // qué hay del piso detrás
		float atras = smoothstep(0.2, 0.55, mira.x) * 60.0;                     // desde popa se lo ve en corte, como a la nave: solo lo que queda debajo del piso
		float d = min(min(g.x - limite + 0.15 + atras, tamanio.x + 1.0 - g.x + atras), min(g.y + 0.6 + atras, tamanio.y + 0.4 - g.y + atras));
		if (d > 0.22 * azar(vec3(floor(FRAGCOORD.xy), 1.0))) {
			discard;
		}
	}
	vec3 n = normalize(v_n);
	if (!FRONT_FACING) {
		n = -n;
	}
	vec3 c = texture(papel, UV).rgb;
	float grano = ruido(v_o * 34.0) * 0.5 + ruido(v_o * 90.0) * 0.32 + ruido(v_o * 9.0) * 0.18;
	float carne = smoothstep(0.12, 0.3, c.r - c.g) * step(c.b, c.r);
	c *= 0.78 + 0.44 * grano;
	float luz = max(0.0, dot(n, normalize(sol)));
	float borde = pow(1.0 - abs(dot(n, mira)), 3.0);
	vec3 rgb = c * (0.36 + 0.78 * luz) + vec3(0.34, 0.16, 0.44) * borde * 0.34;
	float ambar = smoothstep(0.35, 0.6, c.r - c.b) * smoothstep(0.45, 0.7, c.g);
	rgb = mix(rgb, c * 1.25, ambar * 0.8);                                     // los racimos de luces
	float adentro = smoothstep(-1.0, -8.0, v_m.x - hondo) * carne;             // la garganta, alumbrada desde el fondo
	rgb += vec3(0.62, 0.2, 0.05) * adentro * brasa * (0.5 + 0.5 * grano);
	rgb = mix(rgb, vec3(0.03, 0.035, 0.06), smoothstep(-14.0, -52.0, v_m.x - hondo) * 0.9);   // y el cuerpo, que se pierde en lo oscuro
	ALBEDO = rgb;
}
