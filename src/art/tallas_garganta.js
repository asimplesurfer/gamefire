// Lo que hay en el túnel y en la antesala de la bodega (La garganta): el carro de carga, los
// escombros, las columnas, la puerta, la espuma y dos partes más del perforador mayor (su
// cola, y la cabeza abierta, con la garganta a la vista). La cabeza y los anillos son los de
// tallas_huerta.js. Cada módulo lo genera tools/tallas/garganta.py.

import * as carro from './tallas/carro.js';
import * as columna from './tallas/columna.js';
import * as columnaRota from './tallas/columnaRota.js';
import * as escombro from './tallas/escombro.js';
import * as espuma from './tallas/espuma.js';
import * as puerta from './tallas/puerta.js';
import * as puertaRota from './tallas/puertaRota.js';
import * as puertaVencida from './tallas/puertaVencida.js';
import * as colaMayor from './tallas/colaMayor.js';
import * as mayorAbierto from './tallas/mayorAbierto.js';

export const TALLAS_GARGANTA = { carro, columna, columnaRota, escombro, espuma, puerta, puertaRota, puertaVencida, colaMayor, mayorAbierto };
