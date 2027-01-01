// Campaña de la nave, capítulo 4: La garganta. Los dos mapas (el túnel y la antesala de la
// bodega), el carro, lo que deja el perforador y las unidades están en tunel.map.js. La
// tripulación habla en español neutro.
//
// kind: 'tunel' elige las reglas del capítulo (ver «la garganta» en
// godot/src/core/game.gd). Es la primera batalla contra una sola cosa. Antes de salir se
// decide quiénes van en el carro: la operadora siempre, y otros tres. Quien va por refuerzos
// se queda afuera, avisa por radio a mitad del túnel y llega a la sala con los demás. En esta
// campaña nadie que duerma aparece solo: si Robles llega, es porque alguien fue a
// despertarlo.
//
// Se gana cuando cae el perforador y no queda enjambre en la sala. Si antes cede la puerta de
// la bodega, se cumple una orden que el capitán había dejado cargada: la antesala se va a
// abrir al vacío, y hay unos turnos para salir. Él la puede frenar con su tarjeta, y no se lo
// dice a nadie: se lo pregunta el juego cuando va a salir y queda gente adentro (la escena
// tarjeta). Si no la frena, quienes quedan adentro se despiden de él convencidos de que no
// podía hacer nada (la escena adentro).
//
// Es también donde la desconfianza de Ibarra da su segundo paso: ve que la bodega solo
// responde a la tarjeta del capitán. Todavía no hace nada con eso.
//
// Las escenas se escriben como en nave2.js (who, si, at, fx, elige), con esto de más:
//   who     '@rescata' es quien va por refuerzos; '@rocia', quien lleva el señuelo y la espuma
//   radio   true: puede decirlo también quien no va en el carro (habla por radio)
//   si      vive:id         sigue vivo, esté en el mapa o en la reserva
//           rescata         alguien va por refuerzos (rescata:id, quién)
//           despierta       y va a despertar a quienes siguen dormidos en la sala de relevo
//                           (despierta:id, si está entre ellos; despiertan_dos, si son dos)
//           permiso         para despertarlo le pide autorización al capitán, que se la concede:
//                           está vivo y conserva su prestigio. Si no, lo hace por su cuenta
//                           (rescue.bajas, en tunel.map.js; asks_leave, en game.gd)
//           rocia:como      quien lleva el señuelo es la operadora (oficio) o alguien que se
//                           hizo cargo de su mochila (aerosol)
//           sella           queda alguien que sabe soldar
//           grietas:n       cuántas quedan abiertas (grietas_min:n, al menos n)
//           cuenta          la puerta cedió con la tripulación en la sala, y hubo cuenta
//           antesala_muertos  se abrió con alguien adentro ({adentro}, quiénes)
//           pudo            el capitán salió y no la frenó
//           puerta_rota     la frenó, y mataron al perforador con la puerta ya partida
//           razon:cual      por qué terminó (mayor, bodega, carro)
//   at      'presa', el perforador, en el túnel; 'mayor', el perforador, en la sala;
//           'puerta', la de la bodega
//   En el texto: {rescata}, {despierta}, {rocia} (sus nombres), {casco} (cuántas grietas a la
//   vez aguanta la nave), {espuma} (las cargas que quedan), {grietas} ("Dos grietas")

import map from './tunel.map.js';

const TODOS = ['greta', 'nico', 'noemi', 'dante', 'clara', 'maidana', 'robles', 'ibarra', 'quiroga', 'amparo'];
const JOVENES = ['nico', 'dante', 'clara', 'noemi', 'robles', 'greta', 'amparo'];
const FUSILES = ['maidana', 'robles', 'dante', 'quiroga', 'ibarra', 'nico', 'greta', 'noemi'];

export const tunel = {
  id: 'tunel',
  number: 4,
  campaign: 'Cimbel',
  title: 'La garganta',
  place: 'El túnel',
  kind: 'tunel',
  fallPerTurn: 0,
  npcNeeded: 0,
  voices: { vera: { name: 'Vera', look: 'veraCasco' } },
  script: {
    // Antes del nivel, al borde del hoyo que dejó el perforador en la sala de agricultura.
    intro: [
      { fx: 'telon', lugar: 'Sala de agricultura' },
      { text: 'Sala de agricultura. Ya no hay aire. Con los cascos puestos, los que siguen en pie se asoman al hoyo que quedó donde estaba el árbol.' },
      { who: 'vera', text: '¿Hasta dónde baja?' },
      { who: JOVENES, si: ['sin:vera', '!solo'], text: '¿Hasta dónde baja?' },
      { who: 'ibarra', text: 'Dos cubiertas. Después dobla hacia la bodega. Derecho, como si supiera el camino.' },
      { who: ['maidana', 'quiroga', ...[...JOVENES].reverse()], si: ['sin:ibarra'], text: 'Dos cubiertas. Después dobla hacia la bodega. Derecho, como si supiera el camino.' },
      { si: ['con:quiroga'], text: 'El capitán ya está calculando la distancia.' },
      { who: 'greta', text: 'Lo que mastica no es el piso. Son las cuadernas, lo que mantiene la nave de una pieza. Por donde pasa, el casco se raja. Con {casco} grietas abiertas a la vez nos partimos en dos.' },
      { who: 'greta', text: 'Las puedo soldar a la carrera, si alguien me lleva cerca.' },
      { who: 'nico', si: ['sin:greta', 'relevo'], text: 'Está masticando las cuadernas. Greta decía que son los huesos de la nave. Con {casco} grietas abiertas a la vez se parte en dos. Puedo soldarlas a la carrera, si alguien me lleva cerca.' },
      { who: ['ibarra', 'maidana', 'noemi', 'quiroga', 'robles', 'dante', 'clara', 'amparo'], si: ['!sella'], text: 'Por donde pasa, el casco se raja. Y no queda nadie que sepa soldarlo. Con {casco} grietas abiertas a la vez nos partimos en dos.' },
      { who: 'quiroga', text: 'A pie no lo alcanza nadie.' },
      { who: ['ibarra', 'maidana', 'robles', 'noemi', 'dante', 'clara', 'nico', 'greta', 'amparo'], si: ['sin:quiroga'], text: 'A pie no lo alcanza nadie.' },
      { who: 'vera', text: 'El carro de la cosecha entra en ese túnel. Lo usaba para el trigo. Lleva a cuatro, y a toda velocidad casi no dobla.' },
      { who: TODOS, si: ['sin:vera'], text: 'El carro de la cosecha entra en ese túnel. Lleva a cuatro, y a toda velocidad casi no dobla.' },

      // la despensa: se decide cuánto se sirve antes de salir
      { who: 'vera', si: ['despensa_min:1'], text: 'Antes hay que comer algo. En la despensa hay {despensa}, y no se va a producir más.' },
      { who: TODOS, si: ['sin:vera', 'despensa_min:1'], text: 'Antes hay que comer algo. En la despensa hay {despensa}, y no se va a producir más.' },
      { elige: 'racion', titulo: '¿Cuánta comida se reparte?', nota: 'Quedan en la despensa: {despensa}. No se produce más.', si: ['despensa_min:1'],
        opciones: [
          { v: 'entera', name: 'Ración entera', si: ['despensa_min:2'], text: 'Gasta dos cajas. Todos juegan este capítulo con 3 más de vida.' },
          { v: 'media', name: 'Media ración', text: 'Gasta una caja. Todos empiezan con su vida de siempre.', marca: true },
          { v: 'ayuno', name: 'Nada', text: 'No gasta. Todos empiezan con 4 menos de vida, y pierden un punto de lealtad al capitán.' }
        ] },

      // lo que lleva la operadora, o quien se hizo cargo
      { who: 'clara', text: 'El proyector no es lo único que traje. Esto es espuma de sellado. Se infla, se pega y no hay quien la arranque en un buen rato. Tapa una grieta o corta un paso. Hay {espuma} cargas, y son las últimas.' },
      { who: 'clara', text: 'Y el señuelo. Lo rocío sobre alguien y todo lo que muerde va detrás. Ese también.' },
      { who: 'vera', si: ['murio:clara', 'rocia:oficio'], text: 'En el estuche de Clara había espuma de sellado. Se infla, se pega y no hay quien la arranque en un buen rato. Tapa una grieta o corta un paso. Hay {espuma} cargas.' },
      { who: 'vera', si: ['murio:clara', 'rocia:oficio'], text: 'Y el señuelo, que ya sé usar. A quien se lo rocíe lo van a buscar todos, también ese. Mejor que sea alguien que aguante.' },
      { who: '@rocia', si: ['rocia:aerosol'], text: 'En la mochila de la operadora quedaron el señuelo y la espuma de sellado. El proyector no sé ni encenderlo, pero esto es apretar un botón. La espuma tapa una grieta o corta un paso. Hay {espuma} cargas.' },
      { who: '@rocia', si: ['rocia:aerosol'], text: 'El señuelo llama a todo lo que muerde hacia quien lo lleve encima. Mejor que sea alguien que aguante.' },

      // quién va
      { who: 'quiroga', si: ['suben_min:3'], text: '{rocia} va en el carro. Y tres más.' },
      { who: ['ibarra', 'maidana', 'robles', 'greta', 'noemi', 'dante', 'nico'], si: ['sin:quiroga', 'suben_min:3'], text: '{rocia} va en el carro. Y tres más.' },
      { who: ['quiroga', 'ibarra', 'maidana', 'robles', 'greta', 'noemi', 'dante', 'nico'], si: ['!suben_min:3', '!solo'], text: '{rocia} va en el carro. Lugar, hoy, sobra.' },
      { who: 'ibarra', si: ['rescata:ibarra'], text: 'Yo no subo. Tiene que haber otra forma de llegar abajo, y voy a buscarla.' },
      { who: 'quiroga', si: ['rescata:ibarra'], text: '¿Cuál?' },
      { who: 'ibarra', si: ['rescata:ibarra', 'con:quiroga'], text: 'Se lo digo cuando la encuentre.' },
      { who: 'maidana', si: ['rescata:maidana'], text: 'Yo no subo. Con esta lanza, en un carro, soy un peligro para los propios. Voy a buscar otra forma de bajar.' },
      { elige: 'carro', varios: true, titulo: '¿Quiénes suben al carro?', nota: '{rocia} va siempre. Quienes no suban llegan más tarde, a la sala grande.' },

      // el túnel
      { fx: 'mapa', at: 'presa', text: 'El túnel. Adelante, algo del ancho de la cubierta arrastra la cola y no se da vuelta.' },
      { who: '@rocia', text: 'Pero huele. Si uso el señuelo ahora, va a ir más lento, buscando de dónde viene el olor. Y si el carro va a fondo, se clava contra la cola.' },
      { who: '@rocia', text: 'No hace falta guardarlo para después. En el carro hay repuesto: al llegar abajo lo cargo de nuevo.' },
      { who: ['greta', 'nico', 'maidana', 'dante', 'quiroga', 'noemi', 'robles', 'clara', 'vera'], text: 'Rápido, el carro dobla un carril. Despacio, dos. A los chicos se los puede pisar. A un escombro o a uno de los grandes, no: el carro se clava.' },
      { who: ['maidana', 'quiroga', 'robles', 'dante', 'noemi', 'clara', 'vera', 'nico', 'greta'], si: ['!solo'], text: 'Y que nadie se baje. Quien se baje, se queda.' }
    ],

    // A mitad del túnel: quien se quedó afuera avisa que lleva refuerzos.
    radio: [
      { who: '@rescata', radio: true, si: ['!va_solo'], text: 'Carro, aquí {rescata}. Encontré por dónde bajar: la escalera de servicio sale a la antesala de la bodega. Llevo a los que quedaron.' },
      { who: '@rescata', radio: true, si: ['va_solo'], text: 'Carro, aquí {rescata}. Encontré por dónde bajar: la escalera de servicio sale a la antesala de la bodega. Por ahí bajo yo.' },
      // con un capitán que no perdió salas ni gente, lo pide; si no, solo avisa
      { who: '@rescata', radio: true, si: ['permiso', 'despierta:robles', '!despierta:dante'], text: 'Pero con los que somos no alcanza. Capitán, Robles sigue dormido en la sala de relevo. Pido autorización para despertarlo.' },
      { who: '@rescata', radio: true, si: ['permiso', 'despierta:dante', '!despierta:robles'], text: 'Pero con los que somos no alcanza. Capitán, Dante sigue dormido en la sala de relevo. Pido autorización para despertarlo.' },
      { who: '@rescata', radio: true, si: ['!permiso', 'despierta:robles', '!despierta:dante'], text: 'Y no alcanza. Antes paso por la sala de relevo y despierto a Robles.' },
      { who: '@rescata', radio: true, si: ['!permiso', 'despierta:dante', '!despierta:robles'], text: 'Y no alcanza. Antes paso por la sala de relevo y despierto a Dante.' },
      { who: '@rescata', radio: true, si: ['permiso', 'despierta:robles', 'despierta:dante'], text: 'Pero con los que somos no alcanza. Capitán, Robles y Dante siguen dormidos en la sala de relevo. Pido autorización para despertarlos.' },
      { who: '@rescata', radio: true, si: ['!permiso', 'despierta:robles', 'despierta:dante'], text: 'Y no alcanza. Antes paso por la sala de relevo y despierto a los dos que quedan: Robles y Dante.' },
      { who: 'nico', si: ['despierta:dante'], text: '¿A Dante? …Dile que voy en el carro. Dile que estoy bien.' },
      { who: 'quiroga', radio: true, si: ['permiso', 'despierta', '!despiertan_dos'], text: 'Concedida. Despiértelo, y bajen todos juntos.' },
      { who: 'quiroga', radio: true, si: ['permiso', 'despiertan_dos'], text: 'Concedida. Que no quede nadie en esa sala. Bajen todos juntos.' },
      { who: '@rescata', radio: true, si: ['permiso', 'despierta', '!despiertan_dos'], text: 'Gracias, capitán. Paso a buscarlo y bajamos.' },
      { who: '@rescata', radio: true, si: ['permiso', 'despiertan_dos'], text: 'Gracias, capitán. Paso a buscarlos y bajamos.' },
      { who: 'quiroga', radio: true, si: ['!permiso', 'despierta'], text: '¿Con qué autorización?' },
      { who: 'ibarra', radio: true, si: ['rescata:ibarra', '!permiso', 'despierta', 'vive:quiroga', 'sala:nave1', '!varias_bajas'], text: 'Con la mía. Con la suya ya perdimos la sala trasera.' },
      { who: 'ibarra', radio: true, si: ['rescata:ibarra', '!permiso', 'despierta', 'vive:quiroga', '!sala:nave1', 'varias_bajas'], text: 'Con la mía. Con la suya ya perdimos a demasiada gente.' },
      { who: 'ibarra', radio: true, si: ['rescata:ibarra', '!permiso', 'despierta', 'vive:quiroga', 'sala:nave1', 'varias_bajas'], text: 'Con la mía. Con la suya ya perdimos la sala trasera y a demasiada gente.' },
      { who: 'maidana', radio: true, si: ['rescata:maidana', '!permiso', 'despierta', 'vive:quiroga'], text: 'Póngalo a mi nombre, capitán. Ya tengo una lista.' },
      { who: '@rescata', radio: true, si: ['!llega_solo'], text: 'Cuando el carro esté en la sala, entramos nosotros. No antes: por esa escalera se pasa de a uno.' },
      { who: '@rescata', radio: true, si: ['llega_solo'], text: 'Cuando el carro esté en la sala, entro yo. No antes.' },
      { who: ['maidana', 'dante', 'noemi', 'clara', 'nico', 'greta', 'quiroga', 'robles', 'vera'], si: ['!llega_solo'], text: 'Refuerzos. Solo falta la mitad del túnel.' },
      { who: ['maidana', 'dante', 'noemi', 'clara', 'nico', 'greta', 'quiroga', 'robles', 'vera'], si: ['llega_solo'], text: 'Una persona más. Solo falta la mitad del túnel.' }
    ],

    // La primera vez que se lo oye golpear la puerta, con el carro todavía en el túnel.
    lejos: [
      { text: 'Más adelante, un golpe sacude el túnel de punta a punta. Después, otro.' },
      { who: ['greta', 'quiroga', 'maidana', 'nico', 'noemi', 'dante', 'clara', 'robles', 'vera'], text: 'Llegó a la puerta de la bodega. La está golpeando.' }
    ],

    // La sala grande, con todos adentro.
    sala: [
      { fx: 'mapa', at: 'mayor', text: 'La antesala de la bodega. El perforador embiste la puerta, retrocede y vuelve a embestir. No mira a nadie.' },
      { who: '@rescata', si: ['!llega_solo'], text: 'Dije que venía con gente.' },
      { who: '@rescata', si: ['llega_solo'], text: 'Dije que venía.' },
      { si: ['!rescata', 'flag:refuerzos'], text: 'Por la compuerta de servicio, de a uno, llegan los que habían quedado arriba.' },
      { who: 'robles', si: ['flag:desperto_robles'], text: 'Teniente Robles. Salí del hielo hace media hora. ¿A qué se le dispara?' },
      { who: 'dante', si: ['flag:desperto_dante', '!flag:desperto_robles'], text: 'Infante Dante. Todavía no siento los pies. ¿A qué se le dispara?' },
      { who: 'dante', si: ['flag:desperto_dante', 'flag:desperto_robles'], text: 'Infante Dante. Todavía no siento los pies.' },
      { who: 'nico', si: ['flag:desperto_dante'], text: 'Dante…' },
      { who: ['maidana', 'noemi', 'greta', 'quiroga', 'nico', 'ibarra', 'dante', 'robles'], text: 'A eso no se le dispara: con la coraza cerrada, todo rebota.' },
      { who: 'noemi', text: 'Pero respira. Si recibe un golpe de verdad, tiene que abrirla para tomar aire. Ahí se le ve la garganta.' },
      { who: 'amparo', text: 'Respira. ¿Lo ven? Respira. Si le dan un golpe de verdad, tiene que abrirla para tomar aire. Perdón. Es lo único que sé mirar: si alguien respira.' },
      { who: ['clara', 'vera', 'greta', 'nico', 'ibarra', 'robles'], si: ['sin:noemi', 'sin:amparo'], text: 'Pero respira. Si recibe un golpe de verdad, tiene que abrirla para tomar aire. Ahí se le ve la garganta.' },
      { who: '@rocia', text: 'Un golpe de verdad se lo puede dar él solo. El señuelo tiene la carga completa, y a quien lo lleve encima le va a correr derecho. Si en el medio hay una columna, peor para él.' },
      { who: '@rocia', text: 'Y detrás va a ir el resto del enjambre. El señuelo no elige.' },
      { who: 'greta', text: 'Son seis columnas, y cada una sostiene un tramo del casco. Aguanta un choque, no dos. Y al caer abre una grieta que alguien va a tener que soldar.' },
      { who: ['nico', 'ibarra', 'robles', 'maidana', 'quiroga'], si: ['sin:greta'], text: 'Son seis columnas, y cada una sostiene un tramo del casco. Aguanta un choque, no dos. Y al caer abre una grieta.' },
      { who: '@rocia', si: ['!espuma:0'], text: 'Una pared de espuma también lo frena. Le duele menos, pero se puede poner donde haga falta.' },

      // la bodega
      { who: 'ibarra', si: ['con:quiroga'], text: 'Capitán, quiere algo que está ahí adentro. Abra la bodega y saquémoslo antes de que entre a buscarlo.' },
      { who: ['robles', 'maidana', 'noemi', 'greta', 'dante', 'nico', 'clara', 'vera', 'amparo'], si: ['con:quiroga', 'sin:ibarra'], text: 'Capitán, quiere algo que está ahí adentro. ¿Y si abrimos la bodega y lo sacamos antes?' },
      // a Amparo, si ya la despertaron, casi se le escapa (ver el despertar, en nave2.js)
      { who: 'amparo', si: ['con:quiroga'], text: 'Será la má… La refrigeración. Hace ruido. Digo yo que la oirá.' },
      { who: 'quiroga', si: ['con:amparo'], text: 'Amparo.' },
      { who: 'amparo', si: ['con:quiroga'], text: 'Sí. Perdón.' },
      { who: 'amparo', si: ['sin:quiroga'], text: 'Ahí adentro está la máquina que me hicieron encender. La oigo desde aquí.' },
      { who: 'quiroga', si: ['!solo'], text: 'Esa puerta no se abre.' },
      { who: 'ibarra', at: 'puerta', si: ['con:quiroga'], text: 'El panel pide una tarjeta. Una sola. No acepta la mía.' },
      { who: 'quiroga', si: ['con:ibarra'], text: 'No. Pide la mía.' },
      { who: 'ibarra', at: 'puerta', si: ['sin:quiroga'], text: 'Quiere algo que está ahí adentro. Y el panel de la puerta pide una sola tarjeta: la del capitán. La mía no la acepta.' },
      { who: ['robles', 'maidana', 'noemi', 'greta', 'dante', 'nico', 'clara', 'vera'], at: 'puerta', si: ['sin:quiroga', 'sin:ibarra'], text: 'Quiere algo que está ahí adentro. Y el panel de la puerta pide una sola tarjeta: la del capitán.' },
      { who: 'quiroga', si: ['!solo'], text: 'Que no la golpee una vez más de las necesarias. A sus puestos.' },
      { who: 'quiroga', si: ['solo'], text: 'Esa puerta no se abre. Ni para él, ni para nadie.' }
    ],

    // La primera vez que se estrella y queda con la garganta a la vista.
    abierto: [
      { at: 'mayor', text: 'La coraza se abre de golpe. Debajo, la garganta sube y baja, buscando aire.' },
      { who: FUSILES, text: '¡A la garganta! ¡Antes de que la cierre!' }
    ],

    // Con media vida.
    furia: [
      { at: 'mayor', text: 'El perforador suelta un chillido que no viaja por el aire: se oye en los huesos.' },
      { who: ['clara', 'vera', 'noemi', 'greta', 'nico', 'ibarra', 'robles'], text: 'Los está llamando.' }
    ],

    // Cayó el perforador y todavía queda enjambre: falta limpiar la sala.
    limpiar: [
      { at: 'mayor', text: 'El perforador deja de moverse. El enjambre, no.' },
      { who: ['maidana', 'robles', 'quiroga', 'ibarra', 'dante', 'greta', 'noemi', 'nico', 'clara', 'vera'], text: 'Por el túnel ya no llega nada más. Que no quede ninguno en esta sala.' }
    ],

    // A la puerta le quedan pocos golpes.
    puerta: [
      { at: 'puerta', text: 'La puerta de la bodega se dobla hacia adentro.' },
      { who: ['greta', 'nico', 'maidana', 'robles', 'noemi', 'ibarra'], text: 'No aguanta mucho más.' },
      { who: 'quiroga', text: 'Que no entre. Cueste lo que cueste.' },
      { who: 'ibarra', si: ['con:quiroga'], text: 'Cueste lo que cueste. Lo tendré en cuenta.' }
    ],

    // La puerta cedió: el perforador quedó trabado en el vano y corre la cuenta para salir.
    vencida: [
      { at: 'puerta', text: 'La puerta de la bodega se parte. El perforador la atraviesa con la cabeza y choca contra otra, más adentro. El resto del cuerpo no le pasa: está trabado.' },
      { fx: 'alarma', at: 'puerta', text: 'Suena una alarma que nadie había oído en esta nave. Después, una voz grabada: «Antesala de la bodega. Apertura al vacío en curso. Evacuar la sala».' },
      { who: ['greta', 'nico', 'clara', 'vera', 'noemi', 'dante', 'robles', 'maidana', 'amparo', 'ibarra'], si: ['!solo'], text: '¿Al vacío? ¿Con nosotros adentro?' },
      { who: 'quiroga', at: 'salida', si: ['!solo'], text: 'Es el protocolo de la bodega. Por la compuerta de servicio. Todos afuera, y rápido.' },
      { who: 'quiroga', at: 'salida', si: ['solo'], text: 'El protocolo de la bodega. Por la compuerta de servicio.' },
      { who: ['ibarra', 'maidana', 'robles', 'noemi', 'greta', 'dante', 'nico', 'clara', 'vera', 'amparo'], at: 'salida', otro: true, si: ['sin:quiroga', '!solo'], text: '¡A la compuerta de servicio! ¡Todos afuera!' },
      { who: ['ibarra', 'maidana', 'robles', 'noemi', 'greta', 'dante', 'nico', 'clara', 'vera', 'amparo'], at: 'salida', si: ['sin:quiroga', 'solo'], text: 'La compuerta de servicio. Ahora.' }
    ],

    // El capitán llegó a la compuerta, y queda gente adentro.
    tarjeta: [
      { elige: 'apertura', titulo: 'Quiroga puede detener la apertura con su tarjeta', nota: 'Quedan adentro: {adentro}.',
        opciones: [
          { v: 'detener', name: 'Detener la apertura', text: 'La sala no se abre y la compuerta se cierra, con él adentro. Quedan cuatro turnos para matar al perforador antes de que tire la segunda puerta. Si la tira, se pierde la partida.' },
          { v: 'dejar', name: 'Dejar que la sala se abra', text: 'Sale, y la cuenta sigue corriendo. A quien no llegue a salir se lo lleva el vacío.' }
        ] }
    ],

    // La frenó.
    frenada: [
      { who: 'quiroga', text: 'Tarjeta del capitán. Cancelar la apertura.' },
      { at: 'salida', text: 'La voz grabada se corta a mitad de una palabra. La compuerta de servicio se cierra, con el capitán de este lado.' },
      { who: ['ibarra', 'greta', 'maidana', 'robles', 'noemi', 'dante', 'clara', 'nico', 'vera', 'amparo'], text: '¿Eso se podía parar?' },
      { who: 'quiroga', text: 'Una vez. Ahora hay que matarlo.' },
      { at: 'mayor', text: 'El perforador empuja contra la segunda puerta. Con cada envión se le separan las placas del lomo, y entre una y otra asoma la carne.' },
      { who: FUSILES, text: '¡Entre las placas! ¡Por los costados!' }
    ],

    // Le falta un envión.
    pared: [
      { at: 'puerta', text: 'La segunda puerta se raja de lado a lado.' },
      { who: ['greta', 'nico', 'maidana', 'robles', 'noemi', 'ibarra', 'dante', 'clara', 'vera', 'amparo'], text: '¡Otro como ese y entra!' },
      { who: 'quiroga', text: 'No puede entrar. Ahora, con todo.' }
    ],

    // Se terminó la cuenta: los que no llegaron a salir. Si el capitán está del otro lado, le
    // hablan a él. Ninguno lo culpa: creen que no podía hacer nada.
    adentro: [
      { fx: 'alarma', at: 'salida', text: 'La compuerta de servicio se cierra sola.' },
      { si: ['pudo'], at: 'salida', text: 'Por el vidrio se ve al capitán, del otro lado.' },
      { who: 'nico', si: ['pudo'], text: '¿El capitán salió? Bien. Eso es lo que importa.' },
      { who: 'maidana', si: ['pudo'], text: 'Anóteme en la lista, capitán, con buena letra. Y no ponga nada más. Usted hizo lo que pudo.' },
      { who: 'noemi', si: ['pudo'], text: 'Esta noche va a querer repasarlo, capitán. No lo haga. No había nada que hacer.' },
      { who: 'greta', si: ['pudo'], text: 'Es buena compuerta, esa. No le va a entrar nada, capitán. La revisé yo.' },
      { who: 'dante', si: ['pudo', 'vive:nico', 'sin:nico'], text: 'Dígale a Nico que no tuve miedo. A usted le va a creer.' },
      { who: 'dante', si: ['pudo', '!vive:nico'], text: 'Me tocó despertar con usted, capitán. Tuve suerte.' },
      { who: 'dante', si: ['pudo', 'con:nico'], text: 'Estoy con mi hermano, capitán. Está bien así.' },
      { who: 'clara', si: ['pudo'], text: 'Lo oigo respirar por la radio, capitán. No tiene que decir nada. Puede cortar.' },
      { who: 'amparo', si: ['pudo'], text: 'Ya busqué, capitán. Esta alarma no tiene botón. No es culpa suya.' },
      { who: 'robles', si: ['pudo'], text: 'Usted habría hecho cualquier cosa por sacarnos, capitán. Eso lo sabemos todos.' },
      { who: 'vera', si: ['pudo'], text: 'No se quede mirando, capitán. Usted no podía hacer nada.' },
      { who: 'ibarra', si: ['pudo'], text: 'Discutimos por todo, capitán. Por esto no. Si hubiera una manera, ya la habría usado.' },
      { si: ['pudo'], at: 'salida', text: 'Del otro lado del vidrio, el capitán guarda la tarjeta.' },
      // con él adentro, o muerto antes
      { who: 'quiroga', si: ['!pudo'], text: 'Que la bodega siga cerrada. Lo demás ya no es asunto mío.' },
      { who: ['ibarra', 'maidana', 'robles', 'noemi', 'greta', 'dante', 'clara', 'nico', 'vera', 'amparo'], si: ['!pudo'], text: 'Por lo menos ese tampoco llega.' }
    ],

    // Cayó la operadora: quien reparte la comida llega con los refuerzos y toma su proyector.
    proyector: [
      { who: 'vera', text: 'Su proyector quedó en el carro, todavía encendido. Alguien tiene que sostenerlo.' }
    ],
    // Y si no queda quien lo maneje, otro carga con el aerosol.
    aerosol: [
      { who: '@rocia', text: 'El señuelo y la espuma los llevo yo. La burbuja no: eso no sé hacerlo.' }
    ],

    // Cayó el perforador y no queda enjambre: de retrato a retrato, sin el mapa a la vista.
    final: [
      { fx: 'telon', lugar: 'Antesala de la bodega' },
      { text: 'El enjambre ya no se mueve. Durante un rato, en la sala no se mueve nadie.' },
      { who: 'maidana', text: 'En la lista lo anoto como uno solo. Debería valer por treinta.' },
      { who: 'greta', si: ['grietas:0'], text: 'Y ni una grieta abierta. Que alguien lo ponga por escrito, porque no lo repito.' },
      { who: 'greta', si: ['grietas_min:1'], text: '{grietas} sin sellar. Desde aquí no llego a todo. Lo que entre por ahí va a buscar el resto de la nave.' },
      { who: ['nico', 'ibarra', 'noemi', 'robles', 'maidana', 'quiroga'], si: ['sin:greta', 'grietas_min:1'], text: '{grietas} sin sellar. Lo que entre por ahí va a buscar el resto de la nave.' },

      // por ahí bajaban las cunas: desde hoy, a la cubierta de carga se llega caminando (capítulo 7)
      { who: ['greta', 'nico', 'noemi', 'ibarra', 'maidana', 'dante', 'clara', 'vera', 'quiroga'], text: 'Al pasar partió el riel que va a la cubierta de carga. Por ahí ya no sube ni baja nada.' },

      // Robles
      { who: 'quiroga', si: ['flag:desperto_robles', 'permiso'], text: 'Teniente. Lamento haberlo despertado para esto.' },
      { who: 'robles', si: ['flag:desperto_robles', 'permiso', 'con:quiroga'], text: 'Me dijeron que la orden era suya, capitán. Con eso me basta. Dígame qué hace falta.' },
      { who: 'ibarra', si: ['flag:desperto_robles', 'permiso', 'con:quiroga', 'rescata:ibarra'], text: 'Hizo bien en autorizarlo.' },
      { who: 'quiroga', si: ['flag:desperto_robles', '!permiso'], text: 'Teniente. Nadie autorizó que lo despertaran.' },
      { who: 'robles', si: ['flag:desperto_robles', '!permiso', 'con:quiroga'], text: 'Despierto o dormido, capitán, sigo en su tripulación. Dígame qué hace falta.' },
      { who: 'ibarra', si: ['flag:desperto_robles', '!permiso', 'con:quiroga', 'rescata:ibarra'], text: 'Hacía falta. Ya lo vio.' },

      // adónde iba
      { who: ['noemi', 'dante', 'clara', 'nico', 'vera'], si: ['!puerta_rota'], text: 'Cruzó media nave, pasó de largo por todo lo que se come y murió mirando esa puerta.' },
      { who: ['noemi', 'dante', 'clara', 'nico', 'vera'], si: ['puerta_rota'], text: 'Cruzó media nave, pasó de largo por todo lo que se come y murió con la cabeza metida en esa puerta.' },
      { who: ['nico', 'dante', 'clara', 'robles', 'maidana'], si: ['!solo'], text: 'Quería salir. ¿No? Como cualquier animal.' },
      { who: 'ibarra', text: 'Tenía el casco abierto detrás. No quería salir. Quería entrar.' },
      { who: ['greta', 'noemi', 'amparo', 'vera', 'maidana', 'robles', 'clara', 'dante', 'nico'], si: ['sin:ibarra', 'sin:quiroga'], text: 'Tenía el casco abierto detrás. No quería salir. Quería entrar.' },
      { who: 'ibarra', si: ['con:quiroga'], text: 'Capitán. ¿Qué llevamos en la bodega?' },
      { who: ['noemi', 'greta', 'vera', 'maidana', 'robles', 'clara', 'dante', 'nico', 'amparo'], si: ['con:quiroga', 'sin:ibarra'], text: 'Tenía el casco abierto detrás, y quería entrar. Capitán, ¿qué llevamos en la bodega?' },
      { who: 'quiroga', si: ['!solo'], text: 'Suministros para una colonia.' },
      { who: 'ibarra', si: ['con:quiroga', '!puerta_rota'], text: 'Entonces no le molestará que los veamos.' },
      // la frenó: la puerta quedó partida, pero no era la única
      { who: ['greta', 'maidana', 'nico', 'robles', 'noemi', 'dante', 'clara', 'vera', 'amparo', 'ibarra'], si: ['puerta_rota', '!solo'], at: 'puerta', text: 'La de adentro es más gruesa. Y pide lo mismo: su tarjeta.' },
      { who: 'ibarra', si: ['con:quiroga', 'puerta_rota'], text: 'Dos puertas, una alarma y una sala que se tira al vacío. Para cuidar suministros.' },
      { who: ['robles', 'maidana', 'noemi', 'greta', 'clara', 'dante', 'nico', 'vera', 'amparo'], si: ['con:quiroga', 'puerta_rota'], text: 'La paró, capitán. Pudo dejarnos aquí, y se quedó. Eso también se anota.' },
      { who: 'quiroga', si: ['!solo'], text: 'Turno franco. Al comedor, y que alguien caliente algo. Es una orden.' },
      { si: ['con:quiroga', 'solo', 'puerta_rota'], text: 'El capitán pasa por encima de la puerta rota y apoya una mano en la de adentro. Está entera.' },
      { si: ['con:quiroga', 'solo', '!puerta_rota'], text: 'El capitán apoya una mano en la puerta de la bodega. Está abollada.' },
      { who: 'quiroga', si: ['solo'], text: 'Aguantó. Con eso alcanza.' },
      { si: ['con:ibarra', 'con:quiroga'], text: 'Ibarra es el último en salir. Antes de irse, mira el panel de la puerta.' },
      { who: ['ibarra', 'noemi', 'robles', 'maidana', 'greta', 'dante', 'clara', 'nico', 'vera', 'amparo'], si: ['sin:quiroga'], text: 'Esa puerta se va a abrir. Pero hoy no. Hoy se come.' }
    ],

    // Cayeron los que iban en el carro, o la puerta cedió y nadie frenó la apertura: la
    // antesala se perdió. Si el capitán salió, siempre hay quien le pregunta si no se podía
    // parar, y él siempre dice que no.
    retirada: [
      { fx: 'telon', lugar: 'Pasillo de servicio' },
      { si: ['razon:carro'], text: 'Desde el carro ya no contesta nadie.' },
      { si: ['razon:bodega', '!cuenta'], text: 'La puerta de la bodega cede. El perforador mete la cabeza, y no llega a meter el resto.' },
      { si: ['!antesala_muertos'], text: 'La antesala entera se abre al vacío. Se lleva las columnas, el carro, la cubierta y al perforador.' },
      { si: ['antesala_muertos'], text: 'La antesala entera se abre al vacío. Se lleva las columnas, el carro, la cubierta y al perforador. Y a {adentro}.' },
      { who: 'quiroga', radio: true, si: ['!solo'], text: 'La orden fue mía.' },
      { who: 'ibarra', radio: true, si: ['vive:quiroga', '!antesala_muertos'], text: 'Media cubierta, capitán. Para que no se acercara a esa puerta.' },
      { who: 'ibarra', radio: true, si: ['vive:quiroga', 'antesala_muertos'], text: 'Media cubierta y {cuantos_adentro}, capitán. Para que no se acercara a esa puerta.' },
      { who: 'ibarra', radio: true, si: ['vive:quiroga'], text: 'Y la secuencia ya estaba cargada. ¿Desde cuándo?' },
      { who: ['noemi', 'maidana', 'robles', 'greta', 'dante', 'nico', 'clara', 'vera', 'amparo'], radio: true, si: ['!vive:ibarra', 'vive:quiroga', '!antesala_muertos'], text: 'Media cubierta. Para que no se acercara a una puerta.' },
      { who: ['noemi', 'maidana', 'robles', 'greta', 'dante', 'nico', 'clara', 'vera', 'amparo'], radio: true, si: ['!vive:ibarra', 'vive:quiroga', 'antesala_muertos'], text: 'Media cubierta y {cuantos_adentro}. Para que no se acercara a una puerta.' },
      { who: ['maidana', 'greta', 'robles', 'noemi', 'clara', 'dante', 'nico', 'vera', 'amparo', 'ibarra'], radio: true, si: ['pudo'], text: '¿No había manera de pararla?' },
      { who: 'quiroga', si: ['pudo', '!solo', 'antesala_muertos'], text: 'Ya no.' },
      { who: 'quiroga', si: ['pudo', '!solo', '!antesala_muertos'], text: 'No.' },
      { si: ['pudo', '!solo'], text: 'Nadie pregunta nada más. Al otro lado del mamparo, la bodega sigue cerrada.' },
      { si: ['pudo', 'solo'], text: 'El capitán espera un rato en el pasillo de servicio, por si acaso. Después apaga la luz.' },
      { si: ['!pudo', 'vive:quiroga', 'vive:ibarra'], text: 'El capitán no contesta. Al otro lado del mamparo, la bodega sigue cerrada.' },
      { who: ['ibarra', 'noemi', 'maidana', 'robles', 'greta', 'dante', 'nico', 'clara', 'vera', 'amparo'], radio: true, si: ['!vive:quiroga'], text: 'La antesala se soltó sola. Alguien dejó esa orden cargada antes de salir. Para que no llegaran a la bodega, ni ellos ni nosotros.' },
      { who: ['noemi', 'greta', 'maidana', 'robles', 'dante', 'nico', 'clara'], radio: true, text: 'Vamos al comedor. Hoy ya no hay nada más que cerrar.' }
    ]
  },
  ...map
};
