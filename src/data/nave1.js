// Campaña de la nave, capítulo 1: La sala de popa. El mapa (casillas, unidades y
// aberturas) está en nave1.map.js. La tripulación habla en español neutro.
//
// Las escenas son dos: la entrada (el informe de los puestos en el puente: quiénes son, qué
// llevan, adónde van, y el golpe que lo corta) y el aviso de la primera racha, en sus
// versiones. Se escriben como en nave2.js. En la entrada están siempre los seis.
//
// kind: 'brecha' elige las reglas del capítulo (ver godot/src/core/game.gd): aberturas
// que hay que sellar, enjambre que entra por ellas, racha y retirada por las flechas.

import map from './nave1.map.js';

export const nave1 = {
  id: 'nave1',
  number: 1,
  campaign: 'Cimbel',
  title: 'La sala de popa',
  place: 'Popa de la Buena Fe',
  kind: 'brecha',
  fallPerTurn: 0,
  npcNeeded: 0,
  script: {
    // Antes del nivel. Es lo primero que se ve de la campaña. De acá salen varias cosas que
    // después pesan: el cuaderno de Noemí, donde está anotado cada dormido (cap. 2); las cuatro
    // veces que el enjambre tocó el casco (cap. 3); que nadie sabe qué hay en la bodega; y la
    // espada, que a Nico no se la dio nadie: la agarró (cap. 7).
    intro: [
      { fx: 'telon', lugar: 'Puente de mando' },
      { text: 'Una nave de carga cruza el vacío, sola, lejos de cualquier puerto. Adentro, seis personas de guardia. Casi todos los demás duermen en el hielo hasta que les toque el relevo.' },
      { who: 'quiroga', text: 'Bitácora del capitán. Faltan once semanas para la colonia. La bodega, sellada. La carga, intacta. Informe de los puestos.' },
      { who: 'ibarra', text: 'Segundo de a bordo. Rumbo firme, sin novedad a proa. A popa, lo de siempre.' },
      { who: 'greta', text: 'Ingeniería. El casco cruje, pero cruje entero.' },
      { who: 'noemi', cara: 'alegre', text: 'Enfermería vacía, que es como me gusta. Y los que duermen, duermen. Los tengo anotados en el cuaderno, uno por uno.' },
      { who: 'maidana', text: 'Artillería lista. Y aburrida. Que dure, capitán.' },
      { who: 'nico', text: 'Grumete. Limpié la sala de relevo. Mi hermano sigue dormido. Nunca lo vi tan callado.' },
      { who: 'quiroga', text: 'Anotado. Segundo: ¿qué es «lo de siempre»?' },
      { who: 'ibarra', text: 'El enjambre, capitán. Nos sigue desde hace semanas. Cuatro veces tocó el casco, y las cuatro se soltó.' },
      { who: 'nico', text: '¿Y qué quiere de nosotros?' },
      { who: 'maidana', text: 'Comer, grumete. Un enjambre no quiere otra cosa.' },
      { who: 'quiroga', text: 'Mientras siga afuera, no es asunto nuestro. Nuestro asunto es la bodega: suministros para una colonia. Se entregan cerrados y se entregan a tiempo. Esa es la orden.' },
      { text: 'Ibarra levanta la vista del tablero. Está por preguntar algo.' },
      { sound: 'alarma', text: 'No llega. Un golpe sacude la nave de punta a punta y se enciende la alarma.' },
      { who: 'ibarra', text: 'Cinco.' },
      { who: 'greta', text: 'Este no se suelta. Está abriendo el casco en la sala de popa. Tengo cuatro agujeros y la presión baja.' },
      { who: 'noemi', text: 'De popa a la sala de relevo hay un pasillo, capitán. Y ahí duerme gente.' },
      { who: 'quiroga', text: 'Nos están abordando. Cascos, y todos a popa. Greta sella las aberturas y el resto le cubre la espalda. De esa sala no pasan.' },
      { who: 'maidana', text: 'Dos abordajes llevo encima. Con este, tres.' },
      { who: 'nico', text: '¿Yo también voy, capitán?' },
      { who: 'quiroga', text: 'Usted también, grumete. Es una orden.' },
      { text: 'Nico descuelga la espada que adorna la pared del puente. Nadie le dice que la deje.' },
      { fx: 'mapa', text: 'La sala de popa. El aire silba hacia afuera por cuatro aberturas, y por las mismas aberturas entran ellos.' },
      { who: 'greta', text: 'Puedo soldarlas, una por una. La del fondo lleva más. Necesito tiempo, y que nadie me muerda.' },
      { who: 'maidana', text: 'Detrás de mí, entonces.' },
      { who: 'quiroga', text: 'Que nadie se separe. A sus puestos.' }
    ],

    // Al empezar el turno en que sopla la primera racha. Después se encienden los anclajes.
    // Hay una versión para cada caso, porque cualquiera puede haber caído antes: se dice la
    // primera que tenga a todas sus voces en la sala (ver _aviso_de_racha en main.gd). Si
    // "who" es una lista, habla el primero de la lista que siga en la sala.
    racha: [
      { who: 'greta', text: 'Capitán, la sala está perdiendo presión. En cuanto ceda, todo el aire saldrá de golpe por las aberturas.' },
      { who: 'quiroga', text: '¿Cuánto tiempo tenemos?' },
      { who: 'greta', text: 'Segundos. Los anclajes del piso sujetan las botas magnéticas. Fuera de ellos, la racha arrastra a cualquiera hacia el casco.' },
      { who: 'quiroga', text: 'Todos a los anclajes, ahora. Que nadie quede suelto: a quien la racha arrastre hasta una abertura, lo saca de la nave.' }
    ],
    // Sin Greta: otro tripulante da la alarma y el capitán saca la cuenta.
    rachaSinGreta: [
      { who: ['ibarra', 'maidana', 'noemi', 'nico'], text: 'Capitán, suena la alarma de presión. La sala está por ceder.' },
      { who: 'quiroga', text: 'Entonces quedan segundos. Cuando ceda, todo el aire saldrá de golpe por las aberturas.' },
      { who: ['ibarra', 'maidana', 'noemi', 'nico'], text: '¿Qué hacemos?' },
      { who: 'quiroga', text: 'Todos a los anclajes del piso, ahora: sujetan las botas magnéticas. Fuera de ellos, la racha arrastra hacia el casco, y a quien acerque a una abertura lo saca de la nave.' }
    ],
    // Sin el capitán: Greta avisa y otro da la orden.
    rachaSinCapitan: [
      { who: 'greta', text: 'La sala está perdiendo presión. En cuanto ceda, todo el aire saldrá de golpe por las aberturas.' },
      { who: ['ibarra', 'maidana', 'noemi', 'nico'], text: '¿Cuánto tiempo tenemos?' },
      { who: 'greta', text: 'Segundos. Los anclajes del piso sujetan las botas magnéticas. Fuera de ellos, la racha arrastra a cualquiera hacia el casco.' },
      { who: ['ibarra', 'maidana', 'noemi', 'nico'], text: 'Todos a los anclajes, ahora. Que nadie quede suelto: a quien la racha arrastre hasta una abertura, lo saca de la nave.' }
    ],
    // Sin ninguno de los dos, o con uno solo en la sala: lo dice quien quede.
    rachaSolo: [
      { who: ['quiroga', 'greta', 'ibarra', 'maidana', 'noemi', 'nico'], text: 'La alarma de presión. La sala está por ceder, y cuando ceda todo el aire saldrá de golpe por las aberturas.' },
      { who: ['quiroga', 'greta', 'ibarra', 'maidana', 'noemi', 'nico'], text: 'A los anclajes del piso: sujetan las botas magnéticas. Fuera de ellos, la racha arrastra hacia el casco, y a quien acerque a una abertura lo saca de la nave.' }
    ]
  },
  ...map
};
