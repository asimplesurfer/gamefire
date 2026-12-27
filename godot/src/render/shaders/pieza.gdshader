shader_type spatial;
render_mode unshaded, cull_disabled;

#include "pieza.gdshaderinc"

void fragment() {
	ALBEDO = color_pieza(UV);
}
