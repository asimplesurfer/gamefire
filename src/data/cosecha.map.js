// Mapa del capítulo 3 de la campaña de la nave: la sala de agricultura. Casillas, canteros,
// lo que hace el perforador y unidades. La leyenda de las casillas está en
// src/data/terrain.js (grupo «Nave»; las de esta sala van con números y signos).
//
// Lo contrario del dormitorio a oscuras: una sala grande, verde y a plena luz, con un árbol
// enorme en el medio y ocho canteros alrededor. Y no se juega como las anteriores: no hay
// aberturas que cerrar ni un punto que aguantar, sino ocho cultivos repartidos por toda la
// sala, y no alcanza la gente para cuidarlos a todos.
//
//   0        los senderos, y las torres de brotes (+), que tapan los disparos
//   1 2      los canteros: sanos (1) e infestados (2). Pasan a 3 (cosechado) o 4 (perdido)
//   5        el árbol, tres por tres, en el centro
//   9        el arco de descontaminación: el enjambre no lo cruza, pero es donde baja la
//            compuerta, así que lo que quede ahí no está a salvo
//   8        la antesala, a proa: lo que quede ahí está a salvo. Vera (&) mira los canteros
//            desde su tablero (?)

export default {
  rows: [
    'HHHHHHHHHHHHHHHHHHHHHHH',
    'HHH00000000000000000HHH',
    'HH0222200111110022220HH',
    'H002222001111100222200H',
    'H000000000000000000000H',
    'H000000000000000000000H',
    'H011110+0055500+011110H',
    'H011110000555000011110H',
    'H011110+0055500+011110H',
    'H000000000000000000000H',
    'H000000000000000000000H',
    'H001111001111100111100H',
    'HH0111100111110011110HH',
    'HHH00000000000000000HHH',
    'HHHHHHHHHH999HHHHHHHHHH',
    'HHHHHH88888888888HHHHHH',
    'HHHHHH?&888888888HHHHHH',
    'HHHHHHHHHHHHHHHHHHHHHHH'
  ],

  // Los canteros, cada uno un rectángulo de (x0, y0) a (x1, y1).
  //   madura     desde qué turno rinde dos cajas; antes rinde una. El trigo ya está a punto,
  //              y está en el peor lugar: entre los dos focos y en el camino del perforador.
  //              Los de proa, cerca de la antesala, son los que más tardan.
  //   infestado  ya está tomado al empezar. sale: al final de qué turno suelta el primer bicho
  //   cls        qué nace de él si se infesta, en rueda
  //   cultivo    cómo se dibuja. articulo y varios: cómo se nombra («Las papas se infestaron»)
  beds: [
    { id: 'maiz', name: 'Maíz', articulo: 'El maíz', cultivo: 'maiz', x0: 3, y0: 2, x1: 6, y1: 3, madura: 1, infestado: true, sale: 1, cls: ['roedor', 'cortador', 'roedor'] },
    { id: 'trigo', name: 'Trigo', articulo: 'El trigo', cultivo: 'trigo', x0: 9, y0: 2, x1: 13, y1: 3, madura: 1, cls: ['cortador', 'roedor'] },
    { id: 'frijoles', name: 'Frijoles', articulo: 'Los frijoles', varios: true, cultivo: 'frijoles', x0: 16, y0: 2, x1: 19, y1: 3, madura: 1, infestado: true, sale: 2, cls: ['cortador', 'roedor', 'perforador', 'roedor'] },
    { id: 'tomates', name: 'Tomates', articulo: 'Los tomates', varios: true, cultivo: 'tomates', x0: 2, y0: 6, x1: 5, y1: 8, madura: 3, cls: ['roedor', 'cortador'] },
    { id: 'papas', name: 'Papas', articulo: 'Las papas', varios: true, cultivo: 'papas', x0: 17, y0: 6, x1: 20, y1: 8, madura: 4, cls: ['cortador', 'roedor'] },
    { id: 'espinaca', name: 'Espinaca', articulo: 'La espinaca', cultivo: 'espinaca', x0: 3, y0: 11, x1: 6, y1: 12, madura: 6, cls: ['roedor', 'cortador'] },
    { id: 'calabazas', name: 'Calabazas', articulo: 'Las calabazas', varios: true, cultivo: 'calabazas', x0: 9, y0: 11, x1: 13, y1: 12, madura: 7, cls: ['roedor', 'cortador'] },
    { id: 'zanahorias', name: 'Zanahorias', articulo: 'Las zanahorias', varios: true, cultivo: 'zanahorias', x0: 16, y0: 11, x1: 19, y1: 12, madura: 5, cls: ['cortador', 'roedor'] }
  ],
  // La plaga. Un cantero sano con un bicho adentro (y nadie de la tripulación) al final de
  // un turno queda marcado; si al final del siguiente sigue igual, se infesta. Un cantero
  // infestado suelta un bicho cada every turnos. Cualquiera puede quemarlo, desde al
  // lado o desde adentro, y el fuego le hace fuego de daño a todo el que esté encima.
  plague: { every: 2, fuego: 8 },
  // max: el tope de enjambre en la sala.
  spawn: { max: 13 },
  // Con crew o menos de los nuestros en la sala hay menos plaga: max y every cambian, por
  // el hoyo suben menos (brotes) y faltan de entrada los bichos de sin (su lugar en units).
  few: { crew: 5, max: 8, every: 3, brotes: 1, sin: [[7, 5], [15, 5]] },
  crate: { name: 'Comida', una: 'una caja de comida', varias: 'cajas de comida' },

  // El perforador mayor. No es una unidad: no se lo puede atacar. Avisa desde el turno
  // avisa (tiembla el piso, y nada más), rompe el casco al empezar el turno sale (empuja a
  // quien esté ahí, y se marca por dónde va a pasar) y al terminar ese turno cruza la sala, voltea el árbol, arrasa todos los
  // canteros y baja por el piso. Desde ahí quedan turnos turnos para volver a la antesala:
  // después la compuerta se cierra y quien siga adentro muere.
  //   boca    las casillas del casco que rompe        cuerpo   dónde se queda mientras entra
  //   carril  lo que recorre hasta el árbol           tronco   dónde cae el árbol
  //   copa    donde cae la copa: se pisa, pero todo lo que hubiera ahí se pierde
  //   golpe   lo que le hace a quien esté en el camino (a la tripulación la deja con 1 de
  //           vida como poco: la tira a un costado, no va por ella)
  //   brotes  cuántos bichos suben por el hoyo al final de cada turno, y cuáles
  colossus: {
    avisa: 6, sale: 8, turnos: 4, golpe: 10,
    boca: [10, 0, 12, 0], cuerpo: [10, 1, 12, 3], carril: [10, 4, 12, 5],
    tronco: [13, 7, 16, 7], copa: [17, 6, 20, 8],
    brotes: 2, cls: ['cortador', 'roedor', 'cortador', 'roedor', 'perforador']
  },

  // Si cae quien suelda, el grumete toma el soplete, como en las salas anteriores: aquí no
  // hay nada que sellar, pero sí en las que siguen. Sin médica a bordo, cada uno lleva su
  // dosis de adrenalina.
  relief: { id: 'nico', cls: 'relevo' },
  // Y si murió la operadora de radio, Vera se hace cargo de su proyector. Acá no pelea
  // (alguien tiene que sostener la compuerta): lo toma al terminar el capítulo.
  stand: { de: 'clara', id: 'vera', cls: 'radista', name: 'Vera', look: 'vera' },
  adrenaline: { sin: 'noemi' },

  // Quien todavía dormía (robles, dante, clara: despierto) solo está si despertó en la sala
  // de relevo; sin partida anterior, están los que despierta el protocolo.
  units: [
    { id: 'quiroga', cls: 'capitan', team: 'player', name: 'Quiroga', x: 11, y: 13, look: 'quiroga' },
    { id: 'ibarra', cls: 'segundo', team: 'player', name: 'Ibarra', x: 13, y: 13, look: 'ibarra' },
    { id: 'maidana', cls: 'artillero', team: 'player', name: 'Maidana', x: 9, y: 13, look: 'maidana' },
    { id: 'noemi', cls: 'medica', team: 'player', name: 'Noemí', x: 11, y: 14, look: 'noemi' },
    { id: 'amparo', cls: 'socorrista', team: 'player', name: 'Amparo', x: 10, y: 14, look: 'amparo', despierto: true },
    { id: 'greta', cls: 'ingeniera', team: 'player', name: 'Greta', x: 10, y: 13, look: 'greta' },
    { id: 'nico', cls: 'grumete', team: 'player', name: 'Nico', x: 12, y: 13, look: 'nico' },
    { id: 'robles', cls: 'teniente', team: 'player', name: 'Robles', x: 14, y: 13, look: 'robles', despierto: true },
    { id: 'dante', cls: 'infante', team: 'player', name: 'Dante', x: 8, y: 13, look: 'dante', despierto: true, protocolo: true },
    { id: 'clara', cls: 'operadora', team: 'player', name: 'Clara', x: 12, y: 14, look: 'clara', despierto: true, protocolo: true },
    // la plaga: lo que ya salió del maíz y de los frijoles
    { cls: 'roedor', team: 'enemy', x: 5, y: 3, ai: 'plaga' },
    { cls: 'cortador', team: 'enemy', x: 6, y: 2, ai: 'hunt' },
    { cls: 'roedor', team: 'enemy', x: 17, y: 3, ai: 'plaga' },
    { cls: 'cortador', team: 'enemy', x: 16, y: 2, ai: 'hunt' },
    { cls: 'roedor', team: 'enemy', x: 7, y: 5, ai: 'plaga' },
    { cls: 'cortador', team: 'enemy', x: 15, y: 5, ai: 'hunt' }
  ]
};
