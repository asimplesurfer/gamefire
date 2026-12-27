// Las piezas 3D del tablero: bustos de madera pintada sobre una peana torneada, como
// piezas de ajedrez. Por ahora solo Lena; el resto del elenco sigue en figuras de papel.
// Cada módulo lo genera su script de tools/tallas.

import * as lena from './tallas/lena.js';

// look -> módulo de la pieza. Lo que no esté acá sigue en figura de papel.
export const TALLAS = { lena };
