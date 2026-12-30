shader_type canvas_item;
// El retrato grande de la ficha de detalle: se deshace hacia abajo, donde va el nombre.

uniform vec2 fundido = vec2(0.72, 1.0);

void fragment() {
	COLOR.a *= 1.0 - smoothstep(fundido.x, fundido.y, UV.y);
}
