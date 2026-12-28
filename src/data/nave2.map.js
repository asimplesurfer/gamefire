// Mapa del capítulo 2 de la campaña de la nave: la sala de relevo, donde duerme el resto
// de la tripulación. Casillas, unidades, conductos y cápsulas. La leyenda de las casillas
// está en src/data/terrain.js (grupo «Nave»).
//
//   arriba (fila 0) está el mamparo del fondo; abajo, la puerta y el pasillo
//   el centro n es el piso bajo; las dos alas m, medio escalón más arriba
//   babor es el ala de la izquierda (x chico); estribor, la de la derecha
//   P: el muelle de cada cápsula en deshielo, con su consola M detrás: quedan tres
//      costados libres, los tres lugares desde donde se la puede morder (o cubrir)
//   C: las tres cápsulas que siguen dormidas, con el blindaje puesto: sirven de cobertura
//   V: los conductos por donde sale el enjambre · G: el registro del piso

export default {
  rows: [
    'HHHHVHHHVHHHVHHHH',
    'HmmmmmnnnnnmmmmmH',
    'HmmMmmCnCnCmmMmmH',
    'VmmPmmnnnnnmmPmmV',
    'HmmmmmnnGnnmmmmmH',
    'HmmmmmnnnnnmmmmmH',
    'HHmmmmnnnnnmmmmHH',
    'HHHHmmnnnnnmmHHHH',
    'HHHHHHHXXXHHHHHHH',
    'HHHHHHfffffHHHHHH',
    'HHHHHHfffffHHHHHH',
    'HHHHHHFFFFFHHHHHH'
  ],
  // Los conductos. Mientras dura el deshielo, de cada uno que siga abierto sale un bicho
  // cada every turnos, al final del turno, empezando por el turno first; cls dice cuáles,
  // en orden y en rueda. La ingeniera los suelda desde la casilla de al lado (need: cuántas
  // pasadas lleva), y un conducto soldado no suelta nada más. No es obligatorio: sin nadie
  // que suelde, el nivel es más duro pero se puede.
  //   Las alas son de los roedores: el conducto del fondo de cada una (dos pasadas) suelta
  //   uno por turno a dos pasos de la cápsula, y el del costado, uno cada dos turnos.
  //   El centro es de los que pelean: por el conducto del medio sale un cortador cada dos
  //   turnos, y el registro del piso (floor) no suelta nada hasta que, al final del turno
  //   burst, lo revienta un perforador que se queda cuidando el centro (leash) y corta el
  //   paso entre las dos alas. Soldado antes (dos pasadas), el registro aguanta.
  breaches: [
    { x: 4, y: 0, need: 2, cls: ['roedor'], first: 1, every: 1 },
    { x: 12, y: 0, need: 2, cls: ['roedor'], first: 1, every: 1 },
    { x: 0, y: 3, need: 1, cls: ['roedor'], first: 1, every: 2 },
    { x: 16, y: 3, need: 1, cls: ['roedor'], first: 2, every: 2 },
    { x: 8, y: 4, need: 2, cls: ['perforador'], burst: 4, leash: 3, floor: true },
    { x: 8, y: 0, need: 1, cls: ['cortador'], first: 1, every: 2 }
  ],
  spawn: { max: 12 },                       // el tope de enjambre en la sala
  // El deshielo dura turns turnos: al terminar el último, las cápsulas que sigan enteras
  // se abren y quien dormía adentro sale listo para pelear. Desde ahí no entra más enjambre.
  thaw: { turns: 8 },
  // Las dos cápsulas en deshielo: cada una es una cosa con vida (clase capsula) parada en
  // su muelle. wakes: quién sale de ella.
  pods: [
    { id: 'capsula1', x: 3, y: 3, name: 'Cápsula de Robles', wakes: { id: 'robles', cls: 'teniente', name: 'Robles', look: 'robles' } },
    { id: 'capsula2', x: 13, y: 3, name: 'Cápsula de Dante', wakes: { id: 'dante', cls: 'infante', name: 'Dante', look: 'dante' } }
  ],
  // Si cae quien suelda y no queda otro, el relevo toma el soplete (como en la sala de popa).
  relief: { id: 'nico', cls: 'relevo' },
  // Si la sala de popa se perdió, lo que quedó adentro llega antes: esto se suma a units.
  extra: [
    { cls: 'roedor', team: 'enemy', x: 4, y: 1, ai: 'roe' },
    { cls: 'roedor', team: 'enemy', x: 12, y: 1, ai: 'roe' },
    { cls: 'cortador', team: 'enemy', x: 8, y: 1, ai: 'hunt' }
  ],
  units: [
    { id: 'quiroga', cls: 'capitan', team: 'player', name: 'Quiroga', x: 7, y: 8, look: 'quiroga' },
    { id: 'ibarra', cls: 'segundo', team: 'player', name: 'Ibarra', x: 9, y: 8, look: 'ibarra' },
    { id: 'maidana', cls: 'artillero', team: 'player', name: 'Maidana', x: 8, y: 8, look: 'maidana' },
    { id: 'nico', cls: 'grumete', team: 'player', name: 'Nico', x: 7, y: 9, look: 'nico' },
    { id: 'noemi', cls: 'medica', team: 'player', name: 'Noemí', x: 8, y: 9, look: 'noemi' },
    { id: 'greta', cls: 'ingeniera', team: 'player', name: 'Greta', x: 9, y: 9, look: 'greta' },
    { cls: 'cortador', team: 'enemy', x: 7, y: 2, ai: 'hunt' },
    { cls: 'cortador', team: 'enemy', x: 9, y: 2, ai: 'hunt' }
  ]
};
