// Por dónde se abre el árbol para dejar ver lo que tapa. La textura es una cuadrícula del
// piso (la arma huerta.gd, ver «lo que el árbol deja ver»): 1, hay que verlo.

uniform sampler2D abierto : filter_linear, repeat_disable, hint_default_black;
uniform vec4 abierto_donde = vec4(0.0, 0.0, 0.01, 0.01);      // dónde empieza, y uno sobre lo que mide

// cuánto hay que abrir un punto: mira el piso que tapa, siguiendo el rayo de la cámara
float abierto_en(vec3 ojo, vec3 p) {
	float baja = max(0.05, ojo.y - p.y) / max(0.05, ojo.y - 0.1);
	vec2 piso = ojo.xz + (p.xz - ojo.xz) / baja;
	return textureLod(abierto, (piso - abierto_donde.xy) * abierto_donde.zw, 0.0).r;
}

// y lo que quedó demasiado cerca de la cámara no se ve
float cerca_en(vec3 ojo, vec3 p) {
	return 1.0 - smoothstep(0.24, 0.34, (ojo.y - p.y) / max(0.05, ojo.y));
}
