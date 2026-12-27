# Lastre en Godot

El capítulo 1 completo, pasado a Godot 4: las mismas reglas, la misma IA, el mismo tablero
y las mismas animaciones que la versión web. La interfaz es provisional (paneles armados
por código, sin diseño todavía): está toda en `src/ui/hud.gd` para rehacerla después.

## Abrir y jugar

1. Instalar **Godot 4.4 o más nuevo** (versión estándar; probado en 4.4.1 y en 4.8).
2. En el gestor de proyectos: *Importar* y elegir `godot/project.godot`.
3. La primera vez Godot importa las imágenes (unos segundos). Después, **F5**.

Se juega igual que en la web. Con el ratón: clic en una figura de ficha azul, clic en una
casilla azul y elegir la acción; arrastrar mueve la cámara, la rueda acerca y el botón
derecho cancela. Con el teclado: flechas o WASD para el cursor, Enter para confirmar, Esc
para cancelar, Tab para la siguiente figura, Q y E para girar la cámara, + y − para el zoom.

Al pasar el cursor por una figura, o al elegirla, la ficha de la derecha muestra su
retrato. Lena usa su lámina de origami (`art/retratos/lena.webp`); el resto, por ahora, el
busto de su miniatura. La partida se guarda sola al empezar cada turno (en `user://`) y el
título ofrece continuarla.

Lo que no se pasó es el **editor de mapas**: sigue en la versión web (ver abajo cómo traer
un mapa editado).

## Qué hay en la carpeta

| Ruta | Qué es |
|---|---|
| `main.tscn`, `src/main.gd` | Arranque, entrada del jugador y flujo de turnos |
| `src/core/` | Las reglas (`game.gd`), la IA (`ai.gd`) y el azar (`rng.gd`), sin nada de pantalla |
| `src/data/data.gd` | Lee clases, armas, casillas y capítulos de `data/*.json` |
| `src/render/tablero.gd` | El tablero: cámara, casillas con altura, figuras, piezas 3D, resaltados, agua, derrumbe y animaciones |
| `src/render/relieve.gd`, `terreno.gd` | La geometría: alturas de cada casilla, paredes, techos y lo que va encima |
| `src/render/shaders/` | Los materiales del tablero (sin luces: el sombreado ya viene pintado) |
| `src/ui/hud.gd` | Toda la interfaz: barra, objetivo, ficha con retrato, menú, pronóstico, diálogos, título y final |
| `data/` | Los datos del juego en JSON. **No se editan a mano**: salen de `src/data/` de la web |
| `art/` | Las imágenes del tablero y los retratos. Tampoco se editan a mano: se hornean |
| `tests/` | Pruebas (ver abajo) |

## De dónde salen los datos y el arte

La versión web sigue siendo el taller: ahí se editan los datos y se pinta el mapa. A Godot
llega todo ya hecho, con tres herramientas que se corren desde la raíz del repositorio.

```bash
node tools/godot/datos.mjs
```

Pasa `src/data/` (clases, armas, casillas, el mapa del capítulo y sus diálogos) a
`godot/data/*.json`. Hay que correrla después de cambiar datos o de fijar un mapa nuevo
del editor en `src/data/chapter1.map.js`.

```bash
node tools/godot/arte.mjs
```

Hornea en `godot/art/` el papel del mapa, las paredes, las miniaturas de origami, los
bustos y la pieza 3D de Lena (`piezas/lena.glb`). Usa el mismo código que pinta la web, en
un navegador sin ventana, así que necesita Playwright (`npm i -D playwright`). Hay que
correrla cuando cambia el mapa o el arte.

```bash
python3 tools/arte/retrato.py lena
```

Recorta el busto de una lámina de personaje (`assets/lena-origami.webp`: el retrato grande
a la izquierda, sobre papel crema) y lo deja con fondo transparente en
`godot/art/retratos/lena.webp` y, más chico, en `src/art/retratos/lena.js` para la web.
Necesita `pip install pillow numpy`. Para sumar el retrato de otro personaje: guardar su
lámina como `assets/<look>-origami.webp`, correr la herramienta con ese nombre y, para la
web, anotarlo en `src/art/retratos.js`.

## Publicar la versión para navegador

El juego se juega online en <https://asimplesurfer.github.io/gamefire/>. Lo que se publica
es `docs/jugar/`, que sale de exportar este proyecto con el preajuste **Web** de
`export_presets.cfg` (sin hilos, así que no pide cabeceras especiales al servidor):

```bash
npm run godot:web                      # usa el ejecutable `godot` del PATH
tools/godot/web.sh /ruta/a/Godot       # o el que se le pase
```

Hacen falta las plantillas de exportación Web de la misma versión de Godot (en el editor:
*Editor → Administrar plantillas de exportación*). También se puede exportar a mano desde
*Proyecto → Exportar*, con el preajuste Web, a `docs/jugar/index.html`. Después se suben los
archivos de `docs/jugar/` y GitHub Pages los publica solo en un minuto o dos.

- `docs/index.html` solo redirige a `docs/jugar/`.
- El preajuste incluye los `.json` de `data/` y `art/` (no son recursos importados) y deja
  afuera `tests/`.
- `art/fuentes/DejaVuSans.ttf` es la letra de respaldo de la interfaz: en el navegador no
  hay letras del sistema, y la de Godot no trae flechas ni marcas de verificación.
- La partida guardada queda en el navegador (IndexedDB).

## Pruebas

Se corren con el ejecutable de Godot, sin abrir el editor (`godot` es el binario que se
tenga instalado).

```bash
godot --headless --path godot --script res://tests/carga.gd
```

Comprueba que todos los scripts cargan.

```bash
godot --headless --path godot --script res://tests/paridad.gd
```

Juega partidas enteras con un jugador automático y compara cada turno con una traza de la
versión web (`tests/paridad.json`, que escribe `node tools/godot/paridad.mjs`): las reglas
y la IA tienen que dar exactamente lo mismo, tirada a tirada.

```bash
godot --headless --path godot --fixed-fps 60 --script res://tests/partida.gd
```

Juega una partida completa por la interfaz (elegir, mover, menú, pronóstico, palanca,
inundación, derrumbe, turnos de la IA y pantalla final).

```bash
godot --path godot --fixed-fps 60 --script res://tests/interfaz.gd
```

Maneja el juego con eventos de ratón y teclado de verdad y comprueba 36 cosas: la ficha
con el retrato, levantar y soltar la pieza, menú, cancelar, botones, fin de turno, guardado
y continuar. Abre una ventana (en un servidor, con `xvfb-run -a` adelante y
`--rendering-driver opengl3`).

`tests/captura.gd` guarda capturas de pantalla de los momentos principales y
`tests/simulate.gd` mide la dificultad, como `npm run sim` en la web.

## Notas

- El proyecto usa el renderizador **Compatibilidad** (OpenGL), que anda en casi cualquier
  máquina y es el que se probó. Los materiales trabajan los colores tal como están
  pintados; con otro renderizador `tablero.gd` activa la conversión que hace falta, pero
  eso no está probado.
- Las texturas del tablero se cargan como imágenes y se suben a la placa al arrancar
  (`tablero.gd`, `textura3d`), así que no dependen de cómo las importe el editor.
- Las medidas, los tiempos y las fórmulas de las animaciones son los de
  `src/render/renderer.js`: si se ajusta algo en un lado, conviene copiarlo en el otro
  mientras existan las dos versiones.
