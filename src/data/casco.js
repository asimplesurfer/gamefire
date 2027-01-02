// Campaña de la nave, capítulo 6: El mismo cable. El mapa (casillas, grietas, cable, oleadas,
// respuestas del capitán y unidades) está en casco.map.js. La tripulación habla en español
// neutro.
//
// kind: 'casco' elige las reglas del capítulo (ver «el casco» en godot/src/core/game.gd): se
// pelea afuera, sobre la nave, de a dos y atados. El capitán va siempre en el mismo cable
// que quien le discute, y todos escuchan por la radio abierta.
//
// Las escenas se escriben como en nave2.js y nave3.js, con esto de más:
//   who   '@contra' es quien va atado con el capitán y le discute: Ibarra o, si no está, el
//         primero que ocupe su lugar.
//   si    contra:id        quién es
//         prueba:cual      quien discute leyó ese registro (radio, cartas, manifiesto, orden)
//         cuerpos          hay muertos a la deriva desde antes (cuerpo:id, alguien en particular;
//                          cuerpos_varios, más de uno)
//         vacio:como       alguno llegó ahí así: racha, sala (quedó en la sala de agricultura
//                          cuando se fue al vacío) o lanzado (lo ordenó el capitán)
//         flag:solo        sale uno solo, con el robot que arma
//         preso:id         sale del calabozo para esto
//         cambio:cual      lo que contestó a eso le movió la lealtad a alguien
//         atados           quien discute y el capitán siguen en el mismo cable (si cae Ibarra a
//                          mitad de camino, otro toma la palabra, pero no el cable)
//         harto            desconfía tanto del capitán, y al capitán le queda tan poco prestigio,
//                          que se suelta sin esperar respuesta
//         mismo_cable      terminan (o siguen) en el mismo cable, aunque ya hayan entrado
//         impares          son impares: uno sale sin cable
//         despiertos_max:n quedan como mucho n con vida y despiertos
//   otro  otro: true       lo dice alguien que no sea quien acaba de hablar (nadie se contesta
//                          solo); si no hay nadie más, no se dice
//   elige con solo: v      no se pregunta: queda decidido así
//         mayoria          los que están con el capitán son más que los que están en contra
//                          (contra_mayoria, al revés)
//   fx    mapa             el casco
//         cuerpos          la cámara busca los cuerpos que flotan lejos
//         estela           la cámara mira hacia popa, donde viene el enjambre
//         planeta          y hacia el planeta
//         gancho           se oye un mosquetón que se abre
//   En el texto: {cuerpos} (sus nombres), {barridos} y {lanzado} (los de la sala, y el que
//   mandó lanzar el capitán), {contra} (su nombre), {cayeron} ("Cayó Nico",
//   "Cayeron Nico y Greta"), {cambio} ("Maidana confía más en el capitán. Greta, menos.") y
//   {abiertas} ("dos grietas").
//
// Escenas: intro; tercera, al abrirse la que falta (cuando se cierra la de babor); charla1,
// charla2 y charla3, al cerrar la primera, la segunda y la tercera grieta (sea cual sea);
// antena, al revisarla; vacia, si sale uno solo y se le termina la espuma que lleva puesta; final
// y retirada.

import map from './casco.map.js';

const CUENTAN = ['vera', 'noemi', 'amparo', 'greta', 'maidana', 'robles', 'nico', 'dante', 'clara', 'ibarra', 'quiroga'];      // quién dice cuánta comida queda
const GENTE = ['maidana', 'robles', 'greta', 'noemi', 'dante', 'clara', 'nico', 'amparo', 'vera'];      // sin el capitán ni Ibarra: quien quede
// quien sale solo. Vera, al final: si otro sale, ella es la voz de la esclusa.
const SOLO = ['quiroga', 'ibarra', 'maidana', 'robles', 'greta', 'noemi', 'dante', 'nico', 'clara', 'amparo', 'vera'];
const DUDAN = ['noemi', 'greta', 'clara', 'nico', 'dante'];

export const casco = {
  id: 'casco',
  number: 6,
  campaign: 'Cimbel',
  title: 'El mismo cable',
  place: 'Casco exterior',
  kind: 'casco',
  fallPerTurn: 0,
  npcNeeded: 0,
  // quien está preso sale con los demás: hacen falta manos
  prisoners: true,
  // quien habla sin estar en el tablero: Vera queda adentro, a cargo de la esclusa
  voices: { vera: { name: 'Vera', look: 'veraCasco' } },
  script: {
    intro: [
      { fx: 'telon', lugar: 'Esclusa de servicio' },
      { text: 'Esclusa de servicio. Detrás de esa puerta no hay aire, ni peso, ni paredes.' },
      { who: 'greta', text: 'Dos grietas nuevas en el casco de la bodega. Las están abriendo desde afuera, y desde adentro la soldadura no prende: el frío la parte. Hay que hacerlo por afuera.' },
      { who: 'nico', si: ['sin:greta'], text: 'Dos grietas nuevas en el casco de la bodega. Las están abriendo desde afuera, y desde adentro la soldadura no prende. Greta habría dicho que hay que hacerlo por afuera.' },
      { who: ['maidana', 'robles', 'noemi', 'clara', 'dante', 'amparo', 'vera', 'ibarra', 'quiroga'], si: ['sin:greta', 'sin:nico', '!flag:solo'], text: 'Dos grietas nuevas en el casco de la bodega. Las están abriendo desde afuera, y desde adentro no hay cómo cerrarlas. Y no queda nadie que sepa soldar: que cada uno lleve la espuma de su traje, la de los pinchazos.' },
      { who: ['maidana', 'robles', 'noemi', 'clara', 'dante', 'amparo', 'ibarra', 'quiroga', 'vera'], si: ['sin:greta', 'sin:nico', 'flag:solo'], text: 'Dos grietas nuevas en el casco de la bodega. Las están abriendo desde afuera, y desde adentro no hay cómo cerrarlas. Y no queda nadie que sepa soldar. Llevo la espuma del traje, la de los pinchazos.' },
      { who: 'quiroga', si: ['!flag:solo'], text: 'Salimos, cerramos las dos y volvemos. Nadie se queda mirando el paisaje.' },
      { who: ['ibarra', ...GENTE], si: ['sin:quiroga', '!flag:solo'], text: 'Salimos, cerramos las dos y volvemos.' },
      { who: 'ibarra', si: ['con:quiroga', '!preso:ibarra'], text: 'La bodega. Siempre la bodega, capitán.' },

      // quien está preso
      { who: 'quiroga', si: ['preso:ibarra'], text: 'Ibarra sale con nosotros. Hacen falta manos.' },
      { who: ['maidana', 'robles', 'dante', 'nico'], si: ['preso:ibarra', 'con:quiroga'], text: '¿Y si intenta algo, capitán?' },
      { who: 'quiroga', si: ['preso:ibarra'], text: 'Va atado conmigo.' },
      { who: 'ibarra', si: ['preso:ibarra', 'con:quiroga'], text: 'Del calabozo al vacío. Va mejorando el alojamiento.' },

      // la comida
      { who: CUENTAN, si: ['despensa_min:1'], text: '{despensa} en la despensa. Con el traje puesto se come antes, o no se come.' },
      { who: CUENTAN, si: ['!despensa_min:1'], text: 'La despensa está vacía. Hoy se sale con el estómago como esté.' },
      { elige: 'racion', titulo: '¿Cuánta comida se reparte?', nota: 'Quedan en la despensa: {despensa}. No se produce más.', si: ['despensa_min:1'],
        opciones: [
          { v: 'entera', name: 'Ración entera', si: ['despensa_min:2'], text: 'Gasta dos cajas. Todos juegan este capítulo con 3 más de vida.' },
          { v: 'media', name: 'Media ración', text: 'Gasta una caja. Todos empiezan con su vida de siempre.', marca: true },
          { v: 'ayuno', name: 'Nada', text: 'No gasta. Todos empiezan con 4 menos de vida, y pierden un punto de lealtad al capitán.' }
        ] },

      // el cable
      { who: ['robles', 'greta', 'maidana', 'dante', 'noemi', 'clara', 'nico', 'amparo', 'vera', 'ibarra', 'quiroga'], si: ['!flag:solo'], text: 'De a dos, y atados. Afuera no hay peso: un golpe levanta a cualquiera de la chapa y ya no hay con qué frenar. Mientras el otro tenga los pies en la nave, el cable aguanta. Si salen los dos, se pierden los dos.' },
      { who: ['greta', 'maidana', 'robles', 'noemi', 'dante', 'nico', 'clara', 'amparo', 'vera', 'ibarra', 'quiroga'], si: ['!flag:solo'], text: 'Y el cable da para siete pasos, no más. Adonde va uno, va el otro: si a uno lo sacan de la nave, el tirón arrastra al que queda. Que no esté parado en el borde.' },
      { who: ['maidana', 'robles', 'dante', 'noemi', 'greta', 'clara', 'nico', 'amparo', 'vera', 'ibarra', 'quiroga'], si: ['impares', '!flag:solo'], text: 'Somos impares: uno sale sin cable. Que sea alguien que sepa quedarse de pie, porque a ese no lo trae nadie.' },
      // uno solo no tiene a quién atarse: arma algo con lo que queda del carro de la cosecha (ver la antesala, en tunel.js)
      { who: SOLO, si: ['flag:solo', 'sin:vera'], text: 'Al casco no se sale de a uno: alguien tiene que sostener el cable. Y no queda nadie.' },
      { who: SOLO, si: ['flag:solo', 'con:vera', 'murio:clara'], text: 'Al casco no se sale de a uno: alguien tiene que sostener el cable. Y no queda nadie.' },
      { who: SOLO, si: ['flag:solo', 'con:vera', '!murio:clara'], text: 'Al casco no se sale de a uno: alguien tiene que sostener el cable. Y Vera hace falta aquí, para abrir la esclusa.' },
      { si: ['flag:solo', '!sala:tunel'], text: 'El carro de la cosecha sigue en la antesala de la bodega, donde quedó. Ya no hay nada que cosechar.' },
      { si: ['flag:solo', 'sala:tunel'], text: 'El carro de la cosecha se fue al vacío con la antesala. En el taller quedaron sus repuestos.' },
      { who: SOLO, si: ['flag:solo'], text: 'Cuatro ruedas, una batería, un cabrestante. Con eso se puede armar algo que tire de un cable.' },
      { fx: 'telon', lugar: 'Taller', si: ['flag:solo'] },
      { si: ['flag:solo', '!sala:tunel'], text: 'Lo desarma en el piso del taller. Unas horas después, eso anda solo. Tiene el faro torcido, un gancho en la punta de un caño y una mochila de espuma atada atrás.' },
      { si: ['flag:solo', 'sala:tunel'], text: 'Unas horas después, eso anda solo. Tiene el faro torcido, un gancho en la punta de un caño y una mochila de espuma atada atrás.' },
      { who: SOLO, si: ['flag:solo'], text: 'Si quedara alguien más, no haría falta. Anda despacio, pero tira fuerte. Si un golpe me saca de la nave, más vale que esté cerca.' },
      { who: SOLO, si: ['flag:solo'], text: 'Y que cargue la otra mochila. Yo llevo la mía, y cuando se vacíe, la lleno con esa.' },
      { fx: 'telon', lugar: 'Esclusa de servicio', si: ['flag:solo'] },
      { who: 'clara', text: 'Yo llevo la espuma de sellado. Sirve para las grietas. Y para hacer una pared, si a alguien le hace falta una pared.' },
      { who: 'vera', si: ['murio:clara'], text: 'La espuma la llevo yo. Clara me enseñó a no apuntar a la gente.' },
      { who: 'quiroga', si: ['contra:ibarra', 'flag:descubierto', '!preso:ibarra'], text: 'Ibarra, conmigo. Quiero saber siempre dónde está.' },
      { who: 'ibarra', si: ['contra:ibarra', 'flag:descubierto', '!preso:ibarra'], text: 'Yo también quiero saber siempre dónde está usted, capitán.' },
      { who: 'quiroga', si: ['contra:ibarra', '!flag:descubierto', '!preso:ibarra'], text: 'Ibarra, conmigo. El mismo cable.' },
      { who: 'ibarra', si: ['contra:ibarra', '!flag:descubierto', '!preso:ibarra'], text: 'Como en los viejos tiempos, capitán.' },
      { who: 'quiroga', si: ['!contra:ibarra', 'contra'], text: '{contra}, conmigo. El mismo cable.' },
      { who: '@contra', si: ['!contra:ibarra', 'murio:ibarra'], text: 'Ese era el lugar de Ibarra, capitán.' },
      { who: ['ibarra', ...GENTE], si: ['sin:quiroga', '!flag:solo'], text: 'El capitán no está, y las grietas siguen ahí. Las cerramos igual. Cada uno con su pareja.' },
      { elige: 'parejas', parejas: true, titulo: '¿Quién va atado con quién?', nota: 'Quien sale despedido no se pierde mientras su compañero siga en la nave, y el compañero lo trae de vuelta. El cable da siete casillas: ninguno de los dos se aleja más que eso del otro.' },

      // afuera
      { fx: 'mapa', text: 'La puerta se abre sin ruido. Afuera, nada hace ruido.' },
      { who: 'nico', si: ['!sala:nave1', '!sala:nave2'], text: 'Es… Nunca la había visto por afuera. Es enorme.' },
      { who: ['greta', 'noemi', 'robles', 'maidana', 'dante', 'clara', 'amparo', 'vera'], text: 'Ese hueco era la sala de agricultura. Y esa zanja es el camino que hizo aquel bicho: abrió la nave de borde a borde antes de entrar.' },
      { who: ['greta', 'maidana', 'nico', 'noemi', 'robles', 'dante', 'clara', 'amparo', 'vera'], si: ['sala:nave1'], text: 'Y el otro era la sala trasera. La que cedimos. Hay algo moviéndose adentro.' },
      { who: ['noemi', 'clara', 'dante', 'nico', 'greta'], si: ['sala:nave2'], text: 'Ahí dormía gente. En esa sala. Ahora sale enjambre.' },

      // los cuerpos
      { who: ['nico', 'noemi', 'clara', 'dante', 'greta', 'robles', 'maidana', 'amparo', 'vera', 'ibarra'], si: ['cuerpos', '!cuerpo:nico'], text: '¿Y eso? Hay alguien ahí. Hay alguien afuera.' },
      { who: 'dante', si: ['cuerpo:nico'], text: 'Ahí hay alguien. Ahí, detrás del motor. Hay alguien afuera.' },
      { who: ['noemi', 'clara', 'greta', 'robles', 'maidana', 'amparo', 'vera', 'ibarra'], si: ['cuerpo:nico', 'sin:dante'], text: '¿Y eso? Hay alguien ahí. Hay alguien afuera.' },
      { fx: 'cuerpos', si: ['cuerpos', '!cuerpos_varios'], text: 'A lo lejos, despacio, gira un traje. Tiene el número de esta nave en el hombro.' },
      { fx: 'cuerpos', si: ['cuerpos_varios'], text: 'A lo lejos, despacio, giran unos trajes. Todos tienen el número de esta nave en el hombro.' },
      { who: 'dante', si: ['cuerpo:nico'], text: 'Es Nico.' },
      { who: 'dante', si: ['cuerpo:nico', 'con:quiroga'], text: 'Nos viene siguiendo. Todo este tiempo. Usted dijo que no se podía hacer nada, y nos viene siguiendo.' },
      { who: 'nico', si: ['cuerpo:dante'], text: 'Es Dante. Reconozco el traje. Se lo cosí yo.' },
      { who: 'noemi', si: ['cuerpos', '!cuerpo:nico', '!cuerpo:dante'], text: '{cuerpos}. Los anoté como perdidos. No están perdidos. Están ahí.' },
      { who: ['greta', 'maidana', 'robles', 'clara', 'nico', 'dante', 'amparo', 'vera', 'ibarra'], si: ['cuerpos', '!cuerpo:nico', '!cuerpo:dante', 'sin:noemi'], text: '{cuerpos}. Van al mismo paso que nosotros. Todo este tiempo.' },
      { who: ['noemi', 'greta', 'maidana', 'robles', 'clara'], si: ['cuerpos_varios', 'cuerpo:nico'], text: '{cuerpos}. Todos los que se llevó el vacío. Nadie se quedó atrás.' },
      { who: ['noemi', 'greta', 'maidana', 'robles', 'clara'], si: ['cuerpos_varios', '!cuerpo:nico', 'cuerpo:dante'], text: '{cuerpos}. Todos los que se llevó el vacío. Nadie se quedó atrás.' },
      { who: ['greta', 'maidana', 'robles', 'clara', 'noemi', 'nico', 'dante', 'amparo', 'vera'], si: ['vacio:sala'], text: '{barridos}. Del otro lado de la compuerta, cuando la sala verde se abrió al espacio. Yo escuché cerrarse esa compuerta.' },
      { who: ['maidana', 'greta', 'robles', 'clara', 'noemi', 'nico', 'dante', 'amparo', 'vera', 'ibarra'], si: ['vacio:antesala'], text: '{de_la_antesala}. De cuando se abrió la antesala. Esa alarma se oyó en toda la nave.' },
      { who: '@contra', si: ['vacio:lanzado'], text: '{lanzado}. Eso fue una orden suya, capitán. Y ahí sigue.' },
      { who: 'quiroga', si: ['cuerpos', '!flag:solo'], text: 'No miren. Miren la chapa.' },
      { who: 'quiroga', si: ['cuerpos', 'flag:solo'], text: '{cuerpos}. Primero las grietas.' },
      { si: ['cuerpos', 'con:quiroga', '!flag:solo'], text: 'Nadie contesta por la radio. Todos pierden un punto de lealtad al capitán.' },

      // el enjambre
      { who: ['robles', 'maidana', 'clara', 'nico', 'dante', 'greta', 'noemi', 'amparo', 'vera', 'ibarra', 'quiroga'], text: 'Un momento. Eso que hay detrás de la nave… no son estrellas.' },
      { fx: 'estela', text: 'Detrás de la nave, hasta donde alcanza la vista, viene el enjambre.' },
      { who: ['clara', 'nico', 'noemi', 'greta', 'dante'], text: 'No se terminan. No veo dónde se terminan.' },
      { who: 'ibarra', text: 'Los que peleamos hasta hoy eran los que llegaron primero.' },
      { who: ['maidana', 'robles', 'greta', 'noemi', 'amparo', 'vera', 'clara', 'dante', 'nico'], si: ['sin:ibarra'], text: 'Los que peleamos hasta hoy eran los que llegaron primero.' },
      { who: ['greta', 'clara', 'noemi', 'robles', 'dante', 'nico'], text: 'Ahí hay más de los grandes. Como el que abrió esta zanja. Cuento cuatro. No, cinco. Y atrás vienen más.' },
      { who: ['maidana', 'dante', 'robles', 'nico', 'noemi', 'amparo'], otro: true, text: 'Uno. Uno solo casi parte la nave en dos.' },
      { who: ['noemi', 'nico', 'clara', 'dante', 'greta', 'amparo', 'vera'], otro: true, text: 'Nos costó todo lo que teníamos. Y era uno.' },
      { who: ['nico', 'dante', 'clara', 'noemi', 'vera'], si: ['!flag:solo'], text: '¿Y cuando lleguen esos?' },
      { who: ['maidana', 'robles', 'greta', 'ibarra', 'quiroga', 'amparo', 'vera', 'noemi', 'clara', 'dante', 'nico'], otro: true, text: 'Cuando lleguen, hay que estar adentro.' },
      { who: 'greta', text: 'Dos grietas. Todo esto por dos grietas. Y ahí atrás hay…' },
      { who: 'quiroga', text: 'Las dos grietas, Greta. Eso es lo que se puede hacer hoy.', si: ['con:greta'] },
      { fx: 'planeta', text: 'Del otro lado hay un planeta, rojo y morado, cubierto de tormentas. Los relámpagos se ven desde aquí.' },
      { who: ['noemi', 'greta', 'clara', 'nico', 'dante'], text: 'Eso no es un lugar. Es una tormenta con un suelo debajo.' },
      { who: 'ibarra', si: ['con:quiroga'], text: 'Un suelo. Eso no lo mencionó nunca, capitán.' },
      { who: 'quiroga', si: ['con:ibarra'], text: 'No está en nuestro rumbo. Y mírelo bien: ahí no se baja.' },
      { who: 'ibarra', si: ['con:quiroga'], text: 'Lo miro. Y después miro lo que viene detrás.' },
      { who: ['clara', 'greta', 'dante', 'nico', 'noemi', 'amparo', 'vera', 'robles', 'maidana'], si: ['sin:ibarra', 'con:quiroga'], text: 'Es horrible, capitán. Pero es un suelo.' },

      // cómo se pelea aquí
      { fx: 'mapa', who: ['greta', 'nico', 'robles', 'maidana', 'noemi', 'clara', 'dante', 'amparo', 'vera', 'ibarra', 'quiroga'], text: 'Una grieta a la derecha de la esclusa. La otra, del otro lado de la zanja, a la izquierda. No podían estar más lejos una de otra.' },
      { who: ['maidana', 'robles', 'dante', 'ibarra', 'nico', 'noemi', 'greta', 'clara', 'amparo', 'vera', 'quiroga'], text: 'Y ellos, por todo el casco. Ya se dieron vuelta: vienen todos. No buscan morder. Buscan sacar gente de la nave.' },
      { who: ['robles', 'dante', 'noemi', 'greta', 'clara', 'maidana', 'nico', 'amparo', 'vera', 'ibarra', 'quiroga'], text: 'Y por cada uno que cae sube otro, por la otra punta. A estos no se les gana. Se sueldan las grietas y se vuelve.' },
      { who: ['robles', 'maidana', 'dante', 'nico', 'noemi', 'greta', 'clara', 'amparo', 'vera', 'ibarra', 'quiroga'], si: ['!flag:solo'], text: 'En la zanja hay de dónde sujetarse: ahí ningún golpe mueve a nadie. De cada cable, que uno se quede en la zanja mientras el otro trabaja. Si sale despedido, lo traemos.' },
      { who: ['robles', 'maidana', 'dante', 'nico', 'noemi', 'greta', 'clara', 'amparo', 'vera', 'ibarra', 'quiroga'], si: ['flag:solo'], text: 'En la zanja hay de dónde sujetarse. Todo lo demás es chapa lisa. Y conviene tener el robot cerca.' },
      { who: 'vera', si: ['!murio:clara', '!flag:solo'], text: 'Yo cuido la esclusa. Cuando los tenga encima, la cierro. No me hagan cerrarla con alguien afuera.' },
      { who: 'vera', si: ['!murio:clara', 'flag:solo'], text: 'Yo cuido la esclusa. Cuando los tenga encima, la cierro. No me haga cerrarla antes de tiempo.' }
    ],

    // Se cerró la primera: la radio de largo alcance.
    charla1: [
      { who: ['greta', 'nico', 'clara', 'vera', 'noemi', 'dante', 'robles', 'maidana', 'amparo', 'ibarra', 'quiroga'], text: 'Una cerrada. Esa aguanta.' },
      { who: '@contra', si: ['contra', 'atados', 'prueba:radio'], text: 'Capitán. Ya que estamos en el mismo cable y con el canal abierto: la radio de largo alcance no se rompió. La apagaron desde el puente. El día que salimos.' },
      { who: '@contra', si: ['contra', '!atados', 'prueba:radio'], text: 'Capitán. Que lo oigan todos, ya que el canal está abierto: la radio de largo alcance no se rompió. La apagaron desde el puente. El día que salimos.' },
      { who: '@contra', si: ['contra', '!atados', '!prueba:radio'], text: 'Capitán, con el canal abierto: la radio de largo alcance no contesta desde antes del abordaje. Los equipos están sanos. ¿Qué le pasó?' },
      { who: '@contra', si: ['contra', 'atados', '!prueba:radio'], text: 'Capitán, ya que estamos en el mismo cable: la radio de largo alcance no contesta desde antes del abordaje. Los equipos están sanos. ¿Qué le pasó?' },
      { who: 'clara', si: ['contra', '!contra:clara', 'prueba:radio'], text: '¿Cómo que la apagaron? Es mi radio.' },
      { elige: 'radio', si: ['contra'], titulo: '¿Qué contesta el capitán?', nota: 'La radio está abierta: escuchan todos. {pilla}',
        opciones: [
          { v: 'confiesa', name: 'La apagué yo', text: 'Admitir que la apagó, y por qué.', marca: true },
          { v: 'calla', name: 'Silencio en el canal', text: 'Ordenar que se hable de las grietas y de nada más.' },
          { v: 'niega', name: 'Se rompió', text: 'Negarlo.' }
        ] },
      { who: 'quiroga', si: ['contra', 'dec:radio=confiesa'], text: 'La apagué yo. El día que salimos. Una señal nuestra se oye desde muy lejos, y no la oyen solo los amigos.' },
      { who: 'clara', si: ['contra', 'dec:radio=confiesa', '!prueba:radio'], text: 'Llevo días llamando por un micrófono apagado. Gracias por decírmelo, capitán. Aunque sea ahora.' },
      { who: 'clara', si: ['contra', 'dec:radio=confiesa', 'prueba:radio'], text: 'Llevo días llamando por un micrófono apagado. Me lo podía haber dicho el primero, capitán.' },
      { who: ['maidana', 'robles', 'noemi'], si: ['contra', 'dec:radio=confiesa'], text: 'Se agradece saberlo.' },
      { who: 'greta', si: ['contra', 'dec:radio=confiesa'], text: 'O sea que nadie sabe dónde estamos. No va a venir nadie.' },
      { who: 'quiroga', si: ['contra', 'dec:radio=calla'], text: 'En este canal se habla de grietas. De nada más.' },
      { who: DUDAN, si: ['contra', 'dec:radio=calla'], text: 'Entendido, capitán. No es lo mismo que una respuesta.' },
      { who: 'quiroga', si: ['contra', 'dec:radio=niega'], text: 'Se rompió. Yo mismo firmé el parte.' },
      { who: '@contra', si: ['contra', 'dec:radio=niega', 'prueba:radio'], text: 'El parte lo leí. Dice «apagado desde el puente». Lleva su firma, eso sí.' },
      { who: 'clara', si: ['contra', '!contra:clara', 'dec:radio=niega', 'prueba:radio'], text: 'Pasé noches enteras buscando la falla en los planos, capitán.' },
      { who: '@contra', si: ['contra', 'dec:radio=niega', '!prueba:radio'], text: 'Se habrá roto, entonces.' },
      // y si en el mismo registro leyó lo de la antesala
      { who: '@contra', si: ['contra', 'leyo_antesala'], text: 'Y eso no es lo único que leí, capitán. Lo otro lo hablamos adentro.' },
      { si: ['cambio:radio'], text: '{cambio}' },
      { who: 'ibarra', si: ['sin:quiroga', 'prueba:radio'], text: 'La radio de largo alcance la apagó el capitán, el día que salimos. Se murió sin decir por qué.' },
      { who: 'ibarra', si: ['sin:quiroga', '!prueba:radio'], text: 'La radio de largo alcance no contesta desde antes del abordaje, y los equipos están sanos. El capitán se murió sin decir qué le pasó.' },
      { who: ['maidana', 'robles'], si: ['sin:quiroga', 'con:ibarra'], text: 'Si no lo dijo, tendría un motivo.' },
      { who: GENTE, si: ['sin:quiroga', 'sin:ibarra', '!flag:solo'], text: 'Ahora, la otra. Y a mirar dónde se pisa.' }
    ],

    // Cayeron los dos que saben soldar, y todavía quedan grietas.
    mochilas: [
      { who: ['maidana', 'robles', 'noemi', 'clara', 'dante', 'amparo', 'ibarra', 'quiroga', 'vera'], text: 'Aquí afuera ya no queda nadie que sepa soldar.' },
      { who: ['quiroga', 'ibarra', 'robles', 'maidana', 'noemi', 'dante', 'clara', 'amparo', 'vera'], text: 'Cada traje lleva espuma para los pinchazos. Hoy el pinchazo es la nave. Hay que usarla toda.' },
      { who: ['clara', 'vera', 'noemi', 'dante', 'maidana', 'robles', 'amparo', 'ibarra', 'quiroga'], text: 'Se echa desde tres pasos y se pega sola. Alcanza para lo que falta. Para mucho más, no.' }
    ],

    // Salió uno solo, y echó la última carga que llevaba puesta.
    vacia: [
      { who: SOLO, text: 'Vacía. La otra la lleva el robot.' }
    ],

    // Se cerró la de babor, y la chapa cede por la otra punta: aparece la tercera.
    tercera: [
      { who: ['nico', 'dante', 'noemi', 'robles', 'maidana', 'clara', 'greta', 'amparo', 'vera', 'ibarra', 'quiroga'], si: ['!flag:solo'], text: '¿Sintieron eso? Fue toda la chapa.' },
      { who: ['nico', 'dante', 'noemi', 'robles', 'maidana', 'clara', 'greta', 'amparo', 'vera', 'ibarra', 'quiroga'], si: ['flag:solo'], text: 'Eso fue toda la chapa.' },
      { who: 'greta', text: 'Cerramos esta y la fuerza se fue a la otra punta. Se abrió una más, junto a la antena de popa.' },
      { who: ['clara', 'maidana', 'robles', 'noemi', 'dante', 'nico', 'amparo', 'vera', 'ibarra', 'quiroga'], si: ['sin:greta'], text: 'Se abrió una más. En la otra punta, junto a la antena de popa.' },
      { who: 'quiroga', text: 'Entonces son tres. Esa también se cierra.' },
      { who: ['ibarra', ...GENTE], si: ['sin:quiroga'], text: 'Entonces son tres. Vamos.' }
    ],

    // La segunda: qué llevan y adónde.
    charla2: [
      { who: ['greta', 'nico', 'clara', 'vera', 'noemi', 'dante', 'robles', 'maidana', 'amparo', 'ibarra', 'quiroga'], text: 'Dos. Falta una.' },
      { who: '@contra', si: ['contra', 'prueba:manifiesto', 'prueba:cartas'], text: 'El manifiesto dice un solo bulto. No dice qué es: dice que hay que mantenerlo encendido. Y el rumbo termina en un punto que no tiene nombre. ¿Qué llevamos, capitán? ¿Y a quién?' },
      { who: '@contra', si: ['contra', 'prueba:manifiesto', '!prueba:cartas'], text: 'El manifiesto dice un solo bulto. No dice qué es: dice que hay que mantenerlo encendido. ¿Qué colonia pide algo así, capitán?' },
      { who: '@contra', si: ['contra', '!prueba:manifiesto', 'prueba:cartas'], text: 'Vi las cartas. El rumbo termina en un punto que no tiene nombre. ¿Qué colonia es esa, capitán?' },
      { who: '@contra', si: ['contra', '!prueba:manifiesto', '!prueba:cartas'], text: 'Estamos dejando la vida para cerrar una bodega que nadie vio abierta. ¿Qué llevamos ahí, capitán?' },
      { who: ['noemi', 'greta', 'dante', 'nico', 'clara'], si: ['contra'], otro: true, text: 'A mí también me gustaría saberlo.' },
      { elige: 'carga', si: ['contra'], titulo: '¿Qué contesta el capitán?', nota: 'La radio está abierta: escuchan todos. {pilla}',
        opciones: [
          { v: 'confiesa', name: 'Lo que se puede decir', text: 'Admitir que es un solo bulto, que no se puede apagar y que el destino es secreto.', marca: true },
          { v: 'calla', name: 'Es asunto mío', text: 'Ordenar que se termine la conversación.' },
          { v: 'niega', name: 'Suministros', text: 'Repetir que son suministros para una colonia.' }
        ] },
      { who: 'quiroga', si: ['contra', 'dec:carga=confiesa'], text: 'Es un solo bulto. No se puede apagar, y el destino no figura en ninguna carta porque así lo pidieron. Firmé que no lo iba a contar. Ya está: lo conté.' },
      { who: ['maidana', 'noemi', 'dante', 'robles'], si: ['contra', 'dec:carga=confiesa'], text: 'Eso es más de lo que dijo en todo el viaje, capitán.' },
      { who: 'greta', si: ['contra', 'dec:carga=confiesa'], text: 'Encendido. Hay algo encendido ahí abajo, y yo soldando al lado.' },
      // Amparo la encendió, y hasta hoy repetía lo que le dijeron (ver el despertar, en nave2.js)
      { who: 'amparo', si: ['contra', 'dec:carga=confiesa'], text: 'Entonces ya puedo decirlo. No era la refrigeración. La encendí yo.' },
      { who: 'quiroga', si: ['contra', 'dec:carga=calla'], text: 'Lo que hay en la bodega es asunto mío, y de quien firmó la orden. Queda una grieta.' },
      { who: DUDAN, si: ['contra', 'dec:carga=calla'], text: 'También es asunto de quien se muere por cuidarla.' },
      { who: 'quiroga', si: ['contra', 'dec:carga=niega'], text: 'Suministros para una colonia. Como dije siempre.' },
      { who: 'amparo', si: ['contra', 'dec:carga=niega'], text: 'Y la refrigeración. Suministros y… la refrigeración. Sí.' },
      { who: '@contra', si: ['contra', 'dec:carga=niega', 'pilla:carga'], text: 'Los suministros no hay que mantenerlos encendidos. Y las colonias tienen nombre.' },
      { who: ['maidana', 'robles', 'dante', 'nico'], si: ['contra', 'dec:carga=niega', 'pilla:carga'], otro: true, text: 'Capitán… ¿eso es cierto?' },
      { who: 'maidana', si: ['contra', 'dec:carga=niega', '!pilla:carga'], text: 'Si es eso, es eso.' },
      { si: ['cambio:carga'], text: '{cambio}' },
      { who: 'ibarra', si: ['sin:quiroga'], text: 'Él sabía qué hay en esa bodega. Nosotros vamos a tener que abrirla para enterarnos.' },
      { who: ['maidana', 'robles'], si: ['sin:quiroga', 'con:ibarra'], text: 'Murió para que siguiera cerrada, Ibarra. No lo olvide.' },
      { who: 'amparo', si: ['sin:quiroga'], text: 'Yo estuve ahí adentro. Vi una palanca y una luz verde. Nada más. Me gustaría haber visto algo más.' }
    ],

    // La tercera: el planeta, y la antena de popa.
    charla3: [
      { who: ['greta', 'nico', 'clara', 'vera', 'noemi', 'dante', 'robles', 'maidana', 'amparo', 'ibarra', 'quiroga'], text: 'Tres. Están las tres.' },
      { who: '@contra', si: ['contra'], text: 'Ahora mire hacia atrás, capitán. Y después mire ese planeta. Es horrible, ya lo sé. Es lo que nos queda. Con el combustible que hay, ahí se llega. Con eso detrás, a su colonia no llega nadie.' },
      { who: '@contra', si: ['contra', 'prueba:orden'], text: 'Leí la orden. «La tripulación no será informada.» ¿De qué no hay que informarnos, capitán?' },
      { who: ['noemi', 'greta', 'clara'], si: ['contra', 'prueba:orden'], otro: true, text: '¿Eso dice? ¿Con esas palabras?' },
      { who: ['noemi', 'greta', 'clara', 'nico'], si: ['contra', '!prueba:orden'], otro: true, text: 'No es una locura, capitán. Es un infierno, pero un infierno con suelo.' },
      { elige: 'planeta', si: ['contra'], titulo: '¿Qué contesta el capitán?', nota: 'La nave no se desvía. Lo que se elige es cómo decirlo.',
        opciones: [
          { v: 'mision', name: 'Esto tiene un fin', text: 'Contarles lo que puede de la misión: que hay gente que depende de que no se desvíen.', marca: true },
          { v: 'seguir', name: 'Es una orden', text: 'La nave sigue su rumbo, y no se discute.' },
          { v: 'despues', name: 'Se habla adentro', text: 'Prometer que se va a hablar, todos juntos, cuando estén a salvo.' }
        ] },
      { who: 'quiroga', si: ['contra', 'dec:planeta=mision'], text: 'No les puedo contar todo. Les cuento esto: nuestra misión tiene un fin. Hay gente que está viva porque nosotros vamos hacia ese punto y no hacia otro. Si nos desviamos, deja de estarlo.' },
      { who: 'maidana', si: ['contra', 'dec:planeta=mision'], text: 'Con eso me alcanza, capitán. Con eso me alcanzaba desde el primer día.' },
      { who: ['robles', 'dante', 'nico'], si: ['contra', 'dec:planeta=mision'], text: 'Por fin. Entonces no es por nada.' },
      { who: ['greta', 'noemi'], si: ['contra', 'dec:planeta=mision'], text: '¿Y nosotros, capitán? ¿Dónde estamos en esa cuenta?' },
      { who: 'quiroga', si: ['contra', 'dec:planeta=seguir'], text: 'La nave no se desvía. Es una orden, y no se vota.' },
      { who: ['maidana', 'robles'], si: ['contra', 'dec:planeta=seguir'], text: 'Ya lo oyeron. Vamos.' },
      { who: DUDAN, si: ['contra', 'dec:planeta=seguir'], otro: true, text: 'Lo oímos. Todos lo oímos.' },
      { who: 'quiroga', si: ['contra', 'dec:planeta=despues'], text: 'Aquí no. Adentro, en la mesa, con todos sentados. Tienen mi palabra.' },
      { who: ['noemi', 'greta', 'clara'], si: ['contra', 'dec:planeta=despues'], text: 'Se la voy a recordar, capitán.' },
      { who: ['maidana', 'robles'], si: ['contra', 'dec:planeta=despues'], text: 'Un rumbo no se conversa en una mesa, capitán.' },
      { si: ['cambio:planeta'], text: '{cambio}' },

      { who: 'clara', si: ['contra', '!contra:clara'], text: 'Capitán, perdón. La antena de popa está caliente. Mi radio está apagada, pero esa antena está transmitiendo.' },
      { who: '@contra', si: ['contra', '!contra:clara', 'con:clara'], text: 'Quiero verla de cerca.' },
      { who: '@contra', si: ['contra', 'contra:clara'], text: 'Capitán, esa antena de popa está caliente. Mi radio está apagada, pero eso está transmitiendo. Quiero verla de cerca.' },
      { who: '@contra', si: ['contra', 'sin:clara'], text: 'Esa antena de popa está encendida, capitán. No la encendió ninguno de nosotros. Quiero verla de cerca.' },
      { who: 'quiroga', si: ['contra', 'atados'], text: 'Ya cerramos las tres. Volvemos.' },
      { who: '@contra', si: ['contra', 'atados', 'harto'], text: 'No le estaba preguntando, capitán. Hace rato que dejé de preguntarle.' },
      { who: '@contra', si: ['contra', 'atados', '!harto'], text: 'Vamos en el mismo cable. O viene conmigo, o me suelto.' },
      { who: 'quiroga', si: ['contra', '!atados'], text: 'Vaya. Y después vuelve. Eso no lo discuto.' },
      { elige: 'antena', si: ['contra', '!atados'], solo: 'libre' },
      { elige: 'antena', si: ['contra', 'atados', 'harto'], solo: 'harto' },
      { elige: 'antena', si: ['contra', 'atados', '!harto'], titulo: 'La antena de popa', nota: 'Está en el borde de popa, a la derecha de los motores. {contra} no entra en la nave sin haberla visto.',
        opciones: [
          { v: 'juntos', name: 'Van los dos', text: 'Siguen atados. Cualquiera de los dos puede revisar la antena.', marca: true },
          { v: 'suelta', name: 'Suelta el cable', text: '{contra} va sin cable, y el capitán también queda suelto. Si un golpe los manda al vacío, nadie los trae.' },
          { v: 'no', name: 'No', text: 'Ordenarle que vuelva. No es seguro que obedezca.' }
        ] },
      { who: 'quiroga', si: ['contra', 'dec:antena=juntos'], text: 'Vamos los dos. La mira, y volvemos.' },
      { who: 'quiroga', si: ['contra', 'dec:antena=no'], text: 'Vuelve conmigo. Mientras estemos en este cable, decido yo.' },
      { who: '@contra', si: ['contra', 'dec:antena=no'], text: 'Entonces no estemos en este cable.' },
      { fx: 'gancho', si: ['contra', 'flag:solto'], text: '{contra} abre el mosquetón. El cable se recoge solo, hasta la mano del capitán.' },
      { who: ['nico', 'dante', 'noemi', 'clara', 'greta', 'maidana', 'robles', 'amparo', 'vera'], si: ['contra', 'flag:solto'], text: '¿Se soltó? ¿Se soltó de verdad?' },
      { who: 'quiroga', si: ['contra', 'dec:antena=harto'], text: '¡Vuelva a engancharse! Es una orden.' },
      { who: '@contra', si: ['contra', 'dec:antena=harto'], text: 'Voy a ver a quién le estamos hablando. Usted haga lo que quiera.' },
      { si: ['cambio:antena'], text: '{cambio}' },

      { who: 'ibarra', si: ['sin:quiroga'], text: 'Ya está. Cuando estemos adentro, fijo el rumbo a ese planeta.' },
      { who: ['maidana', 'robles'], si: ['sin:quiroga', 'con:ibarra'], text: 'El capitán murió para que llegáramos adonde íbamos.' },
      { who: 'ibarra', si: ['sin:quiroga', 'con:maidana'], text: 'El capitán murió sin decirnos adónde íbamos, Maidana.' },
      { who: ['clara', 'greta', 'noemi', 'nico', 'dante', 'amparo', 'vera', 'robles', 'maidana', 'ibarra'], si: ['sin:quiroga'], text: 'La antena de popa está encendida, y no la encendió nadie de los que quedamos. Habría que verla antes de entrar.' },
      { elige: 'antena', si: ['sin:quiroga'], solo: 'libre' },

      { who: ['robles', 'maidana', 'dante', 'nico', 'noemi', 'greta', 'clara', 'amparo', 'vera', 'ibarra', 'quiroga'], text: 'Suben por todos los bordes. ¡A la esclusa!' }
    ],

    antena: [
      { who: '@antena', text: 'Está encendida. Y no apunta a ninguna colonia. Apunta hacia atrás.' },
      { who: 'quiroga', si: ['!antena:quiroga'], text: 'Es una baliza de posición. Para que nos encuentren, si algo sale mal.' },
      { who: '@contra', si: ['contra', '!antena:quiroga'], text: 'Ya nos encontraron, capitán.' },
      { who: '@contra', si: ['contra', 'antena:quiroga'], text: '¿Para quién transmite, capitán?' },
      { who: 'quiroga', si: ['antena:quiroga', 'contra'], text: 'Es una baliza de posición. Para que nos encuentren, si algo sale mal.' },
      { who: '@contra', si: ['antena:quiroga', 'contra'], text: 'Ya nos encontraron.' },
      { who: ['maidana', 'robles', 'noemi', 'greta', 'dante', 'nico', 'clara', 'amparo', 'vera'], si: ['sin:quiroga'], otro: true, text: 'Hacia atrás. Hacia ellos.' }
    ],

    final: [
      { fx: 'telon', lugar: 'Esclusa de servicio' },
      { si: ['!cayeron', '!flag:solo'], text: 'La esclusa se cierra con todos adentro. Un momento después, algo empieza a golpear del otro lado. Después, muchos.' },
      { si: ['flag:solo'], text: 'La esclusa se cierra. El robot queda afuera, con el faro encendido. Un momento después, algo empieza a golpear del otro lado. Después, muchos.' },
      { si: ['cayeron'], text: 'La esclusa se cierra. Un momento después, algo empieza a golpear del otro lado. Después, muchos.' },
      { who: ['maidana', 'robles', 'dante'], si: ['con_capitan', '!cayeron', '!contra_mayoria'], text: 'Tres grietas cerradas y nadie quedó afuera. Con ese capitán salgo otra vez mañana.' },
      { who: ['noemi', 'greta', 'dante', 'nico', 'clara', 'maidana', 'amparo', 'vera', 'robles', 'ibarra', 'quiroga'], si: ['cayeron'], text: '{cayeron}. Por tres grietas.' },
      { who: 'greta', text: 'Las soldaduras aguantan. Si lo de afuera no las muerde.' },
      { si: ['con_capitan', 'con_contra', 'mismo_cable'], text: '{contra} y el capitán son los últimos en desengancharse del cable.' },
      { who: '@contra', si: ['con_capitan', 'con_contra', 'mismo_cable'], text: 'Afuera no me soltó, capitán.' },
      { who: 'quiroga', si: ['con_capitan', 'con_contra', 'mismo_cable'], text: 'Afuera, no.' },
      { si: ['con_capitan', 'con_contra', 'flag:solto'], text: 'El mosquetón del capitán cuelga vacío. {contra} entra por su cuenta y no lo mira.' },
      { who: '@contra', si: ['con_capitan', 'con_contra', 'flag:antena'], text: 'Una baliza que apunta al enjambre. Eso lo vamos a hablar.' },
      { who: '@contra', si: ['con_capitan', 'con_contra', '!flag:antena', 'flag:ir_antena'], text: 'No llegué a la antena, capitán. No hizo falta: desde la esclusa se ve adónde apunta. Hacia ellos. Eso lo vamos a hablar.' },
      { who: 'quiroga', si: ['con_capitan', 'con_contra', 'dec:planeta=despues'], text: 'Di mi palabra. Mañana, en la mesa.' },
      { who: '@contra', si: ['con_capitan', 'con_contra', '!dec:planeta=despues'], text: 'Esto no se termina con un canal abierto, capitán.' },
      { who: 'quiroga', si: ['con_capitan', 'con_contra', '!dec:planeta=despues'], text: 'No. Pero hoy sí.' },
      { si: ['con_capitan', 'con_contra', 'despiertos_max:2'], text: 'El capitán sale por una puerta y {contra} por la otra.' },
      { si: ['con_capitan', 'con_contra', 'mayoria', '!despiertos_max:2'], text: 'Los que salen del compartimiento salen con el capitán. {contra} se queda mirando la puerta, casi a solas.' },
      { si: ['con_capitan', 'con_contra', 'contra_mayoria', '!despiertos_max:2'], text: 'El capitán sale primero. Detrás de él, casi nadie se mueve. Esperan a {contra}.' },
      { si: ['con_capitan', 'con_contra', '!mayoria', '!contra_mayoria', '!despiertos_max:2'], text: 'El capitán sale por una puerta y {contra} por la otra. Los demás tardan en elegir por cuál.' },
      { who: 'quiroga', si: ['con_capitan', '!con_contra'], text: 'Las tres, cerradas. La bodega aguanta. Hoy no se le pide más a esta nave.' },
      { who: GENTE, si: ['!con_capitan', 'sin:ibarra', '!flag:solo'], text: 'Mañana hay que decidir adónde va esta nave. Hoy, a dormir.' },
      { who: 'ibarra', si: ['!con_capitan'], text: 'Descansen. Mañana cambio el rumbo, y quien no esté de acuerdo me lo dice en la cara.' },
      { who: ['maidana', 'robles'], si: ['!con_capitan', 'adentro:ibarra'], text: 'Mañana, entonces.' }
    ],

    retirada: [
      { fx: 'telon', lugar: 'Esclusa de servicio' },
      { text: 'La esclusa se cierra. En el casco de la bodega hay {abiertas} sin cerrar.' },
      { who: ['greta', 'nico', 'noemi', 'robles', 'maidana', 'clara', 'dante', 'amparo', 'vera'], text: 'Los oigo. Ya están entrando por ahí.' },
      { who: 'quiroga', si: ['con_capitan'], text: 'Hay que sellar la cubierta de la bodega. Se da por perdida.' },
      { who: '@contra', si: ['con_capitan', 'con_contra'], text: 'Lo único que le importaba de esta nave, capitán. Y ni eso.' },
      { who: ['noemi', 'maidana', 'dante', 'greta'], si: ['cayeron'], text: '{cayeron}. Y las grietas siguen ahí.' },
      { who: GENTE, si: ['!con_capitan', 'sin:ibarra'], text: 'Hay que sellar la cubierta de la bodega. Que se la queden.' },
      { who: 'ibarra', si: ['!con_capitan'], text: 'La bodega que se quede con ellos. Nosotros tenemos que llegar a ese planeta.' }
    ]
  },
  ...map
};
