shader_type spatial;
render_mode unshaded, cull_disabled;
// Las paredes de los mamparos que se pueden bajar: lo mismo que terreno.gdshader, pero cada
// una se corta a la altura que le toca (ver mamparos.gd).

#include "comun.gdshaderinc"
#include "cortes.gdshaderinc"

uniform sampler2D papel : filter_linear_mipmap_anisotropic, repeat_disable;

varying float v_alto;
varying flat float v_corte;

void vertex() {
	v_corte = corte_en(UV2);
	if (UV2.x < 0.0) {
		VERTEX.y = min(VERTEX.y, v_corte);
		v_corte = 1000.0;
	}
	v_alto = VERTEX.y;
	v_niebla = niebla_en((MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz);
	v_penumbra = penumbra_en((MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz);
}

void fragment() {
	if (v_alto > v_corte) {
		discard;
	}
	ALBEDO = a_lineal(mix(alumbrar(texture(papel, UV).rgb * COLOR.rgb), niebla_color, v_niebla));
}
