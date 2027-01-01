// Campaña de la nave, capítulo 8: Peso muerto. El mapa (casillas, salas, palancas, boca, fardos y
// unidades) está en peso.map.js. La tripulación habla en español neutro.
//
// kind: 'peso' elige las reglas del capítulo (ver «la nave: peso muerto» en
// godot/src/core/game.gd): uno de los gigantes muerde la popa, y cada tres turnos avanza. Para zafar
// hay que soltar cuatro de las seis salas, con lo que tengan adentro.
//
// Las escenas se escriben como en nave2.js y casco.js (contra, preso, prueba, cambio, mayoria…
// valen igual), con esto de más:
//   who   '@sello' es de quien resultó la herramienta; '@halla', quien la encontró.
//   si    suelta:id        esa sala ya se soltó; mordida:id, se la llevó la boca
//         falta:id         ya no está, por lo que sea
//         sello            se encontró la herramienta; sello:id, y es de esa persona
//         como:cual        por qué es de ella: desconfia (es quien menos confía en el capitán),
//                          muerto (ya murió) o apenas (todos confían: es quien menos)
//         halla:id         quién la encontró; halla:sello, su propio dueño
//         salvo:tipo       se sacó algo de ese tipo (repuestos, botiquin, comida, recuerdos)
//         perdido:como     a quien se acaba de perder se lo llevó la sala, o la boca
//         perdido:id       y es esa persona
//         bodega_perdida   la cubierta de la bodega ya estaba sellada (se perdió en el casco)
//   En el texto: {contra}, {sello}, {halla}, {cambio}, {cayeron}, {perdido} (a quién se acaba de
//   perder), {mordida} (la sala que se acaba de morder).
//
// Escenas: intro; helados, cuando suben los que quedaron congelados abajo; primera, con la primera
// sala que se suelta; mordida, con la primera que se lleva la boca; sello, al encontrar la
// herramienta entre las cosas del dormitorio; perdido, la primera vez que alguien se va con una sala
// o con la boca; final.

import map from './peso.map.js';

const GENTE = ['noemi', 'greta', 'maidana', 'robles', 'dante', 'clara', 'nico', 'amparo', 'duarte', 'vera'];      // sin el capitán, Ibarra ni Lucio
const TODOS = ['greta', 'nico', 'duarte', 'robles', 'clara', 'noemi', 'maidana', 'dante', 'amparo', 'vera', 'lucio', 'ibarra', 'quiroga'];
const MANDA = ['quiroga', 'ibarra', 'lucio', 'robles', 'maidana', 'noemi', 'greta', 'dante', 'duarte', 'clara', 'nico', 'amparo', 'vera'];

export const peso = {
  id: 'peso',
  number: 8,
  campaign: 'Cimbel',
  title: 'Peso muerto',
  place: 'Nave',
  kind: 'peso',
  // quien está preso sale con los demás: hacen falta manos
  prisoners: true,
  // mientras no tenga que tomar el puesto de Clara, Vera habla desde el puente
  voices: { vera: { name: 'Vera', look: 'veraCasco' } },
  fallPerTurn: 0,
  npcNeeded: 0,
  script: {
    intro: [
      { fx: 'telon', lugar: 'Comedor' },
      { si: ['!solo'], text: 'Comedor. Es de mañana, o lo que esta nave llama mañana.' },

      // la comida, antes de que nadie pueda seguir comiendo
      { who: ['vera', ...GENTE], si: ['!solo', 'despensa_min:1'], text: 'La despensa: {despensa}. Siéntense. Hoy se come en la mesa.' },
      { who: ['vera', ...GENTE], si: ['!solo', '!despensa_min:1'], text: 'No queda nada en la despensa. Hay agua caliente. Siéntense igual.' },
      { elige: 'racion', titulo: '¿Cuánta comida se reparte?', nota: 'Quedan en la despensa: {despensa}. No se produce más.', si: ['despensa_min:1'],
        opciones: [
          { v: 'entera', name: 'Ración entera', si: ['despensa_min:2'], text: 'Gasta dos cajas. Todos juegan este capítulo con 3 más de vida.' },
          { v: 'media', name: 'Media ración', text: 'Gasta una caja. Todos empiezan con su vida de siempre.', marca: true },
          { v: 'ayuno', name: 'Nada', text: 'No gasta. Todos empiezan con 4 menos de vida, y pierden un punto de lealtad al capitán.' }
        ] },

      // quien se queda solo no tiene con quién sentarse
      { who: 'quiroga', si: ['solo'], text: 'Bitácora. Puse un plato. Prometí contestar unas preguntas en esta mesa, y ya no queda nadie que las haga.' },
      { who: 'ibarra', si: ['solo'], text: 'Bitácora. Trece sillas. Hoy pongo el rumbo a ese planeta. No hace falta votarlo.' },
      { who: 'lucio', si: ['solo'], text: 'Bitácora. Me despertaron para reemplazar a un capitán. No me dijeron que también a la tripulación.' },
      { who: GENTE, si: ['solo'], text: 'Bitácora. Me siento siempre en la misma silla. No sé por qué, si están todas libres.' },

      // el sello: la pregunta de la noche anterior sigue sobre la mesa
      { who: 'duarte', si: ['!solo'], text: 'Buenos días. Supongo que nadie se acordó durante la noche de haber cortado mi sello.' },
      { si: ['con:duarte', '!solo'], text: 'Nadie levanta la vista del plato.' },

      // lo que el capitán prometió en el casco (o lo que no quiso prometer)
      { si: ['preso:ibarra', 'con:quiroga'], text: 'La silla de Ibarra está vacía. Ibarra está dos cubiertas más abajo, y todos miran la silla.' },
      { who: '@contra', si: ['contra', '!preso:ibarra', 'dicho:planeta=despues'], text: 'Dio su palabra, capitán. «En la mesa, con todos sentados». Estamos sentados.' },
      { who: ['noemi', 'greta', 'clara', 'robles', 'dante'], si: ['contra', 'preso:ibarra', 'dicho:planeta=despues'], text: 'Dio su palabra, capitán. «En la mesa, con todos sentados». Falta uno, pero estamos sentados.' },
      { who: 'quiroga', si: ['contra', 'dicho:planeta=despues'], text: 'La di.' },
      { who: '@contra', si: ['contra', '!preso:ibarra', 'dicho:planeta=mision'], text: 'Dijo que hay gente que está viva porque vamos hacia ese punto. ¿Quiénes, capitán? Un nombre. Uno solo.' },
      { who: '@contra', si: ['contra', '!preso:ibarra', '!dicho:planeta=mision', '!dicho:planeta=despues'], text: 'Ese planeta sigue ahí, capitán. Ya no hay una grieta ni una guardia de por medio. Hablemos.' },
      { who: 'quiroga', si: ['contra', '!preso:ibarra', '!dicho:planeta=mision', '!dicho:planeta=despues'], text: 'El rumbo no cambia.' },
      { who: '@contra', si: ['contra', '!preso:ibarra', '!dicho:planeta=mision', '!dicho:planeta=despues'], text: 'No le pregunté por el rumbo. Le pregunté por qué.' },
      { who: ['greta', 'noemi', 'clara', 'dante'], si: ['contra', 'preso:ibarra', '!dicho:planeta=despues'], text: 'Lo que preguntaba Ibarra lo preguntamos todos, capitán. ¿Por qué no podemos ir a ese planeta?' },
      { si: ['contra'], text: 'El capitán apoya las dos manos en la mesa. Todos dejan de comer. Va a contestar.' },

      // sin capitán: el rumbo, o el sobre
      { who: 'ibarra', si: ['!con_capitan', '!solo'], text: 'Hoy fijo el rumbo a ese planeta. Si alguien tiene algo que decir, que sea ahora.' },
      { who: 'lucio', si: ['!con_capitan', '!solo'], text: 'Antes, el sobre. Dije que lo abría en esta mesa.' },
      { si: ['!con_capitan', 'con:lucio', '!solo'], text: 'Lucio pone el sobre al lado del plato. Lo miran todos. Él también.' },
      { who: GENTE, si: ['!con_capitan', 'sin:ibarra', 'sin:lucio', '!solo'], text: 'Alguien tiene que fijar un rumbo. ¿Quién sabe hacerlo?' },

      { fx: 'sacudon', text: 'La nave se frena de golpe. Los platos siguen de largo.' },
      { text: 'Después, un ruido que viene de popa. Metal que se dobla despacio.' },
      { who: ['nico', 'vera', 'amparo', 'clara', 'dante', 'noemi'], si: ['!solo'], text: '¿Chocamos?' },
      { who: ['maidana', 'robles', 'duarte', 'dante', 'noemi', 'greta', 'lucio', 'ibarra'], si: ['!solo'], otro: true, text: 'No hay nada con qué chocar.' },
      { who: ['greta', 'nico', 'clara', 'duarte', 'robles', 'maidana', 'noemi', 'dante', 'amparo', 'vera', 'lucio', 'ibarra', 'quiroga'], text: 'El motor está al máximo y perdemos velocidad. Algo nos tiene agarrados.' },
      { text: 'La cámara de popa no muestra el espacio. Muestra dientes.' },
      { who: ['clara', 'dante', 'robles', 'noemi', 'maidana', 'nico', 'vera', 'amparo', 'duarte', 'greta', 'lucio', 'ibarra', 'quiroga'], text: 'Es uno de los grandes. De los que se veían desde el casco. Tiene la popa entera en la boca.' },
      { who: ['robles', 'maidana', 'clara', 'dante', 'noemi', 'vera', 'ibarra', 'greta', 'nico', 'lucio', 'duarte', 'amparo', 'quiroga'], text: 'Y los demás vienen detrás. A esta velocidad nos alcanzan hoy.' },

      // qué se puede hacer
      { who: ['greta', 'nico', 'clara', 'robles', 'maidana', 'noemi', 'dante', 'amparo', 'vera', 'lucio', 'ibarra', 'quiroga', 'duarte'], text: 'Al motor no se le puede pedir más. Hay que pesar menos.' },
      { who: ['duarte', 'greta', 'robles', 'nico', 'maidana', 'ibarra', 'quiroga', 'lucio', 'clara', 'dante', 'noemi', 'amparo', 'vera'], text: 'Esta nave se armó por partes. Cada sala cuelga del pasillo con su propio acople. Se pueden soltar. Con cuatro de las seis, alcanza.' },
      { who: ['duarte', 'greta', 'robles', 'nico', 'maidana', 'ibarra', 'quiroga', 'lucio', 'clara', 'dante', 'noemi', 'amparo', 'vera'], text: 'Cada una tiene dos palancas: una en el pasillo, al lado de la puerta, y otra adentro, al fondo. Hay que bajar las dos. Quien baje la de adentro tiene dos turnos para salir, o se va con la sala.' },
      { who: ['greta', 'nico', 'duarte', 'clara', 'robles', 'maidana', 'noemi', 'dante', 'amparo', 'vera', 'lucio', 'ibarra', 'quiroga'], text: 'Una por vez. Con dos sueltas a la vez, el pasillo se quiebra. Y la que muerda él no cuenta: la tiene agarrada, y sigue pesando.' },
      { who: 'noemi', si: ['!solo'], text: 'Una de las seis es la enfermería.' },
      { who: 'vera', si: ['!solo'], text: 'Otra es la despensa.' },
      { who: ['clara', 'nico', 'dante', 'amparo', 'maidana'], si: ['!solo'], text: 'Y el dormitorio. Lo que tenemos está ahí.' },
      { who: ['maidana', 'dante', 'robles', 'greta', 'nico', 'noemi', 'duarte'], si: ['!solo'], otro: true, text: 'Y esta mesa.' },
      { who: 'quiroga', si: ['preso:ibarra'], text: 'Que alguien abra el calabozo. Hoy hacen falta todos.' },
      { who: 'ibarra', si: ['preso:ibarra', 'con:quiroga'], text: 'Cada vez que la nave se rompe me dejan salir, capitán. Voy a empezar a desearlo.' },
      { who: MANDA, si: ['!solo'], text: 'Lo que puedan sacar en brazos, lo sacan. Lo demás son cosas.' },

      { fx: 'mapa', text: 'El pasillo central. Hacia popa, las luces se apagan una por una.' },
      { who: ['dante', 'maidana', 'nico', 'robles', 'clara', 'noemi', 'greta', 'duarte', 'amparo', 'vera', 'ibarra', 'lucio', 'quiroga'], text: 'Está entrando enjambre por la popa. Salen de la boca.' },
      { who: ['greta', 'noemi', 'robles', 'duarte', 'clara', 'maidana', 'vera', 'nico', 'amparo', 'dante', 'lucio', 'ibarra', 'quiroga'], text: 'Cada vez que muerde, avanza. Cuando el suelo se oscurezca, hay que salir de ahí.' }
    ],

    // Lo que en el capítulo anterior quedó congelado en la cubierta de carga.
    helados: [
      { text: 'Algo se arrastra en la cubierta de carga. Deja un rastro de agua.' },
      { who: ['dante', 'nico', 'vera', 'maidana', 'clara', 'noemi', 'robles', 'amparo', 'greta', 'duarte', 'lucio', 'ibarra', 'quiroga'], text: 'Son los de abajo. Los que dejamos en el hielo. Se están descongelando.' },
      { who: ['greta', 'duarte', 'robles', 'maidana', 'noemi', 'clara', 'nico', 'dante', 'vera', 'amparo', 'lucio', 'ibarra', 'quiroga'], text: 'Suben por la cubierta de carga. Si esa sala se va, no sube ninguno más.' }
    ],

    // La primera sala que se suelta, y la cuenta que nadie había querido hacer.
    primera: [
      { text: 'La sala se suelta con un crujido largo. Por la ventanilla de la puerta se la ve alejarse, entera, con las luces encendidas.' },
      { who: 'greta', text: 'Una. Faltan tres… Un momento. Hice la cuenta con todo lo que llevamos. La bodega pesa más que las seis salas juntas.' },
      { who: 'duarte', si: ['sin:greta'], text: 'Una. Faltan tres. Y hay algo que nadie está diciendo. Esa bodega la cargué yo. Pesa más que las seis salas juntas.' },
      { who: ['nico', 'robles', 'clara', 'noemi', 'maidana', 'dante', 'amparo', 'vera', 'lucio', 'ibarra'], si: ['sin:greta', 'sin:duarte', '!solo'], text: 'Una. Faltan tres. Pero miren el tablero: la bodega pesa más que las seis salas juntas.' },
      { who: ['duarte', 'nico', 'robles', 'noemi', 'clara', 'maidana', 'dante', 'vera', 'amparo', 'ibarra'], si: ['!solo'], otro: true, text: 'También tiene acople. Se maneja desde el puente. Si se suelta la bodega, no hace falta soltar nada más.' },

      // con el capitán vivo: la prohíbe, y no dice por qué
      { who: '@contra', si: ['contra'], text: 'Entonces ya está. Suéltela, capitán.' },
      { who: 'quiroga', si: ['contra'], text: 'No.' },
      { who: '@contra', si: ['contra', 'bodega_perdida'], text: 'La dimos por perdida hace días. Está llena de ellos. ¿Qué estamos cuidando?' },
      { who: '@contra', si: ['contra', '!bodega_perdida', 'dicho:carga=confiesa'], text: 'Un solo bulto, dijo. Que no se puede apagar. No dijo que tampoco se puede soltar.' },
      { who: '@contra', si: ['contra', '!bodega_perdida', 'dicho:carga=niega'], text: 'Suministros, dijo. ¿Vamos a tirar la enfermería para salvar unos suministros?' },
      { si: ['contra'], text: 'Nadie más habla. Se oye el metal, que sigue cediendo.' },
      { elige: 'bodega', si: ['contra'], titulo: '¿Qué contesta el capitán?', nota: 'La bodega no se suelta. Lo que se elige es cómo decirlo.',
        opciones: [
          { v: 'orden', name: 'Es una orden', text: 'La bodega no se suelta, y no se discute.' },
          { v: 'mentira', name: 'La nave se parte', text: 'Decir que la bodega sostiene toda la estructura. No es cierto, y quien entienda de naves lo va a notar.' },
          { v: 'admite', name: 'No puedo decir por qué', text: 'Admitir que hay un motivo, y que no lo puede contar.', marca: true }
        ] },
      { who: 'quiroga', si: ['contra', 'dec:bodega=orden'], text: 'La bodega no se suelta. Es una orden. Quien toque ese acople responde ante mí.' },
      { who: ['maidana', 'robles', 'lucio'], si: ['contra', 'dec:bodega=orden'], text: 'Ya lo oyeron. A las palancas.' },
      { who: ['noemi', 'greta', 'clara', 'duarte'], si: ['contra', 'dec:bodega=orden'], otro: true, text: 'Cuatro salas a cambio de una puerta cerrada. Quería oírlo en voz alta.' },
      { who: 'quiroga', si: ['contra', 'dec:bodega=mentira'], text: 'No se puede. Todo el casco cuelga de la bodega. Si se suelta, la nave se parte al medio.' },
      { who: ['nico', 'dante', 'maidana'], si: ['contra', 'dec:bodega=mentira'], text: 'Entonces, las salas. Vamos.' },
      { who: 'greta', si: ['contra', 'dec:bodega=mentira'], text: 'Yo soldé ese casco, capitán. De ahí no cuelga nada.' },
      { who: 'duarte', si: ['contra', 'dec:bodega=mentira', 'sin:greta'], text: 'Esa bodega entró con una grúa y se puede sacar con una grúa, capitán. No sostiene nada.' },
      { who: 'lucio', si: ['contra', 'dec:bodega=mentira'], text: 'Hace días que nadie duerme. Cualquiera se confunde. A las palancas.' },
      { who: 'quiroga', si: ['contra', 'dec:bodega=admite'], text: 'No. Hay un motivo, y no puedo decirlo. Sé cómo suena. Suelten las salas, y después piensen de mí lo que quieran.' },
      { who: ['noemi', 'clara', 'vera', 'nico', 'dante', 'amparo'], si: ['contra', 'dec:bodega=admite'], text: 'Por lo menos no nos miente.' },
      { who: ['maidana', 'robles'], si: ['contra', 'dec:bodega=admite'], text: 'No hacía falta dar explicaciones, capitán.' },
      { si: ['cambio:bodega'], text: '{cambio}' },
      { who: 'quiroga', si: ['solo'], text: 'Bitácora. Una. Faltan tres. La bodega pesa más que las seis juntas, y tiene su palanca en el puente. No la voy a tocar. Que conste que lo pensé.' },

      // sin el capitán, el sobre de su reemplazo
      { who: ['ibarra', ...GENTE], si: ['!con_capitan', 'con:lucio', '!solo'], text: 'Se suelta la bodega, entonces. Aquí ya no queda nadie que lo prohíba.' },
      { who: 'lucio', si: ['!con_capitan', '!solo'], text: 'Un momento.' },
      { si: ['!con_capitan', 'con:lucio'], text: 'Lucio rompe el sobre delante de todos y lee la hoja. Tarda demasiado para ser una sola hoja. La dobla en cuatro y se la guarda.' },
      { who: 'lucio', si: ['!con_capitan', '!solo'], text: 'La bodega no se suelta.' },
      { who: ['ibarra', 'noemi', 'greta', 'duarte', 'clara', 'nico', 'dante', 'robles', 'maidana', 'amparo', 'vera'], si: ['!con_capitan', 'con:lucio', '!solo'], text: '¿Qué dice ese papel?' },
      { who: 'lucio', si: ['!con_capitan', '!solo'], text: 'Que la bodega no se suelta.' },
      { who: 'lucio', si: ['solo'], text: 'Bitácora. Una. Faltan tres. La bodega pesa más que las seis juntas. No se suelta. Para saber eso no me hizo falta abrir ningún sobre.' },

      // ni el capitán ni Lucio: no hay quien lo prohíba, y tampoco hace falta
      { who: ['ibarra', ...GENTE], si: ['!con_capitan', 'sin:lucio', '!solo'], text: 'Suéltenla. Ahora.' },
      { si: ['!con_capitan', 'sin:lucio', '!solo'], text: 'Alguien baja la palanca de la bodega en el puente. No pasa nada. La baja otra vez.' },
      { who: ['greta', 'nico', 'duarte', 'clara', 'robles', 'noemi', 'maidana', 'dante', 'amparo', 'vera', 'ibarra'], si: ['!con_capitan', 'sin:lucio', '!solo'], text: 'No está roto. Está desconectado. Y el polvo que tiene encima es de antes de salir de puerto.' },
      { who: ['ibarra', 'noemi', 'duarte', 'clara', 'robles', 'maidana', 'dante', 'nico', 'amparo', 'vera', 'greta'], si: ['!con_capitan', 'sin:lucio', '!solo'], otro: true, text: 'Alguien sabía que un día íbamos a querer soltarla. Las salas, entonces.' },
      { who: ['ibarra', ...GENTE], si: ['solo'], text: 'Bitácora. Una. Faltan tres. La bodega pesa más que las seis juntas. Bajé su palanca y no pasó nada: la desconectaron antes de salir de puerto.' }
    ],

    mordida: [
      { text: '{mordida}: las paredes se doblan hacia adentro, y la sala desaparece.' },
      { who: ['greta', 'duarte', 'nico', 'robles', 'clara', 'maidana', 'noemi', 'dante', 'amparo', 'vera', 'lucio', 'ibarra', 'quiroga'], text: 'Esa no cuenta. La tiene entre los dientes, y sigue colgando de nosotros.' },
      { who: ['robles', 'noemi', 'maidana', 'clara', 'duarte', 'dante', 'greta', 'nico', 'vera', 'amparo', 'lucio', 'ibarra', 'quiroga'], text: 'Podemos perder una más. Con la tercera ya no quedan cuatro para soltar.' }
    ],

    // La sierra con que alguien cortó el sello de la bodega (ver el final de helada.js).
    sello: [
      { text: 'Entre las mantas cae una sierra de hilo, de las que se enrollan y entran en un puño. En los dientes quedó plomo. Es el plomo del sello de la bodega.' },
      { si: ['halla:sello'], text: '{sello} la tapa con la mano. Tarde.' },
      { who: '@halla', si: ['!halla:sello', 'como:muerto', '!solo'], text: 'Estaba en la litera de {sello}. Nadie había tocado sus cosas.' },
      { who: '@halla', si: ['!halla:sello', '!como:muerto', 'con:quiroga', '!halla:quiroga'], text: 'Capitán, por el canal privado. Encontré con qué cortaron el sello. Estaba entre las cosas de {sello}.' },
      { who: '@halla', si: ['!halla:sello', 'como:muerto', 'con:quiroga', '!halla:quiroga'], text: 'Es con lo que cortaron el sello, capitán. Se lo digo solo a usted.' },
      { si: ['halla:quiroga', '!solo'], text: 'El capitán reconoce la litera. Es la de {sello}.' },
      { who: 'quiroga', si: ['solo'], text: 'Bitácora. Encontré la sierra con que cortaron el sello. Era de {sello}. Ya no tengo nada que reprocharle.' },

      { elige: 'sello', si: ['con:quiroga', '!solo'], titulo: '¿Qué hace el capitán con lo que sabe?', nota: 'La sierra era de {sello}.',
        opciones: [
          { v: 'expone', name: 'Decirlo delante de todos', text: 'Que la tripulación sepa quién cortó el sello. Quien lo hizo no se lo va a perdonar, y a varios no les va a gustar.' },
          { v: 'calla', name: 'Guardársela', text: 'No decir nada. Quien lo hizo va a saber que el capitán lo sabe, y que calló.', si: ['!como:muerto'], marca: true },
          { v: 'calla', name: 'Guardársela', text: 'No decir nada. Ya no puede defenderse.', si: ['como:muerto'], marca: true }
        ] },
      { who: 'quiroga', si: ['dec:sello=expone', '!como:muerto'], text: 'A todos. El sello de la bodega lo cortó {sello}. Prefiero que lo sepan por mí.' },
      { who: 'quiroga', si: ['dec:sello=expone', 'como:muerto'], text: 'A todos. El sello de la bodega lo cortó {sello}. Ya no hay a quién preguntarle. Dejen de mirarse unos a otros.' },
      { who: 'noemi', si: ['dec:sello=expone', 'sello:noemi'], text: 'Sí. Quería saber por qué estoy cosiendo gente. Es una pregunta médica, capitán.' },
      { who: 'greta', si: ['dec:sello=expone', 'sello:greta'], text: 'El sello, sí. La puerta no pude. Está mejor hecha que el resto de la nave.' },
      { who: 'maidana', si: ['dec:sello=expone', 'sello:maidana'], text: 'Fui yo, señor. Es lo único que le oculté en todos estos años. No volví a dormir bien.' },
      { who: 'nico', si: ['dec:sello=expone', 'sello:nico'], text: 'Fui yo. Esperé semanas a que alguien preguntara. A mí no me preguntó nadie.' },
      { who: 'dante', si: ['dec:sello=expone', 'sello:dante'], text: 'Fui yo. Me despertaron para cuidar esa puerta. Quise saber qué cuidaba.' },
      { who: 'robles', si: ['dec:sello=expone', 'sello:robles'], text: 'Fui yo. Acepto lo que corresponda, señor. Y volvería a hacerlo.' },
      { who: 'clara', si: ['dec:sello=expone', 'sello:clara'], text: 'Fui yo. La radio no contesta y usted tampoco. Fui a preguntarle a la puerta.' },
      { who: 'vera', si: ['dec:sello=expone', 'sello:vera'], text: 'Fui yo. Perdí una sala entera por esa bodega. Quería verle la cara.' },
      { who: 'amparo', si: ['dec:sello=expone', 'sello:amparo'], text: 'Fui yo. Encendí algo ahí adentro y nadie me dice qué. ¿Usted podría dormir? Yo no podía dormir.' },
      { who: ['noemi', 'clara', 'vera', 'amparo', 'nico'], si: ['dec:sello=expone', 'como:muerto'], text: 'No hacía falta, capitán. No puede defenderse.' },
      { who: 'duarte', si: ['dec:sello=expone'], text: 'Gracias, capitán. Solo quería dejar de dormir con un ojo abierto.' },
      { si: ['dec:sello=calla', '!como:muerto'], text: 'El capitán enrolla la sierra, se la guarda y no dice nada. {sello} lo ve hacerlo.' },
      { si: ['dec:sello=calla', 'como:muerto'], text: 'El capitán enrolla la sierra, se la guarda y no dice nada.' },
      { who: 'duarte', si: ['dec:sello=calla', '!sello:duarte'], text: 'Usted ya sabe quién fue, capitán. Se le nota en lo rápido que dejó de buscar.' },
      { si: ['cambio:sello'], text: '{cambio}' },

      // sin capitán no hay a quién decírselo
      { who: '@halla', si: ['!con_capitan', '!halla:sello', '!como:muerto', '!solo'], text: 'Estaba entre las cosas de {sello}. Con esto cortaron el sello.' },
      { who: 'ibarra', si: ['!con_capitan', '!solo'], text: 'Todos nos hicimos la misma pregunta. {sello} fue a buscar la respuesta con una sierra.' },
      { who: 'duarte', si: ['!con_capitan', '!solo'], text: 'Entonces ya sé quién fue. Y la puerta sigue cerrada.' },
      { who: ['ibarra', 'lucio', ...GENTE], si: ['solo', '!como:muerto'], text: 'Bitácora. Esto es mío. El sello lo corté yo. Ya no queda nadie a quien le importe.' },
      { who: ['ibarra', 'lucio', ...GENTE], si: ['solo', 'como:muerto'], text: 'Bitácora. Era de {sello}. El sello lo cortó {sello}, y nunca lo dijo.' }
    ],

    // La primera vez que alguien se va con una sala, o con la boca.
    perdido: [
      { si: ['perdido:sala'], text: 'La sala se aleja con {perdido} adentro. Por la radio se oye respirar, cada vez más lejos.' },
      { si: ['perdido:boca'], text: 'La boca se cierra sobre {perdido}. No se oye nada.' },
      { who: 'nico', si: ['perdido:dante'], text: '¡Dante! ¡Dante, contesta! ¡Dante!' },
      { who: 'dante', si: ['perdido:nico'], text: 'Nico. No. Nico, contéstame.' },
      { who: ['noemi', 'clara', 'vera', 'amparo', 'greta', 'duarte', 'robles', 'nico', 'dante', 'maidana'], si: ['!perdido:nico', '!perdido:dante'], text: 'No hubo tiempo.' },
      { who: MANDA, otro: true, text: 'Sigan. Todavía nos tiene agarrados.' }
    ],

    final: [
      { fx: 'salto', text: 'La cuarta sala se va, y la nave salta hacia adelante como si la hubieran empujado.' },
      { text: 'El gigante queda atrás, cada vez más chico, con la popa en la boca.' },
      { fx: 'telon', lugar: 'Comedor', si: ['!falta:comedor'] },
      { fx: 'telon', lugar: 'Puente', si: ['falta:comedor'] },
      { si: ['!falta:comedor', '!solo'], text: 'El comedor sigue en su sitio. Hay platos en el suelo. Se sientan sin levantarlos.' },
      { si: ['falta:comedor', '!solo'], text: 'Ya no hay mesa. Se sientan en el suelo del puente, con la espalda contra la pared.' },
      { who: ['noemi', 'robles', 'maidana', 'clara', 'duarte', 'greta', 'vera', 'dante', 'amparo', 'nico', 'lucio', 'ibarra', 'quiroga'], si: ['cayeron', '!solo'], text: '{cayeron}.' },
      { who: 'nico', si: ['con:maidana', 'falta:comedor', '!solo'], text: 'Nos sentábamos siempre en el mismo lugar. Me doy cuenta ahora.' },
      { who: 'greta', si: ['!solo'], text: 'El motor responde. Quedó media nave, pero responde.' },
      { who: ['duarte', 'robles', 'clara', 'dante', 'maidana'], si: ['sin:greta', '!solo'], text: 'Quedó media nave. Pero anda.' },

      // lo que se fue con las salas, y lo que se sacó en brazos
      { who: 'noemi', si: ['falta:enfermeria', '!salvo:botiquin'], text: 'No me quedó ni una venda. La próxima herida la coso con lo que encuentre.' },
      { who: 'noemi', si: ['falta:enfermeria', 'salvo:botiquin'], text: 'Tenía una enfermería. Ahora tengo lo que entró en dos brazos.' },
      { who: 'vera', si: ['falta:despensa', '!salvo:comida', '!solo'], text: 'No hay comida. No digo que quede poca.' },
      { who: 'vera', si: ['falta:despensa', 'salvo:comida', '!solo'], text: 'Algo de comida se salvó. Voy a tener que contar las porciones una por una.' },
      { who: ['clara', 'dante', 'noemi', 'robles', 'amparo'], si: ['falta:dormitorio', '!salvo:recuerdos', '!solo'], text: 'Tenía una foto debajo de la almohada. Nada, una foto.' },
      { who: ['nico', 'clara', 'dante', 'amparo', 'robles'], si: ['falta:dormitorio', 'salvo:recuerdos', '!solo'], text: 'Saqué del dormitorio lo que pude. No sé de quién es cada cosa. Vengan a buscar.' },
      { who: 'duarte', si: ['!sello', 'falta:dormitorio', '!solo'], text: 'Y quien cortó mi sello está de suerte. Si había algo en las literas, ya no está.' },

      // y la que no se soltó
      { si: ['con_capitan', 'con_contra'], text: '{contra} mira el plano de la nave en el tablero. Mira lo que falta. Se toma su tiempo.' },
      { who: '@contra', si: ['con_capitan', 'con_contra'], text: 'Cuatro salas, capitán. Cuatro, para no soltar una.' },
      { who: 'quiroga', si: ['con_capitan', 'con_contra', 'dec:bodega=admite'], text: 'Ya le dije que no puedo decirlo.' },
      { who: 'quiroga', si: ['con_capitan', 'con_contra', '!dec:bodega=admite'], text: 'Estamos vivos.' },
      { who: '@contra', si: ['con_capitan', 'con_contra', 'mayoria', '!falta:comedor'], text: 'Mañana hay que abrir esa bodega. Prefiero que la abra usted.' },
      { who: '@contra', si: ['con_capitan', 'con_contra', 'mayoria', 'falta:comedor'], text: 'Mañana se abre la bodega. Ojalá la abra usted.' },
      { who: '@contra', si: ['con_capitan', 'con_contra', '!mayoria'], text: 'Mañana se abre la bodega. No se lo estoy pidiendo.' },
      { si: ['con_capitan', 'con_contra', 'mayoria', '!despiertos_max:2'], text: 'Nadie más lo repite. Pero nadie dice que no.' },
      { si: ['con_capitan', 'con_contra', '!mayoria', '!contra_mayoria', '!despiertos_max:2'], text: 'Unos miran al capitán, otros a {contra}. Por ahora nadie se cambia de lugar.' },
      { si: ['con_capitan', 'con_contra', 'contra_mayoria', '!despiertos_max:2'], text: 'Uno por uno, se van levantando. Ninguno se queda del lado del capitán.' },

      // sin capitán, o sin nadie
      { who: 'ibarra', si: ['!con_capitan', '!solo'], text: 'Mañana se abre la bodega.' },
      { who: GENTE, si: ['!con_capitan', 'sin:ibarra', '!solo'], text: 'Mañana se abre esa bodega. La tendríamos que haber abierto hace mucho.' },
      { who: 'lucio', si: ['!con_capitan', '!solo'], text: 'No, mientras yo tenga este papel.' },
      { who: 'ibarra', si: ['!con_capitan', 'con:lucio'], text: 'Entonces mañana vamos a tener un problema, Lucio.' },
      { who: 'quiroga', si: ['solo'], text: 'Bitácora. Solté cuatro salas para no soltar una. Ya no queda nadie que me lo reproche.' },
      { who: 'lucio', si: ['solo'], text: 'Bitácora. La bodega sigue en su sitio. Yo también. Es lo que firmé.' },
      { who: ['ibarra', ...GENTE], si: ['solo'], text: 'Bitácora. Media nave, y la bodega entera. Mañana la abro. No queda nadie que me lo prohíba.' }
    ]
  },
  ...map
};
