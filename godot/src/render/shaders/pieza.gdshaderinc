// Una pieza 3D de madera. La textura ya trae la pintura, la veta y la sombra de los
// huecos; acá solo se le suma la luz, que llega siempre desde arriba y a la izquierda
// de la cámara (luz viene en el espacio de la pieza).

#include "comun.gdshaderinc"

uniform sampler2D papel : filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec3 luz = vec3(0.0, 1.0, 0.0);
uniform float destello = 0.0;
uniform float apagado = 0.0;
uniform float alfa = 1.0;

varying vec3 v_normal;

void vertex() {
	v_normal = NORMAL;
	v_niebla = niebla_en((MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz);
	v_penumbra = penumbra_en((MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz);   // la pieza entera toma la luz de donde está parada
}

vec3 color_pieza(vec2 uv) {
	vec3 n = normalize(v_normal);
	vec3 rgb = texture(papel, uv).rgb * (0.58 + 0.1 * n.y + 0.56 * max(0.0, dot(n, luz)));
	rgb = apagar(mix(alumbrar(rgb), vec3(1.0), destello), apagado);
	return a_lineal(mix(rgb, niebla_color, v_niebla));
}
