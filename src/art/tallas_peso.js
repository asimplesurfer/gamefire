// Los muebles de cada sala de la nave en corte (el capítulo 9). Cada módulo lo genera tools/tallas/peso.py.

import * as banco from './tallas/banco.js';
import * as estante from './tallas/estante.js';
import * as camilla from './tallas/camilla.js';
import * as vitrina from './tallas/vitrina.js';
import * as alacena from './tallas/alacena.js';
import * as litera from './tallas/litera.js';
import * as consola from './tallas/consola.js';
import * as bultos from './tallas/bultos.js';

export const TALLAS_PESO = { banco, estante, camilla, vitrina, alacena, litera, consola, bultos };
