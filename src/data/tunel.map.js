// Mapa del capítulo 4 de la campaña de la nave: la garganta. Son dos tableros, uno detrás
// del otro en el mismo capítulo: el túnel que el perforador mayor abrió por debajo de la
// sala de agricultura, y la antesala de la bodega, adonde lleva. La leyenda de las casillas
// está en src/data/terrain.js (grupo «Nave»; las de aquí van con signos).
//
// No se parece a los anteriores: en el túnel nadie camina. La tripulación va en un carro de
// carga que maneja el jugador, y lo que se decide es a qué velocidad, por qué carril y qué
// se deja sin sellar atrás. En la sala hay una sola cosa que derribar, y no se la puede
// golpear hasta que ella misma se golpee.
//
//   rows (el túnel, de izquierda a derecha)
//     ~     el piso del túnel        =     sus paredes
//     %     escombro: el carro choca <  >  una grieta del casco, abierta o sellada
//     ^     la nave todavía entera: no se escribe en el mapa. Al empezar la partida, todo
//           lo que el perforador tiene por delante es esto, y se vuelve túnel a su paso
//   sala.rows (la antesala de la bodega)
//     ,     la cubierta de carga     {     sus mamparos
//     |  ;  una columna, entera o derribada
//     [  ]  la puerta de la bodega, entera o rota
//     :     la boca del túnel        }     la compuerta de servicio, por donde llegan los demás
//     @     el carro, donde quedó    $     una pared de espuma

export default {
  rows: [
    '========================================',
    '~~~~~~~~~~~~~~===~~~~~~~~~~~~~~~~==~~~~~',
    '~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~',
    '~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~',
    '~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~',
    '~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~',
    '~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~',
    '~~~~~~~~~~~~~~~~~~~~~===~~~~~~~~~~~~~~~~',
    '========================================'
  ],

  // El carro: su casilla de arriba a la izquierda, tres de largo por dos de ancho. Se maneja
  // una vez por turno: la velocidad (vel, las casillas que avanza) sube hasta cambio, baja
  // hasta freno y no pasa de tope, y de paso puede correrse hasta giro carriles (giroRapido desde la
  // velocidad rapido). Si nadie lo maneja, sigue derecho a la misma velocidad.
  //   golpe   lo que le hace a cada uno de los que van arriba chocar contra un escombro (a
  //           nadie lo deja con menos de 1 de vida). El carro se frena en seco, y lo que
  //           tenía delante queda hecho pedazos
  //   baranda lo que le quita al daño que reciben los que van arriba
  //   plancha lo que le hace a un perforador llevárselo por delante; a los chicos los aplasta
  //   meta    hasta dónde tiene que llegar su punta para entrar en la sala; de ahí no pasa
  //   alcance desde el carro, el soplete llega a esta distancia
  //   lugares cuántos van
  cart: { x: 1, y: 3, vel: 3, cambio: 2, freno: 3, tope: 6, giro: 2, giroRapido: 1, rapido: 5, golpe: 3, plancha: 30, baranda: 1, meta: 37, alcance: 2, lugares: 4 },

  // El perforador, mientras se lo persigue: va delante, por el medio, y avanza paso casillas
  // al final de cada turno. El túnel lo abre él: lo que tiene por delante es la nave, entera. Con alguien rociado con el señuelo gira la cabeza y afloja
  // (lento). largo: de la punta de la cola a donde la cabeza muerde. Cuando llega al final del túnel empieza a golpear la puerta de la bodega: cada
  // turno que el carro tarda de más es un golpe.
  prey: { x: 9, y: 3, largo: 11, ancho: 3, paso: 5, lento: 3 },

  // Lo que deja a su paso. Cada cosa aparece cuando el perforador la deja atrás, siempre en el
  // mismo lugar. Los escombros caen en montones, uno de cada lado por vez, y las grietas se abren de
  // los dos: hay que ir de una pared a la otra. Yendo a velocidad 5, cada montón se ve un turno
  // antes de llegar, a tiempo de esquivarlo; pegado a la pared hay que aflojar. Se puede cruzar entero
  // a esa velocidad sin chocar, pero no en línea recta (revisar_el_camino, en godot/tests/tunel.gd).
  trail: [
    { x: 6, y: 0, que: 'grieta' }, { x: 13, y: 0, que: 'grieta' },
    { x: 12, y: 6, que: 'escombro' }, { x: 12, y: 7, que: 'escombro' }, { x: 13, y: 6, que: 'escombro' },
    { x: 11, y: 2, que: 'roedor' }, { x: 14, y: 5, que: 'cortador' },
    { x: 16, y: 8, que: 'grieta' },
    { x: 16, y: 2, que: 'escombro' }, { x: 16, y: 3, que: 'escombro' }, { x: 17, y: 3, que: 'escombro' },
    { x: 18, y: 5, que: 'roedor' }, { x: 19, y: 6, que: 'roedor' },
    { x: 22, y: 0, que: 'grieta' },
    { x: 21, y: 5, que: 'escombro' }, { x: 21, y: 6, que: 'escombro' }, { x: 22, y: 6, que: 'escombro' },
    { x: 23, y: 3, que: 'cortador' }, { x: 25, y: 2, que: 'cortador' },
    { x: 28, y: 8, que: 'grieta' },
    { x: 27, y: 1, que: 'escombro' }, { x: 27, y: 2, que: 'escombro' }, { x: 27, y: 3, que: 'escombro' }, { x: 28, y: 2, que: 'escombro' },
    { x: 32, y: 0, que: 'grieta' }, { x: 33, y: 8, que: 'grieta' },
    { x: 33, y: 6, que: 'perforador' }, { x: 35, y: 3, que: 'roedor' }
  ],

  // Las grietas del casco. Con max abiertas a la vez, la nave se parte. Se sellan con el
  // soplete (en el túnel, desde el carro y a alcance casillas; en la sala, desde al lado) o
  // con una carga de espuma. Mientras siga abierta, cada una suelta un bicho cada every
  // turnos, de los de cls, en rueda. Las que quedan abiertas en el túnel siguen rajando
  // hasta la sala.
  //   sinNadie  si no queda nadie que pueda sellar, el casco aguanta más
  hull: { max: 6, sinNadie: 9, need: 1, every: 3, cls: ['mosquito', 'cortador', 'mosquito', 'roedor'] },
  spawn: { max: 8 },

  // Lo que persigue al carro, haya o no grietas abiertas: desde el turno desde, cada every
  // turnos, n bichos de los de cls (en rueda) aparecen a detras casillas del carro.
  chase: { desde: 1, every: 1, n: 1, detras: 4, cls: ['mosquito', 'mosquito', 'cortador', 'mosquito', 'roedor'] },

  // La espuma de sellado que lleva la operadora: cuántas cargas para todo el capítulo, hasta
  // cuántas casillas de largo hace una pared y cuántos turnos dura.
  foam: { cargas: 4, largo: 3, dura: 3 },
  // Si no queda ni operadora ni relevo, alguien más carga con el aerosol: el primero de quien
  // que esté vivo. Rocía y echa espuma a alcance casillas; la burbuja no sabe hacerla.
  spray: { alcance: 3, quien: ['noemi', 'amparo', 'nico', 'dante', 'greta', 'quiroga', 'maidana', 'robles', 'ibarra'] },

  // Quien no va en el carro porque va por refuerzos: el primero de por que esté vivo. A mitad
  // de la persecución (cuando la punta del carro pasa radio) avisa, y cuando todos los del
  // carro están en la sala llega por la compuerta de servicio con los que quedaron. Trae
  // también, si sigue dormido en la sala de relevo y esa sala no se perdió, al primero de
  // despierta: nadie que duerma aparece si no lo despertó alguien. Con el capitán vivo, sin
  // salas perdidas y con menos de bajas muertos, pide autorización; si no, lo decide solo.
  rescue: { por: ['ibarra', 'maidana'], despierta: ['robles', 'dante'], radio: 18, bajas: 2 },

  sala: {
    // Detrás de la puerta, a la derecha, hay una esclusa y otra puerta: no se ven (macizas) hasta
    // que la primera cede (apertura.esclusa).
    rows: [
      '{{{{{{{{{{{{{{{{{{{{{{{{{    ',
      '{,,,,,,,,,,,,,,,,,,,,,,,{    ',
      '{,,,,,,,,,,,,,,,,,,,,,,,{    ',
      '{,,,,,|,,,,,,,,,,|,,,,,,{    ',
      '{,,,,,,,,,,,,,,,,,,,,,,,{    ',
      '{,,,,,,,,,,,|,,,,,,,,,,,{    ',
      '{,,,,,,,,,,,,,,,,,,,,,,,{{{{{',
      ':@@@,,,,,,,,,,,,,,,,,,,,[{{{{',
      ':@@@,,,,,,,,,,,,,,,,,,,,[{{{{',
      ':,,,,,,,,,,,,,,,,,,,,,,,[{{{{',
      '{,,,,,,,,,,,,,,,,,,,,,,,{{{{{',
      '{,,,,,,,,,,,|,,,,,,,,,,,{    ',
      '{,,,,,,,,,,,,,,,,,,,,,,,{    ',
      '{,,,,,|,,,,,,,,,,|,,,,,,{    ',
      '{,,,,,,,,,,,,,,,,,,,,,,,{    ',
      '{,,,,,,,,,,,,,,,,,,,,,,,{    ',
      '{{{}}{{{{{{{{{{{{{{{{{{{{    '
    ],
    // Las columnas. Cada una aguanta un solo golpe: se derrumba y raja el casco en grieta.
    columnas: [
      { id: 'a', x: 6, y: 3, grieta: [6, 0] }, { id: 'b', x: 6, y: 13, grieta: [7, 16] },
      { id: 'c', x: 12, y: 5, grieta: [12, 0] }, { id: 'd', x: 12, y: 11, grieta: [12, 16] },
      { id: 'e', x: 17, y: 3, grieta: [18, 0] }, { id: 'f', x: 17, y: 13, grieta: [18, 16] }
    ],
    // Por dónde asoman aquí las grietas que quedaron abiertas en el túnel.
    arrastre: [[3, 0], [9, 0], [10, 16], [15, 0], [15, 16]],
    // La puerta de la bodega: cuántos golpes aguanta.
    puerta: { hp: 7, x: 24, y: 8 },
    // Si cede, el perforador queda trabado en el vano y la antesala se abre al vacío al cabo de
    // turnos turnos: hasta entonces se puede salir por la compuerta. Si el capitán frena la
    // apertura, quedan pared turnos para matarlo antes de que llegue a la bodega.
    //   entra    cuántas casillas se mete: la cabeza entera queda en la esclusa
    //   esclusa  lo que se abre detrás de la puerta [x0, y0, x1, y1]; ultima, la puerta del fondo
    apertura: { turnos: 5, pared: 4, compuerta: [[3, 16], [4, 16]], entra: 4, esclusa: [24, 7, 27, 9], ultima: [28, 7, 28, 9] },
    // El perforador mayor en la sala. La cabeza ocupa tres por tres (x, y es su centro), el
    // resto del cuerpo, unas nueve casillas más, se arrastra detrás, y, delante, la boca ocupa otras tres casillas: son las únicas donde se le puede pegar, y solo mientras
    // está aturdido. Al terminar cada turno de la tripulación:
    //   si alguien está rociado con el señuelo, corre hacia él en línea recta. Si una columna
    //   (o una pared de espuma, o el carro) se le cruza después de haber corrido carrera
    //   casillas o más, se estrella: pierde choque de vida (chicle, contra la espuma) y pasa
    //   el turno siguiente aturdido. Si no, a quien persigue le hace golpe de daño, y a quien
    //   se le cruce, paso
    //   si no, vuelve a la puerta (anda anda casillas) y la golpea
    // Con la mitad de su vida o menos (furia) entran más bichos por la boca del túnel.
    mayor: { x: 21, y: 8, golpe: 14, paso: 8, choque: 14, chicle: 8, carrera: 3, anda: 8 },
    // Lo que entra por la boca del túnel al final de cada turno, en rueda, mientras no haya
    // max en pie: uno, cada otro turnos uno más, y con furia otro más.
    boca: { x: 0, y: 8, otro: 2, cls: ['mosquito', 'cortador', 'mosquito', 'cortador'], max: 13 },
    // Dónde quedan los que venían en el carro, y dónde los que llegan por la compuerta.
    bajan: [[4, 7], [4, 8], [3, 9], [4, 9], [5, 8], [2, 9]],
    llegan: [[4, 14], [3, 14], [5, 14], [3, 15], [4, 15], [2, 14], [5, 15], [2, 15]],
    // Vera, si tiene que tomar el proyector de la operadora, llega por ahí.
    suplente: [4, 15],
    // Lo que espera en la sala; los de muchos y los cortadores, solo si los nuestros son
    // más de few.crew.
    units: [
      { cls: 'mosquito', x: 16, y: 6 }, { cls: 'mosquito', x: 16, y: 10 }, { cls: 'cortador', x: 10, y: 7 },
      { cls: 'mosquito', x: 12, y: 2, muchos: true }, { cls: 'mosquito', x: 12, y: 14, muchos: true }, { cls: 'cortador', x: 10, y: 10, muchos: true }
    ]
  },
  // Con crew o menos de los nuestros en total, el perforador tiene menos vida (vida, en %) y
  // hay menos enjambre: no más de max a la vez, los que persiguen al carro llegan cada chase
  // turnos (con solos o menos, no los persigue nadie) y por la boca del túnel no entra uno de
  // más antes de la furia.
  few: { crew: 6, vida: 75, max: 6, chase: 3, solos: 4 },

  pantry: { cajas: 4 },
  relief: { id: 'nico', cls: 'relevo' },
  stand: { de: 'clara', id: 'vera', cls: 'radista', name: 'Vera', look: 'veraCasco', x: 5, y: 2 },
  adrenaline: { sin: 'noemi' },

  // La tripulación, al borde del túnel: de ahí suben al carro los que se elijan. Quien
  // todavía dormía (robles, dante, clara: despierto) solo está si despertó antes.
  units: [
    { id: 'quiroga', cls: 'capitan', team: 'player', name: 'Quiroga', x: 6, y: 3, look: 'quiroga' },
    { id: 'ibarra', cls: 'segundo', team: 'player', name: 'Ibarra', x: 7, y: 3, look: 'ibarra' },
    { id: 'maidana', cls: 'artillero', team: 'player', name: 'Maidana', x: 5, y: 3, look: 'maidana' },
    { id: 'noemi', cls: 'medica', team: 'player', name: 'Noemí', x: 6, y: 4, look: 'noemi' },
    { id: 'amparo', cls: 'socorrista', team: 'player', name: 'Amparo', x: 4, y: 4, look: 'amparo', despierto: true },
    { id: 'greta', cls: 'ingeniera', team: 'player', name: 'Greta', x: 5, y: 4, look: 'greta' },
    { id: 'nico', cls: 'grumete', team: 'player', name: 'Nico', x: 7, y: 4, look: 'nico' },
    { id: 'robles', cls: 'teniente', team: 'player', name: 'Robles', x: 5, y: 5, look: 'robles', despierto: true },
    { id: 'dante', cls: 'infante', team: 'player', name: 'Dante', x: 6, y: 5, look: 'dante', despierto: true, protocolo: true },
    { id: 'clara', cls: 'operadora', team: 'player', name: 'Clara', x: 7, y: 5, look: 'clara', despierto: true, protocolo: true },
    // lo que ya anda suelto por el túnel
    { cls: 'mosquito', team: 'enemy', x: 0, y: 1, ai: 'hunt' },
    { cls: 'mosquito', team: 'enemy', x: 0, y: 6, ai: 'hunt' },
    { cls: 'cortador', team: 'enemy', x: 7, y: 6, ai: 'hunt' }
  ]
};
