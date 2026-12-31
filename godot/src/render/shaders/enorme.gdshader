shader_type spatial;
render_mode unshaded, cull_disabled;
// Los perforadores enormes que vienen en el grueso del enjambre: la pintura de la pieza, el sol
// de afuera, y la bruma del enjambre que los tapa a medida que están más lejos.

uniform sampler2D papel : filter_linear_mipmap, repeat_disable;
uniform vec3 sol = vec3(-0.66, 0.6, 0.42);

varying vec3 v_n;
varying vec3 v_m;

void vertex() {
	v_n = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	v_m = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 n = normalize(v_n);
	vec3 ve = CAMERA_POSITION_WORLD - v_m;
	float lejos = length(ve);
	vec3 rgb = texture(papel, UV).rgb;
	float luz = max(0.0, dot(n, normalize(sol)));
	float borde = pow(1.0 - abs(dot(n, ve / lejos)), 2.5);
	rgb = rgb * (0.1 + 1.0 * luz) + vec3(0.42, 0.16, 0.38) * borde * 0.4;
	ALBEDO = mix(rgb, vec3(0.2, 0.09, 0.22), smoothstep(110.0, 420.0, lejos) * 0.72);
}
