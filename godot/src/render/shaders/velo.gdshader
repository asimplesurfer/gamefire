shader_type canvas_item;
// La sombra de la ficha de detalle: lo que hay detrás, desenfocado y oscurecido, sin bordes.
// Sale de un costado de la pantalla y se deshace hacia el medio.

uniform sampler2D pantalla : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform vec4 tinte : source_color = vec4(0.022, 0.027, 0.042, 0.7);   // a: cuánto pesa sobre lo de atrás
uniform float luz = 0.6;                    // cuánto pasa de lo de atrás
uniform float turbio = 3.2;                 // el nivel de la pantalla achicada del que se lee
uniform vec2 fundido = vec2(0.42, 1.0);     // a qué distancia del costado (0 a 1) empieza y termina de deshacerse
uniform int desde = 0;                      // de dónde sale: 0 la izquierda, 1 la derecha, 2 abajo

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
	c = mix(c / total * luz, tinte.rgb, tinte.a);
	float lejos = desde == 0 ? UV.x : (desde == 1 ? 1.0 - UV.x : 1.0 - UV.y);
	COLOR = vec4(c, COLOR.a * (1.0 - smoothstep(fundido.x, fundido.y, lejos)));
}
