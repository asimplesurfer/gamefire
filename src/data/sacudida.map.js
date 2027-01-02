// Mapa del capítulo 8 de la campaña de la nave, «La sacudida»: cinco salas en cruz, vistas de frente, sin
// gravedad y con gente caminando por todas las caras. Cada dos turnos la gravedad se descarga hacia un
// costado, y la pared de ese lado pasa a ser el piso. No hay un plano dibujado casilla por casilla: acá se
// dice qué hay atornillado en cada cara de cada sala, y las reglas arman el tablero según cómo haya
// quedado la nave (ver godot/src/core/cruz.gd, que explica las salas, las caras, los carriles y los fondos).
//
// Una cosa se ubica con [cara, carril, fondo]:
//   cara     0 a 3: la que al empezar es el piso, la pared derecha, el techo y la pared izquierda
//   carril   0 a 6. En el piso crece hacia la derecha; en la pared derecha, hacia arriba; en el techo,
//            hacia la izquierda; en la pared izquierda, hacia abajo
//   fondo    0 adelante, 11 atrás
//
// Los fondos 2 a 4 y 7 a 9 son los dos pozos: cuando uno es el pasillo por el que se camina, el otro
// es un agujero en el piso, y en cada descarga se cambian. Ahí no va nada atornillado.

const ANCHO = 23;
const ALTO = 216;                                 // cuatro tableros de 54 filas, uno por cara

export default {
  rows: Array.from({ length: ALTO }, () => ' '.repeat(ANCHO)),

  // Las salas, en el orden de cruz.gd: la 0 empieza abajo, la 1 a la derecha, la 2 arriba, la 3 a la
  // izquierda y la 4 es el centro.
  //   agarres     agarraderas: sostienen a una persona cada una
  //   manivelas   las de la compuerta de la punta, una en cada pared de al lado: también sostienen
  //   muebles     lo que ocupa casillas: [cara, carril, fondo, qué es, cuántas casillas a lo largo del carril]
  rooms: [
    { id: 'carga', name: 'Cubierta de carga',
      agarres: [[0, 1, 6], [0, 5, 10], [1, 4, 7], [1, 2, 10], [2, 5, 6], [2, 1, 9], [3, 2, 7], [3, 4, 10]],
      manivelas: [[1, 1, 5], [3, 5, 1]],
      muebles: [[1, 4, 11, 'estante', 2], [1, 3, 0, 'bidon', 1], [3, 1, 11, 'estante', 2], [3, 2, 0, 'bidon', 1], [2, 4, 11, 'red', 2], [2, 3, 0, 'bidon', 1]] },
    { id: 'taller', name: 'Taller',
      agarres: [[0, 2, 5], [0, 4, 1], [1, 1, 5], [1, 5, 2], [2, 4, 5], [2, 2, 1], [3, 5, 5], [3, 1, 2]],
      manivelas: [[2, 1, 10], [0, 5, 6]],
      muebles: [[0, 2, 11, 'banco', 2], [0, 1, 3, 'torno', 1], [2, 4, 11, 'estante', 2], [1, 3, 11, 'panel', 2], [3, 3, 11, 'panel', 2], [2, 5, 3, 'torno', 1]] },
    { id: 'dormitorio', name: 'Dormitorio',
      agarres: [[0, 1, 6], [0, 5, 9], [1, 2, 7], [1, 4, 10], [2, 5, 6], [2, 1, 10], [3, 4, 7], [3, 2, 10]],
      manivelas: [[3, 1, 5], [1, 5, 1]],
      muebles: [[0, 1, 11, 'litera', 2], [0, 4, 11, 'litera', 2], [0, 3, 0, 'baul', 1], [1, 2, 11, 'litera', 2], [3, 3, 11, 'litera', 2], [2, 3, 0, 'baul', 1]] },
    { id: 'comedor', name: 'Comedor',
      agarres: [[0, 4, 5], [0, 2, 1], [1, 5, 5], [1, 1, 2], [2, 2, 5], [2, 4, 1], [3, 1, 5], [3, 5, 2]],
      manivelas: [[0, 1, 10], [2, 5, 6]],
      muebles: [[0, 1, 3, 'mesa', 3], [0, 3, 11, 'cocina', 2], [2, 3, 11, 'alacena', 2], [1, 3, 11, 'alacena', 2], [3, 3, 11, 'alacena', 2], [2, 3, 3, 'lampara', 1]] },
    { id: 'puente', name: 'Puente',
      agarres: [[0, 0, 10], [0, 6, 11], [0, 1, 0], [1, 4, 5], [1, 2, 1], [1, 3, 10], [2, 1, 6], [2, 5, 10], [2, 3, 0], [3, 2, 5], [3, 4, 1], [3, 3, 10]],
      manivelas: [],
      muebles: [[0, 2, 11, 'consola', 3], [1, 2, 11, 'panel', 2], [2, 3, 11, 'panel', 2], [3, 3, 11, 'panel', 2]] }
  ],
  // El control de la gravedad: atornillado al piso del puente, en la franja que queda entre los dos pozos.
  // No hay ninguna agarradera cerca.
  helm: [0, 3, 5],

  // La gravedad tarda estos turnos en cargarse, y se descarga sola al terminar el de la tripulación. Quien
  // sabe (sabe) puede aguantarla un turno más, tantas veces (sostiene). Después de tantas descargas
  // (aguanta), el casco no da más. sola: hacia dónde cae cuando no hay nadie en el control (-1 a la derecha).
  roll: { every: 2, sabe: 'ibarra', sostiene: 2, aguanta: 16, sola: -1 },

  // Lo que lastima caer: un punto por cubo, menos los primeros (gratis), hasta tope; y golpe, a los dos,
  // si se cae encima de alguien. Con gratis en 0 la caída sola se llevaba más vida que el enjambre.
  fall: { gratis: 1, tope: 10, golpe: 2, carga: 4 },

  // Los racimos, uno en cada punta. Cada uno se suelta cuando le cayeron encima tantos kilos (pide),
  // por la compuerta abierta. cls: lo que va mandando, en ese orden.
  clusters: [
    { r: 0, pide: 5, cls: ['cortador', 'cortador', 'roedor'] },
    { r: 1, pide: 6, cls: ['cortador', 'perforador', 'cortador'] },
    { r: 2, pide: 4, cls: ['mosquito', 'cortador', 'mosquito', 'roedor'] },
    { r: 3, pide: 5, cls: ['roedor', 'cortador', 'roedor'] }
  ],
  weights: { roedor: 1, cortador: 2, perforador: 4, mosquito: 0, carga: 3, gente: 2 },
  // Cuántos entran por turno, entre todos los racimos que quedan: cuando quedan menos, mandan más seguido.
  // vuelan: cuántos mosquitos puede haber a la vez (después, en su lugar entra un cortador, que pesa).
  spawn: { max: 18, turno: 3, desde: 1, vuelan: 2 },
  nivel: 5,
  // Con poca gente: menos racimos (los que quedan, en orden), que se sueltan con menos (peso: qué parte de
  // lo que piden), las compuertas quedan abiertas con abrirlas una vez (fija) y entran menos bichos.
  pocos: [
    { crew: 2, racimos: [0, 1], peso: 0.5, fija: true, max: 4, turno: 1, empiezan: 4 },
    { crew: 4, racimos: [0, 1], peso: 0.75, fija: true, max: 9, turno: 2, empiezan: 7 },
    { crew: 8, racimos: [0, 1, 3], peso: 1, fija: true, max: 13, turno: 3, empiezan: 10 }
  ],
  // Lo que quedó congelado en la cubierta de carga en el capítulo 7 se descongela: sale con el racimo
  // de esa punta, antes que los suyos. tope: cuántos, como mucho.
  thawed: { tope: 8 },

  welds: 3,                                       // cuántas agarraderas nuevas se pueden soldar
  gnaw: 2,                                        // mordidas que aguanta una agarradera

  few: { crew: 4 },
  // A quién le mueve la lealtad lo que contesta el capitán cuando le piden que abra la bodega.
  answers: {
    bodega: {
      orden: { lealtad: { maidana: 1, robles: 1, lucio: 1, noemi: -1, greta: -1, clara: -1, ibarra: -1, duarte: -1 }, por: 'El capitán prohibió abrir la bodega y dijo que era una orden' },
      mentira: { lealtad: { nico: 1, dante: 1, maidana: 1, greta: -2, duarte: -2, ibarra: -1 }, por: 'El capitán dijo que el enjambre no buscaba nada en la bodega' },
      admite: { lealtad: { noemi: 1, clara: 1, vera: 1, nico: 1, dante: 1, amparo: 1, maidana: -1, robles: -1 }, por: 'El capitán admitió que no podía decir por qué no abría la bodega' }
    }
  },
  veterans: { quiroga: 7, ibarra: 7, noemi: 6, greta: 6, maidana: 7, nico: 8, dante: 6, clara: 6, robles: 6, duarte: 6, amparo: 6, lucio: 6 },
  pantry: { cajas: 3 },
  // En el puente, en una de las filas del fondo por donde no pasa ninguno de los dos pozos: puede hacer
  // falta en cualquier momento, y ahí hay piso haya caído para donde haya caído la gravedad.
  stand: { de: 'clara', id: 'vera', cls: 'radista', name: 'Vera', look: 'veraCasco', x: 12, y: 23 },
  adrenaline: { sin: 'noemi' },

  // La tripulación arranca repartida, con alguien en cada sala. Las casillas son las del tablero con la
  // nave derecha, que tiene 54 filas por cara. En el del piso, que es el primero, el dormitorio va de (8, 0) a
  // (14, 11); el comedor, de (0, 18) a (6, 29); el puente, de (8, 18) a (14, 29); el taller, de (16, 18) a
  // (22, 29), y la cubierta de carga, de (8, 36) a (14, 47). En el de una pared está todo corrido un cuarto
  // de vuelta (ver cruz.gd): la sala de la derecha queda abajo en el segundo, y así.
  // En cada sala hay agarraderas en el piso para todos los que empiezan ahí, nadie arranca en un pozo y
  // los del enjambre están del otro lado: el primer turno es de la tripulación.
  units: [
    // el puente: Ibarra en el timón, y quienes lo cuidan
    { id: 'quiroga', cls: 'capitan', team: 'player', name: 'Quiroga', x: 10, y: 22, look: 'quiroga' },
    { id: 'ibarra', cls: 'segundo', team: 'player', name: 'Ibarra', x: 11, y: 24, look: 'ibarra' },
    { id: 'clara', cls: 'operadora', team: 'player', name: 'Clara', x: 12, y: 21, look: 'clara', despierto: true, protocolo: true },
    // la cubierta de carga
    { id: 'maidana', cls: 'artillero', team: 'player', name: 'Maidana', x: 11, y: 41, look: 'maidana' },
    { id: 'duarte', cls: 'contramaestre', team: 'player', name: 'Duarte', x: 13, y: 40, look: 'duarte', despierto: true, protocolo: true },
    // el taller
    { id: 'robles', cls: 'teniente', team: 'player', name: 'Robles', x: 18, y: 23, look: 'robles', despierto: true, protocolo: true },
    { id: 'greta', cls: 'ingeniera', team: 'player', name: 'Greta', x: 17, y: 24, look: 'greta' },
    // el dormitorio
    { id: 'dante', cls: 'infante', team: 'player', name: 'Dante', x: 11, y: 5, look: 'dante', despierto: true, protocolo: true },
    { id: 'amparo', cls: 'tecnica', team: 'player', name: 'Amparo', x: 12, y: 6, look: 'amparo', despierto: true, protocolo: true },
    // el comedor
    { id: 'lucio', cls: 'reemplazo', team: 'player', name: 'Lucio', x: 4, y: 22, look: 'lucio', despierto: true, protocolo: true },
    { id: 'nico', cls: 'grumete', team: 'player', name: 'Nico', x: 5, y: 23, look: 'nico' },
    { id: 'noemi', cls: 'medica', team: 'player', name: 'Noemí', x: 5, y: 25, look: 'noemi' },

    // la carga suelta: cae con todo lo demás, y pesa
    { id: 'bulto1', cls: 'bulto', team: 'ally', x: 9, y: 37, look: 'cargaA' },
    { id: 'bulto2', cls: 'bulto', team: 'ally', x: 13, y: 46, look: 'cargaB' },
    { id: 'bulto3', cls: 'bulto', team: 'ally', x: 17, y: 28, look: 'cargaB' },
    { id: 'bulto4', cls: 'bulto', team: 'ally', x: 21, y: 19, look: 'cargaA' },

    // los que ya entraron, tres en cada punta: dos por el piso y uno por una pared o por el techo. Con poca
    // gente quedan los primeros (ver pocos), y ninguno de los cuatro primeros está en la de abajo: ahí,
    // encerrado, sería peso regalado para soltar ese racimo
    { cls: 'cortador', team: 'enemy', x: 21, y: 21, ai: 'hunt' },
    { cls: 'cortador', team: 'enemy', x: 1, y: 23, ai: 'hunt' },
    { cls: 'perforador', team: 'enemy', x: 22, y: 23, ai: 'hunt' },
    { cls: 'roedor', team: 'enemy', x: 0, y: 21, ai: 'hunt' },
    { cls: 'cortador', team: 'enemy', x: 12, y: 47, ai: 'hunt' },
    { cls: 'mosquito', team: 'enemy', x: 13, y: 1, ai: 'hunt' },
    { cls: 'cortador', team: 'enemy', x: 10, y: 198, ai: 'hunt' },                  // la pared del fondo del comedor
    { cls: 'cortador', team: 'enemy', x: 10, y: 46, ai: 'hunt' },
    { cls: 'roedor', team: 'enemy', x: 12, y: 91, ai: 'hunt' },                     // la pared del fondo del taller
    { cls: 'cortador', team: 'enemy', x: 9, y: 2, ai: 'hunt' },
    { cls: 'roedor', team: 'enemy', x: 10, y: 145, ai: 'hunt' },                    // el techo del dormitorio
    { cls: 'cortador', team: 'enemy', x: 4, y: 73, ai: 'hunt' }                     // una pared de la cubierta de carga
  ]
};
