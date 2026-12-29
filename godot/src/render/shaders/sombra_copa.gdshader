shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;
// La sombra del árbol sobre el piso: una mancha blanda con redondeles de sol, que se corren
// apenas con la brisa.

uniform sampler2D motas : filter_linear, repeat_enable;
uniform float fuerza = 1.0;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	vec2 brisa = vec2(sin(TIME * 0.5), cos(TIME * 0.41)) * 0.006;
	float a = texture(motas, UV * 1.35 + brisa).r;
	float b = texture(motas, UV * 2.3 - brisa * 1.6 + 0.37).r;
	float sol = smoothstep(0.52, 0.64, a * 0.6 + b * 0.4) * smoothstep(0.1, 0.5, r);
	float borde = 1.0 - smoothstep(0.55, 1.0, r + (a - 0.5) * 0.5);
	ALBEDO = vec3(0.05, 0.13, 0.13);
	ALPHA = fuerza * borde * mix(0.42, 0.1, sol);
}
