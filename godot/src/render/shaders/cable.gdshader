shader_type spatial;
render_mode unshaded, cull_disabled;
// Los cables entre las parejas: el color lo trae cada punto.

void fragment() {
	ALBEDO = COLOR.rgb;
}
