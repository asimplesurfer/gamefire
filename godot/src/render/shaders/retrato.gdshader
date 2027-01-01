shader_type canvas_item;
// Un retrato grande, sin cortes a la vista: se deshace hacia abajo (en la ficha de detalle,
// donde va el nombre) y hacia los costados, que es donde la lámina le corta los hombros.

uniform vec2 fundido = vec2(0.72, 1.0);
uniform vec2 costados = vec2(0.1, 0.1);     // qué parte del ancho se deshace a cada lado

void fragment() {
	COLOR.a *= 1.0 - smoothstep(fundido.x, fundido.y, UV.y);
	COLOR.a *= smoothstep(-0.001, costados.x, UV.x) * smoothstep(-0.001, costados.y, 1.0 - UV.x);
}
