shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;
// Una figura de papel: cartel parado sobre su casilla, de frente a la cámara.

#include "comun.gdshaderinc"

uniform sampler2D papel : filter_linear_mipmap, repeat_disable;
uniform float destello = 0.0;         // en blanco, cuando recibe un golpe
uniform float apagado = 0.0;          // gris, cuando ya actuó
uniform float alfa = 1.0;

void vertex() {
	v_niebla = niebla_en((MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz);
}

void fragment() {
	vec4 t = texture(papel, UV);
	vec3 rgb = apagar(mix(t.rgb, vec3(1.0), destello), apagado);
	ALBEDO = a_lineal(mix(rgb, niebla_color, v_niebla));
	ALPHA = t.a * alfa;
}
