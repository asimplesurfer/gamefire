// Capítulo 1: La Poda. 17 columnas x 32 filas, fila 0 arriba (la salida).
//
// .  calle             w  pasarela elevada    e  salida de Lena    L  palanca
// #  muro o edificio   o  aliviadero          E  salida            D  puerta cerrada (d = abierta)
// s  aspillera         g  galería

const civil = (name, x, y, look) => ({ cls: 'civil', team: 'ally', name, x, y, ai: 'civil', look });
const mili = (name, x, y, look) => ({ cls: 'miliciano', team: 'ally', name, x, y, ai: 'milicia', look });
const lancero = (x, y) => ({ cls: 'lancero', team: 'enemy', x, y, ai: 'wall' });
const arquero = (x, y) => ({ cls: 'arquero', team: 'enemy', x, y, ai: 'support', leash: 4 });
const ballestero = (x, y) => ({ cls: 'ballestero', team: 'enemy', x, y, ai: 'guard' });

export const chapter1 = {
  id: 'cap1',
  number: 1,
  title: 'La Poda',
  place: 'Celda de los Aljibes, el Borde',
  rows: [
    'ee###EEE#########',
    'wwo.........#....',
    'wwo.........D....',
    'ww#.........#....',
    'ww##.....####....',
    'ww##.....####....',
    'ww##.....####....',
    'ww##.....####....',
    'ww#.......###....',
    'ww#.......###....',
    'ww#.......sg#....',
    'ww#.......sg#....',
    'ww#.......sgD....',
    'ww#.......sg#....',
    'ww#.......###....',
    'ww#.......###....',
    'ww#.......###....',
    'ww#.......###....',
    'ww#.......sg#....',
    'ww#.......sg#....',
    'ww#.......sgD....',
    'wL#.......sg#....',
    '###.......###....',
    '###.......###....',
    '###.......###....',
    '###.......###....',
    '###.......###....',
    '###.......###....',
    '###.......###....',
    '###.......###....',
    '###.......###....',
    '###.......###....'
  ],
  fallPerTurn: 2,
  npcNeeded: 6,
  // el tubo del acueducto corre por la columna 2 hasta la casa de compuertas
  aqueduct: { x: 2, y0: 0, y1: 21 },
  // decorado: vías de tranvía por el centro de la avenida, chapa de hierro en el callejón
  rails: { x: 6, y0: 4, y1: 31 },
  plating: { x0: 13, x1: 16 },
  // por dónde corre el agua cuando Lena tira de la palanca
  flood: {
    turns: 2,
    deep: { x0: 3, y0: 1, x1: 11, y1: 7 },
    shallow: { x0: 3, y0: 8, x1: 9, y1: 12 },
    push: [0, 0, 0, 5, 5, 4, 3, 0, 0, 0, 0, 0],   // casillas de arrastre según la columna
    damage: 6,
    stun: 2
  },
  // Escenas. who es el id de quien habla (sin who, narra el juego); at mueve la cámara.
  script: {
    intro: [
      { text: 'Celda de los Aljibes, en el Borde del Panal. Las amarras revientan una a una: el Consejo está soltando la celda con su gente adentro.', at: [6, 3] },
      { who: 'cayo', text: '¡A la puerta de la celda! Detrás de mí, y juntos. Acá no se queda nadie.' },
      { who: 'pia', text: 'Cayo… hay dos filas de escudos delante de la salida. Y ballestas en las galerías.' },
      { who: 'urraca', text: 'Aguanten ahí. Las puertas de servicio del callejón no se abren solas. Conmigo, sí.' },
      { who: 'lena', text: 'La pasarela sigue hasta la celda vecina. Podría cruzar ahora y nadie me vería. O bajar hasta la compuerta del acueducto…' },
      { text: 'Para ganar tienen que escapar Cayo, Lena y al menos 6 vecinos. Al final de cada turno se sueltan dos filas del fondo.', at: 'cayo' }
    ],
    lever: [
      { who: 'lena', text: 'Esto no es asunto mío. Esto no es asunto mío… ¡Agárrense de algo!' }
    ],
    afterFlood: [
      { who: 'cayo', text: '¿Quién abrió el acueducto? ¡No importa! ¡Ahora, que están en el suelo!' }
    ],
    lenaFlees: [
      { text: 'Lena cruza a la celda vecina sin mirar atrás. Abajo, nadie llega a saber que estuvo ahí.' }
    ],
    lenaLeaves: [
      { who: 'lena', text: 'Hice lo que pude. Que alcance.' }
    ],
    firstDoor: [
      { who: 'urraca', text: 'Una menos. Milicia, adentro: son pocos y están de espaldas.' }
    ],
    cayoOut: [
      { who: 'cayo', text: '¡Sigan saliendo, no paren! ¡Los espero del otro lado!' }
    ]
  },
  units: [
    { id: 'lena', cls: 'cartografa', team: 'player', name: 'Lena', x: 0, y: 8, look: 'lena' },
    { id: 'cayo', cls: 'lider', team: 'player', name: 'Cayo', x: 6, y: 26, look: 'cayo' },
    { id: 'pia', cls: 'curandera', team: 'player', name: 'Pía', x: 6, y: 27, look: 'pia' },
    { id: 'urraca', cls: 'ladrona', team: 'player', name: 'Urraca', x: 13, y: 26, look: 'urraca' },

    civil('Rosa', 4, 27, 'civilA'), civil('Bruno', 5, 27, 'civilB'), civil('Elvira', 7, 27, 'civilC'),
    civil('Nico', 8, 27, 'civilB'), civil('Simón', 5, 28, 'civilC'), civil('Greta', 7, 28, 'civilA'),

    mili('Tacho', 13, 27, 'miliA'), mili('Vera', 14, 27, 'miliB'), mili('Lobo', 15, 27, 'miliA'), mili('Mirta', 16, 27, 'miliB'),
    mili('Rufo', 13, 28, 'miliB'), mili('Ada', 14, 28, 'miliA'), mili('Gaspar', 15, 28, 'miliB'), mili('Olmo', 16, 28, 'miliA'),

    lancero(4, 5), lancero(5, 5), lancero(6, 5), lancero(7, 5), lancero(8, 5),
    lancero(4, 6), lancero(5, 6), lancero(6, 6), lancero(7, 6), lancero(8, 6),
    arquero(4, 3), arquero(5, 3), arquero(7, 3), arquero(8, 3),
    ballestero(11, 11), ballestero(11, 12), ballestero(11, 19), ballestero(11, 20)
  ]
};
