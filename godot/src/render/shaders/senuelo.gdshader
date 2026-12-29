// El señuelo: lo que la operadora rocía sobre un compañero. Un disco en el piso, bajo la
// pieza, con anillos ámbar que se cierran sobre ella: hacia ahí va el enjambre.
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;

uniform float alfa = 1.0;

void fragment() {
	vec2 q = UV * 2.0 - 1.0;
	float r = length(q);
	float ondas = 0.5 + 0.5 * sin(r * 20.0 + TIME * 4.5);
	float a = smoothstep(1.0, 0.8, r) * smoothstep(0.2, 0.42, r) * (0.18 + 0.82 * pow(ondas, 4.0));
	ALBEDO = vec3(1.0, 0.7, 0.24);
	ALPHA = a * alfa * 0.85;
}
