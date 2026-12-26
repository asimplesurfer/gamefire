# Capítulo 1: La Poda

Borrador 1. Vista interactiva del mapa: [mapa-capitulo-1.html](mapa-capitulo-1.html)
(se abre en cualquier navegador).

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
 1   wwo.......###....
 2   wwo.........D....    <- puerta del fondo (3)
 3   ww#.aa.aa.###....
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
24   ###.......###....
25   ###.......###....
26   ###...C...###U...
27   ###.ccPcc.###mmmm
28   ###..c.c..###mmmm
29   ###.......###....
30   ###.......###....    <- agrietado: cae al final del turno 1
31   ###.......###....    <- agrietado: cae al final del turno 1
```

| Terreno | | Unidades | |
|---|---|---|---|
| `.` | calle | `@` | Lena |
| `w` | pasarela elevada | `C` `P` `U` | Cayo, Pía, Urraca |
| `e` | salida de Lena | `c` | civil, débil (6) |
| `E` | salida de la celda | `m` | miliciano, fuerte (8) |
| `L` | palanca del acueducto | `l` | lancero con escudo (10) |
| `o` | aliviadero: por ahí entra el agua | `a` | arquero (4 tras la línea, 4 en galerías) |
| `D` | puerta cerrada | | |
| `s` | aspillera: se dispara a través, no se pasa | | |
| `g` | galería de arqueros | | |
| `#` | muro o edificio | | |

## Tres carriles

**Pasarela del acueducto (columnas 0 y 1).** Lena, sola. Está elevada y aislada del resto:
nadie sube y nadie baja. La salida le queda a 8 casillas hacia arriba; la palanca, a 13
hacia abajo, del lado que se está cayendo. Solo ella puede accionarla, porque la casa de
compuertas se abre con llave del Consejo.

**Avenida (columnas 3 a 9).** Cayo, Pía y 6 civiles débiles. Son 20 casillas de carrera
bajo las flechas de las galerías A y B hasta el control: un paso de 5 casillas de ancho con
dos filas de lanceros y 4 arqueros detrás. Desde la avenida no se puede alcanzar a los
arqueros de las galerías.

**Callejón de servicio (columnas 13 a 16).** Urraca y 8 milicianos. Urraca abre tres
puertas: galería B, galería A y la puerta del fondo, que deja a la milicia a espaldas de la
línea, entre los defensores y la salida. El orden es decisión del jugador: limpiar las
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
línea, y corre calle abajo. Saca de formación a 8 de los 14 defensores del control, derriba
a 5 y deja un hueco de tres casillas a la izquierda del paso. Después Lena tiene que
desandar 21 casillas hasta la salida (5 turnos).

**Si huye.** Sale por arriba en 2 turnos y el capítulo sigue sin ella. La línea queda
intacta. Para romperla hay que limpiar las galerías, abrir la puerta del fondo y atacar por
la espalda mientras el suelo se acaba. Se puede, pero cuesta vecinos.

**Consecuencia.** Si ayudó, la Amarra confía en ella desde el principio. Si huyó, llega al
capítulo 2 sola y señalada: la vieron mirar e irse.

## Preguntas abiertas

1. ¿Quién mueve a los 14 vecinos: el jugador, o la IA como unidades aliadas?
2. Pía no está en la condición de victoria. ¿Su caída es derrota, cambia la historia o no
   pasa nada?
3. Ritmo del derrumbe. Dos filas por turno dan unos 12 turnos antes de que caiga el
   control. Otra opción es que la Guardia se retire y cierre la puerta en un turno fijo.
4. ¿El agua también frena a los aliados al cruzar las casillas inundadas?
5. ¿Cuadrícula cuadrada, como está, o hexagonal, a tono con las celdas del mundo?
