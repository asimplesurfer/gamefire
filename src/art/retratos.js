// Retratos de origami: quien tiene lámina propia la usa en la ficha y en los diálogos,
// en vez del busto de su miniatura o de su pieza 3D. Por ahora solo Lena.
// Cada módulo lo genera tools/arte/retrato.py a partir de assets/<nombre>-origami.webp.

import * as lena from './retratos/lena.js';

// look -> módulo del retrato ({ retrato, ancho, alto, cara }).
export const RETRATOS = { lena };
