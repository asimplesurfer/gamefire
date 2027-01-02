# Lastre en Godot

El capítulo 1 completo, pasado a Godot 4: las mismas reglas, la misma IA, el mismo tablero
y las mismas animaciones que la versión web. La interfaz es propia de esta versión: mínima,
a la manera de un Fire Emblem, armada por código y toda en `src/ui/hud.gd`.

La pantalla de título deja elegir campaña. Además de Lastre está **Cimbel**, la de la
nave, con sus seis primeros niveles: la sala trasera, la de relevo, la de agricultura, la
garganta (un túnel y una sala grande), la cubierta central y el casco, por afuera ([docs/cimbel.md](../docs/cimbel.md)). Esos niveles existen solo en Godot. Con una campaña
de más de un capítulo, el título deja elegir también el capítulo, y lo que pasó en uno
(quién cayó, si la sala se perdió, niveles y habilidades) se guarda en
`user://cimbel.avance.v1.json` y sigue en el otro. El botón **Elencos** guarda la tripulación
que se consiguió y deja empezar cualquier capítulo con ella, sin tocar la campaña; la fila
**Elenco** del título lo elige y lo suelta («Ninguno»). Empezar el capítulo 1 sin elenco, con la
campaña avanzada, es empezar la historia de nuevo: lo pregunta y conserva los elencos.

## Abrir y jugar

1. Instalar **Godot 4.4 o más nuevo** (versión estándar; probado en 4.4.1 y en 4.8).
2. En el gestor de proyectos: *Importar* y elegir `godot/project.godot`.
3. La primera vez Godot importa las imágenes (unos segundos). Después, **F5**.

Mientras se juega no hay nada fijo en la pantalla: solo el tablero. Todo aparece al tocar.

- **Tocar una pieza** hace que la cámara se le acerque un poco y le abre encima una mini
  ficha: retrato, nombre y nivel en el mismo renglón, PV y el símbolo del arma, si lleva
  (sin su nombre ni su alcance: el alcance se ve en el mapa). Las piezas no llevan el arma
  tallada: la dice un icono, junto a la vida, en la ficha y sobre cada pieza en el tablero.
  Tocar la ficha (o la tecla I) despliega sus cinco números. Dejar el cursor quieto medio
  segundo sobre una pieza también le abre la ficha, sin tocarla.
  Si la pieza es tuya (aro azul) y todavía no actuó, queda elegida: tocar una
  casilla azul la lleva ahí y abre al lado el menú de acciones (Atacar, Curar, Abrir puerta,
  Tirar de la palanca, Escapar, Esperar, Cancelar). Si es de la Guardia, se marca hasta
  dónde llega. Al soltarla, la cámara vuelve al zoom que tenía; si mientras tanto el
  jugador lo cambió, queda el suyo.
- **La vista de detalle** (el botón de la mini ficha o, con el cursor sobre cualquier pieza,
  la tecla F): la cámara baja y deja la pieza justo en el medio de la pantalla, de frente y
  sola. A la izquierda, quién es: el retrato en grande, el nombre y su historia. A la derecha,
  lo que sirve para jugar: la clase, el nivel, la vida, la experiencia, los números, el arma,
  lo que lleva encima y las insignias de sus habilidades (`insignia.gd`), que al pasar por
  encima dicen qué hacen. Los dos lados van directo sobre el mapa, cada uno
  en una sombra casi negra y desenfocada que ocupa todo el alto y se deshace hacia el
  centro: no hay tarjetas. N (o las flechas) pasa a la ficha del que sigue. En una pantalla
  angosta la sombra sube desde abajo con todo, y la pieza queda en el lugar que sobra.
  Con F otra vez (o tocando un dato) se **recorren los datos**: uno queda señalado con un filo
  dorado, y en el lugar de la historia se lee qué es, de dónde sale y qué lo cambia, con las
  cuentas hechas; en una pantalla angosta, debajo del dato. El de la lealtad al capitán trae su
  historial, con un gráfico y todos los motivos.
- **Curar** (y la adrenalina) no se hace de una ni con un solo objetivo: primero se abre
  el mismo panel que antes de un combate, con cuánta vida se recupera, y ahí se confirma.
- **En un combate** la cámara se acerca un poco a los dos que pelean. La experiencia que
  se gana es una barra azul sobre la de vida de la pieza, del mismo tamaño; el zoom vuelve
  cuando termina (si hubo subida de nivel, cuando se cierra).
- **Quién ya actuó.** Una pieza queda en gris cuando no le queda nada que hacer en ese turno. En
  el turno enemigo también: cada uno se apaga recién cuando se lo vio terminar, así se sabe cuántos
  faltan, y todos vuelven a su color cuando le toca al jugador.
- **Los carteles del centro** (el turno, de quién es la fase, «Sin ingenieros») se quedan
  hasta que el jugador sigue con espacio, Enter o un toque. Arriba ya no salen avisos de
  quién cayó: quien cae dice su última línea.
- **Tocar una casilla vacía** abre el menú del mapa, con el turno, el suelo que queda y los
  vecinos a salvo en la cabecera: Fin del turno, Zona de peligro, Objetivo, Girar cámara,
  Velocidad (la de todo), Enemigo (el turno del enemigo, normal o rápido; de entrada, normal),
  Sonido, el modo de los menús (claro u oscuro), Cómo se juega, Reiniciar y
  Volver al título (pregunta antes; la partida queda guardada). Si había una ficha abierta,
  ese toque solo la cierra.
- **Los menús** no son una lista en un panel: cada entrada es una ficha hexagonal con su
  símbolo y su nombre debajo, unidas por un riel, sueltas sobre el tablero. La elegida se
  ve más grande y con un aro. Van debajo de la pieza (o donde entren sin tapar su ficha).
  Hay dos modos, que se cambian en el menú del mapa: fichas oscuras (la elegida, crema) o
  fichas blancas (la elegida, azul). La letra y el velo suave de atrás son los mismos.
- **El objetivo del mapa** está siempre arriba a la derecha: qué hay que lograr y cómo
  viene (en la nave: aberturas selladas, enjambre que queda, la retirada y, desde que la
  avisan, cuánto falta para la racha; en Lastre: quién tiene que salir y cuánto aguanta el suelo).
- **El turno termina solo** cuando ya movieron todas tus piezas. Al empezar el siguiente, un
  cartel dice el número de turno, las filas de suelo que quedan y los vecinos a salvo. Lo
  que pasa en el medio (alguien escapa o cae, se suelta una fila) sale como un aviso corto
  que se va solo.

Con el ratón: clic para tocar, arrastrar mueve la cámara, la rueda acerca y el botón
derecho cancela. Con el teclado: flechas o WASD para el cursor, Enter para confirmar (sobre
una casilla vacía abre el menú del mapa; con un menú abierto, las flechas eligen la
entrada), Esc para cancelar, F para la ficha de detalle (y, con ella abierta, para recorrer sus
datos con las flechas), N (o Tab) para la siguiente pieza
que falte mover (y, en «Puertas adentro», para la consola mientras le queden órdenes), P para la zona de peligro, M para el menú, I para los números de la mini
ficha, Q y E para girar la cámara (o la pared de espuma, mientras se elige dónde echarla), + y − para el zoom. En una pantalla táctil: un toque,
arrastrar y pellizcar.

**Con un mando** se juega todo, también el título: la cruceta o la palanca izquierda mueven
el cursor (o el foco, en una pantalla con botones), ✕ confirma, ○ vuelve, △ abre la ficha de
detalle (y, con ella abierta, deja recorrer sus datos con la cruceta), □ muestra la zona de peligro, R2 y L2 pasan a la pieza que falta mover (o a la consola, si le quedan órdenes) o, con la
ficha abierta, a la del que sigue, L1 y R1 giran la cámara (o la pared de espuma), y también la palanca derecha
hacia los costados, un cuarto de vuelta por empujón; hacia arriba la acerca y, hacia abajo, la aleja (o desliza un
texto largo; en los logros, recorre el plano para cualquier lado, y L1 y R1 lo alejan y lo acercan); Options abre el menú y salta
una escena. En
un mando de Xbox o de Nintendo valen los mismos lugares, y la interfaz nombra los botones
como los llama ese mando. No hay nada que solo se pueda con el mando: `src/mando.gd` traduce
cada botón a la tecla que hace lo mismo. En el navegador, el mando recién aparece cuando se
aprieta un botón, y el sonido no arranca hasta el primer clic o la primera tecla: lo decide
el navegador, no el juego.

No todos los mandos dicen qué botón es cuál: los que el navegador no conoce los numeran a su
manera, y la cruceta llega como un eje. De esos, `data/mandos.json` sabe el orden de unos
novecientos modelos (sale de la base de mandos de SDL: `node tools/godot/mandos.mjs`), y para
el resto se usa el orden más común entre los genéricos. Si algo queda cambiado, **Configurar
el mando** (el botón con el dibujo de un mando en el título, o en el menú del mapa) pide los
botones de a uno y los recuerda para ese mando.

La mini ficha sigue a su unidad mientras la cámara se mueve y nunca sale de la pantalla (si
arriba no entra, va debajo). No tapa lo que hace falta ver: se esconde mientras la pieza va
en la mano hacia otra casilla, al elegir a quién atacar y en el pronóstico; el menú de
acciones se acomoda a su lado; y con una pieza elegida su fondo deja ver las casillas de
atrás, y un toque sobre ella donde hay debajo una casilla de destino es para el mapa.

En la ficha y en los diálogos, quien tiene lámina de origami usa su retrato
(`art/retratos/<look>.webp`): en «Lastre», Lena y Cayo; en «Cimbel», Quiroga, Ibarra, Noemí,
Greta, Maidana y Nico. El resto, por ahora, el busto de su pieza. Los retratos grandes (el de
la ficha y los dos del telón) se deshacen hacia abajo y hacia los costados
(`src/render/shaders/retrato.gdshader`), así no se ve dónde termina la lámina.

**El tablero.** Todas las unidades son piezas de madera, como de ajedrez, y la peana dice
el bando: nogal con aro dorado las tuyas, pino los vecinos y la milicia, ébano con aro de
acero la Guardia; en el suelo, un anillo del color del bando. Las piezas están quietas
mientras esperan (solo se mecen en la mano). La barra de vida aparece nada más que sobre
quien está herido, bajo el cursor o al elegir a quién atacar. A los dos costados del mapa
hay muros del casco; el que queda entre la cámara y el tablero se baja a un zócalo. En la nave
los mamparos están siempre levantados y baja solo el tramo que tapa a una pieza, al cursor o a
una casilla adonde se puede mover la pieza elegida (`src/render/mamparos.gd`).

**La cámara atenta.** Mira a 50° y, cuando en pantalla hay piezas paradas una justo delante
de otra, sube sola hasta 64° para que se vea en qué casilla está cada una; lejos del
amontonamiento vuelve a bajar. Además, las piezas más cercanas a la cámara que tapan la
casilla del cursor se aclaran. Se apaga con `tablero.camara_atenta = false`. La partida se guarda sola al empezar cada turno (en `user://`) y
el título ofrece continuarla.

La interfaz se mide en unidades propias, no en píxeles. `main.gd` (`_ajustar_escala`)
decide cuánto vale cada una según el tamaño real de la ventana y la densidad de la pantalla
(en el navegador, el `devicePixelRatio`): en una ventana de 1280×800 vale un píxel y crece
con la ventana; en un teléfono no baja de un píxel de CSS, para que la letra se lea y los
botones se puedan tocar. `hud.gd` (`_acomodar`) reparte los anchos para lo que quede: lo
mismo una ventana de escritorio que un teléfono apaisado (844×390) o vertical (390×844).

Lo que no se pasó es el **editor de mapas**: sigue en la versión web (ver abajo cómo traer
un mapa editado).

## Qué hay en la carpeta

| Ruta | Qué es |
|---|---|
| `main.tscn`, `src/main.gd` | Arranque, entrada del jugador y flujo de turnos |
| `src/core/` | Las reglas (`game.gd`), la IA (`ai.gd`), los logros (`logros.gd`), los elencos guardados (`elenco.gd`) y el azar (`rng.gd`), sin nada de pantalla |
| `src/data/data.gd` | Lee clases, armas, casillas y capítulos de `data/*.json` |
| `src/render/tablero.gd` | El tablero: cámara, casillas con altura, figuras, piezas 3D, resaltados, agua, derrumbe y animaciones |
| `src/render/sellos.gd` | La lámina donde se pinta una sola vez cada icono que se repite sobre las piezas, para estamparlo en cada cuadro sin crear mallas |
| `src/render/relieve.gd`, `terreno.gd` | La geometría: alturas de cada casilla, paredes, techos y lo que va encima |
| `src/render/huerta.gd` | La sala de agricultura: los cultivos, las torres, el árbol, los carteles de los canteros, el fuego y el perforador que la cruza. Muestra una copia de cada cantero, que va cambiando a medida que se anima lo que pasó. La copa del árbol son casi mil ramitas en un MultiMesh: tapa media sala, así que se abre donde haya una pieza, el cursor (con su cantero), casillas marcadas o el camino del perforador. `huerta.gd` anota eso en una textura chica del piso y `copa.gdshader` encoge cada ramita que tape un punto anotado |
| `src/render/perforador.gd` | Las medidas del perforador mayor: la cabeza, los anillos y la cola, uno solo para la sala de agricultura, el túnel y la sala grande |
| `src/render/tunel.gd` | La garganta: el carro y su gente, el camino que se elige al manejarlo, el perforador (que serpentea por el túnel, corre, se estrella y se aturde), las grietas, las columnas, la espuma y la puerta de la bodega, con sus animaciones y sus carteles. `src/ui/hud.gd` pone la barra de vida del perforador y la elección de quiénes suben |
| `src/render/mamparos.gd` | Los mamparos de la nave: siempre levantados, y cuál tramo se baja un momento porque tapa algo |
| `src/render/macizo.gd` | La nave que el perforador todavía no abrió, delante de él en el túnel: el corte del frente, lo que corre por encima (caños, conductos, vigas) y cómo se deshace al paso de la boca |
| `src/render/casco.gd` | El casco por afuera: la isla de chapa con sus huecos y grietas, la sombra del sol, los cables entre las parejas, quien flota, la espuma y, lejos, lo que se descubre al salir (los cuerpos, el enjambre entero y el planeta), con las miradas de la cámara a cada cosa. El enjambre son dos capas: los de adelante, un MultiMesh que el shader mueve como bandada, y atrás una masa de puntos y bruma |
| `src/render/sacudida.gd` | La sacudida: las cinco salas en corte, los pozos, las compuertas y los racimos, las agarraderas, el control de la gravedad, la vista que pone cualquier cara como piso, el paso de una cara a otra, la descarga y adónde va a parar cada pieza. La geometría (qué casilla es cada lugar según qué haya quedado abajo, y cómo se doblan los rincones) está en `src/core/cruz.gd`, y la nave en chico del marcador, en `src/ui/plano_cruz.gd` |
| `src/render/motin.gd` | El motín: los que van y vienen de la mesa, quien queda en el suelo y quien lo carga, las compuertas, la tarjeta, el timón y los aros de cada bando |
| `src/render/boveda.gd` | La bóveda: la baliza y su latido, la luz que corre por el piso hasta las paredes y el enjambre quieto alrededor (dos MultiMesh: los de adelante, con su pieza, y atrás una masa más simple) |
| `src/render/shaders/` | Los materiales del tablero (sin luces: el sombreado ya viene pintado). Las salas a oscuras (`dark` en el mapa) llevan además **la penumbra**: una textura chica, tres muestras por casilla, con la luz que llega a cada punto del piso, que `tablero.gd` arma con lo que alumbra (cápsulas, cunas ocupadas, conductos abiertos, la salida y la lámpara de cada tripulante) y por la que el terreno y las piezas multiplican su color |
| `src/audio/sonido.gd` | Los efectos de sonido: carga los WAV de `audio/` y los reparte entre unas pocas voces |
| `src/ui/hud.gd` | Toda la interfaz: mini ficha con retrato, menú del mapa y de acciones, marcador del objetivo, pronóstico, avisos, cartel de turno, diálogos, objetivo, ayuda, título y final |
| `src/ui/ficha_hex.gd`, `riel.gd`, `icono_menu.gd` | El menú: una ficha hexagonal por entrada, con su símbolo y su nombre debajo, unidas por un riel y sin panel |
| `src/ui/detalle.gd` | La ficha de detalle de un personaje, con la sombra desenfocada de `src/render/shaders/velo.gdshader` a cada lado; también cómo se recorren sus datos y el historial de la lealtad |
| `src/ui/explica.gd` | Lo que la ficha cuenta de cada dato: qué es, de dónde sale y qué lo cambia |
| `src/mando.gd` | El mando: qué hace cada botón de cada modelo (ordenado, de la tabla o elegido por el jugador), los traduce a su tecla, repite las direcciones y sabe cómo se llaman los botones de cada familia |
| `src/ui/dibujo_mando.gd` | El dibujo del mando de la pantalla para configurarlo, con el botón que se pide encendido |
| `src/ui/cable.gd` | El cable dibujado entre las dos fichas de cada pareja, al elegir quién va atado con quién |
| `src/ui/plano_logros.gd` | El plano de los logros: las insignias y los huecos de las que faltan, y cómo se recorre, se acerca y se salta de una a otra |
| `src/ui/aviso_logro.gd` | El aviso de un logro durante la partida, arriba a la derecha |
| `src/ui/marcador.gd` | El objetivo del mapa, siempre a la vista arriba a la derecha |
| `src/ui/tema.gd` | Los dos modos de los menús y el marcador: fichas oscuras o fichas blancas, sobre el mismo velo suave (se cambia en el menú del mapa y se recuerda) |
| `src/ui/arma.gd`, `icono_arma.gd` | Los iconos de las armas, dibujados con trazos: el que va junto a la vida de cada pieza |
| `data/` | Los datos del juego en JSON. **No se editan a mano**: salen de `src/data/` de la web |
| `art/` | Las imágenes del tablero y los retratos. Tampoco se editan a mano: se hornean |
| `audio/` | Los efectos de sonido. Tampoco se editan a mano: los sintetiza `tools/sonido/sonidos.py` |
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
bustos y las piezas 3D de madera (`piezas/<look>.glb`, una por cada talla registrada en
`src/art/tallas.js`). Usa el mismo código que pinta la web, en
un navegador sin ventana, así que necesita Playwright (`npm i -D playwright`). Hay que
correrla cuando cambia el mapa o el arte.

Los modelos se importan sin textura adentro (`embedded_image_handling=0`, que es lo que toman por
defecto los nuevos: está en `project.godot`), porque el juego la carga aparte, de su `.webp`. Con el
valor de fábrica, cada uno trae una copia sin comprimir que nadie usa.

```bash
python3 tools/arte/retrato.py lena
```

Recorta el busto de una lámina de personaje (`assets/lena-origami.webp`: el retrato grande
a la izquierda, sobre papel crema) y lo deja con fondo transparente en
`godot/art/retratos/lena.webp` y, más chico, en `src/art/retratos/lena.js` para la web.

```bash
python3 tools/tallas/nave.py robles --grande
```

La isla de chapa del capítulo 6 y sus grietas salen de `tools/tallas/casco.py`, con la luz del sol
ya horneada: la forma la lee de `src/data/casco.map.js`, así que hay que repetirla si cambia el
mapa (unos diez minutos; con `--textura <png>` aprovecha una horneada).

Quien no tiene lámina sale en la ficha de detalle con el busto de su pieza, a 960 píxeles:
esto lo hornea en `godot/art/retratos/grande/robles.webp` (lo mismo con `elenco.py`). Hay
que repetirlo si cambia la pieza, e importar después el arte (`godot --headless --path godot
--import`). Cuando alguien estrena lámina, se borra el suyo de `grande/`.
Necesita `pip install pillow numpy`. Para sumar el retrato de otro personaje: guardar su
lámina como `assets/<look>-origami.webp`, correr la herramienta con ese nombre y, para la
web, anotarlo en `src/art/retratos.js`. Greta ya tiene la suya; como viste de blanco y su
lámina trae solo el busto, se recorta con la tolerancia baja:

```bash
python3 tools/arte/retrato.py greta 1254 0.22,0.09,0.74 6 no
```

Las de Noemí, Ibarra, Maidana y Nico están guardadas con el fondo transparente y se usan tal
cual: no llevan más argumentos que el nombre. En el `.import` del retrato nuevo hay que poner
`mipmaps/generate=true`: sin eso, achicado en la mini ficha o en el cuadro de diálogo, el
contorno sale dentado. Noemí tiene un segundo gesto, `noemi-alegre`: una línea de diálogo lo pide con `cara: 'alegre'`, y si el personaje no
tiene esa lámina sale la de siempre.

Una lámina con la línea demasiado negra se puede suavizar al recortarla: con `contorno` como
último argumento, el trazo toma un marrón según lo que tenga al lado, como el de Greta.

El resto de la tripulación de la nave sigue con la foto de su pieza hasta tener lámina.

```bash
python3 tools/sonido/sonidos.py
```

Sintetiza los efectos de sonido en `godot/audio/*.wav` (`npm run godot:sonido`). No hay
grabaciones: el golpe de una pieza es una suma de modos amortiguados, como un taco de
madera; los soplos, el agua y los escombros son ruido filtrado; lo de la interfaz, notas de
marimba. Con nombres detrás regenera solo esos (`sonidos.py apoya cae`) y `--lista` los
enumera. Necesita `pip install numpy`. Un sonido nuevo se agrega en la tabla `SONIDOS` de
la herramienta y en `NOMBRES` de `src/audio/sonido.gd`; después se dispara con
`sonido.tocar("nombre")` (el tablero y la interfaz lo reciben como `sonar`).

| Qué suena | Cuándo |
|---|---|
| `toma`, `apoya`, `desliza` | levantar una pieza, apoyarla en el tablero, una pieza que se mueve sola |
| `tajo`, `arco`, `golpe`, `golpe_fuerte`, `bloqueo`, `fallo`, `cae` | el ataque (de cerca o con arco), el impacto según el daño, el escudo que para el golpe, el que erra y la pieza que cae |
| `cura`, `escapa` | una cura y una unidad que sale del mapa |
| `puerta`, `palanca`, `agua`, `arrastre`, `derrumbe` | abrir una puerta, la palanca, el acueducto, los guardias arrastrados y las filas que se sueltan |
| `turno`, `turno_vecinos`, `turno_guardia`, `victoria`, `derrota` | el cartel de cada fase y el final |
| `menu`, `cursor`, `confirmar`, `cancelar`, `pagina` | la interfaz: abrir un menú, moverse, elegir, volver, pasar un diálogo o una ficha |

Los WAV se importan sin comprimir (`compress/mode=0` en sus `.import`): son cortos y así
suenan igual en todas las versiones de Godot y en el navegador. El sonido se apaga desde el
menú del mapa y el ajuste se recuerda (`user://lastre.ajustes.json`).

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

- Lo que se guarda en `user://` va a la base de datos del navegador, que en cada cambio repasa todos
  los archivos, a uno por cuadro. Por eso en la web no se crean las carpetas de sombreados de Godot
  (`shader_cache/enabled.web`): eran casi todo, y si la página se cerraba enseguida se perdía el cambio.
- `web.sh` corrige lo exportado con `tools/godot/parche-web.mjs`: hace que el motor reutilice los
  números de lo que borra de la placa (sin eso, sus tablas crecen toda la partida hasta agotar la
  memoria de la pestaña) y cambia el aviso en inglés de cuando el navegador corta la imagen por
  una pantalla que vuelve a cargar el juego sola. Al exportar a mano, hay que correrlo después:
  `node tools/godot/parche-web.mjs docs/jugar`.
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
inundación, derrumbe, turnos de la IA y pantalla final). En cada turno, además, abre el
menú del mapa y la ficha de un guardia, y comprueba que el turno empieza con la pantalla
limpia. Termina con `fallas 0` si todo anduvo.

```bash
godot --path godot --resolution 1280x800 --fixed-fps 60 --script res://tests/interfaz.gd
```

Maneja el juego con eventos de ratón y teclado de verdad y comprueba 141 cosas: la pantalla
limpia, que pasar el cursor no abra nada, la mini ficha encima de una pieza propia, un
guardia o un vecino (qué dice, dónde queda, que sigue a su unidad, que se despliega al
tocarla y con la tecla I, que se esconde con la pieza en la mano), la cámara que se acerca
y vuelve, el menú del mapa con cada una de sus entradas, levantar y soltar la pieza, el
menú de acciones, cancelar, el teclado, el fin del turno desde el menú y el que llega solo,
el guardado y continuar, y que cada cosa suene cuando corresponde (y nada con el sonido
apagado). Abre una ventana (en un servidor, con `xvfb-run -a` adelante y
`--rendering-driver opengl3`).

Las dos pruebas con ventana sirven también para el tamaño de un teléfono: con
`--resolution 844x390` o `390x844` (y una pantalla de xvfb de ese tamaño:
`xvfb-run -a -s "-screen 0 844x390x24"`). Un número después de `--` simula la densidad de
la pantalla: con `--resolution 2532x1170 ... -- 3` la ventana se comporta como un teléfono
de 844×390 con `devicePixelRatio` 3.

```bash
godot --path godot --resolution 1280x800 --fixed-fps 60 --script res://tests/captura.gd -- /ruta/de/salida
```

Guarda una captura de cada parte de la interfaz (título, diálogo, cartel de turno, pantalla
limpia, menú del mapa, objetivo, mini fichas plegadas y desplegadas, menú de acciones,
pronóstico, aviso, ayuda y final), para mirarlas sin abrir el editor. La densidad simulada va como segundo argumento.

`tests/simulate.gd` mide la dificultad, como `npm run sim` en la web.

Para la campaña de la nave:

```bash
godot --headless --path godot --script res://tests/popa.gd -- 30
```

Comprueba las reglas de la sala trasera (aberturas, sellar, la racha y los anclajes, la
zona de succión, la lanza que atraviesa, las alturas, la retirada, el relevo de la
ingeniera y el casco que cede) y juega 30 partidas con un bot para medir la dificultad. El bot avanza en grupo
y rota la punta (adelante va el más entero); el que queda herido se aleja del enjambre, se
arrima a sus compañeros y busca a la médica, que sale a su encuentro. No planea más de un
turno. Al subir de nivel se queda con la primera de las dos habilidades.

```bash
godot --headless --path godot --script res://tests/experiencia.gd
```

Comprueba la experiencia (unas 310 cosas): los niveles con que arranca cada uno, lo que deja
derribar a cada bicho, golpear, curar y sellar, la subida de nivel con sus números, las tres elecciones
de habilidad y las que vienen después, entre las que se dejaron de lado, lo que hace cada una de las 43 habilidades, el relevo, las partidas guardadas
y que Lastre no junte experiencia.

```bash
godot --headless --path godot --fixed-fps 60 --script res://tests/nave.gd
```

Juega la sala por la interfaz y comprueba 96 cosas: elegir la campaña en el título, el
marcador del objetivo, el
icono del arma en la ficha, sellar desde el menú y tocando la abertura, el aviso de la
primera racha (hablan Greta y el capitán, o quien quede si alguno cayó; se encienden los
anclajes, la sala queda en rojo y suena la sirena; hasta entonces la interfaz no nombra la racha), el relevo de Nico, el menú que dice qué
le haría la racha a cada pieza, la racha que arrastra, la retirada con sus preguntas, la
pantalla final y la experiencia (el nivel y la barra en la ficha, la barra que se llena, la
subida de nivel, elegir habilidad con el ratón o el teclado, una partida guardada con la
elección pendiente, y las habilidades que dejan seguir después de atacar).

```bash
godot --headless --path godot --script res://tests/deshielo.gd -- 30 entera perdida sinGreta
```

Comprueba las reglas de la sala de relevo (3094 cosas: el plano de la sala, las cápsulas
y la médica que las sostiene, el roedor, los conductos y lo que sale por cada uno,
soldarlos, el registro del piso, la penumbra que resta puntería, el deshielo, la sala que
se pierde sin retirada, quién muere en su cápsula y quién queda dormido en las cunas
frías, la lealtad de los hermanos, la adrenalina (también sobre una cápsula), los
suministros, las decisiones (una, dos o tres cápsulas; el orden, que empieza por Clara; el
calor, que con una sola cápsula trae menos roedores; el ciclo cortado y lo que
le cuesta a quien despierta), el apoyo de Clara (la burbuja, el señuelo y sus habilidades), lo que
pasa de un capítulo al otro y que los diálogos estén en español neutro) y juega 30 partidas por caso con un bot: con
la tripulación entera, con la sala trasera perdida y sin Greta (`sinNoemi` agrega el caso
con adrenalina). Con `-- 0` solo comprueba las reglas. El bot no sale de la luz a soldar:
con `suelda` manda a quien suelde hasta los conductos, y con `soloRegistro`, solo al
registro del piso (para medir cuánto cuesta salir). `dosBajas` y `tresBajas` parten de una
sala trasera con esas bajas, y `una`, `tres` y `corto` eligen las decisiones del deshielo.
Con `muro` y una sola cápsula el bot ocupa sus cuatro costados y no se mueve de ahí, y con
`sinCalor` mide sin la regla del calor.

```bash
godot --headless --path godot --fixed-fps 60 --script res://tests/relevo.gd
```

Juega la sala de relevo por la interfaz y comprueba 220 cosas: los capítulos en el título,
la charla del pasillo de retrato a retrato (sin mapa), la llegada con la luz encendida y
el apagón, el marcador, la sala a oscuras y lo que la alumbra, los mamparos enteros
en los cuatro giros de cámara y el tramo que baja donde está el cursor, la ficha de una cápsula, soldar un conducto desde
el menú, la nota de la penumbra en el pronóstico, curar una cápsula con confirmación, la
vista de detalle, los carteles que esperan, el aviso y el reventón del registro, una
cápsula que se rompe, las que se abren, el final en retratos, el paso desde el capítulo 1
con una baja y la sala perdida, las dos cápsulas rotas (la tripulación huye y la sala se
pierde), la vuelta al título desde el menú del mapa y los hermanos: Nico cuando cae Dante
(despierto o en su cápsula) y Dante cuando cae Nico, con el reproche al capitán; las dos
decisiones en pantalla (tres cápsulas y el ciclo cortado), Clara con la burbuja y el señuelo
desde el menú, y la partida sin Greta ni médica: una sola cápsula (la de Clara), la adrenalina sobre la cápsula y el ruido que viene de abajo. Como `nave.gd`, borra
al empezar y al terminar lo que Cimbel deja guardado: no hay que correr las dos a la vez.

```bash
godot --headless --path godot --script res://tests/cosecha.gd -- 12
```

Comprueba las reglas de la sala de agricultura, el capítulo 3 (1858 cosas: el mapa, la plaga
que muerde e infesta, los brotes, cosechar verde y maduro, quemar (cualquiera, y el fuego
que alcanza a los propios), las cajas y la antesala, el temblor, el perforador que cruza, la compuerta que se cierra, la
regla de cinco o menos, la despensa y las raciones, la rama del árbol, lo que pasa al
capítulo siguiente y que los diálogos estén en español neutro) y juega 12 partidas por caso
con un bot que cosecha de cuatro maneras. Con `-- 0` solo comprueba las reglas;
`ver=madura` muestra una partida, turno por turno; `parte=0/3`, `parte=1/3` y `parte=2/3`
reparten los casos para medirlos a la vez.

```bash
godot --headless --path godot --fixed-fps 60 --script res://tests/huerta.gd
```

Juega ese capítulo por la interfaz y comprueba 68 cosas: el título, la charla del puente, el
marcador, lo que aconseja Vera al tocarla, cosechar, pasar, tomar, cargar y soltar cajas, el umbral, quemar,
un cantero que se muerde y se infesta, guardar y continuar, el temblor, el perforador, la
pregunta antes de cerrar la compuerta con alguien adentro, la rama, la pantalla del final,
el paso al capítulo 4 con lo que Vera reparte, y la partida sin el capitán ni Greta. Borra lo
que Cimbel deja guardado, como `nave.gd`.

```bash
godot --headless --path godot --script res://tests/tunel.gd -- 20
```

Comprueba las reglas de la garganta, el capítulo 4 (548 cosas: quién va en el carro y quién
va por refuerzos, a quién despierta y que nadie que duerma aparezca solo, manejar, chocar y
aplastar, el túnel que se abre a medida que avanza el perforador, las grietas y la nave que se parte, la espuma, el paso a la sala, el cuerpo del perforador (siempre entero, sin nadie debajo y con la boca libre), la carnada y
cómo termina cada carrera, las columnas (y que no quede grieta si el choque lo mata), las tres casillas de la boca, lo que persigue al carro, los mosquitos, la furia, la
puerta de la bodega, la antesala que se abre al vacío cuando cede (la cuenta, la compuerta de servicio, quién queda adentro, detener la apertura, dónde se le pega entonces y la segunda puerta), limpiar la sala después de que cae, quién toma el equipo de la operadora si cae, las tres maneras de
terminar, lo que pasa al capítulo siguiente y que los diálogos estén en español neutro) y
juega 20 partidas por caso con un bot. Con `-- 0` solo comprueba las reglas; `parte=0/4` a
`parte=3/4` reparten los casos para medirlos a la vez, `con=` prueba otros números y `suben=`
otra gente en el carro.

```bash
godot --headless --path godot --fixed-fps 60 --script res://tests/garganta.gd
```

Juega ese capítulo por la interfaz y comprueba 105 cosas: el título, el borde del hoyo, la
comida, elegir quiénes suben, manejar el carro (con el botón, la tecla C y el ratón), soldar
desde el carro, la espuma (y girar la pared), la radio, el paso a la sala con los refuerzos, el señuelo con el
camino que va a hacer el perforador, el choque, la garganta a la vista, guardar y
continuar, los dos finales y lo que queda para la campaña. Con `-- entera` juega seis partidas
enteras con el bot de `tunel.gd` y compara en cada paso lo que muestra el tablero con lo que
dicen las reglas (`-- entera/0` a `-- entera/5`, una sola). Con `-- antesala/0` cede la puerta,
el capitán sale sin detener la apertura y la sala se abre con gente adentro; con `-- antesala/1`
la detiene, y se prueban los dos finales. Borra lo que Cimbel deja guardado, como `nave.gd`.

```bash
godot --headless --path godot --script res://tests/descanso.gd -- 30
```

Comprueba las reglas de la cubierta central, el capítulo 5 (4457 cosas: quién se sienta a
la mesa y quién se lleva la tarjeta, las compuertas a mano y desde la consola, las órdenes
de Greta y de Nico, el enjambre que no pasa una compuerta cerrada, las cajas (cargar,
pasar, dejar, lo que cuenta en el comedor), las conversaciones de la mesa y la lealtad que
dejan, la llegada al pasillo de servicio, lo que ve la consola, callar o avisar, la
tarjeta anulada, las terminales, la retirada, el juicio (dejarlo pasar, encerrarlo,
lanzarlo al espacio, y el capitán sin prestigio), lo que deja cada sala perdida, los
turnos del descanso, lo que pasa al capítulo siguiente y que los diálogos estén en español
neutro) y juega 30 partidas por caso con un bot: sin que nadie salga del comedor, yendo a
uno, dos o tres depósitos (cerrando los cortes de los pasillos, sin cerrar nada, y por el
medio del pasillo), con salas perdidas y con quien lleva la tarjeta yendo por los cuatro
registros. Con `-- 0` solo comprueba las reglas; `ver=despensa` muestra una partida, turno
por turno, de los casos que lleven esa palabra; `parte=0/3`, `parte=1/3` y `parte=2/3`
reparten los casos para medirlos a la vez; y `avisa` hace que Greta avise al capitán (si no,
calla).

```bash
godot --headless --path godot --fixed-fps 60 --script res://tests/mesa.gd
```

Juega la cubierta central por la interfaz y comprueba 166 cosas: los seis capítulos en el
título, la mesa de retrato a retrato, la comida que se reparte, los dos objetivos, la consola (tocándola y desde el menú
del mapa), las compuertas a mano y con un clic, cargar, pasar y dejar una caja, conversar
en la mesa, la llegada del turno 3, Greta que calla y Greta que avisa, la consola que
sigue la tarjeta, registrar una terminal, la retirada, la escena final, la pantalla del
final y lo que queda para la campaña, el juicio (al espacio y al calabozo), el capitán
sin prestigio con Nico en la consola y un mamparo trabado, el enjambre contra una
compuerta cerrada, y guardar y continuar. Borra al empezar y al terminar lo que Cimbel
deja guardado, como `nave.gd` y `relevo.gd`: no hay que correrlas a la vez.

```bash
godot --headless --path godot --script res://tests/casco.gd -- medir 14
```

Comprueba las reglas del casco, el capítulo 6 (5524 cosas: el mapa, las parejas y el que sale
sin cable, el empujón de cada golpe, lo que da el cable, salir despedido y que el compañero lo
sujete, el tirón que lo arrastra, recogerlo, perderse los dos, que nadie se vuelva a atar, la
zanja, la tercera grieta que se abre al cerrar la de babor, que el enjambre persiga y ataque siempre, que suban tantos como caen, que en un turno puedan soldar varios, sellar con espuma, las paredes de espuma, el nivel con que
llegan, los huecos de las salas perdidas, que no haya cuenta de turnos, quién le discute al
capitán, cuánto mueve cada respuesta, la antena, los cuerpos, quien sale preso, de qué lado queda
cada uno, lo que pasa al capítulo siguiente y que los diálogos estén en español neutro) y juega
14 partidas por caso con un bot. Sin `medir` solo comprueba las reglas; `ver="con todos"` muestra
una partida, `parte=0/2` reparte los casos y `legado=/ruta.json` juega con esa campaña.

```bash
godot --headless --path godot --fixed-fps 60 --script res://tests/exterior.gd
```

Juega ese capítulo por la interfaz y comprueba 85 cosas: el título, la comida, elegir las
parejas, lo que se ve al salir y en qué orden (el enjambre no se adelanta), hasta dónde deja ir el
cable, el pronóstico con el empujón, quien sale despedido (y no flota antes del golpe), arrastra al
otro y vuelve, los enemigos que ya actuaron en gris, los refuerzos que suben todos a la vez, la velocidad del turno enemigo, soldar, las tres respuestas del
capitán y a quién le cambian la confianza, la antena, el aviso de Vera, los dos finales, guardar
y continuar y lo que queda para la campaña. Con `-- entera` juega seis partidas enteras con el
bot de `casco.gd` y compara en cada paso el tablero con las reglas (`-- entera/0` a
`-- entera/5`, una sola). `tests/legado_casco.json` es la campaña con que arranca.

```bash
godot --headless --path godot --fixed-fps 60 --script res://tests/robot.gd
```

El mismo capítulo con uno solo, también por la interfaz (56 cosas): el robot que arma con el carro, que
nadie lo ataque, el menú de cada uno, salir despedido y que lo traiga con el cable, no llegar a
tiempo, recargar la espuma a su lado y lo que se dice. Con `-- entera` juega cuatro partidas enteras
(`-- entera/0` a `-- entera/3`, una sola), y con `-- leer` escribe el guion.

```bash
godot --headless --path godot --script res://tests/helada.gd -- medir 6
```

Comprueba las reglas del capítulo 7 (164 cosas): quiénes bajan, el hielo y el calor que se
acumula, las cunas y lo que se les cuenta, el gancho, las cargas, el escudo, las partes del mapa,
el montacargas, cómo termina y quienes seguían durmiendo. Con `medir` juega seis partidas por pareja con un bot
(`parte=0/7` reparte los casos; `ver=0` muestra una).

```bash
godot --headless --path godot --fixed-fps 60 --script res://tests/cubierta.gd
```

Juega ese capítulo por la interfaz (48 cosas): elegir a los dos que bajan, el hielo que se anuncia
antes de mover, encender y abrir una cuna, el gancho y su aviso, una carga, el montacargas y el final. Con
`-- entera` juega cuatro partidas enteras con el bot y compara en cada turno el tablero con las
reglas.

```bash
godot --headless --path godot --script res://tests/sacudida.gd
```

Comprueba las reglas del capítulo 8 (279 cosas): las salas y los pozos según qué haya quedado abajo, caminar por
las cuatro caras y doblar los rincones, las caídas y a quién le pegan, las agarraderas, las compuertas, lo que pesa
cada cosa, los racimos, el control de la gravedad, los mosquitos, con poca gente, el final y quién le da la mano a quién. Con `-- medir 16` juega dieciséis partidas
por caso con un bot, `tests/sacudida_bot.gd` (`parte=0/6` reparte los casos; `ver=0` muestra una).

```bash
godot --headless --path godot --fixed-fps 60 --script res://tests/vuelcos.gd
```

Juega ese capítulo por la interfaz (73 cosas): la mesa, la vista que gira y qué se toca en cada una, caminar por
una pared y volver al piso, el control de la gravedad, la compuerta, la descarga, adónde va a caer cada uno, el plano de la nave, lo que contesta el capitán, guardar y
continuar, y el final. Con `-- entera` juega partidas enteras con el bot y compara en cada turno el
tablero con las reglas. `tests/mando_sacudida.gd` lo juega con el mando (24 cosas).

```bash
godot --headless --path godot --script res://tests/motin.gd -- medir 6
```

Comprueba las reglas del capítulo 9 (222 cosas): quién va con quién según la respuesta, cada motivo,
los golpes entre tripulantes, quien queda en el suelo (y que no pegue más), a quién atrae el señuelo, cómo
va el otro bando a buscar a los suyos, el duelo de dos, las compuertas, el timón, la tarjeta,
el enjambre, qué se hace con quien perdió y quiénes entran en la bóveda. Con `medir` juega seis partidas por
caso, con los dos bandos manejados por la misma máquina (`parte=0/4` reparte los casos; `ver=0` muestra una).

```bash
godot --headless --path godot --fixed-fps 60 --script res://tests/bandos.gd
```

Juega ese capítulo por la interfaz (53 cosas): la mesa, la respuesta, elegir a quién seguir, las charlas al
cruzarse, cargar a alguien, rematar, el timón, la bóveda y lo que se mira adentro, guardar y continuar, y
los finales. Con `-- entera` juega diez partidas enteras (`entera/0` a `entera/9`, una sola).
`tests/mando_motin.gd` lo juega solo con el mando, bóveda incluida (20 cosas).

```bash
godot --headless --path godot --script res://tests/botiquin.gd
```

Comprueba que, si Noemí muere en el capítulo 1, Amparo tome su puesto (68 cosas): cuándo
despierta, cuánto cura antes y después de aprender el oficio, y cómo pasa por todos los capítulos.

```bash
godot --headless --path godot --fixed-fps 60 --script res://tests/solo.gd
```

Recorre el guion en sus dos extremos (34 cosas): la escena que abre la campaña, con los seis, y los
nueve capítulos con el capitán y nadie más. Con `-- leer` imprime lo que se dice en cada uno.

```bash
godot --headless --path godot --fixed-fps 60 --script res://tests/mando.gd
```

Juega solo con el mando, con eventos que entran por la ventana como los de uno de verdad, y
comprueba 148 cosas: en el título, elegir campaña y capítulo, la ayuda, los elencos, el plano de los logros (también arrastrando) y empezar;
pasar y saltar lo que se dice; el cursor (también dejando apretado y con la palanca), la
ficha de detalle, pasar de una a otra y recorrer sus datos; mover, el menú, atacar; girar (también con la palanca derecha), acercar y alejar la
cámara; el menú del mapa, una pregunta, el fin del turno, la pantalla final y quiénes suben
al carro. Después, lo mismo con mandos que no llegan ordenados (la cruceta como eje, los
gatillos de dos maneras) y la pantalla para configurarlos. También borra lo que Cimbel deja
guardado, y los mandos configurados.

```bash
godot --path godot --resolution 1280x800 --fixed-fps 60 --script res://tests/captura_nave.gd -- /ruta/de/salida
```

Juega el arranque del nivel por la interfaz y guarda capturas: el título con las campañas,
el primer turno, la sala desde los cuatro ángulos, la ficha con el icono del arma, el aviso
de la primera racha (el diálogo y los anclajes con su haz de luz), la racha que saca a
alguien por la abertura y su última línea. `tests/vista_nave.gd` saca vistas de la sala
vacía, para mirar el mapa. `tests/captura_relevo.gd` hace lo mismo con la sala de relevo:
la charla del pasillo, la llegada con luz, el apagón, los giros de cámara, las fichas, la
vista de detalle, curar con confirmación, el zoom de combate con la barra de experiencia,
el registro que revienta, el relevo, las cápsulas que se abren, el final y la sala perdida
(con `movil` al final, solo las pantallas de interfaz, para una ventana angosta).
`tests/captura_ficha.gd` saca la ficha de detalle de cada tripulante del capítulo que se pida
(0 a 4, y después, si se quiere, los ids) y, en el 0, el título como se ve con un mando, los
logros y la pantalla para configurar el mando.
`tests/captura_apoyo.gd` saca las de las decisiones del deshielo y el apoyo de Clara: los
dos paneles, la tarima con tres cápsulas, la burbuja, el señuelo y su ficha.
`tests/captura_cosecha.gd` saca las del capítulo 3: la charla, la sala desde los cuatro
ángulos, el consejo de Vera, cosechar, el fuego, el perforador que cruza y el final (con `a` o
`b` al final, solo una de las dos mitades). `tests/captura_tunel.gd` saca las del 4: el
borde del hoyo, quiénes suben, el túnel, manejar, la espuma, la radio (`a`; con `c`, solo cómo va abriendo el túnel), y la sala grande,
la carnada, el choque, la garganta a la vista y el final (`b`). `tests/captura_mesa.gd` saca las del capítulo 5: la mesa, la cubierta con su marcador, la
consola, una caja en brazos, una conversación, el pasillo de servicio, lo que decide
Greta, una terminal, el juicio y los dos finales. `tests/vista_descanso.gd` saca vistas
de la cubierta vacía. `tests/captura_casco.gd` saca las del capítulo 6: lo que se ve al salir,
las parejas, el casco, los cables, quien flota, las respuestas y el final (con letras al final,
solo esas), y `tests/captura_robot.gd`, las de quien sale solo con el robot. `tests/captura_helada.gd`, las del 7, `tests/captura_sacudida.gd`, las del 8, y
`tests/captura_motin.gd`, las del 9 y la bóveda (con `j`, jugado desde la mesa hasta la baliza; con `m`, el otro bando que lleva a un caído a una sala; con
`n`, el duelo de Quiroga e Ibarra, el aviso de «Némesis» y la pantalla de logros).

```bash
godot --headless --path godot --fixed-fps 60 --script res://tests/oficio.gd
```

Comprueba los relevos y los logros (1079 cosas), primero las reglas y después la interfaz: a
Vera, que toma el proyector si Clara murió antes, en la cosecha o en pleno descanso (y no si
sigue dormida), lo que alcanza antes y después de aprender el oficio, lo que pasa de un
capítulo al otro, y que si cae no hable más; y los logros «Nuevo oficio», «Cosecha
completa» y «De un solo choque»; que en el plano del título los que faltan digan «Sin descubrir» hasta pasar
la campaña, y después solo el nombre y una pista, y los conseguidos, cuándo, dónde y con quiénes; lo que dice la pantalla
del final y lo que queda guardado. Borra lo que Cimbel deja guardado, como `nave.gd`, y también los logros.

```bash
godot --headless --path godot --fixed-fps 60 --script res://tests/logros.gd
```

Recorre el camino de «Mente fría» del primer capítulo al sexto (y lo que lo arruina), el de «Némesis» del
octavo al noveno, y comprueba
el aviso de arriba a la derecha: que salga una sola vez, con el sonido que le toca por su
dificultad, que el panel de objetivos le haga lugar y vuelva, que dos seguidos esperen su turno, y que los que
piden una campaña de corrido no salten empezando por el medio.

```bash
godot --headless --path godot --script res://tests/desafios.gd
```

Comprueba qué consigue cada logro y qué no (201 cosas): los de pasar cada capítulo, los de un solo capítulo
que se cuentan jugando y los de toda la campaña, estos con campañas enteras hechas por las reglas. También,
que las pistas sean cortas, y que cada logro tenga su insignia y su lugar en el plano, sin tocar a otro.

```bash
godot --headless --path godot --fixed-fps 60 --script res://tests/elencos.gd
```

Comprueba los elencos guardados (225 cosas): con quiénes arranca cada capítulo según de dónde
venga el elenco, quién se suma y quién no vuelve, lo que recuerdan al despertar y, por la
interfaz, guardarlo, usarlo, soltarlo, seguir de un capítulo al otro y borrarlo sin que cambie la
campaña. También, empezar la historia de nuevo sin perderlos, y que el título entre entero, con sus
botones, desde un teléfono hasta una ventana de escritorio.

```bash
godot --headless --path godot --script res://tests/lealtad.gd
```

Comprueba la lealtad al capitán (73 cosas): dónde empieza cada uno, qué la mueve, los topes, el historial con
sus motivos, cuándo termina antes el turno franco, lo
que pasa de un capítulo al otro, las partidas guardadas de antes y cómo queda la tripulación
con un capitán que hizo todo bien y con uno que perdió salas y gente.

```bash
xvfb-run -a godot --path godot --rendering-driver opengl3 --resolution 1280x800 --fixed-fps 60 --script res://tests/mano.gd
```

Con el ratón, lleva cada pieza por casillas a las que puede ir, la pasa por casillas a las
que no y vuelve: comprueba que la pieza en la mano siga siempre al cursor y que, al
soltarla, quede en la casilla sobre la que flotaba (78 cosas, en los cinco capítulos de
Cimbel). Necesita una ventana de verdad: con `--headless` el ratón no le llega al juego.

## Notas

- El proyecto usa el renderizador **Compatibilidad** (OpenGL), que anda en casi cualquier
  máquina y es el que se probó. Los materiales trabajan los colores tal como están
  pintados; con otro renderizador `tablero.gd` activa la conversión que hace falta, pero
  eso no está probado.
- El arte del tablero (todo `art/` menos los retratos) se importa como **Image**, no como textura
  (`importer="image"` en su `.import`; `tools/godot/arte.mjs` lo deja así en lo nuevo). El juego
  viaja con el `.webp` tal cual, que pesa la mitad, y sube a la placa solo las piezas del capítulo
  que se juega (`tablero.gd`: `imagen`, `textura3d`, `pieza_de`).
- **Nada que se dibuje en cada cuadro puede armar polígonos.** Cada `draw_colored_polygon`,
  `draw_polyline` o `draw_circle` crea y borra mallas en la placa, y en el navegador eso llena la
  memoria de la pestaña hasta que se cierra. Los iconos de arma y los globos de charla se pintan
  una vez en una lámina y se estampan (`src/render/sellos.gd`); lo que no puede ir en la lámina
  usa `draw_primitive`, `draw_rect` o `draw_style_box`.
- Las medidas, los tiempos y las fórmulas de las animaciones son los de
  `src/render/renderer.js`: si se ajusta algo en un lado, conviene copiarlo en el otro
  mientras existan las dos versiones.
