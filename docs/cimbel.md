# Cimbel

La segunda campaña del juego. Lastre pasa en una ciudad flotante; esta, en una nave.

Un cimbel es el ave viva que se ata para atraer a otras y cazarlas. El título no se
explica en el juego: se entiende cuando se sabe qué lleva la nave.

## Premisa

La *Buena Fe* cruza el vacío con la bodega sellada y una orden: entregar su carga en una
colonia del borde. Un enjambre la sigue y la aborda. Solo el capitán sabe que la colonia no
existe: la nave es un señuelo, y lo que lleva en la bodega es una baliza que el enjambre no
puede ignorar.

El segundo al mando propone otra cosa: desviarse a un planeta cercano del que no se sabe
nada (ni si hay aire), porque le parece mejor que seguir en el espacio sin nada asegurado y
sin nadie que se preocupe por ellos. De ahí sale el motín.

- No hay bando bueno ni malo, y hasta el punto de quiebre el jugador maneja a toda la
  tripulación.
- Solo los dos líderes tienen el bando fijo. El resto puede terminar en cualquiera de los
  dos, según sus intereses: la médica quiere conservar la mayor cantidad de vidas; la
  ingeniera quiere salvar la nave y salvarse ella, y se suma al plan que vea con más
  posibilidades.
- Cualquiera puede morir y la historia sigue. Si no queda oposición, no hay motín.

## Elenco

Once tripulantes; seis están despiertos al empezar y el resto va despertando.

| Quién | Qué hace | Arma |
|---|---|---|
| Quiroga | Capitán | Lanza láser |
| Ibarra | Segundo al mando | Lanza láser |
| Noemí | Médica | Pistola láser (dispara sin que importe el desnivel) |
| Greta | Ingeniera: la única que sella aberturas | Soplete de plasma |
| Maidana | Artillero | Lanza de abordaje: atraviesa dos casillas en línea |
| Nico | Grumete | Espada |

Dormidos todavía: Robles, Dante, Clara, Vera y Duarte.

## Nivel 1: La sala de popa

Un estruendo en la popa. La tripulación abre la puerta: el enjambre perforó el casco en
cuatro puntos y ya está adentro.

**Se gana** cuando las cuatro aberturas están selladas y no queda enjambre en la sala.
**Retirarse** también es una salida: las flechas del pasillo, detrás de la tripulación,
sacan a cada pieza del mapa. Cuando ya no queda nadie adentro, la sala se da por perdida y
el capitán pierde prestigio para el resto de la partida.

- **Aberturas.** Mientras una siga abierta, cada dos turnos entra por ella un cortador
  (hasta nueve bichos en la sala). Greta las sella desde la casilla de al lado; la del
  fondo lleva dos pasadas.
- **Si Greta cae**, nadie más puede sellar en este nivel: hay que retirarse.
- **La racha.** La sala está perdiendo presión. Cada tres turnos, al final del turno, el
  aire sale de golpe. A quien no esté sobre un **anclaje** (las placas del piso, que
  sujetan las botas magnéticas) lo arrastra dos casillas hacia la abertura más cercana. A
  quien esté en la **zona de succión**, las casillas pegadas a una abertura, lo saca de la
  nave. Al enjambre no lo mueve. Los anclajes son pocos y están separados: la tripulación
  no puede pasar la racha amontonada.
- **El aviso.** En el turno en que va a soplar se encienden los anclajes, y nada más: lo
  peligroso es toda la sala, no unas casillas sueltas. La primera vez, Greta y el capitán
  lo explican y de cada anclaje sale un haz de luz. El menú de cada pieza dice qué le
  haría la racha donde está parada.
- **Alturas.** La sala tiene tres niveles (foso, repisa y pasarelas), unidos por
  escaleras. Cuerpo a cuerpo solo se golpea a la misma altura o a un escalón; la pistola no
  tiene ese límite.
- **La lanza de abordaje** golpea a las dos casillas que tiene delante: de lleno a la
  primera y la mitad a la segunda, sea quien sea. Con un aliado en el medio, lo hiere.

El enjambre: **cortadores**, rápidos y frágiles, que van a buscar a la tripulación, y un
**perforador**, grande y lento, que cuida la abertura del fondo.

### Dificultad medida

Con el bot de `godot/tests/popa.gd` (avanza en grupo, rota la punta, retira a los heridos
hacia sus compañeros y la médica; no planea más de un turno), en 200 partidas:

| | |
|---|---|
| Sala asegurada | 95% |
| Retirada | 5% |
| Derrota | 0% |
| Turno medio de la victoria | 14 |
| Bajas por partida | 0,30 |

Quién cae: Nico 12%, Greta 5%, Ibarra 4%, Maidana 4%, Noemí 3%, Quiroga 2%. Nico es el más
frágil del grupo (18 PV, defensa 3) y es el que más cae.

Lo que más pesa es avanzar juntos. Un bot que manda a cada pieza por su cuenta, siempre en
el mismo orden, pierde 1,1 tripulantes por partida, y casi siempre al que mueve primero:
llega solo a la abertura, que es por donde entra el enjambre nuevo, con el compañero más
cercano a ocho casillas.

Las reglas están en `godot/src/core/game.gd` (todo lo que es de la nave cuelga de claves
que solo tiene este capítulo, así que Lastre no cambia) y se prueban con
`godot/tests/popa.gd`, que además juega partidas enteras con un bot para medir la
dificultad.
