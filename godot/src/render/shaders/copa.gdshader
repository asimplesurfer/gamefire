shader_type spatial;
render_mode unshaded, cull_disabled;

// La copa del árbol: cientos de ramitas (un MultiMesh) y, adentro, unos bultos oscuros que
// tapan los huecos. Es opaca. Donde abajo hay algo que mirar no se vuelve transparente: se
// abre. Cada ramita busca en qué punto del piso cae el rayo que va de la cámara a ella, y si
// ese punto está abierto (la textura que arma huerta.gd) se encoge hasta desaparecer. Los
// bultos se recortan punto por punto, y ese borde queda tapado por las hojas.
//
// De cada copia (INSTANCE_CUSTOM):
//   x  el tono: 0, en sombra, entre los bultos de la copa; 1, arriba, al sol
//   y  hacia el amarillo
//   z  cuánto cayó el árbol: las hojas del suelo se apagan
//   w  un número al azar

#include "comun.gdshaderinc"
#include "abierto.gdshaderinc"

uniform sampler2D papel : filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec3 luz = vec3(0.0, 1.0, 0.0);
uniform vec3 centro = vec3(0.0);      // el centro de la copa: cada hoja mira un poco hacia afuera
uniform float grumo = 0.0;            // 1: los bultos de adentro

varying vec3 v_normal;
varying vec3 v_mundo;
varying vec4 v_dato;

void vertex() {
	v_dato = INSTANCE_CUSTOM;
	vec3 pie = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float fase = v_dato.w * 6.283;
	if (grumo < 0.5) {
		float cierra = max(abierto_en(CAMERA_POSITION_WORLD, pie), cerca_en(CAMERA_POSITION_WORLD, pie));
		VERTEX *= 1.0 - smoothstep(0.3 + 0.16 * v_dato.w, 0.62 + 0.16 * v_dato.w, cierra);
		float viento = 0.5 + 0.5 * sin(TIME * 0.55 + pie.x * 0.5 + pie.z * 0.35);
		VERTEX.y += (VERTEX.x * sin(TIME * 1.3 + fase) + VERTEX.z * cos(TIME * 1.1 + fase * 1.7)) * 0.07 * (0.4 + viento);
	}
	vec3 afuera = normalize((pie - centro) * vec3(1.0, 1.5, 1.0) + vec3(0.0, 0.3, 0.0));
	v_normal = normalize(normalize(mat3(MODEL_MATRIX) * NORMAL) * 0.62 + afuera);
	v_mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_niebla = niebla_en((MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz) * 0.5;
	v_penumbra = penumbra_en(pie);
}

void fragment() {
	if (grumo > 0.5 && max(abierto_en(CAMERA_POSITION_WORLD, v_mundo), cerca_en(CAMERA_POSITION_WORLD, v_mundo)) > 0.3) {
		discard;
	}
	vec3 rgb = texture(papel, UV).rgb;
	float l = dot(rgb, vec3(0.3, 0.59, 0.11));
	rgb = mix(rgb, vec3(l) * vec3(1.28, 1.2, 0.5), v_dato.y * 0.45);
	rgb = mix(rgb, vec3(l) * vec3(1.02, 1.05, 0.62), v_dato.z * 0.4);
	float tono = v_dato.x;
	rgb *= mix(vec3(0.44, 0.56, 0.6), vec3(1.0), smoothstep(0.0, 0.75, tono));      // la sombra tira al azul
	rgb *= 0.6 + 0.1 * v_normal.y + 0.52 * max(0.0, dot(normalize(v_normal), luz));
	rgb += vec3(0.05, 0.06, 0.01) * smoothstep(0.7, 1.0, tono);
	ALBEDO = a_lineal(mix(alumbrar(rgb), niebla_color, v_niebla));
}
