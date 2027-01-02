// Mapa del capítulo 6 de la campaña de la nave: afuera, sobre el casco. La leyenda de las
// casillas está en src/data/terrain.js (grupo «Nave»; las de aquí van con los signos y las
// vocales con tilde que quedaban libres).
//
// No se parece a los anteriores: no hay ni una pared. Es una isla de chapa en medio del
// vacío, y lo que se decide es quién va atado con quién y quién se queda sujetando. Arriba
// está la popa; abajo, la esclusa por donde se sale y se vuelve a entrar. El enjambre sube por
// todo el borde. En la chapa se ven las marcas de los capítulos anteriores: la zanja que dejó
// el perforador mayor cruza la nave desde la banda de babor hasta el hueco por donde cayó en
// la sala de agricultura. En la zanja nadie sale volando, y ninguna grieta queda a menos de
// seis casillas de ella.
//
//     /  el vacío: quien va a parar ahí sale despedido
//     _  el casco                   -  la zanja que dejó el perforador mayor: sujeta
//     (  )  una grieta, abierta o soldada (la que se abre después también está marcada aquí)
//     á  la esclusa                 é  lo que sobresale del casco (toberas, depósitos)
//     í  un hueco: la sala de agricultura, abierta al vacío, y las salas que se perdieron
//     ó  la antena de popa

export default {
  rows: [
    '//////////////////////////////',
    '/////é//////////////////é/////',
    '////ééé____///__é____//ééé////',
    '///______________________ó////',
    '///_______________________////',
    '//______(______é___________///',
    '//__________________________//',
    '///___é__________________(__//',
    '///_________________é_______//',
    '//__________________________//',
    '/___________________________//',
    '/____------------_____é_____//',
    '/__-----_____------------/////',
    '/__íí______________------/////',
    '/_íííí_____é_____________/////',
    '/_íííííí___________________///',
    '/_ííííí___________é_________//',
    '//__íí______________________//',
    '//_________________________///',
    '///____é_____________(_____///',
    '/////_____________é_____//////',
    '///////______ááá______////////',
    '//////////___ééé____//////////',
    '//////////////////////////////'
  ],
  // Las tres grietas: need soldaduras cada una, las haga quien las haga. Al salir hay
  // dos; la que tiene tras no está todavía, y se abre al cerrar la de esa casilla. Es la que
  // queda junto a la antena, para que se llegue ahí al final, cuando toca revisarla.
  breaches: [
    { x: 21, y: 19, need: 4 }, { x: 8, y: 5, need: 4 }, { x: 25, y: 7, need: 4, tras: [8, 5] }
  ],

  // El cable que lleva cada pareja da largo casillas, contadas en pasos: ninguno de los dos se
  // aleja más que eso del otro, y un golpe se frena donde el cable se pone tirante. Quien sale
  // despedido no se pierde mientras el otro siga con los pies en la nave. fijo: quienes van
  // siempre juntos (el capitán, y el primero de contra que esté vivo). Si son impares, uno va
  // sin cable.
  cable: { largo: 7, fijo: 'quiroga', contra: ['ibarra', 'clara', 'noemi', 'dante', 'greta', 'nico', 'robles', 'amparo', 'maidana', 'vera'] },

  // Afuera no hay peso: todo golpe que entra manda n casillas más allá a quien lo recibe, a los
  // de un bando y a los del otro; los de fuerte, más. No empuja a los de salvo ni a quien esté
  // en la zanja. flojo: por cuánto se divide el daño del enjambre: aquí el peligro es salir
  // despedido.
  push: { n: 4, fuerte: { cortador: 6 }, salvo: ['perforador'], flojo: 2 },

  // La avanzada que ya anda por el casco: todos salen a buscar a la tripulación, y siempre son
  // los mismos. Al final de cada turno, por cada uno que cayó sube otro, de los de cls por
  // orden, por alguno de los bordes que más lejos le queden a la tripulación. No hay cuenta de
  // turnos: quien se toma su tiempo no paga nada por eso. nivel: con qué nivel llegan, los
  // primeros y los últimos. sala: cuántos más hay por cada sala que se perdió. final: cuántos más desde que se cierra la última grieta: hay que volver con todos
  // encima.
  waves: {
    nivel: 6, sala: 1, final: 0,
    cls: ['perforador', 'cortador', 'mosquito', 'roedor', 'perforador', 'cortador', 'roedor', 'mosquito', 'perforador', 'cortador', 'roedor', 'perforador'],
    bordes: [
      [6, 3], [24, 4], [3, 9], [26, 15], [15, 2], [27, 9], [1, 11], [22, 20], [20, 2], [2, 17],
      [26, 18], [3, 5], [27, 11], [4, 19], [24, 14], [8, 20], [26, 6], [1, 14], [18, 21], [11, 21]
    ]
  },
  // Las salas que se perdieron son un hueco más en el casco, y por ahí también suben.
  nests: [
    { sala: 'nave1', tiles: [[12, 3], [13, 3], [12, 4], [13, 4], [14, 4]], boca: [13, 5] },
    { sala: 'nave2', tiles: [[20, 14], [21, 14], [20, 15], [21, 15], [19, 15]], boca: [19, 14] },
    { sala: 'tunel', tiles: [[17, 7], [18, 7], [17, 8], [18, 8]], boca: [16, 8] },
    { sala: 'cosecha', boca: [8, 15], siempre: true }
  ],
  // Con crew o menos de los nuestros no vienen los del final. Cuántos hay depende de cuántos
  // salen: ver con, en las unidades.
  few: { crew: 6 },

  // La espuma de sellado de la operadora: también sella, y también levanta paredes, que aquí
  // sirven además para que nadie salga despedido. Sin nadie que suelde, sea desde el principio o
  // porque cayeron afuera, todos echan la espuma de su traje: entre todos hay para lo que falta
  // cerrar y sobran más.
  foam: { cargas: 6, sobran: 3, largo: 3, dura: 3 },
  spray: { alcance: 3, quien: ['noemi', 'amparo', 'nico', 'dante', 'greta', 'quiroga', 'maidana', 'robles', 'ibarra'] },

  // Quien sale solo no tiene a quién atarse, y lo que hace es armar un robot con partes del carro:
  // anda poco, el enjambre no le hace caso y, con quien salió despedido a alcance casillas o
  // menos, le lanza el cable y lo trae. turnos: cuántos de la tripulación se aguanta flotando,
  // contando desde que vuelve a tocarle. mochila: las cargas de espuma que lleva puestas quien
  // sale (y hasta cuántas las recarga al lado del robot); repuesto: las que carga el robot.
  robot: { x: 13, y: 18, alcance: 6, turnos: 2, mochila: 6, repuesto: 12 },

  // La antena de popa, encendida sin que nadie la haya encendido. harto: con esa lealtad o
  // menos, y un capitán sin prestigio, quien le discute se suelta del cable sin esperar respuesta.
  antena: { x: 25, y: 3, harto: -2 },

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
      no: { lealtad: { ibarra: -1, clara: -1, noemi: -1 }, por: 'El capitán no quiso revisar la antena, y {contra} se soltó de su cable' },
      harto: { lealtad: { nico: -1, noemi: -1 }, por: '{contra} se soltó del cable del capitán sin esperar respuesta' }
    }
  },
  // Ver los cuerpos de los que se llevó la racha, a la deriva.
  bodies: { lealtad: -1 },

  // La tripulación con que se juega este capítulo si no se viene de los anteriores: sube a
  // estos niveles.
  veterans: { quiroga: 6, ibarra: 6, noemi: 5, amparo: 5, greta: 5, maidana: 6, nico: 7, dante: 5, clara: 5, robles: 5 },

  pantry: { cajas: 4 },
  relief: { id: 'nico', cls: 'relevo' },
  stand: { de: 'clara', id: 'vera', cls: 'radista', name: 'Vera', look: 'veraCasco', x: 14, y: 20 },
  adrenaline: { sin: 'noemi' },

  units: [
    { id: 'quiroga', cls: 'capitan', team: 'player', name: 'Quiroga', x: 14, y: 17, look: 'quiroga' },
    { id: 'ibarra', cls: 'segundo', team: 'player', name: 'Ibarra', x: 15, y: 17, look: 'ibarra' },
    { id: 'maidana', cls: 'artillero', team: 'player', name: 'Maidana', x: 16, y: 18, look: 'maidana' },
    { id: 'noemi', cls: 'medica', team: 'player', name: 'Noemí', x: 13, y: 19, look: 'noemi' },
    { id: 'amparo', cls: 'socorrista', team: 'player', name: 'Amparo', x: 12, y: 19, look: 'amparo', despierto: true },
    { id: 'greta', cls: 'ingeniera', team: 'player', name: 'Greta', x: 15, y: 19, look: 'greta' },
    { id: 'nico', cls: 'grumete', team: 'player', name: 'Nico', x: 16, y: 19, look: 'nico' },
    { id: 'robles', cls: 'teniente', team: 'player', name: 'Robles', x: 12, y: 18, look: 'robles', despierto: true, protocolo: true },
    { id: 'dante', cls: 'infante', team: 'player', name: 'Dante', x: 17, y: 19, look: 'dante', despierto: true, protocolo: true },
    { id: 'clara', cls: 'operadora', team: 'player', name: 'Clara', x: 14, y: 18, look: 'clara', despierto: true, protocolo: true },
    // la avanzada, que llegó antes que nadie. con: está solo si salen tantos de los nuestros, o más
    { cls: 'cortador', team: 'enemy', x: 17, y: 13, ai: 'hunt' },
    { cls: 'cortador', team: 'enemy', x: 21, y: 17, ai: 'hunt', con: 7 },
    { cls: 'perforador', team: 'enemy', x: 13, y: 12, ai: 'hunt', con: 4 },
    { cls: 'cortador', team: 'enemy', x: 10, y: 22, ai: 'hunt', con: 7 },
    { cls: 'perforador', team: 'enemy', x: 7, y: 17, ai: 'hunt', con: 4 },
    { cls: 'roedor', team: 'enemy', x: 10, y: 14, ai: 'hunt' },
    { cls: 'perforador', team: 'enemy', x: 21, y: 21, ai: 'hunt', con: 7 },
    { cls: 'mosquito', team: 'enemy', x: 7, y: 21, ai: 'hunt', con: 4 },
    { cls: 'roedor', team: 'enemy', x: 13, y: 8, ai: 'hunt', con: 7 },
    { cls: 'cortador', team: 'enemy', x: 17, y: 9, ai: 'hunt', con: 4 },
    { cls: 'mosquito', team: 'enemy', x: 11, y: 10, ai: 'hunt' },
    { cls: 'perforador', team: 'enemy', x: 26, y: 19, ai: 'hunt', con: 7 },
    { cls: 'perforador', team: 'enemy', x: 3, y: 19, ai: 'hunt', con: 4 },
    { cls: 'cortador', team: 'enemy', x: 8, y: 12, ai: 'hunt', con: 7 },
    { cls: 'roedor', team: 'enemy', x: 20, y: 11, ai: 'hunt', con: 4 },
    { cls: 'perforador', team: 'enemy', x: 16, y: 5, ai: 'hunt' },
    { cls: 'perforador', team: 'enemy', x: 26, y: 15, ai: 'hunt', con: 7 },
    { cls: 'perforador', team: 'enemy', x: 5, y: 13, ai: 'hunt', con: 4 },
    { cls: 'mosquito', team: 'enemy', x: 24, y: 12, ai: 'hunt', con: 7 },
    { cls: 'mosquito', team: 'enemy', x: 1, y: 16, ai: 'hunt', con: 4 },
    { cls: 'roedor', team: 'enemy', x: 14, y: 2, ai: 'hunt' },
    { cls: 'perforador', team: 'enemy', x: 20, y: 6, ai: 'hunt', con: 7 },
    { cls: 'perforador', team: 'enemy', x: 8, y: 7, ai: 'hunt', con: 4 },
    { cls: 'perforador', team: 'enemy', x: 11, y: 4, ai: 'hunt', con: 7 },
    { cls: 'cortador', team: 'enemy', x: 1, y: 13, ai: 'hunt', con: 4 },
    { cls: 'cortador', team: 'enemy', x: 4, y: 10, ai: 'hunt' },
    { cls: 'roedor', team: 'enemy', x: 23, y: 8, ai: 'hunt', con: 7 },
    { cls: 'cortador', team: 'enemy', x: 19, y: 2, ai: 'hunt', con: 4 },
    { cls: 'perforador', team: 'enemy', x: 27, y: 10, ai: 'hunt', con: 7 },
    { cls: 'roedor', team: 'enemy', x: 1, y: 10, ai: 'hunt', con: 4 },
    { cls: 'mosquito', team: 'enemy', x: 5, y: 5, ai: 'hunt' },
    { cls: 'mosquito', team: 'enemy', x: 7, y: 2, ai: 'hunt', con: 7 },
    { cls: 'roedor', team: 'enemy', x: 23, y: 3, ai: 'hunt', con: 4 },
    { cls: 'cortador', team: 'enemy', x: 27, y: 6, ai: 'hunt', con: 7 },
    { cls: 'mosquito', team: 'enemy', x: 2, y: 6, ai: 'hunt', con: 4 }
  ]
};
