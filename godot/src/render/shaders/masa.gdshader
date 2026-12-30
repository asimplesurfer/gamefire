shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
// Lo que viene detrás de la corriente: tantos que de lejos son polvo. Cada punto es uno. El
// lugar ya viene repartido en madejas; acá solo se revuelven y avanzan.

uniform float hora = 0.0;
uniform float avance = 0.0;               // cuánto se acercaron (0 al empezar, 1 al llegar)
uniform float grande = 1.0;

varying vec4 v_c;
varying flat float v_bruma;

void vertex() {
	float f = UV.x * 6.2832;
	vec3 p = VERTEX;
	float d = length(p);
	p += vec3(sin(hora * 0.11 + p.z * 0.021 + f * 0.3), sin(hora * 0.09 + p.x * 0.026), cos(hora * 0.08 + p.y * 0.03)) * d * 0.028;
	p += vec3(sin(hora * 1.7 + f), cos(hora * 1.3 + f * 3.0), 0.0) * d * 0.0022;
	p *= 1.0 - 0.45 * avance;
	v_c = COLOR;
	v_bruma = step(1.5, UV.y);                // uno de cada tantos no es un bicho: es el bulto que hacen
	v_c.rgb *= mix(0.72 + 0.28 * sin(hora * mix(1.0, 3.2, UV.y) + f), 1.0, v_bruma);
	VERTEX = p;
	POINT_SIZE = grande * mix(mix(0.95, 1.9, UV.y * UV.y * UV.y), UV.y, v_bruma);
}

void fragment() {
	ALBEDO = v_c.rgb;
	float l = length(POINT_COORD - 0.5);
	ALPHA = v_c.a * mix(smoothstep(0.62, 0.3, l), smoothstep(0.5, 0.0, l), v_bruma);
}
