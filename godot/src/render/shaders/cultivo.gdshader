shader_type spatial;
render_mode unshaded, cull_disabled;

// Lo que crece en un cantero: la misma planta repetida en cada casilla (un MultiMesh). La
// luz llega en el espacio del mundo, porque cada copia va girada distinto, y las puntas se
// mecen apenas. De cada copia (INSTANCE_CUSTOM):
//   x  cuánto maduró (0 a 1): lo que no es hoja, el fruto, va del verde a su color
//   y  mordido: se amarrona y se vence
//   z  tomado por la plaga (o quemado): se apaga hacia el violeta
//   w  un número al azar, para que no se mezan todas a la vez

#include "comun.gdshaderinc"

uniform sampler2D papel : filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec3 luz = vec3(0.0, 1.0, 0.0);
uniform float brisa = 1.0;
uniform float brasa = 0.0;      // cuánto laten las partes encendidas (el nido)

varying vec3 v_normal;
varying vec4 v_dato;

void vertex() {
	v_dato = INSTANCE_CUSTOM;
	float y = VERTEX.y;
	float fase = v_dato.w * 6.283;
	float vence = v_dato.y * 0.5 + v_dato.z * 0.35;
	VERTEX.x += brisa * y * y * 0.05 * sin(TIME * 1.15 + fase + y * 1.4) + vence * y * y * 0.4 * sin(fase * 3.0);
	VERTEX.z += brisa * y * y * 0.035 * sin(TIME * 0.83 + fase * 1.7) + vence * y * y * 0.4 * cos(fase * 3.0);
	VERTEX.y *= 1.0 - 0.22 * vence;
	v_normal = normalize(mat3(MODEL_MATRIX) * NORMAL);
	v_niebla = niebla_en((MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz);
	v_penumbra = penumbra_en((MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz);
}

void fragment() {
	vec3 rgb = texture(papel, UV).rgb;
	float fruto = smoothstep(0.02, 0.16, rgb.r - rgb.g) * (1.0 - brasa);
	float l = dot(rgb, vec3(0.3, 0.59, 0.11));
	rgb = mix(rgb, vec3(0.62, 0.86, 0.36) * (l + 0.18), fruto * (1.0 - v_dato.x) * 0.85);
	rgb = mix(rgb, vec3(l) * vec3(1.05, 0.86, 0.52) + vec3(0.05, 0.02, 0.0), v_dato.y * 0.62);
	rgb = mix(rgb, vec3(l) * vec3(0.62, 0.46, 0.78), v_dato.z * 0.78);
	float encendido = brasa * smoothstep(0.25, 0.5, rgb.r - rgb.b) * step(rgb.b, rgb.g);
	rgb *= 0.62 + 0.13 * v_normal.y + 0.46 * max(0.0, dot(normalize(v_normal), luz));
	rgb = mix(rgb, vec3(1.0, 0.74, 0.3) * (0.95 + 0.3 * sin(TIME * 2.4 + v_dato.w * 6.283)), encendido);
	ALBEDO = a_lineal(mix(alumbrar(rgb), niebla_color, v_niebla));
}
