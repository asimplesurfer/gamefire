# Cimbel

La segunda campaña del juego. Lastre pasa en una ciudad flotante; esta, en una nave.

Un cimbel es el ave viva que se ata para atraer a otras y cazarlas. El título no se
explica en el juego: se entiende cuando se sabe qué lleva la nave.

## Premisa

La *Candelaria* cruza el vacío con la bodega sellada y una orden: entregar su carga en una
colonia del borde. Un enjambre la sigue y la aborda. Solo el capitán sabe que la colonia no
existe: la nave es un señuelo, y lo que lleva en la bodega es una baliza que el enjambre no
puede ignorar.

El primer oficial propone otra cosa: desviarse a un planeta cercano del que no se sabe
nada (ni si hay aire), porque le parece mejor que seguir en el espacio sin nada asegurado y
sin nadie que se preocupe por ellos. De ahí sale el motín.

- No hay bando bueno ni malo, y hasta el punto de quiebre el jugador maneja a toda la
  tripulación.
- Solo los dos líderes tienen el bando fijo. El resto puede terminar en cualquiera de los
  dos, según sus intereses: la médica quiere conservar la mayor cantidad de vidas; la
  ingeniera quiere salvar la nave y salvarse ella, y se suma al plan que vea con más
  posibilidades.
- Cualquiera puede morir y la historia sigue. Si no queda oposición, no hay motín.

### Lo que el capitán no dice, y cuándo se descubre

- **Quiénes duermen abajo.** Además de Duarte, que figura en la lista de a bordo, en la cubierta
  de carga duermen dos que el capitán borró de ella: Amparo, que encendió la baliza, y Lucio, su
  reemplazo, que firmó sabiendo cuál era la misión.
- **Que la antesala de la bodega se abre al vacío, y que él puede pararla** (niveles 4 y 5). La
  orden estaba cargada desde antes de zarpar. Si deja que se abra dice que no se podía detener, y
  queda escrito en la terminal de la radio.
- **El cuaderno de Noemí** (nivel 2). Ella durmió a la tripulación y anotó a cada uno. Si muere en
  el nivel 1, los demás abren el cuaderno buscando quién pueda curar, y ahí figura una persona
  más que en la lista: Amparo. El capitán admite que la sacó él. Le preguntan si hay alguien
  más y dice que no. (Si es el único que queda, lo anota en la bitácora.) Nadie baja a buscarla: el
  riel sube la cápsula entera, y por eso nadie ve quién más duerme ahí. De Duarte sí saben, porque
  figura en la lista; preguntan si lo suben, y el capitán contesta que se queda con la carga. En
  el 7 se entiende por qué: fue quien la cargó y cerró la bodega, y puede contarlo.
- **«La refrigeración de la carga»** (niveles 2 a 7). Amparo despierta preguntando si sigue
  encendida. El capitán contesta por ella que es la refrigeración, y ella lo repite mal cada vez
  que se pone nerviosa. En el nivel 6, si él confiesa lo que puede decir de la carga, ella
  deja de fingir. En la mesa del 7, Duarte lo desmiente: esa bodega no tiene refrigeración.
- **El riel** que sube y baja las cápsulas lo parte el perforador mayor en el nivel 4. Por eso en el 7
  hay que bajar a pie.
- **La mentira** (nivel 7). El tablero marca una cuna que no está en la lista ni en el cuaderno: Lucio
  subió a bordo ya dormido. Si quien preguntó sigue ahí, y el capitán también, se lo dice en la cara,
  y todos pierden medio punto de lealtad (`lie`, en `helada.map.js`). Si Noemí vive, es ella quien cuenta que
  durmió a alguien que no estaba en la lista, y que le dijeron que era un error. Si el capitán
  murió, queda el cuaderno, y nadie que lo explique.
- **Qué quiere el enjambre** (nivel 8). Al soltarse el primer racimo se ve la bodega desde afuera: no tiene
  ninguno encima. Dan vueltas alrededor y sacuden todo lo demás. Le piden al capitán que la abra y se niega
  (se elige cómo lo dice). Si él murió, lo prohíbe Lucio, que saca su sobre, lo lee en silencio y no cuenta
  qué dice. Si faltan los dos, nadie sabe cómo abrirla.
- **Qué hay en la bóveda** (nivel 9). La baliza, y nada más, hasta que se abre la puerta y el enjambre
  entra a rodearla. No es que los persigan a ellos: la siguen a ella, que se siente a través del
  blindaje, y mientras lata se alejan de los mundos habitados. No hay
  ninguna colonia ni la hubo nunca. Se entra y se ve, gane quien gane; si el capitán se calló y
  ganó, lo ve él solo.
- **Lo del sobre de Lucio** (pendiente, nivel 10). No es la misión, que ya la sabía: es lo que viene
  después.

## Elenco

Once tripulantes: siete están despiertos al empezar (los seis de la tabla y Vera, que no
pelea) y el resto va despertando.

| Quién | Qué hace | Arma |
|---|---|---|
| Quiroga | Capitán | Lanza láser |
| Ibarra | Primer oficial | Lanza láser |
| Noemí | Médica | Pistola láser (dispara sin que importe el desnivel) |
| Greta | Ingeniera: la que sella aberturas | Soplete de plasma |
| Maidana | Artillero | Lanza de abordaje: atraviesa dos casillas en línea, al atacar y al contraatacar, y también hiere a los compañeros |
| Nico | Grumete: el más flojo al empezar (fuerza 2, velocidad 7) y el que más crece. Si Greta cae, la releva | Espada (el único) |

Los dos primeros en despertar, en el nivel 2 (si su cápsula llega entera):

| Quién | Qué hace | Arma |
|---|---|---|
| Clara | Operadora de radio. De apoyo: no pelea, cubre (ver «El apoyo: la burbuja y el señuelo»). Quiere la verdad y no soporta que le mientan | Pistola láser |
| Dante | Infante, hermano mayor de Nico. Quiere a Nico vivo | Maza de asalto |

El teniente sigue dormido y llega más adelante en la campaña. Solo despierta en el nivel 2
si el jugador se salta el protocolo y trae las tres cápsulas (ver «Las decisiones del
jugador»):

| Quién | Qué hace | Arma |
|---|---|---|
| Robles | Teniente de infantería. Obedece al puesto, no a la persona | Fusil de pulso (alcance 2 a 3; de cerca no sirve) |

**Vera**, la agrónoma, nunca durmió: alguien tenía que cuidar lo que se come. Aparece en el
nivel 3 y desde ahí lleva la despensa (ver «Vera, y para qué sirve»). No pelea ni sale al
tablero, **salvo que muera Clara**: entonces toma su puesto (ver «Los relevos»).

Los tres últimos dormían aparte, en la cubierta de carga, y despiertan en el nivel 7: **Duarte**
(contramaestre de bodega), **Amparo** (técnica de carga) y **Lucio** (capitán de reemplazo). Si
Noemí cae en el nivel 1, a Amparo la despiertan ya en el 2, para que se haga cargo del botiquín
(ver «Los relevos»).

**Regla de la campaña: nadie que duerma aparece solo.** Ni Robles ni nadie se suma a la
tripulación si alguien que siga vivo no fue a despertarlo. Si no quedó quien pudiera, sigue
dormido, y las escenas lo tienen en cuenta.

**El guion, como se ve en la partida.** Para leer las escenas de cada capítulo con sus
retratos, prendiendo y apagando personajes, y para cambiar los diálogos ahí mismo, hay un
simulador: <https://asimplesurfer.github.io/gamefire/guion/> (ver «El simulador del guion»,
al final).

Cada tripulante tiene su cargo, dos líneas de historia y lo último que dice si cae, en
`src/data/elenco.js`. La historia se lee en la **vista de detalle** (la tecla F, o el botón
de la mini ficha): la cámara se acerca a la cara de la pieza, que gira a mirar, y al lado
aparecen su retrato, su cargo, su historia, su arma y sus números. Lo último que dice se
oye cuando cae, sea en combate o porque la descompresión lo sacó de la nave.

### La lealtad al capitán

Solo los dos jefes tienen bando fijo; la lealtad del resto se va decidiendo por lo que
pasa en la campaña. La ficha de detalle de cada uno (tecla F) tiene un **medidor de lealtad
al capitán**, rojo de un lado y verde del otro, de −5 a 5. El capitán no lo lleva, y si muere
se va el de todos. El medidor habla solo del capitán: de Ibarra no dice nada.

No todos empiezan en el mismo lugar: Maidana en 3; Nico y Robles en 2; Noemí, Dante y Vera en
1; Greta, Clara e Ibarra en el medio. De ahí se mueve con lo que pasa, y se ve en el momento:

| Qué pasa | Lealtad |
| --- | --- |
| Se pierde una sala | −1 a todos |
| Se defiende una sala sin que muera nadie | +1 a todos, menos a Ibarra |
| El capitán derriba a cuatro o más y nadie derribó a más que él | +1 a Maidana, Nico, Robles y Dante |
| Muere alguien | −1 a Noemí por cada uno |
| Muere Nico o Dante | la del hermano se va a −3, tenga la que tenga |
| Un capítulo sin comer | −1 a todos |
| Greta calla lo de la tarjeta | −1 a Greta |
| Greta le abre una compuerta a quien lleva la tarjeta | −0,5 a Greta por cada una (cerrarla no cuenta) |
| Alguien lee un registro del pasillo de servicio | −1 a quien lo leyó |
| La antesala de la bodega se abre al vacío con gente adentro (nivel 4) | −1 a todos |
| Alguien lee que esa apertura se cancelaba con la tarjeta del capitán (nivel 5) | −2 a quien lo leyó; −0,5 si no había muerto nadie |
| Quien se llevó la tarjeta vuelve a la mesa sin haber leído ninguno | +4 |
| Las conversaciones de la mesa y el juicio del capitán | lo que diga cada uno |
| Ver los cuerpos de los que se llevó el vacío (nivel 6) | −1 a todos |
| Lo que el capitán contesta por la radio abierta (nivel 6) | depende de la respuesta y de cada uno |
| Lo que contesta cuando le piden que abra la bodega (nivel 8) | depende de la respuesta y de cada uno |
| El capitán le da la mano a alguien cuando la nave arranca (nivel 8) | +2 a quien sostuvo |
| Alguien le da la mano al capitán (nivel 8) | +1 a quien lo sostuvo |

Con eso, un capitán que no perdió salas ni gente llega al capítulo 6 con casi todos de su
lado aunque Ibarra haya leído los cuatro registros. La pantalla del final de cada capítulo
dice quiénes confían más y quiénes menos. Dónde empieza cada uno y cuánto le pesa cada cosa
está en `src/data/elenco.js` (`lealtad`); las reglas, en `game.gd` («la lealtad al capitán»).
La campaña guarda cuánto se movió cada uno desde donde empezó (`lealtad` en el legado); a una
partida guardada de antes del medidor se le rehace la cuenta con las salas y los muertos.

Con 1 o más, alguien está del lado del capitán; con −1 o menos, en contra; en el medio, duda.

**El historial.** Dentro de la ficha, la tecla F otra vez (△, con el mando) recorre los datos.
Con el medidor señalado se ve todo lo que lo movió: una línea en escalones, de −5 a 5, con los
capítulos separados, y debajo cada motivo con lo que sumó o restó, del último al primero. Lo que
se repite seguido va en un solo renglón («Le abrió una compuerta a Ibarra (3 veces), −1,5»). Lo
que no movió nada, porque ya estaba en un extremo, no figura: la suma da siempre lo que dice el
medidor. Se guarda en el legado (`porques`) y pasa de un capítulo al siguiente.

### Los hermanos

**La lealtad de Nico y la de Dante dependen de que el otro siga vivo.**

- Si **Dante muere** (despierto, o en su cápsula sin llegar a despertar) y Nico está en la
  sala, Nico reacciona y se lo reprocha al capitán. Desde ahí el capitán no cuenta con Nico.
- Si **Nico muere**, lo mismo al revés: Dante, si ya despertó, le contesta su última línea
  y se lo reprocha al capitán. Si Nico cayó antes de que Dante despertara (en la sala de
  popa, por ejemplo), Dante se entera al despertar y pide cuentas en la escena final.
- Sin el capitán en la sala no hay reproche, pero la lealtad se pierde igual.

La pantalla del final lo anota la primera vez que ocurre. Quién reacciona por quién, qué
dice y adónde cae su lealtad está en `src/data/elenco.js` (`duelo`), así que se puede sumar a
otros.

## Experiencia

Cada tripulante tiene un nivel y una barra de 0 a 100. Al llenarse sube de nivel: suben
sus números y aprende una habilidad. Las tres primeras veces elige una de dos, las de su clase;
de ahí en más, cada vez que sube elige una entre **todas las que fue dejando de lado**, hasta
que no le quede ninguna.

**Cuánto se gana** depende del nivel del enemigo contra el propio, como en Fire Emblem:

| | |
|---|---|
| Derribar a un enemigo | 40 + 20 × (nivel del enemigo − nivel propio), entre 5 y 100, dividido por lo que diga la tabla de abajo |
| Golpearlo sin derribarlo | la décima parte de eso (1 como mínimo) |
| Curar | 12 |
| Apoyar: poner una burbuja o un señuelo | 8 |
| Lo que pide el mapa (un turno de sellado) | 15 |

**No todos los bichos valen lo mismo a igual nivel.** El cortador y el perforador dejan todo; el
mosquito, el 70 %, y el roedor, la mitad (`xp`, en su clase de `src/data/classes.js`): un cortador
de nivel 2 enseña el doble que un roedor de nivel 2.

Contra el enjambre que sube de nivel con la campaña cada bicho enseña menos. Hasta el nivel 4 se
gana entero; de ahí en más se divide: nivel 5, por dos; nivel 6, por tres; nivel 7, por cuatro; y
así. El perforador, que ya nace en nivel 4, se empieza a dividir un nivel después. (Los
perforadores mayores no entran en la cuenta.)

El cortador es nivel 1 y el perforador, nivel 4. Nico (nivel 1) derriba un perforador y
se lleva 100 (que por «Buen aprendiz» son 150): sube de nivel de una. El capitán (nivel 4)
hace lo mismo y se lleva 40. Con el enjambre menudo los veteranos casi no aprenden: un
cortador le deja 40 a quien está en nivel 1, 20 a quien está en nivel 2 y 5 al resto; un
roedor, 20, 10 y 5.

| Quién | Nivel inicial | Crece (vida, fuerza, precisión, velocidad, defensa) |
|---|---|---|
| Quiroga | 4 | 50 · 35 · 35 · 30 · 30 |
| Ibarra | 3 | 45 · 40 · 35 · 40 · 25 |
| Maidana | 3 | 55 · 45 · 30 · 15 · 35 |
| Noemí | 2 | 40 · 25 · 40 · 45 · 20 |
| Greta | 2 | 45 · 40 · 35 · 25 · 35 |
| Nico | 1 | 100 · 95 · 90 · 95 · 80 |
| Nico de relevo | el que tenga | 40 · 25 · 35 · 35 · 25 |
| Vera de relevo | 1 | 55 · 25 · 50 · 40 · 30 |
| Clara | 2 | 45 · 25 · 45 · 45 · 25 |

El número es la probabilidad (en %) de que suba un punto al pasar de nivel. Elija la
habilidad que elija, nunca suben menos de dos puntos. En promedio, Nico sube 4,6 puntos por
nivel y el resto, 2,3. Si pasa a ingeniero de relevo conserva el nivel, la experiencia y lo
que ya aprendió, pero crece como un ingeniero flojo y lo que le quede por elegir sale de las
habilidades de ingeniería. Antes de eso, en su primera subida como relevo, no elige: aprende
**Oficio**, y deja de tardar el doble (suelda y sella al ritmo de Greta). Oficio no gasta
ninguna de sus tres elecciones. Terminadas esas, se le ofrece lo que dejó de lado en sus dos
puestos.

**Dos llegan sabiendo algo** (`sabe`, en `src/data/classes.js`):

- **Ibarra**, **Anticipo**. Cuenta como su primera elección, así que al subir de nivel sigue por
  Empuje o Zancada.
- **Nico**, dos que son solo suyas y no le gastan ninguna elección: **Arremetida** (cuando le
  toca golpear dos veces, da los dos golpes seguidos, antes de la respuesta; también al
  contraatacar) y **Buen aprendiz** (toda la experiencia que gana vale una vez y media). Con
  un golpe grande y la barra avanzada puede subir dos niveles de una.

**Habilidades.** Todas son pasivas y sirven en cualquier mapa: ninguna depende de la racha,
los anclajes ni las aberturas.

| Clase | Primera subida | Segunda | Tercera |
|---|---|---|---|
| Capitán | Voz de mando (+10 de golpe a los aliados de al lado) o Guardia (+2 de defensa con un aliado al lado) | Temple (+2 de daño con media vida o menos) o Aplomo (no le pegan dos veces) | Orden de avance (+1 de movimiento a quien empieza el turno a su lado) o Vigor (+3 de vida) |
| Segundo | Anticipo (golpea primero cuando lo atacan) o Cobertura (los aliados de al lado reciben 2 menos) | Empuje (corre una casilla al que golpea) o Zancada (+1 de movimiento) | Remate (si derriba, ataca otra vez sin moverse) o Puntería (+15 de golpe) |
| Médica | Cura propia (puede curarse a sí misma) o Cura fuerte (cura la mitad más) | Cura y sigue (después de curar usa el movimiento que le quedaba) o Cuidados (los aliados de al lado recuperan 2 por turno) | Tiro largo (+1 de alcance) o Reflejos (+2 de velocidad) |
| Ingeniera | Llama larga (el soplete llega a dos casillas) o Pulso firme (+20 de golpe) | Blindaje (+2 de defensa) o Puesta a punto (+1 de daño a los aliados de al lado) | Fogonazo (aturde: el golpeado pierde su turno) o Vigor |
| Artillero | Tiro limpio (la lanza no hiere a los compañeros) o Perforante (+2 a los que atraviesa) | Línea de tres (atraviesa tres casillas) o Plantado (+3 de daño si no se movió) | Blindaje o Puntería |
| Grumete | Escurridizo (−15 al golpe de quien lo ataca) o Paso ligero (pasa entre los enemigos) | Golpe y fuga (después de atacar usa el movimiento que le quedaba) o Doble filo (pega dos veces con 3 de velocidad de ventaja) | Ensañado (+3 de daño a un enemigo herido) o Zancada |
| Operadora de radio | Largo alcance (la burbuja y el señuelo llegan 2 casillas más lejos) o Cargas extra (un uso más de la burbuja y uno más del señuelo en cada capítulo) | Doble capa (la burbuja aguanta dos ataques) , Rebote (quien golpea una burbuja suya recibe 4 de daño) o Pared larga (sus paredes de espuma ocupan cinco casillas en lugar de tres, y duran un turno más) | Apoyo y sigue (después de apoyar se mueve lo que le quedaba) o Enlace (+10 de golpe a los aliados a 2 casillas o menos) |

**Cada habilidad es una insignia**: una medalla hexagonal con el dibujo de lo que hace, y el
esmalte del color de su tipo (ataque, rojo; defensa, azul; apoyo, verde; movimiento, ámbar;
saber, violeta). Se ven en la ficha y en la mini ficha desplegada, y al elegir. Al pasar por
encima, un globo dice cómo se llama y qué hace; en la ficha, recorriendo los datos, se la ve en
grande con la explicación completa. Las dibuja `tools/arte/insignias.mjs`.

En el tablero, lo que se gana se ve sobre la pieza: una barra azul del mismo tamaño que la
de vida, justo encima, que se llena con el número al lado. Durante un combate la cámara se
acerca un poco a los dos que pelean y se queda ahí hasta que termina la barra; si hubo
subida de nivel, hasta que se cierra.

Las reglas están en `godot/src/core/game.gd` (la sección «la experiencia») y los números,
en `src/data/classes.js`. Solo junta experiencia la tripulación de la nave: Lastre no
cambia. Niveles, experiencia y habilidades pasan de un capítulo al siguiente.

## Los relevos

Tres oficios no se pierden con quien los tenía: si muere, otro toma su puesto, lo hace peor y
lo termina aprendiendo.

| Quién muere | Quién toma el puesto | Qué toma | Cómo empieza | Con Oficio |
|---|---|---|---|---|
| Greta | Nico, en el momento | El soplete (deja la espada) | Suelda y sella en el doble de turnos | Al ritmo de Greta |
| Clara | Vera, al terminar «La última cosecha» (en «La garganta», al llegar a la sala o en el momento; en «Puertas adentro», en el momento) | El proyector: la burbuja, el señuelo y la espuma | Llega a 3 casillas en lugar de 5 (con la espuma, a 4) | Llega a 5, como Clara (con la espuma, a 6) |
| Noemí, en «El quinto golpe» | Amparo, a quien despiertan en «Deshielo» | El botiquín (deja las cargas y la remachadora por una pistola láser) | Cura 5 de vida | Cura 10, como Noemí |

**Vera de operadora** (clase `radista`) empieza en nivel 1, con 18 de vida, y desde ahí es
una más de la tripulación: ocupa un lugar en el tablero, sube de nivel y puede morir. Sigue
llevando la despensa, y si cae, la comida la cuenta otro. Que Clara siga dormida no alcanza:
tiene que haber muerto. En su primera subida no elige, aprende **Oficio**; después elige
entre las mismas habilidades que Clara. Lo pide ella, al cerrar la cosecha: «El proyector de
la operadora sigue en su estuche, y nadie lo mira de frente. Puedo llevarlo yo».

**Amparo de médica** (clase `socorrista`) empieza en nivel 2. Su cápsula viene con la de Clara: con
dos, son las que se traen; con tres, se suma Dante; con una sola va Clara, y Amparo sigue abajo
hasta el nivel 7, donde despierta como técnica de carga. Con ella a bordo hay médica, así que
desde el nivel 3 no hay dosis automáticas de adrenalina. En el nivel 7 su cuna está vacía, y ella
puede bajar como cualquiera. En su primera subida aprende **Oficio**, y después elige entre las
habilidades de Noemí. Si Noemí cae más adelante, nadie toma su puesto por ahora. Se prueba con
`godot/tests/botiquin.gd`.

Son `pods_sin` (Amparo), `relief` (Nico) y `stand` (Vera) en los mapas, y «los relevos» en
`godot/src/core/game.gd`. Se prueban con `godot/tests/oficio.gd`.

## Los elencos guardados

Un elenco guardado es la tripulación que dejó un capítulo (niveles, números, habilidades,
oficios, lealtad, quién cayó y qué salas se perdieron), para empezar con ella cualquier
capítulo sin pasar por los anteriores. Se guarda de dos maneras: con **Guardar elenco**, en
la pantalla del final de un capítulo, o desde el título, con el botón **Elencos**, que hace
una copia de cómo viene la campaña. En ese panel se elige con cuál se juega y se borran.

- **Elegirlo y soltarlo.** Con alguno guardado, el título tiene la fila **Elenco**: «Ninguno»
  (la campaña), los tres últimos y el que esté en uso. Tocar el que está en uso lo suelta,
  igual que «Dejar de usar» en el panel. El elegido se recuerda de una vez a la otra.
- **Empezar la historia de nuevo.** Con la campaña avanzada, el panel ofrece «Historia nueva»,
  y empezar el capítulo 1 sin elenco es lo mismo: pregunta, borra el avance y las partidas a
  medias de la campaña y arranca con la tripulación del principio, con sus niveles de
  entonces. Los elencos guardados y los logros conseguidos quedan. Si la tripulación de ese
  momento no está guardada, ofrece guardarla antes.
- **Jugar con un elenco no toca la campaña**: sus partidas y su avance van en archivos aparte
  (`user://elenco<n>.…`). El elenco tampoco cambia al usarlo.
- **Si se sigue de un capítulo al otro**, el que sigue arranca con lo que quedó. Al empezarlo
  de nuevo desde el título, se elige entre eso y el elenco como se guardó.
- **En un capítulo posterior** al que lo dejó se suman, con el nivel de esa altura, quienes ya
  tendrían que estar despiertos y no habían aparecido (Clara, Dante, Robles).
- **En uno anterior** se olvida lo que todavía no pasó: salas perdidas, presos, decisiones.
  Quien murió no vuelve, salvo en el capítulo 1, donde están los seis. En el 1 y el 2, quienes
  duermen siguen dormidos, y recuperan lo que habían aprendido cuando alguien los despierta.
- **Los logros** que se consiguen en un momento de un capítulo cuentan; los que piden haber jugado la
  campaña de corrido (por ejemplo «Nuevo oficio»), no.

Las reglas están en `godot/src/core/elenco.gd` y se prueban con `godot/tests/elencos.gd`.

## Los logros

Desde el título de Cimbel, el botón **Logros** abre un **plano sin bordes** con una insignia por cada uno,
**más grande cuanto más difícil**, todas juntas y mezcladas, sin categorías ni nada que las separe. Las que
faltan son un hueco negro con su forma. Al abrir se ven unas pocas, y lo demás se explora:

- **Para recorrerlo:** arrastrar (sigue un poco con el envión), dos dedos en el panel táctil, la rueda o la
  palanca derecha.
- **Para alejarse o acercarse:** los botones − y +, Q y E, L1 y R1, Ctrl o ⌘ con la rueda, o pellizcar. Del
  todo lejos entran todas.
- **Para saltar de una a otra:** las flechas, la cruceta o la palanca izquierda; el plano va con la elegida.
- **Al apretar una** (un toque, Enter o ✕) se abre su ficha, al costado o, en un teléfono parado, abajo:
  - **La conseguida** dice qué se hizo y, desde ahora, qué día y a qué hora, en qué capítulo y turno, y
    quiénes seguían en pie. De las que se consiguieron antes de que eso se anotara, solo lo primero.
  - **La que falta**, hasta pasar la campaña, dice «Sin descubrir» y nada más, ni siquiera el nombre, para no
    contar la historia ni la solución antes de tiempo. **Con los nueve capítulos pasados**, el nombre y una
    **pista** corta, que no explica qué hay que hacer.

Lo conseguido queda aunque se empiece otra campaña. La pantalla del final de cada capítulo repite los
que se consiguieron en esa partida.

**Al conseguir uno, se avisa en plena partida:** una chapa entra por arriba a la derecha con su
insignia y el nombre, y el panel de objetivos le hace lugar y vuelve. Suena una música según lo
difícil que sea (`dificultad`, de 1 a 4): la del más fácil dura menos de dos segundos, la del más
difícil, seis. Cada uno se avisa una sola vez.

Son treinta y ocho. Todos se probaron con jugadores automáticos, o siguiendo el camino por las reglas de
siempre, para saber que se puede.

**Capítulo a capítulo.** Uno por cada capítulo, que se consigue al terminarlo, también en retirada: Sala
trasera cerrada, Buenos días, Adiós al árbol, Fin del túnel, Todos a la mesa, Nadie suelta, De vuelta arriba, Más
livianos y Luz encendida. Si la campaña guardada ya tenía capítulos pasados de antes, aparecen conseguidos
al abrir el título, sin aviso.

**De un capítulo**, del más fácil al más difícil. Se deciden ahí, así que se pueden volver a intentar
desde el título:

- **Cosecha completa.** Salvar las doce cajas posibles en «La última cosecha»: dos por cada
  uno de los seis canteros que no empiezan infestados, cosechados cuando ya maduraron y con
  las cajas en la antesala.
- **Boquete.** Ganar «El quinto golpe» después de que el casco cediera: desde el turno 20, una de las
  aberturas se hace el doble de ancha. Hay que aguantar en vez de sellar todo antes. Salió en unas 13 de 65.
- **Tierra quemada.** En «La última cosecha», dejar que el enjambre tome los ocho canteros y quemarlos
  todos, sin salvar ni una caja. Dejando que avance y empezando a quemar en el turno 6 salió en unas 130 de 148.
- **Licencia de conducir.** Cruzar el túnel de «La garganta» siempre a velocidad 5 o más, desde el primer
  turno, y sin un solo golpe al carro, ni con un escombro ni con un perforador. Un turno más despacio, o
  parado, ya no cuenta. Hay más de diez maneras de hacerlo, y ninguna es derecho: hay que ir de un lado al
  otro, tres veces o más (las busca `revisar_el_camino`, en `godot/tests/tunel.gd`). El señuelo sobre alguien
  a bordo lo arruina: el perforador afloja, y el carro se queda clavado detrás de su cola.
- **De un solo choque.** Matar al perforador mayor la primera vez que abre la garganta: que se
  estrelle una sola vez y quitarle toda la vida en ese mismo turno, sea el turno que sea. Son
  150 de vida y el choque le saca 14, así que hay que hacer 136 de daño en un turno. Una
  tripulación entera recién subida al carro hace unos 107, y 116 si sale todo bien: se llega
  con la gente crecida (unos dos puntos más en cada cosa) y casi todos al lado de la boca. Con
  seis o menos en total tiene un 25% menos de vida. Si ya partió la puerta de la bodega, no cuenta.
- **Bajo el árbol.** En «La última cosecha», que el perforador mayor aplaste a cuatro o más del
  enjambre al cruzar la sala. Un jugador automático que los amontona sin mucho cuidado lo logró en
  5 de 32 partidas.
- **Ni una columna.** En «La garganta», que el perforador mayor caiga sin haber roto ninguna columna
  ni la puerta de la bodega: solo se puede estrellar contra la espuma o contra el carro. Hay que
  llegar a la sala con espuma guardada: con tres cargas, el jugador automático lo logró en 13 de 16; sin
  guardar ninguna, nunca.
- **Coartada perfecta.** En «Puertas adentro», que Ibarra lea los cuatro registros, vuelva vivo y nadie lo
  descubra: si alguien ve la tarjeta y lo dice en voz alta, ya no. Salió en 31 de 43.
- **Llévame a mí.** En «La garganta», que el perforador mayor caiga habiendo embestido solo a la operadora
  (Clara, o Vera si tomó su puesto), y siempre porque se roció el señuelo ella misma. Si embiste una vez a
  otra persona, ya no. Salió en unas 15 de 145.
- **Yoyó.** En «El mismo cable», que la misma persona salga despedida al vacío y vuelva a la nave cinco
  veces, traída del cable. Repartidas entre dos no cuentan. Salió en 1 de cada 30, más o menos.
- **El aprendiz.** Defender «El quinto golpe» sin que nadie más que Nico derribe a un enemigo en el
  turno de la tripulación, y que Nico salga vivo. Los que caen al contraatacar no cuentan. Salió en
  14 de 48.
- **Pies de plomo.** Terminar «Todos arriba» sin despertar a ninguno de los 53 congelados. Romperlos
  mientras duermen no los despierta. Bajando Maidana y Nico salió en 6 de 6, en unos treinta y cinco turnos
  (medido antes de que el calor dependiera de la distancia).
- **No molestar.** Terminar «Todos arriba» con los 53 congelados enteros: ninguno despierto y ninguno roto. A los que
  ya estaban despiertos hay que matarlos igual, porque el montacargas no sube con ellos cerca. Se cruza el
  depósito entre todos, de a uno y sin encender la calefacción. Con Nico, el jugador automático lo logró en 11 de 12 partidas (en 28 a 37
  turnos); sin él, en 3 de 16 (ver «Dificultad medida», en el nivel 7).
- **Carga viva.** En «La sacudida», que en una misma descarga salgan por la compuerta cinco o más del enjambre, y
  nadie de la tripulación. Al jugador automático casi siempre le salen cuatro; cinco, en una de unas setenta partidas,
  sin buscarlo.
- **Mudanza.** Llevar al comedor las ocho cajas de suministros de «Puertas adentro», las cuatro salas
  enteras. Es el más justo de todos: salió en 1 de unas 180, con una baja; siete cajas sin perder a nadie,
  varias veces.

**De toda la campaña**, también del más fácil al más difícil:

- **Todos arriba.** Abrir las seis cápsulas en una misma campaña: las de Clara y Dante en «Deshielo», la de
  Robles cuando Ibarra lo despierta, y las tres de la cubierta helada. Da lo mismo lo que pase después con cada uno. Jugando normalmente
  sale solo; se pierde si alguien muere dormido, o si a Robles o a Dante no los despertó nadie.
- **El que las hace las paga.** Lanzar al espacio a quien robó la tarjeta en «Puertas adentro», y también a
  quien pierde en «Mantener encendido». Como Ibarra ya no está, en la mesa se levanta otra persona.
- **Del calabozo al timón.** Encerrar a Ibarra en «Puertas adentro», y en «Mantener encendido» seguirlo y
  ganar con él al frente.
- **Cinco bajo cero.** Despertar a cinco en la cubierta helada de «Todos arriba». Son tres, y Dante y Robles
  se suman solo si llegan dormidos hasta ahí: los dos los despierta alguien que tiene que faltar. Se llega
  si en «El quinto golpe» caen Ibarra y Maidana, y en «Deshielo» se abre una sola cápsula; o si la sala de
  «Deshielo» se pierde con los dos adentro.
- **Mente fría.** Llegar a «El mismo cable» con Quiroga como único sobreviviente, y con los otros
  diez a la deriva: a todos se los tiene que llevar el vacío, y ninguno puede morir de otra cosa.
  El camino es este: en «El quinto golpe», la primera racha se lleva a Noemí y a Maidana; en
  «Deshielo» se despiertan las tres cápsulas (Clara, Amparo y Dante); en «La última cosecha»,
  Clara queda del otro lado de la compuerta, y Vera toma su puesto; en «La garganta», Ibarra
  despierta a Robles, y todos menos el capitán siguen en la antesala cuando se abre; y Quiroga
  hace solo el descanso de «Puertas adentro». Se consigue al salir al casco.
- **Némesis.** Que a «Mantener encendido» lleguen solo Quiroga e Ibarra, cada uno en su bando. Se
  consigue cuando se rompe la mesa y empieza la pelea: da lo mismo qué conteste el capitán, a cuál de
  los dos se siga y quién gane después. Como en «Todos arriba» hay que despertar a los que quedan, la
  tripulación se termina de perder en «La sacudida», y ese capítulo lo tienen que cerrar entre los dos.
  Vera también cuenta: mientras viva Clara está a bordo sin pelear, y si Clara cae toma su puesto.
- **Hermanos.** Que Nico y Dante peleen en bandos distintos en «Mantener encendido», que se gane y
  que los dos terminen en pie. Si el capitán dice la verdad, cada uno decide por lo que cree, y los dos
  hermanos van siempre juntos; si se calla, cada uno decide por su lealtad, y ahí se pueden separar. Hay
  que llegar con uno que confíe en el capitán y otro que no: por ejemplo, con alguien que calle en la
  discusión del casco lo que llevan en la bodega. Jugando al azar pasa en una de cada quince campañas.
- **Capitán de nadie.** Que Quiroga se quede solo y que con Ibarra vayan cinco o más. Se consigue
  cuando se rompe la mesa. Jugando al azar pasa en una de cada ocho. Lucio se queda siempre con la
  misión: para que no quede nadie, tiene que haber caído antes.
- **Boca cerrada.** Que Quiroga esquive las cinco preguntas (la radio, la carga y el planeta en «El mismo
  cable», la bodega en «La sacudida» y la de la mesa), y que gane igual: que los suyos ganen la pelea, o que
  no lo desafíe nadie.
- **Huelga de hambre.** Terminar «La sacudida» con doce cajas o más en la despensa sin haber servido ni una
  ración. Con diez de la cosecha y la rama de Vera dando fruto se llega a quince; a cambio, todos
  empiezan cada capítulo con menos vida y el capitán pierde lealtad.
- **El último grumete.** Que Nico entre en la bóveda sin nadie más. Tiene que llegar solo a «Mantener
  encendido»: los que caen en esa pelea se levantan al final y entran también.
- **Lista completa.** Llegar a la bóveda con los trece vivos: la tripulación entera, los seis de las
  cápsulas y Vera, en una misma campaña.
- **Nadie lo sigue.** Lo contrario de «Capitán de nadie»: llegar con ocho o más además de Quiroga e Ibarra, callar la verdad
  en la mesa y que aun así todos se queden con el capitán. Se consigue cuando se rompe la mesa. Pide
  haber jugado bien toda la campaña: casi sin bajas y con todos confiando en él.
- **Nuevo oficio.** Terminar la campaña con tres oficios heredados desde la primera
  oportunidad: Greta cae en «El quinto golpe» y Nico toma su soplete; Clara cae antes de que
  termine «La última cosecha» y Vera toma su proyector; Noemí cae en «El quinto golpe» y Amparo
  toma su botiquín; y los tres llegan vivos a un final. El último paso **todavía no se puede
  cumplir**: la campaña no tiene final. Cuando lo tenga alcanza con marcarla (`termina: true` en
  la campaña).

Están en `src/data/logros.js`, con la pista y lo que pide cada uno; la cuenta, en
`godot/src/core/logros.gd` (lo que se cuenta jugando, en `cuentas`, dentro de la partida: ver `_contar` en
`game.gd`); el plano, en `godot/src/ui/plano_logros.gd`; y lo conseguido se guarda
en `user://logros.json`. Las insignias se modelan en 3D con `tools/arte/logros.py`
(necesita `bpy`, el módulo de Blender): un logro nuevo lleva ahí una función con su id, que dibuja la
suya, y el hueco negro sale solo de su silueta. El lugar se lo busca solo `tools/godot/plano.mjs`
al exportar los datos: las reparte en espiral desde el medio, mezcladas y sin que se toquen. Como el plano
no termina, siempre hay lugar.

## Curar, y la adrenalina

**Curar** nunca se hace de una: aunque haya un solo herido al lado, primero se abre el
mismo panel que antes de un combate, con cuánta vida va a recuperar, y recién ahí se
confirma. La médica cura a la tripulación y también **sostiene una cápsula dañada** (ver el
nivel 2): parada al lado de una, el menú le ofrece Curar igual que con un compañero.

**La adrenalina** es lo que queda cuando no hay médica. Si Noemí cayó (y Amparo no está despierta
para tomar su puesto), al empezar el
capítulo siguiente quien manda la autoriza: cada tripulante lleva **una dosis por mapa**, que
puede usar en sí mismo o en quien tenga al lado. Devuelve hasta 10 puntos de vida, gasta el
turno y no da experiencia. Quien despierta en ese mapa trae la suya. Una dosis también
**sostiene una cápsula dañada** desde la casilla de al lado (hasta 10 puntos, sin pasar de
su máximo): sin médica, es la única manera de repararla. Las cápsulas no llevan dosis. Con
la médica viva también se va a desbloquear, pero más adelante en la campaña (todavía no hay
capítulo que lo haga).

**Suministros.** Hay una casilla nueva, el armario de suministros: quien se pare encima
puede recoger **una dosis extra**. Sirve una sola vez y queda vacío. Está en el editor y en
las reglas, pero todavía no se puso en ningún mapa.


## El apoyo: la burbuja y el señuelo

Clara, la operadora de radio, es de **apoyo**: casi no pega (fuerza 3) y **no cura**. (Si
muere, su proyector lo toma Vera: ver «Los relevos».) En su
turno puede hacer una de dos cosas, a **5 casillas o menos** o sobre sí misma, y antes
de hacerla el juego muestra el mismo panel de confirmación que antes de un combate:

- **Burbuja láser.** Mete a un compañero, o a una cápsula, en una burbuja: **el próximo
  ataque no le hace nada** (todos los golpes de ese combate, también un contraataque o un
  lanzazo de Maidana que lo atraviese) y la burbuja se gasta. Si nadie lo ataca, se apaga
  sola al empezar el turno siguiente de la tripulación. El enjambre no la ve: ataca igual y
  pierde el ataque.
- **Señuelo.** Rocía a un compañero (no a una cápsula) con el aerosol con que se marcó la
  carga de la bodega. Hasta el turno siguiente, **todo bicho que lo tenga a su alcance lo
  ataca a él y a nadie más**: también los roedores, que dejan en paz a las cápsulas. Solo
  atrae al enjambre: a las personas (el otro bando, en el nivel 9) no les hace nada. Clara no
  sabe por qué el enjambre lo sigue; si llegó a usarlo, al final del nivel lo pregunta.

Al elegir una de las dos, la casilla de cada compañero al que le llega se pinta entera: violeta
para la burbuja, naranja para el señuelo. (Lo mismo, en verde, para curar y para la
adrenalina, y en celeste para conversar y para pasarse una caja.)

**Los usos están contados: tres burbujas y tres señuelos por capítulo**, para Clara y para Vera
cuando toma su puesto. Con la habilidad «Cargas extra» son cuatro de cada uno. El menú dice
cuántos quedan. La única excepción es «La garganta», donde el señuelo se recarga a mitad del
capítulo, al pasar del túnel a la sala.

Cada uso le da 8 de experiencia. Sus habilidades (ver «Experiencia») alargan el alcance,
suman cargas, hacen que la burbuja aguante dos ataques o lastime a quien la golpea, alargan sus
paredes de espuma, o la dejan moverse después de apoyar. Las reglas están en `godot/src/core/game.gd` (sección «el apoyo») y la
parte del enjambre, en `godot/src/core/ai.gd`.

En «La garganta» Clara suma una tercera cosa, la **espuma de sellado**, y el señuelo pasa a
ser el centro de la pelea (ver el nivel 4).

## Nivel 1: El quinto golpe

**La campaña empieza en el puente** (retratos, sin mapa): el capitán dicta la bitácora de la
*Candelaria* (registro 128, día 312), cada uno informa su estado y el capitán lo confirma en su
puesto. Ahí se presentan los seis y queda dicho lo que hace falta saber: que faltan once semanas
para la colonia, que la carga va sellada, que hay gente durmiendo congelada y que el enjambre ya
golpeó la nave cuatro veces. Ibarra está por decir algo cuando llega el quinto golpe, que no lleva
texto: se oye, la imagen se sacude y suena la alarma (`fx: 'golpe'`). Nico toma su espada por
primera vez. Es `script.intro`, en `src/data/nave1.js`.

El enjambre perforó el casco de la sala trasera en cuatro puntos y ya está adentro.

**Lo último que dice cada uno** si cae en este capítulo es propio de él: son las escenas
`cae-<id>` del guion, y se dice la primera línea cuya condición se cumpla (Ibarra habla distinto si
el capitán ya murió, y Greta si ya murió Nico). En un capítulo que no las tiene vale la de
`src/data/elenco.js`.

**Se gana** cuando las cuatro aberturas están selladas y no queda enjambre en la sala.
**Retirarse** también es una salida: las flechas del pasillo, detrás de la tripulación,
sacan a cada pieza del mapa. Cuando ya no queda nadie adentro, la sala se da por perdida y
el capitán pierde prestigio para el resto de la partida.

- **Aberturas.** Mientras una siga abierta, cada dos turnos entra por ella un cortador
  (hasta nueve bichos en la sala). Greta las sella desde la casilla de al lado; la del
  fondo lleva dos turnos.
- **Si Greta cae**, Nico deja la espada y toma su soplete: pasa a ingeniero de relevo.
  Sella igual, pero le lleva el doble de turnos (dos las aberturas chicas, cuatro la del
  fondo), hasta que sube un nivel y aprende Oficio. Se pierde así la única espada del grupo,
  que además es quien más iba a crecer. Si cae también Nico, ya no queda quien selle: hay
  que retirarse.
- **La descompresión** (en el código, la racha). La sala está perdiendo presión. Cada tres turnos, al final del turno, el
  aire sale de golpe. A quien no esté sobre un **anclaje** (las placas del piso, que
  sujetan las botas magnéticas) lo arrastra cuatro casillas hacia la abertura más cercana.
  A quien esté en la **zona de succión** (a dos casillas de una abertura), o el arrastre
  lo meta en ella, lo saca de la nave en esa misma racha. En la práctica, casi toda la sala
  es mortal fuera de un anclaje. Al enjambre no lo mueve. Los anclajes son pocos y están
  separados: la tripulación no puede pasar la racha amontonada. En las escaleras no hay
  anclajes. A quien la racha saca de la nave se lo ve ir primero hasta la abertura y recién
  ahí salir despedido; después se oye lo último que dijo.
- **El casco cede.** Si la abertura del fondo sigue abierta al empezar el turno 20, se
  ensancha: pasa a ser un solo boquete de tres casillas (las dos nuevas llevan un turno
  cada una). Ese boquete tira más fuerte y desde más lejos (arrastra seis casillas y saca
  de la nave a quien quede a tres o menos, contra cuatro y dos de las demás), por cada
  casilla nueva entra un perforador, y el tope de enjambre en la sala sube de nueve a
  dieciséis. El marcador lo avisa cuatro turnos antes. Todavía se puede sellar, pero a esa
  altura suele convenir retirarse: es para que nadie se quede en la sala cazando sin fin.
- **El aviso.** En el turno en que va a soplar suena la sirena y toda la sala queda en luz
  roja, con un haz que da vueltas como el de una baliza, desde que empieza el turno hasta que
  el viento termina. En ese rojo se encienden en cian los anclajes, y nada más: lo
  peligroso es toda la sala, no unas casillas sueltas. La sirena arranca fuerte y después
  sigue de fondo, más baja y espaciada, mientras se piensa. La primera vez, Greta y el capitán
  lo explican y de cada anclaje sale un haz de luz; si alguno de los dos ya cayó, el aviso
  lo da quien quede, con sus propias líneas, que cambian si quedan dos en la sala o uno solo
  (`en_sala_max:2`). Hasta ese aviso la interfaz no nombra la descompresión; después, el objetivo de arriba a la derecha cuenta cuánto falta. El menú de cada pieza dice qué le
  haría la racha donde está parada, y avisa también cuando solo la salva que un compañero
  esté en el camino (si ese compañero se corre, sale de la nave).
- **Alturas.** La sala tiene tres niveles (foso, repisa y pasarelas), unidos por
  escaleras. Cuerpo a cuerpo solo se golpea a la misma altura o a un escalón; la pistola no
  tiene ese límite.
- **La lanza de abordaje** golpea a las dos casillas que tiene delante: de lleno a la
  primera y la mitad a la segunda, sea quien sea. Con un aliado en el medio, lo hiere.

El enjambre: **cortadores**, rápidos y frágiles, que van a buscar a la tripulación, y un
**perforador**, grande y lento, que cuida la abertura del fondo.

A quién atacan: primero, a quien puedan matar; después, a quien más daño le hagan sin que la respuesta
los mate; si no hay, a quien sea. Quien tiene a alguien a mano ataca siempre, aunque el golpe no haga
nada o le cueste la vida. (Antes, si el golpe no hacía daño, se quedaban parados al lado.) Vale en todos
los niveles, salvo en el casco, que tiene su propia cuenta (buscan sacar a la gente de la nave).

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

Minutos después de la sala trasera. Lo que se escapó del enjambre va por los conductos
hacia la sala de relevo, donde duerme el resto de la tripulación. El capitán manda iniciar
el relevo: se despierta de a dos, uno que cubra y otro que pelee.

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
W . . K . Q . . K . . K . K . . W      T  tarima de deshielo
W . . K . Q . . K . . K . K . . W      P  cápsula tibia (Clara a babor, Dante a estribor)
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
V . . . . . . . G . . . . . . . V
W . . . . . . . . . . . . . . . W
W W W V W W W W W W W W W V W W W
```

El deshielo dura **ocho turnos** (cinco, si el jugador corta el ciclo: ver «Las decisiones
del jugador»). Al terminar el último, cada cápsula que siga entera se
abre y quien dormía adentro sale listo para pelear, por los conductos no entra nada más y
vuelve la luz. **Se gana** cuando, ya terminado el deshielo, no queda enjambre en la sala.

**De esta sala no hay retirada**: no tiene salida. **Perder todas las cápsulas de la tarima
es una derrota, pero no termina la campaña**: quien siga en pie sale corriendo solo, la puerta se
sella por fuera, la sala se da por perdida y el capitán pierde prestigio. Quedarse sin
tripulación sí es el final.

- **Las cápsulas** son piezas con vida (12, defensa 3) del lado de la tripulación: no se
  mueven, no esquivan y cortan el paso. La médica puede **sostener una cápsula dañada**
  (curarla) desde la casilla de al lado; sin médica, se la sostiene con una dosis de
  adrenalina. Si una se rompe en pleno deshielo, quien duerme
  adentro **muere**: es una baja definitiva, no se lo recupera más adelante. Si era Dante
  y Nico sigue en la sala, Nico reacciona.
- **Las cunas frías.** Robles y Duarte siguen dormidos en dos de las cunas del fondo
  (Robles no, si se lo trajo a la tarima; y Dante sí, si se despierta una sola cápsula). Al
  enjambre no le interesan y no corren peligro, pero si la sala se pierde quedan adentro: a ellos sí se los puede ir a buscar más adelante.
- **Los roedores** (6 de vida, 6 de movimiento) no pelean con la tripulación: van derecho a
  la cápsula más cercana y la muerden. Las bocas quedan a diez u once pasos de una cápsula:
  tardan dos turnos en llegar, pero llegan de cuatro lados.
- **Los conductos.** Mientras dure el deshielo, de cada uno que siga abierto sale enjambre
  al final del turno (hasta catorce bichos en la sala):

  | Entrada | Qué sale | Cada cuánto | Turnos para soldarla |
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
- **El registro del piso** está al fondo de proa, a una casilla del mamparo: pegado a él, el
  muro de adelante lo taparía y no se vería a simple vista. Al final del **turno 5** lo
  revienta un perforador, que sale a cazar. Soldado antes (dos turnos), aguanta. Que algo
  empuja desde abajo **lo nota Greta y nadie más** (ver «Lo que solo percibe cierto
  personaje»): con ella en la sala, al empezar el **turno 2** avisa, y desde ahí la
  pantalla Objetivo del menú dice cuánto falta. El marcador de arriba no: ahí va solo lo que
  hay que cumplir (los turnos del deshielo y las cápsulas). Con el ciclo cortado el deshielo termina antes de que reviente.
- **La penumbra resta puntería.** Mientras dura el deshielo, cuanto más lejos de la tarima
  está parado un tripulante, peor apunta: hasta dos casillas de la tarima no pierde nada;
  desde ahí, 6 puntos de acierto por casilla, hasta 30. Al enjambre no le afecta. El
  pronóstico del combate lo dice («Lejos de la luz: −18 de acierto»). Cuando vuelve la luz,
  se termina.
- **Las cunas** cortan el paso (dejan pasillos angostos entre ellas), pero son bajas: se
  dispara por encima. La consola del centro sí tapa los disparos.
- **La lanza de abordaje** también atraviesa cápsulas: Maidana tiene que mirar qué hay
  detrás del bicho al que le pega.
- **Si Greta cae**, igual que en popa, Nico deja la espada y suelda en el doble de turnos
  hasta que aprende Oficio.
- **Sin Noemí**, quien manda autoriza la adrenalina (ver más arriba).

**La luz.** No hay niebla de guerra ni se esconde nada una vez empezado el asedio. Cada
cosa que alumbra tiene su color: ámbar las cápsulas tibias, cian las cunas con alguien
dormido, rojo de alarma la boca de cada conducto abierto, y cada tripulante lleva su
lámpara. Un conducto soldado deja de respirar rojo y una cápsula rota deja un hueco oscuro
en la tarima.

**La cámara.** La sala se puede mirar desde los cuatro lados (Q y E), y los mamparos están
siempre levantados. Solo baja a un zócalo, un momento, el tramo que tapa algo que hace falta
ver: a quien esté parado justo detrás, la casilla del cursor, una caja, o las casillas adonde
puede ir la pieza que se está moviendo. Después vuelve a subir. Vale para todas las salas de
la nave; el túnel de «La garganta» es un corte y su lado de adelante va siempre bajo.

**Las cápsulas y las cunas** muestran a quien duerme adentro con la misma proporción
cabezona de las piezas: casco y visor oscuro tras el vidrio escarchado, sin cara.

### Las decisiones del jugador

Antes de entrar a la sala, todavía en el pasillo, el guion le pregunta al jugador. Cada
pregunta es un panel sobre la charla, con la opción que manda el protocolo ya señalada; lo
que se dice después depende de lo que se eligió. Si se salta la charla, las preguntas se
hacen igual.

- **Cuántas cápsulas se despiertan.** Solo se pregunta si en popa cayeron **dos o más**
  («La situación es desesperada… Quizás haya que saltárselo»). Con menos bajas vale el
  protocolo: dos.
  - **Una sola (Clara).** Hay un único punto que cuidar, y **una sola cápsula entibia
    menos la sala: salen menos roedores** (ver «El calor», más abajo). Dante sigue dormido
    en su cuna fría, a salvo: despertará más adelante, y nadie lo da por muerto.
  - **Dos (el protocolo).** Clara y Dante, una a cada lado de la consola.
  - **Tres.** También Robles, en un tercer muelle de la tarima: tres pares de manos al final
    y tres cápsulas que cuidar a la vez.
  - **Sin médica el orden cambia.** Si Noemí cayó en popa nadie va a poder curar, así que
    primero hace falta alguien de apoyo: **la primera cápsula es la de Clara; la segunda, la de
    Amparo**, que se hace cargo del botiquín y a la que hay que ir a buscar a la cubierta de
    carga; y la tercera, la de Dante. Con una sola despierta Clara; con dos (también cuando no
    se pregunta y vale el protocolo), Clara y Amparo; con tres, las tres. Dante y Robles siguen
    en sus cunas, y los despierta Ibarra en el nivel 4. El orden se fija al entrar a la sala: si la médica cae durante el
    asedio, ya no cambia.
- **Cuánto dura el deshielo.** Se pregunta siempre. Lo explica Noemí; sin médica, lo
  plantea otro.
  - **Ciclo completo: 8 turnos.** Quien despierta, despierta entero.
  - **Ciclo cortado: 5 turnos.** Hay que aguantar menos y el registro del piso no llega a
    reventar, pero quien despierta **pierde una cuarta parte** de su vida, fuerza,
    precisión, velocidad y defensa (redondeada hacia arriba, 1 como mínimo), **para toda la
    campaña**. Su ficha lo dice («Ciclo cortado»).

Las decisiones quedan en la partida guardada. En el guion son líneas `elige` (ver
`src/data/nave2.js`) y las aplica `decidir()` en `godot/src/core/game.gd`. El orden de las
cápsulas es el de `pods`, en `src/data/nave2.map.js` (y `pods_sin.noemi`, si falta la médica).

**El calor.** El enjambre viene al calor de las cápsulas. Con una sola en la tarima la
sala entibia menos y los conductos de roedores tardan un turno más entre uno y otro: en
todo el deshielo salen 17 roedores en lugar de 21. Los cortadores y el registro del piso
no cambian, y con dos o tres cápsulas todo sigue igual. Es `spawn.calor` en el mapa (un
número: `mas`), y cuenta la cápsula que se trajo aunque después se rompa.

### Lo que solo percibe cierto personaje

Hay cosas que nota una sola persona, y si esa persona no está, nadie las nota:

- **Lo que empuja bajo el registro del piso** lo percibe Greta, que conoce cómo suena una
  chapa que está por ceder. Sin ella en la sala, al empezar el turno 2 alguien dice
  «¿Oyeron eso? Un golpe sordo. Vino de abajo», y nada más: nadie sabe qué es, la
  pantalla Objetivo no cuenta cuánto falta y nadie propone soldarlo. El registro revienta igual.
- **Que el enjambre siga rascando el piso** con las cápsulas ya frías, al final del nivel,
  también es de Greta. Sin ella nadie pregunta qué hay debajo de la sala, y el capitán no
  tiene que nombrar la bodega.
- **El señuelo** es de Clara: solo si llegó a usarlo pregunta, al final, con qué marcaron
  la bodega.

En el mapa es `sense` (en el conducto) y en el guion, líneas que tienen una sola voz
posible. El simulador del guion las marca con una estrella.

### Lo que viene del nivel 1

Al terminar la sala trasera (asegurada o perdida) el juego ofrece seguir al capítulo 2, y
la sala de relevo se juega con lo que quedó:

- **Quien cayó, no está.** Los diálogos se arman con quien quede: cada línea tiene a quién
  le toca decirla y, si esa persona ya no está, la dice otra o se saltea.
- **Niveles, experiencia y habilidades** pasan tal cual. La vida empieza completa.
- **Sala trasera perdida:** lo que quedó adentro llega antes. El nivel empieza con dos
  roedores y un cortador más ya en la sala.
- **Prestigio del capitán:** si lo perdió, ya no es él quien reparte las dos puntas de la
  sala: lo hace Ibarra, y el capitán acata.
- **Sin Greta**, Nico llega ya como ingeniero de relevo (y con Oficio, si lo aprendió).
- **Sin Noemí**, se autoriza la adrenalina, que también sostiene una cápsula dañada.
- **Con dos bajas o más**, se puede saltar el protocolo: una, dos o tres cápsulas.

El capítulo 2 también se puede elegir suelto desde el título: sin partida anterior, se
juega con la tripulación entera y la sala trasera asegurada. Volver a jugar un capítulo
borra lo que venía después de él.

De este nivel pasa al siguiente quién despertó (y si despertó de un ciclo cortado, con
sus números ya rebajados), quién sigue dormido porque no se lo despertó, quién murió en su
cápsula (cuenta como un caído más), si la sala se perdió (y el prestigio que eso cuesta, y los tres de las
cunas frías que quedaron adentro) y quién cayó. Si Nico cayó, Dante pregunta quién dio la
orden. Si es Dante el que cae, despierto o en su cápsula, Nico reacciona, y al revés; de
eso depende la lealtad de cada uno al capitán (ver «Los hermanos»).

### Diálogos

- **Antes de entrar** (retratos, sin mapa). El recuento en el pasillo de popa, Nico que
  pregunta cuánto falta para la colonia («once semanas»), Ibarra que pide ayuda por radio y
  el capitán que contesta que la radio de largo alcance no responde desde antes del
  abordaje. Suena la alarma de los conductos.
- **Las decisiones**, todavía en el pasillo: cuántas cápsulas (con dos bajas o más) y
  cuánto dura el ciclo. Quien manda dice lo que se eligió.
- **En la sala, con luz.** Se inicia el relevo. Ibarra espera algo de la operadora (que
  alguien los escuche) y discute que el teniente siga dormido (si no hubo que decidirlo); el
  capitán contesta que en la nave ya hay quien manda. Noemí avisa que puede sostener una cápsula dañada.
- **El apagón.** Se corta la luz, y se reparten las puntas: un grupo mira a popa y el otro
  a proa.
- **El registro**, al empezar el turno 2, si está Greta. Sin ella, **un ruido** que viene de
  abajo.
- **Al abrirse las cápsulas.** Dante pregunta por Nico. Clara pregunta quién la relevó en la
  radio y dice lo que trae. Robles, si se lo despertó, pregunta quién está al mando y se pone
  a la orden de quien se lo diga. Con el ciclo cortado, a alguno le pesan los brazos.
- **Con todas las cápsulas rotas.** «Fuera todos. Sellen la puerta por fuera.»
- **Con la sala limpia** (retratos, sin mapa). Greta nota que las cápsulas ya están frías y
  el enjambre sigue rascando el piso. Debajo está la bodega. «Carga para la colonia», dice
  el capitán. Clara pide ver la radio de largo alcance («Las radios no dejan de responder
  solas, capitán») y, si usó el señuelo, pregunta con qué marcaron la bodega.

Los carteles del centro de la pantalla (el turno, «El enjambre», una cápsula rota) se
quedan hasta que el jugador sigue con espacio, Enter o un toque. Arriba ya no salen avisos
de quién cayó: eso lo cuenta la última línea de cada uno.

Toda la tripulación habla en español neutro: `godot/tests/deshielo.gd` revisa palabra por
palabra que no se cuele ningún voseo.

**Con pocos vivos.** Los siete niveles se pueden jugar con cualquiera que quede, aunque sea uno
solo. Una línea no se dice si no hay a quién decírsela: `solo` (no queda nadie más despierto),
`queda_uno`, `despiertos_max:n` y `otro: true` (a lo que se acaba de decir contesta alguien que no
sea quien habló). Quien se queda solo no da órdenes ni hace preguntas: anota en la bitácora.
`tools/guion/prueba.mjs` arma miles de elencos al azar y revisa que nadie se conteste solo ni le
hable a quien ya no está, y `godot/tests/solo.gd` juega la campaña con el capitán y nadie más.

### Dificultad medida

Con el bot de `godot/tests/deshielo.gd` (reparte a la tripulación alrededor de las
cápsulas, mata primero al roedor que tiene una cápsula a tiro, la médica también sostiene
las cápsulas, nadie sale de la luz a soldar y no planea más de un turno), en 200 partidas
por caso:

| | Tripulación entera | Sala trasera perdida | Sin Greta | Sin Noemí (adrenalina) |
|---|---|---|---|---|
| Sala asegurada | 98% | 78% | 66% | 62% |
| Sala perdida | 3% | 23% | 35% | 38% |
| Se abren las dos cápsulas | 83% | 44% | 24% | 29% |
| Se abre una sola | 15% | 34% | 42% | 34% |
| No se abre ninguna | 3% | 23% | 35% | 38% |
| Bajas por partida | 0,20 | 0,70 | 0,47 | 0,49 |
| Turno medio de la victoria | 10,6 | 11,0 | 12,2 | 11,1 |

(Los porcentajes están redondeados, por eso alguna columna suma 101.) El bot no pierde por
quedarse sin tripulación en ningún caso: cuando pierde, es porque le rompen las dos
cápsulas. Lo que se hizo en popa pesa, y perder a la médica pesa lo mismo que perder a la
ingeniera: la adrenalina también sostiene una cápsula, pero es una sola dosis por persona.
Cortar el ciclo es la salida en los dos casos.

**Con las decisiones.** El mismo bot, que además sostiene con adrenalina la cápsula que baja
de media vida y, si despierta Clara, cubre con una burbuja lo que esté amenazado:

| | Sala asegurada | Se abren todas | Bajas por partida |
|---|---|---|---|
| Tripulación entera, ciclo cortado | 100% | 99% | 0,05 |
| Sala trasera perdida, ciclo cortado | 100% | 94% | 0,33 |
| Sin Greta, ciclo cortado | 99% | 77% | 0,09 |
| Sin Noemí, ciclo cortado | 100% | 89% | 0,20 |
| Sin Ibarra ni Maidana, el protocolo | 4% | 1% | 0,67 |
| Sin Ibarra ni Maidana, una cápsula | 59% | 59% | 1,19 |
| Sin Ibarra ni Maidana, una y ciclo cortado | 97% | 97% | 0,23 |
| Sin Ibarra ni Maidana, tres cápsulas | 13% | 1% | 0,93 |
| Sin Ibarra ni Maidana, dos y ciclo cortado | 72% | 18% | 0,79 |
| Sin Ibarra ni Maidana, tres y ciclo cortado | 99% | 19% | 1,10 |

El ciclo cortado es la salida segura, y se paga durante toda la campaña. Con dos bajas en
popa (y son los dos lanceros) el ciclo completo con dos o tres cápsulas casi no se
sostiene. **Asegurar una sola** es la otra salida: despierta uno solo, pero entero. Sin la
regla del calor el bot la sacaba el 14% de las veces, porque todos los roedores iban a la
misma cápsula; con 17 roedores en lugar de 21 la saca el 59% (con 14 roedores, el 84%: por
eso quedó en 17). Acortando el ciclo, tres cápsulas rinden más que dos (en una de cada
cinco se abren las tres; a cambio, Robles recién despierto cae en una de cada cuatro).

**El muro.** Con una sola cápsula y cuatro tripulantes se pueden ocupar sus cuatro
costados: los roedores no tienen por dónde morderla, y mientras haya cápsulas no atacan a
la gente. Un bot que arma el muro y no se mueve de ahí (`muro`, en `deshielo.gd`) abre la
cápsula el 79% de las veces y gana el 60%, igual que el que se mueve, pero lo paga caro: casi
3 bajas por partida contra 1,2, y en una de cada cinco se queda sin nadie. Lo que lo rompe
son los cortadores y el perforador: cuatro quietos, la médica en un costado sin poder curar a
nadie (los otros tres le quedan en diagonal), y cuando cae uno se abre el hueco. Una persona
juega mejor que los dos bots (cierra el muro cuando llegan los roedores y sale a cazar entre
medio), así que los números de arriba son un piso, no lo que le va a pasar a quien juegue
bien.

Salir de la luz a soldar es caro. Un bot que manda a la ingeniera sola hasta el registro
del fondo gana menos (87% con la tripulación entera, 33% con la sala trasera perdida) y la
pierde casi siempre en el segundo caso. Una persona puede hacerlo mejor (acompañarla,
elegir el momento), pero la sala está armada para que no sea gratis.

Quién cae: con la tripulación entera, Greta (8%), Clara recién despierta (6%) y Nico (4%),
más por el perforador del registro que por los cortadores. Con la sala trasera perdida, Greta
(31%), Noemí (20%) y Nico (14%). Es un bot sencillo: estos números son una referencia y no un pronóstico.

Las reglas están en `godot/src/core/game.gd` (secciones «la nave: el deshielo» y «la
adrenalina»), el paso de un capítulo al otro en `legado()` y en `godot/src/main.gd`, y se
prueban con `godot/tests/deshielo.gd` (reglas y bot) y `godot/tests/relevo.gd` (por la
interfaz).

## Nivel 3: La última cosecha

Dos días después de Deshielo. En el puente, Ibarra lleva la cuenta de las alarmas: en todo el
viaje el enjambre tocó el casco cuatro veces; desde el abordaje de popa, nueve. Le pregunta
al capitán por qué, y el capitán no contesta. Todavía no es desconfianza: es una pregunta
sin respuesta. Los corta una alarma principal que nadie había oído nunca. La da **Vera**, la
agrónoma, desde la sala de agricultura: la plaga entró en los cultivos.

Es el **punto de no retorno** de la campaña: la sala no se puede salvar, y desde ahí la nave
no produce más comida. Lo que se decide es cuánta sale.

```
H H H H H H H H H H H H H H H H H H H H H H H     1  cantero sano     2  cantero infestado
H H H 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 H H H     5  el árbol         +  torre de brotes (tapa los tiros)
H H 0 2 2 2 2 0 0 1 1 1 1 1 0 0 2 2 2 2 0 H H     9  el umbral del arco: ahí baja la compuerta, y no salva
H 0 0 2 2 2 2 0 0 1 1 1 1 1 0 0 2 2 2 2 0 0 H     8  la antesala: lo que llega está a salvo
H 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 H     &  Vera, con su tablero (?)
H 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 H
H 0 1 1 1 1 0 + 0 0 5 5 5 0 0 + 0 1 1 1 1 0 H     arriba:   maíz (infestado) · trigo · frijoles (infestado)
H 0 1 1 1 1 0 0 0 0 5 5 5 0 0 0 0 1 1 1 1 0 H     al medio: tomates · el árbol · papas
H 0 1 1 1 1 0 + 0 0 5 5 5 0 0 + 0 1 1 1 1 0 H     abajo:    espinaca · calabazas · zanahorias
H 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 H
H 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 H
H 0 0 1 1 1 1 0 0 1 1 1 1 1 0 0 1 1 1 1 0 0 H
H H 0 1 1 1 1 0 0 1 1 1 1 1 0 0 1 1 1 1 0 H H
H H H 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 H H H
H H H H H H H H H H 9 9 9 H H H H H H H H H H
H H H H H H 8 8 8 8 8 8 8 8 8 8 8 H H H H H H
H H H H H H ? & 8 8 8 8 8 8 8 8 8 H H H H H H
H H H H H H H H H H H H H H H H H H H H H H H
```

Lo contrario del dormitorio a oscuras: una sala grande (23 por 18), verde y a plena luz,
con un árbol más viejo que la nave en el medio y ocho canteros alrededor.

El árbol es enorme a propósito: la copa sobrepasa los muros, da sombra a media sala y tapa
el trigo entero. No molesta para jugar porque se abre, hoja por hoja, donde haya alguien
parado, donde esté el cursor (muestra el cantero completo), sobre las casillas marcadas y
sobre el camino del perforador.

### La plaga y los canteros

Con cada cantero hay que elegir, y la gente no alcanza para todos:

- **Defenderlo.** Con alguien de la tripulación parado adentro, no se infesta.
- **Cosecharlo.** Quien termina el movimiento en un cantero sano puede cosecharlo (gasta el
  turno). Maduro da **dos cajas**, verde da una, y queda vacío. El trigo ya está maduro; los
  tomates maduran en el turno 3, las papas en el 4, las zanahorias en el 5, la espinaca en el
  6 y las calabazas en el 7. Cada cantero lleva un cartel con su nombre y lo que rinde.
- **Quemarlo**, si ya está infestado. Puede hacerlo cualquiera, en un turno, desde la casilla de
  al lado o parado adentro. El fuego le hace 8 de daño a todo el que esté sobre el cantero:
  a los bichos, a la tripulación y a quien lo prende. Conviene quemarlo desde afuera; si
  alcanza a alguien de los propios, el juego avisa a quién y cómo queda antes de confirmar.

Un cantero sano con un bicho adentro al final del turno queda **mordido**; si al final del
siguiente sigue igual, se **infesta**, y desde ahí suelta un bicho cada dos turnos. Los
roedores van al cantero sano más cercano; los demás salen a cazar.

Las cajas funcionan como en «Puertas adentro»: quien carga una no pelea y camina un paso
menos, y se la puede pasar a un compañero, o al revés: quien se para al lado de alguien que
lleva una puede **tomarla**. **Cuenta la que llega a la antesala**, en el piso o en brazos: no
hace falta soltarla.

**El umbral del arco no es la antesala.** Ahí es donde baja la compuerta: no se puede dejar
una caja, y quien se quede parado ahí cuando se cierra no se salva. En el piso va rayado, en
ámbar del lado de la sala y en verde donde empieza lo seguro.

**Con cinco tripulantes o menos** hay menos plaga: arranca con cuatro bichos en lugar de
seis, no pasan de ocho a la vez (en lugar de trece), los canteros sueltan uno cada tres
turnos y por el hoyo sube uno por turno en lugar de dos.

### El perforador mayor

No es una unidad: no se lo puede atacar. En el **turno 6** tiembla el piso y se oye algo
grande del otro lado del casco: nada más, ni marcas ni cuenta. En el **8** rompe el casco y se
asoma detrás del árbol; a quien esté ahí lo empuja a un costado, sin lastimarlo. Recién
entonces, cuando Vera grita para dónde va a caer el árbol, se marca por dónde va a cruzar (el
piso rajado) y dónde va a caer (sombra y hojas). Al final de ese turno cruza la sala, golpea
el árbol (que cae para el lado de las papas), arrasa todos los canteros y se va por el piso. A quien esté en el camino le saca 10 de vida y lo tira a un costado, sin
matarlo: no va por ellos. Si antes del turno 6 ya no queda ningún cantero que cuidar, todo se
adelanta.

Desde ahí la sala pierde aire y quedan **cuatro turnos** para volver a la antesala, mientras
por el hoyo siguen subiendo bichos. Después la compuerta se cierra y **quien siga adentro, o
en el umbral, muere**. En el último turno, si falta alguien, el juego lo pregunta antes de terminar.

### Vera, y para qué sirve

Nunca durmió: cuida lo que se come, y desde el abordaje de popa estaba encerrada con sus
plantas. Por eso no había aparecido. Mientras Clara
viva (o siga dormida) **no pelea**, no está en el tablero como pieza y no puede morir. Si
Clara muere, toma su puesto al terminar este capítulo (ver «Los relevos»). En la sala verde
hay aire y anda con la cabeza descubierta; de «La garganta» en adelante lleva casco, en su
pieza y en su retrato (`veraCasco`). Además:

- **En la sala**, mira los canteros desde la antesala: al tocarla dice cuál corre más
  peligro, cuál conviene cosechar y dónde va a nacer algo.
- **En el resto de la campaña, lleva la despensa.** Lo que se salvó es toda la comida que
  queda. Antes de cada capítulo reparte: la **ración entera** gasta dos cajas y todos juegan
  ese capítulo con 3 más de vida; la **media** gasta una y no cambia nada; **nada** no gasta,
  pero todos empiezan con 4 menos de vida. Con la despensa vacía no hay qué elegir.
- **La rama del árbol**, que se decide una sola vez, al final de este capítulo: que dé
  **fruto** (una caja más antes de cada capítulo), **medicina** (una dosis de adrenalina para
  cada uno en cada capítulo) o **aire** (una casilla más de movimiento en los dos primeros
  turnos).

### Cómo termina

Con la compuerta cerrada, Vera cuenta las cajas. Hay algo que no entiende: el perforador
cruzó el trigo sin probarlo. Siguió de largo, hacia abajo. «Debajo de esto está la bodega.»
Todos miran al capitán, y el capitán mira el hoyo.

La desconfianza va de a poco: en este capítulo Ibarra **pregunta**; en el 4 ve que la bodega
solo responde a la tarjeta del capitán; en el 5 se la lleva.

### Dificultad medida

El bot de `godot/tests/cosecha.gd`, 12 partidas por caso. Los cuatro primeros, con la
tripulación entera, Clara y Dante:

| Cómo juega | Cajas a salvo | Bajas por partida |
|---|---|---|
| Cosecha cada cantero cuando madura (o si lo están mordiendo) | 5,1 | 0,8 |
| Cosecha todo lo que puede desde el primer turno | 3,8 | 0,8 |
| No cosecha nada hasta que tiembla | 3,3 | 0 |
| Solo pelea y quema | 0 | 0,1 |
| Cuando madura, sin Greta ni Noemí y con las tres cápsulas | 5,2 | 0,8 |
| Cuando madura, sin Ibarra, Maidana ni Noemí y con Clara sola | 2,1 | 0,9 |

Siempre llega alguien a la antesala, en 10 a 12 turnos. Desde que quema cualquiera, y no solo
quien lleva el soplete, hay la mitad de las bajas o menos (antes, entre 1,3 y 2,8 con la
tripulación entera). El último caso es el de la regla de «con cinco o menos»: sin ella se
perdía el 17% de las partidas y salía menos de una caja. Las doce cajas del logro entran en el
tiempo que hay (un plan a mano, sin enjambre que moleste, las guarda todas en el turno 11). Es
un bot sencillo (no se releva para defender ni pasa cajas en cadena): los números son una
referencia, y las bajas de una persona deberían ser bastantes menos.

Las reglas están en `godot/src/core/game.gd` (secciones «la cosecha» y «la despensa»), el
mapa en `src/data/cosecha.map.js`, el guion en `src/data/cosecha.js`, y se prueban con
`godot/tests/cosecha.gd` (reglas y bot) y `godot/tests/huerta.gd` (por la interfaz).

## Nivel 4: La garganta

La primera batalla contra una sola cosa: el perforador mayor que arrasó la sala de
agricultura. Va por debajo del piso, masticando las cuadernas de la nave, y va derecho a la
bodega. El capítulo son **dos mapas seguidos**: primero se lo persigue por el túnel que
abre, en un carro, y después se lo enfrenta en la antesala de la bodega.

**Cómo empieza.** Con los cascos puestos, al borde del hoyo donde estaba el árbol. Vera
ofrece el carro de la cosecha, reparte la comida, y Clara muestra lo que trajo: espuma de
sellado y el señuelo. Después se decide **quiénes suben**.

### Quién va, y quién no

- **Clara va siempre** (o Vera, si Clara murió; o, si no queda ninguna de las dos, quien
  cargue con la mochila de la operadora: rocía y echa espuma, pero no sabe hacer la burbuja).
- **Los otros tres los elige el jugador.** Si caben todos los que quedan, no se pregunta.
- **Ibarra no sube**: va a buscar otra bajada. Si Ibarra murió, la busca Maidana. A mitad de
  la persecución avisa por radio que lleva refuerzos y, si Robles sigue dormido, que antes
  pasa por la sala de relevo a despertarlo (a Dante, si Robles no está y el dormido es él).
  Cómo lo dice depende del **prestigio del capitán**; que despierte y llegue, no:
  - **Sin salas perdidas y con menos de dos muertos**, le pide autorización, y el capitán se
    la da sin que haya nada que elegir. Al final, Robles sabe que la orden era suya.
  - **Con una sala perdida o dos muertos o más**, no pregunta: avisa que lo despierta, «con la
    mía» cuando el capitán pide la autorización, y le recuerda lo que se perdió con la suya.
  - **Sin capitán**, lo decide y nadie se lo discute.
- **Llegan todos juntos** a la sala grande, por la escalera de servicio, cuando el carro ya
  está adentro: quien fue por refuerzos, los que no subieron y quien despertó.
- **Sin Ibarra ni Maidana** nadie va por refuerzos: los que quedaron arriba bajan igual,
  pero Robles sigue dormido.

### Parte 1: el túnel

```
= = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = =
~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ = = = ~ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ = = ^ ^ ^ ^ ^     =  las paredes
~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^     C  el carro
~ C C C ~ ~ ~ ~ ~ P P P P P P P P P P P ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^     P  el perforador
~ C C C ~ ~ ~ ~ ~ P P P P P P P P P P P ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^     ^  la nave, entera
~ ~ ~ ~ ~ ~ ~ ~ ~ P P P P P P P P P P P ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^
~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^
~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ^ ^ ^ = = = ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^
= = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = =
```

- **El túnel lo abre el perforador, a la vista.** Por delante de su cabeza no hay túnel: está
  la nave, entera, con sus caños, sus conductos y sus vigas. En cada turno avanza, la nave se
  le deshace en la boca, y lo que queda detrás es el túnel. El carro no puede pasarlo por un
  costado: si llega hasta el frente, se frena ahí (sin lastimar a nadie).

- **El carro lo maneja el jugador**, una vez por turno, sin gastarle el turno a nadie (la
  tecla C, o el menú del mapa). Se elige una casilla de llegada: ahí está dicho a qué
  velocidad va y de qué carril a qué carril. Puede ganar hasta 2 de velocidad por turno o
  perder hasta 3, con un tope de 6. Despacio dobla dos carriles; desde 5, uno solo. Si no se
  lo maneja, sigue derecho.
- **Al final del túnel** la última marca, en verde, es la entrada de la sala: de ahí no se
  puede pasar, por rápido que se venga. Al llegar se entra en el momento, sin esperar a que
  actúen los demás; lo que haya que soldar en el túnel va antes.
- **A los bichos chicos los aplasta.** Contra un escombro se clava: 3 de daño a cada uno de
  los que van arriba (nunca los mata) y se pierde toda la velocidad. A un perforador común le
  hace 30 de daño, pero también lo frena.
- **Los que van arriba** pelean, curan y sellan desde su lugar, y pueden cambiar de lugar
  dentro del carro. Nadie se baja. La baranda les quita 1 al daño que reciben.
- **Es siempre el mismo.** Mide lo mismo cuando cruza la sala de agricultura, en el túnel y en
  la sala grande: la cabeza, siete anillos y la cola, unas once casillas de punta a punta. La
  medida está en un solo lugar, `godot/src/render/perforador.gd`.
- **El perforador** va adelante: 5 casillas por turno, o 3 si alguien lleva el señuelo
  encima, porque afloja para buscarlo (lo avisa quien lo maneja, apenas entra el carro). Los señuelos que
  se gasten acá no faltan después: en el carro hay repuesto, y al llegar a la sala están todos otra vez. A su paso deja escombro, bichos y **grietas**, siempre en los
  mismos lugares. El escombro cae en **cuatro montones, uno de cada lado por vez**, y cada uno se ve un
  turno antes de llegar: hay que ir esquivándolos de una pared a la otra, y de paso arrimarse a las
  grietas, que también se abren de los dos lados. Si
  llega al final antes que el carro, empieza a golpear la puerta de la bodega: cada turno de
  más es un golpe.
- **Lo que los persigue.** Al final de cada turno aparece por detrás del carro un bicho más
  (tres de cada cinco son mosquitos; los otros, un cortador y un roedor), haya o no grietas
  abiertas, hasta ocho a la vez. Sellar bien ya no alcanza para viajar tranquilos, y a quién se
  sube importa: con gente que aguante casi no hay bajas en el túnel; con Nico y la médica, sí.
- **Las grietas** se sueldan a 2 casillas del carro, con el soplete de Greta (o de Nico), o
  se tapan con espuma. Mientras siguen abiertas, sueltan un bicho cada tres turnos. **Con
  seis abiertas a la vez la nave se parte** y se pierde la partida (nueve, si ya no queda
  nadie que pueda sellar). Las que queden abiertas siguen rajando hasta la sala.

### Parte 2: la sala grande

```
{ { { { { { { { { { { { { { { { { { { { { { { { {             {  mamparos     |  columna (seis)
{ , , , , , , , , , , , , , , , , , , , , , , , {             :  la boca del túnel
{ , , , , , , , , , , , , , , , , , , , , , , , {             [  la puerta de la bodega
{ , , , , , | , , , , , , , , , , | , , , , , , {             C  donde queda el carro
{ , , , , , , , , , , , , , , , , , , , , , , , {             P  el perforador (3 por 3)
{ , , , , , , , , , , , | , , , , , , , , , , , {             }  la compuerta de servicio
{ , , , , , , , , , , , , , , , , , , , , , , , { { { { {     e  la esclusa, y s la segunda
: C C C , , , , , , , , , , , , , , , , P P P , [ e e e s        puerta: no se ven hasta que
: C C C , , , , , , , , , , , , , , , , P P P , [ e e e s        cede la primera
: , , , , , , , , , , , , , , , , , , , P P P , [ e e e s
{ , , , , , , , , , , , , , , , , , , , , , , , { { { { {
{ , , , , , , , , , , , | , , , , , , , , , , , {
{ , , , , , , , , , , , , , , , , , , , , , , , {
{ , , , , , | , , , , , , , , , , | , , , , , , {
{ , , , , , , , , , , , , , , , , , , , , , , , {
{ , , , , , , , , , , , , , , , , , , , , , , , {
{ { { } } { { { { { { { { { { { { { { { { { { { {
```

El perforador tiene 150 de vida y **la coraza no deja pasar ningún golpe**. Si nadie lo
llama, golpea la puerta de la bodega, que aguanta siete. Hay una sola manera de herirlo:

- **El cuerpo ocupa lugar.** Queda tendido por donde vino, de tres casillas de ancho, y si no
  entra derecho dobla: entre las columnas, contra una pared o sobre sí mismo. Nadie pasa por
  encima. Al acomodarse corre a la tripulación a un costado, sin lastimarla, y aplasta a los
  suyos. **La cabeza sigue la línea del cuerpo:** queda mirando hacia donde corría, también
  si rozó la columna con el costado, y el cuerpo dobla de a poco, nunca de golpe en el cuello.
- **La carnada.** Con el señuelo encima de alguien, al terminar el turno el perforador corre
  hacia esa persona en línea recta. Si en el medio hay **una columna**, después de tres
  casillas de carrera o más, se estrella: pierde 14 de vida y pasa el turno siguiente
  **aturdido, con la garganta a la vista**. Ahí entran todos los golpes. Mientras se elige a
  quién rociar, el tablero muestra el camino que va a hacer y cómo termina.
- **Dónde pegarle.** En **las tres casillas que ocupa la boca**, delante de su cuerpo, que se
  encienden en el piso mientras está aturdido. Vale igual cualquiera de las tres, así que hay
  lugar para que lo ataquen varios a la vez. Con la coraza cerrada nadie se para ahí, y a
  quien esté cuando llega se lo lleva por delante.
- **El precio.** El señuelo llama a todos: mientras dure, el enjambre entero va por la misma
  persona. Y si la carrera no choca con nada, a quien persigue le hace 14 de daño, y 8 a
  quien se le cruce.
- **Los mosquitos.** Tienen Paso ligero, la misma habilidad que puede aprender Nico (en la ficha sale su
  insignia): pasan entre la tripulación. Se mueven 8 y se curan lo que muerden.
  Contra una burbuja láser no sacan nada.
- **La espuma.** Cuatro cargas para todo el capítulo. Tapa una grieta de una vez, o levanta
  una **pared de tres casillas** que dura tres turnos: corta el paso, y si el perforador se
  estrella contra ella también se aturde, aunque le duele menos (8). También choca contra el
  carro. Con la habilidad «Pared larga», cinco casillas y cuatro turnos. Sale de través
  a quien la echa, pero **se la puede girar antes de echarla**, con lo mismo que gira la cámara (Q y
  E, L1 y R1) o con el botón «Girar»; queda así aunque se cambie de casilla.
- **El límite.** Son seis columnas y cada una aguanta **un solo choque**: al caer abre una
  grieta. Usarlas todas parte la nave si nadie suelda. Si el perforador muere de ese choque
  la columna cae, pero no se abre ninguna grieta: ya no habría turno para sellarla.
- **Clara hace una cosa por turno**: burbuja, señuelo o espuma.
- **El enjambre no se corta.** En la sala esperan cuatro mosquitos y dos cortadores, y por la
  boca del túnel entra uno por turno, y cada dos turnos uno más, hasta trece a la vez.
- **Con media vida se enfurece**, y por la boca del túnel entra otro más por turno.

### Si cede la puerta

Al séptimo golpe el perforador **atraviesa la puerta con la cabeza**, choca contra otra, más
adentro, y el cuerpo no le pasa: queda trabado, y ya no corre ni golpea a nadie. En ese momento
suena una alarma que nadie conocía y se cumple una orden que el capitán tenía cargada: **la
antesala se abre al vacío a los cinco turnos**.

- **Hay que salir por la compuerta de servicio**, abajo a la izquierda, marcada con flechas
  verdes. El objetivo dice cuántos turnos quedan y cuántos faltan salir. El enjambre sigue
  entrando.
- **Quien quede adentro sale con la sala**, y en «El mismo cable» su cuerpo sigue a la nave.
  Antes, cada uno dice lo suyo por la radio. Nadie culpa al capitán: creen que no se podía parar.
- **Se podía.** Si Quiroga va a salir y todavía queda gente adentro, el juego lo pregunta:
  «Quiroga puede detener la apertura con su tarjeta». Dice quiénes quedan.
  - **Dejar que la sala se abra.** Sale, y la cuenta sigue. Cuando le preguntan si no había
    manera de pararla, contesta «Ya no»; si salieron todos, «No».
  - **Detener la apertura.** La compuerta se cierra con él adentro, las flechas y la alarma se
    apagan, y ya no hay retirada. Quedan **cuatro turnos** para matar al perforador antes de que
    tire la segunda puerta. Empuja, y al hacerlo se le separan las placas: se le puede pegar en
    todos los turnos, a los dos costados del cuerpo y en la cola, en las casillas marcadas. Vale el
    daño que ya tenía. Si tira la segunda puerta, **se pierde la partida**, y no se cuenta qué
    había en la bodega. Si muere, la sala se salva.
- **Sin el capitán en la compuerta no hay pregunta.** Si murió, nadie sabe que se puede. Si no
  llega a salir, lo que tenga adentro la sala se va con él, y la campaña sigue con quien haya
  salido.
- Si la puerta cede **con el carro todavía en el túnel**, no hay cuenta: no hay nadie en la sala.

### Cómo termina

- **Cae el perforador, y no queda enjambre en la sala.** Con él muerto ya no llega nadie más,
  ni por el túnel ni por las grietas, pero hay que matar a los que quedaron: el objetivo pasa
  a ser «Limpiar la sala». Cruzó media nave, los tuvo al lado una y otra vez, y murió mirando
  esa puerta. «Tenía el casco abierto detrás. No quería salir. Quería entrar.» Ibarra
  pregunta qué hay en la bodega: «Suministros para una colonia».
- **La antesala se abre al vacío**, porque cedió la puerta y nadie lo detuvo, o porque cayeron
  todos los del carro. La sala se da por perdida, el capitán pierde prestigio y la campaña sigue.
- **La nave se parte, el perforador tira la segunda puerta, o no queda nadie**: se pierde la
  partida.

**La desconfianza de Ibarra** da aquí su segundo paso. Pide abrir la bodega para sacar lo que
el perforador busca; el capitán se niega, y el panel de la puerta no acepta la tarjeta de
Ibarra: **solo responde a la del capitán**. Todavía no hace nada con eso, pero es el último
en salir, y antes de irse mira el panel.

### Lo que pasa al capítulo siguiente

Quién sigue vivo (con Robles, si lo despertaron), la despensa, el prestigio, y **las grietas
que quedaron abiertas**: con dos o más, en «Puertas adentro» entra enjambre por el conducto
de popa; con cuatro o más, por los de las dos bandas.

Con la antesala perdida, el descanso dura **diez turnos en vez de veinte**, y en el casco hay un
hueco más por donde sube enjambre. Si se abrió con gente adentro, todos pierden un punto de
lealtad al capitán. Y si el capitán había salido, queda escrito que no la detuvo: en «Puertas
adentro» lo lee quien se lleve su tarjeta, en la primera terminal. Queda en el legado (`antesala`)
para el motín.

### Dificultad medida

El bot de `godot/tests/tunel.gd`, 40 partidas por caso, con la tripulación en el nivel con
que empieza la campaña (en una partida de verdad llega con algunos más):

| Con quiénes | Gana | Sala perdida | Bajas por partida | Golpes que le quedan a la puerta | Turnos |
|---|---|---|---|---|---|
| La tripulación entera, con Clara y Dante | 100% | 0 | 2,1 | 4,9 | 18 |
| Sin Greta (suelda Nico) | 98% | 3% | 3,0 | 4,5 | 20 |
| Sin Ibarra (va Maidana por los refuerzos) | 100% | 0 | 1,9 | 4,6 | 20 |
| Sin Noemí | 100% | 0 | 2,1 | 5,0 | 17 |
| Sin Ibarra ni Maidana (nadie despierta a Robles) | 98% | 3% | 1,5 | 4,3 | 21 |
| Sin Clara (Vera, con menos alcance) | 88% | 13% | 2,6 | 3,3 | 21 |
| Sin Greta ni Clara (los dos relevos) | 95% | 5% | 3,1 | 3,7 | 23 |
| Sin Greta, Noemí ni Quiroga | 100% | 0 | 0,6 | 5,0 | 16 |
| Cuatro en total | 68% | 18% | 2,7 | 3,8 | 22 |

Llega a la sala en el turno 10. Con la tripulación entera se cruzan unos 46 bichos por
partida. Desde que hay que limpiar la sala, y con el cuerpo entero ocupando lugar, las bajas
son casi el doble que antes (1,1). Con solo cuatro, una de cada siete veces caen todos.
Con **seis o menos** en total el perforador tiene un 25% menos de vida, no hay más de seis
bichos a la vez, al carro lo persigue uno cada tres turnos y en la sala esperan solo dos
mosquitos; con cuatro o menos, al carro no lo persigue ninguno. Si no se elige quién sube,
van quien sella y los dos que más aguantan. El bot gana casi siempre porque hace lo que hay que hacer
desde el primer turno; lo que se paga es en bajas. Sirve para ver qué pesa: cuando no usaba
el señuelo para sacarle los mosquitos de encima a la operadora, Vera caía en el turno 3 en
casi todas las partidas, y sin Greta, si no gastaba la espuma en las grietas, la nave se
partía en la mitad. Por eso las dos cosas están dichas en la escena de entrada. `con=` prueba
otros números sin tocar los datos (`con=acoso.n:2,spawn.max:10`) y `suben=` otra gente en el
carro (`suben=greta,nico,noemi`).

Las reglas están en `godot/src/core/game.gd` (sección «la garganta»), los dos mapas en
`src/data/tunel.map.js`, el guion en `src/data/tunel.js`, el tablero en
`godot/src/render/tunel.gd` (y la nave sin abrir, en `macizo.gd`), y se prueban con `godot/tests/tunel.gd` (reglas y bot) y
`godot/tests/garganta.gd` (por la interfaz).

## Nivel 5: Puertas adentro

La cubierta central, con todos los mamparos en cierre de emergencia desde
el abordaje, y en el comedor la primera comida caliente. El capitán da **turno franco
hasta el cambio de guardia**. Es un capítulo de descanso entre dos peleas: nadie defiende
una sala ni tiene que matar nada, y termina solo. Lo que se decide es **cuánto se arriesga
para llegar mejor a lo que sigue**, y mientras tanto pasa otra cosa, en otro lado de la
nave.

**Cómo empieza.** La mesa, de retrato a retrato: quién falta (cada baja es una silla
vacía que nadie corre de su lugar), qué sala se perdió, cuánta comida reparte Vera. Uno se
levanta con una excusa y se va. Después se levanta el telón sobre la cubierta.

```
H H H H H H H H V H H H H V H H H H V H H H H H H H H     h l  el comedor y sus sillas   A  la mesa
H # . . . H . . . . J . . . . . J . . . . H . . . # H     U    la consola de compuertas
H # . . . I . . . . J . . . . . J . . . . I . . . # H     I    compuerta (cerrada)
H H H H H H I I H H H H H I H H H H H I I H H H H H H     J    corte del pasillo (abierto)
H H H H H H . . H h h h h h h h h h H . . H H H H H H     #    caja: despensa (arriba a la izquierda),
H H H H H H . . H h l l l l l l l U H . . H H H H H H          enfermería, pañol de armas y taller
H H H H H v . . I l A A A A A A A l I . . v H H H H H     V    conducto abierto   v  conducto soldado
H H H H H H . . H h l l l l l l l h H . . H H H H H H
H H H H H H . . H h h h h h h h h h H . . H H H H H H
H H H H H H I I H H H H H I H H H H H I I H H H H H H
H # . . . I . . . . J . . . . . J . . . . I . . . # H
H # . . . H . . . . J . . . . . J . . . . H . . . # H
H H H H H H H H V H H H H V H H H H V H H H H H H H H
W W W W W W W W W W W W W W W W W W W W W W W W W W W     abajo, sin paso a la cubierta:
W . N . W W W . N . W W W W . N . W W W . N . W W W W     N    terminal (una por cuarto)
W . . . W W W . . . W W W W . . . W W W . . . W W W W     R    por donde entra, y se retira, quien
W W I W W W W W I W W W W W W I W W W W W I W W W W W          lleva la tarjeta del capitán
R . . . . . . . . . . . I . . . . . . . . . . . . . V
W W W W W W W W W W W W W W W W W W W W W W W W W W W
```

Son dos tableros en uno (27 por 19 casillas). Arriba, el comedor en el centro, un anillo de
pasillos alrededor y un depósito en cada esquina, con dos cajas cada uno. Los dos pasillos
largos, el de popa y el de proa, tienen tres conductos cada uno y dos cortes que los parten
en tres tramos. Abajo, el pasillo de servicio de babor: cuatro cuartos cerrados por orden
del capitán.

### El turno franco

- **Dura 20 turnos** y termina solo, al final del último. Cada sala perdida antes le quita
  dos (18 con una, 16 con dos). **Sin la antesala de la bodega son 10.**
- **Si ya está todo hecho, termina en el momento**, sin esperar los turnos que falten: las ocho
  cajas en el piso del comedor, las compuertas de la cubierta cerradas, quien se llevó la tarjeta
  de vuelta en la mesa (o muerto, o nadie se la llevó) y ninguna conversación pendiente entre
  quienes siguen vivos. Con enjambre adentro del comedor, primero hay que sacarlo.
- **Cuenta lo que esté en el comedor** cuando termina: las cajas, y quién llegó a sentarse.
- **No se pierde por tiempo.** Solo si cae toda la tripulación.

### Las compuertas

Dieciséis en la cubierta: las cuatro del comedor, las de los cuatro depósitos, los cuatro
mamparos de dos hojas que cortan el anillo en las esquinas y los cuatro cortes de los
pasillos largos. Arrancan todas cerradas **menos los cortes**, que quedaron abiertos: por
ahí el enjambre corre de punta a punta y se junta contra la puerta que se vaya a abrir.

La jugada es separar antes de abrir. Con el corte cerrado, el último tramo de un pasillo
tiene un solo conducto y lo que haya quedado adentro; saliendo por el costado del comedor y
doblando por el mamparo de la esquina se llega al depósito sin cruzarse con el resto.

- Cerrada no la pasa nadie, **tampoco el enjambre**, que se amontona contra ella.
- Se abren y se cierran **desde la consola** o **a mano**, desde la casilla de al lado
  (gasta el turno de quien lo hace). No se cierra con alguien parado en el umbral.
- **La consola es de Greta: dos órdenes por turno.** Con la primera se queda sentada ese
  turno, pero la segunda la puede dar cuando quiera: abrir, dejar pasar y cerrar detrás.
  Se toca la consola, o «Compuertas» en el menú, y después la compuerta resaltada. La tecla de
  «qué falta mover» (N, o R2 en el mando) también lleva ahí mientras queden órdenes: se aleja para
  mostrar todas las compuertas y deja el cursor en una.
- **Sin Greta, la maneja Nico: una orden por turno.** Sin ninguno de los dos, a mano.
- **Cada compuerta que quede abierta** al terminar es por donde va a seguir entrando el
  enjambre más adelante. El objetivo las cuenta. Las del pasillo de servicio dan igual.

### La niebla

Detrás de una compuerta cerrada no se ve nada: ni el enjambre, ni las cajas, ni los
conductos. Se ve todo lo que está comunicado con alguien de la tripulación sin pasar por
una compuerta cerrada. Abrir una muestra lo que hay del otro lado; cerrarla lo vuelve a
tapar, salvo que alguien haya quedado ahí. Como nadie pasa ni pega a través de una
compuerta cerrada, lo que no se ve tampoco puede atacar.

- El **pasillo de servicio** ni se dibuja hasta que llega quien trae la tarjeta, en el
  turno 3. Desde ahí se ve su tramo, y cada cuarto cuando lo abre. Si se retira o cae, se
  vuelve a tapar.
- La zona de peligro y la cámara cuentan solo lo que está a la vista. Lo que
  el enjambre hace a oscuras no se muestra: apenas se oye.
- Lo tapado es negro, y **nada dice qué hay ahí**: ni un cartel con el nombre del cuarto, ni la
  tripulación («nadie sabe en qué depósito quedó cada cosa»). Hay que ir a mirar. La consola marca todas las compuertas de la cubierta, en ámbar las cerradas y en verde las
  abiertas.

### Los objetivos

Arriba a la derecha va solo lo que decide cómo termina el capítulo; de lo que anda suelto o de
las órdenes que le quedan a la consola no se habla ahí.

- **La tripulación:** llevar suministros al comedor y terminar con las compuertas de la cubierta
  cerradas, antes de que termine el turno franco. Dice cuántas cajas hay, cuántas compuertas
  siguen abiertas y cuántos turnos quedan.
- **Quien se llevó la tarjeta** tiene el suyo en un segundo panel, debajo, mientras anda por el
  pasillo de servicio: registrar las terminales, o no investigar, y en los dos casos retirarse
  antes de que termine el turno.

### Las cajas

| Depósito | Caja | Qué da en el capítulo que sigue |
| --- | --- | --- |
| Despensa | Raciones | Van a la despensa de Vera: cada una es una caja más de comida para lo que queda de campaña |
| Enfermería | Botiquín | Por cada una, una dosis de adrenalina para cada tripulante, haya o no médica |
| Pañol de armas | Células | Por cada una, +1 de daño para las armas de la tripulación |
| Taller | Chapas | Cada una es un parche: una abertura que lleve varios turnos de soplete se cierra en uno |

- **Se carga** terminando el movimiento sobre la caja (gasta el turno).
- **Quien lleva una caja no ataca ni contesta**, y camina un paso menos.
- **Se pasa** a un compañero de al lado, que puede seguir llevándola ese mismo turno: con
  una cadena, una caja cruza la cubierta mucho más rápido que en brazos de uno solo.
- **Se deja** en cualquier casilla, hasta dos en la misma, como en la sala de agricultura; cuenta
  si queda en el comedor. Dejarla ahí da experiencia.

Ir y volver de un depósito lleva unos seis turnos para quien esté sentado cerca de la
puerta, y varios más si hay que pelear en el camino: en veinte se llega a tres depósitos
cerrando bien los cortes, y al cuarto solo arriesgando a alguien.

### La mesa

Dos que estén sentados pueden **conversar**. Cada conversación es de dos personas en
particular (el capitán y Nico, Maidana y Robles, los hermanos, Noemí y Clara…), ocurre una
sola vez y les deja a los dos experiencia y, algunas, **lealtad al capitán** que sube o baja.
Quedarse en la mesa también es jugar.

**Le gasta el turno solo a quien la empieza.** El otro queda como estaba: si no había hecho
nada, todavía puede levantarse, empezar otra o que alguien más le hable; y si ya había
actuado, se le puede hablar igual.

Al elegir a alguien, aparece un globo sobre cada persona con quien le queda algo por
conversar, esté donde esté: celeste si puede ser ahora, gris si no. Si no puede ser,
«Conversar» sigue en el menú, en gris, y dice qué falta: que ambos estén en la mesa.

### El enjambre

Es lo que le da sentido a las compuertas. Arranca un bicho suelto en cada uno de los seis
tramos de los pasillos largos y al menos uno dentro de cada depósito, once en total, y los
**seis conductos** sueltan dos por turno entre todos, hasta que haya dieciséis en la
cubierta. Los de los depósitos no salen de ahí; los demás van hacia la tripulación y, si no
hay paso, se amontonan contra la compuerta más cercana y esperan. Mientras nadie abra, no le
llega a nadie. Quien lleva el soplete puede soldar un conducto desde la casilla de al lado.

El pasillo de servicio lleva su cuenta aparte: lo que haya abajo no frena lo que sale
arriba, ni al revés.

### Lo que viene de antes

- **Cada baja es una silla vacía**, y la mesa lo dice. Las conversaciones de quien falta
  no ocurren.
- **Cada sala perdida** (la de popa, la de relevo) deja un mamparo del anillo **trabado** (abierto, y ya no cierra),
  el conducto de ese costado abierto y con enjambre adentro desde el primer turno, dos
  turnos menos de descanso, y al capitán con menos prestigio.
- **Las grietas** que quedaron abiertas en la antesala de la bodega: con dos o más, el
  enjambre encontró el conducto de popa; con cuatro o más, también el de la otra banda.
- **La antesala perdida** (nivel 4) no traba ningún mamparo: deja el descanso en diez turnos y
  quita prestigio.
- **Quien despertó** en la sala de relevo se sienta a la mesa, y Robles si alguien fue a
  buscarlo. Sin partida anterior están Clara, Dante y Robles.
- **Si Clara murió**, en su silla está Vera, con el proyector. Si cae durante el descanso,
  Vera se levanta de la mesa y lo toma en el momento.
- **Sin Greta**, la consola es de Nico. **Sin Noemí**, cada uno lleva su adrenalina.

### El pasillo de servicio

Quien se levantó de la mesa se llevó **la tarjeta del capitán**. Es Ibarra; si Ibarra no
está, Clara; si no, Dante, Nico o Noemí (nunca quien maneja la consola). Aparece al
empezar el **turno 3** en el pasillo de servicio, solo, con la compuerta de retirada a su
espalda.

- **Con la tarjeta abre a mano** las compuertas del pasillo: los cuatro cuartos y el
  mamparo del medio.
- **En cada cuarto hay una terminal**, y registrarla es una prueba: la radio apagada desde
  el puente, la carta con un rumbo que no termina en ninguna colonia, el manifiesto con
  una sola línea, la orden de zarpe. Cuatro en total.
- **La primera guarda algo más** si la antesala de la bodega se abrió al vacío y el capitán había
  salido sin detenerla: «Se cancela con la tarjeta del capitán. En espera… en espera… Sin
  respuesta». Quien lo lee es quien le discute después: en el casco le avisa que eso lo van a
  hablar adentro.
- **En el pasillo también hay enjambre**, y desde el turno 4 el conducto del fondo suelta
  más mientras él esté adentro.
- **Tiene que volver antes del cambio de guardia.** Si sale por donde entró, vuelve a su
  silla y nadie pregunta. Si el descanso termina con él adentro, lo echan en falta y el
  capitán se entera. Si cae, cae solo.
- **Al retirarse avisa solo de lo que quedó sin leer.** Con todo leído, no pregunta nada. Si
  vuelve sin haber leído ninguno, prefirió no saber: suma 4 de lealtad al capitán.

El tiempo alcanza para las cuatro terminales y la vuelta, pero va solo y el conducto no
para: hay que elegir cuánto quiere saber y cuánto quiere arriesgar.

### Lo que ve la consola

Apenas la tarjeta se usa en el pasillo de servicio, el registro de compuertas lo marca.
Lo ve quien esté sentado a la consola:

- **Greta decide** (es una decisión del jugador):
  - **Callar.** No dice nada y sigue la tarjeta desde su pantalla: a partir de ahí la
    consola también abre y cierra las compuertas del pasillo de servicio, o sea que puede
    ayudarlo, o encerrarlo. El capitán no se entera. Greta pierde lealtad al capitán, y otro
    punto por cada compuerta que le abra.
  - **Avisar.** El capitán manda anular la tarjeta: quien la lleva ya no abre nada más
    (le queda la terminal del cuarto que ya había abierto) y tiene que volver. Greta gana
    lealtad al capitán, y el capitán sabe quién fue.
- **Nico no decide:** lo dice en voz alta, y es lo mismo que avisar.
- **Sin capitán** no hay a quién avisarle: la consola sigue la tarjeta, y al final quien
  la llevó le cuenta a todos lo que leyó.
- **Sin nadie en la consola**, nadie ve nada.

### El juicio

Si el capitán sabe quién le robó la tarjeta, al terminar el descanso lo enfrenta delante
de todos. Qué puede hacer depende de su **prestigio**:

- **Si perdió alguna sala**, la tripulación no lo respalda: solo puede pedir la tarjeta
  de vuelta.
- **Si conserva su prestigio**, el jugador elige:
  - **Dejarlo pasar.** Una amonestación, y sigue en su puesto. El capitán pierde
    prestigio: todos vieron que se lo puede desobedecer.
  - **Encerrarlo.** Traidor a las órdenes: queda prisionero en el calabozo. La tripulación
    lo pierde hasta que alguien lo saque de ahí, y Noemí, Clara y Nico pierden lealtad al
    capitán.
  - **Lanzarlo al espacio.** La pena del reglamento para un motín. Muere, y con él lo que
    averiguó. Es el costo político más alto: casi toda la tripulación pierde lealtad al
    capitán, y mucha (Robles menos; Maidana, ninguna), además de quedarse sin una de sus
    unidades más fuertes.

### Diálogos

Como en los niveles anteriores, cada línea tiene a quién le toca decirla, y si esa persona
no está la dice otra o no se dice. La mesa cambia con las bajas y con las salas perdidas;
lo que dice quien lleva la tarjeta cambia según quién sea (Ibarra sospecha, Clara quiere
saber por qué la radio no responde, Dante busca a quién culpar por su hermano), y el final
cuenta lo que haya en el comedor, lo que quedó abierto y lo que pasó con la tarjeta.

### Lo que pasa al capítulo siguiente

La despensa y las demás cajas, cuántas compuertas quedaron abiertas,
cuántos registros se leyeron y quién los leyó, si el capitán lo descubrió, qué decidió
Greta, qué hizo el capitán, quién está preso, y la lealtad de cada uno. Las reglas ya
aplican los suministros al capítulo que venga después (adrenalina, daño y parches).
Lo demás lo usa el capítulo 6: los registros son lo que Ibarra tiene en la mano para discutir,
y quien esté preso sale del calabozo para trabajar.

### Qué tan difícil es

Un jugador automático sencillo (`godot/tests/descanso.gd -- 20`), sin partida anterior,
20 partidas por caso. Manda gente a los depósitos que se le indican, con dos por caja y una
escolta. Cada salida se juega de tres maneras: por el costado y **cerrando** los cortes antes
de abrir, por el mismo camino **sin cerrar nada**, y derecho **por el medio** del pasillo:

| Qué se intenta | Cómo | Cajas | Vida perdida | Bajas por partida |
| --- | --- | --- | --- | --- |
| Nadie sale del comedor | | 0 | 1 | 0 |
| Solo la despensa (salen tres) | cerrando | 2,0 | 6 | 0 |
| | sin cerrar | 1,5 | 16 | 0,20 |
| | por el medio | 1,9 | 18 | 0 |
| Despensa y pañol, el mismo costado (salen seis) | cerrando | 3,9 | 14 | 0 |
| | sin cerrar | 3,8 | 43 | 0,45 |
| | por el medio | 1,2 | 94 | 2,15 |
| Despensa y enfermería, uno a cada lado (salen seis) | cerrando | 3,8 | 10 | 0,05 |
| | sin cerrar | 4,0 | 26 | 0,40 |
| | por el medio | 4,0 | 26 | 0,60 |
| Tres depósitos (salen seis, sin escolta) | cerrando | 6,0 | 35 | 0,45 |
| | sin cerrar | 4,5 | 78 | 2,05 |
| | por el medio | 2,5 | 97 | 2,70 |
| Los cuatro depósitos | cerrando | 4,8 | 42 | 0,60 |
| | sin cerrar | 4,5 | 80 | 1,80 |
| | por el medio | 2,2 | 111 | 2,70 |

Todas las partidas llegan al cambio de guardia. Con veinte turnos alcanza para vaciar tres
depósitos si se van cerrando los cortes; ir por los cuatro reparte demasiado a la gente y se
trae menos. Sin cerrar, cuanto más lejos se va, más se paga: el enjambre tiene tiempo de
juntarse, y caen dos o tres por partida, casi siempre Clara, Nico o Noemí. Con popa perdida
todavía se vacía la despensa; con las dos salas perdidas el bot casi no trae nada, porque no
sabe pasar las cajas en cadena. Quien lleva la tarjeta lee dos registros (tres, si va por los
cuatro) y vuelve siempre. Es un bot sencillo: los
números son una referencia.

Las reglas están en `godot/src/core/game.gd` (sección «la nave: el descanso»), el mapa en
`src/data/nave3.map.js`, el guion en `src/data/nave3.js`, y se prueban con
`godot/tests/descanso.gd` (reglas y bot) y `godot/tests/mesa.gd` (por la interfaz).

## Nivel 6: El mismo cable

La bodega tiene grietas que desde adentro no hay cómo cerrar. Hay que soldarlas por
afuera, sobre el casco, y volver. Es la antesala del motín: el capitán y quien le discute van
atados con el mismo cable, y toda la tripulación los oye por la radio.

**Cómo empieza.** En la esclusa se reparte la comida y se decide quién va atado con quién.
Después se abre la puerta, y hay tres golpes seguidos: los cuerpos de **todos** los que
terminaron en el vacío, que siguen a la nave (los que se llevó una racha, los que quedaron en la
sala de agricultura o en la antesala de la bodega cuando se abrieron al espacio y el que el
capitán haya mandado lanzar, y se dice cómo llegó cada uno); detrás, el enjambre entero, con varios perforadores mayores como el
que atravesó la nave; y a babor, un planeta rojo y morado, cubierto de tormentas eléctricas. Es
horrible, y es lo que hay.

```
/ / / / / / / / / / / / / / / / / / / / / / / / / / / / / /     /    el vacío
/ / / / / é / / / / / / / / / / / / / / / / / / é / / / / /     _    el casco
/ / / / é é é _ _ _ _ / / / _ _ é _ _ _ _ / / é é é / / / /     -    la zanja: sujeta
/ / / _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ ó / / / /     (    grieta
/ / / _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ / / / /     á    la esclusa
/ / _ _ _ _ _ _ ( _ _ _ _ _ _ é _ _ _ _ _ _ _ _ _ _ _ / / /     é    lo que sobresale del casco
/ / _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ / /     í    hueco de la sala de agricultura
/ / / _ _ _ é _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ ( _ _ / /     ó    la antena de popa
/ / / _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ é _ _ _ _ _ _ _ / /
/ / _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ / /
/ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ / /
/ _ _ _ _ - - - - - - - - - - - - _ _ _ _ _ é _ _ _ _ _ / /
/ _ _ - - - - - _ _ _ _ _ - - - - - - - - - - - - / / / / /
/ _ _ í í _ _ _ _ _ _ _ _ _ _ _ _ _ _ - - - - - - / / / / /
/ _ í í í í _ _ _ _ _ é _ _ _ _ _ _ _ _ _ _ _ _ _ / / / / /
/ _ í í í í í í _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ / / /
/ _ í í í í í _ _ _ _ _ _ _ _ _ _ _ é _ _ _ _ _ _ _ _ _ / /
/ / _ _ í í _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ / /
/ / _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ / / /
/ / / _ _ _ _ é _ _ _ _ _ _ _ _ _ _ _ _ _ ( _ _ _ _ _ / / /
/ / / / / _ _ _ _ _ _ _ _ _ _ _ _ _ é _ _ _ _ _ / / / / / /
/ / / / / / / _ _ _ _ _ _ á á á _ _ _ _ _ _ / / / / / / / /
/ / / / / / / / / / _ _ _ é é é _ _ _ _ / / / / / / / / / /
/ / / / / / / / / / / / / / / / / / / / / / / / / / / / / /
```

No hay ni una pared: es una isla de chapa en medio del vacío, de 30 casillas por 24. En el casco
se ven las marcas de los niveles anteriores: la zanja que abrió el perforador mayor cruza la
nave desde el borde hasta el hueco de la sala de agricultura, que es por donde entró; ahí siguen
las plantas congeladas. Las salas que se perdieron son otro hueco, y por todos ellos también
pueden subir los bichos.

Son tres grietas, pero **al salir hay dos**: la de la derecha de la esclusa y la de arriba a la
izquierda. Al cerrar esta última, la chapa cede en la otra punta y **se abre la tercera**, junto a la
antena de popa. Así se llega ahí al final, que es cuando toca revisar la antena. El marcador cuenta
las que se conocen: 0/2 y, desde que se abre, sobre tres.

Están lejos una de otra (de 16 a 27 casillas) y a unas seis de la zanja: no se puede soldar desde el
único lugar seguro. En el mapa de arriba, la de la derecha, cerca de la antena, es la que se abre después.

### El empujón y el cable

- **Afuera no hay peso.** Todo golpe que acierta, aunque no lastime, corre **cuatro casillas** a
  quien lo recibe, sea de quien sea; el del cortador, **seis**. El perforador no se mueve con
  nada, y una pared, un aparato u otra pieza frenan a quien va volando.
- **El enjambre empuja más de lo que lastima**: aquí hace la mitad del daño.
- **Quien va a parar al vacío sale despedido.** Un bicho se pierde, y es la manera más rápida
  de sacárselo de encima. Uno de la tripulación queda flotando de la punta de su cable.
- **El compañero lo sostiene.** Mientras el otro de su cable siga con los pies en la nave, quien
  flota no se pierde ni recibe golpes. Si salen los dos, se pierden los dos.
- **Y el tirón lo arrastra.** Cuando a uno lo sacan de la nave, el cable desplaza al otro hacia él,
  con la mitad de la fuerza del golpe: dos casillas, o tres si fue un cortador. Con esa fuerza no
  alcanza para sacarlo también: las botas lo frenan en el borde. Pero ahí queda, y el golpe
  siguiente se los lleva a los dos. En la zanja no lo mueve.
- **El cable da siete casillas**, contadas en pasos. Ninguno de los dos puede alejarse más que eso
  del otro: ni caminando (el límite se ve en ámbar al elegir adónde ir) ni de un golpe, que lo deja
  donde el cable se tensa.
- **El cable lo trae de vuelta** («Recoger»): gasta la acción quien lo trae, y el que vuelve
  queda al lado y puede actuar.
- **De a dos.** El capitán y quien le discute van siempre juntos; los demás se eligen. Si son
  impares, **uno sale sin cable**, y a ese no lo sostiene nadie: conviene que sea quien se la
  aguante. Quien se queda sin compañero, o se suelta, **no se vuelve a atar**. Si sale uno solo, lo
  acompaña un robot (ver abajo).
- **En la zanja no empujan a nadie.** En el resto del casco no hay manera de afirmarse.
- La casilla desde la que un golpe puede sacar a alguien de la nave se ve al elegir adónde
  mover, y el pronóstico del combate dice adónde va a parar cada uno.

### Uno solo: el robot

Si a este capítulo llega una sola persona, no hay a quién atarse. En el taller, desarma lo que quedó
del carro de la cosecha (o sus repuestos, si el carro se fue con la antesala) y **arma un robot con lo
que hay**: no es un equipo de la nave, es un arreglo de quien no tiene a nadie más. Con dos o más no
aparece.

- **No pelea y no lo atacan.** El enjambre lo ignora: no lo persigue, no lo golpea y no lo empuja.
  Tampoco estorba el paso. Se mueve con la tripulación, **tres casillas** por turno.
- **Trae a quien sale despedido.** Le lanza un cable que llega a **seis casillas** y lo deja al lado,
  con su turno entero. Hay **dos turnos** para hacerlo; si no llega, esa persona se pierde en el
  espacio y termina la partida. Al elegir al robot se ven en verde las casillas desde donde llega, y
  al mover a la persona el aviso dice si el robot la alcanzaría desde ahí.
- **Lleva la mochila de repuesto.** Quien sale solo lleva **seis cargas** de espuma y el robot,
  **doce** más. Al lado del robot, «Recargar la espuma» llena la mochila y gasta la acción.

Todo eso está en `robot`, en `src/data/casco.map.js`. Si murió Clara y Vera vive, Vera sale con la espuma: entonces
son dos, van atados y no hay robot.

### Las grietas y la vuelta

- **Cuatro soldaduras cada una.** Greta suelda desde la casilla de al lado, y cada carga de la
  **espuma de Clara** cuenta como una soldadura. No hay tope por turno: cuantos más suelden a la
  vez, antes se cierra. Son seis cargas, y también sirven para levantar una pared que evite que
  alguien salga despedido. Las
  chapas de parche del descanso no adelantan soldaduras: suman cargas de espuma. Vera, si está en su puesto, la tira una casilla
  más lejos.
- **Sin nadie que sepa soldar**, cada uno sale con su mochila de espuma.
- **No hay límite de turnos.** El capítulo ya es difícil: quien quiera ir de a una grieta y con
  cuidado, puede. Nada empeora por tardar.
- **Al cerrar la tercera** hay que volver, con todo el enjambre detrás.
- **La antena de popa** está encendida y nadie la encendió. Quien le discute al capitán **no entra
  en la nave sin haberla visto**, conteste lo que conteste el capitán. Si
  el capitán le dice que no, se suelta del cable y va igual. Y si desconfía mucho de él (−2 o menos)
  y al capitán le queda poco prestigio (una sala perdida, o dos muertos), ni espera la respuesta.

### El enjambre

Con siete afuera, o más, hay **35 bichos**, doce de ellos perforadores, y **van todos hacia la
tripulación, todo el tiempo**: nadie se queda esperando. El que llega a alguien, ataca siempre. Los
cortadores y los perforadores eligen además desde qué lado pegar para que el golpe termine en el
vacío; los chicos muerden donde más duele.

**Siempre son los mismos.** Al final de cada turno, por cada uno que cayó sube otro, y todos a la
vez, por los bordes o los huecos que más lejos le queden a la tripulación. No se vacía el casco ni se llena.
Con cuatro, cinco o seis tripulantes son 21, y con tres o menos, 7; y uno más por cada sala perdida.

Llegan en **nivel 6**, los primeros y los últimos. Lo
que gana cada bicho por nivel está en `crece`, en `src/data/classes.js`: un cortador llega con 17 de
vida y 6 de fuerza en lugar de 14 y 5, y un perforador, con 37 y 9 en lugar de 30 y 8. Detrás, en el fondo, está el resto: miles, y se ven
más cerca con cada grieta que se cierra.

### La discusión

Al cerrar cada grieta, quien va atado con el capitán le pregunta algo por el canal abierto y
el jugador elige qué contesta. Es Ibarra; si no está, quien se haya llevado la tarjeta, o Clara,
Noemí, Dante, Greta, Nico, Robles o Maidana, en ese orden. Lo que pregunta depende de los
registros que haya leído.

| Se habla de | Respuesta | Confían más | Confían menos |
| --- | --- | --- | --- |
| La radio apagada | La apagué yo | Maidana, Noemí, Clara, Robles | Greta |
| | Silencio en el canal | | Noemí, Greta, Clara, Nico |
| | Se rompió | | Maidana, Noemí; con el registro, también Clara (dos), Robles y Dante |
| Qué hay en la bodega | Lo que se puede decir | Maidana, Noemí, Dante | Greta |
| | Es asunto mío | | Noemí, Greta, Dante |
| | Suministros | | Maidana, Noemí; con el registro, también Greta, Dante y Robles |
| El planeta | Esto tiene un fin | Maidana (dos), Robles, Nico, Dante | Greta |
| | Es una orden | Maidana, Robles | Noemí, Greta, Clara, Dante |
| | Se habla adentro | Noemí, Greta, Clara | Maidana, Robles |
| La antena | Van los dos | Noemí, Clara, Ibarra | |
| | Suelta el cable | | Nico, Noemí |
| | No (y se suelta) | | Ibarra, Clara, Noemí |
| | Ni espera la respuesta | | Nico, Noemí |

- La nave **no se desvía** en ningún caso: se elige cómo decirlo.
- **Lo que hizo el capitán antes pesa más** que una respuesta. Sin salas perdidas ni muertos,
  la mayoría llega con la confianza alta y sigue de su lado aunque Ibarra tenga los cuatro
  registros. La última escena dice de qué lado quedó la tripulación.
- **Si Ibarra está preso**, sale para esto, atado con el capitán. **Si cae**, otro toma la
  palabra. **Si falta el capitán**, manda Ibarra y no hay discusión: contesta él, y Maidana y
  Robles le discuten.

### Cómo termina

- **Las tres cerradas (la que se abre después también) y la esclusa también:** se gana, con los que hayan entrado.
- **Se vuelve con alguna abierta:** la bodega se da por perdida, el capitán pierde prestigio y
  la campaña sigue.
- **Nadie llega a la esclusa:** se pierde.

Al capítulo 7 pasan lo que contestó el capitán, si alguien vio la antena, las grietas que quedaron
y de qué lado está cada uno.

### Dificultad medida

Un jugador automático sencillo (`godot/tests/casco.gd -- medir 2`), dos partidas por caso y ya sin límite de turnos, con lo
que deja cada campaña:

| Con qué se llega | Bichos | Gana | Vuelve con grietas abiertas | Pierde |
| --- | --- | --- | --- | --- |
| Los nueve casos, de nueve tripulantes a uno solo | 35, 21 o 7 (y las salas perdidas) | 0 de 18 | 0 de 18 | 17 de 18 |

Pierde, en el turno 14 de media. La que falta se cortó en el turno 40 con uno solo aguantando en la
zanja: el bot no sabe salir de ahí, un jugador sí. **Es a propósito:** la dificultad de este capítulo se ajusta jugándolo, no con el bot, que suelda donde
puede, no usa la espuma para hacer paredes ni busca tirar bichos afuera. Para comparar: con 15
bichos en nivel 5 que hacen la tercera parte del daño (`waves` y `push`, en
`src/data/casco.map.js`), el mismo bot gana de 43 a 100 % con cinco tripulantes o más.

Las reglas están en `godot/src/core/game.gd` (sección «la nave: el casco»), el mapa en
`src/data/casco.map.js`, el guion en `src/data/casco.js`, y se prueban con
`godot/tests/casco.gd` (reglas y bot), `godot/tests/exterior.gd` (por la interfaz) y
`godot/tests/robot.gd` (por la interfaz, con uno solo).

## Nivel 7: Todos arriba

Hace falta gente, y en la sala de relevo ya no queda nadie. Pero la gente de la bodega dormía
aparte: abajo, en la cubierta de carga, sin calefacción. Se baja a pie, porque el riel de las cápsulas lo
partió el perforador mayor. Que ahí duerma alguien que no estaba en ninguna lista descubre la mentira del capitán (ver «Lo que el
capitán no dice», al principio). El enjambre también está ahí, congelado.
Es un nivel de cuidado: casi todo lo que hay que matar está quieto, y lo que lo despierta es el
calor de quien se acerca.

**Dónde queda.** La cubierta de carga está a un par de salas de la bodega, y no se comunica con
ella. El enjambre entró por este lado, avanzó todo lo que pudo y llegó a una pared que no
consiguió tirar: ahí se congeló, de cara a ella. La pared es ciega, y está rayada y abollada. **A
la bodega se entra por un solo lado**, la antesala del capítulo 4, y esa puerta se abre con la
tarjeta del capitán.

### Quiénes bajan

**Dos**, elegidos por el jugador (`party.cupo`, en el mapa). El capitán e Ibarra no pueden ir: se
quedan en el puente, vigilándose. Solo baja uno de los dos si no queda nadie más: Ibarra y, si
tampoco está, el capitán. Los que esperan arriba no se pueden llamar. Si no baja nadie que sepa
curar, cada uno lleva una dosis de adrenalina.

Si Amparo ya está despierta (ver «Los relevos»), abajo duerme uno menos, y entonces bajan **tres**:
es uno más por cada uno de los de la bodega que ya no haya que despertar, también si murió.

**Antes de elegir se ve el mapa.** Terminada la charla del puente, el tablero queda en vista previa:
se lo recorre con el cursor, se acerca y se gira la cámara, y al tocar a un enemigo se abre su
ficha. Las casillas donde van a aparecer están en azul. Una casilla vacía abre el menú, con
**Seleccionar personajes** primero; desde esa pantalla se vuelve al mapa («Ver el mapa», Esc o el
botón de volver) sin perder a quién se había marcado, las veces que haga falta.

### El hielo y el calor

Un bicho congelado no se mueve, no esquiva y no responde, y romperlo da cuatro veces menos
experiencia. El número que lleva encima es el hielo que le queda (roedor 8, mosquito 8, cortador
12, perforador 12), y es el único: **baja en el momento** en que le llega el calor. El calor llega a
cuatro casillas, sin atravesar muros, y **cuanto más cerca, más saca**:

| A cuántas casillas | Pegado | Dos | Tres | Cuatro |
|---|---|---|---|---|
| Una persona | 4 | 3 | 2 | 1 |
| Un golpe caliente, contado desde donde da | 8 | 6 | 4 | 2 |
| Una cuna encendida, contada desde sus casillas de al lado | 8 | 6 | 4 | 2 |

- Una persona calienta cuando termina lo suyo (esperar, pegar, curar…), una vez por turno a cada
  congelado; los que no hicieron nada cuentan al pasar el turno. **El enjambre no calienta**: los que
  están despiertos no despiertan a los demás.
- Son golpes calientes los del láser, el fusil, los remaches, el soplete y las cargas.
- Una cuna calienta al encenderla y al empezar cada turno, hasta que se abre.
- Lo de varios se suma. Lo que pasó en los turnos anteriores no cambia cuánto saca cada uno.

Un turno entero sin nada cerca le devuelve 4. **Sin hielo despierta ahí mismo**, en
el turno de quien le dio el último calor: queda aturdido lo que resta de ese turno y el del
enjambre, y desde el siguiente caza como cualquiera. Con una pieza en la mano, el número muestra
cuánto le quedaría a cada uno si se la deja ahí, en ámbar, o en rojo si se despertaría. Lo mismo al señalar una cuna en el menú; y si encenderla o abrirla va a despertar a
alguien, pregunta antes. No hay refuerzos.

### Las cunas, y lo que se les cuenta

Encender una cuna gasta el turno de quien esté al lado; en otro turno, él u otro saca a quien
duerme. Cualquiera puede despertar a todos. Quien despierta no pelea ese turno, y en el
siguiente solo camina. Aparece en la casilla libre más cercana desde la que su calor no despierte a
ninguno; si hay varias igual de cerca, en la que menos caliente.

Quien lo saca **le cuenta lo que pasó a su manera**. Si confía en el capitán, el nuevo empieza con
2 más de lealtad; si desconfía, con 2 menos; en el medio, igual. Los que despiertan también pueden
despertar al siguiente, y cuentan lo que les contaron.

| Quién | Dónde duerme | Qué hace |
|---|---|---|
| Duarte, contramaestre de bodega | En el dormitorio de carga | Su gancho llega a 3 casillas en línea y trae 2 a quien engancha, enemigo o compañero. Si a un bicho le queda un hueco en el camino, se cae |
| Amparo, técnica de carga | Al fondo de la galería, tapada con cajas (si la despertaron antes, ver «Los relevos», ahí queda solo el hueco: el riel subió la cápsula) | Cuatro cargas, que lanza a 4 casillas o menos y estallan en el acto: 15 a quien esté en el centro, y 8 a los de alrededor, que además salen empujados |
| Lucio, capitán de reemplazo | En el pasillo, contra la pared, sin número | Recibe con su escudo los golpes dirigidos a quien tenga al lado. Trae un sobre sellado, que no abre mientras el capitán viva |

Antes de traer a alguien, el gancho lo anuncia: un panel dice cuántas casillas lo mueve y dónde
queda, y el tablero marca el recorrido en naranja. Recién ahí se confirma.

**La carga de Amparo** alcanza la casilla donde cae y las ocho de alrededor, sea de quien sea la
pieza que esté ahí. A los de alrededor los empuja 2 casillas alejándolos del centro (a un
perforador, 1); los frenan un muro, la carga u otra pieza. Un bicho que llega a un hueco del piso
se cae; un compañero se agarra del borde. No atraviesa muros, y una burbuja la para. Antes de
lanzarla, el tablero muestra a quién alcanza, cuánto pierde cada uno y adónde va a parar.

Si alguien de la tropa (Dante, Robles o Clara) seguía durmiendo en la sala de relevo, su cuna
también está acá: cuando esa sala se quedó sin corriente, el riel bajó las que seguían ocupadas.
Se los puede despertar, y no hace falta para terminar.

### El recorrido

Un camino largo y de ida, en cuatro partes: el **dormitorio de carga** (tres bichos despiertos y
cinco congelados), la **galería rota** (diecinueve; por los huecos del piso no se pasa: hay una
plancha sana en cada corte; al borde del primero, derecho desde la puerta, hay un perforador congelado:
Duarte lo engancha desde el otro lado del hueco y se cae, con la vida entera), el **pasillo** (nueve, y
tres despiertos; de frente no pasan más de dos) y el **depósito**, con veinte, cada vez más juntos a medida que se acerca a la pared
del fondo (eran treinta y ocho, y limpiarlo se hacía eterno). Si en el capítulo 2 se perdió la sala de relevo, lo que la tomó siguió bajando: hay
cuatro bichos más en el dormitorio.

### Las dos maneras de pasar el depósito

En la entrada, en la pared, está **el control de la calefacción** del depósito. Cualquiera lo enciende desde al lado, una
sola vez, y pregunta antes. Se derrite de golpe todo el hielo de la sala, y despiertan todos a la vez: ese turno
no actúan, y desde el siguiente vienen. La sala cambia: el piso y las paredes pierden la escarcha, y la
luz pasa de fría a cálida, en una ola que sale de la entrada. Al acercarse, la tripulación discute las dos opciones:

- **Encenderla y esperarlos en la entrada**, todos juntos y a cubierto. Por ahí no pasan muchos a la vez,
  Lucio cubre con el escudo, y a los que se amontonan les cae una carga de Amparo.
- **No encenderla** y pasar entre ellos de a uno, con cuidado, hasta el montacargas. Los que queden
  congelados pueden volver: en el nivel 8 suben desde la cubierta de carga.

También se los puede romper de a uno. Los congelados están puestos para que la segunda opción sea posible con los veinte en su lugar:
entre ellos siempre queda un camino por el que el calor de una persona no alcanza a despertar a ninguno. **Una
casilla puede cerrarlo**, así que antes de mover un congelado hay que volver a probarlo. `godot/tests/helada.gd`
guarda un recorrido entero de 32 turnos, con Greta y Maidana, que saca a los cinco con los 53 en el hielo (sin los seis que están despiertos desde el principio).

### El hielo más bajo

Los números del hielo son los mínimos con los que todavía se puede cruzar sin despertar a nadie, redondeados
a una idea fácil de recordar: **el roedor y el mosquito aguantan un turno con alguien pegado y despiertan en el
segundo; el cortador y el perforador aguantan dos, y despiertan en el tercero.** Salieron de un buscador que juega
con las reglas de verdad: una persona sola se calcula exacta (todas las maneras posibles de cruzar), y el grupo
entero con una búsqueda guiada por ese cálculo, con varias semillas.

- **Roedor: 8.** Con 7 no encuentra camino, salvo que baje Nico, que camina más, o que se empiece por Lucio.
- **Mosquito: 8.** Con 7 todavía pasa; quedó igual que el roedor.
- **Cortador: 12.** Con 11 solo pasa si se despierta primero a Lucio, que es el que está más lejos. Con 10, solo con Nico.
- **Perforador: 12.** Alcanzaría con 8, porque ninguno está junto a una cuna y se les pasa por al lado sin quedarse.
  Quedó igual que el cortador para que el más grande no sea el que menos aguanta.

Lo que sube el mínimo son los que están **al lado de las cunas**, porque una cuna encendida calienta dos turnos
seguidos como dos personas. Por eso el mosquito de junto a Duarte está en (8, 6) y el cortador de junto a Lucio en
(32, 17), a cuatro casillas: una más cerca, y el mosquito necesita 9 y el cortador 15.

### Cómo termina

**El montacargas** es la razón para llegar hasta el fondo: la compuerta por donde se bajó queda
trabada por el hielo, y no hay otra forma de volver a subir. Está en el rincón del depósito, contra
la pared ciega. No hay que encenderlo y no calienta nada: sube solo cuando están en la plataforma
todos los que siguen vivos, con los nuevos despiertos y nadie del enjambre despierto. Si queda uno
despierto, sube detrás por el hueco: por eso no arranca.

Los que sigan congelados no lo impiden, y se anotan para el capítulo siguiente. Se
pierde si caen todos los que están abajo.

En la mesa, si Amparo despertó en el nivel 2, Duarte desmiente lo de la refrigeración. Después le preguntan
al capitán qué llevan y por qué no van al planeta, y contesta que mañana, en esa misma mesa. Esa noche se
oyen pasos por afuera del casco.

### Dificultad medida

Un jugador automático sencillo (`godot/tests/helada.gd -- medir 10`), diez partidas por caso, con
la tripulación en los niveles que trae el mapa. Con `modo=calefaccion` la enciende y los espera en la
entrada; con `modo=romper` los rompe de a uno:

| Quiénes bajan | Gana | Turnos, con la calefacción | Bajas | Turnos, de a uno | Bajas |
| --- | --- | --- | --- | --- | --- |
| Maidana y Nico | 20 de 20 | 37,1 | 0,2 | 33,5 | 0,2 |
| Maidana y Noemí | 20 de 20 | 42,2 | 0,2 | 37,7 | 0,2 |
| Dante y Robles | 20 de 20 | 46,7 | 0,6 | 41,7 | 0,4 |
| Noemí y Greta | 20 de 20 | 43,3 | 0,1 | 37,9 | 0,1 |
| Nico y Clara | 20 de 20 | 39,6 | 0,3 | 35,1 | 0,2 |
| Con Maidana, Nico, Dante y Robles muertos | 20 de 20 | 44,0 | 0,1 | 37,9 | 0,0 |
| Cuatro abajo | 20 de 20 | 35,7 | 0,0 | 30,8 | 0,0 |

Con la calefacción hay entre 15 y 18 despiertos a la vez; de a uno, entre 4 y 8. El bot no tiene apuro, y
como no hay límite de turnos ni refuerzos, siempre llega.

**Sin despertar a nadie** se probó con otro jugador automático, que busca el camino con las reglas de
verdad, pelea contra los seis despiertos y, antes de elegir una jugada, mira si después queda por dónde seguir. Con
Nico lo logró en 11 de 12 partidas, en 28 a 37 turnos, con cada uno de los otros: Maidana, Greta, Noemí, Clara, Robles y Dante.
Sin Nico, en 3 de 16 (unos 40 turnos): Noemí y Maidana, Dante y Maidana, y Greta y Maidana. De las otras trece, en nueve cayó
alguien en la pelea del pasillo, con los 53 todavía en el hielo; en las otras cuatro despertó alguno durante esa misma pelea.
El camino está para cualquier pareja: sin Nico, lo difícil es ganarles a los tres del pasillo entre dos o tres, sin lugar donde esperar.

Las reglas están en `godot/src/core/game.gd` (sección «la nave: la helada»), el mapa en
`src/data/helada.map.js`, el guion en `src/data/helada.js`, y se prueban con
`godot/tests/helada.gd` (reglas y bot) y `godot/tests/cubierta.gd` (por la interfaz).

## Nivel 8: La sacudida

La mañana siguiente, en la mesa. El capitán va a contestar, y la gravedad falla: tira para un costado, con todos
sentados, y se apaga. El enjambre se prendió del casco en racimos, uno en cada punta, y está rompiendo lo que hay
debajo. Desde adentro no se les puede disparar. Pero lo que pasó solo se puede hacer a propósito: desde el puente se
enciende la gravedad de golpe, hacia un lado o hacia el otro, y todo lo que esté suelto cae para ahí. Con una
compuerta abierta en esa punta, les cae encima. Lo que pesa son ellos mismos.

### La nave

Cinco salas en cruz, cortadas de frente como una casa de muñecas: el puente en el medio y, en las
puntas, la cubierta de carga, el taller, el dormitorio y el comedor. Cada una mide 7 por 7 y tiene 12 de
fondo.

**No hay gravedad.** Con las botas magnéticas (las mismas de los niveles 1 y 6) se camina por el piso, por las paredes
y por el techo. Para pasar de una cara a otra se llega hasta el borde y se sigue caminando: el alcance de cada uno
cuenta las casillas de las dos. El enjambre hace lo mismo. Nadie puede soltarse ni caerse por un pozo: solo se cae
con la descarga.

Dos franjas del fondo atraviesan la nave entera. En cada posición, una es el **pasillo** por el que se va
de una sala a la otra y la otra es un **pozo** que llega hasta la punta de abajo. Lo que para quien está en el piso es
un pozo, para quien está en la pared es el pasillo.

### Mirar la nave

Los botones de girar la cámara inclinan la vista un cuarto de vuelta: la pared se ve como piso. La nave no se mueve. Al
elegir a alguien de la tripulación que está en otra cara, la vista gira sola hasta que quede parado, y también cuando
el cursor llega al techo o cuando pelea alguien que no se vería. Antes de cada descarga vuelve a quedar derecha.

### Cómo arranca

La tripulación empieza **repartida, con alguien en cada sala**: antes de que se abra el telón, el capitán (o
quien siga vivo) da la orden de repartirse. Ya entraron doce del enjambre, tres en cada punta, del otro lado de
la sala, y uno de cada tres está en una pared o en el techo. En cada una hay agarraderas en el piso para todos los que empiezan ahí, y el primer turno es de la
tripulación.

| Sala | Quiénes | Qué tienen enfrente |
| --- | --- | --- |
| Puente | Ibarra en el control de la gravedad, Quiroga y Clara (o Vera) | nada todavía: es adonde van a venir |
| Cubierta de carga | Maidana y Duarte | tres cortadores, del otro lado de la compuerta |
| Taller | Robles y Greta | un cortador, un perforador y un roedor |
| Dormitorio | Dante y Amparo | un mosquito, un cortador y un roedor |
| Comedor | Lucio, Nico y Noemí | un roedor y dos cortadores |

Si faltan algunos, los demás conservan su lugar. Con poca gente también hay menos bichos al empezar, y los
primeros están en el taller y en el comedor: uno encerrado en la punta de abajo sería peso regalado.

En el marcador de arriba a la derecha está la nave en chico, puesta como se la está mirando: qué compuertas están
abiertas, cuánto le falta a cada racimo (más claro, lo que está por caerle) y, con una flecha, hacia dónde va a caer
todo en la próxima descarga.

**Los pasos están en el objetivo**, encima del plano, y se marcan solos (`Game.roll_plan` y `_filas_de_la_sacudida`):
hacia qué sala cae todo y en cuántos turnos; abrir su compuerta con la manivela; llevar enemigos a las flechas, con
cuánto peso caería y cuánto hace falta; agarrarse todos. El peso no cuenta a la tripulación. Si el racimo de esa sala ya
se soltó, el paso es elegir el otro lado. Las dos manivelas que sirven quedan marcadas en el mapa. El primer turno los
explica una tarjeta que se queda hasta tocar algo; en el turno de la descarga, otra dice qué son los números y cuánto
pesa cada cosa, y después de caer todo se dice qué le llegó al racimo o por qué no le llegó nada. En la mesa, la
tripulación repasa los mismos pasos.

### La descarga

- **Cada dos turnos, al terminar el de la tripulación, la gravedad se descarga hacia un costado**: esa pared pasa a ser
  el piso, y después vuelve a no haber gravedad.
- Todo lo que no esté agarrado cae hacia ahí. Un solo cubo no duele; desde ahí, un punto por cada uno, hasta 10.
  Quien ya estaba contra esa pared no se lastima.
- Si alguien cae encima de otro, se lastiman los dos.
- Lo que cae por el pozo sigue hasta la punta de abajo; si la compuerta está abierta, sale de la nave.
  También la tripulación.
- El enjambre trepa, pero no se agarra: con cada descarga cae todo, menos **los mosquitos, que vuelan**. Entre una y
  otra van a buscar a quien está en el control.
- Antes se ve adónde va a parar cada pieza. En ese turno suena la alarma.

### El control de la gravedad

Está en el puente, sin nada cerca de donde agarrarse. Tarda dos turnos en cargar y descarga solo. Quien lo toma
queda atado: no se cae, pero no se mueve, no ataca, no contesta los golpes y su defensa vale la mitad. Hay que
cuidarlo. Elige **hacia qué lado** cae todo. Ibarra, que es quien mejor lo maneja, puede además **demorar la
descarga un turno**, dos veces en todo el capítulo. Si no hay nadie, descarga siempre hacia el mismo lado; si Ibarra
murió, puede tomarlo cualquiera.

### Agarrarse

- Las botas alcanzan para caminar, pero no aguantan la descarga. Cada **agarradera** sí, y sostiene a una persona.
  Están atornilladas a pisos, paredes y techos.
- Quien se agarra queda en la cara donde estaba, y desde ahí sigue caminando: por esa pared, a la sala de al lado o,
  por el borde, a otra cara.
- Los roedores las muerden: a la segunda, se rompen. Un perforador arranca a quien golpea.

### Soltar los racimos

Cada punta tiene una compuerta con dos manivelas. Abrirla desde cualquiera de las dos lleva la acción. Queda abierta
hasta la próxima descarga, aunque no quede nadie en la manivela, y **cuando ya cayó todo se cierra sola**, esté quien
esté al lado. Para la siguiente hay que volver a abrir, y la descarga cierra todas, también las que no se usaron.
Cuando la descarga va hacia esa punta, lo que sale le pega al racimo, y cada cosa pesa lo suyo: un roedor 1, un
cortador 2, un perforador 4, un bulto 3 y una persona 2. Lo que ya recibió no se pierde. Cuando junta lo que aguanta, se suelta:

| Punta | Aguanta | Qué manda adentro |
| --- | --- | --- |
| Cubierta de carga | 5 | cortadores y roedores, y antes que nada lo que quedó congelado en el nivel 7 |
| Taller | 6 | cortadores y perforadores |
| Dormitorio | 4 | mosquitos, cortadores y roedores |
| Comedor | 5 | roedores y cortadores |

Entran tres por turno entre todos los que queden prendidos, hasta dieciocho a la vez, y nunca más de dos mosquitos. A las
dieciséis descargas el casco no aguanta más y se pierde.

### Para qué sirve cada uno

| Quién | Qué hace aquí |
| --- | --- |
| Ibarra | El control de la gravedad: elige el lado y puede demorar la descarga |
| Nico | Llega antes que nadie a las manivelas |
| Duarte | Con el gancho trae a quien quedó lejos, o tira a un bicho al pasillo, para que se lo lleve la descarga |
| Amparo | Su carga empuja a varios a la vez, hacia donde vaya a caer todo |
| Clara (o Vera) | El señuelo los junta donde haga falta; la burbuja cubre a quien esté en el control |
| Dante | Tapa el pasillo, y es el único que puede empujar a un perforador |
| Greta (o Nico) | Repara agarraderas y suelda hasta tres nuevas donde quiera |
| Lucio | Planta el escudo y no se cae |
| Maidana, Robles, Noemí, Quiroga | Lo de siempre: pelear y curar |

Cualquiera puede **empujar** a un enemigo una casilla, en vez de atacarlo.

### Con poca gente

| Vivos | Racimos | Lo que aguantan | A la vez, como mucho |
| --- | --- | --- | --- |
| 9 o más | 4 | todo | 18 |
| 5 a 8 | 3 | todo | 13 |
| 3 o 4 | 2 | tres cuartos | 9 |
| 1 o 2 | 2 | la mitad | 4 |

### Cómo termina

Con el último racimo la nave queda libre, pero los motores venían a fondo y ya nada los frena: hay un
turno para agarrarse. Cuando arranca, se para de punta, el fondo pasa a ser el piso y se lleva la pared. Se salvan los que
estén agarrados y, al lado de cada uno, una persona más: **le da la mano**. Si el capitán sostiene a alguien,
esa persona gana dos puntos de lealtad; si lo sostienen a él, gana uno quien lo sostuvo.

La nave queda apuntando al planeta. Le piden al capitán que no corrija el rumbo, y lo corrige. Mañana se
abre la bodega.

### Lo que pasa al capítulo siguiente

`manos` (quién sostuvo a quién), `dichos.bodega` (qué contestó el capitán) y los bandos. No se pierde ninguna sala.

### Dificultad medida

Un jugador automático sencillo (`godot/tests/sacudida.gd -- medir 8`), ocho partidas por caso, con la tripulación en
los niveles que trae el mapa. La última columna es de antes de que las compuertas se cerraran solas con la descarga:

| Con quiénes | Gana | Turnos | Siguen vivos | Antes |
| --- | --- | --- | --- | --- |
| Los doce | 0 de 8 | 32,0 | 9,4 de 12 | 0 de 8 |
| Los doce, juntándolos con el señuelo | 4 de 8 | 31,6 | 10,4 de 12 | 3 de 8 |
| Los doce, con dos compuertas a la vez | 4 de 8 | 30,8 | 10,9 de 12 | 4 de 8 |
| Ocho | 8 de 8 | 22,9 | 7,2 de 8 | 8 de 8 |
| Seis | 7 de 8 | 22,8 | 4,8 de 6 | 8 de 8 |
| Cuatro | 8 de 8 | 13,5 | 2,4 de 4 | 8 de 8 |
| Cuatro, sin Ibarra | 0 de 8 | 26,2 | 0,4 de 4 | 0 de 8 |
| Dos fuertes: Quiroga e Ibarra | 1 de 8 | 18,4 | 0,4 de 2 | 4 de 8 |
| El capitán solo | 0 de 8 | 8,6 | 0 de 1 | 0 de 8 |
| Los doce, sin prever las descargas | 0 de 8 | 20,1 | 0 de 12 | 0 de 8 |
| Los doce, sin abrir ninguna compuerta | 0 de 8 | 32,5 | 7,6 de 12 | 0 de 8 |

Los doce no pierden gente: se les acaban las dieciséis descargas con un racimo sin soltar. Queda para balancear
jugándolo.

Las reglas están en `godot/src/core/game.gd` (sección «la nave: la sacudida»), la geometría de la cruz, con sus cuatro caras, en
`godot/src/core/cruz.gd`, el mapa en `src/data/sacudida.map.js`, el guion en `src/data/sacudida.js`, el
tablero en `godot/src/render/sacudida.gd`, y se prueban con `godot/tests/sacudida.gd` (reglas),
`godot/tests/vuelcos.gd` (por la interfaz, y partidas enteras) y `godot/tests/mando_sacudida.gd` (con el mando).

## Nivel 9: Mantener encendido

El motín. En la mesa, Ibarra le pide al capitán que abra la bóveda y pone sobre la mesa lo que encontró
(los registros del nivel 5 y, si pasó, que el capitán pudo detener la apertura de la antesala y no lo
hizo). Antes, a solas, Lucio le dice a Quiroga con números quién se le va si habla y quién si se calla.
Lo que se hizo en los ocho niveles anteriores decide a quién se tiene enfrente, y enfrente está la
tripulación que el propio jugador hizo subir de nivel.

### La respuesta

| Quiroga… | Cada uno elige según… | En la pelea |
| --- | --- | --- |
| **dice la verdad** | sus valores: si daría la vida por eso. La lealtad no cuenta | No se puede matar a nadie |
| **se calla** | la confianza que le quede en el capitán (1 o más se queda, −1 o menos se va; quien duda va con los que sean más) | A quien queda en el suelo se lo puede rematar, como una acción aparte |

Después de ver quién va con quién, **el jugador elige a cuál de los dos seguir**. Durante la pelea no se
convence a nadie hablando: los bandos no cambian más.

Solo los dos líderes tienen el bando fijo. Con la verdad dicha:

| | Por la misión | Por el planeta |
| --- | --- | --- |
| Nico | Dante murió: que haya servido para algo | Dante vive, y él quiere vivir |
| Dante | Nico murió | Nico vive |
| Maidana | Es una causa por la que daría la vida | Solo si se supo que el capitán dejó abrirse la antesala con gente adentro |
| Robles | El deber | Dante murió: ya no le entrega a nadie más |
| Noemí | Los mundos habitados son más vidas que esta nave | Murieron cuatro o más: no quiere ver a otro |
| Amparo | La encendió ella | Le tocó ser la médica: las vidas que cuida son estas |
| Duarte | Murió quien lo despertó | Firmó por una carga, no por esto |
| Clara | Leyó los cuatro registros y la cuenta cierra | No los leyó todos: para ella son carnada |
| Vera | Es su puesto | — |
| Greta | Va con los que sean más | Va con los que sean más |
| Lucio | Firmó sabiendo cuál era la misión | Solo si ya no se puede cumplir: sin nadie que repare la nave y sin comida |

**Lucio** es frío y maneja información que los demás no tienen: sabía de la baliza desde antes de subir
(la mentira del nivel 7 era sobre él) y aconseja al capitán mostrándole la cuenta, no lo que le
conviene oír. Lo del sobre es otra cosa: no dice qué hay adentro, y queda para el capítulo 10.

### Según cómo se llegue

- **Con la tripulación dividida**, hay motín.
- **Se calla y nadie desconfía**: a Ibarra no lo sigue nadie. Se va solo a la bóveda, y hay que llegar a él
  para hablar antes de que el enjambre lo mate.
- **Casi todos en contra**: el capitán resiste con los que queden.
- **Ibarra preso** (nivel 5): lo traen a la mesa. **Muerto**: habla quien menos confíe en el capitán; si no
  hay nadie en contra, solo queda el enjambre entre la mesa y la bóveda.
- **El capitán muerto**: el que se opone es Lucio. Si faltan los dos, la bóveda se abre sin pelea.
- **Solo dos, uno de cada lado**: es un duelo. No hay timón ni bóveda que valgan, termina cuando uno de
  los dos queda en el suelo, y los golpes pegan el 65 % para ambos. Si son Quiroga e Ibarra, es
  «Némesis». A niveles parejos Ibarra lleva ventaja: pega más fuerte y, con Anticipo, primero.

### El mapa, y las dos puntas

Lo que queda de la nave, a lo largo: la puerta de la bóveda en una punta, el puente en la otra y la mesa
en el medio. Hay dos caminos, el pasillo central (corto y fácil de tapar) y el de servicio, abajo. Cinco
compuertas se abren y se cierran a mano; el enjambre no las abre, pero en dos turnos las rompe. Arriba,
dos salas de la nave.

- **Dicha la verdad**, los de Ibarra van al **timón**: es quien sabe bajar la nave, y tiene que llegar en
  persona.
- **Callada**, van a **la bóveda**, que se abre con la tarjeta del capitán. Quien la lleva tiene un
  icono dorado al lado del del arma; la suelta al caer, y la puede levantar cualquiera.

**Sin límite de turnos.** Gana la misión si cae quien encabeza el motín; gana el planeta si llega, o si no
queda en pie nadie del otro lado.

### Los que caen, y el enjambre

Nadie muere de una vez: quien llega a cero **queda en el suelo**, y no da los golpes que le quedaban. Se
lo puede levantar y dejar en una sala, donde el enjambre no entra. Con un bicho encima aguanta tres
turnos. Al terminar el capítulo se levantan todos los que sigan vivos.

**El otro bando levanta primero a los suyos.** Si tiene a alguien en el suelo, el que esté más cerca va a
buscarlo, lo carga y lo lleva a una sala; mientras tanto los demás no avanzan: se quedan alrededor,
pelean con quien tengan al alcance y le abren paso. Recién cuando está a salvo vuelven a atacar. Quien
los encabeza va solo si no queda nadie más. Hay una excepción: si en ese turno ya pueden ganar (llegar
al timón, abrir la bóveda), lo hacen.

El enjambre está desde el primer turno y **no une a nadie**: ataca a quien tenga más cerca, sea de quien
sea. Siempre son seis (cuatro con cinco personas o menos, tres con dos): al que cae lo reemplaza otro,
por la popa rota o por los conductos.

Entre tripulantes los golpes pegan el 65 % (a quien encabeza el motín, el 32 %): se contienen, y la pelea
no se decide en un choque. Nico y Dante no se atacan. La primera vez que dos con historia se cruzan
hablan, y no dicen lo mismo si el capitán dijo la verdad que si se calló.

### Adentro de la bóveda

Termine como termine la pelea, **se entra caminando**. Es otro mapa (`src/data/boveda.map.js`), el lugar
más grande de la nave. Se entra a oscuras; con el primer latido la luz sale de la baliza, corre hasta las
paredes, y se ve que **adentro no hay nadie**: blindaje cerrado, sin una sola ventana, y la baliza en el
medio. Nadie pudo verla antes de abrir, ni la tripulación ni el enjambre: **la sienten a través del
blindaje**, y por eso siguen a la nave.

Entonces **el enjambre entra, a la vista, por la puerta que abrió la tripulación**. Deja de pelear, le pasa al
lado sin tocarla, baja al pozo, trepa por las paredes y se queda quieto alrededor de la baliza, a un brazo de
distancia. Siempre quiso eso: por eso golpeaba esa puerta en el nivel 4 y abría ese casco en el 6. La
tripulación estaba en el medio.

**Por qué estaba cerrada.** Para que no llegaran hasta ella. Si entran todos la aplastan, y los que siguen
afuera quedan sueltos y vuelven hacia los mundos habitados. Por eso la tripulación cierra la puerta: los que
alcanzaron a entrar no son tantos como para dañarla.

Si en el nivel 6 la bodega se dio por perdida, es lo mismo: la cubierta de carga se llenó, pero la bóveda es
la segunda puerta, la que aguantó, y adentro no había entrado ninguno.

No hay turnos ni pelea. Se puede mirar de cerca, una vez cada cosa:

- **El atril**: «Mantener encendido», y una sola firma, la de Amparo.
- **Los cajones** de la colonia: vacíos. El de atrás es un frente pintado.
- **El mapa de luz**: la nave, los mundos habitados muy atrás y la nube que la sigue, alejándose de ellos.
- **El enjambre.**
- **La baliza.** Al acercarse se reúnen todos alrededor, y termina el capítulo.

Entran todos, salvo si **el capitán se calló y ganó: entonces entra solo**, y nadie más se entera de lo que
hay. Se lo cuenta a la bitácora.

### Cómo termina

| Ganó | Qué pasa con la nave | Qué se hace con quien perdió |
| --- | --- | --- |
| Quiroga | Sigue, lejos de todos, con el enjambre detrás | Perdonarlo, encerrarlo o lanzarlo al espacio |
| Ibarra | Baja al planeta, y la baliza se suelta encendida | Perdonar al capitán, encerrarlo, lanzarlo al espacio, o **dejar que se quede** manteniéndola encendida; con él se quedan los que ya querían hacerlo |
| Nadie (no hubo motín) | Sigue, y ahora todos saben qué llevan | — |

Sin nadie que la mantenga, la baliza se apaga en unos días y el enjambre queda libre. Ahí empieza el
capítulo 10, que va a ser distinto para cada lado.

### Lo que pasa al capítulo siguiente

`motin`: qué contestó el capitán (`respuesta`), a quién siguió el jugador (`bando`), quién ganó y cómo
(`gana`, `como`), de qué lado estuvo cada uno (`reparto`), qué se hizo con quien perdió (`destino`),
quiénes se quedaron cuidando la baliza (`baliza`), quiénes cayeron y a quiénes remataron.

### Dificultad medida

Los dos bandos jugados por la misma máquina (`godot/tests/motin.gd -- medir 12`), doce partidas por caso,
con la tripulación en los niveles que trae el mapa:

| La respuesta, y a quién se sigue | Quién gana | Turnos | En el suelo al final | Mueren |
| --- | --- | --- | --- | --- |
| La verdad, con Quiroga | La misión, 10 de 12 | 12,7 | 3,7 | 0,3 |
| La verdad, con Ibarra | La misión, 9 de 12 | 15,2 | 4,2 | 0,4 |
| La verdad, sin Dante, Greta ni Clara | La misión, 12 de 12 | 12,2 | 2,8 | 0,2 |
| La verdad, sin Maidana, Lucio, Amparo ni Duarte | El planeta, 12 de 12 | 4,5 | 2,0 | 0,0 |
| Callada, con Quiroga | La misión, 10 de 12 | 16,7 | 4,6 | 0,6 |
| Callada, con Ibarra | La misión, 10 de 12 | 14,4 | 4,8 | 0,2 |
| Callada, sin Noemí, Nico ni Robles | El planeta, 9 de 12 | 12,7 | 3,9 | 0,2 |

Acá los dos bandos levantan a sus caídos, así que las partidas son un poco más largas que antes. Contra
quien no los levanta, el bando que rescata pierde terreno: gasta turnos en eso. Entre dos máquinas la
misión sale favorecida: le alcanza con tirar a una sola persona, y los del planeta tienen que cruzar la nave. Con Ibarra la partida es la difícil, y la cuida quien juega: la máquina no lo
espera ni le abre camino. Quiénes faltan pesa más que a quién se siga.

Las reglas están en `godot/src/core/game.gd` (sección «la nave: el motín»), la máquina del otro bando en
`godot/src/core/ai.gd` (`plan_mutiny`), los mapas en `src/data/motin.map.js` y `boveda.map.js`, el guion en
`src/data/motin.js`, y se prueban con `godot/tests/motin.gd` (reglas y máquina), `bandos.gd` (por la
interfaz) y `mando_motin.gd` (solo con el mando).

## Para más adelante

Ideas ya decididas que todavía no tienen capítulo.

### Recuperar la sala de relevo

Si en «Deshielo» se rompen las cápsulas de la tarima y la sala se da por perdida, Ibarra no puede
volver a buscar a nadie en el nivel 4. Quienes dormían en las cunas frías no mueren: el riel las
baja a la cubierta de carga y se los puede despertar en el nivel 7. Queda la idea de un capítulo
para recuperar la sala; la campaña ya guarda que se perdió.

### La adrenalina con la médica viva

Hoy la adrenalina solo se autoriza si no hay médica a bordo. Más adelante se desbloquea también con
ella viva, y ahí empiezan a aparecer los armarios de suministros en los mapas.

### Final del motín: el planeta

El capítulo 10, si en el 9 ganó el bando del motín (si siguió la misión, es otro): la tripulación ya está
asentada en el planeta al que se desvió la nave y el enjambre cae sobre el asentamiento en
oleadas que no se terminan. Tiene que sentirse la desesperación: un capítulo casi imposible.

- **Perder ahí es un final**, no una pantalla de reintento.
- **Ganar tiene que ser una hazaña**: abatir 100 o 150 bichos del enjambre, o aguantar 100
  turnos. Algo que parezca imposible, pero que le dé sentido a pelear de verdad.
- **El destino del capitán ya lo decidieron** en el nivel 9: bajó con ellos, bajó preso, se quedó en la
  bóveda cuidando la baliza o lo lanzaron al espacio. Si se quedó, les dio más tiempo.

## El simulador del guion

<https://asimplesurfer.github.io/gamefire/guion/>

Una página donde cada capítulo se lee como en la partida: el telón con los dos retratos (se
enciende el que habla), el cuadro de diálogo escribiéndose, la sala del juego de fondo, los títulos
de cada escena y las decisiones, que se contestan ahí mismo.

- **Andar.** Clic en la pantalla, espacio, Enter o → para seguir; ← para volver; «Automático»
  avanza solo; la barra de abajo salta de escena en escena. Al volver a entrar se sigue donde estaba.
- **Libreto**, al costado: todo lo que se dice, con la línea en pantalla marcada; tocar una lleva a
  ella. Lo que en esta partida no se dice va plegado («+ 3 líneas según la partida»), con el motivo.
- **Quién está**, debajo: un clic saca o devuelve a cada tripulante, y la escena cambia en el
  momento. Quien muere en un capítulo falta también en los que siguen. En el capítulo 2, debajo de
  quien falta se elige si cayó en popa, al empezar el asedio o al final; y para los que duermen, si
  su cápsula se rompe o si despiertan y caen después. «Qué pasó y qué se decide» tiene lo demás: las
  salas perdidas, la comida, las cápsulas, el ciclo, el señuelo.
- **Buscar** (tecla /): en los nueve capítulos, también en lo que no se dice, y por quién habla.
- Una línea que en esta partida no se dice se muestra suelta, con un botón para **armar una partida
  en que se diga**: busca la que menos cambie.

**Cambiar los diálogos.** «Editar» (tecla E) cambia el texto en el mismo cuadro; también se puede
quitar la línea, agregar otra después y elegir quién la dice, cambiar los textos de una decisión o
dejar una nota. El cambio se ve enseguida en la escena y queda en la pestaña **Cambios**, con lo de
antes y lo de ahora. Irse a otra línea sin guardar no pierde lo escrito. En la página web los
cambios quedan en el navegador y se copian para pasarlos por el chat; en el artefacto de Claude
quedan en la base de la página (colección `cambios`), y desde ahí se pasan al juego.

Para pasarlos al juego: `node tools/guion/aplicar.mjs <archivo>`, con lo copiado o con los documentos
de la colección. Escribe cada texto en `src/data/*.js`, vuelve a generar los datos y comprueba que
todos hayan quedado; lo que no puede resolver solo (las notas) lo lista al final. `--probar` dice
qué haría sin escribir. Después hay que correr las pruebas y exportar la web.

Lo que se puede elegir en cada capítulo:

En el capítulo 3 se elige quién cayó antes, en la sala o del otro lado de la compuerta,
cuántas cajas de comida se salvaron, para qué quedó la rama y si el temblor se adelantó.

En el capítulo 4 se elige quiénes suben al carro, quién cayó antes, en el túnel o en la sala
grande, cuánta comida hay y cuánta se reparte, cuánta espuma queda, cuántas grietas siguen
abiertas y cómo termina (cae el perforador, cede la puerta o se pierde el carro). La página
deduce quién va por refuerzos, a quién despierta y en manos de quién está el señuelo.

En el capítulo 5 se elige además cuánta comida hay y cuánta se reparte, qué salas se perdieron, cuántas grietas quedaron abiertas, quién despertó, qué hace Greta
al ver la tarjeta, cuántas terminales se registran, cómo termina quien la lleva (vuelve a
tiempo, no vuelve o cae), qué hace el capitán con él y qué queda en el comedor. La página
deduce sola quién se lleva la tarjeta, quién está en la consola y si Vera tomó el puesto de
Clara (y ahí también se elige si cae). Las conversaciones de
la mesa aparecen como escenas optativas, con lo que deja cada una.

En el capítulo 4, si la puerta cede, se elige si el capitán detiene la apertura y, debajo de cada
retrato, quién no llega a salir.

En el capítulo 6 se elige con qué se llega (comida, salas perdidas, registros leídos, cómo está
la tripulación con el capitán), quién quedó a la deriva, qué contesta el capitán cada vez y cómo
se vuelve. Debajo de cada respuesta dice a quién le cambió la confianza, y arriba, de qué lado
quedó cada uno.

En el capítulo 8 se elige quién está en el control de la gravedad, cuántos racimos se sueltan, qué contesta el capitán de la
bodega, quién no aguanta una caída, sale por una compuerta o no se agarra a tiempo, y quién le da la mano a
quién al final. La página deduce cuántos racimos hay, quién le discute al capitán y de qué lado queda
cada uno.

En el capítulo 9 se elige cómo se llega (con quiénes, cuánto confía cada uno, qué registros se leyeron, si se
supo lo de la antesala, quién despertó a Duarte), qué contesta el capitán, a quién se sigue, quién gana,
quién cae o muere en el camino y qué se hace con quien perdió. Debajo de cada retrato dice de qué lado queda y por qué.
Las charlas al cruzarse en la pelea van aparte, como escenas optativas.

En el capítulo 7 se elige quiénes bajan, quién saca a cada dormido de su cuna (y si es en el
camino o al final), cómo venía la confianza en el capitán y qué se perdió antes. La página dice qué
versión le tocó a cada uno.

- **★** marca las líneas exclusivas de un personaje: las dice él y, si faltara, nadie las
  diría en su lugar (lo que nota Greta, los comentarios de Ibarra). Se calcula sacando al
  personaje de la sala: si junto a su línea aparece otra dicha por otro, es un reemplazo y
  no lleva estrella.
- «en lugar de…» y «porque falta…» marcan las líneas que alguien dice porque otro no está.

Los textos no se copian a mano: `node tools/guion/datos.mjs` arma `docs/guion/datos.js` a
partir de `src/data/nave1.js`, `nave2.js`, `cosecha.js`, `tunel.js`, `nave3.js`, `casco.js`, `helada.js`, `peso.js`,
`motin.js` y `elenco.js`, y hay que correrlo cada vez que cambia un diálogo. Las condiciones (`docs/guion/motor.js`) son las mismas que
usa el juego en `godot/src/main.gd`; `node tools/guion/prueba.mjs` comprueba que los datos
estén al día, que el simulador conozca todas las condiciones que el guion usa, que cada línea tenga su
fondo y sus retratos, que todos los textos se puedan cambiar y que en los
casos que revisan `godot/tests/relevo.gd`, `huerta.gd`, `garganta.gd`, `mesa.gd`, `casco.gd`, `helada.gd`, `botiquin.gd`,
`salas.gd` y `bandos.gd` diga lo mismo que el
juego. Desde el capítulo 5, si Clara murió, Vera también puede faltar desde antes. Los retratos salen de
`python3 tools/guion/retratos.py`, y los fondos, del juego mismo: `bash tools/guion/fondos.sh <godot>`, que
hay que correr si cambia cómo se ve una sala.
