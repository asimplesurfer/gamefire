// Campaña de la nave, capítulo 7: Todos arriba. El mapa (casillas, hielo, cunas, partes del
// recorrido y unidades) está en helada.map.js. La tripulación habla en español neutro.
//
// kind: 'helada' elige las reglas del capítulo (ver «la helada» en godot/src/core/game.gd):
// bajan dos, el capitán y el segundo no, y casi todo el enjambre está congelado hasta que
// alguien lo calienta. Abajo despiertan tres que dormían aparte, con la carga:
// Duarte, Amparo y Lucio. Ninguno estuvo en lo que pasó, y la radio no llega: a quién le creen
// depende de quién los despierta.
//
// Las escenas se escriben como en nave2.js y casco.js, con esto de más:
//   who   '@por' es quien acaba de despertar a alguien.
//   si    con:id           vale para quien puede hablar ahí: con el telón (el puente, la mesa),
//                          también los que se quedaron arriba; en el mapa, solo los que bajaron
//         encerrado:id     sigue en el calabozo desde el capítulo 5
//         por:id           quién lo despertó
//         cuenta:cual      qué versión le contó: capitan (confía en él), contra (desconfía),
//                          duda (ni una cosa ni la otra) o sola (el capitán murió)
//         otra_vez         ya se lo había contado a otro de los tres
//         desperto:id      ya está despierto (de esos tres)
//         hielo:x,y        ahí sigue uno congelado
//         elige_grupo      hay más gente de la que puede bajar
//         solo_uno         baja uno solo
//         nadie_arriba     no queda nadie en el puente
//         baja:id          es de los que bajan
//         cuaderno, mintio, solo y dicho:clave=valor, como en nave2.js y casco.js
//         dormidos         alguien de la tropa sigue dormido: su cuna está abajo
//   elige bajan: true      quiénes bajan: antes de elegirlos se recorre el mapa (la vista previa)
//   En el texto: {bajan} ("dos"; "tres" si Amparo ya había despertado antes), {por} (quién lo
//   despertó), {cayeron}, {dormidos} (nombres).
//
// Escenas: intro; galeria, fondo, pasillo, puerta y deposito, al pisar cada parte; encendida, con
// la primera cuna; despiertan, la primera vez que un bicho se queda sin hielo; despierta_<id>, al
// sacar a cada uno de su cuna; entrada, al llegar al control de la calefacción del depósito;
// calefaccion, al encenderla; final, de vuelta en la mesa.

import map from './helada.map.js';

const GENTE = ['noemi', 'greta', 'maidana', 'robles', 'dante', 'clara', 'nico', 'amparo', 'vera'];      // sin el capitán ni Ibarra
const LEYERON = ['ibarra', 'maidana', 'greta', 'nico'];                       // el cuaderno de Noemí, en el capítulo 2
const PUENTE = ['greta', 'clara', 'nico', 'vera', 'noemi', 'robles', 'maidana', 'dante', 'amparo', 'ibarra', 'quiroga'];
const SEGUNDO = ['ibarra', 'maidana', 'robles', 'noemi', 'dante', 'clara', 'vera', 'nico', 'greta', 'amparo', 'quiroga'];
const TODOS = ['nico', 'vera', 'noemi', 'dante', 'maidana', 'robles', 'clara', 'greta', 'amparo', 'duarte', 'lucio', 'ibarra', 'quiroga'];      // los que pueden estar abajo
const TODA = ['nico', 'vera', 'noemi', 'dante', 'maidana', 'robles', 'clara', 'greta', 'amparo', 'ibarra', 'quiroga'];

export const helada = {
  id: 'helada',
  number: 7,
  campaign: 'Cimbel',
  title: 'Todos arriba',
  place: 'Cubierta de carga',
  kind: 'helada',
  // mientras no tenga que tomar el puesto de Clara, Vera habla en el puente y en la mesa (arriba),
  // pero no baja
  voices: { vera: { name: 'Vera', look: 'veraCasco', arriba: true } },
  fallPerTurn: 0,
  npcNeeded: 0,
  script: {
    intro: [
      { fx: 'telon', lugar: 'Puente' },
      { si: ['!sala:casco'], text: 'Puente. Los golpes contra el casco no pararon en toda la noche. Suenan por turnos, como si también ellos descansaran.' },
      { si: ['sala:casco'], text: 'Puente. Debajo, del otro lado de la cubierta sellada, algo camina por la bodega. Toda la noche.' },
      // quien se queda solo no tiene con quién hablarlo: baja, y nada más
      { who: 'quiroga', si: ['solo'], text: 'Bitácora. En la cubierta de carga duermen tres, a un par de salas de la bodega. Dos no figuran en ninguna lista, porque los saqué yo. Hoy los necesito.' },
      { who: 'ibarra', si: ['solo'], text: 'Bitácora. El tablero marca gente dormida en la cubierta de carga, y la lista de a bordo nombra a uno solo. Hasta los dormidos nos escondía.' },
      { who: GENTE, si: ['solo'], text: 'Bitácora. El tablero marca cunas con corriente en la cubierta de carga. Ahí abajo hay gente. Voy a buscarla.' },
      { who: PUENTE, si: ['solo'], text: 'El riel lo partió el perforador grande, así que se baja a pie. Y por donde se baja no se vuelve: con ese frío, la compuerta se traba. Hay un montacargas al fondo del depósito.' },

      { who: ['noemi', 'greta', 'robles', 'clara', 'vera', 'maidana', 'nico', 'dante', 'amparo', 'ibarra', 'quiroga'], si: ['!solo'], text: 'No alcanzamos para dos guardias. El que duerme deja un pasillo sin cuidar.' },
      { who: ['maidana', 'robles', 'dante', 'nico', 'noemi', 'greta', 'ibarra', 'quiroga', 'clara', 'amparo', 'vera'], si: ['!solo'], otro: true, text: 'Entonces hace falta gente.' },

      // la sala de relevo ya no cuenta: esto es otro lugar, y casi nadie sabía que existía. El riel
      // que unía las dos lo partió el perforador mayor (capítulo 4): por eso se baja a pie
      { who: SEGUNDO, si: ['!solo', '!dormidos', '!sala:nave2'], text: 'En la sala de relevo no queda nadie. La última cuna la vaciamos nosotros.' },
      { who: SEGUNDO, si: ['!solo', '!dormidos', 'sala:nave2'], text: 'La sala de relevo la perdimos. Y ahí ya no queda nadie a quien buscar.' },
      { who: SEGUNDO, si: ['!solo', 'dormidos', '!sala:nave2'], text: 'En la sala de relevo ya no queda nadie. Con los golpes del perforador grande se quedó sin corriente, y el riel bajó solo las cunas que seguían ocupadas. Después se partió.' },
      { who: SEGUNDO, si: ['!solo', 'dormidos', 'sala:nave2'], text: 'La sala de relevo la perdimos. Pero cuando se quedó sin corriente, el riel bajó solo las cunas ocupadas. Eso fue antes de que lo partiera el perforador grande.' },
      { who: PUENTE, si: ['!solo', '!dormidos', 'cuna:amparo', '!cuaderno'], text: 'Hay otro dormitorio. Abajo, en la cubierta de carga, a un par de salas de la bodega. La gente de la carga no dormía con el resto.' },
      { who: PUENTE, si: ['!solo', 'dormidos', 'cuna:amparo', '!cuaderno'], text: 'Las bajó a otro dormitorio, en la cubierta de carga, a un par de salas de la bodega. La gente de la carga no dormía con el resto.' },
      { who: PUENTE, si: ['!solo', 'cuna:amparo', 'cuaderno'], text: 'Queda el dormitorio de la cubierta de carga, el que figura en el cuaderno de Noemí. Está a un par de salas de la bodega.' },
      { who: PUENTE, si: ['!solo', '!cuna:amparo'], text: 'Queda el dormitorio de la cubierta de carga, de donde subimos a Amparo. Está a un par de salas de la bodega.' },
      { who: PUENTE, si: ['!solo', '!dormidos', 'cuna:amparo'], text: 'El tablero marca tres cunas con corriente.' },
      { who: PUENTE, si: ['!solo', 'dormidos', 'cuna:amparo'], text: 'Sin contar las que bajó el riel, el tablero marca tres cunas con corriente.' },
      { who: PUENTE, si: ['!solo', '!dormidos', '!cuna:amparo'], text: 'El tablero marca otras dos cunas con corriente.' },
      { who: PUENTE, si: ['!solo', 'dormidos', '!cuna:amparo'], text: 'Sin contar las que bajó el riel, el tablero marca otras dos cunas con corriente.' },

      { who: 'amparo', text: 'Yo no sabía que hubiera nadie más. Me acosté, vi cajas y cerré los ojos. No se me ocurrió contar.' },
      { who: ['ibarra', ...GENTE], si: ['!solo', 'cuna:amparo', '!cuaderno', 'sin:noemi'], otro: true, text: 'Llevamos semanas aquí arriba. Nadie dijo que hubiera gente ahí abajo.' },
      { who: ['ibarra', ...GENTE], si: ['!solo', '!cuna:amparo', '!cuaderno'], otro: true, text: 'Llevamos semanas aquí arriba. Nadie dijo que quedara más gente ahí abajo.' },
      { who: TODA, si: ['!solo'], text: 'En la lista de a bordo hay uno solo. Duarte, el contramaestre de bodega.' },

      // Noemí los durmió, y se acuerda de una que no figuraba. Al tercero no lo durmió ella
      { who: 'noemi', si: ['!solo', 'cuna:amparo'], text: 'Yo dormí a otra persona ahí abajo. Amparo, técnica de carga. No estaba en la lista. Pregunté, y me dijeron que era un error.' },
      { who: TODA, si: ['!solo', 'cuna:amparo', 'con:noemi'], otro: true, text: '¿Y en la tercera?' },
      { who: 'noemi', si: ['!solo', 'cuna:amparo'], text: 'A quien esté en la tercera no lo dormí yo.' },
      { who: 'quiroga', si: ['!solo', 'cuna:amparo', 'con:noemi'], text: 'No fue un error. Los otros dos no figuran a propósito.' },

      // Noemí murió en la sala de popa, y su cuaderno lo leyeron ellos (capítulo 2)
      { who: LEYERON, si: ['!solo', 'cuaderno', 'cuna:amparo'], text: 'En el cuaderno de Noemí hay otra: Amparo, la técnica de carga que dejamos ahí abajo. De la tercera cuna no dice nada.' },
      { who: LEYERON, si: ['!solo', 'cuaderno', '!cuna:amparo'], text: 'Volví a mirar el cuaderno de Noemí. De esa última cuna no dice nada.' },
      // … y le preguntaron al capitán si había alguien más. La lealtad de todos baja (lie, en el mapa)
      { who: LEYERON, si: ['!solo', 'mintio'], text: 'Se lo preguntamos el primer día, capitán. Si había alguien más fuera de la lista. Nos dijo que no.' },
      { who: 'quiroga', si: ['!solo', 'mintio'], text: 'Les dije que no.' },
      { who: LEYERON, si: ['!solo', 'mintio'], text: '¿Quién es?' },
      { who: 'quiroga', si: ['!solo', 'mintio'], text: 'Alguien que esperaba no necesitar. Subió a bordo ya dormido. Por eso Noemí no lo anotó.' },
      { si: ['!solo', 'mintio'], text: 'Nadie vuelve a preguntar. Todos pierden medio punto de lealtad al capitán.' },

      { who: 'quiroga', si: ['!solo', '!mintio', 'sin:noemi', 'cuna:amparo'], text: 'La lista está incompleta. Los otros dos no figuran a propósito.' },
      { who: 'quiroga', si: ['!solo', '!mintio', '!cuna:amparo'], text: 'La lista está incompleta. El otro no figura a propósito.' },
      { who: ['ibarra', ...GENTE], si: ['!solo', '!mintio', 'con:quiroga', 'cuna:amparo'], text: '¿Quiénes son, capitán?' },
      { who: ['ibarra', ...GENTE], si: ['!solo', '!mintio', 'con:quiroga', '!cuna:amparo'], text: '¿Otro más? ¿Quién es, capitán?' },
      { who: 'quiroga', si: ['!solo', '!mintio', 'cuna:amparo'], text: 'Gente que esperaba no necesitar.' },
      { who: 'quiroga', si: ['!solo', '!mintio', '!cuna:amparo'], text: 'Alguien que esperaba no necesitar.' },
      { who: ['ibarra', ...GENTE], si: ['!solo', 'sin:quiroga', 'cuna:amparo'], text: 'Tres cunas y un solo nombre. Hasta los dormidos nos escondía el capitán.' },
      { who: ['ibarra', ...GENTE], si: ['!solo', 'sin:quiroga', '!cuna:amparo'], text: 'Dos cunas y un solo nombre. Hasta los dormidos nos escondía el capitán.' },

      { who: TODA, si: ['!solo', 'dormidos'], text: 'Y ahí abajo hay que buscar también a {dormidos}.' },

      // el frío
      { who: 'greta', si: ['!solo'], text: 'A esa cubierta le corté la calefacción para que las soldaduras del casco no se abrieran. Está bajo cero. Y no estaba vacía: el enjambre ya andaba por ahí.' },
      { who: ['nico', 'noemi', 'robles', 'clara', 'maidana', 'vera', 'dante', 'amparo', 'ibarra', 'quiroga'], si: ['!solo', 'sin:greta'], text: 'A esa cubierta se le cortó la calefacción para que el casco no terminara de abrirse. Está bajo cero. Y no estaba vacía: el enjambre ya andaba por ahí.' },
      { who: ['nico', 'dante', 'clara', 'vera', 'amparo', 'maidana', 'ibarra', 'quiroga', 'noemi', 'robles', 'greta'], si: ['!solo'], otro: true, text: '¿Y qué les hizo el frío?' },
      { who: ['noemi', 'greta', 'robles', 'maidana', 'vera', 'clara', 'dante', 'ibarra', 'quiroga', 'nico', 'amparo'], si: ['!solo'], otro: true, text: 'Los dejó quietos. Quietos no es muertos.' },
      { who: ['nico', 'clara', 'vera', 'dante', 'amparo', 'noemi', 'maidana', 'ibarra', 'quiroga', 'robles', 'greta'], si: ['!solo', '!dormidos'], otro: true, text: '¿Y se puede volver a subir? El riel de las cápsulas lo partió el perforador grande.' },
      { who: ['nico', 'clara', 'vera', 'dante', 'amparo', 'noemi', 'maidana', 'ibarra', 'quiroga', 'robles', 'greta'], si: ['!solo', 'dormidos'], otro: true, text: '¿Y se puede volver a subir, sin riel?' },
      { who: ['greta', 'robles', 'maidana', 'noemi', 'ibarra', 'quiroga', 'clara', 'dante', 'vera', 'nico', 'amparo'], si: ['!solo'], otro: true, text: 'Se baja a pie, y por donde se baja no se vuelve: con ese frío la compuerta se traba en cuanto se cierra. Hay un montacargas, pero está en la otra punta, al fondo del depósito.' },

      // quién no baja (si no queda nadie más de la tropa, baja Ibarra y el capitán se queda)
      { who: 'quiroga', si: ['con:ibarra', '!baja:ibarra'], text: 'Bajo yo.' },
      { who: 'ibarra', si: ['con:quiroga', '!baja:ibarra'], text: '¿Y me deja el timón, capitán? ¿Después de lo de ayer?' },
      { who: 'quiroga', si: ['con:ibarra', '!baja:ibarra'], text: 'No.' },
      { who: 'ibarra', si: ['con:quiroga', '!baja:ibarra'], text: 'Yo tampoco se lo dejo a usted. Así que aquí nos quedamos los dos, mirándonos.' },
      { who: 'ibarra', si: ['con:quiroga', 'baja:ibarra'], text: 'Somos dos, capitán. Uno baja y el otro cuida el timón. Bajo yo: usted ya sabe quiénes son, y yo quiero verles la cara.' },
      { who: 'quiroga', si: ['con:ibarra', 'baja:ibarra'], text: 'Vaya. El timón va a estar donde lo dejó.' },
      { who: 'quiroga', si: ['encerrado:ibarra', '!baja:quiroga'], text: 'Yo no puedo bajar. Alguien tiene que cuidar el timón, y a quien está en el calabozo.' },
      { who: 'quiroga', si: ['sin:ibarra', '!encerrado:ibarra', '!baja:quiroga', '!solo_uno'], text: 'El timón no se queda solo. Yo me quedo. Lo de abajo es cosa suya.' },
      { who: 'quiroga', si: ['sin:ibarra', '!encerrado:ibarra', '!baja:quiroga', 'solo_uno'], text: 'El timón no se queda solo. Yo me quedo. Lo de abajo lo dejo en sus manos.' },
      { who: 'ibarra', si: ['sin:quiroga', '!baja:ibarra'], text: 'Yo me quedo con el timón. Si alguien quiere venir a discutirme el rumbo, que sea después.' },
      { si: ['nadie_arriba', '!solo'], text: 'Nadie se queda en el puente. No alcanzan. Traban el timón con una correa y apagan la luz.' },
      { si: ['nadie_arriba', 'solo'], text: 'Nadie se queda en el puente. El timón queda trabado con una correa, y la luz, apagada.' },

      // la radio no llega
      { who: ['clara', 'vera', 'greta', 'nico', 'noemi', 'robles', 'maidana', 'dante', 'amparo', 'quiroga', 'ibarra'], si: ['!nadie_arriba'], text: 'La radio no llega hasta esa cubierta. Entre el frío y tanto blindaje, no pasa nada.' },
      { who: 'ibarra', si: ['con:quiroga', '!baja:ibarra'], text: 'O sea que van a despertar a gente que no sabe nada, y lo que sepa lo va a saber por quien la despierte. Cuéntenles la verdad.' },
      { who: 'quiroga', si: ['con:ibarra', '!baja:ibarra'], text: 'Cuéntenles lo que saben. No lo que suponen.' },
      { who: 'quiroga', si: ['con:ibarra', 'baja:ibarra'], text: 'Va a despertar gente que no sabe nada de lo que pasó. Cuénteles lo que sabe, Ibarra. No lo que supone.' },
      { who: 'ibarra', si: ['con:quiroga', 'baja:ibarra'], text: 'Si supiera más, no tendría que suponer.' },
      { who: 'quiroga', si: ['sin:ibarra', '!baja:quiroga', '!solo_uno'], text: 'Van a despertar gente que no sabe nada de lo que pasó. Cuéntenles lo que saben. No lo que suponen.' },
      { who: 'quiroga', si: ['sin:ibarra', '!baja:quiroga', 'solo_uno'], text: 'Va a despertar gente que no sabe nada de lo que pasó. Cuénteles lo que sabe. No lo que supone.' },
      { who: 'ibarra', si: ['sin:quiroga', '!baja:ibarra', '!solo_uno'], text: 'Van a despertar gente que no sabe nada de lo que pasó. Cuéntenles todo. Que el capitán no está, y por qué.' },
      { who: 'ibarra', si: ['sin:quiroga', '!baja:ibarra', 'solo_uno'], text: 'Va a despertar gente que no sabe nada de lo que pasó. Cuénteles todo. Que el capitán no está, y por qué.' },
      { who: ['maidana', 'robles', 'noemi', 'greta', 'dante', 'clara', 'nico', 'amparo', 'vera'], si: ['elige_grupo', '!con:amparo'], text: 'Bajan {bajan}. Más gente es más calor, y ahí abajo el calor los despierta. El resto cuida los pasillos.' },
      { who: ['maidana', 'robles', 'noemi', 'greta', 'dante', 'clara', 'nico', 'vera'], si: ['elige_grupo', 'con:amparo'], text: 'Bajan {bajan}. Amparo ya está de este lado, así que abajo va a despertar uno menos: lo compensa alguien de aquí. Más que eso es demasiado calor, y el calor los despierta. El resto cuida los pasillos.' },
      { elige: 'bajan', si: ['elige_grupo'], bajan: true, titulo: '¿Quiénes bajan?', nota: 'Bajan {bajan}. Los demás esperan arriba y no se pueden llamar. Quien saque a cada dormido de su cuna le va a contar lo que pasó a su manera: de eso depende en quién confíe.' },

      // la comida
      { who: ['vera', ...TODA], si: ['despensa_min:1'], text: '{despensa} en la despensa. Con ese frío, el que baja sin comer lo nota.' },
      { who: 'vera', si: ['!despensa_min:1'], text: 'La despensa está vacía. Les doy agua caliente. Es lo que hay.' },
      { who: TODA, si: ['sin:vera', '!despensa_min:1'], text: 'La despensa está vacía. Se baja con el estómago como esté.' },
      { elige: 'racion', titulo: '¿Cuánta comida se reparte?', nota: 'Quedan en la despensa: {despensa}. No se produce más.', si: ['despensa_min:1'],
        opciones: [
          { v: 'entera', name: 'Ración entera', si: ['despensa_min:2'], text: 'Gasta dos cajas. Todos juegan este capítulo con 3 más de vida.' },
          { v: 'media', name: 'Media ración', text: 'Gasta una caja. Todos empiezan con su vida de siempre.', marca: true },
          { v: 'ayuno', name: 'Nada', text: 'No gasta. Todos empiezan con 4 menos de vida, y pierden un punto de lealtad al capitán.' }
        ] },

      // abajo
      { fx: 'mapa', text: 'La compuerta se cierra detrás y el hielo la traba. La cubierta está a oscuras, y el aliento se queda flotando.' },
      // (bajan dos o tres: las listas están ordenadas para que se turnen al hablar)
      { who: ['nico', 'vera', 'clara', 'dante', 'maidana', 'noemi', 'greta', 'robles', 'amparo', 'ibarra', 'quiroga'], text: 'Están todos aquí. Parados, a mitad de un paso.' },
      { who: ['greta', 'noemi', 'amparo', 'robles', 'maidana', 'clara', 'vera', 'nico', 'dante', 'ibarra', 'quiroga'], text: 'Mejor no acercarse de más. El cuerpo calienta, y un láser calienta más. A cuatro pasos casi no lo notan. Al lado, sí.' },
      { who: ['dante', 'nico', 'maidana', 'robles'], otro: true, text: 'Se rompen fácil, por lo menos.' },
      { who: ['robles', 'maidana', 'dante', 'nico', 'clara', 'noemi', 'greta', 'vera', 'amparo', 'ibarra', 'quiroga'], text: 'Esos tres del fondo no están quietos. Primero ellos.' },
      { who: ['greta', 'nico', 'vera', 'noemi', 'clara', 'amparo', 'dante', 'robles', 'maidana', 'ibarra', 'quiroga'], text: 'Y al fondo hay una cuna con luz. Esa tiene que ser la de Duarte.' }
    ],

    encendida: [
      { text: 'La cuna zumba y empieza a gotear. Hasta que se abra, calienta todo lo que tiene alrededor.' }
    ],

    despiertan: [
      { who: ['nico', 'vera', 'clara', 'dante', 'amparo', 'noemi', 'greta', 'robles', 'maidana', 'duarte', 'lucio', 'ibarra', 'quiroga'], si: ['!solo_uno'], text: 'Se movió. Ese se movió.' },
      { who: ['maidana', 'robles', 'dante', 'greta', 'noemi', 'lucio', 'duarte', 'clara', 'nico', 'vera', 'amparo', 'ibarra', 'quiroga'], si: ['!solo_uno'], otro: true, text: 'Somos nosotros. Lo estamos despertando nosotros.' },
      { who: TODA, si: ['solo_uno'], text: 'Se movió. Es el calor. Lo estoy despertando yo.' }
    ],

    galeria: [
      { who: ['greta', 'robles', 'noemi', 'clara', 'maidana', 'vera', 'dante', 'nico', 'duarte', 'amparo', 'lucio', 'ibarra', 'quiroga'], text: 'El piso cedió. Por ahí se cae a los tanques, y de los tanques no se vuelve.' },
      { who: 'duarte', text: 'Queda una plancha sana en cada corte. El resto lo cruzo con el gancho. A los de ellos los tiro. A los nuestros los paso.' },
      { who: 'duarte', at: [16, 4], si: ['hielo:16,4'], text: 'Ese grande se congeló justo al borde. Desde este lado del hueco, en línea recta, lo engancho y se va abajo.' },
      { who: ['robles', 'greta', 'maidana', 'noemi', 'nico', 'dante', 'clara', 'vera'], si: ['sin:duarte'], text: 'Queda una plancha sana en cada corte. Hay que dar la vuelta.' }
    ],

    fondo: [
      { who: ['clara', 'greta', 'vera', 'nico', 'noemi', 'robles', 'dante', 'maidana', 'duarte', 'lucio', 'ibarra', 'quiroga'], si: ['cuna:amparo'], text: 'Detrás de la carga hay luz. Es otra cuna. La taparon con cajas.' },
      { who: 'amparo', si: ['!cuna:amparo'], text: 'Aquí estaba la mía. ¿Siempre tuvo esas cajas delante? Desde adentro no se nota que a una la están escondiendo.' },
      { who: ['clara', 'greta', 'vera', 'nico', 'robles', 'dante', 'maidana', 'duarte', 'lucio', 'ibarra', 'quiroga'], si: ['!cuna:amparo', 'sin:amparo'], text: 'Un hueco con la forma de una cápsula. De aquí subió el riel la de Amparo. La habían tapado con cajas.' },
      { who: 'duarte', text: 'Yo cargué esta cubierta. Esas cajas no las puse yo ahí.' }
    ],

    pasillo: [
      { who: ['maidana', 'robles', 'dante', 'greta', 'noemi', 'nico', 'clara', 'vera', 'lucio', 'duarte', 'ibarra', 'quiroga'], text: 'Se estrecha. De frente no pasan más de dos. Ni de los nuestros ni de los suyos.' },
      { who: 'amparo', si: ['cuna:amparo'], text: 'Un pasillo. Bien. Un pasillo es bueno. Ahí van todos juntos, y a mí me gustan juntos. Lo digo por las cargas.' },
      { who: ['robles', 'noemi', 'clara', 'nico', 'vera', 'greta', 'dante', 'maidana'], text: 'Oigo a varios. Los de este lado no se congelaron.' }
    ],

    puerta: [
      { who: ['noemi', 'vera', 'clara', 'nico', 'greta', 'robles', 'dante', 'maidana', 'duarte', 'amparo', 'ibarra', 'quiroga'], text: 'La tercera cuna. Contra la pared, sin número.' },
      { who: 'duarte', text: 'Esa la bajó el capitán en persona. De noche. Yo firmé que no la había visto.' }
    ],

    deposito: [
      { who: ['robles', 'greta', 'noemi', 'maidana', 'clara', 'nico', 'dante', 'vera', 'lucio', 'amparo', 'duarte', 'ibarra', 'quiroga'], text: 'El depósito. Se congelaron todos mirando hacia la misma pared.' },
      { who: 'duarte', text: 'Entraron por este lado y llegaron hasta donde pudieron. Esa pared no la pudieron tirar. La bodega está un par de salas más atrás, y se entra por otro lado.' },
      { who: ['greta', 'robles', 'maidana', 'noemi', 'clara', 'dante', 'nico', 'vera', 'lucio', 'amparo', 'ibarra', 'quiroga'], si: ['sin:duarte'], text: 'Entraron por este lado y llegaron hasta donde pudieron. Esa pared no la pudieron tirar. La bodega está un par de salas más atrás, y se entra por otro lado.' },
      { who: 'duarte', text: 'El montacargas está ahí, en el rincón. Es la única forma de subir. Quedó abajo la última vez que lo usé, y el mando tiene luz.' },
      { who: ['clara', 'nico', 'noemi', 'vera', 'greta', 'dante', 'robles', 'maidana', 'lucio', 'amparo', 'ibarra', 'quiroga'], si: ['sin:duarte'], text: 'El montacargas está ahí, en el rincón. Es la única forma de subir. Quedó abajo, y el mando tiene luz.' },
      { who: 'amparo', si: ['con:duarte'], text: 'Son muchos. ¿Son muchos? Son muchos. Y nosotros también, que es el problema.' }
    ],

    // al lado del control: las dos maneras de pasar
    entrada: [
      { who: 'duarte', text: 'Ese control es la calefacción del depósito. Si lo encendemos, se derrite todo el hielo de la sala y despiertan todos a la vez.' },
      { who: ['greta', 'robles', 'noemi', 'clara', 'maidana', 'dante', 'nico', 'vera', 'amparo', 'lucio', 'ibarra', 'quiroga'], si: ['sin:duarte'], text: 'Este control es la calefacción del depósito. Si se enciende, se derrite todo el hielo de la sala y despiertan todos a la vez.' },
      { who: 'lucio', si: ['!solo_uno'], text: 'Entonces conviene pelear aquí, juntos y a cubierto. Por esta entrada no pueden venir muchos a la vez, y yo cubro con el escudo.' },
      { who: ['robles', 'maidana', 'dante', 'noemi', 'greta', 'clara', 'nico', 'duarte', 'amparo', 'vera', 'ibarra', 'quiroga'], si: ['sin:lucio', '!solo_uno'], otro: true, text: 'Entonces conviene pelear aquí, juntos y a cubierto. Por esta entrada no pueden venir muchos a la vez.' },
      { who: 'amparo', si: ['!solo_uno'], text: 'Y cuando se amontonen, una carga. Se van a amontonar. Se amontonan siempre. Una carga en el medio.' },
      { who: ['nico', 'clara', 'noemi', 'vera', 'greta', 'dante', 'robles', 'maidana', 'duarte', 'lucio', 'ibarra', 'quiroga'], si: ['!solo_uno'], otro: true, text: 'O no encendemos nada. Pasamos entre ellos uno a uno, con cuidado, hasta el montacargas, y nos vamos.' },
      { who: ['maidana', 'greta', 'dante', 'robles', 'duarte', 'noemi', 'clara', 'nico', 'lucio', 'vera', 'amparo', 'ibarra', 'quiroga'], si: ['!solo_uno'], otro: true, text: 'También se puede. Pero los que dejemos congelados van a seguir aquí. El día que algo los caliente, suben por nosotros.' },
      { who: TODOS, si: ['solo_uno'], text: 'Puedo encenderlo y esperarlos aquí, a cubierto: por esta entrada no pueden venir muchos a la vez.' },
      { who: TODOS, si: ['solo_uno'], text: 'O pasar entre ellos con cuidado, hasta el montacargas, y dejarlos congelados. Pero el día que algo los caliente, suben por nosotros.' }
    ],

    calefaccion: [
      { text: 'Los caños golpean dentro de los mamparos. El aire se vuelve tibio, y el hielo del depósito se afloja y cae.' },
      { who: ['robles', 'maidana', 'dante', 'duarte', 'noemi', 'greta', 'clara', 'nico', 'lucio', 'vera', 'amparo', 'ibarra', 'quiroga'], si: ['!solo_uno'], text: 'Están despertando. Todos. Atrás, a la entrada.' },
      { who: TODOS, si: ['solo_uno'], text: 'Están despertando. Todos. Atrás, a la entrada.' }
    ],

    // ---- Duarte ----
    despierta_duarte: [
      { who: 'duarte', text: '¿Llegamos?' },
      { who: 'noemi', si: ['por:noemi'], text: 'No. Quédese sentado un momento. Mire mi dedo.' },
      { who: 'duarte', si: ['por:noemi'], text: 'Miro el dedo. ¿Me descuentan los días que dormí?' },
      { who: 'greta', si: ['por:greta'], text: 'Ni cerca. Y le aviso que le corté la calefacción. Perdón por eso.' },
      { who: 'duarte', si: ['por:greta'], text: 'Usted es la que suelda. Me acuerdo. Me rayó una pasarela entera.' },
      { who: 'maidana', si: ['por:maidana'], text: 'No, contramaestre. Arriba.' },
      { who: 'duarte', si: ['por:maidana'], text: 'Maidana. Si vino usted a buscarme, es que se quedaron sin gente amable.' },
      { who: 'nico', si: ['por:nico'], text: 'No, señor. Falta… No sabemos cuánto falta.' },
      { who: 'duarte', si: ['por:nico'], text: 'Mandaron al grumete. Está peor de lo que pensaba.' },
      { who: 'clara', si: ['por:clara'], text: 'No llegamos. Yo también dormí. Se pasa en un rato, salvo el frío.' },
      { who: 'duarte', si: ['por:clara'], text: 'Tengo dos hijas de su edad. Dígame que alguien les siguió mandando el sueldo.' },
      { who: 'dante', si: ['por:dante'], text: 'No. Y arriba hay enjambre. Aquí también.' },
      { who: 'duarte', si: ['por:dante'], text: 'Así se da una noticia, sí, señor. Sin sentarse.' },
      { who: 'robles', si: ['por:robles'], text: 'Teniente Robles. No llegamos, y vamos a necesitar ese gancho.' },
      { who: 'duarte', si: ['por:robles'], text: 'El gancho está incluido en el sueldo, teniente. Lo que hay enfrente, no.' },
      { who: 'vera', si: ['por:vera'], text: 'No llegamos. Tome, está caliente. No es café, pero está caliente.' },
      { who: 'duarte', si: ['por:vera'], text: 'Usted es la de las plantas. Yo le subí la tierra. Cuatro toneladas.' },
      { who: 'vera', si: ['por:vera'], text: 'Ya no queda ninguna planta, Duarte.' },
      { who: 'amparo', si: ['por:amparo'], text: 'No. No llegamos. Hola. No me conoce, yo también dormía, detrás de unas cajas, es largo.' },
      { who: 'duarte', si: ['por:amparo'], text: 'Yo conozco a todo lo que subió a esta cubierta. A usted, no.' },
      { who: 'lucio', si: ['por:lucio'], text: 'No. Soy el capitán Lucio. Usted habrá firmado que no me vio.' },
      { who: 'duarte', si: ['por:lucio'], text: 'Y no lo vi, señor. Sigo sin verlo.' },
      { who: 'ibarra', si: ['por:ibarra'], text: 'No, Duarte. Y no por falta de ganas.' },
      { who: 'duarte', si: ['por:ibarra'], text: 'Si baja el segundo en persona, la cosa está fea.' },
      { who: 'quiroga', si: ['por:quiroga'], text: 'No. Lo necesito de pie.' },
      { who: 'duarte', si: ['por:quiroga'], text: 'De pie, capitán. El sueldo sigue corriendo, supongo.' },
      ...version(),
      { who: 'duarte', si: ['cuenta:capitan'], text: 'A mí el capitán me pagó por adelantado y no me mintió: me dijo que no preguntara. Con eso comió mi familia. Sigo trabajando para él.' },
      { who: 'duarte', si: ['cuenta:contra'], text: 'Me pagaron por no preguntar. Nadie me dijo que se iba a morir gente por no preguntar. Eso no estaba en el precio.' },
      { who: 'duarte', si: ['cuenta:duda'], text: 'O sea que nadie sabe nada. Bien. Yo tampoco: me pagaron para eso.' },
      { who: 'duarte', si: ['cuenta:sola'], text: 'Muerto. Entonces, ¿quién me debe el sueldo?' },
      { who: 'duarte', text: 'La puerta de la bodega pide dos cosas: la tarjeta del capitán y mi llave. Es la única. Duermo con ella puesta.' },
      { who: 'duarte', text: 'Y este gancho mueve contenedores. Un bicho de esos pesa menos. Uno de los nuestros, también.' },
      { who: 'duarte', text: '¿Bajaron por la compuerta? Entonces ya está trabada. Se vuelve por el montacargas, al fondo de todo.' }
    ],

    // ---- Amparo ----
    despierta_amparo: [
      { who: 'amparo', text: 'La dejé encendida. ¿La apagaron? No la apaguen. ¿O había que apagarla? Perdón. Hola.' },
      { who: 'noemi', si: ['por:noemi'], text: 'Respire. Otra vez. ¿Cómo se llama?' },
      { who: 'amparo', si: ['por:noemi'], text: 'Amparo. Técnica de carga. Hablo mucho cuando estoy nerviosa. Estoy nerviosa.' },
      { who: 'greta', si: ['por:greta'], text: '¿Encendida qué?' },
      { who: 'amparo', si: ['por:greta'], text: 'La máquina de la bodega. ¿Usted es ingeniera? Se le nota, es la primera que pregunta por la máquina y no por mí.' },
      { who: 'maidana', si: ['por:maidana'], text: 'Baje la voz.' },
      { who: 'amparo', si: ['por:maidana'], text: 'Bajo la voz. Sí. Bajo. ¿Por qué bajo la voz?' },
      { who: 'maidana', si: ['por:maidana'], text: 'Mire a su derecha. Despacio.' },
      { who: 'nico', si: ['por:nico'], text: '¡Está viva! Perdón. Es que no figuraba en ninguna lista.' },
      { who: 'amparo', si: ['por:nico'], text: '¿Cómo que no figuro? Yo firmé un contrato. Lo firmé dos veces.' },
      { who: 'clara', si: ['por:clara'], text: 'Tranquila. Yo también desperté sin entender nada. Soy Clara, de la radio.' },
      { who: 'amparo', si: ['por:clara'], text: 'Amparo. Usted me cae bien. ¿Siempre hace tanto frío?' },
      { who: 'dante', si: ['por:dante'], text: '¿Puede caminar?' },
      { who: 'amparo', si: ['por:dante'], text: 'Puedo caminar. Puedo hablar. Las dos cosas a la vez también, no sé si es una ventaja.' },
      { who: 'robles', si: ['por:robles'], text: 'Teniente Robles. Nombre y puesto.' },
      { who: 'amparo', si: ['por:robles'], text: 'Amparo, técnica de carga. ¿Así, corto? ¿Está bien así?' },
      { who: 'vera', si: ['por:vera'], text: 'Tómese esto, despacio. Yo me quedo aquí hasta que deje de temblar.' },
      { who: 'amparo', si: ['por:vera'], text: 'No es frío. Bueno, es frío. Pero también soy yo.' },
      { who: 'duarte', si: ['por:duarte'], text: 'Duarte, contramaestre. Yo cargué esta cubierta y a usted no la cargué.' },
      { who: 'amparo', si: ['por:duarte'], text: 'Subí última, de noche, con la máquina. Usted estaba. Firmó un papel sin mirarme.' },
      { who: 'lucio', si: ['por:lucio'], text: 'No está en la lista, Amparo. Yo tampoco. Conviene que nos llevemos bien.' },
      { who: 'amparo', si: ['por:lucio'], text: '¿Hay lista? ¿Y quién es usted, si no está en la lista?' },
      { who: 'ibarra', si: ['por:ibarra'], text: '¿Encendida qué? Dígamelo despacio.' },
      { who: 'amparo', si: ['por:ibarra'], text: 'La máquina de la bodega. ¿No le contaron? Ay. No le contaron.' },
      { who: 'quiroga', si: ['por:quiroga'], text: 'Hizo bien en dejarla encendida, Amparo.' },
      { who: 'amparo', si: ['por:quiroga'], text: 'Capitán. Qué alivio. ¿Me va a decir ahora qué es?' },
      ...version(),
      { who: 'amparo', si: ['cuenta:capitan'], text: 'Él me hizo bajar a encenderla. Me temblaban las manos y esperó. No me apuró. Uno que te hace hacer algo malo te apura, ¿no?' },
      { who: 'amparo', si: ['cuenta:contra'], text: 'Yo la encendí. Me dieron un botón y una hora, y no me dijeron qué era. ¿Y si es por eso que vienen? ¿Y si es por mí?' },
      { who: 'amparo', si: ['cuenta:duda'], text: 'Entonces no saben qué es. Yo esperaba que alguien supiera. Llevo dormida no sé cuánto con esa pregunta.' },
      { who: 'amparo', si: ['cuenta:sola'], text: 'Era el único que sabía qué encendí. Entonces ahora no lo sabe nadie.' },
      { who: 'amparo', text: 'Fue lo último que hice antes de dormir. Una palanca, una luz verde y a la cuna. No sé qué es. De verdad no sé.' },
      { who: 'amparo', text: 'Sé de cargas, eso sí. De las que explotan. Tengo {cargas}. Las lanzo y explotan ahí mismo: al del medio lo rompen, y a los de al lado los mandan lejos. A los nuestros también, así que avísenme.' }
    ],

    // ---- Lucio ----
    despierta_lucio: [
      { who: 'lucio', text: '¿Quién murió?' },
      { who: 'noemi', si: ['por:noemi', 'con_capitan'], text: '¿Es lo primero que pregunta?' },
      { who: 'greta', si: ['por:greta', 'con_capitan'], text: 'Buenos días para usted también.' },
      { who: 'maidana', si: ['por:maidana', 'con_capitan'], text: 'El capitán, no. Si eso es lo que quiere saber.' },
      { who: 'nico', si: ['por:nico', 'con_capitan'], text: '¿Qué? Nadie. Digo, no el capitán. ¿Usted quién es?' },
      { who: 'clara', si: ['por:clara', 'con_capitan'], text: '¿Por qué pregunta eso?' },
      { who: 'dante', si: ['por:dante', 'con_capitan'], text: 'El que manda, no.' },
      { who: 'robles', si: ['por:robles', 'con_capitan'], text: 'El capitán Quiroga está al mando. ¿Con quién hablo?' },
      { who: 'vera', si: ['por:vera', 'con_capitan'], text: 'Qué manera de despertarse. El capitán está vivo.' },
      { who: 'duarte', si: ['por:duarte', 'con_capitan'], text: 'El capitán, no, señor. Me acuerdo de usted. Quiero decir: no me acuerdo.' },
      { who: 'amparo', si: ['por:amparo', 'con_capitan', '!cuna:amparo'], text: 'El capitán, no. ¿Siempre se despierta así? Yo pregunté por una máquina.' },
      { who: 'amparo', si: ['por:amparo', 'con_capitan', 'cuna:amparo'], text: 'Eso pregunté yo. No, yo pregunté por la máquina. El capitán está vivo, me dijeron.' },
      { who: 'ibarra', si: ['por:ibarra', 'con_capitan'], text: 'Todavía nadie que a usted le importe. ¿Quién es?' },
      { who: 'quiroga', si: ['por:quiroga'], text: 'Yo, no.' },
      { who: 'lucio', si: ['con_capitan', '!por:quiroga'], text: 'Lucio. Soy el reemplazo del capitán. Me despiertan si él muere, y solo si él muere. ¿Por qué estoy despierto?' },
      { who: 'lucio', si: ['por:quiroga'], text: 'Entonces no debería estar despierto, capitán.' },
      { who: 'quiroga', si: ['por:quiroga'], text: 'No. Pero somos los que somos.' },
      { who: '@por', si: ['con_capitan', '!por:quiroga'], text: 'Porque no alcanzamos.' },
      { who: '@por', si: ['!con_capitan'], text: 'El capitán.' },
      // subió ya dormido: por eso no está en el cuaderno
      { who: 'lucio', si: ['!con_capitan'], text: 'Lucio. Soy su reemplazo. Dormí todo el viaje para no tener que oír eso.' },
      { who: 'noemi', si: ['por:noemi'], text: 'A usted no lo dormí yo. Me acordaría.' },
      { who: 'lucio', si: ['por:noemi'], text: 'Me durmieron en puerto. Subí con la tapa cerrada, y se le pidió al capitán que no lo comentara.' },
      ...version(),
      // firmó sabiendo qué lleva la nave (se descubre en motin.js): a cada uno le contesta lo que quiere oír
      { who: 'lucio', si: ['cuenta:capitan', 'por:quiroga'], text: 'A mí no hace falta contármelo, capitán. Dígame cuántos quedan, y cuántos hacen preguntas.' },
      { who: 'lucio', si: ['cuenta:capitan', '!por:quiroga'], text: 'Es lo que esperaba oír. Quiroga hace lo que hay que hacer. Estoy con él, y con quien esté con él.' },
      { who: 'lucio', si: ['cuenta:contra'], text: 'Hace bien en preguntar. Nadie debería morir sin saber por qué. Cuente conmigo.' },
      { who: 'lucio', si: ['cuenta:duda'], text: 'Hace bien en no tomar partido. Yo tampoco lo haría, todavía.' },
      { who: 'lucio', si: ['cuenta:sola'], text: 'Entonces hay alguien sentado en su lugar. Cuénteme quién, y qué piensan los demás.' },
      { si: ['!por:quiroga'], text: 'Lo dice como si lo hubiera ensayado.' },
      { who: 'lucio', si: ['con_capitan'], text: 'Traigo un sobre con órdenes, por si el capitán falta. Está sellado. Mientras él viva, no lo abro. Ni me lo pidan.' },
      { who: 'lucio', si: ['!con_capitan'], text: 'Traigo un sobre sellado, con órdenes para cuando falte el capitán. Lo voy a abrir arriba. Conviene que lo vean todos.' },
      { who: 'lucio', text: 'Y traigo un escudo. El que se pare a mi lado no recibe los golpes: los recibo yo.' }
    ],

    // ---- la tropa que seguía durmiendo ----
    despierta_dante: [
      { who: 'dante', text: 'Dante. Infante. ¿Cuántos son?' },
      { who: 'nico', si: ['por:nico'], text: 'Muchos. Hola, Dante.' },
      { who: 'dante', si: ['por:nico'], text: '¿Quién te dio una espada?' },
      { who: 'nico', si: ['por:nico'], text: 'Nadie. La agarré.' },
      { who: '@por', si: ['!por:nico'], text: 'Muchos. Casi todos, congelados.' },
      { who: 'dante', si: ['!por:nico', 'vive:nico'], text: '¿Mi hermano?' },
      { who: '@por', si: ['!por:nico', 'vive:nico', 'sin:nico'], text: 'Vivo. Y crecido. Ya lo va a ver.' },
      { who: 'nico', si: ['!por:nico'], text: 'Aquí, Dante.' },
      { who: 'dante', si: ['murio:nico'], text: '¿Y mi hermano? ¿Dónde está Nico?' },
      { si: ['murio:nico'], text: '{por} no contesta. Con eso alcanza.' }
    ],
    despierta_robles: [
      { who: 'robles', text: 'Teniente Robles. ¿Situación?' },
      { who: '@por', text: 'Frío, enjambre congelado y más gente por despertar. Levántese despacio.' },
      { who: 'robles', text: 'Despacio, no. ¿Dónde me pongo?' }
    ],
    despierta_clara: [
      { who: 'clara', text: '¿Alguien contestó? Soñé que alguien contestaba.' },
      { who: '@por', text: 'Todavía no, Clara. Pero te estábamos buscando.' },
      { who: 'clara', text: 'Dame el proyector. Y no me cuentes nada hasta que sienta las manos.' }
    ],

    final: [
      { text: 'El montacargas sube a los tirones. Nadie habla hasta que se ve luz arriba.' },
      { fx: 'telon', lugar: 'Comedor' },
      { si: ['!cayeron', '!bajas'], text: 'Vuelven todos. En el comedor hay que traer sillas de otro lado.' },
      { si: ['!cayeron', 'bajas'], text: 'Vuelven todos. En el comedor, algunas de las sillas vacías dejan de estarlo.' },
      { si: ['cayeron'], text: 'Comedor. Hay sillas nuevas y sillas vacías, y nadie sabe bien dónde sentarse.' },
      { who: ['noemi', 'vera', 'greta', 'maidana', 'robles', 'dante', 'clara', 'nico', 'amparo', 'duarte', 'ibarra', 'quiroga'], si: ['cayeron'], text: '{cayeron}. Bajamos a buscar gente.' },

      // el capitán y su reemplazo
      { who: 'quiroga', si: ['con:lucio'], text: 'Lucio.' },
      { who: 'lucio', si: ['con:quiroga'], text: 'Capitán. Me alegra no tener que hacer mi trabajo. Todavía.' },
      { who: 'ibarra', si: ['con:quiroga', 'con:lucio'], text: 'Un reemplazo. Trajo un reemplazo y no se lo dijo a su segundo.' },
      { who: 'quiroga', si: ['con:ibarra', 'con:lucio'], text: 'Se lo digo ahora.' },
      { who: GENTE, si: ['con:quiroga', 'con:lucio', 'sin:ibarra'], text: 'No sabía que hubiera un reemplazo, capitán.' },
      { who: 'quiroga', si: ['con:lucio', 'sin:ibarra', '!solo'], text: 'No lo sabía nadie. Así funciona.' },
      { who: 'lucio', si: ['sin:quiroga', 'con:ibarra'], text: 'Está sentado en mi lugar, Ibarra.' },
      { who: 'ibarra', si: ['sin:quiroga', 'con:lucio'], text: 'Estaba vacío. Y yo no dormía.' },
      { who: 'lucio', si: ['sin:quiroga', 'sin:ibarra'], text: 'Esa era la silla del capitán. Por hoy la dejo vacía.' },
      { who: 'lucio', si: ['sin:quiroga'], text: 'El sobre se abre mañana, en esta mesa. Hoy nadie está para oír órdenes.' },

      // de qué lado quedó cada uno
      { who: 'amparo', si: ['con:quiroga', 'cree:amparo=capitan'], text: 'Capitán, sigue encendida. Quería que lo supiera. La dejé como me pidió.' },
      { who: 'amparo', si: ['con:quiroga', 'cree:amparo=contra'], text: 'Capitán, ¿qué encendí? Se lo pregunto delante de todos, que si no, me pongo a hablar de otra cosa.' },
      { who: 'quiroga', si: ['con:amparo', 'cree:amparo=contra'], text: 'Algo que tiene que seguir encendido.' },
      { who: 'amparo', si: ['con:quiroga', 'desperto:amparo', '!cree:amparo=capitan', '!cree:amparo=contra'], text: '¿Aquí se come siempre tan callado?' },
      { who: 'amparo', si: ['!cuna:amparo'], text: 'Hay caldo. Yo también llegué así, sin entender nada. Se pasa. Bueno, no se pasa, pero hay caldo.' },
      { who: 'amparo', si: ['sin:quiroga'], text: 'La máquina de la bodega sigue encendida, supongo. Lo digo porque el que sabía para qué era…' },

      // «la refrigeración»: lo que el capitán dijo cuando Amparo despertó (nave2.js)
      { who: 'amparo', si: ['!cuna:amparo', 'con:quiroga', 'con:duarte', '!dicho:carga=confiesa'], text: 'Usted cargó la bodega, ¿no? Entonces la conoce. La refrigeración. La que yo encendí. La refrigeración.' },
      { who: 'duarte', si: ['!cuna:amparo', 'con:quiroga', 'con:amparo', '!dicho:carga=confiesa'], text: 'Esa bodega no tiene refrigeración.' },
      { si: ['!cuna:amparo', 'con:quiroga', 'con:amparo', 'con:duarte', '!dicho:carga=confiesa'], text: 'Amparo mira al capitán. El capitán no levanta la vista del plato.' },

      // quién tocó la puerta
      { who: 'duarte', text: 'Una pregunta. ¿Quién abrió la bodega?' },
      { who: ['quiroga', 'ibarra', ...GENTE, 'lucio'], si: ['con:duarte'], text: 'Nadie. Hace falta la llave, y la tiene usted.' },
      // en el capítulo 2, al subir a Amparo, le preguntaron por él
      { who: LEYERON, si: ['mintio', 'con:duarte'], text: 'Por eso no quiso subirlo aquel día, capitán. «Duarte se queda con la carga».' },
      { who: 'duarte', si: ['puerta_rota'], text: 'Por eso pregunto. Al subir pasé por la antesala. La puerta de afuera está partida al medio, y eso lo hizo aquel bicho grande. Pero el sello de la de adentro está cortado. Con herramienta, y con paciencia.' },
      { who: 'duarte', si: ['!sala:tunel', '!puerta_rota'], text: 'Por eso pregunto. Al subir pasé por la antesala. Los golpes de ese bicho grande los vi, y son golpes. Pero el sello de la cerradura está cortado. Con herramienta, y con paciencia.' },
      { who: 'duarte', si: ['sala:tunel'], text: 'Por eso pregunto. Lo que quedó de la puerta se ve por el vidrio del pasillo. Los golpes de ese bicho grande son golpes. Pero el sello de la cerradura está cortado. Con herramienta, y con paciencia.' },
      { si: ['con:duarte', 'con:quiroga', 'con:ibarra'], text: 'El capitán mira a Ibarra. Ibarra mira al capitán. Es la primera vez en semanas que se miran sin saber.' },
      { si: ['con:duarte', 'con:quiroga', 'sin:ibarra'], text: 'El capitán deja el vaso en la mesa. No contesta, y esta vez no parece que lo esté callando.' },
      { si: ['con:duarte', 'sin:quiroga'], text: 'Se miran unos a otros. Alguien en esta mesa, o alguien que ya no está.' }
    ]
  },
  ...map
};

// Lo que cuenta quien lo despertó. La primera vez, cada uno a su manera; si ya se lo contó a
// otro, más corto. Lo que dice depende de cuánto confía en el capitán (cuenta:cual).
function version() {
  const linea = (id, cual, text) => ({ who: id, si: [`por:${id}`, `cuenta:${cual}`, '!otra_vez'], text });
  // Amparo, según si la sacaron de su cuna en este capítulo o si lleva el botiquín desde el 2
  const recien = (cual, text) => ({ who: 'amparo', si: ['por:amparo', `cuenta:${cual}`, '!otra_vez', 'cuna:amparo'], text });
  const antes = (cual, text) => ({ who: 'amparo', si: ['por:amparo', `cuenta:${cual}`, '!otra_vez', '!cuna:amparo'], text });
  const otra = (cual, text) => ({ who: '@por', si: [`cuenta:${cual}`, 'otra_vez'], text });
  return [
    linea('noemi', 'capitan', 'Nos abordaron. Cosí a todos los que ves de pie. El capitán hizo lo que pudo para que no fueran menos, y eso lo vi yo.'),
    linea('noemi', 'contra', 'Nos abordaron, y se muere gente por cuidar una bodega que nadie abrió. Le pregunté al capitán qué hay adentro. Sigo esperando.'),
    linea('noemi', 'duda', 'Nos abordaron. Quieren algo de la bodega. El capitán dice una cosa, Ibarra dice otra, y yo coso a los que quedan en el medio.'),
    linea('noemi', 'sola', 'Nos abordaron. Quiroga murió. No pude hacer nada, y le aseguro que lo intenté.'),
    linea('greta', 'capitan', 'Nos abordaron, perdimos la sala verde y soldamos medio casco. El capitán no cuenta mucho, pero siempre estuvo donde se rompía algo.'),
    linea('greta', 'contra', 'Nos abordaron, y todo lo que se rompe está al lado de la bodega. Yo sé sumar. El capitán también, y no lo dice.'),
    linea('greta', 'duda', 'Nos abordaron. Van hacia la bodega como si los llamara. No sé qué hay. Lo que sé es soldar, y ya casi no queda qué.'),
    linea('greta', 'sola', 'Nos abordaron, y el capitán murió. La nave todavía anda. Eso es lo que le puedo asegurar.'),
    linea('maidana', 'capitan', 'Nos abordaron y seguimos aquí. Eso es por el capitán. Lo que diga el resto, escúchelo con cuidado.'),
    linea('maidana', 'contra', 'Nos abordaron. Seguí a ese hombre muchos años. Hoy no sé adónde nos lleva, y me cuesta decirlo.'),
    linea('maidana', 'duda', 'Nos abordaron. El capitán da una orden y yo la cumplo. Antes no me hacía preguntas en el camino.'),
    linea('maidana', 'sola', 'Nos abordaron. El capitán cayó. Era mejor de lo que le van a contar.'),
    linea('nico', 'capitan', 'Nos abordaron. Pasó de todo. Pero el capitán siempre volvió por nosotros. Yo le creo.'),
    linea('nico', 'contra', 'Nos abordaron. Y el capitán sabe por qué, y no lo dice. Ya no soy tan chico como para que no me dé cuenta.'),
    linea('nico', 'duda', 'Nos abordaron. Unos dicen que el capitán nos salva y otros que nos esconde algo. Yo creo que las dos cosas.'),
    linea('nico', 'sola', 'Nos abordaron. El capitán murió. Desde entonces cada uno hace lo que le parece.'),
    linea('clara', 'capitan', 'Hay enjambre a bordo, y afuera vienen más. El capitán me despertó cuando podía haber cerrado la puerta. No me olvido de eso.'),
    linea('clara', 'contra', 'Hay enjambre a bordo, y nadie sabe que estamos aquí. La radio de largo alcance no contesta, y no está rota. Pregúntese quién manda en la radio.'),
    linea('clara', 'duda', 'Hay enjambre a bordo, y afuera vienen más. Yo escucho a todos. Todavía no oí a nadie que me lo explique.'),
    linea('clara', 'sola', 'Hay enjambre a bordo. El capitán murió. Lo que sabía se fue con él.'),
    linea('dante', 'capitan', 'Nos abordaron. El capitán pelea adelante. No necesito saber más.'),
    linea('dante', 'contra', 'Nos abordaron. El capitán guarda algo en la bodega y nos pone a nosotros delante de la puerta. Eso es todo.'),
    linea('dante', 'duda', 'Nos abordaron. Peleamos. Arriba discuten.'),
    linea('dante', 'sola', 'Nos abordaron. El capitán murió. Los demás seguimos.'),
    linea('robles', 'capitan', 'Abordaje, varias cubiertas perdidas, y el mando sigue en pie. Tenemos un capitán. No en todas las naves pueden decirlo.'),
    linea('robles', 'contra', 'Abordaje, varias cubiertas perdidas, y un capitán que no informa. Yo le informo eso.'),
    linea('robles', 'duda', 'Abordaje, y varias cubiertas perdidas. El mando está dividido. Yo todavía no elegí.'),
    linea('robles', 'sola', 'Abordaje. El capitán cayó en su puesto. El mando quedó en discusión.'),
    linea('vera', 'capitan', 'Entraron. Se perdió mi sala, y casi toda la comida. El capitán mandó salvar lo que se pudiera antes que la bodega. Eso también hay que contarlo.'),
    linea('vera', 'contra', 'Entraron. Se perdió mi sala, y casi toda la comida. Y el capitán solo pregunta por la bodega. Ahí no hay nada que se coma.'),
    linea('vera', 'duda', 'Entraron. Se perdió mi sala, y casi toda la comida. Quedan unas cajas y una discusión.'),
    linea('vera', 'sola', 'Entraron. Se perdió mi sala, y se murió el capitán. La comida la reparto yo, así que venga a verme.'),
    linea('ibarra', 'contra', 'El capitán lleva algo en la bodega que atrae al enjambre, y no nos lo dice. Eso es lo que pasó. Lo demás son detalles.'),
    linea('ibarra', 'capitan', 'Nos abordaron. Discutí con el capitán todo el viaje, y todavía sigo a sus órdenes. Saque sus conclusiones.'),
    linea('ibarra', 'duda', 'Nos abordaron. Tengo mi versión y el capitán la suya. Cuando subamos, pídale la de él.'),
    linea('ibarra', 'sola', 'Nos abordaron. El capitán murió sin decirnos qué llevamos. Ahora decido yo, hasta que alguien decida mejor.'),
    linea('quiroga', 'capitan', 'Nos abordaron. Perdí gente. Si quiere saber por qué, algún día se lo voy a contar. Hoy necesito que camine.'),
    linea('duarte', 'capitan', 'Hay enjambre. El capitán sigue arriba y sigue pagando. Es lo que me contaron, y me alcanza.'),
    linea('duarte', 'contra', 'Hay enjambre, y murió gente por la carga. Mi carga. El capitán no dio explicaciones. Es lo que me contaron.'),
    linea('duarte', 'duda', 'Hay enjambre. Me contaron dos historias distintas. Las dos terminan en la bodega.'),
    linea('duarte', 'sola', 'Hay enjambre. El capitán murió, me contaron. Yo también acabo de enterarme.'),
    recien('capitan', 'Nos atacaron, pero el capitán está vivo y parece que es de los buenos. Eso me contaron, y yo quería que me contaran eso.'),
    recien('contra', 'Nos atacaron, y puede que sea por la máquina, y el capitán no dice nada, y la encendí yo. Perdón. Es mucho de golpe.'),
    recien('duda', 'Nos atacaron. Hay gente que está con el capitán y gente que no. Yo recién me despierto, no me pregunte.'),
    recien('sola', 'Nos atacaron, y el capitán murió. Lo siento. No lo conocía casi. ¿Usted sí?'),
    antes('capitan', 'Nos abordaron. Yo curo, que no es lo mío, pero alguien tenía que hacerlo. El capitán me dio el botiquín y no me apuró. Con eso me quedo.'),
    { who: 'amparo', si: ['por:amparo', 'cuenta:contra', '!otra_vez', '!cuna:amparo', '!dicho:carga=confiesa'], text: 'Nos abordaron, y puede que sea por lo que yo encendí en la bodega. El capitán les dijo a todos que era la refrigeración. Eso me lo dijo a mí, mirándome fijo.' },
    { who: 'amparo', si: ['por:amparo', 'cuenta:contra', '!otra_vez', '!cuna:amparo', 'dicho:carga=confiesa'], text: 'Nos abordaron, y puede que sea por lo que yo encendí en la bodega. El capitán ya contó que está encendido y que no se puede apagar. Qué es, no lo contó.' },
    antes('duda', 'Nos abordaron. Unos creen en el capitán y otros no. Yo curo heridas, que no opinan.'),
    antes('sola', 'Nos abordaron, y el capitán murió. Era el único que sabía qué encendí antes de dormirme. Perdón. Eso a usted no le dice nada.'),
    linea('lucio', 'capitan', 'Nos abordaron. El capitán vive y está al mando. Es todo lo que necesita saber para ponerse de pie.'),
    linea('lucio', 'contra', 'Nos abordaron. El capitán vive, pero no le dice a su gente por qué se muere. Eso no me lo enseñaron así.'),
    linea('lucio', 'duda', 'Nos abordaron. Hay dos versiones de lo que pasó. No le voy a dar una tercera.'),
    linea('lucio', 'sola', 'Nos abordaron. El capitán murió, y por eso estoy despierto.'),
    otra('capitan', 'Se lo cuento igual que al otro: nos abordaron, y seguimos vivos porque el capitán no aflojó.'),
    otra('contra', 'Se lo cuento igual que al otro: nos abordaron, se murió gente, y el capitán no nos dice por qué.'),
    otra('duda', 'Se lo cuento igual que al otro: nos abordaron, y arriba no se ponen de acuerdo ni en quién tiene la culpa.'),
    otra('sola', 'Se lo cuento igual que al otro: nos abordaron, y el capitán murió.')
  ];
}
