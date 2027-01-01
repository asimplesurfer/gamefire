// Mapa del capítulo 8 de la campaña de la nave: la nave en corte, a lo largo. La leyenda de las
// casillas está en src/data/terrain.js (grupo «Nave», «la nave en corte»).
//
// A la izquierda está la popa, que uno de los perforadores enormes tiene en la boca; a la derecha,
// el puente. En el medio, un pasillo con tres salas de cada lado. El mapa se achica: cada pocos
// turnos la boca avanza y se traga una franja entera (ver maw). Para zafar hay que soltar cuatro de
// las seis salas con lo que tengan adentro (ver rooms).
//
//     à  cubierta del pasillo y del puente    â  piso de las salas      ù  mamparo
//     è  puerta de una sala                   ê  mueble bajo            ô  mueble alto
//     ì  palanca de acople                    ä  el ventanal del puente
//
// Mientras se juega aparecen otras tres: î, una palanca bajada; û, la puerta que se selló cuando se
// fue su sala, y ö, lo que ya está dentro de la boca.

export default {
  rows: [
    '     ùùùùùìùùùùùùùìùùùùùùùìùù              ',
    '     ùôââââôùùôôââââùùêêââââù              ',
    '     ùôâââââùùââââââùùââââêêù              ',
    '     ùâââââôùùââââêêùùêêââââù    ùùùùùùùùùù',
    '     ùâââââôùùââââââùùââââêêù    ùàààêêààêù',
    '     ùôâââââùùââââêêùùââââââù    ùàààààààêù',
    'ùùùùùùìèèùùùùùìèèùùùùùìèèùùùùùùùùùàààààààêä',
    'ààààààààààààààààààààààààààààààààààààààààààä',
    'àààààààààààààêàààààààààààààààêààààààààààààä',
    'àààààààààààààààààààààêààààààààààààààààààààä',
    'ààààààààààààààààààààààààààààààààààààààààààä',
    'ùùùùùùùùùùìèèùùùùùìèèùùùùùìèèùùùùùàààààààêä',
    '         ùêâââôôùùâââââôùùââââââùùàààààààêù',
    '         ùêâââââùùââôôâôùùââââââùùàààêêààêù',
    '         ùââââââùùôâââââùùêêêêââùùùùùùùùùùù',
    '         ùêââââôùùôâôôââùùââââââù          ',
    '         ùêêââââùùôâââââùùôôââââù          ',
    '         ùùùùùìùùùùùùùìùùùùùùùìùù          '
  ],

  // La boca: avanza paso columnas cada every turnos, al terminar el de la tripulación. Una sala a la
  // que le alcanza el primer mamparo queda mordida: ya no se puede soltar, y por ahí entra enjambre.
  // pocos: con esa cantidad de gente o menos, avanza cada tantos turnos.
  maw: { every: 3, paso: 4, pocos: { crew: 4, every: 4 } },

  // Las salas, de popa a proa. Cada una va de (x0, y0) a (x1, y1) sin contar sus mamparos; puerta, sus
  // dos casillas de umbral; afuera y adentro, sus dos palancas: se bajan desde la casilla de al lado
  // (la de afuera, desde el pasillo). Con las dos abajo se va al terminar el segundo turno que sigue.
  //   pierde   lo que pasa si se la pierde, suelta o mordida: fardo (qué llevan los suyos), lealtad (a
  //            todos, y por) y cada (esa lealtad va por cada fardo que no se salvó)
  rooms: [
    { id: 'carga', name: 'Cubierta de carga', x0: 6, y0: 1, x1: 11, y1: 5, puerta: [[7, 6], [8, 6]], afuera: [6, 6], adentro: [10, 0], cuesta: 'No hay nada que se pierda con ella', pierde: {} },
    { id: 'taller', name: 'Taller', x0: 10, y0: 12, x1: 15, y1: 16, puerta: [[11, 11], [12, 11]], afuera: [10, 11], adentro: [14, 17], cuesta: 'Con ella se van cargas de Amparo y usos de la burbuja y el señuelo', pierde: { fardo: 'repuestos' } },
    { id: 'enfermeria', name: 'Enfermería', x0: 14, y0: 1, x1: 19, y1: 5, puerta: [[15, 6], [16, 6]], afuera: [14, 6], adentro: [18, 0], cuesta: 'Sin ella, las curas rinden menos', pierde: { fardo: 'botiquin' } },
    { id: 'despensa', name: 'Despensa', x0: 18, y0: 12, x1: 23, y1: 16, puerta: [[19, 11], [20, 11]], afuera: [18, 11], adentro: [22, 17], cuesta: 'Con ella se va la comida', pierde: { fardo: 'comida' } },
    { id: 'dormitorio', name: 'Dormitorio', x0: 22, y0: 1, x1: 27, y1: 5, puerta: [[23, 6], [24, 6]], afuera: [22, 6], adentro: [26, 0], cuesta: 'Con ella se van las cosas de todos: baja la lealtad al capitán', pierde: { fardo: 'recuerdos', lealtad: -0.5, cada: true, por: 'Se perdieron las cosas de todos con el dormitorio' } },
    { id: 'comedor', name: 'Comedor', x0: 26, y0: 12, x1: 31, y1: 16, puerta: [[27, 11], [28, 11]], afuera: [26, 11], adentro: [30, 17], cuesta: 'Es la mesa de todos: perderla baja la lealtad más que ninguna', pierde: { lealtad: -2, por: 'Se perdió la mesa donde se sentaban todos' } }
  ],
  need: 4,                                        // cuántas hay que soltar
  cuenta: 2,                                      // los turnos que quedan para salir, después del que baja la segunda palanca

  // Los fardos: lo que se puede sacar en brazos antes de soltar la sala. Dos por sala.
  bundles: [
    { tipo: 'repuestos', x: 11, y: 15 }, { tipo: 'repuestos', x: 13, y: 13 },
    { tipo: 'botiquin', x: 16, y: 1 }, { tipo: 'botiquin', x: 17, y: 3 },
    { tipo: 'comida', x: 19, y: 15 }, { tipo: 'comida', x: 22, y: 14 },
    { tipo: 'recuerdos', x: 24, y: 1 }, { tipo: 'recuerdos', x: 25, y: 3 }
  ],

  // El enjambre: los que trae el mapa y, detrás de cada avance de la boca, los de waves, en orden. No
  // hay más. pocos: con esa cantidad de gente o menos, de cada tanda entran solo tantos.
  nivel: 6,
  waves: [
    ['cortador', 'cortador', 'roedor', 'perforador', 'roedor', 'mosquito', 'roedor'],
    ['perforador', 'roedor', 'cortador', 'mosquito', 'cortador', 'roedor', 'mosquito'],
    ['cortador', 'perforador', 'mosquito', 'cortador', 'perforador', 'roedor', 'roedor', 'cortador'],
    ['perforador', 'cortador', 'roedor', 'cortador', 'mosquito', 'perforador', 'roedor', 'cortador'],
    ['cortador', 'perforador', 'mosquito', 'perforador', 'cortador', 'roedor', 'cortador', 'mosquito'],
    ['perforador', 'perforador', 'cortador', 'cortador', 'perforador', 'roedor', 'mosquito', 'cortador']
  ],
  few: { crew: 6, tanda: 3, sin: [[3, 8], [4, 9], [5, 10], [9, 7], [7, 3], [12, 14], [9, 9]] },

  // Lo que en el capítulo 7 quedó congelado por el camino se descongela y sube por la cubierta de
  // carga, de a tantos por turno, mientras siga enganchada y entera. tope: cuántos, como mucho.
  thawed: { desde: 3, tanda: 3, tope: 12 },

  // Lo que contesta el capitán cuando le preguntan por qué no se suelta la bodega, que pesa más que
  // las seis salas juntas.
  answers: {
    bodega: {
      orden: { lealtad: { maidana: 1, robles: 1, lucio: 1, noemi: -1, greta: -1, clara: -1, ibarra: -1, duarte: -1 }, por: 'El capitán prohibió soltar la bodega y dijo que era una orden' },
      mentira: { lealtad: { nico: 1, dante: 1, maidana: 1, greta: -2, duarte: -2, ibarra: -1 }, por: 'El capitán dijo que sin la bodega la nave se partía' },
      admite: { lealtad: { noemi: 1, clara: 1, vera: 1, nico: 1, dante: 1, amparo: 1, maidana: -1, robles: -1 }, por: 'El capitán admitió que no podía decir por qué no soltaba la bodega' }
    },
    // ¿dice de quién es la herramienta con que cortaron el sello de la bodega?
    sello: {
      expone: { lealtad: { maidana: 1, robles: 1, duarte: 1, lucio: 1, noemi: -1, clara: -1, vera: -1, amparo: -1 }, culpable: -2, por: 'El capitán contó delante de todos quién cortó el sello', por_culpable: 'El capitán dijo su nombre delante de todos' },
      calla: { lealtad: { duarte: -1 }, culpable: 2, por: 'El capitán supo quién cortó el sello, y no lo dijo', por_culpable: 'El capitán supo quién cortó el sello, y no dijo su nombre' }
    }
  },

  // Los niveles con que llega la tripulación si no se viene de los capítulos anteriores.
  veterans: { quiroga: 7, ibarra: 7, noemi: 6, greta: 6, maidana: 7, nico: 8, dante: 6, clara: 6, robles: 6, duarte: 6, amparo: 6, lucio: 6 },

  pantry: { cajas: 3 },
  stand: { de: 'clara', id: 'vera', cls: 'radista', name: 'Vera', look: 'veraCasco', x: 36, y: 8 },
  adrenaline: { sin: 'noemi' },

  units: [
    { id: 'quiroga', cls: 'capitan', team: 'player', name: 'Quiroga', x: 20, y: 8, look: 'quiroga' },
    { id: 'ibarra', cls: 'segundo', team: 'player', name: 'Ibarra', x: 20, y: 9, look: 'ibarra' },
    { id: 'maidana', cls: 'artillero', team: 'player', name: 'Maidana', x: 17, y: 8, look: 'maidana' },
    { id: 'robles', cls: 'teniente', team: 'player', name: 'Robles', x: 17, y: 9, look: 'robles', despierto: true, protocolo: true },
    { id: 'lucio', cls: 'reemplazo', team: 'player', name: 'Lucio', x: 16, y: 9, look: 'lucio', despierto: true, protocolo: true },
    { id: 'dante', cls: 'infante', team: 'player', name: 'Dante', x: 16, y: 8, look: 'dante', despierto: true, protocolo: true },
    { id: 'nico', cls: 'grumete', team: 'player', name: 'Nico', x: 18, y: 7, look: 'nico' },
    { id: 'duarte', cls: 'contramaestre', team: 'player', name: 'Duarte', x: 18, y: 10, look: 'duarte', despierto: true, protocolo: true },
    { id: 'greta', cls: 'ingeniera', team: 'player', name: 'Greta', x: 19, y: 9, look: 'greta' },
    { id: 'amparo', cls: 'tecnica', team: 'player', name: 'Amparo', x: 19, y: 8, look: 'amparo', despierto: true, protocolo: true },
    { id: 'noemi', cls: 'medica', team: 'player', name: 'Noemí', x: 22, y: 9, look: 'noemi' },
    { id: 'clara', cls: 'operadora', team: 'player', name: 'Clara', x: 22, y: 8, look: 'clara', despierto: true, protocolo: true },

    // los que entraron con la primera mordida, por la popa
    { cls: 'cortador', team: 'enemy', x: 6, y: 8, ai: 'hunt' },
    { cls: 'cortador', team: 'enemy', x: 5, y: 10, ai: 'hunt' },
    { cls: 'roedor', team: 'enemy', x: 7, y: 7, ai: 'hunt' },
    { cls: 'roedor', team: 'enemy', x: 8, y: 9, ai: 'hunt' },
    { cls: 'roedor', team: 'enemy', x: 9, y: 9, ai: 'hunt' },
    { cls: 'mosquito', team: 'enemy', x: 4, y: 7, ai: 'hunt' },
    { cls: 'perforador', team: 'enemy', x: 3, y: 8, ai: 'hunt' },
    { cls: 'cortador', team: 'enemy', x: 7, y: 10, ai: 'hunt' },
    { cls: 'perforador', team: 'enemy', x: 4, y: 9, ai: 'hunt' },
    { cls: 'cortador', team: 'enemy', x: 9, y: 7, ai: 'hunt' },
    // y los que ya se metieron en las salas de popa
    { cls: 'cortador', team: 'enemy', x: 8, y: 3, ai: 'lair', leash: 7 },
    { cls: 'roedor', team: 'enemy', x: 10, y: 2, ai: 'lair', leash: 7 },
    { cls: 'roedor', team: 'enemy', x: 7, y: 3, ai: 'lair', leash: 7 },
    { cls: 'roedor', team: 'enemy', x: 12, y: 14, ai: 'lair', leash: 7 },
    { cls: 'mosquito', team: 'enemy', x: 14, y: 15, ai: 'lair', leash: 7 }
  ]
};
