// Campaña de la nave, capítulo 3: La última cosecha. El mapa (casillas, canteros, lo que
// hace el perforador y unidades) está en cosecha.map.js. La tripulación habla en español
// neutro.
//
// kind: 'cosecha' elige las reglas del capítulo (ver «la cosecha» en
// godot/src/core/game.gd): ocho canteros que la plaga va tomando, cajas de comida que hay
// que llevar a la antesala y, a mitad del nivel, un perforador que no se puede matar y que
// arrasa con todo. Es el punto de no retorno de la campaña: desde acá ya no se produce
// comida, y la que se salvó es toda la que hay (ver «la despensa»).
//
// Es también donde Ibarra pregunta por primera vez. No desconfía todavía: lleva la cuenta
// de las alarmas y no le cierra. El capitán no contesta.
//
// Las escenas se escriben como en nave2.js (who, si, at, fx, elige), con esto de más:
//   fx      temblor          algo golpea el casco
//           marca            se marca por dónde va a cruzar y dónde va a caer el árbol
//   voices  quien habla sin estar en el tablero como pieza que se mueve: Vera, la agrónoma.
//           No pelea, no puede caer y no cuenta en el legado
//   si      comida:n         cuántas cajas de comida hay a salvo (comida_min:n, al menos n)
//           quedaron         alguien no llegó a la antesala y murió adentro
//           quemados         se quemó algún cantero
//   at      un cantero, por su id; 'arbol', el árbol (o el hoyo que dejó)
//   En el texto: {comida} ("Tres cajas")

import map from './cosecha.map.js';

const MANDO = ['quiroga', 'ibarra', 'maidana', 'robles', 'noemi', 'greta', 'clara', 'dante', 'nico', 'amparo'];
const RESTO = ['ibarra', 'maidana', 'robles', 'noemi', 'greta', 'clara', 'dante', 'nico', 'amparo'];
const JOVENES = ['nico', 'dante', 'clara', 'robles', 'noemi', 'greta'];
const OTROS = ['nico', 'dante', 'clara', 'greta', 'amparo', 'noemi', 'robles', 'maidana', 'ibarra'];     // RESTO, al revés: quien pregunta, que nunca es quien responde

export const cosecha = {
  id: 'cosecha',
  number: 3,
  campaign: 'Cimbel',
  title: 'La última cosecha',
  place: 'Sala de agricultura',
  kind: 'cosecha',
  fallPerTurn: 0,
  npcNeeded: 0,
  voices: {
    vera: { name: 'Vera', look: 'vera', x: 7, y: 16 }
  },
  script: {
    // Antes del nivel. La cuenta de Ibarra y el silencio del capitán; los corta la alarma.
    intro: [
      { fx: 'telon', lugar: 'Puente de mando' },
      { text: 'Puente de mando. Dos días después.' },

      // con el capitán: la pregunta queda sin respuesta
      { who: 'ibarra', si: ['con:quiroga'], text: 'Capitán, repasé el registro de alarmas. En todo el viaje, el enjambre tocó el casco cuatro veces. Desde el abordaje de la sala trasera, nueve.' },
      { who: ['greta', 'noemi', 'robles', 'clara', 'maidana', 'dante', 'nico'], si: ['con:quiroga', 'sin:ibarra'], text: 'Capitán, alguien tenía que llevar la cuenta de las alarmas, y la llevé yo. En todo el viaje, el enjambre tocó el casco cuatro veces. Desde el abordaje de la sala trasera, nueve.' },
      { who: 'quiroga', si: ['!solo'], text: 'Sé contar.' },
      { who: 'ibarra', si: ['con:quiroga'], text: 'Entonces habrá visto que cada vez son más seguidas. Un enjambre persigue, se cansa y busca otra cosa. Este no se cansa. Se apura.' },
      { who: ['greta', 'noemi', 'robles', 'clara', 'maidana', 'dante', 'nico'], si: ['con:quiroga', 'sin:ibarra'], text: 'Cada vez son más seguidas. Un enjambre persigue, se cansa y busca otra cosa. Este no se cansa. Se apura.' },
      { who: 'quiroga', si: ['!solo'], text: 'Anótelo en la bitácora.' },
      { who: 'ibarra', si: ['con:quiroga'], text: 'Ya está anotado. Le estoy preguntando por qué.' },
      { si: ['con:quiroga', '!solo'], text: 'El capitán mira la pantalla apagada de la radio. No contesta.' },

      // el capitán, solo: nadie se lo pregunta, y lo que calla queda escrito
      { who: 'quiroga', si: ['solo'], text: 'Bitácora. En todo el viaje, el enjambre tocó el casco cuatro veces. Desde el abordaje de la sala trasera, nueve. Cada vez son más seguidas.' },
      { si: ['con:quiroga', 'solo'], text: 'Al margen anota una palabra, la misma que escribió las otras veces. «Previsto».' },

      // sin el capitán: la bitácora dice menos de lo que debería
      { who: RESTO, si: ['sin:quiroga'], text: 'Repasé la bitácora del capitán. En todo el viaje, el enjambre tocó el casco cuatro veces. Desde el abordaje de la sala trasera, van nueve. Y cada vez más seguidas.' },
      { who: OTROS, si: ['sin:quiroga', '!solo'], text: '¿Dice por qué?' },
      { who: RESTO, si: ['sin:quiroga'], text: 'Al margen de cada una de esas cuatro, el capitán escribió la misma palabra. «Previsto».' },

      // las cuentas que Greta prometió en la sala de popa
      { who: 'greta', si: ['con:ibarra'], text: 'Y yo terminé las cuentas que le prometí, Ibarra. A este ritmo, el casco aguanta cuatro semanas. Y faltan once.' },
      { who: 'greta', si: ['sin:ibarra'], text: 'Terminé las cuentas. A este ritmo, el casco aguanta cuatro semanas. Y faltan once.' },

      // la alarma
      { text: 'Tres tonos largos. Es una de las alarmas principales, y nadie a bordo la había oído nunca.', sound: 'alarma' },
      { who: 'vera', text: 'Puente, habla Vera, de agricultura. Tengo plaga en los cultivos. Y esta camina.' },
      { who: 'nico', text: '¿Vera está despierta? Creí que dormía con los demás.' },
      { who: ['noemi', 'greta', 'maidana', 'ibarra', 'quiroga'], si: ['con:nico'], text: 'Nunca durmió. Alguien tiene que cuidar lo que comemos. Desde el abordaje no sale de esa sala: cerró la compuerta por dentro y se quedó con sus plantas.' },
      { who: ['clara', 'dante', 'robles', 'amparo'], si: ['sin:nico'], text: '¿Quién es Vera?' },
      { who: ['noemi', 'greta', 'maidana', 'ibarra', 'quiroga'], si: ['sin:nico', '!solo'], text: 'La agrónoma. Desde el abordaje no sale de esa sala: cerró la compuerta por dentro y se quedó con sus plantas.' },
      // si no queda ninguno de los que la conocen despierta, se presenta ella
      { who: 'vera', si: ['sin:noemi', 'sin:greta', 'sin:maidana', 'sin:ibarra', 'sin:quiroga'], text: 'La agrónoma. Nunca dormí: alguien tiene que cuidar lo que se come en esta nave. Desde el abordaje no salgo de mi sala. Cerré la compuerta por dentro y me quedé con mis plantas.' },
      { who: 'maidana', text: '¿Una alarma principal por unas lechugas?' },
      { who: 'vera', si: ['con:maidana'], text: 'Por lo que usted come, artillero. Y por la mitad de lo que respira.' },
      { who: 'quiroga', si: ['!solo'], text: 'Agricultura es prioridad. Vamos todos.' },
      { who: RESTO, si: ['sin:quiroga', '!solo'], text: 'Sin esa sala no llega nadie. Vamos todos.' },
      { who: MANDO, si: ['solo'], text: 'Sin esa sala no se llega a ninguna parte. Voy hacia allí, Vera. Soy el único refuerzo que hay.' },
      { who: 'ibarra', si: ['con:quiroga'], text: 'No terminamos de hablar, capitán.' },
      { who: 'quiroga', si: ['con:ibarra'], text: 'No. No terminamos.' },

      // la sala
      { fx: 'mapa', at: 'arbol', text: 'Sala de agricultura. Aquí siempre es mediodía. En el centro crece un árbol más viejo que la nave.' },
      { who: ['dante', 'nico', 'clara', 'robles', 'noemi'], at: 'arbol', text: 'Es enorme.' },
      { who: 'vera', at: 'arbol', text: 'Lo plantaron primero. Después armaron la nave alrededor.' },
      { who: 'vera', at: 'maiz', text: 'El maíz y los frijoles ya no se salvan: de ahí nacen. Los más chicos buscan el cantero sano que tengan más cerca, se meten y muerden. Si nadie los saca, al turno siguiente ese cantero también está infestado.' },
      { who: 'vera', at: 'trigo', text: 'Con cada cantero hay que elegir. Defenderlo: con alguien parado adentro, la plaga no prende. Cosecharlo: da comida, pero queda vacío. Y si ya está infestado, quemarlo.' },
      { who: 'greta', text: 'Quemar es lo mío.' },
      { who: 'vera', at: 'maiz', text: 'Hoy es lo de todos. Tomen una bengala cada uno y enciéndanlo desde afuera. El fuego no distingue: si hay alguien sobre el cantero, también se quema.', si: ['con:greta', '!solo'] },
      { who: 'vera', at: 'maiz', text: 'Tomen una bengala cada uno y enciéndanlo desde afuera. El fuego no distingue: si hay alguien sobre el cantero, también se quema.', si: ['sin:greta', '!solo'] },
      { who: 'vera', at: 'maiz', text: 'Tome una bengala y enciéndalo desde afuera. El fuego no distingue: si hay alguien sobre el cantero, también se quema.', si: ['solo'] },
      { who: 'vera', at: 'calabazas', text: 'Lo que está maduro rinde el doble. El trigo ya está. Al resto le faltan unos turnos: cuanto más aguanten, más comida hay.' },
      { who: 'vera', at: [11, 15], text: 'No sé pelear, y no voy a fingir que sé. Me quedo en la antesala, mirando los canteros. El enjambre no cruza el arco: cada caja que llegue hasta aquí está a salvo.' },
      { who: 'maidana', si: ['!solo'], text: 'Quien lleva una caja no pelea. Que nadie camine solo.' },
      { who: 'maidana', si: ['solo'], text: 'Quien lleva una caja no pelea. Y hoy no hay quien me cubra.' }
    ],

    // Al empezar el turno en que avisa el perforador.
    temblor: [
      { fx: 'temblor', at: [11, 3], text: 'El piso tiembla. Al fondo de la sala, del otro lado del casco, suena algo grande.' },
      { who: 'greta', text: 'Eso no viene de adentro. Y sea lo que sea, va a atravesar el casco.' },
      { who: JOVENES, si: ['sin:greta'], text: '¿Qué fue eso? Vino de afuera. Suena como si fuera a atravesar el casco.' },
      { who: 'vera', at: 'arbol', text: 'Las raíces se están moviendo. Lo que se pueda cosechar, que se coseche.' }
    ],
    // Lo mismo, cuando se adelanta porque ya no queda nada en pie que cuidar.
    temblorTemprano: [
      { fx: 'temblor', at: [11, 3], text: 'El piso tiembla. Al fondo de la sala, del otro lado del casco, suena algo grande.' },
      { who: 'vera', at: 'arbol', text: 'Las raíces se están moviendo. Algo va a atravesar el casco.' }
    ],

    // Al empezar el turno en que rompe el casco.
    coloso: [
      { at: [11, 2], text: 'El casco se abre como si fuera papel. Lo que entra por ahí tarda en terminar de entrar.' },
      { who: 'nico', text: 'Es… es un perforador.' },
      { who: 'maidana', si: ['con:nico'], text: 'Los que matamos eran crías.' },
      { who: 'maidana', si: ['sin:nico'], text: 'Un perforador. Los que matamos eran crías.' },
      { who: MANDO, si: ['sin:nico', 'sin:maidana'], text: 'Un perforador. Los que matamos eran crías.' },
      { who: ['robles', 'ibarra', 'quiroga', 'noemi'], si: ['!solo'], text: '¡Fuego!' },
      { at: [11, 2], text: 'Todo le rebota. Ni siquiera gira la cabeza.' },
      { who: 'vera', at: 'arbol', fx: 'marca', text: 'Va hacia el árbol. Si lo golpea desde ahí, cae para el lado de las papas. ¡Fuera del medio!' },
      { who: MANDO, si: ['solo'], text: 'Eso no se pelea. Lo que falte cosechar, ahora o nunca.' },
      { who: 'quiroga', si: ['!solo'], text: 'Eso no se pelea. Despejen el centro. Lo que falte cosechar, ahora o nunca.' },
      { who: RESTO, si: ['sin:quiroga', '!solo'], text: 'Eso no se pelea. ¡Despejen el centro! Lo que falte cosechar, ahora o nunca.' }
    ],

    // Ya cruzó la sala: el árbol está caído.
    caida: [
      { at: 'arbol', text: 'El árbol tarda en caer. Después no se oye nada.' },
      { who: 'vera', text: 'No…' },
      { who: 'vera', text: 'Cortó el riego y rajó el casco. No queda nada que cosechar.' },
      { who: 'greta', text: 'La sala pierde aire. La compuerta se cierra sola en cuatro turnos, y no va a esperar a nadie.' },
      { who: 'vera', si: ['sin:greta'], text: 'La sala pierde aire. La compuerta se cierra sola en cuatro turnos, y desde aquí no puedo frenarla.' },
      { who: 'vera', si: ['solo'], text: 'Del arco para adentro, con lo que pueda cargar. Aquí espero.' },
      { who: 'quiroga', si: ['!solo'], text: 'Todos a la antesala, del arco para adentro. Con lo que puedan cargar.' },
      { who: RESTO, si: ['sin:quiroga', '!solo'], text: 'Todos a la antesala, del arco para adentro. Con lo que puedan cargar.' }
    ],

    // Con la compuerta cerrada, de retrato a retrato.
    final: [
      { fx: 'telon', lugar: 'Antesala de agricultura' },
      { text: 'La compuerta se cierra. Del otro lado sale el último aire.' },
      { who: ['noemi', 'ibarra', 'robles', 'greta', 'clara', 'dante', 'nico', 'maidana', 'quiroga'], si: ['quedaron'], text: 'Faltan los que quedaron adentro. Todavía golpeaban la puerta.' },
      { who: 'amparo', si: ['quedaron'], text: 'Tenía las vendas en la mano. Del otro lado de la puerta no sirven de nada.' },

      // la cuenta
      { who: 'vera', si: ['comida:0'], text: 'No salió ni una caja. Lo que haya en los bolsillos es todo lo que hay.' },
      { who: 'vera', si: ['comida_min:1', '!comida_min:4'], text: '{comida}. No alcanza para todos los días. Habrá que elegir cuáles.' },
      { who: 'vera', si: ['comida_min:4', '!comida_min:7'], text: '{comida}. Con cuidado, alcanza para un tiempo. Con hambre, para un poco más.' },
      { who: 'vera', si: ['comida_min:7'], text: '{comida}. Es más de lo que esperaba. Y es menos de lo que hace falta.' },
      { who: ['noemi', 'greta', 'ibarra', 'robles', 'clara', 'dante', 'nico', 'maidana', 'amparo', 'quiroga'], text: '¿Y después?' },
      { who: 'vera', text: 'Después no hay. En esta nave ya no crece nada. La reparto yo, antes de cada salida. No sé pelear, pero sé hacer que alcance.' },

      // si murió la operadora de radio, Vera toma su puesto (stand, en el mapa)
      { who: 'vera', si: ['murio:clara'], text: 'Y otra cosa. El proyector de la operadora sigue en su estuche, y nadie lo mira de frente. Puedo llevarlo yo.' },
      { who: ['quiroga', 'maidana', 'ibarra', 'noemi', 'greta', 'dante', 'nico', 'robles', 'amparo'], si: ['murio:clara'], text: 'Acaba de decir que no sabe pelear.' },
      { who: 'vera', si: ['murio:clara'], text: 'Y no sé. Pero llevo años calibrando lámparas. Un proyector es una lámpara con peor carácter.' },
      { si: ['murio:clara'], text: 'Vera se cuelga el proyector. La correa todavía tiene la medida de otra persona.' },

      // no vinieron por la comida
      { who: 'vera', text: 'Hay algo que no entiendo. Los chicos mordían. Pero ese… cruzó el trigo sin probarlo.' },
      { who: ['dante', 'nico', 'clara', 'robles', 'maidana', 'noemi', 'greta'], si: ['!solo'], text: 'Nos tuvo delante. Nos hizo a un lado y siguió de largo.' },
      { who: ['dante', 'nico', 'clara', 'robles', 'maidana', 'noemi', 'greta'], si: ['solo'], text: 'Me tuvo delante. Me hizo a un lado y siguió de largo.' },
      { who: 'greta', si: ['con:ibarra'], text: 'Siguió hacia abajo.' },
      { who: 'greta', si: ['sin:ibarra'], text: 'Siguió hacia abajo. Debajo de esto está la bodega.' },
      { who: 'ibarra', si: ['con:greta'], text: 'Debajo de esto está la bodega.' },
      { who: 'ibarra', si: ['sin:greta'], text: 'Siguió hacia abajo. Debajo de esto está la bodega.' },
      { who: ['robles', 'clara', 'noemi', 'maidana', 'dante', 'nico', 'amparo'], si: ['sin:ibarra', 'sin:greta'], text: 'Siguió hacia abajo. Debajo de esto está la bodega.' },
      { si: ['con:quiroga', '!solo'], text: 'Todos miran al capitán. El capitán mira el hoyo.' },
      { who: 'vera', si: ['con:quiroga', 'solo'], text: 'Siguió hacia abajo. ¿Qué hay debajo de mi sala, capitán?' },
      { si: ['con:quiroga', 'solo'], text: 'El capitán mira el hoyo. Tarda en contestar.' },
      { who: 'quiroga', si: ['solo'], text: 'La bodega.' },

      // la rama
      { who: 'vera', text: 'Del árbol salvé una rama. Con una bandeja, agua y una lámpara, prende. Pero es una sola, y hay que decidir para qué.' },
      { elige: 'rama', titulo: '¿Qué hace Vera con la rama?',
        nota: 'Se decide una sola vez y vale para el resto de la campaña.',
        opciones: [
          { v: 'comida', name: 'Que dé fruto', text: 'La bandeja da de comer. Antes de cada capítulo, la despensa suma una caja.', marca: true },
          { v: 'medicina', name: 'Que dé medicina', text: 'Con la corteza se prepara un estimulante. En cada capítulo, cada tripulante lleva una dosis de adrenalina.' },
          { v: 'aire', name: 'Que dé aire', text: 'Las hojas van al sistema de ventilación. En los dos primeros turnos de cada capítulo, todos se mueven una casilla más.' }
        ] },
      { who: 'vera', si: ['dec:rama=comida'], text: 'Fruta, entonces. Una por semana, si nadie la mira demasiado.' },
      { who: 'vera', si: ['dec:rama=medicina'], text: 'Medicina, entonces. Sabe horrible. Funciona.' },
      { who: 'vera', si: ['dec:rama=aire'], text: 'Aire, entonces. Se va a notar la diferencia al correr.' },

      // y la pregunta sigue en pie
      { who: 'ibarra', si: ['con:quiroga'], text: 'Capitán. Sigo esperando la respuesta.' },
      { who: 'quiroga', si: ['con:ibarra'], text: 'Que alguien selle esa puerta.' }
    ]
  },
  ...map
};
