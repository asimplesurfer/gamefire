// Mapa del capítulo 1 de la campaña de la nave: la sala de popa. Casillas, unidades y
// aberturas. La leyenda de las casillas está en src/data/terrain.js (grupo «Nave»).
//
//   arriba (fila 0) está el casco de popa; abajo, el pasillo por donde entra la tripulación
//   foso n (bajo) · repisa m (medio) · pasarelas k (alto) · escaleras u
//   j, q, y: los anclajes de cada piso, donde agarran las botas. Son pocos y no se tocan
//   entre sí: cuando sopla la racha, la tripulación tiene que repartirse.

export default {
  rows: [
    'HHHHHHHBHHHHHHH',
    'HkkunnnnnnnukyH',
    'BkknnjnnnjnnkkH',
    'HkynnnnjnnnnykH',
    'HkknMnnnnnMnkkH',
    'HyknjnnnnnjnkkB',
    'HkknnMnnnMnnkkH',
    'HkynnnjnjnnnykH',
    'BkknnnnnnnnnkkH',
    'HkymmqmmmqmmkyH',
    'HHHmmmmqmmmmHHH',
    'HHHHHHXXXHHHHHH',
    'HHHHfffffffHHHH',
    'HHHHfffffffHHHH',
    'HHHHFFFFFFFHHHH'
  ],
  // Las aberturas del casco, en el orden en que conviene sellarlas. need: acciones de la
  // ingeniera que lleva cerrarla. Por cada una abierta entra un bicho cada spawn.every turnos.
  breaches: [
    { x: 0, y: 8, need: 1 },
    { x: 14, y: 5, need: 1 },
    { x: 0, y: 2, need: 1 },
    { x: 7, y: 0, need: 2 }
  ],
  spawn: { cls: 'cortador', every: 2, max: 9 },
  // La racha: cada every turnos, al final del turno, arrastra drag casillas hacia la
  // abertura abierta más cercana a quien no esté sobre un anclaje, y a quien quede a reach
  // casillas de ella (por panel liso) lo saca de la nave en esa misma racha. Al enjambre no.
  gust: { every: 3, drag: 4, reach: 2 },
  // El relevo: si cae quien sella y no queda otro, id pasa a la clase cls y toma su lugar.
  // Le lleva el doble: lo que falte sellar de cada abertura cuenta dos veces.
  relief: { id: 'nico', cls: 'relevo' },
  // El casco cede: si la abertura breach (la del fondo) sigue abierta al empezar el turno
  // turn, se abren también las casillas add (queda un solo boquete de tres de ancho), cada
  // una con sus need pasadas. Ese boquete tira más fuerte (drag) y desde más lejos (reach),
  // por cada casilla nueva entra un arrive, y el tope de enjambre en la sala sube a max.
  // Sellarlo todavía se puede, pero a esa altura suele convenir retirarse: es para que nadie
  // se quede a vivir en la sala.
  widen: { breach: 3, turn: 20, add: [{ x: 6, y: 0, need: 1 }, { x: 8, y: 0, need: 1 }],
    drag: 6, reach: 3, arrive: 'perforador', max: 16 },
  units: [
    { id: 'quiroga', cls: 'capitan', team: 'player', name: 'Quiroga', x: 7, y: 12, look: 'quiroga' },
    { id: 'ibarra', cls: 'segundo', team: 'player', name: 'Ibarra', x: 6, y: 12, look: 'ibarra' },
    { id: 'maidana', cls: 'artillero', team: 'player', name: 'Maidana', x: 8, y: 12, look: 'maidana' },
    { id: 'nico', cls: 'grumete', team: 'player', name: 'Nico', x: 5, y: 12, look: 'nico' },
    { id: 'noemi', cls: 'medica', team: 'player', name: 'Noemí', x: 6, y: 13, look: 'noemi' },
    { id: 'greta', cls: 'ingeniera', team: 'player', name: 'Greta', x: 8, y: 13, look: 'greta' },
    { cls: 'cortador', team: 'enemy', x: 1, y: 7, ai: 'hunt' },
    { cls: 'cortador', team: 'enemy', x: 2, y: 3, ai: 'hunt' },
    { cls: 'cortador', team: 'enemy', x: 13, y: 6, ai: 'hunt' },
    { cls: 'cortador', team: 'enemy', x: 5, y: 5, ai: 'hunt' },
    { cls: 'cortador', team: 'enemy', x: 9, y: 3, ai: 'hunt' },
    { cls: 'cortador', team: 'enemy', x: 7, y: 6, ai: 'hunt' },
    { id: 'perforador', cls: 'perforador', team: 'enemy', x: 7, y: 1, ai: 'lair', leash: 3 }
  ]
};
