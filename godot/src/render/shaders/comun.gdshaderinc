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
	return mix(rgb, vec3(l) * 0.74 + vec3(0.03, 0.04, 0.07), cuanto);
}
