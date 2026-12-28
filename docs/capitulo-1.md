# Capítulo 1: La Poda

Ya es jugable: ver [cómo abrirlo](../README.md#jugar). El boceto inicial del mapa quedó en
[mapa-capitulo-1.html](mapa-capitulo-1.html).

## Situación

El Consejo suelta la Celda de los Aljibes con su gente adentro. La Guardia cierra la única
salida con una línea de lanceros. Cayo y los vecinos tienen que romperla y cruzar antes de
que el suelo se desprenda. Lena, cartógrafa del Consejo, queda atrapada en la pasarela del
acueducto y lo ve todo desde arriba.

## Objetivo

- **Victoria:** Cayo y Lena salen de la celda, y con ellos al menos 6 de los 14 vecinos
  (civiles o milicianos).
- **Derrota:** cae Cayo, cae Lena o quedan menos de 6 vecinos con vida.

## Mapa

17 columnas por 32 filas. La fila 0 está arriba (la salida) y la 31 abajo (el borde que
cae).

```
     0         1
     01234567890123456
 0   ee###EEE#########
 1   wwo.........D....    <- patio del control: la puerta del fondo da acá
 2   wwo.........D....    <- puerta del fondo (3): tres casillas que se abren juntas
 3   ww#.aa.aa...D....
 4   ww##.....####....
 5   ww##lllll####....    <- control: segunda fila de lanceros
 6   ww##lllll####....    <- control: primera fila de lanceros
 7   ww##.....####....
 8   @w#.......###....    <- Lena
 9   ww#.......###....
10   ww#.......sg#....
11   ww#.......sa#....
12   ww#.......saD....    <- puerta de la galería A (2)
13   ww#.......sg#....
14   ww#.......###....
15   ww#.......###....
16   ww#.......###....
17   ww#.......###....
18   ww#.......sg#....
19   ww#.......sa#....
20   ww#.......saD....    <- puerta de la galería B (1)
21   wL#.......sg#....    <- palanca
22   ###.......###....
23   ###.......###....
24   ###.....c.###..m.
25   ###c......###....
26   ###...C...###U..m
27   ###...P..c###....
28   ###..c....###.m..
29   ###.c..c..###m...
30   ###.......###....    <- agrietado: cae al final del turno 1
31   ###.......###....    <- agrietado: cae al final del turno 1
```

| Terreno | | Unidades | |
|---|---|---|---|
| `.` | cubierta de la avenida | `@` | Lena |
| `w` | pasarela elevada | `C` `P` `U` | Cayo, Pía, Urraca |
| `e` | salida de Lena | `c` | civil, débil (6) |
| `E` | salida de la celda | `m` | miliciano, fuerte (4) |
| `L` | palanca del acueducto | `l` | lancero con escudo (10) |
| `o` | aliviadero: por ahí entra el agua | `a` | arquero de arco corto (4 tras la línea) o arquero de galería, de arco largo (4) |
| `D` | puerta cerrada | | |
| `s` | aspillera: se dispara a través, no se pasa | | |
| `g` | galería de arqueros | | |
| `#` | edificio: contenedores apilados, o la chapa blindada de un puesto | | |

En el archivo del mapa hay además montones de chatarra (casilla `c`), que cuentan como un
edificio bajo, y el callejón va en chapa estriada (`p`).

## Cómo se ve

La ciudad es una nave y La Poda pasa en un distrito pobre del Borde. Todo el mapa es de
ese distrito, sin zonas limpias, y el fondo es liso y oscuro: no hay nada alrededor que
compita con el tablero.

La paleta es corta a propósito, para que lo primero que se vea sean las figuras:

| Qué | Color |
|---|---|
| Lo que se pisa: avenida, callejón (más oscuro), pasarela (más clara) | un solo gris azulado |
| Lo de los vecinos: contenedores y chatarra | una sola familia de óxido, en tres tonos |
| Los puestos de guardia | acero azul con una franja clara |
| El acueducto | cobre y latón |
| Lo que importa al jugar | rojo en la palanca y las válvulas, verde en las salidas |

- **Piso:** planchas de casco remachadas, con algún remiendo del mismo metal, rejillas y
  manchas. Una línea clara gastada marca el borde de la calle contra los edificios.
- **Edificios:** contenedores de chapa acanalada de alturas distintas, con alguna ventana
  con luz, toldos, puertas y bajantes. En los techos: lonas, escotillas, extractores,
  tanques y chimeneas que largan vapor.
- **Maquinaria:** el acueducto es un caño maestro de cobre con bridas de latón y volantes
  rojos sobre un zócalo de hierro con relojes de presión.
- Más allá de la salida sigue un puente de servicio.

Los colores de cada cosa están en `MAPA`, en `src/render/tiles.js`.

**Las piezas.** Las unidades son piezas de madera pintada, al estilo del ajedrez: un busto
facetado sobre una peana torneada con un aro, todo del mismo taco, con la veta a la vista
debajo de la pintura. Lena (`tools/tallas/lena.py`) y Cayo (`tools/tallas/cayo.py`) tienen
su propio script; el resto del elenco sale de `tools/tallas/elenco.py`, con las partes
compartidas en `tools/tallas/figura.py`. Cada pieza es un objeto 3D de verdad: se la ve de
frente, de costado o de espaldas según hacia dónde mire y desde dónde mire la cámara.

La peana dice de qué lado juega cada una: nogal con aro dorado las del jugador, pino claro
los vecinos y la milicia, ébano con aro de acero la Guardia. En el suelo, bajo la peana,
la pieza lleva además un anillo fino y brillante del color de su bando.

Una pieza no dibuja su recorrido con una flecha: se la lleva en la mano. Al elegirla se
levanta, flota sobre la casilla que se señala (sigue al cursor con un resorte y se inclina
hacia donde va, más cuanto más rápido), y al confirmar cae con un rebote corto. Si se
cancela, vuelve a su casilla.

## Tres carriles

**Pasarela del acueducto (columnas 0 y 1).** Lena, sola. Está elevada y aislada del resto:
nadie sube y nadie baja. La salida le queda a 8 casillas hacia arriba; la palanca, a 13
hacia abajo, del lado que se está cayendo. Solo ella puede accionarla, porque la casa de
compuertas se abre con llave del Consejo.

**Avenida (columnas 3 a 9).** Cayo, Pía y 6 civiles débiles. Son 20 casillas de carrera
bajo los arcos largos de las galerías A y B hasta el control: un paso de 5 casillas de ancho
con dos filas de lanceros y 4 arqueros detrás. Desde la avenida no se puede alcanzar a los
arqueros de las galerías.

**Callejón de servicio (columnas 13 a 16).** Urraca y 4 milicianos. Urraca abre tres
puertas: galería B, galería A y la puerta del fondo, que da a un patio a espaldas de la
línea, entre los defensores y la salida. La del fondo es un portón de tres casillas: se
abre entero desde cualquiera de ellas (las casillas de puerta pegadas son una sola puerta).

Los vecinos y la milicia no arrancan formados: están desperdigados por la avenida y el
callejón, como gente que ya venía corriendo. El orden es decisión del jugador: limpiar las
galerías protege a los civiles, ir directo al fondo llega antes a la línea.

## El derrumbe

Al final de cada turno se sueltan las filas de más abajo, con todo lo que tengan encima.
Con el ritmo provisional de 2 filas por turno:

| Cae al final del turno | Filas | Qué se pierde |
|---|---|---|
| 1 | 30 y 31 | |
| 2 | 28 y 29 | La zona de salida de los vecinos |
| 6 | 20 y 21 | La palanca y la puerta de la galería B |
| 10 | 12 y 13 | La puerta de la galería A |
| 13 | 6 y 7 | La primera fila del control |
| 16 | 0 y 1 | La salida |

## La decisión de Lena

Se toma moviéndola, sin menú. En cuanto cruza la salida, queda tomada.

**Si tira de la palanca.** Baja hasta la casa de compuertas (3 turnos con movimiento 5) y
vuelca el acueducto sobre la avenida. El agua entra por los aliviaderos, detrás de la
línea, y corre calle abajo. Arrastra a 8 de los 14 defensores del control (6 lanceros y 2
arqueros): quedan dos turnos en el suelo, pierden el escudo y 6 PV, y cuando se levantan
vuelven a su puesto. A la izquierda del paso queda un hueco de tres casillas. Durante dos
turnos el agua moja las cuerdas de los arcos y frena a quien cruce la parte honda. Después
Lena tiene que desandar 20 casillas hasta la salida (4 turnos).

**Si huye.** Sale por arriba en 2 turnos y el capítulo sigue sin ella. La línea queda
intacta. Para romperla hay que limpiar las galerías, abrir la puerta del fondo y atacar por
la espalda mientras el suelo se acaba. Se puede, pero cuesta vecinos.

**Consecuencia.** Si ayudó, la Amarra confía en ella desde el principio. Si huyó, llega al
capítulo 2 sola y señalada: la vieron mirar e irse.

## Reglas del prototipo

Lo que quedó decidido al programarlo. Todo se puede cambiar: las clases y las armas están
en `src/data/classes.js`, el mapa en `src/data/chapter1.map.js` (lo escribe el editor) y
los diálogos en `src/data/chapter1.js`.

- **Los 14 vecinos los mueve el juego.** Los civiles siguen a Cayo sin adelantarlo, esquivan
  las casillas a tiro y escapan en cuanto alcanzan la salida. Los milicianos atacan a la
  Guardia que tengan a mano, siguen a Urraca cuando no hay camino y se van cuando ya no
  queda con quién pelear o se acaba el tiempo.
- **El jugador mueve a cuatro:** Cayo (sable), Pía (cura 10 PV), Urraca (daga, abre
  puertas) y Lena (no combate).
- **Muro de escudos.** Cada lancero suma +2 de defensa por lancero pegado (máximo +4)
  contra ataques de frente, y la mitad por el costado o la espalda. Un lancero que se queda
  solo rompe filas y sale a buscar pelea.
- **Triángulo de armas:** espada gana a hacha, hacha a lanza, lanza a espada (±1 de daño,
  ±15 de acierto). Con 4 de velocidad de ventaja se golpea dos veces.
- **Arqueros de la línea:** arco corto, que solo alcanza a 2 casillas justas. Detrás de
  las dos filas de lanceros no llegan a quien ataca la línea de frente: tiran cuando la
  línea se abre o cuando alguien les llega por la espalda.
- **Arqueros de galería:** no se mueven y tiran con arco largo por las aspilleras, de 2 a
  8 casillas, con poca puntería. Solo se los alcanza entrando a la galería.
- **Alturas.** Cada casilla tiene una altura: la calle 0, la galería 0,4, la escalera 0,5,
  la pasarela 1 y los edificios más. Una figura no pasa de una casilla a otra si hay más
  de 0,6 de diferencia: a la pasarela se sube solo por una escalera. Por eso Lena está
  aislada arriba.
- **Hacia dónde mira cada unidad.** Cada una queda mirando hacia donde dio el último paso,
  o hacia quien atacó, curó o le contestó el golpe. Por ahora es solo visual (se nota en
  las piezas 3D) y no cambia el combate.
- **Pía** no está en la condición de victoria: si cae, la partida sigue.
- **Derrumbe:** 2 filas por turno, 16 turnos hasta que cae la salida.
- **Cuadrícula cuadrada.**

## Dificultad medida

`npm run sim` hace que un bot juegue cientos de partidas con cuatro estrategias. Con las
reglas de arriba (300 partidas cada una):

| Lena | Urraca | Victorias | Vecinos a salvo |
|---|---|---|---|
| tira de la palanca | abre las tres puertas | 97% | 6,3 |
| tira de la palanca | va directo a la puerta del fondo | 83% | 5,1 |
| huye | abre las tres puertas | 1% | 1,7 |
| huye | va directo a la puerta del fondo | 1% | 1,8 |

Con la milicia en la mitad (4 en vez de 8) el capítulo depende de Lena: con la palanca el
bot gana casi igual que antes, pero sin ella ya no rompe la línea (antes ganaba entre 45%
y 82% de las veces) y los civiles no pasan. Hacen falta 6 vecinos de 10. Si se quiere que
huir siga siendo un camino posible, las perillas son `npcNeeded` y la cantidad de
milicianos en `src/data/chapter1.map.js`.

## Editor de mapas

En la pantalla de título, **Editor de mapas** abre el mapa del capítulo visto desde
arriba. Se pueden pintar casillas, poner, mover y sacar figuras (con su nombre y su
conducta), marcar las zonas de agua y el arrastre de cada columna, agregar o quitar filas
y columnas, y cambiar cuántas filas caen por turno y cuántos vecinos hay que salvar. La
pestaña **Revisar** avisa si falta algo para que el mapa se pueda jugar.

- **Probar** guarda el mapa en el navegador y arranca el capítulo con él.
- **Guardar** lo deja en ese navegador: el juego lo usa desde ahí en adelante.
- **Exportar** da el mapa como texto. Para dejarlo fijo en el juego hay que reemplazar con
  ese texto el archivo `src/data/chapter1.map.js`.
- **Restaurar original** vuelve al mapa del repositorio.

## Preguntas abiertas

1. ¿La caída de Pía debería ser derrota, o cambiar algo en el capítulo 2?
2. ¿Conviene que el jugador pueda dar órdenes generales a los vecinos (avanzar, esperar)?
3. ¿La dificultad sin Lena está bien así, o tiene que ser todavía más dura?
