// Lo que hay de bulto en la cubierta helada (Todos arriba): la carga, el hielo que
// envuelve a los bichos, el montacargas con su mando, el control de la calefacción y la carga que lanza Amparo. Cada módulo lo genera tools/tallas/helada.py.

import * as cargaA from './tallas/cargaA.js';
import * as cargaB from './tallas/cargaB.js';
import * as cargaC from './tallas/cargaC.js';
import * as hielo from './tallas/hielo.js';
import * as montacargas from './tallas/montacargas.js';
import * as mando from './tallas/mando.js';
import * as calefactor from './tallas/calefactor.js';
import * as explosivo from './tallas/explosivo.js';

export const TALLAS_HELADA = { cargaA, cargaB, cargaC, hielo, montacargas, mando, calefactor, explosivo };
