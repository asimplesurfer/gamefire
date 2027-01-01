// Mapa del capítulo 9 de la campaña de la nave: lo que queda de la nave, a lo largo. La leyenda de
// las casillas está en src/data/terrain.js (grupo «Nave», «la nave en corte» y «el motín»).
//
// A la izquierda, la entrada a la bóveda (la puerta blindada de la bodega) y su antesala, con
// la popa rota por donde entra el enjambre; a la derecha, el puente. En el medio, la mesa. Para ir de
// una punta a la otra hay dos caminos: el pasillo central, corto y fácil de tapar, y el pasillo de
// servicio, abajo, más largo. Las dos puntas tienen dos entradas: una por cada camino.
//
//     à  cubierta                  â  piso de la sala de la mesa y de las otras    ù  mamparo
//     J  compuerta abierta (se cierra y se abre a mano: ver doors)
//     ç  puerta de una sala: el enjambre no la pasa
//     Ç  la puerta de la bóveda    ð  el umbral de la bóveda: lo que sigue es otro mapa (boveda.map.js)
//     Ð  el timón                  ä  el ventanal del puente
//     B  la popa rota              V  un conducto: por los dos entra enjambre
//     ê  mueble bajo               ô  mueble alto
//
// Las dos salas de arriba son las que se salvaron en el capítulo 8 (ver rooms): la que falta se queda
// con la puerta sellada (û) y sin piso. Las casillas marcadas con ê entre las columnas 23 y 25 del
// medio son la mesa, si se salvó el comedor; si no, unos cajones.

import adentro from './boveda.map.js';

export default {
  // el otro mapa del capítulo: lo que hay del otro lado de la puerta
  adentro,

  rows: [
    '                                            ',
    '             ùùùùùùùù       ùùùùùùùù        ',
    '     ùùùBùùBùùôôâââôù       ùôâââôôùùùùùùùùù',
    '     ùàààààààùâââââêùùùùVùùùùâââââêùàêêàêêêù',
    'ùùùùùùàààààààùêâââââùâââââââùêâââââùàààààààù',
    'ùððððùààààêààùââââââùâââââââùââââââùàààààààä',
    'ùððððùàààààààùùùççùùùâââââââùùùççùùùàààààààä',
    'ùððððÇàààààààJàààààààââêêêââàààààààJàààààààä',
    'ùððððÇàààààààJàààààààââêêêââàààààààJàààààÐàä',
    'ùððððÇàààààààùàààààààââêêêââàààààààùàààààààä',
    'ùððððùàààààêàùùùùùùùùâââââââùùùùùùùùàààààààä',
    'ùððððùàààààêàù      ùâââââââù      ùàààààààù',
    'ùùùùùùàààààààù      ùâââââââù      ùàêààêêàù',
    '     ùùùJJùùùùùùùùùùùùùJJùùùùùùùùùùùùùJJùùùù',
    '       ùààààààààààààààààààààààààààààààààù   ',
    '       ùààààààààààààààààààààààààààààààààù   ',
    '       ùùùùVùùùùùùùùùùùùùùùùùùùVùùùùùùùùù   '
  ],

  // Las salas que quedaron en pie después del capítulo 8, menos el comedor, ocupan estos dos lugares,
  // en orden: la primera, el de popa. cura: cuánta vida devuelve la enfermería por turno a quien
  // empiece el suyo adentro. Lo que se perdió con las otras se nota: por cada bulto de repuestos que no
  // se sacó del taller, un uso menos de cada aparato; por cada botiquín, sin_botiquin puntos menos en
  // cada cura.
  slots: [
    { x0: 14, y0: 2, x1: 19, y1: 5, puerta: [[16, 6], [17, 6]] },
    { x0: 29, y0: 2, x1: 34, y1: 5, puerta: [[31, 6], [32, 6]] }
  ],
  rooms: { carga: 'Cubierta de carga', taller: 'Taller', enfermeria: 'Enfermería', despensa: 'Despensa', dormitorio: 'Dormitorio' },
  cura: 5,
  sin_botiquin: 2,

  mesa: { x0: 23, y0: 7, x1: 25, y1: 9 },
  boveda: { x0: 1, y0: 5, x1: 4, y1: 11, puerta: [[5, 7], [5, 8], [5, 9]] },
  timon: [41, 8],

  // Las compuertas: cualquiera de la tripulación las mueve desde la casilla de al lado, con su acción.
  // El enjambre no las abre, pero en muerde turnos las rompe, y entonces no se cierran más.
  doors: [
    { id: 'popa', tiles: [[13, 7], [13, 8]], name: 'Mamparo de la antesala' },
    { id: 'proa', tiles: [[35, 7], [35, 8]], name: 'Mamparo del puente' },
    { id: 'abajoPopa', tiles: [[8, 13], [9, 13]], name: 'Trampilla de la antesala' },
    { id: 'abajoMesa', tiles: [[23, 13], [24, 13]], name: 'Trampilla de la mesa' },
    { id: 'abajoProa', tiles: [[38, 13], [39, 13]], name: 'Trampilla del puente' }
  ],
  muerde: 2,

  // El enjambre: siempre hay la misma cantidad. El que cae lo reemplaza otro al terminar su turno, por
  // una de las entradas: la popa rota (las dos primeras) o los conductos. pocos: con esa cantidad de
  // gente o menos, contando los dos bandos.
  swarm: {
    nivel: 6,
    cuantos: 6,
    pocos: [{ crew: 2, cuantos: 3 }, { crew: 5, cuantos: 4 }],
    clases: ['cortador', 'roedor', 'mosquito', 'cortador', 'perforador', 'roedor', 'cortador', 'mosquito'],
    entradas: [[8, 3], [11, 3], [24, 4], [11, 15], [31, 15]]
  },
  // cuántos turnos seguidos aguanta alguien en el piso con un bicho encima
  aguanta: 3,

  // Entre ellos nadie pega con todo: qué parte del daño hacen, sobre 100. Y menos a quien encabeza a los
  // del planeta: nadie quiere ser el que lo derribe.
  contenido: { todos: 65, contra: 32 },

  // desde cuántos muertos a bordo la médica ya no quiere seguir
  muchos: 4,

  // Lo que se decide al final sobre el que perdió, y cuánto les mueve la confianza en el capitán. En
  // mision, sobre quien pidió abrir la bóveda; en planeta, sobre quien la cuidaba.
  sentences: {
    mision: {
      perdona: { lealtad: { resto: 1, maidana: -1, robles: -1 }, por: 'El capitán perdonó el motín' },
      encierra: { lealtad: { maidana: 1, robles: 1, nico: -1, noemi: -0.5, clara: -1, duarte: -0.5 }, por: 'El capitán encerró a quien encabezó el motín' },
      espacio: { lealtad: { resto: -2, maidana: 0, robles: -1, lucio: 1 }, por: 'El capitán lanzó al espacio a quien encabezó el motín' }
    },
    planeta: { perdona: {}, encierra: {}, baliza: {}, espacio: {} }
  },

  // Dónde queda cada uno cuando la mesa se rompe, del más adelantado al más retirado. De un lado, los que
  // van hacia el puente; del otro, los que van hacia la bóveda.
  lugares: {
    proa: [[27, 8], [27, 6], [27, 10], [28, 7], [28, 9], [29, 8], [29, 7], [29, 9], [30, 8], [30, 7], [30, 9], [31, 8]],
    popa: [[21, 8], [21, 6], [21, 10], [20, 7], [20, 9], [19, 8], [19, 7], [19, 9], [18, 8], [18, 7], [18, 9], [17, 8]]
  },
  // y en qué orden: adelante quien aguanta, atrás quien cura o cubre. El que los encabeza va detrás de los
  // cinco primeros.
  frente: ['maidana', 'dante', 'robles', 'nico', 'duarte', 'lucio', 'greta', 'amparo', 'clara', 'vera', 'noemi'],

  // Qué casillas cuida quien defiende el puente (el timón) o la bóveda, en orden.
  puestos: {
    timon: [[36, 7], [36, 8], [38, 12], [39, 12], [37, 9], [37, 6], [39, 10], [38, 8], [40, 8], [40, 7], [40, 9], [41, 9]],
    boveda: [[12, 7], [12, 8], [8, 12], [9, 12], [11, 9], [11, 6], [8, 10], [9, 8], [7, 8], [7, 7], [7, 9], [6, 9]]
  },

  // Lo que se da por pasado si se empieza por este capítulo: cuánto se movió la lealtad de cada uno, qué
  // leyó Ibarra en el capítulo 5 y qué se salvó de la nave.
  antes: {
    caidos: [], tripulacion: {}, salas: [], leal: 1, perdida: false, prestigio: 0, de: 'peso',
    lealtad: { noemi: -1, greta: -1.5, clara: -2, duarte: -2.5, robles: -1, amparo: 0.5 },
    pruebas: ['radio', 'manifiesto', 'orden'], intruso: 'ibarra', descubierto: true,
    salas_sueltas: ['carga', 'taller', 'despensa', 'dormitorio'], salas_mordidas: [], fardos: { repuestos: 2, botiquin: 2, comida: 2, recuerdos: 2 },
    relevos: { duarte: { por: 'noemi', version: 'cuida' }, lucio: { por: 'quiroga', version: 'cuida' } }
  },
  // Por dónde pasan los que van por el pasillo de servicio, según adónde van.
  desvio: { timon: [38, 14], boveda: [9, 14] },

  // Los niveles con que llega la tripulación si no se viene de los capítulos anteriores.
  veterans: { quiroga: 8, ibarra: 8, noemi: 7, greta: 7, maidana: 8, nico: 9, dante: 7, clara: 7, robles: 7, duarte: 7, amparo: 7, lucio: 7 },

  pantry: { cajas: 2 },
  stand: { de: 'clara', id: 'vera', cls: 'radista', name: 'Vera', look: 'veraCasco', x: 22, y: 9 },
  adrenaline: { sin: 'noemi' },

  // Alrededor de la mesa: del lado de popa, los que van a preguntar; del otro, el capitán.
  units: [
    { id: 'quiroga', cls: 'capitan', team: 'player', name: 'Quiroga', x: 26, y: 8, look: 'quiroga', dir: [-1, 0] },
    { id: 'ibarra', cls: 'segundo', team: 'player', name: 'Ibarra', x: 22, y: 8, look: 'ibarra', dir: [1, 0] },
    { id: 'maidana', cls: 'artillero', team: 'player', name: 'Maidana', x: 26, y: 7, look: 'maidana', dir: [-1, 0] },
    { id: 'lucio', cls: 'reemplazo', team: 'player', name: 'Lucio', x: 26, y: 9, look: 'lucio', despierto: true, protocolo: true, dir: [-1, 0] },
    { id: 'robles', cls: 'teniente', team: 'player', name: 'Robles', x: 25, y: 6, look: 'robles', despierto: true, protocolo: true, dir: [0, 1] },
    { id: 'noemi', cls: 'medica', team: 'player', name: 'Noemí', x: 25, y: 10, look: 'noemi', dir: [0, -1] },
    { id: 'nico', cls: 'grumete', team: 'player', name: 'Nico', x: 24, y: 6, look: 'nico', dir: [0, 1] },
    { id: 'dante', cls: 'infante', team: 'player', name: 'Dante', x: 23, y: 6, look: 'dante', despierto: true, protocolo: true, dir: [0, 1] },
    { id: 'greta', cls: 'ingeniera', team: 'player', name: 'Greta', x: 24, y: 10, look: 'greta', dir: [0, -1] },
    { id: 'amparo', cls: 'tecnica', team: 'player', name: 'Amparo', x: 23, y: 10, look: 'amparo', despierto: true, protocolo: true, dir: [0, -1] },
    { id: 'clara', cls: 'operadora', team: 'player', name: 'Clara', x: 22, y: 9, look: 'clara', despierto: true, protocolo: true, dir: [1, 0] },
    { id: 'duarte', cls: 'contramaestre', team: 'player', name: 'Duarte', x: 22, y: 7, look: 'duarte', despierto: true, protocolo: true, dir: [1, 0] },

    // los que ya entraron por la popa cuando suena la alarma
    { cls: 'cortador', team: 'enemy', x: 9, y: 6, ai: 'hunt' },
    { cls: 'roedor', team: 'enemy', x: 11, y: 7, ai: 'hunt' },
    { cls: 'cortador', team: 'enemy', x: 13, y: 14, ai: 'hunt' },
    { cls: 'mosquito', team: 'enemy', x: 18, y: 15, ai: 'hunt' },
    { cls: 'roedor', team: 'enemy', x: 31, y: 14, ai: 'hunt' },
    { cls: 'perforador', team: 'enemy', x: 10, y: 9, ai: 'hunt' }
  ]
};
