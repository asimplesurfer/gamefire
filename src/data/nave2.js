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
//           solo             queda una sola persona con vida. No tiene con quién hablar: le habla
//                            a la bitácora, no da órdenes y no pregunta. Toda escena tiene que
//                            leerse bien también así (vale para todos los capítulos)
//           queda_uno        de los seis de guardia queda uno (los que despertaron no cuentan)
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
//   partida: {capsulas} cuáles se despiertan ("Cápsulas uno y dos: la operadora de radio y
//   el infante"), {minutos} cuánto dura el deshielo ("Ocho"), {frios} cuántos siguen en las
//   cunas ("tres dormidos").
//
// Hay cosas que solo percibe cierto personaje. Lo que empuja bajo el registro del piso lo
// nota la ingeniera (sense, en el mapa): sin Greta en la sala nadie avisa de nada; los
// demás oyen un ruido que viene de abajo (escena ruido) y ahí queda. Lo mismo al final:
// que el enjambre siga rascando el piso con las cápsulas ya frías solo le llama la
// atención a ella.

// Si Noemí murió en la sala de popa, con Clara se despierta a Amparo, la técnica de carga, que se
// hace cargo de su botiquín (pods_sin, en el mapa): no figura en la lista ni duerme en esta sala.
// La descubre Noemí, aunque esté muerta: durmió a casi todos, y en su cuaderno hay una persona más
// que en la lista de a bordo. El capitán admite que la sacó él, y cuando le preguntan si hay alguien
// más, dice que no. Es mentira (ver «el cuaderno de Noemí» en game.gd, y el capítulo 7).
// Esas líneas llevan murio:noemi; las del reparto de siempre, !murio:noemi.

import map from './nave2.map.js';

const TODOS = ['quiroga', 'ibarra', 'maidana', 'noemi', 'greta', 'nico'];
const MANDO = ['quiroga', 'ibarra', 'maidana', 'noemi', 'greta', 'nico'];     // quien manda: el primero que quede
const RESTO = ['ibarra', 'maidana', 'noemi', 'greta', 'nico'];
const OTROS = [...RESTO].reverse();                                          // quien responde, que nunca es quien pregunta (salvo que quede uno solo)
const LEYERON = ['ibarra', 'maidana', 'greta', 'nico'];                      // los que pueden abrir el cuaderno de Noemí
const TROPA = ['robles', 'dante', 'clara', 'amparo'];                         // los que pueden despertar acá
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
      { fx: 'telon', lugar: 'Pasillo de la sala trasera' },
      { text: 'Pasillo de la sala trasera, minutos después.' },
      { who: 'noemi', cara: 'alegre', si: ['!bajas'], text: 'Entramos seis y salimos seis. Hoy no pido más.' },
      { who: ['noemi', 'ibarra', 'maidana', 'greta', 'nico', 'quiroga'], si: ['bajas', '!solo'], text: 'Entramos seis. {salieron}. {caidos} {quedaron} ahí adentro.' },
      { si: ['solo'], text: 'En el pasillo hay una sola persona. Se sienta contra la pared y enciende la bitácora, porque no queda nadie más a quien contárselo.' },
      { who: MANDO, si: ['solo'], text: 'Entramos seis. {salieron}. {caidos} {quedaron} ahí adentro.' },
      { who: 'maidana', si: ['una_baja'], text: 'Otro nombre para la lista. Que haya servido de algo.' },
      { who: 'maidana', si: ['varias_bajas'], text: 'Más nombres para la lista. Que hayan servido de algo.' },

      { who: 'greta', si: ['!perdida'], text: 'El casco está cerrado. Las soldaduras son feas, pero aguantan.' },
      { who: 'nico', si: ['!perdida', 'sin:greta', 'relevo'], text: 'El casco está cerrado, creo. Hice lo que le vi hacer a Greta.' },
      { who: ['ibarra', 'maidana', 'noemi', 'quiroga'], si: ['!perdida', 'sin:greta', 'sin:nico'], text: 'El casco está cerrado. La sala aguanta.' },
      { who: 'maidana', si: ['!perdida', '!bajas'], text: 'Aguantan porque nadie soltó su puesto. Que quede anotado.' },
      { who: 'greta', si: ['perdida'], text: 'La sala está perdida. Sellé la puerta por fuera: lo que quedó adentro, adentro se queda.' },
      { who: ['ibarra', 'noemi', 'nico', 'quiroga'], si: ['perdida', 'sin:greta'], text: 'La sala está perdida. La puerta quedó sellada por fuera: lo que quedó adentro, adentro se queda.' },
      { who: 'maidana', si: ['perdida'], text: 'Es la primera sala que cedemos.' },

      // con el capitán
      { who: 'nico', si: ['con:quiroga'], text: 'Capitán… ¿seguimos igual? ¿Hasta la colonia?' },
      { who: 'noemi', si: ['con:quiroga', 'sin:nico'], text: 'Capitán, ¿seguimos igual, hasta la colonia? Necesito saber cuánto tiene que durar esta gente.' },
      { who: ['ibarra', 'greta', 'maidana'], si: ['con:quiroga', 'sin:nico', 'sin:noemi'], text: '¿Seguimos, capitán?' },
      { who: 'quiroga', si: ['!solo'], text: 'Faltan once semanas. La orden no cambió: la carga llega a destino.' },
      { who: 'quiroga', si: ['solo'], text: 'Faltan once semanas. La orden no cambió: la carga llega a destino. Que conste. No queda nadie que me lo discuta.' },
      { who: 'ibarra', si: ['con:quiroga'], text: 'Once semanas con eso pegado a la popa. Pidamos ayuda, capitán. Alguien tiene que estar escuchando.' },
      { who: 'quiroga', si: ['con:ibarra'], text: 'La radio de largo alcance no responde desde antes del abordaje. Estamos solos, y solos vamos a llegar.' },
      { who: 'ibarra', si: ['con:quiroga', 'perdida'], text: 'Solos, y con una sala menos.' },
      { si: ['con:quiroga', 'sin:ibarra', '!solo'], text: 'Nadie le contesta.' },

      // sin el capitán: Ibarra toma el mando
      { who: OTROS, si: ['sin:quiroga', '!solo'], text: '¿Y ahora? ¿Seguimos igual, hasta la colonia?' },
      { who: RESTO, si: ['sin:quiroga'], text: 'Faltan once semanas, según la bitácora del capitán. Probé la radio de largo alcance: no responde nadie.' },
      { who: 'maidana', si: ['sin:quiroga'], text: 'El capitán murió por esa orden. La orden sigue.' },
      { who: 'ibarra', si: ['sin:quiroga', '!solo'], text: 'De la orden hablaremos después. Primero, los que quedan vivos.' },

      { who: 'greta', text: 'Once semanas, con este casco. Voy a tener que hacer cuentas.' },
      { who: 'ibarra', si: ['con:greta'], text: 'Hágalas. Me gustaría verlas.' },

      { text: 'Suena la alarma de los conductos.', sound: 'alarma' },
      { who: ['greta', 'nico', 'noemi', 'maidana', 'ibarra', 'quiroga'], si: ['!perdida'], text: 'Movimiento en los conductos. Los que escaparon no se quedaron en la sala trasera: van hacia la sala de relevo.' },
      { who: ['greta', 'nico', 'noemi', 'maidana', 'ibarra', 'quiroga'], si: ['perdida'], text: 'Movimiento en los conductos. Lo que dejamos en la sala trasera no se quedó ahí: va hacia la sala de relevo.' },
      { who: ['noemi', 'nico', 'greta', 'maidana', 'ibarra', 'quiroga'], text: 'Ahí duermen tres personas.' },
      // sin médica a bordo, quien manda autoriza la adrenalina
      { who: 'quiroga', si: ['adrenalina', '!solo'], text: 'Sin médica a bordo, autorizo la adrenalina del botiquín de combate. Una dosis por persona: para uno mismo, para quien esté al lado o para sostener una cápsula. No hay más.' },
      { who: RESTO, si: ['adrenalina', 'sin:quiroga', '!solo'], text: 'Sin médica a bordo, queda autorizada la adrenalina del botiquín de combate. Una dosis por persona: para uno mismo, para quien esté al lado o para sostener una cápsula. No hay más.' },
      { who: MANDO, si: ['adrenalina', 'solo'], text: 'Sin médica a bordo, queda autorizada la adrenalina del botiquín de combate. Me toca una dosis: para mí, o para sostener una cápsula. No hay más.' },

      // Con varias bajas, la situación es desesperada: se puede saltar el protocolo y
      // despertar a tres, o asegurar una sola cápsula (que además entibia menos la sala:
      // viene menos enjambre). Lo decide el jugador.
      { who: ['ibarra', 'maidana', 'noemi', 'greta', 'nico'], si: ['varias_bajas', '!solo'], text: 'La situación es desesperada. El protocolo despierta de a dos, pero no contaba con que quedáramos tan pocos. Quizás haya que saltárselo.' },
      { who: ['greta', 'noemi', 'nico', 'ibarra', 'maidana', 'quiroga'], si: ['varias_bajas', '!solo'], text: 'La tarima tiene un tercer muelle. Tres cápsulas son tres pares de manos más… y tres cosas que cuidar a la vez.' },
      { who: ['maidana', 'quiroga', 'noemi', 'nico', 'greta', 'ibarra'], si: ['varias_bajas', '!solo'], text: 'O una sola. Somos pocos para cuidar dos puntos, y una sola cápsula entibia menos la sala: vendrían menos. Mejor asegurar una que perder las dos.' },
      { who: MANDO, si: ['solo'], text: 'El protocolo despierta de a dos. No contaba con que hubiera una sola persona para cuidarlos.' },
      { who: MANDO, si: ['solo'], text: 'La tarima tiene un tercer muelle: tres cápsulas serían tres pares de manos más, y tres cosas que cuidar a la vez. Una sola entibia menos la sala, y vendrían menos.' },
      // sin Noemí hace falta quien cure. Está en su cuaderno: Amparo, a la que nadie contaba
      { who: LEYERON, si: ['murio:noemi'], text: 'Sin Noemí no queda nadie que sepa coser. Y en la sala de relevo no duerme ningún médico.' },
      { who: ['greta', 'nico', 'maidana', 'ibarra'], si: ['murio:noemi'], text: 'Dejó el botiquín en este pasillo, con el cuaderno adentro. Ella durmió a los que están en el hielo, y los anotaba uno por uno. Algo tiene que decir.' },
      { si: ['murio:noemi', '!solo'], text: 'Abren el cuaderno de Noemí. La letra es chica y pareja, un renglón por persona.' },
      { si: ['murio:noemi', 'solo', 'sin:quiroga'], text: 'El cuaderno de Noemí. La letra es chica y pareja, un renglón por persona.' },
      { who: ['nico', 'greta', 'maidana', 'ibarra'], si: ['murio:noemi'], text: 'Aquí hay una. «Amparo. Técnica de carga. Curso de primeros auxilios. Duerme en la cubierta de carga».' },
      { who: LEYERON, si: ['murio:noemi', 'con:quiroga'], text: 'No la conozco. En el cuaderno de Noemí hay una persona más que en la lista de a bordo, capitán.' },
      { who: 'quiroga', si: ['murio:noemi', '!solo'], text: 'No figura porque la saqué yo. Duerme abajo, con la carga. No hace falta que baje nadie: el riel sube la cápsula que se le pida.' },
      { who: LEYERON, si: ['murio:noemi', 'con:quiroga'], text: '¿Hay alguien más fuera de la lista?' },
      { who: 'quiroga', si: ['murio:noemi', '!solo'], text: 'No.' },
      // Duarte sí figura, y duerme al lado: por qué no lo sube se entiende en el capítulo 7 (la llave)
      { who: LEYERON, si: ['murio:noemi', 'con:quiroga'], text: 'Duarte, el contramaestre, también duerme abajo. ¿Lo subimos a él?' },
      { who: 'quiroga', si: ['murio:noemi', '!solo'], text: 'Duarte se queda con la carga.' },
      { who: LEYERON, si: ['murio:noemi', 'sin:quiroga'], text: 'No la conozco, y en la lista de a bordo no está. Alguien la borró. El único que podía explicarlo murió en la sala trasera.' },
      { who: ['greta', 'maidana', 'nico', 'ibarra'], si: ['murio:noemi', 'sin:quiroga'], text: 'Da lo mismo. Hizo el curso. Y no hace falta que baje nadie: el riel sube la cápsula que se le pida.' },
      { who: LEYERON, si: ['murio:noemi', 'sin:quiroga'], text: 'Abajo también duerme Duarte, el contramaestre. Pero Duarte no cura a nadie, y los muelles son tres.' },
      // el capitán, solo: no hay a quién mentirle
      { who: 'quiroga', si: ['murio:noemi', 'solo'], text: 'Sin Noemí no queda quien cure. En la sala de relevo no duerme ningún médico, pero abajo, con la carga, hay alguien que hizo el curso de primeros auxilios. Amparo. No está en la lista porque la saqué yo. El riel puede subir su cápsula.' },
      { who: 'quiroga', si: ['murio:noemi', 'solo'], text: 'Abajo también duerme Duarte. Duarte se queda con la carga.' },

      { si: ['varias_bajas', '!murio:noemi'], elige: 'capsulas', titulo: '¿Cuántas cápsulas se despiertan?',
        nota: NOTA_CAPSULAS,
        opciones: [
          { v: 1, name: 'Una sola: Clara', text: 'La operadora de radio, que puede cubrir. Hay una sola cápsula que cuidar, y una sola entibia menos la sala: por los conductos salen menos roedores. Dante y Robles siguen dormidos en sus cunas y despertarán más adelante.' },
          { v: 2, name: 'Dos: el protocolo', text: 'Clara y Dante. Dos cápsulas que cuidar, una a cada lado de la consola. Robles sigue dormido en su cuna y despertará más adelante.', marca: true },
          { v: 3, name: 'Tres: saltarse el protocolo', text: 'Clara, Dante y Robles, el teniente. Tres pares de manos al final, y tres cápsulas que cuidar a la vez.' }
        ] },
      { si: ['varias_bajas', 'murio:noemi'], elige: 'capsulas', titulo: '¿Cuántas cápsulas se despiertan?',
        nota: NOTA_CAPSULAS,
        opciones: [
          { v: 1, name: 'Una sola: Clara', text: 'La operadora de radio, que puede cubrir. Hay una sola cápsula que cuidar, y una sola entibia menos la sala: por los conductos salen menos roedores. No se sube a Amparo, y la tripulación sigue sin nadie que cure. Dante y Robles despertarán más adelante.' },
          { v: 2, name: 'Dos: el protocolo', text: 'Clara y Amparo, que se hace cargo del botiquín de Noemí. Dos cápsulas que cuidar, una a cada lado de la consola. Dante y Robles siguen dormidos en sus cunas y despertarán más adelante.', marca: true },
          { v: 3, name: 'Tres: saltarse el protocolo', text: 'Clara, Amparo y Dante, el infante. Tres pares de manos al final, y tres cápsulas que cuidar a la vez.' }
        ] },
      { who: 'quiroga', si: ['dec:capsulas=1'], text: 'Una sola: la operadora de radio. Los demás siguen en sus cunas.' },
      { who: RESTO, si: ['dec:capsulas=1', 'sin:quiroga'], text: 'Una sola, entonces: la operadora de radio.' },
      { who: 'quiroga', si: ['dec:capsulas=2', '!murio:noemi'], text: 'El protocolo se cumple. Dos cápsulas: la operadora de radio y el infante. El teniente espera.' },
      { who: RESTO, si: ['dec:capsulas=2', '!murio:noemi', 'sin:quiroga'], text: 'Dos, como manda el protocolo: la operadora de radio y el infante.' },
      { who: 'quiroga', si: ['dec:capsulas=3', '!murio:noemi'], text: 'Tres. Que traigan también la cápsula del teniente.' },
      { who: RESTO, si: ['dec:capsulas=3', '!murio:noemi', 'sin:quiroga'], text: 'Tres, entonces. La operadora de radio, el infante y el teniente.' },
      { who: 'quiroga', si: ['dec:capsulas=2', 'murio:noemi'], text: 'Dos cápsulas: la operadora de radio y la técnica de carga. El infante y el teniente esperan.' },
      { who: RESTO, si: ['dec:capsulas=2', 'murio:noemi', 'sin:quiroga'], text: 'Dos, como manda el protocolo: la operadora de radio y la técnica de carga.' },
      { who: 'quiroga', si: ['dec:capsulas=3', 'murio:noemi'], text: 'Tres. Que traigan también la cápsula del infante.' },
      { who: RESTO, si: ['dec:capsulas=3', 'murio:noemi', 'sin:quiroga'], text: 'Tres, entonces. La operadora de radio, la técnica de carga y el infante.' },
      { who: 'nico', si: ['!trae:dante', '!solo'], text: '¿Mi hermano se queda dormido? …Mejor. Ahí adentro no lo tocan.' },
      { who: 'nico', si: ['!trae:dante', 'solo'], text: 'Mi hermano se queda dormido. Mejor. Ahí adentro no lo tocan.' },

      // Cuánto dura el deshielo: el ciclo completo o cortado antes de tiempo. Siempre se
      // puede elegir; con médica a bordo lo explica ella.
      { who: 'noemi', si: ['solo'], text: 'Puedo cortar el ciclo antes de tiempo: cinco minutos en lugar de ocho. Despertarían casi con seguridad… pero a medias. Lo que el frío no devuelve a tiempo no lo devuelve nunca.' },
      { who: 'noemi', si: ['!solo'], text: 'Una cosa más, antes de entrar. Puedo cortar el ciclo antes de tiempo: cinco minutos en lugar de ocho. Despertarían casi con seguridad… pero a medias. Lo que el frío no devuelve a tiempo no lo devuelve nunca.' },
      { who: ['greta', 'ibarra', 'maidana', 'nico', 'quiroga'], si: ['sin:noemi'], text: 'Sin médica, nadie puede sostener una cápsula que se rompe. La consola permite cortar el ciclo antes de tiempo: cinco minutos en lugar de ocho. Despertarían casi con seguridad, pero mucho más débiles. Y eso no se recupera.' },
      { elige: 'deshielo', titulo: '¿Cuánto dura el deshielo?',
        nota: 'Mientras dura, el enjambre va derecho a las cápsulas.',
        opciones: [
          { v: 'normal', name: 'Ciclo completo: 8 turnos', text: 'Quien despierta, despierta entero. Hay que aguantar ocho turnos: el enjambre tiene tiempo de romper una cápsula.', marca: true },
          { v: 'corto', name: 'Ciclo cortado: 5 turnos', text: 'Hay que aguantar solo cinco turnos. Quien despierta pierde una cuarta parte de su vida, fuerza, precisión, velocidad y defensa, para toda la campaña.' }
        ] },
      { who: MANDO, si: ['dec:deshielo=normal'], text: 'El ciclo completo. Si despiertan, que despierten enteros.' },
      { who: MANDO, si: ['dec:deshielo=corto'], text: 'Que se corte el ciclo. Los necesito despiertos, no perfectos.' },
      { who: 'noemi', si: ['dec:deshielo=corto', '!solo'], text: 'Queda anotado que lo advertí.' },
      { who: MANDO, si: ['!solo'], text: 'Entonces ya se habló bastante. En marcha.' },
      { si: ['solo'], text: 'Apaga la bitácora y se pone de pie.' },

      { fx: 'mapa', si: ['!solo'], text: 'Sala de relevo. Las luces están encendidas y las cunas, frías. La tripulación sube a la tarima de deshielo.' },
      { fx: 'mapa', si: ['solo'], text: 'Sala de relevo. Las luces están encendidas y las cunas, frías. Una sola persona sube a la tarima de deshielo.' },
      { who: 'quiroga', si: ['con:greta'], text: 'Greta, inicie el relevo. {capsulas}.' },
      { who: 'quiroga', si: ['sin:greta', '!solo'], text: 'Inicien el relevo. {capsulas}.' },
      { who: RESTO, si: ['sin:quiroga', '!solo'], text: 'Hay que iniciar el relevo. {capsulas}.' },
      { who: ['greta', 'nico', 'noemi', 'maidana', 'ibarra'], at: 'capsula1', si: ['!solo'], text: 'Iniciado. {minutos} minutos de deshielo.' },
      { who: MANDO, at: 'capsula1', si: ['solo'], text: '{capsulas}. {minutos} minutos de deshielo. Después voy a tener con quién hablar.' },
      { who: 'ibarra', si: ['con:quiroga'], text: 'La operadora de radio. Tal vez ella sí consiga que alguien nos escuche.' },
      { who: 'quiroga', si: ['con:ibarra', '!varias_bajas', '!murio:noemi'], text: 'A la operadora la elige el protocolo, no yo. Se despierta de a dos: quien cubre y quien pelea.' },
      { who: 'quiroga', si: ['con:ibarra', '!varias_bajas', 'murio:noemi'], text: 'A la operadora la elige el protocolo, no yo. Se despierta de a dos: quien cubre y, hoy, quien cura.' },
      { who: 'ibarra', si: ['con:quiroga', '!varias_bajas'], text: '¿Solo dos? En esta sala duermen tres personas, y nos faltan manos. El teniente sabe mandar tropa.' },
      { who: 'quiroga', si: ['con:ibarra', '!varias_bajas'], text: 'En esta nave ya hay quien manda. El teniente espera.' },
      { who: 'noemi', at: 'capsula1', text: 'Puedo sostener una cápsula dañada. Pero si se rompe en pleno deshielo, quien duerme adentro no sobrevive.' },

      // se corta la luz: empieza el asedio
      { fx: 'apagon', sound: 'apagon', text: 'Se apagan las luces de la sala. En los mamparos, algo roe los cables.' },
      { who: ['greta', 'nico', 'noemi', 'maidana', 'ibarra', 'quiroga'], text: 'Cortaron la línea de la sala. Solo queda la luz de la tarima: van a venir a ella como a una lámpara.' },
      { who: ['maidana', 'ibarra', 'noemi', 'nico', 'greta', 'quiroga'], text: 'Y lejos de la tarima no se ve a qué se le apunta.' },
      { who: 'quiroga', si: ['!desprestigio', 'con:ibarra'], text: 'Entonces no se rompe ninguna cápsula. Vienen por las dos puntas: Ibarra, proa. Yo tomo popa. Nadie se aleja de la luz sin avisar.' },
      { who: 'ibarra', si: ['!desprestigio', 'con:quiroga'], text: 'A la orden.' },
      { who: 'ibarra', si: ['desprestigio', 'con:quiroga'], text: 'Entonces no se rompe ninguna cápsula. Vienen por las dos puntas: yo tomo proa. Capitán, popa es suya.' },
      { who: 'quiroga', si: ['desprestigio', 'con:ibarra'], text: '…A sus puestos.' },
      { who: 'quiroga', si: ['sin:ibarra', '!solo'], text: 'Entonces no se rompe ninguna cápsula. Vienen por las dos puntas: un grupo a popa y otro a proa. A sus puestos.' },
      { who: RESTO, si: ['sin:quiroga', '!solo'], text: 'Entonces no se rompe ninguna cápsula. Vienen por las dos puntas: un grupo a popa y otro a proa.' },
      { who: MANDO, si: ['solo'], text: 'Vienen por las dos puntas, y no puedo estar en las dos. Entonces me quedo en la luz. No se rompe ninguna cápsula.' }
    ],

    // Al empezar el turno en que se avisa del registro del piso (warn), si sigue sin
    // soldar. Lo nota Greta y nadie más: conoce cómo suena una chapa que está por ceder.
    registro: [
      { who: 'greta', at: 'registro', text: 'El registro del piso, al fondo de proa, está vibrando. Algo grande empuja desde abajo.' },
      { who: ['quiroga', 'ibarra', 'maidana', 'noemi', 'nico'], text: '¿Aguanta?' },
      { who: 'greta', text: 'Cuatro minutos, no más. Puedo soldarlo, pero lleva dos cordones y queda lejos de la luz.' }
    ],

    // Lo mismo, sin Greta en la sala: se oye algo, y nadie sabe qué es.
    ruido: [
      { who: ['nico', 'noemi', 'maidana', 'ibarra', 'quiroga'], si: ['!solo'], text: '¿Oyeron eso? Un golpe sordo. Vino de abajo.' },
      { who: ['quiroga', 'ibarra', 'maidana', 'noemi', 'nico'], si: ['solo'], text: 'Un golpe sordo. Vino de abajo.' }
    ],

    // Cuando termina el deshielo y se abren las cápsulas que sigan enteras.
    despertar: [
      { text: 'Termina el ciclo. La tarima suelta su reserva y la sala vuelve a tener luz.' },
      { who: 'robles', text: 'Teniente Robles. ¿Quién está al mando?' },
      { who: 'quiroga', si: ['con:robles'], text: 'Capitán Quiroga. Hay enjambre a bordo, teniente. A su puesto.' },
      { who: 'ibarra', si: ['con:robles', 'sin:quiroga'], text: 'Ibarra, primer oficial. El capitán cayó. Hay enjambre a bordo, teniente.' },
      { who: ['maidana', 'noemi', 'greta', 'nico'], si: ['con:robles', 'sin:quiroga', 'sin:ibarra'], text: 'Nadie que usted conozca, teniente. Hay enjambre a bordo.' },
      { who: 'robles', text: 'A la orden.' },
      { who: 'dante', text: '¿Dónde está Nico?' },
      { who: 'nico', si: ['con:dante'], text: 'Aquí, Dante. Estoy entero.' },
      { si: ['con:dante', 'sin:nico'], text: 'Nadie le contesta.' },
      { who: 'clara', text: 'Clara, operadora de radio. Me dormí con el transmisor encendido. ¿Quién me relevó?' },
      { who: ['ibarra', 'noemi', 'greta', 'maidana', 'nico'], si: ['con:clara', '!queda_uno'], text: 'Nadie. Hay enjambre a bordo.' },
      { who: MANDO, si: ['con:clara', 'queda_uno'], text: 'Nadie. Hay enjambre a bordo. De los seis que estábamos de guardia quedo yo.' },
      { who: ['quiroga', 'ibarra', 'greta', 'maidana', 'nico'], si: ['con:clara', 'sin:noemi', 'sin:amparo'], text: 'Y ya no hay médica a bordo. Va a hacer falta quien cubra.' },
      { who: 'clara', text: 'Entonces cubro. Llevo el proyector de campo: una burbuja, y a quien esté adentro no le entra un golpe. Y el aerosol con que se marcó la carga… No sé por qué, pero el enjambre lo sigue.' },
      // lo que encendió en la bodega: el capitán lo tapa con «la refrigeración de la carga», y ella
      // aprende a repetirlo (se le va a escapar en los capítulos 4 y 6; Duarte lo desmiente en el 7)
      { who: 'amparo', text: '¿Ya está? ¿Llegamos? Hola. Amparo. ¿Sigue encendida? No la apaguen. ¿O había que apagarla? Perdón, hablo mucho cuando estoy nerviosa.' },
      { who: ['maidana', 'nico', 'greta', 'clara', 'ibarra', 'dante'], si: ['con:amparo'], text: '¿Encendida qué?' },
      { who: 'quiroga', si: ['con:amparo'], text: 'La refrigeración de la carga. Sigue encendida.' },
      { who: 'amparo', si: ['con:quiroga'], text: '¿La refrige…? Ah. Sí. Eso. La refrigeración.' },
      { si: ['con:amparo', 'con:quiroga'], text: 'El capitán le sostiene la mirada. Ella baja la suya.' },
      { who: 'amparo', si: ['sin:quiroga'], text: 'Una máquina, en la bodega. Me dijeron que la dejara encendida. ¿No se lo contó el capitán?' },
      { who: LEYERON, si: ['con:amparo', 'sin:quiroga'], text: 'El capitán murió. Y no, no nos contó nada.' },
      { who: 'quiroga', si: ['con:amparo'], text: 'Este es el botiquín de Noemí, la médica. Desde hoy lo lleva usted.' },
      { who: LEYERON, si: ['con:amparo', 'sin:quiroga'], text: 'Este es el botiquín de Noemí, nuestra médica. Alguien tiene que llevarlo, y usted hizo el curso.' },
      { who: 'amparo', text: 'Yo hice un curso de primeros auxilios. Un fin de semana. El segundo día falté.' },
      { who: ['maidana', 'nico', 'greta', 'ibarra', 'quiroga'], si: ['con:amparo'], text: 'Entonces empiece por lo que dieron el primero.' },
      { who: TROPA, si: ['debiles'], text: 'Me pesan los brazos. ¿Cuánto duró el ciclo?' },
      { who: 'noemi', si: ['debiles'], text: 'Menos de lo que debía. Lo que le falta ya no vuelve.' },
      { who: ['greta', 'ibarra', 'maidana', 'nico', 'quiroga'], si: ['debiles', 'sin:noemi'], text: 'Menos de lo que debía. No había otra manera.' }
    ],

    // Se rompieron todas las cápsulas de la tarima: quienes dormían adentro murieron. De
    // esta sala no hay retirada ordenada: quien siga en pie sale corriendo y la sala se da
    // por perdida. Los de las cunas frías quedan adentro, vivos: más adelante se puede
    // volver por ellos.
    capsulas: [
      { who: ['noemi', 'greta', 'maidana', 'ibarra', 'nico', 'quiroga'], si: ['capsulas:1'], text: 'La cápsula está rota. La operadora de radio no sobrevivió al corte del ciclo.' },
      { who: ['noemi', 'greta', 'maidana', 'ibarra', 'nico', 'quiroga'], si: ['capsulas:2'], text: 'Las dos cápsulas están rotas. Ninguno de los dos sobrevivió al corte del ciclo.' },
      { who: ['noemi', 'greta', 'maidana', 'ibarra', 'nico', 'quiroga'], si: ['capsulas:3'], text: 'Las tres cápsulas están rotas. Ninguno de los tres sobrevivió al corte del ciclo.' },
      { who: 'quiroga', si: ['!solo'], text: 'Fuera todos. Sellen la puerta por fuera.' },
      { who: RESTO, si: ['sin:quiroga', '!solo'], text: 'Fuera todos. Hay que sellar la puerta por fuera.' },
      { who: MANDO, si: ['solo'], text: 'Una sola persona no puede con todos. Salgo, y sello la puerta por fuera.' },
      { who: ['noemi', 'greta', 'ibarra', 'maidana', 'nico', 'quiroga'], si: ['dormidos'], text: 'En las cunas frías todavía hay {frios}. Al enjambre no le interesan: mientras sigan frías, aguantan.' },
      { who: 'quiroga', si: ['dormidos', '!solo'], text: 'Entonces vamos a volver. Hoy no.' },
      { who: MANDO, si: ['dormidos', 'solo'], text: 'Voy a volver. Hoy no.' },
      { who: ['ibarra', 'maidana'], si: ['con:quiroga', 'dormidos'], text: 'Es otra sala que cedemos, capitán. Y esta vez con gente adentro.' },
      { who: ['ibarra', 'maidana'], si: ['con:quiroga', '!dormidos'], text: 'Es otra sala que cedemos, capitán. Y esta vez perdimos también a los que dormían en ella.' }
    ],

    // Con la sala limpia: de retrato a retrato, sin el mapa a la vista.
    // Lo del calor y el piso lo nota Greta, y solo ella: sin Greta nadie pregunta qué
    // hay debajo. Lo del señuelo, Clara, si llegó a usarlo.
    final: [
      { fx: 'telon', lugar: 'Sala de relevo' },
      { text: 'La sala de relevo quedó en silencio. La tarima todavía gotea.' },
      { who: 'greta', text: 'Las cápsulas ya están frías: no queda calor que los atraiga. ¿Por qué siguen rascando el piso?' },
      { who: ['robles', 'dante', 'clara', 'nico', 'noemi'], si: ['con:greta'], text: '¿Qué hay debajo de esta sala?' },
      { who: 'quiroga', si: ['con:greta'], text: 'La bodega. Carga para la colonia.' },
      { who: ['maidana', 'ibarra'], si: ['con:greta', 'sin:quiroga'], text: 'La bodega. Carga para la colonia: eso decía el capitán.' },
      { who: 'greta', si: ['sin:quiroga', 'sin:maidana', 'sin:ibarra'], text: 'La bodega. Y el único que sabía qué hay ahí está muerto.' },
      { who: 'clara', si: ['senuelo'], text: 'Rocié a uno de los nuestros con el aerosol de la carga y se le fueron todos encima. ¿Con qué marcaron esa bodega?' },
      { who: 'quiroga', si: ['senuelo', 'con:clara'], text: 'Con lo que indica el manifiesto. Nada más.' },
      { who: 'clara', text: 'La radio de largo alcance. Quiero verla.' },
      { who: ['ibarra', 'greta', 'maidana', 'noemi', 'nico'], si: ['con:clara', 'sin:quiroga'], text: 'No responde desde antes del abordaje. Nadie sabe por qué.' },
      { who: 'clara', si: ['sin:quiroga'], text: 'Las radios no dejan de responder solas.' },
      { who: 'quiroga', si: ['con:clara'], text: 'No responde desde antes del abordaje.' },
      { who: 'clara', si: ['con:quiroga'], text: 'Las radios no dejan de responder solas, capitán.' },
      { who: 'dante', si: ['sin:nico'], text: 'Mi hermano entró a pelear con una espada y una orden. Quiero saber quién dio la orden.' },
      { who: 'quiroga', si: ['con:dante', 'sin:nico'], text: 'Yo.' },
      { who: 'ibarra', si: ['con:dante', 'sin:nico', 'sin:quiroga'], text: 'El capitán. Y el capitán ya no está para responderle.' },
      // Dante murió (con una sola cápsula sigue en su cuna, dormido: de eso no se habla)
      { who: 'nico', si: ['murio:dante'], text: 'Mi hermano se embarcó para no dejarme solo. Y murió en esta sala, por una orden.' },
      { who: 'quiroga', si: ['con:nico', 'murio:dante'], text: 'La orden fue mía.' },
      { who: ['robles', 'dante', 'maidana', 'amparo', 'noemi', 'ibarra', 'nico', 'quiroga'], si: ['sin:greta', 'sin:clara'], text: 'Se fueron. Por hoy.' }
    ]
  },
  // quiénes cuentan como "los seis" del recuento
  crew: TODOS,
  ...map
};
