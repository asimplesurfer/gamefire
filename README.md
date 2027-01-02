# Lastre (título provisional)

Juego táctico por turnos en cuadrícula, corto: 9 capítulos y 4 decisiones, en una ciudad
flotante de celdas hexagonales que suelta a sus pobres para no caer.

El **capítulo 1, La Poda,** ya se puede jugar, en el navegador y en **Godot**.

El juego es un contenedor de campañas. Lastre es la primera; la segunda, **Cimbel**, pasa
en una nave espacial y ya tiene jugables sus primeros seis niveles, **El quinto golpe**,
**Deshielo**, **La última cosecha**, **La garganta**, **Puertas adentro** y **El mismo cable**, solo en Godot: se
elige en la pantalla de título, y lo que pasa en un nivel (quién cayó, si la sala se perdió,
cuánta comida se salvó) sigue en el otro. Cada uno se juega distinto: en popa se entra por
una punta a sellar aberturas; en Deshielo se arranca en el centro de un dormitorio al que le
cortan la luz y se aguanta, sin retirada, hasta que despierta la tropa; en La última cosecha
se elige, cantero por cantero, qué defender, qué cosechar y qué quemar, hasta que algo que no
se puede matar arrasa con todo; en La garganta se lo persigue por el túnel que abre, en un
carro que se maneja, y se lo enfrenta en una sala grande, usando a alguien de carnada para
que se estrelle contra las columnas; Puertas adentro es un turno franco en el comedor, con
los mamparos cerrados: se abren compuertas desde una consola para ir a buscar suministros, se
conversa en la mesa y, mientras tanto, alguien anda por otro pasillo con la tarjeta del
capitán; en El mismo cable se pelea afuera, sobre el casco, de a dos y atados, porque cualquier
golpe puede mandar a alguien al vacío.
Está descrita en [docs/cimbel.md](docs/cimbel.md), y el guion de cada nivel se puede leer
como en la partida, y cambiar, en <https://asimplesurfer.github.io/gamefire/guion/>.

## Jugar online

<https://asimplesurfer.github.io/gamefire/>

Es la versión de Godot exportada para navegador. La publica GitHub Pages desde la carpeta
`docs/` de esta rama (en el repositorio: Settings → Pages → *Deploy from a branch*, esta
rama y la carpeta `/docs`). Después de cambiar el juego hay que volver a exportarlo con
`npm run godot:web` y subir `docs/jugar/`; está explicado en
[godot/README.md](godot/README.md#publicar-la-versión-para-navegador).

## Jugar en Godot

Abrir `godot/project.godot` con Godot 4.4 o más nuevo y apretar F5. Es el mismo capítulo
(reglas, IA, tablero, animaciones), con una interfaz provisional hecha en Godot. Los
detalles, las herramientas que le llevan los datos y el arte, y las pruebas están en
[godot/README.md](godot/README.md).

## Jugar en el navegador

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

**Piezas de madera.** Las unidades son piezas de madera pintada: un busto sobre una peana
torneada, como piezas de ajedrez. Se mueven como piezas de verdad: al elegir una se levanta
del tablero, va por el aire hasta la casilla que se señala (inclinándose si se la lleva
rápido) y cae al confirmar. Queda mirando hacia donde dio el último paso o hacia quien
atacó, y girando la cámara se la ve por todos lados. La peana dice de qué lado juega: nogal
con aro dorado los tuyos, pino claro los vecinos, ébano con aro de acero la Guardia. En la
ficha y en los diálogos, Lena y Cayo aparecen con su retrato de origami; en «Cimbel», también
Quiroga, Ibarra, Noemí, Greta, Maidana y Nico.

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
| `src/data/` | Clases y armas, leyenda de casillas con sus alturas, el mapa del capítulo 1 (`chapter1.map.js`) y sus diálogos, los nueve niveles de la nave (la sala trasera, `nave1`; la de relevo, `nave2`; la de agricultura, `cosecha`; el túnel y la antesala de la bodega, `tunel`; la cubierta central, `nave3`; el casco, `casco`; la cubierta de carga, `helada`; la nave en corte con la popa en la boca del gigante, `peso`; y el motín, `motin`, con la bóveda como segundo mapa, `boveda.map.js`: el mapa en `.map.js` y el guion en `.js`) y los logros de la campaña (`logros.js`) |
| `src/art/` | Las figuras de origami, descritas como capas de papel plegado (el elenco, provisional), las piezas 3D de madera de todo el elenco (`tallas/`) y los retratos de origami (`retratos/`) |
| `src/render/` | El tablero: el papel pintado de cada casilla, la malla con alturas, las piezas 3D, la cámara y las animaciones (WebGL) |
| `src/editor/` | El editor de mapas |
| `assets/` | La figura de Lena en origami, las láminas de retrato (`<look>-origami.webp`: Lena, Cayo, Quiroga, Ibarra, Greta, Maidana, Nico y Noemí, con su segundo gesto en `noemi-alegre-origami.webp`) y los originales de Lena en pixel art |
| `godot/` | El juego en Godot 4: el mismo capítulo, con sus reglas, tablero e interfaz en GDScript ([godot/README.md](godot/README.md)) |
| `tools/arte/` | Exporta las figuras a imagen (`exportar.mjs`), dibuja las insignias de las habilidades (`insignias.mjs`), modela las de los logros (`logros.py`) y recorta los retratos de sus láminas (`retrato.py`) |
| `tools/godot/` | Lleva a Godot los datos (`datos.mjs`) y el arte horneado (`arte.mjs`), escribe la traza con la que se comprueba que las dos versiones juegan igual (`paridad.mjs`) y exporta el juego para navegador (`web.sh`, que después corrige lo exportado con `parche-web.mjs`) |
| `tools/sonido/` | Sintetiza los efectos de sonido del juego de Godot (`sonidos.py`), sin grabaciones |
| `tools/tallas/` | El taller de las piezas 3D: las modela y las hornea con Blender y escribe `src/art/tallas/*.js` |
| `tools/simulate.mjs` | Un bot que juega cientos de partidas para medir la dificultad (`npm run sim`) |
| `tools/guion/` | Arma los datos del simulador del guion a partir de los diálogos del juego (`datos.mjs`), sus retratos (`retratos.py`), sus fondos sacados del juego (`fondos.sh`) y su prueba (`prueba.mjs`), y pasa al juego los cambios que se hacen ahí (`aplicar.mjs`) |
| `docs/` | Historia, los 9 capítulos y el detalle del capítulo 1. `docs/jugar/` es el juego de Godot exportado para navegador, que es lo que publica GitHub Pages. `docs/guion/` es el simulador del guion de Cimbel |

## Tallar una pieza

Las piezas 3D se hacen con Blender, manejado desde Python (no hace falta abrirlo):

```bash
pip install bpy pillow
```

```bash
python3 tools/tallas/lena.py
```

```bash
python3 tools/tallas/cayo.py
```

```bash
python3 tools/tallas/elenco.py pia
```

`tools/tallas/taller.py` trae las herramientas (tacos facetados, partes torneadas, biseles, la
madera pintada y el horneado) y `tools/tallas/figura.py`, las partes que comparten las piezas
(peana, torso, cabeza, ojos, sombreros). Lena y Cayo tienen cada uno su script; el resto del
elenco está en `tools/tallas/elenco.py` (`--lista` dice qué piezas hay), y la tripulación de la
Candelaria y el enjambre, en `tools/tallas/nave.py`; los cultivos, el árbol y el perforador
mayor, en `tools/tallas/huerta.py`; el carro, las columnas, la espuma y la puerta de la bodega,
en `tools/tallas/garganta.py`; las cápsulas y las cunas, con quien duerme adentro, en
`tools/tallas/capsulas.py`; lo de la cubierta de carga, en `tools/tallas/helada.py`; los muebles
de las salas, en `tools/tallas/peso.py`, y lo de la nave que gira, en `tools/tallas/sacudida.py`. Las
piezas no llevan el arma tallada (con `--armas` se la tallan igual, para fotos de referencia):
en el juego, el arma de cada una la dice un icono junto a su vida. Cada script escribe
`src/art/tallas/<pieza>.js`, con la malla, su textura y el retrato de la ficha; tarda unos
minutos. Con `--fotos <carpeta>` saca vistas de prueba sin hornear.
Después, `npm run godot:arte` las pasa a `godot/art/piezas/`.

## Diseño

- [docs/historia.md](docs/historia.md): mundo, personajes, decisiones y los 9 capítulos.
- [docs/capitulo-1.md](docs/capitulo-1.md): el capítulo 1 en detalle, con las reglas del
  prototipo y la dificultad medida.
- [docs/cimbel.md](docs/cimbel.md): la campaña de la nave: la premisa, el elenco, las
  reglas de sus cinco niveles hechos, los relevos de oficio y los logros.
- [El guion de Cimbel, como se ve en la partida](https://asimplesurfer.github.io/gamefire/guion/):
  un simulador de las escenas de cada capítulo, con sus retratos y decisiones, donde se
  prenden y apagan personajes y se cambian los diálogos. Si cambia un diálogo:
  `npm run guion:datos` y `npm run guion:prueba`; para pasar al juego los cambios hechos ahí,
  `node tools/guion/aplicar.mjs <archivo>`.
