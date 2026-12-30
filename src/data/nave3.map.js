// Mapa del capítulo 5 de la campaña de la nave: la cubierta central, durante el turno
// franco. Casillas, compuertas, cajas, terminales y unidades. La leyenda de las casillas
// está en src/data/terrain.js (grupo «Nave»).
//
// No se parece a los dos anteriores. En popa se avanza hacia las aberturas; en el
// dormitorio se aguanta en el centro. Acá nadie ataca ni defiende una sala: la tripulación
// come en el comedor, con todos los mamparos de la cubierta cerrados, y decide cuántas
// compuertas abre para ir a buscar suministros. Son dos tableros en uno:
//
//   arriba, la cubierta central (filas 0 a 12)
//     h l A   el comedor, en el medio: la mesa larga (A), sus asientos (l) y lugar para
//             moverse alrededor (h)
//     U       la consola de compuertas, en una punta de la mesa
//     x       el anillo de pasillos que rodea al comedor, de dos casillas de ancho, y los
//             cuatro depósitos de las esquinas (cuatro por dos), con dos cajas cada uno
//     I       las compuertas: las cuatro del comedor, las de los cuatro depósitos, los
//             cuatro mamparos que cortan el anillo en las esquinas (de dos hojas) y los
//             cuatro cortes que parten en tres cada pasillo largo (de dos hojas también).
//             Arrancan todas cerradas menos los cortes, que quedaron abiertos
//     V v     los conductos: tres en el pasillo de popa y tres en el de proa, uno por
//             tramo, que sueltan enjambre todo el descanso; los de babor y estribor están
//             soldados, salvo que se haya perdido una sala
//   abajo, el pasillo de servicio de babor (filas 13 a 18), sin paso a la cubierta
//     i W     un pasillo largo y cuatro cuartos cerrados, cada uno con su terminal (N)
//     R       la compuerta por donde entra, y se retira, quien robó la tarjeta
//     V       el conducto del fondo: por ahí llega más enjambre mientras él esté adentro

export default {
  rows: [
    'HHHHHHHHVHHHHVHHHHVHHHHHHHH',
    'HxxxxHxxxxIxxxxxIxxxxHxxxxH',
    'HxxxxIxxxxIxxxxxIxxxxIxxxxH',
    'HHHHHHIIHHHHHIHHHHHIIHHHHHH',
    'HHHHHHxxHhhhhhhhhhHxxHHHHHH',
    'HHHHHHxxHhlllllllUHxxHHHHHH',
    'HHHHHvxxIlAAAAAAAlIxxvHHHHH',
    'HHHHHHxxHhlllllllhHxxHHHHHH',
    'HHHHHHxxHhhhhhhhhhHxxHHHHHH',
    'HHHHHHIIHHHHHIHHHHHIIHHHHHH',
    'HxxxxIxxxxIxxxxxIxxxxIxxxxH',
    'HxxxxHxxxxIxxxxxIxxxxHxxxxH',
    'HHHHHHHHVHHHHVHHHHVHHHHHHHH',
    'WWWWWWWWWWWWWWWWWWWWWWWWWWW',
    'WiNiWWWiNiWWWWiNiWWWiNiWWWW',
    'WiiiWWWiiiWWWWiiiWWWiiiWWWW',
    'WWIWWWWWIWWWWWWIWWWWWIWWWWW',
    'RiiiiiiiiiiiIiiiiiiiiiiiiiV',
    'WWWWWWWWWWWWWWWWWWWWWWWWWWW'
  ],

  // Desde esta fila para abajo es el pasillo de servicio: otro tablero, con su propio
  // enjambre (no cuenta para el tope de la cubierta, ni al revés).
  servicio: 13,

  // El descanso dura turns turnos, y cada sala que se haya perdido antes le quita menos.
  // Al terminar el último, lo que esté en el comedor es lo que la tripulación se lleva.
  rest: { turns: 20, menos: 2, min: 10 },

  // Las compuertas. Cada una es una o dos casillas (hojas) que se abren y se cierran
  // juntas. sector 'cubierta': las maneja la consola, y cualquiera las mueve a mano desde
  // al lado. sector 'servicio': están bajo la llave del capitán; a mano solo las mueve
  // quien lleva su tarjeta, y la consola recién cuando alguien la sigue (ver nave3.js).
  // name: cómo la nombra la consola. abierta: arranca abierta.
  //
  // Los cortes parten cada pasillo largo en tres tramos, uno por conducto. Abiertos, el
  // enjambre de todo el pasillo se junta contra la compuerta del comedor; cerrados, cada
  // tramo se queda con lo suyo, y se puede cruzar uno sin pelear con los tres.
  doors: [
    { id: 'comedorPopa', tiles: [[13, 3]], sector: 'cubierta', name: 'Comedor, a popa' },
    { id: 'comedorProa', tiles: [[13, 9]], sector: 'cubierta', name: 'Comedor, a proa' },
    { id: 'comedorBabor', tiles: [[8, 6]], sector: 'cubierta', name: 'Comedor, a babor' },
    { id: 'comedorEstribor', tiles: [[18, 6]], sector: 'cubierta', name: 'Comedor, a estribor' },
    { id: 'despensa', tiles: [[5, 2]], sector: 'cubierta', name: 'Despensa' },
    { id: 'enfermeria', tiles: [[21, 2]], sector: 'cubierta', name: 'Enfermería' },
    { id: 'panol', tiles: [[5, 10]], sector: 'cubierta', name: 'Pañol de armas' },
    { id: 'taller', tiles: [[21, 10]], sector: 'cubierta', name: 'Taller' },
    { id: 'baborPopa', tiles: [[6, 3], [7, 3]], sector: 'cubierta', name: 'Mamparo de babor, a popa' },
    { id: 'baborProa', tiles: [[6, 9], [7, 9]], sector: 'cubierta', name: 'Mamparo de babor, a proa' },
    { id: 'estriborPopa', tiles: [[19, 3], [20, 3]], sector: 'cubierta', name: 'Mamparo de estribor, a popa' },
    { id: 'estriborProa', tiles: [[19, 9], [20, 9]], sector: 'cubierta', name: 'Mamparo de estribor, a proa' },
    { id: 'cortePopaBabor', tiles: [[10, 1], [10, 2]], sector: 'cubierta', name: 'Pasillo de popa, corte de babor', abierta: true },
    { id: 'cortePopaEstribor', tiles: [[16, 1], [16, 2]], sector: 'cubierta', name: 'Pasillo de popa, corte de estribor', abierta: true },
    { id: 'corteProaBabor', tiles: [[10, 10], [10, 11]], sector: 'cubierta', name: 'Pasillo de proa, corte de babor', abierta: true },
    { id: 'corteProaEstribor', tiles: [[16, 10], [16, 11]], sector: 'cubierta', name: 'Pasillo de proa, corte de estribor', abierta: true },
    { id: 'radio', tiles: [[2, 16]], sector: 'servicio', name: 'Cuarto de radio' },
    { id: 'cartas', tiles: [[8, 16]], sector: 'servicio', name: 'Cuarto de cartas' },
    { id: 'sobrecargo', tiles: [[15, 16]], sector: 'servicio', name: 'Oficina del sobrecargo' },
    { id: 'archivo', tiles: [[21, 16]], sector: 'servicio', name: 'Archivo del capitán' },
    { id: 'servicio', tiles: [[12, 17]], sector: 'servicio', name: 'Mamparo del pasillo de servicio' }
  ],

  // Los cuartos: cómo se llama cada uno y dónde va su nombre mientras no se ve qué hay
  // adentro (detrás de una compuerta cerrada no se ve nada: ver seen_tiles en game.gd).
  rooms: [
    { name: 'Despensa', x: 2.5, y: 1.5 },
    { name: 'Enfermería', x: 23.5, y: 1.5 },
    { name: 'Pañol de armas', x: 2.5, y: 10.5 },
    { name: 'Taller', x: 23.5, y: 10.5 },
    { name: 'Radio', x: 2, y: 15 },
    { name: 'Cartas', x: 8, y: 15 },
    { name: 'Sobrecargo', x: 15, y: 15 },
    { name: 'Archivo', x: 21, y: 15 }
  ],

  // La consola: desde las casillas de al lado, quien tenga consola en su clase da órdenes a
  // las compuertas (la ingeniera, dos por turno; el grumete, una). puesto: dónde arranca
  // quien la maneja, el primero de quien que esté en la tripulación.
  console: { x: 17, y: 5, puesto: [16, 5], quien: ['greta', 'nico'] },

  // Las cajas de los depósitos. Quien se pare encima de una la carga; mientras la lleva no
  // ataca ni responde, y anda una casilla menos. Entregada en el comedor, cuenta para los
  // capítulos que siguen (kinds dice qué da cada una).
  crates: [
    { tipo: 'raciones', x: 1, y: 1 }, { tipo: 'raciones', x: 1, y: 2 },
    { tipo: 'botiquin', x: 25, y: 1 }, { tipo: 'botiquin', x: 25, y: 2 },
    { tipo: 'celulas', x: 1, y: 10 }, { tipo: 'celulas', x: 1, y: 11 },
    { tipo: 'chapas', x: 25, y: 10 }, { tipo: 'chapas', x: 25, y: 11 }
  ],
  kinds: {
    raciones: { name: 'Raciones', una: 'una caja de raciones', varias: 'cajas de raciones', lugar: 'Despensa',
      text: 'Cada caja va a la despensa. Es lo que se reparte antes de cada capítulo: una ración entera gasta dos, y media ración, una. Sin nada que repartir, todos empiezan con 4 de vida menos.' },
    botiquin: { name: 'Botiquín', una: 'una caja de botiquín', varias: 'cajas de botiquín', lugar: 'Enfermería',
      text: 'Por cada caja, cada tripulante lleva una dosis de adrenalina en el capítulo que sigue, haya o no médica a bordo.' },
    celulas: { name: 'Células', una: 'una caja de células', varias: 'cajas de células', lugar: 'Pañol de armas',
      text: 'Por cada caja, las armas de la tripulación hacen 1 más de daño en el capítulo que sigue.' },
    chapas: { name: 'Chapas', una: 'una caja de chapas', varias: 'cajas de chapas', lugar: 'Taller',
      text: 'Cada caja es un parche: en el capítulo que sigue, una abertura que lleve varios turnos de soplete se cierra en uno solo.' }
  },
  // La despensa (ver «la despensa» en godot/src/core/game.gd): cuántas cajas de comida hay
  // si se juega este capítulo sin haber jugado los anteriores.
  pantry: { cajas: 4 },

  // Los conductos. Mientras dura el descanso, de cada uno abierto sale un bicho cada every
  // turnos, al final del turno, desde el turno first; cls dice cuáles, en rueda. Quien
  // suelda los cierra desde la casilla de al lado. si: el conducto solo está abierto si
  // esa sala se perdió (si no, arranca soldado). desde: 'intruso' es que no suelta nada
  // hasta que alguien entra al pasillo de servicio.
  //
  // En cada pasillo largo hay tres, uno por tramo, que se turnan: por popa y por proa entra
  // un bicho por turno. Con los cortes abiertos se juntan todos contra la compuerta del
  // comedor. El orden de la lista no se toca: las pruebas los nombran por su lugar en ella.
  breaches: [
    { x: 13, y: 0, need: 1, cls: ['roedor', 'roedor', 'cortador'], first: 2, every: 3 },
    { x: 13, y: 12, need: 1, cls: ['cortador', 'roedor'], first: 3, every: 3 },
    { x: 5, y: 6, need: 1, cls: ['cortador', 'roedor'], first: 1, every: 3, si: 'nave1', grietas: 2 },
    { x: 21, y: 6, need: 1, cls: ['roedor', 'roedor', 'cortador'], first: 1, every: 2, si: 'nave2', grietas: 4 },
    { x: 26, y: 17, need: 2, cls: ['roedor', 'cortador'], first: 4, every: 2, desde: 'intruso' },
    { x: 8, y: 0, need: 1, cls: ['roedor', 'cortador'], first: 1, every: 3 },
    { x: 18, y: 0, need: 1, cls: ['cortador', 'roedor'], first: 3, every: 3 },
    { x: 8, y: 12, need: 1, cls: ['roedor', 'roedor', 'cortador'], first: 2, every: 3 },
    { x: 18, y: 12, need: 1, cls: ['roedor', 'cortador'], first: 1, every: 3 }
  ],
  // max: cuántos bichos puede haber a la vez en la cubierta; servicio: en el pasillo de servicio.
  spawn: { max: 16, servicio: 9 },

  // Lo que deja cada sala perdida: un mamparo trabado (door: ya no cierra) y lo que entró
  // por él (units). El conducto de ese lado, además, está abierto (ver breaches).
  damage: [
    { si: 'nave1', door: 'baborPopa', name: 'popa', units: [
      { cls: 'cortador', team: 'enemy', x: 7, y: 4, ai: 'hunt' }] },
    { si: 'nave2', door: 'estriborProa', name: 'la sala de relevo', units: [
      { cls: 'roedor', team: 'enemy', x: 19, y: 8, ai: 'hunt' },
      { cls: 'roedor', team: 'enemy', x: 20, y: 7, ai: 'hunt' }] }
  ],

  // Quien roba la tarjeta del capitán y se va al pasillo de servicio: el primero de quien
  // que siga en la tripulación y no sea quien maneja la consola. No se sienta a la mesa:
  // aparece al empezar el turno llega, en (x, y), con la compuerta de retirada a su
  // espalda y las compuertas de abre ya abiertas con la tarjeta. Mientras lleva la tarjeta
  // abre y cierra a mano las compuertas del sector servicio.
  captain: 'quiroga',
  intruder: { quien: ['ibarra', 'clara', 'dante', 'nico', 'noemi'], llega: 3, x: 1, y: 17, dir: [1, 0], abre: ['radio'] },

  // Las terminales del pasillo de servicio: quien lleva la tarjeta las registra desde al
  // lado, y cada una es una prueba (ver las escenas prueba_* en nave3.js).
  terminals: [
    { id: 'radio', x: 2, y: 14, name: 'Registro de la radio' },
    { id: 'cartas', x: 8, y: 14, name: 'Carta de navegación' },
    { id: 'manifiesto', x: 15, y: 14, name: 'Manifiesto de carga' },
    { id: 'orden', x: 21, y: 14, name: 'Orden de zarpe' }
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
  // Vera, si tuvo que tomar el proyector de la operadora de radio, está sentada en (x, y). Y
  // si la operadora cae en este capítulo, se levanta de la mesa y lo toma en el momento.
  stand: { de: 'clara', id: 'vera', cls: 'radista', name: 'Vera', look: 'vera', x: 13, y: 5, dir: [0, 1] },
  adrenaline: { sin: 'noemi' },

  // La tripulación arranca sentada a la mesa. Quien todavía duerme (robles, dante, clara:
  // despierto) solo está si despertó en la sala de relevo; sin partida anterior, están los
  // que despierta el protocolo. La silla de quien robó la tarjeta queda vacía.
  units: [
    { id: 'quiroga', cls: 'capitan', team: 'player', name: 'Quiroga', x: 9, y: 6, look: 'quiroga', dir: [1, 0] },
    { id: 'ibarra', cls: 'segundo', team: 'player', name: 'Ibarra', x: 10, y: 5, look: 'ibarra', dir: [0, 1] },
    { id: 'maidana', cls: 'artillero', team: 'player', name: 'Maidana', x: 10, y: 7, look: 'maidana', dir: [0, -1] },
    { id: 'noemi', cls: 'medica', team: 'player', name: 'Noemí', x: 12, y: 5, look: 'noemi', dir: [0, 1] },
    { id: 'greta', cls: 'ingeniera', team: 'player', name: 'Greta', x: 16, y: 5, look: 'greta', dir: [0, 1] },
    { id: 'nico', cls: 'grumete', team: 'player', name: 'Nico', x: 14, y: 7, look: 'nico', dir: [0, -1] },
    { id: 'robles', cls: 'teniente', team: 'player', name: 'Robles', x: 12, y: 7, look: 'robles', dir: [0, -1], despierto: true, protocolo: true },
    { id: 'dante', cls: 'infante', team: 'player', name: 'Dante', x: 15, y: 7, look: 'dante', dir: [0, -1], despierto: true, protocolo: true },
    { id: 'clara', cls: 'operadora', team: 'player', name: 'Clara', x: 14, y: 5, look: 'clara', dir: [0, 1], despierto: true, protocolo: true },
    // lo que quedó suelto por la cubierta: uno en cada tramo de los dos pasillos largos, y
    // algo dentro de cada depósito
    { cls: 'roedor', team: 'enemy', x: 7, y: 1, ai: 'hunt' },
    { cls: 'cortador', team: 'enemy', x: 15, y: 1, ai: 'hunt' },
    { cls: 'roedor', team: 'enemy', x: 19, y: 2, ai: 'hunt' },
    { cls: 'cortador', team: 'enemy', x: 7, y: 11, ai: 'hunt' },
    { cls: 'roedor', team: 'enemy', x: 11, y: 10, ai: 'hunt' },
    { cls: 'roedor', team: 'enemy', x: 19, y: 11, ai: 'hunt' },
    { cls: 'roedor', team: 'enemy', x: 3, y: 1, ai: 'lair', leash: 3 },
    { cls: 'roedor', team: 'enemy', x: 23, y: 1, ai: 'lair', leash: 3 },
    { cls: 'roedor', team: 'enemy', x: 23, y: 2, ai: 'lair', leash: 3 },
    { cls: 'cortador', team: 'enemy', x: 3, y: 11, ai: 'lair', leash: 3 },
    { cls: 'roedor', team: 'enemy', x: 23, y: 10, ai: 'lair', leash: 3 },
    // y en el pasillo de servicio
    { cls: 'roedor', team: 'enemy', x: 7, y: 15, ai: 'lair', leash: 4 },
    { cls: 'cortador', team: 'enemy', x: 16, y: 15, ai: 'lair', leash: 4 },
    { cls: 'roedor', team: 'enemy', x: 18, y: 17, ai: 'hunt' },
    { cls: 'cortador', team: 'enemy', x: 22, y: 15, ai: 'lair', leash: 4 },
    { cls: 'roedor', team: 'enemy', x: 20, y: 14, ai: 'lair', leash: 4 }
  ]
};
