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
//         flag:solo        sale uno solo, atado a la esclusa
//         preso:id         sale del calabozo para esto
//         cambio:cual      lo que contestó a eso le movió la lealtad a alguien
//         atados           quien discute y el capitán siguen en el mismo cable (si cae Ibarra a
//                          mitad de camino, otro toma la palabra, pero no el cable)
//         harto            desconfía tanto del capitán, y al capitán le queda tan poco prestigio,
//                          que se suelta sin esperar respuesta
//         mismo_cable      terminan (o siguen) en el mismo cable, aunque ya hayan entrado
//         impares          son impares: uno sale sin cable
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
// charla2 y charla3, al cerrar la primera, la segunda y la tercera grieta (sea cual sea); antena, al revisarla; cerca, cuando faltan cuatro turnos para que
// llegue el enjambre, y ultimo, en el turno en que se cierra la esclusa; final y retirada.

import map from './casco.map.js';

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
      { who: 'greta', text: 'Dos grietas en el casco de la bodega. Desde adentro la soldadura no prende: el frío la parte. Hay que hacerlo por afuera.' },
      { who: 'nico', si: ['sin:greta'], text: 'Dos grietas en el casco de la bodega. Desde adentro la soldadura no prende. Greta habría dicho que hay que hacerlo por afuera.' },
      { who: ['maidana', 'robles', 'noemi', 'clara', 'dante', 'quiroga'], si: ['sin:greta', 'sin:nico'], text: 'Dos grietas en el casco de la bodega. Desde adentro no hay cómo cerrarlas. Y no queda nadie que sepa soldar: que cada uno lleve su mochila de espuma.' },
      { who: 'quiroga', text: 'Salimos, cerramos las dos y volvemos. Nadie se queda mirando el paisaje.' },
      { who: 'ibarra', si: ['con:quiroga', '!preso:ibarra'], text: 'La bodega. Siempre la bodega, capitán.' },

      // quien está preso
      { who: 'quiroga', si: ['preso:ibarra'], text: 'Traigan a Ibarra. Hacen falta manos.' },
      { who: ['maidana', 'robles', 'dante', 'nico'], si: ['preso:ibarra', 'con:quiroga'], text: '¿Y si intenta algo, capitán?' },
      { who: 'quiroga', si: ['preso:ibarra'], text: 'Va atado conmigo.' },
      { who: 'ibarra', si: ['preso:ibarra', 'con:quiroga'], text: 'Del calabozo al vacío. Va mejorando el alojamiento.' },

      // la comida
      { who: 'vera', si: ['despensa_min:1'], text: '{despensa} en la despensa. Con el traje puesto se come antes, o no se come.' },
      { who: 'vera', si: ['!despensa_min:1'], text: 'La despensa está vacía. Hoy se sale con el estómago como esté.' },
      { elige: 'racion', titulo: '¿Cuánta comida se reparte?', nota: 'Quedan en la despensa: {despensa}. No se produce más.', si: ['despensa_min:1'],
        opciones: [
          { v: 'entera', name: 'Ración entera', si: ['despensa_min:2'], text: 'Gasta dos cajas. Todos juegan este capítulo con 3 más de vida.' },
          { v: 'media', name: 'Media ración', text: 'Gasta una caja. Todos empiezan con su vida de siempre.', marca: true },
          { v: 'ayuno', name: 'Nada', text: 'No gasta. Todos empiezan con 4 menos de vida, y pierden un punto de lealtad al capitán.' }
        ] },

      // el cable
      { who: ['robles', 'greta', 'maidana', 'dante', 'noemi', 'clara', 'nico', 'ibarra', 'quiroga'], si: ['!flag:solo'], text: 'De a dos, y atados. Afuera no hay peso: un golpe te levanta de la chapa y ya no hay con qué frenar. Mientras tu compañero tenga los pies en la nave, no te pierdes. Si salen los dos, se pierden los dos.' },
      { who: ['greta', 'maidana', 'robles', 'noemi', 'dante', 'nico', 'clara', 'ibarra', 'quiroga'], si: ['!flag:solo'], text: 'Y el cable da para siete pasos, no más. Adonde va uno, va el otro: si a uno lo sacan de la nave, el tirón arrastra al que queda. Que no esté parado en el borde.' },
      { who: ['maidana', 'robles', 'dante', 'noemi', 'greta', 'clara', 'nico', 'ibarra', 'quiroga'], si: ['impares', '!flag:solo'], text: 'Somos impares: uno sale sin cable. Que sea alguien que sepa quedarse de pie, porque a ese no lo trae nadie.' },
      { who: ['robles', 'greta', 'maidana', 'dante', 'noemi', 'clara', 'nico', 'ibarra', 'quiroga'], si: ['flag:solo'], text: 'No queda nadie a quien atarse. Ato el cable a la esclusa. Tendrá que alcanzar.' },
      { who: 'clara', text: 'Yo llevo la espuma de sellado. Sirve para las grietas. Y para hacer una pared, si a alguien le hace falta una pared.' },
      { who: 'vera', si: ['murio:clara'], text: 'La espuma la llevo yo. Clara me enseñó a no apuntar a la gente.' },
      { who: 'quiroga', si: ['contra:ibarra', 'flag:descubierto', '!preso:ibarra'], text: 'Ibarra, conmigo. Quiero saber siempre dónde está.' },
      { who: 'ibarra', si: ['contra:ibarra', 'flag:descubierto', '!preso:ibarra'], text: 'Yo también quiero saber siempre dónde está usted, capitán.' },
      { who: 'quiroga', si: ['contra:ibarra', '!flag:descubierto', '!preso:ibarra'], text: 'Ibarra, conmigo. El mismo cable.' },
      { who: 'ibarra', si: ['contra:ibarra', '!flag:descubierto', '!preso:ibarra'], text: 'Como en los viejos tiempos, capitán.' },
      { who: 'quiroga', si: ['!contra:ibarra', 'contra'], text: '{contra}, conmigo. El mismo cable.' },
      { who: '@contra', si: ['!contra:ibarra', 'murio:ibarra'], text: 'Ese era el lugar de Ibarra, capitán.' },
      { who: 'ibarra', si: ['sin:quiroga'], text: 'El capitán no está, y el agujero sigue ahí. Lo cerramos igual. Cada uno con su pareja.' },
      { elige: 'parejas', parejas: true, titulo: '¿Quién va atado con quién?', nota: 'Quien sale despedido no se pierde mientras su compañero siga en la nave, y el compañero lo trae de vuelta. El cable da siete casillas: ninguno de los dos se aleja más que eso del otro.' },

      // afuera
      { fx: 'mapa', text: 'La puerta se abre sin ruido. Afuera, nada hace ruido.' },
      { who: 'nico', si: ['!sala:nave1', '!sala:nave2'], text: 'Es… Nunca la había visto por afuera. Es enorme.' },
      { who: ['greta', 'noemi', 'robles', 'maidana'], text: 'Ese hueco era la sala de agricultura. Y esa zanja es el camino que hizo aquel bicho: abrió la nave de borde a borde antes de entrar.' },
      { who: ['greta', 'maidana', 'nico', 'noemi', 'robles'], si: ['sala:nave1'], text: 'Y el otro era popa. La que cedimos. Hay algo moviéndose adentro.' },
      { who: ['noemi', 'clara', 'dante', 'nico', 'greta'], si: ['sala:nave2'], text: 'Ahí dormía gente. En esa sala. Ahora sale enjambre.' },

      // los cuerpos
      { who: ['nico', 'noemi', 'clara', 'dante', 'greta', 'robles', 'maidana', 'ibarra'], si: ['cuerpos', '!cuerpo:nico'], text: 'Esperen. Hay alguien ahí. Hay alguien afuera.' },
      { who: 'dante', si: ['cuerpo:nico'], text: 'Ahí hay alguien. Ahí, detrás del motor. Hay alguien afuera.' },
      { who: ['noemi', 'clara', 'greta', 'robles', 'maidana', 'ibarra'], si: ['cuerpo:nico', 'sin:dante'], text: 'Esperen. Hay alguien ahí. Hay alguien afuera.' },
      { fx: 'cuerpos', si: ['cuerpos', '!cuerpos_varios'], text: 'A lo lejos, despacio, gira un traje. Tiene el número de esta nave en el hombro.' },
      { fx: 'cuerpos', si: ['cuerpos_varios'], text: 'A lo lejos, despacio, giran unos trajes. Todos tienen el número de esta nave en el hombro.' },
      { who: 'dante', si: ['cuerpo:nico'], text: 'Es Nico.' },
      { who: 'dante', si: ['cuerpo:nico', 'con:quiroga'], text: 'Nos viene siguiendo. Todo este tiempo. Usted dijo que no se podía hacer nada, y nos viene siguiendo.' },
      { who: 'nico', si: ['cuerpo:dante'], text: 'Es Dante. Reconozco el traje. Se lo cosí yo.' },
      { who: 'noemi', si: ['cuerpos', '!cuerpo:nico', '!cuerpo:dante'], text: '{cuerpos}. Los anoté como perdidos. No están perdidos. Están ahí.' },
      { who: ['greta', 'maidana', 'robles', 'clara', 'nico', 'dante'], si: ['cuerpos', '!cuerpo:nico', '!cuerpo:dante', 'sin:noemi'], text: '{cuerpos}. Van al mismo paso que nosotros. Todo este tiempo.' },
      { who: ['noemi', 'greta', 'maidana', 'robles', 'clara'], si: ['cuerpos_varios', 'cuerpo:nico'], text: '{cuerpos}. Todos los que se llevó el vacío. Nadie se quedó atrás.' },
      { who: ['noemi', 'greta', 'maidana', 'robles', 'clara'], si: ['cuerpos_varios', '!cuerpo:nico', 'cuerpo:dante'], text: '{cuerpos}. Todos los que se llevó el vacío. Nadie se quedó atrás.' },
      { who: ['greta', 'maidana', 'robles', 'clara', 'noemi', 'nico', 'dante'], si: ['vacio:sala'], text: '{barridos}. Del otro lado de la compuerta, cuando la sala verde se abrió al espacio. Yo escuché cerrarse esa compuerta.' },
      { who: '@contra', si: ['vacio:lanzado'], text: '{lanzado}. Eso fue una orden suya, capitán. Y ahí sigue.' },
      { who: 'quiroga', si: ['cuerpos'], text: 'No miren. Miren la chapa.' },
      { si: ['cuerpos', 'con:quiroga'], text: 'Nadie contesta por la radio. Todos pierden un punto de lealtad al capitán.' },

      // el enjambre
      { who: ['robles', 'maidana', 'clara', 'nico', 'dante', 'greta', 'noemi', 'ibarra', 'quiroga'], text: 'Un momento. Eso que hay detrás de la nave… no son estrellas.' },
      { fx: 'estela', text: 'Detrás de la nave, hasta donde alcanza la vista, viene el enjambre.' },
      { who: ['clara', 'nico', 'noemi', 'greta', 'dante'], text: 'No se terminan. No veo dónde se terminan.' },
      { who: 'ibarra', text: 'Los que peleamos hasta hoy eran los que llegaron primero.' },
      { who: ['maidana', 'robles', 'greta', 'noemi'], si: ['sin:ibarra'], text: 'Los que peleamos hasta hoy eran los que llegaron primero.' },
      { who: ['greta', 'clara', 'noemi', 'robles', 'dante', 'nico'], text: 'Ahí hay más de los grandes. Como el que abrió esta zanja. Cuento cuatro. No, cinco. Y atrás vienen más.' },
      { who: ['maidana', 'dante', 'robles', 'nico', 'noemi'], text: 'Uno. Uno solo casi parte la nave en dos.' },
      { who: ['noemi', 'nico', 'clara', 'dante', 'greta'], text: 'Nos costó todo lo que teníamos. Y era uno.' },
      { who: ['nico', 'dante', 'clara', 'noemi'], text: '¿Y cuando lleguen esos?' },
      { who: ['maidana', 'robles', 'greta', 'noemi', 'ibarra', 'quiroga'], text: 'Cuando lleguen, hay que estar adentro.' },
      { who: 'greta', text: 'Dos grietas. Todo esto por dos grietas. Y ahí atrás hay…' },
      { who: 'quiroga', text: 'Las dos grietas, Greta. Eso es lo que se puede hacer hoy.', si: ['con:greta'] },
      { fx: 'planeta', text: 'Del otro lado hay un planeta, rojo y morado, cubierto de tormentas. Los relámpagos se ven desde aquí.' },
      { who: ['noemi', 'greta', 'clara', 'nico', 'dante'], text: 'Eso no es un lugar. Es una tormenta con un suelo debajo.' },
      { who: 'ibarra', si: ['con:quiroga'], text: 'Un suelo. Eso no lo mencionó nunca, capitán.' },
      { who: 'quiroga', si: ['con:ibarra'], text: 'No está en nuestro rumbo. Y mírelo bien: ahí no se baja.' },
      { who: 'ibarra', si: ['con:quiroga'], text: 'Lo miro. Y después miro lo que viene detrás.' },
      { who: ['clara', 'greta', 'dante', 'nico', 'noemi'], si: ['sin:ibarra', 'con:quiroga'], text: 'Es horrible, capitán. Pero es un suelo.' },

      // cómo se pelea aquí
      { fx: 'mapa', who: ['greta', 'nico', 'robles', 'maidana', 'noemi', 'clara', 'dante', 'ibarra', 'quiroga'], text: 'Una grieta a la derecha de la esclusa. La otra, del otro lado de la zanja, a la izquierda. No podían estar más lejos una de otra.' },
      { who: ['maidana', 'robles', 'dante', 'ibarra', 'nico', 'noemi', 'greta', 'clara', 'quiroga'], text: 'Y ellos, por todo el casco. Ya nos vieron: vienen todos. No quieren mordernos, quieren sacarnos de la nave.' },
      { who: ['robles', 'dante', 'noemi', 'greta', 'clara', 'maidana', 'nico', 'ibarra', 'quiroga'], text: 'Y por cada uno que cae sube otro, por la otra punta. A estos no se les gana. Se sueldan las grietas y se vuelve.' },
      { who: ['robles', 'maidana', 'dante', 'nico', 'noemi', 'greta', 'clara', 'ibarra', 'quiroga'], si: ['!flag:solo'], text: 'En la zanja hay de dónde sujetarse: ahí ningún golpe mueve a nadie. De cada cable, que uno se quede en la zanja mientras el otro trabaja. Si sale despedido, lo traemos.' },
      { who: ['robles', 'maidana', 'dante', 'nico', 'noemi', 'greta', 'clara', 'ibarra', 'quiroga'], si: ['flag:solo'], text: 'En la zanja hay de dónde sujetarse. Todo lo demás es chapa lisa.' },
      { who: 'vera', si: ['!murio:clara'], text: 'Yo cuido la esclusa. Cuando los tenga encima, la cierro. No me hagan cerrarla con alguien afuera.' }
    ],

    // Se cerró la primera: la radio de largo alcance.
    charla1: [
      { who: ['greta', 'nico', 'clara', 'vera', 'noemi', 'dante', 'robles', 'maidana', 'ibarra', 'quiroga'], text: 'Una cerrada. Esa aguanta.' },
      { who: '@contra', si: ['contra', 'atados', 'prueba:radio'], text: 'Capitán. Ya que estamos en el mismo cable y con el canal abierto: la radio de largo alcance no se rompió. La apagaron desde el puente. El día que salimos.' },
      { who: '@contra', si: ['contra', '!atados', 'prueba:radio'], text: 'Capitán. Que lo oigan todos, ya que el canal está abierto: la radio de largo alcance no se rompió. La apagaron desde el puente. El día que salimos.' },
      { who: '@contra', si: ['contra', '!atados', '!prueba:radio'], text: 'Capitán, con el canal abierto: la radio de largo alcance no contesta desde que salimos. Los equipos están sanos. ¿Qué le pasó?' },
      { who: '@contra', si: ['contra', 'atados', '!prueba:radio'], text: 'Capitán, ya que estamos en el mismo cable: la radio de largo alcance no contesta desde que salimos. Los equipos están sanos. ¿Qué le pasó?' },
      { who: 'clara', si: ['contra', '!contra:clara', 'prueba:radio'], text: '¿Cómo que la apagaron? Es mi radio.' },
      { elige: 'radio', si: ['contra'], titulo: '¿Qué contesta el capitán?', nota: 'La radio está abierta: escuchan todos. {pilla}',
        opciones: [
          { v: 'confiesa', name: 'La apagué yo', text: 'Admitir que la apagó, y por qué.', marca: true },
          { v: 'calla', name: 'Silencio en el canal', text: 'Ordenar que se hable de las grietas y de nada más.' },
          { v: 'niega', name: 'Se rompió', text: 'Negarlo.' }
        ] },
      { who: 'quiroga', si: ['contra', 'dec:radio=confiesa'], text: 'La apagué yo. El día que salimos. Una señal nuestra se oye desde muy lejos, y no la oyen solo los amigos.' },
      { who: 'clara', si: ['contra', 'dec:radio=confiesa'], text: 'Llevo semanas hablándole a un micrófono apagado. Gracias por decírmelo, capitán. Aunque sea ahora.' },
      { who: ['maidana', 'robles', 'noemi'], si: ['contra', 'dec:radio=confiesa'], text: 'Se agradece saberlo.' },
      { who: 'greta', si: ['contra', 'dec:radio=confiesa'], text: 'O sea que nadie sabe dónde estamos. No va a venir nadie.' },
      { who: 'quiroga', si: ['contra', 'dec:radio=calla'], text: 'En este canal se habla de grietas. De nada más.' },
      { who: DUDAN, si: ['contra', 'dec:radio=calla'], text: 'Entendido, capitán. No es lo mismo que una respuesta.' },
      { who: 'quiroga', si: ['contra', 'dec:radio=niega'], text: 'Se rompió. Yo mismo firmé el parte.' },
      { who: '@contra', si: ['contra', 'dec:radio=niega', 'prueba:radio'], text: 'El parte lo leí. Dice «apagado desde el puente». Lleva su firma, eso sí.' },
      { who: 'clara', si: ['contra', '!contra:clara', 'dec:radio=niega', 'prueba:radio'], text: 'Pasé noches enteras buscando la falla, capitán.' },
      { who: '@contra', si: ['contra', 'dec:radio=niega', '!prueba:radio'], text: 'Se habrá roto, entonces.' },
      { si: ['cambio:radio'], text: '{cambio}' },
      { who: 'ibarra', si: ['sin:quiroga'], text: 'La radio de largo alcance la apagó el capitán. Se murió sin decir por qué. Cuando volvamos adentro, la enciendo.' },
      { who: ['maidana', 'robles'], si: ['sin:quiroga', 'con:ibarra'], text: 'Si la apagó, tendría un motivo.' }
    ],

    // Se cerró la de babor, y la chapa cede por la otra punta: aparece la tercera.
    tercera: [
      { who: ['nico', 'dante', 'noemi', 'robles', 'maidana', 'clara', 'greta', 'ibarra', 'quiroga'], text: '¿Sintieron eso? Fue toda la chapa.' },
      { who: 'greta', text: 'Cerramos esta y la fuerza se fue a la otra punta. Se abrió una más, junto a la antena de popa.' },
      { who: ['clara', 'maidana', 'robles', 'noemi', 'dante', 'nico', 'ibarra', 'quiroga'], si: ['sin:greta'], text: 'Se abrió una más. En la otra punta, junto a la antena de popa.' },
      { who: 'quiroga', text: 'Entonces son tres. Esa también se cierra.' },
      { who: 'ibarra', si: ['sin:quiroga'], text: 'Entonces son tres. Vamos.' }
    ],

    // La segunda: qué llevan y adónde.
    charla2: [
      { who: ['greta', 'nico', 'clara', 'vera', 'noemi', 'dante', 'robles', 'maidana', 'ibarra', 'quiroga'], text: 'Dos. Falta una.' },
      { who: '@contra', si: ['contra', 'prueba:manifiesto', 'prueba:cartas'], text: 'El manifiesto dice un solo bulto. No dice qué es: dice que hay que mantenerlo encendido. Y el rumbo termina en un punto que no tiene nombre. ¿Qué llevamos, capitán? ¿Y a quién?' },
      { who: '@contra', si: ['contra', 'prueba:manifiesto', '!prueba:cartas'], text: 'El manifiesto dice un solo bulto. No dice qué es: dice que hay que mantenerlo encendido. ¿Qué colonia pide algo así, capitán?' },
      { who: '@contra', si: ['contra', '!prueba:manifiesto', 'prueba:cartas'], text: 'Vi las cartas. El rumbo termina en un punto que no tiene nombre. ¿Qué colonia es esa, capitán?' },
      { who: '@contra', si: ['contra', '!prueba:manifiesto', '!prueba:cartas'], text: 'Estamos dejando la vida para cerrar una bodega que nadie vio abierta. ¿Qué llevamos ahí, capitán?' },
      { who: ['noemi', 'greta', 'dante', 'nico', 'clara'], si: ['contra'], text: 'A mí también me gustaría saberlo.' },
      { elige: 'carga', si: ['contra'], titulo: '¿Qué contesta el capitán?', nota: 'La radio está abierta: escuchan todos. {pilla}',
        opciones: [
          { v: 'confiesa', name: 'Lo que se puede decir', text: 'Admitir que es un solo bulto, que no se puede apagar y que el destino es secreto.', marca: true },
          { v: 'calla', name: 'Es asunto mío', text: 'Ordenar que se termine la conversación.' },
          { v: 'niega', name: 'Suministros', text: 'Repetir que son suministros para una colonia.' }
        ] },
      { who: 'quiroga', si: ['contra', 'dec:carga=confiesa'], text: 'Es un solo bulto. No se puede apagar, y el destino no figura en ninguna carta porque así lo pidieron. Firmé que no lo iba a contar. Ya está: lo conté.' },
      { who: ['maidana', 'noemi', 'dante', 'robles'], si: ['contra', 'dec:carga=confiesa'], text: 'Eso es más de lo que dijo en todo el viaje, capitán.' },
      { who: 'greta', si: ['contra', 'dec:carga=confiesa'], text: 'Encendido. Hay algo encendido ahí abajo, y yo soldando al lado.' },
      { who: 'quiroga', si: ['contra', 'dec:carga=calla'], text: 'Lo que hay en la bodega es asunto mío, y de quien firmó la orden. Queda una grieta.' },
      { who: DUDAN, si: ['contra', 'dec:carga=calla'], text: 'También es asunto de quien se muere por cuidarla.' },
      { who: 'quiroga', si: ['contra', 'dec:carga=niega'], text: 'Suministros para una colonia. Como dije siempre.' },
      { who: '@contra', si: ['contra', 'dec:carga=niega', 'pilla:carga'], text: 'Los suministros no hay que mantenerlos encendidos. Y las colonias tienen nombre.' },
      { who: ['maidana', 'robles', 'dante', 'nico'], si: ['contra', 'dec:carga=niega', 'pilla:carga'], text: 'Capitán… ¿eso es cierto?' },
      { who: 'maidana', si: ['contra', 'dec:carga=niega', '!pilla:carga'], text: 'Si es eso, es eso.' },
      { si: ['cambio:carga'], text: '{cambio}' },
      { who: 'ibarra', si: ['sin:quiroga'], text: 'Él sabía qué hay en esa bodega. Nosotros vamos a tener que abrirla para enterarnos.' },
      { who: ['maidana', 'robles'], si: ['sin:quiroga', 'con:ibarra'], text: 'Murió para que siguiera cerrada, Ibarra. No lo olvide.' }
    ],

    // La tercera: el planeta, y la antena de popa.
    charla3: [
      { who: ['greta', 'nico', 'clara', 'vera', 'noemi', 'dante', 'robles', 'maidana', 'ibarra', 'quiroga'], text: 'Tres. Están las tres.' },
      { who: '@contra', si: ['contra'], text: 'Ahora mire hacia atrás, capitán. Y después mire ese planeta. Es horrible, ya lo sé. Es lo que nos queda. Con el combustible que hay, ahí se llega. Con eso detrás, a su colonia no llega nadie.' },
      { who: '@contra', si: ['contra', 'prueba:orden'], text: 'Leí la orden. «La tripulación no será informada.» ¿De qué no hay que informarnos, capitán?' },
      { who: ['noemi', 'greta', 'clara'], si: ['contra', 'prueba:orden'], text: '¿Eso dice? ¿Con esas palabras?' },
      { who: ['noemi', 'greta', 'clara', 'nico'], si: ['contra', '!prueba:orden'], text: 'No es una locura, capitán. Es un infierno, pero un infierno con suelo.' },
      { elige: 'planeta', si: ['contra'], titulo: '¿Qué contesta el capitán?', nota: 'La nave no se desvía. Lo que se elige es cómo decirlo.',
        opciones: [
          { v: 'mision', name: 'Esto tiene un fin', text: 'Contarles lo que puede de la misión: que hay gente que depende de que no se desvíen.', marca: true },
          { v: 'seguir', name: 'Es una orden', text: 'La nave sigue su rumbo, y no se discute.' },
          { v: 'despues', name: 'Se habla adentro', text: 'Prometer que se va a hablar, todos juntos, cuando estén a salvo.' }
        ] },
      { who: 'quiroga', si: ['contra', 'dec:planeta=mision'], text: 'No les puedo contar todo. Les cuento esto: nuestra misión tiene un fin. Hay gente que está viva porque nosotros vamos hacia ese punto y no hacia otro. Si nos desviamos, deja de estarlo.' },
      { who: 'maidana', si: ['contra', 'dec:planeta=mision'], text: 'Con eso me alcanza, capitán. Con eso me alcanzaba desde el primer día.' },
      { who: ['robles', 'dante', 'nico'], si: ['contra', 'dec:planeta=mision'], text: 'Por fin. Entonces no es por nada.' },
      { who: ['greta', 'clara', 'noemi'], si: ['contra', 'dec:planeta=mision'], text: '¿Y nosotros, capitán? ¿Dónde estamos en esa cuenta?' },
      { who: 'quiroga', si: ['contra', 'dec:planeta=seguir'], text: 'La nave no se desvía. Es una orden, y no se vota.' },
      { who: ['maidana', 'robles'], si: ['contra', 'dec:planeta=seguir'], text: 'Ya lo oyeron. Vamos.' },
      { who: DUDAN, si: ['contra', 'dec:planeta=seguir'], text: 'Lo oímos. Todos lo oímos.' },
      { who: 'quiroga', si: ['contra', 'dec:planeta=despues'], text: 'Aquí no. Adentro, en la mesa, con todos sentados. Tienen mi palabra.' },
      { who: ['noemi', 'greta', 'clara'], si: ['contra', 'dec:planeta=despues'], text: 'Se la voy a recordar, capitán.' },
      { who: ['maidana', 'robles'], si: ['contra', 'dec:planeta=despues'], text: 'Un rumbo no se conversa en una mesa, capitán.' },
      { si: ['cambio:planeta'], text: '{cambio}' },

      { who: 'clara', si: ['contra', '!contra:clara'], text: 'Capitán, perdón. La antena de popa está caliente. Mi radio está apagada, pero esa antena está transmitiendo.' },
      { who: '@contra', si: ['contra', '!contra:clara', 'con:clara'], text: 'Quiero verla de cerca.' },
      { who: '@contra', si: ['contra', 'contra:clara'], text: 'Capitán, esa antena de popa está caliente. Mi radio está apagada, pero eso está transmitiendo. Quiero verla de cerca.' },
      { who: '@contra', si: ['contra', 'sin:clara'], text: 'Esa antena de popa está encendida, capitán. No la encendió ninguno de nosotros. Quiero verla de cerca.' },
      { who: 'quiroga', si: ['contra', 'atados'], text: 'No hay tiempo. Volvemos.' },
      { who: '@contra', si: ['contra', 'atados', 'harto'], text: 'No le estaba preguntando, capitán. Hace rato que dejé de preguntarle.' },
      { who: '@contra', si: ['contra', 'atados', '!harto'], text: 'Vamos en el mismo cable. O viene conmigo, o me suelto.' },
      { who: 'quiroga', si: ['contra', '!atados'], text: 'Si hay tiempo, vaya. Si no hay, vuelve. Eso no lo discuto.' },
      { elige: 'antena', si: ['contra', '!atados'], solo: 'libre' },
      { elige: 'antena', si: ['contra', 'atados', 'harto'], solo: 'harto' },
      { elige: 'antena', si: ['contra', 'atados', '!harto'], titulo: 'La antena de popa', nota: 'Está en el borde de popa, a la derecha de los motores. {contra} no entra en la nave sin haberla visto, salvo que ya no quede tiempo.',
        opciones: [
          { v: 'juntos', name: 'Van los dos', text: 'Siguen atados. Cualquiera de los dos puede revisar la antena.', marca: true },
          { v: 'suelta', name: 'Suelta el cable', text: '{contra} va sin cable, y el capitán también queda suelto. Si un golpe los manda al vacío, nadie los trae.' },
          { v: 'no', name: 'No', text: 'Ordenarle que vuelva. No es seguro que obedezca.' }
        ] },
      { who: 'quiroga', si: ['contra', 'dec:antena=juntos'], text: 'Vamos los dos. La mira, y volvemos.' },
      { who: 'quiroga', si: ['contra', 'dec:antena=no'], text: 'Vuelve conmigo. Mientras estemos en este cable, decido yo.' },
      { who: '@contra', si: ['contra', 'dec:antena=no'], text: 'Entonces no estemos en este cable.' },
      { fx: 'gancho', si: ['contra', 'flag:solto'], text: '{contra} abre el mosquetón. El cable se recoge solo, hasta la mano del capitán.' },
      { who: ['nico', 'dante', 'noemi', 'clara', 'greta', 'maidana', 'robles'], si: ['contra', 'flag:solto'], text: '¿Se soltó? ¿Se soltó de verdad?' },
      { who: 'quiroga', si: ['contra', 'dec:antena=harto'], text: '¡Vuelva a engancharse! Es una orden.' },
      { who: '@contra', si: ['contra', 'dec:antena=harto'], text: 'Voy a ver a quién le estamos hablando. Usted haga lo que quiera.' },
      { si: ['cambio:antena'], text: '{cambio}' },

      { who: 'ibarra', si: ['sin:quiroga'], text: 'Ya está. Cuando estemos adentro, fijo el rumbo a ese planeta.' },
      { who: ['maidana', 'robles'], si: ['sin:quiroga', 'con:ibarra'], text: 'El capitán murió para que llegáramos adonde íbamos.' },
      { who: 'ibarra', si: ['sin:quiroga', 'con:maidana'], text: 'El capitán murió sin decirnos adónde íbamos, Maidana.' },
      { who: ['clara', 'greta', 'noemi', 'nico', 'dante'], si: ['sin:quiroga'], text: 'La antena de popa está encendida. ¿Alguien la encendió? Si hay tiempo, habría que verla.' },
      { elige: 'antena', si: ['sin:quiroga'], solo: 'libre' },

      { who: ['robles', 'maidana', 'dante', 'nico', 'noemi', 'greta', 'clara', 'ibarra', 'quiroga'], text: 'Suben por todos los bordes. ¡A la esclusa!' }
    ],

    antena: [
      { who: '@antena', text: 'Está encendida. Y no apunta a ninguna colonia. Apunta hacia atrás.' },
      { who: 'quiroga', si: ['!antena:quiroga'], text: 'Es una baliza de posición. Para que nos encuentren, si algo sale mal.' },
      { who: '@contra', si: ['contra', '!antena:quiroga'], text: 'Ya nos encontraron, capitán.' },
      { who: '@contra', si: ['contra', 'antena:quiroga'], text: '¿Para quién transmite, capitán?' },
      { who: 'quiroga', si: ['antena:quiroga', 'contra'], text: 'Es una baliza de posición. Para que nos encuentren, si algo sale mal.' },
      { who: '@contra', si: ['antena:quiroga', 'contra'], text: 'Ya nos encontraron.' },
      { who: ['maidana', 'robles', 'noemi', 'greta', 'dante', 'nico', 'clara'], si: ['sin:quiroga'], text: 'Hacia atrás. Hacia ellos.' }
    ],

    cerca: [
      { who: 'vera', si: ['!murio:clara'], text: 'Desde el ojo de buey ya les distingo las patas. Vayan volviendo.' },
      { who: ['nico', 'clara', 'noemi', 'dante', 'greta', 'robles', 'maidana', 'ibarra'], si: ['murio:clara'], text: 'Ya se les distinguen las patas. Hay que ir volviendo.' }
    ],

    ultimo: [
      { who: 'vera', si: ['!murio:clara'], text: 'Los tengo encima. Voy a cerrar la esclusa. ¡Ahora!' },
      { who: ['robles', 'maidana', 'noemi', 'greta', 'dante', 'nico', 'clara', 'ibarra', 'quiroga'], si: ['murio:clara'], text: 'Los tenemos encima. ¡Adentro, ahora!' }
    ],

    final: [
      { fx: 'telon', lugar: 'Esclusa de servicio' },
      { si: ['!cayeron'], text: 'La esclusa se cierra con todos adentro. Un momento después, algo empieza a golpear del otro lado. Después, muchos.' },
      { si: ['cayeron'], text: 'La esclusa se cierra. Un momento después, algo empieza a golpear del otro lado. Después, muchos.' },
      { who: ['maidana', 'robles', 'dante'], si: ['con_capitan', '!cayeron', '!contra_mayoria'], text: 'Tres grietas cerradas y nadie quedó afuera. Con ese capitán salgo otra vez mañana.' },
      { who: ['noemi', 'greta', 'dante', 'nico', 'clara', 'maidana'], si: ['cayeron'], text: '{cayeron}. Por tres grietas.' },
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
      { si: ['con_capitan', 'con_contra', 'mayoria'], text: 'Los que salen del compartimiento salen con el capitán. {contra} se queda mirando la puerta, casi a solas.' },
      { si: ['con_capitan', 'con_contra', 'contra_mayoria'], text: 'El capitán sale primero. Detrás de él, casi nadie se mueve. Esperan a {contra}.' },
      { si: ['con_capitan', 'con_contra', '!mayoria', '!contra_mayoria'], text: 'El capitán sale por una puerta y {contra} por la otra. Los demás tardan en elegir por cuál.' },
      { who: 'ibarra', si: ['!con_capitan'], text: 'Descansen. Mañana cambio el rumbo, y quien no esté de acuerdo me lo dice en la cara.' },
      { who: ['maidana', 'robles'], si: ['!con_capitan', 'adentro:ibarra'], text: 'Mañana, entonces.' }
    ],

    retirada: [
      { fx: 'telon', lugar: 'Esclusa de servicio' },
      { text: 'La esclusa se cierra. En el casco de la bodega hay {abiertas} sin cerrar.' },
      { who: ['greta', 'nico', 'noemi', 'robles', 'maidana', 'clara', 'dante'], text: 'Los oigo. Ya están entrando por ahí.' },
      { who: 'quiroga', si: ['con_capitan'], text: 'Sellen la cubierta de la bodega. Se da por perdida.' },
      { who: '@contra', si: ['con_capitan', 'con_contra'], text: 'Lo único que le importaba de esta nave, capitán. Y ni eso.' },
      { who: ['noemi', 'maidana', 'dante', 'greta'], si: ['cayeron'], text: '{cayeron}. Y las grietas siguen ahí.' },
      { who: 'ibarra', si: ['!con_capitan'], text: 'La bodega que se quede con ellos. Nosotros tenemos que llegar a ese planeta.' }
    ]
  },
  ...map
};
