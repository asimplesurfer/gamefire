// Lo que hay del otro lado de la puerta de la bóveda (capítulo 9 de la campaña de la nave): el segundo
// mapa del capítulo. Se entra cuando termina el motín, haya ganado quien haya ganado, y se recorre sin
// turnos ni enemigos. La leyenda de las casillas está en src/data/terrain.js (grupo «Nave», «el motín»).
//
// Es un pozo enorme con una pasarela que lo cruza: lo que no tiene casilla es el pozo. Al llegar está vacío;
// el enjambre entra detrás de la tripulación, por la puerta que abrieron, y se queda ahí, quieto.
//
//     ð  la pasarela      ê  algo para mirar (ver mira)      Þ  la baliza, de tres por tres

export default {
  rows: [
    '                         ',
    '           ððð           ',
    '           ððð           ',
    '           ððð           ',
    '         ððððððð         ',
    '  êêðð   ððððððð   ðððð  ',
    '  êððð   ððÞÞÞðð   ðêêð  ',
    '  êððððððððÞÞÞððððððêêð  ',
    '  êððð   ððÞÞÞðð   ðððð  ',
    '  êêðð   ðððêððð   ðððð  ',
    '         ððððððð         ',
    '           ððð           ',
    '           ððð           ',
    '           ððð           ',
    '           ððð           ',
    '           ððð           ',
    '         ððððððð         ',
    '         ððððððð         ',
    '         ððððððð         ',
    '                         '
  ],
  baliza: { x0: 11, y0: 6, x1: 13, y1: 8 },

  // Dónde queda cada uno al entrar: primero, quien los guía. Y alrededor de la baliza, para la última charla.
  entran: [[12, 16], [11, 17], [13, 17], [10, 16], [14, 16], [12, 18], [10, 18], [14, 18], [9, 17], [15, 17], [11, 18], [13, 18], [12, 17]],
  rodean: [[11, 9], [13, 9], [10, 8], [14, 8], [10, 10], [14, 10], [12, 10], [9, 9], [15, 9], [9, 7], [15, 7], [11, 11], [13, 11]],

  // Lo que se puede mirar desde la casilla de al lado (tiles) o parándose en el lugar (en). Cada cosa dice
  // lo suyo una vez (la escena mira_<id>); con la baliza termina el capítulo.
  mira: [
    { id: 'placa', name: 'el atril', tiles: [[12, 9]] },
    { id: 'carga', name: 'los cajones', tiles: [[2, 5], [3, 5], [2, 6], [2, 7], [2, 8], [2, 9], [3, 9]] },
    { id: 'rumbo', name: 'el mapa', tiles: [[20, 6], [21, 6], [20, 7], [21, 7]] },
    { id: 'enjambre', name: 'el enjambre', en: [[11, 1], [12, 1], [13, 1]] },
    { id: 'baliza', name: 'la baliza', tiles: [[11, 6], [12, 6], [13, 6], [11, 7], [12, 7], [13, 7], [11, 8], [12, 8], [13, 8]], fin: true }
  ],
  // cuánto se camina de una vez
  paso: 9
};
