// Las cápsulas de sueño, las cunas del dormitorio, su vidrio y quien duerme adentro. Cada módulo
// lo genera tools/tallas/capsulas.py. La cápsula en deshielo y la blindada son también piezas del
// tablero (ver tallas_nave.js).

import * as camaFria from './tallas/camaFria.js';
import * as camaVacia from './tallas/camaVacia.js';
import * as cunaFria from './tallas/cunaFria.js';
import * as cunaVacia from './tallas/cunaVacia.js';
import * as vidrioCama from './tallas/vidrioCama.js';
import * as vidrioCapsula from './tallas/vidrioCapsula.js';
import * as dormido_amparo from './tallas/dormido_amparo.js';
import * as dormido_clara from './tallas/dormido_clara.js';
import * as dormido_dante from './tallas/dormido_dante.js';
import * as dormido_duarte from './tallas/dormido_duarte.js';
import * as dormido_lucio from './tallas/dormido_lucio.js';
import * as dormido_robles from './tallas/dormido_robles.js';

export { PUESTO } from './capsulas_puesto.js';
export const TALLAS_CAPSULAS = { camaFria, camaVacia, cunaFria, cunaVacia, vidrioCama, vidrioCapsula, dormido_amparo, dormido_clara, dormido_dante, dormido_duarte, dormido_lucio, dormido_robles };
