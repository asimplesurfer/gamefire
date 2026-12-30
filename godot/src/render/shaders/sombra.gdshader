shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;
// La sombra de una pieza sobre el casco: la misma malla, aplastada contra el piso en la
// dirección del sol. El estarcido hace que cada punto se oscurezca una sola vez, por más
// caras que le caigan encima. Sobre el vacío no hay dónde proyectar nada.
stencil_mode read, write, compare_not_equal, 1;

uniform vec3 sol = vec3(-0.66, 0.6, 0.42);
uniform float piso = 0.0;
uniform float alfa = 0.72;
uniform sampler2D pisa : filter_nearest, repeat_disable;     // dónde hay casco
uniform vec2 pisa_tam = vec2(24.0, 20.0);

varying vec2 v_en;

void vertex() {
	vec3 p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float h = max(0.0, p.y - piso);
	p.xz -= sol.xz / sol.y * h;
	p.y = piso + 0.016;
	v_en = p.xz;
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(p, 1.0);
}

void fragment() {
	if (texture(pisa, v_en / pisa_tam).r < 0.5) {
		discard;
	}
	ALBEDO = vec3(0.012, 0.016, 0.028);
	ALPHA = alfa;
}
