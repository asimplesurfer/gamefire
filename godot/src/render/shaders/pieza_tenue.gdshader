shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_always;
// La misma pieza mientras se desvanece (al caer, al escapar).

#include "pieza.gdshaderinc"

void fragment() {
	ALBEDO = color_pieza(UV);
	ALPHA = alfa;
}
