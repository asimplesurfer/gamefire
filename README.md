# Lastre (título provisional)

Juego táctico por turnos en cuadrícula, corto: 9 capítulos y 4 decisiones, en una ciudad
flotante de celdas hexagonales que suelta a sus pobres para no caer.

El **capítulo 1, La Poda,** ya se puede jugar.

## Jugar

No hay nada que instalar ni compilar. Desde la carpeta del repositorio:

```bash
python3 -m http.server 8080
```

y abrir <http://localhost:8080>. Hace falta el servidor porque el juego usa módulos de
JavaScript, que el navegador no carga desde `file://`.

Se juega con ratón o con el dedo: tocar una figura de ficha azul, tocar una casilla azul y
elegir la acción. Con teclado: flechas para mover el cursor, Enter para elegir, Tab para
pasar a la siguiente figura, Q y E para girar la cámara, + y − para el zoom. El botón
**Cómo se juega** explica el resto.

El tablero es de papel plegado y se ve en diagonal desde arriba: las alturas cuentan (a la
pasarela solo se sube por escalera). Necesita un navegador con WebGL.

**Prueba de piezas 3D.** Lena ya no es una figura de papel: es una pieza de madera pintada,
un busto sobre una peana torneada, como una pieza de ajedrez. Se mueve como una pieza de
verdad: al elegirla se levanta del tablero, va por el aire hasta la casilla que se señala
(inclinándose si se la lleva rápido) y cae al confirmar. Queda mirando hacia donde dio el
último paso o hacia quien atacó, y girando la cámara se la ve por todos lados. El resto del
elenco sigue en figuras de papel hasta decidir si el estilo se queda.

La ciudad es una nave y el capítulo pasa en uno de sus distritos pobres: cubierta de casco
remendada, contenedores apilados que hacen de casas, chatarra y el caño de cobre del
acueducto. El mapa usa pocos colores y el fondo es liso, para que se lean las figuras.

**Editor de mapas**, en la pantalla de título, deja cambiar el mapa del capítulo 1:
casillas, figuras, agua y tamaño. «Exportar» da el texto que hay que poner en
`src/data/chapter1.map.js` para que el cambio quede fijo.

## Qué hay en el repositorio

| Ruta | Qué es |
|---|---|
| `index.html`, `src/ui/` | La página y los paneles (ficha de unidad, menús, diálogos) |
| `src/core/` | Las reglas, sin nada de pantalla: movimiento, combate, turnos, IA |
| `src/data/` | Clases y armas, leyenda de casillas con sus alturas, el mapa del capítulo 1 (`chapter1.map.js`) y sus diálogos |
| `src/art/` | Las figuras de origami, descritas como capas de papel plegado (el elenco, provisional), y las piezas 3D ya talladas (`tallas/`, por ahora solo Lena) |
| `src/render/` | El tablero: el papel pintado de cada casilla, la malla con alturas, las piezas 3D, la cámara y las animaciones (WebGL) |
| `src/editor/` | El editor de mapas |
| `assets/` | La figura de Lena en origami y sus originales en pixel art |
| `tools/arte/` | Exporta las figuras a imagen |
| `tools/tallas/` | El taller de las piezas 3D: las modela y las hornea con Blender y escribe `src/art/tallas/*.js` |
| `tools/simulate.mjs` | Un bot que juega cientos de partidas para medir la dificultad (`npm run sim`) |
| `docs/` | Historia, los 9 capítulos y el detalle del capítulo 1 |

## Tallar una pieza

Las piezas 3D se hacen con Blender, manejado desde Python (no hace falta abrirlo):

```bash
pip install bpy pillow
```

```bash
python3 tools/tallas/lena.py
```

`tools/tallas/taller.py` trae las herramientas (tacos facetados, partes torneadas, biseles,
la madera pintada y el horneado) y `tools/tallas/lena.py` describe a Lena con ellas. El
script escribe `src/art/tallas/lena.js`, con la malla, su textura y el retrato de la ficha;
tarda unos minutos. Con `--fotos <carpeta>` saca vistas de prueba sin hornear.

## Diseño

- [docs/historia.md](docs/historia.md): mundo, personajes, decisiones y los 9 capítulos.
- [docs/capitulo-1.md](docs/capitulo-1.md): el capítulo 1 en detalle, con las reglas del
  prototipo y la dificultad medida.
