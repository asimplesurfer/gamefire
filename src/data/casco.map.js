// Mapa del capítulo 6 de la campaña de la nave: afuera, sobre el casco. La leyenda de las
// casillas está en src/data/terrain.js (grupo «Nave»; las de aquí van con los signos y las
// vocales con tilde que quedaban libres).
//
// No se parece a los anteriores: no hay ni una pared. Es una isla de chapa en medio del
// vacío, y lo que se decide es quién va atado con quién y qué tan cerca del borde se pelea.
// Arriba está la popa, por donde viene el enjambre; abajo, la esclusa por donde se sale y se
// vuelve a entrar. En la chapa se ven las marcas de los capítulos anteriores.
//
//     /  el vacío: quien va a parar ahí sale despedido
//     _  el casco                   -  la zanja que dejó el perforador mayor: sujeta
//     (  )  una grieta, abierta o soldada
//     á  la esclusa                 é  lo que sobresale del casco (toberas, depósitos)
//     í  un hueco: la sala de agricultura, abierta al vacío, y las salas que se perdieron
//     ó  la antena de popa

export default {
  rows: [
    '////////////////////////',
    '////é____////____é//////',
    '///ééé_____é_____ééé////',
    '///________________ó////',
    '//___________________///',
    '//___é_______________///',
    '//__________(____é____//',
    '//_______----------___//',
    '/____---------_---____//',
    '/___--_____________(__//',
    '/__--__é______________//',
    '/__ííí____________é___//',
    '/_ííííí_______________//',
    '/_ííííí___(__________///',
    '//_ííí_______________///',
    '//_________é________////',
    '///________________/////',
    '////______ááá_____//////',
    '//////____ééé___////////',
    '////////////////////////'
  ],

  // Las tres grietas que el perforador abrió en la bodega y que por dentro no hay cómo
  // cerrar. need: cuántas veces hay que soldar cada una (una carga de espuma cuenta por una).
  breaches: [
    { x: 10, y: 13, need: 4 }, { x: 12, y: 6, need: 4 }, { x: 19, y: 9, need: 4 }
  ],

  // El cable: hasta cuántos pasos se puede alejar uno de quien va atado con él, y cuántos
  // golpes a quien lo sujeta aguanta mientras el otro flota. fijo: quienes van siempre
  // juntos (el capitán, y el primero de contra que esté vivo).
  cable: { largo: 5, aguanta: 2, fijo: 'quiroga', contra: ['ibarra', 'clara', 'noemi', 'dante', 'greta', 'nico', 'robles', 'maidana'] },

  // Afuera no hay peso: todo golpe que lastima empuja una casilla a quien lo recibe, a los de
  // un bando y a los del otro; los de fuerte, más. No empuja a los de salvo, a quien esté en la zanja ni a quien
  // terminó su turno afirmado al casco (sin atacar).
  push: { n: 1, fuerte: { cortador: 2 }, salvo: ['perforador'] },

  // El grueso del enjambre: al terminar el turno llega cubre el casco, la esclusa se cierra
  // y quien quede afuera se queda afuera.
  tide: { llega: 20 },

  // La avanzada que ya anda por el casco. Al final de cada turno suben por bordes, en rueda,
  // n bichos (uno más cada mas turnos), de los de cls, mientras haya menos de max. nivel: con
  // qué nivel llegan, y cada cuántos turnos sube uno. final: cuántos más por turno, y cuántos
  // más a la vez, desde que se cierra la última grieta: hay que volver con todos encima.
  waves: {
    desde: 2, n: 1, mas: 7, max: 8, nivel: 6, sube: 7, final: 2,
    cls: ['cortador', 'mosquito', 'cortador', 'roedor', 'cortador', 'mosquito', 'perforador'],
    bordes: [[6, 1], [15, 1], [2, 5], [20, 5], [10, 2], [21, 8], [1, 9], [20, 12]]
  },
  // Las salas que se perdieron son un hueco más en el casco, y de cada una sale un bicho cada
  // every turnos.
  nests: [
    { sala: 'nave1', tiles: [[8, 3], [9, 3], [8, 4], [9, 4], [10, 4]], boca: [9, 5], every: 4 },
    { sala: 'nave2', tiles: [[16, 11], [17, 11], [16, 12], [17, 12], [15, 12]], boca: [15, 11], every: 4 },
    { sala: 'tunel', tiles: [[6, 5], [7, 5], [6, 6], [7, 6]], boca: [8, 6], every: 4 },
    { sala: 'cosecha', boca: [7, 12], every: 6, siempre: true }
  ],
  // Con crew o menos de los nuestros, no más de max bichos a la vez, y no llega uno de más.
  few: { crew: 6, max: 5, solos: 3 },

  // La espuma de sellado de la operadora: también sella, y también levanta paredes, que aquí
  // sirven además para que nadie salga despedido. Sin nadie que suelde, cada uno sale con su
  // mochila: son solas cargas entre todos.
  foam: { cargas: 5, solas: 13, largo: 3, dura: 3 },
  spray: { alcance: 3, quien: ['noemi', 'nico', 'dante', 'greta', 'quiroga', 'maidana', 'robles', 'ibarra'] },

  // La antena de popa, encendida sin que nadie la haya encendido.
  antena: { x: 19, y: 3 },

  // Lo que dice el capitán por la radio abierta: cuánto le cambia la lealtad a cada uno lo que
  // elija (dec: la clave de la decisión). pillado: lo que se suma si quien le discute tiene el
  // registro que lo desmiente (alguno de prueba). por y mentira: cómo queda anotado cada uno en
  // el historial de quien lo oyó.
  answers: {
    radio: {
      prueba: ['radio'],
      confiesa: { lealtad: { maidana: 1, noemi: 1, clara: 1, robles: 1, greta: -1 }, por: 'El capitán admitió que apagó la radio' },
      calla: { lealtad: { noemi: -1, greta: -1, clara: -1, nico: -1 }, por: 'El capitán prohibió hablar de la radio' },
      niega: { lealtad: { maidana: -1, noemi: -1 }, por: 'El capitán dijo que la radio se rompió',
        pillado: { clara: -2, robles: -1, dante: -1 }, mentira: 'El registro mostró que el capitán mentía sobre la radio' }
    },
    carga: {
      prueba: ['manifiesto', 'cartas'],
      confiesa: { lealtad: { maidana: 1, noemi: 1, dante: 1, greta: -1 }, por: 'El capitán admitió que la carga está encendida y es secreta' },
      calla: { lealtad: { noemi: -1, greta: -1, dante: -1 }, por: 'El capitán se negó a hablar de la carga' },
      niega: { lealtad: { maidana: -1, noemi: -1 }, por: 'El capitán repitió que la carga son suministros',
        pillado: { greta: -1, dante: -1, robles: -1 }, mentira: 'El registro mostró que el capitán mentía sobre la carga' }
    },
    planeta: {
      prueba: ['orden'],
      mision: { lealtad: { maidana: 2, robles: 1, nico: 1, dante: 1, greta: -1 }, por: 'El capitán contó que la misión tiene un fin' },
      seguir: { lealtad: { maidana: 1, robles: 1, noemi: -1, greta: -1, clara: -1, dante: -1 }, por: 'El capitán se negó a desviar la nave, sin dar razones' },
      despues: { lealtad: { noemi: 1, greta: 1, clara: 1, maidana: -1, robles: -1 }, por: 'El capitán prometió hablar del planeta en la mesa' }
    },
    antena: {
      juntos: { lealtad: { noemi: 1, clara: 1, ibarra: 1 }, por: 'El capitán aceptó ir a revisar la antena' },
      suelta: { lealtad: { nico: -1, noemi: -1 }, por: 'El capitán dejó que {contra} fuera sin cable' },
      no: { lealtad: { ibarra: -1, clara: -1, noemi: -1 }, por: 'El capitán no dejó revisar la antena' }
    }
  },
  // Ver los cuerpos de los que se llevó la racha, a la deriva.
  bodies: { lealtad: -1 },

  // La tripulación con que se juega este capítulo si no se viene de los anteriores: sube a
  // estos niveles.
  veterans: { quiroga: 6, ibarra: 6, noemi: 5, greta: 5, maidana: 6, nico: 7, dante: 5, clara: 5, robles: 5 },

  pantry: { cajas: 4 },
  relief: { id: 'nico', cls: 'relevo' },
  stand: { de: 'clara', id: 'vera', cls: 'radista', name: 'Vera', look: 'vera', x: 11, y: 17 },
  adrenaline: { sin: 'noemi' },

  units: [
    { id: 'quiroga', cls: 'capitan', team: 'player', name: 'Quiroga', x: 12, y: 14, look: 'quiroga' },
    { id: 'ibarra', cls: 'segundo', team: 'player', name: 'Ibarra', x: 12, y: 15, look: 'ibarra' },
    { id: 'maidana', cls: 'artillero', team: 'player', name: 'Maidana', x: 13, y: 15, look: 'maidana' },
    { id: 'noemi', cls: 'medica', team: 'player', name: 'Noemí', x: 10, y: 16, look: 'noemi' },
    { id: 'greta', cls: 'ingeniera', team: 'player', name: 'Greta', x: 10, y: 15, look: 'greta' },
    { id: 'nico', cls: 'grumete', team: 'player', name: 'Nico', x: 9, y: 16, look: 'nico' },
    { id: 'robles', cls: 'teniente', team: 'player', name: 'Robles', x: 13, y: 16, look: 'robles', despierto: true, protocolo: true },
    { id: 'dante', cls: 'infante', team: 'player', name: 'Dante', x: 12, y: 16, look: 'dante', despierto: true, protocolo: true },
    { id: 'clara', cls: 'operadora', team: 'player', name: 'Clara', x: 11, y: 16, look: 'clara', despierto: true, protocolo: true },
    // la avanzada, que llegó antes que nadie
    { cls: 'cortador', team: 'enemy', x: 9, y: 8, ai: 'hunt' },
    { cls: 'cortador', team: 'enemy', x: 15, y: 9, ai: 'hunt' },
    { cls: 'mosquito', team: 'enemy', x: 6, y: 9, ai: 'hunt', muchos: true },
    { cls: 'perforador', team: 'enemy', x: 13, y: 5, ai: 'lair', leash: 5 },
    { cls: 'cortador', team: 'enemy', x: 10, y: 5, ai: 'lair', leash: 5 },
    { cls: 'cortador', team: 'enemy', x: 20, y: 7, ai: 'lair', leash: 5 },
    { cls: 'mosquito', team: 'enemy', x: 18, y: 7, ai: 'lair', leash: 6, muchos: true }
  ]
};
