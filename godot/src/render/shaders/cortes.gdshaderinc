// Los mamparos que se bajan para no tapar (ver mamparos.gd). La textura tiene una muestra por
// casilla: a qué altura se corta su mamparo (la mitad; 1, entero). UV2 dice de qué mamparo es
// el vértice, contando desde 1 (0, de ninguno); si es de una tapa, con la x negativa.

uniform sampler2D cortes : filter_nearest, repeat_disable, hint_default_white;

// en vertex(): a qué altura se corta el mamparo de este vértice
float corte_en(vec2 de) {
	if (de.y < 0.5) {
		return 1000.0;
	}
	float alto = texelFetch(cortes, ivec2(int(abs(de.x) + 0.5) - 1, int(de.y + 0.5) - 1), 0).r;
	return alto > 0.99 ? 1000.0 : alto * 2.0;
}
