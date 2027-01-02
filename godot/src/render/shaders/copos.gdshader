shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
// La escarcha que flota en el aire de la cubierta helada: motas que bajan despacio y vuelven a
// empezar arriba. Cada copia mira siempre a la cámara. INSTANCE_CUSTOM: x, dónde arranca; y, su
// tamaño; z, cuánto se mueve de costado.

#include "comun.gdshaderinc"

uniform float alto = 2.4;
uniform vec3 tibio = vec3(1.0e6, 0.0, 0.0);      // hasta dónde llegó el calor (ver tibieza): ahí no flota nada

varying float v_a;

void vertex() {
	float y = 1.0 - fract(INSTANCE_CUSTOM.x + TIME * (0.018 + 0.02 * INSTANCE_CUSTOM.y));
	vec3 c = MODEL_MATRIX[3].xyz;
	c.y = y * alto;
	c.x += 0.3 * sin(TIME * 0.4 + INSTANCE_CUSTOM.x * 40.0) * INSTANCE_CUSTOM.z;
	c.z += 0.3 * cos(TIME * 0.31 + INSTANCE_CUSTOM.x * 23.0) * INSTANCE_CUSTOM.z;
	float r = 0.012 + 0.016 * INSTANCE_CUSTOM.y;
	vec3 en = (VIEW_MATRIX * vec4(c, 1.0)).xyz + vec3(VERTEX.xy * r, 0.0);
	POSITION = PROJECTION_MATRIX * vec4(en, 1.0);
	v_a = smoothstep(0.0, 0.15, y) * smoothstep(1.0, 0.8, y) * (1.0 - tibieza(MODEL_MATRIX[3].xz, tibio));
}

void fragment() {
	float d = length(UV - vec2(0.5)) * 2.0;
	ALBEDO = vec3(0.86, 0.95, 1.0);
	ALPHA = smoothstep(1.0, 0.2, d) * 0.55 * v_a;
}
