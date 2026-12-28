// Las piezas 3D del tablero: bustos de madera pintada sobre una peana torneada, como
// piezas de ajedrez: todo el elenco del capítulo 1.
// Cada módulo lo genera su script de tools/tallas.

import * as arquero from './tallas/arquero.js';
import * as arqueroGaleria from './tallas/arqueroGaleria.js';
import * as cayo from './tallas/cayo.js';
import * as civilA from './tallas/civilA.js';
import * as civilB from './tallas/civilB.js';
import * as civilC from './tallas/civilC.js';
import * as lancero from './tallas/lancero.js';
import * as lena from './tallas/lena.js';
import * as miliA from './tallas/miliA.js';
import * as miliB from './tallas/miliB.js';
import * as pia from './tallas/pia.js';
import * as urraca from './tallas/urraca.js';

// look -> módulo de la pieza. Lo que no esté acá sigue en figura de papel.
export const TALLAS = { lena, cayo, pia, urraca, civilA, civilB, civilC, miliA, miliB, lancero, arquero, arqueroGaleria };
