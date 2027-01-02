// Lo que comparten todos los materiales del tablero.
//
// Los colores se trabajan tal cual están pintados (sRGB), como en la versión web. El
// renderizador Compatibilidad escribe en pantalla lo que un material sin luces deja en
// ALBEDO, sin convertirlo, así que el tablero sale con los mismos tonos que las texturas.
// Los otros renderizadores sí convierten al salir: con ellos hay que pasar antes a lineal
// (salida_lineal, que pone tablero.gd según el renderizador en uso).

uniform bool salida_lineal = false;
uniform vec3 niebla = vec3(1000.0, 0.0, 0.0);   // desde qué distancia, cuánto por casilla y hasta cuánto
uniform vec3 niebla_color = vec3(0.16, 0.19, 0.235);

varying float v_niebla;

// La penumbra: en una sala a oscuras, cuánta luz le llega a cada punto del piso. Es una
// textura chica, de unas pocas muestras por casilla, que arma tablero.gd (ver «la
// penumbra»); guarda la mitad de la luz, así queda lugar para lo que brilla de más. Con
// penumbra_tam en cero no hay penumbra y todo se ve como está pintado.
uniform sampler2D penumbra : filter_linear, repeat_disable, hint_default_white;
uniform vec2 penumbra_tam = vec2(0.0);    // el tamaño del mapa, en casillas
uniform float penumbra_min = 0.0;         // la luz que nunca le falta (a las piezas)
uniform float penumbra_max = 2.0;         // y la que nunca le sobra

// La niebla de la cubierta central: cuánto se ve de cada punto (1, todo; 0, nada). Lo que
// está detrás de una compuerta cerrada queda en una mancha oscura, sin nada que leer en
// ella. La arma tablero.gd (ver «la niebla»), con la misma cuadrícula que la penumbra.
uniform sampler2D vista : filter_linear, repeat_disable, hint_default_white;
const vec3 TAPADO = vec3(0.022, 0.028, 0.043);

varying vec2 v_penumbra;

// en vertex(): dónde cae en la textura un punto del mundo
vec2 penumbra_en(vec3 mundo) {
	return mundo.xz / max(penumbra_tam, vec2(1.0));
}

// La luz de alarma: en el turno en que va a soplar la racha, toda la sala queda en rojo y un
// haz da vueltas, como el de una baliza. alerta es cuánta (0, nada); alerta_en, el centro.
uniform float alerta = 0.0;
uniform float alerta_gira = 1.0;          // 0: el haz se queda quieto
uniform vec2 alerta_en = vec2(0.0);
uniform float alerta_tope = 0.8;          // cuánto tiñe como mucho: a las piezas menos, así se sigue sabiendo quién es quién

vec3 alertar(vec3 rgb) {
	if (alerta <= 0.0) {
		return rgb;
	}
	vec2 d = v_penumbra * max(penumbra_tam, vec2(1.0)) - alerta_en;
	float c = cos(atan(d.y, d.x) - TIME * 2.2 * alerta_gira);
	float haz = pow(c * c, 5.0) * smoothstep(0.5, 3.0, length(d)) * alerta_gira;
	float l = dot(rgb, vec3(0.3, 0.59, 0.11));
	vec3 rojo = mix(rgb, vec3(l), 0.35) * vec3(0.8, 0.27, 0.27) + vec3(0.05, 0.0, 0.004);
	return mix(rgb, rojo * (0.82 + 0.42 * haz) + vec3(0.07, 0.0, 0.0) * haz, alerta * alerta_tope);
}

// La baliza, adentro de la bóveda (ver boveda.gd): cada latido sale del centro y corre por el piso. Es
// el centro (x, z), hasta dónde llegó el frente y con cuánta fuerza; con fuerza cero no hay baliza.
// noche es cuánto queda de la luz de siempre: cero, antes del primer latido.
uniform vec4 latido = vec4(0.0);
uniform float noche = 1.0;

vec3 latir(float d) {
	float cae = 1.0 / (1.0 + d * d * 0.012);
	float atras = latido.z - d;
	float onda = atras > 0.0 ? exp(-atras * 0.3) : exp(-atras * atras * 2.4);
	return vec3(1.0, 0.6, 0.25) * latido.w * (0.62 * cae + 1.7 * onda * (0.42 + 0.58 * cae));
}

// en fragment(): el color con la luz que le llega
vec3 alumbrar(vec3 rgb) {
	if (penumbra_tam.x <= 0.0) {
		return alertar(rgb);
	}
	vec3 l = texture(penumbra, v_penumbra).rgb * 2.0;
	float minimo = penumbra_min;
	if (latido.w > 0.0 || noche < 1.0) {
		l = l * noche + latir(length(v_penumbra * penumbra_tam - latido.xy));
		minimo *= 0.4 + 0.6 * noche;
	}
	vec3 con_luz = rgb * min(max(l, minimo * vec3(0.8, 0.92, 1.12)), vec3(penumbra_max));
	return mix(TAPADO, alertar(con_luz), texture(vista, v_penumbra).r);
}

// La calefacción del depósito de la cubierta helada (ver helada.gd): cuánto llegó el calor a un punto
// del piso. hasta: desde qué x ya está tibio (el calor avanza desde la entrada, hacia la izquierda),
// dónde termina el depósito de ese lado y dónde empieza de arriba.
float tibieza(vec2 xz, vec3 hasta) {
	return smoothstep(-1.1, 1.1, xz.x - hasta.x) * (1.0 - smoothstep(hasta.y - 0.9, hasta.y + 0.9, xz.x)) * step(hasta.z, xz.y);
}

vec3 a_lineal(vec3 c) {
	if (!salida_lineal) {
		return c;
	}
	return mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), c));
}

// en vertex(): cuánta niebla le toca a un punto, por su distancia a la cámara
float niebla_en(vec3 en_vista) {
	return clamp((-en_vista.z - niebla.x) * niebla.y, 0.0, 1.0) * niebla.z;
}

// en fragment(): gris frío de las unidades que ya actuaron
vec3 apagar(vec3 rgb, float cuanto) {
	float l = dot(rgb, vec3(0.3, 0.59, 0.11));
	if (cuanto > 1.0) return vec3(l) * 0.72 + vec3(0.09, 0.094, 0.108);      // piezas oscuras: ceniza, que si no quedan negras
	return mix(rgb, vec3(l) * 0.74 + vec3(0.03, 0.04, 0.07), cuanto);
}
