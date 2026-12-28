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
| Greta | Ingeniera: la que sella aberturas | Soplete de plasma |
| Maidana | Artillero | Lanza de abordaje: atraviesa dos casillas en línea |
| Nico | Grumete: el más flojo al empezar y el que más crece. Si Greta cae, la releva | Espada (el único) |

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
- **Si Greta cae**, Nico deja la espada y toma su soplete: pasa a ingeniero de relevo.
  Sella igual, pero le lleva el doble de pasadas (dos las aberturas chicas, cuatro la del
  fondo). Se pierde así la única espada del grupo, que además es quien más iba a crecer. Si
  cae también Nico, ya no queda quien selle: hay que retirarse.
- **La racha.** La sala está perdiendo presión. Cada tres turnos, al final del turno, el
  aire sale de golpe. A quien no esté sobre un **anclaje** (las placas del piso, que
  sujetan las botas magnéticas) lo arrastra cuatro casillas hacia la abertura más cercana.
  A quien esté en la **zona de succión** (a dos casillas de una abertura), o el arrastre
  lo meta en ella, lo saca de la nave en esa misma racha. En la práctica, casi toda la sala
  es mortal fuera de un anclaje. Al enjambre no lo mueve. Los anclajes son pocos y están
  separados: la tripulación no puede pasar la racha amontonada.
- **El casco cede.** Si la abertura del fondo sigue abierta al empezar el turno 20, se
  ensancha: pasa a ser un solo boquete de tres casillas (las dos nuevas llevan una pasada
  cada una). Ese boquete tira más fuerte y desde más lejos (arrastra seis casillas y saca
  de la nave a quien quede a tres o menos, contra cuatro y dos de las demás), por cada
  casilla nueva entra un perforador, y el tope de enjambre en la sala sube de nueve a
  dieciséis. El marcador lo avisa cuatro turnos antes. Todavía se puede sellar, pero a esa
  altura suele convenir retirarse: es para que nadie se quede en la sala cazando sin fin.
- **El aviso.** En el turno en que va a soplar se encienden los anclajes, y nada más: lo
  peligroso es toda la sala, no unas casillas sueltas. La primera vez, Greta y el capitán
  lo explican y de cada anclaje sale un haz de luz; si alguno de los dos ya cayó, el aviso
  lo da quien quede, con sus propias líneas. Hasta ese aviso la interfaz no nombra la
  racha; después, el objetivo de arriba a la derecha cuenta cuánto falta. El menú de cada pieza dice qué le
  haría la racha donde está parada, y avisa también cuando solo la salva que un compañero
  esté en el camino (si ese compañero se corre, sale de la nave).
- **Alturas.** La sala tiene tres niveles (foso, repisa y pasarelas), unidos por
  escaleras. Cuerpo a cuerpo solo se golpea a la misma altura o a un escalón; la pistola no
  tiene ese límite.
- **La lanza de abordaje** golpea a las dos casillas que tiene delante: de lleno a la
  primera y la mitad a la segunda, sea quien sea. Con un aliado en el medio, lo hiere.

El enjambre: **cortadores**, rápidos y frágiles, que van a buscar a la tripulación, y un
**perforador**, grande y lento, que cuida la abertura del fondo.

### Dificultad medida

Con el bot de `godot/tests/popa.gd` (avanza en grupo, rota la punta, retira a los heridos
hacia sus compañeros y la médica, y el turno de racha busca anclaje sin contar con que un
compañero la frene; no planea más de un turno), en 200 partidas:

| | |
|---|---|
| Sala asegurada | 85% |
| Retirada | 12% |
| Derrota | 3% |
| Turno medio de la victoria | 17 |
| Bajas por partida | 0,99 |

Quién cae: Nico 33%, Greta 20%, Noemí 15%, Quiroga 12%, Maidana 11%, Ibarra 10%. Nico
empieza siendo el más flojo del grupo (15 PV, defensa 2) y es el que más cae. De cada diez
bajas, casi cinco son del enjambre, cuatro del perforador y una de la racha.

Con la racha de antes (arrastraba dos casillas y solo sacaba de la nave a quien ya estaba
junto a una abertura) y Nico más fuerte, el mismo bot aseguraba la sala el 95% de las veces
con 0,30 bajas: la sala quedó bastante más dura. El turno 20, cuando el casco cede, casi
nunca llega con un bot que va derecho a sellar: es un castigo para quien se queda.

Lo que más pesa es avanzar juntos. Un bot que manda a cada pieza por su cuenta, siempre en
el mismo orden, pierde 1,1 tripulantes por partida, y casi siempre al que mueve primero:
llega solo a la abertura, que es por donde entra el enjambre nuevo, con el compañero más
cercano a ocho casillas.

Las reglas están en `godot/src/core/game.gd` (todo lo que es de la nave cuelga de claves
que solo tiene este capítulo, así que Lastre no cambia) y se prueban con
`godot/tests/popa.gd`, que además juega partidas enteras con un bot para medir la
dificultad.
