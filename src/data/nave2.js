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
//           murio:id         ese tripulante murió: cayó, antes o en esta sala, o se rompió
//                            la cápsula donde dormía (quien sigue en su cuna fría no murió)
//           relevo           Nico lleva el soplete (oficio: y ya aprendió el oficio)
//           adrenalina       en este capítulo está autorizada la adrenalina
//           dec:clave=valor  lo que el jugador decidió en esta partida (ver elige)
//           capsulas:n       cuántas cápsulas se trajeron a la tarima
//           trae:id          la cápsula de ese tripulante se trajo a la tarima (siga
//                            entera, se haya roto o ya se haya abierto)
//           debiles          el deshielo se cortó antes de tiempo
//           senuelo          alguien usó el señuelo en este mapa
//   elige una decisión del jugador, en lugar de una línea (ver «las decisiones» en
//         game.gd): la clave, con titulo, nota y opciones [{ v, name, text, marca }]. La
//         opción con marca es la que queda señalada. Lo que sigue puede depender de ella.
//   at    adónde mira la cámara mientras se dice: el id de una pieza (las cápsulas son
//         capsula1 y capsula2) o 'registro'. Sin at, mira a quien habla.
//   fx    algo que pasa en la pantalla antes de la línea (una línea puede ser solo eso):
//           telon    baja el telón: se habla de retrato a retrato, sin el mapa a la vista
//                    (lugar: el renglón chico que dice dónde transcurre)
//           mapa     se levanta el telón: la sala, con las luces prendidas y sin enjambre a la vista
//           apagon   se corta la luz de la sala y aparece el enjambre que ya estaba adentro
//   En el texto: {salieron} cuántos salieron de popa ("Salimos cinco"; si quedó uno solo,
//   "Salí yo"), {caidos} quiénes no, {quedaron} "se quedó" o "se quedaron". Y de esta
//   partida: {capsulas} cuáles se despiertan ("Cápsulas uno y dos: la tropa"; sin médica,
//   "Cápsulas dos y tres: el infante y la operadora de radio"), {minutos}
//   cuánto dura el deshielo ("Ocho"), {frios} cuántos siguen en las cunas ("tres dormidos").
//
// Hay cosas que solo percibe cierto personaje. Lo que empuja bajo el registro del piso lo
// nota la ingeniera (sense, en el mapa): sin Greta en la sala nadie avisa de nada; los
// demás oyen un ruido que viene de abajo (escena ruido) y ahí queda. Lo mismo al final:
// que el enjambre siga rascando el piso con las cápsulas ya frías solo le llama la
// atención a ella.

import map from './nave2.map.js';

const TODOS = ['quiroga', 'ibarra', 'maidana', 'noemi', 'greta', 'nico'];
const MANDO = ['quiroga', 'ibarra', 'maidana', 'noemi', 'greta', 'nico'];     // quien manda: el primero que quede
const RESTO = ['ibarra', 'maidana', 'noemi', 'greta', 'nico'];
const TROPA = ['robles', 'dante', 'clara'];                                   // los que pueden despertar acá
const NOTA_CAPSULAS = 'Cada cápsula en la tarima hay que cuidarla hasta que termine el deshielo: si se rompe, quien duerme adentro muere. Quien se queda en su cuna fría no corre peligro.';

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
    // Antes del nivel. Primero el recuento, todavía en el pasillo de popa: de retrato a
    // retrato, sin el mapa a la vista. El mapa aparece cuando llegan a la sala de relevo,
    // con las luces prendidas; en pleno relevo se corta la luz y empieza el asedio.
    intro: [
      { fx: 'telon', lugar: 'Pasillo de popa' },
      { text: 'Pasillo de popa, minutos después.' },
      { who: 'noemi', cara: 'alegre', si: ['!bajas'], text: 'Entramos seis y salimos seis. Hoy no pido más.' },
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
      { who: ['noemi', 'nico', 'greta', 'maidana'], text: 'Ahí duermen cuatro personas.' },
      // sin médica a bordo, quien manda autoriza la adrenalina
      { who: 'quiroga', si: ['adrenalina'], text: 'Sin médica a bordo, autorizo la adrenalina del botiquín de combate. Una dosis por persona: para uno mismo, para quien esté al lado o para sostener una cápsula. No hay más.' },
      { who: RESTO, si: ['adrenalina', 'sin:quiroga'], text: 'Sin médica a bordo, queda autorizada la adrenalina del botiquín de combate. Una dosis por persona: para uno mismo, para quien esté al lado o para sostener una cápsula. No hay más.' },
      // …y cambia el orden del relevo: primero quien cubre (ver podOrder, en el mapa)
      { who: 'quiroga', si: ['sin:noemi'], text: 'Y cambia el orden del relevo. Sin médica nadie va a curar a nadie: la primera cápsula es la de la operadora de radio, que puede cubrir. Después, el infante. El teniente espera.' },
      { who: RESTO, si: ['sin:noemi', 'sin:quiroga'], text: 'Y cambia el orden del relevo. Sin médica nadie va a curar a nadie: primero la operadora de radio, que puede cubrir. Después, el infante. El teniente espera.' },
      { who: 'ibarra', si: ['sin:noemi', 'con:quiroga'], text: 'La operadora de radio. Tal vez ella sí consiga que alguien nos escuche.' },

      // Con varias bajas, la situación es desesperada: se puede saltar el protocolo y
      // despertar a tres, o asegurar una sola cápsula (que además entibia menos la sala:
      // viene menos enjambre). Lo decide el jugador.
      { who: ['ibarra', 'maidana', 'noemi', 'greta', 'nico'], si: ['varias_bajas'], text: 'La situación es desesperada. El protocolo despierta de a dos, pero no contaba con que quedáramos tan pocos. Quizás haya que saltárselo.' },
      { who: ['greta', 'noemi', 'nico', 'ibarra', 'maidana', 'quiroga'], si: ['varias_bajas'], text: 'La tarima tiene un tercer muelle. Tres cápsulas son tres pares de manos más… y tres cosas que cuidar a la vez.' },
      { who: ['maidana', 'noemi', 'nico', 'greta', 'ibarra', 'quiroga'], si: ['varias_bajas'], text: 'O una sola. Somos pocos para cuidar dos puntos, y una sola cápsula entibia menos la sala: vendrían menos. Mejor asegurar una que perder las dos.' },
      { si: ['varias_bajas', 'con:noemi'], elige: 'capsulas', titulo: '¿Cuántas cápsulas se despiertan?',
        nota: NOTA_CAPSULAS,
        opciones: [
          { v: 1, name: 'Una sola: Robles', text: 'Hay una sola cápsula que cuidar, y una sola entibia menos la sala: por los conductos salen menos roedores. Dante sigue dormido en su cuna y despertará más adelante.' },
          { v: 2, name: 'Dos: el protocolo', text: 'Robles y Dante. Dos cápsulas que cuidar, una a cada lado de la consola.', marca: true },
          { v: 3, name: 'Tres: saltarse el protocolo', text: 'Robles, Dante y Clara, la operadora de radio. Tres pares de manos al final, y tres cápsulas que cuidar a la vez.' }
        ] },
      // sin médica, la primera es Clara y la segunda, Dante
      { si: ['varias_bajas', 'sin:noemi'], elige: 'capsulas', titulo: '¿Cuántas cápsulas se despiertan?',
        nota: NOTA_CAPSULAS,
        opciones: [
          { v: 1, name: 'Una sola: Clara', text: 'La operadora de radio, que puede cubrir. Hay una sola cápsula que cuidar, y una sola entibia menos la sala: por los conductos salen menos roedores. Dante y Robles siguen dormidos en sus cunas y despertarán más adelante.' },
          { v: 2, name: 'Dos: el protocolo', text: 'Clara y Dante. Dos cápsulas que cuidar. Robles sigue dormido en su cuna y despertará más adelante.', marca: true },
          { v: 3, name: 'Tres: saltarse el protocolo', text: 'Clara, Dante y Robles. Tres pares de manos al final, y tres cápsulas que cuidar a la vez.' }
        ] },
      { who: 'quiroga', si: ['dec:capsulas=1', 'trae:robles'], text: 'Una sola. El teniente primero: el infante sigue en su cuna.' },
      { who: RESTO, si: ['dec:capsulas=1', 'trae:robles', 'sin:quiroga'], text: 'Una sola, entonces. El teniente primero.' },
      { who: 'quiroga', si: ['dec:capsulas=1', 'trae:clara'], text: 'Una sola: la operadora de radio. El infante y el teniente siguen en sus cunas.' },
      { who: RESTO, si: ['dec:capsulas=1', 'trae:clara', 'sin:quiroga'], text: 'Una sola, entonces: la operadora de radio.' },
      { who: 'nico', si: ['dec:capsulas=1'], text: '¿Mi hermano se queda dormido? …Mejor. Ahí adentro no lo tocan.' },
      { who: 'quiroga', si: ['dec:capsulas=2', 'trae:robles'], text: 'El protocolo se cumple. Dos cápsulas: la tropa.' },
      { who: RESTO, si: ['dec:capsulas=2', 'trae:robles', 'sin:quiroga'], text: 'Dos, como manda el protocolo. La tropa.' },
      { who: 'quiroga', si: ['dec:capsulas=2', '!trae:robles'], text: 'Dos, como manda el protocolo: la operadora de radio y el infante. El teniente sigue en su cuna.' },
      { who: RESTO, si: ['dec:capsulas=2', '!trae:robles', 'sin:quiroga'], text: 'Dos, como manda el protocolo: la operadora de radio y el infante.' },
      { who: 'quiroga', si: ['dec:capsulas=3', 'con:noemi'], text: 'Tres. Que traigan también la cápsula de la operadora de radio.' },
      { who: RESTO, si: ['dec:capsulas=3', 'con:noemi', 'sin:quiroga'], text: 'Tres, entonces. La tropa y la operadora de radio.' },
      { who: 'ibarra', si: ['dec:capsulas=3', 'con:noemi', 'con:quiroga'], text: 'La operadora de radio. Tal vez ella sí consiga que alguien nos escuche.' },
      { who: 'quiroga', si: ['dec:capsulas=3', 'sin:noemi'], text: 'Tres. Que traigan también la cápsula del teniente.' },
      { who: RESTO, si: ['dec:capsulas=3', 'sin:noemi', 'sin:quiroga'], text: 'Tres, entonces. La operadora de radio y la tropa.' },

      // Cuánto dura el deshielo: el ciclo completo o cortado antes de tiempo. Siempre se
      // puede elegir; con médica a bordo lo explica ella.
      { who: 'noemi', text: 'Una cosa más, antes de entrar. Puedo cortar el ciclo antes de tiempo: cinco minutos en lugar de ocho. Despertarían casi con seguridad… pero a medias. Lo que el frío no devuelve a tiempo no lo devuelve nunca.' },
      { who: ['greta', 'ibarra', 'maidana', 'nico', 'quiroga'], si: ['sin:noemi'], text: 'Sin médica, nadie puede sostener una cápsula que se rompe. La consola permite cortar el ciclo antes de tiempo: cinco minutos en lugar de ocho. Despertarían casi con seguridad, pero mucho más débiles. Y eso no se recupera.' },
      { elige: 'deshielo', titulo: '¿Cuánto dura el deshielo?',
        nota: 'Mientras dura, el enjambre va derecho a las cápsulas.',
        opciones: [
          { v: 'normal', name: 'Ciclo completo: 8 turnos', text: 'Quien despierta, despierta entero. Hay que aguantar ocho turnos: el enjambre tiene tiempo de romper una cápsula.', marca: true },
          { v: 'corto', name: 'Ciclo cortado: 5 turnos', text: 'Hay que aguantar solo cinco turnos. Quien despierta pierde una cuarta parte de su vida, fuerza, habilidad, velocidad y defensa, para toda la campaña.' }
        ] },
      { who: MANDO, si: ['dec:deshielo=normal'], text: 'El ciclo completo. Si despiertan, que despierten enteros.' },
      { who: MANDO, si: ['dec:deshielo=corto'], text: 'Que se corte el ciclo. Los necesito despiertos, no perfectos.' },
      { who: 'noemi', si: ['dec:deshielo=corto'], text: 'Queda anotado que lo advertí.' },
      { who: MANDO, text: 'Entonces ya se habló bastante. En marcha.' },

      { fx: 'mapa', text: 'Sala de relevo. Las luces están encendidas y las cunas, frías. La tripulación sube a la tarima de deshielo.' },
      { who: 'quiroga', si: ['con:greta'], text: 'Greta, inicie el relevo. {capsulas}.' },
      { who: 'quiroga', si: ['sin:greta'], text: 'Inicien el relevo. {capsulas}.' },
      { who: RESTO, si: ['sin:quiroga'], text: 'Hay que iniciar el relevo. {capsulas}.' },
      { who: ['greta', 'nico', 'noemi', 'maidana', 'ibarra'], at: 'capsula1', text: 'Iniciado. {minutos} minutos de deshielo.' },
      { who: 'ibarra', si: ['con:quiroga', '!varias_bajas'], text: '¿Solo dos? Hay cuatro personas ahí adentro, y nos faltan manos.' },
      { who: 'quiroga', si: ['con:ibarra', '!varias_bajas', 'trae:robles'], text: 'El protocolo despierta de a dos. Primero, quienes saben pelear.' },
      { who: 'quiroga', si: ['con:ibarra', '!varias_bajas', '!trae:robles'], text: 'El protocolo despierta de a dos. Esta vez, quien cubre y quien pelea.' },
      { who: 'noemi', at: 'capsula1', text: 'Puedo sostener una cápsula dañada. Pero si se rompe en pleno deshielo, quien duerme adentro no sobrevive.' },

      // se corta la luz: empieza el asedio
      { fx: 'apagon', sound: 'apagon', text: 'Se apagan las luces de la sala. En los mamparos, algo roe los cables.' },
      { who: ['greta', 'nico', 'noemi', 'maidana', 'ibarra', 'quiroga'], text: 'Cortaron la línea de la sala. Solo queda la luz de la tarima: van a venir a ella como a una lámpara.' },
      { who: ['maidana', 'ibarra', 'noemi', 'nico', 'greta', 'quiroga'], text: 'Y lejos de la tarima no se ve a qué se le apunta.' },
      { who: 'quiroga', si: ['!desprestigio', 'con:ibarra'], text: 'Entonces no se rompe ninguna cápsula. Vienen por las dos puntas: Ibarra, proa. Yo tomo popa. Nadie se aleja de la luz sin avisar.' },
      { who: 'ibarra', si: ['!desprestigio', 'con:quiroga'], text: 'A la orden.' },
      { who: 'ibarra', si: ['desprestigio', 'con:quiroga'], text: 'Entonces no se rompe ninguna cápsula. Vienen por las dos puntas: yo tomo proa. Capitán, popa es suya.' },
      { who: 'quiroga', si: ['desprestigio', 'con:ibarra'], text: '…A sus puestos.' },
      { who: 'quiroga', si: ['sin:ibarra'], text: 'Entonces no se rompe ninguna cápsula. Vienen por las dos puntas: un grupo a popa y otro a proa. A sus puestos.' },
      { who: RESTO, si: ['sin:quiroga'], text: 'Entonces no se rompe ninguna cápsula. Vienen por las dos puntas: un grupo a popa y otro a proa.' }
    ],

    // Al empezar el turno en que se avisa del registro del piso (warn), si sigue sin
    // soldar. Lo nota Greta y nadie más: conoce cómo suena una chapa que está por ceder.
    registro: [
      { who: 'greta', at: 'registro', text: 'El registro del piso, al fondo de proa, está vibrando. Algo grande empuja desde abajo.' },
      { who: ['quiroga', 'ibarra', 'maidana', 'noemi', 'nico'], text: '¿Aguanta?' },
      { who: 'greta', text: 'Cuatro minutos, no más. Puedo soldarlo, pero son dos pasadas y queda lejos de la luz.' }
    ],

    // Lo mismo, sin Greta en la sala: se oye algo, y nadie sabe qué es.
    ruido: [
      { who: ['nico', 'noemi', 'maidana', 'ibarra', 'quiroga'], text: '¿Oyeron eso? Un golpe sordo. Vino de abajo.' }
    ],

    // Cuando termina el deshielo y se abren las cápsulas que sigan enteras.
    despertar: [
      { text: 'Termina el ciclo. La tarima suelta su reserva y la sala vuelve a tener luz.' },
      { who: 'robles', text: 'Teniente Robles. ¿Quién está al mando?' },
      { who: 'quiroga', si: ['con:robles'], text: 'Capitán Quiroga. Hay enjambre a bordo, teniente. A su puesto.' },
      { who: 'ibarra', si: ['con:robles', 'sin:quiroga'], text: 'Ibarra, segundo de a bordo. El capitán cayó. Hay enjambre a bordo, teniente.' },
      { who: ['maidana', 'noemi', 'greta', 'nico'], si: ['con:robles', 'sin:quiroga', 'sin:ibarra'], text: 'Nadie que usted conozca, teniente. Hay enjambre a bordo.' },
      { who: 'robles', text: 'A la orden.' },
      { who: 'dante', text: '¿Dónde está Nico?' },
      { who: 'nico', si: ['con:dante'], text: 'Aquí, Dante. Estoy entero.' },
      { si: ['con:dante', 'sin:nico'], text: 'Nadie le contesta.' },
      { who: 'clara', text: 'Clara, operadora de radio. Me dormí con el transmisor encendido. ¿Quién me relevó?' },
      { who: ['ibarra', 'noemi', 'greta', 'maidana', 'nico'], si: ['con:clara'], text: 'Nadie. Hay enjambre a bordo.' },
      { who: ['quiroga', 'ibarra', 'greta', 'maidana', 'nico'], si: ['con:clara', 'sin:noemi'], text: 'Y ya no hay médica a bordo. Va a hacer falta quien cubra.' },
      { who: 'clara', text: 'Entonces cubro. Llevo el proyector de campo: una burbuja, y a quien esté adentro no le entra un golpe. Y el aerosol con que se marcó la carga… No sé por qué, pero el enjambre lo sigue.' },
      { who: TROPA, si: ['debiles'], text: 'Me pesan los brazos. ¿Cuánto duró el ciclo?' },
      { who: 'noemi', si: ['debiles'], text: 'Menos de lo que debía. Lo que le falta ya no vuelve.' },
      { who: ['greta', 'ibarra', 'maidana', 'nico', 'quiroga'], si: ['debiles', 'sin:noemi'], text: 'Menos de lo que debía. No había otra manera.' }
    ],

    // Se rompieron todas las cápsulas de la tarima: quienes dormían adentro murieron. De
    // esta sala no hay retirada ordenada: quien siga en pie sale corriendo y la sala se da
    // por perdida. Los de las cunas frías quedan adentro, vivos: más adelante se puede
    // volver por ellos.
    capsulas: [
      { who: ['noemi', 'greta', 'maidana', 'ibarra', 'nico', 'quiroga'], si: ['capsulas:1', 'trae:robles'], text: 'La cápsula está rota. El teniente no sobrevivió al corte del ciclo.' },
      { who: ['greta', 'maidana', 'ibarra', 'nico', 'quiroga'], si: ['capsulas:1', 'trae:clara'], text: 'La cápsula está rota. La operadora de radio no sobrevivió al corte del ciclo.' },
      { who: ['noemi', 'greta', 'maidana', 'ibarra', 'nico', 'quiroga'], si: ['capsulas:2'], text: 'Las dos cápsulas están rotas. Ninguno de los dos sobrevivió al corte del ciclo.' },
      { who: ['noemi', 'greta', 'maidana', 'ibarra', 'nico', 'quiroga'], si: ['capsulas:3'], text: 'Las tres cápsulas están rotas. Ninguno de los tres sobrevivió al corte del ciclo.' },
      { who: 'quiroga', text: 'Fuera todos. Sellen la puerta por fuera.' },
      { who: RESTO, si: ['sin:quiroga'], text: 'Fuera todos. Hay que sellar la puerta por fuera.' },
      { who: ['noemi', 'greta', 'ibarra', 'maidana', 'nico'], text: 'Quedan {frios} en las cunas frías. Al enjambre no le interesan: mientras sigan frías, aguantan.' },
      { who: 'quiroga', text: 'Entonces volveremos por ellos. Hoy no.' },
      { who: ['ibarra', 'maidana'], si: ['con:quiroga'], text: 'Es otra sala que cedemos, capitán. Y esta vez con gente adentro.' }
    ],

    // Con la sala limpia: de retrato a retrato, sin el mapa a la vista.
    // Lo del calor y el piso lo nota Greta, y solo ella: sin Greta nadie pregunta qué
    // hay debajo. Lo del señuelo, Clara, si llegó a usarlo.
    final: [
      { fx: 'telon', lugar: 'Sala de relevo' },
      { who: 'greta', text: 'Las cápsulas ya están frías: no queda calor que los atraiga. ¿Por qué siguen rascando el piso?' },
      { who: ['ibarra', 'robles', 'dante', 'noemi', 'nico', 'clara'], si: ['con:greta'], text: '¿Qué hay debajo de esta sala?' },
      { who: 'quiroga', si: ['con:greta'], text: 'La bodega. Carga para la colonia.' },
      { who: ['maidana', 'ibarra'], si: ['con:greta', 'sin:quiroga'], text: 'La bodega. Carga para la colonia: eso decía el capitán.' },
      { who: 'clara', si: ['senuelo'], text: 'Rocié a uno de los nuestros con el aerosol de la carga y se le fueron todos encima. ¿Con qué marcaron esa bodega?' },
      { who: 'quiroga', si: ['senuelo', 'con:clara'], text: 'Con lo que indica el manifiesto. Nada más.' },
      { who: 'clara', text: 'La radio de largo alcance. Quiero verla.' },
      { who: 'quiroga', si: ['con:clara'], text: 'No responde desde antes del abordaje.' },
      { who: 'clara', si: ['con:quiroga'], text: 'Las radios no dejan de responder solas, capitán.' },
      { who: 'dante', si: ['sin:nico'], text: 'Mi hermano entró a pelear con una espada y una orden. Quiero saber quién dio la orden.' },
      { who: 'quiroga', si: ['con:dante', 'sin:nico'], text: 'Yo.' },
      { who: 'ibarra', si: ['con:dante', 'sin:nico', 'sin:quiroga'], text: 'El capitán. Y el capitán ya no está para responderle.' },
      // Dante murió (con una sola cápsula sigue en su cuna, dormido: de eso no se habla)
      { who: 'nico', si: ['murio:dante'], text: 'Mi hermano se embarcó para no dejarme solo. Y murió en esta sala, por una orden.' },
      { who: 'quiroga', si: ['con:nico', 'murio:dante'], text: 'La orden fue mía.' }
    ]
  },
  // quiénes cuentan como "los seis" del recuento
  crew: TODOS,
  ...map
};
