// Campaña de la nave, capítulo 8: La sacudida. El mapa (salas, agarraderas, manivelas, racimos, control de la
// gravedad y unidades) está en sacudida.map.js. La tripulación habla en español neutro.
//
// kind: 'sacudida' elige las reglas del capítulo (ver «la nave: la sacudida» en godot/src/core/game.gd):
// el enjambre se prendió del casco en racimos y la nave se quedó sin gravedad. Con las botas magnéticas se
// camina por cualquier cara. Cada dos turnos la gravedad se descarga de golpe hacia un costado, que es lo
// que la tripulación usa para tirarles peso a los racimos por las compuertas, hasta soltarlos.
//
// Las escenas se escriben como en nave2.js y casco.js (contra, preso, prueba, cambio, mayoria…
// valen igual), con esto de más:
//   who   '@piloto' es quien está en el control de la gravedad; '@sostiene' y '@sostenido', al final, quien le dio la mano a
//         alguien y a quién.
//   si    piloto, piloto:id        hay alguien en el control de la gravedad; es esa persona
//         perdido:espacio, caida   a quien se acaba de perder lo sacó una compuerta, o lo mató la caída
//         perdido:id               y es esa persona
//         acelera                  ya no quedan racimos: la nave está por acelerar
//         manos, sostiene:id, sostenido:id   al final, alguien sostuvo a alguien; quién, y a quién
//         racimos_min:n            había por lo menos n racimos
//         bodega_perdida           la cubierta de la bodega ya estaba sellada (se perdió en el casco)
//   En el texto: {contra}, {cambio}, {cayeron}, {perdido}, {piloto}, {racimos} (cuántos, en letras),
//   {sostiene}, {sostenido}.
//
// Escenas: intro; primer_giro, apenas se descarga la gravedad por primera vez; compuerta, al abrir la primera;
// racimo, con el primero que se suelta si quedan otros; perdido, la primera vez que se pierde a alguien
// por la caída o por una compuerta; libre, con el último racimo; final; y cae-id, lo último que dice cada
// uno (la primera línea que valga; si no vale ninguna, la de elenco.js).

import map from './sacudida.map.js';

const GENTE = ['noemi', 'greta', 'maidana', 'robles', 'dante', 'clara', 'nico', 'amparo', 'duarte', 'vera'];      // sin el capitán, Ibarra ni Lucio
const MANDA = ['quiroga', 'ibarra', 'lucio', 'robles', 'maidana', 'noemi', 'greta', 'dante', 'duarte', 'clara', 'nico', 'amparo', 'vera'];

export const sacudida = {
  id: 'sacudida',
  number: 8,
  campaign: 'Cimbel',
  title: 'La sacudida',
  place: 'Nave',
  kind: 'sacudida',
  // quien está preso sale con los demás: hacen falta manos
  prisoners: true,
  // mientras no tenga que tomar el puesto de Clara, Vera habla por la radio
  voices: { vera: { name: 'Vera', look: 'veraCasco' } },
  fallPerTurn: 0,
  npcNeeded: 0,
  script: {
    intro: [
      { fx: 'telon', lugar: 'Comedor' },
      { si: ['!solo'], text: 'Es de mañana, o por lo menos eso dice el reloj del comedor. Por primera vez en semanas están todos sentados a la misma mesa.' },

      // la comida, antes de que nadie pueda seguir comiendo
      { who: ['vera', ...GENTE], si: ['!solo', 'despensa_min:1'], text: 'Esto es todo lo que queda en la despensa: {despensa}. Siéntense, que hoy se come en la mesa.' },
      { who: ['vera', ...GENTE], si: ['!solo', '!despensa_min:1'], text: 'No queda nada en la despensa, así que hoy hay agua caliente. Siéntense igual.' },
      { elige: 'racion', titulo: '¿Cuánta comida se reparte?', nota: 'Quedan en la despensa: {despensa}. No se produce más.', si: ['despensa_min:1'],
        opciones: [
          { v: 'entera', name: 'Ración entera', si: ['despensa_min:2'], text: 'Gasta dos cajas. Todos juegan este capítulo con 3 más de vida.' },
          { v: 'media', name: 'Media ración', text: 'Gasta una caja. Todos empiezan con su vida de siempre.', marca: true },
          { v: 'ayuno', name: 'Nada', text: 'No gasta. Todos empiezan con 4 menos de vida, y pierden un punto de lealtad al capitán.' }
        ] },

      // quien se queda solo no tiene con quién sentarse
      { who: 'quiroga', si: ['solo'], text: 'Bitácora del capitán. Les prometí a todos que iba a contestar sus preguntas en esta mesa, y ya no queda nadie que las haga.' },
      { who: 'ibarra', si: ['solo'], text: 'Bitácora del primer oficial. Hoy pongo rumbo a ese planeta, y por primera vez no tengo que discutirlo con nadie.' },
      { who: 'lucio', si: ['solo'], text: 'Bitácora. Me despertaron por si había que reemplazar al capitán. Nadie me avisó que iba a tener que reemplazarlos a todos.' },
      { who: GENTE, si: ['solo'], text: 'Bitácora. Me sigo sentando en la misma silla de siempre, aunque ahora estén todas libres.' },

      // lo que el capitán prometió en el casco (o lo que no quiso prometer)
      { si: ['preso:ibarra', 'con:quiroga'], text: 'La única silla vacía es la de Ibarra, que sigue en el calabozo. Nadie lo menciona, pero todos la miran.' },
      { who: '@contra', si: ['contra', '!preso:ibarra', 'dicho:planeta=despues'], text: 'Capitán, usted dio su palabra. Dijo que iba a contestar en la mesa, con todos sentados, y ya estamos todos sentados.' },
      { who: ['noemi', 'greta', 'clara', 'robles', 'dante'], si: ['contra', 'preso:ibarra', 'dicho:planeta=despues'], text: 'Capitán, usted dio su palabra. Dijo que iba a contestar en la mesa. Falta Ibarra, pero los demás estamos todos.' },
      { who: 'quiroga', si: ['contra', 'dicho:planeta=despues'], text: 'Sí, lo dije.' },
      { who: '@contra', si: ['contra', '!preso:ibarra', 'dicho:planeta=mision'], text: 'Capitán, usted dijo que hay gente que sigue viva porque nosotros vamos hacia ese punto. ¿Quiénes son? Díganos aunque sea un nombre.' },
      { who: '@contra', si: ['contra', '!preso:ibarra', '!dicho:planeta=mision', '!dicho:planeta=despues'], text: 'Capitán, desde el casco vimos un planeta al que podemos llegar. Explíquenos por qué no vamos hacia ahí.' },
      { who: 'quiroga', si: ['contra', '!preso:ibarra', '!dicho:planeta=mision', '!dicho:planeta=despues'], text: 'El rumbo no cambia.' },
      { who: '@contra', si: ['contra', '!preso:ibarra', '!dicho:planeta=mision', '!dicho:planeta=despues'], text: 'No le pregunté si cambia, le pregunté por qué.' },
      { who: ['greta', 'noemi', 'clara', 'dante'], si: ['contra', 'preso:ibarra', '!dicho:planeta=despues'], text: 'Ibarra no está en la mesa, así que lo pregunto yo, capitán. ¿Por qué no podemos ir a ese planeta?' },
      { si: ['contra'], text: 'El capitán deja el vaso y apoya las dos manos en la mesa. Todos dejan de comer.' },
      { who: 'quiroga', si: ['contra'], text: 'Está bien, tienen derecho a saberlo. Lo que llevamos en la bodega…' },

      // sin capitán: el rumbo, o el sobre
      { who: 'ibarra', si: ['!con_capitan', '!solo'], text: 'Hoy pongo rumbo a ese planeta. Si alguien no está de acuerdo, que lo diga ahora.' },
      { who: 'lucio', si: ['!con_capitan', '!solo'], text: 'Yo, por ejemplo. Antes de tocar el rumbo hay un sobre que tengo que…' },
      { who: GENTE, si: ['!con_capitan', 'sin:ibarra', 'sin:lucio', '!solo'], text: 'Alguien tiene que decidir adónde vamos, y yo no sé leer una carta de navegación. ¿Alguno de ustedes sí?' },

      { fx: 'vuelco', text: 'La mesa se va de costado, con los platos y con todos los que estaban sentados, como si la pared fuera el piso. Un segundo después, los platos quedan flotando.' },
      { who: ['nico', 'vera', 'amparo', 'clara', 'dante', 'noemi'], si: ['!solo'], text: '¿Qué fue eso? ¿Chocamos con algo?' },
      { who: ['maidana', 'robles', 'duarte', 'dante', 'noemi', 'greta', 'lucio', 'ibarra'], si: ['!solo'], otro: true, text: 'No chocamos. Falló la gravedad: tiró para un costado, y después se apagó.' },
      { who: ['clara', 'greta', 'robles', 'dante', 'noemi', 'maidana', 'nico', 'vera', 'amparo', 'duarte', 'lucio', 'ibarra', 'quiroga'], text: 'Lo veo en las cámaras de afuera. El enjambre se prendió del casco en {racimos} racimos, en las puntas de la nave, y está rompiendo todo lo que hay debajo.' },
      { who: ['noemi', 'nico', 'dante', 'amparo', 'vera', 'maidana', 'robles', 'duarte', 'greta', 'ibarra', 'lucio'], si: ['!solo'], otro: true, text: 'Enciendan las botas magnéticas. Sin gravedad se puede caminar por las paredes igual que por el piso, y por el techo también.' },

      // qué se puede hacer: lo que falló solo, hacerlo a propósito
      { who: ['greta', 'maidana', 'robles', 'nico', 'clara', 'dante', 'noemi', 'amparo', 'vera', 'lucio', 'ibarra', 'quiroga', 'duarte'], si: ['!solo'], text: 'Desde adentro no les podemos disparar. Para que se suelten hay que pegarles con algo pesado.' },
      { who: ['duarte', 'greta', 'robles', 'nico', 'maidana', 'ibarra', 'quiroga', 'lucio', 'clara', 'dante', 'noemi', 'amparo', 'vera'], si: ['!solo'], otro: true, text: 'Entonces hagamos a propósito lo que recién pasó solo. Desde el puente se puede encender la gravedad de golpe, hacia un lado o hacia el otro, y todo lo que esté suelto cae para ahí.' },
      { who: ['nico', 'greta', 'clara', 'dante', 'duarte', 'robles', 'noemi', 'maidana', 'amparo', 'vera', 'ibarra', 'lucio', 'quiroga'], si: ['!solo'], otro: true, text: 'Y cada punta de la nave tiene una compuerta de carga. Los racimos están justo del otro lado. Si la compuerta está abierta cuando todo caiga hacia ahí, lo que salga les pega de lleno.' },
      { who: ['robles', 'dante', 'maidana', 'clara', 'noemi', 'nico', 'greta', 'amparo', 'vera', 'lucio', 'quiroga', 'ibarra', 'duarte'], si: ['!solo'], otro: true, text: 'Y tenemos con qué pegarles. Los que están entrando son pesados: que nos sigan hasta el pasillo que da a esa compuerta, y van a salir por donde vinieron.' },
      { who: MANDA, si: ['solo'], text: 'Lo que recién pasó solo lo puedo hacer a propósito. En las puntas hay compuertas de carga, y los racimos están justo del otro lado. Si abro una y enciendo la gravedad para ahí, lo que salga les pega de lleno.' },
      { who: MANDA, si: ['solo'], text: 'Los que ya entraron me van a servir de peso. Abro la compuerta con la manivela, dejo que me sigan hasta el pasillo, y antes de que descargue me agarro yo.' },

      // el control de la gravedad
      { who: 'quiroga', si: ['preso:ibarra'], text: 'Abran el calabozo. Ibarra es quien mejor sabe manejar ese control, y lo necesito en el puente.' },
      { who: 'ibarra', si: ['preso:ibarra', 'con:quiroga'], text: 'Cada vez que la nave se rompe me dejan salir, capitán. Voy a empezar a desear que se rompa.' },
      { who: 'ibarra', si: ['!solo'], text: 'Voy al control. Tarda un rato en cargar y después descarga solo, estén listos o no. Lo único que puedo elegir es para qué lado, así que díganme qué compuerta van a abrir.' },
      { who: 'ibarra', si: ['solo'], text: 'El control tarda un rato en cargar y después descarga solo. Puedo elegir para qué lado, y con eso me tengo que arreglar.' },
      { who: ['greta', 'clara', 'robles', 'nico', 'duarte', 'dante', 'noemi', 'maidana', 'amparo', 'vera', 'lucio', 'quiroga'], si: ['sin:ibarra', '!solo'], text: 'El control tarda un rato en cargar y después descarga solo. Cualquiera de nosotros puede elegir para qué lado, pero el único que sabía hacerlo esperar era Ibarra.' },
      { who: MANDA, si: ['solo', 'sin:ibarra'], text: 'El control tarda un rato en cargar y después descarga solo. Si llego a tiempo elijo para qué lado, y si no, elige él.' },

      // por qué al abrirse el telón hay alguien en cada sala
      { who: ['quiroga', 'ibarra', 'robles', 'maidana', 'noemi', 'duarte', 'greta', 'dante', 'clara', 'lucio', 'amparo', 'nico', 'vera'], si: ['!solo', '!despiertos_max:5'], otro: true, text: 'Están entrando por varios lados a la vez, así que nos repartimos. Quiero por lo menos a alguien en cada sala.' },
      { who: ['quiroga', 'ibarra', 'robles', 'maidana', 'noemi', 'duarte', 'greta', 'dante', 'clara', 'lucio', 'amparo', 'nico', 'vera'], si: ['!solo', 'despiertos_max:5', '!despiertos_max:2'], otro: true, text: 'No alcanzamos para cubrir toda la nave, pero nos tenemos que repartir igual. Si alguien no puede solo, que vaya hacia el puente.' },
      { who: ['noemi', 'greta', 'duarte', 'robles', 'ibarra', 'quiroga', 'maidana', 'clara', 'dante', 'lucio', 'nico', 'amparo', 'vera'], si: ['!solo'], otro: true, text: 'Nosotros también pesamos. Las botas alcanzan para caminar, pero no van a aguantar ese tirón. Antes de cada descarga, todos a una agarradera.' },

      // el repaso: los mismos pasos que después se marcan en el objetivo
      { who: ['quiroga', 'ibarra', 'robles', 'noemi', 'maidana', 'greta', 'duarte', 'dante', 'clara', 'lucio', 'nico', 'amparo', 'vera'], si: ['!solo', '!despiertos_max:2'], otro: true, text: 'Entonces es así. Antes de cada descarga, uno abre la compuerta con la manivela, los demás llevan al enjambre al pasillo, y todos se agarran. Después la compuerta se cierra sola, y hay que empezar de nuevo.' },
      { who: ['quiroga', 'ibarra', 'robles', 'noemi', 'maidana', 'greta', 'duarte', 'dante', 'clara', 'lucio', 'nico', 'amparo', 'vera'], si: ['!solo', 'despiertos_max:2'], otro: true, text: 'Entonces es así. Antes de cada descarga, uno de los dos abre la compuerta con la manivela, el otro los lleva al pasillo, y los dos nos agarramos. Después la compuerta se cierra sola, y hay que empezar de nuevo.' },

      { fx: 'mapa', who: ['clara', 'greta', 'dante', 'robles', 'maidana', 'nico', 'noemi', 'duarte', 'amparo', 'vera', 'quiroga', 'ibarra', 'lucio'], si: ['!solo'], text: 'Cuiden a quien esté en el control de la gravedad. Los que vuelan no se caen, y van a ir directo para ahí.' },
      { fx: 'mapa', who: MANDA, si: ['solo'], text: 'Los que vuelan no se caen con la gravedad. De esos me voy a tener que ocupar yo.' }
    ],

    // Apenas pasa la primera descarga, con cada cual donde haya quedado.
    primer_giro: [
      { who: ['nico', 'amparo', 'clara', 'vera', 'dante', 'noemi', 'maidana', 'robles', 'duarte', 'greta'], si: ['!solo'], text: 'Se cayó todo para el costado, de golpe. No sé si me voy a acostumbrar.' },
      { who: ['duarte', 'greta', 'robles', 'noemi', 'quiroga', 'ibarra', 'maidana', 'clara', 'dante', 'lucio', 'nico', 'amparo', 'vera'], si: ['!solo'], otro: true, text: 'Ya no pesa nada otra vez. El que se agarró y quedó en una pared puede seguir caminando por ahí.' },
      { who: ['greta', 'robles', 'quiroga', 'ibarra', 'noemi', 'duarte', 'maidana', 'clara', 'dante', 'lucio', 'nico', 'amparo', 'vera'], si: ['!solo'], otro: true, text: 'Pero enseguida vuelve a descargar, y hacia otra sala. Es lo mismo de nuevo: abrir la compuerta de ahí, llevarlos al pasillo y agarrarse.' },
      { who: MANDA, si: ['solo'], text: 'Ya no pesa nada otra vez, y dentro de un rato vuelve a caer todo, hacia otra sala. Tengo que abrir esa compuerta antes, y pensar siempre una descarga por adelantado.' }
    ],

    compuerta: [
      { who: ['duarte', 'greta', 'nico', 'robles', 'noemi', 'clara', 'dante', 'maidana', 'amparo', 'vera', 'quiroga', 'ibarra', 'lucio'], si: ['!solo'], text: 'La compuerta está abierta, y va a seguir así hasta la próxima descarga. Cuando la gravedad tire para este lado, todo lo que esté en el pasillo sale por ahí, y eso nos incluye a nosotros.' },
      { who: ['robles', 'maidana', 'duarte', 'greta', 'noemi', 'dante', 'clara', 'quiroga', 'ibarra', 'nico', 'lucio', 'amparo', 'vera'], si: ['!solo'], otro: true, text: 'Ahora hay que traerlos. No gasten fuerza en matarlos a todos: mientras estén en el pasillo, son el peso que necesitamos.' },
      { who: MANDA, si: ['solo'], text: 'La compuerta está abierta, y va a seguir así hasta la próxima descarga. Cuando la gravedad tire para este lado, todo lo que esté en el pasillo sale por ahí, y yo también si me descuido. No me conviene matarlos a todos: son el peso que necesito.' },
      { who: 'ibarra', si: ['piloto:ibarra', '!solo'], text: 'Avísenme cuándo la quieren abajo, que de eso me encargo yo.' }
    ],

    // El primer racimo que se suelta: se confirma que funciona, y vuelve la pregunta de la mesa.
    racimo: [
      { text: 'El racimo se desprende entero y se aleja girando, con todas las patas buscando algo de qué prenderse.' },
      { who: ['nico', 'amparo', 'dante', 'clara', 'vera', 'maidana', 'robles'], si: ['!solo'], text: '¡Se soltó! ¡Funciona!' },
      { who: ['clara', 'greta', 'noemi', 'duarte', 'robles', 'vera', 'dante', 'maidana', 'nico', 'amparo'], si: ['!solo'], otro: true, text: 'Desde aquí se ve la bodega, y no tiene ni uno solo encima. Dan vueltas alrededor y no la tocan. Rompen todo lo demás.' },

      // con el capitán vivo: no se abre, y no dice por qué
      { who: '@contra', si: ['contra'], text: 'Es eso lo que quieren, capitán, y no van a parar hasta tenerlo. Abra la bodega y que se lo lleven.' },
      { who: 'quiroga', si: ['contra'], text: 'No.' },
      { who: '@contra', si: ['contra', 'bodega_perdida'], text: 'Esa bodega ya la dimos por perdida. ¿Qué es lo que estamos cuidando?' },
      { who: '@contra', si: ['contra', '!bodega_perdida', 'dicho:carga=confiesa'], text: 'Usted dijo que era un solo bulto y que no se podía apagar. No dijo que tampoco se pudiera soltar.' },
      { who: '@contra', si: ['contra', '!bodega_perdida', 'dicho:carga=niega'], text: 'Usted dijo que eran suministros. ¿Nos vamos a matar todos por unos suministros?' },
      { elige: 'bodega', si: ['contra'], titulo: '¿Qué contesta el capitán?', nota: 'La bodega no se abre. Lo que se elige es cómo decirlo.',
        opciones: [
          { v: 'orden', name: 'Es una orden', text: 'La bodega no se abre, y no se discute.' },
          { v: 'mentira', name: 'No buscan nada', text: 'Decir que son animales, y que rompen lo que encuentran. No es cierto, y quien los conozca lo va a notar.' },
          { v: 'admite', name: 'No puedo decir por qué', text: 'Admitir que hay un motivo, y que no lo puede contar.', marca: true }
        ] },
      { who: 'quiroga', si: ['contra', 'dec:bodega=orden'], text: 'La bodega no se abre, y es una orden. El que la toque responde ante mí.' },
      { who: ['maidana', 'robles', 'lucio'], si: ['contra', 'dec:bodega=orden'], text: 'Ya lo oyeron. Cada uno a lo suyo.' },
      { who: ['noemi', 'greta', 'clara', 'duarte'], si: ['contra', 'dec:bodega=orden'], otro: true, text: 'Nos estamos tirando contra las paredes por una puerta cerrada. Quería que alguien lo dijera en voz alta.' },
      { who: 'quiroga', si: ['contra', 'dec:bodega=mentira'], text: 'Son animales, no buscan nada. Rompen lo que encuentran, y hoy nos encontraron a nosotros.' },
      { who: ['nico', 'dante', 'maidana'], si: ['contra', 'dec:bodega=mentira'], text: 'Entonces nos los sacamos de encima y listo. Sigamos.' },
      { who: 'greta', si: ['contra', 'dec:bodega=mentira'], text: 'Hace meses que arreglo lo que rompen, capitán, y siempre rompen hacia el mismo lado.' },
      { who: 'duarte', si: ['contra', 'dec:bodega=mentira', 'sin:greta'], text: 'Un animal que no busca nada no da vueltas alrededor de una puerta, capitán.' },
      { who: 'lucio', si: ['contra', 'dec:bodega=mentira'], text: 'Hace días que nadie duerme bien. Cualquiera ve cosas donde no las hay. Sigamos.' },
      { who: 'quiroga', si: ['contra', 'dec:bodega=admite'], text: 'No puedo abrirla. Hay un motivo, y tampoco se los puedo decir. Ya sé cómo suena. Salgamos de esta, y después piensen de mí lo que quieran.' },
      { who: ['noemi', 'clara', 'vera', 'nico', 'dante', 'amparo'], si: ['contra', 'dec:bodega=admite'], text: 'Por lo menos esta vez no nos está mintiendo.' },
      { who: ['maidana', 'robles'], si: ['contra', 'dec:bodega=admite'], text: 'No hacía falta que diera explicaciones, capitán.' },
      { si: ['cambio:bodega'], text: '{cambio}' },
      { who: 'quiroga', si: ['solo'], text: 'Bitácora del capitán. Se soltó uno. Yo sé qué es lo que quieren, y no se lo voy a dar.' },

      // sin el capitán, el sobre de su reemplazo
      { who: ['ibarra', ...GENTE], si: ['!con_capitan', 'con:lucio', '!solo'], text: 'Lo que quieren está en la bodega. Abrámosla y que se lo lleven, que aquí ya no queda nadie que lo prohíba.' },
      { who: 'lucio', si: ['!con_capitan', '!solo'], text: 'Un momento.' },
      { si: ['!con_capitan', 'con:lucio', '!solo'], text: 'Lucio saca el sobre, lo abre delante de todos y lee la hoja. Después la dobla en cuatro y se la guarda.' },
      { who: 'lucio', si: ['!con_capitan', '!solo'], text: 'La bodega no se abre.' },
      { who: ['ibarra', 'noemi', 'greta', 'duarte', 'clara', 'nico', 'dante', 'robles', 'maidana', 'amparo', 'vera'], si: ['!con_capitan', 'con:lucio', '!solo'], text: '¿Qué más dice ese papel?' },
      { who: 'lucio', si: ['!con_capitan', '!solo'], text: 'Que nadie iba a estar de acuerdo.' },
      { who: 'lucio', si: ['solo'], text: 'Bitácora. Se soltó uno. Van por la bodega, como estaba previsto.' },

      // ni el capitán ni Lucio: no hay quien lo prohíba, y tampoco hay cómo
      { who: ['ibarra', ...GENTE], si: ['!con_capitan', 'sin:lucio', '!solo'], text: 'Lo que quieren está en la bodega. Si supiera cómo abrirla, se lo daba ahora mismo.' },
      { who: ['greta', 'duarte', 'nico', 'robles', 'clara', 'noemi', 'dante', 'maidana', 'amparo', 'vera'], si: ['!con_capitan', 'sin:lucio', '!solo'], otro: true, text: 'El capitán era el único que podía, y no le dijo a nadie cómo. Sigamos con los que quedan.' },
      { who: ['ibarra', ...GENTE], si: ['solo'], text: 'Bitácora. Se soltó uno. Dan vueltas alrededor de la bodega y no la tocan. Me gustaría saber qué hay ahí adentro.' }
    ],

    // La primera vez que se pierde a alguien por la caída, o por una compuerta.
    perdido: [
      { si: ['perdido:espacio', '!acelera'], text: '{perdido} sale de la nave por la compuerta. Por la radio se oye su respiración, cada vez más lejos.' },
      { si: ['perdido:caida'], text: '{perdido} no se levanta.' },
      { who: ['noemi', 'clara', 'vera', 'amparo', 'greta', 'duarte', 'robles', 'maidana', 'nico', 'dante', 'ibarra'], si: ['!perdido:nico', '!perdido:dante', '!solo'], text: 'Estaba ahí, al lado nuestro, hace un segundo.' },
      { who: MANDA, si: ['!solo', '!acelera'], otro: true, text: 'Ahora no podemos parar. Agárrense bien y sigan.' }
    ],

    // Se soltó el último: la nave queda libre, y los motores vienen empujando a fondo.
    libre: [
      { text: 'El último racimo se desprende, y por primera vez en horas no se oye nada que raspe el casco.' },
      { who: ['nico', 'vera', 'amparo', 'clara', 'dante', 'maidana', 'noemi'], si: ['!solo'], text: '¿Ya está? ¿Se terminó?' },
      { who: 'ibarra', si: ['piloto:ibarra', '!solo'], text: 'Todavía no. Los motores están a fondo desde que empezó esto, para que no nos llevaran, y ahora no hay nada que los frene.' },
      { who: ['greta', 'duarte', 'robles', 'nico', 'clara', 'maidana', 'dante', 'noemi', 'ibarra', 'quiroga', 'lucio', 'amparo', 'vera'], si: ['!piloto:ibarra', '!solo'], otro: true, text: 'Todavía no. Los motores estuvieron a fondo todo este tiempo para que no nos llevaran, y ahora no hay nada que los frene.' },
      { who: ['greta', 'duarte', 'robles', 'nico', 'clara', 'maidana', 'dante', 'noemi', 'quiroga', 'lucio', 'amparo', 'vera', 'ibarra'], si: ['!solo'], text: 'Cuando la nave arranque, todo lo que esté suelto se va a ir contra el fondo, y esa pared no va a aguantar.' },
      { who: ['quiroga', 'noemi', 'robles', 'dante', 'maidana', 'duarte', 'clara', 'ibarra', 'greta', 'nico', 'lucio', 'amparo', 'vera'], si: ['!solo'], otro: true, text: 'Agárrense de lo que sea. Y el que esté firme, que le dé la mano a alguien.' },
      { who: MANDA, si: ['solo'], text: 'Los motores están a fondo desde que empezó esto, y ya no hay nada que los frene. Cuando la nave arranque, todo lo que esté suelto se va contra el fondo. Tengo que agarrarme.' }
    ],

    final: [
      { fx: 'telon', lugar: 'Puente' },
      { si: ['!solo'], text: 'La nave deja de temblar. Por la sala trasera entra la luz de las estrellas, porque la pared del fondo ya no está.' },
      { si: ['solo'], text: 'La nave deja de temblar. Por la sala trasera entra la luz de las estrellas, porque la pared del fondo ya no está.' },

      // quién le dio la mano a quién
      { who: 'ibarra', si: ['sostiene:quiroga', 'sostenido:ibarra'], text: 'Pudo haberme soltado, capitán.' },
      { who: 'quiroga', si: ['sostiene:quiroga', 'sostenido:ibarra'], text: 'Sí, y nadie se habría enterado.' },
      { who: 'quiroga', si: ['sostiene:ibarra', 'sostenido:quiroga'], text: 'Pudo haberme soltado, Ibarra.' },
      { who: 'ibarra', si: ['sostiene:ibarra', 'sostenido:quiroga'], text: 'Lo pensé, capitán. Un segundo, pero lo pensé.' },
      { who: 'dante', si: ['sostiene:dante', 'sostenido:nico'], text: 'A ti no te suelto nunca, ya lo sabes.' },
      { who: 'nico', si: ['sostiene:nico', 'sostenido:dante'], text: '¿Ves? Esta vez te agarré yo.' },
      { who: '@sostenido', si: ['manos', '!sostenido:quiroga', '!sostenido:ibarra', '!sostenido:dante', '!sostenido:nico'], text: 'Gracias. Creí que me iba con la pared.' },

      { who: ['noemi', 'robles', 'maidana', 'clara', 'duarte', 'greta', 'vera', 'dante', 'amparo', 'nico', 'lucio', 'ibarra', 'quiroga'], si: ['cayeron', '!solo'], text: '{cayeron}. No quiero que nadie se olvide de lo que pasó hoy.' },
      { who: 'greta', si: ['!solo'], text: 'Ya cerré la puerta de la sala trasera. El aire aguanta y el motor responde, así que por hoy seguimos teniendo nave.' },
      { who: ['duarte', 'robles', 'clara', 'dante', 'maidana', 'nico', 'noemi', 'amparo', 'vera'], si: ['sin:greta', '!solo'], text: 'Ya cerré la puerta de la sala trasera. El aire aguanta y el motor responde, así que por hoy seguimos teniendo nave.' },
      { text: 'En la ventana del puente, justo en el centro, está el planeta que habían visto desde el casco.' },

      // y la conversación que quedó a medias
      { who: '@contra', si: ['con_capitan', 'con_contra'], text: 'Mire adónde quedamos apuntando, capitán. Ni siquiera tuve que tocar nada.' },
      { who: 'quiroga', si: ['con_capitan', 'con_contra'], text: 'Corrija el rumbo.' },
      { who: '@contra', si: ['con_capitan', 'con_contra'], text: 'En la mesa nos iba a decir algo.' },
      { who: 'quiroga', si: ['con_capitan', 'con_contra', 'dec:bodega=admite'], text: 'Y no pude. Corrija el rumbo, por favor.' },
      { who: 'quiroga', si: ['con_capitan', 'con_contra', '!dec:bodega=admite'], text: 'Corrija el rumbo.' },
      { who: '@contra', si: ['con_capitan', 'con_contra', 'mayoria'], text: 'Lo corrijo. Pero mañana, en la mesa, nos va a decir qué hay en esa bodega.' },
      { who: '@contra', si: ['con_capitan', 'con_contra', '!mayoria'], text: 'Hoy lo corrijo. Mañana se abre esa bodega, y no se lo estoy pidiendo.' },
      { si: ['con_capitan', 'con_contra', 'mayoria', '!despiertos_max:2'], text: 'Los demás vuelven a lo suyo sin decir nada. Pero nadie dijo que no.' },
      { si: ['con_capitan', 'con_contra', '!mayoria', '!contra_mayoria', '!despiertos_max:2'], text: 'Unos miran al capitán, y otros siguen mirando el planeta.' },
      { si: ['con_capitan', 'con_contra', 'contra_mayoria', '!despiertos_max:2'], text: 'Nadie vuelve a lo suyo. Siguen todos mirando el planeta, hasta que deja de verse.' },

      // sin capitán, o sin nadie
      { who: 'ibarra', si: ['!con_capitan', '!solo'], text: 'Ahí está. Esta vez no pienso corregir nada.' },
      { who: 'lucio', si: ['!con_capitan', '!solo'], text: 'Hay que volver al rumbo de antes. Es lo que dice el papel.' },
      { who: 'ibarra', si: ['!con_capitan', 'con:lucio'], text: 'Entonces mañana vamos a tener un problema, Lucio.' },
      { who: GENTE, si: ['!con_capitan', 'sin:ibarra', '!solo'], otro: true, text: 'Mañana decidimos si vamos. Pero antes quiero saber qué hay en esa bodega.' },
      { who: 'quiroga', si: ['solo'], text: 'Bitácora del capitán. Ahí está el planeta que Ibarra quería, justo adelante. Corrijo el rumbo.' },
      { who: 'ibarra', si: ['solo'], text: 'Bitácora del primer oficial. Ahí está, justo adelante. Mañana abro esa bodega, y después decido.' },
      { who: 'lucio', si: ['solo'], text: 'Bitácora. Hay un planeta justo adelante. No está en mis órdenes, así que corrijo el rumbo.' },
      { who: GENTE, si: ['solo'], text: 'Bitácora. Hay un planeta justo adelante. Mañana abro esa bodega, que ya no queda nadie que me lo prohíba.' }
    ],

    // lo último que dice cada uno, cuando lo que se lo lleva es una compuerta
    'cae-quiroga': [{ si: ['perdido:espacio'], text: 'No abran la bodega. Pase lo que pase, no la abran.' }],
    'cae-ibarra': [{ si: ['perdido:espacio'], text: 'El control… que alguien tome el control, no dejen que descargue solo.' }],
    'cae-greta': [{ si: ['perdido:espacio'], text: 'La que soldé yo aguantaba. Era yo la que no llegaba.' }],
    'cae-maidana': [{ si: ['perdido:espacio'], text: 'Así que esto era lo que se veía desde afuera.' }],
    'cae-noemi': [{ si: ['perdido:espacio'], text: 'No vengan a buscarme. Es una orden médica.' }],
    'cae-nico': [{ si: ['perdido:espacio', 'con:dante'], text: '¡Dante! ¡Dante, no llego!' }, { si: ['perdido:espacio'], text: 'Estaba agarrado… creí que estaba agarrado.' }],
    'cae-dante': [{ si: ['perdido:espacio', 'con:nico'], text: 'Nico, no te sueltes. Tú no te sueltes.' }, { si: ['perdido:espacio'], text: 'Cierren esa compuerta. Ya no hace falta que esperen.' }],
    'cae-robles': [{ si: ['perdido:espacio'], text: 'Teniente Robles, fuera de la nave. Sigan con la maniobra.' }],
    'cae-clara': [{ si: ['perdido:espacio'], text: '¿Me copian? Desde aquí se ve la nave entera. Es muy chica.' }],
    'cae-vera': [{ si: ['perdido:espacio'], text: 'Planten algo cuando lleguen. Lo que sea, adonde sea.' }],
    'cae-duarte': [{ si: ['perdido:espacio'], text: 'Toda la vida atando cargas, y el que se suelta soy yo.' }],
    'cae-amparo': [{ si: ['perdido:espacio'], text: 'Estoy bien, estoy bien… no, no estoy bien.' }],
    'cae-lucio': [{ si: ['perdido:espacio'], text: 'Había un plan para todo lo que pudiera salir mal. Esto no estaba.' }]
  },
  ...map
};
