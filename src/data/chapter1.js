// Capítulo 1: La Poda. El mapa (casillas, unidades y agua) está en chapter1.map.js, que
// es lo que cambia el editor de mapas; acá quedan el título y las escenas.

import map from './chapter1.map.js';

export const chapter1 = {
  id: 'cap1',
  number: 1,
  title: 'La Poda',
  place: 'Celda de los Aljibes, el Borde',
  // Escenas. who es el id de quien habla (sin who, narra el juego). at mueve la cámara:
  // el id de una unidad, 'guardia' (el centro de la Guardia) o [x, y].
  // {vecinos} y {filas} se reemplazan por los números del mapa.
  script: {
    intro: [
      { text: 'Celda de los Aljibes, en el Borde del Panal. Las amarras revientan una a una: el Consejo está soltando la celda con su gente adentro.', at: 'guardia' },
      { who: 'cayo', text: '¡A la puerta de la celda! Detrás de mí, y juntos. Acá no se queda nadie.' },
      { who: 'pia', text: 'Cayo… hay dos filas de escudos delante de la salida. Y arcos largos en las galerías.' },
      { who: 'urraca', text: 'Aguanten ahí. Las puertas de servicio del callejón no se abren solas. Conmigo, sí.' },
      { who: 'lena', text: 'La pasarela sigue hasta la celda vecina. Podría cruzar ahora y nadie me vería. O bajar hasta la compuerta del acueducto…' },
      { text: 'Para ganar tienen que escapar Cayo, Lena y al menos {vecinos}. Al final de cada turno {filas} del fondo.', at: 'cayo' }
    ],
    lever: [
      { who: 'lena', text: 'Esto no es asunto mío. Esto no es asunto mío… ¡Agárrense de algo!' }
    ],
    afterFlood: [
      { who: 'cayo', text: '¿Quién abrió el acueducto? ¡No importa! ¡Ahora, que están en el suelo!' }
    ],
    lenaFlees: [
      { text: 'Lena cruza a la celda vecina sin mirar atrás. Abajo, nadie llega a saber que estuvo ahí.' }
    ],
    lenaLeaves: [
      { who: 'lena', text: 'Hice lo que pude. Que alcance.' }
    ],
    firstDoor: [
      { who: 'urraca', text: 'Una menos. Milicia, adentro: son pocos y están de espaldas.' }
    ],
    cayoOut: [
      { who: 'cayo', text: '¡Sigan saliendo, no paren! ¡Los espero del otro lado!' }
    ]
  },
  ...map
};
