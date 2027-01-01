// Campaña de la nave, capítulo 9: Mantener encendido. El mapa (casillas, salas, compuertas, lugares y
// unidades) está en motin.map.js. La tripulación habla en español neutro.
//
// kind: 'motin' elige las reglas del capítulo (ver «la nave: el motín» en godot/src/core/game.gd).
// Ibarra pide que se abra la bóveda. El capitán dice la verdad o se la calla, y de eso sale quién se va
// con quién: si se calla, cada uno elige por cuánto confía en él (la lealtad); si habla, por si daría la
// vida por lo que llevan, y la lealtad no cuenta. Después el jugador elige a quién seguir.
//
// Las escenas se escriben como en nave2.js y peso.js, con esto de más:
//   who   '@manda' es quien manda (el capitán o, si murió, Lucio); '@contra', quien pide abrir la
//         bóveda; '@lector', quien leyó los registros del capitán y sigue ahí; '@abrio', quien abrió
//         la bóveda o habló con Ibarra; '@remata', quien acaba de terminar con alguien que estaba en el suelo.
//   si    hay_manda        queda quien mande; manda:id, y es esa persona
//         hay_contra       alguien pide abrirla; contra:id, y es esa persona
//         con_manda, con_contra    siguen vivos (quien mandaba puede morir en la pelea)
//         conviene:cual    a quien manda se le van menos si: calla, verdad o igual
//         lector           alguien leyó los registros; lector:id, y es esa persona
//         saben_antesala   y se sabe que el capitán dejó abrirse la antesala con gente adentro
//         va:id=por        por qué eligió así (ver split_if en game.gd); va:por, alguien fue por eso
//         lado:id=cual     mision o planeta; separados, Nico y Dante quedaron uno de cada lado
//         modo:cual        qué se pelea: timon, boveda, hablar (Ibarra va solo) o abrir (nadie discute)
//         bando:cual       con quién va el jugador
//         gana:cual        mision, planeta o nadie; razon:cual, cómo terminó: reducido, timon,
//                          boveda, habla, tarde (no llegaron a tiempo a hablar con Ibarra) o nadie
//         murieron         alguien murió en este capítulo; remataron, y no fue el enjambre
//         cayeron          alguien quedó en el suelo; guardian:id, se quedaría a cuidar la baliza;
//                          guardianes, alguien se quedaría
//         dos              quedan dos con vida en toda la nave (solo: una)
//         duelo            a la mesa llegaron solo dos, uno de cada lado: se pelea hasta que uno caiga
//         falta:comedor    el comedor se perdió en el capítulo 8
//         entra_uno        a la bóveda entra una sola persona (adentro, con: y sin: miran quién entró)
//   fx    'pasa' la pieza de quien habla camina hasta su lado de la mesa; 'oscuro', adentro de la bóveda
//         no se ve nada; 'late', la baliza late por primera vez y se ve todo; 'entran', la vista va a
//         la puerta que quedó abierta, y el enjambre pasa por ahí; 'cierra', la tripulación la cierra;
//         'rodean', la vista vuelve a la baliza, y ya están todos alrededor.
//   En el texto: {manda}, {contra}, {lector}, {van_calla} y {van_verdad} ("se van tres"), {mision} y
//   {planeta} (quiénes están de cada lado, sin quien los encabeza), {vivos}, {muertos} (a bordo, en toda
//   la campaña), {desperto} (quién sacó del hielo a Duarte), {adentro}, {caido}, {remata}, {murieron},
//   {guardianes}.
//
// Escenas: intro; caido, la primera vez que alguien queda en el suelo; mordido, comido y rematado,
// lo que le puede pasar ahí; final, hasta que se abre la puerta; adentro, al entrar en la bóveda; mira_<id>,
// lo que se ve de cerca ahí adentro. Con mira_baliza termina el capítulo.
//
// cruces: lo que se dicen dos de la tripulación la primera vez que se pegan, según se haya dicho la
// verdad o no; la clave son los dos ids en orden alfabético. Quien no tiene nada propio que decirle al
// otro dice su línea de gritos, una sola vez.

import map from './motin.map.js';

const GENTE = ['noemi', 'greta', 'robles', 'dante', 'clara', 'maidana', 'nico', 'amparo', 'duarte', 'vera'];      // sin el capitán, Ibarra ni Lucio
const CALLA = 'dec:respuesta=calla';
const VERDAD = 'dec:respuesta=verdad';

// lo que dice cada uno al levantarse, y por qué (va:id=por)
const pasa = (id, por, text, ...si) => ({ who: id, si: [`va:${id}=${por}`, ...si], fx: 'pasa', text });

const cruce = (...lineas) => lineas.map(([who, text, ...si]) => ({ who, text, ...(si.length ? { si } : {}) }));

export const motin = {
  id: 'motin',
  number: 9,
  campaign: 'Cimbel',
  title: 'Mantener encendido',
  place: 'Nave',
  kind: 'motin',
  // quien está preso también se sienta a la mesa
  prisoners: true,
  // mientras no tenga que tomar el puesto de Clara, Vera mira desde la puerta y no pelea
  voices: { vera: { name: 'Vera', look: 'veraCasco' } },
  fallPerTurn: 0,
  npcNeeded: 0,
  script: {
    intro: [
      // la noche anterior: Lucio hizo la cuenta (es verdad, pero no avisa que si la bóveda se abre todos vuelven a elegir)
      { fx: 'telon', lugar: 'Camarote del capitán', si: ['manda:quiroga', 'con:lucio', '!contra:lucio'] },
      { si: ['manda:quiroga', 'con:lucio', '!contra:lucio'], text: 'Todavía es de noche. Lucio entra en el camarote del capitán sin llamar.' },
      { who: 'lucio', si: ['manda:quiroga', '!contra:lucio'], text: 'Hoy le van a pedir que abra la bóveda. No de buena manera.' },
      { who: 'quiroga', si: ['con:lucio', '!contra:lucio'], text: 'Ya lo sé.' },
      { who: 'lucio', si: ['manda:quiroga', '!contra:lucio'], text: 'Yo sé quién se levanta de la mesa y quién se queda. Hablé con todos, uno por uno. A un recién llegado le cuentan cualquier cosa.' },
      { who: 'quiroga', si: ['con:lucio', '!contra:lucio'], text: 'A cada uno le dijo algo distinto. Eso también me lo contaron.' },
      { who: 'lucio', si: ['manda:quiroga', '!contra:lucio'], text: 'A cada uno le dije lo que necesitaba oír. Funcionó.' },
      { who: 'lucio', si: ['manda:quiroga', '!contra:lucio', 'conviene:calla'], text: 'Hice la cuenta. Si usted se calla, {van_calla}. Si habla, {van_verdad}. Yo no hablaría.' },
      { who: 'lucio', si: ['manda:quiroga', '!contra:lucio', 'conviene:verdad'], text: 'Hice la cuenta. Si usted se calla, {van_calla}. Si habla, {van_verdad}. Por una vez, conviene la verdad.' },
      { who: 'lucio', si: ['manda:quiroga', '!contra:lucio', 'conviene:igual'], text: 'Hice la cuenta. Hable o se calle, {van_calla}. Si da lo mismo, yo no hablaría.' },
      { who: 'quiroga', si: ['con:lucio', '!contra:lucio'], text: '¿Y qué es lo que no me está diciendo?' },
      { who: 'lucio', si: ['manda:quiroga', '!contra:lucio'], text: 'Que si se calla, esa puerta no se puede abrir nunca. Del sobre no se preocupe. Sigue cerrado, y no habla de la carga. De la carga ya sabemos los dos.' },

      // murió el capitán: manda Lucio, que lo sabía desde antes de subir
      { fx: 'telon', lugar: 'Camarote del capitán', si: ['manda:lucio', '!solo'] },
      { si: ['manda:lucio', '!solo'], text: 'El camarote del capitán. La cama está hecha. Lucio no durmió en ella.' },
      { who: 'lucio', si: ['manda:lucio', '!solo', '!conviene:igual'], text: 'Bitácora. Hoy me van a pedir que abra la bóveda. Hice la cuenta. Si me callo, {van_calla}. Si hablo, {van_verdad}.' },
      { who: 'lucio', si: ['manda:lucio', '!solo', 'conviene:igual'], text: 'Bitácora. Hoy me van a pedir que abra la bóveda. Hice la cuenta. Hable o me calle, {van_calla}.' },
      { who: 'lucio', si: ['manda:lucio', '!solo'], text: 'Creen que lo que llevamos lo leí en un sobre. Lo sabía antes de subir. Para eso firmé.' },

      // la mesa
      { fx: 'telon', lugar: 'Comedor', si: ['!falta:comedor'] },
      { fx: 'telon', lugar: 'Salón central', si: ['falta:comedor'] },
      { si: ['!falta:comedor', '!solo', '!dos', 'hay_manda'], text: 'Comedor. Están todos sentados. Nadie sirvió nada.' },
      { si: ['!falta:comedor', 'dos', 'hay_manda', '!contra:lucio'], text: 'Comedor. Dos personas, en una mesa para muchas más. Nadie sirvió nada.' },
      { si: ['falta:comedor', 'dos', 'hay_manda', '!contra:lucio'], text: 'Ya no hay comedor. Dos cajones, uno frente al otro, y nada en medio.' },
      { si: ['falta:comedor', '!solo', '!dos', 'hay_manda'], text: 'Ya no hay comedor. Pusieron una puerta sobre cuatro cajones, y hace de mesa. Están todos sentados.' },
      { si: ['preso:ibarra', 'hay_manda'], text: 'A Ibarra lo trajeron del calabozo. Nadie dio la orden. Nadie preguntó quién lo hizo.' },

      { who: '@contra', si: ['hay_contra', 'manda:quiroga', '!contra:lucio'], text: 'Capitán. Abra la bóveda.' },
      { who: '@contra', si: ['hay_contra', 'manda:lucio'], text: 'Lucio. Abra la bóveda.' },
      { who: '@manda', si: ['hay_contra', '!contra:lucio'], text: 'No.' },

      // lo que se averiguó en el capítulo 5
      { who: '@lector', si: ['hay_contra', 'hay_manda', '!contra:lucio', 'manda:quiroga'], text: 'Entonces cuento yo lo que dicen sus papeles, capitán. Corríjame si me equivoco.' },
      { who: '@lector', si: ['hay_contra', '!contra:lucio', 'manda:lucio'], text: 'Entonces cuento yo lo que decían los papeles del capitán. Usted corríjame, si se atreve.' },
      { who: '@lector', si: ['hay_contra', 'hay_manda', '!contra:lucio', 'prueba:radio'], text: 'La radio no se rompió en el abordaje. La apagaron desde el puente el día que salimos.' },
      { who: '@lector', si: ['hay_contra', 'hay_manda', '!contra:lucio', 'prueba:cartas'], text: 'El rumbo termina en un punto sin nombre. Ahí no hay colonia, ni estación, ni puerto. Ahí no hay nada.' },
      { who: '@lector', si: ['hay_contra', 'hay_manda', '!contra:lucio', 'prueba:manifiesto'], text: 'En la bodega va un solo bulto. No tiene destinatario. Tiene una instrucción: «mantener encendido».' },
      { who: '@lector', si: ['hay_contra', 'hay_manda', '!contra:lucio', 'prueba:orden'], text: 'Y la orden de zarpe dice que la tripulación no será informada. Lo escribieron antes de que subiéramos.' },
      { who: '@lector', si: ['hay_contra', 'manda:quiroga', '!contra:lucio', 'saben_antesala'], text: 'Y una cosa más. La antesala no se abrió sola. Se cancelaba con la tarjeta del capitán. La consola esperó la tarjeta hasta el final. {adentro} también.' },
      { who: 'maidana', si: ['manda:quiroga', 'saben_antesala', '!contra:maidana', '!lector:maidana'], text: 'Señor. Dígame que eso no es cierto.' },
      { who: 'quiroga', si: ['saben_antesala', 'hay_contra', '!contra:lucio'], text: 'Es cierto.' },
      { si: ['con:maidana', 'manda:quiroga', 'saben_antesala', '!contra:maidana', '!lector:maidana'], text: 'Maidana no dice nada más. Se mira las manos.' },
      { who: '@contra', si: ['hay_contra', 'hay_manda', '!contra:lucio', '!lector'], text: 'No tengo ningún papel que mostrar. Tengo una radio muda, un rumbo que nadie explica y una bodega que vale más que cuatro salas.' },
      { who: ['noemi', 'clara', 'vera', 'greta', 'robles', 'nico', 'dante', 'amparo', 'duarte', 'maidana'], si: ['hay_contra', 'hay_manda', '!contra:lucio', 'bajas'], text: '{caidos}. Por lo que hay detrás de esa puerta.' },
      { who: 'amparo', si: ['hay_contra', 'hay_manda', '!contra:lucio'], text: 'Lo encendí yo. Nadie me dijo qué era. Me dijeron que no lo apagara.' },
      { who: 'duarte', si: ['hay_contra', 'hay_manda', '!contra:lucio'], text: 'Esa puerta la sellé yo, y una de las dos llaves es mía. Hasta hoy no pregunté.' },
      { who: '@contra', si: ['hay_contra', 'hay_manda', '!contra:lucio'], text: 'Abra, o diga qué hay adentro. Una de las dos.' },
      { si: ['hay_contra', 'hay_manda', '!contra:lucio', '!dos'], text: '{manda} los mira uno por uno. Se toma su tiempo.' },
      { si: ['hay_contra', 'hay_manda', '!contra:lucio', 'dos'], text: '{manda} mira las sillas vacías, una por una. Se toma su tiempo.' },

      { elige: 'respuesta', si: ['hay_contra', 'hay_manda', '!contra:lucio'], titulo: '¿Qué contesta {manda}?', nota: 'De la respuesta depende quién se queda y quién se va.',
        opciones: [
          { v: 'verdad', name: 'Decir la verdad', text: 'Contar qué llevan y para qué. Cada uno elige según si daría la vida por eso. La confianza deja de importar.' },
          { v: 'calla', name: 'No explicar nada', text: 'La bóveda no se abre. Cada uno elige según la confianza que le quede. Se pelea con rabia: a quien quede en el suelo se lo puede matar.', marca: true }
        ] },
      // el capitán y Lucio solos: los dos lo saben, y no hay a quién ocultárselo
      { elige: 'respuesta', si: ['contra:lucio'], solo: 'verdad' },
      { si: ['contra:lucio'], text: 'Dos platos. El capitán en una punta, Lucio en la otra.' },
      { who: 'lucio', si: ['contra:lucio'], text: 'Quedamos los dos que lo sabíamos, capitán. Nadie nos va a pedir explicaciones.' },
      { who: 'quiroga', si: ['contra:lucio', 'modo:abrir'], text: 'Entonces vamos a ver si sigue encendida.' },

      // la verdad
      { who: 'quiroga', si: [VERDAD, '!contra:lucio'], text: 'Lo voy a decir una sola vez. No hay ninguna colonia. No la hubo nunca.' },
      { who: 'lucio', si: [VERDAD, 'manda:lucio'], text: 'Prefiero que lo sepan por mí y no por una puerta rota. No hay ninguna colonia. No la hubo nunca.' },
      { who: '@manda', si: [VERDAD, '!contra:lucio'], text: 'En la bóveda hay una baliza. Llama al enjambre. Mientras esté encendida, la siguen a ella y a nada más.' },
      { who: '@manda', si: [VERDAD, '!contra:lucio'], text: 'Detrás de nosotros quedaron mundos habitados. El rumbo se aleja de todos. No termina en ningún puerto porque no hace falta que termine.' },
      { si: [VERDAD, '!contra:lucio'], text: 'Nadie se mueve. Se oye el motor.' },
      { who: ['clara', 'noemi', 'greta', 'dante', 'nico', 'vera', 'duarte', 'robles', 'amparo', 'maidana', 'ibarra'], si: [VERDAD, '!contra:lucio'], text: 'Somos la carnada.' },
      { who: '@manda', si: [VERDAD, '!contra:lucio'], text: 'Sí.' },
      { who: 'amparo', si: [VERDAD, '!contra:lucio'], text: 'Lo que encendí los llama. Los estuve llamando yo.' },
      { who: '@contra', si: [VERDAD, 'manda:quiroga', '!contra:lucio'], text: '¿Y cuándo pensaba decirlo?' },
      { who: 'quiroga', si: [VERDAD, '!contra:lucio'], text: 'Nunca. Quien lo sabe no duerme. Me pareció que con uno alcanzaba.' },
      { who: 'lucio', si: [VERDAD, 'manda:quiroga', '!contra:lucio'], text: 'Con dos.' },
      { si: [VERDAD, 'manda:quiroga', 'con:lucio', '!contra:lucio'], text: 'Todos se vuelven hacia Lucio. Él sigue mirando al capitán.' },
      { who: 'lucio', si: [VERDAD, 'manda:quiroga', '!contra:lucio'], text: 'Firmé antes de subir. No le mentí a nadie. Nadie me lo preguntó.' },
      { who: '@contra', si: [VERDAD, 'manda:lucio'], text: 'Usted lo sabía cuando abrió ese sobre delante de todos.' },
      { who: 'lucio', si: [VERDAD, 'manda:lucio'], text: 'Lo sabía antes de subir. Quería verles la cara.' },

      // el silencio
      { who: 'quiroga', si: [CALLA], text: 'La bóveda no se abre.' },
      { who: 'lucio', si: [CALLA, 'manda:lucio'], text: 'La bóveda no se abre. Era la orden del capitán, y es la mía.' },
      { who: '@contra', si: [CALLA], text: '¿Por qué?' },
      { who: 'quiroga', si: [CALLA, '!dos'], text: 'Prefiero que me odien por callarme. No voy a decir más.' },
      { who: 'quiroga', si: [CALLA, 'dos'], text: 'Prefiero que me odie por callarme. No voy a decir más.' },
      { who: 'lucio', si: [CALLA, 'manda:lucio', '!dos'], text: 'Porque preferirían no haber preguntado.' },
      { who: 'lucio', si: [CALLA, 'manda:lucio', 'dos'], text: 'Porque preferiría no haber preguntado.' },
      { si: [CALLA], text: 'Nadie se mueve. Se oye el motor.' },

      // la alarma
      { fx: 'alarma', si: ['hay_manda', 'hay_contra', '!contra:lucio'], text: 'Y después, la alarma. Nadie pregunta de dónde viene. La popa está abierta desde que la mordieron.' },
      { who: ['clara', 'robles', 'nico', 'dante', 'greta', 'vera', 'noemi', 'amparo', 'duarte', 'maidana'], si: ['hay_manda', 'hay_contra', '!contra:lucio'], text: 'Están entrando. Por la popa y por los conductos.' },
      { who: '@contra', si: ['hay_manda', '!contra:lucio'], text: 'Van a entrar siempre. Así es como nos morimos.' },
      { who: '@manda', si: ['hay_contra', '!contra:lucio'], text: 'Si dejamos de volar, entran en otro lado.' },
      { who: GENTE, si: [CALLA], text: '¿En qué otro lado?' },
      { who: '@contra', si: [CALLA, 'duelo'], text: '¿En qué otro lado?' },
      { si: [CALLA], text: '{manda} no contesta.' },

      // lo que propone cada uno
      { who: '@contra', si: [VERDAD, 'modo:timon'], text: 'Hay un planeta al alcance. Soltamos la bóveda con la baliza encendida, y que la sigan a ella. Nosotros bajamos.' },
      { who: '@manda', si: [VERDAD, 'modo:timon'], text: 'Sin nadie que la cuide se apaga en unos días. Y ese día el enjambre queda suelto.' },
      { who: 'ibarra', si: [VERDAD, 'modo:timon', 'contra:ibarra', '!duelo'], text: 'El timón está en el puente, y nadie más que yo sabe bajar esta nave. Quien venga conmigo, de pie.' },
      { who: 'ibarra', si: [VERDAD, 'duelo', 'contra:ibarra'], text: 'El timón está en el puente, y sé bajar esta nave. No queda nadie más que elija. Usted o yo.' },
      { who: '@contra', si: [VERDAD, 'modo:timon', '!contra:ibarra', '!duelo'], text: 'Nunca bajé una nave. Voy a bajar esta. Quien venga conmigo, de pie.' },
      { who: '@contra', si: [VERDAD, 'duelo', '!contra:ibarra'], text: 'Nunca bajé una nave. Voy a bajar esta. No queda nadie más que elija. Usted o yo.' },
      { who: '@contra', si: ['modo:boveda', 'manda:quiroga', 'con:duarte', '!contra:duarte'], text: 'Entonces la abro yo. Hacen falta su tarjeta y la llave de Duarte. Quien quiera saber qué cuidamos, de pie.' },
      { who: 'duarte', si: ['modo:boveda', 'manda:quiroga', 'contra:duarte', '!duelo'], text: 'Entonces la abro yo. La llave la tengo. Me falta su tarjeta. Quien quiera saber qué cuidamos, de pie.' },
      { who: '@contra', si: ['modo:boveda', 'manda:quiroga', 'sin:duarte', '!duelo'], text: 'Entonces la abro yo. La llave de Duarte me la quedé. Me falta su tarjeta. Quien quiera saber qué cuidamos, de pie.' },
      { who: '@contra', si: ['modo:boveda', 'manda:lucio', 'con:duarte', '!contra:duarte'], text: 'Tengo la tarjeta del capitán. Me falta la llave de Duarte. Quien quiera saber qué cuidamos, de pie.' },
      { who: '@contra', si: ['modo:boveda', 'manda:lucio', 'sin:duarte', '!duelo'], text: 'Tengo la tarjeta del capitán y la llave de Duarte. No le estoy pidiendo permiso. Quien quiera saber qué cuidamos, de pie.' },
      { who: 'duarte', si: ['modo:boveda', 'manda:lucio', 'contra:duarte', '!duelo'], text: 'Tengo la tarjeta del capitán y tengo mi llave. No le estoy pidiendo permiso. Quien quiera saber qué cuidamos, de pie.' },
      // quedan solo dos: no hay a quién convencer
      { who: '@contra', si: ['modo:boveda', 'duelo', 'manda:quiroga', '!contra:duarte'], text: 'Entonces la abro yo. La llave de Duarte me la quedé. Me falta su tarjeta, y no queda nadie que se ponga en medio.' },
      { who: 'duarte', si: ['modo:boveda', 'duelo', 'manda:quiroga', 'contra:duarte'], text: 'Entonces la abro yo. La llave la tengo. Me falta su tarjeta, y no queda nadie que se ponga en medio.' },
      { who: '@contra', si: ['modo:boveda', 'duelo', 'manda:lucio', '!contra:duarte'], text: 'Tengo la tarjeta del capitán y la llave de Duarte. No le estoy pidiendo permiso.' },
      { who: 'duarte', si: ['modo:boveda', 'duelo', 'manda:lucio', 'contra:duarte'], text: 'Tengo la tarjeta del capitán y tengo mi llave. No le estoy pidiendo permiso.' },

      // uno por uno
      { fx: 'mapa', si: ['modo:timon'], text: 'De un lado de la mesa, el puente. Del otro, la popa. {contra} se pone de pie.' },
      { fx: 'mapa', si: ['modo:boveda'], text: 'De un lado de la mesa, la bóveda. Del otro, el puente. {contra} se pone de pie.' },

      pasa('nico', 'dante_murio', 'Dante murió por esto. Si lo apagamos, murió por nada.'),
      pasa('nico', 'dante_vive', 'Yo no viví casi nada, capitán. Quiero ver qué hay ahí abajo.', 'manda:quiroga'),
      pasa('nico', 'dante_vive', 'Yo no viví casi nada. Quiero ver qué hay ahí abajo.', '!manda:quiroga'),
      pasa('nico', 'confia', 'Siempre me sacó de donde me metí. Yo le creo.', 'manda:quiroga'),
      pasa('nico', 'confia', 'Si el capitán no quería abrirla, sería por algo.', '!manda:quiroga'),
      pasa('nico', 'desconfia', 'Siempre me dicen que después me explican. Ya es después.'),
      pasa('nico', 'duda', 'No entiendo nada. Voy con los demás.'),

      pasa('dante', 'nico_murio', 'Quería que Nico llegara a algún lado. Ya no tengo a quién llevar. Que sirva para otros.'),
      pasa('dante', 'nico_vive', 'Nico baja vivo de esta nave. Lo demás no es asunto mío.'),
      pasa('dante', 'confia', 'Si él dice que no se abre, no se abre.'),
      pasa('dante', 'desconfia', 'Me despertaron para cuidar esa puerta. Quiero saber qué hay detrás.'),
      pasa('dante', 'duda', 'No sé quién tiene razón. En el medio no me quedo.'),
      { who: 'dante', si: ['separados', 'lado:dante=mision'], text: 'Nico. Ven aquí.' },
      { who: 'dante', si: ['separados', 'lado:dante=planeta'], text: 'Nico, ven conmigo.' },
      { who: 'nico', si: ['separados'], text: 'No. Esta vez no.' },

      pasa('maidana', 'causa', 'Vi morir gente por mucho menos. Me quedo, señor.', 'manda:quiroga'),
      pasa('maidana', 'causa', 'Vi morir gente por mucho menos. Me quedo.', '!manda:quiroga'),
      pasa('maidana', 'antesala', 'Por esa baliza me quedaría. Por usted, ya no. {adentro}, del otro lado de ese vidrio. Y usted, con la tarjeta en el bolsillo.', 'manda:quiroga'),
      pasa('maidana', 'antesala', 'Por esa baliza me quedaría. Pero ya vi a un capitán dejar gente detrás de un vidrio para cuidarla.', '!manda:quiroga'),
      pasa('maidana', 'confia', 'Serví con él en cosas peores. No me hacen falta explicaciones.'),
      pasa('maidana', 'desconfia', 'Le fui leal muchos años, señor. Me habría bastado con una palabra.', 'manda:quiroga'),
      pasa('maidana', 'desconfia', 'Al capitán le habría creído. A usted no lo conozco.', '!manda:quiroga'),
      pasa('maidana', 'duda', 'Nunca me gustó elegir. Elijo.'),

      pasa('robles', 'causa', 'Para esto me alisté. Solo faltaba que alguien lo dijera.'),
      pasa('robles', 'dante_murio', 'Dante era mi soldado. No pierdo a otro por una luz encendida.'),
      pasa('robles', 'confia', 'El mando es el mando.'),
      pasa('robles', 'desconfia', 'Yo obedezco órdenes. Esto no es una orden. Es un secreto.'),
      pasa('robles', 'duda', 'Cuando la orden no está clara, uno va con el grueso de la tropa.'),

      pasa('noemi', 'mundos', 'Somos {vivos}. Del otro lado hay mundos enteros. Es la cuenta más fácil que hice en mi vida, y la peor.'),
      pasa('noemi', 'muertos', 'Ya enterré a {muertos}. No voy a cerrarles los ojos a todos para que en otro mundo duerman tranquilos.'),
      pasa('noemi', 'confia', 'Nunca me escondió a un herido. Le creo.', 'manda:quiroga'),
      pasa('noemi', 'confia', 'El capitán dio su vida por esa puerta. Yo no la abro.', '!manda:quiroga'),
      pasa('noemi', 'desconfia', 'Me pide que cosa y que no pregunte. Ya no.'),
      pasa('noemi', 'duda', 'No sé a quién creerle. Sé a quiénes voy a tener que coser.'),

      pasa('duarte', 'deuda', '{desperto} me sacó del hielo, y ya no está para cobrármelo. Me quedo en su lugar.'),
      pasa('duarte', 'contrato', 'Yo firmé para llevar la carga. No firmé para irme con ella.'),
      pasa('duarte', 'confia', 'La otra llave la tengo yo. Se queda conmigo, y yo me quedo aquí.'),
      pasa('duarte', 'desconfia', 'La otra llave la tengo yo. Hoy se usa.'),
      pasa('duarte', 'duda', 'La llave va conmigo. Y yo voy con los demás.'),

      pasa('amparo', 'baliza', 'La encendí yo. Si hay que cuidarla, la cuido yo.'),
      pasa('amparo', 'medica', 'La encendí yo, sí. Pero después me dieron un botiquín. Ahora me toca que vivan.'),
      pasa('amparo', 'confia', 'Me pidió que no la apagara. Si no dice por qué, será por algo.'),
      pasa('amparo', 'desconfia', 'Yo la encendí y no sé qué es. Así no puedo seguir.'),
      pasa('amparo', 'duda', 'Solo quiero que alguien me diga qué encendí.'),

      pasa('clara', 'pruebas', 'Cuatro registros, y ahora encajan. Apagaron la radio para que nadie viniera a buscarnos. Para no traérselos a nadie. Me quedo.'),
      pasa('clara', 'carnada', 'Si me lo hubieran preguntado, habría dicho que sí. Nadie preguntó.'),
      pasa('clara', 'confia', 'Odio que no me conteste. Pero le creo.'),
      pasa('clara', 'desconfia', 'Pregunté por las buenas. Muchas veces.'),
      pasa('clara', 'duda', 'Que nadie me pida que esté segura.'),

      pasa('vera', 'puesto', 'Clara murió en su puesto, y ahora es el mío. No me voy.'),
      pasa('vera', 'confia', 'Me prometió que iba a volver a plantar. Yo le creo.', 'manda:quiroga'),
      pasa('vera', 'confia', 'El capitán no quería que se abriera. Para mí alcanza.', '!manda:quiroga'),
      pasa('vera', 'desconfia', 'Perdí una sala entera por esa puerta. Quiero verla abierta.'),
      pasa('vera', 'duda', 'Yo voy donde vayan los demás.'),
      { who: 'vera', si: ['modo:timon', '!murio:clara'], text: 'Yo no peleo con nadie. Pero me gustaría plantar algo en tierra de verdad antes de morirme.' },
      { who: 'vera', si: ['modo:boveda', '!murio:clara'], text: 'Yo no peleo con nadie. Y no pienso sentarme a mirar.' },

      pasa('lucio', 'causa', 'Yo sabía lo que firmaba. No me muevo de aquí.', VERDAD),
      pasa('lucio', 'causa', 'La bóveda no se abre. Yo tampoco la abriría.', CALLA),
      pasa('lucio', 'cuenta', 'No me sumo a nadie. Hice la cuenta. No queda quien repare la nave, y no queda comida: el rumbo no se cumple. Prefiero un plan que se pueda cumplir.'),

      pasa('greta', 'cuenta', 'Conté cuántos hay de cada lado. Me quedo con los que pueden mantener esto andando.', 'lado:greta=mision'),
      pasa('greta', 'cuenta', 'No hay motor que aguante para siempre. Conté cuántos hay de cada lado, y voy con los que pueden bajar.', 'lado:greta=planeta'),
      pasa('greta', 'confia', 'Me dejó hacer mi trabajo y no me preguntó cómo. Yo tampoco le pregunto.'),
      pasa('greta', 'desconfia', 'Esa puerta pesa más que media nave. Quiero saber qué estoy empujando.'),
      pasa('greta', 'duda', 'Conté cuántos hay de cada lado. Voy con los más.'),

      // nadie más se levanta: Ibarra va solo
      { fx: 'mapa', si: ['modo:hablar'], text: 'Ibarra se pone de pie. Los mira. Nadie más se levanta.' },
      { who: 'ibarra', si: ['modo:hablar', CALLA], text: 'Nadie. Está bien. Entonces la abro yo.' },
      { who: 'ibarra', si: ['modo:hablar', VERDAD], text: 'Nadie. Está bien. Si me voy a morir por eso, primero quiero verlo.' },
      { si: ['modo:hablar'], text: 'Sale por la puerta de popa. Hacia la bóveda. Hacia donde están entrando.' },
      { who: ['robles', 'noemi', 'maidana', 'greta', 'clara', 'dante', 'nico', 'duarte', 'amparo', 'vera', 'lucio'], si: ['modo:hablar'], text: 'Solo no llega.' },
      { who: '@manda', si: ['modo:hablar'], text: 'Voy a buscarlo. No quiero pelear con él. Quiero hablar.' },

      // nadie discute: la abren juntos
      { fx: 'mapa', si: ['modo:abrir', 'hay_manda', 'hay_contra', '!contra:lucio'], text: 'Nadie se pone de pie.' },
      { who: ['noemi', 'greta', 'clara', 'nico', 'duarte', 'dante', 'robles', 'amparo', 'vera', 'maidana'], si: ['modo:abrir', 'hay_manda', VERDAD, '!contra:lucio'], text: 'Si nos vamos a morir por eso, quiero verlo.' },
      { who: '@manda', si: ['modo:abrir', VERDAD, '!contra:lucio', '!solo', '!dos'], text: 'Es lo justo. Vamos todos.' },
      { who: '@manda', si: ['modo:abrir', VERDAD, '!contra:lucio', 'dos'], text: 'Es lo justo. Vamos los dos.' },
      { who: '@manda', si: ['modo:abrir', CALLA, '!dos'], text: 'No me creen. Confían, que no es lo mismo.' },
      { who: '@manda', si: ['modo:abrir', CALLA, '!dos'], text: 'Vengan. La voy a abrir yo.' },
      { who: '@manda', si: ['modo:abrir', CALLA, 'dos'], text: 'No me cree. Confía, que no es lo mismo. Venga. La voy a abrir yo.' },

      // no queda quien mande
      { fx: 'mapa', si: ['!hay_manda', '!solo'], text: 'La silla del capitán está vacía. Se sientan alrededor, y nadie la corre.' },
      { who: '@contra', si: ['!hay_manda', '!solo'], text: 'Ya no queda nadie que lo prohíba. Tengo la tarjeta del capitán, y tengo la otra llave. Hoy se abre.' },
      { who: GENTE, si: ['!hay_manda', '!solo'], otro: true, text: '¿Y si no nos gusta lo que hay adentro?' },
      { who: '@contra', si: ['!hay_manda', '!solo'], text: 'Lo que hay afuera tampoco me gusta.' },
      { who: 'quiroga', si: ['solo'], text: 'Bitácora. Puse todos los platos. Hoy bajo a la bóveda. Quiero ver si sigue encendida.' },
      { who: 'lucio', si: ['solo'], text: 'Bitácora. Soy la tripulación. Hoy bajo a la bóveda, a ver si lo que firmé sigue encendido.' },
      { who: ['ibarra', ...GENTE], si: ['solo'], text: 'Bitácora. Tengo la tarjeta del capitán y la otra llave. Hoy la abro. Alguien tiene que saber por qué murieron todos.' },
      { fx: 'mapa', si: ['solo'], text: 'De camino a la bóveda hay luces apagadas, y ruidos en los conductos.' },
      { fx: 'mapa', si: ['contra:lucio', '!solo'], text: 'De camino a la bóveda hay luces apagadas, y ruidos en los conductos.' },

      // con quién va el jugador
      { elige: 'bando', si: ['modo:timon'], titulo: '¿A quién seguir?', nota: 'Desde aquí se juega con un solo bando.',
        opciones: [
          { v: 'mision', name: '{manda}', text: 'Con {mision}. Que {contra} no llegue al timón.', marca: true, si: ['!sin_mision'] },
          { v: 'mision', name: '{manda}', text: 'Nadie más se queda. Que {contra} no llegue al timón.', marca: true, si: ['sin_mision', '!duelo'] },
          { v: 'mision', name: '{manda}', text: 'No queda nadie más. Termina cuando {contra} caiga.', marca: true, si: ['duelo'] },
          { v: 'planeta', name: '{contra}', text: 'Con {planeta}. Hay que llegar al timón, en la otra punta de la nave.', si: ['!sin_planeta'] },
          { v: 'planeta', name: '{contra}', text: 'Nadie más se va. Hay que llegar al timón, en la otra punta de la nave.', si: ['sin_planeta', '!duelo'] },
          { v: 'planeta', name: '{contra}', text: 'No queda nadie más. Termina cuando {manda} caiga.', si: ['duelo'] }
        ] },
      { elige: 'bando', si: ['modo:boveda'], titulo: '¿A quién seguir?', nota: 'Desde aquí se juega con un solo bando.',
        opciones: [
          { v: 'mision', name: '{manda}', text: 'Con {mision}. Que nadie abra la bóveda.', marca: true, si: ['!sin_mision'] },
          { v: 'mision', name: '{manda}', text: 'Nadie más se queda. Que nadie abra la bóveda.', marca: true, si: ['sin_mision', '!duelo'] },
          { v: 'mision', name: '{manda}', text: 'No queda nadie más. Termina cuando {contra} caiga.', marca: true, si: ['duelo'] },
          { v: 'planeta', name: '{contra}', text: 'Con {planeta}. Hay que juntar la tarjeta y la llave, y abrir la bóveda.', si: ['!sin_planeta'] },
          { v: 'planeta', name: '{contra}', text: 'Nadie más se va. Hay que juntar la tarjeta y la llave, y abrir la bóveda.', si: ['sin_planeta', '!duelo'] },
          { v: 'planeta', name: '{contra}', text: 'No queda nadie más. Termina cuando {manda} caiga.', si: ['duelo'] }
        ] },
      { who: '@manda', si: ['modo:timon', '!duelo'], text: 'Aquí no se mata a nadie. Quien caiga, queda afuera. Nada más.' },
      { who: '@contra', si: ['modo:timon', '!duelo'], text: 'Nada más.' },
      { who: '@manda', si: ['modo:timon', 'duelo'], text: 'No voy a matar a la última persona que queda a bordo. Quien caiga, perdió. Nada más.' },
      { who: '@contra', si: ['modo:timon', 'duelo'], text: 'Nada más.' },
      { who: '@contra', si: ['modo:boveda'], text: 'No quiero matar a nadie.' },
      { who: '@manda', si: ['modo:boveda'], text: 'Entonces siéntese.' },
      { who: ['robles', 'greta', 'duarte', 'clara', 'noemi', 'maidana', 'dante', 'nico', 'amparo', 'vera', 'lucio'], si: ['modo:timon', '!duelo'], text: 'El enjambre no distingue bandos. A quien quede en el suelo hay que meterlo en una sala, o no dura.' },
      { who: ['robles', 'greta', 'duarte', 'clara', 'noemi', 'maidana', 'dante', 'nico', 'amparo', 'vera', 'lucio'], si: ['modo:boveda', '!duelo'], text: 'Y el enjambre no distingue bandos. A quien quede en el suelo se lo van a comer.' }
    ],

    // La primera vez que alguien queda en el suelo.
    caido: [
      { text: '{caido} cae, y no se levanta. Respira.' },
      { who: ['noemi', 'amparo', 'robles', 'greta', 'clara', 'nico', 'dante', 'duarte', 'vera', 'maidana', 'ibarra', 'quiroga'], text: 'Hay que llevar a {caido} a una sala y cerrar la puerta. Ahí el enjambre no entra.' }
    ],
    mordido: [
      { text: 'Uno de ellos encontró a {caido} en el suelo.' },
      { who: ['dante', 'nico', 'noemi', 'robles', 'clara', 'greta', 'duarte', 'amparo', 'maidana', 'vera', 'ibarra', 'quiroga', 'lucio'], text: '¡Que alguien se lo quite de encima!' }
    ],
    comido: [
      { text: 'Cuando se apartan, de {caido} no queda nada que levantar.' },
      { who: 'nico', si: ['caido:dante'], text: 'No. No, no, no. Dante.' },
      { who: 'dante', si: ['caido:nico'], text: 'Estaba ahí. Estaba ahí y no fui.' },
      { who: 'robles', si: ['caido:dante', 'sin:nico'], text: 'Era mi soldado.' },
      { who: ['noemi', 'clara', 'greta', 'robles', 'duarte', 'vera', 'amparo', 'nico', 'dante', 'maidana', 'ibarra', 'quiroga'], si: ['!caido:nico', '!caido:dante'], text: 'Esto no lo quería nadie.' },
      { who: 'lucio', si: ['!caido:nico', '!caido:dante'], text: 'Uno menos que alimentar. Alguien tenía que pensarlo.' }
    ],
    rematado: [
      { text: '{remata} no aparta el arma. {caido} no llega a decir nada.' },
      { who: 'nico', si: ['caido:dante'], text: 'Estaba en el suelo. ¡Estaba en el suelo!' },
      { who: 'dante', si: ['caido:nico'], text: 'Estaba en el suelo. Era un chico, y estaba en el suelo.' },
      { who: ['noemi', 'clara', 'vera', 'amparo', 'greta', 'robles', 'duarte', 'nico', 'dante', 'maidana', 'ibarra', 'quiroga'], si: ['!caido:nico', '!caido:dante'], otro: true, text: 'Estaba en el suelo. Ya estaba en el suelo.' }
    ],

    final: [
      // --- gana quien cuida la misión ---
      { si: ['gana:mision', '!duelo'], text: '{contra} queda en el suelo. Uno por uno, los demás bajan las armas.' },
      { si: ['gana:mision', 'duelo'], text: '{contra} queda en el suelo. {manda} baja el arma.' },
      { fx: 'telon', lugar: 'Puente', si: ['gana:mision'] },
      { si: ['gana:mision', 'duelo', 'con_contra', 'con_manda'], text: '{manda} levanta a {contra}. Nadie dice nada mientras lo hace.' },
      { si: ['gana:mision', 'cayeron', '!duelo'], text: 'Levantan a los que quedaron en el suelo, a los de un lado y a los del otro. Nadie dice nada mientras lo hacen.' },
      { who: ['noemi', 'robles', 'clara', 'greta', 'duarte', 'vera', 'dante', 'nico', 'amparo', 'maidana', 'ibarra', 'quiroga'], si: ['!gana:nadie', 'murieron'], text: '{murieron}.' },
      { who: ['noemi', 'clara', 'vera', 'robles', 'greta', 'amparo', 'nico', 'dante', 'duarte'], si: ['!gana:nadie', 'remataron'], text: 'Eso no lo hizo el enjambre. Lo hicimos nosotros.' },
      { who: '@contra', si: ['gana:mision', 'con_contra', VERDAD], text: 'Se va a apagar igual. Usted lo sabe.' },
      { who: '@manda', si: ['gana:mision', 'con_contra', VERDAD], text: 'Todo se apaga. Que tarde.' },
      { who: '@contra', si: ['gana:mision', 'con_contra', 'con_manda', CALLA], text: 'Ni siquiera ahora lo va a decir.' },
      { who: '@contra', si: ['gana:mision', 'con_contra', '!con_manda', CALLA], text: 'Se murió sin decirlo. Déjenme verlo, por lo menos.' },
      { who: '@manda', si: ['gana:mision', 'con_contra', CALLA], text: 'No.' },
      { elige: 'destino', si: ['gana:mision', 'con_contra', 'con_manda'], titulo: '¿Qué se hace con {contra}?', nota: 'La nave sigue su rumbo. Lo decide {manda}.',
        opciones: [
          { v: 'perdona', name: 'Perdonar', text: 'Que cada uno vuelva a su puesto, como si no hubiera pasado. Casi todos lo van a agradecer.', marca: true, si: ['!duelo'] },
          { v: 'perdona', name: 'Perdonar', text: 'Que vuelva a su puesto, como si no hubiera pasado. No queda nadie más para ocuparlo.', marca: true, si: ['duelo'] },
          { v: 'encierra', name: 'Encerrar', text: 'Al calabozo. No sale a pelear en lo que queda de viaje.' },
          { v: 'espacio', name: 'Lanzar al espacio', text: 'Que nadie vuelva a intentarlo. Muere, y nadie lo va a olvidar.', si: ['!duelo'] },
          { v: 'espacio', name: 'Lanzar al espacio', text: 'Muere, y {manda} sigue el viaje a solas.', si: ['duelo'] }
        ] },
      { who: '@manda', si: ['gana:mision', 'dec:destino=perdona', '!duelo'], text: 'Vuelva a su puesto. Todos, a su puesto.' },
      { who: '@manda', si: ['gana:mision', 'dec:destino=perdona', 'duelo'], text: 'Vuelva a su puesto.' },
      { who: '@contra', si: ['gana:mision', 'dec:destino=perdona'], text: 'No le di la razón.' },
      { who: '@manda', si: ['gana:mision', 'dec:destino=perdona'], text: 'No se la pedí.' },
      { who: '@manda', si: ['gana:mision', 'dec:destino=encierra', '!duelo'], text: 'Al calabozo. Con agua, con comida y con una manta. Y que nadie le hable a través de la puerta.' },
      { who: '@manda', si: ['gana:mision', 'dec:destino=encierra', 'duelo'], text: 'Al calabozo. Le voy a llevar agua, comida y una manta. No me hable a través de la puerta.' },
      { who: '@contra', si: ['gana:mision', 'dec:destino=encierra'], text: 'Va a necesitar a alguien que baje esta nave. Ya sabe dónde encontrarme.' },
      { si: ['gana:mision', 'dec:destino=espacio', '!duelo'], text: '{manda} camina con {contra} hasta la esclusa. Nadie ayuda. Nadie se pone en medio.' },
      { si: ['gana:mision', 'dec:destino=espacio', 'duelo'], text: '{manda} camina con {contra} hasta la esclusa. No queda nadie que se ponga en medio.' },
      { who: '@contra', si: ['gana:mision', 'dec:destino=espacio', VERDAD], text: 'Una vida contra mundos enteros. Es su cuenta, no la mía. Empiece por aquí.' },
      { who: '@contra', si: ['gana:mision', 'dec:destino=espacio', CALLA, '!duelo'], text: 'Pregúntenle qué hay adentro. Pregúntenselo todos los días.' },
      { who: '@contra', si: ['gana:mision', 'dec:destino=espacio', CALLA, 'duelo'], text: 'Ya no queda nadie a quien ocultárselo. Dígamelo.' },
      { si: ['gana:mision', 'dec:destino=espacio', CALLA, 'duelo'], text: '{manda} no contesta.' },
      { fx: 'esclusa', si: ['gana:mision', 'dec:destino=espacio'], text: 'La compuerta se abre y se cierra. Dura menos de lo que parece.' },

      { who: '@manda', si: ['gana:mision', VERDAD, 'con_manda', '!entra_uno', '!duelo'], text: 'Ya saben lo que llevamos. Ahora quiero que lo vean.' },
      { who: '@manda', si: ['gana:mision', VERDAD, 'con_manda', '!entra_uno', 'duelo'], text: 'Ya sabe lo que llevamos. Ahora quiero que lo vea.' },
      { si: ['gana:mision', VERDAD, 'con_manda'], text: '{manda} pasa la tarjeta y gira la llave. La puerta tarda en abrirse.' },
      // se calló, y ganó: baja solo, y nadie más que el jugador ve lo que hay
      { si: ['gana:mision', CALLA, 'con_manda', 'con_contra'], text: 'De madrugada, {manda} baja a la bóveda sin avisarle a nadie. Pasa la tarjeta. Gira la llave.' },
      { si: ['gana:mision', CALLA, 'con_manda', '!con_contra', '!duelo'], text: 'De madrugada, {manda} baja a la bóveda sin avisarle a nadie. Pasa la tarjeta. Gira la llave.' },
      { si: ['gana:mision', CALLA, 'con_manda', '!con_contra', 'duelo'], text: 'De madrugada, {manda} baja a la bóveda. Ya no hay a quién ocultárselo. Pasa la tarjeta. Gira la llave.' },
      // murió en la pelea: ya no hay quien guarde el secreto
      { si: ['gana:mision', '!con_manda'], text: '{manda} no llegó a verlo. Nadie discute lo que hay que hacer. La tarjeta entra, la llave gira, y la puerta tarda en abrirse.' },

      // --- llegan al timón ---
      { si: ['gana:planeta', 'modo:timon', 'razon:timon'], text: '{contra} pone las dos manos en el timón. El suelo se inclina: la nave empieza a girar.' },
      { si: ['gana:planeta', 'modo:timon', 'razon:nadie', '!duelo'], text: 'Del lado de {manda} no queda nadie de pie. {contra} camina hasta el timón sin apuro, y la nave empieza a girar.' },
      { si: ['gana:planeta', 'modo:timon', 'razon:nadie', 'duelo'], text: '{manda} queda en el suelo. {contra} camina hasta el timón sin apuro, y la nave empieza a girar.' },
      { fx: 'telon', lugar: 'Puente', si: ['gana:planeta', 'modo:timon'] },
      { si: ['gana:planeta', 'modo:timon', 'duelo', 'con_manda'], text: 'Después vuelve, y levanta a {manda}.' },
      { si: ['gana:planeta', 'modo:timon', 'cayeron', '!duelo'], text: 'Levantan a los que quedaron en el suelo, a los de un lado y a los del otro.' },
      { who: '@contra', si: ['gana:planeta', 'modo:timon'], text: 'Antes de soltarla quiero verla. Por esa cosa murió gente.' },
      { si: ['gana:planeta', 'modo:timon', 'entra_uno'], text: 'La tarjeta entra, la llave gira, y la puerta tarda en abrirse.' },
      { si: ['gana:planeta', 'modo:timon', '!entra_uno', 'duelo'], text: 'Bajan los dos. La tarjeta entra, la llave gira, y la puerta tarda en abrirse.' },
      { si: ['gana:planeta', 'modo:timon', '!entra_uno', '!duelo'], text: 'Bajan todos. La tarjeta entra, la llave gira, y la puerta tarda en abrirse.' },

      // --- abren la bóveda sin saber qué había ---
      { si: ['gana:planeta', 'modo:boveda', 'razon:boveda'], text: 'Las dos llaves giran a la vez. La puerta tarda en abrirse, como si nunca lo hubiera hecho.' },
      { si: ['gana:planeta', 'modo:boveda', 'razon:nadie', '!duelo'], text: 'Del lado de {manda} no queda nadie de pie. {contra} junta la tarjeta y la llave. La puerta tarda en abrirse.' },
      { si: ['gana:planeta', 'modo:boveda', 'razon:nadie', 'duelo'], text: '{manda} queda en el suelo. {contra} junta la tarjeta y la llave. La puerta tarda en abrirse.' },
      { si: ['gana:planeta', 'modo:boveda', 'duelo', 'con_manda'], text: '{contra} vuelve, y levanta a {manda}. Entran los dos.' },
      { si: ['gana:planeta', 'modo:boveda', 'cayeron', '!duelo'], text: 'Levantan a los que quedaron en el suelo. Nadie quiere quedarse afuera, ni los que peleaban para que no se abriera.' },

      // --- no hubo motín ---
      { who: 'quiroga', si: ['razon:habla', 'abrio:quiroga'], text: 'Ibarra. Deje eso un momento. Míreme.' },
      { who: 'ibarra', si: ['razon:habla', CALLA, 'abrio:quiroga'], text: 'Vine a pedirle una sola cosa, capitán. La misma de siempre.' },
      { who: 'quiroga', si: ['razon:habla', CALLA, 'abrio:quiroga'], text: 'Lo sé. Hizo bien en pedirla. Hice mal en no contestarle.' },
      { who: 'ibarra', si: ['razon:habla', VERDAD, 'abrio:quiroga'], text: 'Ya sé lo que hay adentro. Quería verlo antes de morirme por eso.' },
      { si: ['razon:habla', 'abrio:quiroga'], text: 'El capitán saca la tarjeta del bolsillo, y se la da.' },
      { who: '@abrio', si: ['razon:habla', 'manda:quiroga', '!abrio:quiroga', 'con:quiroga'], text: 'El capitán cayó viniendo a buscarlo. Quería hablar con usted. Ayúdeme a levantarlo.' },
      { si: ['razon:habla', 'manda:quiroga', '!abrio:quiroga', 'con:quiroga'], text: 'Lo levantan entre los dos. El capitán no dice nada. Saca la tarjeta del bolsillo, y se la da a Ibarra.' },
      { who: '@abrio', si: ['razon:habla', 'manda:quiroga', 'sin:quiroga'], text: 'El capitán murió viniendo a buscarlo. Traía esto. Creo que era para usted.' },
      { si: ['razon:habla', 'manda:quiroga', 'sin:quiroga'], text: 'Es la tarjeta. Ibarra la mira un rato antes de usarla.' },
      // manda Lucio
      { who: 'lucio', si: ['razon:habla', 'abrio:lucio', 'manda:lucio'], text: 'Ibarra. Espere. Esa puerta no la abre solo.' },
      { who: 'ibarra', si: ['razon:habla', CALLA, 'abrio:lucio', 'manda:lucio'], text: 'Viene a decirme que no, otra vez.' },
      { who: 'lucio', si: ['razon:habla', CALLA, 'abrio:lucio', 'manda:lucio'], text: 'Vengo a decirle que sí. Me sirve más de mi lado que muerto contra una puerta.' },
      { who: 'ibarra', si: ['razon:habla', VERDAD, 'abrio:lucio', 'manda:lucio'], text: 'Ya sé lo que hay adentro. Quería verlo antes de morirme por eso.' },
      { who: 'lucio', si: ['razon:habla', VERDAD, 'abrio:lucio', 'manda:lucio'], text: 'Es razonable. Véalo, y vuelva a la mesa. Lo necesito en el timón.' },
      { who: '@abrio', si: ['razon:habla', 'manda:lucio', '!abrio:lucio', 'con:lucio'], text: 'Lucio cayó viniendo a buscarlo. No sé qué iba a decirle. Yo solo quiero que esto termine.' },
      { who: '@abrio', si: ['razon:habla', 'manda:lucio', 'sin:lucio'], text: 'Lucio murió viniendo a buscarlo. No sé qué iba a decirle. Yo solo quiero que esto termine.' },
      { si: ['razon:habla', 'manda:lucio'], text: 'La tarjeta entra, la llave gira, y la puerta tarda en abrirse.' },
      { si: ['razon:tarde'], text: 'Cuando llegan a la puerta, ya no hay con quién hablar. Ibarra murió con la mano en la cerradura.' },
      { who: 'quiroga', si: ['razon:tarde'], text: 'Nunca le contesté. Abran. Que alguien vea lo que él quería ver.' },
      { who: 'lucio', si: ['razon:tarde', 'manda:lucio'], text: 'Abran. Ya no tiene sentido seguir callándolo.' },
      { si: ['razon:tarde'], text: 'La tarjeta entra, la llave gira, y la puerta tarda en abrirse.' },
      { si: ['razon:boveda', 'gana:nadie', 'hay_manda', '!solo'], text: '{manda} pasa la tarjeta y gira la llave. La puerta tarda en abrirse.' },
      { si: ['razon:boveda', 'gana:nadie', 'hay_manda', 'solo'], text: 'La tarjeta entra. La llave gira. Nadie más oye abrirse la puerta.' },
      { si: ['razon:boveda', 'gana:nadie', '!hay_manda'], text: 'La tarjeta entra. La llave gira. La puerta tarda en abrirse, como si nunca lo hubiera hecho.' },
    ],

    // --- adentro de la bóveda ---
    //
    // Se entra a oscuras. Con el primer latido se ve todo: blindaje de arriba abajo, ni una ventana, y la baliza
    // en el medio. Adentro no hay nadie más. El enjambre entra después, por la puerta que abrió la tripulación:
    // le pasa por al lado y la rodea. Nunca la vieron: la sienten a través del blindaje, y por eso siguen a la
    // nave. Es lo que buscaron todo el viaje (golpeaban esa puerta en el 4 y abrían ese casco en el 6), y por eso
    // estaba cerrada: si llegan todos la aplastan, y los que quedan afuera se sueltan.
    adentro: [
      { fx: 'oscuro', text: 'No se ve nada. Los pasos tardan en volver.' },
      { fx: 'late', text: 'Entonces late.' },
      { text: 'Blindaje de arriba abajo, sin una sola rendija. Adentro no hay nadie. Solo eso, en el medio, encendido.' },
      { si: ['bodega_perdida'], text: 'Los que se oían caminar de noche caminaban alrededor, del otro lado del blindaje. Ninguno había entrado.' },
      { who: ['duarte', 'greta', 'clara', 'noemi', 'robles', 'vera', 'dante', 'maidana', 'nico', 'ibarra', 'amparo'], si: ['!entra_uno'], text: 'Todo este lugar, para una sola cosa.' },
      { who: 'lucio', si: ['entra_uno', 'gana:mision'], text: 'Más grande que en los planos.' },
      { who: ['robles', 'maidana', 'dante', 'clara', 'greta', 'noemi', 'duarte', 'vera', 'nico', 'amparo', 'ibarra', 'quiroga', 'lucio'], si: ['!entra_uno'], otro: true, text: 'En el pasillo ya no se oyen golpes.' },
      { fx: 'entran', si: ['!entra_uno'], text: 'La puerta quedó abierta. Entran por ahí, uno atrás de otro, y pasan al lado de la tripulación, rozándola. Ninguno la mira.' },
      { fx: 'entran', si: ['entra_uno'], text: 'La puerta quedó abierta. Entran por ahí, uno atrás de otro, y pasan rozándole el traje. Ninguno se detiene.' },
      { who: 'quiroga', si: ['!entra_uno', 'dos', 'manda:quiroga'], text: 'No se mueva. No vienen por nosotros. Nunca vinieron por nosotros. Estábamos en el medio.' },
      { who: 'quiroga', si: ['!entra_uno', '!dos', 'manda:quiroga'], text: 'No se muevan. No vienen por nosotros. Nunca vinieron por nosotros. Estábamos en el medio.' },
      { who: 'lucio', si: ['!entra_uno', 'dos', 'manda:lucio'], text: 'No se mueva. No vienen por nosotros. Para ellos éramos una puerta cerrada.' },
      { who: 'lucio', si: ['!entra_uno', '!dos', 'manda:lucio'], text: 'No se muevan. No vienen por nosotros. Para ellos éramos una puerta cerrada.' },
      { who: ['maidana', 'robles', 'noemi', 'ibarra', 'clara', 'greta', 'dante', 'duarte', 'vera', 'nico', 'amparo'], si: ['!entra_uno', 'sin:quiroga', 'sin:lucio'], text: 'No vienen por nosotros. Nunca vinieron por nosotros. Estábamos en el medio.' },

      // por qué estaba cerrada
      { who: 'ibarra', si: ['!entra_uno', VERDAD, 'con_manda'], text: '¿Por esto no se podía abrir?' },
      { who: ['clara', 'greta', 'noemi', 'duarte', 'robles', 'maidana', 'dante', 'nico', 'vera', 'amparo'], si: ['!entra_uno', VERDAD, 'con_manda', 'sin:ibarra'], text: '¿Por esto no se podía abrir?' },
      { who: '@manda', si: ['!entra_uno', VERDAD, 'con_manda'], text: 'Cerrada, la sienten a través del blindaje, y nos siguen. Abierta, vienen hasta ella. Si llegan todos, la aplastan.' },
      { who: 'quiroga', si: ['!entra_uno', CALLA], text: 'Por esto no se abría. Si llegan todos, la aplastan.' },
      { who: 'lucio', si: ['!entra_uno', CALLA, 'sin:quiroga'], text: 'Por esto no se abría. Si llegan todos, la aplastan.' },
      { fx: 'cierra', si: ['!entra_uno', 'dos'], text: 'Empujan la puerta entre los dos, antes de que pasen más. Los que entraron ni se enteran.' },
      { fx: 'cierra', si: ['!entra_uno', '!dos'], text: 'Entre varios empujan la puerta, antes de que pasen más. Los que entraron ni se enteran.' },
      { fx: 'cierra', si: ['entra_uno'], text: 'La puerta se cierra sola, con su propio peso. Los que entraron ni se enteran.' },

      { fx: 'rodean', text: 'Bajaron al pozo, treparon por las paredes y la rodearon. Ahora están quietos.' },
      { who: 'nico', si: ['!entra_uno'], text: '¿Cuántos son?' },
      { who: ['robles', 'maidana', 'clara', 'greta', 'duarte', 'dante', 'noemi', 'ibarra', 'vera', 'amparo'], si: ['!entra_uno', 'con:nico'], text: 'Mejor no contarlos.' },
      { who: 'quiroga', si: ['entra_uno', 'gana:mision'], text: 'Buenas noches.' },
      { who: 'quiroga', si: ['!entra_uno', 'dos', VERDAD, 'manda:quiroga'], text: 'Camine despacio. Mientras la luz lata, para ellos no hay otra cosa.' },
      { who: 'quiroga', si: ['!entra_uno', '!dos', VERDAD, 'manda:quiroga'], text: 'Caminen despacio. Mientras la luz lata, para ellos no hay otra cosa.' },
      { who: 'lucio', si: ['!entra_uno', 'dos', VERDAD, 'manda:lucio'], text: 'Camine despacio. Mientras la luz lata, para ellos aquí no hay nadie.' },
      { who: 'lucio', si: ['!entra_uno', '!dos', VERDAD, 'manda:lucio'], text: 'Caminen despacio. Mientras la luz lata, para ellos aquí no hay nadie.' },
      { who: '@contra', si: ['!entra_uno', '!' + VERDAD], text: 'Despacio. Quiero ver qué es eso.' }
    ],

    // Lo que se puede mirar de cerca, una vez cada cosa (ver mira en boveda.map.js).
    mira_placa: [
      { text: 'Una chapa de bronce, con una sola línea: «Mantener encendido».' },
      { text: 'Debajo está el registro. Hay una sola firma, de la noche en que zarparon: Amparo.' },
      { who: 'amparo', text: 'Esa letra es mía. Me temblaba la mano. Se nota, ¿no?' },
      { who: ['clara', 'greta', 'noemi', 'robles', 'nico', 'dante', 'duarte', 'vera', 'maidana', 'ibarra'], si: ['sin:amparo', '!entra_uno'], text: 'No dice qué es. No dice para quién. Dice qué hay que hacer, y nada más.' },
      { who: 'quiroga', si: ['entra_uno'], text: 'La primera vez que la leí, pensé que faltaba el resto.' },
      { who: 'lucio', si: ['entra_uno'], text: 'Dos palabras. No hacían falta más.' }
    ],
    mira_carga: [
      { text: 'Cajones de la colonia, con su franja verde y su etiqueta. El primero está vacío. El segundo también.' },
      { text: 'El de atrás ni siquiera es un cajón. Es un frente pintado, sostenido con dos listones.' },
      { who: 'duarte', text: 'Los subí yo. Pesaban poco, y firmé igual.' },
      { who: 'vera', si: ['!entra_uno'], text: 'Yo traía semillas para esa gente.' },
      { who: ['greta', 'noemi', 'clara', 'robles', 'dante', 'nico', 'maidana', 'ibarra', 'amparo'], si: ['sin:duarte', 'sin:vera', '!entra_uno'], text: 'Le escribieron un número de serie a cada uno. Se tomaron el trabajo.' },
      { who: 'quiroga', si: ['entra_uno'], text: 'Nadie los miró dos veces. Con eso contaban.' },
      { who: 'lucio', si: ['entra_uno'], text: 'Nadie pregunta por lo que ya tiene etiqueta.' }
    ],
    mira_rumbo: [
      { text: 'Un mapa de luz. La nave es un punto. Muy atrás hay otros, más grandes: cada uno es un mundo con gente.' },
      { text: 'Entre la nave y esos mundos hay una nube que se mueve. Va hacia la nave. Delante de la nave no hay nada.' },
      { who: ['noemi', 'greta', 'clara', 'dante', 'robles', 'maidana', 'duarte', 'vera', 'amparo'], si: ['!entra_uno'], text: 'En ese nací yo.' },
      { who: ['dante', 'robles', 'nico', 'clara', 'ibarra', 'maidana', 'duarte', 'noemi', 'vera', 'greta', 'amparo'], otro: true, si: ['!entra_uno'], text: 'Cada día queda más lejos. Ellos también.' },
      { who: 'quiroga', si: ['entra_uno'], text: 'Cada día quedan más lejos. Es lo único que salió bien.' },
      { who: 'lucio', si: ['entra_uno'], text: 'Ninguno de esos puntos sabe que existimos. Así se mide que funciona.' }
    ],
    mira_enjambre: [
      { text: 'Están a un brazo de distancia. Se oye un roce, como de hojas secas. Ninguno se da vuelta.' },
      { text: 'Con cada latido la luz les pasa por los ojos, a todos a la vez.' },
      { who: 'nico', si: ['!entra_uno'], text: 'Podría tocarlo.' },
      { who: ['dante', 'greta', 'robles', 'maidana', 'noemi', 'clara', 'duarte', 'vera', 'amparo', 'ibarra'], si: ['con:nico', '!entra_uno'], text: 'Ni se te ocurra.' },
      { who: ['clara', 'vera', 'noemi', 'greta', 'robles', 'dante', 'maidana', 'duarte', 'amparo', 'ibarra'], si: ['!entra_uno'], otro: true, text: 'No están cazando. Están escuchando.' },
      { who: 'quiroga', si: ['entra_uno'], text: 'En el pasillo nos matan. Aquí parecen dormidos.' },
      { who: 'lucio', si: ['entra_uno'], text: 'Obedecen mejor que nadie en esta nave.' }
    ],

    // La baliza: la última charla es ahí, con todos alrededor.
    mira_baliza: [
      { text: 'De cerca, el latido se siente en el pecho antes que en los ojos.' },

      // se calló, y ganó
      { who: 'quiroga', si: ['gana:mision', CALLA], text: 'Bitácora. Sigue encendida. La siguen a ella. Mientras la sigan, no llegan a ningún lugar donde haya gente.' },
      { who: 'quiroga', si: ['gana:mision', CALLA], text: 'No hay ninguna colonia. Hoy estuve a punto de decirlo.' },
      { who: 'quiroga', si: ['gana:mision', CALLA], text: 'Hoy entraron algunos. Que se queden. Si llegaran todos la aplastarían, y los de afuera quedarían sueltos. Por eso no se abre.' },
      { who: 'lucio', si: ['gana:mision', CALLA, 'manda:lucio'], text: 'Bitácora. Sigue encendida, y el enjambre la sigue. Los mundos que dejamos atrás no van a enterarse nunca. Así estaba previsto.' },
      { who: 'lucio', si: ['gana:mision', CALLA, 'manda:lucio'], text: 'Costó más gente de la que había calculado. El resultado es el mismo.' },
      { who: 'lucio', si: ['gana:mision', CALLA, 'manda:lucio'], text: 'Entraron algunos. No alcanzan a dañarla. Todos, sí. Por eso no se abre.' },
      { si: ['gana:mision', CALLA, 'con_manda'], text: 'Se queda un rato mirándola. Después sale, y cierra con las dos llaves. Ellos se quedan adentro.' },

      // dijo la verdad, y ganó
      { who: 'amparo', si: ['!entra_uno'], text: 'Es esta. La encendí yo.' },
      { who: 'nico', si: ['gana:mision', VERDAD], text: '¿Y por esto nos vamos a morir?' },
      { who: '@manda', si: ['gana:mision', VERDAD, 'con:nico'], text: 'Por esto no van a morir ellos. Los del mapa.' },
      { who: ['maidana', 'robles', 'noemi', 'greta', 'dante', 'clara', 'duarte', 'vera', 'amparo'], si: ['gana:mision', VERDAD, 'con_manda'], text: '¿Y ahora qué hacemos?' },
      { who: '@contra', si: ['gana:mision', VERDAD, 'con_manda', 'duelo', '!entra_uno'], text: '¿Y ahora qué hacemos?' },
      { who: '@manda', si: ['gana:mision', VERDAD, '!entra_uno'], text: 'Lo mismo que ayer. Pero sabiendo.' },
      // la dijo, y entra a solas
      { who: 'quiroga', si: ['gana:mision', VERDAD, 'entra_uno', 'duelo'], text: 'Bitácora. Sigue encendida. Esta vez lo dije. Me escuchó una sola persona, y no le alcanzó.' },
      { who: 'quiroga', si: ['gana:mision', VERDAD, 'entra_uno', '!duelo'], text: 'Bitácora. Sigue encendida. Esta vez lo dije. No quedó nadie que quisiera verla conmigo.' },
      { who: 'lucio', si: ['gana:mision', VERDAD, 'entra_uno', 'manda:lucio'], text: 'Bitácora. Sigue encendida. Se dijo en voz alta, y el resultado es el mismo.' },
      { si: ['gana:mision', VERDAD, 'entra_uno'], text: 'La luz late despacio. No hay nadie más a quien alcance.' },

      // ganaron los que la cuidaban, pero quien mandaba murió en la pelea
      { who: ['clara', 'greta', 'duarte', 'robles', 'noemi', 'dante', 'nico', 'maidana', 'vera', 'ibarra'], si: ['gana:mision', CALLA, '!con_manda'], text: 'No es una carga. Es una baliza. Los está llamando.' },
      { who: 'lucio', si: ['gana:mision', CALLA, '!con_manda'], text: 'Para que nos sigan a nosotros, y no vayan a los mundos habitados. No hay ninguna colonia. No la hubo nunca.' },
      { who: ['noemi', 'robles', 'clara', 'greta', 'maidana', 'dante', 'duarte', 'nico', 'vera', 'amparo', 'ibarra'], si: ['gana:mision', CALLA, '!con_manda', 'sin:lucio', '!entra_uno'], otro: true, text: 'Para que nos sigan a nosotros, y no vayan a donde hay gente. Por eso no había ninguna colonia en el mapa.' },
      { who: ['maidana', 'robles', 'noemi', 'duarte', 'greta', 'amparo', 'dante', 'clara', 'nico', 'vera', 'lucio'], si: ['gana:mision', '!con_manda'], text: '{manda} murió para que siguiera encendida. Se queda encendida.' },
      { si: ['gana:mision', VERDAD, '!entra_uno', '!dos'], text: 'La luz late despacio. Nadie quiere ser el primero en irse.' },
      { si: ['gana:mision', VERDAD, '!entra_uno', 'dos'], text: 'La luz late despacio. Ninguno de los dos quiere ser el primero en irse.' },
      { si: ['gana:mision', CALLA, '!con_manda', '!entra_uno'], text: 'La luz late despacio. Nadie quiere ser el primero en irse.' },

      // gana quien quiere bajar: ahí adentro se decide qué se hace con ella, y con el capitán
      { who: ['clara', 'greta', 'duarte', 'robles', 'noemi', 'dante', 'nico', 'maidana', 'vera', 'ibarra'], si: ['gana:planeta', 'modo:boveda'], text: 'No es una carga. Es una baliza. Los está llamando.' },
      { who: 'quiroga', si: ['gana:planeta', 'modo:boveda'], text: 'Los aleja de los mundos habitados. Mientras late, la siguen a ella. No hay ninguna colonia. No la hubo nunca.' },
      { who: 'lucio', si: ['gana:planeta', 'modo:boveda', 'sin:quiroga'], text: 'Los aleja de los mundos habitados. Mientras late, la siguen a ella. No hay ninguna colonia. No la hubo nunca.' },
      { who: ['noemi', 'robles', 'ibarra', 'clara', 'greta', 'maidana', 'dante', 'duarte', 'nico', 'vera', 'amparo'], si: ['gana:planeta', 'modo:boveda', 'sin:quiroga', 'sin:lucio', '!entra_uno'], otro: true, text: 'Para que nos sigan a nosotros, y no vayan a donde hay gente. Por eso no había ninguna colonia en el mapa.' },
      { who: ['noemi', 'clara', 'dante', 'nico', 'greta', 'robles', 'vera', 'duarte', 'maidana', 'amparo', 'ibarra'], si: ['gana:planeta', 'modo:boveda', '!entra_uno'], otro: true, text: 'Somos la carnada.' },
      { who: '@contra', si: ['gana:planeta', 'modo:boveda', '!entra_uno'], text: 'Peleamos por no saber esto. Con decirlo alcanzaba.' },
      { si: ['gana:planeta', 'modo:boveda', 'guardianes'], text: 'Ahora lo saben todos. Y vuelven a elegir, uno por uno.' },
      { who: '@contra', si: ['gana:planeta'], text: 'La nave baja al planeta. Esto se suelta encendido, con ellos adentro, para que los de afuera lo sigan y no nos sigan a nosotros.' },
      { who: 'amparo', si: ['gana:planeta', 'guardian:amparo'], text: 'Se apaga sola en unos días si nadie la mantiene. Yo sé mantenerla.' },
      { who: ['greta', 'nico', 'clara', 'duarte', 'robles', 'noemi', 'dante', 'maidana', 'quiroga', 'lucio'], si: ['gana:planeta', '!guardian:amparo'], text: 'Se apaga sola en unos días si nadie la mantiene.' },
      { who: 'maidana', si: ['gana:planeta', 'guardian:maidana'], text: 'Alguien tiene que quedarse, entonces. Yo no tengo a nadie esperándome.' },
      { who: 'robles', si: ['gana:planeta', 'guardian:robles'], text: 'Es una guardia. Hice cientos.' },
      { who: 'nico', si: ['gana:planeta', 'guardian:nico'], text: 'Dante se habría quedado.' },
      { who: 'dante', si: ['gana:planeta', 'guardian:dante'], text: 'A mí abajo no me espera nadie.' },

      { elige: 'destino', si: ['gana:planeta', 'con_manda', 'manda:quiroga'], titulo: '¿Qué se hace con el capitán?', nota: 'La nave baja. Lo decide {contra}.',
        opciones: [
          { v: 'perdona', name: 'Perdonar', text: 'Baja con los demás. La baliza se suelta encendida, sin nadie que la cuide.', marca: true, si: ['!duelo'] },
          { v: 'perdona', name: 'Perdonar', text: 'Bajan los dos. La baliza se suelta encendida, sin nadie que la cuide.', marca: true, si: ['duelo'] },
          { v: 'baliza', name: 'Dejar que se quede', text: 'El capitán se queda solo en la bóveda, manteniendo la baliza encendida. Les da tiempo a los que bajan.', si: ['!guardianes', '!duelo'] },
          { v: 'baliza', name: 'Dejar que se quede', text: 'El capitán se queda solo en la bóveda, manteniendo la baliza encendida. {contra} baja a solas.', si: ['duelo'] },
          { v: 'baliza', name: 'Dejar que se quede', text: 'El capitán se queda en la bóveda, manteniendo la baliza encendida, y con él {guardianes}. Les dan tiempo a los que bajan.', si: ['guardianes'] },
          { v: 'encierra', name: 'Encerrar', text: 'Baja como prisionero. La baliza se suelta encendida, sin nadie que la cuide.' },
          { v: 'espacio', name: 'Lanzar al espacio', text: 'Que pague por todos los que no supieron por qué morían.' }
        ] },
      { elige: 'destino', si: ['gana:planeta', 'con_manda', 'manda:lucio'], titulo: '¿Qué se hace con Lucio?', nota: 'La nave baja. Lo decide {contra}.',
        opciones: [
          { v: 'perdona', name: 'Perdonar', text: 'Baja con los demás. La baliza se suelta encendida, sin nadie que la cuide.', marca: true, si: ['!duelo'] },
          { v: 'perdona', name: 'Perdonar', text: 'Bajan los dos. La baliza se suelta encendida, sin nadie que la cuide.', marca: true, si: ['duelo'] },
          { v: 'baliza', name: 'Dejar que se quede', text: 'Lucio se queda en la bóveda, manteniendo la baliza encendida. Les da tiempo a los que bajan.', si: ['!guardianes', '!duelo'] },
          { v: 'baliza', name: 'Dejar que se quede', text: 'Lucio se queda en la bóveda, manteniendo la baliza encendida. {contra} baja a solas.', si: ['duelo'] },
          { v: 'baliza', name: 'Dejar que se quede', text: 'Lucio se queda en la bóveda, manteniendo la baliza encendida, y con él {guardianes}. Les dan tiempo a los que bajan.', si: ['guardianes'] },
          { v: 'encierra', name: 'Encerrar', text: 'Baja como prisionero. La baliza se suelta encendida, sin nadie que la cuide.' },
          { v: 'espacio', name: 'Lanzar al espacio', text: 'Que pague por todos los que no supieron por qué morían.' }
        ] },
      { who: '@contra', si: ['gana:planeta', 'dec:destino=perdona', 'manda:quiroga', '!duelo'], text: 'Baja con nosotros, capitán. Aquí arriba ya no manda. Abajo, ya veremos.' },
      { who: '@contra', si: ['gana:planeta', 'dec:destino=perdona', 'manda:quiroga', 'duelo'], text: 'Baja conmigo, capitán. Aquí arriba ya no manda. Abajo, ya veremos.' },
      { who: 'quiroga', si: ['gana:planeta', 'dec:destino=perdona'], text: 'Si se apaga, van a saber dónde estamos.' },
      { who: '@contra', si: ['gana:planeta', 'dec:destino=perdona', 'manda:lucio', '!duelo'], text: 'Baja con nosotros, Lucio. Y no vuelva a hablar con nadie a solas.' },
      { who: '@contra', si: ['gana:planeta', 'dec:destino=perdona', 'manda:lucio', 'duelo'], text: 'Baja conmigo, Lucio. Y no me cuente nada en el camino.' },
      { who: 'lucio', si: ['gana:planeta', 'dec:destino=perdona', 'manda:lucio', '!duelo'], text: 'Como prefiera. Ya hablé con todos.' },
      { who: 'lucio', si: ['gana:planeta', 'dec:destino=perdona', 'manda:lucio', 'duelo'], text: 'Como prefiera.' },
      { who: 'quiroga', si: ['gana:planeta', 'dec:destino=baliza'], text: 'Suéltenla conmigo adentro. Mientras yo esté, no se apaga.' },
      { who: 'maidana', si: ['gana:planeta', 'dec:destino=baliza', 'manda:quiroga', 'guardian:maidana'], text: 'Dos hacen mejor la guardia que uno, señor.' },
      { who: '@contra', si: ['gana:planeta', 'dec:destino=baliza', 'manda:quiroga'], text: 'No tiene por qué hacerlo.' },
      { who: 'quiroga', si: ['gana:planeta', 'dec:destino=baliza'], text: 'Es lo único que tengo por qué hacer.' },
      { who: 'lucio', si: ['gana:planeta', 'dec:destino=baliza', 'manda:lucio'], text: 'Me quedo con ella. No es un sacrificio. Es lo que firmé.' },
      { who: '@contra', si: ['gana:planeta', 'dec:destino=encierra'], text: 'Baja con las manos atadas. Ahí abajo va a haber tiempo para que conteste todo.' },
      { who: '@manda', si: ['gana:planeta', 'dec:destino=encierra'], text: 'Cuando se apague, no va a haber tiempo para nada.' },
      { fx: 'telon', lugar: 'Puente', si: ['gana:planeta'] },
      { si: ['gana:planeta', 'dec:destino=espacio', '!duelo'], text: 'Lo llevan hasta la esclusa. Camina solo. No pide nada.' },
      { si: ['gana:planeta', 'dec:destino=espacio', 'duelo'], text: 'Van los dos hasta la esclusa. {manda} no pide nada.' },
      { who: 'quiroga', si: ['gana:planeta', 'dec:destino=espacio', '!duelo'], text: 'Cuando se apague, acuérdense de para qué servía.' },
      { who: 'quiroga', si: ['gana:planeta', 'dec:destino=espacio', 'duelo'], text: 'Cuando se apague, acuérdese de para qué servía.' },
      { who: 'lucio', si: ['gana:planeta', 'dec:destino=espacio', 'manda:lucio'], text: 'Es un error. No por mí. Era el único que sabía lo que viene después.' },
      { fx: 'esclusa', si: ['gana:planeta', 'dec:destino=espacio'], text: 'La compuerta se abre y se cierra.' },
      { who: '@contra', si: ['gana:planeta', '!con_manda', 'dec:destino='], text: 'No tenía que terminar así.' },

      { si: ['gana:planeta', 'dec:destino=baliza'], text: 'La bóveda se suelta cerrada, con la baliza encendida. Desde el puente se ve al enjambre abrirse en dos, y seguirla.' },
      { si: ['gana:planeta', '!dec:destino=baliza'], text: 'La bóveda se suelta cerrada, con la baliza encendida y los que entraron a rodearla. Afuera, el enjambre se abre en dos y la sigue. Nadie sabe por cuántos días.' },
      { si: ['gana:planeta'], text: 'Delante crece un planeta rojo y morado, con tormentas del tamaño de un continente.' },
      { who: 'ibarra', si: ['gana:planeta', 'contra:ibarra', '!entra_uno', '!duelo'], text: 'Átense a algo. Voy a bajar.' },
      { who: '@contra', si: ['gana:planeta', '!contra:ibarra', '!entra_uno', '!duelo'], text: 'Átense a algo. Es la primera vez que hago esto.' },
      { who: '@contra', si: ['gana:planeta', 'duelo', '!dec:destino=baliza', '!dec:destino=espacio'], text: 'Átese a algo. Voy a bajar.' },
      { who: '@contra', si: ['gana:planeta', 'duelo', 'dec:destino=baliza'], text: 'Bitácora. Soy toda la tripulación. Voy a bajar.' },
      { who: '@contra', si: ['gana:planeta', 'duelo', 'dec:destino=espacio'], text: 'Bitácora. Soy toda la tripulación. Voy a bajar.' },


      // no hubo motín: entran juntos, y siguen juntos
      { who: 'quiroga', si: ['gana:nadie', CALLA], text: 'Es una baliza. Llama al enjambre, para que nos siga a nosotros y no llegue a los mundos habitados. No hay ninguna colonia. No la hubo nunca.' },
      { who: 'lucio', si: ['gana:nadie', CALLA, 'sin:quiroga'], text: 'Es una baliza. Llama al enjambre, para que nos siga a nosotros y no llegue a los mundos habitados. No hay ninguna colonia. No la hubo nunca.' },
      { who: ['clara', 'noemi', 'greta', 'dante', 'nico', 'vera', 'duarte', 'robles', 'amparo', 'maidana'], si: ['gana:nadie', CALLA, '!solo'], otro: true, text: 'Somos la carnada.' },
      { who: 'ibarra', si: ['razon:habla', CALLA, 'con:quiroga'], text: 'Me lo podría haber dicho el primer día.' },
      { who: 'quiroga', si: ['razon:habla', CALLA, 'con:ibarra'], text: 'Sí.' },
      { who: 'ibarra', si: ['razon:habla', 'con_manda'], text: 'Sigo pensando que hay que bajar. Pero no voy a pelear solo contra todos. El rumbo es suyo.' },
      { who: ['maidana', 'robles', 'noemi', 'greta', 'dante', 'nico', 'clara', 'duarte', 'vera'], si: ['gana:nadie', 'con_manda', '!solo', '!contra:lucio'], text: '¿Y qué hacemos ahora?' },
      { who: '@manda', si: ['gana:nadie', '!solo', '!contra:lucio'], text: 'Mantenerla encendida.' },
      { who: 'lucio', si: ['contra:lucio', 'gana:nadie'], text: 'Sigue encendida. Le dije que no hacía falta mirar.' },
      { who: 'quiroga', si: ['contra:lucio', 'gana:nadie'], text: 'A mí me hacía falta.' },
      { who: 'quiroga', si: ['solo', 'gana:nadie'], text: 'Bitácora. Sigue encendida. Murieron todos, y sigue encendida. Me siento al lado. Alguien tiene que mantenerla.' },
      { who: 'lucio', si: ['solo', 'gana:nadie'], text: 'Bitácora. Sigue encendida. Una sola persona alcanza para mantenerla. Eso también estaba calculado.' },

      // nadie que mande, o nadie que se los explique
      { who: ['clara', 'greta', 'duarte', 'robles', 'noemi', 'ibarra', 'dante', 'nico', 'maidana', 'vera', 'amparo'], si: ['gana:nadie', '!' + VERDAD, 'sin:quiroga', 'sin:lucio', '!solo'], text: 'No es una carga. Es una baliza. Los está llamando.' },
      { who: ['noemi', 'robles', 'ibarra', 'clara', 'greta', 'maidana', 'dante', 'duarte', 'nico', 'vera', 'amparo'], si: ['gana:nadie', '!' + VERDAD, 'sin:quiroga', 'sin:lucio', '!solo'], otro: true, text: 'Para que nos sigan a nosotros, y no vayan a donde hay gente. Por eso no había ninguna colonia en el mapa.' },
      { who: ['ibarra', ...GENTE], si: ['solo', 'gana:nadie'], text: 'Bitácora. Es una baliza. Los llama. Nos siguen a nosotros para no ir a donde hay gente. Nadie nos lo dijo.' },
      { elige: 'destino', si: ['gana:nadie', '!con_manda'], titulo: '¿Qué se hace con la baliza?', nota: 'No queda nadie que dé la orden.',
        opciones: [
          { v: 'sigue', name: 'Mantenerla encendida', text: 'Seguir el rumbo. El enjambre no llega a los mundos habitados.', marca: true },
          { v: 'baja', name: 'Soltarla y bajar', text: 'Soltar la bóveda con la baliza encendida, y bajar al planeta antes de que se apague.' }
        ] },
      { who: ['ibarra', 'duarte', 'greta', 'maidana', 'robles', 'noemi', 'dante', 'clara', 'nico', 'amparo', 'vera', 'lucio'], si: ['dec:destino=sigue', '!solo', '!' + VERDAD], text: 'El capitán murió sin decirlo. Nosotros lo sabemos. Se queda encendida.' },
      { who: ['ibarra', 'duarte', 'greta', 'maidana', 'robles', 'noemi', 'dante', 'clara', 'nico', 'amparo', 'vera', 'lucio'], si: ['dec:destino=sigue', '!solo', VERDAD], text: '{manda} la habría mantenido encendida. Se queda encendida.' },
      { who: ['ibarra', 'duarte', 'greta', 'maidana', 'robles', 'noemi', 'dante', 'clara', 'nico', 'amparo', 'vera', 'lucio'], si: ['dec:destino=baja', '!solo'], text: 'Que la sigan a ella. Nosotros bajamos.' },
      { who: ['ibarra', ...GENTE], si: ['dec:destino=sigue', 'solo'], text: 'Se queda encendida. Y yo con ella.' },
      { who: ['ibarra', ...GENTE], si: ['dec:destino=baja', 'solo'], text: 'Que la sigan a ella. Yo bajo.' },
      { fx: 'telon', lugar: 'Puente', si: ['dec:destino=baja'] },
      { si: ['dec:destino=baja'], text: 'La bóveda se suelta cerrada, con la baliza encendida y los que entraron a rodearla. Afuera, el enjambre se abre en dos y la sigue.' },
      { si: ['dec:destino=baja'], text: 'Delante crece un planeta rojo y morado, con tormentas del tamaño de un continente.' },
      { si: ['gana:nadie', '!dec:destino=baja'], text: 'La luz late despacio, y los alcanza a todos.' }
    ]
  },

  cruces: {
    'maidana|nico': {
      verdad: cruce(['maidana', 'Vuelve atrás, chico. No quiero ser yo.'], ['nico', 'Entonces déjeme pasar.']),
      calla: cruce(['maidana', 'Baja la espada, chico.'], ['nico', 'Usted me enseñó a no bajarla.']) },
    'ibarra|quiroga': {
      verdad: cruce(['ibarra', 'Todavía puede venir con nosotros.', '!duelo'], ['ibarra', 'Todavía puede venir conmigo.', 'duelo'], ['quiroga', 'Y usted todavía puede entenderlo.']),
      calla: cruce(['ibarra', 'Dígame una palabra, una sola, y termina aquí.'], ['quiroga', 'No puedo.']) },
    'greta|nico': {
      verdad: cruce(['greta', 'Te enseñé a soldar. No te enseñé esto.'], ['nico', 'También me enseñó a no quedarme mirando.']),
      calla: cruce(['greta', 'Sal del medio, Nico. No te lo digo dos veces.'], ['nico', 'Siempre me lo dice tres.']) },
    'dante|robles': {
      verdad: cruce(['dante', 'Teniente, déjeme sacar a Nico de aquí.'], ['robles', 'No puedo, soldado. Ojalá pudiera.']),
      calla: cruce(['robles', 'Soldado. Es una orden.'], ['dante', 'Hoy no, teniente.']) },
    'amparo|noemi': {
      verdad: cruce(['noemi', 'La encendiste sin saber qué era. Ahora lo sabes. Suéltala.'], ['amparo', 'Ahora que lo sé es cuando no puedo.']),
      calla: cruce(['noemi', 'Si te lastimo, después te coso yo.'], ['amparo', 'No sé si eso me tranquiliza.']) },
    'noemi|quiroga': {
      verdad: cruce(['noemi', 'Los tengo a todos anotados, capitán. Uno por uno.'], ['quiroga', 'Yo también.']),
      calla: cruce(['noemi', 'Curé a todos los que me trajo. Nunca pregunté por qué llegaban así.'], ['quiroga', 'Se lo agradecí siempre.'], ['noemi', 'Hoy pregunto.']) },
    'maidana|quiroga': {
      verdad: cruce(['maidana', 'La tenía en el bolsillo, señor.'], ['quiroga', 'Sí.'], ['maidana', 'Defiéndase.']),
      calla: cruce(['maidana', 'No me haga hacer esto, señor.'], ['quiroga', 'Haga lo que tenga que hacer, Maidana.']) },
    'ibarra|maidana': {
      verdad: cruce(['ibarra', 'Usted sabe cómo termina esto.'], ['maidana', 'Siempre lo supe. Por eso me quedo.']),
      calla: cruce(['ibarra', 'Ni siquiera sabe qué está cuidando.'], ['maidana', 'Sé a quién.']) },
    'ibarra|lucio': {
      verdad: cruce(['ibarra', 'Ya lo sabía cuando me dijo que yo tenía razón.'], ['lucio', 'La tenía. Y trabajaba mejor creyendo que yo estaba de su lado.']),
      calla: cruce(['ibarra', 'Me dijo que yo tenía razón en preguntar.'], ['lucio', 'La tiene. Nunca le dije que le conviniera.']) },
    'lucio|nico': {
      verdad: cruce(['lucio', 'Me dijiste que tenías miedo de morirte sin haber hecho nada. Vas por buen camino.'], ['nico', 'Eso se lo conté a usted solo.'], ['lucio', 'Por eso lo sé.']),
      calla: cruce(['lucio', 'Me dijiste que tenías miedo de morirte sin haber hecho nada. Vas por buen camino.'], ['nico', 'Eso se lo conté a usted solo.'], ['lucio', 'Por eso lo sé.']) },
    'dante|lucio': {
      verdad: cruce(['lucio', 'Te vas a cansar antes que yo. Y cuando te canses, Nico se queda solo.', '!murio:nico'], ['lucio', 'A Nico tampoco llegaste a tiempo.', 'murio:nico'], ['dante', 'No vuelva a decir su nombre.']),
      calla: cruce(['lucio', 'Te vas a cansar antes que yo. Y cuando te canses, Nico se queda solo.', '!murio:nico'], ['lucio', 'A Nico tampoco llegaste a tiempo.', 'murio:nico'], ['dante', 'No vuelva a decir su nombre.']) },
    'greta|lucio': {
      verdad: cruce(['lucio', 'Siempre va con los más. Por eso nadie le pregunta qué piensa.'], ['greta', 'Me preguntan cuando algo se rompe. Como ahora.']),
      calla: cruce(['lucio', 'Siempre va con los más. Por eso nadie le pregunta qué piensa.'], ['greta', 'Me preguntan cuando algo se rompe. Como ahora.']) },
    'lucio|noemi': {
      verdad: cruce(['lucio', 'Se le murieron en las manos, doctora. Eso no lo hizo una baliza.'], ['noemi', 'No. Lo hizo gente que saca cuentas como usted.']),
      calla: cruce(['lucio', 'Se le murieron en las manos, doctora. Eso no lo hizo una puerta cerrada.'], ['noemi', 'No. Lo hizo gente que calla como usted.']) },
    'clara|lucio': {
      verdad: cruce(['clara', 'Me mintió.'], ['lucio', 'Te dejé hablar. Lo demás lo pusiste tú.']),
      calla: cruce(['clara', 'Usted sabe qué hay ahí adentro.'], ['lucio', 'Y tú sabes que no te lo voy a decir. Ahorremos tiempo.']) },
    'duarte|lucio': {
      verdad: cruce(['lucio', 'Firmó que no me había visto. Le pagaron por eso.'], ['duarte', 'Me pagaron mal. Y lo vi.']),
      calla: cruce(['lucio', 'Firmó que no me había visto. Le pagaron por eso.'], ['duarte', 'Me pagaron mal. Y lo vi.']) },
    'lucio|maidana': {
      verdad: cruce(['lucio', 'Con esa tarjeta en la mano, usted habría hecho lo mismo.'], ['maidana', 'No. Esa es toda la diferencia.']),
      calla: cruce(['lucio', 'Tantos años obedeciendo, y se cansa justo hoy.'], ['maidana', 'Hoy.']) },
    'lucio|quiroga': {
      verdad: cruce(['quiroga', 'Usted firmó lo mismo que yo.'], ['lucio', 'Firmé que se cumpliera. Así ya no se cumple.']),
      calla: cruce(['quiroga', 'Usted firmó lo mismo que yo.'], ['lucio', 'Firmé que se cumpliera. Así ya no se cumple.']) },
    'lucio|robles': {
      verdad: cruce(['lucio', 'Ya perdió a su soldado, teniente. Ahora pierde el rango.'], ['robles', 'El rango se lo regalo.']),
      calla: cruce(['lucio', 'Un teniente que desobedece es un hombre con un fusil, nada más.'], ['robles', 'Alcanza con eso.']) },
    'amparo|lucio': {
      verdad: cruce(['lucio', 'La encendiste tú, y ahora la dejas sola.'], ['amparo', 'Alguien tiene que quedar vivo para contarlo.']),
      calla: cruce(['lucio', 'Lo que encendiste nos está matando a todos. Te conviene no saber cómo.'], ['amparo', '¿Qué? ¿Qué dijo?']) },
    'clara|quiroga': {
      verdad: cruce(['clara', 'Bastaba con preguntar.'], ['quiroga', '¿Y si decían que no?'], ['clara', 'Entonces ya tenía su respuesta.']),
      calla: cruce(['clara', 'Nunca me contestó. Ni una sola vez.'], ['quiroga', 'Le contesté. No le gustó la respuesta.']) },
    'duarte|quiroga': {
      verdad: cruce(['duarte', 'Me hizo sellar una puerta sin decirme qué cerraba.'], ['quiroga', 'Y la selló bien.']),
      calla: cruce(['duarte', 'Deme la tarjeta, capitán. La llave ya la tengo.'], ['quiroga', 'Venga a buscarla.']) },
    'greta|quiroga': {
      verdad: cruce(['greta', 'Le mantuve la nave volando por una mentira.'], ['quiroga', 'La mantuvo volando. Eso no fue mentira.']),
      calla: cruce(['greta', 'La próxima grieta la suelda usted.'], ['quiroga', 'Voy a tener que aprender.']) },
    'nico|quiroga': {
      verdad: cruce(['nico', 'Usted me dijo que íbamos a llegar.'], ['quiroga', 'Necesitaba que lo creyeras.']),
      calla: cruce(['nico', 'Yo quería creerle.'], ['quiroga', 'Todavía puedes.']) },
    'dante|quiroga': {
      verdad: cruce(['dante', 'No meta a Nico en esto.'], ['quiroga', 'Está en esto desde que subió.']),
      calla: cruce(['dante', 'Si a Nico le pasa algo por esa puerta…', '!murio:nico'], ['quiroga', 'Por eso está cerrada.', '!murio:nico'], ['dante', 'Nico murió por esa puerta. Dígame qué hay detrás.', 'murio:nico'], ['quiroga', 'No, Dante.', 'murio:nico']) },
    'quiroga|robles': {
      verdad: cruce(['robles', 'Dante murió creyendo que íbamos a una colonia.'], ['quiroga', 'Murió cuidando a los suyos. Eso era cierto.']),
      calla: cruce(['robles', 'Con todo respeto, señor.'], ['quiroga', 'Con todo respeto, teniente.']) },
    'amparo|quiroga': {
      verdad: cruce(['amparo', 'Me dejó encenderla sin decirme qué era.'], ['quiroga', 'Si te lo hubiera dicho, no la habrías encendido.']),
      calla: cruce(['amparo', 'Dígame qué encendí. Por favor.'], ['quiroga', 'Algo que no se puede apagar.']) },
    'quiroga|vera': {
      verdad: cruce(['vera', 'Me habló de una tierra donde plantar.'], ['quiroga', 'Era lo que más me costaba decir.']),
      calla: cruce(['vera', 'Dejé el árbol por usted. ¿Por qué lo dejé?'], ['quiroga', 'Ojalá pudiera contestarle.']) },
    'ibarra|noemi': {
      verdad: cruce(['ibarra', 'Usted cura gente. Ahí abajo va a hacer falta.'], ['noemi', 'Y en todos los otros mundos también.']),
      calla: cruce(['ibarra', 'Apártese, doctora. No quiero hacerlo.'], ['noemi', 'Yo tampoco. Y aquí estamos.']) },
    'ibarra|robles': {
      verdad: cruce(['ibarra', 'Ya sirvió bastante, teniente. Puede parar.'], ['robles', 'Nadie me lo ordenó.']),
      calla: cruce(['ibarra', 'Obedece a un hombre que no le dice qué obedece.'], ['robles', 'Eso es obedecer.']) },
    'ibarra|nico': {
      verdad: cruce(['ibarra', 'Dante no querría verte morir aquí.'], ['nico', 'Dante no quiere nada. Dante está muerto.']),
      calla: cruce(['ibarra', 'No tienes que demostrarle nada a nadie, Nico.'], ['nico', 'Usted tampoco, señor.']) },
    'dante|ibarra': {
      verdad: cruce(['ibarra', 'Nico no vuelve porque te quedes.'], ['dante', 'Tampoco vuelve porque me vaya.']),
      calla: cruce(['ibarra', 'En unos días Nico podría estar en tierra firme.', '!murio:nico'], ['dante', 'Está vivo. Con eso me alcanza.', '!murio:nico'], ['ibarra', 'Ya perdiste a Nico por esto. ¿Y no quieres saber qué es?', 'murio:nico'], ['dante', 'No. No quiero.', 'murio:nico']) },
    'clara|ibarra': {
      verdad: cruce(['ibarra', 'Te conté lo que decían esos papeles. Creí que ibas a venir.'], ['clara', 'Los entendí mejor que usted.']),
      calla: cruce(['ibarra', 'Nadie quería la verdad más que tú.'], ['clara', 'La sigo queriendo. Así no.']) },
    'greta|ibarra': {
      verdad: cruce(['ibarra', 'Abajo voy a necesitar a alguien que entienda de motores.'], ['greta', 'Aquí también.']),
      calla: cruce(['ibarra', 'Ayúdeme a abrirla.'], ['greta', 'Esa puerta está mejor hecha que la nave. Por algo será.']) },
    'duarte|ibarra': {
      verdad: cruce(['ibarra', 'Usted firmó para cargar bultos, no para morirse con ellos.'], ['duarte', 'Le debo algo a alguien que ya no está.']),
      calla: cruce(['ibarra', 'Deme la llave, Duarte.'], ['duarte', 'Pídamela por las buenas.'], ['ibarra', 'Se la estoy pidiendo por las buenas.']) },
    'amparo|ibarra': {
      verdad: cruce(['ibarra', 'No tienes que cargar con eso.'], ['amparo', 'La encendí yo. ¿Quién va a cargar, si no?']),
      calla: cruce(['ibarra', 'Tú también quieres saber qué encendiste.'], ['amparo', 'Me da más miedo saberlo.']) },
    'ibarra|vera': {
      verdad: cruce(['ibarra', 'Ahí abajo hay tierra, Vera.'], ['vera', 'Ya lo sé. No me lo diga otra vez.']),
      calla: cruce(['ibarra', 'Vera, esto no es lo suyo.'], ['vera', 'Era de Clara. Ahora es lo mío.']) },
    'maidana|robles': {
      verdad: cruce(['maidana', 'Nunca pensé que lo iba a tener enfrente, teniente.'], ['robles', 'Yo sí. Esperaba equivocarme.']),
      calla: cruce(['maidana', 'Nunca pensé que lo iba a tener enfrente, teniente.'], ['robles', 'Yo sí. Esperaba equivocarme.']) },
    'dante|maidana': {
      verdad: cruce(['dante', 'Apártese. No es con usted.'], ['maidana', 'Lo que pase por esta puerta es conmigo.']),
      calla: cruce(['dante', 'Apártese. No es con usted.'], ['maidana', 'Hoy es con todos.']) },
    'nico|noemi': {
      verdad: cruce(['noemi', 'No me obligues a curarte dos veces.'], ['nico', 'Cúreme una, y déjeme pasar.']),
      calla: cruce(['noemi', 'No me obligues a curarte dos veces.'], ['nico', 'Cúreme una, y déjeme pasar.']) },
    'amparo|duarte': {
      verdad: cruce(['duarte', 'Dormimos al lado de esa cosa todo el viaje, usted y yo.'], ['amparo', 'Y ninguno de los dos sabía al lado de qué.']),
      calla: cruce(['duarte', 'Dormimos al lado de esa puerta todo el viaje, usted y yo.'], ['amparo', 'Yo todavía sueño con ella.']) }
  },

  gritos: {
    quiroga: { verdad: 'No quiero que caiga nadie más.', calla: 'No voy a repetirlo.' },
    ibarra: { verdad: 'Bajamos todos. Hasta los que no quieren.', calla: 'Solo quiero ver qué hay detrás de esa puerta.' },
    maidana: { verdad: 'No es nada personal.', calla: 'Ojalá esto fuera contra ellos.' },
    robles: { verdad: 'Rendirse no es una vergüenza.', calla: 'Última advertencia.' },
    noemi: { verdad: 'Esto también lo voy a tener que coser yo.', calla: 'A mí me enseñaron a deshacer esto, no a hacerlo.' },
    greta: { verdad: 'Esta nave ya no aguanta ni que le griten.', calla: 'Esto no lo arregla ninguna soldadura.' },
    nico: { verdad: 'Yo no quería que fuera así.', calla: 'Alguien me va a tener que explicar todo esto.' },
    dante: { verdad: 'No me hagan elegir otra vez.', calla: 'Solo quiero que termine.' },
    amparo: { verdad: 'Cuidado. Esto explota.', calla: 'Cuidado. Esto explota.' },
    clara: { verdad: 'Ayer comíamos en la misma mesa.', calla: 'Nadie contesta nada, y ahora esto.' },
    duarte: { verdad: 'Toda la vida cargando bultos. Esto pesa más.', calla: 'Yo solo tenía que cuidar una llave.' },
    lucio: { verdad: 'No gaste fuerzas. Ya hice la cuenta.', calla: 'Todos tienen un precio. Lo anoté el primer día.' },
    vera: { verdad: 'Yo planto cosas. No sé qué hago aquí.', calla: 'Yo planto cosas. No sé qué hago aquí.' }
  },
  ...map
};
