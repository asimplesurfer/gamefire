// Campaña de la nave, capítulo 2: Deshielo. El mapa (casillas, unidades, conductos y
// cápsulas) está en nave2.map.js. La tripulación habla en español neutro.
//
// kind: 'deshielo' elige las reglas del capítulo (ver godot/src/core/game.gd): dos
// cápsulas en deshielo que hay que cuidar ocho turnos, roedores que van derecho a ellas,
// conductos que se pueden soldar y, al terminar el deshielo, la tropa que sale a pelear.
//
// Las escenas. Cualquiera puede haber caído antes, así que cada línea se dice sola:
//   who   quién habla: un id, o una lista de candidatos (habla el primero que esté en la
//         sala). Sin who es una acotación. Si no queda quién la diga, la línea se saltea.
//   si    condiciones, todas juntas; con ! adelante, lo contrario:
//           perdida          la sala de popa se perdió
//           bajas            cayó alguien antes de este capítulo (una_baja, varias_bajas)
//           desprestigio     el capitán ya perdió prestigio ante la tripulación
//           con:id, sin:id   ese tripulante está, o no, en la sala
//           relevo           Nico lleva el soplete
//   at    adónde mira la cámara mientras se dice: el id de una pieza (las cápsulas son
//         capsula1 y capsula2) o 'registro'. Sin at, mira a quien habla.
//   En el texto: {salieron} cuántos salieron de popa ("Salimos cinco"; si quedó uno solo,
//   "Salí yo"), {caidos} quiénes no, {quedaron} "se quedó" o "se quedaron".

import map from './nave2.map.js';

const TODOS = ['quiroga', 'ibarra', 'maidana', 'noemi', 'greta', 'nico'];
const MANDO = ['quiroga', 'ibarra', 'maidana', 'noemi', 'greta', 'nico'];     // quien manda: el primero que quede
const RESTO = ['ibarra', 'maidana', 'noemi', 'greta', 'nico'];

export const nave2 = {
  id: 'nave2',
  number: 2,
  campaign: 'Cimbel',
  title: 'Deshielo',
  place: 'Sala de relevo',
  kind: 'deshielo',
  fallPerTurn: 0,
  npcNeeded: 0,
  script: {
    // Antes del nivel. Primero el recuento, todavía en el pasillo de popa; después, frente
    // a la puerta de la sala de relevo.
    intro: [
      { text: 'Pasillo de popa, minutos después.' },
      { who: 'noemi', si: ['!bajas'], text: 'Entramos seis y salimos seis. Hoy no pido más.' },
      { who: ['noemi', 'ibarra', 'maidana', 'greta', 'nico', 'quiroga'], si: ['bajas'], text: 'Entramos seis. {salieron}. {caidos} {quedaron} ahí adentro.' },
      { who: 'maidana', si: ['una_baja'], text: 'Otro nombre para la lista. Que haya servido de algo.' },
      { who: 'maidana', si: ['varias_bajas'], text: 'Más nombres para la lista. Que hayan servido de algo.' },

      { who: 'greta', si: ['!perdida'], text: 'El casco está cerrado. Las soldaduras son feas, pero aguantan.' },
      { who: 'nico', si: ['!perdida', 'sin:greta', 'relevo'], text: 'El casco está cerrado, creo. Hice lo que le vi hacer a Greta.' },
      { who: 'maidana', si: ['!perdida', '!bajas'], text: 'Aguantan porque nadie soltó su puesto. Que quede anotado.' },
      { who: 'greta', si: ['perdida'], text: 'La sala está perdida. Sellé la puerta por fuera: lo que quedó adentro, adentro se queda.' },
      { who: ['ibarra', 'noemi', 'nico', 'quiroga'], si: ['perdida', 'sin:greta'], text: 'La sala está perdida. La puerta quedó sellada por fuera: lo que quedó adentro, adentro se queda.' },
      { who: 'maidana', si: ['perdida'], text: 'Es la primera sala que cedemos.' },

      // con el capitán
      { who: 'nico', si: ['con:quiroga'], text: 'Capitán… ¿cuánto falta para la colonia?' },
      { who: 'noemi', si: ['con:quiroga', 'sin:nico'], text: 'Capitán, ¿cuánto falta para la colonia? Necesito saber cuánto tiene que durar esta gente.' },
      { who: 'quiroga', text: 'Once semanas. La orden no cambió: la carga llega a destino.' },
      { who: 'ibarra', si: ['con:quiroga'], text: 'Once semanas con eso pegado a la popa. Pidamos ayuda, capitán. Alguien tiene que estar escuchando.' },
      { who: 'quiroga', si: ['con:ibarra'], text: 'La radio de largo alcance no responde desde antes del abordaje. Estamos solos, y solos vamos a llegar.' },
      { who: 'ibarra', si: ['con:quiroga', 'perdida'], text: 'Solos, y con una sala menos.' },
      { si: ['con:quiroga', 'sin:ibarra'], text: 'Nadie le contesta.' },

      // sin el capitán: Ibarra toma el mando
      { who: ['nico', 'noemi', 'greta'], si: ['sin:quiroga'], text: '¿Cuánto falta para la colonia?' },
      { who: 'ibarra', si: ['sin:quiroga'], text: 'Once semanas, según la bitácora del capitán. Probé la radio de largo alcance: no responde nadie.' },
      { who: 'maidana', si: ['sin:quiroga'], text: 'El capitán murió por esa orden. La orden sigue.' },
      { who: 'ibarra', si: ['sin:quiroga'], text: 'De la orden hablaremos después. Primero, los que quedan vivos.' },

      { who: 'greta', text: 'Once semanas, con este casco. Voy a tener que hacer cuentas.' },
      { who: 'ibarra', si: ['con:greta'], text: 'Hágalas. Me gustaría verlas.' },

      { text: 'Suena la alarma de los conductos.', sound: 'alarma' },
      { who: ['greta', 'nico', 'noemi', 'maidana', 'ibarra', 'quiroga'], si: ['!perdida'], text: 'Movimiento en los conductos. Los que se nos escaparon no se quedaron en popa: van hacia la sala de relevo.' },
      { who: ['greta', 'nico', 'noemi', 'maidana', 'ibarra', 'quiroga'], si: ['perdida'], text: 'Movimiento en los conductos. Lo que dejamos en popa no se quedó en popa: va hacia la sala de relevo.' },
      { who: ['noemi', 'nico', 'greta', 'maidana'], text: 'Ahí duermen cinco personas.' },
      { who: MANDO, text: 'Entonces ya se habló bastante. En marcha.' },

      { text: 'Sala de relevo, a oscuras. La tripulación sube a la tarima de deshielo.' },
      { who: 'quiroga', si: ['con:greta'], text: 'Greta, inicie el relevo. Cápsulas uno y dos: la tropa.' },
      { who: 'quiroga', si: ['sin:greta'], text: 'Inicien el relevo. Cápsulas uno y dos: la tropa.' },
      { who: RESTO, si: ['sin:quiroga'], text: 'Hay que iniciar el relevo. Cápsulas uno y dos: la tropa.' },
      { who: ['greta', 'nico', 'noemi', 'maidana', 'ibarra'], at: 'capsula1', text: 'Iniciado. Ocho minutos de deshielo. En esta sala no hay otra luz ni otro calor: van a venir como a una lámpara.' },
      { who: 'ibarra', si: ['con:quiroga'], text: '¿Solo dos? Hay cinco personas ahí adentro, y nos faltan manos.' },
      { who: 'quiroga', si: ['con:ibarra'], text: 'El protocolo despierta de a dos. Primero, quienes saben pelear.' },
      { who: 'noemi', at: 'capsula2', text: 'Si una cápsula se rompe a mitad del ciclo, no hay nada que yo pueda hacer.' },
      { who: 'quiroga', si: ['!desprestigio', 'con:ibarra'], text: 'Entonces no se rompe ninguna. Vienen por las dos puntas: Ibarra, proa. Yo tomo popa. Nadie se aleja de la luz sin avisar.' },
      { who: 'ibarra', si: ['!desprestigio', 'con:quiroga'], text: 'A la orden.' },
      { who: 'ibarra', si: ['desprestigio', 'con:quiroga'], text: 'Entonces no se rompe ninguna. Vienen por las dos puntas: yo tomo proa. Capitán, popa es suya.' },
      { who: 'quiroga', si: ['desprestigio', 'con:ibarra'], text: '…A sus puestos.' },
      { who: 'quiroga', si: ['sin:ibarra'], text: 'Entonces no se rompe ninguna. Vienen por las dos puntas: un grupo a popa y otro a proa. A sus puestos.' },
      { who: RESTO, si: ['sin:quiroga'], text: 'Entonces no se rompe ninguna. Vienen por las dos puntas: un grupo a popa y otro a proa.' }
    ],

    // Al empezar el turno 3, si el registro del piso sigue sin soldar.
    registro: [
      { who: ['greta', 'nico', 'noemi', 'maidana', 'ibarra', 'quiroga'], at: 'registro', text: 'El registro del piso está vibrando. Algo grande empuja desde abajo.' },
      { who: MANDO, si: ['con:greta'], text: '¿Aguanta?' },
      { who: 'greta', text: 'No mucho. Puedo soldarlo, pero son dos pasadas.' },
      { who: 'nico', si: ['sin:greta', 'relevo'], text: 'A mí me lleva el doble: no llego a soldarlo antes de que reviente. Mejor esperarlo lejos de ahí.' }
    ],

    // Cuando termina el deshielo y se abren las cápsulas que sigan enteras.
    despertar: [
      { text: 'Termina el ciclo. Se encienden las luces de la sala.' },
      { who: 'robles', text: 'Teniente Robles. ¿Quién está al mando?' },
      { who: 'quiroga', si: ['con:robles'], text: 'Capitán Quiroga. Hay enjambre a bordo, teniente. A su puesto.' },
      { who: 'ibarra', si: ['con:robles', 'sin:quiroga'], text: 'Ibarra, segundo de a bordo. El capitán cayó. Hay enjambre a bordo, teniente.' },
      { who: ['maidana', 'noemi', 'greta', 'nico'], si: ['con:robles', 'sin:quiroga', 'sin:ibarra'], text: 'Nadie que usted conozca, teniente. Hay enjambre a bordo.' },
      { who: 'robles', text: 'A la orden.' },
      { who: 'dante', text: '¿Dónde está Nico?' },
      { who: 'nico', si: ['con:dante'], text: 'Aquí, Dante. Estoy entero.' },
      { si: ['con:dante', 'sin:nico'], text: 'Nadie le contesta.' }
    ],

    // Con la sala limpia.
    final: [
      { who: ['greta', 'noemi', 'nico', 'maidana', 'robles'], at: 'registro', text: 'Las cápsulas ya están frías. ¿Por qué siguen rascando el piso?' },
      { who: ['ibarra', 'robles', 'dante', 'noemi', 'nico'], text: '¿Qué hay debajo de esta sala?' },
      { who: 'quiroga', text: 'La bodega. Carga para la colonia.' },
      { who: ['maidana', 'ibarra'], si: ['sin:quiroga'], text: 'La bodega. Carga para la colonia: eso decía el capitán.' },
      { who: 'dante', si: ['sin:nico'], text: 'Mi hermano entró a pelear con una espada y una orden. Quiero saber quién dio la orden.' },
      { who: 'quiroga', si: ['con:dante', 'sin:nico'], text: 'Yo.' },
      { who: 'ibarra', si: ['con:dante', 'sin:nico', 'sin:quiroga'], text: 'El capitán. Y el capitán ya no está para responderle.' }
    ]
  },
  // quiénes cuentan como "los seis" del recuento
  crew: TODOS,
  ...map
};
