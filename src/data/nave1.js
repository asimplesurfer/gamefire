// Campaña de la nave, capítulo 1: La sala de popa. El mapa (casillas, unidades y
// aberturas) está en nave1.map.js. Por ahora va casi sin escenas (primero el nivel): solo
// el aviso de la primera racha, en sus versiones. La tripulación habla en español neutro.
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
