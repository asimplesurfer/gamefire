shader_type canvas_item;
// Vidrio esmerilado, para la ficha de detalle: lo que hay detrás, desenfocado y teñido.
// Sirve para las dos mitades: a la izquierda es un velo sin bordes que se deshace hacia el
// medio (fundido); a la derecha, una placa de esquinas redondas con su filo de luz.

uniform sampler2D pantalla : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform vec4 tinte : source_color = vec4(0.27, 0.35, 0.56, 0.5);   // a: cuánto pesa sobre lo de atrás
uniform float luz = 0.6;                    // cuánto pasa de lo de atrás
uniform float turbio = 3.2;                 // el nivel de la pantalla achicada del que se lee
uniform vec2 tam = vec2(300.0, 500.0);      // el tamaño de la placa
uniform float radio = 0.0;
uniform float filo = 0.0;
uniform vec2 fundido = vec2(2.0, 3.0);      // entre qué anchos (0 a 1) se deshace

void fragment() {
	vec2 paso = SCREEN_PIXEL_SIZE * exp2(turbio) * 0.8;
	vec3 c = vec3(0.0);
	float total = 0.0;
	for (int j = -2; j <= 2; j++) {
		for (int i = -2; i <= 2; i++) {
			float w = exp(-float(i * i + j * j) * 0.32);
			c += textureLod(pantalla, SCREEN_UV + vec2(float(i), float(j)) * paso, turbio).rgb * w;
			total += w;
		}
	}
	c /= total;
	float gris = dot(c, vec3(0.299, 0.587, 0.114));
	c = mix(vec3(gris), c, 1.2) * luz;
	c = mix(c, tinte.rgb, tinte.a);

	vec2 p = (UV - 0.5) * tam;
	vec2 q = abs(p) - tam * 0.5 + radio;
	float d = length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - radio;
	float adentro = radio > 0.0 ? 1.0 - smoothstep(-0.8, 0.4, d) : 1.0;
	// la luz entra por arriba a la izquierda: ahí el filo brilla más, y la placa se aclara
	float llega = clamp(1.15 - (UV.x * 0.55 + UV.y * 0.9), 0.0, 1.0);
	c += filo * (1.0 - smoothstep(0.0, 1.3, abs(d + 1.1))) * mix(0.09, 0.42, llega);
	c += filo * 0.07 * llega * llega;

	COLOR = vec4(c, COLOR.a * adentro * (1.0 - smoothstep(fundido.x, fundido.y, UV.x)));
}
