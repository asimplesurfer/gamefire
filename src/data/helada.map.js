// Mapa del capítulo 7 de la campaña de la nave: la cubierta de carga, sin calefacción. La
// leyenda de las casillas está en src/data/terrain.js (grupo «Nave», «la cubierta helada»).
//
// No se parece a los anteriores: es un solo camino, el más largo de la campaña, que da una
// vuelta entera y termina contra una pared ciega: la que el enjambre no pudo tirar. La bodega está
// un par de salas más atrás, y por aquí no se entra (el único acceso es el de la antesala, en el
// capítulo 4). La compuerta por donde se baja se traba con el hielo: para volver a subir hay que
// llegar al montacargas, que está al fondo de todo. Se recorre una vez, de a dos, y nadie apura.
// Casi todo el enjambre está congelado donde lo encontró el frío, y lo que despierta es el calor de
// quienes pasan (ver ice).
//
//   el dormitorio de carga (arriba, a la izquierda): por donde se baja. No es la sala de relevo del
//     capítulo 2: acá dormía, aparte, la gente de la bodega. Al fondo, Duarte
//   la galería rota (arriba): el piso cedió en dos franjas, y cada una tiene una sola plancha
//     sana, en puntas opuestas. Un gancho acorta el camino. Al final, detrás de la carga, Amparo
//   el pasillo (a la derecha): dos casillas de ancho, y lo que quedó despierto viene de frente.
//     Antes de la puerta, Lucio
//   el depósito (abajo): grande y lleno; hasta ahí llegó el enjambre. En el rincón del fondo, el
//     montacargas (ver lift)
//
//     ñ  piso helado    ú  hueco del piso    Í  plancha sana    ü  mamparo
//     É  carga          Ú  cuna con alguien  Ü  cuna vacía      Á  la compuerta por donde se bajó
//     Ó  la plataforma del montacargas       Ñ  su mando

export default {
  rows: [
    'üüüüüüüüüüüüüüüüüüüüüüüüüüüü        ',
    'üÜñÜñÜñÜñÜüñÉñúúñññññÍññÉÉÉü        ',
    'üÜñÜñÜñÜñÚüñññúúññúññúññÉñÚü        ',
    'üñññññññññüññññúúñññúúñññññü        ',
    'ÁññññññññññññññúññÉññúññúññü        ',
    'Áñññññññññññúññúñññññúúññññüüüüüüüü ',
    'üñññññññññüñññúúñññññúñññññññññññÉü ',
    'üÜñÜñÜñÜñÜüñññúñññññúúññññññññññññü ',
    'üÜñÜñÜñÜñÜüÉññÍÍñÉÉñúúúñÉÉñüüüüüññü ',
    'üüüüüüüüüüüüüüüüüüüüüüüüüüüü   üññü ',
    '                              üüññü ',
    '                              üÉññü ',
    '   üüüüüüüüüüüüüüüüüüüüüüü    üñññüü',
    '   üÓÓÓÑñññññÉÉñññññññÉÉÉü    üüñññü',
    '   üÓÓÓñññññññññññññññññÉü     üññÉü',
    '   üñññññÉÉññññññÉÉññññññüüüüüüüññüü',
    '   üñññññÉÉññññññÉÉñññññññññññññññü ',
    '   üñññññññññññññññññññññññññññññÉü ',
    '   üñññññññññññññññññññññüüüÚüüüüüü ',
    '   üñññññÉÉññññññÉÉññññññüüüüüü     ',
    '   üñññññññññññññÉñññññññü          ',
    '   üÉñññññññññññññññññññÉü          ',
    '   üÉÉñññññññÉÉñññññññÉÉÉü          ',
    '   üüüüüüüüüüüüüüüüüüüüüüü          '
  ],

  // El hielo. Cada bicho congelado lleva encima lo que dice hielo, según su clase, y lo va
  // perdiendo en el momento en que le llega calor: cuerpo cuando un tripulante termina lo suyo a
  // cerca casillas o menos (el enjambre no calienta); golpe con cada golpe caliente que se dé ahí
  // (láser, fusil, remaches, soplete, cargas), y cuna al encender una, y en cada turno mientras siga
  // encendida. Se acumula: cada turno seguido que le llega calor pierde sube más que el anterior.
  // Un turno sin nada cerca corta la cuenta, y vuelve a juntar enfria. Sin hielo, despierta ahí
  // mismo. fragil: por cuánto se multiplica lo que lo golpea.
  ice: {
    hielo: { roedor: 3, mosquito: 4, cortador: 6, perforador: 10 },
    cerca: 4, cuerpo: 1, golpe: 2, cuna: 2, sube: 1, enfria: 1, fragil: 1
  },
  nivel: 5,                                       // el del enjambre de esta cubierta

  // Quiénes bajan: cupo, elegidos por el jugador, y uno más por cada cuna de la que ya no haya que
  // sacar a nadie. arriba: los que no pueden ir (se quedan en el
  // puente, vigilándose), salvo que no quede nadie más. orden: a quiénes propone el juego. lugares:
  // dónde aparecen (hay de sobra: el cupo puede llegar a cuatro).
  party: {
    cupo: 2, arriba: ['quiroga', 'ibarra'],
    orden: ['maidana', 'nico', 'noemi', 'amparo', 'greta', 'dante', 'robles', 'clara', 'vera'],
    lugares: [[2, 4], [2, 5], [1, 4], [1, 5]]
  },

  // Las cunas con alguien adentro. Despertar lleva dos acciones, en dos turnos distintos (las
  // puede hacer cualquiera, y cuantas quiera), y quien hace la segunda le cuenta lo que pasó (ver
  // relay). oculta: no está en la lista, y no se la ve hasta llegar a esa parte (zones). Si a Amparo
  // la despertaron antes (ver pods_sin en nave2.map.js), el riel subió su cápsula: queda el hueco.
  berths: [
    { id: 'duarte', x: 9, y: 2, cls: 'contramaestre', name: 'Duarte', look: 'duarte' },
    { id: 'amparo', x: 26, y: 2, cls: 'tecnica', name: 'Amparo', look: 'amparo', oculta: true },
    { id: 'lucio', x: 28, y: 18, cls: 'reemplazo', name: 'Lucio', look: 'lucio', oculta: true }
  ],
  // Las de la tropa que siga durmiendo (dante, robles o clara, según la campaña), en este orden:
  // el riel las bajó solo cuando la sala de relevo se quedó sin corriente.
  // Se los puede despertar igual que a los demás, y no hace falta para terminar.
  spare: { lugares: [[3, 2], [5, 2], [7, 2]], quien: ['dante', 'robles', 'clara'], nivel: 4 },

  // Lo que les cuentan: cuánto les cambia la lealtad al capitán según de qué lado esté quien los
  // despierta (con un punto o más de lealtad cuenta la versión del capitán; con menos uno o
  // menos, la contraria; en el medio, las dos).
  relay: { capitan: 2, contra: -2, duda: 0 },

  // Si Noemí murió en la sala de popa, en el capítulo 2 le preguntaron al capitán si había alguien
  // más fuera de la lista, y dijo que no (ver «el cuaderno de Noemí» en game.gd). Acá se enteran.
  lie: { lealtad: -0.5, por: 'El capitán había dicho que no quedaba nadie más fuera de la lista' },

  // Las partes del recorrido. La primera vez que alguien de la tripulación pisa una pasa lo suyo:
  // aparece la cuna que tenía escondida (ve) y se cuenta su escena.
  zones: [
    { id: 'galeria', x0: 11, y0: 1, x1: 26, y1: 8 },
    { id: 'fondo', x0: 22, y0: 1, x1: 26, y1: 8, ve: 'amparo' },
    { id: 'pasillo', x0: 28, y0: 6, x1: 34, y1: 14 },
    { id: 'puerta', x0: 26, y0: 15, x1: 32, y1: 17, ve: 'lucio' },
    { id: 'deposito', x0: 4, y0: 13, x1: 24, y1: 22 }
  ],
  deposito: { x0: 4, y0: 13, x1: 24, y1: 22 },

  // El montacargas: la única forma de volver a subir. Se enciende una vez, desde al lado de su
  // mando, y desde entonces su motor le da calor, cada turno, a todo congelado que quede en el
  // depósito, esté donde esté. Sube cuando no queda ninguno: el que quedara subiría detrás.
  lift: { x0: 4, y0: 13, x1: 6, y1: 14, mando: [7, 13], calor: 2 },

  // Si en el capítulo 2 se perdió la sala de relevo, lo que la tomó siguió bajando hasta acá.
  extra_relevo: [
    { cls: 'cortador', team: 'enemy', x: 6, y: 3 },
    { cls: 'roedor', team: 'enemy', x: 4, y: 7 },
    { cls: 'perforador', team: 'enemy', x: 9, y: 3 },
    { cls: 'mosquito', team: 'enemy', x: 2, y: 7 }
  ],

  // Los niveles con que llega la tripulación si no se viene de los capítulos anteriores.
  veterans: { noemi: 6, amparo: 6, greta: 6, maidana: 7, nico: 8, dante: 6, clara: 6, robles: 6, quiroga: 7, ibarra: 7 },

  pantry: { cajas: 3 },
  adrenaline: { sin: 'noemi' },

  units: [
    { id: 'maidana', cls: 'artillero', team: 'player', name: 'Maidana', x: 2, y: 4, look: 'maidana' },
    { id: 'nico', cls: 'grumete', team: 'player', name: 'Nico', x: 2, y: 5, look: 'nico' },
    { id: 'noemi', cls: 'medica', team: 'player', name: 'Noemí', x: 1, y: 4, look: 'noemi' },
    { id: 'amparo', cls: 'socorrista', team: 'player', name: 'Amparo', x: 3, y: 3, look: 'amparo', despierto: true },
    { id: 'greta', cls: 'ingeniera', team: 'player', name: 'Greta', x: 1, y: 5, look: 'greta' },
    { id: 'dante', cls: 'infante', team: 'player', name: 'Dante', x: 1, y: 3, look: 'dante', despierto: true, protocolo: true },
    { id: 'robles', cls: 'teniente', team: 'player', name: 'Robles', x: 1, y: 6, look: 'robles', despierto: true, protocolo: true },
    { id: 'clara', cls: 'operadora', team: 'player', name: 'Clara', x: 2, y: 3, look: 'clara', despierto: true, protocolo: true },
    { id: 'vera', cls: 'radista', team: 'player', name: 'Vera', x: 2, y: 6, look: 'veraCasco', despierto: true },
    { id: 'quiroga', cls: 'capitan', team: 'player', name: 'Quiroga', x: 3, y: 4, look: 'quiroga' },
    { id: 'ibarra', cls: 'segundo', team: 'player', name: 'Ibarra', x: 3, y: 5, look: 'ibarra' },

    // el dormitorio de carga: tres que siguen despiertos, y el resto congelado. (hielo: congelado; lair:
    // despierto, pero no sale a buscar a nadie hasta que lo tiene cerca)
    { cls: 'cortador', team: 'enemy', x: 7, y: 4, ai: 'hunt' },
    { cls: 'cortador', team: 'enemy', x: 8, y: 6, ai: 'hunt' },
    { cls: 'roedor', team: 'enemy', x: 9, y: 5, ai: 'hunt' },
    { cls: 'roedor', team: 'enemy', x: 8, y: 7, hielo: true },
    { cls: 'cortador', team: 'enemy', x: 6, y: 7, hielo: true },
    { cls: 'roedor', team: 'enemy', x: 6, y: 2, hielo: true },
    { cls: 'roedor', team: 'enemy', x: 4, y: 8, hielo: true },
    { cls: 'mosquito', team: 'enemy', x: 9, y: 6, hielo: true },

    // la galería: un montón en cada tramo, donde el piso los obligó a juntarse
    { cls: 'cortador', team: 'enemy', x: 13, y: 3, hielo: true },
    { cls: 'roedor', team: 'enemy', x: 12, y: 8, hielo: true },
    { cls: 'roedor', team: 'enemy', x: 11, y: 7, hielo: true },
    { cls: 'cortador', team: 'enemy', x: 13, y: 6, hielo: true },
    { cls: 'roedor', team: 'enemy', x: 14, y: 3, hielo: true },
    { cls: 'mosquito', team: 'enemy', x: 17, y: 3, hielo: true },
    { cls: 'perforador', team: 'enemy', x: 18, y: 6, hielo: true },
    { cls: 'cortador', team: 'enemy', x: 19, y: 4, hielo: true },
    { cls: 'roedor', team: 'enemy', x: 20, y: 2, hielo: true },
    { cls: 'cortador', team: 'enemy', x: 17, y: 5, hielo: true },
    { cls: 'roedor', team: 'enemy', x: 16, y: 7, hielo: true },
    { cls: 'roedor', team: 'enemy', x: 19, y: 7, hielo: true },
    { cls: 'cortador', team: 'enemy', x: 23, y: 4, hielo: true },
    { cls: 'roedor', team: 'enemy', x: 25, y: 5, hielo: true },
    { cls: 'mosquito', team: 'enemy', x: 23, y: 6, hielo: true },
    { cls: 'roedor', team: 'enemy', x: 22, y: 2, hielo: true },
    { cls: 'cortador', team: 'enemy', x: 24, y: 3, hielo: true },
    { cls: 'roedor', team: 'enemy', x: 26, y: 7, hielo: true },
    { cls: 'roedor', team: 'enemy', x: 23, y: 8, hielo: true },

    // el pasillo: tres despiertos en el fondo, y los que estorban el paso
    { cls: 'cortador', team: 'enemy', x: 30, y: 7, hielo: true },
    { cls: 'roedor', team: 'enemy', x: 32, y: 10, hielo: true },
    { cls: 'perforador', team: 'enemy', x: 33, y: 12, hielo: true },
    { cls: 'roedor', team: 'enemy', x: 28, y: 7, hielo: true },
    { cls: 'roedor', team: 'enemy', x: 32, y: 6, hielo: true },
    { cls: 'cortador', team: 'enemy', x: 33, y: 9, hielo: true },
    { cls: 'roedor', team: 'enemy', x: 32, y: 13, hielo: true },
    { cls: 'perforador', team: 'enemy', x: 32, y: 15, ai: 'lair', leash: 6 },
    { cls: 'cortador', team: 'enemy', x: 33, y: 14, ai: 'lair', leash: 8 },
    { cls: 'cortador', team: 'enemy', x: 29, y: 16, ai: 'lair', leash: 8 },
    { cls: 'cortador', team: 'enemy', x: 31, y: 17, hielo: true },
    { cls: 'roedor', team: 'enemy', x: 26, y: 16, hielo: true },

    // el depósito: todos iban hacia la misma pared, y cuanto más cerca, más amontonados
    { cls: 'cortador', team: 'enemy', x: 21, y: 15, hielo: true },
    { cls: 'mosquito', team: 'enemy', x: 21, y: 19, hielo: true },
    { cls: 'perforador', team: 'enemy', x: 19, y: 16, hielo: true },
    { cls: 'roedor', team: 'enemy', x: 22, y: 18, hielo: true },
    { cls: 'roedor', team: 'enemy', x: 20, y: 20, hielo: true },
    { cls: 'cortador', team: 'enemy', x: 23, y: 20, hielo: true },
    { cls: 'roedor', team: 'enemy', x: 18, y: 14, hielo: true },
    { cls: 'roedor', team: 'enemy', x: 20, y: 14, hielo: true },
    { cls: 'cortador', team: 'enemy', x: 22, y: 16, hielo: true },
    { cls: 'roedor', team: 'enemy', x: 21, y: 21, hielo: true },
    { cls: 'cortador', team: 'enemy', x: 16, y: 20, hielo: true },
    { cls: 'roedor', team: 'enemy', x: 15, y: 17, hielo: true },
    { cls: 'cortador', team: 'enemy', x: 14, y: 14, hielo: true },
    { cls: 'perforador', team: 'enemy', x: 13, y: 18, hielo: true },
    { cls: 'roedor', team: 'enemy', x: 16, y: 15, hielo: true },
    { cls: 'mosquito', team: 'enemy', x: 16, y: 18, hielo: true },
    { cls: 'roedor', team: 'enemy', x: 14, y: 19, hielo: true },
    { cls: 'cortador', team: 'enemy', x: 13, y: 21, hielo: true },
    { cls: 'roedor', team: 'enemy', x: 12, y: 14, hielo: true },
    { cls: 'roedor', team: 'enemy', x: 16, y: 13, hielo: true },
    { cls: 'cortador', team: 'enemy', x: 15, y: 22, hielo: true },
    { cls: 'roedor', team: 'enemy', x: 12, y: 17, hielo: true },
    { cls: 'mosquito', team: 'enemy', x: 11, y: 16, hielo: true },
    { cls: 'cortador', team: 'enemy', x: 10, y: 20, hielo: true },
    { cls: 'roedor', team: 'enemy', x: 8, y: 15, hielo: true },
    { cls: 'cortador', team: 'enemy', x: 7, y: 19, hielo: true },
    { cls: 'perforador', team: 'enemy', x: 6, y: 16, hielo: true },
    { cls: 'cortador', team: 'enemy', x: 8, y: 17, hielo: true },
    { cls: 'roedor', team: 'enemy', x: 9, y: 18, hielo: true },
    { cls: 'cortador', team: 'enemy', x: 5, y: 18, hielo: true },
    { cls: 'roedor', team: 'enemy', x: 4, y: 17, hielo: true },
    { cls: 'perforador', team: 'enemy', x: 5, y: 20, hielo: true },
    { cls: 'roedor', team: 'enemy', x: 8, y: 21, hielo: true },
    { cls: 'cortador', team: 'enemy', x: 7, y: 22, hielo: true },
    { cls: 'roedor', team: 'enemy', x: 10, y: 14, hielo: true },
    { cls: 'roedor', team: 'enemy', x: 6, y: 18, hielo: true },
    { cls: 'mosquito', team: 'enemy', x: 4, y: 20, hielo: true },
    { cls: 'roedor', team: 'enemy', x: 11, y: 21, hielo: true }
  ]
};
