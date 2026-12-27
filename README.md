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

La ciudad es una nave y el capítulo pasa en uno de sus distritos pobres: cubierta de casco
remendada, contenedores apilados que hacen de casas, chatarra, caños de cobre a la vista y
los rotores que sostienen la placa girando a los costados.

**Editor de mapas**, en la pantalla de título, deja cambiar el mapa del capítulo 1:
casillas, figuras, agua y tamaño. «Exportar» da el texto que hay que poner en
`src/data/chapter1.map.js` para que el cambio quede fijo.

## Qué hay en el repositorio

| Ruta | Qué es |
|---|---|
| `index.html`, `src/ui/` | La página y los paneles (ficha de unidad, menús, diálogos) |
| `src/core/` | Las reglas, sin nada de pantalla: movimiento, combate, turnos, IA |
| `src/data/` | Clases y armas, leyenda de casillas con sus alturas, el mapa del capítulo 1 (`chapter1.map.js`) y sus diálogos |
| `src/art/` | Las figuras de origami, descritas como capas de papel plegado: Lena y el resto del elenco (provisional) |
| `src/render/` | El tablero: el papel pintado de cada casilla, la malla con alturas, lo que rodea a la placa (otras placas, rotores), la cámara y las animaciones (WebGL) |
| `src/editor/` | El editor de mapas |
| `assets/` | La figura de Lena en origami y sus originales en pixel art |
| `tools/arte/` | Exporta las figuras a imagen |
| `tools/simulate.mjs` | Un bot que juega cientos de partidas para medir la dificultad (`npm run sim`) |
| `docs/` | Historia, los 9 capítulos y el detalle del capítulo 1 |

## Diseño

- [docs/historia.md](docs/historia.md): mundo, personajes, decisiones y los 9 capítulos.
- [docs/capitulo-1.md](docs/capitulo-1.md): el capítulo 1 en detalle, con las reglas del
  prototipo y la dificultad medida.
