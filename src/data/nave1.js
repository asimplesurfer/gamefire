// Campaña de la nave, capítulo 1: La sala de popa. El mapa (casillas, unidades y
// aberturas) está en nave1.map.js. Por ahora va casi sin escenas (primero el nivel): solo
// el aviso de la primera racha. La tripulación habla en español neutro.
//
// kind: 'brecha' elige las reglas del capítulo (ver godot/src/core/game.gd): aberturas
// que hay que sellar, enjambre que entra por ellas, racha y retirada por las flechas.

import map from './nave1.map.js';

export const nave1 = {
  id: 'nave1',
  number: 1,
  campaign: 'Buena Fe',
  title: 'La sala de popa',
  place: 'Popa de la Buena Fe',
  kind: 'brecha',
  fallPerTurn: 0,
  npcNeeded: 0,
  script: {
    // Al empezar el turno en que sopla la primera racha. Después se encienden los anclajes.
    racha: [
      { who: 'greta', text: 'Capitán, la sala está perdiendo presión. En cuanto ceda, todo el aire saldrá de golpe por las aberturas.' },
      { who: 'quiroga', text: '¿Cuánto tiempo tenemos?' },
      { who: 'greta', text: 'Segundos. Los anclajes del piso sujetan las botas magnéticas. Fuera de ellos, la racha arrastra a cualquiera hacia el casco.' },
      { who: 'quiroga', text: 'Todos a los anclajes, ahora. Y nadie se queda junto a una abertura: a quien encuentre allí, la racha lo saca de la nave.' }
    ]
  },
  ...map
};
