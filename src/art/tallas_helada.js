// Lo que hay de bulto en la cubierta helada (Todos arriba): la carga, el hielo que
// envuelve a los bichos y las minas de Amparo. Cada módulo lo genera tools/tallas/helada.py.

import * as cargaA from './tallas/cargaA.js';
import * as cargaB from './tallas/cargaB.js';
import * as cargaC from './tallas/cargaC.js';
import * as hielo from './tallas/hielo.js';
import * as mina from './tallas/mina.js';

export const TALLAS_HELADA = { cargaA, cargaB, cargaC, hielo, mina };
