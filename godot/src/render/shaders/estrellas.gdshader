shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_add;
// Las estrellas, en su lugar del cielo: giran con la cámara. El color trae el brillo.

uniform float grande = 1.0;

varying vec4 v_c;

void vertex() {
	v_c = COLOR;
	POINT_SIZE = grande * (1.0 + 2.2 * COLOR.a * COLOR.a);
}

void fragment() {
	vec2 d = POINT_COORD - 0.5;
	ALBEDO = v_c.rgb;
	ALPHA = v_c.a * smoothstep(0.5, 0.2, length(d));
}
