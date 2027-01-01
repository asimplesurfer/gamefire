// Campaña de la nave, capítulo 5: Puertas adentro. El mapa (casillas, compuertas, cajas,
// terminales y unidades) está en nave3.map.js. La tripulación habla en español neutro.
//
// kind: 'descanso' elige las reglas del capítulo (ver «el descanso» en
// godot/src/core/game.gd): un turno franco en el comedor, con los mamparos de la cubierta
// cerrados. Quien se queda en la mesa conversa; quien sale trae cajas de los depósitos; la
// ingeniera abre y cierra compuertas desde la consola. Y quien robó la tarjeta del capitán
// aparece en el turno 3 en el pasillo de servicio, solo, a buscar pruebas.
//
// Las escenas se escriben como en nave2.js (who, si, at, fx, elige), con esto de más:
//   who   '@intruso' es quien robó la tarjeta, sea quien sea.
//   si    sala:id          esa sala se perdió (nave1: popa; nave2: la sala de relevo;
//                          tunel: la antesala de la bodega)
//         intruso          alguien robó la tarjeta en esta partida (intruso:id, quién)
//         grietas_min:n    en la antesala de la bodega (tunel) quedaron al menos n grietas
//         flag:nombre      una marca de la partida: llego (ya entró al pasillo de servicio),
//                          sigue (la consola lo sigue), revocada (le anularon la tarjeta),
//                          descubierto (el capitán sabe), tarde (no volvió a tiempo),
//                          retirado (salió por la compuerta), cayo (murió en el pasillo),
//                          temprano (terminó antes: ya no quedaba nada por hacer)
//         pruebas:n        cuántas terminales registró (pruebas_min:n, al menos n)
//         cajas:n          cuántas cajas hay en el comedor (trajo:tipo, al menos una de esas)
//         despensa_min:n   quedan al menos n cajas de comida en la despensa
//         sirvio:cual      cómo se repartió la comida (entera, media o ayuno)
//         abiertas         quedó alguna compuerta de la cubierta sin cerrar
//         prestigio_alto   el capitán conserva el prestigio que hace falta para castigar
//   fx    pasillo          la cámara va al pasillo de servicio, a quien lleva la tarjeta
//         esclusa          se oye la esclusa
//   at    'consola'        la cámara va a la consola de compuertas
//   En el texto: {despensa} ("Cuatro cajas de comida"), {cajas} ("Ocho cajas"), {abiertas} ("tres compuertas"), {npruebas}
//   ("dos registros"), {intruso} (su nombre), {sillas} ("Hay una silla vacía"), además de
//   {caidos}.
//
// charlas: las conversaciones de la mesa. Cada una es de dos (entre), que tienen que estar
// sentados; ocurre una sola vez y le gasta el turno solo a quien la empieza. efecto:
// lo que deja (xp para cada uno; lealtad: cuánto le cambia a cada uno hacia el capitán, y por,
// cómo queda anotado en su historial). Con una lista, vale el primer efecto cuya condición (si)
// se cumpla.

import map from './nave3.map.js';

const MESA = ['quiroga', 'maidana', 'noemi', 'robles', 'clara', 'dante', 'nico', 'greta', 'ibarra', 'amparo'];
const CUENTAN = ['vera', 'noemi', 'amparo', 'greta', 'maidana', 'robles', 'nico', 'dante', 'clara', 'ibarra', 'quiroga'];      // quién dice cuánta comida queda
const MANDO = ['quiroga', 'ibarra', 'maidana', 'robles', 'noemi', 'greta', 'clara', 'dante', 'nico', 'amparo', 'vera'];
const RESTO = ['maidana', 'robles', 'noemi', 'greta', 'clara', 'dante', 'nico', 'ibarra', 'amparo'];
const CONSOLA = ['greta', 'nico'];
const SALAS = ['greta', 'nico', 'maidana', 'noemi', 'quiroga', 'robles', 'ibarra', 'clara', 'dante', 'amparo'];

export const nave3 = {
  id: 'nave3',
  number: 5,
  campaign: 'Cimbel',
  title: 'Puertas adentro',
  place: 'Cubierta central',
  kind: 'descanso',
  fallPerTurn: 0,
  npcNeeded: 0,
  // quien habla sin estar en el tablero: la agrónoma, que reparte la comida (ver cosecha.js)
  voices: { vera: { name: 'Vera', look: 'veraCasco' } },
  script: {
    // Antes del nivel: la mesa. Cuánta tensión hay depende de las bajas y de las salas
    // perdidas. Quien robó la tarjeta se levanta y se va antes de que empiece el turno.
    intro: [
      { fx: 'telon', lugar: 'Comedor' },
      { text: 'Comedor de la cubierta central. Es la primera vez en muchos días que alguien se sienta.' },

      // sin bajas: la mesa completa
      { who: 'maidana', si: ['!bajas'], text: 'Sopa de sobre. Y la mesa completa. He salido de abordajes peores con mucho menos.' },
      { who: 'nico', si: ['!bajas'], text: '¿Siempre se come así después de pelear?' },
      { who: ['maidana', 'noemi', 'quiroga'], si: ['!bajas', 'con:nico'], text: 'Casi nunca. Aprovecha.' },
      // una baja: una silla vacía
      { si: ['una_baja'], text: '{sillas}. Nadie la corre de su lugar.' },
      { who: ['noemi', 'maidana', 'greta', 'nico', 'quiroga'], si: ['una_baja'], text: '{caidos}. Que alguien sirva su plato igual.' },
      { who: 'maidana', si: ['una_baja'], text: 'Es la costumbre. Se sirve, y no se toca.' },
      // varias: nadie come
      { si: ['varias_bajas'], text: '{sillas}. Nadie toca la comida.' },
      { who: ['noemi', 'maidana', 'greta', 'nico', 'quiroga'], si: ['varias_bajas'], text: '{caidos}. Quiero oír los nombres en voz alta, al menos una vez.' },
      { who: 'maidana', si: ['varias_bajas'], text: 'Anotados. Todos.' },
      { who: ['robles', 'dante', 'clara'], si: ['bajas'], text: 'Me dormí con esa gente a bordo. Nadie me dijo que no iba a volver a verla.' },
      { who: 'nico', si: ['varias_bajas'], text: 'No tengo hambre.' },
      { who: 'noemi', si: ['varias_bajas', 'con:nico'], text: 'Come igual. Es una orden médica.' },
      { who: 'maidana', si: ['varias_bajas', 'con:nico', 'sin:noemi'], text: 'Come igual, grumete. Ellos no te dejarían levantarte con el plato lleno.' },

      // las salas
      { who: 'greta', si: ['!sala:nave1', '!sala:nave2', '!sala:tunel'], text: 'La sala trasera sellada y la de relevo en pie. La nave está entera. Por ahora.' },
      { who: ['nico', 'maidana', 'noemi', 'quiroga'], si: ['!sala:nave1', '!sala:nave2', '!sala:tunel', 'sin:greta'], text: 'La sala trasera sellada y la de relevo en pie. La nave está entera.' },
      { who: SALAS, si: ['sala:nave1', '!sala:nave2'], text: 'Perdimos la sala trasera. Y el mamparo de babor quedó trabado: no cierra. Lo que hay del otro lado va a seguir entrando.' },
      { who: SALAS, si: ['!sala:nave1', 'sala:nave2', 'dormidos'], text: 'Perdimos la sala de relevo, con gente dormida adentro. Y el mamparo de estribor quedó trabado: no cierra.' },
      { who: SALAS, si: ['!sala:nave1', 'sala:nave2', '!dormidos'], text: 'Perdimos la sala de relevo. Y el mamparo de estribor quedó trabado: no cierra.' },
      { who: SALAS, si: ['sala:nave1', 'sala:nave2'], text: 'Perdimos la sala trasera y perdimos la de relevo. Hay dos mamparos trabados, uno a cada banda. Esta cubierta ya no se cierra del todo.' },
      { who: 'maidana', si: ['sala:nave1', 'sala:nave2'], text: 'Dos salas cedidas. En mi lista eso también se anota.' },
      { who: ['greta', 'nico', 'noemi', 'maidana', 'robles'], si: ['sala:tunel'], text: 'De la antesala de la bodega no quedó nada. Ahora, entre esa puerta y el vacío, hay un solo mamparo.' },
      { who: ['noemi', 'maidana', 'greta', 'robles', 'nico', 'clara', 'dante', 'vera', 'amparo', 'ibarra'], si: ['antesala_muertos'], text: '{adentro}. Del otro lado del vidrio.' },
      { who: 'quiroga', si: ['antesala_muertos', 'pudo', '!solo'], text: 'Lo sé. Estaba ahí.' },
      { who: SALAS, si: ['puerta_rota', '!solo'], text: 'La puerta de la bodega quedó partida. La segunda aguanta. Nadie sabía que había una segunda.' },
      { who: ['greta', 'nico', 'maidana', 'noemi', 'robles', 'quiroga'], si: ['grietas_min:2', '!grietas_min:4'], text: 'Y dejamos grietas sin sellar ahí abajo. Lo que entró por ellas ya encontró uno de los conductos de esta cubierta.' },
      { who: ['greta', 'nico', 'maidana', 'noemi', 'robles', 'quiroga'], si: ['grietas_min:4'], text: 'Y dejamos grietas sin sellar ahí abajo. Lo que entró por ellas ya encontró los conductos de esta cubierta, los de las dos bandas.' },
      { who: ['noemi', 'clara', 'dante', 'nico', 'greta', 'robles', 'maidana', 'amparo', 'ibarra'], si: ['sala:nave2', 'dormidos'], text: 'Quedó gente dormida ahí adentro. ¿Alguien piensa volver por ella?' },
      { who: 'quiroga', si: ['sala:nave2', 'dormidos'], text: 'Cuando haya con qué. Hoy no.' },

      // la despensa: se decide cuánto se sirve
      { who: CUENTAN, si: ['despensa_min:1'], text: '{despensa}: es lo que queda en la despensa. Lo que se sirva hoy no se sirve mañana.' },
      { who: CUENTAN, si: ['!despensa_min:1'], text: 'La despensa está vacía. Hay agua caliente, y no mucho más.' },
      { elige: 'racion', titulo: '¿Cuánta comida se reparte?', nota: 'Quedan en la despensa: {despensa}. No se produce más.', si: ['despensa_min:1'],
        opciones: [
          { v: 'entera', name: 'Ración entera', si: ['despensa_min:2'], text: 'Gasta dos cajas. Todos juegan este capítulo con 3 más de vida.' },
          { v: 'media', name: 'Media ración', text: 'Gasta una caja. Todos empiezan con su vida de siempre.', marca: true },
          { v: 'ayuno', name: 'Nada', text: 'No gasta. Todos empiezan con 4 menos de vida, y pierden un punto de lealtad al capitán.' }
        ] },
      { who: 'vera', si: ['sirvio:entera'], text: 'Platos llenos, entonces. Coman despacio.' },
      { who: 'vera', si: ['sirvio:media'], text: 'Media ración. Alcanza para estar de pie.' },
      { who: 'vera', si: ['sirvio:ayuno'], text: 'Hoy no se come. No lo hagamos costumbre.' },
      { who: ['maidana', 'noemi', 'dante', 'greta', 'nico', 'robles', 'ibarra', 'amparo', 'quiroga'], si: ['murio:clara', 'con:vera'], text: 'Vera. ¿Ya sabe usar el proyector de Clara?' },
      { who: 'vera', si: ['murio:clara'], text: 'Ayer alumbré la pared. Hoy, casi siempre, a quien apunto.' },

      // el turno franco
      { who: 'quiroga', si: ['!flag:corto', '!solo'], text: 'Turno franco hasta el cambio de guardia. Quien salga, que traiga algo a esta mesa: raciones, botiquín, células, chapas. Lo que no esté en el comedor cuando termine el turno no cuenta para lo que viene.' },
      { who: 'quiroga', si: ['flag:corto', '!solo'], text: 'Turno franco, y más corto de lo que quisiera: con lo que perdimos, no hay tiempo para más. Quien salga, que traiga algo a esta mesa: raciones, botiquín, células, chapas.' },
      { who: MANDO, si: ['solo'], text: 'Turno franco hasta el cambio de guardia. Me toca salir, y traer lo que pueda a esta mesa: raciones, botiquín, células, chapas. Lo que no esté en el comedor cuando termine el turno no cuenta para lo que viene.' },
      { who: RESTO, si: ['sin:quiroga', '!solo'], text: 'Turno franco hasta el cambio de guardia. Quien salga, que traiga algo a esta mesa: raciones, botiquín, células, chapas. Lo que no esté en el comedor cuando termine el turno no cuenta para lo que viene.' },
      { who: 'noemi', text: 'Raciones, primero. En esta nave ya no crece nada: lo que no se junte hoy, no está.' },

      // la consola
      { who: 'greta', text: 'El comedor y los depósitos están en cierre de emergencia desde el abordaje. Los cortes de los dos pasillos largos quedaron abiertos, y por ahí corren. Desde esta consola abro y cierro dos por turno. Un mamparo cerrado no lo pasa nadie: ni nosotros, ni ellos. Y la consola no me dice qué hay detrás: eso se sabe al abrir.' },
      { who: 'greta', text: 'Y los que queden abiertos cuando termine el turno, abiertos se quedan. Por ahí va a seguir entrando lo que ande suelto.' },
      { who: 'nico', si: ['sin:greta'], text: 'Greta me enseñó la consola de compuertas. No soy ella: una orden por turno. Los cortes de los dos pasillos largos quedaron abiertos. Un mamparo cerrado no lo pasa nadie, ni nosotros ni ellos. Y no se sabe qué hay detrás hasta abrirlo.' },
      { who: ['maidana', 'noemi', 'robles', 'quiroga', 'clara', 'dante', 'ibarra', 'amparo'], si: ['sin:greta', 'sin:nico'], text: 'Nadie sabe manejar la consola. Cada compuerta habrá que moverla a mano, desde al lado.' },

      // quien robó la tarjeta se va
      { who: 'ibarra', si: ['intruso:ibarra', 'con:quiroga'], text: 'Con permiso, capitán. Voy a revisar las guardias de proa. Sigan sin mí.' },
      { who: 'quiroga', si: ['intruso:ibarra'], text: 'No tarde, Ibarra.' },
      { who: 'ibarra', si: ['intruso:ibarra', 'sin:quiroga'], text: 'Sigan sin mí. Revisé el camarote del capitán, y ahí estaba su tarjeta. Quiero saber qué puertas abría.' },
      { who: '@intruso', si: ['intruso', '!intruso:ibarra'], text: 'No tengo hambre. Voy a caminar un poco.' },
      { si: ['intruso'], text: '{intruso} se levanta de la mesa y sale del comedor.' },

      { fx: 'mapa', text: 'La cubierta central. El comedor está cerrado. En los dos pasillos largos, con los cortes abiertos, se oye rascar.' },
      { who: MANDO, text: 'Con el cierre de emergencia, nadie sabe en qué depósito quedó cada cosa. Habrá que abrir y mirar.' },
      { who: ['maidana', 'robles', 'noemi', 'greta', 'nico', 'quiroga'], si: ['!solo'], text: 'Quien carga una caja no puede pelear. Que nadie salga solo.' }
    ],

    // Turno llega: quien robó la tarjeta aparece en el pasillo de servicio.
    llegada: [
      { fx: 'pasillo', text: 'Pasillo de servicio de babor. Cerrado con la llave del capitán desde el día de la salida.' },
      { who: 'ibarra', si: ['con:quiroga'], text: 'La tarjeta del capitán. Veinte años sin soltarla, y hoy la dejó en el abrigo mientras servían la sopa.' },
      { who: 'ibarra', si: ['sin:quiroga'], text: 'La tarjeta del capitán. Ya no la necesita. Yo sí.' },
      { who: 'ibarra', text: 'Cuatro puertas que solo él abría. Si en esta nave hay respuestas, están detrás de alguna.' },
      { who: 'clara', si: ['intruso:clara'], text: 'La tarjeta del capitán. Dicen que la radio dejó de responder sola. Quiero ver quién la hizo callar.' },
      { who: 'dante', si: ['intruso:dante'], text: 'La tarjeta del capitán. En esta nave se muere por órdenes que nadie leyó. Yo quiero leerlas.' },
      { who: 'nico', si: ['intruso:nico'], text: 'La tarjeta del capitán. No debería tenerla. Pero alguien tiene que mirar qué hay detrás de estas puertas.' },
      { who: 'noemi', si: ['intruso:noemi'], text: 'La tarjeta del capitán. Llevo la cuenta de los muertos de esta nave. Quiero saber para qué.' },
      { who: '@intruso', si: ['con:quiroga'], text: 'Tengo hasta el cambio de guardia. Si para entonces no volví a la mesa, me van a echar en falta.' },
      { who: '@intruso', si: ['sin:quiroga'], text: 'Tengo hasta el cambio de guardia. Y aquí adentro hay algo que se mueve.' }
    ],

    // Lo ve quien maneja la consola. La ingeniera decide; el grumete lo dice en voz alta.
    tarjeta: [
      { who: 'greta', at: 'consola', text: 'El registro de compuertas marca una apertura en el pasillo de servicio de babor. Con la tarjeta del capitán.' },
      { at: 'consola', text: 'El capitán está en esta cubierta, lejos de babor. Solo Greta mira esa pantalla.' },
      { elige: 'tarjeta', titulo: 'La tarjeta del capitán se usó donde el capitán no está',
        nota: 'Lo que Greta haga ahora cambia de qué lado queda.',
        opciones: [
          { v: 'calla', name: 'Callar', text: 'Greta no dice nada y sigue esa tarjeta desde la consola: desde ahora puede abrirle y cerrarle compuertas a quien la lleva. El capitán no se entera. Greta pierde un punto de lealtad al capitán, y otro por cada compuerta que le abra.', marca: true },
          { v: 'avisa', name: 'Avisar al capitán', text: 'El capitán anula la tarjeta: quien la lleva ya no abre nada más y tiene que volver. Greta gana lealtad al capitán, y al terminar el descanso el capitán decide qué hace con quien le robó.' }
        ] },
      { who: 'greta', si: ['dec:tarjeta=calla'], at: 'consola', text: '…Un error del registro. Lo dejo correr.' },
      { si: ['dec:tarjeta=calla'], at: 'consola', text: 'Greta no borra el aviso. Lo pasa a su pantalla, donde nadie más mira.' },
      { who: 'greta', si: ['dec:tarjeta=avisa'], text: 'Capitán. Alguien está usando su tarjeta en el pasillo de servicio de babor.' },
      { who: 'quiroga', si: ['dec:tarjeta=avisa'], text: '…Anule esa tarjeta. Ahora.' },
      { who: 'greta', si: ['dec:tarjeta=avisa'], text: 'Anulada.' },
      { who: ['maidana', 'robles'], si: ['dec:tarjeta=avisa'], text: '¿Quién falta en esta mesa?' },
      { si: ['dec:tarjeta=avisa'], text: 'Nadie contesta. Todos miran la silla de {intruso}.' }
    ],
    tarjetaNico: [
      { who: 'nico', at: 'consola', text: 'Capitán… la consola dice que su tarjeta acaba de abrir una compuerta en el pasillo de servicio de babor. ¿No la tiene usted?' },
      { who: 'quiroga', text: '…Anule esa tarjeta, grumete. Ahora.' },
      { who: 'nico', text: 'Anulada. ¿Hice algo mal?' },
      { who: ['maidana', 'robles'], text: 'Tú no. Mira qué silla está vacía.' },
      { who: 'noemi', si: ['sin:maidana', 'sin:robles', '!intruso:noemi'], text: 'Tú no. Mira qué silla está vacía.' },
      { who: 'quiroga', si: ['sin:maidana', 'sin:robles', 'sin:noemi'], text: 'Usted no. Mire qué silla está vacía.' },
      { who: 'quiroga', si: ['sin:maidana', 'sin:robles', 'intruso:noemi'], text: 'Usted no. Mire qué silla está vacía.' }
    ],
    // Sin capitán no hay a quién avisarle: quien maneja la consola lo sigue.
    tarjetaMando: [
      { who: CONSOLA, at: 'consola', text: 'La tarjeta del capitán abrió el pasillo de servicio de babor. Es {intruso}.' },
      { who: CONSOLA, at: 'consola', text: 'Lo sigo desde la consola: puedo abrirle y cerrarle compuertas ahí adentro.' }
    ],
    // Le anularon la tarjeta: lo nota en la primera puerta.
    anulada: [
      { fx: 'pasillo', who: '@intruso', text: 'La tarjeta ya no responde. La anularon… Ya lo saben.' },
      { who: '@intruso', text: 'Lo que haya visto hasta aquí es todo lo que me llevo. Hay que volver.' }
    ],

    // Las cuatro terminales. Cada una es una prueba.
    prueba_radio: [
      { text: 'Registro de la radio de largo alcance. Último estado: «transmisor apagado desde el puente». La fecha es la del día de la salida.' },
      { who: '@intruso', text: 'No se rompió en el abordaje. La apagaron antes de zarpar. Y al puente llega una sola tarjeta: esta.' },
      // la nave anotó también lo de la antesala, y que el capitán la pudo parar (capítulo 4)
      { si: ['pudo'], text: 'Más abajo, la última entrada: «Antesala de la bodega. Apertura al vacío ordenada desde el puente. Se cancela con la tarjeta del capitán. En espera… en espera… Sin respuesta».' },
      { who: '@intruso', si: ['pudo', 'antesala_muertos'], text: 'Esperó hasta el final. Esperaba esta tarjeta.' },
      { who: '@intruso', si: ['pudo', 'antesala_muertos'], text: '{adentro}. Del otro lado del vidrio. Y él la tenía en el bolsillo.' },
      { who: '@intruso', si: ['pudo', '!antesala_muertos'], text: 'Dijo que no se podía parar. Salimos todos, sí. Pero dijo que no se podía.' }
    ],
    prueba_cartas: [
      { text: 'Carta de navegación. El rumbo termina en un punto sin nombre: ni colonia, ni estación, ni baliza de puerto.' },
      { who: '@intruso', text: 'Once semanas de viaje hacia un lugar donde las cartas no ponen nada.' }
    ],
    prueba_manifiesto: [
      { text: 'Manifiesto de carga. Un solo bulto. Sin peso declarado, sin destinatario. Una sola instrucción: «mantener encendido».' },
      { who: '@intruso', text: 'A una colonia no se le lleva algo que tiene que seguir encendido en la bodega.' }
    ],
    prueba_orden: [
      { text: 'La orden de zarpe, sellada. Faltan casi todas las hojas. En la que queda se lee: «la tripulación no será informada».' },
      { text: 'Y arriba, el nombre de la operación. Una sola palabra: CIMBEL.' },
      { who: '@intruso', text: 'No sé qué significa. Pero alguien la eligió con cuidado.' }
    ],

    // Sale por la compuerta de retirada.
    retirada: [
      { who: '@intruso', si: ['!flag:descubierto', 'con:quiroga', 'pruebas_min:1'], text: 'Suficiente. Si vuelvo a la mesa antes del cambio de guardia, esto no pasó.' },
      { who: '@intruso', si: ['!flag:descubierto', 'con:quiroga', 'pruebas:0'], text: 'No. Si el capitán tiene algo que contarnos, que lo cuente él. Vuelvo a la mesa.' },
      { who: '@intruso', si: ['flag:descubierto', 'pruebas_min:1'], text: 'Vuelvo. Que me lo pregunten mirándome a la cara.' },
      { who: '@intruso', si: ['flag:descubierto', 'pruebas:0'], text: 'Vuelvo sin haber leído nada. Que me lo pregunten mirándome a la cara.' },
      { who: '@intruso', si: ['sin:quiroga', 'pruebas_min:1'], text: 'Suficiente por hoy. Esto lo tiene que oír el resto.' },
      { who: '@intruso', si: ['sin:quiroga', 'pruebas:0'], text: 'Hoy no. Vuelvo con el resto.' }
    ],

    // Termina el descanso con él todavía adentro: lo echan en falta.
    tarde: [
      { who: ['maidana', 'robles', 'noemi', 'nico', 'dante', 'clara', 'greta', 'amparo', 'vera'], si: ['con:quiroga'], text: 'Cambio de guardia. Falta {intruso}.' },
      { who: 'quiroga', text: '…Y falta mi tarjeta.' }
    ],

    // Cae la operadora, y quien repartía la comida deja la mesa y toma su proyector.
    proyector: [
      { who: 'vera', text: 'Su proyector sigue encendido. Alguien tiene que sostenerlo.' }
    ],

    // Con el turno terminado: de retrato a retrato, sin el mapa a la vista.
    final: [
      { fx: 'telon', lugar: 'Comedor' },
      { si: ['!flag:temprano'], text: 'Cambio de guardia. Termina el turno franco.' },
      { si: ['flag:temprano'], text: 'Está todo en su lugar, y todavía queda tiempo. El turno franco termina antes.' },
      { who: ['noemi', 'maidana', 'robles', 'greta', 'nico', 'dante', 'clara', 'quiroga'], si: ['!cajas:0'], text: '{cajas} en el comedor.' },
      { who: ['noemi', 'maidana', 'robles', 'greta', 'nico', 'dante', 'clara', 'quiroga'], si: ['cajas:0'], text: 'No trajimos nada. Ni una caja.' },
      { who: 'vera', si: ['trajo:raciones'], text: 'Las raciones, a la despensa. Con esto tenemos {despensa}.' },
      { who: 'vera', si: ['!trajo:raciones', 'despensa_min:1'], text: 'Nadie trajo raciones. En la despensa hay {despensa}.' },
      { who: 'vera', si: ['!trajo:raciones', '!despensa_min:1'], text: 'Nadie trajo raciones. Y la despensa está vacía.' },
      { who: ['noemi', 'maidana', 'greta', 'dante', 'nico', 'robles', 'ibarra', 'quiroga'], si: ['sin:vera', 'trajo:raciones'], text: 'Las raciones, a la despensa. Con esto hay {despensa}. Y falta quien lleve la cuenta.' },
      { who: ['noemi', 'maidana', 'greta', 'dante', 'nico', 'robles', 'ibarra', 'quiroga'], si: ['sin:vera', '!trajo:raciones'], text: 'Nadie trajo raciones. Y Vera era la única que sabía estirar las que quedan.' },
      { who: 'noemi', cara: 'alegre', si: ['trajo:botiquin'], text: 'Hay botiquín. Aunque yo esté para curar, cada uno va a llevar su dosis.' },
      { who: ['maidana', 'robles', 'nico', 'dante', 'clara', 'quiroga'], si: ['trajo:botiquin', 'sin:noemi', 'sin:amparo'], text: 'Hay botiquín. Sin médica, es lo único que tenemos.' },
      { who: 'amparo', si: ['trajo:botiquin'], text: 'Hay botiquín. Trae instrucciones. Las leí dos veces. Igual, que cada uno lleve su dosis, por si no me acuerdo.' },
      { who: CONSOLA, si: ['!abiertas', '!sala:nave1', '!sala:nave2'], text: 'Todos los mamparos cerrados. Esta cubierta queda limpia.' },
      { who: CONSOLA, si: ['!abiertas', 'sala:nave1'], text: 'Cerré todo lo que cierra. Lo trabado, trabado queda.' },
      { who: CONSOLA, si: ['!abiertas', '!sala:nave1', 'sala:nave2'], text: 'Cerré todo lo que cierra. Lo trabado, trabado queda.' },
      { who: CONSOLA, si: ['abiertas'], text: 'Quedaron {abiertas} sin cerrar. Por ahí va a seguir entrando lo que ande suelto.' },
      { who: ['maidana', 'robles', 'noemi', 'quiroga'], si: ['abiertas', 'sin:greta', 'sin:nico'], text: 'Quedaron {abiertas} sin cerrar. Por ahí va a seguir entrando lo que ande suelto.' },

      // quien robó la tarjeta no volvió
      { who: ['noemi', 'maidana', 'robles', 'nico', 'greta', 'dante', 'clara', 'amparo', 'vera'], si: ['flag:cayo', 'intruso:ibarra', 'con:quiroga'], text: '{intruso} no volvió. Dijo adónde iba, y ahí no está.' },
      { who: ['noemi', 'maidana', 'robles', 'nico', 'greta', 'dante', 'clara', 'amparo', 'vera'], si: ['flag:cayo', '!intruso:ibarra'], text: '{intruso} no volvió. Dijo que iba a caminar un poco.' },
      { who: ['noemi', 'maidana', 'robles', 'nico', 'greta', 'dante', 'clara', 'amparo', 'vera'], si: ['flag:cayo', 'intruso:ibarra', 'sin:quiroga'], text: '{intruso} no volvió. Iba a abrir las puertas del capitán.' },
      { who: 'quiroga', si: ['flag:cayo', '!flag:descubierto'], text: 'Mañana se revisa la nave. Hoy, a sus puestos.' },
      { who: 'quiroga', si: ['flag:cayo', 'flag:descubierto'], text: 'Sé dónde está. Y sé con qué tarjeta entró.' },

      // volvió a tiempo y nadie lo sabe
      { si: ['flag:retirado', '!flag:descubierto', 'con:quiroga'], text: '{intruso} vuelve a su silla. Nadie pregunta.' },
      { who: 'quiroga', si: ['flag:retirado', '!flag:descubierto', 'intruso:ibarra'], text: 'Llega tarde, Ibarra.' },
      { who: 'ibarra', si: ['flag:retirado', '!flag:descubierto', 'con:quiroga'], text: 'Las guardias de proa, capitán. Sin novedad.' },
      { si: ['flag:retirado', '!flag:descubierto', 'con:quiroga', 'pruebas_min:2'], text: '{intruso} no dice una palabra. Mira al capitán como si lo viera por primera vez.' },
      { si: ['flag:retirado', '!flag:descubierto', 'con:quiroga', 'pruebas:0'], text: '{intruso} se queda con los demás. No hace preguntas.' },
      { si: ['flag:retirado', '!flag:descubierto', 'con:quiroga', 'pruebas_min:1', 'dec:tarjeta=calla'], text: 'Desde la consola, Greta lo mira a él. Los dos saben.' },

      // sin capitán: lo cuenta a todos
      { who: '@intruso', si: ['sin:quiroga', 'pruebas_min:1'], text: 'Abrí las puertas del capitán. Leí {npruebas}. Lo que dicen lo tienen que leer todos.' },
      { who: '@intruso', si: ['sin:quiroga', 'pruebas:0'], text: 'Abrí las puertas del capitán y no llegué a leer nada. Hay que volver.' },
      // (con la tarjeta no alcanza: la llave que falta la tiene Duarte, que duerme; capítulo 7)
      { who: '@intruso', si: ['sin:quiroga'], text: 'También probé la de la bodega. Con la tarjeta no alcanza: pide además una llave, y no sé quién la tiene.' },
      { who: 'maidana', si: ['sin:quiroga', 'intruso', 'pruebas_min:1'], text: 'El capitán tenía sus razones. Las tenía.' },

      // descubierto: el capitán lo enfrenta
      { who: 'quiroga', si: ['flag:descubierto', '!flag:cayo'], text: 'Mi tarjeta, {intruso}.' },
      { who: '@intruso', si: ['flag:descubierto', 'con:quiroga', 'pruebas_min:1'], text: 'Su tarjeta, capitán. Y sus puertas. Leí {npruebas}. ¿Quiere que cuente lo que dicen, o lo cuenta usted?' },
      { who: '@intruso', si: ['flag:descubierto', 'con:quiroga', 'pruebas:0'], text: 'Su tarjeta, capitán. No llegué a leer nada. Pero ahora sé que hay algo que leer.' },
      { who: ['maidana', 'robles'], si: ['flag:descubierto', 'con:quiroga', '!flag:cayo'], text: 'Eso es traición a las órdenes, capitán.' },

      // sin prestigio, el capitán no puede castigar a nadie
      { si: ['flag:descubierto', 'con:quiroga', '!flag:cayo', '!prestigio_alto'], text: 'El capitán mira la mesa. Nadie se mueve para respaldarlo.' },
      { who: 'quiroga', si: ['flag:descubierto', '!flag:cayo', '!prestigio_alto'], text: '…Devuélvala. Y que no se repita.' },
      { who: '@intruso', si: ['flag:descubierto', 'con:quiroga', '!prestigio_alto'], text: 'No va a hacer falta repetirlo.' },
      { who: ['maidana', 'robles'], si: ['flag:descubierto', 'con:quiroga', '!flag:cayo', '!prestigio_alto'], text: 'Capitán… lo vieron todos.' },

      // con prestigio, decide
      { si: ['flag:descubierto', 'con:quiroga', '!flag:cayo', 'prestigio_alto'], elige: 'juicio', titulo: '¿Qué hace el capitán con quien le robó la tarjeta?',
        nota: 'El capitán conserva su prestigio: la tripulación va a acatar lo que decida. Cualquier salida le cuesta algo.',
        opciones: [
          { v: 'nada', name: 'Dejarlo pasar', text: 'Una amonestación delante de todos, y sigue en su puesto. El capitán pierde prestigio: la tripulación vio que se lo puede desobedecer.', marca: true },
          { v: 'preso', name: 'Encerrarlo', text: 'Traidor a las órdenes: queda prisionero en el calabozo. La tripulación lo pierde hasta que alguien lo saque de ahí, y quienes confiaban en él le pierden lealtad al capitán.' },
          { v: 'espacio', name: 'Lanzarlo al espacio', text: 'La pena del reglamento para un motín. Muere, y con él lo que averiguó. Nadie vuelve a robarle al capitán, y casi toda la tripulación le pierde lealtad.' }
        ] },
      { who: 'quiroga', si: ['dec:juicio=nada'], text: 'Devuelva la tarjeta. Queda amonestado, delante de todos. La próxima vez no habrá mesa.' },
      { who: '@intruso', si: ['dec:juicio=nada'], text: 'A la orden.' },
      { who: ['maidana', 'robles'], si: ['dec:juicio=nada'], text: 'Capitán… con respeto: lo vieron todos.' },
      { who: 'quiroga', si: ['dec:juicio=preso', 'con:maidana'], text: 'Maidana. Al calabozo. Queda relevado de su puesto por traición a las órdenes.' },
      { who: 'quiroga', si: ['dec:juicio=preso', 'sin:maidana'], text: 'Al calabozo. Queda relevado de su puesto por traición a las órdenes.' },
      { who: 'maidana', si: ['dec:juicio=preso'], text: 'A la orden.' },
      { who: '@intruso', si: ['dec:juicio=preso', 'pruebas_min:1'], text: 'Pregúntenle por la radio. Pregúntenle adónde vamos.' },
      { who: '@intruso', si: ['dec:juicio=preso', 'pruebas:0'], text: 'Pregúntenle qué guarda detrás de esas puertas.' },
      { who: 'noemi', si: ['dec:juicio=preso'], text: 'Nos quedan pocas manos, capitán. Acaba de encerrar dos.' },
      { who: 'quiroga', si: ['dec:juicio=espacio'], text: 'El reglamento tiene una sola pena para esto. Esclusa de babor.' },
      { who: 'noemi', si: ['dec:juicio=espacio'], text: 'No. Capitán, no.' },
      { who: 'maidana', si: ['dec:juicio=espacio'], text: '…A la orden.' },
      { who: '@intruso', si: ['dec:juicio=espacio', 'pruebas_min:1'], text: 'Pregúntenle adónde vamos. Pregúntenselo todos los días.' },
      { who: '@intruso', si: ['dec:juicio=espacio', 'pruebas:0'], text: 'Si me mata por abrir una puerta, piensen qué hay detrás.' },
      { fx: 'esclusa', si: ['dec:juicio=espacio'], text: 'La esclusa de babor se abre una vez y se cierra. En el comedor nadie habla.' },
      { who: ['nico', 'clara', 'dante', 'noemi'], si: ['dec:juicio=espacio', 'intruso:ibarra'], text: 'Era su primer oficial.' },
      { who: 'greta', si: ['dec:juicio=espacio', 'dec:tarjeta=avisa'], text: 'Yo di el aviso. No pensé que…' },
      { who: 'quiroga', si: ['dec:juicio=espacio'], text: 'Ahora lo saben. A sus puestos.' },

      { who: MANDO, si: ['!dec:juicio=espacio', '!solo'], text: 'Se terminó el descanso. A sus puestos.' },
      { who: MANDO, si: ['solo'], text: 'Se terminó el descanso.' }
    ]
  },

  // Las conversaciones de la mesa (ver arriba).
  charlas: [
    { id: 'capitan_nico', entre: ['quiroga', 'nico'], name: 'El capitán y el grumete',
      efecto: [{ si: 'murio:dante', xp: 15 }, { xp: 15, lealtad: { nico: 1 }, por: 'El capitán lo sentó a su mesa y conversó con él' }],
      lines: [
        { who: 'quiroga', text: 'Grumete. Se sienta como si fuera a pedir permiso para comer.' },
        { who: 'nico', text: 'Es la primera vez que como en esta mesa, capitán.' },
        { who: 'quiroga', si: ['!murio:dante'], text: 'Su hermano se enroló para cuidarlo. Por lo que vi en la sala trasera, va a terminar siendo al revés.' },
        { who: 'nico', si: ['!murio:dante'], text: '¿Puedo preguntarle qué hay en la colonia, capitán?' },
        { who: 'quiroga', si: ['!murio:dante'], text: 'Puede preguntar. Coma.' },
        { who: 'nico', si: ['murio:dante'], text: 'Usted dio la orden.' },
        { who: 'quiroga', si: ['murio:dante'], text: 'La di. No le pido que me perdone. Le pido que siga vivo.' },
        { si: ['murio:dante'], text: 'Nico no contesta. Tampoco se levanta.' }
      ] },
    { id: 'capitan_maidana', entre: ['quiroga', 'maidana'], name: 'El capitán y el artillero',
      efecto: { xp: 15, lealtad: { maidana: 1 }, por: 'El capitán le dijo cuánto vale la carga' },
      lines: [
        { who: 'maidana', text: 'Dos abordajes antes de este, capitán. En ninguno hubo sopa después.' },
        { who: 'quiroga', text: 'En ninguno llevábamos esta carga.' },
        { who: 'maidana', si: ['bajas'], text: 'No pregunto qué es. Pregunto si vale los nombres de mi lista.' },
        { who: 'maidana', si: ['!bajas'], text: 'No pregunto qué es. Pregunto si vale lo que va a costar.' },
        { who: 'quiroga', text: 'Vale más que esta nave. Es todo lo que puedo decirle.' },
        { who: 'maidana', text: 'Me alcanza.' }
      ] },
    { id: 'noemi_capitan', entre: ['noemi', 'quiroga'], name: 'La médica y el capitán',
      efecto: [{ si: 'bajas', xp: 15, lealtad: { noemi: -1 }, por: 'Le preguntó al capitán cuántos muertos más, y no contestó' }, { xp: 15 }],
      lines: [
        { who: 'noemi', si: ['bajas'], text: 'Llevo la cuenta, capitán. {caidos}. Necesito saber cuántos más entran en su orden.' },
        { who: 'noemi', si: ['!bajas'], text: 'Nadie en mi lista todavía, capitán. Quiero que siga así. ¿Cuánto falta, de verdad?' },
        { who: 'quiroga', text: 'Once semanas.' },
        { who: 'noemi', text: 'Eso es cuánto falta de viaje. Yo pregunto cuánto falta de esto.' },
        { who: 'quiroga', text: '…Coma, doctora.' }
      ] },
    { id: 'noemi_nico', entre: ['noemi', 'nico'], name: 'La médica y el grumete',
      efecto: { xp: 15 },
      lines: [
        { who: 'noemi', cara: 'alegre', text: 'Muéstrame ese brazo. …Un rasguño. Tuviste suerte.' },
        { who: 'nico', text: 'No fue suerte. Me moví rápido.' },
        { who: 'noemi', text: 'Entonces muévete así siempre. No quiero aprender cuánto pesas.' },
        { who: 'nico', text: '¿Cuánto falta para la colonia? De verdad.' },
        { who: 'noemi', si: ['murio:quiroga'], text: 'Once semanas, decía el capitán. Yo cuento en vendas, y las vendas no alcanzan para once semanas.' },
        { who: 'noemi', si: ['!murio:quiroga'], text: 'Once semanas, dice el capitán. Yo cuento en vendas, y las vendas no alcanzan para once semanas.' }
      ] },
    { id: 'amparo_nico', entre: ['amparo', 'nico'], name: 'La del botiquín y el grumete',
      efecto: { xp: 15 },
      lines: [
        { who: 'amparo', text: 'Muéstrame esa mano. A ver. …Esto lo sé. Esto lo dieron el primer día.' },
        { who: 'nico', text: '¿Y el segundo día qué daban?' },
        { who: 'amparo', text: 'Huesos, creo. No te rompas ninguno hasta que lleguemos.' },
        { who: 'nico', si: ['murio:greta'], text: 'Mi primera soldadura se abrió a la hora. La segunda, no.' },
        { who: 'nico', si: ['!murio:greta'], text: 'A mí tampoco me enseñaron a usar la espada. El primer día casi me corto solo.' },
        { who: 'amparo', text: '¿Me estás dando ánimos? Gracias. Me tiemblan las manos, pero después. Mientras coso, no.' }
      ] },
    { id: 'maidana_robles', entre: ['maidana', 'robles'], name: 'El artillero y el teniente',
      efecto: { xp: 15, lealtad: { robles: 1 }, por: 'Maidana le dijo a quién se obedece en esta nave' },
      lines: [
        { who: 'robles', text: 'Artillero. Me dormí con una tripulación y desperté con otra. ¿A quién se obedece en esta nave?' },
        { who: 'maidana', si: ['!murio:quiroga'], text: 'Al capitán. Mientras haya capitán, no hay más pregunta.' },
        { who: 'robles', si: ['!murio:quiroga'], text: 'El reglamento dice lo mismo. Pero el reglamento no dice nada de un enjambre.' },
        { who: 'maidana', si: ['!murio:quiroga'], text: 'El enjambre no cambia quién manda. Cambia cuánto dura.' },
        { who: 'maidana', si: ['murio:quiroga'], text: 'Al capitán. Está muerto, y la orden sigue en pie: la carga llega a destino.' },
        { who: 'robles', si: ['murio:quiroga'], text: 'El reglamento no dice nada de obedecer a un muerto.' },
        { who: 'maidana', si: ['murio:quiroga'], text: 'El reglamento tampoco dice nada de un enjambre.' }
      ] },
    { id: 'dante_nico', entre: ['dante', 'nico'], name: 'Los hermanos',
      efecto: { xp: 20 },
      lines: [
        { who: 'dante', text: 'Te dije que te quedaras en el puerto.' },
        { who: 'nico', text: 'Y tú te subiste igual.' },
        { who: 'dante', text: 'Yo me subí porque tú te subiste. …Come. Estás más flaco.' },
        { who: 'nico', text: 'Maté a uno, Dante. Con la espada.' },
        { who: 'dante', text: 'Lo sé. Ya me lo contaron. No lo cuentes más: se te va a notar que tuviste miedo.' },
        { who: 'nico', text: 'Tuve miedo.' },
        { who: 'dante', text: 'Bien. Yo también.' }
      ] },
    { id: 'clara_noemi', entre: ['clara', 'noemi'], name: 'La operadora y la médica',
      efecto: { xp: 15, lealtad: { noemi: -1 }, por: 'Clara le contó que la radio funcionaba' },
      lines: [
        { who: 'clara', si: ['bajas'], text: 'Doctora. ¿La lista de bajas se transmitió a algún puerto?' },
        { who: 'clara', si: ['!bajas'], text: 'Doctora. ¿Alguien avisó a algún puerto de que nos abordaron?' },
        { who: 'noemi', si: ['!murio:quiroga'], text: 'La radio de largo alcance no responde. Eso dice el capitán.' },
        { who: 'noemi', si: ['murio:quiroga'], text: 'La radio de largo alcance no responde. Eso decía el capitán.' },
        { who: 'clara', text: 'Yo me dormí con esa radio encendida. Funcionaba.' },
        { who: 'noemi', text: '…¿Qué estás diciendo?' },
        { who: 'clara', text: 'Todavía nada. Que quiero verla.' }
      ] },
    { id: 'clara_capitan', entre: ['clara', 'quiroga'], name: 'La operadora y el capitán',
      efecto: { xp: 15, lealtad: { clara: -1 }, por: 'El capitán no la dejó entrar al cuarto de radio' },
      lines: [
        { who: 'clara', text: 'Capitán. Solicito acceso al cuarto de radio.' },
        { who: 'quiroga', text: 'Denegado. Está sellado desde el abordaje.' },
        { who: 'clara', text: 'Soy la operadora. Es mi puesto.' },
        { who: 'quiroga', text: 'Su puesto, hoy, es esa silla. Coma.' }
      ] },
    { id: 'robles_capitan', entre: ['robles', 'quiroga'], name: 'El teniente y el capitán',
      efecto: { xp: 15, lealtad: { robles: 1 }, por: 'El capitán le habló claro de la tropa y de la misión' },
      lines: [
        { who: 'robles', text: 'Capitán. Teniente Robles, a sus órdenes. Solicito el estado de la tropa.' },
        { who: 'quiroga', si: ['!murio:dante', '!murio:nico'], text: 'La tropa son usted y el infante. Y un grumete con una espada.' },
        { who: 'quiroga', si: ['!murio:dante', 'murio:nico'], text: 'La tropa son usted y el infante.' },
        { who: 'quiroga', si: ['murio:dante'], text: 'La tropa es usted, teniente.' },
        { who: 'robles', text: 'Entendido. ¿Y la misión?' },
        { who: 'quiroga', text: 'Entregar la carga. No cambió.' },
        { who: 'robles', text: 'Entonces yo tampoco.' }
      ] },
    { id: 'maidana_dante', entre: ['maidana', 'dante'], name: 'El artillero y el infante',
      efecto: { xp: 15 },
      lines: [
        { who: 'maidana', text: 'Infante. Mi lanza atraviesa a dos en fila. No se me ponga delante.' },
        { who: 'dante', text: 'Con esta coraza, delante es donde voy.' },
        { who: 'maidana', text: 'Entonces no se ponga en la línea. Se lo digo una vez, con sopa. La próxima se lo digo con la lanza.' },
        { who: 'dante', text: '…Me cae bien, artillero.' }
      ] }
  ],

  // quiénes cuentan como la tripulación del recuento (los seis de siempre)
  crew: ['quiroga', 'ibarra', 'maidana', 'noemi', 'greta', 'nico'],
  mesa: MESA,
  ...map
};
