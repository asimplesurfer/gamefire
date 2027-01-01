shader_type spatial;
render_mode unshaded, cull_disabled;
// Las cajas del tablero: papel pintado teñido por el color del vértice. Las caras de
// arriba pueden llevar encima las rasgaduras de las filas que están por caer.

#include "comun.gdshaderinc"
#include "cortes.gdshaderinc"

uniform sampler2D papel : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D grietas : filter_linear_mipmap, repeat_disable;
uniform float filas = 1.0;            // filas del mapa entero (la textura las trae todas)
uniform float grietas_desde = 1.0e6;  // primera fila rasgada; ninguna si es mayor que el mapa
// El depósito de la cubierta helada con la calefacción encendida (ver helada.gd): el mismo papel sin
// hielo, qué parte del mapa es (en coordenadas de textura) y hasta dónde llegó el calor.
uniform sampler2D deshielo : filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec4 deshielo_en = vec4(0.0, 0.0, 1.0, 1.0);
uniform vec3 tibio = vec3(1.0e6, 0.0, 0.0);

void vertex() {
	if (UV2.x < 0.0) {                   // la tapa de un mamparo que bajó
		VERTEX.y = min(VERTEX.y, corte_en(UV2));
	}
	v_niebla = niebla_en((MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz);
	v_penumbra = penumbra_en((MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz);
}

void fragment() {
	vec3 rgb = texture(papel, UV).rgb;
	if (UV.y * filas >= grietas_desde) {
		vec4 g = texture(grietas, UV);
		rgb = mix(rgb, g.rgb, g.a);
	}
	if (tibio.x < 1.0e5) {
		vec2 en = (UV - deshielo_en.xy) / deshielo_en.zw;
		if (en.x > 0.0 && en.y > 0.0 && en.x < 1.0 && en.y < 1.0) {
			vec2 xz = v_penumbra * penumbra_tam;
			float hielo = dot(rgb, vec3(0.34));                   // lo más grueso es lo último que se va
			rgb = mix(rgb, texture(deshielo, en).rgb, smoothstep(0.0, 0.35, tibieza(xz, tibio) * 1.35 - hielo * 0.7));
		}
	}
	ALBEDO = a_lineal(mix(alumbrar(rgb * COLOR.rgb), niebla_color, v_niebla));
}
