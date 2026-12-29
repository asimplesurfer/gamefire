// Mapa del capítulo 3 de la campaña de la nave: la cubierta central, durante el turno
// franco. Casillas, compuertas, cajas, terminales y unidades. La leyenda de las casillas
// está en src/data/terrain.js (grupo «Nave»).
//
// No se parece a los dos anteriores. En popa se avanza hacia las aberturas; en el
// dormitorio se aguanta en el centro. Acá nadie ataca ni defiende una sala: la tripulación
// come en el comedor, con todos los mamparos de la cubierta cerrados, y decide cuántas
// compuertas abre para ir a buscar suministros. Son dos tableros en uno:
//
//   arriba, la cubierta central (filas 0 a 10)
//     h l A   el comedor, en el medio: la mesa larga (A) y sus asientos (l)
//     U       la consola de compuertas, en una esquina del comedor
//     x       el anillo de pasillos que rodea al comedor, de dos casillas de ancho, y los
//             cuatro depósitos de las esquinas (dos por dos), con dos cajas cada uno
//     I       las compuertas, cerradas: las cuatro del comedor, las de los cuatro
//             depósitos y los cuatro mamparos que cortan el anillo (de dos hojas)
//     V v     los conductos: el de proa y el de popa sueltan enjambre; los de babor y
//             estribor están soldados, salvo que se haya perdido una sala
//   abajo, el pasillo de servicio de babor (filas 11 a 16), sin paso a la cubierta
//     i W     un pasillo largo y cuatro cuartos cerrados, cada uno con su terminal (N)
//     R       la compuerta por donde entra, y se retira, quien robó la tarjeta
//     V       el conducto del fondo: por ahí llega más enjambre mientras él esté adentro

export default {
  rows: [
    'HHHHHHHHHHVHHHHHHHHHH',
    'HxxHxxxxxxxxxxxxxHxxH',
    'HxxIxxxxxxxxxxxxxIxxH',
    'HHHHIIHHHHIHHHHIIHHHH',
    'HHHHxxHhlllllUHxxHHHH',
    'HHHvxxIlAAAAAlIxxvHHH',
    'HHHHxxHhlllllhHxxHHHH',
    'HHHHIIHHHHIHHHHIIHHHH',
    'HxxIxxxxxxxxxxxxxIxxH',
    'HxxHxxxxxxxxxxxxxHxxH',
    'HHHHHHHHHHVHHHHHHHHHH',
    'WWWWWWWWWWWWWWWWWWWWW',
    'WiNiWWiNiWWiNiWWiNiWW',
    'WiiiWWiiiWWiiiWWiiiWW',
    'WWIWWWWIWWWWIWWWWIWWW',
    'RiiiiiiiiiIiiiiiiiiiV',
    'WWWWWWWWWWWWWWWWWWWWW'
  ],

  // El descanso dura turns turnos, y cada sala que se haya perdido antes le quita menos.
  // Al terminar el último, lo que esté en el comedor es lo que la tripulación se lleva.
  rest: { turns: 10, menos: 2, min: 5 },

  // Las compuertas. Cada una es una o dos casillas (hojas) que se abren y se cierran
  // juntas. sector 'cubierta': las maneja la consola, y cualquiera las mueve a mano desde
  // al lado. sector 'servicio': están bajo la llave del capitán; a mano solo las mueve
  // quien lleva su tarjeta, y la consola recién cuando alguien la sigue (ver nave3.js).
  // name: cómo la nombra la consola.
  doors: [
    { id: 'comedorPopa', tiles: [[10, 3]], sector: 'cubierta', name: 'Comedor, a popa' },
    { id: 'comedorProa', tiles: [[10, 7]], sector: 'cubierta', name: 'Comedor, a proa' },
    { id: 'comedorBabor', tiles: [[6, 5]], sector: 'cubierta', name: 'Comedor, a babor' },
    { id: 'comedorEstribor', tiles: [[14, 5]], sector: 'cubierta', name: 'Comedor, a estribor' },
    { id: 'despensa', tiles: [[3, 2]], sector: 'cubierta', name: 'Despensa' },
    { id: 'enfermeria', tiles: [[17, 2]], sector: 'cubierta', name: 'Enfermería' },
    { id: 'panol', tiles: [[3, 8]], sector: 'cubierta', name: 'Pañol de armas' },
    { id: 'taller', tiles: [[17, 8]], sector: 'cubierta', name: 'Taller' },
    { id: 'baborPopa', tiles: [[4, 3], [5, 3]], sector: 'cubierta', name: 'Mamparo de babor, a popa' },
    { id: 'baborProa', tiles: [[4, 7], [5, 7]], sector: 'cubierta', name: 'Mamparo de babor, a proa' },
    { id: 'estriborPopa', tiles: [[15, 3], [16, 3]], sector: 'cubierta', name: 'Mamparo de estribor, a popa' },
    { id: 'estriborProa', tiles: [[15, 7], [16, 7]], sector: 'cubierta', name: 'Mamparo de estribor, a proa' },
    { id: 'radio', tiles: [[2, 14]], sector: 'servicio', name: 'Cuarto de radio' },
    { id: 'cartas', tiles: [[7, 14]], sector: 'servicio', name: 'Cuarto de cartas' },
    { id: 'sobrecargo', tiles: [[12, 14]], sector: 'servicio', name: 'Oficina del sobrecargo' },
    { id: 'archivo', tiles: [[17, 14]], sector: 'servicio', name: 'Archivo del capitán' },
    { id: 'servicio', tiles: [[10, 15]], sector: 'servicio', name: 'Mamparo del pasillo de servicio' }
  ],

  // La consola: desde las casillas de al lado, quien tenga consola en su clase da órdenes a
  // las compuertas (la ingeniera, dos por turno; el grumete, una). puesto: dónde arranca
  // quien la maneja, el primero de quien que esté en la tripulación.
  console: { x: 13, y: 4, puesto: [12, 4], quien: ['greta', 'nico'] },

  // Las cajas de los depósitos. Quien se pare encima de una la carga; mientras la lleva no
  // ataca ni responde, y anda una casilla menos. Entregada en el comedor, cuenta para los
  // capítulos que siguen (kinds dice qué da cada una).
  crates: [
    { tipo: 'raciones', x: 1, y: 1 }, { tipo: 'raciones', x: 1, y: 2 },
    { tipo: 'botiquin', x: 19, y: 1 }, { tipo: 'botiquin', x: 19, y: 2 },
    { tipo: 'celulas', x: 1, y: 8 }, { tipo: 'celulas', x: 1, y: 9 },
    { tipo: 'chapas', x: 19, y: 8 }, { tipo: 'chapas', x: 19, y: 9 }
  ],
  kinds: {
    raciones: { name: 'Raciones', una: 'una caja de raciones', varias: 'cajas de raciones', lugar: 'Despensa',
      text: 'Con dos cajas, la tripulación empieza el capítulo que sigue con la vida entera. Por cada caja que falte, todos empiezan con 3 de vida menos.' },
    botiquin: { name: 'Botiquín', una: 'una caja de botiquín', varias: 'cajas de botiquín', lugar: 'Enfermería',
      text: 'Por cada caja, cada tripulante lleva una dosis de adrenalina en el capítulo que sigue, haya o no médica a bordo.' },
    celulas: { name: 'Células', una: 'una caja de células', varias: 'cajas de células', lugar: 'Pañol de armas',
      text: 'Por cada caja, las armas de la tripulación hacen 1 más de daño en el capítulo que sigue.' },
    chapas: { name: 'Chapas', una: 'una caja de chapas', varias: 'cajas de chapas', lugar: 'Taller',
      text: 'Cada caja es un parche: en el capítulo que sigue, una abertura que pida varias pasadas de soplete se cierra en una sola.' }
  },
  // Cuántas cajas de raciones hacen falta, y cuánta vida cuesta cada una que falte.
  hunger: { need: 2, hp: 3 },

  // Los conductos. Mientras dura el descanso, de cada uno abierto sale un bicho cada every
  // turnos, al final del turno, desde el turno first; cls dice cuáles, en rueda. Quien
  // suelda los cierra desde la casilla de al lado. si: el conducto solo está abierto si
  // esa sala se perdió (si no, arranca soldado). desde: 'intruso' es que no suelta nada
  // hasta que alguien entra al pasillo de servicio.
  breaches: [
    { x: 10, y: 0, need: 1, cls: ['roedor', 'roedor', 'cortador'], first: 2, every: 3 },
    { x: 10, y: 10, need: 1, cls: ['cortador', 'roedor'], first: 3, every: 4 },
    { x: 3, y: 5, need: 1, cls: ['cortador', 'roedor'], first: 1, every: 3, si: 'nave1' },
    { x: 17, y: 5, need: 1, cls: ['roedor', 'roedor', 'cortador'], first: 1, every: 2, si: 'nave2' },
    { x: 20, y: 15, need: 2, cls: ['roedor', 'cortador'], first: 4, every: 2, desde: 'intruso' }
  ],
  spawn: { max: 16 },

  // Lo que deja cada sala perdida: un mamparo trabado (door: ya no cierra) y lo que entró
  // por él (units). El conducto de ese lado, además, está abierto (ver breaches).
  damage: [
    { si: 'nave1', door: 'baborPopa', name: 'popa', units: [
      { cls: 'cortador', team: 'enemy', x: 5, y: 4, ai: 'hunt' }] },
    { si: 'nave2', door: 'estriborProa', name: 'la sala de relevo', units: [
      { cls: 'roedor', team: 'enemy', x: 15, y: 6, ai: 'hunt' },
      { cls: 'roedor', team: 'enemy', x: 16, y: 5, ai: 'hunt' }] }
  ],

  // Quien roba la tarjeta del capitán y se va al pasillo de servicio: el primero de quien
  // que siga en la tripulación y no sea quien maneja la consola. No se sienta a la mesa:
  // aparece al empezar el turno llega, en (x, y), con la compuerta de retirada a su
  // espalda y las compuertas de abre ya abiertas con la tarjeta. Mientras lleva la tarjeta
  // abre y cierra a mano las compuertas del sector servicio.
  captain: 'quiroga',
  intruder: { quien: ['ibarra', 'clara', 'dante', 'nico', 'noemi'], llega: 3, x: 1, y: 15, dir: [1, 0], abre: ['radio'] },

  // Las terminales del pasillo de servicio: quien lleva la tarjeta las registra desde al
  // lado, y cada una es una prueba (ver las escenas prueba_* en nave3.js).
  terminals: [
    { id: 'radio', x: 2, y: 12, name: 'Registro de la radio' },
    { id: 'cartas', x: 7, y: 12, name: 'Carta de navegación' },
    { id: 'manifiesto', x: 12, y: 12, name: 'Manifiesto de carga' },
    { id: 'orden', x: 17, y: 12, name: 'Orden de zarpe' }
  ],

  // Si el capitán descubre a quien le robó la tarjeta, al terminar el descanso lo juzga.
  // Solo puede castigarlo si conserva su prestigio (prestigio: el mínimo). Cada salida
  // tiene su costo: lealtad es lo que le cambia a cada uno hacia el capitán (resto: a
  // todos los demás), y prestigio, lo que le cambia al capitán.
  trial: {
    prestigio: 0,
    nada: { prestigio: -1 },
    preso: { lealtad: { noemi: -1, clara: -1, nico: -1 } },
    espacio: { lealtad: { maidana: 0, robles: -1, resto: -2 } }
  },
  // La tarjeta se ve desde la consola. decide: quién puede callarlo (cualquier otro lo dice
  // en voz alta); y lo que le cambia, hacia el capitán, lo que decida.
  card: { decide: ['greta'], avisa: { lealtad: { greta: 1 } }, calla: { lealtad: { greta: -1 } } },

  // Si cae quien suelda, el grumete toma el soplete, como en las salas anteriores. Y sin
  // médica a bordo, cada uno lleva su dosis de adrenalina.
  relief: { id: 'nico', cls: 'relevo' },
  adrenaline: { sin: 'noemi' },

  // La tripulación arranca sentada a la mesa. Quien todavía duerme (robles, dante, clara:
  // despierto) solo está si despertó en la sala de relevo; sin partida anterior, están los
  // que despierta el protocolo. La silla de quien robó la tarjeta queda vacía.
  units: [
    { id: 'quiroga', cls: 'capitan', team: 'player', name: 'Quiroga', x: 7, y: 5, look: 'quiroga', dir: [1, 0] },
    { id: 'ibarra', cls: 'segundo', team: 'player', name: 'Ibarra', x: 8, y: 4, look: 'ibarra', dir: [0, 1] },
    { id: 'maidana', cls: 'artillero', team: 'player', name: 'Maidana', x: 8, y: 6, look: 'maidana', dir: [0, -1] },
    { id: 'noemi', cls: 'medica', team: 'player', name: 'Noemí', x: 10, y: 4, look: 'noemi', dir: [0, 1] },
    { id: 'greta', cls: 'ingeniera', team: 'player', name: 'Greta', x: 12, y: 4, look: 'greta', dir: [0, 1] },
    { id: 'nico', cls: 'grumete', team: 'player', name: 'Nico', x: 11, y: 6, look: 'nico', dir: [0, -1] },
    { id: 'robles', cls: 'teniente', team: 'player', name: 'Robles', x: 9, y: 6, look: 'robles', dir: [0, -1], despierto: true, protocolo: true },
    { id: 'dante', cls: 'infante', team: 'player', name: 'Dante', x: 12, y: 6, look: 'dante', dir: [0, -1], despierto: true, protocolo: true },
    { id: 'clara', cls: 'operadora', team: 'player', name: 'Clara', x: 11, y: 4, look: 'clara', dir: [0, 1], despierto: true },
    // lo que quedó suelto por la cubierta
    { cls: 'cortador', team: 'enemy', x: 15, y: 1, ai: 'hunt' },
    { cls: 'roedor', team: 'enemy', x: 5, y: 9, ai: 'hunt' },
    { cls: 'roedor', team: 'enemy', x: 18, y: 1, ai: 'lair', leash: 3 },
    { cls: 'roedor', team: 'enemy', x: 18, y: 2, ai: 'lair', leash: 3 },
    { cls: 'cortador', team: 'enemy', x: 2, y: 9, ai: 'lair', leash: 3 },
    // y en el pasillo de servicio
    { cls: 'roedor', team: 'enemy', x: 6, y: 13, ai: 'lair', leash: 4 },
    { cls: 'cortador', team: 'enemy', x: 13, y: 13, ai: 'lair', leash: 4 },
    { cls: 'roedor', team: 'enemy', x: 15, y: 15, ai: 'hunt' },
    { cls: 'cortador', team: 'enemy', x: 18, y: 13, ai: 'lair', leash: 4 },
    { cls: 'roedor', team: 'enemy', x: 16, y: 12, ai: 'lair', leash: 4 }
  ]
};
