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
| Nico | Grumete: el más flojo al empezar (fuerza 2) y el que más crece. Si Greta cae, la releva | Espada (el único) |

Los dos primeros en despertar, en el nivel 2 (si su cápsula llega entera):

| Quién | Qué hace | Arma |
|---|---|---|
| Robles | Teniente de infantería. Obedece al puesto, no a la persona | Fusil de pulso (alcance 2 a 3; de cerca no sirve) |
| Dante | Infante, hermano mayor de Nico. Quiere a Nico vivo | Maza de asalto |

Siguen dormidos: Clara, Vera y Duarte, en las cunas frías de la sala de relevo.

Cada tripulante tiene su cargo, dos líneas de historia y lo último que dice si cae, en
`src/data/elenco.js`. La historia se lee en la **vista de detalle** (la tecla F, o el botón
de la mini ficha): la cámara se acerca a la cara de la pieza, que gira a mirar, y al lado
aparecen su retrato, su cargo, su historia, su arma y sus números. Lo último que dice se
oye cuando cae, sea en combate o porque la racha lo sacó de la nave.

### Los hermanos, y la lealtad al capitán

Solo los dos jefes tienen bando fijo; la lealtad del resto se va decidiendo por lo que
pasa en la campaña. La primera regla es la de Nico y Dante: **la lealtad de cada uno al
capitán depende de que el otro siga vivo.**

- Si **Dante muere** (despierto, o en su cápsula sin llegar a despertar) y Nico está en la
  sala, Nico reacciona y se lo reprocha al capitán. Desde ahí el capitán no cuenta con Nico.
- Si **Nico muere**, lo mismo al revés: Dante, si ya despertó, le contesta su última línea
  y se lo reprocha al capitán. Si Nico cayó antes de que Dante despertara (en la sala de
  popa, por ejemplo), Dante se entera al despertar y pide cuentas en la escena final.
- Sin el capitán en la sala no hay reproche, pero la lealtad se pierde igual.

La campaña lo guarda de capítulo en capítulo (`lealtad`, un número por tripulante: 0 si
nada la tocó, −1 por la muerte del hermano), para que el capítulo del motín lo lea. La
pantalla del final lo anota la primera vez que ocurre. Quién reacciona por quién, qué
dice y cuánto pesa está en `src/data/elenco.js` (`duelo`), así que se puede sumar a otros.

## Experiencia

Cada tripulante tiene un nivel y una barra de 0 a 100. Al llenarse sube de nivel: suben
sus números y, las tres primeras veces, elige una de dos habilidades de su clase.

**Cuánto se gana** depende del nivel del enemigo contra el propio, como en Fire Emblem:

| | |
|---|---|
| Derribar a un enemigo | 40 + 20 × (nivel del enemigo − nivel propio), entre 5 y 100 |
| Golpearlo sin derribarlo | la décima parte de eso (1 como mínimo) |
| Curar | 12 |
| Lo que pide el mapa (una pasada de sellado) | 15 |

El cortador es nivel 1 y el perforador, nivel 4. Nico (nivel 1) derriba un perforador y
se lleva 100: sube de nivel de una. El capitán (nivel 4) hace lo mismo y se lleva 40. Con
el enjambre menudo los veteranos casi no aprenden: un cortador le deja 40 a Nico, 20 a
quien está en nivel 2 y 5 al resto.

| Quién | Nivel inicial | Crece (vida, fuerza, habilidad, velocidad, defensa) |
|---|---|---|
| Quiroga | 4 | 50 · 35 · 35 · 30 · 30 |
| Ibarra | 3 | 45 · 40 · 35 · 40 · 25 |
| Maidana | 3 | 55 · 45 · 30 · 15 · 35 |
| Noemí | 2 | 40 · 25 · 40 · 45 · 20 |
| Greta | 2 | 45 · 40 · 35 · 25 · 35 |
| Nico | 1 | 100 · 95 · 90 · 95 · 80 |
| Nico de relevo | el que tenga | 40 · 25 · 35 · 35 · 25 |

El número es la probabilidad (en %) de que suba un punto al pasar de nivel. Elija la
habilidad que elija, nunca suben menos de dos puntos. En promedio, Nico sube 4,6 puntos por
nivel y el resto, 2,3. Si pasa a ingeniero de relevo conserva el nivel, la experiencia y lo
que ya aprendió, pero crece como un ingeniero flojo y lo que le quede por elegir sale de las
habilidades de ingeniería. Antes de eso, en su primera subida como relevo, no elige: aprende
**Oficio**, y deja de tardar el doble (suelda y sella al ritmo de Greta). Oficio no gasta
ninguna de sus tres elecciones.

**Habilidades.** Todas son pasivas y sirven en cualquier mapa: ninguna depende de la racha,
los anclajes ni las aberturas.

| Clase | Primera subida | Segunda | Tercera |
|---|---|---|---|
| Capitán | Voz de mando (+10 de golpe a los aliados de al lado) o Guardia (+2 de defensa con un aliado al lado) | Temple (+2 de daño con media vida o menos) o Aplomo (no le pegan dos veces) | Orden de avance (+1 de movimiento a quien empieza el turno a su lado) o Vigor (+3 de vida) |
| Segundo | Anticipo (golpea primero cuando lo atacan) o Cobertura (los aliados de al lado reciben 2 menos) | Empuje (corre una casilla al que golpea) o Zancada (+1 de movimiento) | Remate (si derriba, ataca otra vez sin moverse) o Puntería (+15 de golpe) |
| Médica | Cura propia (puede curarse a sí misma) o Cura fuerte (cura la mitad más) | Cura y sigue (después de curar usa el movimiento que le quedaba) o Cuidados (los aliados de al lado recuperan 2 por turno) | Tiro largo (+1 de alcance) o Reflejos (+2 de velocidad) |
| Ingeniera | Plasma a fondo (ignora la mitad de la defensa) o Llama larga (el soplete llega a dos casillas) | Blindaje (+2 de defensa) o Puesta a punto (+1 de daño a los aliados de al lado) | Fogonazo (aturde: el golpeado pierde su turno) o Vigor |
| Artillero | Tiro limpio (la lanza no hiere a los compañeros) o Perforante (+2 a los que atraviesa) | Línea de tres (atraviesa tres casillas) o Plantado (+3 de daño si no se movió) | Blindaje o Puntería |
| Grumete | Escurridizo (−15 al golpe de quien lo ataca) o Paso ligero (pasa entre los enemigos) | Golpe y fuga (después de atacar usa el movimiento que le quedaba) o Doble filo (pega dos veces con 3 de velocidad de ventaja) | Ensañado (+3 de daño a un enemigo herido) o Zancada |

En el tablero, lo que se gana se ve sobre la pieza: una barra azul del mismo tamaño que la
de vida, justo encima, que se llena con el número al lado. Durante un combate la cámara se
acerca un poco a los dos que pelean y se queda ahí hasta que termina la barra; si hubo
subida de nivel, hasta que se cierra.

Las reglas están en `godot/src/core/game.gd` (la sección «la experiencia») y los números,
en `src/data/classes.js`. Solo junta experiencia la tripulación de la nave: Lastre no
cambia. Niveles, experiencia y habilidades pasan de un capítulo al siguiente.

## Curar, y la adrenalina

**Curar** nunca se hace de una: aunque haya un solo herido al lado, primero se abre el
mismo panel que antes de un combate, con cuánta vida va a recuperar, y recién ahí se
confirma. La médica cura a la tripulación y también **sostiene una cápsula dañada** (ver el
nivel 2): parada al lado de una, el menú le ofrece Curar igual que con un compañero.

**La adrenalina** es lo que queda cuando no hay médica. Si Noemí cayó, al empezar el
capítulo siguiente quien manda la autoriza: cada tripulante lleva **una dosis por mapa**, que
puede usar en sí mismo o en quien tenga al lado. Devuelve hasta 10 puntos de vida, gasta el
turno y no da experiencia. Quien despierta en ese mapa trae la suya; las cápsulas no llevan
ni reciben. Con la médica viva también se va a desbloquear, pero más adelante en la campaña
(todavía no hay capítulo que lo haga).

**Suministros.** Hay una casilla nueva, el armario de suministros: quien se pare encima
puede recoger **una dosis extra**. Sirve una sola vez y queda vacío. Está en el editor y en
las reglas, pero todavía no se puso en ningún mapa.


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
  fondo), hasta que sube un nivel y aprende Oficio. Se pierde así la única espada del grupo,
  que además es quien más iba a crecer. Si cae también Nico, ya no queda quien selle: hay
  que retirarse.
- **La racha.** La sala está perdiendo presión. Cada tres turnos, al final del turno, el
  aire sale de golpe. A quien no esté sobre un **anclaje** (las placas del piso, que
  sujetan las botas magnéticas) lo arrastra cuatro casillas hacia la abertura más cercana.
  A quien esté en la **zona de succión** (a dos casillas de una abertura), o el arrastre
  lo meta en ella, lo saca de la nave en esa misma racha. En la práctica, casi toda la sala
  es mortal fuera de un anclaje. Al enjambre no lo mueve. Los anclajes son pocos y están
  separados: la tripulación no puede pasar la racha amontonada. En las escaleras no hay
  anclajes. A quien la racha saca de la nave se lo ve ir primero hasta la abertura y recién
  ahí salir despedido; después se oye lo último que dijo.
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
compañero la frene; no planea más de un turno; al subir de nivel se queda con la primera
de las dos habilidades), en 200 partidas:

| | |
|---|---|
| Sala asegurada | 83% |
| Retirada | 10% |
| Derrota | 5% |
| Turno medio de la victoria | 18,2 |
| Bajas por partida | 1,13 |

Quién cae: Nico 27%, Greta 26%, Maidana 17%, Ibarra 16%, Noemí 16%, Quiroga 12%. De cada
diez bajas, algo menos de cinco son de los cortadores, algo más de tres del perforador y
dos de la racha. Cinco de las 200 partidas no terminaron: con todo sellado, el bot no se
anima con el último perforador.

Nico arranca con 2 de fuerza (antes 4) y en las escaleras ya no hay anclajes: con eso la
sala quedó un poco más dura que en la medición anterior (87% y 0,98 bajas). En una sola
sala se sube poco: Noemí sube 1,4 niveles por partida; Greta y Nico, 1; Maidana e Ibarra,
0,6; el capitán, algo más de medio.

El turno 20, cuando el casco cede, casi nunca llega con un bot que va derecho a sellar: es
un castigo para quien se queda.

Lo que más pesa es avanzar juntos. Un bot que manda a cada pieza por su cuenta, siempre en
el mismo orden, pierde 1,1 tripulantes por partida, y casi siempre al que mueve primero:
llega solo a la abertura, que es por donde entra el enjambre nuevo, con el compañero más
cercano a ocho casillas.

Las reglas están en `godot/src/core/game.gd` (todo lo que es de la nave cuelga de claves
que solo tiene este capítulo, así que Lastre no cambia) y se prueban con
`godot/tests/popa.gd`, que además juega partidas enteras con un bot para medir la
dificultad.


## Nivel 2: Deshielo

Minutos después de la sala de popa. Lo que se escapó del enjambre va por los conductos
hacia la sala de relevo, donde duerme el resto de la tripulación. El capitán manda iniciar
el relevo: se despierta de a dos, y primero a la tropa.

**Cómo empieza.** Todo lo que se habla en el pasillo de popa (el recuento, las once
semanas, la radio que no responde, la alarma) es una conversación de retrato a retrato, sin
el mapa a la vista. El mapa aparece recién cuando llegan a la sala, **con la luz
encendida**: suben a la tarima, inician el relevo («Iniciado. Ocho minutos de deshielo») y,
en pleno relevo, las ratas roen los cables y **se corta la luz**. Ahí empieza el asedio. El
enjambre que ya estaba en las puntas no se ve hasta el apagón.

La sala no se parece a la de popa ni se juega igual. Es un dormitorio grande y **a
oscuras**: piso de pizarra con escarcha, seis cunas vacías, tres donde todavía duerme
alguien y, en el medio, la **tarima de deshielo** con las dos cápsulas tibias, que son la
única luz cálida del lugar. La tripulación **arranca adentro, en la tarima, de espaldas a
la consola**, y el enjambre le sale de lo oscuro por las dos puntas y por los costados.

```
W W W V W W W W V W W W W V W W W      V  conducto (nueve: tres en el mamparo de popa,
W . . . . . . . . . . . . . . . W         dos en el de proa y uno a cada costado de cada punta)
V . . . . . . . . . . . . . . . V      K  cuna vacía      Q  cuna con alguien dormido
W . . K . K . . Q . . K . K . . W      T  tarima de deshielo
W . . K . K . . Q . . K . K . . W      P  cápsula tibia (Robles a babor, Dante a estribor)
W . . . . . . . . . . . . . . . W      M  consola
W . . . . . . . . . . . . . . . W      G  registro del piso, al fondo de proa
W . . . . . . . . . . . . . . . W
W . . . . T T T T T T T . . . . W      arriba, popa; abajo, proa
W . . . . T P T M T P T . . . . W
W . . . . T T T T T T T . . . . W
W . . . . . . . . . . . . . . . W
W . . . . . . . . . . . . . . . W
W . . . . . . . . . . . . . . . W
W . . K . Q . . . . . Q . K . . W
W . . K . Q . . . . . Q . K . . W
V . . . . . . . . . . . . . . . V
W . . . . . . . . G . . . . . . W
W W W V W W W W W W W W W V W W W
```

El deshielo dura **ocho turnos**. Al terminar el octavo, cada cápsula que siga entera se
abre y quien dormía adentro sale listo para pelear, por los conductos no entra nada más y
vuelve la luz. **Se gana** cuando, ya terminado el deshielo, no queda enjambre en la sala.

**De esta sala no hay retirada**: no tiene salida. **Perder las dos cápsulas es una
derrota, pero no termina la campaña**: quien siga en pie sale corriendo solo, la puerta se
sella por fuera, la sala se da por perdida y el capitán pierde prestigio. Quedarse sin
tripulación sí es el final.

- **Las cápsulas** son piezas con vida (12, defensa 3) del lado de la tripulación: no se
  mueven, no esquivan y cortan el paso. La médica puede **sostener una cápsula dañada**
  (curarla) desde la casilla de al lado. Si una se rompe en pleno deshielo, quien duerme
  adentro **muere**: es una baja definitiva, no se lo recupera más adelante. Si era Dante
  y Nico sigue en la sala, Nico reacciona.
- **Las cunas frías.** Clara, Vera y Duarte siguen dormidos en tres de las cunas del
  fondo. Al enjambre no le interesan y no corren peligro, pero si la sala se pierde quedan
  adentro: a ellos sí se los puede ir a buscar más adelante.
- **Los roedores** (6 de vida, 6 de movimiento) no pelean con la tripulación: van derecho a
  la cápsula más cercana y la muerden. Las bocas quedan a diez u once pasos de una cápsula:
  tardan dos turnos en llegar, pero llegan de cuatro lados.
- **Los conductos.** Mientras dure el deshielo, de cada uno que siga abierto sale enjambre
  al final del turno (hasta catorce bichos en la sala):

  | Entrada | Qué sale | Cada cuánto | Pasadas para soldarla |
  |---|---|---|---|
  | Mamparo de popa, a babor | Un roedor | Cada dos turnos, desde el 1 | 1 |
  | Mamparo de popa, a estribor | Un roedor | Cada dos turnos, desde el 2 | 1 |
  | Mamparo de popa, al medio | Un cortador | Cada tres turnos, desde el 1 | 2 |
  | Costado de popa, a babor | Un roedor | Cada tres turnos, desde el 2 | 1 |
  | Costado de popa, a estribor | Un roedor | Cada tres turnos, desde el 3 | 1 |
  | Mamparo de proa, a babor | Un roedor | Cada dos turnos, desde el 1 | 1 |
  | Mamparo de proa, a estribor | Un roedor | Cada dos turnos, desde el 2 | 1 |
  | Costado de proa, a babor | Un roedor y un cortador, alternados | Cada tres turnos, desde el 3 | 1 |
  | Costado de proa, a estribor | Un roedor | Cada tres turnos, desde el 2 | 1 |
  | Registro del piso | Un perforador | Una sola vez, al final del turno 5 | 2 |

  Greta los suelda desde la casilla de al lado, pero las bocas están en las puntas de la
  sala: soldar es **salir de la luz**. No es obligatorio: es una salida que cuesta.
- **El registro del piso** está al fondo de proa, bien abajo. Al empezar el **turno 2** la
  tripulación avisa que vibra, y desde ahí el marcador cuenta cuánto falta. Al final del
  **turno 5** lo revienta un perforador, que sale a cazar. Soldado antes (dos pasadas),
  aguanta.
- **La penumbra resta puntería.** Mientras dura el deshielo, cuanto más lejos de la tarima
  está parado un tripulante, peor apunta: hasta dos casillas de la tarima no pierde nada;
  desde ahí, 6 puntos de acierto por casilla, hasta 30. Al enjambre no le afecta. El
  pronóstico del combate lo dice («Lejos de la luz: −18 de acierto»). Cuando vuelve la luz,
  se termina.
- **Las cunas** cortan el paso (dejan pasillos angostos entre ellas), pero son bajas: se
  dispara por encima. La consola del centro sí tapa los disparos.
- **La lanza de abordaje** también atraviesa cápsulas: Maidana tiene que mirar qué hay
  detrás del bicho al que le pega.
- **Si Greta cae**, igual que en popa, Nico deja la espada y suelda al doble de pasadas
  hasta que aprende Oficio.
- **Sin Noemí**, quien manda autoriza la adrenalina (ver más arriba).

**La luz.** No hay niebla de guerra ni se esconde nada una vez empezado el asedio. Cada
cosa que alumbra tiene su color: ámbar las cápsulas tibias, cian las cunas con alguien
dormido, rojo de alarma la boca de cada conducto abierto, y cada tripulante lleva su
lámpara. Un conducto soldado deja de respirar rojo y una cápsula rota deja un hueco oscuro
en la tarima.

**La cámara.** La sala se puede mirar desde los cuatro lados (Q y E): el mamparo que queda
adelante, del lado de la cámara, se dibuja cortado al ras, así nunca tapa a las piezas ni a
los conductos de esa punta. Vale también para la sala de popa.

**Las cápsulas y las cunas** muestran a quien duerme adentro con la misma proporción
cabezona de las piezas: casco y visor oscuro tras el vidrio escarchado, sin cara.

### Lo que viene del nivel 1

Al terminar la sala de popa (asegurada o perdida) el juego ofrece seguir al capítulo 2, y
la sala de relevo se juega con lo que quedó:

- **Quien cayó, no está.** Los diálogos se arman con quien quede: cada línea tiene a quién
  le toca decirla y, si esa persona ya no está, la dice otra o se saltea.
- **Niveles, experiencia y habilidades** pasan tal cual. La vida empieza completa.
- **Sala de popa perdida:** lo que quedó adentro llega antes. El nivel empieza con dos
  roedores y un cortador más ya en la sala.
- **Prestigio del capitán:** si lo perdió, ya no es él quien reparte las dos puntas de la
  sala: lo hace Ibarra, y el capitán acata.
- **Sin Greta**, Nico llega ya como ingeniero de relevo (y con Oficio, si lo aprendió).
- **Sin Noemí**, se autoriza la adrenalina.

El capítulo 2 también se puede elegir suelto desde el título: sin partida anterior, se
juega con la tripulación entera y la sala de popa asegurada. Volver a jugar un capítulo
borra lo que venía después de él.

De este nivel pasa al siguiente quién despertó, quién murió en su cápsula (cuenta como
un caído más), si la sala se perdió (y el prestigio que eso cuesta, y los tres de las
cunas frías que quedaron adentro) y quién cayó. Si Nico cayó, Dante pregunta quién dio la
orden. Si es Dante el que cae, despierto o en su cápsula, Nico reacciona, y al revés; de
eso depende la lealtad de cada uno al capitán (ver «Los hermanos, y la lealtad al
capitán»).

### Diálogos

- **Antes de entrar** (retratos, sin mapa). El recuento en el pasillo de popa, Nico que
  pregunta cuánto falta para la colonia («once semanas»), Ibarra que pide ayuda por radio y
  el capitán que contesta que la radio de largo alcance no responde desde antes del
  abordaje. Suena la alarma de los conductos.
- **En la sala, con luz.** Se inicia el relevo, Ibarra discute que solo se despierte a dos
  y Noemí avisa que puede sostener una cápsula dañada.
- **El apagón.** Se corta la luz, y se reparten las puntas: un grupo mira a popa y el otro
  a proa.
- **El registro**, al empezar el turno 2.
- **Al abrirse las cápsulas.** Robles pregunta quién está al mando y se pone a la orden de
  quien se lo diga. Dante pregunta por Nico.
- **Con las dos cápsulas rotas.** «Fuera todos. Sellen la puerta por fuera.»
- **Con la sala limpia** (retratos, sin mapa). Las cápsulas ya están frías y el enjambre
  sigue rascando el piso. Debajo está la bodega. «Carga para la colonia», dice el capitán.

Los carteles del centro de la pantalla (el turno, «El enjambre», una cápsula rota) se
quedan hasta que el jugador sigue con espacio, Enter o un toque. Arriba ya no salen avisos
de quién cayó: eso lo cuenta la última línea de cada uno.

Toda la tripulación habla en español neutro: `godot/tests/deshielo.gd` revisa palabra por
palabra que no se cuele ningún voseo.

### Dificultad medida

Con el bot de `godot/tests/deshielo.gd` (reparte a la tripulación alrededor de las
cápsulas, mata primero al roedor que tiene una cápsula a tiro, la médica también sostiene
las cápsulas, nadie sale de la luz a soldar y no planea más de un turno), en 200 partidas
por caso:

| | Tripulación entera | Sala de popa perdida | Sin Greta | Sin Noemí (adrenalina) |
|---|---|---|---|---|
| Sala asegurada | 98% | 78% | 67% | 52% |
| Sala perdida | 3% | 22% | 33% | 48% |
| Se abren las dos cápsulas | 83% | 44% | 25% | 18% |
| Se abre una sola | 15% | 34% | 43% | 35% |
| No se abre ninguna | 3% | 22% | 33% | 48% |
| Bajas por partida | 0,28 | 0,79 | 0,49 | 0,48 |
| Turno medio de la victoria | 10,4 | 10,6 | 11,3 | 10,7 |

(Los porcentajes están redondeados, por eso alguna columna suma 101.) El bot no pierde por
quedarse sin tripulación en ningún caso: cuando pierde, es porque le rompen las dos
cápsulas. Lo que se hizo en popa pesa, y perder a la médica pesa más que nada: sin nadie
que sostenga las cápsulas, la sala se pierde casi la mitad de las veces.

Salir de la luz a soldar es caro. Un bot que manda a la ingeniera sola hasta el registro
del fondo gana menos (86% con la tripulación entera, 30% con la sala de popa perdida) y la
pierde casi siempre en el segundo caso. Una persona puede hacerlo mejor (acompañarla,
elegir el momento), pero la sala está armada para que no sea gratis.

Quién cae: con la tripulación entera, Nico (10%), Greta (9%) y Noemí (9%), más por el
perforador del registro que por los cortadores. Con la sala de popa perdida, Greta (32%) y
Noemí (24%). Es un bot sencillo: estos números son una referencia y no un pronóstico.

Las reglas están en `godot/src/core/game.gd` (secciones «la nave: el deshielo» y «la
adrenalina»), el paso de un capítulo al otro en `legado()` y en `godot/src/main.gd`, y se
prueban con `godot/tests/deshielo.gd` (reglas y bot) y `godot/tests/relevo.gd` (por la
interfaz).

## Para más adelante

Ideas ya decididas que todavía no tienen capítulo.

### Recuperar la sala de relevo

Si en «Deshielo» se rompen las dos cápsulas y la sala se da por perdida, más adelante hay
un capítulo para volver a entrar. Robles y Dante murieron en sus cápsulas y no vuelven. La
sala está infestada, pero Clara, Vera y Duarte siguen dormidos en las cunas frías:
recuperarla es la forma de traerlos de vuelta. La campaña ya guarda lo que ese capítulo
necesita: qué sala se perdió y quiénes quedaron dormidos adentro (no cuentan como caídos).

### La adrenalina con la médica viva

Hoy la adrenalina solo se autoriza si Noemí cayó. Más adelante se desbloquea también con
ella viva, y ahí empiezan a aparecer los armarios de suministros en los mapas.

### Final del motín: el planeta

Uno de los capítulos finales posibles, si gana el bando del motín: la tripulación ya está
asentada en el planeta al que se desvió la nave y el enjambre cae sobre el asentamiento en
oleadas que no se terminan. Tiene que sentirse la desesperación: un capítulo casi imposible.

- **Perder ahí es un final**, no una pantalla de reintento.
- **Ganar tiene que ser una hazaña**: abatir 100 o 150 bichos del enjambre, o aguantar 100
  turnos. Algo que parezca imposible, pero que le dé sentido a pelear de verdad.
- **El destino del capitán lo deciden los del motín**: pueden perdonarle la vida y llevarlo
  prisionero, o matarlo si creen que es el castigo que corresponde por lo que les hizo.
