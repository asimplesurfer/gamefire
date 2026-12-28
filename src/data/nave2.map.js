// Mapa del capítulo 2 de la campaña de la nave: la sala de relevo, el dormitorio donde
// duerme el resto de la tripulación. Casillas, unidades, conductos y cápsulas. La leyenda
// de las casillas está en src/data/terrain.js (grupo «Nave»).
//
// No se parece a la sala de popa a propósito. Allá se entra por una puerta y se avanza
// hacia las aberturas, en una sala blanca y abierta. Acá la tripulación ya está adentro,
// en el centro, y aguanta: la sala es larga, está a oscuras, y el enjambre sale de las dos
// puntas por los pasillos que dejan las cunas.
//
//   arriba (fila 0) está la punta de popa del dormitorio; abajo, la de proa
//   T: la tarima de deshielo, en el centro, con las dos cápsulas paradas en sus muelles P
//      y la consola M entre las dos. Cada cápsula tiene los cuatro costados libres.
//   K: las seis cunas vacías (las de quienes están despiertos) y Q: las tres donde todavía
//      duerme alguien. Son bajas: cortan el paso y arman pasillos, pero se dispara por encima
//   V: los conductos por donde sale el enjambre · G: el registro del piso
//   R: la compuerta de babor, por donde se retira la tripulación

export default {
  rows: [
    'WWWVWWVWWVWWW',
    'WiiiiiiiiiiiW',
    'WiKiKiQiKiKiW',
    'WiKiKiQiKiKiW',
    'WiiiiiiiiiiiW',
    'WiiiiiiiiiiiW',
    'RiiTTTTTTTiiW',
    'RiiTPTMTPTiiW',
    'RiiTTTTTTTiiW',
    'WiiiiiiiiiiiW',
    'WiiiiiGiiiiiW',
    'WiKiQiiiQiKiW',
    'WiKiQiiiQiKiW',
    'WiiiiiiiiiiiW',
    'WWWVWWWWWVWWW'
  ],
  // Los conductos. Mientras dura el deshielo, de cada uno que siga abierto sale un bicho
  // cada every turnos, al final del turno, empezando por el turno first; cls dice cuáles,
  // en orden y en rueda. La ingeniera los suelda desde la casilla de al lado (need: cuántas
  // pasadas lleva), y un conducto soldado no suelta nada más. No es obligatorio: sin nadie
  // que suelde, el nivel es más duro pero se puede.
  //   Popa (arriba) es la punta brava: por un conducto sale un roedor por turno, por el
  //   otro uno cada dos, y por el del medio un cortador cada dos turnos. En proa los dos
  //   conductos se alternan: un roedor por turno entre los dos. Cada boca queda a seis pasos
  //   del costado de una cápsula: lo justo para morderla al turno siguiente si nadie se cruza.
  //   El registro del piso (floor), del lado de proa, no suelta nada hasta que, al final del
  //   turno burst, lo revienta un perforador que se queda cuidando esa mitad (leash).
  //   Soldado antes (dos pasadas), el registro aguanta.
  breaches: [
    { x: 3, y: 0, need: 1, cls: ['roedor'], first: 1, every: 1 },
    { x: 9, y: 0, need: 1, cls: ['roedor'], first: 2, every: 2 },
    { x: 3, y: 14, need: 1, cls: ['roedor'], first: 2, every: 2 },
    { x: 9, y: 14, need: 1, cls: ['roedor'], first: 1, every: 2 },
    { x: 6, y: 10, need: 2, cls: ['perforador'], burst: 4, leash: 3, floor: true },
    { x: 6, y: 0, need: 2, cls: ['cortador'], first: 1, every: 2 }
  ],




  spawn: { max: 12 },                       // el tope de enjambre en la sala
  dark: true,                               // la sala está a oscuras (ver «la penumbra» en tablero.gd)
  // El deshielo dura turns turnos: al terminar el último, las cápsulas que sigan enteras
  // se abren y quien dormía adentro sale listo para pelear. Desde ahí no entra más enjambre.
  thaw: { turns: 8 },
  // Las dos cápsulas en deshielo: cada una es una cosa con vida (clase capsula) parada en
  // su muelle. wakes: quién sale de ella.
  pods: [
    { id: 'capsula1', x: 4, y: 7, name: 'Cápsula de Robles', wakes: { id: 'robles', cls: 'teniente', name: 'Robles', look: 'robles' } },
    { id: 'capsula2', x: 8, y: 7, name: 'Cápsula de Dante', wakes: { id: 'dante', cls: 'infante', name: 'Dante', look: 'dante' } }
  ],
  // Si cae quien suelda y no queda otro, el relevo toma el soplete (como en la sala de popa).
  relief: { id: 'nico', cls: 'relevo' },
  // Si la sala de popa se perdió, lo que quedó adentro llega antes: esto se suma a units.
  extra: [
    { cls: 'roedor', team: 'enemy', x: 9, y: 1, ai: 'roe' },
    { cls: 'roedor', team: 'enemy', x: 3, y: 13, ai: 'roe' },
    { cls: 'cortador', team: 'enemy', x: 5, y: 13, ai: 'hunt' }
  ],
  // La tripulación arranca en la tarima, de espaldas a la consola: tres mirando a popa y
  // tres a proa (dir). El enjambre ya asoma por las dos puntas.
  units: [
    { id: 'quiroga', cls: 'capitan', team: 'player', name: 'Quiroga', x: 5, y: 6, look: 'quiroga', dir: [0, -1] },
    { id: 'ibarra', cls: 'segundo', team: 'player', name: 'Ibarra', x: 5, y: 8, look: 'ibarra', dir: [0, 1] },
    { id: 'maidana', cls: 'artillero', team: 'player', name: 'Maidana', x: 6, y: 6, look: 'maidana', dir: [0, -1] },
    { id: 'nico', cls: 'grumete', team: 'player', name: 'Nico', x: 7, y: 6, look: 'nico', dir: [0, -1] },
    { id: 'noemi', cls: 'medica', team: 'player', name: 'Noemí', x: 6, y: 8, look: 'noemi', dir: [0, 1] },
    { id: 'greta', cls: 'ingeniera', team: 'player', name: 'Greta', x: 7, y: 8, look: 'greta', dir: [0, 1] },
    { cls: 'cortador', team: 'enemy', x: 5, y: 1, ai: 'hunt' },
    { cls: 'cortador', team: 'enemy', x: 7, y: 13, ai: 'hunt' }
  ]
};
