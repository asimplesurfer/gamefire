// La burbuja láser de la operadora: una esfera de campo alrededor de la pieza. Casi no se
// ve de frente y brilla en el borde; la recorre una trama fina que sube. golpe la enciende
// cuando para un ataque.
shader_type spatial;
render_mode unshaded, blend_add, cull_back, depth_draw_never, shadows_disabled;

uniform float alfa = 1.0;
uniform float golpe = 0.0;
uniform float capas = 1.0;
uniform vec3 tinte : source_color = vec3(0.55, 0.42, 1.0);

void fragment() {
	float borde = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.4);
	float sube = 0.5 + 0.5 * sin(UV.y * 64.0 - TIME * 2.2);
	float trama = smoothstep(0.9, 1.0, sube) * 0.22;
	float segunda = (capas > 1.5) ? smoothstep(0.55, 0.62, borde) * (1.0 - smoothstep(0.62, 0.72, borde)) * 0.6 : 0.0;
	float a = 0.05 + borde * 0.8 + trama * (0.25 + borde) + segunda;
	ALBEDO = mix(tinte, vec3(1.0), clamp(golpe * 0.75 + borde * 0.3, 0.0, 1.0));
	ALPHA = clamp(a * alfa * (1.0 + golpe * 1.6), 0.0, 1.0);
}
