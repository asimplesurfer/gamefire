// Lo que crece en la sala de agricultura (La última cosecha), y lo que la arrasa: los
// cultivos, el árbol en partes, las torres de brotes, el nido de la plaga y el perforador
// mayor. Cada módulo lo genera tools/tallas/huerta.py.

import * as maiz from './tallas/maiz.js';
import * as trigo from './tallas/trigo.js';
import * as frijoles from './tallas/frijoles.js';
import * as tomates from './tallas/tomates.js';
import * as papas from './tallas/papas.js';
import * as espinaca from './tallas/espinaca.js';
import * as calabazas from './tallas/calabazas.js';
import * as zanahorias from './tallas/zanahorias.js';
import * as rastrojo from './tallas/rastrojo.js';
import * as nido from './tallas/nido.js';
import * as torre from './tallas/torre.js';
import * as arbol from './tallas/arbol.js';
import * as tronco from './tallas/tronco.js';
import * as copa1 from './tallas/copa1.js';
import * as copa2 from './tallas/copa2.js';
import * as mayor from './tallas/mayor.js';
import * as anilloMayor from './tallas/anilloMayor.js';

export const TALLAS_HUERTA = { maiz, trigo, frijoles, tomates, papas, espinaca, calabazas, zanahorias, rastrojo, nido, torre, arbol, tronco, copa1, copa2, mayor, anilloMayor };
